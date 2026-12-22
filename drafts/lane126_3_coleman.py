#!/usr/bin/env python3
"""lane126-3 Coleman fusion: harvest C13 gate slot 51187575726 and
execute the next promotion-gate step: the L2 basis-factor audit at
C13 (template coleman_promotion_template.md section 3: audited at
t8 only, owed at every other curve; precompute weighted/inverse
shadows first, then code lookup decides, fourth residue = STOP).
Exact finite arithmetic only; no repo code executed (generator read
as text), no local Lean, no commit. L2 mathematical identification
(Sage basis pin X^i dX/(2V)) stays a label: this audit proves the
factor is folded exactly once in the pinned generator and that the
plain-dot convention is the one the pinned export satisfies, with
double/inverse folds discriminated at certified precision mod 3^8.
promotions=0 regardless. RESULT+EXIT always."""
import hashlib, json, os, re
from fractions import Fraction
HERE = os.path.dirname(os.path.abspath(__file__))
def sha(p): return hashlib.sha256(open(os.path.join(HERE, p), 'rb').read()).hexdigest()
PINS = {
 "coleman_t13_p3_logD0_export.json":
   "8dd9c0dd89c105e6631362226f6dc0e52259fb456ee73dc93c1b3902a7e7059f",
 "sage_logD0_t13.py":
   "7535bb0cac49bf8589446c621ac61b49a3e50ba44193bf393bf813116609e652",
 "lane124_coleman_gate.lean":
   "70b1f6cac839df02cbe6a482fde25f5d5052021655f0c2ef46e730c9c798b29e",
 "lane126_3_coleman_slot51187575726.log":
   "31cc643c75787bdbbc850e87ec1b95c031496cda0674a653e5f6dd9bef83450b",
}
CHECKS, MUTS = {}, {}
def chk(n, ok): CHECKS[n] = bool(ok); return bool(ok)
def mut(n, ok): MUTS[n] = bool(ok); return bool(ok)

