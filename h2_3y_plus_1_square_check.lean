import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Zify
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Algebra.Ring.Parity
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

-- === TARGET: h2_3y_plus_1_square.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Theorem T1-8: The `3y + 1 = m^2` Family (`y = 4k(3k ± 1)`)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Proves unconditionally for ALL `t ≥ 1`:
  1. `h2_3y_add_one_sq_minus_impossible`:
       For EVERY `k ≥ 1`, `x^2 + x + 1 ≠ repunit (4 * k * (3 * k - 1)) (2 * t)` (mod-4 kill).
  2. `h2_3y_add_one_sq_plus_odd_impossible`:
       For EVERY odd `k ≥ 1`, `x^2 + x + 1 ≠ repunit (4 * k * (3 * k + 1)) (2 * t)` (mod-8 kill).
  3. `h2_3y_add_one_sq_even_qr_filters`:
       For EVERY `r ≥ 1`, any solution on `y = 8 * r * (6 * r + 1)` forces coprime odd `(u, v)`
       with `2 * y^t - (12 * r + 1) = (12 * r - 1) * u^2` and
       `2 * y^t + (12 * r + 1) = (4 * r + 1) * v^2`, hence:
       * `(4 * r + 1) ∣ u^2 + 1` (every prime `p ∣ 4r + 1` is `≡ 1 (mod 4)`),
       * `(12 * r - 1) ∣ v^2 - 3` (every prime `p ∣ 12r - 1` is `≡ ±1 (mod 12)`),
       * `(6 * r + 1) ∣ v^2 + 3` (every prime `p ∣ 6r + 1` is `≡ 1 (mod 3)`).
-/

namespace GoormaghtighH2ThreeYPlusOneSq

open GoormaghtighH2RealQuad

/-! ## 1. Elementary Coprime Square Factorization & Odd-Square Mod 8 -/

