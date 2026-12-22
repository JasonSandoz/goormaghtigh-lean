# swarm117 lane54 — corrected main dispatch order A3-A1-A4-A2-A5-A6 + A6 pin sheet

Supersedes `drafts/swarm117_main_dispatch_order.md` (lane35) per
`drafts/swarm117_dispatch_order_review.md` F1–F3 (blocking) with
F4–F6 folded in the same edit. Order unchanged:
**A3 → A1 → A4 → A2 → A5 → A6**. This sheet only; no
dispatch/Lean/GHA/git run here. Ceilings whole: H2 OPEN,
`delta_paid=0`, `closes=0`; executing this order closes nothing
by itself. Governing sheets per item are as indexed in
`drafts/swarm117_apply_ready_index.md`; this sheet sequences
them and does not override their caps, commands, or acceptance
rules — except §7, which pins A6 literals from the artefacts
because `drafts/swarm117_delta_next.md` pinned none (F3).

**Staleness (F1, measured this lane):** `ls drafts/swarm117_*.md`
returned **45** sheets at this lane's first `ls`, not the
21 indexed / 30 claimed by lane35 — and parallel lanes kept
landing sheets while this was written (count already higher
at final check), so no census number here is dispatch
authority; Action 1's re-list is. Post-index sheets touching
A-items, all now cited: `swarm117_q2_truncation_review.md`
PASS_exact (A3 stands; head-freshness recheck + record P8),
`swarm117_c19_pilot_review.md` (A5 holes), and
**`swarm117_c19_pilot_fixes.md` — co-governing for A5 alongside
`swarm117_c19_pilot_spec.md`**; its A1–A5 amendments are folded
into Step 6 below and lane35's "main must number the pilot
concurrency at launch" is **deleted** (pre-registered: exactly
4 pilot / 2 extended). Main re-lists before acting (Action 1);
anything newer than this sheet is unsequenced, and any sheet
whose name matches an A-item stem (spec/review/fixes) must be
cited or explicitly excluded before dispatch.

## 1. Collision / contention map (why this order)

| Axis | Items | Rule |
|---|---|---|
| GHA concurrency group `heavy-slot-<kind>-<target>`, cancel-in-progress=false, **args excluded** | A1: 12 distinct `lean` phi targets; A2: `lean` scratch; A3: `lean` bridge; A4: `python` t14 wrapper — all mutually distinct kind+target | A1/A2/A3/A4 may run in parallel on GHA; a repeat of the same kind+target only queues, never parallels |
| Same kind+target inside one item | A6 t15 and t16 share target `drafts/bddf_plateau_actual_t15_t16.py` (differ only by args); t17 target `drafts/bddf_plateau_actual_t17_t19.py` is distinct (§7, verified on disk) but delta_next forbids batching | **Never co-dispatch A6 slots**; serialize all three, each gated on the previous RESULT |
| Head movement | A2 and A4 each owe a commit+push; only A3's truncation rule is head-filled to `acb792a` (F6: q3_repin precondition for A1 is "record pushed head sha per dispatch", targets manifest-pinned — A1-before-commits is convenience, not a pin requirement, and a future head move does not by itself void A1) | Dispatch A3 (and, for convenience, A1) **before** the first commit; later slots record their own dispatched head |
| Commit scope exactness (F2) | A4 = `drafts/bddf_t14_verify_shard0.py` + `drafts/banked_t14_shard0/slot.log` only; A2 = scratch only; A6 hardening = the two plateau scripts only, once (§7) | Separate commits/pushes, never bundled; verify remote head = dispatched head before each dispatch |
| Local CPU | A5 P1–P4 at exactly 4 concurrent (fixes A2); A5 R1/C1/C2 are Pool(4), sequential-exclusive, never beside P1–P4/each other/local heavy CAS | A5 is local, collides with nothing on GHA; internal order per pilot_spec as amended by pilot_fixes |
| Information gates | A4 branch A–D prices the delta line; A6 order is t14-verify ≫ t15 > t17-slope > t16 (delta_next), **not** the index's t15/t16/t17; A1 12/12 green gates C1 phi banking | A4 before A6; A6 strictly one-at-a-time in delta_next order; no A6 slot before A4's branch is read (branch-B scope: Step 4, F4) |
| Main serial bottleneck | dedupe, dispatch ledger, artefact banking (`gh run download` serial only — parallel downloads have truncated); **banking itself commits+pushes** (F5) | Start longest poles first (A3 3600/180 oai, then A1 12×600/30, A2 1800/60, A4/A6 900/30); bank serially same-turn as slots land; banking commits separate, never bundled with A4/A2/A6 scopes, remote head re-verified after any banking push before the next dispatch |

