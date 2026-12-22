#!/usr/bin/env python3
"""Moonshot crack45: R3 unreduced sparse u deg 19..28 at C19,
closing functional c5+c6=1 (swarm112_c19_theory.md section 3).

Context (2026-12-21): H2 open.  C19 (t=19, g=18) known span 5/6
of computed kerDim 6 (GRH-conditional ambient, isoUsed=1,
kerDimUpper=7, certify=0), basis D0, orbit, D14 (u=Phi_14),
crack20 hit u=y^7-y^6-1 coords [1,1,1,1,1,1]; span={c5+c6=0}.
Closing generator iff a rational divisor class has c5+c6=1.
All prior C19 box searches used monic integer u of deg<=g=18
(reduced shape) or cyclotomic u.  swarm112 R3: an unreduced
representative deg 19..36 sparse may have far smaller
coefficients than the reduced one; cyclotomic deg>g is dead
(crack15), sparse non-cyclotomic deg>g is unsearched.  This
slot staffs R3's stated kill cell first: deg 19..28, sparse,
coeffs in {-2,-1,0,1,2} with at least one |c|=2 present
(disjoint from ternary searches by the |2| condition).

Weight convention (crack25's, stated to avoid ambiguity):
w = number of nonzero LOWER coefficients c_0..c_{m-1}, c_0!=0
forced, leading coeff 1 on top, so total weight = w+1.
c_0=0 is excluded safely: then u=y^k*u', c_0'!=0, and
coords(u)=k*coords(D0)+coords(u') with D0 in the known span,
so c5+c6(u)=c5+c6(u') and deg u' < deg u falls in lower-degree
territory (deg13..18 w<=6 |2|-present already dead, crack25).

Pricing / shrink to fit (light slot, timeout<=300s): full box
deg19..28 x w<=6 x |2| present prices at
sum_m sum_w C(m-1,w-1)*(4^w-2^w) = 1,537,480,016 candidates,
of which w=6 alone is 1,444,165,632 -- far over budget.
Executed shrink, pre-registered after two timed-out attempts
(below): CORE (always run) w=1..5 at deg 19..24 plus w=1..4
at deg 25..28 = 37,984,592 candidates; OPTIONAL, each started
only if elapsed + count/measured_rate <= 255s else deferred
and named in RESULT (never silently dropped): w=5 at deg
25 (10,540,992), 26 (12,548,800), 27 (14,830,400), 28
(17,409,600), then w=6 at deg 19 (34,546,176).  Unsearched
after this slot, stated plainly: whatever optionals defer,
w=6 at deg 20..28, deg 29..36 any w, w>=7, |c|>=3,
non-monic/denominator u (swarm112 R2, separate route).
swarm112 kill criterion was 'w<=6 deg19..28 empty => R3 dead';
this slot cannot meet that in 300s (see attempts), so an
empty result kills only the executed box as producer and
leaves the remainder priced above -- it does NOT by itself
meet swarm112's full R3 kill.  Absence proves nothing beyond
the executed box.

Timed-out attempts (both EXIT:124, no RESULT, no hits seen
in completed stages): (1) dense crack25 root_screen, core
w<=5 deg19..28: ~0.18M/s at deg>=19 (int32 matmul cost grows
with m), died at m=26 w=5.  (2) sparse evaluation of u(r),
u'(r) from the w nonzero coeffs (benchmarked 0.49-0.57M/s
standalone on first 2M candidates, survivor sets asserted
equal to dense on a full stage), same core: realised
~0.22M/s under swarm load, died at m=26 w=4 after completing
w<=5 through deg 25 with zero hits.  Lesson: realised rate
under load, not standalone benchmark, prices the core; core
above is sized at ~0.22M/s with headroom, optionals absorb
any faster rate.  Same screens/box throughout; only
evaluation and shrink changed.

Method (crack25 machinery, deg>g): monic u, c_0!=0.  A hit is
separable u with f_19 a square in Q[y]/(u), i.e. exists v,
deg v<m, u | v^2-f_19 over Q; roots give an effective divisor
of degree m>g, class scored by delta=(-1)^m u(theta) exactly as
for reduced u (mumford_gap.Slice.beta_of_u is degree-agnostic;
planted deg-19 product calibration below asserts coords
additivity at deg>g).  (1) Simple-bad-root screen, 24 primes
5..101 (crack25.root_screen; Hensel/valuation argument is
degree-independent).  (2) Norm screen: Norm(f_19 mod u) must
be a rational square, QR-or-0 mod p, primes 101..149
(crack19 batch determinant).  (3) Exact Norm + square test,
separability, crack19.reconstruct_v_exact (PARI per factor,
CRT), own exact-division verification u | v^2-f_19.
(4) Scoring vs base D0+orbit+D14+crack20 (span asserted 5/6,
every base coord c5+c6=0); hit raises iff c5+c6=1, asserted
equivalent to span 6/6 when kernel coords exist.  Every hit
printed with u AND v AND coords, raising or not.

Calibration / self-tests: root screen vs brute force on random
in-box rows at deg 19 and 28; D14/crack20 u survive full root
+ norm screens; batch determinant vs exact norm at deg 19/28;
planted unreduced hit u19 = Phi_7 * Phi_14 * (y^7-y^6-1)
(deg 19, pairwise coprime factors each with f square mod
factor) must reconstruct v with exact division and coords
equal to the mod-2 sum of factor coords (validates deg>g
scoring and v reconstruction end to end); mutation f_17+2y at
u=Phi_11 exact norm 683 nonsquare (crack19 regression);
per-(m,w) generated count asserted against closed form.

Kill criterion (pre-registered): no c5+c6=1 hit in the
executed box kills that box as producer of the missing C19
generator; span stays 5/6, pi2 index stays 2.  A raising hit
still owes Mumford reduction for Coleman logs, iso discharge
(isoUsed=1) before any cond2 row is quotable, saturation,
Coleman true-annihilator logs, delta_class, Lean bridge row;
C19 cond2 already landed via q_computed and is not displaced.

Ceilings, whole: finite statement relative to exported sigma /
computed (fake) Selmer kernel only.  GRH-conditional ambient
(certify=0, delta_class owed), isoUsed=1 / kerDimUpper=7.
q not computed here; Stage-1 / not true-Ann.  Nothing here
closes C19 or H2; delta_paid=0, closes=0 either way.  Light
only: numpy + exact integer/Fraction arithmetic; PARI only
inside crack19.reconstruct_v_exact on exact-norm passers.
No git, no Lean, no heavy CAS, no nfhilbert, no GHA.

Result 2026-12-21 (EXIT:0, 235.1s, timeout 300): NO HIT AT
ALL, raising or otherwise.  Executed = core (w<=5 deg19..24,
w<=4 deg25..28) plus optionals w5 deg25,26,27; deferred
w5 deg28 and w6 deg19 (time guard).  So executed box is
w<=5 at deg19..27 plus w<=4 at deg28, |2| present, c_0!=0:
75,904,784 candidates tested of full 1,537,480,016; 11,912
root survivors, 190 norm survivors, 176 exact-norm passers,
all 176 perfect squares u=g^2 (c5+c6=0 asserted), 0 separable
hits, c5plusc6eq1_hits=0, span stays 5/6.  Kill criterion met
for the executed box only: unreduced sparse |c|<=2 |2|-present
w<=5 deg19..27 / w<=4 deg28 does not produce the missing C19
generator.  swarm112 R3 full kill NOT met: unsearched w5
deg28 (17,409,600), w6 deg19..28 (1,444,165,632), deg29..36,
w>=7, |c|>=3, non-monic (R2).  Next R3 producer cell if
staffed: w5 deg28 + w6 deg19 in one repriced slot at realised
~0.32M/s, or a faster screen; iso discharge owed regardless.
delta_paid=0, closes=0.

RESULT crack45 c19_deg19_28_unreduced_sparse_abs2_present=1 full_box=1537480016 tested=75904784 core_w_le5_deg19_24_w_le4_deg25_28=1 optional_done=[(25, 5), (26, 5), (27, 5)] deferred=[(28, 5), (19, 6)] root_survivors=11912 norm_survivors=190 exact_norm_pass=176 hits=0 c5plusc6eq1_hits=0 ramified_square=176 ramified_other=0 base_span=5/6 combined_span=5/6 kill_executed_box_as_producer=1 isoUsed=1 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: swarm112 R3 kill cell (w<=6 deg19..28)
prices at 1,537,480,016 candidates, 94% of it w=6, and does
not fit one 300s light slot at deg19..28 screen rates --
rule: price the theory kill cell before staffing it;
swarm112 priced R3 at 1-2 light slots from a crack25-cell
analogy that understated C(m-1,w-1) degree growth.  Two
EXIT:124 attempts (dense screen, then sparse at oversized
core) preceded the landed shrink; realised rate under swarm
load (~0.22-0.32M/s), not standalone benchmark (0.5M/s),
must size the core, with time-guarded optionals absorbing
faster rates and deferrals named in RESULT.  Deg>g scoring
not assumed: planted deg-19 product hit asserts coords
additivity + exact v reconstruction pre-search.  Exact-norm
passers again all perfect squares u=g^2 (176/176).  Empty
here kills only the executed box, not R3 as swarm112 stated
it; even a c5+c6=1 hit would owe Mumford reduction, iso
discharge (isoUsed=1), saturation/Coleman/delta_class.
"""
import itertools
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
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T = 19
CORE_DEGREES = list(range(19, 29))
CORE = [(m, w) for m in range(19, 25) for w in range(1, 6)] + \
       [(m, w) for m in range(25, 29) for w in range(1, 5)]
