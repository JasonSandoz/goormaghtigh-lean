import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import quad_ideal_bridge
import h2_trackB_ruleB

/-!
# Goormaghtigh H2 — Zone 2 Universal Collapses

Zero `sorry`, zero `nlinarith`, standard axioms only.

Proves:
  1. `psi_y_dvd_pow_seq`: On any non-pronic split with `(y - 1) ∣ Ψ.trace 1` and
     `(Ψ^2).y = ±(y - 1) * Φ.y`, we have `Ψ.y ∣ Φ.y` and `Ψ.y ∣ (Ψ * Φ^ℓ).y` for all `ℓ`.
     Thus `|Ψ.y| ≥ 2` kills all `ℓ ≥ 0` in one line.
  2. `h2_pronic_universal_non_wieferich` & `h2_pronic_quadElt_non_wieferich`:
     For EVERY pronic base `y = k * (k + 1)` (`k ≥ 2`) and ANY odd prime `p ∣ (2 * k + 1)`
     that is non-Wieferich (`¬ p^2 ∣ 2^(p - 1) - 1`), `(Ψ * Φ^ℓ).y ≠ ±1` for ALL `ℓ ≥ 1`. -/

namespace GoormaghtighH2PronicUniversal

open GoormaghtighQuadBridge
open GoormaghtighH2RuleB

/-! ## 1. Collapse #1: `Ψ.y ∣ Φ.y` and `Ψ.y ∣ (Ψ * Φ^ℓ).y` -/

theorem psi_y_dvd_phi_y {y s : ℤ} (hy : y - 1 ≠ 0) {Ψ Φ : QuadElt}
    (htr : y - 1 ∣ QuadElt.trace 1 Ψ)
    (hsq : (QuadElt.mul 1 s Ψ Ψ).y = (y - 1) * Φ.y ∨
            (QuadElt.mul 1 s Ψ Ψ).y = -((y - 1) * Φ.y)) :
    Ψ.y ∣ Φ.y := by
  obtain ⟨q, hq⟩ := htr
  have hmul : (QuadElt.mul 1 s Ψ Ψ).y = (y - 1) * (q * Ψ.y) := by
    dsimp [QuadElt.mul, QuadElt.trace] at hq ⊢
    linear_combination Ψ.y * hq
  rcases hsq with hpos | hneg
  · have heq : (y - 1) * Φ.y = (y - 1) * (q * Ψ.y) := by linarith
    exact ⟨q, by linarith [mul_left_cancel₀ hy heq]⟩
  · have heq : (y - 1) * Φ.y = (y - 1) * (-q * Ψ.y) := by linarith
    exact ⟨-q, by linarith [mul_left_cancel₀ hy heq]⟩

theorem psi_y_dvd_pow_seq {r s : ℤ} {Ψ Φ : QuadElt} (hdvd : Ψ.y ∣ Φ.y) :
    ∀ ℓ : ℕ, Ψ.y ∣ (QuadElt.mul r s Ψ (powElt r s Φ ℓ)).y
  | 0 => by
    simp [powElt, QuadElt.mul]
  | ℓ + 1 => by
    have ih := psi_y_dvd_pow_seq (r := r) (s := s) hdvd ℓ
    set P := powElt r s Φ ℓ
    have hassoc : QuadElt.mul r s Ψ (QuadElt.mul r s P Φ) =
         QuadElt.mul r s (QuadElt.mul r s Ψ P) Φ := by
       ext <;> dsimp [QuadElt.mul] <;> ring
    change Ψ.y ∣ (QuadElt.mul r s Ψ (QuadElt.mul r s P Φ)).y
    rw [hassoc]
    dsimp [QuadElt.mul]
    have h1 : Ψ.y ∣ (QuadElt.mul r s Ψ P).x * Φ.y := dvd_mul_of_dvd_right hdvd _
    have h2 : Ψ.y ∣ (QuadElt.mul r s Ψ P).y * Φ.x := dvd_mul_of_dvd_left ih _
    have h3 : Ψ.y ∣ r * (QuadElt.mul r s Ψ P).y * Φ.y :=
       dvd_mul_of_dvd_right hdvd _
    exact dvd_add (dvd_add h1 h2) h3

/-! ## 2. Pure Binomial Recurrence Machinery -/

