# impl: assembly kill checks on GHA heavy-slot

Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## Context (2026-12-21)
- Local VM balloon ~6.15 GiB, MemAvailable ~200-400 MiB; heavy Lean
  checks cannot run locally. GitHub Actions heavy-slot workflow is
  the venue: per-target parallel concurrency, Lean v4.34.1 +
  Mathlib d13f23b7 cache, 15 GiB runner, log artifact with
  EXIT/elapsed/peak RSS.
- Assembly wire-only fields 6->7->4 (drafts/assembly_wire_only_exact.md):
  field 7 genuinely wire-only; field 6 needs inline prime_dvd_x2x1
  copy or constructor conversion (distinct RawSol types); field 4
  kill theorem takes repunit form, bridge heq is multiplied form,
  eq_repunit_of_mul copy owed, kill olean absent locally.
- y%4=2 kill: h2_y_mod4_eq2_impossible (h2_y_mod4_eq2_kill.lean),
  wiring owed; kill file carries #print axioms at :1964 (LTS copy
  must strip).

## Dispatch plan (parallel, per-target)
1. kind=lean target=h2_y_mod4_eq2_kill.lean timeout_minutes=60
   - Acceptance: EXIT:0 in slot.log, head sha = dispatched head,
     peak RSS recorded. Axioms line in log must be subset of
     {propext, Classical.choice, Quot.sound} or flagged.
2. kind=lean target=h2_assembly_restatement.lean timeout_minutes=60
3. kind=lean target=h2_bridge_glue.lean timeout_minutes=60
4. After wire-only patch lands (fields 6/7/4): dispatch the patched
   bridge file; acceptance = EXIT:0 + field count 10->7 in source
   grep + axioms scratch (separate small file, no # in submission
   copy).

## Rules
- One dispatch per target; parallel across targets is fine
  (separate runners). Never dispatch skeleton/OAI-importing files
  (workflow has no OAI modules).
- Caps frozen; job timeout is headroom, not cap extension.
- Fold slot.log into drafts/ + STATUS/plan/OBLIGATIONS same turn;
  RESULT/EXIT alone is not done without log artefact.
- No commit/push/submit without Jason approval for that action;
  dispatch requires target committed at dispatched head.

## Friction footer
- Trouble: local memory gate never passes (balloon), assembly
  checks queued indefinitely; earlier phi dispatch killed by
  serial concurrency group when later dispatches landed.
- Rule: heavy checks go to GHA per-target parallel; briefs name
  venue + target + acceptance log; bare "check it" returned
  unstaffed. Measure: slot.log EXIT + RSS per dispatch.
