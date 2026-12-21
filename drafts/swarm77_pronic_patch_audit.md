# swarm77 7/10 — pronic patch audit

Date: 2026-12-21. Scope ONLY this file. No Lean, no git commit, no
heavy CAS, nothing applied. `git apply --check` was run read-only:
in-repo for B1 as written, and in a throwaway `/tmp` copy of the
targets (rename simulated) for the other hunks, so the repo tree
was not touched.

Audited: `drafts/pronic_hensel_patch.md` (280 lines, swarm76 7/10)
against `drafts/pronic_hensel_exact.md` (272 lines) and the target
files. Verdict up front: **pre-state, names, order, gates and claim
ceiling all verify; the sheet is safe to apply by hand-edit, but it
is NOT copy-ready as a `git apply` patch** — B1 as written is a
corrupt patch, and B2–B4/C1/C2 are edit snippets, not unified
diffs. Three small factual slips (below) should be fixed in the
sheet before/at apply time; none changes the plan.

## 1. Pre-state — all verified at audit time (light grep)

Every pre-state item in patch §0 / exact §1 still holds:

- `hensel_split.lean` absent; `hensel_split_full.lean` 2050 lines,
  :12 `-- import quad_ideal_bridge (concatenated in check
  assemblies)`, preceded by NormNum :10 / Ring :11.
- `h2_check.sh` 43 lines (extension not applied).
- Exactly 7× `^import hensel_split$` at the cited lines
  (`composite_certs:4`, `composite_helpers:7`,
  `h2_trackB_closed:7`, `h2_trackB_engine:8`,
  `h2_trackB_helpers:10`, `h2_trackB_ruleB:9`,
  `qadic_aligned_jay:13`); 0× `import hensel_split_full`.
- Exactly 3× `^import qadic_aligned$` (`composite_certs:5`,
  `composite_helpers:8`, `h2_trackB_ruleB:10`);
  `qadic_aligned_jay.lean:11-13` imports `small_bases_3_4_7`,
  `quad_ideal_bridge`, `hensel_split` as stated.
- `h2_pronic_complete_bhv.lean` 271 lines, structure :208-214,
  `odd_ne_pm_one` :209, sole call :231-232, `hy2 : 2 ≤ y` :226;
  concatenated copy 5678 lines, structure :5615-5621, call
  :5638-5639. No `Q ≠ 0` in either yet.
- Text refs: `README.md:2485`, `OBLIGATIONS.md:2293-2294`
  (rows 69/70, cited `:950` inside), `h2_free_aligned.lean:14`
  all still point at `hensel_split_full.lean`; the stale
  README:157 / OBLIGATIONS:138 refs the sheet warns against are
  indeed unrelated lines now.
- General-k artefact: 555 lines, sha256
  `5c124c4c…b2e5` matches patch §0/§4 and
  `pronic_general_k_exact.md`; imports exactly
  `Mathlib.Tactic.Ring`, `Mathlib.Algebra.Ring.Parity`,
  `h2_pronic_universal`; credit line "Gemini (Google) Neon High"
  in header :3; consumers `pronic_bridge_of_orientation` :487,
  `pronic_no_sol_of_orientation` :525; labelled fields
  `hN/hR/hCA0/hCB0/hC4m/hC8m/hEta0_A/hPsi0_A/hA_mem/hB_mem` all
  present in `PronicCollapseInputs` (:456). `BridgeInputs` does
  not occur in the artefact (it is the assembly-side name) — the
  sheet's "no `BridgeInputs` field discharged" is fine as a
  ceiling statement, not a name in the file.

## 2. Patch context / applicability

- **B1 as written fails `git apply --check`: `error: corrupt
  patch at line 8`** (both in-repo and in the /tmp renamed copy).
  Cause: header `@@ -9,7 +9,7 @@` promises 7 old/new lines but
  the sheet prints only 3 (NormNum, Ring, commented import) —
  4 context lines were trimmed for readability. The full
  git-generated hunk (context :9-15, incl. the blank line and
  `/-!` header lines) passes `--check` cleanly in /tmp. Note the
  removal line `--- import quad_ideal_bridge …` is correct
  unified-diff encoding of removing a `--`-comment line; it only
  parses inside a complete hunk.
