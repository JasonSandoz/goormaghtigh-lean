# swarm116 t12 P4 — exact script spec (v-first, 959 canonical)

Date: 2026-12-21. Light audit / spec only: no script created or
executed, no git/Lean/GHA/CAS by author; this file only. H2 OPEN;
`delta_paid=0`, `closes=0`, GRH labels whole. Implements P4 of
`swarm116_t12_Planes_spec.md` (§§0–1, §3, §4) on the D0 base
(span 5/7, gap 2). Producer base is `drafts/mumford_gap.py`
`search_v_first` (sympy `factor_list` of `v^2 − f_t`, local/kernel
coords via `orbit_coords`); this note is the exact delta to
retarget it to t12 P4. P4 does **not** reuse crack19's norm
screen: it enters at factorisation, and its divisor enumeration
is strictly larger than mumford_gap's (composite divisors, §2).

## 0. Pinned inputs and screen (assert before any counts)

- Slice t=12, Branch A, g=11, e=23, kerDim=kerDimUpper=7,
  isoUsed=0, certifyResult=0 (GRH=1), omittedModelBadPrimes=[].
  `f12 = f_coeffs(12) = [1] + [4]*23` (coeffs low→high, deg 23).
- Export `drafts/t12_selmer_fast_v3.json`,
  sha256=`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`.
  `orbit_coords.load_export` does not hash: sha256 the raw file
  bytes and assert equality before constructing `Slice(12)`;
  print the digest in RESULT. `Slice(12)` must assert kerDim 7,
  span_local = span_kernel = 5.
- Base coords (F2^7, 0-indexed, pinned export basis):
  D0=`[0,0,0,1,0,1,0]`, D3=`[0,1,0,0,0,0,1]`,
  D6=`[1,0,0,0,0,0,0]`, D7=`[1,0,1,1,0,1,1]`,
  D12=`[0,1,0,0,0,0,0]`, D21=`[1,1,1,0,0,0,0]`,
  D23=D0, D24=`[0,0,1,0,0,0,0]`.
- Screen: `e(c)=(c[4], c[3]^c[5])`; raising iff `e(c)!=(0,0)`;
  types `(1,0),(0,1),(1,1)`. **Two-hit rule:** one raising hit
  ⇒ 6/7 only; 7/7 needs two verified hits of distinct nonzero
  `e` types. No shard stops at the first hit or first type (§4).

## 1. Exact v space, canonicalisation, enumeration, shards

Construct the two distinct-v sets exactly as Planes §3 and
assert sizes before canonicalising (guards generation bugs):

- Sparse-extended: `v = c·y^k + d`, `c ∈ {±1,±2,±3,±4}`,
  `d ∈ [−8,8]`, `k ∈ 0..11`, minus small cell `c ∈ {±1,±2}`,
  `d ∈ [−2,2]`, as trimmed low→high coefficient tuples in a set
  (k=0 duplicates collapse). Assert **1,292** distinct
  (`11·116 + 16`).
- Cubic: deg ≤3, coefficients in `[−2,2]`, trimmed tuples.
  Assert **625** (`5^4`), and assert the two sets are disjoint.
- Canonicalise each set by `v ~ −v`: keep `v=0` once; else keep
  the sign whose highest-degree (first nonzero from the top)
  coefficient is positive. Assert sparse **646**
  (`11·58 + 8` constants `{5,…,12}`), cubic **313**
  (deg 3/2/1/0: 250/50/10/3), union **959**, and
  `canonical ∩ (−canonical) = {0}`. The 2,017 tuple count and
  any ±v double factorisation are rejected (Planes §3).

Enumeration order (pinned here; Planes says "sorted by
(deg v, coefficient tuple ascending)" without fixing tuple
direction): sort key `(deg v, trimmed low→high tuple
lexicographic)`, with `v=0` as tuple `(0,)` in the deg-0 group
(it sorts first either way). Low→high matches mumford_gap's
coefficient convention. Degree histogram, asserted at startup:

| deg v | 0 | 1 | 2 | 3 | 4–11 (each) | total |
|---|---|---|---|---|---|---|
| count | 11 | 68 | 108 | 308 | 58 | **959** |

