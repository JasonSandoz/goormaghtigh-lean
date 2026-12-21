#!/usr/bin/env python3
"""Mumford box search for the remaining known-span gap, gap slices only.

Context (repo state, 2026-12-21): H2 open.  orbit_coords.py computed
Selmer coordinates of the cyclotomic orbit divisors D_d (families
A/B/C) at every slice t=3..19.  Known span (orbit divisors + D0) is
full at t=3..8,13,15, but a gap kerDim - span remains at

    t10:1  t11:1  t12:2  t14:2  t16:2  t17:2  t18:2  t19:3

(kerDim from the exported, GRH-conditional-ambient Selmer kernel;
isoUsed t16/t17=2, t19=1, so kerDimUpper gaps are larger there).
crack4.py searched degree-2 Mumford pairs |a|,|b|<=50 only at
t7/t8/C13 (calibration) and t17/t18/C19, finding only cyclotomic
u=Phi_3/Phi_6.  This script asks whether *small* rational divisors
outside the orbit families fill any of the remaining gap, searching
three exact spaces at the eight gap slices:

1. v-first factor search (generalises orbit families A/B/C, which are
   v=1, 2y+1, 2y^(d/3)+1): for small v(y), factor v^2 - f_t over Z
   (sympy factor_list, exact).  Every irreducible factor u (exponent
   1) gives a rational divisor class D_u = sum_{(r,v(r))} - deg(u)*inf
   with u | v^2 - f_t.  v space: sparse c*y^k + d with
   c in {+-1,+-2}, d in [-2,2], k <= t, plus all quadratics with
   coefficients in [-1,1] and linears with coefficients in [-3,3].
   Calibration: sum of D_u over all factors (with multiplicity) is
   div(X - v) = 0 in J(Q), checked in local coordinates per v.
2. Degree-2 Mumford box |a|,|b| <= 200 (crack4 was 50, and never ran
   at t10..t16): u = y^2+a*y+b separable, exact norm/trace square
   test for v = c*y+d (crack4.solve_v), every hit verified by
   polynomial division.  Remainder f_t mod u via binary powering in
   the quadratic algebra + geometric-sum solve (u(1)=0 line falls
   back to the O(t) recurrence).
3. Degree-3 box |coeffs| <= 16, degree-4 box |coeffs| <= 8 and
   degree-5 box |coeffs| <= 3 for
   monic u: w = f_t mod u must be a square in Q[y]/(u), so Norm(w)
   (exact determinant of multiplication-by-w) must be a nonnegative
   rational square -- a strong exact filter.  Candidates passing it
   are reconstructed by solving v^2 = w (sympy, exact) and verified
   by division; w = 0 (ramified, u | f_t) is flagged separately.

Coordinates: delta(D_u) = (-1)^m u(theta), theta = 1/z, m = deg u,
so mod squares delta = (-1)^m * rev_u(z) * (z if m odd else 1),
rev_u the reciprocal polynomial of monic u (orbit phi even recovers
orbit_coords' revPhi_d; u=y recovers delta(D0) = -z, asserted).
Local square-class coordinates at P2 and kernel coordinates via the
exported pairing/sigma matrices reuse orbit_coords.py machinery
verbatim (LocalRing, f2_solve); D0 and orbit-span calibrations are
re-asserted per slice before any hit is scored.  A hit counts only
if it raises the local-coordinate span dimension above the orbit
span (kernel-coordinate span reported alongside when the delta lies
in the exported ambient/kernel span; outside-ambient deltas are
reported, not forced -- cf. the t9 defect in orbit_coords).

Ceiling, whole: absence in these boxes proves nothing -- extra
generators may need Mumford degree up to g=t-1 with large
coefficients (t9's D1 had degree 8).  Presence would still owe
saturation, cond2 for enlarged Gamma, and Coleman fusion.
delta_paid=0, closes=0, GRH labels unchanged either way.
Light only: exact integer/rational arithmetic, sympy factorisation
of small-coefficient polynomials degree <= 2t.  No git, no Lean,
no heavy CAS, no nfhilbert.
"""
import itertools
import os
import sys
import time
from fractions import Fraction
from math import isqrt

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))

