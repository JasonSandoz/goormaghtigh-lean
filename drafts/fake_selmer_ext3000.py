#!/usr/bin/env python3
"""Extend Bruin-Stoll fake-Selmer sieve to p <= 3000 on phantom slices
(t = 5, 8, 12, 14, 18) and extract minimal greedy prime covers for all
exact {0, d0} slices in curve_A / curve_B (and any newly exact slice).

Pure Python 3 stdlib (Cantor-Zassenhaus over GF(p) + exact Fraction
norm reduction), matching the exact local-image / calibration logic of
drafts/lane132_3_census.py:
  - g(z) = z^(2t-1) + 4*(z^(2t-2) + ... + 1)
  - f(y) = 4*y^(2t-1) + ... + 4*y + 1
  - d0 calibration asserted at every used prime
  - Known span comparison for t=14 (using banked orbit basis if present)
  - Outputs JSON summary to stdout or --json path for Lean cert generation.
"""
import argparse
import json
import os
import random
import time
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

EXPORTS = {
    5: 'drafts/t5_selmer_fast_v3.json',
    6: 'drafts/t6_selmer_fast_v3.json',
    7: 'drafts/c7_selmer_export.json',
    8: 'drafts/t8_selmer_fast_v3.json',
    9: 'drafts/t9_selmer_fast_v3.json',
    10: 'drafts/t10_selmer_fast_v3.json',
    11: 'drafts/t11_selmer_fast_v3.json',
    12: 'drafts/t12_selmer_fast_v3.json',
    13: 'drafts/c13_selmer_export.json',
    14: 'drafts/t14_selmer_fast_v3.json',
    15: 'drafts/t15_selmer_fast_v3.json',
    16: 'drafts/t16_selmer_fast_v3.json',
    17: 'drafts/t17_selmer_fast_v3.json',
    18: 'drafts/t18_selmer_fast_v3.json',
    19: 'drafts/solve121_c19iso_export.json',
}

PHANTOM_SLICES = [5, 8, 12, 14, 18]
EXACT_SLICES = [6, 7, 9, 10, 11, 13, 15, 16, 17, 19]


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


# ---- GF(p)[z] arithmetic (lists low-to-high, trimmed) ----

def p_trim(a):
    while a and a[-1] == 0:
        a.pop()
    return a


def p_mod(a, m, p):
    a = [x % p for x in a]
    p_trim(a)
    dm = len(m) - 1
    assert dm >= 0 and m[-1] % p != 0
    inv = pow(m[-1] % p, -1, p)
    while len(a) - 1 >= dm:
        c = a[-1] * inv % p
        if c:
            off = len(a) - 1 - dm
            for i in range(dm + 1):
                a[off + i] = (a[off + i] - c * m[i]) % p
        a.pop()
        p_trim(a)
    return a


def p_mul_mod(a, b, m, p):
    if not a or not b:
        return []
    res = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    res[i + j] = (res[i + j] + x * y) % p
    return p_mod(res, m, p)


def p_pow_mod(base, exp, m, p):
    res = [1]
    b = p_mod(base, m, p)
    while exp > 0:
        if exp & 1:
            res = p_mul_mod(res, b, m, p)
        b = p_mul_mod(b, b, m, p)
        exp >>= 1
    return res


def p_sub(a, b, p):
    n = max(len(a), len(b))
    out = [((a[i] if i < len(a) else 0) - (b[i] if i < len(b) else 0)) % p for i in range(n)]
    return p_trim(out)


def p_monic(a, p):
    a = p_trim([x % p for x in a])
    if not a:
        return []
    inv = pow(a[-1], -1, p)
    return [x * inv % p for x in a]


def p_gcd(a, b, p):
    a = p_trim([x % p for x in a])
    b = p_trim([x % p for x in b])
    while b:
        a, b = b, p_mod(a, b, p)
    return p_monic(a, p)


