# swarm117 lane42 — review of C19 pilot fixes A1–A5

Scope: audit `drafts/swarm117_c19_pilot_fixes.md` (lane34)
amendments A1–A5 against `drafts/swarm117_c19_pilot_spec.md`
(lane16) and `drafts/swarm117_c19_pilot_review.md` (lane28)
only. No execution, no Lean/GHA/git; this note is the only
write. Ceiling throughout: span 5/6, c5+c6=1 missing,
isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0;
cap `timeout 300`/lane frozen, no raise authorised.

## Verdict

**Not quite apply-ready: A5 is clean, A2/A4 are sound modulo
one clarification each, A1/A3 each contain one real
contradiction/ambiguity that must be fixed in the amendment
text before it is pasted into the spec.** All five target the
right holes, all replacement anchors exist in the spec, no
count/cap/ceiling moves, and the two scheduling deviations
(c0>0 exclusive, R1 before C1/C2) are correctly left alone.
The blockers below are wording-level (no re-pricing), so one
short revision pass makes this apply-ready; pasting as-is
would re-introduce judgement at exactly the bank-time points
the amendments exist to eliminate.

## Per-amendment audit

### A1 follow-on timeouts — hole closed, two defects

- Correct: explicit `timeout 300` for G2/G3/G4 lanes,
  unwrapped = unbankable (G0), quarter counts exact
  (2,002×6,752=13,517,504 interior; 2,002×7,776=15,567,552
  endpoint), quarter mode correctly gated on a creating lane
  + header review, quarter timeout terminal, no eighth-split.
- **Blocker: quarter argv is indistinguishable from half
  argv.** Spec §2 crack102 takes `<cell> <half 0|1>`; A1's
  quarter form `<cell> <quarter 0..3>` has identical shape,
  so `crack102.py 15 0` is ambiguous between half0 (4,004
  supports) and quarter0 (2,002) — precisely the silent
  wrong-territory re-run §2's no-default rule exists to
  prevent. Fix: distinct syntax, e.g. `<cell> q<0..3>` or
  `--quarter <0..3>`, with half/quarter mutual exclusion
  asserted.