private theorem coprime_mul_eq_sq_left {a b c : ℕ} (ha : 0 < a) (hcop : Nat.Coprime a b)
    (heq : a * b = c ^ 2) : ∃ v : ℕ, a = v ^ 2 := by
  set v := Nat.gcd a c
  have hv_pos : 0 < v := Nat.gcd_pos_of_pos_left c ha
  obtain ⟨a', ha'⟩ := Nat.gcd_dvd_left a c
  obtain ⟨c', hc'⟩ := Nat.gcd_dvd_right a c
  have hcop_ac : Nat.Coprime a' c' := by
    have h1 : Nat.gcd (v * a') (v * c') = v := by rw [← ha', ← hc']
    rw [Nat.gcd_mul_left] at h1
    have h2 : Nat.gcd a' c' = 1 := Nat.eq_of_mul_eq_mul_left hv_pos (by simpa using h1)
    exact h2
  have hmul : v * (a' * b) = v * (v * c' ^ 2) := by
    calc v * (a' * b) = (v * a') * b := by ring
      _ = a * b := by rw [← ha']
      _ = c ^ 2 := heq
      _ = (v * c') ^ 2 := by rw [hc']
      _ = v * (v * c' ^ 2) := by ring
  have hred : a' * b = v * c' ^ 2 := Nat.eq_of_mul_eq_mul_left hv_pos hmul
  have ha'_dvd_v : a' ∣ v := by
    have hd : a' ∣ v * c' ^ 2 := ⟨b, hred.symm⟩
    exact (hcop_ac.pow_right 2).dvd_of_dvd_mul_right hd
  have hv_dvd_a' : v ∣ a' := by
    have hd : v ∣ a' * b := ⟨c' ^ 2, hred⟩
    have hvb : Nat.Coprime v b := hcop.coprime_dvd_left (Nat.gcd_dvd_left a c)
    exact hvb.dvd_of_dvd_mul_right hd
  have hveq : a' = v := Nat.dvd_antisymm ha'_dvd_v hv_dvd_a'
  exact ⟨v, by rw [ha', hveq, sq]⟩

private theorem odd_sq_mod8 {v : ℕ} (hodd : Odd v) : v ^ 2 % 8 = 1 := by
  obtain ⟨j, rfl⟩ := hodd
  have heven : 2 ∣ j * (j + 1) := by
    rcases Nat.even_or_odd j with ⟨m, hm⟩ | ⟨m, hm⟩
    · exact ⟨m * (j + 1), by rw [hm]; ring⟩
    · exact ⟨j * (m + 1), by rw [hm]; ring⟩
  obtain ⟨q, hq⟩ := heven
  have hsq : (2 * j + 1) ^ 2 = 8 * q + 1 := by
    calc (2 * j + 1) ^ 2 = 4 * (j * (j + 1)) + 1 := by ring
      _ = 4 * (2 * q) + 1 := by rw [hq]
      _ = 8 * q + 1 := by ring
  omega

private theorem pell_split_coprime {y t m : ℕ} (hy : 2 ≤ y) (ht : 1 ≤ t) (hm_odd : Odd m)
    (hm_sq : 3 * y + 1 = m ^ 2) (hm_lt : m < 2 * y ^ t) :
    Nat.Coprime (2 * y ^ t - m) (2 * y ^ t + m) := by
  rw [Nat.coprime_iff_gcd_eq_one]
  set g := Nat.gcd (2 * y ^ t - m) (2 * y ^ t + m)
  have hgl : g ∣ 2 * y ^ t - m := Nat.gcd_dvd_left _ _
  have hgr : g ∣ 2 * y ^ t + m := Nat.gcd_dvd_right _ _
  have hadd : (2 * y ^ t - m) + (2 * y ^ t + m) = 4 * y ^ t := by omega
  have hsub : (2 * y ^ t + m) - (2 * y ^ t - m) = 2 * m := by omega
  have hg_4yt : g ∣ 4 * y ^ t := hadd ▸ dvd_add hgl hgr
  have hg_2m : g ∣ 2 * m := hsub ▸ Nat.dvd_sub hgr hgl
  have hg_odd : ¬ 2 ∣ g := by
    intro h2
    have h2r : 2 ∣ 2 * y ^ t + m := dvd_trans h2 hgr
    obtain ⟨a, ha⟩ := h2r
    obtain ⟨b, rfl⟩ := hm_odd
    omega
  have hg_cop2 : Nat.Coprime g 2 :=
    (by decide : Nat.Prime 2).coprime_iff_not_dvd.mpr hg_odd |>.symm
  have hg_m : g ∣ m := hg_cop2.dvd_of_dvd_mul_left hg_2m
  have hg_yt : g ∣ y ^ t := (hg_cop2.pow_right 2).dvd_of_dvd_mul_left (by simpa [show 4 = 2 ^ 2 by norm_num] using hg_4yt)
  have hg_cop_m_y : Nat.Coprime m y := by
    rw [Nat.coprime_iff_gcd_eq_one]
    set d := Nat.gcd m y
    have hd_m2 : d ∣ m ^ 2 := dvd_trans (Nat.gcd_dvd_left m y) (dvd_pow_self m (by omega))
    have hd_3y : d ∣ 3 * y := dvd_mul_of_dvd_right (Nat.gcd_dvd_right m y) 3
    have hd_1 : d ∣ 1 := by
      have : 3 * y + 1 - 3 * y = 1 := by omega
      rw [← this]
      exact Nat.dvd_sub (hm_sq ▸ hd_m2) hd_3y
    exact Nat.eq_one_of_dvd_one hd_1
  have hg_cop_yt : Nat.Coprime g (y ^ t) := (hg_cop_m_y.coprime_dvd_left hg_m).pow_right t
  exact Nat.eq_one_of_dvd_one (hg_cop_yt.dvd_of_dvd_mul_right (by simpa using hg_yt))

private theorem pow_sub_one_dvd {y t d : ℕ} (hd : d ∣ y - 1) (hy : 1 ≤ y) :
    d ∣ y ^ t - 1 := by
  have hz : (d : ℤ) ∣ (y : ℤ) ^ t - 1 := by
    have h1 : (d : ℤ) ∣ (y : ℤ) - 1 := by
      have := Int.natCast_dvd_natCast.mpr hd
      zify [hy] at this; exact this
    exact dvd_trans h1 (by simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t)
  have h1le : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
  zify [h1le]
  exact hz

private theorem eight_dvd_two_mul_pow {y t : ℕ} (h4 : 4 ∣ y) (ht : 1 ≤ t) :
    8 ∣ 2 * y ^ t := by
  obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
  obtain ⟨q, rfl⟩ := h4
  rw [pow_succ']
  exact ⟨q * (4 * q) ^ t', by ring⟩

/-! ## 2. Theorem T1-8a: Case `-` (`y = 4 * k * (3 * k - 1)`, 50% of `3y + 1 = m^2`) -/

/-- **Theorem T1-8a**: For EVERY `k ≥ 1` and `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (4 * k * (3 * k - 1)) (2 * t)`. -/
theorem h2_3y_add_one_sq_minus_impossible {x k t : ℕ} (hk : 1 ≤ k) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (4 * k * (3 * k - 1)) (2 * t)) : False := by
  have hy_sub0 : 4 * k * (3 * k - 1) - 1 = (2 * k - 1) * (6 * k + 1) := by
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    rw [show 3 * (j + 1) - 1 = 3 * j + 2 by omega, show 2 * (j + 1) - 1 = 2 * j + 1 by omega]
    have : 4 * (j + 1) * (3 * j + 2) = (2 * j + 1) * (6 * (j + 1) + 1) + 1 := by ring
    omega
  set y := 4 * k * (3 * k - 1)
  set m := 6 * k - 1
  set d1 := 2 * k - 1
  set d2 := 6 * k + 1
  have hy8 : 8 ≤ y := by
    have : 2 ≤ 3 * k - 1 := by omega
    have := Nat.mul_le_mul (show 4 ≤ 4 * k by omega) this
    omega
  have hm_sq : 3 * y + 1 = m ^ 2 := by
    dsimp [y, m]; zify [show 1 ≤ 3 * k by omega, show 1 ≤ 6 * k by omega]; ring
  have hy_sub : y - 1 = d1 * d2 := by
    exact hy_sub0
  have hm_lt : m < 2 * y ^ t := by
    have hpow : y ≤ y ^ t := Nat.le_self_pow (by omega) y
    have hy_ge : 8 * k ≤ y := by
      have := Nat.mul_le_mul_left (4 * k) (show 2 ≤ 3 * k - 1 by omega); omega
    omega
  have hpell_z := pell_real_quad_eq (by omega) hsol
  have hprod : (2 * y ^ t - m) * (2 * y ^ t + m) = (y - 1) * (2 * x + 1) ^ 2 := by
    zify [show m ≤ 2 * y ^ t by omega, show 1 ≤ y by omega]
    have hm_sq_z : 3 * (y : ℤ) + 1 = (m : ℤ) ^ 2 := by exact_mod_cast hm_sq
    linear_combination hpell_z + hm_sq_z
  have hcop := pell_split_coprime (by omega) ht ⟨3 * k - 1, by dsimp [m]; omega⟩ hm_sq hm_lt
  have hd2_dvd : d2 ∣ 2 * y ^ t + m := by
    have h1 : d2 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_left d2 d1) (by omega)
    have h2 : d2 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : 2 * y ^ t + m = 2 * (y ^ t - 1) + d2 := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d2]; omega
    rw [h3]; exact dvd_add h2 (dvd_refl d2)
  have hd1_dvd : d1 ∣ 2 * y ^ t - m := by
    have h1 : d1 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_right d1 d2) (by omega)
    have h2 : d1 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : (2 * y ^ t - m) + 3 * d1 = 2 * (y ^ t - 1) := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d1]; omega
    have h4 : 2 * y ^ t - m = 2 * (y ^ t - 1) - 3 * d1 := by omega
    rw [h4]; exact Nat.dvd_sub h2 (dvd_mul_left d1 3)
  obtain ⟨A, hA⟩ := hd2_dvd
  obtain ⟨B, hB⟩ := hd1_dvd
  have hAB : B * A = (2 * x + 1) ^ 2 := by
    rw [hA, hB, hy_sub] at hprod
    have hrew : (d1 * B) * (d2 * A) = (d1 * d2) * (B * A) := by ring
    rw [hrew] at hprod
    have hd_pos : 0 < d1 * d2 := Nat.mul_pos (by dsimp [d1]; omega) (by dsimp [d2]; omega)
    exact Nat.eq_of_mul_eq_mul_left hd_pos hprod
  have hcop_AB : Nat.Coprime A B :=
    (hcop.symm.coprime_dvd_left ⟨d2, by rw [hA]; ring⟩).coprime_dvd_right ⟨d1, by rw [hB]; ring⟩
  have hA_pos : 0 < A := by
    rcases Nat.eq_zero_or_pos A with rfl | h
    · simp at hA; omega
    · exact h
  obtain ⟨v, hv⟩ := coprime_mul_eq_sq_left hA_pos hcop_AB (by rw [Nat.mul_comm]; exact hAB)
  have hv_odd : Odd v := by
    by_contra hnot
    obtain ⟨j, rfl⟩ := Nat.not_odd_iff_even.mp hnot
    have h2A : 2 ∣ 2 * y ^ t + m := by
      rw [hA, hv]; exact ⟨d2 * (2 * j ^ 2), by ring⟩
    obtain ⟨q, hq⟩ := h2A
    dsimp [m] at hq; omega
  have hv8 : v ^ 2 % 8 = 1 := odd_sq_mod8 hv_odd
  have h8 : 8 ∣ 2 * y ^ t := eight_dvd_two_mul_pow ⟨k * (3 * k - 1), by dsimp [y]; ring⟩ ht
  rw [hv] at hA
  obtain ⟨q8, hq8⟩ := h8
  have hv4 : v ^ 2 = 4 * (v ^ 2 / 4) + 1 := by omega
  have hmod4 : (2 * y ^ t + m) % 4 = (d2 * v ^ 2) % 4 := by rw [hA]
  rw [hq8, hv4] at hmod4
  dsimp [m, d2] at hmod4
  rw [show (6 * k + 1) * (4 * (v ^ 2 / 4) + 1) = 4 * ((6 * k + 1) * (v ^ 2 / 4)) + (6 * k + 1) by ring] at hmod4
  omega

