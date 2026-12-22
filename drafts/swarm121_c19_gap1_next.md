# swarm121 C19 gap1 — killed producer boxes audit + ONE next cheapest untried box

Audit only: no Lean/GHA/git/long CAS run here; this file is the
only write. Caps frozen (`timeout 300`/lane, no raise).
Ceilings whole: C19 span 5/6 in the computed GRH-conditional
kernel, unique missing functional c5+c6=1 (indices 4,5),
isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0, closes=0
(`drafts/swarm117_c19_gap.md`, light CAS EXIT:0 there:
base_rank 5, annihilator masks [0,48]). A raising hit gives
span 6/6 in the computed kernel only; iso discharge,
saturation, Coleman fusion and delta_class would still be
owed. It would not by itself close C19, let alone H2.

## Verdict

No closing generator is banked in the crack artefacts: the
only `raising_hits>=1` in the corpus is crack30 at t17, its
C19 cells hits=0, span 5/6->5/6 (`drafts/crack30.py` header;
`drafts/swarm117_c19_gap.md` verdict). Every C19 producer
piece below banked hits=0 / raising=0 / EXIT:0, except the
explicitly unquotable pieces flagged — those are **not**
counted killed here.

## Killed boxes (exactly, grouped; piece ≠ family)

Notation: (deg,w) = monic Mumford u, w nonzero lower coeffs,
c0≠0; |k| = some |c_i|=k present, coeffs in [-k,k] unless
stated. Kill = dead as producer of a c5+c6=1 generator, for
the executed territory only.

### Quotable whole-family kills

1. **Ternary (coeffs -1..1), deg5..18**: deg13..16 no hit
   (`drafts/crack21.py`), deg17..18 tested 344,373,768,
   hits=0 (`drafts/crack22.py`); earlier degrees per those
   headers. Known hits only D14 + crack20 `u=y^7-y^6-1`
   (already in base, c5+c6=0).
2. **|2|-present sparse, low/mid deg**: deg5..12 w5..8
   (`drafts/crack30.py`, C19 no hit); deg13..18 w≤6 plus
   w7 deg13,14, tested 122,404,144, hits=1 non-raising
   rediscovery, c5plusc6eq1=0 (`drafts/crack25.py`);
   w7 deg15,16 tested 130,178,048, hits=0
   (`drafts/crack27.py`); deg13..16 w5..6 re-confirmed
   (`drafts/crack40.py`); (16,7) both c0 halves
   (`drafts/crack48.py` c0<0, `drafts/crack49.py` c0>0);
   w8: (14,8) (`drafts/crack51.py`+`drafts/crack55.py`),
   (15,8) (`drafts/crack56.py`+`drafts/crack64.py`).
   Partial only, not family kills: deg9..12 w9 executed
   cell (19,9) only (`drafts/crack32.py`), deg10..12 w10
   cell (19,10) only (`drafts/crack34.py`).
3. **|3|-present, deg≤12**: w5..6 deg5..12 hits=0
   (`drafts/crack33.py`); w7..8 pieces deg7..12
   (`drafts/crack35.py`, `drafts/crack37.py` w7,
   `drafts/crack38.py` (11,12)w8, `drafts/crack46.py`
   (12,7)half0, (11,8) c0 subcells `drafts/crack50.py`,
   `drafts/crack54.py`, `drafts/crack58.py`,
   `drafts/crack59.py`, `drafts/crack63.py`,
   `drafts/crack66.py`); (12,9) 36/36 incl. crack70 cell2
   (`drafts/crack70.py`; `drafts/swarm117_c19_gap.md`).
   Quoted as pieces: no whole deg≤12 w≥7 |3| family kill
   is claimed beyond the executed cells.
4. **|3|-present w5..6 high deg**: deg13..16 w5..6
   (`drafts/crack44.py`, (16,6) c0>0 `drafts/crack47.py`);
   deg17 w5..6 (`drafts/crack52.py`); deg18 w5
   (`drafts/crack65.py`), deg18 w6 c0 pieces
   (`drafts/crack69.py` c0∈{+1,+2}, `drafts/crack87.py`
   c0=-1, `drafts/crack89.py` c0=-2, `drafts/crack91.py`
   c0=+3, `drafts/crack93.py` c0=-3).
