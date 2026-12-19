import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify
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

-- === TARGET: h2_neg_norm_nagell.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theorems T1-12 & T1-13: Quadratic & Sextic Negative-Norm Nagell Kills

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `neg_norm_nagell_descent` & `h2_neg_norm_small_unit_impossible` (**Theorem T1-12 — Quadratic `ℤ[√D]` Norm `-1` Kill**):
       For EVERY `y ≥ 21` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -1` has `4 ≤ T1`, `5 * T1 ≤ y - 1`,
       and `1 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)` — ZERO exceptions!
       Since `T = 2 * T1^2 + 1`, this kills norm-`-1` bases up to `T ≤ (2/25) * D^2`.
  2. `ok_neg_norm_nagell_descent` & `h2_ok_sextic_neg_norm_impossible` (**Theorem T1-13 — Sextic `𝒪_K` Norm `-4` Kill**):
       For EVERY even `y ≥ 33` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -4` has `4 ≤ T1`,
       `8 * T1 ≤ y - 1`, and `2 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)` — ZERO exceptions!
       When `W1` is odd, the `ℤ[√D]` norm-`+1` unit is `ε_K^6` with `T ≈ T1^6 / 2`,
       shattering the unconditional small-unit wall up to `T ≲ D^6 / (2 * 8^6)`.
-/

namespace GoormaghtighH2NegNorm

open GoormaghtighH2RealQuad

