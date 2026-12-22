# swarm116 K2a fold draft — review

Light read-only audit 2026-12-21 of
`drafts/swarm116_k2a_fold_draft.md`; this note is the only
write. No edits to the draft or any other file, no
git/Lean/GHA/CAS, neither search re-executed. Checked against
the `drafts/crack61.py` and `drafts/crack99_nonmonic_a2.py`
headers, `drafts/swarm116_c19_nonmonic_a2_spec.md` §6,
`drafts/swarm116_c19_queue_recheck.md` rank 1, and
`drafts/swarm116_a2_edit_review.md`.

## Verdict

**Quotable as drafted, with three small wording fixes below
(none load-bearing).** Counts, ceilings, gate logic, and the
fold-only status of K2a all verify. The drop-in paragraph is
safe to propagate verbatim; the short form is the one line
that needs its bounds restored before standalone use.

## Counts — all re-derived, all agree

From `C(m-1,w-1)(4^w-2^w)` per (deg, w) cell:

- Lane A (crack61, deg13..18 w1..6) = **79,488,304**;
  (18,6) alone = 24,950,016, so run 1's 54,538,288 +
  run 2's standalone 24,950,016 = the combined total, and
  "two runs combined, deferred=[]" is worded correctly —
  not a single run.
- Lane B (crack99_nonmonic_a2): B deg5..12 w5..8 =
  49,699,584, C deg5..12 w1..4 = 131,392, C0 deg1..4
  dense = 544 (2+14+82+446 by degree, c₀≠0 + odd-present),
  total **49,831,520** over 62 cells (4 + 32 + 26; the
  w>m B cells are vacuous, hence 62 not 68 — draft's
  "62 cells" is right).
- Fold total **129,319,824** including C+C0 = 131,936;
  strict A+B = 129,187,888. Draft names the C/C0 cells
  wherever the larger total is quoted. Correct trap
  handling.
- Survivors fold correctly: root 9,574+5,944 = 15,518,
  norm 8+5 = 13, exact_norm_pass = 0 both lanes,
  hits/raising/unresolved/ramified = 0 both lanes.
- Uncovered counts verify: deg5..12 w9..12 =
  193,777,664; deg13..18 w7 alone = 504,456,192.
- Hashes verify at audit time: crack61.py sha256
  `cc28db6a…f294d2`, crack99_nonmonic_a2.py sha256
  `5a9d52b8…97397`, the latter unchanged from the edit
  review — banked lane-B header untouched. Bare
  "crack99" warning is correct: `drafts/crack99.py` is
  the deg14 w7 |3| c0=-1/half1 lane.

## Wording — sound, three fixes

Sound as drafted: K2a lives in the fold only (crack61
claims `kill_cellA_as_producer=1`, crack99_nonmonic_a2
prints `kill_K2a_claimed=0` as a then-state field, and
the draft names that field explicitly rather than letting
it read as a live objection); do-not-rerun-lane-A per the
edit review; "producer" scoped to U itself with c₀≠0
modulo the D0 reduction, not arbitrary factors or
denominator-2 divisors; the sparse u-height ≤1 combined
sentence correctly fenced behind the monic inventory;
K2a absent from STATUS/README/OBLIGATIONS/agents/plan
(grep count 0 in each at audit time), so "not yet
propagated" is accurate.

Fixes before quoting:

1. **Short form drops the cell bounds.** "a=2 sparse
   |c|≤2 dead as C19 producer (K2a, …, 129,319,824,
   hits=0)" violates the draft's own forbidden-overclaim
   rule ("'a=2 dead' without the cell bounds") if copied
   standalone; it is safe only where K2a is already
   defined. Restore bounds, e.g. "a=2 sparse |c|≤2 dead
   as C19 producer at deg13..18 w≤6 / deg5..12 w≤8 /
   deg1..4 dense (K2a, …)".
2. **Controls parenthetical over-attributes Φ₁₁.** The
   list "controls asserted pre-RESULT in both headers
   (… Φ₁₁ norm 13573979 nonsquare …)" implies both
   lanes ran it; per the headers Φ₁₁ is crack61-only
   (lane B's controls are planted 2Φ₁₄/2(y⁷−y⁶−1)/2y,
   a=3 scaling, a-drop mutation, root-vs-brute, scaled
   batch norm vs exact, base span). Move Φ₁₁ into the
   "crack61 additionally" clause. No effect on the
   kill: spec §6 joint conditions (both complete,
   deferred=[], unresolved=0, controls pass, no raising
   hit) are met as banked either way.
3. **Uncovered list should scope or extend.** "Uncovered
   territory, plainly: deg5..12 w9..12, deg13..18 w≥7,
   |c|≥3, a≥3" omits deg≥19 a=2 (the R3 unreduced
   territory spec §6 names as a remaining route).
   Either add "deg≥19" or scope the list to reduced
   deg≤18. Minor: the one-liner's `EXIT:0_x2_headers`
   can misread as two EXITs total; it is three EXIT:0
   runs across two headers (crack61 ×2 + lane B ×1).

## Ceilings — whole, before and after

Verified against both headers and spec §6: span stays
**5/6**, missing c5+c6=1 still missing, computed
kerDim=6 with **kerDimUpper=7, isoUsed=1, GRH=1**
(bnfcertify never run, per spec), **delta_paid=0,
closes=0**, C19/H2 open, landed C19 cond2 row
undisplaced, iso discharge / saturation / Coleman /
delta_class still owed. Draft claims no span progress —
"permanent shape-elimination, not progress on the span"
is the right register. Extension gate correctly shut:
hits=0, non-raising hits=0, exact_norm_pass=0/13 norm
survivors, so no type-(i) signal, and neither RESULT
supplies type (ii); K1a-alone and blanket-scan fences
copied accurately from spec §6. The fold licenses no
extension dispatch.

RESULT swarm116_k2a_fold_review audit_only=1 executed=0 draft=quotable_with_3_wording_fixes counts_verified=laneA79488304_laneB49831520_total129319824_incl_C_C0_strictAB129187888_C0_544_cells62_survivors_root15518_norm13_exact0 uncovered_verified=deg5_12_w9_12:193777664_deg13_18_w7:504456192 hashes_match=1 topdocs_K2a_count=0 fixes=short_form_restore_cell_bounds,Phi11_crack61_only,uncovered_add_deg19_or_scope_deg_le18 ceilings=span5/6_isoUsed1_kerDimUpper7_grh1 extension_gate=shut delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing structural — the draft pre-named
  its own traps (fold-only kill, C+C0 in the total,
  two-run completeness, suffixed crack99), so the audit
  was arithmetic plus three wording catches rather than
  reconstruction. The one real friction: the short form
  reintroduced exactly the unbounded "a=2 dead" phrasing
  the draft forbids two sections later. Rule: a draft's
  forbidden-overclaims list should be grep-checked
  against its own quotable lines before the fold is
  called quotable.
- Guessed: nothing load-bearing; every count re-derived
  from the closed form, hashes and top-doc absence
  checked directly. Neither search re-executed —
  banked RESULT+EXIT in the headers taken as the
  record, controls included.
- Rule that would help: quotable one-liners/short forms
  carry their cell bounds inline or an explicit
  "only where K2a is defined" tag, since short forms
  are precisely what gets copied into queues and
  ledgers without the defining paragraph.
