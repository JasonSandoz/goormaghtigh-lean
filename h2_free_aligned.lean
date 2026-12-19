import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Nat.Totient
import Mathlib.Data.Fintype.Card
import Mathlib.Data.Nat.Prime.Defs
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Algebra.Group.Units.Basic
import Mathlib.Data.Int.ModEq
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Push
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.LinearCombination
-- Concatenated after quad_ideal_bridge.lean and hensel_split_full.lean in
-- check assemblies (namespaces GoormaghtighQuadBridge / GoormaghtighHensel).

/-!
# H2 (3-digit vs even length) free kills and aligned collapse

Jay notation: `R_{2t}(a) = b^2 + b + 1`, `a` small base, `b` large base.
Proves, for `t ≥ 2` unless stated otherwise:
  1. `a` odd is impossible (parity).
  2. `a % 3 = 1` is impossible; `a % 3 = 2` forces `t` odd and `a % 9 ≠ 8`.
  3. `a - 1` a square is impossible (in particular `a = 2`).
  4. Aligned collapse: if `a^(2t) ∣ phi C (gammaElt a b)` (or the conjugate
     branch) on a solution with `3 ≤ a`, then `a - 1` is a square, hence
     impossible by (3).  In particular every prime power `a = p^e ≥ 3`
     is dead, with no Ramanujan--Nagell input.
-/

namespace GoormaghtighH2

open GoormaghtighQuadBridge GoormaghtighHensel

def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

theorem repunit_succ (a n : ℕ) : repunit a (n + 1) = repunit a n + a ^ n := by
  unfold repunit
  rw [Finset.sum_range_succ]

theorem repunit_add (a m n : ℕ) :
    repunit a (m + n) = repunit a m + a ^ m * repunit a n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [show m + (n + 1) = (m + n) + 1 by omega, repunit_succ, ih,
      repunit_succ]
    ring

theorem repunit_two_mul (a t : ℕ) :
    repunit a (2 * t) = repunit a t * (a ^ t + 1) := by
  rw [show 2 * t = t + t by omega, repunit_add]
  ring

/-- Quadratic form of an H2 solution, same shape as H1 with exponent `2t`. -/
theorem quad_eq_of_sol {a b t : ℕ}
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) :
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1) = 4 * (a : ℤ) ^ (2 * t) := by
  have hgeom : ((a : ℤ) - 1) * (repunit a (2 * t) : ℤ)
      = (a : ℤ) ^ (2 * t) - 1 := by
    unfold repunit
    rw [Nat.cast_sum]
    simp only [Nat.cast_pow]
    have h := geom_sum_mul (a : ℤ) (2 * t)
    linear_combination h
  rw [hsol] at hgeom
  push_cast at hgeom
  linear_combination 4 * hgeom

/-! ## 1. Parity kill -/

theorem even_repunit_of_odd {a t : ℕ} (ha : Odd a) :
    Even (repunit a (2 * t)) := by
  induction t with
  | zero => simp [repunit]
  | succ t ih =>
    rw [show 2 * (t + 1) = (2 * t + 1) + 1 by omega, repunit_succ,
      repunit_succ]
    obtain ⟨k, hk⟩ := ih
    have h1 : Odd (a ^ (2 * t)) := ha.pow
    have h2 : Odd (a ^ (2 * t + 1)) := ha.pow
    obtain ⟨k1, hk1⟩ := h1
    obtain ⟨k2, hk2⟩ := h2
    exact ⟨k + k1 + k2 + 1, by omega⟩

theorem not_odd_a {a b t : ℕ} (ha : Odd a)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) : False := by
  have hev := even_repunit_of_odd (t := t) ha
  rw [hsol] at hev
  have hbb : Even (b ^ 2 + b) := by
    have h : b ^ 2 + b = b * (b + 1) := by ring
    rw [h]
    exact Nat.even_mul_succ_self b
  obtain ⟨k, hk⟩ := hev
  obtain ⟨m, hm⟩ := hbb
  omega

/-! ## 2. Eisenstein mod-3 filter -/

