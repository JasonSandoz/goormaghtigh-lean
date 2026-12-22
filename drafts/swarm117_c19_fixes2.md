# swarm117 lane50 — exact wording fixes to C19 pilot fixes A1–A5

Second wording pass on `drafts/swarm117_c19_pilot_fixes.md`
(lane34), closing the five blockers/gaps in
`drafts/swarm117_c19_fixes_review.md` (lane42) against
`drafts/swarm117_c19_pilot_spec.md` (lane16): (1) quarter argv
indistinguishable from half argv, (2) A3 bankable-whatever-the-
verdict contradicting G0, (3) extended-lane selection
undeterministic, (4) quarter/G4 concurrency and G4 verdict rule
unnumbered, (5) extended-pair validity and heavy-lane definition
missing. Each B-item below is copy-paste text superseding the
named A-item clause; everything in A1–A5 not named here stands
unchanged. No count, lane, cap, or ceiling moves: `timeout 300`
per lane frozen, no raise authorised, span 5/6, c5+c6=1 missing,
isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0. The two
scheduling deviations (c0>0 exclusive, R1 before C1/C2) remain
untouched. Design only: no execution, no Lean/GHA/git; this note
is the only write.

## B1. Quarter argv — `q<0..3>`, mutually exclusive with half

Supersedes A1's quarter command line and the argv form in A1's
quarter-lane precondition. Insert/replace in spec §3 follow-on
caps paragraph and §2 crack102 argv sentence:

> **Quarter argv (distinct syntax, no ambiguity).** crack102.py
> takes exactly two arguments, `<cell 0..35> <piece>`, where
> `<piece>` is either a half, exactly `0` or `1`, or a quarter,
> exactly `q0`, `q1`, `q2`, or `q3` (lowercase `q`, no space).
> The two forms are mutually exclusive by construction: a bare
> digit is always a half (4,004 supports), a `q`-prefixed digit
> is always a quarter (2,002 supports), and no other second
> argument is accepted — `2`, `3`, `q4`, `Q0`, `--quarter`,
> a missing argument, or a third argument all reject before any
> enumeration. There is no default piece. Exact quarter command:
>
> ```bash
> # G3 quarter lane (red class only); q in 0..3, one lane each
> timeout 300 python3 -u drafts/crack102.py <cell> q<0..3>
> ```
>
> Quarters are `SUPPORTS[2002*q : 2002*(q+1)]`; quarter `q` lies
> inside half `q//2` (q0,q1 ⊂ half0; q2,q3 ⊂ half1), so a
> timed-out half `h` is replaced by exactly quarters `q(2h)` and
> `q(2h+1)` of the same cell. The creating lane asserts before
> RESULT: four quarters pairwise disjoint, union = SUPPORTS,
> 2,002 supports each, each quarter contained in its half, and
> `tested` = 13,517,504 (interior) / 15,567,552 (endpoint). The
> RESULT lane identity echoes the mode verbatim
> (`piece=half0|half1|q0|q1|q2|q3`), so a banked RESULT can never
> be misread as the other granularity. Quarter mode still
> requires a creating lane plus header review per §0.3 before
> any quarter lane launches; running a quarter under half argv
> (`<cell> 0|1`) or inventing a second quarter syntax is
> prohibited.

## B2. Bankable iff G0 — extended lanes included

Supersedes A3's final sentence ("Extended-pilot lanes are
bankable coverage … whatever the verdict") and A3's definition
of persistent amber. Replace with:

> **Bankability is G0, for every lane, whatever the verdict.**
> A lane — pilot, extended-pilot, G4 corner, quarter, or
> mass-queue — is bankable coverage (counts toward the 72
> half-lanes, or toward its quarter replacement, and is never
> re-run) **iff** it satisfies G0: EXIT:0, RESULT present,
> `tested` exactly the lane count, all asserts passed, launched
> under `timeout 300`, RESULT+EXIT banked same turn. A timing
> verdict (green/amber/red) never confers or removes
> bankability: a red-but-bankable lane (EXIT:0, max >260 s)
> counts as covered; a non-bankable lane never counts, however
> fast it looked. Non-bankable outcomes, exhaustive: (a) timeout
> 124 — the half is not covered and is replaced by its two
> quarters `q(2h)`, `q(2h+1)` (B1) under G3, partial progress
> discarded, never counted as a covered half; (b) assert
> failure or wrong `tested` — machinery bug: stop the class,
> diagnose, fix under header review, then re-lane the same half
> wrapped; quarter-splitting a buggy lane to mask the bug is
> prohibited; (c) launched unwrapped or over-cap — unbankable,
> verdict inconclusive, re-lane the same half under
> `timeout 300`. **Extended amber is red however the class
> entered the extended round** — by amber timing verdict or by
> A4 skew downgrade of a green — and there is no second extended
> round in either case.

