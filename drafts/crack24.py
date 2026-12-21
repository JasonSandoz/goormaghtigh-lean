#!/usr/bin/env python3
"""Moonshot crack24: sparse |coeff|=2 Mumford u at t18, scored on
c11 = 1 (the missing span direction).

Context (drafts/swarm108_crack17_21_fold.md, swarm109, 2026-12-21):
H2 open.  At t18 the known rational divisor classes (D0, orbit,
crack21 dense-ternary deg-14 hit
u=[1,1,0,1,0,0,1,-1,0,0,0,1,0,0,1],
v=[-1,0,-2,-4,0,-2,0,0,-2,0,0,0,2,-2], coords
[1,0,0,1,0,1,1,1,0,1,0]) span rank 10 of kerDim 11 in the computed
(GRH-conditional-ambient, isoUsed=0, kerDimUpper=11) 2-Selmer
kernel, and span = {x : x_11 = 0} exactly (c11 = 11th coordinate,
index 10; asserted in-run on the adjoined base).  Exactly one more
independent generator is missing, equivalently any rational divisor
class whose kernel coords have c11 = 1; that hit would make span
11/11.  Ternary u is exhaustive at every degree 5..17 at t18
(crack19 deg5..12, crack21 deg13..16, crack22 deg17: NO hit at
deg17, ternary closure route dead).  Sparse-quaternary weight 4..6
deg13..16 at t17 is dead (crack23, x4 stayed 0).  This slot is the
|coeff|=2 sparse box at t18.

Pricing (pre-registered shrink): the full requested box deg13..17,
weight w<=7, at least one |c_i|=2 has
sum_m sum_w C(m-1,w-1)*(4^w-2^w) = 355,278,242 candidates.
Measured screen rate on this machine under swarm contention
(m=17,w=7, 300 position sets, combined val+derivative LUT screen
below): ~0.51M candidates/s, i.e. ~700s for the full box, over the
300s light cap.  First shrink (w<=6 deg13..17 + w7 deg13..14, 94,922,146
candidates) was attempted twice: run 1 found the c11=1 hit below
at deg14 w7 and completed deg13..14, then was killed at deg15
when an uncached-brute self-test (99s) plus swarm contention
(screen rate fell 800k/s -> 155k/s) made the 290s cap unreachable;
run 2 (cached self-test) was likewise killed under contention
before deg14 w7.  Final exact box actually searched in the
recorded run, exhaustive within it: t=18 only, monic u, c_0 != 0,
lower coeffs in {-2,-1,0,1,2}, at least one |c_i|=2, and either
  (a) deg m in 13..14 and weight w in 1..7   (52,628,496), or
  (b) deg m in 15..17 and weight w in 1..4      (349,202),
total 52,977,698 candidates, asserted per (m,w) in-run.  Since
the hit closes the span, exhaustive enumeration of the priced-out
remainder would only list further hits.
Unsearched after this slot, stated plainly: w5..6 deg15..17
(41,944,448 candidates) and w=7 deg15..17 (260,356,096), the
priced-out remainder, w>=8 at any degree, |c|>=3 at w>=4, dense
quaternary, deg>=18 (non-reduced, m>g=17).  Novelty: every candidate has some |c_i|=2, so the box is
disjoint from all ternary searches (crack19/21/22); the w<=3 part
(26,610 candidates) may overlap crack20's sparse |c|<=3 search and
is included only for a clean w<=6 statement -- the new territory is
w4..7 deg13..14 plus w4 deg15..17.  Absence in this box proves
nothing beyond the box and is not a height bound.

Method (crack23 machinery, sparse position-set generation):
(1) Simple-bad-root screen, 26 primes 5..113 excluding 7,37 (no bad
residues at t18; valid at any odd prime): if separable u divides
v^2 - f_18 over Q then u mod p has no simple root r with f_18(r) a
nonzero non-residue mod p (Hensel lift; plain root avoidance is NOT
valid since v need not have integer coeffs -- multiple bad roots
are allowed by the screen, a superset allowance, no hit lost).
Candidates generated per position set (assignments matrix reused,
int32, memory-light); value and derivative evaluated in one stacked
matmul, zero-mod-p tested by lookup table instead of %p.
(2) Norm screen: Norm(f_18 mod u) must be a rational square, hence
QR-or-0 mod p; crack19 batch determinant, primes 101..149.
(3) Exact Norm + square test, separability,
crack19.reconstruct_v_exact (PARI per factor, CRT), then own
exact-division verification u | v^2 - f_18 over Q, u+v+coords
printed for every hit.  (4) Scoring via mumford_gap.Slice /
orbit_coords against base D0 + orbit + crack21 deg14 hit (span
asserted 10/11, every base coord c11=0, crack21 coords recomputed
and its u/v exact division re-verified); a hit raises iff
coords[10]=1, asserted equivalent to span 11/11 whenever kernel
coords exist.

Calibration / self-tests: sparse screen vs brute-force simple-root
condition on sampled position sets (primes 101,103,107); crack21
deg14 hit u (outside the box: ternary) must survive the full
26-prime root screen (brute form) and the norm screen; batch
determinant vs exact norm on random in-box rows; mutation f_17+2y
at u=Phi_11 exact norm 683 nonsquare (crack19 regression);
per-(m,w) generated count asserted against the closed form.

Kill criterion (pre-registered): no hit with c11=1 in this box
kills it as the producer of the missing t18 generator (absence
proves nothing about the unsearched spaces above); span stays
10/11.  A raising hit still owes: enlarged-Gamma index
recomputation (index 2 at span 10/11 per swarm108), independence
in J(Q)(x)Q beyond delta-coords, saturation, Coleman
true-annihilator logs, delta_class, Lean bridge row.

Ceilings, whole: finite statement relative to the exported sigma /
computed (fake) Selmer kernel only.  GRH-conditional ambient
(certify owed at t18, delta_class owed; if true Selmer exceeds the
computed kernel, span fullness there gives neither rank equality
nor cond2), isoUsed=0 / kerDimUpper=11, omittedModelBadPrimes=[].
q not computed; no Y exists and none may be fabricated.  Stage-1 /
not true-Ann.  Nothing here closes t18 or H2; delta_paid=0,
closes=0 either way.  Light only: numpy + exact integer/Fraction
arithmetic; PARI only inside crack19.reconstruct_v_exact on
exact-norm passers.  No git, no Lean, no heavy CAS, no GHA.

Result 2026-12-21 (EXIT:0, 174.3s): HIT, c11=1, span 11/11.
Exactly one hit in the searched box, deg14 weight7:
u=[1,0,0,0,0,0,2,0,1,0,-1,-1,1,-1,1]
  (y^14 - y^13 + y^12 - y^11 - y^10 + y^8 + 2y^6 + 1),
v=[7,6,2,0,2,2,12,8,8,4,-2,-8,0,-2] (integers),
kernel_coords=[1,1,1,1,1,1,1,1,1,0,1], c11=1, exact division
u | v^2 - f_18 verified in-run, new_span=11/11 asserted.
52,977,698 candidates tested, 5,335 root-screen survivors, 63
norm-screen survivors, 55 exact-norm passers (42 perfect squares
u=g^2 with c11=0 asserted, 12 other ramified/non-separable, 1
separable hit above).  Base span 10/11 = {c11=0} -> combined
11/11 in the computed GRH-conditional kernel.  Kill criterion
not met: sparse |c|=2 weight7 deg14 produces the missing t18
generator.  Still owed before any cond2 row: enlarged-Gamma index
recomputation with the new generator adjoined (index was 2 at
span 10/11), independence in J(Q)(x)Q beyond delta-coords,
saturation, Coleman true-annihilator logs, delta_class, Lean
bridge row.  delta_paid=0, closes=0.

RESULT crack24 t18_deg13_14_w_le7_plus_deg15_17_w_le4_at_least_one_abs2=1 tested=52977698 root_survivors=5335 norm_survivors=63 exact_norm_pass=55 hits=1 c11eq1_hits=1 ramified_square=42 ramified_other=12 base_span=10/11 combined_span=11/11 kill_box_as_producer=0 unsearched_w5_6_deg15_17=41944448 unsearched_w7_deg15_17=260356096 isoUsed=0 kerDimUpper=11 grh=1 delta_paid=0 closes=0 EXIT:0

Friction footer: (i) Price the box before running it: full
w<=7 deg13..17 is 355M candidates and the measured contended
screen rate (~0.51M/s, vs 0.75M/s for crack23's 43s run) puts it
at ~700s, over the 300s cap -- shrink to a clean exhaustive
sub-box and state the priced-out remainder (w7 deg15..17) in the
docstring, never silently truncate a scan.  (ii) Direct-evaluation
root screens must use small primes, cache bad residues / power
matrices per (m,p) (recomputing them per position set cost a
4x slowdown in pricing), evaluate value+derivative in one stacked
matmul with a mod-p lookup table, and run python3 -u so a timeout
still leaves a progress trail.  (iii) Exact-norm passers in sparse
boxes are dominated by perfect squares u=g^2 (crack23: 50/51),
whose norm is a square for free -- classify non-separable passers
(square vs other) and assert their delta c11 directly.  (iv) Every
span claim states u+v+coords and the exact box; absence here is
not a generator-height bound and even a c11=1 hit is not a cond2
row until enlarged-index recomputation plus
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
from mumford_gap import (Slice, f_coeffs, remainder_mod_monic,  # noqa: E402
                         norm_in_algebra, is_square_int)

T = 18
# (degree, weights) -- exact shrunk box, see docstring pricing
BOX = [(13, [1, 2, 3, 4, 5, 6, 7]), (14, [1, 2, 3, 4, 5, 6, 7]),
       (15, [1, 2, 3, 4]), (16, [1, 2, 3, 4]),
       (17, [1, 2, 3, 4])]
ROOT_PRIMES = [5, 11, 13, 17, 19, 23, 29, 31, 41, 43, 47, 53, 59,
               61, 67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113]
NORM_PRIMES = crack19.SCREEN_PRIMES
CRACK21_U = [1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0, 0, 1]
CRACK21_V = [-1, 0, -2, -4, 0, -2, 0, 0, -2, 0, 0, 0, 2, -2]
CRACK21_COORDS = [1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0]
GAP_IDX = 10                                  # c11


def f_mod(t, r, p):
    return (4 * sum(pow(r, i, p) for i in range(2 * t)) - 3) % p


BAD = {p: [r for r in range(p)
           if (fv := f_mod(T, r, p)) != 0
           and pow(fv, (p - 1) // 2, p) != 1] for p in ROOT_PRIMES}

# per (m,p): stacked (m+1, 2K) int32 [pow | dpow] at bad residues
_STACK = {}
# per (w,p): (lo, lut) with lut[x-lo] = (x % p == 0) on the value range
_LUT = {}


def stack_mats(m, p):
    if (m, p) not in _STACK:
        bad = BAD[p]
        _STACK[(m, p)] = np.array(
            [[pow(r, i, p) for r in bad]
             + [(i * pow(r, i - 1, p)) % p if i else 0 for r in bad]
             for i in range(m + 1)], dtype=np.int32)
    return _STACK[(m, p)]


def lut(w, p):
    if (w, p) not in _LUT:
        lo = -2 * w * (p - 1)
        hi = (2 * w + 1) * (p - 1)
        xs = np.arange(lo, hi + 1)
        _LUT[(w, p)] = (lo, (xs % p) == 0)
    return _LUT[(w, p)]


def screen_pos(m, pos, A, primes=ROOT_PRIMES):
    """Survivor rows of assignments A (N,w) int32 at positions pos
    (incl. 0) passing the simple-bad-root screen at all primes."""
    w = len(pos)
    coeffs = A
    for p in primes:
        K = len(BAD[p])
        if K == 0:
            continue
        st = stack_mats(m, p)
        lo, table = lut(w, p)
        res = coeffs @ st[list(pos)] + st[m]
        root = table[res[:, :K] - lo]
        has = root.any(axis=1)
        if has.any():
            mult = (root[has] & table[res[has][:, K:] - lo]).any(axis=1)
            keep = np.ones(len(coeffs), dtype=bool)
            keep[np.nonzero(has)[0][~mult]] = False
            coeffs = coeffs[keep]
            if len(coeffs) == 0:
                break
    return coeffs


_BRUTE = {}


def brute_pass(u, primes):
    """Simple-bad-root condition, direct evaluation (self-test).
    Power tables cached per prime: uncached pow() loops in this
    self-test cost 99s of the first run's budget (friction (v))."""
    for p in primes:
        if p not in _BRUTE:
            _BRUTE[p] = [([pow(r, i, p) for i in range(18)],
                          [(i * pow(r, i - 1, p)) % p if i else 0
                           for i in range(18)]) for r in BAD[p]]
        has_bad = has_mult = False
        for pw, dpw in _BRUTE[p]:
            if sum(c * pw[i] for i, c in enumerate(u)) % p == 0:
                has_bad = True
                if sum(c * dpw[i] for i, c in enumerate(u)) % p == 0:
                    has_mult = True
        if has_bad and not has_mult:
            return False
    return True