/-- A number `≡ 2 (mod 3)` has a prime factor `≡ 2 (mod 3)`. -/
theorem exists_prime_mod_three_eq_two :
    ∀ n : ℕ, 1 < n → n % 3 = 2 →
      ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ p % 3 = 2 := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn hn3
    obtain ⟨p, hp, hpdvd⟩ := Nat.exists_prime_and_dvd (by omega : n ≠ 1)
    obtain ⟨m, hm⟩ := hpdvd
    have hp3 : p % 3 = 0 ∨ p % 3 = 1 ∨ p % 3 = 2 := by omega
    rcases hp3 with h0 | h1 | h2
    · exfalso
      have h3dvd : 3 ∣ p := Nat.dvd_of_mod_eq_zero h0
      have h3n : 3 ∣ n := dvd_trans h3dvd ⟨m, hm⟩
      rw [Nat.dvd_iff_mod_eq_zero] at h3n
      omega
    · have hm3 : m % 3 = 2 := by
        have hmod := Nat.mul_mod p m 3
        rw [← hm, hn3, h1] at hmod
        omega
      have hm1 : 1 < m := by
        rcases Nat.lt_trichotomy m 2 with h | h | h
        · interval_cases m <;> simp_all
        · omega
        · omega
      have hmn : m < n := by
        rw [hm]
        calc m = 1 * m := (Nat.one_mul m).symm
          _ < p * m := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      obtain ⟨q, hq, hqdvd, hq3⟩ := ih m hmn hm1 hm3
      exact ⟨q, hq, dvd_trans hqdvd ⟨p, by rw [hm]; ring⟩, hq3⟩
    · exact ⟨p, hp, ⟨m, hm⟩, h2⟩

/-- No prime `p ≡ 2 (mod 3)` divides `b^2 + b + 1`. -/
theorem not_prime_dvd_bsq {p b : ℕ} (hp : p.Prime) (hp3 : p % 3 = 2) :
    ¬ p ∣ b ^ 2 + b + 1 := by
  intro hdvd
  haveI : Fact p.Prime := ⟨hp⟩
  set x : ZMod p := (b : ZMod p) with hx
  have hxeq : x ^ 2 + x + 1 = 0 := by
    have h : ((b ^ 2 + b + 1 : ℕ) : ZMod p) = 0 :=
      (ZMod.natCast_eq_zero_iff _ _).mpr hdvd
    push_cast at h
    exact h
  have hx1 : x ≠ 1 := by
    intro h1
    rw [h1] at hxeq
    norm_num at hxeq
    have h3 : p ∣ 3 := (ZMod.natCast_eq_zero_iff 3 p).mp (by
      push_cast
      linear_combination hxeq)
    have hp_eq : p = 3 :=
      (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3
    omega
  have hx3 : x ^ 3 = 1 := by
    have h : x ^ 3 - 1 = (x - 1) * (x ^ 2 + x + 1) := by ring
    rw [hxeq, mul_zero] at h
    linear_combination h
  -- `x` is a unit of order exactly 3, so `3 ∣ p - 1`.
  set u : (ZMod p)ˣ := Units.mkOfMulEqOne x (-(x + 1)) (by
    linear_combination -hxeq) with hu
  have hu_pow : u ^ 3 = 1 := by
    apply Units.ext
    show x ^ 3 = 1
    exact hx3
  have hu_ne : u ≠ 1 := by
    intro h1
    apply hx1
    have h2 : (u : ZMod p) = 1 := by rw [h1]; rfl
    exact h2
  have hord : orderOf u = 3 := by
    have hdvd3 : orderOf u ∣ 3 := orderOf_dvd_iff_pow_eq_one.mpr hu_pow
    have hne1 : orderOf u ≠ 1 := by
      rw [Ne, orderOf_eq_one_iff]
      exact hu_ne
    have hle : orderOf u ≤ 3 := Nat.le_of_dvd (by norm_num) hdvd3
    interval_cases h : orderOf u <;> simp_all
  have hcard : orderOf u ∣ Fintype.card (ZMod p)ˣ :=
    orderOf_dvd_card
  rw [hord, ZMod.card_units_eq_totient, Nat.totient_prime hp] at hcard
  obtain ⟨k, hk⟩ := hcard
  omega

/-- Core mod-3 kill: if `a^t + 1 ≡ 2 (mod 3)` there is no H2 solution. -/
theorem not_sol_of_pow_add_one_mod_three {a b t : ℕ}
    (hmod : (a ^ t + 1) % 3 = 2)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) : False := by
  have hgt : 1 < a ^ t + 1 := by
    have : 0 < a ^ t := by
      rcases Nat.eq_zero_or_pos a with rfl | hpos
      · rcases t with _ | t
        · norm_num
        · simp at hmod
      · exact pow_pos hpos t
    omega
  obtain ⟨p, hp, hpdvd, hp3⟩ := exists_prime_mod_three_eq_two _ hgt hmod
  apply not_prime_dvd_bsq hp hp3
  rw [← hsol, repunit_two_mul]
  exact dvd_mul_of_dvd_right hpdvd _

