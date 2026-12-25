/-
  Wall 2 concrete `t = 3` Chabauty–Coleman certificate (`namespace Wall2T3ColemanCert`).

  Standalone, Mathlib-only Lean 4 formalization of the unconditional, GRH-free
  `t = 3` certificate from `drafts/t3_coleman_pari.gp` and `drafts/t3_coleman_pari.log`:
    C_3 : v^2 = f_3(u) = u^5 + 4 u^4 + 16 u^3 + 64 u^2 + 256 u + 256
    (Goormaghtigh t = 3: u = 4 y, v = 16 (2 x + 1); hence C_3(ℚ) = {∞, (0, ±16)}
     eliminates all positive-integer Goormaghtigh solutions at t = 3.)

  What is proved unconditionally in Lean (0 `sorry`, 0 warnings, standard axioms only):
  - Mirrored Strassmann, finite-index annihilation, and `p ≥ 5` tail valuation core
    (from `wall2_coleman_strassmann.lean`, kept self-contained here).
  - Exact algebraic change of variables `t3_goormaghtigh_to_C3` and reduction
    `no_t3_goormaghtigh_of_C3_affine` (both sum form and `RawSol` form).
  - Unconditional `∀ u : ℚ, f3Q u ≠ 0` (no rational Weierstrass points) via mod-5
    reduction and coprime numerator/denominator clearing.
  - Good-prime discriminant checks at `p ∈ {5, 7, 11, 13, 37}`, torsion gcd = 1
    from `(#J(F_5), #J(F_7), #J(F_11), #J(F_13)) = (35, 120, 133, 208)`, and
    saturation valuation checks `v_r(#J(F_l)) = 1` implying `gcd(q, 208) = gcd(q, 120) = 1`.
  - Complete `#C_3(F_13) = 16` (15 affine + `∞`) and `#C_3(F_7) = 14` (13 affine + `∞`)
    enumerations, exact Weierstrass root classifications (`u = 2` mod 13, `u = 4` mod 7),
    and simplicity checks (`f3'(2) ≢ 0 mod 13`, `f3'(4) ≢ 0 mod 7`).
  - Kernel-verified Cantor/Mumford-divisor group law over `ZMod p`:
    * all 4 saturation witnesses `(#J(F_l) / r) * D_0 ≠ 0` for `(r, l) ∈ {(2,37),(3,7),(5,5),(13,13)}`
    * full `<D_0>` orbit enumeration in `J(F_13)` (`ord = 26`, deg-1 hits `[(1,0,3),(25,0,10)]`)
    * full `<D_0>` orbit enumeration in `J(F_7)`  (`ord = 24`, deg-1 hits `[(1,0,2),(12,4,0),(23,0,5)]`)
  - Exact PARI/GP annihilator orthogonality mod `13^8` and mod `7^8`, plus `ℤ_[p]`
    Strassmann unit theorems (`v_13(c_0) = v_13(c_1) = 0`, `v_7(c_0) = v_7(c_1) = 0`,
    and `v_7(c_0 + 4 c_1) = 0` at `W = (4, 0)`), lifted to any congruent `ℤ_[p]` values.
  - End-to-end Chabauty–Coleman theorems `t3_no_pos_goormaghtigh_of_cert_p13` and
    `t3_no_pos_goormaghtigh_of_cert_p7` wired to minimal explicit certificate structures
    `T3ColemanCertP13` and `T3ColemanCertP7` encapsulating the unformalized analytic
    Coleman-integral, `#J(F_p)`, and Abel–Jacobi / rank-≤-1 bridge obligations.
-/

import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Rat.Defs
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination

namespace Wall2T3ColemanCert

open scoped BigOperators

/-! ### Section 1: Self-contained Strassmann, finite-index annihilation, and tail core -/

/-- The prime `p` cast to `ℤ_[p]` is nonzero. -/
theorem prime_cast_ne_zero (p : ℕ) [hp : Fact p.Prime] : (p : ℤ_[p]) ≠ 0 := by
  intro h
  have hq : (p : ℚ_[p]) = 0 := by
    have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) h
    simpa using this
  exact Nat.cast_ne_zero.mpr hp.out.ne_zero hq

/-- Negation preserves non-divisibility by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_neg {p : ℕ} [Fact p.Prime] {x : ℤ_[p]}
    (hx : ¬ ((p : ℤ_[p]) ∣ x)) : ¬ ((p : ℤ_[p]) ∣ -x) := by
  intro h
  exact hx (by simpa using dvd_neg.mp h)

/-- An integer not divisible by `p` is not divisible by `p` in `ℤ_[p]`. -/
theorem not_dvd_p_of_int_not_dvd {p : ℕ} [Fact p.Prime] {a : ℤ}
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ (a : ℤ_[p])) := by
  intro h
  rw [← PadicInt.norm_lt_one_iff_dvd, PadicInt.norm_int_lt_one_iff_dvd] at h
  exact ha h

/-- Lifting non-divisibility by `p` across congruence mod `p` in `ℤ_[p]`. -/
theorem not_dvd_p_of_congr_int {p : ℕ} [Fact p.Prime] {x : ℤ_[p]} {a : ℤ}
    (hcongr : (p : ℤ_[p]) ∣ x - (a : ℤ_[p]))
    (ha : ¬ ((p : ℤ) ∣ a)) : ¬ ((p : ℤ_[p]) ∣ x) := by
  intro hx
  apply not_dvd_p_of_int_not_dvd (p := p) ha
  have hsub : (p : ℤ_[p]) ∣ x - (x - (a : ℤ_[p])) := dvd_sub hx hcongr
  simpa using hsub

