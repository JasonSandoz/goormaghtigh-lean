#!/usr/bin/env python3
"""Moonshot crack65: C19 deg18 w5 coeffs -3..3, |3| present.

Context (2026-12-21): H2 open. C19 span 5/6 gap-1, missing
functional c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7,
GRH labels whole). Box: C19 only, monic u deg m=18, weight
w=5 (nonzero lower coeffs, c_0!=0), lower coeffs in
{-3,-2,-1,0,1,2,3}, at least one |c_i|=3. Disjoint from
crack52 (deg17 w5..6 |3| present) and crack44 (deg13..16
w5..6 |3| present) by degree; from crack25 (deg13..18 w<=6
coeffs -2..2) and crack43 (deg17..18 w7 coeffs -2..2) by
|3| present / weight; ternary/sparse w<=4 by w=5 and |3|.
New territory as briefed; deg18 w6 / w>=7 with |3| not in
this lane.

Exact count (asserted): position sets C(17,4)=2,380 (c_0
fixed in support, other 4 from 1..17); assignments per set
6^5-4^5=7,776-1,024=6,752 (vals {-3,-2,-1,1,2,3}^5 minus
{-2,-1,1,2}^5, i.e. some |c_i|=3); total
2,380*6,752=16,069,760, executed whole (fits timeout<=300
at observed 0.35-0.6M/s contended rates; no partition or
deferral needed).

Method (crack44 machinery imported unedited): (1) simple-
bad-root screen primes 5..101, sparse support-only;
progress print every 500 supports so a timeout still yields
partial coverage; (2) norm-QR screen primes 101..149;
(3) exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u|v^2-f_19
asserted per hit; (4) scoring vs C19 base
D0+orbit+D14+crack20 (raising iff c5+c6=1); base
span/functional asserted, every hit printed u+v+coords
(non-raising too), ramified passers printed with u+coords.

Self-tests: exact count vs closed form and crack44.box_count;
sparse screen vs brute on random in-cell rows; known C19
hits survive root+norm screens (D14, crack20, crack25 u);
batch determinant vs exact norm; mutation norm 683
nonsquare; tested count asserted.

Kill criterion (pre-registered): no raising hit kills
exactly cell (18,5) with |3| present as producer of the
missing C19 generator; deg18 w>=6 with |3|, |c|>=4 and
dense boxes remain open, as do crack52 deferred b4..b7.
A raising hit still owes iso discharge (isoUsed=1),
independence, saturation, Coleman, delta_class.
delta_paid=0 closes=0 either way, GRH labels whole.
Light only; no git/Lean/GHA. timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 98.8s): NO HIT in cell (18,5) --
tested=16,069,760, root_survivors=2,207, norm_survivors=8,
exact_norm_pass=4, hits=0, raising=0, ramified_square=4
(all kernel_coords=[0,0,0,0,0,0]; u printed in run log),
ramified_other=0; C19 span stays 5/6, c5+c6=1 still
missing; kill criterion met for (18,5) |3| present only.
Base span/functional, exact count and self-tests asserted/
passed. delta_paid=0 closes=0, GRH labels whole.

RESULT crack65 c19_deg18_w5_abs3_present=1
executed=[(18,5)] deferred=[] pos_sets=2380
assignments=6752 tested=16069760 root_survivors=2207
norm_survivors=8 exact_norm_pass=4 hits=0 raising_hits=0
ramified_square=4 ramified_other=0 t19_span=5/6->5/6
kill_executed_cell_as_producer=1 delta_paid=0 closes=0
grh=1
EXIT:0

Friction footer: single cell 16,069,760 executed whole in
98.8s (~0.20M/s incl. 18.5s self-tests, contended), no
partition/deferral needed; disjointness held (crack52
deg17 / crack44 deg13..16 by degree, crack25/crack43 by
|3| present); crack44 machinery imported unedited, only
drafts/crack65.py written. 4 exact-norm passers were all
ramified squares with zero coords, not hits -- printed
with u+coords, correctly not counted. Kill applies to
(18,5) |3| present only; deg18 w>=6 with |3|, |c|>=4,
dense boxes and crack52 deferred b4..b7 remain open.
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
import crack44                               # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T, M, W = 19, 18, 5
N_POS = 2380
N_ASSIGN = 6752
TOTAL = 16069760


def sparse_survivors(t0):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A8 = crack44.assignments(W)
    assert len(A8) == N_ASSIGN == 6 ** W - 4 ** W
    assert (np.abs(A8) == 3).any(axis=1).all()
    assert (A8 != 0).all()
    A32 = A8.astype(np.int32)
    mats = [(p,) + crack44.screen_mats(T, M, p)
            for p in crack44.ROOT_PRIMES]
    combos = list(itertools.combinations(range(1, M), W - 1))
    assert len(combos) == N_POS == comb(M - 1, W - 1)
    for n, pos in enumerate(combos):
        if n and n % 500 == 0:
            print(f'    progress supports={n}/{N_POS} '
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
    assert len(sys.argv) == 1, sys.argv
    assert comb(17, 4) == N_POS and 6 ** 5 - 4 ** 5 == N_ASSIGN
    assert N_POS * N_ASSIGN == TOTAL == crack44.box_count(M, W)
    print(f'price c19_deg18_w5_abs3_present pos_sets={N_POS} '
          f'assignments={N_ASSIGN} total={TOTAL} '
          f'executed=[(18,5)] deferred=[]', flush=True)
    cfg = crack44.SLICES[T]
    sl, base_local, base_kernel = crack44.build_base(T)

    # self-tests (lean)
    rng = np.random.default_rng(20261221)
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert crack44.verify_hit(T, u, v), (T, u)
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(crack44.root_screen_rows(T, len(u) - 1, row)) == 1
        assert len(crack44.norm_screen(T, row)) == 1
    A8 = crack44.assignments(W)
    for _ in range(30):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = A8[rng.integers(len(A8))]
        assert row[0] != 0 and (np.abs(row) == 3).any()
        assert int((row != 0).sum()) == W
        expect = 1 if crack44.brute_pass(
            T, row, crack44.ROOT_PRIMES) else 0
        assert len(crack44.root_screen_rows(
            T, M, row[None, :])) == expect
    rows = np.zeros((25, M), dtype=np.int8)
    for i in range(25):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
    for p in (101, 103):
        got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
        for row, g in zip(rows, got):
            u = list(map(int, row)) + [1]
            exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
            assert int(g) == exact, (u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test exact_count=1 known_hits_survive=1 '
          'sparse_eq_brute=1 batch_det_vs_exact_norm=1 '
          f'mutation_norm683=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for tested, srows in sparse_survivors(t0):
        seen += tested
        if len(srows):
            surv.append(srows)
    assert seen == TOTAL, (seen, TOTAL)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    root_len = len(coeffs)
    print(f'  root_screen tested={seen} root_survivors={root_len} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)
    coeffs = crack44.norm_screen(T, coeffs)
    print(f'  norm_screen norm_survivors={len(coeffs)} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] != 0 and any(abs(c) == 3 for c in u[:-1])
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
            if g == 1:
                raising.append(hit)
            print(f'    hit cell=(18,5) u={u} v={v} '
                  f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack65 c19_deg18_w5_abs3_present=1 '
          f'executed=[(18,5)] deferred=[] '
          f'pos_sets={N_POS} assignments={N_ASSIGN} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_executed_cell_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: single cell 16,069,760 executed '
          'whole, no partition/deferral needed; disjoint from '
          'crack52 deg17 and crack44 deg13..16 by degree, '
          'crack25/crack43 by |3| present; crack44 machinery '
          'imported unedited, only drafts/crack65.py written; '
          'kill applies to (18,5) |3| present only -- deg18 '
          'w>=6 with |3|, |c|>=4, dense boxes and crack52 '
          'deferred b4..b7 remain open; a hit would still owe '
          'iso discharge (isoUsed=1), independence, '
          'saturation, Coleman, delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
