# swarm116 K2a wording fixes — review

Light read-only audit 2026-12-21 of
`drafts/swarm116_k2a_wording_fixes.md` (5 FIND–REPLACE
pairs in 3 fixes) against target
`drafts/swarm116_k2a_fold_draft.md`, source review
`drafts/swarm116_k2a_fold_review.md`, spec §6, and the
crack61 / crack99_nonmonic_a2 headers. This note is the
only write; no edits, no git/Lean/GHA/CAS. Pairs were
applied in memory only to test the post-apply state.

## Verdict

**All 5 pairs verify; safe to apply as written, one
precision nit (3a, below).** Every FIND occurs exactly
once in the target, every REPLACE zero times before
applying, the five FIND spans are pairwise disjoint (so
order 1→3 is safe but not load-bearing), and the
simulated post-apply draft passes the note's own
residual checks: unbounded short form 0, old
`EXIT:0_x2_headers` 0, and the single surviving `Φ₁₁`
sits inside the "crack61 additionally" clause. Ceiling
token counts are identical before/after (span 5/6,
isoUsed=1, kerDimUpper=7, GRH=1/grh=1, delta_paid=0,
closes=0, extension_gate=shut, totals 129,319,824 /
129319824) — no count, ceiling, or gate wording moves.

## Pair by pair

1. **Short form bounds — correct.** FIND/REPLACE count
   1/0. Restored bounds (deg13..18 w≤6 / deg5..12 w≤8 /
   deg1..4 dense) match the lane cells and spec §6's
   canonical K2a sentence ("deg13..18 w≤6 and deg≤12
   w≤8 (dense deg≤4)"); w≤ for w1.. is spec's own
   shorthand. The other "dead as" in the draft (quotable
   paragraph) already carries its bounds in the following
   clauses, so no second unbounded instance remains.
2. **Φ₁₁ to crack61-only — correct.** FIND/REPLACE 1/0,
   equal length (pure move). `13573979`/`Phi11` occur in
   crack61.py only (header line 49, asserts 413–420),
   absent from crack99_nonmonic_a2.py, whose header
   controls are planted/a=3-scaling/a-drop/root-vs-brute/
   scaled-batch/base-span — consistent with the shared
   list as reworded ("a-factor mutation, screen-vs-brute"
   covers both lanes' variants; that compression
   predates this fix and is not introduced by it).
3a. **Uncovered += deg≥19 a=2 — correct, one nit.**
   FIND/REPLACE 1/0. Faithful to the review's "add
   deg≥19" option. Nit: spec §6 names the R3 unreduced
   route as **deg19..28**, so "deg≥19 a=2 (R3 unreduced
   territory)" slightly over-identifies the unbounded
   range with the named route; "deg19..28 a=2 (R3
   unreduced territory)" would be exact. Not
   load-bearing — deg>28 a=2 is certainly not covered
   by K2a either way, and the sentence claims no price
   or licence — but worth the two characters if main is
   editing anyway. The review's own wording has the
   same looseness; the fix did not introduce it.
3b. **RESULT-token echo — correct and needed.**
   FIND/REPLACE 1/0; `deg_ge19_a2` inserted in the same
   position as in the sentence, keeping sentence and
   one-liner consistent. (If 3a is tightened to
   deg19..28, echo as `deg19_28_a2` here.)
3c. **EXIT token — correct.** FIND/REPLACE 1/0 (trailing
   backtick included, still unique). Three EXIT:0 runs
   across two headers verified: crack61 header "two
   light runs … EXIT:0 both" (runs=2 in its RESULT),
   crack99_nonmonic_a2 one run EXIT:0. New token
   `EXIT:0_x3_runs_across_2_headers` says exactly that.
   The fixes note already flags the parser-shape risk;
   grep shows the old token only in the draft one-liner
   and these audit notes, so nothing downstream in-repo
   parses it yet.

## Post-apply check, pre-run in memory

Simulated apply of all five pairs in order: each FIND
1→0, each REPLACE 0→1, residuals as in the verdict.
Whoever applies for real should still run the note's
grep residuals on the written file, since this audit
did not touch it.

RESULT swarm116_k2a_wording_review audit_only=1 executed=0 pairs_verified=5/5 find_count1_each=1 replace_count0_before=1 spans_disjoint=1 simulated_residuals=0 ceilings_unchanged=span5/6_isoUsed1_kerDimUpper7_grh1_gate_shut nit=3a_deg_ge19_vs_spec_deg19_28_R3_range delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing structural; the fixes note's
  FIND strings were exact and unique as claimed, so
  verification was mechanical (count, disjointness,
  in-memory apply) plus header/spec spot-checks. The
  one judgement call is the 3a nit: deg≥19 is the
  review's wording, deg19..28 is the spec's — flagged
  rather than silently "corrected", since changing it
  also changes the 3b token.
- Guessed: nothing load-bearing; Φ₁₁ attribution and
  the 3-runs/2-headers EXIT count checked in the
  headers directly, bounds checked against spec §6.
  Neither search re-executed.
- Rule that would help: when a fix quotes a territory
  range, copy the range from the spec that names the
  route (deg19..28), not from the review's shorthand
  (deg≥19) — shorthand drifts wider each hop.
