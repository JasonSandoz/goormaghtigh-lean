# swarm130 moonshot215 (swarm117 series) — James–Stein / empirical-Bayes shrinkage estimator for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title fixed first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (1–214 on disk; 214 = HMM/Viterbi–
Baum–Welch) and `drafts/theories/`, `drafts/theories2/` (B1–B50
territory) for
`james.stein|empirical.bayes|shrinkage estimator|risk dominance|stein.*estimator`
= 0 hits. Nearest neighbours, different mechanisms: moonshot203
(Chen–Stein Poisson approximation / Stein's method — distributional
approximation, not a shrinkage estimator; the word "shrinkage" in
moonshot28 is heavy-character shrinkage, not estimation), 167
(GP Bayesian optimisation), 164 (conformal prediction), 214
(HMM decoding), 114 (e-values/test martingales). None is
James–Stein risk-dominance / empirical-Bayes posterior-mean
shrinkage. This lane: James–Stein shrinkage.

## The idea

Lift the known orbit-divisor coordinate vectors to `R^6`, model
them as noisy observations `X ~ N(θ, I_6)` of an unknown mean `θ`
identified with the missing generator, and apply the James–Stein
estimator `δ_JS(X) = (1 − (d−2)/‖X‖²) X` with `d=6` — which
strictly dominates the MLE `X` in total mean-squared error for
`d ≥ 3` — or its empirical-Bayes form, posterior mean
`w·X̄ + (1−w)·μ` under a Gaussian prior. Claim: shrinkage
"denoises" the pooled known divisors toward the true missing
generator, and rounding `δ_JS` gives a `φ=1` candidate (C19;
same shape t12), or the risk gain certifies one exists.

## Cheap test (run, exact, `/tmp/m215.py`, EXIT:0)

C19-shaped model in a `φ`-coordinate basis: `F2^6 ≅ F2^5 × F2`
with `φ` = last coordinate, known span `S = ker φ` (`|S|=32`),
0/1 lift to `R^6`, so the real linear functional `L(x)=x_6` is
0 on every known point and 1 on coset lifts. Exact rational
arithmetic (`Fraction`):

```
JS factor by weight k in first5: {0: singular (||x||^2=0), 1: -3, 2: -1, 3: -1/3, 4: 0, 5: 1/5}
weight counts: {0: 1, 1: 5, 2: 10, 3: 10, 4: 5, 5: 1}
known pts JS phi(rounded) !=0 count: 0 /32
mean: ['1/2','1/2','1/2','1/2','1/2','0'] norm2: 5/4 JS factor: -11/5
JS delta: ['-11/10','-11/10','-11/10','-11/10','-11/10','0'] positive-part factor: 0
EB w=0,1/4,1/2,3/4,1: delta_last=0 in every case
risk_MLE(theta=0)=6 risk_JS(theta=0)=2 gain=4
worlds A/B input identical=True JS output identical=True distinguishes=False
```

The risk computation is the genuine James–Stein gain, checked
exactly at `θ=0`: `risk_JS = d − (d−2)²·E[1/χ²_d]
= 6 − 16·(1/4) = 2 < 6 = risk_MLE`. The estimator really does
dominate — in the invented Gaussian model, for Euclidean loss.

## Why it dies (scalar shrinkage cannot leave the known span, exact in the model)

1. **`δ_JS` is a scalar multiple of its input, so `L(δ_JS)=0`
   identically.** Every known lift has last coordinate 0; the JS
   factor (whatever its sign: `−3, −1, −1/3, 0, 1/5` by weight,
   `−11/5` on the pooled mean, positive-part variant `0`) multiplies
   that 0. All 32 known points round to `φ=0`; the pooled estimate
   `(−11/10,…,−11/10,0)` rounds to `(1,1,1,1,1,0) mod 2`, still
   `φ=0`. Empirical Bayes with prior mean `μ=0` (or any `φ=0` `μ`)
   is a convex combination of `φ=0` points: last coordinate exactly
   0 for every weight `w∈[0,1]`. Shrinkage toward the origin or a
   known-side prior is confined to the real span `R^5×{0}` of the
   known lifts — by construction it can never output the missing
   coset direction. Same for t12 with its two missing functionals.
2. **The only escape smuggles the answer into the prior.** Choosing
   `μ` with `L(μ)=1` names a coset point by hand. Coset points are
   trivial to name (32 in the model); what is missing is a
   *screen-good* one, and the posterior mean `w·X̄+(1−w)·μ` contains
   no screen arithmetic that could certify `μ`, or its rounding,
   screen-good. The prior would be doing 100% of the work and the
   shrinkage 0%.
3. **Risk dominance is for the wrong loss in an invented model.**
   There is no Gaussian noise: coordinates are exact `F2` screen
   data, and `θ` is not a mean of known divisors. Even granting the
   model, MSE dominance over `R^6` (gain exactly 4 at `θ=0`, →0 as
   `‖θ‖→∞`) says nothing about hitting a discrete screen-good set
   after rounding, and nothing about existence: worlds A (a good
   `φ=1` generator exists) and B (none) have identical known-side
   input, hence identical `δ_JS` output. The estimator cannot
   distinguish them, so it certifies neither existence nor a
   candidate. Output type is a real vector, not a divisor: pays 0
   toward span, saturation, cond2, Coleman, or δ_class; no
   Lean-checkable artefact. (Also `δ_JS` is singular at `X=0`,
   one of the 32 model points, needing an ad-hoc convention.)

Do not retry with positive-part JS (factor 0 on the pooled mean,
still `L=0`), shrinkage toward a nonzero known-side target (same
span confinement), coordinate-wise / James–Stein variants with
diagonal shrinkage matrices estimated from known-side data (the
`φ`-coordinate row is fit to all-zero data), or as a search prior
(identical in worlds A and B, so zero information about which
world we are in).

Salvage: none for H2.

`RESULT swarm130_moonshot215 theory=james_stein_empirical_bayes_shrinkage novel=1 risk_JS_theta0=2 risk_MLE=6 JS_phi_nonzero=0/32 pooled_factor=-11/5 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep distinctness was clean (0 hits incl. 214);
  the one naming trap was moonshot203 Chen–Stein — checked it is
  Poisson approximation, a different Stein mechanism, and flagged
  it explicitly rather than claiming the word "Stein" was unused.
- Using a `φ`-coordinate basis for the lift kept the kill honest:
  in raw `(c5,c6)` coordinates `φ=0` points can have `c5+c6=2`
  over `R`, which would have muddied the scalar-invariance argument.
- Recurring shape, again: a method whose input is only known-side
  data and whose output is a scalar/convex combination of it is
  confined to the known span and world-A/B invariant; check that
  before formalising the method.
