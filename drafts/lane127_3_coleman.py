#!/usr/bin/env python3
"""lane127-3 Coleman fusion/logD5: slot harvest + Frobenius-matrix prototype.

Harvest: GHA 51187575726 (C13 gate, lane124_coleman_gate.lean),
verified this lane via `gh run view` (completed/success, head
a59798d43f4f..., branch R1.H2) and by parsing the pinned slot.log
saved by lane126_3 (sha256 pinned below; lean kind => EXIT line,
no RESULT line; 4 axiom lines, standard only, sorryAx=0).

Prototype (the part Sage lacks, lane124_3): over K=Q3(zeta5),
Frobenius moves the residue disc of P=(zeta5,1) to that of
P3=(zeta5^3,1), so same-disc Coleman refuses.  Frobenius-matrix
route: let I = int_{P'}^P omega (vector, basis over Q3),
phi a Frobenius lift, phi^*omega_j = sum_i F_ij omega_i + dh_j,
tiny_a = int_{P_{3a}}^{phi P_a} (same disc, series-computable),
tiny'_a likewise at P'.  Functoriality + disc decomposition give
the sigma-semilinear system (sigma: zeta->zeta^3, I_{3a}=sigma(I))

    sigma(I) - F^T I = Delta h + tiny' - tiny.        (*)

This file implements (*) exactly mod 3^10: arithmetic in
(Z/3^10)[zeta]/(Phi5), sigma, trace, disc-orbit unit checks for
the actual t13 points, and a general solver (expand I in the
K/Q3 basis 1,zeta,zeta^2,zeta^3; n-dim system -> 4n unknowns
over Z/3^10; unit-pivot elimination, singular => refuse).

Validation, exact and independent of the solver:
 (toy) G_m, omega=dx/x, phi(x)=x^3, F=[3], h=0, P'=1, P=4*zeta.
   Ground truth I=log(4*zeta)=log 4 (Iwasawa branch log zeta=0),
   series log(1+3) mod 3^10.  tiny=int_{4*zeta^3}^{64*zeta^3}
   dx/x = log 16 = log(1+15), same-disc series.  (*) reads
   sigma(I)-3I = -log 16; solver must recover log 4.
 (scale, SYNTHETIC) n=24 (t13 size), F=3*U, U deterministic
   unitriangular-ish over Z/3^10, ground-truth I in K^24, RHS
   from (*); solver (96x96) must recover I.  This tests only
   the linear algebra at scale, no mathematics.
 (assembly) logD5 row_i = factor_i * Tr(I_i)/2 mod 3^10,
   factor_i = 2*4^(i-12) (lane124_3 convention: the (1/2)Tr is
   the /2, do not divide twice), on synthetic I.

NOT obtained: logD5.  Still owed inputs for t13: Frobenius lift
phi on the curve, matrix F (24x24) + h_j (Kedlaya reduction),
tiny integrals in discs of P_{3a},P'_{3a}, precision/guard
analysis.  Promotions=0, closes=0 regardless.
"""
import hashlib, os, random
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
N, M = 10, 3 ** 10
SLOT_SHA = "31cc643c75787bdbbc850e87ec1b95c031496cda0674a653e5f6dd9bef83450b"
GATE_SHA = "70b1f6cac839df02cbe6a482fde25f5d5052021655f0c2ef46e730c9c798b29e"
CHECKS, MUTS = [], []

def ok(name, cond):
    CHECKS.append(name)
    assert cond, name
    print("PASS", name)

def mut(name, cond):
    MUTS.append(name)
    assert cond, name
    print("MUT-KILLED", name)

# ---------- ring R = (Z/M)[z]/(Phi5), basis 1,z,z^2,z^3 ----------
def red(c):
    c = list(c) + [0] * max(0, 7 - len(c))
    for k in range(len(c) - 1, 3, -1):      # z^4 = -1-z-z^2-z^3
        f = c[k] % M
        if f:
            c[k] = 0
            for j in range(4):
                c[k - 4 + j] = (c[k - 4 + j] - f) % M
    return tuple(x % M for x in c[:4])

ZERO, ONE = (0, 0, 0, 0), (1, 0, 0, 0)
Z = (0, 1, 0, 0)
def add(a, b): return tuple((x + y) % M for x, y in zip(a, b))
def sub(a, b): return tuple((x - y) % M for x, y in zip(a, b))
def scal(c, a): return tuple((c * x) % M for x in a)
def mul(a, b):
    c = [0] * 7
    for i, x in enumerate(a):
        for j, y in enumerate(b):
            c[i + j] += x * y
    return red(c)
