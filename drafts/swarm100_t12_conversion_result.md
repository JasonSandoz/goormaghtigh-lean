# swarm100 t12 REDUCED conversion-stats RESULT (execute)

H2 OPEN. Ceiling, whole: conversion statistics only — no Lean
chunks generated, no converted witnesses written, delta_paid=0,
grh=1 (GRH retained). Spec: `drafts/swarm97_t12_reduced_recovery_spec.md`
§2; input: recovered `drafts/t12_reduced/shard00..15.reduced.txt.gz`
+ `MANIFEST.md` (swarm99, sha_match=16). No git/Lean/heavy/GHA run.
Streaming, one shard at a time; only the (p,r) dedupe set and
aggregates held in memory.

Deliverables:

- `drafts/t12_reduced_convert.py` — converter/stats script
  (reuses `parse_gp_poly` from `drafts/bddf_prime_witness.py`;
  exact Bareiss derivation + exact per-record verify).
- `drafts/t12_reduced/conversion_stats.json` — per-shard +
  aggregate stats (59K): every count below, den/alpha'-den
  distributions, sign counts, maxAbs alpha/alpha' with argmax
  {p,r}, floor-log2 histograms, pack/kron failure counts,
  ≤5 examples per failure class as {p,r,reason} only.
- `drafts/t12_reduced/conversion_run.log` — verbatim run log.
- This file.

## RESULT / EXIT (verbatim from run log)

```
SELFTEST t12_reduced_convert p3_sign=1 p3_alphap_ok=1 mutations_rejected=4 (sign_flip,alpha_x2,wrong_r,alphap_x2)
BENCHMARK t12_conversion records=512 ms_per_record=1.734 projected_total_sec=258.3 kernel=python gp_available=0
RESULT t12_conversion_stats records=148992 scored=148991 s_dropped=1 parse_fail=0 den_ne_1=148885 alphap_nonintegral=0 norm_fail=0 verify_fail=0 witness_fit=107 sign_plus=74379 sign_minus=74613 maxabs_alpha=10168406480895236 maxabs_alphap=1469674482105412680966 pack_fail=66 kron_fail=0 dupes=0 kernel=python den_ne_1_raw=148885 alphap_nonintegral_raw=148885 pack_fail_alpha=0 pack_fail_alphap=66 pack_fail_witness_fit=0 kron_fail_witness_fit=0 witness_fit_scored=107 norm_sign_plus=74613 norm_sign_minus=74379 s_count=1 reconciled=1 chunk_generation_blocked=1 delta_paid=0 grh=1
EXIT:0
```

Wall time 413.6s total (2.776 ms/record overall; shard elapsed
18.1–40.5s, later shards slower under shared load). EXIT:0 is the
spec §3 clean-pass exit: parse_fail=norm_fail=verify_fail=dupes=0
and reconciliation exact. It is NOT a chunk-generation go-ahead:
`chunk_generation_blocked=1` (below).

## Benchmark gate + kernel (§2.4)

