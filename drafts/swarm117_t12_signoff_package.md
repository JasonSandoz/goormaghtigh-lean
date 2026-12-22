# swarm117 lane81 — t12 main sign-off package (R1–R10 + H1/H2 + priced exceptions)

Date: 2026-12-21. Package only: no execution, Lean, GHA, or git;
this file is the only write. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH=1. Nothing below is signed, applied, or dispatched by this
file — it is the single checklist main signs against.

Sources (exact text lives there; this package does not replace it):
R1–R8 + consequential fixes 1–5 in
`drafts/swarm117_t12_ratify_fixed.md` (reviewed:
`drafts/swarm117_t12_ratify_review.md`, verdict
`ratify_ready_modulo_F5`); R9/R10 + R3 amendment + consequential
edits 1–8 + alternates in `drafts/swarm117_t12_f5_fixed.md`
(reviewed: `drafts/swarm117_t12_f5_fixed_review.md`, verdict
`record_ready_modulo_priced_exceptions_backstop450_peak10_plus_fold_clauses_H1_H2`,
G1–G5 PASS); dispatch spec `drafts/swarm117_t12_dispatch_spec.md`.

## The one decision main owes

Sign R1–R10 as written (accepting both priced exceptions, §A),
or sign with one/both alternates (§B). H1/H2 (§C) ride in the
same sign-off either way. No other design choice is open: no
count, denominator, screen, subset cap, or null wording moves;
counted-work allowance is unchanged throughout.

## A. Priced exceptions (accept explicitly, or pick the alternate)

- [ ] **E1 — backstop-450 occupancy (R9).** 300s is a
  start-deadline (no block/v starts at/after 300s; in-flight unit
  counts iff it completes); an external wrapper kill at 450s
  bounds occupancy only, grants zero additional counted work,
  kills the whole process group, and emits a non-RESULT
  `record=wrapper_kill`. This is aggregate occupancy beyond the
  frozen 300s cap, recorded as an explicit exception exactly as
  R7 recorded 2×300s — not a cap raise.
- [ ] **E2 — peak-10 concurrency (R10).** Each HIT candidate
  spawns an independent verifier as an extra 10th slot,
  immediately, preempting/pausing nothing (unless §6's
  two-verified-types stop has fired); verifier hard-killed at
  300s, no 450s extension, no auto-retry, timeout/crash ⇒
  unverified (never rejected), dispatch state frozen until
  main's explicit act.

## B. Alternates if an exception is declined (drop-in, no redraft)

- [ ] **Pure-A R9** (decline E1): exact deletion/substitute and
  its four consequential adjustments + token variant
  `R9_..._no_backstop` in `swarm117_t12_f5_fixed.md` §3.
  Consequence accepted: occupancy = 300s + in-flight unit,
  unbounded in principle; crashed slot merges from PROGRESS
  under R6 with no wrapper record.
- [ ] **V2 R10** (decline E2; 9 = hard ceiling): exact
  first-sentence replacement + §2/preamble/§1/token variants
  (`R10_verifier_next_free_slot_peak9_...`) in
  `swarm117_t12_f5_fixed.md` §3. Consequence accepted: verifier
  heads the queue, runs in next free producer slot; quoting
  gate may wait one producer slot. If V2 chosen, also carry
  R10's no-spawn-after-two-verified-types qualifier into the
  replacement first sentence (review nit, §D).

## C. Fold clauses H1/H2 (exact wording, same sign-off)

- [ ] **H1.** "Checks run in §6's listed order; `coords` and
  `e_type` are present iff the coords stage was reached (so
  present for `coords_mismatch`, `e_zero`, `rank_crosscheck`
  and any confirmed verdict), absent otherwise, never NA or
  invented."
- [ ] **H2.** "Computational inputs are `u`, `v`,
  `candidate_ref`, and the pinned export sha256 only; producer
  coords (comparison target, consulted only after
  recomputation), P4 owner/factor-subset/`v_mod`, and
  `also_refs` are pass-through metadata, never inputs to the
  recomputation."

## D. Minor nits to apply at fold (non-blocking, from F5-fixed review)

- [ ] R10 `overrun_s` parenthetical softened to "normally 0"
  (formula `max(0, elapsed_s − 300)` governs at the boundary).
