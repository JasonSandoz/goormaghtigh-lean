# LTS H2 bridge 5/10 — pronic_large_t discharge plan

Date: 2026-12-19. Focus H2, LTS packaging. No Lean/git/heavy CAS
by author; main agent owns serialized Lean checks. Nothing
committed (Jason: uncommitted until both walls finished).
Companion queue: `drafts/pronic_next.md` (ordered, gated);
design: `drafts/pronic_bridge_design.md`; assembly state:
`drafts/assembly_wiring_ready.md` §2.2.

## 0. Target, exactly

```lean
pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False
```

- `RawSol` (`h2_assembly_restatement.lean:21-30`): `x y t : ℕ`,
  `2 ≤ x`, `2 ≤ y`, `3 ≤ t`, `Even y`,
  `(y-1)(x²+x+1) = y^(2t) - 1`. Note `t` here is already the
  halved exponent (desk `n = 2t`); do not re-halve at wiring.
- `pronic19` (`:33-35`, canonical copy — three copies exist,
  bridge must reuse one verbatim, defeq `show` budgeted):
  `[72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
    1056, 1260, 1332, 1560, 1640, 1892, 1980]`.
  19 = base count, NOT an exponent; no Φ₁₉ condition anywhere.
- Why `2521`: `closed_small_52` + assembly give `t % 2520 = 1`
  on surviving pronic bases, `t ≥ 3`, hence `t ≥ 2521`
  (`closed_small_restated` already composes this; checked
  EXIT:0). The bridge only owes the large-`t` kill; bounded
  `t ≤ 2520` needs no pronic input at all.
- Even-`t` check owed at wiring: confirm assembly never routes
  even `t` into this field, or add the kill — the odd-`t`
  sequence route below does not cover it (`pronic_next.md` §8).

## 1. What is already checked (do not redo)

- **Sequence kill, unconditional**: `h2_pronic_universal_non_wieferich`
  (`h2_pronic_universal.lean:391`) and QuadElt form
  `h2_pronic_quadElt_non_wieferich` (`:474`): for pronic
  `y = k(k+1)`, `k ≥ 2`, any prime `p ∣ 2k+1` non-Wieferich
  (`¬ p² ∣ 2^(p-1) - 1`), `pronicSeq y ((2k+1)²(y-1)) ℓ ≠ ±1`
  for ALL `ℓ ≥ 1`. Every pronic19 base has such a `p ≤ 89`
  (per-base `k, p` table is finite data, §4 step 6).
  **BHV is not needed for pronic19.**
- **Assembly composition**: restated inputs + dispatch checked;
  `pronic_large_t` is a labelled field, correctly not absorbed.
- **Orientation classification**: 134 prime-power orientation
  patterns over the 19 bases classified PASS
  (`drafts/pronic_orientation_generator.py`): 38 k-split,
  88 u-order kills (70 2-adic + 18 odd-part), 8 patterns /
  4 collapse survivors `(380,5),(552,8),(600,8),(1892,11)`,
  `ord u = 4m`, `m ∈ {19,23,13,43}`.

## 2. What is NOT true / not citable

- **`BHVOddLehmerHyp` is false as quantified** (`Q = 0`
  counterexample `(R,Q,ℓ) = (-1,0,15)`, Python-verified).
  Repair = insert `Q ≠ 0 →` at
  `h2_pronic_complete_bhv.lean:208-214`, call site `:231-232`
  (`drafts/bhv_q_repair_patch.md`, exact hunks; unapplied).
  Even repaired it is a labelled published hypothesis
  (BHV Thm 1.4, unformalised, infeasible to formalise) and the
  pronic route does not consume it. Never write "closed modulo
  BHV"; correct label is "modulo `pronic_large_t`, bridge owed,
  sequence kill unconditional". BHV logs1-3 carry `sorryAx` —
  never cite.
- **The m=1 collapse is not automatic.** `h2_ruleB_collapse_core`
  takes orientation inputs `hA : A^(2t) ∣ phi CA γ`,
  `hB : B^(2t) ∣ phi (conjRoot y CB) γ` as hypotheses.
  Prime-power dichotomy gives an orientation per prime power
  dividing `y`; orientations can mix within `k` or `k+1`
  (CRT-mixed roots of `x(x+1) ≡ y (mod y²)`). Uniformity at
  `t ≥ 2521` is exactly what must be dispatched, pattern by
  pattern. Any bridge statement that assumes `hA/hB` for
  `A=k, B=k+1` without dispatch is assuming the content.

## 3. Bridge structure (three pattern classes)

Given a solution, `γ = gammaElt y x`, per-prime-power
orientation from `h2_gamma_split_at_prime`. Dispatch over the
134 patterns:

1. **38 k-split patterns** → general-`k` bridge
   (`drafts/pronic_general_k_bridge.lean.txt`, 553 lines,
   unchecked, blocked on hensel rename): closed forms
   `Ψ, Φ, η0, ψ0` in `k` (parity-case defs, house style),
   `pronic_bridge_of_orientation` (`:487`) +
   `pronic_no_sol_of_orientation` (`:525`) reduce to
   `(Ψ·Φ^ℓ).y = ±1`, contradicting §1 kill. Orientation inputs
   stay labelled fields in the structure
   (`PronicCollapseInputs :456`) until dispatch supplies them —
   never silently instantiated.
