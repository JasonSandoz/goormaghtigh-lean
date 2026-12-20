# Hensel apply checklist — main agent, serialized

Date: 2026-12-19. FOCUS H2 assembly prerequisite only: unblocks
non-concatenated Track B / `closed_small_assembly` checking.
Closes no curve and neither wall; do not record as H2 math
progress. Sources of truth (do not duplicate their payloads):
`drafts/h2_check_extension_apply.md` (extension apply + lint
tests), `drafts/hensel_split_fix_patch.md` (rename patch,
importers, check order §4.1, fallback §4.2). This file is the
tick-box sequence joining them. No Lean/git/heavy CAS run by
this agent; nothing applied. Jason rule: leave uncommitted
until both walls finish — plain `mv`, no `git mv`, no commit,
push, or submission at any step below.

## 0. Pre-state re-verified 2026-12-19 (light checks only)

- [ ] Still true at apply time: `h2_check.sh` 43 lines (old,
      builds no local dep oleans); `hensel_split_full.lean`
      2050 lines, quad import commented at :12; no
      `hensel_split.lean`, no `.h2build/`, no `.gitignore`.
      If any differs, someone partially applied — stop, diff
      against the two source docs, do not stack a second apply.
- [ ] Importers exactly as patched-for: 7× `import
      hensel_split` (`composite_certs:4`, `composite_helpers:7`,
      `h2_trackB_closed:7`, `h2_trackB_engine:8`,
      `h2_trackB_helpers:10`, `h2_trackB_ruleB:9`,
      `qadic_aligned_jay:13`), 3× `import qadic_aligned`
      (`composite_certs:5`, `composite_helpers:8`,
      `h2_trackB_ruleB:10`), 0× `import hensel_split_full`.
      Any drift = re-verify patch §2 before touching files.
- [ ] Pre-flight per agents.md: swarm quiesced, `free -h`
      checked, Lean lane serialized main-agent only, one heavy
      CAS at a time (bnfcertify owns CAS; do not parallelize
      Lean steps with swarm/CAS work).

## 1. Extension first (rename alone is not checkable)

Current `h2_check.sh` cannot check any local-importing file
(no dep oleans; LEAN_PATH source ≠ olean). Skipping this step
and renaming first produces a failure that looks like the
rename broke it. Follow `h2_check_extension_apply.md` verbatim:

- [ ] §1 mechanical extraction (asserts + `bash -n` + diff
      eyeball; never hand-copy the ~200-line script), backup to
      `drafts/h2_check_pre_extension_backup.sh`, `.gitignore`
      created with `.h2build/`. Assert fires = patch doc
      drifted, stop and re-read, do not improvise.
- [ ] §2 lint-only tests exact: bgk4 exit 3 `MISSING MODULE
      bgk3`; `h2_trackB_closed` pre-rename exit 3 `MISSING
      MODULE hensel_split`; `h2_c7_certs` exit 0 lint ok.
      RESULT is last log line each time. Any deviation =
      rollback (extension apply §5), log verbatim, no Lean.
- [ ] §3 first full check `h2_c7_certs` EXIT:0, `rebuilt=1`
      (known-good file isolates extension faults; linter-only
      failure → one `H2_MINIMPORTS=0` attribution rerun).
- [ ] §4 rerun EXIT:0, `cached=1`, lint-speed elapsed. No
      synthetic `touch` test (manifest is content-hash).

## 2. Hensel rename patch (hensel patch §1, exact)

- [ ] `mv hensel_split_full.lean hensel_split.lean` (plain mv).
- [ ] Uncomment :12 → `import quad_ideal_bridge` (needed:
      file uses QuadBridge symbols directly; not redundant).
- [ ] 3 qadic edits `import qadic_aligned` →
      `import qadic_aligned_jay` (composite_certs,
      composite_helpers, h2_trackB_ruleB). Without these the
      `open GoormaghtighQAdic` (capital A) trap still fails 3
      importers. Do not rename jay over the skeleton.
- [ ] Text refs same change: README:157, OBLIGATIONS:138-139
      (`:950` citation keeps its line number), 
      `h2_free_aligned.lean:14` comment.
- [ ] NOT in this change: concatenated `*_check.lean` banners
      (stale only on regeneration), removing transitive quad
      imports from the 7 importers (separate measured
      minimization), `bgk3` module (separate H1-legacy
      decision; it is the lint negative test), shim/importer
      rename options B/C (rejected, hensel patch §1).

## 3. Serialized check order (hensel patch §4.1, stop on failure)

