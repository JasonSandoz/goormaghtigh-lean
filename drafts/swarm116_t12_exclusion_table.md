# swarm116 t12 P1–P4 — shared exclusion table + ramified side-bucket scoring spec

Date: 2026-12-21. Light audit / spec only: no execution, git, Lean,
GHA, or CAS by author; this file only. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole. Implements the rule demanded by
`swarm116_t12_ramified_ruling.md` §5 + friction footer ("one shared
table with counter precedence, epistemic status, and whether excluded
objects are scored into a side bucket") across
`swarm116_t12_Planes_spec.md` §1, `swarm116_t12_P1_script_spec.md`
§2.5, `swarm116_t12_P2P3_spec.md` §1.5, `swarm116_t12_P4_spec.md`
§§2.3, 2.6. Producer precedents: `drafts/crack19.py` exact stage
(lines 392–410), `drafts/mumford_gap.py` `beta_of_u` / `w=0` flag.
This note changes no counts, spaces, caps, screen
`e(c)=(c[4],c[3]^c[5])`, or the two-distinct-`e` rule; it pins how
every non-hit outcome is counted, logged, and quoted, so a ruling
reversal is rebucketing, never a rerun.

## 0. Principles

1. **Two kinds of exclusion, never conflated.** *Contract*
   exclusions are in the Planes §1 hit definition (squarefree,
   `c0≠0`, `1≤deg u≤11`, exact `u | v²−f12`, `e(c)≠(0,0)`):
   excluded objects are inadmissible under any ruling, get a counter
   (and, at exact stage, a `u` log), and are **not** side-scored.
   *Convention* exclusion is ramification only
   (`gcd(u,f12)≠1`, ruling §2: not forced by the hit contract):
   excluded objects that are known exact divisors are **side-scored**
   (coords + `e(c)` computed, §3) into a bucket that never banks
   toward span, the two-hit stop, or any kill until ratified.
2. **Epistemic status is part of the counter name's meaning.**
   "Known exact divisor" (exact `u | v²−f12` verified, or `w=0`),
   "untested candidate" (rejected before reconstruction; divisibility
   unknown), and "analytic count" (P4 non-generated divisors, counted
   by formula/DP, never enumerated) are three different things.
   Null wording (§5) must not describe untested candidates or
   analytic counts as rejected divisors.
3. **One precedence order, all lanes** (§2), so counters are
   comparable across independently implemented lanes. Every
   candidate/divisor lands in exactly one primary bucket; sub-bucket
   counts are labelled subsets and are never added to their parent.
4. **Accounting identities are asserted before RESULT is emitted**
   (§4). Identity failure = pipeline failure: abort, no kill, no
   null — same status as calibration failure.

## 1. Shared exclusion table

`f12=[1]+[4]*23`, `f12(0)=1`. "Side-score" = §3. Lane cells:
P1 ternary deg 6–11 (176,904), P2 sparse deg 5–11 excl. P1 (45,900),
P3a box-2 deg 6–7 excl. P1∪P2 (71,524), P3b box-2 deg 8 excl.
P1∪P2 (306,866), P4 959 canonical `v`, shards 240/240/240/239.

| # | Outcome | Definition / test | Lanes | Primary counter | Epistemic status | Side-scored? | Logged record |
|---|---|---|---|---|---|---|---|
| E0 | profile skip | matches earlier lane's profile predicate (P1>P2>P3; P3 split `skip_P1_only/skip_P2_only/skip_both`) | P2,P3 | `skips` (+split) | not a candidate in this lane; owner lane tests it | no | counts only; skip total asserted (P2 1,420; P3a 3,476; P3b 5,634) |
| E1 | `c0=0` / out of degree | `u(0)=0`, or `deg u` outside lane range (P4: outside 1–11) | P1–P3 by construction; P4 qualifying filter | P1–P3: none — assert, don't count. P4: `reject_c0_zero_analytic` (new, DP count of squarefree subsets deg 1–11 containing a zero-constant factor); deg>11: no counter, complement is representative | P4: known exact divisor, contract-inadmissible (D0 component; `v=1` factor `y` is this, not ramification) | no | P4 analytic count only, never enumerated. Analytic counters overlap each other (E1∩E5 etc.): **never sum them** |
| E2 | ramified, full | `u \| f12`; P1–P3: `w=f12 mod u = 0`; P4: `gcd(u,f12)≠1` and `v_mod=0` | all | P1–P3 `reject_w_zero`; P4 `reject_ramified_full` (replaces lumped `reject_ramified`) | known exact divisor (`v=0`), squarefree iff flagged (see §3.4); Q-rational 2-torsion class if squarefree | **yes, if squarefree** (§3); nonsquarefree subset logged unscored | full side record (§3.2), `ramified=full` |
| E3 | ramified, partial | `1<deg gcd(u,f12)<deg u`; P1–P3: `w≠0`, `Norm(w)=0`; P4: `gcd(u,f12)≠1`, `v_mod≠0` | all | P1–P3 `reject_norm_zero`; P4 `reject_ramified_partial` | **P4: known exact divisor** (subset of `v²−f12`), redundancy-safe (components `g=gcd(u,f12)`, `u'=u/g` are themselves qualifying subsets of same `v`). **P1–P3: untested candidate** — `f12` square mod `u'` never tested, rejection precedes reconstruction | P4: **yes** (§3). P1–P3: **no** — `e(c)` for a non-divisor is meaningless; log for owed reconstruction | P4 full side record with `g`,`u'` cross-refs. P1–P3 log record: `u`, index, `g`, `u'`, squarefree flag; `e=NA_untested` |
| E4 | exact-norm nonsquare | screen survivor, `Norm(w)` not a nonnegative square | P1–P3 | none named: `screen_survivors − exact_norm_pass − reject_w_zero − reject_norm_zero` (derived, §4) | proven non-divisor (norm-square is necessary) | no | counts only (bulk) |
| E5 | nonsquarefree | `gcd(u,u')≠1` | P1–P3 exact stage; P4 analytic | P1–P3 `reject_nonsquarefree` (exact-stage partition counter: reached only after norm-square pass, so it **undercounts** cell nonsquarefree total — label exact-stage, not cell total). P4 `reject_nonsquarefree` = analytic `∏(exp_i+1) − 2^{n_distinct}` per `v` | P1–P3: untested candidate (reconstruction not attempted; contract-inadmissible regardless). P4: known exact divisors, non-generated | no (contract exclusion; a squared factor's coords are its squarefree kernel's — scoring would mint inadmissible side hits) | P1–P3 `u` log (exact-stage volume is small). P4 analytic count only. **P1–P3 and P4 `reject_nonsquarefree` have different denominators: never sum** |
| E6 | reconstruction empty | exact-norm pass, squarefree, `reconstruct_v_exact` returns `[]` (componentwise nonsquare despite norm square) | P1–P3 | `reconstruct_empty` (**new** — unnamed in P1/P2P3 specs; without it the §4 identity leaks) | proven non-divisor (component test is exact) | no | `u` log |
| E7 | outside ambient | exact divisor, `kernel is None` (delta outside exported ambient/kernel span) | all | `outside_ambient` (main bucket); ramified case is a sub-bucket of E2/E3, §3.3 — never both | known exact divisor, `e(c)` undefined (not `(0,0)`) | n/a — already scored as far as possible | full record with local coords, `coords=null`, `e=NA_outside_ambient`; never a hit, never forced (t9 precedent) |
| E8 | in-span | exact divisor, `e(c)=(0,0)` | all | `in_span`; ramified case sub-bucket `ramified_in_span` / `w_zero_in_span` | known exact divisor, non-raising | main / side resp. | divisor record |
| E9 | raising | exact divisor, `e(c)≠(0,0)`, type `(1,0)/(0,1)/(1,1)` | all | `raising_by_e` per type (P4 also `raising_new_P4`, `raising_owned_P1/P2/P3`); ramified case sub-bucket `raising_ramified_by_e` / `w_zero_raising_by_e` | known exact divisor; hit candidate pending independent verifier | main / side resp. | `HIT` line (main) / `SIDE_RAMIFIED` line (side, §3.2) |
| E10 | duplicate | exact `u` already recorded (P4 within shard / cross-shard at merge; P4 `u` owned by P1–P3 profile) | P4 (P1–P3 disjoint by E0) | `duplicate_in_shard`; ownership credited via `raising_owned_*`, side-bucket ownership §3.5 | known exact divisor, counted once at first occurrence | inherits first occurrence's bucket | both `v` indices logged; never double-counted in any bucket, main or side |

Notes. (a) `exp_i≥2` in a P4 factorisation is a property of
`v²−f12`, not of `u`: `u` containing that factor once is squarefree
and lands in E2/E3/E7/E8/E9 on its own merits; exponent profile is
recorded, not an exclusion. (b) Ramified implies `g(0)≠0`
(`g | f12`, `f12(0)=1`) but a partial `u=g·u'` with `u'(0)=0` is
also E1: precedence (§2) puts it in E1 analytic in P4, unscored —
safe, because its `g` still appears separately as an E2 side record
from the same `v`. P1–P3 cannot meet it (`c0≠0` by construction).
(c) Calibration objects (Φ7/Φ24, P4 `v=1,1+2y,1+2y²`, §3.6 `v=0`)
are counted nowhere in `tested`/buckets except where the lane spec
already places them in-space; side-bucket calibration (§3.6) is
asserted, not counted as lane evidence beyond its own records.

## 2. Counter precedence (pinned, all lanes)

crack19's exact-stage order, made explicit; first match owns the
primary counter, later properties are record flags only:

```
P1–P3, per assigned candidate (after E0 skips, which never enter tested):
  0. construction asserts: monic, deg in range, c0≠0   [E1: assert]
  1. w = f12 mod u;  w = 0            -> E2 reject_w_zero
  2. Norm(w) = 0                      -> E3 reject_norm_zero
  3. Norm(w) nonsquare                -> E4 (derived count)
  4. gcd(u,u') ≠ 1                    -> E5 reject_nonsquarefree
  5. reconstruct_v_exact = []         -> E6 reconstruct_empty
  6. exact divisor: kernel None       -> E7 outside_ambient
                    e(c) = (0,0)      -> E8 in_span
                    e(c) ≠ (0,0)      -> E9 raising_by_e
     (steps 1–2 candidates never reach 3–6 in the main bucket;
      E2 squarefree subset is side-scored per §3 in parallel
      accounting, not by falling through to step 6)

P4, per v: factorise, relation check (div(X−v)=0, failure aborts
shard), then per distinct squarefree subset u, 1≤deg u≤11:
  0. c0 = 0                           -> E1 analytic, not generated
     (deg>11 subsets not generated; nonsquarefree divisors E5
      analytic — both overlapping non-partition counts)
  1. already recorded in shard        -> E10 duplicate_in_shard
  2. gcd(u,f12) ≠ 1, v_mod = 0        -> E2 reject_ramified_full
  3. gcd(u,f12) ≠ 1, v_mod ≠ 0        -> E3 reject_ramified_partial
  4. kernel None                      -> E7 outside_ambient
  5. e(c) = (0,0) / ≠ (0,0)           -> E8 in_span / E9 raising_by_e
     (E2/E3 records are side-scored §3 and sub-bucketed by the
      same kernel/e test; they do not also enter steps 4–5)
```

Primary test for ramification is `gcd(u,f12)`; `v_mod=0` is only
the full/partial split, so the definition does not depend on the
`gcd(u,0)=u` convention (ruling §1). Squarefree flag on E2/E3
P1–P3 records is computed for the log (§3.4) without moving the
counter: an object both ramified and nonsquarefree is E2/E3, not
E5 — this is crack19's order and the reason E5 is exact-stage only.

## 3. Side-bucket scoring spec (E2 + P4 E3)

### 3.1 What is scored, by what path

Every squarefree E2 record (all lanes) and every P4 E3 record is
scored at the exact stage through the identical path as a main
divisor: `coords_of_beta(beta_of_u(u))` against the pinned export
(sha256 `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`,
asserted before `Slice(12)`), `e(c)=(c[4],c[3]^c[5])`, and the rank
cross-check `(e(c)≠(0,0)) == (f2_rank(base_kernel+[kernel])==6)`.
`beta_of_u` depends only on `u`, so ramified scoring needs no new
machinery. Rank/`e` disagreement on a side record is pipeline
failure exactly as on a main record: abort lane, no kill recorded.
`kernel is None` ⇒ sub-bucket outside-ambient, `e=NA` (§3.3).
P1–P3 E3 (`reject_norm_zero`) is **not** scored (§1): log only.

### 3.2 Record format

One flushed line per side record, prefix `SIDE_RAMIFIED` — never
`HIT`, so no grep or merge step can bank it by accident. Fields:
`lane` (+shard for P4), enumeration index (P1–P3 global; P4 global
`v` index + shard-local ordinal), `u` exact coeffs, `deg u`,
`v` (`0` for E2; `v_mod` for P4 E3), `ramified=full|partial`,
`g=gcd(u,f12)` and `u'=u/g` coeffs (P4 E3; `g=u,u'=1` for E2),
factor subset + exponent profile (P4), `coords` (or `null`),
local coords, `e(c)` (or `NA_outside_ambient`), owner lane by
profile predicate (P1>P2>P3>P4-new), `reduction_debt=(deg u==11)`,
export sha256, `GRH=1`. P1–P3 E3 log line: prefix
`LOG_NORM_ZERO`, fields `lane, index, u, deg u, g, u', squarefree,
e=NA_untested, sha256, GRH=1` — everything a later reconstruction
attempt (sqrt mod `u'`, `v≡0 mod g`, CRT) needs without a rerun.
E5/E6 `u` logs: prefix `LOG_REJECT`, `lane, index, u, reason`.

### 3.3 Sub-buckets and RESULT fields

Side records partition by the same kernel/`e` test as main records.
New RESULT fields (existing fields unchanged; P4 lumped
`reject_ramified` is replaced):

- P4 per shard: `reject_ramified_full`, `reject_ramified_partial`,
  `ramified_in_span`, `raising_ramified_by_e` (three types,
  shard-local distinct `u`), `ramified_outside_ambient`,
  `reject_c0_zero_analytic`. Sub-buckets partition
  `reject_ramified_full+reject_ramified_partial` (§4).
- P1/P2/P3a/P3b: `w_zero_squarefree`, `w_zero_nonsquarefree`
  (partition `reject_w_zero`), `w_zero_in_span`,
  `w_zero_raising_by_e` (three types), `w_zero_outside_ambient`
  (partition `w_zero_squarefree`), `reconstruct_empty`.
  `reject_norm_zero` stays a counter + `LOG_NORM_ZERO` lines.
- All lanes: `side_raising_present=0|1` — set if any side record
  has `e(c)≠(0,0)`. It is a flag for the main agent's ratification
  queue, nothing else: the lane does **not** stop, abort, or alter
  its cap/prefix behaviour on a side raising record, and side
  records never enter `raising_by_e`, `raising_new_P4`,
  `raising_owned_*`, `in_span`, `exact_divisors`, or the
  two-distinct-`e` early stop. One main `e` type + one side type
  is still span 6/7-candidate, not 7/7, until ratified + verified.

### 3.4 Nonsquarefree ramified (audit catch beyond ruling §5)

E2 precedence (§2) fires before the squarefree test, so
`reject_w_zero` can contain nonsquarefree `u | f12`. Such `u` is
contract-inadmissible under either ramification ruling, and its
`beta_of_u` coords equal its squarefree kernel's — side-scoring it
could mint a raising record no ruling can bank. Hence §3.1 scores
only the squarefree subset; `w_zero_nonsquarefree` records are
logged (`LOG_REJECT reason=w_zero_nonsquarefree`, with `u`) and
excluded from `w_zero_in_span/raising_by_e/outside_ambient`.
P4 E2/E3 are squarefree by construction; P1–P3 E3 log carries the
squarefree flag, and owed reconstruction applies only to its
squarefree subset.

### 3.5 Merge, ownership, rebucketing

Merged side bucket = distinct exact `u` across lanes/shards;
owner = earliest lane by profile predicate (P1>P2>P3>P4), then
lowest P4 global `v` index. Lane side counts are never summed
without dedup (P4 overlaps P1–P3 and across shards; P1–P3 are
mutually disjoint by E0, so their side counts do sum). A P4 E3
record's components are already in the merged accounting: `u'`
scored in the main bucket (same `v`, unramified, `1≤deg u'<deg u`),
`g` in the E2 side bucket — so `e(c(u))=e(c(g))+e(c(u'))` is
checkable from records, and the only information the convention
can lose is `e(c(g))`, the full-ramified torsion question
(ruling §§2–3). If ratified **for** counting torsion: rebucket
merged side records into `in_span`/`raising_by_e` by their logged
`e(c)`, then independent verifier slot before any span number —
no rescore, no rerun. If ratified **against**: side bucket is
archived as reported, null qualifier (§5) may drop the
"unramified" restriction only with the side counts cited. P1–P3 E3
is the one residue: ratifying for partial ramification there owes
reconstruction attempts on the logged squarefree `LOG_NORM_ZERO`
list (bounded by that counter, not a lane rerun).

### 3.6 `v=0` census calibration (P4a, global index 0, shard 0)

`v=0`'s qualifying divisors are exactly the squarefree divisors of
`f12` of deg 1–11 with `c0≠0` — every E2 object any lane can meet
at deg ≤11, including all P1–P3 `w=0` objects and every E3
component `g`. Assert in P4a's normal run (not as extra
calibration factorisation): every qualifying divisor of `v=0` is
E2 with `v_mod=0`, relation check passes, all land in the side
bucket, none in main counters. Consequences at merge: merged E2
side bucket must equal the `v=0` census set (any E2 record from
another lane/shard not in the census = accounting bug, abort
merge); if all census records have `e=(0,0)` (and none outside
ambient), the full-ramified ruling is empirically moot at t12 and
§5 nulls upgrade as stated there; if some `e≠(0,0)`, the torsion
ratification question is live with the candidate already in hand.

