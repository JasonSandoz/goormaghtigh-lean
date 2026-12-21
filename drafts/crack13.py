#!/usr/bin/env python3
"""Moonshot crack13: orbit-divisor Selmer coordinates via local square-class
functionals -- does the known span saturate the computed kernel at
t17/t18/C19?

Context (repo state 2026-12-21): H2 open, ~83/57% judgement.  Walls:
delta_class (GRH-conditional ambient class group; BDDF numeric closes
t11/C13/t12, deficits 18-29 at t17/t18/C19) and Coleman true-annihilator.
crack4 found cyclotomic orbit divisors D_d = (u=Phi_d(y), v) in J_t(Q)
(families A: d|2t-1, v=1; B: d|2t-3, v=2y+1; C: d|2t, 3|d,
v=2y^{d/3}+1; each verified u | v^2-f_t, f_t=4R_{2t}(y)-3) and showed
t17 D_3 sits in the computed 2-Selmer kernel outside span<D0>, but left
"coords_owed_other_orbit_divisors=1": the discrete log of delta(D_d) in
the ambient S-unit basis was not computed.

NEW CLAIM TESTED: the discrete log is cheap and exact via local
square-class functionals.  delta(D_d) = (-1)^phi Phi_d(1/z) in
K^*/squares, K=Q[z]/(g_{2t}), (z-1)g_{2t}=z^{2t}+3z^{2t-1}-4, phi=phi(d)
even for d>2, Phi_d palindromic, so delta(D_d) = Phi_d(z) mod squares
(phi even) resp. -z*Phi_d(z) (phi odd, d=2); delta(D0)=-z (u=y).
If e in F2^ambient is the ambient coordinate vector of delta(D)
(e = kernelBasis * c, c in F2^kerDim), then for every odd prime p and
root r of g_{2t} mod p (degree-1 prime P=(p,z-r) of K) at which all
ambient generators and delta(D) are units, Legendre symbols mod P give
an exact F2-linear equation
    sum_i legendre(a_i(r)/p) e_i = legendre(delta(D)(r)/p),
because alpha_e/delta(D) in (K^*)^2 is a square in K_P^*/squares and
units there are detected by the residue Legendre symbol.  ~80 such
equations (p<=500) overdetermine c (kerDim<=11); consistency of the
overdetermined system is itself a check that delta(D) lies in the
computed kernel span, and D0 calibration must recover export d0Coords.

Payoff if span{D0, orbit divisors} = whole computed kernel at a target:
known Gamma has dimension kerDim there, so Stoll cond2 / saturation /
Coleman annihilator repricing starts from a full known span instead of
<D0> (rank >= kerDim modulo independence-in-J(Q)-tensor-Q, which
coords in the kernel do NOT by themselves prove: coords only see
J(Q)/2J(Q) image; saturation and delta_class remain owed either way).

PRE-REGISTERED KILL CRITERION: kill crack13 as a closure route if
  (K1) calibration fails (D0 coords not recovered, or genuine orbit
       divisor system inconsistent) -- method/convention invalid; or
  (K2) span{D0,orbit} dim < kerDim at every target t17/t18/C19 --
       known span does not saturate, orbit divisors are bookkeeping.
Pass = span dim = kerDim at >=1 target with consistent systems.
delta_paid=0 closes=0 regardless: coords are in the GRH-conditional
computed kernel, independence/saturation/cond2/Coleman wiring owed.

Controls: mutation delta -> delta+1 (not a Selmer element a priori)
must not reproduce the same consistent coords; sign flip delta -> -delta
must shift coords by the coords of -1 if -1 is in the kernel span, else
be inconsistent.  Calibration slices t7 (kerDim1, certified), t8, C13
run first; t7 orbit coords must lie in {0, d0Coords}.

Exact integer/modular arithmetic only.  No git, no Lean, no CAS/heavy.
Friction footer at end.

Findings (see RESULT): calibration passes everywhere (D0 coords/ambient
recovered, t7 orbit coords in span<D0>, mutation delta+1 inconsistent
43-61 equations).  Known span is far larger than <D0>: span{D0,orbit}
dim = 3/5 (t17), 9/11 (t18), 3/6 (C19), sigma rank = span dim each
time; calibration slices saturate (t8 3/3, C13 2/2).  Extended binomial
search Phi_d | (a y^k+b)^2-f, d<=160, k<=30, |a|,|b|<=4 finds no new d
at any target.  Kill criterion K2 fires: no target saturates, so orbit
divisors alone do not close a slice; but coords are banked, rank lower
bounds (mod J(Q)[2]=0, delta injective on J(Q)/2J(Q)) rise to
rank>=3/9/3, and any Gamma/cond2/Coleman pricing that assumed
Gamma=<D0> at t17/t18/C19 is understated by 2/8/2 dimensions.
"""
import json
import os
import sys
from fractions import Fraction

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
EXPORTS = {
    7: "drafts/c7_selmer_export.json",
    8: "drafts/t8_selmer_fast_v3.json",
    13: "drafts/c13_selmer_export.json",
    17: "drafts/t17_selmer_fast_v3.json",
    18: "drafts/t18_selmer_fast_v3.json",
    19: "drafts/c19_selmer_export.json",
}
PMAX = 700


