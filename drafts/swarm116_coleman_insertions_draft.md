# swarm116 — Coleman acceptance: exact insertion text for the 3 review gaps

Date: 2026-12-21. Light read-only audit; this note is the only write.
No edit/git/Lean/GHA/CAS run. Source:
`drafts/swarm116_coleman_acceptance_review.md` §2 (3 completeness gaps
in the drop-in at `drafts/swarm116_coleman_acceptance_fixes.md` §1).
Target re-verified this slot, unchanged:
`drafts/ColemanTrueAnnihilator.lean`, 428 lines, 18273 bytes, sha256
`bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`.
H2 OPEN, `true_ann=0`, promotions=0, closes=0; nothing here discharges
any curve/disk/row/delta. §1 gives each insertion with its anchor
(each anchor verified to occur exactly once in the fixes sheet §1
block this slot); §2 is the full §3 block with all three insertions
already spliced, so main pastes one block and does no manual splicing.
Review §3 minor residuals are NOT folded in (see §3 below).

## 1. The three insertions (anchor → exact text)

### Gap 1 — step 7 gate (item 2)

Anchor (end of the step-7 clause): `` `labels_missing=0` is
presence-only) `` — insert immediately after `presence-only)`,
before ` → step 7.5`:

```
 + rKnown fold + OBLIGATIONS rows (amendments step 7 paths:
`drafts/gen_t8_promotion.py`, `OBLIGATIONS.md`, rKnown/adoption
files named, no "as created"); gate state
`lean_fused_ready=1 labels_missing=0`, pins unchanged, partial
flip = STOP
```

Governing: amendments step 7 (paths, presence-only), fused-prep §0 /
queue Q5 (rKnown fold + OBLIGATIONS rows, flip state, pins unchanged,
partial flip = STOP).

### Gap 2 — step 7.5 content pins (item 2)

