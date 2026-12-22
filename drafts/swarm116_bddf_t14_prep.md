# swarm116 — BDDF t14 audit (lane 7 correction: producer spent, verifier owed)

Date: 2026-12-21. Light read-only audit; this file is the only
write. No dispatch/git/Lean/GHA/CAS/verifier run. Inputs:
`drafts/swarm116_next_critical.md` lane 7,
`drafts/swarm109_t14_bddf_dispatch.md`,
`drafts/bddf_t14_shards.py` (sha256
`9aac97cb2eb526cff6eb05ee67f048a5c7ca69457f624d049fc8a54041d74701`),
all 32 `drafts/bddf_t14_shard<K>.gp`, all 32
`drafts/banked_t14_shard<K>/slot.log`,
`drafts/swarm112_t14_next.md`,
`drafts/swarm112_t14_shard0_calib.md`,
`drafts/swarm112_t14_verifier_progress.md`,
`drafts/swarm112_t14_patch_impl.md`,
`drafts/swarm112_t14_gha_shard0.md`,
`drafts/swarm113_dispatch_next.md` (t14 rows).

## Headline correction to lane 7

Lane 7's "32-shard campaign (ready, undispatched)" is STALE.
The producer campaign already ran and is banked 32/32; do NOT
re-dispatch the gp shards. What is owed is the exact-verifier
fold (plus W_S scorer), whose only currently-specified next
dispatch is ONE shard0 calibration slot, gated on a wrapper
file that does not exist yet. Labels throughout:
`delta_paid=0 poitou_owed=1 grh=1 closes=0`; no margin is
quotable; producer counts are never scored.

## Verified: 32 shards / B0 / partition (files on disk)

- Generator constants (`bddf_t14_shards.py:79-80`):
  `A_PLAT=BT_PLAT=32.5, CEILING=45.9673, DEFAULT_B0=5000000,
  NSHARD=32`; field row B=5, d=64, index 8192 (header +
  `load_export` asserts vs `drafts/t14_selmer_fast_v3.json`).
- All 32 shard files present. Parsed every file: header,
  START and RESULT templates all carry matching
  `shard=K lo=156250K hi=156250(K+1) B0=5000000`;
  bounds are exactly `[(156250k, 156250(k+1)) for k in
  0..31]`, width 156250 each, union (0, 5,000,000],
  no gap/overlap. `forprime(p=lo+1,hi,if(p==2||p==3||p==487,
  next))` in all 32 (only S_fin primes <= B0 skipped;
  larger S primes correctly absent).
- All 32 carry `default(parisize,2000000000);` before
  `bnfinit(g,1)`, ABORT guard `clgp!=1 || cyc!=[] || fu!=13`,
  `nfbasistoalg(bnf,res[2])` witness form, heartbeat every
  2000 primes, terminal `main();quit;`.

## Verified: producer evidence 32/32 (banked slot.logs)

Streamed all 32 `drafts/banked_t14_shard<K>/slot.log`:
every log has `kind: gp`, `target:
drafts/bddf_t14_shard<K>.gp` matching its K, `args:` empty,
the SAME `head: 8a6863179cb196c0f37ea887881f290c98a3f7b3`,
exactly one `RESULT bddf_t14_pairing_gp shard=K lo/hi`
matching the partition with `B0=5000000`, exactly one
`EXIT:0`, one `stage bnfinit_done clgp=1 cyc=[] fu=13`,
zero ABORT, zero SKIP lines, and PAIRED line count equal to
RESULT `paired=` in every shard.
Totals (producer, unscored): primes=348510 (= pi(5e6)-3 S
primes), candidates=paired=348145, skipped=0;
elapsed_ms/shard 99431..161353 (sum 4081270), i.e. max
161.4s, far inside the frozen cap900/shard. Shard0 is the
largest: paired=14165, elapsed_ms=100802.
Caveat: slot.log headers do not record
`inner_timeout_seconds`/`timeout_minutes`, so cap900/30min
for the producer run is evidenced by the swarm109 card +
realised elapsed, not by the logs themselves; head uniformity
+ target match is the wrong-ref guard and it passes. Run ids
are not in the logs (parent record; not audited here).

## Exact dispatch sets

Producer set (SPENT — record only, never re-run): for
K=0..31, `gh workflow run heavy-slot.yml --ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
-f target=drafts/bddf_t14_shard${K}.gp
-f inner_timeout_seconds=900 -f timeout_minutes=30`
(no args/env/oai), per swarm109. Re-dispatch = pure waste;
cap>900, B0>5e6 or re-shard = named Jason decision.

