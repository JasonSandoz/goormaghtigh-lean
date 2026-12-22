# swarm116 t12 P1 — exact script adaptation spec (ternary deg 6–11)

Date: 2026-12-21. Light audit / spec only: no script created or
executed, no git/Lean/GHA/CAS by author; this file only. H2 OPEN;
`delta_paid=0`, `closes=0`, GRH labels whole. Implements P1 of
`swarm116_t12_Planes_spec.md` (§§0–2, §4) on the D0 base of
`swarm116_t12_D0_recompute.md` (span 5/7, gap 2). Producer base is
`drafts/crack19.py` (ternary batch norm screen, t17/t18/C19); this
note is the exact delta to retarget it to t12 P1, nothing more.

## 0. Pinned inputs (assert before any screening counts)

- Slice t=12, Branch A, g=11, e=23, kerDim=kerDimUpper=7,
  isoUsed=0, certifyResult=0 (GRH=1), omittedModelBadPrimes=[].
- Export `drafts/t12_selmer_fast_v3.json`,
  sha256=`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`.
  crack19/`orbit_coords.load_export` does **not** hash the export:
  the adaptation must sha256 the file bytes and assert equality
  before constructing `Slice(12)`, and print the digest in RESULT.
  (Note `load_export` parses from the first `{`; hash raw bytes.)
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
  `e` types. The script never stops at the first hit (§4).

## 1. Exact space, counts, enumeration order

`u` monic, `m=deg u ∈ 6..11`, coefficients `c0..c_{m-1} ∈
{-1,0,1}`, `c0 ∈ {-1,1}` (Planes §2 P1). Exact counts
`2·3^{m-1}` and global index ranges (0-based, `m` ascending,
then `(c0,c1,…,c_{m-1})` lexicographic over (−1,0,1), `c0≠0`):

| m | count | global indices |
|---|---|---|
| 6 | 486 | 0–485 |
| 7 | 1,458 | 486–1,943 |
| 8 | 4,374 | 1,944–6,317 |
| 9 | 13,122 | 6,318–19,439 |
| 10 | 39,366 | 19,440–58,805 |
| 11 | 118,098 | 58,806–176,903 |
| total | **176,904** | 0–176,903 |

Within-`m` index (for prefix/resume reporting and hit records):
`idx = ((c0+1)//2)·3^{m-1} + Σ_{i=1}^{m-1} (c_i+1)·3^{m-1-i}`,
plus the table offset. A timeout/crash report is
`tested=<completed prefix count> last_index=<global idx>` and
kills nothing (Planes §4); resume starts at `last_index+1`.

**Enumeration-order delta (load-bearing):** crack19's
`ternary_coeffs(m)` is *not* lexicographic — `c0` alternates
−1,+1 with index parity and `c1` varies fastest (base-3,
low digit first). The set is identical, the order is not, so
tested-prefix/last-index/hit-index values would not match the
Planes spec. Adaptation: generate rows in lexicographic order
(e.g. base-3 digits of `idx` read high-to-low for `c1..c_{m-1}`,
`c0` block first), and assert in self-test: row count
`2·3^{m-1}`, first row `(−1,−1,…,−1)`, last row `(+1,+1,…,+
1)`, and the two calibration indices in §3. Do not reuse
crack19 row order silently.

## 2. Script adaptation: crack19 → t12 P1 (exact delta)

Suggested filename (not created here):
`drafts/swarm116_t12_P1.py`, copied from `crack19.py` with:

1. Constants: `TARGETS=[12]`, `DEGREES=list(range(6,12))`,
   `EXPECTED_SPAN={12:5}`, `EXPECTED_KER={12:7}`;
   `SCREEN_PRIMES=[101,103,107,109,113,127,131,137,139,149]`
   unchanged; lane cap 300s (deadline enforced in-script, §4).
2. Delete the C19 D14 adjunction block (`D14_U`, `if t==19`)
   and crack19's t17/t18/C19 calibrations; `CALIB` becomes §3.
   Base is `Slice(12)` orbit+D0 exactly as crack19 builds it
   (`base_local/base_kernel`), asserted span 5, kerDim 7,
   isoUsed 0 — plus the sha256 assert of §0, which crack19 lacks.
