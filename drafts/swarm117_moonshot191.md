# swarm119 moonshot191 (swarm117 series) — Hopfield associative memory / Hebbian attractor recall for the missing generator

**Verdict: KILLED** (as a missing-generator producer and as a certificate;
no live salvage beyond coordinate-descent local search already covered by
other lanes). Cheap test below, exact enumeration + seeded simulation,
~3s, no Lean/GHA/git.

## Distinctness

Grep over `drafts/swarm117_moonshot*.md` (titles 1–190 as present on disk;
185 placeholder, 188 absent, 193 in-flight placeholder at writing time)
plus `drafts/theories{,2}` (B1–B50) for
`Hopfield|Hebbian|associative memory|attractor network|Boltzmann machine`:
zero hits. Nearest neighbours, all different mechanisms:

- moonshot18 (learned surrogate / ML ranking; mentions gradient boosting
  and transformers in passing), moonshot66 (diffusion sampling),
  moonshot167 (GP Bayesian optimisation): learned/generative *proposers*
  trained on candidate data. This moonshot is not trained prediction; it
  is content-addressable *recall* — store patterns as energy minima via
  Hebbian weights, then let dynamics converge to a stored pattern.
- moonshot42 (QUBO/Ising ground state), moonshot45 (annealing /
  Wang–Landau), moonshot51/53 (graph cuts): optimisation of an explicitly
  encoded bad-root energy. Hopfield dynamics with an external field
  encoding the screens collapses to exactly this, in its weakest form
  (async coordinate descent to a local minimum) — see Kill 2.
- moonshot2 (GA/hill-climbing), moonshot35 (MCTS): stochastic search over
  candidates. Hopfield recall is deterministic descent in a weight matrix
  built from already-known patterns; that provenance is Kill 1.

## Setting (what it would have to produce)

Gap-1 slices: known orbit divisors span codimension 1 of the relevant
Selmer/kernel space (t17 4/5, t18 10/11, C19 5/6, t12 6/7). A producer must
output a divisor class on `J_t` (equivalently a Mumford pair `(u,v)`,
`v² ≡ f_t mod u`, or a 2-Selmer class) linearly independent of the known
span, with a checkable certificate. Failure must be conclusive or success
checkable; "converged to something" pays 0 unless that something passes
the usual exact Mumford/Selmer check and is independent.

## The moonshot

Hopfield network: `n` binary units `s ∈ {±1}ⁿ`, symmetric weights
`W_ij = Σ_μ ξ^μ_i ξ^μ_j` (Hebbian, zero diagonal) storing `p` patterns
`ξ^μ`, energy `E(s) = −½ Σ_ij W_ij s_i s_j`. Async updates
`s_i ← sign(Σ_j W_ij s_j)` decrease `E` and converge to a local minimum —
ideally a stored pattern, recalled from a corrupted/partial probe.
Capacity `p/n ≲ α_c ≈ 0.138` (Amit–Gutfreund–Sompolinsky) before
spurious/mixture minima proliferate and stored patterns destabilise.

Proposed use: encode the known span generators (or known Mumford
candidates) as stored patterns `ξ^μ`, probe with partial prime-screen
information about the missing generator, and hope attractor dynamics
"complete the pattern" to the missing class — associative completion
doing the work the screens cannot.

## Kill

**Kill 1 — recall presupposes storage; the missing generator is defined
by not being stored.** `W`, hence `E` and every attractor, is a function
of the stored patterns alone. If the probe carries no information about
the missing class `m`, the output is a function of the known span (plus
probe noise): it can land on a stored pattern, its negation, or a
spurious mixture minimum — none of which is certified independent, and a
spurious minimum coinciding with `m` would be an unforced coincidence,
found only by checking it with the usual exact test and with no reason
to favour it over any other candidate in the box. If instead the probe /
external field *does* encode screen information about `m`, then all the
arithmetic content is in that encoding and Hopfield dynamics is merely
the optimiser — Kill 2. There is no third source of information:
associative memory retrieves what was written into `W`; it does not
manufacture a linearly independent Selmer class. Storing `m` first is
circular — that is the whole problem.