Total load if all run: 18 GHA slots (A3×1 + A1×12 + A4×1 + A2×1
+ A6×≤3) + 7 local A5 lanes. Caps frozen everywhere; any
raise/retry/same-shape re-dispatch on OOM/timeout/truncation is
Jason's (index C3), not sequenced here.

## 2. Exact first 3 actions (main, in this order, one turn)

**Action 1 — Preflight freeze (no dispatch yet).**
Re-`ls drafts/swarm117_*.md` and confirm nothing newer than this
sheet amends A1–A6 (cite-or-exclude any spec/review/fixes sheet
matching an A-item stem); verify remote head of
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` is still `acb792a…`
(if moved: stop, re-pin A3's head-filled truncation rule and
re-verify target shas before any dispatch — A1 targets are
manifest-pinned, record the actual head per dispatch, F6);
fresh dedupe `gh run list --workflow heavy-slot.yml --limit 100`
confirming zero queued/in-progress runs (list metadata hides
inputs, so dedupe = no-in-flight + no banked slot.log per
target, per governing sheets); open the dispatch ledger
(run-id → kind+target+args+head+inputs) that every later
dispatch writes to at dispatch time.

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
wall-clock pole (OAI installs + 3600 s inner vs 180-min job
cap), no commit owed, pre-registered rule head-pinned to
`acb792a`, so it must precede every commit below.

**Action 3 — Dispatch A1 (Q3 phi t10 split), exactly 12 slots.**
Immediately after Action 2, same head `acb792a`, the 12 commands
from `swarm117_q3_repin.md` in cheap-first order
common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4,assembly;
each kind=lean, target=`drafts/phi_t10_split/<name>.lean`, inner
600, timeout_minutes 30, oai=false, args/env omitted, same ref.
Distinct targets ⇒ 12 distinct concurrency groups, parallel on
GHA; cheap-first ordering means if runner capacity queues any,
the informative cheap rows start first. Record all 12 run-ids
in the ledger. Do not dispatch the un-split shape or the stale
`phi_axioms_scratch.lean` (index C1); banking/axioms wait for
12/12 EXIT:0.

## 3. Then, in order

**Step 4 — A4 (t14 shard0 verifier), commit-gated, 1 python slot.**
Per `swarm117_t14_main_sequence.md`: extract wrapper verbatim
(sha `a1c6ecf8…`), commit **only**
`drafts/bddf_t14_verify_shard0.py` +
`drafts/banked_t14_shard0/slot.log` (F2: both paths carry the
`drafts/` prefix, in this step and §1), push, verify remote =
new head, fresh dedupe, exactly 1 dispatch kind=python,
target=`drafts/bddf_t14_verify_shard0.py`, inner 900,
timeout_minutes 30, oai=false. Runs parallel to A3/A1 (distinct
kind+target); its commit does not disturb already-dispatched
slots, which check out their dispatched head. Read branch A–D
from the banked slot.log before Step 7. **Branch-B scope (F4,
explicit):** branch B (EXIT:124 + PROGRESS rate) is the
pre-registered *expected* calibration outcome; it stops the
t14 fold/shards 1..31 for repricing (t14_main_sequence scope)
but does **not** block A6 t15, whose B0=3e6 is frozen and
independent — delta_next gates A6 on the previous RESULT being
read, not on branch A. Branch C (rejected>0) or D (void:
head/target mismatch, no progress) pauses A6 until main reads
and reprices, since C/D impeach the verifier/banking chain A6
banking relies on. Main records the branch letter + this gate
reading in the ledger; no cap raise/retry without Jason.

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
Governing: `swarm117_c19_pilot_spec.md` **as amended by
`swarm117_c19_pilot_fixes.md` A1–A5** (F1). §0 re-grep +
script-number claim at launch (crack102/103/104 numbers
provisional), cap 300 s/lane frozen. Folded amendments, not
main's to re-decide at launch: **concurrency exactly 4 pilot /
2 extended** (A2; P1–P4 all started within 60 s, start/mid/end
heavy-lane counts recorded; <4 simultaneous, >60 s lag, or a
non-pilot heavy lane concurrent ⇒ verdict inconclusive,
re-pilot; green licenses ≤4 concurrent only, extended green
≤2 only); **every gate-created follow-on lane carries explicit
`timeout 300`** with the exact command forms of fixes A1
(unwrapped follow-on = unbankable, G0 failure; G3 quarter lanes
additionally need the `<cell> <quarter 0..3>` crack102 mode
built + header-reviewed before launch — a G3 verdict alone does
not make them dispatchable); **persistent amber = second
consecutive amber = red**, exactly one extended round, no
second extended round/third pair (A3, per class); **half-skew
>1.5× downgrades green to amber** (A4, skew never upgrades,
not re-applied to the extended pair); **ceiling fields
`isoUsed=1 kerDimUpper=7`** in every header and RESULT (A5;
missing either = incomplete banking, coverage not quotable
until fixed same-turn). Order: R1 first **iff** an exclusive
local slot is free before the pilot, else P1–P4 together at
exactly 4 concurrent, then R1, C1, C2 strictly
sequential-exclusive, never concurrent with P1–P4, each other,
or other local heavy CAS. If no exclusive slot exists, R1/C1/C2
defer rather than start contended. A5 script creation and §0
checks may proceed while A1–A4 slots run; the exclusive lanes
wait for a genuinely thin local machine, not merely a quiet
GHA queue. Mass queue after pilot timing = Jason (C3).

**Step 7 — A6 (delta t15/t17/t16), last, strictly serial,
sequenced-not-ready until §7 hardening lands (F3).**
Only after A4's branch is read (Step 4 gate) and the §7
hardening commit is pushed, and only in delta_next information
order: (i) t15 one envelope slot, B0=3e6 frozen, cap900; wait
for its RESULT; (ii) t17 at most one slope slot, B0=1e6,
cap900; wait; (iii) t16 one envelope slot, B0=6e6, cap900, low
priority, only if t15/t17 RESULTs still leave it informative.
Literal kind/target/args per slot are pinned in §7 — dispatch
nothing from delta_next's prose alone. One A6 slot in flight
at any time, full stop (t15/t16 share kind+target, args
excluded from the concurrency group). t18/C19 envelope slots
are **not** apply-ready (deferred behind t17/last) and are not
sequenced — and §7 shows the unhardened t17 script would run
them anyway, which is why it must not dispatch as-is. Any
B0/cap raise = Jason.

**Banking throughout (F5):** as each GHA slot completes,
download `heavy-slot-log` serially (one at a time), bank
slot.log verbatim same turn with run-id, dispatched head,
target sha, EXIT and peak RSS (kind=lean emits no RESULT —
EXIT+RSS+head+target is the verdict; kind=python/sage slots
also bank RESULT). Banking commits (banked log +
STATUS/plan/README/OBLIGATIONS/agents.md updates) are separate
commits, never bundled with A4/A2/A6-hardening scopes, and
remote head is re-verified after any banking push before the
next dispatch, so dispatched-head records never go stale.
Wrong ref/head/target/args or missing EXIT = void, quote
nothing, no same-shape retry without Jason.

## 7. A6 pin sheet (F3 — literals from the artefacts)

Verified on disk this lane (read-only): both scripts exist,
import `numpy`, shell out to GP (`gp_path()`: `$GP`, `$GP_BIN`,
`which gp`, sage-env gp), read their Selmer exports
(`drafts/t15_selmer_fast_v3.json`, `t16_…`, `t17_…`) and
`drafts/bddf_plateau.py`. Current sha256 (pre-hardening, for
the hardening lane's diff base — re-measure, do not dispatch
against these): `bddf_plateau_actual_t15_t16.py` (506 ln)
`2c16f59a…`, `bddf_plateau_actual_t17_t19.py` (312 ln)
`b611249c…`, `bddf_plateau.py` `1b34c350…` (not in hardening
scope).

**Kind pin: `kind=sage`, not python.** `.github/workflows/
heavy-slot.yml`: kind=python installs only `pari-gp` and runs
system `python3 -u <target> <args>` — nothing installs or pins
numpy, and no banked slot.log in `drafts/` evidences a numpy
script succeeding under kind=python (checked this lane). Both
A6 scripts `import numpy` at top level, so kind=python risks a
paid slot dying on `ModuleNotFoundError` before any RESULT.
kind=sage runs `micromamba run -n sage-env python3 -u <target>
<args>` with Sage 10.10 (numpy + gp in-env, `GP_BIN` exported
by the workflow) — the only kind whose environment covers
both dependencies from the workflow file alone. Cost: env
activation inside the 900 s inner timeout (seconds, priced
in). If main produces banked evidence numpy is present under
kind=python, kind may flip to python for all three slots
together — record the evidence in the ledger; never mix kinds
across A6 slots (concurrency group and attribution stay
uniform). Serial rule is unaffected either way.

**Literal slots** (ref `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
env empty, oai=false, inner 900, timeout_minutes 30, each
preceded by fresh dedupe + remote-head verify, run-id/head/
args written to the ledger at dispatch):

