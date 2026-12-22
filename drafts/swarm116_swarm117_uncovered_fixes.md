# swarm116 — swarm117 brief uncovered-item fixes U1–U4 (verbatim FIND-REPLACE)

2026-12-21 ~15:51 PST. Light read-only audit; this note is the
only write. Brief NOT edited here — main applies U1–U4 below
(plus F1–F8 from `swarm116_swarm117_brief_fixes.md`, disjoint
regions) to `drafts/swarm116_swarm117_brief.md`. No other
edits, no git, no Lean, no GHA. Source: uncovered list in
`drafts/swarm116_swarm117_fixes_review.md` items 1–4.
H2 OPEN, closes=0, delta_paid=0. Nothing applies/dispatches/
banks here.

## Measured in-lane (not copied)

- B1 simulation on live `drafts/ColemanTrueAnnihilator.lean`
  (428 lines, 18273 B, sha256 `bea56a383b38…ccf5cf`, old
  :313–315 block occurs exactly once): 2-space-indent
  `Nat.lt_or_ge` replacement → **428 lines / 18282 B /
  sha256 `9d0402ed910b5646f9fab4cf0f577f0117447b5ee0dfa9c02
  af6fb35ee9b8666`**; 3-space indent → 18285 B. So the pin
  is checkable to the byte and the post-D sha is predictable
  before applying — any other byte count/sha = STOP, the
  applied text is not the amended block. Compilation still
  unverified (dispatch held to step 8, unchanged).
- `bea56a38` occurs in exactly 15 `drafts/swarm116_*.md`
  files. Only two quote it as a live dispatch pin:
  `swarm116_coleman_fused_prep.md:35,123` and
  `swarm116_dispatch_queue.md:105` (both `bea56a38…5cf`).
  The other 13 are audit/decision/review sheets quoting it
  as the pre-fix state or as provenance (list in U3).
- `gen_t8_promotion.py`: `emit_fused()` stub :543,
  `MAIN_LABELS` :150, default `--out`
  `drafts/h2_coleman_t8_promotion.lean` (absent on disk),
  `FORBIDDEN` tuple :399, `PREC, GUARD = 10, 15`. Interface
  file is `drafts/ColemanTrueAnnihilator.lean` (fused_prep
  :33–35, dispatch_queue Q5).
- `gh run list` supports `--status`, `--branch`, `--commit`,
  `--workflow`, `--limit`, `--json` (local `--help` only, no
  GHA call). Workflow inputs are kind/target/args/env/
  inner_timeout_seconds/timeout_minutes/oai
  (`heavy-slot.yml:8–33`); slot.log header echoes only
  kind/target/args/env/head (`:134–141`) — caps and oai are
  NOT in slot.log, and a queued run has no slot.log at all,
  so queued kind+target is not inspectable from run
  metadata. U1 is written around that fact.

## U1 — step 0 ledger: kill the --limit 50 window, name per-run fields

FIND:
```text
  ledger (run id, kind, target, head, caps, all inputs incl.
  oai) from per-run inspection — `gh run list` alone does not
  dedupe. Running/queued same kind+target = wait, never
  re-dispatch.
```
REPLACE:
```text
  ledger (run id, kind, target, head, caps, all inputs incl.
  oai) seeded WITHOUT a bare `--limit 50` window: (a) active
  runs by status — for each of queued/in_progress/requested/
  waiting/pending, `gh run list --workflow heavy-slot.yml
  --branch Goormaghtigh.goormaghtigh_conjecture.R1.H2
  --status <s> --limit 1000 --json
  databaseId,status,headSha,createdAt,url`, STOP if any
  status returns exactly 1000 (window saturated, dedupe
  unproven); (b) completed runs at the confirmed head —
  same list with `--commit <head>` instead of `--status`.
  Per-run fields: `gh run view <id> --json
  databaseId,status,conclusion,headSha,headBranch,event,
  createdAt,updatedAt,url,jobs`, plus kind/target/args/env
  from that run's slot.log header (artifact) when it exists;
  inner/job caps and oai are in neither — take them from
  main's own dispatch record, never infer. A queued/waiting
  heavy-slot run exposes no kind/target (no slot.log yet,
  inputs not in run JSON): any such run on the branch that
  main cannot identify from its own dispatch record = wait
  until it starts or completes, never assume a distinct
  target. Running same kind+target = wait, never
  re-dispatch.
```

