import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.ByContra
import Mathlib.Data.Real.Sqrt
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.Parity
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Data.Finset.Range
import Mathlib.Tactic.Push
import Mathlib.Tactic.Ring.RingNF

/- Round 11 BGK d=2 engine, Module A + determinant/lower-bound skeleton.
   H1: R_M(a) = b^2+b+1, M = 2*m0+1 odd, a smaller base.
   P = 2*a^m0, Q = 2*b+1, alpha = sqrt((a-1)/a), Lambda = P - alpha*Q.
   Proved: conjugate identity, 0 < Lambda <= 2/a^m0, Q <= 3*a^m0,
   and conditional lower bound: if Q1 odd, delta = C0P1 - alpha*Q1 with
   |delta| <= 1/6, C0 divisible by a^m0 with C0/a^m0 even, then
   (1/2)*a^(2*m0) <= |Q1|. Q1 odd / delta bound are Modules B/D, gated. -/

namespace GoormaghtighBGK

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

theorem repunit_three (y : ℕ) : repunit y 3 = y ^ 2 + y + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero] <;> ring

theorem sub_one_mul_repunit_add_one {b : ℕ} (hb : 1 ≤ b) (n : ℕ) :
    (b - 1) * repunit b n + 1 = b ^ n := by
  have h := geom_sum_mul_add (b - 1) n
  rw [Nat.sub_add_cancel hb] at h
  rw [mul_comm]
  exact h