2. **88 u-order patterns** → ClassEq chain certificates
   (`drafts/pronic_u_order_lean_design.md`): do NOT formalise
   `Cl(O_y)` (non-maximal order); symmetric `ClassEq` on
   `IdealCert`/`modIdeal`, abstract group lemma
   `u_order_abstract` first (pure group theory, no ideals),
   then ONE split end-to-end as format gate before generating
   all 44 split certs. Consumer template ships BEFORE exporter
   runs (schema + Lean consumer together).
3. **4 collapse survivors** → export `m ∣ t`, hand to
   `h2_ruleB_collapse_core` + `ruleB_gcd_kill`; verify collapse
   certs match generator output verbatim. Survivor splits must
   not be assumed away by the u-order lemma statement (cert
   unprovable there by design).

Solution-shape conversion at entry (one `linear_combination`):
RawSol `(y-1)(x²+x+1) = y^(2t)-1` ⇒ quad form
`(y-1)(2x+1)² + (3y+1) = 4y^(2t)`. State per consumed theorem
which equation form it takes (RawSol multiplied / desk /
repunit) — three forms in repo, merge point is one dispatch
branch, easy to double-convert.

## 4. Ordered queue with gates (main agent, serialized Lean)

1. **Hensel rename + extension**: `hensel_split_full →
   hensel_split`, uncomment quad import:12, 3 qadic→jay edits,
   extension first (`drafts/hensel_apply_checklist.md`).
   Gate: EXIT:0, standard axioms
   (`propext/Classical.choice/Quot.sound` only, checked in
   scratch — no `#` commands in any LTS-bound file).
   Unblocks 2 and Track B generally; highest leverage.
2. **General-k bridge check**: `.lean.txt → .lean`, serialized
   check. Gate: EXIT:0; `PronicCollapseInputs` fields still
   labelled. Covers class 1 (38 patterns).
3. **BHV `Q ≠ 0` repair** (claim discipline only, cheap):
   apply `bhv_q_repair_patch.md`, regenerate/hand-patch the
   concatenated `_check` copy (second occurrence ~:5615/:5638),
   serialized check. Gate: EXIT:0, no `sorryAx`.
4. **U-order abstract lemma**: small Mathlib-only draft, import
   only needed modules (never wholesale Mathlib), exact check
   command in brief. Gate: EXIT:0 before any ClassEq work.
5. **One u-order split end-to-end**: smallest split, exporter +
   independent verifier, Lean consumer template first.
   Gate: one split EXIT:0 before bulk generation — chain
   format is the risk, not count. Watch `decide`/kernel cost
   per cert (LTS budget ~200 decides / ~1300 lines per file;
   chunk certs if needed, no `native_decide` ever).
6. **Bulk instantiation**: 44 split certs + per-base `(k,p)`
   non-Wieferich table for the 19 bases (p=79 at y=1560, not
   13 — stale label corrected). Verifier recomputes orders
   independently (PARI `qfbclassno/qfbpow` cross-check exists
   for orders; chains are new). Generated tables recomputed/
   asserted by generator, never hand-copied into Lean.
7. **Collapse survivors** (class 3) + **assembly wiring**:
   `pronic_large_t` field discharged in restated assembly,
   orientation dispatch over 134 patterns, even-`t` routing
   check (§0), relabel field comment (drop "BHV-conditional").
   Gate: dispatch EXIT:0 + axioms scratch check; only then
   STATUS/plan/README/OBLIGATIONS same turn.

## 5. LTS constraints on the final artefact

- Single self-contained file, no external imports; forbidden
  `sorry/admit/axiom/native_decide/macro/syntax/elab/attribute/
  #-commands/double-quote`; CI 30 min / ~7 GB; standard axioms
  only. Pronic bridge must therefore be copyable as a module:
  keep `QuadElt`/`pronicSeq` defs self-contained, no import of
  heavy assembly closure for one lemma (copy induction identity
  instead), qualify names in glue.
- Credits in derived submission: Gemini (Google) Neon High
  theorem guidance (every derived file).
- R3 is the last reduction slot (max 3/problem): pronic bridge
  must land inside existing H2/R3 structure, not as a new
  reduction. Nothing pushed/submitted without Jason approval;
  uncommitted until both walls finished.

## 6. Risks / do-not-do

- Do not formalise class group of the non-maximal order.
- Do not generate all certs before step 5 gate passes.
- Do not quote pattern counts from prose — generator output is
  authoritative (134 = 38 + 88 + 8; re-run before wiring).
- Do not let `pronic19` copies drift: one canonical list,
  others verbatim or deleted at integration.
- False-quantification check at every new hypothesis (BHV Q=0
  lesson): counterexample-search the statement before proving.

## Friction footer

- Trouble: pronic state scattered across 4+ drafts + STATUS;
  queue order (hensel → bridge → abstract → one-split gate)
  was implicit, and assembly docs still label the field
  "BHV-conditional" though BHV is neither needed nor citable.
  Rule: one ordered queue file with gates per route
  (`pronic_next.md`), updated same turn a gate passes; field
  labels name the actual owed lemma, not a dead route.
- Trouble: certificate schema designed before Lean consumer in
  earlier routes caused rework; stale numeric labels (p=13 at
  y=1560, frontier 863/970) propagated by copying.
  Rule: consumer template ships before exporter runs; generated
  tables recomputed/asserted, never hand-copied; audit claims
  against generator output, not draft prose.
