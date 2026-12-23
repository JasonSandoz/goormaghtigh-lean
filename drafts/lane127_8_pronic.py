#!/usr/bin/env python3
"""Lane127-8 pronic mirror/generator.

Verifies (exact, sympy over QQ):
 1. general-k Psi/Phi/eta0/psi0 identities (design sec.1) incl. the
    previously-guessed pos-side phi pinning, now closed-form:
      phi(C4,eta0)=k^4,  C4=root0-k^2-k^3,  polyA(C4)=k^5(k+1)
      phi(C8,psi0)=-k^9, C8=root0-k^2-k^3-k^5-k^7,
      polyA(C8)=k^8(k^6+2k^4+3k^2+k+1),  phi(y/2,eta0)=y-1.
 2. parity witnesses for every ediv numerator (k=m+m / k=2m+1),
 3. linear_combination coefficients for every Lean identity lemma
    (goal - sum c_i*hyp_i == 0 as polynomials),
 4. name-checks (grep) for every repo/Mathlib name the shard uses,
then emits drafts/lane127_8_pronic.lean.  Lean itself is NOT run
(no local Lean / no dispatch this lane): shard is Lean-UNCHECKED.
Conditional honesty: consumer theorem assumes the k-split
orientation inputs hA/hB (+ Hensel roots CA0/CB0); orientation
dispatch (mixed/aligned patterns) remains OWED, so
pronic_large_t stays LABELLED/undischarged.  No BHV, no Matveev.
"""
import re
import subprocess
import sys
from pathlib import Path

import sympy as sp

ROOT = Path(__file__).resolve().parent.parent
k, m = sp.symbols("k m")
K = k  # (k : Z) in Lean statements
Y = K * (K + 1)
Mexpr = (4 * Y + 1) * (Y - 1)
Ssym = Y * (3 * Y - 2) / 4  # sOf y, rational value

NUM = {  # 2*x numerators, y-coords
    "Psi": (2 * K**3 + 3 * K**2 - K - 2, sp.Integer(1)),
    "Phi": (-(2 * K**4 + 4 * K**3 - K**2 - 5 * K - 2), -(2 * K + 1)),
    "Eta": (K**3 + 2 * K**2 + K - 2, 1 - K),
    "Psi0": (K**4 - 3 * K**3 - 3 * K**2 + K + 2, K**2 - 1),
}
X = {n: sp.symbols(n + "x") for n in NUM}
S, R, H = sp.symbols("S R H")  # sOf y, root0 y, ((y/2:N):Z)
HYP = {  # hyp name -> (var, 2*var - N) style polynomial, =0
    "hPsiX": (X["Psi"], 2 * X["Psi"] - NUM["Psi"][0]),
    "hPhiX": (X["Phi"], 2 * X["Phi"] - NUM["Phi"][0]),
    "hEtaX": (X["Eta"], 2 * X["Eta"] - NUM["Eta"][0]),
    "hPsi0X": (X["Psi0"], 2 * X["Psi0"] - NUM["Psi0"][0]),
    "hsOf": (S, 4 * S - Y * (3 * Y - 2)),
    "hroot": (R, 2 * R - (Y + 2)),
    "hhalf": (H, 2 * H - Y),
}
fails = []


def check(name, cond):
    print(f"{name}={1 if cond else 0}")
    if not cond:
        fails.append(name)


def val(n):
    return (NUM[n][0] / 2, NUM[n][1])


def mul(a, b, s=Ssym):
    return (sp.expand(a[0] * b[0] - s * a[1] * b[1]),
            sp.expand(a[0] * b[1] + a[1] * b[0] + a[1] * b[1]))


def norm(a, s=Ssym):
    return sp.expand(a[0] ** 2 + a[0] * a[1] + s * a[1] ** 2)


Psi, Phi, Eta, Psi0 = val("Psi"), val("Phi"), val("Eta"), val("Psi0")
alpha = (Y / 2, sp.Integer(1))
root0 = (Y + 2) / 2
C4 = root0 - K**2 - K**3
C8 = root0 - K**2 - K**3 - K**5 - K**7
phi = lambda c, a: sp.expand(a[0] + c * a[1])
polyA = lambda c: sp.expand(c**2 - c + Ssym)

check("norm_Psi", sp.expand(norm(Psi) - (Y - 1) * Y**2) == 0)
check("norm_Phi", sp.expand(norm(Phi) - Y**4) == 0)
check("norm_Eta", sp.expand(norm(Eta) - (Y - 1) * K**4) == 0)
check("norm_Psi0", sp.expand(norm(Psi0) - K**8) == 0)
check("psi_phi_y", sp.expand(mul(Psi, Phi)[1] - (Y**2 - Mexpr)) == 0)
check("trace_Phi", sp.expand(2 * Phi[0] + Phi[1] - (2 * Y**2 - Mexpr)) == 0)
check("eta_alpha", all(sp.expand(a - b) == 0 for a, b in
                       zip(mul(Eta, alpha), (K**2 * Psi[0], K**2 * Psi[1]))))
check("psi0_alpha2", all(sp.expand(a - b) == 0 for a, b in
                         zip(mul(Psi0, mul(alpha, alpha)),
                             (K**4 * Phi[0], K**4 * Phi[1]))))
