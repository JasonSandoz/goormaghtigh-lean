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

-- === DEP: h2_ok_cubic_small_unit.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Maximal-Order `𝒪_K` Cubic Small-Unit & `m^2 - 3`, `m^2 + 5` Kills

Zero `sorry`, zero `nlinarith`, standard axioms only.

Main theorems:
  1. `ok_nagell_dual_number_descent`:
       Maximal-order `𝒪_K = ℤ[(1 + √D)/2]` Nagell descent + Dual-Number Sign Lock
       using any norm-`+1` unit `T2^2 - D * W2^2 = 4`, with an arbitrary step invariant `P`.
  2. `h2_ok_cubic_small_unit_impossible` (**Theorem T1-9 — Cubic Small-Unit Kill**):
       For EVERY even `y ≥ 8` (`y ≠ m^2 + 5`), if `T2^2 - (y - 1) * W2^2 = 4` has
       `3 ≤ T2`, `2 * T2 < y - 1`, `1 ≤ W2`, and `W2 ≠ 2`, then
       `x^2 + x + 1 ≠ repunit y (2 * t)` for ALL `t ≥ 1`.
       (On `y ≡ 6 (mod 8)` with odd `W2`, the `ℤ[√D]` unit is `T = (T2^3 - 3*T2)/2`,
       killing `T` up to `D^3 / 16`.)
  3. `h2_m2_sub_three_impossible` (**Theorem T1-10**):
       For EVERY odd `m ≥ 5` and `t ≥ 1`, `x^2 + x + 1 ≠ repunit (m^2 - 3) (2 * t)`.
  4. `h2_m2_add_five_mod9_impossible` (**Theorem T1-11**):
       For EVERY odd `m ≥ 7` with `m % 9 ∈ {1, 4, 5, 8}` (`3 ∥ m^2 + 5`) and `t ≥ 2`,
       `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`.
-/

namespace GoormaghtighH2OKCubic

open GoormaghtighH2RealQuad

/-! ## 1. Elementary Helpers & `𝒪_K` Nagell Descent -/

private theorem sq_lt_of_pos {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) : a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

private theorem parity_same_of_odd_D {D a b c : ℤ} (hD : D % 2 = 1)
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

/-- **Maximal-Order `𝒪_K` Nagell Descent + Dual-Number Sign Lock (with Invariant `P`)**:
    Given odd `D ≥ 3`, `N ≥ 1`, an `𝒪_K` norm-`+1` unit `T2^2 - D * W2^2 = 4` (`T2 ≥ 3`, `W2 ≥ 1`),
    and any positive solution `(U, V)` of `U^2 - D * V^2 = 4 * N` with `D ∣ U - 4 ∨ D ∣ U - 2 * T2`
    and `P U V`, descends to a minimal positive solution `(U₀, V₀)` satisfying:
    `U₀^2 ≤ N * (T2 + 2)`, `D ∣ U₀ - 4 ∨ D ∣ U₀ - 2 * T2`, and `P U₀ V₀`. -/
theorem ok_nagell_dual_number_descent {D N T2 W2 : ℤ} (hD : 3 ≤ D) (hD_odd : D % 2 = 1)
    (hN : 1 ≤ N) (hT2 : 3 ≤ T2) (hW2 : 1 ≤ W2) (hunit : T2 ^ 2 - D * W2 ^ 2 = 4)
    (P : ℤ → ℤ → Prop)
    (hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V')
    {U V : ℤ} (hU : 0 < U) (hnorm : U ^ 2 - D * V ^ 2 = 4 * N)
    (hcong : D ∣ U - 4 ∨ D ∣ U - 2 * T2) (hP : P U V) :
    ∃ U₀ V₀ : ℤ, 0 < U₀ ∧ U₀ ^ 2 - D * V₀ ^ 2 = 4 * N ∧
      U₀ ^ 2 ≤ N * (T2 + 2) ∧ (D ∣ U₀ - 4 ∨ D ∣ U₀ - 2 * T2) ∧ P U₀ V₀ := by
  have hT2W2 : (2 : ℤ) ∣ T2 - W2 := parity_same_of_odd_D (c := 1) hD_odd (by linarith)
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  suffices h : ∀ n : ℕ, ∀ U V : ℤ, U.toNat = n → 0 < U → U ^ 2 - D * V ^ 2 = 4 * N →
      (D ∣ U - 4 ∨ D ∣ U - 2 * T2) → P U V →
      ∃ U₀ V₀ : ℤ, 0 < U₀ ∧ U₀ ^ 2 - D * V₀ ^ 2 = 4 * N ∧
        U₀ ^ 2 ≤ N * (T2 + 2) ∧ (D ∣ U₀ - 4 ∨ D ∣ U₀ - 2 * T2) ∧ P U₀ V₀ from
    h U.toNat U V rfl hU hnorm hcong hP
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro U V hn hU hnorm hcong hP
    by_cases hbound : U ^ 2 ≤ N * (T2 + 2)
    · exact ⟨U, V, hU, hnorm, hbound, hcong, hP⟩
    · have hgt : N * (T2 + 2) < U ^ 2 := by omega
      set Va : ℤ := |V|
      have hVa_nn : 0 ≤ Va := abs_nonneg V
      have hnorm_Va : U ^ 2 - D * Va ^ 2 = 4 * N := by
        dsimp only [Va]; rw [sq_abs]; exact hnorm
      have hUVa : (2 : ℤ) ∣ U - Va := parity_same_of_odd_D hD_odd hnorm_Va
      have h2U' : (2 : ℤ) ∣ T2 * U - D * W2 * Va := by
        obtain ⟨a, ha⟩ := hT2W2
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * U + W2 * b - (D / 2) * W2 * Va, ?_⟩
        have hD_eq : D = 2 * (D / 2) + 1 := by omega
        linear_combination U * ha + W2 * hb - W2 * Va * hD_eq
      have h2V' : (2 : ℤ) ∣ T2 * Va - W2 * U := by
        obtain ⟨a, ha⟩ := hT2W2
        obtain ⟨b, hb⟩ := hUVa
        refine ⟨a * Va - W2 * b, ?_⟩
        linear_combination Va * ha - W2 * hb
      obtain ⟨U', hU'_eq⟩ := h2U'
      obtain ⟨V', hV'_eq⟩ := h2V'
      have h2U'_eq : 2 * U' = T2 * U - D * W2 * Va := hU'_eq.symm
      have h2V'_eq : 2 * V' = T2 * Va - W2 * U := hV'_eq.symm
      have hnorm' : U' ^ 2 - D * V' ^ 2 = 4 * N := by
        have h4 : 4 * (U' ^ 2 - D * V' ^ 2) = 4 * (4 * N) := by
          linear_combination
            (2 * U' + T2 * U - D * W2 * Va) * h2U'_eq -
            D * (2 * V' + T2 * Va - W2 * U) * h2V'_eq +
            (U ^ 2 - D * Va ^ 2) * hunit + 4 * hnorm_Va
        omega
      have hU'_pos : 0 < U' := by
        have hL_nn : 0 ≤ D * W2 * Va := mul_nonneg (mul_nonneg (by omega) (by omega)) hVa_nn
        have hR_pos : 0 < T2 * U := mul_pos (by omega) hU
        have hsq : (D * W2 * Va) ^ 2 < (T2 * U) ^ 2 := by
          have hid : (T2 * U) ^ 2 - (D * W2 * Va) ^ 2 = T2 ^ 2 * (4 * N) + 4 * D * Va ^ 2 := by
            linear_combination T2 ^ 2 * hnorm_Va + D * Va ^ 2 * hunit
          have h1 : 0 < T2 ^ 2 * (4 * N) := mul_pos (by positivity) (by omega)
          have h2 : 0 ≤ 4 * D * Va ^ 2 := mul_nonneg (by omega) (sq_nonneg Va)
          linarith
        have hlt := sq_lt_of_pos hL_nn hR_pos.le hsq
        omega
      have hU'_lt : U' < U := by
        have hL_nn : 0 ≤ (T2 - 2) * U := mul_nonneg (by omega) hU.le
        have hR_nn : 0 ≤ D * W2 * Va := mul_nonneg (mul_nonneg (by omega) (by omega)) hVa_nn
        have hsq : ((T2 - 2) * U) ^ 2 < (D * W2 * Va) ^ 2 := by
          have hid : (D * W2 * Va) ^ 2 - ((T2 - 2) * U) ^ 2 =
              4 * (T2 - 2) * (U ^ 2 - N * (T2 + 2)) := by
            linear_combination -(T2 ^ 2 - 4) * hnorm_Va - D * Va ^ 2 * hunit
          have hpos : 0 < 4 * (T2 - 2) * (U ^ 2 - N * (T2 + 2)) :=
            mul_pos (by omega) (by omega)
          linarith
        have hlt := sq_lt_of_pos hL_nn hR_nn hsq
        linarith
      have hcong' : D ∣ U' - 4 ∨ D ∣ U' - 2 * T2 := by
        rcases hcong with ⟨q, hq⟩ | ⟨q, hq⟩
        · right
          have h2d : D ∣ 2 * (U' - 2 * T2) :=
            ⟨T2 * q - W2 * Va, by linear_combination h2U'_eq + T2 * hq⟩
          exact hcopD2.dvd_of_dvd_mul_left h2d
        · left
          have h2d : D ∣ 2 * (U' - 4) :=
            ⟨T2 * q + 2 * W2 ^ 2 - W2 * Va, by linear_combination h2U'_eq + T2 * hq + 2 * hunit⟩
          exact hcopD2.dvd_of_dvd_mul_left h2d
      have hP' : P U' V' := hP_step U V U' V' h2U'_eq h2V'_eq hP
      exact ih U'.toNat (by omega) U' V' rfl hU'_pos hnorm' hcong' hP'

private theorem four_mul_pow_sub_four_dvd {y t : ℕ} (hy : 2 ≤ y) :
    ((y : ℤ) - 1) ∣ 4 * (y : ℤ) ^ t - 4 := by
  have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
    simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
  obtain ⟨q, hq⟩ := h1
  exact ⟨4 * q, by linear_combination 4 * hq⟩

/-! ## 2. Theorem T1-9: Cubic `𝒪_K` Small-Unit Annihilation (`T2 < (y - 1) / 2`) -/

private theorem sq_eq_four_mul_sq_sub_three_impossible {V W2 : ℤ} (hW2 : 1 ≤ W2) (hW2_ne : W2 ≠ 2)
    (h : V ^ 2 = 4 * W2 ^ 2 - 12) : False := by
  set Va : ℤ := |V|
  have hfac : (2 * W2 - Va) * (2 * W2 + Va) = 12 := by
    have : Va ^ 2 = 4 * W2 ^ 2 - 12 := by dsimp [Va]; rw [sq_abs]; exact h
    linear_combination -this
  have hVa_nn : 0 ≤ Va := abs_nonneg V
  by_cases hW1 : W2 = 1
  · subst hW1; have : 0 ≤ V ^ 2 := sq_nonneg V; omega
  · have hW3 : 3 ≤ W2 := by omega
    have hsum : 6 ≤ 2 * W2 + Va := by omega
    by_cases hle0 : 2 * W2 - Va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ 2 * W2 + Va); omega
    · by_cases hge3 : 3 ≤ 2 * W2 - Va
      · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ 2 * W2 + Va); linarith
      · have h12 : 2 * W2 - Va = 1 ∨ 2 * W2 - Va = 2 := by omega
        rcases h12 with h1 | h2
        · rw [h1, one_mul] at hfac; omega
        · rw [h2] at hfac; omega

/-- **Theorem T1-9 (Cubic `𝒪_K` Small-Unit Annihilation)**:
    For EVERY even `y ≥ 8` (`y ≠ m^2 + 5`) and `t ≥ 1`, if `T2^2 - (y - 1) * W2^2 = 4`
    admits a solution with `3 ≤ T2`, `2 * T2 < y - 1`, `1 ≤ W2`, and `W2 ≠ 2`,
    then `x^2 + x + 1 ≠ repunit y (2 * t)`. -/
theorem h2_ok_cubic_small_unit_impossible {x y t : ℕ} {T2 W2 : ℤ} (hy : 8 ≤ y) (heven : Even y)
    (ht : 1 ≤ t) (hnot_m5 : ∀ m : ℕ, y ≠ m ^ 2 + 5)
    (hT2 : 3 ≤ T2) (hT2_small : 2 * T2 < (y : ℤ) - 1) (hW2 : 1 ≤ W2) (hW2_ne2 : W2 ≠ 2)
    (hunit : T2 ^ 2 - ((y : ℤ) - 1) * W2 ^ 2 = 4)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  set D : ℤ := (y : ℤ) - 1
  set N : ℤ := 3 * (y : ℤ) + 1
  have hD7 : 7 ≤ D := by omega
  have hD_odd : D % 2 = 1 := by obtain ⟨k, rfl⟩ := heven; dsimp [D]; omega
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    dsimp [D, N]; linear_combination 4 * hpell
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := four_mul_pow_sub_four_dvd (by omega)
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, hcong₀, _⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd (by omega) hT2 hW2 hunit
      (fun _ _ => True) (fun _ _ _ _ _ _ _ => trivial)
      (by positivity) hnorm4 (Or.inl hcong) trivial
  have hN_eq : N = 3 * D + 4 := by dsimp [N, D]; ring
  -- Bound 1: `U₀ < 2 * D + 4`
  have hU₀_lt_2D4 : U₀ < 2 * D + 4 := by
    have h2T2 : 2 * (T2 + 2) ≤ D + 3 := by omega
    have h1 : 2 * U₀ ^ 2 ≤ (3 * D + 4) * (D + 3) := by
      calc 2 * U₀ ^ 2 ≤ 2 * (N * (T2 + 2)) := by linarith
        _ = (3 * D + 4) * (2 * (T2 + 2)) := by rw [hN_eq]; ring
        _ ≤ (3 * D + 4) * (D + 3) := mul_le_mul_of_nonneg_left h2T2 (by omega)
    have hdiff : 2 * (2 * D + 4) ^ 2 - (3 * D + 4) * (D + 3) = 5 * D ^ 2 + 19 * D + 20 := by ring
    have hpos : 0 < 5 * D ^ 2 + 19 * D + 20 := by positivity
    exact sq_lt_of_pos hU₀_pos.le (by omega) (by linarith)
  -- Bound 2: `U₀ < 2 * T2 + D`
  have hU₀_lt_2T2D : U₀ < 2 * T2 + D := by
    set a : ℤ := T2 - 3
    set b : ℤ := D - 7
    have ha : 0 ≤ a := by omega
    have hb : 0 ≤ b := by omega
    have hdiff : (2 * T2 + D) ^ 2 - (3 * D + 4) * (T2 + 2) =
        4 * a ^ 2 + a * b + 27 * a + b ^ 2 + 11 * b + 44 := by
      dsimp [a, b]; ring
    have hpos : 0 < 4 * a ^ 2 + a * b + 27 * a + b ^ 2 + 11 * b + 44 := by positivity
    rw [hN_eq] at hnag
    exact sq_lt_of_pos hU₀_pos.le (by omega) (by linarith)
  rcases hcong₀ with ⟨q, hq⟩ | ⟨q, hq⟩
  · have hq01 : q = 0 ∨ q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
        · omega
    rcases hq01 with rfl | rfl
    · have hU4 : U₀ = 4 := by omega
      rw [hU4] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by rw [hN_eq] at hnorm₀; linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · have hUD4 : U₀ = D + 4 := by omega
      rw [hUD4, hN_eq] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (D - 4) := by linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = D - 4 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
      have hy_eq : y = V₀.natAbs ^ 2 + 5 := by
        have hz : ((V₀.natAbs : ℤ) ^ 2) + 5 = (y : ℤ) := by
          rw [Int.natAbs_sq V₀]; dsimp [D] at hVsq; linarith
        exact_mod_cast hz.symm
      exact hnot_m5 V₀.natAbs hy_eq
  · have hq0 : q = 0 := by
      by_cases hq1 : 1 ≤ q
      · have : D ≤ D * q := by simpa using mul_le_mul_of_nonneg_left hq1 (by omega : 0 ≤ D)
        omega
      · by_cases hqn : q ≤ -1
        · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
        · omega
    have hU2T2 : U₀ = 2 * T2 := by rw [hq0] at hq; omega
    rw [hU2T2, hN_eq] at hnorm₀
    have hV_eq : D * V₀ ^ 2 = D * (4 * W2 ^ 2 - 12) := by
      linear_combination -hnorm₀ + 4 * hunit
    exact sq_eq_four_mul_sq_sub_three_impossible hW2 hW2_ne2
      (mul_left_cancel₀ (by omega : D ≠ 0) hV_eq)

/-! ## 3. Theorem T1-10: Complete Infinite Family Kill `y = m^2 - 3` (`m ≥ 5` Odd) -/

/-- **Theorem T1-10**: For EVERY odd `m ≥ 5` and `t ≥ 1`,
    `x^2 + x + 1 ≠ repunit (m^2 - 3) (2 * t)`. -/
theorem h2_m2_sub_three_impossible {x m t : ℕ} (hm : 5 ≤ m) (hodd : Odd m) (ht : 1 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 - 3) (2 * t)) : False := by
  set y := m ^ 2 - 3
  have hm2 : 25 ≤ m ^ 2 := by
    calc 25 = 5 * 5 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hy8 : 8 ≤ y := by omega
  have heven : Even y := by
    obtain ⟨j, rfl⟩ := hodd
    refine ⟨2 * j ^ 2 + 2 * j - 1, ?_⟩
    have hsq : (2 * j + 1) ^ 2 = 4 * j ^ 2 + 4 * j + 1 := by ring
    have hj1 : 1 ≤ j ^ 2 + j := by
      have h2j : 2 ≤ j := by omega
      have h4j : 4 ≤ j * j := Nat.mul_le_mul h2j h2j
      rw [sq]; omega
    dsimp [y]; rw [hsq]; omega
  have hnot_m5 : ∀ n : ℕ, y ≠ n ^ 2 + 5 := by
    intro n heq
    have hdiff : (m : ℤ) ^ 2 - (n : ℤ) ^ 2 = 8 := by
      have hm_eq : m ^ 2 = n ^ 2 + 8 := by dsimp [y] at heq; omega
      have hcast : ((m ^ 2 : ℕ) : ℤ) = ((n ^ 2 + 8 : ℕ) : ℤ) := by exact_mod_cast hm_eq
      push_cast at hcast; linarith
    have hfac : ((m : ℤ) - (n : ℤ)) * ((m : ℤ) + (n : ℤ)) = 8 := by linear_combination hdiff
    have hsum : 5 ≤ (m : ℤ) + (n : ℤ) := by omega
    by_cases hle0 : (m : ℤ) - (n : ℤ) ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + (n : ℤ)); omega
    · by_cases hge2 : 2 ≤ (m : ℤ) - (n : ℤ)
      · have := mul_le_mul_of_nonneg_right hge2 (by omega : 0 ≤ (m : ℤ) + (n : ℤ)); linarith
      · have h1 : (m : ℤ) - (n : ℤ) = 1 := by omega
        rw [h1, one_mul] at hfac; omega
  have hT2_small : 2 * (m : ℤ) < (y : ℤ) - 1 := by
    set k : ℤ := (m : ℤ) - 5
    have hk : 0 ≤ k := by omega
    have hDy : (y : ℤ) - 1 = (m : ℤ) ^ 2 - 4 := by dsimp [y]; zify [show 3 ≤ m ^ 2 by omega]; ring
    rw [hDy]
    have : (m : ℤ) ^ 2 - 4 - 2 * (m : ℤ) = k ^ 2 + 8 * k + 11 := by dsimp [k]; ring
    have : 0 < k ^ 2 + 8 * k + 11 := by positivity
    linarith
  have hunit : (m : ℤ) ^ 2 - ((y : ℤ) - 1) * 1 ^ 2 = 4 := by
    have hDy : (y : ℤ) - 1 = (m : ℤ) ^ 2 - 4 := by dsimp [y]; zify [show 3 ≤ m ^ 2 by omega]; ring
    rw [hDy]; ring
  exact h2_ok_cubic_small_unit_impossible hy8 heven ht hnot_m5 (by omega) hT2_small
    (by norm_num) (by norm_num) hunit hsol

/-! ## 4. Theorem T1-11: `y = m^2 + 5` (`m ≥ 7` Odd, `3 ∥ y`, All `t ≥ 2`) -/

/-- Multiplication in `(ZMod 18)[w]` where `w^2 = w + s` (representing `ℤ[(1 + √D)/2] / 18`). -/
def wMul18 (s : ZMod 18) (a b : ZMod 18 × ZMod 18) : ZMod 18 × ZMod 18 :=
  (a.1 * b.1 + a.2 * b.2 * s, a.1 * b.2 + a.2 * b.1 + a.2 * b.2)

def wConj18 (a : ZMod 18 × ZMod 18) : ZMod 18 × ZMod 18 :=
  (a.1 + a.2, -a.2)

def wPow18 (s : ZMod 18) (a : ZMod 18 × ZMod 18) : ℕ → ZMod 18 × ZMod 18
  | 0 => (1, 0)
  | n + 1 => wMul18 s (wPow18 s a n) a

def toW18 (U V : ℤ) : ZMod 18 × ZMod 18 :=
  ((((U - V) / 2 : ℤ) : ZMod 18), (V : ZMod 18))

def wU18 (a : ZMod 18 × ZMod 18) : ZMod 18 := 2 * a.1 + a.2

private theorem wMul18_assoc (s : ZMod 18) (a b c : ZMod 18 × ZMod 18) :
    wMul18 s (wMul18 s a b) c = wMul18 s a (wMul18 s b c) := by
  ext <;> dsimp [wMul18] <;> ring

private theorem wMul18_one_right (s : ZMod 18) (a : ZMod 18 × ZMod 18) :
    wMul18 s a (1, 0) = a := by
  ext <;> dsimp [wMul18] <;> ring

private theorem wConj18_mul (s : ZMod 18) (a b : ZMod 18 × ZMod 18) :
    wConj18 (wMul18 s a b) = wMul18 s (wConj18 a) (wConj18 b) := by
  ext <;> dsimp [wConj18, wMul18] <;> ring

private theorem wPow18_add (s : ZMod 18) (a : ZMod 18 × ZMod 18) (m : ℕ) :
    ∀ n : ℕ, wPow18 s a (m + n) = wMul18 s (wPow18 s a m) (wPow18 s a n)
  | 0 => by simp [wPow18, wMul18_one_right]
  | n + 1 => by rw [← Nat.add_assoc, wPow18, wPow18_add s a m n, wPow18, wMul18_assoc]

/-- Exact finite verification over all `m_r : Fin 72` with `m_r` odd and `m_r % 9 ∈ {1, 4, 5, 8}`:
    (1) `ε_2^{12} = (1, 0)` in `(ZMod 18)[w]`,
    (2) `ε_2 * conj(ε_2) = (1, 0)` in `(ZMod 18)[w]`,
    (3) Neither `α₀ * ε_2^k` nor `conj(α₀) * ε_2^k` EVER satisfies `wU18 = 0` for any `k < 12`. -/
private theorem m2_add_five_mod18_decide :
    ∀ mr : Fin 72,
      mr.val % 2 = 1 →
      (mr.val % 9 = 1 ∨ mr.val % 9 = 4 ∨ mr.val % 9 = 5 ∨ mr.val % 9 = 8) →
      let s : ZMod 18 := (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 18)
      let eps : ZMod 18 × ZMod 18 := ((((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 18), (mr.val : ZMod 18))
      let aPos : ZMod 18 × ZMod 18 := ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 18), (mr.val : ZMod 18))
      let aNeg : ZMod 18 × ZMod 18 := ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 18), (-(mr.val : ZMod 18)))
      wPow18 s eps 12 = (1, 0) ∧
      wMul18 s eps (wConj18 eps) = (1, 0) ∧
      (∀ k : Fin 12, wU18 (wMul18 s aPos (wPow18 s eps k.val)) ≠ 0) ∧
      (∀ k : Fin 12, wU18 (wMul18 s aNeg (wPow18 s eps k.val)) ≠ 0) := by
  decide

