#!/usr/bin/env python3
"""Generate drafts/lane118_poitou_subset.lean (lane118 lane5).

Construction, all steps asserted:
  prefix  = drafts/lane116_poitou.lean verbatim (on ref f764d4b,
            slot-checked adapter) with exactly the lane118 ceiling/FP
            patch applied in-copy:
            (1) poitouCeilingUpper gains -n*gammaLog4piLower -r1,
                gammaLog4piLower := 3108/1000;
            (2) marginScale/certWeightLowerFP/poitouCeilingUpperFP/
                foldl_floor_le added, checkBDDFMargin margin clause
                becomes the fixed-point integer comparison,
                checkBDDFMargin_spec proof replaced (statement same);
            (3) linkage aPin -1 -> -(cert.r1 : R) (k2 pins r1=1).
  suffix  = subset cert literal: first 790 witness lines of
            lane117 certT10 (p <= 10091, exact margin +1.000858,
            lane116 pricing) + consumption wiring:
            check_certT10sub by decide, margin theorem via spec,
            delta_le_5 / budget theorems consuming a PoitouLinkage
            term at certT10sub (linkage fields remain hypotheses;
            delta_paid=0), kernel-cost probes take100/200/400.
No canonical file is touched. Lean-UNCHECKED here (no local Lean);
dispatch only after the generated file is on the pushed ref.
"""
import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
D = ROOT / "drafts"
SHA116 = "dd6a8c143ae118ebaff9433cb642399e5381c84bb3a81ad38e1664e45f86c7cd"
SHA117 = "39df3501df0d635821f2d9017242b07f26fc0106c05cdeab058a11ea4d179a26"
TAKE = 790


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def sub_once(text, old, new, label):
    assert text.count(old) == 1, f"{label}: count={text.count(old)}"
    return text.replace(old, new)


