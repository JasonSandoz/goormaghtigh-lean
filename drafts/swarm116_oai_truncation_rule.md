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
> kind=lean, target `h2_spectral_bridge_full.lean`, inner 3600 s,
> `timeout_minutes=180`, `oai=true`, head = `<pushed head, filled in
> at dispatch>`, run id = `<filled in at dispatch>`. Authorised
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
> progress and are never folded as such. Clean timeouts — one OAI
> module hitting its own 1800 s (exit 124, target never runs), or
> the inner 3600 s firing with `EXIT:124` + elapsed + RSS in
> `slot.log` — are priced negatives, fully attributable; the next
> move after either is a changed shape (e.g. lowered per-module
> timeout, split) or a Jason-priced cap raise, never a silent
> re-dispatch. This rule is fixed at dispatch: no outcome may be
> reclassified after the run by amending it; any amendment applies
> only to a future dispatch and is recorded as such.

## Outcome classification (the rule applied, shape by shape)

| # | Outcome | Banks | Quote | Next move |
|---|---|---|---|---|
| 0 | Conjunctive acceptance met (7× OAI EXIT:0, 7 sha OK, target EXIT:0, RSS, head match) | 8-field bridge gate | Yes, per queue Q2 | Fold; step 4 still needs its own gate + kill-olean venue |
| 1 | Job-kill during installs (no `oai.log`, no `slot.log`) | Nothing | No | Void. Diagnose infra; any re-dispatch is a new decision, not an automatic retry |
| 2 | Job-kill during OAI builds (partial `oai.log`, k<7; last `building OAI <m>` names module in flight; no `slot.log`) | At most "modules before `<m>` built at this pin" — and k is a floor (`tee` tail can be lost on kill; `always()` upload after job-timeout cancellation is unverified platform behaviour) | No — never as bridge evidence | Void for Q2. No same-shape retry, no cap raise without Jason |
| 3 | Single OAI module hits its own 1800 s (clean 124, `set -e` aborts step, target never runs) | Priced negative naming the module | As a negative only | Changed shape (lower/split) or Jason-priced raise; never silent re-dispatch |
| 4 | Job-kill during target (complete `oai.log`; `slot.log` truncated, header present, no `EXIT:`/RSS verdict) | OAI-pin evidence only (7× EXIT:0 + 7 sha OK); no bridge verdict — "would pass", "hung", and "OOM imminent" are indistinguishable | OAI-pin only, never the bridge | Void for Q2; fields stay 8-unbanked, step 4 stays gated; no same-shape retry / raise without Jason |
| 5 | Inner 3600 s fires (`EXIT:124` + elapsed + RSS in `slot.log`) | Priced negative, fully attributable | As a negative only | Changed shape or Jason-priced raise; never silent re-dispatch |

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
  sheeted above. It does not cover step 4 (same shape + repo_deps),
  any other `oai=true` slot, or Q2 with altered caps; each of those
  needs its own pre-registered line stating the aggregate
  inequality `installs + Σ sub-caps + inner ≤ timeout_minutes×60`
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
if truncation (shapes 1/2/4) or a clean timeout (shapes 3/5) is
followed by a proposed same-shape retry or any cap raise
(`timeout_minutes` 180→~300, inner >3600, per-module >1800), or if
main wants the worst case covered rather than priced (pricing
option B). Lowering the per-module timeout (option C) and a smoke
measurement (option E) remain main's.

RESULT swarm116_oai_truncation_rule option=A_preregistered scope=Q2_only_lean_bridge8_inner3600_job180_oai_true worst270min_plus_installs_gt_cap180_excess90 acceptance_conjunctive_7oai_exit0_7sha_target_exit0_rss_head shapes=0_green_banks8,1_kill_installs_void,2_kill_oai_void_k_floor,3_module1800_clean124_negative,4_kill_target_void_oai_pin_only,5_inner124_negative no_same_shape_retry_no_cap_raise_without_jason no_partial_fold_fields8_unbanked_step4_gated amendment_post_dispatch=jason_only jason_flag=retry_or_raise_only edits=0 git=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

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