private theorem toW18_step_mul {m : ℕ} (hodd : Odd m) {U V U' V' : ℤ}
    (hUV : (2 : ℤ) ∣ U - V)
    (hU' : 2 * U' = ((m : ℤ) ^ 2 + 2) * U - ((m : ℤ) ^ 2 + 4) * (m : ℤ) * V)
    (hV' : 2 * V' = ((m : ℤ) ^ 2 + 2) * V - (m : ℤ) * U) :
    let s : ZMod 18 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 18)
    let eps : ZMod 18 × ZMod 18 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 18), (m : ZMod 18))
    toW18 U' V' = wMul18 s (toW18 U V) (wConj18 eps) := by
  intro s eps
  obtain ⟨j, hj⟩ := hodd
  have hs_z : (4 : ℤ) * (((m ^ 2 + 3) / 4 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 3 := by
    have : 4 ∣ m ^ 2 + 3 := ⟨j ^ 2 + j + 1, by rw [hj]; ring⟩
    exact_mod_cast Nat.mul_div_cancel' this
  have he_z : (2 : ℤ) * (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 2 - (m : ℤ) := by
    have hle : m ≤ m ^ 2 + 2 := by
      have : m ≤ m * m := Nat.le_mul_self m
      rw [sq]; omega
    have h2 : 2 ∣ m ^ 2 + 2 - m := ⟨2 * j ^ 2 + j + 1, by
      rw [hj]
      have hsq : (2 * j + 1) ^ 2 + 2 = 4 * j ^ 2 + 4 * j + 3 := by ring
      omega⟩
    have hnat := Nat.mul_div_cancel' h2
    have hz : ((2 * ((m ^ 2 + 2 - m) / 2) : ℕ) : ℤ) = ((m ^ 2 + 2 - m : ℕ) : ℤ) := by exact_mod_cast hnat
    rw [Nat.cast_mul, Nat.cast_ofNat] at hz
    rw [hz]; zify [hle]
  obtain ⟨a, ha⟩ := hUV
  have hUV_eq : U = 2 * a + V := by linarith
  have ha_div : (U - V) / 2 = a := by omega
  set sN : ℤ := (((m ^ 2 + 3) / 4 : ℕ) : ℤ)
  set eN : ℤ := (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ)
  have hV'_exact : V' = a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ)) := by
    have h2 : 2 * V' = 2 * (a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ))) := by
      linear_combination hV' - (m : ℤ) * hUV_eq - V * he_z
    omega
  have hU'V'_exact : (U' - V') / 2 = a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN := by
    have h2 : 2 * (U' - V') = 4 * (a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN) := by
      linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUV_eq -
        2 * a * he_z + (m : ℤ) * V * hs_z
    omega
  ext
  · dsimp only [toW18, wMul18, wConj18, s, eps]
    rw [ha_div, hU'V'_exact]
    simp only [sN, eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]
  · dsimp only [toW18, wMul18, wConj18, s, eps]
    rw [ha_div, hV'_exact]
    simp only [eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]

private theorem toW18_neg_snd {U V : ℤ} (hUV : (2 : ℤ) ∣ U - V) :
    toW18 U (-V) = wConj18 (toW18 U V) := by
  obtain ⟨a, ha⟩ := hUV
  have h1 : (U - V) / 2 = a := by omega
  have h2 : (U - (-V)) / 2 = a + V := by omega
  ext <;> dsimp [toW18, wConj18] <;> [rw [h1, h2]; skip] <;> push_cast <;> ring

private theorem m_mod72_congr (m : ℕ) (hodd : Odd m) :
    let mr : Fin 72 := ⟨m % 72, Nat.mod_lt m (by norm_num)⟩
    ((((m ^ 2 + 3) / 4 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 18)) ∧
    ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 18)) ∧
    ((((m ^ 2 + 8 - m) / 2 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 18)) ∧
    ((((m ^ 2 + 8 + m) / 2 : ℕ) : ZMod 18) = (((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 18)) ∧
    ((m : ZMod 18) = (mr.val : ZMod 18)) := by
  intro mr
  set q := m / 72
  have hmq : m = 72 * q + mr.val := (Nat.div_add_mod m 72).symm
  have hmr_le2 : mr.val ≤ mr.val ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self mr.val; omega
  have hmr_le8 : mr.val ≤ mr.val ^ 2 + 8 := by omega
  have hm_le2 : m ≤ m ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self m; omega
  have hm_le8 : m ≤ m ^ 2 + 8 := by omega
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have hdiv : (m ^ 2 + 3) / 4 = (mr.val ^ 2 + 3) / 4 + 18 * (72 * q ^ 2 + 2 * q * mr.val) := by
      have : m ^ 2 + 3 = (mr.val ^ 2 + 3) + 4 * (18 * (72 * q ^ 2 + 2 * q * mr.val)) := by
        rw [hmq]; ring
      rw [this, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · have hdiv : (m ^ 2 + 2 - m) / 2 =
        (mr.val ^ 2 + 2 - mr.val) / 2 + 18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 2 - m = (mr.val ^ 2 + 2 - mr.val) + 2 * (18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le2, hmr_le2, show 2 * q ≤ 144 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · have hdiv : (m ^ 2 + 8 - m) / 2 =
        (mr.val ^ 2 + 8 - mr.val) / 2 + 18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 8 - m = (mr.val ^ 2 + 8 - mr.val) + 2 * (18 * (144 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le8, hmr_le8, show 2 * q ≤ 144 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · have hdiv : (m ^ 2 + 8 + m) / 2 =
        (mr.val ^ 2 + 8 + mr.val) / 2 + 18 * (144 * q ^ 2 + 4 * q * mr.val + 2 * q) := by
      have h1 : m ^ 2 + 8 + m = (mr.val ^ 2 + 8 + mr.val) + 2 * (18 * (144 * q ^ 2 + 4 * q * mr.val + 2 * q)) := by
        rw [hmq]; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast
    have h18 : (18 : ZMod 18) = 0 := by decide
    rw [h18]; ring
  · rw [hmq]; push_cast
    have h72 : (72 : ZMod 18) = 0 := by decide
    rw [h72]; ring

/-- **Theorem T1-11**: For EVERY odd `m ≥ 7` with `m % 9 ∈ {1, 4, 5, 8}` (`3 ∥ m^2 + 5`)
    and `t ≥ 2`, `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_mod9_impossible {x m t : ℕ} (hm : 7 ≤ m) (hodd : Odd m)
    (hm9 : m % 9 = 1 ∨ m % 9 = 4 ∨ m % 9 = 5 ∨ m % 9 = 8) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  set y := m ^ 2 + 5
  have hm2 : 49 ≤ m ^ 2 := by
    calc 49 = 7 * 7 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hm2_z : (49 : ℤ) ≤ (m : ℤ) ^ 2 := by exact_mod_cast hm2
  set D : ℤ := (m : ℤ) ^ 2 + 4
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 16
  set T2 : ℤ := (m : ℤ) ^ 2 + 2
  set W2 : ℤ := (m : ℤ)
  have hD53 : 53 ≤ D := by dsimp [D]; linarith [hm2_z]
  have hN1 : 1 ≤ N := by dsimp [N]; linarith [hm2_z]
  have hT2_3 : 3 ≤ T2 := by dsimp [T2]; linarith [hm2_z]
  have hD_odd : D % 2 = 1 := by
    obtain ⟨j, rfl⟩ := hodd; dsimp [D]; push_cast
    rw [show (2 * (j : ℤ) + 1) ^ 2 + 4 = 2 * (2 * (j : ℤ) ^ 2 + 2 * (j : ℤ) + 2) + 1 by ring]
    omega
  have hunit : T2 ^ 2 - D * W2 ^ 2 = 4 := by dsimp [T2, D, W2]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    have hy_z : (y : ℤ) = (m : ℤ) ^ 2 + 5 := by dsimp [y]
    dsimp [D, N]; linear_combination 4 * hpell + (4 * (2 * (x : ℤ) + 1) ^ 2 + 12) * hy_z
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
    rw [← hDy]; exact four_mul_pow_sub_four_dvd (by omega)
  set mr : Fin 72 := ⟨m % 72, Nat.mod_lt m (by norm_num)⟩
  have hmr_odd : mr.val % 2 = 1 := by obtain ⟨j, rfl⟩ := hodd; dsimp [mr]; omega
  have hmr_9 : mr.val % 9 = 1 ∨ mr.val % 9 = 4 ∨ mr.val % 9 = 5 ∨ mr.val % 9 = 8 := by
    dsimp [mr]; omega
  have ⟨hs_eq, he_eq, hap_eq, han_eq, hm_eq⟩ := m_mod72_congr m hodd
  have ⟨hpow12, hinv_eps, hno_pos, hno_neg⟩ :=
    m2_add_five_mod18_decide mr hmr_odd hmr_9
  set s : ZMod 18 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 18)
  set eps : ZMod 18 × ZMod 18 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 18), (m : ZMod 18))
  have hpow12' : wPow18 s eps 12 = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hpow12
  have hinv_eps' : wMul18 s eps (wConj18 eps) = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hinv_eps
  have hinv_eps_l : wMul18 s (wConj18 eps) eps = (1, 0) := by
    have : wMul18 s (wConj18 eps) eps = wMul18 s eps (wConj18 eps) := by
      ext <;> dsimp [wMul18] <;> ring
    rw [this, hinv_eps']
  -- Invariant `P U V`: `(2 ∣ U - V)` and `∃ k < 12`, `toW18 U V * eps^k` or `toW18 U (-V) * eps^k` has `wU18 = 0`.
  let P : ℤ → ℤ → Prop := fun U V =>
    (2 : ℤ) ∣ U - V ∧
    ∃ k : Fin 12,
      wU18 (wMul18 s (toW18 U V) (wPow18 s eps k.val)) = 0 ∨
      wU18 (wMul18 s (toW18 U (-V)) (wPow18 s eps k.val)) = 0
  have hP_init : P (4 * (y : ℤ) ^ t) (2 * (2 * (x : ℤ) + 1)) := by
    refine ⟨⟨2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1), by ring⟩, ⟨0, by omega⟩, Or.inl ?_⟩
    rw [wPow18, wMul18_one_right]
    have hdiv : (4 * (y : ℤ) ^ t - 2 * (2 * (x : ℤ) + 1)) / 2 = 2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1) := by
      omega
    dsimp [wU18, toW18]; rw [hdiv]; push_cast
    have h3y : 3 ∣ y := by
      dsimp [y]
      have hsq : m ^ 2 % 3 = 1 := by
        have hm3 : m % 3 = 1 ∨ m % 3 = 2 := by omega
        rcases hm3 with h1 | h2
        · have : m = 3 * (m / 3) + 1 := by omega
          rw [this]; ring_nf; omega
        · have : m = 3 * (m / 3) + 2 := by omega
          rw [this]; ring_nf; omega
      omega
    have h18_dvd : (18 : ℤ) ∣ 4 * (y : ℤ) ^ t := by
      obtain ⟨q, hq⟩ := h3y
      have h9 : (9 : ℤ) ∣ (y : ℤ) ^ t := by
        have h9_y2 : (9 : ℤ) ∣ (y : ℤ) ^ 2 := ⟨(q : ℤ) ^ 2, by rw [hq]; push_cast; ring⟩
        exact dvd_trans h9_y2 (pow_dvd_pow (y : ℤ) ht)
      obtain ⟨r, hr⟩ := h9
      exact ⟨2 * r, by linear_combination 4 * hr⟩
    have h0 : ((4 * (y : ℤ) ^ t : ℤ) : ZMod 18) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ 18).mpr h18_dvd
    push_cast at h0
    linear_combination h0
  have hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V' := by
    intro U V U' V' hU' hV' ⟨hUV, k, hk⟩
    have hUVa : (2 : ℤ) ∣ U - |V| := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]; obtain ⟨a, ha⟩ := hUV; exact ⟨a + V, by linarith⟩
    have hstep_w : toW18 U' V' = wMul18 s (toW18 U |V|) (wConj18 eps) :=
      toW18_step_mul hodd hUVa hU' hV'
    have hU'V' : (2 : ℤ) ∣ U' - V' := by
      obtain ⟨a, ha⟩ := hUVa
      obtain ⟨j, hj⟩ := hodd
      have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
      have hUVa_eq : U = 2 * a + |V| := by linarith
      dsimp [T2, D, W2] at hU' hV'
      refine ⟨a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
          |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1), ?_⟩
      have h4 : 2 * (U' - V') =
          4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
            |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)) := by
        linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUVa_eq +
          (by rw [hm_z]; ring :
            ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * (2 * a + |V|) -
            ((m : ℤ) ^ 2 + 4) * (m : ℤ) * |V| - ((m : ℤ) ^ 2 + 2) * |V| =
            4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
              |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)))
      omega
    have hk_abs :
        wU18 (wMul18 s (toW18 U |V|) (wPow18 s eps k.val)) = 0 ∨
        wU18 (wMul18 s (toW18 U (-|V|)) (wPow18 s eps k.val)) = 0 := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt, neg_neg]; exact hk.symm
    refine ⟨hU'V', ?_⟩
    rcases hk_abs with hpos_k | hneg_k
    · refine ⟨⟨(k.val + 1) % 12, Nat.mod_lt _ (by norm_num)⟩, Or.inl ?_⟩
      have hpow_shift : wMul18 s (wConj18 eps) (wPow18 s eps ((k.val + 1) % 12)) = wPow18 s eps k.val := by
        by_cases hk11 : k.val = 11
        · rw [hk11, show (11 + 1) % 12 = 0 by decide, wPow18, wMul18_one_right]
          have h1 : wPow18 s eps 1 = eps := by
            rw [wPow18, wPow18]; ext <;> dsimp [wMul18] <;> ring
          have h12 : wPow18 s eps 12 = wMul18 s eps (wPow18 s eps 11) := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow18_add, h1]
          calc wConj18 eps = wMul18 s (wConj18 eps) (1, 0) := (wMul18_one_right s _).symm
            _ = wMul18 s (wConj18 eps) (wMul18 s eps (wPow18 s eps 11)) := by rw [← hpow12', h12]
            _ = wMul18 s (wMul18 s (wConj18 eps) eps) (wPow18 s eps 11) := (wMul18_assoc s _ _ _).symm
            _ = wPow18 s eps 11 := by rw [hinv_eps_l]; ext <;> dsimp [wMul18] <;> ring
        · have hmod : (k.val + 1) % 12 = k.val + 1 := Nat.mod_eq_of_lt (by omega)
          rw [hmod, show k.val + 1 = 1 + k.val by omega, wPow18_add]
          have h1 : wPow18 s eps 1 = eps := by ext <;> dsimp [wPow18, wMul18] <;> ring
          rw [h1, ← wMul18_assoc, hinv_eps_l]
          ext <;> dsimp [wMul18] <;> ring
      rw [hstep_w, wMul18_assoc, hpow_shift]
      exact hpos_k
    · refine ⟨⟨(k.val + 11) % 12, Nat.mod_lt _ (by norm_num)⟩, Or.inr ?_⟩
      have hconj_step : toW18 U' (-V') = wMul18 s (toW18 U (-|V|)) eps := by
        rw [toW18_neg_snd hU'V', hstep_w, wConj18_mul, ← toW18_neg_snd hUVa]
        have hcc : wConj18 (wConj18 eps) = eps := by ext <;> dsimp [wConj18] <;> ring
        rw [hcc]
      have hpow_shift : wMul18 s eps (wPow18 s eps ((k.val + 11) % 12)) = wPow18 s eps k.val := by
        by_cases hk0 : k.val = 0
        · rw [hk0, show (0 + 11) % 12 = 11 by decide, wPow18]
          have h1 : wPow18 s eps 1 = eps := by
            rw [wPow18, wPow18]; ext <;> dsimp [wMul18] <;> ring
          have h12 : wMul18 s eps (wPow18 s eps 11) = wPow18 s eps 12 := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow18_add, h1]
          rw [h12, hpow12']
        · have hmod : (k.val + 11) % 12 = k.val - 1 := by omega
          rw [hmod]
          have h1 : wPow18 s eps 1 = eps := by
            rw [wPow18, wPow18]; ext <;> dsimp [wMul18] <;> ring
          calc wMul18 s eps (wPow18 s eps (k.val - 1))
              = wMul18 s (wPow18 s eps 1) (wPow18 s eps (k.val - 1)) := by rw [h1]
            _ = wPow18 s eps (1 + (k.val - 1)) := (wPow18_add s eps 1 (k.val - 1)).symm
            _ = wPow18 s eps k.val := by rw [show 1 + (k.val - 1) = k.val by omega]
      rw [hconj_step, wMul18_assoc, hpow_shift]
      exact hneg_k
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, hcong₀, hP₀⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd hN1
      hT2_3 (by dsimp [W2]; omega) hunit P hP_step
      (by positivity) hnorm4 (Or.inl hcong) hP_init
  have hpm : D ∣ U₀ - 4 ∨ D ∣ U₀ + 4 := by
    rcases hcong₀ with h | ⟨q, hq⟩
    · exact Or.inl h
    · right; refine ⟨q + 2, ?_⟩; dsimp [T2, D] at hq ⊢; linarith
  have hU₀_lt : U₀ < 2 * D - 4 := by
    set k : ℤ := (m : ℤ) - 5
    have hk : 0 ≤ k := by omega
    have hdiff : (2 * D - 4) ^ 2 - N * (T2 + 2) =
        k ^ 4 + 20 * k ^ 3 + 138 * k ^ 2 + 380 * k + 277 := by
      dsimp [k, D, N, T2]; ring
    have hpos : 0 < k ^ 4 + 20 * k ^ 3 + 138 * k ^ 2 + 380 * k + 277 := by positivity
    exact sq_lt_of_pos hU₀_pos.le (by omega) (by linarith)
  have hU₀V₀ : U₀ = (m : ℤ) ^ 2 + 8 ∧ (V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ)) := by
    rcases hpm with ⟨q, hq⟩ | ⟨q, hq⟩
    · have hq01 : q = 0 ∨ q = 1 := by
        by_cases hq2 : 2 ≤ q
        · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
        · by_cases hqn : q ≤ -1
          · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
          · omega
      rcases hq01 with rfl | rfl
      · have hU4 : U₀ = 4 := by omega
        rw [hU4] at hnorm₀
        have hV_neg : D * V₀ ^ 2 = -12 * D := by dsimp [D, N] at hnorm₀ ⊢; linarith
        have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by dsimp [D]; omega) (sq_nonneg V₀)
        omega
      · have hUD4 : U₀ = (m : ℤ) ^ 2 + 8 := by dsimp [D] at hq ⊢; linarith
        rw [hUD4] at hnorm₀
        have hV_eq : D * V₀ ^ 2 = D * (m : ℤ) ^ 2 := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
        have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 := mul_left_cancel₀ (by dsimp [D]; omega) hV_eq
        have hVm : V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ) := by
          have : (V₀ - (m : ℤ)) * (V₀ + (m : ℤ)) = 0 := by linear_combination hVsq
          rcases mul_eq_zero.mp this with h1 | h2 <;> [left; right] <;> linarith
        exact ⟨hUD4, hVm⟩
    · exfalso
      have hq1 : q = 1 := by
        by_cases hq2 : 2 ≤ q
        · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
        · by_cases hq0 : q ≤ 0
          · have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
          · omega
      have hUDm4 : U₀ = (m : ℤ) ^ 2 := by rw [hq1] at hq; dsimp [D] at hq; linarith
      rw [hUDm4] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * ((m : ℤ) ^ 2 - 16) := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 - 16 := mul_left_cancel₀ (by dsimp [D]; omega) hV_eq
      set Va : ℤ := |V₀|
      have hfac : ((m : ℤ) - Va) * ((m : ℤ) + Va) = 16 := by
        have : Va ^ 2 = (m : ℤ) ^ 2 - 16 := by dsimp [Va]; rw [sq_abs]; exact hVsq
        linear_combination -this
      have hsum : 7 ≤ (m : ℤ) + Va := by have := abs_nonneg V₀; omega
      by_cases hle0 : (m : ℤ) - Va ≤ 0
      · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + Va); omega
      · by_cases hge3 : 3 ≤ (m : ℤ) - Va
        · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ (m : ℤ) + Va); linarith
        · have h12 : (m : ℤ) - Va = 1 ∨ (m : ℤ) - Va = 2 := by omega
          rcases h12 with h1 | h2
          · rw [h1, one_mul] at hfac; omega
          · rw [h2] at hfac; omega
  obtain ⟨hU₀_eq, hV₀_eq⟩ := hU₀V₀
  obtain ⟨_, k, hk⟩ := hP₀
  have htoW_pos : toW18 ((m : ℤ) ^ 2 + 8) (m : ℤ) =
      ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 18), (mr.val : ZMod 18)) := by
    have hle : m ≤ m ^ 2 + 8 := by rw [sq]; have := Nat.le_mul_self m; omega
    have hdiv : (((m : ℤ) ^ 2 + 8 - (m : ℤ)) / 2) = (((m ^ 2 + 8 - m) / 2 : ℕ) : ℤ) := by
      have hsub : (m : ℤ) ^ 2 + 8 - (m : ℤ) = ((m ^ 2 + 8 - m : ℕ) : ℤ) := by
        zify [hle]
      rw [hsub]; exact_mod_cast (rfl : ((m ^ 2 + 8 - m) / 2 : ℕ) = (m ^ 2 + 8 - m) / 2)
    ext <;> dsimp [toW18]
    · rw [hdiv]; push_cast; exact hap_eq
    · exact hm_eq
  have htoW_neg : toW18 ((m : ℤ) ^ 2 + 8) (-(m : ℤ)) =
      ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 18), -(mr.val : ZMod 18)) := by
    have hdiv : (((m : ℤ) ^ 2 + 8 - (-(m : ℤ))) / 2) = (((m ^ 2 + 8 + m) / 2 : ℕ) : ℤ) := by
      have hadd : (m : ℤ) ^ 2 + 8 - (-(m : ℤ)) = ((m ^ 2 + 8 + m : ℕ) : ℤ) := by push_cast; ring
      rw [hadd]; exact_mod_cast (rfl : ((m ^ 2 + 8 + m) / 2 : ℕ) = (m ^ 2 + 8 + m) / 2)
    ext <;> dsimp [toW18]
    · rw [hdiv]; push_cast; exact han_eq
    · push_cast; rw [hm_eq]
  rw [hU₀_eq] at hk
  have hne_pos : wU18 (wMul18 s (toW18 ((m : ℤ) ^ 2 + 8) (m : ℤ)) (wPow18 s eps k.val)) ≠ 0 := by
    rw [htoW_pos, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_pos k
  have hne_neg : wU18 (wMul18 s (toW18 ((m : ℤ) ^ 2 + 8) (-(m : ℤ))) (wPow18 s eps k.val)) ≠ 0 := by
    rw [htoW_neg, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_neg k
  rcases hV₀_eq with rfl | rfl
  · rcases hk with h1 | h2
    · exact hne_pos h1
    · exact hne_neg h2
  · rw [neg_neg] at hk
    rcases hk with h1 | h2
    · exact hne_neg h1
    · exact hne_pos h2


end GoormaghtighH2OKCubic

-- === TARGET: h2_m2_add_five_complete.lean ===

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Moonshot 1: Complete Closure of `y = m^2 + 5` (All Odd `m ≥ 7`, All `t ≥ 2`)

Zero `sorry`, zero `nlinarith`, standard axioms only.

Closes 100% of the `y = m^2 + 5` family (`m ≥ 7` odd, `t ≥ 2`), completing the unconditional
closure of all Richaud–Degert bases `y - 1 = m^2 + r` (`r ∣ 4m`):
  1. `h2_m2_add_five_mod8_17_impossible`:
       For EVERY odd `m ≥ 7` with `m % 8 = 1 ∨ m % 8 = 7` and `t ≥ 2`,
       killed via `(ZMod 16)[w]` period-12 even-`k` invariant (`decide` over `Fin 64`).
  2. `h2_m2_add_five_mod8_35_impossible`:
       For EVERY odd `m ≥ 7` with `m % 8 = 3 ∨ m % 8 = 5` and `t ≥ 2`,
       killed via Lucas recurrence collapse `y ∣ L_{2n} = L_n^2 + 2` (with `n` odd),
       contradicting `(y / 2) % 8 = 7` via `legendreSym.at_neg_two`.
  3. `h2_m2_add_five_complete`:
       Unconditional closure for ALL odd `m ≥ 7` and ALL `t ≥ 2`.
-/

namespace GoormaghtighH2M2AddFiveComplete

open GoormaghtighH2RealQuad
open GoormaghtighH2OKCubic

private theorem sq_lt_of_pos_local {a b : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (h : a ^ 2 < b ^ 2) :
    a < b := by
  by_contra hge
  have hle : b ≤ a := by omega
  have hsq : b ^ 2 ≤ a ^ 2 := by
    rw [sq, sq]; exact mul_le_mul hle hle hb ha
  omega

/-! ## 1. Mod-16 `(ZMod 16)[w]` Engine for `m % 8 ∈ {1, 7}` -/

def wMul16 (s : ZMod 16) (a b : ZMod 16 × ZMod 16) : ZMod 16 × ZMod 16 :=
  (a.1 * b.1 + a.2 * b.2 * s, a.1 * b.2 + a.2 * b.1 + a.2 * b.2)

def wConj16 (a : ZMod 16 × ZMod 16) : ZMod 16 × ZMod 16 :=
  (a.1 + a.2, -a.2)

def wPow16 (s : ZMod 16) (a : ZMod 16 × ZMod 16) : ℕ → ZMod 16 × ZMod 16
  | 0 => (1, 0)
  | n + 1 => wMul16 s (wPow16 s a n) a

def toW16 (U V : ℤ) : ZMod 16 × ZMod 16 :=
  ((((U - V) / 2 : ℤ) : ZMod 16), (V : ZMod 16))

def wU16 (a : ZMod 16 × ZMod 16) : ZMod 16 := 2 * a.1 + a.2

private theorem wMul16_assoc (s : ZMod 16) (a b c : ZMod 16 × ZMod 16) :
    wMul16 s (wMul16 s a b) c = wMul16 s a (wMul16 s b c) := by
  ext <;> dsimp [wMul16] <;> ring

private theorem wMul16_one_right (s : ZMod 16) (a : ZMod 16 × ZMod 16) :
    wMul16 s a (1, 0) = a := by
  ext <;> dsimp [wMul16] <;> ring

private theorem wConj16_mul (s : ZMod 16) (a b : ZMod 16 × ZMod 16) :
    wConj16 (wMul16 s a b) = wMul16 s (wConj16 a) (wConj16 b) := by
  ext <;> dsimp [wConj16, wMul16] <;> ring

private theorem wPow16_add (s : ZMod 16) (a : ZMod 16 × ZMod 16) (m : ℕ) :
    ∀ n : ℕ, wPow16 s a (m + n) = wMul16 s (wPow16 s a m) (wPow16 s a n)
  | 0 => by simp [wPow16, wMul16_one_right]
  | n + 1 => by rw [← Nat.add_assoc, wPow16, wPow16_add s a m n, wPow16, wMul16_assoc]

/-- Exact finite verification over all `mr : Fin 64` with `mr % 8 ∈ {1, 7}`:
    (1) `ε_2^{12} = (1, 0)` in `(ZMod 16)[w]`,
    (2) `ε_2 * conj(ε_2) = (1, 0)` in `(ZMod 16)[w]`,
    (3) For every EVEN `k < 12`, neither `aPos * ε_2^k` nor `aNeg * ε_2^k` has `wU16 = 0`. -/
private theorem m2_add_five_mod16_decide :
    ∀ mr : Fin 64,
      (mr.val % 8 = 1 ∨ mr.val % 8 = 7) →
      let s : ZMod 16 := (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 16)
      let eps : ZMod 16 × ZMod 16 := ((((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 16), (mr.val : ZMod 16))
      let aPos : ZMod 16 × ZMod 16 := ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 16), (mr.val : ZMod 16))
      let aNeg : ZMod 16 × ZMod 16 := ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 16), (-(mr.val : ZMod 16)))
      wPow16 s eps 12 = (1, 0) ∧
      wMul16 s eps (wConj16 eps) = (1, 0) ∧
      (∀ k : Fin 12, k.val % 2 = 0 → wU16 (wMul16 s aPos (wPow16 s eps k.val)) ≠ 0) ∧
      (∀ k : Fin 12, k.val % 2 = 0 → wU16 (wMul16 s aNeg (wPow16 s eps k.val)) ≠ 0) := by
  decide

private theorem toW16_step_mul {m : ℕ} (hodd : Odd m) {U V U' V' : ℤ}
    (hUV : (2 : ℤ) ∣ U - V)
    (hU' : 2 * U' = ((m : ℤ) ^ 2 + 2) * U - ((m : ℤ) ^ 2 + 4) * (m : ℤ) * V)
    (hV' : 2 * V' = ((m : ℤ) ^ 2 + 2) * V - (m : ℤ) * U) :
    let s : ZMod 16 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 16)
    let eps : ZMod 16 × ZMod 16 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 16), (m : ZMod 16))
    toW16 U' V' = wMul16 s (toW16 U V) (wConj16 eps) := by
  intro s eps
  obtain ⟨j, hj⟩ := hodd
  have hs_z : (4 : ℤ) * (((m ^ 2 + 3) / 4 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 3 := by
    have : 4 ∣ m ^ 2 + 3 := ⟨j ^ 2 + j + 1, by rw [hj]; ring⟩
    exact_mod_cast Nat.mul_div_cancel' this
  have he_z : (2 : ℤ) * (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ) = (m : ℤ) ^ 2 + 2 - (m : ℤ) := by
    have hle : m ≤ m ^ 2 + 2 := by
      have : m ≤ m * m := Nat.le_mul_self m
      rw [sq]; omega
    have h2 : 2 ∣ m ^ 2 + 2 - m := ⟨2 * j ^ 2 + j + 1, by
      rw [hj]
      have hsq : (2 * j + 1) ^ 2 + 2 = 4 * j ^ 2 + 4 * j + 3 := by ring
      omega⟩
    have hnat := Nat.mul_div_cancel' h2
    have hz : ((2 * ((m ^ 2 + 2 - m) / 2) : ℕ) : ℤ) = ((m ^ 2 + 2 - m : ℕ) : ℤ) := by exact_mod_cast hnat
    rw [Nat.cast_mul, Nat.cast_ofNat] at hz
    rw [hz]; zify [hle]
  obtain ⟨a, ha⟩ := hUV
  have hUV_eq : U = 2 * a + V := by linarith
  have ha_div : (U - V) / 2 = a := by omega
  set sN : ℤ := (((m ^ 2 + 3) / 4 : ℕ) : ℤ)
  set eN : ℤ := (((m ^ 2 + 2 - m) / 2 : ℕ) : ℤ)
  have hV'_exact : V' = a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ)) := by
    have h2 : 2 * V' = 2 * (a * (-(m : ℤ)) + V * (eN + (m : ℤ)) + V * (-(m : ℤ))) := by
      linear_combination hV' - (m : ℤ) * hUV_eq - V * he_z
    omega
  have hU'V'_exact : (U' - V') / 2 = a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN := by
    have h2 : 2 * (U' - V') = 4 * (a * (eN + (m : ℤ)) + V * (-(m : ℤ)) * sN) := by
      linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUV_eq -
        2 * a * he_z + (m : ℤ) * V * hs_z
    omega
  ext
  · dsimp only [toW16, wMul16, wConj16, s, eps]
    rw [ha_div, hU'V'_exact]
    simp only [sN, eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]
  · dsimp only [toW16, wMul16, wConj16, s, eps]
    rw [ha_div, hV'_exact]
    simp only [eN, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_natCast]

private theorem toW16_neg_snd {U V : ℤ} (hUV : (2 : ℤ) ∣ U - V) :
    toW16 U (-V) = wConj16 (toW16 U V) := by
  obtain ⟨a, ha⟩ := hUV
  have h1 : (U - V) / 2 = a := by omega
  have h2 : (U - (-V)) / 2 = a + V := by omega
  ext <;> dsimp [toW16, wConj16] <;> [rw [h1, h2]; skip] <;> push_cast <;> ring

private theorem m_mod64_congr (m : ℕ) :
    let mr : Fin 64 := ⟨m % 64, Nat.mod_lt m (by norm_num)⟩
    ((((m ^ 2 + 3) / 4 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 3) / 4 : ℕ) : ZMod 16)) ∧
    ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 2 - mr.val) / 2 : ℕ) : ZMod 16)) ∧
    ((((m ^ 2 + 8 - m) / 2 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 16)) ∧
    ((((m ^ 2 + 8 + m) / 2 : ℕ) : ZMod 16) = (((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 16)) ∧
    ((m : ZMod 16) = (mr.val : ZMod 16)) := by
  intro mr
  set q := m / 64
  have hmq : m = 64 * q + mr.val := (Nat.div_add_mod m 64).symm
  have hmr_le2 : mr.val ≤ mr.val ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self mr.val; omega
  have hmr_le8 : mr.val ≤ mr.val ^ 2 + 8 := by omega
  have hm_le2 : m ≤ m ^ 2 + 2 := by rw [sq]; have := Nat.le_mul_self m; omega
  have hm_le8 : m ≤ m ^ 2 + 8 := by omega
  have h16 : (16 : ZMod 16) = 0 := by decide
  have h64 : (64 : ZMod 16) = 0 := by decide
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · have hdiv : (m ^ 2 + 3) / 4 = (mr.val ^ 2 + 3) / 4 + 16 * (64 * q ^ 2 + 2 * q * mr.val) := by
      have : m ^ 2 + 3 = (mr.val ^ 2 + 3) + 4 * (16 * (64 * q ^ 2 + 2 * q * mr.val)) := by
        rw [hmq]; ring
      rw [this, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · have hdiv : (m ^ 2 + 2 - m) / 2 =
        (mr.val ^ 2 + 2 - mr.val) / 2 + 16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 2 - m = (mr.val ^ 2 + 2 - mr.val) + 2 * (16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le2, hmr_le2, show 2 * q ≤ 128 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · have hdiv : (m ^ 2 + 8 - m) / 2 =
        (mr.val ^ 2 + 8 - mr.val) / 2 + 16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q) := by
      have h1 : m ^ 2 + 8 - m = (mr.val ^ 2 + 8 - mr.val) + 2 * (16 * (128 * q ^ 2 + 4 * q * mr.val - 2 * q)) := by
        zify [hm_le8, hmr_le8, show 2 * q ≤ 128 * q ^ 2 + 4 * q * mr.val by
          rcases Nat.eq_zero_or_pos q with hq0 | hq
          · simp [hq0]
          · have : q ≤ q ^ 2 := by rw [sq]; exact Nat.le_mul_self q
            omega]
        rw [hmq]; push_cast; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · have hdiv : (m ^ 2 + 8 + m) / 2 =
        (mr.val ^ 2 + 8 + mr.val) / 2 + 16 * (128 * q ^ 2 + 4 * q * mr.val + 2 * q) := by
      have h1 : m ^ 2 + 8 + m = (mr.val ^ 2 + 8 + mr.val) + 2 * (16 * (128 * q ^ 2 + 4 * q * mr.val + 2 * q)) := by
        rw [hmq]; ring
      rw [h1, Nat.add_mul_div_left _ _ (by norm_num)]
    rw [hdiv]; push_cast; rw [h16]; ring
  · rw [hmq]; push_cast; rw [h64]; ring

/-- **Moonshot 1a**: For EVERY odd `m ≥ 7` with `m % 8 ∈ {1, 7}` and `t ≥ 2`,
    `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_mod8_17_impossible {x m t : ℕ} (hm : 7 ≤ m)
    (hm8 : m % 8 = 1 ∨ m % 8 = 7) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  have hodd : Odd m := ⟨m / 2, by omega⟩
  set y := m ^ 2 + 5
  have hm2 : 49 ≤ m ^ 2 := by
    calc 49 = 7 * 7 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hm2_z : (49 : ℤ) ≤ (m : ℤ) ^ 2 := by exact_mod_cast hm2
  set D : ℤ := (m : ℤ) ^ 2 + 4
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 16
  set T2 : ℤ := (m : ℤ) ^ 2 + 2
  set W2 : ℤ := (m : ℤ)
  have hD53 : 53 ≤ D := by dsimp [D]; linarith [hm2_z]
  have hN1 : 1 ≤ N := by dsimp [N]; linarith [hm2_z]
  have hT2_3 : 3 ≤ T2 := by dsimp [T2]; linarith [hm2_z]
  have hD_odd : D % 2 = 1 := by
    obtain ⟨j, hj⟩ := hodd; dsimp [D]
    have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
    rw [hm_z, show (2 * (j : ℤ) + 1) ^ 2 + 4 = 2 * (2 * (j : ℤ) ^ 2 + 2 * (j : ℤ) + 2) + 1 by ring]
    omega
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  have hunit : T2 ^ 2 - D * W2 ^ 2 = 4 := by dsimp [T2, D, W2]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    have hy_z : (y : ℤ) = (m : ℤ) ^ 2 + 5 := by dsimp [y]
    dsimp [D, N]; linear_combination 4 * hpell + (4 * (2 * (x : ℤ) + 1) ^ 2 + 12) * hy_z
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
    rw [← hDy]
    have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
      simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨4 * q, by linear_combination 4 * hq⟩
  set mr : Fin 64 := ⟨m % 64, Nat.mod_lt m (by norm_num)⟩
  have hmr_8 : mr.val % 8 = 1 ∨ mr.val % 8 = 7 := by dsimp [mr]; omega
  have ⟨hs_eq, he_eq, hap_eq, han_eq, hm_eq⟩ := m_mod64_congr m
  have ⟨hpow12, hinv_eps, hno_pos, hno_neg⟩ := m2_add_five_mod16_decide mr hmr_8
  set s : ZMod 16 := (((m ^ 2 + 3) / 4 : ℕ) : ZMod 16)
  set eps : ZMod 16 × ZMod 16 := ((((m ^ 2 + 2 - m) / 2 : ℕ) : ZMod 16), (m : ZMod 16))
  have hpow12' : wPow16 s eps 12 = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hpow12
  have hinv_eps' : wMul16 s eps (wConj16 eps) = (1, 0) := by
    rw [hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hinv_eps
  have hinv_eps_l : wMul16 s (wConj16 eps) eps = (1, 0) := by
    have : wMul16 s (wConj16 eps) eps = wMul16 s eps (wConj16 eps) := by
      ext <;> dsimp [wMul16] <;> ring
    rw [this, hinv_eps']
  -- Invariant `P U V`: `(2 ∣ U - V)` and `∃ k : Fin 12` tracking BOTH mod-16 hit AND parity (`k % 2` ↔ `U ≡ ±4 mod D`)!
  let P : ℤ → ℤ → Prop := fun U V =>
    (2 : ℤ) ∣ U - V ∧
    ∃ k : Fin 12,
      (k.val % 2 = 0 → D ∣ U - 4) ∧
      (k.val % 2 = 1 → D ∣ U + 4) ∧
      (wU16 (wMul16 s (toW16 U V) (wPow16 s eps k.val)) = 0 ∨
       wU16 (wMul16 s (toW16 U (-V)) (wPow16 s eps k.val)) = 0)
  have hP_init : P (4 * (y : ℤ) ^ t) (2 * (2 * (x : ℤ) + 1)) := by
    refine ⟨⟨2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1), by ring⟩, ⟨0, by omega⟩,
      fun _ => hcong, fun h => by simp at h, Or.inl ?_⟩
    rw [wPow16, wMul16_one_right]
    have hdiv : (4 * (y : ℤ) ^ t - 2 * (2 * (x : ℤ) + 1)) / 2 = 2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1) := by
      omega
    dsimp [wU16, toW16]; rw [hdiv]; push_cast
    have h2y : 2 ∣ y := by
      obtain ⟨j, hj⟩ := hodd
      dsimp [y]; rw [hj]
      exact ⟨2 * j ^ 2 + 2 * j + 3, by ring⟩
    have h16_dvd : (16 : ℤ) ∣ 4 * (y : ℤ) ^ t := by
      obtain ⟨q, hq⟩ := h2y
      have h4 : (4 : ℤ) ∣ (y : ℤ) ^ t := by
        have h4_y2 : (4 : ℤ) ∣ (y : ℤ) ^ 2 := ⟨(q : ℤ) ^ 2, by rw [hq]; push_cast; ring⟩
        exact dvd_trans h4_y2 (pow_dvd_pow (y : ℤ) ht)
      obtain ⟨r, hr⟩ := h4
      exact ⟨r, by linear_combination 4 * hr⟩
    have h0 : ((4 * (y : ℤ) ^ t : ℤ) : ZMod 16) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ 16).mpr h16_dvd
    push_cast at h0
    linear_combination h0
  have hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V' := by
    intro U V U' V' hU' hV' ⟨hUV, k, hk_ev, hk_od, hk⟩
    have hUVa : (2 : ℤ) ∣ U - |V| := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]; obtain ⟨a, ha⟩ := hUV; exact ⟨a + V, by linarith⟩
    have hstep_w : toW16 U' V' = wMul16 s (toW16 U |V|) (wConj16 eps) :=
      toW16_step_mul hodd hUVa hU' hV'
    have hU'V' : (2 : ℤ) ∣ U' - V' := by
      obtain ⟨a, ha⟩ := hUVa
      obtain ⟨j, hj⟩ := hodd
      have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
      have hUVa_eq : U = 2 * a + |V| := by linarith
      dsimp [T2, D, W2] at hU' hV'
      refine ⟨a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
          |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1), ?_⟩
      have h4 : 2 * (U' - V') =
          4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
            |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)) := by
        linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUVa_eq +
          (by rw [hm_z]; ring :
            ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * (2 * a + |V|) -
            ((m : ℤ) ^ 2 + 4) * (m : ℤ) * |V| - ((m : ℤ) ^ 2 + 2) * |V| =
            4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
              |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)))
      omega
    have hU'_neg : D ∣ U' + U := by
      have h2d : D ∣ 2 * (U' + U) := ⟨U - W2 * |V|, by
        have hT2D : T2 = D - 2 := by dsimp [T2, D]; ring
        linear_combination hU' - U * hT2D⟩
      exact hcopD2.dvd_of_dvd_mul_left h2d
    have hflip_ev : k.val % 2 = 1 → D ∣ U' - 4 := by
      intro ho
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_od ho
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hflip_od : k.val % 2 = 0 → D ∣ U' + 4 := by
      intro he
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_ev he
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hk_abs :
        wU16 (wMul16 s (toW16 U |V|) (wPow16 s eps k.val)) = 0 ∨
        wU16 (wMul16 s (toW16 U (-|V|)) (wPow16 s eps k.val)) = 0 := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt, neg_neg]; exact hk.symm
    refine ⟨hU'V', ?_⟩
    rcases hk_abs with hpos_k | hneg_k
    · refine ⟨⟨(k.val + 1) % 12, Nat.mod_lt _ (by norm_num)⟩,
        fun h => hflip_ev (by dsimp at h; omega), fun h => hflip_od (by dsimp at h; omega), Or.inl ?_⟩
      have hpow_shift : wMul16 s (wConj16 eps) (wPow16 s eps ((k.val + 1) % 12)) = wPow16 s eps k.val := by
        have h1 : wPow16 s eps 1 = eps := by
          rw [wPow16, wPow16]; ext <;> dsimp [wMul16] <;> ring
        by_cases hk11 : k.val = 11
        · rw [hk11, show (11 + 1) % 12 = 0 by decide, wPow16, wMul16_one_right]
          have h12 : wPow16 s eps 12 = wMul16 s eps (wPow16 s eps 11) := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow16_add, h1]
          calc wConj16 eps = wMul16 s (wConj16 eps) (1, 0) := (wMul16_one_right s _).symm
            _ = wMul16 s (wConj16 eps) (wMul16 s eps (wPow16 s eps 11)) := by rw [← hpow12', h12]
            _ = wMul16 s (wMul16 s (wConj16 eps) eps) (wPow16 s eps 11) := (wMul16_assoc s _ _ _).symm
            _ = wPow16 s eps 11 := by rw [hinv_eps_l]; ext <;> dsimp [wMul16] <;> ring
        · have hmod : (k.val + 1) % 12 = k.val + 1 := Nat.mod_eq_of_lt (by omega)
          rw [hmod, show k.val + 1 = 1 + k.val by omega, wPow16_add, h1, ← wMul16_assoc, hinv_eps_l]
          ext <;> dsimp [wMul16] <;> ring
      rw [hstep_w, wMul16_assoc, hpow_shift]
      exact hpos_k
    · refine ⟨⟨(k.val + 11) % 12, Nat.mod_lt _ (by norm_num)⟩,
        fun h => hflip_ev (by dsimp at h; omega), fun h => hflip_od (by dsimp at h; omega), Or.inr ?_⟩
      have hconj_step : toW16 U' (-V') = wMul16 s (toW16 U (-|V|)) eps := by
        rw [toW16_neg_snd hU'V', hstep_w, wConj16_mul, ← toW16_neg_snd hUVa]
        have hcc : wConj16 (wConj16 eps) = eps := by ext <;> dsimp [wConj16] <;> ring
        rw [hcc]
      have hpow_shift : wMul16 s eps (wPow16 s eps ((k.val + 11) % 12)) = wPow16 s eps k.val := by
        have h1 : wPow16 s eps 1 = eps := by
          rw [wPow16, wPow16]; ext <;> dsimp [wMul16] <;> ring
        by_cases hk0 : k.val = 0
        · rw [hk0, show (0 + 11) % 12 = 11 by decide, wPow16]
          have h12 : wMul16 s eps (wPow16 s eps 11) = wPow16 s eps 12 := by
            rw [show (12 : ℕ) = 1 + 11 by decide, wPow16_add, h1]
          rw [h12, hpow12']
        · have hmod : (k.val + 11) % 12 = k.val - 1 := by omega
          rw [hmod]
          calc wMul16 s eps (wPow16 s eps (k.val - 1))
              = wMul16 s (wPow16 s eps 1) (wPow16 s eps (k.val - 1)) := by rw [h1]
            _ = wPow16 s eps (1 + (k.val - 1)) := (wPow16_add s eps 1 (k.val - 1)).symm
            _ = wPow16 s eps k.val := by rw [show 1 + (k.val - 1) = k.val by omega]
      rw [hconj_step, wMul16_assoc, hpow_shift]
      exact hneg_k
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, _, hP₀⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd hN1 hT2_3 (by dsimp [W2]; omega)
      hunit P hP_step (by positivity) hnorm4 (Or.inl hcong) hP_init
  obtain ⟨_, k, hk_ev, hk_od, hk⟩ := hP₀
  have hU₀_lt : U₀ < 2 * D - 4 := by
    set a : ℤ := (m : ℤ) - 5
    have ha : 0 ≤ a := by omega
    have hdiff : (2 * D - 4) ^ 2 - N * (T2 + 2) =
        a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by
      dsimp [a, D, N, T2]; ring
    have hpos : 0 < a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by positivity
    exact sq_lt_of_pos_local hU₀_pos.le (by omega) (by linarith)
  -- Odd `k` is impossible (forces `U₀ = D - 4 = m^2`, `V₀^2 = m^2 - 16`)
  have hk_even : k.val % 2 = 0 := by
    by_contra hne
    have hod : k.val % 2 = 1 := by omega
    obtain ⟨q, hq⟩ := hk_od hod
    have hq1 : q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
      · by_cases hq0 : q ≤ 0
        · have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
        · omega
    have hUDm4 : U₀ = (m : ℤ) ^ 2 := by rw [hq1] at hq; dsimp [D] at hq; linarith
    rw [hUDm4] at hnorm₀
    have hV_eq : D * V₀ ^ 2 = D * ((m : ℤ) ^ 2 - 16) := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 - 16 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
    set Va : ℤ := |V₀|
    have hfac : ((m : ℤ) - Va) * ((m : ℤ) + Va) = 16 := by
      have : Va ^ 2 = (m : ℤ) ^ 2 - 16 := by dsimp [Va]; rw [sq_abs]; exact hVsq
      linear_combination -this
    have hsum : 7 ≤ (m : ℤ) + Va := by have := abs_nonneg V₀; omega
    by_cases hle0 : (m : ℤ) - Va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + Va); omega
    · by_cases hge3 : 3 ≤ (m : ℤ) - Va
      · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ (m : ℤ) + Va); linarith
      · have h12 : (m : ℤ) - Va = 1 ∨ (m : ℤ) - Va = 2 := by omega
        rcases h12 with h1 | h2
        · rw [h1, one_mul] at hfac; omega
        · rw [h2] at hfac; omega
  -- Even `k` forces `U₀ = m^2 + 8`, `V₀ = ±m`
  obtain ⟨q, hq⟩ := hk_ev hk_even
  have hq01 : q = 0 ∨ q = 1 := by
    by_cases hq2 : 2 ≤ q
    · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
    · by_cases hqn : q ≤ -1
      · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
      · omega
  have hU₀V₀ : U₀ = (m : ℤ) ^ 2 + 8 ∧ (V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ)) := by
    rcases hq01 with rfl | rfl
    · exfalso
      have hU4 : U₀ = 4 := by omega
      rw [hU4] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by dsimp [D, N] at hnorm₀ ⊢; linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · have hUD4 : U₀ = (m : ℤ) ^ 2 + 8 := by dsimp [D] at hq ⊢; linarith
      rw [hUD4] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (m : ℤ) ^ 2 := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
      have hVm : V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ) := by
        have : (V₀ - (m : ℤ)) * (V₀ + (m : ℤ)) = 0 := by linear_combination hVsq
        rcases mul_eq_zero.mp this with h1 | h2 <;> [left; right] <;> linarith
      exact ⟨hUD4, hVm⟩
  obtain ⟨hU₀_eq, hV₀_eq⟩ := hU₀V₀
  have htoW_pos : toW16 ((m : ℤ) ^ 2 + 8) (m : ℤ) =
      ((((mr.val ^ 2 + 8 - mr.val) / 2 : ℕ) : ZMod 16), (mr.val : ZMod 16)) := by
    have hle : m ≤ m ^ 2 + 8 := by rw [sq]; have := Nat.le_mul_self m; omega
    have hdiv : (((m : ℤ) ^ 2 + 8 - (m : ℤ)) / 2) = (((m ^ 2 + 8 - m) / 2 : ℕ) : ℤ) := by
      have hsub : (m : ℤ) ^ 2 + 8 - (m : ℤ) = ((m ^ 2 + 8 - m : ℕ) : ℤ) := by zify [hle]
      rw [hsub]; exact_mod_cast (rfl : ((m ^ 2 + 8 - m) / 2 : ℕ) = (m ^ 2 + 8 - m) / 2)
    ext <;> dsimp [toW16]
    · rw [hdiv]; push_cast; exact hap_eq
    · exact hm_eq
  have htoW_neg : toW16 ((m : ℤ) ^ 2 + 8) (-(m : ℤ)) =
      ((((mr.val ^ 2 + 8 + mr.val) / 2 : ℕ) : ZMod 16), -(mr.val : ZMod 16)) := by
    have hdiv : (((m : ℤ) ^ 2 + 8 - (-(m : ℤ))) / 2) = (((m ^ 2 + 8 + m) / 2 : ℕ) : ℤ) := by
      have hadd : (m : ℤ) ^ 2 + 8 - (-(m : ℤ)) = ((m ^ 2 + 8 + m : ℕ) : ℤ) := by push_cast; ring
      rw [hadd]; exact_mod_cast (rfl : ((m ^ 2 + 8 + m) / 2 : ℕ) = (m ^ 2 + 8 + m) / 2)
    ext <;> dsimp [toW16]
    · rw [hdiv]; push_cast; exact han_eq
    · push_cast; rw [hm_eq]
  rw [hU₀_eq] at hk
  have hne_pos : wU16 (wMul16 s (toW16 ((m : ℤ) ^ 2 + 8) (m : ℤ)) (wPow16 s eps k.val)) ≠ 0 := by
    rw [htoW_pos, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_pos k hk_even
  have hne_neg : wU16 (wMul16 s (toW16 ((m : ℤ) ^ 2 + 8) (-(m : ℤ))) (wPow16 s eps k.val)) ≠ 0 := by
    rw [htoW_neg, hs_eq]; dsimp [eps]; rw [he_eq, hm_eq]; exact hno_neg k hk_even
  rcases hV₀_eq with rfl | rfl
  · rcases hk with h1 | h2
    · exact hne_pos h1
    · exact hne_neg h2
  · rw [neg_neg] at hk
    rcases hk with h1 | h2
    · exact hne_neg h1
    · exact hne_pos h2

/-! ## 2. Lucas Collapse `L_{2n} = L_n^2 + 2` for `m % 8 ∈ {3, 5}` -/

/-- Standard Fibonacci & Lucas sequences in `ℤ`. -/
def fibZ : ℕ → ℤ
  | 0 => 0
  | 1 => 1
  | n + 2 => fibZ (n + 1) + fibZ n

def lucasZ : ℕ → ℤ
  | 0 => 2
  | 1 => 1
  | n + 2 => lucasZ (n + 1) + lucasZ n

private theorem lucasZ_even_rec (n : ℕ) :
    lucasZ (2 * (n + 2)) = 3 * lucasZ (2 * (n + 1)) - lucasZ (2 * n) := by
  have h1 : 2 * (n + 2) = 2 * n + 4 := by omega
  have h2 : 2 * (n + 1) = 2 * n + 2 := by omega
  rw [h1, h2]
  simp only [lucasZ]
  ring

private theorem fib_lucas_pair : ∀ n : ℕ,
    lucasZ (2 * n) = lucasZ n ^ 2 - 2 * (-1 : ℤ) ^ n ∧
    lucasZ (2 * n + 1) = lucasZ n * lucasZ (n + 1) - (-1 : ℤ) ^ n ∧
    lucasZ (n + 1) ^ 2 - lucasZ n * lucasZ (n + 2) = 5 * (-1 : ℤ) ^ (n + 1)
  | 0 => by simp [lucasZ]
  | n + 1 => by
    obtain ⟨ih1, ih2, ih3⟩ := fib_lucas_pair n
    have hstep1 : lucasZ (2 * (n + 1)) = lucasZ (n + 1) ^ 2 - 2 * (-1 : ℤ) ^ (n + 1) := by
      have h2n2 : lucasZ (2 * (n + 1)) = lucasZ (2 * n + 1) + lucasZ (2 * n) := by
        rw [show 2 * (n + 1) = 2 * n + 2 by omega]; rfl
      have hL2 : lucasZ (n + 2) = lucasZ (n + 1) + lucasZ n := rfl
      rw [h2n2, ih1, ih2, pow_succ]
      linear_combination -ih3 - lucasZ n * hL2
    have hstep2 : lucasZ (2 * (n + 1) + 1) = lucasZ (n + 1) * lucasZ (n + 2) - (-1 : ℤ) ^ (n + 1) := by
      have h2n3 : lucasZ (2 * (n + 1) + 1) = lucasZ (2 * (n + 1)) + lucasZ (2 * n + 1) := by
        rw [show 2 * (n + 1) + 1 = 2 * n + 3 by omega, show 2 * (n + 1) = 2 * n + 2 by omega]; rfl
      have hL2 : lucasZ (n + 2) = lucasZ (n + 1) + lucasZ n := rfl
      rw [h2n3, hstep1, ih2, pow_succ]
      linear_combination -lucasZ (n + 1) * hL2
    have hstep3 : lucasZ (n + 2) ^ 2 - lucasZ (n + 1) * lucasZ (n + 3) = 5 * (-1 : ℤ) ^ (n + 2) := by
      have hL2 : lucasZ (n + 2) = lucasZ (n + 1) + lucasZ n := rfl
      have hL3 : lucasZ (n + 3) = lucasZ (n + 2) + lucasZ (n + 1) := rfl
      rw [hL3, pow_succ]
      linear_combination -ih3 + lucasZ (n + 2) * hL2
    exact ⟨hstep1, hstep2, hstep3⟩

/-- For every odd `n`, `L_{2n} = L_n^2 + 2`. -/
theorem lucasZ_two_mul_odd {n : ℕ} (hodd : Odd n) :
    lucasZ (2 * n) = lucasZ n ^ 2 + 2 := by
  have h := (fib_lucas_pair n).1
  rw [hodd.neg_one_pow] at h
  linarith

/-- Forward/backward `U`-recurrence in `𝒪_K` with trace `T2 = m^2 + 2` and norm `+1`. -/
def uSeqRec (T2 U0 U1 : ℤ) : ℕ → ℤ
  | 0 => U0
  | 1 => U1
  | n + 2 => T2 * uSeqRec T2 U0 U1 (n + 1) - uSeqRec T2 U0 U1 n

private theorem uSeqRec_shift (T2 U0 U1 : ℤ) :
    ∀ n : ℕ, uSeqRec T2 U0 U1 (n + 1) = uSeqRec T2 U1 (T2 * U1 - U0) n
  | 0 => rfl
  | 1 => rfl
  | n + 2 => by
    change T2 * uSeqRec T2 U0 U1 (n + 2) - uSeqRec T2 U0 U1 (n + 1) =
      T2 * uSeqRec T2 U1 (T2 * U1 - U0) (n + 1) - uSeqRec T2 U1 (T2 * U1 - U0) n
    rw [uSeqRec_shift T2 U0 U1 (n + 1), uSeqRec_shift T2 U0 U1 n]

private theorem uSeqRec_mod_y_pos (m : ℤ) :
    let y : ℤ := m ^ 2 + 5
    ∀ k : ℕ,
      (k = 0 → y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) k - 3) ∧
      (1 ≤ k → y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) k -
        (-1 : ℤ) ^ k * lucasZ (2 * (k - 1))) := by
  intro y
  -- Prove stronger two-step pair for `k ≥ 1`
  have hmain : ∀ j : ℕ,
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 1) -
        (-1 : ℤ) ^ (j + 1) * lucasZ (2 * j) ∧
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 2) -
        (-1 : ℤ) ^ (j + 2) * lucasZ (2 * (j + 1)) := by
    intro j
    induction j with
    | zero =>
      constructor
      · refine ⟨m ^ 2 + 2, ?_⟩
        simp only [uSeqRec, lucasZ, pow_one, mul_zero]; dsimp [y]; ring
      · refine ⟨m ^ 4 + 4 * m ^ 2 + 1, ?_⟩
        simp only [uSeqRec, lucasZ]; dsimp [y]; ring
    | succ j ih =>
      obtain ⟨h1, h2⟩ := ih
      refine ⟨h2, ?_⟩
      obtain ⟨q1, hq1⟩ := h1
      obtain ⟨q2, hq2⟩ := h2
      have hrec_u : uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 3) =
          (m ^ 2 + 2) * uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 2) -
          uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (m ^ 4 + 7 * m ^ 2 + 8) (j + 1) := rfl
      have hrec_L := lucasZ_even_rec j
      refine ⟨(m ^ 2 + 2) * q2 - q1 + (-1 : ℤ) ^ (j + 2) * lucasZ (2 * (j + 1)), ?_⟩
      rw [hrec_u, show j + 1 + 2 = j + 3 by omega, show j + 1 + 1 = j + 2 by omega]
      have hpow : (-1 : ℤ) ^ (j + 3) = -(-1 : ℤ) ^ (j + 2) := by rw [pow_succ]; ring
      have hpow2 : (-1 : ℤ) ^ (j + 2) = -(-1 : ℤ) ^ (j + 1) := by rw [pow_succ]; ring
      have hT2y : m ^ 2 + 2 = y - 3 := by dsimp [y]; ring
      rw [hpow]
      linear_combination (m ^ 2 + 2) * hq2 - hq1 +
        (-1 : ℤ) ^ (j + 2) * hrec_L +
        (-1 : ℤ) ^ (j + 2) * lucasZ (2 * (j + 1)) * hT2y +
        lucasZ (2 * j) * hpow2
  intro k
  constructor
  · rintro rfl; exact ⟨1, by simp only [uSeqRec]; dsimp [y]; ring⟩
  · intro hk1
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    simpa using (hmain j).1

