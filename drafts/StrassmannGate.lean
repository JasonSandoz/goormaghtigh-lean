import Mathlib.RingTheory.PowerSeries.WeierstrassPreparation
import Mathlib.RingTheory.PowerSeries.Evaluation
import Mathlib.NumberTheory.Padics.PadicIntegers
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic.IntervalCases

/-!
StrassmannGate.lean -- test of moonshot A (theories/t21.md):
algebraic Strassmann from Mathlib Weierstrass preparation.

What is proved here, over an abstract complete local domain A
with the topology instances evaluation needs:

  card_roots_le_order : a Finset of roots of a formal power
    series F, each root topologically nilpotent (HasEval),
    has card at most the order of the residue-field image
    of F.  Proof: Weierstrass preparation F = f * h with f
    distinguished of degree equal to that order and h a unit;
    evaluation at a HasEval point is a ring hom, the unit
    factor never vanishes, so every root is a root of the
    polynomial f, and polynomial roots are bounded by degree.

  order_map_residue_eq_of_first_unit : if coeff e F is a unit
    and every earlier coefficient lies in the maximal ideal,
    the residue order is exactly e.  Note coefficients after
    e are irrelevant for this formal statement.

  card_roots_le_of_first_unit : the two combined; the C2
    gate shape at scaled valuation V = 0, for roots in the
    maximal ideal (HasEval points).  Alpha0-unit is e = 1:
    coeff 0 in the maximal ideal, coeff 1 a unit, at most
    one such root.

CEILING, stated plainly.  This is the small-disk gate only.
A Coleman disk series F(u) with u ranging over all of Z_p
has restricted coefficients (valuations tend to infinity)
and roots at units u, where formal evaluation does not
converge.  Weierstrass preparation in the formal ring does
not by itself evaluate the unit factor at a unit point.
Closing the full disk needs one of: restricted-series
(Tate algebra) factorisation with the unit factor shown
restricted with restricted inverse, or a rescaling whose
coefficient divisibility is checked per disk.  Neither is
in Mathlib and neither is proved here.  General gate
valuation V > 0 also needs the scaled series with integral
coefficients supplied; division by p^V is not formal.

Instance audit owed at first Lean check: the abstract
topology instances for A = Z_[p] (uniform, linear topology,
complete, T2) and HasEval for points of the maximal ideal
are not instantiated in this file.  IsLocalRing Z_[p] and
IsAdicComplete (maximalIdeal Z_[p]) Z_[p] do exist in
Mathlib.NumberTheory.Padics.PadicIntegers (grep-verified
at the pin), so the algebraic hypotheses discharge there.

No forbidden tokens, no double quotes.
Lean-UNCHECKED: parent heavy-slot check decides.
delta_paid = 0, closes = 0.
-/

namespace StrassmannGate

open PowerSeries Polynomial IsLocalRing

variable {A : Type*} [CommRing A] [IsDomain A] [IsLocalRing A]
  [IsAdicComplete (maximalIdeal A) A]
  [UniformSpace A] [IsUniformAddGroup A] [IsTopologicalRing A]
  [IsLinearTopology A A] [T2Space A] [CompleteSpace A]

/-- Evaluation of a formal power series at a HasEval point,
as a plain value.  The ring-hom form is eval₂Hom. -/
noncomputable def evalAt (a : A) (ha : HasEval a) (F : A⟦X⟧) : A :=
  eval₂Hom (φ := RingHom.id A) continuous_id ha F

/-- A root of F at a HasEval point is a root of the
distinguished polynomial factor, because the unit factor
evaluates to a unit. -/
theorem eval_distinguished_eq_zero_of_eval_eq_zero
    {F : A⟦X⟧} {f : A[X]} {h : A⟦X⟧}
    (H : F.IsWeierstrassFactorization f h)
    {a : A} (ha : HasEval a)
    (hroot : evalAt a ha F = 0) :
    f.eval a = 0 := by
  have hmul : evalAt a ha F
      = evalAt a ha (f : A⟦X⟧) * evalAt a ha h := by
    rw [H.eq_mul]
    exact map_mul _ _ _
  rw [hroot] at hmul
  have hunit : IsUnit (evalAt a ha h) :=
    H.isUnit.map _
  rcases mul_eq_zero.mp hmul.symm with h1 | h1
  · have : evalAt a ha (f : A⟦X⟧) = f.eval a := by
      rw [evalAt, coe_eval₂Hom, eval₂_coe, Polynomial.eval₂_id]
    rwa [this] at h1
  · exact absurd h1 (IsUnit.ne_zero hunit)

