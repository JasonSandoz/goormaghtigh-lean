/-
  Standalone Mathlib-only D₁₂ Fixed-Interval Spectral Core (`D12SpectralCore`)
  for Goormaghtigh m = 3, n = 2t, Branch A (12 ∣ y):
    IsSol t x y := 2 ≤ y ∧ 2 ≤ x ∧ (x ^ 2 + x + 1) * (y - 1) = y ^ (2 * t) - 1

  *** HONESTY NOTICE (READ CAREFULLY) ***
  `D12GlobalSpectralBound t` below is an **OPEN analytic leaf** encapsulating the
  fixed-interval dihedral `D₁₂` free-fibre global spectral inequality at optimal band
  `m = n = 2t` (Pham `2612.03212v2` §4.1–4.2, Prop. 4.1(ii), Tables 3–5;
  `emw_d12_primary_audit.md` §2.3, §3).
  Discharging `D12GlobalSpectralBound` unconditionally in Lean 4 requires generalizing
  `OAI/NumberTheory/Beal/` (`Spectral.Flag.mat : Matrix (Fin 2) (Fin 2) ℤ`,
  `Gal(K/ℚ)` across 40+ files) to `SL_2(ℤ[√3])` / `Gal(K/ℚ(√3))`.
  This file does **NOT** close `R1.H2` and does **NOT** remove `GRH=1` on `t = 14..18`
  until `D12GlobalSpectralBound` is proved!

  Zero `drafts.*` imports, zero `OAI` imports, zero `sorry`, zero `sorryAx`,
  zero `native_decide`, strictly standard axioms `{propext, Classical.choice, Quot.sound}`.

  Contents:
    1. Concrete `ℤ[√3]` ring (`ZSqrt3`): `CommRing`, conjugation `conj`, multiplicative
       norm `norm z = z.a^2 - 3 * z.b^2`, fundamental unit `eps = ⟨2, 1⟩`, two real
       embeddings `embPlus`, `embMinus : ZSqrt3 →+* ℝ` with `embPlus z * embMinus z = norm z`
       and injectivity via `Nat.Prime.irrational_sqrt Nat.prime_three`.
    2. `SL2ZSqrt3` (2×2 matrices over `ZSqrt3` with `det = 1`), flag rotation `flagRot`,
       order-12 rotation `rot12` (`rot12^6 = -I`, `rot12^12 = I`), dihedral reflection
       `refl12` (`refl12^2 = I`, `refl12 * rot12 * refl12 = rot12⁻¹`), hyperbolic unit
       matrix `scaleEps`, Goormaghtigh `D₁₂` cover data `T = 4 * y^(2*t)`,
       `S = (y - 1) * (2*x + 1)^2`, `C = 3*y + 1`, `IsSol t x y → T = S + C`, and
       polynomial identity `F(U) = 4 * C * (U^6 - 1) - T * U^12`.
    3. Exact Branch A (`12 ∣ y`) coprimality, `padicValNat` theorems (`v_2(T)` even `≥ 50`
       for `t ≥ 12`, `v_3(T) ≥ 2*t`), and local defect bounds from `2612.03212v2`
       Prop. 4.1(ii) & Table 4:
         - Free fibre `S = (y-1)(2x+1)^2`: `Δ_free ≤ 1/2` ⇒ `≤ (1/2) R log(y-1)` (`6` units)
         - Cusp `C = 3y+1`: `Δ_cusp ≤ 11/12` ⇒ `≤ (11/12) R log(3y+1)` (`11` units)
         - Combined `6 + 11 = 17` units of `R/12`, `β_2 = 0`, `β_3 ≤ Y_n log 3`,
           archimedean height bound, and exact `M^2 ≥ d12MMinSq t` bound for `y > 2000`.
    4. Exact mirror of `D12SpectralHyp` from `drafts/t14_t18_d12_sieve_closed.lean`,
       clean analytic leaf `D12GlobalSpectralBound`, and unconditional reduction
       `d12SpectralHyp_of_global_bound` for `t ∈ {14, 15, 16, 17, 18}` (plus combined
       `d12SpectralHyp_t14_to_t18_of_global_bound`).
-/

import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.MinimalAxioms
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.NumberTheory.Padics.PadicVal.Basic
import Mathlib.NumberTheory.Real.Irrational
import Mathlib.RingTheory.Coprime.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Zify

namespace D12SpectralCore

/-! ## Section 1: Concrete `ℤ[√3]` Ring (`ZSqrt3`) -/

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

end ZSqrt3

/-! ## Section 2: `SL2ZSqrt3` and `D₁₂` Dihedral Cover Geometry -/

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
  apply ext
  simp [Matrix.mul_assoc]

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

