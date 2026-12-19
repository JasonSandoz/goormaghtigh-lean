import Mathlib.Algebra.Order.GroupWithZero.Basic
import Mathlib.Algebra.Order.Ring.Unbundled.Basic
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Data.Int.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Convert
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Push
import Mathlib.Tactic.Ring

/- Gap-two even-even exclusion (Round 8).
   For odd smaller base y = 2t+1 (t >= 1), larger base x = y+2 = 2t+3,
   and even lengths 2a, 2b (a,b >= 1), R_{2a}(x) != R_{2b}(y).
   Equality would give the Pell-type equation tU^2 - (t+1)V^2 = -1
   for U = x^a, V = y^b.  The descent
     (U,V) |-> ((2t+1)U - 2(t+1)V, (2t+1)V - 2tU)
   preserves the equation, lowers V while V > 1, and swaps which
   coordinate is divisible by y = 2t+1.  Initially exactly V is
   divisible by y; at V = 1 neither coordinate is.  Contradiction.
   Odd-odd gap-two is NOT attempted here (needs Lucas LTE). -/

namespace GoormaghtighGapTwo

def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

theorem sub_one_mul_repunit_add_one {b : ℕ} (hb : 1 ≤ b) (n : ℕ) :
    (b - 1) * repunit b n + 1 = b ^ n := by
  have h := geom_sum_mul_add (b - 1) n
  rw [Nat.sub_add_cancel hb] at h
  rw [mul_comm]
  exact h

/-- No positive solution of `tU^2 - (t+1)V^2 = -1` (t >= 1) has exactly
    one coordinate divisible by `2t+1`.  Strong induction on V via descent. -/
