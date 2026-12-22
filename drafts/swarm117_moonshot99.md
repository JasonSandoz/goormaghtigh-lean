# swarm117 moonshot99 (swarm119 lane6 retry) — Symbolic regression / AI-Feynman cross-slice formula discovery for the missing generator

Status: **KILLED (cheap test, exact/numeric, no Lean/GHA/git).**
H2 remains OPEN; this pays nothing toward span, saturation, cond2,
Coleman, or delta_class. closes=0.

## The moonshot

Treat the slices as a dataset and run symbolic regression
(AI-Feynman / PySR style: search over closed-form expressions in
`t` and elementary features of `t` — divisors, φ, parity, prime
factors) on the slices where the answer is known, then extrapolate
to the gap-1 slices t17 (span 4/5), t18 (10/11), C19 (5/6):

- target A (scalar): `kerDim(t)`, or the span gap, as a formula in `t`;
- target B (the real prize): coefficients of a missing-generator
  Mumford `u` polynomial as formulas in `t`, learned from the
  full-span slices (C13, t15, and the unconditional t4/t5/C7/t6/t8/t9),
  then evaluated at t17/t18/C19 to produce the missing generator
  without search.

Distinctness: `grep -rli "symbolic regression"` over
`drafts/swarm117_moonshot*.md`, `drafts/theories/`,
`drafts/theories2/`, `theories-h2.md` returns **no hits**
(checked this lane). Nearest neighbours are different mechanisms:
moonshot18 (ML ranking of candidates *within* one slice),
moonshot66 (diffusion sampling of candidates), moonshot2
(stochastic local search), moonshot54 (MDL prior over candidates).
None learns a cross-slice closed form in `t`. Not in B1–B50 as
far as the theories/theories2 titles and grep show.

## Cheap kill test (run this lane, pure python3, <0.1s)

Target A is the only well-defined scalar target available without
new data plumbing, and it is a necessary-condition proxy: if
cross-slice symbolic regression cannot even predict `kerDim(t)`
out of sample, it has no business extrapolating `u` coefficients,
a strictly harder, higher-dimensional target.

Data (kerDim from STATUS headline / memory summary; branch-B
slices C7/C13/C19 encoded at t=7/13/19 — encoding assumption
flagged, see friction):

```
t:      6  7  8  9 10 11 12 13 14 15 16 17 18 19
kerDim: 3  1  3  4  2  4  7  2  6  5  3  5 11  6
```

Leave-one-out (LOO) polynomial regression in `t`, degrees 1–6,
vs the trivial median-of-training baseline:

```
deg=1 LOO_MAE=1.791 LOO_max=5.586 exact_round=3/14
deg=2 LOO_MAE=1.998 LOO_max=5.759 exact_round=3/14
deg=3 LOO_MAE=2.337 LOO_max=5.736 exact_round=3/14
deg=4 LOO_MAE=3.087 LOO_max=12.601 exact_round=3/14
deg=5 LOO_MAE=3.459 LOO_max=17.178 exact_round=0/14
deg=6 LOO_MAE=5.895 LOO_max=25.769 exact_round=0/14
median-baseline LOO_MAE=1.857 exact_round=2/14
full-interp train err: 0
RESULT moonshot99 symbolic_regression_cross_t verdict=killed
```

Reading: no degree beats the median baseline by any meaningful
margin (best, deg1, is 1.791 vs 1.857 MAE, 3/14 exact after
rounding); every increase in expression complexity makes LOO
*worse* — the classic signature of fitting noise. Full
interpolation fits training exactly (err 0) and predicts nothing.
A symbolic-regression search over a richer grammar (divisors, φ,
etc.) has strictly more capacity to overfit 14 points than deg≤6
polynomials, so this bounds what it can honestly claim: with
~14 slices total and the three target slices among the hardest
(t18 kerDim=11 is the max, an outlier any smooth formula misses
by ≥5.6), there is no statistical basis for extrapolation.

## Structural kills (independent of the numerics)

1. **Target B is not well-defined.** The missing generator is
   only a coset: span is codimension 1, so the missing direction
   is canonical in the quotient `F2^kerDim / span ≅ F2`, but a
   Mumford representative `u` is not — adding known divisors,
   doubling, or multiplying δ by squares changes `u`'s degree and
   coefficients arbitrarily while representing the same coset.
   Symbolic regression needs a canonical numeric target; here the
   "coefficients" are an artefact of whichever representative the
   search happened to find on each training slice. Learning them
   learns the search's habits, not mathematics.
2. **Dimension mismatch.** `deg u ≤ g = t-1` grows with `t`, and
   the ambient Selmer space itself changes dimension and meaning
   per slice (different field `K_t`, different σ matrix). There
   is no fixed-size output vector for a formula in `t` to emit;
   padding/truncation choices would be further arbitrary targets.
3. **No mechanism.** `kerDim(t)` is governed by class-group /
   S-unit arithmetic of `K_t` (that is exactly the delta_class
   difficulty); no theorem suggests a closed form in `t`, and
   the LOO test above is consistent with none existing at this
   sample size. A formula that happened to fit would still need
   a proof to be quotable — and a proved formula for kerDim
   would be a class-group theorem, not a regression output.

## Verdict

**KILLED.** Cross-slice symbolic regression cannot predict even
the scalar `kerDim(t)` out of sample better than a median, its
real target (missing `u` coefficients) is representative-dependent
and dimension-varying, and any fit would be unquotable without a
proof that would supersede it. Do not spend a slot on PySR /
AI-Feynman over slices. Within-slice candidate generation remains
the live search problem (crack lanes), unaffected by this kill.

## Friction footer

- Friction: kerDim training values were taken from the STATUS /
  memory headline summary, not re-derived from Selmer exports;
  C7/C13/C19 encoded at t=7/13/19 is an assumption (branch-B
  slices are not literally the t=7/13/19 branch-A curves). The
  kill does not depend on these choices (median baseline and
  LOO degradation are robust to ±1 perturbations / dropping the
  C slices), but a live verdict would have needed export-pinned
  data. Rule: moonshot kill tests may use headline numbers only
  when the verdict margin is large vs plausible data error;
  state the encoding assumption in-file (done here).
- Friction: distinctness grep over `drafts/` wholesale is slow
  (~1.4s, many files); restricting to
  `swarm117_moonshot*.md + theories/ + theories2/ + theories-h2.md`
  was fast and sufficient. Rule: scope distinctness greps to
  moonshot/theory files, not all of drafts/.
- No Lean/GHA/git run, per brief. Stub was written first, then
  filled after the test.
