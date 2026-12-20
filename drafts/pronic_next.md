# Pronic next steps — ordered queue (2026-12-19)

Focus H2. No Lean/git/heavy CAS by author. Target:
`pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False`
(t%2520=1 from closed_small_52 + non-Wieferich sequence kill).
NOT discharged. BHV not needed and not citable (hypothesis false
as quantified, Q=0 counterexample; Q≠0 repair designed, unapplied).

## State (verified in repo drafts, 2026-12-19)

- 134 orientation patterns classified PASS
  (`drafts/pronic_orientation_generator.py`): 38 k-split
  (general-k + non-Wieferich, p=79 at y=1560 not 13),
  88 u-order kills (70 2-adic + 18 odd-part), 8 patterns /
  4 collapse survivors (380,5),(552,8),(600,8),(1892,11),
  ord u = 4m, m ∈ {19,23,13,43}.
- General-k closed forms drafted unchecked
  (`drafts/pronic_general_k_bridge.lean.txt`, 553 lines),
  blocked on hensel rename.
- U-order Lean design done (`drafts/pronic_u_order_lean_design.md`):
  do NOT formalise Cl(O_y) (non-maximal order); symmetric ClassEq
  on IdealCert/modIdeal, ClassEq chains, abstract group lemma first.

## Queue (in order, each gated)

1. **Hensel rename + extension** (main agent, serialized Lean):
   mv hensel_split_full→hensel_split, uncomment quad import:12,
   3 qadic→jay edits, extension first
   (`drafts/hensel_apply_checklist.md`). Unblocks 2 and Track B.
   Gate: EXIT:0, standard axioms.
2. **General-k bridge check**: copy
   `drafts/pronic_general_k_bridge.lean.txt` to .lean, serialized
   check. Covers 38 k-split patterns. Gate: EXIT:0; orientation
   inputs remain labelled fields, not silently assumed.
3. **BHV Q≠0 repair** (cheap, parallel-safe design already done):
   insert `Q ≠ 0 →` at h2_pronic_complete_bhv.lean:208-214,
   call site :231-232, regenerate/hand-patch _check copy,
   serialized check. Claim discipline only; pronic route does
   not consume BHV.
4. **U-order abstract lemma** (pure group theory, no ideals):
   `u_order_abstract` per design §2. Small Mathlib-only draft,
   exact check command in brief. Gate: EXIT:0 before any
   ClassEq work.
5. **One split end-to-end**: pick smallest u-order split, export
   ClassEq chain certificate (new Python exporter + verifier),
   Lean consumer template FIRST (schema ships with consumer),
   then instantiate. Gate: one split EXIT:0 before generating
   all 44 splits — chain format is the risk, not count.
6. **Bulk u-order instantiation**: generator emits 44 split certs,
   verifier recomputes orders independently (PARI qfbclassno/
   qfbpow cross-check already done for orders; chains are new).
   Watch decide/kernel cost per cert; chunk if needed.
7. **Collapse survivors**: 4 splits export m∣t, hand to
   h2_ruleB_collapse_core + ruleB_gcd_kill. Verify collapse
   certs computed earlier still match generator output verbatim.
8. **Assembly wiring**: pronic_large_t field in restated assembly
   (closed_small cannot discharge as stated), orientation
   dispatch over 134 patterns, even-t pronic check (not covered
   by odd-t route — confirm assembly never routes even t here,
   or add kill).

## Risks / do-not-do

- Do not cite BHV logs1-3 (sorryAx) or BHV as discharging pronic.
- Do not formalise class group of non-maximal order.
- Do not generate all certs before step 5 gate passes.
- 19 = base count, not exponent; no Φ19 condition.
- Survivor splits must not be silently assumed away by u-order
  lemma statement (cert unprovable there by design).

## Friction footer

- Trouble: pronic state scattered across 4 drafts + STATUS;
  queue order (hensel → bridge → abstract → one-split gate)
  was implicit. Rule: every multi-step route keeps a single
  ordered queue file with gates; update same turn a gate passes.
- Trouble: certificate schema designed before Lean consumer in
  earlier routes caused rework. Rule: consumer template ships
  before exporter runs (already in agents.md; applied step 5).
