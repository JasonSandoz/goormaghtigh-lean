# swarm116 C19 deg17 w7 |3| — 4-lane pilot plan (design only)

Companion to `drafts/swarm116_c19_deg17_split_spec.md`. NO script
created or executed for this note; no git/Lean/GHA. Purpose: fix,
before any lane runs, (a) which 4 of the 72 lanes pilot, (b) the
timing gates that license mass-queuing the other 68 as half-lanes,
and (c) the quarter-split fallback criteria — so the pilot verdict
is pre-registered, not fitted to whatever times come back. C19
ceiling unchanged by anything here: span 5/6, missing c5+c6=1,
isoUsed=1, delta_paid=0, closes=0, GRH whole. A raising hit still
owes iso + saturation + Coleman + delta_class; hits=0 kills that
(cell, half) lane only.

## Pilot selection (4 lanes)

VALS = (-3,-2,-1,1,2,3), cell = 6*i + j for (c0, c_top),
lane = 2*cell + half (per spec).

| pilot | cell | (c0, c_top) | class | half | lane | tested (exact) |
|---|---|---|---|---|---|---|
| P1 | 15 | (-1, +1) | interior | 0 | 30 | 27,035,008 |
| P2 | 15 | (-1, +1) | interior | 1 | 31 | 27,035,008 |
| P3 | 23 | (+1, +3) | endpoint-\|3\| | 0 | 46 | 31,135,104 |
| P4 | 23 | (+1, +3) | endpoint-\|3\| | 1 | 47 | 31,135,104 |

Rationale:

- **Both halves of each class** (spec requirement): lane counts are
  identical across halves, but lex halves are position-skewed
  (half0 supports cluster on low positions), so screen survival —
  hence runtime — may differ. Piloting one half only would leave
  the skew unmeasured, which is the main timing unknown.
- **Interior cell 15 (-1,+1)**: smallest |c0| and |c_top| in the
  interior class. Small endpoint coefficients are the plausible
  worst case for screen survival (least norm/root-screen pruning
  pressure from the endpoints), so if any interior cell is slow,
  this is a good candidate to be it. Conservative choice: a green
  gate here is evidence for the class, not just for an easy cell.
- **Endpoint cell 23 (+1,+3)**: exactly one |3| endpoint (c_top),
  small |c0|. Exactly-one-|3| cells are 16 of the 20 endpoint
  cells (both-|3| corner cells 0, 5, 30, 35 are the other 4), so
  this pilots the majority sub-class, again with the small-|c0|
  conservatism. Known limitation, stated plainly: the 4 both-|3|
  corner cells are not directly piloted. Their per-lane count is
  identical (31,135,104) and both endpoints at |3| should prune
  at least as hard, but that is an assumption — see gate G4 below
  for the cheap insurance.
- Cells 15 and 23 are mid-table, not cell 0: avoids any temptation
  to read the pilot as "the first lanes" and keeps pilot lanes
  bankable as ordinary coverage (they are 4 of the 72, not
  throwaway runs — a completed pilot lane is never re-run).

## Run conditions (so times mean something)

- Invocation per spec: `timeout 300 python3 -u drafts/crack<NN>.py
  <cell> <half>`, one lane per invocation, cap frozen at 300s.
- Run the 4 pilots **under representative swarm contention**, not
  on an idle machine: launch them in the same concurrency pattern
  intended for the mass queue (e.g. all 4 alongside the usual
  swarm load), and record in each lane note: wall seconds, number
  of concurrent heavy lanes, and machine load if available. An
  idle-machine pilot that greens at 150s licenses nothing about a
  contended queue. If contention during the pilot is clearly
  below the intended queue pattern, the gates below apply to the
  observed times **plus** a stated contention allowance, or the
  verdict is "inconclusive, re-pilot the remaining lanes of the
  class at full contention" — never silently green.
- Record per lane, verbatim: RESULT line, EXIT, wall time, tested
  count. Timing is only interpretable if tested equals the exact
  lane count above and all spec asserts passed.

## Timing gates (pre-registered)

Nominal expectation from spec: ~80–160s per half-lane. Cap 300s.
Gates apply **per class**, using the slower of the class's two
pilot halves (max, not mean — the queue must survive its slowest
lane shape, and half-skew is exactly what is being measured).

- **G0 (validity, before any timing read):** EXIT 0, RESULT
  present, tested == exact lane count, asserts passed. Any
  failure ⇒ lane not banked, no kill claim, no timing inference
  for that class; fix cause first. A timeout (EXIT 124 / no
  RESULT) is a G0 failure *and* an automatic red gate (below)
  for that class — partial tested counts are not coverage.
- **G1 green (max pilot half ≤ 200s):** class licensed for
  mass-queue as half-lanes at the piloted concurrency. 200s
  leaves ≥100s (≥1.5x headroom) under the frozen cap for
  cell-to-cell variance within the class and contention spikes.
