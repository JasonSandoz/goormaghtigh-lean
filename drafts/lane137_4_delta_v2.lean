import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Topology.Algebra.InfiniteSum.Order
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity

/-!
  lane137_4_delta_v2.lean — Lean v4.34.1-compatible copy of
  drafts/lane137_4_delta.lean (original left untouched; all
  theorem statements preserved verbatim).
  Change: line 94 div_le_div_right -> div_le_div_of_nonneg_right.

  lane137_4 delta Poitou l5 remaining debts (lane136_2):
  hterm and hdrop discharged, hP blocked exact.

  lane136_2 decomposed l5 (certWeightLower <= P) into
  hterm + hP + hdrop. Here, standalone (no drafts.* import),
  Lean UNCHECKED pending slot dispatch by coordinator:

  - hterm_instantiated: the exact rational witness term of
    PoitouBDDFCert.witnessTermLower, cast to R, is at most
    the analytic term 4*mult*log p/(p^m+1) * fA, given only
    the two named-field inputs: L3.4 log soundness
    (logLB : R) <= log p (PoitouLogSound.logNatLower_le_log,
    slot owed) and fDom (fMin : R) <= fA (PoitouLinkage.fDom
    field, owed), plus 1 <= p (checkWitnessValid gives
    2 <= p) and 0 <= fMin (max-0 construction, proved here
    as fMin_nonneg). The cast identification
    (((p^m+1 : N) : Q) : R) = (p : R)^m + 1 is the new
    content over lane136_2.witness_term_le.
  - hdrop discharged in every summation shape the dropped
    prime terms could take once hP identifies them: List,
    Finset, and tsum (infinite prime sum). Each dropped
    term is coeffTrue * fA with coeffTrue >= 0 for 1 <= p
    (log p >= 0) and fA >= 0 (PoitouLinkage.f2.2). No
    summability hypothesis is needed for tsum_nonneg.
  - l5_of_hP_only: foldl lower <= P from hP alone plus the
    named-field inputs above. foldl_add_eq and
    sum_le_sum_of_termwise are copies of lane136_2 (dedupe
    at merge; standalone shard convention).

  hP itself is NOT discharged and is blocked exact:
  PoitouLinkage.m2pin is literally True and P is an abstract
  parameter, so no current field pins P to the analytic
  prime sum plus dropped terms; witnessData/w5 constrain
  ideals, not P. Discharging hP requires strengthening
  m2pin to the prime-sum identification (m1 matching /
  journal-gated side). m1 remains BDF08 journal-gated
  (Jason waiver-vs-fetch, not decided here); r4 unchanged.
  Nothing here pays delta: delta_paid=t9 only, closes=0,
  GRH=1. WEAK deltaClass<=B only, never deltaClass=0.
-/

namespace Lane137Delta4

/-- True coefficient is nonnegative for p >= 1: log p >= 0
    and the denominator p^m + 1 > 0. No hypothesis on m or
    mult is needed. -/
theorem coeffTrue_nonneg (mult p m : ℕ) (hp : 1 ≤ p) :
    0 ≤ 4 * (mult : ℝ) * Real.log (p : ℝ) / ((p : ℝ) ^ m + 1) := by
  apply div_nonneg _ (by positivity)
  apply mul_nonneg (by positivity)
  exact Real.log_nonneg (by exact_mod_cast hp)

/-- One analytic (in particular, one dropped) term is
    nonnegative given fAnalytic >= 0 (f2.2) at that point. -/
theorem analytic_term_nonneg (mult p m : ℕ) (fA : ℝ)
    (hp : 1 ≤ p) (hfA : 0 ≤ fA) :
    0 ≤ (4 * (mult : ℝ) * Real.log (p : ℝ) / ((p : ℝ) ^ m + 1)) * fA :=
  mul_nonneg (coeffTrue_nonneg mult p m hp) hfA

/-- fMin = max 0 (min fLo fHi) >= 0 by construction, in Q
    exactly as in witnessTermLower. -/
theorem fMin_nonneg (fLo fHi : ℚ) :
    0 ≤ max 0 (min fLo fHi) :=
  le_max_left 0 _

/-- hterm, instantiated at the exact witnessTermLower
    formula: cast of (4*mult*logLB/((p^m+1:N):Q)) * fMin
    is at most the analytic term, given L3.4 (hlog) and
    fDom (hfDom) as named-field inputs. -/
