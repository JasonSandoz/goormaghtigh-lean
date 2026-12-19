import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.ByContra
import Mathlib.NumberTheory.LegendreSymbol.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.RingTheory.Coprime.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Algebra.Group.Even
import h2_real_quad_theory1
import h2_ok_cubic_small_unit

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Moonshot 1: Complete Closure of `y = m^2 + 5` (All Odd `m ≥ 7`, All `t ≥ 2`)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Closes 100% of the `y = m^2 + 5` family (`m ≥ 7` odd, `t ≥ 2`), completing the unconditional
closure of all Richaud–Degert bases `y - 1 = m^2 + r` (`r ∣ 4m`):
  1. `h2_m2_add_five_mod8_17_impossible`:
       For EVERY odd `m ≥ 7` with `m % 8 = 1 ∨ m % 8 = 7` and `t ≥ 2`,
       killed via `(ZMod 16)[w]` period-12 even-`k` invariant (`decide` over `Fin 64`).
  2. `h2_m2_add_five_mod8_35_impossible`:
       For EVERY odd `m ≥ 7` with `m % 8 = 3 ∨ m % 8 = 5` and `t ≥ 2`,
       killed via Lucas recurrence collapse `y ∣ L_{2n} = L_n^2 + 2` (with `n` odd),
       contradicting `(y / 2) % 8 = 7` via `legendreSym.at_neg_two`.
  3. `h2_m2_add_five_complete`:
       Unconditional closure for ALL odd `m ≥ 7` and ALL `t ≥ 2`.
-/

namespace GoormaghtighH2M2AddFiveComplete

open GoormaghtighH2RealQuad
open GoormaghtighH2OKCubic

private theorem sq_lt_of_pos_local {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

/-! ## 1. Mod-16 `(ZMod 16)[w]` Engine for `m % 8 ∈ {1, 7}` -/

def wMul16 (s : ZMod 16) (a b : ZMod 16 × ZMod 16) : ZMod 16 × ZMod 16 :=
  (a.1 * b.1 + a.2 * b.2 * s, a.1 * b.2 + a.2 * b.1 + a.2 * b.2)

def wConj16 (a : ZMod 16 × ZMod 16) : ZMod 16 × ZMod 16 :=
  (a.1 + a.2, -a.2)

def wPow16 (s : ZMod 16) (a : ZMod 16 × ZMod 16) : ℕ → ZMod 16 × ZMod 16
  | 0 => (1, 0)
  | n + 1 => wMul16 s (wPow16 s a n) a

def toW16 (U V : ℤ) : ZMod 16 × ZMod 16 :=
  ((((U - V) / 2 : ℤ) : ZMod 16), (V : ZMod 16))

def wU16 (a : ZMod 16 × ZMod 16) : ZMod 16 := 2 * a.1 + a.2

private theorem wMul16_assoc (s : ZMod 16) (a b c : ZMod 16 × ZMod 16) :
    wMul16 s (wMul16 s a b) c = wMul16 s a (wMul16 s b c) := by
  ext <;> dsimp [wMul16] <;> ring

private theorem wMul16_one_right (s : ZMod 16) (a : ZMod 16 × ZMod 16) :
    wMul16 s a (1, 0) = a := by
  ext <;> dsimp [wMul16] <;> ring

private theorem wConj16_mul (s : ZMod 16) (a b : ZMod 16 × ZMod 16) :
    wConj16 (wMul16 s a b) = wMul16 s (wConj16 a) (wConj16 b) := by
  ext <;> dsimp [wConj16, wMul16] <;> ring

private theorem wPow16_add (s : ZMod 16) (a : ZMod 16 × ZMod 16) (m : ℕ) :
    ∀ n : ℕ, wPow16 s a (m + n) = wMul16 s (wPow16 s a m) (wPow16 s a n)
  | 0 => by simp [wPow16, wMul16_one_right]
  | n + 1 => by rw [← Nat.add_assoc, wPow16, wPow16_add s a m n, wPow16, wMul16_assoc]

/-- Exact finite verification over all `mr : Fin 64` with `mr % 8 ∈ {1, 7}`:
    (1) `ε_2^{12} = (1, 0)` in `(ZMod 16)[w]`,
    (2) `ε_2 * conj(ε_2) = (1, 0)` in `(ZMod 16)[w]`,
    (3) For every EVEN `k < 12`, neither `aPos * ε_2^k` nor `aNeg * ε_2^k` has `wU16 = 0`. -/
private theorem m2_add_five_mod16_decide :
    ∀ mr : Fin 64,
      (mr.val % 8 = 1 ∨ mr.val % 8 = 7) →
      let s : ZMod 16 := (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 16)
      let eps : ZMod 16 × ZMod 16 := ((((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 16), (mr.val : ZMod 16))
      let aPos : ZMod 16 × ZMod 16 := ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 16), (mr.val : ZMod 16))
      let aNeg : ZMod 16 × ZMod 16 := ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 16), (-(mr.val : ZMod 16)))
      wPow16 s eps 12 = (1, 0) ∧
      wMul16 s eps (wConj16 eps) = (1, 0) ∧
      (∀ k : Fin 12, k.val % 2 = 0 → wU16 (wMul16 s aPos (wPow16 s eps k.val)) ≠ 0) ∧
      (∀ k : Fin 12, k.val % 2 = 0 → wU16 (wMul16 s aNeg (wPow16 s eps k.val)) ≠ 0) := by
  decide

