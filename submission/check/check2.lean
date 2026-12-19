import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.ByContra
import Mathlib.Tactic.Convert
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Algebra.Ring.Parity

namespace Goormaghtigh

def repunit (base digits : ℕ) : ℕ :=
  ∑ i ∈ Finset.range digits, base ^ i

end Goormaghtigh

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2

def H2 : Prop :=
  ∀ x y n : ℕ, 3 ≤ y → y < x → 5 ≤ n → Odd n → y ∣ x * (x + 1) →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
    x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2


-- Reduction Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2.R1
-- of step Goormaghtigh.goormaghtigh_conjecture.R1.H1.R2.H2
-- Credit: @JasonSandoz
-- Each H becomes its own step once this file is accepted. Proving all of them closes the problem.
--
-- The parent step is the general odd-exponent case 3 at most y, y < x,
-- 5 at most n odd, x^2 + x + 1 = repunit y n. This reduction isolates the
-- exact missing ingredient of the Yuan (2005) / He (2009) route: Le's
-- lemma (Le, J. Reine Angew. Math. 543 (2002), 187-192, as quoted in
-- He 2009, Lemma 4), split into its two conclusions as leaves H1 and H2.
-- Both leaves are known mathematics in the literature; their proof text
-- was not obtained and they are NOT proved here. Everything else is
-- proved in this file: the Pell congruence descent giving y divides x
-- or y divides x + 1 elementarily, which with H1 and H2 leaves no
-- solutions. No leaf is closed unconditionally by this file.

namespace OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R1

