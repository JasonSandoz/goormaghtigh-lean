#!/usr/bin/env python3
"""Moonshot crack28: t17 crack26 remainder, w6 deg14-15, |c|=3 present.

Context (drafts/crack26.py result, 2026-12-21): H2 open.  At t17
known rational divisor classes (D0, orbit D3/D11/D31/D33, crack21
dense-ternary deg-16 hit u=[1,0,-1,0,1,0,-1,0,1,1,-1,-1,1,1,-1,
-1,1], coords [1,1,0,0,1]) span rank 4 of kerDim 5 in the computed
(GRH-conditional-ambient, isoUsed=2, kerDimUpper=7) 2-Selmer kernel,
span = {x : x4 = 0} exactly.  Enlarged-Gamma cond2 not vacuous:
|pi2|=16 < |im sigma|=32, 16 exclusions.  One more independent
generator missing, equivalently any rational divisor class with
kernel coords x4=1; that hit makes span 5/5 (still iso-gated before
any cond2 row may be quoted).  Dead at t17: deg<=4 (mumford_gap),
ternary deg 5..12 (crack19), sparse w<=3 |c|<=3 + w4 ternary
(crack20), dense ternary deg 13..16 (crack21, produced 4th
direction), sparse quaternary w4..6 deg 13..16 with some |c|=2
(crack23), sparse |c|=3-present w4..5 deg 13..16 plus w6 deg 13
(crack26, 59,230,672 tested, NO HIT, kill met).  crack26's stated
remainder: w6 deg 14..16 with some |c|=3, 267,787,520 candidates.

Pricing / shrink (pre-registered, this slot): per-cell counts
C(m-1,5)*(6^6-4^6) = C(m-1,5)*42,560: deg14 54,774,720,
deg15 85,205,120, deg16 127,807,680.  Measured at launch under
swarm contention (200 position sets per deg, crack26 sparse int32
screen): deg14 0.95M/s, deg15 1.00M/s.  Whole remainder
267.8M would price ~274s at that rate -- no margin under the
300s cap (crack23 timeout precedent; a timed-out slot yields no
RESULT/kill), so it is shrunk to complete (m,w) cells only, no
partial cell: deg14+15 w6 = 139,979,840 candidates, ~143s at
the measured rate, ~2.1x margin.  deg16 w6 |c|=3-present
(127,807,680) is the stated unsearched remainder after this
slot, next slot-sized cell.  Exact box searched: t=17 only,
monic u, deg m in {14,15} (m<=g=16), lower coeffs c_0..c_{m-1}
in {-3,-2,-1,0,1,2,3}, c_0 != 0 (c_0=0 is a D0 component, already
counted), weight w=#{i:c_i!=0}=6 exactly, at least one |c_i|=3.
The last condition makes the box disjoint from crack20 (w<=3, or
w=4 ternary), crack21 (ternary), crack23 (|c|<=2) and crack26
(w4..5, or w6 deg13): every candidate is new territory.
Unsearched after this slot, stated plainly: w6 deg16 |c|=3-present
(127.8M), w>=7 with |c|=2 or |c|=3, |c|>=4 at any w>=4, deg
17..18 (non-reduced, m>g), dense quaternary/septenary.  Absence
in this box proves nothing beyond the box.

Method (crack26 machinery verbatim): (1) simple-bad-root screen,
24 primes 5..101: if separable u divides v^2-f_17 over Q then
u mod p has no simple root r with f_17(r) a nonzero non-residue
mod p (Hensel lift; multiple bad roots allowed, superset
allowance, no hit lost).  Candidates per (position set,
assignment); assignment matrix (42,560 x 6) preconverted to
int32 once, evaluated only at the 6 support positions;
derivative only on root rows.  (2) Norm screen: Norm(f_17 mod u)
a rational square, hence QR-or-0 mod p; crack19 batch
determinant, primes 101..149.  (3) Exact Norm + square test,
separability (perfect square u=g^2: rev(u) a square, delta x4=0
asserted directly; other ramified reported separately),
crack19.reconstruct_v_exact (PARI nfeltissquare + nfbasistoalg
per factor, CRT, stdin closed), own exact-division verification
u | v^2-f_17 over Q.  (4) Scoring via mumford_gap.Slice /
orbit_coords against base D0+orbit+crack21 (span asserted 4/5,
every base coord x4=0, crack21 coords recomputed [1,1,0,0,1],
its u/v exact division re-verified); a hit raises iff
coords[3]=1, asserted equivalent to span 5/5 whenever kernel
coords exist.  Every hit printed with u, v, coords.

Calibration / self-tests: sparse root screen vs brute-force
simple-root condition on sampled in-box assignment rows (primes
101,103,107, both degs); crack21 hit u (outside the box: dense
ternary) must survive the full 24-prime root screen (as a sparse
row on its support) and the norm screen; batch determinant vs
exact norm on sampled in-box rows; mutation f_17+2y at u=Phi_11
exact norm 683 nonsquare (crack19 regression); per-cell
generated count asserted against the closed form.

Kill criterion (pre-registered): no hit with x4=1 kills w6
deg14..15 |c|=3-present as the producer of the missing t17
generator (absence proves nothing about deg16 / w>=7 / |c|>=4 /
deg17..18); span stays 4/5, exclusions stay 16, next producers
are w6 deg16 |c|=3-present (127.8M, one slot), iso Route A t17
(owed regardless), or q-halving fallback s=5 enlarged Gamma
(16 exclusions), iso-gated either way.  A raising hit still
owes: iso discharge (isoUsed=2 -> exact rows, kerDim re-earned)
before any cond2 row is quotable, independence in J(Q)(x)Q
beyond delta-coords, saturation, Coleman true-annihilator logs,
delta_class, Lean bridge.

Ceilings, whole: finite statement relative to the exported
sigma / computed (fake) Selmer kernel only.  GRH-conditional
ambient (certifyResult=0, delta_class owed; if true Selmer
exceeds the computed kernel, span fullness there gives neither
rank equality nor cond2), isoUsed=2 / kerDimUpper=7 gate,
omittedModelBadPrimes=[].  q not computed; no Y exists and none
may be fabricated.  Stage-1 / not true-Ann.  Nothing here
closes t17 or H2; delta_paid=0, closes=0 either way.  Light
only: numpy + exact integer/Fraction arithmetic; PARI only
inside crack19.reconstruct_v_exact on exact-norm passers.
No git, no Lean, no heavy CAS, no nfhilbert, no GHA.

Result 2026-12-21 (EXIT:0, 160.0s): NO HIT.  139,979,840
candidates tested (deg14 54,774,720: root_survivors=4274,
norm_survivors=5, hits=0, elapsed 72.1s; deg15 85,205,120:
root_survivors=6245, norm_survivors=7, hits=0, elapsed
160.0s), 10,519 root-screen survivors, 12 norm-screen
survivors, 0 exact-norm passers, hits=0, x4eq1_hits=0,
ramified_square=0, ramified_other=0.  Span stays 4/5 =
{x4=0}, exclusions stay 16.  Kill criterion met: w6 deg14..15
|c|=3-present does not produce the missing t17 generator.
First attempt note (honesty, same box/code): timed out at
300s (EXIT:124) under heavier swarm contention after deg14
completed identically (4274/5/0, elapsed 139.3s) with deg15
incomplete and no RESULT quoted from it; the completed run
above re-searched both cells from scratch.  Next producers:
w6 deg16 |c|=3-present (127,807,680, one slot at the realised
0.87M/s ~147s), iso Route A t17 (owed regardless), or
q-halving fallback s=5 enlarged Gamma, iso-gated either way.
delta_paid=0, closes=0.

RESULT crack28 t17_deg14_15_w6_at_least_one_abs3=1 tested=139979840 root_survivors=10519 norm_survivors=12 exact_norm_pass=0 hits=0 x4eq1_hits=0 ramified_square=0 ramified_other=0 base_span=4/5 combined_span=4/5 kill_box_as_producer=1 isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: (i) Screen rate is contention-dominated and
unstable within a slot (benchmark 0.95-1.00M/s, first attempt
deg14 at ~0.43M/s timed out at 300s with no RESULT, rerun
0.87M/s overall) -- price with >=2x margin AND treat a
timeout as no result, re-searching complete cells from
scratch rather than quoting the partial cell.  (ii) Batched
float64 matmul over position sets benchmarked far slower
than crack26 sparse int32 per-set screen (float %p dominates;
64 sets: 9.3-23.7s vs 1.6s), int16/float64 per-set only
~20% -- do not re-try batched-float.  (iii) Box disjoint
from crack20/21/23/26 by some-|c|=3 + (deg,w) cells, absence
proves nothing about deg16 / w>=7 / |c|>=4 / deg17..18, and
even an x4=1 hit is not quotable as a cond2 row until iso
Route A discharge (isoUsed=2) + saturation/Coleman/
delta_class -- rule: state coords + exact box.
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
from mumford_gap import (Slice, f_coeffs, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T = 17
CELLS = [(14, 6), (15, 6)]
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
CRACK21_U = [1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1, 1, 1, -1, -1, 1]
CRACK21_V = [3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2, -2, -4]
CRACK21_COORDS = [1, 1, 0, 0, 1]


def f_mod(t, r, p):
    return (4 * sum(pow(r, i, p) for i in range(2 * t)) - 3) % p


def bad_residues(t, p):
    return [r for r in range(p)
            if (fv := f_mod(t, r, p)) != 0
            and pow(fv, (p - 1) // 2, p) != 1]


_SCREEN = {}


def screen_mats(m, p):
    if (m, p) not in _SCREEN:
        bad = bad_residues(T, p)
        powm = np.array([[pow(r, i, p) for r in bad]
                         for i in range(m + 1)], dtype=np.int32)
        dpowm = np.array([[(i * pow(r, i - 1, p)) % p if i else 0
                           for r in bad] for i in range(m + 1)],
                         dtype=np.int32)
        _SCREEN[(m, p)] = (powm, dpowm)
    return _SCREEN[(m, p)]


def root_screen_sparse(m, positions, assign32, primes=ROOT_PRIMES):
    """Assignment rows (N,w) int32 on support `positions`
    (lower coeffs of monic deg-m u) passing the simple-bad-
    root screen at all primes.  Survivors are copies/views
    of rows of assign32; consume before reuse."""
    part = assign32
    pos = list(positions)
    for p in primes:
        if len(part) == 0:
            break
        powm, dpowm = screen_mats(m, p)
        val = (part @ powm[pos] + powm[m]) % p
        has_root = (val == 0).any(axis=1)
        if not has_root.any():
            continue
        sub = part[has_root]
        der = (sub @ dpowm[pos] + dpowm[m]) % p
        has_mult = ((val[has_root] == 0) & (der == 0)).any(axis=1)
        keep = np.ones(len(part), dtype=bool)
        keep[np.nonzero(has_root)[0][~has_mult]] = False
        part = part[keep]
    return part


def dense_row(m, positions, assign_row):
    row = np.zeros(m, dtype=np.int8)
    row[list(positions)] = np.asarray(assign_row, dtype=np.int8)
    return row


def brute_pass(coeffs_row, primes):
    """Simple-bad-root condition, direct evaluation (self-test)."""
    m = len(coeffs_row)
    u = list(map(int, coeffs_row)) + [1]
    for p in primes:
        has_bad = has_mult = False
        for r in bad_residues(T, p):
            if sum(c * pow(r, i, p) for i, c in enumerate(u)) % p == 0:
                has_bad = True
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(u) if i) % p == 0:
                    has_mult = True
        if has_bad and not has_mult:
            return False
    return True


def assignments(w):
    """(6^w-4^w, w) int8: coeffs in {-3,-2,-1,1,2,3}, >=1 |c|=3."""
    idx = np.arange(6 ** w, dtype=np.int64)
    out = np.empty((len(idx), w), dtype=np.int8)
    vals = np.array([-3, -2, -1, 1, 2, 3], dtype=np.int8)
    for i in range(w):
        out[:, i] = vals[idx % 6]
        idx //= 6
    out = out[(np.abs(out) == 3).any(axis=1)]
    assert len(out) == 6 ** w - 4 ** w
    return out


def norm_screen(coeffs):
    for p in NORM_PRIMES:
        if len(coeffs) == 0:
            break
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 16384):
            part = coeffs[s:s + 16384].astype(np.int64)
            keep[s:s + 16384] = crack19.qr_mask(
                crack19.batch_norm_mod_p(T, part, p), p)
        coeffs = coeffs[keep]
    return coeffs


def poly_mod_monic(a, u):
    a = [Fraction(c) for c in a]
    m = len(u) - 1
    while len(a) > m and any(a):
        if a[-1] == 0:
            a.pop()
            continue
        coef = a[-1]
        shift = len(a) - 1 - m
        for i in range(m + 1):
            a[shift + i] -= coef * u[i]
        a.pop()
    return a


def verify_hit(u, v):
    """Exact u | v^2 - f_T over Q."""
    f = f_coeffs(T)
    sq = [Fraction(0)] * (2 * len(v) - 1)
    for i, a in enumerate(v):
        for j, b in enumerate(v):
            sq[i + j] += Fraction(a) * Fraction(b)
    diff = sq + [Fraction(0)] * max(0, len(f) - len(sq))
    for i, c in enumerate(f):
        diff[i] -= c
    rem = poly_mod_monic(diff, [Fraction(c) for c in u])
    return all(x == 0 for x in rem)


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)

    sl = Slice(T)
    assert sl.ker_dim == 5
    assert sl.export.get('isoUsed') == 2
    assert verify_hit(CRACK21_U, CRACK21_V), 'crack21 u/v division'
    c21_local, c21_kernel = sl.coords_of_beta(
        sl.beta_of_u([Fraction(c) for c in CRACK21_U]))
    assert c21_kernel == CRACK21_COORDS, c21_kernel
    base_local = [sl.d0_local] + sl.orbit_local + [c21_local]
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + [c21_kernel]
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == 4, span
    assert all(c[3] == 0 for c in base_kernel), base_kernel
    print(f't={T} kerDim=5 base_span=4/5 span_eq_x4eq0=1 '
          f'base_coords={base_kernel} isoUsed=2 '
          f'kerDimUpper={sl.export.get("kerDimUpper")}', flush=True)

    assign = {w: assignments(w) for w in (6,)}
    assign32 = {w: a.astype(np.int32) for w, a in assign.items()}

    # self-test 1: sparse root screen vs brute force
    primes_small = [101, 103, 107]
    for m in (14, 15):
        w = 6
        positions = (0, 3, 7, 11, m - 2, m - 1)
        rows = assign32[w][rng.choice(len(assign[w]), size=300,
                                       replace=False)]
        surv = root_screen_sparse(m, positions, rows, primes_small)
        brute = {tuple(map(int, r)) for r in rows
                 if brute_pass(dense_row(m, positions, r),
                               primes_small)}
        assert {tuple(map(int, r)) for r in surv} == brute, m
    # self-test 2: crack21 hit survives full root + norm screens
    c21_pos = tuple(i for i, c in enumerate(CRACK21_U[:-1]) if c)
    c21_assign = np.array([[CRACK21_U[i] for i in c21_pos]],
                          dtype=np.int32)
    assert len(root_screen_sparse(16, c21_pos, c21_assign)) == 1
    c21_row = np.array([CRACK21_U[:-1]], dtype=np.int8)
    assert len(norm_screen(c21_row)) == 1, 'crack21 norm screen'
    # self-test 3: batch determinant vs exact norm, in-box rows
    for (m, w) in CELLS:
        positions = (0,) + tuple(range(1, w))
        rows = np.stack([dense_row(m, positions, r) for r in
                         assign[w][rng.choice(len(assign[w]),
                                               size=15,
                                               replace=False)]])
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
                assert int(g) == exact, (m, w, p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(T, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test sparse_root_screen_vs_brute=1 '
          'crack21_survives_screens=1 batch_det_vs_exact_norm=1 '
          'mutation_f_plus_2y_norm683=1 '
          f'cells={CELLS} root_primes={ROOT_PRIMES} '
          f'norm_primes={NORM_PRIMES} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    for (m, w) in CELLS:
        expect = comb(m - 1, w - 1) * (6 ** w - 4 ** w)
        seen = 0
        surv_rows = []
        for pos in itertools.combinations(range(1, m), w - 1):
            positions = (0,) + pos
            seen += len(assign[w])
            surv = root_screen_sparse(m, positions, assign32[w])
            for r in surv:
                surv_rows.append(dense_row(m, positions, r))
        assert seen == expect, (m, w, seen, expect)
        coeffs = (np.stack(surv_rows) if surv_rows
                  else np.empty((0, m), dtype=np.int8))
        cell_root = len(coeffs)
        coeffs = norm_screen(coeffs)
        cell_hits = 0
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
                    assert kernel is None or kernel[3] == 0, (u, kernel)
                    ramified_square += 1
                else:
                    ramified.append(u)
                continue
            for v in crack19.reconstruct_v_exact(T, u, wpoly):
                assert verify_hit(u, v), (u, v)
                local, kernel = sl.coords_of_beta(
                    sl.beta_of_u([Fraction(c) for c in u]))
                new_span = oc.f2_rank(base_local + [local])
                x4 = None if kernel is None else kernel[3]
                if kernel is not None:
                    assert (x4 == 1) == (new_span == 5), \
                        (u, kernel, new_span)
                hit = (u, v, kernel, x4, new_span)
                hits.append(hit)
                cell_hits += 1
                if x4 == 1:
                    raising.append(hit)
        tot['tested'] += seen
        tot['root'] += cell_root
        tot['norm'] += len(coeffs)
        print(f'  m={m} w={w} tested={seen} '
              f'root_survivors={cell_root} '
              f'norm_survivors={len(coeffs)} hits={cell_hits} '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    for u, v, kernel, x4, new_span in hits:
        print(f'    hit t={T} u={u} v={v} kernel_coords={kernel} '
              f'x4={x4} new_span={new_span}/5')
    for u in ramified:
        print(f'    ramified_other t={T} u={u}')
    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack28 t17_deg14_15_w6_'
          f'at_least_one_abs3=1 tested={tot["tested"]} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'x4eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=4/5 combined_span={combined}/5 '
          f'kill_box_as_producer={1 if not raising else 0} '
          f'isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0')
    print('Friction footer: crack26 remainder w6 deg14..16 '
          '|c|=3-present priced 267.8M at a measured-at-launch '
          '0.95-1.00M/s (~274s, no margin under the 300s cap; '
          'crack23 timeout precedent), so shrunk pre-registered '
          'to complete cells deg14+15 w6 = 139,979,840 '
          '(~143s priced, ~2.1x margin), deg16 w6 127.8M '
          'stated unsearched for the next slot -- never a '
          'partial cell, a timed-out slot yields no RESULT/'
          'kill; first attempt timed out EXIT:124 under heavier '
          'contention (deg14 identical, deg15 incomplete, '
          'no RESULT quoted), rerun from scratch EXIT:0; '
          'crack26 sparse support-only int32 screen '
          'reused verbatim, assignment matrix preconverted '
          'once; box disjoint from crack20/21/23/26 by '
          'some-|c|=3 + (deg,w) cells, absence proves nothing '
          'about deg16 / w>=7 / |c|>=4 / deg17..18, and an '
          'x4=1 hit is not a quotable cond2 row until iso '
          'Route A discharge (isoUsed=2) + saturation/'
          'Coleman/delta_class -- rule: state coords + '
          'exact box.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
