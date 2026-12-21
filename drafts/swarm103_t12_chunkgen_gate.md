# swarm103 t12 den2 chunk-generation gate — PLAN ONLY

H2 OPEN. Light planning only: no chunks generated, no checker code,
no Lean, no recomputation in this dispatch. Sources:
`drafts/swarm101_t12_den2_checker_spec.md` (spec) and
`drafts/swarm102_t12_kron4_result.md` (kron gate RESULT, EXIT:0).
delta_paid=0, grh=1 throughout: this closes a checker-shape gap,
not delta, not GRH.

## 0. Gates already discharged / still owed

Discharged by swarm102 (do not re-price, but re-assert in §5):

- Kronecker x4 gate (swarm101 §4): `kron_fail_den2=0` raw and scored,
  max Q = 12980165025955004798291712 (floor_log2=83, p=1759133,
  r=36512), minimum margin 43 bits against 2^127. No fallback branch.
- Pack recount (swarm101 §3 caveat): `pack_fail_A=0`,
  `pack_fail_B=92` raw **and** scored (the dropped S record,
  p=1677323, shard13, r=1048324, is not in the tail; 91|92 resolved
  to 92). The 92 (p,r,shard) identities are banked in
  `drafts/t12_reduced/kron4_stats.json`
  `pack_fail_B_scored_records` and are the overflow-membership
  oracle for generation (§2).
- Sign anchors reproduced exactly under `sign := -N(alpha)/p`:
  sign_plus=74379, sign_minus=74613 raw; scored 74379 / 74612.
- Maxima (scored, copy from stats, never hand-multiply — swarm102
  friction (ii)): maxAbs(A)=20336812961790472 (floor_log2=54,
  p=160637, r=52279; swarm101 §3's ...2976199072 was a digit
  transposition), maxAbs(B)=2939348964210825361932 (floor_log2=71,
  needs 73-bit signed).

Still owed before / during generation — generation is blocked
until both are satisfied as written:

1. **Consumer-shape confirmation** (swarm101 §1, §3 below).
2. **Full per-record `verify_record` conditions 1–3** (swarm101 §7,
   §4 below). swarm102 derived sign/alpha' exactly per record but
   explicitly did **not** re-run verify_record; that debt is paid
   inside the generation pass, per record, before emission — not
   sampled, not deferred to Lean.

## 1. Exact chunk arithmetic (292 chunks)

```
records        = 148992
s_dropped      = 1            (S record above; excluded, never emitted)
scored         = 148991
overflow       = 92           (pack_fail_B scored; B needs >Int64)
int64_records  = 148899       (= 148991 - 92)
int64_chunks   = 291          (= 290 chunks x 512 + 1 chunk x 419)
overflow_chunk = 1 chunk x 92
total_chunks   = 292
reconciliation: 148992 = 1 S + 148899 Int64-chunk + 92 overflow
```

No other split is acceptable. In particular: the 92 are not dropped
(swarm101 §3(d) slack >= 92 was never proven), not limb-split
in place (§3(b)), and B is not widened uniformly (§3(c)). Margin
is exactly the original 291-chunk arithmetic plus one chunk.

## 2. Generation plan (deterministic, streaming)

Preconditions, in order; any failure aborts before records are read
or before output is promoted (§6):

1. Consumer-shape confirmation on file (§3).
2. Overflow B encoding frozen and named in the chunk/manifest
   header before the pass starts: one homogeneous wide encoding
   for the single overflow chunk (swarm101 §3(a): e.g. two-limb or
   Int128 B coefficients; maxAbs(B) floor_log2=71 so either fits
   with headroom), same A encoding and same conditions 1–3 as the
   Int64 chunks. The generator must not silently pick or switch
   encoding mid-pass; the chosen encoding string goes in the
   manifest and the RESULT-adjacent log.
3. Self-test gate first, before any record is touched (swarm101
   §2/§7): p=3 witness (sign=+1, alpha' alternating -1/-3;
   mutations sign_flip / alpha_x2 / wrong_r / alphap_x2 rejected)
   plus den2 mutations (A_x2, B_sign_flip, forgotten-factor-4
   `reduceModG(A*B) = sign*p` rejected; genuine
   `reduceModG(A*B) = 4*sign*p = 12` accepted). First-try pass
   required; a self-test that needs patching mid-dispatch is a
   reported failure, not a silent fix.

Pass shape (memory is critically tight — swarm102 observed
MemAvailable ~278–546MB; design for it, do not discover it):

- Single streaming pass, one shard at a time, reusing
  `drafts/t12_reduced_convert.py` `derive()`/`parse_gp_poly`
  exactly as swarm102 did. No holding all records in memory:
  live state is one Int64 chunk buffer (<=512 records), the
  overflow buffer (<=92 records), counters, and the banked
  92-identity set.
