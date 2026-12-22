# swarm116 — OAI rule amendments: exact FIND–REPLACE patches

2026-12-21. Light read-only audit; this note is the only write.
No edits/git/Lean/GHA/dispatch. H2 OPEN, closes=0.
Target file (main applies, pre-dispatch only):
`drafts/swarm116_oai_truncation_rule.md`, per the four
amendments in `drafts/swarm116_oai_rule_review.md`. No cap,
acceptance conjunct, or Jason flag changes; amendments only
partition the outcome space and pin the dispatch identity.

Grounding re-checked in-lane: committed
`.github/workflows/heavy-slot.yml` inputs are exactly
kind/target/args/env/inner_timeout_seconds/timeout_minutes/
oai — there is **no `repo_deps` input today**, so a piggyback
cannot even be dispatched until a venue workflow commit
lands, and then only under a pre-dispatch amendment (P1/P5).
Workflow echoes `OAI $m EXIT:0` only after a successful
`timeout 1800 lean …` (no `-k`, likewise inner `timeout`),
confirming amendments 2 and 4. Ref/args/env pinning is queue
Q2's universal precondition (`swarm116_dispatch_queue.md`).

## Application protocol (main)

1. Apply P1–P7 in order to the target file. Each FIND must
   occur **exactly once** at its step; on 0 or ≥2, STOP and
   re-derive — the file has moved since this note.
2. P8 is the review's optional minor; apply or skip whole,
   never partially.
3. After applying, re-read the canonical block + table once:
   shapes 0–6 must partition green / void (1/2/4) / clean
   negative (3/5/6), with OOM retry and any cap raise as
   Jason's and plain-error changed-head re-dispatch as main's.
4. Copy the amended canonical block verbatim into the dispatch
   ledger, filling only head/run-id. If `repo_deps` piggyback
   is wanted instead, STOP: price it in a further pre-dispatch
   amendment first (P1) — do not dispatch it under this text.

Verified in-lane on a scratch copy (target untouched): all
7 required FINDs count=1 sequentially, P8 FIND count=1,
patched copy +55/−23 lines vs current file, probes for
shape 6 / repo_deps-absent / TERM / conclusion-recording /
row 6 / RESULT token all present. Preview of fully patched
text was scratch-only (`/tmp`, not banked); the patches below
are the deliverable.

## P1 — amendment 3 (repo_deps/ref/args/env) + amendment 2 (ledger conclusions), canonical dispatch sentence

FIND (exact):

````text
> **Q2 truncation rule (pre-registered, option A).** Dispatch:
> kind=lean, target `h2_spectral_bridge_full.lean`, inner 3600 s,
> `timeout_minutes=180`, `oai=true`, head = `<pushed head, filled in
> at dispatch>`, run id = `<filled in at dispatch>`.
````

REPLACE (exact):

````text
> **Q2 truncation rule (pre-registered, option A).** Dispatch:
> ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, kind=lean,
> target `h2_spectral_bridge_full.lean`, inner 3600 s,
> `timeout_minutes=180`, `oai=true`, args and env empty,
> `repo_deps` absent — no piggyback (the committed workflow has
> no such input; adding `-f repo_deps=h2_y_mod4_eq2_kill.lean`
> is a different dispatch, outside this rule, and needs a
> pre-dispatch amendment pricing its +1800 s worst case and
> naming its acceptance artefact, or its own rule), head =
> `<pushed head, filled in at dispatch>`, run id =
> `<filled in at dispatch>`. Record run id, attempt, and run
> and step conclusions in the ledger for every shape.
````

## P2 — amendments 1+2+4 (shape 6, 124 location, TERM tail), canonical outcome text

FIND (exact):

````text
> progress and are never folded as such. Clean timeouts — one OAI
> module hitting its own 1800 s (exit 124, target never runs), or
> the inner 3600 s firing with `EXIT:124` + elapsed + RSS in
> `slot.log` — are priced negatives, fully attributable; the next
> move after either is a changed shape (e.g. lowered per-module
> timeout, split) or a Jason-priced cap raise, never a silent
> re-dispatch.
````

REPLACE (exact):