(deg 0: `0,1,2,5,…,12`; deg 1: sparse 58 + cubic 10; deg 2:
58+50; deg 3: 58+250; deg ≥4: sparse only.) Global indices
0–958 in this order. **Shards P4a–d = index mod 4**, sizes
**240, 240, 240, 239**. Every shard process generates the full
959 list, asserts count/histogram/shard sizes, then filters to
its shard; shard-local ordinals are 0-based within the shard.
Suggested filename (not created here):
`drafts/swarm116_t12_P4.py --shard {0,1,2,3} [--start S]`,
`S` = shard-local resume ordinal (default 0).

## 2. Per-v factorisation and divisor enumeration (exact delta)

For each canonical `v` in shard order (atomic unit of work):

1. Factor exactly: `factor_list(Poly(v*v − f12, Y))` over Z
   (sympy, as mumford_gap). Assert: `deg(v^2 − f12) = 23`
   (always: `2·deg v ≤ 22 < 23`, leading coeff −4);
   reconstruction `content · ∏ p_i^{exp_i} = v^2 − f12` as
   exact `Poly` equality; `Σ exp_i·deg p_i = 23`.
2. Relation calibration per v (mumford_gap precedent, kept):
   over distinct irreducible factors `p_i` monic-normalised
   (divide by leading coeff; Fraction coeffs), with
   `exp_i` odd, XOR of `Slice.coords_of_beta(beta_of_u(p_i))`
   local coords (length 25) must be zero — `div(X−v)=0`.
   Include `c0=0` and deg >11 factors here; ignore content.
   Failure aborts the shard as invalid: no kill recorded.
3. **Divisor enumeration (the delta from mumford_gap, which
   scores irreducible factors only):** Planes §3 requires all
   monic divisors. Qualifying divisors are exactly the
   nonempty products of *distinct* monic-normalised irreducible
   factors (exponent 1 each — squarefree by construction) with
   `1 ≤ deg u ≤ 11` and `c0 = u(0) ≠ 0` (equivalently: no
   included factor has zero constant term). Divisors with a
   squared factor are non-squarefree: never generated, counted
   analytically as `∏(exp_i+1) − 2^{n_distinct}` per v
   (`reject_nonsquarefree`). Deg >11 squarefree subsets are
   not hits (complement deg <12 is the representative if it
   qualifies; Planes §3). A factor with `exp_i ≥ 2` does not
   disqualify `u` containing it once; log the exponent profile
   in the hit/divisor record.
4. Subset-count guard: before generating, DP-count qualifying
   subsets by degree over the distinct factors (exact ints,
   `O(n_distinct · 12)`); assert the generated count equals
   the DP count. If the DP count exceeds a header cap
   (suggested 200,000 per v — judgement; worst case 23 linear
   factors would give ~4M subsets deg ≤11), abort the shard
   as incomplete at this v (v not counted tested; report
   global index, `n_distinct`, factor degrees). Never truncate
   the subset list and call the v tested.
5. Score qualifying divisors in deterministic order
   `(deg u, low→high coeff tuple lexicographic)`:
   `v_mod = v mod u` (exact Fractions, `deg v_mod < deg u`
   asserted), re-assert `u | v^2 − f12` over Q exactly,
   coords via `Slice.coords_of_beta(beta_of_u(u))`.
   - `kernel is None`: `outside_ambient` record, never a hit,
     never forced (t9-defect precedent).
   - Else `e(c)`; assert `(e(c)!=(0,0)) ==
     (f2_rank([d0] + orbit_kernel + [kernel]) == 6)`.
     Disagreement ⇒ pipeline failure: abort, no kill.
   - `e(c)=(0,0)`: in-span divisor record. `e(c)!=(0,0)`:
     raising-hit candidate (§4).
6. **Ramified ruling (Planes §1/§3 silent — main agent to
   ratify before dispatch):** `gcd(u, f12) ≠ 1`, equivalently
   `gcd(u, v_mod) ≠ 1` (includes `v=0`, whose divisors divide
   `f12`), is logged `reject_ramified`, never counted a hit,
   matching P1's `reject_norm_zero`/`w=0` treatment. A P4 null
   is conditional on this ruling; if ratified the other way,
   ramified records must be rescored before any kill is quoted.
