# swarm117 lane59 — review of C19 pilot fixes2 B1–B5

Scope: audit `drafts/swarm117_c19_fixes2.md` (lane50) B1–B5
against the five required fixes and minor gaps in
`drafts/swarm117_c19_fixes_review.md` (lane42), with
`drafts/swarm117_c19_pilot_fixes.md` (A1–A5, lane34) and
`drafts/swarm117_c19_pilot_spec.md` (lane16) as the text being
amended. No execution, no Lean/GHA/git; this note is the only
write. Ceiling throughout: span 5/6, c5+c6=1 missing,
isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0;
cap `timeout 300`/lane frozen, no raise authorised.

## Verdict

**Not quite apply-ready as a set — one wording clause short.**
B1, B2, B3 and B5 close their lane42 blockers cleanly, and B4
numbers every concurrency lane42 asked for. But B4 makes the
G4 corner batch and the first quarter batch *monitored*
batches without stating the inconclusive path for either:
the validity paragraph defines re-selection only for pilot
and extended batches, and the verdict-path table has invalid
rows only for those two. An invalid G4 batch (extra heavy
lane, start-window miss, missing launcher log — all plausible
in a swarm) would leave the applier judging at bank time
which corner lane re-runs as G4, with which fillers, and
whether a corner timeout in that batch condemns the corner
sub-class; an invalid first quarter batch likewise leaves
the licence for the remaining quarters undefined. That is
exactly the bank-time judgement lane42 required eliminating.
The fix is one clause (below), no re-pricing, no Jason
decision, neither scheduling deviation reopened. With that
clause added, A1–A5 + B1–B5 are apply-ready as a set.

## Blocker-by-blocker audit

### (1) Quarter argv indistinguishable — closed by B1

`q0`–`q3` vs bare `0|1` is mutually exclusive by syntax, no
default piece, and the reject list (`2`, `3`, `q4`, `Q0`,
`--quarter`, missing/third argument) plus "no other second
argument is accepted" covers the rest. Containment
(q0,q1 ⊂ half0; q2,q3 ⊂ half1) makes a timed-out half `h`
replace by exactly `q(2h)`, `q(2h+1)`; disjointness/union/
2,002-each asserts and `tested` = 13,517,504 interior /
15,567,552 endpoint are exact (2,002×6,752 and 2,002×7,776,
recomputed). `piece=` echo in RESULT prevents granularity
misreading at bank time, and creating-lane + header review
gating is retained. B1 explicitly supersedes both A1
occurrences of the old `<quarter 0..3>` form (command block
and precondition), so no ambiguous form survives application
— provided the applier applies B-over-A in that order, as
B1's supersession line directs.

### (2) Bankable-whatever-the-verdict vs G0 — closed by B2

Bankable iff G0 for every lane type, timing verdict never
confers or removes bankability, red-but-bankable counts,
timed-out half quarter-replaced and never counted, partial
progress discarded. The three non-bankable consequences are
the right ones, including prohibiting quarter-splitting a
buggy (assert-failed) lane to mask the bug. Lane42's A3/A4
interaction is also closed: "extended amber is red however
the class entered the extended round", no second extended
round — read with B4's table row "invalid concurrency/log ⇒
inconclusive; next pair in order, still one valid round
owed", i.e. an inconclusive attempt does not consume the one
valid round. That reading is consistent, though B2's "no
second extended round in either case" relies on the table
to say so.

### (3) Extended selection undeterministic — closed by B3

