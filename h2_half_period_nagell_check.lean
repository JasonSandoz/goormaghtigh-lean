import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Zify
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Finsupp.Basic
import Mathlib.Data.Int.Lemmas
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Data.ZMod.Basic
import Mathlib.RingTheory.Coprime.Basic
-- === DEP: h2_real_quad_theory1.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theory 1: Real-Quadratic Dual in `ℤ[√(y - 1)]`

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `h2_square_plus_one_impossible`:
        For every `m ≥ 1` and `t ≥ 2`, `x^2 + x + 1 ≠ repunit (m^2 + 1) (2 * t)`.
  2. `realQuad_circle_period_kill`:
        General circle-group period reduction in `ℤ[√D] / M`: if `ε^P ≡ (1, 0) (mod M)` and
        no `r < P` gives `M ∣ U_r` with `Odd V_r`, then no `k : ℕ` satisfies it.
  3. `h2_square_base_odd_impossible`:
        For every even square base `y = z^2` (`z ≥ 2`), every odd-index term of the principal
        Pell sequence is odd, hence never equals `2 * z^(2t)`.
  4. `h2_square_base_principal_pos_kill` & `h2_square_base_principal_neg_kill`:
        For every even square base `y = z^2` (`z ≥ 2`) and `t ≥ 2`, on BOTH even branches
        `U_{2r - 2}(z)` and `U_{-2r - 2}(z)` of the principal class in `ℤ[√(z^2 - 1)]`,
        hitting `2 * z^(2t)` forces `z^2 ∣ r` and hence `z^2 ≤ t` (killing all `2 ≤ t < y`). -/

namespace GoormaghtighH2RealQuad

/-! ## 1. Repunit & Real-Quadratic Pell Identity -/

/-- Repunit `1 + y + y^2 + ... + y^(n - 1)`. -/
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

/-- Real-quadratic Pell form: `(2 * y^t)^2 - (y - 1) * (2 * x + 1)^2 =
3 * y + 1`. -/
theorem pell_real_quad_eq {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    (2 * (y : ℤ) ^ t) ^ 2 - ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 = 3 * (y : ℤ) + 1 := by
  have hrep := repunit_mul_sub_one (by omega : 1 ≤ y) (2 * t)
  rw [← hsol] at hrep
  have hz : ((y : ℤ) - 1) * ((x : ℤ) ^ 2 + (x : ℤ) + 1) + 1 = (y : ℤ) ^ (2 * t) := by
    zify [show 1 ≤ y by omega] at hrep
    exact hrep
  have hpow : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by
    rw [pow_mul', sq]
  linear_combination 4 * hpow - 4 * hz

/-! ## 2. Theorem T1-1: Universal Infinite-Family Kill `y = m^2 + 1`
-/

private theorem two_mul_pow_gt_three_mul_add_one {y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) :
    3 * y + 1 < 2 * y ^ t := by
  have hpow : y ^ 2 ≤ y ^ t := Nat.pow_le_pow_right (by omega) ht
  by_cases hy2 : y = 2
  · subst hy2
    have : 2 * 2 ^ 2 ≤ 2 * 2 ^ t := Nat.mul_le_mul_left 2 hpow
    omega
  · have hy3 : 3 ≤ y := by omega
    have hsq : 3 * y ≤ y ^ 2 := by
       rw [sq]
       exact Nat.mul_le_mul_right y hy3
    have hmul : 6 * y ≤ 2 * y ^ t := by
       calc 6 * y = 2 * (3 * y) := by ring
         _ ≤ 2 * y ^ 2 := Nat.mul_le_mul_left 2 hsq
         _ ≤ 2 * y ^ t := Nat.mul_le_mul_left 2 hpow
    omega

/-- **Theorem T1-1**: For EVERY `m ≥ 1` and `t ≥ 2`, `x^2 + x + 1 =
repunit (m^2 + 1) (2 * t)`
    has NO solutions. -/
theorem h2_square_plus_one_impossible {x m t : ℕ} (hm : 1 ≤ m) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 1) (2 * t)) : False := by
  set y := m ^ 2 + 1
  have hy : 2 ≤ y := by
    have : 1 ≤ m ^ 2 := Nat.pow_pos hm
    omega
  have hpell := pell_real_quad_eq hy hsol
  set u : ℤ := 2 * (y : ℤ) ^ t
  set v : ℤ := (m : ℤ) * (2 * (x : ℤ) + 1)
  have hdiff : (u - v) * (u + v) = 3 * (y : ℤ) + 1 := by
    have hy1 : (y : ℤ) - 1 = (m : ℤ) ^ 2 := by dsimp [y]; push_cast; ring
    rw [hy1] at hpell
    dsimp only [u, v]
    linear_combination hpell
  have hu_nonneg : 0 ≤ u := by positivity
  have hv_nonneg : 0 ≤ v := by positivity
  have hsum_gt : 3 * (y : ℤ) + 1 < u + v := by
    have hnat : 3 * y + 1 < 2 * y ^ t := two_mul_pow_gt_three_mul_add_one hy ht
    have hz : 3 * (y : ℤ) + 1 < u := by dsimp [u]; exact_mod_cast hnat
    linarith
  have hsub_pos : 1 ≤ u - v := by
    by_contra hle
    have hle0 : u - v ≤ 0 := by omega
    have hprod_le : (u - v) * (u + v) ≤ 0 :=
       mul_nonpos_of_nonpos_of_nonneg hle0 (by linarith)
    omega
  have hprod_ge : u + v ≤ (u - v) * (u + v) := by
    have := mul_le_mul_of_nonneg_right hsub_pos (show 0 ≤ u + v by linarith)
    simpa only [one_mul] using this
  omega

/-! ## 3. Theorem T1-2: General Real-Quadratic Circle-Group Engine
(`ℤ[√D]`) -/

/-- Multiplication in `ℤ[√D]` represented as pairs `(u, v)` for `u +
v√D`. -/
def rqMul (D : ℤ) (a b : ℤ × ℤ) : ℤ × ℤ :=
  (a.1 * b.1 + D * a.2 * b.2, a.1 * b.2 + a.2 * b.1)

/-- Norm `N(u + v√D) = u^2 - D * v^2`. -/
def rqNorm (D : ℤ) (a : ℤ × ℤ) : ℤ :=
  a.1 ^ 2 - D * a.2 ^ 2

/-- Nonnegative powers in `ℤ[√D]`. -/
def rqPow (D : ℤ) (a : ℤ × ℤ) : ℕ → ℤ × ℤ
  | 0 => (1, 0)
  | n + 1 => rqMul D (rqPow D a n) a

theorem rqMul_assoc (D : ℤ) (a b c : ℤ × ℤ) :
    rqMul D (rqMul D a b) c = rqMul D a (rqMul D b c) := by
  ext <;> dsimp [rqMul] <;> ring

theorem rqNorm_mul (D : ℤ) (a b : ℤ × ℤ) :
    rqNorm D (rqMul D a b) = rqNorm D a * rqNorm D b := by
  dsimp [rqNorm, rqMul]; ring

theorem rqPow_add (D : ℤ) (a : ℤ × ℤ) (m : ℕ) :
    ∀ n : ℕ, rqPow D a (m + n) = rqMul D (rqPow D a m) (rqPow D a n)
  | 0 => by ext <;> dsimp [rqPow, rqMul] <;> ring
  | n + 1 => by
    rw [← Nat.add_assoc, rqPow, rqPow_add D a m n, rqPow, rqMul_assoc]

theorem rqPow_mul (D : ℤ) (a : ℤ × ℤ) (m : ℕ) :
    ∀ n : ℕ, rqPow D a (m * n) = rqPow D (rqPow D a m) n
  | 0 => rfl
  | n + 1 => by
    rw [Nat.mul_succ, rqPow_add, rqPow_mul D a m n, rqPow]

/-- Multiplication in `(ZMod M)[√D]`. -/
def rqMulMod (D : ℤ) (M : ℕ) (a b : ZMod M × ZMod M) : ZMod M × ZMod M :=
  (a.1 * b.1 + (D : ZMod M) * a.2 * b.2, a.1 * b.2 + a.2 * b.1)

/-- Powers in `(ZMod M)[√D]`. -/
def rqPowMod (D : ℤ) (M : ℕ) (a : ZMod M × ZMod M) : ℕ → ZMod M × ZMod M
  | 0 => (1, 0)
  | n + 1 => rqMulMod D M (rqPowMod D M a n) a

def rqCast (M : ℕ) (a : ℤ × ℤ) : ZMod M × ZMod M :=
  ((a.1 : ZMod M), (a.2 : ZMod M))

theorem rqCast_mul (D : ℤ) (M : ℕ) (a b : ℤ × ℤ) :
    rqCast M (rqMul D a b) = rqMulMod D M (rqCast M a) (rqCast M b) := by
  ext <;> dsimp [rqCast, rqMul, rqMulMod] <;> push_cast <;> ring

theorem rqCast_pow (D : ℤ) (M : ℕ) (a : ℤ × ℤ) :
    ∀ n : ℕ, rqCast M (rqPow D a n) = rqPowMod D M (rqCast M a) n
  | 0 => by ext <;> simp [rqCast, rqPow, rqPowMod]
  | n + 1 => by rw [rqPow, rqCast_mul, rqCast_pow D M a n, rqPowMod]

private theorem rqPowMod_one (D : ℤ) (M : ℕ) :
    ∀ n : ℕ, rqPowMod D M (1, 0) n = (1, 0)
  | 0 => rfl
  | n + 1 => by
    rw [rqPowMod, rqPowMod_one D M n]
    ext <;> dsimp [rqMulMod] <;> ring

/-- **Theorem T1-2 (General Real-Quadratic Circle-Group Period
Kill)**:
    If `ε^P ≡ (1, 0) (mod M)` with `1 ≤ M`, `2 ∣ M`, `1 ≤ P`, and no residue `r < P` gives
    `U_r ≡ 0 (mod M)` with `V_r` odd, then NO `k : ℕ` can satisfy
    `M ∣ (α₀ * ε^k).1` and `Odd (α₀ * ε^k).2`. -/
theorem realQuad_circle_period_kill {D : ℤ} {M P : ℕ} (hM : 1 ≤ M) (hP : 1 ≤ P) (h2M : 2 ∣ M)
    (α₀ ε : ℤ × ℤ)
    (hper : rqPowMod D M (rqCast M ε) P = (1, 0))
    (hcheck : ∀ r ∈ Finset.range P,
       (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) r)).1 = 0 →
       Even ((rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) r)).2.val)) :
    ∀ k : ℕ, (M : ℤ) ∣ (rqMul D α₀ (rqPow D ε k)).1 →
       ¬ Odd (rqMul D α₀ (rqPow D ε k)).2 := by
  intro k hMdvd hOdd
  haveI : NeZero M := ⟨by omega⟩
  have hred : rqCast M (rqPow D ε k) = rqPowMod D M (rqCast M ε) (k % P) := by
    have hdiv : k = P * (k / P) + k % P := (Nat.div_add_mod k P).symm
    conv_lhs => rw [hdiv, rqPow_add, rqPow_mul, rqCast_mul, rqCast_pow, rqCast_pow,
       rqCast_pow, hper, rqPowMod_one]
    ext <;> dsimp [rqMulMod] <;> ring
  have hcast : rqCast M (rqMul D α₀ (rqPow D ε k)) =
       rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P)) := by
    rw [rqCast_mul, hred]
  have h1 : (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).1 = 0 := by
    have h0 : ((rqMul D α₀ (rqPow D ε k)).1 : ZMod M) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ M).mpr hMdvd
    have heq : ((rqMul D α₀ (rqPow D ε k)).1 : ZMod M) =
        (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).1 :=
      congr_arg Prod.fst hcast
    exact heq.symm.trans h0
  have hEven_val' : Even ((rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).2.val) :=
    hcheck (k % P) (Finset.mem_range.mpr (Nat.mod_lt k (by omega))) h1
  have heq2 : ((rqMul D α₀ (rqPow D ε k)).2 : ZMod M) =
      (rqMulMod D M (rqCast M α₀) (rqPowMod D M (rqCast M ε) (k % P))).2 :=
    congr_arg Prod.snd hcast
  have hEven_val : Even ((rqMul D α₀ (rqPow D ε k)).2 : ZMod M).val := by
    rwa [heq2]
  set v : ℤ := (rqMul D α₀ (rqPow D ε k)).2
  have hcast_val : (((v : ZMod M).val : ℤ) : ZMod M) = (v : ZMod M) := by
    push_cast
    exact ZMod.natCast_zmod_val (v : ZMod M)
  have hMsub : (M : ℤ) ∣ v - ((v : ZMod M).val : ℤ) :=
    (ZMod.intCast_eq_intCast_iff_dvd_sub ((v : ZMod M).val : ℤ) v M).mp hcast_val
  have h2sub : (2 : ℤ) ∣ v - ((v : ZMod M).val : ℤ) :=
    dvd_trans (by exact_mod_cast h2M) hMsub
  obtain ⟨q, hq⟩ := h2sub
  obtain ⟨a, ha⟩ := hEven_val
  obtain ⟨b, hb⟩ := hOdd
  omega

/-! ## 4. Theorem T1-3: Square Bases `y = z^2` (Principal Class, All
Even `z ≥ 2`) -/