- [ ] `wrapper_kill` field name pinned (`lane`, value = shard id
  for P4, or a `shard` field) — the set is claimed exact.
- [ ] (V2 only) no-spawn qualifier carried per §B above.
- Noted, no edit needed: §4 timeout/crash bullet need not name
  `stop=deadline`/`backstop_kill` returns-to-main; the §4
  early-stop append + §4/R6 fresh-allocation rule cover it.

## E. R1–R10 checklist (sign-off = ratify verbatim in effect)

Segment-only semantics (only implementable reading; dedup state
is not carried across segments):

- [ ] **R1 (P4, C4)** segment-local counters over
  `[segment_start, segment_end_exclusive)`; distinct/qualifying
  identity; raising identity with
  `raising_owned_P3 = raising_owned_P3a + raising_owned_P3b`
  (five owned fields never summed); `last_global_index`,
  `complete_shard` merge-only meanings.
- [ ] **R2 (P1–P3, M1b)** `counters_scope=segment`, lane-base
  anchored coordinates (P3b-pos fresh start 153,433),
  `tested`/`last_index`/`complete` formulas, merge only over
  partitioning segments.
- [ ] **R3 (field exhaustiveness, pins (b)–(c))** exact P1–P3
  and P4 non-segment lists **as amended by R9** (`elapsed_s`,
  `overrun_s` added to both); P4 `tested`/`segment_end_exclusive`
  cumulative formulas; cap-abort fields present iff
  `stop=cap_abort`; wrapper records outside R3, own exact sets.
- [ ] **R4 (dedup/banking)** first occurrence segment-local;
  cross-segment/shard resolution at merge by exact `u`, owner
  rule; banked `e` types are stop state, never counters;
  merged `side_raising_present` = OR; v/−v one divisor.
- [ ] **R5 (census, M4/C6)** per-segment status, merge from
  CENSUS_V0_* records with stated precedence; exactly one
  `outcome=complete` for ordinal 0 (second aborts merge);
  `census_v0_subset_dp_count` integer/NA conditions, NA never
  0/−1, no arithmetic on NA; merged dp_count + cap asserts
  (complete ⇒ ≤200,000; cap_abort ⇒ >200,000).
- [ ] **R6 (hard-kill merge, scoped)** P1–P3: every PROGRESS
  line, block partition/single-degree/`block_id`/`raw_next`
  asserts, tail-block end from PROGRESS. P4: per-v PROGRESS,
  no blocks/`raw_next`, counted rule, census from records.
  All lanes: no invented RESULT fields; no PROGRESS = nothing
  counted.
- [ ] **R7 (judgement)** P3b always sign-sharded (153,433 each),
  rate trigger deleted, aggregate wall cap 2×300s, denominator
  306,866 unchanged, null needs both shards complete at merge.
- [ ] **R8 (judgement)** `block_size=8192` pinned header
  constant; blocks never mix degrees; mid-block interruption
  counts 0, re-run on resume; changing 8192 = new sign-off.
- [ ] **R9 (F5a)** per §A E1 (or §B pure-A): epoch = slot
  process start incl. calibration, no re-zeroing;
  `elapsed_s` ceiling to RESULT emission;
  `overrun_s = max(0, elapsed_s − 300)`; `stop=deadline` with
  specific-token precedence; in-flight counts iff completes;
  PARI-120s timeout / `census_v0_cap=200000` semantics
  unchanged; wrapper-kill record exact fields, not a RESULT.
- [ ] **R10 (F5b)** per §A E2 (or §B V2): dedup by exact `u`
  before spawn, `also_refs`/alias inheritance; one verifier at
  a time, second-distinct-`e`-type first; hard 300s kill;
  exact RESULT field set incl. `reduction_debt`, P4-only
  `owner_lane`/`factor_subset`/`v_mod`, verifier-recomputed
  `coords`, `e_type=(a,b)`, `reject_reason` enum;
  `wrapper_unverified` exact set; only `verdict=confirmed`
  satisfies the quote gate; unverified holds dispatch stopped,
  main-act-only resume; no counters, never in denominators.

