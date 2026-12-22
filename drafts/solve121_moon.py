#!/usr/bin/env python3
"""Solve121 moonshot (lane9): structured-u divisor hunt at C19.

Context: C19: X^2=f(y)=1+4y+...+4y^37, genus 18, known span 5/6 in
the computed GRH-conditional kernel (kerDim=6, isoUsed=1,
kerDimUpper=7), missing phi=c5+c6=1 (kernel indices 4,5).
delta_paid=0, closes=0, GRH=1.  Moonshots 1-244 avoided (239-241
v-first boxes, 240 quadratic-field v, 242 Eisenstein sieve, 243
continued fractions, 244 saturation, 245 rational v=a/b, 246
q-saturation, 247 Richelot, 248 audit, 249 in flight elsewhere):
grep for binomial/scaled-cyclotomic u and for large-height
quadratic-line u=(y-r)^2-c found no prior lane.  Mumford dense
boxes on record are deg2 |a|,|b|<=200 (mumford_gap, run
unadjudicated), deg3<=16, deg4<=8, deg5<=3; sparse deg17 w7
exhausted (crack102).  This lane searches structured u families
whose coefficients/height are far outside those boxes, exploiting
collapse of the geometric sum f(y) when y satisfies a binomial or
scaled-cyclotomic relation, resp. a 1-parameter quadratic/cubic
line where a norm-Legendre sieve reaches height 10^6.

Angle: a monic u (deg<=18) with v^2 = f mod u, v in Q[y], gives a
rational divisor class D_u; raising iff phi(D_u)=1.  Necessary:
Norm_{Q[y]/(u)}(f mod u) is a rational square (0 allowed =
ramified u|f).  Arms, pre-registered whole:

 A) Binomial / scaled-cyclotomic u: irreducible factors over Z of
    y^k-c, k=2..60, c in [-8,8]\\{0} (c=1 = orbit positive
    controls Phi_5,Phi_7 from k=35), deg u<=18; plus monic scaled
    cyclotomics u = r^-phi(k) Phi_k(r y) for
    r in {2,3,1/2,1/3,3/2,2/3,-2,-1/2}, k=3..48, phi(k)<=18.
    Exact norm-square filter, exact v reconstruction, own
    division check u | v^2-f over Q, phi scoring.
 B) Quadratic lines u=(y-r)^2-c, r in {-3,...,3},
    c=1..1,000,000, c nonsquare (separable, irreducible over Q
    iff c nonsquare; c square = rational points, excluded).
    Norm-Legendre sieve: N(c)=Norm(f mod u) must be a square in
    Z, so (N(c)/p) != -1 for every prime p.  N(c) mod p depends
    only on c mod p; computed for all residues mod p vectorised
    (numpy), primes p<=97, p odd.  Survivors exact-tested
    (norm square + crack4.solve_v trace conditions + division).
 C) Cubic line u=y^3-c, c in [-100000,100000]\\{0}, c not a cube
    (irreducible), same norm-Legendre sieve (det of mult-by-w
    mod p), survivors exact norm + reconstruct_v + division.

Criterion pre-registered: LIVE iff an exact-verified hit has
phi=1; KILLED for exactly these spaces iff none.  Hits with
kernel coords None (delta outside exported ambient) are counted
separately as anomalies, never as raising and never silently
dropped.  Absence proves nothing outside these families.
Controls: orbit Phi_5/Phi_7 hits phi=0 (arm A); t=18 Phi_3 exact
hit v=2y+1 through the same exact stage; sieve-alive superset of
exact norm-square c<=2000 at r=0 (sieve never kills a square
norm); mutation of a control v fails division.  No Lean, no
Magma, no git.  Slice(19) scoring reuses mumford_gap/orbit_coords
(GRH-conditional kernel; phi asserted 0 on D0+orbit base).
"""
import os
import sys
import time
from fractions import Fraction
from math import isqrt

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

from mumford_gap import Slice, remainder_mod_monic, reconstruct_v, det_int  # noqa: E402
from crack4 import solve_v  # noqa: E402
from sympy import Poly, symbols, factor_list, cyclotomic_poly, totient  # noqa: E402

