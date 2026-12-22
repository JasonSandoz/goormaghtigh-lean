#!/usr/bin/env python3
"""Moonshot crack70: C19 deg12 w9 coeffs -3..3, |3| present,
ONE exact subcell.

Filename check 2026-12-21: crack70.py did not exist.

Context: H2 open. C19 span 5/6, missing functional c5+c6=1
(indices 4,5, isoUsed=1, kerDimUpper=7, GRH labels whole).
Briefed deg18 w7 coeffs -2..2 |2| present is dead territory
via crack43 partition (cell0 deg17 c0>0 executed, rest
deferred there), so instead: monic u deg12, weight exactly 9
(9 nonzero lower coeffs, c0!=0), coeffs in {-3,-2,-1,0,1,2,3},
at least one |c_i|=3. Disjoint from crack32 deg9..12 w9
coeffs -2..2 |2| present (killed, 57,559,040, 0 hits) by
|3| present; from crack33/35/37/38 coeff-3 w<=8 by w=9;
from ternary by |3|.

Exact partition: supports = {0} plus 8 of positions 1..11:
C(11,8)=165. Assignments per support: 6^9-4^9=9,815,552.
Box total = 165*9,815,552 = 1,619,566,080 (>> cap).
Partition by (c0, c_top), c_top = coefficient at the highest
support position (last assignment column), each in
{-3,-2,-1,1,2,3}: 36 disjoint exhaustive cells. Per support
the middle 7 coeffs are free in 6 values if |c0|=3 or
|c_top|=3 (279,936=6^7), else need a |3| among them
(263,552=6^7-4^7). Cell counts: 20 cells of
165*279,936=46,189,440 and 16 cells of 165*263,552=
43,486,080; sum asserted = 1,619,566,080. Every cell fits
timeout<=300 at observed 0.34-1.13M/s screens (~40-136s).
Executed: ONE cell only, cell0 in lexicographic order
(c0=-3, c_top=-3), 46,189,440. Deferred: other 35 cells,
1,573,376,640, rerunnable one per lane by index:
`crack70.py <0..35>`. Kill applies ONLY to executed cell.

Method (crack33/54 machinery): assignments(9) filtered to
(c0,c_top)=(-3,-3) (279,936 rows) through simple-bad-root
screen primes 5..101 support-only (separable u|v^2-f19 over
Q => no simple bad root mod p; multiple bad roots allowed),
norm-QR screen 101..149, exact Norm + square test,
separability, crack19.reconstruct_v_exact, own exact
division u|v^2-f19 asserted per hit, scoring vs base
D0+orbit+D14+crack20 (raising iff c5+c6=1); every hit
printed u+v+coords (non-raising too). Perfect-square
exact-norm passers classified with gap asserted 0.

Self-tests: partition counts vs closed forms + sum +
empirical assignment-matrix counts for all 36 cells;
filtered count; sparse screen vs brute on random in-cell
rows; known C19 hits survive root+norm screens; tested
count asserted. Raising hit still owes iso discharge
(isoUsed=1), independence, saturation, Coleman
true-annihilator, delta_class. delta_paid=0 closes=0
either way, GRH labels whole. Light only: numpy + exact;
no git/Lean/GHA/heavy CAS. timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 147.5s): NO HIT AT ALL in cell0
(c0=-3, c_top=-3). tested=46,189,440, root_survivors=3,942,
norm_survivors=6, exact_norm_pass=0, hits=0, raising=0,
ramified=0 (no u/v/coords exist to report). C19 span stays
5/6, c5+c6=1 still missing; kill criterion met for cell0
only. Deferred: cells 1..35, 1,573,376,640, rerunnable
`crack70.py <1..35>` one per lane. delta_paid=0 closes=0,
GRH labels whole, isoUsed=1.

RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1
box=1619566080 partition_cells=36 executed_cell=0 c0=-3
c_top=-3 deferred_count=1573376640 tested=46189440
root_survivors=3942 norm_survivors=6 exact_norm_pass=0
hits=0 raising_hits=0 ramified_square=0 ramified_other=0
t19_span=5/6->5/6 kill_executed_cell_as_producer=1
delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: (c0,c_top) 36-cell partition makes the
1.62B deg12 w9 coeff-3 box lane-sized (43.5-46.2M/cell,
all fit cap) where c0-only partition gives 6 cells of
~260-277M that do not; dispatch deferred cells one per
lane by index (crack70.py 1..35) in parallel, never
serially; u+v+coords recorded for every hit (none); any
hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus
saturation/Coleman/delta_class. Net rate 0.31M/s contended
(147.5s incl. 18s self-tests), so one cell/lane is right.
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
import crack33 as c33                        # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

M, W = 12, 9
VALS = (-3, -2, -1, 1, 2, 3)
CELLS = [(a, b) for a in VALS for b in VALS]
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))
BOX = comb(11, 8) * (6 ** 9 - 4 ** 9)


def cell_count(cell):
    a, b = cell
    per = 6 ** 7 if (abs(a) == 3 or abs(b) == 3) else 6 ** 7 - 4 ** 7
    return len(SUPPORTS) * per


PARTITION = {c: cell_count(c) for c in CELLS}


def subcell_survivors(cell):
    a, b = cell
    A8 = c33.assignments(W)
    A8 = A8[(A8[:, 0] == a) & (A8[:, -1] == b)]
    assert len(A8) == cell_count(cell) // len(SUPPORTS)
    assert (A8[:, 0] == a).all() and (A8[:, -1] == b).all()
    A32 = A8.astype(np.int32)
    mats = [(p,) + c33.screen_mats(19, M, p)
            for p in c33.ROOT_PRIMES]
    for pos in SUPPORTS:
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
    rng = np.random.default_rng(20261221)
    assert len(sys.argv) <= 2, sys.argv
    ci = int(sys.argv[1]) if len(sys.argv) == 2 else 0
    assert 0 <= ci < 36, ci
    cell = CELLS[ci]
    assert BOX == 1619566080 == c33.box_count(M, W)
    assert len(SUPPORTS) == 165
    assert sorted(PARTITION.values()) == (
        [43486080] * 16 + [46189440] * 20), PARTITION
    assert sum(PARTITION.values()) == BOX
    A8 = c33.assignments(W)
    assert len(A8) == 6 ** 9 - 4 ** 9
    for c, cnt in PARTITION.items():
        emp = int(((A8[:, 0] == c[0])
                   & (A8[:, -1] == c[1])).sum()) * len(SUPPORTS)
        assert emp == cnt, (c, emp, cnt)
    deferred = [i for i in range(36) if i != ci]
    print(f'price C19 deg12_w9_abs3 box={BOX} cells=36 '
          f'cell_counts=20x46189440+16x43486080 '
          f'executing_cell={ci} c0_ctop={cell} '
          f'count={PARTITION[cell]} '
          f'deferred_cells={deferred} '
          f'deferred_count={BOX - PARTITION[cell]}', flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    sub = A8[(A8[:, 0] == cell[0]) & (A8[:, -1] == cell[1])]
    for _ in range(20):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = sub[rng.integers(len(sub))]
        expect = 1 if c33.brute_pass(19, row, c33.ROOT_PRIMES) else 0
        assert len(c33.root_screen_rows(19, M, row[None, :])) == expect
    print(f'self_test partition36_exact=1 known_hits_survive=1 '
          f'sparse_eq_brute=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for i, (tested, rows) in enumerate(subcell_survivors(cell)):
        seen += tested
        if len(rows):
            surv.append(rows)
        if (i + 1) % 55 == 0 or i + 1 == len(SUPPORTS):
            el = time.time() - t0
            print(f'  progress supports={i + 1}/{len(SUPPORTS)} '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} elapsed={el:.1f}s '
                  f'rate={seen / max(el, 1e-9):.0f}/s', flush=True)
    assert seen == PARTITION[cell], seen
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    if len(coeffs):
        assert (coeffs[:, 0] == cell[0]).all()
    root_len = len(coeffs)
    coeffs = c33.norm_screen(19, coeffs)

    hits, raising, ramified = [], [], []
    ramified_square = norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == cell[0]
        assert sum(1 for c in u[:-1] if c) == W
        assert max(i for i, c in enumerate(u[:-1]) if c) >= 8
        assert u[max(i for i, c in enumerate(u[:-1]) if c)] == cell[1]
        assert any(abs(c) == 3 for c in u[:-1])
        wpoly = remainder_mod_monic(19, u)
        if all(x == 0 for x in wpoly):
            ramified.append(u)
            continue
        nrm = norm_in_algebra(wpoly, u)
        if nrm == 0:
            ramified.append(u)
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
            else:
                ramified.append(u)
            continue
        for v in crack19.reconstruct_v_exact(19, u, wpoly):
            assert c33.verify_hit(19, u, v), (u, v)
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
            print(f'    hit u={u} v={v} kernel_coords={kernel} '
                  f'{cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack70 C19_deg12_w9_coeff3_abs3_present=1 '
          f'box={BOX} partition_cells=36 '
          f'executed_cell={ci} c0={cell[0]} c_top={cell[1]} '
          f'deferred_cells={deferred} '
          f'deferred_count={BOX - seen} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->'
          f'{combined}/{cfg["ker"]} '
          f'kill_executed_cell_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: (c0,c_top) 36-cell partition makes '
          'the 1.62B deg12 w9 coeff-3 box lane-sized '
          '(43.5-46.2M/cell, all fit cap) where c0-only '
          'partition gives 6 cells of ~260-277M that do not; '
          'dispatch deferred cells one per lane by index '
          '(crack70.py 1..35) in parallel, never serially; '
          'u+v+coords recorded for every hit; any hit still '
          'iso-gated (C19 isoUsed=1, kerDimUpper=7) plus '
          'saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
