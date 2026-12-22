# swarm117 lane16 — C19 pilot dispatch spec (7 lanes, design only)

Per `drafts/swarm117_c19_gap.md` (HEAD acb792a): no closing
generator in crack artefacts, C19 span 5/6, unique missing
functional **c5+c6=1** (kernel-coord indices 4,5), isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0. This note is the
only write in this lane: **no execution, no script creation, no
Lean/GHA/git**. It makes the gap note's three priced items
dispatch-ready: deg17 w7|3| pilot (4 lanes) + (16,8)|2| c0>0
(2 lanes) + crack73 rerun (1 lane). Caps frozen at 300 s/lane
throughout; no cap raise is authorised by anything here.
Sources: `swarm116_c19_deg17_split_spec.md`,
`swarm116_deg17_pilot_plan.md` (gates G0–G4),
`swarm116_c19_queue_recheck.md`, `swarm116_crack73_rerun_card.md`,
`swarm116_swarm117_brief.md` ranks 1/2/2a.

## 0. Preconditions for every lane (launch gate)

1. **Re-grep at launch** (mandatory, recorded in the lane note):
   search `drafts/` (*.md/*.py/*.log/*.json) keyed by
   (deg, w, profile, piece) **and exact count**, spelling
   variants included — not by crack label. If a banked
   RESULT+EXIT for the exact piece exists, the lane does not
   launch; slot passes on. `deferred_*` wording in a sibling
   header is never evidence of liveness. Stamps checked
   2026-12-21T15:44-08:00 (brief); a stamp is not a fact.
2. **Script-number claim**: highest banked crack script is
   crack101.py, so provisional numbers are crack102 (deg17
   pilot), crack103 ((16,8) c0=+1), crack104 ((16,8) c0=+2).
   The creating lane re-checks `ls drafts/crack*.py` at claim
   time; if a number is taken by a parallel lane, take the
   next free number and record the substitution in the lane
   note. Commands below use the provisional numbers.
3. **Header before run**: each new script's docstring states
   territory, disjointness, exact count/partition, kill
   criterion, ceiling (span 5/6, c5+c6=1 missing, isoUsed=1,
   delta_paid=0, closes=0, GRH whole), and
   `RESULT/EXIT: PENDING — lane not quotable until banked`.
   A second agent reviews header constants/asserts against
   this spec before any run of that script (brief lane D0
   pattern). Script creation is not coverage; nothing is
   killed by writing a script.
4. **One lane per invocation**, full stdout + shell exit
   captured. Light only (numpy+exact; PARI only inside
   `reconstruct_v_exact` on passers). No Magma.

## 1. Lane table (exact)

| lane | script / argv | territory | tested (exact) | cap | slot |
|---|---|---|---|---|---|
| P1 | crack102.py 15 0 | deg17 w7 \|3\| cell15 (c0,c_top)=(-1,+1) interior half0 | 27,035,008 | 300 s | pilot-parallel |
| P2 | crack102.py 15 1 | cell15 (-1,+1) interior half1 | 27,035,008 | 300 s | pilot-parallel |
| P3 | crack102.py 23 0 | cell23 (+1,+3) endpoint-\|3\| half0 | 31,135,104 | 300 s | pilot-parallel |
| P4 | crack102.py 23 1 | cell23 (+1,+3) endpoint-\|3\| half1 | 31,135,104 | 300 s | pilot-parallel |
| R1 | crack73.py (no argv) | (16,8) \|2\| c0=-1 rerun, unedited | 104,607,360 | 300 s | exclusive |
| C1 | crack103.py (no argv) | (16,8) \|2\| c0=+1 | 104,607,360 | 300 s | exclusive |
| C2 | crack104.py (no argv) | (16,8) \|2\| c0=+2 | 105,431,040 | 300 s | exclusive |

Pilot total 116,340,224 of the 2,110,524,416 box (4 of 72
half-lanes; deferred after pilot 1,994,184,192 over 68 lanes).
C1+C2 = 210,038,400 (c0>0 half). R1+C1+C2+crack60 (c0=-2,
105,431,040, hits=0, EXIT:0, 219.5 s banked) = whole (16,8)
cell 420,076,800.

### Exact commands

```bash
# P1–P4: launch together, under representative swarm contention
timeout 300 python3 -u drafts/crack102.py 15 0
timeout 300 python3 -u drafts/crack102.py 15 1
timeout 300 python3 -u drafts/crack102.py 23 0
timeout 300 python3 -u drafts/crack102.py 23 1
# R1, C1, C2: strictly sequential, exclusive slot, never
# concurrent with P1–P4 or each other (each fans out Pool(4))
timeout 300 python3 -u drafts/crack73.py
timeout 300 python3 -u drafts/crack103.py
timeout 300 python3 -u drafts/crack104.py
```

Scheduling rationale (the contention requirements conflict, so
they are sequenced, not averaged): P1–P4 **must** run under
the concurrency intended for the 68-lane mass queue, else
their times license nothing (pilot plan run conditions).
R1/C1/C2 are Pool(4) scripts whose siblings ran ~220 s at
~105M; running any of them beside the pilot or each other
recreates the contention that timed crack73's serial run out
(124 at 5500/6435 pos_sets, 293.0 s). Order: R1 first if an
exclusive slot is free before the pilot launches (it is the
quotability prerequisite for the whole w8|2| family kill),
otherwise immediately after P1–P4 bank; then C1, then C2.
If no exclusive slot exists, R1/C1/C2 **defer** — a contended
start that times out banks nothing and burns the slot.

## 2. Script construction (creating lanes, no run in same lane)

### crack102.py (deg17 pilot; serves all 72 lanes later)

Copy crack97.py; exactly these changes (split spec):
M,W = 17,7; argv `<cell 0..35> <half 0|1>`, both required, no
default (crack97's default-cell-0 must go — a silent re-run
of a banked lane is the failure this prevents), out-of-range
rejected. SUPPORTS = combinations(range(1,17),6) (8,008);
HALVES = [SUPPORTS[:4004], SUPPORTS[4004:]]; iterate
HALVES[half] only. crack33/75 machinery imported unedited.
Asserts: len(SUPPORTS)=8,008; halves disjoint, union =
SUPPORTS, 4,004 each; boundary supports (last of half0, first
of half1) printed and asserted against the lex list;
partition sum 20×62,270,208 + 16×54,070,016 = 2,110,524,416;
empirical assignment-matrix counts for all 36 cells; filtered
rows/support derived from the executed cell (7,776 endpoint /
6,752 interior), **not** copied from crack97's hardcoded
7,776/38,918,880; |3| presence and (c0,c_top) match on
filtered rows; tested == lane count (27,035,008 interior /
31,135,104 endpoint) asserted before RESULT. Self-tests as
crack97: sparse vs brute random in-lane; known C19 hits
survive root+norm screens. Screens/scoring unchanged:
simple-bad-root primes 5..101 support-only, norm-QR 101..149,
exact Norm+square, separability, crack19.reconstruct_v_exact,
own exact division u|v^2−f_19 per hit, scoring vs base
D0+orbit+D14+crack20.

### crack103.py / crack104.py ((16,8) c0>0)

Clone crack73.py (Pool(4) pattern, crack36 machinery verbatim
via crack60 pattern); only change is the c0-value assignment
filter: c0=+1 (crack103, 16,256 assignments/set = 4^7−2^7,
|2| must occur among the other 7) / c0=+2 (crack104, 16,384
= 4^7). No argv (`assert len(sys.argv) == 1`). Header restates
the exact c0-value partition (105,431,040 + 104,607,360 +
104,607,360 + 105,431,040 = 420,076,800; sign halves
210,038,400 each), names crack60 (c0=-2 dead), crack73
(c0=-1, R1), and the sibling c0>0 piece as deferred/done
accurately at write time — never as killed before its RESULT
banks. Self-tests inherited unchanged: partition
counts/disjointness/exhaustiveness vs full assignment array,
pool==serial on first 20 pos_sets, sparse vs brute random
in-piece, known hits survive, mutation norm 13573979,
`assert seen == piece` before RESULT. Do not re-order primes
or "optimise" in the creating/dispatch lane.

### R1 (crack73 rerun)

`drafts/crack73.py` **unedited**, no arguments. If the file
has been edited since the rerun card, stop and re-price —
the card's timing/quotability argument is for the file as
banked. (Header banking after the run, §4, is the one
sanctioned edit, same turn.)

## 3. Acceptance — what counts as a closing generator

Common to all 7 lanes. A lane is **bankable** iff all of:
EXIT:0; RESULT line present; `tested` == exact lane count
from §1; all in-script asserts passed (an assert failure is
a machinery bug, not a kill); RESULT+EXIT banked per §4 in
the same turn. Anything else (timeout 124, no RESULT, wrong
tested) = lane does not exist for coverage: no kill claim,
no partial-count credit, no timing inference.

Per hit, the script must print u, v, kernel_coords,
c5+c6 value, new_span, and ramified classification
(ramified_square / ramified_other), with own exact division
u | v^2−f_19 asserted, separability checked, and coords
scored against the current base (D0+orbit+D14+crack20, base
rank 5, every base coord c5+c6=0).

**Raising / closing-generator acceptance (exact):** a hit is
raising iff **c5+c6 = 1** in its kernel coords (indices 4,5;
the annihilator of the base span is uniquely {0, c5+c6}, so
this is the only way to leave the span — a hit with c5+c6=0
is a rediscovery-class hit, however new its u looks).
`raising_hits` counts exactly those. A raising hit is
accepted as a *candidate* closing generator only after
independent re-verification in a follow-up lane: re-derive
coords from u,v, re-check u | v^2−f_19 exactly, confirm
c5+c6=1 and combined rank 6 (t19_span 5/6 -> 6/6 in the
computed kernel). Even then the ceiling does **not** move in
the producing lane: isoUsed=1 (s∈{5,6} unpinned,
kerDimUpper=7), saturation, Coleman fusion and delta_class
are still owed; span stays quoted 5/6, delta_paid=0,
closes=0, GRH=1 until discharged. A raising hit pauses the
mass queue / sibling family lanes pending that verification
— it changes what the remaining lanes are for.

**Kill acceptance:** `raising_hits=0` (including hits>0 with
all c5+c6=0, recorded verbatim) kills exactly the executed
piece as producer of the missing generator — P-lane: that
(cell,half) only, nothing about the other 71; R1: c0=-1
piece (with crack60, the (16,8) c0<0 half 210,038,400 becomes
quotable dead); C1/C2: that c0 piece only (both banked
raising=0 + R1 banked ⇒ (16,8) cell and w8|2| deg13..16
quotable dead as producer; C1+C2 without R1 leaves the
family kill unquotable — say so). RESULT kill flag = 1 iff
raising_hits=0.

**Pilot timing gates** (pre-registered, per class, on the
slower half — max, not mean): G0 validity = bankable above;
timeout = G0 failure + automatic red for that class.
G1 green max ≤200 s: class licensed for mass-queue as
half-lanes at piloted concurrency (mass-queue itself is a
separate post-pilot decision; green timing alone does not
launch the 68). G2 amber 200 s < max ≤260 s: no mass-queue;
reduce concurrency, next 2 lanes of the class as extended
pilot, same gates; persistent amber = red. G3 red max >260 s
or any timeout: quarter-split that class only (quarters of
2,002 supports; interior 13,517,504, endpoint 15,567,552 per
lane; banked halves never re-laned; a timed-out half is
replaced by its two quarters, partial progress discarded).
Half-skew ratio >1.5× recorded even if green. G4: first
both-|3| corner lane (cell 0/5/30/35) after a green endpoint
pilot runs monitored; amber/red pauses the corner sub-class
(8 lanes) only. Quarter-split is terminal: a quarter lane
threatening 300 s = machinery problem, stop and diagnose.
Record per P-lane: wall seconds, concurrent heavy-lane
count, load if available; if pilot contention was clearly
below the intended queue pattern, verdict is "inconclusive,
re-pilot at full contention", never silently green.

**Timeout fallback for R1/C1/C2** (124 only; no cap raise, no
whole re-queue): split by position-set index into two cloned
lane files, run **sequentially**, each `timeout 300`,
exclusive slot, disjoint-union assert vs 6,435 sets, `seen`
assert re-based to the half count, each half header-banked
separately; piece quotable only when both halves bank EXIT:0
with tested summing to the piece count. Splits: c0=±1 pieces
pos 0..3217 = 52,311,808 + pos 3218..6434 = 52,295,552
(= 104,607,360); c0=+2 piece pos 0..3217 = 52,723,712 +
pos 3218..6434 = 52,707,328 (= 105,431,040). A half timing
out again: stop, report, re-price — no second split, no cap
raise, without a new card.

## 4. Header banking (same turn as the run — the crack73 lesson)

A lane is not done at process exit. Before the swarm closes,
the executing lane must, in the same turn:

1. Paste into the script docstring, replacing the PENDING /
   "see runtime output" line: the full `RESULT ...` line
   verbatim (never retyped from memory), the
   `EXIT:0 elapsed=...` line, root_survivors /
   norm_survivors / exact_norm_pass (already in RESULT),
   slot conditions (pilot-parallel + concurrency count, or
   exclusive/Pool(4)), and the launch re-grep outcome.
   RESULT must carry per-slice fields: lane identity
   (cell+half+(c0,c_top) for P; piece=c0_eq_pos1/pos2/neg1
   for C/R), tested, hits, **raising_hits**, deferred count,
   kill flag, t19_span 5/6->X/6, delta_paid=0, closes=0,
   grh=1. (crack30 lesson: a bare raising count without its
   slice is how t17 hits get misread as C19 hits.)
2. If hits>0: every HIT/RAMIFIED line verbatim (u/v/coords/
   c5+c6/new_span) in header and note.
3. Write one note per lane quoting RESULT+EXIT verbatim:
   `drafts/swarm<NNN>_crack102_cell15_half0.md` (etc. for
   15/1, 23/0, 23/1), `drafts/swarm<NNN>_crack73_rerun.md`,
   `drafts/swarm<NNN>_crack103_c0pos1.md`,
   `drafts/swarm<NNN>_crack104_c0pos2.md` — <NNN> = the
   executing swarm, numbers adjusted if §0.2 substituted.
   Coverage claims enumerate (cell,half) pairs / pieces
   explicitly, never by glob.
4. Report RESULT+EXIT in the lane report. A report without
   them, or a header still saying PENDING / "see runtime
   output", is presumed not run.

Pilot lanes P1–P4 are bankable coverage (4 of the 72), never
re-run in the mass queue. deg18 w7|3| (3,261,719,552, ~144
quarter lanes) stays gated behind pilot + explicit
mass-queue decision; unstaffed w≥8|3|, |c|≥4, dense, deg≥19,
a≥3/w7+ non-monic remain unpriced with extension gates shut.
Dead territory (gap note: a=2 lane A/crack61, (16,7)|2| c0>0,
(16,6)|3| c0>0, w8|2| (14,8)/(15,8), deg13..16 w7|3| modulo
crack74/84/92 header caveat) is not re-queued by any lane
here.

RESULT swarm117_c19_pilot_spec spec_only=1 executed=0 lanes=7 pilot4=cell15halves:27035008x2+cell23halves:31135104x2_box2110524416_deferred68:1994184192 c0pos2=c0eqpos1:104607360+c0eqpos2:105431040 crack73_rerun1=104607360_exclusive_unedited caps=timeout300_each_frozen_no_raise schedule=pilot_parallel_contention_then_R1_C1_C2_sequential_exclusive acceptance=bankable_iff_EXIT0+tested_exact+RESULT_banked_same_turn raising_iff_c5plusc6_eq1 kill_iff_raising_hits0_piece_only gates=G0_G1le200_G2_200_260_G3gt260_quarter_G4corner split_fallback=timeout124_only_pos3218_3217 span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the three items arrive with mutually conflicting
  slot requirements (pilot needs contention, Pool(4) pieces
  need exclusivity) that no single source note states side by
  side — resolved here by sequencing, at the cost of R1/C1/C2
  wall-clock serialisation (~3×220 s exclusive). Also
  crack102/103/104 numbers are provisional: parallel lanes
  claim numbers concurrently and there is no registry, hence
  the §0.2 claim-and-record protocol instead of hard names.
- Guessed: P-lane times (~80–160 s nominal) extrapolated from
  crack97 deg16 cells, C1/C2 (~161–220 s) from crack60
  219.5 s + crack73's 800-set benchmark; no lane here was
  executed, so all times are gates against future
  measurements. hits=0 nowhere assumed; both branches
  specified per lane.
- Rule that would help: every dispatch spec should state slot
  class (contention-required / exclusive / either) per lane
  in its lane table, and every RESULT should carry per-slice
  raising counts — the two ambiguities that cost the most
  re-derivation across swarm116/117 C19 notes. Measure: zero
  PENDING/"see runtime output" headers and zero
  slot-conflict re-plans at next recheck.
