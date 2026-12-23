#!/usr/bin/env python3
"""Lane130a moonshots 267-271: fake-Selmer265 extensions / local-image
variants.  NOTE numbering collision: lane130_10 already used
267-269 for unrelated ideas; these are lane130a 267-271 per brief.

Setup (all slices): C_t: X^2=f(y)=1+4(y+...+y^n), n=2t-1,
g(z)=z^n+4*sum_{i<n}z^i, K=Q[z]/(g).  Export kernel coords
c in F2^s, explicit beta_c=prod_j beta_j^{c_j},
beta_j=prod_i amb_i^{KB[i][j]} (exact over Q, computed once per
slice here; 265 recomputed mod p).  At aux prime p (odd, p not in
descentPrimes, g separable mod p, beta_j unit above p) a rational
point with coords c forces Lambda_p(c) in mu_p (265 machinery:
component i = Legendre_p Norm_i, mu from finite/Weierstrass/
infinity disks; mu is a superset of the true local point image,
so kills are sound).  Calibration Lambda_p(d0Coords)=mu_p(0)
asserted at every used prime, every slice.  Ceiling throughout:
coords presuppose the GRH-conditional kernel identification /
delta_class (paid at t9 only); closes=0, delta_paid unchanged,
span unchanged, Coleman promotions=0.  No git/Lean/GHA/Magma.

267 Full fake-Selmer point set at C19 (all 64 classes, not just
    the 265 missing coset), p<=200.  LIVE iff survivors={0,d0}.
268 All-slice census p<=200 (exports with kernelCert+d0Coords;
    C7 export schema excluded): which slices have fake-Selmer
    point set exactly {0,d0}, which have phantom survivors.
269 Bad-prime norm projection at C19: exact Norm(beta_j) and
    valuation-aware p=3 local image (g mod3 degs [1,18,18]).
    KILLED iff Norm=1 all j and Lambda_3=0 (beta_j local squares
    at 3), so no separation at p in S via norm projection.
270 Dyadic slice digit certificate at C19: pi=2/z^18 uniformiser
    of K2 (Eisenstein minpoly via resultant), beta_j converted to
    pi-basis by Bareiss solve, square test in O/m^75 by pi-adic
    digit algorithm (odd-digit constraints; digit74 constraint,
    x37 cancels).  Slice point v2(y)>=2 forces beta_{c+d0} square
    in K2.  LIVE (independent of export sigma/Hilbert matrix,
    whose kerSigmaDim=0 already implies this) iff only c=d0
    passes, equivalently beta_c square in K2 iff c=0.
271 Separator census C19 p<=500: full-kill primes for missing
    coset and single-component separators.  LIVE-negative iff
    p=7 / deg18 component is the unique one in budget (no
    cheaper small-degree Lean separator at p<=500).

Mutations: 267 mu-flip breaks d0 calibration at p=7; resultant
recompute of Lambda at p=5,7 (beta reduced mod factor first --
degree-drop trap, lane130_1).  270: -1,5,1+pi nonsquares,
1,9,17 squares, random unit squares pass, beta_c^2 passes.
"""
import json
import os
import random
import sys
import time
from fractions import Fraction

import numpy as np
from sympy import Poly, symbols, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z, PI = symbols('z pi')
T0 = time.time()


def primes_upto(n):
    sieve = [True] * (n + 1)
    out = []
    for i in range(2, n + 1):
        if sieve[i]:
            out.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return out


def legendre_bit(a, p):
    a %= p
    assert a != 0
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1


def poly_mod(a, mod, p):
    a = [x % p for x in a]
    d = len(mod) - 1
    for k in range(len(a) - 1, d - 1, -1):
        c = a[k]
        if c:
            for j in range(d + 1):
                a[k - d + j] = (a[k - d + j] - c * mod[j]) % p
    return (a[:d] + [0] * d)[:d]


