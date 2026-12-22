# t14 GHA shard0 calibration dispatch spec (swarm112, EXECUTE light)

Date: 2026-12-21. Spec only: NOT dispatched in this lane; no
git/Lean/GHA/CAS run, no wrapper file created here (parent
creates/commits/dispatches). Inputs:
`drafts/swarm112_t14_patch_impl.md` (patched verifier,
progress default 1000, observed loaded 2202–5044 ms/rec),
`drafts/swarm112_t14_verifier_progress.md` §2 (concurrency
catch, sequencing), `drafts/swarm112_t14_shard0_calib.md`
(local EXIT:124 at 300s, 14165 rec), `drafts/swarm112_t14_next.md`
(ceilings/kill criteria). H2 OPEN; closes=0; delta_paid=0
poitou_owed=1 grh=1 unchanged; no margin quotable from this
spec or from a partial (timeout) calibration.

Purpose, exactly one slot: measure the exact GHA ms/rec of
the patched verifier on shard0 (14165 rec, largest shard)
inside frozen cap900, and — only if it completes pass=1 —
bank shard0 of the 32-shard per-shard verify fold. This slot
is a calibration first; do NOT dispatch shards 1..31 (or any
full-fold slot) until its acceptance branch below is read.

## Pre-registered expectation (so timeout is not a surprise)

Completion inside cap900 needs verify rate
<= 900000/14165 = 63.5 ms/rec. Patch-impl local rate was
2202–5044 ms/rec under load ~5.5, load-corrected guess
~0.5–1.5 s/rec (explicitly not quotable), i.e. completion
needs GHA ~8–24x faster than that guess; at 0.5 s/rec
shard0 needs ~7080s >> cap900. Timeout branch B is therefore
the likely outcome and is still a successful calibration
(exact GHA rate + running rejected count) provided the
progress cadence below is used. Do not pre-judge, do not
raise the cap to chase completion.

## Distinct target (concurrency, load-bearing)

heavy-slot concurrency group is `heavy-slot-<kind>-<target>`
(args excluded, cancel-in-progress: false). Dispatching
`target=drafts/bddf_t14_shards.py` would queue behind any
other python slot on that file and, repeated per shard,
serialise the fold. Calibration therefore uses a new thin
wrapper as its own target (parent creates this exact file;
it is also the template for shardK wrappers if branch A):

`drafts/bddf_t14_verify_shard0.py`:

```python
#!/usr/bin/env python3
"""t14 BDDF verifier, shard0 only (GHA calibration, cap900).
Distinct heavy-slot target: concurrency group
heavy-slot-python-drafts/bddf_t14_verify_shard0.py.
Hardcoded shard/B0/cadence; no args. delta_paid=0 grh=1."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bddf_t14_shards as m  # noqa: E402

if __name__ == "__main__":
    m.load_export()
    sys.exit(m.verify_logs(
        [Path("drafts/banked_t14_shard0/slot.log")],
        5000000, progress_every=10))
```

Cadence override is deliberate, not the patched default
1000: at the observed ~0.5–1.5 s/rec, 1000-rec cadence
emits its first verify PROGRESS at 500–1500s, i.e. possibly
never inside cap900 — the zero-information EXIT:124 failure
mode again. `progress_every=10` emits every ~5–15s at that
rate (<=~90 lines in 900s) and, if GHA is unexpectedly fast
(<=63.5 ms/rec), <=1416 lines total; I/O negligible either
way, and the last line before any kill prices the fold.
Wrapper changes nothing else: same `verify_logs`, counts, W,
dedupe, RESULT format (byte-identical, patch-impl verified).

## Preconditions (parent, before dispatch)

1. On the dispatched ref, all three present: patched
   `drafts/bddf_t14_shards.py` (`--progress-every` flag),
   `drafts/bddf_t14_verify_shard0.py` (above, verbatim),
   `drafts/banked_t14_shard0/slot.log` (producer RESULT
   shard=0 lo=0 hi=156250 paired=14165 skipped=0
   B0=5000000, EXIT:0). Record the dispatched head SHA;
   slot.log `head:` must equal it (wrong-ref = vacuous,
   discard).
2. Exactly one dispatch; no parallel shard slots, no retry
   in-lane on any outcome (re-dispatch only after parent
   reads the branch below; duplicate same-target dispatch
   queues, it does not replace).
3. Caps frozen: inner 900 / timeout_minutes 30, B0=5000000,
   A=B_taper=32.5, ceiling=45.9673. No cap/B0/plateau change
   in-lane; expiry is a finding.

## Exact dispatch (parent only; NOT run here)

```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=python \
  -f target=drafts/bddf_t14_verify_shard0.py \
  -f args= \
  -f env= \
  -f inner_timeout_seconds=900 \
  -f timeout_minutes=30 \
  -f oai=false
```

Record run id at dispatch. On completion download the
`heavy-slot-log` artifact and bank its `slot.log` verbatim
(suggested `drafts/banked_t14_verify_shard0/slot.log`),
quoting RESULT/EXIT/head/target lines whole in the fold
note. Acceptance is read from that slot.log, never from the
gh run status alone (false-green guard).

