# swarm119 moonshot137 (swarm117 series) — Bakry–Émery curvature–dimension / log-Sobolev mixing on the Mumford box for the missing generator

One new moonshot, cheap test run, verdict **KILLED**. No Lean/GHA/git.
Distinctness: titles of moonshots 1–136 scanned; grep for
`bakry|log-sobolev|curvature-dimension|ollivier|kac recurrence|conductance`
over `drafts/swarm117_moonshot*.md` returned no match. Nearest neighbours
are different mechanisms: 45 (parallel tempering / annealing — an
algorithm, no curvature certificate), 106 (Diaconis–Sturmfels Markov-basis
moves on a fiber), 24 (belief propagation), 119 (cluster expansion).

## The idea

The hard slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known span) each need
one more generator. Model the Mumford candidate box as `{0,1}^k`
(coordinates = free coefficients / sign choices, `k` = box dimension) with
energy `E(x)` = number of bad roots / failed screens, so the missing
generator is the unique `x*` with `E(x*) = 0`. Run single-site Glauber
dynamics for the Gibbs measure `π_β ∝ exp(−βE)`. If one could prove a
Bakry–Émery curvature–dimension bound `CD(K,∞)` with `K > 0` independent
of `k` (equivalently a log-Sobolev inequality with constant `α ≥ K`, or
Ollivier coarse Ricci curvature `κ > 0`), then mixing is
`O(α⁻¹ log log(1/π_min))` — polynomial — and sampling at large `β` would
*produce* `x*` with a rigorous mixing certificate, no exhaustive box
search and no saturation input. That certificate is the moonshot: it
would convert "search" into "sample from a provably fast-mixing chain".

## Cheap test (exact, seconds, no repo data needed)

Two regimes, both fatal; the tradeoff is quantitative, not aesthetic.

**1. Fast mixing ⇒ no concentration (uniform / small β).**
Lazy coordinate-flip walk on `{0,1}^k` has exact eigenvalues `1 − j/k`
(multiplicity `C(k,j)`); verified numerically at `k=6`, `max|eig − formula|
= 1.1e-15`, spectral gap `1/k`. It mixes in `O(k log k)` — to the uniform
measure, where `π(x*) = 2^{−k}`. By Kac's recurrence lemma the expected
return/hitting time to the single marked point is exactly `2^k`. Curvature
here is real (`κ = 1/k`-scale, log-Sobolev `α ~ 1/k`) and worthless: it
certifies rapid convergence to a distribution that essentially never
contains the answer.

**2. Concentration ⇒ no curvature (large β).**
Worst case `E ≥ 1` off `x*`: `π_β(x*) ≥ 1/2` requires
`(2^k − 1)e^{−β} ≤ 1`, i.e. `β ≳ k ln 2`. At that `β`, escaping any local
minimum whose neighbours all have `E` larger by `Δ ≥ 1` has per-step
probability `≤ e^{−βΔ} ≤ 2^{−k}` — the same exponential, now as a
conductance bottleneck. So `CD(K,∞)` with `k`-independent `K > 0` cannot
hold in the regime where `π_β` is useful, unless the energy landscape is
assumed barrier-free — which is precisely the unknown structure of the
Mumford equations (global polynomial constraints; single-coordinate
influences are `O(1)`, so the Dobrushin/Bakry–Émery sufficient condition
`K = 1 − max influence > 0` is unavailable).

| k | Kac return `2^k` | `β* ≈ k ln 2` for `π(x*) ≥ 1/2` | escape/step `≤ e^{−β*}` |
|---|---|---|---|
| 10 | 1,024 | 6.931 | 9.8e-04 |
| 20 | 1,048,576 | 13.863 | 9.5e-07 |
| 30 | 1,073,741,824 | 20.794 | 9.3e-10 |
| 40 | 1,099,511,627,776 | 27.726 | 9.1e-13 |

**3. Toy double-well confirms the gap collapse.** `k=8`,
`E(x) = min(w, k−w+1)` (`w` = Hamming weight; unique global min `E=0` at
`w=0`, local min `E=1` at `w=k`, barrier between), exact Glauber spectrum
via symmetrisation:

| β | `π_β(x*)` | spectral gap | `1/gap` |
|---|---|---|---|
| 0.5 | 0.0180 | 1.236e-01 | 8.1 |
| 1 | 0.0638 | 5.593e-02 | 17.9 |
| 2 | 0.3197 | 8.291e-03 | 120.6 |
| 4 | 0.8493 | 4.988e-05 | 2.0e04 |
| 8 | 0.9970 | 3.593e-10 | 2.8e09 |

Every gain in concentration is paid for by a faster loss in gap; there is
no `β` window with both `π_β(x*) = Ω(1)` and polynomial mixing, and a
curvature proof would have to exclude exactly the barrier geometry that
makes the Mumford system hard. Even a successful sample would still need
exact verification of the candidate (cheap) — but the chain provably
cannot be certified to deliver it faster than the `2^k` scale it was meant
to beat.

## Verdict

**KILLED.** Bakry–Émery / log-Sobolev / Ollivier curvature certifies mixing
to a measure; it cannot create mass on `x*`. Small `β`: curvature holds,
`π(x*) = 2^{−k}`, Kac hitting `2^k`. Large `β ≳ k ln 2`: `π` concentrates
but conductance collapses as `2^{−k}` at any local minimum, so no
`k`-independent `K > 0` exists to prove. No live sub-idea: tempering
across `β` is moonshot45, already killed; fiber-preserving moves are
moonshot106. Nothing here touches saturation, Coleman fusion, or
δ_class. Not progress toward closing H2; do not re-propose
curvature/mixing-certificate variants.

## Friction footer

- Friction: moonshots 135/136 had no file on disk at check time (siblings
  in flight), so distinctness vs those two rests on the assigned numbering
  only; titles 1–134 present were scanned, grep terms above returned
  nothing. Smallest fix: none needed — title-first write already reserves
  137; parent can cross-check 135/136 titles on integration.
- No Lean/GHA/git run, per brief. Test was pure Python/numpy, <1s.
