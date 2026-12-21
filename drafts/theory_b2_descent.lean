import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Algebra.Module.Pi
import Mathlib.Data.ZMod.Basic

/-!
# Theory fields B2a / B2b / B3: local rows, fake-to-true, descent

Statement only.  This file formalises the *types* of the B2/B3
debts (drafts/b2a_field_design.md, drafts/b2b_b3_field_design.md)
so consumers can name them exactly.  It discharges nothing:

* No instance is constructed here, at any curve.  B2a is owed at
  every curve; B2b-exact at kerPsiDim = 0 is discharged only
  modulo B1/B2a at certify curves (C7, t6, t8, t4/t5); B3 is
  open at every curve including C7 (no Jacobian / descent API
  in Mathlib at pin d13f23b7).
* Strengths are separate structures and must not be conflated:
  B2a-ker (kernel exactness, rank-bound route) does not imply
  B2a-rows (row/pairing identification, sigma route); B2b-upper
  does not imply B2b-exact; B3-bound is the consumed form of
  the B3 exact-sequence statement with torsionDim recorded.
* Sub-debts fail independently: rows_sound (iso-completion rows
  at C19/t16/t17 put exactly this at risk; quote kerDimUpper,
  never bare kerDim, there), rows_complete at exported primes,
  omitted_complete at omitted primes (the C13 [269] debt is a
  missing instance of the third field, not a footnote).
* No GRH, B1, or normalisation hypothesis is built into these
  types.  GRH is a property of a discharge; B1 is a sibling
  field consumed by name and strength (rank-bound: B1-weak +
  B2a-ker + B2b-upper + B3; sigma: B1-strong + B2a-rows).
  The descent set S, isoCount, budgets, and torsionDim are
  parameters, never existentially hidden: an existential budget
  closes at any budget, and a B2a instance for S does not
  transfer to an enlarged set.
* Finite kernel checks, verifier PASSes, Gram calibration on
  representatives, isoUsed = 0, and numeric decide instances
  (at C7, 1 = 1 + 0 and 1 ≤ 1 are arithmetic, not descent)
  discharge none of these fields.  rank is never defined from
  selmerDim; that would make B3 vacuous while looking proved.
* B1-weak and B2b-upper share the single delta_class budget
  (kerPsiDim = delta_class modulo B1/B2a): the close
  kerDimUpper + delta_class ≤ t - 3 is one budget consumed
  jointly, not two independent slacks.  Tightest honest
  slack B = threshold - kerDimUpper is 2 (t9, t12).

Credit: Gemini (Google) Neon High theorem guidance.
-/

namespace GoormaghtighTheoryB2

/-- B2a-ker, per curve and per explicit descent set `S`.

`M` is the exported row matrix over the computed ambient,
`toTrue` is B1's injection into the abstract true ambient
`K(S,2)`, and `trueMap` is the abstract joint true local map
at `S`.  `isoCount` records algebraic completion rows: where
`isoCount > 0`, `rows_sound` is available only for `M` with
those rows removed, and consumers quote `kerDimUpper`.
Carrying this field makes a leaf conditional on exported-row
exactness at `S`; it asserts neither GRH, B1, nor pairing
identification. -/
structure LocalRowsExact
    (places : Type) (S : places → Prop)
    (computed trueAmbient localTarget : Type)
    [AddCommGroup computed] [Module (ZMod 2) computed]
    [AddCommGroup trueAmbient] [Module (ZMod 2) trueAmbient]
    [AddCommGroup localTarget] [Module (ZMod 2) localTarget]
    (localRows isoCount : Nat)
    (M : computed →ₗ[ZMod 2] (Fin localRows → ZMod 2))
    (toTrue : computed →ₗ[ZMod 2] trueAmbient)
    (trueMap : trueAmbient →ₗ[ZMod 2] localTarget)
    (TrueLocalConditionAt : places → trueAmbient → Prop) where
  /-- Soundness: no exported row cuts below the true
  condition.  This is the sub-debt iso rows break. -/
  rows_sound : ∀ x : computed, trueMap (toTrue x) = 0 → M x = 0
  /-- Completeness at exported primes: no true condition at
  a prime in `S` is missing from the exported rows. -/
  rows_complete : ∀ x : computed, M x = 0 → trueMap (toTrue x) = 0
  /-- Completeness at omitted primes: primes outside `S`
  impose no further true condition.  At C13 this field
  additionally carries the [269] justification. -/
  omitted_complete : ∀ y : trueAmbient, trueMap y = 0 →
    ∀ v : places, ¬ S v → TrueLocalConditionAt v y

