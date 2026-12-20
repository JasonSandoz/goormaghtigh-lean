# hensel_split fix — exact rename/import patch, importers, check order

Date: 2026-12-19. FOCUS H2 assembly prerequisite (closed_small /
Track B dispatch cannot check non-concatenated until this lands).
No Lean/git/heavy CAS run by this agent; patch NOT applied.
Supersedes nothing: this is the apply-ready form of Option A in
`drafts/hensel_module_fix.md` §2/§4, re-verified against the tree
today (import lines, namespaces, `h2_check.sh` contents).

## 0. Verified current state

- `hensel_split.lean` does not exist. Content is
  `hensel_split_full.lean` (2050 lines, `namespace
  GoormaghtighHensel` :35, `open GoormaghtighQuadBridge` :37),
  whose only local dependency import is commented out at :12:
  `-- import quad_ideal_bridge (concatenated in check assemblies)`.
  So the file does not check standalone either (`QuadElt`,
  `IdealCert` come from `quad_ideal_bridge.lean`, 572 lines,
  `namespace GoormaghtighQuadBridge` :26, Mathlib-only imports).
- Exactly 7 files `import hensel_split` (grep `^import
  hensel_split$`, §2 table). Zero files import
  `hensel_split_full`. Rename therefore needs **zero importer
  edits** for hensel itself.
- Second trap, must ride in the same patch or 3 importers still
  fail: `composite_certs.lean:5`, `composite_helpers.lean:8`,
  `h2_trackB_ruleB.lean:10` import `qadic_aligned` (174-line
  self-declared unchecked skeleton, `namespace GoormaghtighQadic`
  lowercase-d, :44) but all three `open GoormaghtighQAdic`
  (capital A) — defined only in `qadic_aligned_jay.lean:33`
  (577 lines; imports `small_bases_3_4_7`/`quad_ideal_bridge`/
  `hensel_split` :11-13). Fix is 3 one-line import edits to
  `qadic_aligned_jay`. Do NOT rename jay over the skeleton
  (destroys a labelled design doc to save 3 lines).
- Current `h2_check.sh` does **not** build local dependencies to
  oleans and emits no target olean; LEAN_PATH has repo root but
  Lean `import` needs an olean, not source. No `.olean` and no
  `.h2build/` in repo. **Rename alone is therefore not
  checkable**: apply `drafts/h2_check_extension_patch.md` first
  (lint + serialized topo olean build into `.h2build/`), or use
  the manual fallback in §4.2. This is the step most likely to
  be skipped and misread as "rename broke it".

## 1. Exact patch (main agent applies; nothing committed)

Plain `mv`, not `git mv`: Jason rule is leave-uncommitted until
both walls finish; staging a rename is unnecessary state.

```bash
cd ~/workspace/goormaghtigh-lean
mv hensel_split_full.lean hensel_split.lean
```

```diff
--- a/hensel_split.lean
+++ b/hensel_split.lean
@@ -9,7 +9,7 @@ import Mathlib.Tactic.LinearCombination
 import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.Ring
--- import quad_ideal_bridge (concatenated in check assemblies)
+import quad_ideal_bridge
 
 /-!
 # Hensel prime-splitting layer for H1 finite bases — Part 1 of 2
```

```diff
--- a/composite_certs.lean
+++ b/composite_certs.lean
@@ -2,7 +2,7 @@ import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.IntervalCases
 import quad_ideal_bridge
 import hensel_split
-import qadic_aligned
+import qadic_aligned_jay
 import composite_helpers
 import Mathlib.Tactic.Ext
--- a/composite_helpers.lean
+++ b/composite_helpers.lean
@@ -5,7 +5,7 @@ import Mathlib.Data.Nat.GCD.Basic
 import small_bases_3_4_7
 import quad_ideal_bridge
 import hensel_split
-import qadic_aligned
+import qadic_aligned_jay
 
 /-!
 # Composite-base certificate helpers for Track B (`a ∈ [6, 39]`)
--- a/h2_trackB_ruleB.lean
+++ b/h2_trackB_ruleB.lean
@@ -7,7 +7,7 @@ import Mathlib.Tactic.LinearCombination
 import quad_ideal_bridge
 import hensel_split
-import qadic_aligned
+import qadic_aligned_jay
 import h2_free_kills
 import h2_trackB_engine
```

Text-reference updates in the same working-tree change (line
numbers inside the renamed file are unchanged, so citations like
`:950` stay valid; only the filename changes):

```diff
# README.md:157
-  `ct_*.lean`, `quad_ideal_bridge*.lean`, `hensel_split_full.lean`,
+  `ct_*.lean`, `quad_ideal_bridge*.lean`, `hensel_split.lean`,
# OBLIGATIONS.md:138  hensel_split_full.lean:950 -> hensel_split.lean:950
# OBLIGATIONS.md:139  hensel_split_full.lean     -> hensel_split.lean
# h2_free_aligned.lean:14 (comment only)
--- Concatenated after quad_ideal_bridge.lean and hensel_split_full.lean in
+-- Concatenated after quad_ideal_bridge.lean and hensel_split.lean in
```

