# swarm110 — scored f regularity vs BDF08 eq.(3)/Thm 5.1 hypotheses

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS.
Parent: `drafts/swarm110_bdf08_eq3.md` (owed item: f-regularity
check for the scored f against eq.(3)). Pays nothing:
`delta_paid=0 poitou_owed=1` throughout.

## Which f is actually scored (naming pin)

Three shapes circulate in drafts; they are not interchangeable:

1. **Scored (certified/paired scorers): plateau autocorrelation**
   `f(x)=∫G(t)G(t+x)dt/∫G²`, G trapezoid rise B, plateau A,
   fall B (`drafts/bddf_plateau.py`, imported by
   `bddf_certified_scorer.py`, `swarm106_scorer_paired.py`).
   Support S=A+2B, scored cases have B>0 (e.g. t9/t12 in
   `bddf_f_audit.py`: B=13.375…23.25).
2. **Tent/Fejér baseline** `f_S(x)=max(1−x/S,0)` (bddf_exact
   baseline, comparison in `bddf_test_function.py`): the B→0
   rectangle-G limit of (1).
3. **Step/grid autocorrelation** (`bddf_test_function.py`):
   f_j=R_j/R_0, R_j=Σg_i g_{i+j}, g_i≥0, piecewise-linear
   between nodes jh, f_M=0.

Verdict below: **all three satisfy every Thm 5.1 hypothesis as
reconstructed in swarm110_bdf08_eq3, and eq.(3)'s F-regularity
in its weighted-BV/integrability form**; they differ only in
differentiability at 0/support endpoint, which matters iff
eq.(3)'s exact printed condition demands C¹/C² (UNVERIFIED,
see Residual).

## Thm 5.1 hypotheses, per shape

| Hypothesis | Tent | Plateau autocorr (B>0) | Grid autocorr |
|---|---|---|---|
| f real | ✓ | ✓ | ✓ |
| support ⊆[0,log T] | [0,S], T:=e^S | [0,A+2B], T:=e^{A+2B} | [0,Mh], T:=e^{Mh} |
| f(0)=1 | ✓ | ✓ (normalisation ∫G²) | ✓ (R_0/R_0) |
| f̂≥0 | ✓ explicit below | ✓ \|Ĝ\|²/∫G² | ✓ PSD sequence × Fejér factor |
| F=f/cosh(x/2) meets eq.(3) | ✓ BV form; not C¹ at 0 | ✓ BV form; C¹ | ✓ BV form; not C¹ at nodes/0 |
| repo-extra f≥0 on [0,∞) | ✓ | ✓ (G≥0 ⇒ integrand ≥0) | ✓ (g≥0 ⇒ R_j≥0, PL interp ≥0) |

Support pin: T=e^S is a *definition*, not the prime cutoff.
Scored S (e.g. 42.125 at t9_actual) ≫ log B0 (≈10.8 at
B0=5·10⁴); identifying log T with log B0 would be false.
Thm 5.1's conclusion (generation by primes <e^S) is not the
repo claim; repo uses eq.(20) for putative L plus f≥0
prime-subset discard (swarm110_bdf08_eq3). Regularity is
unaffected by which T names the support endpoint.

f̂≥0 proofs (normalisation factor 2 as in eq.(18), sign only):
- Tent: 2∫₀^S(1−x/S)cos(tx)dx = 2(1−cos St)/(St²)
  = 4sin²(St/2)/(St²) ≥ 0 (value S at t=0). Equivalently
  normalised autocorrelation of 1_{[0,S]}.
- Plateau: f̂(ξ)=|Ĝ(ξ)|²/∫G² ≥ 0 for all ξ (identity
  audited numerically in `bddf_f_audit.py`; the identity
  itself is the proof, grid check is corroboration).
- Grid: PL interpolation of (f_j) has transform
  ∝ sinc²(ξh/2)·Σ_j f_j cos(jhξ) (up to positive factor);
  Σ_j R_j e^{ijθ}=|Σ_i g_i e^{i·iθ}|² ≥ 0 and sinc²≥0.

## Eq.(3) F-regularity: F=f/cosh(x/2), even extension

Common: F continuous, even, compactly supported, Lipschitz,
piecewise smooth with finitely many kinks, F(0)=1, F=0 past
support with no jump. Hence for **every** weight exponent c:
∫|F|e^{c|x|}dx<∞, ∫|F′|e^{c|x|}dx<∞ (F′ bounded a.e., no
atoms since F continuous), Var(e^{cx}F)<∞ on ℝ. Any
weighted-BV/integrability variant of eq.(3)'s condition on F
is satisfied with room; compact support makes the exact
exponent placement (OCR-unverified) immaterial.

q(x):=(F(0)−F(x))/x on [0,∞):
- Tent: on [0,S], F=(1−x/S)sech(x/2) is analytic in x, so q
  extends analytically to x=0 with q(0+)=1/S (since
  F=1−x/S−x²/8+O(x³)); q continuous at S (q=1/S both sides),
  derivative jump finite; on [S,∞), q=1/x, q′=−1/x²
  integrable. So q bounded, piecewise smooth, BV on [0,∞)
  (tail variation 1/S), and q·w integrable for any decaying
  weight w (e.g. 1/sinh(x/2) as in eq.(3)'s archimedean
  integral, whose integrand →1/S at 0, finite).
