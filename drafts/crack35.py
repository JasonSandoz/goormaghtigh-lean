#!/usr/bin/env python3
"""Moonshot crack35: coeff-3 Mumford u deg7..12 weight7..8 at C19.

Context (2026-12-21): H2 open.  C19 span 5/6 is the remaining
gap-1 slice, missing functional c5+c6=1 (indices 4,5,
isoUsed=1, kerDimUpper=7, GRH labels whole) in the computed
GRH-conditional-ambient 2-Selmer kernel.  Dead at C19:
ternary u deg5..g exhaustive, sparse w<=4 |c|<=3 deg5..g
(crack20), monic u deg5..12 w5..8 coeffs -2..2 with some
|c|=2 (crack30; crack32 likewise no |3|), monic u deg5..12
w5..6 coeffs -3..3 with some |c|=3 (crack33, no hit at all).
Unsearched disjoint box staffed here: C19 only, monic u,
deg m=7..12, weight w=7..8 (w<=m), lower coeffs in
{-3,-2,-1,0,1,2,3}, c_0!=0, at least one |c_i|=3.  Disjoint
from crack33 by w>=7, from crack30/crack32 by |3| present,
from crack20 by w>=5.

Pricing / shrink: count per (m,w) cell is
C(m-1,w-1)*(6^w-4^w): w7 total 208,733,184, w8 total
798,969,600, full box 1,007,702,784.  Benchmarked rate on
this box (single position sets, crack33 machinery):
0.78-0.80M/s uncontended, slower under swarm contention,
so the full box projects ~1250s+ -- far over the 300s cap.
Shrink: execute (m,w) cells in ascending count order --
(7,7) 263,552; (8,8) 1,614,080; (8,7) 1,844,864;
(9,7) 7,379,456; (9,8) 12,912,640; (10,7) 22,138,368;
(11,7) 55,345,920; (10,8) 58,106,880 (cumulative
159,605,760, i.e. deg7..11 at w7 and deg8..10 at w8) --
then (12,7) 121,761,024, (11,8) 193,689,600,
(12,8) 532,646,400.  Every cell after the first is
time-guarded: deferred (and named in RESULT, never
silently dropped) if projected elapsed >260s at the
measured rate with 1.25x margin.  argv `19 m w` reruns one
cell alone (the route to the deferred cells).

Method (crack33 machinery imported): (1) simple-bad-root
screen, primes 5..101, sparse support-only evaluation.
(2) Norm-QR screen primes 101..149.  (3) Exact Norm +
square test, separability, crack19.reconstruct_v_exact,
own exact division u | v^2-f_19 asserted for every hit.
(4) Scoring vs C19 base D0+orbit+D14+crack20 hit (coords
[1,1,1,1,1,1], raising iff c5+c6=1); base span/functional
asserted, every hit printed u+v+coords (non-raising too).

Self-tests: sparse screen vs brute simple-root condition
on random in-box rows (m,w)=(9,7),(11,8); known C19 hits
survive root+norm screens (D14, crack20, crack25 u); batch
determinant vs exact norm random in-box rows; mutation
f_17+2y at Phi_11 norm 683 nonsquare; per-cell generated
count asserted vs closed form.

Kill criterion (pre-registered): no raising hit in
executed cells kills exactly the executed sub-box as
producer of the missing C19 generator; absence proves
nothing about deferred cells (12,7),(11,8),(12,8), |c|>=4,
deg13..g, or dense boxes.  A raising hit still owes iso
discharge (isoUsed=1) before any cond2 row, independence
in J(Q)(x)Q, saturation, Coleman true-annihilator,
delta_class.  delta_paid=0 closes=0 either way, GRH
labels whole.  Light only: numpy + exact arithmetic;
PARI only inside reconstruct_v_exact on exact-norm
passers.  No git/Lean/GHA/heavy CAS.

Result 2026-12-21 (EXIT:0, 243.5s): NO HIT AT ALL in the
executed sub-box -- C19 span stays 5/6, c5+c6=1 still
missing; kill criterion met for the executed cells as
producer.  Executed (deg7..11 w7, deg8..10 w8):
tested=159,605,760, root_survivors=16,386,
norm_survivors=70, exact_norm_pass=53, hits=0, raising=0,
ramified_square=44, ramified_other=9.  Deferred by the
260s guard, named not dropped: (12,7) 121,761,024,
(11,8) 193,689,600, (12,8) 532,646,400 -- rerun singly
via `crack35.py 19 m w` ((12,7) alone projects ~150-200s
at measured 0.60-0.81M/s; (11,8)/(12,8) need further
shrink or a longer cap).  Base span/functional asserted
(D0+orbit+D14+crack20, all c5+c6=0, isoUsed=1,
kerDimUpper=7); per-cell counts asserted vs closed form;
self-tests passed.  Remaining C19 producer territory:
deferred cells, |c|>=4, deg13..g, dense boxes.
iso/saturation/Coleman/delta_class still owed.
delta_paid=0 closes=0, GRH labels whole.

RESULT crack35 c19_deg7_12_w7_8_abs3_present=1
full_box=1007702784
executed=[(7,7),(8,8),(8,7),(9,7),(9,8),(10,7),(11,7),(10,8)]
deferred=[(12,7),(11,8),(12,8)] tested=159605760
root_survivors=16386 norm_survivors=70 exact_norm_pass=53
hits=0 raising_hits=0 ramified_square=44 ramified_other=9
t19_span=5/6->5/6 kill_executed_subbox_as_producer=1
delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: full box 1,007,702,784 priced at
benchmarked 0.78-0.80M/s (~1250s) and shrunk to
ascending-count cells under a 260s guard -- executed
159.6M in 243.5s at 0.41-0.81M/s per cell (contention),
deferred cells named in RESULT with rerun argv, never
silently dropped; rule: price the full box first and
order cells ascending so a time guard defers only the
largest cells, preserving breadth.  Descending-prime
root-screen order and float32 matmul both benchmarked
slower than crack33's int32 ascending order -- not used.
"""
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
import crack33 as c33                       # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

