# swarm117 lane34 — exact amendments to C19 pilot spec gate holes

Amendments to `drafts/swarm117_c19_pilot_spec.md` (lane16) closing
the holes in `drafts/swarm117_c19_pilot_review.md` (lane28):
follow-on timeouts implicit, intended concurrency unnumbered,
"persistent amber" undefined, half-skew without consequence,
ceiling fields missing from header/RESULT templates. Each
amendment below is copy-paste replacement/insertion text keyed to
a spec section; applying them changes no count, no lane, no cap
(300 s/lane frozen, no raise authorised), and no ceiling
(span 5/6, c5+c6=1 missing, isoUsed=1, kerDimUpper=7, GRH=1,
delta_paid=0, closes=0). Design only: no execution, no
Lean/GHA/git; this note is the only write. The review's two
flagged deviations (c0>0 exclusive vs split-under-contention,
R1 before C1/C2) are scheduling decisions, not gate holes, and
are **not** amended here.

## A1. Follow-on lane timeouts — explicit 300 s, exact commands

Insert in spec §3, immediately after the pilot timing gates
paragraph (and cross-reference from §1 "Exact commands"):

> **Follow-on lane caps (no implicit inheritance).** Every lane
> created by gates G2–G4 runs under an explicit `timeout 300`
> wrapper, exactly as P1–P4/R1/C1/C2 do. No gate-created lane
> may run unwrapped or under a larger default; a follow-on lane
> launched without the wrapper is unbankable regardless of
> EXIT/RESULT (G0 failure). Exact command forms:
>
> ```bash
> # G2 extended pilot (amber class): next 2 unbanked half-lanes
> # of that class, launched together (see A2/A3 for concurrency)
> timeout 300 python3 -u drafts/crack102.py <cell> <half>
> timeout 300 python3 -u drafts/crack102.py <cell> <half>
> # G3 quarter lanes (red class only): 4 quarters replace the
> # class's half-lanes; banked halves never re-laned
> timeout 300 python3 -u drafts/crack102.py <cell> <quarter 0..3>
> # G4 corner lane: first both-|3| corner half-lane after a
> # green endpoint pilot, cell in {0,5,30,35}
> timeout 300 python3 -u drafts/crack102.py <0|5|30|35> <half>
> ```
>
> Quarter-lane precondition: crack102.py as specified in §2
> takes `<cell> <half>` only, so a G3 verdict does not by itself
> make quarter lanes dispatchable. Before any quarter lane
> launches, a creating lane must add a `<cell> <quarter 0..3>`
> mode (quarters = SUPPORTS[2002*q : 2002*(q+1)], 2,002 supports
> each; tested asserted = 13,517,504 interior / 15,567,552
> endpoint before RESULT; halves/quarters disjointness and
> union asserts extended accordingly), with header review per
> §0.3. Running a quarter under the half argv, or splitting by
> ad-hoc argv values, is prohibited. A quarter lane timing out
> (124) or exceeding 260 s is terminal for the class per §3:
> stop, diagnose, re-price — no eighth-split, no cap raise,
> without a new card. The R1/C1/C2 timeout-split halves already
> carry explicit `timeout 300` in §3 and are unchanged.

## A2. Intended concurrency — numbered: 4 pilot / 2 extended

Replace in spec §1 scheduling rationale the phrase "under the
concurrency intended for the 68-lane mass queue" and in §3 the
closing sentence "if pilot contention was clearly below the
intended queue pattern, verdict is inconclusive…" with:

> **Intended concurrency (pre-registered number).** The mass
> queue concurrency this pilot licenses is **exactly 4
> concurrent crack102 half-lanes** and no other heavy lane
> (no Pool(4) piece, no other CAS/Lean heavy job) running
> beside them; ordinary light swarm lanes do not count.
> P1–P4 therefore launch together, all four started within
> 60 s of the first start. Each P-lane records: start/end
> wall timestamps, its own wall seconds, and the concurrent
> heavy-lane count sampled at its start, midpoint, and end.
> **Validity rule (decidable at bank time, no judgement):**
> the pilot verdict for a class is *inconclusive, re-pilot*
> iff any of (i) fewer than 4 P-lanes were ever simultaneously
> running, (ii) any P-lane's start lagged the first start by
> >60 s, or (iii) a non-pilot heavy lane ran concurrently
> with any P-lane. Otherwise the G1/G2/G3 verdict stands as
> measured. A green verdict licenses the 68-lane mass queue
> at **≤4 concurrent half-lanes only**; running the mass
> queue at >4 concurrent requires a new pilot at that number
> first — green at 4 licenses nothing above 4. G2 extended
> pilot runs at **exactly 2 concurrent** half-lanes (the
> amber pair launched together, same 60 s start window, same
> recording), and a green extended verdict licenses that
> class at ≤2 concurrent only.

Rationale for the number, for the record: 4 is the largest
concurrency the 4-lane pilot can actually measure; licensing
more than was piloted would be extrapolation, which is what
the inconclusive clause existed to prevent.