theorem not_a_mod_three_eq_one {a b t : ℕ} (ha : a % 3 = 1)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) : False := by
  apply not_sol_of_pow_add_one_mod_three _ hsol
  have hpow : (a ^ t) % 3 = 1 := by
    rw [Nat.pow_mod, ha]
    norm_num
  omega

theorem odd_t_of_a_mod_three_eq_two {a b t : ℕ} (ha : a % 3 = 2)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) : Odd t := by
  by_contra ht
  rw [Nat.not_odd_iff_even] at ht
  obtain ⟨s, hs⟩ := ht
  apply not_sol_of_pow_add_one_mod_three _ hsol
  have hpow : (a ^ t) % 3 = 1 := by
    rw [hs, show s + s = 2 * s by omega, pow_mul, Nat.pow_mod]
    have h2 : (a ^ 2) % 3 = 1 := by
      rw [Nat.pow_mod, ha]
    rw [h2]
    norm_num
  omega

theorem not_a_mod_nine_eq_eight {a b t : ℕ} (ha : a % 9 = 8) (ht : Odd t)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) : False := by
  have h9dvd : 9 ∣ a ^ t + 1 := by
    have hmod : a ≡ -1 [ZMOD 9] := by
      rw [Int.modEq_iff_dvd]
      have ha9 : (a : ℤ) % 9 = 8 := by omega
      omega
    have hpow : (a : ℤ) ^ t ≡ (-1) ^ t [ZMOD 9] := hmod.pow t
    rw [ht.neg_one_pow] at hpow
    have hdvd : (9 : ℤ) ∣ (a : ℤ) ^ t + 1 := by
      rw [Int.modEq_iff_dvd] at hpow
      obtain ⟨k, hk⟩ := hpow
      exact ⟨-k, by linear_combination -hk⟩
    exact_mod_cast hdvd
  have h9bsq : 9 ∣ b ^ 2 + b + 1 := by
    rw [← hsol, repunit_two_mul]
    exact dvd_mul_of_dvd_right h9dvd _
  have h0 : ((b ^ 2 + b + 1 : ℕ) : ZMod 9) = 0 :=
    (ZMod.natCast_eq_zero_iff _ _).mpr h9bsq
  push_cast at h0
  have hdec : ∀ x : ZMod 9, x ^ 2 + x + 1 ≠ 0 := by decide
  exact hdec (b : ZMod 9) h0

/-! ## 3. Square `(a - 1)` kill -/

