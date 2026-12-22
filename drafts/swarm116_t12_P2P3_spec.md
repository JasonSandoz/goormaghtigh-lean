# swarm116 t12 P2/P3 — exact script adaptation spec (sparse + dense box-2)

Date: 2026-12-21. Light audit / spec only: no script created or
executed, no git/Lean/GHA/CAS by author; this file only. H2 OPEN;
`delta_paid=0`, `closes=0`, GRH labels whole. Implements P2, P3a,
P3b of `swarm116_t12_Planes_spec.md` (§§0–2, §4) on the D0 base
(span 5/7, gap 2), as the companion to
`swarm116_t12_P1_script_spec.md`. Producer base is
`drafts/crack19.py`; this note is the exact delta to retarget it,
nothing more. One correction to Planes §2 prose (counts unchanged):
see §3 binomial note.

## 0. Pinned inputs (assert before any screening counts)

- Slice t=12, Branch A, g=11, e=23, kerDim=kerDimUpper=7,
  isoUsed=0, certifyResult=0 (GRH=1), omittedModelBadPrimes=[].
- Export `drafts/t12_selmer_fast_v3.json`,
  sha256=`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`.
  As in the P1 spec, crack19/`orbit_coords.load_export` does not
  hash the export: sha256 the raw file bytes, assert equality
  before constructing `Slice(12)`, print the digest in RESULT.
- Base span 5/7, greedy basis {D0,D3,D6,D7,D12}, coords (F2^7,
  0-indexed, pinned export basis):
  D0=`[0,0,0,1,0,1,0]`, D3=`[0,1,0,0,0,0,1]`,
  D6=`[1,0,0,0,0,0,0]`, D7=`[1,0,1,1,0,1,1]`,
  D12=`[0,1,0,0,0,0,0]`; non-basis D21=`[1,1,1,0,0,0,0]`
  (=D0+D3+D7), D23=D0, D24=`[0,0,1,0,0,0,0]`
  (=D0+D3+D6+D7+D12).
- Screen: `e(c)=(c[4], c[3]^c[5])`; raising iff `e(c)!=(0,0)`;
  types `(1,0),(0,1),(1,1)`. **Two-hit rule:** one raising hit
  ⇒ 6/7 only; 7/7 needs two verified hits of distinct nonzero
  `e` types. No lane stops at the first hit (Planes §4).

## 1. Common adaptation delta: crack19 → P2/P3

Suggested filenames (not created here):
`drafts/swarm116_t12_P2.py` and `drafts/swarm116_t12_P3.py`
(P3 takes `--lane {P3a,P3b,P3b-neg,P3b-pos}`; both take
`--start-index` for resume and a 300s cap constant). Shared delta:

1. Constants: `TARGETS=[12]`, `EXPECTED_SPAN={12:5}`,
   `EXPECTED_KER={12:7}`;
   `SCREEN_PRIMES=[101,103,107,109,113,127,131,137,139,149]`
   unchanged. Delete the C19 D14 adjunction block (`D14_U`,
   `if t==19`), crack19's t17/t18/C19 calibrations, and its
   t17 mutation control (norm 683 — slice-specific, do not carry
   the number into a t12 script; no t12 mutation norm is asserted
   here because computing one is execution, out of scope).
2. **Generator interface (the load-bearing change).** crack19's
   `screen(t,m)` hard-codes `ternary_coeffs(m)`. Replace with a
   lane generator yielding, per degree segment, `(rows, indices,
   skips)` where `rows` is an `(N,m)` int64 array of
   `(c0,…,c_{m-1})` in the exact enumeration order of §2/§3
   (assigned candidates only), `indices` the matching global
   enumeration indices, and `skips` the count of raw tuples
   skipped by predicate in that segment. `batch_norm_mod_p` /
   `mul_y_batch` / `qr_mask` are reused verbatim — they already
   take arbitrary `(N,m)` coefficient rows (negative entries are
   reduced mod p inside). The screen must carry `indices`
   through every prime's keep-mask alongside `rows`: crack19
   returns bare `u` lists and loses enumeration position, which
   would make hit indices and tested-prefix reporting
   unrecoverable. Assert per segment: `len(rows)` = assigned
   count in the §2/§3 tables, `skips` = table skip count, first
   and last rows as stated there.
