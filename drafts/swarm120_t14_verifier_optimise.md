# t14 verifier optimisation (swarm120, static profile only)

Banked (parent): shard0 verifier 326.3 ms/rec, 2750/14165 verified in
cap900, EXIT:124, rejected=0, projected 4620 s/shard
(`drafts/banked_t14_verify_shard0/slot.log`, run 50969538513).
Single-shard cap900 needs <= 900000/14165 = 63.5 ms/rec: a 5.2x speedup.
No cap raise proposed. delta_paid=0, GRH label whole, closes=0.

## 1. Where the 326 ms goes (static op count, n=27)

Verify path: `bddf_t14_shards.verify_logs -> verify_record ->
bddf_prime_witness.verify(t=14, index=8192)`. Per record:

| stage | exact op count | est. |
|---|---|---|
| parse (`records_from_log`+`parse_gp_poly`) | measured 1.1 s/14165 | 0.08 ms |
| `is_prime`, `gmod`, alpha-in-prime, `plateau_weight` | ~27 modular pows | <0.1 ms |
| integrality `charpoly_integral(A,den,27)` | see below | ~310 ms |
| `mult_matrix` | 27 cols x `reduce_mod_g` (26x27) = 18,954 int ops | 2-4 ms |
| `bareiss_det` | sum_{m=1}^{26} m^2 = 6,201 iterations, big-int mult/sub/exact-div | 2-5 ms |

The killer is `charpoly_integral`, taken on **every** record because
`den>1` always: stride-37 sample of banked shard0 (383 records) has
den=2 in 383/383, len(coeffs)=27 in 379/383 (structural: alpha comes
from integral-basis coords, index 8192=2^13). Faddeev-LeVerrier as
coded does n=27 iterations of a full n x n x n matrix product over
`Fraction`: 27 x 27^3 = **531,441 Fraction multiply-adds** per record,
each with gcd normalisation on numerators growing like house(alpha)^k.
531k ops at the measured 326 ms/rec is 0.61 us/Fraction-op, i.e. this
one stage is >=94% of wall time; everything else is bounded by
~25k plain-int loop iterations. Optimising Bareiss/parse first would
be optimising the rounding error.

## 2. Exact replacement: integrality via trace power sums + Newton

Same mathematical content, no new trusted data, no PARI. alpha=A/den,
A in Z[z], deg<27. alpha integral iff its characteristic polynomial
x^27 - e1 x^26 + ... + (-1)^27 e27 has e_k in Z for all k. Newton
identities give e_k from power sums p_i = Tr(alpha^i), i=1..27:

    e_0 = 1,  e_k = (1/k) * sum_{i=1}^k (-1)^{i-1} e_{k-i} p_i

so it suffices to compute p_i exactly and check the 27 scalar e_k
(Fractions) have denominator 1. (Checking p_i in Z alone would NOT
suffice -- Newton divides by k -- the e_k check is the exact one,
equivalent to the current charpoly test.)

p_i cheaply: iterate B_1 = A, B_{i+1} = B_i * A mod g over Z
(convolution 27x27=729 mult-adds + existing `reduce_mod_g`
26x27=702 ops), and p_i = (sum_j B_i[j] * s_j) / den^i where
s_j = Tr(z^j), j=0..26, precomputed once from g's coefficients
(c_j=4 for 1<=j<=26): s_0=27, s_i = -4*(s_1+...+s_{i-1}) - 4i
(check: s_1=-4 = -[z^26]g, s_2=8). Total per record:
26 x (729+702+27) ~= 38k plain-int loop iterations, coefficient bits
growing to at most a few hundred (house(alpha)^27 scale), plus 27
scalar Newton steps. Works for any den, not just den=2; keep
`charpoly_integral` only as a self-test reference.

