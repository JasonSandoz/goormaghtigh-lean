# swarm97 t12 REDUCED recovery + conversion-stats spec (light, design only)

H2 OPEN, delta_paid=0, GRH retained. No git/Lean/heavy/GHA/download
run by author; this file is the exact procedure main executes later.
Source: `drafts/swarm96_poitou_t12_records.md` (0 real record sets
in tree; 148992 REDUCED records exist only in 16 GHA `slot.log`
artefacts, bundles deleted after scoring), pins from
`drafts/delta_t12_certified.md`, checker shape from
`drafts/PoitouGateAndChecker.lean` (`Witness{p,r,sign,alpha,alpha'}`,
n=23, both coeff lists length 23, `alpha*alpha'=sign*p` in
Z[z]/(g24), g24 = z^23+4z^22+...+4, packed base-2^64, chunks of
512, `sortedPR` dedupe). Goal: recover the records, bank them
replayably, and emit conversion statistics BEFORE any Lean chunk
generation. Nothing here pays delta, de-conditions cond2, or
re-dispatches a shard.

## 1. Recovery: exactly one shard at a time

Staging on home disk, never tmpfs (the /tmp 512M fill silently
truncated 7 bundles last time — `delta_t12_certified.md` friction
footer). Preconditions, checked once: `df` headroom on the staging
filesystem recorded in the manifest; staging dir empty; no other
bundle present. Then for shard i = 0..15 in shard order (not run
order), strictly sequentially — shard i+1 download does not start
until shard i bundle is deleted:

1. `gh run download <run> -n heavy-slot-log -D ~/workspace/goormaghtigh-lean/drafts/t12_reduced/staging_shard<i>`
   (artefact name `heavy-slot-log` per repo fold cards). Exactly
   one bundle on disk at any moment.
2. Assert `staging_shard<i>/slot.log` exists and is non-empty.
   Missing/truncated slot.log = STOP (§4), never score around it.
3. `sha256sum slot.log`: first 12 hex MUST equal the banked pin in
   the table below; record the FULL sha256 in the manifest.
   Mismatch = STOP, bundle quarantined (not deleted, not used).
4. Parse slot.log (streaming, no whole-file load): exactly one
   `RESULT bddf_t12_production_gp` line with `shard=<i> lo=<lo>
   hi=<hi> primes=<P> candidates=<C> reduced=<R> skipped=0 ...
   delta_paid=0 grh=1` matching the table row, and `EXIT:0`
   present. Shard identity is proven by these fields, never by
   run-id ordering. Any deviation = STOP.
5. Extract REDUCED lines only, streaming:
   `grep '^REDUCED p=' slot.log | gzip -9 > drafts/t12_reduced/shard<i:02d>.reduced.txt.gz`
   then `gzip -dc | wc -l` MUST equal R from step 4. Also record
   byte sizes (slot.log, .gz) and sha256 of the .gz.
6. Only after steps 3–5 all pass: delete the staging bundle
   (slot.log + stale sibling logs) and verify staging is empty
   before the next shard. Deletion before verified extraction is
   forbidden — that is how the data was lost the first time.
7. Emit the per-shard RESULT (§3) and append the manifest row
   before moving on, so a crash mid-way leaves a resumable state:
   shards with a manifest row + matching .gz sha are skipped on
   resume, never re-downloaded.

| shard | run | lo | hi | primes | reduced | slot.log sha256[:12] |
|---|---|---|---|---|---|---|
| 0 | 50859032362 | 0 | 125000 | 11730 | 11635 | 846414d28259 |
| 1 | 50859041304 | 125000 | 250000 | 10310 | 10198 | 258192da581a |
| 2 | 50859100746 | 250000 | 375000 | 9860 | 9942 | aa025034b7de |
| 3 | 50859109588 | 375000 | 500000 | 9634 | 9628 | 6f5cb7548f89 |
| 4 | 50859116416 | 500000 | 625000 | 9448 | 9562 | 4732141230e2 |
| 5 | 50859123149 | 625000 | 750000 | 9252 | 9364 | 9489a23cf403 |
| 6 | 50859131135 | 750000 | 875000 | 9210 | 9082 | d34e7d5b6812 |
| 7 | 50859137698 | 875000 | 1000000 | 9050 | 9077 | f3aacda70b82 |
| 8 | 50859145843 | 1000000 | 1125000 | 9021 | 8863 | ca5112e9c321 |
| 9 | 50859153137 | 1125000 | 1250000 | 8950 | 8826 | d29713e65348 |
| 10 | 50859050440 | 1250000 | 1375000 | 8844 | 8853 | 8d5c2c0a54ca |
| 11 | 50859057753 | 1375000 | 1500000 | 8842 | 8902 | 6ed0e489d5d3 |
| 12 | 50859065622 | 1500000 | 1625000 | 8730 | 8860 | 701e2d32f1b8 |
| 13 | 50859074393 | 1625000 | 1750000 | 8723 | 8665 | 7c18b6316fb2 |
| 14 | 50859083047 | 1750000 | 1875000 | 8683 | 8784 | 9327bace573f |
| 15 | 50859092293 | 1875000 | 2000000 | 8642 | 8751 | c1bdd75bf0ae |

