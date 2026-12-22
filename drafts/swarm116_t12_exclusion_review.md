# swarm116 t12 exclusion table E0–E10 — audit review

Date: 2026-12-21. Light read-only audit except this note: no
execution, git, Lean, GHA, or CAS. H2 OPEN; `delta_paid=0`,
`closes=0`, GRH labels whole. Audited
`swarm116_t12_exclusion_table.md` against Planes §1,
P1 §2.5, P2P3 §1.5, P4 §§2.3/2.5/2.6, ramified ruling §§1–5,
`crack19.py` exact stage (screen/`qr_mask`, lines ~140–174,
392–410) and `mumford_gap.py` `beta_of_u`. Verdict: **core sound,
dispatchable after header fixes below** — precedence, epistemic
split, and side-bucket non-banking are correct; the gaps are
null-wording qualifiers, log/counter reconciliation, and a few
unpinned RESULT semantics. Nothing here scores a divisor or moves
span 5/7.

## 1. Verified correct

- **Precedence = crack19 order.** `w=0` → `Norm(w)=0` → norm
  nonsquare → nonsquarefree → reconstruct → kernel/`e` partition
  matches crack19 exactly, including `exact_norm_pass` semantics:
  crack19 increments `tot_norm_pass` only after w-zero/norm-zero/
  nonsquare are removed and before the separability check, so the
  table's identities
  `screen_survivors = reject_w_zero + reject_norm_zero + E4 +
  exact_norm_pass` and `exact_norm_pass = reject_nonsquarefree +
  reconstruct_empty + exact_divisors` are the right partition.
  (P1 §2.5's "`screen_survivors − exact_norm_pass`" phrasing is
  loose; the table, not P1, should be quoted.)
- **E2/E3 are screen-survivor counts that are also cell totals:**
  `qr_mask[0]=True` in crack19, and `Norm(w)=0` gives determinant
  0 at every screen prime, so full/partial ramified candidates
  always reach the exact stage. Worth one header line pinning the
  0-pass, since an implementer whose QR screen rejects 0 would
  silently empty the P1–P3 side bucket (P4 census would still
  cover the same `u`, masking the bug in merged counts while lane
  `w_zero_*` read 0).
- **Epistemic split.** P4 E3 known exact divisor vs P1–P3 E3
  untested candidate (rejection precedes reconstruction; `f12`
  square mod `u'` untested) is right, as is not side-scoring
  P1–P3 E3 (`e(c)` of a non-divisor is meaningless) and logging
  `LOG_NORM_ZERO` with `g,u'`, squarefree flag for owed
  reconstruction. E6 `reconstruct_empty` is a genuine unnamed
  leak in P1/P2P3 (`reconstruct_v_exact` returns `[]` on
  componentwise nonsquare) and its placement after E5 is forced:
  crack19's reconstruct also returns `[]` for nonsquarefree, so
  E5 must be tested first or E6 absorbs E5.
- **Side bucket.** Squarefree-only E2 scoring (§3.4 nonsquarefree
  `w=0` catch is real: precedence fires before separability, and
  `beta_of_u` coords of a nonsquarefree `u` are its kernel's, so
  naive scoring mints inadmissible raising records);
  `SIDE_RAMIFIED` prefix never `HIT`; side records excluded from
  `raising_by_e`/`raising_new_P4`/`raising_owned_*`/`in_span`/
  `exact_divisors`/two-distinct-`e` stop; `side_raising_present`
  flag-only, no lane stop/cap change; rank cross-check
  `(e≠(0,0)) == (f2_rank(base_kernel+[kernel])==6)` valid on side
  records (base span 5 in F2^7, `e` functionals are the
  annihilator basis, so `e=0` ⟺ kernel in base span).
- **P4 E3 redundancy.** `g`,`u'` are complementary squarefree
  subset divisors of the same `v²−f12`, both `c0≠0`
  (`g|f12`, `f12(0)=1`; `u(0)≠0`), `1≤deg g`, `1≤deg u'<deg u`,
  `gcd(u',f12)=1`; only `e(c(g))` can be lost by the convention.
  P4 full/partial split via `gcd(u,f12)` primary, `v_mod=0`
  secondary is sound (squarefree `u|f12` + `u|v²−f12` ⇒ `u|v`).