/-- Flag rotation matrix `!![-e, 1; -1, 0] ∈ SL₂(ℤ[√3])` generalizing
`OAI/NumberTheory/Beal/Cyclic/Directions.lean` (`e ∈ {0, 1}` for `C₄, C₆`,
and `e = -√3` for `D₁₂`). -/
def flagRot (e : ZSqrt3) : SL2ZSqrt3 :=
  ⟨!![-e, 1; -1, 0], by
    rw [det_two]
    simp⟩

/-- Order-12 rotation in `SL₂(ℤ[√3])` corresponding to `e = -√3` (`ζ₁₂ + ζ₁₂⁻¹ = √3`). -/
def rot12 : SL2ZSqrt3 := flagRot (-ZSqrt3.sqrt3)

theorem rot12_mat : rot12.mat = !![ZSqrt3.sqrt3, 1; -1, 0] := by
  funext i j; fin_cases i <;> fin_cases j <;> simp [rot12, flagRot]

theorem rot12_pow_two_mat : (rot12 ^ 2).mat = !![⟨2, 0⟩, ZSqrt3.sqrt3; -ZSqrt3.sqrt3, -1] := by
  rw [sq, mul_mat, rot12_mat]
  funext i j
  rw [Matrix.mul_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> (simp [ZSqrt3.sqrt3]; try (ext <;> simp))

theorem rot12_pow_three_mat :
    (rot12 ^ 3).mat = !![ZSqrt3.sqrt3, ⟨2, 0⟩; ⟨-2, 0⟩, -ZSqrt3.sqrt3] := by
  rw [show (3 : ℕ) = 2 + 1 by rfl, pow_add, pow_one, mul_mat, rot12_pow_two_mat, rot12_mat]
  funext i j
  rw [Matrix.mul_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> (simp [ZSqrt3.sqrt3]; try (ext <;> simp))

theorem rot12_pow_six_eq_neg_one : rot12 ^ 6 = -1 := by
  apply ext
  rw [show (6 : ℕ) = 3 * 2 by rfl, pow_mul, sq, mul_mat, rot12_pow_three_mat, neg_mat, one_mat]
  funext i j
  rw [Matrix.mul_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> (simp [ZSqrt3.sqrt3]; try (ext <;> simp))

theorem rot12_pow_twelve_eq_one : rot12 ^ 12 = 1 := by
  apply ext
  rw [show (12 : ℕ) = 6 * 2 by rfl, pow_mul, rot12_pow_six_eq_neg_one, sq, mul_mat, neg_mat, one_mat]
  funext i j; fin_cases i <;> fin_cases j <;> simp

/-- Dihedral reflection `refl12 ∈ GL₂(ℤ[√3])` (`det = -1`, `refl12^2 = I`,
`refl12 * rot12 * refl12 = rot12⁻¹`), realizing the `D₁₂` action on `ℙ¹(ℚ(√3))`. -/
def refl12 : Matrix (Fin 2) (Fin 2) ZSqrt3 := !![1, 0; -ZSqrt3.sqrt3, -1]

theorem refl12_det : refl12.det = -1 := by
  rw [det_two]; simp [refl12]

theorem refl12_sq : refl12 * refl12 = 1 := by
  funext i j
  rw [Matrix.mul_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> simp [refl12, ZSqrt3.sqrt3]

theorem refl12_conj_rot12 : refl12 * rot12.mat * refl12 = (rot12⁻¹).mat := by
  rw [inv_mat, rot12_mat]
  funext i j
  rw [Matrix.mul_apply, Fin.sum_univ_two, Matrix.mul_apply, Fin.sum_univ_two,
      Matrix.mul_apply, Fin.sum_univ_two]
  fin_cases i <;> fin_cases j <;> simp [refl12, ZSqrt3.sqrt3]

/-- Hyperbolic scaling matrix `diag(ε, conj ε) ∈ SL₂(ℤ[√3])` from the fundamental unit `ε = 2 + √3`. -/
def scaleEps : SL2ZSqrt3 :=
  ⟨!![ZSqrt3.eps, 0; 0, ZSqrt3.conj ZSqrt3.eps], by
    rw [det_two]; simp [ZSqrt3.eps_mul_conj]⟩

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

/-- Completing-the-square identity for `F(U) = 4 * C * (U^6 - 1) - T * U^12` when `T = S + C`:
`T * F(U) = -((T * U^6 - 2 * C)^2 + 4 * C * S)`. -/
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

theorem d12Poly_root_sq_eq {R : Type*} [CommRing R] (T S C U : R)
    (hTSC : T = S + C) (hroot : d12Poly T C U = 0) :
    (T * U ^ 6 - 2 * C) ^ 2 = -4 * C * S := by
  have h := d12Poly_complete_square T S C U hTSC
  rw [hroot, mul_zero] at h
  linear_combination h

/-- Goormaghtigh specialization of the `D₁₂` polynomial identity over any `CommRing R`
(including `ZSqrt3` and `ℝ`). -/
theorem d12Poly_goorm_identity {R : Type*} [CommRing R] {t x y : ℕ} (h : IsSol t x y) (U : R) :
    (d12T t y : R) * d12Poly (d12T t y : R) (d12C y : R) U =
      -(((d12T t y : R) * U ^ 6 - 2 * (d12C y : R)) ^ 2 + 4 * (d12C y : R) * (d12S x y : R)) := by
  apply d12Poly_complete_square
  have heq : (d12T t y : R) = ((d12S x y + d12C y : ℕ) : R) := congrArg Nat.cast (d12T_eq_add h)
  simpa using heq

end SL2ZSqrt3

open SL2ZSqrt3

/-! ## Section 3: Exact Branch A (`12 ∣ y`) Coprimality, Valuations & Local Defect Bounds -/

section BranchA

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
  rcases Nat.Prime.dvd_mul Nat.prime_two |>.mp hd with h | h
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

theorem not_two_dvd_d12S_mul_C {x y : ℕ} (hy : 2 ≤ y) (h12 : 12 ∣ y) :
    ¬ 2 ∣ d12S x y * d12C y := by
  intro hd
  rcases Nat.Prime.dvd_mul Nat.prime_two |>.mp hd with h | h
  · exact not_two_dvd_d12S hy h12 h
  · exact not_two_dvd_d12C h12 h

theorem not_three_dvd_d12S_mul_C {t x y : ℕ} (h : IsSol t x y) (h12 : 12 ∣ y) (ht : 1 ≤ t) :
    ¬ 3 ∣ d12S x y * d12C y := by
  intro hd
  rcases Nat.Prime.dvd_mul Nat.prime_three |>.mp hd with hS | hC
  · exact not_three_dvd_d12S h h12 ht hS
  · exact not_three_dvd_d12C h12 hC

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

/-! ### Exact `padicValNat` Theorems for `T = 4 * y^(2*t)` -/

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

/-! ### Exact Local Defect Bounds (`2612.03212v2` Prop. 4.1(ii) & Table 4) -/

/-- Free-fibre local defect `Δ_p` at `p ∣ S` (`2612.03212v2` Table 4):
`1/2` if `v_p(S) = 1`, `0` if `v_p(S) ≥ 2` (or `= 0`). -/
noncomputable def deltaFree (s : ℕ) : ℝ := if s = 1 then 1 / 2 else 0

/-- Cusp local defect `Δ_p` at `p ∣ C` (`2612.03212v2` Table 4):
`max(0, 1 - κ_p / 12)` for `κ_p ≥ 1`, and `0` when `κ_p = 0`. -/
noncomputable def deltaCusp (κ : ℕ) : ℝ := if κ = 0 then 0 else max 0 (1 - (κ : ℝ) / 12)

theorem deltaFree_nonneg (s : ℕ) : 0 ≤ deltaFree s := by
  dsimp [deltaFree]; split_ifs <;> norm_num

theorem deltaCusp_nonneg (κ : ℕ) : 0 ≤ deltaCusp κ := by
  dsimp [deltaCusp]; split_ifs
  · exact le_refl 0
  · exact le_max_left 0 _

theorem deltaFree_le_half_mul (s : ℕ) : deltaFree s ≤ (1 / 2 : ℝ) * (s : ℝ) := by
  dsimp [deltaFree]
  split_ifs with hs
  · rw [hs]; norm_num
  · positivity

theorem deltaCusp_le_eleven_twelfths_mul (κ : ℕ) :
    deltaCusp κ ≤ (11 / 12 : ℝ) * (κ : ℝ) := by
  dsimp [deltaCusp]
  split_ifs with h0
  · positivity
  · apply max_le
    · positivity
    · have hκ1 : (1 : ℝ) ≤ (κ : ℝ) := by exact_mod_cast (by omega : 1 ≤ κ)
      linarith

/-- Helper: `∑_{p ∈ n.primeFactors} v_p(n) * log p = log n` for `n ≠ 0`. -/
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

/-- Exact local defect bound on the free fibre `S = (y - 1) * (2x + 1)^2`:
for every prime `p ∣ S`, `Δ_free(v_p(S)) ≤ (1/2) * v_p(y - 1)` (since any prime dividing
`2x + 1` has `v_p(S) ≥ 2`, forcing `Δ_free(v_p(S)) = 0`). -/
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

/-- Total free-fibre defect on `S = (y - 1) * (2x + 1)^2` is `≤ (1/2) * R * log(y - 1)`
(`6` units of `R / 12`). -/
theorem freeFibre_defect_S_le (R : ℝ) (hR : 0 ≤ R) {x y : ℕ} (hy : 2 ≤ y) :
    R * ∑ p ∈ (d12S x y).primeFactors,
        deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ)
      ≤ (1 / 2 : ℝ) * R * Real.log ((y - 1 : ℕ) : ℝ) := by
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
          congr 1
          symm
          apply Finset.sum_subset
          · intro p hp
            rw [Nat.mem_primeFactors] at hp ⊢
            exact ⟨hp.1, dvd_mul_of_dvd_left hp.2.1 _, hS_ne⟩
          · intro p hp_in hp_not
            have hp_ndvd : ¬ p ∣ y - 1 := by
              intro hd
              apply hp_not
              rw [Nat.mem_primeFactors]
              exact ⟨Nat.prime_of_mem_primeFactors hp_in, hd, by omega⟩
            rw [padicValNat.eq_zero_of_not_dvd hp_ndvd]
            simp
  rw [sum_padicValNat_mul_log (by omega : y - 1 ≠ 0)] at hsum_le
  nlinarith

/-- Total free-fibre defect on `S` bounded by `(1/2) * R * log y`. -/
theorem freeFibre_defect_S_le_log_y (R : ℝ) (hR : 0 ≤ R) {x y : ℕ} (hy : 2 ≤ y) :
    R * ∑ p ∈ (d12S x y).primeFactors,
        deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ)
      ≤ (1 / 2 : ℝ) * R * Real.log (y : ℝ) := by
  have h1 := freeFibre_defect_S_le R hR (x := x) hy
  have hlog : Real.log ((y - 1 : ℕ) : ℝ) ≤ Real.log (y : ℝ) :=
    Real.log_le_log (by exact_mod_cast (by omega : 0 < y - 1)) (by exact_mod_cast (by omega : y - 1 ≤ y))
  nlinarith

/-- Total cusp defect on `C = 3y + 1` is `≤ (11/12) * R * log(3y + 1)` (`11` units of `R / 12`). -/
theorem cusp_defect_C_le (R : ℝ) (hR : 0 ≤ R) (y : ℕ) :
    R * ∑ p ∈ (d12C y).primeFactors,
        deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ)
      ≤ (11 / 12 : ℝ) * R * Real.log (d12C y : ℝ) := by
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
  nlinarith

/-- Total cusp defect bound splitting `log(3y + 1) ≤ log y + log(3 + 1/2000)` for `y > 2000`. -/
theorem cusp_defect_C_le_log_y (R : ℝ) (hR : 0 ≤ R) {y : ℕ} (hy : 2000 < y) :
    R * ∑ p ∈ (d12C y).primeFactors,
        deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ)
      ≤ (11 / 12 : ℝ) * R * Real.log (y : ℝ)
        + (11 / 12 : ℝ) * R * Real.log (3 + 1 / 2000 : ℝ) := by
  have h1 := cusp_defect_C_le R hR y
  have hy_pos : (0 : ℝ) < (y : ℝ) := by exact_mod_cast (by omega : 0 < y)
  have hC_le : (d12C y : ℝ) ≤ (y : ℝ) * (3 + 1 / 2000 : ℝ) := by
    dsimp [d12C]
    have hyR : (2000 : ℝ) ≤ (y : ℝ) := by exact_mod_cast hy.le
    push_cast
    linarith
  have hlog : Real.log (d12C y : ℝ) ≤ Real.log (y : ℝ) + Real.log (3 + 1 / 2000 : ℝ) := by
    calc Real.log (d12C y : ℝ)
        ≤ Real.log ((y : ℝ) * (3 + 1 / 2000 : ℝ)) :=
          Real.log_le_log (by exact_mod_cast d12C_pos y) hC_le
      _ = Real.log (y : ℝ) + Real.log (3 + 1 / 2000 : ℝ) :=
          Real.log_mul hy_pos.ne' (by norm_num)
  nlinarith

