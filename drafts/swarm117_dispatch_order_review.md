# swarm117 lane44 — review of main dispatch order A3-A1-A4-A2-A5-A6

Audit of `drafts/swarm117_main_dispatch_order.md` against
`drafts/swarm117_apply_ready_index.md` and the governing
repins/sequences (q1_t18_repin + q1_scratch_check, q2_repin +
q2_truncation_amended + q2_truncation_review, q3_repin,
t14_main_sequence + t14_wrapper_check, c19_pilot_spec +
c19_pilot_review + c19_pilot_fixes, delta_next). This sheet
only; no dispatch/Lean/GHA/git. Ceilings whole: H2 OPEN,
`delta_paid=0`, `closes=0`.

## Verdict: NOT main-ready as written — order sound, 3 blocking fixes

The sequence **A3 → A1 → A4 → A2 → A5 → A6** is correct and
collision-free as argued: A3 first (longest pole, truncation
rule head-filled `acb792a`, no commit), A1 same head (12
distinct `lean` targets, cheap-first order matches q3_repin
verbatim, inner600/timeout30/oai=false), A4 before A2
(shorter, gates delta; swap condition stated), A5 local
overlapping GHA wait, A6 last serial in delta_next
information order t15 > t17 > t16 (correctly overriding the
index's t15/t16/t17 listing). Caps, targets, shas
(`0b7fda05…`, `a1c6ecf8…`, `badac5ae…` 1,161,963 B/6,049 ln),
commit scopes (A4 two files, A2 scratch only, retired
77-scratch excluded), dedupe/ledger/banking rules all match
the governing sheets. But main must not execute it verbatim
until F1–F3 are folded in; F4–F6 are same-edit clarifications.

## Blocking fixes (exact)

**F1 — Staleness count wrong; A5 governing set incomplete.**
Sheet claims 30 sheets and "two post-index reviews touch
A-items". Measured this lane: **37** `drafts/swarm117_*.md`.
Worse, `swarm117_c19_pilot_fixes.md` landed *before* the
dispatch-order sheet, touches A5 directly, and is nowhere
cited. It already resolves the pilot-review holes the order
defers to main: concurrency is pre-registered **exactly 4
pilot / 2 extended** (not "main must number it at launch" —
delete that instruction, §staleness + Step 6), follow-on
lanes carry explicit `timeout 300`, persistent amber =
second consecutive amber = red after one extended round,
half-skew >1.5× downgrades green to amber, ceiling fields
`isoUsed=1 kerDimUpper=7` in header/RESULT. Fix: cite
c19_pilot_fixes as co-governing for A5 alongside pilot_spec,
fold A1–A5 amendments into Step 6, recount sheets at
execution (Action 1 already re-lists — keep, but the sheet's
own census must not understate by 7; post-sheet arrivals
moonshot2/coleman_fixed_review/poitou_corrected_check touch
no A-item, verified at RESULT level).

**F2 — A4 commit path missing `drafts/` prefix (×2).**
Collision table and Step 4 say commit wrapper +
`banked_t14_shard0/slot.log`; governing t14_main_sequence
§2 is `git add drafts/bddf_t14_verify_shard0.py
drafts/banked_t14_shard0/slot.log`. As written the scope
names a non-existent path — exactly the kind of literal a
commit-scope rule must get right. Fix both occurrences.

**F3 — A6 is sequenced but not executable; do not present as
dispatch-ready.** delta_next pins no literal slot for
t15/t16/t17: t15/t16 script named without path
(`bddf_plateau_actual_t15_t16.py`; on disk it is
`drafts/bddf_plateau_actual_t15_t16.py`), no `kind`, no args
syntax encoding B0=3e6/6e6, t17 script unnamed entirely
(presumably `drafts/bddf_plateau_actual_t17_t19.py` — verify,
do not assume), and "checkpoint hardening" has no diff spec,
author, or test in any governing sheet. Step 7's
"(checkpoint-hardening first … its own commit+push+dedupe)"
also leaves ambiguous whether hardening is one commit for
the shared t15/t16 script or repeated per slot. Fix: A6
needs a pin sheet (literal kind+target+args per slot,
hardening diff + self-test, single hardening commit scope)
before Step 7 can run; until then label A6
sequenced-not-ready in the order sheet. The serial-only
rule itself (args excluded from concurrency group) is
correct and must stay.

## Clarifications (same edit, non-blocking for A3/A1)

**F4 — A4 branch-B gate over-read.** Step 4: "branch B/C/D
stops the delta line … A6 does not auto-proceed." Branch B
is the pre-registered *expected* outcome (successful
calibration); t14_main_sequence's "STOP: dispatch nothing
further" is scoped to t14 fold/shards, and delta_next gates
A6 on the previous RESULT being read, not on branch A.
Main should state explicitly whether B blocks t15 or only
the t14 fold — as written, the likely outcome silently
stalls A6 pending a repricing that delta_next does not
require for t15's frozen B0.

**F5 — Banking commits move head; serialize them.** The
banking paragraph omits that banking itself commits+pushes
(t14 §5: banked log + STATUS/plan/README/OBLIGATIONS/
agents.md updates). A banking commit interleaved with
A4/A2 commit preparation risks scope contamination and
stale dispatched-head records. Add: banking commits are
separate, never bundled with A4/A2 scopes, and remote head
is re-verified after any banking push before the next
dispatch (Action 1/Step 4/5 checks cover dispatch-time;
make the banking side explicit).

**F6 — A1 head-pin wording overstated.** §1: "A1/A3 pins
name head `acb792a` literally." Only A3's truncation rule
is head-filled; q3_repin precondition 2 is "record pushed
head sha per dispatch" (targets manifest-pinned, head
recorded). A3-before-commits rationale stands on A3 alone;
A1-before-commits is convenience, not a pin requirement.
Reword so a future head move doesn't falsely void A1.

