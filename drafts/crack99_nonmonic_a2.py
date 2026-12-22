#!/usr/bin/env python3
"""Moonshot crack99 (new angle): C19 non-monic a=2 Mumford lane B.

Filename note 2026-12-21: drafts/crack99.py already exists
(parallel lane, deg14 w7 |3| c0=-1/half1 subcell), so this
slot is filed as crack99_nonmonic_a2.py rather than clobbering
it (crack23_units_k18.py precedent).

New angle: every prior C19 producer box searched monic integer
u.  This executes lane B of swarm116_c19_nonmonic_a2_spec.md
(design swarm112_c19_R2.md): primitive U = 2y^m + sum c_i y^i,
c_i in {-2,-1,0,1,2}, c_0 != 0, at least one lower coeff odd
(odd-present <=> U primitive with lc 2; all-even is 2u, monic
territory already searched), such that f_19 is a square in
Q[y]/(U), i.e. monic u = U/2 (coeffs in {-1,-1/2,0,1/2,1},
denominator exactly 2 somewhere) satisfies u | v^2 - f_19
over Q.  Cells executed, in spec order:
  C0: m=1..4 dense |c|<=2, c_0!=0, odd-present      544
  C : m=5..12, weight w=1..4 (nonzero lower coeffs) 131,392
  B : m=5..12, w=5..8                              49,699,584
  total lane B                                      49,831,520
Per (m,w) count C(m-1,w-1)*(4^w-2^w), asserted generated.
Lane A (m=13..18, w<=6, 79,488,304) NOT executed here, named
deferred in RESULT.  Uncovered also: m=5..12 w9..12,
m=13..18 w>=7, |c|>=3, a>=3.  c_0=0 excluded modulo D0
reduction (coords(U)=coords(U')+-k*coords(D0), raising status
preserved, U' in a covered cell).

Context: H2 open, C19 span 5/6, missing c5+c6=1 (indices
4,5), isoUsed=1, kerDimUpper=7, GRH labels whole.  A raising
hit is 6/6 only in the computed kernel; iso discharge +
saturation + Coleman + delta_class still owed.

Method (spec section 3 adaptations, crack33 machinery reused):
(1) simple-bad-root screen primes 5..101 (p=2 forbidden,
asserted; lc 2 drops degree mod 2), leading term 2r^m.
(2) Norm-QR screen primes 101..149 on coeffs scaled by inv2
mod p (u=U/2 over F_p; Norm(f mod u) must be a square in Q).
(3) Exact stage: w=f mod u over Q, exact rational Norm square
test (own Fraction determinant; mumford_gap.det_int Bareiss
// is integer-only), separability via sympy gcd, sqrt by
numeric roots + sign search + rational recognition, exact
division u | v^2-f asserted per hit.  Recognition failure =
UNRESOLVED, counted and printed, never silently killed.
(4) Coords via Slice.beta_of_u(u) with u=U/2 Fractions (the
a-factor is in the monic scaling; mutation control below
scores planted controls with the factor dropped).
Controls asserted pre-RESULT: planted 2*Phi_14, 2*(y^7-y^6-1),
2y survive root+norm screens, coords reproduce known values,
odd-present filter excludes them; a=3 scaling 3*Phi_14 coords
reproduce D14; mutation (a-factor dropped) changes coords;
root screen vs brute on random in-box rows; scaled batch norm
vs exact Norm QR on random rows; base span 5/6 functional
c5+c6 (crack33.build_base).  Kill criterion (spec K2b):
deferred=[] and unresolved=0 and no raising hit kills lane B
cells only; lane A remains owed, so spec K2a is NOT claimed.
Light only: numpy + exact arithmetic + sympy gcd/factor on
survivors.  No git/Lean/GHA/heavy CAS/PARI.

Result 2026-12-21 (EXIT:0, 43.5s): NO HIT AT ALL -- C19 span
stays 5/6, c5+c6=1 still missing.  tested=49,831,520 (62
cells, deferred=[]), root_survivors=5,944, norm_survivors=5,
exact_norm_pass=0, hits=0, raising=0, unresolved=0,
ramified=0.  Lane B cells killed as producer; lane A
(m=13..18 w<=6, 79,488,304) deferred, spec K2a NOT claimed.
First run died in self-test: Fraction % p is not modular
reduction (denominator inverse needed); fixed, rerun clean --
rule: exact rational norm mod p is num * den^-1 mod p, never
Fraction % p.

RESULT crack99_nonmonic_a2 c19_laneB_C0_C_B=1
executed_cells=62 deferred=[] laneA_deferred_count=79488304
tested=49831520 root_survivors=5944 norm_survivors=5
exact_norm_pass=0 hits=0 raising_hits=0 unresolved=0
ramified_square=0 ramified_other=0 t19_span=5/6->5/6
kill_laneB_cells_as_producer=1 kill_K2a_claimed=0
delta_paid=0 closes=0 grh=1 isoUsed=1 kerDimUpper=7
EXIT:0
"""
import itertools
import os
import sys
import time
from fractions import Fraction
from math import comb, isqrt

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc                    # noqa: E402
import crack19                               # noqa: E402
import crack33                               # noqa: E402
from mumford_gap import remainder_mod_monic, mul_mod_monic  # noqa: E402

