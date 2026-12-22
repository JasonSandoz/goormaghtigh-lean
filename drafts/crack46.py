#!/usr/bin/env python3
"""Moonshot crack46: C19 crack35 cell (12,7), ONE exact support half.

Context (2026-12-21): H2 open.  C19 span 5/6, missing functional
c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7, GRH labels whole).
crack35 executed deg7..11 w7 and deg8..10 w8 (coeffs -3..3, some
|c|=3) with no hit at all, deferring (12,7) 121,761,024,
(11,8), (12,8).  A single-cell rerun of (12,7) (swarm112) timed
out EXIT:124 at 300s with no RESULT and no partial-coverage
information.  This file implements the support-partitioned
sub-cell fix and executes ONE exact half.

Partition (exact, disjoint, exhaustive): cell (m,w)=(12,7) =
monic u deg12, weight7, lower coeffs in {-3,-2,-1,0,1,2,3},
c_0!=0, at least one |c_i|=3.  Supports are the C(11,6)=462
choices of 6 nonzero positions from 1..11 (plus position 0
always), enumerated lexicographically; each support carries
6^7-4^7=263,552 assignments.  Half0 = support indices 0..230
(first (1,2,3,4,5,6), last (1,4,8,9,10,11)); half1 = indices
231..461 (first (1,5,6,7,8,9), last (6,7,8,9,10,11)).  Each
half: 231*263,552=60,880,512; sum=121,761,024=cell count,
asserted in code.  Default argv executes half0; `crack46.py 1`
reruns the complementary half1 alone (still owed after this
run -- a half0 kill does not kill half1).

Method (crack33/crack35 machinery imported): (1) simple-bad-root
screen, primes 5..101, sparse support-only evaluation, with a
progress print every 25 supports (elapsed/rate/tested) so a
timeout still yields partial coverage.  (2) Norm-QR screen
primes 101..149.  (3) Exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u | v^2-f_19
asserted for every hit.  (4) Scoring vs C19 base
D0+orbit+D14+crack20 (raising iff c5+c6=1); base
span/functional asserted, every hit printed u+v+coords
(non-raising too).

Self-tests: partition counts/disjoint/exhaustive and boundary
supports asserted; filtered generator on support index 0 equals
crack33.sparse_survivors restricted to that support (exact row
set); known C19 hits survive root+norm screens (D14, crack20,
crack25 u); mutation f_17+2y at Phi_11 norm 683 nonsquare;
generated count asserted vs closed form 60,880,512.

Kill criterion (pre-registered): no raising hit in the executed
half kills exactly that half of (12,7) as producer of the
missing C19 generator; absence proves nothing about the other
half, (11,8), (12,8), |c|>=4, deg13..g, or dense boxes.  A
raising hit still owes iso discharge (isoUsed=1), independence
in J(Q)(x)Q, saturation, Coleman true-annihilator, delta_class.
delta_paid=0 closes=0 either way, GRH labels whole.  Light
only: numpy + exact arithmetic; PARI only inside
reconstruct_v_exact on exact-norm passers.  No git/Lean/GHA.

Result 2026-12-21 (EXIT:0, 199.1s, half0 executed): NO HIT AT
ALL in half0 -- tested=60,880,512, root_survivors=5,980,
norm_survivors=11, exact_norm_pass=0, hits=0, raising=0,
ramified_square=0, ramified_other=0; C19 span stays 5/6,
c5+c6=1 still missing; kill criterion met for half0 only as
producer.  Half1 (support indices 231..461, 60,880,512) still
owed via `crack46.py 1`; (11,8), (12,8), |c|>=4, deg13..g,
dense boxes also still open.  No u/v/coords to report (hits=0).
Self-tests passed (partition exact, filtered generator equals
crack33 on support 0, known hits survive, mutation norm 683).
iso/saturation/Coleman/delta_class still owed.
delta_paid=0 closes=0, GRH labels whole.

RESULT crack46 c19_cell12_7_half0
partition=lexicographic_supports
half0_support_indices=0..230 first_support=(1, 2, 3, 4, 5, 6)
last_support=(1, 4, 8, 9, 10, 11) half_count=60880512
other_half_count=60880512 sum=121761024 cell_count=121761024
tested=60880512 root_survivors=5980 norm_survivors=11
exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0
ramified_other=0 t19_span=5/6->5/6
kill_executed_half_as_producer=1 other_half_owed=1
delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: crack35 (12,7) whole-cell rerun timed out
EXIT:124 with zero partial-coverage info; lexicographic
support split into two exact 60,880,512 halves plus progress
prints every 25 supports fixed it -- half0 completed in
199.1s under the 300s cap despite ~0.27-0.35M/s contended
rate; rule: never dispatch a >100M cell whole under a 300s
cap during swarm contention, pre-split by support.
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
import crack33 as c33                       # noqa: E402
from mumford_gap import (remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T, M, W = 19, 12, 7
CELL = 121761024
HALF_COUNT = 60880512
PER_SUPPORT = 263552
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))
HALVES = [SUPPORTS[:231], SUPPORTS[231:]]


def sparse_survivors_supports(t, m, w, supports):
    """crack33.sparse_survivors restricted to given supports.

    Yields (tested, dense int8 survivor rows) per support, in
    the order given.  Identical screen arithmetic to crack33.
    """
    A32 = c33.assignments(w).astype(np.int32)
    A8 = c33.assignments(w)
    mats = [(p,) + c33.screen_mats(t, m, p) for p in c33.ROOT_PRIMES]
    for pos in supports:
        idx = [0] + list(pos)
        cur, keep_idx = A32, np.arange(len(A32))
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
            cur, keep_idx = cur[~drop], keep_idx[~drop]
        rows = np.zeros((len(keep_idx), m), dtype=np.int8)
        if len(keep_idx):
            rows[:, idx] = A8[keep_idx]
        yield len(A32), rows


def main():
    t0 = time.time()
    half = int(sys.argv[1]) if len(sys.argv) == 2 else 0
    assert len(sys.argv) <= 2 and half in (0, 1), sys.argv
    supports = HALVES[half]
    other = HALVES[1 - half]

    # Partition assertions: exact halves, disjoint, exhaustive.
    assert len(SUPPORTS) == 462
    assert len(HALVES[0]) == len(HALVES[1]) == 231
    assert not (set(HALVES[0]) & set(HALVES[1]))
    assert HALVES[0] + HALVES[1] == SUPPORTS
    assert SUPPORTS[0] == (1, 2, 3, 4, 5, 6)
    assert SUPPORTS[230] == (1, 4, 8, 9, 10, 11)
    assert SUPPORTS[231] == (1, 5, 6, 7, 8, 9)
    assert SUPPORTS[461] == (6, 7, 8, 9, 10, 11)
    assert c33.box_count(M, W) == CELL == 462 * PER_SUPPORT
    assert 6 ** W - 4 ** W == PER_SUPPORT
    assert len(supports) * PER_SUPPORT == HALF_COUNT
    assert len(other) * PER_SUPPORT == HALF_COUNT
    assert HALF_COUNT + HALF_COUNT == CELL
    print(f'partition cell=(12,7) supports=462 per_support={PER_SUPPORT} '
          f'cell_count={CELL} half0_supports=231 half0_count={HALF_COUNT} '
          f'half1_supports=231 half1_count={HALF_COUNT} '
          f'sum={HALF_COUNT + HALF_COUNT} executing_half={half} '
          f'first_support={supports[0]} last_support={supports[-1]} '
          f'other_half_first={other[0]} other_half_last={other[-1]}',
          flush=True)

    sl, base_local, base_kernel = c33.build_base(T)
    cfg = c33.SLICES[T]

    # Self-tests.
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert c33.verify_hit(T, u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(c33.root_screen_rows(T, len(u) - 1, row)) == 1, u
        assert len(c33.norm_screen(T, row)) == 1, u
    # Filtered generator == crack33 generator on support index 0
    # (first support of the full cell; also of half0).
    tested_f, rows_f = next(
        sparse_survivors_supports(T, M, W, [SUPPORTS[0]]))
    tested_r, rows_r = next(c33.sparse_survivors(T, M, W))
    assert tested_f == tested_r == PER_SUPPORT
    assert rows_f.shape == rows_r.shape
    assert (rows_f == rows_r).all()
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print(f'self_test partition_exact=1 filtered_eq_crack33_support0=1 '
          f'support0_root_survivors={len(rows_f)} '
          f'known_hits_survive=1 mutation_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    # Execute the one half, with intra-cell progress prints.
    seen, surv = 0, []
    scan_t0 = time.time()
    for i, (tested, rows) in enumerate(
            sparse_survivors_supports(T, M, W, supports), start=1):
        seen += tested
        if len(rows):
            surv.append(rows)
        if i % 25 == 0 or i == len(supports):
            el = time.time() - scan_t0
            print(f'  progress half={half} supports_done={i}/231 '
                  f'tested={seen} root_survivors_so_far='
                  f'{sum(len(r) for r in surv)} '
                  f'rate={seen / max(el, 1e-9):.0f}/s '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)
    assert seen == HALF_COUNT, (seen, HALF_COUNT)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    root_len = len(coeffs)
    coeffs = c33.norm_screen(T, coeffs)
    print(f'  root_screen done tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    norm_pass = 0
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
        for v in crack19.reconstruct_v_exact(T, u, wpoly):
            assert c33.verify_hit(T, u, v), (u, v)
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
            print(f'    hit half={half} u={u} v={v} '
                  f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack46 c19_cell12_7_half{half} '
          f'partition=lexicographic_supports '
          f'half{half}_support_indices='
          f'{0 if half == 0 else 231}..{230 if half == 0 else 461} '
          f'first_support={supports[0]} last_support={supports[-1]} '
          f'half_count={HALF_COUNT} other_half_count={HALF_COUNT} '
          f'sum={HALF_COUNT + HALF_COUNT} cell_count={CELL} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} exact_norm_pass={norm_pass} '
          f'hits={len(hits)} raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={cfg["span"]}/{cfg["ker"]}->{combined}/{cfg["ker"]} '
          f'kill_executed_half_as_producer='
          f'{1 if not raising else 0} '
          f'other_half_owed=1 delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: crack35 (12,7) single-cell rerun '
          'timed out EXIT:124 with zero partial-coverage info; '
          'fix applied here is a lexicographic support split '
          'into two exact 60,880,512 halves (231+231 supports, '
          'sum asserted =121,761,024) plus progress prints '
          'every 25 supports, so one half fits the 300s cap '
          'and any timeout still reports coverage; rule: never '
          'dispatch a >100M cell whole under a 300s cap during '
          'swarm contention -- pre-split by support and print '
          'progress. Other half still owed via `crack46.py '
          f'{1 - half}`; raising hit would still be iso-gated '
          '(C19 isoUsed=1) plus saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
