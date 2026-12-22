#!/usr/bin/env python3
"""Moonshot crack68: C19 crack35 deferred cell (12,8), ONE subcell.

Context (2026-12-21): H2 open. C19 span 5/6, missing
functional c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7,
GRH labels whole). crack35 executed deg7..11 w7 and
deg8..10 w8 (monic u, coeffs -3..3, c0!=0, some |c_i|=3)
NO HIT, deferring (12,7) 121,761,024, (11,8) 193,689,600,
(12,8) 532,646,400. (11,8) was then completed by c0
subcells crack50/54/58/59/63/66, all NO HIT. Note crack38
records (11,8)+(12,8) whole via a compiled-C strong screen
in 480.6s; this lane, as briefed, independently re-executes
ONE exact subcell of (12,8) under the 300s cap with the
numpy crack33/35 machinery (independent screen/counts).

Exact partition of cell (m,w)=(12,8): supports are the
C(11,7)=330 choices of 7 nonzero positions from 1..11 (plus
position 0 always), lexicographic; per support assignments
6^8-4^8=1,614,080; cell=330*1,614,080=532,646,400.
Partition by c0 (6 values, c0!=0) x support-half
(half0=lex indices 0..164, first (1,2,3,4,5,6,7), last
(1,3,5,6,7,9,10); half1=165..329, first (1,3,5,6,7,9,11),
last (5,6,7,8,9,10,11); 165 supports each): 12 subcells,
disjoint+exhaustive:
  c0=+-3, each half: 165*6^7        = 46,189,440 (4 subcells)
  c0=+-1,+-2, each half: 165*(6^7-4^7)=43,486,080 (8 subcells)
  sum=4*46,189,440+8*43,486,080=532,646,400.
(c0=+-3 supplies |3|, so other 7 coeffs free in -3..3\\{0};
c0=+-1,+-2 needs |3| among other 7, hence 6^7-4^7.)
EXECUTED: c0=+3, half0, 46,189,440 -- sized to crack66's
realised 31,626,240 in 106.8s (~0.30M/s contended =>
~156s projected); a whole c0 class (92,378,880) would risk
the 300s cap. Deferred in (12,8): the other 11 subcells,
486,456,960; plus (12,7), |c|>=4, deg13..g, dense boxes.

Method (crack33/35/66): assignments filtered c0=+3
(279,936 rows) through simple-bad-root screen (primes
5..101, support-only), norm-QR screen (101..149), exact
Norm+square, separability, crack19.reconstruct_v_exact,
own exact division u|v^2-f_19 asserted per hit, scoring
vs C19 base D0+orbit+D14+crack20 (raising iff c5+c6=1);
every hit printed u+v+coords (non-raising too).

Self-tests: partition counts/disjoint/exhaustive vs closed
forms and assignment matrix; boundary supports asserted;
filtered count 6^7 with c0=+3 and |3| present; sparse vs
brute random in-subcell rows; known C19 hits survive
root+norm; total tested asserted 46,189,440.

Kill criterion (pre-registered): no raising hit kills
exactly the c0=+3/half0 subcell of (12,8) as producer of
the missing C19 generator; nothing about the other 11
subcells or other territory. Raising hit owes iso
(isoUsed=1), independence, saturation, Coleman,
delta_class. delta_paid=0 closes=0, GRH whole. Light;
no git/Lean/GHA/heavy CAS. timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 44.5s): NO HIT AT ALL in
c0=+3/half0 subcell -- span stays 5/6, c5+c6=1 missing;
kill met for this subcell only. tested=46,189,440
root_survivors=4,042 norm_survivors=9 exact_norm_pass=0
hits=0 raising=0 ramified=0 (no u/v/coords). Deferred in
(12,8): other 11 subcells, 486,456,960; plus (12,7),
|c|>=4, deg13..g, dense. delta_paid=0 closes=0 GRH whole.

RESULT crack68 c19_cell_12_8_subcell_c0_eq_plus3_half0=1
cell=532646400 partition=c0_x_support_half_12_subcells
executed_count=46189440 deferred_count=486456960
deferred_subcells=11 tested=46189440 root_survivors=4042
norm_survivors=9 exact_norm_pass=0 hits=0 raising_hits=0
ramified_square=0 ramified_other=0 t19_span=5/6->5/6
kill_subcell_c0_plus3_half0_as_producer=1 delta_paid=0
closes=0 grh=1
EXIT:0

Friction footer: see runtime footer; realised rate
~1.05M/s uncontended (44.5s) vs crack66 contended
~0.30M/s used for sizing -- subcell was conservatively
sized, whole c0 class might fit uncontended but not
under swarm load; crack38 redundancy noted above.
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
import crack33 as c33                       # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

M, W, C0 = 12, 8, 3
CELL = c33.box_count(M, W)
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))
HALVES = [SUPPORTS[:165], SUPPORTS[165:]]
EXEC_SUPPORTS = HALVES[0]
# subcell count for (c0, half): 165 supports each
SUBCELL = {(c, h): 165 * (6 ** 7 if abs(c) == 3
                          else 6 ** 7 - 4 ** 7)
           for c in (-3, -2, -1, 1, 2, 3) for h in (0, 1)}
EXECUTED = SUBCELL[(C0, 0)]
DEFERRED = CELL - EXECUTED


def subcell_survivors():
    """Yield (tested, dense int8 survivors) per executed
    support, assignments restricted c0=+3 (crack33 sparse
    logic). assignments(W) enforces some |c_i|=3; c0=+3
    supplies it, so filter gives exactly 6^7 rows."""
    A8 = c33.assignments(W)
    A8 = A8[A8[:, 0] == C0]
    assert len(A8) == 6 ** 7 == 279936
    assert (A8[:, 0] == C0).all()
    assert (np.abs(A8) == 3).any(axis=1).all()
    A32 = A8.astype(np.int32)
    mats = [(p,) + c33.screen_mats(19, M, p)
            for p in c33.ROOT_PRIMES]
    for pos in EXEC_SUPPORTS:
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
    assert CELL == 532646400 == comb(11, 7) * (6 ** 8 - 4 ** 8)
    assert len(SUPPORTS) == 330
    assert [len(h) for h in HALVES] == [165, 165]
    assert not set(HALVES[0]) & set(HALVES[1])
    assert HALVES[0] + HALVES[1] == SUPPORTS
    assert HALVES[0][0] == (1, 2, 3, 4, 5, 6, 7)
    assert HALVES[0][-1] == (1, 3, 5, 6, 7, 9, 10)
    assert HALVES[1][0] == (1, 3, 5, 6, 7, 9, 11)
    assert HALVES[1][-1] == (5, 6, 7, 8, 9, 10, 11)
    assert EXECUTED == 46189440 == 165 * 6 ** 7
    assert sum(SUBCELL.values()) == CELL
    assert sorted(set(SUBCELL.values())) == [43486080, 46189440]
    assert DEFERRED == 486456960
    A8 = c33.assignments(W)
    for (c, h), cnt in SUBCELL.items():
        assert int((A8[:, 0] == c).sum()) * 165 == cnt, (c, h)
    print(f'price cell_12_8={CELL} supports=330 '
          f'per_support_assignments={6 ** 8 - 4 ** 8} '
          f'partition=c0_x_support_half_12_subcells '
          f'c0_pm3_half_each={165 * 6 ** 7} '
          f'c0_pm1_pm2_half_each={165 * (6 ** 7 - 4 ** 7)} '
          f'executing c0=+3_half0_supports_0..164 '
          f'count={EXECUTED} deferred_11_subcells={DEFERRED}',
          flush=True)

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]

    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    sub = A8[A8[:, 0] == C0]
    assert len(sub) == 279936
    for _ in range(20):
        pos = EXEC_SUPPORTS[rng.integers(len(EXEC_SUPPORTS))]
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = sub[rng.integers(len(sub))]
        expect = 1 if c33.brute_pass(19, row, c33.ROOT_PRIMES) else 0
        assert len(c33.root_screen_rows(19, M, row[None, :])) == expect
    print(f'self_test partition_exact=1 known_hits_survive=1 '
          f'sparse_eq_brute=1 elapsed={time.time() - t0:.1f}s',
          flush=True)

    seen, surv = 0, []
    for i, (tested, rows) in enumerate(subcell_survivors()):
        seen += tested
        if len(rows):
            surv.append(rows)
        if (i + 1) % 15 == 0 or i + 1 == len(EXEC_SUPPORTS):
            el = time.time() - t0
            print(f'  progress supports={i + 1}/{len(EXEC_SUPPORTS)} '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} elapsed={el:.1f}s '
                  f'rate={seen / max(el, 1e-9):.0f}/s', flush=True)
    assert seen == EXECUTED == 46189440, seen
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
        assert tuple(i for i in range(1, M) if u[i]) in set(EXEC_SUPPORTS)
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
    for u, v, kernel, g, new_span in hits:
        print(f'HIT u={u} v={v} kernel_coords={kernel} '
              f'{cfg["gap_name"]}={g} new_span={new_span}/{cfg["ker"]}')
    print(f'RESULT crack68 c19_cell_12_8_subcell_c0_eq_plus3_half0=1 '
          f'cell={CELL} partition=c0_x_support_half_12_subcells '
          f'executed_count={seen} deferred_count={DEFERRED} '
          f'deferred_subcells=11 '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_subcell_c0_plus3_half0_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: whole c0 class at (12,8) is '
          '92,378,880 -- too big for 300s at crack66 contended '
          '~0.30M/s; c0 x support-half gives 12 exact subcells '
          '(46,189,440 / 43,486,080), one executed, 11 named '
          'deferred (486,456,960), never silently dropped; '
          'c0=+3 filter is 6^7=279,936 rows (not 6^7-4^7) '
          'since c0 supplies |3| -- asserted vs matrix; '
          'crack38 already records this cell whole via C '
          'screen (480.6s), so this is an independent-screen '
          'subcell re-execution, not new territory; raising '
          'hit still iso-gated (isoUsed=1)+saturation/'
          'Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
