import drafts.PoitouBDDFCert
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Topology.Algebra.InfiniteSum.NatInt
import Mathlib.Topology.Algebra.InfiniteSum.Order
import Mathlib.Tactic.FieldSimp

/-!
  PoitouLogSound.lean -- swarm130, L3 log soundness (swarm128
  Poitou R3/L3 chain, step 9). UNCHECKED: author did not run
  Lean (serialized-check rule); main dispatches one check and
  banks RESULT/EXIT before anything here is quoted as proved.

  Proves (attempt): the rational atanh/log bounds frozen in
  PoitouBDDFCert.lean actually bound Real.log:
    L3.0 atanhLowerAux_cast_eq_sum  (finite-sum unfolding)
    L3.1 atanhLower_le_log
    L3.2 log_le_atanhUpper
    L3.3 dyadicDecomp_spec          (projection form, see below)
    L3.4 logNatLower_le_log
    L3.5 log_le_logNatUpper
    corollary witness_log_interval  (interval containment only)

  Route: Mathlib series Real.hasSum_log_sub_log_of_abs_lt_one
  (found at emit time per swarm128 instruction to search first;
  term association absorbed by convert + ring), partial sum +
  nonnegative/geometric tail. No integral route needed if that
  lemma name/statement is as expected in the pinned Mathlib;
  see drafts/swarm130_poitou_logsound.md for the fallback and
  every unverified name.

  Deviations from swarm128 spec text, both cosmetic:
  - L3.0 stated for u : Q (spec had u : R cast into Q); the
    rational form is what L3.1/L3.2 consume.
  - L3.3 stated with (dyadicDecomp p).1/.2 projections instead
    of a let-pair, so L3.4/L3.5 can obtain it directly.

  Pays nothing by itself: delta_paid=0 poitou_owed=1 grh=1 at
  t10/t11/t12/C13/t14. L3 gives interval containment only; it
  does NOT discharge F-dom (endpoint-min counterexample in
  swarm128 section 4), hHughes, F-pole, R1, M1, L5 or W-fields.
  Build note: import
  drafts.PoitouBDDFCert needs drafts/PoitouBDDFCert.olean
  pre-built on LEAN_PATH (workspace root) in the same slot,
  as for PoitouLinkage.lean.
-/

namespace PoitouBDDF

open Finset

/-- Odd power as x * (x*x)^m; avoids exponent arithmetic in
    the geometric tail bound. -/
private theorem pow_odd_eq (x : ℝ) (m : ℕ) :
    x ^ (2 * m + 1) = x * (x * x) ^ m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [show 2 * (m + 1) + 1 = (2 * m + 1) + 2 by ring, pow_add, ih]
    ring

/-- L3.0: finite-sum unfolding of atanhLowerAux, offset form
    for induction. Cast of the rational accumulator is the
    partial atanh sum starting at index k. -/