/- Pell descent chunk (scratch): the Yuan/He half of H1, elementarily.
   Design: lab/round3-outside.md section 2 (Outside agent's descent,
   replacing He's continued fractions). Le's lemma is NOT proved here;
   it enters only as a named hypothesis in the final theorem.
   Notation: R_3(x) = R_n(y), x = length-3 base, y = length-n base,
   n = 2k+1 odd. Mathlib only; repunit defined locally as upstream. -/

namespace GoormaghtighPell

private def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

/-- Pell congruence lemma by strong induction on `Y`:
    `(y-1)X^2 - 4yY^2 = -3y-1` with `y ≥ 2`, `X > 0` odd, `Y ≥ 1`
    forces `X ≡ ±1 (mod 2y)`, stated in existential form. -/
theorem pell_congruence (y : ℤ) (hy : 2 ≤ y) :
    ∀ Y : ℕ, ∀ X : ℤ, 1 ≤ Y → 0 < X → Odd X →
      (y - 1) * X ^ 2 - 4 * y * (Y : ℤ) ^ 2 = -3 * y - 1 →
      ∃ k : ℤ, X = 2 * y * k + 1 ∨ X = 2 * y * k - 1 := by
  intro Y
  induction Y using Nat.strong_induction_on with
  | _ Y ih =>
    intro X hY hX hodd heq
    have hYpos : (0 : ℤ) < Y := by exact_mod_cast hY
    set s : ℤ := X - 2 * (Y : ℤ) with hs
    obtain ⟨a, ha⟩ := hodd
    have hsodd : ∃ b : ℤ, s = 2 * b + 1 := ⟨a - Y, by rw [hs, ha]; ring⟩
    -- Key identity (I): 4Y(Y - (y-1)s) = (y-1)s^2 + 3y + 1.
    have hI : 4 * (Y : ℤ) * ((Y : ℤ) - (y - 1) * s) = (y - 1) * s ^ 2 + 3 * y + 1 := by
      rw [hs]; linear_combination -heq
    by_cases hs1 : s ≤ -1
    · -- Terminal seed (X, Y) = (1, 1).
      have hXle : X ≤ 2 * (Y : ℤ) - 1 := by rw [hs] at hs1; linarith
      have hsq : X ^ 2 ≤ (2 * (Y : ℤ) - 1) ^ 2 := by
        nlinarith [mul_nonneg (sub_nonneg.mpr hXle)
          (show (0 : ℤ) ≤ 2 * (Y : ℤ) - 1 + X by linarith)]
      have hmul := mul_le_mul_of_nonneg_left hsq (show (0 : ℤ) ≤ y - 1 by linarith)
      have hbound : 4 * (Y : ℤ) ^ 2 + 4 * (y - 1) * Y ≤ 4 * y := by nlinarith
      have hY1 : Y = 1 := by
        by_contra hne
        have hY2 : (2 : ℤ) ≤ Y := by
          have : 2 ≤ Y := by omega
          exact_mod_cast this
        nlinarith [mul_le_mul_of_nonneg_left hY2 (show (0 : ℤ) ≤ 4 * (Y : ℤ) by linarith),
          mul_le_mul_of_nonneg_left hY2 (show (0 : ℤ) ≤ 4 * (y - 1) by linarith)]
      have hX1 : X = 1 := by
        rw [hY1] at heq
        simp only [Nat.cast_one] at heq
        have hfac : (y - 1) * (X - 1) * (X + 1) = 0 := by
          have : (y - 1) * (X ^ 2 - 1) = 0 := by linarith
          nlinarith [this]
        rcases mul_eq_zero.mp hfac with h | h
        · rcases mul_eq_zero.mp h with h | h
          · linarith
          · linarith
        · linarith
      exact ⟨0, Or.inl (by rw [hX1]; ring)⟩
    · by_cases hs2 : s = 1
      · -- Terminal seed (X, Y) = (2y+1, y).
        rw [hs2] at hI
        have hYeq : (Y : ℤ) = y := by
          have hfac : ((Y : ℤ) - y) * ((Y : ℤ) + 1) = 0 := by nlinarith [hI]
          rcases mul_eq_zero.mp hfac with h | h
          · linarith
          · linarith
        have hXeq : X = 2 * y + 1 := by rw [hs] at hs2; linarith
        exact ⟨1, Or.inl (by rw [hXeq]; ring)⟩
      · -- Descent: s ≥ 3 (odd, not ≤ -1, not 1).
        obtain ⟨b, hb⟩ := hsodd
        have hs3 : 3 ≤ s := by omega
        set X₁ : ℤ := -X + 2 * y * s with hX₁
        set Y₁ : ℤ := (Y : ℤ) - (y - 1) * s with hY₁
        have hpres : (y - 1) * X₁ ^ 2 - 4 * y * Y₁ ^ 2 = -3 * y - 1 := by
          rw [hX₁, hY₁, hs]; linear_combination heq
        have hY₁pos : 0 < Y₁ := by
          have hpos : (0 : ℤ) < 4 * (Y : ℤ) * Y₁ := by
            rw [hY₁]; nlinarith [hI, sq_nonneg s]
          nlinarith [hpos, hYpos]
        have hY₁lt : Y₁ < Y := by
          rw [hY₁]; nlinarith [hs3, hy]
        have hX₁odd : Odd X₁ := by
          exact ⟨y * s - a - 1, by rw [hX₁, ha]; ring⟩
        have hX₁ne : X₁ ≠ 0 := by
          rintro h0; rw [h0] at hX₁odd; exact absurd hX₁odd (by decide)
        -- Apply the induction hypothesis to (|X₁|, Y₁.toNat).
        have hcast : ((Y₁.toNat : ℕ) : ℤ) = Y₁ := Int.toNat_of_nonneg hY₁pos.le
        have hlt : Y₁.toNat < Y := by
          have : ((Y₁.toNat : ℕ) : ℤ) < (Y : ℤ) := by rw [hcast]; exact hY₁lt
          exact_mod_cast this
        have hge : 1 ≤ Y₁.toNat := by
          have : (0 : ℤ) < ((Y₁.toNat : ℕ) : ℤ) := by rw [hcast]; exact hY₁pos
          have : 0 < Y₁.toNat := by exact_mod_cast this
          omega
        have habsodd : Odd |X₁| := by
          rcases le_total 0 X₁ with h | h
          · rwa [abs_of_nonneg h]
          · rw [abs_of_nonpos h]; exact hX₁odd.neg
        obtain ⟨k, hk⟩ := ih Y₁.toNat hlt |X₁| hge (abs_pos.mpr hX₁ne) habsodd (by
          rw [hcast, sq_abs]; exact hpres)
        -- X = 2ys - X₁, and |X₁| = 2yk ± 1; case on the sign of X₁.
        have hXrel : X = 2 * y * s - X₁ := by rw [hX₁]; ring
        rcases le_total 0 X₁ with hsign | hsign
        · rw [abs_of_nonneg hsign] at hk
          rcases hk with hk | hk
          · exact ⟨s - k, Or.inr (by linarith)⟩
          · exact ⟨s - k, Or.inl (by linarith)⟩
        · rw [abs_of_nonpos hsign] at hk
          rcases hk with hk | hk
          · exact ⟨s + k, Or.inl (by linarith)⟩
          · exact ⟨s + k, Or.inr (by linarith)⟩

/-- From `R_3(x) = R_{2k+1}(y)` with `y ≥ 2`: `y ∣ x` or `y ∣ x + 1`.
    This is He's Pell conclusion, proved elementarily above. -/
theorem dvd_or_dvd_succ_of_repunit_eq {x y k : ℕ} (hy : 2 ≤ y) (hk : 1 ≤ k)
    (heq : repunit x 3 = repunit y (2 * k + 1)) : y ∣ x ∨ y ∣ x + 1 := by
  have h3 : (repunit x 3 : ℤ) = x ^ 2 + x + 1 := by
    simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero]
    push_cast; ring
  have hgeom : ((y : ℤ) - 1) * (repunit y (2 * k + 1) : ℤ) = (y : ℤ) ^ (2 * k + 1) - 1 := by
    have h := geom_sum_mul (y : ℤ) (2 * k + 1)
    have hsum : (repunit y (2 * k + 1) : ℤ) = ∑ i ∈ Finset.range (2 * k + 1), (y : ℤ) ^ i := by
      simp only [repunit]; push_cast; rfl
    rw [hsum]; linarith [h]
  have heqZ : (repunit x 3 : ℤ) = (repunit y (2 * k + 1) : ℤ) := by exact_mod_cast heq
  have hpow : (y : ℤ) ^ (2 * k + 1) = y * ((y : ℤ) ^ k) ^ 2 := by
    rw [pow_add, pow_one, ← pow_mul, mul_comm k 2]; ring
  have hPell : ((y : ℤ) - 1) * (2 * x + 1) ^ 2 - 4 * y * ((y : ℤ) ^ k) ^ 2 = -3 * y - 1 := by
    have hA : (2 * (x : ℤ) + 1) ^ 2 = 4 * (repunit x 3 : ℤ) - 3 := by rw [h3]; ring
    linear_combination ((y : ℤ) - 1) * hA + 4 * hgeom + 4 * ((y : ℤ) - 1) * heqZ
      + 4 * hpow
  have hYge : 1 ≤ y ^ k := Nat.one_le_pow k y (by omega)
  obtain ⟨m, hm⟩ := pell_congruence (y : ℤ) (by exact_mod_cast hy) (y ^ k) (2 * x + 1)
    hYge (by positivity) ⟨x, by ring⟩ (by
      push_cast
      convert hPell using 2 <;> ring)
  rcases hm with hm | hm
  · left
    have hdvd : (y : ℤ) ∣ (x : ℤ) := ⟨m, by linarith⟩
    exact Int.natCast_dvd_natCast.mp hdvd
  · right
    have hdvd : (y : ℤ) ∣ ((x + 1 : ℕ) : ℤ) := ⟨m, by push_cast; linarith⟩
    exact Int.natCast_dvd_natCast.mp hdvd