private theorem toW16_step_mul {m : ℕ} (hodd : Odd m) {U V U' V' : ℤ}
    (hUV : (2 : ℤ) ∣ U - V)
    (hU' : 2 * U' = ((m : ℤ) ^ 2 + 2) * U - ((m : ℤ) ^ 2 + 4) * (m : ℤ) * V)
    (hV' : 2 * V' = ((m : ℤ) ^ 2 + 2) * V - (m : ℤ) * U) :
    let s : ZMod 16 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 16)
    let eps : ZMod 16 × ZMod 16 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 16), (m : ZMod 16))
    toW16 U' V' = wMul16 s (toW16 U V) (wConj16 eps) := by
  intro s eps
  obtain ⟨j, hj⟩ := hodd
  have hs_z : (4 : ℤ) * (((m ^ 2 + 3) / 4 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 3 := by
    have : 4 ∣ m ^ 2 + 3 := ⟨j ^ 2 + j + 1, by rw [hj]; ring⟩
    exact_mod_cast Nat.mul_div_cancel' this
  have he_z : (2 : ℤ) * (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 2 - (m : ℤ) := by
    have hle : m ≤ m ^ 2 + 2 := by
      have : m ≤ m * m := Nat.le_mul_self m
      rw [sq]; omega
    have h2 : 2 ∣ m ^ 2 + 2 - m := ⟨2 * j ^ 2 + j + 1, by
      rw [hj]
      have hsq : (2 * j + 1) ^ 2 + 2 = 4 * j ^ 2 + 4 * j + 3 := by ring
      omega⟩
    have hnat := Nat.mul_div_cancel' h2
    have hz : ((2 * ((m ^ 2 + 2 - m) / 2) : ℕ) : ℤ) = ((m ^ 2 + 2 - m : ℕ) : ℤ) := by exact_mod_cast hnat
    rw [Nat.cast_mul, Nat.cast_ofNat] at hz
    rw [hz]; zify [hle]
  obtain ⟨a, ha⟩ := hUV
  have hUV_eq : U = 2 * a + V := by linarith
  have ha_div : (U - V) / 2 = a := by omega
  set sN : ℤ := (((m ^ 2 + 3) / 4 : ℕ) : ℤ)
  set eN : ℤ := (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ)
  have hV'_exact : V' = a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ)) := by
    have h2 : 2 * V' = 2 * (a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ))) := by
      linear_combination hV' - (m : ℤ) * hUV_eq - V * he_z
    omega
  have hU'V'_exact : (U' - V') / 2 = a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN := by
    have h2 : 2 * (U' - V') = 4 * (a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN) := by
      linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUV_eq -
        2 * a * he_z + (m : ℤ) * V * hs_z
    omega
  ext
  · dsimp only [toW16, wMul16, wConj16, s, eps]
    rw [ha_div, hU'V'_exact]
    simp only [sN, eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]
  · dsimp only [toW16, wMul16, wConj16, s, eps]
    rw [ha_div, hV'_exact]
    simp only [eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]

private theorem toW16_neg_snd {U V : ℤ} (hUV : (2 : ℤ) ∣ U - V) :
    toW16 U (-V) = wConj16 (toW16 U V) := by
  obtain ⟨a, ha⟩ := hUV
  have h1 : (U - V) / 2 = a := by omega
  have h2 : (U - (-V)) / 2 = a + V := by omega
  ext <;> dsimp [toW16, wConj16] <;> [rw [h1, h2]; skip] <;> push_cast <;> ring

private theorem m_mod64_congr (m : ℕ) :
    let mr : Fin 64 := ⟨m % 64, Nat.mod_lt m (by norm_num)⟩
    ((((m ^ 2 + 3) / 4 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 16)) ∧
    ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 16)) ∧
    ((((m ^ 2 + 8 - m) / 2 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 16)) ∧
    ((((m ^ 2 + 8 + m) / 2 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 16)) ∧
    ((m : ZMod 16) = (mr.val : ZMod 16)) := by
  intro mr
  set q := m / 64
  have hmq : m = 64 * q + mr.val := (Nat.div_add_mod m 64).symm
  have hmr_le2 : mr.val ≤ mr.val ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self mr.val; omega
  have hmr_le8 : mr.val ≤ mr.val ^ 2 + 8 := by omega
  have hm_le2 : m ≤ m ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self m; omega
  have hm_le8 : m ≤ m ^ 2 + 8 := by omega
  have h16 : (16 : ZMod 16) = 0 := by decide
  have h64 : (64 : ZMod 16) = 0 := by decide
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have hdiv : (m ^ 2 + 3) / 4 = (mr.val ^ 2 + 3) / 4 + 16 * (64 * q ^ 2 + 2 * q * mr.val) := by
      have : m ^ 2 + 3 = (mr.val ^ 2 + 3) + 4 * (16 * (64 * q ^ 2 + 2 * q * mr.val)) := by
        rw [hmq]; ring
      rw [this, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · have hdiv : (m ^ 2 + 2 - m) / 2 =
        (mr.val ^ 2 + 2 - mr.val) / 2 + 16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 2 - m = (mr.val ^ 2 + 2 - mr.val) + 2 * (16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le2, hmr_le2, show 2 * q ≤ 128 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · have hdiv : (m ^ 2 + 8 - m) / 2 =
        (mr.val ^ 2 + 8 - mr.val) / 2 + 16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 8 - m = (mr.val ^ 2 + 8 - mr.val) + 2 * (16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le8, hmr_le8, show 2 * q ≤ 128 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · have hdiv : (m ^ 2 + 8 + m) / 2 =
        (mr.val ^ 2 + 8 + mr.val) / 2 + 16 * (128 * q ^ 2 + 4 * q * mr.val + 2 * q) := by
      have h1 : m ^ 2 + 8 + m = (mr.val ^ 2 + 8 + mr.val) + 2 * (16 * (128 * q ^ 2 + 4 * q * mr.val + 2 * q)) := by
        rw [hmq]; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · rw [hmq]; push_cast; rw [h64]; ring

/-- **Moonshot 1a**: For EVERY odd `m ≥ 7` with `m % 8 ∈ {1, 7}` and `t ≥ 2`,
    `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_mod8_17_impossible {x m t : ℕ} (hm : 7 ≤ m)
    (hm8 : m % 8 = 1 ∨ m % 8 = 7) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  have hodd : Odd m := ⟨m / 2, by omega⟩
  set y := m ^ 2 + 5
  have hm2 : 49 ≤ m ^ 2 := by
    calc 49 = 7 * 7 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hm2_z : (49 : ℤ) ≤ (m : ℤ) ^ 2 := by exact_mod_cast hm2
  set D : ℤ := (m : ℤ) ^ 2 + 4
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 16
  set T2 : ℤ := (m : ℤ) ^ 2 + 2
  set W2 : ℤ := (m : ℤ)
  have hD53 : 53 ≤ D := by dsimp [D]; linarith [hm2_z]
  have hN1 : 1 ≤ N := by dsimp [N]; linarith [hm2_z]
  have hT2_3 : 3 ≤ T2 := by dsimp [T2]; linarith [hm2_z]
  have hD_odd : D % 2 = 1 := by
    obtain ⟨j, hj⟩ := hodd; dsimp [D]
    have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
    rw [hm_z, show (2 * (j : ℤ) + 1) ^ 2 + 4 = 2 * (2 * (j : ℤ) ^ 2 + 2 * (j : ℤ) + 2) + 1 by ring]
    omega
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  have hunit : T2 ^ 2 - D * W2 ^ 2 = 4 := by dsimp [T2, D, W2]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    have hy_z : (y : ℤ) = (m : ℤ) ^ 2 + 5 := by dsimp [y]
    dsimp [D, N]; linear_combination 4 * hpell + (4 * (2 * (x : ℤ) + 1) ^ 2 + 12) * hy_z
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
    rw [← hDy]
    have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
      simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨4 * q, by linear_combination 4 * hq⟩
  set mr : Fin 64 := ⟨m % 64, Nat.mod_lt m (by norm_num)⟩
  have hmr_8 : mr.val % 8 = 1 ∨ mr.val % 8 = 7 := by dsimp [mr]; omega
  have ⟨hs_eq, he_eq, hap_eq, han_eq, hm_eq⟩ := m_mod64_congr m
  have ⟨hpow12, hinv_eps, hno_pos, hno_neg⟩ := m2_add_five_mod16_decide mr hmr_8
  set s : ZMod 16 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 16)
  set eps : ZMod 16 × ZMod 16 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 16), (m : ZMod 16))
  have hpow12' : wPow16 s eps 12 = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hpow12
  have hinv_eps' : wMul16 s eps (wConj16 eps) = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hinv_eps
  have hinv_eps_l : wMul16 s (wConj16 eps) eps = (1, 0) := by
    have : wMul16 s (wConj16 eps) eps = wMul16 s eps (wConj16 eps) := by
      ext <;> dsimp [wMul16] <;> ring
    rw [this, hinv_eps']
  -- Invariant `P U V`: `(2 ∣ U - V)` and `∃ k : Fin 12` tracking BOTH mod-16 hit AND parity (`k % 2` ↔ `U ≡ ±4 mod D`)!
  let P : ℤ → ℤ → Prop := fun U V =>
    (2 : ℤ) ∣ U - V ∧
    ∃ k : Fin 12,
      (k.val % 2 = 0 → D ∣ U - 4) ∧
      (k.val % 2 = 1 → D ∣ U + 4) ∧
      (wU16 (wMul16 s (toW16 U V) (wPow16 s eps k.val)) = 0 ∨
       wU16 (wMul16 s (toW16 U (-V)) (wPow16 s eps k.val)) = 0)
  have hP_init : P (4 * (y : ℤ) ^ t) (2 * (2 * (x : ℤ) + 1)) := by
    refine ⟨⟨2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1), by ring⟩, ⟨0, by omega⟩,
      fun _ => hcong, fun h => by simp at h, Or.inl ?_⟩
    rw [wPow16, wMul16_one_right]
    have hdiv : (4 * (y : ℤ) ^ t - 2 * (2 * (x : ℤ) + 1)) / 2 = 2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1) := by
      omega
    dsimp [wU16, toW16]; rw [hdiv]; push_cast
    have h2y : 2 ∣ y := by
      obtain ⟨j, hj⟩ := hodd
      dsimp [y]; rw [hj]
      exact ⟨2 * j ^ 2 + 2 * j + 3, by ring⟩
    have h16_dvd : (16 : ℤ) ∣ 4 * (y : ℤ) ^ t := by
      obtain ⟨q, hq⟩ := h2y
      have h4 : (4 : ℤ) ∣ (y : ℤ) ^ t := by
        have h4_y2 : (4 : ℤ) ∣ (y : ℤ) ^ 2 := ⟨(q : ℤ) ^ 2, by rw [hq]; push_cast; ring⟩
        exact dvd_trans h4_y2 (pow_dvd_pow (y : ℤ) ht)
      obtain ⟨r, hr⟩ := h4
      exact ⟨r, by linear_combination 4 * hr⟩
    have h0 : ((4 * (y : ℤ) ^ t : ℤ) : ZMod 16) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ 16).mpr h16_dvd
    push_cast at h0
    linear_combination h0
  have hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V' := by
    intro U V U' V' hU' hV' ⟨hUV, k, hk_ev, hk_od, hk⟩
    have hUVa : (2 : ℤ) ∣ U - |V| := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]; obtain ⟨a, ha⟩ := hUV; exact ⟨a + V, by linarith⟩
    have hstep_w : toW16 U' V' = wMul16 s (toW16 U |V|) (wConj16 eps) :=
      toW16_step_mul hodd hUVa hU' hV'
    have hU'V' : (2 : ℤ) ∣ U' - V' := by
      obtain ⟨a, ha⟩ := hUVa
      obtain ⟨j, hj⟩ := hodd
      have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
      have hUVa_eq : U = 2 * a + |V| := by linarith
      dsimp [T2, D, W2] at hU' hV'
      refine ⟨a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
          |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1), ?_⟩
      have h4 : 2 * (U' - V') =
          4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
            |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)) := by
        linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUVa_eq +
          (by rw [hm_z]; ring :
            ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * (2 * a + |V|) -
            ((m : ℤ) ^ 2 + 4) * (m : ℤ) * |V| - ((m : ℤ) ^ 2 + 2) * |V| =
            4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
              |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)))
      omega
    have hU'_neg : D ∣ U' + U := by
      have h2d : D ∣ 2 * (U' + U) := ⟨U - W2 * |V|, by
        have hT2D : T2 = D - 2 := by dsimp [T2, D]; ring
        linear_combination hU' - U * hT2D⟩
      exact hcopD2.dvd_of_dvd_mul_left h2d
    have hflip_ev : k.val % 2 = 1 → D ∣ U' - 4 := by
      intro ho
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_od ho
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hflip_od : k.val % 2 = 0 → D ∣ U' + 4 := by
      intro he
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_ev he
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hk_abs :
        wU16 (wMul16 s (toW16 U |V|) (wPow16 s eps k.val)) = 0 ∨
        wU16 (wMul16 s (toW16 U (-|V|)) (wPow16 s eps k.val)) = 0 := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt, neg_neg]; exact hk.symm
    refine ⟨hU'V', ?_⟩
    rcases hk_abs with hpos_k | hneg_k
    · refine ⟨⟨(k.val + 1) % 12, Nat.mod_lt _ (by norm_num)⟩,
        fun h => hflip_ev (by dsimp at h; omega), fun h => hflip_od (by dsimp at h; omega), Or.inl ?_⟩
      have hpow_shift : wMul16 s (wConj16 eps) (wPow16 s eps ((k.val + 1) % 12)) = wPow16 s eps k.val := by
        have h1 : wPow16 s eps 1 = eps := by
          rw [wPow16, wPow16]; ext <;> dsimp [wMul16] <;> ring
        by_cases hk11 : k.val = 11
        · rw [hk11, show (11 + 1) % 12 = 0 by decide, wPow16, wMul16_one_right]
          have h12 : wPow16 s eps 12 = wMul16 s eps (wPow16 s eps 11) := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow16_add, h1]
          calc wConj16 eps = wMul16 s (wConj16 eps) (1, 0) := (wMul16_one_right s _).symm
            _ = wMul16 s (wConj16 eps) (wMul16 s eps (wPow16 s eps 11)) := by rw [← hpow12', h12]
            _ = wMul16 s (wMul16 s (wConj16 eps) eps) (wPow16 s eps 11) := (wMul16_assoc s _ _ _).symm
            _ = wPow16 s eps 11 := by rw [hinv_eps_l]; ext <;> dsimp [wMul16] <;> ring
        · have hmod : (k.val + 1) % 12 = k.val + 1 := Nat.mod_eq_of_lt (by omega)
          rw [hmod, show k.val + 1 = 1 + k.val by omega, wPow16_add, h1, ← wMul16_assoc, hinv_eps_l]
          ext <;> dsimp [wMul16] <;> ring
      rw [hstep_w, wMul16_assoc, hpow_shift]
      exact hpos_k
    · refine ⟨⟨(k.val + 11) % 12, Nat.mod_lt _ (by norm_num)⟩,
        fun h => hflip_ev (by dsimp at h; omega), fun h => hflip_od (by dsimp at h; omega), Or.inr ?_⟩
      have hconj_step : toW16 U' (-V') = wMul16 s (toW16 U (-|V|)) eps := by
        rw [toW16_neg_snd hU'V', hstep_w, wConj16_mul, ← toW16_neg_snd hUVa]
        have hcc : wConj16 (wConj16 eps) = eps := by ext <;> dsimp [wConj16] <;> ring
        rw [hcc]
      have hpow_shift : wMul16 s eps (wPow16 s eps ((k.val + 11) % 12)) = wPow16 s eps k.val := by
        have h1 : wPow16 s eps 1 = eps := by
          rw [wPow16, wPow16]; ext <;> dsimp [wMul16] <;> ring
        by_cases hk0 : k.val = 0
        · rw [hk0, show (0 + 11) % 12 = 11 by decide, wPow16]
          have h12 : wMul16 s eps (wPow16 s eps 11) = wPow16 s eps 12 := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow16_add, h1]
          rw [h12, hpow12']
        · have hmod : (k.val + 11) % 12 = k.val - 1 := by omega
          rw [hmod]
          calc wMul16 s eps (wPow16 s eps (k.val - 1))
              = wMul16 s (wPow16 s eps 1) (wPow16 s eps (k.val - 1)) := by rw [h1]
            _ = wPow16 s eps (1 + (k.val - 1)) := (wPow16_add s eps 1 (k.val - 1)).symm
            _ = wPow16 s eps k.val := by rw [show 1 + (k.val - 1) = k.val by omega]
      rw [hconj_step, wMul16_assoc, hpow_shift]
      exact hneg_k
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, _, hP₀⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd hN1 hT2_3 (by dsimp [W2]; omega)
      hunit P hP_step (by positivity) hnorm4 (Or.inl hcong) hP_init
  obtain ⟨_, k, hk_ev, hk_od, hk⟩ := hP₀
  have hU₀_lt : U₀ < 2 * D - 4 := by
    set a : ℤ := (m : ℤ) - 5
    have ha : 0 ≤ a := by omega
    have hdiff : (2 * D - 4) ^ 2 - N * (T2 + 2) =
        a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by
      dsimp [a, D, N, T2]; ring
    have hpos : 0 < a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by positivity
    exact sq_lt_of_pos_local hU₀_pos.le (by omega) (by linarith)
  -- Odd `k` is impossible (forces `U₀ = D - 4 = m^2`, `V₀^2 = m^2 - 16`)
  have hk_even : k.val % 2 = 0 := by
    by_contra hne
    have hod : k.val % 2 = 1 := by omega
    obtain ⟨q, hq⟩ := hk_od hod
    have hq1 : q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
      · by_cases hq0 : q ≤ 0
        · have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
        · omega
    have hUDm4 : U₀ = (m : ℤ) ^ 2 := by rw [hq1] at hq; dsimp [D] at hq; linarith
    rw [hUDm4] at hnorm₀
    have hV_eq : D * V₀ ^ 2 = D * ((m : ℤ) ^ 2 - 16) := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 - 16 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
    set Va : ℤ := |V₀|
    have hfac : ((m : ℤ) - Va) * ((m : ℤ) + Va) = 16 := by
      have : Va ^ 2 = (m : ℤ) ^ 2 - 16 := by dsimp [Va]; rw [sq_abs]; exact hVsq
      linear_combination -this
    have hsum : 7 ≤ (m : ℤ) + Va := by have := abs_nonneg V₀; omega
    by_cases hle0 : (m : ℤ) - Va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + Va); omega
    · by_cases hge3 : 3 ≤ (m : ℤ) - Va
      · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ (m : ℤ) + Va); linarith
      · have h12 : (m : ℤ) - Va = 1 ∨ (m : ℤ) - Va = 2 := by omega
        rcases h12 with h1 | h2
        · rw [h1, one_mul] at hfac; omega
        · rw [h2] at hfac; omega
  -- Even `k` forces `U₀ = m^2 + 8`, `V₀ = ±m`
  obtain ⟨q, hq⟩ := hk_ev hk_even
  have hq01 : q = 0 ∨ q = 1 := by
    by_cases hq2 : 2 ≤ q
    · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
    · by_cases hqn : q ≤ -1
      · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
      · omega
  have hU₀V₀ : U₀ = (m : ℤ) ^ 2 + 8 ∧ (V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ)) := by
    rcases hq01 with rfl | rfl
    · exfalso
      have hU4 : U₀ = 4 := by omega
      rw [hU4] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by dsimp [D, N] at hnorm₀ ⊢; linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · have hUD4 : U₀ = (m : ℤ) ^ 2 + 8 := by dsimp [D] at hq ⊢; linarith
      rw [hUD4] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (m : ℤ) ^ 2 := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
      have hVm : V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ) := by
        have : (V₀ - (m : ℤ)) * (V₀ + (m : ℤ)) = 0 := by linear_combination hVsq
        rcases mul_eq_zero.mp this with h1 | h2 <;> [left; right] <;> linarith
      exact ⟨hUD4, hVm⟩
  obtain ⟨hU₀_eq, hV₀_eq⟩ := hU₀V₀
  have htoW_pos : toW16 ((m : ℤ) ^ 2 + 8) (m : ℤ) =
      ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 16), (mr.val : ZMod 16)) := by
    have hle : m ≤ m ^ 2 + 8 := by rw [sq]; have := Nat.le_mul_self m; omega
    have hdiv : (((m : ℤ) ^ 2 + 8 - (m : ℤ)) / 2) = (((m ^ 2 + 8 - m) / 2 : ℕ) : ℤ) := by
      have hsub : (m : ℤ) ^ 2 + 8 - (m : ℤ) = ((m ^ 2 + 8 - m : ℕ) : ℤ) := by zify [hle]
      rw [hsub]; exact_mod_cast (rfl : ((m ^ 2 + 8 - m) / 2 : ℕ) = (m ^ 2 + 8 - m) / 2)
    ext <;> dsimp [toW16]
    · rw [hdiv]; push_cast; exact hap_eq
    · exact hm_eq
  have htoW_neg : toW16 ((m : ℤ) ^ 2 + 8) (-(m : ℤ)) =
      ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 16), -(mr.val : ZMod 16)) := by
    have hdiv : (((m : ℤ) ^ 2 + 8 - (-(m : ℤ))) / 2) = (((m ^ 2 + 8 + m) / 2 : ℕ) : ℤ) := by
      have hadd : (m : ℤ) ^ 2 + 8 - (-(m : ℤ)) = ((m ^ 2 + 8 + m : ℕ) : ℤ) := by push_cast; ring
      rw [hadd]; exact_mod_cast (rfl : ((m ^ 2 + 8 + m) / 2 : ℕ) = (m ^ 2 + 8 + m) / 2)
    ext <;> dsimp [toW16]
    · rw [hdiv]; push_cast; exact han_eq
    · push_cast; rw [hm_eq]
  rw [hU₀_eq] at hk
  have hne_pos : wU16 (wMul16 s (toW16 ((m : ℤ) ^ 2 + 8) (m : ℤ)) (wPow16 s eps k.val)) ≠ 0 := by
    rw [htoW_pos, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_pos k hk_even
  have hne_neg : wU16 (wMul16 s (toW16 ((m : ℤ) ^ 2 + 8) (-(m : ℤ))) (wPow16 s eps k.val)) ≠ 0 := by
    rw [htoW_neg, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_neg k hk_even
  rcases hV₀_eq with rfl | rfl
  · rcases hk with h1 | h2
    · exact hne_pos h1
    · exact hne_neg h2
  · rw [neg_neg] at hk
    rcases hk with h1 | h2
    · exact hne_neg h1
    · exact hne_pos h2

/-! ## 2. Lucas Collapse `L_{2n} = L_n^2 + 2` for `m % 8 ∈ {3, 5}` -/

/-- Standard Fibonacci & Lucas sequences in `ℤ`. -/
def fibZ : ℕ → ℤ
  | 0 => 0
  | 1 => 1
  | n + 2 => fibZ (n + 1) + fibZ n

def lucasZ : ℕ → ℤ
  | 0 => 2
  | 1 => 1
  | n + 2 => lucasZ (n + 1) + lucasZ n

private theorem lucasZ_even_rec (n : ℕ) :
    lucasZ (2 * (n + 2)) = 3 * lucasZ (2 * (n + 1)) - lucasZ (2 * n) := by
  have h1 : 2 * (n + 2) = 2 * n + 4 := by omega
  have h2 : 2 * (n + 1) = 2 * n + 2 := by omega
  rw [h1, h2]
  simp only [lucasZ]
  ring

private theorem fib_lucas_pair : ∀ n : ℕ,
    lucasZ (2 * n) = lucasZ n ^ 2 - 2 * (-1 : ℤ) ^ n ∧
    lucasZ (2 * n + 1) = lucasZ n * lucasZ (n + 1) - (-1 : ℤ) ^ n ∧
    lucasZ (n + 1) ^ 2 - lucasZ n * lucasZ (n + 2) = 5 * (-1 : ℤ) ^ (n + 1)
  | 0 => by simp [lucasZ]
  | n + 1 => by
    obtain ⟨ih1, ih2, ih3⟩ := fib_lucas_pair n
    have hstep1 : lucasZ (2 * (n + 1)) = lucasZ (n + 1) ^ 2 - 2 * (-1 : ℤ) ^ (n + 1) := by
      have h2n2 : lucasZ (2 * (n + 1)) = lucasZ (2 * n + 1) + lucasZ (2 * n) := by
        rw [show 2 * (n + 1) = 2 * n + 2 by omega]; rfl
      have hL2 : lucasZ (n + 2) = lucasZ (n + 1) + lucasZ n := rfl
      rw [h2n2, ih1, ih2, pow_succ]
      linear_combination -ih3 - lucasZ n * hL2
    have hstep2 : lucasZ (2 * (n + 1) + 1) = lucasZ (n + 1) * lucasZ (n + 2) - (-1 : ℤ) ^ (n + 1) := by
      have h2n3 : lucasZ (2 * (n + 1) + 1) = lucasZ (2 * (n + 1)) + lucasZ (2 * n + 1) := by
        rw [show 2 * (n + 1) + 1 = 2 * n + 3 by omega, show 2 * (n + 1) = 2 * n + 2 by omega]; rfl
      have hL2 : lucasZ (n + 2) = lucasZ (n + 1) + lucasZ n := rfl
      rw [h2n3, hstep1, ih2, pow_succ]
      linear_combination -lucasZ (n + 1) * hL2
    have hstep3 : lucasZ (n + 2) ^ 2 - lucasZ (n + 1) * lucasZ (n + 3) = 5 * (-1 : ℤ) ^ (n + 2) := by
      have hL2 : lucasZ (n + 2) = lucasZ (n + 1) + lucasZ n := rfl
      have hL3 : lucasZ (n + 3) = lucasZ (n + 2) + lucasZ (n + 1) := rfl
      rw [hL3, pow_succ]
      linear_combination -ih3 + lucasZ (n + 2) * hL2
    exact ⟨hstep1, hstep2, hstep3⟩

/-- For every odd `n`, `L_{2n} = L_n^2 + 2`. -/
theorem lucasZ_two_mul_odd {n : ℕ} (hodd : Odd n) :
    lucasZ (2 * n) = lucasZ n ^ 2 + 2 := by
  have h := (fib_lucas_pair n).1
  rw [hodd.neg_one_pow] at h
  linarith

/-- Forward/backward `U`-recurrence in `𝒪_K` with trace `T2 = m^2 + 2` and norm `+1`. -/
def uSeqRec (T2 U0 U1 : ℤ) : ℕ → ℤ
  | 0 => U0
  | 1 => U1
  | n + 2 => T2 * uSeqRec T2 U0 U1 (n + 1) - uSeqRec T2 U0 U1 n

private theorem uSeqRec_shift (T2 U0 U1 : ℤ) :
    ∀ n : ℕ, uSeqRec T2 U0 U1 (n + 1) = uSeqRec T2 U1 (T2 * U1 - U0) n
  | 0 => rfl
  | 1 => rfl
  | n + 2 => by
    change T2 * uSeqRec T2 U0 U1 (n + 2) - uSeqRec T2 U0 U1 (n + 1) =
      T2 * uSeqRec T2 U1 (T2 * U1 - U0) (n + 1) - uSeqRec T2 U1 (T2 * U1 - U0) n
    rw [uSeqRec_shift T2 U0 U1 (n + 1), uSeqRec_shift T2 U0 U1 n]

private theorem uSeqRec_mod_y_pos (m : ℤ) :
    let y : ℤ := m ^ 2 + 5
    ∀ k : ℕ,
      (k = 0 → y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) k - 3) ∧
      (1 ≤ k → y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) k -
        (-1 : ℤ) ^ k * lucasZ (2 * (k - 1))) := by
  intro y
  -- Prove stronger two-step pair for `k ≥ 1`
  have hmain : ∀ j : ℕ,
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 1) -
        (-1 : ℤ) ^ (j + 1) * lucasZ (2 * j) ∧
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 2) -
        (-1 : ℤ) ^ (j + 2) * lucasZ (2 * (j + 1)) := by
    intro j
    induction j with
    | zero =>
      constructor
      · refine ⟨m ^ 2 + 2, ?_⟩
        simp only [uSeqRec, lucasZ, pow_one, mul_zero]; dsimp [y]; ring
      · refine ⟨m ^ 4 + 4 * m ^ 2 + 1, ?_⟩
        simp only [uSeqRec, lucasZ]; dsimp [y]; ring
    | succ j ih =>
      obtain ⟨h1, h2⟩ := ih
      refine ⟨h2, ?_⟩
      obtain ⟨q1, hq1⟩ := h1
      obtain ⟨q2, hq2⟩ := h2
      have hrec_u : uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 3) =
          (m ^ 2 + 2) * uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 2) -
          uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 1) := rfl
      have hrec_L := lucasZ_even_rec j
      refine ⟨(m ^ 2 + 2) * q2 - q1 + (-1 : ℤ) ^ (j + 2) * lucasZ (2 * (j + 1)), ?_⟩
      rw [hrec_u, show j + 1 + 2 = j + 3 by omega, show j + 1 + 1 = j + 2 by omega]
      have hpow : (-1 : ℤ) ^ (j + 3) = -(-1 : ℤ) ^ (j + 2) := by rw [pow_succ]; ring
      have hpow2 : (-1 : ℤ) ^ (j + 2) = -(-1 : ℤ) ^ (j + 1) := by rw [pow_succ]; ring
      have hT2y : m ^ 2 + 2 = y - 3 := by dsimp [y]; ring
      rw [hpow]
      linear_combination (m ^ 2 + 2) * hq2 - hq1 +
        (-1 : ℤ) ^ (j + 2) * hrec_L +
        (-1 : ℤ) ^ (j + 2) * lucasZ (2 * (j + 1)) * hT2y +
        lucasZ (2 * j) * hpow2
  intro k
  constructor
  · rintro rfl; exact ⟨1, by simp only [uSeqRec]; dsimp [y]; ring⟩
  · intro hk1
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    simpa using (hmain j).1

private theorem uSeqRec_mod_y_neg (m : ℤ) :
    let y : ℤ := m ^ 2 + 5
    ∀ k : ℕ,
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) k -
        (-1 : ℤ) ^ k * lucasZ (2 * (k + 1)) := by
  intro y
  have hmain : ∀ k : ℕ,
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) k -
        (-1 : ℤ) ^ k * lucasZ (2 * (k + 1)) ∧
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) (k + 1) -
        (-1 : ℤ) ^ (k + 1) * lucasZ (2 * (k + 2)) := by
    intro k
    induction k with
    | zero =>
      constructor
      · exact ⟨1, by simp only [uSeqRec, lucasZ]; dsimp [y]; ring⟩
      · refine ⟨3, ?_⟩
        simp only [uSeqRec, lucasZ, pow_one]; dsimp [y]; ring
    | succ k ih =>
      obtain ⟨h1, h2⟩ := ih
      refine ⟨h2, ?_⟩
      obtain ⟨q1, hq1⟩ := h1
      obtain ⟨q2, hq2⟩ := h2
      have hrec_u : uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) (k + 2) =
          (m ^ 2 + 2) * uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) (k + 1) -
          uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) k := rfl
      have hrec_L := lucasZ_even_rec (k + 1)
      refine ⟨(m ^ 2 + 2) * q2 - q1 + (-1 : ℤ) ^ (k + 1) * lucasZ (2 * (k + 2)), ?_⟩
      rw [hrec_u]
      have hpow : (-1 : ℤ) ^ (k + 2) = -(-1 : ℤ) ^ (k + 1) := by rw [pow_succ]; ring
      have hpow2 : (-1 : ℤ) ^ (k + 1) = -(-1 : ℤ) ^ k := by rw [pow_succ]; ring
      have hT2y : m ^ 2 + 2 = y - 3 := by dsimp [y]; ring
      rw [hpow]
      linear_combination (m ^ 2 + 2) * hq2 - hq1 +
        (-1 : ℤ) ^ (k + 1) * hrec_L +
        (-1 : ℤ) ^ (k + 1) * lucasZ (2 * (k + 2)) * hT2y +
        lucasZ (2 * (k + 1)) * hpow2
  intro k
  exact (hmain k).1

private theorem exists_prime_mod8_57_dvd {a : ℕ} (ha : a % 8 = 5 ∨ a % 8 = 7) :
    ∃ p : ℕ, Nat.Prime p ∧ (p % 8 = 5 ∨ p % 8 = 7) ∧ p ∣ a := by
  induction a using Nat.strong_induction_on with
  | h a ih =>
    have ha2 : 2 ≤ a := by omega
    by_cases hp : Nat.Prime a
    · exact ⟨a, hp, ha, dvd_refl a⟩
    · obtain ⟨b, hb_dvd, hb_gt1, hb_lt⟩ := Nat.exists_dvd_of_not_prime2 ha2 hp
      obtain ⟨c, hc⟩ := hb_dvd
      have hc_lt : c < a := by
        have h2 : 2 * c ≤ b * c := Nat.mul_le_mul_right c (by omega)
        omega
      have hbc_odd : b % 2 = 1 ∧ c % 2 = 1 := by
        have hmod : (b % 2 * (c % 2)) % 2 = 1 := by
          rw [← Nat.mul_mod, ← hc]; omega
        have hb2 : b % 2 = 0 ∨ b % 2 = 1 := by omega
        have hc2 : c % 2 = 0 ∨ c % 2 = 1 := by omega
        rcases hb2 with h1 | h1 <;> rcases hc2 with h2 | h2 <;> simp_all
      have hmod8 : (b % 8 * (c % 8)) % 8 = a % 8 := by
        rw [← Nat.mul_mod, ← hc]
      by_cases hb57 : b % 8 = 5 ∨ b % 8 = 7
      · obtain ⟨p, hp, hp8, hpb⟩ := ih b hb_lt hb57
        exact ⟨p, hp, hp8, dvd_trans hpb ⟨c, hc⟩⟩
      · have hc57 : c % 8 = 5 ∨ c % 8 = 7 := by
          have hb13 : b % 8 = 1 ∨ b % 8 = 3 := by omega
          rcases hb13 with h | h <;> rw [h] at hmod8 <;> omega
        obtain ⟨p, hp, hp8, hpc⟩ := ih c hc_lt hc57
        exact ⟨p, hp, hp8, dvd_trans hpc ⟨b, by rw [hc, Nat.mul_comm]⟩⟩

private theorem not_prime_mod8_57_dvd_sq_add_two {p : ℕ} (hp : Nat.Prime p)
    (hp8 : p % 8 = 5 ∨ p % 8 = 7) (L : ℤ) (hdvd : (p : ℤ) ∣ L ^ 2 + 2) : False := by
  haveI : Fact (Nat.Prime p) := ⟨hp⟩
  have hp_ne2 : p ≠ 2 := by omega
  have hsq : IsSquare (-2 : ZMod p) := by
    refine ⟨(L : ZMod p), ?_⟩
    have h0 : ((L ^ 2 + 2 : ℤ) : ZMod p) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr hdvd
    push_cast at h0
    linear_combination -h0
  have hleg1 : legendreSym p (-2 : ℤ) = 1 := by
    have hne : ((-2 : ℤ) : ZMod p) ≠ 0 := by
      intro h0
      have hd : (p : ℤ) ∣ -2 := (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mp h0
      have hd2 : (p : ℤ) ∣ 2 := by simpa using dvd_neg.mp hd
      have := Int.le_of_dvd (by norm_num) hd2
      omega
    exact (legendreSym.eq_one_iff p hne).mpr (by simpa using hsq)
  have hleg_neg : legendreSym p (-2 : ℤ) = -1 := by
    have h2 : legendreSym p (-2 : ℤ) = legendreSym p (-1 : ℤ) * legendreSym p (2 : ℤ) := by
      rw [show (-2 : ℤ) = (-1 : ℤ) * 2 by ring, legendreSym.mul]
    rw [h2, legendreSym.at_neg_one hp_ne2, legendreSym.at_two hp_ne2]
    rcases hp8 with h5 | h7
    · have h4 : p % 4 = 1 := by omega
      have hχ4 : ZMod.χ₄ (p : ZMod 4) = 1 := by
        have : (p : ZMod 4) = 1 := by
          rw [show (1 : ZMod 4) = ((1 : ℕ) : ZMod 4) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      have hχ8 : ZMod.χ₈ (p : ZMod 8) = -1 := by
        have : (p : ZMod 8) = 5 := by
          rw [show (5 : ZMod 8) = ((5 : ℕ) : ZMod 8) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      rw [hχ4, hχ8]; norm_num
    · have hχ4 : ZMod.χ₄ (p : ZMod 4) = -1 := by
        have : (p : ZMod 4) = 3 := by
          rw [show (3 : ZMod 4) = ((3 : ℕ) : ZMod 4) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      have hχ8 : ZMod.χ₈ (p : ZMod 8) = 1 := by
        have : (p : ZMod 8) = 7 := by
          rw [show (7 : ZMod 8) = ((7 : ℕ) : ZMod 8) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      rw [hχ4, hχ8]; norm_num
  omega

/-- **Moonshot 1b**: For EVERY odd `m ≥ 7` with `m % 8 ∈ {3, 5}` and `t ≥ 2`,
    `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_mod8_35_impossible {x m t : ℕ} (hm : 7 ≤ m)
    (hm8 : m % 8 = 3 ∨ m % 8 = 5) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  have hodd : Odd m := ⟨m / 2, by omega⟩
  set y := m ^ 2 + 5
  have hm2 : 49 ≤ m ^ 2 := by
    calc 49 = 7 * 7 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hm2_z : (49 : ℤ) ≤ (m : ℤ) ^ 2 := by exact_mod_cast hm2
  set D : ℤ := (m : ℤ) ^ 2 + 4
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 16
  set T2 : ℤ := (m : ℤ) ^ 2 + 2
  set W2 : ℤ := (m : ℤ)
  have hD53 : 53 ≤ D := by dsimp [D]; linarith [hm2_z]
  have hN1 : 1 ≤ N := by dsimp [N]; linarith [hm2_z]
  have hT2_3 : 3 ≤ T2 := by dsimp [T2]; linarith [hm2_z]
  have hD_odd : D % 2 = 1 := by
    obtain ⟨j, hj⟩ := hodd; dsimp [D]
    have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
    rw [hm_z, show (2 * (j : ℤ) + 1) ^ 2 + 4 = 2 * (2 * (j : ℤ) ^ 2 + 2 * (j : ℤ) + 2) + 1 by ring]
    omega
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  have hunit : T2 ^ 2 - D * W2 ^ 2 = 4 := by dsimp [T2, D, W2]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  have hy_z : (y : ℤ) = (m : ℤ) ^ 2 + 5 := by dsimp [y]
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    dsimp [D, N]; linear_combination 4 * hpell + (4 * (2 * (x : ℤ) + 1) ^ 2 + 12) * hy_z
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
    rw [← hDy]
    have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
      simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨4 * q, by linear_combination 4 * hq⟩
  -- Invariant `P U V`: tracks exact parity `k % 2` AND `y ∣ uSeqRec T2 U U1_± k`!
  let P : ℤ → ℤ → Prop := fun U V =>
    (2 : ℤ) ∣ U - V ∧
    ∃ k : ℕ,
      (Even k → D ∣ U - 4) ∧
      (Odd k → D ∣ U + 4) ∧
      ((y : ℤ) ∣ uSeqRec T2 U ((T2 * U + D * W2 * V) / 2) k ∨
       (y : ℤ) ∣ uSeqRec T2 U ((T2 * U - D * W2 * V) / 2) k)
  have hP_init : P (4 * (y : ℤ) ^ t) (2 * (2 * (x : ℤ) + 1)) := by
    refine ⟨⟨2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1), by ring⟩, 0,
      fun _ => hcong, fun h => absurd h (by decide), Or.inl ?_⟩
    simp only [uSeqRec]
    have hyt : (y : ℤ) ∣ (y : ℤ) ^ t := dvd_pow_self (y : ℤ) (by omega)
    exact dvd_mul_of_dvd_right hyt 4
  have hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V' := by
    intro U V U' V' hU' hV' ⟨hUV, k, hk_ev, hk_od, hk⟩
    have hUVa : (2 : ℤ) ∣ U - |V| := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]; obtain ⟨a, ha⟩ := hUV; exact ⟨a + V, by linarith⟩
    have hU'V' : (2 : ℤ) ∣ U' - V' := by
      obtain ⟨a, ha⟩ := hUVa
      obtain ⟨j, hj⟩ := hodd
      have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
      have hUVa_eq : U = 2 * a + |V| := by linarith
      dsimp [T2, D, W2] at hU' hV'
      refine ⟨a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
          |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1), ?_⟩
      have h4 : 2 * (U' - V') =
          4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
            |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)) := by
        linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUVa_eq +
          (by rw [hm_z]; ring :
            ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * (2 * a + |V|) -
            ((m : ℤ) ^ 2 + 4) * (m : ℤ) * |V| - ((m : ℤ) ^ 2 + 2) * |V| =
            4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
              |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)))
      omega
    have hU'_neg : D ∣ U' + U := by
      have h2d : D ∣ 2 * (U' + U) := ⟨U - W2 * |V|, by
        have hT2D : T2 = D - 2 := by dsimp [T2, D]; ring
        linear_combination hU' - U * hT2D⟩
      exact hcopD2.dvd_of_dvd_mul_left h2d
    have hflip_ev : Odd k → D ∣ U' - 4 := by
      intro ho
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_od ho
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hflip_od : Even k → D ∣ U' + 4 := by
      intro he
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_ev he
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hpos_div : (T2 * U' + D * W2 * V') / 2 = U := by
      have h2 : T2 * U' + D * W2 * V' = 2 * U := by
        have h4 : 2 * (T2 * U' + D * W2 * V') = 4 * U := by
          linear_combination T2 * hU' + D * W2 * hV' + U * hunit
        omega
      omega
    have hneg_div : (T2 * U - D * W2 * |V|) / 2 = U' := by omega
    have hplus_div : (T2 * U + D * W2 * |V|) / 2 = T2 * U - U' := by omega
    have hback_div : (T2 * U' - D * W2 * V') / 2 = T2 * U' - U := by
      have h2 : T2 * U' + D * W2 * V' = 2 * U := by
        have h4 : 2 * (T2 * U' + D * W2 * V') = 4 * U := by
          linear_combination T2 * hU' + D * W2 * hV' + U * hunit
        omega
      omega
    have hk_abs :
        (y : ℤ) ∣ uSeqRec T2 U ((T2 * U + D * W2 * |V|) / 2) k ∨
        (y : ℤ) ∣ uSeqRec T2 U ((T2 * U - D * W2 * |V|) / 2) k := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]
        have h1 : T2 * U + D * W2 * (-V) = T2 * U - D * W2 * V := by ring
        have h2 : T2 * U - D * W2 * (-V) = T2 * U + D * W2 * V := by ring
        rw [h1, h2]; exact hk.symm
    refine ⟨hU'V', ?_⟩
    rcases hk_abs with hpos_k | hneg_k
    · refine ⟨k + 1, fun h => hflip_ev (Nat.not_even_iff_odd.mp (Nat.even_add_one.mp h)),
        fun h => hflip_od (Nat.not_odd_iff_even.mp (Nat.odd_add_one.mp h)), Or.inl ?_⟩
      rw [hpos_div, uSeqRec_shift, ← hplus_div]
      exact hpos_k
    · cases k with
      | zero =>
        refine ⟨1, fun h => absurd h (by decide), fun _ => hflip_od ⟨0, rfl⟩, Or.inl ?_⟩
        simp only [uSeqRec] at hneg_k ⊢
        rw [hpos_div]; exact hneg_k
      | succ k' =>
        refine ⟨k', fun h => hflip_ev (Nat.odd_add_one.mpr (Nat.not_odd_iff_even.mpr h)),
          fun h => hflip_od (Nat.even_add_one.mpr (Nat.not_even_iff_odd.mpr h)), Or.inr ?_⟩
        rw [hneg_div, uSeqRec_shift] at hneg_k
        rw [hback_div]
        exact hneg_k
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, _, hP₀⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd hN1 hT2_3 (by dsimp [W2]; omega)
      hunit P hP_step (by positivity) hnorm4 (Or.inl hcong) hP_init
  obtain ⟨_, k, hk_ev, hk_od, hk⟩ := hP₀
  have hU₀_lt : U₀ < 2 * D - 4 := by
    set a : ℤ := (m : ℤ) - 5
    have ha : 0 ≤ a := by omega
    have hdiff : (2 * D - 4) ^ 2 - N * (T2 + 2) =
        a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by
      dsimp [a, D, N, T2]; ring
    have hpos : 0 < a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by positivity
    exact sq_lt_of_pos_local hU₀_pos.le (by omega) (by linarith)
  have hk_even : Even k := by
    by_contra hne
    have hod : Odd k := Nat.not_even_iff_odd.mp hne
    obtain ⟨q, hq⟩ := hk_od hod
    have hq1 : q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
      · by_cases hq0 : q ≤ 0
        · have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
        · omega
    have hUDm4 : U₀ = (m : ℤ) ^ 2 := by rw [hq1] at hq; dsimp [D] at hq; linarith
    rw [hUDm4] at hnorm₀
    have hV_eq : D * V₀ ^ 2 = D * ((m : ℤ) ^ 2 - 16) := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 - 16 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
    set Va : ℤ := |V₀|
    have hfac : ((m : ℤ) - Va) * ((m : ℤ) + Va) = 16 := by
      have : Va ^ 2 = (m : ℤ) ^ 2 - 16 := by dsimp [Va]; rw [sq_abs]; exact hVsq
      linear_combination -this
    have hsum : 7 ≤ (m : ℤ) + Va := by have := abs_nonneg V₀; omega
    by_cases hle0 : (m : ℤ) - Va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + Va); omega
    · by_cases hge3 : 3 ≤ (m : ℤ) - Va
      · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ (m : ℤ) + Va); linarith
      · have h12 : (m : ℤ) - Va = 1 ∨ (m : ℤ) - Va = 2 := by omega
        rcases h12 with h1 | h2
        · rw [h1, one_mul] at hfac; omega
        · rw [h2] at hfac; omega
  obtain ⟨q, hq⟩ := hk_ev hk_even
  have hq01 : q = 0 ∨ q = 1 := by
    by_cases hq2 : 2 ≤ q
    · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
    · by_cases hqn : q ≤ -1
      · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
      · omega
  have hU₀V₀ : U₀ = (m : ℤ) ^ 2 + 8 ∧ (V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ)) := by
    rcases hq01 with rfl | rfl
    · exfalso
      have hU4 : U₀ = 4 := by omega
      rw [hU4] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by dsimp [D, N] at hnorm₀ ⊢; linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · have hUD4 : U₀ = (m : ℤ) ^ 2 + 8 := by dsimp [D] at hq ⊢; linarith
      rw [hUD4] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (m : ℤ) ^ 2 := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
      have hVm : V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ) := by
        have : (V₀ - (m : ℤ)) * (V₀ + (m : ℤ)) = 0 := by linear_combination hVsq
        rcases mul_eq_zero.mp this with h1 | h2 <;> [left; right] <;> linarith
      exact ⟨hUD4, hVm⟩
  obtain ⟨hU₀_eq, hV₀_eq⟩ := hU₀V₀
  have hdiv_pos : (T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (m : ℤ)) / 2 =
      (m : ℤ) ^ 4 + 7 * (m : ℤ) ^ 2 + 8 := by
    have : T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (m : ℤ) =
        2 * ((m : ℤ) ^ 4 + 7 * (m : ℤ) ^ 2 + 8) := by dsimp [T2, D, W2]; ring
    omega
  have hdiv_neg : (T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (m : ℤ)) / 2 =
      3 * (m : ℤ) ^ 2 + 8 := by
    have : T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (m : ℤ) =
        2 * (3 * (m : ℤ) ^ 2 + 8) := by dsimp [T2, D, W2]; ring
    omega
  have hk_m :
      (y : ℤ) ∣ uSeqRec ((m : ℤ) ^ 2 + 2) ((m : ℤ) ^ 2 + 8) ((m : ℤ) ^ 4 + 7 * (m : ℤ) ^ 2 + 8) k ∨
      (y : ℤ) ∣ uSeqRec ((m : ℤ) ^ 2 + 2) ((m : ℤ) ^ 2 + 8) (3 * (m : ℤ) ^ 2 + 8) k := by
    rw [hU₀_eq] at hk
    rcases hV₀_eq with rfl | rfl
    · rw [hdiv_pos, hdiv_neg] at hk; exact hk
    · have h1 : T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (-(m : ℤ)) =
          T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (m : ℤ) := by ring
      have h2 : T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (-(m : ℤ)) =
          T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (m : ℤ) := by ring
      rw [h1, h2, hdiv_pos, hdiv_neg] at hk
      exact hk.symm
  -- Deduce `∃ n, Odd n ∧ y ∣ lucasZ (2 * n)`
  have hlucas_dvd : ∃ n : ℕ, Odd n ∧ (y : ℤ) ∣ lucasZ (2 * n) := by
    rcases hk_m with hpos | hneg
    · by_cases hk0 : k = 0
      · exfalso
        have h3 := (uSeqRec_mod_y_pos (m : ℤ) k).1 hk0
        rw [← hy_z] at h3
        obtain ⟨q1, hq1⟩ := hpos
        obtain ⟨q2, hq2⟩ := h3
        have hy3 : (y : ℤ) ∣ 3 := ⟨q1 - q2, by linear_combination hq1 - hq2⟩
        have := Int.le_of_dvd (by norm_num) hy3
        omega
      · have hcong_L := (uSeqRec_mod_y_pos (m : ℤ) k).2 (by omega)
        rw [← hy_z, hk_even.neg_one_pow, one_mul] at hcong_L
        obtain ⟨q1, hq1⟩ := hpos
        obtain ⟨q2, hq2⟩ := hcong_L
        refine ⟨k - 1, ?_, ⟨q1 - q2, by linear_combination hq1 - hq2⟩⟩
        obtain ⟨r, hr⟩ := hk_even
        exact ⟨r - 1, by omega⟩
    · have hcong_L := uSeqRec_mod_y_neg (m : ℤ) k
      rw [← hy_z, hk_even.neg_one_pow, one_mul] at hcong_L
      obtain ⟨q1, hq1⟩ := hneg
      obtain ⟨q2, hq2⟩ := hcong_L
      refine ⟨k + 1, ?_, ⟨q1 - q2, by linear_combination hq1 - hq2⟩⟩
      obtain ⟨r, hr⟩ := hk_even
      exact ⟨r, by omega⟩
  obtain ⟨n, hn_odd, hn_dvd⟩ := hlucas_dvd
  rw [lucasZ_two_mul_odd hn_odd] at hn_dvd
  -- `y / 2 = (m^2 + 5) / 2 ≡ 7 (mod 8)` divides `lucasZ n ^ 2 + 2`
  set y0 : ℕ := y / 2
  have hy_eq_2y0 : y = 2 * y0 := by
    obtain ⟨j, hj⟩ := hodd
    have : 2 ∣ y := ⟨2 * j ^ 2 + 2 * j + 3, by dsimp [y]; rw [hj]; ring⟩
    exact (Nat.mul_div_cancel' this).symm
  have hy0_mod8 : y0 % 8 = 7 := by
    have hm16 : m ^ 2 % 16 = 9 := by
      have hm_mod : m % 8 = 3 ∨ m % 8 = 5 := hm8
      rcases hm_mod with h3 | h5
      · set q := m / 8
        have hq : m = 8 * q + 3 := by omega
        have hsq : m ^ 2 = 16 * (4 * q ^ 2 + 3 * q) + 9 := by rw [hq]; ring
        omega
      · set q := m / 8
        have hq : m = 8 * q + 5 := by omega
        have hsq : m ^ 2 = 16 * (4 * q ^ 2 + 5 * q + 1) + 9 := by rw [hq]; ring
        omega
    have hy16 : y % 16 = 14 := by dsimp [y]; omega
    omega
  obtain ⟨p, hp, hp8, hp_dvd_y0⟩ := exists_prime_mod8_57_dvd (Or.inr hy0_mod8)
  have hp_dvd_y : (p : ℤ) ∣ (y : ℤ) := by
    have : p ∣ y := dvd_trans hp_dvd_y0 ⟨2, by rw [hy_eq_2y0, Nat.mul_comm]⟩
    exact_mod_cast this
  exact not_prime_mod8_57_dvd_sq_add_two hp hp8 (lucasZ n) (dvd_trans hp_dvd_y hn_dvd)

/-- **Moonshot 1 (Complete Closure of `y = m^2 + 5`)**:
    For EVERY odd `m ≥ 7` and EVERY `t ≥ 2`,
    `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_complete {x m t : ℕ} (hm : 7 ≤ m) (hodd : Odd m) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  have hmod : m % 8 = 1 ∨ m % 8 = 3 ∨ m % 8 = 5 ∨ m % 8 = 7 := by
    obtain ⟨j, rfl⟩ := hodd; omega
  rcases hmod with h1 | h3 | h5 | h7
  · exact h2_m2_add_five_mod8_17_impossible hm (Or.inl h1) ht hsol
  · exact h2_m2_add_five_mod8_35_impossible hm (Or.inl h3) ht hsol
  · exact h2_m2_add_five_mod8_35_impossible hm (Or.inr h5) ht hsol
  · exact h2_m2_add_five_mod8_17_impossible hm (Or.inr h7) ht hsol

#print axioms lucasZ_two_mul_odd
#print axioms h2_m2_add_five_mod8_17_impossible
#print axioms h2_m2_add_five_mod8_35_impossible
#print axioms h2_m2_add_five_complete

end GoormaghtighH2M2AddFiveComplete
