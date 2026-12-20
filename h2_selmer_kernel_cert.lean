-- DRAFT, UNCHECKED, UNINSTANTIATED. Intended name on integration:
-- h2_selmer_kernel_cert.lean. Main agent checks serially; see
-- STATUS.md. Nothing here closes C7/C13/C19, Branch B, or R1.H2.
import Mathlib.Algebra.Field.ZMod
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.Data.Matrix.Mul
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.LinearAlgebra.Matrix.ToLin

/-!
Wall 2 finite layer: F2 kernel certificate (design:
drafts/wall2_selmer_bridge_design.md section 3).

A local-condition matrix over ZMod 2 comes with a claimed kernel
basis, a left inverse of that basis, and projection data. Three
matrix identities then prove the kernel has finrank exactly
kernelDim, including the upper-bound direction: no kernel vector
exists outside the span of the claimed basis. On concrete data
each identity is a decide +kernel check, in the style of the
checked counts in h2_c7_certs.lean; no Gaussian elimination is
formalised, the external computation supplies the matrices.

Bridges B1 (ambient generators exhaust K(S,2)) and B2a (matrix
rows are exactly the local conditions) have no honest field type
yet and are deliberately absent: they are OBLIGATIONS.md rows,
not placeholder fields. B2b and B3 land below as selmer_dim_eq
and rank_le_selmer, labelled, never absorbed.
-/

open scoped Matrix

namespace GoormaghtighH2SelmerKernel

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

/-- Toy instance, ambientDim 3, localRows 2, kernelDim 1, proving
the certificate shape is instantiable by decide +kernel. -/
def toyCert : F2KernelCert 3 2 1 where
  localMatrix := !![1, 0, 0; 0, 1, 0]
  kernelBasis := !![0; 0; 1]
  basisLeftInv := !![0, 0, 1]
  projComplement := !![1, 0; 0, 1; 0, 0]
  basis_in_kernel := by decide +kernel
  leftInv_basis := by decide +kernel
  proj_identity := by decide +kernel

theorem toy_finrank_ker :
    Module.finrank (ZMod 2) (LinearMap.ker toyCert.localMatrix.mulVecLin)
      = 1 :=
  toyCert.finrank_ker_eq_kernelDim

/-- Selmer bridge interface per curve t. Only fields with content
checkable or consumable in Lean land here. B1/B2a are external
obligations (see header); selmer_dim_eq is B2b, rank_le_selmer
is B3, both labelled. -/
structure SelmerBridgeCert (t fakeDim kerPsiDim selmerDim rank
    ambientDim localRows : ℕ) where
  descentPrimes : List ℕ
  descentPrimes_prime : ∀ p ∈ descentPrimes, p.Prime
  ambientGeneratorCoeffs : List (List ℚ)
  ambient_length : ambientGeneratorCoeffs.length = ambientDim
  ambient_rows : ∀ row ∈ ambientGeneratorCoeffs,
    row.length = 2 * t - 1
  kernelCert : F2KernelCert ambientDim localRows fakeDim
  localWitnesses : List (ℕ × ℕ × ℕ × ℕ)
  localWitnesses_length : localWitnesses.length = localRows
  selmer_dim_eq : selmerDim = fakeDim + kerPsiDim
  rank_le_selmer : rank ≤ selmerDim

/-- Assembly: the only per-curve numerical input is the Exact-3
slack inequality fakeDim + kerPsiDim ≤ t - 3. kerPsiDim = 0 is
not required. -/
theorem selmer_dim_le_of_cert {t fakeDim kerPsiDim selmerDim rank
    ambientDim localRows : ℕ}
    (cert : SelmerBridgeCert t fakeDim kerPsiDim selmerDim rank
      ambientDim localRows)
    (hfake : fakeDim + kerPsiDim ≤ t - 3) :
    selmerDim ≤ t - 3 ∧ rank ≤ t - 3 := by
  constructor
  · rw [cert.selmer_dim_eq]; exact hfake
  · exact le_trans cert.rank_le_selmer (by
      rw [cert.selmer_dim_eq]; exact hfake)

end GoormaghtighH2SelmerKernel
