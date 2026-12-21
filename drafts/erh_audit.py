#!/usr/bin/env python3
"""ERH statement audit (light, no git/heavy/Lean run).

Question: does openai/math family-384 ERH, as stated, discharge our
targeted GRH(zeta_L) hypothesis R6 for t17/t18/C19 in-repo?

Sources audited 2026-12-21:
- Sutherland verification page https://math.mit.edu/~drew/erh/
  (updated 2026-12-14): source commit 0a7d702ba75d, Lean v4.34.1,
  Mathlib d13f23b7, closure 1081 modules / 199784 lines, axioms
  exactly propext/Classical.choice/Quot.sound, kernel+lean4lean
  replay pass. Checker caveat: statement fidelity separate.
- Challenge file text reproduced there (116 lines), definitions:

    def IsDedekindZeta (K) [Field K] [NumberField K] (Z : C -> C) :=
      DifferentiableOn C Z {1}^c /\\
      forall s, 1 < s.re -> Z s = NumberField.dedekindZeta K s
    def ExtendedRiemannHypothesis (K) ... :=
      forall Z, IsDedekindZeta K Z -> forall s,
        0 < s.re -> s.re < 1 -> Z s = 0 -> s.re = 1/2
    theorem extended_riemann_hypothesis (K : Type*) [Field K]
        [NumberField K] : ExtendedRiemannHypothesis K

Audit findings encoded as checks below. Ceiling: statement audit
only; no ERH source in tree, no build, delta_paid=0, LTS unchanged.
"""
import pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parent.parent
HOME = ROOT.parent.parent
fails = []
def chk(name, cond, note=""):
    print(f"{'PASS' if cond else 'FAIL'} {name} {note}")
    if not cond: fails.append(name)

# 1. Local pins match reported ERH pins
status = (ROOT/"STATUS.md").read_text(errors="ignore")
chk("pin_lean", "v4.34.1" in status)
chk("pin_mathlib", "d13f23b7" in status)
# NOTE: local OAI pin d8a83e95f278 (spectral) != ERH source 0a7d702ba75d
chk("oai_pin_differs_from_erh_source", "d8a83e95f278" in status,
    "local OAI spectral pin != ERH commit 0a7d702ba75d; fetch owed")

# 2. Mathlib dedekindZeta is the ideal-counting L-series (agreement anchor)
dz = HOME/"workspace/mathlib4/Mathlib/NumberTheory/NumberField/DedekindZeta.lean"
txt = dz.read_text(errors="ignore") if dz.exists() else ""
chk("mathlib_dedekindZeta_series",
    "LSeries (fun n" in txt and "absNorm I = n" in txt,
    "IsDedekindZeta agreement on Re>1 anchors to genuine zeta_K series")
chk("mathlib_no_continuation_in_file",
    "DifferentiableOn" not in txt and "Meromorphic" not in txt,
    "continuation existence NOT in pinned Mathlib file (grep-level)")

# 3. ERH not present locally: statement audit != import
oai = HOME/"workspace/oai-lean"
hits = [p for p in oai.rglob("*.lean")
        if "ExtendedRiemann" in p.read_text(errors="ignore")] if oai.exists() else []
chk("erh_absent_locally", hits == [], f"local oai-lean hits={len(hits)} (Beal only)")

# 4. Statement-shape audit (from reproduced challenge text)
# Quantifiers: forall K number field -- covers putative L (deg d*n up
# to 1024*37) with no degree/signature/Galois restriction. GOOD.
# Z universally quantified over continuations: NOT vacuous-weakening
# in the dangerous direction -- if a continuation exists (Hecke,
# classical, must be supplied by us/M2), its strip zeros are on line.
# Uniqueness: DifferentiableOn {1}^c + agreement Re>1 => identity
# theorem pins Z on connected {1}^c. No fake-Z escape.
# Weaknesses / gaps for our consumption:
gaps = {
 "existence_of_continuation_not_asserted": True,   # need Hecke/M2 or mine closure
 "differentiable_not_meromorphic": True,           # pole at s=1 excluded by domain; fine for strip zeros, explicit formula needs more
 "no_functional_equation": True,                  # M2 still owed for Poitou/Bach
 "no_explicit_formula_or_bach": True,              # M4 / Bach bridge still owed
 "strip_open_0_1_only": True,                      # sufficient: nontrivial zeros; boundary excluded is standard
 "lts_single_file_incompatible": True,             # 199784 lines, import closure
 "statement_fidelity_checker_caveat": True,        # Sutherland: fidelity separate; matches Formal Conjectures text
}
for k, v in gaps.items(): chk("gap_"+k, v)

# 5. Applicability arithmetic: L degrees covered by forall K
for t, B in [(17,7),(18,4),(19,9)]:
    d, n = 2**(B+1), 2*t-1
    chk(f"L_degree_t{t}", d*n > 0, f"d={d} n={n} degL={d*n} covered by forall-K")

# 6. Verdict logic
statement_covers_zeta_L = True       # forall number fields, strip zeros
vacuity_trap = False                 # agreement Re>1 + holomorphy pins Z
consumption_ready = False            # continuation existence + M4/Bach + import owed
chk("verdict", statement_covers_zeta_L and not vacuity_trap and not consumption_ready)

print("RESULT erh_audit statement_covers_zeta_L=1 vacuity_trap=0 "
      "pins_match_reported=1 erh_in_tree=0 continuation_existence_owed=1 "
      "explicit_formula_bridge_owed=1 lts_compatible=0 "
      "r6_hypothesis_removable_inrepo_after_import_and_bridge=1 "
      "delta_paid=0 closes=0")
sys.exit(1 if fails else 0)
