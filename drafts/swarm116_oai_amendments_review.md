# swarm116 — OAI rule amendments review (P1–P7)

2026-12-21. Light read-only audit; this note is the only write.
No edits/git/Lean/GHA/dispatch. H2 OPEN, closes=0.
Reviewed: `drafts/swarm116_oai_rule_amendments.md` against its
target `drafts/swarm116_oai_truncation_rule.md` (132 lines),
the four amendments in `drafts/swarm116_oai_rule_review.md`,
and committed `.github/workflows/heavy-slot.yml`.

## Verdict

PASS — main may apply P1–P7 in order pre-dispatch, P8 whole or
not at all. All claimed counts reproduce exactly in-lane on a
scratch copy (target untouched).

## FIND counts / scope verified

- Each P1–P8 section carries exactly 2 fenced blocks
  (FIND, REPLACE). Every FIND occurs **exactly once** in the
  current target, and exactly once sequentially as P1→P8 are
  applied to scratch — no order dependence, no overlap trap.
- P1–P7 patched scratch: **+55/−23 lines, 132→164**, matching
  the amendments note's claim. Including optional P8:
  +61/−23, 132→170 (P8 is +6/−0, purely additive).
- Probes present post-patch as claimed: shape 6 (canonical +
  row 6, table rows 0–6 each exactly once — partition
  green / void 1/2/4 / clean negative 3/5/6), `repo_deps`
  absent (×2: P1 canonical, P5 scope), TERM-ignoring overrun
  converting 3→2 / 5→4, conclusion-recording, RESULT token
  `6_clean_error_OOM_negative`.
- Amendment coverage complete, nothing dropped: (1) shape 6
  target `EXIT:1`/module error/sha/install-guard/OOM
  `EXIT:137`, negative-only, plain-error changed-head
  re-dispatch main's, OOM same-shape retry Jason's, ambiguous
  kill stays void; (2) 124 not in `oai.log`, step
  log/conclusion + attempt recorded every shape; (3)
  `repo_deps` absent, ref pinned, args/env empty, piggyback =
  different dispatch needing pre-dispatch pricing; (4) plain
  `timeout` no `-k`, clean timeouts *if* they occur.
- Workflow grounding re-verified as committed: inputs exactly
  kind/target/args/env/inner_timeout_seconds/timeout_minutes/
  oai — no `repo_deps` input exists today; OAI loop is
  `timeout 1800 lean …` (no `-k`) under `set -e` with
  `echo "OAI $m EXIT:0"` only after success; inner slot uses
  plain `timeout $inner`. Amendments 2 and 4's premises hold.
- No scope creep: caps unchanged (180/3600/1800; the one extra
  `1800` token is P1 pricing the piggyback's +1800 s worst
  case, not a cap), conjunctive acceptance untouched (7 sha
  mentions 3→3; EXIT:0 6→8 only from P2/P4 naming the
  module-error shape), step-4 gate retained and restated.

## Minor notes (non-blocking)

- Header "No … Jason flag changes" is imprecise against the
  *current target*: P2/P4/P6 do add OOM-retry-is-Jason's —
  correctly, per review amendment 1 / queue universal rule.
  It is unchanged only relative to the review's intended flag.
  Main need not fix, but should not quote the header as
  "flag unchanged vs current text".
- P7's replacement RESULT drops the old
  `edits=0 git=0 lean_run=0 gha_run=0` tokens (keeps
  `dispatched=0 closes=0 H2_open EXIT:0`). Harmless for a
  pre-registered rule RESULT, but if main wants token parity
  with sibling notes, restore them when applying P7 — that
  would be a main edit beyond the exact REPLACE, so record it.
- Application protocol step 3's partition check is the right
  final gate; FIND-miss STOP rule stands if target moves.

RESULT swarm116_oai_amendments_review verdict=PASS_apply_P1_P7_pre_dispatch_P8_whole_or_skip find_counts_P1_P8_all_1_in_target_and_sequential_scratch patched_P1_P7_plus55_minus23_132to164 with_P8_plus61_minus23_132to170 amendments_1to4_coverage_complete workflow_no_repo_deps_input_timeout1800_no_k_echo_exit0_on_success caps_unchanged acceptance_unchanged minor=header_jason_flag_wording_vs_current_target,P7_drops_edits_git_lean_gha_tokens edits=0 git=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: "+55/−23" silently scopes to P1–P7 only; with P8
  the delta differs, and a main applying all eight against
  that number would false-alarm. Rule: patch notes state
  diff stats per optional subset. Measure: this review's
  both-subset numbers match main's applied diff.
- Trouble: "no Jason flag changes" conflates intended-flag
  with current-text-flag when an amendment's whole point is
  adding a missing flag. Rule: scope claims name their
  baseline (vs current text / vs review intent). Measure:
  zero header-vs-patch flag contradictions in next patch note.
- Guessed: nothing material — counts/diff/coverage computed
  programmatically from the two notes; workflow read as
  committed; no GHA behaviour inspected.
