# solve121 lane8 — Poitou core M1/M2: one real moment field discharged

**Verdict: R3.1 first kernel moment proved in Lean source
(`moment_x_sinh_eq : ∫ x in Ioi 0, x / sinh x = π^2/4` and
`moment_x_sinh_le : … ≤ (PoitouBDDF.c_x_sinh_upper : ℝ)`, frozen
24675/10000, slack 9.890e-05), slot verdict below. This is the
n-coefficient of M1_upper inside archUpper/r4 ingredients
(lane120 decomposition). delta_paid=0 (t9 only) poitou_owed=1
grh=1 closes=0 regardless: other 3 moments, arch assembly,
gamma bound, fPole, m1, l5, fDom, witness fields still owed.**

## Route (odd lattice / Hecke–Gamma, not Poisson)
- Pointwise x>0: `x/sinh x = ∑' k, 2x·exp(-(2k+1)x)` geometric
  in exp(-2x) (`tsum_term_eq`).
- Termwise: Gamma integral a=2 gives `2/(2k+1)^2`
  (`term_integral`, `Real.integral_rpow_mul_exp_neg_mul_Ioi`,
  `Real.Gamma_two`); integrability via
  `integrableOn_rpow_mul_exp_neg_mul_rpow`.
- Interchange: `integral_tsum_of_summable_integral_norm`
  (norms = terms, summable by comparison with shifted zeta-two).
- Odd sum: `hasSum_zeta_two` split even (π²/24, scaling) / odd
  (`HasSum.even_add_odd` + uniqueness) ⇒ `∑' 2/(2k+1)^2 = π²/4`.
- Frozen constant: `Real.pi_lt_d4` (π<3.1416, square/4=2.46741…
  ≤2.4675) — d4 suffices, no sharp-π work needed at this slack.
- Chosen over other moments: x/(1+cosh) norm-series diverges
  (2/n, alternating), x²/sinh slack 8.4e-7 (ζ(3) sharp),
  x²/(1+cosh) alternating-derivative series; x/sinh is the only
  positive-term lattice series.

## Artefacts
- `drafts/solve121_poitou.lean` (224 lines, sorry/admit/
  native_decide=0, 2× `#print axioms`, imports canonical
  `drafts.PoitouBDDFCert` so the bound is against the literal
  frozen field, not a copy).
- `drafts/solve121_poitou_verify.py` + `.log` EXIT:0 (numeric
  bracket odd partial N=200000 + tail, pointwise samples,
  static greps; pricing only, not proof).

## Slot
Dispatch: heavy-slot kind=lean
target=drafts/solve121_poitou.lean
repo_deps=drafts/PoitouBDDFCert.lean inner7200 timeout180,
ref Goormaghtigh.goormaghtigh_conjecture.R1.H2.
Acceptance: slot.log EXIT:0 + both axiom lines exactly
[propext, Classical.choice, Quot.sound], no sorryAx.
Result: run 51170253391 headSha a204435 EXIT:0 elapsed 3s
maxRSS 3620372 kB, both axiom lines exactly
[propext, Classical.choice, Quot.sound], no sorryAx
(`drafts/solve121_poitou_slot51170253391.log`). Three prior
3-4s slots EXIT:1 on local errors only (51168257801
And.congr_fun+simp/ring+Nat annot; 51168868380 norm_of_nonneg
unknown; 51169494090 simp left disjunction goal in
term_integrable), each fixed in place and redispatched;
logs banked beside this file.

RESULT solve121_poitou run=51170253391 headSha=a204435 target=drafts/solve121_poitou.lean EXIT:0 moment_x_sinh_eq=pi2/4 moment_x_sinh_le=c_x_sinh_upper axioms=standard sorryAx=0 r31_moments=1/4 delta_paid=0 poitou_owed=1 grh=1 closes=0
EXIT:0

## Friction footer
- Trouble: brief shorthand "M2 PASS interface / lattice
  Poisson/Hecke" named no field; M1/M2 are the arch moments
  (M1_upper/M2_upper), and the dischargeable real field is the
  R3.1 x/sinh moment. Rule: Poitou briefs name the R3.1 line /
  field identifier, not the moment family.
- Trouble: no local Mathlib source to grep lemma signatures;
  names verified via web docs (integral_tsum_of_summable_
  integral_norm needs Integrable+Summable-norm, not AEStrongly;
  Gamma_two lives in BohrMollerup, not Gamma.Basic). Rule:
  analysis lanes pin each Mathlib lemma's module in the file
  header/imports so the next lane greps imports, not the web.
- Trouble: `gh run view --log` dropped the multi-line
  unsolved-goals error block (slot 51169494090 looked like
  warnings-only EXIT:1 + sorryAx); artifact slot.log had it.
  Rule: harvest artifact slot.log (TMPDIR=workspace, extract
  slot.log only — artifact also carries every drafts/*.log),
  never price a fix from --log alone. Also: IntegrableOn is
  an And, so `h.congr_fun` resolves to And.congr_fun — write
  `IntegrableOn.congr_fun h …` explicitly; and bare `simp`
  on exp-exponent equalities can leave a disjunction goal —
  use simp only + explicit exponent rw.
- Measure: slot EXIT:0 + standard axioms = 1/4 R3.1 moments
  discharged; delta_paid unchanged.
