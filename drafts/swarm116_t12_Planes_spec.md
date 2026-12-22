# swarm116 t12 P-lanes — exact producer spec under D0 span 5/7

Date: 2026-12-21. Light audit / spec only: no execution, git, Lean,
GHA, or CAS by author; this file only. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole. Supersedes the producer counts/screen
in `swarm116_t12_gap_next.md` §3 wherever they differ; that file's
6/7 premise is rejected by `swarm116_t12_D0_recompute.md`.

## 0. Pinned base and screening test (verbatim from D0)

- Slice t=12, Branch A, g=11, e=23, kerDim=kerDimUpper=7,
  isoUsed=0, certifyResult=0 (GRH=1), omittedModelBadPrimes=[].
- Export `drafts/t12_selmer_fast_v3.json`,
  sha256=`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`.
  All coords are F2^7 in this export's kernel basis, 0-indexed.
- Known span = **5/7, gap 2**. Greedy basis {D0,D3,D6,D7,D12}:
  D0=`[0,0,0,1,0,1,0]`, D3=`[0,1,0,0,0,0,1]`,
  D6=`[1,0,0,0,0,0,0]`, D7=`[1,0,1,1,0,1,1]`,
  D12=`[0,1,0,0,0,0,0]`. Non-basis: D21=D0+D3+D7,
  D23=D0, D24=D0+D3+D6+D7+D12. No sixth-generator record exists;
  6/7 is rejected, not pending.
- Annihilator basis: `w1=[0,0,0,0,1,0,0]`, `w2=[0,0,0,1,0,1,0]`.
- **Screen:** a candidate with coords `c` raises the span iff its
  evaluation `e(c) = (w1·c, w2·c) = (c[4], c[3]^c[5]) ≠ (0,0)`.
  The three raising types are `(1,0)`, `(0,1)`, `(1,1)`.
- **Two-hit rule (the D0 correction):** one raising hit ⇒ 6/7 only.
  Span-full 7/7 needs two raising hits whose evaluations are
  distinct nonzero values (equivalently span F2^2). Lanes therefore
  do **not** stop at the first hit; they stop early only when two
  distinct nonzero `e` types are banked and independently verified,
  or run to completion/timeout. Priority stays below t17/t18 gap-1
  hunts; payoff ceiling is enlarged-Γ cond2 vacuity / S1b
  retirement only (t12 cond2 already landed GRH-conditional;
  saturation and delta_class are not bought).

## 1. Common producer contract (P1–P4)

- Machinery (crack19/20 precedent, per gap_next §3): batch norm
  screen (Norm(f12 mod u) a nonnegative square; F_p determinant
  screen, 10 primes 101–149) → exact norm → v reconstruction →
  exact `u | v^2 − f12` → coords via orbit_coords/mumford_gap
  machinery against the pinned export → `e(c)` screen above.
  P4 enters at the factorisation step (§3).
- A **raising hit** requires all of: `u` monic, `1 ≤ deg u ≤ 11`,
  `c0 ≠ 0`, `u` squarefree, `deg v < deg u`, exact divisibility
  `u | v^2 − f12` over Q, coords recomputed in the pinned basis,
  and `e(c) ≠ (0,0)`. Exact divisors with `e(c)=(0,0)` are
  in-span records, not hits. Non-squarefree / `c0=0` / out-of-degree
  candidates are logged with reason, never counted as hits.
- Hit record (per hit, before any span number is quoted):
  `(u, v, coords, e(c), deg u, export sha256, GRH=1 label,
  lane + enumeration index, reduction-debt flag if deg u = g or a
  φ>g generator would enter the basis)`, plus an independent
  verifier slot not importing the producer's coords path
  (t18 deg-15 mismatch precedent).
- Deterministic enumeration in every lane (orders stated below) so
  a timeout reports an exact tested prefix (count + last index)
  and is resumable. **Timeout = inconclusive for the untested
  suffix, never a kill.** Lane cap 300s each, as pre-registered.