private theorem uSeqRec_mod_y_neg (m : ℤ) :
    let y : ℤ := m ^ 2 + 5
    ∀ k : ℕ,
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) k -
        (-1 : ℤ) ^ k * lucasZ (2 * (k + 1)) := by
  intro y
  have hmain : ∀ k : ℕ,
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) k -
        (-1 : ℤ) ^ k * lucasZ (2 * (k + 1)) ∧
      y ∣ uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) (k + 1) -
        (-1 : ℤ) ^ (k + 1) * lucasZ (2 * (k + 2)) := by
    intro k
    induction k with
    | zero =>
      constructor
      · exact ⟨1, by simp only [uSeqRec, lucasZ]; dsimp [y]; ring⟩
      · refine ⟨3, ?_⟩
        simp only [uSeqRec, lucasZ, pow_one]; dsimp [y]; ring
    | succ k ih =>
      obtain ⟨h1, h2⟩ := ih
      refine ⟨h2, ?_⟩
      obtain ⟨q1, hq1⟩ := h1
      obtain ⟨q2, hq2⟩ := h2
      have hrec_u : uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) (k + 2) =
          (m ^ 2 + 2) * uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) (k + 1) -
          uSeqRec (m ^ 2 + 2) (m ^ 2 + 8) (3 * m ^ 2 + 8) k := rfl
      have hrec_L := lucasZ_even_rec (k + 1)
      refine ⟨(m ^ 2 + 2) * q2 - q1 + (-1 : ℤ) ^ (k + 1) * lucasZ (2 * (k + 2)), ?_⟩
      rw [hrec_u]
      have hpow : (-1 : ℤ) ^ (k + 2) = -(-1 : ℤ) ^ (k + 1) := by rw [pow_succ]; ring
      have hpow2 : (-1 : ℤ) ^ (k + 1) = -(-1 : ℤ) ^ k := by rw [pow_succ]; ring
      have hT2y : m ^ 2 + 2 = y - 3 := by dsimp [y]; ring
      rw [hpow]
      linear_combination (m ^ 2 + 2) * hq2 - hq1 +
        (-1 : ℤ) ^ (k + 1) * hrec_L +
        (-1 : ℤ) ^ (k + 1) * lucasZ (2 * (k + 2)) * hT2y +
        lucasZ (2 * (k + 1)) * hpow2
  intro k
  exact (hmain k).1