T = 19
ROOT_PRIMES = crack33.ROOT_PRIMES
NORM_PRIMES = crack19.SCREEN_PRIMES
TIME_BUDGET = 270.0
assert 2 not in ROOT_PRIMES and 2 not in NORM_PRIMES


def box_count(m, w):
    return comb(m - 1, w - 1) * (4 ** w - 2 ** w) if 1 <= w <= m else 0


_ASSIGN = {}


def assignments(w):
    """Rows in {-2,-1,1,2}^w with at least one odd entry."""
    if w not in _ASSIGN:
        idx = np.arange(4 ** w, dtype=np.int64)
        out = np.empty((len(idx), w), dtype=np.int8)
        vals = np.array([-2, -1, 1, 2], dtype=np.int8)
        for i in range(w):
            out[:, i] = vals[idx % 4]
            idx //= 4
        out = out[(np.abs(out) == 1).any(axis=1)]
        assert len(out) == 4 ** w - 2 ** w
        _ASSIGN[w] = out
    return _ASSIGN[w]


def root_screen_sparse(m, w):
    """Yield (tested, dense int8 survivor lower-coeff rows)."""
    A32 = assignments(w).astype(np.int32)
    A8 = assignments(w)
    mats = [(p,) + crack33.screen_mats(T, m, p) for p in ROOT_PRIMES]
    for pos in itertools.combinations(range(1, m), w - 1):
        idx = [0] + list(pos)
        cur, keep_idx = A32, np.arange(len(A32))
        for p, powm, dpowm in mats:
            if len(cur) == 0:
                break
            val = (cur @ powm[idx] + 2 * powm[m]) % p
            has = (val == 0).any(axis=1)
            if not has.any():
                continue
            der = (cur[has] @ dpowm[idx] + 2 * dpowm[m]) % p
            mult = ((val[has] == 0) & (der == 0)).any(axis=1)
            drop = np.zeros(len(cur), dtype=bool)
            drop[np.nonzero(has)[0][~mult]] = True
            cur, keep_idx = cur[~drop], keep_idx[~drop]
        rows = np.zeros((len(keep_idx), m), dtype=np.int8)
        if len(keep_idx):
            rows[:, idx] = A8[keep_idx]
        yield len(A32), rows


def root_screen_rows(m, coeffs, lc=2):
    """Dense-row root screen for U = lc*y^m + lower coeffs."""
    part = coeffs
    for p in ROOT_PRIMES:
        if len(part) == 0:
            break
        powm, dpowm = crack33.screen_mats(T, m, p)
        val = (part.astype(np.int32) @ powm[:m] + lc * powm[m]) % p
        has = (val == 0).any(axis=1)
        if not has.any():
            continue
        der = (part[has].astype(np.int32) @ dpowm[:m]
               + lc * dpowm[m]) % p
        mult = ((val[has] == 0) & (der == 0)).any(axis=1)
        keep = np.ones(len(part), dtype=bool)
        keep[np.nonzero(has)[0][~mult]] = False
        part = part[keep]
    return part


