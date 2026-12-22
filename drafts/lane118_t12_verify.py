#!/usr/bin/env python3
"""Lane118-1: INDEPENDENT verification of the moonshot239 t12 claim.

CLAIM under test (drafts/moonshot239.md/.log, lane117_coordinator.md):
at t=12, f = 1+4y+...+4y^23, the known orbit+D0 span is 5/7 inside
the computed GRH-conditional kernel (kerDim=7), and 40 raising
factors u (v-first search) with annihilator types (1,0) and (1,1)
w.r.t. annihilators [0,0,0,0,1,0,0], [0,0,0,1,0,1,0] raise the span
to 7/7.  Smallest hits: u=[1,-1,1,-1,1,-1,1], v=[-1,0,-2,0,-2],
coords [1,0,0,0,1,1,1]; u=[1,2,2,1,1], v=[-5,-4,6,14],
coords [0,1,0,0,1,0,0].

Independence: this script does NOT rerun moonshot239.py and does not
reuse its FastLocal/functional scoring.  Polynomial division/gcd,
cyclotomics (Mobius), F2 linear algebra (bitmask), and the P2 local
square-class log are reimplemented here from the definitions:
  K = Q[z]/(g), g = z^23 + 4*sum_{i<23} z^i, theta = 1/z,
  delta(D_u) = (-1)^m u(theta), m = deg u (monic u), i.e. mod squares
  beta = rev(u) if m even, beta = -z*rev(u) if m odd;
  R2 basis {z^i, i<12} u {pi z^i, i<11}, pi = z^12/2, A = R2/8R2.
The A multiplication table is derived once from exact rational
arithmetic in K (basis-pair products reduced mod g, basis coeffs
mod 8), not from orbit_coords' recursive _mono table.  Filtration
inverse factors are precomputed once.  The only repo data consumed
are (i) the 40 claimed (u,v,coords,phi) rows parsed from
drafts/moonshot239.log and (ii) the exported ambient generators /
pairing matrix P / sigma matrix in drafts/t12_selmer_fast_v3.json
(canonical definition: drafts/mumford_gap.py Slice.coords_of_beta
+ beta_of_u, drafts/orbit_coords.py LocalRing; cross-checked at the
end against Slice itself, bytecode writing disabled).

Checks: (a) u | v^2-f exactly over Z for all 40 (own rational
division, integer quotient, remainder 0), v mod u == claimed v,
separability/gcd conditions; (b) D0 and orbit base recomputed,
base rank 5, annihilator space exactly the claimed basis;
(c) full kernel coords for all 40 hits vs claimed, phi types;
(d) F2 span ranks base / base+each smallest / base+both / base+all;
(e) mutation controls (v+1, u perturbed, beta*(1+pi), square
invariance, annihilator mutation).

Caveat (whole): kerDim=7 is the computed GRH-conditional kernel
(export provenance certifyResult=0, isoUsed=0, kerDimUpper=7).
Span-full inside it is NOT unconditional closure: saturation of the
enlarged Gamma, enlarged-Gamma cond2, Coleman fusion and
delta_class remain owed.  delta_paid=0, closes=0 either way.
No Lean, no git, no commit/push.
"""
import ast
import json
import os
import re
import sys
import time
import traceback
from collections import Counter
from fractions import Fraction

sys.dont_write_bytecode = True
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T0 = time.time()
T, N, E = 12, 23, 23          # t, deg f = 2t-1, ramification index
FAILURES = []


def check(name, cond, detail=""):
    print(f"{'PASS' if cond else 'FAIL'} {name} {detail}".rstrip(),
          flush=True)
    if not cond:
        FAILURES.append(name)
    return bool(cond)


# ---------- exact rational polynomials, coeffs low->high ----------
def trim(a):
    a = list(a)
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    return a


def pmul(a, b):
    r = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    r[i + j] += x * y
    return trim(r)


