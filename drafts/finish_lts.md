# Finish LTS — 2026-12-21 (agent 9/10)

Scope: ordered finish plan for Left-to-Solve packaging of
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`. No Lean check, git,
or heavy CAS run for this note. Nothing submitted; R3 is the last
reduction slot, spent only on Jason's explicit approval. Pushed
head d273821 (2026-12-21); H2 open, ~81% unconditional /
~55% LTS-submittable (judgement, rejudge30).

## State (from status_2217 + lts_next, superseding where newer)

- All Selmer computed, under threshold; unconditional curves
  t4, t5, C7, t6, t8 (bnfcertify=1); rest GRH-conditional.
  δ_unit sweep done (dunit_hi=0 C13/C19/t9–t18); δ_class
  unbounded everywhere — σ needs δ_class=0, rank needs
  δ_class^hi ≤ slack (tightest t9/t12 slack 2). Route A and
  immunity dead; remaining R2 (gated), R4 (Jason), R6.
- Cond2 production landed t5/t6/t8/C19/t10–t14, verifier ok;
  bridge 69 theorems, generator --check PASS, Lean check
  PASSED (axioms for 69-thm version failed/uncounted — recheck
  owed). t15–t18 cond2, t9 cond1 defect, φ t10 Lean check
  (OOM shape, do not retry same shape) remain.
- Bridge layer LTS-shaped except spectral (OAI imports =
  labelled leaf, never inlined). R3 glue EXIT:0 stubbed,
  leaves H1–H4 kept exactly; H2 shrink to t≤19 rejected.
- Theory fields are the blockers, not packaging: B1/B2a/B2b/B3
  designs on paper, none discharged; C1/C2 designs owed;
  Coleman true-Ann assembly (P₀ gate α₀-unit/c_e polygon);
  pronic orientation (BHV false as quantified); H4 decide
  budget ~6× ceiling naive.

## Finish order

1. **Freeze leaves / assembly resting point.** curve_A t≤19,
   closed_small_assembly + pronic_large_t, canonical pronic19.
   No R3 re-cut without Jason.
2. **C7 calibration artifact.** First closed curve end-to-end
   in one file; measure lines/decides/time before sizing H2/H3.
3. **Close math debts feeding leaves:** cond2 t15–t18 (t15
   fork = Jason decision), t9 cond1, Coleman true-Ann,
   δ_class via R2/R4/R6, C19 ortho re-export, φ per-row check.
4. **Discharge or honestly leaf theory fields** B1/B2/C1/C2 —
   transcription ≠ discharge; GRH label travels in statement
   if δ_class stands.
5. **R3 finish pass (Jason approval):** imports 16→10, header/
   credits (Gemini Neon High; spectral OpenAI/Tariolle),
   v4.34.1→v4.33.1 pin check, axiom scratch, byte lint
   (no sorry/admit/axiom/native_decide/macro/syntax/elab/
   attribute/#-commands/double-quote), duplication diff vs
   R1/R2, then submit. Stop if H2 closes first.

## Friction footer

- Trouble: ≥20 lts_*.md sheets at different states; stale
  claims (t9 quotient pending, cond2 uncomputed) resurface.
- Rule: one live finish sheet superseded in place; every LTS
  claim carries date + provenance (GRH/iso/δ) in same line.
- Measure: next swarm cites this sheet only; prune on fold.