OPTIONAL = [(25, 5), (26, 5), (27, 5), (28, 5), (19, 6)]
TIME_BUDGET = 255.0
gap = crack25.gap                            # c5+c6


def poly_mul(a, b):
    out = [0] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += x * y
    return out


def sparse_screen(m, w, target=32768):
    """Root-screen all in-box (m,w) candidates sparsely.

    Returns (seen, dense survivor rows (N,m) int8).  Same
    simple-bad-root condition as crack25.root_screen; u(r) and
    u'(r) evaluated from the w nonzero lower coeffs only.
    """
    A = crack25.assignments(w).astype(np.int32)
    na = len(A)
    bc = max(1, target // na)
    combos = list(itertools.combinations(range(1, m), w - 1))
    surv = []
    seen = 0
    for s in range(0, len(combos), bc):
        cs = combos[s:s + bc]
        pos = np.empty((len(cs) * na, w), dtype=np.int64)
        pos[:, 0] = 0
        for j in range(w - 1):
            pos[:, j + 1] = np.repeat([c[j] for c in cs], na)
        coeffs = np.tile(A, (len(cs), 1))
        seen += len(coeffs)
        for p in crack25.ROOT_PRIMES:
            if len(coeffs) == 0:
                break
            _, powm, dpowm = crack25.screen_mats(m, p)
            val = (powm[m][None, :] + np.einsum(
                'nw,nwb->nb', coeffs, powm[pos])) % p
            has_root = (val == 0).any(axis=1)
            if not has_root.any():
                continue
            sub_p, sub_c = pos[has_root], coeffs[has_root]
            der = (dpowm[m][None, :] + np.einsum(
                'nw,nwb->nb', sub_c, dpowm[sub_p])) % p
            has_mult = ((val[has_root] == 0) & (der == 0)).any(axis=1)
            keep = np.ones(len(coeffs), dtype=bool)
            keep[np.nonzero(has_root)[0][~has_mult]] = False
            pos, coeffs = pos[keep], coeffs[keep]
        if len(coeffs):
            dense = np.zeros((len(coeffs), m), dtype=np.int8)
            np.put_along_axis(dense, pos, coeffs.astype(np.int8),
                              axis=1)
            surv.append(dense)
    out = (np.concatenate(surv) if surv
           else np.empty((0, m), dtype=np.int8))
    return seen, out


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)

    def box_count(m, w):
        return comb(m - 1, w - 1) * (4 ** w - 2 ** w)
    full = sum(box_count(m, w) for m in CORE_DEGREES
               for w in range(1, 7))
    core = sum(box_count(m, w) for (m, w) in CORE)
    assert full == 1537480016 and core == 37984592, (full, core)
    print(f'price full_deg19_28_w_le6={full} core={core} '
          f'optional={[(m, w, box_count(m, w)) for (m, w) in OPTIONAL]} '
          f'w6_deg20_28_unsearched='
          f'{sum(box_count(m, 6) for m in range(20, 29))}',
          flush=True)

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
    for m, w in ((19, 5), (28, 5), (19, 6)):
        batch = next(crack25.gen_batches(m, w))
        rows = batch[rng.choice(len(batch), size=60, replace=False)]
        surv = crack25.root_screen(m, rows, primes_small)
        brute = {tuple(map(int, r)) for r in rows
                 if crack25.brute_pass(r, primes_small)}
        assert {tuple(map(int, r)) for r in surv} == brute, (m, w)
    # self-test 1b: sparse screen == dense screen, full stage
    seen_sp, surv_sp = sparse_screen(19, 4)
    dense_rows = np.concatenate(
        [b.copy() for b in crack25.gen_batches(19, 4)])
    surv_de = crack25.root_screen(19, dense_rows)
    assert seen_sp == len(dense_rows) == box_count(19, 4)
    assert ({tuple(map(int, r)) for r in surv_sp}
            == {tuple(map(int, r)) for r in surv_de})
    # self-test 2: known hits survive full root + norm screens
    for u_known in (crack25.D14_U, crack25.CRACK20_U):
        row = np.array([u_known[:-1]], dtype=np.int8)
        assert len(crack25.root_screen(len(u_known) - 1, row)) == 1
        assert len(crack25.norm_screen(row)) == 1, u_known
    # self-test 3: batch determinant vs exact norm, deg 19/28
    for m in (19, 28):
        batch = next(crack25.gen_batches(m, 5))
        rows = batch[rng.choice(len(batch), size=25, replace=False)]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    # self-test 4: planted unreduced deg-19 hit, coords additive
    phi7 = [1] * 7
    factors = [phi7, crack25.D14_U, crack25.CRACK20_U]
    u19 = [1]
    for fac in factors:
        u19 = poly_mul(u19, fac)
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
    print('self_test root_screen_vs_brute=1 known_hits_survive=1 '
          'batch_det_vs_exact_norm_deg19_28=1 '
          f'planted_deg19_product_coords={kernel19} '
          f'c5plusc6={gap(kernel19)} '
          'mutation_f_plus_2y_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    stages = [(m, w, False) for (m, w) in CORE] + \
             [(m, w, True) for (m, w) in OPTIONAL]
    search_t0 = time.time()
    for m, w, optional in stages:
        expect = box_count(m, w)
        if optional and tot['tested']:
            rate = tot['tested'] / max(time.time() - search_t0, 1e-9)
            proj = (time.time() - t0) + expect / rate
            if proj > TIME_BUDGET:
                deferred.append((m, w))
                print(f'  DEFER m={m} w={w} count={expect} '
                      f'projected_elapsed={proj:.0f}s '
                      f'budget={TIME_BUDGET:.0f}s', flush=True)
                continue
        seen, coeffs = sparse_screen(m, w)
        assert seen == expect, (m, w, seen, expect)
        executed.append((m, w))
        root_len = len(coeffs)
        coeffs = crack25.norm_screen(coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
        for row in coeffs:
            u = list(map(int, row)) + [1]
            wpoly = remainder_mod_monic(T, u)
            if all(x == 0 for x in wpoly):
                ramified.append(u)
                continue
            nrm = norm_in_algebra(wpoly, u)
            if nrm == 0:
                ramified.append(u)       # gcd(u, f_T) nontrivial
                continue
            if is_square_int(nrm) is None:
                continue
            tot['norm_pass'] += 1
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
                continue
            for v in crack19.reconstruct_v_exact(T, u, wpoly):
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
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit t={T} m={m} w={w} u={u} v={v} '
                      f'kernel_coords={kernel} c5plusc6={g} '
                      f'new_span={new_span}/6', flush=True)
        print(f'  m={m} w={w} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    optional_done = [(m, w) for (m, w) in executed
                     if (m, w) in OPTIONAL]
    print(f'RESULT crack45 c19_deg19_28_unreduced_sparse_abs2_present=1 '
          f'full_box={full} tested={tot["tested"]} '
          f'core_w_le5_deg19_24_w_le4_deg25_28=1 '
          f'optional_done={optional_done} '
          f'deferred={deferred} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'c5plusc6eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=5/6 combined_span={combined}/6 '
          f'kill_executed_box_as_producer={1 if not raising else 0} '
          f'isoUsed=1 kerDimUpper={sl.export.get("kerDimUpper")} '
          f'certify=0 delta_paid=0 closes=0', flush=True)
    print('Friction footer: swarm112 R3 kill cell (w<=6 deg19..28) '
          'prices at 1,537,480,016 candidates, 94% of it w=6, and '
          'does not fit one 300s light slot at deg19..28 screen '
          'rates -- rule: price the theory kill cell before '
          'staffing it; swarm112 priced R3 at 1-2 light slots '
          'from a crack25-cell analogy that understated the '
          'degree growth C(m-1,w-1).  Shrink is pre-registered '
          '(core w<=5 deg19..24 + w<=4 deg25..28, time-guarded '
          'w5 deg25..28 then w6 deg19, deferrals in RESULT); '
          'empty here kills only the executed box, not R3 as '
          'swarm112 stated it -- the w6 deg20..28 remainder '
          '(1,409,619,456 candidates) needs a repriced/heavier '
          'slot or a faster screen before R3 is dead.  Deg>g '
          'scoring is not assumed: planted deg-19 product hit '
          'asserts coords additivity and exact v reconstruction '
          'before the search runs.  Even a c5+c6=1 hit is not '
          'quotable as a cond2 row until iso discharge '
          '(isoUsed=1) plus saturation/Coleman/delta_class, and '
          'owes Mumford reduction for Coleman logs.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