/-- Exact defect coefficient identity: `6 + 11 = 17` units of `R / 12`. -/
theorem combined_defect_units_eq (R : ℝ) :
    (1 / 2 : ℝ) * R + (11 / 12 : ℝ) * R = (17 / 12 : ℝ) * R := by ring

/-- Combined free-fibre + cusp defect bound on Branch A (`y > 2000`). -/
theorem local_defect_sum_le (R : ℝ) (hR : 0 ≤ R) {x y : ℕ} (hy : 2000 < y) :
    R * (∑ p ∈ (d12S x y).primeFactors,
            deltaFree (padicValNat p (d12S x y)) * Real.log (p : ℝ))
      + R * (∑ p ∈ (d12C y).primeFactors,
            deltaCusp (padicValNat p (d12C y)) * Real.log (p : ℝ))
      ≤ (17 / 12 : ℝ) * R * Real.log (y : ℝ)
        + (11 / 12 : ℝ) * R * Real.log (3 + 1 / 2000 : ℝ) := by
  have hy2 : 2 ≤ y := by omega
  have hS := freeFibre_defect_S_le_log_y R hR (x := x) hy2
  have hC := cusp_defect_C_le_log_y R hR hy
  linarith [combined_defect_units_eq R]

/-- On Branch A (`4 ∣ y`), `m_2 = v_2(T)` is even (`≥ 50` for `t ≥ 12`), so `q_2 = 1`
and the `p = 2` active shortfall `β_2` is identically `0`. -/
noncomputable def beta2OfVal (Y : ℝ) (m2 : ℕ) : ℝ :=
  if Even m2 then 0 else Y * Real.log 2

