# swarm130 t15-shards-script — bddf_t15_shards.py written, toy prime verified

Date: 2026-12-22. Read `drafts/swarm129_delta_t15_pairing.md`
(dispatch spec) + `drafts/bddf_t14_shards.py` (port source) +
`t15_selmer_fast_v3.json`. Wrote `drafts/bddf_t15_shards.py`;
ran `--check` and `--self-test` (toy-verify ONE prime only,
p=19). No production shard emitted (0 `bddf_t15_shard*.gp` in
drafts/), no full run, no GHA, no Lean, no git. Caps frozen:
cutoff 1e6 inside envelope B0=3e6/cap900, no raise.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. This is dispatch-ready tooling, not a certificate.

## What the script does (t14 port, t15 tuple asserted)

Whole tuple asserted in-code against the export on every run:
t=15, n=29, threshold=12, kerDimUpper=5, slack B=7, d=256,
index=49152=2^14*3, S_fin=[2,3,3559559,338336653,43188611737,
3606249139079], clgpOrder=1, clgpCyc=[], fuCount=14,
log|D_K|=138.2965. Scoring tuple: A=58, B_taper=60,
ceiling=48.2885, W_S(p=2,3)=6.1000125633, need_nonS=42.1885,
pairing cutoff=1,000,000 (subset of frozen envelope
B0=3,000,000, same f; priced W_deg1=44.6746, margin incl-S
+2.4861, 78,490 candidates per swarm129).

- Emit (default, refuse-overwrite): 16 GP shards
  `bddf_t15_shard<k>.gp`, shard k primes (62500k, 62500(k+1)],
  partition of (0,1e6] asserted. Each shard:
  `default(parisize,2e9)` before `bnfinit(g,1)` with
  g=x^29+4*sum(i=0,28,x^i), abort RESULT if clgp!=1/cyc!=[]/
  fu!=14 (STOP-and-reprice shape, never force e=0), skip
  p in {2,3} (the S primes in range = the index primes;
  big S primes all >1e6), degree-1 roots via factor(Mod(g,p)),
  idealprimedec match (p,z-r), bnfisprincipal, record
  `PAIRED p= r= e=0 alpha=nfbasistoalg(bnf,res[2])`
  (res[2] alone unparseable), heartbeat/2000 primes, RESULT
  `bddf_t15_pairing_gp` last with A/B_taper/ceiling/index
  fields; missing RESULT = slot failure.
- Extension ready, no new script needed if margin < +1:
  `--lo 1000000 --b0 2000000 --nshard 16 --shard-offset 16`
  emits shards 16..31 over (1e6,2e6] (bounds asserted in
  `--check`), priced +2.70 weight, still inside B0=3e6.
  Bounds guard asserts lo<b0<=3000000 always.
- Verifier: `--t 15 --index 49152 --verify-log FILE...`
  (t/index asserted in main; a wrong index aborts before any
  record is read — tested `--index 2048` -> AssertionError,
  EXIT:1, instead of swarm129's all-UNVERIFIED trap, since
  bddf_prime_witness defaults index only for t=12). Exact via
  `bddf_prime_witness.verify(t=15,index=49152)`: p prime
  <=cutoff, p not in S_fin (double-count guard, checked before
  the index test so p=2,3 are REJECTED not UNVERIFIED),
  g(r)=0 mod p, alpha integral, alpha in (p,z-r),
  |N(alpha)|=p. Dedupe (p,r); W_paired at (58,60) from
  VERIFIED records only; RESULT prints margin_incl_S =
  W_paired + 6.1000125633 - 48.2885 and margin_ge_1 whole.
  Exit 0 = integrity (every deduped record VERIFIED); the
  >=+1.0 margin acceptance applies only to the full deduped
  16-shard set, so per-shard verifies pass integrity with
  margin_ge_1=0 by design. Standalone equivalent documented
  in-script: `bddf_prime_witness.py --t 15 --index 49152`.

## Toy verification (one prime only)

`--self-test`: p=19 is the sole-root toy (roots of g30 mod 19
= [17], asserted in-code; 19 not in S_fin, 49152 mod 19 != 0).
Emitted a 1-prime toy shard (18,19] to a temp dir (refuse-
overwrite checked), ran GP locally: clgp=1, fu=14,
candidates=1, paired=1, skipped=0, RESULT present;
gp_elapsed_s=37.8 locally (bnfinit-dominated on this throttled
host; t14 bnfinit was 3.6-4.3 s on GHA — cap900 per shard has
>5x headroom either way). The single PAIRED record exact-
verified: W_paired(19)=0.6222 at (58,60). Five mutations all
REJECTED: e=1, alpha*2, r+1, p=3 (S prime), alpha=1.
`--check` (export/bounds/params, gp_run=0) also EXIT:0.

