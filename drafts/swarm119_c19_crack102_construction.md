# swarm119 lane7 — C19 crack102 construction checklist

Sources: `drafts/swarm118_c19_next.md` (deg17 pilot blocked:
`crack102.py` absent, fixes3 apply-ready not applied),
`drafts/swarm117_c19_pilot_spec.md` (lane16),
`drafts/swarm117_c19_pilot_fixes.md` (A1–A5),
`drafts/swarm117_c19_fixes2.md` (B1–B5, supersedes A where
named), `drafts/swarm117_c19_fixes3.md` + `_review.md`
(C1/C2, apply-ready as A1–A5+B1–B5+C1/C2). Verified this
lane: `drafts/crack102.py` does not exist; highest crack
script on disk is crack101. Ceilings whole throughout:
span 5/6, missing c5+c6=1, isoUsed=1, kerDimUpper=7,
GRH=1, delta_paid=0, closes=0. Cap `timeout 300`/lane
frozen, no raise. **This note is the only write: no script
created, no CAS run, no Lean/GHA/git.** It is the checklist
the creating lane executes; construction ≠ coverage,
nothing is killed by writing the script.

## 0. Preconditions (before any file is written)

- [ ] Re-grep `drafts/` (*.md/*.py/*.log/*.json) keyed by
  (deg17, w7, |3|, cell, piece) **and exact count**
  (27,035,008 / 31,135,104 halves; 13,517,504 /
  15,567,552 quarters), spelling variants included, not by
  crack label. Banked RESULT+EXIT for the exact piece ⇒
  that lane does not launch. `deferred_*` in a sibling
  header is never evidence of liveness.
- [ ] Number claim: re-run `ls drafts/crack*.py` at claim
  time. crack102 provisional for deg17 pilot (crack103/104
  reserved (16,8) c0=+1/+2). If taken by a parallel lane,
  take next free number, record substitution in lane note
  and header; all commands below renumber accordingly.
- [ ] Creating lane does **not** run the script (spec §2).
  Run lanes are separate, after §5 review gate passes.

## 1. Script construction — exact deltas from crack97.py

Copy `drafts/crack97.py`; crack33/75 machinery imported
unedited; screens/scoring unchanged (simple-bad-root
primes 5..101 support-only, norm-QR 101..149, exact
Norm+square, separability, `crack19.reconstruct_v_exact`,
own exact division u|v²−f₁₉ per hit, scoring vs base
D0+orbit+D14+crack20, base rank 5, all base c5+c6=0).
Light only (numpy+exact; PARI only inside
`reconstruct_v_exact` on passers). No Magma. Exactly
these changes, no others, no prime re-ordering, no
"optimisation" in the creating lane:

- [ ] `M, W = 17, 7` (was 16,7).
- [ ] `SUPPORTS = combinations(range(1,17),6)`, assert
  len = 8,008. `HALVES = [SUPPORTS[:4004], SUPPORTS[4004:]]`;
  quarters `SUPPORTS[2002*q:2002*(q+1)]` (B1, built now so
  one header review covers both granularities; quarter
  lanes still gated by G3 red + §4 monitored first batch —
  code existing does not make them dispatchable, A1).
- [ ] Argv (B1, supersedes spec §2 half-only form and A1's
  quarter form): exactly two arguments `<cell 0..35>
  <piece>`, piece exactly `0`|`1` (half, 4,004 supports)
  or `q0`|`q1`|`q2`|`q3` (quarter, 2,002 supports,
  lowercase q, no space), mutually exclusive by syntax.
  No default (crack97's default-cell-0 removed — silent
  re-run of a banked lane is the failure prevented).
  Reject before any enumeration: missing/extra argument,
  cell out of 0..35, piece `2`,`3`,`q4`,`Q0`,`--quarter`,
  anything else.
- [ ] Iterate only the selected piece's supports.
  Quarter q ⊂ half q//2; timed-out half h is replaced by
  exactly q(2h), q(2h+1) of same cell (B1/B2a).
- [ ] Asserts, all before RESULT: halves disjoint, union =
  SUPPORTS, 4,004 each; quarters pairwise disjoint,
  union = SUPPORTS, 2,002 each, each contained in its
  half; boundary supports (last of half0 / first of
  half1; quarter boundaries likewise) printed and asserted
  against lex list; partition sum
  20×62,270,208 + 16×54,070,016 = 2,110,524,416;
  empirical assignment-matrix counts for all 36 cells;
  filtered rows/support **derived from executed cell**
  (7,776 endpoint / 6,752 interior), not copied from
  crack97's hardcoded 7,776/38,918,880; |3| presence and
  (c0,c_top) match on filtered rows.
- [ ] `tested` asserted == lane count before RESULT:
  half interior 27,035,008, half endpoint 31,135,104,
  quarter interior 13,517,504, quarter endpoint
  15,567,552. Wrong tested = machinery bug (B2b), never
  a kill.
- [ ] Self-tests as crack97: sparse vs brute random
  in-piece; known C19 hits survive root+norm screens.
- [ ] Per hit print u, v, kernel_coords, c5+c6, new_span,
  ramified classification (ramified_square /
  ramified_other); exact division + separability asserted
  per hit. Raising iff c5+c6=1 (indices 4,5 — unique
  annihilator complement); `raising_hits` counts exactly
  those. Kill flag = 1 iff raising_hits=0, piece only.

### Header (docstring, written before review, §0.3 + A5)

- [ ] Territory, disjointness, exact count/partition,
  kill criterion, ceiling verbatim: `(span 5/6, c5+c6=1
  missing, isoUsed=1, kerDimUpper=7, delta_paid=0,
  closes=0, GRH=1)` (A5.1 form).
- [ ] `RESULT/EXIT: PENDING — lane not quotable until
  banked`. Never "see runtime output" (crack73 lesson).
- [ ] Pilot lanes named: P1 `15 0`, P2 `15 1` (cell15
  (−1,+1) interior, 27,035,008 ea.), P3 `23 0`, P4 `23 1`
  (cell23 (+1,+3) endpoint-|3|, 31,135,104 ea.); pilot
  total 116,340,224 of 2,110,524,416 box, deferred 68
  half-lanes / 1,994,184,192. Deferred ≠ killed, stated
  accurately at write time.

### RESULT line template (A5.2 + B1 echo + spec §4)

```
RESULT crack102 c19_deg17_w7_abs3 cell=<n> piece=half0|half1|q0|q1|q2|q3 c0=<a> c_top=<b> tested=<exact> hits=<n> raising_hits=<n> root_survivors=<n> norm_survivors=<n> exact_norm_pass=<n> deferred=<n> kill=<0|1> t19_span=5/6-><X>/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=<s>
```

Piece echoed verbatim (B1) so granularity can never be
misread; per-slice fields mandatory (crack30 lesson).
Missing `isoUsed=1` or `kerDimUpper=7` = incomplete
banking, fix same turn, coverage unquotable until present
(A5). Raising hit: candidate only — independent
re-verification lane (re-derive coords, re-check division,
rank 6) before any span claim; ceiling does not move in
producing lane (iso s∈{5,6}, kerDimUpper=7, saturation,
Coleman fusion, delta_class still owed); mass queue /
sibling lanes pause pending verification.

## 2. Script skeleton outline (creating lane fills verbatim)

```python
#!/usr/bin/env python3
"""<header per §1: territory/partition/kill/ceiling/PENDING>"""
import itertools, os, sys, time
import numpy as np
# REPO/chdir/sys.path boilerplate as crack97
import orbit_coords as oc, crack19, crack33 as c33
from mumford_gap import remainder_mod_monic, norm_in_algebra, is_square_int

M, W = 17, 7
VALS = (-3, -2, -1, 1, 2, 3)
CELLS = [(a, b) for a in VALS for b in VALS]        # 36
SUPPORTS = list(itertools.combinations(range(1, M), W - 1))  # 8,008

def parse_argv(argv):   # B1: exactly <cell 0..35> <0|1|q0..q3>, no default
    ...reject everything else before enumeration...
    return cell_idx, piece_str, supports_slice     # 4,004 or 2,002

def cell_count(cell):   # per-support 7,776 endpoint / 6,752 interior
    ...

def subcell_survivors(cell, supports):  # crack97 body, supports param
    ...assignments(W) filtered (c0,c_top)=cell; asserts per §1...
    ...root screen 5..101, norm-QR 101..149, yield (tested, survivors)...

def main():
    cell_idx, piece, supports = parse_argv(sys.argv)
    # partition/halves/quarters/boundary/empirical asserts (§1)
    # self-tests: sparse vs brute; known hits survive screens
    # enumerate piece only; exact Norm+square, separability,
    # reconstruct_v_exact, verify_hit division, score c5+c6
    assert tested == lane_count(cell, piece)
    print(RESULT_TEMPLATE)   # §1 fields, piece echoed verbatim

if __name__ == "__main__":
    main()
```

Only structural change vs crack97 beyond §1 deltas:
`subcell_survivors` takes the piece's support slice
instead of iterating all SUPPORTS. Everything downstream
of survivors is crack97-verbatim.

## 3. Gate rules the construction must carry (A/B/C applied)

These live in the dispatch/banking notes, not the script,
but the creating lane records them in the header's
run-conditions block so no launcher re-derives them:

- **A1** Every gate-created lane (G2 extended, G3 quarter,
  G4 corner, mass queue) runs explicit `timeout 300`
  wrapper; unwrapped/over-cap = unbankable, G0 failure,
  re-lane same piece wrapped (B2c). Quarter >260 s or
  timeout = terminal, no eighth-split, no cap raise,
  new card required.
- **A2+B4** Concurrency numbered: pilot exactly 4
  concurrent crack102 half-lanes, no other heavy lane
  beside them, licenses ≤4 only (>4 needs new pilot);
  extended exactly 2, licenses ≤2 only. Start window
  **15 s** (B4 tightens A2's 60 s). Heavy lane = any
  crack*.py, Pool(4) parent, PARI/Sage/gp, Lean
  check/build, anything under `timeout 300`; doubt ⇒
  heavy. Validity evidence = launcher log (lane identity,
  exact argv, start/end timestamps, exit code, whole
  monitored window), sampled counts cross-check only.
  Valid iff (i) exactly prescribed heavy count, starts
  within 15 s, non-empty common overlap; (ii) no non-batch
  heavy interval overlapping [first start, last end];
  (iii) every batch lane under `timeout 300`. Missing/
  incomplete log = inconclusive, never assumed valid.
  Count-based-not-class-based contention assumption stated
  pre-launch or not at all (B4).
- **A3+B2** Amber 200<max≤260 (slower half): exactly one
  extended round, next 2 unbanked half-lanes of class at
  2 concurrent, same 200/260 boundaries on slower.
  Extended ≤200 ⇒ green ≤2 only; extended (200,260] ⇒
  persistent amber = red however entered (amber or A4
  skew), quarter-split class, no second round; >260/
  timeout ⇒ red immediately. Per class, independent.
- **A4+B5** Half-skew max/min per class recorded in both
  lane notes; skew>1.5 with max≤200 downgrades green to
  amber (one extended round); never upgrades; not
  re-applied to extended pair. Either half timed out ⇒
  `skew=censored`, no ratio from killed lane, red stands.
- **B2** Bankable iff G0 for every lane whatever verdict:
  EXIT:0, RESULT present, tested exact, asserts passed,
  `timeout 300`, RESULT+EXIT banked same turn. Red-but-
  bankable counts; non-bankable never counts. Timeout 124
  ⇒ half replaced by q(2h)+q(2h+1), partial discarded.
  Assert fail / wrong tested ⇒ stop class, diagnose, fix
  under header review, re-lane same piece; quarter-split
  to mask bug prohibited.
- **B3** Canonical queue, recorded pre-launch, substitution
  voids verdict: interior cells {7,8,9,10,13,14,15,16,19,
  20,21,22,25,26,27,28} (32 halves); endpoint {0,1,2,3,4,
  5,6,11,12,17,18,23,24,29,30,31,32,33,34,35} (40 halves),
  corners {0,5,30,35} (8 halves) held out of every queue
  until G4 releases. Ascending cell, half0 before half1,
  skip banked; endpoint non-corners first, then corners.
  After P1–P4: interior extended = cell7 h0,h1; endpoint
  extended = cell1 h0,h1; first G4 corner = cell0 h0.
  Quarter queue same cell order q0..q3, skip quarters of
  banked halves, timed-out half's quarters inserted at
  its position. Mass queue same order at licensed
  concurrency, corners after G4 batch once released.
- **B4 quarter/G4/mass** Quarter queue exactly 4 concurrent
  (final partial excepted), first batch monitored: max
  ≤200 ⇒ continue ≤4; (200,260] ⇒ remainder ≤2 (later
  batch likewise); any quarter >260/timeout, any batch ⇒
  terminal. G4: Lc = endpoint licence (4 green pilot /
  2 green extended); batch = cell0 h0 + next Lc−1 unbanked
  endpoint non-corner fillers at exactly Lc, monitored;
  verdict by corner wall alone: ≤200 corners green ≤Lc;
  (200,260] pause corners only, one corner extended lane
  (cell0 h1 + 1 filler, exactly 2 concurrent): ≤200
  licenses corners ≤2 within Lc, >200 quarter-splits all
  unbanked corners; >260/timeout corners red immediately,
  quarter-split unbanked corners, G4 half counts iff
  bankable, quarter-replaced iff timed out. No second
  corner extended lane. Mass/corner lanes:
  `timeout 300 python3 -u drafts/crack102.py <cell> <half>`,
  canonical order, batches of exactly licensed concurrency
  (final partial excepted), launcher-logged.
- **C1** Invalid monitored batch (G4 and first quarter
  batch; substitution of non-canonical lane counts as
  invalidity): no licence, no class/sub-class red verdict;
  bankable lanes still count (B2), timed-out piece still
  quarter-replaced (B2a) with quarters queued at B3
  position once verdict releases them, assert failure
  still stops class (B2b). Re-selection next canonical
  lanes same batch type — G4: next unbanked corner + next
  Lc−1 unbanked endpoint non-corner fillers at exactly Lc,
  monitored; quarter: next batch of 4, monitored as first
  batch — repeated until valid batch decides. Sole
  exception: quarter >260 s/timeout terminal even in
  invalid batch. Invalidity wins over timing verdict
  (invalid G4 corner >260 does not quarter-split corners;
  invalid first quarter batch max (200,260] neither
  licenses ≤4 nor drops to ≤2); banked lanes never re-run;
  queue exhausted with no valid batch ⇒ no licence by
  default, new card needed (fail-closed).
- **C2** Verdict-path table must carry both invalid rows
  (G4 invalid after G4 >260/timeout row; quarter-first-
  batch invalid after quarter >260/timeout row) alongside
  B4's table — every monitored batch type (pilot, extended
  pair, G4, first quarter) has a stated invalid outcome.
- **B5** §1 xref appended to pilot spec exact-commands:
  follow-on/quarter/G4/mass command forms, queue order,
  concurrency from §3; no follow-on lane launches from §1
  alone. (Spec-editing lane, not script; recorded here so
  it is not dropped.)
- Scheduling deviations untouched: (16,8) c0>0 exclusive,
  R1 crack73 before C1/C2; P1–P4 pilot-parallel under
  representative contention, never beside Pool(4) pieces.
  deg18 (3,261,719,552) gated behind pilot + explicit
  mass-queue decision.

## 4. Launch + banking checklist (run lanes, post-review)

- [ ] Pre-launch re-grep (§0) recorded in lane note;
  canonical selection recorded before launch (B3).
- [ ] P1–P4 together, 15 s window, launcher log running,
  no other heavy lane; each lane records start/end, wall
  seconds, concurrent heavy count at start/midpoint/end.
- [ ] Same turn as exit: paste full RESULT verbatim (never
  retyped), `EXIT:0 elapsed=…`, slot conditions, re-grep
  outcome into header replacing PENDING; hits>0 ⇒ every
  HIT/RAMIFIED line verbatim in header and note; one note
  per lane `drafts/swarm<NNN>_crack102_cell15_half0.md`
  etc.; coverage enumerated by (cell,piece) pairs, never
  glob. Header still PENDING / report without RESULT+EXIT
  ⇒ presumed not run.
- [ ] Verdict read off B4+C2 table from banked numbers
  alone; invalid batch ⇒ C1 re-selection, no judgement
  at bank time.

## 5. Review gate (second agent, before any run — §0.3)

Reviewer checks header constants/asserts against pilot
spec + A1–A5+B1–B5+C1/C2, item by item; any fail ⇒ fix
and re-review, no run:

- [ ] M,W=17,7; SUPPORTS 8,008; halves 4,004 / quarters
  2,002, disjointness+union+containment asserts present;
  boundary supports asserted vs lex list.
- [ ] Argv exactly B1 form; rejection cases (`2`,`Q0`,
  missing, extra) present in code path before enumeration;
  no default cell/piece anywhere.
- [ ] Partition sum, 36-cell empirical counts, derived
  7,776/6,752 (not crack97-hardcoded), |3|+(c0,c_top)
  filtered-row asserts, tested==lane-count assert for all
  four (class × granularity) counts.
- [ ] Screens/scoring/base diff vs crack97 is empty outside
  §1 deltas; machinery imports unedited; no Magma; PARI
  only in `reconstruct_v_exact`.
- [ ] Header ceiling A5.1 verbatim incl. isoUsed=1,
  kerDimUpper=7; PENDING line present; pilot/deferred
  counts exact; RESULT template A5.2+B1 fields complete.
- [ ] Run-conditions block carries §3 gate rules with B
  superseding A (15 s window, q-argv, G0 bankability,
  canonical queue, C1/C2 invalid paths) — no stale A-only
  wording (60 s, `<quarter 0..3>`, bankable-whatever).
- [ ] Sign-off recorded in creating lane note: reviewer,
  date, script hash/line count, verdict apply/run-ready
  or fixes owed. Script creation alone banks nothing.

RESULT swarm119_c19_crack102_construction checklist_only=1 script_created=0 executed=0 crack102_absent_verified=1 highest_on_disk=crack101 construction=copy_crack97_M17W7_supports8008_halves4004_quarters2002_argv_B1_cell_piece_half_or_q0to3_no_default_reject_else asserts=partition2110524416_empirical36_derived7776_6752_tested_exact_27035008_31135104_13517504_15567552 header=A5_ceiling_PENDING_pilot_P1P4_cell15_cell23 RESULT_template=piece_echo_isoUsed1_kerDimUpper7 gates_applied=A1_timeout300_followon_A2_conc4_2_A3_one_extended_A4_skew_downgrade_A5_ceiling_fields_B1_qargv_B2_G0_bankable_B3_canonical_queue_corners_held_B4_heavy_launcherlog_15s_quarter4to2_G4_Lc_B5_censored_skew_xref_C1_invalid_G4_quarter_reselect_C2_invalid_rows review_gate=second_agent_itemised_signoff_before_any_run caps=timeout300_frozen_no_raise span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: A/B/C amendments mostly govern dispatch and
  banking, not code — had to split script-embedded items
  (§1–2) from launcher/banking items (§3–4) while applying
  all twelve exactly, and resolve B-supersedes-A points
  (15 s vs 60 s, q-argv vs `<quarter>`, G0 vs
  bankable-whatever) so the checklist carries no stale
  A-only wording.
- Guessed: quarter mode built at initial construction
  (one review covers both granularities) rather than
  deferred to a second creating lane after a G3 red —
  B1's argv wording supports this, A1's precondition is
  then satisfied early; disputable pre-construction,
  moves no count/cap. Skeleton's `subcell_survivors`
  supports-parameter is the one structural delta beyond
  spec §2's list, forced by half/quarter slicing.
- Rule that would help: construction checklists should
  state per amendment where it lives (script / launcher /
  banking / spec-edit) — B5's spec xref is exactly the
  item a script-only checklist would silently drop.
  Measure: zero amendments unplaced at next construction.
