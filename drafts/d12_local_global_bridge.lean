/-
  Standalone Mathlib-only D₁₂ Local-Global Spectral Bridge (`D12LocalGlobalBridge`)
  for Goormaghtigh m = 3, n = 2t, Branch A (12 ∣ y):
    IsSol t x y := 2 ≤ y ∧ 2 ≤ x ∧ (x ^ 2 + x + 1) * (y - 1) = y ^ (2 * t) - 1

  *** HONESTY NOTICE (READ CAREFULLY) ***
  `D12FixedIntervalSpectralInequality` below is an **OPEN external analytic hypothesis**
  (`[EMW, Thm 3.5]` over `ℚ(√3)`, the `SL₂(ℤ[√3])` fixed-interval dihedral `D₁₂`
  counterpart of `OAI.NumberTheory.Beal.Cyclic.Global Shape.Local`).
  This file does **NOT** prove `D12FixedIntervalSpectralInequality`, does **NOT** close
  `R1.H2`, and does **NOT** remove `GRH=1` on `t = 14..18`!

  What IS proved unconditionally here (100% standalone pure Mathlib, zero `OAI` imports,
  zero `drafts.*` imports, strictly standard axioms `{propext, Classical.choice, Quot.sound}`):
    1. Verbatim mirror of `ZSqrt3`, `SL2ZSqrt3`, `d12T`, `d12S`, `d12C`, `d12Poly`, `IsSol`,
       `d12ThetaSafe`, `d12Q`, `d12QQ`, `d12Cm`, `d12B`, `d12A`, `d12R`, `d12Y`, `d12C0`,
       `d12Beta3`, `d12MMinSq`, `d12EpsInf`, `d12Margin`, `d12Rhs`, `d12ActivePrimeSum`,
       `beta2OfVal`, `deltaFree`, `deltaCusp`, `d12MSq`, `D12GlobalSpectralBound`, and
       `D12SpectralHyp` matching `drafts/d12_spectral_core.lean` and
       `drafts/t14_t18_d12_sieve_closed.lean` byte-for-byte.
    2. `D12Band` structure and `d12Band (t : ℕ) (ht : 12 ≤ t) : D12Band` with proved
       positivity/ordering lemmas for `t ≥ 12` (noting accurately that `d12Q t = 1 - 1/t`
       satisfies `11/12 ≤ d12Q t < 1`, while the spectral parameters satisfy
       `2 < d12Cm t` and `1 < d12B t / d12A t`).
    3. Two real embeddings `ι₊, ι₋` (`ZSqrt3.embPlus`, `ZSqrt3.embMinus`) of `ℚ(√3)` and
       exact fundamental-unit `ε = 2 + √3` symmetric balancing theorems: norm invariance
       under `ε^k` (`ℕ` and `ℤ` powers), rational invariance `ι₊ (ofInt z) = ι₋ (ofInt z)`,
       and symmetric embedding averaging showing rational `S, T, C` incur zero extra
       `log(2 + √3)` loss in the archimedean height
       `2 * R * ((1/12) * log(√S + √T)) + R * log(1 + 1/M^2)`.
    4. Exact Branch A prime partition (pairwise disjointness of active odd primes
       `p ∣ y, p ≥ 5`, free-fibre primes `p ∣ d12S`, cusp primes `p ∣ d12C`, `{2}`, and `{3}`
       plus complete prime classification) and exact local valuation splitting of
       `d12Poly (d12T t y) (d12C y) U` at all five classes of primes.
    5. `D12LocalData t x y` bundle with finite-support predicates, exact `Finset` sums,
       canonical realization `canonicalD12LocalData`, abstract OPEN hypothesis
       `D12FixedIntervalSpectralInequality`, unconditional bridge theorems
       `d12GlobalSpectralBound_of_fixed_interval_ineq`,
       `d12GlobalSpectralBound_iff_fixed_interval_ineq`,
       `d12SpectralHyp_of_fixed_interval_ineq`, and
       `d12SpectralHyp_t14_to_t18_of_fixed_interval_ineq`.
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.MinimalAxioms
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.NumberTheory.Real.Irrational
import Mathlib.RingTheory.Coprime.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify

set_option autoImplicit false

namespace D12LocalGlobalBridge

/-! ## Section 1: Verbatim Mirror of Core `ZSqrt3`, `SL2ZSqrt3`, and Branch A Definitions -/

/-- Element `a + b√3` of the quadratic integer ring `ℤ[√3]`. -/
@[ext]
structure ZSqrt3 where
  a : ℤ
  b : ℤ
  deriving DecidableEq

namespace ZSqrt3

instance : Zero ZSqrt3 := ⟨⟨0, 0⟩⟩
instance : One ZSqrt3 := ⟨⟨1, 0⟩⟩
instance : Add ZSqrt3 := ⟨fun x y => ⟨x.a + y.a, x.b + y.b⟩⟩
instance : Neg ZSqrt3 := ⟨fun x => ⟨-x.a, -x.b⟩⟩
instance : Mul ZSqrt3 := ⟨fun x y => ⟨x.a * y.a + 3 * x.b * y.b, x.a * y.b + x.b * y.a⟩⟩

@[simp] theorem zero_a : (0 : ZSqrt3).a = 0 := rfl
@[simp] theorem zero_b : (0 : ZSqrt3).b = 0 := rfl
@[simp] theorem one_a : (1 : ZSqrt3).a = 1 := rfl
@[simp] theorem one_b : (1 : ZSqrt3).b = 0 := rfl
@[simp] theorem add_a (x y : ZSqrt3) : (x + y).a = x.a + y.a := rfl
@[simp] theorem add_b (x y : ZSqrt3) : (x + y).b = x.b + y.b := rfl
@[simp] theorem neg_a (x : ZSqrt3) : (-x).a = -x.a := rfl
@[simp] theorem neg_b (x : ZSqrt3) : (-x).b = -x.b := rfl
@[simp] theorem mul_a (x y : ZSqrt3) : (x * y).a = x.a * y.a + 3 * x.b * y.b := rfl
@[simp] theorem mul_b (x y : ZSqrt3) : (x * y).b = x.a * y.b + x.b * y.a := rfl

instance : CommRing ZSqrt3 :=
  CommRing.ofMinimalAxioms
    (add_assoc := fun x y z => by ext <;> simp <;> ring)
    (zero_add := fun x => by ext <;> simp)
    (neg_add_cancel := fun x => by ext <;> simp)
    (mul_assoc := fun x y z => by ext <;> simp <;> ring)
    (mul_comm := fun x y => by ext <;> simp <;> ring)
    (one_mul := fun x => by ext <;> simp)
    (left_distrib := fun x y z => by ext <;> simp <;> ring)

instance : Nontrivial ZSqrt3 :=
  ⟨⟨0, 1, fun h => by
    have := congr_arg ZSqrt3.a h
    norm_num at this⟩⟩

@[simp] theorem sub_a (x y : ZSqrt3) : (x - y).a = x.a - y.a := by
  rw [sub_eq_add_neg]; simp; ring
@[simp] theorem sub_b (x y : ZSqrt3) : (x - y).b = x.b - y.b := by
  rw [sub_eq_add_neg]; simp; ring

/-- The canonical generator `√3 = ⟨0, 1⟩`. -/
def sqrt3 : ZSqrt3 := ⟨0, 1⟩

@[simp] theorem sqrt3_a : sqrt3.a = 0 := rfl
@[simp] theorem sqrt3_b : sqrt3.b = 1 := rfl

theorem sqrt3_sq : sqrt3 ^ 2 = (3 : ZSqrt3) := by
  have h3 : (3 : ZSqrt3) = ⟨3, 0⟩ := by
    rw [show (3 : ZSqrt3) = 1 + 1 + 1 by norm_num]
    ext <;> simp
  rw [h3]
  ext <;> simp [sq]

/-- Embedding `ℤ →+* ℤ[√3]`. -/
def ofInt : ℤ →+* ZSqrt3 where
  toFun n := ⟨n, 0⟩
  map_one' := rfl
  map_mul' m n := by ext <;> simp
  map_zero' := rfl
  map_add' m n := by ext <;> simp

@[simp] theorem ofInt_a (n : ℤ) : (ofInt n).a = n := rfl
@[simp] theorem ofInt_b (n : ℤ) : (ofInt n).b = 0 := rfl

theorem ofInt_eq_intCast (n : ℤ) : ofInt n = (n : ZSqrt3) :=
  eq_intCast ofInt n

/-- Galois conjugation `a + b√3 ↦ a - b√3` as a ring homomorphism. -/
def conj : ZSqrt3 →+* ZSqrt3 where
  toFun z := ⟨z.a, -z.b⟩
  map_one' := by ext <;> simp
  map_mul' x y := by
    rw [ZSqrt3.ext_iff]; simp only [mul_a, mul_b]; constructor <;> ring
  map_zero' := by ext <;> simp
  map_add' x y := by
    rw [ZSqrt3.ext_iff]; simp only [add_a, add_b]; exact ⟨trivial, by ring⟩

@[simp] theorem conj_a (z : ZSqrt3) : (conj z).a = z.a := rfl
@[simp] theorem conj_b (z : ZSqrt3) : (conj z).b = -z.b := rfl

@[simp] theorem conj_conj (z : ZSqrt3) : conj (conj z) = z := by
  ext <;> simp

@[simp] theorem conj_ofInt (n : ℤ) : conj (ofInt n) = ofInt n := by
  ext <;> simp

theorem conj_sqrt3 : conj sqrt3 = -sqrt3 := by
  ext <;> simp

/-- Algebraic norm `N(a + b√3) = a^2 - 3 * b^2`. -/
def norm (z : ZSqrt3) : ℤ := z.a ^ 2 - 3 * z.b ^ 2

theorem mul_conj (z : ZSqrt3) : z * conj z = ofInt (norm z) := by
  rw [ZSqrt3.ext_iff]
  simp only [mul_a, mul_b, conj_a, conj_b, ofInt_a, ofInt_b, norm]
  constructor <;> ring

theorem conj_mul (z : ZSqrt3) : conj z * z = ofInt (norm z) := by
  rw [mul_comm, mul_conj]

theorem norm_mul (x y : ZSqrt3) : norm (x * y) = norm x * norm y := by
  dsimp [norm]; ring

theorem norm_one : norm 1 = 1 := rfl
theorem norm_zero : norm 0 = 0 := rfl

theorem norm_ofInt (n : ℤ) : norm (ofInt n) = n ^ 2 := by
  dsimp [norm]; simp

theorem norm_conj (z : ZSqrt3) : norm (conj z) = norm z := by
  dsimp [norm]; simp

theorem norm_sqrt3 : norm sqrt3 = -3 := rfl

/-- Fundamental unit `ε = 2 + √3` of `ℤ[√3]`. -/
def eps : ZSqrt3 := ⟨2, 1⟩

@[simp] theorem eps_a : eps.a = 2 := rfl
@[simp] theorem eps_b : eps.b = 1 := rfl

theorem norm_eps : norm eps = 1 := rfl

theorem eps_mul_conj : eps * conj eps = 1 := by
  rw [mul_conj, norm_eps]; rfl

theorem conj_eps_mul : conj eps * eps = 1 := by
  rw [mul_comm, eps_mul_conj]

/-- Fundamental unit bundled in `ZSqrt3ˣ`. -/
def epsUnit : ZSqrt3ˣ where
  val := eps
  inv := conj eps
  val_inv := eps_mul_conj
  inv_val := conj_eps_mul

theorem isUnit_eps : IsUnit eps := ⟨epsUnit, rfl⟩

/-- An element of `ℤ[√3]` is a unit iff its norm is `±1`. -/
theorem isUnit_iff_norm_eq_one_or_neg_one (z : ZSqrt3) :
    IsUnit z ↔ norm z = 1 ∨ norm z = -1 := by
  constructor
  · rintro ⟨u, rfl⟩
    have hmul : norm (u : ZSqrt3) * norm (↑u⁻¹ : ZSqrt3) = 1 := by
      rw [← norm_mul, u.mul_inv, norm_one]
    exact Int.eq_one_or_neg_one_of_mul_eq_one hmul
  · rintro (h | h)
    · exact ⟨⟨z, conj z, by rw [mul_conj, h]; rfl, by rw [conj_mul, h]; rfl⟩, rfl⟩
    · exact ⟨⟨z, -conj z,
        by rw [mul_neg, mul_conj, h]; ext <;> simp,
        by rw [neg_mul, conj_mul, h]; ext <;> simp⟩, rfl⟩

/-- Positive real embedding `a + b√3 ↦ a + b * Real.sqrt 3`. -/
noncomputable def embPlus : ZSqrt3 →+* ℝ where
  toFun z := (z.a : ℝ) + (z.b : ℝ) * Real.sqrt 3
  map_one' := by simp
  map_mul' x y := by
    simp only [mul_a, mul_b, Int.cast_add, Int.cast_mul, Int.cast_ofNat]
    have hsq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
    linear_combination (x.b : ℝ) * (y.b : ℝ) * (-hsq)
  map_zero' := by simp
  map_add' x y := by simp; ring

/-- Negative real embedding `a + b√3 ↦ a - b * Real.sqrt 3`. -/
noncomputable def embMinus : ZSqrt3 →+* ℝ where
  toFun z := (z.a : ℝ) - (z.b : ℝ) * Real.sqrt 3
  map_one' := by simp
  map_mul' x y := by
    simp only [mul_a, mul_b, Int.cast_add, Int.cast_mul, Int.cast_ofNat]
    have hsq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
    linear_combination (x.b : ℝ) * (y.b : ℝ) * (-hsq)
  map_zero' := by simp
  map_add' x y := by simp; ring

theorem embPlus_conj (z : ZSqrt3) : embPlus (conj z) = embMinus z := by
  dsimp [embPlus, embMinus]; simp; ring

theorem embMinus_conj (z : ZSqrt3) : embMinus (conj z) = embPlus z := by
  dsimp [embPlus, embMinus]; simp

theorem embPlus_mul_embMinus (z : ZSqrt3) : embPlus z * embMinus z = (norm z : ℝ) := by
  dsimp [embPlus, embMinus, norm]
  have hsq : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  push_cast
  linear_combination -(z.b : ℝ) ^ 2 * hsq

theorem embPlus_sqrt3 : embPlus sqrt3 = Real.sqrt 3 := by
  dsimp [embPlus, sqrt3]; simp

theorem embMinus_sqrt3 : embMinus sqrt3 = -Real.sqrt 3 := by
  dsimp [embMinus, sqrt3]; simp

theorem embPlus_eps : embPlus eps = 2 + Real.sqrt 3 := by
  dsimp [embPlus, eps]; simp

theorem embMinus_eps : embMinus eps = 2 - Real.sqrt 3 := by
  dsimp [embMinus, eps]; simp

theorem embPlus_eps_gt_one : (1 : ℝ) < embPlus eps := by
  rw [embPlus_eps]
  have hpos : (0 : ℝ) < Real.sqrt 3 := Real.sqrt_pos.mpr (by norm_num)
  linarith

theorem embPlus_injective : Function.Injective embPlus := by
  intro x y hxy
  have hzero : ((x.a - y.a : ℤ) : ℝ) + ((x.b - y.b : ℤ) : ℝ) * Real.sqrt 3 = 0 := by
    dsimp [embPlus] at hxy
    push_cast
    linarith
  have hb : x.b = y.b := by
    by_contra hne
    have hbne : ((x.b : ℝ) - (y.b : ℝ)) ≠ 0 := by
      exact_mod_cast sub_ne_zero.mpr hne
    have hq : Real.sqrt 3 = (((-(x.a - y.a) : ℤ) : ℚ) / ((x.b - y.b : ℤ) : ℚ) : ℚ) := by
      push_cast
      rw [eq_div_iff hbne]
      push_cast at hzero
      linarith
    have hirr : Irrational (Real.sqrt 3) := by
      simpa using (Nat.Prime.irrational_sqrt Nat.prime_three)
    exact hirr ⟨((-(x.a - y.a) : ℤ) : ℚ) / ((x.b - y.b : ℤ) : ℚ), hq.symm⟩
  have ha : x.a = y.a := by
    rw [hb, sub_self, Int.cast_zero, zero_mul, add_zero] at hzero
    have : x.a - y.a = 0 := by exact_mod_cast hzero
    omega
  ext <;> assumption

