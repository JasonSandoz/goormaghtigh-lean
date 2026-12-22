#!/usr/bin/env python3
"""crack62: C19 R2-B, non-monic a=2 Mumford u, deg<=12 cells.

Executes slot R2-B of drafts/swarm112_c19_R2.md exactly.  C19:
X^2=f(y), f=1+4y+...+4y^37, g=18, computed kerDim=6,
kerDimUpper=7, isoUsed=1, GRH=1; known span 5/6 (D0,D5,D7,D14,
crack20 u=y^7-y^6-1 coords [1,1,1,1,1,1]), span={c:c5+c6=0}
(indices 4,5); closing generator <=> rational divisor class with
c5+c6=1.  Search object: primitive U=2y^m+sum_{i<m} c_i y^i,
c_i in {-2,-1,0,1,2}, c_0!=0, >=1 lower coeff odd (primitivity /
disjointness from every monic box: all-even U=2u monic integer,
excluded), weight w = #nonzero lower coeffs, f a square in
Q[y]/(U) (u=U/2 monic rational, coeffs in {-1,-1/2,0,1/2,1}).
Cells, in execution order (C+C0 first, then B ascending degree):
  C : deg5..12, w=1..4          131,392
  C0: deg1..4, dense |c|<=2, c_0!=0, >=1 odd     544
  B : deg5..12, w=5..8       49,699,584
  total                      49,831,520
Count per (m,w): C(m-1,w-1)*(4^w-2^w), asserted per subcell.
Uncovered a=2 territory (absence here proves nothing beyond the
executed cells): deg13..18 w<=6 (slot R2-A), deg5..12 w9..12,
deg13..18 w>=7, |c|>=3, a>=3.

Method (R2 sheet S3, four adaptations of crack25/27/30 + R4):
(a) simple-bad-root screen, primes 5..101 (p=2 forbidden, asserted:
    a=2 == 0 mod 2 drops degree): U mod p has no simple root r with
    f(r) a nonzero non-residue; leading term 2r^m / derivative
    2m r^{m-1} precomputed.  Multiple bad roots allowed.
(b) norm-QR screen primes 101..149: crack19 batch determinant on
    lower coeffs scaled by inv2 mod p (u=U/2 over F_p), QR-or-0.
    Necessary condition derived: Norm(f mod u)=Res(U,f)*2 square
    in Q up to square factor 2^38 (asserted exactly on random U:
    Norm = (-1)^m Res_sympy(U,f)/2^37).
(c) exact stage: exact Norm(f mod u) square-in-Q test, then R4
    square_decision per distinct irreducible factor of U over Z
    (ramified / exact norm / local obstruction / Hensel+reconstruction);
    CRT across factors for v (ramified factor v_i=0); exact division
    U_sf | v^2-f over Q asserted (U_sf = squarefree cofactor =
    product of distinct factors; repeated factor contributes even
    coords, raising status lives in the cofactor).  A survivor
    neither killed nor reconstructed is UNRESOLVED, never silently
    killed.  Reducible U with lc-1 factor: factor scored via the
    cofactor, labelled in the hit record (factorisation printed).
(d) coords: R4 Scorer.coords_of_u, beta = lc*(-1)^m z^m revU(z)
    (delta=(-1)^m U(theta)/2 scaled by a^2=4, a square); dropping
    the a-factor is the mutation control.  Raising iff c5+c6=1,
    asserted equivalent to span 5/6 -> 6/6 vs recomputed base.

Controls asserted before any RESULT (R2 sheet S5): planted scaled
knowns 2*Phi_14, 2*(y^7-y^6-1), 2y survive root+norm screens,
exact decision recovers v, coords reproduce known values,
c5+c6=0, and the odd-present filter would exclude them;
a-generality 3*Phi_14 reproduces D14 coords; mutation dropping
the a-factor changes coords for >=1 planted control; f+2y
mutation nonsquare at Phi_11 (norm 13573979); root screen vs
brute simple-root condition and batch determinant (inv2-scaled)
vs exact Norm QR on random in-box U; norm identity and
Res(u,v)^2 = (-1)^m Res_sympy(u,f) (so N(delta)=Res(u,v)^2/4^m,
unit-only representative forces |Res(u,v)|=2^m, correcting R1's
+-2) asserted on D14/crack20; per-subcell counts = closed form;
base span rank 5, functional c5+c6, D14/crack20 coords recomputed.
Every hit printed with U, factorisation, v, coords, c5+c6,
Res(u,v) (u=U_sf/lc(U_sf) monic rational), exact division
asserted.  Time guard 270s projected per subcell: a subcell that
cannot finish is deferred and named in RESULT, never silently
dropped; rerun standalone e.g. `crack62.py B 12 8`, `crack62.py
C 5 2`, `crack62.py C0 4`.

Kill criterion (pre-registered, R2 K2a/K2b): this slot alone
completing with deferred=[] and no raising hit kills a=2 sparse
|c|<=2 as producer at deg<=12 w<=8 (dense deg<=4) only; the full
K2a kill also needs R2-A (deg13..18 w<=6).  Any deferred subcell
or UNRESOLVED survivor => that cell is NOT killed.  A raising hit
gives span 6/6 in the computed kernel only: still GRH=1,
isoUsed=1, kerDimUpper=7, iso discharge + saturation + Coleman +
delta_class owed, C19 cond2 row unchanged.  delta_paid=0,
closes=0 either way.  Light only: numpy + exact arithmetic +
sympy factorisation/resultant on exact survivors; no git/Lean/GHA,
no Magma.

Result 2026-12-21 (EXIT:0, 163.7s): no hit at all.  All 62
subcells executed (C deg5..12 w1..4, C0 deg1..4 dense, B deg5..12
w5..8), deferred=[], tested=49,831,520, root_survivors=5,944,
norm_survivors=5, exact_norm_pass=0, hits=0, raising=0,
unresolved=0, ramified=0, span stays 5/6.  Controls all asserted
(planted 2Phi14/2crack20/2y with v+coords, a-generality,
a-factor mutation changed 3/3, f+2y norm, resultant identity,
screen/batch/norm identities).  Kill: a=2 sparse |c|<=2 dead as
producer of the missing C19 generator at deg<=12 w<=8 (dense
deg<=4); full K2a still needs R2-A deg13..18 w<=6.  No extension
signal (zero exact-norm passers, shape unpopulated at a=2 deg<=12).
delta_paid=0 closes=0, GRH=1 isoUsed=1 kerDimUpper=7.

RESULT crack62 C19_R2-B a=2 deferred=[] deferred_count=0
tested=49831520 root_survivors=5944 norm_survivors=5
exact_norm_pass=0 hits=0 raising_hits=0 unresolved=0 ramified=0
span=5/6->5/6 kill_R2B_deg_le12_w_le8_dense_deg_le4=1
grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: realised rate ~0.31M/s overall (0.41M/s on the
largest subcell, contended) vs design pricing 0.36-1.13M/s, and
13.2s of the 163.7s was controls/self-tests (Scorer init + exact
planted decisions) -- price control overhead as a fixed ~15s in
future light slots, not folded into the screen rate.  Norm
survivors (5) and exact-norm passers (0) are far below the monic
mirror baseline (crack30 C19 half: exact_norm_pass dominated by
perfect squares, a shape the odd-present filter excludes at a=2),
so survivor-rate comparisons across shape complements must
subtract the perfect-square component before claiming a shape is
populated/unpopulated.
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
import swarm112_c19_R4 as r4                 # noqa: E402
from mumford_gap import remainder_mod_monic, mul_mod_monic  # noqa: E402

T = 19
ROOT_PRIMES = [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
               53, 59, 61, 67, 71, 73, 79, 83, 89, 97, 101]
NORM_PRIMES = crack19.SCREEN_PRIMES
assert 2 not in ROOT_PRIMES and 2 not in NORM_PRIMES
TIME_BUDGET = 270.0
F_COEFFS = [1] + [4] * 37
D14 = [1, -1, 1, -1, 1, -1, 1]
CRACK20 = [-1, 0, 0, 0, 0, 0, -1, 1]
CRACK20_V = [-29, -24, -18, -14, -10, -8, -34]
KNOWN = {'D0': [0, 1], 'D5': oc.cyclo(5), 'D7': oc.cyclo(7),
         'D14': D14, 'crack20': CRACK20}


def box_count(m, w):
    return comb(m - 1, w - 1) * (4 ** w - 2 ** w) if 1 <= w <= m else 0


def c0_count(m):
    return 4 * 5 ** (m - 1) - 2 * 3 ** (m - 1)


def bad_residues(p):
    out = []
    for r in range(p):
        fv = (4 * sum(pow(r, i, p) for i in range(2 * T)) - 3) % p
        if fv != 0 and pow(fv, (p - 1) // 2, p) != 1:
            out.append(r)
    return out


_SCREEN = {}


def screen_mats(m, p):
    if (m, p) not in _SCREEN:
        bad = bad_residues(p)
        powm = np.array([[pow(r, i, p) for r in bad]
                         for i in range(m + 1)], dtype=np.int32)
        dpowm = np.array([[(i * pow(r, i - 1, p)) % p if i else 0
                           for r in bad] for i in range(m + 1)],
                         dtype=np.int32)
        _SCREEN[(m, p)] = (powm, dpowm)
    return _SCREEN[(m, p)]


_ASSIGN = {}


def assignments(w):
    """Rows in {-2,-1,1,2}^w with >=1 odd entry (a=2 primitivity)."""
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


def root_filter(m, cur, idx):
    """cur: (N,len(idx)) int32 lower coeffs at positions idx, lc=2.
    Returns boolean keep mask under the simple-bad-root screen."""
    keep = np.ones(len(cur), dtype=bool)
    for p in ROOT_PRIMES:
        if not keep.any():
            break
        powm, dpowm = screen_mats(m, p)
        sub = cur[keep]
        val = (sub @ powm[idx] + 2 * powm[m]) % p
        has = (val == 0).any(axis=1)
        if not has.any():
            continue
        der = (sub[has] @ dpowm[idx] + 2 * dpowm[m]) % p
        mult = ((val[has] == 0) & (der == 0)).any(axis=1)
        drop_sub = np.zeros(len(sub), dtype=bool)
        drop_sub[np.nonzero(has)[0][~mult]] = True
        keep[np.nonzero(keep)[0][drop_sub]] = False
    return keep


def sparse_survivors(m, w):
    """Yield (tested, dense int8 survivor rows) per position set."""
    A32 = assignments(w).astype(np.int32)
    A8 = assignments(w)
    for pos in itertools.combinations(range(1, m), w - 1):
        idx = [0] + list(pos)
        keep = root_filter(m, A32, idx)
        rows = np.zeros((int(keep.sum()), m), dtype=np.int8)
        if len(rows):
            rows[:, idx] = A8[keep]
        yield len(A32), rows


def dense_rows(m):
    """C0: all lower coeffs in {-2..2}, c_0!=0, >=1 odd. int8 rows."""
    rows = []
    for coeffs in itertools.product(range(-2, 3), repeat=m):
        if coeffs[0] == 0:
            continue
        if not any(c % 2 for c in coeffs):
            continue
        rows.append(coeffs)
    out = np.array(rows, dtype=np.int8)
    assert len(out) == c0_count(m), (m, len(out))
    return out


def root_screen_rows(m, coeffs):
    """Dense-row root screen (controls / C0). coeffs int8 (N,m)."""
    if len(coeffs) == 0:
        return coeffs
    keep = root_filter(m, coeffs.astype(np.int32), list(range(m)))
    return coeffs[keep]


def brute_pass(U):
    m = len(U) - 1
    for p in ROOT_PRIMES:
        has_bad = has_mult = False
        for r in bad_residues(p):
            if sum(c * pow(r, i, p) for i, c in enumerate(U)) % p == 0:
                has_bad = True
                if sum(i * c * pow(r, i - 1, p)
                       for i, c in enumerate(U) if i) % p == 0:
                    has_mult = True
        if has_bad and not has_mult:
            return False
    return True


def norm_screen(coeffs):
    """coeffs int8 lower rows of U; batch det on inv2-scaled coeffs."""
    for p in NORM_PRIMES:
        if len(coeffs) == 0:
            break
        inv2 = pow(2, -1, p)
        keep = np.zeros(len(coeffs), dtype=bool)
        for s in range(0, len(coeffs), 16384):
            part = coeffs[s:s + 16384].astype(np.int64) * inv2 % p
            keep[s:s + 16384] = crack19.qr_mask(
                crack19.batch_norm_mod_p(T, part, p), p)
        coeffs = coeffs[keep]
    return coeffs


# ---------- exact arithmetic ----------
def det_frac(mat):
    n = len(mat)
    a = [[Fraction(x) for x in row] for row in mat]
    det = Fraction(1)
    for k in range(n):
        piv = next((i for i in range(k, n) if a[i][k]), None)
        if piv is None:
            return Fraction(0)
        if piv != k:
            a[k], a[piv] = a[piv], a[k]
            det = -det
        det *= a[k][k]
        for i in range(k + 1, n):
            f = a[i][k] / a[k][k]
            if f:
                for j in range(k, n):
                    a[i][j] -= f * a[k][j]
    return det


def norm_frac(w, u):
    """Norm of w in Q[y]/(u), u monic rational, exact Fraction."""
    m = len(u) - 1
    cols, cur = [], list(w)
    yv = [Fraction(0)] * m
    if m > 1:
        yv[1] = Fraction(1)
    for _ in range(m):
        cols.append(cur)
        cur = mul_mod_monic(cur, yv, u)
    return det_frac([[cols[j][i] for j in range(m)] for i in range(m)])


def is_square_frac(x):
    x = Fraction(x)
    return x >= 0 and isqrt(x.numerator) ** 2 == x.numerator \
        and isqrt(x.denominator) ** 2 == x.denominator


def poly_mul_frac(a, b):
    r = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, z in enumerate(b):
            r[i + j] += Fraction(x) * Fraction(z)
    return r


def crt_v(comps):
    """v = v_i (mod w_i), w_i monic rational pairwise coprime."""
    mod, v = comps[0]
    mod = [Fraction(x) for x in mod]
    v = [Fraction(x) for x in v]
    for wi, vi in comps[1:]:
        wi = [Fraction(x) for x in wi]
        inv = crack19.poly_inv_mod_frac(mod, wi)
        diff = [Fraction(0)] * max(len(v), len(vi))
        for i, x in enumerate(vi):
            diff[i] += Fraction(x)
        for i, x in enumerate(v):
            diff[i] -= x
        step = crack19.poly_mod_frac(poly_mul_frac(diff, inv), wi)
        v = [a + b for a, b in itertools.zip_longest(
            v, poly_mul_frac(mod, step), fillvalue=Fraction(0))]
        mod = poly_mul_frac(mod, wi)
        v = crack19.poly_mod_frac(v, mod)
    v += [Fraction(0)] * (len(mod) - 1 - len(v))
    return v[:len(mod) - 1]


def exact_stage(U, scorer, base_coords):
    """Decide U (primitive int, lc 2 or planted control).
    Returns dict with status in {hit, nonsquare, ramified,
    unresolved, exact_norm_pass_nonsquare...}; hit carries v/coords."""
    m = len(U) - 1
    u = [Fraction(c, U[-1]) for c in U]
    w = remainder_mod_monic(T, u)
    if all(x == 0 for x in w):
        # U | f over Q: ramified, v=0, score U itself
        coords = scorer.coords_of_u(r4.primitive(U))
        return dict(status='ramified', U=U, v=[Fraction(0)] * m,
                    coords=coords, exact_norm_pass=True)
    nrm = norm_frac(w, u)
    if nrm == 0:
        return dict(status='ramified_other', U=U, exact_norm_pass=False)
    if not is_square_frac(nrm):
        return dict(status='nonsquare_norm', U=U, exact_norm_pass=False)
    unit, facs = r4.factor_exact(U)
    comps, statuses = [], []
    for W, exp in facs:
        status, v, info = r4.square_decision(W)
        statuses.append((W, exp, status, info))
        if status == 'unresolved':
            return dict(status='unresolved', U=U, facs=statuses,
                        exact_norm_pass=True)
        if status not in ('square', 'ramified'):
            return dict(status='nonsquare_factor', U=U, facs=statuses,
                        exact_norm_pass=True)
        wi = r4.monic_rational(W)
        vi = [Fraction(0)] * (len(W) - 1) if status == 'ramified' \
            else [Fraction(x) for x in v]
        vi += [Fraction(0)] * (len(W) - 1 - len(vi))
        comps.append((wi, vi[:len(W) - 1]))
    # squarefree cofactor and CRT v
    U_sf = [1]
    for W, _ in facs:
        U_sf = r4.poly_mul(U_sf, W)
    U_sf = r4.primitive(U_sf)
    v = crt_v(comps)
    u_sf = r4.monic_rational(U_sf)
    diff = poly_mul_frac(v, v)
    diff += [Fraction(0)] * max(0, len(F_COEFFS) - len(diff))
    for i, c in enumerate(F_COEFFS):
        diff[i] -= c
    assert r4.divides_monic(u_sf, diff), (U, U_sf, v)
    coords = scorer.coords_of_u(U_sf)
    coords_U = scorer.coords_of_u(r4.primitive(U))
    gap = None if coords is None else (coords[4] + coords[5]) % 2
    new_span = None if coords is None else oc.f2_rank(base_coords + [coords])
    if coords is not None:
        assert (gap == 1) == (new_span == 6), (U, coords, new_span)
    # Res(u_sf_monic, v) exact via sympy rational resultant
    from sympy import Poly, symbols, resultant
    y = symbols('y')
    res_uv = resultant(
        Poly(sum(c * y ** i for i, c in enumerate(u_sf)), y),
        Poly(sum(c * y ** i for i, c in enumerate(v)), y), y)
    return dict(status='hit', U=U, U_sf=U_sf, facs=statuses, v=v,
                coords=coords, coords_U=coords_U, gap=gap,
                new_span=new_span, res_uv=res_uv, exact_norm_pass=True,
                nonseparable=any(e > 1 for _, e in facs))


def main():
    t0 = time.time()
    rng = np.random.default_rng(20261221)
    totals = {'B': sum(box_count(m, w) for m in range(5, 13)
                       for w in range(5, 9)),
              'C': sum(box_count(m, w) for m in range(5, 13)
                       for w in range(1, 5)),
              'C0': sum(c0_count(m) for m in range(1, 5))}
    assert totals == {'B': 49699584, 'C': 131392, 'C0': 544}, totals
    print(f'price R2-B cells={totals} total={sum(totals.values())}',
          flush=True)

    # subcells: (cell, m, w or None for C0), C+C0 first, B by degree
    if len(sys.argv) >= 2:
        cell = sys.argv[1]
        assert cell in totals, sys.argv
        if cell == 'C0':
            subcells = [('C0', int(sys.argv[2]), None)]
        else:
            subcells = [(cell, int(sys.argv[2]), int(sys.argv[3]))]
    else:
        subcells = ([('C', m, w) for m in range(5, 13)
                     for w in range(1, 5) if w <= m]
                    + [('C0', m, None) for m in range(1, 5)]
                    + [('B', m, w) for m in range(5, 13)
                       for w in range(5, 9) if w <= m])

    scorer = r4.Scorer()
    base_coords = []
    for name, u in KNOWN.items():
        c = scorer.coords_of_u(r4.primitive(u))
        assert c is not None and (c[4] + c[5]) % 2 == 0, (name, c)
        base_coords.append(c)
        print(f'base {name} coords={c} c5+c6=0', flush=True)
    assert oc.f2_rank(base_coords) == 5
    assert scorer.coords_of_u(D14) == [1, 1, 0, 1, 0, 0]
    assert scorer.coords_of_u(CRACK20) == [1, 1, 1, 1, 1, 1]

    # ---- controls (S5) ----
    planted = [('2Phi14', [2 * c for c in D14], [1, 1, 0, 1, 0, 0]),
               ('2crack20', [2 * c for c in CRACK20], [1, 1, 1, 1, 1, 1]),
               ('2y', [0, 2], scorer.coords_of_u([0, 1]))]
    mut_changed = 0
    for name, U, expect in planted:
        m = len(U) - 1
        assert not any(c % 2 for c in U[:-1]), (name, 'odd filter excl')
        row = np.array([U[:-1]], dtype=np.int8)
        assert len(root_screen_rows(m, row)) == 1, (name, 'root')
        assert len(norm_screen(row)) == 1, (name, 'norm')
        rec = exact_stage(U, scorer, base_coords)
        assert rec['status'] == 'hit', (name, rec)
        assert rec['coords'] == expect and rec['gap'] == 0, (name, rec)
        # mutation: drop a-factor, beta=(-1)^m z^m revU(z)
        beta = [0] * (2 * m + 1)
        for j, c in enumerate(U):
            beta[2 * m - j] = ((-1) ** m) * c
        if scorer.coords_of_beta(beta) != expect:
            mut_changed += 1
        print(f'control {name} U={U} v={rec["v"]} coords={rec["coords"]} '
              f'Res(u,v)={rec["res_uv"]}', flush=True)
    assert mut_changed >= 1, 'a-factor mutation invisible'
    assert scorer.coords_of_u([3 * c for c in D14]) == [1, 1, 0, 1, 0, 0]
    # f+2y mutation at Phi_11
    u11 = [Fraction(1)] * 11
    w_mut = remainder_mod_monic(T, u11)
    w_mut[1] += 2
    assert norm_frac(w_mut, u11) == 13573979
    assert not is_square_frac(Fraction(13573979))
    # resultant identity on D14 / crack20
    from sympy import Poly, symbols, resultant
    y = symbols('y')
    fpoly = Poly(sum(c * y ** i for i, c in enumerate(F_COEFFS)), y)
    for u, v in [(D14, exact_stage([2 * c for c in D14], scorer,
                                   base_coords)['v']),
                 (CRACK20, CRACK20_V)]:
        m = len(u) - 1
        res_uf = int(resultant(
            Poly(sum(c * y ** i for i, c in enumerate(u)), y), fpoly, y))
        res_uv = int(resultant(
            Poly(sum(c * y ** i for i, c in enumerate(u)), y),
            Poly(sum(c * y ** i for i, c in enumerate(v)), y), y))
        assert res_uv ** 2 == ((-1) ** m) * res_uf, (u, res_uv, res_uf)
    # screen vs brute + batch det vs exact norm + norm identity, random
    for m, w in ((9, 6), (12, 8), (7, 3)):
        A8 = assignments(w)
        rows = np.zeros((25, m), dtype=np.int8)
        for i in range(25):
            pos = sorted(rng.choice(np.arange(1, m), size=w - 1,
                                    replace=False)) if w > 1 else []
            rows[i, [0] + list(pos)] = A8[rng.integers(len(A8))]
        for row in rows[:10]:
            U = list(map(int, row)) + [2]
            assert (len(root_screen_rows(m, row[None, :])) == 1) \
                == brute_pass(U), U
        for p in (101, 103):
            part = rows.astype(np.int64) * pow(2, -1, p) % p
            got = crack19.batch_norm_mod_p(T, part, p)
            for row, g in zip(rows, got):
                U = list(map(int, row)) + [2]
                u = [Fraction(c, 2) for c in U[:-1]] + [Fraction(1)]
                exact = norm_frac(remainder_mod_monic(T, u), u)
                exact_mod = exact.numerator % p * pow(
                    exact.denominator % p, -1, p) % p
                assert int(g) == exact_mod, (U, p, g, exact)
        for row in rows[:5]:
            U = list(map(int, row)) + [2]
            u = [Fraction(c, 2) for c in U[:-1]] + [Fraction(1)]
            nrm = norm_frac(remainder_mod_monic(T, u), u)
            res = int(resultant(
                Poly(sum(c * y ** i for i, c in enumerate(U)), y),
                fpoly, y))
            assert nrm == Fraction(((-1) ** m) * res, 2 ** 37), (U, nrm)
            assert is_square_frac(nrm) == is_square_frac(
                Fraction(res * 2)), (U, nrm, res)
    print(f'self_test planted=1 a_generality=1 mutation_a_factor='
          f'{mut_changed} f_plus_2y_norm13573979=1 resultant_identity=1 '
          f'screen_eq_brute=1 batch_det_inv2_vs_exact=1 norm_identity=1 '
          f'base_span=5/6 elapsed={time.time() - t0:.1f}s', flush=True)

    hits, unresolved, ramified = [], [], []
    tot = dict(tested=0, root=0, norm=0, exact_norm_pass=0)
    executed, deferred = [], []
    rate = None
    for cell, m, w in subcells:
        expect = c0_count(m) if cell == 'C0' else box_count(m, w)
        if rate and tot['tested'] >= 1000000:
            proj = (time.time() - t0) + 1.15 * expect / rate
            if proj > TIME_BUDGET:
                deferred.append((cell, m, w, expect))
                print(f'  DEFER {cell} m={m} w={w} count={expect} '
                      f'projected={proj:.0f}s budget={TIME_BUDGET:.0f}s',
                      flush=True)
                continue
        cell_t0 = time.time()
        if cell == 'C0':
            rows_all = dense_rows(m)
            seen = len(rows_all)
            coeffs = root_screen_rows(m, rows_all)
        else:
            seen, surv = 0, []
            for tested, rows in sparse_survivors(m, w):
                seen += tested
                if len(rows):
                    surv.append(rows)
            assert seen == expect, (cell, m, w, seen, expect)
            coeffs = (np.concatenate(surv) if surv
                      else np.empty((0, m), dtype=np.int8))
        root_len = len(coeffs)
        coeffs = norm_screen(coeffs)
        tot['tested'] += seen
        tot['root'] += root_len
        tot['norm'] += len(coeffs)
        m_hits = 0
        for row in coeffs:
            U = list(map(int, row)) + [2]
            assert any(c % 2 for c in U[:-1]) and U[0] != 0
            rec = exact_stage(U, scorer, base_coords)
            if rec['exact_norm_pass']:
                tot['exact_norm_pass'] += 1
            if rec['status'] == 'hit':
                hits.append(rec)
                m_hits += 1
                print(f'    hit {cell} m={m} w={w} U={U} '
                      f'U_sf={rec["U_sf"]} facs={rec["facs"]} '
                      f'v={rec["v"]} coords={rec["coords"]} '
                      f'coords_U={rec["coords_U"]} '
                      f'c5+c6={rec["gap"]} '
                      f'Res(u,v)={rec["res_uv"]} '
                      f'new_span={rec["new_span"]}/6 '
                      f'nonseparable={rec["nonseparable"]}', flush=True)
            elif rec['status'] == 'unresolved':
                unresolved.append(rec)
                print(f'    UNRESOLVED {cell} m={m} w={w} U={U} '
                      f'facs={rec["facs"]}', flush=True)
            elif rec['status'] in ('ramified', 'ramified_other'):
                ramified.append(rec)
                print(f'    {rec["status"]} {cell} m={m} w={w} U={U} '
                      f'coords={rec.get("coords")}', flush=True)
        executed.append((cell, m, w))
        dt = time.time() - cell_t0
        if seen >= 100000:
            rate = seen / max(dt, 1e-9)
        print(f'  {cell} m={m} w={w} tested={seen} '
              f'root_survivors={root_len} norm_survivors={len(coeffs)} '
              f'hits={m_hits} rate={seen / max(dt, 1e-9):.0f}/s '
              f'elapsed={time.time() - t0:.1f}s', flush=True)

    raising = [h for h in hits if h['gap'] == 1]
    combined = oc.f2_rank(base_coords + [h['coords'] for h in hits
                                         if h['coords'] is not None])
    deferred_count = sum(d[3] for d in deferred)
    kill_b = 1 if (not raising and not deferred and not unresolved
                   and len(sys.argv) == 1) else 0
    print(f'RESULT crack62 C19_R2-B a=2 cells_executed={executed} '
          f'deferred={deferred} deferred_count={deferred_count} '
          f'tested={tot["tested"]} root_survivors={tot["root"]} '
          f'norm_survivors={tot["norm"]} '
          f'exact_norm_pass={tot["exact_norm_pass"]} '
          f'hits={len(hits)} raising_hits={len(raising)} '
          f'unresolved={len(unresolved)} ramified={len(ramified)} '
          f'span=5/6->{combined}/6 '
          f'kill_R2B_deg_le12_w_le8_dense_deg_le4={kill_b} '
          f'grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0',
          flush=True)
    for h in hits:
        print(f'HIT_RECORD U={h["U"]} U_sf={h["U_sf"]} v={h["v"]} '
              f'coords={h["coords"]} c5+c6={h["gap"]} '
              f'Res(u,v)={h["res_uv"]}', flush=True)
    print('Friction footer: R2-B executed as designed (C+C0 before B, '
          'odd-present disjointness, inv2 norm screen, a-factor in '
          'beta with mutation control); any deferred/unresolved cell '
          'named above is not killed (K2b), and this slot alone does '
          'not discharge K2a without R2-A deg13..18 w<=6; raising '
          'hit would still be iso-gated (isoUsed=1, kerDimUpper=7, '
          'GRH=1) plus saturation/Coleman/delta_class.')
    print(f'EXIT:0 elapsed={time.time() - t0:.1f}s')
    return 0


if __name__ == '__main__':
    sys.exit(main())