import orbit_coords as oc          # noqa: E402  (machinery, no side effects)
from crack4 import solve_v, verify_divides, remainder_mod_quad  # noqa: E402
from sympy import Poly, symbols, factor_list  # noqa: E402

Y = symbols('y')
GAP_SLICES = [10, 11, 12, 14, 16, 17, 18, 19]
BOX2 = 200
BOX3 = 16
BOX4 = 8
BOX5 = 3


def f_coeffs(t):
    return [1] + [4] * (2 * t - 1)


def is_square_int(n):
    if n < 0:
        return None
    r = isqrt(n)
    return r if r * r == n else None


# ---------- per-slice coordinate context (orbit_coords machinery) ----------
class Slice:
    def __init__(self, t):
        self.t = t
        e = oc.load_export(t)
        self.export = e
        self.ring = oc.LocalRing(t)
        sigma = e['stollSigma']
        kernel_basis = e.get('kernelBasis') or e['kernelCert']['kernelBasis']
        self.ker_dim = len(kernel_basis[0])
        self.d0_coords = e.get('d0Coords') or sigma['d0Coords']
        ambient = [oc.coeffs_from_export_row(r)
                   for r in e['ambientGeneratorCoeffs']]
        self.amb_dim = len(ambient)
        self.pair_mat = sigma['sigmaPairingMatrix']
        self.sigma_mat = sigma['sigmaMatrix']
        assert oc.mat_mul(self.pair_mat, kernel_basis) == self.sigma_mat, t
        amb_coords = [self.ring.coords_of_poly(g) for g in ambient]
        self.local_dim = 2 * t + 1
        self.aamb = [[amb_coords[j][i] for j in range(self.amb_dim)]
                     for i in range(self.local_dim)]
        self._beta_cache = {}
        # orbit span (recomputed, not trusted from summary)
        self.orbit_local = []
        self.orbit_kernel = []
        for d in sorted(oc.orbit_families(t)):
            beta = oc.cyclo(d)[::-1]
            local, kernel = self.coords_of_beta(beta)
            assert kernel is not None, (t, d, 'orbit delta outside kernel')
            self.orbit_local.append(local)
            self.orbit_kernel.append(kernel)
        d0_local, d0_kernel = self.coords_of_beta([0, -1])
        assert d0_kernel == self.d0_coords, (t, d0_kernel, self.d0_coords)
        self.d0_local = d0_local
        self.span_local = oc.f2_rank([d0_local] + self.orbit_local)
        self.span_kernel = oc.f2_rank([self.d0_coords] + self.orbit_kernel)
        assert self.span_local == self.span_kernel, t
        self.gap = self.ker_dim - self.span_kernel

    def coords_of_beta(self, beta):
        """(local coords, kernel coords or None) for delta = beta(z)."""
        key = tuple(beta)
        if key in self._beta_cache:
            return self._beta_cache[key]
        local = self.ring.coords_of_poly(beta)
        sol = oc.f2_solve(self.aamb, local)
        if sol is None:
            out = (local, None)         # outside exported ambient span
        else:
            pairing = oc.mat_vec(self.pair_mat, sol[0])
            sol_c = oc.f2_solve(self.sigma_mat, pairing)
            out = (local, None if sol_c is None else sol_c[0])
        self._beta_cache[key] = out
        return out

    def beta_of_u(self, u_coeffs):
        """delta mod squares for monic u (coeffs low->high, Fractions)."""
        m = len(u_coeffs) - 1
        assert u_coeffs[-1] == 1
        rev = list(reversed(u_coeffs))
        beta = [(-1) ** m * c for c in rev]
        if m % 2 == 1:
            beta = [Fraction(0)] + beta      # multiply by z
        return beta

    def score_u(self, u_coeffs):
        """Local/kernel span dims if D_u is adjoined to orbit span."""
        local, kernel = self.coords_of_beta(self.beta_of_u(u_coeffs))
        new_local = oc.f2_rank([self.d0_local] + self.orbit_local + [local])
        new_kernel = None
        if kernel is not None:
            new_kernel = oc.f2_rank(
                [self.d0_coords] + self.orbit_kernel + [kernel])
        return local, kernel, new_local, new_kernel


