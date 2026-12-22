# swarm131 t16-shards-script — bddf_t16_shards.py written, toy prime verified

Date: 2026-12-22. Read `drafts/swarm130_delta_t16_pairing.md`
(dispatch spec: full B0=6e6, 32 shards, no truncation) +
`drafts/swarm130_t15_shards.md` + `drafts/bddf_t15_shards.py`
(port source) + `t16_selmer_fast_v3.json`. Wrote
`drafts/bddf_t16_shards.py`; ran `--check` and `--self-test`
(toy-verify ONE prime only, p=5). No production shard emitted
(0 `bddf_t16_shard*.gp` in drafts/), no full run, no GHA, no
Lean, no git. Caps frozen: cutoff = envelope B0=6,000,000
full range, cap900, no raise, no extension in-cap.
Labels whole: delta_paid=0, poitou_owed=1, grh=1, certified=0,
closes=0. This is dispatch-ready tooling, not a certificate.

## What the script does (t15 port, t16 tuple asserted)

Whole tuple asserted in-code against the export on every run:
t=16, n=31, threshold=13, kerDimUpper=5, slack B=10, d=512,
index=32768=2^15, S_fin=[2,3,7,101,107,8651143,
3093114177462977494686107993820441047204845537], clgpOrder=1,
clgpCyc=[], fuCount=15, isoUsed=2, log|D_K|=152.7470.
Scoring tuple: A=65, B_taper=60, ceiling=55.9937,
W_S(all)=9.1879288114, need_nonS=46.8058, pairing cutoff=
6,000,000 = frozen envelope B0 (full range, same f; priced
W_deg1=49.0226, margin incl-all-S +2.2168, 412,437 candidates
per swarm130; break-even ~3.37e6, deg>=2 tax 0.8240 already
excluded from the price).

- Emit (default, refuse-overwrite): 32 GP shards
  `bddf_t16_shard<k>.gp`, shard k primes (187500k,
  187500(k+1)], partition of (0,6e6] asserted. Each shard:
  `default(parisize,2e9)` before `bnfinit(g,1)` with
  g=x^31+4*sum(i=0,30,x^i), abort RESULT if clgp!=1/cyc!=[]/
  fu!=15 (STOP-and-reprice shape, never force e=0), skip
  p in {2,3,7,101,107} (the S primes in range; only p=2
  divides the index, the rest are double-count guard;
  8651143>B0 absent anyway), degree-1 roots via
  factor(Mod(g,p)), idealprimedec match (p,z-r),
  bnfisprincipal, record
  `PAIRED p= r= e=0 alpha=nfbasistoalg(bnf,res[2])`
  (res[2] alone unparseable), heartbeat/2000 primes, RESULT
  `bddf_t16_pairing_gp` last with A/B_taper/ceiling/index
  fields; missing RESULT = slot failure.
- No extension exists (unlike t15): bounds guard asserts
  lo<b0<=6000000 always, and `--check` exercises the refusal
  (b0=6,187,500 aborts). Margin <0 recovery order is priced
  in-script: deg>=2 producer (+0.8240 max, reprice first),
  then Jason B0 raise. Do not silently extend.
- Verifier: `--t 16 --index 32768 --verify-log FILE...`
  (t/index asserted in main; a wrong index aborts before any
  record is read — tested `--index 2048` -> AssertionError,
  EXIT:1, instead of the all-UNVERIFIED trap, since
  bddf_prime_witness defaults index only for t=12). Exact via
  `bddf_prime_witness.verify(t=16,index=32768)`: p prime
  <=cutoff, p not in S_fin (double-count guard, checked before
  the index test so p=2,3,7,101,107 are REJECTED not
  UNVERIFIED), g(r)=0 mod p, alpha integral, alpha in (p,z-r),
  |N(alpha)|=p. Dedupe (p,r); W_paired at (65,60) from
  VERIFIED records only; RESULT prints margin_incl_S =
  W_paired + 9.1879288114 - 55.9937 and margin_ge_1 whole.
  Exit 0 = integrity (every deduped record VERIFIED); the
  >=+1.0 margin acceptance applies only to the full deduped
  32-shard set, so per-shard verifies pass integrity with
  margin_ge_1=0 by design. Standalone equivalent documented
  in-script: `bddf_prime_witness.py --t 16 --index 32768`.

## Toy verification (one prime only)

`--self-test`: p=5 is the sole-root toy (roots of g32 mod 5
= [1], asserted in-code; 5 not in S_fin, 32768 mod 5 != 0).
Emitted a 1-prime toy shard (4,5] to a temp dir (refuse-
overwrite checked; toy skip list is {2,3} since skip=S primes
<=b0, production skip {2,3,7,101,107} asserted in `--check`),
ran GP locally: clgp=1, fu=15, candidates=1, paired=1,
skipped=0, RESULT present; gp_elapsed_s=56.4 locally
(bnfinit-dominated on this throttled host at n=31; cap900
per shard has >5x headroom over the priced 155-387 s either
way). The single PAIRED record exact-verified:
W_paired(5)=1.3834 at (65,60). Five mutations all REJECTED:
e=1, alpha*2, r+1, p=7 (S prime, not an index prime — tests
the double-count guard specifically), alpha=1. `--check`
(export/bounds/params/extension-refusal, gp_run=0) also EXIT:0.