def main():
    for fn, s in PINS.items(): chk("pin_" + fn, sha(fn) == s)

    # ---- 1. Harvest C13 gate slot 51187575726 (dedupe: no redispatch)
    slot = open(os.path.join(
        HERE, "lane126_3_coleman_slot51187575726.log")).read()
    chk("slot_target_head_exit",
        "kind: lean" in slot
        and "target: drafts/lane124_coleman_gate.lean" in slot
        and "head: a59798d43f4f14b96cde73244157d0b06932255a" in slot
        and "\nEXIT:0" in slot and "elapsed_seconds: 1" in slot)
    chk("slot_no_result_line_lean_kind", "RESULT" not in slot)
    ax = re.findall(
        r"'([^']+)' (?:does not depend on any axioms|"
        r"depends on axioms: \[([^\]]*)\])", slot)
    chk("slot_axioms_4_standard_sorryAx0",
        len(ax) == 4 and "sorryAx" not in slot and all(
            set(a[1].replace(" ", "").split(",")) <=
            {"propext", "Classical.choice", "Quot.sound", ""}
            for a in ax))
    chk("slot_axiom_split_2none_1propext_1standard3",
        [a[1] for a in ax] == ["", "", "propext",
                               "propext, Classical.choice, Quot.sound"]
        and [a[0].rsplit(".", 1)[-1] for a in ax] ==
        ["ortho_gate_mod_3pow10_reps", "cond2_c13_finite",
         "c13FusedCert_of_labels", "no_slice_point13_of_labels"])

    # ---- 2. Precompute L2 shadows BEFORE code lookup (template rule)
    c = json.load(open(os.path.join(
        HERE, "coleman_t13_p3_logD0_export.json")))
    mod, mod8 = 3**10, 3**8
    L = c["log_matrix_mod"][0]; ker = c["annihilator_rows_mod"]
    gate = c["gate_row"]["coeffs_mod"]
    chk("shape_t13_g12_nbasis24_prec10",
        (c["t"], c["genus"], c["nbasis"], c["prec"]) == (13, 12, 24, 10)
        and len(L) == 24 and len(ker) == 23)
    chk("gate_e0_plus_c_e23", gate == [1] + [0]*22 + [19476]
        and gate in ker)
    f = [Fraction(2) * Fraction(4)**(i + 1 - 13) for i in range(24)]
    fm = [fr.numerator * pow(fr.denominator, -1, mod) % mod for fr in f]
    chk("factor_endpoints_units",
        f[0] == Fraction(1, 8388608) and f[11] == Fraction(1, 2)
        and f[12] == 2 and f[23] == 8388608
        and all(fr.numerator % 3 and fr.denominator % 3 for fr in f)
        and f[23] / f[0] == 4**23)
    # derivation arithmetic: y=4X, W=4^13 V, omega_i=y^i dy/W
    #   = 4^(i+1-13) X^i dX/V = 2*4^(i+1-13) * (X^i dX/(2V));
    # Sage-basis pin X^i dX/(2V) itself remains labelled (template).
    chk("factor_derivation_exponents",
        all(f[i] == 2 * Fraction(4)**(i + 1 - 13) for i in range(24)))
    plain = 19476
    dbl = plain * fm[0] * pow(fm[23], -1, mod) % mod
    inv = plain * fm[23] * pow(fm[0], -1, mod) % mod
    chk("shadows_plain_double_inverse",
        (plain, dbl, inv) == (19476, 29385, 27630))
    chk("shadows_distinct_mod_3pow8_certified",
        len({plain % mod8, dbl % mod8, inv % mod8}) == 3
        and (plain % mod8, dbl % mod8, inv % mod8) == (6354, 3141, 1386))
    chk("plain_dot_gate_zero_exact_reps",
        L[0] + plain * L[23] == 760 * mod)
    chk("double_inverse_plain_dots_nonzero",
        (L[0] + dbl * L[23]) % mod == 37422
        and (L[0] + inv * L[23]) % mod == 9234)
    chk("double_inverse_weighted_dots_zero",
        (fm[0]*L[0] + dbl*fm[23]*L[23]) % mod == 0
        and (pow(fm[0], -1, mod)*L[0]
             + inv*pow(fm[23], -1, mod)*L[23]) % mod == 0)
    def dots(mult):
        return [sum(r[i]*mult[i]*L[i] for i in range(24)) % mod
                for r in ker]
    chk("kernel_plain_dots_23of23_zero", dots([1]*24) == [0]*23)
    chk("kernel_double_dots_0of23_zero",
        all(d != 0 for d in dots(fm)))
    chk("kernel_inverse_dots_0of23_zero",
        all(d != 0 for d in dots([pow(x, -1, mod) for x in fm])))
    chk("scaling_minus2_shadow_only_mod_3pow8",
        c["log_scaling_exponents"] == [-2] and plain % mod8 == 6354)
    chk("pivot_L23_true_unit", L[23] == 2304 and 2304 // 9 == 256
        and 256 % 3 != 0 and c["log_valuations"][0][23] == 0)
    chk("gate_A2_unit", c["gate_row"]["A_hol_mod3"] == 1
        and sum(gate[j]*2**j for j in range(12)) % 3 == 1)

    # ---- 3. Code lookup decides (generator read as text, not run)
    src = open(os.path.join(HERE, "sage_logD0_t13.py")).read()
    chk("code_factor_def_formula",
        "def omega_factor(t, i):\n    return Fraction(2) * "
        "Fraction(4) ** (i + 1 - t)" in src)
    # 4 mentions: def, self-test unit assert, numerator, denominator.
    # The row construction is the only application to log data, and
    # numerator/denominator reconstruct the single factor value.
    chk("code_factor_mentions_4", src.count("omega_factor") == 4)
    chk("code_factor_folded_once_in_row",
        "row = [K(omega_factor(t, i).numerator)\n"
        "           / K(omega_factor(t, i).denominator) * raw[i] / 2"
        in src)
    chk("code_selftest_mention_is_unit_assert_only",
        "fr = omega_factor(t, i)\n"
        "            assert fr.numerator % 3 and fr.denominator % 3"
        in src)
    chk("code_kernel_plain_right_kernel",
        "M = Matrix(K, 1, nbasis, log_row)" in src
        and "for vec in M.right_kernel().basis():" in src)
    chk("code_ortho_plain_dot",
        "sum(r_[i] * log_mod[i] for i in range(nbasis)) % mod == 0"
        in src)
    chk("code_basis_string_matches_factor",
        c["basis"] == "omega_i=y^i dy/W i=0..2g-1; "
                      "factor 2*4^(i+1-t)"
        and '"basis": "omega_i=y^i dy/W i=0..2g-1; '
            'factor 2*4^(i+1-t)"' in src)
    chk("code_no_second_factor_application",
        src.count("raw[i]") == 1 and "basis_factor" not in src)
    # Verdict: export satisfies plain convention, generator folds
    # once => L2 finite/code audit PASS at C13. No fourth residue.
    chk("L2_audit_verdict_plain_once",
        CHECKS["kernel_plain_dots_23of23_zero"]
        and CHECKS["code_factor_folded_once_in_row"]
        and CHECKS["shadows_distinct_mod_3pow8_certified"])

    # ---- 4. Mutations (predicate level, all must kill)
    mut("shadow_plus1", (L[0] + (plain+1)*L[23]) % mod == 2304)
    mut("double_shadow_as_plain_fails",
        (L[0] + dbl*L[23]) % mod != 0)
    mut("inverse_shadow_as_plain_fails",
        (L[0] + inv*L[23]) % mod != 0)
    # identity, not a mutation: common factor-2 error cancels in c
    chk("common_factor2_cancels_in_shadow",
        plain * (2*fm[0] % mod) * pow(2*fm[23] % mod, -1, mod)
        % mod == dbl)  # ratio f0/f23 unchanged by common scale
    per_index = [fm[i] * pow(4, i, mod) % mod for i in range(24)]
    mut("per_index_discrepancy_would_move_shadow",
        plain * per_index[0] * pow(per_index[23], -1, mod) % mod
        != plain)
    mut("gate_e0_to_3_fails_A2_and_dot",
        (3 + plain*L[23]) % mod != 0)
    mut("mod_3pow10_shadow_overclaim",
        plain % mod != plain % mod8 and c["log_scaling_exponents"]
        == [-2])

    # ---- 5. Emit Lean shard (UNCHECKED; dispatch after commit)
    def lst(v): return "[" + ", ".join(str(x) for x in v) + "]"
    def lst2(v):
        return "[" + ",\n    ".join(lst(r) for r in v) + "]"
    lean = f'''/-
  lane126-3 C13 Coleman L2 basis-factor audit finite shard.
  GENERATED by drafts/lane126_3_coleman.py; do not hand-edit.
  UNCHECKED staging: GHA slot owed after coordinator commit.
  Certifies finite shadows only: plain-dot convention is the one
  the pinned C13 export satisfies; double-fold shadow 29385 and
  inverse-fold shadow 27630 fail the plain dot and are distinct
  from plain 19476 already mod 3^8 (6354 vs 3141 vs 1386), the
  certified shadow precision (scaling exponent -2; never quote
  the lift shadow mod 3^10). Generator code audit (factor folded
  exactly once) and the Sage-basis pin are in the .md, not here.
  Labels whole: L1/L2-identification/L3/S1a(GRH+[269])/S1b/S1c/
  shape; logD5 Route B blocked (Sage disc); promotions=0,
  true_ann=0, closes=0, C13 not closed, H2 open.
-/

namespace Lane1263ColemanL2

def logRow13 : List Int := {lst(L)}
def factorMod13 : List Int := {lst(fm)}
def kernelRows13 : List (List Int) := {lst2(ker)}

def dotMod (a b : List Int) : Int :=
  ((a.zip b).foldl (fun s p => s + p.1 * p.2) 0) % 59049

theorem plain_shadow_dot : (4536 + 19476 * 2304) % 59049 = 0 := by
  decide +kernel
theorem double_shadow_plain_dot_fails :
    (4536 + 29385 * 2304) % 59049 = 37422 := by decide +kernel
theorem inverse_shadow_plain_dot_fails :
    (4536 + 27630 * 2304) % 59049 = 9234 := by decide +kernel
theorem shadows_distinct_mod_3pow8 :
    19476 % 6561 = 6354 ∧ 29385 % 6561 = 3141
      ∧ 27630 % 6561 = 1386 := by decide +kernel
theorem kernel_plain_dots_zero :
    kernelRows13.map (fun r => dotMod r logRow13)
      = List.replicate 23 0 := by decide +kernel
theorem kernel_double_dots_nonzero :
    (kernelRows13.map (fun r =>
      dotMod r ((factorMod13.zip logRow13).map
        (fun p => p.1 * p.2)))).all (fun d => d != 0) = true := by
  decide +kernel
theorem shadow_plus1_mutation :
    (4536 + 19477 * 2304) % 59049 = 2304 := by decide +kernel
theorem pivot_true_unit : ¬ 3 ∣ (256 : Int) := by decide +kernel

#print axioms plain_shadow_dot
#print axioms double_shadow_plain_dot_fails
#print axioms inverse_shadow_plain_dot_fails
#print axioms shadows_distinct_mod_3pow8
#print axioms kernel_plain_dots_zero
#print axioms kernel_double_dots_nonzero
#print axioms shadow_plus1_mutation
#print axioms pivot_true_unit

end Lane1263ColemanL2
'''
    out = os.path.join(HERE, "lane126_3_coleman.lean")
    open(out, "w").write(lean)
    chk("lean_shard_hygiene",
        "sorry" not in lean and "admit" not in lean
        and lean.count("#print axioms") == 8
        and "import" not in lean)
    lean_sha = hashlib.sha256(lean.encode()).hexdigest()

    ok = all(CHECKS.values()) and all(MUTS.values())
    for n, v in CHECKS.items(): print(("PASS " if v else "FAIL ") + n)
    for n, v in MUTS.items(): print(("MUT-KILLED " if v else "MUT-SURVIVED ") + n)
    print(f"RESULT lane126_3_coleman slot=51187575726_EXIT0_"
          f"axioms4_standard_sorryAx0_noRESULT gate=c13_routeA "
          f"L2_audit_c13=PASS_finite_code shadows=19476_29385_27630 "
          f"mod3pow8=6354_3141_1386 kernel_plain=23of23 "
          f"kernel_double=0of23 kernel_inverse=0of23 "
          f"factor_folded_once=1 sage_basis_pin=LABELLED "
          f"checks={sum(CHECKS.values())}/{len(CHECKS)} "
          f"mutations={sum(MUTS.values())}/{len(MUTS)} "
          f"lean_shard=UNCHECKED_sha{lean_sha[:8]} "
          f"logD5=blocked_sage_disc promotions=0 true_ann=0 closes=0")
    print("EXIT:0" if ok else "EXIT:1")
    return 0 if ok else 1

if __name__ == "__main__":
    raise SystemExit(main())