/-- **Strassmann unique-zero lemma at `0`** (`m = 1` with known zero `F 0 = 0`). -/
theorem strassmann_unique_zero_at_zero {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {c₁ : ℤ_[p]}
    (_hF0 : F 0 = 0)
    (hF : ∀ w : ℤ_[p], F w = c₁ * w + R w)
    (hc₁ : ¬ ((p : ℤ_[p]) ∣ c₁))
    (hR : ∀ w : ℤ_[p], (p : ℤ_[p]) * w ∣ R w) :
    ∀ w : ℤ_[p], F w = 0 → w = 0 := by
  intro w hw
  rw [hF w] at hw
  obtain ⟨q, hq⟩ := hR w
  have hfac : w * (c₁ + (p : ℤ_[p]) * q) = 0 := by
    calc w * (c₁ + (p : ℤ_[p]) * q) = c₁ * w + (p : ℤ_[p]) * w * q := by ring
      _ = c₁ * w + R w := by rw [hq]
      _ = 0 := hw
  rcases mul_eq_zero.mp hfac with hw0 | hunit
  · exact hw0
  · exfalso
    apply hc₁
    refine ⟨-q, ?_⟩
    linear_combination hunit

/-- **Strassmann no-zero lemma (unit constant term)**. -/
theorem strassmann_no_zero_unit {p : ℕ} [Fact p.Prime]
    {F R : ℤ_[p] → ℤ_[p]} {c₀ : ℤ_[p]}
    (hF : ∀ w : ℤ_[p], F w = c₀ + R w)
    (hc₀ : ¬ ((p : ℤ_[p]) ∣ c₀))
    (hR : ∀ w : ℤ_[p], (p : ℤ_[p]) ∣ R w) :
    ∀ w : ℤ_[p], F w ≠ 0 := by
  intro w hw
  rw [hF w] at hw
  obtain ⟨q, hq⟩ := hR w
  apply hc₀
  refine ⟨-q, ?_⟩
  linear_combination hw - hq

/-- **Finite-index Chabauty–Coleman annihilation** over any field `K` of char `0`. -/
theorem annihilates_all_of_finite_index
    {J V K : Type*} [AddCommGroup J] [Field K] [CharZero K]
    [AddCommGroup V] [Module K V]
    (L : J →+ V) (r : ℕ) (D : Fin r → J)
    (hfin : ∀ x : J, ∃ (n : ℕ) (c : Fin r → ℤ), n ≠ 0 ∧ n • x = ∑ i, c i • D i)
    (ω : V →ₗ[K] K)
    (hω : ∀ i : Fin r, ω (L (D i)) = 0) :
    ∀ x : J, ω (L x) = 0 := by
  intro x
  obtain ⟨n, c, hn, hnx⟩ := hfin x
  have hmap : ω (L (n • x)) = ω (L (∑ i, c i • D i)) := by rw [hnx]
  rw [map_nsmul, map_nsmul, map_sum, map_sum] at hmap
  have hrhs : ∑ i : Fin r, ω (L (c i • D i)) = 0 := by
    refine Finset.sum_eq_zero ?_
    intro i _
    rw [map_zsmul, map_zsmul, hω i, smul_zero]
  rw [hrhs, nsmul_eq_mul] at hmap
  exact (mul_eq_zero.mp hmap).resolve_left (Nat.cast_ne_zero.mpr hn)

/-- For every `v ≥ 1`, `v + 3 ≤ 5 ^ v`. -/
theorem add_three_le_five_pow : ∀ v : ℕ, 1 ≤ v → v + 3 ≤ 5 ^ v
  | 0, hv => by omega
  | 1, _ => by norm_num
  | v + 2, _ => by
    have ih : v + 1 + 3 ≤ 5 ^ (v + 1) := add_three_le_five_pow (v + 1) (by omega)
    have hpow : 5 ^ (v + 2) = 5 * 5 ^ (v + 1) := by ring
    omega

/-- **Tail valuation bound (`k ≥ 2`, `p ≥ 5`)**: `k - padicValNat p k ≥ 2`. -/
theorem power_series_eval_tail_bound {p k : ℕ} (_hp : p.Prime) (hp5 : 5 ≤ p) (hk : 2 ≤ k) :
    2 ≤ k - padicValNat p k := by
  set v := padicValNat p k
  by_cases hv : v = 0
  · omega
  · have hv1 : 1 ≤ v := Nat.pos_of_ne_zero hv
    have hdvd : p ^ v ∣ k := pow_padicValNat_dvd
    have hle : p ^ v ≤ k := Nat.le_of_dvd (by omega) hdvd
    have h5le : 5 ^ v ≤ p ^ v := Nat.pow_le_pow_left hp5 v
    have hbound : v + 3 ≤ 5 ^ v := add_three_le_five_pow v hv1
    omega

/-- Helper: a natural number not divisible by `p` casts to a unit in `ℤ_[p]`. -/
theorem isUnit_natCast_of_not_dvd {p m : ℕ} [Fact p.Prime] (hm : ¬ p ∣ m) :
    IsUnit (m : ℤ_[p]) := by
  by_contra h
  rw [PadicInt.not_isUnit_iff] at h
  have h' : ‖((m : ℤ) : ℤ_[p])‖ < 1 := by simpa using h
  rw [PadicInt.norm_int_lt_one_iff_dvd] at h'
  exact hm (Int.natCast_dvd_natCast.mp h')

/-- Factor any nonzero `k : ℕ` in `ℤ_[p]` as `p ^ (padicValNat p k) * u` with `u` a unit. -/
theorem natCast_factor_padicVal {p k : ℕ} [Fact p.Prime] (hk : k ≠ 0) :
    ∃ u : ℤ_[p]ˣ, (k : ℤ_[p]) = (p : ℤ_[p]) ^ padicValNat p k * (u : ℤ_[p]) := by
  set v := padicValNat p k
  obtain ⟨m, hm⟩ := pow_padicValNat_dvd (p := p) (n := k)
  have hndvd : ¬ p ∣ m := by
    intro hpm
    have hpdvd : p ^ (v + 1) ∣ k := by
      rw [hm, pow_succ]
      exact mul_dvd_mul_left (p ^ v) hpm
    have hle : v + 1 ≤ v := (padicValNat_dvd_iff_le hk).mp hpdvd
    omega
  obtain ⟨u, hu⟩ := isUnit_natCast_of_not_dvd hndvd
  refine ⟨u, ?_⟩
  have hcast : (k : ℤ_[p]) = (p : ℤ_[p]) ^ v * (m : ℤ_[p]) := by
    rw [hm]; push_cast; ring
  rw [hcast, hu]

/-- For prime `p ≥ 5` and `k ≥ 2`, `(b / k) * p^k * w^k ∈ p^2 * w * ℤ_[p]`. -/
theorem padic_term_dvd_p_sq_mul_w {p k : ℕ} [hp : Fact p.Prime] (hp5 : 5 ≤ p) (hk : 2 ≤ k)
    (b w : ℤ_[p]) :
    ∃ t : ℤ_[p],
      (t : ℚ_[p]) = (b : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k
      ∧ (p : ℤ_[p]) ^ 2 * w ∣ t := by
  set v := padicValNat p k
  have hk0 : k ≠ 0 := by omega
  have h2 : 2 ≤ k - v := power_series_eval_tail_bound hp.out hp5 hk
  have hv_le : v ≤ k := by
    have hdvd : p ^ v ∣ k := pow_padicValNat_dvd
    have hpow_le : p ^ v ≤ k := Nat.le_of_dvd (Nat.pos_of_ne_zero hk0) hdvd
    have hv_lt : v < p ^ v := Nat.lt_pow_self hp.out.one_lt
    omega
  obtain ⟨u, hu⟩ := natCast_factor_padicVal (p := p) hk0
  refine ⟨(p : ℤ_[p]) ^ (k - v) * w ^ k * (b * (u⁻¹ : ℤ_[p]ˣ)), ?_, ?_⟩
  · have hpq : (p : ℚ_[p]) ≠ 0 := Nat.cast_ne_zero.mpr hp.out.ne_zero
    have huq : ((u : ℤ_[p]) : ℚ_[p]) ≠ 0 := by
      intro h
      exact u.ne_zero (Subtype.ext h)
    have hkq : (k : ℚ_[p]) = (p : ℚ_[p]) ^ v * ((u : ℤ_[p]) : ℚ_[p]) := by
      have := congrArg (fun x : ℤ_[p] => (x : ℚ_[p])) hu
      simpa using this
    have hsplit : (p : ℚ_[p]) ^ k = (p : ℚ_[p]) ^ (k - v) * (p : ℚ_[p]) ^ v := by
      rw [← pow_add, Nat.sub_add_cancel hv_le]
    have hu_inv : (((u⁻¹ : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) * ((u : ℤ_[p]) : ℚ_[p]) = 1 := by
      change (((u⁻¹ * u : ℤ_[p]ˣ) : ℤ_[p]) : ℚ_[p]) = 1
      simp
    rw [hkq, hsplit]
    push_cast
    field_simp [hpq, huq]
    linear_combination (w : ℚ_[p]) ^ k * (b : ℚ_[p]) * hu_inv
  · have hp_dvd : (p : ℤ_[p]) ^ 2 ∣ (p : ℤ_[p]) ^ (k - v) := pow_dvd_pow _ h2
    have hw_dvd : w ∣ w ^ k := dvd_pow_self w hk0
    exact dvd_trans (mul_dvd_mul hp_dvd hw_dvd) (dvd_mul_right _ _)

/-- Finite tail sum over indices `k ≥ 2` lies in `p^2 * w * ℤ_[p]` for any prime `p ≥ 5`. -/
theorem padic_tail_sum_dvd_p_sq_mul_w {p : ℕ} [Fact p.Prime] (hp5 : 5 ≤ p)
    (s : Finset ℕ) (hs : ∀ k ∈ s, 2 ≤ k) (b : ℕ → ℤ_[p]) (w : ℤ_[p]) :
    ∃ R : ℤ_[p],
      (((p : ℤ_[p]) ^ 2 * w * R : ℤ_[p]) : ℚ_[p]) =
        ∑ k ∈ s, (b k : ℚ_[p]) / (k : ℚ_[p]) * (p : ℚ_[p]) ^ k * (w : ℚ_[p]) ^ k := by
  classical
  induction s using Finset.induction_on with
  | empty => exact ⟨0, by simp⟩
  | @insert k s hks ih =>
    have hk2 : 2 ≤ k := hs k (Finset.mem_insert_self k s)
    obtain ⟨R₁, hR₁⟩ := ih (fun j hj => hs j (Finset.mem_insert_of_mem hj))
    obtain ⟨t, ht_eq, q, hq⟩ := padic_term_dvd_p_sq_mul_w hp5 hk2 (b k) w
    refine ⟨q + R₁, ?_⟩
    rw [Finset.sum_insert hks, ← hR₁, ← ht_eq, hq]
    push_cast
    ring

/-! ### Section 2: Curve `C_3`, Goormaghtigh `t = 3` reduction, and no rational Weierstrass points -/

/-- Defining polynomial of `C_3 : v^2 = f_3(u)` over `ℤ`. -/
def f3 (u : ℤ) : ℤ :=
  u ^ 5 + 4 * u ^ 4 + 16 * u ^ 3 + 64 * u ^ 2 + 256 * u + 256

/-- Formal derivative `f_3'(u)` over `ℤ`. -/
def f3Deriv (u : ℤ) : ℤ :=
  5 * u ^ 4 + 16 * u ^ 3 + 48 * u ^ 2 + 128 * u + 256

/-- Defining polynomial of `C_3 : v^2 = f_3(u)` over `ℚ`. -/
def f3Q (u : ℚ) : ℚ :=
  u ^ 5 + 4 * u ^ 4 + 16 * u ^ 3 + 64 * u ^ 2 + 256 * u + 256

/-- Defining polynomial of `C_3` reduced modulo `p`. -/
def f3Mod (p : ℕ) (u : ZMod p) : ZMod p :=
  u ^ 5 + 4 * u ^ 4 + 16 * u ^ 3 + 64 * u ^ 2 + 256 * u + 256

/-- Derivative `f_3'(u)` reduced modulo `p`. -/
def f3DerivMod (p : ℕ) (u : ZMod p) : ZMod p :=
  5 * u ^ 4 + 16 * u ^ 3 + 48 * u ^ 2 + 128 * u + 256

/-- Discriminant `disc(f_3) = 2^32 * 3^5 * 23` (from `t3_coleman_pari.log`). -/
def discF3 : ℤ := 2 ^ 32 * 3 ^ 5 * 23

instance instFactPrime5 : Fact (Nat.Prime 5) := ⟨Nat.prime_five⟩
instance instFactPrime7 : Fact (Nat.Prime 7) := ⟨by decide⟩
instance instFactPrime13 : Fact (Nat.Prime 13) := ⟨by decide⟩

/-- Exact change of variables mapping a Goormaghtigh `t = 3` solution `(x, y)` to
`(u, v) = (4 y, 16 (2 x + 1))` on `C_3 : v^2 = f_3(u)`. -/
theorem t3_goormaghtigh_to_C3 {x y : ℤ}
    (h : x ^ 2 + x + 1 = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5) :
    (16 * (2 * x + 1)) ^ 2 = f3 (4 * y) := by
  unfold f3
  linear_combination 1024 * h

/-- Rational version of `t3_goormaghtigh_to_C3`. -/
theorem t3_goormaghtigh_to_C3_Q {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i) :
    ((16 * (2 * (x : ℤ) + 1) : ℤ) : ℚ) ^ 2 = f3Q ((4 * (y : ℤ) : ℤ) : ℚ) := by
  have hz : ((x : ℤ) ^ 2 + (x : ℤ) + 1)
      = 1 + (y : ℤ) + (y : ℤ) ^ 2 + (y : ℤ) ^ 3 + (y : ℤ) ^ 4 + (y : ℤ) ^ 5 := by
    have : x ^ 2 + x + 1 = 1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5 := by
      simpa [Finset.sum_range_succ, add_assoc] using h
    exact_mod_cast this
  have hC3 : (16 * (2 * (x : ℤ) + 1)) ^ 2 = f3 (4 * (y : ℤ)) :=
    t3_goormaghtigh_to_C3 hz
  have hq := congrArg (fun z : ℤ => (z : ℚ)) hC3
  unfold f3 at hq
  unfold f3Q
  simpa using hq

/-- Both known affine points `(0, ±16)` lie on `C_3`. -/
theorem known_affine_pts_on_C3 : f3 0 = 16 ^ 2 ∧ f3 0 = (-16) ^ 2 := by
  unfold f3; norm_num

/-- If every rational affine point `(u, v)` on `C_3` has `u = 0`, then there is no
positive-integer Goormaghtigh solution at `t = 3` (sum form). -/
theorem no_t3_goormaghtigh_of_C3_affine
    (hC3 : ∀ u v : ℚ, v ^ 2 = f3Q u → u = 0)
    {x y : ℕ} (hy : 0 < y)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i) : False := by
  have hpt := t3_goormaghtigh_to_C3_Q h
  have hu0 : ((4 * (y : ℤ) : ℤ) : ℚ) = 0 := hC3 _ _ hpt
  have hy0 : (y : ℚ) = 0 := by
    have : (4 : ℚ) * (y : ℚ) = 0 := by simpa using hu0
    linarith
  exact (Nat.cast_ne_zero.mpr (Nat.ne_of_gt hy)) hy0

/-- Same elimination in the multiplied `RawSol` form `(y - 1) * (x^2 + x + 1) = y^6 - 1`. -/
theorem no_t3_raw_of_C3_affine
    (hC3 : ∀ u v : ℚ, v ^ 2 = f3Q u → u = 0)
    {x y : ℕ} (hy : 2 ≤ y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 6 - 1) : False := by
  have hgeom : (y - 1) * ∑ i ∈ Finset.range 6, y ^ i = y ^ 6 - 1 := by
    have h1 : 1 ≤ y := by omega
    have h16 : 1 ≤ y ^ 6 := Nat.one_le_pow 6 y (by omega)
    have hnat : (y - 1) * (1 + y + y ^ 2 + y ^ 3 + y ^ 4 + y ^ 5) = y ^ 6 - 1 := by
      zify [h1, h16]
      ring
    simpa [Finset.sum_range_succ, add_assoc] using hnat
  have hsum : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i :=
    Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) (h.trans hgeom.symm)
  exact no_t3_goormaghtigh_of_C3_affine hC3 (by omega) hsum

/-- `f_3` has no roots modulo `5`. -/
theorem f3Mod5_ne_zero : ∀ u : ZMod 5, f3Mod 5 u ≠ 0 := by decide

/-- Homogenized `f_3(a, b) ≡ 0 (mod 5)` forces `a ≡ b ≡ 0 (mod 5)`. -/
theorem f3HomMod5_eq_zero :
    ∀ a b : ZMod 5,
      a ^ 5 + 4 * a ^ 4 * b + 16 * a ^ 3 * b ^ 2 + 64 * a ^ 2 * b ^ 3
        + 256 * a * b ^ 4 + 256 * b ^ 5 = 0 → a = 0 ∧ b = 0 := by decide

/-- **Unconditional**: `f_3(u) ≠ 0` for all `u : ℚ` (so `C_3` has NO rational Weierstrass
points). Proved by clearing the reduced denominator and reducing modulo `5`. -/
theorem f3Q_ne_zero (u : ℚ) : f3Q u ≠ 0 := by
  intro hu
  set a : ℤ := u.num
  set b : ℤ := (u.den : ℤ)
  have hb_ne : b ≠ 0 := Int.natCast_ne_zero.mpr u.den_ne_zero
  have hbQ_ne : (b : ℚ) ≠ 0 := Int.cast_ne_zero.mpr hb_ne
  have hu_eq : u = (a : ℚ) / (b : ℚ) := (Rat.num_div_den u).symm
  have hhomQ : (a : ℚ) ^ 5 + 4 * (a : ℚ) ^ 4 * (b : ℚ) + 16 * (a : ℚ) ^ 3 * (b : ℚ) ^ 2
      + 64 * (a : ℚ) ^ 2 * (b : ℚ) ^ 3 + 256 * (a : ℚ) * (b : ℚ) ^ 4
      + 256 * (b : ℚ) ^ 5 = 0 := by
    rw [hu_eq] at hu
    unfold f3Q at hu
    field_simp [hbQ_ne] at hu
    linarith
  have hhomZ : a ^ 5 + 4 * a ^ 4 * b + 16 * a ^ 3 * b ^ 2
      + 64 * a ^ 2 * b ^ 3 + 256 * a * b ^ 4 + 256 * b ^ 5 = 0 := by
    exact_mod_cast hhomQ
  have hmod5 : (a : ZMod 5) ^ 5 + 4 * (a : ZMod 5) ^ 4 * (b : ZMod 5)
      + 16 * (a : ZMod 5) ^ 3 * (b : ZMod 5) ^ 2
      + 64 * (a : ZMod 5) ^ 2 * (b : ZMod 5) ^ 3
      + 256 * (a : ZMod 5) * (b : ZMod 5) ^ 4
      + 256 * (b : ZMod 5) ^ 5 = 0 := by
    have := congrArg (fun z : ℤ => (z : ZMod 5)) hhomZ
    simpa using this
  obtain ⟨ha5, hb5⟩ := f3HomMod5_eq_zero (a : ZMod 5) (b : ZMod 5) hmod5
  have hd_a : (5 : ℤ) ∣ a := (ZMod.intCast_zmod_eq_zero_iff_dvd a 5).mp ha5
  have hd_b : (5 : ℤ) ∣ b := (ZMod.intCast_zmod_eq_zero_iff_dvd b 5).mp hb5
  have hd_na : 5 ∣ a.natAbs := Int.natCast_dvd_natCast.mp (by simpa using hd_a)
  have hd_nb : 5 ∣ u.den := Int.natCast_dvd_natCast.mp hd_b
  have h5gcd : 5 ∣ Nat.gcd a.natAbs u.den := Nat.dvd_gcd hd_na hd_nb
  rw [u.reduced] at h5gcd
  norm_num at h5gcd

/-! ### Section 3: Good primes, torsion/saturation checks, `#C_3(F_p)`, and `J(F_p)` orbits -/

theorem good_prime_5  : ¬ ((5 : ℤ)  ∣ discF3) := by unfold discF3; norm_num
theorem good_prime_7  : ¬ ((7 : ℤ)  ∣ discF3) := by unfold discF3; norm_num
theorem good_prime_11 : ¬ ((11 : ℤ) ∣ discF3) := by unfold discF3; norm_num
theorem good_prime_13 : ¬ ((13 : ℤ) ∣ discF3) := by unfold discF3; norm_num
theorem good_prime_37 : ¬ ((37 : ℤ) ∣ discF3) := by unfold discF3; norm_num

def jCard5  : ℕ := 35
def jCard7  : ℕ := 120
def jCard11 : ℕ := 133
def jCard13 : ℕ := 208
def jCard37 : ℕ := 1530

/-- Torsion triviality arithmetic: `gcd(#J(F_5), #J(F_7), #J(F_11), #J(F_13)) = 1`. -/
theorem torsion_gcd_eq_one :
    Nat.gcd (Nat.gcd jCard5 jCard7) (Nat.gcd jCard11 jCard13) = 1 := by
  unfold jCard5 jCard7 jCard11 jCard13; decide

/-- `v_r(#J(F_l)) = 1` for the four saturation witnesses `(r, l) ∈ {(2,37),(3,7),(5,5),(13,13)}`. -/
theorem saturation_v1_checks :
    (2 ∣ jCard37 ∧ ¬ 4 ∣ jCard37) ∧
    (3 ∣ jCard7  ∧ ¬ 9 ∣ jCard7)  ∧
    (5 ∣ jCard5  ∧ ¬ 25 ∣ jCard5) ∧
    (13 ∣ jCard13 ∧ ¬ 169 ∣ jCard13) := by
  unfold jCard37 jCard7 jCard5 jCard13; norm_num

/-- Excluding `{2, 3, 5, 13}` from dividing `q` guarantees `gcd(q, 208) = gcd(q, 120) = 1`. -/
theorem sat_implies_coprime_p13_p7 {q : ℕ}
    (h2 : ¬ 2 ∣ q) (h3 : ¬ 3 ∣ q) (h5 : ¬ 5 ∣ q) (h13 : ¬ 13 ∣ q) :
    Nat.Coprime q jCard13 ∧ Nat.Coprime q jCard7 := by
  have c2  : Nat.Coprime q 2  := (Nat.prime_two.coprime_iff_not_dvd.mpr h2).symm
  have c3  : Nat.Coprime q 3  := (Nat.prime_three.coprime_iff_not_dvd.mpr h3).symm
  have c5  : Nat.Coprime q 5  := (Nat.prime_five.coprime_iff_not_dvd.mpr h5).symm
  have c13 : Nat.Coprime q 13 := (instFactPrime13.out.coprime_iff_not_dvd.mpr h13).symm
  constructor
  · have : jCard13 = 2 ^ 4 * 13 := by unfold jCard13; norm_num
    rw [this]
    exact Nat.Coprime.mul_right (c2.pow_right 4) c13
  · have : jCard7 = 2 ^ 3 * 3 * 5 := by unfold jCard7; norm_num
    rw [this]
    exact Nat.Coprime.mul_right (Nat.Coprime.mul_right (c2.pow_right 3) c3) c5

/-- Complete list of the 15 affine points of `C_3(F_13)`. -/
def affinePts13 : List (ZMod 13 × ZMod 13) :=
  [(0, 3), (0, 10), (1, 5), (1, 8), (2, 0), (3, 5), (3, 8),
   (5, 6), (5, 7), (9, 5), (9, 8), (10, 5), (10, 8), (12, 5), (12, 8)]

theorem affinePts13_complete :
    affinePts13.length = 15 ∧
    ∀ u v : ZMod 13, v ^ 2 = f3Mod 13 u ↔ (u, v) ∈ affinePts13 := by
  refine ⟨by decide, by decide⟩

theorem weierstrass13_iff : ∀ u : ZMod 13, f3Mod 13 u = 0 ↔ u = 2 := by decide
theorem weierstrass13_simple : f3DerivMod 13 2 ≠ 0 := by decide

theorem known_reduction_13 :
    (16 : ZMod 13) = 3 ∧ (-16 : ZMod 13) = 10 ∧
    ((0 : ZMod 13), (3 : ZMod 13)) ∈ affinePts13 ∧
    ((0 : ZMod 13), (10 : ZMod 13)) ∈ affinePts13 := by
  decide

/-- Complete list of the 13 affine points of `C_3(F_7)`. -/
def affinePts7 : List (ZMod 7 × ZMod 7) :=
  [(0, 2), (0, 5), (1, 3), (1, 4), (2, 3), (2, 4), (3, 3),
   (3, 4), (4, 0), (5, 3), (5, 4), (6, 3), (6, 4)]

theorem affinePts7_complete :
    affinePts7.length = 13 ∧
    ∀ u v : ZMod 7, v ^ 2 = f3Mod 7 u ↔ (u, v) ∈ affinePts7 := by
  refine ⟨by decide, by decide⟩

theorem weierstrass7_iff : ∀ u : ZMod 7, f3Mod 7 u = 0 ↔ u = 4 := by decide
theorem weierstrass7_simple : f3DerivMod 7 4 ≠ 0 := by decide

theorem known_reduction_7 :
    (16 : ZMod 7) = 2 ∧ (-16 : ZMod 7) = 5 ∧
    ((0 : ZMod 7), (2 : ZMod 7)) ∈ affinePts7 ∧
    ((0 : ZMod 7), (5 : ZMod 7)) ∈ affinePts7 ∧
    ((4 : ZMod 7), (0 : ZMod 7)) ∈ affinePts7 := by
  decide

/-! #### Witness-checked Cantor/Mumford-divisor arithmetic over `F_p` (kernel-verified) -/

section MumfordFp

/-- Little-endian polynomial over `ℕ` (coefficients reduced mod `p`). -/
abbrev Poly := List ℕ

/-- Reduced Mumford divisor `(a, b)` over `F_p`. -/
abbrev DivFp := Poly × Poly

/-- Explicit algebraic witness certifying `D1 + D2 = D3` in `J(C_3 / F_p)` via
pure polynomial identities (no division, no GCD, no fuel recursion). -/
structure CantorWitness where
  d   : Poly
  qa1 : Poly
  qa2 : Poly
  qb  : Poly
  g   : Poly
  s   : Poly
  qs1 : Poly
  qs2 : Poly
  c   : ℕ
  aq  : Poly
  q_b : Poly

structure CantorStep where
  D1 : DivFp
  D2 : DivFp
  D3 : DivFp
  w  : CantorWitness

structure ChainStep where
  k1 : ℕ
  k2 : ℕ
  k3 : ℕ
  st : CantorStep

def pTrim (p : ℕ) : Poly → Poly
  | [] => []
  | c :: cs =>
    match pTrim p cs with
    | [] => match c % p with | 0 => [] | r => [r]
    | rest => (c % p) :: rest

def pLast : Poly → ℕ
  | [] => 0
  | [x] => x
  | _ :: xs => pLast xs

def pAddGo (p : ℕ) : Poly → Poly → Poly
  | [], ys => ys
  | x :: xs, ys =>
    match ys with
    | [] => x :: xs
    | y :: ys' => ((x + y) % p) :: pAddGo p xs ys'

def pAdd (p : ℕ) (a b : Poly) : Poly :=
  pTrim p (pAddGo p a b)

def pSubGo (p : ℕ) : Poly → Poly → Poly
  | [], ys => ys.map (fun y => (p - y % p) % p)
  | x :: xs, ys =>
    match ys with
    | [] => (x % p) :: pSubGo p xs []
    | y :: ys' => ((x % p + p - y % p) % p) :: pSubGo p xs ys'

def pSub (p : ℕ) (a b : Poly) : Poly :=
  pTrim p (pSubGo p a b)

def pScale (p c : ℕ) (a : Poly) : Poly :=
  pTrim p (a.map (fun x => (c * x) % p))

def pMulGo (p : ℕ) (b : Poly) : Poly → Poly
  | [] => []
  | x :: xs => pAdd p (pScale p x b) (0 :: pMulGo p b xs)

def pMul (p : ℕ) (a b : Poly) : Poly :=
  pTrim p (pMulGo p b a)

def f3Poly (p : ℕ) : Poly :=
  pTrim p [256 % p, 256 % p, 64 % p, 16 % p, 4 % p, 1 % p]

def pEq (p : ℕ) (a b : Poly) : Bool :=
  pTrim p a == pTrim p b

def isMonic (p : ℕ) (a : Poly) : Bool :=
  pLast (pTrim p a) == 1

/-- Check that `D = (a, b)` is a reduced Mumford divisor shape (`a` monic,
`deg a ≤ 2`, `deg b < deg a`). -/
def validDivShape (p : ℕ) (D : DivFp) : Bool :=
  let at_ := pTrim p D.1
  let bt  := pTrim p D.2
  isMonic p at_ && (at_.length ≤ 3) && (bt.length < at_.length)

/-- Check all Cantor composition + reduction polynomial identities mod `p` for
`st.D1 + st.D2 = st.D3` (pure multiplication & equality, verified in kernel). -/
def verifyCantorStep (p : ℕ) (st : CantorStep) : Bool :=
  let fp := f3Poly p
  let (a1, b1) := st.D1
  let (a2, b2) := st.D2
  let (a3, b3) := st.D3
  let w := st.w
  validDivShape p st.D1 && validDivShape p st.D2 && validDivShape p st.D3 &&
  isMonic p w.d &&
  pEq p a1 (pMul p w.d w.qa1) &&
  pEq p a2 (pMul p w.d w.qa2) &&
  pEq p (pAdd p b1 b2) (pMul p w.d w.qb) &&
  pEq p w.g (pMul p w.qa1 w.qa2) &&
  pEq p (pSub p w.s b1) (pMul p w.qa1 w.qs1) &&
  pEq p (pSub p w.s b2) (pMul p w.qa2 w.qs2) &&
  (0 < w.c && w.c < p) &&
  pEq p (pSub p fp (pMul p w.s w.s)) (pMul p (pMul p w.g [w.c]) w.aq) &&
  (if (pTrim p w.g).length ≤ 3 then
     pEq p a3 w.g && pEq p b3 w.s
   else
     pEq p a3 w.aq && pEq p (pAdd p w.s b3) (pMul p a3 w.q_b))

def D0Fp (p : ℕ) : DivFp := ([0, 1], [16 % p])

def isZeroDiv (p : ℕ) (D : DivFp) : Bool :=
  (pTrim p D.1).length ≤ 1

/-- Check an orbit step list `D_1 = D_0, D_k + D_0 = D_{k+1}` ending at `0` with
no intermediate `0`. -/
def verifyOrbitGo (p : ℕ) (D0 : DivFp) (cur : DivFp) : List CantorStep → Bool
  | [] => false
  | [st] =>
    (st.D1 == cur) && (st.D2 == D0) && verifyCantorStep p st && isZeroDiv p st.D3
  | st :: rest =>
    (st.D1 == cur) && (st.D2 == D0) && verifyCantorStep p st &&
    !(isZeroDiv p st.D3) && verifyOrbitGo p D0 st.D3 rest

def verifyOrbit (p : ℕ) (steps : List CantorStep) : Bool :=
  verifyOrbitGo p (D0Fp p) (D0Fp p) steps

/-- Extract `(k, u_0, v_0)` for every degree-1 divisor `D_k = (u + a_0, v_0)` in the orbit. -/
def orbitDeg1HitsGo (p : ℕ) (k : ℕ) : List CantorStep → List (ℕ × ℕ × ℕ)
  | [] => []
  | st :: rest =>
    let here :=
      match pTrim p st.D1.1 with
      | [a0, _] => [(k, (p - a0) % p, match pTrim p st.D1.2 with | [] => 0 | v0 :: _ => v0 % p)]
      | _ => []
    here ++ orbitDeg1HitsGo p (k + 1) rest

def orbitDeg1Hits (p : ℕ) (steps : List CantorStep) : List (ℕ × ℕ × ℕ) :=
  orbitDeg1HitsGo p 1 steps

/-- Lookup a previously certified multiple `k * D_0` in a binary addition chain. -/
def chainLookup (k : ℕ) : List (ℕ × DivFp) → Option DivFp
  | [] => none
  | (j, D) :: rest => if j == k then some D else chainLookup k rest

def verifySatChainGo (p : ℕ) (env : List (ℕ × DivFp)) : List ChainStep → Option (List (ℕ × DivFp))
  | [] => some env
  | cs :: rest =>
    match chainLookup cs.k1 env, chainLookup cs.k2 env with
    | some D1, some D2 =>
      if (cs.k3 == cs.k1 + cs.k2) && (cs.st.D1 == D1) && (cs.st.D2 == D2) &&
         verifyCantorStep p cs.st then
        verifySatChainGo p ((cs.k3, cs.st.D3) :: env) rest
      else none
    | _, _ => none

/-- Verify a binary addition chain computing `target * D_0` and assert it is nonzero. -/
def verifySatChain (p target : ℕ) (chain : List ChainStep) : Bool :=
  match verifySatChainGo p [(1, D0Fp p)] chain with
  | none => false
  | some env =>
    match chainLookup target env with
    | none => false
    | some D => !(isZeroDiv p D)

/-- Complete 25-step Cantor orbit witness for `⟨D_0⟩` in `J(C_3 / F_13)` (`ord(D_0) = 26`). -/
def orbitSteps13 : List CantorStep :=
  [ ⟨([0, 1], [3]), ([0, 1], [3]), ([0, 0, 1], [3, 8]), ⟨[1], [0, 1], [0, 1], [6], [0, 0, 1], [3, 8], [8], [8], 1, [0, 3, 4, 1], []⟩⟩,
    ⟨([0, 0, 1], [3, 8]), ([0, 1], [3]), ([3, 4, 1], [10, 5]), ⟨[1], [0, 0, 1], [0, 1], [6, 8], [0, 0, 0, 1], [3, 8], [], [8], 1, [3, 4, 1], []⟩⟩,
    ⟨([3, 4, 1], [10, 5]), ([0, 1], [3]), ([3, 9, 1], [3, 5]), ⟨[1], [3, 4, 1], [0, 1], [0, 5], [0, 3, 4, 1], [3, 0, 2], [2], [0, 2], 1, [3, 9, 1], [2]⟩⟩,
    ⟨([3, 9, 1], [3, 5]), ([0, 1], [3]), ([6, 8, 1], [10, 8]), ⟨[1], [3, 9, 1], [0, 1], [6, 5], [0, 3, 9, 1], [3, 5], [], [5], 1, [6, 8, 1], []⟩⟩,
    ⟨([6, 8, 1], [10, 8]), ([0, 1], [3]), ([5, 8, 1], [2, 5]), ⟨[1], [6, 8, 1], [0, 1], [0, 8], [0, 6, 8, 1], [3, 3, 1], [1], [3, 1], 1, [5, 8, 1], [1]⟩⟩,
    ⟨([5, 8, 1], [2, 5]), ([0, 1], [3]), ([10, 10, 1], [12, 11]), ⟨[1], [5, 8, 1], [0, 1], [5, 5], [0, 5, 8, 1], [3, 4, 8], [8], [4, 8], 1, [10, 10, 1], [8]⟩⟩,
    ⟨([10, 10, 1], [12, 11]), ([0, 1], [3]), ([1, 11, 1], [0, 5]), ⟨[1], [10, 10, 1], [0, 1], [2, 11], [0, 10, 10, 1], [3, 2, 3], [3], [2, 3], 1, [1, 11, 1], [3]⟩⟩,
    ⟨([1, 11, 1], [0, 5]), ([0, 1], [3]), ([2, 10, 1], [3, 5]), ⟨[1], [1, 11, 1], [0, 1], [3, 5], [0, 1, 11, 1], [3, 12, 3], [3], [12, 3], 1, [2, 10, 1], [3]⟩⟩,
    ⟨([2, 10, 1], [3, 5]), ([0, 1], [3]), ([9, 7, 1], [10, 8]), ⟨[1], [2, 10, 1], [0, 1], [6, 5], [0, 2, 10, 1], [3, 5], [], [5], 1, [9, 7, 1], []⟩⟩,
    ⟨([9, 7, 1], [10, 8]), ([0, 1], [3]), ([7, 11, 1], [6, 12]), ⟨[1], [9, 7, 1], [0, 1], [0, 8], [0, 9, 7, 1], [3, 4, 5], [5], [4, 5], 1, [7, 11, 1], [5]⟩⟩,
    ⟨([7, 11, 1], [6, 12]), ([0, 1], [3]), ([3, 9, 1], [5]), ⟨[1], [7, 11, 1], [0, 1], [9, 12], [0, 7, 11, 1], [3, 11, 7], [7], [11, 7], 1, [3, 9, 1], [7]⟩⟩,
    ⟨([3, 9, 1], [5]), ([0, 1], [3]), ([2, 9, 1], []), ⟨[1], [3, 9, 1], [0, 1], [8], [0, 3, 9, 1], [3, 7, 8], [8], [7, 8], 1, [2, 9, 1], [8]⟩⟩,
    ⟨([2, 9, 1], []), ([0, 1], [3]), ([3, 9, 1], [8]), ⟨[1], [2, 9, 1], [0, 1], [3], [0, 2, 9, 1], [3, 7, 8], [8], [7, 8], 1, [3, 9, 1], [8]⟩⟩,
    ⟨([3, 9, 1], [8]), ([0, 1], [3]), ([7, 11, 1], [7, 1]), ⟨[1], [3, 9, 1], [0, 1], [11], [0, 3, 9, 1], [3, 11, 7], [7], [11, 7], 1, [7, 11, 1], [7]⟩⟩,
    ⟨([7, 11, 1], [7, 1]), ([0, 1], [3]), ([9, 7, 1], [3, 5]), ⟨[1], [7, 11, 1], [0, 1], [10, 1], [0, 7, 11, 1], [3, 4, 5], [5], [4, 5], 1, [9, 7, 1], [5]⟩⟩,
    ⟨([9, 7, 1], [3, 5]), ([0, 1], [3]), ([2, 10, 1], [10, 8]), ⟨[1], [9, 7, 1], [0, 1], [6, 5], [0, 9, 7, 1], [3, 5], [], [5], 1, [2, 10, 1], []⟩⟩,
    ⟨([2, 10, 1], [10, 8]), ([0, 1], [3]), ([1, 11, 1], [0, 8]), ⟨[1], [2, 10, 1], [0, 1], [0, 8], [0, 2, 10, 1], [3, 12, 3], [3], [12, 3], 1, [1, 11, 1], [3]⟩⟩,
    ⟨([1, 11, 1], [0, 8]), ([0, 1], [3]), ([10, 10, 1], [1, 2]), ⟨[1], [1, 11, 1], [0, 1], [3, 8], [0, 1, 11, 1], [3, 2, 3], [3], [2, 3], 1, [10, 10, 1], [3]⟩⟩,
    ⟨([10, 10, 1], [1, 2]), ([0, 1], [3]), ([5, 8, 1], [11, 8]), ⟨[1], [10, 10, 1], [0, 1], [4, 2], [0, 10, 10, 1], [3, 4, 8], [8], [4, 8], 1, [5, 8, 1], [8]⟩⟩,
    ⟨([5, 8, 1], [11, 8]), ([0, 1], [3]), ([6, 8, 1], [3, 5]), ⟨[1], [5, 8, 1], [0, 1], [1, 8], [0, 5, 8, 1], [3, 3, 1], [1], [3, 1], 1, [6, 8, 1], [1]⟩⟩,
    ⟨([6, 8, 1], [3, 5]), ([0, 1], [3]), ([3, 9, 1], [10, 8]), ⟨[1], [6, 8, 1], [0, 1], [6, 5], [0, 6, 8, 1], [3, 5], [], [5], 1, [3, 9, 1], []⟩⟩,
    ⟨([3, 9, 1], [10, 8]), ([0, 1], [3]), ([3, 4, 1], [3, 8]), ⟨[1], [3, 9, 1], [0, 1], [0, 8], [0, 3, 9, 1], [3, 0, 2], [2], [0, 2], 1, [3, 4, 1], [2]⟩⟩,
    ⟨([3, 4, 1], [3, 8]), ([0, 1], [3]), ([0, 0, 1], [10, 5]), ⟨[1], [3, 4, 1], [0, 1], [6, 8], [0, 3, 4, 1], [3, 8], [], [8], 1, [0, 0, 1], []⟩⟩,
    ⟨([0, 0, 1], [10, 5]), ([0, 1], [3]), ([0, 1], [10]), ⟨[0, 1], [0, 1], [1], [5], [0, 1], [10], [8], [7], 1, [9, 12, 3, 4, 1], []⟩⟩,
    ⟨([0, 1], [10]), ([0, 1], [3]), ([1], []), ⟨[0, 1], [1], [1], [], [1], [], [3], [10], 1, [9, 9, 12, 3, 4, 1], []⟩⟩ ]

/-- Complete 23-step Cantor orbit witness for `⟨D_0⟩` in `J(C_3 / F_7)` (`ord(D_0) = 24`). -/
def orbitSteps7 : List CantorStep :=
  [ ⟨([0, 1], [2]), ([0, 1], [2]), ([0, 0, 1], [2, 1]), ⟨[1], [0, 1], [0, 1], [4], [0, 0, 1], [2, 1], [1], [1], 1, [0, 2, 4, 1], []⟩⟩,
    ⟨([0, 0, 1], [2, 1]), ([0, 1], [2]), ([2, 4, 1], [5, 6]), ⟨[1], [0, 0, 1], [0, 1], [4, 1], [0, 0, 0, 1], [2, 1], [], [1], 1, [2, 4, 1], []⟩⟩,
    ⟨([2, 4, 1], [5, 6]), ([0, 1], [2]), ([2, 3, 1], [2, 6]), ⟨[1], [2, 4, 1], [0, 1], [0, 6], [0, 2, 4, 1], [2, 0, 2], [2], [0, 2], 1, [2, 3, 1], [2]⟩⟩,
    ⟨([2, 3, 1], [2, 6]), ([0, 1], [2]), ([4, 1, 1], [5, 1]), ⟨[1], [2, 3, 1], [0, 1], [4, 6], [0, 2, 3, 1], [2, 6], [], [6], 1, [4, 1, 1], []⟩⟩,
    ⟨([4, 1, 1], [5, 1]), ([0, 1], [2]), ([6, 2, 1], [4]), ⟨[1], [4, 1, 1], [0, 1], [0, 1], [0, 4, 1, 1], [2, 2, 1], [1], [2, 1], 1, [6, 2, 1], [1]⟩⟩,
    ⟨([6, 2, 1], [4]), ([0, 1], [2]), ([5, 5, 1], [1, 6]), ⟨[1], [6, 2, 1], [0, 1], [6], [0, 6, 2, 1], [2, 4, 2], [2], [4, 2], 1, [5, 5, 1], [2]⟩⟩,
    ⟨([5, 5, 1], [1, 6]), ([0, 1], [2]), ([5, 4, 1], [6, 5]), ⟨[1], [5, 5, 1], [0, 1], [3, 6], [0, 5, 5, 1], [2, 0, 3], [3], [0, 3], 1, [5, 4, 1], [3]⟩⟩,
    ⟨([5, 4, 1], [6, 5]), ([0, 1], [2]), ([3, 3, 1], [4]), ⟨[1], [5, 4, 1], [0, 1], [1, 5], [0, 5, 4, 1], [2, 6, 2], [2], [6, 2], 1, [3, 3, 1], [2]⟩⟩,
    ⟨([3, 3, 1], [4]), ([0, 1], [2]), ([4, 6, 1], [0, 5]), ⟨[1], [3, 3, 1], [0, 1], [6], [0, 3, 3, 1], [2, 5, 4], [4], [5, 4], 1, [4, 6, 1], [4]⟩⟩,
    ⟨([4, 6, 1], [0, 5]), ([0, 1], [2]), ([0, 3, 1], [5, 4]), ⟨[1], [4, 6, 1], [0, 1], [2, 5], [0, 4, 6, 1], [2, 1, 4], [4], [1, 4], 1, [0, 3, 1], [4]⟩⟩,
    ⟨([0, 3, 1], [5, 4]), ([0, 1], [2]), ([3, 1], []), ⟨[0, 1], [3, 1], [1], [4], [3, 1], [], [3], [5], 1, [6, 4, 6, 1, 1], []⟩⟩,
    ⟨([3, 1], []), ([0, 1], [2]), ([0, 3, 1], [2, 3]), ⟨[1], [3, 1], [0, 1], [2], [0, 3, 1], [2, 3], [3], [3], 1, [2, 6, 1, 1], []⟩⟩,
    ⟨([0, 3, 1], [2, 3]), ([0, 1], [2]), ([4, 6, 1], [0, 2]), ⟨[1], [0, 3, 1], [0, 1], [4, 3], [0, 0, 3, 1], [2, 1, 4], [4], [1, 4], 1, [4, 6, 1], [4]⟩⟩,
    ⟨([4, 6, 1], [0, 2]), ([0, 1], [2]), ([3, 3, 1], [3]), ⟨[1], [4, 6, 1], [0, 1], [2, 2], [0, 4, 6, 1], [2, 5, 4], [4], [5, 4], 1, [3, 3, 1], [4]⟩⟩,
    ⟨([3, 3, 1], [3]), ([0, 1], [2]), ([5, 4, 1], [1, 2]), ⟨[1], [3, 3, 1], [0, 1], [5], [0, 3, 3, 1], [2, 6, 2], [2], [6, 2], 1, [5, 4, 1], [2]⟩⟩,
    ⟨([5, 4, 1], [1, 2]), ([0, 1], [2]), ([5, 5, 1], [6, 1]), ⟨[1], [5, 4, 1], [0, 1], [3, 2], [0, 5, 4, 1], [2, 0, 3], [3], [0, 3], 1, [5, 5, 1], [3]⟩⟩,
    ⟨([5, 5, 1], [6, 1]), ([0, 1], [2]), ([6, 2, 1], [3]), ⟨[1], [5, 5, 1], [0, 1], [1, 1], [0, 5, 5, 1], [2, 4, 2], [2], [4, 2], 1, [6, 2, 1], [2]⟩⟩,
    ⟨([6, 2, 1], [3]), ([0, 1], [2]), ([4, 1, 1], [2, 6]), ⟨[1], [6, 2, 1], [0, 1], [5], [0, 6, 2, 1], [2, 2, 1], [1], [2, 1], 1, [4, 1, 1], [1]⟩⟩,
    ⟨([4, 1, 1], [2, 6]), ([0, 1], [2]), ([2, 3, 1], [5, 1]), ⟨[1], [4, 1, 1], [0, 1], [4, 6], [0, 4, 1, 1], [2, 6], [], [6], 1, [2, 3, 1], []⟩⟩,
    ⟨([2, 3, 1], [5, 1]), ([0, 1], [2]), ([2, 4, 1], [2, 1]), ⟨[1], [2, 3, 1], [0, 1], [0, 1], [0, 2, 3, 1], [2, 0, 2], [2], [0, 2], 1, [2, 4, 1], [2]⟩⟩,
    ⟨([2, 4, 1], [2, 1]), ([0, 1], [2]), ([0, 0, 1], [5, 6]), ⟨[1], [2, 4, 1], [0, 1], [4, 1], [0, 2, 4, 1], [2, 1], [], [1], 1, [0, 0, 1], []⟩⟩,
    ⟨([0, 0, 1], [5, 6]), ([0, 1], [2]), ([0, 1], [5]), ⟨[0, 1], [0, 1], [1], [6], [0, 1], [5], [1], [3], 1, [4, 1, 2, 4, 1], []⟩⟩,
    ⟨([0, 1], [5]), ([0, 1], [2]), ([1], []), ⟨[0, 1], [1], [1], [], [1], [], [2], [5], 1, [4, 4, 1, 2, 4, 1], []⟩⟩ ]

/-- Binary addition chain for `(1530 / 2) * D_0 = 765 * D_0 ≠ 0` in `J(C_3 / F_37)`. -/
def satChain_r2_l37 : List ChainStep :=
  [ ⟨1, 1, 2, ⟨([0, 1], [16]), ([0, 1], [16]), ([0, 0, 1], [16, 8]), ⟨[1], [0, 1], [0, 1], [32], [0, 0, 1], [16, 8], [8], [8], 1, [0, 16, 4, 1], []⟩⟩⟩,
    ⟨2, 2, 4, ⟨([0, 0, 1], [16, 8]), ([0, 0, 1], [16, 8]), ([16, 33, 1], [16, 29]), ⟨[1], [0, 0, 1], [0, 0, 1], [32, 16], [0, 0, 0, 0, 1], [16, 8, 0, 19], [0, 19], [0, 19], 9, [16, 33, 1], [2, 19]⟩⟩⟩,
    ⟨4, 1, 5, ⟨([16, 33, 1], [16, 29]), ([0, 1], [16]), ([32, 8, 1], [21, 8]), ⟨[1], [16, 33, 1], [0, 1], [32, 29], [0, 16, 33, 1], [16, 29], [], [29], 1, [32, 8, 1], []⟩⟩⟩,
    ⟨5, 5, 10, ⟨([32, 8, 1], [21, 8]), ([32, 8, 1], [21, 8]), ([14, 8, 1], [1, 18]), ⟨[1], [32, 8, 1], [32, 8, 1], [5, 16], [25, 31, 17, 16, 1], [23, 26, 16, 15], [7, 15], [7, 15], 34, [14, 8, 1], [7, 15]⟩⟩⟩,
    ⟨10, 1, 11, ⟨([14, 8, 1], [1, 18]), ([0, 1], [16]), ([24, 26, 1], [15, 33]), ⟨[1], [14, 8, 1], [0, 1], [17, 18], [0, 14, 8, 1], [16, 16, 9], [9], [16, 9], 1, [24, 26, 1], [9]⟩⟩⟩,
    ⟨11, 11, 22, ⟨([24, 26, 1], [15, 33]), ([24, 26, 1], [15, 33]), ([11, 6, 1], [0, 19]), ⟨[1], [24, 26, 1], [24, 26, 1], [30, 29], [21, 27, 21, 15, 1], [29, 30, 3, 18], [16, 18], [16, 18], 9, [11, 6, 1], [6, 18]⟩⟩⟩,
    ⟨22, 1, 23, ⟨([11, 6, 1], [0, 19]), ([0, 1], [16]), ([16, 2, 1], [14, 29]), ⟨[1], [11, 6, 1], [0, 1], [16, 19], [0, 11, 6, 1], [16, 21, 25], [25], [21, 25], 1, [16, 2, 1], [25]⟩⟩⟩,
    ⟨23, 23, 46, ⟨([16, 2, 1], [14, 29]), ([16, 2, 1], [14, 29]), ([26, 16, 1], [0, 11]), ⟨[1], [16, 2, 1], [16, 2, 1], [28, 21], [34, 27, 36, 4, 1], [8, 17, 4, 23], [32, 23], [32, 23], 26, [26, 16, 1], [6, 23]⟩⟩⟩,
    ⟨46, 1, 47, ⟨([26, 16, 1], [0, 11]), ([0, 1], [16]), ([19, 29, 1], [27, 34]), ⟨[1], [26, 16, 1], [0, 1], [16, 11], [0, 26, 16, 1], [16, 18, 12], [12], [18, 12], 1, [19, 29, 1], [12]⟩⟩⟩,
    ⟨47, 47, 94, ⟨([19, 29, 1], [27, 34]), ([19, 29, 1], [27, 34]), ([29, 9, 1], [23, 13]), ⟨[1], [19, 29, 1], [19, 29, 1], [17, 31], [28, 29, 28, 21, 1], [27, 35, 21, 2], [0, 2], [0, 2], 33, [29, 9, 1], [3, 2]⟩⟩⟩,
    ⟨94, 1, 95, ⟨([29, 9, 1], [23, 13]), ([0, 1], [16]), ([33, 11, 1], [36, 35]), ⟨[1], [29, 9, 1], [0, 1], [2, 13], [0, 29, 9, 1], [16, 7, 24], [24], [7, 24], 1, [33, 11, 1], [24]⟩⟩⟩,
    ⟨95, 95, 190, ⟨([33, 11, 1], [36, 35]), ([33, 11, 1], [36, 35]), ([27, 21, 1], [16, 19]), ⟨[19, 1], [29, 1], [29, 1], [33], [27, 21, 1], [16, 19], [21], [21], 1, [0, 13, 20, 1], []⟩⟩⟩,
    ⟨190, 1, 191, ⟨([27, 21, 1], [16, 19]), ([0, 1], [16]), ([13, 20, 1], [21, 18]), ⟨[1], [27, 21, 1], [0, 1], [32, 19], [0, 27, 21, 1], [16, 19], [], [19], 1, [13, 20, 1], []⟩⟩⟩,
    ⟨191, 191, 382, ⟨([13, 20, 1], [21, 18]), ([13, 20, 1], [21, 18]), ([16, 22, 1], [8, 29]), ⟨[1], [13, 20, 1], [13, 20, 1], [5, 36], [21, 2, 19, 3, 1], [35, 24, 33, 8], [21, 8], [21, 8], 10, [16, 22, 1], [5, 8]⟩⟩⟩,
    ⟨382, 382, 764, ⟨([16, 22, 1], [8, 29]), ([16, 22, 1], [8, 29]), ([0, 19, 1], [21, 5]), ⟨[1], [16, 22, 1], [16, 22, 1], [16, 21], [34, 1, 35, 7, 1], [16, 34, 20, 32], [19, 32], [19, 32], 12, [0, 19, 1], [4, 32]⟩⟩⟩,
    ⟨764, 1, 765, ⟨([0, 19, 1], [21, 5]), ([0, 1], [16]), ([19, 1], []), ⟨[0, 1], [19, 1], [1], [5], [19, 1], [], [32], [21], 1, [31, 6, 5, 22, 1], []⟩⟩⟩ ]

/-- Binary addition chain for `(120 / 3) * D_0 = 40 * D_0 ≠ 0` in `J(C_3 / F_7)`. -/
def satChain_r3_l7 : List ChainStep :=
  [ ⟨1, 1, 2, ⟨([0, 1], [2]), ([0, 1], [2]), ([0, 0, 1], [2, 1]), ⟨[1], [0, 1], [0, 1], [4], [0, 0, 1], [2, 1], [1], [1], 1, [0, 2, 4, 1], []⟩⟩⟩,
    ⟨2, 2, 4, ⟨([0, 0, 1], [2, 1]), ([0, 0, 1], [2, 1]), ([2, 3, 1], [2, 6]), ⟨[1], [0, 0, 1], [0, 0, 1], [4, 2], [0, 0, 0, 0, 1], [2, 1, 0, 4], [0, 4], [0, 4], 5, [2, 3, 1], [2, 4]⟩⟩⟩,
    ⟨4, 1, 5, ⟨([2, 3, 1], [2, 6]), ([0, 1], [2]), ([4, 1, 1], [5, 1]), ⟨[1], [2, 3, 1], [0, 1], [4, 6], [0, 2, 3, 1], [2, 6], [], [6], 1, [4, 1, 1], []⟩⟩⟩,
    ⟨5, 5, 10, ⟨([4, 1, 1], [5, 1]), ([4, 1, 1], [5, 1]), ([4, 6, 1], [0, 5]), ⟨[1], [4, 1, 1], [4, 1, 1], [3, 2], [2, 1, 2, 2, 1], [1, 6, 4, 5], [6, 5], [6, 5], 3, [4, 6, 1], [2, 5]⟩⟩⟩,
    ⟨10, 10, 20, ⟨([4, 6, 1], [0, 5]), ([4, 6, 1], [0, 5]), ([2, 3, 1], [5, 1]), ⟨[1], [4, 6, 1], [4, 6, 1], [0, 3], [2, 6, 2, 5, 1], [6, 3, 6, 6], [5, 6], [5, 6], 6, [2, 3, 1], [2, 6]⟩⟩⟩,
    ⟨20, 20, 40, ⟨([2, 3, 1], [5, 1]), ([2, 3, 1], [5, 1]), ([5, 4, 1], [1, 2]), ⟨[1], [2, 3, 1], [2, 3, 1], [3, 2], [4, 5, 6, 6, 1], [0, 0, 2, 5], [1, 5], [1, 5], 3, [5, 4, 1], [3, 5]⟩⟩⟩ ]

/-- Binary addition chain for `(35 / 5) * D_0 = 7 * D_0 ≠ 0` in `J(C_3 / F_5)`. -/
def satChain_r5_l5 : List ChainStep :=
  [ ⟨1, 1, 2, ⟨([0, 1], [1]), ([0, 1], [1]), ([0, 0, 1], [1, 3]), ⟨[1], [0, 1], [0, 1], [2], [0, 0, 1], [1, 3], [3], [3], 1, [0, 1, 4, 1], []⟩⟩⟩,
    ⟨2, 1, 3, ⟨([0, 0, 1], [1, 3]), ([0, 1], [1]), ([1, 4, 1], [4, 2]), ⟨[1], [0, 0, 1], [0, 1], [2, 3], [0, 0, 0, 1], [1, 3], [], [3], 1, [1, 4, 1], []⟩⟩⟩,
    ⟨3, 3, 6, ⟨([1, 4, 1], [4, 2]), ([1, 4, 1], [4, 2]), ([2, 0, 1], [1, 4]), ⟨[1], [1, 4, 1], [1, 4, 1], [3, 4], [1, 3, 3, 3, 1], [3, 0, 2, 2], [4, 2], [4, 2], 1, [2, 0, 1], [2, 2]⟩⟩⟩,
    ⟨6, 1, 7, ⟨([2, 0, 1], [1, 4]), ([0, 1], [1]), ([4, 4, 1], [4, 1]), ⟨[1], [2, 0, 1], [0, 1], [2, 4], [0, 2, 0, 1], [1, 4], [], [4], 1, [4, 4, 1], []⟩⟩⟩ ]

/-- Binary addition chain for `(208 / 13) * D_0 = 16 * D_0 ≠ 0` in `J(C_3 / F_13)`. -/
def satChain_r13_l13 : List ChainStep :=
  [ ⟨1, 1, 2, ⟨([0, 1], [3]), ([0, 1], [3]), ([0, 0, 1], [3, 8]), ⟨[1], [0, 1], [0, 1], [6], [0, 0, 1], [3, 8], [8], [8], 1, [0, 3, 4, 1], []⟩⟩⟩,
    ⟨2, 2, 4, ⟨([0, 0, 1], [3, 8]), ([0, 0, 1], [3, 8]), ([3, 9, 1], [3, 5]), ⟨[1], [0, 0, 1], [0, 0, 1], [6, 3], [0, 0, 0, 0, 1], [3, 8, 0, 7], [0, 7], [0, 7], 3, [3, 9, 1], [2, 7]⟩⟩⟩,
    ⟨4, 4, 8, ⟨([3, 9, 1], [3, 5]), ([3, 9, 1], [3, 5]), ([1, 11, 1], [0, 5]), ⟨[1], [3, 9, 1], [3, 9, 1], [6, 10], [9, 2, 9, 5, 1], [6, 0, 11, 4], [1, 4], [1, 4], 10, [1, 11, 1], [6, 4]⟩⟩⟩,
    ⟨8, 8, 16, ⟨([1, 11, 1], [0, 5]), ([1, 11, 1], [0, 5]), ([9, 7, 1], [3, 5]), ⟨[1], [1, 11, 1], [1, 11, 1], [0, 10], [1, 9, 6, 9, 1], [7, 0, 2, 9], [7, 9], [7, 9], 10, [9, 7, 1], [4, 9]⟩⟩⟩ ]

end MumfordFp

/-- **Kernel-verified saturation witnesses** matching `t3_coleman_pari.log`:
`(#J(F_l) / r) * D_0 ≠ 0` in `J(F_l)` for `(r, l) ∈ {(2, 37), (3, 7), (5, 5), (13, 13)}`. -/
theorem saturation_witness_r2_l37 :
    verifySatChain 37 (jCard37 / 2) satChain_r2_l37 = true := by decide +kernel

theorem saturation_witness_r3_l7 :
    verifySatChain 7 (jCard7 / 3) satChain_r3_l7 = true := by decide +kernel

theorem saturation_witness_r5_l5 :
    verifySatChain 5 (jCard5 / 5) satChain_r5_l5 = true := by decide +kernel

theorem saturation_witness_r13_l13 :
    verifySatChain 13 (jCard13 / 13) satChain_r13_l13 = true := by decide +kernel

/-- **Kernel-verified full `⟨D_0⟩` orbit in `J(F_13)`**:
`ord(D_0) = 26`, and the ONLY degree-1 (affine `C_3(F_13)`) hits are `(0, 3)` and `(0, 10)`. -/
theorem orbit_D0_p13 :
    verifyOrbit 13 orbitSteps13 = true ∧
    orbitSteps13.length + 1 = 26 ∧
    orbitDeg1Hits 13 orbitSteps13 = [(1, 0, 3), (25, 0, 10)] := by decide +kernel

/-- **Kernel-verified full `⟨D_0⟩` orbit in `J(F_7)`**:
`ord(D_0) = 24`, and the ONLY degree-1 (affine `C_3(F_7)`) hits are `(0, 2)`, `W = (4, 0)`, `(0, 5)`. -/
theorem orbit_D0_p7 :
    verifyOrbit 7 orbitSteps7 = true ∧
    orbitSteps7.length + 1 = 24 ∧
    orbitDeg1Hits 7 orbitSteps7 = [(1, 0, 2), (12, 4, 0), (23, 0, 5)] := by decide +kernel

/-- `ord(D_0) = 26` divides `#J(F_13) = 208` and `ord(D_0) = 24` divides `#J(F_7) = 120`. -/
theorem orbit_orders_dvd_card : 26 ∣ jCard13 ∧ 24 ∣ jCard7 := by
  unfold jCard13 jCard7; norm_num

/-! ### Section 4: Exact PARI/GP Coleman annihilator coefficients & `ℤ_[p]` unit checks -/

/-- `L_0(D_0)` mod `13^8` (from `t3_coleman_pari.log`). -/
def L0_13_approx : ℤ :=
  12 + 4 * 13 + 10 * 13 ^ 2 + 2 * 13 ^ 3 + 10 * 13 ^ 4 + 11 * 13 ^ 5 + 3 * 13 ^ 6

/-- `L_1(D_0)` mod `13^8` (from `t3_coleman_pari.log`). -/
def L1_13_approx : ℤ :=
  4 + 10 * 13 + 9 * 13 ^ 2 + 10 * 13 ^ 3 + 7 * 13 ^ 5 + 2 * 13 ^ 6 + 10 * 13 ^ 7

/-- Annihilator coefficient `c_0` mod `13^8` (from `t3_coleman_pari.log`). -/
def c0_13_approx : ℤ :=
  4 + 4 * 13 + 6 * 13 ^ 2 + 2 * 13 ^ 3 + 8 * 13 ^ 4 + 3 * 13 ^ 5 + 9 * 13 ^ 6 + 8 * 13 ^ 7

/-- Annihilator coefficient `c_1` mod `13^8` (from `t3_coleman_pari.log`). -/
def c1_13_approx : ℤ := 1

theorem ortho_13_mod_p8 :
    (13 : ℤ) ^ 8 ∣ c0_13_approx * L0_13_approx + c1_13_approx * L1_13_approx := by
  unfold c0_13_approx c1_13_approx L0_13_approx L1_13_approx; norm_num

theorem unit_c0_13_int : ¬ ((13 : ℤ) ∣ c0_13_approx) := by unfold c0_13_approx; norm_num
theorem unit_c1_13_int : ¬ ((13 : ℤ) ∣ c1_13_approx) := by unfold c1_13_approx; norm_num

theorem unit_c0_13_padic : ¬ ((13 : ℤ_[13]) ∣ (c0_13_approx : ℤ_[13])) :=
  not_dvd_p_of_int_not_dvd unit_c0_13_int

theorem unit_c1_13_padic : ¬ ((13 : ℤ_[13]) ∣ (c1_13_approx : ℤ_[13])) :=
  not_dvd_p_of_int_not_dvd unit_c1_13_int

theorem unit_c0_13_of_congr {c₀ : ℤ_[13]}
    (hc : (13 : ℤ_[13]) ∣ c₀ - (c0_13_approx : ℤ_[13])) :
    ¬ ((13 : ℤ_[13]) ∣ c₀) :=
  not_dvd_p_of_congr_int hc unit_c0_13_int

theorem unit_c1_13_of_congr {c₁ : ℤ_[13]}
    (hc : (13 : ℤ_[13]) ∣ c₁ - (c1_13_approx : ℤ_[13])) :
    ¬ ((13 : ℤ_[13]) ∣ c₁) :=
  not_dvd_p_of_congr_int hc unit_c1_13_int

/-- `L_0(D_0)` mod `7^8` (from `t3_coleman_pari.log`). -/
def L0_7_approx : ℤ :=
  3 * 7 + 5 * 7 ^ 2 + 5 * 7 ^ 3 + 6 * 7 ^ 4 + 7 ^ 5 + 3 * 7 ^ 6 + 4 * 7 ^ 7

/-- `L_1(D_0)` mod `7^8` (from `t3_coleman_pari.log`). -/
def L1_7_approx : ℤ :=
  4 * 7 + 6 * 7 ^ 2 + 4 * 7 ^ 4 + 6 * 7 ^ 5 + 3 * 7 ^ 6 + 7 ^ 7

/-- Annihilator coefficient `c_0` mod `7^8` (from `t3_coleman_pari.log`). -/
def c0_7_approx : ℤ :=
  1 + 3 * 7 + 4 * 7 ^ 2 + 2 * 7 ^ 3 + 6 * 7 ^ 5 + 3 * 7 ^ 7

/-- Annihilator coefficient `c_1` mod `7^8` (from `t3_coleman_pari.log`). -/
def c1_7_approx : ℤ := 1

theorem ortho_7_mod_p8 :
    (7 : ℤ) ^ 8 ∣ c0_7_approx * L0_7_approx + c1_7_approx * L1_7_approx := by
  unfold c0_7_approx c1_7_approx L0_7_approx L1_7_approx; norm_num

theorem unit_c0_7_int : ¬ ((7 : ℤ) ∣ c0_7_approx) := by unfold c0_7_approx; norm_num
theorem unit_c1_7_int : ¬ ((7 : ℤ) ∣ c1_7_approx) := by unfold c1_7_approx; norm_num
theorem unit_W_7_int  : ¬ ((7 : ℤ) ∣ c0_7_approx + c1_7_approx * 4) := by
  unfold c0_7_approx c1_7_approx; norm_num

theorem unit_c0_7_padic : ¬ ((7 : ℤ_[7]) ∣ (c0_7_approx : ℤ_[7])) :=
  not_dvd_p_of_int_not_dvd unit_c0_7_int

theorem unit_c1_7_padic : ¬ ((7 : ℤ_[7]) ∣ (c1_7_approx : ℤ_[7])) :=
  not_dvd_p_of_int_not_dvd unit_c1_7_int

theorem unit_W_7_padic :
    ¬ ((7 : ℤ_[7]) ∣ ((c0_7_approx + c1_7_approx * 4 : ℤ) : ℤ_[7])) :=
  not_dvd_p_of_int_not_dvd unit_W_7_int

theorem unit_c0_7_of_congr {c₀ : ℤ_[7]}
    (hc : (7 : ℤ_[7]) ∣ c₀ - (c0_7_approx : ℤ_[7])) :
    ¬ ((7 : ℤ_[7]) ∣ c₀) :=
  not_dvd_p_of_congr_int hc unit_c0_7_int

theorem unit_c1_7_of_congr {c₁ : ℤ_[7]}
    (hc : (7 : ℤ_[7]) ∣ c₁ - (c1_7_approx : ℤ_[7])) :
    ¬ ((7 : ℤ_[7]) ∣ c₁) :=
  not_dvd_p_of_congr_int hc unit_c1_7_int

/-- At `W = (4, 0)` mod `7`, any congruent `(c₀, c₁, u_W)` satisfies `7 ∤ (c₀ + c₁ * u_W)`. -/
theorem unit_W_7_of_congr {c₀ c₁ uW : ℤ_[7]}
    (hc₀ : (7 : ℤ_[7]) ∣ c₀ - (c0_7_approx : ℤ_[7]))
    (hc₁ : (7 : ℤ_[7]) ∣ c₁ - (c1_7_approx : ℤ_[7]))
    (huW : (7 : ℤ_[7]) ∣ uW - (4 : ℤ_[7])) :
    ¬ ((7 : ℤ_[7]) ∣ c₀ + c₁ * uW) := by
  refine not_dvd_p_of_congr_int (a := c0_7_approx + c1_7_approx * 4) ?_ unit_W_7_int
  have hdecomp :
      c₀ + c₁ * uW - ((c0_7_approx + c1_7_approx * 4 : ℤ) : ℤ_[7])
      = (c₀ - (c0_7_approx : ℤ_[7]))
        + (c₁ - (c1_7_approx : ℤ_[7])) * uW
        + (c1_7_approx : ℤ_[7]) * (uW - (4 : ℤ_[7])) := by
    push_cast; ring
  rw [hdecomp]
  exact dvd_add (dvd_add hc₀ (dvd_mul_of_dvd_left hc₁ uW)) (dvd_mul_of_dvd_right huW _)

/-! ### Section 5: Explicit analytic/global obligation structures & end-to-end theorems -/

/-- The 3 surviving residue disks of `C_3` at `p = 13` (from `orbit_D0_p13`). -/
inductive Disk13
  | inf
  | zeroPos   -- (0, 3) ≡ (0, 16) mod 13
  | zeroNeg   -- (0, 10) ≡ (0, -16) mod 13
  deriving DecidableEq

/-- The 4 surviving residue disks of `C_3` at `p = 7` (from `orbit_D0_p7`). -/
inductive Disk7
  | inf
  | zeroPos       -- (0, 2) ≡ (0, 16) mod 7
  | zeroNeg       -- (0, 5) ≡ (0, -16) mod 7
  | weierstrass4  -- W = (4, 0) mod 7
  deriving DecidableEq

/-- Minimal explicit analytic & global bridge obligations for the `p = 13` `t = 3`
Chabauty–Coleman proof. All finite/arithmetic checks (`#C_3(F_13)`, `orbit_D0_p13`,
saturation `v_r`, `c0/c1` unit checks, Strassmann, finite-index annihilation, and
Goormaghtigh reduction) are proved unconditionally outside this structure. -/
structure T3ColemanCertP13 where
  /-- Rational Mordell–Weil group `J_3(ℚ)`. -/
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  /-- Generator `D_0 = [(0, 16) - ∞] ∈ J_3(ℚ)`. -/
  D0 : J
  /-- Coleman logarithm `L = (∫ ω_0, ∫ ω_1) : J_3(ℚ) →+ ℚ_[13] × ℚ_[13]`. -/
  L : J →+ (ℚ_[13] × ℚ_[13])
  /-- Rank `≤ 1` + `D_0` non-torsion: `ℤ · D_0` has finite index in `J_3(ℚ)`. -/
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  /-- Exact `ℤ_[13]` annihilator coefficients matching PARI/GP mod `13`. -/
  c₀ : ℤ_[13]
  c₁ : ℤ_[13]
  hc₀_congr : (13 : ℤ_[13]) ∣ c₀ - (c0_13_approx : ℤ_[13])
  hc₁_congr : (13 : ℤ_[13]) ∣ c₁ - (c1_13_approx : ℤ_[13])
  /-- Exact vanishing of the annihilating differential on `D_0`. -/
  ann_D0 : (c₀ : ℚ_[13]) * (L D0).1 + (c₁ : ℚ_[13]) * (L D0).2 = 0
  /-- Affine `C_3(ℚ)` Abel–Jacobi map into `J_3(ℚ)` and surviving MW-sieve disk assignment
      (discharged by `orbit_D0_p13` + `saturation_witness_*` + `#J(F_13) = 208`). -/
  ajAff : (u v : ℚ) → v ^ 2 = f3Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f3Q u → Disk13
  /-- No affine rational point reduces to `∞`. -/
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u), diskAff u v h ≠ Disk13.inf
  /-- Coleman expansion on the `(0, +16)` disk: `F_pos(w) = c₀ * w + R_pos(w)` with
      `13 * w ∣ R_pos(w)` and `w = 0 → u = 0` (tail bound discharged by
      `padic_tail_sum_dvd_p_sq_mul_w` at `p = 13 ≥ 5`). -/
  F_pos : ℤ_[13] → ℤ_[13]
  R_pos : ℤ_[13] → ℤ_[13]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[13], F_pos w = c₀ * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[13], (13 : ℤ_[13]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f3Q u → ℤ_[13]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk13.zeroPos →
    (c₀ : ℚ_[13]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[13]) * (L (ajAff u v h)).2 = 0 →
    F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk13.zeroPos → w_pos u v h = 0 → u = 0
  /-- Coleman expansion on the conjugate `(0, -16)` disk (negated leading term `-c₀`). -/
  F_neg : ℤ_[13] → ℤ_[13]
  R_neg : ℤ_[13] → ℤ_[13]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[13], F_neg w = (-c₀) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[13], (13 : ℤ_[13]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f3Q u → ℤ_[13]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk13.zeroNeg →
    (c₀ : ℚ_[13]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[13]) * (L (ajAff u v h)).2 = 0 →
    F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk13.zeroNeg → w_neg u v h = 0 → u = 0

attribute [instance] T3ColemanCertP13.instAddCommGroup

/-- **End-to-end `p = 13` theorem**: every affine rational point on `C_3` has `u = 0`
(hence `v = ±16`). -/
theorem C3_affine_u_eq_zero_of_cert_p13 (cert : T3ColemanCertP13)
    (u v : ℚ) (h : v ^ 2 = f3Q u) : u = 0 := by
  let ω : (ℚ_[13] × ℚ_[13]) →ₗ[ℚ_[13]] ℚ_[13] :=
    { toFun := fun z => (cert.c₀ : ℚ_[13]) * z.1 + (cert.c₁ : ℚ_[13]) * z.2
      map_add' := fun z₁ z₂ => by simp; ring
      map_smul' := fun r z => by simp; ring }
  have hω_all : ∀ x : cert.J, ω (cert.L x) = 0 :=
    annihilates_all_of_finite_index cert.L 1 (fun _ => cert.D0)
      cert.finite_index ω (fun _ => cert.ann_D0)
  have hann : (cert.c₀ : ℚ_[13]) * (cert.L (cert.ajAff u v h)).1
      + (cert.c₁ : ℚ_[13]) * (cert.L (cert.ajAff u v h)).2 = 0 := hω_all _
  have hc₀_unit : ¬ ((13 : ℤ_[13]) ∣ cert.c₀) := unit_c0_13_of_congr cert.hc₀_congr
  match hd : cert.diskAff u v h with
  | Disk13.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | Disk13.zeroPos =>
    have hF0 := cert.w_pos_zero_of_ann u v h hd hann
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hc₀_unit cert.hR_pos_dvd _ hF0
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | Disk13.zeroNeg =>
    have hF0 := cert.w_neg_zero_of_ann u v h hd hann
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hc₀_unit) cert.hR_neg_dvd _ hF0
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0

/-- **End-to-end `p = 13` Goormaghtigh elimination**: no positive-integer solution at `t = 3`. -/
theorem t3_no_pos_goormaghtigh_of_cert_p13 (cert : T3ColemanCertP13)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i) : False :=
  no_t3_goormaghtigh_of_C3_affine (C3_affine_u_eq_zero_of_cert_p13 cert) hy h

/-- Minimal explicit analytic & global bridge obligations for the independent
non-anomalous `p = 7` `t = 3` Chabauty–Coleman cross-check (4 disks incl. `W = (4, 0)`). -/
structure T3ColemanCertP7 where
  J : Type*
  [instAddCommGroup : AddCommGroup J]
  D0 : J
  L : J →+ (ℚ_[7] × ℚ_[7])
  finite_index : ∀ x : J, ∃ (n : ℕ) (c : Fin 1 → ℤ),
    n ≠ 0 ∧ n • x = ∑ i, c i • (fun _ => D0) i
  c₀ : ℤ_[7]
  c₁ : ℤ_[7]
  hc₀_congr : (7 : ℤ_[7]) ∣ c₀ - (c0_7_approx : ℤ_[7])
  hc₁_congr : (7 : ℤ_[7]) ∣ c₁ - (c1_7_approx : ℤ_[7])
  ann_D0 : (c₀ : ℚ_[7]) * (L D0).1 + (c₁ : ℚ_[7]) * (L D0).2 = 0
  /-- Hensel lift `u_W ∈ ℤ_[7]` of the unique mod-`7` Weierstrass root `u ≡ 4 (mod 7)`. -/
  uW : ℤ_[7]
  huW_congr : (7 : ℤ_[7]) ∣ uW - (4 : ℤ_[7])
  ajAff : (u v : ℚ) → v ^ 2 = f3Q u → J
  diskAff : (u v : ℚ) → v ^ 2 = f3Q u → Disk7
  not_inf_of_affine : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u), diskAff u v h ≠ Disk7.inf
  /-- Disk `(0, +16)`. -/
  F_pos : ℤ_[7] → ℤ_[7]
  R_pos : ℤ_[7] → ℤ_[7]
  hF_pos_0 : F_pos 0 = 0
  hF_pos_eq : ∀ w : ℤ_[7], F_pos w = c₀ * w + R_pos w
  hR_pos_dvd : ∀ w : ℤ_[7], (7 : ℤ_[7]) * w ∣ R_pos w
  w_pos : (u v : ℚ) → v ^ 2 = f3Q u → ℤ_[7]
  w_pos_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk7.zeroPos →
    (c₀ : ℚ_[7]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[7]) * (L (ajAff u v h)).2 = 0 →
    F_pos (w_pos u v h) = 0
  u_eq_zero_of_w_pos_zero : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk7.zeroPos → w_pos u v h = 0 → u = 0
  /-- Conjugate disk `(0, -16)`. -/
  F_neg : ℤ_[7] → ℤ_[7]
  R_neg : ℤ_[7] → ℤ_[7]
  hF_neg_0 : F_neg 0 = 0
  hF_neg_eq : ∀ w : ℤ_[7], F_neg w = (-c₀) * w + R_neg w
  hR_neg_dvd : ∀ w : ℤ_[7], (7 : ℤ_[7]) * w ∣ R_neg w
  w_neg : (u v : ℚ) → v ^ 2 = f3Q u → ℤ_[7]
  w_neg_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk7.zeroNeg →
    (c₀ : ℚ_[7]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[7]) * (L (ajAff u v h)).2 = 0 →
    F_neg (w_neg u v h) = 0
  u_eq_zero_of_w_neg_zero : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk7.zeroNeg → w_neg u v h = 0 → u = 0
  /-- Weierstrass disk `W = (4, 0)` in uniformizer `v = 7 w` (scaled by the unit `f3'(u_W)`):
      `w = 0` forces `v = 0`, contradicting unconditional `f3Q_ne_zero`! -/
  F_W : ℤ_[7] → ℤ_[7]
  R_W : ℤ_[7] → ℤ_[7]
  hF_W_0 : F_W 0 = 0
  hF_W_eq : ∀ w : ℤ_[7], F_W w = (c₀ + c₁ * uW) * w + R_W w
  hR_W_dvd : ∀ w : ℤ_[7], (7 : ℤ_[7]) * w ∣ R_W w
  w_W : (u v : ℚ) → v ^ 2 = f3Q u → ℤ_[7]
  w_W_zero_of_ann : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk7.weierstrass4 →
    (c₀ : ℚ_[7]) * (L (ajAff u v h)).1 + (c₁ : ℚ_[7]) * (L (ajAff u v h)).2 = 0 →
    F_W (w_W u v h) = 0
  v_eq_zero_of_w_W_zero : ∀ (u v : ℚ) (h : v ^ 2 = f3Q u),
    diskAff u v h = Disk7.weierstrass4 → w_W u v h = 0 → v = 0

attribute [instance] T3ColemanCertP7.instAddCommGroup

/-- **End-to-end `p = 7` theorem**: every affine rational point on `C_3` has `u = 0`.
The Weierstrass disk `W = (4, 0)` is ruled out by `unit_W_7_of_congr`,
`strassmann_unique_zero_at_zero`, and unconditional `f3Q_ne_zero`. -/
theorem C3_affine_u_eq_zero_of_cert_p7 (cert : T3ColemanCertP7)
    (u v : ℚ) (h : v ^ 2 = f3Q u) : u = 0 := by
  let ω : (ℚ_[7] × ℚ_[7]) →ₗ[ℚ_[7]] ℚ_[7] :=
    { toFun := fun z => (cert.c₀ : ℚ_[7]) * z.1 + (cert.c₁ : ℚ_[7]) * z.2
      map_add' := fun z₁ z₂ => by simp; ring
      map_smul' := fun r z => by simp; ring }
  have hω_all : ∀ x : cert.J, ω (cert.L x) = 0 :=
    annihilates_all_of_finite_index cert.L 1 (fun _ => cert.D0)
      cert.finite_index ω (fun _ => cert.ann_D0)
  have hann : (cert.c₀ : ℚ_[7]) * (cert.L (cert.ajAff u v h)).1
      + (cert.c₁ : ℚ_[7]) * (cert.L (cert.ajAff u v h)).2 = 0 := hω_all _
  have hc₀_unit : ¬ ((7 : ℤ_[7]) ∣ cert.c₀) := unit_c0_7_of_congr cert.hc₀_congr
  have hW_unit : ¬ ((7 : ℤ_[7]) ∣ cert.c₀ + cert.c₁ * cert.uW) :=
    unit_W_7_of_congr cert.hc₀_congr cert.hc₁_congr cert.huW_congr
  match hd : cert.diskAff u v h with
  | Disk7.inf => exact absurd hd (cert.not_inf_of_affine u v h)
  | Disk7.zeroPos =>
    have hF0 := cert.w_pos_zero_of_ann u v h hd hann
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_pos_0 cert.hF_pos_eq hc₀_unit cert.hR_pos_dvd _ hF0
    exact cert.u_eq_zero_of_w_pos_zero u v h hd hw0
  | Disk7.zeroNeg =>
    have hF0 := cert.w_neg_zero_of_ann u v h hd hann
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_neg_0 cert.hF_neg_eq (not_dvd_p_neg hc₀_unit) cert.hR_neg_dvd _ hF0
    exact cert.u_eq_zero_of_w_neg_zero u v h hd hw0
  | Disk7.weierstrass4 =>
    have hF0 := cert.w_W_zero_of_ann u v h hd hann
    have hw0 := strassmann_unique_zero_at_zero
      cert.hF_W_0 cert.hF_W_eq hW_unit cert.hR_W_dvd _ hF0
    have hv0 : v = 0 := cert.v_eq_zero_of_w_W_zero u v h hd hw0
    have hfu0 : f3Q u = 0 := by rw [← h, hv0]; norm_num
    exact absurd hfu0 (f3Q_ne_zero u)

/-- **End-to-end `p = 7` Goormaghtigh elimination**: no positive-integer solution at `t = 3`. -/
theorem t3_no_pos_goormaghtigh_of_cert_p7 (cert : T3ColemanCertP7)
    {x y : ℕ} (hy : 0 < y) (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 6, y ^ i) : False :=
  no_t3_goormaghtigh_of_C3_affine (C3_affine_u_eq_zero_of_cert_p7 cert) hy h

/-! ### Section 6: Axiom audit -/

#print axioms strassmann_unique_zero_at_zero
#print axioms strassmann_no_zero_unit
#print axioms annihilates_all_of_finite_index
#print axioms power_series_eval_tail_bound
#print axioms padic_tail_sum_dvd_p_sq_mul_w
#print axioms t3_goormaghtigh_to_C3
#print axioms no_t3_goormaghtigh_of_C3_affine
#print axioms no_t3_raw_of_C3_affine
#print axioms f3Q_ne_zero
#print axioms torsion_gcd_eq_one
#print axioms sat_implies_coprime_p13_p7
#print axioms affinePts13_complete
#print axioms affinePts7_complete
#print axioms saturation_witness_r2_l37
#print axioms saturation_witness_r3_l7
#print axioms saturation_witness_r5_l5
#print axioms saturation_witness_r13_l13
#print axioms orbit_D0_p13
#print axioms orbit_D0_p7
#print axioms ortho_13_mod_p8
#print axioms ortho_7_mod_p8
#print axioms unit_c0_13_padic
#print axioms unit_c1_13_padic
#print axioms unit_c0_7_padic
#print axioms unit_c1_7_padic
#print axioms unit_W_7_padic
#print axioms unit_W_7_of_congr
#print axioms C3_affine_u_eq_zero_of_cert_p13
#print axioms t3_no_pos_goormaghtigh_of_cert_p13
#print axioms C3_affine_u_eq_zero_of_cert_p7
#print axioms t3_no_pos_goormaghtigh_of_cert_p7

end Wall2T3ColemanCert
