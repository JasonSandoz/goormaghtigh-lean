# R1.H1-first 9/10 — GHA heavy-slot dispatch queue

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS/commit
run by this agent. Jason instruction: solve one revision/reduction at
a time, start with the first, keep going until all solved. Heavy slots
run on GitHub Actions (local VM balloon ~6.15 GiB, effective ~1.8 GiB;
runner 15 GiB, smoke EXIT:0 peak RSS 2.03 GB, run 50845431550).

## Dispatch discipline (binding)

- Workflow `.github/workflows/heavy-slot.yml`, inputs
  `kind=lean|gp|python`, `target`, `args`, `timeout_minutes`.
  Pins Lean v4.34.1 / Mathlib d13f23b7; runner GP is apt version
  (logged per run, ≠ Sage-env 2.17.4 — provenance rides the log).
- **One dispatch at a time.** Concurrency group `heavy-slot` cancels
  a pending run when a newer one is dispatched (measured 2026-12-21:
  t3 probe run 50846493139 cancelled by paircheck dispatch).
  Rule: dispatch → `gh run watch <id>` to completion → download
  artifact → next dispatch. Never batch-dispatch.
- Target must exist at pushed head on branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` before dispatch;
  commit/push only with Jason approval for that push.
- Acceptance per slot = artifact `slot.log` with `EXIT:<ec>`,
  elapsed, peak RSS (`/usr/bin/time -v`), head sha; fold into
  STATUS/plan/OBLIGATIONS same turn. Missing EXIT = interrupted,
  not PASS. Caps frozen: no in-slot extension, expiry = record.

## Queue order (exact)

Already done/running at writing: smoke `h2_valuation_kill.lean`
EXIT:0; φ t10 `drafts/h2_phi_t10_bridge.lean` lean run 50845845193
in progress; t9 paircheck gp run 50846501482 pending.

1. φ t10 lean (running) — timeout 120. On EXIT:0: axioms scratch +
   M1–M6 mutations as separate lean slots, then rollout decision.
2. t9 paircheck: `kind=gp target=drafts/t9_paircheck_ready.gp
   timeout_minutes=30` (cap300 in script; 38 nfhilbert).
3. t3 probe requeue (cancelled once):
   `kind=gp target=drafts/smallt_t3_probe_ready.gp timeout_minutes=30`.
4. R4b t9 diag: certify_one.gp per `drafts/t9_r4b_launch_exact.md`
   (sha ed07a4fe…, cap600) — dispatch only with exact args copied
   from that sheet; timeout 30.
5. t15 B diag: halving driver per `drafts/t15_b_launch_exact.md`
   (N=6200 ceiling, cap1800, export DISCARD); timeout 60.
   C1 verdict: split-tree/per-class-N only, decision after B.
6. δ R2 t16 Slot V: `kind=python
   target=drafts/delta_r2_t16_wrapper.py` per run card; timeout 30.
7. W1 Check A snippet lean: `target=drafts/w1_checka_snippet.lean`
   once snippet is complete (not skeleton); timeout 60.
8. Assembly wire-only 6→7→4 lean check after patch applied;
   pronic hensel rename + general-k check after patch applied;
   Coleman t8 promotion Check B after labels filled. Each is a
   separate serial slot, patch first, dispatch second.

## Do-not list

- No batch dispatch (cancellation, above). No dispatch of skeleton/
  TODO targets. No OAI-dependent file (spectral bridge) until OAI
  modules are in the workflow. No cap/gate change inside a slot.
- GHA success closes only that slot's artefact, not a curve/reduction;
  labels (GRH/Stage-1/iso) ride every quoted number.

## Friction footer

Friction: concurrency-group cancellation silently ate a queued slot;
prep sheets accumulated while gate artefacts waited on memory.
Rule: one dispatch at a time with watch+download before next;
queue sheet names run id + EXIT for every slot, superseded in place.
