# swarm116 — review of Coleman acceptance fixes drop-in

Date: 2026-12-21. Light read-only audit; this note is the only write.
No edit/git/Lean/GHA/CAS run. Reviewed:
`drafts/swarm116_coleman_acceptance_fixes.md` §1 drop-in + §2 line
fixes against governing sheets — `swarm116_coleman_decision_review.md`
§3, `swarm116_apply_order_amendments.md` steps 0/5/6/7/7.5/8,
`swarm116_dispatch_queue.md` Q5 + universal preconditions,
`swarm116_coleman_fix_decision.md` §§1A/2/3,
`swarm116_main_apply_order.md` step 5/8 + commit table,
`swarm116_coleman_fused_prep.md` §§2–6. Target re-verified this slot:
`drafts/ColemanTrueAnnihilator.lean` 428 lines, 18273 bytes, sha256
`bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`,
`rcases Nat.le_or_lt …` at :313, `checked` :314, `tail_beats` :315,
0 `^import`, sole `rcases` hit, 0 `rintro/obtain/norm_num/ℕ/ℤ/ℚ/
sorry/admit/axiom/native_decide`, 11 `theorem`s (incl.
`gate_dominance`). H2 OPEN, `true_ann=0`, promotions=0, closes=0;
nothing here discharges any curve/disk/row/delta.

## Verdict

**Drop-in UPHELD on both acceptance defects + stale sibling; paste
only with the three insertions in §2 below.** No wrong bytes, timing,
sha-scope, caps, or acceptance evidence found (§1). But judged by the
fixes sheet's own standard (single paste-ready acceptance text), the
drop-in silently drops three governing gate details that a main
following §3 alone would miss. All three are omissions, not
contradictions — the heading's "amendments/Q5 govern timing" does not
cover them, since they are content gates, not timing.

## 1. Verified correct (re-derived this slot)

- **Bytes/arithmetic.** In-memory simulation of the §1A swap on the
  current file: old block occurs exactly once; result 428 lines,
  18282 bytes (+9). Drop-in item 1 (313–315 not 313–316, zero imports,
  grep set) matches decision §1A/§3 and amendments step 5 exactly.
  (Simulated post-patch sha256 `9d0402ed…9b8666` — cross-check only;
  main still recomputes after applying, per item 1.)
- **Defect 1 (sha scope) fixed.** Item 1 + §2 §1A-sentence replacement:
  forward dispatch-facing quotes only, files named exactly in commit D
  and enumerated in the commit message, historical sheets keep
  `bea56a38…`, old-sha checks void. Verbatim-consistent with
  amendments step 5. File-wide grep of the decision sheet confirms
  §1A :51–52 was the only other overbroad sha sentence (§3.1 :163 is
  replaced by the drop-in; header/RESULT quotes are provenance).
  Count note: `bea56a38` now in 15 `drafts/*.md` incl. the fixes
  sheet itself (author's "13" was correct at writing; a later sheet
  landed after) — drift confirms enumeration must happen at commit D,
  as the drop-in requires, not from any sheet's count.
- **Defect 2 (dispatch hold) fixed.** Item 2 order — commit D →
  step-6 push train → **HELD** → step 7 labels → step 7.5 commit G +
  push + H2 + `ls-remote` + step-0 dedupe re-run + caps pinned in
  writing → step 8 fused + separate interface slots at H2, own EXIT:0
  each, verdicts never folded, interface sha = post-step-5 sha,
  standalone-copy sha-equality/recorded-diff, later byte change
  re-owes check, no CAS re-export — matches amendments 5/6/7.5/8 and
  Q5 sequence B→C. "Applying early safe, dispatching on this sheet
  breaks Q5 hold/dedupe" is the correct resolution.
