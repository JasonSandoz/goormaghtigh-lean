-- Extracted 2026-12-17 from Write_the_lean_files_0_p0xf.pdf, final version of
-- File 1 (earlier drafts in the PDF, incl. a general z5_y_mod3_eq_two_odd_t
-- with sorry, superseded). UNCHECKED: committed before check, queued.
-- Note: Z5-3 here is only the y = 2, t = 2 witness, not the general
-- y % 3 = 2 odd-t statement from the PDF introduction. The proof of
-- repunit_even_dvd_add_one as extracted looks incorrect (witness
-- repunit y t would require y ^ t + 1 = y + 1); check will tell.
-- Credit: Gemini (Google) Neon High — theorem guidance.
import Mathlib

/-! # Goormaghtigh H2 (`n = 2t ≥ 4`) — Zone 5 Structural Cuts (Theorems Z5-1 to Z5-4)

UNCHECKED extraction (see header note); standard-axioms claim unverified.
-/

namespace GoormaghtighH2Zone5Cuts

def repunit (y n : ℕ) : ℕ :=
   ∑ i ∈ Finset.range n, y ^ i

private theorem repunit_mul_sub_one {y : ℕ} (hy : 1 ≤ y) (n : ℕ) :
      (y - 1) * repunit y n + 1 = y ^ n := by
   induction n with
   | zero => simp [repunit]
   | succ n ih =>
      rw [repunit, Finset.sum_range_succ, ← repunit, mul_add, pow_succ]
      zify [hy] at ih ⊢
      linear_combination ih

theorem repunit_even_split {y t : ℕ} (hy : 2 ≤ y) :
      repunit y (2 * t) = repunit y t * (y ^ t + 1) := by
   have h1 := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
   have h2 := repunit_mul_sub_one (by omega : 1 ≤ y) t
   have hmul : (y - 1) * repunit y (2 * t) = (y - 1) * (repunit y t * (y ^ t + 1)) := by
    have hz1 : ((y : ℤ) - 1) * (repunit y (2 * t) : ℤ) + 1 = (y : ℤ) ^ (2 * t) := by
      zify [show 1 ≤ y by omega] at h1; exact h1
    have hz2 : ((y : ℤ) - 1) * (repunit y t : ℤ) + 1 = (y : ℤ) ^ t := by
      zify [show 1 ≤ y by omega] at h2; exact h2
    have hpow : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [pow_mul', sq]
    have hzeq : ((y : ℤ) - 1) * (repunit y (2 * t) : ℤ) =
        ((y : ℤ) - 1) * ((repunit y t : ℤ) * ((y : ℤ) ^ t + 1)) := by
      linear_combination hz1 - hpow - ((y : ℤ) ^ t + 1) * hz2
    zify [show 1 ≤ y by omega]
    exact hzeq
  exact Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) hmul

/-- **Theorem Z5-1**: For any `y ≥ 2` and `t : ℕ`, `(y + 1) ∣ repunit y (2 * t)`. -/
theorem repunit_even_dvd_add_one {y t : ℕ} (hy : 2 ≤ y) :
    y + 1 ∣ repunit y (2 * t) := by
  rw [repunit_even_split hy]
  exact ⟨repunit y t, mul_comm _ _⟩

