#!/usr/bin/env python3
"""Moonshot crack25: |coeff|=2 sparse Mumford u at C19, closing
functional c5+c6=1.

Context (drafts/swarm108_t18_c19_enlarged_feasibility.md,
crack20/21/22, 2026-12-21): H2 open.  At C19 (t=19, g=18) the
known rational divisor classes (D0, orbit, D14, crack20 hit
u=y^7-y^6-1, coords [1,1,1,1,1,1]) span rank 5 of kerDim 6 in
the computed (GRH-conditional-ambient, isoUsed=1,
kerDimUpper=7) 2-Selmer kernel, and span = {x : c5+c6 = 0}
exactly (c5,c6 = 5th,6th coords, indices 4,5).  Enlarged-Gamma
cond2 is not vacuous: pi2 has index 2 in im sigma.  Exactly one
more independent generator is missing, equivalently any rational
divisor class whose kernel coords have c5+c6=1; that hit would
make span 6/6 (still iso-gated before any cond2 row may be
quoted).  Searched and dead at C19: ternary u every degree
5..18 (crack19/21/22), sparse trinomial |c|<=8 / quadrinomial
|c|<=3 / sparse-ternary weight-4 (crack20), deg<=4 boxes
(mumford_gap).  Cheapest unsearched box: sparse u deg 13..18,
weight <=7, coeffs in {-2,-1,0,1,2} with at least one |c|=2
(disjoint from all ternary searches by the |c|=2 condition;
genuinely new territory is weight >=4, weight <=3 being already
covered by crack20 and re-run here only as cheap overlap).

Pricing / shrink to fit (light slot, timeout<=300s, memory
tight): the full requested box deg13..18 x weight<=7 x
at-least-one-|2| prices at sum_m sum_w C(m-1,w-1)*(4^w-2^w)
= 583,944,496 candidates, of which weight 7 alone is
504,456,192 -- at the crack23 screen rate (~0.5-0.75M/s) that
is >13 minutes, over budget.  Executed shrink, pre-registered:
CORE (always run) weight 1..6 at every deg 13..18
= 79,488,304 candidates; OPTIONAL weight 7 at deg 13
(15,020,544) then deg 14 (27,895,296), each started only if
elapsed + count/measured_rate <= 270s, else deferred and
recorded as deferred in RESULT (never silently dropped).
Unsearched after this slot, stated plainly: weight 7 at
deg 15..18 (plus deg 13/14 if deferred), weight >=8 with
|c|=2 present, |c|>=3 at weight >=4, dense quaternary.
Absence in the executed box proves nothing beyond the box.

Method (crack23 machinery retargeted t17 -> C19): monic u,
c_0 != 0 (c_0=0 is a D0 component, already counted).
(1) Simple-bad-root screen, 24 primes 5..101: if separable u
divides v^2 - f_19 over Q then u mod p has no simple root r
with f_19(r) a nonzero non-residue mod p (Hensel lift; plain
root avoidance u(r) != 0 is NOT valid since v need not have
integer coeffs -- multiple bad roots are allowed by the
screen, a superset allowance, no hit lost).  Candidates
generated in numpy batches by (position set, coefficient
assignment), screened chunkwise, int32, memory-light.
(2) Norm screen: Norm(f_19 mod u) must be a rational square,
hence QR-or-0 mod p; crack19 batch determinant, primes
101..149.  (3) Exact Norm + square test, separability,
crack19.reconstruct_v_exact (PARI per factor, CRT), then own
exact-division verification u | v^2 - f_19 over Q.
(4) Scoring via mumford_gap.Slice / orbit_coords against base
D0 + orbit + D14 + crack20 (span asserted 5/6, every base
coord c5+c6=0, D14/crack20 coords recomputed and crack20
u/v exact division re-verified); a hit raises iff
c5+c6=1, asserted equivalent to span 6/6 whenever kernel
coords exist.  Every hit printed with u AND v AND coords.

Calibration / self-tests: root screen vs brute-force
simple-root condition on random in-box rows (primes
101,103,107); crack20 hit u and D14 u (both outside the box)
must survive the full 24-prime root screen and the norm
screen; batch determinant vs exact norm on random in-box
rows deg 13 and 18; mutation f_17 + 2y at u = Phi_11 exact
norm 683 nonsquare (crack19 regression); per-(m,w) generated
count asserted against the closed form.

Kill criterion (pre-registered): no hit with c5+c6=1 in the
executed box kills that box as the producer of the missing
C19 generator (absence proves nothing about the unsearched
spaces listed above); span stays 5/6, pi2 index stays 2,
next producers are the deferred weight-7 degrees / a
repriced wider box, iso-gated either way.  A raising hit
still owes: iso discharge (isoUsed=1 -> exact rows, kerDim
re-earned) before any cond2 row is quotable, independence
in J(Q) (x) Q beyond delta-coords, saturation, Coleman
true-annihilator logs, delta_class, Lean bridge row.

Ceilings, whole: finite statement relative to the exported
sigma / computed (fake) Selmer kernel only.  GRH-conditional
ambient (certifyResult = 0, delta_class owed; if true Selmer
exceeds the computed kernel, span fullness there gives
neither rank equality nor cond2), isoUsed = 1 /
kerDimUpper = 7 gate, omittedModelBadPrimes = [].  q not
computed; no Y exists and none may be fabricated.  Stage-1 /
not true-Ann.  Nothing here closes C19 or H2; delta_paid = 0,
closes = 0 either way.  Light only: numpy + exact
integer/Fraction arithmetic; PARI only inside
crack19.reconstruct_v_exact on exact-norm passers.  No git,
no Lean, no heavy CAS, no nfhilbert, no GHA.

Result 2026-12-21 (EXIT:0, 168.7s, timeout 300): NO RAISING
HIT.  Executed box = core weight 1..6 deg 13..18 plus both
optional weight-7 degrees 13 and 14 (time guard passed,
deferred=[]), 122,404,144 candidates tested of the full
583,944,496; 16,662 root-screen survivors, 123 norm-screen
survivors, 104 exact-norm passers -- 100 perfect squares
u = g^2 (norm a square for free, c5+c6=0 asserted in-run,
non-separable, cannot raise), 3 other ramified, and 1
separable hit, non-raising: deg13 weight7
u=[-1,-1,-1,-1,-1,-1,-2,0,0,0,0,0,0,1]
v=[-3,-4,-4,-4,-4,-6,-8,-6,-6,-4,-4,-4,-2] (exact division
verified), kernel coords [1,1,1,1,0,0], c5+c6=0, span stays
5/6.  c5plusc6eq1_hits=0, kill criterion met for the executed
box: sparse |c|<=2 with a |2| present, weight <=6 at
deg 13..18 and weight 7 at deg 13..14, does not produce the
missing C19 generator.  Unsearched remainder, stated plainly:
weight 7 at deg 15..18 (461,540,352 candidates -- needs a
repriced/heavier slot or a faster screen), weight >=8 with
|c|=2, |c|>=3 at weight >=4, dense quaternary.  Next
producers: that weight-7 remainder and/or iso discharge
(isoUsed=1, owed regardless) before any cond2 row is
quotable; saturation/Coleman/delta_class owed either way.
delta_paid=0, closes=0.

RESULT crack25 c19_deg13_18_sparse_abs2_present=1 full_box=583944496 tested=122404144 core_w_le6_deg13_18=1 w7_degrees_done=[13, 14] deferred=[] root_survivors=16662 norm_survivors=123 exact_norm_pass=104 hits=1 c5plusc6eq1_hits=0 ramified_square=100 ramified_other=3 base_span=5/6 combined_span=5/6 kill_executed_box_as_producer=1 isoUsed=1 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: (i) Price before running: the full
deg13..18 x w<=7 box is 583,944,496 candidates and weight 7
is 504,456,192 of it, so a naive run blows the 300s light
cap; the shrink (core w<=6 all degrees + time-guarded w7
deg13/14, deferrals named in RESULT) fit in 168.7s with
both optional stages executed -- rule: pre-register the
shrink and the guard, never silently drop degrees.  (ii)
Exact-norm passers are again dominated by perfect squares
u=g^2 (100/104); classify and assert c5+c6=0 directly
(crack23 friction, confirmed at C19).  (iii) The sole
separable hit is non-raising (coords [1,1,1,1,0,0],
c5+c6=0): record u+v+coords for non-raising hits too, since
they calibrate that the box does contain rational divisors
and the absence is specific to the closing functional, not
to the box being empty.  (iv) Absence proves nothing about
w7 deg15..18 / w>=8 / |c|>=3 at w>=4 / dense quaternary,
and even a c5+c6=1 hit would not be quotable as a cond2
row until iso discharge (isoUsed=1) plus
saturation/Coleman/delta_class -- every span claim states
coords and the exact executed box.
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

T = 19
CORE_DEGREES = [13, 14, 15, 16, 17, 18]
CORE_WEIGHTS = [1, 2, 3, 4, 5, 6]
OPTIONAL = [(13, 7), (14, 7)]               # (m, w), time-guarded
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
D14_U = crack19.D14_U                        # [1,-1,1,-1,1,-1,1]
D14_COORDS = [1, 1, 0, 1, 0, 0]
CRACK20_U = [-1, 0, 0, 0, 0, 0, -1, 1]       # y^7 - y^6 - 1
CRACK20_V = [-29, -24, -18, -14, -10, -8, -34]
CRACK20_COORDS = [1, 1, 1, 1, 1, 1]
BATCH = 262144
CHUNK = 65536
TIME_BUDGET = 270.0


def gap(k):
    return (k[4] + k[5]) % 2                # c5+c6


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
        _SCREEN[(m, p)] = (bad, powm, dpowm)
    return _SCREEN[(m, p)]


def root_screen(m, coeffs, primes=ROOT_PRIMES):
    """Rows (N,m) int8 passing the simple-bad-root screen at all
    primes.  Chunked; survivors are copies."""
    out = []
    for s in range(0, len(coeffs), CHUNK):
        part = coeffs[s:s + CHUNK]
        for p in primes:
            if len(part) == 0:
                break
            _, powm, dpowm = screen_mats(m, p)
            val = (part.astype(np.int32) @ powm[:m] + powm[m]) % p
            has_root = (val == 0).any(axis=1)
            if not has_root.any():
                continue
            sub = part[has_root]
            der = (sub.astype(np.int32) @ dpowm[:m] + dpowm[m]) % p
            has_mult = ((val[has_root] == 0) & (der == 0)).any(axis=1)
            keep = np.ones(len(part), dtype=bool)
            keep[np.nonzero(has_root)[0][~has_mult]] = False
            part = part[keep]
        if len(part):
            out.append(part.copy())
    if not out:
        return np.empty((0, m), dtype=np.int8)
    return np.concatenate(out, axis=0)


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


_ASSIGN = {}


def assignments(w):
    """(4^w - 2^w, w) int8: coeffs in {-2,-1,1,2}, >=1 with |c|=2."""
    if w not in _ASSIGN:
        idx = np.arange(4 ** w, dtype=np.int64)
        out = np.empty((len(idx), w), dtype=np.int8)
        vals = np.array([-2, -1, 1, 2], dtype=np.int8)
        for i in range(w):
            out[:, i] = vals[idx % 4]
            idx //= 4
        out = out[(np.abs(out) == 2).any(axis=1)]
        assert len(out) == 4 ** w - 2 ** w
        _ASSIGN[w] = out
    return _ASSIGN[w]


def gen_batches(m, w):
    """Yield (N,m) int8 batches of in-box lower coeffs, deg m,
    weight w.  Views into a reused buffer: consume before next."""
    A = assignments(w)
    buf = np.zeros((BATCH, m), dtype=np.int8)
    fill = 0
    for pos in itertools.combinations(range(1, m), w - 1):
        if fill + len(A) > BATCH:
            yield buf[:fill]
            fill = 0
        block = buf[fill:fill + len(A)]
        block[:] = 0
        block[:, (0,) + pos] = A
        fill += len(A)
    if fill:
        yield buf[:fill]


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

    # price the full requested box, assert the shrink arithmetic
    def box_count(m, w):
        return comb(m - 1, w - 1) * (4 ** w - 2 ** w)
    full = sum(box_count(m, w) for m in CORE_DEGREES
               for w in range(1, 8))
    core = sum(box_count(m, w) for m in CORE_DEGREES
               for w in CORE_WEIGHTS)
    assert full == 583944496 and core == 79488304, (full, core)
    print(f'price full_deg13_18_w_le7={full} core_w_le6={core} '
          f'optional_w7_deg13={box_count(13, 7)} '
          f'optional_w7_deg14={box_count(14, 7)} '
          f'w7_deg15_18_unsearched='
          f'{sum(box_count(m, 7) for m in (15, 16, 17, 18))}',
          flush=True)

    # base: D0 + orbit + D14 + crack20, span 5/6, span={c5+c6=0}
    sl = Slice(T)
    assert sl.ker_dim == 6
    assert sl.export.get('isoUsed') == 1, sl.export.get('isoUsed')
    assert verify_hit(CRACK20_U, CRACK20_V), 'crack20 u/v division'
    extras_local, extras_kernel = [], []
    for u_extra, coords in ((D14_U, D14_COORDS),
                            (CRACK20_U, CRACK20_COORDS)):
        local, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u_extra]))
        assert kernel == coords, (u_extra, kernel)
        extras_local.append(local)
        extras_kernel.append(kernel)
    base_local = [sl.d0_local] + sl.orbit_local + extras_local
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + extras_kernel
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == 5, span
    assert all(gap(c) == 0 for c in base_kernel), base_kernel
    print(f't={T} kerDim=6 base_span=5/6 span_eq_c5plusc6eq0=1 '
          f'base_coords={base_kernel} isoUsed=1 '
          f'kerDimUpper={sl.export.get("kerDimUpper")}', flush=True)

    # self-test 1: root screen vs brute force, random in-box rows
    primes_small = [101, 103, 107]
    for m, w in ((13, 6), (18, 6), (13, 7)):
        batch = next(gen_batches(m, w))
        rows = batch[rng.choice(len(batch), size=60, replace=False)]
        surv = root_screen(m, rows, primes_small)
        brute = {tuple(map(int, r)) for r in rows
                 if brute_pass(r, primes_small)}
        assert {tuple(map(int, r)) for r in surv} == brute, (m, w)
    # self-test 2: known hits survive full root + norm screens
    for u_known in (D14_U, CRACK20_U):
        row = np.array([u_known[:-1]], dtype=np.int8)
        assert len(root_screen(len(u_known) - 1, row)) == 1, u_known
        assert len(norm_screen(row)) == 1, u_known
    # self-test 3: batch determinant vs exact norm, random in-box
    for m in (13, 18):
        batch = next(gen_batches(m, 6))
        rows = batch[rng.choice(len(batch), size=25, replace=False)]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    # mutation control (crack19 regression, at t17)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test root_screen_vs_brute=1 known_hits_survive=1 '
          'batch_det_vs_exact_norm=1 mutation_f_plus_2y_norm683=1 '
          f'root_primes={ROOT_PRIMES} norm_primes={NORM_PRIMES} '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    stages = [(m, w, False) for m in CORE_DEGREES
              for w in CORE_WEIGHTS] + \
             [(m, w, True) for (m, w) in OPTIONAL]
    search_t0 = time.time()
    for m, w, optional in stages:
        expect = box_count(m, w)
        if optional and tot['tested']:
            rate = tot['tested'] / max(time.time() - search_t0, 1e-9)
            proj = (time.time() - t0) + expect / rate
            if proj > TIME_BUDGET:
                deferred.append((m, w))
                print(f'  DEFER m={m} w={w} count={expect} '
                      f'projected_elapsed={proj:.0f}s '
                      f'budget={TIME_BUDGET:.0f}s', flush=True)
                continue
        seen = 0
        surv_parts = []
        for batch in gen_batches(m, w):
            seen += len(batch)
            surv = root_screen(m, batch)
            if len(surv):
                surv_parts.append(surv)
        assert seen == expect, (m, w, seen, expect)
        executed.append((m, w))
        coeffs = (np.concatenate(surv_parts) if surv_parts
                  else np.empty((0, m), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = norm_screen(coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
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
                # are 0 (c5+c6=0, cannot raise); assert directly.
                fac = factor_list(up.as_expr())[1]
                if all(e % 2 == 0 for _, e in fac):
                    _, kernel = sl.coords_of_beta(
                        sl.beta_of_u([Fraction(c) for c in u]))
                    assert kernel is None or gap(kernel) == 0, \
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
                g = None if kernel is None else gap(kernel)
                if kernel is not None:
                    assert (g == 1) == (new_span == 6), \
                        (u, kernel, new_span)
                hit = (u, v, kernel, g, new_span)
                hits.append(hit)
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit t={T} m={m} w={w} u={u} v={v} '
                      f'kernel_coords={kernel} c5plusc6={g} '
                      f'new_span={new_span}/6', flush=True)
        print(f'  m={m} w={w} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    w7_done = [m for (m, w) in executed if w == 7]
    print(f'RESULT crack25 c19_deg13_18_sparse_abs2_present=1 '
          f'full_box={full} tested={tot["tested"]} '
          f'core_w_le6_deg13_18=1 '
          f'w7_degrees_done={w7_done} '
          f'deferred={deferred} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'c5plusc6eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=5/6 combined_span={combined}/6 '
          f'kill_executed_box_as_producer={1 if not raising else 0} '
          f'isoUsed=1 kerDimUpper={sl.export.get("kerDimUpper")} '
          f'certify=0 delta_paid=0 closes=0', flush=True)
    print('Friction footer: full requested box priced at '
          '583,944,496 (weight 7 = 504,456,192 of it) does not '
          'fit a 300s light slot at the crack23 screen rate, so '
          'the shrink is pre-registered in the docstring (core '
          'w<=6 all degrees + time-guarded w7 deg13/14) and any '
          'deferral is named in RESULT, never silently dropped '
          '-- rule: price first, shrink explicitly, state the '
          'unsearched remainder (w7 deg15..18, w>=8, |c|>=3 at '
          'w>=4, dense quaternary).  Box is disjoint from '
          'crack19/21/22 ternary by the |c|=2 condition and '
          'genuinely new at w>=4 (w<=3 overlaps crack20); exact '
          'division + u/v/coords remain the certificate, not '
          'the search label.  Exact-norm passers in sparse '
          'boxes are dominated by perfect squares u=g^2 whose '
          'norm is a square for free -- classify and assert '
          'their c5+c6=0 directly (crack23 friction).  Even a '
          'c5+c6=1 hit is not quotable as a cond2 row until '
          'iso discharge (isoUsed=1) plus saturation/Coleman/'
          'delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