- **G2 amber (200s < max ≤ 260s):** do not mass-queue yet.
  Options, in order: (i) reduce queue concurrency for that class
  and re-check with the next 2 lanes of the class as extended
  pilot (bankable lanes, same gates); (ii) if amber persists at
  reduced concurrency, treat as red. Amber is not green with
  optimism — at 260s a 15% contention spike times out a lane.
- **G3 red (max > 260s, or any pilot timeout):** quarter-split
  that class (below). Do not raise the 300s cap; do not re-run
  the same half-lane hoping for a faster machine.
- **Half-skew check (independent of G1–G3):** if the two halves
  of a class differ by ratio > 1.5x, record the skew direction
  and size in the coverage note even if green — it predicts
  which half's lanes to schedule first / pair against light work,
  and it is the evidence base if a later lane times out. Skew
  alone (both halves green) does not trigger quarter-split, and
  does not license interleaving/striding supports (spec: lex
  halves stand unless pilot shows imbalance that threatens the
  cap, i.e. skew pushing a half into amber/red — then G2/G3
  already govern).
- **G4 corner-cell insurance (endpoint class):** the first
  both-|3| corner lane queued after a green endpoint pilot
  (cell 0/5/30/35, either half) runs as a monitored lane: if it
  lands amber/red by the same thresholds, pause endpoint queue
  and apply G2/G3 to the corner sub-class only (8 lanes), not
  retroactively to banked endpoint lanes. This bounds the
  unpiloted-sub-class risk to one lane.

## Quarter-split fallback criteria

Trigger: G3 red for a class, or G2 amber unresolved after one
extended-pilot round at reduced concurrency, or G4 red for the
corner sub-class. Trigger is per class (or per corner sub-class);
a red interior class does not quarter the endpoint class.

Mechanics (per spec, counts exact):

- Supports quartered in the same lex order: quarters of 2,002
  supports each (8,008 / 4), quarter q = lex indices
  2002q .. 2002q+2001. Lane id extends to (cell, quarter),
  quarter in {0,1,2,3}; halves are quarters {0,1} and {2,3}, so
  banked pilot/queue lanes remain valid coverage and are never
  re-run — only unbanked (cell, half) territory is re-laned as
  its two quarters.
- Per-lane counts halve: endpoint 15,567,552; interior
  13,517,504. Expected time ~40–80s nominal, comfortably inside
  cap even under contention.
- Lane totals if triggered before mass queue: interior only
  ⇒ 64 + 40 = 104 lanes; endpoint only ⇒ 80 + 32 = 112 lanes;
  both classes ⇒ 144 lanes. (Spec's "144 total" is the both-red
  case.) Corner-sub-class only ⇒ 8 corner half-lanes become 16
  quarter-lanes, total 80.
- Quarter lanes inherit every spec requirement unchanged:
  asserts (quarter boundaries printed/asserted, disjointness,
  partition sum 2,110,524,416), RESULT fields with quarter in
  place of half, kill criterion per (cell, quarter), one note
  per lane, coverage claimed only by explicit enumeration of
  (cell, half/quarter) pairs — never by glob.
- A timed-out pilot half-lane is replaced by its two quarters;
  its partial progress is discarded for coverage purposes (the
  quarters re-test the whole half). No other lane is affected.
- Quarter-split is terminal for this territory: if a quarter
  lane still threatens 300s, that is a machinery/screen problem,
  not a splitting problem — stop and diagnose rather than
  eighth-splitting by reflex.

## After the pilot

- Green both classes: queue remaining 68 lanes (interior first
  to bank coverage fast, or interleave classes per spec — either
  is sound; lanes disjoint/exhaustive). Estimated queue cost at
  pilot-observed max times: 32 interior + 40 endpoint lane-runs;
  state the estimate from observed pilot times in the queue note,
  not from the 80–160s extrapolation.
- Any raising hit in a pilot lane: pause mass queue for that
  class until the hit is verified (own exact division u|v^2-f_19,
  coords, ramified class) — a raising hit changes what the
  remaining lanes are for. Non-raising hits / hits=0: proceed;
  kill claim is per-lane only.
- Coverage note only after all lanes (72, or 104/112/144 if
  quartered) enumerated by (cell, half/quarter) pair with RESULT
  + EXIT quoted; deferred count goes to 0 only then.

Friction footer: traps are (1) piloting on an idle machine and
reading green gates that contention would break — run conditions
above are part of the gate, not bookkeeping; (2) averaging the
two halves instead of gating on the max, which hides exactly the
lex-skew the pilot exists to measure; (3) treating cell 23 as
piloting the both-|3| corners — it does not, hence G4; (4)
re-running a completed pilot lane as part of the mass queue
(double-counts coverage, wastes a slot) — pilot lanes are 4 of
the 72 and banked; (5) quarter-splitting both classes when only
one went red, or re-laning already-banked halves into quarters —
fallback is per class and only over unbanked territory; (6)
reading a pilot timeout as a kill or as partial coverage — it is
neither, the lane simply does not exist until its quarters land.
No execution performed per brief; all times are gates against
future measurements, not measurements.
