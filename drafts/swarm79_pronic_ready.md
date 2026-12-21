# swarm79 7/10 — pronic manual-edit readiness + corrupt B1 repair spec

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
run by this agent; nothing applied. Readiness re-verification of
`drafts/swarm78_pronic_apply.md` (the apply card) against the live
tree by light grep/sed/sha256, plus the exact repair spec for the
corrupt B1 hunk in `drafts/pronic_hensel_patch.md` §2. This sheet
does not fork payloads: swarm78 remains the card to execute.

## 0. Verdict

- **GO for manual edits** (swarm78 stages A1, B0–B5, C0–C3 as
  hand-edits, in swarm78 order): every anchor re-verified below,
  pre-state unchanged, no partial apply detected.
- **NO-GO for Lean checks at writing minute**: memory gate fails —
  `MemAvailable: 895120 kB` (≈874 MiB < 1024 MiB required),
  `SwapFree: 1040476 kB` (≈1016 MiB ≥ 512 MiB, passes). Per swarm78
  §0 file edits may proceed below gate; checks may not. Re-read
  `/proc/meminfo` at each launch minute; do not lower the gate.
  (Also still required, not verifiable from here: swarm quiesced,
  serialized main-agent-only checks, no parallel heavy CAS.)
- **NO-GO for `git apply` of the patch sheet**, unchanged: B1
  corrupt as printed (§3), B2–B4/C1/C2 snippets not diffs. Manual
  route needs no B1 repair; §3 is only for fixing the sheet itself.

## 1. Anchor re-verification (all match swarm78 pre-state)

| Item | Expected (swarm78) | Found |
|---|---|---|
| `hensel_split.lean` | absent | absent |
| `hensel_split_full.lean` | 2050 lines, :12 commented quad import after NormNum :10 / Ring :11 | exact (:9 LinearCombination, :13 blank, :14 `/-!`) |
| `h2_check.sh` | 43 lines (extension unapplied) | 43 |
| `^import hensel_split$` | 7× at cited lines | 7×: `composite_certs:4`, `composite_helpers:7`, `h2_trackB_closed:7`, `h2_trackB_engine:8`, `h2_trackB_helpers:10`, `h2_trackB_ruleB:9`, `qadic_aligned_jay:13` |
| `^import hensel_split_full$` / `^import qadic_aligned_jay$` | 0× / 0× | 0× / 0× |
| `^import qadic_aligned$` | 3× | 3×: `composite_certs:5`, `composite_helpers:8`, `h2_trackB_ruleB:10` |
| `h2_pronic_complete_bhv.lean` | 271 lines, structure :208, `odd_ne_pm_one` :209, `hy2` :226, call :231-232 | exact; `IsCoprime R Q →` :210, `R - 4 * Q < 0 →` :211, `#print axioms` :268-269 |
| `h2_pronic_complete_bhv_check.lean` | 5678 lines, structure :5615, call :5638-5639 | exact; `IsCoprime` :5617, `#print axioms` :5675-5676 |
| `Q ≠ 0` in either BHV copy | absent | absent (0 hits) |
| Bridge artefact | 555 lines, 34 thm / 0 lemma / 4 def / 1 structure, sha256 `5c124c4c…b2e5` | exact, sha256 re-verified in full |
| B5 text refs | `README.md:2485`, `OBLIGATIONS.md:2293-2294`, `h2_free_aligned.lean:14` | exact, all still `hensel_split_full.lean` |
| Not-yet-applied markers | extension backup, `.gitignore`, `h2_pronic_bridge.lean` absent | all absent (expected pre-state, not blockers) |

No anchor drift ⇒ swarm78's "STOP, partial apply" trigger does not
fire. If any row differs when the main agent starts: stop per
swarm78 §0, diff against payload docs, do not stack a second apply.

## 2. Anchor clarifications for the applier (label/line precision)

Swarm78 is executable as written; three ranges deserve pinning so
the hand-edit lands on the intended line first try:

1. **C0 header insert**: insert after the `Zero \`sorry\`, …` line
   itself — source `:13`, copy `:5420` (swarm78's ":11-13 /
   :5418-5420" ranges name the header block; :11/:5418 is the
   `# Goormaghtigh H2 …` title, :12/:5419 blank).
2. **C2 insert point**: new line `    Q ≠ 0 →` goes between
   `    IsCoprime R Q →` (source :210, copy :5617) and
   `    R - 4 * Q < 0 →` (:211 / :5618).
3. **C1 docstring** is source :205-207 (copy :5612-5614, immediately
   above structure :5615); the `satisfies …` text is on :207 /
   :5614. C0 QuadElt docstring :244-246 / :5651-5653 exact as
   swarm78 states.

Stage order and gates unchanged from swarm78: A extension → A
checks (A2–A4 exact) → B edits → check order I 1–7 → bridge (8) →
C edits → BHV check (9) → grep-clean (10) → md fold (11) → tree
uncommitted (12). Nothing here relaxes claim ceiling (swarm78 §6):
no curve closed, no `pronic_large_t` discharged, BHV stays
OPEN-PUBLISHED, bridge = 34 theorems, only check1 log contains
`sorryAx`. Commit/push/submit still need Jason approval.

## 3. Corrupt B1 — diagnosis and repair spec

### 3.1 Diagnosis (as printed, `pronic_hensel_patch.md` §2)

```diff
--- a/hensel_split.lean
+++ b/hensel_split.lean
@@ -9,7 +9,7 @@
 import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.Ring
--- import quad_ideal_bridge (concatenated in check assemblies)
+import quad_ideal_bridge
```