- **Caps.** 600/30 precedent-not-frozen, pin at 7.5 (amendments) not
  at dispatch (queue Q5's looser wording correctly tightened),
  prec=10/guard=15 frozen, raise = Jason: matches amendments 7.5,
  Q5, fused-prep §6.
- **Acceptance evidence.** Item 3: `--ref
  Goormaghtigh.goormaghtigh_conjecture.R1.H2`, kind=lean, target,
  oai=false, caps recorded with inputs; kind=lean emits no RESULT,
  accept banked `slot.log` EXIT:0+RSS+head=H2+target, head-blob sha =
  post-patch sha, main writes RESULT after banking. Matches
  amendments step 0 + queue universal preconditions. EXIT:1
  diagnostic (:63 / :313–315 / new defect, STOP, verbatim line, do
  not stack import) matches decision §2/§1B.
- **Axioms/mutations skeleton + ceiling.** Item 4 scratch-only,
  print-count=name-count, diff=added-lines-only, 11 interface
  theorems (count verified), none/propext-only, `gate_dominance` no
  axioms, STOP on `sorryAx`/`Lean.ofReduceBool`/beyond-pre-stated;
  item 5 interface-only ceiling, `true_ann`/`delta_paid`/promotions
  +0, annotate-don't-edit. Consistent with decision §3.3–4,
  amendments step 8 D/E.
- **Stale sibling (§2).** Quoted main_apply_order step-5 text verified
  verbatim (:84–90: `313–316`, `cases Nat.le_or_lt …` unswapped
  branches, option (b) RCases import, "grep-update every quote",
  "+ each quote-bearing file main touches"); corrected bytes =
  amendments step 5 / decision §1A, boundary `m = H` → `checked`.
  Banner text given. §3 "what did not change" is accurate.

## 2. Completeness gaps — exact insertions before paste

1. **Step 7 gate understated (item 2).** Drop-in: "step 7 t8 labels
   flip (11 texts, main math review is the gate, `labels_missing=0`
   is presence-only)". Governing step 7/Q5/fused-prep §0 also require
   rKnown fold + OBLIGATIONS rows and the flip state
   `lean_fused_ready=1 labels_missing=0` with pins unchanged (partial
   flip = STOP). A §3-only main could flip labels, skip
   rKnown/OBLIGATIONS, and proceed to 7.5. Insert after "presence-only)":
   `+ rKnown fold + OBLIGATIONS rows (amendments step 7 paths);
   gate state lean_fused_ready=1, labels_missing=0, pins unchanged,
   partial flip = STOP`.
2. **Step 7.5 content pins dropped (item 2).** Amendments 7.5/Q5:
   FORBIDDEN-scan scope pinned naming which export artefacts are
   inputs at which shas, fused field + two package terms named.
   Drop-in's "emit_fused() replace-stub + fused emission" omits both
   (replace-stub itself is a correct improvement on amendments'
   wording — it implies the generator file is in commit G's paths).
   Insert after "fused emission": `with FORBIDDEN-scan scope pinned
   (input artefacts at named shas) and fused field + two package
   terms named`.
3. **Fused slot + Step D underspecified (items 3–4).** Item 3 gives
   acceptance evidence for the interface slot only; fused slot
   (fused-prep §2: slot.log head/target/Lean 4.34.1/elapsed/EXIT:0/
   RSS, EXIT≠0 = fix-or-STOP, no identical-shape retry, no prec/guard
   raise workaround) is absent. Item 4's single "scratch copy" spans
   two files (11 interface theorems vs fused targets per fused-prep
   §3) and "original sha re-verified" doesn't say emitted-file sha;
   expected `MUT_EXIT:1` each / `MUT_EXIT:0` = shape defect, reprice
   (fused-prep §4) is unstated. Insert in item 3 after the EXIT:1
   sentence: `Fused slot acceptance per fused-prep §2 (own banked
   slot.log head/target/elapsed/EXIT:0/RSS; EXIT≠0 fix-or-STOP, no
   identical-shape retry).` And in item 4 replace "scratch `#print
   axioms` (scratch copy only" with "scratch `#print axioms` (separate
   scratch copy per file — interface and fused — never in either
   checked/emitted file" and append: `Each mutation expected
   MUT_EXIT:1; any MUT_EXIT:0 = logged shape defect, reprice before
   quoting; "original sha" = emitted fused file sha.`

## 3. Minor residuals (note at fold, not paste blockers)

- Main_apply_order commit-table row D (:152, "+ `bea56a38…`-quote
  files touched") is the same stale open-ended scope; §2 banners
  step 5 only. Banner/fix the table row in the same fold. Likewise
  decision §3 banner text is not given verbatim (step-5 banner is);
  main composes it if the drop-in isn't pasted in the same commit.
- Item 1 "`git diff` = lines 313–315 exactly" should read
  `git diff -- drafts/ColemanTrueAnnihilator.lean` — forward-quote
  edits in the same tree otherwise pollute the check.
- "Any raise = Jason" (item 2) has no stated baseline: pinning above
  the 600/30 precedent at 7.5 is arguably main's pin (fused-prep §6)
  vs a raise (Q5). State at pin time which; do not let the drop-in
  silently decide it.
- Naming collision inherited from governing sheets: commit D (item 2)
  vs Step D axioms/mutations (item 4). Rename item 4 "Step D
  (fused-prep D1/D2; not commit D)" at paste.
- Late-apply branch unhandled everywhere (governing sheets included):
  if commit D lands after the step-6 train has pushed, item 2's
  "push in the step-6 train" needs a recorded deviation + fresh
  head-confirm/dedupe. Not a drop-in defect vs governing text.
- Item 5 ceiling is interface-only; fused PASS ceiling wording
  (fused-prep §5, docs same turn) is not restated — safe direction
  (under-claim), but main must not quote item 5 as the fused ceiling.

RESULT swarm116_coleman_acceptance_review target=drafts/ColemanTrueAnnihilator.lean lines=428 bytes=18273 sha256=bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf verdict=drop_in_upheld_both_defects_and_stale_sibling_paste_with_3_insertions verified=bytes_428_18282_plus9_simulated,sha_scope_forward_only_commitD_named,dispatch_held_steps7_7.5_8_H2_lsremote_dedupe,caps_600_30_precedent_pin_at_7.5_prec10_guard15,acceptance_slot.log_EXIT_RSS_headH2_target_no_RESULT,axioms_11_theorems_none_propext,ceiling_interface_only gaps=3_step7_rKnown_OBLIGATIONS_lean_fused_ready,step7.5_FORBIDDEN_scan_fused_field_two_terms,fused_slot_acceptance_and_MUT_EXIT1_emitted_sha minor=table_rowD_unbannered,git_diff_pathspec,cap_raise_baseline,commitD_vs_stepD_name,late_apply_branch true_ann=0 promotions=0 closes=0 H2_open lean_run=0 EXIT:0

## Friction footer

- Trouble: each review round fixes the previous sheet's acceptance
  text by reference to governing sheets, but the paste-ready block
  still compresses gates (step 7, 7.5, fused C/D) below governing
  strength — compression is where rKnown/OBLIGATIONS, FORBIDDEN-scan
  pin, and MUT_EXIT expectation fell out. Rule: a drop-in acceptance
  block is diffed clause-by-clause against every governing gate it
  cites before paste; each governing clause is either present,
  inserted, or explicitly deferred by sheet+section in the block.
  Measure = zero governing gate clauses absent-and-undeferred in the
  pasted text.
- Trouble: stale text survives in summary tables after the step it
  summarises is bannered (main_apply_order row D). Rule: banner/fix
  sweeps grep the whole file for the stale phrase class
  (`quote-bearing|quote files touched|every .* quote`), not just the
  step body. Measure = grep clean outside bannered/provenance text.
- Guessed: nothing mathematical; that main prefers paste-with-
  insertions over banner-only (exact insertion text given either
  way). Measured/read this slot: target sha/lines/bytes/greps/
  theorem count, in-memory patch simulation (+9 B, 428 lines),
  fixes §§1–3, decision §§1A/2/3, decision-review §3, amendments
  steps 0/5/6/7/7.5/8, queue Q5 + universal preconditions,
  main_apply_order step 5/8 + table, fused-prep §§0–6,
  `bea56a38` in 15 drafts/*.md (count only). Not verified:
  compilation, pushed state, run dedupe, forward/historical split of
  quote files (main's commit-D enumeration).
