#!/usr/bin/env python3
"""Moonshot crack52: C19 deg17 w5..6 coeffs -3..3, |3| present.

Context (2026-12-21): H2 open. C19 span 5/6 gap-1, missing
functional c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7,
GRH labels whole). Box: C19 only, monic u deg m=17, weight
w=5..6 (nonzero lower coeffs, c_0!=0), lower coeffs in
{-3,-2,-1,0,1,2,3}, at least one |c_i|=3. Disjoint from
crack44 (deg13..16 w5..6 |3| present, all cells now executed
incl. (15,6) rerun and (16,6) via crack47 pos+neg halves)
by degree; from crack25 (deg13..18 w<=6 coeffs -2..2) and
crack43 (deg17 w7 coeffs -2..2) by |3| present / weight;
ternary/sparse w<=4 by w>=5 and |3|. New territory as briefed.

Exact partition / pricing: (17,5): C(16,4)*(6^5-4^5) =
1820*6752 = 12,288,640, executed whole. (17,6):
C(16,5)*(6^6-4^6) = 4368*42560 = 185,902,080, too big whole
for the 300s cap at contended rates (0.2-0.6M/s observed), so
split into 8 exact eighths by the signs of the first three
assignment coefficients (a0=c_0, a1/a2 = coeffs at the two
smallest support positions >0; flipping any of these signs is
a bijection preserving weight, c_0!=0 and |3|-presence):
each eighth 4368*5320 = 23,237,760; 8*23,237,760 =
185,902,080; grand total 198,190,720 (all asserted in code).
Cells run smallest-first (w5, then b0..b7 = sign triples
---,--+,.. in binary order, - = negative), each w6 eighth
time-guarded: projected elapsed (elapsed + 1.15*count/rate,
rate = cumulative tested/search-seconds) <= 268s else that
eighth is DEFERRED and named in RESULT, never silently
dropped. Rerun one cell alone: `crack52.py w5` / `crack52.py
b<0..7>` (unguarded).

Method (crack44 machinery imported unedited): (1) simple-
bad-root screen primes 5..101, sparse support-only, on the
sign-filtered assignments; progress print every 1000 supports
so a timeout still yields partial coverage; (2) norm-QR
screen primes 101..149; (3) exact Norm + square test,
separability, crack19.reconstruct_v_exact, own exact division
u|v^2-f_19 asserted per hit; (4) scoring vs C19 base
D0+orbit+D14+crack20 (raising iff c5+c6=1); base
span/functional asserted, every hit printed u+v+coords
(non-raising too), ramified passers printed with u+coords.

Self-tests: partition counts/disjoint/exhaustive and sign-flip
bijections for all 8 eighths; sparse screen vs brute on random
in-cell rows; known C19 hits survive root+norm screens (D14,
crack20, crack25 u); batch determinant vs exact norm;
mutation norm 683 nonsquare; per-cell count asserted.

Kill criterion (pre-registered): no raising hit in executed
cells kills exactly those cells as producer of the missing
C19 generator; deferred eighths remain open territory, as do
deg18, w>=7 with |3|, |c|>=4, dense boxes. A raising hit
still owes iso discharge (isoUsed=1), independence,
saturation, Coleman, delta_class. delta_paid=0 closes=0
either way, GRH labels whole. Light only; no git/Lean/GHA.

Result 2026-12-21 (EXIT:0, 221.9s): NO HIT AT ALL in executed
cells w5 (12,288,640) + b0..b3 (4 eighths, 92,951,040) --
tested=105,239,680, root_survivors=10,379, norm_survivors=9,
exact_norm_pass=0, hits=0, raising=0, ramified 0/0; C19 span
stays 5/6, c5+c6=1 still missing; kill criterion met for
executed cells only. DEFERRED b4..b7 (sign triples with
a2>0; 4*23,237,760=92,951,040, projected 276s > 268s budget
at rate 495,157/s) -- rerun `crack52.py b4` etc. alone;
those eighths remain open. Note the executed half of w6 is
exactly a2<0 (b0..b3), the deferred half a2>0. Base
span/functional, partition counts/disjoint/exhaustive,
sign-flip bijections and self-tests asserted/passed.
delta_paid=0 closes=0, GRH labels whole.

RESULT crack52 c19_deg17_w5_6_abs3_present=1
executed=['w5','b0','b1','b2','b3'] deferred=['b4','b5','b6','b7']
tested=105239680 root_survivors=10379 norm_survivors=9
exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0
ramified_other=0 t19_span=5/6->5/6
kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: rate rose 357k->495k/s as contention eased,
so guard (1.15x, budget 268s) executed w5 + 4/8 eighths in
221.9s and deferred b4..b7 at projected 276s -- a 285s budget
would likely have fit one more eighth (actual b3 took 24.3s)
but risked the 300s cap under renewed contention; deferred
cells named with rerun argv. Disjointness held (crack44 by
degree, crack25/crack43 by |3|). crack44 machinery imported
unedited; only drafts/crack52.py written.
"""
import itertools
import os
import sys
import time
from fractions import Fraction

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack19                               # noqa: E402
import crack44                               # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T, M = 19, 17
W5_COUNT = 12288640
W6_COUNT = 185902080
EIGHTH_COUNT = 23237760
TOTAL = 198190720
TIME_BUDGET = 268.0
# cell id -> (w, sign triple or None for whole w5)
CELLS = [('w5', 5, None)] + [
    (f'b{i}', 6, tuple(1 if (i >> k) & 1 else -1 for k in range(3)))
    for i in range(8)]


