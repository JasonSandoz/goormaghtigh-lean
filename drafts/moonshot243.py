#!/usr/bin/env python3
"""Moonshot243: function-field continued fraction / infrastructure
baby-steps at C19 (span 5/6, missing phi=c5+c6=1).

NEW angle, distinct from 230-242 (p-adic L, Weil, Brauer-Manin,
height, mod-2 Galois, S-unit, quadratic Chabauty, zero-density,
Hasse-Weil, v-first 239-241, Eisenstein sieve 242): deterministic
reduced divisors from the continued fraction of sqrt(F), not a
coefficient box and not a v-first factorisation search.  Grep of
drafts/moonshot2*.md for continued fraction|infrastructure|
baby-step|complete quotient finds only lane114_moonshot228
(real continued fractions / Baker constant, unrelated).

Setup: C19: X^2=f(y)=1+4y+...+4y^37, genus 18.  Substitute
z=1/y, W=X/y^19:  W^2=F(z)=z^38+4z^37+...+4z (deg 38, two points
at z=infinity, i.e. y=0, X=+-1).  Continued fraction of sqrt(F)
in Q((1/z)): complete quotients alpha_k=(P_k+sqrt(F))/Q_k,
P_{k+1}=a_k Q_k-P_k, Q_{k+1}=(F-P_{k+1}^2)/Q_k,
a_{k+1}=floor((P_{k+1}+sqrt(F))/Q_{k+1}) computed exactly as
poly-division (P_{k+1}+P_0)/Q_{k+1}, P_0=poly part of sqrt(F).
Each Q_k (deg<=18=g for k>=2) is a reduced Mumford u-coordinate
in z; u_y = monic reciprocal of Q_k is the y-coordinate Mumford
u (finite points; z=0 roots contribute the ramified y=infinity
point and drop out of u_y, exactly compensating the degree).
v_y = (y^19 P_k(1/y)) mod u_y, exact-checked v_y^2=f mod u_y
for k=2..5.  Scoring: full Slice.coords_of_beta kernel coords
(crack33 base, GRH-conditional kernel kerDim=6, isoUsed=1),
phi=c5+c6 (indices 4,5), annihilator asserted [[0,0,0,0,1,1]].

Kill/live criterion (pre-registered): LIVE iff some k<=40 has
phi=1 (then exact Mumford pair + span recompute would give the
missing generator, still owing iso/saturation/Coleman/delta).
KILLED for this cycle iff phi=0 for all k<=40.  Structural risk
stated up front: infrastructure theory predicts the reduced
divisors D_k lie in the principal cycle, [D_k-g*inf_+] a multiple
of [inf_- - inf_+] = [(0,-1)-(0,1)] = -2[D0] (since
(0,1)+(0,-1)~2*inf_y), hence D_k in 2J(Q), kernel coords 0,
phi=0 -- the computation tests exactly this prediction on
divisors whose coefficients (thousands of digits by k=40) lie
outside every searched box.  delta_paid=0, closes=0 either way
unless phi=1.  No git, no Lean.
"""
import os
import sys
import time
from fractions import Fraction

sys.set_int_max_str_digits(1000000)
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))
import crack33 as c33          # noqa: E402
import moonshot239 as m239     # noqa: E402
import orbit_coords as oc      # noqa: E402

T0 = time.time()
KMAX = 40
# F(z) = z^38+4z^37+...+4z, coeffs low->high
F = [Fraction(0)] + [Fraction(4)] * 37 + [Fraction(1)]
f19 = [Fraction(1)] + [Fraction(4)] * 37


def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def add(a, b, s=1):
    n = max(len(a), len(b))
    return trim([(a[i] if i < len(a) else 0) +
                 s * (b[i] if i < len(b) else 0) for i in range(n)])


def mul(a, b):
    r = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] += x * y
    return trim(r)


def divmodp(a, b):
    a = trim(a[:])
    db = len(b) - 1
    q = [Fraction(0)] * max(1, len(a) - db)
    while len(a) - 1 >= db and any(a):
        k = len(a) - 1 - db
        c = a[-1] / b[-1]
        if k >= len(q):
            q += [Fraction(0)] * (k - len(q) + 1)
        q[k] += c
        for i in range(db + 1):
            a[k + i] -= c * b[i]
        a = trim(a)
    return trim(q), trim(a)


