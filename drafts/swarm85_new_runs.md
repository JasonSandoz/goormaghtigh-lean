# swarm85 10/10 — new runs identification

Checked 2026-12-21 ~09:08–09:11 PST (17:08–17:11Z) via light `gh run view`
(+ `--log` grep) only. No Lean/git/heavy/dispatch. All ten: workflow
`heavy-slot`, event `workflow_dispatch`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Kind/target/args/RESULT/EXIT
from the `Run slot` log header + slot.log echo. Args empty except
50854066306 (`--run-slot`). Cross-checked vs `drafts/gha_results_0907.md`
where overlapping (agrees).

| run | head | kind / target | conclusion | RESULT / EXIT / elapsed | vacuous? |
|---|---|---|---|---|---|
| 50853704748 | e2516a1 | gp `drafts/t18_sgen_valuations.gp` | success | `RESULT t18_valuations rankV=30 kerVdim=18 permBlock=1 unitValsZero=1 decPinned=1`; EXIT:0; elapsed_seconds 0 (wall 0.17s) | No — RESULT present, no missing-file/error; elapsed0 is integer truncation of a genuinely fast Slot V script |
| 50853710976 | e2516a1 | gp `drafts/delta_class_t12_probe.gp` | success | **no RESULT**; `*** user error: gram diag` + `... skipping file 'drafts/delta_class_t12_probe.gp'`; EXIT:0; elapsed 0 (wall 0.04s) | **YES — false green.** Not missing-file (file opened, assert died), but gp exits 0 on user error. Pays nothing; do not quote as success |
| 50853830391 | e5bc2e9 | sage `drafts/coleman_t8_export_fix.py` | failure | no RESULT; `sage: error: unrecognized arguments: -python`; EXIT:2; elapsed 3s | No — honest failure, pre-computation: sage invocation form rejected at this head, exporter never ran |
| 50853836543 | e5bc2e9 | **unknown target**; kind gp\|python (PARI installed, Lean+Sage skipped ⇒ not lean/sage) | **in_progress** at 17:11:37Z, `Run slot` since 17:07:25Z (>4 min) | no RESULT/EXIT yet; log not exposed while in progress, dispatch inputs not in API | Not assessable yet — runtime >4 min rules out elapsed0, but fold nothing until log lands |
| 50853874604 | b7c0f00 | gp `drafts/t11_sgen_valuations.gp` | success | `RESULT t11_valuations rankV=15 kerVdim=11 permBlock=1 unitValsZero=1 decPinned=1`; EXIT:0; elapsed 0 (wall 0.16s) | No — as t18 |
| 50853882643 | b7c0f00 | gp `drafts/t12_sgen_valuations.gp` | success | `RESULT t12_valuations rankV=27 kerVdim=12 permBlock=1 unitValsZero=1 decPinned=1`; EXIT:0; elapsed 0 (wall 0.05s) | No — as t18 |
| 50853889662 | b7c0f00 | gp `drafts/t14_sgen_valuations.gp` | success | `RESULT t14_valuations rankV=33 kerVdim=14 permBlock=1 unitValsZero=1 decPinned=1`; EXIT:0; elapsed 0 (wall 0.11s) | No — as t18 |
| 50853898897 | b7c0f00 | gp `drafts/t3_selmer_fast_v3.gp` | success | `RESULT t3_selmer schemaVersion=2 rank=7 kerDim=1 threshold=0 slack=-1 kerDimUpper=1 gate=FAIL_ker_above_threshold Md0ok=1 kerEqD0=1 certOk=1 certifyMode=2 certifyResult=1 sigma_rank=7/7 cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []] json=drafts/t3_selmer_fast_v3.json`; EXIT:0; elapsed 2s | No — genuine; gate=FAIL is the expected threshold-0 shape (kerDim=1), not a run failure |
| 50854066306 | a550d3c | python `drafts/pronic_topo_dispatch.py --run-slot` | failure (completed 17:10:04Z; was in_progress at first check) | `RESULT pronic_topo upto=9 ok=0/9 fail=quad_ideal_bridge` + `RESULT pronic_topo_dispatch mode=run_slot ok=0 fail=topo`; EXIT:1; elapsed 96s; guard step `target ok` | No — genuine 96s run, honest failure at quad_ideal_bridge build (rc=1) |
| 50854096868 | f77d38d | python `drafts/t9_box_search.py` | success | `RESULT t9_box_search CALIBRATE_OK aux=64 cond_hash=2e91be995e2beee6 D0_pass=all y2_pass=all` + `RESULT t9_box_search SELFTEST_OK cond_hash=2e91be995e2beee6 B1_scanned=6558 B1_sieve_survivors=0 D0_target_mask=0 elapsed=0.01s counts=A-int:2000001,B:6161972`; EXIT:0; elapsed 0 (wall 0.26s); guard `target ok` | No missing-file/vacuous — but scope is CALIBRATE+SELFTEST only; no full-search RESULT claimed in this run |

