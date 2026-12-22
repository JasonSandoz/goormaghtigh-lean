# swarm117 lane58 — review of t12 F5 draft (R9/R10 vs dispatch spec/review)

Date: 2026-12-21. Review only: no execution, Lean, GHA, or git;
this file is the only write. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH=1. Audited: `drafts/swarm117_t12_f5_draft.md` (F5a soft-vs-hard
300s, F5b verifier slot, exact R9/R10 recording text §4) against
`drafts/swarm117_t12_dispatch_spec.md` §§2/4/6,
`drafts/swarm117_t12_dispatch_review.md` F5a/F5b, and the R1–R8
text in `drafts/swarm117_t12_ratify_fixed.md` (ratify-ready modulo
F5 per `drafts/swarm117_t12_ratify_review.md`).

## Verdict

**Not quite record-ready verbatim; record-ready after the text
fixes G1–G5 below and main confirming two priced exceptions.**
The recommendations themselves are sound and faithful: F5a soft
start-deadline records the semantics §4 already implements
(deadline between blocks/v), F5b V1 (extra slot, same 300s,
preempts nothing) is exactly the dispatch review's suggestion.
Nothing moves a count, denominator, screen, subset cap, or null
wording. But R9/R10 as drafted collide with R3 field
exhaustiveness, leave the timeout/crash record's author unnamed,
and give the atomic verifier a start-deadline that never bites.
Two genuine main decisions remain inside the recommendation and
must be recorded as accepted, not assumed: the 450s backstop
(occupancy >300s, zero extra counted work) and peak-10
concurrency (if 9 is a hard ceiling, V2 is the fallback and R10
needs its alternate text, which the draft does not supply;
likewise pure-A R9 text if main reads the frozen cap strictly).

## F5a analysis (§§1–2): PASS in substance

- §4 as written is indeed soft: "300s hard cap" + deadline
  between blocks (P1–P3) / between v (P4) + 120s `pari_sqrt`.
  Overrun sizing is honest: screen-only block 8,192 u ≈7–8s at
  the ~1,100 u/s scale (flagged as scale, not measurement);
  passer-bearing block bounded in practice by one 120s PARI
  timeout aborting the segment (§4), unbounded in principle via
  multiple slow-but-succeeding passers; P4 v the least-bounded
  unit (200,000 DP-before-generation bounds subsets, no per-v
  wall bound pinned). Prefix safety correctly separated from
  wall-clock: counted work is completed blocks/v + PROGRESS
  (R2/R6/R8), so F5a is occupancy + record shape only.
- Option B (hard kill at 300s) correctly rejected: discards the
  in-flight unit, needs a wrapper kill record to distinguish
  deadline-kill from crash (R6 invents no RESULT field), orphan
  `pari_sqrt` risk, and re-opens every header written to
  deadline-between-blocks. Option C's 450s = 120s PARI + 30s
  grace is flagged judgement, grants no counted work, and the
  draft correctly leaves the strict-cap reading to main.
- Minor: "deadline-adjacent v are ordinary" (v=0 heavy case at
  ordinal 0) is asserted, not pinned — other shards' heavy v
  are unknown; the backstop, not this claim, is what bounds P4.
  Also C inherits B's orphan-subprocess risk at 450s; R9 should
  say the wrapper kills the process group, not just the slot.

## F5b analysis (§3): PASS in options, gaps in the record

- V1–V4 pricing is complete and V4's rejection (independence,
  t18 deg-15 precedent) is right. One-at-a-time verifiers with
  second-distinct-`e`-type queue jump correctly serves the §6
  two-verified-types stop; timeout/crash ⇒ unverified, never
  rejected-by-timeout, is the only safe reading of §6's gate.
- But the verifier is a single atomic exact check, so "300s
  start-deadline (R9)" never bites: a check starting at 0s runs
  until the 450s backstop. The verifier's effective cap as
  drafted is 450s, not the advertised same-300s. Pin one:
  deadline checked between exact-check stages (divisibility /
  coords / rank), or a hard 300s kill for the verifier only
  (safe here — no counted prefix to protect, candidate stays
  unverified). Either is recordable; R10 must say which.

## R9/R10 exact text: defects G1–G5

- **G1 (R3 collision).** R9 adds `elapsed_s`/`overrun_s` to
  producer RESULT; R3 says no field outside its lists may
  appear in a segment RESULT. The draft's consequential edits
  never amend R3. Add `elapsed_s`, `overrun_s` to both the
  P1–P3 and P4 non-segment lists (or scope R9's fields as an
  R3 amendment in R9's own text). Same pass: pin
  `overrun_s = max(0, elapsed_s−300)` (in §2A, dropped from
  R9), the clock's start epoch (slot start vs post-calibration
  — §4 pins neither) and end (last unit completion vs RESULT
  emission), and the normal deadline-exhaustion `stop` token
  (§2A suggests `stop=deadline` "or similar"; R9 omits it, and
  §4's stop enum has no deadline value). Verifier RESULT (§3
  list) carries `elapsed_s` but no `overrun_s` — inconsistent
  with R9's "RESULT records" if R9 is read all-slot.
