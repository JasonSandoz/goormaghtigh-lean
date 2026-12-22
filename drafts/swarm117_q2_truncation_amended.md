# swarm117 lane20 — Q2 truncation rule, exact amended text (DRAFT, not applied)

2026-12-21. Draft only: `drafts/swarm116_oai_truncation_rule.md`
is NOT modified by this lane; no dispatch/Lean/GHA/git. H2 OPEN,
closes=0. Purpose: give main the exact P1–P7-amended rule text
(from `drafts/swarm116_oai_rule_amendments.md`, applied in order,
each FIND verified count=1 on a scratch transform in this lane)
so main can (a) apply P1–P7 to the rule file, and/or (b) copy §1
verbatim into the dispatch ledger pre-dispatch, per
`drafts/swarm117_q2_repin.md` §4.1. P8 (optional boundary clauses)
is NOT included; apply whole-or-not as a separate main decision —
if P8 is taken, §2 gains +6 lines (170 total) and §1 is unchanged
(P8 touches only a notes bullet, not the canonical block).

## Pins

- Head filled in §1: `acb792abf7a683c12f85bda88d98048f481df59e`
  (repin §1: local = upstream = remote). If main commits before
  dispatch, re-fill the head in §1 and re-verify target sha;
  do not dispatch under a stale head.
- Run id: sole remaining placeholder in §1, filled after dispatch
  (attempt + run/step conclusions recorded for every shape, P1).
- Target: `h2_spectral_bridge_full.lean`, sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
  (STOP otherwise). Caps frozen: inner 3600 s / job 180 min /
  per-module 1800 s; worst case installs + 7×1800 s OAI (210 min)
  + 3600 s inner = 270 min + installs vs 180-min cap — truncation
  priced/accepted, acceptance unchanged, no post-run
  reclassification.
- Source rule file at draft time: sha256
  `18f1a117ac975b4423e5f4f99e60b6ab69d75dfc09d42b179be24da64442f87b`
  (132 lines); P1–P7-amended text in §2: sha256
  `fb9648f2ac5a2ea4504108d1651cef89b12708350a974a439a177593480536d8`
  (164 lines, net +32; expected
  +55/−23). If main's applied file does not hash to the §2 value
  (modulo a deliberate P8), STOP and re-derive before dispatch.

## 1. Ledger pre-registration text (copy verbatim, pre-dispatch)

Copy everything between the markers into the dispatch ledger
BEFORE dispatching Q2; fill only the run-id placeholder after.

<!-- LEDGER-COPY-START -->
> **Q2 truncation rule (pre-registered, option A).** Dispatch:
> ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, kind=lean,
> target `h2_spectral_bridge_full.lean`, inner 3600 s,
> `timeout_minutes=180`, `oai=true`, args and env empty,
> `repo_deps` absent — no piggyback (the committed workflow has
> no such input; adding `-f repo_deps=h2_y_mod4_eq2_kill.lean`
> is a different dispatch, outside this rule, and needs a
> pre-dispatch amendment pricing its +1800 s worst case and
> naming its acceptance artefact, or its own rule), head =
> `acb792abf7a683c12f85bda88d98048f481df59e`, run id =
> `<filled in at dispatch>`. Record run id, attempt, and run
> and step conclusions in the ledger for every shape. Authorised
> worst case (installs + 7×1800 s OAI + 3600 s inner = 270 min +
> installs) exceeds the 180-min job cap; truncation is a priced,
> accepted outcome of this dispatch, not a surprise and not a
> defect to be repaired by re-dispatch. Acceptance is conjunctive
> and unchanged by truncation: `slot.log` + `oai.log`, 7×
> `OAI … EXIT:0`, 7 sha OK, target `EXIT:0`, RSS, head = dispatched
> head. Anything short of that banks no bridge verdict, the 8
> fields stay unbanked, and step 4 stays gated. A job-kill during
> installs, during the OAI builds, or during the target run is
> **void**: bank whatever logs upload, quote nothing from them as
> bridge evidence, and do not re-dispatch the same shape and do not
> raise any cap (`timeout_minutes`, inner 3600, per-module 1800)
> without Jason. A partial `oai.log` (k<7 modules green) and a
> truncated `slot.log` (no `EXIT:` line) are never partial bridge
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
> inferred from truncation alone. This rule is fixed at dispatch: no outcome may be
> reclassified after the run by amending it; any amendment applies
> only to a future dispatch and is recorded as such.
<!-- LEDGER-COPY-END -->