5. **w7|3| deg13..16 (~2.81B, hits=0)** as a family per
   `drafts/swarm117_c19_gap.md` (deg13 cell 243,522,048 via
   c0 subcells `drafts/crack71.py`, `drafts/crack77.py`,
   `drafts/crack80.py`, `drafts/crack86.py`,
   `drafts/crack88.py`, `drafts/crack90.py` last; deg15
   791,446,656 and deg16 1,319,077,760 via (c0,c_top) cells
   `drafts/crack75.py`/`drafts/crack85.py`,
   `drafts/crack81.py`/`drafts/crack97.py` + swarm112–115
   cell notes) — **with the deg14 caveat in §Unquotable**:
   deg14's 12 subcells (`drafts/crack74.py`,
   `drafts/crack79.py`, `drafts/crack83.py`,
   `drafts/crack84.py`, `drafts/crack92.py`,
   `drafts/crack94.py`, `drafts/crack95.py`,
   `drafts/crack96.py`, `drafts/crack98.py`,
   `drafts/crack99.py`, `drafts/crack100.py`,
   `drafts/crack101.py`) are nominally complete, not
   quotable whole.
6. **Unreduced sparse |2| (R3), deg>18**: deg19..28 core
   w≤5 deg19..24 / w≤4 deg25..28 + optional w5 deg25..27,
   tested 75,904,784, hits=0 (`drafts/crack45.py`);
   deferred (28,5) (`drafts/crack53.py`), (19,6)
   (`drafts/crack57.py`), deg20 w6 both c0 halves
   (`drafts/crack67.py`+`drafts/crack72.py`), deg21 w6
   (`drafts/crack76.py`+`drafts/crack82.py`).
   Untried remainder: w6 deg22..28, ~1.36B — not queued
   (extension gate shut, below).
7. **Non-monic a=2, |c|≤2, c0≠0 (mod D0)**: lane A
   deg13..18 w≤6, tested 79,488,304, hits=0
   (`drafts/crack61.py`, duplicated `drafts/crack101_laneA.py`);
   lane B deg≤12 w≤8 + dense deg≤4, tested 49,831,520,
   hits=0 (`drafts/crack62.py`, duplicated
   `drafts/crack99_nonmonic_a2.py`). Duplicates expand
   nothing. K2a quotable whole; extension gate shut.
   Untried: a=2 deg13..18 w≥7, deg5..12 w9..12, |c|≥3,
   a≥3 — none queued absent a signal
   (`drafts/swarm117_c19_gap.md` item 4).

### Unquotable — executed/nominal, NOT killed

- **(16,8)|2| c0=-1, 104,607,360**: `drafts/crack73.py`
  header still "RESULT/EXIT: see runtime output" (checked
  this lane); serial run timed out 124, Pool(4) rerun
  outcome nowhere on disk. Only executed-but-unbanked piece
  that could hide a raising hit. With it, the w8|2| family
  kill is unquotable; (16,8) c0=-2 is banked dead
  (`drafts/crack60.py`), c0>0 (210,038,400) is untried.
- **crack74/84/92** (deg14 w7|3| subcells): no in-file
  Result, so deg14 w7|3| "12/12" is nominal
  (`drafts/swarm117_c19_gap.md` blocker 2).

### Untried survivor queue (swarm117, re-checked on disk)

deg17 w7|3| box 2,110,524,416 (72 half-lanes; pilot cells
15/23), (16,8)|2| c0>0 210,038,400, crack73 rerun
104,607,360, deg18 w7|3| 3,261,719,552 gated behind pilot +
explicit mass-queue decision (`drafts/swarm117_c19_gap.md`,
`drafts/swarm117_c19_pilot_spec.md` lane table). Scripts
crack102/103/104 still do not exist on disk (checked this
lane); fixes A1–A5+B1–B5+C1/C2 are apply-ready, not applied
(`drafts/swarm117_c19_fixes3_review.md`,
`drafts/swarm118_c19_next.md`, construction checklist
`drafts/swarm119_c19_crack102_construction.md`).
Unstaffed families (w≥8|3|, |c|≥4, dense, deg≥19 monic,
a≥3 / a=2 w≥7 non-monic, R3 w6 deg22..28): no price/prior
claimed, extension gates shut absent a signal — so
"cheapest" below means cheapest **within the authorised
survivor queue**, not cheapest conceivable new family.

## ONE next cheapest untried box