## U2 — step 7.5 commit G: exact paths, G-on-E, labels-at-H2

FIND:
```text
- Step 7.5 (commit G, NEW): replace the `emit_fused()` stub
  at `gen_t8_promotion.py:543`, FORBIDDEN-scan scope pinned,
  commit exact paths, push, record H2, confirm `ls-remote`
  = H2, re-run ledger dedupe, pin Coleman Lean caps here.
  No step-8 dispatch before this completes.
```
REPLACE:
```text
- Step 7.5 (commit G, NEW): replace the `emit_fused()` stub
  at `gen_t8_promotion.py:543`, FORBIDDEN-scan scope pinned
  (the `FORBIDDEN` tuple at `gen_t8_promotion.py:399`
  applied to the emitted fused text, input export artefacts
  named with shas). Commit G stacks directly on commit E
  (E is G's parent/ancestor, never a side branch) and its
  exact paths are: `drafts/gen_t8_promotion.py` itself
  (the replace-stub implementation — omitting it pushes a
  fused artefact whose on-ref generator is still the stub),
  `drafts/h2_coleman_t8_promotion.lean` (fused emission,
  generator default `--out`), and `OBLIGATIONS.md` only if
  the fused field asserts beyond the finite layer (own row,
  per the stub docstring). `drafts/ColemanTrueAnnihilator.lean`
  is NOT in G — it was committed in D; if the build
  mechanism chosen at 7.5 needs any interface byte change,
  STOP: that re-owes the step-5 pin/sha and is a new
  enumerated commit, never folded silently into G. No other
  paths, no `__pycache__`. Push, record H2, confirm
  `ls-remote` = H2, verify E's labels are present AT H2
  (not just head equality): `git merge-base --is-ancestor
  <E> <H2>` and the H2 blob of `drafts/gen_t8_promotion.py`
  shows `MAIN_LABELS` with no `None` values
  (`labels_missing=0` on-ref); re-run ledger dedupe (U1
  seeding), pin Coleman Lean caps here. No step-8 dispatch
  before this completes.
```

## U3 — step 5 forward quotes: the set, enumerated

