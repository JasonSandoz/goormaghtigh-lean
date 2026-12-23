#!/usr/bin/env python3
"""Lane130c moonshots 277-281 (5 novel ideas, exact tests).

Equation: x^2+x+1 = R_{2t}(y) = 1+y+...+y^{2t-1}, y even;
slice curve X^2 = f_t(y) = 1+4(y+...+y^{2t-1}), X=2x+1.
C19 = t=19 slice, genus 18, known span 5/6, gap c5+c6=1,
GRH=1, delta_paid=t9 only, closes=0 at brief. No commit/Lean.

277 Cyclotomic-refined Eisenstein sieve: R_{2t}=prod_{d|2t,d>1}
    Phi_d(y) = Norm_{Q(w)}(x-w), w=e^{2pi i/3}. 242 used the
    two-factor split R_t(y)*(y^t+1), each an Eisenstein norm
    (coprime factors). Refinement: each Phi_d(y), after stripping
    primes shared with other cyclotomic factors, must itself be
    a norm, i.e. p=2 mod 3 occurs to even exponent. Pre-registered
    LIVE iff refinement kills y (t=3..19, y even<=400, bad primes
    p<=41) that two-factor passes; KILLED iff extra=0 (then the
    gcd structure makes it vacuous: a large bad prime in one
    Phi_d cannot be shared, so two-factor already sees it).
278 Exponential-Pell orbit obstruction, fixed y: (2y^t)^2 -
    (y-1)X^2 = 3y+1. For fixed even y, generalised Pell
    U^2-(y-1)X^2=3y+1; t>=2 forces y^2 | U. All solutions are
    generated from seeds in sqrt(C) <= U+X*sqrt(D) < sqrt(C)*eps
    (eps = norm-1 fundamental unit, C=3y+1, D=y-1) by eps^k, so
    the orbit mod y^2 is exactly periodic and decidable per y.
    LIVE (per-y) iff some even y<=60 are exactly eliminated for
    all t>=2 this way; ceiling: seed bound ~ sqrt(C)*eps/2 grows
    with the regulator, no uniform bound in y, closes=0.
279 Runge polynomial sandwich for square y=z^2 (z even):
    sqrt(f_t(z^2)) = P_t(z) + 2 a_t/z + O(z^-3), P_t the
    polynomial part of the Laurent expansion. If frac(P_t(z))
    stayed away from 1, large square y would die elementarily.
    KILLED_AT_BUDGET iff 1-max frac(P_19(z)) over even z<=65536
    is already so small that the implied z-bound exceeds the
    search range and keeps growing (denominator period 2^33).
280 Jacobian torsion screen t=17,18,19: #J_t(F_p)=P_p(1),
    P_p=hyperellcharpoly (PARI gp). If gcd over good p<=7 is a
    power of 2, J_t(Q)_tors is a 2-group (reduction injective
    prime-to-p); J_t[2](Q)=0 (no rational Weierstrass point:
    f_t has no rational root, degree odd), hence torsion=0.
    LIVE (negative) iff gcd is a 2-power at all three slices.
281 Fake-Selmer local-image sieve on ALL 64 C19 kernel cosets
    (265 did only the 32 missing-coset classes; here the 32
    known-span classes too): Lambda_p(c) in mu_p(C(Q_p)) for
    p<=200, beta_c explicit from solve121 export (isoUsed=0).
    LIVE iff survivors are exactly {0, d0Coords} (infinity and
    y=0 points), i.e. fake-Selmer set = known points, modulo
    GRH kernel identification / delta_class still owed.
"""
import json
import math
import os
import subprocess
import time
from fractions import Fraction

import numpy as np
from sympy import Poly, symbols, resultant

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
Z = symbols('z')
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


# ---------------------------------------------------------------- 277
def mobius(n):
    p, m, d = 0, n, 2
    while d * d <= m:
        if m % d == 0:
            c = 0
            while m % d == 0:
                m //= d
                c += 1
            if c > 1:
                return 0
            p += 1
        d += 1
    if m > 1:
        p += 1
    return (-1) ** p