Y = symbols('y')
T0 = time.time()
PRIMES = [3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53,
          59, 61, 67, 71, 73, 79, 83, 89, 97]


def log(m):
    print(f'[{time.time()-T0:7.1f}s] {m}', flush=True)


def f_coeffs(t=19):
    return [1] + [4] * (2 * t - 1)


def rem_mod(u, t=19):
    """f_t mod monic u (coeffs low->high, int/Fraction) -> list deg u."""
    m = len(u) - 1
    cur = [Fraction(0)] * m
    cur[0] = Fraction(1)
    acc = [Fraction(0)] * m
    for coeff in f_coeffs(t):
        for i in range(m):
            acc[i] += coeff * cur[i]
        top = cur[m - 1]
        nxt = [Fraction(0)] * m
        for i in range(m - 1, 0, -1):
            nxt[i] = cur[i - 1] - top * u[i]
        nxt[0] = -top * u[0]
        cur = nxt
    return acc


def mul_mod(x, yv, u):
    m = len(u) - 1
    prod = [Fraction(0)] * (2 * m - 1)
    for i, xi in enumerate(x):
        if xi:
            for j, yj in enumerate(yv):
                if yj:
                    prod[i + j] += xi * yj
    for k in range(len(prod) - 1, m - 1, -1):
        c = prod[k]
        if c:
            for j in range(m):
                prod[k - m + j] -= c * u[j]
    return prod[:m]


def norm_exact(w, u):
    """Norm of w in Q[y]/(u): exact, fraction-free (scaled Bareiss).
    (Fraction Gaussian elimination was the first-run bottleneck at
    deg 18; det_int is mumford_gap's exact Bareiss.)"""
    from math import gcd
    m = len(u) - 1
    cols, cur = [], list(w)
    yv = [Fraction(0)] * m
    if m > 1:
        yv[1] = Fraction(1)
    for _ in range(m):
        cols.append(cur)
        cur = mul_mod(cur, yv, u)
    L = 1
    for col in cols:
        for x in col:
            L = L * x.denominator // gcd(L, x.denominator)
    mat = [[int(cols[j][i] * L) for j in range(m)] for i in range(m)]
    return Fraction(det_int(mat), L ** m)


def is_square_frac(x):
    if x < 0:
        return False
    n, d = x.numerator, x.denominator
    return isqrt(n) ** 2 == n and isqrt(d) ** 2 == d


def divides(u, v, t=19):
    """Own exact check u | v^2 - f_t over Q."""
    num = [Fraction(-c) for c in f_coeffs(t)]
    for i, xi in enumerate(v):
        for j, xj in enumerate(v):
            while i + j >= len(num):
                num.append(Fraction(0))
            num[i + j] += xi * xj
    m = len(u) - 1
    rem = num[:]
    for k in range(len(rem) - 1, m - 1, -1):
        c = rem[k]
        if c:
            for j in range(m + 1):
                rem[k - m + j] -= c * u[j]
    return all(x == 0 for x in rem[:m])


def exact_hits(u, t=19):
    """All v (Fraction lists) with v^2=f_t mod u; [] if none.
    Ramified w=0 returns [[0]]-style zero v."""
    u = [Fraction(c) for c in u]
    w = rem_mod(u, t)
    if all(x == 0 for x in w):
        return [[Fraction(0)]], w, Fraction(0)
    nrm = norm_exact(w, u)
    if not is_square_frac(nrm):
        return [], w, nrm
    if len(u) - 1 > 10:
        # reconstruct_v enumerates 2^m sign patterns: unusable at
        # m=18 (first run timed out there).  The only deg>5
        # norm-pass candidates in arm A are u=Phi_19 / Phi_38
        # (asserted pattern below) with w constant c0.  K=Q(zeta_19)
        # has cyclic Galois group of order 18, hence a unique
        # quadratic subfield Q(sqrt(-19)); sqrt(c0) in K iff c0 or
        # c0/(-19) is a rational square.  Anything else fails loud.
        assert all(x == 0 for x in w[1:]), (u, w)
        assert len(u) == 19 and all(abs(c) == 1 for c in u), u
        c0 = w[0]
        if is_square_frac(c0):
            r = Fraction(isqrt(c0.numerator), isqrt(c0.denominator))
            vs = [[r], [-r]]
        elif is_square_frac(c0 / -19):
            raise AssertionError(('sqrt in quadratic subfield, '
                                  'reconstruction owed', u, c0))
        else:
            vs = []
    elif len(u) == 3 and all(c.denominator == 1 for c in u):
        a, b = int(u[1]), int(u[0])
        vs = [[Fraction(d), Fraction(c)] for c, d in solve_v(a, b, int(w[1]), int(w[0]))]
    else:
        vs = reconstruct_v(t, [c if c.denominator != 1 else int(c) for c in u],
                           [c if c.denominator != 1 else int(c) for c in w]) or []
        vs = [[Fraction(c) for c in v] for v in vs]
    for v in vs:
        assert divides(u, v, t), (u, v, t)
    return vs, w, nrm