theorem beta2_d12T_eq_zero (Y : ℝ) {t y : ℕ} (hy : 2 ≤ y) :
    beta2OfVal Y (padicValNat 2 (d12T t y)) = 0 := by
  dsimp [beta2OfVal]
  exact ite_eq_left (even_padicValNat_two_d12T hy)

/-- For `n ≥ 5` and `m_3 ≥ n`, the `p = 3` active ratio `q_3 = 1 - 1 / (m_3 - 2)` strictly
exceeds the band ratio `q_n = 1 - 2 / n`. -/
theorem q3_gt_qn {n m3 : ℕ} (hn : 5 ≤ n) (hm3 : n ≤ m3) :
    1 - 2 / (n : ℝ) < 1 - 1 / ((m3 : ℝ) - 2) := by
  have hnR : (5 : ℝ) ≤ (n : ℝ) := by exact_mod_cast hn
  have hm3R : (n : ℝ) ≤ (m3 : ℝ) := by exact_mod_cast hm3
  have hpos1 : (0 : ℝ) < (n : ℝ) := by linarith
  have hpos2 : (0 : ℝ) < (m3 : ℝ) - 2 := by linarith
  have hfrac : 1 / ((m3 : ℝ) - 2) < 2 / (n : ℝ) := by
    rw [div_lt_div_iff₀ hpos2 hpos1]
    linarith
  linarith

