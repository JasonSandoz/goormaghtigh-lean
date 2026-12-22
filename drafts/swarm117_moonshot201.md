# swarm123 moonshot201 (swarm117 series) — Anderson localization / Lyapunov exponent of prime-screen transfer-matrix products for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.

Distinctness: grep over titles of `drafts/swarm117_moonshot*.md` (≤200;
201 title written first) gives 0 prior hits for Anderson / Lyapunov /
localization. "transfer-matrix" occurs once, moonshot21 (finite-state
digit-DP automaton — a counting automaton, not a Schrödinger transfer
product); "Schrödinger" once, moonshot38 (Heisenberg–Schrödinger theta
group). Not in B1–B50 as recorded. Closest neighbours, different
mechanisms: moonshot123 (Ruelle transfer operator / thermodynamic
pressure), moonshot11 (site percolation), moonshot98 (Morse/Witten).

## The idea

Live gaps: C19 orbit-divisor span 5/6 (gap 1), t12 span 5/7 (gap 2); the
missing generator must land in a prescribed coset of the known span in an
`F2` Selmer-kernel quotient, and is hunted as a Mumford pair in a
coefficient box cut by prime screens. Anderson model: a 1D discrete
Schrödinger operator `(Hψ)_n = ψ_{n+1} + ψ_{n-1} + v_n ψ_n` with random
potential `v_n`; transfer matrices
`T_v = [[E−v, −1], [1, 0]] ∈ SL2` propagate `(ψ_{n+1}, ψ_n)`, and
Furstenberg/Kotani theory gives a positive Lyapunov exponent
`γ(E) = lim (1/N) log ‖T_{v_N}···T_{v_1}‖ > 0`, i.e. exponential
localization of eigenfunctions. Hope: encode each prime screen as a
potential value `v_p`, read the survivor/candidate as a localized state,
and use `γ > 0` to force a state concentrated in the missing coset /
bound the box that must contain it — existence from localization instead
of enumeration.

## Cheap test (run, exact integer arithmetic)

All products in `SL2(Z)` at `E = 0`, every ordering of the same potential
multiset; screen side: survivors of commuting conditions in every order.

```
potentials (1,2,3):  ||P||_F^2 by order =
  (1,2,3):34  (1,3,2):47  (2,1,3):7  (2,3,1):47  (3,1,2):7  (3,2,1):34
  e.g. P(1,2,3) = [[-2,-5],[1,2]],  P(2,1,3) = [[-1,-2],[1,1]], det=1 both
potentials (0,1,2,3): ||P||_F^2 ranges 7..83 over the 24 orders,
  tr P ranges over {-3,-6,-7}
screen analogue, box [-6,6], conditions x mod p != 0 for p=2,3,5:
  survivors = [-1, 1] for all 6 orders of applying the conditions
```

So the finite-`N` localization diagnostic `(1/N) log ‖P‖` varies by a
factor `√(47/7) ≈ 2.6` in norm (γ-proxy `0.32` vs `0.64` at `N=3`) under
permutation of the *same* screens, while the actual survivor set — the
only thing H2 cares about — is exactly order-invariant.

## Why it dies (structural)

1. **Order artifact vs commuting screens.** Prime screens are an
   intersection of conditions; they commute, and the survivor set has no
   ordering. Transfer-matrix products do not commute (table above), so
   any localization quantity is a function of an arbitrary ordering we
   imposed, not of the screen set. Symmetrising over orders to fix this
   destroys the product structure Furstenberg's theorem is about. There
   is no canonical chain: primes have no adjacency, no lattice `Z`, no
   hopping term — the "1D geometry" is invented.
2. **Wrong limit, wrong hypotheses.** `γ(E) > 0` is an a.s. `N → ∞`
   statement for iid (or ergodic) potentials. We have finitely many
   deterministic screens at genus `g ≤ 11`; no infinite chain, no
   probability space, no self-averaging. Finite-`N` norms (table) are
   just matrix norms — they certify nothing about existence.
3. **Wrong direction and wrong type.** Localization is an *upper* bound
   (eigenfunction tails decay); we need a *lower* bound (a divisor exists
   in a named `F2` coset). And the output type mismatches: an `ℓ²`
   eigenvector over `R/C` at a chosen energy `E` is not a Mumford pair,
   `E` has no counterpart in the Selmer coset data, and reduction to the
   `F2` quotient kills the real-analytic content. Any Hamiltonian whose
   localized eigenvector *does* encode the missing generator must be
   built from that generator — circular; arbitrary encodings can encode
   anything and prove nothing.

Salvage: none for H2. Pays nothing toward span, saturation, cond2,
Coleman, or δ_class. Do not retry with multidimensional Anderson models,
fractional-moment / multiscale analysis, or Lyapunov exponents of
Frobenius products: reasons 1 and 3 are type errors (commuting finite
screens, `F2` target), not dimension or constant losses.

## Friction footer

- Title-first worked: file created with title before the test, so a
  parallel lane claiming moonshot200/202 can see the Anderson claim.
  Friction: 188 and 200 were not on disk at grep time, so distinctness
  vs those rests on their eventual titles — main should re-grep at fold.
- Smallest rule kept: grep mechanism keywords (Anderson, Lyapunov,
  localization, transfer-matrix, Schrödinger) and classify hits
  (moonshot21/38 are different mechanisms), not just the headline noun.
- Exact test was integer-only (`SL2(Z)` products, survivor enumeration);
  the only float was `log` of an exact norm for scale. No Lean run.