Verbatim RESULT lines:

```
RESULT bddf_t15_shards_verify t=15 index=49152 logs=1 records=1 dupes_dropped=0 verified=1 rejected=0 unverified=0 W_paired=0.6222 A=58 B_taper=60 W_S=6.1000125633 ceiling=48.2885 need_nonS=42.1885 margin_incl_S=-41.5663 margin_ge_1=0 lo=0 cutoff=1000000 pass=1 poitou_owed=1 delta_paid=0 grh=1
RESULT bddf_t15_shards check=1 t=15 index=49152 A=58 B_taper=60 ceiling=48.2885 W_S=6.1000125633 need_nonS=42.1885 cutoff=1000000 B0_envelope=3000000 shards=16 width=62500 extension_bounds_ok=1 gp_run=0 delta_paid=0 grh=1
RESULT bddf_t15_shards self_test=1 toy_prime=19 toy_r=17 toy_paired=1 toy_verified=1 mutations_rejected=5 gp_elapsed_s=37.8 prod_shards=16 cutoff=1000000 A=58 B_taper=60 ceiling=48.2885 index=49152 delta_paid=0 grh=1
```

(margin_incl_S=-41.5663 is the 1-record toy scorer output,
not a lane margin; quoted only to show the scorer fields.)

## Next (main agent, per swarm129 dispatch spec)

1. Emit: `python3 drafts/bddf_t15_shards.py --t 15 --index 49152`
   (16 shards into drafts/), push script+shards under standing
   H2 scope.
2. Dispatch all 16 in parallel per-target:
   `gh workflow run heavy-slot.yml --ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
   -f target=drafts/bddf_t15_shard<k>.gp
   -f inner_timeout_seconds=900 -f timeout_minutes=30`
   Require RESULT+EXIT in each slot.log; wrong-ref = vacuous.
3. Verify per shard then deduped whole:
   `python3 drafts/bddf_t15_shards.py --t 15 --index 49152
   --verify-log <slot logs...>`. Acceptance: verified
   margin_incl_S >= +1.0 (priced +2.4861). Margin in [0,+1)
   or negative -> extension shards 16..31 as above, same
   caps, no new decision. bnfinit ABORT on any shard -> STOP,
   reprice non-principal shape.
4. On pass: t15 joins t10/t11/t12/C13/t14 as BDDF numeric
   gate closed incl-S; delta_paid stays 0 until Poitou
   formalisation/Lean consumption. No Jason decision owed.

RESULT swarm130_t15_shards script=drafts/bddf_t15_shards.py port_of=bddf_t14_shards t=15 n=29 index=49152 A=58 B_taper=60 ceiling=48.2885 W_S=6.1000125633 need_nonS=42.1885 cutoff=1000000 B0_envelope=3000000 shards=16 width=62500 clgp=1 fu=14 skip_S_in_range=2,3 verifier_t_index_asserted=1 wrong_index_guard_tested=1 extension_emit_ready=1 check=1 self_test=1 toy_prime=19 toy_r=17 toy_paired=1 toy_verified=1 mutations_rejected=5 gp_elapsed_s=37.8 prod_shards_emitted=0 full_run=0 gha=0 git=0 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 jason_decision_owed=0
EXIT:0

## Friction footer

- Trouble: t14 self-test ran toy shards over all primes <=200;
  at n=29 with local bnfinit ~38 s that shape wastes minutes
  and verifies dozens of primes nobody asked for. Rule: toy
  lanes verify exactly one prime (sole-root p=19, root list
  asserted in-code) in a (p-1,p] shard; breadth comes from
  the dispatched shards, not the self-test.
- Trouble: verifier index trap (default only for t=12) would
  surface only after 16 shards land, as all-UNVERIFIED.
  Rule: (t,index) are asserted CLI args in the shard script
  itself and the wrong-index abort is exercised in the same
  lane that writes the script, not discovered at scoring.
- Trouble: per-shard verify exit code vs margin acceptance
  conflated in t14 shape (pass=all-verified). Rule: integrity
  exit and margin_ge_1 are separate RESULT fields; margin
  acceptance is stated for the full deduped set only, in the
  docstring and the dispatch spec.
- Measure: next t15 delta artefact is 16 shard RESULTs +
  deduped verifier margin; 0 further script/pricing sheets
  for this lane.