# ---------- arm A ----------
def arm_a_candidates():
    seen = {}
    for k in range(2, 61):
        for c in range(-8, 9):
            if c == 0:
                continue
            poly = Poly(Y ** k - c, Y)
            for fac, exp in factor_list(poly)[1]:
                coeffs = [int(x) for x in fac.all_coeffs()[::-1]]
                if len(coeffs) - 1 > 18 or coeffs[-1] != 1:
                    continue
                seen.setdefault(tuple(coeffs), f'binomial k={k} c={c}')
    for r in [Fraction(2), Fraction(3), Fraction(1, 2), Fraction(1, 3),
              Fraction(3, 2), Fraction(2, 3), Fraction(-2), Fraction(-1, 2)]:
        for k in range(3, 49):
            if int(totient(k)) > 18:
                continue
            phi = Poly(cyclotomic_poly(k, Y), Y)
            coeffs = [Fraction(int(x)) * r ** i
                      for i, x in enumerate(phi.all_coeffs()[::-1])]
            # monic: leading coeff r^phi; divide through
            lead = coeffs[-1]
            coeffs = tuple(c / lead for c in coeffs)
            seen.setdefault(coeffs, f'scaled-cyclo k={k} r={r}')
    return seen


# ---------- sieve arms B/C ----------
def norm_mod_p_quad(r, p):
    """N(c) mod p for c=0..p-1, u=(y-r)^2-c=y^2-2r y+(r^2-c), t=19.
    Vectorised over c residues. Returns int array length p."""
    c = np.arange(p, dtype=np.int64)
    a = (-2 * r) % p
    b = (r * r - c) % p
    # cur = y^k = P*y+Q ; acc = f mod u = A*y+B
    P = np.zeros(p, dtype=np.int64)
    Q = np.ones(p, dtype=np.int64)
    A = np.zeros(p, dtype=np.int64)
    B = np.zeros(p, dtype=np.int64)
    for coeff in f_coeffs():
        A = (A + coeff * P) % p
        B = (B + coeff * Q) % p
        # y*(P y+Q) = P y^2+Q y = P(-a y-b)+Q y
        P, Q = (Q - a * P) % p, (-b * P) % p
    return (B * B - a * A * B + b * A * A) % p


def norm_mod_p_cubic(p):
    """N(c) mod p for c=0..p-1, u=y^3-c. Vectorised over residues."""
    c = np.arange(p, dtype=np.int64)
    # state vectors in basis 1,y,y^2; mul by y: (x0,x1,x2)->(c x2, x0, x1)
    cur = [np.ones(p, dtype=np.int64), np.zeros(p, dtype=np.int64),
           np.zeros(p, dtype=np.int64)]
    acc = [np.zeros(p, dtype=np.int64) for _ in range(3)]
    for coeff in f_coeffs():
        for i in range(3):
            acc[i] = (acc[i] + coeff * cur[i]) % p
        cur = [(c * cur[2]) % p, cur[0], cur[1]]
    w = acc
    yw = [(c * w[2]) % p, w[0], w[1]]
    y2w = [(c * yw[2]) % p, yw[0], yw[1]]
    cols = [w, yw, y2w]
    # det of matrix with columns cols, entries mod p (int64: p<=97,
    # products of 3 entries <= 97^3 ~ 9e5, sums fine)
    det = np.zeros(p, dtype=np.int64)
    import itertools as _it
    for perm in _it.permutations(range(3)):
        inv = sum(1 for i in range(3) for j in range(i + 1, 3)
                  if perm[i] > perm[j])
        term = np.ones(p, dtype=np.int64)
        for j in range(3):
            term = term * cols[j][perm[j]]
        det += (-1 if inv % 2 else 1) * term
    return det % p


