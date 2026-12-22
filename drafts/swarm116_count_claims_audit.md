# swarm116 — count/range claims audit (OAI 7, fence lines, paste ranges)

2026-12-21 ~15:48 PST. Light read-only audit; this note is the only
write. No edits to targets/sheets, no git, no Lean, no GHA/dispatch.
Scope: every swarm116 sheet asserting an OAI module/EXIT/sha count, a
label-draft fence line, or the t8 paste range (grep census at write
time: 96 `drafts/swarm116*.md`, tree moving under parallel lanes —
91 at audit start), re-measured against the artefacts themselves.
H2 OPEN, closes=0. Nothing here applies/dispatches/banks.

## Verdict: OAI = 7, fence = :40/:215, paste = :41–214. Three sheets assert the wrong numbers; the correction sheets are right

Ground truth, counted programmatically in-lane:

- `.github/workflows/heavy-slot.yml:33` description "Build OAI
  7-module closure"; `:89–95` = 7 sha256 lines; `:100` loop tokens =
  7 (`Cyclic/Cover Cyclic/Global Jets Cyclic/Local Jets/Valuation
  Jets/Algebra Jets/Cast`); sha-file set == loop set exactly
  (incl. `Cyclic/Local`, 4th in loop — built standalone). `:103`
  `timeout 1800` per module, `:104` echoes `OAI $m EXIT:0` per
  iteration, `set -e` at `:76`, log `slot-out/oai.log` (`:78`).
  A green oai=true run therefore emits **7× `OAI … EXIT:0` + 7 sha
  OK**; worst-case OAI wall = 7×1800 s = 210 min (alone > Q2's
  180-min job cap; +3600 s inner = 270 min before installs).
- `drafts/swarm110_coleman_labels_draft.md` (338 lines, sha256
  `4c4d13c7…24f0`): fence `:40`, `MAIN_LABELS = {` `:41`,
  `MAIN_DECISIONS = {` `:124`, closing `}` `:214`, closing fence
  `:215`; §1 header `:38` itself names the paste block. In-memory
  `ast.parse`: `:41–214` parses (6 + 5 = 11 keys, in order);
  `:42–214` = `IndentationError: unexpected indent` (drops the dict
  head); `:40–215` = SyntaxError (fences). Paste = **:41–214**
  (174 lines).
- Destination `drafts/gen_t8_promotion.py:150–164` (668 lines,
  sha256 `5acbd8f1…117b`): `MAIN_LABELS = {` `:150` … `}` `:164`,
  15 lines, exactly 11 `None`s (6 + 5); paste shifts the tail +159.
  Every sheet citing `:150–164` / 11 `None`s is correct on this.

## Sheet-by-sheet

Wrong as asserted (do not execute/quote these numbers):

- `swarm116_apply_order_risks.md` B2/B3 (`:39–57`, fixes `:198,202`,
  RESULT `:212`): "builds 6 modules", "7th sha-checked file
  `Cyclic/Local.lean` never built standalone", 6× EXIT, 6×1800
  (`:140`), fence at `:41`, paste `:42–214`. All refuted above —
  its own module list names 7. B2/B3 are false blockers.
- `swarm116_apply_order_amendments.md` (`:16,18,58–68,142,165–167,
  231`, RESULT `:235`, friction `:254`): copies both miscounts into
  the amended order (6× OAI + 7 sha, 6×1800, paste :42–214, fence
  :41/:215, "fix dispatch_queue Q2", `blockers_fixed=4`) and
  claims re-measurement of the wrong numbers. The genuinely new
  parts (bank `oai.log`, `oai_rev` pin, head check, py_compile,
  step 7.5, ledger) are unaffected.
- `swarm116_swarm117_brief.md` (`:89–90,138–140`): propagates both
  into the next swarm's brief (6× OAI "7× unsatisfiable", paste
  :42–214 "not :41, the fence"). Must be corrected before use, or
  swarm117 re-derives the same false blockers.

Correct as asserted:

- `swarm116_main_apply_order.md:51,115–116` (7× OAI, paste
  :41–214), `swarm116_dispatch_queue.md:66` (7×; do NOT mark
  superseded), `swarm116_next_critical.md:172` (7× + sha ×7),
  `swarm116_assembly_step4_prep.md:128` (7× + sha ×7),
  `swarm116_assembly_venue_prep.md:26–28` (7 modules, yml:103/150/
  152 all exact), `swarm116_workflow_amendments_draft.md:67`
  (7-module description in diff context, hunk anchor `-32` exact),
  `swarm116_coleman_t8_labels_prep.md:34,38` (paste 41–214, fence
  40/215, 174-for-15/+159 arithmetic exact),
  `swarm116_unapplied_fixes.md:17` (41–214 over :150–164, shas
  exact).
- `swarm116_amended_order_review.md` B2/B3 + corrections 1–3:
  correct on every count/range (7, 7×1800=210 min, fence :40/:215,
  paste :41–214, :42–214 IndentationError). One citation slip:
  `:36` and RESULT `line31_100` cite the 7-module description at
  yml `:31`; it is at `:33` (`:31` = timeout_minutes default
  `"120"`, `:32` = `oai:`). Cosmetic — no count depends on it —
  but a sheet whose rule is "cite counted artefacts" should not
  carry an off-by-two line cite into the fold.
- `swarm116_order_corrections_draft.md` (landed mid-audit): anchors
  re-verified exact (loop 7, sha :89–95, fence :40/:41/:214/:215);
  its FIND strings quote the wrong numbers only to replace them.
  Executing its corrections 1–3 (+ RESULT honesty fix) restores
  the amended order to artefact truth. Not verified here: that all
  15 FIND strings match the amendments file verbatim (its claim).

No other swarm116 sheet asserts an OAI count, fence line, or t8
paste range (remaining `oai=` mentions are dispatch flags, not
counts). Sheets quoting 6×/:42–214 solely to refute them
(amended review, corrections draft) are not errors.

## Consequence if uncorrected

Acceptance at 6× either rejects a green Q2 run (exact-match reading
→ duplicate re-dispatch) or is a meaningless floor (≥ reading);
paste :42–214 leaves `gen_t8_promotion.py` headless/syntactically
broken at commit E (py_compile preflight catches it, at the cost of
a diagnosis cycle); 6×1800 understates worst-case job-cap exposure
by 30 min. None of this touches math: closes=0 either way.

RESULT swarm116_count_claims_audit oai_modules=7_loop100_sha89_95_desc33_sets_equal green_emits=7xOAI_EXIT0_plus_7sha worst_7x1800_eq_210min_gt_Q2job180 fence=40_215 paste=41_214_parses_11keys paste42_214=IndentationError dest_gen150_164_11None_shift159 wrong_sheets=risks_B2B3,amendments,swarm117_brief correct_sheets=main_order,dispatch_queue,next_critical,assembly_step4,assembly_venue,workflow_amendments_draft,t8_labels_prep,unapplied_fixes,amended_review,order_corrections minor=amended_review_desc_cite31_vs_actual33 census=96_swarm116_md_tree_moving edits=0 git=0 lean_run=0 gha_run=0 closes=0 H2_open EXIT:0

## Friction footer

- Trouble: the two miscounts survived three sheets (risks →
  amendments → swarm117 brief) because each copied the previous
  sheet's prose — including a module list that visibly names 7
  items called 6 — and one friction footer claimed re-measurement
  of the wrong numbers. Rule: count/range claims in orders and
  briefs cite the counted artefact (loop token count, `grep -n`
  fence lines, parse both candidate ranges); reviewers recount from
  the file, never from the sheet, and a brief inheriting an order
  re-verifies its acceptance numbers before launch. Measure:
  acceptance counts matching emitting code = 100%; zero briefs
  launched carrying a refuted blocker.
- Trouble: census moved 91 → 96 swarm116 sheets during this audit,
  and the corrections draft landed mid-lane. Rule: audits state
  census + time and grep at write time, not start time. Measure:
  no audit verdict invalidated by a sheet landed during the audit.
- Guessed: nothing load-bearing. Measured in-lane: workflow loop
  tokens/sha lines/set equality/description line, label fence and
  dict-head lines, `ast.parse` of :41–214/:42–214/:40–215, gen
  :150–164 None/key counts and +159 shift, both file shas,
  7×1800 arithmetic, grep census of asserting sheets. Not
  verified: corrections-draft FIND verbatimness, any banked
  `oai.log` (no GHA in-lane), remote head/run state.