theorem atanhLowerAux_cast_eq_sum (u : ℚ) (terms k : ℕ) :
    (atanhLowerAux u (u * u) (u ^ (2 * k + 1)) terms k : ℝ)
      = ∑ j ∈ Finset.range terms,
          2 * (u : ℝ) ^ (2 * (k + j) + 1) / (2 * ((k : ℝ) + (j : ℝ)) + 1) := by
  induction terms generalizing k with
  | zero => simp [atanhLowerAux]
  | succ terms ih =>
    have hcur : u ^ (2 * k + 1) * (u * u) = u ^ (2 * (k + 1) + 1) := by ring
    unfold atanhLowerAux
    rw [hcur]
    simp only [Rat.cast_add, Rat.cast_div, Rat.cast_mul, Rat.cast_pow,
      Rat.cast_ofNat, Rat.cast_natCast, Nat.cast_add, Nat.cast_mul,
      Nat.cast_one, Nat.cast_ofNat]
    rw [ih (k + 1)]
    have hsum :
        (∑ j ∈ Finset.range terms,
            2 * (u : ℝ) ^ (2 * (k + 1 + j) + 1)
              / (2 * (((k + 1 : ℕ) : ℝ) + (j : ℝ)) + 1))
          = ∑ j ∈ Finset.range terms,
              2 * (u : ℝ) ^ (2 * (k + (j + 1)) + 1)
                / (2 * ((k : ℝ) + ((j + 1 : ℕ) : ℝ)) + 1) := by
      apply Finset.sum_congr rfl
      intro j _
      rw [show 2 * (k + 1 + j) + 1 = 2 * (k + (j + 1)) + 1 by ring]
      congr 1 <;> push_cast <;> ring
    rw [hsum, Finset.sum_range_succ']
    simp only [Nat.cast_zero, add_zero]
    exact add_comm _ _

/-- L3.1 + L3.2 combined: partial atanh sum bounds
    log ((1+u)/(1-u)) below, partial sum + geometric tail
    (exactly atanhUpper) bounds it above, for 0 ≤ u < 1.
    Sound at terms = 0; the checker separately forces
    1 ≤ logTerms. -/
private theorem atanh_bounds {u : ℚ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (terms : ℕ) :
    (atanhLower u terms : ℝ)
        ≤ Real.log ((1 + (u : ℝ)) / (1 - (u : ℝ)))
      ∧ Real.log ((1 + (u : ℝ)) / (1 - (u : ℝ)))
        ≤ (atanhUpper u terms : ℝ) := by
  set x : ℝ := (u : ℝ) with hx
  have hx0 : 0 ≤ x := by
    rw [hx]
    exact_mod_cast hu0
  have hx1 : x < 1 := by
    rw [hx]
    exact_mod_cast hu1
  have habs : |x| < 1 := abs_lt.mpr ⟨by linarith, hx1⟩
  have hxx_lt : x * x < 1 := by
    have h := mul_pos (show (0 : ℝ) < 1 - x by linarith)
      (show (0 : ℝ) < 1 + x by linarith)
    nlinarith
  -- Series identity from Mathlib; convert + ring absorbs the
  -- exact term association of hasSum_log_sub_log_of_abs_lt_one.
  have hs : HasSum (fun j : ℕ => 2 * x ^ (2 * j + 1) / (2 * (j : ℝ) + 1))
      (Real.log ((1 + x) / (1 - x))) := by
    have hs0 := Real.hasSum_log_sub_log_of_abs_lt_one habs
    convert hs0 using 1
    · ext j
      push_cast
      ring
    · rw [Real.log_div (by linarith : (1 + x) ≠ 0)
        (by linarith : (1 - x) ≠ 0)]
  have hsumm := hs.summable
  have hdecomp := Summable.sum_add_tsum_nat_add terms hsumm
  rw [hs.tsum_eq] at hdecomp
  dsimp only at hdecomp
  have hlower_cast : (atanhLower u terms : ℝ)
      = ∑ j ∈ Finset.range terms, 2 * x ^ (2 * j + 1) / (2 * (j : ℝ) + 1) := by
    have h := atanhLowerAux_cast_eq_sum u terms 0
    simpa [atanhLower, ← hx] using h
  have htail_nonneg :
      0 ≤ ∑' i : ℕ, 2 * x ^ (2 * (i + terms) + 1)
            / (2 * ((i + terms : ℕ) : ℝ) + 1) := by
    apply tsum_nonneg
    intro i
    exact div_nonneg
      (mul_nonneg (by norm_num) (pow_nonneg hx0 _)) (by positivity)
  -- Geometric tail bound with ratio x*x; C is the first tail
  -- term bound, so C * (1 - x*x)⁻¹ is the atanhUpper tail.
  set C : ℝ := 2 * x * (x * x) ^ terms / (2 * (terms : ℝ) + 1) with hC
  have hterm_le : ∀ i : ℕ,
      2 * x ^ (2 * (i + terms) + 1) / (2 * ((i + terms : ℕ) : ℝ) + 1)
        ≤ C * (x * x) ^ i := by
    intro i
    have hden_pos : (0 : ℝ) < 2 * (terms : ℝ) + 1 := by positivity
    have hden_big_pos : (0 : ℝ) < 2 * ((i + terms : ℕ) : ℝ) + 1 := by
      positivity
    have hden_le : 2 * (terms : ℝ) + 1 ≤ 2 * ((i + terms : ℕ) : ℝ) + 1 := by
      push_cast
      have hi : (0 : ℝ) ≤ (i : ℝ) := Nat.cast_nonneg i
      linarith
    have hnum_eq : 2 * x ^ (2 * (i + terms) + 1)
        = (2 * x * (x * x) ^ terms) * (x * x) ^ i := by
      rw [pow_odd_eq x (i + terms), pow_add]
      ring
    have hnum_nonneg : 0 ≤ (2 * x * (x * x) ^ terms) * (x * x) ^ i :=
      mul_nonneg
        (mul_nonneg (mul_nonneg (by norm_num) hx0)
          (pow_nonneg (mul_nonneg hx0 hx0) _))
        (pow_nonneg (mul_nonneg hx0 hx0) _)
    rw [hnum_eq, hC, div_mul_eq_mul_div]
    exact (div_le_div_iff hden_big_pos hden_pos).mpr
      (mul_le_mul_of_nonneg_left hden_le hnum_nonneg)
  have hgeo_summ : Summable fun i : ℕ => C * (x * x) ^ i := by
    apply Summable.mul_left
    exact summable_geometric_of_lt_one (mul_nonneg hx0 hx0) hxx_lt
  have htail_summ : Summable fun i : ℕ =>
      2 * x ^ (2 * (i + terms) + 1) / (2 * ((i + terms : ℕ) : ℝ) + 1) :=
    hsumm.comp_injective (fun a b h => Nat.add_right_cancel h)
  have htail_le :
      (∑' i : ℕ, 2 * x ^ (2 * (i + terms) + 1)
          / (2 * ((i + terms : ℕ) : ℝ) + 1))
        ≤ C * (1 - x * x)⁻¹ := by
    calc (∑' i : ℕ, 2 * x ^ (2 * (i + terms) + 1)
            / (2 * ((i + terms : ℕ) : ℝ) + 1))
        ≤ ∑' i : ℕ, C * (x * x) ^ i :=
          htail_summ.tsum_le_tsum hterm_le hgeo_summ
      _ = C * (1 - x * x)⁻¹ := by
          rw [tsum_mul_left,
            tsum_geometric_of_lt_one (mul_nonneg hx0 hx0) hxx_lt]
  have hupper_cast : (atanhUpper u terms : ℝ)
      = (atanhLower u terms : ℝ) + C * (1 - x * x)⁻¹ := by
    unfold atanhUpper
    dsimp only
    simp only [Rat.cast_add, Rat.cast_div, Rat.cast_mul, Rat.cast_pow,
      Rat.cast_ofNat, Rat.cast_natCast, Nat.cast_add, Nat.cast_mul,
      Nat.cast_one, Nat.cast_ofNat, ← hx, hC]
    rw [← div_div, div_eq_mul_inv]
  constructor
  · rw [hlower_cast]
    linarith [hdecomp, htail_nonneg]
  · rw [hupper_cast, hlower_cast]
    linarith [hdecomp, htail_le]

/-- L3.1: atanhLower bounds log ((1+u)/(1-u)) below. -/
theorem atanhLower_le_log {u : ℚ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (terms : ℕ) :
    (atanhLower u terms : ℝ)
      ≤ Real.log ((1 + (u : ℝ)) / (1 - (u : ℝ))) :=
  (atanh_bounds hu0 hu1 terms).1

/-- L3.2: atanhUpper bounds log ((1+u)/(1-u)) above. -/
theorem log_le_atanhUpper {u : ℚ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (terms : ℕ) :
    Real.log ((1 + (u : ℝ)) / (1 - (u : ℝ)))
      ≤ (atanhUpper u terms : ℝ) :=
  (atanh_bounds hu0 hu1 terms).2

/-- n < 2^n, proved locally to avoid a Mathlib name guess in
    the dyadic fuel argument. -/
private theorem nat_lt_two_pow (n : ℕ) : n < 2 ^ n := by
  induction n with
  | zero => norm_num
  | succ n ih =>
    -- Goal n + 1 < 2^(n+1) is n + 1 + 1 ≤ 2^(n+1) by definition.
    have h : n + 1 ≤ 2 ^ n := ih
    calc n + 1 + 1 ≤ 2 ^ n + 2 ^ n := by
          have hpos : 0 < 2 ^ n := pow_pos (by norm_num) n
          omega
      _ = 2 ^ (n + 1) := by rw [pow_succ]; ring

/-- Dyadic auxiliary invariant: pow2 = 2^a, pow2 ≤ p, and
    enough fuel (p ≤ a + fuel) imply the returned pair
    (a', pow2') satisfies pow2' = 2^a', pow2' ≤ p < 2*pow2'.
    Projection form throughout. -/
private theorem dyadicDecompAux_spec {p : ℕ} :
    ∀ (fuel a pow2 : ℕ), pow2 = 2 ^ a → pow2 ≤ p → p ≤ a + fuel →
      (dyadicDecompAux p fuel a pow2).2
          = 2 ^ (dyadicDecompAux p fuel a pow2).1
        ∧ (dyadicDecompAux p fuel a pow2).2 ≤ p
        ∧ p < 2 * (dyadicDecompAux p fuel a pow2).2 := by
  intro fuel
  induction fuel with
  | zero =>
    intro a pow2 hpow hle hfuel
    -- p ≤ a and 2^a = pow2 ≤ p ≤ a < 2^a: impossible.
    exfalso
    have h1 : p ≤ a := by omega
    have h2 := nat_lt_two_pow a
    omega
  | succ fuel ih =>
    intro a pow2 hpow hle hfuel
    unfold dyadicDecompAux
    split_ifs with h
    · exact ih (a + 1) (2 * pow2)
        (by rw [hpow, pow_succ]; ring) h (by omega)
    · exact ⟨hpow, hle, Nat.lt_of_not_ge h⟩

/-- L3.3: dyadic decomposition correctness. With
    (a, pow2) = dyadicDecomp p: pow2 = 2^a, pow2 ≤ p < 2*pow2.
    Projection form of the swarm128 let-pair statement. -/
theorem dyadicDecomp_spec {p : ℕ} (hp : 1 ≤ p) :
    (dyadicDecomp p).2 = 2 ^ (dyadicDecomp p).1
      ∧ (dyadicDecomp p).2 ≤ p
      ∧ p < 2 * (dyadicDecomp p).2 := by
  have h := dyadicDecompAux_spec p 0 1 rfl hp (by omega)
  simpa only [dyadicDecomp] using h

/-- L3.4 + L3.5 combined: logNatLower/logNatUpper bound
    Real.log p for p ≥ 1, any terms. Never quote at p = 0
    (Real.log 0 = 0 is convention, not math). -/
private theorem logNat_bounds {p terms : ℕ} (hp : 1 ≤ p) :
    (logNatLower p terms : ℝ) ≤ Real.log (p : ℝ)
      ∧ Real.log (p : ℝ) ≤ (logNatUpper p terms : ℝ) := by
  by_cases hp1 : p ≤ 1
  · have hp_eq : p = 1 := by omega
    subst hp_eq
    simp [logNatLower, logNatUpper]
  · push_neg at hp1
    obtain ⟨hpow_eq, hle, hlt⟩ := dyadicDecomp_spec hp
    set a : ℕ := (dyadicDecomp p).1 with ha
    set pow2 : ℕ := (dyadicDecomp p).2 with hpow2
    simp only [← ha, ← hpow2] at hpow_eq hle hlt
    have hpow2_pos : 1 ≤ pow2 := by
      rw [hpow_eq]
      exact pow_pos (by norm_num) a
    set u : ℚ := ((p - pow2 : ℕ) : ℚ) / ((p + pow2 : ℕ) : ℚ) with hu
    have hden_q : (0 : ℚ) < ((p + pow2 : ℕ) : ℚ) := by
      exact_mod_cast (by omega : 0 < p + pow2)
    have hu0 : 0 ≤ u := by
      rw [hu]
      positivity
    have hu1 : u < 1 := by
      rw [hu, div_lt_one hden_q]
      exact_mod_cast (by omega : p - pow2 < p + pow2)
    have hpR : (0 : ℝ) < (p : ℝ) := by
      exact_mod_cast (by omega : 0 < p)
    have hpow2R : (0 : ℝ) < (pow2 : ℝ) := by
      exact_mod_cast (by omega : 0 < pow2)
    have hppow2_ne : ((p : ℝ) + (pow2 : ℝ)) ≠ 0 := by positivity
    have hpow2R_ne : (pow2 : ℝ) ≠ 0 := ne_of_gt hpow2R
    have huR : (u : ℝ) = ((p : ℝ) - (pow2 : ℝ)) / ((p : ℝ) + (pow2 : ℝ)) := by
      simp only [hu, Rat.cast_div, Rat.cast_natCast, Nat.cast_sub hle,
        Nat.cast_add]
    have hratio : (1 + (u : ℝ)) / (1 - (u : ℝ)) = (p : ℝ) / (pow2 : ℝ) := by
      rw [huR]
      field_simp
      ring
    have hlogp : Real.log (p : ℝ)
        = (a : ℝ) * Real.log 2 + Real.log ((p : ℝ) / (pow2 : ℝ)) := by
      have h1 : Real.log (p : ℝ)
          = Real.log (pow2 : ℝ) + Real.log ((p : ℝ) / (pow2 : ℝ)) := by
        rw [← Real.log_mul hpow2R_ne (div_ne_zero (ne_of_gt hpR) hpow2R_ne)]
        congr 1
        field_simp
      have h2 : Real.log (pow2 : ℝ) = (a : ℝ) * Real.log 2 := by
        have hcast : (pow2 : ℝ) = (2 : ℝ) ^ a := by simp [hpow_eq]
        rw [hcast, Real.log_pow]
      rw [h1, h2]
    have hlog2_eq :
        Real.log ((1 + ((1 / 3 : ℚ) : ℝ)) / (1 - ((1 / 3 : ℚ) : ℝ)))
          = Real.log 2 := by
      congr 1
      norm_num
    obtain ⟨hu_lower, hu_upper⟩ := atanh_bounds hu0 hu1 terms
    rw [hratio] at hu_lower hu_upper
    obtain ⟨h3_lower, h3_upper⟩ :=
      atanh_bounds (u := 1 / 3) (by norm_num) (by norm_num) terms
    rw [hlog2_eq] at h3_lower h3_upper
    have hlower_cast : (logNatLower p terms : ℝ)
        = (a : ℝ) * (atanhLower (1 / 3) terms : ℝ)
          + (atanhLower u terms : ℝ) := by
      unfold logNatLower
      rw [if_neg (by omega : ¬ p ≤ 1)]
      dsimp only
      simp only [← ha, ← hpow2, ← hu, Rat.cast_add, Rat.cast_mul,
        Rat.cast_natCast]
    have hupper_cast : (logNatUpper p terms : ℝ)
        = (a : ℝ) * (atanhUpper (1 / 3) terms : ℝ)
          + (atanhUpper u terms : ℝ) := by
      unfold logNatUpper
      rw [if_neg (by omega : ¬ p ≤ 1)]
      dsimp only
      simp only [← ha, ← hpow2, ← hu, Rat.cast_add, Rat.cast_mul,
        Rat.cast_natCast]
    constructor
    · rw [hlower_cast, hlogp]
      exact add_le_add
        (mul_le_mul_of_nonneg_left h3_lower (Nat.cast_nonneg a)) hu_lower
    · rw [hupper_cast, hlogp]
      exact add_le_add
        (mul_le_mul_of_nonneg_left h3_upper (Nat.cast_nonneg a)) hu_upper

/-- L3.4: headline lower soundness. -/
theorem logNatLower_le_log {p : ℕ} (hp : 1 ≤ p) (terms : ℕ) :
    (logNatLower p terms : ℝ) ≤ Real.log (p : ℝ) :=
  (logNat_bounds hp).1

/-- L3.5: headline upper soundness. -/
theorem log_le_logNatUpper {p : ℕ} (hp : 1 ≤ p) (terms : ℕ) :
    Real.log (p : ℝ) ≤ (logNatUpper p terms : ℝ) :=
  (logNat_bounds hp).2

/-- Corollary consumed downstream: interval containment for
    m * log p only. This does NOT give endpoint-min domination
    of fAnalytic (F-dom); see swarm128 section 4. -/
theorem witness_log_interval (w : BDDFWitness) (terms : ℕ)
    (hp : 1 ≤ w.p) :
    (w.m : ℝ) * (logNatLower w.p terms : ℝ)
        ≤ (w.m : ℝ) * Real.log (w.p : ℝ)
      ∧ (w.m : ℝ) * Real.log (w.p : ℝ)
        ≤ (w.m : ℝ) * (logNatUpper w.p terms : ℝ) :=
  ⟨mul_le_mul_of_nonneg_left (logNatLower_le_log hp terms)
      (Nat.cast_nonneg w.m),
    mul_le_mul_of_nonneg_left (log_le_logNatUpper hp terms)
      (Nat.cast_nonneg w.m)⟩

end PoitouBDDF
