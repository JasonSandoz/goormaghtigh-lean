# swarm117 lane116 moonshot53 — Submodular / graph-cut (s–t min-cut) exact minimisation of the bad-root energy

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**.
No Lean/GHA/git; this note is the only write.

## Distinctness

Not in theories/theories2 (t01–t25 ×2), B1–B50, or swarm117
moonshots 1–50 present in `drafts/` (square sieve, GA, Bombieri–Pila,
Vieta, Wagner, affine sieve, CDCL, Coppersmith, NFS, Mason–Stothers,
percolation, Gröbner/XL, quantum ×2, homotopy, model theory, tensor
network, ML, SOS/Lasserre, Belyi, digit DP, BDD, dynamics, belief
propagation, TMF, Khovanskii, ISD, Boolean Fourier, compressed
sensing, LLL, CAD, A*, MCTS, TDA, e-graphs, theta, RS decoding,
optimal transport, QUBO, lattice sieving, slice rank, annealing,
Okounkov/SAGBI, branch-and-cut, decoupling, …). Grep
`submodular|graph.cut|min.cut|kolmogorov|qpbo|alpha.expansion|ishikawa`
over `drafts/swarm117_moonshot*.md` + `theories-h2.md` = 0 hits.
Moonshot49 (branch-and-cut) is LP-relaxation + cutting planes on the
linearised system; moonshot24 (belief propagation) is approximate
inference on a factor graph; moonshot42 (QUBO) is pairwise Ising.
This is different: *exact* polynomial-time global minimisation via
one s–t min cut, which exists iff the energy is graph-representable.

## Idea

Missing generator at C19 (span 5/6, raising iff c5+c6=1) and any
future gap slice: monic Mumford `u`, deg m, small coeffs, with
`u | v² − f_t`, `f_t = 1 + 4(y + … + y^{2t−1})`. Take the bad-root
energy of moonshot45,

  E(u) = #{(p,r): p ∈ primes 5..101, r ∈ F_p, u(r)=0, u′(r)≠0,
           f_t(r) a nonzero non-residue mod p},

so every exact hit has E=0. Hope: E, viewed as a function of the
coefficient labels c_0,…,c_{m−1} ∈ {−3,…,3}, is (nearly) a sum of
unary + pairwise terms with submodular (binary) / convex (ordered
multi-label, Ishikawa) pairwise costs. Then the global minimum of
E over the whole box — including unexecuted boxes like C19 deg17 w7
|3| present (2,110,524,416 candidates, priced in
`swarm116_moonshot_ledger.md`) — is one max-flow/min-cut computation
(Kolmogorov–Zabih), polynomial in m and the label count, and either
returns an E=0 raising candidate or certifies min E > 0 over the
box. That certificate-of-absence is exactly the product the
killed-box ledger trades in, at a tiny fraction of enumeration cost.

## Cheap test (run this lane, exact counts, seed 11753)

Two necessary conditions, both tested on random monic u, coeffs
−2..2, E over primes 5..101 (24 primes); calibration: known crack30
t17 deg8 hit u=[1,−1,−2,1,2,0,−1,0,1] gives E=0, random deg8
E mean 11.6 (n=200), matching moonshot45's scale.

1. **Submodularity** (necessary for any graph representation of a
   binary energy): for a random coefficient pair (i,j), slack
   s = E(01)+E(10)−E(00)−E(11) under ±1 toggles must satisfy s ≥ 0.

   ```
   t17 deg8 : pairs=300 submod_viol=145 (0.483) slack_mean= 0.10 min=-59 max=49
   t17 deg12: pairs=300 submod_viol=154 (0.513) slack_mean=-0.11 min=-41 max=50
   t19 deg12: pairs=300 submod_viol=138 (0.460) slack_mean= 0.03 min=-46 max=41
   t19 deg17: pairs=300 submod_viol=138 (0.460) slack_mean= 1.10 min=-40 max=50
   ```