check("phi_C4_eta_eq_k4", sp.expand(phi(C4, Eta) - K**4) == 0)
check("phi_C8_psi0_eq_neg_k9", sp.expand(phi(C8, Psi0) + K**9) == 0)
check("polyA_C4", sp.expand(polyA(C4) - K**5 * (K + 1)) == 0)
check("polyA_C8", sp.expand(polyA(C8)
                            - K**8 * (K**6 + 2 * K**4 + 3 * K**2 + K + 1)) == 0)
check("phi_half_eta_eq_y_sub_1", sp.expand(phi(Y / 2, Eta) - (Y - 1)) == 0)
check("phi_root0_eta_eq_k2", sp.expand(phi(root0, Eta) - K**2) == 0)
check("phi_root0_psi0", sp.expand(phi(root0, Psi0)
                                  - K**2 * (K**2 - K - 1)) == 0)
# pronic19 finite sanity: k-split is one of 2^r patterns; r=2 bases
pronic19 = [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
            1056, 1260, 1332, 1560, 1640, 1892, 1980]
ks = [8, 11, 12, 15, 16, 19, 20, 23, 24, 27, 28, 31, 32, 35, 36, 39,
      40, 43, 44]
check("pronic19_ks", all(y == kk * (kk + 1) for y, kk in zip(pronic19, ks)))
r2 = [y for y in pronic19 if len(sp.factorint(y)) == 2]
print("r2_bases=", r2)
check("r2_bases_72_272_992", r2 == [72, 272, 992])


def lean_expr(e):
    e = sp.expand(e)
    s = str(e).replace("**", "^")
    s = re.sub(r"\bk\b", "(k : ℤ)", s)  # first: inserted text has Nat k
    s = re.sub(r"\bPsi0x\b", "(pronicPsi0 k).x", s)
    s = re.sub(r"\bPsix\b", "(pronicPsi k).x", s)
    s = re.sub(r"\bPhix\b", "(pronicPhi k).x", s)
    s = re.sub(r"\bEtax\b", "(pronicEta0 k).x", s)
    s = re.sub(r"\bS\b", "sOf (k * (k + 1))", s)
    s = re.sub(r"\bR\b", "root0 (k * (k + 1))", s)
    s = re.sub(r"\bH\b", "((k * (k + 1) / 2 : ℕ) : ℤ)", s)
    return s


def coeffs(goal, hyp_names):
    """goal - sum c_i*hyp_i == 0; sequential division in each var.
    Coefficients may be fractional (hyp is 2x=num); caller scales."""
    g = sp.expand(goal)
    out = []
    for hn in hyp_names:
        var, hyp = HYP[hn]
        a = sp.expand(hyp).coeff(var)          # 2 or 4
        n_expr = sp.expand(a * var - hyp)      # hyp = a*var - n_expr
        g0 = sp.expand(g.subs(var, n_expr / a))
        q = sp.expand(sp.cancel((g - g0) / hyp))
        assert q.is_polynomial(K, *X.values(), S, R, H), (hn, q)
        out.append((hn, q))
        g = g0
    assert g == 0, f"remainder {g}"
    return out


def lincomb(goal, hyp_names):
    """(scale, tactic) proving scale*(LHS-RHS)=0 with integral coeffs."""
    cs = coeffs(goal, hyp_names)
    for scale in (1, 2, 4, 8, 16, 32, 64):
        if all(c.is_integer for _hn, q in cs
               for c in sp.Poly(scale * q, K, *X.values(), S, R, H).coeffs()):
            terms = [f"({lean_expr(scale * q)}) * {hn}"
                     for hn, q in cs if q != 0]
            return scale, ("linear_combination "
                           + (" + ".join(terms) if terms else "0"))
    raise AssertionError("no scale clears denominators")


# Goal polynomials (LHS-RHS) in shard variables.  y-coords substituted,
# alpha = <R-1,1>, C4/C8 as defined, rOf y = 1.
a_elt = (R - 1, sp.Integer(1))
elt = {n: (X[n], NUM[n][1]) for n in NUM}
GOALS = {
    "norm_eta": (norm(elt["Eta"], S) - (Y - 1) * K**4, ["hEtaX", "hsOf"]),
    "norm_psi0": (norm(elt["Psi0"], S) - K**8, ["hPsi0X", "hsOf"]),
    "mul_psi_phi_y": (mul(elt["Psi"], elt["Phi"], S)[1]
                      - (Y**2 - (2 * K + 1) ** 2 * (Y - 1)),
                      ["hPsiX", "hPhiX"]),
    "trace_phi": (2 * X["Phi"] + NUM["Phi"][1]
                  - (2 * Y**2 - (2 * K + 1) ** 2 * (Y - 1)), ["hPhiX"]),
    "norm_phi_form": (X["Phi"] ** 2 + X["Phi"] * NUM["Phi"][1]
                      + S * NUM["Phi"][1] ** 2 - Y**4, ["hPhiX", "hsOf"]),
    "phi_c4_eta": (phi(R - K**2 - K**3, elt["Eta"]) - K**4,
                   ["hEtaX", "hroot"]),
    "phi_c8_psi0": (phi(R - K**2 - K**3 - K**5 - K**7, elt["Psi0"]) + K**9,
                    ["hPsi0X", "hroot"]),
    "polyA_c4": ((R - K**2 - K**3) ** 2 - (R - K**2 - K**3) + S
                 - K**5 * (K + 1), ["hroot", "hsOf"]),
    "polyA_c8": ((R - K**2 - K**3 - K**5 - K**7) ** 2
                 - (R - K**2 - K**3 - K**5 - K**7) + S
                 - K**8 * (K**6 + 2 * K**4 + 3 * K**2 + K + 1),
                 ["hroot", "hsOf"]),
    "phi_half_eta": (phi(H, elt["Eta"]) - (Y - 1), ["hEtaX", "hhalf"]),
    "smul_psi_x": (K**2 * X["Psi"] - mul(elt["Eta"], a_elt, S)[0],
                   ["hPsiX", "hEtaX", "hroot", "hsOf"]),
    "smul_psi_y": (K**2 * 1 - mul(elt["Eta"], a_elt, S)[1],
                   ["hEtaX", "hroot"]),
    "smul_phi_x": (K**4 * X["Phi"]
                   - mul(elt["Psi0"], mul(a_elt, a_elt, S), S)[0],
                   ["hPhiX", "hPsi0X", "hroot", "hsOf"]),
    "smul_phi_y": (K**4 * NUM["Phi"][1]
                   - mul(elt["Psi0"], mul(a_elt, a_elt, S), S)[1],
                   ["hPsi0X", "hroot", "hsOf"]),
}
LC = {}
for name, (g, hs) in GOALS.items():
    LC[name] = lincomb(g, hs)
    check(f"coeffs_{name}_scale{LC[name][0]}", True)
    print(name, "scale", LC[name][0], ":", LC[name][1][:140],
          "..." if len(LC[name][1]) > 140 else "")