def poly_mul_mod(a, b, mod, p):
    d = len(mod) - 1
    tmp = [0] * (2 * d)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    tmp[i + j] = (tmp[i + j] + x * y) % p
    return poly_mod(tmp, mod, p)


def norm_mod_factor(beta, fac, p):
    """Norm from F_p[z]/(fac): determinant of multiplication."""
    d = len(fac) - 1
    if d == 1:
        alpha = (-fac[0]) % p
        return sum(c * pow(alpha, i, p) for i, c in enumerate(beta)) % p
    b = poly_mod(beta, fac, p)
    cols = []
    cur = [1] + [0] * (d - 1)
    for _ in range(d):
        cols.append(poly_mul_mod(b, cur, fac, p))
        cur = poly_mul_mod(cur, [0, 1] + [0] * (d - 2), fac, p)
    mat = np.array([[cols[j][i] for j in range(d)] for i in range(d)],
                   dtype=np.int64)
    det = 1
    for c in range(d):
        piv = next((i for i in range(c, d) if mat[i, c] % p), None)
        if piv is None:
            return 0
        if piv != c:
            mat[[c, piv]] = mat[[piv, c]]
            det = -det
        pv = int(mat[c, c]) % p
        det = det * pv % p
        mat[c] = mat[c] * pow(pv, -1, p) % p
        if c + 1 < d:
            factors = mat[c + 1:, c].copy()
            mat[c + 1:] = (mat[c + 1:] - np.outer(factors, mat[c])) % p
    return det % p


