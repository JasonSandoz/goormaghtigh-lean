# swarm94 4/10 — GHA 50853836543 identified: t18 subset-diag, EXIT:4

Date: 2026-12-21. Scope: this file only; no Lean/git/heavy/dispatch.
Evidence: `gh run view 50853836543` + downloaded `heavy-slot-log` artifact
(id 17463080000, 5,712,980 bytes, not expired) to scratch; `slot.log` read
directly. Log NOT banked into `drafts/` (out of this scope) — sha reported
below for exact banking/verification by the folding agent.

## Identity

- Run: 50853836543, workflow `heavy-slot`, `workflow_dispatch`,
  https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50853836543
- Branch: `Goormaghtigh.goormaghtigh_conjecture.R1.H2`
- Head sha: `e5bc2e9fbda0ff0d01a39b0d42bb6081a7b9a59f`
- Created 2026-12-21T17:06:28Z, completed 17:24:17Z, conclusion `failure`
  (job `slot` 156957530546, `Run slot` 17:07:25Z–17:24:10Z).
- slot.log header (verbatim): `kind: python`,
  `target: drafts/t18_b_gha_wrapper.py`, `args:` (empty),
  `head: e5bc2e9fbda0ff0d01a39b0d42bb6081a7b9a59f`.
- So STATUS.md's "t18 diag 50853836543" naming was correct; swarm85/swarm92
  "target unknown" is now resolved. It is the t18 subset-diagnostic
  (reps 16,32 only, export discarded, no cond2 claim), GRH-conditional,
  cond1=true, s=kerDim=11, kerSigmaDim=0, isoUsed=0, slack=4.

## RESULT / EXIT (verbatim lines)

Chain: toy (N=220, cap600) → calibration (N=220, y0=16) → subset-diag tree
(reps16,32, N=7500 band-top, cap1800 frozen, gp-timeout600).

```
RESULT stoll_q_toy t=18 s=11 mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=35 newton_f=1 nprimes=1 pass=1 runtime_seconds=36.480
EXIT:0
RESULT stoll_q_calibration t=18 s=11 y0=16 calib=1 N=220 newton_e=35 newton_f=1 nprimes=1 runtime_seconds=36.434
EXIT:0
```

Tree stage: **no RESULT line**. It failed in the second (stability) tree at
`stage=halve rep=16 depth=0 path=root deg_a=2 min_abs_prec=7509
loss_from_N=1` (N=7510, T=80): "no minimal monic w in deg 0..17 produced a
certificate-verified half"; deg_w=0..16 inconsistent rows (residual rhs
val=9..69, abs_prec=7495), deg_w=17 CantorError pp_div_exact nonzero
remainder. Before failing it reached deepest depth rep=16 depth=3,
rep=32 depth=4; max loss_from_N: 3626 (rep32 pairing/pairing_result
depth4), 3621 (rep32 halve/verify depth3), 2068 (rep16 depth3);
top3 loss_from_N=[3626, 3626, 3621].

```
EXIT:4
export_DISCARD=absent
CHAIN DONE 2026-12-21T17:24:10Z treeEXIT:4 export_DISCARD=slot-out/stoll_q_t18_subsetdiag16_32_v7_export_DISCARD.json subset-diag reps16,32 export-discarded GRH-conditional s=kerDim=11 isoUsed=0 no-cond2-claim
elapsed_seconds: 1005
EXIT:4
```

Verdict: genuine diag failure, not infra/vacuous — toy+calib RESULTs pass,
tree ran ~15.6 min and exited 4 on the halve step; no export, no cond2
claim bankable. Whether the root rep16 halve inconsistency is precision
exhaustion (rerun higher N, per the FAIL text) or a real obstruction is
not decided by this log; N>7500 is outside the authorised 6500–7500 band.

## Bank-or-report sha

- `slot.log`: 21,582 bytes, 169 lines,
  sha256 `fda65230e4880018e0c12b4ed22aa096930ffc04369cafc2c8050ba1d234eadc`
- Suggested bank name for folder: `drafts/banked_20261221_t18diag_50853836543.log`
  (verify sha256 above after download; artifact also contains the whole
  drafts/ glob, ~20MB uncompressed — bank slot.log only).

FOLD: 50853836543 = t18_b_gha_wrapper.py subset-diag reps16,32 N7500 on e5bc2e9; toy RESULT pass=1 EXIT:0, calib RESULT calib=1 EXIT:0, tree NO RESULT, FAIL halve rep16 depth0 root deg_a=2 (inconsistent deg_w 0..16, CantorError deg_w17), EXIT:4, elapsed 1005s, export absent, no cond2 claim; deepest rep16 d3 / rep32 d4, max loss 3626; slot.log sha256 fda65230e4880018e0c12b4ed22aa096930ffc04369cafc2c8050ba1d234eadc (21,582 B, not banked — scope); t18 diag is landed-and-failed, not unlanded; N>7500 rerun needs Jason.
Friction: run stayed "target unknown" in swarm85/92/93 for ~40 min because in-progress runs expose no inputs/log via gh and no dispatch-time record was folded; the artifact (whole drafts/ glob, 5.7MB) also forced a full download to read one 22KB slot.log. Smallest rule: at dispatch, append `run_id kind target args head` to a drafts dispatch log in the same step, and bank slot.log (with sha) as soon as the run completes — identification should never need artifact archaeology.