/-- Pell identity from an H1 solution: `(2a^m0)^2 - (a-1)(2b+1)^2 = 3a+1`. -/
theorem pell_identity {a b m0 : ℕ} (ha : 2 ≤ a)
    (h : repunit a (2 * m0 + 1) = repunit b 3) :
    (2 * (a : ℤ) ^ m0) ^ 2 - ((a : ℤ) - 1) * (2 * (b : ℤ) + 1) ^ 2
      = 3 * (a : ℤ) + 1 := by
  have hgeom := sub_one_mul_repunit_add_one (by omega : 1 ≤ a) (2 * m0 + 1)
  rw [h, repunit_three] at hgeom
  have hZ : ((a : ℤ) - 1) * ((b : ℤ) ^ 2 + b + 1) + 1
      = (a : ℤ) ^ (2 * m0 + 1) := by
    have hcast := congrArg (fun n : ℕ => (n : ℤ)) hgeom
    rw [Nat.cast_sub (by omega : 1 ≤ a)] at hcast
    push_cast at hcast
    linarith [hcast]
  have hpow : (a : ℤ) ^ (2 * m0 + 1) = a * ((a : ℤ) ^ m0) ^ 2 := by
    rw [pow_succ, ← pow_mul]
    ring_nf
    rw [mul_comm]
  nlinarith [hZ, hpow]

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
  have hP : 0 < P := by positivity
  have hQ : 0 < Q := by positivity
  have hα2 : alpha ^ 2 = (a - 1 : ℝ) / a := by
    rw [Real.sq_sqrt]
    positivity
  have hα0 : 0 ≤ alpha := Real.sqrt_nonneg _
  have hpell := pell_identity ha h
  have hpellR : P ^ 2 - (a - 1 : ℝ) * Q ^ 2 = 3 * a + 1 := by
    have hcast := congrArg (fun n : ℤ => (n : ℝ)) hpell
    push_cast at hcast
    linarith [hcast]
  -- Conjugate product: (P - alpha Q)(P + alpha Q) = (3a+1)/a.
  have hconj : (P - alpha * Q) * (P + alpha * Q) = (3 * a + 1) / a := by
    have : (P - alpha * Q) * (P + alpha * Q)
        = P ^ 2 - alpha ^ 2 * Q ^ 2 := by ring
    rw [this, hα2]
    field_simp
    linarith [hpellR]
  have hsum : 0 < P + alpha * Q := by positivity
  have hpos : 0 < P - alpha * Q := by
    by_contra hc
    push_neg at hc
    have : (P - alpha * Q) * (P + alpha * Q) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hc hsum.le
    rw [hconj] at this
    have : (0 : ℝ) < (3 * a + 1) / a := by positivity
    linarith
  have hle : P - alpha * Q ≤ 2 / (a : ℝ) ^ m0 := by
    rw [← hconj]
    rw [div_le_iff₀ hsum]
    -- (3a+1)/a <= (2/a^m0)(P + alpha Q); P = 2a^m0 so RHS >= 4.
    have h1 : (3 * a + 1) / a ≤ 4 := by
      rw [div_le_iff₀ ha0]
      linarith
    have h2 : (4 : ℝ) ≤ 2 / (a : ℝ) ^ m0 * (P + alpha * Q) := by
      have hP' : P = 2 * (a : ℝ) ^ m0 := rfl
      have hpow : (0 : ℝ) < (a : ℝ) ^ m0 := by positivity
      rw [hP']
      rw [div_mul_eq_mul_div, le_div_iff₀ hpow]
      nlinarith [hα0, hQ, hpow]
    linarith
  have hQle : Q ≤ 3 * (a : ℝ) ^ m0 := by
    -- Q^2 = (P^2 - (3a+1))/(a-1) < P^2/(a-1) <= (3a^m0)^2 for a >= 2:
    -- P^2 = 4a^(2m0), need 4/(a-1) <= 9, true.
    have hQ2 : Q ^ 2 ≤ (3 * (a : ℝ) ^ m0) ^ 2 := by
      have hP2 : P ^ 2 = 4 * ((a : ℝ) ^ m0) ^ 2 := by ring
      have ha1 : (0 : ℝ) < a - 1 := by linarith
      have : (a - 1 : ℝ) * Q ^ 2 ≤ 4 * ((a : ℝ) ^ m0) ^ 2 := by
        linarith [hpellR, hP2]
      have h9 : (a - 1 : ℝ) * (3 * (a : ℝ) ^ m0) ^ 2
          ≥ 4 * ((a : ℝ) ^ m0) ^ 2 := by
        nlinarith [sq_nonneg ((a : ℝ) ^ m0), haR]
      nlinarith [this, h9, ha1, sq_nonneg Q,
        sq_nonneg (3 * (a : ℝ) ^ m0)]
    have := abs_le_of_sq_le_sq hQ2 (by positivity)
    linarith [abs_le.mp this |>.2]
  exact ⟨hpos, hle, hQle⟩

/-- Determinant lower bound skeleton (Modules B/D supply `hQ1odd`, `hdelta`).
    If `|delta| <= 1/6` then `(1/2) a^(2m0) <= |Q1|`. -/
theorem q1_lower_bound {a b m0 : ℕ} (ha : 2 ≤ a) (hm0 : 1 ≤ m0)
    (h : repunit a (2 * m0 + 1) = repunit b 3)
    (Q1 C0P1 : ℤ) (hQ1odd : Odd Q1)
    (hC0 : ∃ t : ℤ, C0P1 = (a : ℤ) ^ m0 * t ∧ Even t)
    (hdelta : |C0P1 - Real.sqrt ((a - 1 : ℝ) / a) * Q1| ≤ 1 / 6) :
    (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) ≤ |Q1| := by
  obtain ⟨hpos, hle, hQle⟩ := lambda_bounds ha h
  simp only [] at hpos hle hQle
  set P : ℝ := 2 * (a : ℝ) ^ m0 with hPdef
  set Q : ℝ := 2 * (b : ℝ) + 1 with hQdef
  set alpha : ℝ := Real.sqrt ((a - 1 : ℝ) / a) with hαdef
  obtain ⟨t, ht, ⟨u, hu⟩⟩ := hC0
  -- Determinant D = P*Q1 - C0P1*Q = a^m0 * (2*Q1 - t*Q), bracket even? No:
  -- t even, Q odd, Q1 odd => bracket = 2 mod 4, |bracket| >= 2.
  have hQodd : Odd (2 * (b : ℤ) + 1) := ⟨b, by ring⟩
  have hbracket : (2 : ℤ) ∣ 2 * Q1 - t * (2 * (b : ℤ) + 1)
      ∧ ¬ (4 : ℤ) ∣ 2 * Q1 - t * (2 * (b : ℤ) + 1) := by
    obtain ⟨v, hv⟩ := hQ1odd
    obtain ⟨w, hw⟩ := hQodd
    constructor
    · use Q1 - u * (2 * (b : ℤ) + 1)
      rw [hu]; ring
    · intro hdvd
      obtain ⟨z, hz⟩ := hdvd
      rw [hu, hv] at hz
      -- 2(2v+1) - 2u(2b+1) = 4z => divide 2: 2v+1 - u(2b+1) = 2z, parity.
      have : 2 * v + 1 - u * (2 * (b : ℤ) + 1) = 2 * z := by linarith [hz]
      have hpar : Odd (2 * v + 1 - u * (2 * (b : ℤ) + 1)) := by
        rcases Int.even_or_odd u with hu' | hu'
        · obtain ⟨u', rfl⟩ := hu'
          exact ⟨v - u' * (2 * (b : ℤ) + 1), by ring⟩
        · obtain ⟨u', rfl⟩ := hu'
          exact ⟨v - u' * (2 * (b : ℤ) + 1) - b, by ring⟩
      obtain ⟨z', hz'⟩ := hpar
      omega
  have hbracket_abs : (2 : ℝ) ≤ |2 * (Q1 : ℝ) - t * Q| := by
    have hne : 2 * Q1 - t * (2 * (b : ℤ) + 1) ≠ 0 := by
      intro hz
      apply hbracket.2
      rw [hz]
      exact dvd_zero 4
    have hdvd2 : (2 : ℤ) ∣ 2 * Q1 - t * (2 * (b : ℤ) + 1) := hbracket.1
    have habs : 2 ≤ |2 * Q1 - t * (2 * (b : ℤ) + 1)| :=
      Int.le_abs.mpr (Or.inr (by
        rcases lt_or_gt_of_ne hne with hlt | hgt
        · have : 2 * Q1 - t * (2 * (b : ℤ) + 1) ≤ -2 := by
            obtain ⟨z, hz⟩ := hdvd2
            omega
          exact this
        · obtain ⟨z, hz⟩ := hdvd2
          omega))
    have hcast : ((|2 * Q1 - t * (2 * (b : ℤ) + 1)| : ℤ) : ℝ)
        = |2 * (Q1 : ℝ) - t * Q| := by
      push_cast
      ring_nf
    have : (2 : ℝ) ≤ ((|2 * Q1 - t * (2 * (b : ℤ) + 1)| : ℤ) : ℝ) := by
      exact_mod_cast habs
    rwa [hcast] at this
  -- Lambda*Q1 - delta*Q = P*Q1 - C0P1*Q, absolute value >= 2 a^m0.
  have hdet : |(P - alpha * Q) * Q1
      - (C0P1 - alpha * Q1) * Q| ≥ 2 * (a : ℝ) ^ m0 := by
    have heq : (P - alpha * Q) * Q1 - (C0P1 - alpha * Q1) * Q
        = (a : ℝ) ^ m0 * (2 * (Q1 : ℝ) - t * Q) := by
      rw [ht]
      push_cast
      ring
    rw [heq, abs_mul]
    have hpow : |(a : ℝ) ^ m0| = (a : ℝ) ^ m0 := by
      rw [abs_of_pos (by positivity)]
    rw [hpow]
    have hpow0 : (0 : ℝ) ≤ (a : ℝ) ^ m0 := by positivity
    nlinarith [hbracket_abs, hpow0]
  -- Triangle: Lambda|Q1| >= 2a^m0 - |delta| Q >= 2a^m0 - (1/6)(3a^m0).
  have htri : (P - alpha * Q) * |Q1|
      ≥ 2 * (a : ℝ) ^ m0 - (1 / 6) * (3 * (a : ℝ) ^ m0) := by
    have h1 : |(P - alpha * Q) * Q1|
        ≥ 2 * (a : ℝ) ^ m0 - |(C0P1 - alpha * Q1) * Q| := by
      have := abs_sub_abs_le_abs_sub ((P - alpha * Q) * Q1)
        ((C0P1 - alpha * Q1) * Q)
      -- |x| - |y| <= |x - y| form:
      have h2 : |(P - alpha * Q) * Q1| - |(C0P1 - alpha * Q1) * Q|
          ≤ |(P - alpha * Q) * Q1 - (C0P1 - alpha * Q1) * Q| :=
        abs_sub_abs_le_abs_sub _ _
      linarith [hdet, h2]
    have h2 : |(C0P1 - alpha * Q1) * Q| ≤ (1 / 6) * (3 * (a : ℝ) ^ m0) := by
      rw [abs_mul]
      have hQabs : |Q| = Q := abs_of_pos (by positivity)
      rw [hQabs]
      have hQ0 : (0 : ℝ) ≤ Q := by positivity
      nlinarith [hdelta, hQle, hQ0, abs_nonneg (C0P1 - alpha * Q1 : ℝ)]
    have h3 : |(P - alpha * Q) * Q1| = (P - alpha * Q) * |Q1| := by
      rw [abs_mul, abs_of_pos hpos]
    linarith [h1, h2, h3]
  -- Divide by Lambda <= 2/a^m0.
  have hpow : (0 : ℝ) < (a : ℝ) ^ m0 := by positivity
  have hlam : (0 : ℝ) < P - alpha * Q := hpos
  have hgoal : (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0)
      = ((3 / 2 : ℝ) * (a : ℝ) ^ m0) / (2 / (a : ℝ) ^ m0) / 2
        + ((3 / 2 : ℝ) * (a : ℝ) ^ m0) / (2 / (a : ℝ) ^ m0) / 2 := by
    field_simp
    rw [← pow_add]
    ring_nf
  -- Simpler: (1/2)a^(2m0) * Lambda <= (1/2)a^(2m0) * (2/a^m0) = a^m0
  --   <= (3/2)a^m0 <= Lambda |Q1|, cancel Lambda > 0.
  have hmul : (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) * (P - alpha * Q)
      ≤ |Q1| * (P - alpha * Q) := by
    have hleft : (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) * (P - alpha * Q)
        ≤ (a : ℝ) ^ m0 := by
      have hpow2 : (a : ℝ) ^ (2 * m0) = ((a : ℝ) ^ m0) ^ 2 := by
        rw [← pow_mul]; ring_nf
      rw [hpow2]
      have hnn : (0 : ℝ) ≤ (1 / 2) * ((a : ℝ) ^ m0) ^ 2 := by positivity
      calc (1 / 2 : ℝ) * ((a : ℝ) ^ m0) ^ 2 * (P - alpha * Q)
          ≤ (1 / 2) * ((a : ℝ) ^ m0) ^ 2 * (2 / (a : ℝ) ^ m0) :=
            mul_le_mul_of_nonneg_left hle hnn
        _ = (a : ℝ) ^ m0 := by field_simp; ring
    have hright : (3 / 2 : ℝ) * (a : ℝ) ^ m0 ≤ |Q1| * (P - alpha * Q) := by
      have := htri
      rw [mul_comm] at this ⊢
      linarith [this, hpow]
    linarith [hleft, hright, hpow]
  exact le_of_mul_le_mul_right hmul hlam

#print axioms lambda_bounds
#print axioms q1_lower_bound

end GoormaghtighBGK
