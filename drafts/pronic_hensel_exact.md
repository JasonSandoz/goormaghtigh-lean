# Pronic hensel rename+extension — exact patch/checklist (swarm74 6/7)

Date: 2026-12-21. Author ran no Lean/git/heavy CAS, edited only this
sheet. Payload owners (do not create a divergent third copy):
`drafts/h2_check_extension_apply.md` (extension),
`drafts/hensel_split_fix_patch.md` (rename/importers/check order),
`drafts/hensel_apply_checklist.md` (joining checklist, 2026-12-19),
`drafts/bhv_q_repair_patch.md` (BHV), `drafts/finish_pronic.md`
(finish order). This sheet re-verifies pre-state at 2026-12-21,
pins exact hunks, and adds the current memory gate.

## 0. One-line summary

Extension first, then `mv hensel_split_full.lean hensel_split.lean`
+ uncomment quad import + 3 qadic import edits, serialized checks
in topo order, then general-k bridge check, then BHV `Q ≠ 0`
2-hunk repair (source + concatenated copy). Closes no curve,
discharges no `pronic_large_t` by itself; it unblocks checking
Track B / general-k bridge (`drafts/pronic_general_k_bridge.lean.txt`,
555 lines, header :5-11 states this prerequisite verbatim).

## 1. Current state (grep-verified 2026-12-21, light checks only)

- `h2_check.sh` still 43 lines (no local-dep olean building);
  no `.h2build/`, no `.gitignore` — extension NOT applied.
- `hensel_split_full.lean` 2050 lines, :12
  `-- import quad_ideal_bridge (concatenated in check assemblies)`;
  no `hensel_split.lean` — rename NOT applied.
- Exactly 7× `import hensel_split`: `composite_certs.lean:4`,
  `composite_helpers.lean:7`, `h2_trackB_closed.lean:7`,
  `h2_trackB_engine.lean:8`, `h2_trackB_helpers.lean:10`,
  `h2_trackB_ruleB.lean:9`, `qadic_aligned_jay.lean:13`.
  0× `import hensel_split_full` — rename needs zero importer edits.
- Exactly 3× `import qadic_aligned` (skeleton, wrong `open`):
  `composite_certs.lean:5`, `composite_helpers.lean:8`,
  `h2_trackB_ruleB.lean:10`. Target `qadic_aligned_jay.lean`
  imports `small_bases_3_4_7`, `quad_ideal_bridge`, `hensel_split`
  (:11-13) — so qadic fix only checks after rename.
- BHV still unrepaired: `h2_pronic_complete_bhv.lean` (271 lines)
  structure :208-214 has no `Q ≠ 0`; sole call :231-232;
  concatenated `h2_pronic_complete_bhv_check.lean` (5678 lines)
  second copy structure :5615-5621, call :5638-5639.
- Text refs to old name (line numbers moved since 2026-12-19
  checklist — use these, not README:157/OBLIGATIONS:138):
  `README.md:2485`, `OBLIGATIONS.md:2293-2294` (`:950` citation
  inside keeps its line number; rename does not shift lines),
  `h2_free_aligned.lean:14` comment.
- Memory at writing: MemAvailable 415 MB, SwapFree 865 MB.
  Jason-approved default B+D gate (2026-12-21): launch Lean/heavy
  CAS only at MemAvailable ≥1024 MiB AND SwapFree ≥512 MiB,
  logged at launch minute. **Gate currently FAILS on memory** —
  patch application (file edits) may proceed, every check below
  waits. Do not lower gate or extend caps in-slot.

If any pre-state item differs at apply time, someone partially
applied: stop, diff against payload docs, do not stack a second
apply.

## 2. Exact patch A — h2_check extension (FIRST)

Rename alone is not checkable: current harness builds no local
dep oleans, so rename-first failure masquerades as rename fault.
Apply `drafts/h2_check_extension_apply.md` verbatim:

- [ ] §1 mechanical extraction (asserts + `bash -n` + diff eyeball;
      never hand-copy ~200-line script), backup
      `drafts/h2_check_pre_extension_backup.sh`, `.gitignore`
      with `.h2build/`. Assert fires = doc drifted, stop.
- [ ] §2 lint-only exact: bgk4 exit 3 `MISSING MODULE bgk3`;
      `h2_trackB_closed` pre-rename exit 3
      `MISSING MODULE hensel_split`; `h2_c7_certs` exit 0 lint ok.
      RESULT last log line each. Deviation = rollback (§6), no Lean.
- [ ] §3 first full check `h2_c7_certs` EXIT:0 `rebuilt=1`
      (known-good isolates extension faults; linter-only failure →
      one `H2_MINIMPORTS=0` attribution rerun).
- [ ] §4 rerun EXIT:0 `cached=1`. No synthetic `touch` test
      (manifest is content-hash).
- [ ] Every Lean invocation above subject to §1 memory gate,
      serialized main-agent only, swarm quiesced, one heavy CAS
      at a time (none parallel).