- Calibration gate before screening counts: the coords pipeline
  must reproduce `e=0` for all 8 named gens (D0,D3,D6,D7,D12,D21,
  D23,D24, coords in D0) and P1 must recover Φ7 (deg 6) and Φ24
  (deg 8) as exact in-span divisors. (Φ12 is deg 4, not in P1;
  gap_next's calibration list is corrected here.) Calibration
  failure invalidates the lane run: no kill is recorded.
- Disjointness P1 > P2 > P3 by profile predicate (not list
  subtraction). P4 is v-space and can yield u already owned by
  P1–P3: deduplicate by exact `u` polynomial, first lane owns it,
  duplicates are logged, never double-counted as hits.

## 2. P1–P3: exact spaces and counts

Counts below are exact assigned counts after priority exclusions,
not raw profile sizes. (gap_next quoted raw sizes 47,320 / 75,000 /
312,500 for P2/P3a/P3b; the exclusions are computed here.)

### P1 — ternary, deg 6–11: 176,904

`u` monic, `m = deg u ∈ 6..11`, all coefficients in {−1,0,1},
`c0 ∈ {−1,1}`. Count `Σ_{m=6}^{11} 2·3^{m−1}`
= 486+1,458+4,374+13,122+39,366+118,098 = **176,904**.
Enumeration: `m` ascending, then coefficient tuple
`(c0,c1,…,c_{m−1})` lexicographic over (−1,0,1) with `c0≠0`.
Calibrations in-space: Φ7, Φ24 (both `e=(0,0)` expected).

### P2 — sparse, deg 5–11, excluding P1: 45,900

Two profiles, `u` monic, `m ∈ 5..11`, and `u` not in P1:

- Trinomial `y^m + a·y^k + b`, `1 ≤ k < m`,
  `a,b ∈ [−8,8]\{0}`: raw `(Σ_{m=5}^{11}(m−1))·16^2 = 49·256
  = 12,544`. P1 overlap (ternary, m≥6): `45·4 = 180`.
  Assigned **12,364**.
- Quadrinomial `y^m + a·y^k + b·y^l + c`, `m > k > l ≥ 1`,
  `a,b,c ∈ [−3,3]\{0}`: raw `(Σ_{m=5}^{11} C(m−1,2))·6^3
  = 161·216 = 34,776`. P1 overlap (ternary, m≥6): `155·8 = 1,240`.
  Assigned **33,536**.

Trinomial/quadrinomial are disjoint by term count (3 vs 4, all
named coefficients nonzero). P2 total **45,900**.
Enumeration: trinomials first (`m,k,a,b` ascending), then
quadrinomials (`m,k,l,a,b,c` ascending), skipping P1-profile
tuples by predicate and counting skips (must total 1,420).
Profile-skip calibration: Φ24 = `y^8 − y^4 + 1` is
trinomial-profile but P1-owned; P2 must skip, not test, it.
Note on m=5: this overlaps the larger-reading mumford_gap deg-5
box, but D0 adjudicated that box **not on record as searched** at
t12, so m=5 is retained as first banked search, explicitly not
claimed disjoint from the hypothetical box.

### P3a — dense box |c|≤2, deg 6–7, excluding P1∪P2: 71,524

`u` monic, `m ∈ {6,7}`, coefficients in [−2,2], `c0 ∈ {±1,±2}`,
excluding P1 (ternary) and P2 (sparse) profiles. Every ≤4-term
box-2 polynomial is P1- or P2-profile, so the exclusion is exact:

| m | raw `4·5^{m−1}` | P1 | P2-in-box (tri+quad) | P1∩P2 | assigned |
|---|---|---|---|---|---|
| 6 | 12,500 | 486 | 80+640=720 | 20+80=100 | **11,394** |
| 7 | 62,500 | 1,458 | 96+960=1,056 | 24+120=144 | **60,130** |

(P2-in-box: trinomial `a,b∈[−2,2]\{0}` gives `16` per `(m,k)`;
quadrinomial `a,b,c∈[−2,2]\{0}` gives `64` per exponent pair;
P1∩P2 is the ternary subcase, `4` resp. `8` per position.)
P3a total **71,524**. Enumeration: `m` ascending, coefficient
tuple lexicographic over (−2,−1,0,1,2) with `c0≠0`, skipping
P1/P2 profiles by predicate (skips must total 3,476).

### P3b — dense box |c|≤2, deg 8, excluding P1∪P2: 306,866

Same definition, `m=8`: raw `4·5^7 = 312,500`; P1 `4,374`;
P2-in-box `112+1,344 = 1,456`; P1∩P2 `28+168 = 196`;
assigned **306,866**. Shard by `c0` sign if needed:
`c0>0` and `c0<0` shards are exactly **153,433** each by
coefficient-sign symmetry. Enumeration as P3a (skips total 5,634).
Largest lane: if P3a's measured screen rate is < ~1,100 u/s,
run the two sign shards as separate ≤300s slots rather than
raising the cap.

P1–P3 assigned total: 176,904 + 45,900 + 71,524 + 306,866
= **601,194** distinct u candidates, pairwise disjoint.

## 3. P4 — v-first factor extension: 959 canonical factorisations

gap_next counted 2,017 v-tuples; that double-counts. Exact
distinct-v accounting:

- Sparse-extended `v = c·y^k + d`, `c ∈ {±1,±2,±3,±4}`,
  `d ∈ [−8,8]`, `k ∈ 0..11`, minus mumford_gap's small cell
  `c ∈ {±1,±2}`, `d ∈ [−2,2]`: as polynomials this is
  `k≥1`: `11·(8·17 − 4·5) = 1,276`, plus `k=0` constants
  `{±5,…,±12}`: `16`, total **1,292** distinct v
  (tuple count 1,392 includes 100 k=0 duplicates/excluded
  constants).
- Cubic `v` deg ≤3, coefficients in [−2,2]: `5^4 = ` **625**
  distinct v, disjoint from the sparse-extended set (any
  deg≤3 sparse v with coefficients in [−2,2] lies in the
  excluded small cell; the rest has a coefficient outside
  [−2,2]). Overlap with mumford_gap's quadratic/linear cells is
  retained under the same not-on-record adjudication as P2 m=5.
- `v` and `−v` give identical `v^2 − f12`. Canonicalise by
  first nonzero coefficient (highest degree) positive, `v=0`
  kept once: sparse **646** + cubic **313** = **959**
  factorisations. (Sparse canonical: per `k=1..11`,
  `4·17 − 2·5 = 58`, so `11·58 + 8` constants `= 646`. Cubic
  canonical by degree: 250+50+10+3 = 313.)

Per canonical v: factor `v^2 − f12` over Q exactly; enumerate
monic divisors `u` with `1 ≤ deg u ≤ 11`, `c0 ≠ 0`; reduce
`v mod u`; apply the §1 hit contract (squarefree, exact
divisibility is automatic but re-asserted, coords, `e(c)`);
deduplicate `u` against P1–P3 ownership and within P4.
Divisors of deg >11 are not recorded as hits (their complementary
factor has deg <12 and is the canonical representative if it
qualifies). Shard P4a–d by index mod 4 in the canonical-v
enumeration sorted by (deg v, coefficient tuple ascending):
shard sizes **240, 240, 240, 239**, each ≤300s, prefix-reporting
as in §1. (gap_next's `(k mod 2, sign c)` partition is undefined
for cubic v and is replaced by this.)

## 4. Kill / acceptance, pre-registered

- **Lane null** (full assigned count tested, calibration passed,
  no raising hit): kills exactly that lane's stated cell — P1
  ternary deg 6–11; P2 sparse deg 5–11 non-ternary profiles as
  defined; P3a/P3b dense box-2 deg 6–7 / 8 minus P1∪P2; P4 the
  959 canonical v factorisations' qualifying divisors. Report
  `tested=<assigned count>`, screen survivors, exact in-span
  divisors, raising hits by `e` type (all zero for a null).
- **Lane incomplete** (timeout/crash): kills nothing. Report
  tested prefix count + last enumeration index; suffix remains
  open and resumable. A lane whose calibration gate fails is
  invalid, not null.
- **One `e` type found** (≥1 verified raising hit, all of one
  type): span 6/7, gap 1 — not closed. Remaining lanes continue
  (they are the second-hit search). Continuation screen for the
  last dimension: type `(1,0)` ⇒ need `c[3]^c[5]=1`; type
  `(0,1)` ⇒ need `c[4]=1`; type `(1,1)` ⇒ need
  `c[4]^c[3]^c[5]=1`.
- **Two distinct nonzero `e` types verified**: span 7/7,
  enlarged-Γ cond2-vacuity candidate (GRH-labelled; S1b
  retirement only; saturation/delta_class/H2 unchanged).
  Remaining producer lanes may stop by success; unsearched cells
  are recorded as unsearched, never as absence.
- **All P1–P4 complete, zero raising hits**: no raising generator
  in the union of the stated cells; span stays 5/7, gap 2. This
  is not a height bound and not non-existence at deg ≤11 (dense
  box >2, sparse coefficients beyond P2 ranges, dense deg 9–11
  are unsearched). Next step is a main-agent call: price P5
  (dense box-2 deg 9, 25 shards × 62,500 raw per gap_next) using
  P3b's measured rate, or accept q_computed cond2 as final at t12.
  No cap raise is authorised by this spec.
- **All complete, exactly one `e` type**: span 6/7 as above;
  same P5-vs-accept call, now for a gap-1 hunt with the
  continuation screen stated.

Sequence: P1+P2 first (cheapest, calibrations in-space), P3a,
P3b (sign-sharded if rate requires), P4a–d in parallel disjoint
slots; on any hit, verifier slot before quoting span; on two
types, registry/Lean path per gap_next §4. Nothing here closes
t12 or H2; no generator was searched for in this slot.

RESULT swarm116_t12_Planes_spec base_span=5/7 gap=2 screen=c4_or_c3xor_c5 e_types=(1,0),(0,1),(1,1) two_hits_distinct_e_required=1 P1_ternary_m6_11=176904 P2_sparse_m5_11_exclP1=45900(tri12364+quad33536,raw47320,skips1420) P3a_box2_m67_exclP1P2=71524(m6_11394+m7_60130,raw75000) P3b_box2_m8_exclP1P2=306866(sign_shards153433x2,raw312500) P123_total=601194 P4_vfirst_canonical=959(sparse646+cubic313,distinct_v1917,tuple_count2017_rejected) P4_shards=240,240,240,239 lane_cap_s=300 timeout_kills=0 calibration=Phi7_Phi24_e0 sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: gap_next's P2/P3 counts were raw profile sizes, not
  assigned counts after its own P1>P2>P3 priority, and its P4
  count was v-tuples (100 k=0 duplicates, ±v double factorisation,
  a shard predicate undefined for cubic v); its P1 calibration
  list included Φ12 (deg 4, out of lane) and called Φ7
  quadrinomial-profile (it has 7 terms). Each needed recomputation
  before the spec could be dispatched as exact.
- Guessed: lane runtimes only (300s caps + prefix reporting carry
  that risk; P3b sign-shard trigger ~1,100 u/s is judgement from
  gap_next). Counts, exclusions, screen, and kill logic are exact
  combinatorics / verbatim D0. Whether mumford_gap's larger boxes
  ever ran remains not-on-record per D0; P2 m=5 and P4 cubic
  overlaps are retained and labelled on that basis, not hidden.
- Rule that would help: producer specs quote assigned counts after
  priority exclusions (with skip totals as an implementation
  assertion), canonicalise ±v / duplicate tuples before counting
  factorisations, and check calibration objects actually lie in
  the lane's space. Raw profile sizes in a brief become wrong
  denominators in every downstream null report.