URLs: https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/<id>
for each id above.

## Vacuous-success check (summary)

- Missing-file: **none** of the nine completed runs. The two newest heads
  (a550d3c/f77d38d) carry the `Guard target exists (test -f)` step and both
  logged `target ok:`; earlier runs predate the guard but every target
  evidently opened (RESULT or in-file error).
- elapsed0: five runs (t18/t11/t12/t14 gp, t9 python) — all carry RESULT
  lines and sub-second wall times, so elapsed_seconds=0 is truncation, not
  vacuity. The one true false green is 50853710976 (delta_class_t12_probe):
  elapsed0 + EXIT:0 + success with **no RESULT** and a gp user error —
  the missing-RESULT check, not elapsed, is what catches it.
- Honest failures: 50853830391 (sage `-python` rejected, EXIT:2 — fix the
  sage invocation form before re-dispatch; current local heavy-slot.yml
  already uses `micromamba run -n sage-env python3`, so re-dispatch must be
  on a head containing that) and 50854066306 (pronic topo, EXIT:1).
- Still live: 50853836543 only. Its kind/target cannot be recovered from
  the API while in progress (inputs not exposed, log withheld); main
  should name it from the dispatch log / re-check on completion.
- Labels carried whole (per gha_results_0907): t11/t12/t14/t18 Slot V =
  s=0 S-unit identification, pays nothing toward δ_class; t3 kerDim=1
  unconditional-shape, closes no leaf. Nothing here moves δ_class,
  Coleman, or pronic past their gates.

FOLD: bank t11/t12/t14/t18 Slot V RESULTs + t3_selmer RESULT (kerDim=1, gate FAIL@threshold0 expected) + t9 CALIBRATE/SELFTEST_OK as genuine (elapsed0 = truncation, RESULT present); mark 50853710976 delta_class_t12_probe VACUOUS false-green (gram diag assert, no RESULT, EXIT:0 masked — fix gram convention, don't drop assert); 50853830391 sage coleman_t8 EXIT:2 (`-python` unrecognized, exporter never ran — re-dispatch only on head with micromamba-python3 sage form); 50854066306 pronic_topo EXIT:1 genuine fail quad_ideal_bridge; 50853836543 still in_progress >4min in Run slot, kind gp|python, target/RESULT unknown — name from dispatch log, fold nothing yet.
Friction: (1) gp EXIT:0-on-user-error again produced a green run with no RESULT (50853710976) — rule stands and is load-bearing: missing RESULT = failure, never quote conclusion/elapsed alone; elapsed0 by itself false-alarms on legit sub-second Slot V scripts, so the check must be RESULT-presence + no `skipping file`/`error` in log. (2) In-progress runs expose neither inputs nor log via gh, so 50853836543 is unidentifiable from outside — smallest rule: dispatch log line (run id + kind/target/args) written at dispatch time, since post-hoc identification of a live run is impossible.