Ledger fields to record alongside (not part of the rule text):
dispatch identity ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
kind=lean, target `h2_spectral_bridge_full.lean`, args/env empty,
`repo_deps` absent, inner 3600, `timeout_minutes=180`, `oai=true`,
head `acb792abf7a683c12f85bda88d98048f481df59e`, target sha256 `0b7fda05…98e25a`; after dispatch:
run id, attempt, run + step conclusions (every shape); on
completion: bank both logs verbatim same turn, shape number
0–6, fields=8 only on shape 0.

## 2. Full amended rule file text (P1–P7 applied; exact)

This is the complete intended content of
`drafts/swarm116_oai_truncation_rule.md` after P1–P7. Main
applies it (or the P1–P7 patches) — this lane does not.

````markdown
# swarm116 — OAI truncation rule, pre-registered (option A)

2026-12-21. Light read-only audit; this note is the only write.
No edits/git/Lean/GHA/dispatch in this lane. H2 OPEN, closes=0.
Source: `drafts/swarm116_oai_jobcap_pricing.md` option A (dispatch
as sheeted, truncation rule pre-registered), applied to dispatch-
queue Q2 (`drafts/swarm116_dispatch_queue.md`): kind=lean, target
`h2_spectral_bridge_full.lean`, inner 3600 s, `timeout_minutes=180`,
`oai=true`. This note changes no cap and authorises no dispatch; it
fixes, in advance, what every outcome of that dispatch will mean.

## Why this must exist before dispatch

Authorised worst case exceeds the job cap: installs `I` + 7 OAI
modules × 1800 s (210 min) + inner 3600 s = 270 min + `I` against a
180-min job cap (excess ≥90 min + `I`). The target is guaranteed its
full 3600 s only if OAI + `I` ≤ 7200 s. Expected case is tiny
(25,676 B of OAI source, no measured GHA module time), so option A
prices the tail instead of covering it — but only if the meaning of
a truncated run is recorded *before* the run, when it cannot be
chosen to suit the artefact that comes back.

## Canonical rule text (copy verbatim into the dispatch ledger)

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
> and step conclusions in the ledger for every shape. Authorised
> worst case (installs + 7×1800 s OAI + 3600 s inner = 270 min +
> installs) exceeds the 180-min job cap; truncation is a priced,
> accepted outcome of this dispatch, not a surprise and not a
> defect to be repaired by re-dispatch. Acceptance is conjunctive
> and unchanged by truncation: `slot.log` + `oai.log`, 7×
> `OAI … EXIT:0`, 7 sha OK, target `EXIT:0`, RSS, head = dispatched
> head. Anything short of that banks no bridge verdict, the 8
> fields stay unbanked, and step 4 stays gated. A job-kill during
> installs, during the OAI builds, or during the target run is
> **void**: bank whatever logs upload, quote nothing from them as
> bridge evidence, and do not re-dispatch the same shape and do not
> raise any cap (`timeout_minutes`, inner 3600, per-module 1800)
> without Jason. A partial `oai.log` (k<7 modules green) and a
> truncated `slot.log` (no `EXIT:` line) are never partial bridge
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
> inferred from truncation alone. This rule is fixed at dispatch: no outcome may be
> reclassified after the run by amending it; any amendment applies
> only to a future dispatch and is recorded as such.

## Outcome classification (the rule applied, shape by shape)