Two defects, either alone fatal to `git apply`
(`error: corrupt patch at line 8`, audit §2):

1. **Count mismatch**: header promises 7 old / 7 new lines; body
   prints 3 old (2 context + 1 removal) / 3 new (2 context + 1
   addition). 4 context lines were trimmed for readability.
2. **Start offset mismatch**: header starts at line 9, but first
   printed context `import Mathlib.Tactic.NormNum` is line 10
   (line 9 is `import Mathlib.Tactic.LinearCombination`).

Not a defect: `--- import quad_ideal_bridge …` is correct encoding
of removing a `--`-comment line (diff `-` + content `-- import …`).
Do not "fix" it to `-- import …` or `- -- import …`.

Also note the precondition the hunk silently assumes:
`hensel_split.lean` must already exist (B0 `mv` done). Applied
before the rename it fails on missing file, a different error —
repairing the hunk does not make B1 order-independent.

### 3.2 Preferred resolution: no repair, manual edit (swarm78 B1)

Replace line 12 of the renamed file, by hand:
`-- import quad_ideal_bridge (concatenated in check assemblies)`
→ `import quad_ideal_bridge`. One line, no context bookkeeping,
immune to both defects. This is the route swarm78 already cards;
§3.3 exists only if someone wants the sheet itself machine-true.

### 3.3 If repairing the sheet: exact replacement hunk

Option 1 (minimal, recommended — correct counts for the printed
body, no fragile blank-context line):

```diff
--- a/hensel_split.lean
+++ b/hensel_split.lean
@@ -10,3 +10,3 @@
 import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.Ring
--- import quad_ideal_bridge (concatenated in check assemblies)
+import quad_ideal_bridge
```

Option 2 (full 7-line context :9-15, as audit §2 verified passes
`--check` in a `/tmp` renamed copy; note line 6 of the hunk body
is a single space — blank-line context — which Markdown editors
and trailing-whitespace strippers silently destroy, re-corrupting
the patch):

```diff
--- a/hensel_split.lean
+++ b/hensel_split.lean
@@ -9,7 +9,7 @@
 import Mathlib.Tactic.LinearCombination
 import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.Ring
--- import quad_ideal_bridge (concatenated in check assemblies)
+import quad_ideal_bridge
 
 /-!
 # Hensel prime-splitting layer for H1 finite bases — Part 1 of 2
```

(The blank line above `/-!` must carry one leading space in the
file; if it does not survive editing, use Option 1.)

Repair rules, whichever option:

- Edit only the B1 block in `drafts/pronic_hensel_patch.md`; in the
  same edit, fix the sheet's other audited slips or leave them
  flagged — do not half-repair into a new "copy-ready" claim:
  title "copy-ready patch text" (§0) and "36 theorems" (§0) are
  still wrong (34), and B2–B4/C1/C2 remain snippets, so even a
  repaired B1 does **not** make the sheet `git apply`-able as a
  whole. Relabel §§2–3 "manual edits (B1 also machine-applicable
  post-rename)" instead.
- Verification (main agent only; this agent ran no git): after B0
  rename in a throwaway copy, `git apply --check` on the extracted
  B1 block must exit 0, and applying it must change exactly line
  12 (`diff` = one line). In-repo `--check` before rename proves
  nothing (missing file). Record result in the sheet; if `--check`
  fails, revert the sheet edit, keep manual route.
- Do not generate B2–B4/C1/C2 unified diffs as part of this repair
  unless separately tasked: B2–B4 contexts differ per file and C
  hunks span two copies; swarm78's per-line anchors are the
  safer representation.

## 4. Readiness checklist for main agent (in order)

- [ ] Re-run §1 spot anchors; any drift = STOP (swarm78 §0).
- [ ] Confirm swarm quiesced / no parallel heavy CAS; re-read
      memory gate — checks blocked until MemAvailable ≥1024 MiB
      AND SwapFree ≥512 MiB at launch minute (failed at writing:
      ≈874 / ≈1016 MiB). Edits A1/B/C may proceed below gate,
      but A2–A4 checks gate Patch B, so practically: wait for
      gate, then run swarm78 stages in order without interleaving.
- [ ] Apply swarm78 verbatim (A → B → checks I → bridge → C →
      check 9 → grep → fold), with §2 line pins above.
- [ ] B1 by hand (§3.2); sheet repair (§3.3) only as separate,
      explicitly-scoped edit, never as a precondition.
- [ ] Tree left uncommitted; no commit/push/submit without Jason.

## Friction footer

- Slowed: nothing material — swarm78 anchors all re-verified
  clean in one light pass. Only friction was range-vs-line
  ambiguity in C0/C2 anchors (§2 pins) and the memory gate
  failing at writing, which splits the verdict (edits GO /
  checks NO-GO) instead of a clean GO.
- Guessed: nothing. Check-time unknowns unchanged from swarm78:
  `pow_ne_zero` elaboration (fallback carded), hensel standalone
  drift/cost, `composite_certs` decide cost, concatenated-copy
  regeneration, bridge first-failure order. Option-1 B1 hunk
  (§3.3) is count/offset-correct by construction but, like the
  audit's full-context hunk, only `--check` by the main agent
  proves it; this agent ran no git/Lean/CAS.
- Rule candidate: readiness sheets should stamp the memory-gate
  reading with the verdict (gate state is perishable — a GO
  without a timestamped MemAvailable/SwapFree pair misleads the
  next reader), and apply cards should give insert-after line
  numbers, not block ranges, for every insertion hunk.