```bash
# (i) t15 — args exist in artefact today: --t {15,16},
#     --b0-15/--b0-16 (defaults already 3000000/6000000;
#     pass explicitly so the ledger, not a default, pins B0;
#     --t is load-bearing: without it the script runs BOTH)
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=sage \
  -f target=drafts/bddf_plateau_actual_t15_t16.py \
  -f args="--t 15 --b0-15 3000000" -f env= \
  -f inner_timeout_seconds=900 -f timeout_minutes=30 -f oai=false

# (ii) t17 — ONLY after hardening adds --t (see below).
#     As-is the script has --b0/--self-test ONLY and loops
#     FIELDS=[t17,t18,C19]: args="--b0 1000000" would run all
#     three fields in one cap900 slot, spending the deferred
#     t18/C19 slopes delta_next explicitly withholds.
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=sage \
  -f target=drafts/bddf_plateau_actual_t17_t19.py \
  -f args="--t 17 --b0 1000000" -f env= \
  -f inner_timeout_seconds=900 -f timeout_minutes=30 -f oai=false

# (iii) t16 — same kind+target as (i), args differ; serial only
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=sage \
  -f target=drafts/bddf_plateau_actual_t15_t16.py \
  -f args="--t 16 --b0-16 6000000" -f env= \
  -f inner_timeout_seconds=900 -f timeout_minutes=30 -f oai=false
```

