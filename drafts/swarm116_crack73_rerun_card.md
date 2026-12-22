# swarm116 crack73 rerun card — dispatch-ready, do not quote until banked

Audit/dispatch card only 2026-12-21, per
`drafts/swarm116_crack73_unquotable.md`. This note is the only
write; no execution/git/Lean/GHA/CAS in this lane.
Ceilings whole: C19 span 5/6, missing c5+c6=1, isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0.
State: **UNQUOTABLE** — no banked RESULT/EXIT for crack73 on
disk (only the unexecuted RESULT print template in
`drafts/crack73.py`, header "see runtime output" never
updated). Treat as not run. This card is the whole dispatch;
the executing lane needs no other context.

## Territory (exact, one lane)

C19 monic u, deg16, weight8, lower coeffs {-2,-1,0,1,2},
c0=-1, at least one |c_i|=2 among the other 7 positions.
Position sets C(15,7)=6,435; assignments/set
4^7-2^7=16,256; piece = 104,607,360.
Sibling c0=-2 (105,431,040) dead via crack60 (hits=0,
EXIT:0, 219.5s, header-banked). crack73+crack60 = (16,8)
c0<0 half 210,038,400. c0=+1 (104,607,360) and c0=+2
(105,431,040) stay deferred whatever crack73 returns;
whole cell 420,076,800 unquotable until those land too.

## Dispatch (low contention is a precondition, not a hope)

- **Slot:** exclusive / low-contention only. Script already
  fans out Pool(4); do not run beside other Pool/CAS lanes
  or a Lean check. Serial predecessor timed out (124) at
  5500/6435 pos_sets, 293.0s, under swarm contention —
  recreating that contention wastes the slot and banks
  nothing. If the machine is busy, defer this lane rather
  than start it; it is bookkeeping, not critical path.
- **Script:** `drafts/crack73.py` unedited, no arguments
  (argv assert). Self-tests in-script: exact c0-value
  partition, pool==serial on first 20 pos_sets, known hits
  survive, mutation norm; `assert seen == piece` before
  RESULT. Do not patch, re-order primes, or "optimise"
  in the dispatch lane.
- **Command (frozen cap, do not raise):**
  `timeout 300 python3 -u drafts/crack73.py`
  Capture full stdout + shell exit. Timing basis:
  in-header benchmark 800 pos_sets = 20.0s Pool(4)
  (~161s extrapolated screen + self-test/norm tail);
  crack60 sibling 219.5s at near-identical count. Fits
  300s uncontended; marginal contended — hence slot rule.
- **Priority/neighbours:** dispatch alongside/before the
  (16,8) c0>0 lanes, disjoint from deg17 pilot. Buys
  family-completion bookkeeping only (w8 |2| dead
  deg13–15 whole + (16,8) c0=-2, hits=0 throughout), no
  new prior, no span/delta movement by itself.

## Banking (the step that failed last time — same turn)

Lane is **not done** at process exit. In the same turn as
the run, the executing lane must:

1. Paste into the `crack73.py` docstring, replacing
   "RESULT/EXIT: see runtime output; docstring updated
   post-run": the full `RESULT crack73 ...` line verbatim,
   the `EXIT:0 elapsed=...` line, root_survivors /
   norm_survivors / exact_norm_pass counts (already in
   RESULT — do not retype from memory), and slot
   conditions (low-contention, Pool(4), timeout 300).
2. If hits>0: every hit line verbatim (u/v/kernel_coords/
   c5+c6/new_span) plus ramified_square/ramified_other.
3. Report RESULT+EXIT in the lane report; a report
   without them, or a header still saying "see runtime
   output", is presumed not run (territory-grep rule).

## Quotable iff / outcome branches

Quotable iff banked RESULT with `tested=104607360`,
hits/raising_hits recorded, EXIT:0. Then:

- **raising_hits=0** (incl. hits>0, raising=0): c0=-1
  piece dead as producer; with crack60, (16,8) c0<0 half
  (210,038,400) quotable dead. Record any hits verbatim.
- **raising_hits>0:** piece live; owes iso discharge
  (isoUsed=1), independence, saturation, Coleman,
  delta_class. Span stays 5/6, delta_paid=0, closes=0
  until discharged — do not quote a span gain.
- Either way c0>0 half (210,038,400) deferred,
  delta_paid=0, closes=0, GRH=1.

## Split fallback (only on timeout-124; no cap raise)

Do not raise the 300s cap and do not re-queue whole.
Split by position-set index into two cloned lane files
(script has no argv selector — price/write that edit in
the fallback lane, not now):

- Lane A: pos_sets 0..3217 (3,218 sets × 16,256 =
  52,311,808 tested).
- Lane B: pos_sets 3218..6434 (3,217 sets × 16,256 =
  52,295,552 tested). Sum = 104,607,360.
- Each clone: disjoint-union assert of its index range
  against 6,435 total, `seen` assert re-based to its own
  tested count (whole-piece assert will false-fire
  otherwise), all other screens/self-tests unchanged,
  own `timeout 300`, own low-contention slot (run A/B
  sequentially, not in parallel — parallel halves
  recreate the contention that forced the split).
- Each half header-banked separately per Banking above
  (RESULT+EXIT+counts+range). Piece quotable only when
  **both** halves bank EXIT:0 with tested counts summing
  to 104,607,360; one half alone quotes nothing.
- If a half also times out: stop, report, re-price —
  do not split again or raise caps without a new card.

RESULT swarm116_crack73_rerun_card audit_only=1 executed=0 piece=(16,8)_abs2_c0_eq_neg1:104607360 banked_RESULT=0 banked_EXIT=0 verdict=UNQUOTABLE_until_banked dispatch=1lane_timeout300_Pool4_low_contention_exclusive_script_unedited_no_argv banking=RESULT+EXIT+counts_into_crack73_header_same_turn quotable_iff=tested104607360+EXIT0 raising0=c0neg_half210038400_dead_with_crack60 raising_pos=iso_saturation_coleman_delta_owed_span5of6 split_fallback=timeout124_only_pos0_3217:52311808+pos3218_6434:52295552_sequential_both_banked_no_cap_raise c0pos_deferred=210038400 span=5/6 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: nothing new — card is a compression of
  `swarm116_crack73_unquotable.md`; verified script
  header/argv/Pool(4)/seen-assert/EXIT print against
  `drafts/crack73.py` directly so dispatch needs no
  re-derivation. Third successive note on this absence;
  the fix is executing + banking, not more auditing.
- Guessed: low-contention elapsed (~161–220s) extrapolated
  from in-header 800-set benchmark + crack60 219.5s;
  full Pool(4) elapsed still unknown (never banked).
  hits=0 not assumed — both branches specified.
- Rule that would help: a dispatch card for a
  headerless lane must name slot conditions + banking
  step + split fallback up front (this card), and the
  executing lane closes only when the header carries
  RESULT+EXIT. Measure: zero "see runtime output"
  headers at next recheck.