# ---------- 1. v-first factor search ----------
def v_space(t):
    vs = set()
    for c in (-2, -1, 1, 2):
        for d in range(-2, 3):
            for k in range(0, t + 1):
                coeff = [0] * (k + 1)
                coeff[0] += d
                coeff[k] += c
                vs.add(tuple(coeff))
    for coeff in itertools.product(range(-1, 2), repeat=3):
        vs.add(coeff)
    for coeff in itertools.product(range(-3, 4), repeat=2):
        vs.add(coeff)
    vs.discard((0,))
    vs.discard((0, 0))
    vs.discard((0, 0, 0))
    return sorted(vs)


def search_v_first(sl):
    t = sl.t
    f = Poly(sum(c * Y ** i for i, c in enumerate(f_coeffs(t))), Y)
    seen_u = {}          # monic u tuple -> first v coeff tuple
    hits = []            # span-raising (u, v, new_local, new_kernel)
    n_v = n_factor = n_rel_checked = n_outside = 0
    for coeff in v_space(t):
        v = sum(c * Y ** i for i, c in enumerate(coeff))
        fl = factor_list(Poly(v * v - f.as_expr(), Y))
        n_v += 1
        # relation calibration: sum_e e*local(D_u) == 0 (div(X-v))
        rel = [0] * sl.local_dim
        for u_poly, e in fl[1]:
            deg = u_poly.degree()
            lc = u_poly.LC()
            monic = [Fraction(int(c), int(lc))
                     for c in u_poly.all_coeffs()[::-1]]
            local, kernel, new_local, new_kernel = sl.score_u(monic)
            n_factor += 1
            if e % 2 == 1:
                rel = [x ^ y for x, y in zip(rel, local)]
            if kernel is None:
                n_outside += 1
            key = tuple(monic)
            if key in seen_u:
                continue
            seen_u[key] = coeff
            if deg == 1 and monic == [Fraction(0), Fraction(1)]:
                continue                    # u = y, D0 itself
            if new_local > sl.span_local:
                hits.append((monic, coeff, deg, e, new_local, new_kernel))
        assert rel == [0] * sl.local_dim, (t, coeff, 'div(X-v) relation')
        n_rel_checked += 1
    return dict(n_v=n_v, n_factor=n_factor, n_distinct_u=len(seen_u),
                n_rel=n_rel_checked, n_outside=n_outside, hits=hits)


# ---------- 2. degree-2 Mumford box ----------
def quad_mul(p1, q1, p2, q2, a, b):
    return (p1 * q2 + q1 * p2 - a * p1 * p2, q1 * q2 - b * p1 * p2)


def remainder_quad_fast(t, a, b):
    """f_t mod (y^2+a*y+b) = A*y+B via geometric sum; None if u(1)=0."""
    if a + b + 1 == 0:
        return None
    # y^(2t) in the algebra
    rp, rq = 0, 1
    bp, bq = 1, 0
    k = 2 * t
    while k:
        if k & 1:
            rp, rq = quad_mul(rp, rq, bp, bq, a, b)
        bp, bq = quad_mul(bp, bq, bp, bq, a, b)
        k >>= 1
    # (y-1) S = y^(2t) - y, S = sum_{i=1}^{2t-1} y^i
    P, Q = rp - 1, rq
    assert (P + Q) % (a + b + 1) == 0
    p_s = -(P + Q) // (a + b + 1)
    q_s = -Q - b * p_s
    return 4 * p_s, 1 + 4 * q_s


def search_deg2(sl):
    t = sl.t
    hits = []
    tested = 0
    for a in range(-BOX2, BOX2 + 1):
        for b in range(-BOX2, BOX2 + 1):
            if a * a - 4 * b == 0:
                continue
            tested += 1
            rem = remainder_quad_fast(t, a, b)
            if rem is None:
                rem = remainder_mod_quad(t, a, b)
            A, B = rem
            for c, d in solve_v(a, b, A, B):
                assert verify_divides(t, a, b, c, d), (t, a, b, c, d)
                u = [Fraction(b), Fraction(a), Fraction(1)]
                local, kernel, new_local, new_kernel = sl.score_u(u)
                hits.append((a, b, c, d, new_local, new_kernel, kernel))
    return tested, hits