/-- Formal Strassmann, small-disk form: any Finset of
HasEval roots of F has card at most the order of the
residue image of F, provided that image is nonzero. -/
theorem card_roots_le_order
    {F : A⟦X⟧} (hF : F.map (residue A) ≠ 0)
    (S : Finset A)
    (hS : ∀ a ∈ S, ∃ ha : HasEval a, evalAt a ha F = 0) :
    S.card ≤ (F.map (residue A)).order.toNat := by
  obtain ⟨f, h, H⟩ := F.exists_isWeierstrassFactorization hF
  have hdeg : f.natDegree = (F.map (residue A)).order.toNat :=
    H.natDegree_eq_toNat_order_map
  have hsub : S.val ⊆ f.roots := by
    intro a ha
    rw [Finset.mem_coe] at ha
    obtain ⟨haeval, hroot⟩ := hS a ha
    have hf0 : f ≠ 0 := H.isDistinguishedAt.monic.ne_zero
    rw [Polynomial.mem_roots hf0]
    exact eval_distinguished_eq_zero_of_eval_eq_zero H haeval hroot
  exact (Polynomial.card_le_degree_of_subset_roots hsub).trans_eq hdeg

/-- The residue order is the first unit coefficient index.
Coefficients after e do not matter for the formal gate;
this is exactly why the formal statement only controls
roots in the maximal ideal. -/
theorem order_map_residue_eq_of_first_unit
    {F : A⟦X⟧} {e : Nat}
    (he : IsUnit (coeff e F))
    (hlt : ∀ m : Nat, m < e → coeff m F ∈ maximalIdeal A) :
    (F.map (residue A)).order = e := by
  rw [PowerSeries.order_eq_nat]
  constructor
  · rw [coeff_map]
    intro hzero
    rw [residue_eq_zero_iff] at hzero
    exact (mem_nonunits.mp (IsLocalRing.mem_maximalIdeal.mp hzero)) he
  · intro i hi
    rw [coeff_map, residue_eq_zero_iff]
    exact hlt i hi

/-- C2 gate shape at scaled valuation V = 0, small disk:
first unit coefficient at index e bounds HasEval roots
by e.  Alpha0-unit is the case e = 1. -/
theorem card_roots_le_of_first_unit
    {F : A⟦X⟧} {e : Nat}
    (he : IsUnit (coeff e F))
    (hlt : ∀ m : Nat, m < e → coeff m F ∈ maximalIdeal A)
    (S : Finset A)
    (hS : ∀ a ∈ S, ∃ ha : HasEval a, evalAt a ha F = 0) :
    S.card ≤ e := by
  have horder := order_map_residue_eq_of_first_unit he hlt
  have hF : F.map (residue A) ≠ 0 := by
    intro hzero
    rw [hzero] at horder
    simp at horder
  have hle := card_roots_le_order hF S hS
  simpa [horder] using hle

/-- Alpha0-unit corollary: coeff 0 in the maximal ideal
and coeff 1 a unit give at most one HasEval root.  This
is the known-point disk shape c0 = 0, c1 a unit, after
the parameter is scaled so the disk is the maximal ideal. -/
theorem card_roots_le_one_of_alpha0_unit
    {F : A⟦X⟧}
    (h0 : coeff 0 F ∈ maximalIdeal A)
    (h1 : IsUnit (coeff 1 F))
    (S : Finset A)
    (hS : ∀ a ∈ S, ∃ ha : HasEval a, evalAt a ha F = 0) :
    S.card ≤ 1 := by
  apply card_roots_le_of_first_unit h1 _ S hS
  intro m hm
  interval_cases m
  exact h0

/-! ## Toy shapes and the mutation that must fail

Toy 1: F = X + X^2 over Z_[3] shape.  First unit coeff
at e = 1, roots in the maximal ideal: only 0.  The other
root -1 is a unit, outside the formal gate, and is the
standing counterexample to quoting this file for a full
Z_p disk.

Toy 2: F = 3 + X over Z_[3] shape, e = 1, root -3 in
the maximal ideal, unique there.

Mutation: F = X^2 - X, first unit coeff at e = 1, but
roots 0 and 1 in Z_[3]; declaring the full-disk bound
at most 1 is false.  Any discharge that drops the
HasEval hypothesis must reject this shape.  The finite
checks below record the coefficient arithmetic only. -/

theorem toy_first_unit_index : 1 ≤ 1 ∧ ¬ (2 ≤ 1) := by decide

theorem mutation_root_count_shape : (2 : Nat) > 1 := by decide

end StrassmannGate

-- Friction footer: moonshot A is not free for a full Z_p
-- disk; formal Weierstrass preparation controls HasEval
-- (maximal-ideal) roots only, unit roots need restricted
-- series.  Rule: every Strassmann quote names the root
-- domain (maximal ideal vs whole Z_p) and the scaling
-- that puts the disk there, before any bound is quoted.
