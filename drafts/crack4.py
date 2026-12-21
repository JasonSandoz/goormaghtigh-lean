#!/usr/bin/env python3
"""Moonshot crack4: small degree-2 Mumford divisors as extra MW generators.

Context (repo state, 2026-12-21): H2 open.  At t17/t18/C19 the computed
2-Selmer kernel has kerDim 5/11/6 (kerDimUpper 7/11/7, GRH-conditional
ambient) but the known Mordell-Weil span is only <D0>, dimension 1
(D0 = (0,1) - infinity on X^2 = f_t(y), f_t = 4*R_{2t}(y) - 3).
delta_class / Poitou and Coleman true-annihilator are the walls.
At t9 a Mumford box search found an extra generator D1 outside <D0>,
repairing cond1.  This script asks the analogous cheap question at the
hard fields: is there a *small* rational divisor of degree 2,
D = P + P^sigma - 2*infinity (P over a quadratic field), i.e. a
Mumford pair (u, v) with

    u = y^2 + a*y + b   (a, b small integers, separable),
    v = c*y + d         (c, d rational),
    u | v^2 - f_t(y)   in Q[y],

other than the trivial 2*D0 (u = y^2, v = 1 + 2y)?  Such a divisor is a
rational point of J_t(Q); if its Selmer coordinates lie outside <D0>
(coordinate computation is NOT done here) it would enlarge the known
span, shrink the unknown Selmer quotient, and feed Coleman/Stoll
exactly as D1 did at t9.  Calibration fields t7/t8/C13 (certified /
GRH slices where the pipeline is understood) are searched first.

Exact test, no floating point, no CAS: w = f_t mod u = A*y + B with
A, B integers (recurrence y^2 = -a*y - b).  w is a square in the
quadratic algebra Q[y]/(u) iff, writing N = Norm(w) = B^2 - a*A*B + b*A^2
and T = Trace(w) = 2*B - a*A, there is a sign eps with N = s^2,
T + 2*eps*s a rational square (=(Tr v)^2) and (T - 2*eps*s)/(a^2-4b)
a rational square (=c^2).  Every candidate passing the norm/trace
filters is reconstructed (c, d as exact Fractions, all sign choices)
and verified by the defining equations
    A = 2*c*d - a*c^2,   B = d^2 - b*c^2,
plus a direct polynomial-division check u | v^2 - f_t over Q.
Ramified case A = B = 0 (u | f_t, v = 0, Weierstrass divisor) is
flagged separately.  A degree-1 scan (f_t(a) a perfect square,
a in [-100, 1000]) calibrates the known rational points.

The degree-2 hits are cyclotomic (u = Phi_3 / Phi_6), which exposes
three exact orbit-divisor families, also verified below for every
calibration/target field by exact polynomial division u | v^2 - f_t:
  A: d | 2t-1, d > 1:        u = Phi_d, v = 1        (X = 1 points,
     since f_t - 1 = 4*y*R_{2t-1}(y));
  B: d | 2t-3, d > 1:        u = Phi_d, v = 2y + 1   (since
     f_t - (2y+1)^2 = 4*y^3*R_{2t-3}(y));
  C: d | 2t, 3 | d:          u = Phi_d, v = 2*y^(d/3) + 1
     (f_t = -3 at Phi_d roots, v^2 = -3 there).
Each is a rational divisor class D_d = sum_{zeta primitive d-th root}
(zeta, v(zeta)) - phi(d)*infinity.  Function-divisor relations
(X-1, X-2y-1) give one relation per family A/B, not triviality of the
individual D_d.  delta(D_d) = (-1)^phi(d) * Phi_d(1/z) in K^*/squares
(t9 verifier convention); for phi even this is the reciprocal
polynomial.  At t17, D_3 has delta = 1+z+z^2, which is literally
ambient generator a1 in drafts/t17_selmer_fast_v3.json, with kernel
coordinates [1,0,0,0,0] against d0Coords [1,0,1,0,0]: outside
span<D0> in the computed kernel, and its Stoll sigma vector is
independent of sigma(D0).  Coordinates for the other orbit divisors
are owed (discrete log in K^*/squares; no heavy CAS run here).

Ceiling, whole: absence in this box proves nothing -- a genuine extra
generator may need Mumford degree g = t-1 (16/17/18) with large
coefficients, as D1 at t9 did (degree 8).  Presence would still owe
Selmer coordinates, saturation, and Coleman fusion.  delta_paid=0,
closes=0, GRH labels unchanged either way.  Light only: integer
arithmetic, box |a|,|b| <= 50, six fields.  No git, no Lean, no heavy CAS.
"""

