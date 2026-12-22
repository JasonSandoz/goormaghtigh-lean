#!/usr/bin/env python3
"""Moonshot251: SMT (z3 QF_BV) encoding of the dense Mumford box at
C19 with phi=c5+c6=1 as an exact mod-4 local-coords circuit.

Context (repo state 2026-12-22): C19: X^2=f(y)=1+4y+...+4y^37,
genus 18, computed (GRH-conditional) 2-Selmer kernel kerDim=6,
known span 5/6, missing functional phi=c5+c6 (kernel indices 4,5;
iso discharged lane123, span still 5/6).  Monomial producer boxes
searched so far are sparse (e.g. deg17 weight-7 coeffs[-3,3] with
|3| present, 2.11e9, exhausted 72/72 hits=0) or v-first with small
ternary/parity v (239/241/245 killed at C19).  The dense box
monic u deg m, coeffs in [-3,3] (7^18 ~ 1.6e15 at m=18), is not
enumerable and not covered by the sparse boxes (weight >= 8 part).

New idea (distinctness checked first): encode the dense box as an
SMT bit-vector problem and let a solver's constraint propagation /
CDCL search it, instead of enumeration or v-first factorisation.
grep -ri 'smt|sat solver|z3-solver|cp-sat|constraint programming'
over drafts/theories/*.md, drafts/theories2/*.md, drafts/moonshot*.md,
drafts/lane*moonshot*.md, theories-h2.md: empty (the only 'z3'
hits in drafts/ are the 3-adic ring Z_[3], e.g.
swarm95_t8_z3_consumer_lemma.md).  No SMT/SAT/CP lane in
theories/moonshots <= 250.

Encoding (exact, stated whole): variables u_0..u_{m-1} in [-3,3]
(u monic deg m, u_0 != 0), v_0..v_{m-1} in [-15,15] (v_0 >= 0,
quotienting v -> -v), q_0..q_{37-m} in [-64,64] with q_{37-m}=-4,
38 coefficient equations u*q = v^2 - f over the integers (BV width
18, no overflow possible under the stated bounds: |lhs| <=
19*3*64 = 3648, |rhs| <= 18*225+4).  A model is exactly a Mumford
pair [u,v] in the box with u | v^2-f, plus the q bound (part of
the box; known D14 has |q coeffs| <= 8).  Hits are re-verified by
own polynomial division, full Slice kernel coords, span recompute.

phi circuit: phi(u) depends only on u coeffs mod 4.  Proof sketch:
beta = (-1)^m rev_u(z) z^{m mod 2} has valuation 0 (m even,
beta_0=+-1) or 2 (m odd, beta_1=+-1); changing a u coeff by 4
changes beta by 4d z^k of pi-valuation >= 74 (val(2)=37), so the
unit part of beta changes by a factor 1+eps, val(eps) >= 72.
The annihilator functional a (derived in-script from the exported
pairing/sigma matrices, as in moonshot239) has support exactly
local coords {20,22,23,24}, i.e. unit coords 1+pi^i for
i = 39,43,45,47, all < 72, and a_0 = a_38 = 0; coords i < 72 are
unchanged by 1+eps (induction on the local_coords_unit algorithm:
at step i < 72 the branch valuation is unchanged and both units
are multiplied by the same constant).  Hence phi factors through
u mod 4.  The circuit mirrors orbit_coords.LocalRing
coords_of_poly/local_coords_unit symbolically over Z/8 (basis
vectors length 37, BV3 entries, valuation as min of
37*v2(w_j)+r_j, constant-factor multiplications precomputed from
LocalRing.mul/inv_unit/pi_pow; odd m unit extraction beta/pi^2 as
the Z/8-linear map sum_k b_k * (z^k/pi^2 mod 8), each z^k/pi^2
integral for k >= 1, computed exactly with Fractions).  Circuit
validated against FastLocal phi on random u (asserted in-script),
and mod-4 invariance validated on random perturbations by 4
(asserted).  phi is not quadratic in the mod-4 bits (scout fit
failed), hence the circuit rather than a pseudo-boolean equation.

Pre-registered criterion: LIVE iff a main solve (m=12 or m=18,
box above, phi circuit = 1, timeouts 45s/60s) returns sat and the
model exact-verifies (u | v^2-f by own division, phi=1 by full
Slice coords, span 5/6 -> 6/6).  KILLED-at-budget iff both main
solves return unknown (timeout) with the m=6 no-phi positive
control sat + exact-verified: that kills SMT/QF_BV as a producer
for this dense box at this budget, NOT the box itself (no UNSAT
claim).  UNSAT on a main solve would kill that box outright and
is reported as such.  delta_paid=0, closes=0, GRH=1 either way;
a hit would still owe saturation, Coleman fusion, delta_class.
No commit, no local Lean.

Dependency: z3-solver (pip install z3-solver); script also looks
in /tmp/z3test.  Scouting (not banked): z3 Int/NIA timed out even
at m=6 (30s), OR-Tools CP-SAT unknown at m=6 (30s) and m=12
(60s), z3 QF_BV m=6 sat 13s, m=12 no-phi unknown 45s, QR-mod-p
linear constraints (p<=31) did not rescue m=12 (unknown 90s).
"""
import os
import random
import sys
import time
from fractions import Fraction

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(REPO)
sys.path.insert(0, os.path.join(REPO, 'drafts'))
if os.path.isdir('/tmp/z3test'):
    sys.path.insert(0, '/tmp/z3test')