| # | Outcome | Banks | Quote | Next move |
|---|---|---|---|---|
| 0 | Conjunctive acceptance met (7× OAI EXIT:0, 7 sha OK, target EXIT:0, RSS, head match) | 8-field bridge gate | Yes, per queue Q2 | Fold; step 4 still needs its own gate + kill-olean venue |
| 1 | Job-kill during installs (no `oai.log`, no `slot.log`) | Nothing | No | Void. Diagnose infra; any re-dispatch is a new decision, not an automatic retry |
| 2 | Job-kill during OAI builds (partial `oai.log`, k<7; last `building OAI <m>` names module in flight; no `slot.log`) | At most "modules before `<m>` built at this pin" — and k is a floor (`tee` tail can be lost on kill; `always()` upload after job-timeout cancellation is unverified platform behaviour) | No — never as bridge evidence | Void for Q2. No same-shape retry, no cap raise without Jason |
| 3 | Single OAI module hits its own 1800 s (clean 124 in step log/conclusion only, not `oai.log`; `set -e` aborts step, target never runs; TERM-overrun → shape 2, void) | Priced negative naming the module | As a negative only | Changed shape (lower/split) or Jason-priced raise; never silent re-dispatch |
| 4 | Job-kill during target (complete `oai.log`; `slot.log` truncated, header present, no `EXIT:`/RSS verdict) | OAI-pin evidence only (7× EXIT:0 + 7 sha OK); no bridge verdict — "would pass", "hung", and "OOM imminent" are indistinguishable | OAI-pin only, never the bridge | Void for Q2; fields stay 8-unbanked, step 4 stays gated; no same-shape retry / raise without Jason |
| 5 | Inner 3600 s fires (`EXIT:124` + elapsed + RSS in `slot.log`; TERM-overrun → shape 4, void) | Priced negative, fully attributable | As a negative only | Changed shape or Jason-priced raise; never silent re-dispatch |
| 6 | Clean non-timeout failure attributable from complete logs/conclusions: target `EXIT:1`, OAI module compile error, sha mismatch, install/guard failure, or OOM (e.g. `EXIT:137`) | Negative verdict only; fields stay 8-unbanked, step 4 stays gated | As a negative only | Fix/split (main); plain-error re-dispatch at a changed head is main's; OOM same-shape retry is Jason's |

Notes binding on whoever folds the result:

- kind=lean emits no RESULT line; `EXIT:`/head/RSS in `slot.log`
  plus the `oai.log` lines are the whole verdict. A missing `EXIT:`
  is not "probably passed" and not "probably hung" — it is void.
- Shapes 1/2/4 must not be merged into a narrative of progress
  ("OAI mostly built", "target ran a long time"): the only bankable
  partial is shape 4's complete `oai.log` as OAI-pin evidence, and
  even that moves no field.
- A retry re-pays installs + full OAI build (no OAI/Mathlib cache)
  and a deterministically slow module repeats shapes 2/4 exactly;
  that is why same-shape retry is Jason's call, not the default
  response to a truncated log.
- If Q2 greens (shape 0), bank `oai.log` verbatim the same turn;
  per-module elapsed is not echoed today, so the first green run
  still leaves module times unmeasured unless main adds the
  `date +%s` echo with the option-C workflow commit.

## Scope and amendment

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
- Preconditions from the queue still bind and are not waived by
  this rule: target sha256 `0b7fda05…98e25a` (STOP otherwise),
  dedupe against banked logs, same kind+target `gh run list` check,
  head in `slot.log` = pushed head dispatched.
- Amendment: before dispatch, main may amend freely (record the
  amended text in the ledger). After dispatch, the recorded text is
  the rule for that run; reclassification of its outcome requires
  Jason, and any new rule governs only future dispatches.

## Jason flag

None owed to dispatch Q2 under this rule. Jason's call arises only
if truncation (shapes 1/2/4), a clean timeout (shapes 3/5), or
OOM (shape 6) is followed by a proposed same-shape retry or any
cap raise (`timeout_minutes` 180→~300, inner >3600, per-module
>1800), or if main wants the worst case covered rather than
priced (pricing option B). A plain shape-6 error, fixed and
re-dispatched at a changed head, is main's. Lowering the
per-module timeout (option C) and a smoke measurement (option E)
remain main's.

RESULT swarm116_oai_truncation_rule option=A_preregistered amendments_applied_pre_dispatch=4 scope=Q2_only_ref_pinned_lean_bridge8_inner3600_job180_oai_true_args_env_empty_repo_deps_absent worst270min_plus_installs_gt_cap180_excess90 acceptance_conjunctive_7oai_exit0_7sha_target_exit0_rss_head conclusions_recorded_every_shape shapes=0_green_banks8,1_kill_installs_void,2_kill_oai_void_k_floor,3_module1800_clean124_step_log_only_negative,4_kill_target_void_oai_pin_only,5_inner124_negative,6_clean_error_OOM_negative TERM_overrun_3to2_5to4_void no_same_shape_retry_no_cap_raise_without_jason no_partial_fold_fields8_unbanked_step4_gated amendment_post_dispatch=jason_only jason_flag=retry_raise_OOM_only dispatched=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: the pricing note's rule existed as three bullets inside
  a pricing argument; a main dispatching under time pressure would
  have to extract and reword it into the ledger, and rewording
  after seeing a truncated log is exactly the failure the rule
  exists to prevent. Rule: every priced-truncation dispatch gets a
  standalone note whose canonical block is copied verbatim, with
  only head/run-id placeholders filled in, before dispatch.
  Measure: ledger entry for Q2 matches the block above word for
  word outside the two placeholders.