# ---------- 3. degree-3/4 Mumford boxes (norm-square filter) ----------
def remainder_mod_monic(t, u):
    """f_t mod monic u (coeffs low->high, ints) -> list length deg u."""
    m = len(u) - 1
    # y^k mod u, accumulated with f coefficients
    cur = [0] * m
    cur[0] = 1
    acc = [0] * m
    for coeff in f_coeffs(t):
        for i in range(m):
            acc[i] += coeff * cur[i]
        # cur *= y mod u
        top = cur[m - 1]
        nxt = [0] * m
        for i in range(m - 1, 0, -1):
            nxt[i] = cur[i - 1] - top * u[i]
        nxt[0] = -top * u[0]
        cur = nxt
    return acc


def mul_mod_monic(x, yv, u):
    m = len(u) - 1
    prod = [0] * (2 * m - 1)
    for i, xi in enumerate(x):
        if xi:
            for j, yj in enumerate(yv):
                if yj:
                    prod[i + j] += xi * yj
    for k in range(len(prod) - 1, m - 1, -1):
        c = prod[k]
        if c:
            for j in range(m):
                prod[k - m + j] -= c * u[j]
    return prod[:m]


def det_int(mat):
    """Bareiss determinant, exact."""
    n = len(mat)
    a = [row[:] for row in mat]
    sign = 1
    prev = 1
    for k in range(n - 1):
        if a[k][k] == 0:
            piv = next((i for i in range(k + 1, n) if a[i][k]), None)
            if piv is None:
                return 0
            a[k], a[piv] = a[piv], a[k]
            sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                a[i][j] = (a[i][j] * a[k][k] - a[i][k] * a[k][j]) // prev
        prev = a[k][k]
    return sign * a[n - 1][n - 1]


def norm_in_algebra(w, u):
    """Norm of w in Q[y]/(u): det of multiplication-by-w."""
    m = len(u) - 1
    cols = []
    cur = w[:]
    yv = [0] * m
    if m > 1:
        yv[1] = 1
    for _ in range(m):
        cols.append(cur)
        cur = mul_mod_monic(cur, yv, u)
    mat = [[cols[j][i] for j in range(m)] for i in range(m)]
    return det_int(mat)


def reconstruct_v_numeric(t, u, w):
    """Numeric sqrt in Q[y]/(u) + rational recognition; exact verify.
    Returns list of v coeff lists, or None if recognition fails."""
    import cmath
    import itertools as _it
    m = len(u) - 1
    # roots of u via numpy if available, else sympy nroots
    try:
        import numpy as np
        roots = [complex(r) for r in np.roots([float(c) for c in u[::-1]])]
    except Exception:
        from sympy import Poly as _P, nroots as _nr
        roots = [complex(r) for r in _nr(_P(sum(c * Y ** i for i, c in enumerate(u)), Y))]
    if len(roots) != m:
        return None
    # distinct roots?
    for i in range(m):
        for j in range(i + 1, m):
            if abs(roots[i] - roots[j]) < 1e-6:
                return None
    wvals = [sum(w[i] * r ** i for i in range(m)) for r in roots]
    sq = [cmath.sqrt(x) for x in wvals]
    out = []
    # Vandermonde inverse via numpy / manual Gaussian elimination
    for signs in _it.product([1, -1], repeat=m):
        vals = [s * x for s, x in zip(signs, sq)]
        # solve sum_i v_i r^i = vals (complex linear system, m<=4)
        A = [[r ** i for i in range(m)] + [vals[k]]
             for k, r in enumerate(roots)]
        ok = True
        for col in range(m):
            piv = max(range(col, m), key=lambda rr: abs(A[rr][col]))
            if abs(A[piv][col]) < 1e-9:
                ok = False
                break
            A[col], A[piv] = A[piv], A[col]
            for rr in range(m):
                if rr != col:
                    factor = A[rr][col] / A[col][col]
                    for cc in range(col, m + 1):
                        A[rr][cc] -= factor * A[col][cc]
        if not ok:
            continue
        coeffs = []
        for i in range(m):
            val = A[i][m] / A[i][i]
            if abs(val.imag) > 1e-6:
                ok = False
                break
            coeffs.append(Fraction(val.real).limit_denominator(1000))
        if not ok:
            continue
        if mul_mod_monic(coeffs, coeffs, u) == [Fraction(x) for x in w]:
            if coeffs not in out:
                out.append(coeffs)
    return out


