import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import small_bases_3_4_7
import quad_ideal_bridge
import hensel_split
import qadic_aligned_jay

/-!
# Composite-base certificate helpers for Track B (`a ∈ [6, 39]`)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Exports:
  1. `nonprincipal_modIdeal_of_reduced`: universal 2-basis-vector Gauss-reduction
     non-principality proof for any `modIdeal a KN hKN CK hCK`.
  2. `two_prime_aligned_of_kill` & `three_prime_aligned_of_kill`: CRT + prime-split
     dispatchers turning non-aligned kills into unconditional `False` via `aligned_impossible`.
  3. `two_prime_ruleA_impossible`: one-shot Rule A closer for 2-prime-power bases.
  4. `two_prime_ruleB_prime_impossible` & `two_prime_ruleB_two_primes_impossible`:
     one-shot Rule B closers for odd prime-power or 2-prime-factor orders `t`.
-/

namespace GoormaghtighCompositeHelpers

open GoormaghtighSmallBases
open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighQAdic

/-! ## 1. Universal 2-basis-vector non-principality lemma -/

/-- Universal Gauss-reduction non-principality proof for `modIdeal a KN hKN CK hCK`.
    Only checks the two `ℤ`-basis generators `⟨KN, 0⟩` (via `hμ_mem`) and `⟨-CK, 1⟩`
    (via `hτ2_eq`, `hτ2_mem`) against the reduced primitive ideal `modIdeal a JN _ CJ _`. -/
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

/-! ## 2. CRT helper & 2-prime / 3-prime split dispatchers -/

theorem crt_combine_two {a M D1 D2 : ℕ} (hM : 1 ≤ M)
    (hD1 : D1 ∣ a) (hD2 : D2 ∣ a) (hcop : Nat.Coprime D1 D2)
    {c1 c2 : ℤ}
    (hpoly1 : (D1 : ℤ) ^ M ∣ polyA a c1) (hcongr1 : (D1 : ℤ) ∣ c1 - root0 a)
    (hpoly2 : (D2 : ℤ) ^ M ∣ polyA a c2) (hcongr2 : (D2 : ℤ) ∣ c2 - root0 a) :
    ∃ C : ℤ, ((D1 * D2 : ℕ) : ℤ) ^ M ∣ polyA a C ∧
      ((D1 * D2 : ℕ) : ℤ) ∣ C - root0 a ∧
      (D1 : ℤ) ^ M ∣ C - c1 ∧ (D2 : ℤ) ^ M ∣ C - c2 := by
  have hcopZ : IsCoprime (D1 : ℤ) (D2 : ℤ) := hcop.isCoprime
  have hcopM : IsCoprime ((D1 : ℤ) ^ M) ((D2 : ℤ) ^ M) := hcopZ.pow_left.pow_right
  obtain ⟨C, hC_poly, hC_c1, hC_c2, _⟩ := crt_lift hcopM hpoly1 hpoly2
    (isCoprime_pow_polyDerivA hD1 hcongr1 M)
    (isCoprime_pow_polyDerivA hD2 hcongr2 M)
  refine ⟨C, ?_, ?_, hC_c1, hC_c2⟩
  · push_cast; rw [mul_pow]; exact hC_poly
  · have h1 : (D1 : ℤ) ∣ C - root0 a := by
      have h1' : (D1 : ℤ) ∣ C - c1 :=
        dvd_trans (dvd_pow_self (D1 : ℤ) (by omega)) hC_c1
      simpa only [sub_add_sub_cancel] using dvd_add h1' hcongr1
    have h2 : (D2 : ℤ) ∣ C - root0 a := by
      have h2' : (D2 : ℤ) ∣ C - c2 :=
        dvd_trans (dvd_pow_self (D2 : ℤ) (by omega)) hC_c2
      simpa only [sub_add_sub_cancel] using dvd_add h2' hcongr2
    push_cast
    exact mul_dvd_of_isCoprime hcopZ h1 h2

private theorem dvd_phi_conj_transfer {a M : ℕ} {D C c : ℤ} {α : QuadElt}
    (hC : D ^ M ∣ C - c) (h : D ^ M ∣ phi (conjRoot a c) α) :
    D ^ M ∣ phi (conjRoot a C) α := by
  have hbar : D ^ M ∣ conjRoot a C - conjRoot a c := by
    have heq : conjRoot a C - conjRoot a c = -(C - c) := by dsimp [conjRoot]; ring
    rw [heq]; exact dvd_neg.mpr hC
  exact (dvd_phi_iff_of_congr hbar α).mpr h

/-- Universal 2-prime-power dispatcher (`a = p1^e1 * p2^e2`):
    supplying kills for `(A+, B-)` and `(A-, B+)` closes `a` for all `k ≥ 2`. -/
