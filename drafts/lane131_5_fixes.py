#!/usr/bin/env python3
"""lane131_5 DEFECT FIXES: reproduce + patch (in-memory) four defect groups.

(a) lane129_3_delta EXIT:1 (GHA 51203996586, lane130_2 harvest):
    :166 unsolved, :209/:211 synthInstanceFailed, :243 unknown constant.
(b) lane127_8_pronic dependency defect: dispatch card repo_deps omitted
    small_bases_3_4_7 (qadic_aligned_jay imports it; h2_trackB_ruleB
    imports qadic) -> deps-stage failure 51192373520; plus the shard
    itself failing as a dep (51204053167): rw pattern-not-found at
    :147/:158/:169/:255/:276, unsolved :339/:342, no-goals :364.
(c) gamma exp_one_gt_d9 decimal-literal defect at
    lane126_2_delta.lean:143 and lane127_2_delta.lean:5083
    (same defect fixed in lane128_5/lane128_3 by lane130_3).

Writes ONLY drafts/lane131_5_fixes.patch. Does not edit any other
lane's files; coordinator applies the patch. No Lean run here.
"""
import difflib
import subprocess
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
checks = []


def check(name, cond):
    checks.append((name, bool(cond)))
    assert cond, name
    print(f"ok {name}")


def read(rel):
    return (ROOT / rel).read_text()


# (file, old, new, label); every anchor must occur exactly once.
EDITS = []


def edit(rel, old, new, label):
    EDITS.append((rel, old, new, label))


# ---------- (a) lane129_3_delta.lean ----------
F = "drafts/lane129_3_delta.lean"
src = read(F)
# Defect reproduction (static): integral notation present, Lebesgue
# import absent (MeasureSpace R instance for the mu autoparam),
# sum_gC13_sq proof ends after rw, fPole name DOES exist at :207
# (so :243 unknown-constant is a cascade of :209/:211, not a typo).
check("a_defect_integral_notation", "∫ x in Set.Ioi (0 : ℝ)" in src)
check("a_defect_no_lebesgue_import", "Lebesgue" not in src)
check("a_defect_sum_sq_no_norm_num",
      "theorem sum_gC13_sq : (∑ i : Fin 195, gC13 i) ^ 2 = 72505225 := by\n  rw [sum_gC13]\n" in src)
check("a_243_name_exists_in_source",
      "theorem fPole_c13_of_integral_eq" in src
      and "#print axioms Lane129DeltaC13.fPole_c13_of_integral_eq" in src)
check("a_exact_8515_sq", 8515 ** 2 == 72505225)
# sorryAx in fStep_eq_affine_on_piece / fStep_eq_zero_of_ge (harvest):
# unfold+simp-only over let-bound fStep, and rw of autocorr_eq_zero
# inside folded fRat (lane130_6 diagnosis). Replace both proofs with
# the show-form (defeq let-unfolding) used in lane130_6 shards.
check("a_defect_affine_unfold_simp",
      "  unfold fStep\n  simp only [max_eq_right hx0, hfloor]\n" in src)
check("a_defect_tail_folded_rw",
      "  rw [autocorr_eq_zero_of_le M g hkM,\n" in src)

edit(F,
     "import Mathlib.MeasureTheory.Integral.Bochner.Set\n",
     "import Mathlib.MeasureTheory.Integral.Bochner.Set\n"
     "import Mathlib.MeasureTheory.Measure.Lebesgue.Basic\n",
     "a1 Lebesgue import (MeasureSpace R for integral mu, :209/:211)")
edit(F,
     "  unfold fStep\n  simp only [max_eq_right hx0, hfloor]\n",
     "  show (1 - (max 0 x / (h : ℝ)\n"
     "        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))\n"
     "      * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)\n"
     "    + (max 0 x / (h : ℝ)\n"
     "        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))\n"
     "      * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)\n"
     "    = _\n"
     "  rw [max_eq_right hx0, hfloor]\n",
     "a2 affine show-form proof")