/-- The exact consumption licensed by B2a-ker alone: the
exported kernel is the preimage of the true Selmer condition.
This is a projection of the two fields, not a discharge, and
it says nothing about pairings (that is B2a-rows). -/
theorem ker_exact_of_localRowsExact
    {places : Type} {S : places → Prop}
    {computed trueAmbient localTarget : Type}
    [AddCommGroup computed] [Module (ZMod 2) computed]
    [AddCommGroup trueAmbient] [Module (ZMod 2) trueAmbient]
    [AddCommGroup localTarget] [Module (ZMod 2) localTarget]
    {localRows isoCount : Nat}
    {M : computed →ₗ[ZMod 2] (Fin localRows → ZMod 2)}
    {toTrue : computed →ₗ[ZMod 2] trueAmbient}
    {trueMap : trueAmbient →ₗ[ZMod 2] localTarget}
    {TrueLocalConditionAt : places → trueAmbient → Prop}
    (b2a : LocalRowsExact places S computed trueAmbient
      localTarget localRows isoCount M toTrue trueMap
      TrueLocalConditionAt)
    (x : computed) :
    M x = 0 ↔ trueMap (toTrue x) = 0 :=
  ⟨b2a.rows_complete x, b2a.rows_sound x⟩

/-- B2a-rows, per curve: the exported rows and pairing are the
true local maps and Hilbert-symbol pairing under named
identifications.  Stated separately from B2a-ker because two
matrices with the same kernel give different pairings; this
is the strength the sigma route consumes (S1a rests on it),
and a pairing calibration on representatives is not it. -/
structure LocalRowsIdentified
    (computed trueAmbient localTarget : Type)
    [AddCommGroup computed] [Module (ZMod 2) computed]
    [AddCommGroup trueAmbient] [Module (ZMod 2) trueAmbient]
    [AddCommGroup localTarget] [Module (ZMod 2) localTarget]
    (localRows : Nat)
    (M : computed →ₗ[ZMod 2] (Fin localRows → ZMod 2))
    (toTrue : computed →ₗ[ZMod 2] trueAmbient)
    (trueMap : trueAmbient →ₗ[ZMod 2] localTarget)
    (exportedPairing : computed → computed → ZMod 2)
    (truePairing : trueAmbient → trueAmbient → ZMod 2) where
  /-- Named identification of the exported local target with
  the true local target. -/
  localIdent : (Fin localRows → ZMod 2) →ₗ[ZMod 2] localTarget
  /-- Exported rows factor through the true local map. -/
  rows_factor : ∀ x : computed,
    trueMap (toTrue x) = localIdent (M x)
  /-- Exported Gram/pairing data equals the true pairing
  under the identification. -/
  pairing_eq : ∀ x y : computed,
    exportedPairing x y = truePairing (toTrue x) (toTrue y)

/-- B2b-upper, per curve: the consumed fake-to-true form.
`fakeDimUpper` is kerDimUpper of the exported matrix (iso
rows deleted; equal to kerDim when isoUsed = 0) and
`kerPsiBound` is the named budget for dim ker psi, where
Sel / Sel_fake is isomorphic to ker psi.  Carrying this
field makes a leaf conditional on the fake-to-true bridge
at this budget; it asserts no exact Selmer dimension. -/
structure FakeToTrueUpper
    (t fakeDimUpper kerPsiBound selmerDim : Nat) where
  selmer_le : selmerDim ≤ fakeDimUpper + kerPsiBound

/-- B2b-exact, per curve: owed only where an exact Selmer
dimension is consumed.  The fake normalisation (N0-N6) and
the psi definition source must be pinned in the leaf header;
the equality is false as stated under a different
normalisation.  A B2b-upper discharge is never quoted here. -/
structure FakeToTrueExact
    (t fakeDim kerPsiDim selmerDim : Nat) where
  selmer_dim_eq : selmerDim = fakeDim + kerPsiDim