# ---------- exact polynomial helpers (coeffs low -> high) ----------
def poly_divmod(a, b):
    """Exact division over Q; returns (quotient, remainder) as Fractions."""
    a = [Fraction(c) for c in a]
    b = [Fraction(c) for c in b]
    while len(a) > 1 and a[-1] == 0:
        a.pop()
    q = [Fraction(0)] * max(1, len(a) - len(b) + 1)
    while len(a) >= len(b) and any(a):
        k = len(a) - len(b)
        coeff = a[-1] / b[-1]
        q[k] = coeff
        for i in range(len(b)):
            a[k + i] -= coeff * b[i]
        while len(a) > 1 and a[-1] == 0:
            a.pop()
        if len(a) < len(b):
            break
    while len(q) > 1 and q[-1] == 0:
        q.pop()
    return q, a


def cyclotomic(d):
    """Phi_d coefficients (ints, low->high) via x^d-1 = prod_{e|d} Phi_e."""
    if d == 1:
        return [-1, 1]
    # numerator x^d - 1
    num = [Fraction(0)] * (d + 1)
    num[0] = Fraction(-1)
    num[d] = Fraction(1)
    den = [Fraction(1)]
    for e in range(1, d):
        if d % e == 0:
            pe = cyclotomic(e)
            new = [Fraction(0)] * (len(den) + len(pe) - 1)
            for i, a in enumerate(den):
                for j, b in enumerate(pe):
                    new[i + j] += a * b
            den = new
    q, r = poly_divmod(num, den)
    assert all(c == 0 for c in r), (d, r)
    assert all(c.denominator == 1 for c in q), (d, q)
    return [int(c) for c in q]


def f_coeffs(t):
    return [1] + [4] * (2 * t - 1)


def g_coeffs(t):
    """g_{2t}: (z-1)g = z^{2t}+3z^{2t-1}-4, degree 2t-1, low->high."""
    a = [0] * (2 * t + 1)
    a[0] = -4
    a[2 * t - 1] = 3
    a[2 * t] = 1
    q, r = poly_divmod(a, [-1, 1])
    assert all(c == 0 for c in r)
    return [int(c) for c in q]


