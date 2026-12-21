#!/usr/bin/env python3
"""Moonshot crack26: sparse |c|=3 Mumford u at t17, scored x4=1.

Context (drafts/crack23.py result, swarm108 sec.3): H2 open.
At t17 known rational divisor classes (D0, orbit D3/D11/D31/D33,
crack21 dense-ternary deg-16 hit u=[1,0,-1,0,1,0,-1,0,1,1,-1,
-1,1,1,-1,-1,1], coords [1,1,0,0,1]) span rank 4 of kerDim 5
in the computed (GRH-conditional-ambient, isoUsed=2,
kerDimUpper=7) 2-Selmer kernel, span = {x : x4 = 0} exactly.
Enlarged-Gamma cond2 not vacuous: |pi2|=16 < |im sigma|=32,
16 exclusions.  One more independent generator missing,
equivalently any rational divisor class with kernel coords
x4=1; that hit makes span 5/5 (still iso-gated before any
cond2 row may be quoted).  Dead at t17: deg<=4 (mumford_gap),
ternary deg 5..12 (crack19), sparse w<=3 |c|<=3 + w4 ternary
(crack20), dense ternary deg 13..16 (crack21, produced 4th
direction), sparse quaternary w4..6 deg 13..16 with some
|c|=2 (crack23, 32,428,080 tested, NO HIT, kill met).

Next-box pricing (this slot, measured 2026-12-21): root-screen
rate 0.52-0.70M candidates/s under swarm contention (sparse
int32 evaluation, benchmarked on (m,w)=(16,6) position sets;
crack23 dense rate was 32.4M/43.2s = 0.75M/s uncontended, and
its first attempt timed out at 290s under contention, so a
>=2x margin under the 300s cap is required).
  (A) w>=7, |c|<=2, some |c|=2, deg 13..16: 152,268,786,944
      candidates -- infeasible by ~3 orders of magnitude.
      Even w=7 alone is 173,093,888,
      ~250-330s, no contention margin.  Rejected.
  (B) |c|>=3 (coeffs in {-3..3}, some |c|=3), w4..6,
      deg 13..16: 327,018,192 candidates, ~470-630s.
      Infeasible whole; w6 deg 15..16 alone is 213.0M.
Chosen priced-feasible sub-box of (B), complete (m,w) cells
only, no partial cell: w in {4,5} at every deg m in 13..16,
plus w=6 at m=13.  Candidate count
  sum C(m-1,w-1)*(6^w-4^w) over those cells = 59,230,672,
asserted in-run per cell; expected ~85-115s at measured
rates, >=2.5x margin under the 300s cap.  Exact box: t=17
only, monic u, deg m as above (m<=g=16), lower coeffs
c_0..c_{m-1} in {-3,-2,-1,0,1,2,3}, c_0 != 0 (c_0=0 is a D0
component, already counted), weight w=#{i:c_i!=0} per cell,
at least one |c_i|=3.  The last condition makes the box
disjoint from crack20 (w<=3, or w=4 ternary), crack21
(ternary) and crack23 (|c|<=2): every candidate is new
territory.  Unsearched after this slot, stated plainly:
w=6 deg 14..16 with some |c|=3 (267.8M), w>=7 with |c|=2
(152.3B) or with |c|=3, |c|>=4 at any w>=4, deg 17..18
(non-reduced, m>g), dense quaternary/septenary.  Absence in
this box proves nothing beyond the box.

Method (crack23 machinery, sparse evaluation): (1) simple-
bad-root screen, 24 primes 5..101: if separable u divides
v^2-f_17 over Q then u mod p has no simple root r with
f_17(r) a nonzero non-residue mod p (Hensel lift; multiple
bad roots allowed, superset allowance, no hit lost).
Candidates generated per (position set, coefficient
assignment); assignment matrix preconverted to int32 once
per w and evaluated only at the w support positions
(benchmarked faster than crack23 dense scatter and than
float32); derivative evaluated only on root rows.
(2) Norm screen: Norm(f_17 mod u) a rational square, hence
QR-or-0 mod p; crack19 batch determinant, primes 101..149.
(3) Exact Norm + square test, separability (non-separable
passers classified: perfect square u=g^2 has rev(u) a
square, delta x4=0 asserted directly; other ramified
reported separately), crack19.reconstruct_v_exact (PARI
nfeltissquare + nfbasistoalg per factor, CRT, stdin
closed), own exact-division verification u | v^2-f_17 over
Q.  (4) Scoring via mumford_gap.Slice / orbit_coords
against base D0+orbit+crack21 (span asserted 4/5, every
base coord x4=0, crack21 coords recomputed [1,1,0,0,1],
its u/v exact division re-verified); a hit raises iff
coords[3]=1, asserted equivalent to span 5/5 whenever
kernel coords exist.  Every hit printed with u, v, coords.

Calibration / self-tests: sparse root screen vs brute-force
simple-root condition on sampled in-box assignment rows
(primes 101,103,107, every deg); crack21 hit u (outside
the box: dense ternary) must survive the full 24-prime
root screen (as a sparse row on its support) and the norm
screen; batch determinant vs exact norm on sampled in-box
rows; mutation f_17+2y at u=Phi_11 exact norm 683
nonsquare (crack19 regression); per-cell generated count
asserted against the closed form.

Kill criterion (pre-registered): no hit with x4=1 in this
box kills sparse |c|=3 w4..5 deg 13..16 plus w6 deg 13 as
the producer of the missing t17 generator (absence proves
nothing about the unsearched spaces above); span stays 4/5,
exclusions stay 16, next producers are iso Route A t17
(owed regardless), then w6 deg 14..16 |c|=3 repriced /
split across slots, or the q-halving fallback at s=5 with
enlarged Gamma (16 exclusions), iso-gated either way.  A
raising hit still owes: iso discharge (isoUsed=2 -> exact
rows, kerDim re-earned) before any cond2 row is quotable,
independence in J(Q)(x)Q beyond delta-coords, saturation,
Coleman true-annihilator logs, delta_class, Lean bridge.

Ceilings, whole: finite statement relative to the exported
sigma / computed (fake) Selmer kernel only.  GRH-conditional
ambient (certifyResult=0, delta_class owed; if true Selmer
exceeds the computed kernel, span fullness there gives
neither rank equality nor cond2), isoUsed=2 /
kerDimUpper=7 gate, omittedModelBadPrimes=[].  q not
computed; no Y exists and none may be fabricated.
Stage-1 / not true-Ann.  Nothing here closes t17 or H2;
delta_paid=0, closes=0 either way.  Light only: numpy +
exact integer/Fraction arithmetic; PARI only inside
crack19.reconstruct_v_exact on exact-norm passers.  No git,
no Lean, no heavy CAS, no nfhilbert, no GHA.

Result 2026-12-21 (EXIT:0, 42.9s; realised rate 1.38M/s,
contention had cleared vs the 0.52-0.70M/s benchmark, so
the margin was ~7x -- the box was NOT expanded post hoc):
NO HIT.  59,230,672 candidates tested, 4,952 root-screen
survivors, 5 norm-screen survivors, 2 exact-norm passers
-- both perfect squares u=g^2 (norm a square for free,
rev(u) a square so delta x4=0, asserted in-run;
non-separable, not Mumford, cannot raise) -- and 3
separable norm survivors with nonsquare exact norm.
hits=0, x4eq1_hits=0, span stays 4/5 = {x4=0}, exclusions
stay 16.  Kill criterion met: sparse |c|=3 w4..5
deg 13..16 plus w6 deg 13 does not produce the missing
t17 generator.  Next producers: iso Route A t17 (owed
regardless), then w6 deg 14..16 with some |c|=3
(267,787,520; at the realised 1.38M/s ~194s, at the
contended benchmark ~380-515s -- split by deg or reprice
at launch) or q-halving fallback s=5 enlarged Gamma,
iso-gated either way.  delta_paid=0, closes=0.

RESULT crack26 t17_deg13_16_w4_5_plus_deg13_w6_at_least_one_abs3=1 tested=59230672 root_survivors=4952 norm_survivors=5 exact_norm_pass=2 hits=0 x4eq1_hits=0 ramified_square=2 ramified_other=0 base_span=4/5 combined_span=4/5 kill_box_as_producer=1 isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: (i) Price both candidate directions with
closed-form counts AND a measured screen rate under current
contention before choosing; crack23's timeout precedent
means the chosen box needs >=2x margin under the cap, which
is why complete (m,w) cells totalling 59.2M were taken over
the nominal 327M (B) box or 173M w=7 slice of (A) -- a
timed-out slot produces no RESULT and no kill.  (ii) Sparse
support-only evaluation with the assignment matrix
preconverted to int32 once per w beat dense scatter and
float32 at these shapes (numpy int matmul is overhead-
bound, ~2-3ms regardless of K, so per-position-set batches
of 6^w-4^w rows are the right granularity; do not shrink
batches).  (iii) Box disjoint from crack20/21/23 by the
some-|c|=3 condition, so no sibling novelty cross-check is
owed, but exact division + coords remain the certificate,
not the search label; absence proves nothing about w6
deg 14..16, w>=7, |c|>=4, deg 17..18, and even an x4=1 hit
is not quotable as a cond2 row until iso Route A discharge
(isoUsed=2) plus saturation/Coleman/delta_class -- rule:
every span claim states coords and the exact box.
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
CELLS = [(13, 4), (14, 4), (15, 4), (16, 4),
         (13, 5), (14, 5), (15, 5), (16, 5),
         (13, 6)]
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

    assign = {w: assignments(w) for w in (4, 5, 6)}
    assign32 = {w: a.astype(np.int32) for w, a in assign.items()}

    # self-test 1: sparse root screen vs brute force
    primes_small = [101, 103, 107]
    for m in (13, 14, 15, 16):
        w = 5
        positions = (0, 3, 7, 11, m - 1)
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
    print(f'RESULT crack26 t17_deg13_16_w4_5_plus_deg13_w6_'
          f'at_least_one_abs3=1 tested={tot["tested"]} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'x4eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=4/5 combined_span={combined}/5 '
          f'kill_box_as_producer={1 if not raising else 0} '
          f'isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0')
    print('Friction footer: priced both directions first '
          '(A w>=7: 152.3B, w=7 alone 173.1M; B |c|=3 w4..6: '
          '327.0M) against a measured 0.52-0.70M/s screen rate '
          'under contention and took complete (m,w) cells '
          'totalling 59.2M for >=2.5x margin under the 300s '
          'cap -- a timed-out slot yields no RESULT/kill; '
          'sparse support-only int32 evaluation, assignment '
          'matrix preconverted once per w, beat dense scatter '
          'and float32; box disjoint from crack20/21/23 by '
          'some-|c|=3, absence proves nothing about w6 '
          'deg14..16 / w>=7 / |c|>=4 / deg17..18, and an x4=1 '
          'hit is not a quotable cond2 row until iso Route A '
          'discharge (isoUsed=2) + saturation/Coleman/'
          'delta_class -- rule: state coords + exact box.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