DEGREES = list(range(7, 13))
WEIGHTS = [7, 8]
# (m, w) ascending by box_count; see pricing in docstring.
CELLS = [(7, 7), (8, 8), (8, 7), (9, 7), (9, 8), (10, 7),
         (11, 7), (10, 8), (12, 7), (11, 8), (12, 8)]
TIME_BUDGET = 260.0
box_count = c33.box_count


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    full = sum(box_count(m, w) for m in DEGREES for w in WEIGHTS)
    w7 = sum(box_count(m, 7) for m in DEGREES)
    w8 = sum(box_count(m, 8) for m in DEGREES)
    assert (full, w7, w8) == (1007702784, 208733184, 798969600), \
        (full, w7, w8)
    assert [box_count(m, w) for m, w in CELLS] == \
        sorted(box_count(m, w) for m, w in CELLS)
    assert sum(box_count(m, w) for m, w in CELLS) == full
    print(f'price full_box={full} w7={w7} w8={w8} '
          f'cells_ascending={[(m, w, box_count(m, w)) for m, w in CELLS]}',
          flush=True)

    if len(sys.argv) == 4:
        t, m, w = (int(a) for a in sys.argv[1:])
        assert t == 19 and m in DEGREES and w in WEIGHTS and w <= m
        cells = [(m, w)]
        guarded = False
    else:
        assert len(sys.argv) == 1, sys.argv
        cells = CELLS
        guarded = True

    sl, base_local, base_kernel = c33.build_base(19)
    cfg = c33.SLICES[19]

    # self-tests
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(19, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(19, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(19, row)) == 1, u
    for m, w in ((9, 7), (11, 8)):
        A8 = c33.assignments(w)
        assert len(A8) == 6 ** w - 4 ** w
        for _ in range(30):
            pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                    replace=False))
            row = np.zeros(m, dtype=np.int8)
            row[[0] + list(pos)] = A8[rng.integers(len(A8))]
            expect = 1 if c33.brute_pass(19, row, c33.ROOT_PRIMES) else 0
            assert len(c33.root_screen_rows(19, m, row[None, :])) == expect
        rows = np.zeros((25, m), dtype=np.int8)
        for i in range(25):
            pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                    replace=False))
            rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(19, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(
                    remainder_mod_monic(19, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    rate = None
    for m, w in cells:
        expect = box_count(m, w)
        if guarded and rate:
            proj = (time.time() - t0) + 1.25 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append((m, w))
                print(f'  DEFER m={m} w={w} count={expect} '
                      f'projected={proj:.0f}s budget={TIME_BUDGET:.0f}s',
                      flush=True)
                continue
        cell_t0 = time.time()
        seen, surv = 0, []
        for tested, rows in c33.sparse_survivors(19, m, w):
            seen += tested
            if len(rows):
                surv.append(rows)
        assert seen == expect, (m, w, seen, expect)
        coeffs = (np.concatenate(surv) if surv
                  else np.empty((0, m), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = c33.norm_screen(19, coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
        for row in coeffs:
            u = list(map(int, row)) + [1]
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
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit m={m} w={w} u={u} v={v} '
                      f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                      f'new_span={new_span}/{cfg["ker"]}', flush=True)
        executed.append((m, w))
        rate = seen / max(time.time() - cell_t0, 1e-9)
        print(f'  cell m={m} w={w} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'rate={rate:.0f}/s elapsed={time.time() - t0:.1f}s',
              flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack35 c19_deg7_12_w7_8_abs3_present=1 '
          f'full_box={full} executed={executed} deferred={deferred} '
          f'tested={tot["tested"]} root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_executed_subbox_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: full box priced at 1,007,702,784 '
          '(~1250s at benchmarked 0.78-0.80M/s) and shrunk to '
          'ascending-count cells under a 260s guard; deferred '
          'cells named in RESULT with rerun argv `19 m w`, '
          'never silently dropped; disjoint from crack33 by '
          'w>=7 and from crack30/crack32 by |3| present; '
          'u+v+coords recorded for non-raising hits; raising '
          'hit still iso-gated (C19 isoUsed=1) plus saturation/'
          'Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