**Checkpoint hardening — one diff, one commit, before slot (i),
never repeated per slot.** Current state (both scripts): the
GP enumeration (`ideals()`) streams primes but prints nothing;
first RESULT appears only after full enumeration + optimisation,
and the `*_checkpoint` RESULTs are post-hoc prefix sums at
actual_opt params, not progress — a cap expiry (EXIT:124)
returns header only, zero data, exactly delta_next's warning.
Hardening lane (author + independent review, can run while
A3/A1 slots fly; no cap/B0 change, no RESULT field change):

1. `drafts/bddf_plateau_actual_t17_t19.py`: add
   `--t {17,18,19}` (default None = all three, back-compat for
   self-test/local use; A6 always passes it explicitly), filter
   `FIELDS` to the selected t, summary `rows=` = selected
   count. No other behaviour change.
2. Both scripts: flushed progress inside `ideals()` — a start
   line before GP launch (`PROGRESS start t=<t> B0=<b0>`) and
   `PROGRESS t=<t> p=<p> primes=<n> ideals=<n> elapsed_s=<s>`
   at least every 60 s of wall time (time-based, so rate is
   readable at any B0), `flush=True`. Progress lines are
   additive; every existing RESULT line byte-identical in
   format and fields.
3. Self-test gate before commit: existing `--self-test` on
   both scripts passes (author lane, explicit `timeout 300`
   each, RESULT lines banked in the lane note); `--help` shows
   `--t` on the t17 script; small-B0 smoke
   (`--t 15 --b0-15 2000`, `--t 17 --b0 2000`) emits PROGRESS
   then the usual RESULT/summary shape with `delta_paid=0`;
   mutation check: t17 smoke RESULT mentions t=17 only
   (no t=18/t=19 rows).
