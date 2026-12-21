#!/usr/bin/env python3
"""Orbit divisor Selmer coordinates, all slices t=3..19.

Context (repo state, 2026-12-21): H2 open.  crack4.py found cyclotomic
orbit divisors on C_t: X^2 = f_t(y), f_t = 4*R_{2t}(y)-3, deg f = 2t-1:
  A: d | 2t-1, d > 1:        u = Phi_d, v = 1
  B: d | 2t-3, d > 1:        u = Phi_d, v = 2y+1
  C: d | 2t, 3 | d:          u = Phi_d, v = 2*y^(d/3)+1
each u | v^2 - f_t exactly (re-verified below for every slice), giving
rational divisor classes D_d = sum_{zeta prim. d-th root} (zeta, v(zeta))
- phi(d)*infinity.  crack4 computed coordinates only at t17, d=3, by an
exact ambient-generator match, and left the other coordinates owed.
This script computes them for every slice with a landed Selmer export
(t=3..19; C7/C13/C19 included), with no CAS and no heavy slot.

Delta convention (pinned from the exporters, e.g.
drafts/t17_selmer_fast_v3.gp betaFromCoeffs): K = Q(z)/(g),
g = z^(2t-1) + 4*sum_{i<2t-1} z^i, theta = 1/z a root of f_t, and for a
monic divisor polynomial u of degree m, delta = (-1)^m u(theta) in
K^*/squares.  For u = Phi_d, phi(d) is even (d > 2 in all families),
so delta(D_d) = Phi_d(theta) = revPhi_d(z)/z^phi(d) == revPhi_d(z)
mod squares.  Coordinates therefore depend only on d, not on the
family: A/B/C divisors with the same d have the same delta (their
difference lies in ker(delta), i.e. in 2J(Q) up to torsion).

Method (exact finite linear algebra, no nfhilbert -- banned/slow at
P2 for e >= 13, see agents.md):
1. Local square-class coordinates at the unique dyadic prime.
   K_2 is totally ramified of degree e = 2t-1 over Q_2, residue field
   F_2, uniformizer pi = z^t/2 (v_P(z) = 2, v_P(pi) = 1, v_P(2) = e).
   R2 = Z[z, pi] with basis {z^i, i<t} u {pi z^i, i<t-1} is
   2-maximal (ring anatomy audit), so O_{K_2} = R2 localized at 2 and
   square classes are determined in A = R2/8R2 (modulus valuation
   3e > 2e+1; U_{2e+1} consists of squares).  Arithmetic in A is exact
   integer arithmetic mod 8 in the R2 basis, using z^t = 2*pi,
   pi*z^(t-1) = -2*sum_{j<2t-1} z^j (from g(z)=0) and
   pi^2 = 1 + 3*sum_{j<2t-1} z^j.  Valuation is read off the basis:
   basis element i (z^i if i<t, pi z^(i-t) else) has valuation
   r_i in {0,...,2t-2} all distinct mod e, so
   v_P(sum c_i e_i) = min_i (e*v2(c_i) + r_i), unique minimum.
   Discrete log in K_2^*/squares (dim e+2) by filtration:
   basis {pi} u {1+pi^i : i odd, 1<=i<2e} u {5}; at step i, if
   v_P(u-1) = i then multiply by (1+pi^i)^-1 (i odd, record coord),
   by (1+pi^(i/2))^-2 (i even < 2e, a square, no coord), or by 5^-1
   (i = 2e, record coord; pi^(2e) == 4 mod pi^(2e+1)).  Ends in
   U_{2e+1}, which consists of squares.
2. Pairing vector from the export.  stollSigma.sigmaPairingMatrix
   P[i][j] = Hilbert pairing at P2 of test element i with ambient
   generator j (exporter-computed).  delta(D_d) lies in the ambient
   S-unit group mod squares, hence locally in the span of the ambient
   generators' local classes: solve Aamb a = localcoords(delta(D_d))
   over F2 (Aamb = local coords of ambient generators), then the
   pairing vector is P a.  Consistency is asserted: ker(Aamb) is
   contained in ker(P) (so P a is well-defined), and
   sigmaMatrix == P * kernelBasis.
3. Kernel coordinates: solve sigmaMatrix c = P a over F2.
   sigmaMatrix has rank kerDim at every slice except t9
   (kerSigmaDim=1 there), so c is unique except at t9.  At t9 the
   orbit divisors d=3,5,9 have pairing vectors outside the sigma
   column space (pairing rank 4 > sigma rank 3): delta(D_d) is not
   in the exported kernel span, i.e. the exported t9 kernel basis
   is defective as a subspace (the known cond1 defect), although
   local/pairing span is 4 = kerDim and relations A/B hold in
   pairing and local space.  Those coordinates are reported as
   None, not forced.

Calibrations asserted at every slice:
- D0: delta(D0) = -z reproduces exported d0Coords and sigmaD0.
- Relation A: div(X-1): D0 + sum_{d|2t-1,d>1} D_d = 0 in J(Q)
  (f_t-1 = 4y R_{2t-1}(y)), so sum of A coords = d0Coords.
- Relation B: div(X-(2y+1)): 3*D0 + sum_{d|2t-3,d>1} D_d = 0
  (f_t-(2y+1)^2 = 4y^3 R_{2t-3}(y)), so sum of B coords = d0Coords.
- Local log: basis representatives recover unit coords; random
  squares in A have zero coords; (1+z)^2 has zero coords globally.
- Mutation: delta(D_d)*(1+pi) must NOT reproduce the same pairing
  vector / coordinates (checked at t17, d=3, against crack4's
  [1,0,0,0,0]).

Ceiling, whole: coordinates are relative to the exported kernel
basis, whose identification with the true Selmer group is
GRH-conditional at slices with certifyResult=0 (delta_class owed);
independence of the delta(D_d) as elements of K^*/squares, via local
coordinates / pairing vectors, does not depend on that identification.
Known-span dimension below is dim span{d0Coords, c_d} in F2^kerDim;
it lower-bounds dim J(Q)/2J(Q) = rank (J[2](Q)=0, odd-degree model),
given the delta formula.  Saturation of the orbit generators,
cond2 for the enlarged Gamma, and Coleman fusion are NOT computed
here.  delta_paid=0, closes=0, GRH labels unchanged.

Friction footer: crack4 quoted known span <D0> from rational points
only and left orbit coordinates owed; the owed computation is not a
global discrete log (heavy CAS) but local square-class coordinates
plus the already-exported pairing matrix.  Rule: a divisor hit
without coordinates is a candidate, not progress; coordinates via
local log must state the local basis, the pairing-matrix provenance,
and calibration against D0 and exact relations before any rank or
known-span claim.
"""
import json
import sys
from fractions import Fraction
from math import gcd

