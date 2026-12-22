# swarm119 moonshot147 (swarm117 series) — Information geometry / Fisher–Rao natural-gradient geometry of the prime-screen likelihood for the missing generator

## 0. Verdict first

**KILLED** (structural, cheap test below). The Fisher–Rao metric of any
smoothed prime-screen likelihood is a weighted Gram matrix of the screen
Jacobian: it contains exactly the information already in that Jacobian, its
null space is the Jacobian's null space, and as the smoothing is removed to
recover the true deterministic screens its condition number explodes
(9 → 10¹² over the tested temperature range). It produces no divisor, no
certificate, and no direction that plain linear algebra on the screens does
not already give. Do not staff.

## 1. The moonshot as proposed

State of play it would attack: orbit-divisor span gap 1 on the hard slices
(t17 4/5, t18 10/11, C19 5/6) — one more independent generator needed at
each, plus saturation/Coleman fusion and δ_class. Nothing here touches
δ_class; the target would be the missing generator only.

Proposal: parametrize a candidate by continuous θ ∈ ℝ^d (d = kerDim scale,
e.g. d = 6 at C19), model each prime screen outcome as Bernoulli with
P(pass) = σ(a_p·θ / T) for screen vector a_p and temperature T, and use
information geometry on the resulting statistical manifold:

- Fisher–Rao metric G(θ) = Σ_p T⁻² σ′(a_p·θ/T) a_p a_pᵀ as a Riemannian
  metric; follow natural-gradient / geodesic flow toward the all-pass region.
- Smallest-eigenvalue eigenvector of G as "the least-screened direction" =
  candidate missing-generator direction.
- Jeffreys prior ∝ √det G / Fisher volume to weight candidate regions;
  Cramér–Rao bound to certify how well θ is determined by the screens.

Distinctness: `grep -ril 'Fisher information|information geometry' drafts/`
returns 0 files; not in B1–B50 or moonshot1–146 titles. Adjacent but
different mechanisms: moonshot73 (Kalman/D-optimal sensor placement — design
of which primes to query, not likelihood-manifold geometry), moonshot114
(e-values/test martingales), moonshot40 (optimal transport), moonshot24
(belief propagation), moonshot45 (annealing temperature as search heuristic,
no metric), moonshot28 (Walsh/Fourier — see §3.3 for where this collapses
into it).

## 2. Cheap test (run, toy at C19 scale d = 6)

Random screen matrix A (40×6), random θ, exact Fisher matrix of the logistic
model above; plus two structural checks. Python/numpy, seed 147, seconds.

```
T=1    eig_min=9.903e-01 eig_max=9.289e+00 cond=9.380e+00
T=0.3  eig_min=3.015e-01 eig_max=2.201e+01 cond=7.301e+01
T=0.1  eig_min=2.694e-03 eig_max=3.676e+01 cond=1.365e+04
T=0.03 eig_min=4.181e-12 eig_max=3.516e+00 cond=8.409e+11
T=0.01 eig_min~0 (numerically singular)
m=5<d=6: eig_min=9.788e-18, |A5 v_min|=3.973e-15   (Fisher-null = Jacobian-null)
parity screen, all 64 vertices of {±1}^6: best linear-logit R2=0.0000,
  max|coef|=1.94e-16
```

## 3. Why it is killed

1. **No new information (data-processing).** G = JᵀWJ with J the Jacobian of
   the screen logits and W diagonal weights. Hence rank(G) ≤ rank(J) and
   null(G) = null(J) exactly (test line 6: |A₅v_min| ≈ 4×10⁻¹⁵). The
   "least-screened direction" is the smallest singular vector of a weighted
   screen matrix — ordinary SVD of data already in hand. If the missing
   direction is invisible to the screens, Fisher geometry is blind to it in
   exactly the same way; if it is visible, linear algebra already sees it.
   A metric built as a function of the screens cannot manufacture a
   generator the screens don't determine.
2. **The statistical model does not exist.** True screens are deterministic
   (pass/fail, probabilities 0/1): Fisher regularity fails at the boundary
   and G is undefined for the actual problem. The temperature T that makes
   G exist is arbitrary, and the geometry is an artefact of it: cond(G)
   runs 9.4 → 7.3×10¹ → 1.4×10⁴ → 8.4×10¹¹ as T: 1 → 0.03 (weights
   σ′(z/T)/T² concentrate on screens near their decision boundary and die
   exponentially off it). Jeffreys prior √det G, geodesics, and the
   Cramér–Rao bound all inherit this T-dependence; Cramér–Rao in any case
   bounds estimator variance under sampling noise that is not present —
   there is no noise, there is an exact Diophantine condition. Natural
   gradient on the smoothed loss is just Newton/IRLS on a logistic
   surrogate, with no rounding control back to an integral Mumford vector
   and no certificate.
3. **Misspecification at the F₂ level.** Selmer/screen conditions are
   F₂-linear in the exponent vector; in ±1 coordinates an F₂-linear screen
   is a parity function, which is a pure degree-d Walsh character,
   orthogonal to every linear logit (test: R² = 0.0000 exactly, coefficients
   ~10⁻¹⁶). So the logistic-linear likelihood cannot even represent one
   screen, let alone their conjunction. Repairing it needs interaction
   features up to degree d — that is moonshot28's Walsh machinery with 2^d
   features — or a learned likelihood, which is moonshot18/66's surrogate.
   Either repair abandons information geometry as the mechanism.
4. **Wrong target shape.** The gap is one explicit independent vector in a
   known span quotient (span gap 1), not a poorly-conditioned continuous
   estimation problem. Near-null Fisher directions conflate "weakly
   screened" with "passes all screens exactly"; only the latter, plus
   independence from the known span and saturation, counts, and none of
   those are metric notions.

## 4. Verdict and reopen condition

KILLED as producer and as heuristic: every output (metric, eigen-directions,
Jeffreys weights, natural-gradient path) is a T-dependent reweighting of
the screen Jacobian, the underlying likelihood is misspecified for parity
screens, and nothing emitted is checkable as a generator. Reopen only if a
genuinely stochastic observation model for screens appears (it does not —
screens are exact local conditions), or if someone exhibits a likelihood
family whose Fisher metric is *not* a Gram matrix of already-known screen
data. Do not re-propose as "natural-gradient Mumford search" or
"Fisher-volume candidate weighting"; both are this, killed.

## Friction footer

- Friction: several first-choice topics (Pila–Wilkie/o-minimal, Stark units,
  Iwasawa/p-adic L) turned out already covered in theories/theories2 despite
  absent moonshot titles — title sweep alone is insufficient; a keyword grep
  over all of `drafts/` is what established novelty here (Fisher/information
  geometry: 0 hits).
- Rule candidate: moonshot novelty check = titles of moonshot1–146 **plus**
  keyword grep across `drafts/` including theories*/B-series, before writing
  the stub.
- No Lean/GHA/git run, per brief. Toy test is structural (rank/null/scaling/
  parity orthogonality), so no repo data was needed and none is claimed.