Aggregate pins after shard 15: Σprimes=148929,
Σcandidates=Σreduced=148992, Σskipped=0, intervals contiguous
covering (0,2000000] exactly once. Any mismatch = wrong/missing/
duplicated log set; STOP before conversion.

## 2. Conversion + sign/alpha' derivation stats script (design)

One script, `drafts/t12_reduced_convert.py` (to be written by the
executing dispatch, not here), streaming one shard .gz at a time,
never holding all 148992 records in memory (only the (p,r) dedupe
set, running aggregates, and capped failure examples). It reuses
`parse_gp_poly` from `drafts/bddf_prime_witness.py` (alpha is a GP
`nfbasistoalg` expression `Mod(poly,g)`, rational coeffs possible —
never assume integer coeffs or a bare polynomial).

Per record `REDUCED p=<p> r=<r> alpha=<expr>`:

1. Parse p, r, alpha coeffs ascending as exact Fractions, pad/
   reduce to length 23 mod g24 over Q (degree >22 counted, then
   reduced). Parse failure = counted, example kept, record
   excluded from derivation but never from accounting.
2. `den` = lcm of alpha coeff denominators. `den != 1` records do
   NOT fit `Witness` as-is (integrality in O_K was verified;
   alpha in Z[z] was not). Count them, record den distribution;
   do not silently repair (unit multiples / basis change are a
   separate priced decision if the count is nonzero).
3. Derivation (exact, both signs): `N = norm(alpha)` in
   Q[z]/(g24); require `N = sign*p` with sign in {+1,-1} exactly,
   else `norm_fail`. Then `alpha' = sign*p/alpha` in Q[z]/(g24)
   (adjugate/quotient), coeffs length 23; require all alpha'
   coeffs integral for Witness-fit, else `alphap_nonintegral`.
   Verify per record: `reduceModG(alpha*alpha') = sign*p` exactly,
   `g24(r) % p = 0`, `alpha(r) % p = 0`. Any verify failure is a
   hard count, never dropped silently.
4. Kernel choice by benchmark gate, not by hope: pure-Python
   exact derivation (Bareiss solve on the 23x23 multiplication
   matrix, reusing `mult_matrix`/`bareiss_det` patterns from
   `bddf_prime_witness.py`) is ~0.57s/record for verification
   alone in the old scorer — full pure-Python derivation is
   presumed infeasible until measured. Script therefore first
   runs a 512-record benchmark slice of shard 0, prints
   ms/record and projected total; if projection exceeds the
   dispatch's frozen wall cap, derivation kernel switches to a
   GP batch (PARI exact: `sign = norm(Mod(alpha,g))/p`,
   `alpha' = lift(sign*p/Mod(alpha,g))`, integrality via
   denominator) fed per-shard coefficient TSV emitted by the
   Python parser, with Python aggregating GP output lines.
   Either kernel must pass the same self-tests before touching
   real records: p=3, r=2, alpha=z+1 derives sign=+1 and the
   alternating -1/-3 alpha' of `witnessT12P3`; mutations
   (sign flip, alpha scaled by 2, wrong r) are rejected.
5. Checker-shape stats per record (definitions verbatim from
   `PoitouGateAndChecker.lean`): `maxAbs alpha`, `maxAbs alpha'`;
   `packOk` failure = any `encodeSigned c >= 2^64`
   (i.e. |c| >= 2^63) in alpha, in alpha', or either;
   `kronBoundOk` failure = `23*maxAbs alpha*maxAbs alpha' >=
   2^127` (these pay the naive-convolution fallback in Lean).
   Also bit-length histograms of maxAbs alpha/alpha' (bucketed
   by floor log2) so chunk cost can be priced by size class,
   not just by the single worst record.
6. Set-level: (p,r) duplicates within/across shards (expected
   0); p range and r in [0,p) sanity; S record p=1677323
   presence (expected exactly 1, in shard 13 range) flagged
   `s_dropped=1` for scoring but still derived and counted in
   conversion stats — accounting identity must reconcile:
   148992 = parse_fail + den_ne_1 + alphap_nonintegral +
   norm_fail + verify_fail + witness_fit, and
   witness_fit_scored = witness_fit - s_dropped (if the S record
   is itself witness-fit). No unexplained residue.

