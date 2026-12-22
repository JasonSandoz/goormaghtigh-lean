# swarm116 — FINAL pre-dispatch checklist Q2/Q3/Q1/Q4

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch in this lane. H2 OPEN, closes=0,
delta_paid=0. Sources: `swarm116_dispatch_queue.md`,
`swarm116_main_apply_final_card.md`, `swarm116_oai_rule_amendments.md`
(P1–P8), `swarm116_oai_amendments_review.md` (PASS),
`swarm116_oai_truncation_rule.md`, `swarm116_phi_t10_verify.md`.
Execute in the order below; any STOP halts that Q item only unless
stated. Nothing here authorises a cap raise or same-shape retry.

## 0. Universal gate (main, before ANY dispatch)

- [ ] Heads: local HEAD and local upstream both
  `850d7101c2459149b9d47b394e498366632b617b` on branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` (verified this lane;
  remote NOT re-fetched this lane). Main: fetch + `ls-remote` first;
  expect `850d7101…` for Q2/Q3 — if moved, STOP and re-pin every
  quoted sha/head before dispatching. Q1/Q4 dispatch only at the new
  pushed head H1 after their commits (confirm `ls-remote`=H1;
  non-fast-forward = STOP, rebase, re-owe dedupe/head checks).
- [ ] Ref always `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`
  (GHA checks the pushed ref, not the working tree; wrong-ref runs
  are vacuous). Record pushed head per dispatch in the ledger.
- [ ] Dedupe (main-held; NOT run this lane — no GHA): seed ledger by
  per-run inspection (`gh run list --workflow heavy-slot.yml
  --limit 50`; residual: an older queued run can be missed) with
  run id, kind, target, head, caps, ALL inputs incl. oai/args/env.
  Running/queued same kind+target = wait, never re-dispatch
  (concurrency group excludes args/repo_deps). Re-run dedupe after
  the Q1/Q4 push to H1, before dispatching them.
- [ ] Caps frozen exactly as sheeted per Q below (inner s / job min).
  Any raise, or same-shape retry after OOM/timeout/truncation, is a
  Jason decision — never silent. Job cap covers installs+OAI+inner;
  truncated `slot.log`/no `EXIT:` = job-killed, not a verdict.
- [ ] Bank every `slot.log` (plus `oai.log` when oai=true) verbatim
  same turn, failures too, inputs recorded beside the log.
  kind=lean emits no RESULT: acceptance = EXIT+RSS+head+target.
- [ ] Dedupe map (do-not-double-dispatch): Q6 enlarged-77 RETIRED
  (Q1 81-file is the one canonical enlarged slot — never both);
  Q3 = 12 targets, not assembly-only (assembly green alone banks
  1/12); Q4 = exactly one verifier dispatch, never re-dispatch the
  32/32 banked producer shards, shards 1..31 only after branch A;
  Q2 ≠ assembly step 4 (same kind+target; step 4 gated on Q2 green
  fold + kill-olean venue, never stacked silently); Q5 Coleman
  interface HOLD (labels 11×`None`) — no Coleman dispatch in this
  batch. Next batch = Q2/Q3/Q1/Q4 targets only.

## 1. Q2 — assembly 8-field bridge gate (dispatch first, ∥ Q3)

State: dispatch-ready at `850d7101…`, no commit owed, modulo §0
remote-head + dedupe. Verified this lane:
`h2_spectral_bridge_full.lean` sha256
`0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
(matches sheeted `0b7fda05…98e25a`); committed workflow inputs are
exactly kind/target/args/env/inner_timeout_seconds/timeout_minutes/
oai — `repo_deps` count in workflow = 0 (no such input today).

- [ ] OAI amendments BEFORE dispatch (main applies to
  `drafts/swarm116_oai_truncation_rule.md`): P1–P7 in order, each
  FIND exactly once at its step (0 or ≥2 = STOP, file moved);
  P8 whole or not at all. Expected diff P1–P7 +55/−23 lines
  (132→164); with P8 +61/−23 (132→170). Review verdict PASS.
  Amendments pin: ref + args/env empty + `repo_deps` ABSENT
  (piggyback = different dispatch, needs its own pre-dispatch
  pricing of +1800 s worst case — do not dispatch it under this
  rule); shape 6 clean non-timeout failure (target `EXIT:1`, OAI
  module error, sha mismatch, install/guard failure, OOM
  `EXIT:137`) = negative-only, plain-error changed-head re-dispatch
  is main's, OOM same-shape retry is Jason's; module-1800 124 lives
  in step log/conclusion only, not `oai.log`; plain `timeout` (no
  `-k`) TERM-overrun converts shape 3→2 / 5→4 (void, no
  reclassification); record run id, attempt, run+step conclusions
  every shape. Caps/acceptance unchanged by amendments.
