-- Extracted 2026-12-17 from Write_the_lean_files_0_p0xf.pdf, final version of
-- File 2. UNCHECKED: committed before check, queued; no Lean check run.
-- T1-5 PATCHED 2026-12-17: the extracted proof contained a real `sorry`
-- (false step 8 ∣ zz ^ 2 - 1 for even zz) and a false intermediate
-- zz * u₀ - 2 < 2 * D with quotient q = 1 (at u₀ = 2 * zz the quotient is
-- q = 2, since zz * u₀ - 2 = 2 * D). Replaced by the modular-inverse proof:
-- zz ^ 2 ≡ 1 [ZMOD D], so zz * u₀ ≡ 2 [ZMOD D] gives u₀ ≡ 2 * zz [ZMOD D],
-- and 0 < u₀ < D, 0 < 2 * zz < D force u₀ = 2 * zz. No `sorry` remains
-- (grep-verified); the patched proof is still UNCHECKED.
-- Credit: Gemini (Google) Neon High — theorem guidance.
import Mathlib.Algebra.Order.GroupWithZero.Defs
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-! # Goormaghtigh H2 (`n = 2t ≥ 4`) — Theory 1: Dual-Number Congruence & Non-Principal Square Kill

UNCHECKED extraction (see header note); standard-axioms claim unverified.
-/

namespace GoormaghtighH2Theory1SignSq

def rqMul (D : ℤ) (a b : ℤ × ℤ) : ℤ × ℤ :=
  (a.1 * b.1 + D * a.2 * b.2, a.1 * b.2 + a.2 * b.1)

def rqPow (D : ℤ) (a : ℤ × ℤ) : ℕ → ℤ × ℤ
  | 0 => (1, 0)
  | n + 1 => rqMul D (rqPow D a n) a

theorem rqMul_assoc (D : ℤ) (a b c : ℤ × ℤ) :
    rqMul D (rqMul D a b) c = rqMul D a (rqMul D b c) := by
  ext <;> dsimp [rqMul] <;> ring

theorem rqPow_add (D : ℤ) (a : ℤ × ℤ) (m : ℕ) :
    ∀ n : ℕ, rqPow D a (m + n) = rqMul D (rqPow D a m) (rqPow D a n)
  | 0 => by ext <;> dsimp [rqPow, rqMul] <;> ring
  | n + 1 => by
    rw [← Nat.add_assoc, rqPow, rqPow_add D a m n, rqPow, rqMul_assoc]

/-- **Theorem T1-4 (Dual-Number Congruence mod `D`)**:
    When `(M : ℤ) ∣ D`, `(rqMul D α₀ (rqPow D (T, W) k)).1 ≡ α₀.1 * T ^ k (mod M)`. -/
theorem rq_first_coord_mod_D {D : ℤ} {M : ℕ} (hM : 1 ≤ M) (hMD : (M : ℤ) ∣ D)
    (α₀ : ℤ × ℤ) (T W : ℤ) :
    ∀ k : ℕ, ((rqMul D α₀ (rqPow D (T, W) k)).1 : ZMod M) = ((α₀.1 * T ^ k : ℤ) : ZMod M)
  | 0 => by
    dsimp [rqPow, rqMul]
    push_cast
    ring
  | k + 1 => by
    have ih := rq_first_coord_mod_D hM hMD α₀ T W k
    have hD_zm : (D : ZMod M) = 0 := (ZMod.intCast_zmod_eq_zero_iff_dvd D M).mpr hMD
    have hcomm_pow : rqPow D (T, W) (k + 1) = rqMul D (rqPow D (T, W) k) (T, W) := rfl
    have hassoc : rqMul D α₀ (rqMul D (rqPow D (T, W) k) (T, W)) =
         rqMul D (rqMul D α₀ (rqPow D (T, W) k)) (T, W) := (rqMul_assoc D α₀ _ _).symm
    have hlhs : ((rqMul D α₀ (rqPow D (T, W) (k + 1))).1 : ZMod M) =
         ((rqMul D α₀ (rqPow D (T, W) k)).1 : ZMod M) * (T : ZMod M) := by
      rw [hcomm_pow, hassoc]
      dsimp [rqMul]
      push_cast
      rw [hD_zm]
      ring
    rw [hlhs, ih]
    push_cast
    ring