theorem embMinus_injective : Function.Injective embMinus := by
  intro x y hxy
  rw [← embPlus_conj, ← embPlus_conj] at hxy
  have hc := embPlus_injective hxy
  calc x = conj (conj x) := (conj_conj x).symm
    _ = conj (conj y) := by rw [hc]
    _ = y := conj_conj y

/-! ### Fundamental-Unit `ε = 2 + √3` Symmetric Balancing Theorems -/

theorem embPlus_eps_mul_embMinus_eps : embPlus eps * embMinus eps = 1 := by
  rw [embPlus_mul_embMinus, norm_eps, Int.cast_one]

theorem embPlus_eps_pos : (0 : ℝ) < embPlus eps := by
  linarith [embPlus_eps_gt_one]

theorem embMinus_eps_pos : (0 : ℝ) < embMinus eps := by
  have hmul := embPlus_eps_mul_embMinus_eps
  have hp := embPlus_eps_pos
  nlinarith

theorem embMinus_eps_lt_one : embMinus eps < 1 := by
  have hmul := embPlus_eps_mul_embMinus_eps
  have h1 := embPlus_eps_gt_one
  have hm := embMinus_eps_pos
  nlinarith

theorem embMinus_eps_eq_inv : embMinus eps = (embPlus eps)⁻¹ := by
  exact eq_inv_of_mul_eq_one_right embPlus_eps_mul_embMinus_eps

theorem embPlus_eps_pow_mul_embMinus_eps_pow (k : ℕ) :
    embPlus (eps ^ k) * embMinus (eps ^ k) = 1 := by
  rw [map_pow, map_pow, ← mul_pow, embPlus_eps_mul_embMinus_eps, one_pow]

theorem embPlus_eps_pow_mul_invariant (k : ℕ) (z : ZSqrt3) :
    embPlus (eps ^ k * z) * embMinus (eps ^ k * z) = embPlus z * embMinus z := by
  rw [map_mul, map_mul]
  calc (embPlus (eps ^ k) * embPlus z) * (embMinus (eps ^ k) * embMinus z)
      = (embPlus (eps ^ k) * embMinus (eps ^ k)) * (embPlus z * embMinus z) := by ring
    _ = embPlus z * embMinus z := by rw [embPlus_eps_pow_mul_embMinus_eps_pow, one_mul]

theorem embPlus_epsUnit_zpow (k : ℤ) :
    embPlus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) = (embPlus eps) ^ k := by
  cases k with
  | ofNat n =>
    simp [epsUnit]
  | negSucc n =>
    have hinv : embPlus ((epsUnit⁻¹ : ZSqrt3ˣ) : ZSqrt3) = (embPlus eps)⁻¹ := by
      apply eq_inv_of_mul_eq_one_left
      rw [← map_mul, show ((epsUnit⁻¹ : ZSqrt3ˣ) : ZSqrt3) * eps = 1 from epsUnit.inv_val, map_one]
    change embPlus ((((epsUnit⁻¹ : ZSqrt3ˣ) ^ (n + 1)) : ZSqrt3ˣ) : ZSqrt3) = _
    rw [Units.val_pow_eq_pow_val, map_pow, hinv, zpow_negSucc, inv_pow]

theorem embMinus_epsUnit_zpow (k : ℤ) :
    embMinus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) = (embMinus eps) ^ k := by
  cases k with
  | ofNat n =>
    simp [epsUnit]
  | negSucc n =>
    have hinv : embMinus ((epsUnit⁻¹ : ZSqrt3ˣ) : ZSqrt3) = (embMinus eps)⁻¹ := by
      apply eq_inv_of_mul_eq_one_left
      rw [← map_mul, show ((epsUnit⁻¹ : ZSqrt3ˣ) : ZSqrt3) * eps = 1 from epsUnit.inv_val, map_one]
    change embMinus ((((epsUnit⁻¹ : ZSqrt3ˣ) ^ (n + 1)) : ZSqrt3ˣ) : ZSqrt3) = _
    rw [Units.val_pow_eq_pow_val, map_pow, hinv, zpow_negSucc, inv_pow]

theorem embPlus_epsUnit_zpow_pos (k : ℤ) :
    (0 : ℝ) < embPlus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) := by
  rw [embPlus_epsUnit_zpow]
  exact zpow_pos embPlus_eps_pos k

theorem embMinus_epsUnit_zpow_pos (k : ℤ) :
    (0 : ℝ) < embMinus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) := by
  rw [embMinus_epsUnit_zpow]
  exact zpow_pos embMinus_eps_pos k

/-- Norm invariance under integer powers of the fundamental unit `ε = 2 + √3`. -/
theorem embPlus_eps_zpow_mul_embMinus_eps_zpow (k : ℤ) :
    embPlus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * embMinus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) = 1 := by
  rw [embPlus_epsUnit_zpow, embMinus_epsUnit_zpow, ← mul_zpow,
      embPlus_eps_mul_embMinus_eps, one_zpow]

