# swarm117 lane129 moonshot66 — Score-based diffusion / denoising generative sampling of Mumford candidates

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**.
No Lean/GHA/git; this note is the only write. A killed moonshot is not
progress: H2 OPEN, span gap 1 on t17 4/5, t18 10/11, C19 5/6, t12 6/7,
closes=0.

## Distinctness

Checked titles of `drafts/swarm117_moonshot*.md` on disk (1–57, 59, 61
present at check time), `drafts/theories/` and `drafts/theories2/`
(t01–t25 ×2, B1–B50 range). Grep for
`score-based|denoising|diffusion model|DDPM|reverse SDE|generative`
over those files: no lane (the sole `diffusion` hit is moonshot29's
own novelty-grep list of absent terms). Nearest neighbours, different
mechanisms: moonshot18 is *discriminative* ML — train a classifier on
labelled `u`, rank unseen candidates by predicted screen score;
moonshot45 is MCMC/annealing moving on the exact bad-root energy `E`;
moonshot2 is a population GA on exact fitness. This lane is
*generative*: learn the score `∇ log p_σ(u)` of the distribution of
good (E=0 / low-E) Mumford coefficient vectors from positives only,
then sample new candidates by reverse diffusion (DDPM / score-SDE;
discrete variant D3PM), with no energy evaluations during generation.

## The moonshot

Missing generator on the gap slices: monic Mumford `u`, deg `m`,
small coeffs, `u | v² − f_t`, `f_t = 1 + 4(y + … + y^{2t−1})`, with
the missing kernel functional (e.g. C19 `c5+c6=1`). Necessary screen:
bad-root energy (crack30 count, as in moonshot45)

  E(u) = #{(p,r): p ∈ primes 5..101, r ∈ F_p, u(r)=0, u′(r)≠0,
           f_t(r) a nonzero non-residue mod p},

exact hits have E=0. Claim: good `u` concentrate near a learnable
low-dimensional manifold / structured distribution in coefficient
space (as diffusion models exploit for images/molecules), so a
denoiser trained on known hits and low-E samples from solved slices
generates fresh E=0 candidates in the gap slices at a rate far above
uniform box sampling, bypassing enumeration of boxes like C19 deg17
(~2.1×10⁹). Necessary conditions, all cheaply testable: (i) low-E
points cluster (pairwise distances ≪ uniform, coeff marginals
structured); (ii) an *oracle* denoiser — noise added to a true hit,
then rounded back, the best case any learned score could achieve —
recovers E=0 at noise scales σ large enough to move to a *new* point
(σ ≳ 0.75, where rounding no longer just returns the training hit);
(iii) a fitted score model (exact Gaussian score as best-case proxy)
samples E≤2 at ≫ uniform rate.

## Cheap test (run this lane, python3/numpy, seed 66, exact E)

Oracle diffusion around the two known t17 raising hits from
moonshot45 (deg8 coeffs c0..c7 `[1,-1,-2,1,2,0,-1,0]`, deg12
`[1,1,2,0,0,-2,-1,-2,0,0,2,1]`, both re-verified E=0 here);
sample `round(hit + σ·N(0,I))`, N=4000 per σ:

```
t17 deg8 : sigma=0.25 exact-hit 0.686  E=0 0.686  E<=2 0.686  meanE 6.19
           sigma=0.50 exact-hit 0.043  E=0 0.044  E<=2 0.046  meanE 13.73
           sigma=0.75 exact-hit 0.003  E=0 0.004  E<=2 0.006  meanE 13.31
           sigma=1.00 exact-hit 0.000  E=0 0.0003 E<=2 0.002  meanE 12.74
           uniform control              E=0 0.0003 E<=2 0.002  meanE 12.07
t17 deg12: sigma=0.25 exact-hit 0.550  E=0 0.550  E<=2 0.551  meanE 4.97
           sigma=0.50 exact-hit 0.010  E=0 0.011  E<=2 0.015  meanE 10.86
           sigma=0.75 exact-hit 0.000  E=0 0.000  E<=2 0.002  meanE 11.14
           sigma=1.00 exact-hit 0.000  E=0 0.000  E<=2 0.003  meanE 11.17
           uniform control              E=0 0.000  E<=2 0.003  meanE 11.70
```

Manifold/cluster test, t17 deg8, coeffs in −2..2, c0≠0, N=30000:
64 points with E≤2. Mean pairwise distance: low-E **5.60** vs all
points **5.62** (isotropic prediction √(2·m·var)=5.75) — no cluster,
no manifold. Coeff marginals of low-E ≈ uniform (means within ±0.64,
sds 1.24–1.64 vs 1.41 uniform; the one 0.64 mean is a 64-sample
fluctuation that does not survive into sampling, next line).
Best-case score proxy — sample from the exact Gaussian fit
(mean+covariance) to those 64 low-E points, round, N=20000:
E=0 rate 0.00025, E≤2 rate **0.00225 vs uniform 0.00213**
(enrichment 1.06×), meanE 12.04. A learned neural score can only do
worse than this oracle/Gaussian bound on the same data.

## Why killed

1. **No manifold to learn (fatal).** Low-E points are isotropic
   scatter at uniform pairwise distance; E=0 hits are isolated
   spikes (neighbours regress to mean E, moonshot45). Diffusion's
   entire advantage — score of a concentrated data distribution —
   has no object here. The arithmetic condition `u | v²−f_t` is a
   mod-p condition at every prime, discontinuous in coefficient
   space at scale 1, exactly the rounding scale.
2. **Oracle bound collapses to memorisation.** At σ≤0.5 the
   "generator" mostly returns the training hit itself (useless: it
   is already in the known span); at σ≥0.75, where samples are
   genuinely new, E=0/E≤2 rates equal uniform sampling. There is no
   intermediate σ with enrichment for *new* hits — the enrichment
   curve is exactly the rounding-survival curve of the memorised
   point.
3. **Zero-positive-class extrapolation (fatal for the actual
   target).** The missing generator is defined by a functional
   (e.g. C19 `c5+c6=1`) with zero examples among known hits by
   construction. A generative model trained on known-span positives
   samples from the known class; unlike a screen it has no signal
   pointing outside the span. Same obstruction moonshot18 noted for
   transfer, here without even a discriminative fallback.
4. **Data scarcity compounds it.** Positives per slice are O(1)–O(10)
   in dimension 8–17; score estimation needs orders of magnitude
   more, and generating low-E training data costs the same screen
   evaluations as direct search, at E≤2 rate ~0.2%.

Discrete diffusion (D3PM), flow matching, VAEs and normalising flows
share obstructions 1–3 verbatim (all learn `p(u)` of positives);
do not re-dispatch under those names. Pays 0 toward span gap /
delta_class / spectral tail.

## Friction footer

- Friction: moonshot45's hit vectors are listed including the leading
  coefficient; dropping it (c0..c_{m−1} convention) had to be
  re-verified by E=0 check before use — a reversed-convention control
  gave E=23/E=9, confirming the convention. Rule (repeat of B31
  lesson): every lane reusing a banked `u` states coefficient order
  and re-verifies E=0 in-lane before quoting rates.
- Friction: parallel lanes 58/60/62–65 not on disk at distinctness
  check; distinctness is certified only against on-disk titles plus
  theories/theories2. Rule: novelty grep must be re-run by the
  integrating lane once the full swarm117 set lands.
- No Lean/GHA/git run; caps untouched; only this file written.
