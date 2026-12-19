import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Algebra.Order.Ring.Cast
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/- Round 13 BGK d=2 engine, Module A + determinant/lower-bound skeleton.
   H1: R_M(a) = b^2+b+1, M = 2*m0+1 odd, a smaller base.
   P = 2*a^m0, Q = 2*b+1, alpha = sqrt((a-1)/a), Lambda = P - alpha*Q.
   Proved: Pell identity a*(2*a^m0)^2 - (a-1)*(2*b+1)^2 = 3*a+1,
   conjugate identity, 0 < Lambda <= 2/a^m0, Q <= 3*a^m0, and conditional
   lower bound (1/2)*a^(2*m0) <= |Q1| under either:
     (1) Even t with non-proportionality 2*Q1 != t*(2*b+1), or
     (2) Odd Q1 with 4 | t.
   Modules B/D supply the divisibility/non-vanishing and delta bounds. -/

namespace GoormaghtighBGK

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

theorem repunit_three (y : ℕ) : repunit y 3 = y ^ 2 + y + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero]; ring

theorem sub_one_mul_repunit_add_one {b : ℕ} (hb : 1 ≤ b) (n : ℕ) :
    (b - 1) * repunit b n + 1 = b ^ n := by
  have h := geom_sum_mul_add (b - 1) n
  rw [Nat.sub_add_cancel hb] at h
  rw [mul_comm]
  exact h

/-- Pell identity from an H1 solution: `a*(2*a^m0)^2 - (a-1)*(2*b+1)^2 = 3*a+1`. -/
theorem pell_identity {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2 * m0 + 1) = repunit b 3) :
    (a : ℤ) * (2 * (a : ℤ) ^ m0) ^ 2 - ((a : ℤ) - 1) * (2 * (b : ℤ) + 1) ^ 2
      = 3 * (a : ℤ) + 1 := by
  have hgeom := sub_one_mul_repunit_add_one (by omega : 1 ≤ a) (2 * m0 + 1)
  rw [h, repunit_three] at hgeom
  have hZ : ((a : ℤ) - 1) * ((b : ℤ) ^ 2 + b + 1) + 1
      = (a : ℤ) ^ (2 * m0 + 1) := by
    have hcast := congrArg (fun n : ℕ => (n : ℤ)) hgeom
    push_cast [Nat.cast_sub (by omega : 1 ≤ a)] at hcast
    exact hcast
  have hpow : (a : ℤ) ^ (2 * m0 + 1) = (a : ℤ) * ((a : ℤ) ^ m0) ^ 2 := by
    rw [pow_succ, mul_comm 2 m0, pow_mul]
    ring
  linear_combination -4 * hZ - 4 * hpow