Output: `drafts/t12_reduced/conversion_stats.json` (per-shard +
aggregate: every count above, sign_plus/sign_minus, maxAbs
alpha/alpha' with argmax p, histograms, pack/kron failure
counts, first <=5 examples per failure class as {p,r,reason}
only — no alpha dumps) plus the §3 RESULT line. The script does
NOT emit Lean chunks and does NOT write converted witnesses in
this pass; stats first, chunk generation is a later dispatch
priced from these numbers (291 chunks of 512, last 511, only if
witness_fit_scored = 148991; any shortfall re-prices the margin
question before Lean work, it does not get absorbed silently).

## 3. Acceptance RESULT/EXIT

Per shard, emitted as each shard completes:

```
RESULT t12_reduced_recovery shard=<i> run=<run> sha12=<pin> sha_match=1 reduced=<R> extracted=<R> result_ok=1 exit_ok=1 bundle_deleted=1 delta_paid=0 grh=1
EXIT:0
```

Aggregate, after shard 15 and again after conversion:

```
RESULT t12_reduced_recovery shards=16 records=148992 primes=148929 skipped=0 sha_match=16 manifest=drafts/t12_reduced/MANIFEST.md delta_paid=0 grh=1
RESULT t12_conversion_stats records=148992 scored=148991 s_dropped=1 parse_fail=<a> den_ne_1=<b> alphap_nonintegral=<c> norm_fail=<d> verify_fail=<e> witness_fit=<f> sign_plus=<g> sign_minus=<h> maxabs_alpha=<..> maxabs_alphap=<..> pack_fail=<i> kron_fail=<j> dupes=0 kernel=<python|gp> delta_paid=0 grh=1
EXIT:0
```

Clean pass requires parse_fail=norm_fail=verify_fail=dupes=0.
den_ne_1 / alphap_nonintegral / pack_fail / kron_fail may be
nonzero — they are the unknowns this spec exists to measure —
but any nonzero value blocks Lean chunk generation until main
prices the repair/fallback (basis change, wider packing, naive
fallback cost). EXIT nonzero on any §4 stop, with the failing
shard/field named in the RESULT line; a partial aggregate is
never quoted as the 148992-record result.

## 4. Stop conditions (name which; do not stack fixes)

| Failure | Response |
|---|---|
| Artefact missing/expired, slot.log absent/truncated | STOP; report run+shard; regeneration/re-dispatch is a Jason/main decision, not authorised here |
| sha256[:12] mismatch vs pin | STOP; quarantine bundle undeleted; no next shard |
| RESULT fields / EXIT:0 / extracted count mismatch | STOP; that shard not landed; no silent re-download loop (one retry only if main names it) |
| Aggregate pins mismatch | STOP before conversion; wrong log set |
| Self-test (p=3 / mutations) failure | STOP; fix script before real records |
| Benchmark projection over frozen cap | Switch kernel per §2.4 or STOP for cap decision; never silently extend caps |
| verify_fail / norm_fail / dupes > 0 | HOLD; margin/chunk claims unquotable until explained |

## 5. Banking rule

Bank the data, not just its hash — sha-only banking is what made
this recovery necessary. In-repo, committed together:
`drafts/t12_reduced/shard00..15.reduced.txt.gz` (extracted REDUCED
lines, the replayable payload), `drafts/t12_reduced/MANIFEST.md`
(per shard: run, lo/hi, primes/reduced, slot.log full sha256,
.gz sha256 + byte sizes, RESULT line verbatim, EXIT), and
`drafts/t12_reduced/conversion_stats.json` with the conversion
RESULT. Slot.log bundles are deleted per §1.6 only after their
extraction is verified and manifest-rowed; the manifest + .gz
pair is thereafter the certificate of record, replayable from
the tree with no GHA access. If total .gz size exceeds 50MB,
main reports the size and gets a Jason decision before commit —
never silently drop shards, truncate alphas, or revert to
sha-only banking to fit. Future scoring runs bank extracted
records at scoring time under this same rule.

Ceiling, whole: recovery + stats only. delta_paid=0, GRH
retained, Poitou formula + quotient/H_known accounting still
owed, checker still proves no primality and no (alpha)=(p,z-r)
identification. Real per-witness Lean cost remains unmeasured
until conversion stats land and a real 512-chunk is checked;
the replicated p=3 benchmark prices a floor only.

Friction footer: the records were scored (margin +2.183851,
148992 verified bad=0) and then the bundles deleted, leaving
shas+counts but no data — every downstream consumer must
re-fetch 16 artefacts and re-derive sign/alpha' from scratch.
Smallest fixing rule: §5 banking (extracted REDUCED .gz +
manifest at scoring time, bundle deleted only after verified
extraction). Measure: recovery completes 16/16 shards with
sha_match=16 and zero re-dispatches, and conversion stats
reconcile to 148992 with no residue; any STOP names its §4 row.