2. **Pairwise decomposability** (necessary before submodularity is
   even a question): any unary+pairwise energy has vanishing third
   finite difference Δ_iΔ_jΔ_k E ≡ 0.

   ```
   t17 deg12: triples=120 third_diff_nonzero=118 (0.983) mean_abs=17.64 max_abs=77
   t19 deg17: triples=120 third_diff_nonzero=119 (0.992) mean_abs=17.94 max_abs=86
   ```

## Why killed

1. **E is not pairwise at all (fatal, structural).** Each summand
   of E is the indicator of an affine hyperplane over F_p,
   Σ_i c_i r^i = 0 (plus u′(r)≠0): a genuinely m-ary term coupling
   *all* coefficients at once. Measured: third finite difference
   nonzero in 98–99% of triples, mean |Δ³E| ≈ 18 — the same order
   as E itself (mean ≈ 11). There is no unary+pairwise surrogate
   with small error to cut on; the interaction is the whole signal.
2. **Even the pairwise shadow is a coin flip.** Submodularity is
   violated in 46–51% of pairs at every slice/degree, slack mean
   ≈ 0 with range ±50. This is the signature of a random sign, not
   of a nearly-submodular energy with a few bad edges. QPBO (which
   tolerates nonsubmodular *pairwise* terms, returning partial
   persistency) and α-expansion (metric pairwise terms) therefore
   have nothing to attach to: the obstruction is order, not sign.
3. **No higher-order rescue in this family.** Higher-order graph
   constructions (robust Pⁿ Potts, label-cost, Ishikawa convex
   pairwise) cover terms depending on label *equality patterns* or
   convex label differences. A bad-root term depends on the exact
   value of Σ c_i r^i mod p — an arithmetic, not combinatorial,
   function of the labels, with a different modulus per prime.
   Encoding it needs one auxiliary structure per (p,r) hyperplane
   (≈ Σ p/2 ≈ 500 terms, each m-ary over Z/p), which is precisely
   the CDCL/SMT encoding of moonshot7 or the MQ system of
   moonshot12 — already staffed, and no longer a min cut.
4. **Energy redesign does not help.** Any energy built from local
   conditions mod p (norm-QR counts, root-residue counts) is a sum
   of the same hyperplane indicators, hence has the same m-ary
   structure and ~50% submodularity violation. An archimedean
   pairwise energy (e.g. Σ|c_i−c_{i+1}|) is graph-representable
   but uncorrelated with the F2-linear raising functional c5+c6.

## Verdict

**KILLED.** Graph-cut / submodular minimisation cannot produce or
exclude the missing generator: the bad-root energy is m-ary
(third difference nonzero 98–99%, |Δ³E| ~ E) and its pairwise
shadow violates submodularity at coin-flip rate (46–51%) on every
slice tested, so no s–t cut, QPBO, α-expansion, or Ishikawa
construction represents it, even approximately. Closes=0,
delta_paid=0, no change to C19 span 5/6. Do not re-propose
graph-cut variants without first exhibiting an energy that is
provably pairwise-decomposable (Δ³ ≡ 0) *and* correlated with the
raising functional; the two crack30 hits remain the calibration set.

`RESULT swarm117_moonshot53 theory=submodular_graphcut novel=1 submod_viol=0.46-0.51 third_diff_nonzero=0.98-0.99 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Friction: moonshot numbering in `drafts/` is still non-contiguous
  (47, 48, 51, 52 absent at HEAD `acb792a`, presumably in flight),
  so distinctness was checked against files present + keyword grep,
  not the nominal 1–52 list. Smallest fix (repeat of moonshots
  38/45): one ledger file updated per swarm; until then every lane
  pays the grep. Applied here.
- First test script ran unvectorised (~29 s, backgrounded); the
  E-evaluation recomputes pow(r,i,p) per candidate. Rule for
  future energy-landscape lanes: precompute r^i tables per prime
  before sampling, and quote the prime set with every E statistic
  (moonshot45's rule, re-confirmed).
- No Lean/GHA/git touched; only this file written.
