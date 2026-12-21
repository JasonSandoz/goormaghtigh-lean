# swarm94 1/10 — t12 shard0 precheck: DO NOT DISPATCH, run already exists

Scope ONLY this file. No Lean/git/heavy/dispatch run here.
Method: light `gh run list --workflow heavy-slot.yml --limit 60` +
`gh run view --log` target/RESULT/EXIT grep on the runs adjacent to /
newer than the swarm92 shard range. Source brief:
`drafts/swarm93_t12_delta_next.md` (which asked parent to confirm no
out-of-range shard-0 run before dispatching).

## Verdict: shard 0 already ran, EXIT:0 — dispatch would be a duplicate

- **Run 50859032362**, created 2026-12-21T17:33:09Z, completed/success.
  It sits immediately **below** the swarm92 range start
  (50859041304 = shard 1), which is why swarm92/swarm93 read it as
  missing: shard 0 was dispatched first, shards 1–15 after it.
- Log lines verbatim:
  - `target: drafts/bddf_t12_prod_shard0.gp`
  - `EXIT:0`
  - `RESULT bddf_t12_production_gp shard=0 lo=0 hi=125000 primes=11730 candidates=11635 reduced=11635 skipped=0 elapsed_ms=37279 delta_paid=0 grh=1`
- primes=11730 matches the swarm93 prediction exactly
  (π(125000)−4 excluded {2,3,131,1093}); elapsed 37.3 s, in line with
  siblings 1–15 (32–56 s); skipped=0, delta_paid=0 grh=1 as labelled.
- Neighbouring runs checked, none is another shard 0:
  50859007382 (17:33:02Z, completed/failure, guard `test -f` exit 2,
  no RESULT — a refused dispatch just before the successful one);
  50859597247 = `drafts/bddf_t9_reduction2.gp` EXIT:0;
  50860145612 (newest, 17:38:58Z) = `drafts/bddf_t9_pairing.gp`
  EXIT:0. No heavy-slot run in progress/queued at check time.

## Coverage consequence: 16/16 shards now accounted for

- Shards 0–15 all landed EXIT:0; union = (0,2000000] contiguous,
  no gap, no duplicate.
- Σprimes = 137199 + 11730 = **148929** = π(2e6) − 4 excluded.
  Σcandidates = Σreduced = 137357 + 11635 = **148992**, Σskipped = 0.
- Still `delta_paid=0 grh=1`: reduced=candidates is forced under
  asserted clgp=1; payload is the REDUCED alphas, unscored, and no
  slot.logs banked in-tree yet (per swarm93). S_fin 1677323 caveat
  unchanged — scorer drops it, never hand-sum.

## Exact dispatch command (from swarm93) — ready but DO NOT RUN

Cap900/60m frozen sketch cap, verbatim from
`drafts/swarm93_t12_delta_next.md` step 1, kept here only so main
never re-derives it; running it now duplicates run 50859032362
(scorer dedupes (p,r), so harmless to W, pure waste):

```
gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t12_prod_shard0.gp -f inner_timeout_seconds=900 -f timeout_minutes=60
```

Acceptance that command was priced against is **already met** by
50859032362 (EXIT:0 + the RESULT line above).

## Actual next step for main (unchanged from swarm93 steps 2–3)

1. Bank all **16** slot.logs from GHA artefacts into drafts/
   (shard 0 = run 50859032362; shards 1–15 per swarm92 table),
   slot.log only + sha256 per log, delete bundles.
2. Score light/local:
   `python3 drafts/bddf_certified_scorer.py --t12-log <16 banked logs>`
   and read margin/closes_numeric honestly (margin>0 = numeric gate
   only, Poitou + quotient accounting still owed, delta_paid stays 0;
   margin<=0 = priced B0-extension decision for Jason/main, not
   silent escalation, not bnfcertify).

FOLD: a run-range audit that starts at the first *known* shard run
systematically hides the shard dispatched first — before declaring
any shard missing, check the runs immediately below the range start
(and the newest run) by log `target:` line; "15/16 landed, dispatch
the missing one" was one `gh run view` away from a duplicate slot.
