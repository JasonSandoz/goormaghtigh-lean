#!/usr/bin/env python3
"""Generate lane120_poitou.lean: lane118 subset monolith (truncated
before its trailing #print/#eval block) + r4 ingredient decomposition.
No field discharged; delta_paid=0. Lean-unchecked (no local Lean)."""
import hashlib
from pathlib import Path

D = Path(__file__).resolve().parent
src = (D / "lane118_poitou_subset.lean").read_text()
marker = "end Lane118PoitouSubset\n"
assert src.count(marker) == 1
prefix = src[: src.index(marker) + len(marker)]
assert "sorry" not in prefix and "native_decide" not in prefix

suffix = r'''
/-! === lane120: r4 ingredient decomposition (consumption wiring) ===

  The linkage field `r4 : B < deltaClass -> A <= poitouCeilingUpper`
  is decomposed term-for-term against `aPin`.  Exactly four
  ingredients remain, none discharged here:
    (i)   r1:     log |discK| <= cert.logDKUpper   (linkage field r1)
    (ii)  gamma:  gammaLog4piLower <= eulerMascheroniConstant
                    + log (4 * pi)                 (owed, tight:
                    true slack 0.0002399118...; split form below
                    577/1000 + 2531/1000 = 3108/1000 exactly)
    (iii) arch:   archIntegralOf fAnalytic cert.n cert.r1
                    <= archUpper cert.M cert.g cert.stepH cert.n cert.r1
    (iv)  fPole:  4 * poleIntegral / cert.d = poleTerm ...
                    (linkage field fPole)
  Identity behind the proof, exact:
    ceiling - A = (logDKUpper - log|discK|)
                + n * ((gamma + log 4pi) - gammaLog4piLower)
                + (archUpper - archIntegralOf)
                + (poleTerm - 4 * poleIntegral / d)
  Every summand is >= 0 under (i)-(iv) (n >= 0 for the second).
  This is wiring only: delta_paid stays 0 until (ii)/(iii) and the
  remaining linkage fields (m1 journal gate, l5, fDom, witnessData)
  land Lean-checked. -/

namespace Lane120Poitou

open PoitouBDDF PoitouLinkageNs

/-- Split form of the owed gamma ingredient: component lower bounds
    577/1000 (true slack 0.0002156649...) and 2531/1000 (true slack
    0.0000242469...) sum exactly to gammaLog4piLower = 3108/1000.
    Neither component is proved here. -/
theorem gammaLog4piLower_le_of_split
    (hgamma : (577 / 1000 : ℝ) ≤ Real.eulerMascheroniConstant)
    (hlog : (2531 / 1000 : ℝ) ≤ Real.log (4 * Real.pi)) :
    (gammaLog4piLower : ℝ) ≤
      Real.eulerMascheroniConstant + Real.log (4 * Real.pi) := by
  have hgl : (gammaLog4piLower : ℝ) = 3108 / 1000 := by
    unfold gammaLog4piLower
    norm_num
  rw [hgl]
  linarith

/-- r4 from its four ingredients, for an arbitrary cert.  `haPin`
    and `hfPole` are the linkage fields of those names verbatim;
    `hr1` is linkage field r1 verbatim. -/
theorem r4_of_ingredients (cert : BDDFCertData)
    (fAnalytic : ℝ → ℝ) (discK : ℤ) (A poleIntegral : ℝ)
    (haPin : A = Real.log |(discK : ℝ)| -
      (cert.n : ℝ) * (Real.eulerMascheroniConstant +
        Real.log (4 * Real.pi)) - (cert.r1 : ℝ) +
      archIntegralOf fAnalytic cert.n cert.r1 +
      4 * poleIntegral / (cert.d : ℝ))
    (hr1 : Real.log |(discK : ℝ)| ≤ (cert.logDKUpper : ℝ))
    (hgamma : (gammaLog4piLower : ℝ) ≤
      Real.eulerMascheroniConstant + Real.log (4 * Real.pi))
    (harch : archIntegralOf fAnalytic cert.n cert.r1 ≤
      (archUpper cert.M cert.g cert.stepH cert.n cert.r1 : ℝ))
    (hfPole : 4 * poleIntegral / (cert.d : ℝ) =
      (poleTerm cert.M cert.g cert.stepH cert.d : ℝ)) :
    A ≤ (poitouCeilingUpper cert : ℝ) := by
  have hn : (0 : ℝ) ≤ (cert.n : ℝ) := by positivity
  have hmul : (cert.n : ℝ) * (gammaLog4piLower : ℝ) ≤
      (cert.n : ℝ) * (Real.eulerMascheroniConstant +
        Real.log (4 * Real.pi)) :=
    mul_le_mul_of_nonneg_left hgamma hn
  have hceil : (poitouCeilingUpper cert : ℝ) =
      (cert.logDKUpper : ℝ) - (cert.n : ℝ) * (gammaLog4piLower : ℝ)
        - (cert.r1 : ℝ)
        + (poleTerm cert.M cert.g cert.stepH cert.d : ℝ)
        + (archUpper cert.M cert.g cert.stepH cert.n cert.r1 : ℝ) := by
    unfold poitouCeilingUpper
    push_cast
    ring
  rw [hceil]
  linarith

/-- The r4 field shape at the priced t10 subset cert (B = 5),
    ready to supply as the `r4` field of a future PoitouLinkage
    term at certT10sub once the four ingredients land.  The
    B < deltaClass hypothesis is unused, matching r4's statement. -/
theorem r4_field_t10sub_of_ingredients
    (deltaClass : ℕ) (fAnalytic : ℝ → ℝ) (discK : ℤ)
    (A poleIntegral : ℝ)
    (haPin : A = Real.log |(discK : ℝ)| -
      (Lane118PoitouSubset.certT10sub.n : ℝ) *
        (Real.eulerMascheroniConstant + Real.log (4 * Real.pi)) -
      (Lane118PoitouSubset.certT10sub.r1 : ℝ) +
      archIntegralOf fAnalytic Lane118PoitouSubset.certT10sub.n
        Lane118PoitouSubset.certT10sub.r1 +
      4 * poleIntegral / (Lane118PoitouSubset.certT10sub.d : ℝ))
    (hr1 : Real.log |(discK : ℝ)| ≤
      (Lane118PoitouSubset.certT10sub.logDKUpper : ℝ))
    (hgamma : (gammaLog4piLower : ℝ) ≤
      Real.eulerMascheroniConstant + Real.log (4 * Real.pi))
    (harch : archIntegralOf fAnalytic
        Lane118PoitouSubset.certT10sub.n
        Lane118PoitouSubset.certT10sub.r1 ≤
      (archUpper Lane118PoitouSubset.certT10sub.M
        Lane118PoitouSubset.certT10sub.g
        Lane118PoitouSubset.certT10sub.stepH
        Lane118PoitouSubset.certT10sub.n
        Lane118PoitouSubset.certT10sub.r1 : ℝ))
    (hfPole : 4 * poleIntegral /
        (Lane118PoitouSubset.certT10sub.d : ℝ) =
      (poleTerm Lane118PoitouSubset.certT10sub.M
        Lane118PoitouSubset.certT10sub.g
        Lane118PoitouSubset.certT10sub.stepH
        Lane118PoitouSubset.certT10sub.d : ℝ)) :
    5 < deltaClass →
      A ≤ (poitouCeilingUpper Lane118PoitouSubset.certT10sub : ℝ) :=
  fun _ => r4_of_ingredients Lane118PoitouSubset.certT10sub
    fAnalytic discK A poleIntegral haPin hr1 hgamma harch hfPole

end Lane120Poitou

#print axioms Lane120Poitou.gammaLog4piLower_le_of_split
#print axioms Lane120Poitou.r4_of_ingredients
#print axioms Lane120Poitou.r4_field_t10sub_of_ingredients
#print axioms Lane118PoitouSubset.check_certT10sub
'''

out = prefix + suffix
assert "sorry" not in out and "admit" not in out
assert "native_decide" not in out
(D / "lane120_poitou.lean").write_text(out)
print(f"prefix_lines={prefix.count(chr(10))} total_lines={out.count(chr(10))}")
print(f"sha256={hashlib.sha256(out.encode()).hexdigest()}")
print("RESULT lane120_poitou_gen theorems=3 sorry=0 lean_checked=0 "
      "delta_paid=0 poitou_owed=1 grh=1 closes=0")
print("EXIT:0")
