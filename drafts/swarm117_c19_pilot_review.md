# swarm117 lane28 — review of C19 pilot spec vs gap note

Scope: audit `drafts/swarm117_c19_pilot_spec.md` (lane16) against
`drafts/swarm117_c19_gap.md` (lane2) only — counts, gates, caps.
No execution, no Lean/GHA/git; this note is the only write.
Ceilings as in both notes: C19 span 5/6, missing functional
c5+c6=1 (indices 4,5), isoUsed=1, kerDimUpper=7, GRH=1,
delta_paid=0, closes=0.

## Verdict

**Counts: all exact. Caps: frozen, no raise. Gates: internally
consistent but mostly imported, not in the gap note, with three
holes (below) and one scheduling deviation from the gap note.**
Nothing in the spec contradicts the gap note's arithmetic or
ceilings; the deviations are conservative (exclusivity, deferral)
except the R1-before-C1/C2 reordering, which is argued in-spec.

## Counts — verified against gap note

- Pilot halves: interior 27,035,008 ×2 (cell15) + endpoint
  31,135,104 ×2 (cell23) = 116,340,224. Matches gap item 1
  (27,035,008 + 31,135,104 per half, cells 15/23 both halves).
- Box: 20×62,270,208 + 16×54,070,016 = 2,110,524,416, identical
  in both notes (gap CAS line `deg17w7abs3 box 2110524416`).
  Deferred 2,110,524,416 − 116,340,224 = 1,994,184,192 over
  72−4 = 68 half-lanes. Correct.
- Per-support rows reconcile: 6,752×4,004 = 27,035,008 (interior),
  7,776×4,004 = 31,135,104 (endpoint); SUPPORTS C(16,6)=8,008,
  halves 4,004+4,004. Quarter lanes: 13,517,504 / 15,567,552 =
  exact halves; 2,002 supports/quarter. Correct.
- (16,8)|2|: c0=±1 pieces 104,607,360, c0=±2 pieces
  105,431,040, c0>0 total 210,038,400, whole cell 420,076,800 —
  all identical to gap CAS + item 2. Assignment counts
  4^7−2^7 = 16,256 and 4^7 = 16,384; ×6,435 pos_sets gives the
  piece counts exactly.
- Timeout-split halves sum exactly: 52,311,808+52,295,552 =
  104,607,360 (3,218+3,217 sets ×16,256);
  52,723,712+52,707,328 = 105,431,040 (×16,384). Correct.
- deg18 gated count 3,261,719,552 matches gap CAS/item 4.
  Corner sub-class 4 cells ×2 halves = 8 lanes, as stated.
- Raising criterion c5+c6=1 matches gap annihilator masks
  [0, 48] (bits 4,5, unique nonzero). Kill claims are piece-only
  and correctly conditioned (C1+C2 without R1 leaves w8|2|
  family kill unquotable — gap blocker 1 preserved).
- Dead territory not re-queued matches gap, including the
  crack74/84/92 header caveat on deg13..16 w7|3|.

## Caps — frozen, with one implicit-cap gap

- All 7 lanes `timeout 300`, matching gap (pilot ≤300 s/lane,
  crack73 `timeout 300`); spec states no cap raise authorised,
  split fallback is split-not-raise, second timeout = stop and
  re-price. Consistent with caps-frozen in both notes.
- Hole: follow-on lanes created by the gates (extended-pilot
  amber lanes, quarter lanes, G4 corner lane) never get an
  explicit `timeout 300` command/cap in the spec — the 300 s
  quarter ceiling is only implied by "threatening 300 s".
  State it explicitly before dispatch so a gate lane cannot
  inherit a larger default.

## Gates — imported, three holes

The gap note contains no numeric timing gates; G0–G4 come from
`swarm116_deg17_pilot_plan.md` via the spec, so they cannot be
verified against the gap note. Internally: G1 green max ≤200 s,
G2 amber 200–260 s, G3 red >260 s/timeout → quarter-split that
class only, G4 corner monitored. Boundaries are exhaustive and
non-overlapping; max-of-halves (not mean) is the right statistic;
green does not launch the 68 (matches gap: fresh decision owed).
Holes:

1. **Intended concurrency is never numbered.** P1–P4 must run
   "under the concurrency intended for the 68-lane mass queue"
   and a low-contention pilot is "inconclusive", but neither
   note states that number, so the inconclusive/green boundary
   is judgement at bank time, not a pre-registered gate.
2. **Half-skew >1.5× is recorded with no consequence** — even
   when green. Either attach an action (extended pilot for the
   slow half's class) or drop it as decoration.
3. **"Persistent amber = red" is undefined**: amber sends the
   next 2 lanes of the class as extended pilot, but how many
   amber rounds before red/quarter-split is not stated.

## Deviations from gap note (flagged, mostly conservative)

- **c0>0 slot class**: gap item 2 prices C1/C2 as "split under
  contention (sibling pieces ran ~220 s)"; spec instead requires
  exclusive sequential slots, defers if none exists, and splits
  only after a 124 timeout. Safer for quotability, but it can
  stall C1/C2 indefinitely and burns a full 300 s before the
  split the gap note contemplated upfront. Accept explicitly or
  restore upfront split-under-contention.
- **Order**: gap ranks pilot, then c0>0, then crack73 rerun
  ("bookkeeping, not critical path"); spec runs R1 first (or
  right after pilot), before C1/C2, as quotability prerequisite
  for the family kill. Defensible, but it is a reordering of
  the gap note's priced order and should be owned as such.
- **Unverifiable-from-gap imports**: crack102/103/104 numbering
  (highest banked crack101), crack60 banked 219.5 s/hits=0,
  P-lane ~80–160 s and C1/C2 ~161–220 s time guesses, corner
  cells 0/5/30/35. None appears in the gap note; spec's own
  re-grep/claim protocols cover the numbering, the rest are
  labelled guesses. R1 "unedited" has no hash to check against.
- **Minor**: spec §0.3 header ceiling list and its RESULT line
  omit kerDimUpper=7 (RESULT also omits isoUsed=1), both present
  in the gap note's ceiling/RESULT. Add to header template so
  banked headers carry the full ceiling.

RESULT swarm117_c19_pilot_review counts=all_exact_vs_gap caps=timeout300_frozen_no_raise_followon_cap_implicit gates=G0_G4_imported_not_in_gap holes=intended_concurrency_unnumbered,halfskew_no_consequence,persistent_amber_undefined deviations=c0pos_exclusive_vs_gap_split_under_contention,R1_before_C1C2_vs_gap_rank3 span=5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 EXIT:0

## Friction footer

- Slowed by: gates/caps provenance is split — the gap note
  prices lanes but carries no gate numbers, so gate audit is
  internal-consistency only; the pilot plan would be needed to
  verify G1–G4 thresholds, outside this lane's two-file scope.
- Guessed: nothing executed; all arithmetic checked by hand
  from the two notes. Whether exclusive slots for R1/C1/C2
  actually exist in the swarm schedule is not stated in either
  note — the deferral branch may be the common case.
- Rule that would help: dispatch specs should number the
  intended mass-queue concurrency and give every gate-created
  follow-on lane an explicit timeout command, so gates are
  decidable at bank time without judgement calls. Measure:
  zero inconclusive-by-contention pilot verdicts and zero
  uncapped follow-on lanes at next recheck.
