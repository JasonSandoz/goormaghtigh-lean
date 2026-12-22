# swarm116 crack73 unquotable — (16,8) c0=-1 evidence search + rerun spec

Audit only 2026-12-21; this note is the only write. No
execution/git/Lean/GHA/CAS. Source task:
`swarm116_c19_queue_recheck.md` rank-2 bookkeeping item.
Ceilings whole: C19 span 5/6, missing c5+c6=1, isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0.
Verdict: **UNQUOTABLE — no banked RESULT/EXIT for crack73
exists on disk; rerun required (spec below).** The piece is
neither dead nor quotable-live; do not quote (16,8) c0<0 or
the w8 |2| family kill until the rerun banks.

## Territory (exact)

C19 monic u, deg16, weight8, lower coeffs {-2,-1,0,1,2},
c0=-1, at least one |c_i|=2 among the other 7 positions.
Position sets C(15,7)=6,435; assignments/set
4^7-2^7=16,256; piece = 104,607,360. Sibling c0=-2 piece
(105,431,040) is dead via crack60 (hits=0, EXIT:0, 219.5s,
header-banked). crack73 + crack60 = c0<0 half 210,038,400;
c0=+1 (104,607,360) and c0=+2 (105,431,040) remain deferred
regardless of crack73's outcome — whole cell 420,076,800
stays unquotable until those land too.

## Evidence search (count/label/piece-keyed, whole repo)

Keys grepped across `drafts/` + STATUS/OBLIGATIONS
(*.md/*.py/*.log/*.json/*.txt): `crack73`, `104607360`,
`104,607,360`, `c0_eq_neg1`, `C19_deg16_w8`, `(16,8)`,
`RESULT crack73`, `tested=104607360`. Every hit is one of:

- `drafts/crack73.py` itself: docstring records serial run
  timeout-124 at 5500/6435 pos_sets (293.0s, contention),
  Pool(4)+bad-sorted-prime rerun, and "RESULT/EXIT: see
  runtime output; docstring updated post-run" — never
  updated. The only `RESULT crack73 ...` string on disk is
  the unexecuted `print` template in `main()` (line ~308);
  a template is not a banked result. No elapsed, survivor
  counts, hits, or EXIT recorded anywhere in the file.
- `drafts/crack60.py`: lists (16,8,c0_eq_neg1) as
  **deferred** in its banked RESULT — predates crack73,
  proves nothing about it.
- `swarm116_c19_live_queue.md` (rank 6) and
  `swarm116_c19_queue_recheck.md` (rank 2): both explicitly
  state no RESULT/EXIT on disk, unquotable. (Correction to
  recheck's "no crack73 mention in any other note":
  live_queue and `swarm116_territory_grep_rule.md:118` do
  mention it — but only as the unquotable precedent, no
  outcome banked in either.)
- All other `(16,8)` hits (crack36/48/49/51/55/56/64,
  swarm112 notes): deferral / "not killed" mentions only.
  No other label covers this piece; no log/json/txt file
  contains a crack73 RESULT. No `*73*` artefact besides
  `crack73.py` (one unrelated banked pairing log).

So outcome recovery from disk is impossible: if the Pool(4)
rerun ever completed, its output was never banked. Treat
as not run.

## Rerun spec (dispatchable as-is, 1 lane)

- **Script:** `drafts/crack73.py` unedited (argv assert:
  no arguments). It imports crack36 machinery verbatim,
  asserts the exact c0-value partition, pool==serial on
  first 20 pos_sets, known hits survive, mutation norm;
  asserts `tested == 104607360` before printing RESULT.
- **Command:** `timeout 300 python3 -u drafts/crack73.py`
  (frozen ≤300s cap; do not raise). Capture full stdout.
- **Scheduling:** low contention / exclusive slot. The
  script already uses Pool(4); running it beside other
  Pool lanes recreates the serial timeout conditions.
  Timing basis: in-header benchmark 800 pos_sets = 20.0s
  Pool(4) vs ~32.7s serial-sorted → ~161s extrapolated
  screen + self-tests/norm tail; crack60 sibling took
  219.5s for a near-identical count. Fits cap uncontended;
  marginal under swarm contention.
- **Banking (the step that failed last time):** on
  completion, paste the full `RESULT crack73 ...` line +
  `EXIT:0 elapsed=...` + root/norm survivor counts into
  the `crack73.py` docstring, replacing "see runtime
  output", in the same turn as the run. A lane is not
  done until its header carries RESULT+EXIT.
- **Quotable iff:** banked RESULT with
  `tested=104607360`, hits/raising_hits recorded, EXIT:0.
  Kill statement then: raising=0 ⇒ c0=-1 piece dead as
  producer, and with crack60 the (16,8) c0<0 half
  (210,038,400) quotable dead. hits>0 with raising=0 is
  still a kill of the piece as producer (record u/v/coords
  verbatim); raising>0 owes iso discharge (isoUsed=1),
  independence, saturation, Coleman, delta_class —
  span stays 5/6 until discharged. Either way c0>0 half
  (210,038,400) remains deferred, delta_paid=0, closes=0.
- **If timeout-124 again:** do not raise the cap and do
  not re-queue whole. Split by position-set index into
  two cloned lanes (pos_sets 0..3217 / 3218..6434,
  ~52.3M each, disjoint-union assert against 6,435),
  each header-banked separately; piece quotable only
  when both halves bank EXIT:0. (Script has no argv
  selector, so the split needs new lane files — price
  that edit then, not now.)
- **Priority:** zero-search prerequisite for quotability
  of recheck rank 2; dispatch alongside / before the
  (16,8) c0>0 lanes, disjoint from deg17 pilot. It buys
  family-completion bookkeeping, not new prior: w8 |2|
  dead deg13–15 whole + (16,8) c0=-2, hits=0 throughout.

RESULT swarm116_crack73_unquotable audit_only=1 executed=0 piece=(16,8)_abs2_c0_eq_neg1:104607360 banked_RESULT=0 banked_EXIT=0 evidence=template_print_only+deferred_in_crack60+unquotable_in_live_queue/recheck verdict=UNQUOTABLE_rerun_required rerun=1lane_timeout300_Pool4_low_contention_script_unedited banking=RESULT+EXIT_into_crack73_header_same_turn contingency=timeout124_split_pos_sets_3218+3217_no_cap_raise sibling_crack60_c0neg2_dead=105431040_hits0_EXIT0 c0pos_deferred=210038400 span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: outcome existed (if at all) only in runtime
  output; three successive notes (live_queue, recheck,
  this one) have now spent audit lanes re-deriving the
  same absence. Recheck also misstated "no mention in any
  other note" — count-keyed grep found live_queue +
  territory_grep_rule mentions in one pass.
- Guessed: rerun timing extrapolated from the in-header
  800-pos_set benchmark + crack60's 219.5s; actual Pool(4)
  full-run elapsed unknown because it was never banked.
  hits=0 not assumed — spec covers hits/raising branches.
- Rule that would help: RESULT+EXIT into the script
  header is part of the lane, same turn, before the lane
  is reported done (recheck's rule, still unenforced —
  crack73/74/84/92). Measure: zero headerless lanes at
  next recheck; a lane whose header says "see runtime
  output" is presumed not run.