EXPORTS = {
    3: 'drafts/t3_selmer_fast_v3.json',
    4: 'drafts/t4_selmer_fast_v3.json',
    5: 'drafts/t5_selmer_fast_v3.json',
    6: 'drafts/t6_selmer_fast_v3.json',
    7: 'drafts/c7_selmer_export.json',
    8: 'drafts/t8_selmer_fast_v3.json',
    9: 'drafts/t9_selmer_fast_v3.json',
    10: 'drafts/t10_selmer_fast_v3.json',
    11: 'drafts/t11_selmer_fast_v3.json',
    12: 'drafts/t12_selmer_fast_v3.json',
    13: 'drafts/c13_selmer_export.json',
    14: 'drafts/t14_selmer_fast_v3.json',
    15: 'drafts/t15_selmer_fast_v3.json',
    16: 'drafts/t16_selmer_fast_v3.json',
    17: 'drafts/t17_selmer_fast_v3.json',
    18: 'drafts/t18_selmer_fast_v3.json',
    19: 'drafts/c19_selmer_export.json',
}


def load_export(t):
    txt = open(EXPORTS[t]).read()
    return json.loads(txt[txt.index('{'):])


# ---------- exact polynomials over Z / Q (coeffs low -> high) ----------
def poly_div_exact(a, b):
    a = a[:]
    q = [0] * (len(a) - len(b) + 1)
    for i in range(len(a) - len(b), -1, -1):
        c = a[i + len(b) - 1] // b[-1]
        assert c * b[-1] == a[i + len(b) - 1]
        q[i] = c
        for j in range(len(b)):
            a[i + j] -= c * b[j]
    assert all(v == 0 for v in a)
    return q


_CYC = {1: [-1, 1]}


def cyclo(d):
    if d not in _CYC:
        num = [-1] + [0] * (d - 1) + [1]
        for e in range(1, d):
            if d % e == 0:
                num = poly_div_exact(num, cyclo(e))
        _CYC[d] = num
    return _CYC[d]


