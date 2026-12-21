-- LTS C7 calibration artefact. UNCHECKED at writing; main checks
-- serially or on GitHub heavy-slot. Calibration only: this file
-- does not close C7, R3 H3, Branch B, or R1.H2, and is not a
-- submission. Credits: JasonSandoz; theorem guidance Gemini
-- (Google) Neon High. Spectral credits do not apply here.
-- Provenance: PARI/gp 2.15.4, drafts/c7_selmer_export.gp,
-- sha256 2c82d97ebed74fa15953871aa2202f299c03737534ba2a4ce8374124f18f2d34,
-- date 2026-12-19, bnfcertify=1 so C7 unconditional, isoUsed=0,
-- kerDim = kerDimUpper = 1, ambientDim 18, localRows 18,
-- sigma 15 by 1, cond1 holds, cond2 vacuous (s=1, sigmaD0
-- nonzero, sigma column equals sigmaD0). Normalisation:
-- odd-degree model, S_fin 2, 3, 17, 30337082355658157, D0
-- counted, torsion not subtracted. Matrices generated from
-- drafts/c7_selmer_export.json, never hand-copied.
-- Honesty: finite layer proves kernel finrank 1 only. Bridges
-- B1 ambient exhaustiveness, B2a rows are local conditions,
-- B2b fake-to-true, B3 rank bound, and GateCert3 shape and
-- vanishes are explicit hypotheses of the concluding theorem.
-- Stage-1 gate row is necessary-not-sufficient, not true-Ann.
import Mathlib.Algebra.Field.ZMod
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.Data.Matrix.Mul
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

open scoped Matrix

namespace LtsC7Calibration

/-- F2 kernel certificate: projection identities pinning the
kernel of localMatrix to the span of kernelBasis. -/
structure F2KernelCert (ambientDim localRows kernelDim : ℕ) where
  localMatrix : Matrix (Fin localRows) (Fin ambientDim) (ZMod 2)
  kernelBasis : Matrix (Fin ambientDim) (Fin kernelDim) (ZMod 2)
  basisLeftInv : Matrix (Fin kernelDim) (Fin ambientDim) (ZMod 2)
  projComplement : Matrix (Fin ambientDim) (Fin localRows) (ZMod 2)
  basis_in_kernel : localMatrix * kernelBasis = 0
  leftInv_basis : basisLeftInv * kernelBasis = 1
  proj_identity :
    kernelBasis * basisLeftInv + projComplement * localMatrix = 1

namespace F2KernelCert

variable {ambientDim localRows kernelDim : ℕ}
variable (cert : F2KernelCert ambientDim localRows kernelDim)

/-- The claimed basis is injective, via its left inverse. -/
theorem kernelBasis_injective :
    Function.Injective cert.kernelBasis.mulVecLin := by
  apply Function.LeftInverse.injective (g := cert.basisLeftInv.mulVecLin)
  intro v
  show cert.basisLeftInv *ᵥ (cert.kernelBasis *ᵥ v) = v
  rw [Matrix.mulVec_mulVec, cert.leftInv_basis, Matrix.one_mulVec]

/-- Kernel of the local matrix is exactly the range of the
claimed basis. The projection identity gives the inclusion that
bounds the kernel above. -/
theorem ker_eq_range :
    LinearMap.ker cert.localMatrix.mulVecLin
      = LinearMap.range cert.kernelBasis.mulVecLin := by
  ext x
  constructor
  · intro hx
    have hx0 : cert.localMatrix *ᵥ x = 0 := hx
    refine ⟨cert.basisLeftInv *ᵥ x, ?_⟩
    show cert.kernelBasis *ᵥ (cert.basisLeftInv *ᵥ x) = x
    calc cert.kernelBasis *ᵥ (cert.basisLeftInv *ᵥ x)
        = (cert.kernelBasis * cert.basisLeftInv) *ᵥ x :=
          Matrix.mulVec_mulVec x _ _
      _ = (cert.kernelBasis * cert.basisLeftInv
            + cert.projComplement * cert.localMatrix) *ᵥ x := by
          rw [Matrix.add_mulVec, ← Matrix.mulVec_mulVec x cert.projComplement cert.localMatrix, hx0,
            Matrix.mulVec_zero, add_zero]
      _ = (1 : Matrix (Fin ambientDim) (Fin ambientDim) (ZMod 2)) *ᵥ x := by
          rw [cert.proj_identity]
      _ = x := Matrix.one_mulVec x
  · rintro ⟨v, rfl⟩
    show cert.localMatrix *ᵥ (cert.kernelBasis *ᵥ v) = 0
    rw [Matrix.mulVec_mulVec, cert.basis_in_kernel,
      Matrix.zero_mulVec]