import z3                                    # noqa: E402
import crack33 as c33                        # noqa: E402
import moonshot239 as M                      # noqa: E402
import orbit_coords as oc                    # noqa: E402

T0 = time.time()


def log(msg):
    print(f'[{time.time() - T0:7.1f}s] {msg}', flush=True)


# ---------- phi machinery (239 annihilator functional) ----------
sl, base_local, base_kernel = c33.build_base(19)
phis = M.annihilator(base_kernel, sl.ker_dim)
assert phis == [[0, 0, 0, 0, 1, 1]], phis
a_vec = M.functional_of_phi(sl, phis[0])
support = [i for i, x in enumerate(a_vec) if x]
assert support == [20, 22, 23, 24], support
# local coord index k>=1 <-> unit coord 1+pi^(2k-1); a_0=a_38=0
PHI_I = [2 * k - 1 for k in support]
assert PHI_I == [39, 43, 45, 47] and max(PHI_I) < 72
fast = M.FastLocal(sl)


def phi_of_u(u):
    loc = fast.coords(M.beta_of_u_int(sl, u))
    return sum(x * y for x, y in zip(a_vec, loc)) % 2


# ---------- symbolic phi circuit over Z/8 ----------
ring = sl.ring
T_, N_ = 19, 37
_factor = oc.poly_pow_mod_g(oc.pi_inv_poly(T_), 2, T_)


def _unit_vec_of_monomial(k):
    """Basis vector mod 8 of z^k/pi^2 (integral for k>=1), exact."""
    beta = [Fraction(0)] * k + [Fraction(1)]
    u_poly = oc.poly_mul_mod_g(beta, _factor, T_)
    u_basis = [u_poly[i] if i < T_ else 2 * u_poly[i]
               for i in range(N_)]
    out = []
    for c in u_basis:
        if c == 0:
            out.append(0)
        else:
            assert c.denominator % 2 == 1, (k, c)
            out.append(c.numerator * pow(c.denominator, -1, 8) % 8)
    return out


UNIT_MONO = {k: _unit_vec_of_monomial(k) for k in range(1, 20)}
_mul_mat_cache = {}


def _mul_const_mat(cvec):
    key = tuple(cvec)
    if key not in _mul_mat_cache:
        cols = []
        for j in range(N_):
            ej = [0] * N_
            ej[j] = 1
            cols.append(ring.mul(ej, list(cvec)))
        _mul_mat_cache[key] = cols
    return _mul_mat_cache[key]