/-! ## 3. Theorem T1-8b: Case `+` Odd `k` (`y = 4 * k * (3 * k + 1)`, 25% of `3y + 1 = m^2`) -/

/-- Exact coprime factorization for Case `+` (`y = 4 * k * (3 * k + 1)`, `m = 6 * k + 1`). -/
theorem h2_3y_add_one_sq_plus_factor {x k t : ℕ} (hk : 1 ≤ k) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (4 * k * (3 * k + 1)) (2 * t)) :
    ∃ u v : ℕ, Odd u ∧ Odd v ∧
      2 * (4 * k * (3 * k + 1)) ^ t - (6 * k + 1) = (6 * k - 1) * u ^ 2 ∧
      2 * (4 * k * (3 * k + 1)) ^ t + (6 * k + 1) = (2 * k + 1) * v ^ 2 := by
  have hy_sub0 : 4 * k * (3 * k + 1) - 1 = (6 * k - 1) * (2 * k + 1) := by
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    rw [show 6 * (j + 1) - 1 = 6 * j + 5 by omega]
    have : 4 * (j + 1) * (3 * (j + 1) + 1) = (6 * j + 5) * (2 * (j + 1) + 1) + 1 := by ring
    omega
  set y := 4 * k * (3 * k + 1)
  set m := 6 * k + 1
  set d1 := 6 * k - 1
  set d2 := 2 * k + 1
  have hy16 : 16 ≤ y := by
    have := Nat.mul_le_mul (show 4 ≤ 4 * k by omega) (show 4 ≤ 3 * k + 1 by omega)
    omega
  have hm_sq : 3 * y + 1 = m ^ 2 := by dsimp [y, m]; ring
  have hy_sub : y - 1 = d1 * d2 := by
    exact hy_sub0
  have hm_lt : m < 2 * y ^ t := by
    have hpow : y ≤ y ^ t := Nat.le_self_pow (by omega) y
    have hy_ge : 16 * k ≤ y := by
      have := Nat.mul_le_mul_left (4 * k) (show 4 ≤ 3 * k + 1 by omega); omega
    omega
  have hpell_z := pell_real_quad_eq (by omega) hsol
  have hprod : (2 * y ^ t - m) * (2 * y ^ t + m) = (y - 1) * (2 * x + 1) ^ 2 := by
    zify [show m ≤ 2 * y ^ t by omega, show 1 ≤ y by omega]
    have hm_sq_z : 3 * (y : ℤ) + 1 = (m : ℤ) ^ 2 := by exact_mod_cast hm_sq
    linear_combination hpell_z + hm_sq_z
  have hcop := pell_split_coprime (by omega) ht ⟨3 * k, by dsimp [m]; omega⟩ hm_sq hm_lt
  have hd2_dvd : d2 ∣ 2 * y ^ t + m := by
    have h1 : d2 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_left d2 d1) (by omega)
    have h2 : d2 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : 2 * y ^ t + m = 2 * (y ^ t - 1) + 3 * d2 := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d2]; omega
    rw [h3]; exact dvd_add h2 (dvd_mul_left d2 3)
  have hd1_dvd : d1 ∣ 2 * y ^ t - m := by
    have h1 : d1 ∣ y ^ t - 1 := pow_sub_one_dvd (hy_sub ▸ dvd_mul_right d1 d2) (by omega)
    have h2 : d1 ∣ 2 * (y ^ t - 1) := dvd_mul_of_dvd_right h1 2
    have h3 : 2 * y ^ t - m = 2 * (y ^ t - 1) - d1 := by
      have : 1 ≤ y ^ t := Nat.one_le_pow t y (by omega)
      dsimp [m, d1]; omega
    rw [h3]; exact Nat.dvd_sub h2 (dvd_refl d1)
  obtain ⟨A, hA⟩ := hd2_dvd
  obtain ⟨B, hB⟩ := hd1_dvd
  have hAB : B * A = (2 * x + 1) ^ 2 := by
    rw [hA, hB, hy_sub] at hprod
    have hrew : (d1 * B) * (d2 * A) = (d1 * d2) * (B * A) := by ring
    rw [hrew] at hprod
    have hd_pos : 0 < d1 * d2 := Nat.mul_pos (by dsimp [d1]; omega) (by dsimp [d2]; omega)
    exact Nat.eq_of_mul_eq_mul_left hd_pos hprod
  have hcop_AB : Nat.Coprime A B :=
    (hcop.symm.coprime_dvd_left ⟨d2, by rw [hA]; ring⟩).coprime_dvd_right ⟨d1, by rw [hB]; ring⟩
  have hA_pos : 0 < A := by
    rcases Nat.eq_zero_or_pos A with rfl | h
    · simp at hA <;> omega
    · exact h
  have hB_pos : 0 < B := by
    rcases Nat.eq_zero_or_pos B with rfl | h
    · simp at hB <;> omega
    · exact h
  obtain ⟨v, hv⟩ := coprime_mul_eq_sq_left hA_pos hcop_AB (by rw [Nat.mul_comm]; exact hAB)
  obtain ⟨u, hu⟩ := coprime_mul_eq_sq_left hB_pos hcop_AB.symm hAB
  have hv_odd : Odd v := by
    by_contra hnot
    obtain ⟨j, rfl⟩ := Nat.not_odd_iff_even.mp hnot
    have h2A : 2 ∣ 2 * y ^ t + m := by rw [hA, hv]; exact ⟨d2 * (2 * j ^ 2), by ring⟩
    obtain ⟨q, hq⟩ := h2A; dsimp [m] at hq; omega
  have hu_odd : Odd u := by
    by_contra hnot
    obtain ⟨j, rfl⟩ := Nat.not_odd_iff_even.mp hnot
    have h2B : 2 ∣ 2 * y ^ t - m := by rw [hB, hu]; exact ⟨d1 * (2 * j ^ 2), by ring⟩
    obtain ⟨q, hq⟩ := h2B; dsimp [m] at hq; omega
  exact ⟨u, v, hu_odd, hv_odd, hu ▸ hB, hv ▸ hA⟩

