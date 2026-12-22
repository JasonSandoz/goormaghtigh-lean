# swarm117 lane5 — Q2 assembly 8-field bridge re-pin at acb792a

2026-12-21 16:43 PST. Read-only re-pin; this note is the only write.
NO dispatch/Lean/git writes in this lane (`gh run list` + branch read
only). H2 OPEN, closes=0, delta_paid=0. Supersedes the head pin in
`drafts/swarm116_final_dispatch_checklist.md` §1 / dispatch-queue Q2
(was `850d710`); caps, inputs and acceptance are unchanged.

## Verdict

Q2 is dispatch-ready at the new head, modulo the two main-held
pre-dispatch items in §4 (amended truncation-rule pre-registration +
fresh head/dedupe re-check in the dispatch turn). No commit is owed
for Q2: target, local imports and workflow are byte-identical at
`850d710` and `acb792a`, so the checkpoint commit did not move any
Q2 input — only the head recorded in `slot.log` changes.

## 1. Head re-pin (verified this lane)

- Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
- Local HEAD = local upstream =
  `acb792abf7a683c12f85bda88d98048f481df59e`
  ("Checkpoint H2 moonshot and orbit work"), 0 ahead / 0 behind.
- Remote branch head (read via `gh api …/branches/…`) = same
  `acb792abf7a683c12f85bda88d98048f481df59e`. So a dispatch on the
  ref now checks out `acb792a`, not `850d7101…`; any sheet still
  quoting `850d7101…` as the expected `slot.log` head for Q2 is
  stale — expect `acb792a…` (or a later recorded head if main
  commits first; that stays valid provided the target sha below is
  unchanged, record it, don't re-dispatch).

## 2. Target + imports + workflow: unchanged 850d710 → acb792a

Working-tree sha256 = HEAD-blob sha256 = `850d710`-blob sha256 for
every row; `git diff --name-only 850d710..acb792a` over these paths
is empty; none is dirty in the tree.

| File | sha256 (all three) |
|---|---|
| `h2_spectral_bridge_full.lean` (target, 3434 ln, 137403 B) | `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a` |
| `h2_t20_t21_finite.lean` (import :16) | `15395e74dc4212d8467c4bedd9ad9e2996cafb0ba56fc0bfa8f1ad4e6379dd17` |
| `h2_t20_t21_finite.olean` (tracked) | `1a689fd47101cd86b193aa83e8b94bd8a4bfb843dc37c6b12b7927ba0576c3e3` |
| `h2_t22_y4096_ext.lean` (import :17) | `261ab2baff8586ff6cfed02c58b5b51e8fefdb175da849882d5374006449b4d8` |
| `h2_t22_y4096_ext.olean` (tracked) | `caec2c0b007b1d76d0de6d3f875545bf33b3edf7215e9ad5eca8100ebbd02d87` |
| `.github/workflows/heavy-slot.yml` (183 ln) | `86bad47dbe03f732951af82d17ad724b64abf078e8861f8d8bd19325b5502cea` |

- Target sha = sheeted `0b7fda05…98e25a` ✓ (STOP otherwise at
  dispatch). `structure BridgeInputs` :3103, 8 fields: `hg`,
  `closed_small_assembly`, `pronic_large_t`, `closed_mod4`,
  `closed_small_t`, `curve_A`, `curve_B`, `curve_B_small`.
- OAI imports :1–2 (`Cyclic.Global`, `Cyclic.Local`) + :14
  (`Jets.Cast`) are why `oai=true` is required; the workflow builds
  the 7-module closure (Cyclic/Cover, Cyclic/Global, Jets,
  Cyclic/Local, Jets/Valuation, Jets/Algebra, Jets/Cast), each
  `timeout 1800`, echoing `OAI <m> EXIT:0`, after a 7-line
  `sha256sum -c`, pin `oai_rev:
  d8a83e95f2784780115951f4e26343f0de305676`.
- Workflow inputs are exactly seven — `kind`, `target`, `args`,
  `env`, `inner_timeout_seconds`, `timeout_minutes`, `oai`.
  `repo_deps` count in the workflow = 0: there is still no such
  input at `acb792a`, so the optional kill-olean piggyback is NOT
  available; do not pass `-f repo_deps=…` (different dispatch,
  needs its own venue workflow commit + pricing).

## 3. Dedupe (read-only, this lane, 2026-12-21 16:41–16:43 PST)

`gh run list --workflow heavy-slot.yml --limit 50`:

- 50/50 `completed` (45 success, 5 failure), **0 queued/running** —
  so no same kind+target run is in flight in the last 50, and the
  concurrency group `heavy-slot-lean-h2_spectral_bridge_full.lean`
  is free.
- **0 runs at head `acb792a…`**; newest run is 50900521298
  (2026-12-21T21:13:47Z, head `850d7101…`, completed success — the
  t17 diag slot, not Q2). Oldest in window: 50894155968
  (20:40:22Z).
- No banked bridge log in repo: grep for
  `target: h2_spectral_bridge_full.lean` under `drafts/` = 0 hits,
  no `drafts/banked_*bridge*` — Q2 has never banked; steps 6+7
  remain applied-unchecked, this one check covers both.
- Caveat: `gh run list` does not expose dispatch inputs/target, so
  target-specific dedupe rests on (no in-flight run at all in
  window) + (no run at `acb792a`) + (no banked log). Residual: a
  queued run older than the 50-window would be missed. Main re-runs
  the same list immediately before dispatching (§4); any
  queued/running lean+bridge run appearing there = wait, never
  re-dispatch. Assembly step 4 is the same kind+target and stays
  gated on Q2 green + kill-olean venue — never stacked.

## 4. Still owed by main before dispatch (unchanged by re-pin)

1. OAI truncation-rule amendments: `drafts/swarm116_oai_truncation_rule.md`
   at `acb792a` is still the unamended 132-line version (sha256
   `18f1a117ac975b4423e5f4f99e60b6ab69d75dfc09d42b179be24da64442f87b`;
   it entered the tree in the checkpoint commit, amendments
   P1–P7/P8 from `drafts/swarm116_oai_rule_amendments.md` not yet
   applied). Per final checklist §1: apply P1–P7 in order (each
   FIND exactly once, expected +55/−23 → 164 ln; P8 whole-or-not,
   +61/−23 → 170 ln), then pre-register the amended canonical rule
   verbatim in the dispatch ledger BEFORE dispatch, with
   head=`acb792abf7a683c12f85bda88d98048f481df59e` filled in (run id
   filled after): worst case installs + 7×1800 s OAI (210 min) +
   3600 s inner = 270 min + installs vs 180-min job cap —
   truncation priced/accepted, acceptance unchanged, no post-run
   reclassification.
2. Fresh head + dedupe re-check in the dispatch turn (remote head
   still `acb792a…` or record the newer head; target sha re-check
   `0b7fda05…98e25a`, STOP otherwise; §3 list re-run).
3. Caps frozen: inner 3600 / job 180. Any raise (job >180, inner
   >3600, per-module >1800) or same-shape retry after
   OOM/timeout/truncation = Jason decision. No Jason flag is owed
   to dispatch Q2 as sheeted.

## 5. Exact dispatch command (main runs this; not run here)

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean \
  -f target=h2_spectral_bridge_full.lean \
  -f args= -f env= \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180 \
  -f oai=true
```

Record run id + attempt + head (`acb792a…` expected) in the ledger
immediately; bind run id → Q2 before downloading same-named
`heavy-slot-log` artefacts from any parallel batch.

## 6. Acceptance (conjunctive, unchanged)

Bank BOTH logs verbatim same turn (failures too) as
`drafts/banked_20261221_bridge_<runid>.log` + oai sibling, inputs
recorded beside them. Green requires ALL of:

- `slot.log`: `kind: lean`, `target: h2_spectral_bridge_full.lean`,
  `head: acb792abf7a683c12f85bda88d98048f481df59e` (or the recorded
  dispatch head), target `EXIT:0`, elapsed + peak RSS present
  (kind=lean emits no RESULT — EXIT+RSS+head+target is the verdict).
- `oai.log`: 7× `OAI <m> EXIT:0` (incl. `Cyclic/Local` standalone —
  the 7× line is correct, 6× claims elsewhere are refuted), 7
  sha256 `OK`, `oai_rev: d8a83e95f2784780115951f4e26343f0de305676`.
- fields=8 recorded against that log, covering steps 6+7 both.

Outcome shapes (amended rule): 0 green banks the 8 fields; 1
kill-in-installs, 2 kill-in-OAI (k<7 is a floor), 4 kill-in-target
(truncated `slot.log`, no `EXIT:`) = VOID, quote nothing as bridge
evidence (shape 4 complete `oai.log` = OAI-pin evidence only),
fields stay unbanked, step 4 gated, no same-shape re-dispatch; 3
module-1800 clean 124, 5 inner `EXIT:124`+RSS, 6 clean error/OOM
(`EXIT:1`/`EXIT:137`, sha mismatch, install/guard failure) = priced
negatives. Record run+step conclusions every shape. Ceiling: this
banks the 8-field bridge statement only — the 8 `BridgeInputs`
fields remain hypotheses owed elsewhere; H2 stays open.

RESULT swarm117_q2_repin head=acb792abf7a683c12f85bda88d98048f481df59e_remote_equal_upstream_0_0 was=850d710 target=h2_spectral_bridge_full.lean_sha_0b7fda05_wt_eq_head_eq_850 imports_t20_t22_lean_olean_unchanged workflow_sha_86bad47d_inputs7_repo_deps_absent fields=8 dedupe=gh50_all_completed_0_inflight_0_at_acb792a_newest_50900521298_at_850d710_banked_bridge_logs_0 dispatch=lean_3600_180_oai_true_args_env_empty_ref_R1.H2 owed_main=amended_truncation_rule_P1P7_preregister_head_acb792a,fresh_head_dedupe_sha_recheck acceptance=target_EXIT0_7xOAI_EXIT0_7sha_oai_rev_RSS_head_bank_both_logs jason_flag=cap_raise_or_same_shape_retry_only dispatched=0 lean_run=0 git_write=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: the checkpoint commit `acb792a` moved the head past every
  sheet pinning Q2's expected `slot.log` head at `850d7101…`, while
  changing none of Q2's actual inputs — a main following the old
  sheet literally would either STOP unnecessarily or, worse, quote
  the wrong expected head when banking. Rule: re-pin notes state
  both halves separately — head moved (new expected value) vs
  inputs byte-identical (sha table wt=HEAD=old-head) — so "STOP if
  moved" gates fire only on input movement. Measure: zero Q2
  dispatches/bankings quoting `850d7101…` as expected head after
  this note; ledger Q2 row head = `acb792a…` (or recorded later
  head with target sha re-verified).
- Trouble: `gh run list` cannot prove target-level dedupe (inputs
  not exposed), so a bare "dedupe clean" claim would overstate the
  evidence. Rule: dedupe sections name the three legs actually
  checked (in-flight count, runs at new head, banked-log grep) plus
  the residual window caveat, and main re-runs the list in the
  dispatch turn. Measure: every dispatch note's dedupe claim is
  reproducible from its stated legs; zero same kind+target
  double-dispatches.
- Guessed: nothing load-bearing; heads/shas/run counts measured
  in-lane, caps/acceptance/shapes traced to final checklist §1 +
  queue Q2. Not verified: anything after 16:43 PST (head/dedupe
  can move — §4 re-check), ledger state (main-held), run outcome
  (not dispatched).
