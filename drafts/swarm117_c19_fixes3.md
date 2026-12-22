# swarm117 lane70 — C19 pilot fixes3: invalid monitored-batch clause

One-clause fix per `drafts/swarm117_c19_fixes2_review.md`
(lane59), amending `drafts/swarm117_c19_fixes2.md` (lane50,
B1–B5) over `drafts/swarm117_c19_pilot_fixes.md` (A1–A5) and
`drafts/swarm117_c19_pilot_spec.md`. B4 made the G4 corner
batch and the first quarter batch monitored batches but stated
the inconclusive/re-selection path only for pilot and extended
batches, and the verdict-path table had invalid rows only for
those two. This note supplies exactly that clause and the two
corresponding table rows; nothing else in A1–A5 + B1–B5 moves.
No count, lane, cap, or ceiling changes: `timeout 300`/lane
frozen, no raise authorised, span 5/6, c5+c6=1 missing,
isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0; the
two scheduling deviations (c0>0 exclusive, R1 before C1/C2)
remain untouched. Design only: no execution, no Lean/GHA/git;
this note is the only write.

## C1. Invalid G4 / first-quarter batch — exact clause

Insert into B4's validity paragraph, immediately after the
pilot/extended re-selection sentence (ending "…extended
re-selection is the next 2 half-lanes of that class at 2
concurrent.") and before "A missing or incomplete launcher log
is inconclusive, never assumed valid.":

> The same inconclusive rule applies to the G4 batch and the
> first quarter batch, substitution of a non-canonical lane
> (B3) counting as invalidity: an invalid monitored batch
> issues no licence and no class/sub-class red verdict;
> bankable lanes in it still count (B2), a timed-out piece is
> still quarter-replaced (B2a) with its quarters queued at
> its B3 position once the relevant verdict releases them,
> and an assert failure still stops the class (B2b).
> Re-selection is the next lanes in canonical order for the
> same batch type — G4: next unbanked corner lane plus the
> next Lc−1 unbanked endpoint non-corner fillers at exactly
> Lc concurrent, monitored; quarter: the next batch of 4
> quarters, monitored as a first batch — repeated until a
> valid batch decides. Sole exception: a quarter lane
> >260 s or timing out is terminal even in an invalid batch
> (no eighth-split exists to re-monitor toward).

Reading notes for the applier (not part of the inserted text):

- Precedence where invalidity coincides with a slow outcome:
  invalidity wins over the timing verdict in both batch types
  — a G4 corner >260 s (EXIT:0) in an invalid batch is
  bankable coverage if G0 holds but does **not** quarter-split
  the corner sub-class, and a first quarter batch with max in
  (200,260] s in an invalid batch neither licenses ≤4 nor
  drops the remainder to ≤2; the next batch of 4 is monitored
  as a first batch and decides. The only outcomes that survive
  invalidity are the ones the clause names: bankability (B2),
  quarter-replacement of a timed-out piece (B2a), assert-failure
  class stop (B2b), and the terminal quarter >260 s/timeout
  exception.
- "Next unbanked" in re-selection skips lanes already banked
  in the invalid batch (never re-run, B2) and a timed-out
  piece already quarter-replaced under B2a (its quarters wait
  at their B3 position for the valid verdict; the piece itself
  is not re-laned as a half). Fillers banked in an invalid G4
  batch likewise count as coverage and are skipped, so the
  re-selected G4 batch is the next corner lane plus the next
  Lc−1 fillers, still exactly Lc concurrent, still monitored
  (15 s window, launcher log, heavy-lane definition as in B4).
- Repetition is unbounded in wording but not in lanes: each
  invalid attempt banks whatever satisfies G0 and advances the
  canonical queue, so re-selection strictly consumes queue
  position; no lane is re-run and no cap moves. If the queue
  for a batch type is exhausted with no valid batch (e.g. all
  corner lanes banked across invalid G4 attempts), there is no
  verdict left to issue and no licence to grant — the banked
  coverage stands and any concurrency beyond what a valid
  batch licensed needs a new card, not judgement at bank time.
- Substitution voids the verdict (B3) is now wired into B4's
  validity criteria for these two batch types by the clause's
  first sentence, closing lane59's precedence note; the same
  reading already applied to pilot/extended via B3 + B4.

## C2. Verdict-path table rows (add to B4's table)

Insert after the "G4 corner … corner >260/timeout" row and
after the "quarter lane … >260 or timeout" row respectively
(row order within the table is not load-bearing; both rows
must be present):

| batch | entry | outcome | consequence |
|---|---|---|---|
| G4 corner | endpoint green Lc | invalid log/window/extra heavy/substituted lane | inconclusive; no corner licence, no corner red; coverage counts iff G0, timed-out piece quarter-replaced (quarters held for verdict), assert fail stops class; re-select next unbanked corner + next Lc−1 unbanked non-corner fillers at exactly Lc, monitored, until a valid batch decides |
| quarter first batch | red class | invalid log/window/extra heavy/substituted lane | inconclusive; no ≤4 licence, no drop-to-2 verdict; coverage counts iff G0, assert fail stops class; next batch of 4 quarters monitored as a first batch, until a valid batch decides — except any quarter >260 s/timeout is terminal even here: stop, diagnose, re-price; no eighth-split |

## Net effect

With C1 inserted in B4 and the C2 rows added to the table,
every monitored batch type B4 creates — pilot, extended pair,
G4 corner batch, first quarter batch — has a stated invalid
outcome: inconclusive, bankability still iff G0, deterministic
re-selection in canonical order, repetition until a valid
batch decides, with only the terminal-quarter and
assert-failure outcomes surviving invalidity. That is the one
clause lane59 required; A1–A5 + B1–B5 + C1/C2 are then
apply-ready as a set, with no re-pricing, no new card, and no
Jason decision. Lane59's non-blocking residuals stand as
noted there and are not reopened here.

RESULT swarm117_c19_fixes3 fix=C1_invalid_G4_and_first_quarter_batch_clause_substitution_counts_invalid_no_licence_no_red_bankable_counts_timedout_quarter_replaced_assert_stops_reselect_next_canonical_monitored_until_valid_terminal_quarter_exception C2_table_rows=G4_invalid+quarter_first_batch_invalid apply_ready=A1-A5+B1-B5+C1C2 caps=timeout300_frozen_no_raise executed=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: checking the clause against coincident outcomes
  (invalid × red/timeout/assert) rather than invalid alone —
  the precedence reading (invalidity wins over timing, named
  outcomes survive) had to be made explicit in the applier
  notes so bank time needs no judgement, the same
  interaction-checking cost lanes42/59 reported.
- Guessed: nothing executed; the clause text is lane59's
  required fix verbatim, with two reading clarifications
  flagged as applier notes rather than silently folded in —
  "next unbanked" skips banked and quarter-replaced pieces,
  and queue exhaustion across invalid attempts grants no
  licence by default (fail-closed). Both are disputable
  pre-launch; neither moves a count or cap.
- Rule that would help: lane59's sharpened table rule,
  adopted — every monitored batch type an amendment creates
  gets an invalid row in the verdict-path table in the same
  note that creates it. Measure: zero monitored batches
  without an inconclusive row at next fixes review.