theorem two_prime_aligned_of_kill {a b k p1 e1 p2 e2 : ℕ}
    (ha : 3 ≤ a) (hk : 2 ≤ k)
    (hp1 : Nat.Prime p1) (he1 : 1 ≤ e1)
    (hp2 : Nat.Prime p2) (he2 : 1 ≤ e2)
    (hcop : Nat.Coprime (p1 ^ e1) (p2 ^ e2))
    (ha_eq : a = p1 ^ e1 * p2 ^ e2)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    (hkill_pos : ∀ CA CB : ℤ,
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CA (gammaElt a b) →
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) (gammaElt a b) →
      False)
    (hkill_neg : ∀ CA CB : ℤ,
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA) (gammaElt a b) →
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CB (gammaElt a b) →
      False) :
    False := by
  set A := p1 ^ e1
  set B := p2 ^ e2
  set M := 2 * k + 1
  have hAa : A ∣ a := ⟨B, ha_eq⟩
  have hBa : B ∣ a := ⟨A, by rw [ha_eq, Nat.mul_comm]⟩
  obtain ⟨cA, hcA_poly, hcA_congr⟩ := hensel_lift hAa M
  obtain ⟨cB, hcB_poly, hcB_congr⟩ := hensel_lift hBa M
  have hA_cast : (A : ℤ) ^ M = (p1 : ℤ) ^ (e1 * M) := by
    dsimp only [A]; push_cast; rw [← pow_mul]
  have hB_cast : (B : ℤ) ^ M = (p2 : ℤ) ^ (e2 * M) := by
    dsimp only [B]; push_cast; rw [← pow_mul]
  have hAsplit : (A : ℤ) ^ M ∣ phi cA (gammaElt a b) ∨
      (A : ℤ) ^ M ∣ phi (conjRoot a cA) (gammaElt a b) := by
    rw [hA_cast]
    exact gamma_split_at_prime hp1 he1 hAa hsol
      (by rwa [← hA_cast])
      (dvd_trans (by exact_mod_cast dvd_pow_self p1 (by omega)) hcA_congr)
  have hBsplit : (B : ℤ) ^ M ∣ phi cB (gammaElt a b) ∨
      (B : ℤ) ^ M ∣ phi (conjRoot a cB) (gammaElt a b) := by
    rw [hB_cast]
    exact gamma_split_at_prime hp2 he2 hBa hsol
      (by rwa [← hB_cast])
      (dvd_trans (by exact_mod_cast dvd_pow_self p2 (by omega)) hcB_congr)
  obtain ⟨C, hC_poly', hC_congr', hC_cA, hC_cB⟩ :=
    crt_combine_two (by omega) hAa hBa hcop hcA_poly hcA_congr hcB_poly hcB_congr
  have hC_poly : (a : ℤ) ^ M ∣ polyA a C := by nth_rewrite 1 [ha_eq]; exact hC_poly'
  have hC_congr : (a : ℤ) ∣ C - root0 a := by nth_rewrite 1 [ha_eq]; exact hC_congr'
  have hcopM : IsCoprime ((A : ℤ) ^ M) ((B : ℤ) ^ M) := hcop.isCoprime.pow_left.pow_right
  have haM : (a : ℤ) ^ M = (A : ℤ) ^ M * (B : ℤ) ^ M := by
    rw [ha_eq]; push_cast; rw [mul_pow]
  rcases hAsplit with hAp | hAn
  · rcases hBsplit with hBp | hBn
    · have h1 : (A : ℤ) ^ M ∣ phi C (gammaElt a b) := (dvd_phi_iff_of_congr hC_cA _).mpr hAp
      have h2 : (B : ℤ) ^ M ∣ phi C (gammaElt a b) := (dvd_phi_iff_of_congr hC_cB _).mpr hBp
      have ha_phi : (a : ℤ) ^ M ∣ phi C (gammaElt a b) := by
        rw [haM]; exact mul_dvd_of_isCoprime hcopM h1 h2
      obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_pos ha hsol hC_poly hC_congr ha_phi
      exact aligned_impossible ha hk ⟨ζ, hζN, Or.inl hζeq⟩
    · exact hkill_pos cA cB hcA_poly hcA_congr hcB_poly hcB_congr hAp hBn
  · rcases hBsplit with hBp | hBn
    · exact hkill_neg cA cB hcA_poly hcA_congr hcB_poly hcB_congr hAn hBp
    · have h1 := dvd_phi_conj_transfer hC_cA hAn
      have h2 := dvd_phi_conj_transfer hC_cB hBn
      have ha_phi : (a : ℤ) ^ M ∣ phi (conjRoot a C) (gammaElt a b) := by
        rw [haM]; exact mul_dvd_of_isCoprime hcopM h1 h2
      obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_neg ha hsol hC_poly hC_congr ha_phi
      exact aligned_impossible ha hk ⟨ζ, hζN, Or.inr hζeq⟩