/-- **Theorem T1-8b**: For EVERY odd `k ≥ 1` and `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (4 * k * (3 * k + 1)) (2 * t)`. -/
theorem h2_3y_add_one_sq_plus_odd_impossible {x k t : ℕ} (hk : 1 ≤ k) (hodd : Odd k) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (4 * k * (3 * k + 1)) (2 * t)) : False := by
  obtain ⟨_, v, _, hv_odd, _, hv_eq⟩ := h2_3y_add_one_sq_plus_factor hk ht hsol
  have hv8 : v ^ 2 % 8 = 1 := odd_sq_mod8 hv_odd
  have h8 : 8 ∣ 2 * (4 * k * (3 * k + 1)) ^ t :=
    eight_dvd_two_mul_pow ⟨k * (3 * k + 1), by ring⟩ ht
  obtain ⟨q8, hq8⟩ := h8
  obtain ⟨r, rfl⟩ := hodd
  have hv_form : v ^ 2 = 8 * (v ^ 2 / 8) + 1 := by omega
  rw [hq8, hv_form] at hv_eq
  rw [show (2 * (2 * r + 1) + 1) * (8 * (v ^ 2 / 8) + 1) = 8 * ((2 * (2 * r + 1) + 1) * (v ^ 2 / 8)) + (2 * (2 * r + 1) + 1) by ring] at hv_eq
  omega

