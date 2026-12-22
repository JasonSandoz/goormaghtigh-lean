#!/usr/bin/env python3
"""Moonshot crack31: t17 w7 deg13 |c|=2-present, closing x4=1 box.

Filename: assigned crack30.py but it already existed at launch,
so per slot instruction this slot is drafts/crack31.py.

Context (crack29 result, 2026-12-21): H2 open. At t17 known
classes D0 + orbit D3/D11/D31/D33 + crack21 dense-ternary deg16
hit u=[1,0,-1,0,1,0,-1,0,1,1,-1,-1,1,1,-1,-1,1], coords
[1,1,0,0,1], span rank 4 of kerDim 5 in computed
(GRH-conditional-ambient, isoUsed=2, kerDimUpper=7) 2-Selmer
kernel, span={x:x4=0}; enlarged-Gamma cond2 not vacuous
(|pi2|=16<|im sigma|=32, 16 exclusions). Missing generator <=>
any rational divisor class with kernel coords x4=1 (span 5/5,
still iso-gated). Dead: deg<=4, ternary deg5..16 (crack19/21),
sparse w<=3 |c|<=3 + w4 ternary (crack20), quaternary w4..6
deg13..16 some |c|=2 (crack23), |c|=3-present w4..6 deg13..16
(crack26/28/29; w<=6 |c|<=3 sparse deg13..16 closed).

Priced box + shrink, stated: natural next quaternary cell w7,
coeffs {-2..2}, >=1 |c|=2, deg13..16 =
sum C(m-1,6)*(4^7-2^7)=(924+1716+3003+5005)*16256=173,093,888
(crack26), ~125-200s at realised 0.87-1.38M/s, no >=2x
contention margin under 300s (crack23/28 timeout=no RESULT).
SHRINK: complete deg13 cell only, C(12,6)*16256=924*16256=
15,020,544 (8.7% of w7 deg13..16), ~11-17s, >17x margin.
Exact box: t=17 only, monic u deg13, c_0..c_12 in
{-2,-1,0,1,2}, c_0!=0 (D0 component else), w=#{c_i!=0}=7,
>=1 |c_i|=2. Disjoint from crack20/21/23/26/28/29 by
(w=7, some-|c|=2, no |c|=3). Unsearched after, plainly: w7
deg14..16 some |c|=2 (158,073,344), w>=8 |c|=2, w>=7 some
|c|=3, |c|>=4, deg17..18 (m>g), dense quaternary/septenary.
Absence proves nothing beyond this box.

Method (crack26/28/29 verbatim): (1) simple-bad-root screen,
24 primes 5..101 (separable u|v^2-f_17 => no simple bad root
mod p; multiple bad roots allowed, no hit lost); assignment
matrix 16256x7 int32 preconverted, support positions only.
(2) Norm screen QR-or-0, crack19 batch determinant, primes
101..149. (3) Exact norm+square, separability (u=g^2: delta
x4=0 asserted; other ramified separate), crack19
reconstruct_v_exact (PARI per factor, stdin closed), own exact
u|v^2-f_17 verification. (4) mumford_gap.Slice/orbit_coords vs
base D0+orbit+crack21 (span 4/5 asserted, base x4=0, crack21
coords [1,1,0,0,1] recomputed); raises iff coords[3]=1 <=>
span 5/5 asserted. Hits printed u+v+coords.

Self-tests: sparse screen vs brute force (101,103,107, deg13);
crack21 survives full root+norm screens; batch det vs exact
norm in-box; mutation f_17+2y at Phi_11 norm 683 nonsquare;
count vs closed form.

Kill (pre-registered): no x4=1 hit kills w7 deg13 |c|=2-present
as producer; span 4/5, exclusions 16; next w7 deg14..16
repriced/split, w>=8, |c|>=3 w>=7, deg17..18, iso Route A
(owed regardless), q-halving s=5 enlarged Gamma. Raising hit
still owes iso discharge, J(Q)(x)Q independence, saturation,
Coleman logs, delta_class, Lean bridge.

Ceilings: finite statement vs exported sigma/computed (fake)
kernel only; GRH ambient certify=0, delta_class owed;
isoUsed=2/kerDimUpper=7 gate; omittedModelBadPrimes=[]; q not
computed, no Y fabricated; Stage-1/not true-Ann; delta_paid=0,
closes=0 either way. Light: numpy+exact arithmetic, PARI only
in reconstruct_v_exact on passers. No git/Lean/GHA/heavy CAS.

Result 2026-12-21 (EXIT:0, 17.0s): NO HIT. 15,020,544 tested,
root_survivors=1487, norm_survivors=3, exact_norm_pass=0,
hits=0, x4eq1_hits=0, ramified_square=0, ramified_other=0.
Span stays 4/5={x4=0}, exclusions 16. Kill met: w7 deg13
|c|=2-present does not produce missing t17 generator. Next:
w7 deg14..16 some |c|=2 (158,073,344; at realised ~0.88M/s
~180s whole, split by deg for margin), w>=8, |c|>=3 w>=7,
deg17..18, iso Route A, q-halving s=5. delta_paid=0, closes=0.

RESULT crack31 t17_deg13_w7_at_least_one_abs2=1 tested=15020544 root_survivors=1487 norm_survivors=3 exact_norm_pass=0 hits=0 x4eq1_hits=0 ramified_square=0 ramified_other=0 base_span=4/5 combined_span=4/5 kill_box_as_producer=1 isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0 EXIT:0

Friction footer: crack30.py already existed at launch, slot
moved to crack31.py per instruction; w7 deg13..16 some-|c|=2
173,093,888 shrunk to complete deg13 cell 15,020,544 for
contention margin under 300s (timeout=no RESULT precedent),
w7 deg14..16 158,073,344 stated unsearched; crack26/28/29
sparse int32 screen reused verbatim; box disjoint from
crack20/21/23/26/28/29 by (w=7, some-|c|=2, no |c|=3),
absence proves nothing beyond box, x4=1 hit not quotable
cond2 until iso discharge (isoUsed=2)+saturation/Coleman/
delta_class -- state coords + exact box.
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
CELLS = [(13, 7)]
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
    """(4^w-2^w, w) int8: coeffs in {-2,-1,1,2}, >=1 |c|=2."""
    idx = np.arange(4 ** w, dtype=np.int64)
    out = np.empty((len(idx), w), dtype=np.int8)
    vals = np.array([-2, -1, 1, 2], dtype=np.int8)
    for i in range(w):
        out[:, i] = vals[idx % 4]
        idx //= 4
    out = out[(np.abs(out) == 2).any(axis=1)]
    assert len(out) == 4 ** w - 2 ** w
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

    assign = {w: assignments(w) for w in (7,)}
    assign32 = {w: a.astype(np.int32) for w, a in assign.items()}

    # self-test 1: sparse root screen vs brute force
    primes_small = [101, 103, 107]
    for m in (13,):
        w = 7
        positions = (0, 2, 4, 6, 8, 10, m - 1)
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
    ramified_square_us = []
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    for (m, w) in CELLS:
        expect = comb(m - 1, w - 1) * (4 ** w - 2 ** w)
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
                    ramified_square_us.append(u)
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
    for u in ramified_square_us:
        print(f'    ramified_square t={T} u={u} '
              f'x4=0_asserted=1 delta_trivial=1')
    combined = oc.f2_rank(
        base_kernel + [h[2] for h in hits if h[2] is not None])
    print(f'RESULT crack31 t17_deg13_w7_'
          f'at_least_one_abs2=1 tested={tot["tested"]} '
          f'root_survivors={tot["root"]} norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'x4eq1_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f'base_span=4/5 combined_span={combined}/5 '
          f'kill_box_as_producer={1 if not raising else 0} '
          f'isoUsed=2 kerDimUpper=7 certify=0 delta_paid=0 closes=0')
    print('Friction footer: crack30.py already existed at '
          'launch, slot moved to crack31.py per instruction; '
          'w7 deg13..16 some-|c|=2 173,093,888 shrunk to '
          'complete deg13 cell 15,020,544 for contention '
          'margin under 300s (timeout=no RESULT precedent), '
          'w7 deg14..16 158,073,344 stated unsearched; '
          'crack26/28/29 sparse int32 screen reused verbatim; '
          'box disjoint from crack20/21/23/26/28/29 by '
          '(w=7, some-|c|=2, no |c|=3), absence proves '
          'nothing beyond box, x4=1 hit not quotable cond2 '
          'until iso discharge (isoUsed=2)+saturation/'
          'Coleman/delta_class -- state coords + exact box.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
