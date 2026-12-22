# swarm116 — OAI truncation rule review

2026-12-21. Light read-only audit; this note is the only write.
No edits/git/Lean/GHA/dispatch. H2 OPEN, closes=0.
Reviewed: `drafts/swarm116_oai_truncation_rule.md` against
`drafts/swarm116_oai_jobcap_pricing.md`, queue Q2 in
`drafts/swarm116_dispatch_queue.md`, and
`.github/workflows/heavy-slot.yml` as committed.

## Verdict

Sound and dispatch-usable as option A, with four pre-dispatch
amendments main should fold into the canonical block (amendment
before dispatch is expressly main's under the rule). None changes
a cap, the acceptance bar, or a Jason flag; all four close
classification holes the current table would leave to
post-hoc judgement — exactly what pre-registration exists to
prevent.

## Verified correct

- Arithmetic: 7×1800 s = 210 min OAI worst case, +3600 s inner =
  270 min + installs `I` vs 180-min job cap, excess ≥90 min + `I`;
  target guaranteed full 3600 s iff OAI + `I` ≤ 7200 s. Matches
  pricing note and workflow (7-module serial loop, `timeout 1800`
  each, `set -e`; job `timeout-minutes` from input).
- Acceptance conjunctive and truncation-proof: `slot.log` +
  `oai.log`, 7× `OAI … EXIT:0`, 7 sha OK, target `EXIT:0`, RSS,
  head = dispatched head. The 7-sha-OK conjunct is an addition
  over queue Q2's acceptance line (which omits it) and is
  checkable: workflow runs `sha256sum -c` on 7 files before the
  build loop, printing 7 `: OK` lines. Keep it.
- Shapes 0/1/2/4/5 as classified match the workflow mechanics:
  kind=lean emits no RESULT; `elapsed_seconds`/`EXIT:` are
  appended only after the target returns, so a job-kill during
  the target leaves a header-only truncated `slot.log` with no
  RSS verdict (shape 4 void, complete `oai.log` bankable as
  OAI-pin evidence only); partial `oai.log` k is a floor
  (process-substitution `tee` tail loss) and `always()` upload
  after job-timeout cancellation is unverified platform
  behaviour (shape 2 caveats correctly carried); inner 3600
  firing gives `EXIT:124` + elapsed + RSS (shape 5 priced
  negative). No partial fold, fields stay 8-unbanked, step 4
  stays gated on green fold + kill-olean venue — all as queue Q2.
- Preconditions carried, not waived: target sha256
  `0b7fda05…98e25a` (re-verified in-lane:
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`),
  dedupe, same kind+target `gh run list`, head match.
- Jason flags consistent with queue universal rule (any cap
  raise, or same-shape retry after OOM/timeout, is Jason's) and
  pricing option B: none owed to dispatch; Jason's call only on
  same-shape retry / any raise (`timeout_minutes` 180→~300,
  inner >3600, per-module >1800) after shapes 1/2/4 or 3/5, or
  covering the worst case instead of pricing it. Lowering
  per-module timeout (C) and smoke (E) remain main's.
- Amendment discipline (free before dispatch, recorded text
  binds after, reclassification needs Jason, new rule governs
  future dispatches only) is stricter than the pricing note and
  correct.

## Amendments owed before dispatch (main, pre-dispatch)

1. **Clean non-timeout failures are unclassified.** Table 0–5
   covers green, three job-kills, and two clean timeouts, but
   not: target `EXIT:1` (real elaboration failure, complete
   `slot.log` + RSS), OAI module compile error (`set -e` abort,
   no `EXIT:0` for that module), sha mismatch, install/guard
   failure — and not **OOM** (target or module killed, e.g.
   `EXIT:137`, complete logs), which the queue universal rule
   expressly makes a Jason flag for retry. As written,
   "anything short of that banks no bridge verdict" is true but
   the next-move column is silent, and a clean `EXIT:1` risks
   being folded as "void" (it is a bankable negative verdict:
   fix, then re-dispatch at a changed head is main's, not a
   same-shape retry) or an OOM risks being retried without
   Jason. Add shape 6 (clean error/OOM, complete logs): banks
   the negative, quote as negative only; next move fix/split
   (main) for error, Jason for OOM same-shape retry.
2. **Shape 3's exit 124 is not in `oai.log`.** The workflow
   echoes `OAI <m> EXIT:0` only on success; on module timeout
   `set -e` aborts with no code written to the log. The 124
   exists only in the GHA step log/conclusion. Rule should
   require recording run/step conclusion (and attempt) in the
   ledger for every shape — it is also what distinguishes
   job-kill (cancelled/timed-out conclusion) from clean failure
   in shapes 1/2/4 vs 6. Without it, shape 3 vs module-error
   (shape 6) is indistinguishable from artefacts alone.
3. **`repo_deps` piggyback is inside Q2's queue text but outside
   the rule's scope.** Queue Q2 optionally adds
   `-f repo_deps=h2_y_mod4_eq2_kill.lean` if the venue commit
   lands first; the rule's canonical dispatch neither includes
   nor excludes it, and its scope clause excludes only step 4.
   A piggybacked dispatch adds a sub-cap (worst case +1800 s)
   and an acceptance artefact the rule never names. Canonical
   block must state `repo_deps` absent, or be amended
   pre-dispatch to price it. Same for completeness: ref
   `Goormaghtigh.goormaghtigh_conjecture.R1.H2` and args/env
   empty are queue universal preconditions the canonical block
   should name, since it is copied verbatim into the ledger.
4. **TERM-tail caveat dropped.** Pricing noted plain `timeout`
   (no `-k`) for both module and inner caps: a TERM-ignoring
   Lean overruns its sub-cap until the job kill, converting
   shape 3→2 or 5→4. Classification by observed artefact still
   works (void), but the canonical text presents clean timeouts
   as assured shapes. One sentence: clean-timeout shapes are
   priced negatives *if* they occur; TERM-overrun lands in
   2/4 and is void, no reclassification.

Minor, no amendment needed: shape 2's bankable partial omits
that the 7 sha-OK lines precede the build loop, so sha evidence
is bankable even at k=0 (moves no field, same as shape 4's
OAI-pin note); shape 1/2 boundary (kill during OAI clone leaves
an empty/partial `oai.log`, k=0) is resolved by classifying on
artefacts, not phase — worth one clause if main edits anyway.
Kill during upload after `EXIT:0` written satisfies conjunctive
acceptance by artefact and banks as shape 0; rule already
implies this.

## Jason flag

Unchanged from the rule: none owed to dispatch Q2 under option
A. Jason only on same-shape retry or cap raise after
truncation/clean timeout (and, per amendment 1, OOM retry), or
option B cover-the-worst-case. Amendments 1–4 are main's
pre-dispatch text.

RESULT swarm116_oai_rule_review verdict=sound_optionA_usable arithmetic_verified_270plusI_gt180_excess90 guarantee_iff_oai_plus_I_le7200 acceptance_conjunctive_verified_7sha_addition_over_queue_kept shapes0_1_2_4_5_verified_vs_workflow amendments_owed_pre_dispatch=4:shape6_clean_error_OOM_unclassified,shape3_exit124_not_in_oai_log_record_conclusion,repo_deps_piggyback_scope_plus_ref_args_env,TERM_tail_caveat target_sha_reverified_0b7fda05 jason_flag=unchanged_retry_raise_OOM_only edits=0 git=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: the rule classified every *truncation* shape but not
  the ordinary clean failures (error/OOM) sharing the same
  dispatch; pre-registration that covers only the exotic
  outcomes still leaves the common ones to post-hoc judgement,
  and OOM carries a Jason flag the table never mentions. Rule:
  a pre-registered outcome table must partition the whole
  outcome space (green / clean negative incl. OOM / void),
  checked against the queue's universal Jason flags. Measure:
  next rule note's shapes sum to all conclusions the workflow
  can produce.
- Trouble: two notes (queue Q2, rule) each state acceptance and
  they already differ by the 7-sha conjunct; verbatim-copy
  discipline helps only if the copied text is the single
  source. Rule: when a rule note supersets a queue line, it
  says so explicitly (this review records the sha addition as
  intentional). Measure: zero silent acceptance deltas between
  queue and ledger.
- Guessed: nothing material — shapes checked against workflow
  text as committed; GHA step-conclusion recording for 124 is
  platform behaviour asserted from the workflow's lack of an
  echo, flagged as ledger requirement rather than verified
  in-lane (no GHA inspection in this lane).
