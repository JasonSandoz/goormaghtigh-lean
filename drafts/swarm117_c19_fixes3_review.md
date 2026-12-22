# swarm117 lane76 — review of C19 pilot fixes3 C1/C2

Scope: audit `drafts/swarm117_c19_fixes3.md` (lane70) C1/C2
against the one required fix in
`drafts/swarm117_c19_fixes2_review.md` (lane59), with
`drafts/swarm117_c19_fixes2.md` (lane50, B1–B5) as the text
being amended. No execution, no Lean/GHA/git; this note is the
only write. Ceiling throughout: span 5/6, c5+c6=1 missing,
isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0;
cap `timeout 300`/lane frozen, no raise authorised.

## Verdict

**Apply-ready as a set: A1–A5 + B1–B5 + C1/C2.** C1 is
lane59's required clause verbatim, inserted at the exact
point lane59 named, and C2 adds the two corresponding
verdict-path rows with consequences matching the clause.
Nothing in C1/C2 moves a count, lane, cap, or ceiling value,
reopens either scheduling deviation (c0>0 exclusive, R1
before C1/C2), or needs a new card or a Jason decision.
Lane59's non-blocking residuals stand as noted there; C1/C2
neither worsen nor reopen them.

## C1 audit — invalid G4 / first-quarter clause

- **Verbatim and correctly placed.** The quoted clause
  matches lane59's required text word for word, and the
  insertion point exists as described in B4: immediately
  after "…extended re-selection is the next 2 half-lanes of
  that class at 2 concurrent." and before "A missing or
  incomplete launcher log is inconclusive, never assumed
  valid." No other B4 sentence is touched.
- **Both missing paths supplied.** G4 batch and first
  quarter batch — the two monitored batches B4 created
  without an inconclusive path — now have one: no licence,
  no class/sub-class red verdict, deterministic re-selection
  of the next lanes in canonical order for the same batch
  type (G4: next unbanked corner + next Lc−1 unbanked
  endpoint non-corner fillers at exactly Lc, monitored;
  quarter: next batch of 4, monitored as a first batch),
  repeated until a valid batch decides. Re-selected lanes
  are queue lanes that bank as coverage anyway and banked
  lanes are never re-run (B2), so no lane count moves.
- **Precedence is in the clause, not only in the notes.**
  Lane70's reading notes are explicitly not inserted text,
  so the clause must stand alone — it does. "No licence and
  no class/sub-class red verdict" plus re-selection "until a
  valid batch decides" entails that a G4 corner >260 s
  (EXIT:0) in an invalid batch does not quarter-split the
  corner sub-class, and a first quarter batch with max in
  (200,260] s in an invalid batch neither licenses ≤4 nor
  drops the remainder to ≤2. The outcomes surviving
  invalidity are exactly those named: bankability iff G0
  (B2), quarter-replacement of a timed-out piece with its
  quarters held at their B3 position (B2a), assert-failure
  class stop (B2b), and the sole terminal exception
  (quarter >260 s/timeout, no eighth-split to re-monitor
  toward). The applier notes are clarifications of these
  entailments, not load-bearing additions.
- **Substitution wired in.** "Substitution of a
  non-canonical lane (B3) counting as invalidity" closes
  lane59's precedence note: B3's substitution-voids-verdict
  rule now points at a B4 validity criterion that lists it,
  for both batch types B4 added.
- **"Next unbanked" is deterministic read with B2/B3.**
  Banked lanes are skipped by the word "unbanked"; a
  timed-out piece already quarter-replaced under B2a is not
  re-laned as a half, since the clause queues its quarters
  for the valid verdict instead. Queue exhaustion across
  repeated invalid attempts grants no licence by default —
  fail-closed, and the correct reading of "repeated until a
  valid batch decides" when no valid batch remains possible;
  any concurrency beyond a licensed level then needs a new
  card, not bank-time judgement. Each invalid attempt banks
  whatever satisfies G0 and advances the canonical queue, so
  repetition cannot loop on the same lanes.

## C2 audit — verdict-path table rows

- Both required rows are present (G4 invalid,
  quarter-first-batch invalid) with insertion points that
  exist in B4's table (after the G4 corner >260/timeout row
  and after the quarter lane >260/timeout row); row order
  is correctly stated as not load-bearing.
- Consequences match C1 exactly: inconclusive, no licence
  (no corner licence / no ≤4 licence), no red verdict (no
  corner red / no drop-to-2), coverage counts iff G0,
  assert failure stops the class, re-selection as in C1.
  The G4 row correctly includes timed-out-piece
  quarter-replacement with quarters held for the verdict
  and no terminal exception; the quarter row correctly
  omits quarter-replacement and carries the terminal
  >260 s/timeout exception instead. Entry conditions
  (endpoint green Lc; red class) match B4.
- The outcome shorthand "invalid log/window/extra
  heavy/substituted lane" matches the existing pilot row's
  style; unwrapped/over-cap invalidity (B4 criterion iii)
  remains covered by the table's any-lane unwrapped row and
  by C1's general "invalid monitored batch". Not a gap.

## Set-level check

With C1 inserted and the C2 rows added, every monitored
batch type in B4's own list — pilot, extended pair, G4
corner batch, first quarter batch — has a stated invalid
outcome with deterministic re-selection, which was lane59's
sole blocker. B1–B5 were already audited closed by lane59
and are untouched here. Caps stay frozen at 300 s,
split-not-raise throughout; span/delta/closes/GRH unmoved;
the two scheduling deviations remain open as flagged and
untouched. Applier order stands as before: B over A, C1
into B4's validity paragraph at the named point, C2 rows
into B4's table. No re-pricing, no new card, no Jason
decision.

RESULT swarm117_c19_fixes3_review verdict=apply_ready_A1-A5+B1-B5+C1C2 C1=lane59_required_clause_verbatim_insertion_point_exact_precedence_in_clause_substitution_counts_invalid_reselection_deterministic_terminal_quarter_exception C2=both_invalid_rows_present_consequences_match_C1 caps=timeout300_frozen_no_raise executed=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: verifying that lane70's reading notes are
  entailments of the inserted clause rather than rules
  living only outside the inserted text — each coincident
  outcome (invalid × red/amber/timeout/assert/unwrapped)
  had to be traced through C1 + B2/B3 alone, the same
  interaction-checking cost lanes42/59/70 reported.
- Guessed: nothing executed; clause identity and insertion
  points verified by direct text comparison against
  lane59's required fix and B4. Queue-exhaustion
  fail-closed reading accepted as entailment, not new
  policy.
- Rule that would help: lane59's sharpened table rule,
  now satisfied — every monitored batch type an amendment
  creates gets an invalid row in the same note. Measure
  met here: zero monitored batches without an inconclusive
  row; keep measuring at each future amendment.