/-- Universal 3-prime-power dispatcher (`a = p1^e1 * p2^e2 * p3^e3`, used for `a = 30`):
    kills the 3 singleton-vs-pair non-aligned splits (both orientations each). -/
theorem three_prime_aligned_of_kill {a b k p1 e1 p2 e2 p3 e3 : ℕ}
    (ha : 3 ≤ a) (hk : 2 ≤ k)
    (hp1 : Nat.Prime p1) (he1 : 1 ≤ e1)
    (hp2 : Nat.Prime p2) (he2 : 1 ≤ e2)
    (hp3 : Nat.Prime p3) (he3 : 1 ≤ e3)
    (hcop12 : Nat.Coprime (p1 ^ e1) (p2 ^ e2))
    (hcop13 : Nat.Coprime (p1 ^ e1) (p3 ^ e3))
    (hcop23 : Nat.Coprime (p2 ^ e2) (p3 ^ e3))
    (ha_eq : a = p1 ^ e1 * p2 ^ e2 * p3 ^ e3)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    (hkill1_pos : ∀ CA CB : ℤ,
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CA (gammaElt a b) →
      ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) (gammaElt a b) →
      False)
    (hkill1_neg : ∀ CA CB : ℤ,
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA) (gammaElt a b) →
      ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CB (gammaElt a b) →
      False)
    (hkill2_pos : ∀ CA CB : ℤ,
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p2 ^ e2 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CA (gammaElt a b) →
      ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) (gammaElt a b) →
      False)
    (hkill2_neg : ∀ CA CB : ℤ,
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p2 ^ e2 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA) (gammaElt a b) →
      ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CB (gammaElt a b) →
      False)
    (hkill3_pos : ∀ CA CB : ℤ,
      ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p3 ^ e3 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CA (gammaElt a b) →
      ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) (gammaElt a b) →
      False)
    (hkill3_neg : ∀ CA CB : ℤ,
      ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CA →
      ((p3 ^ e3 : ℕ) : ℤ) ∣ CA - root0 a →
      ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ polyA a CB →
      ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 a →
      ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA) (gammaElt a b) →
      ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * k + 1) ∣ phi CB (gammaElt a b) →
      False) :
    False := by
  set A1 := p1 ^ e1
  set A2 := p2 ^ e2
  set A3 := p3 ^ e3
  set M := 2 * k + 1
  have h1a : A1 ∣ a := ⟨A2 * A3, by rw [ha_eq]; ring⟩
  have h2a : A2 ∣ a := ⟨A1 * A3, by rw [ha_eq]; ring⟩
  have h3a : A3 ∣ a := ⟨A1 * A2, by rw [ha_eq]; ring⟩
  obtain ⟨c1, hc1_poly, hc1_congr⟩ := hensel_lift h1a M
  obtain ⟨c2, hc2_poly, hc2_congr⟩ := hensel_lift h2a M
  obtain ⟨c3, hc3_poly, hc3_congr⟩ := hensel_lift h3a M
  have h1_cast : (A1 : ℤ) ^ M = (p1 : ℤ) ^ (e1 * M) := by dsimp only [A1]; push_cast; rw [← pow_mul]
  have h2_cast : (A2 : ℤ) ^ M = (p2 : ℤ) ^ (e2 * M) := by dsimp only [A2]; push_cast; rw [← pow_mul]
  have h3_cast : (A3 : ℤ) ^ M = (p3 : ℤ) ^ (e3 * M) := by dsimp only [A3]; push_cast; rw [← pow_mul]
  have h1s : (A1 : ℤ) ^ M ∣ phi c1 (gammaElt a b) ∨
      (A1 : ℤ) ^ M ∣ phi (conjRoot a c1) (gammaElt a b) := by
    rw [h1_cast]
    exact gamma_split_at_prime hp1 he1 h1a hsol (by rwa [← h1_cast])
      (dvd_trans (by exact_mod_cast dvd_pow_self p1 (by omega)) hc1_congr)
  have h2s : (A2 : ℤ) ^ M ∣ phi c2 (gammaElt a b) ∨
      (A2 : ℤ) ^ M ∣ phi (conjRoot a c2) (gammaElt a b) := by
    rw [h2_cast]
    exact gamma_split_at_prime hp2 he2 h2a hsol (by rwa [← h2_cast])
      (dvd_trans (by exact_mod_cast dvd_pow_self p2 (by omega)) hc2_congr)
  have h3s : (A3 : ℤ) ^ M ∣ phi c3 (gammaElt a b) ∨
      (A3 : ℤ) ^ M ∣ phi (conjRoot a c3) (gammaElt a b) := by
    rw [h3_cast]
    exact gamma_split_at_prime hp3 he3 h3a hsol (by rwa [← h3_cast])
      (dvd_trans (by exact_mod_cast dvd_pow_self p3 (by omega)) hc3_congr)
  -- Pairwise CRT lifts for the three singleton-vs-pair splits and total lift.
  obtain ⟨C23, h23_poly, h23_congr, h23_2, h23_3⟩ :=
    crt_combine_two (by omega) h2a h3a hcop23 hc2_poly hc2_congr hc3_poly hc3_congr
  obtain ⟨C13, h13_poly, h13_congr, h13_1, h13_3⟩ :=
    crt_combine_two (by omega) h1a h3a hcop13 hc1_poly hc1_congr hc3_poly hc3_congr
  obtain ⟨C12, h12_poly, h12_congr, h12_1, h12_2⟩ :=
    crt_combine_two (by omega) h1a h2a hcop12 hc1_poly hc1_congr hc2_poly hc2_congr
  have h12a : A1 * A2 ∣ a := ⟨A3, ha_eq⟩
  obtain ⟨C, hC_poly', hC_congr', hC_12, hC_3⟩ :=
    crt_combine_two (by omega) h12a h3a (hcop13.mul_left hcop23)
      h12_poly h12_congr hc3_poly hc3_congr
  have hC_poly : (a : ℤ) ^ M ∣ polyA a C := by nth_rewrite 1 [ha_eq]; exact hC_poly'
  have hC_congr : (a : ℤ) ∣ C - root0 a := by nth_rewrite 1 [ha_eq]; exact hC_congr'
  have hcop12M : IsCoprime ((A1 : ℤ) ^ M) ((A2 : ℤ) ^ M) := hcop12.isCoprime.pow_left.pow_right
  have hcop13M : IsCoprime ((A1 : ℤ) ^ M) ((A3 : ℤ) ^ M) := hcop13.isCoprime.pow_left.pow_right
  have hcop23M : IsCoprime ((A2 : ℤ) ^ M) ((A3 : ℤ) ^ M) := hcop23.isCoprime.pow_left.pow_right
  have hcop12_3M : IsCoprime (((A1 * A2 : ℕ) : ℤ) ^ M) ((A3 : ℤ) ^ M) :=
    (hcop13.mul_left hcop23).isCoprime.pow_left.pow_right
  have hmul_pos := fun {D1 D2 : ℕ} {C12 c1' c2' : ℤ}
      (hcopM : IsCoprime ((D1 : ℤ) ^ M) ((D2 : ℤ) ^ M))
      (h1 : (D1 : ℤ) ^ M ∣ C12 - c1') (h2 : (D2 : ℤ) ^ M ∣ C12 - c2')
      (hm1 : (D1 : ℤ) ^ M ∣ phi c1' (gammaElt a b))
      (hm2 : (D2 : ℤ) ^ M ∣ phi c2' (gammaElt a b)) =>
    show ((D1 * D2 : ℕ) : ℤ) ^ M ∣ phi C12 (gammaElt a b) by
      push_cast; rw [mul_pow]
      exact mul_dvd_of_isCoprime hcopM
        ((dvd_phi_iff_of_congr h1 _).mpr hm1) ((dvd_phi_iff_of_congr h2 _).mpr hm2)
  have hmul_neg := fun {D1 D2 : ℕ} {C12 c1' c2' : ℤ}
      (hcopM : IsCoprime ((D1 : ℤ) ^ M) ((D2 : ℤ) ^ M))
      (h1 : (D1 : ℤ) ^ M ∣ C12 - c1') (h2 : (D2 : ℤ) ^ M ∣ C12 - c2')
      (hm1 : (D1 : ℤ) ^ M ∣ phi (conjRoot a c1') (gammaElt a b))
      (hm2 : (D2 : ℤ) ^ M ∣ phi (conjRoot a c2') (gammaElt a b)) =>
    show ((D1 * D2 : ℕ) : ℤ) ^ M ∣ phi (conjRoot a C12) (gammaElt a b) by
      push_cast; rw [mul_pow]
      exact mul_dvd_of_isCoprime hcopM
        (dvd_phi_conj_transfer h1 hm1) (dvd_phi_conj_transfer h2 hm2)
  rcases h1s with h1p | h1n <;> rcases h2s with h2p | h2n <;> rcases h3s with h3p | h3n
  · -- (+,+,+) aligned
    have h12p := hmul_pos hcop12M h12_1 h12_2 h1p h2p
    have hap : (a : ℤ) ^ M ∣ phi C (gammaElt a b) := by
      nth_rewrite 1 [ha_eq]; exact hmul_pos hcop12_3M hC_12 hC_3 h12p h3p
    obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_pos ha hsol hC_poly hC_congr hap
    exact aligned_impossible ha hk ⟨ζ, hζN, Or.inl hζeq⟩
  · -- (+,+,-) = (A3-, (A1*A2)+)
    exact hkill3_neg c3 C12 hc3_poly hc3_congr h12_poly h12_congr h3n
      (hmul_pos hcop12M h12_1 h12_2 h1p h2p)
  · -- (+,-,+) = (A2-, (A1*A3)+)
    exact hkill2_neg c2 C13 hc2_poly hc2_congr h13_poly h13_congr h2n
      (hmul_pos hcop13M h13_1 h13_3 h1p h3p)
  · -- (+,-,-) = (A1+, (A2*A3)-)
    exact hkill1_pos c1 C23 hc1_poly hc1_congr h23_poly h23_congr h1p
      (hmul_neg hcop23M h23_2 h23_3 h2n h3n)
  · -- (-,+,+) = (A1-, (A2*A3)+)
    exact hkill1_neg c1 C23 hc1_poly hc1_congr h23_poly h23_congr h1n
      (hmul_pos hcop23M h23_2 h23_3 h2p h3p)
  · -- (-,+,-) = (A2+, (A1*A3)-)
    exact hkill2_pos c2 C13 hc2_poly hc2_congr h13_poly h13_congr h2p
      (hmul_neg hcop13M h13_1 h13_3 h1n h3n)
  · -- (-,-,+) = (A3+, (A1*A2)-)
    exact hkill3_pos c3 C12 hc3_poly hc3_congr h12_poly h12_congr h3p
      (hmul_neg hcop12M h12_1 h12_2 h1n h2n)
  · -- (-,-,-) aligned
    have h12n := hmul_neg hcop12M h12_1 h12_2 h1n h2n
    have han : (a : ℤ) ^ M ∣ phi (conjRoot a C) (gammaElt a b) := by
      nth_rewrite 1 [ha_eq]; exact hmul_neg hcop12_3M hC_12 hC_3 h12n h3n
    obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_neg ha hsol hC_poly hC_congr han
    exact aligned_impossible ha hk ⟨ζ, hζN, Or.inr hζeq⟩

/-! ## 3. One-shot Rule A and Rule B closers for 2-prime-power bases -/

/-- One-shot Rule A closer for any 2-prime-power base `a = p1^e1 * p2^e2`. -/
theorem two_prime_ruleA_impossible {a b k p1 e1 p2 e2 s JN : ℕ}
    (ha : 3 ≤ a) (hk : 2 ≤ k)
    (hp1 : Nat.Prime p1) (he1 : 1 ≤ e1)
    (hp2 : Nat.Prime p2) (he2 : 1 ≤ e2)
    (hcop : Nat.Coprime (p1 ^ e1) (p2 ^ e2))
    (ha_eq : a = p1 ^ e1 * p2 ^ e2)
    (hs : 1 ≤ s) (hJN1 : 1 < JN)
    (hJNlt : 4 * (JN : ℤ) < ((a : ℤ) - 1) * (3 * a + 1))
    {Ct Cs CJ : ℤ} {ψ0 μ τ2 : QuadElt}
    (hCt_poly : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * s)) ∣ polyA a Ct)
    (hCt_congr : ((p1 ^ e1 : ℕ) : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * s)))
    (hψ0_mem : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * s)) ∣ phi Ct ψ0)
    (hCs_poly : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * s) ∣ polyA a Cs)
    (hCs_congr : ((p1 ^ e1 : ℕ) : ℤ) ∣ Cs - root0 a)
    (hCJ_poly : (JN : ℤ) ∣ polyA a CJ)
    (hμ_norm : QuadElt.norm (rOf a) (sOf a) μ = (((p1 ^ e1) ^ (2 * s) : ℕ) : ℤ) * (JN : ℤ))
    (hμ_mem : (JN : ℤ) ∣ phi CJ μ)
    (hτ2_eq : QuadElt.mul (rOf a) (sOf a) μ ⟨-Cs, 1⟩
      = QuadElt.smul (((p1 ^ e1) ^ (2 * s) : ℕ) : ℤ) τ2)
    (hτ2_mem : (JN : ℤ) ∣ phi CJ τ2)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    False := by
  have hA1 : 1 ≤ p1 ^ e1 := pow_pos hp1.pos e1
  have hnp : ¬ (modIdeal a ((p1 ^ e1) ^ (2 * s))
      (pow_pos (by omega : 0 < p1 ^ e1) _) Cs (by exact_mod_cast hCs_poly)).IsPrincipal :=
    nonprincipal_modIdeal_of_reduced ha _ hJN1 hJNlt
      (by exact_mod_cast hCs_poly) hCJ_poly hμ_norm hμ_mem hτ2_eq hτ2_mem
  refine two_prime_aligned_of_kill ha hk hp1 he1 hp2 he2 hcop ha_eq hsol ?_ ?_
  · intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    exact ruleA_kill_pos ha ha_eq hcop hA1 hs hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm hCt_poly hCt_congr hψ0_norm hψ0_mem
      hCs_poly hCs_congr hnp
  · intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    exact ruleA_kill_neg ha ha_eq hcop hA1 hs hsol
      hCA_p hCA_c hCB_p hCB_c hAm hBm hCt_poly hCt_congr hψ0_norm hψ0_mem
      hCs_poly hCs_congr hnp