def wSeq (y M : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => -M
  | n + 2 => -M * wSeq y M (n + 1) - M * y ^ 2 * wSeq y M n

def pronicSeq (y M : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => y ^ 2 - M
  | n + 2 => (2 * y ^ 2 - M) * pronicSeq y M (n + 1) - y ^ 4 * pronicSeq y M n

def binomSum (w : ℕ → ℤ) (c : ℤ) (n : ℕ) : ℤ :=
  ∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ) * c ^ (n - j) * w j

private theorem binomSum_shift (w : ℕ → ℤ) (c : ℤ) (n : ℕ) :
    binomSum w c (n + 1) - c * binomSum w c n = binomSum (fun j => w (j + 1)) c n := by
  dsimp only [binomSum]
  rw [Finset.sum_range_succ' (fun j => (Nat.choose (n + 1) j : ℤ) * c ^ (n + 1 - j) * w j) (n + 1)]
  simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, Nat.succ_sub_succ_eq_sub]
  have hsplit :
       ∑ k ∈ Finset.range (n + 1), (Nat.choose (n + 1) (k + 1) : ℤ) * c ^ (n - k) * w (k + 1)
       = (∑ k ∈ Finset.range (n + 1), (Nat.choose n k : ℤ) * c ^ (n - k) * w (k + 1)) +
         (∑ k ∈ Finset.range (n + 1), (Nat.choose n (k + 1) : ℤ) * c ^ (n - k) * w (k + 1)) := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Nat.choose_succ_succ]; push_cast; ring
  rw [hsplit]
  have htop :
       ∑ k ∈ Finset.range (n + 1), (Nat.choose n (k + 1) : ℤ) * c ^ (n - k) * w (k + 1)
       = c * ∑ k ∈ Finset.range n, (Nat.choose n (k + 1) : ℤ) * c ^ (n - (k + 1)) * w (k + 1) := by
    rw [Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (Nat.lt_succ_self n)]
    simp only [Nat.cast_zero, zero_mul, add_zero, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k hk => ?_
    have hlt : k < n := Finset.mem_range.mp hk
    have hpow : c ^ (n - k) = c * c ^ (n - (k + 1)) := by
       rw [← pow_succ']; congr 1; omega
    rw [hpow]; ring
  rw [htop]
  have hbase :
       c * ∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ) * c ^ (n - j) * w j
       = (c * ∑ k ∈ Finset.range n, (Nat.choose n (k + 1) : ℤ) * c ^ (n - (k + 1)) * w (k + 1))
         + c ^ (n + 1) * w 0 := by
    rw [Finset.sum_range_succ' (fun j => (Nat.choose n j : ℤ) * c ^ (n - j) * w j) n]
    simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, mul_add, pow_succ']
    ring
  linarith

private theorem pronicSeq_eq_binom (y M : ℤ) :
    ∀ n : ℕ, pronicSeq y M n = binomSum (wSeq y M) (y ^ 2) n := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    match n with
    | 0 => simp [pronicSeq, binomSum, wSeq]
    | 1 =>
       simp only [pronicSeq, binomSum, Finset.sum_range_succ, Finset.range_zero,
         Finset.sum_empty, zero_add, Nat.choose_zero_right, Nat.choose_self, Nat.cast_one,
         Nat.sub_zero, Nat.sub_self, pow_zero, pow_one, one_mul, wSeq]
       ring
    | m + 2 =>
       have ih0 := ih m (by omega)
       have ih1 := ih (m + 1) (by omega)
       have h1 := binomSum_shift (wSeq y M) (y ^ 2) m
       have h2 := binomSum_shift (wSeq y M) (y ^ 2) (m + 1)
       have h3 := binomSum_shift (fun j => wSeq y M (j + 1)) (y ^ 2) m
       have hrec : binomSum (fun j => wSeq y M (j + 2)) (y ^ 2) m =
           -M * binomSum (fun j => wSeq y M (j + 1)) (y ^ 2) m -
           M * y ^ 2 * binomSum (wSeq y M) (y ^ 2) m := by
         dsimp only [binomSum]
         rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
         refine Finset.sum_congr rfl fun j _ => ?_
         dsimp only [wSeq]; ring
       dsimp only [pronicSeq]
       rw [ih0, ih1]
       linear_combination -h2 - h3 - hrec + (y ^ 2 - M) * h1

private theorem wSeq_dvd (y M : ℤ) : ∀ j : ℕ, M ^ ((j + 1) / 2) ∣ wSeq y M j := by
  intro j
  induction j using Nat.strong_induction_on with
  | h j ih =>
    match j with
    | 0 => simp [wSeq]
    | 1 => simp [wSeq]
    | n + 2 =>
       have h1 : M ^ ((n + 1) / 2) ∣ wSeq y M (n + 1) :=
         dvd_trans (pow_dvd_pow M (by omega : (n + 1) / 2 ≤ (n + 2) / 2)) (ih (n + 1) (by omega))
       have h0 : M ^ ((n + 1) / 2) ∣ wSeq y M n := ih n (by omega)
       have hexp : (n + 3) / 2 = (n + 1) / 2 + 1 := by omega
       rw [hexp, pow_succ']
       dsimp only [wSeq]
       have hd1 : M * M ^ ((n + 1) / 2) ∣ -M * wSeq y M (n + 1) := by
         obtain ⟨q, hq⟩ := h1; exact ⟨-q, by rw [hq]; ring⟩
       have hd2 : M * M ^ ((n + 1) / 2) ∣ M * y ^ 2 * wSeq y M n := by
         obtain ⟨q, hq⟩ := h0; exact ⟨y ^ 2 * q, by rw [hq]; ring⟩
       exact dvd_sub hd1 hd2

/-! ## 3. Elementary `p`-adic Binomial Divisibility (Zero LTE/orderOf
Imports) -/

private theorem exists_pow_mul_not_dvd {p : ℕ} (hp : Nat.Prime p) :
    ∀ n : ℕ, 1 ≤ n → ∃ e u : ℕ, n = p ^ e * u ∧ ¬ p ∣ u := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    by_cases hpd : p ∣ n
    · obtain ⟨m, rfl⟩ := hpd
      have hm1 : 1 ≤ m := by
        rcases Nat.eq_zero_or_pos m with rfl | hm
        · simp at hn
        · exact hm
      have hmlt : m < p * m := lt_mul_of_one_lt_left (by omega) hp.one_lt
      obtain ⟨e, u, heq, hu⟩ := ih m hmlt hm1
      exact ⟨e + 1, u, by rw [heq, pow_succ']; ring, hu⟩
    · exact ⟨0, n, by simp, hpd⟩

private theorem three_pow_ge : ∀ e : ℕ, 1 ≤ e → e + 2 ≤ 3 ^ e
  | 0, h => by omega
  | 1, _ => by norm_num
  | e + 2, _ => by
    have ih := three_pow_ge (e + 1) (by omega)
    rw [pow_succ]; omega

private theorem pow_dvd_choose_mul_pow {p v ℓ j r e u : ℕ} (hp : Nat.Prime p)
    (hℓ_pos : 1 ≤ ℓ) (hj_pos : 1 ≤ j) (hℓ_dvd : p ^ v ∣ ℓ)
    (hfac : j = p ^ e * u) (hu : ¬ p ∣ u) (hr : e + 2 ≤ r) :
    p ^ (v + 2) ∣ Nat.choose ℓ j * p ^ r := by
  have hchoose : ℓ * Nat.choose (ℓ - 1) (j - 1) = Nat.choose ℓ j * j := by
    obtain ⟨ℓ', rfl⟩ : ∃ ℓ', ℓ = ℓ' + 1 := ⟨ℓ - 1, by omega⟩
    obtain ⟨j', rfl⟩ : ∃ j', j = j' + 1 := ⟨j - 1, by omega⟩
    have hch : ∀ n k : ℕ, (n + 1) * Nat.choose n k = Nat.choose (n + 1) (k + 1) * (k + 1) := by
      intro n
      induction n with
      | zero =>
        intro k
        cases k with
        | zero => simp
        | succ k => simp [Nat.choose_eq_zero_of_lt (by omega : 1 < k + 2)]
      | succ n ih =>
        intro k
        cases k with
        | zero => simp
        | succ k =>
          have h1 := ih k
          have h2 := ih (k + 1)
          have h3 : Nat.choose (n + 1) (k + 1) = Nat.choose n k + Nat.choose n (k + 1) :=
            Nat.choose_succ_succ n k
          rw [Nat.choose_succ_succ (n + 1) (k + 1)]
          change (n + 1 + 1) * Nat.choose (n + 1) (k + 1) =
            (Nat.choose (n + 1) (k + 1) + Nat.choose (n + 1) (k + 1 + 1)) * (k + 1 + 1)
          have hstep :
              (Nat.choose (n + 1) (k + 1) + Nat.choose (n + 1) (k + 1 + 1)) * (k + 1 + 1) =
              Nat.choose (n + 1) (k + 1) * (k + 1) + Nat.choose (n + 1) (k + 1) +
              Nat.choose (n + 1) (k + 1 + 1) * (k + 1 + 1) := by ring
          rw [hstep, ← h1, ← h2, h3]
          ring
    simpa using hch ℓ' j'
  have hdvd_lhs : p ^ (e + (v + 2)) ∣ ℓ * Nat.choose (ℓ - 1) (j - 1) * p ^ r := by
    have h1 : p ^ v ∣ ℓ * Nat.choose (ℓ - 1) (j - 1) := dvd_mul_of_dvd_left hℓ_dvd _
    have h2 : p ^ (e + 2) ∣ p ^ r := pow_dvd_pow p hr
    have h3 : p ^ v * p ^ (e + 2) ∣ ℓ * Nat.choose (ℓ - 1) (j - 1) * p ^ r := mul_dvd_mul h1 h2
    rwa [← pow_add, show v + (e + 2) = e + (v + 2) by omega] at h3
  rw [hchoose, pow_add] at hdvd_lhs
  have hrew : Nat.choose ℓ j * j * p ^ r = p ^ e * (u * (Nat.choose ℓ j * p ^ r)) := by
    calc Nat.choose ℓ j * j * p ^ r
        = Nat.choose ℓ j * (p ^ e * u) * p ^ r := congrArg (fun t => Nat.choose ℓ j * t * p ^ r) hfac
      _ = p ^ e * (u * (Nat.choose ℓ j * p ^ r)) := by ring
  rw [hrew] at hdvd_lhs
  have hcancel : p ^ (v + 2) ∣ u * (Nat.choose ℓ j * p ^ r) :=
    (mul_dvd_mul_iff_left (pow_ne_zero e hp.ne_zero)).mp hdvd_lhs
  have hcop : Nat.Coprime (p ^ (v + 2)) u := (hp.coprime_iff_not_dvd.mpr hu).pow_left (v + 2)
  exact hcop.dvd_of_dvd_mul_left hcancel

private theorem odd_prime_exp_ge_add_two {p j e u : ℕ} (hp3 : 3 ≤ p) (hj : 1 ≤ j)
    (hfac : j = p ^ e * u) (he : 1 ≤ e) : e + 2 ≤ j := by
  have hu1 : 1 ≤ u := by
    rcases Nat.eq_zero_or_pos u with rfl | hu
    · simp at hfac; omega
    · exact hu
  have h3 : e + 2 ≤ 3 ^ e := three_pow_ge e he
  have hp : 3 ^ e ≤ p ^ e := Nat.pow_le_pow_left hp3 e
  have hle : p ^ e ≤ p ^ e * u := Nat.le_mul_of_pos_right _ hu1
  omega

private theorem pronicSeq_sub_pow_dvd {y M : ℤ} {p v ℓ : ℕ} (hp : Nat.Prime p) (hp3 : 3 ≤ p)
    (hℓ_pos : 1 ≤ ℓ) (hℓ_dvd : p ^ v ∣ ℓ) (hM : (p : ℤ) ^ 2 ∣ M) :
    (p : ℤ) ^ (v + 2) ∣ pronicSeq y M ℓ - (y ^ 2) ^ ℓ := by
  rw [pronicSeq_eq_binom, binomSum,
       Finset.sum_range_succ' (fun j => (Nat.choose ℓ j : ℤ) * (y ^ 2) ^ (ℓ - j) * wSeq y M j) ℓ]
  simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, wSeq, mul_one,
    add_sub_cancel_right]
  refine Finset.dvd_sum fun k _ => ?_
  set j := k + 1
  obtain ⟨e, u, hfac, hu⟩ := exists_pow_mul_not_dvd hp j (by omega)
  have hr : e + 2 ≤ 2 * ((j + 1) / 2) := by
    rcases Nat.eq_zero_or_pos e with rfl | he1
    · omega
    · have := odd_prime_exp_ge_add_two hp3 (by omega) hfac he1; omega
  have hchoose_dvd : (p : ℤ) ^ (v + 2) ∣ (Nat.choose ℓ j : ℤ) * (p : ℤ) ^ (2 * ((j + 1) / 2)) := by
    exact_mod_cast pow_dvd_choose_mul_pow hp hℓ_pos (by omega) hℓ_dvd hfac hu hr
  have hw_dvd : (p : ℤ) ^ (2 * ((j + 1) / 2)) ∣ wSeq y M j := by
    have hMp : (p : ℤ) ^ (2 * ((j + 1) / 2)) ∣ M ^ ((j + 1) / 2) := by
       rw [pow_mul]; exact pow_dvd_pow_of_dvd hM _
    exact dvd_trans hMp (wSeq_dvd y M j)
  obtain ⟨q, hq⟩ := hw_dvd
  rw [hq]
  have hrew : (Nat.choose ℓ j : ℤ) * (y ^ 2) ^ (ℓ - j) * ((p : ℤ) ^ (2 * ((j + 1) / 2)) * q) =
       ((Nat.choose ℓ j : ℤ) * (p : ℤ) ^ (2 * ((j + 1) / 2))) * ((y ^ 2) ^ (ℓ - j) * q) := by ring
  rw [hrew]
  exact dvd_mul_of_dvd_left hchoose_dvd _

private theorem four_y_pow_sub_one_dvd {y m : ℤ} {p v ℓ : ℕ} (hp : Nat.Prime p) (hp3 : 3 ≤ p)
    (hℓ_pos : 1 ≤ ℓ) (hℓ_dvd : p ^ v ∣ ℓ) (hpm : (p : ℤ) ∣ m) (h4y : 4 * y = m ^ 2 - 1) :
    (p : ℤ) ^ (v + 2) ∣ (4 * y) ^ (2 * ℓ) - 1 := by
  have heven : (4 * y) ^ (2 * ℓ) = ((-m ^ 2) + 1) ^ (2 * ℓ) := by
    rw [h4y, show m ^ 2 - 1 = -((-m ^ 2) + 1) by ring, pow_mul, neg_sq, ← pow_mul]
  rw [heven, add_pow,
       Finset.sum_range_succ' (fun j => (-m ^ 2) ^ j * (1 : ℤ) ^ (2 * ℓ - j) * (Nat.choose (2 * ℓ) j : ℤ)) (2 * ℓ)]
  simp only [pow_zero, one_pow, mul_one, Nat.choose_zero_right, Nat.cast_one, add_sub_cancel_right]
  refine Finset.dvd_sum fun k _ => ?_
  set j := k + 1
  obtain ⟨e, u, hfac, hu⟩ := exists_pow_mul_not_dvd hp j (by omega)
  have hr : e + 2 ≤ 2 * j := by
    rcases Nat.eq_zero_or_pos e with rfl | he1
    · omega
    · have := odd_prime_exp_ge_add_two hp3 (by omega) hfac he1; omega
  have hchoose_dvd : (p : ℤ) ^ (v + 2) ∣ (Nat.choose (2 * ℓ) j : ℤ) * (p : ℤ) ^ (2 * j) := by
    exact_mod_cast pow_dvd_choose_mul_pow hp (by omega) (by omega) (dvd_mul_of_dvd_right hℓ_dvd 2) hfac hu hr
  have hm_dvd : (p : ℤ) ^ (2 * j) ∣ (-m ^ 2) ^ j := by
    rw [pow_mul]
    have h2 : (p : ℤ) ^ 2 ∣ -m ^ 2 := dvd_neg.mpr (pow_dvd_pow_of_dvd hpm 2)
    exact pow_dvd_pow_of_dvd h2 j
  obtain ⟨q, hq⟩ := hm_dvd
  rw [hq]
  have hrew : (p : ℤ) ^ (2 * j) * q * (Nat.choose (2 * ℓ) j : ℤ) =
       ((Nat.choose (2 * ℓ) j : ℤ) * (p : ℤ) ^ (2 * j)) * q := by ring
  rw [hrew]
  exact dvd_mul_of_dvd_left hchoose_dvd _

private theorem two_pow_eight_not_dvd {p v u : ℕ} (hp : Nat.Prime p) (hp3 : 3 ≤ p)
    (hu : ¬ p ∣ u) (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1) :
    ¬ ((p : ℤ) ^ (v + 2) ∣ (2 : ℤ) ^ (8 * (p ^ v * u)) - 1) := by
  intro hdvd
  have : Fact (Nat.Prime p) := ⟨hp⟩
  have h2ne : (2 : ZMod p) ≠ 0 := by
    intro h0
    have h2p : p ∣ 2 := (ZMod.natCast_eq_zero_iff 2 p).mp h0
    have := Nat.le_of_dvd (by omega) h2p; omega
  have hflt_zmod : ((2 ^ (p - 1) : ℕ) : ZMod p) = 1 := by
    push_cast; exact ZMod.pow_card_sub_one_eq_one h2ne
  have h1le : 1 ≤ 2 ^ (p - 1) := Nat.one_le_pow _ _ (by omega)
  have hflt : p ∣ 2 ^ (p - 1) - 1 := by
    rw [← ZMod.natCast_eq_zero_iff, Nat.cast_sub h1le, hflt_zmod, Nat.cast_one, sub_self]
  obtain ⟨c, hc⟩ := hflt
  have hpc_not : ¬ p ∣ c := by
    intro hpc; apply hnw
    obtain ⟨d, rfl⟩ := hpc
    exact ⟨d, by rw [hc]; ring⟩
  have h2pow : (2 : ℤ) ^ (p - 1) = (p : ℤ) * (c : ℤ) + 1 := by
    have hN : 2 ^ (p - 1) = p * c + 1 := by omega
    exact_mod_cast hN
  set K := 8 * (p ^ v * u)
  have hK_dvd : p ^ v ∣ K := ⟨8 * u, by dsimp [K]; ring⟩
  have hK_pos : 1 ≤ K := by
    have hu1 : 1 ≤ u := by
       rcases Nat.eq_zero_or_pos u with rfl | h
       · exact absurd (dvd_zero p) hu
       · exact h
    exact Nat.mul_pos (by omega) (Nat.mul_pos (Nat.pow_pos hp.pos) hu1)
  have hbig : (p : ℤ) ^ (v + 2) ∣ ((p : ℤ) * (c : ℤ) + 1) ^ K - 1 := by
    rw [← h2pow, ← pow_mul, mul_comm (p - 1) K, pow_mul]
    exact dvd_trans hdvd (by simpa using sub_dvd_pow_sub_pow ((2 : ℤ) ^ K) 1 (p - 1))
  have hexpand : (p : ℤ) ^ (v + 2) ∣ ((p : ℤ) * (c : ℤ) + 1) ^ K - 1 - (K : ℤ) * (p : ℤ) * (c : ℤ) := by
    rw [add_pow]
    obtain ⟨K', hK'⟩ : ∃ K', K = K' + 1 := ⟨K - 1, by omega⟩
    rw [hK']
    rw [Finset.sum_range_succ' (fun j => ((p : ℤ) * (c : ℤ)) ^ j * (1 : ℤ) ^ (K' + 1 - j) * (Nat.choose (K' + 1) j : ℤ)) (K' + 1)]
    simp only [pow_zero, one_pow, mul_one, Nat.choose_zero_right, Nat.cast_one]
    rw [Finset.sum_range_succ' (fun j => ((p : ℤ) * (c : ℤ)) ^ (j + 1) * (Nat.choose (K' + 1) (j + 1) : ℤ)) K']
    simp only [zero_add, pow_one, Nat.choose_one_right, Nat.cast_add, Nat.cast_one]
    have hcancel :
         (∑ x ∈ Finset.range K', ((p : ℤ) * (c : ℤ)) ^ (x + 2) * (Nat.choose (K' + 1) (x + 2) : ℤ))
           + (p : ℤ) * (c : ℤ) * ((K' : ℤ) + 1) + 1 - 1 - ((K' : ℤ) + 1) * (p : ℤ) * (c : ℤ)
         = ∑ x ∈ Finset.range K', ((p : ℤ) * (c : ℤ)) ^ (x + 2) * (Nat.choose (K' + 1) (x + 2) : ℤ) := by
       ring
    rw [hcancel]
    refine Finset.dvd_sum fun x _ => ?_
    set j := x + 2
    obtain ⟨e, u', hfac, hu'⟩ := exists_pow_mul_not_dvd hp j (by omega)
    have hr : e + 2 ≤ j := by
       rcases Nat.eq_zero_or_pos e with rfl | he1
       · omega
       · exact odd_prime_exp_ge_add_two hp3 (by omega) hfac he1
    have hch : (p : ℤ) ^ (v + 2) ∣ (Nat.choose (K' + 1) j : ℤ) * (p : ℤ) ^ j := by
       exact_mod_cast pow_dvd_choose_mul_pow hp (by omega) (by omega) (hK' ▸ hK_dvd) hfac hu' hr
    have hrew : ((p : ℤ) * (c : ℤ)) ^ j * (Nat.choose (K' + 1) j : ℤ) =
         ((Nat.choose (K' + 1) j : ℤ) * (p : ℤ) ^ j) * (c : ℤ) ^ j := by rw [mul_pow]; ring
    rw [hrew]
    exact dvd_mul_of_dvd_left hch _
  have hlin : (p : ℤ) ^ (v + 2) ∣ (K : ℤ) * (p : ℤ) * (c : ℤ) := by
    have := dvd_sub hbig hexpand
    simpa [sub_sub_cancel] using this
  have hlin_nat : p ^ (v + 2) ∣ K * p * c := by exact_mod_cast hlin
  have hrewK : K * p * c = p ^ (v + 1) * (8 * u * c) := by dsimp [K]; rw [pow_succ]; ring
  rw [hrewK, pow_succ] at hlin_nat
  have hpdvd : p ∣ 8 * u * c := (mul_dvd_mul_iff_left (pow_ne_zero (v + 1) hp.ne_zero)).mp hlin_nat
  have hp8 : ¬ p ∣ 8 := by
    intro h8
    have h8' : p ∣ 2 ^ 3 := by simpa [show (8 : ℕ) = 2 ^ 3 by norm_num] using h8
    have h2 : p ∣ 2 := hp.dvd_of_dvd_pow h8'
    have := Nat.le_of_dvd (by omega) h2; omega
  rcases hp.dvd_mul.mp hpdvd with h8u | hc_dvd
  · rcases hp.dvd_mul.mp h8u with h8 | hu_dvd
    · exact hp8 h8
    · exact hu hu_dvd
  · exact hpc_not hc_dvd

/-! ## 4. Main Theorem: Universal Non-Wieferich Pronic Kill (`y = k *
(k + 1)`) -/

/-- **Universal Non-Wieferich Pronic Kill (Sequence Form)**:
    For EVERY pronic base `y = k * (k + 1)` (`k ≥ 2`) and ANY odd prime `p ∣ (2 * k + 1)`
    with `¬ p^2 ∣ 2^(p - 1) - 1`, `pronicSeq y ((2*k+1)^2 * (y - 1)) ℓ ≠ ±1` for ALL `ℓ ≥ 1`. -/
theorem h2_pronic_universal_non_wieferich {k p ℓ : ℕ} (hk : 2 ≤ k) (hp : Nat.Prime p)
    (hp_dvd : p ∣ 2 * k + 1) (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1) (hℓ : 1 ≤ ℓ) :
    let y : ℤ := (k : ℤ) * ((k : ℤ) + 1)
    let M : ℤ := (2 * (k : ℤ) + 1) ^ 2 * (y - 1)
    pronicSeq y M ℓ ≠ 1 ∧ pronicSeq y M ℓ ≠ -1 := by
  intro y M
  have hp3 : 3 ≤ p := by
    have h2 := hp.two_le
    have hodd : ¬ 2 ∣ 2 * k + 1 := by omega
    have hne2 : p ≠ 2 := fun h => hodd (h ▸ hp_dvd)
    omega
  obtain ⟨v, u, hℓ_fac, hu⟩ := exists_pow_mul_not_dvd hp ℓ hℓ
  have hℓ_dvd : p ^ v ∣ ℓ := ⟨u, hℓ_fac⟩
  have hpm : (p : ℤ) ∣ 2 * (k : ℤ) + 1 := by exact_mod_cast hp_dvd
  have hM : (p : ℤ) ^ 2 ∣ M := dvd_mul_of_dvd_left (pow_dvd_pow_of_dvd hpm 2) _
  have h4y : 4 * y = (2 * (k : ℤ) + 1) ^ 2 - 1 := by dsimp [y]; ring
  have hseq := pronicSeq_sub_pow_dvd (y := y) (M := M) hp hp3 hℓ hℓ_dvd hM
  have h4y_pow := four_y_pow_sub_one_dvd (y := y) (m := 2 * (k : ℤ) + 1) hp hp3 hℓ hℓ_dvd hpm h4y
  have h16 : (16 : ℤ) ^ ℓ * (y ^ 2) ^ ℓ = (4 * y) ^ (2 * ℓ) := by
    rw [show (16 : ℤ) ^ ℓ * (y ^ 2) ^ ℓ = ((4 * y) ^ 2) ^ ℓ by rw [← mul_pow]; congr 1; ring,
        ← pow_mul]
  have hcomb : (p : ℤ) ^ (v + 2) ∣ (16 : ℤ) ^ ℓ * pronicSeq y M ℓ - 1 := by
    have h1 : (p : ℤ) ^ (v + 2) ∣ (16 : ℤ) ^ ℓ * (pronicSeq y M ℓ - (y ^ 2) ^ ℓ) :=
       dvd_mul_of_dvd_right hseq _
    have h2 := dvd_add h1 h4y_pow
    have hrew : (16 : ℤ) ^ ℓ * (pronicSeq y M ℓ - (y ^ 2) ^ ℓ) + ((4 * y) ^ (2 * ℓ) - 1) =
         (16 : ℤ) ^ ℓ * pronicSeq y M ℓ - 1 := by linear_combination -h16
    rwa [hrew] at h2
  have h16_sq : (16 : ℤ) ^ (2 * ℓ) - 1 = (2 : ℤ) ^ (8 * (p ^ v * u)) - 1 := by
    rw [← hℓ_fac, show (16 : ℤ) = 2 ^ 4 by norm_num, ← pow_mul]; congr 1; ring
  have hnot := two_pow_eight_not_dvd (v := v) hp hp3 hu hnw
  constructor
  · intro h1
    rw [h1, mul_one] at hcomb
    have h2 : (p : ℤ) ^ (v + 2) ∣ (16 : ℤ) ^ (2 * ℓ) - 1 := by
       have hfac16 : (16 : ℤ) ^ (2 * ℓ) - 1 = ((16 : ℤ) ^ ℓ - 1) * ((16 : ℤ) ^ ℓ + 1) := by
         rw [mul_comm 2 ℓ, pow_mul]; ring
       rw [hfac16]; exact dvd_mul_of_dvd_left hcomb _
    rw [h16_sq] at h2; exact hnot h2
  · intro hm1
    rw [hm1] at hcomb
    have hneg : (p : ℤ) ^ (v + 2) ∣ (16 : ℤ) ^ ℓ + 1 := by
       have : (16 : ℤ) ^ ℓ + 1 = -((16 : ℤ) ^ ℓ * (-1) - 1) := by ring
       rw [this]; exact dvd_neg.mpr hcomb
    have h2 : (p : ℤ) ^ (v + 2) ∣ (16 : ℤ) ^ (2 * ℓ) - 1 := by
       have hfac16 : (16 : ℤ) ^ (2 * ℓ) - 1 = ((16 : ℤ) ^ ℓ - 1) * ((16 : ℤ) ^ ℓ + 1) := by
         rw [mul_comm 2 ℓ, pow_mul]; ring
       rw [hfac16]; exact dvd_mul_of_dvd_right hneg _
    rw [h16_sq] at h2; exact hnot h2

/-- Bridge from `QuadElt` powers `(Ψ * Φ^ℓ).y` to `pronicSeq y M ℓ`
via Cayley–Hamilton. -/
theorem quadElt_pow_eq_pronicSeq {s y M : ℤ} {Ψ Φ : QuadElt}
    (hΨ0 : Ψ.y = 1) (hΨ1 : (QuadElt.mul 1 s Ψ Φ).y = y ^ 2 - M)
    (hTr : 2 * Φ.x + Φ.y = 2 * y ^ 2 - M)
    (hN : Φ.x ^ 2 + Φ.x * Φ.y + s * Φ.y ^ 2 = y ^ 4) :
    ∀ ℓ : ℕ, (QuadElt.mul 1 s Ψ (powElt 1 s Φ ℓ)).y = pronicSeq y M ℓ := by
  intro ℓ
  induction ℓ using Nat.strong_induction_on with
  | h ℓ ih =>
    match ℓ with
    | 0 => simpa [powElt, QuadElt.mul, pronicSeq] using hΨ0
    | 1 =>
       have hmul1 : powElt 1 s Φ 1 = Φ := by
         ext <;> dsimp [powElt, QuadElt.mul] <;> ring
       rw [hmul1, hΨ1]; rfl
    | n + 2 =>
       have ih0 := ih n (by omega)
       have ih1 := ih (n + 1) (by omega)
       set X := QuadElt.mul 1 s Ψ (powElt 1 s Φ n)
       have hstep1 : QuadElt.mul 1 s Ψ (powElt 1 s Φ (n + 1)) = QuadElt.mul 1 s X Φ := by
         ext <;> dsimp [X, powElt, QuadElt.mul] <;> ring
       have hstep2 : QuadElt.mul 1 s Ψ (powElt 1 s Φ (n + 2)) =
           QuadElt.mul 1 s (QuadElt.mul 1 s X Φ) Φ := by
         ext <;> dsimp [X, powElt, QuadElt.mul] <;> ring
       have hch : (QuadElt.mul 1 s (QuadElt.mul 1 s X Φ) Φ).y =
           (2 * Φ.x + Φ.y) * (QuadElt.mul 1 s X Φ).y - (Φ.x ^ 2 + Φ.x * Φ.y + s * Φ.y ^ 2) * X.y := by
         dsimp [QuadElt.mul]; ring
       rw [hstep2, hch, hTr, hN, ← hstep1, ih1]
       dsimp only [pronicSeq]; rw [ih0]

/-- **Universal Non-Wieferich Pronic Kill (`QuadElt` Form)**: drops
directly into Track B. -/
theorem h2_pronic_quadElt_non_wieferich {k p ℓ : ℕ} {s : ℤ} (hk : 2 ≤ k) (hp : Nat.Prime p)
    (hp_dvd : p ∣ 2 * k + 1) (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1) (hℓ : 1 ≤ ℓ)
    {Ψ Φ : QuadElt}
    (hΨ0 : Ψ.y = 1)
    (hΨ1 : (QuadElt.mul 1 s Ψ Φ).y =
       ((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ((k : ℤ) * ((k : ℤ) + 1) - 1))
    (hTr : 2 * Φ.x + Φ.y =
       2 * ((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * ((k : ℤ) * ((k : ℤ) + 1) - 1))
    (hN : Φ.x ^ 2 + Φ.x * Φ.y + s * Φ.y ^ 2 = ((k : ℤ) * ((k : ℤ) + 1)) ^ 4) :
    (QuadElt.mul 1 s Ψ (powElt 1 s Φ ℓ)).y ≠ 1 ∧
    (QuadElt.mul 1 s Ψ (powElt 1 s Φ ℓ)).y ≠ -1 := by
  rw [quadElt_pow_eq_pronicSeq hΨ0 hΨ1 hTr hN ℓ]
  exact h2_pronic_universal_non_wieferich hk hp hp_dvd hnw hℓ

#print axioms psi_y_dvd_phi_y
#print axioms psi_y_dvd_pow_seq
#print axioms h2_pronic_universal_non_wieferich
#print axioms h2_pronic_quadElt_non_wieferich

end GoormaghtighH2PronicUniversal