def cell_assignments(w, signs):
    A = crack44.assignments(w)
    assert len(A) == 6 ** w - 4 ** w
    if signs is None:
        return A
    keep = np.ones(len(A), dtype=bool)
    for k, s in enumerate(signs):
        keep &= (A[:, k] > 0) if s > 0 else (A[:, k] < 0)
    return A[keep]


def check_partition():
    assert crack44.box_count(M, 5) == W5_COUNT
    assert crack44.box_count(M, 6) == W6_COUNT
    assert 8 * EIGHTH_COUNT == W6_COUNT
    assert W5_COUNT + W6_COUNT == TOTAL
    parts = [cell_assignments(6, s) for _, _, s in CELLS[1:]]
    assert all(len(p) == 5320 for p in parts), [len(p) for p in parts]
    assert sum(len(p) for p in parts) == 42560
    seen = [tuple(r) for p in parts for r in p]
    assert len(set(seen)) == 42560  # disjoint + exhaustive
    base = {tuple(r) for r in parts[0]}
    for i, p in enumerate(parts):
        flipped = p.copy()
        for k in range(3):
            if (i >> k) & 1:
                flipped[:, k] = -flipped[:, k]
        assert {tuple(r) for r in flipped} == base  # sign-flip bijection


def sparse_survivors_cell(w, signs, t0, cell_id):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A8 = cell_assignments(w, signs)
    A32 = A8.astype(np.int32)
    mats = [(p,) + crack44.screen_mats(T, M, p)
            for p in crack44.ROOT_PRIMES]
    for n, pos in enumerate(itertools.combinations(range(1, M), w - 1)):
        if n and n % 1000 == 0:
            print(f'    progress cell={cell_id} supports={n} '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)
        idx = [0] + list(pos)
        cur, keep_idx = A32, np.arange(len(A32))
        for p, powm, dpowm in mats:
            if len(cur) == 0:
                break
            val = (cur @ powm[idx] + powm[M]) % p
            has = (val == 0).any(axis=1)
            if not has.any():
                continue
            der = (cur[has] @ dpowm[idx] + dpowm[M]) % p
            mult = ((val[has] == 0) & (der == 0)).any(axis=1)
            drop = np.zeros(len(cur), dtype=bool)
            drop[np.nonzero(has)[0][~mult]] = True
            cur, keep_idx = cur[~drop], keep_idx[~drop]
        rows = np.zeros((len(keep_idx), M), dtype=np.int8)
        if len(keep_idx):
            rows[:, idx] = A8[keep_idx]
        yield len(A32), rows


