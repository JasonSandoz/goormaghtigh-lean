import Mathlib.Algebra.BigOperators.Group.Finset.Interval
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/- Round 11 chunk: H2 bad-prime obstruction (Outside, verified design).
   If p prime, p % 3 = 2, and 3a+1 = p^(2m+1) * s with p not dividing s,
   then R_{2k}(a) != R_3(b) for all b, k. Elementary descent on
   X^2 - (a-1) Y^2 = 3a+1: -3 is a non-residue mod p, so p | X and p | Y,
   hence v_p of the left side is even, contradiction.
   Kills about 40 percent of even a. Closes no leaf. -/

namespace GoormaghtighBadPrime

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

theorem repunit_three (y : ℕ) : repunit y 3 = y ^ 2 + y + 1 := by
  simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero] <;> ring

theorem sub_one_mul_repunit_add_one {b : ℕ} (hb : 1 ≤ b) (n : ℕ) :
    (b - 1) * repunit b n + 1 = b ^ n := by
  have h := geom_sum_mul_add (b - 1) n
  rw [Nat.sub_add_cancel hb] at h
  rw [mul_comm]
  exact h

/-- `-3` is not a square in `ZMod p` when `p` is prime, `p % 3 = 2`, `p ≠ 2`. -/
theorem neg_three_not_sq {p : ℕ} (hp : p.Prime) (hp3 : p % 3 = 2)
    (hp2 : p ≠ 2) : ¬ ∃ u : ZMod p, u ^ 2 = -3 := by
  rintro ⟨u, hu⟩
  haveI : Fact p.Prime := ⟨hp⟩
  have hp3' : p ≠ 3 := by
    rintro rfl; norm_num at hp3
  -- w = (-1 + u) / 2 satisfies w^2 + w + 1 = 0, w ≠ 1, w^3 = 1.
  set w : ZMod p := (-1 + u) / 2 with hw
  have h2 : (2 : ZMod p) ≠ 0 := by
    rw [Ne, ZMod.natCast_zmod_eq_zero_iff_dvd]
    exact fun h => hp2 (Nat.le_antisymm (Nat.le_of_dvd (by norm_num) h)
      (hp.two_le.trans_eq' (by norm_num : (2:ℕ) ≤ 2) |>.le_iff_le.mp
        (by omega : 2 ≤ p) |> fun _ => by
          rcases (Nat.dvd_prime hp).mp h with h1 | h1
          · norm_num at h1
          · exact h1.symm))
  have hw2 : w ^ 2 + w + 1 = 0 := by
    rw [hw]
    field_simp
    linear_combination hu / 4
  have hw3 : w ^ 3 = 1 := by
    have : w ^ 3 - 1 = (w - 1) * (w ^ 2 + w + 1) := by ring
    rw [hw2, mul_zero] at this
    exact sub_eq_zero.mp this
  have hw1 : w ≠ 1 := by
    intro h
    rw [h] at hw2
    norm_num at hw2
    -- (3 : ZMod p) = 0 contradicts p ≠ 3
    have h3 : (3 : ZMod p) = 0 := by linear_combination hw2
    rw [ZMod.natCast_zmod_eq_zero_iff_dvd] at h3
    rcases (Nat.dvd_prime hp).mp h3 with h1 | h1
    · norm_num at h1
    · exact hp3' h1.symm
  -- order of the unit w is 3, dividing p - 1, contradicting p % 3 = 2.
  set W : (ZMod p)ˣ := ⟨w, w ^ 2, by rw [← pow_succ]; exact hw3,
    by rw [← pow_succ']; exact hw3⟩ with hW
  have hord_dvd : orderOf W ∣ 3 :=
    orderOf_dvd_of_pow_eq_one (by
      apply Units.ext
      show w ^ 3 = 1
      exact hw3)
  have hord_ne : orderOf W ≠ 1 := by
    intro h
    rw [orderOf_eq_one_iff] at h
    apply hw1
    have := congrArg Units.val h
    simpa [hW] using this
  have hord : orderOf W = 3 := by
    rcases (Nat.dvd_prime (by norm_num : Nat.Prime 3)).mp hord_dvd with h | h
    · exact absurd h hord_ne
    · exact h
  have hdvd : 3 ∣ p - 1 := by
    have h := orderOf_dvd_card (G := (ZMod p)ˣ) W
    rw [hord, ZMod.card_units p] at h
    exact h
  omega

/-- Descent core over `ℤ`: `X^2 - D Y^2 = p^(2m+1) s`, `p ∤ s`,
    `3D ≡ -4 (mod p)`, `p` prime, `p % 3 = 2`, `p ≠ 2` is impossible. -/
theorem descent_core {p : ℕ} (hp : p.Prime) (hp3 : p % 3 = 2) (hp2 : p ≠ 2)
    (D s : ℤ) (hs : ¬ (p : ℤ) ∣ s) (hD : (3 : ZMod p) * (D : ZMod p) = -4) :
    ∀ (m : ℕ) (X Y : ℤ), X ^ 2 - D * Y ^ 2 = (p : ℤ) ^ (2 * m + 1) * s → False := by
  haveI : Fact p.Prime := ⟨hp⟩
  intro m
  induction m with
  | zero =>
    intro X Y h
    -- p | X and p | Y, so p^2 | p * s, so p | s. Contradiction.
    have hXY := dvd_both hp hp3 hp2 D hD X Y (by
      have : (p : ℤ) ∣ X ^ 2 - D * Y ^ 2 := by
        rw [h]; simp
      exact this)
    obtain ⟨⟨X', rfl⟩, ⟨Y', rfl⟩⟩ := hXY
    simp only [pow_zero, Nat.reduceMul, pow_one] at h
    have hps : (p : ℤ) ∣ s := by
      have h2 : (p : ℤ) ^ 2 ∣ (p : ℤ) * s := by
        use X' ^ 2 - D * Y' ^ 2
        linear_combination h
      have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.pos.ne'
      obtain ⟨t, ht⟩ := h2
      use t
      have : (p : ℤ) * s = (p : ℤ) * ((p : ℤ) * t) := by
        rw [ht]; ring
      exact mul_left_cancel₀ hp0 this
    exact hs hps
  | succ m ih =>
    intro X Y h
    have hXY := dvd_both hp hp3 hp2 D hD X Y (by
      have : (p : ℤ) ∣ X ^ 2 - D * Y ^ 2 := by
        rw [h]
        exact Dvd.intro _ rfl
      exact this)
    obtain ⟨⟨X', rfl⟩, ⟨Y', rfl⟩⟩ := hXY
    apply ih X' Y'
    have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.pos.ne'
    have h2 : (p : ℤ) ^ 2 * (X' ^ 2 - D * Y' ^ 2)
        = (p : ℤ) ^ 2 * ((p : ℤ) ^ (2 * m + 1) * s) := by
      linear_combination h
    exact mul_left_cancel₀ (pow_ne_zero 2 hp0) h2
where
  dvd_both {p : ℕ} (hp : p.Prime) (hp3 : p % 3 = 2) (hp2 : p ≠ 2)
      (D : ℤ) (hD : (3 : ZMod p) * (D : ZMod p) = -4) (X Y : ℤ)
      (h : (p : ℤ) ∣ X ^ 2 - D * Y ^ 2) : (p : ℤ) ∣ X ∧ (p : ℤ) ∣ Y := by
    haveI : Fact p.Prime := ⟨hp⟩
    -- Reduce mod p.
    have hmod : (X : ZMod p) ^ 2 = (D : ZMod p) * (Y : ZMod p) ^ 2 := by
      have h0 : ((X ^ 2 - D * Y ^ 2 : ℤ) : ZMod p) = 0 := by
        rw [ZMod.intCast_zmod_eq_zero_iff_dvd]
        exact_mod_cast h
      push_cast at h0
      exact sub_eq_zero.mp h0
    have hd0 : (D : ZMod p) ≠ 0 := by
      intro hd
      rw [hd, mul_zero] at hD
      have h4 : (4 : ZMod p) = 0 := by linear_combination -hD
      rw [ZMod.natCast_zmod_eq_zero_iff_dvd] at h4
      have : p ∣ 4 := h4
      interval_cases p <;> norm_num at hp3 ⊢
      all_goals omega
    have hy : (Y : ZMod p) = 0 := by
      by_contra hy
      have hx : (X : ZMod p) ≠ 0 := by
        intro hx
        rw [hx] at hmod
        simp at hmod
        exact hy (pow_eq_zero_iff (by norm_num : (2:ℕ) ≠ 0) |>.mp
          ((mul_eq_zero.mp hmod.symm).resolve_left hd0))
      -- u = 2Y/X has u^2 = -3.
      apply neg_three_not_sq hp hp3 hp2
      refine ⟨2 * (Y : ZMod p) / (X : ZMod p), ?_⟩
      field_simp
      -- goal: 4 Y^2 = -3 X^2 given X^2 = D Y^2 and 3D = -4
      have h3 : (3 : ZMod p) * (X : ZMod p) ^ 2 = -4 * (Y : ZMod p) ^ 2 := by
        rw [hmod]; linear_combination (Y : ZMod p) ^ 2 * hD
      linear_combination -h3
    have hx : (X : ZMod p) = 0 := by
      rw [hy] at hmod
      simp at hmod
      exact pow_eq_zero_iff (by norm_num : (2:ℕ) ≠ 0) |>.mp hmod
    constructor
    · rw [← ZMod.intCast_zmod_eq_zero_iff_dvd] at hx
      exact_mod_cast hx
    · rw [← ZMod.intCast_zmod_eq_zero_iff_dvd] at hy
      exact_mod_cast hy

/-- Headline: bad prime with odd valuation in `3a+1` excludes H2 at base `a`. -/
theorem no_h2_bad_prime {a b k p m s : ℕ} (ha : 2 ≤ a) (hk : 1 ≤ k)
    (hp : p.Prime) (hp3 : p % 3 = 2) (hp2 : p ≠ 2)
    (hval : 3 * a + 1 = p ^ (2 * m + 1) * s) (hs : ¬ p ∣ s) :
    repunit a (2 * k) ≠ repunit b 3 := by
  intro h
  -- Pell form over ℤ: (2a^k)^2 - (a-1)(2b+1)^2 = 3a+1.
  have hgeom := sub_one_mul_repunit_add_one (by omega : 1 ≤ a) (2 * k)
  rw [h, repunit_three] at hgeom
  have hpell : (2 * (a : ℤ) ^ k) ^ 2 - ((a : ℤ) - 1) * (2 * (b : ℤ) + 1) ^ 2
      = 3 * (a : ℤ) + 1 := by
    have hZ : ((a - 1 : ℕ) : ℤ) * ((b : ℤ) ^ 2 + b + 1) + 1 = (a : ℤ) ^ (2 * k) := by
      have := congrArg (fun n : ℕ => (n : ℤ)) hgeom
      push_cast at this
      rw [Nat.cast_sub (by omega : 1 ≤ a)] at this
      push_cast at this
      linarith [this]
    have hpow : (a : ℤ) ^ (2 * k) = ((a : ℤ) ^ k) ^ 2 := by
      rw [← pow_mul]; ring_nf
    nlinarith [hZ, hpow]
  -- 3D = 3a-3 ≡ -4 mod p since 3a+1 ≡ 0 mod p.
  have hpa : p ∣ 3 * a + 1 := by
    rw [hval]
    exact Dvd.intro _ rfl
  have hD : (3 : ZMod p) * (((a : ℤ) - 1 : ℤ) : ZMod p) = -4 := by
    have h0 : ((3 * a + 1 : ℕ) : ZMod p) = 0 := by
      rw [ZMod.natCast_zmod_eq_zero_iff_dvd]
      exact hpa
    push_cast at h0
    push_cast
    linear_combination h0
  have hsZ : ¬ (p : ℤ) ∣ (s : ℤ) := by
    intro hd
    apply hs
    exact_mod_cast hd
  apply descent_core hp hp3 hp2 ((a : ℤ) - 1) (s : ℤ) hsZ hD m
    (2 * (a : ℤ) ^ k) (2 * (b : ℤ) + 1)
  rw [hpell]
  have hvalZ : (3 : ℤ) * a + 1 = (p : ℤ) ^ (2 * m + 1) * s := by
    have := congrArg (fun n : ℕ => (n : ℤ)) hval
    push_cast at this
    linarith [this]
  exact hvalZ

#print axioms no_h2_bad_prime
#print axioms descent_core
#print axioms neg_three_not_sq

end GoormaghtighBadPrime