theorem embPlus_eps_zpow_mul_invariant (k : ℤ) (z : ZSqrt3) :
    embPlus (((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * z) *
        embMinus (((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * z)
      = embPlus z * embMinus z := by
  rw [map_mul, map_mul]
  calc (embPlus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * embPlus z) *
          (embMinus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * embMinus z)
      = (embPlus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) *
            embMinus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3))
          * (embPlus z * embMinus z) := by ring
    _ = embPlus z * embMinus z := by rw [embPlus_eps_zpow_mul_embMinus_eps_zpow, one_mul]

theorem norm_eps_pow_mul (k : ℕ) (z : ZSqrt3) : norm (eps ^ k * z) = norm z := by
  rw [norm_mul]
  have h1 : norm (eps ^ k) = 1 := by
    induction k with
    | zero => rw [pow_zero, norm_one]
    | succ n ih => rw [pow_succ, norm_mul, ih, norm_eps, one_mul]
  rw [h1, one_mul]

theorem norm_eps_zpow_mul (k : ℤ) (z : ZSqrt3) :
    norm (((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * z) = norm z := by
  have hR : ((norm (((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * z) : ℤ) : ℝ) = (norm z : ℝ) := by
    rw [← embPlus_mul_embMinus, ← embPlus_mul_embMinus, embPlus_eps_zpow_mul_invariant]
  exact_mod_cast hR

/-- Rational invariance: the two real embeddings `ι₊, ι₋` agree on every integer `z ∈ ℤ`. -/
theorem embPlus_ofInt (z : ℤ) : embPlus (ofInt z) = (z : ℝ) := by
  dsimp [embPlus, ofInt]; simp

theorem embMinus_ofInt (z : ℤ) : embMinus (ofInt z) = (z : ℝ) := by
  dsimp [embMinus, ofInt]; simp

theorem embPlus_ofInt_eq_embMinus_ofInt (z : ℤ) :
    embPlus (ofInt z) = embMinus (ofInt z) := by
  rw [embPlus_ofInt, embMinus_ofInt]

theorem embPlus_natCast (n : ℕ) : embPlus (n : ZSqrt3) = (n : ℝ) := by
  simp

theorem embMinus_natCast (n : ℕ) : embMinus (n : ZSqrt3) = (n : ℝ) := by
  simp

theorem embPlus_natCast_eq_embMinus_natCast (n : ℕ) :
    embPlus (n : ZSqrt3) = embMinus (n : ZSqrt3) := by
  rw [embPlus_natCast, embMinus_natCast]

/-- Opposite logarithmic unit shifts cancel identically across `(ι₊, ι₋)`. -/
theorem log_eps_zpow_balance (k : ℤ) :
    Real.log (embPlus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3))
      + Real.log (embMinus ((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3)) = 0 := by
  rw [← Real.log_mul (embPlus_epsUnit_zpow_pos k).ne' (embMinus_epsUnit_zpow_pos k).ne',
      embPlus_eps_zpow_mul_embMinus_eps_zpow, Real.log_one]

/-- Symmetric embedding averaging of `log |z|` is strictly invariant under `ε^k`-scaling. -/
theorem symmetric_emb_log_avg_eps_zpow_invariant (k : ℤ) (z : ZSqrt3)
    (hp : 0 < embPlus z) (hm : 0 < embMinus z) :
    (1 / 2 : ℝ) * (Real.log (embPlus (((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * z))
      + Real.log (embMinus (((epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) * z)))
      = (1 / 2 : ℝ) * (Real.log (embPlus z) + Real.log (embMinus z)) := by
  rw [map_mul, map_mul,
      Real.log_mul (embPlus_epsUnit_zpow_pos k).ne' hp.ne',
      Real.log_mul (embMinus_epsUnit_zpow_pos k).ne' hm.ne']
  linarith [log_eps_zpow_balance k]

end ZSqrt3

/-- Special linear group `SL₂(ℤ[√3])` as 2×2 matrices over `ZSqrt3` with determinant `1`. -/
structure SL2ZSqrt3 where
  mat : Matrix (Fin 2) (Fin 2) ZSqrt3
  det_eq_one : mat.det = 1

namespace SL2ZSqrt3

@[ext]
theorem ext {g h : SL2ZSqrt3} (hmat : g.mat = h.mat) : g = h := by
  cases g; cases h; cases hmat; rfl

private theorem det_two (m : Matrix (Fin 2) (Fin 2) ZSqrt3) :
    m.det = m 0 0 * m 1 1 - m 0 1 * m 1 0 := Matrix.det_fin_two m

def one : SL2ZSqrt3 := ⟨1, Matrix.det_one⟩

def mul (g h : SL2ZSqrt3) : SL2ZSqrt3 :=
  ⟨g.mat * h.mat, by rw [Matrix.det_mul, g.det_eq_one, h.det_eq_one, mul_one]⟩

def inv (g : SL2ZSqrt3) : SL2ZSqrt3 :=
  ⟨!![g.mat 1 1, -g.mat 0 1; -g.mat 1 0, g.mat 0 0], by
    rw [det_two]
    have hd := g.det_eq_one
    rw [det_two] at hd
    simp only [Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.empty_val']
    linear_combination hd⟩

def neg (g : SL2ZSqrt3) : SL2ZSqrt3 :=
  ⟨-g.mat, by
    rw [det_two]
    have hd := g.det_eq_one
    rw [det_two] at hd
    simp only [Matrix.neg_apply]
    linear_combination hd⟩

instance : One SL2ZSqrt3 := ⟨one⟩
instance : Mul SL2ZSqrt3 := ⟨mul⟩
instance : Inv SL2ZSqrt3 := ⟨inv⟩
instance : Neg SL2ZSqrt3 := ⟨neg⟩

@[simp] theorem one_mat : (1 : SL2ZSqrt3).mat = 1 := rfl
@[simp] theorem mul_mat (g h : SL2ZSqrt3) : (g * h).mat = g.mat * h.mat := rfl
@[simp] theorem inv_mat (g : SL2ZSqrt3) :
    (g⁻¹).mat = !![g.mat 1 1, -g.mat 0 1; -g.mat 1 0, g.mat 0 0] := rfl
@[simp] theorem neg_mat (g : SL2ZSqrt3) : (-g).mat = -g.mat := rfl

theorem mul_assoc (g h k : SL2ZSqrt3) : g * h * k = g * (h * k) := by
  apply ext; simp [Matrix.mul_assoc]

theorem one_mul (g : SL2ZSqrt3) : 1 * g = g := by
  apply ext; simp

theorem mul_one (g : SL2ZSqrt3) : g * 1 = g := by
  apply ext; simp

theorem mul_inv_cancel (g : SL2ZSqrt3) : g * g⁻¹ = 1 := by
  apply ext
  funext i j
  have hd := g.det_eq_one
  rw [det_two] at hd
  rw [mul_mat, inv_mat, one_mat, Matrix.mul_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> simp
  · linear_combination hd
  · ring
  · ring
  · linear_combination hd

theorem inv_mul_cancel (g : SL2ZSqrt3) : g⁻¹ * g = 1 := by
  apply ext
  funext i j
  have hd := g.det_eq_one
  rw [det_two] at hd
  rw [mul_mat, inv_mat, one_mat, Matrix.mul_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> simp
  · linear_combination hd
  · ring
  · ring
  · linear_combination hd

instance : Group SL2ZSqrt3 where
  mul_assoc := mul_assoc
  one_mul := one_mul
  mul_one := mul_one
  inv_mul_cancel := inv_mul_cancel

/-- Flag rotation matrix `!![-e, 1; -1, 0] ∈ SL₂(ℤ[√3])`. -/
def flagRot (e : ZSqrt3) : SL2ZSqrt3 :=
  ⟨!![-e, 1; -1, 0], by rw [det_two]; simp⟩

/-- Order-12 rotation in `SL₂(ℤ[√3])` corresponding to `e = -√3` (`ζ₁₂ + ζ₁₂⁻¹ = √3`). -/
def rot12 : SL2ZSqrt3 := flagRot (-ZSqrt3.sqrt3)

theorem rot12_mat : rot12.mat = !![ZSqrt3.sqrt3, 1; -1, 0] := by
  funext i j; fin_cases i <;> fin_cases j <;> simp [rot12, flagRot]

/-- Dihedral reflection `refl12 ∈ GL₂(ℤ[√3])` (`det = -1`). -/
def refl12 : Matrix (Fin 2) (Fin 2) ZSqrt3 := !![1, 0; -ZSqrt3.sqrt3, -1]

/-- Hyperbolic scaling matrix `diag(ε, conj ε) ∈ SL₂(ℤ[√3])` from `ε = 2 + √3`. -/
def scaleEps : SL2ZSqrt3 :=
  ⟨!![ZSqrt3.eps, 0; 0, ZSqrt3.conj ZSqrt3.eps], by
    rw [det_two]; simp [ZSqrt3.eps_mul_conj]⟩

theorem scaleEps_pow_mat (k : ℤ) :
    (scaleEps ^ k).mat =
      !![((ZSqrt3.epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3), 0;
         0, ZSqrt3.conj ((ZSqrt3.epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3)] := by
  cases k with
  | ofNat n =>
    induction n with
    | zero =>
      simp only [Int.ofNat_eq_natCast, Nat.cast_zero, zpow_zero, one_mat, Units.val_one, map_one]
      funext i j; fin_cases i <;> fin_cases j <;> simp
    | succ m ih =>
      simp only [Int.ofNat_eq_natCast] at ih ⊢
      have hsucc : (scaleEps ^ ((m + 1 : ℕ) : ℤ)) = scaleEps ^ (m : ℤ) * scaleEps := by
        rw [Nat.cast_add, Nat.cast_one, zpow_add_one]
      have hu : (((ZSqrt3.epsUnit ^ ((m + 1 : ℕ) : ℤ) : ZSqrt3ˣ) : ZSqrt3))
          = ((ZSqrt3.epsUnit ^ (m : ℤ) : ZSqrt3ˣ) : ZSqrt3) * ZSqrt3.eps := by
        rw [Nat.cast_add, Nat.cast_one, zpow_add_one, Units.val_mul]; rfl
      rw [hsucc, mul_mat, ih, hu]
      funext i j
      rw [Matrix.mul_apply, Fin.sum_univ_two]
      fin_cases i <;> fin_cases j <;> simp [scaleEps, map_mul]
  | negSucc n =>
    have hinv_mat : (scaleEps⁻¹).mat =
        !![ZSqrt3.conj ZSqrt3.eps, 0; 0, ZSqrt3.eps] := by
      rw [inv_mat]
      funext i j; fin_cases i <;> fin_cases j <;> simp [scaleEps]
    have hpow : ∀ m : ℕ, (scaleEps⁻¹ ^ m).mat =
        !![ZSqrt3.conj ZSqrt3.eps ^ m, 0; 0, ZSqrt3.eps ^ m] := by
      intro m
      induction m with
      | zero =>
        funext i j; fin_cases i <;> fin_cases j <;> simp
      | succ m ih =>
        rw [pow_succ, mul_mat, ih, hinv_mat]
        funext i j
        rw [Matrix.mul_apply, Fin.sum_univ_two]
        fin_cases i <;> fin_cases j <;> simp [pow_succ]
    rw [zpow_negSucc, ← inv_pow, hpow (n + 1), zpow_negSucc]
    have hval : (((ZSqrt3.epsUnit ^ (n + 1))⁻¹ : ZSqrt3ˣ) : ZSqrt3) = ZSqrt3.conj ZSqrt3.eps ^ (n + 1) := by
      rw [← inv_pow, Units.val_pow_eq_pow_val]; rfl
    rw [hval, map_pow, ZSqrt3.conj_conj]

theorem scaleEps_diag_balance (k : ℤ) :
    ZSqrt3.embPlus ((scaleEps ^ k).mat 0 0) * ZSqrt3.embMinus ((scaleEps ^ k).mat 0 0) = 1 := by
  rw [scaleEps_pow_mat]
  simpa using ZSqrt3.embPlus_eps_zpow_mul_embMinus_eps_zpow k

/-- Goormaghtigh `m = 3, n = 2t` solution predicate (verbatim from `t14_t18_d12_sieve_closed.lean`). -/
def IsSol (t x y : ℕ) : Prop :=
  2 ≤ y ∧ 2 ≤ x ∧ (x ^ 2 + x + 1) * (y - 1) = y ^ (2 * t) - 1

/-- `D₁₂` cover parameter `T = 4 * y^(2*t)` (Sign Pattern B: `T - S = C`). -/
def d12T (t y : ℕ) : ℕ := 4 * y ^ (2 * t)

/-- `D₁₂` free-fibre parameter `S = (y - 1) * (2*x + 1)^2`. -/
def d12S (x y : ℕ) : ℕ := (y - 1) * (2 * x + 1) ^ 2

/-- `D₁₂` cusp parameter `C = 3*y + 1`. -/
def d12C (y : ℕ) : ℕ := 3 * y + 1

theorem d12T_eq_add {t x y : ℕ} (h : IsSol t x y) :
    d12T t y = d12S x y + d12C y := by
  rcases h with ⟨hy, _, heq⟩
  have h1 : 1 ≤ y := by omega
  have hpow : 1 ≤ y ^ (2 * t) := Nat.one_le_pow (2 * t) y (by omega)
  dsimp [d12T, d12S, d12C]
  zify [h1, hpow] at heq ⊢
  linear_combination -4 * heq

theorem d12T_sub_S {t x y : ℕ} (h : IsSol t x y) :
    d12T t y - d12S x y = d12C y := by
  have heq := d12T_eq_add h
  omega

theorem d12S_pos {x y : ℕ} (hy : 2 ≤ y) : 0 < d12S x y := by
  dsimp [d12S]
  exact Nat.mul_pos (by omega) (by positivity)

theorem d12C_pos (y : ℕ) : 0 < d12C y := by
  dsimp [d12C]; omega

theorem d12T_pos {t y : ℕ} (hy : 2 ≤ y) : 0 < d12T t y := by
  dsimp [d12T]; positivity

theorem d12S_lt_d12T {t x y : ℕ} (h : IsSol t x y) : d12S x y < d12T t y := by
  have heq := d12T_eq_add h
  have hc := d12C_pos y
  omega

/-- The `D₁₂` cover polynomial `F(U) = 4 * C * (U^6 - 1) - T * U^12` over any commutative ring `R`. -/
def d12Poly {R : Type*} [CommRing R] (T C U : R) : R :=
  4 * C * (U ^ 6 - 1) - T * U ^ 12

theorem d12Poly_complete_square {R : Type*} [CommRing R] (T S C U : R) (hTSC : T = S + C) :
    T * d12Poly T C U = -((T * U ^ 6 - 2 * C) ^ 2 + 4 * C * S) := by
  dsimp [d12Poly]
  rw [hTSC]
  ring

theorem d12Poly_at_sixth_root {R : Type*} [CommRing R] (T C U : R) (hU : U ^ 6 = 1) :
    d12Poly T C U = -T := by
  dsimp [d12Poly]
  have h12 : U ^ 12 = 1 := by
    rw [show (12 : ℕ) = 6 * 2 by rfl, pow_mul, hU, one_pow]
  rw [hU, h12]
  ring

theorem d12Poly_at_zero {R : Type*} [CommRing R] (T C : R) :
    d12Poly T C 0 = -4 * C := by
  dsimp [d12Poly]; ring

theorem d12Poly_goorm_identity {R : Type*} [CommRing R] {t x y : ℕ} (h : IsSol t x y) (U : R) :
    (d12T t y : R) * d12Poly (d12T t y : R) (d12C y : R) U =
      -(((d12T t y : R) * U ^ 6 - 2 * (d12C y : R)) ^ 2 + 4 * (d12C y : R) * (d12S x y : R)) := by
  apply d12Poly_complete_square
  have heq : (d12T t y : R) = ((d12S x y + d12C y : ℕ) : R) := congrArg Nat.cast (d12T_eq_add h)
  simpa using heq

end SL2ZSqrt3

open SL2ZSqrt3

/-! ### Verbatim Mirror of Local Defect, Active Sum, Band Parameters & `D12SpectralHyp` -/

/-- Free-fibre local defect `Δ_p` at `p ∣ S` (`2612.03212v2` Table 4):
`1/2` if `v_p(S) = 1`, `0` if `v_p(S) ≥ 2` (or `= 0`). -/
noncomputable def deltaFree (s : ℕ) : ℝ := if s = 1 then 1 / 2 else 0

/-- Cusp local defect `Δ_p` at `p ∣ C` (`2612.03212v2` Table 4):
`max(0, 1 - κ_p / 12)` for `κ_p ≥ 1`, and `0` when `κ_p = 0`. -/
noncomputable def deltaCusp (κ : ℕ) : ℝ := if κ = 0 then 0 else max 0 (1 - (κ : ℝ) / 12)

/-- On Branch A (`4 ∣ y`), `m_2 = v_2(T)` is even (`≥ 50` for `t ≥ 12`), so `q_2 = 1`
and the `p = 2` active shortfall `β_2` is identically `0`. -/
noncomputable def beta2OfVal (Y : ℝ) (m2 : ℕ) : ℝ :=
  if Even m2 then 0 else Y * Real.log 2

/-- Exact active prime sum over `y.primeFactors` on Branch A (`12 ∣ y`):
at `p ≥ 5` the weight is `v_p(T)/2 = t * v_p(y)`, at `p = 2` it is `v_2(T)/2 - 1 = t * v_2(y)`
(so `β_2 = 0`), and at `p = 3` it is `v_3(T)/2 - 1 = t * v_3(y) - 1` (so `β_3 = Y * log 3`). -/
noncomputable def d12ActivePrimeSum (Y : ℝ) (t y : ℕ) : ℝ :=
  ∑ p ∈ y.primeFactors,
    (((padicValNat p (d12T t y) : ℝ) / 2 - (if p = 2 ∨ p = 3 then 1 else 0)) * Y)
      * Real.log (p : ℝ)

noncomputable section

/-- Safe upper bound on `θ_exact(b_n/a_n)` (rounded UP to `10^{-4}`) — verbatim mirror
of `drafts/t14_t18_d12_sieve_closed.lean`. -/
def d12ThetaSafe : ℕ → ℝ
  | 14 => -9324 / 10000
  | 15 => -9322 / 10000
  | 16 => -9321 / 10000
  | 17 => -9319 / 10000
  | 18 => -9318 / 10000
  | _  => 0

def d12Q (t : ℕ) : ℝ := 1 - 2 / (2 * (t : ℝ))
def d12QQ (t : ℕ) : ℝ := d12Q t * (2 - d12Q t)
def d12Cm (t : ℕ) : ℝ := 2 / d12QQ t
def d12B (t : ℕ) : ℝ := 1 + Real.sqrt (1 - 1 / d12Cm t)
def d12A (t : ℕ) : ℝ := 1 / (d12Cm t * d12B t)
def d12R (t : ℕ) : ℝ := 1 / d12A t - 1 / d12B t
def d12Y (t : ℕ) : ℝ := 2 - 2 / d12B t
def d12C0 (t : ℕ) : ℝ := d12R t * (2 * Real.log 12 + Real.log (d12B t / d12A t) + 4 * d12ThetaSafe t)
def d12Beta3 (t : ℕ) : ℝ := d12Y t * Real.log 3
def d12MMinSq (t : ℕ) : ℝ := ((16 / 3 : ℝ) * (2000 : ℝ) ^ (2 * t - 1)) ^ (1 / 6 : ℝ)
def d12EpsInf (t : ℕ) : ℝ :=
  (11 / 12 : ℝ) * d12R t * Real.log (3 + 1 / 2000 : ℝ)
    + (d12R t / 6) * Real.log 4
    + d12R t * Real.log (1 + 1 / d12MMinSq t)

/-- Left-hand coefficient `(6 * Y_n / R_n - 1) * (2t) - 17` multiplying `log y` — verbatim mirror. -/
def d12Margin (t : ℕ) : ℝ :=
  (6 * d12Y t / d12R t - 1) * (2 * (t : ℝ)) - 17

/-- Right-hand constant `(12 / R_n) * (C_0 + β_3 + ε_∞)` (`β_2 = 0` on Branch A `4 ∣ y`) — verbatim mirror. -/
def d12Rhs (t : ℕ) : ℝ :=
  (12 / d12R t) * (d12C0 t + d12Beta3 t + d12EpsInf t)

/-- Verbatim mirror of `D12SpectralHyp` from `drafts/t14_t18_d12_sieve_closed.lean`.
**OPEN external hypothesis** — does NOT close `R1.H2` until `D12FixedIntervalSpectralInequality`
is proved. -/
def D12SpectralHyp (t : ℕ) : Prop :=
  ∀ x y : ℕ, IsSol t x y → 12 ∣ y → 2000 < y →
    d12Margin t * Real.log y ≤ d12Rhs t

/-- Actual spectral separation parameter `M^2 = ((√S + √T)^2 / C)^(1/6)` for `(t, x, y)`. -/
def d12MSq (t x y : ℕ) : ℝ :=
  ((Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)) ^ 2 / (d12C y : ℝ)) ^ (1 / 6 : ℝ)

/-- Verbatim mirror of `D12GlobalSpectralBound` from `drafts/d12_spectral_core.lean`.
**OPEN analytic leaf** — does NOT close `R1.H2` until `D12FixedIntervalSpectralInequality`
is proved. -/
def D12GlobalSpectralBound (t : ℕ) : Prop :=
  ∀ x y : ℕ, IsSol t x y → 12 ∣ y → 2000 < y →
    d12ActivePrimeSum (d12Y t) t y ≤
      d12C0 t
        + beta2OfVal (d12Y t) (padicValNat 2 (d12T t y))
        + d12R t * (∑ p ∈ (d12S x y).primeFactors,
            deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ))
        + d12R t * (∑ p ∈ (d12C y).primeFactors,
            deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ))
        + 2 * d12R t * ((1 / 12 : ℝ) * Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)))
        + d12R t * Real.log (1 + 1 / d12MSq t x y)

end -- noncomputable section

/-! ## Section 2: `D12Band` Structure & Parameter Positivity/Ordering Lemmas -/

/-- Optimal fixed-interval `D₁₂` band parameters at `m = n = 2t`.

Note on exact range: in `d12_spectral_core.lean` and `t14_t18_d12_sieve_closed.lean`,
the band ratio is `d12Q t = 1 - 2 / (2 * t) = 1 - 1 / t`, which lies in `(0, 1)`
(specifically `11/12 ≤ d12Q t < 1` for `t ≥ 12`), while the spectral scaling parameters
satisfy `2 < d12Cm t` and `1 < d12B t / d12A t`. -/
structure D12Band where
  /-- Band ratio `q_n = 1 - 2/n ∈ (0, 1)`. -/
  q : ℝ
  hq_pos : 0 < q
  hq_lt_one : q < 1
  /-- Spectral parameter `C_m = 2 / (q * (2 - q)) > 2`. -/
  cm : ℝ
  hcm : 2 < cm
  /-- Endpoint ratio `b_n / a_n = C_m * b_n^2 > 1`. -/
  ba : ℝ
  hba : 1 < ba
  /-- Safe upper bound on `θ_exact(b_n / a_n)`. -/
  thetaSafe : ℝ
  /-- Normalizing constant `R_n = 1 / a_n - 1 / b_n > 0`. -/
  R : ℝ
  hR_pos : 0 < R
  /-- Spectral slope `Y_n = 2 - 2 / b_n ∈ (0, 1)`. -/
  Y : ℝ
  hY_pos : 0 < Y
  hY_lt_one : Y < 1
  /-- Constant term `C_0 = R_n * (2 log 12 + log(b_n / a_n) + 4 θ_safe)`. -/
  C0 : ℝ

theorem d12Q_pos {t : ℕ} (ht : 2 ≤ t) : 0 < d12Q t := by
  have htR : (2 : ℝ) ≤ (t : ℝ) := by exact_mod_cast ht
  dsimp [d12Q]
  have : 2 / (2 * (t : ℝ)) ≤ 1 / 2 := by
    rw [div_le_div_iff₀ (by linarith) (by norm_num)]
    linarith
  linarith

theorem d12Q_lt_one {t : ℕ} (ht : 2 ≤ t) : d12Q t < 1 := by
  have htR : (2 : ℝ) ≤ (t : ℝ) := by exact_mod_cast ht
  dsimp [d12Q]
  have : 0 < 2 / (2 * (t : ℝ)) := by positivity
  linarith

theorem d12Q_ge_eleven_twelfths {t : ℕ} (ht : 12 ≤ t) : (11 / 12 : ℝ) ≤ d12Q t := by
  have htR : (12 : ℝ) ≤ (t : ℝ) := by exact_mod_cast ht
  dsimp [d12Q]
  have : 2 / (2 * (t : ℝ)) ≤ 1 / 12 := by
    rw [div_le_div_iff₀ (by linarith) (by norm_num)]
    linarith
  linarith

theorem d12QQ_pos {t : ℕ} (ht : 2 ≤ t) : 0 < d12QQ t := by
  have h1 := d12Q_pos ht
  have h2 := d12Q_lt_one ht
  dsimp [d12QQ]; nlinarith

theorem d12QQ_lt_one {t : ℕ} (ht : 2 ≤ t) : d12QQ t < 1 := by
  have h2 := d12Q_lt_one ht
  dsimp [d12QQ]
  have : 0 < (1 - d12Q t) ^ 2 := sq_pos_of_pos (by linarith)
  nlinarith

theorem d12Cm_gt_two {t : ℕ} (ht : 2 ≤ t) : 2 < d12Cm t := by
  have hqq_pos := d12QQ_pos ht
  have hqq_lt1 := d12QQ_lt_one ht
  dsimp [d12Cm]
  rw [lt_div_iff₀ hqq_pos]
  linarith

theorem d12B_gt_one {t : ℕ} (ht : 2 ≤ t) : 1 < d12B t := by
  have hcm := d12Cm_gt_two ht
  have harg_pos : 0 < 1 - 1 / d12Cm t := by
    have : 1 / d12Cm t < 1 / 2 := one_div_lt_one_div_of_lt (by norm_num) hcm
    linarith
  dsimp [d12B]
  linarith [Real.sqrt_pos.mpr harg_pos]

theorem d12B_lt_two {t : ℕ} (ht : 2 ≤ t) : d12B t < 2 := by
  have hcm := d12Cm_gt_two ht
  have h1 : 1 - 1 / d12Cm t < 1 := by
    have : 0 < 1 / d12Cm t := by positivity
    linarith
  have hsq : Real.sqrt (1 - 1 / d12Cm t) < 1 := by
    calc Real.sqrt (1 - 1 / d12Cm t)
        < Real.sqrt 1 := Real.sqrt_lt_sqrt (by
          have : 1 / d12Cm t < 1 / 2 := one_div_lt_one_div_of_lt (by norm_num) hcm
          linarith) h1
      _ = 1 := Real.sqrt_one
  dsimp [d12B]; linarith

theorem d12A_pos {t : ℕ} (ht : 2 ≤ t) : 0 < d12A t := by
  have hcm := d12Cm_gt_two ht
  have hb := d12B_gt_one ht
  dsimp [d12A]; positivity

theorem d12B_div_d12A_eq {t : ℕ} (ht : 2 ≤ t) :
    d12B t / d12A t = d12Cm t * d12B t ^ 2 := by
  have hcm : d12Cm t ≠ 0 := by linarith [d12Cm_gt_two ht]
  have hb : d12B t ≠ 0 := by linarith [d12B_gt_one ht]
  dsimp [d12A]
  field_simp [hcm, hb]

theorem d12B_div_d12A_gt_one {t : ℕ} (ht : 2 ≤ t) : 1 < d12B t / d12A t := by
  rw [d12B_div_d12A_eq ht]
  have hcm := d12Cm_gt_two ht
  have hb := d12B_gt_one ht
  nlinarith

theorem d12A_lt_d12B {t : ℕ} (ht : 2 ≤ t) : d12A t < d12B t := by
  have ha := d12A_pos ht
  have hba := d12B_div_d12A_gt_one ht
  rw [lt_div_iff₀ ha] at hba
  linarith

theorem d12R_pos {t : ℕ} (ht : 2 ≤ t) : 0 < d12R t := by
  have hcm := d12Cm_gt_two ht
  have hb := d12B_gt_one ht
  have ha_eq : 1 / d12A t = d12Cm t * d12B t := by
    dsimp [d12A]; field_simp
  have h1 : 1 / d12B t < 1 := by rw [div_lt_one (by linarith)]; exact hb
  have h2 : (1 : ℝ) < d12Cm t * d12B t := by nlinarith
  dsimp [d12R]
  rw [ha_eq]
  linarith

theorem d12Y_pos {t : ℕ} (ht : 2 ≤ t) : 0 < d12Y t := by
  have hb := d12B_gt_one ht
  have hlt : 2 / d12B t < 2 := by
    rw [div_lt_iff₀ (by linarith)]; linarith
  dsimp [d12Y]; linarith

theorem d12Y_lt_one {t : ℕ} (ht : 2 ≤ t) : d12Y t < 1 := by
  have hb_pos : 0 < d12B t := by linarith [d12B_gt_one ht]
  have hb_lt2 := d12B_lt_two ht
  have hgt : 1 < 2 / d12B t := by
    rw [lt_div_iff₀ hb_pos]; linarith
  dsimp [d12Y]; linarith

theorem d12MMinSq_pos (t : ℕ) : 0 < d12MMinSq t := by
  dsimp [d12MMinSq]; positivity

/-- Canonical instantiation of `D12Band` at `m = n = 2t` for any `t ≥ 12`. -/
noncomputable def d12Band (t : ℕ) (ht : 12 ≤ t) : D12Band where
  q := d12Q t
  hq_pos := d12Q_pos (by omega)
  hq_lt_one := d12Q_lt_one (by omega)
  cm := d12Cm t
  hcm := d12Cm_gt_two (by omega)
  ba := d12B t / d12A t
  hba := d12B_div_d12A_gt_one (by omega)
  thetaSafe := d12ThetaSafe t
  R := d12R t
  hR_pos := d12R_pos (by omega)
  Y := d12Y t
  hY_pos := d12Y_pos (by omega)
  hY_lt_one := d12Y_lt_one (by omega)
  C0 := d12C0 t

@[simp] theorem d12Band_q (t : ℕ) (ht : 12 ≤ t) : (d12Band t ht).q = d12Q t := rfl
@[simp] theorem d12Band_cm (t : ℕ) (ht : 12 ≤ t) : (d12Band t ht).cm = d12Cm t := rfl
@[simp] theorem d12Band_ba (t : ℕ) (ht : 12 ≤ t) : (d12Band t ht).ba = d12B t / d12A t := rfl
@[simp] theorem d12Band_thetaSafe (t : ℕ) (ht : 12 ≤ t) :
    (d12Band t ht).thetaSafe = d12ThetaSafe t := rfl
@[simp] theorem d12Band_R (t : ℕ) (ht : 12 ≤ t) : (d12Band t ht).R = d12R t := rfl
@[simp] theorem d12Band_Y (t : ℕ) (ht : 12 ≤ t) : (d12Band t ht).Y = d12Y t := rfl
@[simp] theorem d12Band_C0 (t : ℕ) (ht : 12 ≤ t) : (d12Band t ht).C0 = d12C0 t := rfl

theorem d12Band_C0_formula (t : ℕ) (ht : 12 ≤ t) :
    (d12Band t ht).C0 =
      (d12Band t ht).R *
        (2 * Real.log 12 + Real.log (d12Band t ht).ba + 4 * (d12Band t ht).thetaSafe) := rfl

/-! ## Section 3: Symmetric Embedding Averaging of Archimedean Height over `(ι₊, ι₋)` -/

noncomputable section

/-- Homogeneous `M²` separation parameter evaluated under a real embedding `emb : ZSqrt3 →+* ℝ`. -/
def d12MSqOfEmb (emb : ZSqrt3 →+* ℝ) (t x y : ℕ) : ℝ :=
  ((Real.sqrt (emb (d12S x y : ZSqrt3)) + Real.sqrt (emb (d12T t y : ZSqrt3))) ^ 2
      / emb (d12C y : ZSqrt3)) ^ (1 / 6 : ℝ)

/-- Archimedean height term evaluated under a real embedding `emb : ZSqrt3 →+* ℝ` and
unit scaling factor `u : ZSqrt3`. -/
def d12ArchHeightScaledOfEmb (emb : ZSqrt3 →+* ℝ) (u : ZSqrt3) (R : ℝ) (t x y : ℕ) : ℝ :=
  2 * R * ((1 / 12 : ℝ) *
      Real.log (Real.sqrt (emb (u * (d12S x y : ZSqrt3)))
        + Real.sqrt (emb (u * (d12T t y : ZSqrt3)))))
    + R * Real.log (1 + 1 /
        (((Real.sqrt (emb (u * (d12S x y : ZSqrt3)))
            + Real.sqrt (emb (u * (d12T t y : ZSqrt3)))) ^ 2
          / emb (u * (d12C y : ZSqrt3))) ^ (1 / 6 : ℝ)))

theorem d12MSqOfEmb_plus_eq (t x y : ℕ) :
    d12MSqOfEmb ZSqrt3.embPlus t x y = d12MSq t x y := by
  dsimp [d12MSqOfEmb, d12MSq]
  simp only [ZSqrt3.embPlus_natCast]

theorem d12MSqOfEmb_minus_eq (t x y : ℕ) :
    d12MSqOfEmb ZSqrt3.embMinus t x y = d12MSq t x y := by
  dsimp [d12MSqOfEmb, d12MSq]
  simp only [ZSqrt3.embMinus_natCast]

/-- Scaling the homogeneous triple `(S, T, C)` by any positive `emb u` leaves `M²` unchanged. -/
theorem d12MSq_unit_invariant (emb : ZSqrt3 →+* ℝ) {u : ZSqrt3} (hu : 0 < emb u)
    (t x y : ℕ) :
    (((Real.sqrt (emb (u * (d12S x y : ZSqrt3)))
          + Real.sqrt (emb (u * (d12T t y : ZSqrt3)))) ^ 2
        / emb (u * (d12C y : ZSqrt3))) ^ (1 / 6 : ℝ))
      = d12MSqOfEmb emb t x y := by
  dsimp [d12MSqOfEmb]
  congr 1
  rw [map_mul, map_mul, map_mul, Real.sqrt_mul hu.le, Real.sqrt_mul hu.le]
  have hsum : Real.sqrt (emb u) * Real.sqrt (emb (d12S x y : ZSqrt3))
      + Real.sqrt (emb u) * Real.sqrt (emb (d12T t y : ZSqrt3))
      = Real.sqrt (emb u) *
        (Real.sqrt (emb (d12S x y : ZSqrt3)) + Real.sqrt (emb (d12T t y : ZSqrt3))) := by
    ring
  rw [hsum, mul_pow, Real.sq_sqrt hu.le]
  exact mul_div_mul_left _ _ hu.ne'

/-- Under `ε^k`-scaling in a single positive embedding `emb`, the archimedean height shifts
by exactly `(R / 12) * log (emb (ε^k))` (and `M²` is completely unchanged). -/
theorem d12ArchHeightScaledOfEmb_eq (emb : ZSqrt3 →+* ℝ) {u : ZSqrt3} (hu : 0 < emb u)
    (R : ℝ) {t x y : ℕ} (hy : 2 ≤ y) :
    d12ArchHeightScaledOfEmb emb u R t x y =
      2 * R * ((1 / 12 : ℝ) *
          Real.log (Real.sqrt (emb (d12S x y : ZSqrt3)) + Real.sqrt (emb (d12T t y : ZSqrt3))))
        + R * Real.log (1 + 1 / d12MSqOfEmb emb t x y)
        + (R / 12) * Real.log (emb u) := by
  dsimp [d12ArchHeightScaledOfEmb]
  rw [d12MSq_unit_invariant emb hu t x y]
  rw [map_mul, map_mul, Real.sqrt_mul hu.le, Real.sqrt_mul hu.le]
  have hsum : Real.sqrt (emb u) * Real.sqrt (emb (d12S x y : ZSqrt3))
      + Real.sqrt (emb u) * Real.sqrt (emb (d12T t y : ZSqrt3))
      = Real.sqrt (emb u) *
        (Real.sqrt (emb (d12S x y : ZSqrt3)) + Real.sqrt (emb (d12T t y : ZSqrt3))) := by
    ring
  have hpos_T : 0 < Real.sqrt (emb (d12T t y : ZSqrt3)) := by
    apply Real.sqrt_pos.mpr
    rw [map_natCast]
    exact_mod_cast d12T_pos hy
  have hpos_ST : 0 < Real.sqrt (emb (d12S x y : ZSqrt3)) + Real.sqrt (emb (d12T t y : ZSqrt3)) := by
    have : 0 ≤ Real.sqrt (emb (d12S x y : ZSqrt3)) := Real.sqrt_nonneg _
    linarith
  rw [hsum, Real.log_mul (Real.sqrt_pos.mpr hu).ne' hpos_ST.ne', Real.log_sqrt hu.le]
  ring

/-- **Symmetric embedding averaging theorem (zero extra `log(2 + √3)` loss)**:
For ANY integer power `k : ℤ` of the fundamental unit `ε = 2 + √3`, averaging the
archimedean height of `(ε^k * S, ε^k * T, ε^k * C)` over the two real embeddings `ι₊, ι₋`
cancels `±(R/12) * k * log(2 + √3)` identically and recovers the exact unscaled rational
archimedean height `2 * R * ((1/12) * log(√S + √T)) + R * log(1 + 1/M^2)`. -/
theorem symmetric_archHeight_eps_zpow_avg (k : ℤ) (R : ℝ) {t x y : ℕ} (hy : 2 ≤ y) :
    (1 / 2 : ℝ) *
        (d12ArchHeightScaledOfEmb ZSqrt3.embPlus ((ZSqrt3.epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) R t x y
          + d12ArchHeightScaledOfEmb ZSqrt3.embMinus ((ZSqrt3.epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3) R t x y)
      = 2 * R * ((1 / 12 : ℝ) * Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)))
        + R * Real.log (1 + 1 / d12MSq t x y) := by
  rw [d12ArchHeightScaledOfEmb_eq ZSqrt3.embPlus (ZSqrt3.embPlus_epsUnit_zpow_pos k) R hy,
      d12ArchHeightScaledOfEmb_eq ZSqrt3.embMinus (ZSqrt3.embMinus_epsUnit_zpow_pos k) R hy,
      d12MSqOfEmb_plus_eq, d12MSqOfEmb_minus_eq]
  simp only [ZSqrt3.embPlus_natCast, ZSqrt3.embMinus_natCast]
  have hbal := ZSqrt3.log_eps_zpow_balance k
  linear_combination (R / 24) * hbal

/-- Specialization at `k = 0`: rational `S, T, C` have identical heights at `ι₊` and `ι₋`
and zero `log(2 + √3)` loss. -/
theorem symmetric_archHeight_eq_rational (R : ℝ) {t x y : ℕ} (hy : 2 ≤ y) :
    (1 / 2 : ℝ) *
        (d12ArchHeightScaledOfEmb ZSqrt3.embPlus 1 R t x y
          + d12ArchHeightScaledOfEmb ZSqrt3.embMinus 1 R t x y)
      = 2 * R * ((1 / 12 : ℝ) * Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)))
        + R * Real.log (1 + 1 / d12MSq t x y) := by
  simpa using symmetric_archHeight_eps_zpow_avg 0 R (t := t) (x := x) hy

end -- noncomputable section

/-! ## Section 4: Branch A Prime Partition & Exact Local Valuation Splitting -/

section BranchAPartition

theorem two_dvd_y_of_twelve_dvd {y : ℕ} (h12 : 12 ∣ y) : 2 ∣ y :=
  dvd_trans (by norm_num : 2 ∣ 12) h12

theorem three_dvd_y_of_twelve_dvd {y : ℕ} (h12 : 12 ∣ y) : 3 ∣ y :=
  dvd_trans (by norm_num : 3 ∣ 12) h12

theorem four_dvd_y_of_twelve_dvd {y : ℕ} (h12 : 12 ∣ y) : 4 ∣ y :=
  dvd_trans (by norm_num : 4 ∣ 12) h12

theorem not_two_dvd_d12S {x y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) : ¬ 2 ∣ d12S x y := by
  intro hd
  obtain ⟨k, hk⟩ := two_dvd_y_of_twelve_dvd h12
  have hodd1 : ¬ 2 ∣ y - 1 := by omega
  have hodd2 : ¬ 2 ∣ (2 * x + 1) ^ 2 := by
    intro h2
    exact (by omega : ¬ 2 ∣ 2 * x + 1) (Nat.Prime.dvd_of_dvd_pow Nat.prime_two h2)
  rcases (Nat.Prime.dvd_mul Nat.prime_two).mp hd with h | h
  · exact hodd1 h
  · exact hodd2 h

theorem not_two_dvd_d12C {y : ℕ} (h12 : 12 ∣ y) : ¬ 2 ∣ d12C y := by
  obtain ⟨k, hk⟩ := two_dvd_y_of_twelve_dvd h12
  dsimp [d12C]; omega

theorem not_three_dvd_d12C {y : ℕ} (h12 : 12 ∣ y) : ¬ 3 ∣ d12C y := by
  obtain ⟨k, hk⟩ := three_dvd_y_of_twelve_dvd h12
  dsimp [d12C]; omega

theorem not_three_dvd_d12S {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 1 ≤ t) :
    ¬ 3 ∣ d12S x y := by
  intro hd
  have hT : 3 ∣ d12T t y := by
    dsimp [d12T]
    have h3y : 3 ∣ y := three_dvd_y_of_twelve_dvd h12
    have h3p : 3 ∣ y ^ (2 * t) := dvd_trans h3y (dvd_pow_self y (by omega))
    exact dvd_mul_of_dvd_right h3p 4
  have hC : 3 ∣ d12C y := by
    rw [← d12T_sub_S h]
    exact Nat.dvd_sub hT hd
  exact not_three_dvd_d12C h12 hC

theorem coprime_d12T_d12C {t y : ℕ} (h12 : 12 ∣ y) : Nat.Coprime (d12T t y) (d12C y) := by
  rw [Nat.coprime_iff_gcd_eq_one]
  by_contra hne
  set p := (Nat.gcd (d12T t y) (d12C y)).minFac
  have hp : Nat.Prime p := Nat.minFac_prime hne
  have hpT : p ∣ d12T t y := dvd_trans (Nat.minFac_dvd _) (Nat.gcd_dvd_left _ _)
  have hpC : p ∣ d12C y := dvd_trans (Nat.minFac_dvd _) (Nat.gcd_dvd_right _ _)
  rcases hp.dvd_mul.mp hpT with hp4 | hpypow
  · have hp2sq : p ∣ 2 ^ 2 := by simpa using hp4
    have hp2 : p ∣ 2 := hp.dvd_of_dvd_pow hp2sq
    have : p = 2 := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp hp2
    rw [this] at hpC
    exact not_two_dvd_d12C h12 hpC
  · have hpy : p ∣ y := hp.dvd_of_dvd_pow hpypow
    have hp1 : p ∣ 1 := by
      have h3y : p ∣ 3 * y := dvd_mul_of_dvd_right hpy 3
      simpa [d12C] using Nat.dvd_sub hpC h3y
    exact hp.not_dvd_one hp1

theorem coprime_d12S_d12C {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) :
    Nat.Coprime (d12S x y) (d12C y) := by
  have heq := d12T_eq_add h
  rw [Nat.coprime_iff_gcd_eq_one]
  have hgcd : Nat.gcd (d12S x y) (d12C y) = Nat.gcd (d12T t y) (d12C y) := by
    rw [heq, Nat.gcd_comm (d12S x y + d12C y), Nat.gcd_add_self_right, Nat.gcd_comm]
  rw [hgcd]
  exact (coprime_d12T_d12C h12).gcd_eq_one

theorem coprime_d12T_d12S {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) :
    Nat.Coprime (d12T t y) (d12S x y) := by
  have heq := d12T_eq_add h
  rw [Nat.coprime_iff_gcd_eq_one]
  have hgcd : Nat.gcd (d12T t y) (d12S x y) = Nat.gcd (d12S x y) (d12C y) := by
    rw [heq, Nat.gcd_comm (d12S x y + d12C y), add_comm (d12S x y) (d12C y),
        Nat.gcd_add_self_right]
  rw [hgcd]
  exact (coprime_d12S_d12C h h12).gcd_eq_one

/-- Active odd primes `p ∣ y` with `p ≥ 5`. -/
def activeOddPrimes (y : ℕ) : Finset ℕ :=
  y.primeFactors.filter (fun p => 5 ≤ p)

/-- Free-fibre primes `p ∣ d12S x y`. -/
def freePrimes (x y : ℕ) : Finset ℕ :=
  (d12S x y).primeFactors

/-- Cusp primes `p ∣ d12C y`. -/
def cuspPrimes (y : ℕ) : Finset ℕ :=
  (d12C y).primeFactors

/-- Any prime `p ≠ 2, p ≠ 3` satisfies `5 ≤ p`. -/
theorem prime_ge_five_of_ne_two_three {p : ℕ} (hp : Nat.Prime p) (h2 : p ≠ 2) (h3 : p ≠ 3) :
    5 ≤ p := by
  have h2le := hp.two_le
  by_contra hlt
  have hp4 : p = 4 := by omega
  subst hp4
  exact (by decide : ¬ Nat.Prime 4) hp

theorem prime_not_dvd_six_of_ne_two_three {p : ℕ} (hp : Nat.Prime p) (h2 : p ≠ 2) (h3 : p ≠ 3) :
    ¬ p ∣ 6 := by
  intro h6
  have hmul : p ∣ 2 * 3 := by simpa using h6
  rcases hp.dvd_mul.mp hmul with h | h
  · exact h2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h)
  · exact h3 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h)

/-- `y.primeFactors` decomposes exactly into `{2}`, `{3}`, and `activeOddPrimes y`. -/
theorem y_primeFactors_eq_insert {y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) :
    y.primeFactors = insert 2 (insert 3 (activeOddPrimes y)) := by
  ext p
  simp only [activeOddPrimes, Finset.mem_insert, Finset.mem_filter, Nat.mem_primeFactors]
  constructor
  · rintro ⟨hp, hpy, _⟩
    by_cases hp2 : p = 2
    · left; exact hp2
    · by_cases hp3 : p = 3
      · right; left; exact hp3
      · right; right; exact ⟨⟨hp, hpy, by omega⟩, prime_ge_five_of_ne_two_three hp hp2 hp3⟩
  · rintro (rfl | rfl | ⟨hp, _⟩)
    · exact ⟨Nat.prime_two, two_dvd_y_of_twelve_dvd h12, by omega⟩
    · exact ⟨Nat.prime_three, three_dvd_y_of_twelve_dvd h12, by omega⟩
    · exact hp

/-! ### All 10 Pairwise Disjointness Theorems -/

theorem disjoint_two_three : Disjoint ({2} : Finset ℕ) {3} := by
  decide

theorem disjoint_activeOdd_two (y : ℕ) : Disjoint (activeOddPrimes y) {2} := by
  rw [Finset.disjoint_right]
  intro p hp
  simp only [Finset.mem_singleton] at hp; subst hp
  simp [activeOddPrimes]

theorem disjoint_activeOdd_three (y : ℕ) : Disjoint (activeOddPrimes y) {3} := by
  rw [Finset.disjoint_right]
  intro p hp
  simp only [Finset.mem_singleton] at hp; subst hp
  simp [activeOddPrimes]

theorem disjoint_free_two {x y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) :
    Disjoint (freePrimes x y) {2} := by
  rw [Finset.disjoint_right]
  intro p hp hmem
  simp only [Finset.mem_singleton] at hp; subst hp
  exact not_two_dvd_d12S hy h12 (Nat.dvd_of_mem_primeFactors (by simpa [freePrimes] using hmem))

theorem disjoint_free_three {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 1 ≤ t) :
    Disjoint (freePrimes x y) {3} := by
  rw [Finset.disjoint_right]
  intro p hp hmem
  simp only [Finset.mem_singleton] at hp; subst hp
  exact not_three_dvd_d12S h h12 ht (Nat.dvd_of_mem_primeFactors (by simpa [freePrimes] using hmem))

theorem disjoint_cusp_two {y : ℕ} (h12 : 12 ∣ y) : Disjoint (cuspPrimes y) {2} := by
  rw [Finset.disjoint_right]
  intro p hp hmem
  simp only [Finset.mem_singleton] at hp; subst hp
  exact not_two_dvd_d12C h12 (Nat.dvd_of_mem_primeFactors (by simpa [cuspPrimes] using hmem))

theorem disjoint_cusp_three {y : ℕ} (h12 : 12 ∣ y) : Disjoint (cuspPrimes y) {3} := by
  rw [Finset.disjoint_right]
  intro p hp hmem
  simp only [Finset.mem_singleton] at hp; subst hp
  exact not_three_dvd_d12C h12 (Nat.dvd_of_mem_primeFactors (by simpa [cuspPrimes] using hmem))

theorem disjoint_activeOdd_free {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 1 ≤ t) :
    Disjoint (activeOddPrimes y) (freePrimes x y) := by
  rw [Finset.disjoint_left]
  intro p hpA hpF
  have hp_mem : p ∈ y.primeFactors := (Finset.mem_filter.mp hpA).1
  have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp_mem
  have hp_y : p ∣ y := Nat.dvd_of_mem_primeFactors hp_mem
  have hp_T : p ∣ d12T t y := dvd_mul_of_dvd_right (dvd_trans hp_y (dvd_pow_self y (by omega))) 4
  have hp_S : p ∣ d12S x y := Nat.dvd_of_mem_primeFactors hpF
  have hp1 : p ∣ 1 := by
    rw [← (coprime_d12T_d12S h h12).gcd_eq_one]
    exact Nat.dvd_gcd hp_T hp_S
  exact hp_prime.not_dvd_one hp1

theorem disjoint_activeOdd_cusp {t y : ℕ} (h12 : 12 ∣ y) (ht : 1 ≤ t) :
    Disjoint (activeOddPrimes y) (cuspPrimes y) := by
  rw [Finset.disjoint_left]
  intro p hpA hpC
  have hp_mem : p ∈ y.primeFactors := (Finset.mem_filter.mp hpA).1
  have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp_mem
  have hp_y : p ∣ y := Nat.dvd_of_mem_primeFactors hp_mem
  have hp_T : p ∣ d12T t y := dvd_mul_of_dvd_right (dvd_trans hp_y (dvd_pow_self y (by omega))) 4
  have hp_C : p ∣ d12C y := Nat.dvd_of_mem_primeFactors hpC
  have hp1 : p ∣ 1 := by
    rw [← (coprime_d12T_d12C (t := t) h12).gcd_eq_one]
    exact Nat.dvd_gcd hp_T hp_C
  exact hp_prime.not_dvd_one hp1

theorem disjoint_free_cusp {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) :
    Disjoint (freePrimes x y) (cuspPrimes y) := by
  rw [Finset.disjoint_left]
  intro p hpF hpC
  have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hpF
  have hp_S : p ∣ d12S x y := Nat.dvd_of_mem_primeFactors hpF
  have hp_C : p ∣ d12C y := Nat.dvd_of_mem_primeFactors hpC
  have hp1 : p ∣ 1 := by
    rw [← (coprime_d12S_d12C h h12).gcd_eq_one]
    exact Nat.dvd_gcd hp_S hp_C
  exact hp_prime.not_dvd_one hp1

/-- Complete prime classification on Branch A (`12 ∣ y`): every prime belongs to at most
one of the five ramified sets `{2}`, `{3}`, `activeOddPrimes y`, `freePrimes x y`,
`cuspPrimes y`, or is inactive (`p ∤ d12T * d12S * d12C`). -/
theorem branchA_prime_classify {t x y p : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (_ht : 1 ≤ t)
    (hp : Nat.Prime p) :
    p = 2 ∨ p = 3 ∨ p ∈ activeOddPrimes y ∨ p ∈ freePrimes x y ∨ p ∈ cuspPrimes y
      ∨ ¬ p ∣ d12T t y * d12S x y * d12C y := by
  have hy : 2 ≤ y := h.1
  by_cases hp2 : p = 2
  · exact Or.inl hp2
  · by_cases hp3 : p = 3
    · exact Or.inr (Or.inl hp3)
    · by_cases hpA : p ∈ activeOddPrimes y
      · exact Or.inr (Or.inr (Or.inl hpA))
      · by_cases hpF : p ∈ freePrimes x y
        · exact Or.inr (Or.inr (Or.inr (Or.inl hpF)))
        · by_cases hpC : p ∈ cuspPrimes y
          · exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl hpC))))
          · refine Or.inr (Or.inr (Or.inr (Or.inr (Or.inr ?_))))
            intro hdvd
            rcases hp.dvd_mul.mp hdvd with hTS | hC
            · rcases hp.dvd_mul.mp hTS with hT | hS
              · rcases hp.dvd_mul.mp hT with h4 | hypow
                · have h2 : p ∣ 2 := hp.dvd_of_dvd_pow (by simpa using h4 : p ∣ 2 ^ 2)
                  exact hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h2)
                · have hpy : p ∣ y := hp.dvd_of_dvd_pow hypow
                  apply hpA
                  rw [activeOddPrimes, Finset.mem_filter, Nat.mem_primeFactors]
                  exact ⟨⟨hp, hpy, by omega⟩, prime_ge_five_of_ne_two_three hp hp2 hp3⟩
              · apply hpF
                rw [freePrimes, Nat.mem_primeFactors]
                exact ⟨hp, hS, (d12S_pos hy).ne'⟩
            · apply hpC
              rw [cuspPrimes, Nat.mem_primeFactors]
              exact ⟨hp, hC, (d12C_pos y).ne'⟩

/-! ### Exact Local Valuation Splitting of `d12T`, `d12S`, `d12C`, and `d12Poly` -/

theorem padicValNat_two_d12T {t y : ℕ} (hy : 2 ≤ y) :
    padicValNat 2 (d12T t y) = 2 * t * padicValNat 2 y + 2 := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  dsimp [d12T]
  rw [padicValNat.mul (by norm_num) (by positivity)]
  rw [show (4 : ℕ) = 2 ^ 2 by norm_num, padicValNat.prime_pow 2]
  rw [padicValNat.pow y (2 * t)]
  omega

theorem even_padicValNat_two_d12T {t y : ℕ} (hy : 2 ≤ y) :
    Even (padicValNat 2 (d12T t y)) := by
  rw [padicValNat_two_d12T hy]
  exact ⟨t * padicValNat 2 y + 1, by ring⟩

theorem padicValNat_two_d12T_ge_50 {t y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) (ht : 12 ≤ t) :
    50 ≤ padicValNat 2 (d12T t y) := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  rw [padicValNat_two_d12T hy]
  have hv2 : 2 ≤ padicValNat 2 y := by
    have h4 : 2 ^ 2 ∣ y := by simpa using four_dvd_y_of_twelve_dvd h12
    exact (padicValNat_dvd_iff_le (by omega : y ≠ 0)).mp h4
  nlinarith

theorem padicValNat_three_d12T {t y : ℕ} (hy : 2 ≤ y) :
    padicValNat 3 (d12T t y) = 2 * t * padicValNat 3 y := by
  have : Fact (Nat.Prime 3) := ⟨Nat.prime_three⟩
  dsimp [d12T]
  rw [padicValNat.mul (by norm_num) (by positivity)]
  have h3_4 : padicValNat 3 4 = 0 := padicValNat.eq_zero_of_not_dvd (by norm_num)
  rw [h3_4, zero_add, padicValNat.pow y (2 * t)]

theorem padicValNat_three_d12T_ge_two_t {t y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) :
    2 * t ≤ padicValNat 3 (d12T t y) := by
  have : Fact (Nat.Prime 3) := ⟨Nat.prime_three⟩
  rw [padicValNat_three_d12T hy]
  have hv3 : 1 ≤ padicValNat 3 y := by
    have h3 : 3 ^ 1 ∣ y := by simpa using three_dvd_y_of_twelve_dvd h12
    exact (padicValNat_dvd_iff_le (by omega : y ≠ 0)).mp h3
  nlinarith

theorem padicValNat_activeOdd_d12T {t y p : ℕ} (hy : 2 ≤ y) (hp : p ∈ activeOddPrimes y) :
    padicValNat p (d12T t y) = 2 * t * padicValNat p y := by
  have hp_mem := (Finset.mem_filter.mp hp).1
  have hp_ge5 := (Finset.mem_filter.mp hp).2
  have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp_mem
  have : Fact p.Prime := ⟨hp_prime⟩
  dsimp [d12T]
  rw [padicValNat.mul (by norm_num) (by positivity)]
  have hp_ndvd4 : ¬ p ∣ 4 := by
    intro h4
    have := Nat.le_of_dvd (by norm_num) h4
    omega
  rw [padicValNat.eq_zero_of_not_dvd hp_ndvd4, zero_add, padicValNat.pow y (2 * t)]

theorem activeOdd_two_t_dvd_val {t y p : ℕ} (hy : 2 ≤ y) (hp : p ∈ activeOddPrimes y) :
    2 * t ∣ padicValNat p (d12T t y) := by
  rw [padicValNat_activeOdd_d12T hy hp]
  exact dvd_mul_right (2 * t) _

theorem activeOdd_ndvd_S_and_C {t x y p : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 1 ≤ t)
    (hp : p ∈ activeOddPrimes y) :
    ¬ p ∣ d12S x y ∧ ¬ p ∣ d12C y := by
  constructor
  · intro hS
    have hmem : p ∈ freePrimes x y := by
      rw [freePrimes, Nat.mem_primeFactors]
      exact ⟨Nat.prime_of_mem_primeFactors (Finset.mem_filter.mp hp).1, hS, (d12S_pos h.1).ne'⟩
    exact Finset.disjoint_left.mp (disjoint_activeOdd_free h h12 ht) hp hmem
  · intro hC
    have hmem : p ∈ cuspPrimes y := by
      rw [cuspPrimes, Nat.mem_primeFactors]
      exact ⟨Nat.prime_of_mem_primeFactors (Finset.mem_filter.mp hp).1, hC, (d12C_pos y).ne'⟩
    exact Finset.disjoint_left.mp (disjoint_activeOdd_cusp (t := t) h12 ht) hp hmem

/-- Local valuation splitting of `d12Poly` at active odd primes `p ∈ activeOddPrimes y`:
`F(U) ≡ 4 * C * (U^6 - 1) (mod p ^ v_p(d12T))`, and `2 * t ∣ v_p(d12T)`. -/
theorem activeOdd_d12Poly_split {t y p : ℕ} (_hy : 2 ≤ y) (_hp : p ∈ activeOddPrimes y) (U : ℤ) :
    ((p ^ padicValNat p (d12T t y) : ℕ) : ℤ) ∣
      d12Poly (d12T t y : ℤ) (d12C y : ℤ) U - 4 * (d12C y : ℤ) * (U ^ 6 - 1) := by
  have hdvdT : p ^ padicValNat p (d12T t y) ∣ d12T t y := pow_padicValNat_dvd
  have hdiff :
      d12Poly (d12T t y : ℤ) (d12C y : ℤ) U - 4 * (d12C y : ℤ) * (U ^ 6 - 1)
        = -(d12T t y : ℤ) * U ^ 12 := by
    dsimp [d12Poly]; ring
  rw [hdiff]
  exact dvd_mul_of_dvd_left (dvd_neg.mpr (Int.natCast_dvd_natCast.mpr hdvdT)) (U ^ 12)

theorem activeOdd_d12Poly_at_sixth_root_val {t y p : ℕ} (hy : 2 ≤ y)
    (hp : p ∈ activeOddPrimes y) {U : ℤ} (hU : U ^ 6 = 1) :
    padicValNat p (d12Poly (d12T t y : ℤ) (d12C y : ℤ) U).natAbs =
      2 * t * padicValNat p y := by
  rw [d12Poly_at_sixth_root _ _ _ hU, Int.natAbs_neg, Int.natAbs_natCast,
      padicValNat_activeOdd_d12T hy hp]

/-- Free-fibre primes `p ∣ d12S x y` do not divide `6`, `d12T`, or `d12C`. -/
theorem freePrime_properties {t x y p : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 1 ≤ t)
    (hp : p ∈ freePrimes x y) :
    ¬ p ∣ 6 ∧ ¬ p ∣ d12T t y ∧ ¬ p ∣ d12C y := by
  have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
  have hne2 : p ≠ 2 := fun heq => by
    subst heq; exact not_two_dvd_d12S h.1 h12 (Nat.dvd_of_mem_primeFactors hp)
  have hne3 : p ≠ 3 := fun heq => by
    subst heq; exact not_three_dvd_d12S h h12 ht (Nat.dvd_of_mem_primeFactors hp)
  have hndvd6 := prime_not_dvd_six_of_ne_two_three hp_prime hne2 hne3
  have hndvdC : ¬ p ∣ d12C y := fun hC => by
    have hmem : p ∈ cuspPrimes y := by
      rw [cuspPrimes, Nat.mem_primeFactors]; exact ⟨hp_prime, hC, (d12C_pos y).ne'⟩
    exact Finset.disjoint_left.mp (disjoint_free_cusp h h12) hp hmem
  have hndvdT : ¬ p ∣ d12T t y := fun hT => by
    have h1 : p ∣ 1 := by
      rw [← (coprime_d12T_d12S h h12).gcd_eq_one]
      exact Nat.dvd_gcd hT (Nat.dvd_of_mem_primeFactors hp)
    exact hp_prime.not_dvd_one h1
  exact ⟨hndvd6, hndvdT, hndvdC⟩

/-- Local valuation splitting of `d12Poly` at free-fibre primes `p ∈ freePrimes x y`:
`T * F(U) + (T * U^6 - 2 * C)^2 = -4 * C * S`, which is divisible by `p ^ v_p(S)`. -/
theorem freePrime_d12Poly_split {t x y p : ℕ} (h : IsSol t x y) (U : ℤ) :
    ((p ^ padicValNat p (d12S x y) : ℕ) : ℤ) ∣
      (d12T t y : ℤ) * d12Poly (d12T t y : ℤ) (d12C y : ℤ) U
        + ((d12T t y : ℤ) * U ^ 6 - 2 * (d12C y : ℤ)) ^ 2 := by
  have hS : p ^ padicValNat p (d12S x y) ∣ d12S x y := pow_padicValNat_dvd
  have hid := d12Poly_goorm_identity (R := ℤ) h U
  have hlhs :
      (d12T t y : ℤ) * d12Poly (d12T t y : ℤ) (d12C y : ℤ) U
        + ((d12T t y : ℤ) * U ^ 6 - 2 * (d12C y : ℤ)) ^ 2
        = -(4 * (d12C y : ℤ)) * (d12S x y : ℤ) := by
    linear_combination hid
  rw [hlhs]
  exact dvd_mul_of_dvd_right (Int.natCast_dvd_natCast.mpr hS) _

/-- Cusp primes `p ∣ d12C y` do not divide `6`, `d12T`, or `d12S`. -/
theorem cuspPrime_properties {t x y p : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y)
    (hp : p ∈ cuspPrimes y) :
    ¬ p ∣ 6 ∧ ¬ p ∣ d12T t y ∧ ¬ p ∣ d12S x y := by
  have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
  have hne2 : p ≠ 2 := fun heq => by
    subst heq; exact not_two_dvd_d12C h12 (Nat.dvd_of_mem_primeFactors hp)
  have hne3 : p ≠ 3 := fun heq => by
    subst heq; exact not_three_dvd_d12C h12 (Nat.dvd_of_mem_primeFactors hp)
  have hndvd6 := prime_not_dvd_six_of_ne_two_three hp_prime hne2 hne3
  have hndvdT : ¬ p ∣ d12T t y := fun hT => by
    have h1 : p ∣ 1 := by
      rw [← (coprime_d12T_d12C (t := t) h12).gcd_eq_one]
      exact Nat.dvd_gcd hT (Nat.dvd_of_mem_primeFactors hp)
    exact hp_prime.not_dvd_one h1
  have hndvdS : ¬ p ∣ d12S x y := fun hS => by
    have h1 : p ∣ 1 := by
      rw [← (coprime_d12S_d12C h h12).gcd_eq_one]
      exact Nat.dvd_gcd hS (Nat.dvd_of_mem_primeFactors hp)
    exact hp_prime.not_dvd_one h1
  exact ⟨hndvd6, hndvdT, hndvdS⟩

/-- Local valuation splitting of `d12Poly` at cusp primes `p ∈ cuspPrimes y`:
`F(U) ≡ -T * U^12 (mod p ^ v_p(C))`. -/
theorem cuspPrime_d12Poly_split {t y p : ℕ} (U : ℤ) :
    ((p ^ padicValNat p (d12C y) : ℕ) : ℤ) ∣
      d12Poly (d12T t y : ℤ) (d12C y : ℤ) U + (d12T t y : ℤ) * U ^ 12 := by
  have hC : p ^ padicValNat p (d12C y) ∣ d12C y := pow_padicValNat_dvd
  have hsum :
      d12Poly (d12T t y : ℤ) (d12C y : ℤ) U + (d12T t y : ℤ) * U ^ 12
        = (4 * (U ^ 6 - 1)) * (d12C y : ℤ) := by
    dsimp [d12Poly]; ring
  rw [hsum]
  exact dvd_mul_of_dvd_right (Int.natCast_dvd_natCast.mpr hC) _

theorem cuspPrime_d12Poly_at_zero_val {t y p : ℕ} (h12 : 12 ∣ y) (hp : p ∈ cuspPrimes y) :
    padicValNat p (d12Poly (d12T t y : ℤ) (d12C y : ℤ) 0).natAbs = padicValNat p (d12C y) := by
  have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
  have : Fact p.Prime := ⟨hp_prime⟩
  have hne2 : p ≠ 2 := fun heq => by
    subst heq; exact not_two_dvd_d12C h12 (Nat.dvd_of_mem_primeFactors hp)
  have hndvd4 : ¬ p ∣ 4 := fun h4 =>
    hne2 ((Nat.prime_dvd_prime_iff_eq hp_prime Nat.prime_two).mp
      (hp_prime.dvd_of_dvd_pow (by simpa using h4 : p ∣ 2 ^ 2)))
  rw [d12Poly_at_zero]
  have habs : (-4 * (d12C y : ℤ)).natAbs = 4 * d12C y := by
    simp [Int.natAbs_mul]
  rw [habs, padicValNat.mul (by norm_num) (d12C_pos y).ne',
      padicValNat.eq_zero_of_not_dvd hndvd4, zero_add]

/-- Wild `p = 2` summary on Branch A (`12 ∣ y`, `12 ≤ t`): `v_2(T) ≥ 50` even, so `β_2 = 0`. -/
theorem wild_two_branchA_summary {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 12 ≤ t) :
    50 ≤ padicValNat 2 (d12T t y)
      ∧ Even (padicValNat 2 (d12T t y))
      ∧ beta2OfVal (d12Y t) (padicValNat 2 (d12T t y)) = 0
      ∧ ¬ 2 ∣ d12S x y
      ∧ ¬ 2 ∣ d12C y := by
  refine ⟨padicValNat_two_d12T_ge_50 h.1 h12 ht, even_padicValNat_two_d12T h.1, ?_,
    not_two_dvd_d12S h.1 h12, not_two_dvd_d12C h12⟩
  dsimp [beta2OfVal]
  exact ite_eq_left (even_padicValNat_two_d12T h.1)

/-- For `n ≥ 5` and `m_3 ≥ n`, the `p = 3` active ratio `q_3 = 1 - 1/(m_3 - 2) > q_n`. -/
theorem q3_gt_qn {n m3 : ℕ} (hn : 5 ≤ n) (hm3 : n ≤ m3) :
    1 - 2 / (n : ℝ) < 1 - 1 / ((m3 : ℝ) - 2) := by
  have hnR : (5 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
  have hm3R : (n : ℝ) ≤ (m3 : ℝ) := by exact_mod_cast hm3
  have hpos1 : (0 : ℝ) < (n : ℝ) := by linarith
  have hpos2 : (0 : ℝ) < (m3 : ℝ) - 2 := by linarith
  have hfrac : 1 / ((m3 : ℝ) - 2) < 2 / (n : ℝ) := by
    rw [div_lt_div_iff₀ hpos2 hpos1]; linarith
  linarith

/-- Wild `p = 3` summary on Branch A (`12 ∣ y`, `12 ≤ t`): `v_3(T) ≥ 2t`, `q_3 > q_n`,
and `β_3 ≤ Y_n log 3`. -/
theorem wild_three_branchA_summary {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 12 ≤ t)
    {G3 : ℝ} (hG3 : d12Y t ≤ G3) :
    2 * t ≤ padicValNat 3 (d12T t y)
      ∧ d12Q t < 1 - 1 / ((padicValNat 3 (d12T t y) : ℝ) - 2)
      ∧ ((padicValNat 3 (d12T t y) : ℝ) / 2) * d12Y t * Real.log 3
          - ((padicValNat 3 (d12T t y) : ℝ) / 2 - 1) * G3 * Real.log 3
          ≤ d12Beta3 t
      ∧ ¬ 3 ∣ d12S x y
      ∧ ¬ 3 ∣ d12C y := by
  have hm3 : 2 * t ≤ padicValNat 3 (d12T t y) := padicValNat_three_d12T_ge_two_t h.1 h12
  have hq3 : d12Q t < 1 - 1 / ((padicValNat 3 (d12T t y) : ℝ) - 2) := by
    have := q3_gt_qn (n := 2 * t) (m3 := padicValNat 3 (d12T t y)) (by omega) hm3
    simpa [d12Q, Nat.cast_mul, Nat.cast_ofNat] using this
  have hbeta3 :
      ((padicValNat 3 (d12T t y) : ℝ) / 2) * d12Y t * Real.log 3
        - ((padicValNat 3 (d12T t y) : ℝ) / 2 - 1) * G3 * Real.log 3
        ≤ d12Beta3 t := by
    have hlog3 : 0 ≤ Real.log (3 : ℝ) := Real.log_nonneg (by norm_num)
    have hcoef : 0 ≤ (padicValNat 3 (d12T t y) : ℝ) / 2 - 1 := by
      have : (2 : ℝ) ≤ (padicValNat 3 (d12T t y) : ℝ) := by exact_mod_cast (by omega : 2 ≤ _)
      linarith
    have hmul :
        ((padicValNat 3 (d12T t y) : ℝ) / 2 - 1) * d12Y t * Real.log 3
          ≤ ((padicValNat 3 (d12T t y) : ℝ) / 2 - 1) * G3 * Real.log 3 := by
      nlinarith [mul_le_mul_of_nonneg_left hG3 hcoef]
    dsimp [d12Beta3]; linarith
  exact ⟨hm3, hq3, hbeta3, not_three_dvd_d12S h h12 (by omega), not_three_dvd_d12C h12⟩

/-! ### Exact Local Sum Bounds (Re-derived Self-Contained) -/

theorem deltaFree_nonneg (s : ℕ) : 0 ≤ deltaFree s := by
  dsimp [deltaFree]; split_ifs <;> norm_num

theorem deltaCusp_nonneg (κ : ℕ) : 0 ≤ deltaCusp κ := by
  dsimp [deltaCusp]; split_ifs
  · exact le_refl 0
  · exact le_max_left 0 _

theorem deltaCusp_le_eleven_twelfths_mul (κ : ℕ) :
    deltaCusp κ ≤ (11 / 12 : ℝ) * (κ : ℝ) := by
  dsimp [deltaCusp]
  split_ifs with h0
  · positivity
  · apply max_le
    · positivity
    · have hκ1 : (1 : ℝ) ≤ (κ : ℝ) := by exact_mod_cast (by omega : 1 ≤ κ)
      linarith

private theorem sum_padicValNat_mul_log {n : ℕ} (hn : n ≠ 0) :
    ∑ p ∈ n.primeFactors, (padicValNat p n : ℝ) * Real.log (p : ℝ) = Real.log (n : ℝ) := by
  have hprod : ∏ p ∈ n.primeFactors, p ^ n.factorization p = n :=
    Nat.prod_factorization_pow_eq_self hn
  have hprodR : ∏ p ∈ n.primeFactors, ((p : ℝ) ^ n.factorization p) = (n : ℝ) := by
    exact_mod_cast hprod
  rw [← hprodR, Real.log_prod]
  · refine Finset.sum_congr rfl fun p hp => ?_
    have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
    rw [Real.log_pow, Nat.factorization_def n hp_prime]
  · intro p hp
    have hp_pos : 0 < p := (Nat.prime_of_mem_primeFactors hp).pos
    positivity

theorem deltaFree_d12S_le (x y p : ℕ) (hy : 2 ≤ y) (hp : Nat.Prime p) :
    deltaFree (padicValNat p (d12S x y)) ≤ (1 / 2 : ℝ) * (padicValNat p (y - 1) : ℝ) := by
  have : Fact p.Prime := ⟨hp⟩
  have hv : padicValNat p (d12S x y) = padicValNat p (y - 1) + 2 * padicValNat p (2 * x + 1) := by
    dsimp [d12S]
    rw [padicValNat.mul (by omega) (by positivity), padicValNat.pow (2 * x + 1) 2]
  rw [hv]
  dsimp [deltaFree]
  by_cases h1 : padicValNat p (y - 1) + 2 * padicValNat p (2 * x + 1) = 1
  · have hy1 : padicValNat p (y - 1) = 1 := by omega
    rw [ite_eq_left h1, hy1]; norm_num
  · rw [ite_eq_right h1]; positivity

theorem freeFibre_defect_S_le_log_y (R : ℝ) (hR : 0 ≤ R) {x y : ℕ} (hy : 2 ≤ y) :
    R * ∑ p ∈ (d12S x y).primeFactors,
        deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ)
      ≤ (1 / 2 : ℝ) * R * Real.log (y : ℝ) := by
  have hS_ne : d12S x y ≠ 0 := (d12S_pos hy).ne'
  have hsum_le :
      ∑ p ∈ (d12S x y).primeFactors,
          deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ)
        ≤ (1 / 2 : ℝ) * ∑ p ∈ (y - 1).primeFactors,
          (padicValNat p (y - 1) : ℝ) * Real.log (p : ℝ) := by
    calc ∑ p ∈ (d12S x y).primeFactors,
            deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ)
        ≤ ∑ p ∈ (d12S x y).primeFactors,
            (1 / 2 : ℝ) * ((padicValNat p (y - 1) : ℝ) * Real.log (p : ℝ)) := by
          refine Finset.sum_le_sum fun p hp => ?_
          have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
          have hlog_nn : 0 ≤ Real.log (p : ℝ) :=
            Real.log_nonneg (by exact_mod_cast hp_prime.one_le)
          have h := deltaFree_d12S_le x y p hy hp_prime
          nlinarith
      _ = (1 / 2 : ℝ) * ∑ p ∈ (d12S x y).primeFactors,
            (padicValNat p (y - 1) : ℝ) * Real.log (p : ℝ) := by
          rw [← Finset.mul_sum]
      _ = (1 / 2 : ℝ) * ∑ p ∈ (y - 1).primeFactors,
            (padicValNat p (y - 1) : ℝ) * Real.log (p : ℝ) := by
          congr 1; symm
          apply Finset.sum_subset
          · intro p hp
            rw [Nat.mem_primeFactors] at hp ⊢
            exact ⟨hp.1, dvd_mul_of_dvd_left hp.2.1 _, hS_ne⟩
          · intro p hp_in hp_not
            have hp_ndvd : ¬ p ∣ y - 1 := fun hd => hp_not <| by
              rw [Nat.mem_primeFactors]
              exact ⟨Nat.prime_of_mem_primeFactors hp_in, hd, by omega⟩
            rw [padicValNat.eq_zero_of_not_dvd hp_ndvd]; simp
  rw [sum_padicValNat_mul_log (by omega : y - 1 ≠ 0)] at hsum_le
  have hlog : Real.log ((y - 1 : ℕ) : ℝ) ≤ Real.log (y : ℝ) :=
    Real.log_le_log (by exact_mod_cast (by omega : 0 < y - 1))
      (by exact_mod_cast (by omega : y - 1 ≤ y))
  nlinarith