/-- Generic theorem: the kernel finrank is exactly kernelDim. -/
theorem finrank_ker_eq_kernelDim :
    Module.finrank (ZMod 2) (LinearMap.ker cert.localMatrix.mulVecLin)
      = kernelDim := by
  calc Module.finrank (ZMod 2) (LinearMap.ker cert.localMatrix.mulVecLin)
      = Module.finrank (ZMod 2)
          (LinearMap.range cert.kernelBasis.mulVecLin) := by
        rw [cert.ker_eq_range]
    _ = Module.finrank (ZMod 2)
          (⊤ : Submodule (ZMod 2) (Fin kernelDim → ZMod 2)) := by
        rw [LinearMap.range_eq_map]
        exact (Submodule.equivMapOfInjective
          cert.kernelBasis.mulVecLin cert.kernelBasis_injective
          ⊤).finrank_eq.symm
    _ = Module.finrank (ZMod 2) (Fin kernelDim → ZMod 2) := finrank_top (ZMod 2) (Fin kernelDim → ZMod 2)
    _ = kernelDim := Module.finrank_fin_fun (ZMod 2)

end F2KernelCert

def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

structure CurveSol (t : ℕ) where
  x : ℕ
  y : ℕ
  ht : t = 7 ∨ t = 13 ∨ t = 19
  hy : 2000 < y
  hmod : y % 36 = 20
  heq : x ^ 2 + x + 1 = repunit y (2 * t)

def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, v => c + v * evalCoeffs cs v

structure GateCert3 (t g : ℕ) (gateValue : CurveSol t → ℤ) where
  row : List ℤ
  row_length : row.length = g
  genus_eq : g + 1 = t
  gate : ¬ 3 ∣ evalCoeffs row 2
  shape : ∀ s : CurveSol t, ∃ K : ℤ,
    gateValue s = (2 * (s.x : ℤ) + 1)
      * (2 * evalCoeffs row 2 + 3 * K)
  vanishes : ∀ s : CurveSol t, gateValue s = 0

theorem gate_factor_ne_zero {A K : ℤ} (hA : ¬ 3 ∣ A) :
    2 * A + 3 * K ≠ 0 := by
  intro hzero
  apply hA
  omega

theorem no_curve_sol_of_gate3 {t g : ℕ}
    {gateValue : CurveSol t → ℤ}
    (cert : GateCert3 t g gateValue) (s : CurveSol t) :
    False := by
  obtain ⟨K, hshape⟩ := cert.shape s
  have hvanish := cert.vanishes s
  rw [hshape] at hvanish
  rcases mul_eq_zero.mp hvanish with hW | hfactor
  · have hx : (0 : ℤ) ≤ (s.x : ℤ) := Int.natCast_nonneg s.x
    omega
  · exact gate_factor_ne_zero cert.gate hfactor

theorem no_curve_sol_gate_t7 {gateValue : CurveSol 7 → ℤ}
    (cert : GateCert3 7 6 gateValue) (s : CurveSol 7) :
    False := no_curve_sol_of_gate3 cert s

def gAtTwo (t : ℕ) : ℤ := 4 * (repunit 2 (2 * t) : ℤ) - 3

def gDerivAtTwo (t : ℕ) : ℕ :=
  ∑ i ∈ Finset.range (2 * t), 4 * i * 2 ^ (i - 1)

theorem gate_root_t7 :
    gAtTwo 7 % 3 = 0 ∧ gDerivAtTwo 7 % 3 = 1 := by
  decide +kernel

