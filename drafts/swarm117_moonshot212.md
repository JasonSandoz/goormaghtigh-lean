# swarm128 moonshot212 (swarm117 series) — Chebyshev bias / Rubinstein–Sarnak prime races for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤210 on disk; 211 not present at
check time, 210 = Kahn–Kalai/Park–Pham spread lemma) for
`chebyshev bias|rubinstein|prime race` = 0 hits outside this file
(only incidental "Mertens" mentions in moonshot194/83, different
mechanism: prime density / K-Mertens, no race statistic, no
logarithmic-density-of-lead). B1–B50 territory (`drafts/theories{,2}`)
likewise has no prime-race entry. This lane: Chebyshev's bias —
primes favour the non-quadratic-residue class (`π(x;4,3)>π(x;4,1)`
usually) — quantified by Rubinstein–Sarnak: under GRH+LI the race
has a limiting logarithmic distribution, the favoured side leading
with log-density ≈0.9959 (mod 4), the bias explained by prime
squares `p²≡1 (4)` contributing to `ψ(x;4,1)`.

## The idea

Screens / orbit-divisor norms are governed by auxiliary primes split
by a quadratic character (residue vs non-residue, `φ=c5+c6` being an
`F2`-character of the known span). Hope: the Chebyshev bias toward
the non-residue side transfers to a bias toward the missing coset
`φ=1`, so screen-good points should be *more* likely to land in
`φ=1` than `φ=0` — predicting the missing generator exists in an
attainable box, or weighting a producer search toward the favoured
side with a theorem (0.9959 log-density) behind the weighting.

## Cheap test (run, exact, `/tmp/m212.py`, EXIT:0)

Exact sieve to `10^6` plus a C19-shaped two-world model
`X=F2^6`, `φ=c5+c6`:

```
N=1000000 pi_4_1=39175 pi_4_3=39322 diff_3minus1=147 rel=0.003738
first_crossing_pi1_gt_pi3_at_p=26861 (known 26861 check)
A_good_missing_exists |G|= 33 good_phi1= 1 bias_statistic_diff= 147 invariant=True
B_no_good_missing     |G|= 32 good_phi1= 0 bias_statistic_diff= 147 invariant=True
```

## Why it dies (statistic/world invariance, exact in the model)

1. **The race statistic does not see the box.** `π(x;4,3)−π(x;4,1)`
   is a function of the rational primes alone. Worlds A (a
   screen-good `φ=1` point exists) and B (none exists — the worst
   case consistent with current C19 data) have *identical* bias
   statistic `147` at `x=10^6`, and identical race at every `x`.
   No function of the statistic can distinguish them, so it cannot
   imply existence, non-existence, or a search weighting for the
   missing generator: any weighting derived from it is the same in
   the world where the generator is absent. The hoped-for transfer
   needs a coupling theorem "auxiliary-prime character bias ⇒
   Mumford-box point in `φ=1` coset", which is exactly the missing
   arithmetic input, not a consequence of Rubinstein–Sarnak.
2. **Even on its own terms it is the wrong kind of statement.**
   The bias is (a) conditional (GRH+LI for the limiting
   distribution; unconditional results give oscillation, Littlewood:
   the lead changes sign infinitely often — first crossing exactly
   at `p=26861` in the sieve above), (b) a logarithmic *density of
   x* for which side leads, not a density of box points, and
   (c) tiny in relative terms (`147/39322≈0.37%` at `10^6`,
   shrinking like `x^{-1/2}` relatively). A 0.9959 log-density that
   an unrelated prime count leads cannot certify one named divisor,
   and δ_class/saturation/cond2/Coleman need certificates, not
   densities. Pays 0 toward span, saturation, cond2, Coleman, or
   δ_class; no Lean-checkable artefact.

Do not retry with other moduli / characters (same invariance: race
statistics are functions of `Q`-primes, blind to `G`), with
`ψ`-weighted or explicit-formula variants (same blindness, plus
GRH), or as a heuristic prior for producer boxes (a prior identical
in worlds A and B carries zero information about which world we
are in; box choice must come from screen arithmetic).

Salvage: none for H2.

`RESULT swarm128_moonshot212 theory=chebyshev_bias_rubinstein_sarnak_prime_race novel=1 pi41=39175 pi43=39322 diff=147 first_crossing=26861 worlds_AB_statistic_identical=1 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first worked; 211 was absent on disk at check time, so
  distinctness is certified vs ≤210 content plus the grep — a
  parallel 211 landing later with a prime-race title would need a
  recheck, same caveat as moonshot210's 209 note.
- Sieve sanity anchor (first crossing 26861, a known constant)
  caught any off-by-one in class counting cheaply; worth reusing
  known-constant anchors in exact tests.
- The kill is invariance, not magnitude: even a huge bias would
  die the same way, so no time was spent optimising `x` or modulus.
