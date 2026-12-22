# swarm117 lane2 — C19 last orbit gap (5/6): crack-artefact search

HEAD acb792a. Audit + light bounded CAS only (<5 min; the CAS
below ran <1 s). No Lean/GHA/git/other edits; this note is the
only write. Caps frozen. Ceilings whole throughout: C19 span
5/6 in the computed GRH-conditional kernel, missing functional
c5+c6=1, isoUsed=1, kerDimUpper=7, GRH=1, delta_paid=0,
closes=0. A raising hit would still owe iso discharge +
saturation + Coleman fusion + delta_class; it would not by
itself close C19, let alone H2.

## Verdict

**No closing generator exists in the crack artefacts.** No
banked RESULT anywhere in `drafts/` records a C19 raising hit
against the current 5/6 base. The only `raising_hits>=1` in
the crack corpus is crack30 (hits=3, raising=2, EXIT:0), and
both raising hits are at t17 (span 4/5 -> 5/5, iso-gated);
its C19 cells are explicitly hits=0, span 5/6 -> 5/6
(`drafts/crack30.py` header). Every later C19 producer lane
banked hits=0 / raising_hits=0 / EXIT:0, or is unquotable
(below). The gap is a genuine missing-generator gap, not a
bookkeeping artefact — modulo the unquotable pieces, which
could in principle hide a hit but bank no evidence of one.

## Light CAS verification (this lane, EXIT:0)

Recomputed from the banked base coords (7 rows, 6 distinct,
as quoted in swarm112 crack35/36/43/44/46/47/52 notes):

```text
base_rank 5 distinct 6
c5+c6 values [0, 0, 0, 0, 0, 0, 0]
annihilator_masks [0, 48]        # unique nonzero annihilator = bits 4,5
deg17w7abs3 box 2110524416
(16,8) c0=+-1 104607360  c0=+-2 105431040
deg18w7abs3 3261719552
w7abs3 dead deg13-16 sum 2806301696
EXIT:0
```

So span is exactly 5, the missing functional is uniquely
c5+c6 (indices 4,5), and a closing generator is exactly a
hit with c5+c6=1. Counts reconcile with the swarm116 queue
notes (deg17 box 20x62,270,208 + 16x54,070,016 =
2,110,524,416; (16,8) cell 420,076,800 in four c0 pieces).

## What is dead (do not re-queue)

Per `swarm116_c19_queue_recheck.md` (count/label/piece-keyed
re-grep, re-verified here by the raising-hit grep above):
old live-queue ranks 1, 2, 3, 5 are already dead — a=2
non-monic lane A via crack61 (79,488,304, hits=0, EXIT:0;
with lane B, K2a quotable whole, extension gate shut),
(16,7)|2| c0>0 via crack49, (16,6)|3| c0>0 via crack47 pos,
w8|2| (14,8)/(15,8) via crack51/55/56/64 — all hits=0.
Also exhausted: deg14/15/16 w7|3| (~2.81B at deg13..16 by
the count above; deg14 nominal, see blocker), (12,9)|3|
36/36 incl. crack70 cell2, deg13..16 w5..6|3|, deg13..16
w7|2|. Known C19 hits remain only the sparse/low-height
ones already in the base (D14 cyclotomic, crack20
u=y^7-y^6-1, crack25 rediscovery) — none raising.

## Blockers to quotability (not to the gap itself)

1. **crack73, (16,8) c0=-1, 104,607,360: UNQUOTABLE.**
   Header says "RESULT/EXIT: see runtime output", never
   updated; serial run timed out 124, Pool(4) rerun outcome
   nowhere on disk (`swarm116_crack73_unquotable.md`,
   rerun card banked). Until rerun+banked, (16,8) c0<0 and
   the w8|2| family kill are unquotable. This is the only
   executed-but-unbanked C19 piece that could hide a
   raising hit.
2. **crack74/84/92: no in-file Result** (verified here:
   zero `^RESULT`/`^Result` lines), so deg14 w7|3| "12/12"
   is nominal, not quotable whole. Same caveat class,
   smaller stakes (deg14 already covered by neighbours'
   hits=0 pattern; no hit claimed anywhere).
3. **isoUsed=1 / kerDimUpper=7**: even a closing generator
   only gives span 6/6 in the computed kernel; s in {5,6}
   (step0 verified, `swarm116_c19_iso_step0.md`) and the
   iso row (v=2, span 17/18) still owe discharge before
   cond2-vacuity can be quoted. Generator-first makes iso
   moot for cond2 only if s=6 is also pinned.

## Priced next step (survivors only, caps frozen)

In reranked order (`swarm116_c19_queue_recheck.md`,
`swarm116_swarm117_brief.md` ranks 1/2/2a; re-grep at
launch mandatory):

1. **deg17 w7|3| pilot, 4 lanes** — cells 15/23 both
   halves, 27,035,008 + 31,135,104 per half, each
   <=300 s cap. Buys timing for the 2,110,524,416 /
   72-lane box; w7|3| dead deg13..16 (~2.81B, hits=0),
   so prior/lane is low and green timing alone does not
   license mass-queue (fresh decision owed).
2. **(16,8)|2| c0>0, 2 lanes** — c0=+1 104,607,360 +
   c0=+2 105,431,040 = 210,038,400, split under
   contention (sibling pieces ran ~220 s at ~105M).
   Family-completion value only; completes w8|2|
   deg13..16 modulo blocker 1.
3. **crack73 rerun, 1 lane, low-contention slot only** —
   `timeout 300 python3 -u drafts/crack73.py` unedited,
   Pool(4) already in-script; bank RESULT+EXIT into the
   header same turn. Bookkeeping prerequisite for
   quotability, not critical path; defer rather than run
   contended.
4. **deg18 w7|3| (3,261,719,552, ~144 quarter lanes)** —
   only after deg17 pilot + explicit mass-queue
   decision. Unstaffed w>=8|3|, |c|>=4, dense, deg>=19,
   a>=3/w7+ non-monic: no price/prior claimed, extension
   gates shut absent a signal.

None of 1-3 was executed in this lane: each is a
~100-300 s Pool search needing its own lane + header
banking, which this lane's write-only scope forbids.

RESULT swarm117_c19_gap closing_generator_in_artefacts=0 only_raising=crack30_t17_only_c19_hits0 base_rank=5 annihilator_unique=c5plusc6 span=5/6 blockers=crack73_unquotable_104607360,crack74_84_92_headerless,isoUsed1_kerDimUpper7 next=deg17w7abs3_pilot4lanes,(16,8)c0pos_2lanes_210038400,crack73_rerun1lane_lowcontention deg18_gated delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: the raising-hit question cannot be answered
  by grepping `raising_hits=` alone — crack30's raising=2
  is t17-only and only the header prose says so; every
  future RESULT should carry per-slice raising counts
  (crack30's does via t17_span/t19_span — keep that).
- Guessed: priors inherited from swarm116 queue (judgement,
  no density model); lane timings extrapolated from sibling
  pieces, not measured this lane.
- Rule that would help: unquotable pieces (crack73,
  crack74/84/92) should appear in every queue note's
  header line, not only in caveats — a span claim is only
  as quotable as its weakest banked piece.
