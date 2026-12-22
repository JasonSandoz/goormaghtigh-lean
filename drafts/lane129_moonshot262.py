#!/usr/bin/env python3
"""Moonshot262 (lane129): cyclotomic-field point trace at C19.

State: H2 OPEN, closes=0, delta_paid=t9 only, C19 span 5/6,
gap c5+c6=1 (indices 4,5), isoUsed=0, kerDimUpper=6, GRH=1
(STATUS lane127+128 fold).  Moonshots <=256 killed/live as
recorded; 257 Teichmuller Coleman, 258 cubic-field points.

Mechanism (new search space): points on C19: X^2=f(y),
f=1+4y+...+4y^37, over cyclotomic fields K=Q(zeta_d),
y=a+b*zeta_d, a,b in Z, b!=0, |a|,|b|<=60, phi(d)<=18
(so trace divisor Mumford u=minpoly(y) has deg<=18=g).
Motivation: the known orbit divisors are exactly the points
y=zeta_d, d|35 (f(zeta_d)=(1+2 zeta_d)^2); this searches the
affine lattice around those identities in every cyclotomic
field of degree <=18, where u coefficients reach ~120^18,
far outside all u-boxes, and v=B((Y-a)/b) for the sqrt
X=B(zeta_d).  Distinctness: grep for cyclotomic-field point
trace over drafts/moonshot*.md, theories, theories2 empty;
256=quadratic points, 258=pure cubic points, 240=quadratic-v,
239/241/245=v-first, orbit=u=Phi_d only (a=0,b=1).

Method: (1) prime-ideal QR sieve: for primes p=1 mod d and
r in F_p of order d, alpha=f(a+b zeta_d) a square in K =>
f(a+br) a square mod p (reduction mod prime above p).
10 (p,r^k) pairs per d, numpy grid.  (2) Exact alpha in
Z[x]/Phi_d (python ints), square test + sqrt via PARI
nfeltissquare (gp from sage env), grouped by d.
(3) Hit => u=b^phi Phi_d((Y-a)/b), v=B((Y-a)/b), exact
u | v^2-f over Q asserted, kernel coords + phi=c5+c6 via
crack33.build_base(19)/moonshot239.beta_of_u_int.
Calibration: (d,a,b)=(5,0,1),(7,0,1) must hit with phi=0
(orbit divisors); sieve must not kill them; PARI mutation
Mod(2,Phi_5) nonsquare.  Pre-registered: LIVE iff a hit
has phi=1; else KILLED for this box.  delta_paid=0,
closes=0 either way; a phi=1 hit still owes saturation/
Coleman/delta.  No commit/push, no local Lean.
"""
import os
import subprocess
import sys
import time
from fractions import Fraction
from math import gcd

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import crack33 as c33          # noqa: E402
import moonshot239 as m239     # noqa: E402
import orbit_coords as oc      # noqa: E402

T0 = time.time()
H = 60
NPAIR = 10
GP = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')


def phi(n):
    return sum(1 for k in range(1, n + 1) if gcd(k, n) == 1)


DS = [d for d in range(3, 201) if phi(d) <= 18]
assert max(DS) <= 60, DS


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            sieve[i * i::i] = [False] * len(sieve[i * i::i])
    return out


PRIMES = primes_upto(20000)


