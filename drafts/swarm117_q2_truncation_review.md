# swarm117 lane27 — review: Q2 truncation amended text vs swarm116 P1–P7

2026-12-21. Audit only; this note is the only write. No
apply/dispatch/Lean/GHA/git. H2 OPEN, closes=0.
Audited: `drafts/swarm117_q2_truncation_amended.md` against
`drafts/swarm116_oai_rule_amendments.md` (P1–P7, P8 optional)
applied to `drafts/swarm116_oai_truncation_rule.md`, pins
cross-checked vs `drafts/swarm117_q2_repin.md` §4 item 1.

## Verdict: PASS — exact, safe for main to apply / copy §1

Re-derived programmatically in-lane (in-memory transform,
FIND-count assertions), not by eye:

- Amended draft file itself: sha256
  `2b8e2d9c2ea7f260f81a33f141c1cc3633452e98861f696b84c43f0da3832a6a`,
  327 lines.
- Source rule file: sha256
  `18f1a117ac975b4423e5f4f99e60b6ab69d75dfc09d42b179be24da64442f87b`,
  132 lines — matches the draft's pin and repin §4.1. Source
  is still unamended (no shape 6 / repo_deps-absent text).
- P1–P7 applied in order to source: every FIND count=1
  sequentially (P1 4→12 ln, P2 7→24, P3 1→1, P4 1→2,
  P5 6→10, P6 7→9, P7 1→1). Result: 164 lines, diff
  +55/−23 vs source, sha256
  `fb9648f2ac5a2ea4504108d1651cef89b12708350a974a439a177593480536d8`
  — byte-identical to the draft's §2 fenced text and to its
  claimed amended sha / 164 lines / net +32. No extra or
  missing change anywhere (full-file equality, not probes).
- §1 ledger block vs §2 canonical block: both 52 lines;
  exact line diff is the single head line only —
  `<pushed head, filled in at dispatch>` →
  `acb792abf7a683c12f85bda88d98048f481df59e`. Sole remaining
  placeholder is run id `<filled in at dispatch>` (the
  `k<7` in the text is not a placeholder). §1 is therefore
  a true verbatim copy with head filled, as claimed.
- P8 correctly excluded: its boundary-clause text
  ("Classify on artefacts…", k=0 sha clause) is absent from
  §2; P8 FIND still count=1 on the P1–P7 text, delta +6
  lines → 170 total, canonical block untouched — all as the
  draft header states. If main takes P8, the resulting file
  hashes (computed here, not in the draft) to sha256
  `f220dc047e0e7363a4494f2f65bd57b17f6bea5655863a4802114d55a0e07fea`
  (170 lines); whole-or-not remains main's recorded decision.
- Pins: head `acb792abf…df59e` and target
  `h2_spectral_bridge_full.lean` sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
  match repin §1/§2/§4.1 verbatim; target file on disk
  re-hashes to that value in-lane. Caps frozen inner 3600 /
  job 180 / per-module 1800; worst case 270 min + installs
  vs 180 cap, priced truncation, conjunctive acceptance
  (7× OAI EXIT:0, 7 sha OK, target EXIT:0, RSS, head)
  unchanged; shapes 0 green / 1,2,4 void / 3,5,6 negative;
  fields 8-unbanked + step 4 gated off shape 0; Jason flag
  retry/raise/OOM only. §3 summary and both RESULT lines
  (draft's own and §2's P7-updated one,
  `amendments_applied_pre_dispatch=4`) agree with the
  verified text.

## Caveats for main (not defects in the draft)

- Head freshness not verified here (no git in this lane):
  `acb792abf…` is the repin-time head. Per the draft's own
  pin note and repin §4.2, main re-checks remote head +
  dedupe + target sha in the dispatch turn; if head moved,
  re-fill §1's head line (only change) and do not dispatch
  under the stale head. §2's canonical block keeps the head
  placeholder, so applying §2 is head-independent.
- Sha sensitivity: §2's claimed sha assumes exactly one
  trailing newline at EOF (standard). Extracting §2 without
  the final newline hashes differently
  (`d1eb2609…`) at the same 164 lines — if main's applied
  file misses `fb9648f2…`, check EOF newline before
  re-deriving content.
- Applying §2 replaces the rule file wholesale; equivalent
  to P1–P7 patches (proven above), so main need not apply
  patches separately — but record P8 taken/not-taken in the
  ledger either way, since §1 cannot show it.

RESULT swarm117_q2_truncation_review verdict=PASS_exact amended_draft_sha=2b8e2d9c2ea7_lines327 source_sha=18f1a117ac97_lines132 P1_P7_find_count1_each_sequential patched_eq_section2_byte_identical amended_sha=fb9648f2ac5a_lines164_diff_plus55_minus23 section1_eq_canonical_except_head_filled_acb792abf run_id_sole_placeholder P8_excluded_delta_plus6_to170_p8_sha=f220dc047e0e target_sha_0b7fda05_rehashed_ok caps_frozen acceptance_unchanged jason_flag=retry_raise_OOM_only caveats=head_freshness_main_recheck,eof_newline_sha_sensitivity,record_P8_decision applied=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: the draft claims exactness (sha, line counts,
  FIND count=1) that a reviewer could rubber-stamp by
  reading; the failure mode it guards against — one drifted
  word voiding pre-registration — is invisible to eyeballing
  a 52-line blockquote. Rule: reviews of banked amended text
  re-derive by programmatic transform (parse FIND/REPLACE,
  assert counts, hash, full-file equality, ledger-vs-canonical
  line diff) and quote the recomputed hashes. Measure: zero
  PASS verdicts on rule text without a recomputed sha match.
- Trouble: §2's sha is EOF-newline-sensitive while line
  count is not, so a correct extraction can look like a
  content miss. Rule: amended-text drafts state the EOF
  convention next to the sha (or reviewers check it first).
  Measure: no STOP-and-re-derive triggered by newline alone.
- Guessed: nothing load-bearing. Not verified (out of lane
  scope): current remote head/dedupe/GHA state, ledger
  contents, P8 decision — all main's in the dispatch turn.