def main():
    p116, p117 = D / "lane116_poitou.lean", D / "lane117_poitou_t10.lean"
    assert sha(p116) == SHA116 and sha(p117) == SHA117, "source sha drift"
    src = p116.read_text()

    # (1)+(2) ceiling + fixed-point checker, mirroring
    # drafts/lane118_poitou_patch.diff applied to the monolith copy.
    src = sub_once(src, """/-- Poitou-BDDF upper ceiling over Q:
    log|D_K| + poleTerm + archUpper. -/
def poitouCeilingUpper (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    + poleTerm cert.M cert.g cert.stepH cert.d
    + archUpper cert.M cert.g cert.stepH cert.n cert.r1
""", """/-- Rational lower bound on gamma + log (4 * pi) = 3.1082399118...,
    gamma the Euler-Mascheroni constant. Soundness
    (3108/1000 <= gamma + log (4*pi) over R) is an owed ingredient
    of linkage field r4, to be proved where
    Real.eulerMascheroniConstant and Real.pi are available.
    Slack: n * 0.0002399118..., negligible vs margins >= 1. -/
def gammaLog4piLower : ℚ := 3108 / 1000

/-- Poitou-BDDF upper ceiling over Q:
    log|D_K| - n * (gamma + log 4pi) - r1 + poleTerm + archUpper,
    gamma + log 4pi replaced by its rational lower bound
    gammaLog4piLower (subtracting a lower bound keeps this an
    upper bound on the analytic ceiling A of linkage aPin).
    The -n*(gamma+log 4pi) - r1 term is BDF08 eq.(16)/(20) and
    every Python scorer ceiling; omitting it (pre-lane118 def)
    raised the ceiling by n * 3.108 + r1 (60.052 at t10) and made
    checkBDDFMargin honestly unprovable at every slice. -/
def poitouCeilingUpper (cert : BDDFCertData) : ℚ :=
  cert.logDKUpper
    - (cert.n : ℚ) * gammaLog4piLower
    - (cert.r1 : ℚ)
    + poleTerm cert.M cert.g cert.stepH cert.d
    + archUpper cert.M cert.g cert.stepH cert.n cert.r1

/-- Fixed-point scale for the margin checker: 2^20. The exact
    rational certWeightLower has a 304792-digit denominator at
    t10 full (38609 digits even at the 790-entry subset), so
    kernel decide on the Rat foldl is not viable. Flooring each
    witness term to the 1/marginScale grid BEFORE summing keeps
    every intermediate a single-witness term (<= 197-digit
    numerator/denominator at t10) and the sum a small integer.
    Completeness loss is explicit: the fixed-point check passes
    whenever the exact margin exceeds
    (witnesses.length + 1) / marginScale (0.000754 at the subset,
    whose exact margin is +1.000858). -/
def marginScale : ℤ := 1048576

/-- Fixed-point lower bound on certWeightLower, scaled by
    marginScale: sum of per-witness floors. Sound for any sign
    of the terms, since floor x <= x termwise. -/
def certWeightLowerFP (cert : BDDFCertData) : ℤ :=
  cert.witnesses.foldl
    (fun acc w => acc + ⌊(marginScale : ℚ) * witnessTermLower cert w⌋) 0

/-- Fixed-point upper bound on poitouCeilingUpper, scaled by
    marginScale: a single ceiling. Sound since x <= ceil x. -/
def poitouCeilingUpperFP (cert : BDDFCertData) : ℤ :=
  ⌈(marginScale : ℚ) * poitouCeilingUpper cert⌉

theorem foldl_floor_le (cert : BDDFCertData) :
    ∀ (l : List BDDFWitness) (accI : ℤ) (accQ : ℚ),
      (accI : ℚ) ≤ (marginScale : ℚ) * accQ →
      ((l.foldl
          (fun a w => a + ⌊(marginScale : ℚ) * witnessTermLower cert w⌋)
          accI : ℤ) : ℚ) ≤
        (marginScale : ℚ) *
          l.foldl (fun a w => a + witnessTermLower cert w) accQ := by
  intro l
  induction l with
  | nil => intro accI accQ h; simpa using h
  | cons w l ih =>
    intro accI accQ h
    simp only [List.foldl_cons]
    apply ih
    have hf : ((⌊(marginScale : ℚ) * witnessTermLower cert w⌋ : ℤ) : ℚ) ≤
        (marginScale : ℚ) * witnessTermLower cert w := Int.floor_le _
    have hexp : (marginScale : ℚ) * (accQ + witnessTermLower cert w) =
        (marginScale : ℚ) * accQ +
          (marginScale : ℚ) * witnessTermLower cert w := by ring
    rw [hexp]
    push_cast
    linarith
""", "ceiling+fp")

    src = sub_once(src, """/-- Master kernel-friendly Bool checker for the Poitou-BDDF certificate.
    Proves W_cert > ceiling purely over Q via kernel reduction. -/
def checkBDDFMargin (cert : BDDFCertData) : Bool :=
  decide (0 < cert.M ∧ 0 < R0 cert.M cert.g ∧ 0 < cert.d ∧
          0 < cert.h_num ∧ 0 < cert.h_den ∧ 0 < cert.logDK_den ∧
          1 ≤ cert.logTerms)
    && cert.witnesses.all checkWitnessValid
    && decide (poitouCeilingUpper cert < certWeightLower cert)

theorem checkBDDFMargin_spec (cert : BDDFCertData)
    (hC : checkBDDFMargin cert = true) :
    poitouCeilingUpper cert < certWeightLower cert := by
  unfold checkBDDFMargin at hC
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hC
  exact hC.2
""", """/-- Master kernel-friendly Bool checker for the Poitou-BDDF
    certificate. The margin clause is the fixed-point integer
    comparison poitouCeilingUpperFP < certWeightLowerFP;
    checkBDDFMargin_spec below recovers the exact rational
    inequality poitouCeilingUpper < certWeightLower from it, so
    every downstream statement (PoitouBDDFHyp, linkage r4/l5,
    lane116 adapter) is unchanged in statement. -/
def checkBDDFMargin (cert : BDDFCertData) : Bool :=
  decide (0 < cert.M ∧ 0 < R0 cert.M cert.g ∧ 0 < cert.d ∧
          0 < cert.h_num ∧ 0 < cert.h_den ∧ 0 < cert.logDK_den ∧
          1 ≤ cert.logTerms)
    && cert.witnesses.all checkWitnessValid
    && decide (poitouCeilingUpperFP cert < certWeightLowerFP cert)

theorem checkBDDFMargin_spec (cert : BDDFCertData)
    (hC : checkBDDFMargin cert = true) :
    poitouCeilingUpper cert < certWeightLower cert := by
  unfold checkBDDFMargin at hC
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hC
  have hlt : poitouCeilingUpperFP cert < certWeightLowerFP cert := hC.2
  have hscale : (0 : ℚ) < (marginScale : ℚ) := by
    norm_num [marginScale]
  have hceil : (marginScale : ℚ) * poitouCeilingUpper cert ≤
      (poitouCeilingUpperFP cert : ℚ) := by
    unfold poitouCeilingUpperFP
    exact Int.le_ceil _
  have hweight : (certWeightLowerFP cert : ℚ) ≤
      (marginScale : ℚ) * certWeightLower cert := by
    unfold certWeightLowerFP certWeightLower
    exact foldl_floor_le cert cert.witnesses 0 0 (by simp)
  have hmul : (marginScale : ℚ) * poitouCeilingUpper cert <
      (marginScale : ℚ) * certWeightLower cert :=
    lt_of_le_of_lt hceil
      (lt_of_lt_of_le (by exact_mod_cast hlt) hweight)
  exact (mul_lt_mul_left hscale).mp hmul
""", "checker+spec")

    # (3) aPin -1 -> -(cert.r1 : R); comment line kept in sync.
    src = sub_once(src, "      log|D_K| - n (gamma + log 4pi) - 1\n",
                   "      log|D_K| - n (gamma + log 4pi) - r1\n", "aPin comment")
    src = sub_once(src, """        Real.log (4 * Real.pi)) - 1 +""",
                   """        Real.log (4 * Real.pi)) - (cert.r1 : ℝ) +""", "aPin code")

    # Subset witness lines: first TAKE of lane117, byte-verbatim.
    wit_lines = [ln for ln in p117.read_text().splitlines()
                 if re.match(r"^  \{ p := \d+, m := 1, alphaNorm := \d+, "
                             r"kind := WitnessKind\.principal, mult := \d+ \},?$", ln)]
    assert len(wit_lines) == 5934, len(wit_lines)
    sub = wit_lines[:TAKE]
    assert "p := 10091" in sub[-1] and "p := 10093" in wit_lines[TAKE]
    body = "\n".join(ln if ln.endswith(",") else ln + "," for ln in sub)
    body = body[:-1]  # last entry: no trailing comma

    suffix = f"""

/-! === lane118 lane5: Poitou consumption, priced subset cert ===

  Generated by drafts/lane118_poitou_subset_gen.py; do not edit
  by hand. Prefix above is drafts/lane116_poitou.lean with the
  lane118 ceiling/fixed-point patch applied in-copy (canonical
  PoitouBDDFCert.lean / PoitouLinkage.lean untouched; applying
  drafts/lane118_poitou_patch.diff there is a separate main
  decision). This section is the consumption wiring priced in
  drafts/lane116_poitou.md (lane5 design) and exact-verified by
  drafts/lane118_poitou_subset_verify.py:

  - certT10sub: lane117 certT10 fields verbatim, witnesses =
    first {TAKE} entries of witnessesT10 (prefix by p, p <= 10091,
    mult sum 1222 of 9442). Exact margin vs corrected ceiling
    +1.000858; fixed-point (2^20) scaled margin 1049078
    (margin 1.000478); minimal prefix with margin > 1.
  - check_certT10sub discharges the checker hypothesis hC by
    kernel decide on the fixed-point comparison (cost untested
    until slot; take100/200/400 probes below price the scaling
    in the same slot, #eval lines give compiled-code values).
  - delta_le_5_of_linkage_t10sub / budget_t10sub consume a
    PoitouLinkage term at certT10sub: the 22 non-trivial linkage
    fields (incl. m1 BDF08 journal gate, gamma-log lemma inside
    r4, LogSound inside fDom/witnessData) remain hypotheses, so
    delta_paid=0, poitou_owed=1, grh=1, closes=0. Nothing here
    is a formal discharge of delta_class. -/

namespace Lane118PoitouSubset

open PoitouBDDF PoitouLinkageNs

/-- t10 subset witnesses: first {TAKE} entries of lane117
    witnessesT10, byte-verbatim, p <= 10091, mult sum 1222. -/
def witnessesT10sub : List BDDFWitness :=
[
{body}
]

/-- Priced subset certificate: lane117 certT10 scalar fields
    verbatim (n=19, r1=1, d=64, B=5, logDKUpper=81705625/1000000,
    M=131 trapezoid g, h=1/2, logTerms=8), subset witnesses. -/
def certT10sub : BDDFCertData :=
  {{ n := 19
    r1 := 1
    d := 64
    B := 5
    logDK_num := 81705625
    logDK_den := 1000000
    M := 131
    g := fun i => min (i.val + 1) (min (131 - i.val) 55)
    h_num := 1
    h_den := 2
    logTerms := 8
    witnesses := witnessesT10sub }}

/-- Prefix truncations of the subset cert, kernel-cost probes:
    exact margins are negative at 100/200/400 (margin > 0 first
    at 614 entries), so each probe decide proves `= false` while
    evaluating the full fixed-point fold at that size. -/
def certT10subTake (k : ℕ) : BDDFCertData :=
  {{ certT10sub with witnesses := certT10sub.witnesses.take k }}

example : certT10sub.witnesses.length = {TAKE} := by decide
example : certT10sub.witnesses.all checkWitnessValid = true := by decide
example : 2 + certT10sub.B ≤ 10 - 3 := by decide
example : certT10sub.d = 2 ^ (certT10sub.B + 1) := by decide

set_option profiler true in
example : checkBDDFMargin (certT10subTake 100) = false := by decide

set_option profiler true in
example : checkBDDFMargin (certT10subTake 200) = false := by decide

set_option profiler true in
example : checkBDDFMargin (certT10subTake 400) = false := by decide

/-- The checker hypothesis hC at the priced subset, by kernel
    decide on the fixed-point integer comparison. Exact-verifier
    prediction: true, scaled margin 1049078 at scale 2^20. -/
set_option profiler true in
theorem check_certT10sub : checkBDDFMargin certT10sub = true := by
  decide

/-- Exact rational margin recovered from the fixed-point check:
    corrected ceiling < subset weight (exact margin +1.000858). -/
theorem margin_certT10sub :
    poitouCeilingUpper certT10sub < certWeightLower certT10sub :=
  checkBDDFMargin_spec certT10sub check_certT10sub

/-- Consumption: a PoitouLinkage term at certT10sub (all linkage
    fields still hypotheses) yields deltaClass <= B = 5, with hC
    discharged by check_certT10sub. WEAK bound only. -/
theorem delta_le_5_of_linkage_t10sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 5 certT10sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    deltaClass ≤ 5 :=
  delta_class_le_of_linkage K 5 certT10sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certT10sub

/-- Budget shape at t10: kerDimUpper 2 + deltaClass <= 10 - 3,
    via the lane116 adapter, hC discharged as above. Which
    BridgeInputs field consumes this is assembly-side and is
    not asserted here. -/
theorem budget_t10sub (K : Type*) [Field K]
    [NumberField K] (deltaClass : ℕ) (ClS : Type*) [AddCommGroup ClS]
    (OK : Type*) [CommRing OK]
    (Sfin : Finset ℕ) (classOf : Ideal OK → ClS)
    (Hknown : AddSubgroup ClS) (fAnalytic : ℝ → ℝ)
    (absNorm : Ideal OK → ℕ)
    (twoRank : ℕ) (discK : ℤ)
    (P A poleIntegral : ℝ)
    (elemAb2 : Type → Prop)
    (splits : Type → Ideal OK → Prop)
    (link : PoitouLinkage K 5 certT10sub deltaClass ClS OK Sfin
      classOf Hknown fAnalytic absNorm twoRank discK
      P A poleIntegral elemAb2 splits) :
    2 + deltaClass ≤ 10 - 3 :=
  Lane116Poitou.budget_of_linkage K 5 certT10sub deltaClass ClS OK
    Sfin classOf Hknown fAnalytic absNorm twoRank discK
    P A poleIntegral elemAb2 splits link check_certT10sub 2 10
    (by decide)

end Lane118PoitouSubset

#print axioms Lane118PoitouSubset.check_certT10sub
#print axioms Lane118PoitouSubset.margin_certT10sub
#print axioms Lane118PoitouSubset.delta_le_5_of_linkage_t10sub
#print axioms Lane118PoitouSubset.budget_t10sub

/- Compiled-code values, to compare against the exact verifier
   log (drafts/lane118_poitou_subset_verify.log): check = true,
   scaled margin certWeightLowerFP - poitouCeilingUpperFP
   = 1049078, length {TAKE}, mult sum 1222. -/
#eval PoitouBDDF.checkBDDFMargin Lane118PoitouSubset.certT10sub
#eval PoitouBDDF.certWeightLowerFP Lane118PoitouSubset.certT10sub
#eval PoitouBDDF.poitouCeilingUpperFP Lane118PoitouSubset.certT10sub
#eval Lane118PoitouSubset.certT10sub.witnesses.length
#eval Lane118PoitouSubset.certT10sub.witnesses.foldl
  (fun acc w => acc + w.mult) 0
"""
    out = D / "lane118_poitou_subset.lean"
    out.write_text(src + suffix)
    text = out.read_text()
    assert "sorry" not in text and "admit" not in text
    print(f"wrote {out.relative_to(ROOT)} lines={text.count(chr(10))} "
          f"sha256={sha(out)}")
    print("RESULT lane118_poitou_subset_gen take=790 p_max=10091 "
          "transforms=ceiling+fp+aPin consumption=check+margin+delta_le_5+budget "
          "probes=100,200,400 sorry=0 lean_checked=0 delta_paid=0")
    print("EXIT:0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
