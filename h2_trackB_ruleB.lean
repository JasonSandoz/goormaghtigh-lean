import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import quad_ideal_bridge
import hensel_split
import qadic_aligned_jay
import h2_free_kills
import h2_trackB_engine

/-!
# Goormaghtigh H2 — Track B Rule B Collapse, GCD Kill & Pronic p-adic Stride Kill

Zero `sorry`, zero `nlinarith`, standard axioms only.

Exports:
  1. `h2_pronic_y_ne_pm_one`: kills `(Ψ · Φ^ℓ).y = ±1` for all `ℓ ≥ 1` whenever
     `p ≥ 3` is prime, `Φ^r ≡ ⟨1, 0⟩ (mod p^2)`, `p ∤ (Ψ · Δ).y`, and no `j ∈ [1, r-1]`
     has `(Ψ · Φ^j).y ≡ ±1 (mod p^2)`.
  2. `h2_ruleB_collapse_core`: given `t = m * (2 * ℓ + 1)` and exact generators
     `η0` (`N = (y-1)*A^(4m)`) and `ψ0` (`N = A^(8m)`), collapses `γ = ζ · Ψ · Φ^ℓ`
     with `N(ζ) = 1`.
  3. `h2_ruleB_gcd_kill_pos` / `neg`: 1-line kill when `g ≥ 2` divides `Ψ.y` and `Φ.y`
     (kills `y = 30 (A=2,3)`, `y = 42 (A=3)`, `y = 54 (A=2)`).
  4. `h2_ruleB_pronic_kill_pos` / `neg`: kills all 6 pronic bases `y ∈ {6, 12, 20, 30, 42, 56}`
     for all `ℓ ≥ 1` (`t = 2ℓ + 1 ≥ 3`). -/

namespace GoormaghtighH2RuleB

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighQAdic
open GoormaghtighH2Free
open GoormaghtighH2TrackB

/-! ## 1. Binomial expansion in `O_y` & `h2_pronic_y_ne_pm_one` -/

private theorem qe_add_comm (α β : QuadElt) : QuadElt.add α β = QuadElt.add β α := by
  ext <;> dsimp [QuadElt.add] <;> ring

private theorem qe_add_assoc (α β γ : QuadElt) :
    QuadElt.add (QuadElt.add α β) γ = QuadElt.add α (QuadElt.add β γ) := by
  ext <;> dsimp [QuadElt.add] <;> ring

private theorem qe_mul_add (r s : ℤ) (α β γ : QuadElt) :
    QuadElt.mul r s α (QuadElt.add β γ)
     = QuadElt.add (QuadElt.mul r s α β) (QuadElt.mul r s α γ) := by
  ext <;> dsimp [QuadElt.mul, QuadElt.add] <;> ring

private theorem qe_add_mul (r s : ℤ) (α β γ : QuadElt) :
    QuadElt.mul r s (QuadElt.add α β) γ
     = QuadElt.add (QuadElt.mul r s α γ) (QuadElt.mul r s β γ) := by
  ext <;> dsimp [QuadElt.mul, QuadElt.add] <;> ring

private theorem qe_smul_add (c : ℤ) (α β : QuadElt) :
    QuadElt.smul c (QuadElt.add α β) = QuadElt.add (QuadElt.smul c α) (QuadElt.smul c β) := by
  ext <;> dsimp [QuadElt.smul, QuadElt.add] <;> ring

private theorem qe_add_smul (c1 c2 : ℤ) (α : QuadElt) :
    QuadElt.smul (c1 + c2) α = QuadElt.add (QuadElt.smul c1 α) (QuadElt.smul c2 α) := by
  ext <;> dsimp [QuadElt.smul, QuadElt.add] <;> ring

