# swarm96 Poitou t12 records inventory (light, names/counts only)

H2 OPEN, delta_paid=0, GRH retained. No git/Lean/heavy/GHA/download run.
Question: real t12 records in `drafts/` usable by
`drafts/PoitouGateAndChecker.lean` (`Witness{p,r,sign,alpha,alpha'}`,
n=23, both coeff lists length 23, `alpha*alpha'=sign*p` in Z[z]/(g24),
packed base-2^64, chunks of 512, `sortedPR` dedupe)?

## Answer: 0 real record sets in tree; 1 concrete witness total

- In-tree concrete t12 witness: exactly 1 distinct, `witnessT12P3`
  (p=3, r=2, sign=+1, alpha=z+1, alpha' alternating -1/-3) in
  `PoitouGateAndChecker.lean`; same p=3 alpha=z+1 reused as self-test /
  mutation in `bddf_prime_witness.py`, `bddf_certified_scorer.py`.
  It is the replicated benchmark witness, not a scored record.
- Real scored set exists only off-tree: 148992 REDUCED records
  (148991 scored after dropping S record p=1677323), p in (0,2e6],
  16 shards, runs 50859032362..50859153137, per-shard counts +
  slot.log sha256[:12] banked in `drafts/delta_t12_certified.md`
  (primes=148929, candidates=reduced=148992, skipped=0,
  GP-verified 148992 bad=0, margin +2.183851). The REDUCED lines
  themselves lived in GHA artefact `slot.log`s; bundles deleted after
  scoring (`swarm95_t12_scorer_acceptance.md`). Grep of `drafts/`:
  0 files contain actual `REDUCED p=<n>` data lines (23 hits, all
  producer/parser source: `bddf_t12_prod_shard{0..15}.gp`,
  `bddf_t12_production.py`, `bddf_prime_witness.py`, pycache).
  Banked t12 logs in tree (`banked_20261221_delta_t12_50853882643.log`,
  `banked_20261221_t12diag_50854910017.log`) contain 0 REDUCED lines.
  No t12 witness JSON/CSV in `drafts/` (t12 JSONs present are Selmer /
  Stoll-q exports, wrong shape).

## Format gap: REDUCED record != Witness (conversion owed, unbuilt)

- Producer format (`bddf_t12_prod_shard*.gp`): `REDUCED p= r= alpha=`
  with alpha a GP `nfbasistoalg` expression — p, r, alpha only.
  No `sign`, no `alpha'` anywhere in tree. Both must be derived per
  record: sign = N(alpha)/p (only |N(alpha)|=p was verified), and
  alpha' = sign*p/alpha exactly in Z[z]/(g24) (adjugate/quotient
  computation, 148991x, not yet scripted; no adjugate code in
  `bddf_prime_witness.py` / `kronecker_checker.lean` / gate file).
- Integrality shape: verification proved denominator(charpoly)=1
  (alpha integral in O_K), not alpha in Z[z] with length-23 integer
  coeffs. Any record with rational alpha coeffs (den != 1 in power
  basis) does not fit `Witness` as-is; count of such records is
  unknown until slot.logs are re-fetched and parsed. Same unknown
  for `packOk` (needs encodeSigned c < 2^64, i.e. |c| < 2^63) and
  `kronBoundOk` (23*maxAbs alpha*maxAbs alpha' < 2^127, else naive
  fallback): shard-1 alphas already flagged "very large coefficients"
  (`swarm95_t12_scorer_acceptance.md`); alpha' magnitudes unmeasured.
- Checker ceiling unchanged: no primality, no (alpha)=(p,z-r)
  identification, no Poitou formula (`PoitouGateAndChecker.lean`
  header; `kronecker_checker.lean` prototype, `bddf_poitou_lemma.lean`
  statement-only, `PoitouBDDFCert.lean` parameters only — none holds
  records).

## Gap vs replicated-witness floor

Benchmark `benchChunk512`/`benchPacked512` = 512 copies of p=3 witness:
coeffs <= 3 in abs, tiny packed digits, Kronecker bound trivially met,
`sortedPR` deliberately bypassed (replication fails dedupe). It prices
a floor only. Real consumption (291 chunks, last 511) additionally
pays: p up to 2e6, unknown/large alpha and alpha' coeffs (bigger
packed Nats, bigger Kronecker product evalC at 2^128, possible naive
fallback), `sortedPR` on real (p,r), and the conversion pipeline
above (re-fetch 16 slot.logs or regenerate shards; parse; derive
sign+alpha'; filter/repair den!=1; sort; drop p=1677323; pack).
None of that pipeline exists in tree yet; per-witness real cost is
unmeasured and cannot be bounded from the p=3 floor.

Next (main dispatch, not this run): re-download 16 slot.logs one at a
time off tmpfs, assert sha256[:12] vs `delta_t12_certified.md`, emit
conversion stats first (den!=1 count, maxAbs alpha/alpha', packOk /
kronBoundOk failures) before any Lean chunk generation.

Friction footer: records were scored then bundles deleted, leaving
shas+counts but no data in tree — every downstream consumer (this
checker included) must re-fetch artefacts. Rule: bank the extracted
REDUCED lines (or a packed conversion) in-repo at scoring time;
sha-only banking makes the certificate non-replayable from the tree.
