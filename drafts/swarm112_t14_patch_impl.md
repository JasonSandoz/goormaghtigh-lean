# t14 verifier progress patch — implemented (swarm112 §1 only)

Date: 2026-12-21. Edited `drafts/bddf_t14_shards.py` per
`drafts/swarm112_t14_verifier_progress.md` §1 only. No
git/Lean/GHA. H2 OPEN; closes=0; delta_paid=0 poitou_owed=1
grh=1 unchanged; no margin quotable (§2 GHA pricing NOT
acted on here).

## Patch (all §1 items)

1. `time` added to stdlib import line.
2. `main()`: `sys.stdout.reconfigure(line_buffering=True)`
   guarded `try/except (AttributeError, ValueError)`.
3. `verify_logs(paths, b0, progress_every=1000)` (default
   keeps `self_test` call site unchanged): parse loop prints
   flushed `PROGRESS parse file=<i>/<n> recs_so_far=<m>
   elapsed_s=<t:.1f>` per file; after dedupe flushed
   `PROGRESS verify_start logs=<n> records=<uniq>
   dupes_dropped=<d>`.
4. Verify loop enumerated; every `progress_every` records
   flushed `PROGRESS verify done=<i>/<total> verified=<v>
   rejected=<r> unverified=<u> elapsed_s=<t:.1f>
   ms_per_rec=<x:.2f> eta_s=<y:.1f>`, verify-phase elapsed
   only, eta=(total-done)*elapsed/done. New flag
   `--progress-every` int default 1000, 0 disables
   (`if progress_every and ...`).
5. Failure prints: `flush=True`, format unchanged.
6. Final RESULT print: `flush=True`, format byte-identical
   (verified in 2/5-record runs below). No change to
   `verify_record`, `wit.verify`, counts, W, dedupe.

## Tests (light, local, heavily loaded VM: load ~5.5)

- `py_compile` OK. `--help` shows `--progress-every`.
- Truncated-log kill test, literal spec form (2001 PAIRED
  from banked shard0, `timeout 10`, default cadence, piped
  to file): EXIT:124, stdout non-empty —
  `PROGRESS parse file=1/1 recs_so_far=2001 elapsed_s=0.6`
  + `PROGRESS verify_start ... records=2001` flushed
  pre-kill. BUT no `PROGRESS verify done=` line: first
  1000 records not reached in 10s (nor 100 in 10s, nor 10
  in 20s). Observed rate under load ~2–6 s/rec (5-rec run:
  3439.95 ms/rec; 2-rec: 5044.86), i.e. spec's
  1000-cadence/10s acceptance combo cannot reach a verify
  line at this rate — cadence default kept per spec,
  test adapted:
- Kill test adapted (`--progress-every 1`, timeout 15,
  piped): EXIT:124, 7 PROGRESS lines, last
  `done=5/2001 verified=5 rejected=0 unverified=0
  ms_per_rec=2202.65 eta_s=4396.5`; assert
  verified+rejected+unverified == done PASS.
- 5-record complete run (`--progress-every 1`): pass=1,
  RESULT format unchanged:
  `RESULT bddf_t14_shards_verify logs=1 records=5
  dupes_dropped=0 verified=5 rejected=0 unverified=0
  W_paired_plateau=3.1013 A=32.5 B_taper=32.5
  ceiling=45.9673 B0=5000000 pass=1
  W_S_and_scorer_owed=1 delta_paid=0 grh=1` EXIT:0.
- Full `--self-test`: EXIT:124 at timeout 240 under load
  (toy GP + per-record verify at s/rec; no output — its
  direct `verify_record` loop has no progress, only the
  later `verify_logs` call does). NOT claimed passed.
- Light self-test substitute EXIT:0: toy emit/bounds/
  refuse-overwrite/plateau asserts, `verify_logs` 2-rec
  pass=1 with PROGRESS lines, fast mutations (e=1,
  p=487) rejected=2. Slow `wit.verify` mutations and GP
  toy verify not rerun.

## Caveat for parent (§2 repricing)

Local rate observed here is load-inflated and not
quotable, but even ÷~4 for load it is ~0.5–1.5 s/rec,
far above the >21.18 ms/rec lower bound §2 priced from.
GHA shard0 calibration (cap900) is therefore even more
load-bearing: at 0.5 s/rec a 14165-rec shard needs
~7080s >> cap900. Do not dispatch the 32-shard fold on
§2 prices without that calibration RESULT.

## RESULT

RESULT swarm112_t14_patch_impl patch_applied=1 section1_only=1 progress_every_default=1000 parse_progress=1 verify_start=1 line_buffering=1 failure_flush=1 result_format_unchanged=1 kill_test_default10s_progress_flushed=1 kill_test_verify_line_default=0 kill_test_adapted_every1_assert=1 last_done=5/2001 counts_sum_ok=1 full_self_test=timeout124_load light_self_test=1 observed_ms_per_rec_loaded=2202_to_5044 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: spec acceptance test (1000-cadence, timeout 10)
  unreachable at actual s/rec rate; first verify PROGRESS
  needs ~1000×rate. Rule: kill-test cadence/timeout must
  be priced from measured ms/rec (`progress_every ×
  ms_per_rec << timeout`), and parse/verify_start lines
  are the only guaranteed pre-kill output at default
  cadence — state which line the assert keys on.
- Trouble: full `--self-test` silent for 240s (its direct
  verify loop bypasses verify_logs progress). Rule: long
  self-tests print flushed stage lines, or lanes run the
  light substitute and label full self-test unrun.
- Measure: next t14 artefact = GHA shard0 calibration
  RESULT with exact ms/rec (per §2 sequencing); local
  loaded rates must not price the fold.