theorem cusp_defect_C_le_log_y (R : ℝ) (hR : 0 ≤ R) {y : ℕ} (hy : 2000 < y) :
    R * ∑ p ∈ (d12C y).primeFactors,
        deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ)
      ≤ (11 / 12 : ℝ) * R * Real.log (y : ℝ)
        + (11 / 12 : ℝ) * R * Real.log (3 + 1 / 2000 : ℝ) := by
  have hC_ne : d12C y ≠ 0 := (d12C_pos y).ne'
  have hsum_le :
      ∑ p ∈ (d12C y).primeFactors,
          deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ)
        ≤ (11 / 12 : ℝ) * ∑ p ∈ (d12C y).primeFactors,
          (padicValNat p (d12C y) : ℝ) * Real.log (p : ℝ) := by
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun p hp => ?_
    have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
    have hlog_nn : 0 ≤ Real.log (p : ℝ) :=
      Real.log_nonneg (by exact_mod_cast hp_prime.one_le)
    have h := deltaCusp_le_eleven_twelfths_mul (padicValNat p (d12C y))
    nlinarith
  rw [sum_padicValNat_mul_log hC_ne] at hsum_le
  have hy_pos : (0 : ℝ) < (y : ℝ) := by exact_mod_cast (by omega : 0 < y)
  have hC_le : (d12C y : ℝ) ≤ (y : ℝ) * (3 + 1 / 2000 : ℝ) := by
    dsimp [d12C]
    have hyR : (2000 : ℝ) ≤ (y : ℝ) := by exact_mod_cast hy.le
    push_cast; linarith
  have hlog : Real.log (d12C y : ℝ) ≤ Real.log (y : ℝ) + Real.log (3 + 1 / 2000 : ℝ) := by
    calc Real.log (d12C y : ℝ)
        ≤ Real.log ((y : ℝ) * (3 + 1 / 2000 : ℝ)) :=
          Real.log_le_log (by exact_mod_cast d12C_pos y) hC_le
      _ = Real.log (y : ℝ) + Real.log (3 + 1 / 2000 : ℝ) :=
          Real.log_mul hy_pos.ne' (by norm_num)
  nlinarith

