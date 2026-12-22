#!/usr/bin/env python3
"""Moonshot crack98: C19 deg14 w7 coeffs -3..3, |3| present,
exact c0 x support-half partition, execute c0=+2/half1 subcell.

Filename check 2026-12-21: crack98.py did not exist (free;
crack97 highest at check).
Prior (14,7) |3| lanes: crack74 c0=+3/half0, crack79
c0=+3/half1, crack83 c0=-3/half0, crack84 c0=-3/half1
(each 40,030,848), crack92 c0=-2/half0, crack94
c0=-2/half1, crack95 c0=+2/half0, crack96 c0=-1/half0
(each 36,516,480); this lane is c0=+2/half1, complement
of crack95. In-file Result EXIT:0 NO HIT verified at
check for crack79/83/94/95/96; crack74/84/92 carry no
in-file Result line, completion taken from lane
ordering/deferred lists, not re-verified here (same
caveat style as crack90 re crack86). Parallel lanes
after brief not netted in prior/deferred accounting.

Context (2026-12-21): H2 open. C19 span 5/6 gap-1, missing
functional c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7,
GRH labels whole). Cell: monic u deg m=14, weight w=7
(nonzero lower coeffs, c_0!=0), lower coeffs in
{-3,-2,-1,0,1,2,3}, at least one |c_i|=3. Disjoint from
crack36 (14,7) coeffs -2..2 by |3| present; from crack44
(deg13..16 w5..6 |3| present) by weight; from crack71/77/
80/86/88/90 (13,7) |3| present by degree; from crack74/79/
83/84/92/94/96 by c0 value; from crack95 by support-half.

Exact partition by c0 (6 values, c0!=0) x support-half:
supports C(13,6)=1716 ({0} plus 6 of positions 1..13),
lexicographic; half0 = lex indices 0..857 (first
(1,2,3,4,5,6), last (2,3,4,8,9,11)), half1 = 858..1715
(first (2,3,4,8,9,12), last (8,9,10,11,12,13)); 858
supports each. Assignments/support 6^7-4^7=263,552; cell
1716*263,552=452,255,232.
12 disjoint+exhaustive subcells:
  c0=+-3, each half:     858*6^6        = 40,030,848 (4)
  c0=+-1,+-2, each half: 858*(6^6-4^6)  = 36,516,480 (8)
  sum = 4*40,030,848 + 8*36,516,480 = 452,255,232.
(c0=+-3 supplies |3|, other 6 free in {-3,-2,-1,1,2,3};
c0=+2 does NOT supply |3|, needs |3| among other 6, hence
filtered rows 6^6-4^6=42,560/support.)
EXECUTED: c0=+2, half1, 36,516,480. Prior done nominal
(c0=+-3 both halves + c0=-2 both halves + crack95
c0=+2/half0 + crack96 c0=-1/half0) 306,189,312 modulo
caveats. Deferred after this: 3 subcells (c0=+1 both
halves, c0=-1/half1), 109,549,440; plus deg14 w>=8 /
deg15..18 w7 with |3|, |c|>=4, dense boxes.
Sizing: same 36,516,480 as crack95 (157.4s EXIT:0) and
crack96 (126.7s EXIT:0); fits timeout<=300.

Method (crack33 machinery imported unedited, crack95
template): assignments(W=7) filtered c0=+2 (42,560 rows)
over half1 supports through simple-bad-root screen
(primes 5..101, support-only), norm-QR screen (101..149),
exact Norm+square, separability,
crack19.reconstruct_v_exact, own exact division
u|v^2-f_19 asserted per hit (verify_hit), scoring vs C19
base D0+orbit+D14+crack20 (raising iff c5+c6=1); every
hit printed u+v+coords, ramified classified.

Self-tests: partition vs closed forms/sum/assignment
matrix; boundary supports asserted; filtered count
6^6-4^6=42,560, c0=+2 and |3| presence; sparse vs brute
random in-subcell; known C19 hits survive root+norm
screens; total tested asserted 36,516,480.

Kill criterion (pre-registered): no raising hit kills
exactly c0=+2/half1 subcell of (14,7) |3| present as
producer of missing C19 generator; nothing about
the 3 deferred subcells or other territory. Raising
hit owes iso discharge (isoUsed=1), independence,
saturation, Coleman, delta_class. delta_paid=0 closes=0
either way, GRH whole. Light only: numpy+exact; no
git/Lean/GHA/Magma. timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 147.7s): NO HIT AT ALL in
c0=+2/half1 subcell -- span 5/6->5/6, c5+c6=1 missing,
kill met for this subcell. tested=36,516,480
root_survivors=3,674 norm_survivors=12 exact_norm_pass=0
hits=0 raising=0 ramified=0 (no u/v/coords).
delta_paid=0 closes=0 grh=1.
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

M, W, C0, HALF = 14, 7, 2, 1
CELL = c33.box_count(M, W)
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))
HALVES = [SUPPORTS[:858], SUPPORTS[858:]]
PARTITION = {(c, h): len(HALVES[h]) * (6 ** 6 if abs(c) == 3
                                       else 6 ** 6 - 4 ** 6)
             for c in (-3, -2, -1, 1, 2, 3) for h in (0, 1)}
EXEC = (C0, HALF)
PRIOR_DONE = 306189312  # c0=+-3/-2 both halves + crack95 +2/half0 + crack96 -1/half0 (nominal)
DEFERRED = CELL - PRIOR_DONE - PARTITION[EXEC]
DEFERRED_CELLS = [k for k in sorted(PARTITION)
                  if k not in (EXEC, (3, 0), (3, 1),
                               (-3, 0), (-3, 1), (-2, 0), (-2, 1),
                               (2, 0), (-1, 0))]


def subcell_survivors():
    """Yield (tested, dense int8 survivors) per half1 support,
    assignments restricted c0=+2 (crack33 sparse logic).
    assignments(W) already enforces some |c_i|=3; c0=+2
    does not supply it, so filter gives 6^6-4^6 rows."""
    A7 = c33.assignments(W)
    A7 = A7[A7[:, 0] == C0]
    assert len(A7) == 6 ** 6 - 4 ** 6 == 42560
    assert (A7[:, 0] == C0).all()
    assert (np.abs(A7) == 3).any(axis=1).all()
    A32 = A7.astype(np.int32)
    mats = [(p,) + c33.screen_mats(19, M, p)
            for p in c33.ROOT_PRIMES]
    for pos in HALVES[HALF]:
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
    assert CELL == 452255232 == comb(13, 6) * (6 ** 7 - 4 ** 7)
    assert len(SUPPORTS) == 1716
    assert [len(h) for h in HALVES] == [858, 858]
    assert HALVES[0][0] == (1, 2, 3, 4, 5, 6)
    assert HALVES[0][-1] == (2, 3, 4, 8, 9, 11)
    assert HALVES[1][0] == (2, 3, 4, 8, 9, 12)
    assert HALVES[1][-1] == (8, 9, 10, 11, 12, 13)
    assert set(HALVES[0]).isdisjoint(HALVES[1])
    assert sorted(HALVES[0] + HALVES[1]) == SUPPORTS
    expect = {(c, h): (40030848 if abs(c) == 3 else 36516480)
              for c in (-3, -2, -1, 1, 2, 3) for h in (0, 1)}
    assert PARTITION == expect, PARTITION
    assert sum(PARTITION.values()) == CELL
    assert PARTITION[EXEC] == 36516480
    assert PRIOR_DONE == 4 * 40030848 + 4 * 36516480
    assert DEFERRED == 109549440 == 3 * 36516480
    assert sum(PARTITION[k] for k in DEFERRED_CELLS) == DEFERRED
    assert PRIOR_DONE + PARTITION[EXEC] + DEFERRED == CELL
    assert len(DEFERRED_CELLS) == 3
    assert set(DEFERRED_CELLS) == {(1,0),(1,1),(-1,1)}
    A7 = c33.assignments(W)
    for (c, h), cnt in PARTITION.items():
        assert int((A7[:, 0] == c).sum()) * len(HALVES[h]) == cnt
    print(f'price cell_14_7_abs3={CELL} '
          f'partition_c0_x_half={PARTITION} '
          f'executing c0=+2 half=1 count={PARTITION[EXEC]} '
          f'prior_done={PRIOR_DONE} '
          f'deferred_after_this={DEFERRED} '
          f'deferred_subcells={DEFERRED_CELLS}', flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]

    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    sub = A7[A7[:, 0] == C0]
    assert len(sub) == 42560
    assert (np.abs(sub) == 3).any(axis=1).all()
    for _ in range(20):
        pos = HALVES[HALF][int(rng.integers(len(HALVES[HALF])))]
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = sub[rng.integers(len(sub))]
        assert row[0] == C0 and (np.abs(row) == 3).any()
        expect_pass = 1 if c33.brute_pass(19, row,
                                          c33.ROOT_PRIMES) else 0
        assert len(c33.root_screen_rows(19, M, row[None, :])) \
            == expect_pass
    print(f'self_test partition_exact=1 known_hits_survive=1 '
          f'sparse_eq_brute=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for i, (tested, rows) in enumerate(subcell_survivors()):
        seen += tested
        if len(rows):
            surv.append(rows)
        if (i + 1) % 100 == 0 or i + 1 == len(HALVES[HALF]):
            el = time.time() - t0
            print(f'  progress supports={i + 1}/{len(HALVES[HALF])} '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} elapsed={el:.1f}s '
                  f'rate={seen / max(el, 1e-9):.0f}/s', flush=True)
    assert seen == PARTITION[EXEC] == 36516480, seen
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    assert (coeffs[:, 0] == C0).all()
    root_len = len(coeffs)
    coeffs = c33.norm_screen(19, coeffs)

    hits, raising, ramified = [], [], []
    ramified_square = norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert u[0] == C0 and sum(1 for c in u[:-1] if c) == W
        assert any(abs(c) == 3 for c in u[:-1])
        assert tuple(i for i in range(1, M) if u[i]) in HALVES[HALF]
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
    print(f'RESULT crack98 c19_deg14_w7_abs3_present_'
          f'subcell_c0_eq_plus2_half1=1 cell={CELL} '
          f'partition_c0_x_half={PARTITION} '
          f'executed_count={seen} prior_done={PRIOR_DONE} '
          f'deferred_count={DEFERRED} '
          f'deferred_subcells={DEFERRED_CELLS} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_subcell_c0_plus2_half1_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: crack95 template HALF 0->1 '
          'only (C0=+2 unchanged; filtered rows '
          '6^6-4^6=42,560 since c0=+2 does not supply '
          '|3| -- asserted vs assignment matrix + |3| '
          'presence); prior_done=306,189,312 nominal '
          '(crack74/79 c0=+3 + crack83/84 c0=-3 + '
          'crack92/94 c0=-2 both halves + crack95 '
          'c0=+2/half0 + crack96 c0=-1/half0; in-file '
          'Result EXIT:0 NO HIT verified for '
          'crack79/83/94/95/96, crack74/84/92 no '
          'in-file Result, completion from lane '
          'ordering/deferred lists, not re-verified); '
          'deferred=109,549,440 over 3 subcells '
          '(c0=+1 both halves, c0=-1/half1; not '
          'netting parallel lanes after brief); '
          'boundary supports asserted. Only '
          'drafts/crack98.py written; no git/Lean/GHA. '
          'Raising hit still iso-gated (isoUsed=1)+'
          'saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
