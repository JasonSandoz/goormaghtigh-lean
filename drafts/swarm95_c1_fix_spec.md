# swarm95 replacement — C1 theory statement fix spec (EXIT:1, 50854345325)

Light spec only: no Lean/git/heavy/GHA dispatch/downloads run here.
Scope: this file only. H2 OPEN. C1 is statement-only and currently
FAILED/UNCHECKED — never quote it as checked until the redispatch
below banks EXIT:0.

## 1. What failed (banked evidence, not re-derived)

- Run 50854345325, heavy-slot `kind: lean`,
  `target: drafts/theory_c1_coleman.lean`, head a8ca981,
  `timeout 900 lean -j1 -s65536 drafts/theory_c1_coleman.lean`,
  wall 0:00.24, max RSS 492268 kB, **slot.log EXIT:1**, no RESULT
  line; slot.log 8474 B, sha256
  `e7dda817e974d85c5d9a3039eb1d5000a479119aada8e2111657992eda6de3b8`
  (`drafts/swarm94_b1c1_bank.md`, C1 section; banking of that log as
  `drafts/banked_20261221_theory_c1_50854345325.log` still owed).
- Root cause: `drafts/theory_c1_coleman.lean` (153 lines) has
  **0 `import` lines** — unique among the theory files
  (B1: 3, B2: 3, C2: 1).
- Observed elaboration errors, all instance synthesis, first at
  line 67: `LE ℕ` and `OfNat ℕ 3` (`ht : 3 ≤ t`, lines 67/102),
  `HSub ℕ Nat Nat` (`alpha_length : alpha.length = 2 * (t - 1)`,
  lines 69/103), `OfNat ℤ 0` (`value s = 0` / `colemanValue s = 0`,
  lines 90/107/122/138). Everything else is cascade, not separate
  missing imports: unknown identifier `AnnihilatorVanishes`
  (line 119) / `AnnihilatorVanishesGlobal` (line 133) because the
  two structures never elaborated, and the `rw` motive failure
  (line 139) downstream of those. No sorry/admit/axiom text in C1.

So the exact missing supply is: Nat/Int order, numeral, and
subtraction instances for the four constructs above (plus whatever
the same lines need once those elaborate, e.g. the `2 *` in
`alpha_length`). Nothing in the file needs module/linear-map,
ZMod, finrank, Coleman, Jacobian, or Stoll API — by design those
are abstract `Prop` parameters (`ExactRow`, `SliceMembership`,
`GateCompatible`).

## 2. Minimal import set — exact one line, sibling-proven

Apply exactly this one-line diff to `drafts/theory_c1_coleman.lean`,
inserted after the header comment and before
`namespace GoormaghtighH2TheoryC1` (mirroring C2's placement at
`drafts/theory_c2_disk.lean:52`); no other change to the file:

```lean
import Mathlib.Tactic.Ring
```

Why this is the exact minimal set to dispatch, not a guess:

- It is the sole import of the sibling C2 statement file, which
  banked **EXIT:0** (run 50855108386,
  `drafts/banked_20261221_theory_c2_50855108386.log`, wall 0:01.26,
  max RSS 1702348 kB) and uses a strict superset of C1's failing
  constructs: identical `ht : 3 ≤ t` (C2:120) and
  `alpha_length : alpha.length = 2 * (t - 1)` (C2:167),
  `List ℤ` rows (C2:154), `value s = 0` (C2:207), and `rw`
  proofs (C2:226/230). That import therefore transitively supplies
  every instance C1 failed to synthesize.
- B1's/B2's three imports (`Mathlib.Algebra.Module.LinearMap.Defs`,
  `Mathlib.Data.ZMod.Basic`, `Mathlib.LinearAlgebra.FiniteDimensional.Defs`
  / `Mathlib.Algebra.Module.Pi`) are for `→ₗ[ZMod 2]`/`Module.finrank`
  content C1 does not have; copying them would not be minimal.
- A hypothetically smaller leaf module (some `Mathlib.Data.Int.*` /
  algebra-defs file) is untested at pin d13f23b7 and risks a second
  EXIT:1 slot to save nothing: one proven line beats one guessed
  line. Do not iterate import guesses across dispatches.