private theorem sq_lt_of_pos_local {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

private theorem parity_same_of_odd_D_local {D a b c : ℤ} (hD : D % 2 = 1)
    (heq : a ^ 2 - D * b ^ 2 = 4 * c) : (2 : ℤ) ∣ a - b := by
  have hDa : D = 2 * (D / 2) + 1 := by omega
  have ha : a = 2 * (a / 2) + a % 2 := (Int.mul_ediv_add_emod a 2).symm
  have hb : b = 2 * (b / 2) + b % 2 := (Int.mul_ediv_add_emod b 2).symm
  have hra : a % 2 = 0 ∨ a % 2 = 1 := by omega
  have hrb : b % 2 = 0 ∨ b % 2 = 1 := by omega
  rcases hra with ha0 | ha1 <;> rcases hrb with hb0 | hb1
  · exact ⟨a / 2 - b / 2, by omega⟩
  · rw [ha0, add_zero] at ha; rw [hb1] at hb
    have h2 : a ^ 2 - D * b ^ 2 =
        2 * (2 * (a / 2) ^ 2 - (D / 2) * b ^ 2 - 2 * (b / 2) ^ 2 - 2 * (b / 2)) - 1 := by
      linear_combination (a + 2 * (a / 2)) * ha - (b + 2 * (b / 2) + 1) * hb - b ^ 2 * hDa
    omega
  · rw [ha1] at ha; rw [hb0, add_zero] at hb
    have h2 : a ^ 2 - D * b ^ 2 =
        2 * (2 * (a / 2) ^ 2 + 2 * (a / 2) - 2 * D * (b / 2) ^ 2) + 1 := by
      linear_combination (a + 2 * (a / 2) + 1) * ha - D * (b + 2 * (b / 2)) * hb
    omega
  · exact ⟨a / 2 - b / 2, by omega⟩

/-! ## 1. Theorem T1-12: Quadratic `ℤ[√D]` Norm-`-1` Symmetric Nagell Descent -/

/-- Symmetric `±N` Nagell descent in `ℤ[√D]` using a norm-`-1` unit `T1^2 - D * W1^2 = -1`. -/
theorem neg_norm_nagell_descent {D N T1 W1 : ℤ} (hD : 5 ≤ D) (hN : 1 ≤ N)
    (hD_not_dvd : ¬ D ∣ N) (hT1 : 4 ≤ T1) (hW1 : 1 ≤ W1)
    (hunit : T1 ^ 2 - D * W1 ^ 2 = -1)
    {u v : ℤ} {s : Bool} (hu : 0 < u)
    (hnorm : u ^ 2 - D * v ^ 2 = if s then N else -N)
    (hcong : if s then (D ∣ u - 2 ∨ D ∣ u + 2) else (D ∣ u - 2 * T1 ∨ D ∣ u + 2 * T1)) :
    ∃ (u₀ v₀ : ℤ) (s₀ : Bool), 0 < u₀ ∧
      u₀ ^ 2 - D * v₀ ^ 2 = (if s₀ then N else -N) ∧
      2 * T1 * u₀ ^ 2 ≤ N * (T1 ^ 2 + 1) ∧
      (if s₀ then (D ∣ u₀ - 2 ∨ D ∣ u₀ + 2) else (D ∣ u₀ - 2 * T1 ∨ D ∣ u₀ + 2 * T1)) := by
  suffices h : ∀ n : ℕ, ∀ (u v : ℤ) (s : Bool), u.toNat = n → 0 < u →
      u ^ 2 - D * v ^ 2 = (if s then N else -N) →
      (if s then (D ∣ u - 2 ∨ D ∣ u + 2) else (D ∣ u - 2 * T1 ∨ D ∣ u + 2 * T1)) →
      ∃ (u₀ v₀ : ℤ) (s₀ : Bool), 0 < u₀ ∧
        u₀ ^ 2 - D * v₀ ^ 2 = (if s₀ then N else -N) ∧
        2 * T1 * u₀ ^ 2 ≤ N * (T1 ^ 2 + 1) ∧
        (if s₀ then (D ∣ u₀ - 2 ∨ D ∣ u₀ + 2) else (D ∣ u₀ - 2 * T1 ∨ D ∣ u₀ + 2 * T1)) from
    h u.toNat u v s rfl hu hnorm hcong
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro u v s hn hu hnorm hcong
    by_cases hbound : 2 * T1 * u ^ 2 ≤ N * (T1 ^ 2 + 1)
    · exact ⟨u, v, s, hu, hnorm, hbound, hcong⟩
    · have hgt : N * (T1 ^ 2 + 1) < 2 * T1 * u ^ 2 := by omega
      set va : ℤ := |v|
      have hva_nn : 0 ≤ va := abs_nonneg v
      have hnorm_va : u ^ 2 - D * va ^ 2 = if s then N else -N := by
        dsimp only [va]; rw [sq_abs]; exact hnorm
      set u1 : ℤ := T1 * u - D * W1 * va
      set v' : ℤ := T1 * va - W1 * u
      set u' : ℤ := |u1|
      have hnorm' : u' ^ 2 - D * v' ^ 2 = if !s then N else -N := by
        have h1 : u1 ^ 2 - D * v' ^ 2 = -(u ^ 2 - D * va ^ 2) := by
          dsimp only [u1, v']; linear_combination (u ^ 2 - D * va ^ 2) * hunit
        dsimp only [u']; rw [sq_abs, h1, hnorm_va]
        cases s <;> simp
      have hu'_pos : 0 < u' := by
        have hu1_ne : u1 ≠ 0 := by
          intro h0
          have hu'0 : u' = 0 := by dsimp [u']; rw [h0, abs_zero]
          rw [hu'0] at hnorm'
          cases s
          · simp at hnorm'
            have : 0 ≤ D * v' ^ 2 := mul_nonneg (by omega) (sq_nonneg v')
            omega
          · simp at hnorm'
            exact hD_not_dvd ⟨v' ^ 2, by linarith⟩
        exact abs_pos.mpr hu1_ne
      have hu'_lt : u' < u := by
        have hDW_nn : 0 ≤ D * W1 * va := mul_nonneg (mul_nonneg (by omega) (by omega)) hva_nn
        have hL_nn : 0 ≤ (T1 - 1) * u := mul_nonneg (by omega) hu.le
        have hR_nn : 0 ≤ (T1 + 1) * u := mul_nonneg (by omega) hu.le
        have hDW_sq : (D * W1 * va) ^ 2 = (T1 ^ 2 + 1) * (u ^ 2 - (if s then N else -N)) := by
          linear_combination -(T1 ^ 2 + 1) * hnorm_va - D * va ^ 2 * hunit
        have hlow : (T1 - 1) * u < D * W1 * va := by
          have hsq : ((T1 - 1) * u) ^ 2 < (D * W1 * va) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have h1 : 0 < 2 * T1 * u ^ 2 := mul_pos (by omega) (sq_pos_of_pos hu)
              have h2 : 0 < N * (T1 ^ 2 + 1) := mul_pos hN (by positivity)
              have hid : (T1 ^ 2 + 1) * (u ^ 2 - -N) - ((T1 - 1) * u) ^ 2 =
                  2 * T1 * u ^ 2 + N * (T1 ^ 2 + 1) := by ring
              linarith
            · simp
              have hid : (T1 ^ 2 + 1) * (u ^ 2 - N) - ((T1 - 1) * u) ^ 2 =
                  2 * T1 * u ^ 2 - N * (T1 ^ 2 + 1) := by ring
              linarith
          exact sq_lt_of_pos_local hL_nn hDW_nn hsq
        have hhigh : D * W1 * va < (T1 + 1) * u := by
          have hsq : (D * W1 * va) ^ 2 < ((T1 + 1) * u) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have hid : ((T1 + 1) * u) ^ 2 - (T1 ^ 2 + 1) * (u ^ 2 - -N) =
                  2 * T1 * u ^ 2 - N * (T1 ^ 2 + 1) := by ring
              linarith
            · simp
              have h1 : 0 < 2 * T1 * u ^ 2 := mul_pos (by omega) (sq_pos_of_pos hu)
              have h2 : 0 < N * (T1 ^ 2 + 1) := mul_pos hN (by positivity)
              have hid : ((T1 + 1) * u) ^ 2 - (T1 ^ 2 + 1) * (u ^ 2 - N) =
                  2 * T1 * u ^ 2 + N * (T1 ^ 2 + 1) := by ring
              linarith
          exact sq_lt_of_pos_local hDW_nn hR_nn hsq
        dsimp only [u', u1]
        rw [abs_lt]
        constructor <;> linarith
      have hcong' : if !s then (D ∣ u' - 2 ∨ D ∣ u' + 2)
          else (D ∣ u' - 2 * T1 ∨ D ∣ u' + 2 * T1) := by
        have hu'_eq : u' = u1 ∨ u' = -u1 := abs_choice u1
        cases s
        · simp only [Bool.not_false, ite_true, ite_false] at hcong ⊢
          rcases hu'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · right; refine ⟨T1 * q + 2 * W1 ^ 2 - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq + 2 * hunit
          · left; refine ⟨T1 * q - 2 * W1 ^ 2 - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq - 2 * hunit
          · left; refine ⟨-(T1 * q + 2 * W1 ^ 2 - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq - 2 * hunit
          · right; refine ⟨-(T1 * q - 2 * W1 ^ 2 - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq + 2 * hunit
        · simp only [Bool.not_true, ite_true, ite_false] at hcong ⊢
          rcases hu'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · left; refine ⟨T1 * q - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq
          · right; refine ⟨T1 * q - W1 * va, ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination T1 * hq
          · right; refine ⟨-(T1 * q - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq
          · left; refine ⟨-(T1 * q - W1 * va), ?_⟩
            rw [heq]; dsimp only [u1]; linear_combination -T1 * hq
      exact ih u'.toNat (by omega) u' v' (!s) rfl hu'_pos hnorm' hcong'

private theorem sq_eq_four_sq_add_three_impossible {v W1 : ℤ} (hW1 : 1 ≤ W1)
    (h : v ^ 2 = 4 * W1 ^ 2 + 3) : False := by
  set va : ℤ := |v|
  have hfac : (va - 2 * W1) * (va + 2 * W1) = 3 := by
    have : va ^ 2 = 4 * W1 ^ 2 + 3 := by dsimp [va]; rw [sq_abs]; exact h
    linear_combination this
  have hva_nn : 0 ≤ va := abs_nonneg v
  have hsum : 2 ≤ va + 2 * W1 := by omega
  by_cases hle0 : va - 2 * W1 ≤ 0
  · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ va + 2 * W1); omega
  · by_cases hge2 : 2 ≤ va - 2 * W1
    · have := mul_le_mul_of_nonneg_right hge2 (by omega : 0 ≤ va + 2 * W1); linarith
    · have h1 : va - 2 * W1 = 1 := by omega
      rw [h1, one_mul] at hfac; omega

/-- **Theorem T1-12 (Quadratic `ℤ[√D]` Norm-`-1` Kill — Zero Exceptions)**:
    For EVERY `y ≥ 21` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -1` admits a solution
    with `4 ≤ T1`, `5 * T1 ≤ y - 1`, and `1 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_neg_norm_small_unit_impossible {x y t : ℕ} {T1 W1 : ℤ}
    (hy : 21 ≤ y) (hT1 : 4 ≤ T1) (hT1_small : 5 * T1 ≤ (y : ℤ) - 1) (hW1 : 1 ≤ W1)
    (hunit : T1 ^ 2 - ((y : ℤ) - 1) * W1 ^ 2 = -1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD20 : 20 ≤ D := by omega
  have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
  have hD_not_dvd : ¬ D ∣ N := by
    rintro ⟨q, hq⟩
    have h4 : D ∣ 4 := ⟨q - 3, by linarith⟩
    have := Int.le_of_dvd (by norm_num) h4
    omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hcong : D ∣ 2 * (y : ℤ) ^ t - 2 := by
    have h1 : D ∣ (y : ℤ) ^ t - 1 := by
      dsimp [D]; simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨2 * q, by linear_combination 2 * hq⟩
  obtain ⟨u₀, v₀, s₀, hu₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    neg_norm_nagell_descent (by omega) (by dsimp [N]; omega) hD_not_dvd hT1 hW1 hunit
      (u := 2 * (y : ℤ) ^ t) (v := 2 * (x : ℤ) + 1) (s := true)
      (by positivity) (by simpa using hpell) (by simpa using Or.inl hcong)
  -- Polynomial margin: `2 * T1 * (D - 2 * T1)^2 > (3 * D + 4) * (T1^2 + 1)`
  have hu₀_lt : u₀ < D - 2 * T1 := by
    set a : ℤ := T1 - 4
    set b : ℤ := D - 5 * T1
    have ha : 0 ≤ a := by omega
    have hb : 0 ≤ b := by omega
    have hdiff : 2 * T1 * (D - 2 * T1) ^ 2 - (3 * D + 4) * (T1 ^ 2 + 1) =
        3 * a ^ 3 + 9 * a ^ 2 * b + 32 * a ^ 2 + 2 * a * b ^ 2 + 72 * a * b +
        97 * a + 8 * b ^ 2 + 141 * b + 64 := by
      dsimp [a, b]; ring
    have hpos : 0 < 3 * a ^ 3 + 9 * a ^ 2 * b + 32 * a ^ 2 + 2 * a * b ^ 2 + 72 * a * b +
        97 * a + 8 * b ^ 2 + 141 * b + 64 := by positivity
    rw [hN_eq] at hnag
    have hsq : u₀ ^ 2 < (D - 2 * T1) ^ 2 := by
      have : 2 * T1 * u₀ ^ 2 < 2 * T1 * (D - 2 * T1) ^ 2 := by linarith
      exact lt_of_mul_lt_mul_left this (by omega)
    exact sq_lt_of_pos_local hu₀_pos.le (by omega) hsq
  cases s₀
  · simp only [Bool.false_eq_true, ↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hu2T : u₀ = 2 * T1 := by rw [hq0] at hq; omega
      rw [hu2T, hN_eq] at hnorm₀
      have hv_eq : D * v₀ ^ 2 = D * (4 * W1 ^ 2 + 3) := by
        linear_combination -hnorm₀ + 4 * hunit
      exact sq_eq_four_sq_add_three_impossible hW1 (mul_left_cancel₀ (by omega : D ≠ 0) hv_eq)
    · have hq_impossible : False := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · have hq0 : q ≤ 0 := by omega
          have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
      exact hq_impossible
  · simp only [↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hu2 : u₀ = 2 := by rw [hq0] at hq; omega
      rw [hu2, hN_eq] at hnorm₀
      have hv_neg : D * v₀ ^ 2 = -3 * D := by linarith
      have hv_nn : 0 ≤ D * v₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg v₀)
      omega
    · have hq_impossible : False := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · have hq0 : q ≤ 0 := by omega
          have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
      exact hq_impossible

/-! ## 2. Theorem T1-13: Sextic `𝒪_K` Norm-`-4` Symmetric Nagell Descent -/

/-- Symmetric `±4N` Nagell descent in `𝒪_K` using a norm-`-4` unit `T1^2 - D * W1^2 = -4`. -/
theorem ok_neg_norm_nagell_descent {D N T1 W1 : ℤ} (hD : 5 ≤ D) (hD_odd : D % 2 = 1)
    (hN : 1 ≤ N) (hD_not_dvd : ¬ D ∣ 4 * N) (hT1 : 4 ≤ T1) (hW1 : 1 ≤ W1)
    (hunit : T1 ^ 2 - D * W1 ^ 2 = -4)
    {U V : ℤ} {s : Bool} (hU : 0 < U)
    (hnorm : U ^ 2 - D * V ^ 2 = if s then 4 * N else -(4 * N))
    (hcong : if s then (D ∣ U - 4 ∨ D ∣ U + 4) else (D ∣ U - 2 * T1 ∨ D ∣ U + 2 * T1)) :
    ∃ (U₀ V₀ : ℤ) (s₀ : Bool), 0 < U₀ ∧
      U₀ ^ 2 - D * V₀ ^ 2 = (if s₀ then 4 * N else -(4 * N)) ∧
      T1 * U₀ ^ 2 ≤ N * (T1 ^ 2 + 4) ∧
      (if s₀ then (D ∣ U₀ - 4 ∨ D ∣ U₀ + 4) else (D ∣ U₀ - 2 * T1 ∨ D ∣ U₀ + 2 * T1)) := by
  have hT1W1 : (2 : ℤ) ∣ T1 - W1 := parity_same_of_odd_D_local (c := -1) hD_odd (by linarith)
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  suffices h : ∀ n : ℕ, ∀ (U V : ℤ) (s : Bool), U.toNat = n → 0 < U →
      U ^ 2 - D * V ^ 2 = (if s then 4 * N else -(4 * N)) →
      (if s then (D ∣ U - 4 ∨ D ∣ U + 4) else (D ∣ U - 2 * T1 ∨ D ∣ U + 2 * T1)) →
      ∃ (U₀ V₀ : ℤ) (s₀ : Bool), 0 < U₀ ∧
        U₀ ^ 2 - D * V₀ ^ 2 = (if s₀ then 4 * N else -(4 * N)) ∧
        T1 * U₀ ^ 2 ≤ N * (T1 ^ 2 + 4) ∧
        (if s₀ then (D ∣ U₀ - 4 ∨ D ∣ U₀ + 4) else (D ∣ U₀ - 2 * T1 ∨ D ∣ U₀ + 2 * T1)) from
    h U.toNat U V s rfl hU hnorm hcong
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro U V s hn hU hnorm hcong
    by_cases hbound : T1 * U ^ 2 ≤ N * (T1 ^ 2 + 4)
    · exact ⟨U, V, s, hU, hnorm, hbound, hcong⟩
    · have hgt : N * (T1 ^ 2 + 4) < T1 * U ^ 2 := by omega
      set Va : ℤ := |V|
      have hVa_nn : 0 ≤ Va := abs_nonneg V
      have hnorm_Va : U ^ 2 - D * Va ^ 2 = if s then 4 * N else -(4 * N) := by
        dsimp only [Va]; rw [sq_abs]; exact hnorm
      have hUVa : (2 : ℤ) ∣ U - Va := by
        cases s
        · simp only [Bool.false_eq_true, ↓reduceIte] at hnorm_Va
          exact parity_same_of_odd_D_local (c := -N) hD_odd (by linarith)
        · simp only [↓reduceIte] at hnorm_Va
          exact parity_same_of_odd_D_local (c := N) hD_odd hnorm_Va
      have h2U1 : (2 : ℤ) ∣ T1 * U - D * W1 * Va := by
        obtain ⟨a, ha⟩ := hT1W1
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * U + W1 * b - (D / 2) * W1 * Va, ?_⟩
        have hD_eq : D = 2 * (D / 2) + 1 := by omega
        linear_combination U * ha + W1 * hb - W1 * Va * hD_eq
      have h2V' : (2 : ℤ) ∣ T1 * Va - W1 * U := by
        obtain ⟨a, ha⟩ := hT1W1
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * Va - W1 * b, ?_⟩
        linear_combination Va * ha - W1 * hb
      obtain ⟨U1, hU1_eq⟩ := h2U1
      obtain ⟨V', hV'_eq⟩ := h2V'
      have h2U1_eq : 2 * U1 = T1 * U - D * W1 * Va := hU1_eq.symm
      have h2V'_eq : 2 * V' = T1 * Va - W1 * U := hV'_eq.symm
      set U' : ℤ := |U1|
      have hnorm' : U' ^ 2 - D * V' ^ 2 = if !s then 4 * N else -(4 * N) := by
        have h4 : 4 * (U1 ^ 2 - D * V' ^ 2) = -(4 * (U ^ 2 - D * Va ^ 2)) := by
          linear_combination
            (2 * U1 + T1 * U - D * W1 * Va) * h2U1_eq -
            D * (2 * V' + T1 * Va - W1 * U) * h2V'_eq +
            (U ^ 2 - D * Va ^ 2) * hunit
        have h1 : U1 ^ 2 - D * V' ^ 2 = -(U ^ 2 - D * Va ^ 2) := by omega
        dsimp only [U']; rw [sq_abs, h1, hnorm_Va]
        cases s <;> simp
      have hU'_pos : 0 < U' := by
        have hU1_ne : U1 ≠ 0 := by
          intro h0
          have hU'0 : U' = 0 := by dsimp [U']; rw [h0, abs_zero]
          rw [hU'0] at hnorm'
          cases s
          · simp at hnorm'
            have : 0 ≤ D * V' ^ 2 := mul_nonneg (by omega) (sq_nonneg V')
            omega
          · simp at hnorm'
            exact hD_not_dvd ⟨V' ^ 2, by linarith⟩
        exact abs_pos.mpr hU1_ne
      have hU'_lt : U' < U := by
        have hDW_nn : 0 ≤ D * W1 * Va := mul_nonneg (mul_nonneg (by omega) (by omega)) hVa_nn
        have hL_nn : 0 ≤ (T1 - 2) * U := mul_nonneg (by omega) hU.le
        have hR_nn : 0 ≤ (T1 + 2) * U := mul_nonneg (by omega) hU.le
        have hDW_sq : (D * W1 * Va) ^ 2 =
            (T1 ^ 2 + 4) * (U ^ 2 - (if s then 4 * N else -(4 * N))) := by
          linear_combination -(T1 ^ 2 + 4) * hnorm_Va - D * Va ^ 2 * hunit
        have hlow : (T1 - 2) * U < D * W1 * Va := by
          have hsq : ((T1 - 2) * U) ^ 2 < (D * W1 * Va) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have h1 : 0 < 4 * T1 * U ^ 2 := mul_pos (by omega) (sq_pos_of_pos hU)
              have h2 : 0 < 4 * N * (T1 ^ 2 + 4) := mul_pos (by omega) (by positivity)
              have hid : (T1 ^ 2 + 4) * (U ^ 2 - -(4 * N)) - ((T1 - 2) * U) ^ 2 =
                  4 * T1 * U ^ 2 + 4 * N * (T1 ^ 2 + 4) := by ring
              linarith
            · simp
              have hid : (T1 ^ 2 + 4) * (U ^ 2 - 4 * N) - ((T1 - 2) * U) ^ 2 =
                  4 * (T1 * U ^ 2 - N * (T1 ^ 2 + 4)) := by ring
              linarith
          exact sq_lt_of_pos_local hL_nn hDW_nn hsq
        have hhigh : D * W1 * Va < (T1 + 2) * U := by
          have hsq : (D * W1 * Va) ^ 2 < ((T1 + 2) * U) ^ 2 := by
            rw [hDW_sq]
            cases s
            · simp
              have hid : ((T1 + 2) * U) ^ 2 - (T1 ^ 2 + 4) * (U ^ 2 - -(4 * N)) =
                  4 * (T1 * U ^ 2 - N * (T1 ^ 2 + 4)) := by ring
              linarith
            · simp
              have h1 : 0 < 4 * T1 * U ^ 2 := mul_pos (by omega) (sq_pos_of_pos hU)
              have h2 : 0 < 4 * N * (T1 ^ 2 + 4) := mul_pos (by omega) (by positivity)
              have hid : ((T1 + 2) * U) ^ 2 - (T1 ^ 2 + 4) * (U ^ 2 - 4 * N) =
                  4 * T1 * U ^ 2 + 4 * N * (T1 ^ 2 + 4) := by ring
              linarith
          exact sq_lt_of_pos_local hDW_nn hR_nn hsq
        dsimp only [U']
        rw [abs_lt]
        constructor <;> linarith
      have hcong' : if !s then (D ∣ U' - 4 ∨ D ∣ U' + 4)
          else (D ∣ U' - 2 * T1 ∨ D ∣ U' + 2 * T1) := by
        have hU'_eq : U' = U1 ∨ U' = -U1 := abs_choice U1
        cases s
        · simp only [Bool.not_false, ite_true, ite_false] at hcong ⊢
          rcases hU'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · right
            have h2d : D ∣ 2 * (U' + 4) :=
              ⟨T1 * q + 2 * W1 ^ 2 - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq + 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · left
            have h2d : D ∣ 2 * (U' - 4) :=
              ⟨T1 * q - 2 * W1 ^ 2 - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq - 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · left
            have h2d : D ∣ 2 * (U' - 4) :=
              ⟨-(T1 * q + 2 * W1 ^ 2 - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq - 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · right
            have h2d : D ∣ 2 * (U' + 4) :=
              ⟨-(T1 * q - 2 * W1 ^ 2 - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq + 2 * hunit⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
        · simp only [Bool.not_true, ite_true, ite_false] at hcong ⊢
          rcases hU'_eq with heq | heq <;> rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
          · left
            have h2d : D ∣ 2 * (U' - 2 * T1) :=
              ⟨T1 * q - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · right
            have h2d : D ∣ 2 * (U' + 2 * T1) :=
              ⟨T1 * q - W1 * Va, by rw [heq]; linear_combination h2U1_eq + T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · right
            have h2d : D ∣ 2 * (U' + 2 * T1) :=
              ⟨-(T1 * q - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
          · left
            have h2d : D ∣ 2 * (U' - 2 * T1) :=
              ⟨-(T1 * q - W1 * Va), by rw [heq]; linear_combination -h2U1_eq - T1 * hq⟩
            exact hcopD2.dvd_of_dvd_mul_left h2d
      exact ih U'.toNat (by omega) U' V' (!s) rfl hU'_pos hnorm' hcong'

private theorem sq_eq_four_sq_add_twelve_impossible {V W1 : ℤ} (hW1 : 2 ≤ W1)
    (h : V ^ 2 = 4 * W1 ^ 2 + 12) : False := by
  set Va : ℤ := |V|
  have hfac : (Va - 2 * W1) * (Va + 2 * W1) = 12 := by
    have : Va ^ 2 = 4 * W1 ^ 2 + 12 := by dsimp [Va]; rw [sq_abs]; exact h
    linear_combination this
  have hVa_nn : 0 ≤ Va := abs_nonneg V
  have hsum : 4 ≤ Va + 2 * W1 := by omega
  by_cases hle0 : Va - 2 * W1 ≤ 0
  · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ Va + 2 * W1); omega
  · by_cases hge3 : 3 ≤ Va - 2 * W1
    · have h4 : 4 < Va + 2 * W1 := by omega
      have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ Va + 2 * W1)
      linarith
    · have h12 : Va - 2 * W1 = 1 ∨ Va - 2 * W1 = 2 := by omega
      rcases h12 with h1 | h2
      · rw [h1, one_mul] at hfac; omega
      · rw [h2] at hfac; omega

/-- **Theorem T1-13 (Sextic `𝒪_K` Norm-`-4` Kill — Zero Exceptions for `W1 ≥ 2`)**:
    For EVERY even `y ≥ 33` and `t ≥ 1`, if `T1^2 - (y - 1) * W1^2 = -4` admits a solution
    with `4 ≤ T1`, `8 * T1 ≤ y - 1`, and `2 ≤ W1`, then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_ok_sextic_neg_norm_impossible {x y t : ℕ} {T1 W1 : ℤ}
    (hy : 33 ≤ y) (heven : Even y) (hT1 : 4 ≤ T1) (hT1_small : 8 * T1 ≤ (y : ℤ) - 1)
    (hW1 : 2 ≤ W1) (hunit : T1 ^ 2 - ((y : ℤ) - 1) * W1 ^ 2 = -4)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD32 : 32 ≤ D := by omega
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
  have hD_not_dvd : ¬ D ∣ 4 * N := by
    rintro ⟨q, hq⟩
    have h16 : D ∣ 16 := ⟨q - 12, by linarith⟩
    have := Int.le_of_dvd (by norm_num) h16
    omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    dsimp [D, N]; linear_combination 4 * hpell
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have h1 : D ∣ (y : ℤ) ^ t - 1 := by
      dsimp [D]; simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨4 * q, by linear_combination 4 * hq⟩
  obtain ⟨U₀, V₀, s₀, hU₀_pos, hnorm₀, hnag, hcong₀⟩ :=
    ok_neg_norm_nagell_descent (by omega) hD_odd (by dsimp [N]; omega) hD_not_dvd hT1 (by omega) hunit
      (U := 4 * (y : ℤ) ^ t) (V := 2 * (2 * (x : ℤ) + 1)) (s := true)
      (by positivity) (by simpa using hnorm4) (by simpa using Or.inl hcong)
  -- Polynomial margin: `T1 * (D - 2 * T1)^2 > (3 * D + 4) * (T1^2 + 4)`
  have hU₀_lt : U₀ < D - 2 * T1 := by
    set a : ℤ := T1 - 4
    set b : ℤ := D - 8 * T1
    have ha : 0 ≤ a := by omega
    have hb : 0 ≤ b := by omega
    have hdiff : T1 * (D - 2 * T1) ^ 2 - (3 * D + 4) * (T1 ^ 2 + 4) =
        12 * a ^ 3 + 9 * a ^ 2 * b + 140 * a ^ 2 + a * b ^ 2 + 72 * a * b +
        448 * a + 4 * b ^ 2 + 132 * b + 304 := by
      dsimp [a, b]; ring
    have hpos : 0 < 12 * a ^ 3 + 9 * a ^ 2 * b + 140 * a ^ 2 + a * b ^ 2 + 72 * a * b +
        448 * a + 4 * b ^ 2 + 132 * b + 304 := by positivity
    rw [hN_eq] at hnag
    have hsq : U₀ ^ 2 < (D - 2 * T1) ^ 2 := by
      have : T1 * U₀ ^ 2 < T1 * (D - 2 * T1) ^ 2 := by linarith
      exact lt_of_mul_lt_mul_left this (by omega)
    exact sq_lt_of_pos_local hU₀_pos.le (by omega) hsq
  cases s₀
  · simp only [Bool.false_eq_true, ↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hU2T : U₀ = 2 * T1 := by rw [hq0] at hq; omega
      rw [hU2T, hN_eq] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (4 * W1 ^ 2 + 12) := by
        linear_combination -hnorm₀ + 4 * hunit
      exact sq_eq_four_sq_add_twelve_impossible hW1 (mul_left_cancel₀ (by omega : D ≠ 0) hV_eq)
    · exfalso
      by_cases hq1 : 1 ≤ q
      · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
      · have hq0 : q ≤ 0 := by omega
        have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
  · simp only [↓reduceIte] at hnorm₀ hcong₀
    rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq0 : q = 0 := by
        by_cases hq1 : 1 ≤ q
        · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      have hU4 : U₀ = 4 := by rw [hq0] at hq; omega
      rw [hU4, hN_eq] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · exfalso
      by_cases hq1 : 1 ≤ q
      · have : D * 1 ≤ D * q := mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D); omega
      · have hq0 : q ≤ 0 := by omega
        have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega

#print axioms neg_norm_nagell_descent
#print axioms h2_neg_norm_small_unit_impossible
#print axioms ok_neg_norm_nagell_descent
#print axioms h2_ok_sextic_neg_norm_impossible

end GoormaghtighH2NegNorm