## Acceptance (pre-registered branches)

Common to all: slot.log head lines `kind: python`,
`target: drafts/bddf_t14_verify_shard0.py`, `args:` empty,
`head: <dispatched head>`, and
`PROGRESS parse file=1/1 recs_so_far=14165 elapsed_s=<t>`
then `PROGRESS verify_start logs=1 records=14165
dupes_dropped=0`. Any mismatch/missing line = branch D.

- **A. Complete pass.** `EXIT:0` and exactly one verifier
  RESULT: `RESULT bddf_t14_shards_verify logs=1
  records=14165 dupes_dropped=0 verified=14165 rejected=0
  unverified=0 W_paired_plateau=<w> A=32.5 B_taper=32.5
  ceiling=45.9673 B0=5000000 pass=1 W_S_and_scorer_owed=1
  delta_paid=0 grh=1`. Exact GHA rate = last
  `PROGRESS verify` line's `ms_per_rec` (verify-phase;
  done=14160 at cadence 10) cross-checked against
  `elapsed_seconds`/14165 (incl. parse, an upper bound).
  Then, and only then, price shards 1..31 as distinct
  wrapper targets `drafts/bddf_t14_verify_shard<K>.py`
  (same template, shardK log), each cap900/30min in
  parallel: predicted wall_K = records_K x ms_per_rec
  (records_K <= 14165, shard0 largest) must be <=720s
  (80% of cap) for every K, else chunk/reprice instead of
  dispatching. Fold acceptance unchanged: 32/32 pass=1
  rejected=0, records sum 348145, then W_S scorer; shard0
  W alone is not a margin.
- **B. Timeout, priced (likely).** `EXIT:124`, no verifier
  RESULT, but >=1 `PROGRESS verify done=<d>/14165
  verified=<v> rejected=<r> unverified=<u> elapsed_s=<t>
  ms_per_rec=<x> eta_s=<y>` with v+r+u=d. Calibration
  succeeds as pricing: exact GHA rate x ms/rec, shard0
  needs 14165*x/1000 s, full fold aggregate
  348145*x/1000 s CPU. If r=u=0 so far: STOP, dispatch
  nothing further, raise no cap; parent reprices from x —
  verifier optimisation (deg-27 norm path, new code) vs
  sub-shard chunking (chunk <= floor(720000/x) records per
  distinct-target cap900 slot, slots = ceil(348145/chunk))
  vs Jason cap decision. Partial W does not exist (W only
  in final RESULT): no margin, no verified-fraction claim
  beyond v/d as a count.
- **C. Rejection/failure.** `EXIT:1`, or pass=0, or
  rejected>0 / unverified>0 in RESULT or any PROGRESS line,
  or any `REJECTED`/`UNVERIFIED p=...` line: STOP, no fold
  dispatch, diagnose that record first (swarm112_t14_next
  kill criteria); calibration rate is secondary and quoted
  only with the rejection attached.
- **D. Void dispatch.** `EXIT:2`/REFUSE, target/head/args
  mismatch, missing parse/verify_start PROGRESS, zero verify
  PROGRESS lines on EXIT:124 (parse ate the cap or cadence
  override lost), or EXIT:0 without the exact branch-A
  RESULT: calibration inconclusive, discard as evidence
  (not a rate, not a pass); fix ref/wrapper and parent
  decides on a fresh single dispatch.

No branch moves delta_paid/poitou_owed/grh, closes any
curve/leaf, or makes anything uploadable. Stage 2 (W_S
scorer + labelled margins) stays gated on 32/32 verified.

## RESULT

RESULT swarm112_t14_gha_shard0 spec_only=1 dispatched=0 wrapper_created=0 distinct_target=drafts/bddf_t14_verify_shard0.py kind=python ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 inner_timeout_seconds=900 timeout_minutes=30 args_empty=1 progress_every=10_not_default1000 records=14165 complete_needs_ms_per_rec_le63.5 expected_branch=B_timeout_priced_likely accept_A=EXIT0_pass1_verified14165_rejected0_then_31_distinct_wrappers_pred_le720s accept_B=EXIT124_last_PROGRESS_ms_per_rec_stop_reprice_no_cap_raise accept_C=rejected_or_unverified_gt0_stop_diagnose accept_D=head_target_mismatch_or_no_progress_void delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer

- Trouble: patched default cadence 1000, priced from the
  old >21.18 ms/rec bound, silently defeats the calibration
  at the now-observed s/rec rate (first verify line at
  500–1500s vs cap900). Rule: every dispatch card recomputes
  `progress_every x measured ms_per_rec << cap` from the
  latest measured rate and overrides cadence in the wrapper/
  args when the default fails it; state the first-line time.
- Trouble: calibration target = verifier file would queue
  in the kind+target concurrency group and teach the wrong
  template for the 32-shard fold. Rule: calibration slots
  use the exact distinct-target shape the production fold
  will use, so the calibration also validates that shape.
- Measure: next t14 artefact = banked shard0 GHA slot.log
  with branch letter (A/B/C/D) + exact GHA ms/rec; no
  further t14 pricing sheets, and no shard 1..31 dispatch,
  until it lands.