## 3. Exact patch B — hensel rename + qadic (one change)

```bash
cd ~/workspace/goormaghtigh-lean
mv hensel_split_full.lean hensel_split.lean   # plain mv, no git
```

Hunk B1, `hensel_split.lean:12` (file uses QuadBridge symbols
directly; import is load-bearing, not redundant):

```diff
--- a/hensel_split.lean
+++ b/hensel_split.lean
@@ -9,7 +9,7 @@
 import Mathlib.Tactic.NormNum
 import Mathlib.Tactic.Ring
--- import quad_ideal_bridge (concatenated in check assemblies)
+import quad_ideal_bridge
```

Hunks B2–B4, one line each (without these the
`open GoormaghtighQAdic` capital-A trap still fails 3 importers;
do NOT rename jay over the skeleton `qadic_aligned.lean`):

```diff
 # composite_certs.lean:5, composite_helpers.lean:8,
 # h2_trackB_ruleB.lean:10 — identical hunk in each
-import qadic_aligned
+import qadic_aligned_jay
```

Text refs same change: `README.md:2485`,
`OBLIGATIONS.md:2293-2294`, `h2_free_aligned.lean:14`:
`hensel_split_full.lean` → `hensel_split.lean` (cited `:950`
unchanged). NOT in this change: concatenated `*_check.lean`
banners (stale only on regeneration), transitive quad-import
minimisation in the 7 importers (separate measured change,
minimal-imports rule), `bgk3` module (separate H1-legacy call;
it is the lint negative test), shim option B / importer-rename
option C (rejected, hensel patch §1).

## 4. Exact patch C — BHV `Q ≠ 0` (claim discipline only)

Why: `BHVOddLehmerHyp.odd_ne_pm_one` false as stated,
counterexample `(R,Q,ℓ)=(-1,0,15)`; BHV Thm 1.4 needs
`αβ=Q≠0`. Pronic route does not consume BHV (non-Wieferich kill
unconditional); never cite "modulo BHV" before or after — repair
makes the labelled hypothesis honest, formalizes nothing.

Hunk C1, `h2_pronic_complete_bhv.lean:208-214` (+ docstring
:204-207 add "with `Q ≠ 0`" same edit):

```diff
 structure BHVOddLehmerHyp : Prop where
   odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
     IsCoprime R Q →
+    Q ≠ 0 →
     R - 4 * Q < 0 →
     (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
     15 ≤ ℓ →
     lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1
```

Hunk C2, sole call site `h2_pronic_complete_bhv.lean:231-232`
(`hy2 : 2 ≤ y` in scope; no new imports):

```diff
     have hL := hBHV.odd_ne_pm_one M (y ^ 2) ℓ
-      (pronic_lehmer_coprime y) (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
+      (pronic_lehmer_coprime y) (pow_ne_zero 2 (by omega : y ≠ 0))
+      (pronic_lehmer_disc_neg hy2) (pronic_lehmer_nondeg hy2) (by omega)
```

Fallback if `pow_ne_zero` shape differs at pin:
`(by positivity : (0:ℤ) < y ^ 2).ne'` — try `pow_ne_zero` first.
No other consumer: grep `odd_ne_pm_one` /
`h2_pronic_complete_all_k` / `import h2_pronic_complete_bhv`
hits only this file + concatenated copy; theorem statements
unchanged, only labelled hypothesis becomes true.

Concatenated copy, do not strand it: regenerate
`h2_pronic_complete_bhv_check.lean` from patched source if
process reproducible; else apply C1+C2 verbatim at :5615-5621
and :5638-5639 and note hand-patch in new log header. New log
supersedes `check4.log` (logs 1–3 contain `sorryAx`, never cite;
do not edit old logs).

## 5. Apply checklist — serialized check order (main only)

Gate every step: memory B+D (§1) + swarm quiesced + no other
Lean/heavy CAS. Stop on first failure; each step adds one module
over cached deps for clean attribution. Do not skip to
`h2_trackB_closed`.

- [ ] Lint: `H2_LINT_ONLY=1 ./h2_check.sh h2_trackB_closed.lean`
      ok, 9-module topo `small_bases_3_4_7, quad_ideal_bridge,
      hensel_split, h2_free_kills, h2_trackB_engine,
      qadic_aligned_jay, h2_trackB_ruleB, h2_trackB_helpers,
      h2_trackB_closed`; bgk4 still exit 3 `MISSING bgk3`.
- [ ] `quad_ideal_bridge` EXIT:0 (leaf; isolates pin issues).
- [ ] `hensel_split` EXIT:0 — fix target, expect long pole
      (2050 lines). Unknown `QuadElt`/`IdealCert` = B1 missed.
      Proof-internal failure = concatenation-era drift: log first
      error verbatim in STATUS, do not patch proofs in this change.
- [ ] `small_bases_3_4_7`, then `qadic_aligned_jay` EXIT:0.
- [ ] `h2_free_kills` → `h2_trackB_engine` → `h2_trackB_ruleB`
      (first edited-qadic importer; `GoormaghtighQAdic` open
      failure = B2–B4 missed here) → `h2_trackB_helpers`, EXIT:0 each.
