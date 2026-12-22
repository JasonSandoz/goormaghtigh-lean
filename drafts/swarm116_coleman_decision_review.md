# swarm116 — adversarial review of Coleman fix decision

Date: 2026-12-21. Light read-only audit; this note is the only write.
No edit/git/Lean/GHA/CAS run by author. Reviewed:
`drafts/swarm116_coleman_fix_decision.md` against target
`drafts/ColemanTrueAnnihilator.lean` (recomputed this slot: 428 lines,
18273 bytes, sha256
`bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf`,
0 `import` lines — all match), toolchain sources at
`~/.elan/toolchains/leanprover--lean4---v4.34.1/src/lean`, prior sheets
(rcases fix spec, zero-import grep §1, `Nat.le_or_lt` adjudication),
`swarm116_main_apply_order.md`, `swarm116_apply_order_amendments.md`,
`swarm116_dispatch_queue.md` Q5. H2 OPEN, `true_ann=0`, promotions=0,
closes=0; nothing here discharges any curve/disk/row/delta.

## Verdict

**Decision UPHELD: core `Nat.lt_or_ge` swap at :313–315, no import.**
Every load-bearing claim re-derived independently this slot (§1).
Two acceptance-step defects in the decision sheet (§3) must not be
followed as written — both already corrected by later sheets, so this
is a citation hazard, not a live fork. Instance-risk refutation (§2)
stands on its positive Prelude citations even though its C1 cascade
mechanism is inference, not observed log text.

## 1. Core fix vs import — attacks attempted, all fail