/-- One-shot Rule B closer for a 2-prime-power base when `t = 2*t0 + 1 = q^eq` is an odd prime power. -/
theorem two_prime_ruleB_prime_impossible {a b k p1 e1 p2 e2 t0 q eq s JN : ℕ}
    (ha : 3 ≤ a) (hk : 2 ≤ k)
    (hp1 : Nat.Prime p1) (he1 : 1 ≤ e1)
    (hp2 : Nat.Prime p2) (he2 : 1 ≤ e2)
    (hcop : Nat.Coprime (p1 ^ e1) (p2 ^ e2))
    (ha_eq : a = p1 ^ e1 * p2 ^ e2)
    (hq : Nat.Prime q) (hs : 1 ≤ s)
    (ht_pow : 2 * t0 + 1 = q ^ eq) (ht_fac : 2 * t0 + 1 = q * s)
    (hJN1 : 1 < JN) (hJNlt : 4 * (JN : ℤ) < ((a : ℤ) - 1) * (3 * a + 1))
    {Ct Cs CJ g : ℤ} {ψ0 Ψ Φ μ τ2 : QuadElt}
    (hCt_poly : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1)) ∣ polyA a Ct)
    (hCt_congr : ((p1 ^ e1 : ℕ) : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1)))
    (hψ0_mem : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1)) ∣ phi Ct ψ0)
    (hCs_poly : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * s) ∣ polyA a Cs)
    (hCs_congr : ((p1 ^ e1 : ℕ) : ℤ) ∣ Cs - root0 a)
    (hCJ_poly : (JN : ℤ) ∣ polyA a CJ)
    (hμ_norm : QuadElt.norm (rOf a) (sOf a) μ = (((p1 ^ e1) ^ (2 * s) : ℕ) : ℤ) * (JN : ℤ))
    (hμ_mem : (JN : ℤ) ∣ phi CJ μ)
    (hτ2_eq : QuadElt.mul (rOf a) (sOf a) μ ⟨-Cs, 1⟩
      = QuadElt.smul (((p1 ^ e1) ^ (2 * s) : ℕ) : ℤ) τ2)
    (hτ2_mem : (JN : ℤ) ∣ phi CJ τ2)
    (hΨ_eq : QuadElt.smul (((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t0 + 1)) Ψ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 (QuadElt.conj (rOf a) (gamma1 a)))
          (powElt (rOf a) (sOf a) (alphaElt a) t0))
    (hΦ_eq : QuadElt.smul (((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1))) Φ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0)
          (powElt (rOf a) (sOf a) (alphaElt a) (2 * t0 + 1)))
    (hg : 2 ≤ g) (hΨy : g ∣ Ψ.y) (hΦy : g ∣ Φ.y)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    False := by
  have hA1 : 1 ≤ p1 ^ e1 := pow_pos hp1.pos e1
  have hAa : p1 ^ e1 ∣ a := ⟨p2 ^ e2, ha_eq⟩
  have hnp : ¬ (modIdeal a ((p1 ^ e1) ^ (2 * s))
      (pow_pos (by omega : 0 < p1 ^ e1) _) Cs (by exact_mod_cast hCs_poly)).IsPrincipal :=
    nonprincipal_modIdeal_of_reduced ha _ hJN1 hJNlt
      (by exact_mod_cast hCs_poly) hCJ_poly hμ_norm hμ_mem hτ2_eq hτ2_mem
  refine two_prime_aligned_of_kill ha hk hp1 he1 hp2 he2 hcop ha_eq hsol ?_ ?_
  · intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    obtain ⟨CA', ρ, hCA'_p, hCA'_c, hρ_n, hρ_m⟩ :=
      exists_rho_of_sol_pos ha ha_eq hcop hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hq_dvd := order_prime_pow_dvd hAa hA1 (by omega) hs hq ht_fac (by rw [ht_pow])
      hCA'_p hCA'_c hρ_n hρ_m hCt_poly hCt_congr hψ0_norm hψ0_mem hCs_poly hCs_congr hnp
    rw [← ht_pow] at hq_dvd
    exact ruleB_kill_pos ha ha_eq hcop hq_dvd hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
      hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq hg hΨy hΦy
  · intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    obtain ⟨CA', ρ, hCA'_p, hCA'_c, hρ_n, hρ_m⟩ :=
      exists_rho_of_sol_neg ha ha_eq hcop hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
    have hq_dvd := order_prime_pow_dvd hAa hA1 (by omega) hs hq ht_fac (by rw [ht_pow])
      hCA'_p hCA'_c hρ_n hρ_m hCt_poly hCt_congr hψ0_norm hψ0_mem hCs_poly hCs_congr hnp
    rw [← ht_pow] at hq_dvd
    exact ruleB_kill_neg ha ha_eq hcop hq_dvd hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
      hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq hg hΨy hΦy

