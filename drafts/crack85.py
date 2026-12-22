#!/usr/bin/env python3
"""Moonshot crack85: C19 deg15 w7 coeffs -3..3, |3| present,
exact (c0,c_top) partition, execute ONE subcell cell7 (-2,-2).
Copied from crack75.py (cell0 (-3,-3) already executed there).

Filename check 2026-12-21: crack85.py did not exist.

Context: H2 open. C19 span 5/6 gap-1, missing functional
c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7, GRH labels
whole). Cell: monic u deg m=15, weight w=7 (nonzero lower
coeffs, c_0!=0), lower coeffs in {-3,-2,-1,0,1,2,3}, at
least one |c_i|=3. Disjoint from crack27/36 (15,7) coeffs
-2..2 |2| present by |3| present; from crack44 (deg13..16
w5..6 |3| present) by weight; from crack71 (13,7) |3| by
degree. No prior (15,7) |3| lane found in drafts/crack*.py.

Exact partition by (c0, c_top), c_top = coefficient at the
highest support position (last assignment column), each in
{-3,-2,-1,1,2,3}: 36 disjoint exhaustive cells.
Supports C(14,6)=3,003 ({0} plus 6 of positions 1..14);
assignments/support 6^7-4^7=263,552; cell
3,003*263,552=791,446,656 (whole cell >> timeout<=300).
Per support middle 5 coeffs free in 6 values if |c0|=3 or
|c_top|=3 (6^5=7,776), else need |3| among them
(6^5-4^5=6,752). Cell counts: 20 cells of
3,003*7,776=23,351,328 and 16 cells of
3,003*6,752=20,276,256; sum asserted = 791,446,656.
Executed: ONE cell only, cell7 lexicographic
(c0=-2, c_top=-2), 20,276,256 (neither endpoint |3|, so
middle must supply |3|: 6^5-4^5=6,752/support). Deferred:
other 35 cells, 771,170,400 (20x23,351,328+15x20,276,256),
rerunnable one per lane by index:
`crack85.py <0..35>`. Kill applies ONLY to executed cell.

Method (crack33/71 machinery imported unedited, only
assignment filter (c0,c_top)=(-2,-2) restated):
assignments(7) filtered (6,752 rows) through simple-bad-root
screen primes 5..101 support-only, norm-QR screen
101..149, exact Norm+square, separability,
crack19.reconstruct_v_exact, own exact division
u|v^2-f_19 asserted per hit (verify_hit), scoring vs C19
base D0+orbit+D14+crack20 (raising iff c5+c6=1); every hit
printed u+v+coords (non-raising too), ramified classified.

Self-tests: partition counts vs closed forms + sum +
empirical assignment-matrix counts for all 36 cells;
filtered count executed//len(SUPPORTS)=6,752 and |3| presence; sparse vs brute
random in-subcell; known C19 hits survive root+norm
screens; tested count asserted = executed = 20,276,256.

Kill criterion (pre-registered): no raising hit kills
exactly cell7 (c0,c_top)=(-2,-2) subcell of (15,7) |3| present
as producer of missing C19 generator; nothing about
deferred 35 cells or other territory. Raising hit owes iso
discharge (isoUsed=1), independence, saturation, Coleman,
delta_class. delta_paid=0 closes=0 either way, GRH whole.
Light only: numpy+exact; no git/Lean/GHA/Magma.
timeout<=300 python3 -u.

RESULT (2026-12-21 run, 155.3s): cell7 (-2,-2) tested
20,276,256, root_survivors=2,131, norm_survivors=0,
exact_norm_pass=0, hits=0, raising_hits=0,
ramified_square=0, ramified_other=0, t19_span 5/6->5/6,
kill_subcell7_as_producer=1, delta_paid=0 closes=0 grh=1.
EXIT:0. No u+v+coords (no hits). Deferred 35 cells
771,170,400 not killed.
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

M, W = 15, 7
VALS = (-3, -2, -1, 1, 2, 3)
CELLS = [(a, b) for a in VALS for b in VALS]
CELL = c33.box_count(M, W)
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))


def cell_count(cell):
    a, b = cell
    per = 6 ** 5 if (abs(a) == 3 or abs(b) == 3) else 6 ** 5 - 4 ** 5
    return len(SUPPORTS) * per


PARTITION = {c: cell_count(c) for c in CELLS}


def subcell_survivors(cell):
    """Yield (tested, dense int8 survivors) per support,
    assignments restricted (c0,c_top)=cell (crack71 logic).
    assignments(W) already enforces some |c_i|=3."""
    a, b = cell
    A7 = c33.assignments(W)
    A7 = A7[(A7[:, 0] == a) & (A7[:, -1] == b)]
    assert len(A7) == cell_count(cell) // len(SUPPORTS)
    assert (A7[:, 0] == a).all() and (A7[:, -1] == b).all()
    assert (np.abs(A7) == 3).any(axis=1).all()
    A32 = A7.astype(np.int32)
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
            rows[:, idx] = A7[keep_idx]
        yield len(A32), rows


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    cell_idx = int(sys.argv[1]) if len(sys.argv) > 1 else 0
    assert len(sys.argv) <= 2 and 0 <= cell_idx < 36, sys.argv
    cell = CELLS[cell_idx]
    executed = PARTITION[cell]
    deferred = CELL - executed
    assert CELL == 791446656 == comb(14, 6) * (6 ** 7 - 4 ** 7)
    assert len(SUPPORTS) == 3003
    assert sorted(PARTITION.values()) == \
        [20276256] * 16 + [23351328] * 20, PARTITION
    assert sum(PARTITION.values()) == CELL
    A7 = c33.assignments(W)
    for c, cnt in PARTITION.items():
        emp = int(((A7[:, 0] == c[0]) &
                   (A7[:, -1] == c[1])).sum()) * len(SUPPORTS)
        assert emp == cnt, (c, emp, cnt)
    print(f'price cell_15_7_abs3={CELL} '
          f'partition_cells=36 '
          f'20x23351328+16x20276256 '
          f'executing cell{cell_idx}={cell} count={executed} '
          f'deferred_cells=35 deferred_count={deferred}',
          flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]

    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    sub = A7[(A7[:, 0] == cell[0]) & (A7[:, -1] == cell[1])]
    assert len(sub) == executed // len(SUPPORTS)
    for _ in range(20):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = sub[rng.integers(len(sub))]
        expect = 1 if c33.brute_pass(19, row, c33.ROOT_PRIMES) else 0
        assert len(c33.root_screen_rows(19, M, row[None, :])) == expect
    print(f'self_test partition_exact=1 known_hits_survive=1 '
          f'sparse_eq_brute=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for i, (tested, rows) in enumerate(subcell_survivors(cell)):
        seen += tested
        if len(rows):
            surv.append(rows)
        if (i + 1) % 500 == 0 or i + 1 == len(SUPPORTS):
            el = time.time() - t0
            print(f'  progress supports={i + 1}/{len(SUPPORTS)} '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} elapsed={el:.1f}s '
                  f'rate={seen / max(el, 1e-9):.0f}/s', flush=True)
    assert seen == executed, seen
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
        assert u[0] == cell[0] and sum(1 for c in u[:-1] if c) == W
        top = max(i for i, c in enumerate(u[:-1]) if c)
        assert u[top] == cell[1], (u, top)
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
                print(f'    ramified_square u={u} '
                      f'kernel_coords={kernel}', flush=True)
            else:
                ramified.append(u)
                print(f'    ramified_other u={u}', flush=True)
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
    for u, v, kernel, g, new_span in hits:
        print(f'HIT u={u} v={v} kernel_coords={kernel} '
              f'{cfg["gap_name"]}={g} new_span={new_span}/{cfg["ker"]}')
    for u in ramified:
        print(f'RAMIFIED_OTHER u={u}')
    print(f'RESULT crack85 c19_deg15_w7_abs3_present_'
          f'subcell{cell_idx}_c0_ctop={cell} cell={CELL} '
          f'partition=36cells_20x23351328_16x20276256 '
          f'executed_count={seen} deferred_cells=35 '
          f'deferred_count={deferred} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_subcell{cell_idx}_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: copied crack75; hardcoded '
          '7776 assert (valid only for |endpoint|=3 cells) '
          'fixed to executed//len(SUPPORTS) (=6,752 for '
          'cell7 (-2,-2), neither endpoint |3| so middle '
          'supplies |3|), and analogous hardcoded '
          'seen==23351328 relaxed to seen==executed; '
          'cell7 only executed, other 35 cells '
          '(771,170,400) deferred/rerunnable by index, '
          'not killed. Raising hit still iso-gated '
          '(isoUsed=1)+saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