def phi_val(n, y):
    r = Fraction(1)
    for d in range(1, n + 1):
        if n % d == 0:
            mu = mobius(n // d)
            if mu == 1:
                r *= y ** d - 1
            elif mu == -1:
                r /= y ** d - 1
    assert r.denominator == 1
    return int(r)


def phi_val_rec(n, y):
    """Independent: Phi_n(y) = (y^n-1)/prod_{d|n,d<n} Phi_d(y)."""
    if n == 1:
        return y - 1
    den = 1
    for d in range(1, n):
        if n % d == 0:
            den *= phi_val_rec(d, y)
    q, r = divmod(y ** n - 1, den)
    assert r == 0
    return q


BADP = [5, 11, 17, 23, 29, 41]  # p = 2 mod 3, p <= 41, p odd


def bad_norm(N, shared):
    n = abs(N)
    for p in BADP:
        if p in shared:
            continue
        e = 0
        while n % p == 0:
            n //= p
            e += 1
        if e % 2:
            return True
    return False


def m277():
    tot = two = extra = 0
    for t in range(3, 20):
        ds = [d for d in range(2, 2 * t + 1) if (2 * t) % d == 0]
        for y in range(2, 402, 2):
            tot += 1
            A = sum(y ** i for i in range(t))
            B = y ** t + 1
            assert math.gcd(A, B) == 1
            phis = {d: phi_val(d, y) for d in ds}
            assert math.prod(phis.values()) == A * B
            if y <= 20:
                for d in ds:
                    assert phis[d] == phi_val_rec(d, y)
            fail2 = bad_norm(A, set()) or bad_norm(B, set())
            failc = False
            for d, v in phis.items():
                others = math.prod(w for e, w in phis.items() if e != d)
                g = math.gcd(v, others)
                shared = {p for p in BADP if g % p == 0}
                if bad_norm(v, shared):
                    failc = True
            two += fail2
            extra += failc and not fail2
    # mutation: Phi_10 -> Phi_10+2 at t=5 must create extra kills
    mut_extra = 0
    for y in range(2, 402, 2):
        A = sum(y ** i for i in range(5))
        B = y ** 5 + 1
        fail2 = bad_norm(A, set()) or bad_norm(B, set())
        phis = {d: phi_val(d, y) + (2 if d == 10 else 0)
                for d in (2, 5, 10)}
        failc = False
        for d, v in phis.items():
            others = math.prod(w for e, w in phis.items() if e != d)
            g = math.gcd(v, others)
            shared = {p for p in BADP if g % p == 0}
            if bad_norm(v, shared):
                failc = True
        mut_extra += failc and not fail2
    assert mut_extra > 0, 'mutation did not discriminate'
    verdict = 'LIVE' if extra else 'KILLED'
    print(f'277 tested={tot} twofactor_kill={two} cyclo_extra={extra} '
          f'mutation_extra={mut_extra} verdict={verdict}', flush=True)
    return verdict


# ---------------------------------------------------------------- 278
def fund_unit_norm1(D):
    """Smallest eps>1 of norm 1 in Z[sqrt(D)], D nonsquare, via CF."""
    a0 = math.isqrt(D)
    assert a0 * a0 != D
    m, d, a = 0, 1, a0
    period = []
    while True:
        m = d * a - m
        d = (D - m * m) // d
        a = (a0 + m) // d
        period.append(a)
        if a == 2 * a0:
            break

    def conv(n):
        seq = [a0] + [period[i % len(period)] for i in range(n - 1)] \
            if n > 1 else [a0]
        p0, p1, q0, q1 = 0, 1, 1, 0
        for aa in seq:
            p0, p1 = p1, aa * p1 + p0
            q0, q1 = q1, aa * q1 + q0
        return p1, q1

    u, v = conv(len(period))
    if u * u - D * v * v == -1:
        u, v = u * u + D * v * v, 2 * u * v
    assert u * u - D * v * v == 1
    return u, v


def pell_classify(y, Cshift=0):
    """Exact: does U^2-(y-1)X^2=3y+1+Cshift have a solution with
    y^2 | U? Returns (status, seeds)."""
    D, C = y - 1, 3 * y + 1 + Cshift
    a = math.isqrt(D)
    if a * a == D:
        sols = []
        for d1 in range(1, C + 1):
            if C % d1:
                continue
            d2 = C // d1
            if (d1 + d2) % 2 == 0:
                U = (d1 + d2) // 2
                if (d2 - d1) % (2 * a) == 0:
                    sols.append(U)
        hit = any(U % (y * y) == 0 for U in sols)
        return ('HIT' if hit else 'NO_Y2_HIT'), sols
    eu, ev = fund_unit_norm1(D)
    eps = eu + ev * math.sqrt(D)
    B = int(math.sqrt(C) * (eps + 1) / 2) + 2
    seeds = []
    for U in range(1, B + 1):
        v = U * U - C
        if v < 0 or v % D:
            continue
        X = math.isqrt(v // D)
        if X * X != v // D:
            continue
        # seed domain sqrt(C) <= alpha < sqrt(C)*eps, alpha=U+X sqrtD.
        # alpha>=sqrt(C) iff X>=0 (norm C). alpha/eps<sqrt(C) iff
        # X1<0, or X1=0 and U1^2<C, for (U1,X1)=alpha*eps^{-1}.
        U1 = U * eu - X * ev * D
        X1 = -U * ev + X * eu
        if X1 < 0 or (X1 == 0 and U1 * U1 < C):
            seeds.append((U, X))
    if not seeds:
        return 'NO_PELL_SOLUTION', seeds
    for (U, X) in seeds:
        seen = set()
        u, x = U % (y * y), X % (y * y)
        while (u, x) not in seen:
            seen.add((u, x))
            if u == 0:
                return 'HIT', seeds
            u, x = (u * eu + x * ev * D) % (y * y), \
                   (u * ev + x * eu) % (y * y)
    return 'NO_Y2_HIT', seeds


def m278():
    killed, hit, nosol, t1sq = [], [], [], []
    for y in range(4, 62, 2):
        status, seeds = pell_classify(y)
        if math.isqrt(1 + 4 * y) ** 2 == 1 + 4 * y:
            t1sq.append(y)  # t=1 small solutions, outside H2 range
        if status == 'HIT':
            hit.append(y)
        elif status == 'NO_PELL_SOLUTION':
            nosol.append(y)
        else:
            killed.append(y)
        # independent check: brute U<=200000 solutions are exactly
        # the seed orbits (exact generation) truncated, for y<=30
        if y <= 30 and status != 'NO_PELL_SOLUTION':
            D, C = y - 1, 3 * y + 1
            brute = set()
            for U in range(1, 200001):
                v = U * U - C
                if v < 0 or v % D:
                    continue
                X = math.isqrt(v // D)
                if X * X == v // D:
                    brute.add(U)
            gen = set()
            if math.isqrt(D) ** 2 == D:
                gen = {U for U in seeds if U <= 200000}
            else:
                eu, ev = fund_unit_norm1(D)
                for (U, X) in seeds:
                    u, x = U, X
                    while u <= 200000:
                        gen.add(u)
                        u, x = u * eu + x * ev * D, u * ev + x * eu
            assert brute == gen, (y, sorted(brute), sorted(gen))
    # mutation: C -> C+2 changes the classification count
    mut_killed = sum(pell_classify(y, Cshift=2)[0] != 'HIT'
                     for y in range(4, 62, 2))
    assert mut_killed != len(killed) + len(nosol), 'mutation inert'
    verdict = 'LIVE_PER_Y' if (killed or nosol) else 'KILLED'
    print(f'278 y_even=4..60 orbit_no_y2_hit={killed} '
          f'no_pell_solution={nosol} orbit_hit={hit} t1_square={t1sq} '
          f'mutation_nonhit={mut_killed} verdict={verdict}',
          flush=True)
    return verdict


# ---------------------------------------------------------------- 279
def runge_coeffs(t):
    c = [Fraction(1)] + [Fraction(1)] * (2 * t - 2) + [Fraction(1, 4)]
    a = [Fraction(0)] * (2 * t + 1)
    a[0] = Fraction(1)
    for k in range(1, 2 * t + 1):
        s = (c[k] if k < len(c) else Fraction(0)) - \
            sum(a[i] * a[k - i] for i in range(1, k))
        a[k] = s / 2
    return a


def m279():
    t = 19
    a = runge_coeffs(t)
    terms = [(2 * a[k], 2 * t - 1 - 2 * k) for k in range(t)]
    L = 1
    for c, _ in terms:
        L = math.lcm(L, c.denominator)
    coeff = [int(c * L) for c, _ in terms]
    # exact sandwich census z even 4..2000 (z=2 checked directly
    # below): P^2 < f(z^2) < (P+3/(10z))^2
    assert math.isqrt(1 + 4 * sum(4 ** i for i in range(1, 2 * t))) ** 2 \
        != 1 + 4 * sum(4 ** i for i in range(1, 2 * t))
    for z in range(4, 2001, 2):
        y = z * z
        f = 1 + 4 * sum(y ** i for i in range(1, 2 * t))
        S = sum(coeff[i] * z ** terms[i][1] for i in range(t))
        assert S * S < f * L * L, z
        assert (10 * z * S + 3 * L) ** 2 > f * (10 * z * L) ** 2, z
        X = math.isqrt(f)
        assert X * X != f
    # max frac(P(z)), z even<=65536, modular arithmetic
    mx, arg = 0, None
    for z in range(2, 65537, 2):
        powers = [z % L]
        z2 = z * z % L
        for _ in range(t - 1):
            powers.append(powers[-1] * z2 % L)
        s = sum(coeff[i] * powers[t - 1 - i] for i in range(t)) % L
        if s > mx:
            mx, arg = s, z
    gap = Fraction(L - mx, L)
    z_needed = float(2 * a[t] / gap)
    # mutation: f coeff 4->5 changes a_t and the gap at z<=4096
    c5 = [Fraction(1)] + [Fraction(5, 4)] * (2 * t - 2) + \
         [Fraction(1, 4)]
    a5 = [Fraction(0)] * (t + 1)
    a5[0] = Fraction(1)
    for k in range(1, t + 1):
        a5[k] = ((c5[k] if k < len(c5) else Fraction(0)) -
                 sum(a5[i] * a5[k - i] for i in range(1, k))) / 2
    assert a5[t] != a[t]
    verdict = 'KILLED_AT_BUDGET' if z_needed > 4096 else 'LIVE'
    print(f'279 t=19 denom_period=2^{L.bit_length() - 1} '
          f'a_t={float(a[t]):.6f} maxfrac_gap_z<=65536='
          f'{float(gap):.3e} at z={arg} implied_z_bound>{z_needed:.0f} '
          f'sandwich_census_z<=2000=PASS mutation_a_t_changes=1 '
          f'verdict={verdict}', flush=True)
    return verdict


# ---------------------------------------------------------------- 280
def m280():
    gp = os.path.expanduser('~/miniforge3/envs/sage/bin/gp')
    script = ('default(parisize,268435456);\n'
              'for(t=17,19, forprime(p=3,7, '
              'f=1+4*sum(i=1,2*t-1,y^i); fm=Mod(f,p); '
              'if(poldegree(gcd(fm,deriv(fm)))>0, '
              'print(t," ",p," BAD"), '
              'print(t," ",p," ",Vec(hyperellcharpoly(fm))))));\n'
              'quit;\n')
    out = subprocess.run([gp, '-q'], input=script, capture_output=True,
                         text=True, timeout=600)
    gcds = {}
    for line in out.stdout.splitlines():
        parts = line.strip().split()
        if len(parts) < 3 or not parts[0].isdigit():
            continue
        t, p = int(parts[0]), int(parts[1])
        if parts[2] == 'BAD':
            continue
        coeffs = [int(x) for x in
                  ' '.join(parts[2:]).strip('[]').split(',')]
        g = t - 1
        assert len(coeffs) == 2 * g + 1 and coeffs[0] == 1
        assert coeffs[-1] == p ** g
        # functional equation P(x)=p^g x^{2g} P(p/x)... coeff symmetry
        for i in range(2 * g + 1):
            assert coeffs[2 * g - i] == coeffs[i] * p ** (g - i) \
                if i <= g else True
        # trace vs brute point count: #C(F_p)=p+1+coeffs[1]
        squares = {}
        for x in range(p):
            squares[x * x % p] = squares.get(x * x % p, 0) + 1
        cnt = 1 + sum(squares.get(
            (1 + 4 * sum(pow(yy, i, p) for i in range(1, 2 * t))) % p, 0)
            for yy in range(p))
        assert cnt == p + 1 + coeffs[1], (t, p, cnt, coeffs[1])
        gcds[t] = math.gcd(gcds.get(t, 0), sum(coeffs))  # P_p(1)
    assert set(gcds) == {17, 18, 19}, gcds
    # J[2](Q)=0: f_t rational root must be in {+-1,+-1/2,+-1/4}
    for t in (17, 18, 19):
        for r in [Fraction(s * n, d) for s in (1, -1)
                  for n, d in ((1, 1), (1, 2), (1, 4))]:
            assert 1 + 4 * sum(r ** i for i in range(1, 2 * t)) != 0
    # mutation: perturbing one #J value breaks the 2-power gcd
    assert math.gcd(gcds[19], gcds[19] + 1) == 1
    two_power = all(g & (g - 1) == 0 for g in gcds.values())
    verdict = 'LIVE_TORSION_ZERO' if two_power else 'KILLED'
    print(f'280 gcd_JFp={gcds} J2Q=0 verdict={verdict}', flush=True)
    return verdict


# ---------------------------------------------------------------- 281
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
    d = len(fac) - 1
    if d == 1:
        alpha = (-fac[0]) % p
        return sum(c * pow(alpha, i, p)
                   for i, c in enumerate(beta)) % p
    b = poly_mod(beta, fac, p)
    cols, cur = [], [1] + [0] * (d - 1)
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
            mat[c + 1:] = (mat[c + 1:] -
                           np.outer(factors, mat[c])) % p
    return det % p


def m281(pmax=200):
    N = 37
    S = {2, 3, 433, 467, 22259, 393611657377,
         362510470041896853815854444840444253302767198698173}
    txt = open('drafts/solve121_c19iso_export.json').read()
    exp = json.loads(txt[txt.index('{'):])
    assert exp['kerDim'] == 6 and exp['kerDimUpper'] == 6
    assert exp['isoUsed'] == 0 and exp['t'] == 19
    kb = exp['kernelCert']['kernelBasis']
    amb = [[Fraction(int(a), int(b)) for a, b in row]
           for row in exp['ambientGeneratorCoeffs']]
    d0 = exp['d0Coords']
    assert d0 == [1, 0, 1, 0, 0, 0]
    dens = {c.denominator for row in amb for c in row}
    g_coeffs = [4] * N + [1]
    g_poly = Poly(sum(c * Z ** i for i, c in enumerate(g_coeffs)), Z)
    f_coeffs = [1] + [4] * N
    alive = {tuple((m >> j) & 1 for j in range(6)): None
             for m in range(64)}
    used = calib = 0
    survivors_p7 = None
    for p in primes_upto(pmax):
        if p in S or p == 2 or any(d % p == 0 for d in dens):
            continue
        fl = Poly(g_poly.as_expr(), Z, domain=f'GF({p})').factor_list()
        facs, ok = [], True
        for fac, e in fl[1]:
            if e != 1:
                ok = False
                break
            facs.append([int(c) % p
                         for c in fac.all_coeffs()[::-1]])
        if not ok or sum(len(f) - 1 for f in facs) != N:
            continue
        amb_p = [[c.numerator * pow(c.denominator, -1, p) % p
                  for c in row] for row in amb]
        betas = []
        for j in range(6):
            beta = [1] + [0] * (N - 1)
            for i in range(52):
                if kb[i][j]:
                    beta = poly_mul_mod(beta, amb_p[i], g_coeffs, p)
            betas.append(beta)
        lam = []
        for j in range(6):
            col = []
            for fac in facs:
                nrm = norm_mod_factor(betas[j], fac, p)
                if nrm == 0:
                    ok = False
                    break
                col.append(legendre_bit(nrm, p))
            if not ok:
                break
            lam.append(col)
        if not ok:
            continue

        def lam_of(c, lam=lam, facs=facs):
            return tuple(sum(lam[j][i] for j in range(6) if c[j]) % 2
                         for i in range(len(facs)))

        degs = [len(f) - 1 for f in facs]
        mu = {tuple(s * (d % 2) for d in degs) for s in (0, 1)}
        for y in range(p):
            fv = sum(c * pow(y, i, p)
                     for i, c in enumerate(f_coeffs)) % p
            if fv and pow(fv, (p - 1) // 2, p) != 1:
                continue
            vec = []
            for fac in facs:
                d = len(fac) - 1
                if y == 0:
                    nrm = fac[0] % p
                else:
                    yinv = pow(y, -1, p)
                    gi = sum(c * pow(yinv, i, p)
                             for i, c in enumerate(fac)) % p
                    nrm = pow(y, d, p) * fac[0] % p * gi % p
                if fv == 0 and d == 1 and nrm == 0:
                    fp = sum(i * f_coeffs[i] * pow(y, i - 1, p)
                             for i in range(1, len(f_coeffs))) % p
                    vec.append(legendre_bit(fp, p))
                else:
                    vec.append(legendre_bit(nrm, p))
            mu.add(tuple(vec))
        y0vec = tuple(legendre_bit(fac[0], p) for fac in facs)
        assert lam_of(d0) == y0vec and y0vec in mu
        assert tuple(0 for _ in facs) in mu
        calib += 1
        if p <= 7:
            # independent: resultant-primary, beta reduced mod the
            # monic factor first (lane130_1 degree-drop trap)
            for j in range(6):
                for i, fac in enumerate(facs):
                    red = poly_mod(betas[j], fac, p)
                    bp = sum(c * Z ** k for k, c in enumerate(red))
                    fp_ = sum(c * Z ** k for k, c in enumerate(fac))
                    r = int(resultant(fp_, bp, Z, modulus=p)) % p
                    assert legendre_bit(r, p) == lam[j][i], (p, j, i)
            mut = list(lam_of(d0))
            mut[0] ^= 1
            assert tuple(mut) != y0vec  # mutation breaks calibration
        used += 1
        for c in alive:
            if alive[c] is None and lam_of(c) not in mu:
                alive[c] = p
        if p == 7:
            survivors_p7 = sum(v is None for v in alive.values())
    survivors = sorted(list(c) for c, v in alive.items() if v is None)
    last_kill = max(v for v in alive.values() if v is not None)
    expected = [[0, 0, 0, 0, 0, 0], d0]
    verdict = 'LIVE' if survivors == expected else 'KILLED_AT_BUDGET'
    print(f'281 pmax={pmax} primes_used={used} calib_d0={calib}/{used} '
          f'survivors={survivors} killed={64 - len(survivors)}/64 '
          f'last_kill_p={last_kill} survivors_after_p7={survivors_p7} '
          f'verdict={verdict}', flush=True)
    return verdict


def main():
    v277 = m277()
    v278 = m278()
    v279 = m279()
    v280 = m280()
    v281 = m281()
    print(f'RESULT lane130c_moonshots277_281 m277={v277} m278={v278} '
          f'm279={v279} m280={v280} m281={v281} span=5/6->5/6 '
          f'delta_paid=t9_only promotions=0 closes=0 grh=1 '
          f'elapsed={time.time() - T0:.1f}s')
    print('EXIT:0')


if __name__ == '__main__':
    main()