### 3.7 Dispatch gate

P4 §2.6 "ratify before dispatch" downgrades to "ratify before
quoting a span number or an unqualified null" **iff** §§3.1–3.3
are in the script header (side-scored, split counters, partition
asserts). Same for P1–P3 dispatch with `w=0` logging. Without the
side bucket, keep the pre-dispatch gate: an unscored discard makes
the null conditional in a way no later paperwork can repair.

## 4. Accounting identities (assert before RESULT; failure = abort, no kill)

```
P1–P3:  tested = (tested − screen_survivors)            [F_p screen]
        screen_survivors = reject_w_zero + reject_norm_zero
                         + exact_norm_nonsquare (E4, derived ≥0)
                         + exact_norm_pass
        exact_norm_pass  = reject_nonsquarefree + reconstruct_empty
                         + exact_divisors
        exact_divisors   = in_span + Σ raising_by_e + outside_ambient
        reject_w_zero    = w_zero_squarefree + w_zero_nonsquarefree
        w_zero_squarefree = w_zero_in_span + Σ w_zero_raising_by_e
                         + w_zero_outside_ambient
        (exact_divisors counts main-bucket divisors only; E2 side
         records are exact divisors epistemically but are not in
         exact_divisors/in_span/raising_by_e — §3.3)
P4/shard: qualifying_divisors (distinct-u first occurrences)
        = in_span + Σ raising_by_e + outside_ambient
        + reject_ramified_full + reject_ramified_partial
        reject_ramified_full + reject_ramified_partial
        = ramified_in_span + Σ raising_ramified_by_e
        + ramified_outside_ambient
        (duplicate_in_shard counts later occurrences only and is
         outside qualifying_divisors; reject_nonsquarefree and
         reject_c0_zero_analytic are overlapping analytic counts
         outside every identity — never added to either side)
```