def legendre_bad(norms, p):
    """True where (N/p) = -1 (N not a square in Z)."""
    return np.array([pow(int(n), (p - 1) // 2, p) == p - 1 for n in norms])


def sieve(norm_fn, values):
    """values: int array of parameters. Returns alive boolean array."""
    alive = np.ones(len(values), dtype=bool)
    for p in PRIMES:
        bad = legendre_bad(norm_fn(p), p)
        alive &= ~bad[np.mod(values, p)]
        if not alive.any():
            break
    return alive


def main():
    hits = []          # (arm, u, v, phi or None, kernel or None, tag)
    anomalies = 0

    # controls first (exact stage, other slice + mutation)
    vs, w, nrm = exact_hits([1, 1, 1], t=18)
    assert [Fraction(1), Fraction(2)] in vs, vs
    assert not divides([Fraction(1)] * 3, [Fraction(2), Fraction(2)], t=18)
    log('control t18 Phi3 v=2y+1 exact=1 mutation_rejected=1')

    # sieve soundness control: alive superset of exact norm-square c
    vals = np.arange(1, 2001, dtype=np.int64)
    alive = sieve(lambda p: norm_mod_p_quad(0, p), vals)
    sq = []
    for c in range(1, 2001):
        u = [Fraction(-c), Fraction(0), Fraction(1)]
        ww = rem_mod(u)
        if is_square_frac(norm_exact(ww, u)):
            sq.append(c)
    assert all(alive[c - 1] for c in sq), sq
    # non-vacuous calibration: sieve norm mod p == exact norm mod p
    for r in (-3, 0, 2):
        for c in (1, 2, 5, 17, 100, 999):
            u = [Fraction(r * r - c), Fraction(-2 * r), Fraction(1)]
            exact_n = norm_exact(rem_mod(u), u)
            assert exact_n.denominator == 1
            for pp in (3, 7, 31, 97):
                assert int(norm_mod_p_quad(r, pp)[c % pp]) == \
                    int(exact_n) % pp, (r, c, pp)
    for c in (-100, -2, 2, 7, 1000):
        u = [Fraction(-c), Fraction(0), Fraction(0), Fraction(1)]
        exact_n = norm_exact(rem_mod(u), u)
        assert exact_n.denominator == 1
        for pp in (3, 7, 31, 97):
            assert int(norm_mod_p_cubic(pp)[c % pp]) == \
                int(exact_n) % pp, (c, pp)
    log(f'control sieve_sound r=0 c<=2000 exact_norm_square={sq} '
        f'alive={int(alive.sum())} norm_mod_p_eq_exact=1')

    sl = Slice(19)
    assert sl.ker_dim == 6
    assert sl.d0_coords[4] ^ sl.d0_coords[5] == 0
    assert all(c[4] ^ c[5] == 0 for c in sl.orbit_kernel)
    log(f'slice kerDim=6 orbit_span={sl.span_kernel} phi_base_all0=1')

    def score(arm, u, v, tag):
        nonlocal anomalies
        uf = [Fraction(c) for c in u]
        _, kernel = sl.coords_of_beta(sl.beta_of_u(uf))
        phi = None if kernel is None else kernel[4] ^ kernel[5]
        if kernel is None:
            anomalies += 1
        hits.append((arm, [str(c) for c in uf], [str(c) for c in v],
                     phi, kernel, tag))
        log(f'HIT arm={arm} tag={tag} u={[str(c) for c in uf]} '
            f'v={[str(c) for c in v]} kernel={kernel} phi={phi}')

    # arm A
    cand = arm_a_candidates()
    a_norm_pass = 0
    for u_key, tag in sorted(cand.items(), key=lambda kv: (len(kv[0]), kv[1])):
        u = [Fraction(c) for c in u_key]
        w = rem_mod(u)
        if all(x == 0 for x in w):
            score('A', u, [Fraction(0)], tag + ' ramified')
            continue
        if not is_square_frac(norm_exact(w, u)):
            continue
        a_norm_pass += 1
        vs, _, _ = exact_hits(u)
        for v in vs:
            score('A', u, v, tag)
    log(f'armA candidates={len(cand)} norm_pass={a_norm_pass} '
        f'hits_so_far={len(hits)}')
    # positive controls must be present with phi=0
    ctrl = [h for h in hits if h[1] in (['1', '1', '1', '1', '1'],
                                        ['1', '1', '1', '1', '1', '1', '1'])]
    assert len(ctrl) >= 2 and all(h[3] == 0 for h in ctrl), ctrl
    log(f'control armA orbit Phi5/Phi7 hits={len(ctrl)} phi0=1')

    # arm B
    b_tested = b_alive = b_norm_pass = 0
    for r in range(-3, 4):
        values = np.arange(1, 1_000_001, dtype=np.int64)
        alive = sieve(lambda p, r=r: norm_mod_p_quad(r, p), values)
        # exclude square c (reducible u / rational points)
        sq_mask = np.zeros(len(values), dtype=bool)
        sq_mask[[i * i - 1 for i in range(1, 1001)]] = True
        alive &= ~sq_mask
        b_tested += len(values) - 1000
        b_alive += int(alive.sum())
        for c in values[alive]:
            c = int(c)
            u = [Fraction(r * r - c), Fraction(-2 * r), Fraction(1)]
            w = rem_mod(u)
            if not all(x == 0 for x in w) and \
                    not is_square_frac(norm_exact(w, u)):
                continue
            b_norm_pass += 1
            vs, _, _ = exact_hits(u)
            for v in vs:
                score('B', u, v, f'r={r} c={c}')
        log(f'armB r={r} alive={int(alive.sum())} hits_so_far={len(hits)}')

    # arm C
    values = np.array([c for c in range(-100_000, 100_001) if c != 0],
                      dtype=np.int64)
    alive = sieve(norm_mod_p_cubic, values)
    cubes = {i ** 3 for i in range(-47, 48)}
    c_alive = 0
    c_norm_pass = 0
    for c, al in zip(values, alive):
        if not al or int(c) in cubes:
            continue
        c_alive += 1
        u = [Fraction(-int(c)), Fraction(0), Fraction(0), Fraction(1)]
        w = rem_mod(u)
        if not all(x == 0 for x in w) and \
                not is_square_frac(norm_exact(w, u)):
            continue
        c_norm_pass += 1
        vs, _, _ = exact_hits(u)
        for v in vs:
            score('C', u, v, f'c={int(c)}')
    log(f'armC tested={len(values)-len(cubes)+1} alive={c_alive} '
        f'norm_pass={c_norm_pass} hits_so_far={len(hits)}')

    raising = [h for h in hits if h[3] == 1]
    verdict = 'LIVE' if raising else 'KILLED'
    for h in hits:
        print('hit', h)
    print(f'RESULT solve121_moon armA_candidates={len(cand)} '
          f'armA_norm_pass={a_norm_pass} armB_tested={b_tested} '
          f'armB_alive={b_alive} armB_norm_pass={b_norm_pass} '
          f'armC_alive={c_alive} armC_norm_pass={c_norm_pass} '
          f'hits={len(hits)} raising={len(raising)} '
          f'anomalies_outside_ambient={anomalies} '
          f'c19_span=5/6->{"6/6" if raising else "5/6"} '
          f'isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 '
          f'verdict={verdict}')
    print(f'EXIT:0 elapsed={time.time()-T0:.1f}s')


if __name__ == '__main__':
    main()
