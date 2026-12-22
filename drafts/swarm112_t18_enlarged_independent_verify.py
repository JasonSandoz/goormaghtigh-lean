#!/usr/bin/env python3
"""Independent verifier: t18 enlarged-Gamma cond2 vacuity bridge binding.

Implements drafts/swarm112_t18_verifier_spec.md exactly.  The claim
under test is that the basis coordinates transcribed into the Lean
bridge file swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean really
are the delta-coordinates of the named Jacobian divisors (D0, orbit
divisors D3..D36, crack21_deg14, crack24_deg14; calibration
D33/D35/D36/crack21_deg15) on C18: X^2 = f18(y),
f18 = 1 + 4*sum_{i=1}^{35} y^i, in the computed (GRH-conditional)
Selmer kernel of drafts/t18_selmer_fast_v3.json, spanning F2^11, so
pi2(Gamma_enlarged) = im(sigma) (2048 = 2048) and Stoll cond2 is
vacuous for every q-set Y: tag im_eq_pi2Gamma_enlarged, q_computed=0.

Independence (spec section 4): AST guard on own imports (stdlib
ast/copy/hashlib/json/os/sys/fractions only; no producer/orbit/
mumford/crack/bridge-generator module, asserted also absent from
sys.modules).  Coords are recomputed from pinned (u,v) / orbit data,
never read from the producer artefact (its coords/pairings/
enumerations are claims under test, loaded only into the checker).
Disjoint implementations: cyclotomic Phi_d by Mobius product;
polynomial arithmetic by own Fraction convolution/long division;
dyadic local square-class log in A = R2/8R2 represented by
valuation-indexed basis coefficients (index r = 0..34, basis element
z^{r/2} for r even, pi*z^{(r-1)/2} for r odd, pi = z^18/2,
e = v_P(2) = 35) with multiplication lifted to exact integer
polynomial arithmetic in Q[z]/(g), g = z^35 + 4*sum_{i<35} z^i, and
filtration inverses by truncated geometric series in pi (same
mathematics as swarm105: basis {pi} u {1+pi^i: i odd < 2e} u {5},
no shared code); F2 linear algebra on integer bitmasks with
lowest-bit echelon pivots.

Delta convention pinned (spec section 4): for Mumford/orbit u of
degree m, beta = (-1)^m * rev(u), times z if m odd; delta(D0) = -z.
Local coords of beta via the dyadic log; ambient solve
Aamb*a = local against the export's ambient generators with
ker(Aamb) subset ker(P) checked (pairing P*a well-defined);
coords = unique c with sigmaMatrix*c = pairing (ker sigma = 0
checked).  D0 calibration against exported d0Coords/sigmaD0 is the
convention anchor; failure stops, signs are never flipped to fit.

Ceilings, whole: GRH=1 (certifyResult=0), Stage-1 not
true-annihilator, q_computed=0, delta_paid=0, closes=0 before and
after.  This verifier discharges only the external (u,v)->coords
claim and its binding to the Lean literals; the Lean EXIT:0 +
axioms gate, saturation, Coleman logs and delta_class remain
separate owed lanes.  Quotable only jointly, as
tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1 (never bare
"t18 cond2=1").

Writes (only on full pass) the section-3 artefact JSON atomically
(tmp + rename) and the accepting-run log ending in the RESULT line.
On any failure: labelled refusal, EXIT != 0, no artefact written;
pins/coords/labels are never edited to make it pass.

Friction footer: the producer artefact already carries everything a
verifier needs except independence, so the failure mode guarded
here is re-reading artefact coords/enumerations and checking them
against themselves, or importing the producer's local log and
inheriting a common-mode bug.  Smallest fixing rule, encoded above:
coords recomputed from pinned (u,v)/orbit data with disjoint
implementations, artefact values loaded only as claims, AST import
guard asserted in-code, Lean-literal binding included so the
verified claim attaches to the bridge file rather than to JSON.
"""
import ast
import copy
import hashlib
import json
import os
import sys
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)

# --- independence guard (spec section 4), before anything else ---
_BANNED = ("orbit_coords", "orbit_cond2", "mumford_gap", "crack21",
           "crack24", "gen_cond2_bridge",
           "swarm111_t18_enlarged_recompute")
_ALLOWED = {"ast", "copy", "hashlib", "json", "os", "sys", "fractions"}
_tree = ast.parse(open(os.path.abspath(__file__)).read())
_imported = set()
for _node in ast.walk(_tree):
    if isinstance(_node, ast.Import):
        _imported.update(a.name for a in _node.names)
    elif isinstance(_node, ast.ImportFrom):
        _imported.add(_node.module or "")
assert _imported <= _ALLOWED, ("non-stdlib import", _imported)
for _name in _imported:
    for _bad in _BANNED:
        assert _bad not in _name, ("producer import", _name)
    assert not _name.startswith("drafts"), ("drafts import", _name)
for _bad in _BANNED:
    assert _bad not in sys.modules, ("producer in sys.modules", _bad)
IMPORTED_MODULES = sorted(_imported)

# --- pinned inputs (spec section 2; refuse on mismatch, first) ---
SEL_PATH = "drafts/t18_selmer_fast_v3.json"
SEL_SHA = "4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850"
PROD_PATH = "drafts/swarm111_t18_orbit_cond2_verify.json"
PROD_SHA = "bfc8839c707b553482ce1d3205f5f0e369bd266099a463fe4448c052cdef808d"
LEAN_PATH = "drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean"
LEAN_SHA = "afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e"
LEAN_LINES = 5968
LEAN_BYTES = 1157405
ENUM_SHA = "a5bacb3458c1620a5bb47fb7a76067bb5b1cd99cc802c46c080ac9691c37d71b"
OUT_JSON = "drafts/swarm112_t18_enlarged_independent_verify.json"
OUT_LOG = "drafts/swarm112_t18_enlarged_independent_verify.log"
TAG = "im_eq_pi2Gamma_enlarged"
T = 18
KER = 11
LOCAL_DIM = 37

BASIS = ["D0", "D3", "D5", "D6", "D7", "D9", "D11", "D12", "D18",
         "crack21_deg14", "crack24_deg14"]
NONBASIS = ["D33", "D35", "D36", "crack21_deg15"]
ALL_NAMES = BASIS + NONBASIS
# swarm109 adjudicated crack21_deg15 coords are the claim; this
# erroneous header vector anywhere in the artefact is a refusal.
WRONG_CRACK21_15 = [0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 0]
# Orbit spec (section 5.3): d -> (families, phi(d)).
ORBIT_SPEC = {3: (["B", "C"], 2), 5: (["A"], 4), 6: (["C"], 2),
              7: (["A"], 6), 9: (["C"], 6), 11: (["B"], 10),
              12: (["C"], 4), 18: (["C"], 6), 33: (["B"], 20),
              35: (["A"], 24), 36: (["C"], 12)}
# Mumford pins (section 5.2), checked against the artefact.
MUMFORD_PINS = {
    "crack21_deg14": {
        "basis": True, "degree": 14,
        "u": [1, 1, 0, 1, 0, 0, 1, -1, 0, 0, 0, 1, 0, 0, 1],
        "v": [-1, 0, -2, -4, 0, -2, 0, 0, -2, 0, 0, 0, 2, -2],
        "q": [0, -4, 4, 0, 4, 8, 4, 0, 0, -4, 8, 0, 4, -4, -8, -4,
              0, 0, 0, -4, -4, -4]},
    "crack24_deg14": {
        "basis": True, "degree": 14,
        "u": [1, 0, 0, 0, 0, 0, 2, 0, 1, 0, -1, -1, 1, -1, 1],
        "v": [7, 6, 2, 0, 2, 2, 12, 8, 8, 4, -2, -8, 0, -2],
        "q": [48, 80, 60, 20, 28, 48, 100, 100, 88, 68, 32, -32, -36,
              -24, -20, -28, -28, -16, -8, -8, -8, -4]},
    "crack21_deg15": {
        "basis": False, "degree": 15,
        "u": [-1, 1, 0, 1, -1, 0, 0, -1, 1, -1, 1, 0, 1, 1, 0, 1],
        "v": [-1, 0, -4, 0, -2, 4, -2, 0, -2, 0, 0, -2, 0, -2, 2],
        "q": [0, 4, 0, 4, -8, 0, -12, 12, -4, 8, -12, 4, -4, 4, -8,
              -4, 0, 4, 0, -4, -4]},
}
CRACK24_NORM = 11677227265391080761
CRACK24_NORM_SQRT = 3417195819


def fail(label):
    raise AssertionError(label)


def check(cond, label):
    if not cond:
        fail(label)


# ---------- exact polynomials over Q (coeffs low -> high) ----------
def trim(p):
    p = list(p)
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def pmul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            fx = Fraction(x)
            for j, y in enumerate(b):
                if y:
                    out[i + j] += fx * Fraction(y)
    return trim(out)


def padd(a, b, sign=1):
    n = max(len(a), len(b))
    out = [Fraction(0)] * n
    for i in range(n):
        if i < len(a):
            out[i] += Fraction(a[i])
        if i < len(b):
            out[i] += sign * Fraction(b[i])
    return trim(out)


def pdivmod(a, b):
    """Own long division over Q: (quotient, remainder)."""
    a = [Fraction(x) for x in a]
    b = [Fraction(x) for x in b]
    check(any(b), "poly_div_by_zero")
    if len(a) < len(b):
        return [Fraction(0)], trim(a)
    q = [Fraction(0)] * (len(a) - len(b) + 1)
    for i in range(len(a) - len(b), -1, -1):
        c = a[i + len(b) - 1] / b[-1]
        q[i] = c
        for j in range(len(b)):
            a[i + j] -= c * b[j]
    return trim(q), trim(a[:len(b) - 1] or [Fraction(0)])