## What checked exact (no change)

A3: 1 slot lean/3600/180/oai=true, args/env empty, P1–P7
paste + P8 decision recorded, sha recheck — matches
q2_repin §5 + truncation review PASS_exact. A1: 12 targets
+ cheap-first order + caps verbatim vs q3_repin; stale
scratch exclusion correct. A2: cp+sed build, predicted
bytes/lines/sha, scratch-only commit, lean/1800/60,
one-enlarged-slot rule — matches q1 sheets. A4 (modulo F2):
extract-verbatim, 1 python slot 900/30, branch read before
A6. A5 internal order (R1-if-exclusive-first, else P1–P4
under contention, then R1/C1/C2 sequential-exclusive,
defer-if-no-exclusive) matches pilot_spec. Total load
18 GHA + 7 local, caps frozen, Jason flags (cap/B0/retry/
mass-queue) correctly not sequenced.

RESULT swarm117_dispatch_order_review verdict=not_main_ready_order_sound order=A3_A1_A4_A2_A5_A6_confirmed sheets_claimed=30 sheets_now=37 blocking=F1_c19_pilot_fixes_uncited_concurrency4_2_preregistered,F2_A4_path_missing_drafts_prefix_x2,F3_A6_unpinned_target_args_hardening clarifications=F4_branchB_gate_scope,F5_banking_commits_serialize,F6_A1_headpin_wording exact=A3_A1_A2_caps_targets_shas_scopes delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: the dispatch-order sheet was itself overtaken
  before landing (30 → 37 sheets) and missed a same-swarm
  fixes sheet that had already answered its open A5
  question — its own staleness warning understated the
  staleness. Rule: a sequencing sheet re-lists the swarm
  directory as its last act before writing RESULT, and any
  sheet whose name matches an A-item's stem (spec/review/
  fixes) is cited or explicitly excluded. Measure: zero
  order sheets citing a census older than their own mtime.
- Trouble: "apply-ready" in the index (A6) meant
  decision-ready, not dispatch-ready — no literal
  kind+target+args exists for any A6 slot. Rule: index
  readiness labels distinguish decision-ready from
  dispatch-ready (literal command present in governing
  sheet). Measure: zero sequenced steps whose governing
  sheet lacks a literal dispatch command.
- Guessed: t17 script identity from filename pattern
  (flagged verify-do-not-assume, not asserted). Not
  verified: current remote head/in-flight runs (no gh/git
  this lane), sheet-internal shas beyond cross-sheet
  agreement, moonshot2/coleman_fixed_review bodies beyond
  RESULT level.