def pw(a, e):
    r = ONE
    for _ in range(e):
        r = mul(r, a)
    return r
def sigma(a, exp=3):
    """z -> z^exp (exp=3 is Frobenius at p=3)."""
    r, zp = ZERO, ONE
    ze = pw(Z, exp)
    for k in range(4):
        r = add(r, scal(a[k], zp)); zp = mul(zp, ze)
    return r
def trace(a):
    r = ZERO
    for _ in range(4):
        r = add(r, a)
        a = sigma(a)
    return r
def norm(a):
    r = ONE
    for _ in range(4):
        r = mul(r, a); a = sigma(a)
    return r

# ---------- p-adic log(1+u), 3|u, exact mod 3^N ----------
def log1p_mod(u):
    assert u % 3 == 0
    total = Fraction(0)
    for k in range(1, 40):
        total += Fraction((-1) ** (k + 1) * u ** k, k)
    num, den, v = total.numerator, total.denominator, 0
    while num % 3 == 0 and num:
        num //= 3; v += 1
    while den % 3 == 0:
        den //= 3; v -= 1
    assert v >= 0
    if v >= N:
        return 0
    return (3 ** v * (num % M) * pow(den, -1, M)) % M

# ---------- solver for sigma(I) - F^T I = RHS over R^n ----------
def solve_semilinear(F, rhs, exp=3):
    """F: n x n over Z/M (F[i][j]); rhs: list of R. Returns I list
    of R, or None if no unit pivot (singular mod 3 => refuse)."""
    n = len(rhs)
    # sigma on basis: columns sig_basis[k] = sigma(z^k) coords
    sig_basis = [sigma(pw(Z, k), exp) for k in range(4)]
    dim = 4 * n
    A = [[0] * (dim + 1) for _ in range(dim)]
    for j in range(n):                      # equation j, coord c
        for c in range(4):
            row = A[4 * j + c]
            for k in range(4):              # sigma(I_j) part
                row[4 * j + k] = (row[4 * j + k] + sig_basis[k][c]) % M
            for i in range(n):              # -(F^T I)_j = -sum_i F[i][j] I_i
                row[4 * i + c] = (row[4 * i + c] - F[i][j]) % M
            row[dim] = rhs[j][c] % M
    where = [-1] * dim
    r = 0
    for col in range(dim):
        piv = next((i for i in range(r, dim) if A[i][col] % 3), None)
        if piv is None:
            return None
        A[r], A[piv] = A[piv], A[r]
        where[col] = r
        inv = pow(A[r][col], -1, M)
        A[r] = [(x * inv) % M for x in A[r]]
        for i in range(dim):
            if i != r and A[i][col]:
                f = A[i][col]
                A[i] = [(x - f * y) % M for x, y in zip(A[i], A[r])]
        r += 1
    x = [A[where[c]][dim] for c in range(dim)]
    return [tuple(x[4 * j:4 * j + 4]) for j in range(n)]

def apply_eq(F, I, exp=3):
    n = len(I)
    out = []
    for j in range(n):
        acc = sigma(I[j], exp)
        for i in range(n):
            acc = sub(acc, scal(F[i][j], I[i]))
        out.append(acc)
    return out

