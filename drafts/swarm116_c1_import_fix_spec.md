# swarm116 — C1 import fix spec (verified, not applied)

Light read-only audit 2026-12-21 ~15:33 PST, per
`drafts/swarm116_theory_b1c1_logs.md`. No edits/git/Lean/GHA/dispatch
run here; this file is the only write. H2 OPEN; C1 is statement-only,
zero instances, discharges nothing either way. Never quote C1 as
checked until the redispatch below banks EXIT:0.

## Verified current state (re-checked this audit)

- `drafts/theory_c1_coleman.lean`: **0 `import` lines**
  (`grep -c '^import'` = 0), 153 lines, 7103 B, sha256
  `fbc9321aca32f44d22d36254b5810ca377eb6c4f41df4a0b845bf43811ccb5b4`
  — byte-identical to the swarm116 pin, so the swarm95 fix has
  still not landed. Header comment ends line 35 (`-/`), line 36
  blank, `namespace GoormaghtighH2TheoryC1` at line 37. No
  sorry/admit/axiom text.
- Failure on record (swarm116/swarm94, not re-run here): run
  50854345325, head a8ca981, `timeout 900 lean -j1 -s65536
  drafts/theory_c1_coleman.lean`, wall 0:00.24, max RSS 492268 kB,
  slot.log EXIT:1, 8474 B, sha256
  `e7dda817e974d85c5d9a3039eb1d5000a479119aada8e2111657992eda6de3b8`,
  log still unbanked in-tree. Root cause is the 0 imports: Nat/Int
  order, numeral, and subtraction instances (`3 ≤ t`,
  `alpha.length = 2 * (t - 1)`, `value s = 0`) never synthesize;
  everything downstream is cascade (`drafts/swarm95_c1_fix_spec.md`
  §1). Nothing in the file needs module/ZMod/finrank/Coleman API —
  those are abstract `Prop` parameters by design.
- Sibling proof: `drafts/theory_c2_disk.lean` has exactly 1 import,
  `import Mathlib.Tactic.Ring` (line 52, after its header comment,
  before its namespace), and banked EXIT:0
  (`drafts/banked_20261221_theory_c2_50855108386.log`, re-grepped
  this audit). C2 uses a superset of C1's failing constructs
  (swarm95 §2), so that one line transitively supplies every
  instance C1 failed to synthesize.

## Exact one-line fix (for main to apply; not applied here)

Insert exactly one line, as new line 36 — immediately after the
header comment's closing `-/` (line 35) and before the existing
blank line, so the blank becomes the separator before
`namespace GoormaghtighH2TheoryC1`:

```diff
 -/
+import Mathlib.Tactic.Ring
 
 namespace GoormaghtighH2TheoryC1
```

No other change to the file. Never wholesale `import Mathlib`
(standing rule: import only what is needed); do not copy B1/B2's
three module/ZMod/finrank imports — C1 has no such content; do not
substitute a guessed smaller leaf module (untested at pin, risks a
second EXIT:1 slot to save nothing).

Preflight before redispatch (main, light greps, all must hold):

- `grep -c '^import' drafts/theory_c1_coleman.lean` = 1, and that
  line is exactly `import Mathlib.Tactic.Ring`.
- Diff for this file vs the pre-fix bytes (sha256 above) is +1
  line only; statement text, fields, and footer otherwise
  untouched (a footer status-line update in the same commit is
  bookkeeping, not part of the fix, and must be called out as such
  if made).
- File still greps clean for sorry/admit/axiom.
- Fix is committed and pushed on branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` before dispatch —
  dispatching the pre-fix head just re-banks EXIT:1.

## Redispatch + acceptance (main; not run here)

```sh
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/theory_c1_coleman.lean -f inner_timeout_seconds=900 -f timeout_minutes=60
```

Acceptance — all required, scored by slot.log, never workflow
conclusion:

1. **EXIT:0** in slot.log. No RESULT line is expected or required
   for lean kind (B1/B2/C2 all EXIT:0 with no RESULT; missing
   RESULT ≠ failure). If a RESULT line appears, record verbatim.
2. Sanity envelope: wall ~1 s, max RSS ~1.7 GB (C2-like, import
   actually loaded). A fast EXIT:0 at failure-like 0.24 s / 492 MB
   means the wrong target/head was checked — reject, do not bank
   as C1-checked.
3. Log head equals the head carrying the one-line fix; log contains
   no elaboration errors.
4. Bank verbatim as
   `drafts/banked_20261221_theory_c1_<new_run_id>.log` with size +
   sha256 recorded next to run id and head. The 50854345325 EXIT:1
   log is banked alongside (still owed per swarm116) — failure
   evidence is not overwritten by the retry.
5. Only then may STATUS/md folds say "C1 statement CHECKED EXIT:0
   at <head>, run <id>", superseding FAILED/UNCHECKED with the
   EXIT:1 history retained.

If the redispatch still EXITs non-zero: bank that log + sha anyway,
C1 stays FAILED/UNCHECKED and uncitable, and the next step is
reading its first error — not adding more imports blind, and never
escalating to wholesale Mathlib.

## Ceiling

Even at EXIT:0 this pays zero math debt and moves no percentage:
zero instances (no curve/prime/disk/row/slice discharged, slice or
global; first instance owed remains the t8 promotion fused
C1-slice), the four sub-debts (exact lift, membership consuming
B1-strong + B2a-rows, value identification, row/gate compatibility
alpha0-unit or c_e Newton polygon, never j0-only) stay separate
fields, slice ≠ global, C2/C3 discharge separately, and
cond2/verifier PASS does not imply vanishing.

Friction footer: the exact one-line fix was already named with
sibling EXIT evidence in swarm95 (~09:xx PST) and re-verified in
swarm116, yet at 15:33 PST the file is still byte-identical with
0 imports — a diff-ready spec with no owner reads as done in later
summaries while nothing has landed. Smallest rule: a fix spec
sheet must name its applying lane (main, next fold) in its
headline, and any later audit that re-pins the pre-fix sha256
escalates it as "fix unapplied, N hours" in the status headline
rather than re-issuing the same spec; measure by zero specs
re-issued unchanged across swarms.