from fractions import Fraction
from math import isqrt
import json
import sys

from sympy import Poly, cyclotomic_poly, symbols

Y = symbols('y')
EXPORTS = {8: 'drafts/t8_selmer_fast_v3.json',
           17: 'drafts/t17_selmer_fast_v3.json',
           18: 'drafts/t18_selmer_fast_v3.json',
           19: 'drafts/c19_selmer_export.json'}

BOX = 50
CALIBRATION = [7, 8, 13]
TARGETS = [17, 18, 19]


def f_coeffs(t):
    """f_t(y) = 4*R_{2t}(y) - 3, coefficients low -> high."""
    return [1] + [4] * (2 * t - 1)


def f_eval(t, y):
    return sum(c * y ** i for i, c in enumerate(f_coeffs(t)))


def is_square_int(n):
    if n < 0:
        return None
    r = isqrt(n)
    return r if r * r == n else None


def is_square_frac(q):
    """q: Fraction >= 0. Return Fraction sqrt or None."""
    if q < 0:
        return None
    rn = is_square_int(q.numerator)
    rd = is_square_int(q.denominator)
    if rn is None or rd is None:
        return None
    return Fraction(rn, rd)


def remainder_mod_quad(t, a, b):
    """f_t mod (y^2 + a*y + b) = A*y + B, exact integers."""
    # y^k = p*y + q; multiply by y: y^(k+1) = p*y^2 + q*y
    #      = p*(-a*y - b) + q*y = (q - a*p)*y - b*p
    A = B = 0
    p, q = 0, 1  # y^0
    for coeff in f_coeffs(t):
        A += coeff * p
        B += coeff * q
        p, q = q - a * p, -b * p
    return A, B


def solve_v(a, b, A, B):
    """All (c, d) Fractions with (c*y+d)^2 = A*y+B mod (y^2+a*y+b)."""
    if A == 0 and B == 0:
        return [(Fraction(0), Fraction(0))]  # ramified, v = 0
    disc = a * a - 4 * b
    if disc == 0:
        return []
    norm = B * B - a * A * B + b * A * A
    s = is_square_int(norm)
    if s is None:
        return []
    trace = 2 * B - a * A
    sols = []
    for eps in (1, -1):
        tr_v_sq = trace + 2 * eps * s          # (Tr v)^2
        r = is_square_int(tr_v_sq)
        if r is None:
            continue
        c_sq = Fraction(trace - 2 * eps * s, disc)  # c^2
        c0 = is_square_frac(c_sq)
        if c0 is None:
            continue
        for c in {c0, -c0}:
            for tr_v in {r, -r}:
                # Tr v = 2d - a*c  =>  d = (tr_v + a*c)/2
                d = Fraction(tr_v + a * c, 2)
                if 2 * c * d - a * c * c == A and d * d - b * c * c == B:
                    if (c, d) not in sols:
                        sols.append((c, d))
    return sols


def verify_divides(t, a, b, c, d):
    """Direct check: (y^2+a*y+b) | (c*y+d)^2 - f_t(y) over Q."""
    # numerator coeffs low->high
    num = [Fraction(-x) for x in f_coeffs(t)]
    num[0] += d * d
    num[1] += 2 * c * d
    num[2] += c * c
    # polynomial long division by monic quadratic
    rem = num[:]
    for k in range(len(rem) - 1, 1, -1):
        coef = rem[k]
        if coef:
            rem[k] -= coef
            rem[k - 1] -= coef * a
            rem[k - 2] -= coef * b
    return rem[0] == 0 and rem[1] == 0


def search_field(t, box=BOX):
    hits = []
    tested = 0
    for a in range(-box, box + 1):
        for b in range(-box, box + 1):
            if a * a - 4 * b == 0:
                continue  # u not separable
            tested += 1
            A, B = remainder_mod_quad(t, a, b)
            for c, d in solve_v(a, b, A, B):
                assert verify_divides(t, a, b, c, d), (t, a, b, c, d)
                hits.append((a, b, c, d, A == 0 and B == 0))
    return tested, hits


