# defaults105 — PoitouLinkage import fix (exact replacements, vs pin)

Scope: verify the 2 bad imports in `drafts/PoitouLinkage.lean` against the
Mathlib pin at `~/workspace/mathlib4` (HEAD `d13f23b723`, toolchain
`leanprover/lean4:v4.34.1`) and name exact replacements. No Lean edited,
no Lean run (serialized main-only check), no git/heavy. All 11 imports
checked for file existence: 9 exist (incl. local `drafts.PoitouBDDFCert`),
exactly the 2 below are missing from the pin.

## The fix (3 lines: 2 imports + 1 companion symbol rename)

```diff
-import Mathlib.MeasureTheory.Integral.SetIntegral
+import Mathlib.MeasureTheory.Integral.Bochner.Basic
-import Mathlib.NumberTheory.NumberField.Embeddings
+import Mathlib.NumberTheory.NumberField.InfinitePlace.Basic
```
(lines 6 and 9 of `drafts/PoitouLinkage.lean`; keep alphabetical position —
`Bochner.Basic` still sorts before `Measure.Lebesgue.Basic`, and
`InfinitePlace.Basic` still sorts after `Harmonic.EulerMascheroni` and
before `RingTheory.Ideal.Basic`, so no reordering needed.)

Plus, required or the file still fails after the import fix:

```diff
-  k2 : cert.r1 = NumberField.nrRealPlaces K ∧ cert.r1 = 1
+  k2 : cert.r1 = NumberField.InfinitePlace.nrRealPlaces K ∧ cert.r1 = 1
```
(line 138.)

## Evidence

### 1. `Mathlib.MeasureTheory.Integral.SetIntegral` → `Mathlib.MeasureTheory.Integral.Bochner.Basic`

- `Mathlib/MeasureTheory/Integral/SetIntegral.lean` does not exist in the pin.
- The file's only use of this import is the set-integral notation at
  `PoitouLinkage.lean:63`: `∫ x in Set.Ioi (0 : ℝ), (1 - f x) * Hfun n r1 x`
  (no `∂μ`, so `volume`). `IntegrableOn` appears only in a comment (line 59);
  no `setIntegral_*` lemma is used anywhere in the file.
- That notation is defined in `Mathlib/MeasureTheory/Integral/Bochner/Basic.lean`
  (the `∫ (...) in s, ... => integral (Measure.restrict volume s) f` notation3).
- Rejected alternative: `Mathlib.MeasureTheory.Integral.Bochner.Set` is the
  successor file for set-integral *lemmas* (its header: "# Set integral …
  Note that the set notations are defined in
  `Mathlib/MeasureTheory/Integral/Bochner/Basic.lean`"), but it is heavier
  (public-imports `LocallyIntegrable`, `Bochner.SumMeasure`,
  `ThickenedIndicator`, …) and nothing in the file needs it. Switch to it
  (plus `Mathlib.MeasureTheory.Integral.IntegrableOn`, which exists in the
  pin) only when a later step actually uses `IntegrableOn`/`setIntegral_*`
  in code, not comments. `volume` on ℝ is already covered by the existing
  line-7 `Mathlib.MeasureTheory.Measure.Lebesgue.Basic` import (exists).

### 2. `Mathlib.NumberTheory.NumberField.Embeddings` → `Mathlib.NumberTheory.NumberField.InfinitePlace.Basic`

- `Mathlib/NumberTheory/NumberField/Embeddings.lean` does not exist in the
  pin; the embeddings file moved to
  `Mathlib/NumberTheory/NumberField/InfinitePlace/Embeddings.lean`.
- But importing `...InfinitePlace.Embeddings` alone is NOT enough: the
  symbol the file needs, `nrRealPlaces` (line 138), is defined in
  `Mathlib/NumberTheory/NumberField/InfinitePlace/Basic.lean:438`
  (`noncomputable abbrev nrRealPlaces := card { w : InfinitePlace K // IsReal w }`),
  inside `namespace NumberField` (line 50) / `namespace InfinitePlace`
  (line 78) — i.e. its full name is `NumberField.InfinitePlace.nrRealPlaces`,
  confirmed by the explicit fully-qualified use at
  `InfinitePlace/Basic.lean:518`. No alias `NumberField.nrRealPlaces` exists
  anywhere in the pin (grep: only definition is line 438 above).
- `InfinitePlace/Basic.lean` public-imports `InfinitePlace.Embeddings`
  (line 10), which public-imports `Mathlib.NumberTheory.NumberField.Basic`
  (its line 10), so the `NumberField` class (lines 124, 269) is covered too
  (it is already pulled in via `drafts.PoitouBDDFCert`, which imports
  `Mathlib.NumberTheory.NumberField.Basic` at its line 9).
- Hence the companion rename at line 138 above. The fallback guessed in
  `drafts/swarm123_poitou_spelling.md` (`NumberField.Embeddings.nrRealPlaces`)
  is wrong against this pin — do not use it.

## What this does / does not buy

- Removes the two unknown-module import errors and the one unknown-constant
  error (`NumberField.nrRealPlaces`) that would immediately follow them.
- Does NOT certify the file checks: no Lean was run here. Remaining names
  (e.g. `Real.sinh`/`Real.cosh`, `add_add_add_comm`, `Module.finrank`,
  cert names from `PoitouBDDFCert`) were not re-audited in this lane;
  swarm123 already flagged several as keep-unverified. Acceptance is still
  main's serialized check: pre-build `drafts/PoitouBDDFCert.olean` on
  `LEAN_PATH` (workspace root) in the same slot, then check
  `drafts/PoitouLinkage.lean`, quote RESULT/EXIT + `#print axioms`.
- Labels unchanged: delta_paid=0, poitou_owed=1, grh=1. This is prep, not
  math progress toward closing H2.

RESULT defaults105_poitou_fix bad_imports=2/11_confirmed_missing_vs_pin_d13f23b723 fix_L6=MeasureTheory.Integral.SetIntegral->MeasureTheory.Integral.Bochner.Basic fix_L9=NumberTheory.NumberField.Embeddings->NumberTheory.NumberField.InfinitePlace.Basic companion_L138=NumberField.nrRealPlaces->NumberField.InfinitePlace.nrRealPlaces rejected=Bochner.Set_heavier_no_lemma_used,InfinitePlace.Embeddings_alone_misses_nrRealPlaces,swarm123_fallback_wrong lean_run=0 lean_edited=0 delta_paid=0 poitou_owed=1

## Friction

- The brief said "2 bad imports", but the import fix alone leaves a third
  hard error (wrong namespace on `nrRealPlaces`) that only appears once
  imports resolve; a lane scoped strictly to imports would have handed main
  a still-failing file. Smallest fixing rule: import-fix briefs should
  require checking the full names of the symbols each bad import was meant
  to provide, not just module existence. (Applied here; cost one grep.)
- Pin has no `lake-manifest.json`/`lakefile` in the repo root to quote the
  Mathlib rev from; pin identity had to be taken from
  `~/workspace/mathlib4` HEAD + `lean-toolchain`. If the GHA slot pins a
  different Mathlib rev than `~/workspace/mathlib4`, re-verify existence
  there before dispatch.