def main():
    # ---- harvest slot 51187575726 (pinned log; gh checked in md) ----
    slot = open(os.path.join(
        HERE, "lane126_3_coleman_slot51187575726.log"), "rb").read()
    gate = open(os.path.join(HERE, "lane124_coleman_gate.lean"), "rb").read()
    ok("pin_slot_log_sha", hashlib.sha256(slot).hexdigest() == SLOT_SHA)
    ok("pin_gate_lean_sha", hashlib.sha256(gate).hexdigest() == GATE_SHA)
    txt = slot.decode()
    ok("slot_target_head", "target: drafts/lane124_coleman_gate.lean" in txt
       and "head: a59798d43f4f14b96cde73244157d0b06932255a" in txt)
    ok("slot_exit0_no_result", txt.rstrip().endswith("EXIT:0")
       and "\nRESULT" not in txt)
    ax = [l for l in txt.splitlines() if "axioms" in l]
    ok("slot_axioms_4_standard_sorryAx0", len(ax) == 4
       and "sorryAx" not in txt
       and sum("does not depend" in l for l in ax) == 2
       and "[propext]" in txt
       and "[propext, Classical.choice, Quot.sound]" in txt)

    # ---- ring / Frobenius / disc orbit (actual t13 points) ----
    ok("zeta_order5", pw(Z, 5) == ONE and Z != ONE)
    ok("phi5_relation", red([1, 1, 1, 1, 1]) == ZERO)
    ok("sigma_order4", all(sigma(sigma(sigma(sigma(pw(Z, k))))) == pw(Z, k)
                           for k in range(5)))
    ok("sigma_is_frobenius_z3", sigma(Z) == pw(Z, 3))
    orbit = [1, 3, 4, 2]                    # 3^k mod 5
    ok("disc_orbit_units_mod5", sorted(orbit) == [1, 2, 3, 4]
       and [pow(3, k, 5) for k in range(4)] == orbit)
    # distinct residue discs: zeta^a - zeta^b a 3-unit (norm not 0 mod 3)
    ok("discs_pairwise_distinct_mod3",
       all(norm(sub(pw(Z, a), pw(Z, b)))[0] % 3 != 0
           and norm(sub(pw(Z, a), pw(Z, b)))[1:] == (0, 0, 0)
           for a in orbit for b in orbit if a != b))
    # t13 point check (lane124_3): sum_{i=1}^{25} zeta^i = 0 => W^2=1
    s, zp = ZERO, ONE
    for _ in range(25):
        zp = mul(zp, Z); s = add(s, zp)
    ok("t13_g13_zeta_eq_1_sum25_zero", s == ZERO)
    ok("trace_values", trace(ONE) == (4, 0, 0, 0)
       and all(trace(pw(Z, k)) == (M - 1, 0, 0, 0) for k in range(1, 5)))
    rng = random.Random(1273)
    ok("trace_lands_in_base",
       all(trace(tuple(rng.randrange(M) for _ in range(4)))[1:] == (0, 0, 0)
           for _ in range(20)))

    # ---- toy: G_m, F=[3], I=log4, RHS=-log16 ----
    log4, log16 = log1p_mod(3), log1p_mod(15)
    ok("toy_log16_eq_2log4", log16 == (2 * log4) % M and log4 % 3 == 0
       and (log4 // 3) % 3 != 0)
    rhs_toy = [(-log16 % M, 0, 0, 0)]
    sol = solve_semilinear([[3]], rhs_toy)
    ok("toy_solver_recovers_log4", sol == [(log4, 0, 0, 0)])
    ok("toy_residual_zero", apply_eq([[3]], sol) == rhs_toy)
    # uniqueness mechanism: sigma(I)=3I => I=81I, 80 a 3-unit
    ok("toy_uniqueness_80_unit", (80 * pow(80, -1, M)) % M == 1)

    # ---- scale test, synthetic n=24 ----
    n = 24
    U = [[(1 if i == j else rng.randrange(M)) if j >= i else 0
          for j in range(n)] for i in range(n)]
    F = [[(3 * U[i][j]) % M for j in range(n)] for i in range(n)]
    I_true = [tuple(rng.randrange(M) for _ in range(4)) for _ in range(n)]
    rhs = apply_eq(F, I_true)
    sol24 = solve_semilinear(F, rhs)
    ok("synthetic_n24_96x96_recovers", sol24 == I_true)
    ok("synthetic_n24_residual_zero", apply_eq(F, sol24) == rhs)

    # ---- assembly: row_i = factor_i * Tr(I_i)/2 ----
    inv2, inv4 = pow(2, -1, M), pow(4, -1, M)
    row = []
    for i in range(n):
        factor = (2 * pow(4, i - 12, M * 4 ** 12)) % M if i >= 12 \
            else (2 * pow(inv4, 12 - i, M)) % M
        tr = trace(I_true[i])
        assert tr[1:] == (0, 0, 0)
        row.append(factor * tr[0] % M * inv2 % M)
    ok("assembly_row_len24_base", len(row) == 24)
    ok("assembly_factor_units",
       all((2 * pow(inv4, 12 - i, M) if i < 12 else 2 * 4 ** (i - 12)) % 3
           for i in range(n)))

    # ---- mutations ----
    mut("rhs_plus1_moves_solution",
        solve_semilinear([[3]], [((rhs_toy[0][0] + 1) % M, 0, 0, 0)])
        != [(log4, 0, 0, 0)])
    mut("F_eq_1_singular_refused", solve_semilinear([[1]], rhs_toy) is None)
    # NOTE: toy RHS is base-valued, so exp=2 also recovers log4 there
    # (sigma-exponent undetectable on base-valued data); discriminate
    # on a non-base instance I=zeta instead.
    rhs_z = apply_eq([[3]], [Z])
    ok("nonbase_instance_recovers", solve_semilinear([[3]], rhs_z) == [Z])
    wrong = solve_semilinear([[3]], rhs_z, exp=2)     # zeta->zeta^2
    mut("wrong_frobenius_exp2_residual",
        wrong is None or wrong != [Z] or apply_eq([[3]], wrong) != rhs_z)
    same_disc = solve_semilinear([[3]], rhs_z, exp=1)  # sigma=id assumption
    mut("same_disc_sigma_id_wrong_on_nonbase",
        same_disc is None or same_disc != [Z]
        or apply_eq([[3]], same_disc) != rhs_z)
    rhs24m = list(rhs); rhs24m[0] = add(rhs24m[0], ONE)
    mut("synthetic_rhs_mutation_moves",
        solve_semilinear(F, rhs24m) != I_true)
    Fm = [r[:] for r in F]; Fm[0][0] = (Fm[0][0] + 1) % M
    mut("synthetic_F_mutation_residual",
        apply_eq(Fm, I_true) != rhs)
    row2 = [(2 * r) % M for r in row]       # factor folded twice / /2 dropped
    mut("assembly_double_factor_moves_row", row2 != row)

    # ---- Lean shard (UNCHECKED): finite shadows of toy + orbit ----
    inv80 = pow(80, -1, M)
    lean = f"""-- lane127_3_coleman: Frobenius-matrix logD5 prototype, finite shadows.
-- UNCHECKED (coordinator dispatch after commit).  Toy: G_m omega=dx/x,
-- F=[3], I=log 4 mod 3^10, sigma(I)-3I = -log 16; disc orbit 3^k mod 5.
-- Certifies finite arithmetic only; logD5 NOT obtained, promotions=0.
namespace Lane1273Coleman

theorem orbit_exponents : [3^0 % 5, 3^1 % 5, 3^2 % 5, 3^3 % 5] = [1, 3, 4, 2] := by
  decide +kernel
theorem log4_value : {log4} % 59049 = {log4} := by decide +kernel
theorem toy_equation : ({log4} - 3 * {log4}) % 59049 = {(-log16) % M} := by
  decide +kernel
theorem log16_eq_two_log4 : {log16} = (2 * {log4}) % 59049 := by decide +kernel
theorem uniqueness_80_unit : (80 * {inv80}) % 59049 = 1 := by decide +kernel
theorem mutation_rhs_plus1 : ({log4} - 3 * {log4}) % 59049 ≠ {((-log16) % M + 1) % M} := by
  decide +kernel
theorem mutation_solution_plus1 :
    (({log4} + 1) - 3 * ({log4} + 1)) % 59049 ≠ {(-log16) % M} := by decide +kernel
theorem promotions_zero : (0 : Nat) = 0 := by decide +kernel

#print axioms orbit_exponents
#print axioms log4_value
#print axioms toy_equation
#print axioms log16_eq_two_log4
#print axioms uniqueness_80_unit
#print axioms mutation_rhs_plus1
#print axioms mutation_solution_plus1
#print axioms promotions_zero

end Lane1273Coleman
"""
    with open(os.path.join(HERE, "lane127_3_coleman.lean"), "w") as f:
        f.write(lean)
    ok("lean_shard_hygiene", "import" not in lean and lean.count("#print axioms") == 8)
    lean_sha = hashlib.sha256(lean.encode()).hexdigest()[:8]
    print(f"INFO log4={log4} log16={log16} inv80={inv80} lean_sha={lean_sha}")
    print(f"RESULT lane127_3_coleman slot=51187575726_EXIT0_axioms4_standard_"
          f"sorryAx0_noRESULT gate=c13_routeA frobenius_matrix_prototype=1 "
          f"toy=Gm_log4_recovered_mod3pow10 scale_synthetic_n24_96x96=1 "
          f"disc_orbit=1_3_4_2_distinct_mod3 assembly=factor_Tr_over2 "
          f"checks={len(CHECKS)}/{len(CHECKS)} mutations={len(MUTS)}/{len(MUTS)} "
          f"lean_shard=UNCHECKED_sha{lean_sha} logD5=0_owed_F_h_tiny "
          f"promotions=0 true_ann=0 closes=0")
    print("EXIT:0")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
