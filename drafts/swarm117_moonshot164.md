# swarm119 moonshot164 (swarm117 series) — Conformal prediction / split-conformal coverage sets for the missing generator

Status: **KILLED** (exact granularity bound + exchangeability failure).
No Lean/GHA/git. delta_paid=0, closes=0. Nothing here touches
saturation, cond2, Coleman fusion, or delta_class.

## Distinctness

Checked titles of swarm117 moonshots 1–163 as present on disk
(159/160 still TBD/pending titles, 161–163 absent at read time) and
grepped `conformal` over moonshots + theories/theories2 (B1–B50):
only hit is 157 SLE, where "conformal" means conformal invariance of
a random curve — a different subject from conformal *prediction*
(Vovk / Lei et al. distribution-free coverage). Nearest neighbours
are different mechanisms: 114 anytime-valid e-values/test martingales
(sequential testing, Ville), 131 Gittins optimal stopping, 70
no-regret/Nash, 60 Shapley allocation. None is split-conformal
calibration-quantile prediction sets.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim): t12 6/7,
t17 4/5, t18 10/11, C19 5/6. Fit any score `s(u)` on Mumford
candidates (height, bad-root count, prime-screen profile, a learned
ranker), calibrate a nonconformity quantile `qhat` on the known
generators (or on other slices), and form the prediction set
`C = {u in box : s(u) <= qhat}`. Conformal theory promises
`P(missing generator in C) >= 1 - alpha` distribution-free, for any
score. Hope: if `C` provably contains no class outside the known
span, saturation follows at confidence `1 - alpha` — and pushing
`alpha -> 0` (or pooling calibration across slices) supposedly
closes the gap without finding the generator or proving it absent.

## Cheap exact test 1: granularity — alpha can never reach 0

A conformal p-value / miscoverage level with `n` calibration points
is a multiple of `1/(n+1)`; the smallest attainable nonzero level
is `1/(n+1)`, and `alpha = 0` forces `qhat = +infinity`, i.e.
`C` = the whole box (trivial set, excludes nothing). Calibrating on
the known span of each gap slice:

| slice | n_cal = known span | kerDim | min attainable alpha = 1/(n+1) |
|---|---|---|---|
| t12 | 6  | 7  | 0.143 |
| t17 | 4  | 5  | 0.200 |
| t18 | 10 | 11 | 0.091 |
| C19 | 5  | 6  | 0.167 |

So even with a *perfect* score, the strongest statement available
is "saturated with >= 80–91% coverage" — a probabilistic claim
about a random draw, not a proof about this curve. H2/LTS needs
alpha exactly 0 on a fixed slice, which is precisely the trivial
set. Pooling calibration across all slices only shrinks
`1/(n+1)` toward, never to, 0, at the cost of worse
exchangeability (below). No finite calibration set certifies
absence; this is arithmetic, not a modelling choice.

## Cheap exact test 2: exchangeability fails by construction and in data

Conformal validity rests entirely on calibration and test points
being exchangeable. Here they are not, twice over:

1. **Selection bias is the definition of the problem.** Calibration
   points are generators already found (orbit divisors, small
   height, in the known span); the test point is, by hypothesis, a
   generator *outside* that span that the same search missed.
   Conditioning calibration on "found" and test on "not found"
   breaks exchangeability maximally — the score distribution of
   missing generators is exactly what we do not know, and t9's D1
   (degree 8, found late) is the standing warning that the missing
   one need not resemble the known ones.
2. **Slices are not exchangeable either.** Exact degree-2 local
   screen densities `rho_p` (good `(a,b) mod p` count / p^2, via
   `drafts/crack4.py:remainder_mod_quad`, `(c,d)` existence mod p):

   | t | p=2 | p=3 | p=5 | p=7 | p=11 |
   |---|---|---|---|---|---|
   | 12 | 4/4 | 9/9 | 11/25 | 43/49 | 38/121 |
   | 17 | 4/4 | 6/9 | 8/25 | 25/49 | 41/121 |
   | 18 | 4/4 | 8/9 | 10/25 | 38/49 | 57/121 |
   | 19 | 4/4 | 3/9 | 12/25 | 24/49 | 51/121 |

   The screen law itself changes with t (rho_3 ranges 1/3 to 1), so
   permuting calibration slices with the target slice does not
   preserve the joint distribution. Weighted/conditional conformal
   variants repair this only by assuming a known likelihood ratio
   or covariate-shift model — i.e. by assuming the arithmetic input
   we are trying to prove. Distribution-free *conditional* coverage
   (coverage at this specific t, this specific coset — the only
   coverage H2 can use) is known to force trivial sets without
   such assumptions.

## Why it is dead in principle, not just numerically

1. **Wrong type of statement.** Coverage is marginal over a random
   calibration/test draw. There is no draw: t17 is t17. A 90%
   prediction set that happens to contain no unknown class is
   consistent with the missing generator sitting in the excluded
   10% for this slice, forever. Lean cannot consume it; neither
   can LTS.
2. **No search saving.** Checking "`C` contains no class outside
   the known span" still requires enumerating/searching `C` inside
   the Mumford box and computing Selmer coordinates — the existing
   bottleneck. The quantile only reorders/prunes heuristically,
   which the sieve already does with exact local information
   instead of a calibrated guess.
3. **Score freedom is a liability, not power.** Distribution-free
   validity holds for *any* score precisely because it says
   nothing about any particular score's set being small or correct
   conditionally; a score tuned on the known generators is tuned
   on the found class (point 1 above).

Residual value: none for the proof. At most, a calibrated score is
one more heuristic ranker for ordering a box search, dominated by
exact prime screens. Do not dispatch follow-ups.

## Friction footer

- Friction: moonshot numbering still racy — 159/160 are TBD/pending
  titles and 161–163 were absent at read time, so distinctness
  rests on titles present + keyword grep, with in-flight lanes
  unknowable. Title-first rule followed here; lanes that leave TBD
  titles (159/160) are the residue.
- Friction: `conformal` grep false-positive on 157 (conformal
  invariance vs conformal prediction) — keyword distinctness checks
  need a human read of hits, not just hit counts.
- Friction: none in tooling; exact rho_p test reused
  `crack4.remainder_mod_quad` and ran in <1 s.
