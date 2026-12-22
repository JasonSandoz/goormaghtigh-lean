# swarm116 — adversarial risk review of main apply order (steps 0–9)

2026-12-21 ~15:38 PST. Light read-only audit; this note is the only
write. No edits to targets, no git writes, no Lean, no GHA/dispatch,
no fetch/`gh` in-lane. Target:
`drafts/swarm116_main_apply_order.md` (15:38 PST). H2 OPEN,
closes=0, delta_paid=0. Nothing here applies/dispatches/banks.

## Verdict: DO NOT EXECUTE AS WRITTEN — 4 blockers, all cheap to fix

Re-verified this lane: HEAD = local tracking
`origin/Goormaghtigh.goormaghtigh_conjecture.R1.H2` =
`850d7101c2459149b9d47b394e498366632b617b`, 0 ahead / 0 behind
(local evidence only). Shas still match the order: C1 `fbc9321a…`
0 imports, Coleman `bea56a38…` 0 imports `rcases` :313, t8 gen
`5acbd8f1…` 11 `None` :150–164, t18 source `afa12638…` untracked,
`bddf_t14_shards.py` `9aac97cb…` modified, Q1 scratch + Q4 wrapper
ABSENT, bridge `0b7fda05…`, phi assembly `ad4cde04…`, workflow no
`repo_deps`. Tree dirty and *moving under parallel lanes*:
`git status --porcelain` count went 405 → 408 during this audit
(~minutes); HEAD itself did not move. Any count/path list quoted
from a sheet is stale on arrival — re-derive at execution time.

**B1. Step 5's Coleman fix is invalid (superseded 2 min before the
order was written).** Order step 5 picks option (a)
`cases Nat.le_or_lt … | inl h => exact c2.checked …`.
`drafts/swarm116_rcases_fix_spec.md` (15:36 PST, `prep_fix_a_invalid=1`)
proves `Nat.le_or_lt` is also non-core (absent from pinned Lean
v4.34.1 `Init/`), so (a) buys the same EXIT:1 it exists to avoid,
and fallback (b) `import Mathlib.Tactic.RCases` is unverified to
supply the lemma. Correct replacement (rcases spec §1, lines
313–315 only, not 313–316): `cases Nat.lt_or_ge (tailHorizon p V) m
with | inl h => exact c2.tail_beats m h | inr h => exact
c2.checked m hm h` — swapped argument *and* branch order, boundary
`m = H` routes to `checked`, 428 lines, 18273 → 18282 B. Do not
"tidy" the order back. The order merged U/Q sheets but missed this
same-swarm correction — the merge source set was incomplete.

**B2. Step 1 Q2 acceptance is unsatisfiable: "7× OAI EXIT:0".**
`.github/workflows/heavy-slot.yml:100` builds 6 modules
(`Cyclic/Cover Global Jets Cyclic/Local Jets/Valuation
Jets/Algebra Jets/Cast`); the 7th sha-checked file
`Cyclic/Local.lean` is never built standalone. A green Q2 run
emits 6× `OAI … EXIT:0` (in `oai.log`, which the order never
mentions) + 7 sha256 OK. As written, main must either reject a
green run (then re-dispatch = duplicate) or waive acceptance
ad hoc. Fix acceptance to 6 EXIT + 7 sha + `oai_rev` pin, bank
`oai.log` alongside `slot.log`. Same error in
`swarm116_dispatch_queue.md` Q2 — fix both or neither will be
trusted.