def witness(num_expr, subst):
    """num/2 at k=subst(m), as Lean expr in (m:Z); verifies 2*w=num."""
    w = sp.expand(num_expr.subs(K, subst) / 2)
    assert sp.expand(2 * w - num_expr.subs(K, subst)) == 0
    assert all(c.is_integer for c in sp.Poly(w, m).coeffs())
    return re.sub(r"\bm\b", "(m : ℤ)", str(w).replace("**", "^"))


WIT = {}
for n, (num, _y) in NUM.items():
    WIT[n] = (witness(num, m + m), witness(num, 2 * m + 1))
    check(f"witness_{n}", True)
# sOf numerator Y(3Y-2) divisible by 4; root0 numerator Y+2 by 2;
# half: Y by 2 (witness for ((y/2:N):Z) handled in Lean via omega).
WIT["sOf"] = tuple(
    re.sub(r"\bm\b", "(m : ℤ)",
           str(sp.expand((Y * (3 * Y - 2)).subs(K, s) / 4)).replace("**", "^"))
    for s in (m + m, 2 * m + 1))
for s, w in zip((m + m, 2 * m + 1), WIT["sOf"]):
    assert sp.expand(4 * sp.sympify(w.replace("(m : ℤ)", "m"))
                     - (Y * (3 * Y - 2)).subs(K, s)) == 0
check("witness_sOf", True)
WIT["root0"] = tuple(
    re.sub(r"\bm\b", "(m : ℤ)",
           str(sp.expand((Y + 2).subs(K, s) / 2)).replace("**", "^"))
    for s in (m + m, 2 * m + 1))
check("witness_root0", True)

# ---- name-check in pin by grep (repo files; Mathlib names via repo use)
NAMES = [
    ("quad_ideal_bridge.lean", "structure QuadElt"),
    ("quad_ideal_bridge.lean", "def rOf"),
    ("quad_ideal_bridge.lean", "def sOf"),
    ("quad_ideal_bridge.lean", "def gammaElt"),
    ("quad_ideal_bridge.lean", "def alphaBar"),
    ("quad_ideal_bridge.lean", "def powElt"),
    ("quad_ideal_bridge.lean", "theorem gammaElt_y"),
    ("quad_ideal_bridge.lean", "theorem trace_gammaElt"),
    ("quad_ideal_bridge.lean", "theorem units"),
    ("quad_ideal_bridge.lean", "theorem mul_one_left"),
    ("quad_ideal_bridge.lean", "theorem mul_neg_one_left"),
    ("hensel_split.lean", "def polyA"),
    ("hensel_split.lean", "def root0"),
    ("hensel_split.lean", "def conjRoot"),
    ("hensel_split.lean", "def phi"),
    ("hensel_split.lean", "theorem alphaBar_y"),
    ("hensel_split.lean", "def alphaElt"),
    ("hensel_split.lean", "theorem hensel_lift"),
    ("h2_trackB_engine.lean", "theorem norm_gammaElt_h2"),
    ("h2_trackB_ruleB.lean", "theorem h2_ruleB_collapse_core"),
    ("h2_pronic_universal.lean", "theorem h2_pronic_quadElt_non_wieferich"),
    ("h2_free_kills.lean", "Nat.prime_three"),
    ("h2_pronic_complete_bhv.lean", "structure BHVOddLehmerHyp"),
]
for f, pat in NAMES:
    ok = pat in (ROOT / f).read_text()
    check(f"name_{f}:{pat}", ok)
for pat in ["Nat.even_or_odd", "Nat.even_mul_succ_self",
            "Int.mul_ediv_cancel'"]:
    hit = subprocess.run(["grep", "-rl", pat, "--include=*.lean",
                          str(ROOT / "h2_trackB_engine.lean"),
                          str(ROOT / "hensel_split.lean"),
                          str(ROOT / "h2_free_kills.lean"),
                          str(ROOT / "h2_3y_plus_1_square.lean"),
                          str(ROOT / "h2_free_aligned.lean"),
                          str(ROOT / "bgk2_jay.lean")],
                         capture_output=True, text=True)
    check(f"name_mathlib_via_repo:{pat}", bool(hit.stdout.strip()))