/-- One-shot Rule B closer for a 2-prime-power base when `t = 2*t0 + 1 = q1^eq1 * q2^eq2`
    has two distinct odd prime-power factors. -/
theorem two_prime_ruleB_two_primes_impossible
    {a b k p1 e1 p2 e2 t0 q1 eq1 s1 JN1 q2 eq2 s2 JN2 : ℕ}
    (ha : 3 ≤ a) (hk : 2 ≤ k)
    (hp1 : Nat.Prime p1) (he1 : 1 ≤ e1)
    (hp2 : Nat.Prime p2) (he2 : 1 ≤ e2)
    (hcop : Nat.Coprime (p1 ^ e1) (p2 ^ e2))
    (ha_eq : a = p1 ^ e1 * p2 ^ e2)
    (hq1 : Nat.Prime q1) (hs1 : 1 ≤ s1) (hq2 : Nat.Prime q2) (hs2 : 1 ≤ s2)
    (hcopq : Nat.Coprime (q1 ^ eq1) (q2 ^ eq2))
    (ht_prod : 2 * t0 + 1 = q1 ^ eq1 * q2 ^ eq2)
    (ht_fac1 : 2 * t0 + 1 = q1 * s1) (ht_fac2 : 2 * t0 + 1 = q2 * s2)
    (hJN1_gt : 1 < JN1) (hJN1_lt : 4 * (JN1 : ℤ) < ((a : ℤ) - 1) * (3 * a + 1))
    (hJN2_gt : 1 < JN2) (hJN2_lt : 4 * (JN2 : ℤ) < ((a : ℤ) - 1) * (3 * a + 1))
    {Ct Cs1 CJ1 Cs2 CJ2 g : ℤ} {ψ0 Ψ Φ μ1 τ12 μ2 τ22 : QuadElt}
    (hCt_poly : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1)) ∣ polyA a Ct)
    (hCt_congr : ((p1 ^ e1 : ℕ) : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1)))
    (hψ0_mem : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1)) ∣ phi Ct ψ0)
    (hCs1_poly : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * s1) ∣ polyA a Cs1)
    (hCs1_congr : ((p1 ^ e1 : ℕ) : ℤ) ∣ Cs1 - root0 a)
    (hCJ1_poly : (JN1 : ℤ) ∣ polyA a CJ1)
    (hμ1_norm : QuadElt.norm (rOf a) (sOf a) μ1 = (((p1 ^ e1) ^ (2 * s1) : ℕ) : ℤ) * (JN1 : ℤ))
    (hμ1_mem : (JN1 : ℤ) ∣ phi CJ1 μ1)
    (hτ12_eq : QuadElt.mul (rOf a) (sOf a) μ1 ⟨-Cs1, 1⟩
      = QuadElt.smul (((p1 ^ e1) ^ (2 * s1) : ℕ) : ℤ) τ12)
    (hτ12_mem : (JN1 : ℤ) ∣ phi CJ1 τ12)
    (hCs2_poly : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * s2) ∣ polyA a Cs2)
    (hCs2_congr : ((p1 ^ e1 : ℕ) : ℤ) ∣ Cs2 - root0 a)
    (hCJ2_poly : (JN2 : ℤ) ∣ polyA a CJ2)
    (hμ2_norm : QuadElt.norm (rOf a) (sOf a) μ2 = (((p1 ^ e1) ^ (2 * s2) : ℕ) : ℤ) * (JN2 : ℤ))
    (hμ2_mem : (JN2 : ℤ) ∣ phi CJ2 μ2)
    (hτ22_eq : QuadElt.mul (rOf a) (sOf a) μ2 ⟨-Cs2, 1⟩
      = QuadElt.smul (((p1 ^ e1) ^ (2 * s2) : ℕ) : ℤ) τ22)
    (hτ22_mem : (JN2 : ℤ) ∣ phi CJ2 τ22)
    (hΨ_eq : QuadElt.smul (((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t0 + 1)) Ψ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 (QuadElt.conj (rOf a) (gamma1 a)))
          (powElt (rOf a) (sOf a) (alphaElt a) t0))
    (hΦ_eq : QuadElt.smul (((p1 ^ e1 : ℕ) : ℤ) ^ (2 * (2 * t0 + 1))) Φ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0)
          (powElt (rOf a) (sOf a) (alphaElt a) (2 * t0 + 1)))
    (hg : 2 ≤ g) (hΨy : g ∣ Ψ.y) (hΦy : g ∣ Φ.y)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    False := by
  have hA1 : 1 ≤ p1 ^ e1 := pow_pos hp1.pos e1
  have hAa : p1 ^ e1 ∣ a := ⟨p2 ^ e2, ha_eq⟩
  have hnp1 : ¬ (modIdeal a ((p1 ^ e1) ^ (2 * s1))
      (pow_pos (by omega : 0 < p1 ^ e1) _) Cs1 (by exact_mod_cast hCs1_poly)).IsPrincipal :=
    nonprincipal_modIdeal_of_reduced ha _ hJN1_gt hJN1_lt
      (by exact_mod_cast hCs1_poly) hCJ1_poly hμ1_norm hμ1_mem hτ12_eq hτ12_mem
  have hnp2 : ¬ (modIdeal a ((p1 ^ e1) ^ (2 * s2))
      (pow_pos (by omega : 0 < p1 ^ e1) _) Cs2 (by exact_mod_cast hCs2_poly)).IsPrincipal :=
    nonprincipal_modIdeal_of_reduced ha _ hJN2_gt hJN2_lt
      (by exact_mod_cast hCs2_poly) hCJ2_poly hμ2_norm hμ2_mem hτ22_eq hτ22_mem
  refine two_prime_aligned_of_kill ha hk hp1 he1 hp2 he2 hcop ha_eq hsol ?_ ?_
  · intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    obtain ⟨CA', ρ, hCA'_p, hCA'_c, hρ_n, hρ_m⟩ :=
      exists_rho_of_sol_pos ha ha_eq hcop hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
    have h1 := order_prime_pow_dvd hAa hA1 (by omega) hs1 hq1 ht_fac1 ⟨q2 ^ eq2, ht_prod⟩
      hCA'_p hCA'_c hρ_n hρ_m hCt_poly hCt_congr hψ0_norm hψ0_mem hCs1_poly hCs1_congr hnp1
    have h2 := order_prime_pow_dvd hAa hA1 (by omega) hs2 hq2 ht_fac2
      ⟨q1 ^ eq1, by rw [ht_prod, Nat.mul_comm]⟩
      hCA'_p hCA'_c hρ_n hρ_m hCt_poly hCt_congr hψ0_norm hψ0_mem hCs2_poly hCs2_congr hnp2
    have ht_dvd : (2 * t0 + 1) ∣ (2 * k + 1) := by
      rw [ht_prod]; exact hcopq.mul_dvd_of_dvd_of_dvd h1 h2
    exact ruleB_kill_pos ha ha_eq hcop ht_dvd hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
      hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq hg hΨy hΦy
  · intro CA CB hCA_p hCA_c hCB_p hCB_c hAm hBm
    obtain ⟨CA', ρ, hCA'_p, hCA'_c, hρ_n, hρ_m⟩ :=
      exists_rho_of_sol_neg ha ha_eq hcop hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
    have h1 := order_prime_pow_dvd hAa hA1 (by omega) hs1 hq1 ht_fac1 ⟨q2 ^ eq2, ht_prod⟩
      hCA'_p hCA'_c hρ_n hρ_m hCt_poly hCt_congr hψ0_norm hψ0_mem hCs1_poly hCs1_congr hnp1
    have h2 := order_prime_pow_dvd hAa hA1 (by omega) hs2 hq2 ht_fac2
      ⟨q1 ^ eq1, by rw [ht_prod, Nat.mul_comm]⟩
      hCA'_p hCA'_c hρ_n hρ_m hCt_poly hCt_congr hψ0_norm hψ0_mem hCs2_poly hCs2_congr hnp2
    have ht_dvd : (2 * t0 + 1) ∣ (2 * k + 1) := by
      rw [ht_prod]; exact hcopq.mul_dvd_of_dvd_of_dvd h1 h2
    exact ruleB_kill_neg ha ha_eq hcop ht_dvd hsol hCA_p hCA_c hCB_p hCB_c hAm hBm
      hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq hg hΨy hΦy

#print axioms nonprincipal_modIdeal_of_reduced
#print axioms two_prime_aligned_of_kill
#print axioms three_prime_aligned_of_kill
#print axioms two_prime_ruleA_impossible
#print axioms two_prime_ruleB_prime_impossible
#print axioms two_prime_ruleB_two_primes_impossible

end GoormaghtighCompositeHelpers
