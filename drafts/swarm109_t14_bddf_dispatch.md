# swarm109 — t14 BDDF 32-shard dispatch card (READY, NOT DISPATCHED)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA dispatch in
this artefact. Parent/main dispatches. Source:
`drafts/swarm108_delta_decisions_update.md` item 1 (t14),
`drafts/bddf_t14_shards.py` (generator+verifier, header is the
dispatch spec), `.github/workflows/heavy-slot.yml` (inputs
kind/target/args/env/inner_timeout_seconds/timeout_minutes/oai;
concurrency group `heavy-slot-<kind>-<target>`, so 32 distinct
targets run GHA-parallel, no self-serialisation).

## Frozen parameters (no Jason decision needed at these values)

t14: B=5 slack, d=64, B0=5,000,000, 32 shards, width 156250,
A=B_taper=32.5, ceiling 45.9673. Actual-envelope pricing:
excl-S margin **-0.0706**, incl-S-odd **+2.9419**,
rho_needed=0.9403 — S gain is load-bearing, Poitou debt 3
(quotient/H_known accounting) is on t14's critical path even
on slot success. Priced ~400s/shard (~11k candidates/shard,
t12's measured 37ms/principal) inside **frozen cap900/shard**.
Cap>900, B0>5e6, or a re-shard campaign after shortfall =
named Jason decision; silence = do not run those.

## Preflight (parent, before any dispatch)

1. All 32 shard files + `drafts/bddf_t14_shards.py` must be
   committed AND pushed on the ref below — workflow guard is
   `test -f "$TARGET"` on the checked-out ref, else
   `REFUSE target file not found on this ref` EXIT:2.
   (Verified locally 2026-12-21: 32/32
   `drafts/bddf_t14_shard<K>.gp` present on disk; push state
   not checked here — no git in this lane.)
2. No duplicate dispatch: check `gh run list` for in-flight
   heavy-slot runs with these targets first; concurrency group
   queues (cancel-in-progress: false), it does not dedupe, so
   a double dispatch burns a second full set of slots.
3. Dispatch all 32 in one burst; record each returned run id
   against its shard K immediately (artifact name is
   `heavy-slot-log` for every run — run id is the only key).

## Exact dispatch commands (parent only; K=0..31)

```sh
for K in $(seq 0 31); do
  gh workflow run heavy-slot.yml \
    --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
    -f kind=gp \
    -f target=drafts/bddf_t14_shard${K}.gp \
    -f inner_timeout_seconds=900 \
    -f timeout_minutes=30
done
```

Per-shard expansion, e.g. K=0 (identical shape K=1..31, only
the target suffix changes):
`gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t14_shard0.gp -f inner_timeout_seconds=900 -f timeout_minutes=30`

No `args`, no `env`, no `oai` (gp kind; defaults ""/""/false).
`inner_timeout_seconds=900` is the frozen cap;
`timeout_minutes=30` covers apt pari-gp install + 900s inner
+ artifact upload with headroom, and is not a cap raise.

## Shard list (partition of (0,5e6], width 156250, asserted in generator)

| K | primes (lo,hi] | target |
|---|---|---|
| 0 | (0,156250] | drafts/bddf_t14_shard0.gp |
| 1 | (156250,312500] | drafts/bddf_t14_shard1.gp |
| 2 | (312500,468750] | drafts/bddf_t14_shard2.gp |
| 3 | (468750,625000] | drafts/bddf_t14_shard3.gp |
| 4 | (625000,781250] | drafts/bddf_t14_shard4.gp |
| 5 | (781250,937500] | drafts/bddf_t14_shard5.gp |
| 6 | (937500,1093750] | drafts/bddf_t14_shard6.gp |
| 7 | (1093750,1250000] | drafts/bddf_t14_shard7.gp |
| 8 | (1250000,1406250] | drafts/bddf_t14_shard8.gp |
| 9 | (1406250,1562500] | drafts/bddf_t14_shard9.gp |
| 10 | (1562500,1718750] | drafts/bddf_t14_shard10.gp |
| 11 | (1718750,1875000] | drafts/bddf_t14_shard11.gp |
| 12 | (1875000,2031250] | drafts/bddf_t14_shard12.gp |
| 13 | (2031250,2187500] | drafts/bddf_t14_shard13.gp |
| 14 | (2187500,2343750] | drafts/bddf_t14_shard14.gp |
| 15 | (2343750,2500000] | drafts/bddf_t14_shard15.gp |
| 16 | (2500000,2656250] | drafts/bddf_t14_shard16.gp |
| 17 | (2656250,2812500] | drafts/bddf_t14_shard17.gp |
| 18 | (2812500,2968750] | drafts/bddf_t14_shard18.gp |
| 19 | (2968750,3125000] | drafts/bddf_t14_shard19.gp |
| 20 | (3125000,3281250] | drafts/bddf_t14_shard20.gp |
| 21 | (3281250,3437500] | drafts/bddf_t14_shard21.gp |
| 22 | (3437500,3593750] | drafts/bddf_t14_shard22.gp |
| 23 | (3593750,3750000] | drafts/bddf_t14_shard23.gp |
| 24 | (3750000,3906250] | drafts/bddf_t14_shard24.gp |
| 25 | (3906250,4062500] | drafts/bddf_t14_shard25.gp |
| 26 | (4062500,4218750] | drafts/bddf_t14_shard26.gp |
| 27 | (4218750,4375000] | drafts/bddf_t14_shard27.gp |
| 28 | (4375000,4531250] | drafts/bddf_t14_shard28.gp |
| 29 | (4531250,4687500] | drafts/bddf_t14_shard29.gp |
| 30 | (4687500,4843750] | drafts/bddf_t14_shard30.gp |
| 31 | (4843750,5000000] | drafts/bddf_t14_shard31.gp |

Each shard: `default(parisize,2e9)` before bnfinit,
bnfinit(g,1) assert clgp=1 cyc=[] fu=13 else ABORT RESULT,
S primes 2,3,487 skipped (free W_S, double-count guard),
PAIRED records e=0 with exact alpha witness, heartbeat every
2000 primes.

## Acceptance (per shard, all required; producer counts never scored)

Download per run into its own dir, e.g.
`gh run download <run_id> -n heavy-slot-log -D drafts/banked_t14_shard<K>/`
then in that `slot.log`:

1. `EXIT:0` present (workflow appends it; missing EXIT =
   slot failure, not a pass).
2. Exactly one
   `RESULT bddf_t14_pairing_gp shard=<K> lo=<lo> hi=<hi> primes=… candidates=… paired=… skipped=… B0=5000000 elapsed_ms=… delta_paid=0 grh=1`
   with lo/hi matching the table. Missing RESULT = GP
   false-green = shard failure even at EXIT:0.
3. No `ABORT` in the RESULT (clgp/cyc/fu mismatch), and
   `stage bnfinit_done clgp=1 cyc=[] fu=13` present.
4. `head:` line in slot.log = the pushed head dispatched;
   `target:` = that shard's path. Mismatch = wrong-ref run,
   discard.
Campaign acceptance: 32/32 shards accepted as above before
any margin is quoted. A partial set scores nothing (weight
is over the full (0,5e6] partition; missing shard = missing
primes, rho<1 by construction).

## Scorer fold plan (after 32/32 acceptance)

1. Exact-verify all records, dedupe (p,r) across shards:
   `python3 drafts/bddf_t14_shards.py --verify-log drafts/banked_t14_shard*/slot.log`
   Acceptance: `RESULT bddf_t14_shards_verify … rejected=0
   unverified=0 pass=1 W_S_and_scorer_owed=1 delta_paid=0`.
   Any rejected/unverified record = STOP, diagnose before
   scoring (witness shape or S double-count), never drop-and-
   score silently. Verifier checks p prime <=B0, p not in
   S_fin, g(r)=0 mod p, alpha integral, alpha in (p,z-r),
   |N(alpha)|=p exact — no bnf trust.
2. W_S + ceiling scorer (owed step, verifier does not do it):
   W_S lower bound from odd S ideals p=3,487 at B0=5e6
   (S classes vanish in Cl_S quotient L), same plateau
   A=B_taper=32.5. Then quote BOTH, always labelled:
   excl-S margin = W_paired_plateau − 45.9673;
   incl-S-odd margin = W_paired_plateau + W_S − 45.9673.
   Expected ≈ −0.0706 / +2.9419 at rho≈1; report realised
   rho = W_paired / priced W alongside.
3. State after a pass: t14 numeric-only at best,
   `poitou_owed=1 delta_paid=0 grh=1`, and because S gain is
   load-bearing, Poitou debt 3 joins debts 4–5 on t14's path
   (unlike t10/t11/C13 excl-S). No GRH label moves, no leaf
   closes, on shard success alone. Bank all 32 slot.logs +
   verifier RESULT + scorer RESULT in drafts/ with run ids.

## Abort criteria (pre-registered; caps frozen)

- Any shard EXIT:124 (cap900 expiry): do NOT re-dispatch at
  higher cap, do NOT re-shard finer on silence — both are
  Jason decisions. Report shard K, last heartbeat p/cand/
  paired/elapsed from slot.log (prices the overrun), campaign
  held at partial.
- Any shard ABORT (clgp≠1 / cyc≠[] / fu≠13): STOP campaign
  fold; ambient field data contradicts
  `drafts/t14_selmer_fast_v3.json` — re-derive before any
  rerun; remaining shards may finish but score nothing.
- EXIT:2 REFUSE (target not on ref): preflight failure, fix
  push state and re-dispatch only the refused shards at the
  same frozen parameters (not a cap/B0 change).
- Margin ≤0 incl-S at rho≈1 (32/32 accepted, verified):
  plateau at B0=5e6 is dead for t14 per swarm108
  pre-registration; no silent B0 raise — B0>5e6 campaign is
  a named Jason decision priced from the realised slope.
- Verifier rejected>0 or unverified>0: no margin quote until
  every record is explained; a systematic rejection pattern
  (e.g. coord_outside SKIP surge, skipped≫0) kills the
  clgp-trivial pairing shape, not just the margin.
- Duplicate/extra runs discovered: score only the recorded
  run-id set, one per shard; extras are waste, never merged
  (dedupe is a guard, not a merge licence).

RESULT swarm109_t14_bddf_dispatch dispatched=0 shards=32_ready_on_disk B0=5000000 cap900_frozen timeout_minutes=30 ref=Goormaghtigh.goormaghtigh_conjecture.R1.H2 kind=gp acceptance=EXIT0+RESULT+32of32 scorer=verify_log_then_WS_inclS_labelled expected_exclS=-0.0706_inclS=+2.9419 delta_paid=0 grh=1 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: dispatch spec lived only in the generator header
  (`bddf_t14_shards.py`) while the decision sheet quoted the
  price; a dispatcher reading either alone misses half the
  contract (push-state guard, S-labelling, abort readings).
  Rule: every ready-to-dispatch campaign gets one card
  joining exact commands + acceptance + scorer + abort, and
  the decisions sheet links it instead of restating numbers.
- Trouble: artifact name `heavy-slot-log` is identical for
  all 32 runs, so run-id→shard mapping exists only at
  dispatch time; losing it makes 32 logs unassignable except
  by parsing RESULT shard=K. Rule: record run ids per shard
  in the dispatch turn, download into per-shard dirs.
- Measure: next t14 artefact is 32 run ids + 32 slot.log
  RESULT/EXIT lines, then one verifier RESULT; 0 further
  t14 dispatch/pricing sheets until those land.