3. Machinery reused verbatim: `mul_y_batch`, `batch_norm_mod_p`,
   `qr_mask`, `screen` (modulo §1 row order and §4 blocking),
   `pari_sqrt` (PARI only on exact-norm passers, function-wrapped,
   stdin closed, RESULT asserted, `nfbasistoalg` conversion),
   `reconstruct_v_exact` (factorisation, componentwise sqrt,
   CRT, exact `u | v^2 − f12` assertion), and mumford_gap
   `Slice/f_coeffs/remainder_mod_monic/norm_in_algebra/
   is_square_int`. `f12` enters only via `f_coeffs(12)` /
   `remainder_mod_monic(12,u)`; no other slice's data.
4. Scoring delta: crack19 scores by local-rank raise. P1 scores
   by kernel coords + `e(c)` (Planes §1), with rank as a
   cross-check assertion, per exact divisor:
   - `kernel is None` (delta outside exported ambient/kernel
     span): log as `outside_ambient`, never a hit, never forced
     (mumford_gap t9-defect precedent).
   - else compute `e(c)`; assert `(e(c)!=(0,0)) ==
     (f2_rank(base_kernel+[kernel]) == 6)`. Disagreement ⇒
     calibration/pipeline failure: abort lane, no kill recorded.
   - `e(c)=(0,0)`: exact in-span divisor record (calibrations
     land here). `e(c)!=(0,0)`: raising-hit candidate (§4).