- Plateau (B>0): stronger. f is C¹ even, f′(0)=0,
  f=1−O(x²), so F=1−O(x²), q=O(x)→0 at 0; archimedean
  integrand (1−f)/sinh x →0. At S=A+2B, G vanishes linearly
  at both ends ⇒ f=O((S−x)³), F,F′→0, so q and q′ match
  the 1/x tail at S (q=1/S, q′=−1/S² both sides). Interior:
  f piecewise cubic, C¹, f′′ jumps at finitely many
  breakpoints (differences of G's corners {0,B,A+B,A+2B}).
  q BV, same tail as tent.
- Grid: F PL×sech, kinks at nodes jh and at 0 (even ext.);
  q(0+)=(1−f₁)/h+O(h) finite, piecewise smooth, BV, same
  1/x tail. Arch integrand finite at 0.

One impossible reading, excluded: unweighted ∫₀^∞ q dx<∞
fails for *every* compactly supported F with F(0)=1
(q=1/x past support), including any f Thm 5.1 could apply
to; so eq.(3)'s condition on q cannot be that — it must be
BV and/or decaying-weighted, both verified above. This
closes the exponent-placement worry for q as well: any
weight decaying at ∞ (or BV alone) passes; only a
non-decaying integrability demand would fail, and it would
fail vacuously for the theorem's own class.

Variation bounds (explicit, if a Lean-side constant is ever
needed): tent F decreasing on [0,∞) (product of decreasing
nonnegative f, sech) ⇒ Var_[0,∞)F=1, Var_ℝF=2. Plateau:
|f′|≤√(2/(B(A+2B/3))) via Cauchy–Schwarz
(∫G′²=2/B, ∫G²=A+2B/3), so Var F ≤ S·(that + 1/2).

Zero-sum side: Φ(1/2+it)=2∫F cos(xt)dx=O(1/t²) for all
three (F continuous, F′ BV, compact support; plateau C¹
gives the same rate with f′′ jumps). Against zero density
O(log t) the eq.(3) zero sum converges absolutely — no
extra regularity needed there. (Re Φ≥0 in strip is eq.(18),
per swarm110_bdf08_eq3 citation correction.)

## Differentiability caveats (the only shape-dependence)

- Tent/grid: F not C¹ at 0 under even extension
  (F′(0+)=−1/S resp. −(1−f₁)/h, F′(0−)=−F′(0+)); kinks at
  S/nodes. Fine for BV/Lipschitz hypotheses; fails a C¹
  hypothesis if eq.(3) printed one.
- Plateau B>0: F is C¹ on ℝ (f′(0)=0, f′(S)=0), not C²
  (f′′ jumps at interior breakpoints). Passes C¹, fails C².
- B=0 plateau degenerates to tent; scored B>0, so the C¹
  verdict applies to scored runs. A=0 (triangular G, B>0)
  keeps C¹.
- If journal eq.(3) demands C²/Schwartz (not the BV form
  reconstructed), none of the three qualifies as-is and a
  mollification step (convolve G with a bump, re-score)
  would be owed — margins would move, so this must be
  settled by the journal spot-check, not assumed away.

## Repo-extra f≥0 (not a BDF08 hypothesis)

Verified per shape in the table; load-bearing only for the
repo L-adaptation prime-subset discard W_P≤W_all. Note
plateau f≥0 uses G≥0 specifically: autocorrelation of a
sign-changing G can take negative values at x>0, so
"autocorrelation ⇒ f≥0" is false in general — cite G≥0.
Also 0≤f≤1 all three (Cauchy–Schwarz / explicit), not
required by BDF08.

## Residual

- Exact printed eq.(3) regularity (derivative order, weight
  exponents) still UNVERIFIED: inherited OCR limitation from
  swarm110_bdf08_eq3; re-fetch of the author PDF failed in
  this run (tool error, not retried per instruction). The
  verification above is unconditional for BV/Lipschitz/
  weighted-integrability forms and for C¹ (plateau only);
  C² would reopen it. Journal spot-check remains the
  closing item, now with a precise question: *does eq.(3)
  require more than F continuous + weighted BV of F and
  (F(0)−F(x))/x?*
- No constant/margin changes. delta_paid=0, poitou_owed=1.

RESULT swarm110_f_regularity_pin scored_f=plateau_autocorr_G_trapezoid_B_pos tent=baseline_B0_limit grid_autocorr=test_function support_ok=1_T_eq_exp_S_not_B0 f0_eq_1=1 fhat_nonneg=1_all_three F_weighted_BV=1_all_exponents q_BV=1 q_unweighted_integrable=0_impossible_for_class arch_integrand_at_0=finite_tent_grid_zero_plateau C1_plateau=1 C1_tent_grid=0 C2_any=0 f_nonneg_repo_extra=1_via_G_g_nonneg eq3_exact_regularity_wording=UNVERIFIED delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: task brief said "scored tent f", but scorers
  import plateau autocorrelation; tent is only the baseline
  and grid-autocorr a third shape. The three differ exactly
  where regularity bites (C¹ at 0). Rule: briefs naming an
  f must cite its defining file (`bddf_plateau.py` scored,
  tent baseline, `bddf_test_function.py` grid), never just
  "tent/scored f".
- Trouble: "autocorrelation ⇒ f≥0" is a tempting false
  shortcut (sign-changing G counterexample); repo discard
  needs G,g≥0 explicitly. Rule: cite nonnegativity of the
  *weight*, not of the autocorrelation construction.
- Measure: journal eq.(3) spot-check answers the C¹/C²
  question above; until then no mollification/re-scoring
  lane opens, and f-regularity is not re-litigated per t.