def reconstruct_v(t, u, w):
    """Solve v^2 = w in Q[y]/(u); numeric+recognition, sympy fallback."""
    numeric = reconstruct_v_numeric(t, u, w)
    if numeric:
        # exact division verification, same as sympy path below
        m = len(u) - 1
        for coeffs in numeric:
            num = [Fraction(-c) for c in f_coeffs(t)]
            for i, xi in enumerate(coeffs):
                for j, xj in enumerate(coeffs):
                    if i + j >= len(num):
                        num += [Fraction(0)] * (i + j - len(num) + 1)
                    num[i + j] += xi * xj
            rem = num[:]
            for k in range(len(rem) - 1, m - 1, -1):
                c = rem[k]
                if c:
                    for j in range(m + 1):
                        rem[k - m + j] -= c * u[j]
            assert all(x == 0 for x in rem[:m]), (t, u, coeffs)
        return numeric
    from sympy import symbols as syms, solve as sym_solve, Rational
    m = len(u) - 1
    xs = syms('x0:%d' % m)
    v = list(xs)
    sq = mul_mod_monic(v, v, u)     # symbolic entries, same reduction
    eqs = [sq[i] - w[i] for i in range(m)]
    sols = sym_solve(eqs, xs, dict=True)
    out = []
    for s in sols:
        coeffs = []
        ok = True
        for x in xs:
            val = s.get(x, x)
            if not val.is_rational:
                ok = False
                break
            coeffs.append(Fraction(int(Rational(val).p),
                                   int(Rational(val).q)))
        if ok:
            # verify by division: u | v^2 - f_t over Q
            num = [Fraction(-c) for c in f_coeffs(t)]
            for i, xi in enumerate(coeffs):
                for j, xj in enumerate(coeffs):
                    if i + j >= len(num):
                        num += [Fraction(0)] * (i + j - len(num) + 1)
                    num[i + j] += xi * xj
            rem = num[:]
            for k in range(len(rem) - 1, m - 1, -1):
                c = rem[k]
                if c:
                    for j in range(m + 1):
                        rem[k - m + j] -= c * u[j]
            assert all(x == 0 for x in rem[:m]), (t, u, coeffs)
            out.append(coeffs)
    return out


def search_deg_m(sl, m, box):
    t = sl.t
    tested = norm_pass = 0
    hits = []
    for coeffs in itertools.product(range(-box, box + 1), repeat=m):
        if coeffs[0] == 0:
            continue    # y factor: components already searched / D0 multiples
        u = list(coeffs) + [1]
        tested += 1
        w = remainder_mod_monic(t, u)
        if all(x == 0 for x in w):
            hits.append((u, 'ramified_w0', None, None, None))
            continue
        nrm = norm_in_algebra(w, u)
        if is_square_int(nrm) is None:
            continue
        norm_pass += 1
        # reducible / nonseparable u: components are lower-degree
        # divisors (searched in smaller boxes) or D0 multiples; only
        # irreducible u can give a genuinely new degree-m class here.
        fl = factor_list(Poly(sum(c * Y ** i for i, c in enumerate(u)), Y))
        if len(fl[1]) != 1 or fl[1][0][1] != 1:
            continue
        for v in reconstruct_v(t, u, w):
            uf = [Fraction(c) for c in u]
            local, kernel, new_local, new_kernel = sl.score_u(uf)
            hits.append((u, v, new_local, new_kernel, kernel))
    return tested, norm_pass, hits