/-- Universal alternating binomial transform `∑_{j=0}^r C(r, j) *
(-1)^(r - j) * c^j * a j`. -/
def binomAlt (a : ℕ → ℤ) (c : ℤ) (r : ℕ) : ℤ :=
  ∑ j ∈ Finset.range (r + 1), (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j

private theorem binomAlt_shift (a : ℕ → ℤ) (c : ℤ) (r : ℕ) :
    binomAlt a c (r + 1) + binomAlt a c r = c * binomAlt (fun j => a (j + 1)) c r := by
  dsimp only [binomAlt]
  rw [Finset.sum_range_succ'
         (fun j => (Nat.choose (r + 1) j : ℤ) * (-1) ^ (r + 1 - j) * c ^ j * a j) (r + 1)]
  simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, pow_zero,
    Nat.succ_sub_succ_eq_sub]
  have hsplit :
       ∑ k ∈ Finset.range (r + 1),
         (Nat.choose (r + 1) (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
       = (∑ k ∈ Finset.range (r + 1),
           (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)) +
         (∑ k ∈ Finset.range (r + 1),
           (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)) := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [Nat.choose_succ_succ]; push_cast; ring
  rw [hsplit]
  have h1 :
       ∑ k ∈ Finset.range (r + 1),
         (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
       = c * ∑ k ∈ Finset.range (r + 1),
           (Nat.choose r k : ℤ) * (-1) ^ (r - k) * c ^ k * a (k + 1) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [pow_succ]; ring
  have h2 :
       ∑ k ∈ Finset.range (r + 1),
         (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - k) * c ^ (k + 1) * a (k + 1)
       = -(∑ k ∈ Finset.range r,
           (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - (k + 1)) * c ^ (k + 1) * a (k + 1)) := by
    rw [Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (Nat.lt_succ_self r)]
    simp only [Nat.cast_zero, zero_mul, add_zero, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun k hk => ?_
    have hlt : k < r := Finset.mem_range.mp hk
    have hpow : (-1 : ℤ) ^ (r - k) = -((-1 : ℤ) ^ (r - (k + 1))) := by
       rw [show r - k = (r - (k + 1)) + 1 by omega, pow_succ]; ring
    rw [hpow]; ring
  have h3 :
       ∑ j ∈ Finset.range (r + 1), (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j
       = (∑ k ∈ Finset.range r,
           (Nat.choose r (k + 1) : ℤ) * (-1) ^ (r - (k + 1)) * c ^ (k + 1) * a (k + 1)) +
         (-1) ^ r * a 0 := by
    rw [Finset.sum_range_succ'
           (fun j => (Nat.choose r j : ℤ) * (-1) ^ (r - j) * c ^ j * a j) r]
    simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, Nat.sub_zero, pow_zero, mul_one]
  rw [h1, h2, h3, pow_succ]
  ring

private theorem binomAlt_recurrence {a : ℕ → ℤ} {c : ℤ}
    (hrec : ∀ j : ℕ, a (j + 2) = c * a (j + 1) - a j) (r : ℕ) :
    binomAlt a c (r + 2) = (c ^ 2 - 2) * binomAlt a c (r + 1) - binomAlt a c r := by
  have h1 := binomAlt_shift a c r
  have h2 := binomAlt_shift a c (r + 1)
  have h3 := binomAlt_shift (fun j => a (j + 1)) c r
  have h4 : binomAlt (fun j => a (j + 2)) c r =
       c * binomAlt (fun j => a (j + 1)) c r - binomAlt a c r := by
    dsimp only [binomAlt]
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hrec j]; ring
  linear_combination h2 + c * h3 + c ^ 2 * h4 - c ^ 2 * h1 + h1

/-- Auxiliary recurrence `a (j + 2) = 2 * z * a (j + 1) - a j`. -/
def sqAuxSeq (z a1 : ℤ) : ℕ → ℤ
  | 0 => 2 * z ^ 3
  | 1 => a1
  | n + 2 => 2 * z * sqAuxSeq z a1 (n + 1) - sqAuxSeq z a1 n

/-- Positive even branch `U_{2r - 2}(z)` for `r : ℕ` (`r = 0 ↦ U_{-2} =
2z^3`, `r = 1 ↦ U_0 = 2z`). -/
def sqBasePos (z : ℤ) : ℕ → ℤ
  | 0 => 2 * z ^ 3
  | 1 => 2 * z
  | r + 2 => (4 * z ^ 2 - 2) * sqBasePos z (r + 1) - sqBasePos z r

/-- Negative even branch `U_{-2r - 2}(z)` for `r : ℕ` (`r = 0 ↦ U_{-2}
= 2z^3`, `r = 1 ↦ U_{-4}`). -/
def sqBaseNeg (z : ℤ) : ℕ → ℤ
  | 0 => 2 * z ^ 3
  | 1 => 8 * z ^ 5 - 4 * z ^ 3 - 2 * z
  | r + 2 => (4 * z ^ 2 - 2) * sqBaseNeg z (r + 1) - sqBaseNeg z r

/-- Odd-index recurrence `U_{2k + 1}` or `U_{-2k - 1}`: `S(k + 2) =
(4z^2 - 2) S(k + 1) - S(k)`. -/
def sqBaseOdd (z u0 u1 : ℤ) : ℕ → ℤ
  | 0 => u0
  | 1 => u1
  | k + 2 => (4 * z ^ 2 - 2) * sqBaseOdd z u0 u1 (k + 1) - sqBaseOdd z u0 u1 k

/-- **Odd-Index Kill**: Any sequence with `S(k + 2) = (4z^2 - 2) S(k +
1) - S(k)` and odd
    initial terms (`U_1 = 3z^2 - 1, U_3 = 12z^4 - 11z^2 + 1`, or `U_{-1} = z^2 + 1, U_{-3} = 4z^4 - z^2 - 1`
    for even `z`) is ALWAYS odd, hence never equals `2 * z^(2t)`. -/
theorem h2_square_base_odd_impossible (z u0 u1 : ℤ) (h0 : Odd u0) (h1 : Odd u1) :
    ∀ k : ℕ, Odd (sqBaseOdd z u0 u1 k) := by
  intro k
  induction k using Nat.strong_induction_on with
  | h k ih =>
    match k with
    | 0 => exact h0
    | 1 => exact h1
    | m + 2 =>
       obtain ⟨a, ha⟩ := ih m (by omega)
       dsimp only [sqBaseOdd]
       refine ⟨(2 * z ^ 2 - 1) * sqBaseOdd z u0 u1 (m + 1) - a - 1, ?_⟩
       rw [ha]; ring

private theorem sqBasePos_eq_binom (z : ℤ) :
    ∀ r : ℕ, sqBasePos z r = binomAlt (sqAuxSeq z (z ^ 2 + 1)) (2 * z) r := by
  intro r
  induction r using Nat.strong_induction_on with
  | h r ih =>
    match r with
    | 0 => simp [sqBasePos, binomAlt, sqAuxSeq]
    | 1 =>
       simp only [sqBasePos, binomAlt, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
         zero_add, Nat.choose_zero_right, Nat.choose_self, Nat.cast_one, Nat.sub_zero, Nat.sub_self,
         pow_zero, pow_one, one_mul, sqAuxSeq]
       ring
    | m + 2 =>
       have ih0 := ih m (by omega)
       have ih1 := ih (m + 1) (by omega)
       have hrec := binomAlt_recurrence (a := sqAuxSeq z (z ^ 2 + 1)) (c := 2 * z) (fun j => rfl) m
       dsimp only [sqBasePos]
       rw [ih0, ih1, hrec]
       ring

private theorem sqBaseNeg_eq_binom (z : ℤ) :
    ∀ r : ℕ, sqBaseNeg z r = binomAlt (sqAuxSeq z (4 * z ^ 4 - z ^ 2 - 1)) (2 * z) r := by
  intro r
  induction r using Nat.strong_induction_on with
  | h r ih =>
    match r with
    | 0 => simp [sqBaseNeg, binomAlt, sqAuxSeq]
    | 1 =>
       simp only [sqBaseNeg, binomAlt, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty,
         zero_add, Nat.choose_zero_right, Nat.choose_self, Nat.cast_one, Nat.sub_zero, Nat.sub_self,
         pow_zero, pow_one, one_mul, sqAuxSeq]
       ring
    | m + 2 =>
       have ih0 := ih m (by omega)
       have ih1 := ih (m + 1) (by omega)
       have hrec := binomAlt_recurrence (a := sqAuxSeq z (4 * z ^ 4 - z ^ 2 - 1)) (c := 2 * z)
         (fun j => rfl) m
       dsimp only [sqBaseNeg]
       rw [ih0, ih1, hrec]
       ring

/-! ### Elementary `p`-adic Binomial Valuation Core (Handles Both `p =
2` and Odd `p ≥ 3`) -/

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

private theorem two_pow_ge_add_two : ∀ a : ℕ, 2 ≤ a → a + 2 ≤ 2 ^ a
  | 0, h => by omega
  | 1, h => by omega
  | 2, _ => by norm_num
  | a + 3, _ => by
    have ih := two_pow_ge_add_two (a + 2) (by omega)
    rw [pow_succ]; omega

private theorem three_pow_ge_add_two : ∀ a : ℕ, 1 ≤ a → a + 2 ≤ 3 ^ a
  | 0, h => by omega
  | 1, _ => by norm_num
  | a + 2, _ => by
    have ih := three_pow_ge_add_two (a + 1) (by omega)
    rw [pow_succ]; omega

private theorem valuation_gap_strict {p m j a u : ℕ} (hp : Nat.Prime p) (hm : 1 ≤ m)
    (hm2 : p = 2 → 2 ≤ m) (hj : 2 ≤ j) (hfac : j = p ^ a * u) (hu : ¬ p ∣ u) :
    a + m + 1 ≤ j * m := by
  have hu1 : 1 ≤ u := by
    rcases Nat.eq_zero_or_pos u with rfl | h
    · exact absurd (dvd_zero p) hu
    · exact h
  rcases Nat.eq_zero_or_pos a with rfl | ha1
  · have h2m : 2 * m ≤ j * m := Nat.mul_le_mul_right m hj
    omega
  · by_cases hp2 : p = 2
    · subst hp2
      have hm2' : 2 ≤ m := hm2 rfl
      by_cases ha2 : a = 1
      · subst ha2
        have hj2 : 2 ≤ j := hj
        have h2m : 2 * m ≤ j * m := Nat.mul_le_mul_right m hj2
        omega
      · have hle : a + 2 ≤ j := by
          have h1 := two_pow_ge_add_two a (by omega)
          have h2 : 2 ^ a ≤ 2 ^ a * u := Nat.le_mul_of_pos_right _ hu1
          omega
        have hmul : (a + 2) * m ≤ j * m := Nat.mul_le_mul_right m hle
        have ham : a ≤ a * m := Nat.le_mul_of_pos_right a (by omega)
        have hring : (a + 2) * m = a * m + 2 * m := by ring
        omega
    · have hp3 : 3 ≤ p := by have := hp.two_le; omega
      have hle : a + 2 ≤ j := by
        have h1 := three_pow_ge_add_two a ha1
        have h2 : 3 ^ a ≤ p ^ a := Nat.pow_le_pow_left hp3 a
        have h3 : p ^ a ≤ p ^ a * u := Nat.le_mul_of_pos_right _ hu1
        omega
      have hmul : (a + 2) * m ≤ j * m := Nat.mul_le_mul_right m hle
      have ham : a ≤ a * m := Nat.le_mul_of_pos_right a (by omega)
      have hring : (a + 2) * m = a * m + 2 * m := by ring
      omega

private theorem pow_dvd_choose_mul_pow_strict {p v m r j : ℕ} (hp : Nat.Prime p)
    (hm : 1 ≤ m) (hm2 : p = 2 → 2 ≤ m) (hr : 1 ≤ r) (hj : 2 ≤ j) (hr_dvd : p ^ v ∣ r) :
    p ^ (v + m + 1) ∣ Nat.choose r j * p ^ (j * m) := by
  obtain ⟨a, u, hfac, hu⟩ := exists_pow_mul_not_dvd hp j (by omega)
  have hgap : a + m + 1 ≤ j * m := valuation_gap_strict hp hm hm2 hj hfac hu
  have hchoose : r * Nat.choose (r - 1) (j - 1) = Nat.choose r j * j := by
    obtain ⟨r', rfl⟩ : ∃ r', r = r' + 1 := ⟨r - 1, by omega⟩
    obtain ⟨j', rfl⟩ : ∃ j', j = j' + 1 := ⟨j - 1, by omega⟩
    suffices haux : ∀ a b : ℕ, (a + 1) * Nat.choose a b = Nat.choose (a + 1) (b + 1) * (b + 1) from
      haux r' j'
    intro a; induction a with
    | zero => intro b; cases b with | zero => simp | succ n => simp [Nat.choose_eq_zero_of_lt]
    | succ a ih =>
      intro b; cases b with
      | zero => simp [Nat.choose_one_right]
      | succ b =>
        have h1 := ih b
        have h2 := ih (b + 1)
        have h3 : Nat.choose (a + 1) (b + 1) = Nat.choose a b + Nat.choose a (b + 1) :=
          Nat.choose_succ_succ a b
        rw [Nat.choose_succ_succ (a + 1) (b + 1), Nat.choose_succ_succ a b]
        simp only [Nat.succ_eq_add_one]
        zify at h1 h2 h3 ⊢
        linear_combination h1 + h2 + ((b : ℤ) + 1) * h3
  have hdvd_lhs : p ^ (a + (v + m + 1)) ∣ r * Nat.choose (r - 1) (j - 1) * p ^ (j * m) := by
    have h1 : p ^ v ∣ r * Nat.choose (r - 1) (j - 1) := dvd_mul_of_dvd_left hr_dvd _
    have h2 : p ^ (a + m + 1) ∣ p ^ (j * m) := pow_dvd_pow p hgap
    have h3 := mul_dvd_mul h1 h2
    rwa [← pow_add, show v + (a + m + 1) = a + (v + m + 1) by omega] at h3
  have hdvd_lhs' : p ^ a * p ^ (v + m + 1) ∣ p ^ a * (u * (Nat.choose r j * p ^ (j * m))) := by
    have hrew : r * Nat.choose (r - 1) (j - 1) * p ^ (j * m) =
        p ^ a * (u * (Nat.choose r j * p ^ (j * m))) := by
      rw [hchoose, hfac]; ring
    rwa [← pow_add, ← hrew]
  have hcancel : p ^ (v + m + 1) ∣ u * (Nat.choose r j * p ^ (j * m)) :=
    (mul_dvd_mul_iff_left (pow_ne_zero a hp.ne_zero)).mp hdvd_lhs'
  have hcop : Nat.Coprime (p ^ (v + m + 1)) u :=
    (hp.coprime_iff_not_dvd.mpr hu).pow_left (v + m + 1)
  exact hcop.dvd_of_dvd_mul_left hcancel

/-- Core `z^2 ∣ r` theorem for ANY branch `a` with `a 0 = 2 * z^3` and
`a 1` coprime to `z`. -/
private theorem z2_dvd_r_of_binomAlt {z t r : ℕ} {a : ℕ → ℤ}
    (hz : 2 ≤ z) (heven : Even z) (ht : 2 ≤ t) (hr : 1 ≤ r)
    (ha0 : a 0 = 2 * (z : ℤ) ^ 3)
    (ha1_cop : ∀ p : ℕ, Nat.Prime p → p ∣ z → ¬ ((p : ℤ) ∣ a 1))
    (hdvd : 2 * (z : ℤ) ^ (2 * t) ∣ binomAlt a (2 * (z : ℤ)) r) :
    z ^ 2 ∣ r := by
  have hz_ne : z ≠ 0 := by omega
  have hr_ne : r ≠ 0 := by omega
  rw [← Nat.factorization_le_iff_dvd (pow_ne_zero 2 hz_ne) hr_ne]
  intro p
  rw [Nat.factorization_pow, Finsupp.smul_apply, smul_eq_mul]
  by_cases hpz : p ∣ z
  · by_cases hp : Nat.Prime p
    · set e := z.factorization p
      have he1 : 1 ≤ e := (hp.dvd_iff_one_le_factorization hz_ne).mp hpz
      have hp_ez : p ^ e ∣ z := Nat.ordProj_dvd z p
      obtain ⟨z', hz'⟩ := hp_ez
      have hpz'_not : ¬ p ∣ z' := by
        intro hdiv
        have hpe1 : p ^ (e + 1) ∣ z := by
          obtain ⟨q, rfl⟩ := hdiv
          exact ⟨q, by rw [hz', pow_succ]; ring⟩
        have hle := (hp.pow_dvd_iff_le_factorization hz_ne).mp hpe1
        omega
      by_contra hlt_fac
      have hlt : r.factorization p < 2 * e := by omega
      set v := r.factorization p
      have hpr_dvd : p ^ v ∣ r := Nat.ordProj_dvd r p
      obtain ⟨u, hu_eq⟩ := hpr_dvd
      have hpu_not : ¬ p ∣ u := by
        intro hdiv
        have hpv1 : p ^ (v + 1) ∣ r := by
          obtain ⟨q, rfl⟩ := hdiv
          exact ⟨q, by rw [hu_eq, pow_succ]; ring⟩
        have hle := (hp.pow_dvd_iff_le_factorization hr_ne).mp hpv1
        omega
      set m := if p = 2 then e + 1 else e
      have hm1 : 1 ≤ m := by dsimp [m]; split_ifs <;> omega
      have hm2 : p = 2 → 2 ≤ m := by intro h; dsimp [m]; rw [if_pos h]; omega
      -- Express `2 * z = p^m * w` with `¬ p ∣ w`
      have h2z_fac : ∃ w : ℕ, 2 * z = p ^ m * w ∧ ¬ p ∣ w := by
        by_cases hp2 : p = 2
        · refine ⟨z', ?_, hpz'_not⟩
          dsimp [m]; rw [if_pos hp2, pow_succ', hz', hp2]; ring
        · refine ⟨2 * z', ?_, ?_⟩
          · dsimp [m]; rw [if_neg hp2, hz']; ring
          · intro h2z'
            rcases hp.dvd_mul.mp h2z' with h2 | hz'd
            · have := Nat.le_of_dvd (by omega) h2
              have := hp.two_le; omega
            · exact hpz'_not hz'd
      obtain ⟨w, h2z_eq, hpw_not⟩ := h2z_fac
      have hpm_2z : (p : ℤ) ^ m ∣ 2 * (z : ℤ) := ⟨(w : ℤ), by exact_mod_cast h2z_eq⟩
      -- Target `2 * z^(2t)` is divisible by `p^(v + m + 1)`
      have htarg : (p : ℤ) ^ (v + m + 1) ∣ 2 * (z : ℤ) ^ (2 * t) := by
        have h1 : (p : ℤ) ^ m ∣ 2 * (z : ℤ) := hpm_2z
        have h2 : (p : ℤ) ^ ((2 * t - 1) * e) ∣ (z : ℤ) ^ (2 * t - 1) := by
          rw [pow_mul']; exact pow_dvd_pow_of_dvd ⟨(z' : ℤ), by exact_mod_cast hz'⟩ _
        have hmul : (p : ℤ) ^ (m + (2 * t - 1) * e) ∣ 2 * (z : ℤ) ^ (2 * t) := by
          rw [pow_add]
          have hpow : 2 * (z : ℤ) ^ (2 * t) = (2 * (z : ℤ)) * (z : ℤ) ^ (2 * t - 1) := by
            have hexp1 : 2 * t = (2 * t - 1) + 1 := by omega
            conv_lhs => rw [hexp1, pow_succ]
            ring
          rw [hpow]; exact mul_dvd_mul h1 h2
        have hexp : v + m + 1 ≤ m + (2 * t - 1) * e := by
          have : 3 * e ≤ (2 * t - 1) * e := Nat.mul_le_mul_right e (by omega)
          omega
        exact dvd_trans (pow_dvd_pow (p : ℤ) hexp) hmul
      -- `j = 0` term `2 * z^3` is divisible by `p^(v + m + 1)`
      have hj0 : (p : ℤ) ^ (v + m + 1) ∣ (-1 : ℤ) ^ r * a 0 := by
        rw [ha0]
        have h2 : (p : ℤ) ^ (2 * e) ∣ (z : ℤ) ^ 2 := by
          rw [pow_mul']; exact pow_dvd_pow_of_dvd ⟨(z' : ℤ), by exact_mod_cast hz'⟩ 2
        have hmul : (p : ℤ) ^ (m + 2 * e) ∣ 2 * (z : ℤ) ^ 3 := by
          rw [pow_add, show 2 * (z : ℤ) ^ 3 = (2 * (z : ℤ)) * (z : ℤ) ^ 2 by ring]
          exact mul_dvd_mul hpm_2z h2
        exact dvd_mul_of_dvd_right (dvd_trans (pow_dvd_pow (p : ℤ) (by omega)) hmul) _
      -- Split `binomAlt` into `j = 0`, `j = 1`, and `j ≥ 2`
      obtain ⟨r', rfl⟩ : ∃ r', r = r' + 1 := ⟨r - 1, by omega⟩
      have hfull : (p : ℤ) ^ (v + m + 1) ∣ binomAlt a (2 * (z : ℤ)) (r' + 1) :=
        dvd_trans htarg hdvd
      dsimp only [binomAlt] at hfull
      rw [Finset.sum_range_succ'
            (fun j => (Nat.choose (r' + 1) j : ℤ) * (-1) ^ (r' + 1 - j) * (2 * (z : ℤ)) ^ j * a j)
            (r' + 1)] at hfull
      simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, mul_one, Nat.sub_zero, pow_zero,
        Nat.succ_sub_succ_eq_sub] at hfull
      rw [Finset.sum_range_succ'
            (fun k => (Nat.choose (r' + 1) (k + 1) : ℤ) * (-1) ^ (r' - k) * (2 * (z : ℤ)) ^ (k + 1) * a (k + 1))
            r'] at hfull
      simp only [zero_add, Nat.choose_one_right, Nat.sub_zero, pow_one] at hfull
      have htail : (p : ℤ) ^ (v + m + 1) ∣
          ∑ x ∈ Finset.range r',
            (Nat.choose (r' + 1) (x + 2) : ℤ) * (-1) ^ (r' - (x + 1)) * (2 * (z : ℤ)) ^ (x + 2) * a (x + 2) := by
        refine Finset.dvd_sum fun x _ => ?_
        set j := x + 2
        have hch : (p : ℤ) ^ (v + m + 1) ∣ (Nat.choose (r' + 1) j : ℤ) * (p : ℤ) ^ (j * m) := by
          exact_mod_cast pow_dvd_choose_mul_pow_strict hp hm1 hm2 (by omega) (by omega) ⟨u, hu_eq⟩
        have h2z_j : (p : ℤ) ^ (j * m) ∣ (2 * (z : ℤ)) ^ j := by
          rw [pow_mul']; exact pow_dvd_pow_of_dvd hpm_2z j
        obtain ⟨q, hq⟩ := h2z_j
        rw [hq]
        have hrew : (Nat.choose (r' + 1) j : ℤ) * (-1) ^ (r' - (x + 1)) * ((p : ℤ) ^ (j * m) * q) * a j =
            ((Nat.choose (r' + 1) j : ℤ) * (p : ℤ) ^ (j * m)) * ((-1) ^ (r' - (x + 1)) * q * a j) := by ring
        rw [hrew]
        exact dvd_mul_of_dvd_left hch _
      have hj1 : (p : ℤ) ^ (v + m + 1) ∣
          ((r' + 1 : ℕ) : ℤ) * (-1) ^ r' * (2 * (z : ℤ)) * a 1 := by
        have h1 := dvd_sub hfull hj0
        simp only [add_sub_cancel_right] at h1
        have h2 := dvd_sub h1 htail
        simpa only [add_sub_cancel_left] using h2
      -- Contradiction: `((r' + 1) * (2 * z) * a 1) = p^(v + m) * (u * w * a 1)` with `p ∤ u * w * a 1`
      have hsign : (p : ℤ) ^ (v + m + 1) ∣ ((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1 := by
        have hrew : ((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1 =
            (-1) ^ r' * (((r' + 1 : ℕ) : ℤ) * (-1) ^ r' * (2 * (z : ℤ)) * a 1) := by
          have : (-1 : ℤ) ^ r' * (-1 : ℤ) ^ r' = 1 := by rw [← mul_pow]; norm_num
          linear_combination -(((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1) * this
        rw [hrew]; exact dvd_mul_of_dvd_right hj1 _
      have hfac_int : ((r' + 1 : ℕ) : ℤ) * (2 * (z : ℤ)) * a 1 =
          (p : ℤ) ^ (v + m) * ((u : ℤ) * (w : ℤ) * a 1) := by
        have hr_z : ((r' + 1 : ℕ) : ℤ) = (p : ℤ) ^ v * (u : ℤ) := by exact_mod_cast hu_eq
        have h2z_z : 2 * (z : ℤ) = (p : ℤ) ^ m * (w : ℤ) := by exact_mod_cast h2z_eq
        rw [hr_z, h2z_z, pow_add]; ring
      rw [hfac_int, pow_succ] at hsign
      have hp_dvd_prod : (p : ℤ) ∣ (u : ℤ) * (w : ℤ) * a 1 :=
        (mul_dvd_mul_iff_left (pow_ne_zero (v + m) (by exact_mod_cast hp.ne_zero))).mp hsign
      have hp_prime_int : Prime (p : ℤ) := Nat.prime_iff_prime_int.mp hp
      rcases hp_prime_int.dvd_or_dvd hp_dvd_prod with huw | ha1_d
      · rcases hp_prime_int.dvd_or_dvd huw with hu_d | hw_d
        · exact hpu_not (Int.natCast_dvd_natCast.mp hu_d)
        · exact hpw_not (Int.natCast_dvd_natCast.mp hw_d)
      · exact ha1_cop p hp hpz ha1_d
    · rw [Nat.factorization_eq_zero_of_not_prime z hp]; simp
  · rw [Nat.factorization_eq_zero_of_not_dvd hpz]; simp

/-! ### Archimedean Lower Bounds & Principal-Class Square-Base Kills
-/

private theorem sqBasePos_growth {z : ℤ} (hz : 2 ≤ z) :
    ∀ r : ℕ, 2 ≤ r → sqBasePos z (r - 1) < sqBasePos z r ∧ 2 * z ^ (2 * r - 1) ≤ sqBasePos z r := by
  intro r
  induction r with
  | zero => intro h; omega
  | succ r ih =>
    intro hr
    by_cases hr2 : r + 1 = 2
    · rw [hr2]
      change sqBasePos z 1 < sqBasePos z 2 ∧ 2 * z ^ 3 ≤ sqBasePos z 2
      have h2 : sqBasePos z 2 = 6 * z ^ 3 - 4 * z := by
        dsimp [sqBasePos]; ring
      have h1 : sqBasePos z 1 = 2 * z := rfl
      rw [h2, h1]
      have hz2 : 4 ≤ z ^ 2 := by
        calc (4 : ℤ) = 2 * 2 := by norm_num
          _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
          _ = z ^ 2 := by ring
      have hz3 : 4 * z ≤ z ^ 3 := by
        calc 4 * z ≤ z ^ 2 * z := mul_le_mul_of_nonneg_right hz2 (by omega)
          _ = z ^ 3 := by ring
      constructor <;> linarith
    · have hr' : 2 ≤ r := by omega
      obtain ⟨hlt, hge⟩ := ih hr'
      have hstep : sqBasePos z (r + 1) = (4 * z ^ 2 - 2) * sqBasePos z r - sqBasePos z (r - 1) := by
        obtain ⟨k, hk⟩ : ∃ k, r = k + 1 := ⟨r - 1, by omega⟩
        rw [hk]; rfl
      have hpos : 0 < sqBasePos z r := lt_of_lt_of_le (by positivity) hge
      have h4z2 : z ^ 2 + 1 ≤ 4 * z ^ 2 - 3 := by
        have : 4 ≤ z ^ 2 := by
          calc (4 : ℤ) = 2 * 2 := by norm_num
            _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
            _ = z ^ 2 := by ring
        linarith
      have hbig : (z ^ 2 + 1) * sqBasePos z r ≤ (4 * z ^ 2 - 3) * sqBasePos z r :=
        mul_le_mul_of_nonneg_right h4z2 (by linarith)
      have hbound : (z ^ 2 + 1) * sqBasePos z r < sqBasePos z (r + 1) := by
        rw [hstep]; linarith
      have hz2_ge : z ^ 2 * (2 * z ^ (2 * r - 1)) ≤ z ^ 2 * sqBasePos z r :=
        mul_le_mul_of_nonneg_left hge (sq_nonneg z)
      have hpow_eq : z ^ 2 * (2 * z ^ (2 * r - 1)) = 2 * z ^ (2 * (r + 1) - 1) := by
        have : 2 * (r + 1) - 1 = 2 + (2 * r - 1) := by omega
        rw [this, pow_add]; ring
      constructor
      · change sqBasePos z r < sqBasePos z (r + 1)
        have : sqBasePos z r ≤ (z ^ 2 + 1) * sqBasePos z r := by
          have : 1 ≤ z ^ 2 + 1 := by linarith [sq_nonneg z]
          simpa using mul_le_mul_of_nonneg_right this (by linarith : 0 ≤ sqBasePos z r)
        linarith
      · linarith

private theorem sqBaseNeg_growth {z : ℤ} (hz : 2 ≤ z) :
    ∀ r : ℕ, 1 ≤ r → sqBaseNeg z (r - 1) < sqBaseNeg z r ∧ 2 * z ^ (2 * r + 3) ≤ sqBaseNeg z r := by
  intro r
  induction r with
  | zero => intro h; omega
  | succ r ih =>
    intro hr
    by_cases hr1 : r = 0
    · subst hr1
      change sqBaseNeg z 0 < sqBaseNeg z 1 ∧ 2 * z ^ 5 ≤ sqBaseNeg z 1
      dsimp [sqBaseNeg]
      have hz2 : 4 ≤ z ^ 2 := by
        calc (4 : ℤ) = 2 * 2 := by norm_num
          _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
          _ = z ^ 2 := by ring
      have hz3 : 4 * z ≤ z ^ 3 := by
        calc 4 * z ≤ z ^ 2 * z := mul_le_mul_of_nonneg_right hz2 (by omega)
          _ = z ^ 3 := by ring
      have hz5 : 4 * z ^ 3 ≤ z ^ 5 := by
        calc 4 * z ^ 3 ≤ z ^ 2 * z ^ 3 := mul_le_mul_of_nonneg_right hz2 (by positivity)
          _ = z ^ 5 := by ring
      constructor <;> linarith
    · have hr' : 1 ≤ r := by omega
      obtain ⟨hlt, hge⟩ := ih hr'
      have hstep : sqBaseNeg z (r + 1) = (4 * z ^ 2 - 2) * sqBaseNeg z r - sqBaseNeg z (r - 1) := by
        obtain ⟨k, hk⟩ : ∃ k, r = k + 1 := ⟨r - 1, by omega⟩
        rw [hk]; rfl
      have hpos : 0 < sqBaseNeg z r := lt_of_lt_of_le (by positivity) hge
      have h4z2 : z ^ 2 + 1 ≤ 4 * z ^ 2 - 3 := by
        have : 4 ≤ z ^ 2 := by
          calc (4 : ℤ) = 2 * 2 := by norm_num
            _ ≤ z * z := mul_le_mul hz hz (by omega) (by omega)
            _ = z ^ 2 := by ring
        linarith
      have hbig : (z ^ 2 + 1) * sqBaseNeg z r ≤ (4 * z ^ 2 - 3) * sqBaseNeg z r :=
        mul_le_mul_of_nonneg_right h4z2 (by linarith)
      have hbound : (z ^ 2 + 1) * sqBaseNeg z r < sqBaseNeg z (r + 1) := by
        rw [hstep]; linarith
      have hz2_ge : z ^ 2 * (2 * z ^ (2 * r + 3)) ≤ z ^ 2 * sqBaseNeg z r :=
        mul_le_mul_of_nonneg_left hge (sq_nonneg z)
      have hpow_eq : z ^ 2 * (2 * z ^ (2 * r + 3)) = 2 * z ^ (2 * (r + 1) + 3) := by
        have : 2 * (r + 1) + 3 = 2 + (2 * r + 3) := by omega
        rw [this, pow_add]; ring
      constructor
      · change sqBaseNeg z r < sqBaseNeg z (r + 1)
        have : sqBaseNeg z r ≤ (z ^ 2 + 1) * sqBaseNeg z r := by
          have : 1 ≤ z ^ 2 + 1 := by linarith [sq_nonneg z]
          simpa using mul_le_mul_of_nonneg_right this (by linarith : 0 ≤ sqBaseNeg z r)
        linarith
      · linarith

/-- **Theorem T1-3a (Square Bases `y = z^2`, Principal Positive
Branch)**:
    For EVERY even `z ≥ 2`, `t ≥ 2`, and `r : ℕ`, if `sqBasePos z r = 2 * z^(2t)`,
    then `z^2 ∣ r` and `z^2 ≤ t` (killing all `2 ≤ t < y`). -/
theorem h2_square_base_principal_pos_kill {z t r : ℕ} (hz : 2 ≤ z) (heven : Even z) (ht : 2 ≤ t)
    (heq : sqBasePos (z : ℤ) r = 2 * (z : ℤ) ^ (2 * t)) :
    z ^ 2 ∣ r ∧ z ^ 2 ≤ t := by
  have hr1 : 1 ≤ r := by
    by_contra hr0
    have h0 : r = 0 := by omega
    subst h0
    dsimp [sqBasePos] at heq
    have hpow : (z : ℤ) ^ 3 < (z : ℤ) ^ (2 * t) :=
      pow_lt_pow_right₀ (by exact_mod_cast (by omega : 1 < z)) (by omega)
    linarith
  have hdvd : z ^ 2 ∣ r := by
    apply z2_dvd_r_of_binomAlt (a := sqAuxSeq (z : ℤ) ((z : ℤ) ^ 2 + 1)) hz heven ht hr1 rfl
    · intro p hp hpz hpa
      have h1 : (p : ℤ) ∣ (z : ℤ) ^ 2 :=
        dvd_trans (Int.natCast_dvd_natCast.mpr hpz) (dvd_pow_self _ (by omega))
      have h2 : (p : ℤ) ∣ 1 := by
        have := dvd_sub hpa h1
        simpa [sqAuxSeq] using this
      have := Int.le_of_dvd (by omega) h2
      have := hp.two_le; omega
    · rw [← sqBasePos_eq_binom, heq]
  have hr_ge : z ^ 2 ≤ r := Nat.le_of_dvd (by omega) hdvd
  have hr2 : 2 ≤ r := by
    have : 4 ≤ z ^ 2 := by
      calc 4 = 2 * 2 := by norm_num
        _ ≤ z * z := Nat.mul_le_mul hz hz
        _ = z ^ 2 := by ring
    omega
  have hgrow := (sqBasePos_growth (z := (z : ℤ)) (by exact_mod_cast hz) r hr2).2
  rw [heq] at hgrow
  have hpow_le : z ^ (2 * r - 1) ≤ z ^ (2 * t) := by
    have hcast : (z : ℤ) ^ (2 * r - 1) ≤ (z : ℤ) ^ (2 * t) := by linarith
    exact_mod_cast hcast
  have hexp_le : 2 * r - 1 ≤ 2 * t :=
    (Nat.pow_le_pow_iff_right (by omega : 1 < z)).mp hpow_le
  exact ⟨hdvd, by omega⟩

/-- **Theorem T1-3b (Square Bases `y = z^2`, Principal Negative
Branch)**:
    For EVERY even `z ≥ 2`, `t ≥ 2`, and `r : ℕ`, if `sqBaseNeg z r = 2 * z^(2t)`,
    then `z^2 ∣ r` and `z^2 + 2 ≤ t` (killing all `2 ≤ t ≤ y + 1`). -/
theorem h2_square_base_principal_neg_kill {z t r : ℕ} (hz : 2 ≤ z) (heven : Even z) (ht : 2 ≤ t)
    (heq : sqBaseNeg (z : ℤ) r = 2 * (z : ℤ) ^ (2 * t)) :
    z ^ 2 ∣ r ∧ z ^ 2 + 2 ≤ t := by
  have hr1 : 1 ≤ r := by
    by_contra hr0
    have h0 : r = 0 := by omega
    subst h0
    dsimp [sqBaseNeg] at heq
    have hpow : (z : ℤ) ^ 3 < (z : ℤ) ^ (2 * t) :=
      pow_lt_pow_right₀ (by exact_mod_cast (by omega : 1 < z)) (by omega)
    linarith
  have hdvd : z ^ 2 ∣ r := by
    apply z2_dvd_r_of_binomAlt (a := sqAuxSeq (z : ℤ) (4 * (z : ℤ) ^ 4 - (z : ℤ) ^ 2 - 1)) hz heven ht hr1 rfl
    · intro p hp hpz hpa
      have hz2 : (p : ℤ) ∣ (z : ℤ) ^ 2 :=
        dvd_trans (Int.natCast_dvd_natCast.mpr hpz) (dvd_pow_self _ (by omega))
      have hz4 : (p : ℤ) ∣ 4 * (z : ℤ) ^ 4 :=
        dvd_mul_of_dvd_right (dvd_trans (Int.natCast_dvd_natCast.mpr hpz) (dvd_pow_self _ (by omega))) 4
      have h1 : (p : ℤ) ∣ 1 := by
        have := dvd_sub (dvd_sub hz4 hz2) hpa
        have hrew : 4 * (z : ℤ) ^ 4 - (z : ℤ) ^ 2 - (4 * (z : ℤ) ^ 4 - (z : ℤ) ^ 2 - 1) = 1 := by ring
        simpa [sqAuxSeq, hrew] using this
      have := Int.le_of_dvd (by omega) h1
      have := hp.two_le; omega
    · rw [← sqBaseNeg_eq_binom, heq]
  have hr_ge : z ^ 2 ≤ r := Nat.le_of_dvd (by omega) hdvd
  have hgrow := (sqBaseNeg_growth (z := (z : ℤ)) (by exact_mod_cast hz) r hr1).2
  rw [heq] at hgrow
  have hpow_le : z ^ (2 * r + 3) ≤ z ^ (2 * t) := by
    have hcast : (z : ℤ) ^ (2 * r + 3) ≤ (z : ℤ) ^ (2 * t) := by linarith
    exact_mod_cast hcast
  have hexp_le : 2 * r + 3 ≤ 2 * t :=
    (Nat.pow_le_pow_iff_right (by omega : 1 < z)).mp hpow_le
  exact ⟨hdvd, by omega⟩


end GoormaghtighH2RealQuad

-- === TARGET: h2_half_period_nagell.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Universal Half-Period Norm-`±R` Descent on `4 ∣ y` (Theorems T1-15a/b/c)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Breaks the linear `T < D/2` small-unit ceiling on the `4 ∣ y` (`D = y - 1 ≡ 3 (mod 4)`) slice
all the way to quadratic `T ≲ D^2` via two-state Nagell descent with a half-period convergent
`T_h^2 - D * W_h^2 = σ * R` (`R = ε₂ * r`, `ε₂ ∈ {1, 2}`, `r ∣ D` odd, `D = r * D'`, `T_h = r * t_h`):

  1. `half_period_two_state_descent`:
       Symmetric two-state Nagell descent on `E₀ = ε₂ * u^2` (State 0: `u^2 - D * v^2 = N`,
       `D' ∣ u - 2 ∨ D' ∣ u + 2`) and `E₁ = r * ut^2` (State 1: `r * ut^2 - D' * V^2 = σ * ε₂ * N`,
       `D' ∣ ut - 2 * t_h ∨ D' ∣ ut + 2 * t_h`), using a rational step ratio `p_c / q_c < √R`.
  2. `h2_half_period_general_impossible` (**Theorem T1-15c**):
       Whenever the State 0 and State 1 Nagell bounds force `u₀ < D' - 2` and `ut₀ < D' - 2 * t_h`,
       and either `ε₂ = 2` (any odd `r ∣ D`, `σ = ±1`, yielding `V^2 = 4 * W_h^2 - 6 * σ * r ≡ 2 (mod 4)`)
       or `ε₂ = 1` with `(σ * r) % 4 = 3` (yielding `V^2 = 4 * W_h^2 - 3 * σ * r ≡ 3 (mod 4)`),
       `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t ≥ 1`.
  3. `h2_half_period_norm_pos2_impossible` (**Theorem T1-15a**, norm `+2`) and
     `h2_half_period_norm_neg2_impossible` (**Theorem T1-15b**, norm `-2`):
       Zero-exception quadratic kills (`T ≤ D^2 / 49`) for every even `y ≥ 4` with
       `T₂^2 - (y - 1) * W₂^2 = ±2`, `3 ≤ T₂`, and `7 * T₂ ≤ y - 1`, proved via strictly
       positive-coefficient polynomial margins (`positivity`, zero `nlinarith`).
  4. Explicit infinite `4 ∣ y` families (`T ≈ 9 * D` and `T ≈ 49 * D`):
       - `h2_family_9k2_plus_10k_add_4_impossible`: `y = 9 * k^2 + 10 * k + 4` (`k ≥ 8` even).
       - `h2_family_49k2_plus_20k_add_3_impossible`: `y = 49 * k^2 + 20 * k + 3` (`k ≥ 9` odd).
-/

namespace GoormaghtighH2HalfPeriod

open GoormaghtighH2RealQuad

private theorem sq_lt_of_nonneg {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

private theorem abs_lt_of_sq_lt {a b : ℤ} (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    |a| < b :=
  sq_lt_of_nonneg (abs_nonneg a) hb (by rwa [sq_abs])

private theorem two_mul_pow_sub_two_dvd_local {y t : ℕ} (hy : 2 ≤ y) :
    ((y : ℤ) - 1) ∣ 2 * (y : ℤ) ^ t - 2 := by
  have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
    simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
  obtain ⟨q, hq⟩ := h1
  exact ⟨2 * q, by linear_combination 2 * hq⟩

/-! ## 1. Two-State Half-Period Nagell Descent (`T_h^2 - D * W_h^2 = σ * ε₂ * r`) -/

/-- Unified two-state half-period Nagell descent.
    Starting from any State 0 solution `(u, v)` of `u^2 - D * v^2 = N` with `D' ∣ u - 2 ∨ D' ∣ u + 2`,
    alternating State 0 ↔ State 1 with `(T_h, W_h)` strictly decreases the symmetric integer measure
    `E₀ = ε₂ * u^2` / `E₁ = r * ut^2` until terminating at either:
    - State 0: `0 < u₀`, `u₀^2 - D * v₀^2 = N`, `(2*p_c*q_c*T_h - p_c^2 - σ*R*q_c^2) * u₀^2 ≤ q_c^2 * (T_h^2 - σ*R) * N`,
      and `D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2`, OR
    - State 1: `0 < ut₀`, `r * ut₀^2 - D' * V₀^2 = σ * ε₂ * N`,
      `r * (2*p_c*q_c*T_h - σ*p_c^2 - R*q_c^2) * ut₀^2 ≤ q_c^2 * (T_h^2 - σ*R) * ε₂ * N`,
      and `D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h`. -/
theorem half_period_two_state_descent
    {r D' t_h W_h σ ε₂ N p_c q_c : ℤ}
    (hr : 1 ≤ r) (hD' : 3 ≤ D') (hr_odd : r % 2 = 1) (hD'_odd : D' % 2 = 1)
    (hε₂ : ε₂ = 1 ∨ ε₂ = 2) (hσ : σ = 1 ∨ σ = -1)
    (ht_h : 1 ≤ t_h) (hW_h : 1 ≤ W_h)
    (hN : 1 ≤ N) (hN_mod : N = 3 * (r * D') + 4)
    (hp_c : 1 ≤ p_c) (hq_c : 1 ≤ q_c)
    (hstep : p_c ^ 2 < ε₂ * r * q_c ^ 2)
    (hTh_gt : p_c < q_c * (r * t_h))
    (hTh_pos : ε₂ * r * q_c ^ 2 < 2 * p_c * q_c * (r * t_h))
    (hhalf : r * t_h ^ 2 - D' * W_h ^ 2 = σ * ε₂)
    {u_init v_init : ℤ} (hu_init : 0 < u_init)
    (hnorm_init : u_init ^ 2 - (r * D') * v_init ^ 2 = N)
    (hcong_init : D' ∣ u_init - 2 ∨ D' ∣ u_init + 2) :
    (∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - (r * D') * v₀ ^ 2 = N ∧
      (2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2) * u₀ ^ 2 ≤
        q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * N ∧
      (D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2)) ∨
    (∃ ut₀ V₀ : ℤ, 0 < ut₀ ∧ r * ut₀ ^ 2 - D' * V₀ ^ 2 = σ * ε₂ * N ∧
      r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) * ut₀ ^ 2 ≤
        q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * ε₂ * N ∧
      (D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h)) := by
  set D : ℤ := r * D'
  set T_h : ℤ := r * t_h
  set R : ℤ := ε₂ * r
  have hε₂_pos : 0 < ε₂ := by rcases hε₂ with rfl | rfl <;> omega
  have hσ2 : σ ^ 2 = 1 := by rcases hσ with rfl | rfl <;> norm_num
  have hTh_norm : T_h ^ 2 - D * W_h ^ 2 = σ * R := by
    dsimp [T_h, D, R]; linear_combination r * hhalf
  have hDW2 : D * W_h ^ 2 = T_h ^ 2 - σ * R := by linarith
  have hDW2_pos : 0 < T_h ^ 2 - σ * R := by
    rw [← hDW2]; exact mul_pos (mul_pos (by omega) (by omega)) (by positivity)
  suffices hmain : ∀ E : ℕ,
      (∀ u v : ℤ, (ε₂ * u ^ 2).toNat = E → 0 < u → u ^ 2 - D * v ^ 2 = N →
        (D' ∣ u - 2 ∨ D' ∣ u + 2) →
        (∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
          (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * N ∧
          (D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2)) ∨
        (∃ ut₀ V₀ : ℤ, 0 < ut₀ ∧ r * ut₀ ^ 2 - D' * V₀ ^ 2 = σ * ε₂ * N ∧
          r * (2 * p_c * q_c * T_h - σ * p_c ^ 2 - R * q_c ^ 2) * ut₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N ∧
          (D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h))) ∧
      (∀ ut V : ℤ, (r * ut ^ 2).toNat = E → 0 < ut → r * ut ^ 2 - D' * V ^ 2 = σ * ε₂ * N →
        (D' ∣ ut - 2 * t_h ∨ D' ∣ ut + 2 * t_h) →
        (∃ u₀ v₀ : ℤ, 0 < u₀ ∧ u₀ ^ 2 - D * v₀ ^ 2 = N ∧
          (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * N ∧
          (D' ∣ u₀ - 2 ∨ D' ∣ u₀ + 2)) ∨
        (∃ ut₀ V₀ : ℤ, 0 < ut₀ ∧ r * ut₀ ^ 2 - D' * V₀ ^ 2 = σ * ε₂ * N ∧
          r * (2 * p_c * q_c * T_h - σ * p_c ^ 2 - R * q_c ^ 2) * ut₀ ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N ∧
          (D' ∣ ut₀ - 2 * t_h ∨ D' ∣ ut₀ + 2 * t_h))) from
    (hmain (ε₂ * u_init ^ 2).toNat).1 u_init v_init rfl hu_init hnorm_init hcong_init
  intro E
  induction E using Nat.strong_induction_on with
  | h E ih =>
    constructor
    · -- State 0 → State 1
      intro u v hE hu hnorm hcong
      by_cases hterm :
          (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * N
      · exact Or.inl ⟨u, v, hu, hnorm, hterm, hcong⟩
      · set va : ℤ := |v|
        have hva_nn : 0 ≤ va := abs_nonneg v
        have hnorm_va : u ^ 2 - D * va ^ 2 = N := by dsimp [va]; rw [sq_abs]; exact hnorm
        set ut_raw : ℤ := t_h * u - D' * W_h * va
        set V : ℤ := T_h * va - W_h * u
        have hnorm1 : r * ut_raw ^ 2 - D' * V ^ 2 = σ * ε₂ * N := by
          dsimp only [ut_raw, V]
          have h1 : r * (r * (t_h * u - D' * W_h * va) ^ 2 - D' * (T_h * va - W_h * u) ^ 2) =
              r * (σ * ε₂ * N) := by
            dsimp [T_h, D, R] at hnorm_va hTh_norm ⊢
            linear_combination (u ^ 2 - r * D' * va ^ 2) * hTh_norm + (σ * ε₂ * r) * hnorm_va
          exact mul_left_cancel₀ (by omega) h1
        have hcong1_raw : D' ∣ ut_raw - 2 * t_h ∨ D' ∣ ut_raw + 2 * t_h := by
          rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · left; exact ⟨t_h * q - W_h * va, by dsimp [ut_raw]; linear_combination t_h * hq⟩
          · right; exact ⟨t_h * q - W_h * va, by dsimp [ut_raw]; linear_combination t_h * hq⟩
        have hut_ne0 : ut_raw ≠ 0 := by
          intro h0
          rw [h0, zero_pow (by omega), mul_zero, zero_sub] at hnorm1
          rcases hσ with rfl | rfl
          · have : 0 ≤ D' * V ^ 2 := mul_nonneg (by omega) (sq_nonneg V)
            have : 0 < 1 * ε₂ * N := by positivity
            linarith
          · have hdv : D' ∣ 4 * ε₂ := by
              refine ⟨V ^ 2 - 3 * r * ε₂, ?_⟩
              dsimp [D] at hN_mod
              linear_combination hnorm1 - ε₂ * hN_mod
            have hle : D' ≤ 4 * ε₂ := Int.le_of_dvd (by positivity) hdv
            rcases hε₂ with rfl | rfl
            · have h3 : D' = 3 := by omega
              rw [h3] at hdv; obtain ⟨k, hk⟩ := hdv; omega
            · have h357 : D' = 3 ∨ D' = 5 ∨ D' = 7 := by omega
              rcases h357 with h3 | h5 | h7
              · rw [h3] at hdv; obtain ⟨k, hk⟩ := hdv; omega
              · rw [h5] at hdv; obtain ⟨k, hk⟩ := hdv; omega
              · rw [h7] at hdv; obtain ⟨k, hk⟩ := hdv; omega
        set ut : ℤ := |ut_raw|
        have hut_pos : 0 < ut := abs_pos.mpr hut_ne0
        have hnorm1' : r * ut ^ 2 - D' * V ^ 2 = σ * ε₂ * N := by
          dsimp [ut]; rw [sq_abs]; exact hnorm1
        have hcong1 : D' ∣ ut - 2 * t_h ∨ D' ∣ ut + 2 * t_h := by
          rcases abs_choice ut_raw with hpos | hneg
          · rw [show ut = ut_raw from hpos]; exact hcong1_raw
          · rw [show ut = -ut_raw from hneg]
            rcases hcong1_raw with ⟨q, hq⟩ | ⟨q, hq⟩
            · right; exact ⟨-q, by linarith⟩
            · left; exact ⟨-q, by linarith⟩
        -- Strict decrease: `r * ut^2 < ε₂ * u^2` via `|q_c * r * ut_raw| < p_c * u`
        have hleft : (q_c * T_h - p_c) * u < q_c * D * W_h * va := by
          have hL_nn : 0 ≤ (q_c * T_h - p_c) * u := mul_nonneg (by omega) hu.le
          have hR_nn : 0 ≤ q_c * D * W_h * va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (mul_nonneg (by omega) (by omega))) (by omega)) hva_nn
          have hsq : ((q_c * T_h - p_c) * u) ^ 2 < (q_c * D * W_h * va) ^ 2 := by
            have hid : (q_c * D * W_h * va) ^ 2 - ((q_c * T_h - p_c) * u) ^ 2 =
                (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * u ^ 2 -
                  q_c ^ 2 * (T_h ^ 2 - σ * R) * N := by
              linear_combination -q_c ^ 2 * (T_h ^ 2 - σ * R) * hnorm_va - q_c ^ 2 * D * va ^ 2 * hTh_norm
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hright : q_c * D * W_h * va < (q_c * T_h + p_c) * u := by
          have hL_nn : 0 ≤ q_c * D * W_h * va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (mul_nonneg (by omega) (by omega))) (by omega)) hva_nn
          have hR_nn : 0 ≤ (q_c * T_h + p_c) * u := mul_nonneg (by omega) hu.le
          have hsq : (q_c * D * W_h * va) ^ 2 < ((q_c * T_h + p_c) * u) ^ 2 := by
            have hid : ((q_c * T_h + p_c) * u) ^ 2 - (q_c * D * W_h * va) ^ 2 =
                (2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2) * u ^ 2 +
                  q_c ^ 2 * (T_h ^ 2 - σ * R) * N := by
              linear_combination q_c ^ 2 * (T_h ^ 2 - σ * R) * hnorm_va + q_c ^ 2 * D * va ^ 2 * hTh_norm
            have hc_pos : 0 < 2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2 := by
              rcases hσ with rfl | rfl
              · have : 0 < R * q_c ^ 2 := by positivity
                have : 0 < p_c ^ 2 := by positivity
                linarith
              · have : 0 < p_c ^ 2 := by positivity
                linarith
            have h1 : 0 < (2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2) * u ^ 2 :=
              mul_pos hc_pos (by positivity)
            have h2 : 0 < q_c ^ 2 * (T_h ^ 2 - σ * R) * N := by positivity
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hdec : r * ut ^ 2 < ε₂ * u ^ 2 := by
          have hr_ut : q_c * (r * ut_raw) = q_c * T_h * u - q_c * D * W_h * va := by
            dsimp [ut_raw, T_h, D]; ring
          have habs : |q_c * (r * ut_raw)| < p_c * u := abs_lt.mpr ⟨by linarith, by linarith⟩
          have hsq1 : (q_c * (r * ut_raw)) ^ 2 < (p_c * u) ^ 2 := by
            have h1 := mul_lt_mul'' habs habs (abs_nonneg _) (abs_nonneg _)
            rw [← sq, sq_abs, ← sq] at h1; exact h1
          have hsq2 : (p_c * u) ^ 2 < R * q_c ^ 2 * u ^ 2 := by
            have : (p_c * u) ^ 2 = p_c ^ 2 * u ^ 2 := by ring
            rw [this]
            exact mul_lt_mul_of_pos_right hstep (by positivity)
          have hsq3 : (r * q_c ^ 2) * (r * ut ^ 2) < (r * q_c ^ 2) * (ε₂ * u ^ 2) := by
            have hL : (r * q_c ^ 2) * (r * ut ^ 2) = (q_c * (r * ut_raw)) ^ 2 := by
              dsimp [ut]; rw [sq_abs]; ring
            have hR : (r * q_c ^ 2) * (ε₂ * u ^ 2) = R * q_c ^ 2 * u ^ 2 := by
              dsimp [R]; ring
            linarith
          exact lt_of_mul_lt_mul_left hsq3 (by positivity)
        have hE_lt : (r * ut ^ 2).toNat < E := by
          have hnn1 : 0 ≤ r * ut ^ 2 := by positivity
          have hnn2 : 0 ≤ ε₂ * u ^ 2 := by positivity
          omega
        exact (ih (r * ut ^ 2).toNat hE_lt).2 ut V rfl hut_pos hnorm1' hcong1
    · -- State 1 → State 0
      intro ut V hE hut hnorm1 hcong1
      by_cases hterm :
          r * (2 * p_c * q_c * T_h - σ * p_c ^ 2 - R * q_c ^ 2) * ut ^ 2 ≤
            q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N
      · exact Or.inr ⟨ut, V, hut, hnorm1, hterm, hcong1⟩
      · set Va : ℤ := |V|
        have hVa_nn : 0 ≤ Va := abs_nonneg V
        have hnorm1_Va : r * ut ^ 2 - D' * Va ^ 2 = σ * ε₂ * N := by
          dsimp [Va]; rw [sq_abs]; exact hnorm1
        -- Exact divisibility by `ε₂` in `ℤ`
        have hdiv_u : ε₂ ∣ T_h * ut - D' * W_h * Va := by
          rcases hε₂ with rfl | rfl
          · exact one_dvd _
          · have hth_Wh : (t_h - W_h) % 2 = 0 := by
              have h1 : t_h ^ 2 % 2 = t_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one t_h with h | h
                · have : t_h = 2 * (t_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : t_h = 2 * (t_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : W_h ^ 2 % 2 = W_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one W_h with h | h
                · have : W_h = 2 * (W_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : W_h = 2 * (W_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hhalf
              have hmod : (t_h ^ 2 - W_h ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * t_h ^ 2 - (2 * (D' / 2) + 1) * W_h ^ 2 =
                    2 * ((r / 2) * t_h ^ 2 - (D' / 2) * W_h ^ 2) + (t_h ^ 2 - W_h ^ 2) := by ring
                rw [this] at hhalf; rcases hσ with rfl | rfl <;> omega
              omega
            have hut_Va : (ut - Va) % 2 = 0 := by
              have h1 : ut ^ 2 % 2 = ut % 2 := by
                rcases Int.emod_two_eq_zero_or_one ut with h | h
                · have : ut = 2 * (ut / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : ut = 2 * (ut / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : Va ^ 2 % 2 = Va % 2 := by
                rcases Int.emod_two_eq_zero_or_one Va with h | h
                · have : Va = 2 * (Va / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : Va = 2 * (Va / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hnorm1_Va
              have hmod : (ut ^ 2 - Va ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * ut ^ 2 - (2 * (D' / 2) + 1) * Va ^ 2 =
                    2 * ((r / 2) * ut ^ 2 - (D' / 2) * Va ^ 2) + (ut ^ 2 - Va ^ 2) := by ring
                rw [this] at hnorm1_Va; rcases hσ with rfl | rfl <;> omega
              omega
            have hr1 : r = 2 * (r / 2) + 1 := by omega
            have hD1 : D' = 2 * (D' / 2) + 1 := by omega
            have htw : t_h = W_h + 2 * ((t_h - W_h) / 2) := by omega
            have huv : ut = Va + 2 * ((ut - Va) / 2) := by omega
            refine ⟨(r / 2) * t_h * ut - (D' / 2) * W_h * Va +
                ((t_h - W_h) / 2) * ut + W_h * ((ut - Va) / 2), ?_⟩
            dsimp [T_h]
            linear_combination t_h * ut * hr1 - W_h * Va * hD1 + ut * htw + W_h * huv
        have hdiv_v : ε₂ ∣ t_h * Va - W_h * ut := by
          rcases hε₂ with rfl | rfl
          · exact one_dvd _
          · have hth_Wh : (t_h - W_h) % 2 = 0 := by
              have h1 : t_h ^ 2 % 2 = t_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one t_h with h | h
                · have : t_h = 2 * (t_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : t_h = 2 * (t_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : W_h ^ 2 % 2 = W_h % 2 := by
                rcases Int.emod_two_eq_zero_or_one W_h with h | h
                · have : W_h = 2 * (W_h / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : W_h = 2 * (W_h / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hhalf
              have hmod : (t_h ^ 2 - W_h ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * t_h ^ 2 - (2 * (D' / 2) + 1) * W_h ^ 2 =
                    2 * ((r / 2) * t_h ^ 2 - (D' / 2) * W_h ^ 2) + (t_h ^ 2 - W_h ^ 2) := by ring
                rw [this] at hhalf; rcases hσ with rfl | rfl <;> omega
              omega
            have hut_Va : (ut - Va) % 2 = 0 := by
              have h1 : ut ^ 2 % 2 = ut % 2 := by
                rcases Int.emod_two_eq_zero_or_one ut with h | h
                · have : ut = 2 * (ut / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : ut = 2 * (ut / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have h2 : Va ^ 2 % 2 = Va % 2 := by
                rcases Int.emod_two_eq_zero_or_one Va with h | h
                · have : Va = 2 * (Va / 2) := by omega
                  rw [this]; ring_nf; omega
                · have : Va = 2 * (Va / 2) + 1 := by omega
                  rw [this]; ring_nf; omega
              have hr1 : r = 2 * (r / 2) + 1 := by omega
              have hD1 : D' = 2 * (D' / 2) + 1 := by omega
              rw [hr1, hD1] at hnorm1_Va
              have hmod : (ut ^ 2 - Va ^ 2) % 2 = 0 := by
                have : (2 * (r / 2) + 1) * ut ^ 2 - (2 * (D' / 2) + 1) * Va ^ 2 =
                    2 * ((r / 2) * ut ^ 2 - (D' / 2) * Va ^ 2) + (ut ^ 2 - Va ^ 2) := by ring
                rw [this] at hnorm1_Va; rcases hσ with rfl | rfl <;> omega
              omega
            have htw : t_h = W_h + 2 * ((t_h - W_h) / 2) := by omega
            have huv : ut = Va + 2 * ((ut - Va) / 2) := by omega
            refine ⟨((t_h - W_h) / 2) * Va - W_h * ((ut - Va) / 2), ?_⟩
            linear_combination Va * htw - W_h * huv
        obtain ⟨u'_raw, hu'_raw⟩ := hdiv_u
        obtain ⟨v', hv'⟩ := hdiv_v
        have hnorm0 : u'_raw ^ 2 - D * v' ^ 2 = N := by
          have h1 : ε₂ ^ 2 * (u'_raw ^ 2 - D * v' ^ 2) = ε₂ ^ 2 * N := by
            have h2 : (ε₂ * u'_raw) ^ 2 - D * (ε₂ * v') ^ 2 =
                (r * t_h ^ 2 - D' * W_h ^ 2) * (r * ut ^ 2 - D' * Va ^ 2) := by
              rw [← hu'_raw, ← hv']; dsimp [T_h, D]; ring
            rw [hhalf, hnorm1_Va] at h2
            linear_combination h2 + ε₂ ^ 2 * N * hσ2
          exact mul_left_cancel₀ (by positivity) h1
        have hu'_ne0 : u'_raw ≠ 0 := by
          intro h0; rw [h0, zero_pow (by omega), zero_sub] at hnorm0
          have : 0 ≤ D * v' ^ 2 := mul_nonneg (mul_nonneg (by omega) (by omega)) (sq_nonneg v')
          linarith
        have hcong0_raw : D' ∣ u'_raw - 2 ∨ D' ∣ u'_raw + 2 := by
          have hcop : IsCoprime D' ε₂ := by
            rcases hε₂ with rfl | rfl
            · exact isCoprime_one_right
            · exact ⟨1, -(D' / 2), by omega⟩
          rcases hcong1 with ⟨q, hq⟩ | ⟨q, hq⟩
          · have hd : D' ∣ ε₂ * (u'_raw - 2 * σ) := by
              refine ⟨T_h * q + 2 * W_h ^ 2 - W_h * Va, ?_⟩
              dsimp [T_h]
              linear_combination -hu'_raw + (r * t_h) * hq + 2 * hhalf
            have hd' := hcop.dvd_of_dvd_mul_left hd
            rcases hσ with rfl | rfl
            · left; simpa using hd'
            · right; simpa [sub_neg_eq_add] using hd'
          · have hd : D' ∣ ε₂ * (u'_raw + 2 * σ) := by
              refine ⟨T_h * q - 2 * W_h ^ 2 - W_h * Va, ?_⟩
              dsimp [T_h]
              linear_combination -hu'_raw + (r * t_h) * hq - 2 * hhalf
            have hd' := hcop.dvd_of_dvd_mul_left hd
            rcases hσ with rfl | rfl
            · right; simpa using hd'
            · left; simpa [← sub_eq_add_neg] using hd'
        set u' : ℤ := |u'_raw|
        have hu'_pos : 0 < u' := abs_pos.mpr hu'_ne0
        have hnorm0' : u' ^ 2 - D * v' ^ 2 = N := by dsimp [u']; rw [sq_abs]; exact hnorm0
        have hcong0 : D' ∣ u' - 2 ∨ D' ∣ u' + 2 := by
          rcases abs_choice u'_raw with hpos | hneg
          · rw [show u' = u'_raw from hpos]; exact hcong0_raw
          · rw [show u' = -u'_raw from hneg]
            rcases hcong0_raw with ⟨q, hq⟩ | ⟨q, hq⟩
            · right; exact ⟨-q, by linarith⟩
            · left; exact ⟨-q, by linarith⟩
        -- Strict decrease: `ε₂ * u'^2 < r * ut^2` via `|q_c * ε₂ * u'_raw| < p_c * ut`
        have hleft : (q_c * T_h - p_c) * ut < q_c * D' * W_h * Va := by
          have hL_nn : 0 ≤ (q_c * T_h - p_c) * ut := mul_nonneg (by omega) hut.le
          have hR_nn : 0 ≤ q_c * D' * W_h * Va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (by omega)) (by omega)) hVa_nn
          have hsq : ((q_c * T_h - p_c) * ut) ^ 2 < (q_c * D' * W_h * Va) ^ 2 := by
            have hid : r * ((q_c * D' * W_h * Va) ^ 2 - ((q_c * T_h - p_c) * ut) ^ 2) =
                r * (2 * p_c * q_c * T_h - p_c ^ 2 - σ * R * q_c ^ 2) * ut ^ 2 -
                  σ * q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N := by
              dsimp [T_h, R] at hhalf hnorm1_Va ⊢
              linear_combination -q_c ^ 2 * (r ^ 2 * t_h ^ 2 - σ * (ε₂ * r)) * hnorm1_Va -
                q_c ^ 2 * D' * Va ^ 2 * r * hhalf
            have hpos : 0 < r * ((q_c * D' * W_h * Va) ^ 2 - ((q_c * T_h - p_c) * ut) ^ 2) := by
              rcases hσ with rfl | rfl
              · rw [hid]; linarith
              · rw [hid]
                have hc : 0 < 2 * p_c * q_c * T_h - p_c ^ 2 - (-1) * R * q_c ^ 2 := by
                  have : p_c ^ 2 < R * q_c ^ 2 := hstep
                  have : 0 < 2 * p_c * q_c * T_h := by positivity
                  linarith
                have h1 : 0 < r * (2 * p_c * q_c * T_h - p_c ^ 2 - (-1) * R * q_c ^ 2) * ut ^ 2 := by
                  positivity
                have h2 : 0 < q_c ^ 2 * (T_h ^ 2 - (-1) * R) * ε₂ * N := by positivity
                linarith
            have := lt_of_mul_lt_mul_left (show r * 0 < r * ((q_c * D' * W_h * Va) ^ 2 - ((q_c * T_h - p_c) * ut) ^ 2) by linarith) (by omega)
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hright : q_c * D' * W_h * Va < (q_c * T_h + p_c) * ut := by
          have hL_nn : 0 ≤ q_c * D' * W_h * Va :=
            mul_nonneg (mul_nonneg (mul_nonneg (by omega) (by omega)) (by omega)) hVa_nn
          have hR_nn : 0 ≤ (q_c * T_h + p_c) * ut := mul_nonneg (by omega) hut.le
          have hsq : (q_c * D' * W_h * Va) ^ 2 < ((q_c * T_h + p_c) * ut) ^ 2 := by
            have hid : r * (((q_c * T_h + p_c) * ut) ^ 2 - (q_c * D' * W_h * Va) ^ 2) =
                r * (2 * p_c * q_c * T_h + p_c ^ 2 + σ * R * q_c ^ 2) * ut ^ 2 +
                  σ * q_c ^ 2 * (T_h ^ 2 - σ * R) * ε₂ * N := by
              dsimp [T_h, R] at hhalf hnorm1_Va ⊢
              linear_combination q_c ^ 2 * (r ^ 2 * t_h ^ 2 - σ * (ε₂ * r)) * hnorm1_Va +
                q_c ^ 2 * D' * Va ^ 2 * r * hhalf
            have hpos : 0 < r * (((q_c * T_h + p_c) * ut) ^ 2 - (q_c * D' * W_h * Va) ^ 2) := by
              rcases hσ with rfl | rfl
              · rw [hid]
                have hc : 0 < 2 * p_c * q_c * T_h + p_c ^ 2 + 1 * R * q_c ^ 2 := by positivity
                have h1 : 0 < r * (2 * p_c * q_c * T_h + p_c ^ 2 + 1 * R * q_c ^ 2) * ut ^ 2 := by positivity
                have h2 : 0 < q_c ^ 2 * (T_h ^ 2 - 1 * R) * ε₂ * N := by positivity
                linarith
              · rw [hid]; linarith
            have := lt_of_mul_lt_mul_left (show r * 0 < r * (((q_c * T_h + p_c) * ut) ^ 2 - (q_c * D' * W_h * Va) ^ 2) by linarith) (by omega)
            linarith
          exact sq_lt_of_nonneg hL_nn hR_nn hsq
        have hdec : ε₂ * u' ^ 2 < r * ut ^ 2 := by
          have hε_u : q_c * (ε₂ * u'_raw) = q_c * T_h * ut - q_c * D' * W_h * Va := by
            rw [← hu'_raw]; ring
          have habs : |q_c * (ε₂ * u'_raw)| < p_c * ut := abs_lt.mpr ⟨by linarith, by linarith⟩
          have hsq1 : (q_c * (ε₂ * u'_raw)) ^ 2 < (p_c * ut) ^ 2 := by
            have h1 := mul_lt_mul'' habs habs (abs_nonneg _) (abs_nonneg _)
            rw [← sq, sq_abs, ← sq] at h1; exact h1
          have hsq2 : (p_c * ut) ^ 2 < R * q_c ^ 2 * ut ^ 2 := by
            have : (p_c * ut) ^ 2 = p_c ^ 2 * ut ^ 2 := by ring
            rw [this]
            exact mul_lt_mul_of_pos_right hstep (by positivity)
          have hsq3 : (ε₂ * q_c ^ 2) * (ε₂ * u' ^ 2) < (ε₂ * q_c ^ 2) * (r * ut ^ 2) := by
            have hL : (ε₂ * q_c ^ 2) * (ε₂ * u' ^ 2) = (q_c * (ε₂ * u'_raw)) ^ 2 := by
              dsimp [u']; rw [sq_abs]; ring
            have hR : (ε₂ * q_c ^ 2) * (r * ut ^ 2) = R * q_c ^ 2 * ut ^ 2 := by
              dsimp [R]; ring
            linarith
          exact lt_of_mul_lt_mul_left hsq3 (by positivity)
        have hE_lt : (ε₂ * u' ^ 2).toNat < E := by
          have hnn1 : 0 ≤ ε₂ * u' ^ 2 := by positivity
          have hnn2 : 0 ≤ r * ut ^ 2 := by positivity
          omega
        exact (ih (ε₂ * u' ^ 2).toNat hE_lt).1 u' v' rfl hu'_pos hnorm0' hcong0

/-! ## 2. Theorem T1-15c: General Half-Period Norm-`±R` Annihilation -/

/-- **Theorem T1-15c (General Half-Period Norm-`±R` Annihilation)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `D = y - 1 = r * D'` (`r, D'` odd, `D' ≥ 3`) admits a
    half-period convergent `T_h = r * t_h`, `r * t_h^2 - D' * W_h^2 = σ * ε₂` (`ε₂ ∈ {1, 2}`,
    `σ ∈ {+1, -1}`), with either `ε₂ = 2` (any odd `r`, both `σ = ±1`) OR `(ε₂ = 1 ∧ (σ * r) % 4 = 3)`,
    and a rational step `p_c / q_c < √(ε₂ * r)` whose State 0 and State 1 Nagell bounds fall
    strictly below `D' - 2` and `D' - 2 * t_h`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_half_period_general_impossible {x y t : ℕ} {r D' t_h W_h σ ε₂ p_c q_c : ℤ}
    (hy : 4 ≤ y) (ht : 1 ≤ t)
    (hr : 1 ≤ r) (hD' : 3 ≤ D') (hr_odd : r % 2 = 1) (hD'_odd : D' % 2 = 1)
    (hD_eq : (y : ℤ) - 1 = r * D')
    (hε₂ : ε₂ = 1 ∨ ε₂ = 2) (hσ : σ = 1 ∨ σ = -1)
    (hmod4 : ε₂ = 2 ∨ (ε₂ = 1 ∧ (σ * r) % 4 = 3))
    (ht_h : 1 ≤ t_h) (hW_h : 1 ≤ W_h) (h2th_lt : 2 * t_h < D')
    (hp_c : 1 ≤ p_c) (hq_c : 1 ≤ q_c)
    (hstep : p_c ^ 2 < ε₂ * r * q_c ^ 2)
    (hTh_gt : p_c < q_c * (r * t_h))
    (hTh_pos : ε₂ * r * q_c ^ 2 < 2 * p_c * q_c * (r * t_h))
    (hhalf : r * t_h ^ 2 - D' * W_h ^ 2 = σ * ε₂)
    (hB0 : q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * (3 * (r * D') + 4) <
      (2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2) * (D' - 2) ^ 2)
    (hB1 : q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * ε₂ * (3 * (r * D') + 4) <
      r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) * (D' - 2 * t_h) ^ 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set N : ℤ := 3 * (r * D') + 4
  have hN_eq : 3 * (y : ℤ) + 1 = N := by dsimp [N]; linarith
  have hpell := pell_real_quad_eq (by omega) hsol
  rw [hD_eq, hN_eq] at hpell
  have hcong_D : (r * D') ∣ 2 * (y : ℤ) ^ t - 2 := by
    rw [← hD_eq]; exact two_mul_pow_sub_two_dvd_local (by omega)
  have hcong_D' : D' ∣ 2 * (y : ℤ) ^ t - 2 := dvd_trans (dvd_mul_left D' r) hcong_D
  have hN1 : 1 ≤ N := by
    dsimp [N]
    have : 1 * 3 ≤ r * D' := mul_le_mul hr hD' (by omega) (by omega)
    omega
  have hdesc := half_period_two_state_descent hr hD' hr_odd hD'_odd hε₂ hσ ht_h hW_h
    hN1 rfl hp_c hq_c hstep hTh_gt hTh_pos hhalf (by positivity) hpell (Or.inl hcong_D')
  rcases hdesc with ⟨u₀, v₀, hu₀_pos, hnorm₀, hnag₀, hcong₀⟩ | ⟨ut₀, V₀, hut₀_pos, hnorm₁, hnag₁, hcong₁⟩
  · -- State 0: `u₀ < D' - 2` forces `u₀ = 2` → `D * v₀^2 = -3 * D < 0`
    have hc0_pos : 0 < 2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2 := by
      have hR : 0 < q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * N := by
        have hDW : (r * t_h) ^ 2 - σ * (ε₂ * r) = r * D' * W_h ^ 2 := by linear_combination r * hhalf
        rw [hDW]; positivity
      have hlt : 0 < (2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2) * (D' - 2) ^ 2 :=
        lt_trans hR hB0
      by_contra hle
      have := mul_nonpos_of_nonpos_of_nonneg (show 2 * p_c * q_c * (r * t_h) - p_c ^ 2 - σ * (ε₂ * r) * q_c ^ 2 ≤ 0 by linarith) (sq_nonneg (D' - 2))
      linarith
    have hu₀_lt : u₀ < D' - 2 := by
      have hsq : u₀ ^ 2 < (D' - 2) ^ 2 := by
        have := lt_of_le_of_lt hnag₀ hB0
        exact lt_of_mul_lt_mul_left this hc0_pos.le
      exact sq_lt_of_nonneg hu₀_pos.le (by omega) hsq
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases h1 : 1 ≤ q
        · have := mul_le_mul_of_nonneg_left h1 (by omega : 0 ≤ D'); omega
        · by_cases h2 : q ≤ -1
          · have := mul_le_mul_of_nonneg_left h2 (by omega : 0 ≤ D'); omega
          · omega
      have hu2 : u₀ = 2 := by rw [hq0] at hq; omega
      rw [hu2] at hnorm₀
      have hv_nn : 0 ≤ (r * D') * v₀ ^ 2 := mul_nonneg (mul_nonneg (by omega) (by omega)) (sq_nonneg v₀)
      have hD_pos : 0 < r * D' := mul_pos (by omega) (by omega)
      dsimp [N] at hnorm₀; linarith
    · have hq1 : q ≤ 0 := by
        by_contra hgt
        have := mul_le_mul_of_nonneg_left (by omega : 1 ≤ q) (by omega : 0 ≤ D')
        omega
      have := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D')
      omega
  · -- State 1: `ut₀ < D' - 2 * t_h` forces `ut₀ = 2 * t_h` → Master Identity `V₀^2 = 4 * W_h^2 - 3 * σ * ε₂ * r`
    have hc1_pos : 0 < r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) := by
      have hR : 0 < q_c ^ 2 * ((r * t_h) ^ 2 - σ * (ε₂ * r)) * ε₂ * N := by
        have hDW : (r * t_h) ^ 2 - σ * (ε₂ * r) = r * D' * W_h ^ 2 := by linear_combination r * hhalf
        have hε_pos : 0 < ε₂ := by rcases hε₂ with rfl | rfl <;> omega
        rw [hDW]; positivity
      have hlt : 0 < r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) * (D' - 2 * t_h) ^ 2 :=
        lt_trans hR hB1
      by_contra hle
      have := mul_nonpos_of_nonpos_of_nonneg (show r * (2 * p_c * q_c * (r * t_h) - σ * p_c ^ 2 - (ε₂ * r) * q_c ^ 2) ≤ 0 by linarith) (sq_nonneg (D' - 2 * t_h))
      linarith
    have hut₀_lt : ut₀ < D' - 2 * t_h := by
      have hsq : ut₀ ^ 2 < (D' - 2 * t_h) ^ 2 := by
        have := lt_of_le_of_lt hnag₁ hB1
        exact lt_of_mul_lt_mul_left this hc1_pos.le
      exact sq_lt_of_nonneg hut₀_pos.le (by omega) hsq
    rcases hcong₁ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases h1 : 1 ≤ q
        · have := mul_le_mul_of_nonneg_left h1 (by omega : 0 ≤ D'); omega
        · by_cases h2 : q ≤ -1
          · have := mul_le_mul_of_nonneg_left h2 (by omega : 0 ≤ D'); omega
          · omega
      have hut_eq : ut₀ = 2 * t_h := by rw [hq0] at hq; omega
      rw [hut_eq] at hnorm₁
      -- Universal Half-Period Master Identity: `D' * V₀^2 = D' * (4 * W_h^2 - 3 * σ * ε₂ * r)`
      have hV_mul : D' * V₀ ^ 2 = D' * (4 * W_h ^ 2 - 3 * σ * ε₂ * r) := by
        dsimp [N] at hnorm₁
        linear_combination -hnorm₁ + 4 * hhalf
      have hV_sq : V₀ ^ 2 = 4 * W_h ^ 2 - 3 * σ * ε₂ * r := mul_left_cancel₀ (by omega) hV_mul
      -- Mod 4 contradiction: `V₀^2 % 4 ∈ {0, 1}` vs `2` (`ε₂ = 2`) or `3` (`ε₂ = 1, σ*r ≡ 3 mod 4`)
      have hsq4 : V₀ ^ 2 % 4 = 0 ∨ V₀ ^ 2 % 4 = 1 := by
        rcases Int.emod_two_eq_zero_or_one V₀ with h0 | h1
        · left
          have hv : V₀ = 2 * (V₀ / 2) := by omega
          have : V₀ ^ 2 = 4 * ((V₀ / 2) ^ 2) := by linear_combination (V₀ + 2 * (V₀ / 2)) * hv
          omega
        · right
          have hv : V₀ = 2 * (V₀ / 2) + 1 := by omega
          have : V₀ ^ 2 = 4 * ((V₀ / 2) ^ 2 + (V₀ / 2)) + 1 := by linear_combination (V₀ + 2 * (V₀ / 2) + 1) * hv
          omega
      rcases hmod4 with rfl | ⟨rfl, hsr3⟩
      · have : 4 * W_h ^ 2 - 3 * σ * 2 * r = 4 * (W_h ^ 2) - 6 * (σ * r) := by ring
        rw [this] at hV_sq
        rcases hσ with rfl | rfl <;> omega
      · have : 4 * W_h ^ 2 - 3 * σ * 1 * r = 4 * (W_h ^ 2) - 3 * (σ * r) := by ring
        rw [this] at hV_sq
        omega
    · have hq0 : q ≤ 0 := by
        by_contra hgt
        have := mul_le_mul_of_nonneg_left (by omega : 1 ≤ q) (by omega : 0 ≤ D')
        omega
      have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D')
      omega

/-! ## 3. Theorems T1-15a & T1-15b: Zero-Exception Quadratic Norm-`±2` Kills (`7 * T₂ ≤ y - 1`) -/

/-- **Theorem T1-15a (Norm `+2` Half-Period Kill — Zero Exceptions)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `T₂^2 - (y - 1) * W₂^2 = 2` with `3 ≤ T₂`, `1 ≤ W₂`,
    and `7 * T₂ ≤ y - 1` (covering fundamental units up to `T ≤ D^2 / 49`),
    then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_half_period_norm_pos2_impossible {x y t : ℕ} {T₂ W₂ : ℤ}
    (hy : 4 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hT₂ : 3 ≤ T₂) (hW₂ : 1 ≤ W₂) (h7T : 7 * T₂ ≤ (y : ℤ) - 1)
    (hhalf : T₂ ^ 2 - ((y : ℤ) - 1) * W₂ ^ 2 = 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  set a : ℤ := T₂ - 3
  set b : ℤ := D - 7 * T₂
  have ha : 0 ≤ a := by dsimp [a]; omega
  have hb : 0 ≤ b := by dsimp [b]; omega
  have hT_ab : T₂ = a + 3 := by dsimp [a]; ring
  have hD_ab : D = 7 * a + b + 21 := by dsimp [a, b]; ring
  have hB0 : 5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * (3 * (1 * D) + 4) <
      (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - 1 * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 := by
    have hdiff : (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - 1 * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * (3 * (1 * D) + 4) =
        2905 * a ^ 3 + 905 * a ^ 2 * b + 19234 * a ^ 2 + 70 * a * b ^ 2 +
          3764 * a * b + 41071 * a + 111 * b ^ 2 + 3693 * b + 28346 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 2905 * a ^ 3 + 905 * a ^ 2 * b + 19234 * a ^ 2 + 70 * a * b ^ 2 +
        3764 * a * b + 41071 * a + 111 * b ^ 2 + 3693 * b + 28346 := by positivity
    linarith
  have hB1 : 5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * 2 * (3 * (1 * D) + 4) <
      1 * (2 * 7 * 5 * (1 * T₂) - 1 * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 := by
    have hdiff : 1 * (2 * 7 * 5 * (1 * T₂) - 1 * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - 1 * (2 * 1)) * 2 * (3 * (1 * D) + 4) =
        700 * a ^ 3 + 550 * a ^ 2 * b + 3625 * a ^ 2 + 70 * a * b ^ 2 +
          2310 * a * b + 4950 * a + 111 * b ^ 2 + 2280 * b + 1525 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 700 * a ^ 3 + 550 * a ^ 2 * b + 3625 * a ^ 2 + 70 * a * b ^ 2 +
        2310 * a * b + 4950 * a + 111 * b ^ 2 + 2280 * b + 1525 := by positivity
    linarith
  exact h2_half_period_general_impossible (r := 1) (D' := D) (t_h := T₂) (W_h := W₂)
    (σ := 1) (ε₂ := 2) (p_c := 7) (q_c := 5)
    hy ht (by omega) (by omega) (by decide) hD_odd (by ring)
    (Or.inr rfl) (Or.inl rfl) (Or.inl rfl)
    (by omega) hW₂ (by omega) (by omega) (by omega) (by norm_num) (by omega) (by omega)
    (by linear_combination hhalf) hB0 hB1 hsol

/-- **Theorem T1-15b (Norm `-2` Half-Period Kill — Zero Exceptions)**:
    For EVERY even `y ≥ 4` and `t ≥ 1`, if `T₂^2 - (y - 1) * W₂^2 = -2` with `3 ≤ T₂`, `1 ≤ W₂`,
    and `7 * T₂ ≤ y - 1` (covering fundamental units up to `T ≤ D^2 / 49`),
    then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_half_period_norm_neg2_impossible {x y t : ℕ} {T₂ W₂ : ℤ}
    (hy : 4 ≤ y) (heven : Even y) (ht : 1 ≤ t)
    (hT₂ : 3 ≤ T₂) (hW₂ : 1 ≤ W₂) (h7T : 7 * T₂ ≤ (y : ℤ) - 1)
    (hhalf : T₂ ^ 2 - ((y : ℤ) - 1) * W₂ ^ 2 = -2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  set a : ℤ := T₂ - 3
  set b : ℤ := D - 7 * T₂
  have ha : 0 ≤ a := by dsimp [a]; omega
  have hb : 0 ≤ b := by dsimp [b]; omega
  have hT_ab : T₂ = a + 3 := by dsimp [a]; ring
  have hD_ab : D = 7 * a + b + 21 := by dsimp [a, b]; ring
  have hB0 : 5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * (3 * (1 * D) + 4) <
      (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - (-1) * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 := by
    have hdiff : (2 * 7 * 5 * (1 * T₂) - 7 ^ 2 - (-1) * (2 * 1) * 5 ^ 2) * (D - 2) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * (3 * (1 * D) + 4) =
        2905 * a ^ 3 + 905 * a ^ 2 * b + 24134 * a ^ 2 + 70 * a * b ^ 2 + 5164 * a * b + 65571 * a + 211 * b ^ 2 + 7193 * b + 57746 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 2905 * a ^ 3 + 905 * a ^ 2 * b + 24134 * a ^ 2 + 70 * a * b ^ 2 + 5164 * a * b + 65571 * a + 211 * b ^ 2 + 7193 * b + 57746 := by positivity
    linarith
  have hB1 : 5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * 2 * (3 * (1 * D) + 4) <
      1 * (2 * 7 * 5 * (1 * T₂) - (-1) * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 := by
    have hdiff : 1 * (2 * 7 * 5 * (1 * T₂) - (-1) * 7 ^ 2 - (2 * 1) * 5 ^ 2) * (D - 2 * T₂) ^ 2 -
        5 ^ 2 * ((1 * T₂) ^ 2 - (-1) * (2 * 1)) * 2 * (3 * (1 * D) + 4) =
        700 * a ^ 3 + 550 * a ^ 2 * b + 6075 * a ^ 2 + 70 * a * b ^ 2 +
          3290 * a * b + 15450 * a + 209 * b ^ 2 + 4620 * b + 10175 := by
      rw [hT_ab, hD_ab]; ring
    have hpos : 0 < 700 * a ^ 3 + 550 * a ^ 2 * b + 6075 * a ^ 2 + 70 * a * b ^ 2 +
        3290 * a * b + 15450 * a + 209 * b ^ 2 + 4620 * b + 10175 := by positivity
    linarith
  exact h2_half_period_general_impossible (r := 1) (D' := D) (t_h := T₂) (W_h := W₂)
    (σ := -1) (ε₂ := 2) (p_c := 7) (q_c := 5)
    hy ht (by omega) (by omega) (by decide) hD_odd (by ring)
    (Or.inr rfl) (Or.inr rfl) (Or.inl rfl)
    (by omega) hW₂ (by omega) (by omega) (by omega) (by norm_num) (by omega) (by omega)
    (by linear_combination hhalf) hB0 hB1 hsol

/-! ## 4. Explicit Infinite `4 ∣ y` Families Closed Immediately by T1-15a & T1-15b -/

/-- **Infinite `4 ∣ y` Family (`T ≈ 9 * D`, norm `-2`)**:
    For EVERY even `k ≥ 8` and EVERY `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (9 * k^2 + 10 * k + 4) (2 * t)`. -/
theorem h2_family_9k2_plus_10k_add_4_impossible {x k t : ℕ} (hk : 8 ≤ k) (heven_k : Even k)
    (ht : 1 ≤ t) (hsol : x ^ 2 + x + 1 = repunit (9 * k ^ 2 + 10 * k + 4) (2 * t)) : False := by
  have heven_y : Even (9 * k ^ 2 + 10 * k + 4) := by
    obtain ⟨m, rfl⟩ := heven_k
    exact ⟨18 * m ^ 2 + 10 * m + 2, by ring⟩
  have h7T : 7 * (9 * (k : ℤ) + 5) ≤ ((9 * k ^ 2 + 10 * k + 4 : ℕ) : ℤ) - 1 := by
    push_cast
    set c : ℤ := (k : ℤ) - 8
    have hc : 0 ≤ c := by dsimp [c]; omega
    have hk_eq : (k : ℤ) = c + 8 := by dsimp [c]; ring
    have hdiff : 9 * (k : ℤ) ^ 2 + 10 * (k : ℤ) + 4 - 1 - 7 * (9 * (k : ℤ) + 5) =
        9 * c ^ 2 + 91 * c + 120 := by rw [hk_eq]; ring
    have hpos : 0 ≤ 9 * c ^ 2 + 91 * c + 120 := by positivity
    linarith
  exact h2_half_period_norm_neg2_impossible (T₂ := 9 * (k : ℤ) + 5) (W₂ := 3)
    (by omega) heven_y ht (by omega) (by omega) h7T (by push_cast; ring) hsol

/-- **Infinite `4 ∣ y` Family (`T ≈ 49 * D`, norm `+2`)**:
    For EVERY odd `k ≥ 9` and EVERY `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (49 * k^2 + 20 * k + 3) (2 * t)`. -/
theorem h2_family_49k2_plus_20k_add_3_impossible {x k t : ℕ} (hk : 9 ≤ k) (hodd_k : Odd k)
    (ht : 1 ≤ t) (hsol : x ^ 2 + x + 1 = repunit (49 * k ^ 2 + 20 * k + 3) (2 * t)) : False := by
  have heven_y : Even (49 * k ^ 2 + 20 * k + 3) := by
    obtain ⟨m, rfl⟩ := hodd_k
    exact ⟨98 * m ^ 2 + 118 * m + 36, by ring⟩
  have h7T : 7 * (49 * (k : ℤ) + 10) ≤ ((49 * k ^ 2 + 20 * k + 3 : ℕ) : ℤ) - 1 := by
    push_cast
    set c : ℤ := (k : ℤ) - 9
    have hc : 0 ≤ c := by dsimp [c]; omega
    have hk_eq : (k : ℤ) = c + 9 := by dsimp [c]; ring
    have hdiff : 49 * (k : ℤ) ^ 2 + 20 * (k : ℤ) + 3 - 1 - 7 * (49 * (k : ℤ) + 10) =
        49 * c ^ 2 + 559 * c + 994 := by rw [hk_eq]; ring
    have hpos : 0 ≤ 49 * c ^ 2 + 559 * c + 994 := by positivity
    linarith
  exact h2_half_period_norm_pos2_impossible (T₂ := 49 * (k : ℤ) + 10) (W₂ := 7)
    (by omega) heven_y ht (by omega) (by omega) h7T (by push_cast; ring) hsol

#print axioms half_period_two_state_descent
#print axioms h2_half_period_general_impossible
#print axioms h2_half_period_norm_pos2_impossible
#print axioms h2_half_period_norm_neg2_impossible
#print axioms h2_family_9k2_plus_10k_add_4_impossible
#print axioms h2_family_49k2_plus_20k_add_3_impossible

end GoormaghtighH2HalfPeriod
