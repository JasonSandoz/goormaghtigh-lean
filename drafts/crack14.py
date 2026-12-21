#!/usr/bin/env python3
"""Moonshot crack14: sparse-v cyclotomic divisors beyond crack4/crack13 families.

Context (repo state 2026-12-21): H2 open, ~83/57% judgement.  Walls:
delta_class (GRH-conditional ambient; BDDF deficits 18-29 at
t17/t18/C19) and Coleman true-annihilator.  crack4 found cyclotomic
orbit divisors D_d=(u=Phi_d(y),v) in J_t(Q), X^2=f_t(y)=4R_{2t}(y)-3,
from three families (A: d|2t-1, v=1; B: d|2t-3, v=2y+1;
C: d|2t, 3|d, v=2y^{d/3}+1).  crack13 computed their coordinates in
the computed 2-Selmer kernel exactly (local square-class functionals):
span{D0,orbit} = 3/5 (t17), 9/11 (t18), 3/6 (C19) -- not saturated.

NEW CLAIM TESTED: the three families are not exhaustive.  A rational
divisor (Phi_d, v) exists iff v^2 = f_t (mod Phi_d), i.e. f_t(zeta_d)
is a square in Q(zeta_d) with sparse sqrt v.  Search ALL d with
phi(d) <= 2t-2 (a nontrivial cyclotomic factor of v^2-f_t, deg v < t,
has degree <= 2t-2) against ALL sparse trinomials
    v = a y^k + b y^l + c,  t > k > l >= 1,
    a,b in {-2,-1,1,2}, c in {-2,-1,1,2},
plus binomials v = a y^k + c and v = 1, by exact residue arithmetic
mod Phi_d (numpy int64; coefficients are tiny, no overflow: residues
of y^e mod Phi_d for e <= 2t have coefficients bounded by small
integers, verified against exact division for every hit).
Every hit is re-verified by exact polynomial division Phi_d | v^2-f_t
over Q.  (Independent cross-check during development: Sage
CyclotomicField(d) is_square(f_t(zeta_d)) for all phi(d) <= 36 gave
exactly the same d sets at t=17,18,19, so no cyclotomic divisor with
a non-sparse sqrt was missed at those t; the script itself does not
depend on Sage.)  Coordinates in the computed kernel reuse crack13's Slice
machinery (split-prime Legendre functionals, D0 calibration, mutation
control); delta(D_d) = (-1)^phi z^phi Phi_d^rev(z) mod squares
(Phi_d palindromic for d >= 2, so = Phi_d(z) if phi even,
-z Phi_d(z) if phi odd), z = 1/y_root, K = Q[z]/(g_{2t}).

PRE-REGISTERED KILL CRITERION: kill crack14 as a closure route if
  (K1) calibration fails (t7 span != kerDim=1, or a found divisor's
       coordinate system is inconsistent, or mutation undetected); or
  (K2) span{D0, all sparse-v cyclotomic divisors} < kerDim at every
       target t17/t18/C19 -- known span still does not saturate.
Pass = span = kerDim at >= 1 target.  A span increase short of
saturation is banked as a new known generator but still kills the
closure claim.  delta_paid=0 closes=0 regardless: coordinates live in
the GRH-conditional computed kernel; independence in J(Q) tensor Q,
saturation of Gamma, cond1/cond2 and Coleman wiring are owed either
way, and delta_class is untouched by exhibiting known classes.

Exact integer arithmetic only.  No git, no Lean, no heavy CAS.
Friction footer at end.
"""
import importlib.util
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location(
    "crack13", os.path.join(HERE, "crack13.py"))
c13 = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(c13)

CALIB = (7, 8, 13)
TARGETS = (17, 18, 19)


def euler_phi(n):
    r, m, p = n, n, 2
    while p * p <= m:
        if m % p == 0:
            while m % p == 0:
                m //= p
            r -= r // p
        p += 1
    if m > 1:
        r -= r // m
    return r


def poly_mod(coeffs, mod):
    """coeffs mod monic mod, exact ints, low->high, len < len(mod)-1."""
    a = list(coeffs)
    dm = len(mod) - 1
    while len(a) > dm:
        c = a.pop()
        if c:
            for i in range(dm):
                a[len(a) - dm + i] -= c * mod[i]
    return a + [0] * (dm - len(a))


def sparse_forms(t):
    """Arrays (A,B,C,K,L) for v = A y^K + B y^L + C (B=0: binomial)."""
    forms = []
    for a in (-2, -1, 1, 2):
        for c in (-2, -1, 1, 2):
            for k in range(1, t):
                forms.append((a, 0, c, k, 0))
            for b in (-2, -1, 1, 2):
                for k in range(2, t):
                    for l in range(1, k):
                        forms.append((a, b, c, k, l))
    forms.append((0, 0, 1, 0, 0))  # v = 1, family A
    arr = np.array(forms, dtype=np.int64)
    return arr[:, 0], arr[:, 1], arr[:, 2], arr[:, 3], arr[:, 4]