````text
> progress and are never folded as such. Clean timeouts, *if*
> they occur — one OAI module hitting its own 1800 s (target
> never runs; the 124 is not written to `oai.log`, which echoes
> `EXIT:0` only on success, and exists only in the step
> log/conclusion recorded above), or the inner 3600 s firing
> with `EXIT:124` + elapsed + RSS in `slot.log` — are priced
> negatives, fully attributable; the next move after either is
> a changed shape (e.g. lowered per-module timeout, split) or a
> Jason-priced cap raise, never a silent re-dispatch. Both caps
> are plain `timeout` (no `-k`): a TERM-ignoring Lean overruns
> its sub-cap until the job kill, converting shape 3→2 or 5→4;
> that outcome is void under 2/4, with no reclassification.
> Clean non-timeout failures attributable from complete logs
> and conclusions are shape 6, not void: target `EXIT:1`, OAI
> module compile error (`set -e` abort, no `EXIT:0` for that
> module), sha mismatch, install/guard failure, or OOM (e.g.
> `EXIT:137`/killed, in log or step conclusion). Shape 6 banks
> the negative verdict only (fields stay 8-unbanked, step 4
> stays gated), quoted as a negative only; next move is
> fix/split by main and, for a plain error, re-dispatch at a
> changed head is main's, not a same-shape retry — but
> same-shape retry after OOM is Jason's. An ambiguous kill
> without complete logs stays void under 1/2/4; OOM is never
> inferred from truncation alone.
````

## P3 — amendments 2+4, table row 3

FIND (exact):

````text
| 3 | Single OAI module hits its own 1800 s (clean 124, `set -e` aborts step, target never runs) | Priced negative naming the module | As a negative only | Changed shape (lower/split) or Jason-priced raise; never silent re-dispatch |
````

REPLACE (exact):

````text
| 3 | Single OAI module hits its own 1800 s (clean 124 in step log/conclusion only, not `oai.log`; `set -e` aborts step, target never runs; TERM-overrun → shape 2, void) | Priced negative naming the module | As a negative only | Changed shape (lower/split) or Jason-priced raise; never silent re-dispatch |
````

## P4 — amendments 1+4, table row 5 + new row 6

FIND (exact):

````text
| 5 | Inner 3600 s fires (`EXIT:124` + elapsed + RSS in `slot.log`) | Priced negative, fully attributable | As a negative only | Changed shape or Jason-priced raise; never silent re-dispatch |
````

REPLACE (exact):

````text
| 5 | Inner 3600 s fires (`EXIT:124` + elapsed + RSS in `slot.log`; TERM-overrun → shape 4, void) | Priced negative, fully attributable | As a negative only | Changed shape or Jason-priced raise; never silent re-dispatch |
| 6 | Clean non-timeout failure attributable from complete logs/conclusions: target `EXIT:1`, OAI module compile error, sha mismatch, install/guard failure, or OOM (e.g. `EXIT:137`) | Negative verdict only; fields stay 8-unbanked, step 4 stays gated | As a negative only | Fix/split (main); plain-error re-dispatch at a changed head is main's; OOM same-shape retry is Jason's |
````

## P5 — amendment 3, scope clause

FIND (exact):

````text
- Scope: this rule covers exactly one dispatch shape — Q2 as
  sheeted above. It does not cover step 4 (same shape + repo_deps),
  any other `oai=true` slot, or Q2 with altered caps; each of those
  needs its own pre-registered line stating the aggregate
  inequality `installs + Σ sub-caps + inner ≤ timeout_minutes×60`
  with numbers, or the priced-truncation sentence above.
````

REPLACE (exact):