def main():
    t0 = time.time()
    if len(sys.argv) == 2:
        cells = [c for c in CELLS if c[0] == sys.argv[1]]
        assert cells, sys.argv
        guarded = False
    else:
        assert len(sys.argv) == 1, sys.argv
        cells, guarded = CELLS, True
    print(f'price c19_deg17_w5={W5_COUNT} w6={W6_COUNT} '
          f'w6_eighth={EIGHTH_COUNT} total={TOTAL} '
          f'partition=w5_whole+w6_sign_eighths guarded={int(guarded)} '
          f'budget={TIME_BUDGET:.0f}s', flush=True)
    cfg = crack44.SLICES[T]
    sl, base_local, base_kernel = crack44.build_base(T)
    check_partition()

    # self-tests (lean)
    rng = np.random.default_rng(20261221)
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert crack44.verify_hit(T, u, v), (T, u)
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(crack44.root_screen_rows(T, len(u) - 1, row)) == 1
        assert len(crack44.norm_screen(T, row)) == 1
    for w, signs in ((5, None), (6, CELLS[6][2])):
        A8 = cell_assignments(w, signs)
        for _ in range(15):
            pos = sorted(rng.choice(np.arange(1, M), size=w - 1,
                                    replace=False))
            row = np.zeros(M, dtype=np.int8)
            row[[0] + list(pos)] = A8[rng.integers(len(A8))]
            if signs is not None:
                got = tuple(1 if row[[0] + list(pos)][k] > 0 else -1
                            for k in range(3))
                assert got == signs, (row, got, signs)
            expect = 1 if crack44.brute_pass(
                T, row, crack44.ROOT_PRIMES) else 0
            assert len(crack44.root_screen_rows(
                T, M, row[None, :])) == expect
        rows = np.zeros((12, M), dtype=np.int8)
        for i in range(12):
            pos = sorted(rng.choice(np.arange(1, M), size=w - 1,
                                    replace=False))
            rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
        got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), 101)
        for row, g in zip(rows, got):
            u = list(map(int, row)) + [1]
            exact = norm_in_algebra(remainder_mod_monic(T, u), u) % 101
            assert int(g) == exact, (u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test partition_counts_disjoint_exhaustive=1 '
          'signflip_bijections=1 known_hits_survive=1 '
          'sparse_eq_brute=1 batch_det_vs_exact_norm=1 '
          f'mutation_norm683=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    search_tested, search_secs = 0, 0.0
    for cell_id, w, signs in cells:
        expect = W5_COUNT if signs is None else EIGHTH_COUNT
        if guarded and search_secs > 0:
            rate = search_tested / search_secs
            proj = (time.time() - t0) + 1.15 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append(cell_id)
                print(f'  DEFER cell={cell_id} w={w} signs={signs} '
                      f'count={expect} rate={rate:.0f}/s '
                      f'projected={proj:.0f}s budget={TIME_BUDGET:.0f}s',
                      flush=True)
                continue
        cell_t0 = time.time()
        seen, surv = 0, []
        for tested, srows in sparse_survivors_cell(w, signs, t0, cell_id):
            seen += tested
            if len(srows):
                surv.append(srows)
        assert seen == expect, (cell_id, seen, expect)
        coeffs = (np.concatenate(surv) if surv
                  else np.empty((0, M), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = crack44.norm_screen(T, coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
        for row in coeffs:
            u = list(map(int, row)) + [1]
            wpoly = remainder_mod_monic(T, u)
            if all(x == 0 for x in wpoly):
                ramified.append(u)
                print(f'    ramified_other u={u}', flush=True)
                continue
            nrm = norm_in_algebra(wpoly, u)
            if nrm == 0:
                ramified.append(u)
                print(f'    ramified_other u={u}', flush=True)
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
                    assert kernel is None or cfg['gap'](kernel) == 0, \
                        (u, kernel)
                    ramified_square += 1
                    print(f'    ramified_square u={u} '
                          f'kernel_coords={kernel}', flush=True)
                else:
                    ramified.append(u)
                    print(f'    ramified_other u={u}', flush=True)
                continue
            for v in crack19.reconstruct_v_exact(T, u, wpoly):
                assert crack44.verify_hit(T, u, v), (u, v)
                local, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                new_span = oc.f2_rank(base_local + [local])
                g = None if kernel is None else cfg['gap'](kernel)
                if kernel is not None:
                    assert (g == 1) == (new_span == cfg['ker']), \
                        (u, kernel, new_span)
                hit = (u, v, kernel, g, new_span)
                hits.append(hit)
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit cell={cell_id} w={w} u={u} v={v} '
                      f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                      f'new_span={new_span}/{cfg["ker"]}', flush=True)
        executed.append(cell_id)
        search_tested += seen
        search_secs += time.time() - cell_t0
        print(f'  cell={cell_id} w={w} signs={signs} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'rate={search_tested / search_secs:.0f}/s '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack52 c19_deg17_w5_6_abs3_present=1 '
          f'executed={executed} deferred={deferred} '
          f'tested={tot["tested"]} root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_executed_cells_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: total box 198,190,720 priced over '
          '300s cap, so w5 whole + w6 exact sign-eighths '
          '(23,237,760 each, sign-flip bijections asserted) '
          'smallest-first guarded, deferred named in RESULT '
          '(rerun crack52.py b<i>), never silently dropped; '
          'disjoint from crack44 by degree, crack25/crack43 '
          'by |3| present; crack44 machinery imported '
          'unedited; raising hit still iso-gated (C19 '
          'isoUsed=1) plus saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
