# swarm125 t12 wrapper — E1 backstop + E2 peak verifier hook (B3)

Date: 2026-12-22. FAST implement + `--self-test` dry-test only: no
full run, no GHA, no git. H2 OPEN, span 5/7 gap 2, GRH=1,
`delta_paid=0`, `closes=0`, caps frozen. Input:
`drafts/swarm123_t12_fold_audit.md` B3 (+ fix-path step 4),
`swarm117_t12_f5_fixed.md` R9/R10, sign-off E1/E2/H2/nits-D,
`swarm122_t12_p2.md` dispatch core, pilot as patched by swarm124
(HIT carries `candidate_ref=P2:<index>`).

## Verdict first

**B3 closed as code; dispatch still gated.** `drafts/t12_p2_wrapper.py`
(sha256 `9df9bf18…add67b`) implements the E1 process-group backstop
with the exact-field `wrapper_kill` record and the E2/R10 peak
verifier hook with exact-field `wrapper_unverified`; self-test
17/17 PASS (4.8s), incl. the pilot's own `--self-test` through the
wrapper. This does **not** make `fold_ok=1`: B1 signature, B2
dispatch-spec fold, B7 nits-D text remain main/other-lane items,
and no t12 verifier script exists yet for the hook to call.

## What it does

- **Producer (R9/E1).** Spawns `t12_p2_pilot.py --run` (forwards
  `--start-index/--banked-e-type/--ratification`; pilot's substring
  gate still applies) in its own session/process group, streams
  every line verbatim to stdout + optional `--log` (flush per
  line; existing log path refused, EXIT:2 — never mix segments).
  Backstop at 450s from spawn epoch (monotonic; spawn precedes
  pilot start, so never later than pilot-epoch+450s): SIGTERM to
  the whole group incl. PARI child, 5s grace, SIGKILL sweep of
  the group (covers TERM-ignoring grandchild after leader death).
  Occupancy only; counted prefix derives from PROGRESS under R6.
- **`wrapper_kill` exact:** `record=wrapper_kill lane=P2
  segment_start_index=<start> lane_base=0 stop=backstop_kill
  elapsed_s=<ceil> overrun_s=max(0,elapsed_s-300) GRH=1
  delta_paid=0 closes=0` — field set/order pinned, `lane` per
  nits-D, no counters, no `log_asserts_ok`, not a RESULT.
  `elapsed_s` = ceiling to record emission after reap (true
  occupancy incl. grace; judgement pin, header-flagged).
- **Verifier hook (R10/E2, peak-10).** Each HIT spawns the
  `--verifier-cmd` immediately in its own process group, producer
  never paused; one verifier at a time, queued
  second-distinct-`e_type` first (e_type = queue order only,
  never forwarded); dedup by exact `u` before spawn (duplicates
  spawn nothing, `also_refs` as pass-through env metadata if known
  at spawn, else merge alias inheritance); no spawn after two
  distinct e-types verifier-confirmed. Inputs `u,v,candidate_ref,
  sha256` only (H2): `{u} {v} {candidate_ref} {sha256}`
  substitution (shlex-quoted) + `T12_U/T12_V/T12_CANDIDATE_REF/
  T12_SHA256` env; coords never passed. Hard 300s group kill, no
  450s extension, no retry; queue drained after producer ends
  (separate E2 occupancy). `--verifier-manual` alternative: main
  spawns R10 itself off HIT lines, wrapper emits no extra record.
  `--run` refuses (EXIT:2) without exactly one verifier choice.
- **`wrapper_unverified` exact:** `record=wrapper_unverified
  lane=verifier candidate_ref=<ref> u=<u>
  verdict=unverified_timeout|unverified_crash elapsed_s=<ceil>
  overrun_s=max(0,elapsed_s-300) GRH=1 delta_paid=0 closes=0`
  (overrun normally 0, nits-D; no `log_asserts_ok`/coords/e_type).
  Authored only when the verifier emitted no RESULT; a verifier
  RESULT passes through verbatim and stands.
- **Caps frozen:** no CLI override for 450s/300s (unknown-flag
  refusal self-tested); seconds-scale values exist only as
  internal parameters in `--self-test`. Exit codes (judgement
  pin): 0 clean, producer code propagated, 124 backstop, 3
  producer-clean-but-unverified, 2 refusal, 128+signum on
  wrapper SIGTERM/SIGINT (both groups killed, no record invented).

## Self-test (only mode run)

`python3 drafts/t12_p2_wrapper.py --self-test` → 17/17 PASS,
EXIT:0, 4.8s: normal passthrough/exit; pilot `--self-test` via
wrapper; backstop exit 124 + grandchild dead + TERM-ignoring
grandchild SIGKILL-swept; `wrapper_kill` exact fields/values/no
RESULT; verifier timeout → exact `wrapper_unverified`
(`unverified_timeout`), producer RESULT precedes it (not paused);
verifier crash → `unverified_crash`; verifier success + dedup by
`u` (spawned `P2:5,P2:7` only, duplicate `P2:6` suppressed) + H2
env; queue second-distinct-e first; `--run` without verifier
choice and cap-override both refused EXIT:2. Untested by design:
real 450s/300s waits, real HIT/verifier pair (no verifier script
exists), PARI-child orphan under real pilot load.

## Dispatch shape for main (after sign-off + fold_ok=1)

```bash
cd ~/workspace/goormaghtigh-lean && python3 drafts/t12_p2_wrapper.py \
  --run --start-index 0 --log drafts/t12_p2_pilot_run.log \
  --verifier-cmd '<R10 verifier cmd with {u} {v} {candidate_ref} {sha256}>' \
  --ratification '<main sign line>'; echo EXIT:$?
```

RESULT swarm125_t12_wrapper wrapper=drafts/t12_p2_wrapper.py wrapper_sha256=9df9bf18b78e54993762bf792aa408d80ef957177aa5960d2f4c781b7fadd67b B3=closed_as_code pg_kill=TERM_grace5_KILL_sweep backstop_s=450 wrapper_kill_exact_fields=lane_segment_start_index_lane_base_stop_elapsed_overrun_GRH_delta_paid_closes peak_verifier_hook=1 verifier_cap_s=300_hard wrapper_unverified_exact=1 dedup_by_u=1 second_distinct_e_first=1 H2_inputs_only=1 cap_override_refused=1 self_test=17of17_EXIT0_4.8s pilot_self_test_via_wrapper=EXIT0 full_run=0 fold_ok=still0_B1_B2_B7_owed verifier_script=absent span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: exact-field sets live in f5_fixed prose (R9/R10), the
  B3 summary, and nits-D in three files; field order and the
  `lane` pin had to be assembled across them (same fold-surface
  friction swarm123 flagged).
- Guessed: judgement pins where spec is silent — exit codes
  (124/3/2), `elapsed_s` at record emission after reap, 5s grace,
  spawn-epoch (conservative vs pilot epoch), `--verifier-manual`
  as the explicit no-hook choice, `also_refs` env pass-through.
  All header-flagged for main to ratify or override at fold.
- Rule that would help: wrapper/verifier record specs ship as a
  literal template line (field order + value sources) in the
  ratified text, so implementers copy rather than reconstruct;
  and a HIT-emitting producer lane should name its verifier
  command contract in the same artefact.