3. Machinery reused verbatim: `pari_sqrt` (PARI only on
   exact-norm passers, function-wrapped, stdin closed, RESULT
   asserted, `nfbasistoalg` conversion), `reconstruct_v_exact`
   (factorisation, componentwise sqrt, CRT, exact
   `u | v^2 − f12` assertion), mumford_gap
   `Slice/f_coeffs/remainder_mod_monic/norm_in_algebra/
   is_square_int`. `f12` enters only via `f_coeffs(12)` /
   `remainder_mod_monic(12,u)`. The reducible-`u` CRT regression
   (`reconstruct_v_exact(18, Φ6·Φ12 coeffs, w=−3)`) may be kept
   verbatim as a labelled code-path unit test; it is not t12
   evidence.
4. Scoring by kernel coords + `e(c)`, rank as cross-check, per
   exact divisor (same as P1 spec §2.4):
   - `kernel is None`: log `outside_ambient`, never a hit, never
     forced (mumford_gap t9-defect precedent).
   - else assert `(e(c)!=(0,0)) == (f2_rank(base_kernel+[kernel])
     == 6)`. Disagreement ⇒ pipeline failure: abort lane, no
     kill recorded.
   - `e(c)=(0,0)`: exact in-span divisor record.
     `e(c)!=(0,0)`: raising-hit candidate (§4).
   - Count exact divisors **per `u`, once**: if
     `reconstruct_v_exact` returns both `v` and `−v`, that is one
     divisor / one hit, with one recorded `v`. (crack19 counts
     per `v`; do not inherit that.)