edit(F,
     "  set t : ℝ := x / (h : ℝ) with ht\n"
     "  have htM : (M : ℝ) ≤ t := by\n"
     "    rw [ht, le_div_iff₀ hhR]\n"
     "    calc (M : ℝ) * (h : ℝ) ≤ x := hx\n"
     "  have hkM : M ≤ Nat.floor t := Nat.le_floor htM\n"
     "  unfold fStep\n"
     "  simp only [max_eq_right hx0]\n"
     "  rw [autocorr_eq_zero_of_le M g hkM,\n"
     "    autocorr_eq_zero_of_le M g (le_trans hkM (Nat.le_succ _))]\n"
     "  simp [fRat]\n",
     "  have htM : (M : ℝ) ≤ x / (h : ℝ) := by\n"
     "    rw [le_div_iff₀ hhR]\n"
     "    exact hx\n"
     "  have hkM : M ≤ Nat.floor (x / (h : ℝ)) := Nat.le_floor htM\n"
     "  have hf1 : fRat M g (Nat.floor (x / (h : ℝ))) = 0 := by\n"
     "    unfold fRat\n"
     "    rw [autocorr_eq_zero_of_le M g hkM]\n"
     "    simp\n"
     "  have hf2 : fRat M g (Nat.floor (x / (h : ℝ)) + 1) = 0 := by\n"
     "    unfold fRat\n"
     "    rw [autocorr_eq_zero_of_le M g\n"
     "      (le_trans hkM (Nat.le_succ _))]\n"
     "    simp\n"
     "  show (1 - (max 0 x / (h : ℝ)\n"
     "        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))\n"
     "      * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)\n"
     "    + (max 0 x / (h : ℝ)\n"
     "        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))\n"
     "      * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)\n"
     "    = 0\n"
     "  rw [max_eq_right hx0, hf1, hf2]\n"
     "  simp\n",
     "a3 tail fRat=0 first, then rw (lane130_6 assembly form)")
edit(F,
     "theorem sum_gC13_sq : (∑ i : Fin 195, gC13 i) ^ 2 = 72505225 := by\n  rw [sum_gC13]\n",
     "theorem sum_gC13_sq : (∑ i : Fin 195, gC13 i) ^ 2 = 72505225 := by\n  rw [sum_gC13]\n  norm_num\n",
     "a4 sum_gC13_sq close 8515^2=72505225 (:166)")

# ---------- (b) lane127_8_pronic ----------
F = "drafts/lane127_8_pronic.lean"
src = read(F)
lines = src.splitlines()
for ln in (147, 158, 169, 255, 276, 339, 342, 364):
    print(f"  lane127_8:{ln}: {lines[ln-1].strip()}")
check("b_defect_rw_before_dsimp_norm_eta",
      "  rw [rOf_pronic, pronicEta0_y]\n  dsimp only [QuadElt.norm]\n" in src)
check("b_defect_rw_before_dsimp_norm_psi0",
      "  rw [rOf_pronic, pronicPsi0_y]\n  dsimp only [QuadElt.norm]\n" in src)
check("b_defect_rw_before_dsimp_mul",
      "  rw [pronicPsi_y, pronicPhi_y]\n  dsimp only [QuadElt.mul]\n" in src)
check("b_defect_smul_y_folded",
      "rw [rOf_pronic, alphaElt_pronic, pronicPsi_y, pronicEta0_y]" in src
      and "rw [rOf_pronic, alphaElt_pronic, pronicPhi_y, pronicPsi0_y]" in src)
check("b_defect_gcd_rw_rewrites_rhs",
      "        rw [ha]; push_cast; ring\n" in src
      and "        rw [hb]; push_cast; ring\n" in src)
check("b_defect_no_goals_ring", "by rw [polyA_pronicC8]; ring⟩" in src)
# Root cause of rw failures: goal contains folded (pronicX k) inside
# QuadElt.norm/mul/smul, so pattern (pronicX k).y is absent until
# dsimp exposes projections. Fix = dsimp first, then rw _y; in smul
# bullets rw only the _y whose projection occurs in that component.
edit(F, "  rw [rOf_pronic, pronicEta0_y]\n  dsimp only [QuadElt.norm]\n",
     "  dsimp only [QuadElt.norm]\n  rw [rOf_pronic, pronicEta0_y]\n",
     "b1 norm_pronicEta0 dsimp-before-rw (:147)")