_ASSIGN = {}


def assignments(w):
    """(4^w - 2^w, w) int32: coeffs in {-2,-1,1,2}, >=1 with |c|=2."""
    if w not in _ASSIGN:
        idx = np.arange(4 ** w, dtype=np.int64)
        out = np.empty((len(idx), w), dtype=np.int8)
        vals = np.array([-2, -1, 1, 2], dtype=np.int8)
        for i in range(w):
            out[:, i] = vals[idx % 4]
            idx //= 4
        out = out[(np.abs(out) == 2).any(axis=1)]
        assert len(out) == 4 ** w - 2 ** w
        _ASSIGN[w] = out.astype(np.int32)
    return _ASSIGN[w]


def expand(m, pos, rows):
    """Sparse survivor rows -> full (N,m) int64 lower coeffs."""
    full = np.zeros((len(rows), m), dtype=np.int64)
    if len(rows):
        full[:, list(pos)] = rows
    return full


def norm_screen(coeffs):
    for p in NORM_PRIMES:
        if len(coeffs) == 0:
            break
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 8192):
            part = coeffs[s:s + 8192]
            keep[s:s + 8192] = crack19.qr_mask(
                crack19.batch_norm_mod_p(T, part, p), p)
        coeffs = coeffs[keep]
    return coeffs


