#!/usr/bin/env python3
"""Moonshot crack34: C19 coeff-2 Mumford u deg10..12 weight exactly 10.

Context (2026-12-21): H2 open.  C19 span 5/6 is the remaining
gap-1 slice, missing functional c5+c6=1 (indices 4,5,
isoUsed=1, kerDimUpper=7, GRH labels whole) in the computed
GRH-conditional-ambient 2-Selmer kernel.  Dead: crack30 C19
monic Mumford u deg5..12 w5..8 coeffs -2..2 with at least one
|c|=2 (no hit); crack32 deg9..12 w9 coeff-2 (57,559,040
tested, 0 hits, 1.13M/s, 54.5s); crack33 deg5..12 w5..6
|3|-present.  This box is crack32's friction next cell: C19
only, monic u deg m=10..12, weight w=10 exactly (w<=m forces
m>=10), lower coeffs in {-2,-1,0,1,2}, c_0!=0, at least one
|c_i|=2.  Disjoint from crack30/32 by w=10, from ternary by
some |2|, from crack33 by |c|<=2 (and w).  Count
sum_m C(m-1,9)*(4^10-2^10) = (1+10+55)*1,047,552
= 69,138,432 (m10: 1,047,552; m11: 10,475,520;
m12: 57,615,360), asserted per (m,w) cell vs closed form.
Priced ~61s at crack32's 1.13M/s.

Method: crack32/crack30 machinery verbatim, C19-specialised.
(1) simple-bad-root screen, primes 5..101, sparse support-only
evaluation: if separable u | v^2-f_19 over Q, u mod p has no
simple root r with f_19(r) a nonzero non-residue (multiple bad
roots allowed; plain root avoidance invalid, v may have
denominators).  (2) Norm-QR screen primes 101..149 (crack19
batch determinant).  (3) Exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u | v^2-f_19
asserted for every hit.  (4) Scoring vs base D0+orbit+D14+
crack20 hit (coords [1,1,1,1,1,1]); base span 5/6 and span
functional c5+c6=0 on all base coords asserted, raising iff
c5+c6=1; every hit printed u+v+coords (non-raising too).

Self-tests: sparse screen vs brute simple-root condition on
random in-box rows; known C19 hits survive root+norm screens
(D14, crack20, crack25 u); batch determinant vs exact norm
random in-box rows; mutation f_19+2y at Phi_11 norm 13573979
nonsquare; per-cell generated count asserted vs closed form.

Kill criterion (pre-registered): no raising hit kills
deg10..12 w10 coeff-2 as producer of the missing C19
generator; absence proves nothing about w>=11, |c|>=3,
deg13..g remainders, or dense quaternary.  A hit (raising or
not) still owes iso discharge (isoUsed=1) before any cond2
row, independence in J(Q)(x)Q, saturation, Coleman
true-annihilator, delta_class.  Ceilings either way:
delta_paid=0 closes=0, GRH labels whole.  Light only: numpy +
exact arithmetic; PARI only inside reconstruct_v_exact on
exact-norm passers.  No git/Lean/GHA/heavy CAS.
timeout<=300 python3 -u.

Result 2026-12-21 (EXIT:0, 85.5s): KILL, no hit at all.
tested=69,138,432 (all deg10..12 w10 cells, deferred=[]),
root_survivors=7,845, norm_survivors=17, exact_norm_pass=5,
hits=0, raising_hits=0, ramified_square=0, ramified_other=5
(all 5 exact-norm passers nonseparable, not all-even factor
exponents, classified ramified_other as in crack30/32).
C19 span stays 5/6, c5+c6=1 still missing; deg10..12 w10
coeff-2 killed as producer of the missing generator.
delta_paid=0 closes=0, GRH labels whole.

RESULT crack34 C19_deg10_12_w10_abs2_present=1 executed=[(19, 10)]
deferred=[] tested=69138432 root_survivors=7845
norm_survivors=17 exact_norm_pass=5 hits=0 raising_hits=0
ramified_square=0 ramified_other=5 t19_span=5/6->5/6
kill_executed_box_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: rate 0.85M/s, below crack32's 1.13M/s --
per-position-set assignment matrix grows as 4^w-2^w rows
(w10: 1,047,552), so count-only pricing underestimates as w
rises.  Next disjoint cells w11 deg11..12 coeff-2
(50,307,072) and w12 deg12 coeff-2 (16,773,120) must chunk
assignments() before running: w11 is 4,192,256 rows/set and
w12 a single 16,773,120-row set (~0.8GB as int32 before
matmul copies), a memory/rate cliff, not a cheap cell.
Chunk first, re-price from a chunked w11 m11 probe, then
|c|=3-present w>=7, before deg13..g remainders.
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

DEGREES = list(range(10, 13))
WEIGHTS = [10]
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
# (u, v, coords) base extras / calibration hits
D14 = (crack19.D14_U, None, [1, 1, 0, 1, 0, 0])
CRACK20 = ([-1, 0, 0, 0, 0, 0, -1, 1],
           [-29, -24, -18, -14, -10, -8, -34], [1, 1, 1, 1, 1, 1])
C25 = ([-1, -1, -1, -1, -1, -1, -2, 0, 0, 0, 0, 0, 0, 1],
       [-3, -4, -4, -4, -4, -6, -8, -6, -6, -4, -4, -4, -2],
       [1, 1, 1, 1, 0, 0])
SLICES = {
    19: dict(ker=6, span=5, iso=1, upper=7, extras=[D14, CRACK20],
             calib=[D14, CRACK20, C25],
             gap=lambda k: (k[4] + k[5]) % 2, gap_name='c5plusc6'),
}


def box_count(m, w):
    return comb(m - 1, w - 1) * (4 ** w - 2 ** w) if w <= m else 0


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


_ASSIGN = {}


def assignments(w):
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


def sparse_survivors(t, m, w):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A32 = assignments(w).astype(np.int32)
    A8 = assignments(w)
    mats = [(p,) + screen_mats(t, m, p) for p in ROOT_PRIMES]
    for pos in itertools.combinations(range(1, m), w - 1):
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


def root_screen_rows(t, m, coeffs):
    """Dense-row root screen (calibration rows only)."""
    part = coeffs
    for p in ROOT_PRIMES:
        if len(part) == 0:
            break
        powm, dpowm = screen_mats(t, m, p)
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


def brute_pass(t, row, primes):
    m = len(row)
    u = list(map(int, row)) + [1]
    for p in primes:
        has_bad = has_mult = False
        for r in bad_residues(t, p):
            if sum(c * pow(r, i, p) for i, c in enumerate(u)) % p == 0:
                has_bad = True
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(u) if i) % p == 0:
                    has_mult = True
        if has_bad and not has_mult:
            return False
    return True


def norm_screen(t, coeffs):
    for p in NORM_PRIMES:
        if len(coeffs) == 0:
            break
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 16384):
            part = coeffs[s:s + 16384].astype(np.int64)
            keep[s:s + 16384] = crack19.qr_mask(
                crack19.batch_norm_mod_p(t, part, p), p)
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


def verify_hit(t, u, v):
    f = f_coeffs(t)
    sq = [Fraction(0)] * (2 * len(v) - 1)
    for i, a in enumerate(v):
        for j, b in enumerate(v):
            sq[i + j] += Fraction(a) * Fraction(b)
    diff = sq + [Fraction(0)] * max(0, len(f) - len(sq))
    for i, c in enumerate(f):
        diff[i] -= c
    return all(x == 0 for x in poly_mod_monic(diff, u))


def build_base(t):
    cfg = SLICES[t]
    sl = Slice(t)
    assert sl.ker_dim == cfg['ker'], (t, sl.ker_dim)
    assert sl.export.get('isoUsed') == cfg['iso'], (t, sl.export)
    assert sl.export.get('kerDimUpper') == cfg['upper'], (t, sl.export)
    extras_local, extras_kernel = [], []
    for u, v, coords in cfg['extras']:
        if v is not None:
            assert verify_hit(t, u, v), (t, u)
        local, kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(c) for c in u]))
        assert kernel == coords, (t, u, kernel)
        extras_local.append(local)
        extras_kernel.append(kernel)
    base_local = [sl.d0_local] + sl.orbit_local + extras_local
    base_kernel = [sl.d0_coords] + sl.orbit_kernel + extras_kernel
    span = oc.f2_rank(base_kernel)
    assert span == oc.f2_rank(base_local) == cfg['span'], (t, span)
    assert all(cfg['gap'](c) == 0 for c in base_kernel), (t, base_kernel)
    print(f't={t} kerDim={cfg["ker"]} base_span={span}/{cfg["ker"]} '
          f'gap={cfg["gap_name"]} isoUsed={cfg["iso"]} '
          f'kerDimUpper={sl.export.get("kerDimUpper")} '
          f'base_coords={base_kernel}', flush=True)
    return sl, base_local, base_kernel


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    assert len(sys.argv) == 1, sys.argv
    per_cell = {m: box_count(m, 10) for m in DEGREES}
    assert per_cell == {10: 1047552, 11: 10475520,
                        12: 57615360}, per_cell
    total_box = sum(per_cell.values())
    assert total_box == 69138432, total_box
    print(f'price C19 deg10_12_w10 per_m={per_cell} total={total_box}',
          flush=True)
    cells = [(19, 10)]
    bases = {19: build_base(19)}

    # self-tests
    for t in bases:
        for u, v, coords in SLICES[t]['calib']:
            if v is not None:
                assert verify_hit(t, u, v), (t, u)
            row = np.array([u[:-1]], dtype=np.int8)
            assert len(root_screen_rows(t, len(u) - 1, row)) == 1, (t, u)
            assert len(norm_screen(t, row)) == 1, (t, u)
        for m, w in ((10, 10), (12, 10)):
            A8 = assignments(w)
            for _ in range(30):
                pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                        replace=False))
                row = np.zeros(m, dtype=np.int8)
                row[[0] + list(pos)] = A8[rng.integers(len(A8))]
                if brute_pass(t, row, ROOT_PRIMES):
                    assert len(root_screen_rows(t, m, row[None, :])) == 1
                else:
                    assert len(root_screen_rows(t, m, row[None, :])) == 0
            rows = np.zeros((25, m), dtype=np.int8)
            for i in range(25):
                pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                        replace=False))
                rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
            for p in (101, 103):
                got = crack19.batch_norm_mod_p(t, rows.astype(np.int64), p)
                for row, g in zip(rows, got):
                    u = list(map(int, row)) + [1]
                    exact = norm_in_algebra(
                        remainder_mod_monic(t, u), u) % p
                    assert int(g) == exact, (t, m, p, u, g, exact)
    u11 = [1] * 11
    w_mut = remainder_mod_monic(19, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 13573979
    assert is_square_int(13573979) is None
    print('self_test known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm13573979=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    rate = None
    for t, w in cells:
        expect = sum(box_count(m, w) for m in DEGREES)
        cfg = SLICES[t]
        sl, base_local, base_kernel = bases[t]
        cell_t0 = time.time()
        cell_tested = 0
        for m in DEGREES:
            if w > m:
                continue
            seen, surv = 0, []
            for tested, rows in sparse_survivors(t, m, w):
                seen += tested
                if len(rows):
                    surv.append(rows)
            assert seen == box_count(m, w), (t, m, w, seen)
            cell_tested += seen
            coeffs = (np.concatenate(surv) if surv
                      else np.empty((0, m), dtype=np.int8))
            root_len = len(coeffs)
            coeffs = norm_screen(t, coeffs)
            tot['tested'] += seen
            tot['root'] += root_len
            tot['norm'] += len(coeffs)
            m_hits = 0
            for row in coeffs:
                u = list(map(int, row)) + [1]
                wpoly = remainder_mod_monic(t, u)
                if all(x == 0 for x in wpoly):
                    ramified.append((t, u))
                    continue
                nrm = norm_in_algebra(wpoly, u)
                if nrm == 0:
                    ramified.append((t, u))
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
                            (t, u, kernel)
                        ramified_square += 1
                    else:
                        ramified.append((t, u))
                    continue
                for v in crack19.reconstruct_v_exact(t, u, wpoly):
                    assert verify_hit(t, u, v), (t, u, v)
                    local, kernel = sl.coords_of_beta(
                        sl.beta_of_u([Fraction(c) for c in u]))
                    new_span = oc.f2_rank(base_local + [local])
                    g = None if kernel is None else cfg['gap'](kernel)
                    if kernel is not None:
                        assert (g == 1) == (new_span == cfg['ker']), \
                            (t, u, kernel, new_span)
                    hit = (t, u, v, kernel, g, new_span)
                    hits.append(hit)
                    m_hits += 1
                    if g == 1:
                        raising.append(hit)
                    print(f'    hit t={t} m={m} w={w} u={u} v={v} '
                          f'kernel_coords={kernel} {cfg["gap_name"]}={g} '
                          f'new_span={new_span}/{cfg["ker"]}', flush=True)
            print(f'  t={t} m={m} w={w} tested={seen} '
                  f'root_survivors={root_len} '
                  f'norm_survivors={len(coeffs)} hits={m_hits} '
                  f'elapsed={time.time() - t0:.1f}s', flush=True)
        assert cell_tested == expect, (t, w, cell_tested, expect)
        executed.append((t, w))
        rate = cell_tested / max(time.time() - cell_t0, 1e-9)
        print(f'  cell t={t} w={w} tested={cell_tested} '
              f'rate={rate:.0f}/s elapsed={time.time() - t0:.1f}s',
              flush=True)

    combined = {}
    for t, (sl, base_local, base_kernel) in bases.items():
        combined[t] = oc.f2_rank(
            base_kernel + [h[3] for h in hits
                           if h[0] == t and h[3] is not None])
    print(f'RESULT crack34 C19_deg10_12_w10_abs2_present=1 '
          f'executed={executed} deferred={deferred} '
          f'tested={tot["tested"]} root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          + ' '.join(f't{t}_span={SLICES[t]["span"]}/'
                     f'{SLICES[t]["ker"]}->{combined[t]}/'
                     f'{SLICES[t]["ker"]}' for t in sorted(bases))
          + f' kill_executed_box_as_producer='
            f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: box disjoint from crack30/32 by '
          'w=10 exactly, from ternary by some |c|=2, from '
          'crack33 by |c|<=2, stated with per-degree counts '
          'asserted vs closed form; perfect-square exact-norm '
          'passers classified with gap asserted 0; u+v+coords '
          'recorded for non-raising hits; any hit still '
          'iso-gated (C19 isoUsed=1, kerDimUpper=7) plus '
          'saturation/Coleman/delta_class; rate fell to '
          '0.85M/s as assignment rows grow as 4^w-2^w, so '
          'chunk assignments() before w11 deg11..12 '
          '(50,307,072; 4,192,256 rows/set) or w12 deg12 '
          '(16,773,120; single ~0.8GB int32 set), re-price '
          'from a chunked probe, then |c|=3-present w>=7, '
          'before deg13..g remainders.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
