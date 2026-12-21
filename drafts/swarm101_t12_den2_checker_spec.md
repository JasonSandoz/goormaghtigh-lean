# swarm101 t12 denominator-2 checker variant — SPEC / PRICING (light)

H2 OPEN. Spec/pricing only: no Lean, no chunks, no checker code,
no recomputation run. Source of every measured number:
`drafts/swarm100_t12_conversion_result.md` (EXIT:0,
records=148992, scored=148991, s_dropped=1, den=2 on 148885,
den=1 on 107, witness_fit=107, pack_fail=66 all in alpha',
kron_fail=0, delta_paid=0, grh=1). GRH retained; nothing here
pays delta.

## 1. The variant

Uniformly, for every scored record (including the 107 den=1
records — one shape, no branch):

```
A := 2*alpha        B := 2*alpha'      (both in Z[z], coeff len <= 23)
sign := -N(alpha)/p  in {+1,-1}          (see §2, mandatory)
alpha' := sign*p/alpha,  so alpha*alpha' = sign*p
```

Checker conditions (den2 analogues of the current `Witness`
checks, same g24 reduction / eval machinery):

1. `reduceModG(A*B) = 4*sign*p` (constant polynomial).
   [A*B = 4*alpha*alpha' = 4*sign*p.]
2. `A(r) % p = 0`, r in [0,p). [A(r) = 2*alpha(r), alpha(r)%p=0;
   p >= 23 so the factor 2 is a unit mod p — no strength lost
   at p.]
3. `g24(r) % p = 0` (unchanged), sign in {+1,-1}, coeff
   lengths <= 23 (unchanged).

Data-side integrality is total: A, B integral on all 148992
records (alpha, alpha' denominators are exactly den in {1,2},
swarm100). witness_fit_scored goes 107 -> 148991 modulo the
packing tail in §3. That is the whole appeal: no per-record
search, no basis change, A/B already derived by the swarm100
converter (one multiply-by-2 per coefficient at emission).

Proof-side price (the part that is NOT free): the checker
theorem must be restated/reproved for the den2 shape, with
alpha := A/2 in K (not in Z[z]). Any downstream conclusion
that used alpha in Z[z], or integrality/valuations at primes
above 2, must be re-audited: A = 2*alpha contaminates exactly
the 2-adic side. Conclusions at p (odd) and at odd primes are
unaffected in principle (2 is a unit there), but that is a
lemma to prove in the bridge, not an assumption. Budget: one
checker-theorem restatement + bridge lemma (2-unit at odd
primes / alpha := A/2 recovery of conditions 1-2 divided by
4 resp. 2); no change to per-record data. If the downstream
consumer secretly needs alpha in Z[z] itself (not just
alpha in O_K with N(alpha) = -sign*p), this variant does not
close it and §6 alternatives govern — main to confirm which
consumer shape is actually required before implementation.

## 2. Sign convention fix (blocking, zero-cost)

swarm97 §2.3 `N(alpha) = sign*p` contradicts its own p=3
witness (alpha=z+1, N=-3, sign=+1, alpha' alternating -1/-3).
This spec fixes, everywhere (spec text, converter, checker,
chunk headers):

```
sign := -N(alpha)/p,   alpha*alpha' = sign*p,   A*B = 4*sign*p
```

Acceptance anchors from swarm100, must reproduce exactly:
sign_plus=74379, sign_minus=74613 (norm-sign counts are the
swap: 74613/74379 — a RESULT showing the swap means the old
convention crept back). p=3 self-test (sign=+1, alpha' -1/-3,
mutations sign_flip/alpha_x2/wrong_r/alphap_x2 rejected) stays
a hard gate before any record is touched, extended with
den2 mutations: A_x2 (A*B off by 2), B_sign_flip, and
`reduceModG(A*B) = sign*p` (forgotten factor 4) must reject.

## 3. Packing: pack_fail 92, all in B

Scaling by 2 shifts every coefficient by one bit:

- A: maxAbs A = 2*10168406480895236 = 20336812976199072
  (~2^54.2). Packs in Int64 with ~2^8.8 headroom.
  pack_fail_A = 0, as pack_fail_alpha was 0.
- B: maxAbs B = 2*1469674482105412680966
  = 2939348964210825361932 (~2^71.3; needs 73-bit signed).
  B fails Int64 packing iff maxAbs alpha' >= 2^62:
  histogram buckets >=62 give 26+28+18+9+4+3+3+1 = **92**
  records (vs 66 unscaled at >=2^63). 92/148991 = 0.062% of
  scored. Median B coefficient is tiny (alpha' median bucket
  ~23, B ~24) — this is a tail problem, not a width problem.

Caveat: 92 is counted over all 148992 records; the scored-set
count is 92 or 91 depending on whether the dropped S record
(p=1677323) is in the tail — swarm100 does not say. Recount
on the scored set in the §4 recheck pass; pricing below uses
92 as the upper bound.

Tail handling, priced (pick one at implementation):
(a) **Overflow chunk (recommended):** 92 records in one
    homogeneous wide-encoding chunk (e.g. two-limb / Int128
    B coefficients, same A encoding, same conditions 1-3).
    One extra checker shape, exercised by exactly one chunk.
(b) In-place limb-split B = B0 + 2^62*B1 for the 92 only:
    keeps chunk count, adds a per-record tag/branch inside
    every chunk's checker path. More checker complexity than
    (a) to save one chunk — not worth it.
(c) Uniform wide B for all records: simplest checker, pays
    wide-encoding cost on 148991 records to serve 92. Reject
    unless native_decide cost measurements say width is free.
(d) Drop the 92: only if margin slack >= 92 is proven from
    the consumer side. Not in swarm100; do not assume. §5.

## 4. Kronecker bound: x4 recheck (mandatory gate)

swarm100: kron_fail=0, i.e. 23*maxAbs(alpha)*maxAbs(alpha')
< 2^127 on every record. Den2 scales both factors by 2, so
the bound quantity scales by exactly **4**:
23*maxAbs(A)*maxAbs(B) = 4 * (swarm100 quantity). Records
with swarm100 quantity in [2^125, 2^127) would newly fail.
swarm100 banked only the fail count, not the margin
distribution, so kron_fail_den2 is **unknown from existing
stats** — global maxima (A ~2^54.2 at p=160637, B ~2^71.3 at
p=1759133, different records) do not decide it either way.

Required recheck (one streaming pass, same converter, scored
set): emit kron_fail_den2 count AND floor-log2 histogram of
23*maxAbs(A)*maxAbs(B) (margin distribution, so the next
rescaling does not need another pass), plus scored-set
pack_fail_B recount (§3 caveat). Cost anchor: swarm100 pass
was 413.6s wall under load (258-373s projected unloaded);
this pass is the same shape, no new derivation. Gate: chunk
generation does not start until this RESULT lands.
Contingencies if kron_fail_den2 = k > 0: naive-multiplication
fallback for those k records (checker branch, cost only on
k records), or limb-split B (shrinks the bound quantity);
either is a tail fix like §3(a), not a redesign, provided k
is tail-sized. If k is large (say >1% of scored), reprice
before proceeding — that would mean the x4 ate real margin.

## 5. Chunk count / margin repricing vs 291

Baseline arithmetic (swarm97/swarm100): 291 chunks at 512
records/chunk (291*512 = 148992; scored 148991 = 290 full
chunks + 511), margin predicated on witness_fit_scored =
148991. Current checker shape delivers 107 — margin void.
Den2 repricing:

| variant | fit scored | chunks | margin |
|---|---|---|---|
| current shape | 107 | — | void (-148884) |
| den2, 92 tail dropped (§3d) | 148899 | 291 | -92, needs proven slack >= 92 |
| den2 + overflow chunk (§3a) | 148991 | 292 | restored, +1 chunk (+0.34%) |
| den2 + in-place split (§3b) | 148991 | 291 | restored, checker branch instead |

(148899 pack-ok records repack to 290 full + 419 = 291 chunks,
plus 1 overflow chunk of 92.) Per-chunk checker cost otherwise
unchanged in shape: same 23+23 coefficients/record, A one bit
wider, B one bit wider; the only cost unknowns are the §4
kron tail and wide-encoding cost on one chunk. Recommendation:
**den2 + overflow chunk, 292 chunks**, margin exactly as the
original 291-chunk arithmetic assumed, at +1 chunk.

## 6. Alternatives, priced against den2

1. **Integral-basis change** (index 2048 = 2^11): re-express
   alpha in an O_K basis where it is integral. Fixes
   integrality at the root and might shrink coefficients
   (unknown — unmeasured), but checker algebra changes
   wholesale: g24 reduction in the new basis needs structure
   constants / a new reduction path, eval-at-r needs the
   basis-change bridge, and the checker theorem is reproved
   against a new ring presentation. Highest fixed cost,
   coefficient/pack/kron outcomes all unmeasured, 148992
   records re-derived. Only wins if den2's proof-side audit
   (§1) fails, i.e. if alpha in Z[z]-form is truly required
   downstream in a way a basis change satisfies but A/2 does
   not.
2. **Unit-multiple repair**: per record, search unit multiples
   of alpha landing in Z[z] with packable alpha'. Keeps the
   current checker and 291 chunks *if* it succeeds everywhere,
   but: 148885 searches = a production run with unbounded
   per-record cost, completeness unproven (some records may
   have no small unit multiple), alpha' size after repair
   unmeasured (pack/kron re-open per record), nonuniform
   output. Strictly dominated by den2 on known numbers;
   revisit only if both den2 proof-side and basis change fail.
3. **Den2 (this spec)**: uniform, exact, data already derived,
   one checker restatement + one overflow chunk + one recheck
   pass. Cheapest by a wide margin; residual risks are the
   §1 consumer-shape question and the §4 kron tail, both
   gated before chunk generation.

## 7. Acceptance for the implementation dispatch

Self-test gate first (p=3, §2 mutations incl. den2 mutations),
then §4 recheck pass, then checker + chunks. RESULT must
carry, at minimum:

```
RESULT t12_den2 records=148992 scored=148991 s_dropped=1 sign_plus=74379 sign_minus=74613 pack_fail_A=0 pack_fail_B=<scored recount, expect 91|92> kron_fail_den2=<k> chunks=292 overflow_records=<pack_fail_B> witness_fit_scored=148991 delta_paid=0 grh=1
EXIT:0
```

EXIT:0 iff: self-test passes first try under sign=-N/p;
sign counts match 74379/74613 exactly; pack_fail_A=0;
pack_fail_B in {91,92} and every such record is in the
overflow chunk (none dropped, none in Int64 chunks);
kron_fail_den2 counted with margin histogram banked (k=0, or
k>0 with named fallback per §4); conditions 1-3 verified
exactly per record (reduceModG(A*B)=4*sign*p, A(r)%p=0,
g24(r)%p=0); dupes=0; reconciliation
148992 = 1 S + 148899 Int64-chunk + 92 overflow (adjusting
91/92 per recount) with no residue. Any sign-count swap,
pack_fail_B outside {91,92}, or uncounted kron tail is
EXIT nonzero / chunk generation blocked, reported not patched
silently. delta_paid=0, grh=1 in all cases: this closes a
checker-shape gap, not delta, not GRH.

## Friction footer

Friction: swarm100's stats banked kron_fail=0 without the
margin distribution, so a pure x4 rescaling (den2) cannot be
priced for kron from existing artefacts and needs a full
413s-class recheck pass; likewise pack_fail tail counts were
banked over all records, not the scored set, leaving a 91/92
ambiguity. Smallest fixing rule: every conversion/stats pass
banks (i) floor-log2 histogram of each bound quantity it
tests (kron product, pack maxima), not just fail counts, and
(ii) every tail/fail count on both the raw and scored sets.
Measure: next rescaling variant is priced from banked stats
alone with zero recheck passes, and its RESULT tail counts
match prediction exactly. Secondary friction carried from
swarm100: sign convention §2.3 vs witness — fixed in §2 of
this spec; measure is self-test passing first try with
74379/74613 reproduced.
