#!/usr/bin/env python3
"""Moonshot crack47: ONE exact half of crack44 cell (16,6) at C19.

Context (2026-12-21): H2 open. C19 span 5/6, missing functional
c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7, GRH labels
whole). crack44 executed deg13..16 w5 and w6 m13..15 (the
(15,6) rerun: 85,205,120 tested, 258.8s, no hit); only cell
(16,6) remains: monic u deg16, weight6, lower coeffs in
{-3,-2,-1,0,1,2,3}, c_0!=0, at least one |c_i|=3, count
C(15,5)*(6^6-4^6) = 3003*42560 = 127,807,680, projecting
>300s whole at observed rates.

Exact partition by sign of c_0 (negating c_0 alone is a
bijection preserving weight, |3|-presence and c_0!=0):
  half pos: c_0 in {1,2,3},  count 3003*21280 = 63,903,840
  half neg: c_0 in {-3,-2,-1}, count 3003*21280 = 63,903,840
  sum = 63,903,840 + 63,903,840 = 127,807,680 (asserted).
This run executes ONE half only (default pos; `crack47.py neg`
runs the other half in a later slot). The unexecuted half
remains open territory, named in RESULT, never silently
dropped.

Method (crack44 machinery imported, unedited): (1) simple-
bad-root screen primes 5..101, sparse support-only, on the
c_0-sign-filtered assignments; (2) norm-QR screen primes
101..149; (3) exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u|v^2-f_19
asserted per hit; (4) scoring vs C19 base D0+orbit+D14+
crack20 (raising iff c5+c6=1); base span/functional
asserted, every hit printed u+v+coords (non-raising too).

Self-tests: partition counts asserted vs closed form and
sign-flip bijection on assignments; sparse screen vs brute
on random in-half rows; known C19 hits survive root+norm
screens (D14, crack20, crack25 u); batch determinant vs
exact norm; mutation norm 683 nonsquare.

Kill criterion (pre-registered): no raising hit kills
exactly the executed half of (16,6) as producer of the
missing C19 generator; the other half, deg17..18, w>=7,
|c|>=4 and dense boxes remain open. A raising hit still
owes iso discharge (isoUsed=1), independence, saturation,
Coleman, delta_class. delta_paid=0 closes=0 either way,
GRH labels whole. Light only; no git/Lean/GHA/heavy CAS.

Result 2026-12-21 (EXIT:0, 222.0s, `crack47.py pos`):
NO HIT in executed pos half -- C19 span stays 5/6, c5+c6=1
still missing; kill criterion met for pos half only, neg
half (63,903,840) remains open (`crack47.py neg`).
tested=63,903,840, root_survivors=6,844, norm_survivors=14,
exact_norm_pass=2 (both perfect-square ramified, gap
asserted 0, no v/coords hit to record), hits=0, raising=0,
ramified_square=2, ramified_other=0. Base span/functional,
partition counts and sign-flip bijection asserted,
self-tests passed. delta_paid=0 closes=0, GRH labels whole.

RESULT crack47 c19_cell_(16,6)_abs3_present=1
partition=c0_sign executed_half=pos deferred_half=neg
half_count=63903840 counts_sum=63903840+63903840=127807680
tested=63903840 root_survivors=6844 norm_survivors=14
exact_norm_pass=2 hits=0 raising_hits=0 ramified_square=2
ramified_other=0 t19_span=5/6->5/6
kill_executed_half_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: rate 301,846/s contended, half took
222.0s (self-tests 9.9s) -- whole cell would project
~434s, confirming partition was necessary; neg half needs
its own slot. The 2 exact-norm passers were perfect-square
ramified (gap asserted 0) but their u was not printed in
this run; print added for the neg run. crack44 machinery
imported unedited, no other friction.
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

T, M, W = 19, 16, 6
CELL_COUNT = 127807680
HALF_COUNT = 63903840


def half_assignments(sign):
    """Assignments (col0 = c_0) with sign(c_0) = sign (+1/-1)."""
    A = crack44.assignments(W)
    assert len(A) == 6 ** W - 4 ** W == 42560
    pos = A[A[:, 0] > 0]
    neg = A[A[:, 0] < 0]
    assert len(pos) == len(neg) == 21280, (len(pos), len(neg))
    assert len(pos) + len(neg) == len(A)
    # sign-flip of c_0 alone is the partition bijection
    flipped = pos.copy()
    flipped[:, 0] = -flipped[:, 0]
    assert {tuple(r) for r in flipped} == {tuple(r) for r in neg}
    assert crack44.box_count(M, W) == CELL_COUNT
    assert HALF_COUNT + HALF_COUNT == CELL_COUNT
    assert 3003 * 21280 == HALF_COUNT
    return pos if sign > 0 else neg


def sparse_survivors_half(sign):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A8 = half_assignments(sign)
    A32 = A8.astype(np.int32)
    mats = [(p,) + crack44.screen_mats(T, M, p)
            for p in crack44.ROOT_PRIMES]
    for pos in itertools.combinations(range(1, M), W - 1):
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
    sign = 1
    if len(sys.argv) == 2:
        assert sys.argv[1] in ('pos', 'neg'), sys.argv
        sign = 1 if sys.argv[1] == 'pos' else -1
    else:
        assert len(sys.argv) == 1, sys.argv
    half_name = 'pos' if sign > 0 else 'neg'
    other_name = 'neg' if sign > 0 else 'pos'
    print(f'price crack44_cell_(16,6)={CELL_COUNT} '
          f'partition=c0_sign pos={HALF_COUNT} neg={HALF_COUNT} '
          f'sum={HALF_COUNT + HALF_COUNT} executing={half_name} '
          f'deferred_half={other_name}', flush=True)
    cfg = crack44.SLICES[T]
    sl, base_local, base_kernel = crack44.build_base(T)

    # self-tests (lean)
    rng = np.random.default_rng(20261221)
    A8 = half_assignments(sign)
    for u, v, coords in cfg['calib']:
        if v is not None:
            assert crack44.verify_hit(T, u, v), (T, u)
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(crack44.root_screen_rows(T, len(u) - 1, row)) == 1
        assert len(crack44.norm_screen(T, row)) == 1
    for _ in range(15):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
                                replace=False))
        row = np.zeros(M, dtype=np.int8)
        row[[0] + list(pos)] = A8[rng.integers(len(A8))]
        assert (row[0] > 0) == (sign > 0)
        expect = 1 if crack44.brute_pass(
            T, row, crack44.ROOT_PRIMES) else 0
        assert len(crack44.root_screen_rows(T, M, row[None, :])) == expect
    rows = np.zeros((12, M), dtype=np.int8)
    for i in range(12):
        pos = sorted(rng.choice(np.arange(1, M), size=W - 1,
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
    print('self_test partition_counts=1 signflip_bijection=1 '
          'known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    seen, surv = 0, []
    search_t0 = time.time()
    for tested, srows in sparse_survivors_half(sign):
        seen += tested
        if len(srows):
            surv.append(srows)
    assert seen == HALF_COUNT, (seen, HALF_COUNT)
    coeffs = (np.concatenate(surv) if surv
              else np.empty((0, M), dtype=np.int8))
    root_len = len(coeffs)
    coeffs = crack44.norm_screen(T, coeffs)
    print(f'  t={T} m={M} w={W} half={half_name} tested={seen} '
          f'root_survivors={root_len} norm_survivors={len(coeffs)} '
          f'rate={seen / (time.time() - search_t0):.0f}/s '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    norm_pass = 0
    for row in coeffs:
        u = list(map(int, row)) + [1]
        assert (u[0] > 0) == (sign > 0)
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
            print(f'    hit t={T} m={M} w={W} half={half_name} '
                  f'u={u} v={v} kernel_coords={kernel} '
                  f'{cfg["gap_name"]}={g} '
                  f'new_span={new_span}/{cfg["ker"]}', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack47 c19_cell_(16,6)_abs3_present=1 '
          f'partition=c0_sign executed_half={half_name} '
          f'deferred_half={other_name} '
          f'half_count={HALF_COUNT} '
          f'counts_sum={HALF_COUNT}+{HALF_COUNT}={CELL_COUNT} '
          f'tested={seen} root_survivors={root_len} '
          f'norm_survivors={len(coeffs)} '
          f'exact_norm_pass={norm_pass} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_executed_half_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: whole (16,6) cell 127,807,680 '
          'projects >300s, so exact c_0-sign partition '
          '(63,903,840+63,903,840, sign-flip bijection '
          'asserted) and ONE half executed; other half named '
          'in RESULT, rerun `crack47.py neg` (or pos) in a '
          'later slot, never silently dropped; crack44 '
          'machinery imported unedited; raising hit still '
          'iso-gated (C19 isoUsed=1) plus saturation/'
          'Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