Judgement pins inside R9/R10 being signed with them (flagged in
the fixed draft, not smuggled): epoch incl. calibration;
hard-300 verifier kill over stage-deadline; `log_asserts_ok`
absent (not 0) in wrapper records; dedup-by-`u` over duplicate
verification; `reject_reason` token set named from §6's checks.

## F. Consequential edits applied with the sign-off (exact text in sources)

- [ ] Dispatch-spec §5 replaced by ratify_fixed R1–R8 text,
  R9/R10 appended after R8, §5 preamble clause updated
  (f5_fixed edit 2; pure-A/V2 wording if §B chosen).
- [ ] R3 amendment: `elapsed_s`, `overrun_s` inserted at the
  two exact points (f5_fixed edit 1).
- [ ] §1 item 4 exact R1–R10 sentence (f5_fixed edit 3,
  supersedes ratify_fixed fix 1; apply by line — bold markers,
  ratify-review nit).
- [ ] §2: P3b "(Ratified as §5 R7.)" append (ratify fix 2);
  verifier R10 append (f5_fixed edit 4; V2 variant if chosen).
- [ ] §4: block-size "(Ratified as §5 R8.)" (ratify fix 3);
  first bullet → 300s start-deadline + 450s backstop wording
  (f5_fixed edit 5; "(R9; no backstop)" if pure-A); early-stop
  voluntary/involuntary wording (ratify fix 4) + deadline/
  backstop-kill append (f5_fixed edit 6).
- [ ] §6 two-types bullet: unverified append (f5_fixed edit 7).
- [ ] H1/H2 clauses (§C) + nits (§D) folded.
- [ ] RESULT token: ratify_fixed R1–R8 token + f5_fixed edit 8
  append (or pure-A/V2 token segments per §B).

## G. After sign-off (not part of it; dispatch still gated)

Sign-off closes the last ratification gate only. Dispatch
waits on the pre-existing fold/grep/C8-checklist gates
(dispatch spec §1: C0–C8 + M1–M5 + pins (a)–(c) folded, grep
gates, C8 checklist in each header), then headers record
"Ratification R1–R10" per §1 item 4. Dispatch without the
sign-off recorded in the header reopens the ambiguity fix 4
exists to close. `auto_resume=0`, `auto_retry=0`, P5 not
dispatched, caps frozen (`pari_sqrt` 120s, subset cap 200,000)
unless main separately prices a change. GRH=1, `delta_paid=0`,
`closes=0` untouched by any branch of this package.

## Sign line (main fills in)

```
t12 sign-off: R1-R10 [as written | pure-A R9 | V2 R10 | both alternates]
E1 backstop450 [accepted | declined->pure-A]  E2 peak10 [accepted | declined->V2]
H1/H2 folded: [ ]   nits D applied: [ ]   signed: ____  date/time: ____
```

RESULT swarm117_t12_signoff_package checklist=R1_R10_plus_H1_H2_plus_priced_exceptions_E1_backstop450_E2_peak10 alternates=pureA_R9_V2_R10_drop_in consequential=ratify_fixes1_5_plus_f5fixed_edits1_8_plus_H1H2_nits post_signoff_gates=fold_grep_C8_checklist_header_recording signed=0 applied=0 dispatched=0 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the sign-off surface is spread over four files
  (ratify_fixed, ratify_review, f5_fixed, f5_fixed_review) with
  overlapping consequential-edit numbering (ratify fixes 1–5
  vs f5_fixed edits 1–8, one superseding another); assembling
  one checklist meant reconciling which edit wins (§1 item 4)
  rather than concatenating lists.
- Guessed: nothing computational. Judgement, flagged: H1/H2
  and the four review nits are presented as same-sign-off fold
  items (per the review's classification), and the two priced
  exceptions are promoted to §A as the headline decision
  because they are the only items main can decline; R1–R8 are
  summarised, not re-quoted, to keep one checklist — exact text
  stays in the source drafts.
- Rule that would help: when a review verdict is "record-ready
  modulo X", the fixing lane ships the main sign-off checklist
  (decisions, alternates, fold clauses, consequential edits,
  sign line) in the same round, so main signs once against one
  file instead of reconstructing the gate from verdict tokens.