## B3. Deterministic queue order — every "next" is defined

Supersedes "next 2 unbanked half-lanes" in A1/A3 and supplies
the order for G4, quarter, and mass queues. Insert in spec §3
before the timing gates:

> **Canonical queue order (pre-registered, no cherry-picking).**
> Classes: interior cells {7,8,9,10,13,14,15,16,19,20,21,22,25,
> 26,27,28} (16 cells, 32 half-lanes); endpoint cells
> {0,1,2,3,4,5,6,11,12,17,18,23,24,29,30,31,32,33,34,35}
> (20 cells, 40 half-lanes), of which corners {0,5,30,35}
> (8 half-lanes) form the G4 sub-class. Within a class, lanes
> order by ascending cell, half0 before half1, skipping banked
> lanes; endpoint order lists all non-corner cells first
> (ascending), then corners (ascending) — corners are held out
> of every queue until the G4 verdict (B4) releases them. Every
> selection below is the first lane(s) in this order at verdict
> time, recorded in the lane note **before** launch; substituting
> a later lane for any reason other than it already being banked
> voids the verdict (inconclusive, B4). Concretely, as banked
> state stands after P1–P4: interior extended pair = cell7
> half0, cell7 half1; endpoint extended pair = cell1 half0,
> cell1 half1 (cell0 is corner-held); first G4 corner lane =
> cell0 half0. Quarter queue: same cell order, `q0,q1,q2,q3`
> within a cell, skipping quarters of banked halves (never
> re-laned) and inserting a timed-out half's two quarters at
> that half's queue position. Mass queue: same order at the
> licensed concurrency (B4), corners immediately after the G4
> batch once released, then remaining non-corner lanes.

## B4. Concurrency — quarter, G4, extended validity, evidence

Supersedes A2's recording/validity sentences and adds the
missing numbers. A2's licences stand (pilot 4, extended 2, green
licenses ≤ the piloted number only); the 60 s start window is
tightened to 15 s throughout, per lane42's note. Replace/insert:

> **Heavy lane, defined.** A heavy lane is any concurrently
> running process that enumerates territory or checks proofs:
> any `crack*.py` invocation, any Pool(4) parent (R1/C1/C2 and
> their splits), any PARI/Sage/gp CAS job, any Lean check/build,
> and anything launched under a `timeout 300` wrapper. Text
> editing, reading, and grepping are light and do not count. If
> classification is in doubt, the lane is heavy.
>
> **Validity evidence.** Sampled concurrent counts do not prove
> validity and are retained only as a cross-check. Validity
> evidence is the launcher log: one record per heavy lane with
> lane identity, exact argv, start and end wall timestamps, and
> exit code, covering the whole monitored window. A monitored
> batch (pilot, extended pair, G4 batch, first quarter batch)
> is **valid** iff the log shows (i) exactly the prescribed
> number of heavy lanes in the batch, all started within 15 s
> of the first start, with a non-empty common overlap interval;
> (ii) no non-batch heavy lane whose [start,end] interval
> overlaps [first batch start, last batch end]; (iii) every
> batch lane launched under `timeout 300`. Otherwise the
> batch's timing verdict is **inconclusive**: bankable lanes in
> it still count as coverage (B2) and are never re-run, but no
> licence issues from it, and the re-pilot/re-extended selection
> is the next lane(s) in canonical order (B3) — pilot
> re-selection is the next 2 interior + next 2 endpoint
> non-corner half-lanes at 4 concurrent; extended re-selection
> is the next 2 half-lanes of that class at 2 concurrent. A
> missing or incomplete launcher log is inconclusive, never
> assumed valid. The pilot's 2-interior + 2-endpoint composition
> licensing 4 same-class lanes rests on the pre-registered
> assumption that contention is count-based, not class-based;
> that assumption is stated here so it is disputed pre-launch
> or not at all.
>
> **Extended pair.** Exactly 2 concurrent, 15 s start window,
> launcher-log validity as above with 2 in place of 4. An
> extended verdict at accidental solo or 3-concurrent is
> inconclusive by the same rule, not judgement.
>
> **Quarter queue.** Exactly 4 concurrent quarter lanes (final
> partial batch excepted), no other heavy lane beside them.
> The first quarter batch is monitored (15 s window, launcher
> log): max ≤200 s ⇒ quarter queue continues at ≤4 concurrent;
> max in (200,260] s ⇒ remaining quarters run at ≤2 concurrent,
> no further pilot; any quarter >260 s or timeout 124, in the
> first or any later batch ⇒ terminal for the class: stop,
> diagnose, re-price — no eighth-split, no cap raise, without a
> new card. A later-batch quarter in (200,260] s likewise drops
> the remainder to ≤2 concurrent. Quarter lanes are bankable
> iff G0 (B2); a banked quarter is never re-run.
>
> **G4 corner batch.** Let Lc be the endpoint licence (4 from a
> green pilot, 2 from a green extended round). G4 runs as one
> of exactly Lc concurrent heavy lanes: the first corner lane
> (cell0 half0, B3) plus the next Lc−1 unbanked endpoint
> non-corner half-lanes in canonical order, 15 s start window,
> launcher-log validity as above. Verdict is by the corner
> lane's wall time alone: ≤200 s ⇒ corner sub-class green,
> remaining 7 corner half-lanes queue as halves at ≤Lc
> concurrent (B3 position); (200,260] s ⇒ corner amber: pause
> corners only (non-corner queue unaffected), run exactly one
> corner extended lane — next corner lane (cell0 half1) plus
> one next non-corner endpoint filler, exactly 2 concurrent —
> corner ≤200 s licenses corners at ≤2 concurrent within the
> Lc total, corner >200 s quarter-splits all unbanked corner
> half-lanes; >260 s or timeout 124 ⇒ corner red immediately:
> quarter-split all unbanked corner half-lanes, the G4 half
> itself counting iff bankable (B2) and quarter-replaced iff
> it timed out. No second corner extended lane.
>
> **Mass queue command form** (closing A1's net-effect gap):
> every mass-queue and remaining-corner lane runs as
> `timeout 300 python3 -u drafts/crack102.py <cell> <half>`,
> in canonical order (B3), in batches of exactly the licensed
> concurrency (final partial batch excepted), launcher-logged;
> an unwrapped mass-queue lane is unbankable (B2c).

## B5. Minor clarifications (A4 censored skew, A5 closing line, §1 xref)

- A4 insert after "recorded in both lane notes": "If either
  piloted half timed out, its wall time is censored at 300 s:
  skew is recorded as `skew=censored`, no ratio is computed from
  a killed lane, and the red verdict stands; skew downgrade
  applies only when both halves banked with max ≤200 s."
- A5 item 2, replace the "when next edited" clause with the
  exact closing-line replacement for spec §4's RESULT line:
  `RESULT swarm117_c19_pilot_spec spec_only=1 executed=0 lanes=7 pilot4=cell15halves:27035008x2+cell23halves:31135104x2_box2110524416_deferred68:1994184192 c0pos2=c0eqpos1:104607360+c0eqpos2:105431040 crack73_rerun1=104607360_exclusive_unedited caps=timeout300_each_frozen_no_raise schedule=pilot_parallel_contention_then_R1_C1_C2_sequential_exclusive acceptance=bankable_iff_EXIT0+tested_exact+RESULT_banked_same_turn raising_iff_c5plusc6_eq1 kill_iff_raising_hits0_piece_only gates=G0_G1le200_G2_200_260_G3gt260_quarter_G4corner split_fallback=timeout124_only_pos3218_3217 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0`
  (only change: `isoUsed=1 kerDimUpper=7` inserted before
  `delta_paid=0`).
- §1 cross-reference promised by A1, exact text to append to
  spec §1 "Exact commands": "Follow-on lanes created by gates
  G2–G4, quarter lanes, the G4 corner batch, and mass-queue
  lanes take their exact command forms, queue order, and
  concurrency from §3 (follow-on caps, canonical queue order,
  concurrency/validity); no follow-on lane launches from §1
  alone."

## Verdict-path table (entry route × outcome → consequence)

| batch | entry | outcome | consequence |
|---|---|---|---|
| pilot P1–P4 | launch | invalid log/window/extra heavy | inconclusive; coverage counts iff G0; re-pilot next 2+2 (B3/B4) |
| pilot, per class | valid | max ≤200, skew ≤1.5 | green, mass queue ≤4 |
| pilot, per class | valid | max ≤200, skew >1.5 | downgraded amber → one extended round |
| pilot, per class | valid | max (200,260] | amber → one extended round at 2 |
| pilot, per class | valid | max >260 or timeout | red → quarter class; timed-out half → its 2 quarters |
| extended pair | amber or skew | max ≤200 | green at ≤2 only |
| extended pair | amber or skew | max (200,260] | red (however entered) → quarter class |
| extended pair | amber or skew | max >260 or timeout | red → quarter class; non-bankable half never counted |
| extended pair | any | invalid concurrency/log | inconclusive; next pair in order, still one valid round owed |
| G4 corner | endpoint green Lc | corner ≤200 | corners green at ≤Lc |
| G4 corner | endpoint green Lc | corner (200,260] | pause corners; one corner extended lane at 2 |
| G4 corner | endpoint green Lc | corner >260/timeout | corners red → quarter unbanked corners |
| quarter batch | red class | max ≤200 | continue quarters ≤4 |
| quarter batch | red class | max (200,260] | remainder ≤2 |
| quarter lane | red class | >260 or timeout | terminal: stop, diagnose, re-price; no eighth-split |
| any lane | any | assert fail / wrong tested | machinery bug: stop class, fix, re-lane same piece |
| any lane | any | unwrapped/over-cap | unbankable, inconclusive, re-lane same piece wrapped |

## Net effect

With B1–B5 pasted over A1–A5, every lane42 blocker is closed in
wording: quarter argv `q<0..3>` cannot be confused with half
argv; bankability is G0 for extended lanes exactly as for pilot
lanes, so no timed-out half can be counted covered; every
"next" selection is the canonical queue order recorded
pre-launch, corners held out until G4; quarter (4, dropping to
2), G4 (Lc batch, corner-lane verdict, one corner extended
lane), extended (2), and mass-queue concurrency are all
numbered with launcher-log validity evidence and a heavy-lane
definition; extended amber is red however entered. Nothing here
raises a cap, adds a lane to the original seven, reopens the two
scheduling deviations, or moves span/delta/closes/GRH. A1–A5 +
B1–B5 are apply-ready as a set.

RESULT swarm117_c19_fixes2 fixes=B1_quarter_argv_q0to3_mutually_exclusive_vs_half,B2_bankable_iff_G0_extended_included_timedout_half_quarter_replaced_never_counted,B3_canonical_queue_order_asc_cell_half0first_corners_held_for_G4,B4_concurrency_quarter4to2_G4_Lc_batch_corner_verdict_extended2_launcher_log_validity_heavy_lane_defined_start_window_15s,B5_skew_censored_on_timeout+A5_closing_RESULT_exact+section1_xref_exact verdict_table=included caps=timeout300_frozen_no_raise executed=0 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: queue-order interactions, not the individual
  fixes — naive ascending order puts corner cell0 first in the
  endpoint extended pair, confounding the class verdict with
  the G4 sub-class, so B3 had to hold corners out of every
  queue until G4 and B4 had to price the G4 batch at the
  endpoint licence Lc (which differs by entry route: 4 vs 2).
- Guessed: three judgement calls made explicit for pre-launch
  dispute — 15 s start window (tightening A2's 60 s per
  lane42), quarter queue at 4 dropping to 2 on a (200,260]
  batch rather than pausing outright, and one corner extended
  lane on G4 amber rather than immediate corner quarter-split.
  Interior/endpoint cell lists derived from the spec's
  20-endpoint/16-interior partition and corner set, not copied
  from a source list.
- Rule that would help: lane42's rule, adopted here — amendment
  notes touching a gate include a verdict-path table (entry
  route × outcome → consequence). It surfaced the corner-in-
  extended-pair and inconclusive-re-selection cases at writing
  time. Measure: zero cross-amendment contradictions and zero
  undefined "next" selections at next fixes review.