# stale-comment patch targets still present verbatim?
bridge = (ROOT / "h2_spectral_bridge_full.lean").read_text()
check("stale_bridge_bhv_comment_present",
      "false as quantified (Q=0" in bridge)
restate = (ROOT / "h2_assembly_restatement.lean").read_text()
check("stale_restatement_bhv_label_present",
      "LABELLED, BHV-conditional" in restate)
check("lane125_not_on_ref",
      subprocess.run(["git", "ls-files", "drafts/lane125_8_pronic.lean"],
                     cwd=ROOT, capture_output=True, text=True).stdout == "")
check("free_kills96_fixed",
      "Nat.prime_three" in (ROOT / "h2_free_kills.lean").read_text()
      .splitlines()[95])


# ---- emit Lean shard -------------------------------------------------
def scaled(name, lhs, rhs, indent="  "):
    scale, tac = LC[name]
    return (f"{indent}have hscaled : ({scale} : ℤ) * ({lhs}) = {scale} * ({rhs}) := by\n"
            f"{indent}  {tac}\n{indent}linarith\n")


Yl = "((k : ℤ) * ((k : ℤ) + 1))"
defs = {
    "Psi": ("pronicPsi", "2 * (k : ℤ) ^ 3 + 3 * (k : ℤ) ^ 2 - (k : ℤ) - 2", "1"),
    "Phi": ("pronicPhi", "-(2 * (k : ℤ) ^ 4 + 4 * (k : ℤ) ^ 3 - (k : ℤ) ^ 2 - 5 * (k : ℤ) - 2)",
            "-(2 * (k : ℤ) + 1)"),
    "Eta": ("pronicEta0", "(k : ℤ) ^ 3 + 2 * (k : ℤ) ^ 2 + (k : ℤ) - 2", "1 - (k : ℤ)"),
    "Psi0": ("pronicPsi0", "(k : ℤ) ^ 4 - 3 * (k : ℤ) ^ 3 - 3 * (k : ℤ) ^ 2 + (k : ℤ) + 2",
             "(k : ℤ) ^ 2 - 1"),
}
lean = []
lean.append(f'''import h2_pronic_universal
import h2_trackB_engine

/-!
# Lane127-8 — pronic general-k collapse data + orientation consumer

Head 8ff14b7. Lean-UNCHECKED shard (no local Lean, no dispatch this
lane; mirror `drafts/lane127_8_pronic.py` EXIT:0 verifies every
identity, parity witness and `linear_combination` coefficient
symbolically, and name-checks every repo/Mathlib name by grep).
Dispatch after commit (exact command in the .md); acceptance
slot RESULT+EXIT:0 and standard axioms only.

What this buys (design `drafts/pronic_bridge_design.md` §1, whose
pos-side phi pinning was a guess): closed forms for ALL general-k
collapse inputs at A=k, B=k+1, m=1 —
  phi(C4, eta0) = k^4 exactly,  C4 = root0 y - k^2 - k^3,
  polyA y C4 = k^5 (k+1);
  phi(C8, psi0) = -k^9 exactly, C8 = root0 y - k^2 - k^3 - k^5 - k^7,
  polyA y C8 = k^8 (k^6 + 2k^4 + 3k^2 + k + 1);
  phi(y/2, eta0) = y - 1 exactly (hEta0_R with equality);
  norms, Psi/Phi kill data, eta0*alpha = k^2 Psi,
  psi0*alpha^2 = k^4 Phi.
Consumer `pronic_no_sol_of_orientation`: k-split orientation inputs
(hA/hB) + quad solution at t = 2l+1 + non-Wieferich p | 2k+1
=> False, via checked `h2_ruleB_collapse_core` + `units` +
checked `h2_pronic_quadElt_non_wieferich`. No BHV, no Matveev.

CONDITIONAL HONESTY: this discharges NO BridgeInputs field.
`pronic_large_t` remains LABELLED/undischarged: the orientation
dispatch (aligned + mixed prime-power patterns, ~48 per-base
certificates in design §2; r=2 bases 72/272/992 need aligned only)
is still OWED, and this shard is Lean-unchecked until dispatched.
BHV route is fallback only: `BHVOddLehmerHyp` is repaired
(Q != 0, checked on-ref lane126 GHA 51188284797) but OPEN-PUBLISHED
(unformalized BHV 2001 Thm 1.4); Matveev route likewise LABELLED.
-/

namespace Lane1278Pronic

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB
open GoormaghtighH2PronicUniversal
''')
for n, (fn, num, yc) in defs.items():
    lean.append(f"def {fn} (k : ℕ) : QuadElt := ⟨({num}) / 2, {yc}⟩\n")