def cyclotomic_orbit_divisors(t):
    """Exact families A/B/C above; returns list of dicts, deduped by (u, v)."""
    out = []
    seen = set()
    # f_t as sympy Poly
    f = Poly(sum(c * Y ** i for i, c in enumerate(f_coeffs(t))), Y)
    cands = []
    for d in range(2, 2 * t + 1):
        if (2 * t - 1) % d == 0:
            cands.append(('A_X1', d, Poly(1, Y)))
        if (2 * t - 3) % d == 0:
            cands.append(('B_X2y1', d, Poly(2 * Y + 1, Y)))
        if (2 * t) % d == 0 and d % 3 == 0:
            cands.append(('C_sqrt-3', d, Poly(2 * Y ** (d // 3) + 1, Y)))
    for fam, d, v in cands:
        u = Poly(cyclotomic_poly(d, Y), Y)
        key = (tuple(u.all_coeffs()), tuple(v.all_coeffs()))
        if key in seen:
            continue
        seen.add(key)
        rem = Poly(v * v - f, Y).rem(u)
        assert rem.is_zero, (t, fam, d, rem)
        phi = u.degree()
        recip = [int(c) for c in u.all_coeffs()[::-1]]
        out.append({'family': fam, 'd': d, 'phi': phi, 'u': u, 'v': v,
                    'recip': recip})
    return out


def delta_coords_from_export(t, recip):
    """If delta representative (phi even: reciprocal poly) is exactly an
    ambient generator in the export, solve its kernel coordinates over F2
    by brute force (kerDim <= 11).  Returns (gen_index, coords) or None."""
    path = EXPORTS.get(t)
    if path is None:
        return None
    export = json.load(open(path))
    n = export['degree']
    if len(recip) > n:
        return None
    target = [Fraction(x) for x in recip] + [Fraction(0)] * (n - len(recip))
    gens = [[Fraction(int(a), int(b)) for a, b in g]
            for g in export['ambientGeneratorCoeffs']]
    hits = [i for i, g in enumerate(gens) if g == target]
    if not hits:
        return None
    ker = export.get('kernelBasis') or export['kernelCert']['kernelBasis']
    ker_dim = export['kerDim']
    ambient = export['ambientDim']
    for h in hits:
        for mask in range(1 << ker_dim):
            vec = [sum(ker[r][c] for c in range(ker_dim) if mask >> c & 1) % 2
                   for r in range(ambient)]
            if vec == [1 if r == h else 0 for r in range(ambient)]:
                return h, [(mask >> c) & 1 for c in range(ker_dim)], export
    return hits[0], None, export


def main():
    # --- self-tests -----------------------------------------------------
    # Trivial divisor 2*D0: u = y^2, v = 1 + 2y divides, every t, but
    # u is non-separable (disc = 0) so the search excludes it by design;
    # it is not a semi-reduced Mumford pair and not an extra generator.
    for t in CALIBRATION + TARGETS:
        A, B = remainder_mod_quad(t, 0, 0)
        assert (A, B) == (4, 1), (t, A, B)
        assert verify_divides(t, 0, 0, Fraction(2), Fraction(1))
        assert solve_v(0, 0, A, B) == []  # disc=0 guard
    # Solver unit test: planted squares in quadratic algebras, integer c,d.
    for a, b, c, d in [(3, -5, 2, -7), (-4, 9, -3, 1), (0, -2, 5, 0),
                       (7, 3, -1, -4)]:
        A = 2 * c * d - a * c * c
        B = d * d - b * c * c
        sols = solve_v(a, b, A, B)
        assert (Fraction(c), Fraction(d)) in sols, (a, b, c, d, sols)
        # mutation: B+1 must not return the planted solution
        sols_mut = solve_v(a, b, A, B + 1)
        assert (Fraction(c), Fraction(d)) not in sols_mut
    # Known point calibration: f_t(0) = 1.
    for t in CALIBRATION + TARGETS:
        assert f_eval(t, 0) == 1
    print("self_test planted_2D0=1 solver_planted=4 mutation_rejected=1")

    # --- degree-1 scan: rational points with small y --------------------
    deg1 = {}
    for t in CALIBRATION + TARGETS:
        pts = [y for y in range(-100, 1001)
               if is_square_int(f_eval(t, y)) is not None]
        deg1[t] = pts
        print(f"t={t} deg1_y_in_[-100,1000]_f_square={pts}")

    # --- degree-2 small-u search ---------------------------------------
    summary = {}
    for t in CALIBRATION + TARGETS:
        tested, hits = search_field(t)
        nontrivial = [h for h in hits if not (h[0] == 0 and h[1] == 0)]
        ramified = [h for h in hits if h[4]]
        summary[t] = (tested, hits, nontrivial)
        print(f"t={t} box={BOX} u_tested={tested} hits={len(hits)} "
              f"nontrivial={len(nontrivial)} ramified={len(ramified)}")
        for a, b, c, d, ram in hits:
            print(f"  hit t={t} u=y^2+({a})y+({b}) v=({c})y+({d}) "
                  f"ramified={int(ram)}")

    # --- cyclotomic orbit divisors -------------------------------------
    cyc = {}
    t17_outside = 0
    t17_sigma_indep = 0
    for t in CALIBRATION + TARGETS:
        divs = cyclotomic_orbit_divisors(t)
        cyc[t] = divs
        g = t - 1
        print(f"t={t} cyclotomic_orbit_divisors={len(divs)} "
              f"phi_le_g={sum(1 for x in divs if x['phi'] <= g)} "
              f"phi_gt_g_reduction_owed={sum(1 for x in divs if x['phi'] > g)}")
        for x in divs:
            coord_info = ''
            if x['phi'] % 2 == 0:
                found = delta_coords_from_export(t, x['recip'])
                if found is not None:
                    gen_idx, coords, export = found
                    coord_info = f" delta=ambient_a{gen_idx} coords={coords}"
                    if t == 17 and coords is not None:
                        d0c = export['d0Coords']
                        # outside span<d0> over F2: coords not in {0, d0c}
                        if coords != [0] * len(coords) and coords != d0c:
                            t17_outside = 1
                        sigma = export['stollSigma']['sigmaMatrix']
                        sig_vec = [sum(sigma[r][c] * coords[c]
                                       for c in range(len(coords))) % 2
                                   for r in range(len(sigma))]
                        sig_d0 = export['stollSigma']['sigmaD0']
                        if any(sig_vec) and sig_vec != sig_d0:
                            t17_sigma_indep = 1
                        coord_info += (f" d0Coords={d0c} "
                                       f"sigma_weight={sum(sig_vec)}")
            print(f"  orbit t={t} {x['family']} d={x['d']} phi={x['phi']} "
                  f"u={x['u'].as_expr()} v={x['v'].as_expr()}{coord_info}")

    target_nontrivial = sum(len(summary[t][2]) for t in TARGETS)
    calib_nontrivial = sum(len(summary[t][2]) for t in CALIBRATION)
    print(f"RESULT crack4_deg2_mumford box={BOX} "
          f"calib_t7_t8_c13_nontrivial={calib_nontrivial} "
          f"target_t17_t18_c19_nontrivial={target_nontrivial} "
          f"deg1_points_only_y0={int(all(v == [0] for v in deg1.values()))} "
          f"cyclotomic_target_divisors={sum(len(cyc[t]) for t in TARGETS)} "
          f"t17_D3_coords_outside_d0_span={t17_outside} "
          f"t17_sigma_independent={t17_sigma_indep} "
          f"known_span_ker_dim_at_least={1 + t17_outside} "
          f"coords_owed_other_orbit_divisors=1 "
          f"delta_paid=0 closes=0 grh=1")
    print("Friction footer: known span was quoted as <D0> from rational "
          "points only; cyclotomic orbit divisors (Phi_d, v) are rational "
          "divisor classes with no rational point, and at t17 D_3 already "
          "sits in the computed kernel outside span<D0>. Rule: known-span "
          "claims must state the divisor search space (rational points vs "
          "orbit divisors vs Mumford box, degree and coefficient bounds) "
          "and coords computed or owed per divisor; a hit without Selmer "
          "coordinates is a candidate, not progress on delta, and "
          "independence in J(Q) tensor Q / saturation is owed before "
          "rank or cond2 claims.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
