# swarm117 lane56 moonshot11 — Site-percolation cluster exploration of the Mumford box

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test script
in `/tmp`). **A killed moonshot is not progress:** H2 OPEN, C19 span
5/6 (missing functional `c5+c6=1`, isoUsed=1, kerDimUpper=7, GRH=1),
delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing, rechecked before writing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot*.md` for: `percolation`, `giant component`,
`cluster exploration`, `bootstrap percolation`. **Zero hits.**
Distinct from swarm117 moonshots 1–10 (square sieve, GA/hill-climbing,
determinant method, Vieta jumping, closed-point/Wagner assembly,
affine sieve, CDCL/SMT, Coppersmith small roots, NFS index calculus,
Mason–Stothers): no fitness gradient, no solver, no factor assembly —
instead connectivity of the "good mod p" subset of the coefficient
grid, i.e. percolation theory. Adjacent but distinct, already listed:
exhaustive Mumford-u boxes with norm screen (crack19–101 — enumeration
in a fixed order, no cluster structure exploited).

## The moonshot

C19: `X² = f(y)`, `f = 1+4y+…+4y³⁷`, genus 18, span 5/6, missing
functional `c5+c6=1`. A closing generator is a monic Mumford `u`
(deg `m`, coeffs in a box, say `m=14`, `c_i ∈ [-3,3]`, box
`7¹⁴ ≈ 6.8×10¹¹`) with `u | v²−f`. Call `u` **good mod p** if `f`
is a square in `F_p[y]/(u)` (`u` squarefree); a true generator is
good mod every prime. Measured density of good-mod-101 vertices at
`m=14`: `ρ ≈ 0.15–0.17` (4000-sample estimate 0.170; permutation
heuristic `E[2^(−#factors)] = 0.149`).

Moonshot: put the grid graph on the box (edges = single coefficient
`±1`, degree ≤ 28) and let `S_k` = vertices good mod the first `k`
screen primes, density `≈ ρ^k`. `S_k` is a site-percolation
configuration. Tune `k` (or add norm-QR bits, density `1/2` each) to
the percolation threshold of the 14-dimensional grid, seed BFS
cluster exploration at a vertex built from known hits — e.g.
`y·Φ₇·(y⁷−y⁶−1)` is deg 14 with coeffs
`[0,−1,−1,−1,−1,−1,−1,−2,0,0,0,0,0,0,1]` (low→high), inside the
box — and hope the target generator lies in the seed's `S_k`-cluster,
so exploration touches only one cluster instead of the box. This is
the hope behind cluster/BFS search on structured subsets generally;
it has never been tested on this landscape.

## Cheap test (run here, python3, ~2 min, EXIT:0)

1. **Neighbour occupation is independent — adaptivity has nothing
   to exploit.** 3000 random box vertices `u` (`m=14`) with a random
   grid neighbour `u'`, good-mod-101 tested exactly (distinct-degree
   factorisation + `f^((p^d−1)/2) mod g` per factor degree; known
   hits crack20/`Φ₁₄`/`Φ₇` calibrate True): `ρ_u = 0.157`,
   `ρ_v = 0.146`, `P(both good) = 0.024` vs `ρ² = 0.025`,
   `P(u' good | u good) = 0.155 ≈ ρ`. So `S_k` really is
   (to measurement precision) independent site percolation, and
   knowing a vertex's neighbours are in `S_k` does not raise its
   posterior of being the target. Every vertex whose `S_k`
   membership BFS tests is a candidate tested at prior probability
   `≈ 1/box` of being the target — identical per-test success rate
   to plain enumeration/random sampling. Percolation only reorders
   tests; independence means the reordering is worthless.

2. **No tuning of `k` escapes the coverage identity.** Clusters
   partition `S_k`; exploring clusters covering a fraction `φ` of
   `S_k` costs `≥ φ·|S_k|` membership tests (plus boundary tests),
   and under the uniform-target model succeeds with probability
   `φ`. On-demand BFS simulation on `[-3,3]¹⁴` (independent
   occupation, justified by test 1):
   - `k=1`, density `0.15`, mean offspring `(28−1)·0.15 = 4.05`:
     supercritical — 3/3 seed clusters exceeded the 300,000-vertex
     cap. The giant component is `Θ(|S₁|)`, `|S₁| ≈ 1.0×10¹¹`
     vertices, each needing a good-mod-101 test far costlier than
     the crack pipeline's norm screen. Worse than enumeration.
   - `k=2`, density `0.0225`, mean offspring `0.61`: subcritical —
     mean cluster size 2.7, median 1, max 33 over 1000 seeds.
     `P(target in seed cluster) ≈ 2.7/|S₂| ≈ 2.7/(1.5×10¹⁰)
     ≈ 1.8×10⁻¹⁰` per seed.
   - Critical tuning (good mod 101 + 2 norm-QR bits, density
     `0.0375`, mean offspring `1.01`): mean cluster 25.3, median 3,
     max 659 over 200 seeds; `|S| ≈ 2.5×10¹⁰`, so
     `P ≈ 25/(2.5×10¹⁰) ≈ 10⁻⁹` per seed. Heavy tail does not help:
     coverage identity caps work-per-success at `≈ |S|` tests.
   - Large `k`: cluster = seed alone (neighbours fail some prime
     w.h.p.); success then requires the target to be within the
     explored ball around the seed, which is plain local enumeration
     (ball sizes 28, ~756, …) with boundary membership tests
     dominating — no percolation gain, and no mechanism correlates
     coefficient-grid proximity to the seed with the missing Selmer
     functional `c5+c6`, a global invariant of `u`.

## Verdict: KILLED

Percolation cluster exploration buys exactly nothing here: neighbour
independence (measured, test 1) makes adaptive ordering worthless,
and the partition/coverage identity (test 2) fixes work-per-success
at `≈ |S_k|` membership tests for every `k`, with `k=1` exploring a
`~10¹¹`-vertex giant component and `k≥2` succeeding with probability
`≤ ~10⁻⁹` per seed. Do not staff BFS/cluster variants of the box
search; the same independence measurement also undercuts any
"explore near known hits" heuristic that relies on goodness being
locally correlated in coefficient space (it is not, at grid scale).
H2 OPEN, delta_paid=0, closes=0; nothing here moves any label.

## Friction footer

- First candidate for this lane (Coppersmith small roots) collided
  with moonshot8, which landed on disk while this lane was already
  testing it; the collision was caught only by re-listing
  `drafts/swarm117_moonshot*.md` titles before writing. Rule: in a
  parallel moonshot swarm, re-grep sibling titles immediately before
  writing, not only at proposal time — lanes land every few minutes
  and the novelty check goes stale.
- sympy `factor_list` over `GF(101)` was too slow for density
  sampling (killed after ~3 min with no output); a hand-rolled
  distinct-degree-factorisation good-mod-p test in pure python ran
  ~300× faster per vertex. Rule: for bulk mod-p polynomial work in
  these lanes, write the DDF test directly instead of reaching for
  sympy's generic factorisation.