- **Signature/branch order.** `Init/Prelude.lean:2004` read this slot:
  `protected theorem Nat.lt_or_ge (n m : Nat) : Or (LT.lt n m)
  (GE.ge n m)`. With `(tailHorizon p V) m`: `inl h : H < m` is exactly
  `tail_beats`'s argument (:288, `tailHorizon p V < m → …`); `inr h :
  GE.ge H m`, and `GE.ge` is `@[reducible] def … := LE.le b a`
  (Prelude :1295, read this slot), i.e. definitionally `m ≤ H`,
  exactly `checked`'s third argument (:291–292). Boundary `m = H`
  routes to `checked`, same partition as the presumed original.
  Unswapped order strands `m = H` — decision correct, do not tidy.
- **`cases … with | inl/inr` syntax.** Core precedent verified verbatim
  at `Init/Data/Nat/Basic.lean:1107`: `cases Nat.lt_or_ge x y with |
  inl hlt => … | inr hle => …` — same lemma, same shape. No syntax
  risk beyond ordinary unrun-elaboration risk.
- **Rest-of-file core claim.** Greps this slot: sole `rcases` hit :313;
  no `rintro/obtain/norm_num/ℕ/ℤ/ℚ/sorry/admit/native_decide`, no
  `^import`; dotted names only `Nat.mul_le_mul_left` :258,
  `Nat.mul_comm` :259, `Nat.le_or_lt` :313 (plus filename in header
  comment). `mul_le_mul_left` (`Init/Data/Nat/Basic.lean:751`,
  `{n m} (k) (h : n ≤ m) : k * n ≤ k * m`) matches the :258 call
  shape; `mul_comm` protected :215, fully qualified use fine.
  `constructor`/`Int`/`Fin`/`≥` grep hits are all inside comments
  (:24, :124 `FormalLogInterface`, :158, :216–219, :263, :422) —
  decision's tactic inventory (`unfold/omega/have/exact/rfl`) is
  correct for code. `deriving DecidableEq` core. Attack fails.
- **Byte/line arithmetic.** Simulated in-memory this slot (no file
  touched): core swap → 428 lines, 18282 bytes (+9) ✓; Ring import →
  429 lines, 18300 bytes (+27) ✓; RCases import +29 ✓. Replacement
  string occurs exactly once.
- **Import option supply risk.** Confirmed: no `.lake/packages` in
  clone, so Mathlib-side supply of `Nat.le_or_lt` is locally
  unverifiable; core-side absence re-verified (`Nat.le_or_lt` 0 hits
  in toolchain `Init/`, only `Fin.le_or_lt` :204 among order lemmas
  grepped). Sibling evidence checked: `theory_c2_disk.lean:52` sole
  import `Mathlib.Tactic.Ring`, `rcases` at :79/:81, never
  `Nat.le_or_lt`; banked EXIT:0 run 50855108386, maxRSS 1.70 GB
  (`swarm116_latest_runs.md:16` via swarm86 sheet) — so decision's
  "~1.7 GB RSS precedent" and "supply inferred, not observed" are
  both accurate. 1B rests on an unobserved transitive-supply claim
  for the lemma; 1A needs no such claim. Rejection stands.
- **Residual honest risk (decision already states it):** `omega` at
  :96/:105/:212/:237/:256–260 unrun. That risk is identical under
  both options (import does not make `omega` more core), so it does
  not discriminate; decision correctly keeps it out of the fork.

## 2. Instance refutation at :63 — stands; mechanism is the weak joint

- **Positive half verified.** Coleman spells `Nat` everywhere
  (binders :61, `ht : 3 ≤ t` :63, `hg : g = t - 1` :64); 0 hits for
  `ℕ/ℤ/ℚ`. Every needed instance read in Prelude this slot at the
  pin: `instOfNatNat` :1281, `instLENat` :1909 (`le := Nat.le`),
  `instLTNat` :1920, `instAddNat` :1777, `instMulNat` :1798,
  `instSubNat` :2140, `instHSub` :1674. With type known `Nat`, :63
  cannot fail for instance synthesis. Zero-import grep §1's warning
  ("may fail at :63, before `rcases` at :313", option (b) "rewrite
  to Prelude discipline… not recommended") is refuted for this file.
- **C1 contrast verified in spelling, inferred in mechanism.** C1
  (`theory_c1_coleman.lean`, 153 lines, 0 imports): `ℕ` ×7, `ℤ` ×8,
  e.g. `(t : ℕ)` :40-ish, `(alpha : List ℤ)`, `ht : 3 ≤ t` :67.
  Toolchain grep this slot: `ℕ`/`ℤ` occur in core `Init/` only inside
  comments/doc examples (e.g. `Init/Tactics.lean:2532`), no notation
  declaration — consistent with decision's "unknown identifier
  cascades into synthesis failure". But the exact cascade
  (metavariable type, `LE ?m` shape) is reconstruction: the
  `LE ℕ`/`OfNat ℕ 3` error strings are paraphrases in prep sheets,
  no banked verbatim log for run 50854345325 was read this slot.
  **This does not weaken the refutation**: Coleman's safety rests on
  the positive instance citations above, not on why C1 failed. Quote
  the mechanism as inferred, the refutation as established.
- **FormalGroupLog corroboration** correctly downgraded by decision
  to intent/spelling only (395 lines, 0 imports, `(t g p : Nat)`,
  `ht : 3 ≤ t` :51, header claim :10; no banked log cited). Not
  load-bearing; fine as stated.

## 3. Acceptance defects — do not follow decision §3 as written

1. **Sha-quote scope overbroad.** Decision §3.1: "update every
   `bea56a38…` quote". Superseded by
   `swarm116_apply_order_amendments.md` step 5: forward
   dispatch-facing quotes only, files named exactly in commit D;
   historical audit sheets keep `bea56a38…` as provenance. Following
   the decision literally would rewrite audit provenance across
   ~10 sheets. Amendments govern.
2. **Dispatch timing/gate omitted.** Decision §3.2 reads as
   apply→commit→push→dispatch. Live queue (`swarm116_dispatch_queue.md`
   Q5; amendments step 8) HOLDS Coleman interface dispatch until the
   fused sequence (labels flip, step C separate interface slot at
   post-step-5 sha, verdicts never folded). Applying the byte fix
   early is safe; dispatching on the decision sheet's authority alone
   would break the hold and pollute dedupe. Queue/amendments govern.
3. **Stale sibling text warning.** `swarm116_main_apply_order.md`
   step 5 option (a) still literally says `cases Nat.le_or_lt …` —
   the non-core lemma — corrected only in amendments step 5 to the
   swapped `Nat.lt_or_ge` form (identical to decision §1A). Anyone
   applying from main_apply_order without amendments reintroduces
   the defect. Decision §1A is the correct bytes; flag the stale
   line for main's fold, do not edit here.

None of §3 touches the fork itself: 1A bytes, boundary routing, and
instance refutation are correct as decided.

RESULT swarm116_coleman_decision_review target=drafts/ColemanTrueAnnihilator.lean lines=428 bytes=18273 sha256=bea56a383b38cf9b35babdc2653c85a29e1d907f42776d38a3f9708585ccf5cf verdict=decision_upheld_core_Nat.lt_or_ge_swapped_313_315_no_import attacks_failed=signature_branch_boundary_cases_syntax_rest_of_file_core_byte_arithmetic_import_supply_risk instance_risk_63=refutation_stands_positive_Prelude_citations_1281_1674_1777_1798_1909_1920_2140 c1_cascade_mechanism=inferred_not_verbatim_log acceptance_defects=2_sha_quote_scope_overbroad_dispatch_hold_omitted stale_sibling=main_apply_order_step5_cases_Nat.le_or_lt_corrected_only_in_amendments true_ann=0 promotions=0 closes=0 H2_open lean_run=0 EXIT:0

## Friction footer

- Trouble: a correct decision sheet's acceptance section silently
  ages against later queue/amendment sheets (sha-quote scope,
  dispatch hold), and the parent apply-order still carries the
  pre-correction `cases Nat.le_or_lt` bytes. Three sheets, three
  versions of "how to apply", only amendments+decision agree on
  bytes and only amendments+queue agree on timing. Rule: when a
  later sheet supersedes part of an earlier decision, the fold marks
  the superseded section in place (banner line naming the governing
  sheet) in the same commit that lands the superseding sheet — a
  decision whose §3 must not be followed is a trap for the next
  lane. Measure = every superseded section carries a governing-sheet
  banner; grep for unbannered stale apply text at fold.
- Trouble: error-string paraphrases (`LE ℕ`/`OfNat ℕ 3`) propagate
  sheet-to-sheet as if verbatim log text, letting a reconstructed
  mechanism read as observed. Rule: quote run errors verbatim from
  banked log or label `paraphrase, log unbanked` at first use;
  mechanism claims built on paraphrase are marked inferred.
  Measure = error quotes carry log path or paraphrase label.
- Guessed: C1 unknown-identifier cascade shape (inferred; spelling
  counts and absence of core `ℕ`/`ℤ` notation measured); that
  `omega` closes its 7 sites (core tactic, unrun, same under both
  options). Measured/read this slot: target sha/lines/bytes/greps,
  :55–80/:250–320, Prelude :1281/:1295/:1674/:1777/:1798/:1909/
  :1920/:2004/:2140, Nat/Basic :215/:751/:1107, C1 spelling counts,
  C2 :52/:79/:81 + banked-run citation, byte-delta simulation
  (+9/+27/+29), apply-order/amendments/queue Coleman sections.
  Not verified: compilation, axiom list, Mathlib-side supply,
  pushed state, verbatim C1 error log.