## A3. Amber / persistent amber — defined, one extended round

Replace in spec §3 the G2 sentence "G2 amber 200 s < max
≤260 s: no mass-queue; reduce concurrency, next 2 lanes of
the class as extended pilot, same gates; persistent amber =
red." with:

> G2 amber 200 s < max ≤260 s (max over the class's two
> piloted halves): no mass-queue for that class; exactly one
> extended-pilot round — the next 2 unbanked half-lanes of
> that class, run at exactly 2 concurrent (A2), explicit
> `timeout 300` each (A1), judged by the same 200/260 s
> boundaries on the slower of the two. Outcomes, exhaustive:
> extended max ≤200 s ⇒ class green **at ≤2 concurrent
> only**; extended max in (200, 260] s ⇒ **persistent amber,
> defined as this second consecutive amber verdict for the
> class, and it is red**: quarter-split that class only per
> G3, no second extended round, no third pair; extended max
> >260 s or any extended timeout (124) ⇒ red immediately,
> quarter-split per G3. Amber is per class: an amber interior
> class does not block a green endpoint class, and vice
> versa. Extended-pilot lanes are bankable coverage (they
> count toward the 72 and are never re-run), whatever the
> verdict.

## A4. Half-skew >1.5× — consequence: green downgrades to amber

Replace in spec §3 the sentence "Half-skew ratio >1.5×
recorded even if green." with:

> Half-skew, per class, is max/min wall seconds over the
> class's two piloted halves, recorded in both lane notes.
> Skew >1.5× with max ≤200 s **downgrades that class's green
> to amber**: the class goes through the single G2 extended
> round (A3) before any mass-queue licence, because a green
> max carried by one fast half does not show the slow half's
> territory is typical. Skew ≤1.5× leaves the verdict as
> measured. Skew never upgrades a verdict (amber/red stand
> regardless of skew), and skew is not re-applied to the
> extended pair — the extended verdict is by max alone (A3),
> so skew can cost a class at most one extended round.

## A5. Ceiling fields — kerDimUpper=7 and isoUsed=1 everywhere

Two insertions, no other wording changed:

1. Spec §0.3 header ceiling list: replace "(span 5/6, c5+c6=1
   missing, isoUsed=1, delta_paid=0, closes=0, GRH whole)"
   with "(span 5/6, c5+c6=1 missing, isoUsed=1,
   kerDimUpper=7, delta_paid=0, closes=0, GRH=1)".
2. Spec §4 item 1 RESULT field list: replace "t19_span
   5/6->X/6, delta_paid=0, closes=0, grh=1" with "t19_span
   5/6->X/6, isoUsed=1, kerDimUpper=7, delta_paid=0,
   closes=0, grh=1". The spec's own closing RESULT line
   likewise gains `isoUsed=1 kerDimUpper=7` before
   `delta_paid=0` when next edited.

Banking check, added to §4 item 4: a header or RESULT missing
either `isoUsed=1` or `kerDimUpper=7` is incomplete banking
(same status as a missing RESULT): fix in the same turn,
before the swarm closes; the lane's coverage claim is not
quotable until both fields are present. Neither field may be
dropped on the grounds that the lane "did not touch" the
isomorphism or kernel bound — they are ceiling state, carried
verbatim until a discharge lane moves them.

## Net effect

After A1–A5 every gate verdict is decidable from banked
numbers alone: concurrency is a recorded count against the
number 4 (2 for extended), amber terminates after exactly one
extended round, skew has exactly one consequence, every
follow-on lane has an explicit `timeout 300` command form,
and every header/RESULT carries the full ceiling. Nothing
here raises a cap, adds a lane to the original seven, or
moves span/delta/closes/GRH.

RESULT swarm117_c19_pilot_fixes amendments=A1_followon_timeout300_explicit_extended+quarter+G4corner,A2_concurrency_numbered_pilot4_extended2_inconclusive_decidable,A3_persistent_amber=second_consecutive_amber_eq_red_one_extended_round,A4_halfskew_gt1.5_green_downgrades_to_amber,A5_ceiling_fields_isoUsed1+kerDimUpper7_header_and_RESULT caps=timeout300_frozen_no_raise executed=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the concurrency number is a design choice the
  source notes never made, so A2 had to pick and justify one
  (4 = what the pilot can measure; >4 needs a new pilot)
  rather than transcribe it — if the swarm actually intends
  to mass-queue wider than 4, A2's number, not just its
  wording, must be re-decided before dispatch.
- Guessed: 60 s start window and "light lanes don't count"
  as the contention-validity boundary; both are judgement
  calls made explicit so they can be disputed pre-launch
  instead of at bank time. Quarter argv form in A1 is a
  proposed interface, not existing crack102 behaviour.
- Rule that would help: dispatch specs should state, per
  gate, the numeric threshold, the exact follow-on command
  including timeout wrapper, and the terminal outcome — a
  gate missing any of the three is not dispatch-ready.
  Measure: zero gate holes of these three kinds at next
  spec review.