/-- Since `G(q_3) ≥ Y_n`, the `p = 3` active shortfall relative to `(m_3 / 2) * Y_n * log 3`
is at most `Y_n * log 3`. -/
theorem beta3_le_Yn_log3 {m3 : ℕ} {Yn G3 : ℝ} (_hY : 0 ≤ Yn) (hG : Yn ≤ G3) (hm3 : 2 ≤ m3) :
    ((m3 : ℝ) / 2) * Yn * Real.log 3 - ((m3 : ℝ) / 2 - 1) * G3 * Real.log 3
      ≤ Yn * Real.log 3 := by
  have hlog3 : 0 ≤ Real.log (3 : ℝ) := Real.log_nonneg (by norm_num)
  have hcoef : 0 ≤ (m3 : ℝ) / 2 - 1 := by
    have : (2 : ℝ) ≤ (m3 : ℝ) := by exact_mod_cast hm3
    linarith
  have hmul : ((m3 : ℝ) / 2 - 1) * Yn * Real.log 3 ≤ ((m3 : ℝ) / 2 - 1) * G3 * Real.log 3 := by
    nlinarith [mul_le_mul_of_nonneg_left hG hcoef]
  linarith

/-- Archimedean height upper bound from `2612.03212v2` Prop. 4.1(ii):
`2 * R * ((1/12) * log(√S + √T)) ≤ (R/12) * (2t) * log y + (R/6) * log 4`. -/
theorem arch_height_bound (R : ℝ) (hR : 0 ≤ R) {t x y : ℕ} (h : IsSol t x y) :
    2 * R * ((1 / 12 : ℝ) * Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)))
      ≤ (R / 12) * (2 * (t : ℝ)) * Real.log (y : ℝ) + (R / 6) * Real.log 4 := by
  have hy : 2 ≤ y := h.1
  have hy_pos : (0 : ℝ) < (y : ℝ) := by exact_mod_cast (by omega : 0 < y)
  have hST : (d12S x y : ℝ) ≤ (d12T t y : ℝ) := by
    exact_mod_cast (d12S_lt_d12T h).le
  have hsqrt_le : Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)
      ≤ 2 * Real.sqrt (d12T t y : ℝ) := by
    have := Real.sqrt_le_sqrt hST
    linarith
  have hsqrtT : Real.sqrt (d12T t y : ℝ) = 2 * (y : ℝ) ^ t := by
    dsimp [d12T]
    push_cast
    rw [show (4 : ℝ) * (y : ℝ) ^ (2 * t) = (2 * (y : ℝ) ^ t) ^ 2 by ring]
    exact Real.sqrt_sq (by positivity)
  have hsum_le : Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ) ≤ 4 * (y : ℝ) ^ t := by
    linarith [hsqrt_le, hsqrtT]
  have hsum_pos : 0 < Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ) := by
    have : 0 < Real.sqrt (d12T t y : ℝ) := by rw [hsqrtT]; positivity
    have : 0 ≤ Real.sqrt (d12S x y : ℝ) := Real.sqrt_nonneg _
    linarith
  have hlog_le : Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ))
      ≤ Real.log 4 + (t : ℝ) * Real.log (y : ℝ) := by
    calc Real.log (Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ))
        ≤ Real.log (4 * (y : ℝ) ^ t) := Real.log_le_log hsum_pos hsum_le
      _ = Real.log 4 + Real.log ((y : ℝ) ^ t) := Real.log_mul (by norm_num) (by positivity)
      _ = Real.log 4 + (t : ℝ) * Real.log (y : ℝ) := by rw [Real.log_pow]
  nlinarith

