#!/usr/bin/env python3
"""lane115-5: t17 enlarged-Gamma cond2 vacuity, post-iso-discharge.

Independent verifier artefact producer (swarm112_t17_cond2_spec.md
section 3 shape, schema swarm112_t17_enlarged_verify/v1).

Independence: imports NO orbit_coords / orbit_cond2 / mumford_gap /
crack30 / gen_cond2_bridge.  The dyadic square-class log, F2 algebra,
cyclotomic polynomials, exact Mumford division and all coordinates are
reimplemented here from the mathematics:
  C_17: X^2 = f(y), f = 1 + 4*(y+...+y^33), genus 16, branch A.
  K = Q(z)/(g), g = z^33 + 4*sum_{i<33} z^i, theta = 1/z.
  delta(D_u) = (-1)^m u(theta), m = deg u, i.e. mod squares
  beta(z) = (-1)^m rev(u)(z) * (z if m odd).
  Unique dyadic prime: e = 33 totally ramified, pi = z^17/2,
  R2 = Z[z,pi], basis z^i (i<17), pi z^i (i<16), valuations
  r = [0,2,...,32,1,3,...,31]; square classes in A = R2/8R2 via the
  filtration basis {pi} u {1+pi^i, i odd <66} u {5}.
  Pairing vector = P a where Aamb a = localcoords(beta), P and the
  ambient generators from the discharged v4 Selmer export; kernel
  coords c solve sigma c = P a (sigma injective, so c unique).

Inputs (sha256-pinned):
  drafts/lane115_t17_selmer_v4.json  (byte copy of
    t17_selmer_fast_v4.json from GHA run 51136831968 artefact
    heavy-slot-log; slot.log banked as drafts/lane115_t17_slot.log)
  drafts/t17_selmer_fast_v3.json     (pre-discharge export, used only
    for the preservation check + must-refuse mutation)

Output: drafts/lane115_t17_enlarged_verify.json

Ceiling: GRH=1 (certifyMode=certifyResult=0), Stage-1 not true-Ann,
q_computed=0.  Vacuity is pi2(Gamma_enlarged) = im(sigma) as sets on
the isoUsed=0 / kerDim=kerDimUpper=5 discharged export; halving is
therefore not applicable to cond2 (exclusion set empty) and was not
run.  Lean bridge emit/check remain owed (outside this lane's write
scope).  delta_paid=0, closes=0.
"""
import copy
import hashlib
import json
import os
import sys
from fractions import Fraction
from math import isqrt

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)

T = 17
N = 2 * T - 1            # 33, deg f = e
LOCAL_DIM = 35
V4_PATH = "drafts/lane115_t17_selmer_v4.json"
V4_SHA = "05e636f3731c374ee61abbab2f3e48ea9b5ab925ed1763baea2960c5748a5829"
V3_PATH = "drafts/t17_selmer_fast_v3.json"
V3_SHA = "7c4f7f18f98d12ada29b63b87712fd05d5e5925baeb601dda063ae1268808769"
OUT_PATH = "drafts/lane115_t17_enlarged_verify.json"
SCHEMA = "swarm112_t17_enlarged_verify/v1"

BASIS = ["D0", "D3", "D11", "crack21_deg16", "crack30_deg8"]
NONBASIS = ["D31", "D33", "crack30_deg12_alt",
            "crack30_deg12_nonraising"]
# Pinned coords (swarm112 spec section 1); recomputed below, never
# trusted: the run fails if recomputation disagrees.
PINNED_COORDS = {
    "D0": [1, 0, 1, 0, 0],
    "D3": [1, 0, 0, 0, 0],
    "D11": [1, 1, 0, 0, 0],
    "crack21_deg16": [1, 1, 0, 0, 1],
    "crack30_deg8": [1, 1, 1, 1, 0],
    "D31": [1, 0, 1, 0, 0],
    "D33": [1, 1, 1, 0, 0],
    "crack30_deg12_alt": [1, 0, 1, 1, 1],
    "crack30_deg12_nonraising": [1, 1, 1, 0, 1],
}
ORBIT_META = {"3": (["A"], 2), "11": (["A"], 10),
              "31": (["B"], 30), "33": (["A"], 20)}
MUMFORD = {
    "crack21_deg16": dict(
        degree=16, basis=True,
        u=[1, 0, -1, 0, 1, 0, -1, 0, 1, 1, -1, -1, 1, 1, -1, -1, 1],
        v=[3, 2, -2, -2, 0, 0, -2, -2, 2, 4, 0, -4, 0, 2, -2, -4]),
    "crack30_deg8": dict(
        degree=8, basis=True,
        u=[1, -1, -2, 1, 2, 0, -1, 0, 1],
        v=[5, -4, -10, 10, 16, 0, -8, -6]),
    "crack30_deg12_alt": dict(
        degree=12, basis=False,
        u=[1, 1, 2, 0, 0, -2, -1, -2, 0, 0, 2, 1, 1],
        v=[-9, -6, -8, 6, 4, 10, 4, 8, -4, -6, -10, -2]),
    "crack30_deg12_nonraising": dict(
        degree=12, basis=False,
        u=[2, 2, 1, 1, 1, 0, -1, -1, 0, 1, 0, 0, 1],
        v=[1, -2, -4, 0, 4, 4, 4, 4, 4, 0, -4, -4]),
}