def mulmod_exact(a, b, red):
    """Exact Fraction poly mul mod x^n-red, len n lists."""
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
        txt = open(fn).read()
        exp = json.loads(txt[txt.index('{'):])
        self.fn, self.exp = fn, exp
        self.t, self.n, self.s = exp['t'], exp['degree'], exp['kerDim']
        assert self.n == 2 * self.t - 1
        self.d0 = tuple(exp['d0Coords'])
        self.S = set(exp['descentPrimes'])
        kb = exp['kernelCert']['kernelBasis']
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
        g_coeffs = [4] * self.n + [1]
        self.g_poly = Poly(sum(c * Z ** i for i, c in enumerate(g_coeffs)), Z)
        self.f_coeffs = [1] + [4] * self.n
        self.calib = 0
        self.used = 0

    def lam_mu(self, p):
        """(degs, lam cols, mu set, facs, betas mod p) or None to skip."""
        if p == 2 or p in self.S or any(d % p == 0 for d in self.dens):
            return None
        fl = Poly(self.g_poly.as_expr(), Z, domain=f'GF({p})').factor_list()
        facs = []
        for fac, e in fl[1]:
            if e != 1:
                return None
            facs.append([int(c) % p for c in fac.all_coeffs()[::-1]])
        if sum(len(f) - 1 for f in facs) != self.n:
            return None
        betas = [[c.numerator * pow(c.denominator, -1, p) % p
                  for c in b] for b in self.betas_exact]
        lam = []
        for j in range(self.s):
            col = []
            for fac in facs:
                nrm = norm_mod_factor(betas[j], fac, p)
                if nrm == 0:
                    return None
                col.append(legendre_bit(nrm, p))
            lam.append(col)
        degs = [len(f) - 1 for f in facs]
        mu = {tuple(sg * (d % 2) for d in degs) for sg in (0, 1)}
        for y in range(p):
            fv = 0
            for c in reversed(self.f_coeffs):
                fv = (fv * y + c) % p
            if fv and pow(fv, (p - 1) // 2, p) != 1:
                continue
            vec = []
            for fac in facs:
                d = len(fac) - 1
                if y == 0:
                    nrm = fac[0] % p
                else:
                    yinv = pow(y, -1, p)
                    gi = 0
                    for c in reversed(fac):
                        gi = (gi * yinv + c) % p
                    nrm = pow(y, d, p) * fac[0] % p * gi % p
                if fv == 0 and d == 1 and nrm == 0:
                    fp = sum(i * self.f_coeffs[i] * pow(y, i - 1, p)
                             for i in range(1, len(self.f_coeffs))) % p
                    vec.append(legendre_bit(fp, p))
                else:
                    vec.append(legendre_bit(nrm, p))
            mu.add(tuple(vec))
        y0 = tuple(legendre_bit(f[0], p) for f in facs)
        assert self.lam_of(lam, self.d0) == y0, (self.t, p)
        assert y0 in mu and tuple(0 for _ in facs) in mu
        self.calib += 1
        self.used += 1
        return degs, lam, mu, facs, betas

    @staticmethod
    def lam_of(lam, c):
        return tuple(sum(lam[j][i] for j in range(len(c)) if c[j]) % 2
                     for i in range(len(lam[0])))


def survivors(sl, pmax, cache=None):
    alive = {tuple((m >> j) & 1 for j in range(sl.s))
             for m in range(2 ** sl.s)}
    drops = []
    for p in primes_upto(pmax):
        r = cache[p] if cache is not None and p in cache else sl.lam_mu(p)
        if cache is not None:
            cache[p] = r
        if r is None:
            continue
        degs, lam, mu, facs, betas = r
        new = {c for c in alive if Slice.lam_of(lam, c) in mu}
        if len(new) != len(alive):
            drops.append((p, len(alive), len(new)))
        alive = new
    return sorted(alive), drops


def main():
    # ---- C19 cache p<=500 (267 uses <=200, 271 uses <=500) ----
    c19 = Slice('drafts/solve121_c19iso_export.json')
    assert c19.s == 6 and c19.exp['isoUsed'] == 0
    assert c19.exp['kerDimUpper'] == 6
    cache = {}
    for p in primes_upto(500):
        cache[p] = c19.lam_mu(p)
    print(f'C19 primes<=500 used={c19.used} calib={c19.calib}/{c19.used}')

    # ---- 267: full fake-Selmer point set C19 p<=200 ----
    surv200, drops = survivors(c19, 200, cache)
    zero = (0,) * 6
    verdict267 = 'LIVE' if surv200 == sorted([zero, c19.d0]) else 'KILLED'
    print(f'267 survivors_p200={surv200} drops={drops} verdict={verdict267}')
    # mutation: flip first mu component at p=7 breaks d0 calibration
    degs7, lam7, mu7, facs7, betas7 = cache[7]
    mu_mut = {tuple([v[0] ^ 1] + list(v[1:])) for v in mu7}
    assert Slice.lam_of(lam7, c19.d0) not in mu_mut
    # independent resultant recompute Lambda at p=5,7 (reduce first)
    for p in (5, 7):
        degs, lam, mu, facs, betas = cache[p]
        for j in range(6):
            for i, fac in enumerate(facs):
                bred = poly_mod(betas[j], fac, p)
                bp = sum(c * Z ** k for k, c in enumerate(bred))
                fp = sum(c * Z ** k for k, c in enumerate(fac))
                r = int(resultant(fp, bp, Z, modulus=p)) % p
                assert legendre_bit(r, p) == lam[j][i], (p, j, i)
    print('267 mutation_mu_flip=breaks_calibration resultant_check_p5p7=PASS')

    # ---- 268: all-slice census p<=200 ----
    files = ['drafts/t3_selmer_fast_v3.json', 'drafts/t4_selmer_fast_v3.json',
             'drafts/t5_selmer_fast_v3.json', 'drafts/t6_selmer_fast_v3.json',
             'drafts/t8_selmer_fast_v3.json', 'drafts/t9_selmer_fast_v3.json',
             'drafts/t10_selmer_fast_v3.json', 'drafts/t11_selmer_fast_v3.json',
             'drafts/t12_selmer_fast_v3.json', 'drafts/c13_selmer_export.json',
             'drafts/t14_selmer_fast_v3.json', 'drafts/t15_selmer_fast_v3.json',
             'drafts/t16_selmer_fast_v3.json', 'drafts/t17_selmer_fast_v3.json',
             'drafts/t18_selmer_fast_v3.json']
    exact, phantom = [], {}
    for fn in files:
        sl = Slice(fn)
        surv, _ = survivors(sl, 200)
        is_exact = surv == sorted([(0,) * sl.s, sl.d0])
        print(f'268 t={sl.t} s={sl.s} isoUsed={sl.exp.get("isoUsed")} '
              f'survivors={len(surv)} exact={int(is_exact)} '
              f'calib={sl.calib}/{sl.used} surv={surv if len(surv) <= 8 else "..."}')
        if is_exact:
            exact.append(sl.t)
        else:
            phantom[sl.t] = len(surv)
    exact.append(19)
    print(f'268 exact_slices={sorted(exact)} phantom_counts={phantom}')

    # ---- 269: bad-prime norm projection C19 ----
    n = 37
    g = Poly(Z ** n + 4 * sum(Z ** i for i in range(n)), Z)
    norms = []
    for beta in c19.betas_exact:
        bp = Poly(sum(c * Z ** i for i, c in enumerate(beta)), Z, domain='QQ')
        norms.append(Fraction(resultant(g, bp, Z)))
    fl3 = Poly(g.as_expr(), Z, domain='GF(3)').factor_list()
    facs3 = [[int(c) % 3 for c in f.all_coeffs()[::-1]] for f, e in fl3[1]]
    assert all(e == 1 for f, e in fl3[1])
    degs3 = [len(f) - 1 for f in facs3]

    def vp_unit(r, p):
        v, a = 0, Fraction(r)
        while a % p == 0:
            a /= p
            v += 1
        while a.denominator % p == 0:
            a *= p
            v -= 1
        unit = (a.numerator % p) * pow(a.denominator, -1, p) % p
        return (v % 2, legendre_bit(unit, p), v)

    lam3 = []
    for beta in c19.betas_exact:
        bp = sum(c * Z ** i for i, c in enumerate(beta))
        row = []
        for fac in facs3:
            fp = sum(c * Z ** i for i, c in enumerate(fac))
            r = resultant(Poly(fp, Z, domain='QQ'),
                          Poly(bp, Z, domain='QQ'), Z)
            row.append(vp_unit(Fraction(r), 3))
        lam3.append(row)
    # mu_3 brute mod 3^5 (finite disks; norm-projection vectors)
    mod = 3 ** 5
    squares = {x * x % mod for x in range(mod)}
    mu3 = set()
    for y in range(mod):
        fv = (1 + 4 * sum(pow(y, i, mod) for i in range(1, n + 1))) % mod
        if fv not in squares:
            continue
        vec = []
        for fac in facs3:
            fp = sum(c * Z ** i for i, c in enumerate(fac))
            r = resultant(Poly(fp, Z, domain='QQ'),
                          Poly(Z * (y * Z - 1), Z, domain='QQ'), Z)
            vec.append(vp_unit(Fraction(r), 3)[:2])
        mu3.add(tuple(vec))
    verdict269 = ('KILLED' if all(v == 1 for v in norms)
                  and all(x == (0, 0, 0) for row in lam3 for x in row)
                  else 'LIVE')
    print(f'269 norms_beta={norms} g_mod3_degs={degs3} lam3={lam3} '
          f'mu3={sorted(mu3)} verdict={verdict269}')

    # ---- 270: dyadic digit certificate C19 ----
    epoly = Poly(resultant(g, Poly(PI * Z ** 18 - 2, Z), Z), PI)
    ec = [Fraction(int(c)) for c in epoly.all_coeffs()[::-1]]
    ec = [c / ec[-1] for c in ec]
    assert epoly.degree() == 37 and all(c.denominator == 1 for c in ec)

    def v2_frac(a):
        v, a = 0, Fraction(a)
        while a and a % 2 == 0:
            a /= 2
            v += 1
        while a and a.denominator % 2 == 0:
            a *= 2
            v -= 1
        return v

    assert v2_frac(ec[0]) == 1 and all(v2_frac(c) >= 1 for c in ec[:-1])
    red_pi_mod8 = [int(-ec[i]) % 8 for i in range(n)]
    # pi in z-basis, columns pi^k, Bareiss solve beta_j -> pi basis
    red_z = [Fraction(-4)] * n
    zinv = [Fraction(-1)] * 36 + [Fraction(-1, 4)]
    assert mulmod_exact([Fraction(0), Fraction(1)] + [Fraction(0)] * 35,
                        zinv, red_z) == [Fraction(1)] + [Fraction(0)] * 36
    pi_z = [Fraction(2)] + [Fraction(0)] * 36
    for _ in range(18):
        pi_z = mulmod_exact(pi_z, zinv, red_z)
    cols, cur = [], [Fraction(1)] + [Fraction(0)] * 36
    for k in range(n):
        cols.append(cur)
        cur = mulmod_exact(cur, pi_z, red_z)
    L = max(c.denominator.bit_length() - 1 for col in cols for c in col)
    mat = [[int(cols[k][i] * (1 << L)) for k in range(n)]
           + [int(c19.betas_exact[j][i] * (1 << L)) for j in range(6)]
           for i in range(n)]
    prev = 1
    for k in range(n - 1):
        piv = max(range(k, n), key=lambda i: abs(mat[i][k]))
        assert mat[piv][k] != 0
        mat[k], mat[piv] = mat[piv], mat[k]
        for i in range(k + 1, n):
            for j in range(k + 1, n + 6):
                mat[i][j] = (mat[i][j] * mat[k][k]
                             - mat[i][k] * mat[k][j]) // prev
            mat[i][k] = 0
        prev = mat[k][k]
    betas_pi = []
    for j in range(6):
        x = [Fraction(0)] * n
        for i in range(n - 1, -1, -1):
            x[i] = (Fraction(mat[i][n + j])
                    - sum(mat[i][k] * x[k] for k in range(i + 1, n))) / mat[i][i]
        betas_pi.append(x)
    for j in range(6):  # reconstruction check
        rec = [sum(betas_pi[j][k] * cols[k][i] for k in range(n))
               for i in range(n)]
        assert rec == c19.betas_exact[j]

    NN = 75

    def digits_of_coeffs(a):
        bits = [0] * NN
        for i, c in enumerate(a):
            if c == 0:
                continue
            vn = (abs(c.numerator) & -abs(c.numerator)).bit_length() - 1
            vd = (c.denominator & -c.denominator).bit_length() - 1
            v = vn - vd
            unit = ((abs(c.numerator) >> vn) % 8) \
                * pow((c.denominator >> vd) % 8, -1, 8) % 8
            if c.numerator < 0:
                unit = (-unit) % 8
            for t in range(3):
                val = i + 37 * (v + t)
                if val < 0:
                    assert not ((unit >> t) & 1), (i, c)
                elif val < NN and ((unit >> t) & 1):
                    bits[val] ^= 1
        return bits

    def mul_bits(A, B):
        pa, pb = [0] * n, [0] * n
        for val, b in enumerate(A):
            if b:
                pa[val % 37] += 1 << (val // 37)
        for val, b in enumerate(B):
            if b:
                pb[val % 37] += 1 << (val // 37)
        tmp = [0] * (2 * n)
        for i, x in enumerate(pa):
            if x:
                for j, y in enumerate(pb):
                    if y:
                        tmp[i + j] = (tmp[i + j] + x * y) % 8
        for k in range(len(tmp) - 1, n - 1, -1):
            c = tmp[k] % 8
            if c:
                for i in range(n):
                    tmp[k - n + i] = (tmp[k - n + i]
                                      + c * red_pi_mod8[i]) % 8
        bits = [0] * NN
        for i, a in enumerate(tmp[:n]):
            for u in range(3):
                if i + 37 * u < NN and ((a >> u) & 1):
                    bits[i + 37 * u] ^= 1
        return bits

    def is_square_bits(B):
        """(ok, first failing constraint digit or None)."""
        if B[0] != 1:
            return False, -1
        x = [0] * NN
        x[0] = 1
        for k in range(1, NN):
            sq = mul_bits(x, x)
            if k % 2 == 0 and k < 74:
                if sq[k] != B[k]:
                    x[k // 2] ^= 1
            elif sq[k] != B[k]:
                return False, k
        assert mul_bits(x, x) == B
        return True, None

    def bits_int(v):
        return digits_of_coeffs([Fraction(v)] + [Fraction(0)] * 36)

    assert is_square_bits(bits_int(1))[0]
    assert is_square_bits(bits_int(9))[0]
    assert is_square_bits(bits_int(17))[0]
    assert not is_square_bits(bits_int(-1))[0]
    assert not is_square_bits(bits_int(5))[0]
    assert not is_square_bits(digits_of_coeffs(
        [Fraction(1), Fraction(1)] + [Fraction(0)] * 35))[0]
    random.seed(1)
    for _ in range(5):
        x = [1] + [random.randrange(2) for _ in range(NN - 1)]
        assert is_square_bits(mul_bits(x, x))[0]
    beta_bits = [digits_of_coeffs(b) for b in betas_pi]

    def prod_bits(idxs):
        out = [1] + [0] * (NN - 1)
        for j in idxs:
            out = mul_bits(out, beta_bits[j])
        return out

    pass_slice, pass_square, fail_digits = [], [], {}
    for mask in range(64):
        c = tuple((mask >> j) & 1 for j in range(6))
        ok, fd = is_square_bits(prod_bits(
            [j for j in range(6) if c[j] ^ c19.d0[j]]))
        if ok:
            pass_slice.append(c)
        else:
            fail_digits[c] = fd
        if is_square_bits(prod_bits([j for j in range(6) if c[j]]))[0]:
            pass_square.append(c)
        assert is_square_bits(mul_bits(prod_bits(
            [j for j in range(6) if c[j]]),
            prod_bits([j for j in range(6) if c[j]])))[0]
    verdict270 = ('LIVE' if pass_slice == [c19.d0]
                  and pass_square == [zero] else 'KILLED')
    print(f'270 pass_slice={pass_slice} beta_c_square={pass_square} '
          f'fail_digit_hist={sorted(fail_digits.values())} '
          f'verdict={verdict270}')

    # ---- 271: separator census C19 p<=500 ----
    missing = [tuple((m >> j) & 1 for j in range(6)) for m in range(64)
               if ((m >> 4) & 1) ^ ((m >> 5) & 1)]
    full_kill, comp_sep, kill_hist = [], [], {}
    for p in primes_upto(500):
        r = cache[p]
        if r is None:
            continue
        degs, lam, mu, facs, betas = r
        killed = sum(1 for c in missing if Slice.lam_of(lam, c) not in mu)
        kill_hist[killed] = kill_hist.get(killed, 0) + 1
        if killed == 32:
            full_kill.append(p)
        for i, d in enumerate(degs):
            if {Slice.lam_of(lam, c)[i] for c in missing}.isdisjoint(
                    {v[i] for v in mu}):
                comp_sep.append((p, d, i))
    verdict271 = ('LIVE_NEGATIVE' if full_kill == [7]
                  and comp_sep == [(7, 18, 3)] else 'KILLED')
    print(f'271 full_kill_primes={full_kill} component_separators={comp_sep} '
          f'kill_hist={dict(sorted(kill_hist.items()))} verdict={verdict271}')

    print(f'RESULT lane130a_moonshot267_271 m267={verdict267} '
          f'survivors267={len(surv200)} m268_exact={sorted(exact)} '
          f'm268_phantom={phantom} m269={verdict269} m270={verdict270} '
          f'm271={verdict271} span=5/6->5/6 delta_paid=t9_only '
          f'promotions=0 closes=0 grh=1 elapsed={time.time()-T0:.1f}s')
    print('EXIT:0')


if __name__ == '__main__':
    main()
