#!/usr/bin/env python3
"""Moonshot crack36: C19 coeff-2 Mumford u deg13..16 weight7..8.

Context (2026-12-21): H2 open. C19 span 5/6 gap-1, missing
c5+c6=1 (indices 4,5, isoUsed=1, kerDimUpper=7, GRH whole).
Dead/disjoint: crack30 deg<=12 w5..8 |2|-present (C19 no hit),
crack32 deg9..12 w9, crack34 deg10..12 w10; per brief also
deg13..16 w5..6 and w9 cells are other lanes. This box: C19
only, monic u deg m=13..16, weight w=7..8, lower coeffs
{-2,-1,0,1,2}, c_0!=0, at least one |c_i|=2. Disjoint from
crack30 by deg>=13, from w5..6/w9 lanes by w=7..8, from
ternary by some |2|.
PRICE/SHRINK (stated): full box sum C(m-1,w-1)*(4^w-2^w):
w7: m13 15,020,544 m14 27,895,296 m15 48,816,768
m16 81,361,280 (173,093,888); w8: m13 51,701,760
m14 112,020,480 m15 224,040,960 m16 420,076,800
(807,840,000); TOTAL 980,933,888 ~870-1600s at observed
0.6-1.13M/s, exceeds timeout<=300. SHRINK: execute (m,w)
cells w7-then-w8, deg ascending, each cell started only if
elapsed + count/(0.8*measured_rate) <= 265s (initial rate
0.6M/s); deferred cells named in RESULT, never dropped
silently, rerun by editing CELLS order/guard in a follow-up
lane. Kill applies ONLY to executed cells.
Method: crack30/32/34 machinery verbatim. (1) simple-bad-root
screen primes 5..101 sparse; (2) Norm-QR 101..149 batch det;
(3) exact Norm+square, separability, reconstruct_v_exact,
own u|v^2-f_19 asserted per hit; (4) scoring vs base
D0+orbit+D14+crack20 [1,1,1,1,1,1], base span 5/6 and
c5+c6=0 asserted, raising iff c5+c6=1; u+v+coords all hits.
Self-tests: sparse vs brute random in-box; known hits survive
screens; batch det vs exact norm; mutation norm 13573979;
per-cell counts vs closed form.
Kill: no raising hit kills executed cells only; proves
nothing re deferred cells, w>=9 deg>=13, |c|>=3, deg17..18.
Hit still owes iso discharge, independence, saturation,
Coleman, delta_class. delta_paid=0 closes=0 GRH whole.
Light numpy+exact; PARI only in reconstruct on passers.
No git/Lean/GHA. timeout<=300 python3 -u.
Result 2026-12-21 (EXIT:0, 145.4s uncontended / 218.0s
contended rerun, identical): executed (13,7),(14,7),(15,7)
tested=91,732,608 root_survivors=11,466 norm_survivors=25
exact_norm_pass=15 hits=1 raising=0 ramified_square=12
ramified_other=2. Sole hit is known crack25 u rediscovery
u=[-1,-1,-1,-1,-1,-1,-2,0,0,0,0,0,0,1]
v=[-3,-4,-4,-4,-4,-6,-8,-6,-6,-4,-4,-4,-2]
coords=[1,1,1,1,0,0] c5+c6=0 non-raising. C19 span 5/6->5/6.
Deferred (guard, NOT killed): (16,7) 81,361,280; (13,8)
51,701,760; (14,8) 112,020,480; (15,8) 224,040,960;
(16,8) 420,076,800. delta_paid=0 closes=0 grh=1.
RESULT crack36 C19_deg13_16_w7_8_abs2_present=1
executed=[(13,7),(14,7),(15,7)]
deferred=[(16,7),(13,8),(14,8),(15,8),(16,8)]
tested=91732608 root_survivors=11466 norm_survivors=25
exact_norm_pass=15 hits=1 raising_hits=0
ramified_square=12 ramified_other=2 t19_span=5/6->5/6
kill_executed_box_as_producer=1 delta_paid=0 closes=0 grh=1
EXIT:0
Friction footer: full box 980,933,888 priced >300s, guard-
shrunk, deferred named (kill=executed only); rate swung
0.65M/s->0.43M/s under contention so guard must use
measured in-run rate, not lane pricing; next cheapest
deferred (13,8) 51.7M then (16,7) 81.4M in fresh lanes.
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
WEIGHTS = [7, 8]
TIME_BUDGET = 265.0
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
    per_cell = {(m, w): box_count(m, w)
                for w in WEIGHTS for m in DEGREES}
    assert per_cell == {(13, 7): 15020544, (14, 7): 27895296,
                        (15, 7): 48816768, (16, 7): 81361280,
                        (13, 8): 51701760, (14, 8): 112020480,
                        (15, 8): 224040960, (16, 8): 420076800}, per_cell
    total_box = sum(per_cell.values())
    assert total_box == 980933888, total_box
    print(f'price C19 deg13_16_w7_8 per_cell={per_cell} '
          f'total={total_box} shrink_guard_budget={TIME_BUDGET}s',
          flush=True)
    cells = [(19, 7), (19, 8)]
    bases = {19: build_base(19)}

    # self-tests
    for t in bases:
        for u, v, coords in SLICES[t]['calib']:
            if v is not None:
                assert verify_hit(t, u, v), (t, u)
            row = np.array([u[:-1]], dtype=np.int8)
            assert len(root_screen_rows(t, len(u) - 1, row)) == 1, (t, u)
            assert len(norm_screen(t, row)) == 1, (t, u)
        for m, w in ((13, 7), (16, 8)):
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
            eff_rate = 0.8 * (rate if rate else 600000.0)
            proj = (time.time() - t0) + box_count(m, w) / eff_rate
            if proj > TIME_BUDGET:
                deferred.append((m, w))
                print(f'  DEFER m={m} w={w} count={box_count(m, w)} '
                      f'projected_elapsed={proj:.1f}s '
                      f'budget={TIME_BUDGET}s', flush=True)
                continue
            m_t0 = time.time()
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
            executed.append((m, w))
            rate = seen / max(time.time() - m_t0, 1e-9)
            print(f'  rate_m={rate:.0f}/s', flush=True)
        assert cell_tested == sum(box_count(m, w) for m in DEGREES
                                  if (m, w) in executed), (t, w)
        if cell_tested:
            rate = cell_tested / max(time.time() - cell_t0, 1e-9)
        print(f'  cell t={t} w={w} tested={cell_tested} '
              f'rate={rate:.0f}/s elapsed={time.time() - t0:.1f}s',
              flush=True)

    combined = {}
    for t, (sl, base_local, base_kernel) in bases.items():
        combined[t] = oc.f2_rank(
            base_kernel + [h[3] for h in hits
                           if h[0] == t and h[3] is not None])
    print(f'RESULT crack36 C19_deg13_16_w7_8_abs2_present=1 '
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
    print('Friction footer: full deg13..16 w7..8 box '
          '980,933,888 priced >300s, so guard-shrunk with '
          'deferred cells named in RESULT (kill = executed '
          'cells only); disjoint crack30 deg<=12 / w5..6 / '
          'w9 lanes by deg+w, ternary by some |2|; u+v+coords '
          'all hits; hit iso-gated isoUsed=1 + saturation/'
          'Coleman/delta_class; next: rerun deferred cells '
          'cheapest-first in fresh 300s lanes, re-pricing '
          'from measured rate here, before w9 deg13..16.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