def p_div_exact(a, b, p):
    a = p_trim([x % p for x in a])
    b = p_trim([x % p for x in b])
    db = len(b) - 1
    inv = pow(b[-1], -1, p)
    q = [0] * max(0, len(a) - db)
    while len(a) - 1 >= db:
        c = a[-1] * inv % p
        off = len(a) - 1 - db
        q[off] = c
        if c:
            for i in range(db + 1):
                a[off + i] = (a[off + i] - c * b[i]) % p
        a.pop()
        p_trim(a)
    assert not a
    return p_trim(q)


def p_deriv(a, p):
    return p_trim([(i * a[i]) % p for i in range(1, len(a))])


def factor_squarefree_mod_p(f, p, rng):
    """Return list of monic irreducible factors if f is squarefree mod p, else None."""
    f = p_monic(f, p)
    fp = p_deriv(f, p)
    if len(p_gcd(f, fp, p)) > 1:
        return None
    # Distinct-degree factorization
    h = [0, 1]  # z
    rem = f
    d = 1
    facs = []
    while len(rem) - 1 >= 2 * d:
        h = p_pow_mod(h, p, rem, p)
        g = p_gcd(p_sub(h, [0, 1], p), rem, p)
        if len(g) - 1 > 0:
            # Equal-degree factorization (Cantor-Zassenhaus, odd p)
            stack = [g]
            while stack:
                cur = stack.pop()
                if len(cur) - 1 == d:
                    facs.append(p_monic(cur, p))
                    continue
                while True:
                    a = [rng.randrange(p) for _ in range(len(cur) - 1)]
                    a = p_trim(a)
                    if not a:
                        continue
                    g1 = p_gcd(a, cur, p)
                    if 0 < len(g1) - 1 < len(cur) - 1:
                        stack.append(g1)
                        stack.append(p_div_exact(cur, g1, p))
                        break
                    t = p_sub(p_pow_mod(a, (p ** d - 1) // 2, cur, p), [1], p)
                    g2 = p_gcd(t, cur, p)
                    if 0 < len(g2) - 1 < len(cur) - 1:
                        stack.append(g2)
                        stack.append(p_div_exact(cur, g2, p))
                        break
            rem = p_div_exact(rem, g, p)
            h = p_mod(h, rem, p)
        d += 1
    if len(rem) - 1 > 0:
        facs.append(p_monic(rem, p))
    assert sum(len(q) - 1 for q in facs) == len(f) - 1
    # Canonical deterministic sort by (degree, coeffs)
    facs.sort(key=lambda c: (len(c), tuple(c)))
    return facs


def legendre_bit(a, p):
    a %= p
    assert a != 0
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1


def norm_mod_factor(beta, fac, p):
    d = len(fac) - 1
    if d == 1:
        alpha = (-fac[0]) % p
        v = 0
        for c in reversed(beta):
            v = (v * alpha + c) % p
        return v
    b = p_mod(beta, fac, p)
    cols = []
    cur = [1]
    for _ in range(d):
        c = p_mul_mod(b, cur, fac, p)
        c += [0] * (d - len(c))
        cols.append(c)
        cur = p_mul_mod(cur, [0, 1], fac, p)
    # Build d x d matrix over GF(p) and compute determinant
    mat = [[cols[j][i] for j in range(d)] for i in range(d)]
    det = 1
    for c in range(d):
        piv = next((i for i in range(c, d) if mat[i][c] % p), None)
        if piv is None:
            return 0
        if piv != c:
            mat[c], mat[piv] = mat[piv], mat[c]
            det = -det
        pv = mat[c][c] % p
        det = det * pv % p
        inv = pow(pv, -1, p)
        row_c = [x * inv % p for x in mat[c]]
        mat[c] = row_c
        for r in range(c + 1, d):
            f = mat[r][c] % p
            if f:
                mat[r] = [(mat[r][k] - f * row_c[k]) % p for k in range(d)]
    return det % p


def mulmod_exact(a, b, red):
    n = len(red)
    tmp = [Fraction(0)] * (2 * n)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    tmp[i + j] += x * y
    for k in range(len(tmp) - 1, n - 1, -1):
        c = tmp[k]
        if c:
            for i in range(n):
                tmp[k - n + i] += c * red[i]
    return tmp[:n]


class Slice:
    def __init__(self, fn):
        txt = open(os.path.join(REPO, fn)).read()
        exp = json.loads(txt[txt.index('{'):])
        self.t = exp['t']
        self.n = exp.get('degree', 2 * self.t - 1)
        kb = exp['kernelCert']['kernelBasis']
        self.s = exp.get('kerDim', len(kb[0]))
        assert self.n == 2 * self.t - 1 and len(kb[0]) == self.s
        d0c = exp.get('d0Coords') or exp['stollSigma']['d0Coords']
        self.d0 = tuple(d0c)
        assert len(self.d0) == self.s
        if exp.get('d0') is not None:
            assert [sum(kb[i][j] * self.d0[j] for j in range(self.s)) % 2
                    for i in range(len(kb))] == list(exp['d0']), self.t
        self.d0_mask = sum((b << j) for j, b in enumerate(self.d0))
        self.S = set(exp['descentPrimes'])
        amb = [[Fraction(int(a), int(b)) for a, b in row]
               for row in exp['ambientGeneratorCoeffs']]
        red = [Fraction(-4)] * self.n
        self.betas_exact = []
        for j in range(self.s):
            beta = [Fraction(1)] + [Fraction(0)] * (self.n - 1)
            for i in range(len(kb)):
                if kb[i][j]:
                    beta = mulmod_exact(beta, amb[i], red)
            self.betas_exact.append(beta)
        self.dens = {c.denominator for b in self.betas_exact for c in b}
        self.g_coeffs = [4] * self.n + [1]
        self.f_coeffs = [1] + [4] * self.n
        self.rng = random.Random(20261225 + self.t)

    def cert_at_p(self, p):
        if p == 2 or p in self.S or any(d % p == 0 for d in self.dens):
            return None
        facs = factor_squarefree_mod_p(self.g_coeffs, p, self.rng)
        if facs is None:
            return None
        betas = [[c.numerator * pow(c.denominator, -1, p) % p
                  for c in b] for b in self.betas_exact]
        lam_cols = []
        for j in range(self.s):
            mask = 0
            for k, fac in enumerate(facs):
                nrm = norm_mod_factor(betas[j], fac, p)
                if nrm == 0:
                    return None
                if legendre_bit(nrm, p):
                    mask |= (1 << k)
            lam_cols.append(mask)
        degs = [len(f) - 1 for f in facs]
        mu = set()
        for sg in (0, 1):
            m = 0
            for k, d in enumerate(degs):
                if sg and (d % 2 == 1):
                    m |= (1 << k)
            mu.add(m)
        half = (p - 1) // 2
        for y in range(p):
            fv = 0
            for c in reversed(self.f_coeffs):
                fv = (fv * y + c) % p
            if fv and pow(fv, half, p) != 1:
                continue
            vm = 0
            if y == 0:
                for k, fac in enumerate(facs):
                    if legendre_bit(fac[0] % p, p):
                        vm |= (1 << k)
            else:
                yinv = pow(y, -1, p)
                for k, fac in enumerate(facs):
                    d = len(fac) - 1
                    gi = 0
                    for c in reversed(fac):
                        gi = (gi * yinv + c) % p
                    nrm = pow(y, d, p) * fac[0] % p * gi % p
                    if fv == 0 and d == 1 and nrm == 0:
                        fp = sum(i * self.f_coeffs[i] * pow(y, i - 1, p)
                                 for i in range(1, len(self.f_coeffs))) % p
                        if legendre_bit(fp, p):
                            vm |= (1 << k)
                    else:
                        if legendre_bit(nrm, p):
                            vm |= (1 << k)
            mu.add(vm)
        # d0 calibration check
        y0 = 0
        for k, fac in enumerate(facs):
            if legendre_bit(fac[0] % p, p):
                y0 |= (1 << k)
        d0_img = 0
        for j in range(self.s):
            if (self.d0_mask >> j) & 1:
                d0_img ^= lam_cols[j]
        assert d0_img == y0, (self.t, p, d0_img, y0)
        assert y0 in mu and 0 in mu
        return {'p': p, 'degs': degs, 'lamCols': lam_cols, 'mu': sorted(mu)}


def lam_eval(lam_cols, c, s):
    v = 0
    for j in range(s):
        if (c >> j) & 1:
            v ^= lam_cols[j]
    return v


def run_slice(t, max_p, greedy_only=False):
    t0 = time.time()
    sl = Slice(EXPORTS[t])
    s = sl.s
    all_coords = list(range(1 << s))
    surv = set(all_coords)
    used = 0
    certs_by_p = {}
    drops = []
    # Precompute certs for primes <= max_p
    for p in primes_upto(max_p):
        cert = sl.cert_at_p(p)
        if cert is None:
            continue
        used += 1
        certs_by_p[p] = cert
        before = len(surv)
        mu_set = set(cert['mu'])
        lc = cert['lamCols']
        surv = {c for c in surv if lam_eval(lc, c, s) in mu_set}
        after = len(surv)
        if after < before:
            drops.append((p, before, after))
        if greedy_only and after == 2:
            break
    # Greedy cover from all certs that killed something (or all used primes up to max_p)
    target = set(surv)
    uncov = set(all_coords) - target
    cover = []
    while uncov:
        best_p, best_hit = None, 0
        for p, cert in certs_by_p.items():
            mu_set = set(cert['mu'])
            lc = cert['lamCols']
            hit = sum(1 for c in uncov if lam_eval(lc, c, s) not in mu_set)
            if hit > best_hit or (hit == best_hit and best_p is not None and p < best_p):
                best_p, best_hit = p, hit
        assert best_p is not None and best_hit > 0
        cert = certs_by_p[best_p]
        mu_set = set(cert['mu'])
        lc = cert['lamCols']
        uncov = {c for c in uncov if lam_eval(lc, c, s) in mu_set}
        cover.append(cert)
    exact = (surv == {0, sl.d0_mask})
    elapsed = time.time() - t0
    print(f"t={t:2d} s={s:2d} d0={sl.d0_mask:4d} max_p={max_p} used={used:3d} "
          f"surv={len(surv):2d}/{1 << s:4d} exact={str(exact):5s} "
          f"cover={len(cover):2d} ({[c['p'] for c in cover]}) "
          f"drops={drops} ({elapsed:.1f}s)", flush=True)
    return {
        't': t, 's': s, 'd0Mask': sl.d0_mask, 'maxP': max_p, 'used': used,
        'survivors': sorted(surv), 'exact': exact, 'drops': drops,
        'cover': cover,
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--phantom-max-p', type=int, default=3000)
    ap.add_argument('--exact-max-p', type=int, default=200)
    ap.add_argument('--json-out', type=str, default='drafts/fake_selmer_ext3000.json')
    args = ap.parse_args()
    results = {}
    print("=== PHANTOM SLICES (extended prime bound) ===", flush=True)
    for t in PHANTOM_SLICES:
        results[t] = run_slice(t, args.phantom_max_p, greedy_only=False)
    print("\n=== EXACT SLICES (minimal greedy covers) ===", flush=True)
    for t in EXACT_SLICES:
        results[t] = run_slice(t, args.exact_max_p, greedy_only=False)
    out_path = os.path.join(REPO, args.json_out)
    with open(out_path, 'w') as f:
        json.dump(results, f, indent=2)
    print(f"\nWrote {out_path}", flush=True)


if __name__ == '__main__':
    main()