- [ ] `h2_trackB_closed` EXIT:0 + RESULT — assembly prerequisite
      milestone, not H2 math progress; record exactly that.
- [ ] `composite_helpers` → `composite_certs` EXIT:0
      (decide cost is the risk; harness timeout stands, no extension).
- [ ] General-k bridge (finish_pronic step 2, only after above):
      `cp drafts/pronic_general_k_bridge.lean.txt h2_pronic_bridge.lean`
      then `./h2_check.sh h2_pronic_bridge.lean drafts/check_<date>_pronic_bridge.log`
      EXIT:0; axioms in scratch only, never in file. Proves
      closed-form data only; orientation dispatch fields remain
      labelled — closes no `pronic_large_t`.
- [ ] BHV check (step 3): Route 1 concatenated
      `./h2_check.sh h2_pronic_complete_bhv_check.lean drafts/check_<date>_h2_pronic_complete_bhv_qrepair.log`
      EXIT:0, `#print axioms` for both closure theorems only
      `[propext, Classical.choice, Quot.sound]`, no `sorryAx`,
      no new sorry/admit/axiom/native_decide in diff. C2
      elaboration failure = `pow_ne_zero` shape (fallback §4),
      not hypothesis change. Route 2 (source + dep oleans
      quad→ruleB→universal→bhv) only if regeneration impossible
      and hand-patch rejected.
- [ ] Logs `drafts/check_<date>_*.log`, RESULT/EXIT last line,
      sha256 of checked file in STATUS fold same turn.
- [ ] Grep clean: `^import qadic_aligned$` 0 hits,
      `^import hensel_split_full$` 0 hits, `hensel_split_full`
      only in concatenated banners + drafts/history;
      `Q ≠ 0` present in both BHV copies.
- [ ] Same-turn md updates: STATUS (extension+rename applied,
      per-module logs/elapsed, delete "hensel_split missing" /
      "h2_check cannot build local deps"; BHV repaired+rechecked,
      status stays OPEN-PUBLISHED), OBLIGATIONS rows 69/70
      filename + row 24 `Q ≠ 0`, plan/README only if contradicting,
      `dead_end.md:8` resolution note appended (keep original).
- [ ] agents.md trouble log: any deviation from Expected gets
      friction + smallest fixing rule same turn (self-improving
      loop), applied in next swarm briefs.
- [ ] Tree uncommitted, `.h2build/` gitignored. Defaults-go
      (2026-12-21) is NOT commit/push/submit approval; R3 held.
      Next step named in STATUS: u-order lemma / one-split gate
      (finish_pronic steps 4–5), not bulk certs.

## 6. Rollback (exact inverse, any point)

- [ ] BHV: remove C1/C2 lines in source + copy; new log stays as
      evidence, citations revert.
- [ ] Hensel: `mv hensel_split.lean hensel_split_full.lean`,
      re-comment :12, revert B2–B4 + text refs; delete
      `.h2build/hensel_split.olean` + manifest row.
- [ ] Extension: restore `drafts/h2_check_pre_extension_backup.sh`,
      `rm -rf .h2build`, remove `.h2build/` gitignore line
      (delete file if empty). Loses only rebuildable oleans.
- [ ] Pin change without rollback: `rm -rf .h2build` mandatory
      (manifest hashes source only).

## 7. Acceptance / do-not list

Acceptance = RESULT+EXIT:0 log per module in §5 order + axioms
scratch standard-only where stated + grep-clean + same-turn md
fold. A patch applied without its check log is not done;
a check without memory-gate reading logged is not quotable.

Do not: check before extension; rename jay over skeleton; patch
proofs inside rename change; cite BHV/`check4.log` logs 1–3;
hand-copy survivor/cert tables (generator-asserted only);
lower memory gate, extend timeouts, commit/push/submit, or
record any of this as curve closure / `pronic_large_t` discharge.

## Friction footer

- Slowed: four payload docs already held exact commands; work was
  re-verifying 2026-12-21 pre-state (nothing applied since
  2026-12-19 checklist — extension, rename, BHV all still owed)
  and fixing stale line refs (README 157→2485, OBLIGATIONS
  138→2293) without forking payloads. Memory gate failing at
  writing (415 MB available) means checklist is launch-ready
  but not launchable — stated up front, not buried.
- Guessed: hensel standalone check cost / concatenation-era drift;
  `composite_certs` decide cost non-concatenated; `pow_ne_zero`
  elaboration at pin (fallback given); `_check.lean` regeneration
  reproducibility. No Lean run, per swarm rule.
- Rule candidate: exact-patch sheets open with dated pre-state
  re-verification + launch-gate reading, and every line ref
  re-grepped at writing — two-day-old checklists rot in refs
  even when payloads stay correct; stale ref = stop-and-reverify
  trigger, same as partial-apply detection.