def pdivmod(a, b):
    """Generic division over Q (no monic assumption)."""
    a = [Fraction(x) for x in a]
    b = [Fraction(x) for x in b]
    assert any(b)
    if len(a) < len(b):
        return [Fraction(0)], trim(a)
    q = [Fraction(0)] * (len(a) - len(b) + 1)
    r = a[:]
    for k in range(len(a) - len(b), -1, -1):
        c = r[k + len(b) - 1] / b[-1]
        q[k] = c
        for j in range(len(b)):
            r[k + j] -= c * b[j]
    return trim(q), trim(r[:len(b) - 1] or [Fraction(0)])


def pgcd(a, b):
    a = trim([Fraction(x) for x in a])
    b = trim([Fraction(x) for x in b])
    while not (len(b) == 1 and b[0] == 0):
        _, r = pdivmod(a, b)
        a, b = b, r
    return a


F12 = [1] + [4] * 23                       # f, degree 23


def v2_minus_f(v):
    d = [Fraction(0)] * 24
    sq = pmul(v, v)
    for i, x in enumerate(sq):
        if i >= len(d):
            d += [Fraction(0)] * (i - len(d) + 1)
        d[i] += x
    for i, x in enumerate(F12):
        d[i] -= x
    return trim(d)


def mobius(m):
    cnt, p = 0, 2
    while p * p <= m:
        if m % p == 0:
            cnt += 1
            m //= p
            if m % p == 0:
                return 0
        p += 1
    if m > 1:
        cnt += 1
    return -1 if cnt % 2 else 1