lean.append('''def pronicC4 (k : ℕ) : ℤ :=
  root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3

def pronicC8 (k : ℕ) : ℤ :=
  root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5
    - (k : ℤ) ^ 7
''')
for n, (fn, num, yc) in defs.items():
    w_even, w_odd = WIT[n]
    lean.append(f'''
theorem two_mul_{fn}_x (k : ℕ) : 2 * ({fn} k).x = {num} := by
  have hdvd : (2 : ℤ) ∣ ({num}) := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨{w_even}, by push_cast; ring⟩
    · exact ⟨{w_odd}, by push_cast; ring⟩
  dsimp only [{fn}]
  exact Int.mul_ediv_cancel' hdvd

theorem {fn}_y (k : ℕ) : ({fn} k).y = {yc} := rfl
''')
lean.append(f'''
theorem rOf_pronic (k : ℕ) : rOf (k * (k + 1)) = 1 := by
  simp [rOf, Nat.even_mul_succ_self k]

theorem four_mul_sOf_pronic (k : ℕ) :
    4 * sOf (k * (k + 1))
      = {Yl} * (3 * {Yl} - 2) := by
  have heven : Even (k * (k + 1)) := Nat.even_mul_succ_self k
  have hdvd : (4 : ℤ) ∣ ((k * (k + 1) : ℕ) : ℤ)
      * (3 * ((k * (k + 1) : ℕ) : ℤ) - 2) := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨{WIT["sOf"][0]}, by push_cast; ring⟩
    · exact ⟨{WIT["sOf"][1]}, by push_cast; ring⟩
  have h := Int.mul_ediv_cancel' hdvd
  simp only [sOf, if_pos heven]
  push_cast at h ⊢
  exact h

theorem two_mul_root0_pronic (k : ℕ) :
    2 * root0 (k * (k + 1)) = {Yl} + 2 := by
  have heven : Even (k * (k + 1)) := Nat.even_mul_succ_self k
  have hdvd : (2 : ℤ) ∣ ((k * (k + 1) : ℕ) : ℤ) + 2 := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨{WIT["root0"][0]}, by push_cast; ring⟩
    · exact ⟨{WIT["root0"][1]}, by push_cast; ring⟩
  have h := Int.mul_ediv_cancel' hdvd
  simp only [root0, alphaBar, if_pos heven]
  push_cast at h ⊢
  exact h

theorem two_mul_half_pronic (k : ℕ) :
    2 * ((k * (k + 1) / 2 : ℕ) : ℤ) = {Yl} := by
  obtain ⟨m, hm⟩ := Nat.even_mul_succ_self k
  have hdiv : k * (k + 1) / 2 = m := by omega
  rw [hdiv]
  have hmZ : ((k * (k + 1) : ℕ) : ℤ) = (m : ℤ) + (m : ℤ) := by
    rw [hm]; push_cast; ring
  push_cast at hmZ
  linarith

theorem alphaElt_pronic (k : ℕ) :
    alphaElt (k * (k + 1)) = ⟨root0 (k * (k + 1)) - 1, 1⟩ := by
  apply QuadElt.ext <;>
    dsimp only [alphaElt, QuadElt.conj, root0] <;>
    simp only [alphaBar_y, rOf_pronic] <;> ring
''')

# identity lemmas: (name, statement, pre-tactics, hscaled lhs, rhs, LC key)
H = {
    "hPsiX": "have hPsiX := two_mul_pronicPsi_x k",
    "hPhiX": "have hPhiX := two_mul_pronicPhi_x k",
    "hEtaX": "have hEtaX := two_mul_pronicEta0_x k",
    "hPsi0X": "have hPsi0X := two_mul_pronicPsi0_x k",
    "hsOf": "have hsOf := four_mul_sOf_pronic k",
    "hroot": "have hroot := two_mul_root0_pronic k",
    "hhalf": "have hhalf := two_mul_half_pronic k",
}
def pre(*names):
    return "".join(f"  {H[n]}\n" for n in names)