````text
- Scope: this rule covers exactly one dispatch shape — Q2 as
  sheeted above, on ref
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` with args/env
  empty and `repo_deps` absent. It does not cover the Q2
  `repo_deps` piggyback, step 4 (same shape + repo_deps), any
  other `oai=true` slot, or Q2 with altered caps, ref, args, or
  env; each of those needs its own pre-registered line stating
  the aggregate inequality
  `installs + Σ sub-caps + inner ≤ timeout_minutes×60`
  with numbers, or the priced-truncation sentence above.
````

## P6 — amendment 1, Jason-flag section

FIND (exact):

````text
None owed to dispatch Q2 under this rule. Jason's call arises only
if truncation (shapes 1/2/4) or a clean timeout (shapes 3/5) is
followed by a proposed same-shape retry or any cap raise
(`timeout_minutes` 180→~300, inner >3600, per-module >1800), or if
main wants the worst case covered rather than priced (pricing
option B). Lowering the per-module timeout (option C) and a smoke
measurement (option E) remain main's.
````

REPLACE (exact):

````text
None owed to dispatch Q2 under this rule. Jason's call arises only
if truncation (shapes 1/2/4), a clean timeout (shapes 3/5), or
OOM (shape 6) is followed by a proposed same-shape retry or any
cap raise (`timeout_minutes` 180→~300, inner >3600, per-module
>1800), or if main wants the worst case covered rather than
priced (pricing option B). A plain shape-6 error, fixed and
re-dispatched at a changed head, is main's. Lowering the
per-module timeout (option C) and a smoke measurement (option E)
remain main's.
````

## P7 — RESULT line consistency (all four amendments)

FIND (exact):

````text
RESULT swarm116_oai_truncation_rule option=A_preregistered scope=Q2_only_lean_bridge8_inner3600_job180_oai_true worst270min_plus_installs_gt_cap180_excess90 acceptance_conjunctive_7oai_exit0_7sha_target_exit0_rss_head shapes=0_green_banks8,1_kill_installs_void,2_kill_oai_void_k_floor,3_module1800_clean124_negative,4_kill_target_void_oai_pin_only,5_inner124_negative no_same_shape_retry_no_cap_raise_without_jason no_partial_fold_fields8_unbanked_step4_gated amendment_post_dispatch=jason_only jason_flag=retry_or_raise_only edits=0 git=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0
````

REPLACE (exact):

````text
RESULT swarm116_oai_truncation_rule option=A_preregistered amendments_applied_pre_dispatch=4 scope=Q2_only_ref_pinned_lean_bridge8_inner3600_job180_oai_true_args_env_empty_repo_deps_absent worst270min_plus_installs_gt_cap180_excess90 acceptance_conjunctive_7oai_exit0_7sha_target_exit0_rss_head conclusions_recorded_every_shape shapes=0_green_banks8,1_kill_installs_void,2_kill_oai_void_k_floor,3_module1800_clean124_step_log_only_negative,4_kill_target_void_oai_pin_only,5_inner124_negative,6_clean_error_OOM_negative TERM_overrun_3to2_5to4_void no_same_shape_retry_no_cap_raise_without_jason no_partial_fold_fields8_unbanked_step4_gated amendment_post_dispatch=jason_only jason_flag=retry_raise_OOM_only dispatched=0 closes=0 H2_open EXIT:0
````

## P8 (OPTIONAL minor from review — boundary clauses, notes bullet)

FIND (exact):

````text
- Shapes 1/2/4 must not be merged into a narrative of progress
  ("OAI mostly built", "target ran a long time"): the only bankable
  partial is shape 4's complete `oai.log` as OAI-pin evidence, and
  even that moves no field.
````

REPLACE (exact):

````text
- Shapes 1/2/4 must not be merged into a narrative of progress
  ("OAI mostly built", "target ran a long time"): the only bankable
  partial is shape 4's complete `oai.log` as OAI-pin evidence, and
  even that moves no field.
  Classify on artefacts and conclusions, not phase: a kill
  during OAI clone is shape 1/2 with k=0, and the 7 sha-OK
  lines precede the build loop, so sha evidence is bankable
  even at k=0 (moves no field). A kill during upload after
  `EXIT:0` is written banks as shape 0 iff the full conjunctive
  acceptance is met by artefact.
````

## What this does not do

Does not authorise dispatch, add `repo_deps`, change any cap
(180/3600/1800 frozen), weaken conjunctive acceptance (7×
OAI EXIT:0 + 7 sha OK kept), or move step 4's gate. Jason
flag after patching: none to dispatch; Jason only on
same-shape retry after truncation/clean timeout/OOM, any
cap raise, or covering the worst case (option B).

RESULT swarm116_oai_rule_amendments patches_required=7:P1_amend3_repo_deps_absent_ref_args_env_plus_conclusions,P2_amend124_shape6_124_step_log_TERM,P3_row3,P4_row5_plus_row6,P5_scope,P6_jason_OOM,P7_RESULT optional=P8_boundary_clauses find_counts_all_1_sequential_verified_scratch patched_preview_plus55_minus23_lines workflow_repo_deps_input_absent_today caps_unchanged acceptance_unchanged jason_flag=retry_raise_OOM_only edits=0 git=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: amendment 3 read as a scope wording fix, but the
  committed workflow has no `repo_deps` input at all — the
  piggyback is not merely unpriced, it is currently
  undispatchable, and a future venue commit silently making
  it dispatchable is exactly when the unpriced shape would
  slip in. Rule: scope clauses pin absence of inputs, not
  just values, when a queued option depends on a workflow
  change. Measure: ledger dispatch line matches P1 identity
  field-for-field, `repo_deps` absent.
- Trouble: exact FIND–REPLACE for a blockquote rule is
  brittle to rewrap; hand-copied FINDs would drift. Rule:
  extract FINDs programmatically from the target file and
  verify count=1 sequentially on a scratch copy before
  handing patches to main (done here). Measure: main applies
  P1–P7 with zero FIND misses, or STOPs on first miss.
- Guessed: nothing material — workflow inputs/echo/timeout
  form read as committed; GHA conclusion/attempt recording
  is a ledger requirement on main, not verified platform
  behaviour in this lane (no GHA inspection).