512-record benchmark slice of shard 0, timed in-stream before the
remaining shards: 1.734 ms/record, projected 258.3s total (actual
413.6s under load; an earlier standalone `--benchmark-only` run
measured 2.505 ms/record, projected 373.2s). GP/PARI is not
installed on this machine (`which gp`: none), so the §2.4 GP
fallback kernel is unavailable; kernel=python exact Bareiss
(23×23 multiplication matrix, augmented solve, integer back
substitution over the common alpha' denominator). No frozen wall
cap was supplied in the dispatch; script supports
`--wall-cap-sec` abort-after-benchmark for future runs.

Self-tests mandatory and passed before real records: p=3, r=2,
alpha=z+1 derives sign=+1 and alpha' alternating −1/−3
(`witnessT12P3` verbatim); mutations rejected: sign flip,
alpha×2 (norm_fail), wrong r=1 (alpha(r)≠0 mod p), alpha'×2.

## Sign convention — spec inconsistency found and resolved

swarm97 §2.3 writes `N(alpha) = sign*p`, but §2.4 and
`PoitouGateAndChecker.witnessT12P3` require alpha=z+1, p=3 to
derive sign=+1, alpha' alternating −1/−3 — while N(z+1) = −3
exactly (det of multiplication matrix, confirmed in self-test).
Both cannot hold. Script follows §2.4 / the concrete Lean
witness: `sign := −N(alpha)/p`, `alpha' := sign*p/alpha`, hence
`alpha*alpha' = sign*p` as the checker requires. Raw norm-sign
counts are banked alongside (`norm_sign_plus=74613`,
`norm_sign_minus=74379`, exactly swapped), so the convention
flip is reversible from the stats alone. |alpha'|, den, pack,
kron and witness_fit are unaffected by the flip. Main should
fix §2.3 wording (or the witness) before chunk generation so
the two do not diverge again.

## Accounting reconciliation (148992, no residue)

Mutually exclusive buckets, priority parse → norm → verify →
den → alpha' → fit:

```
148992 = parse_fail 0 + norm_fail 0 + verify_fail 0
       + den_ne_1 148885 + alphap_nonintegral 0 + witness_fit 107
```

- Every record parsed, derived and verified exactly:
  |N(alpha)|=p, `reduceModG(alpha*alpha') = sign*p`,
  `g24(r) % p = 0`, `alpha(r) % p = 0`, r∈[0,p), degree ≤22
  (coeff-length ≤23; 144413 records use all 23 coeffs).
- dupes=0, unique (p,r)=148992, p∈[23, 1999993], shard counts
  match the spec table exactly (11635, 10198, 9942, 9628, 9562,
  9364, 9082, 9077, 8863, 8826, 8853, 8902, 8860, 8665, 8784,
  8751).
- S record p=1677323: exactly 1, shard 13, r=1048324, bucket
  den_ne_1; s_dropped=1, scored=148991, witness_fit_scored=107
  (S record is not witness-fit, so no subtraction).
- sign_plus=74379, sign_minus=74613 (witness convention above).

## The measured unknowns: den / alpha' / pack / kron

- **den: 148885 of 148992 records have den=2** (107 have den=1);
  no other denominators. **alpha' denominator equals den on
  every record** (alpha'_den dist {1:107, 2:148885};
  alphap_nonintegral_raw=148885, exclusive bucket 0 only
  because den is checked first). So only **107 records fit the
  current `Witness` shape as-is**; 148885 do not. This is the
  dominant blocker, exactly the integrality gap §2.2 flagged:
  alpha ∈ O_K was verified, alpha ∈ Z[z] was not, and in fact
  it almost never holds in the power basis.
- **pack_fail=66, all in alpha'** (pack_fail_alpha=0):
  maxAbs alpha = 10168406480895236 (≈2^53.2, at p=160637,
  r=52279) always packs; maxAbs alpha' =
  1469674482105412680966 (≈2^70.3, at p=1759133, r=36512),
  and 66 records have maxAbs alpha' ≥ 2^63. Histogram tail
  (floor log2 of maxAbs alpha'): bucket 62:26, 63:28, 64:18,
  65:9, 66:4, 67:3, 68:3, 70:1. Median bucket ≈23 for alpha'
  vs ≈7 for alpha — alpha' coefficients are systematically
  far larger, the cost driver for any chunk pricing.
- **kron_fail=0**: 23·maxAbs alpha·maxAbs alpha' < 2^127 on
  every record, so the Kronecker path (not naive fallback) is
  available throughout — conditional on a checker shape that
  admits these coefficients at all.
- Among the 107 witness_fit records: pack_fail=0, kron_fail=0.

## Chunk generation: BLOCKED

Nonzero den (148885), alpha' nonintegrality (148885 raw) and
pack_fail (66) each block Lean chunk generation under spec
§3 / dispatch rule, until main prices a repair. No chunks were
generated and the 291-chunk / margin arithmetic
(witness_fit_scored=148991) does **not** hold for the current
checker shape — witness_fit_scored=107. Repair candidates for
main to price (not implemented here, no silent repair):

1. Denominator-2 checker variant: A=2·alpha, B=2·alpha' are
   integral on all 148992 records, A·B = 4·sign·p mod g24,
   A(r)≡0 mod p. Packing then fails on B for 92 records
   (maxAbs alpha' ≥ 2^62, from the histogram: buckets ≥62),
   so this variant still needs wider packing or a split
   encoding for the alpha' tail; kron bound must be rechecked
   at the ×4 scale (not measured here).
2. Integral-basis change (index 2048=2^11): re-express alpha
   in an O_K basis where it is integral; coefficient sizes
   and checker algebra (g24 reduction) would change wholesale.
3. Unit-multiple repair per record: search unit multiples of
   alpha landing in Z[z] with small alpha'; unpriced, and
   148885 records makes per-record search a production run,
   not a patch.

Option 1 looks cheapest on these numbers (uniform, exact,
already-derived A/B), but that is main's pricing decision;
this dispatch measured, it did not choose.

Friction footer: the spec's own sign definition (§2.3
N=sign·p) contradicts its p=3 self-test/witness (§2.4,
sign=+1, alpha' −1/−3, but N(z+1)=−3) — caught only because
the mandatory self-test ran before real records and failed
loudly. Smallest fixing rule: every future conversion/chunk
spec states the sign convention as `sign := −N(alpha)/p`
(or flips the witness) and keeps the p=3 self-test as a hard
gate before touching records. Measure: next dispatch's
self-test passes first try with no convention patch, and
sign_plus/minus in its RESULT match this file's
74379/74613 under the stated convention. Secondary friction:
benchmark projection (258s) understated actual wall (414s)
under shared load — quote projections with the load caveat,
never as caps.