Explicitly NOT in this patch:

- Concatenated `*_check.lean` banners (`-- =====
  hensel_split_full.lean =====` in `h2_trackB_closed_check`,
  `h2_trackB_ruleB_check`, `h2_pronic_universal_check`,
  `h2_pronic_complete_bhv_check`, `h2_zones1_to_4_master_check`,
  `h2_free_aligned_check:2599`): they embed content and keep
  checking; banners go stale, fix only on regeneration. Editing
  them now is churn with decide-cost recheck risk.
- Removing now-transitively-redundant `import quad_ideal_bridge`
  lines from the 7 importers: minimal-imports minimization is
  measured by serialized recheck per agents.md, separate change.
  The added `import quad_ideal_bridge` in `hensel_split.lean`
  itself is needed, not redundant (file uses QuadBridge symbols
  directly).
- `bgk3` missing module (`bgk4_jay.lean:4`, only `bgk3_jay.lean`
  exists): same disease, H1-legacy, separate decision. It is
  the negative test in §4.1 step 0, not part of this fix.
- Shim `hensel_split.lean` re-exporting `_full` (Option B) and
  editing 7 importers to `_full` (Option C): rejected in
  `hensel_module_fix.md` §2 — alias debt / canonizing a
  concatenation-era suffix.

Rollback is exact inverse: `mv hensel_split.lean
hensel_split_full.lean`, re-comment :12, revert 3 qadic lines.
No olean invalidation concern pre-first-build; after builds,
delete `.h2build/hensel_split.olean` + manifest row on rollback.

## 2. Importers (all 7, verified line numbers)

| File | `import hensel_split` | Other local imports | Opens Hensel? |
|---|---|---|---|
| `composite_certs.lean` (686) | :4 | quad :3, qadic→jay :5, composite_helpers :6 | yes :17 |
| `composite_helpers.lean` (538) | :7 | small_bases :5, quad :6, qadic→jay :8 | yes :29 |
| `h2_trackB_closed.lean` (1335) | :7 | quad :6, free_kills :8, engine :9, ruleB :10, helpers :11 | via deps |
| `h2_trackB_engine.lean` (526) | :8 | quad :7, free_kills :9 | via deps |
| `h2_trackB_helpers.lean` (559) | :10 | quad :9, free_kills :11, engine :12, ruleB :13 | via deps |
| `h2_trackB_ruleB.lean` (654) | :9 | quad :8, qadic→jay :10, free_kills :11, engine :12 | yes :34 |
| `qadic_aligned_jay.lean` (577) | :13 | small_bases :11, quad :12 | yes :37 |

All 7 already import `quad_ideal_bridge` directly, so no
importer gains a new transitive surprise. Local closure of the
assembly target `h2_trackB_closed` after the patch, topo order
(no cycles):

```
small_bases_3_4_7, quad_ideal_bridge, hensel_split,
h2_free_kills, h2_trackB_engine, qadic_aligned_jay,
h2_trackB_ruleB, h2_trackB_helpers, h2_trackB_closed
```

`composite_certs` closure adds `composite_helpers` (imports
small_bases/quad/hensel/qadic_jay) before itself.

## 3. Why this is on the H2 critical path

`closed_small` assembly dispatch (970/970 coverage verified,
323 literal cases) needs Track B `y≤60` + frontier files checked
as imports, not concatenations; `h2_trackB_closed` is that
entry point and is currently uncheckable as written. This patch
+ check-script extension is the prerequisite for the first
non-concatenated Track B check, hence for wiring
`closed_small_assembly` into the bridge. It closes no curve and
no wall by itself — do not record it as H2 progress beyond
"assembly prerequisite unblocked" in STATUS.

## 4. Check order (main agent only, serialized, one Lean at a time)

### 4.1 Preferred: extension patch applied first

Pre-flight per agents.md: quiesce swarm / check memory before
Lean; one heavy CAS at a time (bnfcertify C13 owns CAS — Lean
checks here are the serialized lane, do not parallelize).

0. Negative/lint tests, no Lean: `H2_LINT_ONLY=1 ./h2_check.sh
   bgk4_jay.lean` must exit 3 `MISSING MODULE bgk3`;
   `H2_LINT_ONLY=1 ./h2_check.sh h2_trackB_closed.lean` post-patch
   must lint ok with the 9-module topo list in §2. If either
   differs, stop — patch or lint is wrong, do not start Lean.
1. `./h2_check.sh quad_ideal_bridge.lean
   drafts/check_20261219_quad_ideal_bridge.log` — leaf, isolates
   Mathlib-pin issues from hensel issues. Require EXIT:0.