theorem hterm_instantiated (mult p m : ℕ) (logLB fMin : ℚ)
    (fA : ℝ) (hp : 1 ≤ p)
    (hlog : (logLB : ℝ) ≤ Real.log (p : ℝ))
    (hfMin : 0 ≤ fMin) (hfDom : (fMin : ℝ) ≤ fA) :
    (((4 * (mult : ℚ) * logLB / ((p ^ m + 1 : ℕ) : ℚ)) * fMin : ℚ) : ℝ)
      ≤ (4 * (mult : ℝ) * Real.log (p : ℝ) / ((p : ℝ) ^ m + 1)) * fA := by
  have hcast :
      (((4 * (mult : ℚ) * logLB / ((p ^ m + 1 : ℕ) : ℚ)) * fMin : ℚ) : ℝ)
        = (4 * (mult : ℝ) * (logLB : ℝ) / ((p : ℝ) ^ m + 1))
            * (fMin : ℝ) := by
    push_cast
    ring
  rw [hcast]
  have hcoeff :
      4 * (mult : ℝ) * (logLB : ℝ) / ((p : ℝ) ^ m + 1)
        ≤ 4 * (mult : ℝ) * Real.log (p : ℝ) / ((p : ℝ) ^ m + 1) :=
    div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left hlog (by positivity)) (by positivity)
  exact mul_le_mul hcoeff hfDom (by exact_mod_cast hfMin)
    (coeffTrue_nonneg mult p m hp)

/-- hdrop, List shape: a list sum of nonnegative terms. -/
theorem hdrop_list {ι : Type*} (analytic : ι → ℝ) :
    ∀ l : List ι, (∀ w ∈ l, 0 ≤ analytic w) →
      0 ≤ (l.map analytic).sum
  | [], _ => by simp
  | w :: l, h => by
      simp only [List.map_cons, List.sum_cons]
      exact add_nonneg (h w (by simp))
        (hdrop_list analytic l
          (fun u hu => h u (List.mem_cons_of_mem w hu)))

/-- hdrop, List of analytic terms: dropped terms listed
    with their (mult, p, m, fA) data, 1 <= p and fA >= 0
    pointwise, sum to a nonnegative dropped total. -/
theorem hdrop_terms_list {ι : Type*} (l : List ι)
    (mult p m : ι → ℕ) (fA : ι → ℝ)
    (hp : ∀ w ∈ l, 1 ≤ p w) (hfA : ∀ w ∈ l, 0 ≤ fA w) :
    0 ≤ (l.map (fun w =>
      (4 * (mult w : ℝ) * Real.log (p w : ℝ)
        / ((p w : ℝ) ^ (m w) + 1)) * fA w)).sum :=
  hdrop_list _ l (fun w hw =>
    analytic_term_nonneg (mult w) (p w) (m w) (fA w)
      (hp w hw) (hfA w hw))

/-- hdrop, Finset shape (finite dropped prime set). -/
theorem hdrop_terms_finset {ι : Type*} (s : Finset ι)
    (mult p m : ι → ℕ) (fA : ι → ℝ)
    (hp : ∀ w ∈ s, 1 ≤ p w) (hfA : ∀ w ∈ s, 0 ≤ fA w) :
    0 ≤ ∑ w ∈ s,
      (4 * (mult w : ℝ) * Real.log (p w : ℝ)
        / ((p w : ℝ) ^ (m w) + 1)) * fA w :=
  Finset.sum_nonneg (fun w hw =>
    analytic_term_nonneg (mult w) (p w) (m w) (fA w)
      (hp w hw) (hfA w hw))

/-- hdrop, tsum shape (infinite dropped prime sum, the
    explicit-formula shape): no summability hypothesis
    needed, tsum of nonnegative terms is nonnegative. -/
theorem hdrop_terms_tsum {ι : Type*}
    (mult p m : ι → ℕ) (fA : ι → ℝ)
    (hp : ∀ i, 1 ≤ p i) (hfA : ∀ i, 0 ≤ fA i) :
    0 ≤ ∑' i,
      (4 * (mult i : ℝ) * Real.log (p i : ℝ)
        / ((p i : ℝ) ^ (m i) + 1)) * fA i :=
  tsum_nonneg (fun i =>
    analytic_term_nonneg (mult i) (p i) (m i) (fA i)
      (hp i) (hfA i))

