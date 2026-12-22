# swarm131 t15-shards-emit — 16 production shards emitted, UNRUN

Date: 2026-12-22. Read `drafts/swarm130_t15_shards.md`; checked
CLI via `python3 drafts/bddf_t15_shards.py --help` (EXIT:0;
`--t/--index/--b0/--lo/--nshard/--shard-offset/--emit-dir/
--verify-log/--self-test/--check`). Pre-emit: 0
`drafts/bddf_t15_shard*.gp` present. Emitted exactly per
swarm130 spec, shards NOT run, no GHA, no Lean, no git
commit/push by this lane. Caps frozen: cutoff 1e6 inside
envelope B0=3e6/cap900, no raise. Labels whole:
delta_paid=0, poitou_owed=1, grh=1, certified=0, closes=0.
This is dispatch-ready input, not a certificate/margin.

## Emit

Command: `python3 drafts/bddf_t15_shards.py --t 15 --index 49152`

Verbatim emit RESULT:

```
RESULT bddf_t15_shards_emit t=15 index=49152 lo=0 cutoff=1000000 shards=16 width=62500 A=58 B_taper=60 ceiling=48.2885 W_S=6.1000125633 gp_run=0 certified=0 delta_paid=0 grh=1
EXIT:0
```

16 shards `drafts/bddf_t15_shard<k>.gp`, k=0..15, shard k
primes (62500k, 62500(k+1)], partition of (0,1e6]. Emit
sha256 (full, from emitter stdout):
k0=3e380a1969046c2208fd7cb10de3d4a176ecf0a92d3e104d364a54883ae97d85,
k1=d1b2398e62d869b43156814074c00c84f8b6e163b9a2e2f4195b0d12db95a707,
k2=08dabd160ec668cffe97da8197224eb93d7e61552cbcdadf95847cc9edc4994e,
k3=9af13a658214ea4af8ffd78ef8f8792a1c0de49988b339b9f83f2a9b72999217,
k4=78b4d6296814b55844ad6b56257612a7648b760fd5387c2b38533d290dc0bc42,
k5=9eb96a5121f0833858c03ec7879455cde4a8c0f6c4bbd24b44df8a32678c2c64,
k6=710679b216e081400e98dc8bb503772b49eb6b1832061c124f361c77b94efa81,
k7=4cfe3f9ae37d4b1fe516c6b6d90d6d4bae05f02765eeadb5d5d0fb922ccffe38,
k8=3a980ae5a670c02a58622380d288d41f23267fb17a6eba9d6d75c79e8ee2e21c,
k9=e86ba3481c0b2ab9e6139cc3b3e1f6a581e07f0634cba14f6088cd035e997ba9,
k10=cf9c92f9beae09b7982f90ecac0d58ebf2a1d9605d064d4b1e2fcbf664b83c6e,
k11=f9fd2e8ac20512e9d0026c8d5c4a629dd9426f6d89d030fd948982052bb6f873,
k12=c60ae44f905c3d0eecd46b3770684eff29f773ec47ddcafb32c831e988ccd783,
k13=e597e2eff17f8fe9a60c416e8b28775601f40b5e33d9ecf78c1df69b423929ac,
k14=7fbf0385e425f8f3edac4959dca06635ee0c4b344043e7744fff0bf100d5156a,
k15=91ddd0a52573794f7dbd2e11f35443a16eaa7ef1f84b26222bc27b57b7558a0f.

## Verify (count/sizes/content, no shard execution)

- Count: 16/16 present (`ls drafts/bddf_t15_shard*.gp | wc -l`
  = 16). Sizes bytes: k0=2003, k1=2023, k2..k9=2027 each,
  k10..k14=2032 each, k15=2036; min=2003, max=2036,
  total=32438. Size steps are only lo/hi digit-width.
- Independent re-hash: sha256 prefixes recomputed from disk
  match emitter output for all 16 (ALL_OK=1, EXIT:0).
- Content spot/structural check all 16: header
  `shard k: primes (lo,hi]`, `default(parisize,2000000000)`,
  `g=x^29+4*sum(i=0,28,x^i)`, trailing
  `RESULT bddf_t15_pairing_gp shard=k lo=.. hi=.. ...
  index=49152 ... delta_paid=0 grh=1` template, S primes
  {2,3} skip, clgp/fu ABORT guard (clgp=1, cyc=[], fu=14).
  Header states UNRUN. No GP invoked by this lane (gp_run=0).
- Git: 16 shards + `drafts/bddf_t15_shards.py` untracked
  (`??`) at emit time; branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, head 3204691.

## Next (main agent, per swarm130 dispatch spec)

Push script+16 shards under standing H2 scope, then dispatch
all 16 in parallel per-target:
`gh workflow run heavy-slot.yml --ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp
-f target=drafts/bddf_t15_shard<k>.gp
-f inner_timeout_seconds=900 -f timeout_minutes=30`
Require RESULT+EXIT in each slot.log; wrong-ref = vacuous.
Then `--t 15 --index 49152 --verify-log <slot logs...>`;
acceptance verified margin_incl_S >= +1.0 (priced +2.4861);
margin < +1 -> extension shards 16..31
(`--lo 1000000 --b0 2000000 --nshard 16 --shard-offset 16`),
same caps. bnfinit ABORT on any shard -> STOP, reprice.
delta_paid stays 0 until Poitou formalisation/Lean
consumption. No Jason decision owed.

RESULT swarm131_t15_emit script=drafts/bddf_t15_shards.py cmd="python3 drafts/bddf_t15_shards.py --t 15 --index 49152" t=15 index=49152 lo=0 cutoff=1000000 B0_envelope=3000000 shards_emitted=16 width=62500 A=58 B_taper=60 ceiling=48.2885 W_S=6.1000125633 size_min=2003 size_max=2036 size_total=32438 count_verified=16 sha_rehash_match=16 content_checks_all_ok=1 gp_run=0 shards_run=0 gha=0 lean=0 git_commit=0 delta_paid=0 poitou_owed=1 grh=1 certified=0 closes=0 jason_decision_owed=0
EXIT:0

## Friction footer

- Trouble: none in emit; refuse-overwrite + asserted tuple
  made this a one-command lane. Residual risk is purely
  downstream (dispatch must push shards first — heavy-slot
  target is read from the pushed ref, untracked local shards
  dispatch as vacuous/missing). Rule: emit lane reports
  untracked status explicitly so main agent pushes
  script+shards before any `gh workflow run`.
- Measure: next t15 delta artefact is 16 slot RESULTs +
  deduped verifier margin; 0 further emit/pricing sheets.
