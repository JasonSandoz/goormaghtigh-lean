# swarm116 — Coleman acceptance fixes: exact corrected text

Date: 2026-12-21. Light read-only audit; this note is the only write.
No edit/git/Lean/GHA/CAS run by author. Source defects:
`drafts/swarm116_coleman_decision_review.md` §3 (2 acceptance defects
+ 1 stale sibling line). Governing sheets:
`drafts/swarm116_apply_order_amendments.md` steps 0/5/6/7.5/8,
`drafts/swarm116_dispatch_queue.md` Q5. Target re-verified this slot,
unchanged: `drafts/ColemanTrueAnnihilator.lean`, 428 lines, 18273
bytes, sha256
`bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`,
`rcases Nat.le_or_lt …` still at :313–315. H2 OPEN, `true_ann=0`,
promotions=0, closes=0; nothing here discharges any
curve/disk/row/delta. The §1A core `Nat.lt_or_ge` swap itself is
upheld and unchanged — only acceptance wording is corrected below.

## 1. Drop-in replacement for decision §3 (verbatim, main pastes)

Replace `swarm116_coleman_fix_decision.md` §3 items 1–4 in full with:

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
   gate, `labels_missing=0` is presence-only) → step 7.5 commit G
   (`emit_fused()` replace-stub + fused emission + any interface
   byte change, exact paths), push, record head H2, confirm
   `ls-remote` = H2, re-run step-0 ledger dedupe, pin Coleman Lean
   inner/job caps in writing (600/30 is precedent, not frozen;
   prec=10/guard=15 frozen; any raise = Jason) → step 8 only then:
   fused Lean slot + SEPARATE interface slot at H2, own EXIT:0
   each, verdicts never folded; interface sha = post-step-5 sha,
   not `bea56a38…`; if standalone-copy is the build mechanism,
   require sha-equality or a recorded diff between the fused copy
   and the interface file at dispatch, so the interface EXIT:0
   binds the bytes the fused slot consumed. Any later interface
   byte change re-owes the check. No CAS re-export authorised.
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
4. Step D, after both step-8 slots pass: scratch `#print axioms`
   (scratch copy only, never in the checked file; print count =
   name count, diff = added lines only) on the 11 interface
   theorems plus the fused targets per fused-prep §3; expect
   none/propext-only per theorem, `gate_dominance` no axioms. STOP
   on `sorryAx`, `Lean.ofReduceBool`, or any axiom beyond the
   pre-stated set. Then the 10 binding mutations (fused-prep §4),
   per-mutation MUT_EXIT quoted, original sha re-verified unchanged.
5. On PASS: interface checked-at-new-sha only; `true_ann`,
   `delta_paid`, promotions move by 0. Annotate in docs, do not edit
   checked bytes (any header/byte edit re-owes the check).
```

## 2. Two further exact line fixes (same defects, other locations)

- Decision §1A bullet, sentence "New sha256 must be recomputed by
  main after applying and quoted everywhere `bea56a38…` appears
  before dispatch" — replace with: "New sha256 must be recomputed
  by main after applying and quoted in the forward dispatch-facing
  files named exactly in commit D (historical audit sheets keep
  `bea56a38…` as provenance; §3 item 1 governs)."
- `swarm116_main_apply_order.md` step 5 option (a) (stale sibling,
  review §3.3): the text `cases Nat.le_or_lt … with | inl h =>
  exact c2.checked m hm h | inr h => exact c2.tail_beats m h` and
  "grep-update every `bea56a38…` quote" / paths "+ each
  quote-bearing file main touches" are SUPERSEDED. Exact corrected
  step-5 bytes are amendments step 5 / decision §1A:
  `cases Nat.lt_or_ge (tailHorizon p V) m with | inl h => exact
  c2.tail_beats m h | inr h => exact c2.checked m hm h` (lines
  313–315 only, swapped argument AND branch order, boundary `m = H`
  routes to `checked`), sha-quotes forward-only in commit-D-named
  files. Until main folds it, banner step 5 in place:
  `> SUPERSEDED by swarm116_apply_order_amendments.md step 5 — do
  not apply from this text.` Likewise banner decision §3 if the
  §1 replacement above is not pasted in the same commit.

## 3. What did NOT change

Fork, bytes, boundary routing, instance refutation at :63, rejected
import option, EXIT:1 diagnostic, ceiling (interface-only,
`true_ann`/promotions/closes move by 0). Corrections are scope
(sha-quotes), timing/gate (held dispatch, steps 7→7.5→8), and
acceptance evidence (EXIT+RSS+head+target, no RESULT in kind=lean
`slot.log`) only.

RESULT swarm116_coleman_acceptance_fixes target=drafts/ColemanTrueAnnihilator.lean lines=428 bytes=18273 sha256=bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf defects_fixed=2_sha_quote_scope_forward_only_commitD_named_dispatch_held_steps7_7.5_8 stale_sibling=main_apply_order_step5_banner_text_given drop_in=decision_section3_items1_5_plus_1A_sentence acceptance=slot.log_EXIT_RSS_headH2_target_no_RESULT_kind_lean caps=600_30_precedent_not_frozen_pin_at_7.5_prec10_guard15_frozen true_ann=0 promotions=0 closes=0 H2_open lean_run=0 EXIT:0

## Friction footer

- Trouble: the corrected acceptance had to be assembled from three
  sheets (decision §3, amendments 5/7.5/8, queue Q5) plus fused-prep
  §§3–4 for axioms/mutations, and one extra overbroad sha sentence
  hides in decision §1A, outside the reviewed §3. Rule: a decision
  sheet's acceptance section is the single paste-ready text; later
  governing sheets either amend it in place or carry the full
  replacement block, and sha-scope wording is grepped file-wide, not
  section-wide, at fold. Measure = zero live "every quote" /
  apply→dispatch sequences outside bannered superseded text.
- Guessed: nothing mathematical; that main prefers paste-replacement
  over banner-only (both texts given). Measured/read this slot:
  target sha/lines/bytes/:308–318, decision review §3 + decision
  §§1A/3, amendments steps 0/5/6/7/7.5/8, queue Q5 + universal
  preconditions, main_apply_order step 5/8, fused-prep §§3–5,
  `bea56a38` in 13 files (count only, forward/historical split is
  main's commit-D enumeration). Not verified: compilation, pushed
  state, run dedupe, which of the 13 quote files are forward-facing.