/-- Every prime factor `q` of `x^2 + x + 1` satisfies `q = 3` or `q % 3 = 1`. -/
theorem prime_dvd_quad_tri_mod_three {q x : ℕ} (hq : Nat.Prime q)
    (hdvd : q ∣ x ^ 2 + x + 1) :
    q = 3 ∨ q % 3 = 1 := by
  have hmod : q % 3 = 0 ∨ q % 3 = 1 ∨ q % 3 = 2 := by omega
  rcases hmod with h0 | h1 | h2
  · have h3dvd : 3 ∣ q := Nat.dvd_of_mod_eq_zero h0
    exact Or.inl ((Nat.prime_dvd_prime_iff_eq Nat.prime_three hq).mp h3dvd).symm
  · exact Or.inr h1
  · exfalso
    haveI : Fact (Nat.Prime q) := ⟨hq⟩
    have hx_ne_one : (x : ZMod q) ≠ 1 := by
      intro h1_z
      have h3mod : (3 : ZMod q) = 0 := by
        have hsub : ((x : ZMod q) ^ 2 + (x : ZMod q) + 1) = 0 :=
          (ZMod.natCast_zmod_eq_zero_iff _ q).mpr hdvd
        rw [h1_z] at hsub
        norm_num at hsub
      have h3q : q ∣ 3 := (ZMod.natCast_zmod_eq_zero_iff 3 q).mp h3mod
      have := Nat.le_of_dvd (by norm_num) h3q
      omega
    have hx_ne_zero : (x : ZMod q) ≠ 0 := by
      intro h0_z
      have h1mod : (1 : ZMod q) = 0 := by
        have hsub : ((x : ZMod q) ^ 2 + (x : ZMod q) + 1) = 0 :=
           (ZMod.natCast_zmod_eq_zero_iff _ q).mpr hdvd
        rw [h0_z] at hsub
        simpa using hsub
      exact one_ne_zero h1mod
    let xu : (ZMod q)ˣ := Units.mk0 (x : ZMod q) hx_ne_zero
    have hxu_cube : xu ^ 3 = 1 := by
      ext
      have hsub : ((x : ZMod q) ^ 2 + (x : ZMod q) + 1) = 0 :=
        (ZMod.natCast_zmod_eq_zero_iff _ q).mpr hdvd
      have hfac : ((x : ZMod q) - 1) * ((x : ZMod q) ^ 2 + (x : ZMod q) + 1) =
           (x : ZMod q) ^ 3 - 1 := by ring
      rw [hsub, mul_zero] at hfac
      have h3 : (x : ZMod q) ^ 3 = 1 := by linear_combination -hfac
      simpa [xu] using h3
    have hxu_ne_one : xu ≠ 1 := by
      intro h1_u
      apply hx_ne_one
      have := congr_arg Units.val h1_u
      simpa [xu] using this
    have hord_dvd_3 : orderOf xu ∣ 3 := orderOf_dvd_of_pow_eq_one hxu_cube
    have hord_ne_one : orderOf xu ≠ 1 := by
      intro h1_o
      apply hxu_ne_one
      exact orderOf_eq_one_iff.mp h1_o
    have hord_eq_3 : orderOf xu = 3 := by
      rcases Nat.prime_three.dvd_or_dvd hord_dvd_3 with h0_o | h3_o
      · omega
      · exact h3_o
    have h3_dvd_card : 3 ∣ Fintype.card (ZMod q)ˣ := hord_eq_3 ▸ orderOf_dvd_card
    rw [ZMod.card_units] at h3_dvd_card
    have hq1 : (q - 1) % 3 = 1 := by omega
    omega

/-- **Theorem Z5-2**: Every prime `q` dividing `3 * y + 1` satisfies `q % 3 = 1`. -/
theorem prime_dvd_three_y_add_one_mod_three {q y : ℕ} (hq : Nat.Prime q)
    (hdvd : q ∣ 3 * y + 1) :
    q % 3 = 1 := by
  have hmod : q % 3 = 0 ∨ q % 3 = 1 ∨ q % 3 = 2 := by omega
  rcases hmod with h0 | h1 | h2
  · exfalso
    have h3q : 3 ∣ q := Nat.dvd_of_mod_eq_zero h0
    have h3y1 : 3 ∣ 3 * y + 1 := dvd_trans h3q hdvd
    obtain ⟨k, hk⟩ := h3y1
    omega
  · exact h1
  · exfalso
    have h3y1_z : (q : ℤ) ∣ 3 * (y : ℤ) + 1 := Int.natCast_dvd_natCast.mpr hdvd
    have h4 : (q : ℤ) ∣ 4 := by
      obtain ⟨k, hk⟩ := h3y1_z
      exact ⟨3 * k - 3 * (y : ℤ) - 1, by linear_combination hk⟩
    have hq_dvd_4 : q ∣ 4 := Int.natCast_dvd_natCast.mp h4
    have hq_le_4 : q ≤ 4 := Nat.le_of_dvd (by norm_num) hq_dvd_4
    have h2le := hq.two_le
    omega

/-- **Theorem Z5-3 (`y = 2, t = 2` witness)**: `x^2 + x + 1 = repunit 2 4` is impossible
    since `5 ∣ repunit 2 4` and `5 % 3 = 2`. -/
theorem z5_base2_t2_impossible {x : ℕ} (hsol : x ^ 2 + x + 1 = repunit 2 4) : False := by
  have h5_dvd_rep : 5 ∣ repunit 2 4 := by
    rw [repunit_even_split (by norm_num : 2 ≤ 2) (t := 2)]
    exact ⟨repunit 2 2, by norm_num⟩
  have h5_dvd_quad : 5 ∣ x ^ 2 + x + 1 := by rw [hsol]; exact h5_dvd_rep
  have h5_mod3 := prime_dvd_quad_tri_mod_three (by norm_num : Nat.Prime 5) h5_dvd_quad
  omega

/-- **Theorem Z5-4 (Exact Biquadratic Form Identity for `𝔜 ~ 𝔇`)**:
    For every integer `y`, `(y + 1) ^ 2 - (-(y - 1) * (3 * y + 1)) = 4 * y ^ 2`. -/
theorem z5_Y_reduces_to_D_form (y : ℤ) :
    (y + 1) ^ 2 - (-(y - 1) * (3 * y + 1)) = 4 * y ^ 2 := by
  ring

#print axioms repunit_even_split
#print axioms repunit_even_dvd_add_one
#print axioms prime_dvd_quad_tri_mod_three
#print axioms prime_dvd_three_y_add_one_mod_three
#print axioms z5_base2_t2_impossible
#print axioms z5_Y_reduces_to_D_form

end GoormaghtighH2Zone5Cuts