/-! ## 4. Theorem T1-8c: Quadratic-Residue Filters on Remaining 25% (`y = 8 * r * (6 * r + 1)`) -/

/-- **Theorem T1-8c**: For EVERY `r ≥ 1` and `t ≥ 1`, any solution on `y = 8 * r * (6 * r + 1)`
    forces odd `(u, v)` satisfying the three exact quadratic-residue divisibilities:
    `(4r + 1) ∣ u^2 + 1`, `(12r - 1) ∣ v^2 - 3`, and `(6r + 1) ∣ v^2 + 3`. -/
theorem h2_3y_add_one_sq_even_qr_filters {x r t : ℕ} (hr : 1 ≤ r) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (8 * r * (6 * r + 1)) (2 * t)) :
    ∃ u v : ℕ, Odd u ∧ Odd v ∧
      ((4 * (r : ℤ) + 1) ∣ (u : ℤ) ^ 2 + 1) ∧
      ((12 * (r : ℤ) - 1) ∣ (v : ℤ) ^ 2 - 3) ∧
      ((6 * (r : ℤ) + 1) ∣ (v : ℤ) ^ 2 + 3) := by
  have hy_eq : 8 * r * (6 * r + 1) = 4 * (2 * r) * (3 * (2 * r) + 1) := by ring
  rw [hy_eq] at hsol
  obtain ⟨u, v, hu_odd, hv_odd, hu_eq, hv_eq⟩ := h2_3y_add_one_sq_plus_factor (k := 2 * r) (by omega) ht hsol
  rw [← hy_eq] at hu_eq hv_eq
  have hu_z : 2 * ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t - (12 * (r : ℤ) + 1) =
      (12 * (r : ℤ) - 1) * (u : ℤ) ^ 2 := by
    have hm_le : 12 * r + 1 ≤ 2 * (8 * r * (6 * r + 1)) ^ t := by
      have h1 : 8 * r * (6 * r + 1) ≤ (8 * r * (6 * r + 1)) ^ t := Nat.le_self_pow (by omega) _
      have h2 : 8 * r * 7 ≤ 8 * r * (6 * r + 1) := Nat.mul_le_mul_left _ (by omega)
      omega
    have hcast : ((2 * (8 * r * (6 * r + 1)) ^ t - (6 * (2 * r) + 1) : ℕ) : ℤ) =
        (((6 * (2 * r) - 1) * u ^ 2 : ℕ) : ℤ) := by exact_mod_cast hu_eq
    zify [show 6 * (2 * r) + 1 ≤ 2 * (8 * r * (6 * r + 1)) ^ t by omega, show 1 ≤ 6 * (2 * r) by omega] at hcast
    push_cast at hcast ⊢
    linear_combination hcast
  have hv_z : 2 * ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t + (12 * (r : ℤ) + 1) =
      (4 * (r : ℤ) + 1) * (v : ℤ) ^ 2 := by
    have hcast : ((2 * (8 * r * (6 * r + 1)) ^ t + (6 * (2 * r) + 1) : ℕ) : ℤ) =
        (((2 * (2 * r) + 1) * v ^ 2 : ℕ) : ℤ) := by exact_mod_cast hv_eq
    push_cast at hcast ⊢
    linear_combination hcast
  have hdiff : (4 * (r : ℤ) + 1) * (v : ℤ) ^ 2 - (12 * (r : ℤ) - 1) * (u : ℤ) ^ 2 =
      24 * (r : ℤ) + 2 := by
    linear_combination hu_z - hv_z
  -- 1. `(4r + 1) ∣ u^2 + 1`
  have hd1 : (4 * (r : ℤ) + 1) ∣ (u : ℤ) ^ 2 + 1 := by
    have h4 : (4 * (r : ℤ) + 1) ∣ 4 * ((u : ℤ) ^ 2 + 1) :=
      ⟨3 * (u : ℤ) ^ 2 - (v : ℤ) ^ 2 + 6, by linear_combination hdiff⟩
    have hcop4 : IsCoprime (4 * (r : ℤ) + 1) 4 := ⟨1, -(r : ℤ), by ring⟩
    exact hcop4.dvd_of_dvd_mul_left h4
  -- 2. `(12r - 1) ∣ v^2 - 3`
  have hd2 : (12 * (r : ℤ) - 1) ∣ (v : ℤ) ^ 2 - 3 := by
    have h4 : (12 * (r : ℤ) - 1) ∣ 4 * ((v : ℤ) ^ 2 - 3) :=
      ⟨3 * (u : ℤ) ^ 2 - (v : ℤ) ^ 2 + 6, by linear_combination 3 * hdiff⟩
    have hcop4 : IsCoprime (12 * (r : ℤ) - 1) 4 := ⟨-1, 3 * (r : ℤ), by ring⟩
    exact hcop4.dvd_of_dvd_mul_left h4
  -- 3. `(6r + 1) ∣ v^2 + 3`
  have hd3 : (6 * (r : ℤ) + 1) ∣ (v : ℤ) ^ 2 + 3 := by
    have hyt : (6 * (r : ℤ) + 1) ∣ ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t := by
      obtain ⟨t', rfl⟩ : ∃ t', t = t' + 1 := ⟨t - 1, by omega⟩
      rw [pow_succ']
      exact ⟨(8 * (r : ℤ)) * ((8 * r * (6 * r + 1) : ℕ) : ℤ) ^ t', by push_cast; ring⟩
    obtain ⟨q, hq⟩ := hyt
    exact ⟨6 * q - 2 * (v : ℤ) ^ 2 + 6, by linear_combination -3 * hv_z + 6 * hq⟩
  exact ⟨u, v, hu_odd, hv_odd, hd1, hd2, hd3⟩

#print axioms h2_3y_add_one_sq_minus_impossible
#print axioms h2_3y_add_one_sq_plus_factor
#print axioms h2_3y_add_one_sq_plus_odd_impossible
#print axioms h2_3y_add_one_sq_even_qr_filters

end GoormaghtighH2ThreeYPlusOneSq