**deg17 w7|3| cell15 (c0,c_top)=(-1,+1), half0 —
tested exactly 27,035,008, `timeout 300`, one lane**
(pilot lane P1, `drafts/swarm117_c19_pilot_spec.md` §1).
Command once constructed/reviewed:
`timeout 300 python3 -u drafts/crack102.py 15 0`
(number provisional; re-claim at construction per
`drafts/swarm119_c19_crack102_construction.md` §0).

Why this one: it is the smallest untried territory in the
survivor queue — interior half 27,035,008 < endpoint half
31,135,104 (cell23) < crack73 rerun 104,607,360 (and that
is unbanked-executed territory, not untried) < (16,8) c0>0
pieces 104,607,360/105,431,040. Quarter lanes
(13,517,504) are smaller but gated: dispatchable only on
G3-red + monitored first batch under B1–B5/C1, never as an
opening probe. Prerequisite, stated plainly: crack102.py
must first be constructed from crack97.py and
header-reviewed with A1–A5+B1–B5+C1/C2 applied
(`drafts/swarm119_c19_crack102_construction.md`); construction
is not coverage and kills nothing. Pre-launch re-grep by
(deg17,w7,|3|,cell15,half0, 27,035,008) is mandatory; a
banked RESULT+EXIT for that exact piece cancels the lane.

Expected-hit logic (honest, low prior): w7|3| is dead
deg13..16 (~2.81B, hits=0, deg14 nominal), and every
neighbouring family above is hits=0, so no density model
supports a meaningful hit probability for 27M more of the
same profile — prior/lane is low (judgement, inherited from
swarm117). The box is still the right next buy for two
reasons: (i) deg17 is the first degree where w7|3| is
untested, i.e. the frontier cell of the only family whose
degree ladder has not terminated, and a hit there is
exactly a c5+c6=1 generator (unique annihilator, so any
hit outside the base span raises — no other functional to
check); (ii) its main expected yield is timing: an interior
half under representative pilot contention prices the
68-lane / 1,994,184,192 remainder and the G0–G4 gates
decide whether mass-queue is ever licensed. Green timing
alone does not license the mass queue; that remains a fresh
decision.

Kill criterion (pre-registered): bankable iff EXIT:0,
tested=27,035,008 exact, RESULT+EXIT banked into the script
header same turn. raising_hits=0 then kills **exactly this
half** as producer (span stays 5/6, c5+c6=1 missing) and
nothing else — not cell15 half1, not deg17, not w7|3|.
raising_hits≥1 (a hit with c5+c6=1) stops the queue: span
6/6 in the computed kernel only, iso/saturation/Coleman/
delta still owed, no mass-queue. timeout 124 banks nothing,
cap does not raise; the half is replaced by its two
quarters (13,517,504 each) only under the B1/B2/G3 rules,
never counted as killed. Wrong tested count = machinery
bug, never a kill.

RESULT swarm121_c19_gap1_next killed=ternary_deg5_18,abs2_deg5_12w5_8+deg13_18wle6+w7deg13_16+(16,7)+w8(14,8)(15,8),abs3_deg_le12_pieces+w5_6deg13_18,w7abs3_deg13_16_nominal_deg14,unreduced_abs2_deg19_21w6core,a2_nonmonic_laneA79.5M+laneB49.8M unquotable=crack73_(16,8)c0neg1_104607360,crack74_84_92 next_one=deg17_w7_abs3_cell15_half0 tested=27035008 cap=timeout300_frozen_no_raise prereq=crack102_construct+header_review+apply_A_B_C kill_iff=EXIT0+tested_exact+raising0_piece_only span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 executed=0 EXIT:0

## Friction footer

- Slowed by: kill evidence is scattered over ~70 crack
  headers with duplicate executions (a=2 lanes run twice
  under different names) and piece-vs-family scope stated
  only in prose; grouping above had to re-derive scope per
  header. Per-slice raising fields + a territory key in
  every RESULT would make this a grep, not an audit.
- Guessed: hit prior is judgement only (no density model
  exists in-tree); "cheapest" scoped to the authorised
  survivor queue because unstaffed families have no priced
  subcells and shut extension gates — a literal cheapest
  new-family subcell could be smaller but would breach the
  gate.
- Rule that would help: every queue note marks each item
  script-on-disk vs script-owed and quotable vs nominal in
  its header line (swarm118 friction, still unapplied);
  deg17 pilot has now been "next" for three swarms while
  crack102 remains uncreated.