edit(F, "  rw [rOf_pronic, pronicPsi0_y]\n  dsimp only [QuadElt.norm]\n",
     "  dsimp only [QuadElt.norm]\n  rw [rOf_pronic, pronicPsi0_y]\n",
     "b2 norm_pronicPsi0 dsimp-before-rw (:158)")
edit(F, "  rw [pronicPsi_y, pronicPhi_y]\n  dsimp only [QuadElt.mul]\n",
     "  dsimp only [QuadElt.mul]\n  rw [pronicPsi_y, pronicPhi_y]\n",
     "b3 mul_pronicPsi_phi_y dsimp-before-rw (:169)")
edit(F,
     "  rw [rOf_pronic, alphaElt_pronic, pronicPsi_y, pronicEta0_y]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n",
     "  rw [rOf_pronic, alphaElt_pronic]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "    rw [pronicEta0_y]\n",
     "b4 smul_pronicPsi_eq x-comp _y after dsimp (:255)")
# y-component of smul_pronicPsi_eq: anchor on its hscaled statement.
edit(F,
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "  have hscaled : (2 : ℤ) * ((k : ℤ) ^ 2 * 1)",
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "    rw [pronicPsi_y, pronicEta0_y]\n"
     "  have hscaled : (2 : ℤ) * ((k : ℤ) ^ 2 * 1)",
     "b5 smul_pronicPsi_eq y-comp _y after dsimp")
edit(F,
     "  rw [rOf_pronic, alphaElt_pronic, pronicPhi_y, pronicPsi0_y]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n",
     "  rw [rOf_pronic, alphaElt_pronic]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "    rw [pronicPsi0_y]\n",
     "b6 smul_pronicPhi_eq x-comp _y after dsimp (:276)")
edit(F,
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "  have hscaled : (4 : ℤ) * ((k : ℤ) ^ 4 * (-(2 * (k : ℤ) + 1)))",
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "    rw [pronicPhi_y, pronicPsi0_y]\n"
     "  have hscaled : (4 : ℤ) * ((k : ℤ) ^ 4 * (-(2 * (k : ℤ) + 1)))",
     "b7 smul_pronicPhi_eq y-comp _y after dsimp")
# hcop: rw [ha] rewrites k inside Nat.gcd k (k+1) on the RHS too.
edit(F, "        rw [ha]; push_cast; ring\n",
     "        exact_mod_cast ha\n", "b8 ha' exact_mod_cast (:339)")
edit(F, "        rw [hb]; push_cast; ring\n",
     "        exact_mod_cast hb\n", "b9 hb' exact_mod_cast (:342)")
# rw [polyA_pronicC8] already closes k^8*w = k^(8*1)*w by rfl.
edit(F, "      by rw [polyA_pronicC8]; ring⟩\n",
     "      by rw [polyA_pronicC8]⟩\n", "b10 drop no-goals ring (:364)")

# Generator templates carry the same defects; patch them too or a
# rerun regresses the .lean (md claims byte-identical regeneration).
G = "drafts/lane127_8_pronic.py"
gsrc = read(G)
check("b_defect_generator_templates",
      'rw [rOf_pronic, pronicEta0_y]\\n  dsimp only [QuadElt.norm]' in gsrc
      and "rw [ha]; push_cast; ring" in gsrc)
edit(G, '"  rw [rOf_pronic, pronicEta0_y]\\n  dsimp only [QuadElt.norm]\\n"',
     '"  dsimp only [QuadElt.norm]\\n  rw [rOf_pronic, pronicEta0_y]\\n"',
     "b11 generator norm_eta template")
edit(G, '"  rw [rOf_pronic, pronicPsi0_y]\\n  dsimp only [QuadElt.norm]\\n"',
     '"  dsimp only [QuadElt.norm]\\n  rw [rOf_pronic, pronicPsi0_y]\\n"',
     "b12 generator norm_psi0 template")
edit(G, '"  rw [pronicPsi_y, pronicPhi_y]\\n  dsimp only [QuadElt.mul]\\n"',
     '"  dsimp only [QuadElt.mul]\\n  rw [pronicPsi_y, pronicPhi_y]\\n"',
     "b13 generator mul template")