# ---------- exact polynomials over Q (low -> high) ----------
def trim(p):
    p = [Fraction(c) for c in p]
    while len(p) > 1 and p[-1] == 0:
        p.pop()
    return p


def pdeg(p):
    p = trim(p)
    return -1 if p == [Fraction(0)] else len(p) - 1


def pmul(a, b):
    out = [Fraction(0)] * (len(a) + len(b) - 1)
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            out[i + j] += Fraction(x) * Fraction(y)
    return trim(out)


def psub(a, b):
    n = max(len(a), len(b))
    return trim([(Fraction(a[i]) if i < len(a) else Fraction(0)) -
                 (Fraction(b[i]) if i < len(b) else Fraction(0))
                 for i in range(n)])


def pdivmod(a, b):
    a, b = trim(a), trim(b)
    assert pdeg(b) >= 0
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    r = a[:]
    while pdeg(r) >= pdeg(b) >= 0:
        k = pdeg(r) - pdeg(b)
        c = r[pdeg(r)] / b[pdeg(b)]
        if k >= len(q):
            q += [Fraction(0)] * (k - len(q) + 1)
        q[k] += c
        r = psub(r, [Fraction(0)] * k + [c * x for x in b])
    return trim(q), trim(r)


def pgcd_deg(a, b):
    a, b = trim(a), trim(b)
    while pdeg(b) >= 0:
        _, r = pdivmod(a, b)
        a, b = b, r
    return pdeg(a)


def f_poly():
    return [Fraction(1)] + [Fraction(4)] * N


def exact_quotient(u, v):
    """q (ints) with v^2 - f = u*q exactly, else None."""
    if not u or u[-1] != 1 or u[0] == 0 or pdeg(v) >= len(u) - 1:
        return None
    q, r = pdivmod(psub(pmul(v, v), f_poly()), u)
    if r != [Fraction(0)] or any(c.denominator != 1 for c in q):
        return None
    return [int(c) for c in q]


_CYC = {1: [-1, 1]}


def cyclo(d):
    if d not in _CYC:
        num = [-1] + [0] * (d - 1) + [1]
        for e in range(1, d):
            if d % e == 0:
                q, r = pdivmod(num, cyclo(e))
                assert r == [Fraction(0)]
                num = [int(c) for c in q]
        _CYC[d] = num
    return _CYC[d]


def bareiss_det(mat):
    n = len(mat)
    a = [[int(x) for x in row] for row in mat]
    sign, prev = 1, 1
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
            a[i][k] = 0
        prev = a[k][k]
    return sign * a[n - 1][n - 1]


def resultant(u, w):
    du, dw = pdeg(u), pdeg(w)
    uh = [int(c) for c in reversed(trim(u))]
    wh = [int(c) for c in reversed(trim(w))]
    rows = []
    for s in range(dw):
        rows.append([0] * s + uh + [0] * (du + dw - s - len(uh)))
    for s in range(du):
        rows.append([0] * s + wh + [0] * (du + dw - s - len(wh)))
    return bareiss_det(rows)


# ---------- K = Q(z)/(g) arithmetic ----------
def mod_g(a):
    a = [Fraction(c) for c in a]
    if len(a) < N:
        a += [Fraction(0)] * (N - len(a))
    for k in range(len(a) - 1, N - 1, -1):
        c = a[k]
        if c:
            for i in range(N):
                a[k - N + i] -= 4 * c
            a[k] = Fraction(0)
    return a[:N]


def kmul(a, b):
    return mod_g(pmul(a, b))


def kpow(a, k):
    r = [Fraction(1)] + [Fraction(0)] * (N - 1)
    base = mod_g(a)
    while k:
        if k & 1:
            r = kmul(r, base)
        base = kmul(base, base)
        k >>= 1
    return r


def pi_poly():
    a = [Fraction(0)] * N
    a[T] = Fraction(1, 2)
    return a


def pi_inv_poly():
    # z^-1 = -(z^(N-1) + 4*sum_{i<N-1} z^i)/4 from g(z)=0; 1/pi = 2/z^T
    zinv = [Fraction(-1)] * (N - 1) + [Fraction(-1, 4)]
    return [2 * c for c in kpow(zinv, T)]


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


# R2 basis index i: z^i (i<T, val 2i) or pi*z^(i-T) (i>=T, val 1+2(i-T))
RVAL = [2 * i if i < T else 1 + 2 * (i - T) for i in range(N)]
assert sorted(RVAL) == list(range(N))


def zpoly_to_r2(coeffs):
    """z-poly (deg<N) -> R2 basis coeffs over Q."""
    return [coeffs[i] if i < T else 2 * coeffs[i] for i in range(N)]


def r2_to_zpoly(basis):
    return [Fraction(basis[i]) if i < T else Fraction(basis[i], 2)
            for i in range(N)]