Next set (exactly ONE slot, main only, not dispatched here):
shard0 verifier calibration per `swarm112_t14_gha_shard0.md`.
Precondition NOT met: `drafts/bddf_t14_verify_shard0.py`
does not exist (confirmed this audit; swarm113 agrees) and
`drafts/banked_t14_verify_shard0/` does not exist. Main must
create the wrapper verbatim from swarm112_t14_gha_shard0
(distinct target, `progress_every=10`, hardcoded shard0 log
+ B0=5000000), commit/push it with patched
`bddf_t14_shards.py` + banked shard0 log on the R1.H2 ref,
record head, then dispatch exactly:
`gh workflow run heavy-slot.yml --ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=python
-f target=drafts/bddf_t14_verify_shard0.py -f args= -f env=
-f inner_timeout_seconds=900 -f timeout_minutes=30
-f oai=false`.
Shards 1..31 verify slots are NOT in the dispatch set until
the calibration branch is read: branch A (EXIT:0, pass=1,
verified=14165, rejected=0) prices 31 distinct-target
wrappers at cap900/30min with predicted wall <=720s each;
branch B (EXIT:124 with PROGRESS rate) = stop + reprice
(optimise / sub-shard chunk / Jason cap decision), no cap
raise in-lane; branch C (rejected/unverified>0) = stop +
diagnose; branch D (head/target/PROGRESS mismatch) = void.
Same-target repeats serialise (concurrency group
kind+target, args excluded) — distinct wrappers are
load-bearing, not cosmetic.

## Verifier evidence: what exists, what does not

Exists (code + small-scale): current `bddf_t14_shards.py`
carries the swarm112 progress patch (`verify_logs(...,
progress_every=1000)`, flushed parse/verify_start/verify
PROGRESS, line buffering, `--progress-every` flag; RESULT
format unchanged, still ending `W_S_and_scorer_owed=1
delta_paid=0 grh=1`). `verify_record` rejects e!=0, S_fin
primes, p>B0 before delegating to `bddf_prime_witness.verify`
(p prime, g(r)=0 mod p, alpha integral, alpha in (p,z-r),
|N(alpha)|=p exact); dedupe on (p, r mod p); W accumulated
only for VERIFIED at A=B_taper=32.5. Patch-impl evidence:
5-record run pass=1 EXIT:0 (W=3.1013, format unchanged),
adapted kill test flushed PROGRESS with counts summing to
done, light self-test EXIT:0 (2-rec pass=1, fast mutations
e=1/p=487 rejected).
Does NOT exist: any completed shard-scale verifier RESULT.
Shard0 local calibration was killed EXIT:124 at 300s with
empty stdout (pre-patch buffering; rejected count unknown,
not zero); full `--self-test` timed out EXIT:124 at 240s
under load and is NOT claimed passed; no
`RESULT bddf_t14_shards_verify logs=1 records=14165 ...`
anywhere in drafts/ (grep: only the swarm109 acceptance
template, the 5-record patch-impl line, and the swarm112
branch-A template). Observed loaded local rate 2202-5044
ms/rec (not quotable) vs <=63.5 ms/rec needed to finish
shard0 inside cap900 — timeout branch B is the pre-registered
likely outcome and still prices the fold if PROGRESS lines
land. Until 32/32 verified pass=1 rejected=0: no
W_paired_plateau, no W_S scorer output, no excl-S/incl-S
margin quote (expected -0.0706/+2.9419 remain priced
envelope numbers, S gain load-bearing, Poitou debt 3 on
t14's path), delta_paid stays 0 regardless.

RESULT swarm116_bddf_t14_prep lane7_stale_producer_spent=1 shards=32of32_files_bounds_partition_B0_5000000_verified banked=32of32_EXIT0_one_RESULT_each_head_8a686317_targets_match paired348145_skipped0_elapsed99-161s_cap900 producer_redispatch=0 next_dispatch=exactly1_shard0_verify_calib_kind_python_inner900_min30_oai_false wrapper_missing=1 shards1to31_gated_on_branchA verifier_shardscale_RESULT=0 margin_quotable=0 delta_paid=0 poitou_owed=1 grh=1 closes=0 dispatched=0
EXIT:0

## Friction footer
- Trouble: swarm116 lane 7 (written after swarm112/113)
  still called the producer campaign "ready, undispatched"
  although 32/32 banked slot.logs + a calibration spec
  already existed — the swarm112_t14_next stale-state
  failure repeated one swarm later, in the sheet meant to
  sequence next work. Rule: any lane naming a campaign
  "ready/undispatched/owed" must ls `drafts/banked_*` for
  that campaign and grep the newest swarm11* sheets for its
  RESULT in the same turn; STATUS/lane sheets quoting an
  older swarm's state must carry that swarm number as a
  freshness label.
- Trouble: producer slot.log headers omit
  inner_timeout/timeout_minutes, so cap compliance is
  inferential (card + elapsed) rather than log-provable.
  Rule: fold notes quote cap from the dispatch card and
  realised elapsed from the log as separate evidences;
  never write "cap900 verified in log".
- Measure: next t14 artefact = wrapper file + one banked
  shard0 calibration slot.log with branch letter A/B/C/D and
  exact GHA ms/rec; 0 further t14 prep/pricing sheets and
  0 producer re-dispatch until it lands.