- Canonical order = encounter order streaming shards in the
  converter's existing shard order. No sorting (memory cost and
  identity drift for zero benefit). Record the shard sequence in
  the manifest.
- Per scored record, in this order: derive A=2*alpha,
  B=2*alpha', sign=-N(alpha)/p; run verify_record conditions 1–3
  (§4); classify pack_ok vs overflow by `maxAbs(B) >= 2^63`
  (A must satisfy `maxAbs(A) < 2^63` on every record — a single
  pack_fail_A aborts, it is not a second overflow class); route
  to overflow buffer or Int64 buffer preserving encounter order
  within each stream.
- Overflow membership cross-check: the set of (p,r,shard) routed
  to overflow must equal the banked
  `pack_fail_B_scored_records` set from kron4_stats.json exactly
  (set equality, checked at end of pass; count equality alone is
  not sufficient). Mismatch = abort, reported, not patched.
- Int64 chunks fill sequentially **after** overflow extraction,
  so chunk boundaries are not the original 291-chunk boundaries;
  that is expected and must not be "corrected". Emit a chunk when
  its buffer reaches 512; final Int64 chunk holds the remaining
  419. Overflow chunk emitted once, at end, with exactly 92.
- Per-shard checkpoint line appended to the run log (counts so
  far: records, scored, sign_plus/minus, pack_fail_B routed,
  verify failures, chunks emitted) with resume-from-shard
  support — swarm102 friction (i): the kron4 pass had no
  checkpoint and a kill at shard 15 would have restarted from
  zero. A generation kill must cost at most one shard.
- Output atomicity: chunks written under temporary names / staging
  directory; manifest written last; promotion (rename into final
  location) only after the full §5 acceptance check passes. A
  partial or failed pass leaves no half-promoted chunk set that a
  later dispatch could mistake for complete.
- Manifest (one, written last): encoding string, shard sequence,
  per-chunk record count and first/last (p,r,shard), chunk sizes
  (290x512, 1x419, 1x92), totals reconciling to §1, sign counts,
  verify counters (§4), overflow set-equality verdict. Manifest
  numbers are copied from counters/stats, never hand-computed.

## 3. Consumer-shape confirmation (blocking, pre-generation)

swarm101 §1: den2 restates the checker with alpha := A/2 in K
(not in Z[z]). Before generation, main must confirm in writing
(named consumer, not a verbal assumption) which shape downstream
actually requires:

- **Sufficient:** downstream needs only alpha in O_K with
  N(alpha) = -sign*p (equivalently alpha*alpha' = sign*p), with
  conclusions at p and odd primes, where 2 is a unit. Then den2
  stands, priced at: one checker-theorem restatement + bridge
  lemma (2-unit at odd primes; recovery of conditions 1–2 divided
  by 4 resp. 2). Any downstream use of integrality/valuations at
  primes above 2 must be re-audited explicitly, because
  A = 2*alpha contaminates exactly the 2-adic side.
- **Insufficient:** downstream secretly needs alpha in Z[z] itself.
  Then den2 does not close it, chunk generation does not start,
  and swarm101 §6 alternatives govern (integral-basis change,
  index 2048 = 2^11; or unit-multiple repair). Generating 292
  chunks first and discovering this after is the failure this
  gate exists to prevent.

The confirmation (consumer named, 2-adic audit verdict stated)
is recorded in the generation dispatch/log so the RESULT in §5
is traceable to it. Absence of confirmation = blocked, reported
as blocked, not worked around.

## 4. verify_record conditions 1–3 gate (still owed, per record)

Exact integer arithmetic, every scored record, before emission
(swaps/defects here invalidate the chunk set even if counts
reconcile). With A := 2*alpha, B := 2*alpha',
sign := -N(alpha)/p:

1. `reduceModG(A*B) = 4*sign*p` (constant polynomial).
   [A*B = 4*alpha*alpha' = 4*sign*p. The forgotten-factor-4
   variant `= sign*p` must reject — self-test §2.3.]
2. `A(r) % p = 0` with r in [0,p). [p >= 23, factor 2 a unit
   mod p, no strength lost.]
3. `g24(r) % p = 0`, sign in {+1,-1}, coefficient lengths
   of A and B <= 23.

Counters banked separately: cond1_fail, cond2_fail, cond3_fail
(each must be 0 for EXIT:0), plus parse_fail, norm_fail, dupes
(all 0 in swarm102; any nonzero here is a regression, abort).
A verify failure on any record aborts promotion (§2 atomicity);
the failing (p,r,shard) and condition number are reported.
Failing records are never dropped to make counts fit — dropping
changes the §1 reconciliation and voids the margin argument.

## 5. Acceptance RESULT line format

Generation dispatch reports exactly (field order fixed; values
shown are the required values, not placeholders, except where
noted):

```
RESULT t12_den2_chunkgen records=148992 scored=148991 s_dropped=1 sign_plus=74379 sign_minus=74613 sign_plus_scored=74379 sign_minus_scored=74612 pack_fail_A=0 pack_fail_B=92 overflow_records=92 overflow_set_match=1 kron_fail_den2=0 cond1_fail=0 cond2_fail=0 cond3_fail=0 parse_fail=0 norm_fail=0 dupes=0 int64_records=148899 int64_chunks=291 overflow_chunks=1 chunks=292 chunk_sizes=290x512+1x419+1x92 consumer_shape_confirmed=1 delta_paid=0 grh=1
EXIT:0
```

EXIT:0 iff **all** of: self-test passed first try under
sign=-N(alpha)/p; consumer-shape confirmation on file (§3);
sign counts exactly 74379/74613 raw (74613/74379 = old convention
crept back = EXIT nonzero); pack_fail_A=0; pack_fail_B=92 with
overflow set equality against kron4_stats.json; kron_fail_den2
re-asserted 0 during the pass; cond1/2/3_fail all 0 over all
148991 scored records; parse_fail=norm_fail=dupes=0; chunk sizes
exactly 290x512 + 1x419 + 1x92 = 292 chunks; reconciliation
148992 = 1 + 148899 + 92 with no residue; manifest written and
promotion completed atomically. delta_paid=0, grh=1 in all cases.
Elapsed time and peak-memory observation go in the log/manifest,
not the RESULT line (swarm102's 867.4s under load is the cost
anchor; generation adds verify_record, so budget above it, caps
frozen — a cap raise is Jason's decision, not the generator's).

## 6. Failure modes (each: abort promotion, report, do not patch silently)

- **Sign swap** (74379/74613 inverted): convention regression;
  chunks invalid regardless of other counts.
- **pack_fail_B != 92, or overflow set != banked 92 identities:**
  derivation drift vs swarm102; do not re-bank silently —
  the discrepancy itself is the result to report.
- **pack_fail_A > 0:** unpriced tail; no second overflow class
  exists in this plan. Reprice before proceeding.
- **kron_fail_den2 > 0 on re-assertion:** contradicts swarm102's
  banked histogram (max floor_log2 Q = 83, margin >= 43 bits);
  treat as derivation bug until proven otherwise, not as a
  fallback-branch trigger.
- **Any cond1/2/3 failure, parse/norm failure, or dupe:** record
  identified by (p,r,shard) + condition; never drop-and-continue.
- **Overflow leak:** a pack_fail_B record in an Int64 chunk, or a
  pack-ok record in the overflow chunk — caught by set equality
  (§2) and per-chunk maxAbs(B) audit in the manifest check.
- **Chunk arithmetic residue:** sizes other than 290x512+1x419+1x92,
  total != 292, or reconciliation residue != 0.
- **Consumer-shape unconfirmed or 2-adic audit failing:** blocked
  before generation (§3); if discovered after, chunk set is
  quarantined, not promoted.
- **Encoding unfrozen / switched mid-pass, or overflow chunk not
  homogeneous:** manifest encoding string mismatch = invalid set.
- **Kill / OOM mid-pass:** checkpoint (§2) bounds loss to one
  shard; staging/atomicity ensures no partial set is promoted;
  resume must reproduce identical counters or abort.
- **Self-test failure:** stop before records; fix is a new
  dispatch with its own RESULT, not an in-pass patch.
- **Scope creep:** Lean checking of chunks, checker-theorem
  restatement, and the §3 bridge lemma are separate dispatches
  (Lean serialized, main only). A chunkgen EXIT:0 claims data
  validity under conditions 1–3 only — not Lean acceptance,
  not delta, not GRH removal.

## Friction footer

Friction: (i) Two gates (consumer shape, verify_record 1–3) were
carried as prose caveats across swarm101 §1/§7 and swarm102's
verdict line, easy to lose between dispatches; smallest fixing
rule: every gate-carrying RESULT names its still-owed gates as
explicit fields (here: consumer_shape_confirmed, cond*_fail in
the §5 RESULT), so a later dispatch cannot report EXIT:0 with a
gate silently unmet — measure: chunkgen RESULT carries both
fields and generation does not start without §3 on file.
(ii) swarm102's no-checkpoint friction is priced into §2 as a
per-shard checkpoint + resume requirement rather than rediscovered
at generation scale; measure: a killed generation pass resumes
with at most one shard redone. (iii) Positive: swarm102 banking
the 92 identities (not just the count) makes overflow membership
an exact set-equality check in §2 at zero extra pass cost —
keep banking identities for every tail, not just histograms.