def brute_pass(row, lc=2):
    m = len(row)
    U = list(map(int, row)) + [lc]
    for p in ROOT_PRIMES:
        has_bad = has_mult = False
        for r in crack33.bad_residues(T, p):
            if sum(c * pow(r, i, p) for i, c in enumerate(U)) % p == 0:
                has_bad = True
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(U) if i) % p == 0:
                    has_mult = True
        if has_bad and not has_mult:
            return False
    return True


def norm_screen(m, coeffs):
    """QR screen on Norm(f mod U/2): coeffs scaled by inv2 mod p."""
    for p in NORM_PRIMES:
        if len(coeffs) == 0:
            break
        inv2 = pow(2, -1, p)
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 16384):
            part = (coeffs[s:s + 16384].astype(np.int64) * inv2) % p
            keep[s:s + 16384] = crack19.qr_mask(
                crack19.batch_norm_mod_p(T, part, p), p)
        coeffs = coeffs[keep]
    return coeffs


def det_fraction(mat):
    n = len(mat)
    a = [[Fraction(x) for x in row] for row in mat]
    det = Fraction(1)
    for col in range(n):
        piv = next((i for i in range(col, n) if a[i][col]), None)
        if piv is None:
            return Fraction(0)
        if piv != col:
            a[col], a[piv] = a[piv], a[col]
            det = -det
        det *= a[col][col]
        inv = 1 / a[col][col]
        for i in range(col + 1, n):
            factor = a[i][col] * inv
            if factor:
                for j in range(col, n):
                    a[i][j] -= factor * a[col][j]
    return det


def norm_fraction(w, u):
    m = len(u) - 1
    cols, cur = [], list(w)
    yv = [Fraction(0)] * m
    if m > 1:
        yv[1] = Fraction(1)
    for _ in range(m):
        cols.append(cur)
        cur = mul_mod_monic(cur, yv, u)
    return det_fraction([[cols[j][i] for j in range(m)]
                          for i in range(m)])


def is_square_fraction(x):
    if x < 0:
        return False
    rn, rd = isqrt(x.numerator), isqrt(x.denominator)
    return rn * rn == x.numerator and rd * rd == x.denominator