LEMMAS = [
    ("norm_pronicEta0",
     f"QuadElt.norm (rOf (k * (k + 1))) (sOf (k * (k + 1))) (pronicEta0 k)\n      = ({Yl} - 1) * (k : ℤ) ^ 4",
     pre("hEtaX", "hsOf") + "  dsimp only [QuadElt.norm]\n  rw [rOf_pronic, pronicEta0_y]\n",
     "(pronicEta0 k).x ^ 2 + 1 * (pronicEta0 k).x * (1 - (k : ℤ)) + sOf (k * (k + 1)) * (1 - (k : ℤ)) ^ 2",
     f"({Yl} - 1) * (k : ℤ) ^ 4", "norm_eta"),
    ("norm_pronicPsi0",
     f"QuadElt.norm (rOf (k * (k + 1))) (sOf (k * (k + 1))) (pronicPsi0 k)\n      = (k : ℤ) ^ 8",
     pre("hPsi0X", "hsOf") + "  dsimp only [QuadElt.norm]\n  rw [rOf_pronic, pronicPsi0_y]\n",
     "(pronicPsi0 k).x ^ 2 + 1 * (pronicPsi0 k).x * ((k : ℤ) ^ 2 - 1) + sOf (k * (k + 1)) * ((k : ℤ) ^ 2 - 1) ^ 2",
     "(k : ℤ) ^ 8", "norm_psi0"),
    ("mul_pronicPsi_phi_y",
     f"(QuadElt.mul 1 (sOf (k * (k + 1))) (pronicPsi k) (pronicPhi k)).y\n      = {Yl} ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ({Yl} - 1)",
     pre("hPsiX", "hPhiX") + "  dsimp only [QuadElt.mul]\n  rw [pronicPsi_y, pronicPhi_y]\n",
     "(pronicPsi k).x * (-(2 * (k : ℤ) + 1)) + 1 * (pronicPhi k).x + 1 * 1 * (-(2 * (k : ℤ) + 1))",
     f"{Yl} ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ({Yl} - 1)", "mul_psi_phi_y"),
    ("trace_pronicPhi",
     f"2 * (pronicPhi k).x + (pronicPhi k).y\n      = 2 * {Yl} ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ({Yl} - 1)",
     pre("hPhiX") + "  rw [pronicPhi_y]\n",
     "2 * (pronicPhi k).x + (-(2 * (k : ℤ) + 1))",
     f"2 * {Yl} ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ({Yl} - 1)", "trace_phi"),
    ("norm_pronicPhi_form",
     f"(pronicPhi k).x ^ 2 + (pronicPhi k).x * (pronicPhi k).y\n        + sOf (k * (k + 1)) * (pronicPhi k).y ^ 2 = {Yl} ^ 4",
     pre("hPhiX", "hsOf") + "  rw [pronicPhi_y]\n",
     "(pronicPhi k).x ^ 2 + (pronicPhi k).x * (-(2 * (k : ℤ) + 1)) + sOf (k * (k + 1)) * (-(2 * (k : ℤ) + 1)) ^ 2",
     f"{Yl} ^ 4", "norm_phi_form"),
    ("phi_pronicC4_eta0",
     "phi (pronicC4 k) (pronicEta0 k) = (k : ℤ) ^ 4",
     pre("hEtaX", "hroot") + "  dsimp only [phi, pronicC4]\n  rw [pronicEta0_y]\n",
     "(pronicEta0 k).x + (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3) * (1 - (k : ℤ))",
     "(k : ℤ) ^ 4", "phi_c4_eta"),
    ("phi_pronicC8_psi0",
     "phi (pronicC8 k) (pronicPsi0 k) = -(k : ℤ) ^ 9",
     pre("hPsi0X", "hroot") + "  dsimp only [phi, pronicC8]\n  rw [pronicPsi0_y]\n",
     "(pronicPsi0 k).x + (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5 - (k : ℤ) ^ 7) * ((k : ℤ) ^ 2 - 1)",
     "-(k : ℤ) ^ 9", "phi_c8_psi0"),
    ("polyA_pronicC4",
     "polyA (k * (k + 1)) (pronicC4 k) = (k : ℤ) ^ 5 * ((k : ℤ) + 1)",
     pre("hroot", "hsOf") + "  dsimp only [polyA, pronicC4]\n  rw [rOf_pronic]\n",
     "(root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3) ^ 2 - 1 * (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3) + sOf (k * (k + 1))",
     "(k : ℤ) ^ 5 * ((k : ℤ) + 1)", "polyA_c4"),
    ("polyA_pronicC8",
     "polyA (k * (k + 1)) (pronicC8 k)\n      = (k : ℤ) ^ 8 * ((k : ℤ) ^ 6 + 2 * (k : ℤ) ^ 4 + 3 * (k : ℤ) ^ 2 + (k : ℤ) + 1)",
     pre("hroot", "hsOf") + "  dsimp only [polyA, pronicC8]\n  rw [rOf_pronic]\n",
     "(root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5 - (k : ℤ) ^ 7) ^ 2 - 1 * (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5 - (k : ℤ) ^ 7) + sOf (k * (k + 1))",
     "(k : ℤ) ^ 8 * ((k : ℤ) ^ 6 + 2 * (k : ℤ) ^ 4 + 3 * (k : ℤ) ^ 2 + (k : ℤ) + 1)",
     "polyA_c8"),
    ("phi_half_pronicEta0",
     f"phi ((k * (k + 1) / 2 : ℕ) : ℤ) (pronicEta0 k) = {Yl} - 1",
     pre("hEtaX", "hhalf") + "  dsimp only [phi]\n  rw [pronicEta0_y]\n",
     "(pronicEta0 k).x + ((k * (k + 1) / 2 : ℕ) : ℤ) * (1 - (k : ℤ))",
     f"{Yl} - 1", "phi_half_eta"),
]
for name, stmt, pretac, lhs, rhs, key in LEMMAS:
    lean.append(f"\ntheorem {name} (k : ℕ) :\n    {stmt} := by\n"
                + pretac + scaled(key, lhs, rhs))