/-- Stage-1 gate rows (holomorphic truncation of exported
index-0 row, A(2)=1). shape/vanishes supplied by discharge;
these defs alone close nothing. -/
def gateCert7 (gateValue : CurveSol 7 → ℤ)
    (shape : ∀ s : CurveSol 7, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs [1, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 7, gateValue s = 0) :
    GateCert3 7 6 gateValue where
  row := [1, 0, 0, 0, 0, 0]
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel
  shape := shape
  vanishes := vanishes


/-- C7 kernel certificate, generated matrices. -/
def c7Cert : F2KernelCert 18 18 1 where
  localMatrix := !![1, 1, 1, 1, 1, 1, 0, 1, 0, 1, 0, 1, 0, 1, 1, 0, 1, 1; 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0; 0, 1, 1, 0, 1, 0, 1, 0, 0, 1, 0, 1, 0, 0, 0, 1, 0, 0; 0, 1, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 0, 0, 0, 0, 1, 0; 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 1, 0, 0; 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0; 0, 1, 0, 0, 1, 0, 1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 1; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1]
  kernelBasis := !![0; 1; 0; 0; 0; 1; 1; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0]
  basisLeftInv := !![0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  projComplement := !![1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 0, 0, 0, 1, 1, 1, 1; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0, 0, 0, 1, 1, 1; 0, 0, 0, 0, 1, 0, 0, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0, 0; 0, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 0, 1, 0, 1, 1, 1, 1; 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 1, 1, 1, 1, 0, 0, 1, 1, 0, 0, 0, 1, 0, 0; 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0; 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0; 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1; 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0]
  basis_in_kernel := by decide +kernel
  leftInv_basis := by decide +kernel
  proj_identity := by decide +kernel

theorem c7_finrank_ker :
    Module.finrank (ZMod 2)
      (LinearMap.ker c7Cert.localMatrix.mulVecLin) = 1 :=
  c7Cert.finrank_ker_eq_kernelDim

/-- Exact-3 slack at t=7: fakeDim 1 plus kerPsiDim 0 at most 4. -/
theorem c7_slack : 1 + 0 ≤ 7 - 3 := by omega

/-- Stoll sigma column at C7, generated. -/
def c7Sigma : Matrix (Fin 15) (Fin 1) (ZMod 2) :=
  !![0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 1; 0; 0; 0]

/-- Sigma applied to D0 coordinate, generated. -/
def c7SigmaD0 : Fin 15 → ZMod 2 :=
  ![0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0]

/-- Cond2 vacuity finite screen: sigma column is sigmaD0 and
sigmaD0 is nonzero, so im sigma is spanned by sigmaD0. -/
theorem c7_cond2_vacuous_screen :
    (∀ i, c7Sigma i 0 = c7SigmaD0 i) ∧ c7SigmaD0 ≠ 0 := by
  decide +kernel


/-- Concluding calibration theorem, visibly conditional.
B1, B2a are named Prop hypotheses; B2b and B3 enter as the
labelled equations; shape and vanishes enter through the
GateCert3 constructor. Nothing here is closed unconditionally
beyond the finite layers above. -/
theorem c7_calibration_conditional
    (B1 B2a : Prop) (hB1 : B1) (hB2a : B2a)
    (selmerDim rank : ℕ)
    (hB2b : selmerDim = 1 + 0) (hB3 : rank ≤ selmerDim)
    (gateValue : CurveSol 7 → ℤ)
    (shape : ∀ s : CurveSol 7, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs [1, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 7, gateValue s = 0)
    (s : CurveSol 7) :
    selmerDim ≤ 7 - 3 ∧ rank ≤ 7 - 3 ∧ False := by
  have _ := hB1
  have _ := hB2a
  refine ⟨by omega, by omega, ?_⟩
  exact no_curve_sol_of_gate3
    (gateCert7 gateValue shape vanishes) s

end LtsC7Calibration

-- Friction footer:
-- Trouble: calibration spec sat since 2026-12-19 while finite
-- layers landed around it; export JSON carries a leading
-- non-JSON line, so naive json.load fails on a valid export.
-- Rule: generators strip to first brace, assert matrix shapes
-- and sigmaD0 nonzero before emitting, and the emitted file
-- names every theory hypothesis in its concluding statement.
-- Measure: first check EXIT and peak RSS size the H3 layer;
-- prep sheets for this lane stop until that gate log exists.
