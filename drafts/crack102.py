#!/usr/bin/env python3
"""Moonshot crack102: C19 deg17 w7 coeffs -3..3, |3| present,
exact (c0,c_top) cell x support-piece partition.

RESULT/EXIT BANKED (snapshot 2026-12-22T11:47Z, swarm133;
table drafts/swarm133_crack102_bank.md; re-grep RESULT+EXIT
in drafts/crack102_cell*_half*.log before dispatch -- this
snapshot goes stale as in-flight lanes land): 32/72
half-lanes banked, all hits=0 raising_hits=0 kill=1 EXIT:0;
fully killed cells 16/36 = 1,2,3,4,5,6,7,8,9,10,11,12,13,
14,15,23 (both halves each, no half-banked cell); tested
938,921,984 / 2,110,524,416 (44.5%). Remaining 40 half-lanes
/ 20 cells = 0,16,17,18,19,20,21,22,24,25,26,27,28,29,30,
31,32,33,34,35, volume 1,171,602,432. At snapshot cell16
half0/half1 + cell17 half1 logs existed with no RESULT:
in-flight, NOT banked/killed, counted remaining above.
(never "see runtime output"; crack73 lesson). Constructed
swarm122 per drafts/swarm121_c19_gap1_next.md (next cheapest
untried box) + drafts/swarm119_c19_crack102_construction.md
checklist (A1-A5+B1-B5+C1/C2). Construction != coverage:
nothing is killed by writing/self-testing this script.
Pre-construction re-grep 2026-12-22: no banked RESULT+EXIT
for (deg17,w7,|3|,cell15,half0,27035008); crack102.py was
absent (number claimed at construction).

Ceiling verbatim: (span 5/6, c5+c6=1 missing, isoUsed=1,
kerDimUpper=7, delta_paid=0, closes=0, GRH=1). H2 open.
C19 computed GRH-conditional kernel span 5/6, unique missing
functional c5+c6=1 (kernel indices 4,5). A raising hit gives
span 6/6 in the computed kernel only; iso discharge
(isoUsed=1), saturation, Coleman fusion, delta_class still
owed. It would not by itself close C19, let alone H2.

Territory: monic u deg m=17, weight w=7 (7 nonzero lower
coeffs, c_0!=0), lower coeffs in {-3,-2,-1,0,1,2,3}, at
least one |c_i|=3. First degree where w7|3| is untested
(deg13..16 dead ~2.81B hits=0, deg14 nominal --
swarm121). Disjoint from deg<=16 w7|3| by degree, from
deg17 w5..6 |3| (crack52) by weight, from |2|-present
boxes by |3| present.

Exact partition: (c0,c_top), c_top = coeff at highest
support position, each in {-3,-2,-1,1,2,3}: 36 disjoint
exhaustive cells, CELLS lex order. Supports
C(16,6)=8,008 ({0} plus 6 of positions 1..16, lex order);
assignments/support 6^7-4^7=263,552; whole box
8,008*263,552=2,110,524,416. Per support middle 5 coeffs:
6^5=7,776 if |c0|=3 or |c_top|=3 (endpoint cells, 20),
else 6^5-4^5=6,752 (interior cells, 16). Cell counts
20x62,270,208 + 16x54,070,016 = 2,110,524,416 (asserted,
plus empirical assignment-matrix counts for all 36 cells).
Support pieces (B1): half0=SUPPORTS[:4004],
half1=SUPPORTS[4004:] (4,004 each, disjoint, union all);
quarters q0..q3 = SUPPORTS[2002q:2002(q+1)] (2,002 each,
q subset of half q//2). Lane tested counts, asserted exact
before RESULT: half interior 27,035,008 (=4004*6,752),
half endpoint 31,135,104 (=4004*7,776), quarter interior
13,517,504, quarter endpoint 15,567,552. Wrong tested =
machinery bug, never a kill (B2b).

Pilot lanes (swarm117 pilot spec): P1 `15 0`, P2 `15 1`
(cell15 (c0,c_top)=(-1,+1) interior, 27,035,008 each);
P3 `23 0`, P4 `23 1` (cell23 (+1,+3) endpoint-|3|,
31,135,104 each); pilot total 116,340,224 of
2,110,524,416; deferred 68 half-lanes / 1,994,184,192.
Deferred != killed. THIS lane's target box (swarm122):
cell15 half0, tested exactly 27,035,008, command once
header-reviewed: `timeout 300 python3 -u drafts/crack102.py
15 0` (timeout 300 frozen, no raise).

Argv (B1): exactly two arguments `<cell 0..35> <piece>`,
piece exactly `0`|`1` (half) or `q0`|`q1`|`q2`|`q3`
(quarter, lowercase q); no default. Anything else (missing/
extra arg, cell out of range, `2`,`3`,`q4`,`Q0`,`--quarter`)
rejected before any enumeration. Quarter code existing does
not make quarter lanes dispatchable: gated by G3-red +
monitored first batch (A1/B4/C1).

Method (crack33/75/97 machinery imported unedited, screens/
scoring unchanged): assignments(7) filtered to the cell
(6,752 or 7,776 rows, derived from executed cell, not
crack97-hardcoded) through simple-bad-root screen primes
5..101 support-only, norm-QR screen 101..149, exact
Norm+square, separability, crack19.reconstruct_v_exact,
own exact division u|v^2-f_19 asserted per hit
(verify_hit), scoring vs C19 base D0+orbit+D14+crack20
(base rank 5, all base c5+c6=0; raising iff c5+c6=1,
indices 4,5). Every hit printed u+v+kernel_coords+c5+c6+
new_span, ramified classified ramified_square/ramified_other.
Light only: numpy+exact; PARI only inside
reconstruct_v_exact on passers. No Magma/Lean/GHA/git.

Kill criterion (pre-registered): bankable iff EXIT:0,
tested exact for the lane, RESULT+EXIT banked into this
header same turn, run under `timeout 300` (G0/B2).
raising_hits=0 then kills exactly the executed piece
(e.g. cell15 half0) as producer of a c5+c6=1 generator --
not half1, not cell15, not deg17, not w7|3|; span stays
5/6. raising_hits>=1 stops the queue: candidate only,
independent re-verification (re-derive coords, re-check
division, rank 6) before any span claim; ceiling does not
move in producing lane. timeout 124 banks nothing, cap
does not raise; timed-out half h replaced by exactly
q(2h)+q(2h+1) only under B1/B2/G3 rules, never counted
killed. Assert fail / wrong tested: stop class, diagnose,
fix under header review, re-lane same piece; quarter-split
to mask a bug prohibited (B2b).

Run conditions (dispatch/banking, swarm119 sec.3; B
supersedes A): A1 every gate-created lane explicit
`timeout 300`; quarter >260s/timeout terminal, no
eighth-split/cap raise. A2+B4 pilot exactly 4 concurrent
crack102 half-lanes, no other heavy lane beside them,
15s start window, launcher log (identity/argv/start/end/
exit/whole window) is validity evidence; licenses <=4
only (extended exactly 2, licenses <=2). A3+B2 amber
200<max<=260: one extended round only, per class;
extended (200,260] = persistent amber = red, quarter-split
class; >260/timeout red immediately. A4+B5 half-skew
max/min recorded, skew>1.5 with max<=200 downgrades green
to amber, never upgrades; either half timed out =>
skew=censored. B3 canonical queue recorded pre-launch
(interior cells {7,8,9,10,13,14,15,16,19,20,21,22,25,26,
27,28}; endpoint {0..6,11,12,17,18,23,24,29..35}, corners
{0,5,30,35} held out until G4; ascending cell, half0
before half1, skip banked). B4 quarter queue exactly 4
concurrent, first batch monitored (max<=200 continue <=4;
(200,260] remainder <=2; any >260/timeout terminal); G4
corner batch at endpoint licence Lc, verdict by corner
wall alone. C1 invalid monitored batch: no licence/verdict,
bankable lanes still count, re-select next canonical lanes
until a valid batch decides (quarter >260/timeout terminal
even if invalid); queue exhausted => no licence (fail-
closed). C2 verdict table carries both invalid rows.
deg18 w7|3| (3,261,719,552) gated behind pilot + explicit
mass-queue decision. Green timing alone does not license
the mass queue.

RESULT template (A5.2+B1 piece echo; per-slice fields
mandatory, missing isoUsed/kerDimUpper = incomplete banking):
RESULT crack102 c19_deg17_w7_abs3 cell=<n> piece=half0|half1|q0|q1|q2|q3 c0=<a> c_top=<b> tested=<exact> hits=<n> raising_hits=<n> root_survivors=<n> norm_survivors=<n> exact_norm_pass=<n> deferred=<n> kill=<0|1> t19_span=5/6-><X>/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=<s>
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

M, W = 17, 7
VALS = (-3, -2, -1, 1, 2, 3)
CELLS = [(a, b) for a in VALS for b in VALS]
BOX = c33.box_count(M, W)
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))
HALVES = [SUPPORTS[:4004], SUPPORTS[4004:]]
QUARTERS = [SUPPORTS[2002 * q:2002 * (q + 1)] for q in range(4)]


def per_support(cell):
    a, b = cell
    return 6 ** 5 if (abs(a) == 3 or abs(b) == 3) else 6 ** 5 - 4 ** 5


def cell_count(cell):
    return len(SUPPORTS) * per_support(cell)


PARTITION = {c: cell_count(c) for c in CELLS}


def parse_argv(argv):
    """B1: exactly <cell 0..35> <0|1|q0|q1|q2|q3>, no default.
    Reject everything else before any enumeration.
    Returns (cell_idx, piece_label, supports_slice)."""
    if len(argv) != 3:
        raise SystemExit(
            f'usage: crack102.py <cell 0..35> <0|1|q0|q1|q2|q3> '
            f'(got {argv[1:]!r}); no default lane')
    cell_s, piece_s = argv[1], argv[2]
    if cell_s not in {str(i) for i in range(36)}:
        raise SystemExit(f'cell must be 0..35, got {cell_s!r}')
    if piece_s in ('0', '1'):
        label = f'half{piece_s}'
        supports = HALVES[int(piece_s)]
    elif piece_s in ('q0', 'q1', 'q2', 'q3'):
        label = piece_s
        supports = QUARTERS[int(piece_s[1])]
    else:
        raise SystemExit(
            f'piece must be 0|1|q0|q1|q2|q3, got {piece_s!r}')
    return int(cell_s), label, supports


def lane_count(cell, supports):
    return per_support(cell) * len(supports)


def check_partition():
    """All partition/piece asserts (swarm119 sec.1), run
    before RESULT in main; also exercised by tiny self-test."""
    assert BOX == 2110524416 == comb(16, 6) * (6 ** 7 - 4 ** 7)
    assert len(SUPPORTS) == 8008 == comb(16, 6)
    assert SUPPORTS == sorted(SUPPORTS)
    assert [len(h) for h in HALVES] == [4004, 4004]
    assert [len(q) for q in QUARTERS] == [2002] * 4
    assert not (set(HALVES[0]) & set(HALVES[1]))
    assert HALVES[0] + HALVES[1] == SUPPORTS
    for i in range(4):
        for j in range(i + 1, 4):
            assert not (set(QUARTERS[i]) & set(QUARTERS[j]))
        assert set(QUARTERS[i]) <= set(HALVES[i // 2])
    assert sum(QUARTERS, []) == SUPPORTS
    # boundary supports vs lex list
    assert HALVES[0][-1] == SUPPORTS[4003]
    assert HALVES[1][0] == SUPPORTS[4004]
    for q in range(4):
        assert QUARTERS[q][0] == SUPPORTS[2002 * q]
        assert QUARTERS[q][-1] == SUPPORTS[2002 * (q + 1) - 1]
    assert sorted(PARTITION.values()) == \
        [54070016] * 16 + [62270208] * 20, PARTITION
    assert sum(PARTITION.values()) == BOX
    assert 20 * 62270208 + 16 * 54070016 == 2110524416
    # exact lane counts, all four class x granularity combos
    assert lane_count(CELLS[15], HALVES[0]) == 27035008
    assert lane_count(CELLS[23], HALVES[0]) == 31135104
    assert lane_count(CELLS[15], QUARTERS[0]) == 13517504
    assert lane_count(CELLS[23], QUARTERS[0]) == 15567552
    A7 = c33.assignments(W)
    for c, cnt in PARTITION.items():
        emp = int(((A7[:, 0] == c[0]) &
                   (A7[:, -1] == c[1])).sum()) * len(SUPPORTS)
        assert emp == cnt, (c, emp, cnt)
    return A7


def subcell_survivors(cell, supports):
    """Yield (tested, dense int8 survivors) per support in
    the selected piece only, assignments restricted
    (c0,c_top)=cell (crack97 body, supports parameter).
    assignments(W) already enforces some |c_i|=3."""
    a, b = cell
    A7 = c33.assignments(W)
    A7 = A7[(A7[:, 0] == a) & (A7[:, -1] == b)]
    assert len(A7) == per_support(cell), (len(A7), cell)
    assert (A7[:, 0] == a).all() and (A7[:, -1] == b).all()
    assert (np.abs(A7) == 3).any(axis=1).all()
    A32 = A7.astype(np.int32)
    mats = [(p,) + c33.screen_mats(19, M, p)
            for p in c33.ROOT_PRIMES]
    for pos in supports:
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
    rng = np.random.default_rng(20261222)
    cell_idx, piece, supports = parse_argv(sys.argv)
    cell = CELLS[cell_idx]
    executed = lane_count(cell, supports)
    deferred = BOX - executed
    A7 = check_partition()
    print(f'price box_17_7_abs3={BOX} '
          f'partition_cells=36 '
          f'20x62270208+16x54070016 '
          f'executing cell{cell_idx}={cell} piece={piece} '
          f'supports={len(supports)} per_support={per_support(cell)} '
          f'count={executed} deferred_count={deferred}',
          flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]
    assert cfg['span'] == 5 and cfg['ker'] == 6, cfg
    assert cfg['iso'] == 1, cfg

    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    sub = A7[(A7[:, 0] == cell[0]) & (A7[:, -1] == cell[1])]
    assert len(sub) == per_support(cell), (len(sub), cell)
    for _ in range(20):
        pos = supports[rng.integers(len(supports))]
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = sub[rng.integers(len(sub))]
        expect = 1 if c33.brute_pass(19, row, c33.ROOT_PRIMES) else 0
        assert len(c33.root_screen_rows(19, M, row[None, :])) == expect
    print(f'self_test partition_exact=1 known_hits_survive=1 '
          f'sparse_eq_brute=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for i, (tested, rows) in enumerate(
            subcell_survivors(cell, supports)):
        seen += tested
        if len(rows):
            surv.append(rows)
        if (i + 1) % 500 == 0 or i + 1 == len(supports):
            el = time.time() - t0
            print(f'  progress supports={i + 1}/{len(supports)} '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} elapsed={el:.1f}s '
                  f'rate={seen / max(el, 1e-9):.0f}/s', flush=True)
    assert seen == executed, (seen, executed)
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
    print(f'RESULT crack102 c19_deg17_w7_abs3 '
          f'cell={cell_idx} piece={piece} '
          f'c0={cell[0]} c_top={cell[1]} '
          f'tested={seen} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'deferred={deferred} '
          f'kill={1 if not raising else 0} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'isoUsed=1 kerDimUpper=7 '
          f'delta_paid=0 closes=0 grh=1',
          flush=True)
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