- [ ] Pre-register the amended canonical rule verbatim in the ledger
  BEFORE dispatch (fill head/run-id only): worst case installs +
  7×1800 s OAI (210 min) + 3600 s inner = 270 min + installs vs
  180-min job cap — truncation priced/accepted, acceptance
  unchanged, no post-run reclassification.
- [ ] Dispatch: kind=lean, target `h2_spectral_bridge_full.lean`,
  inner 3600 / job 180, oai=true, args/env empty, no repo_deps,
  head `850d7101…`. Re-check target sha = above; STOP otherwise.
- [ ] Accept conjunctively ONLY: target `EXIT:0` + 7×
  `OAI … EXIT:0` + 7 sha OK + oai_rev pin + RSS + head in
  `slot.log` (head=H1 still valid — record, don't re-dispatch);
  bank BOTH logs; fields=8 recorded against that log. The queue's
  7× line is CORRECT (7 modules incl. Cyclic/Local) — do not edit
  or mark superseded; 6× claims elsewhere are refuted.
- [ ] Outcome shapes: 0 green banks 8 fields; 1 kill-in-installs,
  2 kill-in-OAI (k<7 is a floor), 4 kill-in-target = VOID, quote
  nothing as bridge evidence (shape 4 complete `oai.log` =
  OAI-pin evidence only), fields stay unbanked, step 4 gated;
  3 module-1800 clean 124, 5 inner `EXIT:124`+RSS, 6 clean
  error/OOM = priced negatives. No same-shape re-dispatch after
  1/2/4; no cap raise (180→~300, inner >3600, per-module >1800)
  without Jason. Jason flag to dispatch: none.

## 2. Q3 — phi t10 split, 12 targets (∥ Q2)

State: dispatch-ready at `850d7101…`, no commit owed, modulo §0.
Manifest 12/12 OK, banked 0/12 (repo evidence); assembly sha
`ad4cde04…d3ec1`.

- [ ] Dispatch set = all 12 under `drafts/phi_t10_split/`
  (common, row0–row9, assembly), cheap-first: common, row2, row3,
  row6, row9, row0, row1, row7, row8, row5, row4 (memory-risk),
  assembly last; waves or record order is dispatch-only. One
  dispatch per target; NEVER the un-split shape (EXIT:-9 OOM
  precedent). Assembly-only ONLY if main first folds external
  greens for common+row0–row9 (run id, EXIT, RSS, head, file sha =
  manifest sha) — else 12/12.
- [ ] Caps each: kind=lean, inner 600 / job 30, oai=false.
  Jason flag: inner >600.
- [ ] Bind run id→target in ledger BEFORE downloading 13 same-named
  artefacts (12 phi + Q2). Accept per target: `EXIT:0` + RSS +
  head = pushed head carrying the manifest sha; quote progress as
  n/12 only. Ceiling: t10 φ finite layer; δ_class/GRH unmoved.
  12/12 green then owes axioms scratch + mutations M1–M6.

## 3. Q1 — t18 81-theorem enlarged bridge + axioms (build+commit, then dispatch at H1)

State: NOT dispatch-ready. Verified this lane: scratch
`drafts/cond2_enlarged_t18_axioms_scratch.lean` ABSENT; source
`drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` sha256
`afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`
(matches sheeted `afa12638…d7e`).

- [ ] Build (main): copy source (STOP on sha mismatch) to scratch
  target, append the 81-line `#print axioms` block from
  `swarm112_axioms_harness.md` verbatim. Gate: print count=81,
  diff = added lines only, name-set equality both directions
  (harness grep 85 incl. prose ≠ gate). Echo the exact scratch
  name in the ledger — retired Q6 name differs by one infix.
  One enlarged slot total: never also dispatch Q6
  `cond2_enlarged_axioms_scratch.lean` or the plain 81-file.
- [ ] Commit B exact paths only (scratch + source + harness per
  final card; +~2.3 MB intended), path-scoped, never `git add -A`
  (tree carries many untracked notes/shard dirs). Push with Q4's
  commit C → head H1; §0 head/dedupe re-checks at H1.
- [ ] Dispatch at H1: kind=lean, target scratch, inner 1800 /
  job 60, oai=false. Accept: `EXIT:0` + exactly 81 axiom reports,
  name-set equal, every axiom ∈ {propext, Classical.choice,
  Quot.sound}; any `sorryAx`/`Lean.ofReduceBool` = hard FAIL, no
  promotion/hand patch; predicted 63 none / 18 propext, deviations
  named per theorem; 10 parser mutations all REJECTED before
  quoting. Ceiling: `im_eq_pi2Gamma_enlarged`, GRH=1, Stage-1,
  q_computed=0 — never bare "t18 cond2=1". Jason flag: contested
  promotion over the landed bridge, cap raise, or OOM retry
  (else split, caps frozen).

## 4. Q4 — BDDF t14 verifier shard0 (create+commit, then exactly one dispatch at H1)

State: NOT dispatch-ready. Verified this lane: wrapper
`drafts/bddf_t14_verify_shard0.py` ABSENT; patched
`drafts/bddf_t14_shards.py` sha256
`9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701`
(matches sheeted `9aac97cb…4701`, currently modified in tree —
dispatching at `850d7101…` would silently run unpatched code);
`drafts/banked_t14_shard0/slot.log` present (paired=14165,
EXIT:0 per queue).

- [ ] Create wrapper verbatim from spec (16 lines, 544 B, sha256
  `a1c6ecf8…962e`; hash-check before commit). Commit C exact paths
  only: `drafts/bddf_t14_verify_shard0.py`,
  `drafts/bddf_t14_shards.py`, `drafts/banked_t14_shard0/slot.log`
  — NOT the other 31 shard dirs, no wildcards. Preconditions on
  ref at H1: wrapper, patched shards file, its imports,
  `drafts/t14_selmer_fast_v3.json`, shard0 slot.log; re-check
  pushed imports at H1 before dispatch.
- [ ] Dispatch exactly once at H1: kind=python, target wrapper,
  inner 900 / job 30, oai=false, args/env empty. Bank log to
  `drafts/banked_t14_verify_shard0/slot.log`.
- [ ] Read branch in precedence D-common, C, A, B: A = `EXIT:0`
  pass=1 verified=14165 rejected=0 → only then price shards
  1..31 (distinct wrappers, predicted ≤720 s each); B =
  `EXIT:124` with PROGRESS, r=u=0 (expected) → STOP, reprice, no
  cap raise; C = any rejected/unverified >0 → STOP, diagnose;
  D = common-gate failure / no PROGRESS → void, fix, main decides
  on a fresh single dispatch. No branch moves
  delta_paid/poitou_owed/grh. Jason flag: cap >900, B0 >5e6,
  re-shard.

## 5. After the batch

- [ ] Fold from the ledger (not memory): counts
  specced/applied/committed-unrun/run-unbanked/banked; banked
  slot.logs (+oai.log) enumerated exact paths; gated next steps
  only — assembly step 4 (Q2 green + venue), BDDF shards 1..31
  (Q4 branch A), phi axioms/M1–M6 (12/12). Jason decisions owed:
  only cap raises / same-shape retries / contested t18 promotion /
  repo_deps workflow commit, if proposed; none owed to dispatch
  Q2/Q3 as sheeted or Q1/Q4 once built+committed at H1.

RESULT swarm116_final_dispatch_checklist order=Q2_Q3_parallel_at_850d7101_no_commit,Q1_Q4_build_commit_then_H1 universal=fetch_lsremote_dedupe_ledger_ref_pinned_caps_frozen Q2=lean_bridge8_3600_180_oai_true_args_env_empty_repo_deps_absent_OAI_amendments_P1_P7_P8_optional_accept_7OAI_7sha_targetEXIT0_shapes0to6 Q3=phi12_600_30_each_oai_false_cheap_first_banked_n_of_12 Q1=t18_81_1800_60_oai_false_scratch_absent_source_afa12638 Q4=bddf_verify_shard0_900_30_oai_false_exactly_one_wrapper_absent_patched_9aac97cb dedupe=Q6_retired_Q5_hold_step4_gated_producers_spent heads=local_850d7101_upstream_same_remote_unverified_this_lane jason_flags=cap_raises_same_shape_retries_contested_promotion_only edits=0 git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: Q2/Q3 are dispatchable at the current head while
  Q1/Q4 need commits that move the head to H1, so a single
  "dispatch Q1–Q4" instruction silently mixes two heads and Q4 at
  today's head would run unpatched `bddf_t14_shards.py`. Rule:
  checklist orders by head cohort (no-commit cohort first, then
  build/commit cohort at H1) and states the head beside every
  dispatch. Measure: every ledger row's head matches its cohort
  (Q2/Q3 `850d7101…` or recorded H1, Q1/Q4 H1), zero Q4 dispatches
  pre-commit.
- Trouble: the OAI amendments (P1–P7/P8) live in a different note
  from the truncation rule and the queue, so Q2 could dispatch
  under the unamended rule (repo_deps ambiguity, no shape 6).
  Rule: final checklist inlines the amendment gate as a Q2
  pre-dispatch checkbox with expected diff stats, before the
  dispatch checkbox. Measure: ledger Q2 row contains amended rule
  verbatim; applied diff = +55/−23 (or +61/−23 with P8).
- Guessed: nothing load-bearing; shas/absences/heads verified
  in-lane, caps/acceptance traced to queue + final card. Not
  verified: remote head, GHA run/dedupe state (no GHA this lane),
  wrapper/scratch contents (absent — main builds verbatim).
