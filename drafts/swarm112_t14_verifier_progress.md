# t14 verifier flushed-progress spec + GHA fold pricing (swarm112, EXECUTE light)

Date: 2026-12-21. Spec only: verifier NOT edited in this lane
(parallel-risk rule), no git/Lean/GHA run. Input:
`drafts/swarm112_t14_shard0_calib.md` — shard0 verify killed
EXIT:124 at 300s, zero partial information (no periodic
progress; failure prints block-buffered when piped and lost
on kill). H2 OPEN; closes=0; labels delta_paid=0
poitou_owed=1 grh=1 unchanged; no margin quotable.

## 1. Patch plan for `drafts/bddf_t14_shards.py` (parent applies)

Scope: `verify_logs` + `records_from_log` call site + one
import + one argparse flag. No change to `verify_record`,
`wit.verify`, counts, W accumulation, dedupe, or the final
RESULT line format (byte-identical; downstream parsers key
on it). Progress lines use a new `PROGRESS` prefix, never
`RESULT`.

1. Imports: add `time` to the stdlib import line.
2. Line buffering belt-and-braces in `main()` before dispatch:
   `sys.stdout.reconfigure(line_buffering=True)` guarded by
   `try/except (AttributeError, ValueError)`. (GHA python
   slot already runs `python3 -u`, heavy-slot.yml:160, so
   buffering only bites local piped runs — the calib case.
   Explicit `flush=True` below makes it moot everywhere.)
3. Parse phase is currently silent too (all 32 logs parsed
   and deduped before first verify; 348145 alpha polys).
   In `verify_logs`, iterate paths with index and after each
   file print flushed:
   `PROGRESS parse file=<i>/<n> recs_so_far=<m> elapsed_s=<t>`
   Then after dedupe, flushed:
   `PROGRESS verify_start logs=<n> records=<uniq> dupes_dropped=<d>`
4. Verify loop: enumerate; every `progress_every` records
   (new flag `--progress-every`, type int, default 1000;
   0 disables) print flushed:
   `PROGRESS verify done=<i>/<total> verified=<v> rejected=<r> unverified=<u> elapsed_s=<t> ms_per_rec=<x> eta_s=<y>`
   with `ms_per_rec`/`eta_s` from verify-phase elapsed only
   (exclude parse), eta = (total-done)*elapsed/done.
   At >21.18ms/rec, 1000-record cadence = one line per
   >21s: negligible I/O, and any ceiling kill then yields
   exact done/total, running rejected count, and exact
   ms/rec — the three numbers the EXIT:124 calib lacked.
5. Failure prints (`{status} p=... why=...`): add
   `flush=True`, format unchanged.
6. Final RESULT print: add `flush=True`, format unchanged.

Acceptance tests for the applying lane (cheap, no full run):
- Truncated-log kill test: head of banked shard0 log with
  2001 PAIRED lines, `timeout 10 python3 drafts/bddf_t14_shards.py
  --verify-log <tmp>` piped to a file; assert >=1 PROGRESS
  line present after kill and verified+rejected+unverified
  == done on the last PROGRESS line. (Pre-patch this yields
  empty stdout — the calib failure mode, reproduced.)
- `--self-test` still pass (toy shards; PROGRESS lines in
  its verify_logs call are inert; assert RESULT unchanged).
- Mutation set in self_test unchanged (5 rejected).

Explicitly out of scope: checkpoint/resume (shard-granular
file list already gives resume at shard granularity, §2B),
verifier optimisation of the deg-27 norm path (new code,
price separately), any B0/A/ceiling change.

## 2. GHA fold pricing

Known: shard0 14165 rec, >300s local ⇒ >21.18ms/rec local;
full fold 348145 rec ⇒ serial aggregate CPU >7373s
(>2.05h) local-equivalent. Upper end unknown: if shard0
needs the full suggested 900s ceiling, 63.5ms/rec ⇒
aggregate up to ~6.1h. GHA runner per-core speed vs this VM
unmeasured — do not assume faster; calibrate on GHA itself.
All 32 banked logs present locally
(`drafts/banked_t14_shard{0..31}/slot.log`, producer
paired 10188..14165/shard, skipped=0); precondition for any
GHA option: parent confirms banked logs are on the
dispatched ref (slot.log `head:` line + RESULT records=
count is the check; wrong-ref = vacuous).