/-- Exact active prime sum over `y.primeFactors` on Branch A (`12 ∣ y`):
at `p ≥ 5` the weight is `v_p(T)/2 = t * v_p(y)`, at `p = 2` it is `v_2(T)/2 - 1 = t * v_2(y)`
(so `β_2 = 0`), and at `p = 3` it is `v_3(T)/2 - 1 = t * v_3(y) - 1` (so `β_3 = Y * log 3`). -/
noncomputable def d12ActivePrimeSum (Y : ℝ) (t y : ℕ) : ℝ :=
  ∑ p ∈ y.primeFactors,
    (((padicValNat p (d12T t y) : ℝ) / 2 - (if p = 2 ∨ p = 3 then 1 else 0)) * Y)
      * Real.log (p : ℝ)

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
      rw [padicValNat_two_d12T hy]
      push_cast
      norm_num
      ring
    · by_cases hp3 : p = 3
      · subst hp3
        rw [padicValNat_three_d12T hy]
        push_cast
        norm_num
        ring
      · have hval : padicValNat p (d12T t y) = 2 * t * padicValNat p y := by
          dsimp [d12T]
          rw [padicValNat.mul (by norm_num) (by positivity)]
          have hp_ndvd4 : ¬ p ∣ 4 := by
            intro h4
            have h2sq : p ∣ 2 ^ 2 := by simpa using h4
            have h2 : p ∣ 2 := hp_prime.dvd_of_dvd_pow h2sq
            exact hp2 ((Nat.prime_dvd_prime_iff_eq hp_prime Nat.prime_two).mp h2)
          rw [padicValNat.eq_zero_of_not_dvd hp_ndvd4, zero_add,
              padicValNat.pow y (2 * t)]
        rw [hval, ite_eq_right (by omega), ite_eq_right hp3]
        push_cast
        ring
  dsimp [d12ActivePrimeSum]
  rw [Finset.sum_congr rfl hterm, Finset.sum_sub_distrib, ← Finset.mul_sum,
      sum_padicValNat_mul_log hy_ne]
  have hsum3 : ∑ p ∈ y.primeFactors, (if p = 3 then Y * Real.log 3 else 0) = Y * Real.log 3 := by
    rw [Finset.sum_ite_eq' y.primeFactors 3 (fun _ => Y * Real.log 3), ite_eq_left h3_mem]
  rw [hsum3]

end BranchA

/-! ## Section 4: Verbatim `D12SpectralHyp` Mirror & Open Analytic Leaf `D12GlobalSpectralBound`

**OPEN ANALYTIC LEAF NOTICE:**
`D12GlobalSpectralBound t` below is an **OPEN analytic leaf** encoding the fixed-interval
dihedral `D₁₂` free-fibre master inequality at optimal band `m = n = 2t`
(Pham `2612.03212v2` §4.2, Prop. 4.1(ii), Tables 3–5).
This file does **NOT** close `R1.H2` and does **NOT** remove `GRH=1` on `t = 14..18`
until `D12GlobalSpectralBound` is discharged via the `SL₂(ℤ[√3])` / `Gal(K/ℚ(√3))`
generalization of `OAI/NumberTheory/Beal/`. -/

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
**OPEN external hypothesis** — does NOT close `R1.H2` until `D12GlobalSpectralBound` is proved. -/
def D12SpectralHyp (t : ℕ) : Prop :=
  ∀ x y : ℕ, IsSol t x y → 12 ∣ y → 2000 < y →
    d12Margin t * Real.log y ≤ d12Rhs t

/-- Actual spectral separation parameter `M^2 = ((√S + √T)^2 / C)^(1/6)` for `(t, x, y)`. -/
def d12MSq (t x y : ℕ) : ℝ :=
  ((Real.sqrt (d12S x y : ℝ) + Real.sqrt (d12T t y : ℝ)) ^ 2 / (d12C y : ℝ)) ^ (1 / 6 : ℝ)

/-- **OPEN ANALYTIC LEAF (`D12GlobalSpectralBound t`)**:
Raw fixed-interval dihedral `D₁₂` global spectral inequality at optimal band `m = n = 2t`
on Goormaghtigh Branch A (`12 ∣ y`, `y > 2000`), directly reflecting Pham `2612.03212v2`
§4.2, Prop. 4.1(ii), Tables 3–5 with explicit:
  - `T = d12T t y`, `S = d12S x y`, `C = d12C y`,
  - `Y_n = d12Y t`, `R_n = d12R t`, `θ_safe = d12ThetaSafe t` (inside `d12C0 t`),
  - `β_2 = beta2OfVal (d12Y t) (padicValNat 2 (d12T t y))` (proved `= 0`),
  - `β_3 = d12Beta3 t` (via `d12ActivePrimeSum`),
  - local defect sums `deltaFree` on `S` and `deltaCusp` on `C`,
  - archimedean height `2 * R_n * ((1/12) * log(√S + √T)) + R_n * log(1 + 1 / M^2)`.

**HONESTY:** This is an **OPEN analytic leaf**. It is NOT proved in this file, and this
file does NOT close `R1.H2` or remove `GRH=1` on `t = 14..18` until it is proved! -/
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

theorem d12R_pos {t : ℕ} (ht : 2 ≤ t) : 0 < d12R t := by
  have htR : (2 : ℝ) ≤ (t : ℝ) := by exact_mod_cast ht
  have hq_pos : 0 < d12Q t := by
    dsimp [d12Q]
    have : 2 / (2 * (t : ℝ)) ≤ 1 / 2 := by
      rw [div_le_div_iff₀ (by linarith) (by norm_num)]
      linarith
    linarith
  have hq_lt1 : d12Q t < 1 := by
    dsimp [d12Q]
    have : 0 < 2 / (2 * (t : ℝ)) := by positivity
    linarith
  have hqq_pos : 0 < d12QQ t := by dsimp [d12QQ]; nlinarith
  have hqq_lt1 : d12QQ t < 1 := by
    dsimp [d12QQ]
    have : 0 < (1 - d12Q t) ^ 2 := sq_pos_of_pos (by linarith)
    nlinarith
  have hcm_gt2 : 2 < d12Cm t := by
    dsimp [d12Cm]
    rw [lt_div_iff₀ hqq_pos]
    linarith
  have harg_pos : 0 < 1 - 1 / d12Cm t := by
    have : 1 / d12Cm t < 1 / 2 := one_div_lt_one_div_of_lt (by norm_num) hcm_gt2
    linarith
  have hsq_pos : 0 < Real.sqrt (1 - 1 / d12Cm t) := Real.sqrt_pos.mpr harg_pos
  have hb_gt1 : 1 < d12B t := by dsimp [d12B]; linarith
  have hb_pos : 0 < d12B t := by linarith
  have ha_eq : 1 / d12A t = d12Cm t * d12B t := by dsimp [d12A]; field_simp
  have hcm_b_gt : 1 / d12B t < d12Cm t * d12B t := by
    have h1 : 1 / d12B t < 1 := by rw [div_lt_one hb_pos]; exact hb_gt1
    have h2 : (1 : ℝ) < d12Cm t * d12B t := by nlinarith
    linarith
  dsimp [d12R]
  rw [ha_eq]
  linarith

theorem d12MMinSq_pos (t : ℕ) : 0 < d12MMinSq t := by
  dsimp [d12MMinSq]
  positivity

/-- For `t ≥ 12` and `y > 2000`, the actual separation parameter `M^2` exceeds `d12MMinSq t`. -/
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
    dsimp [d12T]
    push_cast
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
    have hpow_div : ((y : ℝ) / 2000) ^ (2 * t - 1) = (y : ℝ) ^ (2 * t - 1) / (2000 : ℝ) ^ (2 * t - 1) :=
      div_pow (y : ℝ) 2000 (2 * t - 1)
    rw [hpow_div] at hratio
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

/-- **Core Reduction Theorem (unconditional given `D12GlobalSpectralBound t`)**:
Combines `D12GlobalSpectralBound t` with all unconditionally proved Branch A identities
(`d12ActivePrimeSum_eq`, `beta2_d12T_eq_zero`, `local_defect_sum_le`, `arch_height_bound`,
`d12MMinSq_le_d12MSq`) to produce the exact `D12SpectralHyp t` inequality mirrored from
`drafts/t14_t18_d12_sieve_closed.lean`. -/
theorem d12SpectralHyp_of_global_bound {t : ℕ} (ht : 12 ≤ t)
    (hg : D12GlobalSpectralBound t) : D12SpectralHyp t := by
  intro x y h h12 hy
  have hR_pos : 0 < d12R t := d12R_pos (by omega)
  have hraw := hg x y h h12 hy
  rw [d12ActivePrimeSum_eq (d12Y t) (by omega) h12,
      beta2_d12T_eq_zero (d12Y t) (by omega), add_zero] at hraw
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

theorem d12SpectralHyp_14_of_global_bound (hg : D12GlobalSpectralBound 14) :
    D12SpectralHyp 14 := d12SpectralHyp_of_global_bound (by norm_num) hg

theorem d12SpectralHyp_15_of_global_bound (hg : D12GlobalSpectralBound 15) :
    D12SpectralHyp 15 := d12SpectralHyp_of_global_bound (by norm_num) hg

theorem d12SpectralHyp_16_of_global_bound (hg : D12GlobalSpectralBound 16) :
    D12SpectralHyp 16 := d12SpectralHyp_of_global_bound (by norm_num) hg

theorem d12SpectralHyp_17_of_global_bound (hg : D12GlobalSpectralBound 17) :
    D12SpectralHyp 17 := d12SpectralHyp_of_global_bound (by norm_num) hg

theorem d12SpectralHyp_18_of_global_bound (hg : D12GlobalSpectralBound 18) :
    D12SpectralHyp 18 := d12SpectralHyp_of_global_bound (by norm_num) hg

/-- Combined reduction theorem for all `t ∈ {14, 15, 16, 17, 18}`.
**OPEN analytic leaf:** depends on `D12GlobalSpectralBound t`. -/
theorem d12SpectralHyp_t14_to_t18_of_global_bound
    (hg : ∀ t, t ∈ ({14, 15, 16, 17, 18} : Set ℕ) → D12GlobalSpectralBound t) :
    ∀ t, t ∈ ({14, 15, 16, 17, 18} : Set ℕ) → D12SpectralHyp t := by
  intro t ht
  have ht12 : 12 ≤ t := by
    rcases ht with rfl | rfl | rfl | rfl | rfl <;> norm_num
  exact d12SpectralHyp_of_global_bound ht12 (hg t ht)

end -- noncomputable section

/-! ## Section 5: Axiom Audit -/

#print axioms ZSqrt3.mul_conj
#print axioms ZSqrt3.norm_mul
#print axioms ZSqrt3.isUnit_eps
#print axioms ZSqrt3.embPlus_mul_embMinus
#print axioms ZSqrt3.embPlus_injective
#print axioms ZSqrt3.embMinus_injective
#print axioms SL2ZSqrt3.rot12_pow_six_eq_neg_one
#print axioms SL2ZSqrt3.rot12_pow_twelve_eq_one
#print axioms SL2ZSqrt3.refl12_sq
#print axioms SL2ZSqrt3.refl12_conj_rot12
#print axioms SL2ZSqrt3.d12T_eq_add
#print axioms SL2ZSqrt3.d12Poly_complete_square
#print axioms SL2ZSqrt3.d12Poly_goorm_identity
#print axioms not_two_dvd_d12S_mul_C
#print axioms not_three_dvd_d12S_mul_C
#print axioms coprime_d12T_d12C
#print axioms coprime_d12S_d12C
#print axioms coprime_d12T_d12S
#print axioms padicValNat_two_d12T
#print axioms padicValNat_two_d12T_ge_50
#print axioms padicValNat_three_d12T
#print axioms padicValNat_three_d12T_ge_two_t
#print axioms freeFibre_defect_S_le
#print axioms cusp_defect_C_le
#print axioms local_defect_sum_le
#print axioms beta2_d12T_eq_zero
#print axioms q3_gt_qn
#print axioms beta3_le_Yn_log3
#print axioms arch_height_bound
#print axioms d12ActivePrimeSum_eq
#print axioms d12MMinSq_le_d12MSq
#print axioms d12SpectralHyp_of_global_bound
#print axioms d12SpectralHyp_t14_to_t18_of_global_bound

end D12SpectralCore
