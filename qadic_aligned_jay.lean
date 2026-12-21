import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Lemmas
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.RingTheory.Coprime.Basic
import small_bases_3_4_7
import quad_ideal_bridge
import hensel_split

/-!
# Generic q-adic kill for aligned H1 solutions & prime-power closure

Zero `sorry`, zero `nlinarith`, zero `padicValNat`, standard axioms only.

Proves:
  1. Binomial-transform identity `seqC a k = ∑ j, C(k, j) * seqU a j`,
     with `(a - 1) ^ ((j + 1) / 2) ∣ seqU a j` for all `j ≥ 1`.
  2. `seqC_ne_pm_one_of_qadic`: kills `seqC a k = ±1` (`k ≥ 2`) whenever
     `q ≥ 5` divides `a - 1`, or `9 ∣ a - 1`, or `4 ∣ a - 1`.
  3. `seqC_ne_pm_one_all` & `aligned_impossible`: combines (2) with
     `small_bases_3_4_7.lean` (`a ∈ {3, 4, 7}`) to kill ALL aligned H1
     solutions for ALL `a ≥ 3` and `k ≥ 2` (`M = 2k + 1 ≥ 5`).
  4. `prime_power_impossible`: unconditionally closes EVERY prime-power
     base `a = p^e ≥ 3` for all odd `M ≥ 5`.
  5. `six_impossible`: end-to-end closure of composite base `a = 6` (`M ≥ 5`).
-/

namespace GoormaghtighQAdic

open GoormaghtighSmallBases
open GoormaghtighQuadBridge
open GoormaghtighHensel

/-! ## 1. Auxiliary sequence `seqU` and binomial-transform identity -/

/-- Auxiliary sequence `u_j = (γ₁ · (ᾱ_a - 1)^j).y`:
    `u_0 = 1`, `u_1 = 0`, `u_{j+2} = (a - 1) u_{j+1} - (a - 1) a u_j`. -/
def seqU (a : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => 0
  | j + 2 => (a - 1) * seqU a (j + 1) - (a - 1) * a * seqU a j

@[simp] theorem seqU_zero (a : ℤ) : seqU a 0 = 1 := rfl
@[simp] theorem seqU_one (a : ℤ) : seqU a 1 = 0 := rfl
theorem seqU_succ_succ (a : ℤ) (j : ℕ) :
    seqU a (j + 2) = (a - 1) * seqU a (j + 1) - (a - 1) * a * seqU a j := rfl

theorem seqU_two (a : ℤ) : seqU a 2 = -(a - 1) * a := by
  change (a - 1) * seqU a 1 - (a - 1) * a * seqU a 0 = -(a - 1) * a
  simp only [seqU_zero, seqU_one]; ring

/-- Divisibility growth: `(a - 1) ^ ⌈j / 2⌉ ∣ seqU a j` for all `j ≥ 1`. -/
theorem seqU_dvd (a : ℤ) : ∀ j : ℕ, 1 ≤ j → (a - 1) ^ ((j + 1) / 2) ∣ seqU a j := by
  intro j
  induction j using Nat.strong_induction_on with
  | h j ih =>
    intro hj
    rcases j with _ | _ | _ | m
    · omega
    · rw [seqU_one]; exact dvd_zero _
    · rw [seqU_two]
      exact ⟨-a, by norm_num; ring⟩
    · rw [seqU_succ_succ]
      have h1 : (a - 1) ^ ((m + 3) / 2) ∣ seqU a (m + 2) := ih (m + 2) (by omega) (by omega)
      have h2 : (a - 1) ^ ((m + 2) / 2) ∣ seqU a (m + 1) := ih (m + 1) (by omega) (by omega)
      have hexp : (m + 4) / 2 = (m + 2) / 2 + 1 := by omega
      rw [hexp, pow_succ, mul_comm ((a - 1) ^ ((m + 2) / 2)) (a - 1)]
      apply dvd_sub
      · exact mul_dvd_mul_left (a - 1) (dvd_trans (pow_dvd_pow (a - 1) (by omega)) h1)
      · rw [mul_assoc]
        exact mul_dvd_mul_left (a - 1) (dvd_mul_of_dvd_right h2 a)

def binomTransform (f : ℕ → ℤ) (k : ℕ) : ℤ :=
  ∑ j ∈ Finset.range (k + 1), (Nat.choose k j : ℤ) * f j

theorem binomTransform_succ (f : ℕ → ℤ) (k : ℕ) :
    binomTransform f (k + 1) = binomTransform (fun j => f j + f (j + 1)) k := by
  unfold binomTransform
  rw [Finset.sum_range_succ']
  have hstep : ∑ j ∈ Finset.range (k + 1), (Nat.choose (k + 1) (j + 1) : ℤ) * f (j + 1)
      = (∑ j ∈ Finset.range (k + 1), (Nat.choose k j : ℤ) * f (j + 1))
      + (∑ j ∈ Finset.range (k + 1), (Nat.choose k (j + 1) : ℤ) * f (j + 1)) := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro j _
    rw [Nat.choose_succ_succ]
    push_cast; ring
  have hshift : (∑ j ∈ Finset.range (k + 1), (Nat.choose k (j + 1) : ℤ) * f (j + 1))
      + (Nat.choose (k + 1) 0 : ℤ) * f 0
      = ∑ j ∈ Finset.range (k + 1), (Nat.choose k j : ℤ) * f j := by
    have h0 : (Nat.choose (k + 1) 0 : ℤ) = (Nat.choose k 0 : ℤ) := by
      simp only [Nat.choose_zero_right]
    rw [h0, ← Finset.sum_range_succ' (fun j => (Nat.choose k j : ℤ) * f j) (k + 1),
        Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (Nat.lt_succ_self k)]
    simp only [Nat.cast_zero, zero_mul, add_zero]
  rw [hstep, add_assoc, hshift, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem seqC_eq_binomTransform (a : ℤ) (k : ℕ) :
    seqC a k = binomTransform (seqU a) k := by
  symm
  refine eq_seqC ?_ ?_ ?_ k
  · simp only [binomTransform, Nat.zero_add, Finset.sum_range_one, Nat.choose_self,
      Nat.cast_one, one_mul, seqU_zero]
  · rw [binomTransform_succ]
    simp only [binomTransform, Nat.zero_add, Finset.sum_range_one, Nat.choose_self,
      Nat.cast_one, one_mul, seqU_zero, seqU_one, add_zero]
  · intro n
    have h1 := binomTransform_succ (seqU a) n
    have h2 := (binomTransform_succ (seqU a) (n + 1)).trans
      (binomTransform_succ (fun j => seqU a j + seqU a (j + 1)) n)
    rw [h2, h1]
    unfold binomTransform
    have hzero :
        (∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ)
            * ((seqU a j + seqU a (j + 1)) + (seqU a (j + 1) + seqU a (j + 2))))
        - (a + 1) * (∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ)
            * (seqU a j + seqU a (j + 1)))
        + a ^ 2 * (∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ) * seqU a j) = 0 := by
      rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
      apply Finset.sum_eq_zero
      intro j _
      rw [seqU_succ_succ]
      ring
    linarith

