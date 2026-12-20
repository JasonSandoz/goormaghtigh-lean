# R3 import audit (2026-12-19, no Lean run)

File: reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean
312 lines, 16 imports, copied verbatim from lab/tree/R1.H2.R1.lean
per trouble-log scaffolding rule. Glue checked EXIT:0 with stubbed
parent (STATUS.md). This audit proposes minimization batches;
main agent rechecks serially after each batch. Nothing here is
green until its recheck log exists.

## Per-import verdict

| Import | Used by | Verdict |
|---|---|---|
| OMAReductions.R_..._R1 | parent H2 statement, Goormaghtigh.repunit | KEEP (submission parent) |
| Mathlib.Tactic.NormNum | norm_num x5 (lines 157,161,185 +) | KEEP |
| Mathlib.Tactic.NormNum.Prime | norm_num proving Nat.Prime 3 at 161/185 | KEEP candidate; test removal batch 3 (extension may be transitive) |
| Mathlib.Tactic.Ring | ring x10 | KEEP (may be transitive via NormNum; test batch 3) |
| Mathlib.Tactic.Linarith | linarith x0 | REMOVE batch 1 |
| Mathlib.Tactic.Positivity | positivity x0 | REMOVE batch 1 |
| Mathlib.Tactic.LinearCombination | linear_combination x0 | REMOVE batch 1 |
| Mathlib.Tactic.IntervalCases | interval_cases line 159 | KEEP |
| Mathlib.Algebra.BigOperators.Group.Finset.Basic | Finset.sum_range_succ/add, sum_congr | KEEP candidate; test batch 3 vs Ring.Finset |
| Mathlib.Algebra.BigOperators.Ring.Finset | Finset.mul_sum (defined there:59) | KEEP |
| Mathlib.Data.Nat.Prime.Basic | Nat.Prime, prime_dvd_prime_iff_eq (228) | KEEP |
| Mathlib.Data.Nat.GCD.Basic | no gcd identifier in file | REMOVE batch 1 |
| Mathlib.Data.ZMod.Basic | natCast_eq_zero_iff, val_natCast (defined there) | KEEP |
| Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol | no jacobi/legendre identifier | REMOVE batch 2 WITH replacement below |
| Mathlib.Data.Nat.ModEq | no ModEq identifier | REMOVE batch 1 |
| Mathlib.Data.Int.GCD | no Int identifier | REMOVE batch 1 |

## Transitive-import trap (the real risk)

ZMod.pow_card_sub_one_eq_one (line 177) is defined in
Mathlib/FieldTheory/Finite/Basic.lean, NOT in Data.ZMod.Basic.
It currently arrives transitively, most plausibly via
JacobiSymbol -> QuadraticReciprocity -> finite fields.
Removing JacobiSymbol alone will likely break line 177.
Batch 2 therefore: remove JacobiSymbol AND add
Mathlib.FieldTheory.Finite.Basic (exact defining module,
grep-verified in pin d13f23b7).

Similarly Nat.recOnMul (line 189) is defined in
Mathlib/Data/Nat/Factorization/Induction.lean; check whether
Prime.Basic chain provides it. If batch 1/2 breaks at 189, add
Mathlib.Data.Nat.Factorization.Induction rather than restoring
a bundle. omega (x25), simp, decide, push_cast, congr: core/
transitive via tactic imports; if push_cast breaks, add
Mathlib.Tactic.Push (exists in pin).

## Proposed minimized list (target, unverified)

```
import OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Ring
import Mathlib.Tactic.IntervalCases
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
```
16 -> 10 imports. Batch 3 may cut NormNum.Prime / Ring /
BigOperators.Group.Finset.Basic if transitive: floor 7-8.

## Removal batches + recheck (main agent, serialized, stub LEAN_PATH as in STATUS R3 check)

Batch 1 (zero-use, no replacement): Linarith, Positivity,
LinearCombination, Nat.GCD.Basic, Nat.ModEq, Int.GCD.
Batch 2: JacobiSymbol out, FieldTheory.Finite.Basic in.
Batch 3 (one at a time): NormNum.Prime, Ring,
BigOperators.Group.Finset.Basic.
After each batch:
```
timeout 1800 lean -j1 -s65536 reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R3.lean
```
with stub LEAN_PATH from drafts/check_20261219_r3_glue.log header;
record EXIT + elapsed in a new dated log; revert batch on failure
and add exact defining module instead of restoring bundles.
Final: axiom scratch check main = standard axioms only, and
unused-import warnings = none, before calling imports minimal.
Submission-pin (v4.33.1) check is separate and still owed;
module names above are pin d13f23b7 names and may differ there.

## LTS lint status

Grep clean: no sorry/admit/axiom/native_decide/macro/syntax/
elab/attribute, no #-commands, no double-quote character.
decide x2 (ZMod 9 / ZMod 2 finite checks) is allowed LTS form;
kernel cost trivial at those sizes. Header still says UNCHECKED
pending check: stale after glue EXIT:0, update header when
imports land, without claiming submission-pin green. R3 is last
reduction slot; not submitted; Jason approval required.

## Friction footer
Slowed: sum_range_succ defining module not found by targeted grep
(likely Batteries/core re-export), so BigOperators verdict is
candidate not proven. Guessed: JacobiSymbol is the transitive
source of pow_card_sub_one_eq_one (chain not fully traced).
Rule that would help: check script should optionally emit
unused-import linter output so minimization is measured, not
grep-inferred.
