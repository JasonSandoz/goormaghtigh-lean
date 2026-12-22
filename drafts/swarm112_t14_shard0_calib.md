# t14 shard0 verifier calibration (swarm112, EXECUTE light)

Date: 2026-12-21. Scope: shard0 only, per
`drafts/swarm112_t14_next.md` stage 1. No git/Lean/GHA.
Ceilings frozen; this lane's binding timeout was 300s
(parent-set), tighter than the 900s ceiling suggested in
swarm112_t14_next — not raised in-lane. H2 OPEN; closes=0,
nothing uploadable, no margin quotable from this run.

## Run

Command (exact, from repo root):

```
timeout 300 python3 drafts/bddf_t14_shards.py --verify-log drafts/banked_t14_shard0/slot.log
```

Input: `drafts/banked_t14_shard0/slot.log` (7.8MB), producer
line `RESULT bddf_t14_pairing_gp shard=0 lo=0 hi=156250
primes=14373 candidates=14165 paired=14165 skipped=0
B0=5000000 elapsed_ms=100802 delta_paid=0 grh=1`.

Outcome: killed at the 300s ceiling, EXIT:124, **no verifier
RESULT line emitted**. Stdout was empty; that is NOT evidence
of rejected=0/unverified=0 for the records processed before
the kill — `verify_logs` prints failures as it goes but
Python block-buffers stdout when piped, and the buffer was
lost on timeout-kill. Progress fraction is unknown: the
verifier prints nothing periodic and the final RESULT only
at completion (`drafts/bddf_t14_shards.py` verify_logs).

## Full-fold price (lower bound only)

- shard0: 14165 records, wall >300s ⇒ >21.18ms/record.
- Full fold: 348145 records = 24.578x shard0 ⇒ serial local
  wall **>7373s (>2.05h)**, a strict lower bound (shard0
  completion time unknown, could be up to/over the 900s
  suggested ceiling ⇒ up to >6.1h serial at that bound).
- This already crosses swarm112_t14_next's pre-registered
  "~2h local ⇒ reprice venue before running" trigger, even
  under the most favourable assumption (shard0 finishing
  immediately after 300s). Do NOT launch the serial local
  full fold.

Venue options for parent pricing (no cap raise, no B0 change,
labels delta_paid=0 poitou_owed=1 grh=1 unchanged):
1. GHA kind=python slot over banked logs (spec's named
   alternative); aggregate CPU >2.05h-equivalent, wall set by
   slot parallelism.
2. Per-shard parallel verify (32 shards): aggregate CPU same
   lower bound; wall >300s (shard0 is largest at 14165
   records), exact wall unknown until one shard completes.
3. Parent authorises the spec's original 900s shard0
   calibration ceiling to get an exact per-record cost before
   choosing 1 vs 2 — a parent ceiling decision, not taken
   in this lane (timeout<=300 was binding).
Verifier optimisation (exact deg-27 norm path) is new code,
out of this lane's scope; price separately if wanted.

Stage 2 (full fold + W_S scorer) remains gated: pass=1,
rejected=0 not established for any shard yet.

## RESULT

RESULT swarm112_t14_shard0_calib shard=0 records=14165 wall_gt=300s timeout_ceiling=300 verifier_RESULT=none rejected_unknown=1_buffered_stdout per_record_gt=21.18ms full_fold_records=348145 ratio=24.578 serial_local_wall_lb_gt=7373s_gt2.05h crosses_2h_reprice_trigger=1 next=parent_price_GHA_python_slot_or_per_shard_parallel_or_900s_calibration delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:124

## Friction footer

- Trouble: parent timeout (300s) and spec ceiling (900s)
  disagreed; the tighter bound silently converted a
  calibration into a lower-bound-only result. Rule: dispatch
  card states one ceiling number, copied from the spec it
  cites, or explicitly flags the override as intentional.
- Trouble: verifier has no progress output and buffered
  failure prints, so a timeout yields zero partial
  information (no records-done, no rejected count). Rule:
  long verifiers print flushed progress every N records
  (e.g. 1000) with running verified/rejected counts; then
  any ceiling expiry still prices the full fold exactly.
- Trouble: `/usr/bin/time` and `bc` absent on this host; first
  timed attempt died EXIT:127 before the verifier started
  (disclosed, not counted). Rule: use shell `date +%s`
  arithmetic / python timing in dispatch cards, not
  `/usr/bin/time`/`bc`.
- Measure: next t14 artefact is a completed single-shard
  verifier RESULT (any venue) giving exact ms/record, then
  the priced full fold; no further t14 pricing sheets until
  then.