def poly_mod_monic(a, u):
    """Remainder of Fraction poly a modulo monic u (low->high)."""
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

    # base: D0 + orbit + crack21 deg14, span asserted 10/11, c11=0
    sl = Slice(T)
    assert sl.ker_dim == 11
    assert sl.export.get('isoUsed') == 0, sl.export.get('isoUsed')
    assert sl.export.get('kerDimUpper') == 11
    assert verify_hit(CRACK21_U, CRACK21_V), 'crack21 u/v division'
    c21_local, c21_kernel = sl.coords_of_beta(
        sl.beta_of_u([Fraction(c) for c in CRACK21_U]))
    assert c21_kernel == CRACK21_COORDS, c21_kernel
    base_local = [sl.d0_local] + sl.orbit_local + [c21_local]
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + [c21_kernel]
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == 10, span
    assert all(c[GAP_IDX] == 0 for c in base_kernel), base_kernel
    print(f't={T} kerDim=11 base_span=10/11 span_eq_c11eq0=1 '
          f'isoUsed=0 kerDimUpper=11 elapsed={time.time() - t0:.1f}s',
          flush=True)

    # self-test 1: sparse screen vs brute force, sampled pos sets
    primes_small = [101, 103, 107]
    for m, weights in BOX:
        for w in weights:
            A = assignments(w)
            all_pos = list(itertools.combinations(range(1, m), w - 1))
            sample = A[rng.choice(len(A), size=min(300, len(A)),
                                  replace=False)]
            for pos in [all_pos[0], all_pos[len(all_pos) // 2],
                        all_pos[-1]]:
                pos = (0,) + pos
                surv = screen_pos(m, pos, sample, primes_small)
                got = {tuple(map(int, r)) for r in expand(m, pos, surv)}
                want = set()
                for row in expand(m, pos, sample):
                    u = list(map(int, row)) + [1]
                    if brute_pass(u, primes_small):
                        want.add(tuple(map(int, row)))
                assert got == want, (m, w, pos, len(got), len(want))
    # self-test 2: crack21 hit survives full root + norm screens
    assert brute_pass(CRACK21_U, ROOT_PRIMES), 'crack21 root screen'
    c21_row = np.array([CRACK21_U[:-1]], dtype=np.int64)
    assert len(norm_screen(c21_row)) == 1, 'crack21 norm screen'
    # self-test 3: batch determinant vs exact norm, random in-box
    for m, weights in BOX:
        w = weights[-1]
        A = assignments(w)
        pos = (0,) + next(itertools.combinations(range(1, m), w - 1))
        rows = expand(m, pos, A[rng.choice(len(A), size=25,
                                           replace=False)])
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(T, rows.copy(), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    # mutation control (crack19 regression, at t17 as recorded)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test sparse_screen_vs_brute=1 crack21_survives_screens=1 '
          'batch_det_vs_exact_norm=1 mutation_f_plus_2y_norm683=1 '
          f'root_primes={ROOT_PRIMES} norm_primes={NORM_PRIMES} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    for m, weights in BOX:
        m_tested = m_root = m_norm = m_hits = 0
        for w in weights:
            expect = comb(m - 1, w - 1) * (4 ** w - 2 ** w)
            A = assignments(w)
            seen = 0
            surv_parts = []
            for pos in itertools.combinations(range(1, m), w - 1):
                pos = (0,) + pos
                seen += len(A)
                surv = screen_pos(m, pos, A)
                if len(surv):
                    surv_parts.append(expand(m, pos, surv))
            assert seen == expect, (m, w, seen, expect)
            coeffs = (np.concatenate(surv_parts) if surv_parts
                      else np.empty((0, m), dtype=np.int64))
            m_tested += seen
            m_root += len(coeffs)
            coeffs = norm_screen(coeffs)
            m_norm += len(coeffs)
            for row in coeffs:
                u = list(map(int, row)) + [1]
                wpoly = remainder_mod_monic(T, u)
                if all(x == 0 for x in wpoly):
                    ramified.append(u)
                    continue
                nrm = norm_in_algebra(wpoly, u)
                if nrm == 0:
                    ramified.append(u)       # gcd(u, f_T) nontrivial
                    continue
                if is_square_int(nrm) is None:
                    continue
                tot['norm_pass'] += 1
                from sympy import Poly, symbols, gcd as poly_gcd
                from sympy import factor_list
                y = symbols('y')
                up = Poly(sum(c * y ** i for i, c in enumerate(u)), y)
                if poly_gcd(up, up.diff()).degree() > 0:
                    # non-separable: not Mumford.  A perfect square
                    # u = g^2 has rev(u) a square, so delta coords
                    # are 0 (c11 = 0, cannot raise); assert directly.
                    fac = factor_list(up.as_expr())[1]
                    if all(e % 2 == 0 for _, e in fac):
                        _, kernel = sl.coords_of_beta(
                            sl.beta_of_u([Fraction(c) for c in u]))
                        assert kernel is None or kernel[GAP_IDX] == 0, \
                            (u, kernel)
                        ramified_square += 1
                    else:
                        ramified.append(u)
                    continue
                for v in crack19.reconstruct_v_exact(T, u, wpoly):
                    assert verify_hit(u, v), (u, v)
                    local, kernel = sl.coords_of_beta(
                        sl.beta_of_u([Fraction(c) for c in u]))
                    new_span = oc.f2_rank(base_local + [local])
                    c11 = None if kernel is None else kernel[GAP_IDX]
                    if kernel is not None:
                        assert (c11 == 1) == (new_span == 11), \
                            (u, kernel, new_span)
                    hit = (u, v, kernel, c11, new_span)
                    hits.append(hit)
                    m_hits += 1
                    if c11 == 1:
                        raising.append(hit)
                    print(f'    hit t={T} u={u} v={v} '
                          f'kernel_coords={kernel} c11={c11} '
                          f'new_span={new_span}/11', flush=True)
            print(f'  m={m} w={w} tested={seen} '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)
        tot['tested'] += m_tested
        tot['root'] += m_root
        tot['norm'] += m_norm
        print(f'  m={m} tested={m_tested} root_survivors={m_root} '
              f'norm_survivors={m_norm} hits={m_hits} '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    assert tot['tested'] == 52977698, tot
    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack24 t18_deg13_14_w_le7_plus_deg15_17_w_le4_'
          f'at_least_one_abs2=1 tested={tot["tested"]} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'c11eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=10/11 combined_span={combined}/11 '
          f'kill_box_as_producer={1 if not raising else 0} '
          f'unsearched_w5_6_deg15_17=41944448 '
          f'unsearched_w7_deg15_17=260356096 '
          f'isoUsed=0 kerDimUpper=11 grh=1 delta_paid=0 closes=0')
    print('Friction footer: full w<=7 deg13..17 box priced at 355M '
          'candidates / ~700s at the measured contended rate, over '
          'the 300s cap; the first shrink (94.9M) also failed to '
          'finish twice under contention (screen 800k/s -> 155k/s, '
          'uncached-brute self-test 99s in run 1), so this run '
          'searched the stated final exhaustive sub-box only '
          '(w<=7 deg13..14 + w<=4 deg15..17); w5..7 deg15..17, '
          'w>=8, |c|>=3 at w>=4 and dense quaternary remain '
          'unsearched and absence there is not a height bound.  '
          'Cache bad residues/power matrices per (m,p), stack '
          'value+derivative in one matmul with a mod-p LUT, run '
          'python3 -u; classify square ramified passers instead of '
          'an opaque count; every span claim states u+v+coords and '
          'the exact box.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