/-- Conditional H1 leaf closure. Le's lemma (He 2009, Lemma 4, after
    Le, J. Reine Angew. Math. 543 (2002), 187-192) is the hypothesis
    `hle`: an exceptional solution with `y ≥ 3` (so not one of the two
    known solutions, which have `y = 2`) has `gcd(x, y) > 1` and
    `y ∤ x`. It is NOT proved in this file. Modulo `hle`, there are no
    solutions with `y ≥ 3`, `y < x`, `n = 2k+1`, `k ≥ 2`: the Pell
    congruence gives `y ∣ x` (against `y ∤ x`) or `y ∣ x + 1`
    (forcing `gcd(x, y) = 1`, against `gcd > 1`). -/
theorem no_solution_of_le
    (hle : ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
      repunit x 3 = repunit y (2 * k + 1) → 1 < Nat.gcd x y ∧ ¬ y ∣ x)
    {x y k : ℕ} (hy : 3 ≤ y) (hyx : y < x) (hk : 2 ≤ k)
    (heq : repunit x 3 = repunit y (2 * k + 1)) : False := by
  obtain ⟨hgcd, hndvd⟩ := hle x y k hy hyx hk heq
  rcases dvd_or_dvd_succ_of_repunit_eq (by omega) (by omega) heq with h | h
  · exact hndvd h
  · have hleft : Nat.gcd x y ∣ x := Nat.gcd_dvd_left x y
    have hright : Nat.gcd x y ∣ x + 1 := dvd_trans (Nat.gcd_dvd_right x y) h
    obtain ⟨u, hu⟩ := hright
    obtain ⟨v, hv⟩ := hleft
    have hmul : Nat.gcd x y * (u - v) = 1 := by
      rw [Nat.mul_sub, ← hu, ← hv]; omega
    have : Nat.gcd x y = 1 := Nat.dvd_one.mp ⟨u - v, hmul.symm⟩
    omega


