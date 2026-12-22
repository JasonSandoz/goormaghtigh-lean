# swarm116 — review of swarm117 brief fixes F1–F8

2026-12-21 ~15:49 PST. Light read-only audit; this note is the
only write. No edits to the brief/fixes, no git, no Lean, no
GHA. H2 OPEN, closes=0, delta_paid=0. Nothing applied/banked.
Subject: `drafts/swarm116_swarm117_brief_fixes.md` (F1–F8)
against live `drafts/swarm116_swarm117_brief.md` and source
`drafts/swarm116_amended_order_review.md` corrections 1–6.

## Verdict: F1–F8 verified, apply as-is; uncovered list accurate

Independently re-measured in-lane (scripted parse of the
fixes file's FIND/REPLACE text blocks, in-memory simulation
only — brief on disk untouched):

- **FIND uniqueness: 8/8 find_count=1** in the live brief
  (F1 sources header, F2 Lane M intro, F3 step-1 acceptance,
  F4 step-6 truncation, F5 step-7 paste, F6 step-9
  superseded, F7 RESULT token, F8 friction). No FIND is a
  substring of another; no REPLACE text pre-exists in the
  brief. Apply in any order is sound.
- **Post-simulation scoped greps match the fixes note's
  claims exactly:** `6× OAI EXIT:0` 1→0, `unsatisfiable`
  1→0, `labels_draft.md:42` 1→0; `7× OAI EXIT:0` 0→2
  (F1+F3), `:41–214` 0→4. Bare `6×` (3) / `:42–214` (4)
  survive only inside explicitly-refuted-claim sentences
  (F1/F5/F6/F8) — blanket-zero grep would false-fail, as
  the note warns; scoped patterns are the right check.
- **Underlying claims spot-verified, not copied:**
  `.github/workflows/heavy-slot.yml` description "Build OAI
  7-module closure", sha256 block 7 lines, build loop 7
  tokens incl. `Cyclic/Local` standalone emitting
  `OAI Cyclic/Local EXIT:0` — 7× is correct, 6× refuted.
  `drafts/swarm110_coleman_labels_draft.md`: fence :40,
  `MAIN_LABELS = {` :41, `}` :214, fence :215 — paste
  :41–214 correct.
- **Governing-verb sweep of the brief:** every
  govern/verbatim/superseded mention is either fixed
  (F1/F2/F6/F8) or benign (RESULT/log banking verbatim,
  wrapper verbatim, crack-machinery verbatim, territory
  stamps verbatim). No unqualified "amendments govern /
  execute verbatim" survives simulation: F1's surviving
  "amendments govern where they differ EXCEPT…" and F2's
  "verbatim EXCEPT the B2/B3 restorations…" are qualified
  in the same sentence. One cosmetic survivor: friction
  rule "names which version of any amended order governs"
  (brief :305) doesn't name the review — true as corrected,
  no execution risk; optional F9, not required.
- **Correction coverage vs review 1–6:** 1→F1/F3, 2→F2/F4,
  3→F5, 5→F6 all covered; 4 (step 7.5 G paths) and 6
  (keep-unchanged) correctly NOT in F1–F8. F7 (RESULT token)
  is extra hygiene beyond the review, harmless and unique.

## Uncovered items — fixes note's list confirmed complete

Each re-checked against the live brief text; all still owed,
none silently fixed or newly introduced by F1–F8:

1. **Correction 4 / B4:** step 7.5 still only "commit exact
   paths" — `drafts/gen_t8_promotion.py` itself, fused file,
   interface paths unnamed; G-stacks-on-E and labels-at-H2
   verification unstated. Main must supply before step 7.5.
2. **Amendment 6 residual:** brief step 0 says seed ledger
   "from per-run inspection" but the `--limit 50` window
   risk / per-run fields from the amendments are neither
   restated nor fixed in the brief — main-held at step 0.
3. **Amendment 7 residual:** step 5 "Forward dispatch-facing
   sha quotes only, files named exactly in commit D" —
   forward-quote set still deferred, not enumerated.
4. **B1 residual:** brief carries 18273 → 18282 B pin
   (step 5); indent ambiguity / compilation unverified —
   main checks byte count at apply, per note.
5. Keep-unchanged set (B1, ledger, oai.log, C1 900/60,
   head-confirms, enumerated F, Jason flags) untouched by
   F1–F8 simulation diff — confirmed, diff regions are
   exactly the 8 named.

## Two minor flags for main (neither blocks applying F1–F8)

- **F4 timing:** the 7×1800=210 min > 180-min job-cap
  arithmetic is inserted at step 6's truncation rule, but
  Q2 (the run it constrains) dispatches at step 1. An
  executor reading the whole brief first is fine; a strictly
  sequential executor records the truncation rule after Q2
  is already dispatched. Main: read/apply F4 before step 1
  dispatch, or accept brief-read-first as the contract.
- **F2 scope wording:** Lane M intro covers steps 0–6 but
  F2's exception list cites the step-7 paste (Lane M2).
  Correct as a governing statement, slightly out of lane
  scope; F5 fixes step 7 itself, so no execution risk.

RESULT swarm116_swarm117_fixes_review verdict=F1_F8_verified_apply_as_is find_uniqueness=8of8_count1_no_overlap_no_replace_preexists post_sim_scoped_greps_match_note underlying_7modules_and_fence40_41_214_spot_verified governing_sweep_no_unqualified_survivor uncovered_confirmed=step7.5_G_paths,ledger_limit50,forward_quote_set,B1_indent_pin flags=F4_arithmetic_at_step6_but_Q2_dispatches_step1,F2_cites_step7_from_laneM brief_edited=0 edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: verifying verbatim FIND-REPLACE sets by eye
  invites exactly the miscount class that created B2/B3.
  Rule: parse the fix note's FIND/REPLACE blocks and
  simulate in memory (count=1, no overlap, scoped residual
  greps) before main applies; never eyeball uniqueness.
  Measure: every fix-set note ships with a simulation
  result a reviewer can re-run in one script.
- Trouble: F4's correct arithmetic lands downstream of the
  dispatch it constrains. Rule: a correction's insert point
  must precede the first step that executes the corrected
  quantity, not merely sit near a related rule. Measure:
  zero corrections first readable after their dispatch step.
- Guessed: nothing load-bearing. Measured in-lane: scripted
  FIND/REPLACE parse + simulation + greps, workflow
  description/sha/loop, label fence lines, governing-verb
  sweep, uncovered items vs live brief text. Not verified:
  remote head/run state, compilation of anything, amendments
  file itself beyond the review's account of it.