/-- Coordinatewise `y`-formula for `Ψ · (1 + c·Δ)^q` via binomial
theorem. -/
theorem mul_pow_one_add_smul_y (r s c : ℤ) (Ψ Δ : QuadElt) :
    ∀ q : ℕ,
     (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q)).y
       = ∑ i ∈ Finset.range (q + 1),
           (Nat.choose q i : ℤ) * c ^ i
             * (QuadElt.mul r s Ψ (powElt r s Δ i)).y
  | 0 => by
    simp [powElt, QuadElt.mul_one_right]
  | q + 1 => by
    have ih := mul_pow_one_add_smul_y r s c Ψ Δ q
    have ihΔ := mul_pow_one_add_smul_y r s c (QuadElt.mul r s Ψ Δ) Δ q
    have hstep : QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) (q + 1))
       = QuadElt.add
           (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q))
           (QuadElt.smul c (QuadElt.mul r s (QuadElt.mul r s Ψ Δ)
             (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q))) := by
     have hcomm : QuadElt.mul r s (QuadElt.mul r s Ψ
           (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q)) Δ
         = QuadElt.mul r s (QuadElt.mul r s Ψ Δ)
           (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q) := by
       rw [QuadElt.mul_assoc,
         mul_comm_qe r s (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q) Δ,
         ← QuadElt.mul_assoc]
     rw [powElt, ← QuadElt.mul_assoc, qe_mul_add, QuadElt.mul_one_right,
       mul_smul_right, hcomm]
    rw [hstep]
    change (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q)).y
       + c * (QuadElt.mul r s (QuadElt.mul r s Ψ Δ)
           (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q)).y = _
    rw [ih, ihΔ, Finset.mul_sum]
    have hshift : ∑ i ∈ Finset.range (q + 1),
         c * ((Nat.choose q i : ℤ) * c ^ i
           * (QuadElt.mul r s (QuadElt.mul r s Ψ Δ) (powElt r s Δ i)).y)
       = ∑ i ∈ Finset.range (q + 1),
           (Nat.choose q i : ℤ) * c ^ (i + 1)
             * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y := by
     apply Finset.sum_congr rfl
     intro i _
     rw [pow_succ c i, QuadElt.mul_assoc, powElt, mul_comm_qe r s Δ (powElt r s Δ i)]
     ring
    rw [hshift, Finset.sum_range_succ' (fun i => (Nat.choose (q + 1) i : ℤ) * c ^ i
       * (QuadElt.mul r s Ψ (powElt r s Δ i)).y) (q + 1)]
    rw [Finset.sum_range_succ' (fun i => (Nat.choose q i : ℤ) * c ^ i
       * (QuadElt.mul r s Ψ (powElt r s Δ i)).y) q]
    have hlast : (Nat.choose q (q + 1) : ℤ) = 0 := by
     simp [Nat.choose_eq_zero_of_lt (Nat.lt_succ_self q)]
    have hsum_eq :
       (∑ i ∈ Finset.range q, (Nat.choose q (i + 1) : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y)
       + (∑ i ∈ Finset.range (q + 1), (Nat.choose q i : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y)
       = ∑ i ∈ Finset.range (q + 1), (Nat.choose (q + 1) (i + 1) : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y := by
     rw [Finset.sum_range_succ (fun i => (Nat.choose q i : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y) q,
         Finset.sum_range_succ (fun i => (Nat.choose (q + 1) (i + 1) : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y) q,
         ← add_assoc, ← Finset.sum_add_distrib]
     congr 1
     · apply Finset.sum_congr rfl
       intro i _
       rw [Nat.choose_succ_succ]; push_cast; ring
     · simp only [Nat.choose_self]
    simp only [Nat.choose_zero_right, Nat.cast_one, pow_zero, one_mul]
    linarith

private theorem three_pow_ge_mul_two : ∀ e : ℕ, 1 ≤ e → e + 2 ≤ 3 ^ e
  | 0, he => by omega
  | 1, _ => by norm_num
  | e + 2, _ => by
    have ih := three_pow_ge_mul_two (e + 1) (by omega)
    rw [pow_succ]; omega

private theorem odd_prime_padic_kill {r s : ℤ} {p : ℕ} (hp : Nat.Prime p) (hp3 : 3 ≤ p)
    {Ψ Δ : QuadElt} (hΨy : Ψ.y = 1) (hndvd : ¬ ((p : ℤ) ∣ (QuadElt.mul r s Ψ Δ).y))
    {q : ℕ} (hq : 1 ≤ q) :
    (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ)) q)).y ≠ 1 ∧
    (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ)) q)).y ≠ -1 := by
  have hbin := mul_pow_one_add_smul_y r s ((p : ℤ) ^ 2) Ψ Δ q
  rw [Finset.sum_range_succ'] at hbin
  simp only [Nat.choose_zero_right, Nat.cast_one, pow_zero, one_mul, powElt_zero,
    QuadElt.mul_one_right, hΨy] at hbin
  -- First kill -1: sum is ≡ 1 (mod p^2), and p^2 ≥ 9 ∤ 2.
  have hne_neg : (QuadElt.mul r s Ψ
     (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ)) q)).y ≠ -1 := by
    intro hm1
    rw [hm1] at hbin
    have hdvd : (p : ℤ) ^ 2 ∣ (-2 : ℤ) := by
     have hsum : (p : ℤ) ^ 2 ∣ ∑ i ∈ Finset.range q,
         (Nat.choose q (i + 1) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y := by
       apply Finset.dvd_sum
       intro i _
       exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (dvd_pow_self _ (by omega)) _) _
     have heq : ∑ i ∈ Finset.range q,
         (Nat.choose q (i + 1) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y = -2 := by linarith
     rwa [heq] at hsum
    have h2 : (p : ℤ) ^ 2 ∣ 2 := dvd_neg.mp hdvd
    have hle := Int.le_of_dvd (by omega) h2
    have hp9 : (9 : ℤ) ≤ (p : ℤ) ^ 2 := by
     have hpZ : (3 : ℤ) ≤ (p : ℤ) := by exact_mod_cast hp3
     have := mul_le_mul hpZ hpZ (by omega) (by omega)
     linarith [show (p : ℤ) ^ 2 = (p : ℤ) * (p : ℤ) by ring]
    omega
  refine ⟨?_, hne_neg⟩
  -- Kill +1 via exact p-adic valuation of q * p^2 * (Ψ * Δ).y:
  intro h1
  rw [h1] at hbin
  obtain ⟨v, w, hqw, hndvd_w⟩ := exists_prime_pow_mul_not_dvd hp q (by omega)
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  -- Split off i = 0 (which is the i_orig = 1 term) from Finset.range q:
  set q' := q - 1
  have hqq' : q = q' + 1 := by omega
  rw [hqq', Finset.sum_range_succ'] at hbin
  simp only [Nat.zero_add, Nat.choose_one_right, pow_one, powElt_one] at hbin
  have htail_eq : (∑ i ∈ Finset.range q',
        (Nat.choose (q' + 1) (i + 1 + 1) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 1 + 1)
          * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1 + 1))).y)
      = ∑ i ∈ Finset.range q',
        (Nat.choose (q' + 1) (i + 2) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 2)
          * (QuadElt.mul r s Ψ (powElt r s Δ (i + 2))).y := rfl
  have hlead_eq : -(((q' + 1 : ℕ) : ℤ) * (p : ℤ) ^ 2 * (QuadElt.mul r s Ψ Δ).y)
     = ∑ i ∈ Finset.range q',
         (Nat.choose (q' + 1) (i + 2) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 2)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 2))).y := by linarith
  -- Every i + 2 term is divisible by p^(v + 3):
  have htail_dvd : (p : ℤ) ^ (v + 3) ∣ ∑ i ∈ Finset.range q',
     (Nat.choose (q' + 1) (i + 2) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 2)
       * (QuadElt.mul r s Ψ (powElt r s Δ (i + 2))).y := by
    apply Finset.dvd_sum
    intro i _
    set j := i + 2
    obtain ⟨e, u, hju, hndvd_u⟩ := exists_prime_pow_mul_not_dvd hp j (by omega)
    have hch : j * Nat.choose (q' + 1) j = (q' + 1) * Nat.choose q' (i + 1) := by
     have hchoose : ∀ n k : ℕ, (k + 1) * Nat.choose (n + 1) (k + 1) = (n + 1) * Nat.choose n k := by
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
           change (k + 1 + 1) * (Nat.choose (n + 1) (k + 1) + Nat.choose (n + 1) (k + 1 + 1)) =
             (n + 1 + 1) * Nat.choose (n + 1) (k + 1)
           have hstep :
               (k + 1 + 1) * (Nat.choose (n + 1) (k + 1) + Nat.choose (n + 1) (k + 1 + 1)) =
               (k + 1) * Nat.choose (n + 1) (k + 1) + Nat.choose (n + 1) (k + 1) +
               (k + 1 + 1) * Nat.choose (n + 1) (k + 1 + 1) := by ring
           rw [hstep, h1, h2, h3]
           ring
     rw [show j = (i + 1) + 1 by omega]
     exact hchoose q' (i + 1)
    have hexp : e + (v + 3) ≤ v + 2 * j := by
     by_cases he0 : e = 0
     · omega
     · have hpe : p ^ e ≤ j := by
         rw [hju]
         have hu1 : 1 ≤ u := by
           rcases Nat.eq_zero_or_pos u with rfl | hpos
           · rw [Nat.mul_zero] at hju; omega
           · exact hpos
         exact Nat.le_mul_of_pos_right _ hu1
       have h3e : 3 ^ e ≤ p ^ e := Nat.pow_le_pow_left hp3 e
       have h3b := three_pow_ge_mul_two e (by omega)
       omega
    have hchZ : ((j : ℕ) : ℤ) * (Nat.choose (q' + 1) j : ℤ)
       = ((q' + 1 : ℕ) : ℤ) * (Nat.choose q' (i + 1) : ℤ) := by exact_mod_cast hch
    have hqwZ : ((q' + 1 : ℕ) : ℤ) = (p : ℤ) ^ v * (w : ℤ) := by
     rw [← hqq']; exact_mod_cast hqw
    have hjuZ : (j : ℤ) = (p : ℤ) ^ e * (u : ℤ) := by exact_mod_cast hju
    have hdvd_mul : (p : ℤ) ^ (e + (v + 3))
       ∣ (p : ℤ) ^ e * ((u : ℤ) * ((Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ 2) ^ j)) := by
     have hrew : (p : ℤ) ^ e * ((u : ℤ) * ((Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ 2) ^ j))
         = (p : ℤ) ^ (v + 2 * j) * ((w : ℤ) * (Nat.choose q' (i + 1) : ℤ)) := by
       rw [← pow_mul, pow_add]
       linear_combination ((p : ℤ) ^ (2 * j)) * hchZ
         - (Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ (2 * j)) * hjuZ
         + (Nat.choose q' (i + 1) : ℤ) * ((p : ℤ) ^ (2 * j)) * hqwZ
     rw [hrew]
     exact dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hexp) _
    obtain ⟨c, hc⟩ := hdvd_mul
    have hc' : (p : ℤ) ^ e * ((u : ℤ) * ((Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ 2) ^ j))
       = (p : ℤ) ^ e * ((p : ℤ) ^ (v + 3) * c) := by
     rw [hc, pow_add]; ring
    have hcancel : (u : ℤ) * ((Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ 2) ^ j)
       = (p : ℤ) ^ (v + 3) * c := mul_left_cancel₀ (pow_ne_zero e hp0) hc'
    have hcop_u : IsCoprime ((p : ℤ) ^ (v + 3)) (u : ℤ) :=
     (isCoprime_of_prime_not_dvd hp (fun h => hndvd_u (Int.ofNat_dvd.mp h))).pow_left
    exact dvd_mul_of_dvd_left (dvd_of_isCoprime_mul_left hcop_u ⟨c, hcancel⟩) _
  -- Contradiction: p^(v + 3) divides p^(v + 2) * (w * (Ψ * Δ).y).
  rw [← hlead_eq] at htail_dvd
  have hpos_dvd : (p : ℤ) ^ (v + 3) ∣ ((q' + 1 : ℕ) : ℤ) * (p : ℤ) ^ 2 * (QuadElt.mul r s Ψ Δ).y :=
    dvd_neg.mp htail_dvd
  have hqwZ : ((q' + 1 : ℕ) : ℤ) = (p : ℤ) ^ v * (w : ℤ) := by
    rw [← hqq']; exact_mod_cast hqw
  rw [hqwZ] at hpos_dvd
  have hfac : (p : ℤ) ^ v * (w : ℤ) * (p : ℤ) ^ 2 * (QuadElt.mul r s Ψ Δ).y
     = (p : ℤ) ^ (v + 2) * ((w : ℤ) * (QuadElt.mul r s Ψ Δ).y) := by
    rw [pow_add]; ring
  rw [hfac] at hpos_dvd
  obtain ⟨c, hc⟩ := hpos_dvd
  have hc' : (p : ℤ) ^ (v + 2) * ((w : ℤ) * (QuadElt.mul r s Ψ Δ).y)
     = (p : ℤ) ^ (v + 2) * ((p : ℤ) * c) := by
    rw [hc, show v + 3 = (v + 2) + 1 by omega, pow_succ]; ring
  have hp_prod : (p : ℤ) ∣ (w : ℤ) * (QuadElt.mul r s Ψ Δ).y :=
    ⟨c, mul_left_cancel₀ (pow_ne_zero (v + 2) hp0) hc'⟩
  rcases (Nat.prime_iff_prime_int.mp hp).dvd_or_dvd hp_prod with hw_d | hΔ_d
  · exact hndvd_w (Int.ofNat_dvd.mp hw_d)
  · exact hndvd hΔ_d

private theorem qe_mod_congr_mul (r s m : ℤ) {α1 α2 β1 β2 : QuadElt}
    (h1x : m ∣ α1.x - α2.x) (h1y : m ∣ α1.y - α2.y)
    (h2x : m ∣ β1.x - β2.x) (h2y : m ∣ β1.y - β2.y) :
    m ∣ (QuadElt.mul r s α1 β1).x - (QuadElt.mul r s α2 β2).x ∧
    m ∣ (QuadElt.mul r s α1 β1).y - (QuadElt.mul r s α2 β2).y := by
  obtain ⟨a, ha⟩ := h1x; obtain ⟨b, hb⟩ := h1y
  obtain ⟨c, hc⟩ := h2x; obtain ⟨d, hd⟩ := h2y
  constructor
  · refine ⟨a * β1.x + α2.x * c - s * (b * β1.y + α2.y * d), ?_⟩
    dsimp [QuadElt.mul]; linear_combination β1.x * ha + α2.x * hc - s * β1.y * hb - s * α2.y * hd
  · refine ⟨a * β1.y + α2.x * d + b * β1.x + α2.y * c + r * (b * β1.y + α2.y * d), ?_⟩
    dsimp [QuadElt.mul]
    linear_combination β1.y * ha + α2.x * hd + β1.x * hb + α2.y * hc + r * β1.y * hb + r * α2.y * hd

/-- Master pronic stride kill: kills `(Ψ · Φ^ℓ).y = ±1` for ALL `ℓ ≥
1`. -/
theorem h2_pronic_y_ne_pm_one {r s : ℤ} {p rad : ℕ} (hp : Nat.Prime p) (hp3 : 3 ≤ p)
    (hrad : 1 ≤ rad) {Ψ Φ Δ : QuadElt}
    (hΨy : Ψ.y = 1)
    (hΦr : powElt r s Φ rad = QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ))
    (hndvd : ¬ ((p : ℤ) ∣ (QuadElt.mul r s Ψ Δ).y))
    (hres : ∀ j : ℕ, 1 ≤ j → j < rad →
     ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y - 1) ∧
     ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1))
    {ℓ : ℕ} (hℓ : 1 ≤ ℓ) :
    (QuadElt.mul r s Ψ (powElt r s Φ ℓ)).y ≠ 1 ∧
    (QuadElt.mul r s Ψ (powElt r s Φ ℓ)).y ≠ -1 := by
  set q := ℓ / rad
  set j := ℓ % rad
  have hdiv : ℓ = rad * q + j := (Nat.div_add_mod ℓ rad).symm
  have hj_lt : j < rad := Nat.mod_lt ℓ (by omega)
  rcases Nat.eq_zero_or_pos j with hj0 | hj1
  · have hq1 : 1 ≤ q := by
      rcases Nat.eq_zero_or_pos q with hq0 | hq1
      · rw [hq0, Nat.mul_zero, hj0, Nat.add_zero] at hdiv; omega
      · exact hq1
    rw [hdiv, hj0, Nat.add_zero, powElt_mul, hΦr]
    exact odd_prime_padic_kill hp hp3 hΨy hndvd hq1
  · -- For 1 ≤ j < rad, (Ψ · Φ^(rad*q + j)).y ≡ (Ψ · Φ^j).y (mod p^2), contradicting hres.
    have hpow_congr : ∀ n : ℕ,
       (p : ℤ) ^ 2 ∣ (powElt r s (powElt r s Φ rad) n).x - 1 ∧
       (p : ℤ) ^ 2 ∣ (powElt r s (powElt r s Φ rad) n).y - 0 := by
     intro n
     induction n with
     | zero => simp [powElt]
     | succ n ih =>
       rw [powElt]
       have hstep := qe_mod_congr_mul r s ((p : ℤ) ^ 2)
         (α1 := powElt r s (powElt r s Φ rad) n) (α2 := ⟨1, 0⟩)
         (β1 := powElt r s Φ rad) (β2 := ⟨1, 0⟩) ih.1 ih.2
         ⟨Δ.x, by rw [hΦr]; dsimp [QuadElt.add, QuadElt.smul]; ring⟩
         ⟨Δ.y, by rw [hΦr]; dsimp [QuadElt.add, QuadElt.smul]; ring⟩
       rwa [QuadElt.mul_one_right] at hstep
    have hcongr_y : (p : ℤ) ^ 2 ∣
       (QuadElt.mul r s Ψ (powElt r s Φ ℓ)).y - (QuadElt.mul r s Ψ (powElt r s Φ j)).y := by
     rw [hdiv, powElt_add, powElt_mul, ← QuadElt.mul_assoc,
         mul_comm_qe r s Ψ (powElt r s (powElt r s Φ rad) q), QuadElt.mul_assoc]
     have h := qe_mod_congr_mul r s ((p : ℤ) ^ 2)
       (α1 := powElt r s (powElt r s Φ rad) q) (α2 := ⟨1, 0⟩)
       (β1 := QuadElt.mul r s Ψ (powElt r s Φ j))
       (β2 := QuadElt.mul r s Ψ (powElt r s Φ j))
       (hpow_congr q).1 (hpow_congr q).2 (by simp) (by simp)
     simpa [QuadElt.mul_one_left] using h.2
    have hres_j := hres j hj1 hj_lt
    constructor
    · intro h1
      apply hres_j.1
      rw [h1] at hcongr_y
      exact dvd_neg.mp (by simpa [neg_sub] using hcongr_y)
    · intro hm1
      apply hres_j.2
      rw [hm1] at hcongr_y
      have : -1 - (QuadElt.mul r s Ψ (powElt r s Φ j)).y
          = -((QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1) := by ring
      rw [this] at hcongr_y
      exact dvd_neg.mp hcongr_y

/-! ## 2. H2 Rule B Collapse (`t = m * (2 * ℓ + 1)`) -/

/-- Core H2 Rule B collapse: once `t = m * (2 * ℓ + 1)` with exact
generators
    `η0 ∈ R_{y-1} · 𝔄^(4m)` and `ψ0 ∈ 𝔄^(8m)`, `γ = ζ · Ψ · Φ^ℓ` with `N(ζ) = 1`. -/
theorem h2_ruleB_collapse_core {y t A B m ℓ : ℕ} (hy : 3 ≤ y) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hm : 1 ≤ m)
    (ht_eq : t = m * (2 * ℓ + 1))
    {γ η0 ψ0 Ψ Φ : QuadElt} {CA0 CB0 C4m C8m : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA0_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA0) (hCA0_congr : (A : ℤ) ∣ CA0 - root0 y)
    (hCB0_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB0) (hCB0_congr : (B : ℤ) ∣ CB0 - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA0 γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB0) γ)
    (hC4m_poly : (A : ℤ) ^ (4 * m) ∣ polyA y C4m) (hC4m_congr : (A : ℤ) ∣ C4m - root0 y)
    (hη0_norm : QuadElt.norm (rOf y) (sOf y) η0 = ((y : ℤ) - 1) * (A : ℤ) ^ (4 * m))
    (hη0_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η0)
    (hη0_A : (A : ℤ) ^ (4 * m) ∣ phi C4m η0)
    (hC8m_poly : (A : ℤ) ^ (8 * m) ∣ polyA y C8m) (hC8m_congr : (A : ℤ) ∣ C8m - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ (8 * m))
    (hψ0_A : (A : ℤ) ^ (8 * m) ∣ phi C8m ψ0)
    (hΨ_eq : QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ
     = QuadElt.mul (rOf y) (sOf y) η0 (powElt (rOf y) (sOf y) (alphaElt y) m))
    (hΦ_eq : QuadElt.smul ((A : ℤ) ^ (4 * m)) Φ
     = QuadElt.mul (rOf y) (sOf y) ψ0 (powElt (rOf y) (sOf y) (alphaElt y) (2 * m))) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf y) (sOf y) ζ = 1 ∧
     γ = QuadElt.mul (rOf y) (sOf y) ζ
       (QuadElt.mul (rOf y) (sOf y) Ψ (powElt (rOf y) (sOf y) Φ ℓ)) := by
  have ht_split : 4 * m * ℓ + 2 * m = 2 * t := by rw [ht_eq]; ring
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hBa : B ∣ y := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  have hy0 : (y : ℤ) ≠ 0 := by omega
  have hy10 : (y : ℤ) - 1 ≠ 0 := by omega
  have hA0 : (A : ℤ) ≠ 0 := by
    intro h0; have : A = 0 := by exact_mod_cast h0
    rw [this, Nat.zero_mul] at hAB; omega
  have hB0 : (B : ℤ) ≠ 0 := by
    intro h0; have : B = 0 := by exact_mod_cast h0
    rw [this, Nat.mul_zero] at hAB; omega
  have hyZ : (y : ℤ) = (A : ℤ) * (B : ℤ) := by exact_mod_cast hAB
  have hcopAB_Z : IsCoprime (A : ℤ) (B : ℤ) := hcopAB.isCoprime
  -- Step 1: High-precision lifts CA and CB.
  obtain ⟨CA, hCA_poly, hCA_congr⟩ := hensel_lift hAa (8 * m + 2 * t)
  obtain ⟨CB, hCB_poly, hCB_congr⟩ := hensel_lift hBa (4 * m + 2 * t)
  have hγ_A : (A : ℤ) ^ (2 * t) ∣ phi CA γ :=
    (dvd_phi_iff_of_congr (hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
     hCA0_poly hCA_congr hCA0_congr) γ).mpr hA_mem
  have hγ_B : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ := by
    have h := hensel_unique hBa (dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly)
     hCB0_poly hCB_congr hCB0_congr
    have hbar : (B : ℤ) ^ (2 * t) ∣ conjRoot y CB - conjRoot y CB0 := by
     have heq : conjRoot y CB - conjRoot y CB0 = -(CB - CB0) := by dsimp [conjRoot]; ring
     rw [heq]; exact dvd_neg.mpr h
    exact (dvd_phi_iff_of_congr hbar γ).mpr hB_mem
  have hη0_CA : (A : ℤ) ^ (4 * m) ∣ phi CA η0 :=
    (dvd_phi_iff_of_congr (hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
     hC4m_poly hCA_congr hC4m_congr) η0).mpr hη0_A
  have hψ0_CA : (A : ℤ) ^ (8 * m) ∣ phi CA ψ0 :=
    (dvd_phi_iff_of_congr (hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
     hC8m_poly hCA_congr hC8m_congr) ψ0).mpr hψ0_A
  -- Step 2: Norms and φ-divisibilities of Φ and Ψ.
  have hΦ_norm : QuadElt.norm (rOf y) (sOf y) Φ = (y : ℤ) ^ (4 * m) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hΦ_eq
    rw [QuadElt.norm_smul, QuadElt.norm_mul, norm_powElt, hψ0_norm, norm_alphaElt] at h1
    have hp : (A : ℤ) ^ (8 * m) * ((y : ℤ) ^ 2) ^ (2 * m)
       = ((A : ℤ) ^ (4 * m)) ^ 2 * (y : ℤ) ^ (4 * m) := by
     have e1 : ((y : ℤ) ^ 2) ^ (2 * m) = (y : ℤ) ^ (4 * m) := by
       rw [← pow_mul, show 2 * (2 * m) = 4 * m by omega]
     have e2 : ((A : ℤ) ^ (4 * m)) ^ 2 = (A : ℤ) ^ (8 * m) := by
       rw [← pow_mul, show 4 * m * 2 = 8 * m by omega]
     rw [e1, e2]
    have h2 : ((A : ℤ) ^ (4 * m)) ^ 2 * QuadElt.norm (rOf y) (sOf y) Φ
       = ((A : ℤ) ^ (4 * m)) ^ 2 * (y : ℤ) ^ (4 * m) := by linear_combination h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hΨ_norm : QuadElt.norm (rOf y) (sOf y) Ψ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * m) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hΨ_eq
    rw [QuadElt.norm_smul, QuadElt.norm_mul, norm_powElt, hη0_norm, norm_alphaElt] at h1
    have hp : (A : ℤ) ^ (4 * m) * ((y : ℤ) ^ 2) ^ m
       = ((A : ℤ) ^ (2 * m)) ^ 2 * (y : ℤ) ^ (2 * m) := by
     rw [← pow_mul, ← pow_mul]; congr 1; ring
    have h2 : ((A : ℤ) ^ (2 * m)) ^ 2 * QuadElt.norm (rOf y) (sOf y) Ψ
       = ((A : ℤ) ^ (2 * m)) ^ 2 * (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) := by
     linear_combination h1 + ((y : ℤ) - 1) * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hΦ_A : (A : ℤ) ^ (4 * m) ∣ phi CA Φ := by
    have h1 : (A : ℤ) ^ (4 * m) * (A : ℤ) ^ (4 * m)
       ∣ phi CA (QuadElt.smul ((A : ℤ) ^ (4 * m)) Φ) := by
     rw [hΦ_eq, ← pow_add, show 4 * m + 4 * m = 8 * m by omega]
     exact dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hψ0_CA _
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
  have hB2_alpha : (B : ℤ) ^ 2 ∣ phi (conjRoot y CB) (alphaElt y) :=
    dvd_phi_conj_alphaElt_of_sq hBa
     (dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 ≤ 4 * m + 2 * t)) hCB_poly) hCB_congr
  have hΦ_B : (B : ℤ) ^ (4 * m) ∣ phi (conjRoot y CB) Φ := by
    have hpoly : ((B : ℤ) ^ 2) ^ (2 * m) ∣ polyA y (conjRoot y CB) := by
     rw [polyA_conjRoot, ← pow_mul]
     exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have hα : (B : ℤ) ^ (4 * m) ∣ phi (conjRoot y CB) (powElt (rOf y) (sOf y) (alphaElt y) (2 * m)) := by
     rw [show 4 * m = 2 * (2 * m) by omega, pow_mul]; exact dvd_phi_pow_of_dvd (2 * m) hpoly hB2_alpha
    have h1 : (B : ℤ) ^ (4 * m) ∣ phi (conjRoot y CB) (QuadElt.smul ((A : ℤ) ^ (4 * m)) Φ) := by
     rw [hΦ_eq]
     exact dvd_phi_mul_right
       (by rwa [← pow_mul, show 2 * (2 * m) = 4 * m by omega] at hpoly) ψ0 hα
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h1
  have hΨ_A : (A : ℤ) ^ (2 * m) ∣ phi CA Ψ := by
    have h1 : (A : ℤ) ^ (2 * m) * (A : ℤ) ^ (2 * m)
       ∣ phi CA (QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ) := by
     rw [hΨ_eq, ← pow_add, show 2 * m + 2 * m = 4 * m by omega]
     exact dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hη0_CA _
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
  have hΨ_B : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) Ψ := by
    have hpoly : ((B : ℤ) ^ 2) ^ m ∣ polyA y (conjRoot y CB) := by
     rw [polyA_conjRoot, ← pow_mul]
     exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have hα : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) (powElt (rOf y) (sOf y) (alphaElt y) m) := by
     rw [pow_mul]; exact dvd_phi_pow_of_dvd m hpoly hB2_alpha
    have h1 : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) (QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ) := by
     rw [hΨ_eq]; exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly) η0 hα
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h1
  -- Step 3: y^(4mℓ) divides γ * conj(Φ)^ℓ, giving η with N(η) = (y-1)*y^(2m).
  set P := QuadElt.mul (rOf y) (sOf y) γ (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) Φ) ℓ)
  have hle_4mℓ : 4 * m * ℓ ≤ 2 * t := by omega
  have hP_A : ∃ wA, P = QuadElt.smul ((A : ℤ) ^ (4 * m * ℓ)) wA := by
    have h1 : (A : ℤ) ^ (4 * m * ℓ) ∣ phi CA P :=
     dvd_trans (pow_dvd_pow (A : ℤ) hle_4mℓ)
       (dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hγ_A _)
    have hpoly_bar : ((A : ℤ) ^ (4 * m)) ^ ℓ ∣ polyA y (conjRoot y CA) := by
     rw [polyA_conjRoot, ← pow_mul]
     exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly
    have hΦbar : (A : ℤ) ^ (4 * m) ∣ phi (conjRoot y CA) (QuadElt.conj (rOf y) Φ) := by
     rw [phi_conj, show rOf y - conjRoot y CA = CA by dsimp [conjRoot]; ring]; exact hΦ_A
    have h2 : (A : ℤ) ^ (4 * m * ℓ) ∣ phi (conjRoot y CA) P := by
     have hpow : (A : ℤ) ^ (4 * m * ℓ)
         ∣ phi (conjRoot y CA) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) Φ) ℓ) := by
       rw [pow_mul]; exact dvd_phi_pow_of_dvd ℓ hpoly_bar hΦbar
     exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_bar) γ hpow
    exact dvd_of_phi_both h1 h2 (isCoprime_pow_polyDerivA hAa hCA_congr (4 * m * ℓ))
  have hP_B : ∃ wB, P = QuadElt.smul ((B : ℤ) ^ (4 * m * ℓ)) wB := by
    have h1 : (B : ℤ) ^ (4 * m * ℓ) ∣ phi (conjRoot y CB) P :=
     dvd_trans (pow_dvd_pow (B : ℤ) hle_4mℓ)
       (dvd_phi_mul_left (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly) hγ_B _)
    have hpoly_pos : ((B : ℤ) ^ (4 * m)) ^ ℓ ∣ polyA y CB := by
     rw [← pow_mul]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have hΦbar : (B : ℤ) ^ (4 * m) ∣ phi CB (QuadElt.conj (rOf y) Φ) := by
     rw [phi_conj]; exact hΦ_B
    have h2 : (B : ℤ) ^ (4 * m * ℓ) ∣ phi CB P := by
     have hpow : (B : ℤ) ^ (4 * m * ℓ)
         ∣ phi CB (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) Φ) ℓ) := by
       rw [pow_mul]; exact dvd_phi_pow_of_dvd ℓ hpoly_pos hΦbar
     exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_pos) γ hpow
    exact dvd_of_phi_both h2 h1 (isCoprime_pow_polyDerivA hBa hCB_congr (4 * m * ℓ))
  obtain ⟨η, hη⟩ := smul_mul_of_isCoprime (hcopAB_Z.pow_left.pow_right) hP_A hP_B
  rw [← mul_pow, ← hyZ] at hη
  have hη_norm : QuadElt.norm (rOf y) (sOf y) η = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * m) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hη
    dsimp only [P] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, QuadElt.norm_conj, hΦ_norm, QuadElt.norm_smul] at h1
    have hp : (y : ℤ) ^ (2 * t) * ((y : ℤ) ^ (4 * m)) ^ ℓ
       = ((y : ℤ) ^ (4 * m * ℓ)) ^ 2 * (y : ℤ) ^ (2 * m) := by
     rw [← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; omega
    have h2 : ((y : ℤ) ^ (4 * m * ℓ)) ^ 2 * QuadElt.norm (rOf y) (sOf y) η
       = ((y : ℤ) ^ (4 * m * ℓ)) ^ 2 * (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) := by
     linear_combination -h1 + ((y : ℤ) - 1) * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hy0)) h2
  have hη_A : (A : ℤ) ^ (2 * m) ∣ phi CA η := by
    have h1 : (A : ℤ) ^ (2 * t) ∣ phi CA P :=
     dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hγ_A _
    rw [hη, hyZ, mul_pow, ← ht_split, pow_add, ← GoormaghtighHensel.smul_mul_smul] at h1
    have h2 := dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
    rw [phi_smul] at h2
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.pow_left.pow_right) h2
  have hη_B : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) η := by
    have h1 : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) P :=
     dvd_phi_mul_left (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly) hγ_B _
    rw [hη, hyZ, mul_pow, mul_comm ((A : ℤ) ^ (4 * m * ℓ)), ← ht_split, pow_add, ← GoormaghtighHensel.smul_mul_smul] at h1
    have h2 := dvd_phi_cancel_smul (pow_ne_zero _ hB0) h1
    rw [phi_smul] at h2
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h2
  -- Step 4: (y - 1) * y^(2m) divides η * conj(Ψ), yielding unit ζ and γ = ζ·Ψ·Φ^ℓ.
  set Q := QuadElt.mul (rOf y) (sOf y) η (QuadElt.conj (rOf y) Ψ)
  have hQ_A : ∃ w1, Q = QuadElt.smul ((A : ℤ) ^ (2 * m)) w1 := by
    have hpoly : (A : ℤ) ^ (2 * m) ∣ polyA y CA :=
     dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly
    have h1 : (A : ℤ) ^ (2 * m) ∣ phi CA Q := dvd_phi_mul_left hpoly hη_A _
    have h2 : (A : ℤ) ^ (2 * m) ∣ phi (conjRoot y CA) Q := by
     have hΨbar : (A : ℤ) ^ (2 * m) ∣ phi (conjRoot y CA) (QuadElt.conj (rOf y) Ψ) := by
       rw [phi_conj, show rOf y - conjRoot y CA = CA by dsimp [conjRoot]; ring]; exact hΨ_A
     exact dvd_phi_mul_right (by rwa [polyA_conjRoot]) η hΨbar
    exact dvd_of_phi_both h1 h2 (isCoprime_pow_polyDerivA hAa hCA_congr (2 * m))
  have hQ_B : ∃ w2, Q = QuadElt.smul ((B : ℤ) ^ (2 * m)) w2 := by
    have hpoly : (B : ℤ) ^ (2 * m) ∣ polyA y CB :=
     dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have h1 : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) Q :=
     dvd_phi_mul_left (by rwa [polyA_conjRoot]) hη_B _
    have h2 : (B : ℤ) ^ (2 * m) ∣ phi CB Q := by
     have hΨbar : (B : ℤ) ^ (2 * m) ∣ phi CB (QuadElt.conj (rOf y) Ψ) := by
       rw [phi_conj]; exact hΨ_B
     exact dvd_phi_mul_right hpoly η hΨbar
    exact dvd_of_phi_both h2 h1 (isCoprime_pow_polyDerivA hBa hCB_congr (2 * m))
  have hQ_y2m : ∃ w3, Q = QuadElt.smul ((y : ℤ) ^ (2 * m)) w3 := by
    obtain ⟨w, hw⟩ := smul_mul_of_isCoprime (hcopAB_Z.pow_left.pow_right) hQ_A hQ_B
    rw [← mul_pow, ← hyZ] at hw
    exact ⟨w, hw⟩
  -- For (y - 1) ∣ Q: both η and conj(Ψ) lie in R_{y-1} (ramified), so their product is divisible by y - 1.
  have hQ_y1 : ∃ w4, Q = QuadElt.smul ((y : ℤ) - 1) w4 := by
    obtain ⟨m', hm'⟩ := he
    have he' : Even (m' + m') := ⟨m', rfl⟩
    have hr : rOf y = 1 := by rw [hm']; simp [rOf, he']
    have hs : sOf y = (m' : ℤ) * (3 * (m' : ℤ) - 1) := by
     rw [hm']; simp only [sOf, if_pos he']
     have h4 : ((m' + m' : ℕ) : ℤ) * (3 * ((m' + m' : ℕ) : ℤ) - 2)
         = 4 * ((m' : ℤ) * (3 * (m' : ℤ) - 1)) := by
       push_cast; ring
     omega
    have hhalf : y / 2 = m' := by omega
    have hpolyR : ((y : ℤ) - 1) ∣ polyA y ((y / 2 : ℕ) : ℤ) := by
     rw [polyA, hhalf, hr, hs]
     refine ⟨2 * (m' : ℤ), ?_⟩
     have hy_m : (y : ℤ) = 2 * (m' : ℤ) := by exact_mod_cast (by omega : y = 2 * m')
     rw [hy_m]; ring
    have hη_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η := by
     have h1 : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) P := dvd_phi_mul_left hpolyR hR _
     rw [hη, phi_smul] at h1
     exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd (dvd_refl y)).pow_right h1
    have hΨ_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) Ψ := by
     have h1 : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ) := by
       rw [hΨ_eq]; exact dvd_phi_mul_left hpolyR hη0_R _
     rw [phi_smul] at h1
     exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hAa).pow_right h1
    have hΨbar_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (QuadElt.conj (rOf y) Ψ) := by
     rw [phi_conj, hr, hhalf]
     have hcongr : ((y : ℤ) - 1) ∣ (1 - (m' : ℤ)) - (m' : ℤ) := by
       refine ⟨-1, ?_⟩
       have hy_m : (y : ℤ) = 2 * (m' : ℤ) := by exact_mod_cast (by omega : y = 2 * m')
       linarith
     exact (dvd_phi_iff_of_congr hcongr Ψ).mpr (by rwa [hhalf] at hΨ_R)
    rw [hhalf] at hη_R hΨbar_R
    obtain ⟨q1, hq1⟩ := hη_R
    obtain ⟨q2, hq2⟩ := hΨbar_R
    dsimp [phi] at hq1 hq2
    have hy_m : (y : ℤ) = 2 * (m' : ℤ) := by exact_mod_cast (by omega : y = 2 * m')
    set Ψc := QuadElt.conj (rOf y) Ψ
    have hΨc_eq : Ψc = QuadElt.conj 1 Ψ := by
      show QuadElt.conj (rOf y) Ψ = QuadElt.conj 1 Ψ; rw [hr]
    have hx1 : η.x = (2 * (m' : ℤ) - 1) * q1 - (m' : ℤ) * η.y := by linear_combination hq1 + q1 * hy_m
    have hx2 : Ψc.x = (2 * (m' : ℤ) - 1) * q2 - (m' : ℤ) * Ψc.y := by linear_combination hq2 + q2 * hy_m
    refine ⟨⟨(2 * (m' : ℤ) - 1) * q1 * q2 - (m' : ℤ) * (q1 * Ψc.y + q2 * η.y) - (m' : ℤ) * η.y * Ψc.y,
            q1 * Ψc.y + q2 * η.y - η.y * Ψc.y⟩, ?_⟩
    dsimp only [Q]
    rw [hr, hs]
    apply QuadElt.ext
    · dsimp [QuadElt.mul, QuadElt.smul]; rw [← hΨc_eq, hy_m, hx1, hx2]; ring
    · dsimp [QuadElt.mul, QuadElt.smul]; rw [← hΨc_eq, hy_m, hx1, hx2]; ring
  obtain ⟨ζ, hζ⟩ := smul_mul_of_isCoprime
    (isCoprime_sub_one_of_dvd (dvd_refl y)).pow_right hQ_y1 hQ_y2m
  have hprod0 : ((y : ℤ) - 1) * (y : ℤ) ^ (2 * m) ≠ 0 := mul_ne_zero hy10 (pow_ne_zero _ hy0)
  have hζ_norm : QuadElt.norm (rOf y) (sOf y) ζ = 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hζ
    dsimp only [Q] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj, hΨ_norm, QuadElt.norm_smul] at h1
    have h2 : (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ζ
       = (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) ^ 2 * 1 := by linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 hprod0) h2
  have hη_eq : η = QuadElt.mul (rOf y) (sOf y) ζ Ψ := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf y) (sOf y) x Ψ) hζ
    dsimp only [Q] at h1
    rw [QuadElt.mul_assoc, mul_comm_qe (rOf y) (sOf y) (QuadElt.conj (rOf y) Ψ) Ψ,
       QuadElt.mul_conj, hΨ_norm,
       mul_comm_qe (rOf y) (sOf y) η ⟨((y : ℤ) - 1) * (y : ℤ) ^ (2 * m), 0⟩,
       ← GoormaghtighHensel.smul_eq_mul, mul_smul_left] at h1
    exact smul_cancel hprod0 h1
  have hγ_eq : γ = QuadElt.mul (rOf y) (sOf y) ζ
     (QuadElt.mul (rOf y) (sOf y) Ψ (powElt (rOf y) (sOf y) Φ ℓ)) := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf y) (sOf y) x
     (powElt (rOf y) (sOf y) Φ ℓ)) hη
    dsimp only [P] at h1
    rw [QuadElt.mul_assoc, powElt_conj_mul_self, hΦ_norm, ← pow_mul,
       mul_comm_qe (rOf y) (sOf y) γ ⟨(y : ℤ) ^ (4 * m * ℓ), 0⟩,
       ← GoormaghtighHensel.smul_eq_mul, mul_smul_left, hη_eq, QuadElt.mul_assoc] at h1
    exact smul_cancel (pow_ne_zero _ hy0) h1
  exact ⟨ζ, hζ_norm, hγ_eq⟩

#print axioms h2_pronic_y_ne_pm_one
#print axioms h2_ruleB_collapse_core

end GoormaghtighH2RuleB
