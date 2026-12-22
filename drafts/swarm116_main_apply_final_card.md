# swarm116 — FINAL main apply card (steps 0–9, one page)

2026-12-21. Audit note only; this lane executed nothing. Merges:
`swarm116_apply_order_amendments.md` + 15 correction pairs
(`swarm116_order_corrections_draft.md`, review apply-ready) + 2 nits
(`swarm116_order_nits_fixes.md`, review apply-ready) **folded in**
(apply folded text once — never 15-then-nits *and* fold-in) +
`swarm116_oai_truncation_rule.md` (option A) + queue Q1–Q6
(`swarm116_dispatch_queue.md`). Corrected truth: B1/B4 fixed,
B2/B3 **refuted** (7 OAI modules; paste :41–214). H2 OPEN, closes=0.
Queue map: Q2+Q3→step 1, Q1→steps 3+6, Q4→steps 4+6, Q5 HOLD→step 8,
Q6 RETIRED (never dispatch; Q1 81-file is canonical enlarged slot).

0. **Preflight + ledger (main-held, before anything).** Fetch; expect
   remote head `850d7101…`, STOP/re-pin every quoted sha if moved.
   Dedupe instrument = dispatch ledger (run id, kind, target, head,
   caps, all inputs incl. oai), seeded by per-run inspection
   (`gh run list --workflow heavy-slot.yml --limit 50`; residual:
   older queued run can be missed). Running/queued same kind+target
   = wait, never re-dispatch. Always
   `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`; acceptance =
   slot.log EXIT+RSS+head+target (kind=lean: no RESULT); bank every
   slot.log (+oai.log if oai=true) verbatim same turn, failures too,
   inputs recorded beside log. Caps frozen; raise/same-shape retry
   = Jason. Tree census re-derived at execution, never quoted.
   **Pre-register Q2 OAI truncation rule verbatim in ledger before
   step-1 dispatch** (fill head/run-id only): worst case installs +
   7×1800 s OAI (210 min) + 3600 s inner = 270 min + installs vs
   180-min job cap; truncation priced/accepted, acceptance unchanged
   (below). Shapes: 0 green banks 8 fields; 1 kill-in-installs,
   2 kill-in-OAI (partial oai.log, k<7 = floor), 4 kill-in-target
   (truncated slot.log, no EXIT) = **void**, quote nothing as bridge
   evidence (shape 4: complete oai.log = OAI-pin evidence only),
   fields stay unbanked, step 4 gated, no same-shape re-dispatch,
   no cap raise without Jason; 3 one module 1800 s clean 124,
   5 inner EXIT:124+RSS = priced negatives → changed shape or
   Jason-priced raise, never silent re-dispatch. No post-run
   reclassification; amendment = future dispatch only.