- **B2–B4, C1, C2 are not unified diffs** (no `---/+++` file
  headers, no `@@` ranges; B2–B4 is one snippet standing for
  three files whose surrounding context differs —
  `composite_certs` next line is `import composite_helpers`,
  `composite_helpers` blank, `h2_trackB_ruleB`
  `import h2_free_kills`). `git apply --check` on each as
  written: `No valid patches in input`. As manual edits they are
  unambiguous: every `-` line matches its target verbatim
  (checked character-for-character, incl. C2's 6-space indent
  and the 5-space diff-context indent on `have hL`), and every
  cited line number is exact.
- With headers/context supplied, C1 and C2 content passes
  `--check` in /tmp (C2 needed full 3-line context; a
  1-context-line version failed to match in git — another reason
  not to hand-trim context). So: content right, packaging not
  machine-applicable. Fix options, either is fine: (a) relabel
  §2–§3 "manual edits, line numbers exact" and drop
  "copy-ready patch text" from the title block, or (b) paste
  full git-generated hunks. Do not let an applier discover this
  mid-rename.
- Order/gates agree with exact sheet and are sound: extension
  (Patch A) before rename (B) before bridge/BHV checks;
  B+D gate (MemAvailable ≥1024 MiB AND SwapFree ≥512 MiB),
  serialized main-only, stop-on-first-failure, rollback is the
  exact inverse in both sheets. Patch §4 check order = exact §5
  order (lint → quad → hensel → small_bases → jay → free_kills →
  engine → ruleB → helpers → closed → composite_helpers →
  composite_certs → bridge → BHV). One nit: §4 hard-codes
  `drafts/check_20261221_pronic_bridge.log`; if applied on a
  later date the log name should follow the actual date (the
  BHV line already uses `<date>`).

## 3. Names vs exact draft + targets