**B3. Step 7 paste range includes a markdown fence.**
Order: paste `swarm110_coleman_labels_draft.md:41–214`. Line 41 is
` ```python `; the block is :42–214 (closing fence :215). Literal
execution = Python syntax error in `gen_t8_promotion.py`, and the
"light re-check" then fails for a reason unrelated to labels.
Fix range to 42–214 and add a `python3 -m py_compile`-style
preflight (main-held) before commit E.

**B4. Steps 7–8 have no push/dedupe/head step before dispatch.**
Step 7 commits E, step 8 implements `emit_fused()` (note: a
refusal stub already exists, `gen_t8_promotion.py:543` — this is
replace-stub, not create) and dispatches fused + interface slots.
GHA checks the pushed ref, not the tree: without an explicit
commit G (fused emission + any interface byte change) + push +
record head H2 + re-run step-0 dedupe, step 8 either dispatches
stale bytes (labels still `None` on ref, fused file absent →
guard EXIT:2) or main improvises the missing step under time
pressure. Same gap, smaller: step 6 dispatches immediately after
pushing A–D with no `ls-remote` confirmation that H1 is the ref
head — dispatching against a not-yet-visible/old head runs Q1/Q4
targets that don't exist there (EXIT:2) and pollutes dedupe for
the retry.

## Per-step risks (beyond blockers)

0. **Preflight/dedupe is underspecified where it matters.**
   `gh run list` does not expose workflow_dispatch inputs, so
   kind+target dedupe cannot be done from the list alone — main
   needs a dispatch ledger (run id → kind/target/head/caps) or
   per-run inspection, plus explicit `--limit`/status/workflow
   filters (default list window can hide a queued same-target
   run). Concurrency group is kind+target with
   `cancel-in-progress: false`: a dedupe miss does not cancel,
   it *queues a sequential duplicate* at its own dispatch head.
   `slot.log` binds kind/target/args/head but NOT inner timeout,
   job minutes, or oai — banked logs alone cannot prove cap
   compliance; record dispatch inputs next to each log.
   "STOP/re-pin shas if head moved" names no owner or sha set.
1. **13 parallel dispatches (Q2 + phi 12): "cheap-first" is
   fiction if all fire at once** — assembly can run/fail before
   common/rows bank, losing the attribution the order claims.
   Either dispatch in waves (common+rows, bank, then assembly)
   or record that order is dispatch-order only. Banking 13
   same-named `heavy-slot-log` artifacts same-turn is the
   mislabelling bottleneck: bind run id → target before download.
   Head-binding claim ("dispatch before commits keeps
   `850d7101…`") relies on `actions/checkout@v4` defaulting to
   the dispatch sha — plausible but unstated/unverified in the
   order; acceptance must check `slot.log` head explicitly, and
   if head = H1 instead, Q2/phi file shas are unchanged so the
   run is still valid — say so in advance, don't improvise.
2. **C1 commit A:** sound (sibling C2 EXIT:0 with same import),
   but order step 6 says job minutes "unpinned in source" —
   stale: `swarm116_c1_import_fix_spec.md` pins inner900 /
   timeout_minutes=60. Use 900/60, and keep its sanity envelope
   (wall ~1 s, RSS ~1.7 GB; fast EXIT:0 at ~492 MB = wrong
   head/target, reject) — the order drops the reject half.
3. **Q1 commit B:** scratch name
   `cond2_enlarged_t18_axioms_scratch.lean` differs from retired
   Q6 `cond2_enlarged_axioms_scratch.lean` (tracked, present) by
   one infix — a dispatch typo runs the retired 77-layer and
   kind+target dedupe will not catch the semantic duplicate.
   Echo target + expected 81 prints in the dispatch record.
   Harness grep shows 85 `print axioms` hits vs 81 in the block
   (prose/mutations) — verbatim extraction must be by section,
   with count=81 + name-set equality as the gate, not eyeball.
   Commit B adds ~2.3 MB (1.15 MB source + scratch copy);
   provenance-strong is fine, but say the size is intended.
4. **Q4 commit C:** exact paths are right; hazards are wildcard
   slips (`banked_t14_shard*/` = 32 dirs, only shard0 wanted;
   7.8 MB log) and the other 5–6 modified tracked files in the
   dirty tree. Order omits re-checking Q4's pushed imports
   (`bddf_plateau.py`, `bddf_prime_witness.py`,
   `t14_selmer_fast_v3.json`) at H1 — they were verified at
   `850d7101…` in queue-preconditions, not at the dispatch head.
5. **Coleman commit D:** beyond B1, "grep-update every
   `bea56a38…` quote" + open-ended path list ("each quote-bearing
   file main touches") breaks the order's own exact-path rule.
   The 6 quote files are all untracked swarm116 notes; rewriting
   historical quotes destroys provenance. Update only forward
   dispatch-facing quotes, name the files in commit D, leave
   audit sheets as written (they pin the pre-fix sha on purpose).
6. **Push A–D once, dispatch C1/Q1/Q4:** one bad commit (cf. B1)
   poisons the batch; no rollback/bisect note. Job-cap arithmetic
   unchecked: `timeout_minutes` covers installs + OAI + inner, so
   Q1 1800/60 and phi 600/30 can be job-killed before the inner
   cap is reached, leaving a truncated `slot.log` with no EXIT
   line — acceptance/retry rules for that shape (Jason? same-shape
   retry?) are unstated. Q2 3600/180 + up to 6×1800 OAI builds
   has the same shape. Price install overhead into job minutes
   explicitly or record the truncation rule before dispatch.
7. **t8 labels commit E:** beyond B3, `labels_missing=0` is
   presence-only — empty/truncated strings flip it; the L1
   coordinate pre-edit must be checked against every other label
   referencing D0's centre, not just L1. `OBLIGATIONS.md` is a
   shared file under parallel lanes (conflict/stale-base risk);
   "rKnown/adoption files as created" is an open path list.
8. **Coleman sequence:** beyond B4, if standalone-copy is the
   build mechanism, fused copy and interface file can drift —
   interface EXIT:0 then binds different bytes than the fused
   slot consumed; require a sha-equality (or recorded diff)
   between copy and interface at dispatch. Caps still unpinned
   (600/30 precedent) — pin before, not at, dispatch. No CAS
   re-export + label text changes = fused emission may embed
   stale row semantics; the FORBIDDEN-scan scope pin must say
   which export artefacts are inputs at which shas.
9. **Fold commit F:** "banked logs + md updates + these swarm116
   notes" is not path-scoped — 60+ untracked swarm116 notes and
   counting, including superseded ones (the order itself, B1's
   source sheets). Sweeping them canonises stale instructions
   for the next swarm. Enumerate F's paths at fold time, mark
   superseded sheets, and quote state counts
   (specced/applied/committed-unrun/run-unbanked/banked) from a
   ledger, not from memory of 18 dispatches (13 + 3 + 2).

## Head movement / dedupe — summary

- Head has not moved (`850d7101…`, 0/0 local) but the tree moves
  continuously (405 → 408 porcelain entries in minutes); every
  sheet's dirty-tree census is already stale. Re-derive, don't
  quote.
- Push race: any other push between step 0 fetch and step 6 push
  makes A–D non-fast-forward; rebase changes H1 and re-owes
  dedupe + quote-file conflict checks (OBLIGATIONS, STATUS,
  swarm116 notes are the collision surface). Order has no
  rebase/re-verify branch.
- Dedupe map itself (phi U4=Q3 once-12, Coleman U2=Q5 held,
  t8 U3=Q5 gate, Q6 retired, assembly Q2≠step-4, BDDF verifier≠
  producers, C1 distinct) is correct as far as it goes. Missing
  pairs: Q1 scratch vs plain t18 source; Q1 vs Q6 near-identical
  names; BDDF wrapper vs `bddf_t14_shards.py` as target
  (distinct concurrency groups — producer re-run would not
  serialise); Coleman interface vs fused standalone copy;
  assembly step-4 queued behind Q2 at a newer head (same
  kind+target serialises, attribution still lost if dispatched
  before Q2 banks).
- Jason flags are understated: besides cap raises / contested
  t18 promotion / prec-guard, add job-minute arithmetic fixes
  (step 6), any same-shape retry after job-kill truncation, and
  the `repo_deps` workflow commit if main wants step-4 venue
  unblocked in the same push train.

## Minimal amendments before main executes

1. Step 5 → rcases-spec replacement (`Nat.lt_or_ge`, swapped
   branches, 18282 B); delete option (b) or mark unverified.
2. Step 1 Q2 acceptance → 6× OAI EXIT:0 + 7 sha OK in `oai.log`,
   bank both logs; check `slot.log` head explicitly.
3. Step 6 C1 → inner900/job60 (pinned in source) + RSS/wall
   reject envelope.
4. Step 7 paste range → :42–214 + py_compile preflight.
5. Insert step 7.5/8.0: commit G + push + `ls-remote` head
   confirm + dedupe re-run before any step-8 dispatch; same
   head-confirm after step-6 push.
6. Step 0 → dispatch ledger (run id, kind, target, head, caps,
   inputs) as the dedupe instrument; `gh run list` alone is
   insufficient evidence.
7. Enumerate commit D/F paths exactly; forward-quotes only for
   sha updates; mark superseded swarm116 sheets at fold.

RESULT swarm116_apply_order_risks head=850d7101_local_tracking_equal_0_0 verdict=do_not_execute_as_written blockers=4 B1_step5_Nat.le_or_lt_noncore_use_Nat.lt_or_ge_swapped B2_Q2_accept_7xOAI_impossible_workflow_builds6 B3_step7_paste_41_214_includes_fence_use_42_214 B4_steps7_8_no_push_dedupe_head_before_dispatch dedupe_map=correct_but_5_pairs_missing head_moved=0 tree_moving_405_to_408_porcelain jason_flags_understated=job_cap_arithmetic_truncation_retry_repo_deps edits=0 git_writes=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: the apply order merged U+Q sheets written minutes
  apart and still missed a same-swarm correction
  (`swarm116_rcases_fix_spec.md`, 2 min older) that invalidates
  its step 5, plus a pinned cap (C1 900/60) it called unpinned.
  Rule: a merged order lists its source set with timestamps and
  greps the swarm dir for `invalid|supersed|correction` RESULT
  lines before issuing; any sheet newer than the oldest source
  is either merged or named as excluded. Measure: zero merged
  orders contradicted by a same-swarm sheet at issue time.
- Trouble: acceptance criteria were copied from prose ("7-module
  closure") instead of the workflow that emits them (6 builds).
  Rule: every acceptance count in a dispatch order cites the
  emitting line (`heavy-slot.yml:100`) and the log file it lands
  in (`oai.log` vs `slot.log`). Measure: green runs rejected on
  acceptance arithmetic = 0.
- Guessed: `actions/checkout@v4` dispatch-sha pinning and
  `gh run list` input visibility (both main-verifiable at step
  0, neither run in-lane); rcases-spec core-source reading taken
  as stated. Measured: HEAD/tracking equality twice, per-file
  shas, import/None/rcases anchors, workflow loop + concurrency
  lines, paste-range fence lines, quote-file set, porcelain
  count drift 405 → 408.