lean.append(f'''
theorem smul_pronicPsi_eq (k : ℕ) :
    QuadElt.smul ((k : ℤ) ^ 2) (pronicPsi k)
      = QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicEta0 k)
          (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
            (alphaElt (k * (k + 1))) 1) := by
{pre("hPsiX", "hEtaX", "hroot", "hsOf")}  rw [rOf_pronic, alphaElt_pronic]
  apply QuadElt.ext
  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicEta0_y]
{scaled("smul_psi_x", "(k : ℤ) ^ 2 * (pronicPsi k).x", "(pronicEta0 k).x * (root0 (k * (k + 1)) - 1) - sOf (k * (k + 1)) * (1 - (k : ℤ)) * 1", indent="    ")}  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicPsi_y, pronicEta0_y]
{scaled("smul_psi_y", "(k : ℤ) ^ 2 * 1", "(pronicEta0 k).x * 1 + (1 - (k : ℤ)) * (root0 (k * (k + 1)) - 1) + 1 * (1 - (k : ℤ)) * 1", indent="    ")}
theorem smul_pronicPhi_eq (k : ℕ) :
    QuadElt.smul ((k : ℤ) ^ 4) (pronicPhi k)
      = QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPsi0 k)
          (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
            (alphaElt (k * (k + 1))) 2) := by
{pre("hPhiX", "hPsi0X", "hroot", "hsOf")}  rw [rOf_pronic, alphaElt_pronic]
  apply QuadElt.ext
  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicPsi0_y]
{scaled("smul_phi_x", "(k : ℤ) ^ 4 * (pronicPhi k).x", "(pronicPsi0 k).x * ((root0 (k * (k + 1)) - 1) * (root0 (k * (k + 1)) - 1) - sOf (k * (k + 1)) * 1 * 1) - sOf (k * (k + 1)) * ((k : ℤ) ^ 2 - 1) * ((root0 (k * (k + 1)) - 1) * 1 + 1 * (root0 (k * (k + 1)) - 1) + 1 * 1 * 1)", indent="    ")}  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicPhi_y, pronicPsi0_y]
{scaled("smul_phi_y", "(k : ℤ) ^ 4 * (-(2 * (k : ℤ) + 1))", "(pronicPsi0 k).x * ((root0 (k * (k + 1)) - 1) * 1 + 1 * (root0 (k * (k + 1)) - 1) + 1 * 1 * 1) + ((k : ℤ) ^ 2 - 1) * ((root0 (k * (k + 1)) - 1) * (root0 (k * (k + 1)) - 1) - sOf (k * (k + 1)) * 1 * 1) + 1 * ((k : ℤ) ^ 2 - 1) * ((root0 (k * (k + 1)) - 1) * 1 + 1 * (root0 (k * (k + 1)) - 1) + 1 * 1 * 1)", indent="    ")}
''')