private theorem exists_prime_mod8_57_dvd {a : ℕ} (ha : a % 8 = 5 ∨ a % 8 = 7) :
    ∃ p : ℕ, Nat.Prime p ∧ (p % 8 = 5 ∨ p % 8 = 7) ∧ p ∣ a := by
  induction a using Nat.strong_induction_on with
  | h a ih =>
    have ha2 : 2 ≤ a := by omega
    by_cases hp : Nat.Prime a
    · exact ⟨a, hp, ha, dvd_refl a⟩
    · obtain ⟨b, hb_dvd, hb_gt1, hb_lt⟩ := Nat.exists_dvd_of_not_prime2 ha2 hp
      obtain ⟨c, hc⟩ := hb_dvd
      have hc_lt : c < a := by
        have h2 : 2 * c ≤ b * c := Nat.mul_le_mul_right c (by omega)
        omega
      have hbc_odd : b % 2 = 1 ∧ c % 2 = 1 := by
        have hmod : (b % 2 * (c % 2)) % 2 = 1 := by
          rw [← Nat.mul_mod, ← hc]; omega
        have hb2 : b % 2 = 0 ∨ b % 2 = 1 := by omega
        have hc2 : c % 2 = 0 ∨ c % 2 = 1 := by omega
        rcases hb2 with h1 | h1 <;> rcases hc2 with h2 | h2 <;> simp_all
      have hmod8 : (b % 8 * (c % 8)) % 8 = a % 8 := by
        rw [← Nat.mul_mod, ← hc]
      by_cases hb57 : b % 8 = 5 ∨ b % 8 = 7
      · obtain ⟨p, hp, hp8, hpb⟩ := ih b hb_lt hb57
        exact ⟨p, hp, hp8, dvd_trans hpb ⟨c, hc⟩⟩
      · have hc57 : c % 8 = 5 ∨ c % 8 = 7 := by
          have hb13 : b % 8 = 1 ∨ b % 8 = 3 := by omega
          rcases hb13 with h | h <;> rw [h] at hmod8 <;> omega
        obtain ⟨p, hp, hp8, hpc⟩ := ih c hc_lt hc57
        exact ⟨p, hp, hp8, dvd_trans hpc ⟨b, by rw [hc, Nat.mul_comm]⟩⟩