5. Rejection accounting: separate counters `reject_w_zero`,
   `reject_norm_zero` (gcd(u,f12) nontrivial),
   `reject_nonsquarefree` (gcd(u,u')>0, checked before
   reconstruction as in crack19) — never lumped into crack19's
   `ramified`, never counted as hits. `c0=0` / out-of-degree
   cannot occur by construction in any lane here; assert, don't
   count. Exact-norm nonsquare is a screen rejection, counted in
   `screen_survivors − exact_norm_pass`.
6. Hit record (per raising candidate, before any span number is
   quoted; Planes §1): `(u, v, coords, e(c), deg u, export
   sha256, GRH=1, lane, global enumeration index,
   reduction_debt)`. `reduction_debt=(deg u == 11)` — reachable
   only in P2 (m=11=g); P3 degrees 6–8 never set it. Print one
   `HIT` line per candidate with all fields; `v` exact Fractions,
   `deg v < deg u` asserted.
7. RESULT line per lane must carry: `lane`, `tested`, `skips`
   (with the §2/§3 breakdown), `screen_survivors`,
   `exact_norm_pass`, `exact_divisors`, `in_span`,
   `raising_by_e` (counts for `(1,0),(0,1),(1,1)` separately),
   the three reject counters, `outside_ambient`,
   `calib_recovered`, `sha256`, `GRH=1`, `delta_paid=0`,
   `closes=0`, and completion state (`complete=1` iff `tested`
   equals the lane's assigned count; else `complete=0
   tested_prefix=… last_index=…`).

## 2. P2 — sparse deg 5–11 excl. P1: 45,900

Two profiles, `u` monic, `m ∈ 5..11`, `u` not in P1. Enumeration:
all trinomials first (`m,k,a,b` ascending), then all
quadrinomials (`m,k,l,a,b,d` ascending), skipping P1-profile
tuples by predicate. Global indices are assigned-candidate
indices (skips do not consume an index; they are counted
separately and must total **1,420**).

### Trinomial `y^m + a·y^k + b`, `1 ≤ k < m`, `a,b ∈ [−8,8]\{0}`

Row: `c0=b`, `ck=a`, other `ci=0`. P1-skip predicate: `m≥6` and
`a,b ∈ {−1,1}` (ternary). Raw `(Σ_{m=5}^{11}(m−1))·16² =
49·256 = 12,544`; skips `45·4 = 180`; assigned **12,364**.

| m | raw `(m−1)·256` | skips | assigned | global indices |
|---|---|---|---|---|
| 5 | 1,024 | 0 | 1,024 | 0–1,023 |
| 6 | 1,280 | 20 | 1,260 | 1,024–2,283 |
| 7 | 1,536 | 24 | 1,512 | 2,284–3,795 |
| 8 | 1,792 | 28 | 1,764 | 3,796–5,559 |
| 9 | 2,048 | 32 | 2,016 | 5,560–7,575 |
| 10 | 2,304 | 36 | 2,268 | 7,576–9,843 |
| 11 | 2,560 | 40 | 2,520 | 9,844–12,363 |

First row: m=5,k=1,a=b=−8 (`y^5−8y−8`). Last row: m=11,k=10,
a=b=8. Within-segment raw position (before skip subtraction):
`((k−1)·16 + ai)·16 + bi` with `ai = a+8` if `a<0` else `a+7`
(same for `bi`); assigned index = segment offset + raw position
− skips lexicographically before the tuple (4 per earlier `k`
when `m≥6`, plus the `{−1,1}²` pairs before `(a,b)` within `k`).
The generator need not use the closed form, but a resume/
prefix report must agree with it.

### Quadrinomial `y^m + a·y^k + b·y^l + d`, `m > k > l ≥ 1`, `a,b,d ∈ [−3,3]\{0}`

(Planes writes the constant as `c`; renamed `d` here to avoid
clashing with coefficient names.) Row: `c0=d`, `cl=b`, `ck=a`,
other `ci=0`. Note enumeration is `k` ascending then `l`
ascending with `l<k`, so the first pair at each `m` is
`(k,l)=(2,1)`, not `(m−1,m−2)`. P1-skip predicate: `m≥6` and
`a,b,d ∈ {−1,1}`. Raw `(Σ C(m−1,2))·6³ = 161·216 = 34,776`;
skips `155·8 = 1,240`; assigned **33,536**. Trinomial and
quadrinomial profiles are disjoint by term count (3 vs 4, all
named coefficients nonzero) — assert no `u` is generated twice.

| m | raw `C(m−1,2)·216` | skips | assigned | global indices |
|---|---|---|---|---|
| 5 | 1,296 | 0 | 1,296 | 12,364–13,659 |
| 6 | 2,160 | 80 | 2,080 | 13,660–15,739 |
| 7 | 3,240 | 120 | 3,120 | 15,740–18,859 |
| 8 | 4,536 | 168 | 4,368 | 18,860–23,227 |
| 9 | 6,048 | 224 | 5,824 | 23,228–29,051 |
| 10 | 7,776 | 288 | 7,488 | 29,052–36,539 |
| 11 | 9,720 | 360 | 9,360 | 36,540–45,899 |

First row: m=5,k=2,l=1,a=b=d=−3. Last row: m=11,k=10,l=9,
a=b=d=3. P2 total **45,900**, indices 0–45,899; raw 47,320,
skips 1,420 (=180+1,240).

P2 specifics:

- m=5 ternary rows are **retained** (P1 starts at m=6): exactly
  64 of them (trinomial 4k·4=16, quadrinomial 6 pairs·8=48) —
  assert `retained_m5_ternary=64`. The skip predicate must test
  `m≥6`, not just ternarity. Per Planes, m=5 overlaps the
  larger-reading mumford_gap deg-5 box, adjudicated not on
  record as searched at t12; retained as first banked search,
  not claimed disjoint from that hypothetical box.
- Profile-skip calibration: Φ24 = `y^8−y^4+1` is trinomial
  profile (m=8,k=4,a=−1,b=1) but P1-owned: P2 must skip it,
  counted in the 180, never tested. Φ7 (7 terms) is in neither
  raw profile: neither tested nor skip-counted. **P2's assigned
  space contains zero orbit calibration divisors** (Φ3/Φ6/Φ12
  deg<5, Φ7 not sparse, Φ24 skipped, Φ21/Φ23 deg>11): any exact
  divisor P2 finds is a genuine in-span/raising record, and the
  exact-stage calibration must come from §4's out-of-lane check,
  not from an in-space recovery.

## 3. P3 — dense box |c|≤2 excl. P1∪P2: P3a 71,524, P3b 306,866

`u` monic, coefficients in [−2,2], `c0 ∈ {±1,±2}`, excluding P1
(ternary) and P2 (sparse) profiles. Enumeration: `m` ascending,
then coefficient tuple `(c0,…,c_{m−1})` lexicographic over
(−2,−1,0,1,2) with `c0≠0`, skipping excluded profiles by
predicate. Raw index within `m`: `b·5^{m−1} + Σ_{i≥1}(ci+2)·
5^{m−1−i}` where `b` is the position of `c0` in (−2,−1,1,2);
assigned index = segment offset + raw index − skips before the
tuple. Skip predicates, exactly:

- P1-profile: `6≤m≤11` (here m∈{6,7,8}) and all `|ci|≤1`.
- P2-profile: exactly 3 terms with the middle term at `k≥1`
  (trinomial, coefficients automatically in [−8,8]\{0} inside
  the box), or exactly 4 terms with two middle terms at
  `k>l≥1` (quadrinomial, coefficients in [−3,3]\{0}).

**Binomial correction (load-bearing):** Planes §2 says "every
≤4-term box-2 polynomial is P1- or P2-profile". That is false
for the binomials `y^m±2`: 2 terms, `c0=±2` is not ternary, and
neither sparse profile has 2 terms. The assigned counts already
include them (the arithmetic subtracts only P1 and P2-in-box),
so **counts are unchanged**, but the predicate must be the two
profile tests above, never a `terms≤4` shortcut — that shortcut
would silently drop 2 candidates per `m` (P3a tested would read
71,520, P3b 306,864) and corrupt every null denominator. Assert
`retained_binomials=2` per `m` (`y^m−2`, `y^m+2`; `y^m±1` are
P1-profile and skipped). Skip counters are reported split as
`skip_P1_only / skip_P2_only / skip_both` so the inclusion–
exclusion is auditable, not just the total.

### P3a — m ∈ {6,7}

| m | raw `4·5^{m−1}` | P1 | P2-in-box | both | skips (P1only/P2only/both) | assigned | indices |
|---|---|---|---|---|---|---|---|
| 6 | 12,500 | 486 | 720 | 100 | 1,106 (386/620/100) | **11,394** | 0–11,393 |
| 7 | 62,500 | 1,458 | 1,056 | 144 | 2,370 (1,314/912/144) | **60,130** | 11,394–71,523 |

(P2-in-box: trinomial 16 per `(m,k)`, quadrinomial 64 per
exponent pair; both = ternary subcase, 4 resp. 8 per position.)
P3a total **71,524**, raw 75,000, skips **3,476**
(1,700/1,532/244). First row m=6 all −2; last row m=7 all +2;
m=7 segment starts at all −2 (index 11,394).

### P3b — m = 8, sign-sharded

Raw `4·5^7 = 312,500`; P1 4,374; P2-in-box 1,456
(112 trinomial + 1,344 quadrinomial); both 196; skips **5,634**
(4,178/1,260/196); assigned **306,866**, indices 0–306,865.
Lexicographic order puts the `c0<0` half first: by
coefficient-negation symmetry (both skip predicates are
negation-invariant) the shards are exactly **153,433** each —
`P3b-neg` = global indices 0–153,432, skips 2,817
(2,089/630/98), first row all −2, last row `c0=−1, c1..c7=+2`;
`P3b-pos` = global indices 153,433–306,865, skips 2,817
(2,089/630/98), first row `c0=+1, c1..c7=−2`, last row all +2.
Each shard keeps 1 retained binomial (`y^8−2` / `y^8+2`). If
sharded, each shard reports shard-local prefix **and** global
index (local + 153,433 for pos); a shard null kills only that
sign half — P3b null requires both shards complete (or one
unsharded complete run). Shard decision per Planes: if P3a's
measured screen rate is < ~1,100 u/s, run the two sign shards
as separate ≤300s slots rather than raising the cap (306,866
candidates in 300s needs ≥1,023 u/s before exact-stage cost;
the 1,100 trigger is judgement, the rate arithmetic is exact).

P3 calibration position: Φ7 (m=6, all-ones, 7 terms) is
P1-only-profile — P3a must skip it, counted in m=6 `skip_P1_only`,
never tested. Φ24 (m=8) is P1∩P2 — P3b-neg must skip it,
counted in `skip_both`. Like P2, **P3a/P3b assigned spaces
contain zero orbit calibration divisors**; exact-stage
calibration is §4's out-of-lane check.

P2+P3 assigned total: 45,900 + 71,524 + 306,866 = **424,290**
(with P1's 176,904: 601,194, matching Planes). Pairwise disjoint
by profile predicate, not list subtraction.

## 4. Calibration gate, cap, stop, kill (all three lanes)

Calibration failure invalidates the run: no kill, no null.

1. Export sha256 assert (§0); `Slice(12)` asserts kerDim 7, base
   span 5 (local = kernel), isoUsed 0.
2. All 8 named gens reproduce D0 coords with `e=0`:
   D0,D3,D6,D7,D12,D21,D23,D24 (coords §0; D23=D0 and the
   D21/D24 dependencies asserted, not just `e=0`).
3. **Out-of-lane exact calibration** (new vs Planes, forced by
   §2/§3: no in-space orbit divisor exists in P2/P3): run Φ7
   (deg 6, coords D7 `[1,0,1,1,0,1,1]`) and Φ24 (deg 8, coords
   D24 `[0,0,1,0,0,0,0]`) through the exact-norm →
   reconstruction → coords → `e(c)` pipeline before screening,
   assert exact divisibility and `e=(0,0)` for both, and count
   them **nowhere** in `tested`/`exact_divisors`/`in_span`.
   Both are irreducible, so they do not exercise the CRT path;
   that is the kept CRT regression's job (§1.3). A lane that
   skips this gate because P1 already calibrated must instead
   cite the banked P1 calibration RESULT in its header — one of
   the two, never neither.
4. Generator self-test: per-segment assigned/skip counts, first/
   last rows, `retained_m5_ternary=64` (P2) / `retained_
   binomials=2` per m (P3), Φ24-skip (P2, P3b-neg) / Φ7-skip
   (P3a) assertions from §2/§3. Batch-determinant self-test
   retargeted from crack19's t=17 ternary rows: fixed seed
   printed (crack19 uses 20261221), 25 rows sampled from the
   lane's own assigned generator, `batch_norm_mod_p(12,·,p)` vs
   exact `norm_in_algebra(...)%p` for p∈{101,103}; degrees
   m∈{5,8,11} (P2), m∈{6,7} (P3a), m=8 (P3b). Sampling must be
   from assigned rows, not raw tuples, so the skip predicate is
   inside the tested path.
5. Cap/prefix: hard cap 300s per lane (P3b: 300s unsharded or
   300s per sign shard). Process in fixed blocks of the global
   enumeration within each degree segment (block size a header
   constant, e.g. 8,192 — judgement, not spec'd by Planes; a
   block never mixes degrees, since batch rows share `m`), each
   block through all 10 screen primes and the exact stage,
   deadline checked between blocks. `tested` counts only fully
   completed blocks; report `tested_prefix` + `last_index`
   (global; shard-local too for P3b-pos); resume at
   `last_index+1`. Timeout/crash kills nothing — the suffix
   stays open. `pari_sqrt`'s 120s subprocess timeout stays; a
   PARI timeout aborts the lane as incomplete with the last
   completed prefix, never as null.
6. Early stop: only when two raising candidates of **distinct**
   nonzero `e` types are banked (in this lane, or one banked
   verified type from an earlier lane plus a distinct type
   here — the stop condition is on banked types, not per-lane
   hits). Exit `complete=0 stop=two_e_types_candidate` + tested
   prefix; suffix unsearched, not absent. Span 7/7 is quoted
   only after the independent verifier slot (not importing the
   producer coords path; t18 deg-15 precedent) confirms both
   hits; if verification rejects one, resume from
   `last_index+1` with the surviving type banked. One `e` type
   only: run to completion/timeout; outcome span 6/7, gap 1,
   continuation screen per Planes §4.
7. Kill statements (complete, calibration passed, raising all
   zero — kills exactly that cell, nothing more):
   - P2 null: no raising generator among sparse deg 5–11
     non-P1 profiles as defined (trinomial a,b∈[−8,8]\{0},
     quadrinomial a,b,d∈[−3,3]\{0}); `tested=45900 skips=1420`.
   - P3a null: none in dense box-2 deg 6–7 minus P1∪P2;
     `tested=71524 skips=3476`.
   - P3b null: none in dense box-2 deg 8 minus P1∪P2;
     `tested=306866 skips=5634` (both sign shards complete).
   None of these is a height bound or non-existence at deg ≤11
   (dense box >2, sparse coefficients beyond P2 ranges, dense
   deg 9–11 remain unsearched). Sequence: P1+P2 first, then
   P3a, then P3b (sign-sharded if rate requires), priority below
   t17/t18 gap-1 hunts; payoff ceiling enlarged-Γ cond2 vacuity
   / S1b retirement only. No cap raise is authorised by this
   spec. Nothing here closes t12 or H2; no generator was
   searched for in this slot.

RESULT swarm116_t12_P2P3_spec base=crack19.py target=t12 P2_sparse_m5_11_exclP1=45900(tri12364_raw12544_skips180+quad33536_raw34776_skips1240) P3a_box2_m67_exclP1P2=71524(m6_11394+m7_60130,raw75000,skips3476=1700/1532/244) P3b_box2_m8_exclP1P2=306866(raw312500,skips5634=4178/1260/196,sign_shards153433x2_skips2817each) P2P3_total=424290 binomial_y^m_pm2_retained=2_per_m_Planes_le4term_sentence_corrected counts_unchanged=1 m5_ternary_retained=64 in_space_orbit_calib=0_P2P3 out_of_lane_Phi7_Phi24_calib=required screen=e=(c4,c3xor_c5) primes=101..149_10primes generator_carries_indices=1 divisor_counted_per_u_once=1 sha256_assert=added sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 cap_s=300_per_lane prefix_blocked=1 two_distinct_e_stop=1 first_hit_stop=0 mutation683=dropped_t17_specific GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: Planes §2's "every ≤4-term box-2 polynomial is P1-
  or P2-profile" is false for `y^m±2` — the assigned counts are
  right, but an implementer coding the sentence instead of the
  profile predicates would drop 2 candidates per degree and
  report a null over the wrong denominator; and P2/P3, unlike
  P1, contain no in-space orbit calibration divisor (Φ7/Φ24 are
  exactly the skipped objects), so Planes §1's calibration gate
  as written cannot be discharged inside these lanes. Both
  needed adjudication before the spec was dispatchable. crack19
  additionally loses enumeration indices in `screen()` and counts
  exact divisors per `v`, not per `u`.
- Guessed: block size (8,192 suggested), runtimes within the
  300s caps, and the P3b shard trigger inherited from Planes
  (~1,100 u/s vs the exact 1,023 u/s floor). Counts, indices,
  skip breakdowns, retained-binomial/m5-ternary assertions,
  screen, and stop/kill logic are exact combinatorics / verbatim
  Planes+D0. No t12 mutation-control norm asserted (execution,
  out of scope).
- Rule that would help: producer specs state skip predicates as
  executable profile tests with split skip counters
  (P1-only/P2-only/both) and retained-edge-case assertions, never
  as prose shortcuts over term counts; and every lane names its
  exact-stage calibration object or explicitly imports a banked
  one — a lane whose only calibration objects are its own skips
  must say so in the brief, not at runtime.