lean.append(f'''
/-- Reproved here (private in h2_trackB_engine): hR collapse input. -/
theorem dvd_phi_half_gammaElt_pronic {{k x : ℕ}} :
    ((k * (k + 1) : ℕ) : ℤ) - 1
      ∣ phi ((k * (k + 1) / 2 : ℕ) : ℤ) (gammaElt (k * (k + 1)) x) := by
  obtain ⟨m, hm⟩ := Nat.even_mul_succ_self k
  rw [hm]
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have htr := trace_gammaElt (m + m) x
  have hy := gammaElt_y (m + m) x
  rw [hr] at htr
  dsimp only [QuadElt.trace] at htr
  rw [hy] at htr
  refine ⟨(x : ℤ) + 1, ?_⟩
  have hhalf : (m + m) / 2 = m := by omega
  rw [hhalf]
  dsimp only [phi]
  rw [hy]
  push_cast at htr ⊢
  linarith

/-- Orientation-conditioned pronic kill. LABELLED inputs are exactly
hA/hB (k-split orientation at Hensel roots CA0/CB0); every other
collapse input is discharged above. Orientation dispatch over
prime-power patterns is OWED (design §2), so this does not discharge
`pronic_large_t`. No BHV, no Matveev. -/
theorem pronic_no_sol_of_orientation {{k x ℓ p : ℕ}} (hk : 2 ≤ k)
    (hp : Nat.Prime p) (hpdvd : p ∣ 2 * k + 1)
    (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1) (hℓ : 1 ≤ ℓ)
    (hsol : ({Yl} - 1) * (2 * (x : ℤ) + 1) ^ 2
        + (3 * {Yl} + 1) = 4 * {Yl} ^ (2 * (2 * ℓ + 1)))
    {{CA0 CB0 : ℤ}}
    (hCA0_poly : (k : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ polyA (k * (k + 1)) CA0)
    (hCA0_congr : (k : ℤ) ∣ CA0 - root0 (k * (k + 1)))
    (hCB0_poly : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ polyA (k * (k + 1)) CB0)
    (hCB0_congr : ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1)))
    (hA : (k : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi CA0 (gammaElt (k * (k + 1)) x))
    (hB : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi (conjRoot (k * (k + 1)) CB0) (gammaElt (k * (k + 1)) x)) :
    False := by
  have hy3 : 3 ≤ k * (k + 1) := by
    have h : 2 * 3 ≤ k * (k + 1) := Nat.mul_le_mul hk (by omega)
    omega
  have hcop : Nat.Coprime k (k + 1) := by
    obtain ⟨a, ha⟩ := Nat.gcd_dvd_left k (k + 1)
    obtain ⟨b, hb⟩ := Nat.gcd_dvd_right k (k + 1)
    have hg : (Nat.gcd k (k + 1) : ℤ) ∣ 1 := by
      refine ⟨(b : ℤ) - (a : ℤ), ?_⟩
      have ha' : (k : ℤ) = (Nat.gcd k (k + 1) : ℤ) * (a : ℤ) := by
        exact_mod_cast ha
      have hb' : ((k + 1 : ℕ) : ℤ)
          = (Nat.gcd k (k + 1) : ℤ) * (b : ℤ) := by
        exact_mod_cast hb
      push_cast at hb'
      linear_combination hb' - ha'
    exact Nat.eq_one_of_dvd_one (Int.natCast_dvd_natCast.mp hg)
  have hN := norm_gammaElt_h2 (y := k * (k + 1)) (x := x)
    (t := 2 * ℓ + 1) (by push_cast; exact hsol)
  obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core
    (y := k * (k + 1)) (t := 2 * ℓ + 1) (A := k) (B := k + 1)
    (m := 1) (ℓ := ℓ)
    hy3 (Nat.even_mul_succ_self k) rfl hcop (by omega) (by ring)
    (γ := gammaElt (k * (k + 1)) x) (η0 := pronicEta0 k)
    (ψ0 := pronicPsi0 k) (Ψ := pronicPsi k) (Φ := pronicPhi k)
    (CA0 := CA0) (CB0 := CB0) (C4m := pronicC4 k) (C8m := pronicC8 k)
    hN dvd_phi_half_gammaElt_pronic hCA0_poly hCA0_congr
    hCB0_poly hCB0_congr hA hB
    ⟨(k : ℤ) * ((k : ℤ) + 1), by rw [polyA_pronicC4]; ring⟩
    ⟨-((k : ℤ) + (k : ℤ) ^ 2), by dsimp only [pronicC4]; ring⟩
    (norm_pronicEta0 k)
    ⟨1, by rw [phi_half_pronicEta0]; push_cast; ring⟩
    ⟨1, by rw [phi_pronicC4_eta0]; ring⟩
    ⟨(k : ℤ) ^ 6 + 2 * (k : ℤ) ^ 4 + 3 * (k : ℤ) ^ 2 + (k : ℤ) + 1,
      by rw [polyA_pronicC8]⟩
    ⟨-((k : ℤ) + (k : ℤ) ^ 2 + (k : ℤ) ^ 4 + (k : ℤ) ^ 6),
      by dsimp only [pronicC8]; ring⟩
    (norm_pronicPsi0 k)
    ⟨-(k : ℤ), by rw [phi_pronicC8_psi0]; ring⟩
    (smul_pronicPsi_eq k) (smul_pronicPhi_eq k)
  have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := units hy3 ζ hζN
  have hy_pm : (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = 1
      ∨ (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = -1 := by
    rcases hunit with rfl | rfl
    · rw [QuadElt.mul_one_left] at hγ_eq
      left
      rw [← hγ_eq]
      exact gammaElt_y _ _
    · right
      have hneg : (gammaElt (k * (k + 1)) x).y
          = -(QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
              (pronicPsi k)
              (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
                (pronicPhi k) ℓ)).y := by
        rw [hγ_eq]; dsimp only [QuadElt.mul]; ring
      rw [gammaElt_y] at hneg
      omega
  rw [rOf_pronic] at hy_pm
  have hne := h2_pronic_quadElt_non_wieferich hk hp hpdvd hnw hℓ
    (Ψ := pronicPsi k) (Φ := pronicPhi k) (s := sOf (k * (k + 1)))
    (pronicPsi_y k) (mul_pronicPsi_phi_y k) (trace_pronicPhi k)
    (norm_pronicPhi_form k)
  rcases hy_pm with h1 | hm1
  · exact hne.1 h1
  · exact hne.2 hm1

/-- Same kill with Hensel roots supplied internally (`hensel_lift`);
labelled input is now pure orientation divisibility at every
Hensel root. Still conditional: dispatch owed, see above. -/
theorem pronic_no_sol_of_orientation_mem {{k x ℓ p : ℕ}} (hk : 2 ≤ k)
    (hp : Nat.Prime p) (hpdvd : p ∣ 2 * k + 1)
    (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1) (hℓ : 1 ≤ ℓ)
    (hsol : ({Yl} - 1) * (2 * (x : ℤ) + 1) ^ 2
        + (3 * {Yl} + 1) = 4 * {Yl} ^ (2 * (2 * ℓ + 1)))
    (hA : ∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CA0 (gammaElt (k * (k + 1)) x))
    (hB : ∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CB0)
            (gammaElt (k * (k + 1)) x)) :
    False := by
  obtain ⟨CA0, hCAp, hCAc⟩ := hensel_lift (a := k * (k + 1)) (d := k)
    ⟨k + 1, rfl⟩ (2 * (2 * ℓ + 1))
  obtain ⟨CB0, hCBp, hCBc⟩ := hensel_lift (a := k * (k + 1))
    (d := k + 1) ⟨k, by ring⟩ (2 * (2 * ℓ + 1))
  exact pronic_no_sol_of_orientation hk hp hpdvd hnw hℓ hsol
    hCAp hCAc hCBp hCBc (hA CA0 hCAp hCAc) (hB CB0 hCBp hCBc)

#print axioms phi_pronicC4_eta0
#print axioms phi_pronicC8_psi0
#print axioms smul_pronicPsi_eq
#print axioms smul_pronicPhi_eq
#print axioms pronic_no_sol_of_orientation
#print axioms pronic_no_sol_of_orientation_mem

end Lane1278Pronic
''')
out = ROOT / "drafts" / "lane127_8_pronic.lean"
out.write_text("".join(lean))
print("lean_emitted=", out, "bytes=", out.stat().st_size)
check("lean_no_sorry", "sorry" not in out.read_text()
      and "native_decide" not in out.read_text())
check("lean_axioms_prints_6", out.read_text().count("#print axioms") == 6)


if fails:
    print("FAIL", fails)
    sys.exit(1)
print("mirror_symbolic=1 witnesses=1 coeffs=1 names=1")
print("RESULT lane127_8_pronic mirror EXIT:0 (Lean shard emitted, unchecked)")