- Trouble: shapes 2 and 4 look like progress ("k modules built",
  "target ran until killed") and are the most likely to be quoted
  loosely in a status line. Rule: status lines name the shape
  number and the word "void" for 1/2/4, never a module count or a
  runtime as a progress figure. Measure: zero status claims citing
  partial `oai.log` k or truncated `slot.log` elapsed as advance.
- Guessed: nothing new — caps, shapes, and caveats are carried from
  `swarm116_oai_jobcap_pricing.md` and queue Q2 as read in-lane;
  `always()`-upload-after-timeout remains flagged unverified there
  and here. Measured in-lane: source notes only; no workflow, log,
  or dispatch state was inspected beyond them.
````

## 3. What changed vs the unamended rule (summary, not rule text)

- P1: dispatch identity pinned (ref, args/env empty, `repo_deps`
  absent/no piggyback); run id + attempt + run/step conclusions
  recorded every shape.
- P2: shape 6 (clean non-timeout failure incl. OOM) added to the
  canonical text; module-124 location = step log/conclusion only;
  plain `timeout` TERM-overrun converts 3→2 / 5→4, void, no
  reclassification; OOM never inferred from truncation.
- P3/P4: table rows 3 and 5 amended accordingly; row 6 added.
- P5: scope pins ref/args/env/`repo_deps`-absent; piggyback and
  altered identity excluded.
- P6: Jason flag extended to OOM same-shape retry; plain shape-6
  error fixed + re-dispatched at changed head is main's.
- P7: RESULT line updated (amendments=4, shape 6, TERM, flags).
- Unchanged: caps (180/3600/1800), conjunctive acceptance
  (7× OAI EXIT:0, 7 sha OK, target EXIT:0, RSS, head), shapes
  0 green / 1,2,4 void / 3,5,6 priced negatives, fields stay
  8-unbanked and step 4 gated on anything but shape 0, no
  same-shape retry / cap raise without Jason.

RESULT swarm117_q2_truncation_amended draft_only=1 applied=0 head_filled=acb792abf7a683c12f85bda88d98048f481df59e run_id_placeholder_only=1 patches=P1-P7_find_count1_each P8_excluded_optional source_sha=18f1a117ac97 amended_sha=fb9648f2ac5a lines=132->164 ledger_copy_block=section1 caps_frozen=inner3600_job180_module1800 worst270min_plus_installs acceptance_conjunctive_unchanged shapes=0_green,1_2_4_void,3_5_6_negative jason_flag=retry_raise_OOM_only dispatched=0 lean_run=0 gha_run=0 git_write=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: the amended rule existed only as FIND–REPLACE patches
  plus a scratch preview that was explicitly not banked, so main
  had to re-apply patches by hand and then extract the canonical
  block for the ledger — two transcription steps at exactly the
  moment (pre-dispatch) where a drifted word would void the
  pre-registration. Rule: when patches are the deliverable, also
  bank the fully-applied text + the ledger-ready canonical block
  (head filled, run-id the only placeholder) with source/amended
  sha256 and line counts, generated by programmatic transform
  with FIND-count assertions, never retyped. Measure: main's
  applied rule file hashes to the §2 sha256 above (or §2+P8),
  and the ledger entry matches §1 word-for-word outside run id.
- Trouble: P8's whole-or-not status is easy to lose once P1–P7
  text is banked — a later reader could assume the banked text
  is final. Rule: draft headers state excluded optional patches
  and their exact delta (+6 lines, canonical block unaffected).
  Measure: zero dispatches under a rule whose P8 status is
  unrecorded in the ledger.
- Guessed: nothing load-bearing; amended text produced by
  applying the banked P1–P7 FIND/REPLACE pairs verbatim to the
  current rule file in-memory (each FIND count=1 asserted),
  head/target-sha/caps taken from `drafts/swarm117_q2_repin.md`.
  Not verified: current remote head/dedupe (main re-checks in
  dispatch turn), ledger state (main-held), P8 decision.
