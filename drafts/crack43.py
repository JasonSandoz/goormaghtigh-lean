#!/usr/bin/env python3
"""Moonshot crack43: C19 coeff-2 Mumford u deg15..18 weight7,
genuinely-new part only (deg17..18), sign(c0)-partitioned.

Filename check 2026-12-21: crack43.py did not exist (existing
crackNN up to crack40, gaps 35/37-39); this lane uses crack43.

Context: H2 open. C19 span 5/6 is the remaining gap-1 slice,
missing functional c5+c6=1 (indices 4,5, isoUsed=1,
kerDimUpper=7, GRH labels whole) in the computed
GRH-conditional-ambient 2-Selmer kernel; base D0+orbit+D14+
crack20 hit (coords [1,1,1,1,1,1]), span={c5+c6=0} exactly.
Briefed box: monic u deg15..18, weight exactly 7, lower coeffs
{-2,-1,0,1,2}, c0!=0, at least one |c_i|=2. Territory already
dead, NOT rerun: crack25 w7 deg13..14 (+w<=6 deg13..18),
crack27 w7 deg15..16 (130,178,048 tested, 0 hits) -- so the
deg15..16 half of the briefed box is already killed; crack30
deg5..12 w5..8 |2|-present (C19 no hit), crack32 deg9..12 w9,
crack40 deg13..16 w5..6 (flagged overlap of crack25, re-killed).
Genuinely new territory in the briefed box is exactly w7
deg17..18. No c0-sign symmetry exists (y->-y fixes c0;
reciprocal does not preserve f19), so sign(c0) partitions are
genuinely distinct halves.

Pricing / shrink (stated before running): count(m)=
C(m-1,6)*(4^7-2^7)=C(m-1,6)*16256: deg15=48,816,768,
deg16=81,361,280 (both dead, crack27), deg17=130,178,048,
deg18=201,184,256; briefed total 461,540,352, new part
deg17..18 = 331,362,304. At observed screen rates (crack27
0.37M/s contended; crack32 1.13M/s; crack40 ~0.52M/s; this
lane benchmark deg17 w7 0.40-0.59M/s under load ~2) the new
part prices 293-895s, not reliably inside timeout<=300.
Executed shrink, pre-registered partition cells in order,
each after the first started only if
elapsed + 1.15*count/measured_rate <= 270s, else deferred
and named in RESULT (never silently dropped; rerun deferred
cells by index, e.g. `crack43.py 3 4`):
  cell0 deg17 w7 c0>0            65,089,024 (core, exact half:
        assignments with c0>0 number 4096+4032=8128=16256/2)
  cell1 deg17 w7 c0<0            65,089,024 (completes deg17)
  cell2 deg18 w7 c0>0, 17 in supp 35,503,104
  cell3 deg18 w7 c0<0, 17 in supp 35,503,104
  cell4 deg18 w7 c0>0, 17 not in  65,089,024
  cell5 deg18 w7 c0<0, 17 not in  65,089,024
Partition counts asserted in-run to sum to 331,362,304.
Kill applies ONLY to executed cells; absence proves nothing
about deferred cells, w>=8, |c|>=3, or dense boxes.

Method (crack30/32 machinery): (1) simple-bad-root screen,
primes 5..101, sparse support-only evaluation: separable
u | v^2-f19 over Q implies u mod p has no simple root r with
f19(r) a nonzero non-residue (multiple bad roots allowed;
plain root avoidance invalid, v may have denominators).
(2) Norm-QR screen primes 101..149 (crack19 batch det).
(3) Exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u|v^2-f19
asserted per hit. (4) Scoring vs base D0+orbit+D14+crack20;
base span 5/6 and c5+c6=0 on all base coords asserted,
raising iff c5+c6=1; every hit printed u+v+coords
(non-raising too). Perfect-square exact-norm passers
classified with gap asserted 0.

Self-tests: sign(c0) halves disjoint, union = all 16256
assignments; partition counts vs closed form and sum;
sparse screen vs brute simple-root condition on random
in-box deg17/18 rows; known C19 hits survive root+norm
screens (D14, crack20, crack25 u); batch determinant vs
exact norm random in-box rows; mutation f19+2y at Phi_11
norm 13573979 nonsquare; per-cell generated count asserted.

A raising hit still owes iso discharge (isoUsed=1) before
any cond2 row, independence in J(Q)(x)Q, saturation,
Coleman true-annihilator, delta_class. Ceilings either way:
delta_paid=0 closes=0, GRH labels whole. Light only: numpy
+ exact arithmetic; PARI only inside reconstruct_v_exact
on exact-norm passers. No git/Lean/GHA/heavy CAS.
timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 201.0s, timeout 300): NO HIT.
Executed cell0 only: deg17 w7 c0>0, 65,089,024 tested,
root survivors 7,704, norm survivors 9, exact-norm pass 0,
hits 0, raising 0, rate 337,234/s (contended). Time guard
deferred cells 1-5 (projected 320-419s > 270s budget, named
in RESULT, rerunnable by index: `crack43.py 1`, then 2/3,
then 4/5). C19 span stays 5/6, c5+c6=1 still missing; kill
criterion met for executed cell0 only: deg17 w7 coeff-2
with c0>0 does not produce the missing generator. Still
unsearched in briefed box: deg17 c0<0 (65,089,024) and all
deg18 w7 (201,184,256), total deferred 266,273,280.
delta_paid=0 closes=0, GRH labels whole, isoUsed=1.

RESULT crack43 C19_deg15_18_w7_abs2_present=1
dead_deg15_16_crack27=130178048 new_deg17_18=331362304
executed_cells=[0] deferred_cells=[1, 2, 3, 4, 5]
tested=65089024 root_survivors=7704 norm_survivors=9
exact_norm_pass=0 hits=0 raising_hits=0 ramified_square=0
ramified_other=0 t19_span=5/6->5/6
kill_executed_cells_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: briefed deg15..18 w7 overlaps crack27 at
deg15..16 (already dead) -- briefs should state crack25/27
w7 territory so lanes price only the new deg17..18
remainder; sign(c0) exact-half partition + top-in-support
quarters make the 331M remainder guardable in <=300s cells
with deferred cells named and rerunnable by index, but
contended rate 0.34M/s meant only the 65M core cell ran --
next lanes should dispatch one cell per lane in parallel
(`crack43.py 1`, `2`, `3`, ...) rather than serial guarded
cells in one lane. u+v+coords recorded for every hit (none);
any hit still iso-gated (C19 isoUsed=1, kerDimUpper=7) plus
saturation/Coleman/delta_class.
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
from mumford_gap import (Slice, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

W = 7
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
TIME_BUDGET = 270.0
# cells: (deg, c0_sign, top_in_support or None)
CELLS = [(17, +1, None), (17, -1, None),
         (18, +1, True), (18, -1, True),
         (18, +1, False), (18, -1, False)]
D14 = (crack19.D14_U, None, [1, 1, 0, 1, 0, 0])
CRACK20 = ([-1, 0, 0, 0, 0, 0, -1, 1],
           [-29, -24, -18, -14, -10, -8, -34], [1, 1, 1, 1, 1, 1])
C25 = ([-1, -1, -1, -1, -1, -1, -2, 0, 0, 0, 0, 0, 0, 1],
       [-3, -4, -4, -4, -4, -6, -8, -6, -6, -4, -4, -4, -2],
       [1, 1, 1, 1, 0, 0])
KER, SPAN, ISO, UPPER = 6, 5, 1, 7


def box_count(m, w=W):
    return comb(m - 1, w - 1) * (4 ** w - 2 ** w)


def cell_count(cell):
    m, _sign, top = cell
    if top is None:
        npos = comb(m - 1, W - 1)
    elif top:
        npos = comb(m - 2, W - 2)
    else:
        npos = comb(m - 2, W - 1)
    return npos * ((4 ** W - 2 ** W) // 2)


def f_coeffs(t):
    return [1] + [4] * (2 * t - 1)


def bad_residues(t, p):
    out = []
    for r in range(p):
        fv = (4 * sum(pow(r, i, p) for i in range(2 * t)) - 3) % p
        if fv != 0 and pow(fv, (p - 1) // 2, p) != 1:
            out.append(r)
    return out


_SCREEN = {}


def screen_mats(t, m, p):
    if (t, m, p) not in _SCREEN:
        bad = bad_residues(t, p)
        powm = np.array([[pow(r, i, p) for r in bad]
                         for i in range(m + 1)], dtype=np.int32)
        dpowm = np.array([[(i * pow(r, i - 1, p)) % p if i else 0
                           for r in bad] for i in range(m + 1)],
                         dtype=np.int32)
        _SCREEN[(t, m, p)] = (powm, dpowm)
    return _SCREEN[(t, m, p)]


def assignments(w=W):
    idx = np.arange(4 ** w, dtype=np.int64)
    out = np.empty((len(idx), w), dtype=np.int8)
    vals = np.array([-2, -1, 1, 2], dtype=np.int8)
    for i in range(w):
        out[:, i] = vals[idx % 4]
        idx //= 4
    out = out[(np.abs(out) == 2).any(axis=1)]
    assert len(out) == 4 ** w - 2 ** w == 16256
    return out


def sparse_survivors(m, sign, top):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A8 = assignments()
    A8 = A8[A8[:, 0] * sign > 0]
    assert len(A8) == 8128
    A32 = A8.astype(np.int32)
    mats = [(p,) + screen_mats(19, m, p) for p in ROOT_PRIMES]
    for pos in itertools.combinations(range(1, m), W - 1):
        if top is True and (m - 1) not in pos:
            continue
        if top is False and (m - 1) in pos:
            continue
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


def root_screen_rows(m, coeffs):
    part = coeffs
    for p in ROOT_PRIMES:
        if len(part) == 0:
            break
        powm, dpowm = screen_mats(19, m, p)
        val = (part.astype(np.int32) @ powm[:m] + powm[m]) % p
        has = (val == 0).any(axis=1)
        if not has.any():
            continue
        der = (part[has].astype(np.int32) @ dpowm[:m] + dpowm[m]) % p
        mult = ((val[has] == 0) & (der == 0)).any(axis=1)
        keep = np.ones(len(part), dtype=bool)
        keep[np.nonzero(has)[0][~mult]] = False
        part = part[keep]
    return part


def brute_pass(row, primes):
    m = len(row)
    u = list(map(int, row)) + [1]
    for p in primes:
        has_bad = has_mult = False
        for r in bad_residues(19, p):
            if sum(c * pow(r, i, p) for i, c in enumerate(u)) % p == 0:
                has_bad = True
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(u) if i) % p == 0:
                    has_mult = True
        if has_bad and not has_mult:
            return False
    return True


def norm_screen(coeffs):
    for p in NORM_PRIMES:
        if len(coeffs) == 0:
            break
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 16384):
            part = coeffs[s:s + 16384].astype(np.int64)
            keep[s:s + 16384] = crack19.qr_mask(
                crack19.batch_norm_mod_p(19, part, p), p)
        coeffs = coeffs[keep]
    return coeffs


def poly_mod_monic(a, u):
    a = [Fraction(c) for c in a]
    m = len(u) - 1
    while len(a) > m and any(a):
        if a[-1] == 0:
            a.pop()
            continue
        coef, shift = a[-1], len(a) - 1 - m
        for i in range(m + 1):
            a[shift + i] -= coef * u[i]
        a.pop()
    return a


def verify_hit(u, v):
    f = f_coeffs(19)
    sq = [Fraction(0)] * (2 * len(v) - 1)
    for i, a in enumerate(v):
        for j, b in enumerate(v):
            sq[i + j] += Fraction(a) * Fraction(b)
    diff = sq + [Fraction(0)] * max(0, len(f) - len(sq))
    for i, c in enumerate(f):
        diff[i] -= c
    return all(x == 0 for x in poly_mod_monic(diff, u))


def gap(k):
    return (k[4] + k[5]) % 2


def build_base():
    sl = Slice(19)
    assert sl.ker_dim == KER, sl.ker_dim
    assert sl.export.get('isoUsed') == ISO, sl.export
    assert sl.export.get('kerDimUpper') == UPPER, sl.export
    extras_local, extras_kernel = [], []
    for u, v, coords in [D14, CRACK20]:
        if v is not None:
            assert verify_hit(u, v), u
        local, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u]))
        assert kernel == coords, (u, kernel)
        extras_local.append(local)
        extras_kernel.append(kernel)
    base_local = [sl.d0_local] + sl.orbit_local + extras_local
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + extras_kernel
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == SPAN, span
    assert all(gap(c) == 0 for c in base_kernel), base_kernel
    print(f'C19 kerDim={KER} base_span={span}/{KER} gap=c5plusc6 '
          f'isoUsed={ISO} kerDimUpper={UPPER} '
          f'base_coords={base_kernel}', flush=True)
    return sl, base_local, base_kernel


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    cell_idx = [int(a) for a in sys.argv[1:]] or list(range(len(CELLS)))
    assert all(0 <= i < len(CELLS) for i in cell_idx), cell_idx
    counts = [cell_count(c) for c in CELLS]
    assert counts == [65089024, 65089024, 35503104, 35503104,
                      65089024, 65089024], counts
    assert sum(counts) == box_count(17) + box_count(18) == 331362304
    assert box_count(15) + box_count(16) == 130178048  # crack27 dead
    A = assignments()
    assert (A[:, 0] > 0).sum() == (A[:, 0] < 0).sum() == 8128
    print(f'price briefed_deg15_18_w7=461540352 '
          f'dead_deg15_16_crack27=130178048 '
          f'new_deg17_18=331362304 cells={list(zip(CELLS, counts))} '
          f'run_order={cell_idx}', flush=True)
    sl, base_local, base_kernel = build_base()

    # self-tests
    for u, v, _coords in [D14, CRACK20, C25]:
        if v is not None:
            assert verify_hit(u, v), u
        row = np.array([u[:-1]], dtype=np.int8)
        assert len(root_screen_rows(len(u) - 1, row)) == 1, u
        assert len(norm_screen(row)) == 1, u
    for m in (17, 18):
        for _ in range(30):
            pos = sorted(rng.choice(np.arange(1, m), size=W - 1,
                                    replace=False))
            row = np.zeros(m, dtype=np.int8)
            row[[0] + list(pos)] = A[rng.integers(len(A))]
            expect = 1 if brute_pass(row, ROOT_PRIMES) else 0
            assert len(root_screen_rows(m, row[None, :])) == expect
        rows = np.zeros((25, m), dtype=np.int8)
        for i in range(25):
            pos = sorted(rng.choice(np.arange(1, m), size=W - 1,
                                    replace=False))
            rows[i, [0] + list(pos)] = A[rng.integers(len(A))]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(19, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(
                    remainder_mod_monic(19, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(19, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 13573979
    assert is_square_int(13573979) is None
    print('self_test partition_counts=1 sign_halves=1 '
          'known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm13573979=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    screen_seconds = 0.0
    for ci in cell_idx:
        m, sign, top = CELLS[ci]
        expect = counts[ci]
        if executed:
            rate = tot['tested'] / max(screen_seconds, 1e-9)
            proj = (time.time() - t0) + 1.15 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append(ci)
                print(f'  cell{ci} deg{m} sign{sign:+d} top={top} '
                      f'DEFERRED projected={proj:.0f}s>{TIME_BUDGET:.0f}s '
                      f'rate={rate:.0f}/s', flush=True)
                continue
        cell_t0 = time.time()
        seen, surv = 0, []
        for tested, rows in sparse_survivors(m, sign, top):
            seen += tested
            if len(rows):
                surv.append(rows)
        screen_seconds += time.time() - cell_t0
        assert seen == expect, (ci, seen, expect)
        coeffs = (np.concatenate(surv) if surv
                  else np.empty((0, m), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = norm_screen(coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        cell_hits = 0
        for row in coeffs:
            u = list(map(int, row)) + [1]
            assert sum(1 for c in u[:-1] if c) == W
            assert any(abs(c) == 2 for c in u[:-1])
            assert u[0] * sign > 0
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
                    assert kernel is None or gap(kernel) == 0, (u, kernel)
                    ramified_square += 1
                else:
                    ramified.append(u)
                continue
            for v in crack19.reconstruct_v_exact(19, u, wpoly):
                assert verify_hit(u, v), (u, v)
                local, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                new_span = oc.f2_rank(base_local + [local])
                g = None if kernel is None else gap(kernel)
                if kernel is not None:
                    assert (g == 1) == (new_span == KER), \
                        (u, kernel, new_span)
                hit = (u, v, kernel, g, new_span)
                hits.append(hit)
                cell_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit cell{ci} deg{m} u={u} v={v} '
                      f'kernel_coords={kernel} c5plusc6={g} '
                      f'new_span={new_span}/{KER}', flush=True)
        executed.append(ci)
        rate = seen / max(time.time() - cell_t0, 1e-9)
        print(f'  cell{ci} deg{m} w7 sign{sign:+d} top={top} '
              f'tested={seen} root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={cell_hits} '
              f'rate={rate:.0f}/s elapsed={time.time() - t0:.1f}s',
              flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack43 C19_deg15_18_w7_abs2_present=1 '
          f'dead_deg15_16_crack27=130178048 new_deg17_18=331362304 '
          f'executed_cells={executed} deferred_cells={deferred} '
          f'tested={tot["tested"]} root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span={SPAN}/{KER}->{combined}/{KER} '
          f'kill_executed_cells_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: briefed deg15..18 w7 overlaps crack27 '
          'at deg15..16 (already dead) -- briefs should state '
          'crack25/27 w7 territory so lanes price only the new '
          'deg17..18 remainder; sign(c0) exact-half partition + '
          'top-in-support quarters make the 331M remainder '
          'guardable in <=300s cells with deferred cells named '
          'and rerunnable by index; perfect-square exact-norm '
          'passers classified with gap asserted 0; u+v+coords '
          'recorded for every hit; any hit still iso-gated '
          '(C19 isoUsed=1, kerDimUpper=7) plus saturation/'
          'Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