def main():
    t_start = time.time()
    # self-tests: beta formula calibrations + fast remainder vs crack4
    for t in GAP_SLICES:
        for a, b in [(1, 1), (-1, 1), (3, -5), (0, -2), (7, 3), (-4, -3)]:
            fast = remainder_quad_fast(t, a, b)
            slow = remainder_mod_quad(t, a, b)
            assert fast == slow, (t, a, b, fast, slow)
    # norm self-test: Norm(y) in Q[y]/(u) = (-1)^m u(0)
    for u in ([2, -3, 1], [5, 0, -2, 1], [-7, 1, 0, 0, 1]):
        m = len(u) - 1
        yv = [0] * m
        yv[1] = 1
        assert norm_in_algebra(yv, u) == (-1) ** m * u[0], u
    print('self_test fast_remainder=1 norm_y=1 slices=%s' % GAP_SLICES)

    slices = [int(x) for x in sys.argv[1:]] or GAP_SLICES
    summary = {}
    for t in slices:
        sl = Slice(t)
        print(f't={t} kerDim={sl.ker_dim} isoUsed={sl.export.get("isoUsed")} '
              f'orbit_span={sl.span_kernel} gap={sl.gap}')
        vf = search_v_first(sl)
        print(f'  v_first n_v={vf["n_v"]} factors={vf["n_factor"]} '
              f'distinct_u={vf["n_distinct_u"]} rel_checked={vf["n_rel"]} '
              f'outside_kernel={vf["n_outside"]} span_hits={len(vf["hits"])}')
        for monic, coeff, deg, e, nl, nk in vf['hits']:
            print(f'    HIT t={t} deg={deg} exp={e} u={monic} v_coeffs={coeff} '
                  f'new_local_span={nl} new_kernel_span={nk}')
        tested2, hits2 = search_deg2(sl)
        raising2 = [h for h in hits2 if h[4] > sl.span_local]
        print(f'  deg2 box={BOX2} tested={tested2} hits={len(hits2)} '
              f'span_raising={len(raising2)}')
        for a, b, c, d, nl, nk, kc in hits2:
            print(f'    deg2 t={t} u=y^2+({a})y+({b}) v=({c})y+({d}) '
                  f'new_local_span={nl} new_kernel_span={nk} coords={kc}')
        tested3, np3, hits3 = search_deg_m(sl, 3, BOX3)
        raising3 = [h for h in hits3 if h[2] is not None and h[2] > sl.span_local]
        print(f'  deg3 box={BOX3} tested={tested3} norm_pass={np3} '
              f'hits={len(hits3)} span_raising={len(raising3)}')
        for h in hits3:
            print(f'    deg3 t={t} {h}')
        tested4, np4, hits4 = search_deg_m(sl, 4, BOX4)
        raising4 = [h for h in hits4 if h[2] is not None and h[2] > sl.span_local]
        print(f'  deg4 box={BOX4} tested={tested4} norm_pass={np4} '
              f'hits={len(hits4)} span_raising={len(raising4)}')
        for h in hits4:
            print(f'    deg4 t={t} {h}')
        tested5, np5, hits5 = search_deg_m(sl, 5, BOX5)
        raising5 = [h for h in hits5 if h[2] is not None and h[2] > sl.span_local]
        print(f'  deg5 box={BOX5} tested={tested5} norm_pass={np5} '
              f'hits={len(hits5)} span_raising={len(raising5)}')
        for h in hits5:
            print(f'    deg5 t={t} {h}')
        summary[t] = dict(gap=sl.gap, span=sl.span_kernel, ker=sl.ker_dim,
                          vf_hits=len(vf['hits']), deg2_hits=len(hits2),
                          deg2_raising=len(raising2),
                          deg3_hits=len(hits3), deg3_raising=len(raising3),
                          deg4_hits=len(hits4), deg4_raising=len(raising4),
                          deg5_hits=len(hits5), deg5_raising=len(raising5))
        print(f'  elapsed={time.time() - t_start:.1f}s')

    total_raising = sum(s['vf_hits'] + s['deg2_raising'] + s['deg3_raising']
                        + s['deg4_raising'] + s['deg5_raising']
                        for s in summary.values())
    print('RESULT mumford_gap '
          + ' '.join(f"t{t}:span{summary[t]['span']}/ker{summary[t]['ker']}"
                     f"/gap{summary[t]['gap']}" for t in slices)
          + f' box2={BOX2} box3={BOX3} box4={BOX4} box5={BOX5}'
          + f' span_raising_hits={total_raising}'
          + ' delta_paid=0 closes=0 grh_labels_whole=1')
    print('Friction footer: gap slices were quoted from orbit span vs '
          'exported kerDim, but small-divisor search space had only been '
          'run at t17-t19 degree 2 box 50 (crack4); a gap claim must '
          'state which Mumford boxes / v-first factor spaces were searched '
          'at that slice and score every hit by local-coordinate span '
          'against the orbit span, never by hit count alone (cyclotomic '
          'hits are already counted). Saturation, cond2, Coleman remain '
          'owed before rank-equality or Sha claims.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
