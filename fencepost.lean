import Mathlib.Algebra.BigOperators.Group.Finset.Interval
import Mathlib.Algebra.Field.GeomSum
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.Order.Ring.Pow
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/- Fencepost theorem (Jay, 2026-12-16): R_{d+1}(y) = R_{2d+1}(x) has no
   solutions for d ≥ 3, x ≥ 2, y ≥ 2.  In n = d+1 form: R_n(y) = R_{2n-1}(x)
   has zero solutions for all n ≥ 4 — the infinite family (4,7), (5,9),
   (6,11), ...  Rational fenceposts y0 = x^2 + (x-1)/d < y < x^2 + x/d = y1
   would be forced, but d*y would lie strictly between d*x^2+x-1 and d*x^2+x.
   Lower fence: Bernoulli.  Upper fence: binomial truncation + defect bound.
   repunit defined exactly as upstream formal-conjectures. -/

namespace GoormaghtighFencepost

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

/-- Quadratic binomial truncation: `(1+t)^d ≥ 1 + d*t + (d(d-1)/2)*t^2`, `t ≥ 0`. -/
theorem quad_trunc {t : ℚ} (ht : 0 ≤ t) (d : ℕ) :
    1 + d * t + ((d : ℚ) * (d - 1) / 2) * t ^ 2 ≤ (1 + t) ^ d := by
  induction d with
  | zero => norm_num
  | succ d ih =>
    have h1 : (1 + d * t + ((d : ℚ) * (d - 1) / 2) * t ^ 2) * (1 + t)
        ≤ (1 + t) ^ d * (1 + t) :=
      mul_le_mul_of_nonneg_right ih (by positivity)
    have hdiff : (1 + d * t + ((d : ℚ) * (d - 1) / 2) * t ^ 2) * (1 + t)
        = (1 + (d + 1) * t + (((d : ℚ) + 1) * d / 2) * t ^ 2)
          + ((d : ℚ) * (d - 1) / 2) * t ^ 3 := by
      push_cast
      ring
    have hnonneg : (0 : ℚ) ≤ ((d : ℚ) * (d - 1) / 2) * t ^ 3 := by
      apply mul_nonneg _ (pow_nonneg ht 3)
      rcases Nat.eq_zero_or_pos d with rfl | hd
      · norm_num
      · have hd1 : (1 : ℚ) ≤ d := by exact_mod_cast hd
        nlinarith [Nat.cast_nonneg (α := ℚ) d]
    have h2 : (1 + t) ^ (d + 1) = (1 + t) ^ d * (1 + t) := by ring
    rw [h2]
    push_cast
    linarith [h1, hdiff, hnonneg]

/-- Defect bound: `∑_{s<k} (k-s) x^{2s+1} < x^{2k}` for `x ≥ 2`, `k ≥ 2`.
    With `k = d-1` this is the upper-fence defect sum. -/