/-- Module A: `0 < Lambda <= 2 / a^m0` and `Q <= 3 * a^m0` over `ℝ`. -/
theorem lambda_bounds {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2 * m0 + 1) = repunit b 3) :
    let P : ℝ := 2 * (a : ℝ) ^ m0
    let Q : ℝ := 2 * (b : ℝ) + 1
    let alpha : ℝ := Real.sqrt ((a - 1 : ℝ) / a)
    0 < P - alpha * Q ∧ P - alpha * Q ≤ 2 / (a : ℝ) ^ m0
      ∧ Q ≤ 3 * (a : ℝ) ^ m0 := by
  intro P Q alpha
  have haR : (2 : ℝ) ≤ a := by exact_mod_cast ha
  have ha0 : (0 : ℝ) < a := by linarith
  have ha1 : (0 : ℝ) < a - 1 := by linarith
  have hP : 0 < P := by dsimp only [P]; positivity
  have hQ : 0 < Q := by dsimp only [Q]; positivity
  have hα2 : alpha ^ 2 = (a - 1 : ℝ) / a := by
    dsimp only [alpha]
    rw [Real.sq_sqrt]
    positivity
  have hα0 : 0 ≤ alpha := Real.sqrt_nonneg _
  have hpell := pell_identity ha h
  have hpellR : (a : ℝ) * P ^ 2 - (a - 1 : ℝ) * Q ^ 2 = 3 * a + 1 := by
    have hcast : (((a : ℤ) * (2 * (a : ℤ) ^ m0) ^ 2
        - ((a : ℤ) - 1) * (2 * (b : ℤ) + 1) ^ 2 : ℤ) : ℝ)
        = ((3 * (a : ℤ) + 1 : ℤ) : ℝ) := congrArg Int.cast hpell
    push_cast at hcast
    simpa only [P, Q] using hcast
  -- Conjugate product: (P - alpha Q)(P + alpha Q) = (3a+1)/a.
  have hconj : (P - alpha * Q) * (P + alpha * Q) = (3 * a + 1) / a := by
    have hdiff : (P - alpha * Q) * (P + alpha * Q)
        = P ^ 2 - alpha ^ 2 * Q ^ 2 := by ring
    rw [hdiff, hα2]
    have hane : (a : ℝ) ≠ 0 := ha0.ne'
    field_simp [hane]
    linear_combination hpellR
  have hsum : 0 < P + alpha * Q := by positivity
  have hpos : 0 < P - alpha * Q := by
    by_contra hc
    push Not at hc
    have : (P - alpha * Q) * (P + alpha * Q) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hc hsum.le
    rw [hconj] at this
    have : (0 : ℝ) < (3 * a + 1) / a := by positivity
    linarith
  have hle : P - alpha * Q ≤ 2 / (a : ℝ) ^ m0 := by
    have hmul : (P - alpha * Q) * (P + alpha * Q)
        ≤ (2 / (a : ℝ) ^ m0) * (P + alpha * Q) := by
      rw [hconj]
      have h1 : (3 * (a : ℝ) + 1) / a ≤ 4 := by
        rw [div_le_iff₀ ha0]
        linarith
      have h2 : (4 : ℝ) ≤ (2 / (a : ℝ) ^ m0) * (P + alpha * Q) := by
        have hpow : (0 : ℝ) < (a : ℝ) ^ m0 := by positivity
        have hP' : P = 2 * (a : ℝ) ^ m0 := rfl
        rw [hP', div_mul_eq_mul_div, le_div_iff₀ hpow]
        linarith [mul_nonneg hα0 hQ.le]
      linarith
    exact le_of_mul_le_mul_right hmul hsum
  have hQle : Q ≤ 3 * (a : ℝ) ^ m0 := by
    -- (a-1)*Q^2 = a*P^2 - (3a+1) <= 4*a*a^(2m0) <= 9*(a-1)*a^(2m0) for a >= 2.
    have hP2 : P ^ 2 = 4 * ((a : ℝ) ^ m0) ^ 2 := by dsimp only [P]; ring
    have h1 : (a - 1 : ℝ) * Q ^ 2 ≤ 4 * (a : ℝ) * ((a : ℝ) ^ m0) ^ 2 := by
      have h3 : (a - 1 : ℝ) * Q ^ 2
          = 4 * (a : ℝ) * ((a : ℝ) ^ m0) ^ 2 - (3 * a + 1) := by
        linear_combination -hpellR + (a : ℝ) * hP2
      linarith
    have h2 : 4 * (a : ℝ) * ((a : ℝ) ^ m0) ^ 2
        ≤ (a - 1 : ℝ) * (3 * (a : ℝ) ^ m0) ^ 2 := by
      have h5a : (0 : ℝ) ≤ 5 * a - 9 := by linarith
      have hdiff : (a - 1 : ℝ) * (3 * (a : ℝ) ^ m0) ^ 2
          - 4 * (a : ℝ) * ((a : ℝ) ^ m0) ^ 2
          = (5 * a - 9) * ((a : ℝ) ^ m0) ^ 2 := by ring
      have hnn : (0 : ℝ) ≤ (5 * a - 9) * ((a : ℝ) ^ m0) ^ 2 :=
        mul_nonneg h5a (sq_nonneg _)
      linarith
    have hQ2 : Q ^ 2 ≤ (3 * (a : ℝ) ^ m0) ^ 2 :=
      le_of_mul_le_mul_left (le_trans h1 h2) ha1
    have hsumQ : 0 < Q + 3 * (a : ℝ) ^ m0 := by linarith
    by_contra hc
    push Not at hc
    have hprod : 0 < (Q - 3 * (a : ℝ) ^ m0) * (Q + 3 * (a : ℝ) ^ m0) :=
      mul_pos (sub_pos.mpr hc) hsumQ
    linarith
  exact ⟨hpos, hle, hQle⟩

/-- Determinant lower bound skeleton (non-proportionality contract).
    If `C0P1 = a^m0 * t` with `Even t`, `2*Q1 != t*(2*b+1)`, and `|delta| <= 1/6`,
    then `(1/2) * a^(2*m0) <= |Q1|`. -/
theorem q1_lower_bound {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2 * m0 + 1) = repunit b 3)
    (Q1 C0P1 : ℤ)
    (hC0 : ∃ t : ℤ, C0P1 = (a : ℤ) ^ m0 * t ∧ Even t
      ∧ 2 * Q1 ≠ t * (2 * (b : ℤ) + 1))
    (hdelta : |(C0P1 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * Q1| ≤ 1 / 6) :
    (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) ≤ |(Q1 : ℝ)| := by
  obtain ⟨hpos, hle, hQle⟩ := lambda_bounds ha h
  set P : ℝ := 2 * (a : ℝ) ^ m0 with hPdef
  set Q : ℝ := 2 * (b : ℝ) + 1 with hQdef
  set alpha : ℝ := Real.sqrt ((a - 1 : ℝ) / a) with hαdef
  have ha0 : (0 : ℝ) < (a : ℝ) := by exact_mod_cast (by omega : 0 < a)
  have hpow : (0 : ℝ) < (a : ℝ) ^ m0 := by positivity
  have hQpos : (0 : ℝ) < Q := by rw [hQdef]; positivity
  obtain ⟨t, ht, ⟨u, hu⟩, hne_eq⟩ := hC0
  -- Bracket 2*Q1 - t*(2b+1) is a nonzero even integer, so |bracket| >= 2.
  have hdvd2 : (2 : ℤ) ∣ 2 * Q1 - t * (2 * (b : ℤ) + 1) := by
    use Q1 - u * (2 * (b : ℤ) + 1)
    rw [hu]; ring
  have hbracket_abs : (2 : ℝ) ≤ |2 * (Q1 : ℝ) - (t : ℝ) * Q| := by
    have habs : (2 : ℤ) ≤ |2 * Q1 - t * (2 * (b : ℤ) + 1)| := by
      obtain ⟨k, hk⟩ := hdvd2
      have hk0 : k ≠ 0 :=
        fun h0 => hne_eq (sub_eq_zero.mp (by rw [hk, h0, mul_zero]))
      rcases lt_or_gt_of_ne hk0 with hlt | hgt
      · rw [hk, abs_of_neg (by omega)]; omega
      · rw [hk, abs_of_pos (by omega)]; omega
    have hcast : ((|2 * Q1 - t * (2 * (b : ℤ) + 1)| : ℤ) : ℝ)
        = |2 * (Q1 : ℝ) - (t : ℝ) * Q| := by
      rw [Int.cast_abs]; congr 1; rw [hQdef]; push_cast; ring
    have hreal : (2 : ℝ) ≤ ((|2 * Q1 - t * (2 * (b : ℤ) + 1)| : ℤ) : ℝ) := by
      exact_mod_cast habs
    rwa [hcast] at hreal
  -- Lambda*Q1 - delta*Q = P*Q1 - C0P1*Q = a^m0 * (2*Q1 - t*Q), abs >= 2*a^m0.
  have hdet : |(P - alpha * Q) * (Q1 : ℝ)
      - ((C0P1 : ℝ) - alpha * (Q1 : ℝ)) * Q| ≥ 2 * (a : ℝ) ^ m0 := by
    have heq : (P - alpha * Q) * (Q1 : ℝ)
        - ((C0P1 : ℝ) - alpha * (Q1 : ℝ)) * Q
        = (a : ℝ) ^ m0 * (2 * (Q1 : ℝ) - (t : ℝ) * Q) := by
      have hC0R : (C0P1 : ℝ) = (a : ℝ) ^ m0 * (t : ℝ) := by exact_mod_cast ht
      rw [hC0R, hPdef]
      ring
    rw [heq, abs_mul, abs_of_pos hpow]
    linarith [mul_le_mul_of_nonneg_left hbracket_abs hpow.le]
  -- Triangle: Lambda*|Q1| >= 2*a^m0 - |delta|*Q >= (3/2)*a^m0.
  have htri : (3 / 2 : ℝ) * (a : ℝ) ^ m0 ≤ (P - alpha * Q) * |(Q1 : ℝ)| := by
    have h1 : |(P - alpha * Q) * (Q1 : ℝ)
        - ((C0P1 : ℝ) - alpha * (Q1 : ℝ)) * Q|
        ≤ |(P - alpha * Q) * (Q1 : ℝ)|
          + |((C0P1 : ℝ) - alpha * (Q1 : ℝ)) * Q| :=
      abs_sub _ _
    have h2 : |((C0P1 : ℝ) - alpha * (Q1 : ℝ)) * Q|
        ≤ (1 / 6) * (3 * (a : ℝ) ^ m0) := by
      rw [abs_mul, abs_of_pos hQpos]
      linarith [mul_le_mul_of_nonneg_right hdelta hQpos.le, hQle]
    have h3 : |(P - alpha * Q) * (Q1 : ℝ)| = (P - alpha * Q) * |(Q1 : ℝ)| := by
      rw [abs_mul, abs_of_pos hpos]
    linarith [hdet, h1, h2, h3]
  -- (1/2)*a^(2*m0)*Lambda <= a^m0 <= (3/2)*a^m0 <= |Q1|*Lambda, cancel Lambda > 0.
  have hmul : (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) * (P - alpha * Q)
      ≤ |(Q1 : ℝ)| * (P - alpha * Q) := by
    have hleft : (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) * (P - alpha * Q)
        ≤ (a : ℝ) ^ m0 := by
      have hpow2 : (a : ℝ) ^ (2 * m0) = ((a : ℝ) ^ m0) ^ 2 := by
        rw [mul_comm 2 m0, pow_mul]
      rw [hpow2]
      have hnn : (0 : ℝ) ≤ (1 / 2 : ℝ) * ((a : ℝ) ^ m0) ^ 2 := by positivity
      calc (1 / 2 : ℝ) * ((a : ℝ) ^ m0) ^ 2 * (P - alpha * Q)
          ≤ (1 / 2 : ℝ) * ((a : ℝ) ^ m0) ^ 2 * (2 / (a : ℝ) ^ m0) :=
            mul_le_mul_of_nonneg_left hle hnn
        _ = (a : ℝ) ^ m0 := by
            have hne : (a : ℝ) ^ m0 ≠ 0 := hpow.ne'
            field_simp [hne]
    have hright : (3 / 2 : ℝ) * (a : ℝ) ^ m0 ≤ |(Q1 : ℝ)| * (P - alpha * Q) := by
      rw [mul_comm |(Q1 : ℝ)| (P - alpha * Q)]
      exact htri
    linarith [hleft, hright, hpow]
  exact le_of_mul_le_mul_right hmul hpos

/-- Corollary (mod-4 contract): if `Odd Q1` and `4 | t`, non-vanishing is free. -/
theorem q1_lower_bound_of_four_dvd {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2 * m0 + 1) = repunit b 3)
    (Q1 C0P1 : ℤ) (hQ1odd : Odd Q1)
    (hC0 : ∃ t : ℤ, C0P1 = (a : ℤ) ^ m0 * t ∧ (4 : ℤ) ∣ t)
    (hdelta : |(C0P1 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * Q1| ≤ 1 / 6) :
    (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) ≤ |(Q1 : ℝ)| := by
  obtain ⟨t, ht, ⟨w, rfl⟩⟩ := hC0
  refine q1_lower_bound ha h Q1 C0P1 ⟨4 * w, ht, ⟨2 * w, by ring⟩, ?_⟩ hdelta
  intro heq
  obtain ⟨v, rfl⟩ := hQ1odd
  have hlin : 2 * (2 * v + 1) = 4 * (w * (2 * (b : ℤ) + 1)) := by
    rw [heq]; ring
  omega

#print axioms lambda_bounds
#print axioms q1_lower_bound
#print axioms q1_lower_bound_of_four_dvd

end GoormaghtighBGK