edit(G,
     "  rw [rOf_pronic, alphaElt_pronic, pronicPsi_y, pronicEta0_y]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     '{scaled("smul_psi_x"',
     "  rw [rOf_pronic, alphaElt_pronic]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "    rw [pronicEta0_y]\n"
     '{scaled("smul_psi_x"',
     "b14 generator smul_psi x template")
edit(G,
     '  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n'
     '{scaled("smul_psi_y"',
     '  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n'
     '    rw [pronicPsi_y, pronicEta0_y]\n'
     '{scaled("smul_psi_y"',
     "b15 generator smul_psi y template")
edit(G,
     "  rw [rOf_pronic, alphaElt_pronic, pronicPhi_y, pronicPsi0_y]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     '{scaled("smul_phi_x"',
     "  rw [rOf_pronic, alphaElt_pronic]\n"
     "  apply QuadElt.ext\n"
     "  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n"
     "    rw [pronicPsi0_y]\n"
     '{scaled("smul_phi_x"',
     "b16 generator smul_phi x template")
edit(G,
     '  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n'
     '{scaled("smul_phi_y"',
     '  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]\n'
     '    rw [pronicPhi_y, pronicPsi0_y]\n'
     '{scaled("smul_phi_y"',
     "b17 generator smul_phi y template")
edit(G, "        rw [ha]; push_cast; ring\n",
     "        exact_mod_cast ha\n", "b18 generator ha'")
edit(G, "        rw [hb]; push_cast; ring\n",
     "        exact_mod_cast hb\n", "b19 generator hb'")
edit(G, "      by rw [polyA_pronicC8]; ring⟩\n",
     "      by rw [polyA_pronicC8]⟩\n", "b20 generator no-goals ring")

# Dependency defect proper: repo_deps card omits small_bases_3_4_7.
# Transitive repo imports of lane127_8's two imports:
def repo_imports(rel):
    out = []
    for line in read(rel).splitlines():
        if line.startswith("import ") and "Mathlib" not in line:
            out.append(line.split()[1])
    return out


closure, stack = [], ["h2_pronic_universal", "h2_trackB_engine"]
while stack:
    m = stack.pop()
    if m not in closure:
        closure.append(m)
        stack.extend(repo_imports(m + ".lean"))
print("  lane127_8 transitive repo imports:", sorted(closure))
check("b_dep_closure_needs_small_bases",
      "small_bases_3_4_7" in closure and "qadic_aligned_jay" in closure)
md = read("drafts/lane127_8_pronic.md")
check("b_defect_card_omits_small_bases",
      'repo_deps="quad_ideal_bridge.lean hensel_split.lean' in md)
edit("drafts/lane127_8_pronic.md",
     'repo_deps="quad_ideal_bridge.lean hensel_split.lean qadic_aligned_jay.lean',
     'repo_deps="quad_ideal_bridge.lean small_bases_3_4_7.lean hensel_split.lean qadic_aligned_jay.lean',
     "b21 dispatch card repo_deps topo order")
# Later cards already carry the corrected order (proof it is known):
check("b_later_cards_fixed",
      "quad_ideal_bridge.lean small_bases_3_4_7.lean hensel_split.lean qadic_aligned_jay.lean"
      in read("drafts/lane128_8_pronic.md"))

# ---------- (c) gamma exp_one_gt_d9 ----------
# Real.exp_one_gt_d9 : 2.7182818283 < Real.exp 1 (decimal literal,
# OfScientific, not defeq to the fraction). Bridge by norm_num:
# fraction == decimal exactly, so le_trans (by norm_num) works.
check("c_exact_fraction_eq_decimal",
      Fraction(27182818283, 10000000000) == Fraction(27182818283, 10**10)
      and Fraction("2.7182818283") == Fraction(27182818283, 10000000000))
OLD_GAMMA = ("  have hexp1 : (27182818283 / 10000000000 : ℝ)\n"
             "      ≤ Real.exp 1 := le_of_lt Real.exp_one_gt_d9\n")