- **G2 (in-flight "counts" overstates).** R9: "the unit in
  flight at 300s runs to completion and counts under R2/R6."
  A block whose passer hits the 120s PARI timeout aborts the
  segment incomplete and counts 0 (§4/R8); a P4 v hitting
  `census_v0_cap` is `stop=cap_abort` and in no counter (§4).
  Qualify: counts iff it completes; PARI-timeout/cap-abort
  endings keep their §4 semantics regardless of start time.
- **G3 (who writes the failure record).** Backstop-killed
  producer: R9's wrapper record `stop=backstop_kill` needs its
  field set pinned (at minimum lane/shard + segment identity +
  elapsed) and an explicit "not a RESULT; prefix still derives
  from PROGRESS under R6, no field invented" clause, else it
  reads as the invented RESULT field R6 forbids. Verifier
  timeout/crash is worse: a crashed/killed verifier cannot emit
  its own RESULT with `verdict=unverified_crash`, and
  `log_asserts_ok=1` in such a record is meaningless. Pin the
  wrapper as author of unverified records, with
  `log_asserts_ok` absent (or 0) there, `=1` only in
  verifier-emitted confirmed/rejected RESULTs.
- **G4 (verifier field list vs §6 HIT record).** The 15-field
  list omits `reduction_debt=(deg u==11)` and P4's owner lane /
  factor-subset identity from §6's HIT record, both of which
  the quote gate needs carried through; `coords` does not say
  verifier-recomputed vs producer-supplied (independence is the
  point — pin recomputed, mismatch ⇒ rejected with reason);
  `candidate_ref` for P1–P3 must be lane-base-anchored global
  index (P3b-pos ≥153,433), not segment offset; `e_type` format
  unpinned. Also unaddressed: duplicate candidates (same exact
  `u` HIT in two lanes/segments) each spawn a verifier under
  R10's "each HIT candidate" — either dedup by exact `u` before
  spawn or record that duplicate verification is accepted cost.
  R10 should also restate §2's two qualifiers it drops:
  not importing the producer coords path, and no spawn once
  §6's two-verified-types stop has fired (a running slot's
  third HIT otherwise spawns a verifier §2 forbids).
- **G5 (queue state on unverified).** §6 covers confirmed and
  rejected; R10 adds unverified ⇒ returned to main, no
  auto-retry, but does not state producer-queue state while a
  candidate sits unverified — in particular after two candidate
  types have stopped new dispatch (§6), an unverified verdict
  leaves dispatch stopped until main acts. Say so explicitly,
  mirroring §6's rejected-resume sentence.

## Consequential edits (§4 of draft): incomplete set

Listed edits (§4 bullet rename, §2 verifier append, §1 item 4
R1–R8→R1–R10, RESULT token append) are correct but not the full
set. Missing: R3 field-list amendment (G1); §5 preamble (R1–R6
segment-only, R7–R8 judgement — R9/R10 need their clause);
§1 item 4 exact replacement sentence naming R9/R10 (the draft
gives only the range change, unlike ratify_fixed's exact text);
§4 early-stop bullet admitting `backstop_kill`/deadline as
involuntary terminations (cf. ratify_fixed fix 4); §6 outcome
matrix unverified branch (G5). With G1–G5 folded and main
accepting backstop-450 + peak-10 (or supplying pure-A / V2
alternate R9/R10 text), verdict becomes: **record-ready** —
dispatch then waits only on fold/grep/C8-checklist gates, as
the draft claims. `delta_paid=0`, `closes=0`, GRH=1 untouched
throughout; no cap raise is smuggled (counted-work allowance
unchanged), but aggregate occupancy (450s backstop, 10th slot)
is a real exception to record, exactly as R7 recorded 2×300s.

RESULT swarm117_t12_f5_review verdict=not_quite_record_ready_verbatim_record_ready_after_G1_G5_plus_main_accepts_backstop450_peak10 F5a=PASS_soft_start_deadline_records_inherited_semantics_hard_kill_rejected F5b=PASS_V1_extra_slot_preempts_nothing_matches_review G1=R9_elapsed_overrun_collide_R3_exhaustiveness_clock_epoch_stop_token_unpinned G2=inflight_counts_needs_completes_qualifier_PARI_timeout_cap_abort_count_0 G3=wrapper_failure_record_author_fields_log_asserts_ok_unpinned G4=verifier_fields_omit_reduction_debt_owner_coords_provenance_candidate_ref_anchor_dedup_stop_exception G5=unverified_queue_state_unstated consequential_missing=R3_amend_sec5_preamble_sec1_item4_exact_sec4_stop_enum_sec6_unverified GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: R9/R10 had to be checked against three scopes at
  once (spec §§2/4/6, review F5, ratified R1–R8) because the
  draft's consequential-edit list understates its own blast
  radius — the R3 collision and §5 preamble only surface
  against ratify_fixed's text, which the draft cites but does
  not diff against.
- Guessed: nothing computational. Judgement, flagged: treating
  backstop-450 and peak-10 as main-acceptance items rather than
  defects (the draft prices both honestly), and G3's
  `log_asserts_ok` absent-or-0 choice left to main.
- Rule that would help: any draft adding RESULT fields or a
  slot class ships with a diff against the field-exhaustiveness
  item (R3) and the stop/verdict enums in the same file —
  new fields that R3 forbids are the F5 analogue of R6's
  scope error.