**Concurrency catch (priced, load-bearing):** heavy-slot
concurrency group is `heavy-slot-<kind>-<target>`
(heavy-slot.yml), args not in the group. 32 dispatches of
kind=python target=drafts/bddf_t14_shards.py with different
`--verify-log` args therefore QUEUE serially
(cancel-in-progress: false), wall = aggregate >2.05h,
not parallel. Parallel per-shard needs distinct targets
(32 thin wrappers) or a workflow group change — parent
decision, not assumed here.

Options (caps: producer cap900/shard spent; verifier fold
ceiling is parent-priced per swarm112_t14_next, B0 frozen):

- **A. Single GHA slot, full fold.**
  `kind=python target=drafts/bddf_t14_shards.py
  args="--verify-log drafts/banked_t14_shard*/slot.log"`
  (shell glob expands in workspace), `--ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
  Wall = aggregate: >2.05h local-equiv, up to ~6.1h at the
  900s-shard0 bound — but job `timeout_minutes` max is 350
  (5.83h), so A is infeasible at the pessimistic end
  (needs <=60.3ms/rec on GHA) and a timeout wastes the
  whole run (progress lines salvage pricing + partial
  rejected count, not W). Price: 1 dispatch, inner_timeout
  ~18000 / timeout_minutes ~320 if parent accepts the risk.
  Not recommended before calibration.
- **B. Per-shard parallel, 32 slots (recommended).**
  Each shard 10188..14165 rec; per-shard wall >216..300s
  local-equiv, <=900s if shard0 calibrates inside cap900.
  Wall = max shard (shard0), aggregate CPU same >2.05h.
  Each slot mirrors producer caps exactly:
  inner_timeout_seconds=900, timeout_minutes=30.
  Cost: 32 dispatches + distinct-target mechanism (wrappers
  or workflow group edit; wrapper = ~5 lines calling
  verify_logs on one banked log — new files, parent lane).
  Cross-shard dedupe loss is vacuous: shard prime ranges
  (lo,hi] partition (0,5e6] disjointly, so no (p,r) can
  repeat across shards; parent asserts producer RESULT
  ranges + records sum = 348145, requires 32/32 shard
  RESULT pass=1 rejected=0, sums W (float order noise
  below 4dp quote). Resume = redispatch failed shards only.
- **C. Same-target queue (no new files).** 32 dispatches as
  B but target identical ⇒ serial queue, wall >2.05h
  aggregate, each slot still cap900/30min, resume per
  shard. Strictly worse wall than B, zero code; fallback
  if wrappers/workflow edit are refused.
- **D. Chunked 8 slots x 4 shards** (~43518 rec/slot):
  wall >922s, up to ~46min at 63.5ms/rec; still needs
  distinct targets to parallelise. Dominated by B unless
  dispatch count is the constraint.

Sequencing (no wasted work): apply §1 patch + acceptance
tests → dispatch shard0 alone on GHA (kind=python,
inner 900, timeout_minutes 30): this is simultaneously the
exact GHA ms/rec calibration AND shard0 of option B →
if pass=1 inside 900s, dispatch remaining 31 (B) at known
price; if shard0 EXIT:124 on GHA with PROGRESS rate
implying >900s/shard, stop and reprice (optimisation or
Jason decision) — do not raise caps in-lane. Then W_S
scorer + labelled margins per swarm112_t14_next stage 2.
Stage 2 gate unchanged: pass=1 rejected=0 not yet
established for any shard.

## RESULT

RESULT swarm112_t14_verifier_progress spec_only=1 verifier_edited=0 patch=progress_every1000_flushed_plus_parse_progress_plus_line_buffering RESULT_format_unchanged=1 calib_shard0_rec=14165 wall_gt300s per_rec_gt21.18ms aggregate_cpu_lb_gt7373s_gt2.05h gha_concurrency_group=kind_plus_target_args_excluded same_target_32slots_serial=1 recommend=patch_then_GHA_shard0_calib_cap900_then_optionB_32parallel_distinct_targets single_slot_fold_risk=timeout_max350min_infeasible_if_gt60.3ms_per_rec next=parent_apply_patch_and_price_wrappers delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: EXIT:124 calib yielded zero partial data because
  verifier prints nothing until completion and buffers
  failures. Rule (now spec'd §1): every long verifier
  prints flushed PROGRESS every N records with running
  counts + rate; ceiling expiry must still price the fold.
- Trouble: heavy-slot concurrency group excludes args, so
  the obvious "32 parallel verify dispatches" silently
  serialises. Rule: dispatch cards for parallel same-file
  slots state the concurrency-group key and how targets
  differ, or label the wall serial.
- Measure: next t14 artefact = patched verifier + GHA
  shard0 RESULT with exact ms/rec; no further t14 pricing
  sheets until then (carried from calib lane).