2. `./h2_check.sh hensel_split.lean
   drafts/check_20261219_hensel_split.log` — the actual fix
   target; builds quad (cached) + hensel (2050 lines, expect
   the long pole). Require EXIT:0. Failure here with unknown
   `QuadElt`/`IdealCert` = :12 uncomment missed; failure inside
   proofs = concatenation-era content drift, log first error
   verbatim in STATUS, do not patch proofs in this change.
3. `./h2_check.sh small_bases_3_4_7.lean ...` then
   `./h2_check.sh qadic_aligned_jay.lean ...` — proves qadic
   layer against real hensel, before its 3 edited importers.
4. `./h2_check.sh h2_free_kills.lean ...`, then
   `h2_trackB_engine.lean`, then `h2_trackB_ruleB.lean` (first
   edited-qadic importer; `open GoormaghtighQAdic` failure here
   = qadic edit missed in this file), then
   `h2_trackB_helpers.lean`.
5. `./h2_check.sh h2_trackB_closed.lean
   drafts/check_20261219_h2_trackB_closed.log` — assembly
   prerequisite milestone. Require EXIT:0 + RESULT line.
6. `./h2_check.sh composite_helpers.lean ...`, then
   `composite_certs.lean` (remaining edited-qadic importers;
   certs decide cost is the risk, timeout already 3600s).
7. Same turn as first EXIT:0 batch: update STATUS.md (remove
   "hensel_split module missing", record logs/elapsed),
   OBLIGATIONS rows 69/70 filename + status if evidence
   changes, plan.md/README only if they contradict. Nothing
   committed/pushed (Jason leave-uncommitted).

Each step adds exactly one new module over cached deps, so a
failure is attributable to that module or its interface — do
not skip to step 5 to "save time"; the extension would build
the same topo chain anyway, just with worse attribution in one
log.

### 4.2 Fallback if extension patch is deferred

Manual serialized olean builds, same topo order, main agent
only. LEAN_PATH must put the olean dir first; build dir outside
repo root to avoid polluting git status (no `.gitignore` exists
today — extension patch adds `.h2build/` to it):

```bash
cd ~/workspace/goormaghtigh-lean
mkdir -p .h2build
export PATH="$HOME/.elan/bin:$PATH"
DEPS=$(ls -d ~/workspace/mathlib4/.lake/packages/*/.lake/build/lib/lean | paste -sd: -)
export LEAN_PATH="$PWD/.h2build:$PWD:$HOME/workspace/oai-lean:$HOME/workspace/mathlib4/.lake/build/lib/lean:$DEPS"
for m in small_bases_3_4_7 quad_ideal_bridge hensel_split \
         h2_free_kills h2_trackB_engine qadic_aligned_jay \
         h2_trackB_ruleB h2_trackB_helpers h2_trackB_closed \
         composite_helpers composite_certs; do
  echo "== $m $(date -Is)"; free -h | head -2
  timeout 3600 lean -j1 -s65536 -R . -o ".h2build/$m.olean" "$m.lean" \
    > "drafts/check_20261219_$m.log" 2>&1
  ec=$?; echo "RESULT $m EXIT:$ec" | tee -a "drafts/check_20261219_$m.log"
  [ "$ec" -eq 0 ] || break
done
```

Caveats: no staleness manifest (rerun = full rebuild; delete
`.h2build` if any source changes mid-sequence), no
`-DautoImplicit=false` (repo files historically checked
without it; adding it can redden green files for unrelated
reasons), `.h2build/` shows in git status until gitignored —
do not commit it.

## 5. Acceptance criteria

- Lint: no `MISSING MODULE hensel_split`; topo list = §2.
- `hensel_split.lean`, `qadic_aligned_jay.lean`,
  `h2_trackB_closed.lean`, `composite_certs.lean` each EXIT:0
  serialized, logs in `drafts/check_20261219_*.log` ending
  RESULT/EXIT.
- Grep clean: `^import hensel_split_full$` zero hits (already),
  `^import qadic_aligned$` zero hits post-patch,
  `hensel_split_full` only in concatenated-check banners +
  drafts/history.
- STATUS updated same turn; still uncommitted.

## Friction footer

- Slowed: prior design (`hensel_module_fix.md`) already had the
  rename; the non-obvious part re-verifying today was that
  current `h2_check.sh` cannot check *any* local-importing file
  (no dep oleans), so "rename + check" silently fails without
  the extension patch — stated as §0/§4 prerequisite, not a
  footnote.
- Guessed: hensel 2050-line check cost (no prior standalone
  log; concatenated checks exist but elapsed not attributed
  per-module); whether proof content drifted from quad layer
  since concatenation era — step 2 isolates exactly this.
- Rule candidate: any module-rename brief must state (a) all
  importers with line numbers, (b) namespace-open traps one
  level deeper (Qadic/QAdic), (c) whether the check harness
  can build local deps at all — rename correctness ≠
  checkability.