end GoormaghtighPell

/-- Le's lemma, first conclusion: an exceptional solution has
    `1 < Nat.gcd x y`. Literature-proved (Le 2002 via Yuan 2005);
    not proved in this file. -/
def H1 : Prop :=
  ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y (2 * k + 1) →
    1 < Nat.gcd x y

/-- Le's lemma, second conclusion: an exceptional solution has
    `¬ y ∣ x`. Literature-proved (Le 2002 via Yuan 2005);
    not proved in this file. -/
def H2 : Prop :=
  ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
    x ^ 2 + x + 1 = Goormaghtigh.repunit y (2 * k + 1) →
    ¬ y ∣ x

theorem main : H1 → H2 →
    OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2.H2 := by
  intro h1 h2 x y n hy hyx hn hodd _hdvd heq
  exfalso
  obtain ⟨k, hk⟩ := hodd
  have hk2 : 2 ≤ k := by omega
  have hn_eq : n = 2 * k + 1 := by omega
  have heq' : GoormaghtighPell.repunit x 3
      = GoormaghtighPell.repunit y (2 * k + 1) := by
    have e1 : GoormaghtighPell.repunit x 3 = x ^ 2 + x + 1 := by
      simp [GoormaghtighPell.repunit, Finset.sum_range_succ]
      ring
    have e2 : GoormaghtighPell.repunit y (2 * k + 1)
        = Goormaghtigh.repunit y (2 * k + 1) := rfl
    rw [e1, e2, ← hn_eq]
    exact heq
  have hle : ∀ x y k : ℕ, 3 ≤ y → y < x → 2 ≤ k →
      GoormaghtighPell.repunit x 3 = GoormaghtighPell.repunit y (2 * k + 1) →
      1 < Nat.gcd x y ∧ ¬ y ∣ x := by
    intro x' y' k' hy' hyx' hk' heq''
    have e1 : GoormaghtighPell.repunit x' 3 = x' ^ 2 + x' + 1 := by
      simp [GoormaghtighPell.repunit, Finset.sum_range_succ]
      ring
    have e2 : GoormaghtighPell.repunit y' (2 * k' + 1)
        = Goormaghtigh.repunit y' (2 * k' + 1) := rfl
    rw [e1, e2] at heq''
    exact ⟨h1 x' y' k' hy' hyx' hk' heq'', h2 x' y' k' hy' hyx' hk' heq''⟩
  exact GoormaghtighPell.no_solution_of_le hle hy hyx hk2 heq'

end OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R1
#print axioms OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2_H2_R1.main