theorem S_bound {x : ℚ} (hx : 2 ≤ x) : ∀ k : ℕ, 2 ≤ k →
    ∑ s ∈ Finset.range k, ((k : ℚ) - s) * x ^ (2 * s + 1) < x ^ (2 * k) := by
  intro k hk
  induction k, hk using Nat.le_induction with
  | base =>
    norm_num [Finset.sum_range_succ]
    nlinarith [hx, sq_nonneg x,
      mul_nonneg (show (0 : ℚ) ≤ x - 2 by linarith) (sq_nonneg x)]
  | succ k hk ih =>
    have hx0 : (0 : ℚ) < x := by linarith
    have hkey : x ^ 3 ≤ (x ^ 2 - 1) ^ 2 := by
      nlinarith [mul_nonneg (sq_nonneg x)
        (show (0 : ℚ) ≤ (x - 2) * (x + 1) by nlinarith)]
    have hsplit : ∑ s ∈ Finset.range (k + 1), (((k : ℚ) + 1) - s) * x ^ (2 * s + 1)
        = (∑ s ∈ Finset.range k, ((k : ℚ) - s) * x ^ (2 * s + 1))
          + ∑ s ∈ Finset.range (k + 1), x ^ (2 * s + 1) := by
      rw [Finset.sum_range_succ, Finset.sum_range_succ]
      have hterm : ∑ s ∈ Finset.range k, (((k : ℚ) + 1) - s) * x ^ (2 * s + 1)
          = (∑ s ∈ Finset.range k, ((k : ℚ) - s) * x ^ (2 * s + 1))
            + ∑ s ∈ Finset.range k, x ^ (2 * s + 1) := by
        rw [← Finset.sum_add_distrib]
        apply Finset.sum_congr rfl
        intro s _
        push_cast
        ring
      rw [hterm]
      push_cast
      ring
    have hgeom : ∑ s ∈ Finset.range (k + 1), x ^ (2 * s + 1)
        < x ^ (2 * k + 3) / (x ^ 2 - 1) := by
      have h5 : ∑ s ∈ Finset.range (k + 1), x ^ (2 * s + 1)
          = x * ((x ^ 2) ^ (k + 1) - 1) / (x ^ 2 - 1) := by
        have hterm : ∀ s ∈ Finset.range (k + 1), x ^ (2 * s + 1) = x * (x ^ 2) ^ s := by
          intro s _
          rw [pow_succ', ← pow_mul]
        rw [Finset.sum_congr rfl hterm, ← Finset.mul_sum,
          geom_sum_eq (show x ^ 2 ≠ 1 by nlinarith), mul_div_assoc]
      rw [h5]
      have hpos : (0 : ℚ) < x ^ 2 - 1 := by nlinarith
      rw [div_lt_iff₀ hpos, div_mul_cancel₀ _ (ne_of_gt hpos)]
      have e : x ^ (2 * k + 3) = x * x ^ (2 * k + 2) := by
        rw [show 2 * k + 3 = (2 * k + 2) + 1 from by omega, pow_succ']
      have e2 : (x ^ 2) ^ (k + 1) = x ^ (2 * k + 2) := by
        rw [← pow_mul]
        congr 1
      rw [e, e2]
      nlinarith [pow_pos hx0 (2 * k + 2), hx0]
    have hgoal : x ^ (2 * k) + x ^ (2 * k + 3) / (x ^ 2 - 1) ≤ x ^ (2 * (k + 1)) := by
      have hpos : (0 : ℚ) < x ^ 2 - 1 := by nlinarith
      have hfrac : x ^ 3 / (x ^ 2 - 1) ≤ x ^ 2 - 1 := by
        rw [div_le_iff₀ hpos]
        have e : (x ^ 2 - 1) * (x ^ 2 - 1) = (x ^ 2 - 1) ^ 2 := by ring
        linarith [hkey]
      have e1 : x ^ (2 * k + 3) / (x ^ 2 - 1) = x ^ (2 * k) * (x ^ 3 / (x ^ 2 - 1)) := by
        rw [show 2 * k + 3 = 2 * k + 3 from rfl, pow_add, mul_div_assoc]
      have e2 : x ^ (2 * (k + 1)) = x ^ (2 * k) * x ^ 2 := by
        rw [show 2 * (k + 1) = 2 * k + 2 from by ring, pow_add]
      rw [e1, e2]
      have hA : (0 : ℚ) ≤ x ^ (2 * k) := by positivity
      nlinarith [mul_le_mul_of_nonneg_left hfrac hA]
    have hgoal' : ∑ s ∈ Finset.range (k + 1), (((k : ℚ) + 1) - s) * x ^ (2 * s + 1)
        < x ^ (2 * (k + 1)) := by
      calc ∑ s ∈ Finset.range (k + 1), (((k : ℚ) + 1) - s) * x ^ (2 * s + 1)
          = (∑ s ∈ Finset.range k, ((k : ℚ) - s) * x ^ (2 * s + 1))
            + ∑ s ∈ Finset.range (k + 1), x ^ (2 * s + 1) := hsplit
        _ < x ^ (2 * k) + x ^ (2 * k + 3) / (x ^ 2 - 1) := add_lt_add ih hgeom
        _ ≤ x ^ (2 * (k + 1)) := hgoal
    have ecast : ((k + 1 : ℕ) : ℚ) = (k : ℚ) + 1 := by push_cast; ring
    rwa [ecast]

/-- Pairing identity: `R_{2d+1}(x) = 1 + ∑_{s<d} (x^{2s+1} + x^{2s+2})` over ℚ. -/
theorem pair_sum (x : ℚ) (d : ℕ) :
    ∑ i ∈ Finset.range (2 * d + 1), x ^ i
      = 1 + ∑ s ∈ Finset.range d, (x ^ (2 * s + 1) + x ^ (2 * s + 2)) := by
  induction d with
  | zero => norm_num
  | succ d ih =>
    have e : 2 * (d + 1) + 1 = (2 * d + 1) + 2 := by omega
    rw [e, Finset.sum_range_succ, Finset.sum_range_succ, ih,
      Finset.sum_range_succ]
    ring_nf

theorem repunit_cast (b k : ℕ) :
    (repunit b k : ℚ) = ∑ i ∈ Finset.range k, (b : ℚ) ^ i := by
  unfold repunit
  push_cast
  rfl

/-- Lower fence: `R_{d+1}(x^2 + (x-1)/d) < R_{2d+1}(x)` for `x ≥ 2`, `d ≥ 1`. -/
theorem lower_fence {x : ℚ} (hx : 2 ≤ x) {d : ℕ} (hd : 1 ≤ d) :
    ∑ r ∈ Finset.range (d + 1), (x ^ 2 + (x - 1) / d) ^ r
      < ∑ i ∈ Finset.range (2 * d + 1), x ^ i := by
  have hx0 : (0 : ℚ) < x := by linarith
  have hx0' : x ≠ 0 := ne_of_gt hx0
  have hd0 : (0 : ℚ) < d := by exact_mod_cast hd
  have hd0' : (d : ℚ) ≠ 0 := ne_of_gt hd0
  set u : ℚ := (x - 1) / x ^ 2 with hu
  have hu0 : 0 < u := by
    rw [hu]
    exact div_pos (by linarith) (by positivity)
  have hu1 : u < 1 := by
    rw [hu, div_lt_one (by positivity)]
    nlinarith
  have hud : u / d ≤ 1 := by
    rw [div_le_one hd0]
    calc u ≤ 1 := hu1.le
      _ ≤ d := by exact_mod_cast hd
  have hud0 : (0 : ℚ) ≤ u / d := div_nonneg hu0.le hd0.le
  have hy0 : x ^ 2 + (x - 1) / d = x ^ 2 * (1 + u / d) := by
    rw [hu]
    field_simp
  have hbern : 1 - u ≤ (1 - u / d) ^ d := by
    have h := one_add_mul_le_pow (a := -(u / d)) (by linarith) d
    have e : (d : ℚ) * (-(u / d)) = -u := by field_simp
    have e2 : (1 : ℚ) + -(u / d) = 1 - u / d := by ring
    simp only [e, e2] at h
    linarith
  have hprod : (1 - u) * (1 + u / d) ^ d ≤ 1 := by
    calc (1 - u) * (1 + u / d) ^ d
        ≤ (1 - u / d) ^ d * (1 + u / d) ^ d :=
          mul_le_mul_of_nonneg_right hbern (by positivity)
      _ = (1 - (u / d) ^ 2) ^ d := by rw [← mul_pow]; ring_nf
      _ ≤ 1 := by
          apply pow_le_one₀
          · nlinarith [mul_le_mul hud hud hud0 (by norm_num : (0 : ℚ) ≤ 1)]
          · nlinarith [sq_nonneg (u / d)]
  have hkey : (1 + u / d) ^ d < 1 + 1 / x := by
    have h1u : (0 : ℚ) < 1 - u := by linarith
    have hle : (1 + u / d) ^ d ≤ 1 / (1 - u) := by
      rw [le_div_iff₀ h1u]
      linarith [hprod]
    have hlt : 1 / (1 - u) < 1 + 1 / x := by
      have e : 1 - u = (x ^ 2 - x + 1) / x ^ 2 := by
        rw [hu]
        field_simp
        ring
      rw [e, div_div_eq_mul_div, one_mul,
        div_lt_iff₀ (show (0 : ℚ) < x ^ 2 - x + 1 by nlinarith [sq_nonneg (x - 1)])]
      have e2 : (1 + 1 / x) * (x ^ 2 - x + 1) = x ^ 2 + 1 / x := by
        field_simp
        ring
      rw [e2]
      have hpos : (0 : ℚ) < 1 / x := by positivity
      linarith
    linarith
  have hterm : ∀ s ∈ Finset.range d,
      (x ^ 2 + (x - 1) / d) ^ (s + 1) < x ^ (2 * s + 1) + x ^ (2 * s + 2) := by
    intro s hs
    rw [Finset.mem_range] at hs
    have hpow : (1 + u / d) ^ (s + 1) ≤ (1 + u / d) ^ d :=
      pow_le_pow_right₀ (by linarith) (by omega)
    have e1 : (x ^ 2 + (x - 1) / d) ^ (s + 1)
        = x ^ (2 * s + 2) * (1 + u / d) ^ (s + 1) := by
      rw [hy0, mul_pow, ← pow_mul]
      ring_nf
    rw [e1]
    calc x ^ (2 * s + 2) * (1 + u / d) ^ (s + 1)
        ≤ x ^ (2 * s + 2) * (1 + u / d) ^ d :=
          mul_le_mul_of_nonneg_left hpow (by positivity)
      _ < x ^ (2 * s + 2) * (1 + 1 / x) :=
          mul_lt_mul_of_pos_left hkey (by positivity)
      _ = x ^ (2 * s + 1) + x ^ (2 * s + 2) := by
          have e : x ^ (2 * s + 2) = x ^ (2 * s + 1) * x := by
            rw [show 2 * s + 2 = (2 * s + 1) + 1 from by omega, pow_succ]
          rw [e]
          field_simp
          ring
  rw [pair_sum, Finset.sum_range_succ']
  have hsum : ∑ s ∈ Finset.range d, (x ^ 2 + (x - 1) / d) ^ (s + 1)
      < ∑ s ∈ Finset.range d, (x ^ (2 * s + 1) + x ^ (2 * s + 2)) :=
    Finset.sum_lt_sum_of_nonempty (Finset.nonempty_range_iff.mpr (by omega)) hterm
  simp only [pow_zero]
  linarith

/-- Upper fence: `R_{d+1}(x^2 + x/d) > R_{2d+1}(x)` for `x ≥ 2`, `d ≥ 3`. -/
theorem upper_fence {x : ℚ} (hx : 2 ≤ x) {d : ℕ} (hd : 3 ≤ d) :
    ∑ i ∈ Finset.range (2 * d + 1), x ^ i
      < ∑ r ∈ Finset.range (d + 1), (x ^ 2 + x / d) ^ r := by
  have hx0 : (0 : ℚ) < x := by linarith
  have hx0' : x ≠ 0 := ne_of_gt hx0
  have hd0 : (0 : ℚ) < d := by exact_mod_cast (by omega : 0 < d)
  have hd0' : (d : ℚ) ≠ 0 := ne_of_gt hd0
  set t : ℚ := 1 / (d * x) with ht
  have ht0 : 0 ≤ t := by positivity
  have hy1 : x ^ 2 + x / d = x ^ 2 * (1 + t) := by
    rw [ht]
    field_simp
  have htop : x ^ (2 * d) + x ^ (2 * d - 1) + ((d : ℚ) - 1) / (2 * d) * x ^ (2 * d - 2)
      ≤ (x ^ 2 + x / d) ^ d := by
    have hq := quad_trunc ht0 d
    have e1 : (x ^ 2 + x / d) ^ d = x ^ (2 * d) * (1 + t) ^ d := by
      rw [hy1, mul_pow, ← pow_mul]
    rw [e1]
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hq (by positivity))
    have e2 : x ^ (2 * d) = x ^ (2 * d - 2) * x ^ 2 := by
      rw [← pow_add]; congr 1; omega
    have e3 : x ^ (2 * d - 1) = x ^ (2 * d - 2) * x := by
      rw [show 2 * d - 1 = (2 * d - 2) + 1 from by omega, pow_succ]
    have heq : x ^ (2 * d) * (1 + d * t + ((d : ℚ) * (d - 1) / 2) * t ^ 2)
        = x ^ (2 * d) + x ^ (2 * d - 1) + ((d : ℚ) - 1) / (2 * d) * x ^ (2 * d - 2) := by
      rw [e2, e3, ht]
      field_simp
    exact le_of_eq heq.symm
  have hmid : ∀ s ∈ Finset.range (d - 1),
      x ^ (2 * s + 2) + ((s : ℚ) + 1) / d * x ^ (2 * s + 1)
        ≤ (x ^ 2 + x / d) ^ (s + 1) := by
    intro s _
    have hb := one_add_mul_le_pow (a := t) (by linarith) (s + 1)
    have e1 : (x ^ 2 + x / d) ^ (s + 1) = x ^ (2 * s + 2) * (1 + t) ^ (s + 1) := by
      rw [hy1, mul_pow, ← pow_mul]
      ring_nf
    rw [e1]
    refine le_trans ?_ (mul_le_mul_of_nonneg_left hb (by positivity))
    have e : x ^ (2 * s + 2) = x ^ (2 * s + 1) * x := by
      rw [show 2 * s + 2 = (2 * s + 1) + 1 from by omega, pow_succ]
    have heq : x ^ (2 * s + 2) * (1 + ((s + 1 : ℕ) : ℚ) * t)
        = x ^ (2 * s + 2) + ((s : ℚ) + 1) / d * x ^ (2 * s + 1) := by
      rw [e, ht]
      push_cast
      field_simp
    exact le_of_eq heq.symm
  have hS := S_bound hx (d - 1) (by omega)
  rw [pair_sum]
  have hsplitR : ∑ r ∈ Finset.range (d + 1), (x ^ 2 + x / d) ^ r
      = 1 + (∑ s ∈ Finset.range (d - 1), (x ^ 2 + x / d) ^ (s + 1))
        + (x ^ 2 + x / d) ^ d := by
    have key : ∀ (f : ℕ → ℚ) (d : ℕ), 1 ≤ d →
        ∑ r ∈ Finset.range (d + 1), f r
          = f 0 + (∑ s ∈ Finset.range (d - 1), f (s + 1)) + f d := by
      intro f d hd
      obtain ⟨e, rfl⟩ : ∃ e, d = e + 1 := ⟨d - 1, by omega⟩
      simp only [Nat.add_sub_cancel]
      rw [Finset.sum_range_succ', Finset.sum_range_succ]
      ring
    rw [key _ d (by omega)]
    simp only [pow_zero]
  have hsplitL : 1 + ∑ s ∈ Finset.range d, (x ^ (2 * s + 1) + x ^ (2 * s + 2))
      = 1 + (∑ s ∈ Finset.range (d - 1), (x ^ (2 * s + 1) + x ^ (2 * s + 2)))
        + (x ^ (2 * d - 1) + x ^ (2 * d)) := by
    have e : d - 1 + 1 = d := by omega
    conv_lhs => rw [← e, Finset.sum_range_succ]
    have e1 : 2 * (d - 1) + 1 = 2 * d - 1 := by omega
    have e2 : 2 * (d - 1) + 2 = 2 * d := by omega
    rw [e1, e2]
    ring
  rw [hsplitR, hsplitL]
  have hmid_sum : ∑ s ∈ Finset.range (d - 1),
        (x ^ (2 * s + 2) + ((s : ℚ) + 1) / d * x ^ (2 * s + 1))
      ≤ ∑ s ∈ Finset.range (d - 1), (x ^ 2 + x / d) ^ (s + 1) :=
    Finset.sum_le_sum hmid
  have hdefect : ∑ s ∈ Finset.range (d - 1), (x ^ (2 * s + 1) + x ^ (2 * s + 2))
      < (∑ s ∈ Finset.range (d - 1),
          (x ^ (2 * s + 2) + ((s : ℚ) + 1) / d * x ^ (2 * s + 1)))
        + ((d : ℚ) - 1) / (2 * d) * x ^ (2 * d - 2) := by
    have hdiff : (∑ s ∈ Finset.range (d - 1),
            (x ^ (2 * s + 2) + ((s : ℚ) + 1) / d * x ^ (2 * s + 1)))
          + ((d : ℚ) - 1) / (2 * d) * x ^ (2 * d - 2)
          - ∑ s ∈ Finset.range (d - 1), (x ^ (2 * s + 1) + x ^ (2 * s + 2))
        = (((d : ℚ) - 1) / 2 * x ^ (2 * d - 2)
            - ∑ s ∈ Finset.range (d - 1), (((d - 1 : ℕ) : ℚ) - s) * x ^ (2 * s + 1)) / d := by
      rw [Finset.sum_add_distrib, Finset.sum_add_distrib]
      have hterm : ∀ s ∈ Finset.range (d - 1),
          ((s : ℚ) + 1) / d * x ^ (2 * s + 1)
            = x ^ (2 * s + 1) - (((d - 1 : ℕ) : ℚ) - s) * x ^ (2 * s + 1) / d := by
        intro s hs
        rw [Finset.mem_range] at hs
        have hcast : (((d - 1 : ℕ) : ℚ)) = (d : ℚ) - 1 := by
          rw [Nat.cast_sub (by omega)]
          norm_num
        rw [hcast]
        field_simp
        ring
      rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.sum_div]
      field_simp
      ring
    have hpos : (0 : ℚ) < ((d : ℚ) - 1) / 2 * x ^ (2 * d - 2)
        - ∑ s ∈ Finset.range (d - 1), (((d - 1 : ℕ) : ℚ) - s) * x ^ (2 * s + 1) := by
      have hd3 : (3 : ℚ) ≤ d := by exact_mod_cast hd
      have hxpow : (0 : ℚ) < x ^ (2 * d - 2) := pow_pos hx0 _
      have e : 2 * (d - 1) = 2 * d - 2 := by omega
      rw [e] at hS
      nlinarith [hS, hxpow, hd3]
    linarith [hdiff, div_pos hpos hd0]
  linarith [hmid_sum, htop, hdefect]

/-- **Fencepost theorem**: `R_{d+1}(y) ≠ R_{2d+1}(x)` for `d ≥ 3`, `x ≥ 2`, `y ≥ 2`.
    Equivalently `R_n(y) ≠ R_{2n-1}(x)` for all `n ≥ 4`: the family
    (4,7), (5,9), (6,11), ... has zero solutions. -/
theorem fencepost {d x y : ℕ} (hd : 3 ≤ d) (hx : 2 ≤ x) (hy : 2 ≤ y) :
    repunit y (d + 1) ≠ repunit x (2 * d + 1) := by
  intro h
  have hxq : (2 : ℚ) ≤ x := by exact_mod_cast hx
  have hyq : (0 : ℚ) ≤ y := by positivity
  have hdq : (0 : ℚ) < d := by exact_mod_cast (by omega : 0 < d)
  have hcast : ∑ r ∈ Finset.range (d + 1), (y : ℚ) ^ r
      = ∑ i ∈ Finset.range (2 * d + 1), (x : ℚ) ^ i := by
    have h2 := congrArg (fun n : ℕ => (n : ℚ)) h
    rwa [repunit_cast, repunit_cast] at h2
  have hlow := lower_fence hxq (by omega : 1 ≤ d)
  have hup := upper_fence hxq hd
  have hgt : x ^ 2 + ((x : ℚ) - 1) / d < y := by
    by_contra hc
    push Not at hc
    have hmono : ∑ r ∈ Finset.range (d + 1), (y : ℚ) ^ r
        ≤ ∑ r ∈ Finset.range (d + 1), (x ^ 2 + ((x : ℚ) - 1) / d) ^ r :=
      Finset.sum_le_sum fun r _ => pow_le_pow_left₀ hyq hc r
    linarith
  have hlt : (y : ℚ) < x ^ 2 + x / d := by
    by_contra hc
    push Not at hc
    have hmono : ∑ r ∈ Finset.range (d + 1), (x ^ 2 + (x : ℚ) / d) ^ r
        ≤ ∑ r ∈ Finset.range (d + 1), (y : ℚ) ^ r :=
      Finset.sum_le_sum fun r _ => pow_le_pow_left₀ (by positivity) hc r
    linarith
  have h1 : (d : ℚ) * x ^ 2 + x - 1 < d * y := by
    have hm := mul_lt_mul_of_pos_left hgt hdq
    field_simp at hm
    nlinarith [hm]
  have h2 : (d : ℚ) * y < d * x ^ 2 + x := by
    have hm := mul_lt_mul_of_pos_left hlt hdq
    field_simp at hm
    nlinarith [hm]
  have h1' : (d : ℤ) * x ^ 2 + x - 1 < d * y := by exact_mod_cast h1
  have h2' : (d : ℤ) * y < d * x ^ 2 + x := by exact_mod_cast h2
  omega

/-- n-form: `R_n(y) ≠ R_{2n-1}(x)` for all `n ≥ 4`, `x ≥ 2`, `y ≥ 2`. -/
theorem fencepost_n {n x y : ℕ} (hn : 4 ≤ n) (hx : 2 ≤ x) (hy : 2 ≤ y) :
    repunit y n ≠ repunit x (2 * n - 1) := by
  obtain ⟨d, rfl⟩ : ∃ d, n = d + 1 := ⟨n - 1, by omega⟩
  have e : 2 * (d + 1) - 1 = 2 * d + 1 := by omega
  rw [e]
  exact fencepost (by omega) hx hy

#print axioms fencepost
#print axioms fencepost_n

end GoormaghtighFencepost
