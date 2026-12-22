#!/usr/bin/env python3
"""Moonshot crack69: C19 deg18 w6 coeffs -3..3, |3| present,
exact partition, execute ONE subcell c0 in {+1,+2}.

Context (2026-12-21): H2 open. C19 span 5/6 gap-1, missing
functional c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7,
GRH labels whole). Box: C19 only, monic u deg m=18, weight
w=6 (nonzero lower coeffs, c_0!=0), lower coeffs in
{-3,-2,-1,0,1,2,3}, at least one |c_i|=3. Disjoint from
crack65 (18,5) by weight, crack52 deg17 / crack44 deg13..16
|3| present by degree, crack25 (deg13..18 w<=6 coeffs -2..2)
and crack43 (deg17..18 w7 coeffs -2..2) by |3| present.
New territory as briefed; deg18 w>=7 with |3| not in lane.

EXACT PARTITION (asserted in code): supports C(17,5)=6,188
(c_0 fixed, other 5 from 1..17); assignments/support
6^6-4^6=42,560; cell total 6,188*42,560=263,361,280
(= crack44.box_count(18,6); whole cell does not fit
timeout<=300). Partition by c_0 class (c_0!=0 always, so
disjoint+exhaustive; c_0=+-3 supplies |3|, hence 6^5 rows;
|c_0| in {1,2} needs |3| among other 5, hence 6^5-4^5=6,752
rows per c_0 value):
  c0 in {+1,+2}: 6,188*13,504 = 83,562,752  EXECUTED
  c0 in {-1,-2}: 6,188*13,504 = 83,562,752  deferred
  c0 = +3      : 6,188* 7,776 = 48,117,888  deferred
  c0 = -3      : 6,188* 7,776 = 48,117,888  deferred
  sum = 263,361,280.
Sizing: 300-support benchmark of executed subcell ran
0.64M/s (projected screen ~132s); whole cell projected
~410s > cap, hence one subcell only. Deferred pieces named
in RESULT, NOT killed.

Method (crack65/crack44 machinery imported unedited, only
assignment filter c0 in {1,2} restated): (1) simple-bad-root
screen primes 5..101, sparse support-only, progress every
1000 supports; (2) norm-QR screen primes 101..149;
(3) exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u|v^2-f_19
asserted per hit; (4) scoring vs C19 base
D0+orbit+D14+crack20 (raising iff c5+c6=1); base
span/functional asserted, every hit printed u+v+coords
(non-raising too), ramified passers printed with u+coords.

Self-tests: partition counts/disjointness/exhaustiveness vs
full assignment matrix; filtered row count 13,504 and
c0/|3|/weight properties; sparse screen vs brute on random
in-subcell rows; known C19 hits survive root+norm screens;
batch determinant vs exact norm; mutation norm 683
nonsquare; tested count asserted = 83,562,752.

Kill criterion (pre-registered): no raising hit kills
exactly subcell c0 in {+1,+2} of (18,6) |3| present as
producer of missing C19 generator; deferred c0 in
{-1,-2},{+3},{-3} pieces (179,798,528), deg18 w>=7 |3|,
|c|>=4, dense boxes remain open. Raising hit still owes iso
discharge (isoUsed=1), independence, saturation, Coleman,
delta_class. delta_paid=0 closes=0 either way, GRH whole.
Light numpy+exact; PARI only in reconstruct on passers.
No git/Lean/GHA. timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 232.9s): NO HIT AT ALL in
executed subcell c0 in {+1,+2} -- tested=83,562,752
root_survivors=9,189 norm_survivors=15 exact_norm_pass=0
hits=0 raising=0 ramified_square=0 ramified_other=0
(no u/v/coords); C19 span stays 5/6, c5+c6=1 missing;
kill met for executed subcell only. Deferred in (18,6):
c0 in {-1,-2} 83,562,752, c0=+3 48,117,888, c0=-3
48,117,888 (total 179,798,528); plus deg18 w>=7 |3|,
|c|>=4, dense. delta_paid=0 closes=0 GRH whole.

RESULT crack69 c19_deg18_w6_abs3_present=1
executed=[(18,6,c0_in_1_2)]
deferred=[(18,6,c0_in_m1_m2),(18,6,c0_p3),(18,6,c0_m3)]
cell=263361280 pos_sets=6188 assignments=42560
executed_count=83562752 deferred_count=179798528
tested=83562752 root_survivors=9189 norm_survivors=15
exact_norm_pass=0 hits=0 raising_hits=0
ramified_square=0 ramified_other=0 t19_span=5/6->5/6
kill_executed_subcell_as_producer=1 delta_paid=0 closes=0
grh=1
EXIT:0

Friction footer: benchmark 0.64M/s projected ~132s screen
but contended run took 231s root screen (232.9s total,
~0.36M/s) -- still inside cap, but subcell sizing must
discount benchmark ~2x under swarm load; a c0>0 half
(131.7M) would have timed out and lost the kill. Exact
partition asserted vs full assignment matrix; crack44/
crack65 machinery imported unedited, only
drafts/crack69.py written. Kill applies to c0 in {+1,+2}
subcell of (18,6) only; deferred pieces above remain.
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

T, M, W = 19, 18, 6
N_POS = 6188
N_ASSIGN = 42560
TOTAL = 263361280
EXEC_ROWS = 13504            # per support, c0 in {1,2}
EXECUTED = 83562752
DEFERRED = TOTAL - EXECUTED  # 179,798,528


def sparse_survivors(t0, A8):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A32 = A8.astype(np.int32)
    mats = [(p,) + crack44.screen_mats(T, M, p)
            for p in crack44.ROOT_PRIMES]
    combos = list(itertools.combinations(range(1, M), W - 1))
    assert len(combos) == N_POS == comb(M - 1, W - 1)
    for n, pos in enumerate(combos):
        if n and n % 1000 == 0:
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
    assert comb(17, 5) == N_POS and 6 ** 6 - 4 ** 6 == N_ASSIGN
    assert N_POS * N_ASSIGN == TOTAL == crack44.box_count(M, W)

    # exact partition vs full assignment matrix
    full = crack44.assignments(W)
    assert len(full) == N_ASSIGN
    assert (full != 0).all() and (np.abs(full) == 3).any(axis=1).all()
    pieces = {}
    for name, vals in [('c0_p1p2', (1, 2)), ('c0_m1m2', (-1, -2)),
                       ('c0_p3', (3,)), ('c0_m3', (-3,))]:
        pieces[name] = np.isin(full[:, 0], vals)
    cover = sum(pieces.values())
    assert (cover == 1).all()          # disjoint + exhaustive
    assert pieces['c0_p1p2'].sum() == EXEC_ROWS == 2 * (6 ** 5 - 4 ** 5)
    assert pieces['c0_m1m2'].sum() == EXEC_ROWS
    assert pieces['c0_p3'].sum() == pieces['c0_m3'].sum() == 6 ** 5
    assert N_POS * (2 * EXEC_ROWS + 2 * 6 ** 5) == TOTAL
    assert EXECUTED == N_POS * EXEC_ROWS and DEFERRED == 179798528
    A8 = full[pieces['c0_p1p2']]
    assert len(A8) == EXEC_ROWS
    assert set(np.unique(A8[:, 0]).tolist()) == {1, 2}
    assert (np.abs(A8) == 3).any(axis=1).all()
    print(f'price c19_deg18_w6_abs3_present cell={TOTAL} '
          f'pos_sets={N_POS} assignments={N_ASSIGN} '
          f'partition c0_p1p2={EXECUTED} c0_m1m2={EXECUTED} '
          f'c0_p3={N_POS * 6 ** 5} c0_m3={N_POS * 6 ** 5} '
          f'executed=[(18,6,c0_in_1_2)] deferred_count={DEFERRED}',
          flush=True)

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
    for _ in range(30):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = A8[rng.integers(len(A8))]
        assert row[0] in (1, 2) and (np.abs(row) == 3).any()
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
    print('self_test partition_exact=1 filtered_rows=1 '
          'known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    seen, surv = 0, []
    for tested, srows in sparse_survivors(t0, A8):
        seen += tested
        if len(srows):
            surv.append(srows)
    assert seen == EXECUTED, (seen, EXECUTED)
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
        assert u[0] in (1, 2) and any(abs(c) == 3 for c in u[:-1])
        assert sum(1 for c in u[:-1] if c) == W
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
            print(f'    hit cell=(18,6,c0_in_1_2) u={u} v={v} '
                  f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack69 c19_deg18_w6_abs3_present=1 '
          f'executed=[(18,6,c0_in_1_2)] '
          f'deferred=[(18,6,c0_in_m1_m2),(18,6,c0_p3),'
          f'(18,6,c0_m3)] cell={TOTAL} pos_sets={N_POS} '
          f'assignments={N_ASSIGN} executed_count={EXECUTED} '
          f'deferred_count={DEFERRED} tested={seen} '
          f'root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_executed_subcell_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: whole (18,6) cell 263,361,280 does '
          'not fit timeout<=300, so exact c0-class partition '
          'asserted and ONE subcell c0 in {+1,+2} '
          '(83,562,752) executed, sized by 300-support '
          'benchmark 0.64M/s; deferred c0 in {-1,-2} '
          '(83,562,752) and c0=+-3 (48,117,888 each) named, '
          'not killed. crack44/crack65 machinery imported '
          'unedited, only drafts/crack69.py written. Kill '
          'applies to executed subcell only; deg18 w>=7 |3|, '
          '|c|>=4, dense boxes remain open; a hit would still '
          'owe iso discharge (isoUsed=1), independence, '
          'saturation, Coleman, delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