Prefix/timeout reports carry the same fields for the completed
prefix; identities hold per completed block (P1–P3) / per completed
`v` set (P4), so a killed slot's log still partitions exactly.

## 5. Null wording (until torsion ratified or §3.6 discharges it)

- P1/P2/P3a/P3b null: "no raising **unramified** exact divisor in
  [cell, tested/skips as spec'd]; `reject_w_zero` objects are exact
  torsion divisors side-scored as reported (`w_zero_raising_by_e`
  …), `reject_norm_zero` objects are untested-as-divisors, logged
  for owed reconstruction if the ruling reverses."
- P4 null: "the 959 canonical `v` factorisations' qualifying
  **unramified** divisors contain no raising generator (merged,
  new and owned zero); ramified divisors side-scored separately
  (`reject_ramified_full/partial`, `raising_ramified_by_e` as
  reported)."
- Combined P1–P4 null: "no raising unramified generator in the
  union of cells; span stays 5/7, gap 2" — not Planes §4's
  unqualified form. Upgrade to unqualified only if §3.6 census is
  all-`e=(0,0)` (cite census counts) or torsion is ratified
  against (cite side counts); upgrade to a span claim only via
  §3.5 rebucketing + verifier. Analytic counters (E1/E5 P4) and
  exact-stage counters (E5 P1–P3) are never quoted as cell totals
  or summed across lanes.

## 6. What this does not change

Spaces, counts, enumeration, shards, caps (300s/lane, P4 per
shard), screen, two-hit rule, calibration gates, kill ceilings:
untouched. Nothing here searches for a generator, scores a
divisor, ratifies the torsion question, or moves span 5/7,
`delta_paid=0`, `closes=0`, or the GRH label. Side-bucket raising
records, if any appear, are producer evidence only: saturation
(owed regardless) and cond2 vacuity must not be quoted from them
without ratification + independent verifier.

RESULT swarm116_t12_exclusion_table lanes=P1_P2_P3a_P3b_P4 shared_table=E0_profile_skip,E1_c0_deg,E2_ramified_full,E3_ramified_partial,E4_norm_nonsquare,E5_nonsquarefree,E6_reconstruct_empty,E7_outside_ambient,E8_in_span,E9_raising,E10_duplicate contract_vs_convention_split=1 precedence=crack19_order_pinned_all_lanes epistemic_status_per_counter=1 side_score=squarefree_E2_all_lanes+P4_E3 P13_norm_zero_logged_unscored_untested=1 w_zero_nonsquarefree_logged_unscored=1 side_never_banks_two_hit=1 SIDE_RAMIFIED_prefix_not_HIT=1 new_counters=reconstruct_empty,reject_c0_zero_analytic,ramified_outside_ambient,w_zero_split accounting_identities_asserted=1 analytic_counters_never_summed=1 v0_census_merged_E2_equality_assert=1 dispatch_gate_downgradable_iff_side_bucket_in_header=1 null_qualifier_unramified_required=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the four lane specs each re-derive exclusions with
  different granularity (P1–P3 split ramified, P4 lumps it; P4
  `reject_nonsquarefree` analytic vs P1–P3 exact-stage, same name,
  different denominator; `c0=0` counted nowhere in P4), and none
  names the reconstruction-empty outcome, so the exact-stage
  accounting identity leaks by an unnamed amount. Precedence
  against nonsquarefree also creates a case ruling §5 did not
  flag: nonsquarefree `w=0` objects, which side-scoring naively
  would mint as inadmissible raising records.
- Guessed: nothing computational. Whether any squarefree divisor
  of `f12` at deg ≤11 has `e≠(0,0)`, and whether torsion may count
  toward enlarged-Γ cond2 vacuity, remain open — the first is
  settled by P4a's `v=0` census if side-scored, the second is the
  main agent's mathematical call. `reject_c0_zero_analytic` via
  the existing subset DP and `reconstruct_empty` as a named
  counter are spec additions, priced as header-level changes, not
  verified against a script (none exists yet).
- Rule that would help: every producer lane spec imports this
  table by reference and states only its deltas (cell, enumeration,
  calibration); any new exclusion outcome gets a table row
  (precedence slot, epistemic status, side-score yes/no, identity
  term) before it gets a counter name in a script. Fifth recurrence
  of exclusion/calibration provenance friction in the t12 lanes.