7. Deduplication: by exact `u` coeff tuple (Fractions).
   Within a shard, first occurrence (lowest global v index,
   then §2.5 order) owns the record; later occurrences log
   `duplicate_in_shard` with both v indices, never
   double-counted. Ownership vs P1–P3 by profile predicate on
   `u` (non-integer coeffs ⇒ P4-new automatically): P1
   ternary deg 6–11; else P2 sparse profiles deg 5–11
   (Planes §2); else P3a box-2 deg 6–7 / P3b box-2 deg 8
   minus P1∪P2; else P4-new. An owned raising `u` is still
   span evidence counted once globally, credited to the owner
   lane: counters `raising_new_P4` and
   `raising_owned_P1/P2/P3` are kept separate, and a P4 null
   requires both to be zero. Cross-shard duplicates are
   resolved only at merge (§4): shard raising counts are
   shard-local distinct-`u` counts and may double-count across
   shards until merged.

Hit record (per raising candidate, before any span number is
quoted): `(u, v coeffs + global v index + shard, v_mod,
coords, e(c), deg u, factor subset + exponent profile, owner
lane, export sha256, GRH=1, reduction_debt = (deg u == 11))`.
Print one `HIT` line per candidate with all fields. Span is
quoted only after an independent verifier slot not importing
the producer coords path (t18 deg-15 precedent).

## 3. Calibration gate (every shard, before its counts)

Failure of any item invalidates the shard run: no kill, no
null. Calibration factorisations are not counted in shard
`tested`, and composite divisors of calibration v are scored
only by the owning shard in its normal run (other shards check
named factors only), so nothing is double-counted or skipped.

1. Export sha256 assert (§0); `Slice(12)` kerDim 7, span 5.
2. All 8 named gens reproduce §0 coords with `e=0`:
   `d0_coords` = D0 and `orbit_kernel` in sorted-d order
   (3,6,7,12,21,23,24) = D3,D6,D7,D12,D21,D23,D24, dependencies
   D21=D0+D3+D7, D23=D0, D24=D0+D3+D6+D7+D12 asserted, not
   just `e=0`.
3. Enumeration asserts (§1): 1,292 / 625 / disjoint / 646 /
   313 / 959 / histogram / shard sizes 240,240,240,239.
4. In-space factor calibrations (cubic v; the orbit v
   `1+2y^4`, `1+2y^8` are small-cell-excluded, so Φ12/Φ24 are
   **not** P4 calibrations — Planes §1's Φ7/Φ24 pair is
   P1-specific):
   - `v=1`, global index **1** (shard P4b): factors exactly
     `y` (deg 1, `c0=0`) and Φ23 (deg 22), exponents 1;
     qualifying divisors **0**. Exercises both exclusions.
   - `v=1+2y`, global index **48** (shard P4a): irreducible
     factors include Φ3 (deg 2) and Φ7 (deg 6), both
     qualifying with `e=(0,0)` and coords D3/D7, and Φ21
     (deg 12, excluded by degree), each with exponent ≥1
     (exact exponents/remainder not asserted here).
   - `v=1+2y^2`, global index **144** (shard P4a): factors
     include Φ6 (deg 2), qualifying, `e=(0,0)`, coords D6.
   Relation check (§2.2) must pass for all three.
5. No mutation control is asserted: none was computed in this
   slot, and carrying a number from another slice/lane is the
   exact failure P1's spec flagged (norm 683). If one is
   wanted, its exact factorisation must be precomputed and
   pinned in the script header by whoever writes it.

## 4. Run discipline: cap, prefix, merge, kill/acceptance

- Hard cap 300s per shard slot, deadline checked between v
  (v atomic). After each completed v print a flushed
  `PROGRESS global_idx=… divisors=… raising=…` line, so a
  slot-killed shard still yields an exact tested prefix from
  its log. `tested` counts only fully completed v; resume
  with `--start` = next shard-local ordinal. Timeout/crash/
  subset-cap abort kills nothing: report tested prefix +
  last global index; suffix open and resumable.
- Early stop: a shard stops early only if it alone banks two
  raising candidates of **distinct** nonzero `e` types
  (`complete_shard=0 stop=two_e_types_candidate` + prefix;
  suffix unsearched, not absent). Types split across shards
  are found at merge; other shards run to completion unless
  the main agent stops them after the verifier confirms two
  types. If verification rejects a hit, resume from the
  prefix with the surviving type still banked. One `e` type
  only: run to completion/timeout; outcome span 6/7, gap 1,
  continuation screen per Planes §4.
