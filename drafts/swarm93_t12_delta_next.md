# swarm93 2/10 — t12 delta_class<=2 next step (after t9 cert=1)

Scope ONLY this file. No Lean/git/heavy/dispatch run here.
Sources: `drafts/delta_certify_verdict.md`, `drafts/swarm92_t12shards.md`,
`drafts/swarm92_latest5.md`, `drafts/bddf_t12_production.py`,
`drafts/bddf_certified_scorer.py`, `drafts/swarm89_delta_bddf.md`.

## State

- **t9 done:** run 50854840015, cap1800, EXIT:0,
  `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=1050520`;
  delta_class(t9)=0, GRH removed for t9. Tightest B=2 field left: **t12
  alone** (n=23, threshold 9, kerDimUpper=7, slack B=2, d=8, clgp=1
  fu=11 GRH-conditional, delta_unit=0).
- **Full t12 bnfcertify infeasible — do not re-dispatch / cap-escalate:**
  run 50854910017, diag cap600, EXIT:124, Phase-1 bound
  943925415577302, reached p=5044021 (0.00053%, ~8.4k p-units/s
  endpoint; ~1e8 s extrapolated). No cert line; delta_class(t12)<=2
  OPEN, grh=1, delta_paid=0.
- **BDDF production is the live t12 route, 15/16 shards landed:**
  B0=2e6, 16 equal-width shards (0,2000000], principal-only REDUCED
  alpha witnesses (sufficient-not-necessary, SKIPs skip-safe).
  Shards **1–15** = runs 50859041304..50859153137, all
  completed/success EXIT:0, skipped=0, Σprimes=137199
  (=π(2e6)−π(125000) exactly), Σcandidates=Σreduced=137357,
  32–56 s/shard, `delta_paid=0 grh=1` (swarm92_t12shards).
  Union so far = (125000,2000000] only.
- **Missing: shard 0, (0,125000]** — `drafts/bddf_t12_prod_shard0.gp`
  exists, expected counted primes 11730; no run for it in
  swarm92_t12shards range, and newest run checked
  (50859597247, swarm92_latest5) is t9 reduction, not shard 0.
  Parent must confirm no out-of-range shard-0 run before dispatch
  (dedupe in scorer makes a duplicate harmless to W, but wasteful).
- **Nothing scored yet:** no `RESULT bddf_certified_scorer t=12` and no
  banked t12 shard slot.logs in drafts/ (only RESULT extraction in
  swarm92_t12shards). REDUCED alpha records live in the 15 GHA
  artefacts/logs, not in-tree. Reduced=candidates is forced under
  asserted clgp=1 — payload is the alphas, not the counts.
- Caveat carried: shard .gp excludes only {2,3,131,1093}; S_fin prime
  1677323 (shard 13 range) may sit inside its 8665 reduced.
  `bddf_certified_scorer.py` already drops S_fin records from
  W_REDUCED (they are in W_S; double-count mutation-tested), so this
  is handled by scoring through the scorer, never by hand-summing.

## Exact next dispatchable step (parent/main only)

1. **Dispatch shard 0 only**, at the already-priced cap from
   `bddf_t12_production.py` dispatch sketch — no new cap invented:
   `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=gp -f target=drafts/bddf_t12_prod_shard0.gp -f inner_timeout_seconds=900 -f timeout_minutes=60`
   Acceptance: artefact slot.log EXIT:0 + one
   `RESULT bddf_t12_production_gp shard=0 lo=0 hi=125000 … skipped=… delta_paid=0 grh=1`
   (missing RESULT = failure; siblings 1–15 took 32–56 s, so cap900
   is the frozen sketch cap, not a raise). Pre-check first that
   shard 0 has no existing run outside the swarm92 range.
2. **In parallel (light, no slot): bank the 16 slot.logs** from GHA
   artefacts into drafts/ (slot.log only, sha256 per log, delete
   bundles — per delta_certify_verdict friction rule). Without the
   REDUCED lines in-tree the scorer cannot run; RESULT lines alone
   score 0.
3. **Score (light local python, no heavy slot):**
   `python3 drafts/bddf_certified_scorer.py --t12-log <16 banked logs>`
   It exact-verifies every alpha (`bddf_prime_witness.py`: p prime,
   g(r)=0 mod p, p∤index, alpha integral, alpha∈(p,z−r), |N(alpha)|=p),
   dedupes (p,r), drops S_fin, adds W_S lower bound, and reports
   `margin=W_cert_lb−ceil`, `closes_numeric`, `poitou_owed=1`,
   `delta_paid=0 grh=1`. Note: 137k+ witness verifications is
   unpriced locally — if it is slow, that is a pricing observation
   for parent, not licence to invent a cap here.
4. **Read the verdict honestly:**
   - margin>0 ⇒ numeric BDDF gate closes for delta_class(t12)<=2
     (weak form: rank-bound leaf; Poitou explicit-formula Lean lemma
     + quotient/H_known accounting still owed, per scorer header —
     delta_paid stays 0 until those land; does not de-condition
     cond2 rows, only delta_class=0 would).
   - margin<=0 ⇒ B0=2e6 insufficient as certified (density estimate
     promised ~+2.4 tent margin, plateau scorer differs); next move
     is a priced B0 extension / shape decision for Jason/main —
     **not** silent cap/B0 escalation, and not full bnfcertify.
   - High rejected/unverified count ⇒ alpha-shape bug (some shard-1
     alphas have very large coefficients); fix witness parsing
     before any re-dispatch.

## Not next

- No t12 bnfcertify rerun at any cap (infeasible, above).
- No new BDDF pricing/calibration sheets (swarm89 rule): next delta
  artefact is shard-0 RESULT + scorer RESULT, or it is not progress.
- No shard re-dispatch of 1–15 (complete, contiguous, π-checked).

FOLD: the route was one shard from scoreable but read as "15 runs
landed" — count shards against planned 0..15 and check REDUCED
records are banked in-tree, not just RESULT lines extracted, before
calling BDDF production done; scorer, not producer RESULTs, is the
only W authority (S double-count + unverified alpha are the two
fake-margin paths, both mutation-tested in scorer --self-test).