FIND:
```text
  — neither may be used. Forward dispatch-facing sha quotes
  only, files named exactly in commit D.
```
REPLACE:
```text
  — neither may be used. Forward dispatch-facing sha quotes
  only, and the set is exactly these two files, both quoting
  the live pin `bea56a38…5cf`: `drafts/swarm116_coleman_
  fused_prep.md` (:35, :123) and `drafts/swarm116_dispatch_
  queue.md` (:105, Q5). In commit D, update those three
  quotes to the post-fix pin (U4: `9d0402ed…8666` if the
  18282 B pin holds) and name both files in the commit
  message; commit D paths = `drafts/ColemanTrueAnnihilator.
  lean` + those two files, nothing else. Every other
  `bea56a38` quote is historical provenance and stays
  byte-identical: swarm116_amended_order_review,
  swarm116_apply_order_amendments, swarm116_apply_order_
  risks, swarm116_coleman_acceptance_fixes, swarm116_
  coleman_decision_review, swarm116_coleman_fix_decision,
  swarm116_coleman_interface_check_prep, swarm116_main_
  apply_order, swarm116_nat_le_or_lt_adjudicate, swarm116_
  order_corrections_draft, swarm116_order_corrections_
  review, swarm116_rcases_fix_spec, swarm116_unapplied_
  fixes (all `drafts/*.md`). If main instead intends
  interface_check_prep as the step-8 checklist, it must be
  moved to the forward set BEFORE commit D and its :11–12/
  :104 quotes + 18273 B updated (its RESULT line stays
  historical) — not discovered stale at step 8.
```

## U4 — step 5 B1 pin: byte-exact guard + predicted sha

FIND:
```text
  `checked`, 18273 → 18282 B, zero imports). The original
```
REPLACE:
```text
  `checked`, 18273 → 18282 B, zero imports). Indent is
  exactly 2 spaces on all three replacement lines (the
  amended blockquote's relative indent is ambiguous on
  copy; 3 spaces gives 18285 B). Guard is mechanical, not
  eyeball: after applying, file must be 428 lines /
  18282 B / sha256 `9d0402ed910b5646f9fab4cf0f577f0117447
  b5ee0dfa9c02af6fb35ee9b8666` (simulated in-lane from the
  live bytes, old block occurring once); any other count
  or sha = STOP, do not commit D, the applied text differs
  from the amended block. Compilation remains unverified
  until step 8 — the pin proves identity, not correctness.
  The original
```

## Post-apply checks for main

1. Each U1–U4 FIND matched exactly once; combined with
   F1–F8 the brief diff touches only the 12 named regions.
   U3/U4 sit in the same step-5 bullet but disjoint text;
   apply U4 before U3 or either order — FINDs do not
   overlap (verify, don't assume).
2. Scoped greps after applying: `files named exactly in
   commit D` = 0, `commit exact
   paths` (step 7.5) = 0; `9d0402ed` present in step 5,
   `h2_coleman_t8_promotion.lean` present in step 7.5.
   Bare `bea56a38` survives only inside U3's enumerated
   historical list / refuted-pin sentences — scoped grep,
   not blanket-zero (same rule as F1–F8).
3. At execution: commit D diff = Coleman file + the two U3
   files only, Coleman exactly 18282 B / `9d0402ed…8666`;
   commit G diff ⊆ {gen_t8_promotion.py,
   h2_coleman_t8_promotion.lean, OBLIGATIONS.md?} with E as
   ancestor and labels non-None at H2; ledger seed shows
   per-status active lists (none saturated) + `--commit`
   completed list, queued-unidentified = wait recorded.

RESULT swarm116_swarm117_uncovered_fixes verdict=U1_U4_verbatim_find_replace_for_brief U1_ledger_status_filtered_active_plus_commit_completed_no_limit50_queued_unidentified_eq_wait U2_G_paths_gen_plus_fused_plus_obligations_if_asserts_interface_not_in_G_E_ancestor_labels_at_H2 U3_forward_set_exactly_fused_prep35_123_plus_dispatch_queue105_13_historical_named U4_B1_2space_428lines_18282B_sha256_9d0402ed8666_3space_eq18285_STOP brief_edited=0 edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: three of four uncovered items were deferrals
  ("commit exact paths", "files named exactly in commit D",
  "per-run inspection") that read as decisions but named
  nothing an executor could check. Rule: a step that defers
  a set must name the set or the exact command that derives
  it plus the saturation/STOP condition; "exact paths"
  without the paths is not an instruction. Measure: zero
  apply-order steps whose path/quote/run set is first
  enumerable at execution time.
- Trouble: queued-run kind+target is genuinely uninspectable
  (inputs absent from run JSON, slot.log not yet written),
  so any ledger design assuming per-run inspection covers
  queued runs silently dedupes nothing. Rule: dedupe
  designs state what each run status exposes and default
  unidentifiable active runs to wait. Measure: zero
  dispatches made while an unidentified queued/waiting
  heavy-slot run exists on the branch.
- Guessed: forward/historical split (2 vs 13) is this
  lane's classification from quote context, flagged in U3
  with the one plausible reclassification
  (interface_check_prep) named; OBLIGATIONS.md in G is
  conditional per the stub docstring. Measured in-lane:
  B1 byte/sha simulation both indents, bea56a38 file census
  =15 with contexts, gen file stub/labels/out/FORBIDDEN
  lines, gh flag surface via --help, workflow input/slot.log
  header fields, U1–U4 FIND uniqueness simulated in-memory
  (4/4 count=1, no overlap, no REPLACE pre-exists; scoped
  post-sim greps as in check 2, bare `--limit 50`/`bea56a38`
  surviving only as refuted/enumerated text). Not verified:
  remote head/run state, compilation of B1.