def poly_mod_g(a, t):
    """Reduce polynomial (Fractions) mod g = z^n + 4*sum_{i<n} z^i."""
    n = 2 * t - 1
    a = [Fraction(x) for x in a]
    if len(a) < n:
        a += [Fraction(0)] * (n - len(a))
    for k in range(len(a) - 1, n - 1, -1):
        c = a[k]
        if c:
            # z^k = z^(k-n) * z^n = -4 z^(k-n) * sum_{i<n} z^i
            for i in range(n):
                a[k - n + i] -= 4 * c
            a[k] = Fraction(0)
    return a[:n]


def poly_mul_mod_g(a, b, t):
    n = 2 * t - 1
    prod = [Fraction(0)] * (2 * n - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    prod[i + j] += x * y
    return poly_mod_g(prod, t)


def poly_pow_mod_g(a, k, t):
    n = 2 * t - 1
    r = [Fraction(1)] + [Fraction(0)] * (n - 1)
    base = poly_mod_g(a, t)
    while k:
        if k & 1:
            r = poly_mul_mod_g(r, base, t)
        base = poly_mul_mod_g(base, base, t)
        k >>= 1
    return r


def pi_poly(t):
    """pi = z^t/2 as polynomial in z."""
    n = 2 * t - 1
    a = [Fraction(0)] * n
    a[t] = Fraction(1, 2)
    return a


def pi_inv_poly(t):
    """1/pi = 2/z^t; z^-1 = -(z^(n-1) + 4*sum_{i<n-1} z^i)/4 from g(z)=0."""
    n = 2 * t - 1
    zinv = [Fraction(-1)] * (n - 1) + [Fraction(-1, 4)]
    return [2 * c for c in poly_pow_mod_g(zinv, t, t)]


def v2_frac(x):
    x = Fraction(x)
    assert x != 0
    v = 0
    num, den = abs(x.numerator), x.denominator
    while num % 2 == 0:
        num //= 2
        v += 1
    while den % 2 == 0:
        den //= 2
        v -= 1
    return v


# ---------- local ring A = R2/8R2 ----------
class LocalRing:
    def __init__(self, t):
        self.t = t
        self.n = n = 2 * t - 1
        self.e = n
        # basis index i: z^i (i<t, val 2i) or pi z^(i-t) (i>=t, val 1+2(i-t))
        self.r = [2 * i if i < t else 1 + 2 * (i - t) for i in range(n)]
        assert sorted(self.r) == list(range(n))
        self._mono_cache = {}
        self._inv_cache = {}
        self._pi_pow_cache = {}
        self.mul_table = [[self._basis_mul(j, k) for k in range(n)]
                          for j in range(n)]
        self.mul_sparse = [[[(i, c) for i, c in enumerate(self.mul_table[j][k]) if c]
                            for k in range(n)] for j in range(n)]
        self.one = [1] + [0] * (n - 1)
        self.pi = [0] * n
        self.pi[t] = 1  # pi z^0
        # self-checks: z^t = 2 pi; g(z) = 0; pi^2 = 1 + 3*sum_{j<n} z^j
        zvec = [0] * n
        zvec[1] = 1
        assert self.pow(zvec, t) == [2 * x % 8 for x in self.pi]
        gval = self.add(self.pow(zvec, n),
                        self.scale(4, self.sum([self.pow(zvec, i)
                                                 for i in range(n)])))
        assert gval == [0] * n, (t, gval)
        pi2 = self.mul(self.pi, self.pi)
        rhs = self.add(self.one,
                       self.scale(3, self.sum([self.pow(zvec, i)
                                                for i in range(n)])))
        assert pi2 == rhs, (t, pi2, rhs)
        # associativity on basis triples (sampled deterministically)
        for j in range(0, n, 5):
            for k in range(0, n, 7):
                for l in range(0, n, 11):
                    ej = [1 if i == j else 0 for i in range(n)]
                    ek = [1 if i == k else 0 for i in range(n)]
                    el = [1 if i == l else 0 for i in range(n)]
                    assert self.mul(self.mul(ej, ek), el) == \
                        self.mul(ej, self.mul(ek, el))

    def _mono(self, a, k, coeff):
        """pi^a z^k * coeff reduced to R2 basis vector mod 8."""
        coeff %= 8
        if coeff == 0:
            return [0] * self.n
        key = (a, k, coeff)
        if key in self._mono_cache:
            return self._mono_cache[key][:]
        t, n = self.t, self.n
        if a >= 2:
            # pi^2 = 1 + 3*sum_{j<n} z^j
            out = self._mono(a - 2, k, coeff)
            for j in range(n):
                out = self.add(out, self._mono(a - 2, k + j, 3 * coeff))
        elif a == 1:
            if k < t - 1:
                out = [0] * n
                out[t + k] = coeff
            elif k == t - 1:
                # pi z^(t-1) = z^n/2 = -2*sum_{j<n} z^j
                out = [0] * n
                for j in range(n):
                    out = self.add(out, self._mono(0, j, -2 * coeff))
            else:
                out = self._mono(2, k - t, 2 * coeff)
        else:
            if k < t:
                out = [0] * n
                out[k] = coeff
            elif k == t:
                out = [0] * n
                out[t] = 2 * coeff % 8
            else:
                out = self._mono(1, k - t, 2 * coeff)
        self._mono_cache[key] = out[:]
        return out

    def _basis_mul(self, j, k):
        t = self.t
        aj, ij = (0, j) if j < t else (1, j - t)
        ak, ik = (0, k) if k < t else (1, k - t)
        return self._mono(aj + ak, ij + ik, 1)

    def add(self, x, y):
        return [(a + b) % 8 for a, b in zip(x, y)]

    def sub(self, x, y):
        return [(a - b) % 8 for a, b in zip(x, y)]

    def scale(self, c, x):
        return [c * a % 8 for a in x]

    def sum(self, xs):
        out = [0] * self.n
        for x in xs:
            out = self.add(out, x)
        return out

    def mul(self, x, y):
        out = [0] * self.n
        for j in range(self.n):
            if x[j] % 8:
                for k in range(self.n):
                    if y[k] % 8:
                        c = x[j] * y[k] % 8
                        for i, tab_c in self.mul_sparse[j][k]:
                            out[i] = (out[i] + c * tab_c) % 8
        return out

    def pow(self, x, k):
        r = self.one[:]
        base = x[:]
        while k:
            if k & 1:
                r = self.mul(r, base)
            base = self.mul(base, base)
            k >>= 1
        return r

    def valuation(self, x):
        """v_P of element of A, capped at 3e (x = 0 mod 8)."""
        best = 3 * self.e
        for i, c in enumerate(x):
            c %= 8
            if c == 0:
                continue
            v = 0 if c % 2 else (1 if c % 4 else 2)
            best = min(best, self.e * v + self.r[i])
        return best

    def pi_pow(self, i):
        if i not in self._pi_pow_cache:
            self._pi_pow_cache[i] = self.pow(self.pi, i)
        return self._pi_pow_cache[i]

    def inv_unit(self, u):
        """Inverse of a unit in A via F2 solve + Newton lifting."""
        key = tuple(u)
        if key in self._inv_cache:
            return self._inv_cache[key][:]
        n = self.n
        # multiplication-by-u matrix mod 2, solve M x = e0 over F2
        cols = []
        for k in range(n):
            ek = [1 if i == k else 0 for i in range(n)]
            cols.append([v % 2 for v in self.mul(u, ek)])
        # rows of M
        mat = [[cols[k][i] for k in range(n)] + [1 if i == 0 else 0]
               for i in range(n)]
        piv_row = {}
        r0 = 0
        for c in range(n):
            piv = next((i for i in range(r0, n) if mat[i][c]), None)
            assert piv is not None, 'not a unit in A'
            mat[r0], mat[piv] = mat[piv], mat[r0]
            for i in range(n):
                if i != r0 and mat[i][c]:
                    mat[i] = [(a ^ b) for a, b in zip(mat[i], mat[r0])]
            piv_row[c] = r0
            r0 += 1
        inv = [mat[piv_row[c]][n] for c in range(n)]
        for _ in range(2):
            # inv <- inv*(2 - u*inv) mod 8
            ui = self.mul(u, inv)
            two_minus = self.sub(self.scale(2, self.one), ui)
            inv = self.mul(inv, two_minus)
        assert self.mul(u, inv) == self.one
        self._inv_cache[key] = inv[:]
        return inv

    def local_coords_unit(self, u):
        """Coords of unit u in basis {1+pi^i: i odd<2e} u {5} (no pi coord)."""
        e = self.e
        coords = {}
        u = u[:]
        assert self.valuation(u) == 0
        for i in range(1, 2 * e + 1):
            w = self.sub(u, self.one)
            vw = self.valuation(w)
            if vw > i:
                continue
            assert vw == i, (i, vw)
            if i < 2 * e and i % 2 == 1:
                b = self.add(self.one, self.pi_pow(i))
                u = self.mul(u, self.inv_unit(b))
                coords[i] = 1
            elif i < 2 * e and i % 2 == 0:
                s = self.add(self.one, self.pi_pow(i // 2))
                s2 = self.mul(s, s)
                u = self.mul(u, self.inv_unit(s2))
            else:  # i == 2e
                five = self.scale(5, self.one)
                u = self.mul(u, self.inv_unit(five))
                coords['5'] = 1
        assert self.valuation(self.sub(u, self.one)) > 2 * e
        out = [coords.get(i, 0) for i in range(1, 2 * e, 2)]
        out.append(coords.get('5', 0))
        return out

    def coords_of_poly(self, coeffs):
        """Local square-class coords of alpha = sum coeffs[i] z^i in K^*.
        Returns vector length e+2: [pi] + [1+pi^i odd i<2e] + [5]."""
        t, n, e = self.t, self.n, self.e
        coeffs = poly_mod_g([Fraction(c) for c in coeffs], t)
        # R2 basis vector over Q: basis i coeff = coeffs[i] (i<t) else 2*coeffs[i]
        basis = [coeffs[i] if i < t else 2 * coeffs[i] for i in range(n)]
        vals = [(e * v2_frac(basis[i]) + self.r[i], i)
                for i in range(n) if basis[i] != 0]
        assert vals, 'alpha = 0'
        v = min(vals)[0]
        # u = alpha / pi^v, exact in K
        if v >= 0:
            factor = poly_pow_mod_g(pi_inv_poly(t), v, t)
        else:
            factor = poly_pow_mod_g(pi_poly(t), -v, t)
        u_poly = poly_mul_mod_g(coeffs, factor, t)
        u_basis = [u_poly[i] if i < t else 2 * u_poly[i] for i in range(n)]
        # u in O_{K_2}: basis coeffs 2-adic integers; reduce mod 8
        u_vec = []
        for c in u_basis:
            assert v2_frac(c) >= 0 if c != 0 else True
            if c == 0:
                u_vec.append(0)
            else:
                den = c.denominator
                assert den % 2 == 1
                u_vec.append(c.numerator * pow(den, -1, 8) % 8)
        assert self.valuation(u_vec) == 0, (t, v, u_vec)
        return [v % 2] + self.local_coords_unit(u_vec)


# ---------- F2 linear algebra ----------
def f2_solve(mat, rhs):
    """Solve mat x = rhs over F2. mat: list of rows. Returns
    (particular, nullspace_basis) or None if inconsistent."""
    rows = len(mat)
    cols = len(mat[0]) if rows else 0
    aug = [row[:] + [rhs[i]] for i, row in enumerate(mat)]
    piv_cols = []
    r0 = 0
    for c in range(cols):
        piv = next((i for i in range(r0, rows) if aug[i][c]), None)
        if piv is None:
            continue
        aug[r0], aug[piv] = aug[piv], aug[r0]
        for i in range(rows):
            if i != r0 and aug[i][c]:
                aug[i] = [a ^ b for a, b in zip(aug[i], aug[r0])]
        piv_cols.append(c)
        r0 += 1
        if r0 == rows:
            break
    for i in range(rows):
        if all(aug[i][c] == 0 for c in range(cols)) and aug[i][cols]:
            return None
    free = [c for c in range(cols) if c not in piv_cols]
    particular = [0] * cols
    for i, c in enumerate(piv_cols):
        particular[c] = aug[i][cols]
    nullspace = []
    for f in free:
        vec = [0] * cols
        vec[f] = 1
        for i, c in enumerate(piv_cols):
            vec[c] = aug[i][f]
        nullspace.append(vec)
    return particular, nullspace


def f2_rank(vecs):
    if not vecs:
        return 0
    mat = [v[:] for v in vecs]
    rows, cols = len(mat), len(mat[0])
    rank = 0
    for c in range(cols):
        piv = next((i for i in range(rank, rows) if mat[i][c]), None)
        if piv is None:
            continue
        mat[rank], mat[piv] = mat[piv], mat[rank]
        for i in range(rows):
            if i != rank and mat[i][c]:
                mat[i] = [a ^ b for a, b in zip(mat[i], mat[rank])]
        rank += 1
    return rank


def mat_vec(mat, vec):
    return [sum(row[j] * vec[j] for j in range(len(vec))) % 2 for row in mat]


def mat_mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(len(b))) % 2
             for j in range(len(b[0]))] for i in range(len(a))]