theorem not_square_a_sub_one {a b t : ℕ} (ha : 2 ≤ a) (ht : 2 ≤ t)
    {c : ℕ} (hc : a - 1 = c ^ 2)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) : False := by
  have hquad := quad_eq_of_sol hsol
  have hc1 : 1 ≤ c := by
    rcases Nat.eq_zero_or_pos c with rfl | hpos
    · simp at hc; omega
    · exact hpos
  have hfac : (2 * (a : ℤ) ^ t - c * (2 * b + 1))
      * (2 * (a : ℤ) ^ t + c * (2 * b + 1)) = 3 * a + 1 := by
    have hcZ : (a : ℤ) - 1 = (c : ℤ) ^ 2 := by
      have h : ((a - 1 : ℕ) : ℤ) = (c : ℤ) ^ 2 := by rw [hc]; push_cast; ring
      rwa [Nat.cast_sub (by omega : 1 ≤ a), Nat.cast_one] at h
    have hpow : ((a : ℤ) ^ t) ^ 2 = (a : ℤ) ^ (2 * t) := by
      rw [← pow_mul]; congr 1; omega
    linear_combination -hquad + 4 * hpow
      + ((2 * b + 1) ^ 2) * hcZ
  have haZ : (2 : ℤ) ≤ a := by exact_mod_cast ha
  have hpow_ge : (a : ℤ) ^ 2 ≤ (a : ℤ) ^ t :=
    pow_le_pow_right₀ (by omega : (1 : ℤ) ≤ a) ht
  have hsecond : 3 * (a : ℤ) + 1
      < 2 * (a : ℤ) ^ t + c * (2 * b + 1) := by
    have hcZ1 : (1 : ℤ) ≤ c := by exact_mod_cast hc1
    have hbZ : (0 : ℤ) ≤ b := by exact_mod_cast Nat.zero_le b
    nlinarith [hpow_ge, sq_nonneg ((a : ℤ) - 2)]
  have hsecond_pos : 0 < 2 * (a : ℤ) ^ t + c * (2 * b + 1) := by
    have : (0 : ℤ) < 3 * a + 1 := by positivity
    omega
  have hfirst_pos : 0 < 2 * (a : ℤ) ^ t - c * (2 * b + 1) := by
    by_contra hle
    push_neg at hle
    have hprod_nonpos : (2 * (a : ℤ) ^ t - c * (2 * b + 1))
        * (2 * (a : ℤ) ^ t + c * (2 * b + 1)) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg hle hsecond_pos.le
    rw [hfac] at hprod_nonpos
    have : (0 : ℤ) < 3 * a + 1 := by positivity
    omega
  have hprod_ge : 2 * (a : ℤ) ^ t + c * (2 * b + 1)
      ≤ (2 * (a : ℤ) ^ t - c * (2 * b + 1))
        * (2 * (a : ℤ) ^ t + c * (2 * b + 1)) := by
    have h1 : (1 : ℤ) ≤ 2 * (a : ℤ) ^ t - c * (2 * b + 1) := hfirst_pos
    nlinarith [hsecond_pos]
  rw [hfac] at hprod_ge
  omega

/-! ## 4. Norm of `gammaElt` on an H2 solution and aligned collapse -/

theorem norm_gammaElt_h2 {a b t : ℕ}
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) :
    QuadElt.norm (rOf a) (sOf a) (gammaElt a b)
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * t) := by
  have hquad := quad_eq_of_sol hsol
  have h4 := four_mul_norm (rOf a) (sOf a) (gammaElt a b)
  rw [trace_gammaElt, disc_eq, gammaElt_y] at h4
  have h4' : 4 * QuadElt.norm (rOf a) (sOf a) (gammaElt a b)
      = 4 * (((a : ℤ) - 1) * (a : ℤ) ^ (2 * t)) := by
    linear_combination h4 + ((a : ℤ) - 1) * hquad
  linarith