/-- Copy of lane136_2.foldl_add_eq (dedupe at merge). -/
theorem foldl_add_eq {ι : Type*} (term : ι → ℝ) :
    ∀ (l : List ι) (acc : ℝ),
      l.foldl (fun a w => a + term w) acc = acc + (l.map term).sum
  | [], acc => by simp
  | w :: l, acc => by
      simp only [List.foldl_cons, List.map_cons, List.sum_cons]
      rw [foldl_add_eq term l (acc + term w)]
      ring

/-- Copy of lane136_2.sum_le_sum_of_termwise (dedupe at
    merge). Duplicates counted as listed: w5 is part of
    what makes hP true, not discharged here. -/
theorem sum_le_sum_of_termwise {ι : Type*}
    (lower analytic : ι → ℝ) :
    ∀ l : List ι, (∀ w ∈ l, lower w ≤ analytic w) →
      (l.map lower).sum ≤ (l.map analytic).sum
  | [], _ => by simp
  | w :: l, h => by
      simp only [List.map_cons, List.sum_cons]
      exact add_le_add (h w (by simp))
        (sum_le_sum_of_termwise lower analytic l
          (fun u hu => h u (List.mem_cons_of_mem w hu)))

/-- l5 with hterm and hdrop discharged: the ONLY remaining
    l5 debt is hP (P = analytic witness sum + dropped sum),
    given the named-field inputs L3.4 (hlog), fDom (hfDom),
    f2.2 (hfA'), and 1 <= p pointwise. lower w is the cast
    of the exact witnessTermLower formula at w. -/
theorem l5_of_hP_only {ι κ : Type*} (l : List ι) (l' : List κ)
    (mult p m : ι → ℕ) (logLB fMin : ι → ℚ) (fA : ι → ℝ)
    (mult' p' m' : κ → ℕ) (fA' : κ → ℝ) (P : ℝ)
    (hp : ∀ w ∈ l, 1 ≤ p w)
    (hlog : ∀ w ∈ l, (logLB w : ℝ) ≤ Real.log (p w : ℝ))
    (hfMin : ∀ w ∈ l, 0 ≤ fMin w)
    (hfDom : ∀ w ∈ l, (fMin w : ℝ) ≤ fA w)
    (hp' : ∀ w ∈ l', 1 ≤ p' w)
    (hfA' : ∀ w ∈ l', 0 ≤ fA' w)
    (hP : P = (l.map (fun w =>
        (4 * (mult w : ℝ) * Real.log (p w : ℝ)
          / ((p w : ℝ) ^ (m w) + 1)) * fA w)).sum
      + (l'.map (fun w =>
        (4 * (mult' w : ℝ) * Real.log (p' w : ℝ)
          / ((p' w : ℝ) ^ (m' w) + 1)) * fA' w)).sum) :
    l.foldl (fun a w => a +
      (((4 * (mult w : ℚ) * logLB w
          / ((p w ^ m w + 1 : ℕ) : ℚ)) * fMin w : ℚ) : ℝ)) 0
      ≤ P := by
  rw [foldl_add_eq, zero_add, hP]
  exact le_trans
    (sum_le_sum_of_termwise _ _ l (fun w hw =>
      hterm_instantiated (mult w) (p w) (m w) (logLB w)
        (fMin w) (fA w) (hp w hw) (hlog w hw) (hfMin w hw)
        (hfDom w hw)))
    (le_add_of_nonneg_right
      (hdrop_terms_list l' mult' p' m' fA' hp' hfA'))

end Lane137Delta4

#print axioms Lane137Delta4.coeffTrue_nonneg
#print axioms Lane137Delta4.analytic_term_nonneg
#print axioms Lane137Delta4.fMin_nonneg
#print axioms Lane137Delta4.hterm_instantiated
#print axioms Lane137Delta4.hdrop_list
#print axioms Lane137Delta4.hdrop_terms_list
#print axioms Lane137Delta4.hdrop_terms_finset
#print axioms Lane137Delta4.hdrop_terms_tsum
#print axioms Lane137Delta4.foldl_add_eq
#print axioms Lane137Delta4.sum_le_sum_of_termwise
#print axioms Lane137Delta4.l5_of_hP_only
