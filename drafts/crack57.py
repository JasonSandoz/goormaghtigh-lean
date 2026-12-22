#!/usr/bin/env python3
"""Moonshot crack57: C19 R3 w=6 deg19, unreduced sparse
|2|-present (last crack45-deferred cell, per crack53).

Context (2026-12-21): H2 open.  C19 (t=19, g=18) known span 5/6
of computed kerDim 6 (GRH-conditional ambient, isoUsed=1,
kerDimUpper=7, certify=0), basis D0, orbit, D14 (u=Phi_14),
crack20 hit u=y^7-y^6-1 coords [1,1,1,1,1,1]; span={c5+c6=0}.
Closing generator iff a rational divisor class has c5+c6=1.
crack45 (EXIT:0) executed unreduced sparse |c|<=2 with |2|
present, c_0!=0, w<=5 at deg19..27 plus w<=4 at deg28:
75,904,784 tested, 0 hits, 176 exact-norm passers all perfect
squares u=g^2; it deferred w5 deg28 and w6 deg19 by its time
guard.  crack53 (EXIT:0, 70.2s) executed w5 deg28:
17,409,600 tested, 0 hits, 48 exact-norm passers all perfect
squares, span stays 5/6.  This slot executes the remaining
crack45-deferred cell only: m=19, w=6, |c|<=2, at least one
|c|=2 among the w nonzero lower coeffs, c_0!=0, monic leading
coeff 1 (crack25/crack45 weight convention: w = nonzero lower
coefficients c_0..c_{m-1}).
Count check: C(18,5)*(4^6-2^6) = 8568*4032 = 34,546,176.
After this slot crack45 deferrals are exhausted; swarm112 R3's
full kill cell (w<=6 deg19..28) still has w6 deg20..28 =
1,409,619,456 candidates unsearched, plus deg29..36, w>=7,
|c|>=3, non-monic (R2).  An empty result here kills only this
cell as producer; it does NOT meet swarm112's full R3 kill.
Absence proves nothing beyond the executed cell.

Method: identical to crack45/crack53, imported not
reimplemented (crack45.sparse_screen, crack25.root_screen/
norm_screen/verify_hit/gap, crack19.reconstruct_v_exact,
mumford_gap Slice scoring, degree-agnostic beta_of_u).
Hit = separable monic u deg19 with f_19 a square in
Q[y]/(u), i.e. u | v^2-f_19 exactly (own verify_hit
assertion); scored delta=(-1)^m u(theta); raising iff
c5+c6=1, asserted equivalent to span 6/6 when kernel coords
exist.  Every hit printed with u AND v AND coords, raising
or not.  Ramified exact-norm passers (nonseparable /
gcd(u,f_19) nontrivial) classified as in crack45/crack53:
perfect squares u=g^2 asserted c5+c6=0-or-None.  At odd
deg19 u=g^2 is impossible, so any ramified_other passer is
printed with u, factorisation, odd-exponent part, its
reconstructed v (if any) and coords: class(u)=class(odd
part) mod squares, so a raising odd part would count.

Calibration / self-tests (same as crack53, re-run here so
this slot stands alone): base span asserted 5/6 with every
base coord c5+c6=0; root screen vs brute force on random
in-box rows at deg19 w6; sparse screen == dense screen on
full (19,4) stage; D14/crack20 u survive full root + norm
screens; batch determinant vs exact norm at deg19; planted
unreduced deg-19 product u19 = Phi_7 * Phi_14 * (y^7-y^6-1)
must reconstruct v with exact division and coords equal to
mod-2 sum of factor coords; mutation f_17+2y at u=Phi_11
exact norm 683 nonsquare; generated count asserted ==
34,546,176.

Kill criterion (pre-registered): no c5+c6=1 hit in this cell
kills w6 deg19 |2|-present unreduced sparse as producer of
the missing C19 generator; span stays 5/6, pi2 index stays 2.
A raising hit still owes Mumford reduction for Coleman logs,
iso discharge (isoUsed=1) before any cond2 row is quotable,
saturation, Coleman true-annihilator logs, delta_class, Lean
bridge row; C19 cond2 already landed via q_computed and is
not displaced.

Ceilings, whole: finite statement relative to exported sigma /
computed (fake) Selmer kernel only.  GRH-conditional ambient
(certify=0, delta_class owed), isoUsed=1 / kerDimUpper=7.
q not computed here; Stage-1 / not true-Ann.  Nothing here
closes C19 or H2; delta_paid=0, closes=0 either way.  Light
only: numpy + exact integer/Fraction arithmetic; PARI only
inside crack19.reconstruct_v_exact on exact-norm passers.
No git, no Lean, no heavy CAS, no nfhilbert, no GHA.

Result 2026-12-21 (EXIT:0, 173.8s, timeout 300; first run
160.8s identical counts, re-run only to identify the one
ramified_other passer): NO SEPARABLE HIT AT ALL, raising or
otherwise.  tested=34,546,176 (full cell), 4,273 root
survivors, 6 norm survivors, 1 exact-norm passer, which is
nonseparable: u=[-1,0,0,0,0,0,1,1,0,0,0,0,1,-2,0,0,0,0,-1,1]
= (y-1)^2 (y+1)^2 (y^2-y+1)^2 (y^2+y+1)^2 (y^7-y^6-1), i.e.
squares times the known crack20 u; odd part y^7-y^6-1 with
v=[-29,-24,-18,-14,-10,-8,-34], coords [1,1,1,1,1,1],
c5+c6=0.  hits=0, c5plusc6eq1_hits=0,
ramified_odd_raising=0, exact_no_v=0, span stays 5/6.
Kill criterion met for this cell: w6 deg19 |2|-present
unreduced sparse does not produce the missing C19
generator.  Combined with crack45+crack53, unreduced sparse
|c|<=2 |2|-present is now exhausted at w<=5 deg19..28 plus
w6 deg19 (127,860,560 candidates), and crack45 deferrals
are exhausted.  swarm112 R3 full kill NOT met: unsearched
w6 deg20..28 (1,409,619,456), deg29..36, w>=7, |c|>=3,
non-monic (R2).  delta_paid=0, closes=0.

RESULT crack57 c19_r3_deg19_w6_abs2_present=1 tested=34546176 root_survivors=4273 norm_survivors=6 exact_norm_pass=1 hits=0 c5plusc6eq1_hits=0 ramified_square=0 ramified_other=1 ramified_odd_raising=0 exact_no_v=0 base_span=5/6 combined_span=5/6 kill_cell_as_producer=1 crack45_deferred_remainder=none r3_w6_deg20_28_unsearched=1409619456 isoUsed=1 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: last crack45 deferral (via crack53)
executed as its own slot, machinery imported from
crack45/crack25/crack19 rather than reimplemented;
self-tests re-run standalone.  Realised ~0.22M/s screening
(34.5M, 156s screening under swarm load), within crack53's
pricing.  First run's ramified_other=1 at odd degree could
not be u=g^2 and was unidentified in crack45/crack53-style
output, so classification printing (u, factors, odd part,
v, coords) was added and the cell re-run: odd part is
exactly crack20, gap 0 -- future odd-degree cells should
print ramified u from the start.  Empty here kills only
w6 deg19 |2|-present as producer; swarm112 R3 full kill
still needs w6 deg20..28 (1,409,619,456) repriced/heavier
or a faster screen, plus deg29..36 / w>=7 / |c|>=3 /
non-monic unsearched.  Even a c5+c6=1 hit would owe
Mumford reduction, iso discharge (isoUsed=1),
saturation/Coleman/delta_class before quotable.
"""
import os
import sys
import time
from fractions import Fraction
from math import comb

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack19                               # noqa: E402
import crack25                               # noqa: E402
import crack45                               # noqa: E402
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T = 19
M, W = 19, 6
EXPECT = comb(M - 1, W - 1) * (4 ** W - 2 ** W)
gap = crack25.gap                            # c5+c6


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert EXPECT == 34546176, EXPECT
    print(f'price cell_m{M}_w{W}_abs2_present={EXPECT} '
          f'crack45_deferred_remainder_after_this=none '
          f'r3_w6_deg20_28_unsearched=1409619456', flush=True)

    # base: D0 + orbit + D14 + crack20, span 5/6, span={c5+c6=0}
    sl = Slice(T)
    assert sl.ker_dim == 6
    assert sl.export.get('isoUsed') == 1, sl.export.get('isoUsed')
    assert crack25.verify_hit(crack25.CRACK20_U, crack25.CRACK20_V)
    extras_local, extras_kernel = [], []
    for u_extra, coords in ((crack25.D14_U, crack25.D14_COORDS),
                            (crack25.CRACK20_U,
                             crack25.CRACK20_COORDS)):
        local, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u_extra]))
        assert kernel == coords, (u_extra, kernel)
        extras_local.append(local)
        extras_kernel.append(kernel)
    base_local = [sl.d0_local] + sl.orbit_local + extras_local
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + extras_kernel
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == 5, span
    assert all(gap(c) == 0 for c in base_kernel), base_kernel
    print(f't={T} kerDim=6 base_span=5/6 span_eq_c5plusc6eq0=1 '
          f'base_coords={base_kernel} isoUsed=1 '
          f'kerDimUpper={sl.export.get("kerDimUpper")}', flush=True)

    # self-test 1: root screen vs brute force, random in-box rows
    primes_small = [101, 103, 107]
    batch = next(crack25.gen_batches(M, W)).copy()
    rows = batch[rng.choice(len(batch), size=60, replace=False)]
    surv = crack25.root_screen(M, rows, primes_small)
    brute = {tuple(map(int, r)) for r in rows
             if crack25.brute_pass(r, primes_small)}
    assert {tuple(map(int, r)) for r in surv} == brute
    # self-test 1b: sparse screen == dense screen, full stage
    seen_sp, surv_sp = crack45.sparse_screen(19, 4)
    dense_rows = np.concatenate(
        [b.copy() for b in crack25.gen_batches(19, 4)])
    surv_de = crack25.root_screen(19, dense_rows)
    assert seen_sp == len(dense_rows)
    assert ({tuple(map(int, r)) for r in surv_sp}
            == {tuple(map(int, r)) for r in surv_de})
    # self-test 2: known hits survive full root + norm screens
    for u_known in (crack25.D14_U, crack25.CRACK20_U):
        row = np.array([u_known[:-1]], dtype=np.int8)
        assert len(crack25.root_screen(len(u_known) - 1, row)) == 1
        assert len(crack25.norm_screen(row)) == 1, u_known
    # self-test 3: batch determinant vs exact norm, deg 19
    rows = batch[rng.choice(len(batch), size=25, replace=False)]
    for p in (101, 103):
        got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
        for row, g in zip(rows, got):
            u = list(map(int, row)) + [1]
            exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
            assert int(g) == exact, (p, u, g, exact)
    # self-test 4: planted unreduced deg-19 hit, coords additive
    phi7 = [1] * 7
    factors = [phi7, crack25.D14_U, crack25.CRACK20_U]
    u19 = [1]
    for fac in factors:
        u19 = crack45.poly_mul(u19, fac)
    assert len(u19) - 1 == 19 and u19[-1] == 1
    w19 = remainder_mod_monic(T, u19)
    vs = crack19.reconstruct_v_exact(T, u19, w19)
    assert len(vs) == 1 and crack25.verify_hit(u19, vs[0]), u19
    _, kernel19 = sl.coords_of_beta(
        sl.beta_of_u([Fraction(c) for c in u19]))
    expect19 = [0] * 6
    for fac in factors:
        _, kf = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in fac]))
        assert kf is not None, fac
        expect19 = [a ^ b for a, b in zip(expect19, kf)]
    assert kernel19 == expect19, (kernel19, expect19)
    # mutation control (crack19 regression, at t17)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test root_screen_vs_brute_deg19_w6=1 '
          'sparse_eq_dense=1 known_hits_survive=1 '
          'batch_det_vs_exact_norm_deg19=1 '
          f'planted_deg19_product_coords={kernel19} '
          f'c5plusc6={gap(kernel19)} '
          'mutation_f_plus_2y_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    ramified_odd_raising = 0
    exact_no_v = 0
    norm_pass = 0

    def classify_ramified(u, reason):
        """Print u + factorisation + odd part v/coords."""
        nonlocal ramified_odd_raising
        from sympy import Poly, symbols, factor_list
        y = symbols('y')
        up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
        fac = factor_list(up.as_expr())[1]
        fac_coeffs = [([int(c) for c in
                        Poly(f, y).all_coeffs()[::-1]], e)
                      for f, e in fac]
        odd = [1]
        for fc, e in fac_coeffs:
            if e % 2 == 1:
                odd = crack45.poly_mul(odd, fc)
        odd_v, odd_kernel, odd_gap = [], None, None
        if len(odd) > 1:
            w_odd = remainder_mod_monic(T, odd)
            if not all(x == 0 for x in w_odd):
                odd_v = crack19.reconstruct_v_exact(T, odd, w_odd)
                for v_odd in odd_v:
                    assert crack25.verify_hit(odd, v_odd)
            _, odd_kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in odd]))
            odd_gap = None if odd_kernel is None \
                else gap(odd_kernel)
            if odd_gap == 1 and odd_v:
                ramified_odd_raising += 1
        print(f'    ramified_other reason={reason} u={u} '
              f'factors={fac_coeffs} odd_part={odd} '
              f'odd_v={odd_v} odd_kernel_coords={odd_kernel} '
              f'odd_c5plusc6={odd_gap}', flush=True)
    seen, coeffs = crack45.sparse_screen(M, W)
    assert seen == EXPECT, (seen, EXPECT)
    root_len = len(coeffs)
    coeffs = crack25.norm_screen(coeffs)
    print(f'  m={M} w={W} tested={seen} '
          f'root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)
    for row in coeffs:
        u = list(map(int, row)) + [1]
        wpoly = remainder_mod_monic(T, u)
        if all(x == 0 for x in wpoly):
            ramified.append(u)
            classify_ramified(u, 'f_mod_u_zero')
            continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified.append(u)       # gcd(u, f_T) nontrivial
            classify_ramified(u, 'norm_zero_gcd_u_f')
            continue
        if is_square_int(nrm) is None:
            continue
        norm_pass += 1
        from sympy import Poly, symbols, gcd as poly_gcd
        from sympy import factor_list
        y = symbols('y')
        up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
        if poly_gcd(up, up.diff()).degree() > 0:
            fac = factor_list(up.as_expr())[1]
            if all(e % 2 == 0 for _, e in fac):
                _, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                assert kernel is None or gap(kernel) == 0, \
                    (u, kernel)
                ramified_square += 1
            else:
                ramified.append(u)
                classify_ramified(u, 'exact_norm_nonseparable')
            continue
        vs_u = crack19.reconstruct_v_exact(T, u, wpoly)
        if not vs_u:
            exact_no_v += 1
            print(f'    exact_norm_no_v u={u}', flush=True)
        for v in vs_u:
            assert crack25.verify_hit(u, v), (u, v)
            local, kernel = sl.coords_of_beta(
                sl.beta_of_u([Fraction(c) for c in u]))
            new_span = oc.f2_rank(base_local + [local])
            g = None if kernel is None else gap(kernel)
            if kernel is not None:
                assert (g == 1) == (new_span == 6), \
                    (u, kernel, new_span)
            hit = (u, v, kernel, g, new_span)
            hits.append(hit)
            if g == 1:
                raising.append(hit)
            print(f'    hit t={T} m={M} w={W} u={u} v={v} '
                  f'kernel_coords={kernel} c5plusc6={g} '
                  f'new_span={new_span}/6', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack57 c19_r3_deg19_w6_abs2_present=1 '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'c5plusc6eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'ramified_odd_raising={ramified_odd_raising} '
          f'exact_no_v={exact_no_v} '
          f'base_span=5/6 combined_span={combined}/6 '
          f'kill_cell_as_producer='
          f'{1 if not raising and not ramified_odd_raising else 0} '
          f'crack45_deferred_remainder=none '
          f'r3_w6_deg20_28_unsearched=1409619456 '
          f'isoUsed=1 kerDimUpper={sl.export.get("kerDimUpper")} '
          f'certify=0 delta_paid=0 closes=0', flush=True)
    print('Friction footer: last crack45 time-guard deferral '
          '(via crack53) executed as its own slot, machinery '
          'imported from crack45/crack25/crack19 rather than '
          'reimplemented so screens/scoring are identical to '
          'the parent box; self-tests re-run standalone '
          '(brute-force root screen at deg19 w6, sparse==dense, '
          'planted deg-19 product coords additivity) so the '
          'cell does not lean on crack45/crack53 runs for '
          'correctness.  Empty here kills only w6 deg19 '
          '|2|-present as producer and exhausts crack45 '
          'deferrals; swarm112 R3 full kill still needs w6 '
          'deg20..28 (1,409,619,456 candidates) at a repriced/'
          'heavier slot or a faster screen, plus deg29..36 / '
          'w>=7 / |c|>=3 / non-monic remain unsearched.  Even a '
          'c5+c6=1 hit is not quotable as a cond2 row until iso '
          'discharge (isoUsed=1) plus saturation/Coleman/'
          'delta_class, and owes Mumford reduction for Coleman '
          'logs.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