Verbatim RESULT lines:

```
RESULT bddf_t16_shards_verify t=16 index=32768 logs=1 records=1 dupes_dropped=0 verified=1 rejected=0 unverified=0 W_paired=1.3834 A=65 B_taper=60 W_S=9.1879288114 ceiling=55.9937 need_nonS=46.8058 margin_incl_S=-45.4224 margin_ge_1=0 lo=0 cutoff=6000000 pass=1 poitou_owed=1 delta_paid=0 grh=1
RESULT bddf_t16_shards check=1 t=16 index=32768 A=65 B_taper=60 ceiling=55.9937 W_S=9.1879288114 need_nonS=46.8058 cutoff=6000000 B0_envelope=6000000 shards=32 width=187500 full_range=1 extension_beyond_B0=refused gp_run=0 delta_paid=0 grh=1
RESULT bddf_t16_shards self_test=1 toy_prime=5 toy_r=1 toy_paired=1 toy_verified=1 mutations_rejected=5 gp_elapsed_s=56.4 prod_shards=32 cutoff=6000000 A=65 B_taper=60 ceiling=55.9937 index=32768 delta_paid=0 grh=1
```

(margin_incl_S=-45.4224 is the 1-record toy scorer output,
not a lane margin; quoted only to show the scorer fields.)

## Next (main agent, per swarm130 dispatch spec)

1. Emit: `python3 drafts/bddf_t16_shards.py --t 16 --index 32768`
   (32 shards into drafts/), check artifact retention first
   (~250 MB producer logs priced), push script+shards under
   standing H2 scope.
2. Dispatch all 32 in parallel per-target:
   `gh workflow run heavy-slot.yml --ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
   -f target=drafts/bddf_t16_shard<k>.gp
   -f inner_timeout_seconds=900 -f timeout_minutes=30`
   Require RESULT+EXIT in each slot.log; wrong-ref = vacuous.
3. Verify per shard then deduped whole:
   `python3 drafts/bddf_t16_shards.py --t 16 --index 32768
   --verify-log <slot logs...>`. Acceptance: verified
   margin_incl_S >= +1.0 (priced +2.2168). Margin in [0,+1):
   gate passes numerically, report buffer honestly, no
   extension in-cap. Margin <0: STOP, deg>=2 producer
   (+0.8240 max) then Jason B0 raise. bnfinit ABORT on any
   shard -> STOP, reprice non-principal shape.
4. On pass: t16 joins t10/t11/t12/C13/t14 (and t15 if its
   lane lands) as BDDF numeric gate closed incl-all-S;
   delta_paid stays 0 until Poitou formalisation/Lean
   consumption; t16 cond2 separately owed, do not conflate.
   No Jason decision owed for this dispatch.

RESULT swarm131_t16_shards script=drafts/bddf_t16_shards.py port_of=bddf_t15_shards t=16 n=31 index=32768 A=65 B_taper=60 ceiling=55.9937 W_S=9.1879288114 need_nonS=46.8058 cutoff=6000000 B0_envelope=6000000 full_range=1 shards=32 width=187500 clgp=1 fu=15 skip_S_in_range=2,3,7,101,107 verifier_t_index_asserted=1 wrong_index_guard_tested=1 extension_beyond_B0=refused check=1 self_test=1 toy_prime=5 toy_r=1 toy_paired=1 toy_verified=1 mutations_rejected=5 gp_elapsed_s=56.4 prod_shards_emitted=0 full_run=0 gha=0 git=0 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 jason_decision_owed=0
EXIT:0

## Friction footer

- Trouble: t15's extension-emit shape (--lo/--b0 past cutoff,
  still in envelope) is exactly wrong at t16, where cutoff
  already equals B0; porting it unexamined would have left a
  silent-extension path past a frozen cap. Rule: when
  cutoff==B0, the bounds guard refusal is exercised in
  `--check`, and the priced recovery order (deg>=2, then
  Jason) is written in the docstring where the extension
  recipe used to be.
- Trouble: skip list is generated as S primes <=b0, so the
  toy shard (b0=5) carries skip={2,3}, not the production
  {2,3,7,101,107}; a self-test asserting the production
  string would fail for the right reason looking like a bug.
  Rule: assert skip strings at the b0 they were generated
  for — toy in self-test, production in `--check`.
- Trouble: S-prime mutation at t15 used p=3, which is both S
  and index prime, so it cannot distinguish the double-count
  guard from the index guard. Rule: mutate with an S prime
  that does not divide the index (t16: p=7) so REJECTED
  proves the S guard fired.
- Measure: next t16 delta artefact is 32 shard RESULTs +
  deduped verifier margin; 0 further script/pricing sheets
  for this lane.
