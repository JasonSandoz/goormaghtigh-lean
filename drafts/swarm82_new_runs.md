# swarm82 1/10 — GHA runs 50850926820/50850933151/50851319589/50851564083 + 50847253259

Date: 2026-12-21 (~16:55Z check). Scope ONLY this file. NO Lean/git/
heavy/dispatch; light `gh run list/view --log` + jobs API only.
Branch all: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
workflow `heavy-slot`, `workflow_dispatch`. Identity source:
`drafts/next_gha_queue2.md` (running-now 1–4) cross-checked vs logs.

## Verdict up front

- **50850926820** = t15 B subset diag, kind=python,
  target=`drafts/t15_b_gha_wrapper.py`, head `cabb6b7…`,
  **in_progress** (Run slot, since 16:51:57Z). No result yet.
- **50850933151** = δ t16 Slot V first attempt, kind=python,
  target=`drafts/delta_r2_t16_wrapper.py` args=`--variant-b`,
  head `cabb6b7…`, **completed/failure**: EXIT:99 in 0s, no RESULT
  = void guard failure, pays nothing. Superseded by 50851319589.
- **50851319589** = δ t16 Slot V retry, same kind/target/head,
  args=`--variant-b --main-agent-held`, **completed/success**:
  `RESULT t16_valuations rankV=40 kerVdim=16 permBlock=1
  unitValsZero=1 decPinned=1`, EXIT:0, 0.5s, peak RSS 27 MiB.
  kerVdim=16 is queue2's expected s=0 S-unit identification —
  pays nothing toward δ_class, GRH label unchanged.
- **50851564083** = δ t15 Slot V, kind=gp,
  target=`drafts/t15_sgen_valuations.gp`, head `29fb214…`
  (newer than cabb6b7), **completed/success**:
  `RESULT t15_valuations rankV=23 kerVdim=15 permBlock=1
  unitValsZero=1 decPinned=1`, EXIT:0, elapsed 0s.
- **50847253259** = φ t10 lean `drafts/h2_phi_t10_bridge.lean`
  (queue2 running-now 1; swarm81 VOID fold), head `68807b0…`,
  **still in_progress** at check (created 16:33:12Z, >22m):
  Run slot already **failed**, job stuck in "Complete job".
  VOID — no φ result, do not quote, do not wait on it as a gate;
  re-dispatch decision is main's (no same-shape retry w/o fix).

## Run-by-run

| run | kind/target (args/env) | head | created→updated (Z) | status/result |
|---|---|---|---|---|
| 50850926820 | python `drafts/t15_b_gha_wrapper.py` (timeout 60m per queue2; N=6200 ceiling, toy600→calib600→tree1800, reps 16,32, export DISCARD) | `cabb6b7ec360a5edcad04c4a0f61c72a7b12637a` | 16:51:48→16:51:57 | in_progress, Run slot in_progress, Upload log pending |
| 50850933151 | python `drafts/delta_r2_t16_wrapper.py` `--variant-b` | `cabb6b7…` (same) | 16:51:50→16:52:31 | completed/failure, EXIT:99, elapsed 0s, no RESULT |
| 50851319589 | python `drafts/delta_r2_t16_wrapper.py` `--variant-b --main-agent-held` | `cabb6b7…` (same) | 16:53:48→16:54:20 | completed/success, RESULT above, EXIT:0 |
| 50851564083 | gp `drafts/t15_sgen_valuations.gp` | `29fb2145cda5148f9e68b98873a1dcf2c762904d` | 16:55:05→16:55:40 | completed/success, RESULT above, EXIT:0 |
| 50847253259 | lean `drafts/h2_phi_t10_bridge.lean` (timeout 120m per queue2) | `68807b049cbd2edd718bb126345652321ff83d59` | 16:33:12→16:33:20 | in_progress (stuck): Run slot failed, Complete job in_progress |

URLs: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/<id>
for each id above.

Notes: 50850933151's EXIT:99/no-RESULT + retry adding
`--main-agent-held` is consistent with a main-agent-held guard
refusing the first dispatch (cause not read from wrapper here —
main to confirm before folding as guard, not crash). Either way
void: never quote it; 50851319589 is authoritative for t16.
t15/t16 Slot V numbers carry queue2 labels whole (GRH-conditional,
identification only, δ_class still unbounded/owed). t15 B diag
(50850926820) labels: GRH-conditional/Stage-1, EXIT:4 = precision
exhaustion not cond2 failure, EXIT:0 prices prod Np only.

## Concurrency overlap

Workflow group is `heavy-slot-${kind}-${target}` (per-target,
cancel-in-progress: false), so distinct targets run in parallel
by design (queue2 discipline; supersedes swarm79/81 one-at-a-time).

- 16:51:52–16:52:30Z: **four live at once** — 50847253259 (lean φ,
  stuck), 50850919084 (gp R4b t9 certify diag, queue2 #2, still
  in_progress at check), 50850926820 (python t15 B),
  50850933151 (python t16). All distinct kind+target: no group
  collision, no cancellation.
- 50851319589 (16:53:55–16:54:19Z job) overlapped the three
  survivors (472/19084/26820); same target as failed 50850933151
  but dispatched after it completed — sequential, not concurrent.
- 50851564083 (16:55:12–16:55:40Z job) likewise overlapped
  472/19084/26820. A further run 50851678582 (head `119ffe6…`,
  created 16:55:39Z, in_progress, Lean install step) appeared
  during this check — identity out of scope here, main to name it
  in dispatch log before quoting.
- Net: slot is NOT free — 50847253259 (void/stuck), 50850919084,
  50850926820 (+50851678582) in_progress at check. Parallel is
  allowed per queue2, but same kind+target would queue behind the
  live run (cancel-in-progress: false).

Friction: two t16 dispatches 2m apart differing only by
`--main-agent-held`, and a stuck-void lean run still showing
in_progress >22m, both read as live work in `gh run list`.
Rule: dispatch log records args verbatim + guard flags at
dispatch; void/stuck runs get a dated VOID line in STATUS same
turn so run-list in_progress is never mistaken for progress.
Also: queue2 named 50850933151 but not its retry/successors
(50851319589/50851564083) — queue sheet must be superseded in
place on each dispatch, not only on fold.

FOLD: main to fold t16 RESULT (50851319589, s=0 identification,
pays nothing) + t15 RESULT (50851564083) into STATUS/plan/
OBLIGATIONS with labels whole, mark 50850933151 void/superseded
and 50847253259 VOID-stuck (φ re-dispatch decision), keep
50850926820/50850919084 as running, and name 50851678582 in the
dispatch log; no re-dispatch of t15/t16 Slot V.