- **Gap: quarter and G4 concurrency unnumbered.** A2 numbers
  pilot (4) and extended (2), but A1 gives no concurrency for
  quarter lanes (the red class's replacement queue) or for
  the G4 corner lane (alone? beside 3 others?). A G4 lane run
  solo measures solo timing and licenses nothing about the
  8-lane corner sub-class under queue contention — the same
  extrapolation A2 forbids for the pilot. Also G4's own
  verdict rule stays implicit: which corner half is "first"
  (cell order? half0 first?) and whether single-lane
  200/260 s boundaries trigger pause-only vs extended vs
  quarter. Fix: state quarter concurrency (≤4? ≤2?), G4 runs
  as one of 4 concurrent (or explicitly solo-monitored with
  pause-only consequence), deterministic first corner lane,
  G4 boundaries by the single lane's wall time.
- Minor: net-effect claim "every follow-on lane has an
  explicit command" overreaches — the 68-lane mass queue and
  the remaining 7 corner lanes after a green G4 get a
  concurrency licence (A2) but no `timeout 300` command form
  in A1. Either add the mass-queue command line or scope the
  claim to gate-created lanes. The §1 cross-reference text
  is promised but not given.

### A2 concurrency numbered — sound, one enforcement gap

- Correct: 4 = what the pilot measures, green licenses ≤4
  only, >4 needs a new pilot; extended = 2, green licenses
  ≤2 only. Validity rule (i)–(iii) is decidable in principle
  and replaces both judgement phrases in §1/§3 (anchors exist;
  §1 anchor is line-wrapped in the spec, paste by phrase not
  by line). R1/C1/C2 exclusivity is untouched and consistent:
  a Pool(4) lane beside P1–P4 correctly voids the pilot
  under (iii).
- **Gap: recording does not prove validity.** Concurrent
  count sampled at start/midpoint/end cannot establish (iii)
  "no non-pilot heavy lane ran concurrently" between samples,
  and "heavy lane" vs "ordinary light swarm lanes" is
  undefined (a light lane running its own CAS burst is
  contention the pilot never sees). Fix: validity evidence =
  launcher/scheduler log of heavy-lane start/end intervals
  overlapping the pilot window, plus a one-line heavy-lane
  definition (any crack*/Pool/CAS/Lean-check process).
- Clarify: the validity rule is stated for the pilot only;
  say explicitly that (i)–(iii) apply to the extended pair
  with 2 in place of 4, else an extended verdict at
  accidental solo/3-concurrent is again judgement.
- Noted, not a blocker: 60 s start window against
  ~80–160 s lanes permits a pilot where lane 4 starts as
  lane 1 finishes — technically 4-simultaneous, weak
  contention evidence. The number is explicit and disputable
  pre-launch (fixes note owns this); tightening to ~15 s
  would strengthen the licence at no cost. Also pilot
  composition is 2 interior + 2 endpoint, while a green
  class licence permits 4 same-class lanes; count-based
  contention makes this defensible, but it is a small
  extrapolation A2's own rationale should acknowledge.

### A3 persistent amber — defined, one contradiction

- Correct: exactly one extended round, exhaustive outcomes,
  per-class independence, extended judged on slower of two,
  same 200/260 boundaries. This fully closes review hole 3.
- **Blocker: "Extended-pilot lanes are bankable coverage …
  whatever the verdict" contradicts G0.** An extended lane
  that times out (124) or banks wrong `tested` is not
  bankable and does not count toward the 72; its half must
  be replaced by quarters under G3 (spec: timed-out half
  replaced by its two quarters). As written, A3 would let a
  timed-out extended half be counted as covered and never
  re-laned — a coverage hole. Fix: "bankable iff G0;
  a non-bankable extended half is quarter-replaced, never
  counted."
- Gap: "next 2 unbanked half-lanes of that class" has no
  deterministic selection rule — cherry-picking two fast
  cells would bias the extended verdict green. Fix: next two
  in a stated queue order (e.g. ascending cell, half0 then
  half1), recorded before launch. Same fix covers A1's G2
  command placeholders.
- Interaction with A4: a skew-downgraded green enters the
  extended round without ever having an amber timing
  verdict, so an extended amber there is the *first* amber,
  yet A3's outcome table makes it red while A3's definition
  ("second consecutive amber") says it is not persistent.
  Outcome table should govern; fix definition to "extended
  amber = red, however the class entered the extended
  round."

### A4 half-skew consequence — sound

- Correct: skew defined per class (max/min of the two piloted
  halves), >1.5× with max ≤200 s downgrades green to amber
  (one extended round), never upgrades, not re-applied to
  the extended pair, so cost is bounded at one round. Anchor
  sentence exists verbatim in §3. Closes review hole 2.
- Clarify only: skew under a timeout (wall time censored at
  300 s) — state skew is recorded as censored/not-applicable
  and the red stands, so no one computes a ratio from a
  killed lane. The A3-entry interaction above is the only
  other touchpoint.

### A5 ceiling fields — apply-ready as written

- Both anchors verified verbatim in spec §0.3 and §4 item 1;
  replacements add kerDimUpper=7 (header) and
  isoUsed=1 + kerDimUpper=7 (RESULT), GRH whole → GRH=1.
  Banking check (missing field = incomplete banking, coverage
  unquotable until fixed same turn) is the right enforcement
  and matches the crack73-lesson framing of §4.
- Minor: "the spec's own closing RESULT line likewise gains
  … when next edited" is the one non-copy-paste instruction
  in A1–A5; since applying A1–A5 *is* the next edit, just
  include the closing-line replacement text now.

## Net assessment

Holes from lane28: follow-on caps (closed, modulo quarter
argv/concurrency), concurrency unnumbered (closed, modulo
validity evidence), half-skew consequence (closed),
persistent amber (closed, modulo bankability/selection
wording), ceiling fields (closed). No amendment moves a
count, cap, lane, or ceiling value; caps stay frozen at
300 s with split-not-raise throughout. Required before
applying, in order: (1) distinct quarter argv syntax;
(2) A3 bankable-iff-G0 fix; (3) deterministic extended-lane
selection; (4) quarter/G4 concurrency + G4 verdict rule;
(5) extended-pair validity + heavy-lane definition. Items
1–2 are correctness, 3–5 are decidability; none needs a new
card or Jason decision, and none reopens the two scheduling
deviations, which remain open as lane28 flagged them.

RESULT swarm117_c19_fixes_review verdict=not_yet_apply_ready_one_wording_pass A1=timeout300_closed_blocker_quarter_argv_ambiguous_vs_half+quarter_G4_concurrency_unnumbered A2=concurrency4_ext2_sound_gap_validity_evidence+heavy_lane_def A3=persistent_amber_defined_blocker_bankable_whatever_verdict_contradicts_G0+selection_undeterministic A4=skew_downgrade_sound A5=ceiling_fields_apply_ready caps=timeout300_frozen_no_raise executed=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: interaction checking, not the amendments
  themselves — A3's bankability sentence and A4's entry route
  only contradict G0/A3's definition when read against the
  spec's gate text, so each amendment had to be traced
  through every verdict path (green/amber/red/timeout/skew)
  rather than checked in isolation.
- Guessed: nothing executed; quarter counts and class sizes
  (40 interior / 32 endpoint half-lanes) recomputed by hand
  from spec constants. Whether scheduler logs exist to prove
  A2(iii) is not stated in either note — flagged as a fix
  rather than assumed available.
- Rule that would help: amendment notes should include a
  verdict-path table (entry route × outcome → consequence)
  for any gate they touch, so contradictions like
  bankable-whatever-the-verdict surface at writing time.
  Measure: zero cross-amendment contradictions at next
  fixes review.