theorem local_defect_sum_le (R : ℝ) (hR : 0 ≤ R) {x y : ℕ} (hy : 2000 < y) :
    R * (∑ p ∈ (d12S x y).primeFactors,
            deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ))
      + R * (∑ p ∈ (d12C y).primeFactors,
            deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ))
      ≤ (17 / 12 : ℝ) * R * Real.log (y : ℝ)
        + (11 / 12 : ℝ) * R * Real.log (3 + 1 / 2000 : ℝ) := by
  have hS := freeFibre_defect_S_le_log_y R hR (x := x) (by omega : 2 ≤ y)
  have hC := cusp_defect_C_le_log_y R hR hy
  linarith

theorem arch_height_bound (R : ℝ) (hR : 0 ≤ R) {t x y : ℕ} (h : IsSol t x y) :
    2 * R * ((1 / 12 : ℝ) * Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)))
      ≤ (R / 12) * (2 * (t : ℝ)) * Real.log (y : ℝ) + (R / 6) * Real.log 4 := by
  have hy : 2 ≤ y := h.1
  have hy_pos : (0 : ℝ) < (y : ℝ) := by exact_mod_cast (by omega : 0 < y)
  have hST : (d12S x y : ℝ) ≤ (d12T t y : ℝ) := by
    exact_mod_cast (d12S_lt_d12T h).le
  have hsqrt_le : Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)
      ≤ 2 * Real.sqrt (d12T t y : ℝ) := by
    linarith [Real.sqrt_le_sqrt hST]
  have hsqrtT : Real.sqrt (d12T t y : ℝ) = 2 * (y : ℝ) ^ t := by
    dsimp [d12T]; push_cast
    rw [show (4 : ℝ) * (y : ℝ) ^ (2 * t) = (2 * (y : ℝ) ^ t) ^ 2 by ring]
    exact Real.sqrt_sq (by positivity)
  have hsum_le : Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ) ≤ 4 * (y : ℝ) ^ t := by
    linarith [hsqrt_le, hsqrtT]
  have hsum_pos : 0 < Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ) := by
    have : 0 < Real.sqrt (d12T t y : ℝ) := by rw [hsqrtT]; positivity
    linarith [Real.sqrt_nonneg (d12S x y : ℝ)]
  have hlog_le : Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ))
      ≤ Real.log 4 + (t : ℝ) * Real.log (y : ℝ) := by
    calc Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ))
        ≤ Real.log (4 * (y : ℝ) ^ t) := Real.log_le_log hsum_pos hsum_le
      _ = Real.log 4 + Real.log ((y : ℝ) ^ t) := Real.log_mul (by norm_num) (by positivity)
      _ = Real.log 4 + (t : ℝ) * Real.log (y : ℝ) := by rw [Real.log_pow]
  nlinarith