- **Never wholesale `import Mathlib`** (standing rule: import only
  what is needed). Import count after the fix must be exactly 1.

Preflight before redispatch (main, light greps):
`grep -c '^import' drafts/theory_c1_coleman.lean` = 1, that line is
exactly `import Mathlib.Tactic.Ring`, and the diff against a8ca981
for this file is +1 line only (statement text, fields, and the
UNCHECKED friction footer otherwise untouched — footer status line
may be updated by main in the same commit to point at the new run,
but that is bookkeeping, not part of the fix).

## 3. Acceptance on redispatch — what main must bank

Redispatch the same heavy-slot shape: `kind: lean`,
`target: drafts/theory_c1_coleman.lean`, empty args, at a head
containing the one-line fix. Score by slot.log EXIT, never workflow
conclusion. Main banks, in the same fold:

1. Verbatim slot.log as
   `drafts/banked_20261221_theory_c1_<new_run_id>.log`, with its
   size and sha256 recorded next to the run id and head (the
   50854345325 EXIT:1 log is banked too — failure evidence is not
   overwritten by the retry).
2. **EXIT:0** in that log. No RESULT line is expected or required
   for lean kind (B1 50854335906, B2 50855103096, C2 50855108386
   all banked EXIT:0 with no RESULT; missing RESULT ≠ failure
   here). If a RESULT line does appear, record it verbatim.
3. Sanity envelope vs the failure: wall ~1 s and max RSS ~1.7 GB
   (C2-like, import actually loaded), not 0.24 s / 492 MB
   (nothing loaded). A fast EXIT:0 at failure-like RSS means the
   wrong target/head was checked — do not bank as C1-checked.
4. Log contains no elaboration errors and the file still greps
   clean for sorry/admit/axiom; head in the log equals the head
   carrying the import fix.
5. Only then may STATUS/md folds say "C1 statement CHECKED
   EXIT:0 at <head>, run <id>" — superseding FAILED/UNCHECKED,
   with the EXIT:1 history retained.

If the redispatch still EXITs non-zero: bank that log + sha anyway,
C1 stays FAILED/UNCHECKED and uncitable, and the next step is
reading its first error — not adding more imports blind, and never
escalating to wholesale Mathlib.

## 4. Ceilings — statement-checked ≠ discharged

Even at EXIT:0, this pays zero math debt and moves no percentage:

- Zero instances are constructed: no curve, prime, disk, row, or
  slice is discharged, at slice or global strength. First instance
  owed remains the t8 promotion fused C1-slice (per the file's own
  footer).
- The four sub-debts stay separate fields and fail independently:
  exact lift, membership (consumes B1-strong + B2a-rows by name;
  B1-weak/delta slack never de-conditions a sigma row), value
  identification, row/gate compatibility (alpha0-unit or c_e
  Newton polygon, never j0-only; truncated row ≠ exact row).
  A bare `vanishes` projection is not C1.
- Slice ≠ global; nothing transfers across curve/prime/disk/row
  (Branch B p=3, Branch A 3∤t two-disk p=3, 3∣t p=5 multi-disk are
  different instances). C2/C3 (shape/tail, diskOf_spec) discharge
  separately: C1-checked with C2/C3 labelled is progress, not
  closure, and cond2/verifier PASS does not imply vanishing.
- No GRH/B1/B2 hypothesis is in the type; GRH/iso/Stage-1 labels
  are properties of a future discharge, recorded with it.

Friction footer:
Trouble: the C1 file was authored and dispatched with 0 imports
while every sibling theory file carried at least one, and its
EXIT:1 sat as "dispatched/UNCHECKED" for a swarm; the fix then
risked stalling as "minimal import untested, not diff-ready"
because no sheet named the exact line.
Rule: a new theory/statement .lean file copies the import block of
its closest checked sibling at authoring time (here C2's single
`Mathlib.Tactic.Ring`), dispatch preflight asserts ≥1 `import`
line or an explicit no-import waiver, and any EXIT:1 fix spec must
name the exact import line(s) with sibling EXIT evidence — never
"add a minimal import" unnamed. Measure: zero theory dispatches
with 0 imports and zero fix specs without a literal diff.
