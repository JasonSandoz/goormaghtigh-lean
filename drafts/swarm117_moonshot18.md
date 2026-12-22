# swarm117 lane73 moonshot18 — Learned surrogate / ML ranking of Mumford u candidates

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test scripts
in `/tmp/m18_test.py`, `/tmp/m18_test2.py`). **A killed moonshot is
not progress:** H2 OPEN, C19 span 5/6 (missing functional
`c5+c6=1`, isoUsed=1, kerDimUpper=7, GRH=1), delta_paid=0,
closes=0.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/`
(t01–t25), `drafts/theories2/` (t01–t25), `drafts/b26_*.py`
(B26–B50 headers), `drafts/batchP*.md`, and
`drafts/swarm117_moonshot*.md` for `neural`, `machine learning`,
`FunSearch`, `AlphaTensor`, `transformer`, `gradient boost`,
`random forest`, `logistic regression`, `surrogate model`,
`learned heuristic`: **only hit is moonshot2's own novelty grep
listing `neural`/`machine learning` as absent.** Moonshots 15–17
were not on disk at check time; on-disk swarm117 moonshots are
1–10, 12–14 (square sieve, GA/hill-climbing, determinant method,
Vieta jumping, Wagner assembly, affine sieve, CDCL/SMT,
Coppersmith, NFS index calculus, Mason–Stothers, Gröbner/XL,
quantum ×2). None learns a model from labelled candidates:
moonshot2's GA optimises the exact screen fitness directly with
no training/generalisation step. This lane is the
FunSearch/ML-guided-Diophantine-search idea (learn a surrogate
from labelled examples, rank unseen candidates by predicted
score), which is distinct from all of the above and from
B1–B50.

## The moonshot

C19: `X² = f(y)`, genus 18. A closing generator is a monic
Mumford `u` (deg `m ≤ 18`, `u | v²−f`) with kernel coords
`c5+c6=1`. Dense territory (e.g. deg14, coeffs in `[−3,3]`,
box `7¹⁴ ≈ 6.8×10¹¹`) is unexhaustable lane-wise. Necessary
condition for a hit: `Norm(f mod u)` is a rational square, hence
a quadratic residue or 0 mod p for every prime p.

Moonshot: **learn the screen.** Generate labelled training data
`u ↦ (Legendre symbol of Norm(f mod u) mod p, 20-prime screen
fitness)` with the banked batch screen, train a classifier
(linear / quadratic-feature logistic, MLP), and use it to rank
unseen `u` in the dense box, exact-screening only the predicted
top tail. If the symbol/fitness function has learnable
low-complexity structure in the coefficients (as ML-guided
search has exploited in other Diophantine settings), ranking
enrichment at the tail could beat uniform enumeration by orders
of magnitude, and inference is far cheaper per candidate than
the determinant screen. A transfer variant (train on slices
with known generators, predict C19 coords) is dead a priori and
not tested: the missing functional `c5+c6=1` has **zero**
positive examples in the known base by construction, so there
is no positive class to learn.

Kill criteria (pre-registered in effect): held-out AUC ≈ 0.5
and/or top-1% tail enrichment ≈ 1 at the target degree m=14,
with a working-pipeline positive control, kills it. Note the
economics bar: training labels cost one exact screen each, so
the surrogate must generalise to unseen candidates with large
tail enrichment (a 20/20 screen-passer has base rate ~2⁻²⁰;
an exact hit is far rarer) merely to break even against
screening those candidates directly.

## Cheap test (run here, python3 + numpy, EXIT:0 on follow-up)

Reused the banked screen `crack19.batch_norm_mod_p` (batch
determinant of multiplication-by-`f mod u` over F_p). No
sklearn on this box, so models are hand-rolled numpy: linear
logistic, quadratic-feature logistic (all pairwise products,
133 features at m=14), MLP(128,128) with Adam. Seeds fixed
(20261221 / 777). Calibration: known C19 hit crack20
`u=y⁷−y⁶−1` scores fitness **20/20** over primes 101…197, so
the label function is the right one.

**Main test, m=14 dense box, coeffs uniform `[−3,3]`, c₀≠0,
60,000 samples (40k train / 20k test), 20-prime fitness:**
fitness mean 10.083, sd 2.247, max 19 — symbols are ~fair coins.

| target | base rate | AUC linear | AUC quadratic | AUC MLP | MLP train AUC |
|---|---|---|---|---|---|
| symbol mod 101 | 0.499 | 0.496 | 0.502 | 0.503 | 0.681 |
| fitness ≥ 14 | 0.061 | 0.498 | 0.496 | 0.495 | 0.798 |

Held-out AUC is chance for every model class, while MLP train
AUC 0.68–0.80 shows pure memorisation with zero generalisation.

**Tail ranking (the statistic that would have to pay):** top-1%
of the 20k test pool by predicted score had mean fitness
10.10–10.26 vs base 10.07, and fitness≥14 rate 0.070–0.105 vs
base 0.061 — but that top slice is only n=200, so a fresh-pool
replication was run: m=14, 300,000 new samples, symbol mod 101,
train 100k / test 200k. Linear AUC 0.4998, top-1% rate 0.4915
vs base 0.4985; quadratic AUC 0.4986, top-1% rate 0.5185 vs
base 0.4985 (n=2000, ~1.8σ, and the linear model is below
base). **No replicable tail enrichment** — the apparent
enrichment in the first run was small-slice noise.

**Positive controls (pipeline can learn when structure exists):**
(i) Synthetic quadratic-threshold label on the same m=14 inputs:
AUC 0.999 for both quadratic logistic and MLP. (ii) Scaling in
degree: symbol mod 101 at m=3 (box 7³=343) gives quadratic AUC
0.574 — some low-degree structure is learnable when the box is
tiny — but by m=7 (box 7⁷) AUC is already 0.496 linear / 0.499
quadratic, and m=14 is chance. Whatever algebraic structure
the determinant-symbol function has, its effective complexity
outgrows any feasible training set well before the target
degree; this matches moonshot2's landscape measurement
(single-coefficient mutation flips ~42% of symbols,
parent–mutant fitness correlation ~0.16) from the learning
side.

## Verdict

**KILLED.** `RESULT swarm117_moonshot18 learned_surrogate=1
m14_AUC=0.495-0.503 tail_enrichment_fresh=~1.0
control_synthetic_AUC=0.999 m3_quad_AUC=0.574 m7_AUC=~0.50
verdict=killed delta_paid=0 closes=0 EXIT:0` (follow-up script;
first script's controls were cut by its own 280 s timeout,
EXIT:124, and were completed in the leaner follow-up — numbers
above are from the two runs as labelled).

Scaling up does not rescue it: more training data is paid for
in exact screens of candidates that could simply have been
screened as search, the generalisation gap is already total at
m=7 with 30k training samples against a 7⁷ box, and the needed
tail enrichment is orders of magnitude, not the ≤1.04×
(non-replicating) wobble observed. Bigger architectures
(transformers, gradient boosting) change the function class,
not the label economics or the pseudorandomness of the symbol
function at this degree; do not re-staff as "ML ranking" in
another architecture without a prior reason to believe the
symbol function has structure at m≥7 that quadratic features
and an MLP both miss entirely. This says nothing against the
priced exhaustive lanes (deg17 w7 |3|, (16,8) rerun, etc. in
`swarm116_moonshot_ledger.md` / `swarm117_c19_gap.md`), which
remain the live C19 producer route; a hit there would still
owe iso discharge + saturation + Coleman fusion + delta_class.

## Friction footer

- No sklearn/torch on the box: hand-rolled numpy MLP is slow
  enough that the first script hit its 280 s timeout during
  the controls (EXIT:124) after banking the main m=14 numbers.
  Rule: for numpy-only ML lanes, budget MLP training first or
  drop it — the logistic/quadratic models carried the verdict
  and reran in 30 s total in the follow-up.
- Tail statistics on n=200 top-slices manufactured a fake
  1.7× enrichment (fitness≥14 rate 0.105 vs 0.061) that a
  fresh 200k pool erased. Rule: any ranking/enrichment claim
  needs a fresh-pool replication with top-slice n ≥ 2000
  before it is quoted, even as a lead.
- Guessed: nothing about H2 state; C19 span/functional/ceilings
  quoted from `drafts/swarm117_c19_gap.md` and
  `drafts/swarm116_moonshot_ledger.md`, HEAD from `git log`.
  Moonshots 15–17 absence is as of this lane's check only.