**Kill 2 — with screens encoded, it is dominated local search.** Add an
external field / clamped units encoding prime-screen conditions and the
network is async coordinate descent on a quadratic pseudo-boolean energy:
a local minimum, with no global-optimality guarantee and inconclusive
failure (local minimum ≠ absence of survivor). Exact QUBO / branch-and-cut
(moonshots 42/49) and graph cuts (51/53) dominate it on the same encoding;
annealing (45) dominates it as a heuristic. The encoding itself inherits
the usual type mismatch: Mumford coefficients are integers in a box and
`v² ≡ f_t (mod u)` is a polynomial congruence, not a quadratic form in
sign variables, so bit-encoding + penalty terms decide the landscape.

**Kill 3 — spurious minima and sign symmetry, cheap exact test.** Store
`p` random `±1` patterns (standing in for known generators), Hebbian `W`,
enumerate all local minima for `n ≤ 15`, and run async recall from 200
random probes (seed 191):

```
n=12 p=2 alpha=0.167 local_minima=4  stored_pm=4 spurious=0
  novel_target_is_local_min=False E_novel=-6.0   E_stored=[-62,-62]
  async recall from 200 random probes: {neg_stored: 99, stored: 101}
n=12 p=3 alpha=0.250 local_minima=4  stored_pm=6 spurious=2
  novel_target_is_local_min=False E_novel=-10.0  E_stored=[-88,-88,-58]
  async recall from 200 random probes: {spurious: 145, stored: 25, neg_stored: 30}
n=15 p=4 alpha=0.267 local_minima=10 stored_pm=8 spurious=4
  novel_target_is_local_min=False E_novel=24.0   E_stored=[-92,-124,-112,-120]
  async recall from 200 random probes: {neg_stored: 28, stored: 32, spurious: 140}
n=20 p=6 alpha=0.300
  novel_target_is_local_min=False E_novel=32.0
  async recall from 200 random probes: {neg_stored: 78, stored: 66, spurious: 56}
```

Three readings. (a) A novel (never-stored) target is not a local minimum
in any trial and sits at far higher energy than stored patterns — dynamics
moves *away* from novelty toward the known span, the opposite of what a
gap-1 producer needs. (b) Once `p/n` exceeds `α_c ≈ 0.138` — unavoidable
here, since `n` is the encoding length of one candidate while `p` is
4–10 known generators, and shrinking `n` to raise capacity destroys the
encoding — spurious minima capture the majority of probes (145/200,
140/200), and at `n=12, p=3` even some stored patterns are no longer
minima (4 minima vs 6 stored ± patterns). (c) `E(s) = E(−s)`: attractors
come in negated pairs (roughly half of all recalls above), but global
sign-flip of a bit-encoding has no arithmetic meaning for a Mumford pair
or Selmer class, so half the attractor structure is encoding artefact.

**No salvage reading.** Modern dense associative memories / modern
Hopfield networks (exponential capacity, attention-like update) fix the
capacity number, not Kill 1: retrieval is still toward stored patterns,
and a never-stored independent class is still not an attractor unless
screen information is injected, returning to Kill 2. Boltzmann-machine
sampling from `exp(−E/T)` is annealing (moonshot45) with a Hebbian energy.

## Salvage

None for production or certification. Pays 0 toward gap-1, δ_class, and
saturation. Do not revisit unless someone exhibits an encoding in which
the missing class is provably an attractor of weights built *without*
knowing it — that would be a new theorem about `J_t`, not an application
of associative memory.

## Friction footer

- Distinctness is against moonshots 1–190 present on disk plus the
  B1–B50 theories grep; 185 was a placeholder, 188 absent, and 193 an
  in-flight placeholder at writing time (concurrent lanes), so a
  collision with an in-flight lane on Hopfield recall is possible in
  principle but unlikely given the grep-clean history. Title-first
  drafting (placeholder title written before the distinctness scan) made
  this lane visible to siblings; no rule change needed.
- The random-pattern test is a mechanism test (novelty is not an
  attractor; spurious minima dominate above capacity), not a computation
  on `J_t`; the load-bearing kill is Kill 1 (recall presupposes storage),
  which is encoding-independent.
- No Lean, no GHA, no git, per brief.
