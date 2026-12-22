# swarm117 lane18 moonshot2 — Stochastic local search (GA / hill-climbing) for the C19 missing generator

One new moonshot, cheap test run, verdict below. No Lean/GHA/git
run; this note is the only repo write (test script in `/tmp`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6
(missing functional `c5+c6=1`, isoUsed=1, kerDimUpper=7, GRH=1),
delta_paid=0, closes=0.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers) for
`genetic`, `annealing`, `simulated`, `neural`, `machine learning`,
`reinforcement`: **zero hits**. Distinct from moonshot1
(square sieve / delta method, killed) and from adjacent listed
work: exhaustive Mumford-u boxes (crack19–101), LLL/BKZ class-group
certificates (theories t11), inverse-descent α+unit-lattice
reduction (swarm112_c19_theory R1 — LLL on the unit lattice, not
stochastic search over u coefficients).

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18. A closing
generator is a monic Mumford `u` (deg `m ≤ 18`, `u | v²−f`) with
kernel coords `c5+c6=1`. Exhaustive boxes have killed ~2.81B
candidates at deg13–16 w7 |3| etc. (swarm116_moonshot_ledger),
but dense territory (w≥8, |c|≤3, deg14–16) is unstaffed and the
full deg14 box `7¹⁴ ≈ 6.8×10¹¹` is unexhaustable lane-wise.

Moonshot: don't enumerate — **optimise**. Necessary condition for
a hit: `Norm(f mod u)` is a rational square, hence a quadratic
residue or 0 mod p for every prime p. Define fitness
`S(u) = #{p in P : (Norm(f mod u)/p) ∈ {0,+1}}` over a prime set
P, and run genetic / hill-climbing search over coefficient vectors
`c₀..c_{m−1} ∈ [−3,3]`, `c₀≠0`, single-coefficient ±1 mutations,
elitist selection. If the fitness landscape has usable gradient
(nearby u ⇒ correlated symbols), local search should reach the
screen-passing corner `S = |P|` far cheaper than enumeration, and
survivors get the exact norm-square + `v`-reconstruction +
coords test already in the crack pipeline. This is the standard
hope behind GA/annealing on Diophantine search; it has never been
tested on this landscape.

## Cheap test (run here, python3 + numpy, ~47 s, EXIT:0)

Reused the banked screen `crack19.batch_norm_mod_p` (batch
determinant of multiplication-by-`f mod u` over F_p) with
P = 20 primes 101…197. Seed 20261221.

**Calibration (fitness function is correct):** known C19 hits all
score 20/20 — crack20 `u=y⁷−y⁶−1`, `u=Φ₁₄` (coeffs
`[1,−1,1,−1,1,−1]`), `u=Φ₇`. Random u: mean fitness 10.1/20,
sd 2.24 — symbols are ~fair coins, as expected.

**Landscape structure (the kill):** a single ±1 coefficient
mutation flips **42.0%** (m=7) / **42.3%** (m=14) of the 20
symbols; parent–mutant fitness correlation is only **0.16–0.17**.
The landscape is essentially pseudorandom at mutation scale —
there is no gradient to climb, only selection noise.

**Equal-budget tail comparison (30,720 evaluations each):**

| m | random mean / max | hill-climb final mean / max | best exact norm |
|---|---|---|---|
| 7 (known hit in box) | 10.12 / **18** | 14.16 / 17 | nonsquare (27 digits) |
| 14 (dense, unstaffed) | 10.09 / **19** | 14.74 / 18 | nonsquare (39 digits) |

Hill-climbing (128 seeds × 4 mutants × 60 generations, elitist)
lifts the *mean* (10.1 → 14.2/14.7) — selection does optimise the
proxy — but its *maximum*, the only statistic that matters, is
**below plain random sampling at equal budget** at both degrees,
including m=7 where a true hit sits inside the box. Neither run
produced even a 20/20 screen-passer, let alone an exact hit.

**Why scaling up doesn't rescue it:** passing 20 primes is only a
screen — expected false passers in the deg14 box are
`7¹⁴·2⁻²⁰ ≈ 6.5×10⁵`. A fitness worth optimising needs ~40+
primes (false passers ≲1), but local optima already stall at
~74% of symbols at 20 primes (final mean 14.74/20) with
mutation-flip rate 42% ≈ random restart; reaching 40/40 by local
moves would require the correlation that the test shows is
absent. Crossover is a larger mutation than ±1 in one coefficient,
so it decorrelates symbols at least as much — population GA
inherits the same wall. (Scope honesty: one seed, elitist
(1+4)-hill-climbing only, 30,720 evals/degree. The kill rests on
the measured flip rate/correlation and the equal-budget tail
comparison, not on the specific optimiser; a fundamentally
different fitness — e.g. exact-norm squarefree-kernel size —
would be a different moonshot, untested here, and pays a
factorisation per evaluation.)

## Verdict

**KILLED.** Mechanism is new to the theories/B1–B50 lists and to
moonshot1, calibration passes, but the norm-symbol fitness
landscape is pseudorandom under mutation (42% symbol flips,
correlation 0.16), and local search's best-of-30,720 loses to
random sampling's best-of-30,720 at both m=7 and m=14. Do not
staff GA/annealing/ML-guided coefficient search on this fitness.
Zero progress toward H2: C19 span still 5/6, delta_paid=0,
closes=0. The live C19 routes remain the priced ones
(deg17 w7|3| pilot, swarm112 R1/R2/R4), unaffected by this kill.

`RESULT swarm117_moonshot2 theory=ga_hillclimb_norm_symbol_fitness novel=1 calib_hits=20/20x3 mutflip=0.42 fitness_corr=0.16 random_max_m7=18_m14=19 hillclimb_max_m7=17_m14=18 budget=30720_each exact_norm_square=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Slowed by: calibration nearly mis-fired twice — first Phi14
  coeff list included the leading 1 (m=7 misread, fitness 14/20),
  and my from-memory Phi14 coefficients were wrong; exact
  `f mod u = v² mod u` check plus the banked `crack19.D14_U`
  resolved it (20/20). Rule: calibrate screens against banked
  `(u,v)` records verbatim, never reconstructed-from-memory
  polynomials.
- Guessed: 40-prime extrapolation of local-optimum height
  (judgement from the 20-prime stall + flip rate, not measured);
  crossover decorrelation claim is by mutation-size monotonicity,
  not a run. Neither is load-bearing for the kill at 20 primes.
- Rule that would help: any future stochastic-search proposal
  must pre-register the equal-budget random-sampling tail
  comparison — mean-fitness lift under selection is guaranteed
  and meaningless; only best-of-N vs random best-of-N counts.