5. Rejection accounting delta: crack19 lumps `w=0`, norm 0, and
   non-separable `u` into `ramified`. Planes §1 requires reasons
   logged, never counted as hits: separate counters
   `reject_w_zero`, `reject_norm_zero` (gcd(u,f12) nontrivial),
   `reject_nonsquarefree` (gcd(u,u')>0, checked before
   reconstruction as in crack19). `c0=0`/out-of-degree cannot
   occur by construction; assert, don't count. Exact-norm
   nonsquare is a screen rejection, counted in
   `screen_survivors − exact_norm_pass`, not a reject reason.
6. Hit record (per raising candidate, before any span number is
   quoted; Planes §1): `(u, v, coords, e(c), deg u, export
   sha256, GRH=1, lane=P1, global enumeration index,
   reduction_debt = (deg u == 11))` — deg 11 = g is the only
   in-lane reduction-debt case; no φ>g generator can enter from
   P1 (that flag is for orbit basis members D21/D23, non-basis
   here). Print one `HIT` line per candidate with all fields;
   `v` as exact Fractions, `deg v < deg u` asserted (already
   implied by `reconstruct_v_exact`'s exact-division assert).
7. RESULT line must carry: `tested`, `screen_survivors`,
   `exact_norm_pass`, `exact_divisors`, `in_span`,
   `raising_by_e` (counts for `(1,0),(0,1),(1,1)` separately),
   the three reject counters, `outside_ambient`,
   `calib_recovered`, `sha256`, `GRH=1`, `delta_paid=0`,
   `closes=0`, and completion state (`complete=1` iff
   tested=176,904; else `complete=0 tested_prefix=…
   last_index=…`). A null RESULT (complete, calibration passed,
   raising all zero) kills exactly the P1 cell: ternary deg
   6–11 at t12. Nothing else.

## 3. Calibration gate (must pass before screening counts)

Failure of any item invalidates the run: no kill, no null.

1. Export sha256 assert (§0); `Slice(12)` asserts kerDim 7,
   base span 5 (local = kernel), isoUsed 0.
2. All 8 named gens reproduce D0 coords with `e=0`:
   D0,D3,D6,D7,D12,D21,D23,D24 (coords §0; D23=D0 and the
   D21/D24 dependencies asserted, not just `e=0`).
3. In-space exact divisors recovered as in-span (`e=(0,0)`):
   - Φ7 = `y^6+y^5+…+1`, coeffs `[1,1,1,1,1,1,1]`, m=6,
     global index **485** (last row of m=6), coords D7
     `[1,0,1,1,0,1,1]`.
   - Φ24 = `y^8−y^4+1`, coeffs `[1,0,0,0,-1,0,0,0,1]`, m=8,
     within-m index 3,253, global index **5,197**, coords D24
     `[0,0,1,0,0,0,0]`.
   Both are irreducible, so they do not exercise the CRT path;
   Φ12 (deg 4) is out of lane and must not be listed (Planes
   correction of gap_next). No other orbit `u` lies in P1:
   Φ3/Φ6/Φ12 have deg <6, Φ21/Φ23 deg >11 — asserted by the
   degree table, so exactly 2 calibration divisors are expected
   from the orbit families; any further exact divisor is a
   genuine in-span/raising record, not calibration.
4. Batch-determinant self-test retargeted: crack19's
   random-row check vs exact `norm_in_algebra(...) % p` at
   t=17, m∈(5,6,8) becomes t=12, m∈(6,8,11), same seed
   discipline (fixed seed printed). crack19's mutation control
   (`f17+2y` at Φ11, norm 683) is t17-specific: **drop it**; do
   not carry the number 683 into a t12 script. If a mutation
   control is wanted, its exact norm must be precomputed and
   pinned in the script header by whoever writes it — none is
   asserted here, since none was computed in this slot.
5. CRT regression: crack19's reducible-`u` test
   (`reconstruct_v_exact(18, Φ6·Φ12 coeffs, w=−3)`) may be kept
   verbatim as a code-path unit test, labelled as such; it is
   not t12 evidence and its t=18 argument must not be mistaken
   for a second target slice.

## 4. Run discipline: cap, prefix, two-hit stop

- Hard cap 300s. crack19 screens a whole degree before exact
  stage and has no deadline; adaptation processes candidates
  in fixed blocks of the global enumeration (block size a
  header constant, e.g. 8,192 — judgement, not spec'd by
  Planes), each block through all 10 screen primes and the
  exact stage, deadline checked between blocks. `tested`
  counts only fully completed blocks' candidates, so the
  prefix is exact and resumable; a block interrupted mid-way
  contributes 0 to `tested` and is re-run on resume. (Screen
  survivors within a completed block that reach PARI are the
  only unbounded-cost step; `pari_sqrt`'s 120s subprocess
  timeout stays, and a PARI timeout aborts the lane as
  incomplete with the last completed prefix, never as null.)
- Early stop: only when two raising candidates of **distinct**
  nonzero `e` types are banked. The script then exits with
  `complete=0 stop=two_e_types_candidate` + tested prefix; the
  suffix is unsearched, not absent. Span 7/7 is quoted only
  after the independent verifier slot (not importing the
  producer coords path; t18 deg-15 precedent) confirms both
  hits — if verification rejects one, resume from
  `last_index+1` with the surviving type still banked. One
  `e` type only (even many hits): run to completion/timeout;
  outcome is span 6/7, gap 1, continuation screen per Planes §4.
- Expected cost (judgement): 176,904 candidates is one third of
  crack19's per-slice ternary deg 5–12 space (531,360), same
  screen; 300s cap with prefix reporting carries the risk, as
  pre-registered. No cap raise is authorised by this spec.
- Sequence: P1 runs with P2 first (Planes §4), priority below
  t17/t18 gap-1 hunts; payoff ceiling enlarged-Γ cond2 vacuity
  / S1b retirement only. Nothing here closes t12 or H2; no
  generator was searched for in this slot.

RESULT swarm116_t12_P1_script_spec base=crack19.py target=t12 degrees=6..11 count=176904(m6_486,m7_1458,m8_4374,m9_13122,m10_39366,m11_118098) enumeration=lexicographic_c0_first crack19_row_order=rejected_not_lexicographic screen=e=(c4,c3xor_c5) primes=101..149_10primes calib=Phi7_idx485_Phi24_idx5197_e0 gens8_e0=1 sha256_assert=added sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 cap_s=300 prefix_blocked=1 two_distinct_e_stop=1 first_hit_stop=0 mutation683=dropped_t17_specific GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: crack19 is close but not drop-in — its row order
  is parity/base-3-low-first, not the Planes lexicographic
  order (prefix indices would silently disagree); it scores by
  local rank, not `e(c)`; it lumps three reject reasons into
  `ramified`; it never hashes the export; and its mutation
  control (norm 683) and D14 block are slice-specific dead
  weight at t12. Each is a small delta, but every one changes
  what a null/hit report means if missed.
- Guessed: block size (8,192 suggested) and runtime within the
  300s cap — both judgement; counts, indices, calibration
  objects/indices, screen, and stop logic are exact from
  Planes/D0. No t12 mutation-control norm is asserted because
  computing one would be execution, out of scope here.
- Rule that would help: producer scripts take (slice, degree
  range, enumeration order, screen functional, calibration
  list with indices, export sha256) as pinned header constants
  asserted at startup, so retargeting a lane is a header diff
  a reviewer can check, not a code read. Third recurrence of
  order/count provenance friction in the t12 lanes.