NEW_GAMMA = ("  -- exp_one_gt_d9 is stated with the decimal literal\n"
             "  -- 2.7182818283, not defeq to the fraction; norm_num bridges.\n"
             "  have hexp1 : (27182818283 / 10000000000 : ℝ)\n"
             "      ≤ Real.exp 1 :=\n"
             "    le_trans (by norm_num) (le_of_lt Real.exp_one_gt_d9)\n")
for rel, ln in (("drafts/lane126_2_delta.lean", 143),
                ("drafts/lane127_2_delta.lean", 5083)):
    s = read(rel)
    check(f"c_defect_{rel}:{ln}", OLD_GAMMA in s
          and "≤ Real.exp 1 := le_of_lt Real.exp_one_gt_d9" in s.splitlines()[ln - 1])
    edit(rel, OLD_GAMMA, NEW_GAMMA, f"c gamma bridge {rel}:{ln}")
# lane127_2 generator copies lane126_2 body verbatim, so fixing
# lane126_2 also fixes regeneration; lane128_3/128_5 already fixed.
check("c_127_2_generator_copies_126_2",
      'gamma = open("drafts/lane126_2_delta.lean").read()'
      in read("drafts/lane127_2_delta.py"))
check("c_siblings_already_fixed",
      "le_trans (by norm_num) (le_of_lt Real.exp_one_gt_d9)"
      in read("drafts/lane128_5_delta.lean")
      and "le_trans (by norm_num) (le_of_lt Real.exp_one_gt_d9)"
      in read("drafts/lane128_3_delta.lean"))

# ---------- apply edits in memory, emit patch ----------
by_file = {}
for rel, old, new, label in EDITS:
    by_file.setdefault(rel, []).append((old, new, label))

patch_parts = []
for rel in sorted(by_file):
    orig = read(rel)
    fixed = orig
    for old, new, label in by_file[rel]:
        n = fixed.count(old)
        check(f"anchor_unique[{label}]", n == 1)
        fixed = fixed.replace(old, new)
    check(f"patched_differs[{rel}]", fixed != orig)
    diff = difflib.unified_diff(
        orig.splitlines(keepends=True), fixed.splitlines(keepends=True),
        fromfile=f"a/{rel}", tofile=f"b/{rel}")
    patch_parts.append("".join(diff))
    # No statement lines changed: theorem/def lines identical.
    stmt = lambda s: [l for l in s.splitlines()
                      if l.startswith(("theorem ", "def ", "noncomputable def "))]
    if rel.endswith(".lean"):
        check(f"statements_unchanged[{rel}]", stmt(orig) == stmt(fixed))
        check(f"no_sorry_introduced[{rel}]",
              all(w not in fixed for w in ("sorry", "admit", "native_decide"))
              or all(fixed.count(w) == orig.count(w)
                     for w in ("sorry", "admit", "native_decide")))

patch = "".join(patch_parts)
out = ROOT / "drafts/lane131_5_fixes.patch"
out.write_text(patch)
print(f"patch: {len(by_file)} files, {len(EDITS)} edits, "
      f"{len(patch.splitlines())} lines -> {out.relative_to(ROOT)}")

# Patch must apply cleanly to the current tree (check only, no edit).
r = subprocess.run(["git", "apply", "--check", str(out)],
                   cwd=ROOT, capture_output=True, text=True)
check("git_apply_check", r.returncode == 0)
if r.returncode != 0:
    print(r.stderr)

# Mutation control: a mutated anchor must not be found.
check("mutation_anchor_absent",
      read("drafts/lane126_2_delta.lean").count(
          OLD_GAMMA.replace("27182818283", "27182818284")) == 0)

print(f"RESULT lane131_5_fixes checks={len(checks)}/{len(checks)} "
      f"files={len(by_file)} edits={len(EDITS)} "
      "a=lane129_3(lebesgue+affine/tail_show+norm_num) "
      "b=lane127_8(dsimp_before_rw+exact_mod_cast+drop_ring+deps_card+generator) "
      "c=gamma_norm_num_bridge_x2 verdict_change=none closes=0 "
      "delta_paid=t9_only fields_unchanged promotions=0 lean_checked=0")
print("EXIT:0")