def poly_part_sqrt_F():
    # P0 deg19, lead1, P0^2 matches F in degrees 38..20
    p = [Fraction(0)] * 20
    p[19] = Fraction(1)
    for k in range(37, 19, -1):
        s = sum(p[i] * p[k - i] for i in range(20)
                if 0 <= k - i < 20 and i != 19 and k - i != 19)
        p[k - 19] = (F[k] - s) / 2
    P0 = trim(p)
    assert len(add(F, mul(P0, P0), -1)) - 1 == 19
    return P0


def main():
    P0 = poly_part_sqrt_F()
    print(f'P0_deg=19 P0_lead=1 F_minus_P0sq_deg=19 '
          f'P0_min_coeff={min(P0)}', flush=True)
    # continued fraction sequence
    P, Q, a = [Fraction(0)], [Fraction(1)], P0
    seq = []
    for k in range(KMAX + 1):
        seq.append((P, Q, a))
        # exact Mumford relation Q | F-P^2
        _, rem = divmodp(add(F, mul(P, P), -1), Q)
        assert rem == [Fraction(0)], (k, 'Q does not divide F-P^2')
        P1 = add(mul(a, Q), P, -1)
        Q1, rem = divmodp(add(F, mul(P1, P1), -1), Q)
        assert rem == [Fraction(0)], (k, 'CF step not exact')
        a1, _ = divmodp(add(P1, P0), Q1)
        P, Q, a = P1, Q1, a1
    degs = [(len(Q) - 1, len(a) - 1) for _, Q, a in seq]
    digits = [max(len(str(abs(c.numerator))) for c in Q)
              for _, Q, _ in seq]
    print(f'CF degs_Q_a_first6={degs[:6]} '
          f'degQ_k>=2_all18={all(d == 18 for d, _ in degs[2:])} '
          f'dega_k>=2_all1={all(d == 1 for _, d in degs[2:])} '
          f'Q_max_digits k10={digits[10]} k25={digits[25]} '
          f'k40={digits[40]}', flush=True)
    # mutation: perturbing Q_5 breaks Q | F-P^2
    P5, Q5, _ = seq[5]
    Q5m = Q5[:]
    Q5m[0] += 1
    _, rem = divmodp(add(F, mul(P5, P5), -1), Q5m)
    assert rem != [Fraction(0)]
    print('self_test mutation_Q5plus1_breaks_divisibility=1',
          flush=True)

    sl, bl, bk = c33.build_base(19)
    ann = m239.annihilator(bk, sl.ker_dim)
    assert sl.ker_dim == 6 and ann == [[0, 0, 0, 0, 1, 1]], ann
    print(f'kerDim=6 base_span={oc.f2_rank(bk)}/6 ann={ann}',
          flush=True)

    hits, ker_zero, scored = [], 0, 0
    for k, (P, Q, a) in enumerate(seq):
        d = len(Q) - 1
        if d == 0:
            continue
        rev = trim([Q[d - i] for i in range(d + 1)])
        u = [c / rev[-1] for c in rev]      # monic u_y
        assert u[-1] == 1
        if 2 <= k <= 5:
            # v_y = y^19 P(1/y) mod u_y ; exact v_y^2 = f mod u_y
            V = trim([P[19 - i] if 19 - i < len(P) else Fraction(0)
                      for i in range(20)])
            _, v = divmodp(V, u)
            _, rem = divmodp(add(mul(v, v), f19, -1), u)
            assert rem == [Fraction(0)], (k, 'v_y^2 != f mod u_y')
        loc, ker = sl.coords_of_beta(sl.beta_of_u(u))
        assert ker is not None, (k, 'u_y outside kernel')
        scored += 1
        phi = (ker[4] + ker[5]) % 2
        if all(x == 0 for x in ker):
            ker_zero += 1
        if phi:
            hits.append((k, u, ker))
        if k <= 3 or phi:
            print(f'k={k} degQ={d} deg_u_y={len(u)-1} ker={ker} '
                  f'phi={phi}', flush=True)
    print('self_test mumford_vy_sq_eq_f_mod_uy_k2to5=1', flush=True)
    span = oc.f2_rank(bk + [h[2] for h in hits])
    verdict = 'LIVE' if hits else 'KILLED'
    print(f'RESULT moonshot243 kmax={KMAX} scored={scored} '
          f'ker_zero={ker_zero} phi1_hits={len(hits)} '
          f'span=5/6->{span}/6 verdict={verdict} '
          f'Qdigits_k40={digits[40]} isoUsed=1 kerDimUpper19=7 '
          f'delta_paid=0 closes=0 grh=1', flush=True)
    print(f'EXIT:0 elapsed={time.time()-T0:.1f}s', flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main())