private theorem not_prime_mod8_57_dvd_sq_add_two {p : ℕ} (hp : Nat.Prime p)
    (hp8 : p % 8 = 5 ∨ p % 8 = 7) (L : ℤ) (hdvd : (p : ℤ) ∣ L ^ 2 + 2) : False := by
  haveI : Fact (Nat.Prime p) := ⟨hp⟩
  have hp_ne2 : p ≠ 2 := by omega
  have hsq : IsSquare (-2 : ZMod p) := by
    refine ⟨(L : ZMod p), ?_⟩
    have h0 : ((L ^ 2 + 2 : ℤ) : ZMod p) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr hdvd
    push_cast at h0
    linear_combination -h0
  have hleg1 : legendreSym p (-2 : ℤ) = 1 := by
    have hne : ((-2 : ℤ) : ZMod p) ≠ 0 := by
      intro h0
      have hd : (p : ℤ) ∣ -2 := (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mp h0
      have hd2 : (p : ℤ) ∣ 2 := by simpa using dvd_neg.mp hd
      have := Int.le_of_dvd (by norm_num) hd2
      omega
    exact (legendreSym.eq_one_iff p hne).mpr (by simpa using hsq)
  have hleg_neg : legendreSym p (-2 : ℤ) = -1 := by
    have h2 : legendreSym p (-2 : ℤ) = legendreSym p (-1 : ℤ) * legendreSym p (2 : ℤ) := by
      rw [show (-2 : ℤ) = (-1 : ℤ) * 2 by ring, legendreSym.mul]
    rw [h2, legendreSym.at_neg_one hp_ne2, legendreSym.at_two hp_ne2]
    rcases hp8 with h5 | h7
    · have h4 : p % 4 = 1 := by omega
      have hχ4 : ZMod.χ₄ (p : ZMod 4) = 1 := by
        have : (p : ZMod 4) = 1 := by
          rw [show (1 : ZMod 4) = ((1 : ℕ) : ZMod 4) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      have hχ8 : ZMod.χ₈ (p : ZMod 8) = -1 := by
        have : (p : ZMod 8) = 5 := by
          rw [show (5 : ZMod 8) = ((5 : ℕ) : ZMod 8) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      rw [hχ4, hχ8]; norm_num
    · have hχ4 : ZMod.χ₄ (p : ZMod 4) = -1 := by
        have : (p : ZMod 4) = 3 := by
          rw [show (3 : ZMod 4) = ((3 : ℕ) : ZMod 4) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      have hχ8 : ZMod.χ₈ (p : ZMod 8) = 1 := by
        have : (p : ZMod 8) = 7 := by
          rw [show (7 : ZMod 8) = ((7 : ℕ) : ZMod 8) by rfl, ZMod.natCast_eq_natCast_iff']
          omega
        rw [this]; decide
      rw [hχ4, hχ8]; norm_num
  omega

/-- **Moonshot 1b**: For EVERY odd `m ≥ 7` with `m % 8 ∈ {3, 5}` and `t ≥ 2`,
    `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_mod8_35_impossible {x m t : ℕ} (hm : 7 ≤ m)
    (hm8 : m % 8 = 3 ∨ m % 8 = 5) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  have hodd : Odd m := ⟨m / 2, by omega⟩
  set y := m ^ 2 + 5
  have hm2 : 49 ≤ m ^ 2 := by
    calc 49 = 7 * 7 := by norm_num
      _ ≤ m * m := Nat.mul_le_mul hm hm
      _ = m ^ 2 := by ring
  have hm2_z : (49 : ℤ) ≤ (m : ℤ) ^ 2 := by exact_mod_cast hm2
  set D : ℤ := (m : ℤ) ^ 2 + 4
  set N : ℤ := 3 * (m : ℤ) ^ 2 + 16
  set T2 : ℤ := (m : ℤ) ^ 2 + 2
  set W2 : ℤ := (m : ℤ)
  have hD53 : 53 ≤ D := by dsimp [D]; linarith [hm2_z]
  have hN1 : 1 ≤ N := by dsimp [N]; linarith [hm2_z]
  have hT2_3 : 3 ≤ T2 := by dsimp [T2]; linarith [hm2_z]
  have hD_odd : D % 2 = 1 := by
    obtain ⟨j, hj⟩ := hodd; dsimp [D]
    have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
    rw [hm_z, show (2 * (j : ℤ) + 1) ^ 2 + 4 = 2 * (2 * (j : ℤ) ^ 2 + 2 * (j : ℤ) + 2) + 1 by ring]
    omega
  have hcopD2 : IsCoprime D 2 := ⟨1, -(D / 2), by omega⟩
  have hunit : T2 ^ 2 - D * W2 ^ 2 = 4 := by dsimp [T2, D, W2]; ring
  have hpell := pell_real_quad_eq (by omega) hsol
  have hy_z : (y : ℤ) = (m : ℤ) ^ 2 + 5 := by dsimp [y]
  have hnorm4 : (4 * (y : ℤ) ^ t) ^ 2 - D * (2 * (2 * (x : ℤ) + 1)) ^ 2 = 4 * N := by
    dsimp [D, N]; linear_combination 4 * hpell + (4 * (2 * (x : ℤ) + 1) ^ 2 + 12) * hy_z
  have hcong : D ∣ 4 * (y : ℤ) ^ t - 4 := by
    have hDy : (y : ℤ) - 1 = D := by dsimp [y, D]; push_cast; ring
    rw [← hDy]
    have h1 : ((y : ℤ) - 1) ∣ (y : ℤ) ^ t - 1 := by
      simpa [one_pow] using sub_dvd_pow_sub_pow (y : ℤ) 1 t
    obtain ⟨q, hq⟩ := h1
    exact ⟨4 * q, by linear_combination 4 * hq⟩
  -- Invariant `P U V`: tracks exact parity `k % 2` AND `y ∣ uSeqRec T2 U U1_± k`!
  let P : ℤ → ℤ → Prop := fun U V =>
    (2 : ℤ) ∣ U - V ∧
    ∃ k : ℕ,
      (Even k → D ∣ U - 4) ∧
      (Odd k → D ∣ U + 4) ∧
      ((y : ℤ) ∣ uSeqRec T2 U ((T2 * U + D * W2 * V) / 2) k ∨
       (y : ℤ) ∣ uSeqRec T2 U ((T2 * U - D * W2 * V) / 2) k)
  have hP_init : P (4 * (y : ℤ) ^ t) (2 * (2 * (x : ℤ) + 1)) := by
    refine ⟨⟨2 * (y : ℤ) ^ t - (2 * (x : ℤ) + 1), by ring⟩, 0,
      fun _ => hcong, fun h => absurd h (by decide), Or.inl ?_⟩
    simp only [uSeqRec]
    have hyt : (y : ℤ) ∣ (y : ℤ) ^ t := dvd_pow_self (y : ℤ) (by omega)
    exact dvd_mul_of_dvd_right hyt 4
  have hP_step : ∀ U V U' V' : ℤ,
      2 * U' = T2 * U - D * W2 * |V| → 2 * V' = T2 * |V| - W2 * U → P U V → P U' V' := by
    intro U V U' V' hU' hV' ⟨hUV, k, hk_ev, hk_od, hk⟩
    have hUVa : (2 : ℤ) ∣ U - |V| := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]; obtain ⟨a, ha⟩ := hUV; exact ⟨a + V, by linarith⟩
    have hU'V' : (2 : ℤ) ∣ U' - V' := by
      obtain ⟨a, ha⟩ := hUVa
      obtain ⟨j, hj⟩ := hodd
      have hm_z : (m : ℤ) = 2 * (j : ℤ) + 1 := by exact_mod_cast hj
      have hUVa_eq : U = 2 * a + |V| := by linarith
      dsimp [T2, D, W2] at hU' hV'
      refine ⟨a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
          |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1), ?_⟩
      have h4 : 2 * (U' - V') =
          4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
            |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)) := by
        linear_combination hU' - hV' + ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * hUVa_eq +
          (by rw [hm_z]; ring :
            ((m : ℤ) ^ 2 + 2 + (m : ℤ)) * (2 * a + |V|) -
            ((m : ℤ) ^ 2 + 4) * (m : ℤ) * |V| - ((m : ℤ) ^ 2 + 2) * |V| =
            4 * (a * (2 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 2) -
              |V| * (2 * (j : ℤ) ^ 3 + 3 * (j : ℤ) ^ 2 + 3 * (j : ℤ) + 1)))
      omega
    have hU'_neg : D ∣ U' + U := by
      have h2d : D ∣ 2 * (U' + U) := ⟨U - W2 * |V|, by
        have hT2D : T2 = D - 2 := by dsimp [T2, D]; ring
        linear_combination hU' - U * hT2D⟩
      exact hcopD2.dvd_of_dvd_mul_left h2d
    have hflip_ev : Odd k → D ∣ U' - 4 := by
      intro ho
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_od ho
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hflip_od : Even k → D ∣ U' + 4 := by
      intro he
      obtain ⟨q1, hq1⟩ := hU'_neg
      obtain ⟨q2, hq2⟩ := hk_ev he
      exact ⟨q1 - q2, by linear_combination hq1 - hq2⟩
    have hpos_div : (T2 * U' + D * W2 * V') / 2 = U := by
      have h2 : T2 * U' + D * W2 * V' = 2 * U := by
        have h4 : 2 * (T2 * U' + D * W2 * V') = 4 * U := by
          linear_combination T2 * hU' + D * W2 * hV' + U * hunit
        omega
      omega
    have hneg_div : (T2 * U - D * W2 * |V|) / 2 = U' := by omega
    have hplus_div : (T2 * U + D * W2 * |V|) / 2 = T2 * U - U' := by omega
    have hback_div : (T2 * U' - D * W2 * V') / 2 = T2 * U' - U := by
      have h2 : T2 * U' + D * W2 * V' = 2 * U := by
        have h4 : 2 * (T2 * U' + D * W2 * V') = 4 * U := by
          linear_combination T2 * hU' + D * W2 * hV' + U * hunit
        omega
      omega
    have hk_abs :
        (y : ℤ) ∣ uSeqRec T2 U ((T2 * U + D * W2 * |V|) / 2) k ∨
        (y : ℤ) ∣ uSeqRec T2 U ((T2 * U - D * W2 * |V|) / 2) k := by
      rcases le_or_gt 0 V with hge | hlt
      · rwa [abs_of_nonneg hge]
      · rw [abs_of_neg hlt]
        have h1 : T2 * U + D * W2 * (-V) = T2 * U - D * W2 * V := by ring
        have h2 : T2 * U - D * W2 * (-V) = T2 * U + D * W2 * V := by ring
        rw [h1, h2]; exact hk.symm
    refine ⟨hU'V', ?_⟩
    rcases hk_abs with hpos_k | hneg_k
    · refine ⟨k + 1, fun h => hflip_ev (Nat.not_even_iff_odd.mp (Nat.even_add_one.mp h)),
        fun h => hflip_od (Nat.not_odd_iff_even.mp (Nat.odd_add_one.mp h)), Or.inl ?_⟩
      rw [hpos_div, uSeqRec_shift, ← hplus_div]
      exact hpos_k
    · cases k with
      | zero =>
        refine ⟨1, fun h => absurd h (by decide), fun _ => hflip_od ⟨0, rfl⟩, Or.inl ?_⟩
        simp only [uSeqRec] at hneg_k ⊢
        rw [hpos_div]; exact hneg_k
      | succ k' =>
        refine ⟨k', fun h => hflip_ev (Nat.odd_add_one.mpr (Nat.not_odd_iff_even.mpr h)),
          fun h => hflip_od (Nat.even_add_one.mpr (Nat.not_even_iff_odd.mpr h)), Or.inr ?_⟩
        rw [hneg_div, uSeqRec_shift] at hneg_k
        rw [hback_div]
        exact hneg_k
  obtain ⟨U₀, V₀, hU₀_pos, hnorm₀, hnag, _, hP₀⟩ :=
    ok_nagell_dual_number_descent (by omega) hD_odd hN1 hT2_3 (by dsimp [W2]; omega)
      hunit P hP_step (by positivity) hnorm4 (Or.inl hcong) hP_init
  obtain ⟨_, k, hk_ev, hk_od, hk⟩ := hP₀
  have hU₀_lt : U₀ < 2 * D - 4 := by
    set a : ℤ := (m : ℤ) - 5
    have ha : 0 ≤ a := by omega
    have hdiff : (2 * D - 4) ^ 2 - N * (T2 + 2) =
        a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by
      dsimp [a, D, N, T2]; ring
    have hpos : 0 < a ^ 4 + 20 * a ^ 3 + 138 * a ^ 2 + 380 * a + 277 := by positivity
    exact sq_lt_of_pos_local hU₀_pos.le (by omega) (by linarith)
  have hk_even : Even k := by
    by_contra hne
    have hod : Odd k := Nat.not_even_iff_odd.mp hne
    obtain ⟨q, hq⟩ := hk_od hod
    have hq1 : q = 1 := by
      by_cases hq2 : 2 ≤ q
      · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
      · by_cases hq0 : q ≤ 0
        · have := mul_le_mul_of_nonneg_left hq0 (by omega : 0 ≤ D); omega
        · omega
    have hUDm4 : U₀ = (m : ℤ) ^ 2 := by rw [hq1] at hq; dsimp [D] at hq; linarith
    rw [hUDm4] at hnorm₀
    have hV_eq : D * V₀ ^ 2 = D * ((m : ℤ) ^ 2 - 16) := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
    have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 - 16 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
    set Va : ℤ := |V₀|
    have hfac : ((m : ℤ) - Va) * ((m : ℤ) + Va) = 16 := by
      have : Va ^ 2 = (m : ℤ) ^ 2 - 16 := by dsimp [Va]; rw [sq_abs]; exact hVsq
      linear_combination -this
    have hsum : 7 ≤ (m : ℤ) + Va := by have := abs_nonneg V₀; omega
    by_cases hle0 : (m : ℤ) - Va ≤ 0
    · have := mul_nonpos_of_nonpos_of_nonneg hle0 (by omega : 0 ≤ (m : ℤ) + Va); omega
    · by_cases hge3 : 3 ≤ (m : ℤ) - Va
      · have := mul_le_mul_of_nonneg_right hge3 (by omega : 0 ≤ (m : ℤ) + Va); linarith
      · have h12 : (m : ℤ) - Va = 1 ∨ (m : ℤ) - Va = 2 := by omega
        rcases h12 with h1 | h2
        · rw [h1, one_mul] at hfac; omega
        · rw [h2] at hfac; omega
  obtain ⟨q, hq⟩ := hk_ev hk_even
  have hq01 : q = 0 ∨ q = 1 := by
    by_cases hq2 : 2 ≤ q
    · have : D * 2 ≤ D * q := mul_le_mul_of_nonneg_left hq2 (by omega : 0 ≤ D); omega
    · by_cases hqn : q ≤ -1
      · have := mul_le_mul_of_nonneg_left hqn (by omega : 0 ≤ D); omega
      · omega
  have hU₀V₀ : U₀ = (m : ℤ) ^ 2 + 8 ∧ (V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ)) := by
    rcases hq01 with rfl | rfl
    · exfalso
      have hU4 : U₀ = 4 := by omega
      rw [hU4] at hnorm₀
      have hV_neg : D * V₀ ^ 2 = -12 * D := by dsimp [D, N] at hnorm₀ ⊢; linarith
      have hV_nn : 0 ≤ D * V₀ ^ 2 := mul_nonneg (by omega) (sq_nonneg V₀)
      omega
    · have hUD4 : U₀ = (m : ℤ) ^ 2 + 8 := by dsimp [D] at hq ⊢; linarith
      rw [hUD4] at hnorm₀
      have hV_eq : D * V₀ ^ 2 = D * (m : ℤ) ^ 2 := by dsimp [D, N] at hnorm₀ ⊢; linear_combination -hnorm₀
      have hVsq : V₀ ^ 2 = (m : ℤ) ^ 2 := mul_left_cancel₀ (by omega : D ≠ 0) hV_eq
      have hVm : V₀ = (m : ℤ) ∨ V₀ = -(m : ℤ) := by
        have : (V₀ - (m : ℤ)) * (V₀ + (m : ℤ)) = 0 := by linear_combination hVsq
        rcases mul_eq_zero.mp this with h1 | h2 <;> [left; right] <;> linarith
      exact ⟨hUD4, hVm⟩
  obtain ⟨hU₀_eq, hV₀_eq⟩ := hU₀V₀
  have hdiv_pos : (T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (m : ℤ)) / 2 =
      (m : ℤ) ^ 4 + 7 * (m : ℤ) ^ 2 + 8 := by
    have : T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (m : ℤ) =
        2 * ((m : ℤ) ^ 4 + 7 * (m : ℤ) ^ 2 + 8) := by dsimp [T2, D, W2]; ring
    omega
  have hdiv_neg : (T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (m : ℤ)) / 2 =
      3 * (m : ℤ) ^ 2 + 8 := by
    have : T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (m : ℤ) =
        2 * (3 * (m : ℤ) ^ 2 + 8) := by dsimp [T2, D, W2]; ring
    omega
  have hk_m :
      (y : ℤ) ∣ uSeqRec ((m : ℤ) ^ 2 + 2) ((m : ℤ) ^ 2 + 8) ((m : ℤ) ^ 4 + 7 * (m : ℤ) ^ 2 + 8) k ∨
      (y : ℤ) ∣ uSeqRec ((m : ℤ) ^ 2 + 2) ((m : ℤ) ^ 2 + 8) (3 * (m : ℤ) ^ 2 + 8) k := by
    rw [hU₀_eq] at hk
    rcases hV₀_eq with rfl | rfl
    · rw [hdiv_pos, hdiv_neg] at hk; exact hk
    · have h1 : T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (-(m : ℤ)) =
          T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (m : ℤ) := by ring
      have h2 : T2 * ((m : ℤ) ^ 2 + 8) - D * W2 * (-(m : ℤ)) =
          T2 * ((m : ℤ) ^ 2 + 8) + D * W2 * (m : ℤ) := by ring
      rw [h1, h2, hdiv_pos, hdiv_neg] at hk
      exact hk.symm
  -- Deduce `∃ n, Odd n ∧ y ∣ lucasZ (2 * n)`
  have hlucas_dvd : ∃ n : ℕ, Odd n ∧ (y : ℤ) ∣ lucasZ (2 * n) := by
    rcases hk_m with hpos | hneg
    · by_cases hk0 : k = 0
      · exfalso
        have h3 := (uSeqRec_mod_y_pos (m : ℤ) k).1 hk0
        rw [← hy_z] at h3
        obtain ⟨q1, hq1⟩ := hpos
        obtain ⟨q2, hq2⟩ := h3
        have hy3 : (y : ℤ) ∣ 3 := ⟨q1 - q2, by linear_combination hq1 - hq2⟩
        have := Int.le_of_dvd (by norm_num) hy3
        omega
      · have hcong_L := (uSeqRec_mod_y_pos (m : ℤ) k).2 (by omega)
        rw [← hy_z, hk_even.neg_one_pow, one_mul] at hcong_L
        obtain ⟨q1, hq1⟩ := hpos
        obtain ⟨q2, hq2⟩ := hcong_L
        refine ⟨k - 1, ?_, ⟨q1 - q2, by linear_combination hq1 - hq2⟩⟩
        obtain ⟨r, hr⟩ := hk_even
        exact ⟨r - 1, by omega⟩
    · have hcong_L := uSeqRec_mod_y_neg (m : ℤ) k
      rw [← hy_z, hk_even.neg_one_pow, one_mul] at hcong_L
      obtain ⟨q1, hq1⟩ := hneg
      obtain ⟨q2, hq2⟩ := hcong_L
      refine ⟨k + 1, ?_, ⟨q1 - q2, by linear_combination hq1 - hq2⟩⟩
      obtain ⟨r, hr⟩ := hk_even
      exact ⟨r, by omega⟩
  obtain ⟨n, hn_odd, hn_dvd⟩ := hlucas_dvd
  rw [lucasZ_two_mul_odd hn_odd] at hn_dvd
  -- `y / 2 = (m^2 + 5) / 2 ≡ 7 (mod 8)` divides `lucasZ n ^ 2 + 2`
  set y0 : ℕ := y / 2
  have hy_eq_2y0 : y = 2 * y0 := by
    obtain ⟨j, hj⟩ := hodd
    have : 2 ∣ y := ⟨2 * j ^ 2 + 2 * j + 3, by dsimp [y]; rw [hj]; ring⟩
    exact (Nat.mul_div_cancel' this).symm
  have hy0_mod8 : y0 % 8 = 7 := by
    have hm16 : m ^ 2 % 16 = 9 := by
      have hm_mod : m % 8 = 3 ∨ m % 8 = 5 := hm8
      rcases hm_mod with h3 | h5
      · set q := m / 8
        have hq : m = 8 * q + 3 := by omega
        have hsq : m ^ 2 = 16 * (4 * q ^ 2 + 3 * q) + 9 := by rw [hq]; ring
        omega
      · set q := m / 8
        have hq : m = 8 * q + 5 := by omega
        have hsq : m ^ 2 = 16 * (4 * q ^ 2 + 5 * q + 1) + 9 := by rw [hq]; ring
        omega
    have hy16 : y % 16 = 14 := by dsimp [y]; omega
    omega
  obtain ⟨p, hp, hp8, hp_dvd_y0⟩ := exists_prime_mod8_57_dvd (Or.inr hy0_mod8)
  have hp_dvd_y : (p : ℤ) ∣ (y : ℤ) := by
    have : p ∣ y := dvd_trans hp_dvd_y0 ⟨2, by rw [hy_eq_2y0, Nat.mul_comm]⟩
    exact_mod_cast this
  exact not_prime_mod8_57_dvd_sq_add_two hp hp8 (lucasZ n) (dvd_trans hp_dvd_y hn_dvd)

/-- **Moonshot 1 (Complete Closure of `y = m^2 + 5`)**:
    For EVERY odd `m ≥ 7` and EVERY `t ≥ 2`,
    `x^2 + x + 1 ≠ repunit (m^2 + 5) (2 * t)`. -/
theorem h2_m2_add_five_complete {x m t : ℕ} (hm : 7 ≤ m) (hodd : Odd m) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit (m ^ 2 + 5) (2 * t)) : False := by
  have hmod : m % 8 = 1 ∨ m % 8 = 3 ∨ m % 8 = 5 ∨ m % 8 = 7 := by
    obtain ⟨j, rfl⟩ := hodd; omega
  rcases hmod with h1 | h3 | h5 | h7
  · exact h2_m2_add_five_mod8_17_impossible hm (Or.inl h1) ht hsol
  · exact h2_m2_add_five_mod8_35_impossible hm (Or.inl h3) ht hsol
  · exact h2_m2_add_five_mod8_35_impossible hm (Or.inr h5) ht hsol
  · exact h2_m2_add_five_mod8_17_impossible hm (Or.inr h7) ht hsol

#print axioms lucasZ_two_mul_odd
#print axioms h2_m2_add_five_mod8_17_impossible
#print axioms h2_m2_add_five_mod8_35_impossible
#print axioms h2_m2_add_five_complete

end GoormaghtighH2M2AddFiveComplete