theorem d12ActivePrimeSum_eq (Y : ℝ) {t y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) :
    d12ActivePrimeSum Y t y = (t : ℝ) * Y * Real.log (y : ℝ) - Y * Real.log 3 := by
  have hy_ne : y ≠ 0 := by omega
  have h3_mem : (3 : ℕ) ∈ y.primeFactors := by
    rw [Nat.mem_primeFactors]
    exact ⟨Nat.prime_three, three_dvd_y_of_twelve_dvd h12, hy_ne⟩
  have hterm : ∀ p ∈ y.primeFactors,
      (((padicValNat p (d12T t y) : ℝ) / 2 - (if p = 2 ∨ p = 3 then 1 else 0)) * Y)
          * Real.log (p : ℝ)
        = (t : ℝ) * Y * ((padicValNat p y : ℝ) * Real.log (p : ℝ))
          - (if p = 3 then Y * Real.log 3 else 0) := by
    intro p hp
    have hp_prime : Nat.Prime p := Nat.prime_of_mem_primeFactors hp
    have : Fact p.Prime := ⟨hp_prime⟩
    by_cases hp2 : p = 2
    · subst hp2
      rw [padicValNat_two_d12T hy]; push_cast; norm_num; ring
    · by_cases hp3 : p = 3
      · subst hp3
        rw [padicValNat_three_d12T hy]; push_cast; norm_num; ring
      · have hval : padicValNat p (d12T t y) = 2 * t * padicValNat p y := by
          dsimp [d12T]
          rw [padicValNat.mul (by norm_num) (by positivity)]
          have hp_ndvd4 : ¬ p ∣ 4 := fun h4 =>
            hp2 ((Nat.prime_dvd_prime_iff_eq hp_prime Nat.prime_two).mp
              (hp_prime.dvd_of_dvd_pow (by simpa using h4 : p ∣ 2 ^ 2)))
          rw [padicValNat.eq_zero_of_not_dvd hp_ndvd4, zero_add, padicValNat.pow y (2 * t)]
        rw [hval, ite_eq_right (by omega), ite_eq_right hp3]; push_cast; ring
  dsimp [d12ActivePrimeSum]
  rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.mul_sum,
      sum_padicValNat_mul_log hy_ne]
  have hsum3 : ∑ p ∈ y.primeFactors, (if p = 3 then Y * Real.log 3 else 0) = Y * Real.log 3 := by
    rw [Finset.sum_ite_eq' y.primeFactors 3 (fun _ => Y * Real.log 3), ite_eq_left h3_mem]
  rw [hsum3]

theorem d12MMinSq_le_d12MSq {t x y : ℕ} (h : IsSol t x y) (ht : 12 ≤ t) (hy : 2000 < y) :
    d12MMinSq t ≤ d12MSq t x y := by
  dsimp [d12MMinSq, d12MSq]
  apply Real.rpow_le_rpow (by positivity) _ (by norm_num)
  have hy_ge : (2001 : ℝ) ≤ (y : ℝ) := by exact_mod_cast hy
  have hy_pos : (0 : ℝ) < (y : ℝ) := by linarith
  have hC_pos : (0 : ℝ) < (d12C y : ℝ) := by exact_mod_cast d12C_pos y
  have hC_le : (d12C y : ℝ) ≤ (3001 / 1000 : ℝ) * (y : ℝ) := by
    dsimp [d12C]; push_cast; linarith
  have hpow23 : (2000 : ℝ) ^ 23 ≤ (y : ℝ) ^ (2 * t - 1) := by
    calc (2000 : ℝ) ^ 23 ≤ (y : ℝ) ^ 23 := pow_le_pow_left₀ (by norm_num) (by linarith) 23
      _ ≤ (y : ℝ) ^ (2 * t - 1) := pow_le_pow_right₀ (by linarith) (by omega)
  have hCT : (d12C y : ℝ) ≤ (1 / 1000000 : ℝ) * (d12T t y : ℝ) := by
    dsimp [d12T]; push_cast
    have hsplit : (y : ℝ) ^ (2 * t) = (y : ℝ) * (y : ℝ) ^ (2 * t - 1) := by
      conv_lhs => rw [show 2 * t = 1 + (2 * t - 1) by omega, pow_add, pow_one]
    rw [hsplit]
    have hbig : (1000000 : ℝ) ≤ (y : ℝ) ^ (2 * t - 1) := by
      have : (1000000 : ℝ) ≤ (2000 : ℝ) ^ 23 := by norm_num
      linarith
    nlinarith
  have hS_ge : (999 / 1000 : ℝ) ^ 2 * (d12T t y : ℝ) ≤ (d12S x y : ℝ) := by
    have hTSC : (d12T t y : ℝ) = (d12S x y : ℝ) + (d12C y : ℝ) := by exact_mod_cast d12T_eq_add h
    have hT_nn : (0 : ℝ) ≤ (d12T t y : ℝ) := by positivity
    nlinarith
  have hsqrtS_ge : (999 / 1000 : ℝ) * Real.sqrt (d12T t y : ℝ) ≤ Real.sqrt (d12S x y : ℝ) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 999 / 1000), ← Real.sqrt_mul (by norm_num)]
    exact Real.sqrt_le_sqrt hS_ge
  have hsum_sq_ge : (1999 / 1000 : ℝ) ^ 2 * (d12T t y : ℝ)
      ≤ (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)) ^ 2 := by
    have hT_sq : Real.sqrt (d12T t y : ℝ) ^ 2 = (d12T t y : ℝ) := Real.sq_sqrt (by positivity)
    have hsum : (1999 / 1000 : ℝ) * Real.sqrt (d12T t y : ℝ)
        ≤ Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ) := by linarith
    have hmul := mul_le_mul hsum hsum (by positivity) (by positivity)
    rw [← sq, ← sq] at hmul
    nlinarith [hT_sq]
  have hbern : (1 + 23 / 2000 : ℝ) * (2000 : ℝ) ^ (2 * t - 1) ≤ (y : ℝ) ^ (2 * t - 1) := by
    have h23 : (1 + 23 / 2000 : ℝ) ≤ (2001 / 2000 : ℝ) ^ 23 := by
      have h := one_add_mul_le_pow (a := (1 / 2000 : ℝ)) (by norm_num) 23
      norm_num at h ⊢
    have hratio : (2001 / 2000 : ℝ) ^ (2 * t - 1) ≤ ((y : ℝ) / 2000) ^ (2 * t - 1) :=
      pow_le_pow_left₀ (by norm_num) (by linarith) (2 * t - 1)
    have h23_le : (2001 / 2000 : ℝ) ^ 23 ≤ (2001 / 2000 : ℝ) ^ (2 * t - 1) :=
      pow_le_pow_right₀ (by norm_num) (by omega)
    rw [div_pow (y : ℝ) 2000 (2 * t - 1)] at hratio
    have hle : (1 + 23 / 2000 : ℝ) ≤ (y : ℝ) ^ (2 * t - 1) / (2000 : ℝ) ^ (2 * t - 1) := by
      linarith
    rwa [le_div_iff₀ (by positivity)] at hle
  rw [le_div_iff₀ hC_pos]
  calc (16 / 3 : ℝ) * (2000 : ℝ) ^ (2 * t - 1) * (d12C y : ℝ)
      ≤ (16 / 3 : ℝ) * (2000 : ℝ) ^ (2 * t - 1) * ((3001 / 1000 : ℝ) * (y : ℝ)) := by
        nlinarith [hC_le, show (0 : ℝ) ≤ (2000 : ℝ) ^ (2 * t - 1) by positivity]
    _ = ((16 / 3 : ℝ) * (3001 / 1000 : ℝ)) * ((2000 : ℝ) ^ (2 * t - 1) * (y : ℝ)) := by ring
    _ ≤ ((1999 / 1000 : ℝ) ^ 2 * 4 * (1 + 23 / 2000 : ℝ)) * ((2000 : ℝ) ^ (2 * t - 1) * (y : ℝ)) := by
        nlinarith [show (0 : ℝ) ≤ (2000 : ℝ) ^ (2 * t - 1) * (y : ℝ) by positivity]
    _ = (1999 / 1000 : ℝ) ^ 2 * 4 * ((1 + 23 / 2000 : ℝ) * (2000 : ℝ) ^ (2 * t - 1) * (y : ℝ)) := by ring
    _ ≤ (1999 / 1000 : ℝ) ^ 2 * 4 * ((y : ℝ) ^ (2 * t - 1) * (y : ℝ)) := by
        nlinarith [hbern, hy_pos]
    _ = (1999 / 1000 : ℝ) ^ 2 * (d12T t y : ℝ) := by
        dsimp [d12T]; push_cast
        have hsplit : (y : ℝ) ^ (2 * t) = (y : ℝ) ^ (2 * t - 1) * (y : ℝ) := by
          conv_lhs => rw [show 2 * t = (2 * t - 1) + 1 by omega, pow_add, pow_one]
        rw [hsplit]; ring
    _ ≤ (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)) ^ 2 := hsum_sq_ge