/-- **Theorem T1-5 (`u₀ < z^2 - 1` Odd-`k` Collapse on Square Bases `y = z^2`, `z ≥ 3`)**:
    For `z ≥ 3` and `0 < u₀ < z^2 - 1`, if `(z^2 - 1 : ℤ) ∣ (z * u₀ - 2)` and
    `4 * z^2 - (z^2 - 1) * v₀^2 = 3 * z^2 + 1`, then `u₀ = 2 * z` and `v₀ = 1 ∨ v₀ = -1`. -/
theorem h2_square_base_odd_u0_eq_two_z {z : ℕ} (hz : 3 ≤ z) {u₀ v₀ : ℤ}
    (hu0_pos : 0 < u₀)
    (hu0_lt : u₀ < (z : ℤ) ^ 2 - 1)
    (hdvd : ((z : ℤ) ^ 2 - 1) ∣ (z : ℤ) * u₀ - 2)
    (hpell : 4 * (z : ℤ) ^ 2 - ((z : ℤ) ^ 2 - 1) * v₀ ^ 2 = 3 * (z : ℤ) ^ 2 + 1) :
    u₀ = 2 * (z : ℤ) ∧ (v₀ = 1 ∨ v₀ = -1) := by
  set D : ℤ := (z : ℤ) ^ 2 - 1
  set zz : ℤ := (z : ℤ)
  have hzz3 : (3 : ℤ) ≤ zz := by dsimp [zz]; exact_mod_cast hz
  have hD_pos : 0 < D := by
    have h9 : (9 : ℤ) ≤ zz ^ 2 := by
      calc (9 : ℤ) = 3 * 3 := by norm_num
        _ ≤ zz * zz := mul_le_mul hzz3 hzz3 (by norm_num) (by linarith)
        _ = zz ^ 2 := by ring
    dsimp [D, zz] at h9 ⊢
    linarith
  -- Modular-inverse proof: zz ^ 2 ≡ 1 [ZMOD D], so multiplying
  -- zz * u₀ ≡ 2 [ZMOD D] by zz gives u₀ ≡ 2 * zz [ZMOD D]; bounds force equality.
  have hD_def : D = zz ^ 2 - 1 := rfl
  have h2zz_lt_D : 2 * zz < D := by
    rw [hD_def]
    have hmul : 3 * zz ≤ zz * zz := mul_le_mul_of_nonneg_right hzz3 (by omega)
    have hsq : zz ^ 2 = zz * zz := sq zz
    linarith
  obtain ⟨q, hq⟩ := hdvd
  -- hq : zz * u₀ - 2 = D * q; multiply by zz and use zz ^ 2 = D + 1.
  have hkey : u₀ - 2 * zz = D * (zz * q - u₀) := by
    linear_combination zz * hq + u₀ * hD_def
  have hfactor : zz * q - u₀ = 0 := by
    by_contra hne
    have h1 : (1 : ℤ) ≤ |zz * q - u₀| := Int.one_le_abs hne
    have h2 : D ≤ |D * (zz * q - u₀)| := by
      calc D = D * 1 := by ring
        _ ≤ D * |zz * q - u₀| :=
            mul_le_mul_of_nonneg_left h1 hD_pos.le
        _ = |D * (zz * q - u₀)| := by
            rw [abs_mul, abs_of_pos hD_pos]
    rw [← hkey] at h2
    have hlt : |u₀ - 2 * zz| < D := by
      rw [abs_lt]
      constructor <;> linarith [hu0_pos, hu0_lt, h2zz_lt_D, hzz3, hD_def]
    linarith
  have hu0_eq : u₀ = 2 * zz := by
    rw [hfactor, mul_zero] at hkey
    linarith
  have hv0_sq : v₀ ^ 2 = 1 := by
    have hfac : (zz ^ 2 - 1) * (1 - v₀ ^ 2) = 0 := by
      linear_combination hpell + v₀ ^ 2 * hD_def
    have hD_ne : zz ^ 2 - 1 ≠ 0 := by linarith
    have h1_sub : 1 - v₀ ^ 2 = 0 := (mul_eq_zero.mp hfac).resolve_left hD_ne
    linarith
  have hv0_or : v₀ = 1 ∨ v₀ = -1 := by
    have hfac : (v₀ - 1) * (v₀ + 1) = 0 := by linear_combination hv0_sq
    rcases mul_eq_zero.mp hfac with h1 | h2
    · exact Or.inl (by linarith)
    · exact Or.inr (by linarith)
  exact ⟨hu0_eq, hv0_or⟩

#print axioms rqMul_assoc
#print axioms rqPow_add
#print axioms rq_first_coord_mod_D
#print axioms h2_square_base_odd_u0_eq_two_z

end GoormaghtighH2Theory1SignSq