/-- B3, statement of record: the dimension shadow of
0 → J(Q)/2J(Q) → Sel⁽²⁾ → Sha(J)[2] → 0, namely
dim J(Q)/2J(Q) = rank + torsionDim ≤ selmerDim.
`torsionDim = dim J(Q)[2]` is a named parameter, expected 0
(f_t irreducible) but never silently 0.  `rank` is tied to
the abstract Jacobian vocabulary and is never defined from
`selmerDim`.  No discharge route is known today. -/
structure RankLeSelmer (rank torsionDim selmerDim : Nat) where
  rank_add_torsion_le : rank + torsionDim ≤ selmerDim

/-- B3-bound, the consumed form: rank against the named
bound the assembly actually uses, without forcing a fake
exact Selmer dimension.  This is a corollary shape of
`RankLeSelmer`, stated separately so leaves name which
strength they carry; `rank_ge_one` remains a separate field
with separate provenance and is not asserted here. -/
structure RankLeBound (rank selmerBound : Nat) where
  rank_le : rank ≤ selmerBound

/-- Rank-bound consumption, arithmetic only: B2b-upper plus
the honest budget inequality `fakeDimUpper + kerPsiBound
≤ t - 3` gives the Selmer bound the assembly consumes.
The budget is the shared delta_class budget; proving the
inequality for a curve is the consumer's separate debt. -/
theorem selmer_le_of_upper
    {t fakeDimUpper kerPsiBound selmerDim : Nat}
    (b2b : FakeToTrueUpper t fakeDimUpper kerPsiBound selmerDim)
    (budget : fakeDimUpper + kerPsiBound ≤ t - 3) :
    selmerDim ≤ t - 3 :=
  le_trans b2b.selmer_le budget

/-- Rank consumption, arithmetic only: B3 plus B2b-upper plus
budget gives `rank + torsionDim ≤ t - 3` (converted once
downstream to `rank + 2 ≤ g` for genus `g = t - 1`).
Dropping `torsionDim` here would assume J(Q)[2] = 0 without
recording it, so it is carried through. -/
theorem rank_add_torsion_le_of_upper
    {t fakeDimUpper kerPsiBound selmerDim rank torsionDim : Nat}
    (b2b : FakeToTrueUpper t fakeDimUpper kerPsiBound selmerDim)
    (b3 : RankLeSelmer rank torsionDim selmerDim)
    (budget : fakeDimUpper + kerPsiBound ≤ t - 3) :
    rank + torsionDim ≤ t - 3 :=
  le_trans b3.rank_add_torsion_le
    (selmer_le_of_upper b2b budget)

/-- B2b-exact specialises to B2b-upper at the exact budget.
The converse is false and is not stated: an upper-bound
discharge (for example a delta_class bound) must never be
quoted as an exact Selmer dimension. -/
theorem upper_of_exact
    {t fakeDim kerPsiDim selmerDim : Nat}
    (b2b : FakeToTrueExact t fakeDim kerPsiDim selmerDim) :
    FakeToTrueUpper t fakeDim kerPsiDim selmerDim :=
  ⟨le_of_eq b2b.selmer_dim_eq⟩

end GoormaghtighTheoryB2

-- Friction footer:
-- Trouble: B2a/B2b/B3 each name two strengths (ker vs rows,
-- upper vs exact, bound vs exact-seq) and B2a three
-- independently failing sub-debts, while landed Lean carried
-- one equality field (selmer_dim_eq) and a torsion-free
-- rank_le_selmer; C7 calibration cannot distinguish the psi
-- behaviours because its psi domain is zero, and its numeric
-- instances invite decide-filling.
-- Rule: every B2/B3 mention names strength, curve, S,
-- isoCount, budget vs honest slack B, normalisation, psi
-- source, and torsionDim in the same sentence; strengths are
-- separate structures above, parameters never existential,
-- no GRH/B1 in the type, shared delta_class budget stated
-- once per leaf.
-- Measure: next consumer cites a named structure here (or
-- explicitly supersedes it in writing) instead of a header
-- caveat; zero leaves quote kerDim at iso curves or drop
-- torsionDim.
-- Status: statement only, UNCHECKED (no Lean run in this
-- slot); first consumers expected are the rank-bound leaf
-- (B2a-ker + B1-weak + B2b-upper + B3) and sigma
-- de-conditioning (B2a-rows + B1-strong).