- All Lean names in the patch exist with the stated roles:
  `BHVOddLehmerHyp.odd_ne_pm_one`, `lehmerOddSeq` (def :44),
  `pronic_lehmer_coprime/disc_neg/nondeg` (:68/:75/:82,
  signatures match C2's argument order), both closure theorems
  `h2_pronic_complete_all_k` :219 /
  `h2_pronic_quadElt_complete_all_k` :247,
  `QuadElt`/`IdealCert` used directly in hensel body (B1
  load-bearing claim holds), `open GoormaghtighQAdic` in all
  three B2–B4 files vs skeleton `namespace GoormaghtighQadic`
  (`qadic_aligned.lean:44`) vs jay `GoormaghtighQAdic` (:33) —
  capital-A trap description exact.
- `pow_ne_zero 2 (by omega : y ≠ 0)`: shape is used elsewhere in
  repo (`badprime.lean:135` etc.); `hy2` in scope at call site;
  fallback `(by positivity : (0:ℤ) < y ^ 2).ne'` stated. Still
  elaboration-unverified until the serialized check — sheet
  says so.
- **Slip 1 (count):** "36 theorems" for the bridge artefact
  (patch §0, inherited from `pronic_general_k_exact.md`) —
  actual: 34 `theorem`, 0 `lemma`, 4 `def`, 1 `structure`
  (39 decls). Sha/lines are right, so identity is pinned; fix
  the count to 34 wherever folded into STATUS.
- Patch vs exact sheet: no substantive divergence. Patch adds
  the bridge sha/count, per-artefact claim ceiling (§5), and
  folds exact §§5–7 into its §4–§5; exact sheet's payload-owner
  list (extension/rename/BHV/finish sheets) is preserved in
  patch "Sources" in shortened form. Neither forks payloads.

## 4. BHV Q ≠ 0 label discipline

Sound, and the strongest part of the sheet:

- Counterexample verified against the def: `lehmerOddSeq (-1) 0`
  alternates 1, -1, … (recurrence `(R-2Q)·prev - Q²·prev2` =
  `-prev`), so ℓ=15 gives -1 while coprime/disc/nondeg all
  hold — hypothesis as stated is indeed false; inserting
  `Q ≠ 0 →` after `IsCoprime R Q →` (C1) is the minimal honest
  repair, and C2 discharges it at the sole call site with
  `Q = y^2`, `y ≥ 2`. No other consumer: `odd_ne_pm_one` /
  `h2_pronic_complete_all_k` / `import h2_pronic_complete_bhv`
  occur only in the BHV file + concatenated copy (plus
  OBLIGATIONS row 24). The one other mention,
  `h2_spectral_bridge_full.lean:3052-3056`, is a warning label
  ("NOT BHV … never write closed modulo BHV") on
  `pronic_large_t` — consistent with the sheet, and it does not
  need editing; after repair its "false as quantified" wording
  is historical (unrepaired form), worth a same-turn note only
  if that file is touched for other reasons.
- Ceiling discipline correct throughout: repair "formalizes
  nothing, closes no curve", status stays OPEN-PUBLISHED,
  never cite "modulo BHV", both copies patched, docstring
  :204-207 gains "with `Q ≠ 0`", OBLIGATIONS row 24 + rows
  69/70 and `dead_end.md:8` resolution note in the same-turn
  fold, theorem statements unchanged. `#print axioms` for both
  closure theorems already exists in-file (:268-269, and
  :5675-5676 in the copy), so the §4 axioms expectation will be
  visible in the check log without a scratch file — sheet
  doesn't say this; harmless, but the applier shouldn't add a
  duplicate scratch print expecting it to be the only one.
- **Slip 2 (logs):** "logs 1–3 contain `sorryAx`" (patch §3/§5,
  exact §4/§7) — actually only
  `h2_pronic_complete_bhv_check1.log` contains `sorryAx`
  (5 hits); check2/check3/check4 logs are sorryAx-free with
  standard axioms for both closure theorems. The instruction
  (new log supersedes check4, don't cite old logs, don't edit
  them) is still right; the justification overstates. Fix
  wording to "log 1 contains sorryAx; logs 2–4 predate the
  repair" so nobody later distrusts check2/3 for the wrong
  reason or, worse, trusts check4 as post-repair.
- **Slip 3 (target header, not the sheet):** BHV file header
  :11-13 "Complete Closure … Zero sorry, standard axioms only"
  and quadElt docstring :245-246 ("Drops directly into Track B
  for EVERY k…", no BHV mention) under-label the conditionality
  that :28-29 and :217 state correctly. Patch C only adds
  "with Q ≠ 0" to :204-207. Recommend same-edit label touch:
  header/docstring gain "modulo labelled `BHVOddLehmerHyp`
  (OPEN-PUBLISHED)" — in both copies — so the repaired file
  doesn't read as unconditional closure. This is a label fix,
  not a statement change.
- OBLIGATIONS row 24's "also blocks 19 pronic bases /
  pronic closure conditional on this row" vs sheet's "pronic
  route does not consume BHV": row already self-corrects
  ("pronic19 needs no BHV (§11 P6)"); the §4 fold should
  resolve the tension explicitly when it adds `Q ≠ 0` to row 24,
  not just append.

## 5. Verdict / fixes before applying

Apply-ready as a manual-edit + serialized-check card, in the
stated order, under the stated gate. Before/at apply:

1. Fix B1 hunk (full context) or relabel §§2–3 as manual edits;
   drop "copy-ready" if not machine-applicable. [blocking only
   for `git apply` route]
2. Correct "36 theorems" → 34; "logs 1–3 sorryAx" → log 1 only.
3. Add BHV header/quadElt-docstring label touch (both copies)
   to Patch C; resolve OBLIGATIONS row 24 wording in the fold.
4. Date the bridge check log by actual apply date.
5. Everything else — pre-state, line numbers, names, order,
   gates, rollback, claim ceilings per artefact — verified;
   nothing here may be quoted as proved until its §4 EXIT:0
   log exists.

## Friction footer

- Slowed: distinguishing "content correct" from "patch
  machine-applicable" required simulating the rename in /tmp
  and testing hunks as written vs git-generated; trimmed-context
  hunks in exact/patch sheets look like unified diffs but aren't.
- Guessed: nothing about Lean elaboration (`pow_ne_zero` shape,
  hensel standalone drift, composite decide cost remain
  check-time unknowns, as both sheets state).
- Rule candidate: any sheet titled "exact patch text /
  copy-ready" must either pass `git apply --check` as printed
  (state the command + result in the sheet) or be labelled
  "manual edits"; and counts/log-claims copied between sheets
  (36 theorems, sorryAx logs) get re-grepped at copy time, same
  as line refs — they rot identically.
