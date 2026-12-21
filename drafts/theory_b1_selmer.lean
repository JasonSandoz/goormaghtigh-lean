import Mathlib.Algebra.Module.LinearMap.Defs
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.FiniteDimensional.Defs

/-!
# Theory field B1: computed Selmer ambient injection

Statement only. This file does not discharge B1 for any curve.

For a hyperelliptic curve `C_t : X^2 = f_t(y)` of genus `t - 1`, let
`K = Q[z] / (g_{2t})`, where
`g_{2t} = z^(2t-1) + 4 * (z^(2t-2) + ... + 1)`.
The true 2-Selmer ambient is

  `K(S,2) = {x in K*/K*^2 : v_p(x) even for every prime p not in S}`

with exact sequence

  `0 -> U_S/U_S^2 -> K(S,2) -> Cl_S(K)[2] -> 0`.

The computed ambient is the `F_2`-span of the exported generators.
B1-weak says that this span injects into `K(S,2)` with cokernel defect
at most a named budget `delta`.  B1-strong says that the injection is
surjective, hence an isomorphism.  The two strengths must not be
conflated: B1-weak is the rank-bound input, while the Stoll sigma route
needs B1-strong (or a separate immunity proof).

No GRH hypothesis is built into these types.  GRH, `bnfcertify`, class
group data, and unit generation are properties of a future discharge,
not of the statement.  Likewise, `S` is explicit: a B1 field for one
finite set of places does not transfer to an enlarged set.
-/

namespace GoormaghtighTheoryB1

/-- B1-weak, per curve and per explicit set `S` of places.

`computed` is the exported finite `F_2`-span and `trueAmbient` is the
abstract `K(S,2)`.  Injectivity and the defect bound are separate
fields: either one alone is insufficient for the rank-bound consumer.
`delta` is a parameter, never existentially hidden, so a consumer must
separately prove `delta <= B` for the curve's honest slack `B`. -/
structure AmbientInjection
    (S : Type)
    (computed trueAmbient : Type)
    [AddCommGroup computed] [Module (ZMod 2) computed]
    [AddCommGroup trueAmbient] [Module (ZMod 2) trueAmbient]
    (delta : Nat) where
  /-- Identification of exported generators with true ambient classes. -/
  toTrue : computed →ₗ[ZMod 2] trueAmbient
  /-- No exported class collapses in the true ambient. -/
  injective : Function.Injective toTrue
  /-- The true ambient exceeds the computed span by at most `delta`
  dimensions.  Together with injectivity this bounds the cokernel. -/
  defect_le :
    Module.finrank (ZMod 2) trueAmbient ≤
      Module.finrank (ZMod 2) computed + delta

/-- B1-strong, per curve and per explicit set `S` of places: the
computed ambient exhausts the true ambient.  This is stated separately
from B1-weak with `delta = 0`, because surjectivity is the additional
content consumed by the sigma route. -/
structure AmbientExhausts
    (S : Type)
    (computed trueAmbient : Type)
    [AddCommGroup computed] [Module (ZMod 2) computed]
    [AddCommGroup trueAmbient] [Module (ZMod 2) trueAmbient] where
  /-- Identification of exported generators with true ambient classes. -/
  toTrue : computed →ₗ[ZMod 2] trueAmbient
  /-- No exported class collapses in the true ambient. -/
  injective : Function.Injective toTrue
  /-- Every true ambient class is represented by the computed span. -/
  surjective : Function.Surjective toTrue

/-- The exact budget condition a rank-bound consumer must check before
using B1-weak.  Here `B` is the honest slack
`threshold - kerDimUpper`, not a nominal slack. -/
def RankBoundBudget (delta B : Nat) : Prop :=
  delta ≤ B

/-- A B1-weak field packaged with the budget inequality needed by a
rank-bound leaf.  Carrying this structure makes the leaf conditional
on B1-weak at the named `delta`; it asserts neither GRH nor B1-strong. -/
structure AmbientInjectionWithinBudget
    (S : Type)
    (computed trueAmbient : Type)
    [AddCommGroup computed] [Module (ZMod 2) computed]
    [AddCommGroup trueAmbient] [Module (ZMod 2) trueAmbient]
    (delta B : Nat) where
  injection : AmbientInjection S computed trueAmbient delta
  budget : RankBoundBudget delta B

end GoormaghtighTheoryB1