Canonical order (ascending cell, half0 before half1, skipping
banked, recorded pre-launch, substitution voids the verdict)
covers extended, G4, quarter and mass queues. Cell lists
verified against the split spec's partition: interior
{7,8,9,10,13,14,15,16,19,20,21,22,25,26,27,28} (16 cells /
32 half-lanes), endpoint the complementary 20 cells / 40
half-lanes, corners {0,5,30,35} inside endpoint. Holding
corners out of every queue until G4 is the right call — naive
ascending order would have put corner cell0 in the endpoint
extended pair and confounded the class verdict with the G4
sub-class. Concrete selections check out against banked
P1–P4 (cell15, cell23): interior extended = cell7 half0/half1,
endpoint extended = cell1 half0/half1, first G4 = cell0 half0.
Quarter queue (cell order, q0–q3, skipping quarters of banked
halves, timed-out half's quarters at its queue position) is
deterministic. One precedence note for the applier, not a
blocker: B3's endpoint order (non-corner first, corners last)
governs selection queues, while the mass-queue sentence
(corners immediately after the G4 batch, then remaining
non-corner) is the specific rule for the mass queue and
governs there; B4's "(B3 position)" for remaining corners
means that mass-queue position.

### (4) Quarter/G4 concurrency + G4 verdict — numbered by B4, one path missing

Numbers all present and decidable: quarter queue exactly 4
concurrent, first batch monitored, (200,260] s drops the
remainder to ≤2 (first or later batch), >260 s/timeout
terminal with no eighth-split; G4 as one of exactly Lc
concurrent (Lc = 4 green pilot / 2 green extended), first
corner lane plus next Lc−1 non-corner fillers, verdict by the
corner lane's wall time alone, amber ⇒ exactly one corner
extended lane (cell0 half1 + one filler, exactly 2), red ⇒
quarter-split unbanked corners, no second corner extended
lane. Filler and corner-extended lanes are mass-queue
territory banked as coverage, so no lane count moves. The
quarter-at-4 licence even when Lc = 2 is a stated judgement
(first batch monitored, drop-to-2 rule), disputable
pre-launch as lane50's friction footer owns — explicit, not
ambiguous. **Missing: the inconclusive path for these two
monitored batches** (see Verdict). B4's validity paragraph
defines re-selection for pilot (next 2+2) and extended (next
pair) only; the table likewise. Precedence is also unstated
where invalidity and a red/timeout outcome coincide in a
G4/quarter batch (table rows conflict by omission), and B3's
substitution-voids-verdict rule points at B4, which does not
list substitution among its validity criteria.

### (5) Extended validity + heavy-lane definition — closed by B4

Heavy lane defined (any crack*.py, Pool(4) parent, PARI/Sage/gp,
Lean check/build, anything under `timeout 300`; doubt ⇒ heavy),
validity evidence is the launcher log (identity, argv,
start/end, exit per heavy lane) rather than sampled counts,
valid iff exactly the prescribed count, 15 s start window,
non-empty common overlap, no non-batch heavy lane overlapping
the batch window, all under `timeout 300`; missing/incomplete
log is inconclusive, never assumed valid — fail-closed if no
launcher log exists. Extended pair explicitly under the same
rule with 2 in place of 4; accidental solo/3-concurrent is
inconclusive, not judgement. The 60 s → 15 s tightening
(lane42's note) is stated as "throughout"; the applier must
replace both 60 s occurrences in A2's inserted text, since B4
supersedes A2's recording/validity sentences rather than
reprinting the whole paragraph. The count-based-contention
assumption behind 2-interior + 2-endpoint licensing 4
same-class lanes is stated for pre-launch dispute, as lane42
asked.

### Minors — all closed

Mass-queue command form (`timeout 300 … <cell> <half>`,
canonical order, batches of exactly the licensed concurrency,
launcher-logged, unwrapped = unbankable) closes A1's
net-effect overreach; §1 cross-reference text is given exact
in B5; A4 skew-under-timeout is `skew=censored`, no ratio
from a killed lane, red stands, downgrade only when both
halves banked with max ≤200 s; A5's closing RESULT line is
now copy-paste exact — verified byte-for-byte against the
spec §4 line with only `isoUsed=1 kerDimUpper=7` inserted
before `delta_paid=0`.

## Required fix (one clause, then apply-ready)

Add to B4's validity paragraph, after the pilot/extended
re-selection sentence:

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

Add the two corresponding rows (G4 invalid, quarter-first-
batch invalid) to the verdict-path table.

## Non-blocking residuals (note, do not hold application)

- B2's "exhaustive" non-bankable list omits crash/OOM,
  EXIT:0-without-RESULT, and not-banked-same-turn; the spec's
  G0 text ("anything else = lane does not exist for coverage")
  still governs bankability, so no coverage hole — only the
  re-lane consequence is by analogy. B2b's "re-lane the same
  half" should read "same piece" for quarter lanes, as the
  verdict table already says.
- Validity requires a non-empty common overlap, not a minimum
  overlap duration; a filler assert-failing early in a G4
  batch weakens contention evidence for the corner lane
  without invalidating it. Lane42 did not require more; the
  15 s window bounds the exposure.
- Later (unmonitored) quarter batches and the mass queue have
  no stated consequence for an extra heavy lane beside them
  beyond bankability-iff-G0 and the quarter >260 s terminal
  rule (fail-closed). Cross-class mass-queue interleaving and
  whether the licence caps total or per-class concurrency are
  undefined in B3/B4, but spec G1 already makes the mass
  queue a separate post-pilot decision; decide it there, not
  here. B3's "every next is defined" overclaims only there.

## Net assessment

Lane42 required, in order: (1) distinct quarter argv — B1 ✓;
(2) bankable-iff-G0 — B2 ✓; (3) deterministic selection —
B3 ✓; (4) quarter/G4 concurrency + G4 verdict — B4 ✓
numbered, inconclusive path for the two new monitored
batches missing; (5) extended validity + heavy-lane
definition — B4 ✓. No B-item moves a count, cap, lane or
ceiling value; caps stay frozen at 300 s, split-not-raise
throughout; the two scheduling deviations (c0>0 exclusive,
R1 before C1/C2) remain untouched and open as flagged. One
clause (above) makes A1–A5 + B1–B5 apply-ready as a set; no
new card and no Jason decision needed.

RESULT swarm117_c19_fixes2_review verdict=not_yet_apply_ready_one_clause B1=quarter_argv_q0to3_closed B2=bankable_iff_G0_closed_extended_amber_red_however_entered B3=canonical_order_closed_cell_lists_verified_corners_held B4=concurrency_numbered_quarter4to2_G4_Lc_launcher_log_heavy_defined_gap_G4_and_first_quarter_inconclusive_reselection_undefined B5=skew_censored_closing_RESULT_byte_exact_xref_exact caps=timeout300_frozen_no_raise executed=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: tracing B4's new monitored batches through the
  invalid outcome — pilot/extended inconclusive paths are
  fully specified, so the G4/quarter omission only shows when
  each batch type is crossed with each outcome (valid/invalid
  × green/amber/red/timeout), the same interaction-checking
  cost lane42 reported.
- Guessed: nothing executed; cell lists, quarter counts and
  the B5 closing line verified by recomputation/diff against
  the spec and split spec. The proposed fix clause chooses
  re-monitor-until-valid (timed-out piece still
  quarter-replaced) over red-stands-on-invalid-batch, to
  avoid quarter-splitting a class on contention the pilot
  never licensed; the quarter-terminal exception is
  fail-closed either way. That choice is explicit for
  pre-launch dispute.
- Rule that would help: lane42's verdict-path-table rule,
  sharpened — the table must include the invalid row for
  every monitored batch type the amendment creates, not only
  the batch types inherited from the previous note. Measure:
  zero monitored batches without an inconclusive row at next
  fixes review.