- **Counts/cells** (176,904 / 45,900 / 71,524 / 306,866 / 959,
  skips 1,420 / 3,476 / 5,634, shards 240/240/240/239, sha256)
  all match Planes/P1/P2P3/P4. Analytic counters never summed;
  P1–P3 vs P4 `reject_nonsquarefree` different denominators;
  `exp_i≥2` is a property of `v²−f12`, not of `u` (note a).

## 2. Fixes required before this becomes script headers

1. **Null wording must qualify `outside_ambient` (§5).** A lane/P4/
   combined null with `outside_ambient>0` (main or
   `ramified_outside_ambient`) has exact divisors whose `e(c)` is
   undefined, not `(0,0)`; "no raising unramified generator in the
   union; span stays 5/7" overclaims unless `outside_ambient=0`
   is cited or the qualifier "within the exported ambient" is
   added. Same for P1–P3 cell nulls: say squarefree, `c0≠0`,
   degree in range — nonsquarefree exact divisors in-cell are
   contract-excluded, not shown non-raising.
2. **Log-line counts asserted (§§3.2, 4).** Merge/rebucketing
   trusts logs, but no identity ties them to counters. Assert
   before RESULT: `#SIDE_RAMIFIED = w_zero_squarefree` (P1–P3) /
   `reject_ramified_full+reject_ramified_partial` (P4 shard);
   `#LOG_NORM_ZERO = reject_norm_zero`;
   `#LOG_REJECT` by reason = `reject_nonsquarefree` /
   `reconstruct_empty` / `w_zero_nonsquarefree`. Also pin the
   partial-block rule: side lines are flushed per record but
   `tested`/counters are block-atomic (P1–P3) / `v`-atomic (P4),
   so a killed slot's log can contain records from an uncounted
   partial block/`v`. State that such records are valid merged
   evidence (dedup by `u`) but excluded from prefix counters —
   or buffer lines to block end. Currently §4's "killed slot's
   log still partitions exactly" is false at line level.
3. **Analytic counters are per-`v` occurrence sums (§1 E1/E5,
   §3.3).** `reject_c0_zero_analytic` and P4
   `reject_nonsquarefree=∏(exp_i+1)−2^{n_distinct}` count the
   same `u` once per `v`/shard it occurs under; RESULT
   aggregation (sum over shard `v`) and merged quoting must be
   labelled occurrence counts, never distinct divisors. Note E5's
   formula also counts deg>11 and `c0=0` nonsquarefree divisors —
   outside the hit contract entirely — so it is not even an
   occurrence count of contract-shaped rejects. E1's DP is fine
   (at most one distinct zero-constant factor, `y` up to unit).
4. **Unpinned P4 RESULT semantics (§4).** Add identities:
   `raising_new_P4 + Σ raising_owned_P1/P2/P3 = Σ raising_by_e`;
   `distinct_u = qualifying_divisors` (first occurrences) or
   define otherwise; `factorisations = tested` for completed
   `v`. Pin resume behaviour: whether counters in a `--start`
   RESULT are cumulative or segment-only (merge sums differ).
   E10's "never double-counted in any bucket" holds only after
   cross-shard merge — shard-local side/main counts do
   double-count across shards by design (P4 §2.7); say so.
5. **Calibration objects in normal runs (§1 note c).** Pin that
   in-space calibration divisors encountered in the normal run
   are counted normally (P1 Φ7/Φ24 in `in_span`; P4 owning-shard
   Φ3/Φ6/Φ7 and composites in qualifying/in-span), and only the
   pre-run gate checks are uncounted. Note (c)'s "except where
   the lane spec already places them in-space" invites an
   implementer to exclude them from both sides of the §4
   identity, silently breaking census/null accounting instead of
   tripping the assert.