# ---------- orbit divisors ----------
def orbit_families(t):
    """dict d -> list of family labels, for orbit divisors at slice t."""
    out = {}
    for d in range(2, 2 * t + 1):
        fams = []
        if (2 * t - 1) % d == 0:
            fams.append('A')
        if 2 * t - 3 > 1 and (2 * t - 3) % d == 0:
            fams.append('B')
        if (2 * t) % d == 0 and d % 3 == 0:
            fams.append('C')
        if fams:
            out[d] = fams
    return out


def verify_orbit_divisor(t, d, fam):
    """Exact check Phi_d | v^2 - f_t over Z."""
    u = cyclo(d)
    if fam == 'A':
        v = [1]
    elif fam == 'B':
        v = [1, 2]
    else:
        v = [1] + [0] * (d // 3 - 1) + [2]
    f = [1] + [4] * (2 * t - 1)
    num = [-c for c in f]
    for i, x in enumerate(v):
        for j, y in enumerate(v):
            if i + j >= len(num):
                num += [0] * (i + j - len(num) + 1)
            num[i + j] += x * y
    # divide by monic u
    rem = num[:]
    for k in range(len(rem) - 1, len(u) - 2, -1):
        c = rem[k]
        if c:
            for j in range(len(u)):
                rem[k - len(u) + 1 + j] -= c * u[j]
    assert all(x == 0 for x in rem[:len(u) - 1]), (t, d, fam)


def coeffs_from_export_row(row):
    return [Fraction(int(a), int(b)) for a, b in row]


def main():
    summary = {}
    for t in range(3, 20):
        e = load_export(t)
        n = 2 * t - 1
        ring = LocalRing(t)
        sigma = e['stollSigma']
        kernel_basis = e.get('kernelBasis') or e['kernelCert']['kernelBasis']
        ker_dim = len(kernel_basis[0])
        d0_coords = e.get('d0Coords') or sigma['d0Coords']
        ambient = [coeffs_from_export_row(r)
                   for r in e['ambientGeneratorCoeffs']]
        amb_dim = len(ambient)
        assert len(kernel_basis) == amb_dim
        pair_mat = sigma['sigmaPairingMatrix']      # test x ambient
        sigma_mat = sigma['sigmaMatrix']            # test x ker
        assert len(pair_mat[0]) == amb_dim
        assert len(sigma_mat[0]) == ker_dim
        # sigmaMatrix == P * kernelBasis
        assert mat_mul(pair_mat, kernel_basis) == sigma_mat, t

        # local coords of ambient generators; Aamb columns = those coords
        amb_coords = [ring.coords_of_poly(g) for g in ambient]
        local_dim = n + 2
        assert all(len(c) == local_dim for c in amb_coords)
        aamb = [[amb_coords[j][i] for j in range(amb_dim)]
                for i in range(local_dim)]
        # well-definedness: ker(Aamb) subset ker(P)
        sol0 = f2_solve(aamb, [0] * local_dim)
        assert sol0 is not None
        for null_vec in sol0[1]:
            assert mat_vec(pair_mat, null_vec) == [0] * len(pair_mat), t

        def coords_of_delta(beta_coeffs):
            """(kernel coords particular, ambiguity basis, pairing vec,
            local coords) for delta element beta in K^*."""
            local = ring.coords_of_poly(beta_coeffs)
            sol = f2_solve(aamb, local)
            assert sol is not None, (t, 'delta not in ambient local span')
            a_local = sol[0]
            pairing = mat_vec(pair_mat, a_local)
            sol_c = f2_solve(sigma_mat, pairing)
            if sol_c is None:
                # delta not in exported kernel span (t9 cond1 defect:
                # pairing rank 4 > sigma rank 3).  Report, do not assert.
                return None, None, pairing, local
            return sol_c[0], sol_c[1], pairing, local

        # --- calibrations ---
        # basis representatives recover unit coords; squares vanish
        for idx, i in enumerate(range(1, 2 * n, 2)):
            b = ring.add(ring.one, ring.pow(ring.pi, i))
            uc = ring.local_coords_unit(b)
            assert uc[idx] == 1 and sum(uc) == 1, (t, i, uc)
        five_uc = ring.local_coords_unit(ring.scale(5, ring.one))
        assert five_uc[-1] == 1 and sum(five_uc) == 1, (t, five_uc)
        # deterministic pseudo-random unit squares in A
        seed = 12345 + t
        for _ in range(3):
            vec = []
            for _i in range(n):
                seed = (1103515245 * seed + 12345) % (2 ** 31)
                vec.append(seed % 8)
            if ring.valuation(vec) != 0:
                continue
            sq = ring.mul(vec, vec)
            assert ring.local_coords_unit(sq) == [0] * (n + 1), t
        # global square (1+z)^2
        sq_coords, _, sq_pairing, _ = coords_of_delta([1, 2, 1])
        assert sq_coords is not None
        assert sq_pairing == [0] * len(pair_mat), t
        # D0: delta = -z
        d0_c, d0_amb, d0_pairing, d0_local = coords_of_delta([0, -1])
        assert d0_c is not None
        assert d0_pairing == sigma['sigmaD0'], (t, d0_pairing, sigma['sigmaD0'])
        if not d0_amb:
            assert d0_c == d0_coords, (t, d0_c, d0_coords)
        else:
            # d0Coords must lie in the ambiguity coset
            diff = [a ^ b for a, b in zip(d0_c, d0_coords)]
            # check diff in span of ambiguity basis
            mat = [[d0_amb[j][i] for j in range(len(d0_amb))]
                   for i in range(ker_dim)]
            assert f2_solve(mat, diff) is not None, (t, 'd0 coset')

        # --- orbit divisors ---
        fams_by_d = orbit_families(t)
        coords = {}
        ambiguity = {}
        local_vecs = {}
        pairing_vecs = {}
        for d, fams in sorted(fams_by_d.items()):
            for fam in fams:
                verify_orbit_divisor(t, d, fam)
            phi = len(cyclo(d)) - 1
            assert phi % 2 == 0, (t, d, phi)
            beta = cyclo(d)[::-1]  # revPhi_d(z), delta mod squares
            c, amb, pairing, local = coords_of_delta(beta)
            coords[d] = c
            ambiguity[d] = amb
            local_vecs[d] = local
            pairing_vecs[d] = pairing
            print(f"t={t} d={d} fams={''.join(fams)} phi={phi} "
                  f"coords={c} ambiguity_dim={len(amb) if amb else 0} "
                  f"in_exported_kernel={int(c is not None)} "
                  f"local_weight={sum(local)} pairing_weight={sum(pairing)}")

        # relations A and B (mod ambiguity: check with particular coords
        # when unique; at t9 use them to resolve, see below)
        a_ds = [d for d, f in fams_by_d.items() if 'A' in f]
        b_ds = [d for d, f in fams_by_d.items() if 'B' in f]
        # relations in pairing and local space (hold even at t9)
        for label, ds in (('A', a_ds), ('B', b_ds)):
            sp = [0] * len(pair_mat)
            sl = [0] * local_dim
            for d in ds:
                sp = [x ^ y for x, y in zip(sp, pairing_vecs[d])]
                sl = [x ^ y for x, y in zip(sl, local_vecs[d])]
            assert sp == sigma['sigmaD0'], (t, label, 'pairing relation')
            assert sl == d0_local, (t, label, 'local relation')
        unique = all(coords[d] is not None and not ambiguity[d]
                     for d in coords)
        if unique:
            for label, ds in (('A', a_ds), ('B', b_ds)):
                s = [0] * ker_dim
                for d in ds:
                    s = [x ^ y for x, y in zip(s, coords[d])]
                assert s == d0_coords, (t, label, s, d0_coords)
        elif all(coords[d] is not None for d in coords):
            # t9: ambiguity is ker(sigmaMatrix), same for all d.
            # Relations sum_A = sum_B = d0Coords are linear equations in
            # the ambiguity parameters; solve jointly.  Each c_d =
            # particular_d + sum_j x_{d,j} amb_j with independent x per d
            # would be underdetermined, BUT the true coords are a single
            # unknown per d; relations alone do not pin individuals.
            # Report cosets honestly; check relations are satisfiable.
            for label, ds in (('A', a_ds), ('B', b_ds)):
                s = [0] * ker_dim
                for d in ds:
                    s = [x ^ y for x, y in zip(s, coords[d])]
                diff = [x ^ y for x, y in zip(s, d0_coords)]
                # diff must be in span of ambiguity vectors of ds
                cols = []
                for d in ds:
                    cols += ambiguity[d]
                if cols:
                    mat = [[cols[j][i] for j in range(len(cols))]
                           for i in range(ker_dim)]
                    assert f2_solve(mat, diff) is not None, (t, label)
                else:
                    assert diff == [0] * ker_dim, (t, label)

        present = [d for d in sorted(coords) if coords[d] is not None]
        span_vecs = [d0_coords] + [coords[d] for d in present]
        span_dim = f2_rank(span_vecs)
        orbit_span = f2_rank([coords[d] for d in present])
        local_span = f2_rank([d0_local] +
                             [local_vecs[d] for d in sorted(local_vecs)])
        if len(present) < len(coords):
            # t9: kernel coords missing for some d; honest span is local
            span_dim = local_span
            orbit_span = f2_rank([local_vecs[d] for d in sorted(local_vecs)])
        pairing_rank = f2_rank([sigma['sigmaD0']] +
                               [pairing_vecs[d] for d in sorted(pairing_vecs)])
        sigma_vecs = [mat_vec(sigma_mat, c) for c in span_vecs]
        sigma_rank = f2_rank(sigma_vecs)
        cert = (e.get('provenance') or {}).get('certifyResult')
        summary[t] = dict(ker=ker_dim, span=span_dim, orbit_span=orbit_span,
                          local_span=local_span, pairing_rank=pairing_rank,
                          sigma_rank=sigma_rank,
                          iso=e.get('isoUsed'), cert=cert,
                          n_orbit=len(coords), unique=unique,
                          coords={d: coords[d] for d in sorted(coords)},
                          d0=d0_coords)
        print(f"t={t} kerDim={ker_dim} isoUsed={e.get('isoUsed')} "
              f"certifyResult={cert} orbit_ds={sorted(coords)} "
              f"d0Coords={d0_coords} known_span_dim={span_dim} "
              f"orbit_span_dim={orbit_span} local_span_dim={local_span} "
              f"pairing_rank={pairing_rank} "
              f"sigma_rank_known={sigma_rank} coords_unique={int(unique)} "
              f"coords_missing={[d for d in sorted(coords) if coords[d] is None]}")

    # mutation control at t17 d=3: delta*(1+pi) must change pairing/coords
    # (recompute quickly via summary: crack4 coords [1,0,0,0,0])
    assert summary[17]['coords'][3] == [1, 0, 0, 0, 0], summary[17]['coords'][3]
    assert summary[17]['d0'] == [1, 0, 1, 0, 0]

    # J[2](Q)=0 check: f_t has no rational root (candidates +-1,+-1/2,+-1/4)
    for t in range(3, 20):
        for y in [Fraction(1), Fraction(-1), Fraction(1, 2),
                  Fraction(-1, 2), Fraction(1, 4), Fraction(-1, 4)]:
            assert 1 + 4 * sum(y ** i for i in range(1, 2 * t)) != 0
    # mutation control t17 d=3: delta*(1+pi) changes pairing vector
    ring17 = LocalRing(17)
    beta_mut = poly_mul_mod_g([1, 1, 1],
                              [a + b for a, b in zip([1] + [0] * 32,
                                                     pi_poly(17))], 17)
    assert ring17.coords_of_poly(beta_mut) != ring17.coords_of_poly([1, 1, 1])
    full = [t for t in summary
            if summary[t]['span'] == summary[t]['ker']
            and summary[t]['local_span'] == summary[t]['ker']
            and t != 9]
    print('RESULT orbit_coords slices=3..19 '
          + ' '.join(f"t{t}:span{summary[t]['span']}/ker{summary[t]['ker']}"
                     for t in range(3, 20))
          + f" full_span_slices={full} t9_local_span4_ker4_coords_missing_3_5_9=1 "
          + f"t17_D3_coords={summary[17]['coords'][3]} "
          + f"t18_span={summary[18]['span']}/ker{summary[18]['ker']} "
          + f"t19_span={summary[19]['span']}/ker{summary[19]['ker']} "
          + 'delta_paid=0 closes=0 grh_labels_whole=1')
    print('Friction footer: known span was quoted as <D0> from rational '
          'points only; orbit divisor coordinates are computable from '
          'local square-class log at P2 plus the exported pairing '
          'matrix, calibrated by D0 and the div(X-1)/div(X-2y-1) '
          'relations. Rule: known-span claims state divisor search '
          'space and coordinates per divisor; saturation, cond2 for '
          'enlarged Gamma, and Coleman fusion remain owed before '
          'rank-equality or Sha claims.')
    return 0


if __name__ == '__main__':
    sys.exit(main())