One Lean at a time; each step adds one module over cached
deps so failure attribution stays clean. Do not skip to
`h2_trackB_closed` — same topo chain, worse attribution.

- [ ] Lint: `H2_LINT_ONLY=1 ./h2_check.sh h2_trackB_closed.lean`
      ok, 9-module topo `small_bases_3_4_7, quad_ideal_bridge,
      hensel_split, h2_free_kills, h2_trackB_engine,
      qadic_aligned_jay, h2_trackB_ruleB, h2_trackB_helpers,
      h2_trackB_closed`; bgk4 still exit 3 `MISSING bgk3`.
- [ ] `quad_ideal_bridge` EXIT:0 (leaf; isolates pin issues).
- [ ] `hensel_split` EXIT:0 — the fix target, expect long
      pole (2050 lines). Unknown `QuadElt`/`IdealCert` = :12
      uncomment missed. Proof-internal failure = concatenation-
      era drift: log first error verbatim in STATUS, do not
      patch proofs inside this change.
- [ ] `small_bases_3_4_7`, then `qadic_aligned_jay` EXIT:0
      (qadic layer against real hensel before its importers).
- [ ] `h2_free_kills` → `h2_trackB_engine` →
      `h2_trackB_ruleB` (first edited-qadic importer;
      `GoormaghtighQAdic` open failure = qadic edit missed
      here) → `h2_trackB_helpers`, each EXIT:0.
- [ ] `h2_trackB_closed` EXIT:0 + RESULT — assembly
      prerequisite milestone.
- [ ] `composite_helpers` → `composite_certs` EXIT:0
      (remaining edited-qadic importers; certs decide cost is
      the risk, 3600s timeout already in harness).
- [ ] Logs all `drafts/check_20261219_*.log`, RESULT/EXIT last
      line. Extension deferred instead? Manual fallback is
      hensel patch §4.2 verbatim (same topo order, no
      `-DautoImplicit=false`, delete `.h2build` on any
      mid-sequence source change).

## 4. Acceptance + same-turn bookkeeping

- [ ] Grep clean: `^import qadic_aligned$` zero hits,
      `^import hensel_split_full$` zero hits,
      `hensel_split_full` only in concatenated-check banners +
      drafts/history.
- [ ] STATUS.md same turn as first EXIT:0 batch: extension +
      rename applied, lint outcomes, per-module logs/elapsed,
      remove "hensel_split module missing" / "h2_check cannot
      build local deps" claims. Wording: assembly prerequisite
      unblocked, not H2 progress.
- [ ] OBLIGATIONS rows 69/70 filename (+ status only if
      evidence changes); plan.md/README only if contradicting.
- [ ] agents.md trouble log: any step deviating from Expected
      gets friction + smallest fixing rule same turn, applied
      in next swarm briefs (self-improving loop).
- [ ] Tree still uncommitted; `.h2build/` gitignored; backup
      script uncommitted in drafts/ like everything else.
- [ ] Next unblocked step named in STATUS: wire
      `closed_small_assembly` (323-case dispatch) against
      checked Track B imports — that, not this checklist, is
      the assembly milestone.

## 5. Rollback (exact inverse, any point)

- [ ] Hensel: `mv hensel_split.lean hensel_split_full.lean`,
      re-comment :12, revert 3 qadic lines + text refs. After
      builds, delete `.h2build/hensel_split.olean` + manifest
      row.
- [ ] Extension: restore
      `drafts/h2_check_pre_extension_backup.sh`, `rm -rf
      .h2build`, remove `.h2build/` gitignore line (delete file
      if empty). Loses only rebuildable oleans + lint logging;
      no source touched.
- [ ] Pin change (Lean/Mathlib) without rollback: `rm -rf
      .h2build` mandatory (manifest hashes source only).

## Friction footer

- Slowed: the two source docs already contain every exact
  command; the work here was joining them without creating a
  third divergent copy — checklist states order, expected
  outcomes, and stop conditions, and points at payloads.
  Pre-state re-verified light (line counts, import greps,
  absent paths all match both docs as of 2026-12-19).
- Guessed: hensel standalone check cost and whether
  concatenation-era proof content drifted from the quad layer
  (isolated by §3 step order); composite_certs decide cost
  under non-concatenated imports. No Lean run, per swarm rule.
- Rule candidate: apply checklists joining two patch docs
  state (a) which doc owns each payload, (b) the pre-state
  that proves neither was partially applied, (c) the failure
  that masquerades as the other patch's fault (rename without
  extension) — order + masquerade are what a checklist adds
  over its sources.
