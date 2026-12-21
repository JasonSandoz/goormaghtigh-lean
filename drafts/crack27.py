#!/usr/bin/env python3
"""Moonshot crack27: C19 remainder w7 deg15-16 sparse |c|<=2,
at least one |c|=2, closing functional c5+c6=1.

Context (drafts/crack25.py result, 2026-12-21): H2 open.  At
C19 (t=19, g=18) known rational divisor classes (D0, orbit,
D14, crack20 hit u=y^7-y^6-1, coords [1,1,1,1,1,1]) span
rank 5 of kerDim 6 in the computed (GRH-conditional-ambient,
isoUsed=1, kerDimUpper=7) 2-Selmer kernel, span =
{x : c5+c6=0} exactly (indices 4,5).  Enlarged-Gamma cond2
is not vacuous: pi2 has index 2 in im sigma.  Exactly one
more independent generator is missing, equivalently any
rational divisor class with kernel coords c5+c6=1; that hit
makes span 6/6 (still iso-gated before any cond2 row may be
quoted).  crack25 executed sparse |c|<=2 with a |2| present,
weight <=6 at deg 13..18 plus weight 7 at deg 13..14
(122,404,144 tested, EXIT:0, 168.7s), no raising hit (one
separable non-raising hit, coords [1,1,1,1,0,0]); its stated
unsearched remainder starts with weight 7 at deg 15..18.
This slot executes the first half of that remainder.

Pricing / shrink, stated before running: weight w=7, monic
u, c_0 != 0, lower coeffs in {-2,-1,0,1,2}, exactly 7
nonzero, at least one |c|=2: count(m) =
C(m-1,6)*(4^7-2^7) = C(m-1,6)*16256, so deg15 =
48,816,768, deg16 = 81,361,280, deg15+16 = 130,178,048;
the full crack25 w7 remainder deg15..18 is 461,540,352
(deg17 = 130,178,048, deg18 = 201,184,256), which at any
measured screen rate (crack25 dense 0.73M/s uncontended;
sparse benchmark below 0.80M/s under swarm contention) is
>570s and does not fit this 300s light slot.  Executed
shrink, pre-registered: deg15 always (core); deg16 started
in the same run only if elapsed +
1.15*count16/measured_deg15_rate <= 270s, else deferred
and named in RESULT (never silently dropped) and executed
as its own <=300s run via `crack27.py 16` (degrees are
argv-selectable; guard applies only after deg15 in-run).
Expected deg15+16 ~165s at the benchmark rate.  Unsearched
after this slot, stated plainly: w7 deg17..18
(331,362,304, plus deg16 if deferred), weight >=8 with
|c|=2, |c|>=3 at weight >=4, dense quaternary.  Absence in
the executed box proves nothing beyond the box.

Method (crack25 machinery, sparse evaluation): reuse
crack25 screens/constants/base by import (its main is
__main__-guarded).  (1) Simple-bad-root screen, 24 primes
5..101: separable u | v^2-f_19 over Q implies u mod p has
no simple root r with f_19(r) a nonzero non-residue mod p
(Hensel; multiple bad roots allowed, superset allowance,
no hit lost).  Candidates generated per (position set,
assignment); assignment matrix (16256x7 int32) evaluated
only at the 7 support positions -- benchmarked 2026-12-21
on 128 deg16 position sets: sparse 0.80M/s vs crack25
dense scatter 0.55M/s under contention, identical survivor
count.  (2) Norm screen: Norm(f_19 mod u) a rational
square, hence QR-or-0 mod p, crack19 batch determinant,
primes 101..149.  (3) Exact Norm + square test,
separability, crack19.reconstruct_v_exact (PARI per
factor, CRT), own exact-division verification u | v^2-f_19
over Q.  (4) Scoring via mumford_gap.Slice / orbit_coords
against base D0+orbit+D14+crack20 (span asserted 5/6,
every base coord c5+c6=0, D14/crack20 coords recomputed,
crack20 and crack25-hit u/v exact division re-verified);
a hit raises iff c5+c6=1, asserted equivalent to span 6/6
whenever kernel coords exist.  Every hit printed with u
AND v AND coords; non-raising hits recorded too.

Calibration / self-tests: sparse screen survivor set equals
crack25 dense root_screen on the first 4 deg15 position
sets; crack20/D14/crack25-hit u survive root+norm screens;
batch determinant vs exact norm on random in-box deg15/16
rows; mutation f_17+2y at u=Phi_11 exact norm 683
nonsquare; per-degree generated count asserted against
C(m-1,6)*16256.

Kill criterion (pre-registered): no c5+c6=1 hit in the
executed box kills that box as producer of the missing C19
generator (nothing follows about unsearched spaces); span
stays 5/6, pi2 index stays 2, next producers are w7
deg17..18 (repriced/heavier or faster screen) and/or iso
discharge.  A raising hit still owes iso discharge
(isoUsed=1 -> exact rows, kerDim re-earned) before any
cond2 row is quotable, plus independence in J(Q)(x)Q
beyond delta-coords, saturation, Coleman true-annihilator
logs, delta_class, Lean bridge row.

Ceilings, whole: finite statement relative to exported
sigma / computed (fake) Selmer kernel only.
GRH-conditional ambient (certifyResult=0, delta_class
owed; if true Selmer exceeds computed kernel, span
fullness gives neither rank equality nor cond2),
isoUsed=1 / kerDimUpper=7 gate, omittedModelBadPrimes=[].
q not computed; no Y exists and none may be fabricated.
Stage-1 / not true-Ann.  Nothing here closes C19 or H2;
delta_paid=0, closes=0 either way.  Light only: numpy +
exact integer/Fraction arithmetic; PARI only inside
crack19.reconstruct_v_exact on exact-norm passers.  No
git, no Lean, no heavy CAS, no nfhilbert, no GHA.

Result 2026-12-21 (two runs, each timeout 300, EXIT:0):
NO HIT AT ALL, hence no raising hit.  Run 1 (default):
deg15 tested 48,816,768, root survivors 6,038, norm
survivors 6, exact-norm pass 0, hits 0, rate 382,521/s,
elapsed 133.0s; time guard then deferred deg16 in-run
(projected 376s > 270s budget, named in that run's
RESULT).  Run 2 (`crack27.py 16`): deg16 tested
81,361,280, root survivors 9,692, norm survivors 26,
exact-norm pass 16 -- all 16 perfect squares u=g^2
(c5+c6=0 asserted in-run, non-separable, cannot raise),
hits 0, rate 364,831/s, elapsed 239.5s.  Combined executed
box = w7 deg15+16, 130,178,048 tested, root survivors
15,730, norm survivors 32, hits=0, c5plusc6eq1_hits=0,
span stays 5/6, kill criterion met for the executed box:
sparse |c|<=2 with a |2| present, weight 7 at deg15..16,
does not produce the missing C19 generator (with crack25,
w7 deg13..16 now all dead).  Unsearched remainder, stated
plainly: w7 deg17..18 (331,362,304 -- at the observed
~0.37M/s contended rate deg17 alone is ~350s, so it needs
a repriced/heavier slot, a faster screen, or a split by
position-set ranges), weight >=8 with |c|=2, |c|>=3 at
weight >=4, dense quaternary.  Next producers: that
remainder and/or iso discharge (isoUsed=1, owed regardless)
before any cond2 row is quotable; saturation/Coleman/
delta_class owed either way.  delta_paid=0, closes=0.

RESULT crack27 c19_w7_deg15_16_sparse_abs2_present=1 full_w7_deg15_18=461540352 tested=130178048 degrees_done=[15, 16] deferred=[] root_survivors=15730 norm_survivors=32 exact_norm_pass=16 hits=0 c5plusc6eq1_hits=0 ramified_square=16 ramified_other=0 base_span=5/6 combined_span=5/6 kill_executed_box_as_producer=1 isoUsed=1 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: (i) Price/shrink first: full w7
deg15..18 remainder is 461,540,352 (>570s at measured
rates, over the 300s light cap), so this slot pre-registers
deg15 core + time-guarded deg16 and states deg17..18
(331,362,304) as the unsearched remainder -- rule: never
silently drop degrees, name deferrals in RESULT.  (ii)
Sparse support-only evaluation beat crack25's dense scatter
1.46x in benchmark (0.80 vs 0.55M/s under contention);
reuse the sparse form for w<<m boxes, dense only when
w ~ m.  (iii) Exact-norm passers in sparse boxes are
dominated by perfect squares u=g^2 (crack25: 100/104);
classify and assert c5+c6=0 directly.  (iv) Record
u+v+coords for non-raising hits too: they calibrate that
the box contains rational divisors and absence is specific
to the closing functional.  (v) Even a c5+c6=1 hit is not
quotable as a cond2 row until iso discharge (isoUsed=1)
plus saturation/Coleman/delta_class; every span claim
states coords and the exact executed box.  (vi) Contention
halved the benchmark rate in the real runs (0.80M/s
benchmark -> 0.38/0.36M/s executed; self-tests 5.3s ->
16.5s between runs): the time guard correctly deferred
deg16 in run 1 and the per-degree argv split recovered it
in run 2 within cap -- rule: price with a >=2x contention
margin and make every degree independently runnable.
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
import crack25 as c25                        # noqa: E402
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T = 19
W = 7
CORE_DEGREES = [15]
GUARDED_DEGREES = [16]
TIME_BUDGET = 270.0
# crack25 separable non-raising hit, calibration only
C25_U = [-1, -1, -1, -1, -1, -1, -2, 0, 0, 0, 0, 0, 0, 1]
C25_V = [-3, -4, -4, -4, -4, -6, -8, -6, -6, -4, -4, -4, -2]
C25_COORDS = [1, 1, 1, 1, 0, 0]


def box_count(m):
    return comb(m - 1, W - 1) * (4 ** W - 2 ** W)


def sparse_survivors(m, pos_sets=None):
    """Yield (tested, dense int8 survivor rows) per position set.

    Same simple-bad-root screen as crack25.root_screen, but the
    assignment matrix is evaluated only at support positions.
    """
    A32 = c25.assignments(W).astype(np.int32)
    A8 = c25.assignments(W)
    mats = [(p,) + c25.screen_mats(m, p)[1:] for p in c25.ROOT_PRIMES]
    if pos_sets is None:
        pos_sets = itertools.combinations(range(1, m), W - 1)
    for pos in pos_sets:
        idx = [0] + list(pos)
        cur = A32
        keep_idx = np.arange(len(A32))
        for p, powm, dpowm in mats:
            if len(cur) == 0:
                break
            val = (cur @ powm[idx] + powm[m]) % p
            has = (val == 0).any(axis=1)
            if not has.any():
                continue
            der = (cur[has] @ dpowm[idx] + dpowm[m]) % p
            mult = ((val[has] == 0) & (der == 0)).any(axis=1)
            drop = np.zeros(len(cur), dtype=bool)
            drop[np.nonzero(has)[0][~mult]] = True
            cur = cur[~drop]
            keep_idx = keep_idx[~drop]
        rows = np.zeros((len(keep_idx), m), dtype=np.int8)
        if len(keep_idx):
            rows[:, idx] = A8[keep_idx]
        yield len(A32), rows


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert box_count(15) == 48816768 and box_count(16) == 81361280
    assert box_count(15) + box_count(16) == 130178048
    assert sum(box_count(m) for m in (15, 16, 17, 18)) == 461540352
    assert box_count(17) + box_count(18) == 331362304
    print(f'price w7_deg15={box_count(15)} w7_deg16={box_count(16)} '
          f'deg15_16={box_count(15) + box_count(16)} '
          f'full_w7_deg15_18=461540352 '
          f'unsearched_deg17_18=331362304', flush=True)

    # base: D0 + orbit + D14 + crack20, span 5/6, span={c5+c6=0}
    sl = Slice(T)
    assert sl.ker_dim == 6
    assert sl.export.get('isoUsed') == 1, sl.export.get('isoUsed')
    assert c25.verify_hit(c25.CRACK20_U, c25.CRACK20_V)
    assert c25.verify_hit(C25_U, C25_V)
    extras_local, extras_kernel = [], []
    for u_extra, coords in ((c25.D14_U, c25.D14_COORDS),
                            (c25.CRACK20_U, c25.CRACK20_COORDS),
                            (C25_U, C25_COORDS)):
        local, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u_extra]))
        assert kernel == coords, (u_extra, kernel)
        if u_extra is not C25_U:      # crack25 hit: calibration only
            extras_local.append(local)
            extras_kernel.append(kernel)
    base_local = [sl.d0_local] + sl.orbit_local + extras_local
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + extras_kernel
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == 5, span
    assert all(c25.gap(c) == 0 for c in base_kernel), base_kernel
    print(f't={T} kerDim=6 base_span=5/6 span_eq_c5plusc6eq0=1 '
          f'base_coords={base_kernel} isoUsed=1 '
          f'kerDimUpper={sl.export.get("kerDimUpper")}', flush=True)

    # self-test 1: sparse screen == crack25 dense screen, deg15
    pos4 = list(itertools.islice(
        itertools.combinations(range(1, 15), W - 1), 4))
    sparse_rows, dense_rows = [], []
    A8 = c25.assignments(W)
    for (tested, rows), pos in zip(sparse_survivors(15, pos4), pos4):
        assert tested == len(A8)
        sparse_rows += [tuple(map(int, r)) for r in rows]
        dense = np.zeros((len(A8), 15), dtype=np.int8)
        dense[:, [0] + list(pos)] = A8
        dense_rows += [tuple(map(int, r))
                       for r in c25.root_screen(15, dense)]
    assert sorted(sparse_rows) == sorted(dense_rows), \
        (len(sparse_rows), len(dense_rows))
    # self-test 2: known hits survive full root + norm screens
    for u_known in (c25.D14_U, c25.CRACK20_U, C25_U):
        row = np.array([u_known[:-1]], dtype=np.int8)
        assert len(c25.root_screen(len(u_known) - 1, row)) == 1
        assert len(c25.norm_screen(row)) == 1, u_known
    # self-test 3: batch determinant vs exact norm, in-box rows
    for m in (15, 16):
        pos = tuple(rng.choice(np.arange(1, m), size=W - 1,
                               replace=False))
        rows = np.zeros((25, m), dtype=np.int8)
        rows[:, [0] + sorted(map(int, pos))] = \
            A8[rng.choice(len(A8), size=25, replace=False)]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(
                    remainder_mod_monic(T, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    # mutation control (crack19 regression, at t17)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test sparse_eq_dense_screen=1 known_hits_survive=1 '
          'batch_det_vs_exact_norm=1 mutation_f_plus_2y_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    search_t0 = time.time()
    deg15_rate = None
    degrees = [int(a) for a in sys.argv[1:]] or \
        CORE_DEGREES + GUARDED_DEGREES
    assert degrees and all(m in (15, 16) for m in degrees), degrees
    for m in degrees:
        expect = box_count(m)
        if m in GUARDED_DEGREES and deg15_rate:
            proj = (time.time() - t0) + 1.15 * expect / deg15_rate
            if proj > TIME_BUDGET:
                deferred.append(m)
                print(f'  DEFER m={m} w={W} count={expect} '
                      f'projected_elapsed={proj:.0f}s '
                      f'budget={TIME_BUDGET:.0f}s', flush=True)
                continue
        m_t0 = time.time()
        seen, surv_parts, npos = 0, [], 0
        for tested, rows in sparse_survivors(m):
            seen += tested
            npos += 1
            if len(rows):
                surv_parts.append(rows)
            if npos % 1000 == 0:
                print(f'  m={m} pos_sets={npos} tested={seen} '
                      f'elapsed={time.time() - t0:.1f}s', flush=True)
        assert seen == expect, (m, seen, expect)
        executed.append(m)
        if m == 15:
            deg15_rate = seen / max(time.time() - m_t0, 1e-9)
        coeffs = (np.concatenate(surv_parts) if surv_parts
                  else np.empty((0, m), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = c25.norm_screen(coeffs)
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
                ramified.append(u)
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
                    assert kernel is None or c25.gap(kernel) == 0, \
                        (u, kernel)
                    ramified_square += 1
                else:
                    ramified.append(u)
                continue
            for v in crack19.reconstruct_v_exact(T, u, wpoly):
                assert c25.verify_hit(u, v), (u, v)
                local, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                new_span = oc.f2_rank(base_local + [local])
                g = None if kernel is None else c25.gap(kernel)
                if kernel is not None:
                    assert (g == 1) == (new_span == 6), \
                        (u, kernel, new_span)
                hit = (u, v, kernel, g, new_span)
                hits.append(hit)
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit t={T} m={m} w={W} u={u} v={v} '
                      f'kernel_coords={kernel} c5plusc6={g} '
                      f'new_span={new_span}/6', flush=True)
        print(f'  m={m} w={W} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'rate={seen / max(time.time() - m_t0, 1e-9):.0f}/s '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack27 c19_w7_deg15_16_sparse_abs2_present=1 '
          f'full_w7_deg15_18=461540352 tested={tot["tested"]} '
          f'degrees_done={executed} deferred={deferred} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'c5plusc6eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=5/6 combined_span={combined}/6 '
          f'kill_executed_box_as_producer={1 if not raising else 0} '
          f'isoUsed=1 kerDimUpper={sl.export.get("kerDimUpper")} '
          f'certify=0 delta_paid=0 closes=0', flush=True)
    print('Friction footer: price/shrink pre-registered (full w7 '
          'deg15..18 = 461,540,352 does not fit 300s; deg15 core '
          '+ time-guarded deg16, deg17..18 = 331,362,304 stated '
          'unsearched, deferrals named in RESULT).  Sparse '
          'support-only screen 1.46x crack25 dense in benchmark.  '
          'Perfect squares u=g^2 dominate exact-norm passers; '
          'classify and assert c5+c6=0.  Record u+v+coords for '
          'non-raising hits too.  Even a c5+c6=1 hit is not '
          'quotable until iso discharge (isoUsed=1) plus '
          'saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s '
          f'search_elapsed={time.time() - search_t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