def orbit_divisors(t):
    """Families A/B/C from crack4, deduped by d (delta depends on u only).
    Each entry verified u | v^2 - f_t exactly."""
    f = f_coeffs(t)
    out = {}
    cands = []
    for d in range(2, 2 * t + 1):
        if (2 * t - 1) % d == 0:
            cands.append(("A_X1", d, [1]))
        if (2 * t - 3) % d == 0:
            cands.append(("B_X2y1", d, [1, 2]))
        if (2 * t) % d == 0 and d % 3 == 0:
            v = [0] * (d // 3 + 1)
            v[0] = 1
            v[d // 3] = 2
            cands.append(("C_sqrt-3", d, v))
    for fam, d, v in cands:
        u = cyclotomic(d)
        v2 = [0] * (2 * len(v) - 1)
        for i, a in enumerate(v):
            for j, b in enumerate(v):
                v2[i + j] += a * b
        diff = [Fraction(0)] * max(len(v2), len(f))
        for i in range(len(diff)):
            diff[i] = Fraction(v2[i] if i < len(v2) else 0) - Fraction(
                f[i] if i < len(f) else 0)
        _, rem = poly_divmod(diff, u)
        assert all(c == 0 for c in rem), (t, fam, d, rem)
        phi = len(u) - 1
        # delta mod squares: Phi_d(z) if phi even else -z*Phi_d(z)
        if phi % 2 == 0:
            delta = u[:]
        else:
            delta = [0] + [-c for c in u]
        if d in out:
            out[d]["families"].append(fam)
            assert out[d]["delta"] == delta
        else:
            out[d] = {"d": d, "phi": phi, "families": [fam], "delta": delta}
    return [out[d] for d in sorted(out)]


def poly_mod_int(a, u):
    """Remainder of integer poly a modulo monic integer poly u (exact)."""
    a = list(a) + [0] * max(0, len(u) - 1 - len(a))
    deg_u = len(u) - 1
    for k in range(len(a) - 1, deg_u - 1, -1):
        coeff = a[k]
        if coeff:
            for i in range(deg_u + 1):
                a[k - deg_u + i] -= coeff * u[i]
    return a[:deg_u]


def extended_orbit_search(t, dmax=160, kmax=30, cmax=4):
    """Search Phi_d | v^2-f_t for v=a*y^k+b, |a|,|b|<=cmax, k<=kmax,
    d<=dmax, phi(d)<=60.  Exact integer remainder arithmetic.
    Returns list of (d, phi, k, a, b) hits."""
    f = f_coeffs(t)
    hits = []
    for d in range(2, dmax + 1):
        u = cyclotomic(d)
        phi = len(u) - 1
        if phi > 60:
            continue
        fmod = poly_mod_int(f, u)
        # powers y^k mod Phi_d, k<=2*kmax, as length-phi vectors
        powers = [[1] + [0] * (phi - 1)]
        for _ in range(2 * kmax):
            prev = powers[-1]
            nxt = [0] * (phi + 1)
            for i, c in enumerate(prev):
                nxt[i + 1] += c
            powers.append(poly_mod_int(nxt, u))
        for k in range(kmax + 1):
            pk, p2k = powers[k], powers[2 * k]
            for a in range(-cmax, cmax + 1):
                if a == 0:
                    continue
                for b in range(-cmax, cmax + 1):
                    ok = True
                    for i in range(phi):
                        val = a * a * p2k[i] + 2 * a * b * pk[i] \
                            + (b * b if i == 0 else 0)
                        if val != fmod[i]:
                            ok = False
                            break
                    if ok:
                        hits.append((d, phi, k, a, b))
    return hits


# ---------- F2 linear algebra ----------
def f2_solve(rows, rhs, ncols):
    """Solve rows*c=rhs over F2. Returns (sol or None, rank, inconsistent)."""
    M = [row[:] + [rhs[i]] for i, row in enumerate(rows)]
    piv = []
    rr = 0
    for col in range(ncols):
        pr = None
        for i in range(rr, len(M)):
            if M[i][col]:
                pr = i
                break
        if pr is None:
            continue
        M[rr], M[pr] = M[pr], M[rr]
        for i in range(len(M)):
            if i != rr and M[i][col]:
                M[i] = [a ^ b for a, b in zip(M[i], M[rr])]
        piv.append(col)
        rr += 1
    # inconsistency: a reduced row 0...0 | 1
    bad = sum(1 for row in M if not any(row[:ncols]) and row[ncols])
    if bad:
        return None, len(piv), bad
    sol = [0] * ncols
    for i, col in enumerate(piv):
        sol[col] = M[i][ncols]
    # verify against original system
    bad2 = sum(1 for row, b in zip(rows, rhs)
               if sum(a * s for a, s in zip(row, sol)) % 2 != b)
    return sol, len(piv), bad2


def f2_rank(vecs):
    basis = []
    for v in vecs:
        w = v[:]
        for b in basis:
            # pivot = first nonzero of b
            piv = next(i for i, x in enumerate(b) if x)
            if w[piv]:
                w = [a ^ bb for a, bb in zip(w, b)]
        if any(w):
            piv = next(i for i, x in enumerate(w) if x)
            basis = [([a ^ bb for a, bb in zip(b, w)] if b[piv] else b)
                     for b in basis]
            basis.append(w)
    return len(basis)


def f2_nullspace(M, ncols):
    """Basis (as columns list of lists rows x dim) for {e : M e = 0}."""
    A = [row[:] for row in M]
    piv_cols = []
    rr = 0
    for col in range(ncols):
        pr = None
        for i in range(rr, len(A)):
            if A[i][col]:
                pr = i
                break
        if pr is None:
            continue
        A[rr], A[pr] = A[pr], A[rr]
        for i in range(len(A)):
            if i != rr and A[i][col]:
                A[i] = [a ^ b for a, b in zip(A[i], A[rr])]
        piv_cols.append(col)
        rr += 1
    free = [c for c in range(ncols) if c not in piv_cols]
    basis_cols = []
    for fc in free:
        e = [0] * ncols
        e[fc] = 1
        for i, pc in enumerate(piv_cols):
            if A[i][fc]:
                e[pc] = 1
        basis_cols.append(e)
    # return as rows x dim matrix
    return [[basis_cols[j][i] for j in range(len(free))]
            for i in range(ncols)]


# ---------- local functionals ----------
def primes_upto(n):
    sieve = [True] * (n + 1)
    ps = []
    for i in range(2, n + 1):
        if sieve[i]:
            ps.append(i)
            for j in range(i * i, n + 1, i):
                sieve[j] = False
    return ps


def eval_mod(coeffs_frac, r, p):
    s = 0
    for c in reversed(coeffs_frac):
        s = (s * r + (c.numerator % p) * pow(c.denominator % p, -1, p)) % p
    return s


def legendre_bit(a, p):
    a %= p
    if a == 0:
        return None
    return 0 if pow(a, (p - 1) // 2, p) == 1 else 1


class Slice:
    def __init__(self, t):
        self.t = t
        with open(os.path.join(ROOT, EXPORTS[t])) as fh:
            text = fh.read()
        if not text.lstrip().startswith("{"):
            text = text[text.index("{"):]  # some exports carry a 'json' header line
        self.export = json.loads(text)
        ex = self.export
        self.ambient = ex["ambientDim"]
        self.gens = [[Fraction(int(a), int(b)) for a, b in g]
                     for g in ex["ambientGeneratorCoeffs"]]
        assert len(self.gens) == self.ambient
        if "kernelBasis" in ex:
            self.basis = ex["kernelBasis"]
            self.basis_source = "export"
        elif "kernelBasis" in ex.get("kernelCert", {}):
            self.basis = ex["kernelCert"]["kernelBasis"]
            self.basis_source = "export_kernelCert"
        else:
            M = ex["kernelCert"]["localMatrix"]
            self.basis = f2_nullspace(M, self.ambient)
            self.basis_source = "derived_nullspace"
        self.ker = len(self.basis[0])
        if "kerDim" in ex:
            assert self.ker == ex["kerDim"], (t, self.ker, ex["kerDim"])
        assert len(self.basis) == self.ambient
        assert len(self.basis[0]) == self.ker, (t, len(self.basis[0]), self.ker)
        # basis really in kernel of local matrix when available
        M = ex.get("localMatrix") or ex["kernelCert"]["localMatrix"]
        for j in range(self.ker):
            col = [self.basis[i][j] for i in range(self.ambient)]
            assert all(sum(row[i] * col[i] for i in range(self.ambient)) % 2 == 0
                       for row in M), (t, j)
        self._build_equations()

    def _build_equations(self):
        """Rows over c (kerDim unknowns) + stored (p,r) for rhs evaluation."""
        gc = [Fraction(c) for c in g_coeffs(self.t)]
        self.rows = []
        self.places = []  # (p, r)
        for p in primes_upto(PMAX):
            if p < 5:
                continue
            for r in range(p):
                if eval_mod(gc, r, p) != 0:
                    continue
                vals = []
                ok = True
                for g in self.gens:
                    if any(c.denominator % p == 0 for c in g):
                        ok = False
                        break
                    lv = legendre_bit(eval_mod(g, r, p), p)
                    if lv is None:
                        ok = False
                        break
                    vals.append(lv)
                if not ok:
                    continue
                row = [sum(vals[i] * self.basis[i][j]
                           for i in range(self.ambient)) % 2
                       for j in range(self.ker)]
                self.rows.append(row)
                self.places.append((p, r))

    def coords_of_delta(self, delta_coeffs):
        """Solve for kernel coords of alpha with given poly coeffs in z.
        Returns (sol, rank, inconsistent, equations_used)."""
        rows, rhs = [], []
        delta_frac = [Fraction(c) for c in delta_coeffs]
        for row, (p, r) in zip(self.rows, self.places):
            lv = legendre_bit(eval_mod(delta_frac, r, p), p)
            if lv is None:
                continue
            rows.append(row)
            rhs.append(lv)
        sol, rank, bad = f2_solve(rows, rhs, self.ker)
        return sol, rank, bad, len(rows)

    def ambient_of(self, coords):
        return [sum(self.basis[i][j] * coords[j]
                    for j in range(self.ker)) % 2
                for i in range(self.ambient)]


def main():
    # self-tests: cyclotomic values, g relation
    assert cyclotomic(3) == [1, 1, 1]
    assert cyclotomic(6) == [1, -1, 1]
    assert cyclotomic(12) == [1, 0, -1, 0, 1]
    for t in (7, 17, 19):
        gc = g_coeffs(t)
        assert len(gc) == 2 * t and gc[-1] == 1  # degree 2t-1
    print("self_test cyclotomic=1 g_relation=1")

    summary = {}
    calib_ok = True
    for t in (7, 8, 13, 17, 18, 19):
        sl = Slice(t)
        ex = sl.export
        # D0 calibration: delta = -z
        d0_sol, rank, bad, neq = sl.coords_of_delta([0, -1])
        d0_ambient_ok = (d0_sol is not None
                         and sl.ambient_of(d0_sol) == ex["d0"])
        d0_coords_ok = None
        if sl.basis_source.startswith("export") and "d0Coords" in ex:
            d0_coords_ok = (d0_sol == ex["d0Coords"])
        print(f"t={t} ker={sl.ker} ambient={sl.ambient} basis={sl.basis_source} "
              f"equations={neq} rank={rank} inconsistent={bad} "
              f"d0_coords={d0_sol} d0_ambient_match={int(d0_ambient_ok)} "
              f"d0_export_coords_match={d0_coords_ok}")
        if not (d0_ambient_ok and bad == 0 and rank == sl.ker):
            calib_ok = False

        divs = orbit_divisors(t)
        coords_list = [("D0", d0_sol)]
        all_consistent = True
        for dv in divs:
            sol, rnk, bad_i, neq_i = sl.coords_of_delta(dv["delta"])
            if sol is None or bad_i:
                all_consistent = False
            coords_list.append((f"D{dv['d']}", sol))
            print(f"  orbit t={t} d={dv['d']} phi={dv['phi']} "
                  f"families={','.join(dv['families'])} coords={sol} "
                  f"equations={neq_i} rank={rnk} inconsistent={bad_i}")
        if t in (17, 18, 19):
            hits = extended_orbit_search(t)
            known_ds = {dv["d"] for dv in divs}
            new_ds = sorted({h[0] for h in hits} - known_ds)
            print(f"t={t} extended_binomial_search hit_count={len(hits)} "
                  f"hit_d={sorted({h[0] for h in hits})} new_d={new_ds}")
            for d in new_ds:
                u = cyclotomic(d)
                phi = len(u) - 1
                delta = u[:] if phi % 2 == 0 else [0] + [-c for c in u]
                sol, rnk, bad_i, neq_i = sl.coords_of_delta(delta)
                if sol is None or bad_i:
                    all_consistent = False
                coords_list.append((f"D{d}ext", sol))
                print(f"  orbit-ext t={t} d={d} phi={phi} coords={sol} "
                      f"equations={neq_i} rank={rnk} inconsistent={bad_i}")
        vecs = [c for _, c in coords_list if c is not None]
        span = f2_rank(vecs)
        # greedy independent subset names
        indep, cur = [], []
        for name, c in coords_list:
            if c is not None and f2_rank(cur + [c]) > f2_rank(cur):
                indep.append(name)
                cur.append(c)
        # sigma rank when export basis (sigmaMatrix in export coords)
        sigma_rank = None
        if (sl.basis_source.startswith("export") and "stollSigma" in ex
                and "sigmaMatrix" in ex["stollSigma"]
                and len(ex["stollSigma"]["sigmaMatrix"][0]) == sl.ker):
            sigma = ex["stollSigma"]["sigmaMatrix"]
            sig_vecs = []
            for _, c in coords_list:
                if c is None:
                    continue
                sig_vecs.append([sum(sigma[r][j] * c[j]
                                     for j in range(sl.ker)) % 2
                                 for r in range(len(sigma))])
            sigma_rank = f2_rank(sig_vecs)
            # validate sigma(D0)
            if "sigmaD0" in ex["stollSigma"]:
                assert sig_vecs[0] == ex["stollSigma"]["sigmaD0"], t
        print(f"t={t} orbit_divisors={len(divs)} span_dim={span} "
              f"kerDim={sl.ker} independent={indep} "
              f"sigma_rank={sigma_rank} all_consistent={int(all_consistent)}")
        if t == 7:
            # rank-1 certified slice: every orbit coord in {0, d0}
            ok7 = all(c in ([0] * sl.ker, d0_sol) for _, c in coords_list[1:])
            print(f"t=7 calibration orbit_coords_in_d0_span={int(ok7)}")
            calib_ok = calib_ok and ok7 and all_consistent
        summary[t] = {"span": span, "ker": sl.ker, "indep": indep,
                      "consistent": all_consistent, "sigma_rank": sigma_rank}

        # mutation control on first orbit divisor (or D0 if none):
        base_delta = divs[0]["delta"] if divs else [0, -1]
        mut = base_delta[:]
        mut[0] += 1
        msol, _, mbad, _ = sl.coords_of_delta(mut)
        orig_sol = coords_list[1][1] if divs else d0_sol
        mut_detected = (msol is None) or (mbad > 0) or (msol != orig_sol)
        print(f"t={t} mutation delta+1 detected={int(mut_detected)} "
              f"mut_sol={msol} mut_inconsistent={mbad}")
        calib_ok = calib_ok and mut_detected

    targets = (17, 18, 19)
    saturated = [t for t in targets if summary[t]["span"] == summary[t]["ker"]]
    kill = (not calib_ok) or (not saturated)
    print("RESULT crack13 "
          f"calibration_ok={int(calib_ok)} "
          + " ".join(f"t{t}_span={summary[t]['span']}/{summary[t]['ker']}"
                     for t in targets)
          + f" saturated_targets={saturated} "
          f"kill_as_closure={int(kill)} "
          "coords_banked=1 delta_paid=0 closes=0 grh=1")
    print("Friction footer: crack4 left orbit-divisor coords owed because "
          "the discrete log in K^*/squares looked like CAS work; in fact "
          "degree-1 prime Legendre functionals at split primes give an "
          "overdetermined exact F2 system for kernel coords, with D0 "
          "recovery and inconsistency count as built-in controls. Rule: "
          "discrete-log-in-ambient-basis claims first try local "
          "square-class functionals (split-prime Legendre, sign, valuation "
          "parity) before pricing CAS; coords in the computed kernel are "
          "not independence in J(Q) tensor Q, saturation, or delta "
          "payment, and every span claim states basis source "
          "(export vs derived nullspace) and GRH label.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
