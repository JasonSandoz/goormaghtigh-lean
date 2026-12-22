# swarm117 lane35 — main dispatch order for apply-ready A1–A6

Per `drafts/swarm117_apply_ready_index.md` (snapshot HEAD
`acb792a`, 21 sheets). This sheet only; no dispatch/Lean/GHA/git
run here. Ceilings whole: H2 OPEN, `delta_paid=0`, `closes=0`;
executing this order closes nothing by itself. Governing sheets
per item are as indexed; this sheet sequences them, it does not
override their caps, commands, or acceptance rules.

**Staleness warning (measured this lane):** `ls drafts/swarm117_*.md`
now returns 30 sheets, not the indexed 21. Two post-index reviews
touch A-items and were checked at RESULT level only:
`swarm117_q2_truncation_review.md` = PASS_exact (A3 stands;
caveats: head-freshness recheck, record P8 decision) and
`swarm117_c19_pilot_review.md` = counts exact, holes incl.
"intended concurrency unnumbered" (A5 stands; main must number
the pilot concurrency at launch, §4 below). Main re-lists before
acting; anything newer than this sheet is unsequenced.

## 1. Collision / contention map (why this order)

| Axis | Items | Rule |
|---|---|---|
| GHA concurrency group `heavy-slot-<kind>-<target>`, cancel-in-progress=false, **args excluded** | A1: 12 distinct `lean` phi targets; A2: `lean` scratch; A3: `lean` bridge; A4: `python` t14 wrapper — all mutually distinct kind+target | A1/A2/A3/A4 may run in parallel on GHA; a repeat of the same kind+target only queues, never parallels |
| Same kind+target inside one item | A6 t15 and t16 share script `bddf_plateau_actual_t15_t16.py` (differ only by args/B0); t17 envelope target not pinned distinct in `swarm117_delta_next.md` | **Never co-dispatch A6 slots**; serialize all three, each gated on the previous RESULT (also delta_next's own "do not batch as a campaign") |
| Head movement | A2 and A4 each owe a commit+push; A1/A3 pins name head `acb792a` literally (A3 truncation rule head-filled) | Dispatch no-commit A3+A1 **before** the first commit, so their slot.log heads match pins verbatim; later slots record their own dispatched head |
| Commit scope exactness | A4 = wrapper + `banked_t14_shard0/slot.log` only; A2 = scratch only | Two separate commits/pushes, never bundled; verify remote head = dispatched head before each dispatch |
| Local CPU | A5 P1–P4 must run under representative swarm contention; A5 R1/C1/C2 are Pool(4), sequential-exclusive, never beside P1–P4/each other/local heavy CAS | A5 is local, collides with nothing on GHA; its internal order is fixed by `swarm117_c19_pilot_spec.md` |
| Information gates | A4 branch A–D prices the delta line; A6 order is t14-verify ≫ t15 > t17-slope > t16 (delta_next), **not** the index's listing order t15/t16/t17; A1 12/12 green gates C1 phi banking | A4 before A6; A6 strictly one-at-a-time in delta_next order; no A6 slot before A4's branch is read |
| Main serial bottleneck | dedupe, dispatch ledger, artefact banking (`gh run download` serial only — parallel downloads have truncated) | Start longest poles first (A3 3600/180 oai, then A1 12×600/30, A2 1800/60, A4/A6 python 900/30); bank serially same-turn as slots land |

Total load if all run: 18 GHA slots (A3×1 + A1×12 + A4×1 + A2×1
+ A6×≤3) + 7 local A5 lanes. Caps frozen everywhere; any
raise/retry/same-shape re-dispatch on OOM/timeout/truncation is
Jason's (index C3), not sequenced here.

## 2. Exact first 3 actions (main, in this order, one turn)

**Action 1 — Preflight freeze (no dispatch yet).**
Re-`ls drafts/swarm117_*.md` and confirm nothing newer than this
sheet amends A1–A6; verify remote head of
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` is still `acb792a…`
(if moved: stop, re-pin A1/A3 expected heads and re-verify target
shas before any dispatch — do not dispatch on stale pins); fresh
dedupe `gh run list --workflow heavy-slot.yml --limit 100`
confirming zero queued/in-progress runs (list metadata hides
inputs, so dedupe = no-in-flight + no banked slot.log per target,
per governing sheets); open the dispatch ledger
(run-id → kind+target+head+inputs) that every later dispatch
writes to at dispatch time.

**Action 2 — Dispatch A3 (Q2 bridge), exactly 1 slot.**
Paste the amended truncation rule P1–P7 verbatim into the ledger
first (head `acb792a`, run_id placeholder only; record the P8
exclusion decision per the truncation review), re-check target
sha `0b7fda05…` for `h2_spectral_bridge_full.lean`, then the one
dispatch from `swarm117_q2_repin.md` §5: kind=lean,
target=`h2_spectral_bridge_full.lean`, inner 3600,
timeout_minutes 180, oai=true, args/env empty, ref
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Record run-id +
dispatched head in the ledger immediately. Rationale: longest
wall-clock pole (OAI installs + 3600 s inner vs 180-min job cap),
no commit owed, and its pre-registered rule is head-pinned to
`acb792a`, so it must precede every commit below.

**Action 3 — Dispatch A1 (Q3 phi t10 split), exactly 12 slots.**
Immediately after Action 2, same head `acb792a`, the 12 commands
from `swarm117_q3_repin.md` in cheap-first order
common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4,assembly;
each kind=lean, target=`drafts/phi_t10_split/<name>.lean`, inner
600, timeout_minutes 30, oai=false, args/env omitted, same ref.
Distinct targets ⇒ 12 distinct concurrency groups, parallel on
GHA; cheap-first ordering means if runner capacity queues any,
the informative cheap rows start first. Record all 12 run-ids in
the ledger. Do not dispatch the un-split shape or the stale
`phi_axioms_scratch.lean` (index C1); banking/axioms wait for
12/12 EXIT:0.

## 3. Then, in order

**Step 4 — A4 (t14 shard0 verifier), commit-gated, 1 python slot.**
Per `swarm117_t14_main_sequence.md`: extract wrapper verbatim
(sha `a1c6ecf8…`), commit **only** wrapper +
`banked_t14_shard0/slot.log`, push, verify remote = new head,
fresh dedupe, exactly 1 dispatch kind=python,
target=`drafts/bddf_t14_verify_shard0.py`, inner 900,
timeout_minutes 30, oai=false. Runs parallel to A3/A1 (distinct
kind+target); its commit does not disturb already-dispatched
slots, which check out their dispatched head. Read branch A–D
from the banked slot.log before Step 6; branch B/C/D stops the
delta line for repricing/diagnosis — A6 does not auto-proceed.

**Step 5 — A2 (Q1 t18 enlarged scratch), commit-gated, 1 lean slot.**
Per `swarm117_q1_t18_repin.md` + `swarm117_q1_scratch_check.md`:
build scratch by cp+sed (predicted 1,161,963 B / 6,049 lines,
sha `badac5ae…` — STOP on mismatch), commit **scratch only**
(source+harness already in `acb792a`), push, verify remote,
re-dedupe, 1 dispatch kind=lean,
target=`drafts/cond2_enlarged_t18_axioms_scratch.lean`, inner
1800, timeout_minutes 60, oai=false. Never also dispatch the
retired 77-thm scratch (one enlarged slot total). After A4 only
because A4 is shorter and gates A6; A2/A4 order may swap if the
8.1 MB log push stalls, provided commits stay separate and each
dispatch records its own head.

**Step 6 — A5 (C19 pilot, 7 local lanes), overlaps GHA waiting.**
Per `swarm117_c19_pilot_spec.md`: §0 re-grep + script-number
claim at launch (crack102/103/104 numbers provisional), cap
300 s/lane frozen. Number the intended pilot concurrency
explicitly in the launch note (pilot-review hole) so P1–P4 times
license the mass-queue decision. Order: R1 first **iff** an
exclusive local slot is free before the pilot, else P1–P4
together under representative contention, then R1, C1, C2
strictly sequential-exclusive, never concurrent with P1–P4, each
other, or other local heavy CAS. If no exclusive slot exists,
R1/C1/C2 defer rather than start contended. A5 script creation
and §0 checks may proceed while A1–A4 slots run; the exclusive
lanes wait for a genuinely thin local machine, not merely a
quiet GHA queue. Mass queue after pilot timing = Jason (C3).

**Step 7 — A6 (delta t15/t17/t16), last, strictly serial.**
Only after A4's branch is read and only in delta_next
information order: (i) t15 one envelope slot, B0=3e6 frozen,
cap900, checkpoint-hardening first (hardening edit = its own
commit+push+dedupe before dispatch); wait for its RESULT;
(ii) t17 at most one slope slot, B0=1e6, cap900,
checkpoint-hardened; wait; (iii) t16 one envelope slot, B0=6e6,
cap900, low priority, only if t15/t17 RESULTs still leave it
informative. t15/t16 share a target script and args are excluded
from the concurrency group, so co-dispatch would silently queue
and muddy attribution — one A6 slot in flight at any time,
full stop. t18/C19 envelope slots are **not** apply-ready
(deferred behind t17/last) and are not sequenced. Any
B0/cap raise = Jason.

**Banking throughout:** as each GHA slot completes, download
`heavy-slot-log` serially (one at a time), bank slot.log
verbatim same turn with run-id, dispatched head, target sha,
EXIT and peak RSS (kind=lean emits no RESULT — EXIT+RSS+head+
target is the verdict; kind=python slots also bank RESULT).
Wrong ref/head/target or missing EXIT = void, quote nothing,
no same-shape retry without Jason.

RESULT swarm117_main_dispatch_order head_indexed=acb792a sheets_indexed=21 sheets_now=30 order=A3_q2_bridge_1lean3600_oai,A1_q3_phi12_lean600_cheapfirst,A4_t14_python900_commit2files,A2_q1_t18_lean1800_commit_scratchonly,A5_c19_pilot7_local_exclusive_R1C1C2,A6_delta_serial_t15_t17_t16_cap900 first3=preflight_freeze_dedupe_head,dispatch_A3_exactly1,dispatch_A1_exactly12 collisions=none_distinct_kind_target_except_A6_shared_script_serialized delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: the index was already stale on arrival (21 → 30
  sheets, incl. two reviews touching A3/A5), and its A6 listing
  order (t15/t16/t17) conflicts with the governing sheet's
  information order (t15 > t17 > t16) — sequencing from the index
  alone would have dispatched t16 before the t17 slope that
  prices it. Rule: a dispatch-order sheet re-lists the swarm
  directory, RESULT-checks any post-index review of an A-item,
  and follows the governing sheet where index order and sheet
  order differ, naming the discrepancy. Measure: zero dispatches
  executed from a superseded sheet or in index-listing order
  where a governing sheet orders otherwise.
- Trouble: "parallel per kind+target" is easy to misread as
  "everything parallel", but args are excluded from the
  concurrency group, so A6 t15/t16 (same script, different args)
  would queue invisibly. Rule: every dispatch sheet lists the
  literal kind+target of each slot and flags shared-target
  pairs as serial-only. Measure: zero co-dispatched
  same-kind+target pairs.
- Guessed: A4-before-A2 (shorter, gates A6) over A2-before-A4;
  either is collision-free, and the swap condition is stated.
  Not verified: runner parallelism capacity (cheap-first A1
  ordering is the hedge), current remote head / in-flight runs
  (Action 1 re-checks; this lane ran no gh/git), sheet-internal
  shas/caps beyond the two review RESULTs read.