def cyclo(d):
    """Phi_d via prod_{e|d} (x^e-1)^{mu(d/e)}, exact division."""
    num, den = [Fraction(1)], [Fraction(1)]
    for e in range(1, d + 1):
        if d % e:
            continue
        poly = [Fraction(-1)] + [Fraction(0)] * (e - 1) + [Fraction(1)]
        if mobius(d // e) == 1:
            num = pmul(num, poly)
        elif mobius(d // e) == -1:
            den = pmul(den, poly)
    q, r = pdivmod(num, den)
    assert all(x == 0 for x in r) and all(x.denominator == 1 for x in q)
    return [int(x) for x in q]


# ---------- F2 linear algebra (bitmask) ----------
def f2_solve(mat, rhs):
    """(particular, nullspace basis) or None. mat: rows of 0/1."""
    rows, cols = len(mat), len(mat[0])
    aug = []
    for i in range(rows):
        bits = 0
        for j in range(cols):
            if mat[i][j] & 1:
                bits |= 1 << j
        if rhs[i] & 1:
            bits |= 1 << cols
        aug.append(bits)
    piv, rr = [], 0
    for c in range(cols):
        p = next((i for i in range(rr, rows) if (aug[i] >> c) & 1), None)
        if p is None:
            continue
        aug[rr], aug[p] = aug[p], aug[rr]
        for i in range(rows):
            if i != rr and ((aug[i] >> c) & 1):
                aug[i] ^= aug[rr]
        piv.append(c)
        rr += 1
    for i in range(rows):
        if aug[i] & ((1 << cols) - 1) == 0 and ((aug[i] >> cols) & 1):
            return None
    x = [0] * cols
    for i, c in enumerate(piv):
        x[c] = (aug[i] >> cols) & 1
    null = []
    for fc in range(cols):
        if fc in piv:
            continue
        vec = [0] * cols
        vec[fc] = 1
        for i, c in enumerate(piv):
            vec[c] = (aug[i] >> fc) & 1
        null.append(vec)
    return x, null


def f2_rank(vecs):
    if not vecs:
        return 0
    mat = [list(v) for v in vecs]
    rk = 0
    for c in range(len(mat[0])):
        p = next((i for i in range(rk, len(mat)) if mat[i][c]), None)
        if p is None:
            continue
        mat[rk], mat[p] = mat[p], mat[rk]
        for i in range(len(mat)):
            if i != rk and mat[i][c]:
                mat[i] = [a ^ b for a, b in zip(mat[i], mat[rk])]
        rk += 1
    return rk


def dot2(a, b):
    return sum(x * y for x, y in zip(a, b)) % 2


# ---------- K = Q[z]/(g) exact arithmetic ----------
def red_g(a):
    a = [Fraction(x) for x in a] + [Fraction(0)] * max(0, N - len(a))
    for k in range(len(a) - 1, N - 1, -1):
        c = a[k]
        if c:
            for i in range(N):
                a[k - N + i] -= 4 * c
    return a[:N]


def mul_g(a, b):
    p = [Fraction(0)] * (2 * N - 1)
    for i, x in enumerate(a):
        if x:
            for j, y in enumerate(b):
                if y:
                    p[i + j] += x * y
    return red_g(p)


def pow_g(a, k):
    r = [Fraction(1)] + [Fraction(0)] * (N - 1)
    a = red_g(a)
    while k:
        if k & 1:
            r = mul_g(r, a)
        a = mul_g(a, a)
        k >>= 1
    return r


def inv_g(a):
    """Inverse in K by solving the multiplication system over Q."""
    cols = []
    for j in range(N):
        ej = [Fraction(0)] * N
        ej[j] = Fraction(1)
        cols.append(mul_g(a, ej))
    m = [[cols[j][i] for j in range(N)] +
         [Fraction(1) if i == 0 else Fraction(0)] for i in range(N)]
    for c in range(N):
        p = next(i for i in range(c, N) if m[i][c] != 0)
        m[c], m[p] = m[p], m[c]
        piv = m[c][c]
        m[c] = [x / piv for x in m[c]]
        for i in range(N):
            if i != c and m[i][c]:
                fac = m[i][c]
                m[i] = [x - fac * y for x, y in zip(m[i], m[c])]
    return [m[i][N] for i in range(N)]


def v2_frac(x):
    x = Fraction(x)
    assert x != 0
    v, num, den = 0, abs(x.numerator), x.denominator
    while num % 2 == 0:
        num //= 2
        v += 1
    while den % 2 == 0:
        den //= 2
        v -= 1
    return v


class IndependentLocal:
    """P2 local square-class log, reimplemented from definitions.

    R2 basis index i: z^i (i<12, valuation 2i) or pi*z^(i-12)
    (i>=12, valuation 1+2(i-12)), pi = z^12/2.  An element of K with
    z-coeffs a_i has basis coeffs a_i (i<12), 2*a_i (i>=12).
    A = R2/8R2 arithmetic: basis-pair multiplication table derived
    from exact K products; then integer arithmetic mod 8.
    Local coords: [v_P mod 2] + unit coords in basis
    {1+pi^i, i odd <2e} u {5} by filtration (e=23)."""

    def __init__(self):
        self.r = [2 * i if i < T else 1 + 2 * (i - T) for i in range(N)]
        assert sorted(self.r) == list(range(N))
        self.pi_poly = [Fraction(0)] * N
        self.pi_poly[T] = Fraction(1, 2)
        self.pi_inv_poly = inv_g(self.pi_poly)
        assert mul_g(self.pi_poly, self.pi_inv_poly) == \
            [Fraction(1)] + [Fraction(0)] * (N - 1)
        # basis multiplication table from exact K arithmetic
        self.sparse = {}
        for j in range(N):
            ej = tuple(1 if i == j else 0 for i in range(N))
            for k in range(N):
                ek = tuple(1 if i == k else 0 for i in range(N))
                prod = self.to_A(mul_g(self.from_A(ej), self.from_A(ek)))
                self.sparse[(j, k)] = [(i, c) for i, c in enumerate(prod)
                                       if c]
        self.one = self.to_A([1])
        self.pi = self.to_A(self.pi_poly)
        self.pi_pows = [self.pow_A(self.pi, i) for i in range(2 * E + 1)]
        # filtration inverse factors, once
        self.factors = {}
        for i in range(1, 2 * E + 1):
            if i < 2 * E and i % 2 == 1:
                self.factors[i] = self.inv_unit(
                    self.add_A(self.one, self.pi_pows[i]))
            elif i < 2 * E:
                s = self.add_A(self.one, self.pi_pows[i // 2])
                self.factors[i] = self.inv_unit(self.mul_A(s, s))
            else:
                self.factors[i] = self.inv_unit(
                    tuple(5 if j == 0 else 0 for j in range(N)))

    def basis_coeffs(self, a):
        a = red_g(a)
        return [a[i] if i < T else 2 * a[i] for i in range(N)]

    def to_A(self, a):
        out = []
        for c in self.basis_coeffs(a):
            assert c == 0 or v2_frac(c) >= 0, ("not in R2", c)
            out.append(0 if c == 0 else
                       c.numerator * pow(c.denominator, -1, 8) % 8)
        return tuple(out)

    def from_A(self, u):
        return [Fraction(u[i]) if i < T else Fraction(u[i], 2)
                for i in range(N)]

    def mul_A(self, u, w):
        out = [0] * N
        for j, x in enumerate(u):
            if x:
                for k, y in enumerate(w):
                    if y:
                        c = x * y
                        for i, tc in self.sparse[(j, k)]:
                            out[i] = (out[i] + c * tc) % 8
        return tuple(out)

    def add_A(self, u, w):
        return tuple((x + y) % 8 for x, y in zip(u, w))

    def sub_A(self, u, w):
        return tuple((x - y) % 8 for x, y in zip(u, w))

    def pow_A(self, u, k):
        res = self.one
        while k:
            if k & 1:
                res = self.mul_A(res, u)
            u = self.mul_A(u, u)
            k >>= 1
        return res

    def val_A(self, u):
        best = 3 * E
        for i, c in enumerate(u):
            if c % 8 == 0:
                continue
            vv = 0 if c % 2 else (1 if c % 4 else 2)
            best = min(best, E * vv + self.r[i])
        return best

    def inv_unit(self, u):
        cols = []
        for k in range(N):
            ek = tuple(1 if i == k else 0 for i in range(N))
            cols.append([x % 2 for x in self.mul_A(u, ek)])
        mat = [[cols[k][i] for k in range(N)] for i in range(N)]
        sol = f2_solve(mat, [1] + [0] * (N - 1))
        assert sol is not None, "not a unit in A"
        x = tuple(sol[0])
        for _ in range(2):                    # Newton mod 8
            ux = self.mul_A(u, x)
            two_minus = tuple((2 * (1 if i == 0 else 0) - ux[i]) % 8
                              for i in range(N))
            x = self.mul_A(x, two_minus)
        assert self.mul_A(u, x) == self.one
        return x

    def unit_coords(self, u):
        assert self.val_A(u) == 0
        coords = {}
        for i in range(1, 2 * E + 1):
            vw = self.val_A(self.sub_A(u, self.one))
            if vw > i:
                continue
            assert vw == i, (i, vw)
            u = self.mul_A(u, self.factors[i])
            if i < 2 * E and i % 2 == 1:
                coords[i] = 1
            elif i == 2 * E:
                coords["5"] = 1
        assert self.val_A(self.sub_A(u, self.one)) > 2 * E
        return [coords.get(i, 0) for i in range(1, 2 * E, 2)] + \
            [coords.get("5", 0)]

    def local_coords(self, beta):
        a = red_g(beta)
        b = self.basis_coeffs(a)
        v = min(E * v2_frac(b[i]) + self.r[i]
                for i in range(N) if b[i] != 0)
        factor = pow_g(self.pi_inv_poly, v) if v >= 0 \
            else pow_g(self.pi_poly, -v)
        return [v % 2] + self.unit_coords(self.to_A(mul_g(a, factor)))


def beta_of_u(u):
    """delta(D_u) mod squares for monic u (canonical Slice.beta_of_u
    formula, re-derived in docstring)."""
    assert u[-1] == 1
    m = len(u) - 1
    beta = [((-1) ** m) * c for c in reversed(u)]
    if m % 2 == 1:
        beta = [0] + beta
    return beta


def main():
    # ---- parse claim ----
    hits = []
    pat = re.compile(r"HIT t=12 u=(\[.*?\]) v=(\[.*?\]) "
                     r"kernel_coords=(\[.*?\]) phi=\((\d+), (\d+)\)")
    with open(os.path.join(REPO, "drafts/moonshot239.log")) as fh:
        for line in fh:
            m = pat.match(line)
            if m:
                hits.append(dict(
                    u=ast.literal_eval(m.group(1)),
                    v=ast.literal_eval(m.group(2)),
                    coords=ast.literal_eval(m.group(3)),
                    phi=(int(m.group(4)), int(m.group(5)))))
    check("parse_40_hits", len(hits) == 40, f"parsed={len(hits)}")
    check("distinct_u", len({tuple(h['u']) for h in hits}) == 40)
    degs = sorted(len(h['u']) - 1 for h in hits)
    print(f"hit_degrees_sorted={degs}")
    smallest = sorted(hits, key=lambda h: len(h['u']))[:2]
    print(f"two_smallest_by_degree="
          f"{[(h['u'], h['v'], h['coords'], h['phi']) for h in smallest]}")

    # ---- (a) exact divisibility, own rational division ----
    n_div = n_vmod = n_gcd = 0
    for h in hits:
        u, v = h['u'], h['v']
        q, r = pdivmod(v2_minus_f(v), u)
        if (all(x == 0 for x in r)
                and all(x.denominator == 1 for x in q)
                and u[-1] == 1 and u[0] != 0 and len(v) < len(u)):
            n_div += 1
        _, rv = pdivmod(v, u)
        _, r2 = pdivmod(v2_minus_f([int(x) for x in rv]), u)
        if rv == [Fraction(x) for x in trim(v)] and \
                all(x == 0 for x in r2):
            n_vmod += 1
        du = trim([i * u[i] for i in range(1, len(u))])
        if len(pgcd(u, du)) == 1 and len(pgcd(u, F12)) == 1 \
                and len(pgcd(u, v)) == 1:
            n_gcd += 1
    check("a_divides_all40", n_div == 40,
          f"u|v^2-f integer quotient remainder0: {n_div}/40")
    check("a_v_mod_u_all40", n_vmod == 40,
          f"v mod u == claimed v and (v mod u)^2=f mod u: {n_vmod}/40")
    check("a_separable_gcd_all40", n_gcd == 40,
          f"gcd(u,u')=gcd(u,f)=gcd(u,v)=1: {n_gcd}/40")

    # ---- export + independent local log ----
    txt = open(os.path.join(REPO, "drafts/t12_selmer_fast_v3.json")).read()
    ex = json.loads(txt[txt.index("{"):])
    prov = ex.get("provenance") or {}
    print(f"export t={ex['t']} kerDim={ex['kerDim']} "
          f"kerDimUpper={ex['kerDimUpper']} isoUsed={ex['isoUsed']} "
          f"ambientDim={ex['ambientDim']} "
          f"certifyResult={prov.get('certifyResult')}")
    check("export_labels", ex['t'] == 12 and ex['kerDim'] == 7
          and ex['kerDimUpper'] == 7 and ex['isoUsed'] == 0
          and prov.get('certifyResult') == 0,
          "GRH-conditional kernel (certifyResult=0)")
    loc_ring = IndependentLocal()
    # local-log self-tests: basis reps, 5, deterministic squares
    reps_ok = True
    for idx, i in enumerate(range(1, 2 * E, 2)):
        uc = loc_ring.unit_coords(
            loc_ring.add_A(loc_ring.one, loc_ring.pi_pows[i]))
        reps_ok &= (uc[idx] == 1 and sum(uc) == 1)
    reps_ok &= loc_ring.unit_coords(
        tuple(5 if j == 0 else 0 for j in range(N))) == [0] * E + [1]
    seed = 11812
    for _ in range(5):
        vec = []
        for _i in range(N):
            seed = (1103515245 * seed + 12345) % (2 ** 31)
            vec.append(seed % 8)
        vec = tuple(vec)
        if loc_ring.val_A(vec) == 0:
            reps_ok &= loc_ring.unit_coords(
                loc_ring.mul_A(vec, vec)) == [0] * (E + 1)
    reps_ok &= loc_ring.local_coords([1, 2, 1]) == [0] * (E + 2)
    check("local_log_selftests", reps_ok,
          "basis reps {1+pi^i odd,5}, unit squares, (1+z)^2 all zero")

    amb = [[Fraction(int(a), int(b)) for a, b in row]
           for row in ex['ambientGeneratorCoeffs']]
    amb_coords = [loc_ring.local_coords(g) for g in amb]
    aamb = [[amb_coords[j][i] for j in range(len(amb))]
            for i in range(E + 2)]
    pair = ex['stollSigma']['sigmaPairingMatrix']       # 25 x 39
    sigma = ex['stollSigma']['sigmaMatrix']             # 25 x 7
    kb = ex['kernelBasis']                              # 39 x 7
    prod = [[sum(pair[i][k] * kb[k][j] for k in range(len(amb))) % 2
             for j in range(7)] for i in range(len(pair))]
    check("sigma_eq_P_kernelBasis", prod == sigma)
    sol0 = f2_solve(aamb, [0] * (E + 2))
    check("kerAamb_subset_kerP",
          sol0 is not None and all(
              all(dot2(pair[i], nv) == 0 for i in range(len(pair)))
              for nv in sol0[1]),
          f"dim ker(Aamb)={len(sol0[1]) if sol0 else None}")
    check("sigma_col_rank7",
          f2_rank([[sigma[i][j] for i in range(len(sigma))]
                   for j in range(7)]) == 7,
          "kernel coords unique if they exist")

    def kernel_coords(beta):
        """(local, pairing, kernel) or None outside ambient/sigma."""
        local = loc_ring.local_coords(beta)
        sol = f2_solve(aamb, local)
        if sol is None:
            return local, None, None
        pairing = [dot2(pair[i], sol[0]) for i in range(len(pair))]
        sol_c = f2_solve(sigma, pairing)
        if sol_c is None:
            return local, pairing, None
        assert sol_c[1] == [], "kernel coords not unique"
        return local, pairing, sol_c[0]

    # ---- (b) D0 + orbit base ----
    d0_local, d0_pair, d0_coords = kernel_coords([0, -1])
    print(f"D0 local={d0_local} pairing={d0_pair} coords={d0_coords}")
    check("b_D0_recompute",
          d0_coords == ex['d0Coords'] == ex['stollSigma']['d0Coords']
          and d0_pair == ex['stollSigma']['sigmaD0'],
          f"d0Coords={d0_coords}")
    fams = {}
    for d in range(2, 2 * T + 1):
        fl = []
        if (2 * T - 1) % d == 0:
            fl.append(('A', [1]))
        if (2 * T - 3) % d == 0:
            fl.append(('B', [1, 2]))
        if (2 * T) % d == 0 and d % 3 == 0:
            fl.append(('C', [1] + [0] * (d // 3 - 1) + [2]))
        if fl:
            fams[d] = fl
    check("b_orbit_ds", sorted(fams) == [3, 6, 7, 12, 21, 23, 24],
          f"d={sorted(fams)}")
    orbit_coords, orbit_local, orbit_exact = {}, {}, 0
    for d, fl in sorted(fams.items()):
        u = cyclo(d)
        for fam, v in fl:
            _, r = pdivmod(v2_minus_f(v), u)
            orbit_exact += all(x == 0 for x in r)
        assert (len(u) - 1) % 2 == 0
        local, _, coords = kernel_coords(u[::-1])   # rev Phi_d
        orbit_coords[d], orbit_local[d] = coords, local
        print(f"orbit d={d} fams={[f for f, _ in fl]} Phi={u} "
              f"coords={coords}")
    check("b_orbit_divisors_exact", orbit_exact ==
          sum(len(fl) for fl in fams.values()),
          f"Phi_d|v^2-f family checks={orbit_exact}")
    rel_a = orbit_coords[23] == d0_coords
    rel_b = [orbit_coords[3][i] ^ orbit_coords[7][i] ^
             orbit_coords[21][i] for i in range(7)] == d0_coords
    check("b_relations_AB", rel_a and rel_b,
          "sum_A coords = sum_B coords = d0Coords")
    base = [d0_coords] + [orbit_coords[d] for d in sorted(fams)]
    base_local = [d0_local] + [orbit_local[d] for d in sorted(fams)]
    print(f"base_coords(D0+orbit)={base}")
    check("b_base_rank5", f2_rank(base) == 5 and f2_rank(base_local) == 5,
          f"kernel rank={f2_rank(base)} local rank={f2_rank(base_local)}"
          f" of {len(base)} vectors")
    ann_claimed = [[0, 0, 0, 0, 1, 0, 0], [0, 0, 0, 1, 0, 1, 0]]
    ann_sol = f2_solve(base, [0] * len(base))
    check("b_annihilator_basis",
          ann_sol is not None
          and {tuple(x) for x in ann_sol[1]} ==
          {tuple(x) for x in ann_claimed}
          and all(dot2(phi, c) == 0 for phi in ann_claimed for c in base),
          f"annihilator nullspace={ann_sol[1] if ann_sol else None}")

    # ---- (c) full kernel coords for all 40 ----
    n_coords = n_phi = 0
    hit_coords, hit_local, phis = [], [], []
    for idx, h in enumerate(hits):
        local, _, coords = kernel_coords(beta_of_u(h['u']))
        hit_local.append(local)
        hit_coords.append(coords)
        phi = tuple(dot2(a, coords) for a in ann_claimed) \
            if coords is not None else None
        phis.append(phi)
        n_coords += coords == h['coords']
        n_phi += phi == h['phi']
        print(f"hit[{idx}] deg={len(h['u']) - 1} coords={coords} "
              f"claimed={h['coords']} phi={phi} claimed_phi={h['phi']}")
    check("c_coords_all40", n_coords == 40,
          f"independent coords == claimed: {n_coords}/40")
    check("c_phi_all40", n_phi == 40,
          f"phi == claimed: {n_phi}/40; counter={dict(Counter(phis))}")
    check("c_phi_types_present",
          Counter(phis) == Counter({(1, 1): 30, (1, 0): 10}),
          f"(1,0)x{Counter(phis)[(1, 0)]} (1,1)x{Counter(phis)[(1, 1)]}")
    small_coords = [kernel_coords(beta_of_u(h['u']))[2]
                    for h in smallest]
    check("c_smallest_two",
          smallest[0]['u'] == [1, 2, 2, 1, 1]
          and smallest[0]['v'] == [-5, -4, 6, 14]
          and small_coords[0] == [0, 1, 0, 0, 1, 0, 0]
          and smallest[1]['u'] == [1, -1, 1, -1, 1, -1, 1]
          and smallest[1]['v'] == [-1, 0, -2, 0, -2]
          and small_coords[1] == [1, 0, 0, 0, 1, 1, 1],
          f"deg4 coords={small_coords[0]} deg6 coords={small_coords[1]}")

    # ---- (d) span ranks ----
    r_base = f2_rank(base)
    r_each = [f2_rank(base + [c]) for c in small_coords]
    r_both = f2_rank(base + small_coords)
    r_all = f2_rank(base + hit_coords)
    r_local_all = f2_rank(base_local + hit_local)
    print(f"span ranks base={r_base} base+deg4={r_each[0]} "
          f"base+deg6={r_each[1]} base+both={r_both} "
          f"base+all40={r_all} local_base+all40={r_local_all} kerDim=7")
    check("d_span_5_to_7",
          (r_base, r_each, r_both, r_all, r_local_all) ==
          (5, [6, 6], 7, 7, 7),
          "base 5/7, each smallest alone 6/7, both/all 7/7")

    # ---- (e) mutation controls ----
    def divides(u, v):
        _, r = pdivmod(v2_minus_f(v), u)
        return all(x == 0 for x in r)
    mut_v = sum(not divides(h['u'], [h['v'][0] + 1] + h['v'][1:])
                for h in hits)
    mut_u0 = sum(not divides([h['u'][0] + 1] + h['u'][1:], h['v'])
                 for h in hits)
    mut_u1 = sum(not divides(h['u'][:1] + [h['u'][1] + 1] + h['u'][2:],
                             h['v']) for h in hits)
    check("e_mutation_division", (mut_v, mut_u0, mut_u1) == (40, 40, 40),
          f"v0+1 fails {mut_v}/40, u0+1 fails {mut_u0}/40, "
          f"u1+1 fails {mut_u1}/40")
    one_plus_pi = [Fraction(1)] + [Fraction(0)] * (N - 1)
    for i in range(N):
        one_plus_pi[i] += loc_ring.pi_poly[i]
    mut_beta = 0
    sq_inv = 0
    for h, local in zip(hits, hit_local):
        beta = beta_of_u(h['u'])
        mut_beta += loc_ring.local_coords(
            mul_g(beta, one_plus_pi)) != local
        sq_inv += loc_ring.local_coords(
            mul_g(beta, [1, 2, 1])) == local
    check("e_mutation_beta_1pluspi", mut_beta == 40,
          f"beta*(1+pi) local coords differ: {mut_beta}/40")
    check("e_square_invariance", sq_inv == 40,
          f"beta*(1+z)^2 local coords unchanged: {sq_inv}/40")
    ann_mut = [1, 0, 0, 0, 1, 0, 0]
    check("e_mutation_annihilator",
          any(dot2(ann_mut, c) for c in base),
          "bit0-flipped annihilator does not annihilate base")

    # ---- canonical Slice cross-check (definition located, not rerun
    #      moonshot scoring) ----
    sys.path.insert(0, os.path.join(REPO, "drafts"))
    from mumford_gap import Slice          # noqa: E402
    sl = Slice(12)
    canon_ok = (sl.ker_dim == 7 and sl.d0_coords == d0_coords
                and sl.orbit_kernel ==
                [orbit_coords[d] for d in sorted(fams)]
                and sl.span_kernel == 5)
    n_canon = 0
    for h, coords, local in zip(hits, hit_coords, hit_local):
        c_local, c_kernel = sl.coords_of_beta(
            sl.beta_of_u([Fraction(x) for x in h['u']]))
        n_canon += (c_kernel == coords and c_local == local)
    check("canonical_Slice_crosscheck", canon_ok and n_canon == 40,
          f"Slice(12) d0/orbit/span agree; hits local+kernel "
          f"agree {n_canon}/40")

    verdict = "LIVE" if not FAILURES else "REJECTED"
    print(f"RESULT lane118_t12_verify verdict={verdict} hits=40 "
          f"divides={n_div}/40 v_mod_u={n_vmod}/40 coords={n_coords}/40 "
          f"phi={n_phi}/40 phi10={Counter(phis)[(1, 0)]} "
          f"phi11={Counter(phis)[(1, 1)]} base_rank={r_base}/7 "
          f"base_plus_2smallest={r_both}/7 base_plus_all40={r_all}/7 "
          f"kerDim=7 kerDimUpper=7 isoUsed=0 certifyResult=0 "
          f"grh_conditional=1 delta_paid=0 closes=0 "
          f"failures={FAILURES}")
    print(f"EXIT:{0 if verdict == 'LIVE' else 1} "
          f"elapsed={time.time() - T0:.1f}s")
    return 0 if verdict == "LIVE" else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception:
        traceback.print_exc()
        print("RESULT lane118_t12_verify verdict=ERROR delta_paid=0 "
              "closes=0")
        print(f"EXIT:1 elapsed={time.time() - T0:.1f}s")
        sys.exit(1)
