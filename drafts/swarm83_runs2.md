# swarm83 1/10 — runs 50850926820 / 50851678582 / 50851706711 / 50850919084

Date: 2026-12-21, checked ~17:00–17:02Z. Scope ONLY this file.
NO Lean/git/heavy/dispatch; light `gh run view --json/--log` +
jobs API only. All: workflow `heavy-slot`, `workflow_dispatch`,
branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
URLs: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/<id>

## Verdict up front

- **50850926820 — completed/failure.** t15 B subset diag,
  kind=`python`, target=`drafts/t15_b_gha_wrapper.py`, args/env
  empty, head `cabb6b7ec360a5edcad04c4a0f61c72a7b12637a`.
  **No `RESULT` line; EXIT:4**, elapsed 303s. Precision
  exhaustion at the N=6200 ceiling (below), not a cond2 failure;
  no cond2 claim, export DISCARD. Fresh Jason decision owed
  before any higher-N rerun (no N=6400 auto-escalation).
- **50851678582 — completed/failure.** Assembly y%4=2 kill,
  kind=`lean`, target=`h2_y_mod4_eq2_kill.lean`, args/env empty,
  head `119ffe6749ac447e18788076fd23c28fd6d784fc`.
  **No `RESULT` line; EXIT:1**, elapsed 27s, peak RSS
  4,153,492 kB. Kill NOT checked at this head (below).
- **50851706711 — completed/success.** δ t10 Slot V,
  kind=`gp`, target=`drafts/t10_sgen_valuations.gp`
  (`timeout 300 gp -q …`), head
  `2dfc6e5219a2a1a37ebc654c10e7e1ff708e4432`.
  `RESULT t10_valuations rankV=29 kerVdim=10 permBlock=1
  unitValsZero=1 decPinned=1`, **EXIT:0**, elapsed 0s.
  Identification only (labels whole: GRH-conditional, pays
  nothing toward δ_class by itself).
- **50850919084 — still in_progress** at 17:02Z. R4b t9 certify
  diag, head `cabb6b7ec360a5edcad04c4a0f61c72a7b12637a`
  (same as 50850926820). **No RESULT/EXIT yet** — log not
  available while running. Kind/target from local dispatch
  record only (`drafts/next_gha_queue2.md`,
  `drafts/apply_r4b_fold_card.md`), NOT gh-verified:
  kind=`gp`, target=`drafts/certify_one.gp`,
  env=`T=9 MODE=diag`, inner cap600 frozen, timeout 30m.
  Jobs API corroborates gp shape: Install PARI/GP success,
  Install Lean skipped, Run slot in_progress since 16:52:17Z
  (~10m at check — inner cap600 expiry imminent/passing;
  EXIT:124 on completion = expiry, no cap escalation).

## Run-by-run

| run | kind/target | head | created→updated (Z) | status / RESULT / EXIT |
|---|---|---|---|---|
| 50850926820 | python `drafts/t15_b_gha_wrapper.py` | `cabb6b7…` | 16:51:48→16:57:27 | completed/failure, no RESULT, EXIT:4, 303s |
| 50851678582 | lean `h2_y_mod4_eq2_kill.lean` | `119ffe6…` | 16:55:39→16:58:01 | completed/failure, no RESULT, EXIT:1, 27s |
| 50851706711 | gp `drafts/t10_sgen_valuations.gp` | `2dfc6e5…` | 16:55:48→16:56:24 | completed/success, RESULT above, EXIT:0, 0s |
| 50850919084 | gp `drafts/certify_one.gp` `T=9 MODE=diag` (local record) | `cabb6b7…` | 16:51:45→16:51:53 | in_progress, Run slot since 16:52:17, no RESULT/EXIT |

### 50850926820 detail (gh log verbatim anchors)

`CHAIN DONE 2026-12-21T16:57:24Z treeEXIT:4
export_DISCARD=slot-out/stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json
subset-diag reps16,32 export-discarded GRH-conditional
s=kerDim=5 isoUsed=0 no-cond2-claim`

Failure node: `FAIL stage=halve rep=32 depth=2 path=root/D0/D0
deg_a=14 min_abs_prec=580 loss_from_N=5620` — no minimal monic
w in deg 0..14 produced a certificate-verified half
(N=6200, T=68); deg_w=13/14 PrecisionExhaustedError
(loss_from_N 5686 / 6306). Max loss 5620 (rep32
pairing/halve). This is the pre-registered EXIT:4 ceiling
outcome: prices nothing downstream, prod Np undecided,
higher N is a fresh Jason decision. (Toy/calib PASS wording
in `now_*` drafts was not re-verified from this log grep;
chain/tree anchors above are the gh-verified part.)

### 50851678582 detail

gh log shows EXIT:1 / `Process completed with exit code 1`
and only warnings (`:974:75` unused `hy`, `:1511`/`:1531`/
`:1538` simp/tac warnings) — the actual error line is NOT in
`gh run view --log` output. Per `drafts/fold_assembly_kill_fail.md`
(slot.log artefact): sole error
`h2_y_mod4_eq2_kill.lean:130:47: error: unsolved goals`
(`(by norm_num)` leaving `Nat.Prime 3`; fix `Nat.prime_three`,
main-applied, rerun acceptance there). Quote that error as
fold-sourced, not gh-log-sourced. Either way: y%4=2 kill
unchecked at `119ffe6…`, do not wire `closed_mod4` on it.

### 50851706711 detail

RESULT verbatim in verdict; `Command being timed: "timeout
300 gp -q drafts/t10_sgen_valuations.gp"`, elapsed 0s.
Same Slot V shape as t15/t16 successes in swarm82: kerVdim=10
identification, δ_class still owed, GRH label unchanged.
No re-dispatch.

### 50850919084 detail

Only live run of the four. Conclusion empty, updatedAt frozen
16:51:53Z (normal for in_progress). Acceptance on completion
per `drafts/apply_r4b_fold_card.md`: artefact slot.log
RESULT+EXIT verbatim, cap600 frozen, diagnostic only, R4d
held until it reports; conclusion alone is never acceptance.

Friction: (1) `gh run view --log` for 50851678582 omits the
Lean error line entirely (warnings + EXIT:1 only) — error
identity required the artefact slot.log via the fold draft;
rule: fold cards must quote slot.log, never gh-log grep, as
error source, and say which source each quoted line came from.
(2) In-progress 50850919084 exposes no kind/target/env via gh
— identity rests on queue2/fold-card local record; dispatch
log at dispatch time remains the only identity source until
completion. (3) Three different heads across four near-
simultaneous runs (cabb6b7/119ffe6/2dfc6e5) — head must be
quoted per run, never as "current head".

FOLD: main to fold 50850926820 EXIT:4 ceiling (t15 B, no
cond2 claim, higher-N = Jason decision, no rerun), 50851678582
EXIT:1 (kill unchecked at 119ffe6, Nat.prime_three fix +
rerun per fold_assembly_kill_fail.md), 50851706711 RESULT
t10 rankV=29 kerVdim=10 (identification only, labels whole)
into STATUS/plan/OBLIGATIONS; keep 50850919084 as the sole
live run (R4b cap600, fold on completion per apply card,
EXIT:124 = expiry no escalation); no re-dispatch of t10 Slot V.