def find_divisors(t):
    """All (d, v_coeffs) with Phi_d | v^2-f_t, phi(d) <= 2t-2, v sparse."""
    A, B, C, K, L = sparse_forms(t)
    f = c13.f_coeffs(t)
    hits = {}
    for d in range(2, 500):
        phi = euler_phi(d)
        if phi > 2 * t - 2:
            continue
        u = c13.cyclotomic(d)
        assert len(u) - 1 == phi
        # residues of y^e mod Phi_d, e = 0..2t
        pw = np.zeros((2 * t + 1, phi), dtype=np.int64)
        for e in range(2 * t + 1):
            pw[e] = poly_mod([0] * e + [1], u)
        target = np.zeros(phi, dtype=np.int64)
        for e, cf in enumerate(f):
            target += cf * pw[e]
        # v^2 = A^2 y^2K + B^2 y^2L + C^2 + 2AB y^(K+L) + 2AC y^K + 2BC y^L
        res = ((A * A)[:, None] * pw[2 * K] + (B * B)[:, None] * pw[2 * L]
               + (C * C)[:, None] * pw[0]
               + (2 * A * B)[:, None] * pw[K + L]
               + (2 * A * C)[:, None] * pw[K]
               + (2 * B * C)[:, None] * pw[L])
        idx = np.nonzero(np.all(res == target[None, :], axis=1))[0]
        if len(idx) == 0:
            continue
        a, b, c, k, l = (int(A[idx[0]]), int(B[idx[0]]), int(C[idx[0]]),
                         int(K[idx[0]]), int(L[idx[0]]))
        v = [0] * (k + 1)
        v[0] += c
        if b:
            v[l] += b
        if a:
            v[k] += a
        while len(v) > 1 and v[-1] == 0:
            v.pop()
        # exact re-verification: Phi_d | v^2 - f_t over Q
        v2 = [0] * (2 * len(v) - 1)
        for i, x in enumerate(v):
            for j, yv in enumerate(v):
                v2[i + j] += x * yv
        diff = [(v2[i] if i < len(v2) else 0) - (f[i] if i < len(f) else 0)
                for i in range(max(len(v2), len(f)))]
        _, rem = c13.poly_divmod(diff, u)
        assert all(r == 0 for r in rem), (t, d, v, rem)
        hits[d] = v
    return hits


def delta_of(d):
    u = c13.cyclotomic(d)
    phi = len(u) - 1
    assert u == u[::-1], (d, u)  # palindromic, d >= 2
    if phi % 2 == 0:
        return u[:]
    return [0] + [-c for c in u]


def main():
    summary = {}
    calib_ok = True
    for t in CALIB + TARGETS:
        sl = c13.Slice(t)
        hits = find_divisors(t)
        orbit_d = {dv["d"] for dv in c13.orbit_divisors(t)}
        new_d = sorted(set(hits) - orbit_d)
        d0_sol, _, d0_bad, _ = sl.coords_of_delta([0, -1])
        assert d0_sol is not None and d0_bad == 0, t
        coords = {"D0": d0_sol}
        consistent = True
        for d in sorted(hits):
            sol, _, bad, neq = sl.coords_of_delta(delta_of(d))
            if sol is None or bad:
                consistent = False
            coords[f"D{d}"] = sol
            print(f"t={t} d={d} phi={euler_phi(d)} v={hits[d]} "
                  f"new={int(d in new_d)} coords={sol} "
                  f"equations={neq} inconsistent={bad}")
        vecs = [c for c in coords.values() if c is not None]
        span = c13.f2_rank(vecs)
        base_vecs = [d0_sol] + [coords[f"D{d}"] for d in sorted(orbit_d)
                                if coords.get(f"D{d}") is not None]
        base_span = c13.f2_rank(base_vecs)
        indep, cur = [], []
        for name, c in coords.items():
            if c is not None and c13.f2_rank(cur + [c]) > c13.f2_rank(cur):
                indep.append(name)
                cur.append(c)
        # mutation control on a new divisor if any, else D0
        mut_d = new_d[0] if new_d else None
        base_delta = delta_of(mut_d) if mut_d else [0, -1]
        mut = base_delta[:]
        mut[0] += 1
        msol, _, mbad, _ = sl.coords_of_delta(mut)
        orig = coords[f"D{mut_d}"] if mut_d else d0_sol
        mut_detected = (msol is None) or (mbad > 0) or (msol != orig)
        print(f"t={t} divisors={sorted(hits)} new_d={new_d} "
              f"span={span}/{sl.ker} baseline_crack13_span={base_span} "
              f"independent={indep} consistent={int(consistent)} "
              f"mutation_detected={int(mut_detected)}")
        if t in CALIB:
            ok = consistent and mut_detected
            if t == 7:
                ok = ok and span == sl.ker == 1
            calib_ok = calib_ok and ok
        summary[t] = {"span": span, "ker": sl.ker, "base": base_span,
                      "new_d": new_d, "consistent": consistent,
                      "mut": mut_detected}
    saturated = [t for t in TARGETS
                 if summary[t]["span"] == summary[t]["ker"]]
    increased = [t for t in TARGETS
                 if summary[t]["span"] > summary[t]["base"]]
    kill = (not calib_ok) or (not saturated)
    print("RESULT crack14 "
          f"calibration_ok={int(calib_ok)} "
          + " ".join(f"t{t}_span={summary[t]['span']}/{summary[t]['ker']}"
                     f"(base{summary[t]['base']},new{summary[t]['new_d']})"
                     for t in TARGETS)
          + f" saturated_targets={saturated} span_increased={increased} "
          f"kill_as_closure={int(kill)} "
          "delta_paid=0 closes=0 grh=1")
    print("Friction footer: crack4's three families were presented as "
          "the orbit divisors, but family membership (d | 2t-1, 2t-3, "
          "or 2t with 3|d) is sufficient, not necessary, for "
          "f_t(zeta_d) to be a square in Q(zeta_d); the exhaustive "
          "sparse-v residue search mod Phi_d for all phi(d) <= 2t-2 "
          "is cheap and exact, and any future orbit-divisor span "
          "claim must state the d-range and v-shape searched, not "
          "just the families found.  Span in the GRH-conditional "
          "computed kernel is not independence in J(Q) tensor Q, "
          "saturation, or delta payment.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