/-- Aligned collapse core: `a^(2t) ∣ phi C γ` with `N(γ) = (a-1)·a^(2t)`
forces an element of norm `a - 1`, hence `a - 1` is a square. -/
theorem aligned_sq_of_dvd_phi {a t : ℕ} (ha : 3 ≤ a) (ht : 1 ≤ t) {γ : QuadElt} {C : ℤ}
    (hN : QuadElt.norm (rOf a) (sOf a) γ = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * t))
    (hpoly : (a : ℤ) ^ (2 * t) ∣ polyA a C)
    (hcongr : (a : ℤ) ∣ C - root0 a)
    (hphi : (a : ℤ) ^ (2 * t) ∣ phi C γ) :
    ∃ c : ℕ, a - 1 = c ^ 2 := by
  set P := QuadElt.mul (rOf a) (sOf a) γ
    (powElt (rOf a) (sOf a) (alphaElt a) t) with hP
  have hP_pos : (a : ℤ) ^ (2 * t) ∣ phi C P :=
    dvd_phi_mul_left hpoly hphi _
  have hP_neg : (a : ℤ) ^ (2 * t) ∣ phi (conjRoot a C) P := by
    have hpoly_bar : (a : ℤ) ^ (2 * t) ∣ polyA a (conjRoot a C) := by
      rwa [polyA_conjRoot]
    have hα : ((a : ℤ) ^ 2) ^ t
        ∣ phi (conjRoot a C) (powElt (rOf a) (sOf a) (alphaElt a) t) := by
      have hpoly2 : ((a : ℤ) ^ 2) ^ t ∣ polyA a (conjRoot a C) := by
        rw [← pow_mul]
        exact hpoly_bar
      exact dvd_phi_pow_of_dvd t hpoly2
        (dvd_phi_conj_alphaElt_of_sq (dvd_refl a)
          (dvd_trans (pow_dvd_pow (a : ℤ) (by omega : 2 ≤ 2 * t)) hpoly)
          hcongr)
    rw [← pow_mul] at hα
    exact dvd_phi_mul_right hpoly_bar γ hα
  obtain ⟨η, hη⟩ := dvd_of_phi_both hP_pos hP_neg
    (isCoprime_pow_polyDerivA (dvd_refl a) hcongr (2 * t))
  have hη_norm : QuadElt.norm (rOf a) (sOf a) η = (a : ℤ) - 1 := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hη
    rw [hP] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, norm_alphaElt,
      QuadElt.norm_smul] at h1
    have ha0 : (a : ℤ) ≠ 0 := by
      have h3 : (3 : ℤ) ≤ a := by exact_mod_cast ha
      omega
    have hscale : ((a : ℤ) ^ (2 * t)) ^ 2
        * QuadElt.norm (rOf a) (sOf a) η
        = ((a : ℤ) ^ (2 * t)) ^ 2 * ((a : ℤ) - 1) := by
      have hp1 : ((a : ℤ) ^ (2 * t)) ^ 2 * ((a : ℤ) - 1)
          = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * t) * ((a : ℤ) ^ 2) ^ t := by
        rw [← pow_mul, pow_two]
        ring
      linear_combination -h1 + hp1
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero (2 * t) ha0)) hscale
  -- Norm `a - 1` forces `η.y = 0` since `4(a-1) < (a-1)(3a+1)`.
  have hηy : η.y = 0 := by
    have hD : disc (rOf a) (sOf a) < 0 := disc_neg ha
    apply eq_zero_of_sq_add_lt (x := QuadElt.trace (rOf a) η) hD
    have h4 := four_mul_norm (rOf a) (sOf a) η
    rw [hη_norm, disc_eq] at h4
    have ha3 : (3 : ℤ) ≤ a := by exact_mod_cast ha
    have hdisc : -disc (rOf a) (sOf a) = ((a : ℤ) - 1) * (3 * a + 1) := by
      rw [disc_eq]; ring
    rw [hdisc]
    have hprod : (0 : ℤ) < ((a : ℤ) - 1) * (3 * a - 3) :=
      mul_pos (by omega) (by omega)
    nlinarith [h4, hprod]
  have hηx : η.x ^ 2 = (a : ℤ) - 1 := by
    dsimp [QuadElt.norm] at hη_norm
    rw [hηy] at hη_norm
    linarith
  refine ⟨η.x.natAbs, ?_⟩
  have hcast : ((a - 1 : ℕ) : ℤ) = (η.x.natAbs : ℤ) ^ 2 := by
    rw [Nat.cast_sub (by omega : 1 ≤ a), Nat.cast_one, Int.natAbs_sq]
    exact hηx.symm
  exact_mod_cast hcast

/-- Aligned H2 solution (`+` branch) is impossible for `3 ≤ a`, `2 ≤ t`. -/
theorem aligned_impossible_pos {a b t : ℕ} (ha : 3 ≤ a) (ht : 2 ≤ t)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) {C : ℤ}
    (hpoly : (a : ℤ) ^ (2 * t) ∣ polyA a C)
    (hcongr : (a : ℤ) ∣ C - root0 a)
    (hphi : (a : ℤ) ^ (2 * t) ∣ phi C (gammaElt a b)) : False := by
  obtain ⟨c, hc⟩ := aligned_sq_of_dvd_phi ha (by omega) (norm_gammaElt_h2 hsol)
    hpoly hcongr hphi
  exact not_square_a_sub_one (by omega) ht hc hsol

/-- Aligned H2 solution (`-` branch) is impossible for `3 ≤ a`, `2 ≤ t`. -/
theorem aligned_impossible_neg {a b t : ℕ} (ha : 3 ≤ a) (ht : 2 ≤ t)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) {C : ℤ}
    (hpoly : (a : ℤ) ^ (2 * t) ∣ polyA a C)
    (hcongr : (a : ℤ) ∣ C - root0 a)
    (hphi : (a : ℤ) ^ (2 * t) ∣ phi (conjRoot a C) (gammaElt a b)) :
    False := by
  have hN : QuadElt.norm (rOf a) (sOf a) (QuadElt.conj (rOf a) (gammaElt a b))
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * t) := by
    rw [QuadElt.norm_conj]
    exact norm_gammaElt_h2 hsol
  have hphi' : (a : ℤ) ^ (2 * t)
      ∣ phi C (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj]
    exact hphi
  obtain ⟨c, hc⟩ := aligned_sq_of_dvd_phi ha (by omega) hN hpoly hcongr hphi'
  exact not_square_a_sub_one (by omega) ht hc hsol

