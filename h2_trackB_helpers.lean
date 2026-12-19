import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Push
import Mathlib.Tactic.Zify
import Mathlib.Tactic.LinearCombination
import quad_ideal_bridge
import hensel_split
import h2_free_kills
import h2_trackB_engine
import h2_trackB_ruleB

/-!
# Goormaghtigh H2 — Track B Glue Helpers (`2 ≤ y ≤ 60`)

Zero `sorry`, zero `nlinarith`, standard axioms only. Provides:
  1. `h2_bad_prime_dvd_succ`: kills `y ≡ 2 (mod 3)` when a prime `p ≡ 2 (mod 3)` divides `y + 1`.
  2. `h2_bezout_kill_core`: kills any split whenever `Nat.gcd (8 * t) d ∣ 4 * t`.
  3. `h2_gcd_nonprincipal_kill_core`: kills strict-divisor `g = Nat.gcd (8 * t) d` via `nonprincipal_of_cert`.
  4. `h2_ruleB_gcd_kill_pos` / `neg` and `h2_ruleB_pronic_kill_pos` / `neg`.
  5. `h2_split_two_primes` and `h2_split_three_primes`: dispatches prime-power signs to aligned or split callbacks. -/

namespace GoormaghtighH2Helpers

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB

/-! ## 1. Bad prime `p ≡ 2 (mod 3)` dividing `y + 1` (for `y ≡ 2 (mod
3)`) -/

private theorem succ_dvd_pow_add_one_of_odd {y t : ℕ} (ht : Odd t) : y + 1 ∣ y ^ t + 1 := by
  obtain ⟨k, rfl⟩ := ht
  rcases Nat.eq_zero_or_pos y with rfl | hy
  · simp
  induction k with
  | zero => simp
  | succ k ih =>
    have hy1 : 1 ≤ y ^ 2 := Nat.one_le_pow 2 y hy
    have h2 : y + 1 ∣ y ^ 2 - 1 := by
      refine ⟨y - 1, ?_⟩
      zify [hy, hy1]; ring
    have hadd : y ^ (2 * (k + 1) + 1) + 1 + (y ^ 2 - 1) = y ^ 2 * (y ^ (2 * k + 1) + 1) := by
      zify [hy1]
      have : (y : ℤ) ^ (2 * (k + 1) + 1) = (y : ℤ) ^ 2 * (y : ℤ) ^ (2 * k + 1) := by
        rw [← pow_add]; congr 1; omega
      linear_combination this
    exact (Nat.dvd_add_left h2).mp (hadd ▸ dvd_mul_of_dvd_right ih (y ^ 2))

/-- Kills any H2 base `y ≡ 2 (mod 3)` when a prime `p ≡ 2 (mod 3)`
divides `y + 1` (e.g. `14, 44, 50`). -/
theorem h2_bad_prime_dvd_succ {x y t p : ℕ} (hy : 2 ≤ y) (hy2 : y % 3 = 2)
    (hp : Nat.Prime p) (hp2 : p % 3 = 2) (hpdvd : p ∣ y + 1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have hodd_t := h2_odd_t_of_mod_three_eq_two hy hy2 hsol
  have hfac : y + 1 ∣ y ^ t + 1 := succ_dvd_pow_add_one_of_odd hodd_t
  rw [repunit_even_factor hy t] at hsol
  have hp_dvd_x : p ∣ x ^ 2 + x + 1 :=
    dvd_trans hpdvd (dvd_trans hfac ⟨repunit y t, hsol⟩)
  exact not_prime_mod_three_eq_two_dvd_quad hp hp2 hp_dvd_x

/-! ## 2. Modular `powElt` for fast pronic residue verification -/

def powEltMod (r s m : ℤ) (α : QuadElt) : ℕ → QuadElt
  | 0 => ⟨1 % m, 0⟩
  | n + 1 =>
    let p := powEltMod r s m α n
    let q := QuadElt.mul r s p α
    ⟨q.x % m, q.y % m⟩

theorem powEltMod_congr (r s m : ℤ) (α : QuadElt) :
    ∀ n : ℕ, m ∣ (powElt r s α n).x - (powEltMod r s m α n).x ∧
              m ∣ (powElt r s α n).y - (powEltMod r s m α n).y
  | 0 => by
    simp only [powElt, powEltMod, sub_self, dvd_zero, and_true]
    exact ⟨1 / m, by linarith [Int.mul_ediv_add_emod 1 m]⟩
  | n + 1 => by
    obtain ⟨hx, hy⟩ := powEltMod_congr r s m α n
    obtain ⟨a, ha⟩ := hx
    obtain ⟨b, hb⟩ := hy
    set p := powElt r s α n
    set pm := powEltMod r s m α n
    set q := QuadElt.mul r s pm α
    have hqx : m ∣ (QuadElt.mul r s p α).x - q.x := by
       refine ⟨a * α.x - s * b * α.y, ?_⟩
       dsimp only [q, QuadElt.mul]; linear_combination α.x * ha - s * α.y * hb
    have hqy : m ∣ (QuadElt.mul r s p α).y - q.y := by
       refine ⟨a * α.y + b * α.x + r * b * α.y, ?_⟩
       dsimp only [q, QuadElt.mul]; linear_combination α.y * ha + α.x * hb + r * α.y * hb
    have hmx : m ∣ q.x - q.x % m := ⟨q.x / m, by linarith [Int.mul_ediv_add_emod q.x m]⟩
    have hmy : m ∣ q.y - q.y % m := ⟨q.y / m, by linarith [Int.mul_ediv_add_emod q.y m]⟩
    exact ⟨by simpa [powElt, powEltMod] using dvd_add hqx hmx,
            by simpa [powElt, powEltMod] using dvd_add hqy hmy⟩

/-- Fast decidable check for `hres` in `h2_pronic_y_ne_pm_one`: only
reduces mod `p^2`. -/
def pronicResCheck (r s p2 rad : ℕ) (Ψ Φ : QuadElt) : Bool :=
  (List.range rad).all fun j =>
    if j == 0 then true
    else
       let yv := (QuadElt.mul r s Ψ (powEltMod r s p2 Φ j)).y % (p2 : ℤ)
       (yv != 1) && (yv != ((p2 : ℤ) - 1))

theorem pronicResCheck_sound {r s : ℤ} {p rad : ℕ} (hp3 : 3 ≤ p)
    {Ψ Φ : QuadElt} (hchk : pronicResCheck r.toNat s.toNat (p ^ 2) rad Ψ Φ = true)
    (hr0 : 0 ≤ r) (hs0 : 0 ≤ s) :
    ∀ j : ℕ, 1 ≤ j → j < rad →
       ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y - 1) ∧
       ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1) := by
  intro j hj1 hjlt
  have hmem : j ∈ List.range rad := List.mem_range.mpr hjlt
  have hall := (List.all_eq_true.mp hchk) j hmem
  have hne0 : (j == 0) = false := by simp; omega
  rw [hne0] at hall; simp only [Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true, bne_iff_ne] at hall
  have hr_eq : (r.toNat : ℤ) = r := Int.toNat_of_nonneg hr0
  have hs_eq : (s.toNat : ℤ) = s := Int.toNat_of_nonneg hs0
  have hp2_pos : (0 : ℤ) < (p : ℤ) ^ 2 := by positivity
  rw [hr_eq, hs_eq] at hall
  obtain ⟨hx, hy⟩ := powEltMod_congr r s ((p : ℤ) ^ 2) Φ j
  obtain ⟨a, ha⟩ := hx; obtain ⟨b, hb⟩ := hy
  have hdiff : (p : ℤ) ^ 2 ∣
       (QuadElt.mul r s Ψ (powElt r s Φ j)).y - (QuadElt.mul r s Ψ (powEltMod r s ((p : ℤ) ^ 2) Φ j)).y := by
    refine ⟨Ψ.x * b + Ψ.y * a + r * Ψ.y * b, ?_⟩
    dsimp [QuadElt.mul]; linear_combination Ψ.x * hb + Ψ.y * ha + r * Ψ.y * hb
  set ym := (QuadElt.mul r s Ψ (powEltMod r s ((p : ℤ) ^ 2) Φ j)).y
  have hmod1 : (1 : ℤ) % (p : ℤ) ^ 2 = 1 := Int.emod_eq_of_lt (by omega) (by
    have hpZ : (3 : ℤ) ≤ p := by exact_mod_cast hp3
    have := mul_le_mul hpZ hpZ (by omega) (by omega)
    linarith [show (p : ℤ) ^ 2 = (p : ℤ) * (p : ℤ) by ring])
  have hmodm1 : (-1 : ℤ) % (p : ℤ) ^ 2 = (p : ℤ) ^ 2 - 1 := by
    have : (-1 : ℤ) = (-1) * (p : ℤ) ^ 2 + ((p : ℤ) ^ 2 - 1) := by ring
    rw [this, Int.mul_add_emod_self_right]
    exact Int.emod_eq_of_lt (by
       have hpZ : (3 : ℤ) ≤ p := by exact_mod_cast hp3
       have := mul_le_mul hpZ hpZ (by omega) (by omega)
       linarith [show (p : ℤ) ^ 2 = (p : ℤ) * (p : ℤ) by ring]) (by omega)
  constructor
  · intro hd1
    have h1 : (p : ℤ) ^ 2 ∣ ym - 1 := by
       have := dvd_sub hd1 hdiff
       simpa [sub_sub_sub_cancel_left] using this
    have heq : ym % (p : ℤ) ^ 2 = 1 := by
       have h0 := Int.emod_eq_zero_of_dvd h1
       have : ym % (p : ℤ) ^ 2 = 1 % (p : ℤ) ^ 2 := Int.emod_eq_emod_iff_emod_sub_eq_zero.mpr h0
       rwa [hmod1] at this
    exact hall.1 (by exact_mod_cast heq)
  · intro hdm1
    have h1 : (p : ℤ) ^ 2 ∣ ym - (-1) := by
       have := dvd_sub hdm1 hdiff
       have hrew : (QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1
           - ((QuadElt.mul r s Ψ (powElt r s Φ j)).y - ym) = ym - (-1) := by ring
       rwa [hrew] at this
    have heq : ym % (p : ℤ) ^ 2 = (p : ℤ) ^ 2 - 1 := by
       have h0 := Int.emod_eq_zero_of_dvd h1
       have : ym % (p : ℤ) ^ 2 = (-1) % (p : ℤ) ^ 2 := Int.emod_eq_emod_iff_emod_sub_eq_zero.mpr h0
       rwa [hmodm1] at this
    exact hall.2 (by exact_mod_cast heq)

/-! ## 3. Generalized Bézout Kill (`gcd(8t, d) ∣ 4t`) & Strict-Divisor
Non-Principality Kill -/

/-- Kills any split whenever `Nat.gcd (8 * t) d ∣ 4 * t` (covers both
Rule A and Rule B even-ratio `t`). -/
theorem h2_bezout_kill_core {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d)
    (hgcd_dvd : Nat.gcd (8 * t) d ∣ 4 * t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1) = 4 * (y : ℤ) ^ (2 * t))
    {γ ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ)
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hA0 : (A : ℤ) ≠ 0 := by omega
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (8 * t)
  have hCA'_CA : (A : ℤ) ^ (2 * t) ∣ CA' - CA :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t ≤ 8 * t)) hCA'_poly)
       hCA_poly hCA'_congr hCA_congr
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA' γ := (dvd_phi_iff_of_congr hCA'_CA γ).mpr hA_mem
  obtain ⟨η, ρ, hη_norm, hη_A, hρ_norm, hρ_A⟩ :=
    h2_exists_eta_rho_of_split hy he hAB hcopAB hN hR hCA'_poly hCA'_congr hCB_poly hCB_congr hA' hB_mem
  obtain ⟨xb, yb, hxb1, hbez⟩ := exists_nat_bezout (by omega : 0 < 8 * t) (by omega : 0 < d)
    (by omega : 1 ≤ 4 * t) hgcd_dvd
  obtain ⟨C, hC_poly, hC_congr⟩ := hensel_lift hAa (xb * (8 * t))
  have hle_8t : 8 * t ≤ xb * (8 * t) := Nat.le_mul_of_pos_left (8 * t) (by omega)
  have hle_ybd : yb * d ≤ xb * (8 * t) := by omega
  have hC_CA' : (A : ℤ) ^ (8 * t) ∣ C - CA' :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_8t) hC_poly) hCA'_poly hC_congr hCA'_congr
  have hρ_C : (A : ℤ) ^ (8 * t) ∣ phi C ρ := (dvd_phi_iff_of_congr hC_CA' ρ).mpr hρ_A
  have hρx : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C (powElt (rOf y) (sOf y) ρ xb) := by
    have hpoly_x : ((A : ℤ) ^ (8 * t)) ^ xb ∣ polyA y C := by rw [← pow_mul, mul_comm]; exact hC_poly
    rw [mul_comm xb (8 * t), pow_mul]; exact dvd_phi_pow_of_dvd xb hpoly_x hρ_C
  have hψy : (A : ℤ) ^ (yb * d)
       ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb) := by
    cases yb with
    | zero => rw [Nat.zero_mul, pow_zero]; exact one_dvd _
    | succ yb' =>
       have hle_d : d ≤ xb * (8 * t) := by
         have : d ≤ (yb' + 1) * d := Nat.le_mul_of_pos_left d (by omega); omega
       have hC_Cd : (A : ℤ) ^ d ∣ C - Cd :=
         hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_d) hC_poly) hCd_poly hC_congr hCd_congr
       have hψ0_C : (A : ℤ) ^ d ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ψ0) := by
         rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]
         exact (dvd_phi_iff_of_congr hC_Cd ψ0).mpr hψ0_mem
       have hpoly_y : ((A : ℤ) ^ d) ^ (yb' + 1) ∣ polyA y (conjRoot y C) := by
         rw [polyA_conjRoot, ← pow_mul, mul_comm]
         exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly
       rw [mul_comm (yb' + 1) d, pow_mul]; exact dvd_phi_pow_of_dvd (yb' + 1) hpoly_y hψ0_C
  set W := QuadElt.mul (rOf y) (sOf y)
    (powElt (rOf y) (sOf y) ρ xb) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb)
  have hW_pos : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C W := dvd_phi_mul_left hC_poly hρx _
  have hW_pos_yb : (A : ℤ) ^ (yb * d) ∣ phi C W := dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hW_pos
  have hW_neg_yb : (A : ℤ) ^ (yb * d) ∣ phi (conjRoot y C) W :=
    dvd_phi_mul_right (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly) _ hψy
  obtain ⟨ξ, hξ⟩ := dvd_of_phi_both hW_pos_yb hW_neg_yb (isCoprime_pow_polyDerivA hAa hC_congr (yb * d))
  have hξ_norm : QuadElt.norm (rOf y) (sOf y) ξ = (A : ℤ) ^ (4 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hξ
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, norm_powElt, QuadElt.norm_conj,
         hρ_norm, hψ0_norm, QuadElt.norm_smul] at h1
    have hp : ((A : ℤ) ^ (8 * t)) ^ xb * ((A : ℤ) ^ d) ^ yb
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by
       rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; linear_combination hbez
    have h2 : ((A : ℤ) ^ (yb * d)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ξ
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by linear_combination -h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hξ_A : (A : ℤ) ^ (4 * t) ∣ phi C ξ := by
    have hexp : (A : ℤ) ^ (xb * (8 * t)) = (A : ℤ) ^ (yb * d) * (A : ℤ) ^ (4 * t) := by
       rw [← pow_add, hbez]
    rw [hξ, hexp] at hW_pos
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) hW_pos
  have hη_C : (A : ℤ) ^ (4 * t) ∣ phi C η :=
    (dvd_phi_iff_of_congr (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ 8 * t)) hC_CA') η).mpr hη_A
  set Z := QuadElt.mul (rOf y) (sOf y) η (QuadElt.conj (rOf y) ξ)
  have hpoly4t : (A : ℤ) ^ (4 * t) ∣ polyA y C :=
    dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ xb * (8 * t))) hC_poly
  have hZ_pos : (A : ℤ) ^ (4 * t) ∣ phi C Z := dvd_phi_mul_left hpoly4t hη_C _
  have hZ_neg : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) Z := by
    have hξbar : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ξ) := by
       rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]; exact hξ_A
    exact dvd_phi_mul_right (by rwa [polyA_conjRoot]) η hξbar
  obtain ⟨ζ, hζ⟩ := dvd_of_phi_both hZ_pos hZ_neg (isCoprime_pow_polyDerivA hAa hC_congr (4 * t))
  have hζ_norm : QuadElt.norm (rOf y) (sOf y) ζ = (y : ℤ) - 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hζ
    dsimp only [Z] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj, hξ_norm, QuadElt.norm_smul] at h1
    have h2 : ((A : ℤ) ^ (4 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ζ
         = ((A : ℤ) ^ (4 * t)) ^ 2 * ((y : ℤ) - 1) := by linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  exact h2_no_elem_norm_sub_one hy ht hsol hζ_norm

/-- Universal 2-basis-vector Gauss-reduction non-principality proof for `modIdeal`. -/
theorem nonprincipal_modIdeal_of_reduced {a KN JN : ℕ} (ha : 3 ≤ a)
    (hKN : 0 < KN) (hJN1 : 1 < JN)
    (hJNlt : 4 * (JN : ℤ) < ((a : ℤ) - 1) * (3 * a + 1))
    {CK CJ : ℤ} (hCK : (KN : ℤ) ∣ polyA a CK) (hCJ : (JN : ℤ) ∣ polyA a CJ)
    {μ τ2 : QuadElt}
    (hμ_norm : QuadElt.norm (rOf a) (sOf a) μ = (KN : ℤ) * (JN : ℤ))
    (hμ_mem : (JN : ℤ) ∣ phi CJ μ)
    (hτ2_eq : QuadElt.mul (rOf a) (sOf a) μ ⟨-CK, 1⟩ = QuadElt.smul (KN : ℤ) τ2)
    (hτ2_mem : (JN : ℤ) ∣ phi CJ τ2) :
    ¬ (modIdeal a KN hKN CK hCK).IsPrincipal := by
  refine nonprincipal_of_cert ha
    (modIdeal a KN hKN CK hCK) (modIdeal a JN (by omega) CJ hCJ)
    μ ⟨(KN : ℤ), 0⟩ ?_ ?_ ?_ hJN1 hJNlt
  · intro h0
    have hx := congrArg QuadElt.x h0
    dsimp only at hx
    omega
  · dsimp only [modIdeal]
    rw [hμ_norm]
    dsimp [QuadElt.norm]
    ring
  · intro α hα
    dsimp only [modIdeal] at hα ⊢
    obtain ⟨k, hk⟩ := hα
    refine ⟨QuadElt.add (QuadElt.smul k μ) (QuadElt.smul α.y τ2), ?_, ?_⟩
    · have hlin : phi CJ (QuadElt.add (QuadElt.smul k μ) (QuadElt.smul α.y τ2))
          = k * phi CJ μ + α.y * phi CJ τ2 := by
        dsimp [phi, QuadElt.add, QuadElt.smul]; ring
      rw [hlin]
      exact dvd_add (dvd_mul_of_dvd_right hμ_mem k) (dvd_mul_of_dvd_right hτ2_mem α.y)
    · have hτx := congrArg QuadElt.x hτ2_eq
      have hτy := congrArg QuadElt.y hτ2_eq
      dsimp [QuadElt.mul, QuadElt.smul] at hτx hτy
      dsimp [phi] at hk
      apply QuadElt.ext
      · dsimp [QuadElt.mul, QuadElt.add, QuadElt.smul]
        linear_combination μ.x * hk + α.y * hτx
      · dsimp [QuadElt.mul, QuadElt.add, QuadElt.smul]
        linear_combination μ.y * hk + α.y * hτy

/-- Kills a strict divisor `g = Nat.gcd (8 * t) d` using a Gauss
non-principality proof for `A^g`. -/
theorem h2_gcd_nonprincipal_kill_core {y t A B d g : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d)
    (hg : Nat.gcd (8 * t) d = g)
    {γ ψ0 : QuadElt} {CA CB Cd Cg : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ)
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0)
    (hCg_poly : (A : ℤ) ^ g ∣ polyA y Cg) (hCg_congr : (A : ℤ) ∣ Cg - root0 y)
    (hnp : ¬ (modIdeal y (A ^ g) (pow_pos (by omega : 0 < A) g) Cg (by exact_mod_cast hCg_poly)).IsPrincipal) : False := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hA0 : (A : ℤ) ≠ 0 := by omega
  have hg_pos : 1 ≤ g := by rw [← hg]; exact Nat.gcd_pos_of_pos_right _ (by omega)
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (8 * t)
  have hCA'_CA : (A : ℤ) ^ (2 * t) ∣ CA' - CA :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t ≤ 8 * t)) hCA'_poly)
       hCA_poly hCA'_congr hCA_congr
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA' γ := (dvd_phi_iff_of_congr hCA'_CA γ).mpr hA_mem
  obtain ⟨_, ρ, _, _, hρ_norm, hρ_A⟩ :=
    h2_exists_eta_rho_of_split hy he hAB hcopAB hN hR hCA'_poly hCA'_congr hCB_poly hCB_congr hA' hB_mem
  obtain ⟨xb, yb, hxb1, hbez⟩ := exists_nat_bezout (by omega : 0 < 8 * t) (by omega : 0 < d)
    hg_pos (hg ▸ dvd_refl g)
  obtain ⟨C, hC_poly, hC_congr⟩ := hensel_lift hAa (xb * (8 * t))
  have hle_8t : 8 * t ≤ xb * (8 * t) := Nat.le_mul_of_pos_left (8 * t) (by omega)
  have hle_ybd : yb * d ≤ xb * (8 * t) := by omega
  have hC_CA' : (A : ℤ) ^ (8 * t) ∣ C - CA' :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_8t) hC_poly) hCA'_poly hC_congr hCA'_congr
  have hρ_C : (A : ℤ) ^ (8 * t) ∣ phi C ρ := (dvd_phi_iff_of_congr hC_CA' ρ).mpr hρ_A
  have hρx : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C (powElt (rOf y) (sOf y) ρ xb) := by
    have hpoly_x : ((A : ℤ) ^ (8 * t)) ^ xb ∣ polyA y C := by rw [← pow_mul, mul_comm]; exact hC_poly
    rw [mul_comm xb (8 * t), pow_mul]; exact dvd_phi_pow_of_dvd xb hpoly_x hρ_C
  have hψy : (A : ℤ) ^ (yb * d)
       ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb) := by
    cases yb with
    | zero => rw [Nat.zero_mul, pow_zero]; exact one_dvd _
    | succ yb' =>
       have hle_d : d ≤ xb * (8 * t) := by
         have : d ≤ (yb' + 1) * d := Nat.le_mul_of_pos_left d (by omega); omega
       have hC_Cd : (A : ℤ) ^ d ∣ C - Cd :=
         hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_d) hC_poly) hCd_poly hC_congr hCd_congr
       have hψ0_C : (A : ℤ) ^ d ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ψ0) := by
         rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]
         exact (dvd_phi_iff_of_congr hC_Cd ψ0).mpr hψ0_mem
       have hpoly_y : ((A : ℤ) ^ d) ^ (yb' + 1) ∣ polyA y (conjRoot y C) := by
         rw [polyA_conjRoot, ← pow_mul, mul_comm]
         exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly
       rw [mul_comm (yb' + 1) d, pow_mul]; exact dvd_phi_pow_of_dvd (yb' + 1) hpoly_y hψ0_C
  set W := QuadElt.mul (rOf y) (sOf y)
    (powElt (rOf y) (sOf y) ρ xb) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb)
  have hW_pos : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C W := dvd_phi_mul_left hC_poly hρx _
  have hW_pos_yb : (A : ℤ) ^ (yb * d) ∣ phi C W := dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hW_pos
  have hW_neg_yb : (A : ℤ) ^ (yb * d) ∣ phi (conjRoot y C) W :=
    dvd_phi_mul_right (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly) _ hψy
  obtain ⟨ξ, hξ⟩ := dvd_of_phi_both hW_pos_yb hW_neg_yb (isCoprime_pow_polyDerivA hAa hC_congr (yb * d))
  have hξ_norm : QuadElt.norm (rOf y) (sOf y) ξ = (A : ℤ) ^ g := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hξ
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, norm_powElt, QuadElt.norm_conj,
         hρ_norm, hψ0_norm, QuadElt.norm_smul] at h1
    have hp : ((A : ℤ) ^ (8 * t)) ^ xb * ((A : ℤ) ^ d) ^ yb
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ g := by
       rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; linear_combination hbez
    have h2 : ((A : ℤ) ^ (yb * d)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ξ
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ g := by linear_combination -h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hξ_C : (A : ℤ) ^ g ∣ phi C ξ := by
    have hexp : (A : ℤ) ^ (xb * (8 * t)) = (A : ℤ) ^ (yb * d) * (A : ℤ) ^ g := by
       rw [← pow_add, hbez]
    rw [hξ, hexp] at hW_pos
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) hW_pos
  have hC_Cg : (A : ℤ) ^ g ∣ C - Cg :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hC_poly) hCg_poly hC_congr hCg_congr
  have hξ_Cg : (A : ℤ) ^ g ∣ phi Cg ξ := (dvd_phi_iff_of_congr hC_Cg ξ).mp hξ_C
  have hcop_Cg : IsCoprime ((A ^ g : ℕ) : ℤ) (polyDerivA y Cg) := by
    push_cast; exact isCoprime_pow_polyDerivA hAa hCg_congr g
  exact hnp (isPrincipal_of_mem_and_norm (pow_pos (by omega : 0 < A) g)
    (by exact_mod_cast hCg_poly) hcop_Cg (by exact_mod_cast hξ_Cg) (by exact_mod_cast hξ_norm))

/-! ## 4. Two-Prime and Three-Prime Split Dispatchers for H2 -/

private theorem crt_combine_two_h2 {y M1 M2 : ℕ} (hM1 : M1 ∣ y) (hM2 : M2 ∣ y)
    (hcop : Nat.Coprime M1 M2) (e : ℕ) (he : 1 ≤ e) {γ : QuadElt} {C1 C2 : ℤ}
    (hC1_poly : (M1 : ℤ) ^ e ∣ polyA y C1) (hC1_congr : (M1 : ℤ) ∣ C1 - root0 y)
    (hC2_poly : (M2 : ℤ) ^ e ∣ polyA y C2) (hC2_congr : (M2 : ℤ) ∣ C2 - root0 y)
    (h1 : (M1 : ℤ) ^ e ∣ phi C1 γ) (h2 : (M2 : ℤ) ^ e ∣ phi C2 γ) :
    ∃ C : ℤ, ((M1 * M2 : ℕ) : ℤ) ^ e ∣ polyA y C ∧ ((M1 * M2 : ℕ) : ℤ) ∣ C - root0 y ∧
       ((M1 * M2 : ℕ) : ℤ) ^ e ∣ phi C γ := by
  have hcop_pow : IsCoprime ((M1 : ℤ) ^ e) ((M2 : ℤ) ^ e) := hcop.isCoprime.pow_left.pow_right
  obtain ⟨C, hpoly_prod, hC1, hC2, _⟩ := crt_lift hcop_pow hC1_poly hC2_poly
    (isCoprime_pow_polyDerivA hM1 hC1_congr e) (isCoprime_pow_polyDerivA hM2 hC2_congr e)
  have hpoly : ((M1 * M2 : ℕ) : ℤ) ^ e ∣ polyA y C := by
    rw [Nat.cast_mul, mul_pow]; exact hpoly_prod
  have hcongr1 : (M1 : ℤ) ∣ C - root0 y := by
    have h1' : (M1 : ℤ) ∣ C - C1 := dvd_trans (dvd_pow_self (M1 : ℤ) (by omega)) hC1
    have hsum := dvd_add h1' hC1_congr
    rwa [show (C - C1) + (C1 - root0 y) = C - root0 y by ring] at hsum
  have hcongr2 : (M2 : ℤ) ∣ C - root0 y := by
    have h2' : (M2 : ℤ) ∣ C - C2 := dvd_trans (dvd_pow_self (M2 : ℤ) (by omega)) hC2
    have hsum := dvd_add h2' hC2_congr
    rwa [show (C - C2) + (C2 - root0 y) = C - root0 y by ring] at hsum
  have hcongr : ((M1 * M2 : ℕ) : ℤ) ∣ C - root0 y := by
    rw [Nat.cast_mul]; exact hcop.isCoprime.mul_dvd hcongr1 hcongr2
  have hphi : ((M1 * M2 : ℕ) : ℤ) ^ e ∣ phi C γ := by
    rw [Nat.cast_mul, mul_pow]
    exact hcop_pow.mul_dvd ((dvd_phi_iff_of_congr hC1 γ).mpr h1) ((dvd_phi_iff_of_congr hC2 γ).mpr h2)
  exact ⟨C, hpoly, hcongr, hphi⟩

theorem h2_split_two_primes {y x t p1 e1 p2 e2 : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hp1 : Nat.Prime p1) (hp2 : Nat.Prime p2) (he1 : 1 ≤ e1) (he2 : 1 ≤ e2)
    (hcop : Nat.Coprime (p1 ^ e1) (p2 ^ e2)) (hy_eq : y = p1 ^ e1 * p2 ^ e2)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1) = 4 * (y : ℤ) ^ (2 * t))
    (hkill_pos : ∀ (CA CB : ℤ),
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hkill_neg : ∀ (CA CB : ℤ),
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False) : False := by
  have h1y : p1 ^ e1 ∣ y := ⟨p2 ^ e2, hy_eq⟩
  have h2y : p2 ^ e2 ∣ y := ⟨p1 ^ e1, by rw [hy_eq, Nat.mul_comm]⟩
  obtain ⟨C1, hC1_poly, hC1_congr⟩ := hensel_lift h1y (2 * t)
  obtain ⟨C2, hC2_poly, hC2_congr⟩ := hensel_lift h2y (2 * t)
  have hs1 := h2_gamma_split_at_prime hp1 he1 h1y hsol
    (by push_cast at hC1_poly; rwa [← pow_mul] at hC1_poly)
    (dvd_trans (by exact_mod_cast dvd_pow_self p1 (by omega)) hC1_congr)
  have hs2 := h2_gamma_split_at_prime hp2 he2 h2y hsol
    (by push_cast at hC2_poly; rwa [← pow_mul] at hC2_poly)
    (dvd_trans (by exact_mod_cast dvd_pow_self p2 (by omega)) hC2_congr)
  have hs1' : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi C1 (gammaElt y x) ∨
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C1) (gammaElt y x) := by
    push_cast; rwa [← pow_mul]
  have hs2' : ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi C2 (gammaElt y x) ∨
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C2) (gammaElt y x) := by
    push_cast; rwa [← pow_mul]
  rcases hs1' with h1p | h1n <;> rcases hs2' with h2p | h2n
  · obtain ⟨C, hCp, hCc, hCphi⟩ := crt_combine_two_h2 h1y h2y hcop (2 * t) (by omega)
       hC1_poly hC1_congr hC2_poly hC2_congr h1p h2p
    rw [← hy_eq] at hCp hCc hCphi
    exact h2_aligned_impossible_core hy ht hsol (norm_gammaElt_h2 hsol) hCp hCc hCphi
  · exact hkill_pos C1 C2 hC1_poly hC1_congr hC2_poly hC2_congr h1p h2n
  · exact hkill_neg C1 C2 hC1_poly hC1_congr hC2_poly hC2_congr h1n h2p
  · have h1c : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi C1 (QuadElt.conj (rOf y) (gammaElt y x)) := by
       rw [phi_conj]; exact h1n
    have h2c : ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi C2 (QuadElt.conj (rOf y) (gammaElt y x)) := by
       rw [phi_conj]; exact h2n
    obtain ⟨C, hCp, hCc, hCphi⟩ := crt_combine_two_h2 h1y h2y hcop (2 * t) (by omega)
       hC1_poly hC1_congr hC2_poly hC2_congr h1c h2c
    rw [← hy_eq] at hCp hCc hCphi
    have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
         = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
       rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
    exact h2_aligned_impossible_core hy ht hsol hNc hCp hCc hCphi

theorem h2_split_three_primes {y x t p1 e1 p2 e2 p3 e3 : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hp1 : Nat.Prime p1) (hp2 : Nat.Prime p2) (hp3 : Nat.Prime p3)
    (he1 : 1 ≤ e1) (he2 : 1 ≤ e2) (he3 : 1 ≤ e3)
    (hc12 : Nat.Coprime (p1 ^ e1) (p2 ^ e2)) (hc13 : Nat.Coprime (p1 ^ e1) (p3 ^ e3))
    (hc23 : Nat.Coprime (p2 ^ e2) (p3 ^ e3))
    (hy_eq : y = p1 ^ e1 * p2 ^ e2 * p3 ^ e3)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1) = 4 * (y : ℤ) ^ (2 * t))
    (hk1p : ∀ (CA CB : ℤ), ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hk1n : ∀ (CA CB : ℤ), ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False)
    (hk2p : ∀ (CA CB : ℤ), ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p2 ^ e2 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hk2n : ∀ (CA CB : ℤ), ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p2 ^ e2 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False)
    (hk3p : ∀ (CA CB : ℤ), ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p3 ^ e3 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hk3n : ∀ (CA CB : ℤ), ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p3 ^ e3 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False) : False := by
  have h1y : p1 ^ e1 ∣ y := ⟨p2 ^ e2 * p3 ^ e3, by rw [hy_eq]; ring⟩
  have h2y : p2 ^ e2 ∣ y := ⟨p1 ^ e1 * p3 ^ e3, by rw [hy_eq]; ring⟩
  have h3y : p3 ^ e3 ∣ y := ⟨p1 ^ e1 * p2 ^ e2, by rw [hy_eq]; ring⟩
  obtain ⟨C1, hC1p, hC1c⟩ := hensel_lift h1y (2 * t)
  obtain ⟨C2, hC2p, hC2c⟩ := hensel_lift h2y (2 * t)
  obtain ⟨C3, hC3p, hC3c⟩ := hensel_lift h3y (2 * t)
  have hs1 : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi C1 (gammaElt y x) ∨
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C1) (gammaElt y x) := by
    push_cast; rw [← pow_mul]
    exact h2_gamma_split_at_prime hp1 he1 h1y hsol (by push_cast at hC1p; rwa [← pow_mul] at hC1p)
       (dvd_trans (by exact_mod_cast dvd_pow_self p1 (by omega)) hC1c)
  have hs2 : ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi C2 (gammaElt y x) ∨
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C2) (gammaElt y x) := by
    push_cast; rw [← pow_mul]
    exact h2_gamma_split_at_prime hp2 he2 h2y hsol (by push_cast at hC2p; rwa [← pow_mul] at hC2p)
       (dvd_trans (by exact_mod_cast dvd_pow_self p2 (by omega)) hC2c)
  have hs3 : ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi C3 (gammaElt y x) ∨
       ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C3) (gammaElt y x) := by
    push_cast; rw [← pow_mul]
    exact h2_gamma_split_at_prime hp3 he3 h3y hsol (by push_cast at hC3p; rwa [← pow_mul] at hC3p)
       (dvd_trans (by exact_mod_cast dvd_pow_self p3 (by omega)) hC3c)
  rcases hs1 with h1p | h1n <;> rcases hs2 with h2p | h2n <;> rcases hs3 with h3p | h3n
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c h1p h2p
    obtain ⟨C, hCp, hCc, hCm⟩ := crt_combine_two_h2 ⟨p3 ^ e3, hy_eq⟩ h3y (hc13.mul_left hc23)
       (2 * t) (by omega) h12p h12c hC3p hC3c h12m h3p
    rw [← hy_eq] at hCp hCc hCm
    exact h2_aligned_impossible_core hy ht hsol (norm_gammaElt_h2 hsol) hCp hCc hCm
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c h1p h2p
    exact hk3n C3 C12 hC3p hC3c h12p h12c h3n h12m
  · obtain ⟨C13, h13p, h13c, h13m⟩ := crt_combine_two_h2 h1y h3y hc13 (2 * t) (by omega)
       hC1p hC1c hC3p hC3c h1p h3p
    exact hk2n C2 C13 hC2p hC2c h13p h13c h2n h13m
  · obtain ⟨C23, h23p, h23c, h23m⟩ := crt_combine_two_h2 h2y h3y hc23 (2 * t) (by omega)
       hC2p hC2c hC3p hC3c (by rw [phi_conj]; exact h2n) (by rw [phi_conj]; exact h3n)
    exact hk1p C1 C23 hC1p hC1c h23p h23c h1p (by rwa [phi_conj] at h23m)
  · obtain ⟨C23, h23p, h23c, h23m⟩ := crt_combine_two_h2 h2y h3y hc23 (2 * t) (by omega)
       hC2p hC2c hC3p hC3c h2p h3p
    exact hk1n C1 C23 hC1p hC1c h23p h23c h1n h23m
  · obtain ⟨C13, h13p, h13c, h13m⟩ := crt_combine_two_h2 h1y h3y hc13 (2 * t) (by omega)
       hC1p hC1c hC3p hC3c (by rw [phi_conj]; exact h1n) (by rw [phi_conj]; exact h3n)
    exact hk2p C2 C13 hC2p hC2c h13p h13c h2p (by rwa [phi_conj] at h13m)
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c (by rw [phi_conj]; exact h1n) (by rw [phi_conj]; exact h2n)
    exact hk3p C3 C12 hC3p hC3c h12p h12c h3p (by rwa [phi_conj] at h12m)
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c (by rw [phi_conj]; exact h1n) (by rw [phi_conj]; exact h2n)
    obtain ⟨C, hCp, hCc, hCm⟩ := crt_combine_two_h2 ⟨p3 ^ e3, hy_eq⟩ h3y (hc13.mul_left hc23)
       (2 * t) (by omega) h12p h12c hC3p hC3c h12m (by rw [phi_conj]; exact h3n)
    rw [← hy_eq] at hCp hCc hCm
    have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
         = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
       rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
    exact h2_aligned_impossible_core hy ht hsol hNc hCp hCc hCm

#print axioms h2_bad_prime_dvd_succ
#print axioms pronicResCheck_sound
#print axioms h2_bezout_kill_core
#print axioms h2_gcd_nonprincipal_kill_core
#print axioms h2_split_two_primes
#print axioms h2_split_three_primes

end GoormaghtighH2Helpers