def order_mod(r, p, d):
    if pow(r, d, p) != 1:
        return False
    q = d
    fac = set()
    t = 2
    while t * t <= q:
        if q % t == 0:
            fac.add(t)
            while q % t == 0:
                q //= t
        t += 1
    if q > 1:
        fac.add(q)
    return all(pow(r, d // t, p) != 1 for t in fac)


def sieve_pairs(d):
    """10 (p, r) with r of order d in F_p, varied embeddings."""
    units = [k for k in range(1, d) if gcd(k, d) == 1]
    pairs = []
    for p in PRIMES:
        if p < 200 or (p - 1) % d:
            continue
        r0 = None
        for g in range(2, 60):
            r = pow(g, (p - 1) // d, p)
            if order_mod(r, p, d):
                r0 = r
                break
        if r0 is None:
            continue
        for k in units:
            pairs.append((p, pow(r0, k, p)))
            if len(pairs) >= NPAIR:
                return pairs
    raise RuntimeError(d)


def sieve_survivors(d, pairs):
    vals = np.arange(-H, H + 1)
    A = vals[:, None]          # a index rows
    B = vals[None, :]          # b index cols
    mask = np.ones((2 * H + 1, 2 * H + 1), dtype=bool)
    mask[:, H] = False         # b=0 excluded
    for p, r in pairs:
        y = (A + B * r) % p
        acc = np.full(y.shape, 4, dtype=np.int64)
        for _ in range(36):
            acc = (acc * y + 4) % p
        acc = (acc * y + 1) % p
        # Legendre: acc^((p-1)/2) in {0,1}
        leg = np.ones(y.shape, dtype=np.int64)
        base = acc.copy()
        e = (p - 1) // 2
        while e:
            if e & 1:
                leg = leg * base % p
            base = base * base % p
            e >>= 1
        mask &= leg != p - 1
        if not mask.any():
            break
    ii, jj = np.nonzero(mask)
    return [(int(i - H), int(j - H)) for i, j in zip(ii, jj)], mask


# --- exact ring Z[x]/Phi_d ---
def ring_mul(u, v, mod):
    n = len(mod) - 1
    out = [0] * (2 * n - 1)
    for i, a in enumerate(u):
        if a:
            for j, b in enumerate(v):
                if b:
                    out[i + j] += a * b
    for k in range(len(out) - 1, n - 1, -1):
        c = out[k]
        if c:
            for j in range(n + 1):
                out[k - n + j] -= c * mod[j]
    return out[:n]


def alpha_of(d, a, b):
    mod = oc.cyclo(d)
    n = len(mod) - 1
    y = [0] * n
    y[0] += a
    if n > 1:
        y[1] += b
    else:
        y[0] += b * (-mod[0])
    acc = [0] * n
    acc[0] = 4
    for _ in range(36):
        acc = ring_mul(acc, y, mod)
        acc[0] += 4
    acc = ring_mul(acc, y, mod)
    acc[0] += 1
    return acc


def u_of(d, a, b):
    """b^phi Phi_d((Y-a)/b), monic integer coeffs low->high."""
    ph = oc.cyclo(d)
    n = len(ph) - 1
    # polynomial in Y: sum_i ph[i] b^(n-i) (Y-a)^i
    out = [Fraction(0)] * (n + 1)
    for i, c in enumerate(ph):
        coef = Fraction(c * b ** (n - i))
        # (Y-a)^i
        from math import comb
        for j in range(i + 1):
            out[j] += coef * comb(i, j) * (-a) ** (i - j)
    assert out[-1] == 1 and all(c.denominator == 1 for c in out), (d, a, b)
    return [int(c) for c in out]


def v_of(root_coeffs, a, b):
    """B((Y-a)/b), root_coeffs Fractions low->high."""
    from math import comb
    out = [Fraction(0)] * len(root_coeffs)
    for i, c in enumerate(root_coeffs):
        coef = c / Fraction(b) ** i
        for j in range(i + 1):
            out[j] += coef * comb(i, j) * (-a) ** (i - j)
    while len(out) > 1 and out[-1] == 0:
        out.pop()
    return out


def divides_rat(u, v):
    num = [Fraction(0)] * max(2 * len(v) - 1, 38)
    for i, x in enumerate(v):
        for j, y in enumerate(v):
            num[i + j] += x * y
    num[0] -= 1
    for i in range(1, 38):
        num[i] -= 4
    rem = num[:]
    for k in range(len(rem) - 1, len(u) - 2, -1):
        c = rem[k] / u[-1]
        if c:
            for j in range(len(u)):
                rem[k - len(u) + 1 + j] -= c * u[j]
    return all(x == 0 for x in rem[:len(u) - 1])


def gp_square_batch(cands):
    """cands: list of (d,a,b,alpha coeffs). Returns dict idx->root
    coeffs (Fractions, power basis) or None."""
    by_d = {}
    for idx, (d, a, b, alpha) in enumerate(cands):
        by_d.setdefault(d, []).append(idx)
    lines = []
    for d, idxs in sorted(by_d.items()):
        lines.append(f'nf=nfinit(polcyclo({d}));')
        for idx in idxs:
            alpha = cands[idx][3]
            poly = '+'.join(f'({c})*x^{i}' for i, c in enumerate(alpha)
                            if c) or '0'
            lines.append('r=0;')
            lines.append(
                f's=nfeltissquare(nf, Mod({poly},polcyclo({d})), &r);')
            lines.append(f'print("SQ|{idx}|", s);')
            lines.append(
                f'if(s, print("ROOT|{idx}|", lift(nfbasistoalg(nf,r))));')
    # mutation calibration
    lines.append('nf=nfinit(polcyclo(5));')
    lines.append('print("MUT|", nfeltissquare(nf, Mod(2,polcyclo(5))));')
    out = subprocess.run([GP, '-q'], input='\n'.join(lines) + '\n',
                         capture_output=True, text=True, timeout=600)
    assert out.returncode == 0, out.stderr[-2000:]
    res = {}
    mut = None
    for line in out.stdout.splitlines():
        parts = line.strip().split('|')
        if parts[0] == 'SQ':
            res[int(parts[1])] = None
            assert parts[2] in ('0', '1'), line
        elif parts[0] == 'ROOT':
            res[int(parts[1])] = parse_gp_poly(parts[2])
        elif parts[0] == 'MUT':
            mut = int(parts[1])
    assert mut == 0, mut
    assert len(res) == len(cands), (len(res), len(cands))
    return res


def parse_gp_poly(s):
    """Parse gp polynomial in x with rational coeffs -> Fractions."""
    s = s.strip()
    if s == '0':
        return [Fraction(0)]
    # split into signed terms, respecting parentheses-free output
    terms = []
    cur = ''
    for ch in s:
        if ch in '+-' and cur.strip():
            terms.append(cur)
            cur = ch
        else:
            cur += ch
    terms.append(cur)
    coeffs = {}
    for t in terms:
        t = t.strip().replace(' ', '')
        if not t:
            continue
        if 'x' in t:
            coef_s, _, pow_s = t.partition('x')
            coef_s = coef_s.rstrip('*')
            coef = Fraction(coef_s) if coef_s not in ('', '+') else \
                Fraction(1)
            if coef_s == '-':
                coef = Fraction(-1)
            deg = int(pow_s.lstrip('^')) if pow_s else 1
        else:
            coef, deg = Fraction(t), 0
        coeffs[deg] = coeffs.get(deg, Fraction(0)) + coef
    return [coeffs.get(i, Fraction(0)) for i in range(max(coeffs) + 1)]


def main():
    # self-tests
    assert alpha_of(5, 0, 1) == [1, 4, 4, 0]      # (1+2z)^2 mod Phi5
    assert alpha_of(7, 0, 1) == [1, 4, 4, 0, 0, 0]
    assert u_of(5, 0, 1) == oc.cyclo(5)
    assert parse_gp_poly('-2*x - 1') == [Fraction(-1), Fraction(-2)]
    assert parse_gp_poly('3/2*x^2 + x - 5') == \
        [Fraction(-5), Fraction(1), Fraction(3, 2)]
    print(f'self_test alpha_calib=1 u_calib=1 gp_parse=1 ds={len(DS)} '
          f'dmax={max(DS)} H={H}', flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    assert (sl.ker_dim, oc.f2_rank(base_kernel)) == (6, 5)
    assert m239.annihilator(base_kernel, sl.ker_dim) == [[0, 0, 0, 0, 1, 1]]
    print(f'base rank=5/6 annihilator=c5+c6 d0={base_kernel[0]}',
          flush=True)

    cands = []
    tested = 0
    for d in DS:
        pairs = sieve_pairs(d)
        surv, mask = sieve_survivors(d, pairs)
        if d in (5, 7):
            assert mask[H, H + 1], ('sieve killed calibration', d)
        tested += (2 * H + 1) * (2 * H)   # b != 0
        for a, b in surv:
            cands.append((d, a, b, alpha_of(d, a, b)))
        print(f'd={d} phi={phi(d)} pairs={pairs[:2]}... '
              f'survivors={len(surv)} cum_cands={len(cands)}',
              flush=True)

    roots = gp_square_batch(cands)
    hits = {}
    raw_hits = 0
    for idx, (d, a, b, alpha) in enumerate(cands):
        root = roots[idx]
        if root is None:
            continue
        raw_hits += 1
        u = u_of(d, a, b)
        v = v_of(root, a, b)
        assert divides_rat(u, v), (d, a, b, u, v)
        key = tuple(u)
        if key in hits:
            continue
        local, kernel = sl.coords_of_beta(
            [Fraction(c) for c in m239.beta_of_u_int(sl, u)])
        assert kernel is not None, (d, a, b, u, 'outside kernel')
        ph = (kernel[4] + kernel[5]) % 2
        hits[key] = (d, a, b, u, v, kernel, ph)
        print(f'HIT d={d} a={a} b={b} deg_u={len(u)-1} u={u} '
              f'kernel_coords={kernel} phi={ph}', flush=True)

    calib = [h for h in hits.values() if h[1] == 0 and h[2] == 1
             and h[0] in (5, 7)]
    assert len(calib) == 2 and all(h[6] == 0 for h in calib), calib
    raising = [h for h in hits.values() if h[6] == 1]
    span_after = oc.f2_rank(base_kernel + [h[5] for h in raising]) \
        if raising else 5
    print(f'RESULT moonshot262 fields={len(DS)} H={H} tested={tested} '
          f'sieve_survivors={len(cands)} raw_hits={raw_hits} '
          f'genuine_hits={len(hits)} phi1={len(raising)} '
          f'span=5/6->{span_after}/6 '
          f'verdict={"LIVE" if raising else "KILLED"} '
          f'isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time()-T0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