end BranchAPartition

/-! ## Section 5: `D12LocalData`, Canonical Realization & `D12FixedIntervalSpectralInequality` -/

/-- Local-to-global data bundle for a single Branch A Goormaghtigh triple `(t, x, y)`,
with explicit finite-support predicates on `y.primeFactors`, `(d12S x y).primeFactors`,
and `(d12C y).primeFactors`. -/
structure D12LocalData (t x y : ℕ) where
  /-- Active prime contribution at `p ∈ y.primeFactors` (vanishes outside). -/
  activeGain : ℕ → ℝ
  /-- Free-fibre defect contribution at `p ∈ (d12S x y).primeFactors` (vanishes outside). -/
  freeDefect : ℕ → ℝ
  /-- Cusp defect contribution at `p ∈ (d12C y).primeFactors` (vanishes outside). -/
  cuspDefect : ℕ → ℝ
  /-- Wild `p = 2` active shortfall `β_2`. -/
  wildTwo : ℝ
  /-- Archimedean height term `2 * R * ((1/12) * log(√S + √T))`. -/
  archHeight : ℝ
  /-- Archimedean separation error term `R * log(1 + 1 / M^2)`. -/
  archErr : ℝ
  activeGain_support : ∀ p : ℕ, p ∉ y.primeFactors → activeGain p = 0
  freeDefect_support : ∀ p : ℕ, p ∉ (d12S x y).primeFactors → freeDefect p = 0
  cuspDefect_support : ∀ p : ℕ, p ∉ (d12C y).primeFactors → cuspDefect p = 0
  freeDefect_nonneg : ∀ p : ℕ, 0 ≤ freeDefect p
  cuspDefect_nonneg : ∀ p : ℕ, 0 ≤ cuspDefect p
  wildTwo_nonneg : 0 ≤ wildTwo

namespace D12LocalData

/-- Exact finite sum of active gains over `y.primeFactors`. -/
def activeSum {t x y : ℕ} (d : D12LocalData t x y) : ℝ :=
  ∑ p ∈ y.primeFactors, d.activeGain p

/-- Exact finite sum of free-fibre defects over `(d12S x y).primeFactors`. -/
def freeSum {t x y : ℕ} (d : D12LocalData t x y) : ℝ :=
  ∑ p ∈ (d12S x y).primeFactors, d.freeDefect p

/-- Exact finite sum of cusp defects over `(d12C y).primeFactors`. -/
def cuspSum {t x y : ℕ} (d : D12LocalData t x y) : ℝ :=
  ∑ p ∈ (d12C y).primeFactors, d.cuspDefect p

/-- `activeGain` decomposes cleanly into `{2}`, `{3}`, and `activeOddPrimes y`. -/
theorem activeSum_split {t x y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) (d : D12LocalData t x y) :
    d.activeSum = d.activeGain 2 + d.activeGain 3 + ∑ p ∈ activeOddPrimes y, d.activeGain p := by
  dsimp [activeSum]
  rw [y_primeFactors_eq_insert hy h12]
  have h2_not : (2 : ℕ) ∉ insert 3 (activeOddPrimes y) := by
    simp [activeOddPrimes]
  have h3_not : (3 : ℕ) ∉ activeOddPrimes y := by
    simp [activeOddPrimes]
  rw [Finset.sum_insert h2_not, Finset.sum_insert h3_not, add_assoc]