theorem seqC_add_two_split (a : ℤ) (m : ℕ) :
    seqC a (m + 2) = 1 - (Nat.choose (m + 2) 2 : ℤ) * (a - 1) * a
      + ∑ i ∈ Finset.range m, (Nat.choose (m + 2) (i + 3) : ℤ) * seqU a (i + 3) := by
  rw [seqC_eq_binomTransform, binomTransform]
  rw [Finset.sum_range_succ', Finset.sum_range_succ', Finset.sum_range_succ']
  simp only [Nat.zero_add, Nat.choose_zero_right, Nat.cast_one, one_mul, seqU_zero,
    seqU_one, mul_zero]
  have h2 := seqU_two a
  linear_combination (Nat.choose (m + 2) 2 : ℤ) * h2

/-! ## 2. Elementary binomial and prime-power arithmetic (zero `padicValNat`) -/

private theorem two_mul_choose_two : ∀ m : ℕ, 2 * Nat.choose (m + 2) 2 = (m + 2) * (m + 1)
  | 0 => by decide
  | m + 1 => by
    rw [Nat.choose_succ_succ, Nat.choose_one_right, Nat.mul_add, two_mul_choose_two m]
    ring

private theorem succ_mul_choose_eq_self :
    ∀ n r : ℕ, (n + 1) * Nat.choose n r = Nat.choose (n + 1) (r + 1) * (r + 1)
  | 0, 0 => by decide
  | 0, r + 1 => by
    rw [Nat.choose_eq_zero_of_lt (show 0 < r + 1 by omega)]
    simp only [Nat.zero_add, Nat.choose_eq_zero_of_lt (show 1 < r + 1 + 1 by omega),
      zero_mul, mul_zero]
  | n + 1, 0 => by
    simp only [Nat.choose_zero_right, Nat.zero_add, Nat.choose_one_right, mul_one]
  | n + 1, r + 1 => by
    have ih1 := succ_mul_choose_eq_self n r
    have ih2 := succ_mul_choose_eq_self n (r + 1)
    have hsplit : Nat.choose (n + 2) (r + 2)
        = Nat.choose (n + 1) (r + 1) + Nat.choose (n + 1) (r + 2) := Nat.choose_succ_succ _ _
    have hbase : Nat.choose (n + 1) (r + 1)
        = Nat.choose n r + Nat.choose n (r + 1) := Nat.choose_succ_succ _ _
    calc (n + 2) * Nat.choose (n + 1) (r + 1)
        = (n + 1) * Nat.choose n r + (n + 1) * Nat.choose n (r + 1)
          + Nat.choose (n + 1) (r + 1) := by rw [hbase]; ring
      _ = Nat.choose (n + 1) (r + 1) * (r + 1) + Nat.choose (n + 1) (r + 2) * (r + 2)
          + Nat.choose (n + 1) (r + 1) := by rw [ih1, ih2]
      _ = (Nat.choose (n + 1) (r + 1) + Nat.choose (n + 1) (r + 2)) * (r + 2) := by ring
      _ = Nat.choose (n + 2) (r + 2) * (r + 2) := by rw [← hsplit]

private theorem choose_mul_pair (m r : ℕ) :
    (r + 2) * (r + 1) * Nat.choose (m + 2) (r + 2)
      = (m + 2) * (m + 1) * Nat.choose m r := by
  have h1 := succ_mul_choose_eq_self (m + 1) (r + 1)
  have h2 := succ_mul_choose_eq_self m r
  calc (r + 2) * (r + 1) * Nat.choose (m + 2) (r + 2)
      = (Nat.choose (m + 2) (r + 2) * (r + 2)) * (r + 1) := by ring
    _ = ((m + 2) * Nat.choose (m + 1) (r + 1)) * (r + 1) := by rw [← h1]
    _ = (m + 2) * (Nat.choose (m + 1) (r + 1) * (r + 1)) := by ring
    _ = (m + 2) * ((m + 1) * Nat.choose m r) := by rw [← h2]
    _ = (m + 2) * (m + 1) * Nat.choose m r := by ring

theorem exists_prime_pow_mul_not_dvd {p : ℕ} (hp : Nat.Prime p) :
    ∀ n : ℕ, 0 < n → ∃ f m : ℕ, n = p ^ f * m ∧ ¬ (p ∣ m) := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    by_cases hdiv : p ∣ n
    · obtain ⟨n', rfl⟩ := hdiv
      have hn' : 0 < n' := by
        rcases Nat.eq_zero_or_pos n' with rfl | hpos
        · omega
        · exact hpos
      have hlt : n' < p * n' := by
        calc n' = 1 * n' := (Nat.one_mul n').symm
          _ < p * n' := Nat.mul_lt_mul_of_pos_right hp.one_lt hn'
      obtain ⟨f, m, hfm, hndvd⟩ := ih n' hlt hn'
      refine ⟨f + 1, m, ?_, hndvd⟩
      rw [hfm, pow_succ]; ring
    · exact ⟨0, n, by rw [pow_zero, Nat.one_mul], hdiv⟩

theorem le_of_pow_dvd_pow_mul_not_dvd {p e f m : ℕ} (hp : Nat.Prime p)
    (hndvd : ¬ (p ∣ m)) (hdvd : p ^ e ∣ p ^ f * m) : e ≤ f := by
  by_contra hlt
  have hfe : f + 1 ≤ e := by omega
  have h1 : p ^ (f + 1) ∣ p ^ f * m := dvd_trans (pow_dvd_pow p hfe) hdvd
  rw [pow_succ] at h1
  obtain ⟨k, hk⟩ := h1
  have hm : m = p * k := Nat.eq_of_mul_eq_mul_left (pow_pos hp.pos f)
    (calc p ^ f * m = p ^ f * p * k := hk
      _ = p ^ f * (p * k) := by ring)
  exact hndvd ⟨k, hm⟩

private theorem pow_dvd_consec_le {p r j : ℕ} (hp : Nat.Prime p) (hj : 3 ≤ j)
    (hdvd : p ^ r ∣ j * (j - 1)) : p ^ r ≤ j := by
  by_cases hqj : p ∣ j
  · have hndvd : ¬ (p ∣ j - 1) := by
      intro hqj1
      obtain ⟨u, hu⟩ := hqj
      obtain ⟨v, hv⟩ := hqj1
      have h1 : p ∣ 1 := ⟨u - v, by
        have huv : p * u - p * v = 1 := by omega
        rw [← Nat.mul_sub_left_distrib] at huv
        exact huv.symm⟩
      have := Nat.le_of_dvd (by omega) h1
      have := hp.two_le
      omega
    have hcop : Nat.Coprime (p ^ r) (j - 1) := (hp.coprime_iff_not_dvd.mpr hndvd).pow_left r
    exact Nat.le_of_dvd (by omega) (hcop.dvd_of_dvd_mul_right hdvd)
  · have hcop : Nat.Coprime (p ^ r) j := (hp.coprime_iff_not_dvd.mpr hqj).pow_left r
    have hle : p ^ r ≤ j - 1 := Nat.le_of_dvd (by omega) (hcop.dvd_of_dvd_mul_left hdvd)
    omega

private theorem five_pow_ge : ∀ r : ℕ, 1 ≤ r → 2 * r + 3 ≤ 5 ^ r
  | 0, hr => by omega
  | 1, _ => by norm_num
  | r + 2, _ => by
    have ih := five_pow_ge (r + 1) (by omega)
    rw [pow_succ]; omega

private theorem three_pow_ge : ∀ r : ℕ, 2 ≤ r → r + 3 ≤ 3 ^ r
  | 0, hr => by omega
  | 1, hr => by omega
  | 2, _ => by norm_num
  | r + 3, _ => by
    have ih := three_pow_ge (r + 2) (by omega)
    rw [pow_succ]; omega

private theorem two_pow_ge : ∀ r : ℕ, 3 ≤ r → r + 2 ≤ 2 ^ r
  | 0, hr => by omega
  | 1, hr => by omega
  | 2, hr => by omega
  | 3, _ => by norm_num
  | r + 4, _ => by
    have ih := two_pow_ge (r + 3) (by omega)
    rw [pow_succ]; omega

private theorem exp_bound_qadic {q f r j : ℕ} (hq : Nat.Prime q) (hj : 3 ≤ j)
    (hcase : (5 ≤ q ∧ 1 ≤ f) ∨ (q = 3 ∧ 2 ≤ f) ∨ (q = 2 ∧ 2 ≤ f))
    (hr : q ^ r ∣ j * (j - 1)) :
    r + 1 ≤ (if q = 2 then 1 else 0) + f * ((j + 1) / 2 - 1) := by
  have hle_j : q ^ r ≤ j := pow_dvd_consec_le hq hj hr
  have hhalf : 1 ≤ (j + 1) / 2 - 1 := by omega
  rcases hcase with ⟨hq5, hf1⟩ | ⟨rfl, hf2⟩ | ⟨rfl, hf2⟩
  · have hqne2 : ¬ (q = 2) := by omega
    rw [if_neg hqne2, Nat.zero_add]
    have hstep : r + 1 ≤ (j + 1) / 2 - 1 := by
      rcases Nat.eq_zero_or_pos r with rfl | hr1
      · omega
      · have h5r : 5 ^ r ≤ q ^ r := Nat.pow_le_pow_left hq5 r
        have h5 : 2 * r + 3 ≤ 5 ^ r := five_pow_ge r hr1
        omega
    exact le_trans hstep (Nat.le_mul_of_pos_left _ hf1)
  · rw [if_neg (by norm_num), Nat.zero_add]
    have hstep : r + 1 ≤ 2 * ((j + 1) / 2 - 1) := by
      by_cases hr2 : 2 ≤ r
      · have h3 := three_pow_ge r hr2
        omega
      · omega
    exact le_trans hstep (Nat.mul_le_mul_right _ hf2)
  · rw [if_pos rfl]
    have hstep : r ≤ 2 * ((j + 1) / 2 - 1) := by
      by_cases hr3 : 3 ≤ r
      · have h2 := two_pow_ge r hr3
        omega
      · omega
    have hmul : 2 * ((j + 1) / 2 - 1) ≤ f * ((j + 1) / 2 - 1) :=
      Nat.mul_le_mul_right _ hf2
    omega

/-! ## 3. Generic q-adic kill for `seqC a k` -/

/-- `(a - 1) ∣ seqC a k - 1`, immediately killing `seqC a k = -1` for all `a ≥ 4`. -/
theorem seqC_ne_neg_one_of_four_le {a : ℕ} (ha : 4 ≤ a) (k : ℕ) :
    seqC (a : ℤ) k ≠ -1 := by
  intro hm1
  have hdvd : ((a : ℤ) - 1) ∣ seqC (a : ℤ) k - 1 := by
    rw [seqC_eq_binomTransform, binomTransform, Finset.sum_range_succ']
    simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, seqU_zero, add_sub_cancel_right]
    apply Finset.dvd_sum
    intro j _
    have h1 := seqU_dvd (a : ℤ) (j + 1) (by omega)
    have h2 : ((a : ℤ) - 1) ∣ ((a : ℤ) - 1) ^ ((j + 1 + 1) / 2) :=
      dvd_pow_self _ (by omega)
    exact dvd_mul_of_dvd_right (dvd_trans h2 h1) _
  rw [hm1] at hdvd
  have hdvd2 : ((a : ℤ) - 1) ∣ 2 := by
    have hneg : ((a : ℤ) - 1) ∣ -2 := by simpa using hdvd
    exact dvd_neg.mp hneg
  have hle := Int.le_of_dvd (by omega : (0 : ℤ) < 2) hdvd2
  omega

/-- Generic `q`-adic kill for `seqC a k = 1` (`k ≥ 2`) under any of:
    `(q ≥ 5, q ∣ a - 1)`, `(q = 3, 9 ∣ a - 1)`, or `(q = 2, 4 ∣ a - 1)`. -/
theorem seqC_ne_one_of_qadic {a k q e : ℕ} (ha : 4 ≤ a) (hk : 2 ≤ k)
    (hq : Nat.Prime q) (hcase : (5 ≤ q ∧ e = 1) ∨ (q = 3 ∧ e = 2) ∨ (q = 2 ∧ e = 2))
    (hqe : q ^ e ∣ a - 1) :
    seqC (a : ℤ) k ≠ 1 := by
  intro hk1
  set m := k - 2
  have hkm : k = m + 2 := by omega
  rw [hkm] at hk1
  -- Extract exact q-parts of (a - 1) and (m + 2) * (m + 1).
  obtain ⟨f, d', hd_eq, hndvd_d'⟩ := exists_prime_pow_mul_not_dvd hq (a - 1) (by omega)
  have hef : e ≤ f := le_of_pow_dvd_pow_mul_not_dvd hq hndvd_d' (hd_eq ▸ hqe)
  have hcase_f : (5 ≤ q ∧ 1 ≤ f) ∨ (q = 3 ∧ 2 ≤ f) ∨ (q = 2 ∧ 2 ≤ f) := by
    rcases hcase with ⟨h1, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact Or.inl ⟨h1, by omega⟩
    · exact Or.inr (Or.inl ⟨rfl, by omega⟩)
    · exact Or.inr (Or.inr ⟨rfl, by omega⟩)
  obtain ⟨t, w, hw_eq, hndvd_w⟩ :=
    exists_prime_pow_mul_not_dvd hq ((m + 2) * (m + 1)) (Nat.mul_pos (by omega) (by omega))
  have hq0 : (q : ℤ) ≠ 0 := by exact_mod_cast hq.ne_zero
  have hdZ : (a : ℤ) - 1 = (q : ℤ) ^ f * (d' : ℤ) := by
    have hnat : (a - 1 : ℕ) = q ^ f * d' := hd_eq
    have hcast : ((a - 1 : ℕ) : ℤ) = ((q ^ f * d' : ℕ) : ℤ) := congrArg Nat.cast hnat
    push_cast [Nat.cast_sub (by omega : 1 ≤ a)] at hcast
    exact hcast
  have hqfd : (q : ℤ) ^ f ∣ (a : ℤ) - 1 := ⟨(d' : ℤ), hdZ⟩
  -- Multiply seqC_add_two_split by 2: leading term equals sum of j >= 3 terms.
  have hsplit := seqC_add_two_split (a : ℤ) m
  rw [hk1] at hsplit
  have h2choose : (2 : ℤ) * (Nat.choose (m + 2) 2 : ℤ)
      = ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) := by
    exact_mod_cast two_mul_choose_two m
  have hlead_eq : ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) * ((a : ℤ) - 1) * (a : ℤ)
      = ∑ i ∈ Finset.range m,
          2 * (Nat.choose (m + 2) (i + 3) : ℤ) * seqU (a : ℤ) (i + 3) := by
    have h2s : (2 : ℤ) * (Nat.choose (m + 2) 2 : ℤ) * ((a : ℤ) - 1) * (a : ℤ)
        = (2 : ℤ) * ∑ i ∈ Finset.range m,
            (Nat.choose (m + 2) (i + 3) : ℤ) * seqU (a : ℤ) (i + 3) := by
      linear_combination 2 * hsplit
    rw [h2choose, Finset.mul_sum] at h2s
    refine h2s.trans (Finset.sum_congr rfl fun i _ => by ring)
  -- Every j = i + 3 term in the sum is divisible by q^(t + f + 1).
  have hsum_dvd : (q : ℤ) ^ (t + f + 1)
      ∣ ∑ i ∈ Finset.range m,
          2 * (Nat.choose (m + 2) (i + 3) : ℤ) * seqU (a : ℤ) (i + 3) := by
    apply Finset.dvd_sum
    intro i _
    set j := i + 3
    have hj3 : 3 ≤ j := by omega
    have hj_pred : j - 1 = i + 2 := by omega
    obtain ⟨r, s, hrs, hndvd_s⟩ :=
      exists_prime_pow_mul_not_dvd hq (j * (j - 1)) (Nat.mul_pos (by omega) (by omega))
    have hch : j * (j - 1) * Nat.choose (m + 2) j
        = (m + 2) * (m + 1) * Nat.choose m (i + 1) := by
      rw [hj_pred]; exact choose_mul_pair m (i + 1)
    have hchZ : ((j * (j - 1) : ℕ) : ℤ) * (Nat.choose (m + 2) j : ℤ)
        = (((m + 2) * (m + 1) : ℕ) : ℤ) * (Nat.choose m (i + 1) : ℤ) := by
      exact_mod_cast hch
    have hident : (q : ℤ) ^ r * ((s : ℤ) * (2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j))
        = 2 * (((m + 2) * (m + 1) : ℕ) : ℤ) * seqU (a : ℤ) j * (Nat.choose m (i + 1) : ℤ) := by
      have hrsZ : ((j * (j - 1) : ℕ) : ℤ) = (q : ℤ) ^ r * (s : ℤ) := by exact_mod_cast hrs
      linear_combination 2 * seqU (a : ℤ) j * hchZ
        - 2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j * hrsZ
    set eps : ℕ := if q = 2 then 1 else 0
    have hdvd_2 : (q : ℤ) ^ eps ∣ (2 : ℤ) := by
      by_cases hq2 : q = 2
      · subst hq2; simp only [eps, if_pos rfl, pow_one]; exact dvd_refl _
      · simp only [eps, if_neg hq2, pow_zero]; exact one_dvd _
    have hdvd_m : (q : ℤ) ^ t ∣ (((m + 2) * (m + 1) : ℕ) : ℤ) :=
      ⟨(w : ℤ), by exact_mod_cast hw_eq⟩
    have hdvd_u : (q : ℤ) ^ (f * ((j + 1) / 2)) ∣ seqU (a : ℤ) j := by
      have hu1 := seqU_dvd (a : ℤ) j (by omega)
      have hu2 : ((q : ℤ) ^ f) ^ ((j + 1) / 2) ∣ ((a : ℤ) - 1) ^ ((j + 1) / 2) :=
        pow_dvd_pow_of_dvd hqfd _
      rw [← pow_mul] at hu2
      exact dvd_trans hu2 hu1
    have hdvd_rhs : (q : ℤ) ^ (eps + t + f * ((j + 1) / 2))
        ∣ 2 * (((m + 2) * (m + 1) : ℕ) : ℤ) * seqU (a : ℤ) j * (Nat.choose m (i + 1) : ℤ) := by
      rw [pow_add, pow_add]
      exact dvd_mul_of_dvd_left (mul_dvd_mul (mul_dvd_mul hdvd_2 hdvd_m) hdvd_u) _
    have hexp_le : r + (t + f + 1) ≤ eps + t + f * ((j + 1) / 2) := by
      have hqr : q ^ r ∣ j * (j - 1) := ⟨s, hrs⟩
      have hb := exp_bound_qadic hq hj3 hcase_f hqr
      have hmul_eq : f * ((j + 1) / 2) = f * ((j + 1) / 2 - 1) + f := by
        have h1 : 1 ≤ (j + 1) / 2 := by omega
        calc f * ((j + 1) / 2) = f * (((j + 1) / 2 - 1) + 1) := by congr 1; omega
          _ = f * ((j + 1) / 2 - 1) + f := by ring
      dsimp only [eps]
      omega
    have hdvd_lhs : (q : ℤ) ^ (r + (t + f + 1))
        ∣ (q : ℤ) ^ r * ((s : ℤ) * (2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j)) := by
      rw [hident]
      exact dvd_trans (pow_dvd_pow (q : ℤ) hexp_le) hdvd_rhs
    obtain ⟨c, hc⟩ := hdvd_lhs
    rw [pow_add, mul_assoc] at hc
    have hcancel : (s : ℤ) * (2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j)
        = (q : ℤ) ^ (t + f + 1) * c := by
      apply mul_left_cancel₀ (pow_ne_zero r hq0)
      linear_combination hc
    have hcop_s : IsCoprime ((q : ℤ) ^ (t + f + 1)) (s : ℤ) :=
      (isCoprime_of_prime_not_dvd hq (fun h => hndvd_s (Int.ofNat_dvd.mp h))).pow_left
    exact dvd_of_isCoprime_mul_left hcop_s ⟨c, hcancel⟩
  -- Contradiction: q^(t + f + 1) divides q^(t + f) * (w * d' * a), forcing q ∣ w * d' * a.
  rw [← hlead_eq] at hsum_dvd
  have hlead_fac : ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) * ((a : ℤ) - 1) * (a : ℤ)
      = (q : ℤ) ^ (t + f) * ((w : ℤ) * (d' : ℤ) * (a : ℤ)) := by
    have hwZ : ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) = (q : ℤ) ^ t * (w : ℤ) := by
      exact_mod_cast hw_eq
    rw [hwZ, hdZ, pow_add]; ring
  rw [hlead_fac] at hsum_dvd
  obtain ⟨c, hc⟩ := hsum_dvd
  rw [pow_succ, mul_assoc] at hc
  have hq_prod : (q : ℤ) ∣ (w : ℤ) * (d' : ℤ) * (a : ℤ) :=
    ⟨c, by
      apply mul_left_cancel₀ (pow_ne_zero (t + f) hq0)
      linear_combination hc⟩
  have hq_int : Prime (q : ℤ) := Nat.prime_iff_prime_int.mp hq
  have hndvd_a : ¬ ((q : ℤ) ∣ (a : ℤ)) := by
    intro ⟨u, hu⟩
    have hq_d : (q : ℤ) ∣ (a : ℤ) - 1 :=
      dvd_trans (dvd_pow_self (q : ℤ) (by
        rcases hcase_f with ⟨_, hf⟩ | ⟨_, hf⟩ | ⟨_, hf⟩ <;> omega)) hqfd
    obtain ⟨v, hv⟩ := hq_d
    have h1 : (q : ℤ) ∣ 1 := ⟨u - v, by linear_combination hu - hv⟩
    have hle := Int.le_of_dvd (by omega : (0 : ℤ) < 1) h1
    have hq2 : (2 : ℤ) ≤ (q : ℤ) := by exact_mod_cast hq.two_le
    omega
  rcases hq_int.dvd_or_dvd hq_prod with hwd | ha_dvd
  · rcases hq_int.dvd_or_dvd hwd with hw_dvd | hd_dvd
    · exact hndvd_w (Int.ofNat_dvd.mp hw_dvd)
    · exact hndvd_d' (Int.ofNat_dvd.mp hd_dvd)
  · exact hndvd_a ha_dvd

/-! ## 4. Complete classification of `a ≥ 3` & universal aligned closure -/

private theorem exists_two_three_pow :
    ∀ n : ℕ, 1 ≤ n → (∀ q : ℕ, Nat.Prime q → 5 ≤ q → ¬ (q ∣ n)) →
      ∃ r s : ℕ, n = 2 ^ r * 3 ^ s := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn hno
    rcases eq_or_lt_of_le hn with rfl | hn2
    · exact ⟨0, 0, by norm_num⟩
    · set p := Nat.minFac n
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      have hpn : p ∣ n := Nat.minFac_dvd n
      have hlt5 : p < 5 := by
        by_contra hge
        exact hno p hp (by omega) hpn
      obtain ⟨n', hn'eq⟩ := hpn
      have hn'pos : 1 ≤ n' := by
        rcases Nat.eq_zero_or_pos n' with rfl | hpos
        · rw [Nat.mul_zero] at hn'eq; omega
        · exact hpos
      have hn'lt : n' < n := by
        rw [hn'eq]
        calc n' = 1 * n' := (Nat.one_mul n').symm
          _ < p * n' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      have hno' : ∀ q : ℕ, Nat.Prime q → 5 ≤ q → ¬ (q ∣ n') :=
        fun q hq hq5 hqn' => hno q hq hq5 (dvd_trans hqn' ⟨p, by rw [hn'eq, mul_comm]⟩)
      obtain ⟨r, s, hrs⟩ := ih n' hn'lt hn'pos hno'
      have hp2 : 2 ≤ p := hp.two_le
      have hpcases : p = 2 ∨ p = 3 ∨ p = 4 := by omega
      rcases hpcases with hp_eq | hp_eq | hp_eq
      · refine ⟨r + 1, s, ?_⟩
        rw [hn'eq, hp_eq, hrs, pow_succ]; ring
      · refine ⟨r, s + 1, ?_⟩
        rw [hn'eq, hp_eq, hrs, pow_succ]; ring
      · rw [hp_eq] at hp; exact absurd hp (by norm_num)

theorem exists_qadic_witness {a : ℕ} (ha : 3 ≤ a) (h3 : a ≠ 3) (h4 : a ≠ 4) (h7 : a ≠ 7) :
    (∃ q : ℕ, Nat.Prime q ∧ 5 ≤ q ∧ q ∣ a - 1) ∨
    9 ∣ a - 1 ∨
    4 ∣ a - 1 := by
  by_contra hnone
  have hno5 : ∀ q : ℕ, Nat.Prime q → 5 ≤ q → ¬ (q ∣ a - 1) :=
    fun q hq hq5 hd => hnone (Or.inl ⟨q, hq, hq5, hd⟩)
  have hno9 : ¬ (9 ∣ a - 1) := fun h => hnone (Or.inr (Or.inl h))
  have hno4 : ¬ (4 ∣ a - 1) := fun h => hnone (Or.inr (Or.inr h))
  obtain ⟨r, s, hrs⟩ := exists_two_three_pow (a - 1) (by omega) hno5
  have hr2 : r ≤ 1 := by
    by_contra hr
    apply hno4
    rw [hrs]
    exact dvd_mul_of_dvd_left
      (dvd_trans (by norm_num : (4 : ℕ) ∣ 2 ^ 2) (pow_dvd_pow 2 (by omega : 2 ≤ r))) _
  have hs2 : s ≤ 1 := by
    by_contra hs
    apply hno9
    rw [hrs]
    exact dvd_mul_of_dvd_right
      (dvd_trans (by norm_num : (9 : ℕ) ∣ 3 ^ 2) (pow_dvd_pow 3 (by omega : 2 ≤ s))) _
  have hrc : r = 0 ∨ r = 1 := by omega
  have hsc : s = 0 ∨ s = 1 := by omega
  rcases hrc with rfl | rfl <;> rcases hsc with rfl | rfl <;> (norm_num at hrs; omega)

/-- Universal recurrence kill: `seqC a k ≠ ±1` for ALL `a ≥ 3` and ALL `k ≥ 2`. -/
theorem seqC_ne_pm_one_all {a k : ℕ} (ha : 3 ≤ a) (hk : 2 ≤ k) :
    seqC (a : ℤ) k ≠ 1 ∧ seqC (a : ℤ) k ≠ -1 := by
  by_cases h3 : a = 3
  · subst h3; exact seqC_three_ne_pm_one hk
  by_cases h4 : a = 4
  · subst h4; exact seqC_four_ne_pm_one hk
  by_cases h7 : a = 7
  · subst h7; exact seqC_seven_ne_pm_one hk
  have ha4 : 4 ≤ a := by omega
  refine ⟨?_, seqC_ne_neg_one_of_four_le ha4 k⟩
  rcases exists_qadic_witness ha h3 h4 h7 with ⟨q, hq, hq5, hqd⟩ | h9 | h4d
  · exact seqC_ne_one_of_qadic ha4 hk hq (Or.inl ⟨hq5, rfl⟩) (by simpa using hqd)
  · exact seqC_ne_one_of_qadic ha4 hk Nat.prime_three (Or.inr (Or.inl ⟨rfl, rfl⟩))
      (by simpa using h9)
  · exact seqC_ne_one_of_qadic ha4 hk Nat.prime_two (Or.inr (Or.inr ⟨rfl, rfl⟩))
      (by simpa using h4d)

/-- Universal aligned-solution kill: no aligned H1 solution exists for any `a ≥ 3`, `k ≥ 2`. -/
theorem aligned_impossible {a b k : ℕ} (ha : 3 ≤ a) (hk : 2 ≤ k)
    (haligned : ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      (gammaElt a b = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)) ∨
       QuadElt.conj (rOf a) (gammaElt a b)
         = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)))) :
    False := by
  have hy := aligned_yCoeff_eq_pm_one ha b k haligned
  have heq : yCoeff a k = seqC (a : ℤ) k :=
    eq_seqC (yCoeff_zero a) (yCoeff_one a) (yCoeff_succ_succ a) k
  have hne := seqC_ne_pm_one_all ha hk
  rw [heq] at hy
  rcases hy with h1 | hm1
  · exact hne.1 h1
  · exact hne.2 hm1

/-! ## 5. Prime-power closure (all `a = p^e ≥ 3`) & `a = 6` end-to-end closure -/

/-- Unconditional H1 closure for EVERY prime power `a = p^e ≥ 3` and ALL odd `M = 2k + 1 ≥ 5`. -/
theorem prime_power_impossible {a b k p e : ℕ} (ha : 3 ≤ a) (hk : 2 ≤ k)
    (hp : Nat.Prime p) (he : 1 ≤ e) (hape : a = p ^ e)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    False :=
  aligned_impossible ha hk (aligned_eq_of_prime_power ha hp he hape hsol)

/-- End-to-end unconditional H1 closure for composite base `a = 6`, all odd `M = 2k + 1 ≥ 5`. -/
theorem six_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((6 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 6 + 1)
        = 4 * (6 : ℤ) ^ (2 * k + 1)) :
    False :=
  aligned_impossible (a := 6) (by omega) hk (six_implies_aligned b k hsol)

#print axioms seqC_ne_pm_one_all
#print axioms aligned_impossible
#print axioms prime_power_impossible
#print axioms six_impossible

end GoormaghtighQAdic