def phi_circuit(U):
    """z3 Bool: phi(u)=1, U = BV4 coeffs u_0..u_{m-1} (u monic)."""
    m = len(U)
    r = [z3.ZeroExt(1, z3.Extract(1, 0, x)) for x in U]  # u_j mod 4
    if m % 2 == 0:
        b = {0: z3.BitVecVal(1, 3)}
        for k in range(1, m + 1):
            b[k] = r[m - k]
        uvec = [z3.BitVecVal(0, 3)] * N_
        for k, bk in b.items():
            uvec[k] = bk if k < T_ else bk * 2
    else:
        b = {1: z3.BitVecVal(-1, 3)}
        for k in range(2, m + 2):
            b[k] = -r[m - k + 1]
        uvec = [z3.BitVecVal(0, 3)] * N_
        for k, bk in b.items():
            mono = UNIT_MONO[k]
            for i in range(N_):
                if mono[i]:
                    uvec[i] = uvec[i] + bk * mono[i]
    coords = {}
    one = [1] + [0] * (N_ - 1)
    for i in range(1, max(PHI_I) + 1):
        w = [uvec[j] - (1 if j == 0 else 0) for j in range(N_)]
        terms = []
        for j in range(N_):
            wj = w[j]
            v2 = z3.If(wj % 2 == 1, 0,
                       z3.If(z3.Or(wj == 2, wj == 6), 1,
                             z3.If(wj == 4, 2, 3)))
            terms.append(z3.If(v2 == 3, 111, 37 * v2 + ring.r[j]))
        vw = terms[0]
        for term in terms[1:]:
            vw = z3.If(term < vw, term, vw)
        branch = (vw == i)
        if i % 2 == 1:
            coords[i] = branch
            fac = ring.inv_unit(ring.add(one, ring.pi_pow(i)))
        else:
            s = ring.add(one, ring.pi_pow(i // 2))
            fac = ring.inv_unit(ring.mul(s, s))
        cols = _mul_const_mat(fac)
        new = []
        for ii in range(N_):
            acc = z3.BitVecVal(0, 3)
            for j in range(N_):
                if cols[j][ii]:
                    acc = acc + uvec[j] * cols[j][ii]
            new.append(z3.If(branch, acc, uvec[ii]))
        uvec = new
    expr = coords[PHI_I[0]]
    for i in PHI_I[1:]:
        expr = z3.Xor(expr, coords[i])
    return expr


# ---------- SMT dense-box solve ----------
def solve_box(m, B, C, Q, timeout_ms, use_phi):
    s = z3.SolverFor('QF_BV')
    s.set('timeout', timeout_ms)
    W = 18
    U = [z3.BitVec(f'u{i}', 4) for i in range(m)]
    V = [z3.BitVec(f'v{i}', 5) for i in range(m)]
    Qv = [z3.BitVec(f'q{i}', 9) for i in range(38 - m)]
    for x in U:
        s.add(x >= -B, x <= B)
    for x in V:
        s.add(x >= -C, x <= C)
    for x in Qv[:-1]:
        s.add(x >= -Q, x <= Q)
    s.add(Qv[-1] == -4)
    s.add(U[0] != 0)
    s.add(V[0] >= 0)

    def ext(x):
        return z3.SignExt(W - x.size(), x)

    u = [ext(x) for x in U] + [z3.BitVecVal(1, W)]
    vv = [ext(x) for x in V]
    qq = [ext(x) for x in Qv]
    fc = [1] + [4] * 37
    for k in range(38):
        lhs = sum((u[i] * qq[k - i] for i in range(m + 1)
                   if 0 <= k - i < len(qq)), z3.BitVecVal(0, W))
        rhs = sum((vv[i] * vv[k - i] for i in range(m)
                   if 0 <= k - i < m), z3.BitVecVal(0, W)) - fc[k]
        s.add(lhs == rhs)
    if use_phi:
        s.add(phi_circuit(U))
    t1 = time.time()
    res = s.check()
    elapsed = time.time() - t1
    model = None
    if res == z3.sat:
        mod = s.model()
        model = ([mod[x].as_signed_long() for x in U] + [1],
                 [mod[x].as_signed_long() for x in V])
    log(f'solve m={m} B={B} C={C} Q={Q} phi={int(use_phi)} '
        f'timeout={timeout_ms}ms -> {res} {elapsed:.1f}s'
        + (f' u={model[0]} v={model[1]}' if model else ''))
    return str(res), model


def main():
    rng = random.Random(251)
    # machinery validation 1: phi invariant under coeff += 4d
    for _ in range(24):
        m = rng.randint(2, 18)
        u = [rng.randint(-20, 20) for _ in range(m)] + [1]
        if u[0] == 0:
            u[0] = 1
        u2 = [c + 4 * rng.randint(-2, 2) for c in u[:-1]] + [1]
        if u2[0] == 0:
            continue
        assert phi_of_u(u) == phi_of_u(u2), (u, u2)
    # machinery validation 2: circuit == phi on random u
    nval = 0
    for m in (6, 17, 18):
        U = [z3.BitVec(f'u{i}', 4) for i in range(m)]
        expr = phi_circuit(U)
        for _ in range(6):
            u = [rng.randint(-3, 3) for _ in range(m)] + [1]
            if u[0] == 0:
                u[0] = 1
            val = z3.simplify(z3.substitute(
                expr, *[(U[i], z3.BitVecVal(u[i], 4))
                        for i in range(m)]))
            got = 1 if z3.is_true(val) else 0
            assert z3.is_true(val) or z3.is_false(val)
            assert got == phi_of_u(u), (u, got, phi_of_u(u))
            nval += 1
    assert phi_of_u([0, 1]) == 0  # D0 in known span
    log(f'self_test phi_mod4_invariant=24 circuit_eq_phi={nval} '
        f'a_support={support} phi_i={PHI_I}')

    # positive control: m=6, no phi (known D14 in box)
    ctrl_res, ctrl_model = solve_box(6, 3, 7, 64, 45000, False)
    ctrl_ok = 0
    if ctrl_model:
        uu, vv = ctrl_model
        assert M.divides(uu, vv, 19), (uu, vv)
        ctrl_ok = 1
        log(f'control exact divides=1 phi={phi_of_u(uu)}')

    # main solves, pre-registered budgets
    results = {}
    hit = None
    for m, tmo in ((12, 45000), (18, 60000)):
        res, model = solve_box(m, 3, 15, 64, tmo, True)
        results[m] = res
        if model:
            uu, vv = model
            assert M.divides(uu, vv, 19), (uu, vv)
            loc, ker = sl.coords_of_beta(
                [Fraction(c) for c in M.beta_of_u_int(sl, uu)])
            assert ker is not None and ker[4] ^ ker[5] == 1, ker
            assert phi_of_u(uu) == 1
            span = oc.f2_rank(base_kernel + [ker])
            assert span == 6, span
            hit = (uu, vv, ker)
            log(f'HIT u={uu} v={vv} kernel_coords={ker} span=6/6')

    if hit:
        verdict = 'LIVE'
    elif ctrl_ok and all(r == 'unknown' for r in results.values()):
        verdict = 'KILLED_AT_BUDGET'
    elif ctrl_ok and all(r in ('unknown', 'unsat')
                          for r in results.values()):
        verdict = 'KILLED_BOX_OR_BUDGET'
    else:
        verdict = 'INCONCLUSIVE'
    print(f'RESULT moonshot251 verdict={verdict} '
          f'control_m6={ctrl_res} control_exact={ctrl_ok} '
          f'main_m12={results[12]} main_m18={results[18]} '
          f'box=u[-3,3]_v[-15,15]_q[-64,64] phi_circuit=1 '
          f'span=5/6->{"6/6" if hit else "5/6"} '
          f'delta_paid=0 closes=0 grh=1', flush=True)
    print(f'EXIT:0 elapsed={time.time() - T0:.1f}s', flush=True)
    return 0


if __name__ == '__main__':
    sys.exit(main())