def sqrt_numeric(u, w):
    """v with v^2=w in Q[y]/(u) via roots+signs+recognition,
    exact-verified; [] if recognition fails (UNRESOLVED)."""
    m = len(u) - 1
    roots = np.roots([float(c) for c in u[::-1]])
    if len(roots) != m:
        return []
    sq = np.array([np.sqrt(sum(complex(w[i]) * r ** i
                                for i in range(m))) for r in roots])
    vand = np.array([[r ** i for i in range(m)] for r in roots],
                    dtype=complex)
    try:
        vinv = np.linalg.inv(vand)
    except np.linalg.LinAlgError:
        return []
    signs = np.array(list(itertools.product([1, -1], repeat=m)),
                     dtype=float)
    cand = (signs * sq) @ vinv.T
    out = []
    for row in cand:
        if np.max(np.abs(row.imag)) > 1e-6:
            continue
        coeffs = [Fraction(float(x.real)).limit_denominator(10000)
                  for x in row]
        if mul_mod_monic(coeffs, coeffs, u) == [Fraction(x)
                                                 for x in w]:
            if coeffs not in out:
                out.append(coeffs)
    return out


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    cells = []          # (label, m, w or None for dense C0, count)
    for m in range(1, 5):
        cnt = sum(1 for row in itertools.product(range(-2, 3),
                                                 repeat=m)
                  if row[0] != 0 and any(c % 2 for c in row))
        cells.append(('C0', m, None, cnt))
    for m in range(5, 13):
        for w in range(1, 5):
            cells.append(('C', m, w, box_count(m, w)))
    for m in range(5, 13):
        for w in range(5, 9):
            if w <= m:
                cells.append(('B', m, w, box_count(m, w)))
    total = sum(c[3] for c in cells)
    assert total == 49831520, total
    lane_a = sum(box_count(m, w) for m in range(13, 19)
                 for w in range(1, 7))
    assert lane_a == 79488304, lane_a
    print(f'price laneB_C0_C_B={total} laneA_deferred={lane_a}',
          flush=True)

    sl, base_local, base_kernel = crack33.build_base(T)
    cfg = crack33.SLICES[T]

    # ---- controls ----
    planted = [([2 * c for c in crack19.D14_U[:-1]], 6,
                [1, 1, 0, 1, 0, 0]),
               ([-2, 0, 0, 0, 0, 0, -2], 7, [1, 1, 1, 1, 1, 1]),
               ([0], 1, None)]          # 2y = D0 shape, c0=0 control
    mutation_differs = 0
    for lower, m, coords in planted:
        row = np.array([lower], dtype=np.int8)
        assert len(root_screen_rows(m, row, lc=2)) == 1, lower
        assert len(norm_screen(m, row)) == 1, lower
        assert not any(c % 2 for c in lower)   # filter excludes
        u = [Fraction(c, 2) for c in lower] + [Fraction(1)]
        local, kernel = sl.coords_of_beta(sl.beta_of_u(u))
        if coords is not None:
            assert kernel == coords, (lower, kernel)
        # mutation: a-factor dropped = U read as monic integer
        beta_mut = [(-1) ** m * c for c in reversed(lower + [2])]
        if m % 2 == 1:
            beta_mut = [Fraction(0)] + beta_mut
        local_mut, _ = sl.coords_of_beta(beta_mut)
        if local_mut != local:
            mutation_differs += 1
    assert mutation_differs >= 1
    # a-generality: 3*Phi_14 coords reproduce D14
    u3 = [Fraction(3 * c, 3) for c in crack19.D14_U[:-1]] \
        + [Fraction(1)]
    _, kernel3 = sl.coords_of_beta(sl.beta_of_u(u3))
    assert kernel3 == [1, 1, 0, 1, 0, 0]
    # root screen vs brute, scaled norm vs exact norm QR
    for m, w in ((9, 6), (12, 5), (7, 3)):
        A8 = assignments(w)
        for _ in range(30):
            pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                    replace=False))
            row = np.zeros(m, dtype=np.int8)
            row[[0] + list(pos)] = A8[rng.integers(len(A8))]
            expect = brute_pass(row)
            got = len(root_screen_rows(m, row[None, :], lc=2)) == 1
            assert expect == got, (m, w, row)
        rows = np.zeros((25, m), dtype=np.int8)
        for i in range(25):
            pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                    replace=False))
            rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
        for p in (101, 103):
            inv2 = pow(2, -1, p)
            scaled = (rows.astype(np.int64) * inv2) % p
            got = crack19.batch_norm_mod_p(T, scaled, p)
            for row, g in zip(rows, got):
                u = [Fraction(int(c), 2) for c in row] + [Fraction(1)]
                exact = norm_fraction(remainder_mod_monic(T, u), u)
                exact_mod = (exact.numerator
                             * pow(exact.denominator, -1, p)) % p
                assert int(g) == exact_mod, (m, p, row, g, exact)
    print('self_test planted_survive=1 filter_excludes=1 '
          'coords_reproduce=1 mutation_differs=1 a3_generality=1 '
          'root_eq_brute=1 scaled_norm_eq_exact=1 '
          f'elapsed={time.time() - t0:.1f}s', flush=True)

    hits, raising, ramified, unresolved = [], [], [], []
    ramified_square = 0
    tot = dict(tested=0, root=0, norm=0, norm_pass=0)
    executed, deferred = [], []
    rate = None
    for label, m, w, expect in cells:
        if rate and label == 'B':
            proj = (time.time() - t0) + 1.15 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append((label, m, w, expect))
                print(f'  DEFER {label} m={m} w={w} count={expect} '
                      f'projected={proj:.0f}s', flush=True)
                continue
        cell_t0 = time.time()
        if w is None:
            rows_all = np.array(
                [row for row in itertools.product(range(-2, 3),
                                                  repeat=m)
                 if row[0] != 0 and any(c % 2 for c in row)],
                dtype=np.int8)
            assert len(rows_all) == expect
            coeffs = root_screen_rows(m, rows_all, lc=2)
            seen = expect
        else:
            seen, surv = 0, []
            for tested, rows in root_screen_sparse(m, w):
                seen += tested
                if len(rows):
                    surv.append(rows)
            assert seen == expect, (label, m, w, seen, expect)
            coeffs = (np.concatenate(surv) if surv
                      else np.empty((0, m), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = norm_screen(m, coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
        for row in coeffs:
            lower = [int(c) for c in row]
            assert any(c % 2 for c in lower)
            u = [Fraction(c, 2) for c in lower] + [Fraction(1)]
            wpoly = [Fraction(x) for x in remainder_mod_monic(T, u)]
            if all(x == 0 for x in wpoly):
                ramified.append((m, lower))
                continue
            nrm = norm_fraction(wpoly, u)
            if nrm == 0:
                ramified.append((m, lower))
                continue
            if not is_square_fraction(nrm):
                continue
            tot['norm_pass'] += 1
            from sympy import Poly, symbols, gcd as poly_gcd
            from sympy import factor_list
            y = symbols('y')
            Up = Poly(sum(c * y ** i for i, c in
                          enumerate(lower + [2])), y)
            if poly_gcd(Up, Up.diff()).degree() > 0:
                fac = factor_list(Up.as_expr())[1]
                if all(e % 2 == 0 for _, e in fac):
                    _, kernel = sl.coords_of_beta(sl.beta_of_u(u))
                    assert kernel is None or cfg['gap'](kernel) == 0
                    ramified_square += 1
                else:
                    ramified.append((m, lower))
                continue
            vs = sqrt_numeric(u, wpoly)
            if not vs:
                unresolved.append((m, lower))
                print(f'    UNRESOLVED m={m} U_lower={lower} lc=2',
                      flush=True)
                continue
            for v in vs:
                assert crack33.verify_hit(T, u, v), (u, v)
                local, kernel = sl.coords_of_beta(sl.beta_of_u(u))
                new_span = oc.f2_rank(base_local + [local])
                g = None if kernel is None else cfg['gap'](kernel)
                if kernel is not None:
                    assert (g == 1) == (new_span == cfg['ker']), \
                        (u, kernel, new_span)
                hit = (m, lower, v, kernel, g, new_span)
                hits.append(hit)
                m_hits += 1
                if g == 1:
                    raising.append(hit)
                print(f'    hit m={m} U_lower={lower} lc=2 u={u} '
                      f'v={v} kernel_coords={kernel} '
                      f'c5plusc6={g} new_span={new_span}/6',
                      flush=True)
        executed.append((label, m, w))
        rate = seen / max(time.time() - cell_t0, 1e-9)
        print(f'  {label} m={m} w={w} tested={seen} '
              f'root_survivors={root_len} '
              f'norm_survivors={len(coeffs)} hits={m_hits} '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    combined = oc.f2_rank(base_kernel + [h[3] for h in hits
                                         if h[3] is not None])
    kill = 1 if (not raising and not deferred
                 and not unresolved) else 0
    print(f'RESULT crack99_nonmonic_a2 c19_laneB_C0_C_B=1 '
          f'executed_cells={len(executed)} deferred={deferred} '
          f'laneA_deferred_count={lane_a} tested={tot["tested"]} '
          f'root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["norm_pass"]} hits={len(hits)} '
          f'raising_hits={len(raising)} '
          f'unresolved={len(unresolved)} '
          f'ramified_square={ramified_square} '
          f'ramified_other={len(ramified)} '
          f't19_span=5/6->{combined}/6 '
          f'kill_laneB_cells_as_producer={kill} '
          f'kill_K2a_claimed=0 delta_paid=0 closes=0 grh=1 '
          f'isoUsed=1 kerDimUpper=7', flush=True)
    print('Friction footer: crack99.py namespace taken by '
          'parallel deg14 lane, filed suffixed; a=2 lane B only, '
          'lane A (79,488,304) deferred named not dropped, K2a '
          'not claimed; p=2 excluded from screens asserted; '
          'coords via monic u=U/2 Fractions with a-factor '
          'mutation control; exact Norm own Fraction determinant '
          '(Bareiss // integer-only); recognition failure would '
          'count UNRESOLVED not killed; raising hit still '
          'iso-gated (isoUsed=1)+saturation/Coleman/delta_class. '
          'Only drafts/crack99_nonmonic_a2.py written; no '
          'git/Lean/GHA/heavy.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