Predicted cost: 38k iterations at 150-250 ns (CPython loop + big-int)
= 6-10 ms, plus unchanged mult_matrix+Bareiss 4-9 ms, plus <0.2 ms
rest => **10-20 ms/rec, central estimate 15 ms/rec** (vs 326.3 now,
~22x). Shard0: 14165 x 15 ms ~= **212 s** (range 140-285 s), inside
cap900 with 3-6x headroom; even a 3x estimate error (45 ms/rec,
638 s) still fits under the 63.5 ms/rec threshold. Full fold
348,145 records: ~5,222 s aggregate CPU, ~212 s wall if the 32
per-shard slots run parallel (shard0 is the largest).

## 3. Fallback if measurement refutes the estimate: sub-shard chunking

No math change: slice each shard log into record-chunks and verify
chunks as separate cap900 slots (needs `--offset/--limit` slicing in
`verify_logs` or pre-split logs, distinct target wrapper per chunk,
aggregate counts/W_paired_plateau by summation over the partition,
dedupe automatic by construction). At the current 326.3 ms/rec,
chunk=2000 rec => 653 s + ~1 s parse per slot (27% headroom);
shard0 = 8 chunks, whole fold ~= 175-200 slots. Chunk=2500 (816 s)
is too close to cap. General rule if optimised rate is r ms/rec
and r > 63.5: chunk = floor(700000/r) records. Chunking alone is
viable but wasteful (175+ slots vs 32); use only as contingency.

Rejected: multiprocessing alone (even a perfect 4x on unverified
runner cores gives 4620/4 = 1155 s > 900); PARI `nfnorm`/bnf
(reintroduces the trust the exact verifier exists to remove);
probabilistic modular norm (certificate must be exact, and a
Hadamard-bound CRT needs dozens of primes -- more Python ops than
Bareiss); skipping integrality when den=2 (A/2 in O_K is a real
condition, index 2^13 does not make it automatic).

## 4. Implementation + acceptance spec (parent dispatches)

1. Patch `bddf_prime_witness.verify`: replace `charpoly_integral`
   call with trace-Newton `integral_via_traces(A, den, n)` as in
   section 2 (s_j derived in-code from g coefficients, not hardcoded
   magic numbers; general n=2t-1 so other t benefit too).
2. Self-test: existing mutations still REJECTED (incl. den=2
   non-integral case); cross-check new vs old integrality verdicts
   on toy records and on a capped prefix (e.g. first 200) of banked
   shard0 -- must agree 200/200, all VERIFIED.
3. Re-run shard0 verifier slot at cap900, same wrapper shape:
   accept iff EXIT:0, RESULT pass=1, verified=14165, rejected=0,
   unverified=0, and ms_per_rec <= 63.5 (predicted ~15). Then
   dispatch remaining 31 per-shard verifier slots in parallel,
   each predicted <=212 s; aggregate + W_S scorer as already owed.
4. If shard0 lands >63.5 ms/rec: do not raise cap; fall back to
   section 3 chunking sized by the measured rate.

RESULT swarm120_t14_verifier_optimise bottleneck=charpoly_integral_faddeev_fraction_matmul_531441_ops_per_rec_ge94pct den_eq_2_sample_383of383 fix=trace_power_sums_plus_newton_exact_38k_int_ops predicted_ms_per_rec=10-20_central15 shard0_predicted_s=212_range140-285 cap900_threshold_ms_per_rec=63.5 fallback_chunk2000_rec_653s_per_slot_approx175_slots rejected=multiprocessing_only,pari_norm,probabilistic_modular_norm,skip_integrality lean_run=0 gha_run=0 git_run=0 cas_run=0 delta_paid=0 grh=1 closes=0 EXIT:0

Friction footer: the verifier's cost was mispriced by shape, not by
record count -- a den>1 branch that fires on 100% of records turned
an O(n^3)-Fraction integrality test into the whole budget while the
exact norm (the part that looks expensive) is <3%. Rule: before
pricing any exact verifier slot, grep for den>1-style conditional
branches and check their firing rate on a banked sample; a branch
that always fires is not a branch, it is the algorithm. Measure:
next t14 artefact = patched verifier shard0 slot.log with
ms_per_rec; prediction above is falsified if it exceeds 63.5.