6. **`v=0` census conditions (§3.6).** Merged-E2 = census-set
   equality requires P4a to have completed `v=0` — including not
   subset-cap-aborting on it (P4 §2.4 guard; `v=0` factorises
   `−f12` and is a plausible worst case for squarefree subsets
   deg≤11). State: equality asserted only when P4a `tested`
   covers global index 0; cap-abort at `v=0` leaves the census
   (and the empirical-mootness upgrade in §5) open, it does not
   abort merge. Direction is otherwise right: P1–P3 `w_zero`
   squarefree and all E3 components `g` are census subsets.
7. **Additivity caveat (§3.5).** `e(c(u))=e(c(g))+e(c(u'))` is
   checkable only when all three kernels are defined; if any of
   `u,g,u'` is outside ambient the identity is `NA`, not a
   pipeline failure. Also `u'`/`g` may enter merged accounting as
   `duplicate_in_shard`/cross-shard first records from other
   `v` — checkable from merged records, not necessarily from the
   same `v`'s shard RESULT.
8. **Dispatch gate wording (§3.7).** "Same for P1–P3 dispatch
   with `w=0` logging" must also require `LOG_NORM_ZERO`
   logging; without it a reversed partial ruling still forces a
   P1–P3 rerun, which is the failure the gate exists to prevent.
   Minor record-field gaps (§3.2): P4 side record should carry
   `v` coeffs (not only `v_mod`/index), squarefree flag explicit,
   owner distinguishing P3a/P3b and P4-new for non-integer
   coeffs; `LOG_REJECT` should carry sha256/`GRH=1` like the
   other prefixes; E1 note (b)'s complement-representative claim
   for deg>11 fails when the complement is empty or `c0=0`
   (e.g. `v=1`: Φ23 complement `y`) — contract exclusion stands,
   but do not quote the complement as covering those classes.

## 3. What stands unchanged

Contract-vs-convention split, E0–E10 partition (every candidate/
divisor exactly one primary bucket, sub-buckets labelled subsets),
side bucket never banks toward span/two-hit/kill, rebucketing on
ratification + independent verifier before any span number,
unramified qualifier on nulls until census/ratification,
`delta_paid=0`, `closes=0`, GRH=1. With §2 fixes folded into
headers, dispatch need not wait for the torsion ruling; without
fixes 1–3, keep the pre-dispatch gate.

RESULT swarm116_t12_exclusion_review table=swarm116_t12_exclusion_table_E0_E10 precedence_crack19_verified=1 accounting_identities_verified=1 exact_norm_pass_semantics=crack19_not_P1_wording qr_mask_zero_pass_must_pin=1 epistemic_split_verified=1 side_bucket_never_banks_verified=1 w_zero_nonsquarefree_catch_verified=1 P4_E3_redundancy_verified=1 fixes_required=null_outside_ambient_qualifier,log_line_count_asserts_partial_block_flush,analytic_occurrence_sum_labelling,P4_RESULT_semantics_distinct_u_raising_owned_resume,calibration_normal_run_counted,v0_census_complete_and_cap_conditions,additivity_outside_ambient_caveat,dispatch_gate_LOG_NORM_ZERO dispatchable_after_header_fixes=1 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: verifying `exact_norm_pass` required reading crack19
  counter placement, since P1 §2.5's wording admits the opposite
  reading; and RESULT-field semantics (`distinct_u`,
  `factorisations`, resume cumulation) are defined in no lane
  spec, so the table's identities cannot pin them by reference.
- Guessed: nothing computational. Whether `v=0` subset count
  approaches the 200,000 cap, and whether any census divisor has
  `e≠(0,0)` or lands outside ambient, are empirical and open
  until P4a runs side-scored.
- Rule that would help: every producer RESULT field gets a
  one-line definition + identity term in the shared table (not
  just exclusion counters), and every flushed log prefix gets a
  count identity against its counter, including partial-block
  behaviour on kill. Sixth recurrence of
  exclusion/calibration provenance friction in the t12 lanes.