theorem pell_no_exactly_one_dvd {t : ℤ} (ht : 1 ≤ t) :
    ∀ U V : ℤ, 1 ≤ U → 1 ≤ V → t * U ^ 2 - (t + 1) * V ^ 2 = -1 →
      ((2 * t + 1 ∣ U ∧ ¬ 2 * t + 1 ∣ V) ∨
        (¬ 2 * t + 1 ∣ U ∧ 2 * t + 1 ∣ V)) → False := by
  have key : ∀ n : ℕ, ∀ U V : ℤ, V = n + 1 → 1 ≤ U → 1 ≤ V →
      t * U ^ 2 - (t + 1) * V ^ 2 = -1 →
      ((2 * t + 1 ∣ U ∧ ¬ 2 * t + 1 ∣ V) ∨
        (¬ 2 * t + 1 ∣ U ∧ 2 * t + 1 ∣ V)) → False := by
    intro n
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      intro U V hVn hU hV h hdiv
      by_cases hV1 : V = 1
      · -- Base: U = 1, and 2t+1 >= 3 divides neither coordinate.
        subst hV1
        have hU2 : U ^ 2 = 1 := by
          have hfact : t * (U ^ 2 - 1) = 0 := by linarith
          rcases mul_eq_zero.mp hfact with ht0 | h1
          · linarith
          · linarith
        have hU1 : U = 1 := by nlinarith [hU, hU2, sq_nonneg (U - 1)]
        subst hU1
        have hndvd : ¬ (2 * t + 1 ∣ (1 : ℤ)) := by
          intro hd
          have hle := Int.le_of_dvd (by norm_num) hd
          linarith
        rcases hdiv with ⟨h1, -⟩ | ⟨-, h2⟩
        · exact hndvd h1
        · exact hndvd h2
      · have hV2 : 2 ≤ V := by omega
        -- U > V.
        have hUV : V < U := by
          by_contra hle
          push Not at hle
          have hsq : U ^ 2 ≤ V ^ 2 := pow_le_pow_left₀ (by linarith) hle 2
          nlinarith [h, ht, hV2, hsq, sq_nonneg V]
        -- Descent coordinates.
        set U' : ℤ := (2 * t + 1) * U - 2 * (t + 1) * V with hU'def
        set V' : ℤ := (2 * t + 1) * V - 2 * t * U with hV'def
        have hV'lt : V' < V := by rw [hV'def]; nlinarith [hUV, ht]
        have hV'pos : 0 < V' := by
          have hprod : V' * ((2 * t + 1) * V + 2 * t * U) = V ^ 2 + 4 * t := by
            rw [hV'def]
            linear_combination -4 * t * h
          have hsum : 0 < (2 * t + 1) * V + 2 * t * U := by nlinarith [ht, hU, hV]
          by_contra hle
          push Not at hle
          have hnonpos : V' * ((2 * t + 1) * V + 2 * t * U) ≤ 0 :=
            mul_nonpos_of_nonpos_of_nonneg hle hsum.le
          nlinarith [hprod, hnonpos, ht, sq_nonneg V]
        have hU'pos : 0 < U' := by
          by_contra hle
          push Not at hle
          -- Δ = -U' >= 0.
          set Δ : ℤ := 2 * (t + 1) * V - (2 * t + 1) * U with hΔdef
          have hΔ : 0 ≤ Δ := by rw [hΔdef]; rw [hU'def] at hle; linarith
          have hident : Δ * (2 * (t + 1) * V + (2 * t + 1) * U)
              = 4 * (t + 1) - U ^ 2 := by
            rw [hΔdef]
            linear_combination -4 * (t + 1) * h
          have hsum : 0 < 2 * (t + 1) * V + (2 * t + 1) * U := by nlinarith [ht, hU, hV]
          rcases eq_or_lt_of_le hΔ with hΔ0 | hΔpos
          · -- Δ = 0 gives U^2 = 4(t+1), then (t+1) ∣ 1, impossible.
            have hU2 : U ^ 2 = 4 * (t + 1) := by
              have := hident
              rw [← hΔ0] at this
              simp at this
              linarith
            have hdvd : (t + 1) ∣ (1 : ℤ) := by
              refine ⟨V ^ 2 - 4 * t, ?_⟩
              linear_combination h - t * hU2
            have hle := Int.le_of_dvd (by norm_num) hdvd
            linarith
          · -- Δ >= 1: product too large.
            have hΔ1 : 1 ≤ Δ := hΔpos
            have hge : 2 * (t + 1) * V + (2 * t + 1) * U
                ≤ Δ * (2 * (t + 1) * V + (2 * t + 1) * U) :=
              le_mul_of_one_le_left hsum.le hΔ1
            nlinarith [hident, hge, ht, hV2, hU, sq_nonneg U]
        have heq' : t * U' ^ 2 - (t + 1) * V' ^ 2 = -1 := by
          rw [hU'def, hV'def]
          linear_combination h
        -- Divisibility by 2t+1 swaps coordinates.
        have hdvdU' : (2 * t + 1 ∣ U') ↔ (2 * t + 1 ∣ V) := by
          constructor
          · intro hd
            obtain ⟨c, hc⟩ := hd
            refine ⟨U - c - V, ?_⟩
            rw [hU'def] at hc
            linear_combination -hc
          · intro hd
            obtain ⟨c, hc⟩ := hd
            refine ⟨U - V - c, ?_⟩
            rw [hU'def]
            linarith
        have hdvdV' : (2 * t + 1 ∣ V') ↔ (2 * t + 1 ∣ U) := by
          constructor
          · intro hd
            obtain ⟨c, hc⟩ := hd
            refine ⟨c - V + U, ?_⟩
            rw [hV'def] at hc
            linarith
          · intro hd
            obtain ⟨c, hc⟩ := hd
            refine ⟨V - U + c, ?_⟩
            rw [hV'def]
            linarith
        have hdiv' : (2 * t + 1 ∣ U' ∧ ¬ 2 * t + 1 ∣ V') ∨
            (¬ 2 * t + 1 ∣ U' ∧ 2 * t + 1 ∣ V') := by
          rcases hdiv with ⟨h1, h2⟩ | ⟨h1, h2⟩
          · exact Or.inr ⟨fun hd => h2 (hdvdU'.mp hd), hdvdV'.mpr h1⟩
          · exact Or.inl ⟨hdvdU'.mpr h2, fun hd => h1 (hdvdV'.mp hd)⟩
        -- Apply induction hypothesis at V' < V.
        have hn' : V'.toNat - 1 < n := by
          have h1 : V'.toNat < V.toNat := by omega
          have h2 : V.toNat = n + 1 := by
            rw [hVn]
            simp
          omega
        exact ih (V'.toNat - 1) hn' U' V' (by
          have h1 : (1 : ℤ) ≤ V' := hV'pos
          have h2 : V' = (V'.toNat : ℤ) := (Int.toNat_of_nonneg hV'pos.le).symm
          omega) hU'pos hV'pos heq' hdiv'
  intro U V hU hV h hdiv
  exact key (V.toNat - 1) U V (by
    have h2 : V = (V.toNat : ℤ) := (Int.toNat_of_nonneg (by linarith)).symm
    omega) hU hV h hdiv

/-- **Gap-two even-even exclusion**: for odd smaller base `y = 2t+1`
    (`t >= 1`), larger base `x = y + 2`, and even lengths `2a, 2b`
    (`a, b >= 1`), `R_{2a}(x) != R_{2b}(y)`. -/
theorem gap_two_even_even {t a b : ℕ} (ht : 1 ≤ t) (ha : 1 ≤ a) (hb : 1 ≤ b) :
    repunit (2 * t + 3) (2 * a) ≠ repunit (2 * t + 1) (2 * b) := by
  intro h
  -- Geometric identities in ℕ, then cast to ℤ.
  have hxgeom : (2 * t + 2) * repunit (2 * t + 3) (2 * a) + 1
      = (2 * t + 3) ^ (2 * a) := by
    have h1 := sub_one_mul_repunit_add_one (b := 2 * t + 3) (by omega) (2 * a)
    have h2 : 2 * t + 3 - 1 = 2 * t + 2 := by omega
    rwa [h2] at h1
  have hygeom : (2 * t) * repunit (2 * t + 1) (2 * b) + 1
      = (2 * t + 1) ^ (2 * b) := by
    have h1 := sub_one_mul_repunit_add_one (b := 2 * t + 1) (by omega) (2 * b)
    have h2 : 2 * t + 1 - 1 = 2 * t := by omega
    rwa [h2] at h1
  -- Pell equation for U = (2t+3)^a, V = (2t+1)^b over ℤ.
  have htZ : (1 : ℤ) ≤ t := by exact_mod_cast ht
  have hUpos : (1 : ℤ) ≤ (2 * (t : ℤ) + 3) ^ a := by
    apply one_le_pow₀
    linarith
  have hVpos : (1 : ℤ) ≤ (2 * (t : ℤ) + 1) ^ b := by
    apply one_le_pow₀
    linarith
  have hpell : (t : ℤ) * ((2 * (t : ℤ) + 3) ^ a) ^ 2
      - ((t : ℤ) + 1) * ((2 * (t : ℤ) + 1) ^ b) ^ 2 = -1 := by
    have hxZ : (2 * (t : ℤ) + 2) * (repunit (2 * t + 3) (2 * a) : ℤ) + 1
        = ((2 * (t : ℤ) + 3) ^ a) ^ 2 := by
      have hcast := congrArg (fun m : ℕ => (m : ℤ)) hxgeom
      push_cast at hcast
      have epow : (2 * (t : ℤ) + 3) ^ (2 * a) = ((2 * (t : ℤ) + 3) ^ a) ^ 2 := by
        rw [← pow_mul]
        congr 1
        ring
      rw [epow] at hcast
      convert hcast using 1
    have hyZ : (2 * (t : ℤ)) * (repunit (2 * t + 1) (2 * b) : ℤ) + 1
        = ((2 * (t : ℤ) + 1) ^ b) ^ 2 := by
      have hcast := congrArg (fun m : ℕ => (m : ℤ)) hygeom
      push_cast at hcast
      have epow : (2 * (t : ℤ) + 1) ^ (2 * b) = ((2 * (t : ℤ) + 1) ^ b) ^ 2 := by
        rw [← pow_mul]
        congr 1
        ring
      rw [epow] at hcast
      convert hcast using 1
    have hRZ : (repunit (2 * t + 3) (2 * a) : ℤ)
        = (repunit (2 * t + 1) (2 * b) : ℤ) := by exact_mod_cast h
    linear_combination -(t : ℤ) * hxZ + ((t : ℤ) + 1) * hyZ
      + 2 * (t : ℤ) * ((t : ℤ) + 1) * hRZ
  -- Exactly one coordinate divisible by 2t+1: V yes, U no.
  have hdvdV : (2 * (t : ℤ) + 1) ∣ ((2 * (t : ℤ) + 1) ^ b) := by
    obtain ⟨b', rfl⟩ : ∃ b', b = b' + 1 := ⟨b - 1, by omega⟩
    rw [pow_succ]
    exact ⟨(2 * (t : ℤ) + 1) ^ b', by ring⟩
  have hndvdU : ¬ (2 * (t : ℤ) + 1) ∣ ((2 * (t : ℤ) + 3) ^ a) := by
    intro hd
    -- Descend to ℕ: 2t+1 ∣ (2t+3)^a, but gcd(2t+1, 2t+3) = 1.
    have hdN : (2 * t + 1) ∣ (2 * t + 3) ^ a := by
      have e1 : ((2 * t + 1 : ℕ) : ℤ) = 2 * (t : ℤ) + 1 := by push_cast; ring
      have e2 : ((2 * (t : ℤ) + 3) ^ a) = (((2 * t + 3) ^ a : ℕ) : ℤ) := by
        push_cast
        ring
      rw [← e1, e2] at hd
      exact_mod_cast hd
    have hcop : Nat.Coprime (2 * t + 1) (2 * t + 3) := by
      have e : 2 * t + 3 = (2 * t + 1) + 2 := by ring
      rw [e, Nat.coprime_self_add_right]
      exact Nat.coprime_two_right.mpr ⟨t, by ring⟩
    have hcopPow : Nat.Coprime (2 * t + 1) ((2 * t + 3) ^ a) :=
      hcop.pow_right a
    have h1 : 2 * t + 1 = 1 :=
      Nat.eq_one_of_dvd_coprimes hcopPow (dvd_refl _) hdN
    omega
  exact pell_no_exactly_one_dvd htZ _ _ hUpos hVpos hpell (Or.inr ⟨hndvdU, hdvdV⟩)

#print axioms pell_no_exactly_one_dvd
#print axioms gap_two_even_even

end GoormaghtighGapTwo