def pderiv(p):
    return trim([Fraction(i) * Fraction(p[i]) for i in range(1, len(p))]
                or [Fraction(0)])


def pgcd(a, b):
    """Euclid over Q, monic result."""
    a, b = trim([Fraction(x) for x in a]), trim([Fraction(x) for x in b])
    while any(b):
        _, r = pdivmod(a, b)
        a, b = b, r
    if any(a):
        lc = a[-1]
        a = [x / lc for x in a]
    return a


def mobius(n):
    if n == 1:
        return 1
    mu, m, p = 1, n, 2
    while p * p <= m:
        if m % p == 0:
            m //= p
            if m % p == 0:
                return 0
            mu = -mu
        p += 1 if p == 2 else 2
    if m > 1:
        mu = -mu
    return mu


def cyclotomic(d):
    """Phi_d by Mobius product prod_{e|d} (x^e-1)^{mu(d/e)} over Z."""
    num, den = [Fraction(1)], [Fraction(1)]
    for e in range(1, d + 1):
        if d % e:
            continue
        mu = mobius(d // e)
        fac = [Fraction(-1)] + [Fraction(0)] * (e - 1) + [Fraction(1)]
        if mu == 1:
            num = pmul(num, fac)
        elif mu == -1:
            den = pmul(den, fac)
    q, r = pdivmod(num, den)
    check(not any(r), "cyclotomic_division_remainder_d%d" % d)
    check(all(x.denominator == 1 for x in q),
          "cyclotomic_not_integral_d%d" % d)
    return [int(x) for x in q]


def f18():
    """f18 constructed in code, never read from any artefact."""
    return [1] + [4] * 35


def beta_of_u(u):
    """Pinned delta convention: (-1)^m rev(u), times z if m odd."""
    m = len(trim(u)) - 1
    beta = [((-1) ** m) * c for c in reversed(trim(u))]
    if m % 2 == 1:
        beta = [0] + beta
    return beta


def isqrt(n):
    check(n >= 0, "isqrt_negative")
    if n < 2:
        return n
    x = 1 << ((n.bit_length() + 1) // 2)
    while True:
        y = (x + n // x) // 2
        if y >= x:
            return x
        x = y


def resultant_bareiss(a, b):
    """Resultant via Sylvester matrix + Bareiss fraction-free elim.

    a, b integer coeff lists low->high.  Sylvester rows are the
    coefficient vectors (high->low) of x^i*a and x^j*b.
    """
    a, b = trim([int(x) for x in a]), trim([int(x) for x in b])
    da, db = len(a) - 1, len(b) - 1
    check(da > 0 and db > 0, "resultant_degree")
    n = da + db
    rows = []
    for i in range(db):
        row = [0] * n
        for j, c in enumerate(reversed(a)):
            row[i + j] = c
        rows.append(row)
    for i in range(da):
        row = [0] * n
        for j, c in enumerate(reversed(b)):
            row[i + j] = c
        rows.append(row)
    prev = 1
    sign = 1
    for k in range(n - 1):
        if rows[k][k] == 0:
            piv = None
            for i in range(k + 1, n):
                if rows[i][k] != 0:
                    piv = i
                    break
            check(piv is not None, "resultant_singular_sylvester")
            rows[k], rows[piv] = rows[piv], rows[k]
            sign = -sign
        for i in range(k + 1, n):
            for j in range(k + 1, n):
                rows[i][j] = (rows[i][j] * rows[k][k]
                              - rows[i][k] * rows[k][j]) // prev
            rows[i][k] = 0
        prev = rows[k][k]
    return sign * rows[n - 1][n - 1]


# ---------- F2 linear algebra on integer bitmasks ----------
def vec_mask(vec):
    m = 0
    for j, b in enumerate(vec):
        check(b in (0, 1), "f2_vec_entry")
        if b:
            m |= 1 << j
    return m


def mask_vec(m, dim):
    return [(m >> j) & 1 for j in range(dim)]


def mat_masks(mat):
    return [vec_mask(row) for row in mat]


def mat_vec(row_masks, x_mask):
    return [bin(row & x_mask).count("1") & 1 for row in row_masks]


def f2_solve(row_masks, rhs, ncols):
    """Solve M x = rhs over F2 (lowest-bit echelon pivots).

    Returns (particular_mask, nullspace_masks, rank) or None.
    """
    pivots = {}  # pivot col -> augmented mask (rhs in bit ncols)
    full = (1 << ncols) - 1
    for row, bit in zip(row_masks, rhs):
        aug = row | (bit << ncols)
        while aug & full:
            c = (aug & full) & -(aug & full)
            col = c.bit_length() - 1
            if col in pivots:
                aug ^= pivots[col]
            else:
                pivots[col] = aug
                break
        else:
            if aug >> ncols:
                return None
    cols = sorted(pivots, reverse=True)

    def solve_with(free_assign):
        x = 0
        for f, val in free_assign.items():
            if val:
                x |= 1 << f
        for col in cols:  # descending: higher vars already known
            aug = pivots[col]
            rest = aug & full & ~(1 << col)
            val = (aug >> ncols) & 1
            val ^= bin(rest & x).count("1") & 1
            if val:
                x |= 1 << col
        return x

    particular = solve_with({})
    nullspace = []
    for f in range(ncols):
        if f not in pivots:
            nullspace.append(solve_with({f: 1}) ^ particular)
    return particular, nullspace, len(pivots)


def f2_rank_masks(masks, ncols):
    sol = f2_solve(list(masks), [0] * len(masks), ncols)
    return sol[2]


def span_masks(vec_masks):
    out = {0}
    for m in vec_masks:
        out |= {x ^ m for x in list(out)}
    return out


# ---------- dyadic local ring A = R2/8R2 (own representation) ----------
def v2_frac(x):
    x = Fraction(x)
    check(x != 0, "v2_of_zero")
    v, num, den = 0, abs(x.numerator), x.denominator
    while num % 2 == 0:
        num //= 2
        v += 1
    while den % 2 == 0:
        den //= 2
        v -= 1
    return v


class Dyadic:
    """A = R2/8R2 at t=18, valuation-indexed basis coefficients.

    Element: tuple c[0..34] mod 8, basis element of index r has
    P-valuation r: z^{r/2} (r even, r/2 < 18) resp.
    pi*z^{(r-1)/2} (r odd, (r-1)/2 < 17), pi = z^18/2, e = 35.
    Multiplication lifts to integer polynomials: 2*lift(x) has
    z^i-coefficient 2*c[2i] (i<18) resp. c[2(i-18)+1] (i>=18);
    the product is reduced mod g = z^35 + 4*sum_{i<35} z^i over Z
    and divided by 4, landing in basis coefficients (integrality
    asserted coefficientwise).  Filtration inverses are truncated
    geometric series in pi, exact modulo valuation > 2e, which is
    all the square-class log reads.
    """

    def __init__(self):
        self.n, self.e = 35, 35
        self.zero = tuple([0] * 35)
        self.one = tuple([1] + [0] * 34)
        self.pi = tuple([0, 1] + [0] * 33)
        self._pi_pow = {0: self.one, 1: self.pi}
        self._inv1 = {}
        self._invsq = {}
        self._pi_frac = {}
        # relation self-checks: pi^2 = 1 + 3*S(z), z^18 = 2*pi,
        # pi*z^17 = -2*S(z), S = sum_{i<35} z^i (from g(z) = 0).
        s_elem = self._from_zpoly([1] * 35)
        check(self.mul(self.pi, self.pi)
              == self.add(self.one, self.scale(3, s_elem)),
              "local_relation_pi_sq")
        z18 = self._from_zpoly([0] * 18 + [1])
        check(z18 == self.scale(2, self.pi), "local_relation_z18")
        z17 = self._from_zpoly([0] * 17 + [1])
        check(self.mul(self.pi, z17) == self.scale(-2, s_elem),
              "local_relation_pi_z17")

    def _from_zpoly(self, coeffs):
        """Integral z-polynomial (deg < 35) -> basis tuple mod 8."""
        c = [0] * 35
        for i, a in enumerate(coeffs):
            if i < 18:
                c[2 * i] = a % 8
            else:
                c[2 * (i - 18) + 1] = (2 * a) % 8
        return tuple(c)

    def add(self, x, y):
        return tuple((a + b) % 8 for a, b in zip(x, y))

    def sub(self, x, y):
        return tuple((a - b) % 8 for a, b in zip(x, y))

    def scale(self, k, x):
        return tuple((k * a) % 8 for a in x)

    def mul(self, x, y):
        def lift2(c):
            p = [0] * 35
            for i in range(18):
                p[i] = 2 * c[2 * i]
            for k in range(17):
                p[18 + k] = c[2 * k + 1]
            return p
        p, q = lift2(x), lift2(y)
        r = [0] * 69
        for i, a in enumerate(p):
            if a:
                for j, b in enumerate(q):
                    if b:
                        r[i + j] += a * b
        # reduce mod g over Z: z^35 = -4*S(z)
        for k in range(68, 34, -1):
            a = r[k]
            if a:
                r[k] = 0
                for i in range(35):
                    r[k - 35 + i] -= 4 * a
        c = [0] * 35
        for i in range(18):
            check(r[i] % 4 == 0, "local_mul_not_integral_even")
            c[2 * i] = (r[i] // 4) % 8
        for k in range(17):
            check(r[18 + k] % 2 == 0, "local_mul_not_integral_odd")
            c[2 * k + 1] = (r[18 + k] // 2) % 8
        return tuple(c)

    def pi_pow(self, i):
        if i not in self._pi_pow:
            top = max(self._pi_pow)
            for k in range(top + 1, i + 1):
                self._pi_pow[k] = self.mul(self._pi_pow[k - 1], self.pi)
        return self._pi_pow[i]

    def valuation(self, x):
        best = 10 ** 9
        for r, c in enumerate(x):
            if c % 8:
                v = 0 if c % 2 else (1 if c % 4 else 2)
                best = min(best, r + self.e * v)
        return best

    def _inv_one_plus_pi_pow(self, i):
        """(1+pi^i)^-1 as series sum_k (-pi^i)^k, terms val <= 2e."""
        if i not in self._inv1:
            out, k = self.zero, 0
            while i * k <= 2 * self.e:
                term = self.pi_pow(i * k)
                out = self.add(out, term if k % 2 == 0
                               else self.scale(-1, term))
                k += 1
            self._inv1[i] = out
        return self._inv1[i]

    def _inv_square_one_plus_pi_pow(self, m):
        """(1+pi^m)^-2 = sum_k (-1)^k (k+1) pi^{mk}, val <= 2e."""
        if m not in self._invsq:
            out, k = self.zero, 0
            while m * k <= 2 * self.e:
                term = self.scale(k + 1, self.pi_pow(m * k))
                out = self.add(out, term if k % 2 == 0
                               else self.scale(-1, term))
                k += 1
            self._invsq[m] = out
        return self._invsq[m]

    def local_coords_unit(self, u):
        """Coords in {1+pi^i: i odd < 2e} u {5} (length e+1 = 36)."""
        check(self.valuation(u) == 0, "local_unit_valuation")
        coords = {}
        u = tuple(u)
        for i in range(1, 2 * self.e + 1):
            vw = self.valuation(self.sub(u, self.one))
            if vw > i:
                continue
            check(vw == i, "local_filtration_gap")
            if i < 2 * self.e and i % 2 == 1:
                u = self.mul(u, self._inv_one_plus_pi_pow(i))
                coords[i] = 1
            elif i < 2 * self.e:
                u = self.mul(u, self._inv_square_one_plus_pi_pow(i // 2))
            else:  # i == 2e: 5 is its own inverse mod 8
                u = self.mul(u, self.scale(5, self.one))
                coords["5"] = 1
        check(self.valuation(self.sub(u, self.one)) > 2 * self.e,
              "local_filtration_residual")
        return [coords.get(i, 0) for i in range(1, 2 * self.e, 2)] \
            + [coords.get("5", 0)]

    def _mod_g(self, coeffs):
        """Reduce a Q-polynomial mod g = z^35 + 4*S(z), deg < 35."""
        a = [Fraction(c) for c in coeffs]
        if len(a) < 35:
            a += [Fraction(0)] * (35 - len(a))
        for k in range(len(a) - 1, 34, -1):
            c = a[k]
            if c:
                a[k] = Fraction(0)
                for i in range(35):
                    a[k - 35 + i] -= 4 * c
        return a[:35]

    def _mul_mod_g(self, a, b):
        return self._mod_g(pmul(a, b))

    def _pi_frac_pow(self, k):
        """pi^k as z-polynomial over Q (any integer k), cached."""
        if k not in self._pi_frac:
            if not self._pi_frac:
                pi = [Fraction(0)] * 35
                pi[18] = Fraction(1, 2)
                # z^-1 = -(z^34 + 4*sum_{i<34} z^i)/4 from g(z) = 0
                zinv = [Fraction(-1)] * 34 + [Fraction(-1, 4)]
                z = [Fraction(0), Fraction(1)] + [Fraction(0)] * 33
                check(self._mul_mod_g(z, zinv)
                      == [Fraction(1)] + [Fraction(0)] * 34,
                      "local_zinv")
                p = [Fraction(1)] + [Fraction(0)] * 34
                for _ in range(18):
                    p = self._mul_mod_g(p, zinv)
                pi_inv = [2 * c for c in p]
                check(self._mul_mod_g(pi, pi_inv)
                      == [Fraction(1)] + [Fraction(0)] * 34,
                      "local_pi_inv")
                self._pi_frac[0] = [Fraction(1)] + [Fraction(0)] * 34
                self._pi_frac[1] = pi
                self._pi_frac[-1] = pi_inv
            if k == 0:
                return self._pi_frac[0]
            base = self._pi_frac[1] if k > 0 else self._pi_frac[-1]
            step = 1 if k > 0 else -1
            cur = 0
            while cur != k:
                nxt = cur + step
                if nxt not in self._pi_frac:
                    self._pi_frac[nxt] = self._mul_mod_g(
                        self._pi_frac[cur], base)
                cur = nxt
        return self._pi_frac[k]

    def _basis_coeffs(self, alpha):
        """z-poly (deg<35, Q) -> valuation-indexed basis coeffs."""
        b = [Fraction(0)] * 35
        for i in range(18):
            b[2 * i] = alpha[i]
        for k in range(17):
            b[2 * k + 1] = 2 * alpha[18 + k]
        return b

    def coords_of_poly(self, coeffs):
        """Local square-class coords of alpha in K^*: length 37,
        [v_P(alpha) mod 2] + unit coords."""
        alpha = self._mod_g(coeffs)
        basis = self._basis_coeffs(alpha)
        vals = [(r + self.e * v2_frac(basis[r]), r)
                for r in range(35) if basis[r] != 0]
        check(vals, "local_alpha_zero")
        v = min(vals)[0]
        check(sum(1 for val, _ in vals if val == v) == 1,
              "local_valuation_not_unique_min")
        unit = self._mul_mod_g(alpha, self._pi_frac_pow(-v))
        ubasis = self._basis_coeffs(unit)
        u_vec = []
        for c in ubasis:
            if c == 0:
                u_vec.append(0)
            else:
                check(v2_frac(c) >= 0, "local_unit_not_integral")
                check(c.denominator % 2 == 1, "local_unit_denominator")
                # odd residues are self-inverse mod 8
                u_vec.append(c.numerator * (c.denominator % 8) % 8)
        u_vec = tuple(u_vec)
        check(self.valuation(u_vec) == 0, "local_unit_valuation_2")
        return [v % 2] + self.local_coords_unit(u_vec)


# ---------- recursive artefact scans ----------
def scan_forbidden_keys(obj, label):
    """Refuse any qSet/Y key or q_computed != 0 anywhere (sec. 2)."""
    if isinstance(obj, dict):
        for k, v in obj.items():
            check(k not in ("qSet", "Y"), label + "_qset_or_Y_key")
            if k == "q_computed":
                check(v == 0, label + "_q_computed_nonzero")
            scan_forbidden_keys(v, label)
    elif isinstance(obj, list):
        for v in obj:
            if isinstance(v, (dict, list)):
                scan_forbidden_keys(v, label)


def scan_wrong_vector(obj):
    if isinstance(obj, list):
        check(obj != WRONG_CRACK21_15, "wrong_crack21_deg15_header_vector")
        for v in obj:
            if isinstance(v, (dict, list)):
                scan_wrong_vector(v)
    elif isinstance(obj, dict):
        for v in obj.values():
            scan_wrong_vector(v)


def enum_hash(enum):
    """Canonicalisation: sha256 of json.dumps(sorted enumeration)
    with default separators, utf-8 (stated in the log; checked to
    reproduce the producer's value on the producer's enumeration
    before the comparison is trusted)."""
    blob = json.dumps(sorted([list(v) for v in enum])).encode()
    return hashlib.sha256(blob).hexdigest()


# ---------- Lean literal binding (static; file is data) ----------
def strip_lean_comments(txt):
    out, i, depth = [], 0, 0
    while i < len(txt):
        if depth == 0 and txt.startswith("--", i):
            j = txt.find("\n", i)
            if j < 0:
                break
            out.append("\n")
            i = j + 1
        elif txt.startswith("/-", i):
            depth += 1
            i += 2
        elif depth > 0 and txt.startswith("-/", i):
            depth -= 1
            i += 2
        else:
            if depth == 0:
                out.append(txt[i])
            i += 1
    check(depth == 0, "lean_unclosed_comment")
    return "".join(out)


def parse_bool_list(txt, start):
    """Recursive-descent parse of a nested [true, false, ...] literal
    starting at txt[start] == '['.  Returns (value, next_index)."""
    check(txt[start] == "[", "lean_literal_bracket")
    i = start + 1
    out = []
    while True:
        while i < len(txt) and txt[i] in " \t\r\n,":
            i += 1
        if txt.startswith("true", i):
            out.append(1)
            i += 4
        elif txt.startswith("false", i):
            out.append(0)
            i += 5
        elif txt[i] == "[":
            sub, i = parse_bool_list(txt, i)
            out.append(sub)
        elif txt[i] == "]":
            return out, i + 1
        else:
            fail("lean_literal_token_%r" % txt[i:i + 12])


def lean_literal(txt, name):
    marker = "\ndef " + name + " "
    idx = txt.find(marker)
    check(idx >= 0, "lean_def_missing_" + name)
    assign = txt.find(":=", idx)
    check(assign >= 0, "lean_def_assign_" + name)
    bracket = txt.find("[", assign)
    check(bracket >= 0, "lean_def_literal_" + name)
    value, _ = parse_bool_list(txt, bracket)
    return value


def lean_static(txt):
    code = strip_lean_comments(txt)
    lines = code.split("\n")
    theorems = sum(1 for ln in lines if ln.startswith("theorem "))
    defs = sum(1 for ln in lines if ln.startswith("def "))
    imports = sum(1 for ln in lines if ln.startswith("import "))
    words = set()
    cur = []
    for ch in code:
        if ch.isalnum() or ch == "_":
            cur.append(ch)
        elif cur:
            words.add("".join(cur))
            cur = []
    if cur:
        words.add("".join(cur))
    banned = {w: (1 if w in words else 0)
              for w in ("sorry", "admit", "sorryAx", "native_decide",
                        "axiom")}
    # every theorem proved by decide +kernel
    decide_all = 1
    segments = code.split("\ntheorem ")[1:]
    check(len(segments) == theorems, "lean_theorem_segment_count")
    for seg in segments:
        body = seg.split("\ndef ")[0].split("\ntheorem ")[0]
        if "decide +kernel" not in body:
            decide_all = 0
    return {"theorems": theorems, "defs": defs, "imports": imports,
            "banned": banned, "decide_all": decide_all,
            "gamma": lean_literal(txt, "gammaCoords18Enlarged"),
            "sigma_cols": lean_literal(txt, "sigmaCols18"),
            "sigma_d0": lean_literal(txt, "sigmaD0_18"),
            "pi2": lean_literal(txt, "pi2Gamma18Enlarged"),
            "im": lean_literal(txt, "imSigma18")}


# ---------- recomputation (truth) + claim assembly ----------
def read_pinned(path, sha, label):
    raw = open(path, "rb").read()
    check(hashlib.sha256(raw).hexdigest() == sha,
          label + "_sha256_pin_refusal")
    return raw


def exact_division_checks(u, v, q, label):
    """v^2 - f18 = u*q by convolution AND by own long division."""
    lhs = padd(pmul(v, v), f18(), sign=-1)
    check(pmul(u, q) == lhs, label + "_convolution_v2_minus_f_eq_uq")
    quot, rem = pdivmod(lhs, u)
    check(not any(rem), label + "_long_division_remainder")
    check(quot == [Fraction(c) for c in q],
          label + "_long_division_quotient_eq_q")


def recompute(log):
    # section 2: hash pins refuse before any check
    sel_raw = read_pinned(SEL_PATH, SEL_SHA, "selmer")
    prod_raw = read_pinned(PROD_PATH, PROD_SHA, "producer_artefact")
    lean_raw = read_pinned(LEAN_PATH, LEAN_SHA, "lean")
    check(len(lean_raw) == LEAN_BYTES, "lean_bytes_pin")
    check(lean_raw.count(b"\n") == LEAN_LINES, "lean_lines_pin")
    sel = json.loads(sel_raw.decode())
    prod = json.loads(prod_raw.decode())
    lean_txt = lean_raw.decode()
    scan_forbidden_keys(sel, "selmer")
    scan_forbidden_keys(prod, "producer")
    scan_wrong_vector(prod)

    # section 2 label pins, re-derived from the Selmer export
    sigma_blk = sel["stollSigma"]
    check(sel["t"] == 18 and sel["branch"] == "A", "selmer_t_branch")
    check(sel["kerDim"] == KER and sel["kerDimUpper"] == KER,
          "selmer_kerDim")
    check(sigma_blk["localDim"] == LOCAL_DIM, "selmer_localDim")
    check(sigma_blk["kerSigmaDim"] == 0, "selmer_kerSigmaDim")
    check(sel["isoUsed"] == 0 and sel["depUsed"] == 0,
          "selmer_iso_dep_used")
    check(sel["omittedModelBadPrimes"] == [], "selmer_omitted")
    check(sel["provenance"]["certifyMode"] == 0
          and sel["provenance"]["certifyResult"] == 0,
          "selmer_certify_GRH1")
    test_labels = sigma_blk["testLabels"]
    check(len(test_labels) == LOCAL_DIM
          and len(set(test_labels)) == LOCAL_DIM, "selmer_testLabels")
    sigma = sigma_blk["sigmaMatrix"]
    check(len(sigma) == LOCAL_DIM
          and all(len(row) == KER for row in sigma), "sigma_shape")
    d0_coords = sel["d0Coords"]
    check(d0_coords == [1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0],
          "selmer_d0Coords_pin")
    check(sigma_blk["d0Coords"] == d0_coords, "selmer_d0Coords_block")
    sigma_rows = mat_masks(sigma)
    sigma_d0 = mat_vec(sigma_rows, vec_mask(d0_coords))
    check(sigma_d0 == sigma_blk["sigmaD0"], "sigmaD0_recomputed")

    # producer artefact header / slice labels, exactly (section 2)
    check(prod["schema"] == "swarm111_t18_enlarged_verify/v1",
          "producer_schema")
    check(prod["imports_orbit_coords_or_cond2"] == 0,
          "producer_imports_flag")
    check(prod["independent_verifier_owed"] == 1,
          "producer_verifier_owed_must_be_1")
    check(prod["mutations_rejected"] == 64, "producer_mutations_64")
    check(prod["labels"] == {"GRH": 1, "closes": 0, "delta_paid": 0,
                             "stage1_not_true_ann": 1},
          "producer_labels")
    sl = prod["slices"]["18"]
    check(sl["labels"] == {"GRH": 1, "certifyResult": 0, "isoUsed": 0,
                           "omittedModelBadPrimes": [],
                           "q_computed": 0, "tag": TAG},
          "producer_slice_labels")
    check(sl["export_sha256"] == SEL_SHA, "producer_export_sha")
    check(sl["t"] == 18 and sl["branch"] == "A"
          and sl["kerDim"] == KER and sl["local_dim"] == LOCAL_DIM,
          "producer_slice_header")
    # canonicalisation reproduces producer hash on producer enum
    check(enum_hash(sl["pi2_enlarged"]) == sl["pi2_sha256"] == ENUM_SHA,
          "producer_pi2_hash_canonicalisation")
    check(enum_hash(sl["im_sigma"]) == sl["im_sigma_sha256"] == ENUM_SHA,
          "producer_im_hash_canonicalisation")
    log.append("canonicalisation: sha256(json.dumps(sorted "
               "enumeration, default separators).encode utf-8); "
               "reproduces producer pi2/im_sigma hash " + ENUM_SHA)

    # finite layer prerequisites: sigma = P*kernelBasis, rank/ker
    pair_mat = sigma_blk["sigmaPairingMatrix"]
    kernel_basis = sel["kernelBasis"]
    amb_dim = len(sel["ambientGeneratorCoeffs"])
    check(len(kernel_basis) == amb_dim
          and all(len(row) == KER for row in kernel_basis),
          "kernel_basis_shape")
    check(len(pair_mat) == LOCAL_DIM
          and all(len(row) == amb_dim for row in pair_mat),
          "pairing_matrix_shape")
    pair_rows = mat_masks(pair_mat)
    for j in range(KER):
        col = vec_mask([kernel_basis[i][j] for i in range(amb_dim)])
        check(mat_vec(pair_rows, col)
              == [sigma[i][j] for i in range(LOCAL_DIM)],
              "sigma_eq_P_kernelBasis_col%d" % j)
    sol_ker = f2_solve(sigma_rows, [0] * LOCAL_DIM, KER)
    check(sol_ker is not None and not sol_ker[1], "ker_sigma_zero")
    check(sol_ker[2] == KER, "rank_sigma_11")

    # dyadic local log + ambient solve
    ring = Dyadic()
    ambient = [[Fraction(int(a), int(b)) for a, b in row]
               for row in sel["ambientGeneratorCoeffs"]]
    amb_local = [ring.coords_of_poly(g) for g in ambient]
    check(all(len(c) == LOCAL_DIM for c in amb_local), "amb_local_dim")
    aamb_rows = []
    for i in range(LOCAL_DIM):
        mask = 0
        for j in range(amb_dim):
            if amb_local[j][i]:
                mask |= 1 << j
        aamb_rows.append(mask)
    sol0 = f2_solve(aamb_rows, [0] * LOCAL_DIM, amb_dim)
    check(sol0 is not None, "aamb_solve_zero")
    ambiguity_dim = len(sol0[1])
    for null_vec in sol0[1]:  # ker(Aamb) subset ker(P)
        check(mat_vec(pair_rows, null_vec) == [0] * LOCAL_DIM,
              "ker_Aamb_subset_ker_P")
    log.append("ambient: amb_dim=%d rank_Aamb=%d ambiguity_dim=%d "
               "ker_Aamb_subset_ker_P=1 pairing_well_defined=1"
               % (amb_dim, sol0[2], ambiguity_dim))

    def coords_of_beta(beta, label):
        local = ring.coords_of_poly(beta)
        sol = f2_solve(aamb_rows, local, amb_dim)
        check(sol is not None, label + "_local_not_in_ambient_span")
        pairing = mat_vec(pair_rows, sol[0])
        # pairing independent of chosen ambient solution
        for null_vec in sol[1]:
            alt = mat_vec(pair_rows, sol[0] ^ null_vec)
            check(alt == pairing, label + "_pairing_ambiguity")
        sol_c = f2_solve(sigma_rows, pairing, KER)
        check(sol_c is not None, label + "_pairing_not_in_im_sigma")
        check(not sol_c[1], label + "_coords_not_unique")
        return mask_vec(sol_c[0], KER), pairing, local

    # local-log self-tests (section 5.4, seeded deterministically)
    for idx, i in enumerate(range(1, 70, 2)):
        uc = ring.local_coords_unit(ring.add(ring.one, ring.pi_pow(i)))
        check(uc[idx] == 1 and sum(uc) == 1, "local_selftest_basis_%d" % i)
    five_uc = ring.local_coords_unit(ring.scale(5, ring.one))
    check(five_uc[-1] == 1 and sum(five_uc) == 1, "local_selftest_5")
    check(ring.coords_of_poly([Fraction(0)] * 18 + [Fraction(1, 2)])
          == [1] + [0] * (LOCAL_DIM - 1), "local_selftest_pi")
    seed = 987654321 + T

    def rnd():
        nonlocal seed
        seed = (1103515245 * seed + 12345) % (2 ** 31)
        return seed

    units = []
    for _ in range(8):
        vec = [rnd() % 8 for _ in range(35)]
        vec[0] = 2 * (rnd() % 4) + 1  # c0 odd <=> unit
        u = tuple(vec)
        check(ring.valuation(u) == 0, "local_selftest_random_unit")
        units.append(u)
        check(ring.local_coords_unit(ring.mul(u, u)) == [0] * 36,
              "local_selftest_unit_square_vanishes")
    for i in range(0, 8, 2):
        cu = ring.local_coords_unit(units[i])
        cw = ring.local_coords_unit(units[i + 1])
        cuw = ring.local_coords_unit(ring.mul(units[i], units[i + 1]))
        check(cuw == [a ^ b for a, b in zip(cu, cw)],
              "local_selftest_multiplicativity")
    sq_c, sq_p, sq_l = coords_of_beta([1, 2, 1], "global_square_1pz")
    check(sq_l == [0] * LOCAL_DIM and sq_p == [0] * LOCAL_DIM
          and sq_c == [0] * KER, "local_selftest_1pz_square")
    log.append("local_log_selftests=1 basis_reps=36 unit_squares=8 "
               "multiplicativity=4 (1+z)^2=0")

    # D0 calibration: the convention anchor (stop, never flip signs)
    coords, pairings, locals_ = {}, {}, {}
    d0_beta = [0, -1]
    c, p, l = coords_of_beta(d0_beta, "D0")
    check(c == d0_coords, "D0_calibration_coords")
    check(p == sigma_d0, "D0_calibration_pairing_sigmaD0")
    coords["D0"], pairings["D0"], locals_["D0"] = c, p, l

    # orbit divisors (section 5.3); no reducedness gate here:
    # D33/D35 deg Phi_d = 20/24 > g are non-reduced calibration.
    orbit = {}
    for d in sorted(ORBIT_SPEC):
        families, phi = ORBIT_SPEC[d]
        u = cyclotomic(d)
        check(len(u) - 1 == phi, "orbit_phi_d%d" % d)
        v_recorded = None
        for fam in families:
            if fam == "A":
                v = [1]
            elif fam == "B":
                v = [1, 2]
            else:
                v = [1] + [0] * (d // 3 - 1) + [2]
            lhs = padd(pmul(v, v), f18(), sign=-1)
            quot, rem = pdivmod(lhs, u)
            check(not any(rem), "orbit_exact_d%d_%s" % (d, fam))
            check(all(x.denominator == 1 for x in quot),
                  "orbit_quotient_integral_d%d_%s" % (d, fam))
            # reduced v mod u (D6/D12/D18/D36 trap)
            _, v_red = pdivmod(v, u)
            v_red = [int(x) for x in v_red]
            if v_recorded is None:
                v_recorded = v_red
            else:
                check(v_recorded == v_red,
                      "orbit_family_v_agree_d%d" % d)
        lhs = padd(pmul(v_recorded, v_recorded), f18(), sign=-1)
        quot, rem = pdivmod(lhs, u)
        check(not any(rem), "orbit_exact_reduced_d%d" % d)
        check(all(x.denominator == 1 for x in quot),
              "orbit_q_integral_d%d" % d)
        q = [int(x) for x in quot]
        exact_division_checks(u, v_recorded, q, "orbit_d%d" % d)
        beta = beta_of_u(u)
        name = "D%d" % d
        c, p, l = coords_of_beta(beta, name)
        coords[name], pairings[name], locals_[name] = c, p, l
        # sensitivity: delta*(1+pi) changes local coords
        beta_mut = pmul(beta, [Fraction(1)] + [Fraction(0)] * 17
                        + [Fraction(1, 2)])
        check(ring.coords_of_poly(beta_mut) != l,
              "local_sensitivity_1ppi_d%d" % d)
        orbit[str(d)] = {"d": d, "families": list(families),
                         "phi": phi, "u": u, "v": v_recorded,
                         "q": q, "beta": beta, "local": l,
                         "pairing": p, "coords": c}
    # relations A/B over orbit_meta only (Mumford never enters)
    for fam in ("A", "B"):
        ds = [d for d in sorted(ORBIT_SPEC)
              if fam in ORBIT_SPEC[d][0]]
        check(ds, "relation_family_empty_" + fam)
        sl_ = [0] * LOCAL_DIM
        sp = [0] * LOCAL_DIM
        sc = [0] * KER
        for d in ds:
            nm = "D%d" % d
            sl_ = [x ^ y for x, y in zip(sl_, locals_[nm])]
            sp = [x ^ y for x, y in zip(sp, pairings[nm])]
            sc = [x ^ y for x, y in zip(sc, coords[nm])]
        check(sl_ == locals_["D0"], "relation_%s_local" % fam)
        check(sp == sigma_d0, "relation_%s_pairing" % fam)
        check(sc == d0_coords, "relation_%s_coords" % fam)
    log.append("orbit_exact=11/11 relations_A_B=1 local_sensitivity=11/11")

    # Mumford records (section 5.2), from pinned (u,v,q)
    mumford = {}
    for name in ("crack21_deg14", "crack24_deg14", "crack21_deg15"):
        pin = MUMFORD_PINS[name]
        u, v, q = pin["u"], pin["v"], pin["q"]
        deg = len(trim(u)) - 1
        check(deg == pin["degree"] and deg in (14, 15),
              name + "_degree")
        check(trim(u)[-1] == 1, name + "_u_monic")
        check(u[0] != 0, name + "_u0_nonzero")
        check(len(trim(v)) - 1 < deg, name + "_deg_v_lt_deg_u")
        check(deg <= 17, name + "_reduced_deg_le_g")
        exact_division_checks(u, v, q, name)
        check(len(pgcd(u, pderiv(u))) == 1, name + "_separable_gcd_u_up")
        _, f_mod_u = pdivmod(f18(), u)
        check(len(pgcd(u, f_mod_u)) == 1, name + "_gcd_u_f_mod_u")
        check(all(x.denominator == 1 for x in f_mod_u),
              name + "_f_mod_u_integral")
        # Norm(f18 mod u) = resultant(u, f18 mod u), u monic
        norm = resultant_bareiss(u, [int(x) for x in f_mod_u])
        root = isqrt(norm) if norm >= 0 else -1
        check(norm >= 0 and root * root == norm,
              name + "_norm_perfect_square")
        if name == "crack24_deg14":
            check(norm == CRACK24_NORM and root == CRACK24_NORM_SQRT,
                  "crack24_norm_pin")
        beta = beta_of_u(u)
        c, p, l = coords_of_beta(beta, name)
        coords[name], pairings[name], locals_[name] = c, p, l
        mumford[name] = {"basis": pin["basis"], "degree": deg,
                         "u": list(u), "v": list(v), "q": list(q),
                         "beta": beta, "local": l, "pairing": p,
                         "coords": c, "norm": norm, "norm_sqrt": root,
                         "separable": 1}
    check(coords["crack24_deg14"][10] == 1, "crack24_c11_closing")
    check(all(coords[nm][10] == 0 for nm in BASIS[:-1]),
          "other_basis_c11_zero")
    log.append("mumford_exact=3/3 separable=3/3 norm_square=3/3 "
               "crack24_norm=%d=%d^2 crack24_c11=1"
               % (CRACK24_NORM, CRACK24_NORM_SQRT))

    # finite layer (section 5.4), recomputed
    basis_masks = [vec_mask(coords[nm]) for nm in BASIS]
    check(f2_rank_masks(basis_masks, KER) == KER, "basis_rank_11")
    span = span_masks(basis_masks)
    check(span == set(range(1 << KER)), "basis_span_all_2048")
    without_masks = basis_masks[:-1]
    check(f2_rank_masks(without_masks, KER) == 10,
          "span_without_crack24_rank_10")
    span_without = span_masks(without_masks)
    check(span_without == {m for m in range(1 << KER)
                           if not (m >> 10) & 1},
          "span_without_crack24_eq_c11_zero_annihilator_e11")

    def sigma_image(coord_masks):
        return sorted(mat_vec(sigma_rows, m) for m in coord_masks)

    pi2_basis = sigma_image(span)
    all_gen_span = span_masks([vec_mask(coords[nm]) for nm in ALL_NAMES])
    check(all_gen_span == span, "all15_span_eq_basis_span")
    pi2_all = sigma_image(all_gen_span)
    im_sigma = sigma_image(range(1 << KER))
    check(pi2_basis == pi2_all == im_sigma, "pi2_eq_im_sigma_sets")
    check(len(pi2_basis) == 2048
          and len({tuple(v) for v in pi2_basis}) == 2048,
          "pi2_2048_distinct")
    check(all(len(v) == LOCAL_DIM for v in pi2_basis), "pi2_vec_len37")
    check(enum_hash(pi2_basis) == ENUM_SHA, "pi2_hash_pin")
    check(enum_hash(im_sigma) == ENUM_SHA, "im_sigma_hash_pin")
    pi2_old = sigma_image({0, vec_mask(d0_coords)})
    check(len(pi2_old) == 2, "negative_control_pi2_D0_2")
    pi2_span10 = sigma_image(span_without)
    check(len(pi2_span10) == 1024, "negative_control_pi2_span10_1024")
    log.append("span_enlarged=11/11 span_without_crack24=10 "
               "pi2=2048 im_sigma=2048 pi2_eq_im=1 cond1=1 "
               "negative_controls pi2_D0=2 pi2_span10=1024")

    lean = lean_static(lean_txt)
    truth = {
        "coords": coords, "pairings": pairings, "locals": locals_,
        "orbit": orbit, "mumford": mumford, "sigma": sigma,
        "sigma_d0": sigma_d0, "d0_coords": d0_coords,
        "d0_beta": d0_beta, "enumeration": pi2_basis,
        "pi2_old": pi2_old, "pi2_span10": pi2_span10,
        "lean": lean, "ambiguity_dim": ambiguity_dim,
        "enum_masks": {vec_mask(v) for v in pi2_basis},
    }
    claim = assemble_claim(sel, prod, lean, truth)
    return truth, claim


def assemble_claim(sel, prod, lean, truth):
    """Claim under test: producer artefact + Selmer fields + Lean
    literals, exactly as transcribed (checker side only)."""
    sl = prod["slices"]["18"]
    pairings = {"D0": list(sl["sigmaD0"])}
    for d, rec in sl["orbit"].items():
        pairings["D" + d] = list(rec["pairing"])
    for name, rec in sl["mumford"].items():
        pairings[name] = list(rec["pairing"])
    return {
        "hashes": {"selmer": SEL_SHA, "producer": PROD_SHA,
                   "lean": LEAN_SHA},
        "selmer": {
            "t": sel["t"], "branch": sel["branch"],
            "kerDim": sel["kerDim"], "kerDimUpper": sel["kerDimUpper"],
            "localDim": sel["stollSigma"]["localDim"],
            "kerSigmaDim": sel["stollSigma"]["kerSigmaDim"],
            "isoUsed": sel["isoUsed"], "depUsed": sel["depUsed"],
            "omittedModelBadPrimes": list(sel["omittedModelBadPrimes"]),
            "certifyMode": sel["provenance"]["certifyMode"],
            "certifyResult": sel["provenance"]["certifyResult"],
            "testLabels": list(sel["stollSigma"]["testLabels"]),
            "d0Coords": list(sel["d0Coords"]),
            "sigmaD0": list(sel["stollSigma"]["sigmaD0"]),
            "sigmaMatrix": copy.deepcopy(sel["stollSigma"]["sigmaMatrix"]),
        },
        "producer_header": {
            "schema": prod["schema"],
            "imports_orbit_coords_or_cond2":
                prod["imports_orbit_coords_or_cond2"],
            "independent_verifier_owed": prod["independent_verifier_owed"],
            "mutations_rejected": prod["mutations_rejected"],
            "labels": copy.deepcopy(prod["labels"]),
        },
        "slice": {
            "t": sl["t"], "branch": sl["branch"], "kerDim": sl["kerDim"],
            "local_dim": sl["local_dim"],
            "export_sha256": sl["export_sha256"],
            "labels": copy.deepcopy(sl["labels"]),
            "sigma_shape": list(sl["sigma_shape"]),
            "sigmaD0": list(sl["sigmaD0"]),
            "d0_coords": list(sl["d0_coords"]),
            "span_enlarged": sl["span_enlarged"],
            "cond1_enlarged": sl["cond1_enlarged"],
            "cond2_vacuous_enlarged": sl["cond2_vacuous_enlarged"],
            "pi2_eq_im_sigma": sl["pi2_eq_im_sigma"],
            "pi2_sha256": sl["pi2_sha256"],
            "im_sigma_sha256": sl["im_sigma_sha256"],
        },
        "basis": list(sl["basis"]),
        "basis_coords": copy.deepcopy(sl["basis_coords"]),
        "coords": copy.deepcopy(sl["coords"]),
        "pairings": pairings,
        "orbit": copy.deepcopy(sl["orbit"]),
        "mumford": copy.deepcopy(sl["mumford"]),
        "pi2_enlarged": copy.deepcopy(sl["pi2_enlarged"]),
        "im_sigma": copy.deepcopy(sl["im_sigma"]),
        "lean": copy.deepcopy(lean),
    }


# ---------- claim checker (accepts truth, rejects mutations) ----------
def check_claim(claim, truth):
    """Raise AssertionError unless the claim matches recomputation
    and the finite-layer vacuity holds for the claimed data itself.
    Every mutation traverses this identical checker."""
    # Enumerations / Lean pi2+im are equality-bound to recomputation
    # below (row length, sorted, Nodup, exact equality, hash), so no
    # forbidden key or wrong vector can hide there; scan the rest.
    # The full producer/Selmer artefacts are scanned once in
    # recompute() before the claim is assembled.
    scan_view = {k: v for k, v in claim.items()
                 if k not in ("pi2_enlarged", "im_sigma", "lean")}
    scan_view["lean"] = {k: v for k, v in claim["lean"].items()
                         if k not in ("pi2", "im")}
    scan_forbidden_keys(scan_view, "claim")
    scan_wrong_vector(scan_view)
    check(claim["hashes"] == {"selmer": SEL_SHA, "producer": PROD_SHA,
                              "lean": LEAN_SHA},
          "claim_input_hash_pins")
    s = claim["selmer"]
    check(s["t"] == 18, "claim_t")
    check(s["branch"] == "A", "claim_branch")
    check(s["kerDim"] == KER, "claim_kerDim")
    check(s["kerDimUpper"] == KER, "claim_kerDimUpper")
    check(s["localDim"] == LOCAL_DIM, "claim_localDim")
    check(s["kerSigmaDim"] == 0, "claim_kerSigmaDim")
    check(s["isoUsed"] == 0, "claim_isoUsed")
    check(s["depUsed"] == 0, "claim_depUsed")
    check(s["omittedModelBadPrimes"] == [], "claim_omitted")
    check(s["certifyMode"] == 0 and s["certifyResult"] == 0,
          "claim_certify_GRH1")
    check(len(s["testLabels"]) == LOCAL_DIM
          and len(set(s["testLabels"])) == LOCAL_DIM,
          "claim_testLabels_distinct37")
    check(s["d0Coords"] == truth["d0_coords"], "claim_d0Coords")
    check(s["sigmaD0"] == truth["sigma_d0"], "claim_sigmaD0")
    check(s["sigmaMatrix"] == truth["sigma"], "claim_sigmaMatrix")
    sigma = s["sigmaMatrix"]
    check(len(sigma) == LOCAL_DIM
          and all(len(row) == KER for row in sigma), "claim_sigma_shape")
    sigma_rows = mat_masks(sigma)
    check(mat_vec(sigma_rows, vec_mask(s["d0Coords"])) == s["sigmaD0"],
          "claim_sigmaD0_eq_sigma_d0Coords")
    ker = f2_solve(sigma_rows, [0] * LOCAL_DIM, KER)
    check(ker is not None and not ker[1] and ker[2] == KER,
          "claim_ker_sigma_zero_rank11_cond1")

    hdr = claim["producer_header"]
    check(hdr["schema"] == "swarm111_t18_enlarged_verify/v1",
          "claim_producer_schema")
    check(hdr["imports_orbit_coords_or_cond2"] == 0,
          "claim_producer_imports_flag")
    check(hdr["independent_verifier_owed"] == 1,
          "claim_independent_verifier_owed_must_be_1")
    check(hdr["mutations_rejected"] == 64, "claim_producer_mutations")
    check(hdr["labels"] == {"GRH": 1, "closes": 0, "delta_paid": 0,
                            "stage1_not_true_ann": 1},
          "claim_producer_labels_ceiling")
    sl = claim["slice"]
    check(sl["t"] == 18 and sl["branch"] == "A"
          and sl["kerDim"] == KER and sl["local_dim"] == LOCAL_DIM,
          "claim_slice_header")
    check(sl["export_sha256"] == SEL_SHA, "claim_slice_export_sha")
    check(sl["labels"] == {"GRH": 1, "certifyResult": 0, "isoUsed": 0,
                           "omittedModelBadPrimes": [],
                           "q_computed": 0, "tag": TAG},
          "claim_slice_labels_ceiling")
    check(sl["sigma_shape"] == [LOCAL_DIM, KER], "claim_sigma_shape_field")
    check(sl["sigmaD0"] == truth["sigma_d0"], "claim_slice_sigmaD0")
    check(sl["d0_coords"] == truth["d0_coords"], "claim_slice_d0_coords")
    check(sl["span_enlarged"] == KER, "claim_span_enlarged")
    check(sl["cond1_enlarged"] == 1, "claim_cond1_enlarged")
    check(sl["cond2_vacuous_enlarged"] == 1, "claim_cond2_vacuous")
    check(sl["pi2_eq_im_sigma"] == 1, "claim_pi2_eq_im_sigma")
    check(sl["pi2_sha256"] == ENUM_SHA, "claim_pi2_sha256")
    check(sl["im_sigma_sha256"] == ENUM_SHA, "claim_im_sigma_sha256")

    # basis and coords: binding to recomputation from (u,v)/orbit
    check(claim["basis"] == BASIS, "claim_basis_order_exact")
    check(set(claim["coords"]) == set(ALL_NAMES), "claim_coords_names")
    check(set(claim["basis_coords"]) == set(BASIS),
          "claim_basis_coords_names")
    for name in ALL_NAMES:
        check(claim["coords"][name] == truth["coords"][name],
              "claim_coords_recomputed_" + name)
        check(claim["pairings"][name] == truth["pairings"][name],
              "claim_pairing_recomputed_" + name)
        check(claim["pairings"][name]
              == mat_vec(sigma_rows, vec_mask(claim["coords"][name])),
              "claim_pairing_eq_sigma_coords_" + name)
    for name in BASIS:
        check(claim["basis_coords"][name] == claim["coords"][name],
              "claim_basis_coords_consistent_" + name)
    check(claim["coords"]["crack24_deg14"][10] == 1,
          "claim_crack24_c11")
    check(all(claim["coords"][nm][10] == 0 for nm in BASIS[:-1]),
          "claim_other_basis_c11_zero")

    # orbit block: no Mumford names, families/phi/coords/pairing bound
    check(set(claim["orbit"]) == {str(d) for d in ORBIT_SPEC},
          "claim_orbit_keys")
    for d, (families, phi) in ORBIT_SPEC.items():
        rec = claim["orbit"][str(d)]
        check(set(rec) == {"d", "families", "phi", "coords", "pairing"},
              "claim_orbit_record_keys_d%d" % d)
        check(rec["d"] == d, "claim_orbit_d%d" % d)
        check(rec["families"] == families, "claim_orbit_families_d%d" % d)
        check(rec["phi"] == phi, "claim_orbit_phi_d%d" % d)
        check(rec["coords"] == truth["orbit"][str(d)]["coords"],
              "claim_orbit_coords_d%d" % d)
        check(rec["pairing"] == truth["orbit"][str(d)]["pairing"],
              "claim_orbit_pairing_d%d" % d)

    # Mumford block: pinned (u,v,q), exact division on claimed data,
    # v sign flip is drift even though coords are u-only.
    check(set(claim["mumford"]) == set(MUMFORD_PINS),
          "claim_mumford_keys")
    for name, pin in MUMFORD_PINS.items():
        rec = claim["mumford"][name]
        check(set(rec) == {"basis", "degree", "u", "v", "q",
                           "coords", "pairing"},
              "claim_mumford_record_keys_" + name)
        check(rec["basis"] == pin["basis"], "claim_mumford_basis_" + name)
        check(rec["degree"] == pin["degree"],
              "claim_mumford_degree_" + name)
        exact_division_checks(rec["u"], rec["v"], rec["q"],
                              "claim_" + name)
        check(rec["u"] == pin["u"], "claim_mumford_u_pin_" + name)
        check(rec["v"] == pin["v"], "claim_mumford_v_pin_sign_" + name)
        check(rec["q"] == pin["q"], "claim_mumford_q_pin_" + name)
        check(rec["coords"] == truth["mumford"][name]["coords"],
              "claim_mumford_coords_" + name)
        check(rec["pairing"] == truth["mumford"][name]["pairing"],
              "claim_mumford_pairing_" + name)

    # span / pi2 / im(sigma) from the claimed basis and sigma itself
    basis_masks = [vec_mask(claim["coords"][nm]) for nm in claim["basis"]]
    check(f2_rank_masks(basis_masks, KER) == KER, "claim_basis_rank11")
    span = span_masks(basis_masks)
    check(span == set(range(1 << KER)), "claim_basis_span_all")
    # pi2 masks: subset xors of claimed basis pairings (sigma linear,
    # pairings already bound to sigma*coords above); im(sigma) masks:
    # subset xors of claimed sigma columns.
    pi2_masks = span_masks([vec_mask(claim["pairings"][nm])
                            for nm in claim["basis"]])
    col_masks = [vec_mask([sigma[i][j] for i in range(LOCAL_DIM)])
                 for j in range(KER)]
    im_masks = span_masks(col_masks)
    check(pi2_masks == im_masks == truth["enum_masks"],
          "claim_pi2_eq_im_sigma_recomputed")
    for field in ("pi2_enlarged", "im_sigma"):
        enum = claim[field]
        check(len(enum) == 2048, "claim_%s_size2048" % field)
        check(all(len(v) == LOCAL_DIM for v in enum),
              "claim_%s_vec_len37" % field)
        check(enum == sorted(enum), "claim_%s_sorted" % field)
        check(len({tuple(v) for v in enum}) == 2048,
              "claim_%s_nodup" % field)
        check(enum == truth["enumeration"],
              "claim_%s_eq_recomputed" % field)
        check(enum_hash(enum) == ENUM_SHA, "claim_%s_hash" % field)

    # Lean literal binding (section 5.5)
    lean = claim["lean"]
    check(lean["theorems"] == 81, "claim_lean_theorems81")
    check(lean["defs"] == 80, "claim_lean_defs80")
    check(lean["imports"] == 0, "claim_lean_imports0")
    check(all(v == 0 for v in lean["banned"].values()),
          "claim_lean_no_sorry_admit_axiom_native")
    check(lean["decide_all"] == 1, "claim_lean_every_theorem_decide_kernel")
    check(lean["gamma"] == [claim["coords"][nm] for nm in BASIS],
          "claim_lean_gammaCoords18Enlarged")
    check(lean["sigma_cols"]
          == [[sigma[i][j] for i in range(LOCAL_DIM)]
              for j in range(KER)],
          "claim_lean_sigmaCols18_transpose")
    check(lean["sigma_d0"] == truth["sigma_d0"], "claim_lean_sigmaD0_18")
    check(lean["pi2"] == truth["enumeration"],
          "claim_lean_pi2Gamma18Enlarged")
    check(lean["im"] == truth["enumeration"], "claim_lean_imSigma18")
    check(lean["pi2"] == lean["im"], "claim_lean_pi2_eq_im")
    return True


# ---------- mutations (section 5.6, binding) ----------
def run_mutations(claim, truth):
    log = []

    def clone_claim():
        out = {k: copy.deepcopy(v) for k, v in claim.items()
               if k not in ("pi2_enlarged", "im_sigma", "lean")}
        out["pi2_enlarged"] = [list(r) for r in claim["pi2_enlarged"]]
        out["im_sigma"] = [list(r) for r in claim["im_sigma"]]
        lean = dict(claim["lean"])
        lean["gamma"] = [list(r) for r in claim["lean"]["gamma"]]
        lean["sigma_cols"] = [list(r)
                              for r in claim["lean"]["sigma_cols"]]
        lean["sigma_d0"] = list(claim["lean"]["sigma_d0"])
        lean["pi2"] = [list(r) for r in claim["lean"]["pi2"]]
        lean["im"] = [list(r) for r in claim["lean"]["im"]]
        lean["banned"] = dict(claim["lean"]["banned"])
        out["lean"] = lean
        return out

    def expect_reject(mid, label, mutate):
        mutated = clone_claim()
        mutate(mutated)
        try:
            check_claim(mutated, truth)
        except AssertionError:
            log.append({"id": mid, "label": label, "rejected": 1})
            return
        fail("mutation_not_rejected_" + mid)

    # control: genuine claim passes the identical checker
    check(check_claim(clone_claim(), truth), "control_claim")

    # every u coeff perturbed +-1 and every v coeff +1, crack24 and
    # crack21_deg14 (15 + 14 = 29 each): exact-division/pin refusal
    for name in ("crack24_deg14", "crack21_deg14"):
        for i in range(len(MUMFORD_PINS[name]["u"])):
            delta = 1 if i % 2 == 0 else -1
            expect_reject(
                "u_coeff_%s_%d" % (name, i),
                "u coeff %d %+d: exact division / pin" % (i, delta),
                lambda c, n=name, i=i, d=delta:
                c["mumford"][n]["u"].__setitem__(
                    i, c["mumford"][n]["u"][i] + d))
        for i in range(len(MUMFORD_PINS[name]["v"])):
            expect_reject(
                "v_coeff_%s_%d" % (name, i),
                "v coeff %d +1: exact division / pin" % i,
                lambda c, n=name, i=i:
                c["mumford"][n]["v"].__setitem__(
                    i, c["mumford"][n]["v"][i] + 1))
        expect_reject(
            "v_sign_flip_" + name,
            "v -> -v involuted divisor: pin drift refusal",
            lambda c, n=name: c["mumford"][n].__setitem__(
                "v", [-x for x in c["mumford"][n]["v"]]))

    # basis coord bit flips: >=22, incl. crack24 c11 and each basis
    # element's first set bit
    for idx, name in enumerate(BASIS):
        first_set = next(j for j, b in enumerate(truth["coords"][name])
                         if b)
        second = 10 if name == "crack24_deg14" else (first_set + 5) % KER
        for bit in (first_set, second):
            def flip(c, n=name, bit=bit):
                c["coords"][n][bit] ^= 1
                c["basis_coords"][n][bit] ^= 1
            expect_reject(
                "coord_bitflip_%s_c%d" % (name, bit + 1),
                "basis coord bit flip vs recomputation", flip)

    # each basis element dropped (crack24 drop lands on the
    # 1024-element index-2 span, checked in truth recomputation)
    for name in BASIS:
        expect_reject(
            "basis_drop_" + name, "basis size/rank/pi2 refusal",
            lambda c, n=name: c.__setitem__(
                "basis", [b for b in c["basis"] if b != n]))
    expect_reject(
        "crack24_replaced_by_crack21_duplicate",
        "duplicate basis element, span/pi2 refusal",
        lambda c: c["basis"].__setitem__(-1, "crack21_deg14"))
    for name in NONBASIS:
        expect_reject(
            "nonbasis_promotion_" + name,
            "calibration record promoted into basis",
            lambda c, n=name: c["basis"].__setitem__(-1, n))
    expect_reject(
        "crack21_deg15_wrong_header_coords",
        "erroneous header vector substituted",
        lambda c: c["coords"].__setitem__(
            "crack21_deg15", list(WRONG_CRACK21_15)))

    # pairing bit flips (>=4, incl. crack24)
    for name, bit in (("D0", 0), ("D3", 0), ("crack21_deg14", 0),
                      ("crack24_deg14", 0), ("crack24_deg14", 36)):
        expect_reject(
            "pairing_bitflip_%s_%d" % (name, bit),
            "pairing vs recomputation and sigma*coords",
            lambda c, n=name, b=bit:
            c["pairings"][n].__setitem__(b, c["pairings"][n][b] ^ 1))

    # sigma column zeroed / two columns swapped
    def zero_col(c):
        for row in c["selmer"]["sigmaMatrix"]:
            row[0] = 0
    expect_reject("sigma_column_zeroed", "sigma vs pinned export",
                  zero_col)

    def swap_cols(c):
        for row in c["selmer"]["sigmaMatrix"]:
            row[0], row[1] = row[1], row[0]
    expect_reject("sigma_columns_swapped", "sigma vs pinned export",
                  swap_cols)

    # label flips
    label_mutations = [
        ("label_GRH_1to0", "GRH ceiling",
         lambda c: c["producer_header"]["labels"].__setitem__("GRH", 0)),
        ("label_slice_GRH_1to0", "GRH ceiling",
         lambda c: c["slice"]["labels"].__setitem__("GRH", 0)),
        ("label_certify_0to1", "certify/GRH pin",
         lambda c: c["slice"]["labels"].__setitem__("certifyResult", 1)),
        ("label_selmer_certify_0to1", "certify/GRH pin",
         lambda c: c["selmer"].__setitem__("certifyResult", 1)),
        ("label_isoUsed_0to1", "isoUsed pin",
         lambda c: c["selmer"].__setitem__("isoUsed", 1)),
        ("label_depUsed_0to1", "depUsed pin",
         lambda c: c["selmer"].__setitem__("depUsed", 1)),
        ("label_omitted_to_269", "omittedModelBadPrimes pin",
         lambda c: c["selmer"].__setitem__(
             "omittedModelBadPrimes", [269])),
        ("label_kerDim_11to10", "kerDim pin",
         lambda c: c["selmer"].__setitem__("kerDim", 10)),
        ("label_kerDimUpper_11to12", "kerDimUpper pin",
         lambda c: c["selmer"].__setitem__("kerDimUpper", 12)),
        ("label_kerSigmaDim_0to1", "kerSigmaDim/cond1 pin",
         lambda c: c["selmer"].__setitem__("kerSigmaDim", 1)),
        ("label_branch_AtoB", "branch pin",
         lambda c: c["selmer"].__setitem__("branch", "B")),
        ("label_localDim_37to36", "localDim pin",
         lambda c: c["selmer"].__setitem__("localDim", 36)),
        ("label_tag_changed", "tag pin",
         lambda c: c["slice"]["labels"].__setitem__("tag", "q_computed")),
        ("label_q_computed_0to1", "q_computed pin, S1b n/a",
         lambda c: c["slice"]["labels"].__setitem__("q_computed", 1)),
        ("label_qSet_injected", "qSet key refusal",
         lambda c: c["slice"].__setitem__("qSet", [])),
        ("label_verifier_owed_1to0", "producer owed flag must stay 1",
         lambda c: c["producer_header"].__setitem__(
             "independent_verifier_owed", 0)),
    ]
    for mid, label, mutate in label_mutations:
        expect_reject(mid, label, mutate)

    # hash tampering, each of the three pins, one hex digit
    for key in ("selmer", "producer", "lean"):
        def tamper(c, k=key):
            h = c["hashes"][k]
            c["hashes"][k] = ("0" if h[0] != "0" else "1") + h[1:]
        expect_reject("hash_tamper_" + key, "pinned input sha256",
                      tamper)

    # enumeration drop / duplicate / single-bit flip, both enums
    for field in ("pi2_enlarged", "im_sigma"):
        expect_reject("enum_drop_" + field, "enumeration size/hash",
                      lambda c, f=field: c[f].pop())
        expect_reject(
            "enum_duplicate_" + field, "enumeration Nodup/hash",
            lambda c, f=field: c[f].__setitem__(-1, list(c[f][0])))

        def bitflip(c, f=field):
            c[f][0][0] ^= 1
            c[f].sort()
        expect_reject("enum_bitflip_" + field, "enumeration hash/eq",
                      bitflip)
    expect_reject(
        "pi2_substituted_span10_1024", "index-2 subspace substituted",
        lambda c: c.__setitem__("pi2_enlarged",
                                copy.deepcopy(truth["pi2_span10"])))
    expect_reject(
        "pi2_substituted_D0_2", "old pi2(<D0>) substituted",
        lambda c: c.__setitem__("pi2_enlarged",
                                copy.deepcopy(truth["pi2_old"])))
    expect_reject(
        "basis_order_permuted", "basis order / Lean gamma binding",
        lambda c: c["basis"].__setitem__(
            slice(0, 2), [c["basis"][1], c["basis"][0]]))

    def mumford_into_orbit(c):
        c["orbit"]["crack24_deg14"] = c["mumford"].pop("crack24_deg14")
    expect_reject("mumford_record_in_orbit_block",
                  "block separation", mumford_into_orbit)

    def orbit_into_mumford(c):
        c["mumford"]["D3"] = c["orbit"].pop("3")
    expect_reject("orbit_record_in_mumford_block",
                  "block separation", orbit_into_mumford)
    return log


# ---------- artefact + main ----------
def build_artefact(truth, mutations):
    coords = truth["coords"]
    slice_out = {
        "basis": list(BASIS),
        "basis_coords": {nm: coords[nm] for nm in BASIS},
        "coords": {nm: coords[nm] for nm in ALL_NAMES},
        "orbit": {d: truth["orbit"][d]
                  for d in sorted(truth["orbit"], key=int)},
        "mumford": {nm: truth["mumford"][nm]
                    for nm in ("crack21_deg14", "crack24_deg14",
                               "crack21_deg15")},
        "d0": {"beta": truth["d0_beta"],
               "local": truth["locals"]["D0"],
               "pairing": truth["pairings"]["D0"],
               "coords": coords["D0"]},
        "sigma_shape": [LOCAL_DIM, KER],
        "sigmaD0": truth["sigma_d0"],
        "span_enlarged": 11,
        "span_without_crack24": 10,
        "pi2_size": 2048,
        "im_sigma_size": 2048,
        "pi2_sha256": ENUM_SHA,
        "im_sigma_sha256": ENUM_SHA,
        "pi2_eq_im_sigma": 1,
        "cond1_enlarged": 1,
        "cond2_vacuous_enlarged": 1,
        "lean_binding": {"gamma_rows": 11, "sigma_cols": 11,
                         "pi2_rows": 2048, "im_rows": 2048,
                         "all_equal": 1},
    }
    return {
        "schema": "swarm112_t18_enlarged_independent_verify/v1",
        "verifier": "drafts/swarm112_t18_enlarged_independent_verify.py",
        "inputs": {
            "selmer": {"path": SEL_PATH, "sha256": SEL_SHA},
            "producer_artefact": {"path": PROD_PATH, "sha256": PROD_SHA},
            "lean": {"path": LEAN_PATH, "sha256": LEAN_SHA,
                     "lines": LEAN_LINES, "bytes": LEAN_BYTES},
        },
        "labels": {"GRH": 1, "closes": 0, "delta_paid": 0,
                   "stage1_not_true_ann": 1, "q_computed": 0,
                   "tag": TAG},
        "independence": {"imports_producer": 0,
                         "imported_modules": IMPORTED_MODULES,
                         "ast_guard": 1},
        "slices": {"18": slice_out},
        "mutations": mutations,
        "mutations_rejected": len(mutations),
        "verdict": {"independent_verifier_owed": 0,
                    "quotable_tag": TAG, "GRH": 1,
                    "stage1_not_true_ann": 1, "closes": 0,
                    "delta_paid": 0},
    }


def main():
    log = ["swarm112 t18 enlarged independent verifier "
           "(spec drafts/swarm112_t18_verifier_spec.md)",
           "independence: ast_guard=1 imports_producer=0 "
           "imported_modules=%s" % ",".join(IMPORTED_MODULES),
           "pins: selmer=%s producer=%s lean=%s"
           % (SEL_SHA[:12], PROD_SHA[:12], LEAN_SHA[:12])]
    try:
        truth, claim = recompute(log)
        check(check_claim(claim, truth), "genuine_claim_rejected")
        log.append("coords_recomputed=15/15 D0_calibration=1 "
                   "ambiguity_dim=%d lean_binding=1 "
                   "gamma_rows=11 sigma_cols=11 pi2_rows=2048 "
                   "im_rows=2048" % truth["ambiguity_dim"])
        mutations = run_mutations(claim, truth)
        check(len(mutations) >= 64, "mutation_floor_64")
        check(all(m["rejected"] == 1 for m in mutations),
              "mutations_all_rejected")
        artefact = build_artefact(truth, mutations)
        # atomic write, only on full pass
        tmp_path = OUT_JSON + ".tmp"
        with open(tmp_path, "w") as fh:
            json.dump(artefact, fh, indent=1, sort_keys=True)
            fh.write("\n")
        os.rename(tmp_path, OUT_JSON)
        n = len(mutations)
        log.append("wrote %s mutations_rejected=%d" % (OUT_JSON, n))
        log.append(
            "Friction footer: producer artefact carries everything "
            "except independence; guard is coords recomputed from "
            "pinned (u,v)/orbit data with disjoint implementations, "
            "artefact values only as claims, AST import guard "
            "in-code, Lean-literal binding so the claim attaches to "
            "the bridge file, not JSON. Ceilings GRH=1 Stage-1 "
            "q_computed=0 delta_paid=0 closes=0; quotable only "
            "jointly with Lean EXIT:0 + axioms gate.")
        log.append(
            "RESULT swarm112_t18_enlarged_independent_verify "
            "basis=11 span=11/11 span_without_crack24=10 "
            "crack24_c11=1 mumford_exact=3/3 orbit_exact=11/11 "
            "coords_recomputed=15/15 pi2=2048 im_sigma=2048 "
            "pi2_eq_im=1 cond1=1 lean_binding=1 imports_producer=0 "
            "mutations=%d/%d GRH=1 stage1=1 q_computed=0 "
            "delta_paid=0 closes=0 EXIT:0" % (n, n))
        text = "\n".join(log) + "\n"
        with open(OUT_LOG, "w") as fh:
            fh.write(text)
        sys.stdout.write(text)
        return 0
    except AssertionError as exc:
        sys.stdout.write("\n".join(log) + "\n")
        print("FAIL swarm112_t18_enlarged_independent_verify "
              "label=%s GRH=1 stage1=1 q_computed=0 delta_paid=0 "
              "closes=0 EXIT:1" % exc)
        return 1


if __name__ == "__main__":
    sys.exit(main())
