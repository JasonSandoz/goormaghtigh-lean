#!/usr/bin/env python3
"""Moonshot crack23: sparse-quaternary Mumford u deg 13..16 at t17,
scored on x4 = 1 (the missing span direction).

Context (drafts/swarm108_t17_enlarged_feasibility.md, 2026-12-21):
H2 open.  At t17 the known rational divisor classes (D0, orbit
D3/D11/D31/D33, crack21 dense-ternary deg-16 hit
u=[1,0,-1,0,1,0,-1,0,1,1,-1,-1,1,1,-1,-1,1], coords [1,1,0,0,1])
span rank 4 of kerDim 5 in the computed (GRH-conditional-ambient,
isoUsed=2, kerDimUpper=7) 2-Selmer kernel, and span = {x : x4 = 0}
exactly (x4 = 4th coordinate, index 3).  Enlarged-Gamma cond2 is
not vacuous: |pi2| = 16 < |im sigma| = 32, 16 exclusions left.
Exactly one more independent generator is missing, equivalently
any rational divisor class whose kernel coords have x4 = 1; that
hit would make span 5/5 (still iso-gated before any cond2 row may
be quoted, swarm108 sec.2.2).  Searched and dead at t17: deg<=4
boxes (mumford_gap), ternary deg 5..12 (crack19), sparse
trinomial/quadrinomial + sparse-ternary weight-4 to genus
(crack20), dense ternary deg 13..16 (crack21, produced the 4th
direction).  Cheapest unsearched box per swarm108 sec.3: sparse
quaternary u deg 13..16 scored on x4 = 1.  This script is that
slot, executed light.

Search space, exact and exhaustive within the box: t = 17 only,
monic u, deg m in 13..16 (m <= g = 16), lower coeffs
c_0..c_{m-1} in {-2,-1,0,1,2}, c_0 != 0 (c_0 = 0 is a D0
component, already counted), weight w = #{i : c_i != 0} in
{4,5,6}, and at least one |c_i| = 2.  The last two conditions
make the box disjoint from crack20 (w <= 3 with |c| <= 3, plus
w = 4 ternary) and crack21 (ternary, any weight, deg 13..16):
every candidate here is genuinely new territory.  Candidate
count sum_m sum_w C(m-1,w-1)*(4^w - 2^w) = 32,428,080,
asserted in-run per (m,w).  Unsearched after this slot,
stated plainly: w >= 7 with |c| = 2 present, |c| >= 3 at w >= 4,
deg 17..18 (non-reduced, m > g), dense quaternary.  Absence in
this box proves nothing beyond the box.

Method (crack21 machinery, sparse generation instead of MITM):
(1) Simple-bad-root screen, 24 primes 5..101 (valid at any odd
prime; small primes because direct evaluation costs ~#bad
residues, unlike crack21's MITM bitsets): if separable u
divides v^2 - f_17 over Q then u mod p has no simple root r with
f_17(r) a nonzero non-residue mod p (Hensel lift; v(alpha) in
Z_p; plain root avoidance u(r) != 0 is NOT valid since v need
not have integer coeffs -- multiple bad roots are allowed by
the screen, a superset allowance, no hit lost).  Candidates are
generated in numpy batches by (position set, coefficient
assignment) and screened chunkwise, int32, memory-light.
(2) Norm screen: Norm(f_17 mod u) must be a rational square,
hence QR-or-0 mod p; crack19 batch determinant, primes
101..149.  (3) Exact Norm + square test, separability,
crack19.reconstruct_v_exact (PARI nfeltissquare + nfbasistoalg
per factor, CRT, function-wrapped, stdin closed), then own
exact-division verification u | v^2 - f_17 over Q.  (4) Scoring
via mumford_gap.Slice / orbit_coords against base
D0 + orbit + crack21 hit (span asserted 4/5, every base coord
x4 = 0, crack21 coords recomputed [1,1,0,0,1] and its u/v exact
division re-verified); a hit raises iff coords[3] = 1, asserted
equivalent to span 5/5 whenever kernel coords exist.

Calibration / self-tests: root screen vs brute-force simple-root
condition on random in-box rows (primes 101,103,107); crack21
hit u (outside the box: dense ternary) must survive the full
24-prime root screen and the norm screen; batch determinant vs
exact norm on random in-box rows deg 13..16; mutation f_17 + 2y
at u = Phi_11 exact norm 683 nonsquare (crack19 regression);
per-(m,w) generated count asserted against the closed form.

Kill criterion (pre-registered): no hit with x4 = 1 in this box
kills sparse-quaternary weight 4..6 deg 13..16 as the producer
of the missing t17 generator (absence proves nothing about the
unsearched spaces listed above); span stays 4/5, exclusions
stay 16, next producers are iso Route A t17 (owed regardless)
and/or a repriced wider box / q-halving fallback per swarm108
sec.3.  A raising hit still owes: iso discharge (isoUsed=2 ->
exact rows, kerDim re-earned) before any cond2 row is quotable,
independence in J(Q) (x) Q beyond delta-coords, saturation,
Coleman true-annihilator logs, delta_class, Lean bridge row.

Ceilings, whole: finite statement relative to the exported
sigma / computed (fake) Selmer kernel only.  GRH-conditional
ambient (certifyResult = 0, delta_class owed; if true Selmer
exceeds the computed kernel, span fullness there gives neither
rank equality nor cond2), isoUsed = 2 / kerDimUpper = 7 gate,
omittedModelBadPrimes = [].  q not computed; no Y exists and
none may be fabricated.  Stage-1 / not true-Ann.  Nothing here
closes t17 or H2; delta_paid = 0, closes = 0 either way.
Light only: numpy + exact integer/Fraction arithmetic; PARI
only inside crack19.reconstruct_v_exact on exact-norm passers.
No git, no Lean, no heavy CAS, no nfhilbert, no GHA.

Result 2026-12-21 (EXIT:0, 43.2s; first attempt with root
primes 101..191 and full derivative evaluation timed out
EXIT:124 at the 290s cap under memory/CPU contention and
produced no result -- superseded by the small-prime screen
above, same box): NO HIT.  32,428,080 candidates tested,
3,503 root-screen survivors, 51 norm-screen survivors, 50
exact-norm passers -- all 50 are perfect squares u = g^2
(g trinomial deg 7 at m=14, deg 8 at m=16; norm automatically
a square, rev(u) a square so delta coords 0 / x4 = 0, asserted
in-run; non-separable, not Mumford, cannot raise) -- and 1
separable norm survivor (m=15, w=6) with nonsquare exact norm.
hits=0, x4eq1_hits=0, span stays 4/5 = {x4=0}, exclusions
stay 16.  Kill criterion met: sparse-quaternary weight 4..6
deg 13..16 does not produce the missing t17 generator.
Next producers per swarm108 sec.3: iso Route A t17 (owed
regardless), then a repriced wider box (w>=7 with |c|=2,
|c|>=3 at w>=4, dense quaternary) or the q-halving fallback
at s=5 with enlarged Gamma (16 exclusions), iso-gated either
way.  delta_paid=0, closes=0.

RESULT crack23 t17_deg13_16_sparse_quaternary_w4_6_at_least_one_abs2=1 tested=32428080 root_survivors=3503 norm_survivors=51 exact_norm_pass=50 hits=0 x4eq1_hits=0 ramified_square=50 ramified_other=0 base_span=4/5 combined_span=4/5 kill_box_as_producer=1 isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: (i) Direct-evaluation root screens must use
small primes (cost ~#bad residues per prime) and evaluate the
derivative only on root rows; copying crack21's 101..191 prime
list (priced for MITM bitsets) into a direct screen cost the
first run its whole 290s cap, and unbuffered output (-u) is
mandatory so a timeout still leaves a progress trail.  (ii)
Exact-norm passers in sparse boxes are dominated by perfect
squares u=g^2 (50/51 norm survivors here), whose norm is a
square for free -- classify non-separable passers (square vs
other) and assert their delta x4 directly instead of reporting
an opaque ramified count, since a non-square ramified u could
in principle carry a divisor class.  (iii) Box is disjoint
from crack20/crack21 by construction (w in 4..6 and some
|c|=2), so no sibling-space novelty cross-check is owed;
absence proves nothing about w>=7 with |c|=2, |c|>=3 at w>=4,
deg 17..18, or dense quaternary u, and even an x4=1 hit would
not be quotable as a cond2 row until iso Route A discharge
(isoUsed=2) plus saturation/Coleman/delta_class -- rule: every
span claim states coords and the exact box, per swarm108.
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
DEGREES = [13, 14, 15, 16]
WEIGHTS = [4, 5, 6]
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
CRACK21_U = [1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1, 1, 1, -1, -1, 1]
CRACK21_V = [3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2, -2, -4]
CRACK21_COORDS = [1, 1, 0, 0, 1]
BATCH = 131072
CHUNK = 32768


def f_mod(t, r, p):
    return (4 * sum(pow(r, i, p) for i in range(2 * t)) - 3) % p


def bad_residues(t, p):
    return [r for r in range(p)
            if (fv := f_mod(t, r, p)) != 0
            and pow(fv, (p - 1) // 2, p) != 1]


# per (m, p): (bad, powmat (m+1,K) int32, dpowmat (m+1,K) int32)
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


def assignments(w):
    """(4^w - 2^w, w) int8: coeffs in {-2,-1,1,2}, >=1 with |c|=2."""
    idx = np.arange(4 ** w, dtype=np.int64)
    out = np.empty((len(idx), w), dtype=np.int8)
    vals = np.array([-2, -1, 1, 2], dtype=np.int8)
    for i in range(w):
        out[:, i] = vals[idx % 4]
        idx //= 4
    out = out[(np.abs(out) == 2).any(axis=1)]
    assert len(out) == 4 ** w - 2 ** w
    return out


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

    # base: D0 + orbit + crack21, span asserted 4/5, span={x4=0}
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
          f'kerDimUpper={sl.export.get("kerDimUpper")}')

    # self-test 1: root screen vs brute force, random in-box rows
    primes_small = [101, 103, 107]
    for m in DEGREES:
        rows = []
        for w in WEIGHTS:
            for batch in gen_batches(m, w):
                rows.append(batch[rng.choice(len(batch), size=40,
                                             replace=False)])
                break
        rows = np.concatenate(rows)
        surv = root_screen(m, rows, primes_small)
        brute = {tuple(map(int, r)) for r in rows
                 if brute_pass(r, primes_small)}
        assert {tuple(map(int, r)) for r in surv} == brute, m
    # self-test 2: crack21 hit survives full root + norm screens
    c21_row = np.array([CRACK21_U[:-1]], dtype=np.int8)
    assert len(root_screen(16, c21_row)) == 1, 'crack21 root screen'
    assert len(norm_screen(c21_row)) == 1, 'crack21 norm screen'
    # self-test 3: batch determinant vs exact norm, random in-box
    for m in DEGREES:
        batch = next(gen_batches(m, 6))
        rows = batch[rng.choice(len(batch), size=25, replace=False)]
        for p in (101, 103):
            got = crack19.batch_norm_mod_p(T, rows.astype(np.int64), p)
            for row, g in zip(rows, got):
                u = list(map(int, row)) + [1]
                exact = norm_in_algebra(remainder_mod_monic(T, u), u) % p
                assert int(g) == exact, (m, p, u, g, exact)
    # mutation control (crack19 regression)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(T, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test root_screen_vs_brute=1 crack21_survives_screens=1 '
          'batch_det_vs_exact_norm=1 mutation_f_plus_2y_norm683=1 '
          f'root_primes={ROOT_PRIMES} norm_primes={NORM_PRIMES} '
          f'elapsed={time.time() - t0:.1f}s')

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    for m in DEGREES:
        m_tested = m_root = m_norm = m_hits = 0
        for w in WEIGHTS:
            expect = comb(m - 1, w - 1) * (4 ** w - 2 ** w)
            seen = 0
            surv_parts = []
            for batch in gen_batches(m, w):
                seen += len(batch)
                surv = root_screen(m, batch)
                if len(surv):
                    surv_parts.append(surv)
            assert seen == expect, (m, w, seen, expect)
            coeffs = (np.concatenate(surv_parts) if surv_parts
                      else np.empty((0, m), dtype=np.int8))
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
                    # non-separable: not Mumford.  Classify: a
                    # perfect square u = g^2 has rev(u) a square,
                    # so delta coords are 0 (x4 = 0, cannot raise);
                    # assert that directly rather than assuming it.
                    fac = factor_list(up.as_expr())[1]
                    if all(e % 2 == 0 for _, e in fac):
                        _, kernel = sl.coords_of_beta(
                            sl.beta_of_u([Fraction(c) for c in u]))
                        assert kernel is None or kernel[3] == 0, \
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
                    x4 = None if kernel is None else kernel[3]
                    if kernel is not None:
                        assert (x4 == 1) == (new_span == 5), \
                            (u, kernel, new_span)
                    hit = (u, v, kernel, x4, new_span)
                    hits.append(hit)
                    m_hits += 1
                    if x4 == 1:
                        raising.append(hit)
            print(f'  m={m} w={w} tested={seen} '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)
        tot['tested'] += m_tested
        tot['root'] += m_root
        tot['norm'] += m_norm
        print(f'  m={m} tested={m_tested} root_survivors={m_root} '
              f'norm_survivors={m_norm} hits={m_hits} '
              f'elapsed={time.time() - t0:.1f}s')

    for u, v, kernel, x4, new_span in hits:
        print(f'    hit t={T} u={u} v={v} kernel_coords={kernel} '
              f'x4={x4} new_span={new_span}/5')
    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack23 t17_deg13_16_sparse_quaternary_w4_6_'
          f'at_least_one_abs2=1 tested={tot["tested"]} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'x4eq1_hits={len(raising)} ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=4/5 combined_span={combined}/5 '
          f'kill_box_as_producer={1 if not raising else 0} '
          f'isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0')
    print('Friction footer: box is disjoint from crack20/crack21 by '
          'construction (w in 4..6 and some |c|=2), so no sibling-'
          'space novelty cross-check is owed for a hit, but exact '
          'division + coords remain the certificate, not the search '
          'label; absence proves nothing about w>=7 with |c|=2, '
          '|c|>=3 at w>=4, deg 17..18, or dense quaternary u, and '
          'even an x4=1 hit is not quotable as a cond2 row until '
          'iso Route A discharge (isoUsed=2) plus saturation/'
          'Coleman/delta_class -- rule: every span claim states '
          'coords and the exact box, per swarm108 friction footer.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