Anchor: `` (`emit_fused()` replace-stub + fused emission `` — insert
immediately after `fused emission`, before ` + any interface`:

```
 with FORBIDDEN-scan scope pinned (which export artefacts are
inputs at which shas) and fused field + two package terms named
```

Governing: amendments step 7.5, queue Q5 sequence B. (Replace-stub
wording already in the drop-in is retained; it implies the generator
file is in commit G's exact paths.)

### Gap 3a — fused slot acceptance (item 3)

Anchor: end of item 3, `do not stack the import.` — append:

```
 Fused slot acceptance (step 8, fused-prep §2): target
`drafts/h2_coleman_t8_promotion.lean`, same `--ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2`, `kind=lean`,
`oai=false`, caps as pinned at step 7.5; accept only its own banked
`slot.log` verbatim showing head=H2 + target + Lean 4.34.1 + elapsed
+ EXIT:0 + RSS. EXIT≠0 = fix-or-STOP at this shape; no
identical-shape retry, no prec/guard raise as a workaround.
```

Governing: fused-prep §2 (slot.log contents, kill criteria). The
review's shorter insertion omitted the target name and the
prec/guard-raise clause; both are restored here from fused-prep §2 —
flagged so main can see the one place this draft exceeds the review's
verbatim text.

### Gap 3b — Step D two-file scratch + MUT_EXIT expectation (item 4)

Anchor 1: `scratch `#print axioms` (scratch copy only, never in the
checked file;` — replace with:

```
scratch `#print axioms` (separate scratch copy per file —
interface and fused — never in either checked/emitted file;
```

Anchor 2: end of item 4, `original sha re-verified unchanged.` —
append:

```
 Each mutation expected `MUT_EXIT:1` (Lean rejects); any
`MUT_EXIT:0` = logged shape defect, reprice before quoting, never
silently drop the mutation. "Original sha" = the emitted fused
file sha, re-verified unchanged after the run.
```

Governing: fused-prep §3 (scratch = emitted file + appended prints,
never in the emitted file), §4 (expected MUT_EXIT:1, MUT_EXIT:0 =
shape defect/reprice, original emitted sha unchanged).

## 2. Full §3 block, insertions spliced (main pastes this verbatim)

Replaces `swarm116_coleman_fix_decision.md` §3 items 1–4 in full.
Identical to fixes §1 except the three insertions above (marked
nowhere in the block — this is the clean paste text; §1 is the diff).

```markdown
## 3. Acceptance (main runs; none run here) — CORRECTED, supersedes
the original §3 per `swarm116_coleman_decision_review.md` §3;
amendments steps 5/7.5/8 and dispatch-queue Q5 govern timing.

1. Apply §1A only. `git diff` = lines 313–315 exactly (not 313–316),
   428 lines, 18282 bytes, zero imports preserved, nothing else
   byte-changes. Recompute sha256. Sha-quote updates: FORWARD
   dispatch-facing quotes only, in files named exactly in commit D
   and enumerated in the commit message — no open-ended "every
   `bea56a38…` quote" / "each file main touches". Historical audit
   sheets keep `bea56a38…` as written (provenance); checks of the
   old sha are void for the new bytes. Greps:
   `rcases|rintro|obtain|norm_num|ℕ|ℤ` clean, `^import` empty,
   `sorry|admit|axiom|native_decide` clean.
2. Commit D path-scoped (`drafts/ColemanTrueAnnihilator.lean` + the
   named forward-quote files only) and push in the amendments
   step-6 train. **Dispatch is HELD — commit/push does not authorise
   dispatch.** Applying early is safe; dispatching on this sheet's
   authority alone breaks the Q5 hold and pollutes dedupe. Gate, in
   order: step 7 t8 labels flip (11 texts, main math review is the
   gate, `labels_missing=0` is presence-only) + rKnown fold +
   OBLIGATIONS rows (amendments step 7 paths:
   `drafts/gen_t8_promotion.py`, `OBLIGATIONS.md`, rKnown/adoption
   files named, no "as created"); gate state
   `lean_fused_ready=1 labels_missing=0`, pins unchanged, partial
   flip = STOP → step 7.5 commit G (`emit_fused()` replace-stub +
   fused emission with FORBIDDEN-scan scope pinned (which export
   artefacts are inputs at which shas) and fused field + two
   package terms named + any interface byte change, exact paths),
   push, record head H2, confirm `ls-remote` = H2, re-run step-0
   ledger dedupe, pin Coleman Lean inner/job caps in writing
   (600/30 is precedent, not frozen; prec=10/guard=15 frozen; any
   raise = Jason) → step 8 only then: fused Lean slot + SEPARATE
   interface slot at H2, own EXIT:0 each, verdicts never folded;
   interface sha = post-step-5 sha, not `bea56a38…`; if
   standalone-copy is the build mechanism, require sha-equality or
   a recorded diff between the fused copy and the interface file
   at dispatch, so the interface EXIT:0 binds the bytes the fused
   slot consumed. Any later interface byte change re-owes the
   check. No CAS re-export authorised.
3. Interface dispatch (step 8, main): `--ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2`, `kind=lean`,
   `target=drafts/ColemanTrueAnnihilator.lean`, `oai=false`, caps as
   pinned at step 7.5 and recorded with the dispatch inputs.
   kind=lean emits no RESULT: accept only banked `slot.log` verbatim
   showing EXIT:0 + RSS + head=H2 + target, head-blob sha256 =
   post-patch sha, dispatch inputs recorded next to the log; main
   writes the RESULT line after banking, never expects one in
   `slot.log`. EXIT:1 → §2 diagnostic (error line distinguishes
   :63 instance refutation / :313–315 rcases-spec refutation / new
   defect), STOP, report the line verbatim; do not stack the import.
   Fused slot acceptance (step 8, fused-prep §2): target
   `drafts/h2_coleman_t8_promotion.lean`, same `--ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2`, `kind=lean`,
   `oai=false`, caps as pinned at step 7.5; accept only its own
   banked `slot.log` verbatim showing head=H2 + target + Lean
   4.34.1 + elapsed + EXIT:0 + RSS. EXIT≠0 = fix-or-STOP at this
   shape; no identical-shape retry, no prec/guard raise as a
   workaround.
4. Step D, after both step-8 slots pass: scratch `#print axioms`
   (separate scratch copy per file — interface and fused — never in
   either checked/emitted file; print count = name count, diff =
   added lines only) on the 11 interface theorems plus the fused
   targets per fused-prep §3; expect none/propext-only per theorem,
   `gate_dominance` no axioms. STOP on `sorryAx`,
   `Lean.ofReduceBool`, or any axiom beyond the pre-stated set. Then
   the 10 binding mutations (fused-prep §4), per-mutation MUT_EXIT
   quoted, original sha re-verified unchanged. Each mutation
   expected `MUT_EXIT:1` (Lean rejects); any `MUT_EXIT:0` = logged
   shape defect, reprice before quoting, never silently drop the
   mutation. "Original sha" = the emitted fused file sha,
   re-verified unchanged after the run.
5. On PASS: interface checked-at-new-sha only; `true_ann`,
   `delta_paid`, promotions move by 0. Annotate in docs, do not edit
   checked bytes (any header/byte edit re-owes the check).
```

## 3. Not folded in (review §3 minors — main's call at paste)

Main_apply_order commit-table row D banner, `git diff -- <path>`
pathspec in item 1, cap-raise baseline statement at pin time,
commit-D vs Step-D rename in item 4, late-apply deviation branch,
fused PASS ceiling (fused-prep §5) restatement. None is a paste
blocker per the review; adding them here would exceed the 3-gap
brief and blur the diff in §1.

RESULT swarm116_coleman_insertions_draft target=drafts/ColemanTrueAnnihilator.lean lines=428 bytes=18273 sha256=bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf insertions=3_gap1_step7_rKnown_OBLIGATIONS_lean_fused_ready1_pins_unchanged_partial_STOP,gap2_step7.5_FORBIDDEN_scan_scope_fused_field_two_package_terms,gap3_fused_slot_acceptance_slot.log_head_target_Lean4.34.1_elapsed_EXIT_RSS_fix_or_STOP_no_identical_retry_no_prec_guard_raise_plus_separate_scratch_per_file_MUT_EXIT1_expected_MUT_EXIT0_shape_defect_emitted_sha anchors_verified_unique=5 full_block_spliced=1 exceeds_review_verbatim=gap3a_target_name_and_prec_guard_clause_from_fused_prep2 minors_not_folded=6 true_ann=0 promotions=0 closes=0 H2_open lean_run=0 EXIT:0

## Friction footer

- Trouble: the review already contained exact insertion text, so a
  third sheet risked being a copy; value added here is only the
  pre-spliced full block + anchor-uniqueness check + one flagged
  restoration (gap 3a). Rule: when a review gives exact insertions,
  the follow-up deliverable is the spliced paste block with anchors
  machine-checked unique, not a re-quotation of the insertions.
  Measure = main pastes with zero manual splicing decisions.
- Trouble: review's gap-3 insertion was itself compressed vs
  fused-prep §2 (no target name, no prec/guard-raise clause) — the
  same compression failure the review flagged in the drop-in,
  one level up. Rule: insertion text is diffed against the governing
  section, not just against the review that proposed it; deviations
  from the review's verbatim text are flagged inline. Measure =
  zero governing clauses absent from spliced block without a flag.
- Guessed: nothing mathematical; that main prefers one spliced
  block over applying three insertions by hand. Measured/read this
  slot: target sha/lines/bytes, review §2–3, fixes §1, amendments
  steps 7/7.5/8, queue Q5, fused-prep §§0/2/3/4, anchor counts in
  fixes sheet (5 anchors, each exactly once). Not verified:
  compilation, pushed state, run dedupe, forward/historical split
  of quote files (main's commit-D enumeration).