/-- Prime dichotomy for H2, adapted from `gamma_split_at_prime`:
`p^(e·2t)` divides one branch of `phi (gammaElt a b)`. -/
theorem gamma_split_at_prime_h2 {a b t p e : ℕ} (hp : Nat.Prime p)
    (he : 1 ≤ e) (hpe : p ^ e ∣ a)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1)
    {C : ℤ} (hpoly : (p : ℤ) ^ (e * (2 * t)) ∣ polyA a C)
    (hcongr : (p : ℤ) ∣ C - root0 a) :
    (p : ℤ) ^ (e * (2 * t)) ∣ phi C (gammaElt a b) ∨
    (p : ℤ) ^ (e * (2 * t)) ∣ phi (conjRoot a C) (gammaElt a b) := by
  have hpa : p ∣ a := dvd_trans (dvd_pow_self p (by omega)) hpe
  have hcop : IsCoprime (p : ℤ) (polyDerivA a C) :=
    isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hpa)
      (polyDerivA_sub_dvd a hcongr)
  have hndvd : ¬ ((p : ℤ) ∣ polyDerivA a C * (gammaElt a b).y) := by
    rw [gammaElt_y, mul_one]
    exact not_dvd_of_isCoprime_prime hp hcop
  have hnorm : (p : ℤ) ^ (e * (2 * t))
      ∣ QuadElt.norm (rOf a) (sOf a) (gammaElt a b) := by
    rw [norm_gammaElt_h2 hsol]
    have hpeZ : (p : ℤ) ^ e ∣ (a : ℤ) := by exact_mod_cast hpe
    have hpow : (p : ℤ) ^ (e * (2 * t)) ∣ (a : ℤ) ^ (2 * t) := by
      rw [pow_mul]
      exact pow_dvd_pow_of_dvd hpeZ (2 * t)
    exact dvd_mul_of_dvd_right hpow _
  exact prime_pow_split_of_norm hp hnorm hpoly hndvd

/-- Every prime power `a = p^e ≥ 3` is dead on H2 (`2 ≤ t`), unconditionally. -/
theorem prime_power_impossible_h2 {a b t p e : ℕ} (ha : 3 ≤ a) (ht : 2 ≤ t)
    (hp : Nat.Prime p) (he : 1 ≤ e) (hape : a = p ^ e)
    (hsol : repunit a (2 * t) = b ^ 2 + b + 1) : False := by
  obtain ⟨C, hpoly, hcongr⟩ := hensel_lift (dvd_refl a) (2 * t)
  have hpa : p ∣ a := by
    rw [hape]; exact dvd_pow_self p (by omega)
  have hpe_a : p ^ e ∣ a := by rw [hape]
  have haZ : (a : ℤ) = (p : ℤ) ^ e := by exact_mod_cast hape
  have hpoly_p : (p : ℤ) ^ (e * (2 * t)) ∣ polyA a C := by
    rwa [haZ, ← pow_mul] at hpoly
  have hcongr_p : (p : ℤ) ∣ C - root0 a :=
    dvd_trans (by exact_mod_cast hpa : (p : ℤ) ∣ (a : ℤ)) hcongr
  rcases gamma_split_at_prime_h2 hp he hpe_a hsol hpoly_p hcongr_p with
    hpos | hneg
  · have hpos_a : (a : ℤ) ^ (2 * t) ∣ phi C (gammaElt a b) := by
      rwa [haZ, ← pow_mul]
    exact aligned_impossible_pos ha ht hsol hpoly hcongr hpos_a
  · have hneg_a : (a : ℤ) ^ (2 * t) ∣ phi (conjRoot a C) (gammaElt a b) := by
      rwa [haZ, ← pow_mul]
    exact aligned_impossible_neg ha ht hsol hpoly hcongr hneg_a

#print axioms not_odd_a
#print axioms not_a_mod_three_eq_one
#print axioms odd_t_of_a_mod_three_eq_two
#print axioms not_a_mod_nine_eq_eight
#print axioms not_square_a_sub_one
#print axioms prime_power_impossible_h2

end GoormaghtighH2