4. Commit scope exactly the two plateau scripts, one commit +
   push, verify remote head, fresh dedupe — then slot (i).
   t16/t17 reuse this commit; no second hardening commit. If
   review rejects the t17 `--t` part, split it out and t15 may
   proceed on the progress-only commit, t17 stays blocked —
   record which in the ledger.

**Acceptance per A6 slot:** slot.log header kind/target/args/
head exactly as dispatched (args string verbatim — it is the
B0 pin); summary RESULT present (`…_summary t=15 B0=3000000 …`
/ `…_t17_summary B0=1000000 …` / `…_summary t=16 B0=6000000 …`)
with (B0, A, B_taper, S-inclusion, W_all, ceiling, margin,
rho_needed, slope_last, extrap_cross_B0) scored whole per
delta_next, `certified=0 delta_paid=0 grh=1` intact; EXIT:0.
Missing RESULT = failure even at EXIT:0. EXIT:124 with
PROGRESS rate = stop, reprice from the rate, no retry/cap/B0
raise without Jason. Bank verbatim, serial download, to
`drafts/banked_bddf_t15_envelope/`, `drafts/banked_bddf_t17_slope/`,
`drafts/banked_bddf_t16_envelope/` respectively (slot.log +
run-id/head/args/sha256 recorded; banking commit separate,
F5). Pre-registered readings stay delta_next's: t15 incl-S
margin ≥0 at frozen B0 prices pairing shards (crossing
~8.6e6 is Jason's B0 decision); t17 incl-S margin above ~-10
reprices, near -22 confirms deferral/R6 trigger; t16 value is
calibration falsification only. Even W>ceiling pays nothing
(`poitou_owed=1`).

RESULT swarm117_dispatch_order_fixed order=A3_A1_A4_A2_A5_A6_unchanged sheets_at_lane_start=45_count_rising F1=c19_pilot_fixes_cogoverning_A5_concurrency4_2_timeout300_persistent_amber_halfskew_ceiling_fields F2=A4_paths_drafts_prefix_x2 F3=A6_sequenced_not_ready_pin_sheet_s7 F4=branchB_blocks_t14fold_not_t15_CD_pause_A6 F5=banking_commits_separate_head_reverify F6=A1_head_recorded_not_pinned A6_pins=kind_sage_numpy_gp,t15_target_t15_t16_args_--t15_--b0-15_3000000,t16_args_--t16_--b0-16_6000000,t17_target_t17_t19_args_--t17_--b0_1000000_after_hardening,inner900_timeout30_oai_false hardening=one_commit_two_scripts_progress60s_plus_t17_--t_selector_selftest_gate t17_as_is=runs_t17_t18_C19_do_not_dispatch delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: F3 was worse than "unpinned" — the t17 artefact
  cannot express the sequenced slot at all (no `--t`; one
  dispatch spends three fields incl. two explicitly deferred),
  and kind=python cannot be shown to provide numpy from the
  workflow file. Neither fact is visible from delta_next or
  the index; both needed reading the script/workflow bodies.
  Rule: a pin sheet is written from artefact bodies (argparse,
  imports, workflow env), never from pricing-sheet prose, and
  "apply-ready" requires the literal command to be runnable
  against the artefact as-is or against a named diff. Measure:
  zero sequenced slots whose args the target's argparse would
  reject or whose imports the pinned kind does not provide.
- Trouble: census moved again while fixing the census
  (37 at review → 45 at this lane's start → higher by its
  final check); any fixed number in a sequencing
  sheet is stale on arrival. Rule: census is stated as
  measured-at-writing with the re-list as Action 1, and the
  sheet counts itself. Measure: zero order sheets whose census
  disagrees with `ls` at their own mtime.
- Guessed: kind=sage over kind=python (numpy coverage from
  workflow file only; flip condition + evidence requirement
  stated), branch-B-does-not-block-t15 reading (F4 — main
  confirms at branch read), 60 s progress cadence, banked-dir
  names. Not verified: numpy actually present in sage-env
  python (no slot run this lane; hardening self-test is local
  and would not prove the GHA env — first A6 slot header/
  PROGRESS is the proof, and a ModuleNotFoundError there is
  void-not-retry without Jason), current remote head/in-flight
  runs (no gh/git this lane), whether t15 enumeration at
  B0=3e6 fits cap900 at all (that is what the slot measures;
  PROGRESS rate is the salvage).