end D12LocalData

/-- Predicate asserting that `d : D12LocalData t x y` realizes the exact Branch A local
weights and archimedean terms of the optimal band `b : D12Band`. -/
structure IsValidD12LocalData (b : D12Band) {t x y : ℕ} (d : D12LocalData t x y) : Prop where
  activeGain_eq :
    ∀ p ∈ y.primeFactors,
      d.activeGain p =
        (((padicValNat p (d12T t y) : ℝ) / 2 - (if p = 2 ∨ p = 3 then 1 else 0)) * b.Y)
          * Real.log (p : ℝ)
  freeDefect_eq :
    ∀ p ∈ (d12S x y).primeFactors,
      d.freeDefect p = b.R * (deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ))
  cuspDefect_eq :
    ∀ p ∈ (d12C y).primeFactors,
      d.cuspDefect p = b.R * (deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ))
  wildTwo_eq : d.wildTwo = beta2OfVal b.Y (padicValNat 2 (d12T t y))
  archHeight_eq :
    d.archHeight =
      2 * b.R * ((1 / 12 : ℝ) * Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)))
  archErr_eq : d.archErr = b.R * Real.log (1 + 1 / d12MSq t x y)

theorem IsValidD12LocalData.activeSum_eq {b : D12Band} {t x y : ℕ} {d : D12LocalData t x y}
    (hv : IsValidD12LocalData b d) :
    d.activeSum = d12ActivePrimeSum b.Y t y := by
  dsimp [D12LocalData.activeSum, d12ActivePrimeSum]
  exact Finset.sum_congr rfl hv.activeGain_eq

theorem IsValidD12LocalData.freeSum_eq {b : D12Band} {t x y : ℕ} {d : D12LocalData t x y}
    (hv : IsValidD12LocalData b d) :
    d.freeSum =
      b.R * ∑ p ∈ (d12S x y).primeFactors,
        deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ) := by
  dsimp [D12LocalData.freeSum]
  rw [Finset.sum_congr rfl hv.freeDefect_eq, ← Finset.mul_sum]

theorem IsValidD12LocalData.cuspSum_eq {b : D12Band} {t x y : ℕ} {d : D12LocalData t x y}
    (hv : IsValidD12LocalData b d) :
    d.cuspSum =
      b.R * ∑ p ∈ (d12C y).primeFactors,
        deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ) := by
  dsimp [D12LocalData.cuspSum]
  rw [Finset.sum_congr rfl hv.cuspDefect_eq, ← Finset.mul_sum]

/-- Canonical `D12LocalData` bundle realizing the exact terms of `D12GlobalSpectralBound t`. -/
noncomputable def canonicalD12LocalData (t : ℕ) (ht : 12 ≤ t) (x y : ℕ) :
    D12LocalData t x y where
  activeGain p :=
    if p ∈ y.primeFactors then
      (((padicValNat p (d12T t y) : ℝ) / 2 - (if p = 2 ∨ p = 3 then 1 else 0)) * d12Y t)
        * Real.log (p : ℝ)
    else 0
  freeDefect p :=
    if p ∈ (d12S x y).primeFactors then
      d12R t * (deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ))
    else 0
  cuspDefect p :=
    if p ∈ (d12C y).primeFactors then
      d12R t * (deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ))
    else 0
  wildTwo := beta2OfVal (d12Y t) (padicValNat 2 (d12T t y))
  archHeight :=
    2 * d12R t * ((1 / 12 : ℝ) * Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)))
  archErr := d12R t * Real.log (1 + 1 / d12MSq t x y)
  activeGain_support p hp := ite_eq_right hp
  freeDefect_support p hp := ite_eq_right hp
  cuspDefect_support p hp := ite_eq_right hp
  freeDefect_nonneg p := by
    split_ifs with hp
    · have hR := (d12R_pos (by omega : 2 ≤ t)).le
      have hlog : 0 ≤ Real.log (p : ℝ) :=
        Real.log_nonneg (by exact_mod_cast (Nat.prime_of_mem_primeFactors hp).one_le)
      exact mul_nonneg hR (mul_nonneg (deltaFree_nonneg _) hlog)
    · exact le_refl 0
  cuspDefect_nonneg p := by
    split_ifs with hp
    · have hR := (d12R_pos (by omega : 2 ≤ t)).le
      have hlog : 0 ≤ Real.log (p : ℝ) :=
        Real.log_nonneg (by exact_mod_cast (Nat.prime_of_mem_primeFactors hp).one_le)
      exact mul_nonneg hR (mul_nonneg (deltaCusp_nonneg _) hlog)
    · exact le_refl 0
  wildTwo_nonneg := by
    dsimp [beta2OfVal]
    split_ifs
    · exact le_refl 0
    · exact mul_nonneg (d12Y_pos (by omega : 2 ≤ t)).le (Real.log_nonneg (by norm_num))

theorem canonicalD12LocalData_valid (t : ℕ) (ht : 12 ≤ t) (x y : ℕ) :
    IsValidD12LocalData (d12Band t ht) (canonicalD12LocalData t ht x y) where
  activeGain_eq p hp := by dsimp [canonicalD12LocalData]; exact ite_eq_left hp
  freeDefect_eq p hp := by dsimp [canonicalD12LocalData]; exact ite_eq_left hp
  cuspDefect_eq p hp := by dsimp [canonicalD12LocalData]; exact ite_eq_left hp
  wildTwo_eq := rfl
  archHeight_eq := rfl
  archErr_eq := rfl

/-- Connection between `canonicalD12LocalData`'s archimedean terms and the symmetric
two-embedding `(ι₊, ι₋)` average under arbitrary fundamental-unit scaling `ε^k`. -/
theorem canonicalD12LocalData_arch_eq_symmetric_avg (k : ℤ) (t : ℕ) (ht : 12 ≤ t) {x y : ℕ}
    (hy : 2 ≤ y) :
    (canonicalD12LocalData t ht x y).archHeight + (canonicalD12LocalData t ht x y).archErr
      = (1 / 2 : ℝ) *
          (d12ArchHeightScaledOfEmb ZSqrt3.embPlus ((ZSqrt3.epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3)
              (d12R t) t x y
            + d12ArchHeightScaledOfEmb ZSqrt3.embMinus ((ZSqrt3.epsUnit ^ k : ZSqrt3ˣ) : ZSqrt3)
                (d12R t) t x y) := by
  dsimp [canonicalD12LocalData]
  exact (symmetric_archHeight_eps_zpow_avg k (d12R t) (t := t) (x := x) hy).symm

/-- **OPEN EXTERNAL ANALYTIC HYPOTHESIS (`D12FixedIntervalSpectralInequality`)**:
The `SL₂(ℤ[√3])` fixed-interval dihedral `D₁₂` global spectral inequality
(`[EMW, Thm 3.5]` over `ℚ(√3)`), the direct `D₁₂` counterpart of
`OAI.NumberTheory.Beal.Cyclic.Global Shape.Local`.

**HONESTY:** This is an **OPEN external analytic hypothesis** (`[EMW, Thm 3.5]` over
`ℚ(√3)`). It is NOT proved in this file, and this file does **NOT** close `R1.H2` or
remove `GRH=1` on `t = 14..18`! -/
def D12FixedIntervalSpectralInequality : Prop :=
  ∀ (t : ℕ) (ht : 12 ≤ t) (x y : ℕ),
    IsSol t x y → 12 ∣ y → 2000 < y →
    ∀ (d : D12LocalData t x y),
      IsValidD12LocalData (d12Band t ht) d →
      d.activeSum ≤
        (d12Band t ht).C0
          + d.wildTwo
          + d.freeSum
          + d.cuspSum
          + d.archHeight
          + d.archErr

/-- **Main Bridge Theorem (unconditional given `D12FixedIntervalSpectralInequality`)**:
Instantiates `D12FixedIntervalSpectralInequality` at `canonicalD12LocalData` to recover
`D12GlobalSpectralBound t` for every `t ≥ 12`. -/
theorem d12GlobalSpectralBound_of_fixed_interval_ineq
    (hspec : D12FixedIntervalSpectralInequality) :
    ∀ t : ℕ, 12 ≤ t → D12GlobalSpectralBound t := by
  intro t ht x y h h12 hy
  have hraw := hspec t ht x y h h12 hy
    (canonicalD12LocalData t ht x y) (canonicalD12LocalData_valid t ht x y)
  have hv := canonicalD12LocalData_valid t ht x y
  rw [hv.activeSum_eq, hv.freeSum_eq, hv.cuspSum_eq, hv.wildTwo_eq,
      hv.archHeight_eq, hv.archErr_eq] at hraw
  simpa [d12Band] using hraw

/-- Exact equivalence between the abstract local-data formulation
`D12FixedIntervalSpectralInequality` and `∀ t, 12 ≤ t → D12GlobalSpectralBound t`. -/
theorem d12GlobalSpectralBound_iff_fixed_interval_ineq :
    D12FixedIntervalSpectralInequality ↔ ∀ t : ℕ, 12 ≤ t → D12GlobalSpectralBound t := by
  constructor
  · exact d12GlobalSpectralBound_of_fixed_interval_ineq
  · intro hg t ht x y h h12 hy d hv
    have hraw := hg t ht x y h h12 hy
    rw [hv.activeSum_eq, hv.freeSum_eq, hv.cuspSum_eq, hv.wildTwo_eq,
        hv.archHeight_eq, hv.archErr_eq]
    simpa [d12Band] using hraw

/-- Unconditional reduction from `D12GlobalSpectralBound t` to `D12SpectralHyp t`
for any `t ≥ 12`. -/
theorem d12SpectralHyp_of_global_bound {t : ℕ} (ht : 12 ≤ t)
    (hg : D12GlobalSpectralBound t) : D12SpectralHyp t := by
  intro x y h h12 hy
  have hR_pos : 0 < d12R t := d12R_pos (by omega)
  have hraw := hg x y h h12 hy
  have hbeta2 : beta2OfVal (d12Y t) (padicValNat 2 (d12T t y)) = 0 := by
    dsimp [beta2OfVal]
    exact ite_eq_left (even_padicValNat_two_d12T h.1)
  rw [d12ActivePrimeSum_eq (d12Y t) h.1 h12, hbeta2, add_zero] at hraw
  have hdef := local_defect_sum_le (d12R t) hR_pos.le (x := x) hy
  have harch := arch_height_bound (d12R t) hR_pos.le h
  have hM_le := d12MMinSq_le_d12MSq h ht hy
  have hM_log : Real.log (1 + 1 / d12MSq t x y) ≤ Real.log (1 + 1 / d12MMinSq t) := by
    have hMmin_pos : 0 < d12MMinSq t := d12MMinSq_pos t
    have hM_pos : 0 < d12MSq t x y := lt_of_lt_of_le hMmin_pos hM_le
    have hinv : 1 / d12MSq t x y ≤ 1 / d12MMinSq t := one_div_le_one_div_of_le hMmin_pos hM_le
    exact Real.log_le_log (by positivity) (by linarith)
  have hcomb :
      (t : ℝ) * d12Y t * Real.log (y : ℝ) - d12Beta3 t
        ≤ d12C0 t
          + (17 / 12 : ℝ) * d12R t * Real.log (y : ℝ)
          + (d12R t / 12) * (2 * (t : ℝ)) * Real.log (y : ℝ)
          + d12EpsInf t := by
    dsimp [d12Beta3, d12EpsInf]
    nlinarith [hraw, hdef, harch, hM_log]
  have hstep :
      ((t : ℝ) * d12Y t - (d12R t / 12) * (2 * (t : ℝ)) - (17 / 12 : ℝ) * d12R t)
          * Real.log (y : ℝ)
        ≤ d12C0 t + d12Beta3 t + d12EpsInf t := by
    linarith
  have hmul := mul_le_mul_of_nonneg_left hstep (show 0 ≤ 12 / d12R t by positivity)
  have hlhs : (12 / d12R t) *
        (((t : ℝ) * d12Y t - (d12R t / 12) * (2 * (t : ℝ)) - (17 / 12 : ℝ) * d12R t)
          * Real.log (y : ℝ))
      = d12Margin t * Real.log (y : ℝ) := by
    dsimp [d12Margin]
    field_simp [hR_pos.ne']
    ring
  rw [hlhs] at hmul
  exact hmul

/-- Direct corollary chaining `D12FixedIntervalSpectralInequality` straight to
`D12SpectralHyp t` for any `t ≥ 12`. -/
theorem d12SpectralHyp_of_fixed_interval_ineq
    (hspec : D12FixedIntervalSpectralInequality) {t : ℕ} (ht : 12 ≤ t) :
    D12SpectralHyp t :=
  d12SpectralHyp_of_global_bound ht (d12GlobalSpectralBound_of_fixed_interval_ineq hspec t ht)

/-- Combined corollary chaining `D12FixedIntervalSpectralInequality` straight into
`D12SpectralHyp t` for all `t ∈ {14, 15, 16, 17, 18}`.
**OPEN external hypothesis:** depends on `D12FixedIntervalSpectralInequality`. -/
theorem d12SpectralHyp_t14_to_t18_of_fixed_interval_ineq
    (hspec : D12FixedIntervalSpectralInequality) :
    ∀ t : ℕ, t ∈ ({14, 15, 16, 17, 18} : Set ℕ) → D12SpectralHyp t := by
  intro t ht
  have ht12 : 12 ≤ t := by
    rcases ht with rfl | rfl | rfl | rfl | rfl <;> norm_num
  exact d12SpectralHyp_of_fixed_interval_ineq hspec ht12

/-! ## Section 6: Axiom Audit -/

#print axioms ZSqrt3.embPlus_eps_mul_embMinus_eps
#print axioms ZSqrt3.embPlus_eps_pow_mul_invariant
#print axioms ZSqrt3.embPlus_eps_zpow_mul_invariant
#print axioms ZSqrt3.norm_eps_zpow_mul
#print axioms ZSqrt3.embPlus_ofInt_eq_embMinus_ofInt
#print axioms ZSqrt3.symmetric_emb_log_avg_eps_zpow_invariant
#print axioms SL2ZSqrt3.scaleEps_pow_mat
#print axioms SL2ZSqrt3.scaleEps_diag_balance
#print axioms d12Q_pos
#print axioms d12Q_lt_one
#print axioms d12Q_ge_eleven_twelfths
#print axioms d12Cm_gt_two
#print axioms d12B_div_d12A_gt_one
#print axioms d12R_pos
#print axioms d12Y_pos
#print axioms d12Y_lt_one
#print axioms d12MSq_unit_invariant
#print axioms symmetric_archHeight_eps_zpow_avg
#print axioms symmetric_archHeight_eq_rational
#print axioms y_primeFactors_eq_insert
#print axioms disjoint_two_three
#print axioms disjoint_activeOdd_two
#print axioms disjoint_activeOdd_three
#print axioms disjoint_free_two
#print axioms disjoint_free_three
#print axioms disjoint_cusp_two
#print axioms disjoint_cusp_three
#print axioms disjoint_activeOdd_free
#print axioms disjoint_activeOdd_cusp
#print axioms disjoint_free_cusp
#print axioms branchA_prime_classify
#print axioms activeOdd_two_t_dvd_val
#print axioms activeOdd_ndvd_S_and_C
#print axioms activeOdd_d12Poly_split
#print axioms activeOdd_d12Poly_at_sixth_root_val
#print axioms freePrime_properties
#print axioms freePrime_d12Poly_split
#print axioms cuspPrime_properties
#print axioms cuspPrime_d12Poly_split
#print axioms cuspPrime_d12Poly_at_zero_val
#print axioms wild_two_branchA_summary
#print axioms wild_three_branchA_summary
#print axioms D12LocalData.activeSum_split
#print axioms canonicalD12LocalData_valid
#print axioms canonicalD12LocalData_arch_eq_symmetric_avg
#print axioms d12GlobalSpectralBound_of_fixed_interval_ineq
#print axioms d12GlobalSpectralBound_iff_fixed_interval_ineq
#print axioms d12SpectralHyp_of_global_bound
#print axioms d12SpectralHyp_of_fixed_interval_ineq
#print axioms d12SpectralHyp_t14_to_t18_of_fixed_interval_ineq

end D12LocalGlobalBridge