1. **Dispatch now at `850d7101…`, no commit (∥ Q2+Q3).**
   Q2 lean→`h2_spectral_bridge_full.lean` 3600/180 oai=true, no
   repo_deps; sha `0b7fda05…98e25a` STOP otherwise. Accept
   conjunctively: target EXIT:0 + **7× `OAI … EXIT:0` + 7 sha OK +
   oai_rev pin** (workflow :100 builds 7 incl. Cyclic/Local 4th;
   sha :89–95 same 7); bank BOTH logs; slot.log head expect
   `850d7101…` (head=H1 still valid, record, don't re-dispatch);
   fields=8 against that log. Dispatch-queue Q2 7× line is CORRECT
   — do not edit/mark superseded. Assembly step 4 stays gated on
   Q2 green fold + kill-olean venue (never stack same kind+target).
   Q3 phi t10 split 12 targets 600/30 each oai=false, cheap-first
   common,row2,row3,row6,row9,row0,row1,row7,row8,row5,row4,
   assembly last, in waves (or record order is dispatch-only);
   bind run id→target in ledger BEFORE downloading 13 same-named
   artifacts; assembly-only only if external common+row0–9 greens
   folded (run/EXIT/RSS/head/manifest sha), else 12/12; never
   un-split. Ceiling φ finite layer; 12/12 owes axioms + M1–M6.
2. **Commit A (U1 C1):** insert `import Mathlib.Tactic.Ring` as new
   line 36 of `drafts/theory_c1_coleman.lean`, +1 line, that path only.
3. **Commit B (build Q1):** scratch
   `cond2_enlarged_t18_axioms_scratch.lean` (echo exact name in
   ledger — retired Q6 name differs by one infix) from source sha
   `afa12638…` + 81 `#print axioms`; gate = count 81 + name-set
   equality (harness grep 85 incl. prose ≠ gate); +~2.3 MB intended.
4. **Commit C (create Q4):** exact paths only — wrapper
   `drafts/bddf_t14_verify_shard0.py`, `drafts/bddf_t14_shards.py`,
   `drafts/banked_t14_shard0/slot.log`; NOT other 31 shard dirs, no
   wildcards. Re-check pushed imports at H1 before step-6 dispatch.
5. **Commit D (U2 Coleman, dispatch HELD):** replace
   `drafts/ColemanTrueAnnihilator.lean` :313–315 only with
   `cases Nat.lt_or_ge (tailHorizon p V) m with | inl h => exact
   c2.tail_beats m h | inr h => exact c2.checked m hm h`
   (swapped args+branches, m=H→checked; `Nat.le_or_lt` invalid,
   RCases-import option deleted/unverified). 428 lines,
   18273→**18282 B** (byte-count check), zero imports, recompute
   sha. Forward-quote files named exactly in commit (classify the 6
   live `bea56a38…` quoters forward vs historical); historical
   sheets keep old sha. Any later byte change re-owes check (step 8).
6. **Push A–D once → head H1; confirm `ls-remote`=H1; re-run ledger
   dedupe; then dispatch (∥).** Non-fast-forward = STOP, rebase,
   H1/dedupe/quote checks re-owed. Ledger truncation line before
   each dispatch (job cap covers installs+OAI+inner; truncated
   slot.log/no EXIT = job-killed, same-shape retry = Jason).
   U1 lean→`drafts/theory_c1_coleman.lean` **900/60**: accept EXIT:0
   + head=H1 + wall ~1 s/RSS ~1.7 GB; REJECT ~0.24 s/~492 MB
   (wrong head/target); bank incl. old EXIT:1 run 50854345325;
   statement-only. Q1 **1800/60** oai=false: EXIT:0 + 81 reports,
   name-set equal, axioms ⊆ {propext, Classical.choice, Quot.sound}
   (sorryAx/ofReduceBool = hard FAIL; predicted 63 none/18 propext;
   10 mutations REJECTED before quoting); ceiling
   `im_eq_pi2Gamma_enlarged`, GRH=1 Stage-1 q_computed=0 — never
   bare "t18 cond2=1". Q4 python wrapper **900/30** oai=false,
   exactly one; branch precedence D-common/C/A/B, only A prices
   shards 1..31; bank `drafts/banked_t14_verify_shard0/slot.log`.
7. **Commit E (U3 t8 labels):** paste
   `drafts/swarm110_coleman_labels_draft.md:41–214` (fence :40,
   `MAIN_LABELS = {` :41, `}` :214, fence :215; :42–214 =
   IndentationError) over `drafts/gen_t8_promotion.py:150–164` +
   L1 pre-edit checked against every D0-centre label;
   `labels_missing=0` is presence-only — main math review of 11
   texts is the gate. Preflight: **in-memory compile preflight (or
   py_compile + cache cleanup)** — never commit `__pycache__`
   (nit 1: map/step/commit E all name this default). Paths named
   exactly (`gen_t8_promotion.py`, OBLIGATIONS.md conflict-checked,
   rKnown/adoption files named). Ceiling true_ann=0, promotions=0.
   **7.5 Commit G + push (gate before step 8):** replace-stub
   `emit_fused()` (`gen_t8_promotion.py:543`; FORBIDDEN-scan scope,
   fused field + 2 package terms named); G paths NAMED before
   commit: `drafts/gen_t8_promotion.py` itself + fused file +
   interface byte-change file, exact paths, no deferred wording.
   G stacks on E (E pushed only as G's ancestor). **Push, record
   head H2, confirm `ls-remote` = H2, then verify E's labels
   present at H2 (not just ls-remote = H2), and re-run step-0
   ledger dedupe** (nit 2 order). NO step-8 dispatch before this
   (GHA checks pushed ref, not tree). Pin Coleman Lean caps here
   (600/30 precedent, not frozen).
8. **Coleman (Q5 un-HELD only here):** fused Lean slot + separate
   interface slot at H2, own EXIT:0 each, verdicts never folded;
   interface sha = post-step-5 sha; standalone copy ⇒ sha-equality
   or recorded diff vs fused-consumed bytes; prec=10/guard=15
   frozen; no CAS re-export. Then axioms scratch + 10 mutations →
   docs/ceiling same turn.
9. **Commit F (fold+docs):** paths ENUMERATED — banked slot.logs
   (+oai.log) exact, STATUS/plan/README/OBLIGATIONS/agents.md,
   swarm116 notes exact with superseded MARKED (original step 5;
   risks/amendments B2/B3 6×/`:42–214` claims; NOT dispatch-queue
   Q2); never sweep 60+ notes wholesale. Counts
   (specced/applied/committed-unrun/run-unbanked/banked) from
   ledger, not memory. If agents.md rules adopted, apply trimmed
   sheet descending-anchor @736 R4→@664 doc-ptr→@626 3b→@613 R2→
   @551 brief7-ptr→@467 R1+3a, single uncommitted apply, net
   113/117/120 (`swarm116_agents_order_fixes.md`). Gated next only:
   assembly step 4 (Q2 green+venue), BDDF shards 1..31 (Q4 branch
   A), phi axioms/M1–M6 (12/12). **Jason flags:** any cap raise
   (incl. job-minute fix, Q2 retry after shapes 1–5), contested t18
   promotion, prec/guard raise, `repo_deps` workflow commit.

RESULT swarm116_main_apply_final_card steps=0_ledger_OAI_prereg,1_Q2_7OAI_Q3_phi12,2_A_C1,3_B_Q1_81,4_C_Q4,5_D_Nat.lt_or_ge_18282B_held,6_push_H1_U1_900_60_Q1_1800_60_Q4_900_30,7_E_paste41_214_inmem_compile,7.5_G_named_push_H2_verifyE_dedupe,8_coleman_fused_interface,9_F_enumerated corrections15_plus_nits2_folded_not_both blockers_fixed=B1_B4 refuted=B2_B3 oai_rule=optionA_shapes0to5_void124 queue=Q1toQ4_mapped_Q5hold_step8_Q6retired edits=0 git=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: truth was spread over 5 sheets with two refuted
  "blockers" still quotable in the base order; merging required
  applying corrections+nits mentally before any step read correctly.
  Rule: main executes from this card only; base/amendment sheets
  are provenance, and any future correction lands as a card edit
  with folded-vs-sequential stated. Measure: zero dispatches
  quoting 6× OAI, paste :42–214, or bare py_compile.
- Trouble: Q2's truncation rule lived outside the order it governs,
  so step 1 could dispatch before its meaning was fixed. Rule:
  priced-truncation rule is copied into the ledger at step 0,
  before the dispatch step that needs it (done above). Measure:
  ledger Q2 row contains rule verbatim outside head/run-id.
- Guessed: nothing load-bearing; all numbers traced to sheets
  above (reviews machine-verified 15+2 pairs). Not verified:
  remote head/run state, B1 compilation, fused/interface exact
  paths — main-held at steps 0/5/7.5.
