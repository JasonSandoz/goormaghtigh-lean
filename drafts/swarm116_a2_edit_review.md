# swarm116 C19 non-monic a=2 lane-A edit spec — review

Read-only audit 2026-12-21; this note is the only write. No
script edit/execution/git/Lean/GHA/CAS by author. Reviewed:
`drafts/swarm116_a2_laneA_edit_spec.md` (H1–H9 edit of
`drafts/crack99_nonmonic_a2.py`), against
`drafts/crack61.py` and `drafts/swarm116_c19_queue_recheck.md`.
Ceilings whole: span 5/6, missing c5+c6=1, isoUsed=1,
kerDimUpper=7, GRH=1, delta_paid=0, closes=0.

## Verdict: DO NOT APPLY — archive the spec

The edit spec is superseded, not defective. Its entire
territory is already dead via crack61 under the R2-A label,
so applying H1–H9 and dispatching the edited crack99 would
re-search 79,488,304 already-exhausted candidates, mutate
the banked lane-B script, and produce a second, competing
lane-A RESULT for zero new information. Archive
`swarm116_a2_laneA_edit_spec.md` as provenance; do not
delete it, do not dispatch from it.

## Why lane A is already dead (crack61 ≡ spec lane A)

Identical search object, checked field by field:

- Territory: primitive `U = 2y^m + Σ c_i y^i`, m=13..18,
  w=1..6 nonzero lower coeffs, `c_i ∈ {-2,-1,0,1,2}`,
  `c_0 ≠ 0`, ≥1 lower coeff odd (disjoint from monic boxes).
  Count `C(m−1,w−1)·(4^w−2^w)` per cell, total asserted
  79,488,304 in both crack61 and the edit spec (H6).
- Closing test: known span 5/6 = {c5+c6=0}; raising hit
  ⇔ c5+c6=1. Same labels grh=1, isoUsed=1, kerDimUpper=7.
- Screens: simple-bad-root, primes 5..101, p=2 excluded,
  leading term `2r^m`, multiple-bad-root retention;
  norm screen `Norm(f mod U/2) = Res(U,f)/2^37` square
  ⇔ `Res(U,f)·2` square, inv2-scaled batch determinant,
  primes 101..149. Same machinery the spec's H4/H8 would
  have re-pointed at lane A.
- Coords: `beta = (-1)^m·a·revU(z)` with the a-factor,
  drop-a mutation asserted — the bug H5/H7 control 3a
  exists to pin.
- Controls already in crack61, covering the spec's H7
  gap-closure map: planted 2Φ₁₄ / 2(y⁷−y⁶−1) / 2y survive
  screens with exact v and known coords (D0 = [1,0,1,0,0,0]
  asserted, not transcribed); a=3 generality (3Φ₁₄ coords);
  Φ₁₁ f+2y norm 13573979 nonsquare at t=19; root screen vs
  brute at the lane-A extremes (13,6)/(18,6); batch det vs
  exact norm; `Norm = Res(U,f)/2^37` and Res·2 square
  equivalence; `Res(u,f) = Res(u,v)²` on D14/crack20;
  per-cell counts; base span rank 5, all c5+c6=0.
  Crack61 is in fact stronger than the spec on the exact
  stage: per-irreducible-factor R4 square_decision (local
  obstruction + Hensel + exact division, UNRESOLVED never
  silently killed) and square-factor scoring, where the
  spec deliberately deferred local obstruction (verify
  gap 7) and let unresolved block the kill.
- Result (crack61 header, two light runs, EXIT:0 both):
  run 1 tested 54,538,288 with (18,6)=24,950,016 deferred
  by the 265s guard; run 2 standalone `18:6` tested
  24,950,016. Combined tested=79,488,304/79,488,304,
  deferred=[], root_survivors=9,574, norm_survivors=8,
  exact_norm_pass=0, hits=0, factor_hits=0, raising=0,
  unresolved=0, ramified=0, span stays 5/6,
  kill_cellA_as_producer=1. The argv subcell selector the
  spec's H6 would add already exists in crack61 (`m:w`).

## Consequences

- **K2a is already quotable whole**, folded as crack61
  (lane A, 79,488,304, hits=0) + banked crack99 lane B
  (49,831,520, hits=0, deferred=[], EXIT:0 in its header):
  a=2 sparse |c|≤2 dead as producer of the missing C19
  generator, deg13..18 w≤6 and deg≤12 w≤8/dense≤4, c₀≠0
  modulo the D0 reduction. The spec's H9
  `kill_K2a = kill_laneA ∧ BANKED_LANE_B_KILL` must not be
  re-derived by re-running lane A; quote the two banked
  RESULTs instead (per `swarm116_c19_queue_recheck.md`
  rank 1, struck dead).
- Extension gate stays shut: no hit, no exact-norm passer,
  no populated-shape signal in either lane, so nothing in
  this archive decision licenses a≥3 / w≥7 / |c|≥3
  non-monic extension.
- Applying the edit would also put the banked lane-B
  header RESULT at risk (H1 rewrites the docstring around
  it) for no gain. At review time crack99 is untouched:
  493 lines, sha256
  `5a9d52b8692ef43157bcb8822660eecc847d28f0eb51fea612ed2f117f397397`,
  exactly the spec's stated base hash — the edit has not
  been applied and should stay unapplied.
- Nothing here closes C19/H2: span 5/6, c5+c6=1 still
  missing, iso/saturation/Coleman/delta_class still owed
  on any future raising hit from other territory.

## Archive / revival conditions

Keep the spec file in place with this review beside it;
any queue or ledger line still pricing "a=2 lane A" as
live is stale and should cite crack61 + crack99 lane B.
Revive the spec only if crack61's RESULT is invalidated
(e.g. a screen/control bug found on audit) — then
re-anchor H1–H9 by quoted strings against crack99's
then-current hash, re-grep the territory by
(deg, w, profile, count), and get a fresh dispatch
decision; do not apply on the strength of this note.

RESULT swarm116_a2_edit_review audit_only=1 executed=0 verdict=do_not_apply_archive spec=drafts/swarm116_a2_laneA_edit_spec.md target=drafts/crack99_nonmonic_a2.py target_sha256=5a9d52b8_unedited laneA_dead_via=crack61_R2A tested=79488304 deferred=[] hits=0 raising=0 unresolved=0 ramified=0 exact_norm_pass=0 EXIT:0_x2 K2a=quotable_whole_crack61_plus_banked_laneB_49831520 extension_gate=shut span=5/6 delta_paid=0 closes=0 grh=1 isoUsed=1 kerDimUpper=7 EXIT:0

## Friction footer

- Slowed by: the same label mismatch that produced the
  spec — lane A executed as crack61/R2-A while the
  queue/verify/spec chain kept pricing it as deferred
  under crack99. Rule (restated from queue recheck, still
  the fix): strike territory by (deg, w, profile, count)
  grep across script headers, never by lane/crack label;
  measure: next spec review checks for an executed RESULT
  at the exact candidate count before reviewing hunks.
- Guessed: nothing load-bearing; equivalence and counts
  read directly from crack61/crack99 headers and the
  spec. Crack61 not re-executed by this audit — its
  banked RESULT+EXIT is taken as the record, as with
  lane B.
- Rule that would help: a spec whose dispatch would
  re-run >10M candidates should carry a one-line
  "territory re-grep at count N: no RESULT found, date"
  header, so staleness is visible without a review lane.
