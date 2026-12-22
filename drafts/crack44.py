#!/usr/bin/env python3
#!/usr/bin/env python3
"""Moonshot crack44: coeff-3 Mumford u deg13..16 weight5..6 at C19.

Context (2026-12-21): H2 open. C19 span 5/6 is a remaining
gap-1 slice, missing functional c5+c6=1 (indices 4,5,
isoUsed=1, kerDimUpper=7, GRH labels whole) in the computed
GRH-conditional-ambient 2-Selmer kernel. Box: C19 only, monic
u, deg m=13..16, weight w=5..6, lower coeffs in
{-3,-2,-1,0,1,2,3}, c_0!=0, at least one |c_i|=3. Disjoint
from crack33 (deg5..12 w5..6 |3| present) by degree, from
crack40 (deg13..16 w5..6 coeffs -2..2, |2| present, no |3|)
by |3| present, from crack25 (deg13..18 w<=6 |2| present,
coeffs -2..2) by |3| present, ternary/sparse w<=4 by w>=5
and |3|. New territory as briefed.

Price/shrink: count C(m-1,w-1)*(6^w-4^w) per cell:
w5: m13 3,342,240 / m14 4,827,680 / m15 6,758,752 /
m16 9,216,480 (subtotal 24,145,152); w6: m13 33,707,520 /
m14 54,774,720 / m15 85,205,120 / m16 127,807,680
(subtotal 301,495,040); total 325,640,192. At crack33
~1.0M/s / crack40 contended ~0.52M/s this projects
~325-625s, over the 300s cap, so cells run smallest-first
(w5 m13..16, then w6 m13..16), each cell after the first
time-guarded: projected elapsed (elapsed + 1.25*count/rate,
rate=cumulative tested/search-seconds) <=260s else that
cell is DEFERRED and named in RESULT, never silently
dropped. Rerun a deferred cell alone: `crack44.py m w`.

Method (crack33 machinery reused): (1) simple-bad-root
screen primes 5..101, sparse support-only; (2) norm-QR
screen primes 101..149 (crack19 batch determinant);
(3) exact Norm + square test, separability,
crack19.reconstruct_v_exact, own exact division u|v^2-f_19
asserted per hit; (4) scoring vs C19 base D0+orbit+D14+
crack20 (raising iff c5+c6=1); base span/functional
asserted, every hit printed u+v+coords (non-raising too).

Self-tests: sparse screen vs brute on random in-box rows;
known C19 hits survive root+norm screens (D14, crack20,
crack25 u); batch determinant vs exact norm; mutation
norm 683 nonsquare; per-cell count asserted vs closed form.

Kill criterion (pre-registered): no raising hit in executed
cells kills exactly those executed (m,w) cells as producer
of the missing C19 generator; deferred cells remain open
territory, as do deg17..18, w>=7, |c|>=4, dense boxes.
A raising hit still owes iso discharge (isoUsed=1),
independence, saturation, Coleman, delta_class.
delta_paid=0 closes=0 either way, GRH labels whole.
Light only; no git/Lean/GHA/heavy CAS.

Result 2026-12-21 (EXIT:0, 192.4s): NO HIT AT ALL in
executed cells -- C19 span stays 5/6, c5+c6=1 still
missing; kill criterion met for executed cells only.
Executed (13,5),(14,5),(15,5),(16,5),(13,6),(14,6);
DEFERRED (15,6) count 85,205,120 projected 369s and
(16,6) count 127,807,680 projected 457s at rate
604,017/s (budget 260s) -- rerun `crack44.py 15 6` /
`crack44.py 16 6` alone; those cells remain open.
Totals: tested=112,627,392, root_survivors=11,973,
norm_survivors=10, exact_norm_pass=0, hits=0, raising=0,
ramified_square=0, ramified_other=0. Base span/functional
asserted, per-cell counts asserted, self-tests passed.
delta_paid=0 closes=0, GRH labels whole.

RESULT crack44 c19_deg13_16_w5_6_abs3_present=1
executed=[(13,5),(14,5),(15,5),(16,5),(13,6),(14,6)]
deferred=[(15,6),(16,6)] tested=112627392
root_survivors=11973 norm_survivors=10 exact_norm_pass=0
hits=0 raising_hits=0 ramified_square=0 ramified_other=0
t19_span=5/6->5/6 kill_executed_cells_as_producer=1
delta_paid=0 closes=0 grh=1
EXIT:0

Friction footer: rate ~0.60M/s (contended) vs crack33
~1.0M/s pricing, so guard deferred w6 m15/m16 (213M of
325.6M) -- per-(m,w) smallest-first guard salvaged all
w5 + w6 m13/m14 within cap instead of deferring whole
w6; deferred cells named with counts/projections and
single-cell rerun argv. Disjointness held (crack33 by
degree, crack40/crack25 by |3|).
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

DEGREES = list(range(13, 17))
WEIGHTS = [5, 6]
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
TIME_BUDGET = 260.0
# (u, v, coords) base extras / calibration hits
CRACK21 = ([1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1, 1, 1, -1, -1, 1],
           [3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2, -2, -4],
           [1, 1, 0, 0, 1])
D14 = (crack19.D14_U, None, [1, 1, 0, 1, 0, 0])
CRACK20 = ([-1, 0, 0, 0, 0, 0, -1, 1],
           [-29, -24, -18, -14, -10, -8, -34], [1, 1, 1, 1, 1, 1])
C25 = ([-1, -1, -1, -1, -1, -1, -2, 0, 0, 0, 0, 0, 0, 1],
       [-3, -4, -4, -4, -4, -6, -8, -6, -6, -4, -4, -4, -2],
       [1, 1, 1, 1, 0, 0])
SLICES = {
    19: dict(ker=6, span=5, iso=1, extras=[D14, CRACK20],
             calib=[D14, CRACK20, C25],
             gap=lambda k: (k[4] + k[5]) % 2, gap_name='c5plusc6'),
}


def box_count(m, w):
    return comb(m - 1, w - 1) * (6 ** w - 4 ** w) if w <= m else 0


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
        idx = np.arange(6 ** w, dtype=np.int64)
        out = np.empty((len(idx), w), dtype=np.int8)
        vals = np.array([-3, -2, -1, 1, 2, 3], dtype=np.int8)
        for i in range(w):
            out[:, i] = vals[idx % 6]
            idx //= 6
        out = out[(np.abs(out) == 3).any(axis=1)]
        assert len(out) == 6 ** w - 4 ** w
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
    total = sum(box_count(m, w) for m in DEGREES for w in WEIGHTS)
    assert total == 325640192, total
    w5 = sum(box_count(m, 5) for m in DEGREES)
    w6 = sum(box_count(m, 6) for m in DEGREES)
    assert (w5, w6) == (24145152, 301495040), (w5, w6)
    print(f'price c19_deg13_16_w5={w5} w6={w6} total={total} '
          f'cells_smallest_first_guarded_budget={TIME_BUDGET:.0f}s',
          flush=True)
    all_cells = [(19, m, w) for w in WEIGHTS for m in DEGREES]
    if len(sys.argv) == 3:
        m, w = int(sys.argv[1]), int(sys.argv[2])
        assert m in DEGREES and w in WEIGHTS
        cells, guarded = [(19, m, w)], False
    else:
        assert len(sys.argv) == 1, sys.argv
        cells, guarded = all_cells, True
    bases = {19: build_base(19)}
    # self-tests
    for t in bases:
        for u, v, coords in SLICES[t]['calib']:
            if v is not None:
                assert verify_hit(t, u, v), (t, u)
            row = np.array([u[:-1]], dtype=np.int8)
            assert len(root_screen_rows(t, len(u) - 1, row)) == 1, (t, u)
            assert len(norm_screen(t, row)) == 1, (t, u)
        for m, w in ((14, 6), (16, 5)):
            A8 = assignments(w)
            for _ in range(30):
                pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                        replace=False))
                row = np.zeros(m, dtype=np.int8)
                row[[0] + list(pos)] = A8[rng.integers(len(A8))]
                expect = 1 if brute_pass(t, row, ROOT_PRIMES) else 0
                assert len(root_screen_rows(t, m, row[None, :])) == expect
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
    w_mut = remainder_mod_monic(17, u11)
    w_mut[1] += 2
    assert norm_in_algebra(w_mut, u11) == 683
    assert is_square_int(683) is None
    print('self_test known_hits_survive=1 sparse_eq_brute=1 '
          'batch_det_vs_exact_norm=1 mutation_norm683=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified = [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    search_tested, search_secs = 0, 0.0
    for t, m, w in cells:
        expect = box_count(m, w)
        if guarded and search_secs > 0:
            rate = search_tested / search_secs
            proj = (time.time() - t0) + 1.25 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append((m, w))
                print(f'  DEFER t={t} m={m} w={w} count={expect} '
                      f'rate={rate:.0f}/s projected={proj:.0f}s '
                      f'budget={TIME_BUDGET:.0f}s', flush=True)
                continue
        cfg = SLICES[t]
        sl, base_local, base_kernel = bases[t]
        cell_t0 = time.time()
        seen, surv = 0, []
        for tested, rows in sparse_survivors(t, m, w):
            seen += tested
            if len(rows):
                surv.append(rows)
        assert seen == expect, (t, m, w, seen, expect)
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
        executed.append((m, w))
        search_tested += seen
        search_secs += time.time() - cell_t0
        print(f'  t={t} m={m} w={w} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'rate={search_tested / search_secs:.0f}/s '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    combined = oc.f2_rank(
        bases[19][2] + [h[3] for h in hits if h[3] is not None])
    print(f'RESULT crack44 c19_deg13_16_w5_6_abs3_present=1 '
          f'executed={executed} deferred={deferred} '
          f'tested={tot["tested"]} root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_executed_cells_as_producer='
          f'{1 if not raising else 0} delta_paid=0 closes=0 grh=1',
          flush=True)
    print('Friction footer: total box 325,640,192 priced over '
          '300s cap, so per-(m,w) smallest-first guarded cells '
          'with deferred named in RESULT (rerun crack44.py m w), '
          'never silently dropped; disjoint from crack33 by '
          'degree and crack40/crack25 by |3| present; '
          'perfect-square exact-norm passers classified with '
          'gap asserted 0; u+v+coords recorded for non-raising '
          'hits; raising hit still iso-gated (C19 isoUsed=1) '
          'plus saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