def a_mul(x, y):
    """Multiply in A = R2/8R2 (basis vectors mod 8), integer form:
    z-poly of a basis vector is b_i (i<T), b_i/2 (i>=T); with
    X = 2*zpoly(x), Y = 2*zpoly(y) integral, prod coeffs c = (X*Y)/4
    after mod-g reduction (linear, so work mod 32); R2 out coeffs are
    c_i = P_i/4 (i<T) and 2*c_i = P_i/2 (i>=T), P = X*Y mod g."""
    X = [2 * x[i] if i < T else x[i] for i in range(N)]
    Y = [2 * y[i] if i < T else y[i] for i in range(N)]
    P = [0] * (2 * N - 1)
    for i, a in enumerate(X):
        if a:
            for j, b in enumerate(Y):
                if b:
                    P[i + j] = (P[i + j] + a * b) % 32
    for k in range(len(P) - 1, N - 1, -1):
        c = P[k] % 32
        if c:
            for i in range(N):
                P[k - N + i] = (P[k - N + i] - 4 * c) % 32
            P[k] = 0
    out = []
    for i in range(N):
        p = P[i] % 32
        if i < T:
            assert p % 4 == 0, ("A product not in R2", i, p)
            out.append((p // 4) % 8)
        else:
            assert p % 2 == 0, ("A product not in R2", i, p)
            out.append((p // 2) % 8)
    return out


def a_add(x, y):
    return [(a + b) % 8 for a, b in zip(x, y)]


def a_sub(x, y):
    return [(a - b) % 8 for a, b in zip(x, y)]


def a_pow(x, k):
    r = [1] + [0] * (N - 1)
    while k:
        if k & 1:
            r = a_mul(r, x)
        x = a_mul(x, x)
        k >>= 1
    return r


A_ONE = [1] + [0] * (N - 1)
A_PI = [0] * N
A_PI[T] = 1                     # pi * z^0


def a_valuation(x):
    best = 3 * N
    for i, c in enumerate(x):
        c %= 8
        if c:
            v = 0 if c % 2 else (1 if c % 4 else 2)
            best = min(best, N * v + RVAL[i])
    return best


_PI_POW = {}


def a_pi_pow(i):
    if i not in _PI_POW:
        _PI_POW[i] = a_pow(A_PI, i)
    return _PI_POW[i]


_INV = {}


def a_inv_unit(u):
    key = tuple(u)
    if key in _INV:
        return _INV[key][:]
    # inverse mod 2 by F2 solve on multiplication-by-u, then Newton
    cols = []
    for k in range(N):
        ek = [1 if i == k else 0 for i in range(N)]
        cols.append([v % 2 for v in a_mul(u, ek)])
    mat = [[cols[k][i] for k in range(N)] + [1 if i == 0 else 0]
           for i in range(N)]
    piv_row, r0 = {}, 0
    for c in range(N):
        piv = next((i for i in range(r0, N) if mat[i][c]), None)
        assert piv is not None, "not a unit in A"
        mat[r0], mat[piv] = mat[piv], mat[r0]
        for i in range(N):
            if i != r0 and mat[i][c]:
                mat[i] = [a ^ b for a, b in zip(mat[i], mat[r0])]
        piv_row[c] = r0
        r0 += 1
    inv = [mat[piv_row[c]][N] for c in range(N)]
    for _ in range(2):
        ui = a_mul(u, inv)
        inv = a_mul(inv, a_sub([2] + [0] * (N - 1), ui))
    assert a_mul(u, inv) == A_ONE
    _INV[key] = inv[:]
    return inv


def local_coords_unit(u):
    """Unit coords in {1+pi^i: i odd<2e} u {5}; length e+1 = 34."""
    coords = {}
    u = u[:]
    assert a_valuation(u) == 0
    for i in range(1, 2 * N + 1):
        vw = a_valuation(a_sub(u, A_ONE))
        if vw > i:
            continue
        assert vw == i, (i, vw)
        if i < 2 * N and i % 2 == 1:
            u = a_mul(u, a_inv_unit(a_add(A_ONE, a_pi_pow(i))))
            coords[i] = 1
        elif i < 2 * N:
            s = a_add(A_ONE, a_pi_pow(i // 2))
            u = a_mul(u, a_inv_unit(a_mul(s, s)))
        else:
            u = a_mul(u, a_inv_unit([5] + [0] * (N - 1)))
            coords["5"] = 1
    assert a_valuation(a_sub(u, A_ONE)) > 2 * N
    return [coords.get(i, 0) for i in range(1, 2 * N, 2)] + \
        [coords.get("5", 0)]


def local_coords(beta):
    """Square-class coords (length 35) of beta(z) in K^*/squares."""
    coeffs = mod_g([Fraction(c) for c in beta])
    basis = zpoly_to_r2(coeffs)
    vals = [(N * v2_frac(basis[i]) + RVAL[i], i)
            for i in range(N) if basis[i] != 0]
    assert vals, "beta = 0"
    v = min(vals)[0]
    factor = kpow(pi_inv_poly(), v) if v >= 0 else kpow(pi_poly(), -v)
    u_basis = zpoly_to_r2(kmul(coeffs, factor))
    u_vec = []
    for c in u_basis:
        if c == 0:
            u_vec.append(0)
        else:
            assert v2_frac(c) >= 0 and c.denominator % 2 == 1
            u_vec.append(c.numerator * pow(c.denominator, -1, 8) % 8)
    assert a_valuation(u_vec) == 0
    return [v % 2] + local_coords_unit(u_vec)


# ---------- F2 algebra ----------
def f2_solve(mat, rhs):
    rows, cols = len(mat), len(mat[0])
    aug = [row[:] + [rhs[i]] for i, row in enumerate(mat)]
    piv_cols, r0 = [], 0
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
    for fc in free:
        vec = [0] * cols
        vec[fc] = 1
        for i, c in enumerate(piv_cols):
            vec[c] = aug[i][fc]
        nullspace.append(vec)
    return particular, nullspace


def f2_rank(vecs):
    if not vecs:
        return 0
    mat = [v[:] for v in vecs]
    rows, cols, rank = len(mat), len(mat[0]), 0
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
    return [sum(row[j] * vec[j] for j in range(len(vec))) % 2
            for row in mat]


def mat_mul(a, b):
    return [[sum(a[i][k] * b[k][j] for k in range(len(b))) % 2
             for j in range(len(b[0]))] for i in range(len(a))]


def combo_cols(cols, coords):
    out = [0] * len(cols[0])
    for j, bit in enumerate(coords):
        if bit:
            out = [a ^ b for a, b in zip(out, cols[j])]
    return out


def beta_of_u(u):
    m = len(u) - 1
    beta = [Fraction((-1) ** m * c) for c in reversed(u)]
    if m % 2 == 1:
        beta = [Fraction(0)] + beta
    return beta


# ---------- artefact validation (mutation gate) ----------
def refuse_q_fields(obj, path=""):
    if isinstance(obj, dict):
        for k, v in obj.items():
            assert k not in ("qSet", "Y"), f"E-qSet-field {path}{k}"
            assert not (k == "q_computed" and v != 0), "E-qcomputed"
            assert not (k == "cond2_tag" and v == "q_computed"), \
                "E-cond2-tag-q"
            refuse_q_fields(v, path + k + ".")
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            refuse_q_fields(v, f"{path}[{i}].")


def validate(art, export, export_sha, recomputed):
    """Generator-shaped gate: artefact vs discharged export vs
    independently recomputed coords.  Raises AssertionError (labelled)
    on any drift; returns True only for the genuine record."""
    refuse_q_fields(art)
    assert art.get("schema") == SCHEMA, "E-schema"
    assert art.get("imports_orbit_coords_or_cond2") == 0, "E-imports"
    assert type(art.get("mutations_rejected")) is int and \
        art["mutations_rejected"] >= 1, "E-mutations-header"
    # export gate: iso discharge is load-bearing, v3 must refuse here
    assert export_sha == V4_SHA, "E-export-sha"
    assert export["t"] == T and export["branch"] == "A", "E-slice"
    assert export["isoUsed"] == 0, "E-isoUsed"
    assert export["depUsed"] == 0, "E-depUsed"
    assert export["kerDim"] == export["kerDimUpper"] == 5, "E-kerDim"
    assert export["omittedModelBadPrimes"] == [], "E-omitted"
    prov = export["provenance"]
    assert prov["certifyMode"] == 0 and prov["certifyResult"] == 0, \
        "E-certify"
    sigma = export["stollSigma"]
    assert sigma["localDim"] == LOCAL_DIM and sigma["kerSigmaDim"] == 0 \
        and sigma["cond1"] is True, "E-sigma-labels"
    sl = (art.get("slices") or {}).get("17")
    assert isinstance(sl, dict), "E-slice17"
    assert sl.get("labels") == {"GRH": 1, "certifyResult": 0,
                                "isoUsed": 0,
                                "omittedModelBadPrimes": [],
                                "q_computed": 0,
                                "tag": "im_eq_pi2Gamma_enlarged"}, \
        "E-labels"
    assert sl.get("t") == T and sl.get("branch") == "A" and \
        sl.get("kerDim") == 5 and sl.get("local_dim") == LOCAL_DIM and \
        sl.get("export_sha256") == export_sha and \
        sl.get("d0_coords") == export["d0Coords"] and \
        sl.get("sigmaD0") == sigma["sigmaD0"], "E-slice-binding"
    assert sl.get("basis") == BASIS, "E-basis-names-order"
    cols = [[row[j] for row in sigma["sigmaMatrix"]] for j in range(5)]
    for name in BASIS:
        assert (sl.get("basis_coords") or {}).get(name) == \
            recomputed[name] == PINNED_COORDS[name], f"E-basis-coords {name}"
        assert (sl.get("coords") or {}).get(name) == recomputed[name], \
            f"E-coords {name}"
    for name in NONBASIS:
        assert (sl.get("coords") or {}).get(name) == \
            recomputed[name] == PINNED_COORDS[name], \
            f"E-nonbasis-coords {name}"
    orbit = sl.get("orbit") or {}
    assert set(orbit) == set(ORBIT_META), "E-orbit-set"
    for dstr, (fams, phi) in ORBIT_META.items():
        entry, cname = orbit[dstr], "D" + dstr
        assert entry.get("d") == int(dstr) and \
            entry.get("families") == fams and entry.get("phi") == phi \
            and entry.get("coords") == recomputed[cname] and \
            entry.get("pairing") == combo_cols(cols, recomputed[cname]), \
            f"E-orbit {cname}"
    mum = sl.get("mumford") or {}
    assert set(mum) == set(MUMFORD), "E-mumford-set"
    for name, meta in MUMFORD.items():
        entry = mum[name]
        q = entry.get("q")
        exact = (isinstance(q, list) and
                 all(type(c) is int for c in q) and
                 [int(c) for c in pmul(meta["u"], q)] ==
                 [int(a - b) for a, b in zip(
                     pmul(meta["v"], meta["v"]) +
                     [Fraction(0)] * (2 * T - len(pmul(meta["v"],
                                                        meta["v"]))),
                     f_poly())])
        assert entry.get("u") == meta["u"] and \
            entry.get("v") == meta["v"] and \
            entry.get("coords") == recomputed[name] and \
            entry.get("pairing") == combo_cols(cols, recomputed[name]) \
            and exact, f"E-mumford {name}"
    for fam in ("A", "B"):
        acc = [0] * 5
        for dstr, (fams, _phi) in ORBIT_META.items():
            if fam in fams:
                acc = [a ^ b for a, b in
                       zip(acc, sl["coords"]["D" + dstr])]
        assert acc == export["d0Coords"], f"E-relation-{fam}"
    assert combo_cols(cols, export["d0Coords"]) == sigma["sigmaD0"], \
        "E-d0-calibration"
    gamma = [recomputed[b] for b in BASIS]
    assert f2_rank(gamma) == 5, "E-span"
    coeffs = [[(c >> j) & 1 for j in range(5)] for c in range(32)]
    pi2 = sorted({tuple(combo_cols(
        cols, [sum(gamma[i][j] * c[i] for i in range(5)) % 2
               for j in range(5)])) for c in coeffs})
    im = sorted({tuple(combo_cols(cols, c)) for c in coeffs})
    assert pi2 == im and len(pi2) == 32, "E-pi2-eq-im"
    for field, mine in (("pi2_enlarged", pi2), ("im_sigma", im)):
        theirs = sl.get(field)
        assert isinstance(theirs, list) and len(theirs) == len(mine) \
            and sorted(tuple(v) for v in theirs) == mine, \
            f"E-enumeration {field}"
    assert sl.get("span_enlarged") == 5 and \
        sl.get("pi2_eq_im_sigma") == 1 and \
        sl.get("cond1_enlarged") == 1 and \
        sl.get("cond2_vacuous_enlarged") == 1, "E-verdict-fields"
    return True


def main():
    # --- inputs, pins, preservation v3 -> v4 ---
    raw4 = open(V4_PATH, "rb").read()
    sha4 = hashlib.sha256(raw4).hexdigest()
    assert sha4 == V4_SHA, sha4
    export = json.loads(raw4)
    raw3 = open(V3_PATH, "rb").read()
    assert hashlib.sha256(raw3).hexdigest() == V3_SHA
    export3 = json.loads(raw3)
    preserved = {k: export[k] == export3[k] for k in
                 ("kernelBasis", "d0Coords", "stollSigma", "branch",
                  "kerDim", "ambientGeneratorCoeffs", "omittedModelBadPrimes",
                  "depUsed")}
    assert all(preserved.values()), preserved
    assert export3["isoUsed"] == 2 and export3["kerDimUpper"] == 7
    assert export["isoUsed"] == 0 and export["kerDimUpper"] == 5
    assert export["kerDim"] == 5 and export["branch"] == "A"
    assert export["provenance"]["certifyMode"] == 0
    assert export["provenance"]["certifyResult"] == 0
    sigma = export["stollSigma"]
    assert sigma["localDim"] == LOCAL_DIM and sigma["kerSigmaDim"] == 0
    assert sigma["cond1"] is True
    labels = sigma["testLabels"]
    assert len(labels) == LOCAL_DIM and len(set(labels)) == LOCAL_DIM
    print(f"export v4 sha256={sha4} isoUsed=0 kerDim=kerDimUpper=5 "
          f"preserved_vs_v3={sorted(preserved)} GRH=1 certify=0/0")

    # --- local log self-calibration ---
    for idx, i in enumerate(range(1, 2 * N, 2)):
        uc = local_coords_unit(a_add(A_ONE, a_pi_pow(i)))
        assert uc[idx] == 1 and sum(uc) == 1, (i, uc)
    uc5 = local_coords_unit([5] + [0] * (N - 1))
    assert uc5[-1] == 1 and sum(uc5) == 1
    # squares vanish: (1+z)^2 globally, and a unit square in A
    assert local_coords([1, 2, 1]) == [0] * LOCAL_DIM
    seed = 12345 + T
    checked_sq = 0
    for _ in range(20):
        vec = []
        for _ in range(N):
            seed = (1103515245 * seed + 12345) % (2 ** 31)
            vec.append(seed % 8)
        if a_valuation(vec) != 0:
            continue
        assert local_coords_unit(a_mul(vec, vec)) == [0] * (N + 1)
        checked_sq += 1
    assert checked_sq >= 1
    # A-ring sanity: pi^2 = 1 + 3*sum_{j<N} z^j in R2 basis
    zvec = [0] * N
    zvec[1] = 1
    assert a_pow(zvec, T) == [2 * x % 8 for x in A_PI]
    print(f"local log calibrated: basis reps {N} + five, squares vanish "
          f"(global + {checked_sq} in A)")

    # --- ambient / pairing / sigma binding from the v4 export ---
    ambient = [[Fraction(int(a), int(b)) for a, b in row]
               for row in export["ambientGeneratorCoeffs"]]
    amb_dim = len(ambient)
    pair_mat = sigma["sigmaPairingMatrix"]
    sigma_mat = sigma["sigmaMatrix"]
    kernel_basis = export["kernelBasis"]
    assert mat_mul(pair_mat, kernel_basis) == sigma_mat
    amb_local = [local_coords(g) for g in ambient]
    aamb = [[amb_local[j][i] for j in range(amb_dim)]
            for i in range(LOCAL_DIM)]
    sol0 = f2_solve(aamb, [0] * LOCAL_DIM)
    assert sol0 is not None
    for null_vec in sol0[1]:
        assert mat_vec(pair_mat, null_vec) == [0] * LOCAL_DIM, \
            "ker(Aamb) not in ker(P): pairing ill-defined"
    cols = [[row[j] for row in sigma_mat] for j in range(5)]
    assert f2_rank(cols) == 5, "sigma not injective"
    assert combo_cols(cols, export["d0Coords"]) == sigma["sigmaD0"]
    print(f"ambient_dim={amb_dim} ker(Aamb) subset ker(P) ok, "
          f"P*kernelBasis=sigma, rank(sigma)=5, D0 calibration ok")

    def coords_of_beta(beta):
        local = local_coords(beta)
        sol = f2_solve(aamb, local)
        assert sol is not None, "delta outside ambient local span"
        pairing = mat_vec(pair_mat, sol[0])
        sol_c = f2_solve(sigma_mat, pairing)
        assert sol_c is not None and sol_c[1] == [], \
            "kernel coords missing/non-unique"
        assert combo_cols(cols, sol_c[0]) == pairing
        return local, sol_c[0], pairing

    # --- generators: exact division + recomputed coords ---
    recomputed, pairings, locals_, quotients = {}, {}, {}, {}
    local, coords, pairing = coords_of_beta([0, -1])   # D0: delta=-z
    recomputed["D0"], pairings["D0"], locals_["D0"] = coords, pairing, local
    assert coords == export["d0Coords"] and pairing == sigma["sigmaD0"]

    orbit_entries = {}
    for dstr, (fams, phi) in sorted(ORBIT_META.items(),
                                    key=lambda kv: int(kv[0])):
        d = int(dstr)
        # families re-derived, not trusted
        want_fams = (["A"] if (2 * T - 1) % d == 0 else []) + \
                    (["B"] if (2 * T - 3) % d == 0 else [])
        assert fams == want_fams and d > 1, (d, fams, want_fams)
        u = cyclo(d)
        assert len(u) - 1 == phi and phi % 2 == 0
        v = [1] if "A" in fams else [1, 2]
        q = exact_quotient(u, v)
        assert q is not None, (d, "orbit exact division")
        local, coords, pairing = coords_of_beta(beta_of_u(u))
        name = "D" + dstr
        recomputed[name], pairings[name], locals_[name] = \
            coords, pairing, local
        orbit_entries[dstr] = dict(d=d, families=fams, phi=phi,
                                   coords=coords, pairing=pairing)
        print(f"  orbit {name} fams={fams} phi={phi} coords={coords}")

    mumford_entries = {}
    for name, meta in MUMFORD.items():
        u, v = meta["u"], meta["v"]
        assert len(u) == meta["degree"] + 1 and u[-1] == 1 and u[0] != 0
        assert len(v) == meta["degree"] and v[-1] != 0
        assert meta["degree"] <= T - 1
        q = exact_quotient(u, v)
        assert q is not None, (name, "exact division")
        quotients[name] = q
        # separability + coprime to f + norm a square
        uprime = [i * u[i] for i in range(1, len(u))]
        assert pgcd_deg(u, uprime) == 0, (name, "not separable")
        _, frem = pdivmod(f_poly(), u)
        assert pgcd_deg(u, frem) == 0, (name, "gcd(u,f) != 1")
        norm = resultant(u, frem)
        r = isqrt(abs(norm))
        assert r * r == abs(norm), (name, "Norm(f mod u) not square")
        local, coords, pairing = coords_of_beta(beta_of_u(u))
        recomputed[name], pairings[name], locals_[name] = \
            coords, pairing, local
        mumford_entries[name] = dict(u=u, v=v, q=q, coords=coords,
                                     pairing=pairing)
        print(f"  mumford {name} deg={meta['degree']} coords={coords} "
              f"x4={coords[3]} norm_square=1 q_len={len(q)}")

    assert recomputed == PINNED_COORDS, recomputed
    # relations A/B in coords, pairing and local space
    for fam in ("A", "B"):
        ds = ["D" + d for d, (fams, _p) in ORBIT_META.items()
              if fam in fams]
        for space, target in ((recomputed, export["d0Coords"]),
                              (pairings, sigma["sigmaD0"]),
                              (locals_, locals_["D0"])):
            acc = [0] * len(target)
            for nm in ds:
                acc = [a ^ b for a, b in zip(acc, space[nm])]
            assert acc == target, (fam, ds)
    print("coords recomputed == pins for all 9 generators; "
          "relations A/B hold in coords/pairing/local")

    # --- span / pi2 / im sigma / vacuity ---
    gamma = [recomputed[b] for b in BASIS]
    assert f2_rank(gamma) == 5
    old_gamma = [recomputed[b] for b in BASIS[:4]]
    assert f2_rank(old_gamma) == 4
    assert all(c[3] == 0 for c in old_gamma) and \
        recomputed["crack30_deg8"][3] == 1
    coeffs = [[(c >> j) & 1 for j in range(5)] for c in range(32)]

    def pi2_of(gens):
        out = set()
        for mask in range(1 << len(gens)):
            x = [0] * 5
            for i, g in enumerate(gens):
                if mask >> i & 1:
                    x = [a ^ b for a, b in zip(x, g)]
            out.add(tuple(combo_cols(cols, x)))
        return sorted(out)

    pi2 = pi2_of(gamma)
    pi2_all = pi2_of([recomputed[n] for n in BASIS + NONBASIS])
    pi2_old = pi2_of(old_gamma)
    pi2_d0 = pi2_of([recomputed["D0"]])
    im = sorted({tuple(combo_cols(cols, c)) for c in coeffs})
    assert len(pi2) == 32 and pi2 == im and pi2_all == pi2
    assert len(pi2_old) == 16 and len(pi2_d0) == 2
    exclusions = [v for v in im if v not in set(pi2)]
    assert exclusions == []
    # cond1 finite part: ker sigma trivial (rank 5) already asserted;
    # cond2: q(i(X)+Gamma) cap im(sigma) subset pi2(Gamma) = im(sigma)
    # for EVERY q-set, so halving has an empty exclusion set.
    print(f"span 5/5 (old 4/5, x4=0 hyperplane; crack30_deg8 x4=1) "
          f"|pi2_enlarged|=32 |im_sigma|=32 pi2_eq_im=1 index=1 "
          f"exclusions=0 halving_applicable=0 q_computed=0")

    artefact = {
        "schema": SCHEMA,
        "imports_orbit_coords_or_cond2": 0,
        "mutations_rejected": 0,     # filled after the mutation gate
        "verifier": "drafts/lane115_t17_verify.py",
        "slices": {"17": {
            "labels": {"GRH": 1, "certifyResult": 0, "isoUsed": 0,
                       "omittedModelBadPrimes": [], "q_computed": 0,
                       "tag": "im_eq_pi2Gamma_enlarged"},
            "t": T, "branch": "A", "kerDim": 5,
            "local_dim": LOCAL_DIM, "export_sha256": sha4,
            "d0_coords": export["d0Coords"], "sigmaD0": sigma["sigmaD0"],
            "basis": BASIS,
            "basis_coords": {b: list(recomputed[b]) for b in BASIS},
            "coords": {n: list(recomputed[n]) for n in BASIS + NONBASIS},
            "orbit": orbit_entries,
            "mumford": mumford_entries,
            "pi2_enlarged": [list(v) for v in pi2],
            "im_sigma": [list(v) for v in im],
            "span_enlarged": 5, "pi2_eq_im_sigma": 1,
            "cond1_enlarged": 1, "cond2_vacuous_enlarged": 1,
        }},
    }
    artefact["mutations_rejected"] = 1  # placeholder for validate()
    assert validate(artefact, export, sha4, recomputed)

    # --- mutations: every one must be rejected by validate() ---
    mutations = []

    def mut(label, fn, exp=None, sha=None):
        art = copy.deepcopy(artefact)
        fn(art)
        mutations.append((label, art,
                          export if exp is None else exp,
                          sha4 if sha is None else sha))

    def sl(art):
        return art["slices"]["17"]

    # pre-discharge v3 export as input (the iso gate)
    mut("v3-export-iso-gate", lambda a: None, exp=export3, sha=V3_SHA)
    mut("export-sha-flip", lambda a: None, sha="0" * 64)
    mut("schema-flip", lambda a: a.update(schema="other/v1"))
    mut("imports-flip", lambda a: a.update(
        imports_orbit_coords_or_cond2=1))
    mut("mutations-header-zero", lambda a: a.update(mutations_rejected=0))
    for key, bad in (("GRH", 0), ("certifyResult", 1), ("isoUsed", 2),
                     ("omittedModelBadPrimes", [2]), ("q_computed", 1),
                     ("tag", "q_computed")):
        mut(f"label-{key}", lambda a, k=key, b=bad:
            sl(a)["labels"].update({k: b}))
    mut("qSet-field", lambda a: sl(a).update(qSet=[]))
    mut("Y-field", lambda a: sl(a).update(Y=[]))
    mut("kerDim-flip", lambda a: sl(a).update(kerDim=6))
    mut("local-dim-flip", lambda a: sl(a).update(local_dim=34))
    mut("branch-flip", lambda a: sl(a).update(branch="B"))
    mut("export-sha-in-artefact-flip",
        lambda a: sl(a).update(export_sha256=V3_SHA))
    mut("d0-coords-flip", lambda a: sl(a).update(d0_coords=[0, 0, 1, 0, 0]))
    mut("sigmaD0-bit-flip",
        lambda a: sl(a)["sigmaD0"].__setitem__(22, 0))
    mut("basis-order-swap",
        lambda a: sl(a).update(basis=["D3", "D0"] + BASIS[2:]))
    for nb in NONBASIS:
        mut(f"nonbasis-promotion-{nb}",
            lambda a, n=nb: sl(a).update(basis=BASIS[:4] + [n]))
    mut("basis-drop-crack30",
        lambda a: sl(a).update(basis=BASIS[:4]))
    for name in BASIS + NONBASIS:
        for j in range(5):
            def flip(a, n=name, j=j):
                sl(a)["coords"][n][j] ^= 1
                if n in sl(a)["basis_coords"]:
                    sl(a)["basis_coords"][n][j] ^= 1
            mut(f"coord-bit-{name}-{j}", flip)
    mut("crack30-x4-flip",
        lambda a: (sl(a)["coords"]["crack30_deg8"].__setitem__(3, 0),
                   sl(a)["basis_coords"]["crack30_deg8"].__setitem__(3, 0)))
    for name in MUMFORD:
        mut(f"mumford-u-coeff-{name}",
            lambda a, n=name: sl(a)["mumford"][n]["u"].__setitem__(
                0, sl(a)["mumford"][n]["u"][0] + 1))
        mut(f"mumford-v-coeff-{name}",
            lambda a, n=name: sl(a)["mumford"][n]["v"].__setitem__(
                0, sl(a)["mumford"][n]["v"][0] + 1))
        mut(f"mumford-v-sign-{name}",
            lambda a, n=name: sl(a)["mumford"][n].update(
                v=[-c for c in sl(a)["mumford"][n]["v"]]))
        mut(f"mumford-q-coeff-{name}",
            lambda a, n=name: sl(a)["mumford"][n]["q"].__setitem__(
                0, sl(a)["mumford"][n]["q"][0] + 1))
        mut(f"mumford-pairing-bit-{name}",
            lambda a, n=name: sl(a)["mumford"][n]["pairing"].__setitem__(
                0, sl(a)["mumford"][n]["pairing"][0] ^ 1))
    for dstr in ORBIT_META:
        mut(f"orbit-pairing-bit-D{dstr}",
            lambda a, d=dstr: sl(a)["orbit"][d]["pairing"].__setitem__(
                0, sl(a)["orbit"][d]["pairing"][0] ^ 1))
        mut(f"orbit-family-flip-D{dstr}",
            lambda a, d=dstr: sl(a)["orbit"][d].update(families=["C"]))
    mut("invented-C-divisor",
        lambda a: sl(a)["orbit"].update(
            {"34": dict(d=34, families=["C"], phi=16,
                        coords=[0] * 5, pairing=[0] * LOCAL_DIM)}))
    mut("mumford-in-orbit-block",
        lambda a: sl(a)["orbit"].update(
            {"crack30_deg8": dict(d=8, families=["A"], phi=8,
                                  coords=recomputed["crack30_deg8"],
                                  pairing=pairings["crack30_deg8"])}))
    mut("orbit-in-mumford-block",
        lambda a: sl(a)["mumford"].update(
            {"D3": dict(u=[1, 1, 1], v=[1], q=[0],
                        coords=recomputed["D3"],
                        pairing=pairings["D3"])}))
    mut("pi2-drop", lambda a: sl(a).update(
        pi2_enlarged=sl(a)["pi2_enlarged"][:-1]))
    mut("pi2-duplicate", lambda a: sl(a)["pi2_enlarged"].append(
        sl(a)["pi2_enlarged"][0]))
    mut("pi2-old-D0-substitution", lambda a: sl(a).update(
        pi2_enlarged=[list(v) for v in pi2_d0]))
    mut("pi2-span4-substitution", lambda a: sl(a).update(
        pi2_enlarged=[list(v) for v in pi2_old]))
    mut("im-sigma-bit-flip",
        lambda a: sl(a)["im_sigma"][1].__setitem__(
            0, sl(a)["im_sigma"][1][0] ^ 1))
    for field in ("span_enlarged", "pi2_eq_im_sigma",
                  "cond1_enlarged", "cond2_vacuous_enlarged"):
        mut(f"verdict-{field}",
            lambda a, f=field: sl(a).update({f: 0}))

    rejected = 0
    for label, art, exp, sha in mutations:
        try:
            validate(art, exp, sha, recomputed)
        except AssertionError:
            rejected += 1
        else:
            raise AssertionError(f"mutation NOT rejected: {label}")
    assert rejected == len(mutations)
    artefact["mutations_rejected"] = rejected
    assert validate(artefact, export, sha4, recomputed)
    print(f"mutations {rejected}/{len(mutations)} rejected "
          f"(incl. v3 iso gate, label flips, coord bits, u/v/q drift, "
          f"promotions, pi2 substitutions, qSet fields)")

    with open(OUT_PATH, "w") as fh:
        json.dump(artefact, fh, indent=1, sort_keys=True)
        fh.write("\n")
    art_sha = hashlib.sha256(open(OUT_PATH, "rb").read()).hexdigest()
    print(f"artefact {OUT_PATH} sha256={art_sha}")
    print("RESULT lane115_t17_verify cond2_enlarged_vacuous=1 "
          "tag=im_eq_pi2Gamma_enlarged q_computed=0 halving_run=0 "
          "exclusions=0 span=5/5 pi2=32 im_sigma=32 index=1 "
          "isoUsed=0 kerDim=5 kerDimUpper=5 cond1=1 kerSigmaDim=0 "
          f"selmer_v4_sha256={sha4} artefact_sha256={art_sha} "
          f"mutations={rejected}/{len(mutations)} "
          "preserved_vs_v3=kernelBasis+d0Coords+stollSigma "
          "GRH=1 certify=0/0 stage1=1 delta_paid=0 closes=0 EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
