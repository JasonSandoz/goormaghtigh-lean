# lane127-5 assembly closed_small — dep7 import fix (names verified by grep)

Verdict: H2 OPEN, closes=0, BridgeInputs fields=6 still (6->5 NOT
quotable; assembly target never reached). Blocker is purely missing
imports in canonical `h2_small_unit_and_squares.lean` (repo_dep #7);
both failing identifiers are correct Mathlib names at the pin.
No commit, no dispatch, no local Lean (per brief). Canonical file
untouched; only `drafts/lane127_5_assembly.{lean,patch,md}` written.

## Diagnosis (pinned Mathlib ~/workspace/mathlib4 @ d13f23b723, grep only)

Slot history: 51187039404 EXIT:1 unknown `IsCoprime` :1006 ->
499dadd added Nat.GCD.Basic + Coprime.Basic -> 51188301572
(lane126_5) EXIT:1 exactly 2 errors, dep7: :138:26 unknown
`sub_dvd_pow_sub_pow`, :1010:26 invalid field `isCoprime`
(no Eq.isCoprime; Nat.Coprime unfolded to gcd=1) -> 8ff14b7 added
Int.GCD + Coprime.Lemmas + Algebra.Order.GroupWithZero.Basic.
8ff14b7 fixes only the second error; the first remains (predicted:
sibling run 51189651898 @8ff14b7, if harvested, fails on
`sub_dvd_pow_sub_pow` alone — do not re-dispatch that shape).

| use site (canonical @8ff14b7) | correct name | defining module at pin |
|---|---|---|
| :141 `sub_dvd_pow_sub_pow (y : ℤ) 1 t` | `sub_dvd_pow_sub_pow (x y : R) (n : ℕ) : x - y ∣ x ^ n - y ^ n`, CommRing section | `Mathlib/Algebra/Ring/GeomSum.lean:310` -> import `Mathlib.Algebra.Ring.GeomSum` (MISSING at 8ff14b7) |
| :1011 `IsCoprime ((p:ℤ)^targ) (u:ℤ)`, :1014 `hcop.dvd_of_dvd_mul_left` | `def IsCoprime` :45, `IsCoprime.dvd_of_dvd_mul_left` :105 | `Mathlib/RingTheory/Coprime/Basic.lean` (present since 499dadd) |
| :1013 `hnat.isCoprime`, hnat : Nat.Coprime (p^targ) u | `Nat.Coprime.isCoprime`, alias of `Nat.isCoprime_iff_coprime` (@[simp, norm_cast] :51, alias :54) | `Mathlib/RingTheory/Coprime/Lemmas.lean:54` (present since 8ff14b7) |

Public-import closure check (script over pinned tree, public imports
only, incl. dep h2_real_quad_theory1 imports): at 8ff14b7
GeomSum=False, Coprime.Basic=True, Coprime.Lemmas=True; with the
patch below all three True. No other identifier in the file needs
the dropped imports: pre-499dadd slot reported only the IsCoprime
error and the 499dadd slot exactly the 2 errors above, so every
other name already resolved without Nat.GCD.Basic /
GroupWithZero.Basic; Coprime.Lemmas publicly re-exports
Coprime.Basic and Data.Int.GCD (Lemmas.lean:10-11), making those
two lines redundant; grep of GroupWithZero/Basic.lean,
Data/Int/GCD.lean, Data/Nat/GCD/Basic.lean shows neither failing
name defined there (comments only).

## Exact patch for canonical file (import-minimal: net -3 lines)

Also saved as `drafts/lane127_5_assembly.patch`
(`git apply --check` against canonical @8ff14b7: PASS; applying it
reproduces `drafts/lane127_5_assembly.lean` byte-for-byte, diff -q
clean — that copy is the patched canonical, 1430 vs 1433 lines,
use sites now :138/:1008/:1010).

```diff
--- a/h2_small_unit_and_squares.lean
+++ b/h2_small_unit_and_squares.lean
@@ -17,11 +17,8 @@
 import Mathlib.Data.Nat.Choose.Basic
 import Mathlib.Data.Nat.Factorization.Basic
 import Mathlib.Data.Nat.Prime.Basic
-import Mathlib.Data.Nat.GCD.Basic
-import Mathlib.Data.Int.GCD
-import Mathlib.RingTheory.Coprime.Basic
+import Mathlib.Algebra.Ring.GeomSum
 import Mathlib.RingTheory.Coprime.Lemmas
-import Mathlib.Algebra.Order.GroupWithZero.Basic
 import Mathlib.Tactic.Linarith
 import Mathlib.Tactic.LinearCombination
 import Mathlib.Tactic.Positivity
```

Fallback if integrator prefers zero churn: the single added line
`import Mathlib.Algebra.Ring.GeomSum` on top of 8ff14b7 is
sufficient for both errors; the four deletions are minimality only.

## Next step (integrator, not done here)

Apply patch to canonical, commit, redispatch assembly slot
(target drafts/lane123_7_assembly.lean, 18 repo_deps verbatim
lane123_7 sheet, ref Goormaghtigh.goormaghtigh_conjecture.R1.H2,
kind=lean oai=true) — dedupe against sibling 51189651898 harvest.
Only on RESULT+EXIT:0 with standard axioms for
smallBases_cover / closed_small_assembly_of_rawSol / no_rawSol5
does fields 6->5 become quotable (apply steps in
drafts/lane126_5_assembly.md). Residual risk: dep7 has never
elaborated past these two errors, so a further error downstream
in dep7 or deps #8-18/target cannot be excluded by grep.

Friction: brief's slot/commit pairing (51188292526 "after" 8ff14b7)
vs lane126_5 sheet (51188301572 @499dadd, 8ff14b7 sibling run
51189651898 in flight) disagree; resolved by reading lane126_5
sheet + git show, not by re-dispatching. Rule candidate: briefs
cite run@head pairs, and import fixes grep the defining module
before dispatch (two slots burned on guessed imports).