- Per-shard RESULT must carry: `shard`, `shard_size`,
  `start`, `tested` (shard-local completed v, cumulative with
  `--start`), `last_global_index`, `complete_shard`,
  `factorisations`, `distinct_u`, `qualifying_divisors`,
  `in_span`, `raising_by_e` (counts for `(1,0),(0,1),(1,1)`
  separately, shard-local distinct u), `raising_new_P4`,
  `raising_owned_P1/P2/P3`, `reject_nonsquarefree`,
  `reject_ramified`, `outside_ambient`, `duplicate_in_shard`,
  `calib_ok`, `sha256`, `GRH=1`, `delta_paid=0`, `closes=0`.
- Merge (main agent, after all four shards): deduplicate
  raising/in-span records across shards by exact `u`, owner =
  lowest global v index (P1–P3 predicate ownership first);
  merged distinct raising by `e` type is the only quotable
  count. **P4 null** = all four shards complete
  (`tested` 240+240+240+239=959), calibration passed,
  merged raising zero (new and owned): kills exactly the 959
  canonical v factorisations' qualifying divisors (Planes
  §4), conditional on the §2.6 ramified ruling. One shard
  null kills only its 239/240-v subset. Two distinct verified
  `e` types ⇒ span 7/7 enlarged-Γ cond2-vacuity candidate
  (GRH-labelled; S1b retirement only; saturation/delta_class/
  H2 unchanged); one type ⇒ 6/7, remaining lanes are the
  second-hit search.
- Expected cost (judgement): 240 deg-23 sympy factorisations
  per shard, mumford_gap v-first precedent at eight slices;
  subset enumeration is the unbounded term and is capped by
  §2.4. 300s caps with prefix reporting carry the risk, as
  pre-registered. No cap raise is authorised by this spec.
- Sequence: P4a–d in parallel disjoint slots, priority below
  t17/t18 gap-1 hunts and after P1+P2 (Planes §4); payoff
  ceiling enlarged-Γ cond2 vacuity / S1b retirement only.
  Nothing here closes t12 or H2; no generator was searched
  for in this slot.

RESULT swarm116_t12_P4_spec base=mumford_gap_search_v_first target=t12 canonical_v=959(sparse646+cubic313,distinct1917) enumeration=deg_then_lowhigh_tuple histogram=11,68,108,308,58x8 shards_mod4=240,240,240,239 divisors=all_squarefree_subsets_deg1_11_c0ne0 mumford_irreducible_only=rejected DP_subset_guard=1 subset_cap_per_v=200000_judgement screen=e=(c4,c3xor_c5) calib=v1_idx1_zero_qualifying,v1+2y_idx48_Phi3_Phi7_e0,v1+2y2_idx144_Phi6_e0 gens8_e0=1 relation_divXminusv_per_v=1 ramified_reject=proposed_ratify_before_dispatch dedup=exact_u_owner_predicate_P1P2P3_then_lowest_v_index sha256_assert=added sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 cap_s_per_shard=300 prefix_per_v_progress=1 two_distinct_e_stop=1 first_hit_stop=0 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: mumford_gap's v-first scores irreducible factors
  only, while Planes §3 requires all monic divisors — the
  composite-divisor enumeration, its subset-explosion guard,
  and cross-shard/P1–P3 dedup accounting are all new surface
  the precedent does not cover; Planes also left the
  coefficient-tuple direction in the enumeration order and
  the ramified (`gcd(u,f12)≠1`, incl. `v=0`) ruling unstated,
  and its §1 calibration pair (Φ7/Φ24) is P1-specific, so P4's
  in-space calibrations (Φ3/Φ6/Φ7 via cubic v, indices
  1/48/144) had to be derived from the orbit families.
- Guessed: subset cap (200,000/v) and runtime within the 300s
  shard caps — both judgement; counts, histogram, shard sizes,
  calibration indices, screen, and kill logic are exact from
  Planes/D0. The ramified rejection is a proposed ruling
  flagged for ratification, not a Planes quote; a null quoted
  without that ratification would overclaim.
- Rule that would help: producer specs state divisor-vs-factor
  enumeration, tuple direction in sort keys, and ramified/
  `c0=0`/degree exclusion rulings explicitly per lane, with
  calibration objects checked to lie in that lane's space
  (third recurrence of calibration/order provenance friction
  in the t12 lanes, after gap_next and P1).
