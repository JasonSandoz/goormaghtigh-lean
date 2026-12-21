# go_coleman — swarm9 9/10

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by
author; nothing committed/pushed/submitted. Head at writing `81bb8c3`;
workflow `grep -c sage` = 0 (Sage kind still unapplied, smoke unrun).

## State, quotable whole

- Leaf in focus: **R1.H2.R1.H1** (Branch A, y≡0 mod 6) first, then
  R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last (held).
  H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement,
  unchanged). Nothing solved, nothing uploadable to Left to Solve.
- Coleman: Stage-1 exports = 4 (C7/C13/C19/t8); promotions /
  true-annihilator assemblies / Coleman-closed curves = **0**.
  Stage-1 log D0 is necessary-not-sufficient; no closure claim from
  any single half.
- t8: finite layer `drafts/h2_coleman_t8_finite.lean` (sha
  `ba005bcd…`) checked EXIT:0; gate = **alpha0-unit**
  (`alpha0_hol_mod3=1`), c_e not needed, j0 unused; cond2 prod
  N=1280/1290 verifier ok=1, bnfcertify=1 field (driver GRH label
  quoted alongside, never dropped). Promotion step 3 blocked on
  main-supplied labels L1/L3/S1a/S1b/S1c/shape pins/B1/B2/fused-field/
  build mechanism; generator refuses fused emit until filled
  (2 label fixes + 11 main picks owed per swarm78).
- t10/t11/t12/t14: cond2 landed (GRH-conditional, Stage-1,
  verifier ok=1), Coleman Stage-1 export **absent** for all four.
  t10 φ bridge Lean check in flight on GHA (run 50847253259) —
  finite layer only, δ_class≤5 still open.
- Gates, binding: Branch A P₀ gate is α₀-unit / c_e Newton polygon;
  j0 criterion insufficient (counterexample rows Hensel-verified);
  Branch B gate is primitive annihilator row α with
  A(2)=Σ α_j 2^j ≢ 0 mod 3. Every brief/export carries a `gate=`
  field; dominance gaps checked at m=1 against worst-case lower
  valuations. Lead gate C7 failed at P* (ramified disk, structural);
  route via Weierstrass point W=(r,0), r≡2 mod 81.
- p=3 primary for 3∤t; p=5 multi-disk for 3∣t (one row gates all
  disks, intersection dimension first). t6 zero-slack depUsed=1, no
  Coleman export yet, p=5 multi-disk. p=7 fallback/MW-sieve auxiliary
  only. Sage traps: Coleman via `H.change_ring(Qp(p,prec))` only,
  scaled monic model u=4X, variable `'x'`, basis length 2g,
  differential conversion pinned in scripts.
- δ_class ≤ slack is the GRH-removal debt (δ_unit=0 swept; tightest
  slacks t9/t12 = 2); Coleman progress pays nothing toward it.
  t15 B diag EXIT:4 at N=6200 ceiling (2026-12-21) — t15 Coleman
  stays gated on cond2; no rerun/higher N authorised.

## Go order (artefact gates, not sheets)

0. **Sage-on-GHA smoke first.** Apply Sage `kind` to
   `.github/workflows/heavy-slot.yml` (micromamba sage=10.10 pinned +
   cache; apt/docker fallbacks), push R1.H2 + workflow-only copy to
   default branch R1.H1, dispatch t8 re-export smoke, inner cap900
   frozen, job timeout = install headroom only. PASS = artefact
   `slot.log` EXIT:0 + RESULT + export JSON in artefact +
   `kernel_dim=13` + `alpha0_hol_pass_rows=1` + Sage 10.10 + head
   sha. Missing RESULT = failure (green run ≠ pass). Rollback after
   two toolchain smoke failures; one fix per smoke.
1. **t8 promotion template.** Main fills MAIN_LABELS (L1/L3/S1a/S1b/
   S1c/shape/B1/B2/build picks) → fused emit `--check` → Lean check
   serialized/GHA → axioms ⊆ {propext, Classical.choice, Quot.sound}
   + mutations binding → docs fold same turn. Ceiling until then:
   "both halves landed, promotion owed", promotions=0.
2. **Stage-1 exports, parallel per-target on GHA** (caps frozen,
   prec10): t10 p=3 → t5/t6 p=5 → t12 p=5 → t14/t11 p=3.
   Acceptance per slot, conjunctive: RESULT + export JSON sha256 +
   validator + mutation + log in artefact; labels whole
   (GRH-conditional where applicable, Stage-1 not true-Ann,
   `gate=` field present). t8 model pins copied verbatim to first
   green, then minimise.
3. **Promotions, true-Ann first.** C7 calibration → t8 template
   transfer; C13/C19 promotions label-gated ([269] completeness,
   δ_class≤8, kerDimUpper=7) and behind Branch A leaf closure —
   Branch B work does not jump the one-reduction-at-a-time queue.
4. **t15–t18 / t9 Coleman** gated on cond2 landings (t15 EXIT:4
   decision, t16/t17 isoUsed=2 discharge, t18 ungated s=11) and t9
   enlarged-Γ repair (paircheck PASS landed; cond1=0 genuine).
   No Coleman slot staffed ahead of its cond2 gate artefact.
5. **Assembly** `curve_A ≤19` only after δ_class≤slack and
   true-Ann promotions; theory fields B1/B2/C1/C2 stay labelled
   until discharged — never transcription-filled in an LTS proof.

## Do-not list

- No j0-only gate claim; no α_j-pattern gate without c_e/α₀-unit
  form; no "dim Ann large ⇒ row exists" inference.
- No Stage-1 = closure wording; no cond2 row from a DISCARD/diag
  export; no cap/precision raise in-slot; no tolerance widening.
- No Magma-dependent route (no licence); no Coleman production
  dispatch before the t8 Sage smoke artefact lands.
- No LTS upload from Coleman alone; solved-leaf bar = checked
  EXIT:0 + standard axioms + LTS lint + zero labelled debt.

## Friction footer

- Trouble: Coleman lane prep:gate failure — build/apply/gate/exec/
  run/do/fold sheets stacked (≥6) with zero smoke logs; workflow
  still has no `sage` kind at head `81bb8c3`, so every downstream
  Coleman slot is unstaffable while sheets keep landing.
- Rule (smallest fix): a venue/toolchain lane gets design → impl →
  one exec card with fold attached, then is returned unstaffed until
  a gate log or dated STOP lands; acceptance lines must live in
  uploaded artefact files, glob grep-verified pre-dispatch.
- Apply: next Coleman artefact must be the t8 Sage smoke `slot.log`
  (or dated STOP in STATUS); further Coleman prep sheet returned
  unstaffed. Fully-qualified leaf names only (R1.H2.R1.H1, never
  bare "H1").
- Measure: next swarm, count Coleman artefacts by kind — target
  ≥1 gate log, 0 new prep sheets; keep/revise/prune this rule on
  that count.
