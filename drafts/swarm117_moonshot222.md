# swarm133 moonshot222 (swarm117 series) — Łojasiewicz gradient inequality / analytic stratification (finite-length gradient flow, distance-to-zero-set bound) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep for
`lojasiewicz|glaeser` over `drafts/swarm117_moonshot*.md` (on disk
through 220; 221 not yet on disk at check time), `drafts/theories/`,
`drafts/theories2/` (B1–B50 territory), `master-theory.md`,
`dead_end.md` = 0 hits. Nearest neighbours, different mechanisms:
98 (Morse theory / Witten deformation of Néron–Tate height), 206
(Hamilton–Jacobi viscosity / Hopf–Lax), 213 (Sard / transversality),
45 (simulated annealing on bad-root energy), 167 (GP/kernel-ridge
surrogate). None is the Łojasiewicz inequality: for analytic `E`,
near a critical point `|E(x)−E(x*)|^θ ≤ C|∇E(x)|` for some
`θ∈[1/2,1)`, forcing finite-length gradient-flow trajectories and
convergence to a single limit; in distance form
`dist(x,Z) ≤ C|E(x)|^α` for the zero set `Z` of an analytic `E`.

## The idea (steelman)

Build an analytic (polynomial) energy `E` on Mumford-coefficient
space whose zeros are exactly the screen-good divisors. Start
gradient flow at a known-span point / near-miss in `ker φ`.
Łojasiewicz finite-length convergence plus the distance bound
`dist(x,Z) ≤ C|E(x)|^α` would certify that a near-miss (small `E`)
lies near a true zero, and flow/stratification would transport it
into the `φ=1` coset, producing the missing generator (C19; same
shape t12) without sieving the coset — or certify no zero exists
there because `E` stays bounded below along the stratum.

## Cheap test (run, exact, inline python3, EXIT:0)

C19-shaped model `X={0,1}^6`, `φ=c5+c6`, `|ker φ|=|φ=1 coset|=32`,
`x0=(0,0,0,0,1,0)` in the coset. Polynomial energy
`E_B(x)=1−∏ᵢℓᵢ(x)`, `ℓᵢ=xᵢ` if `x0ᵢ=1` else `1−xᵢ` (so the product
is `δ_{x0}` on `X`), versus `E_ε=ε+(1−ε)E_B`, `ε=1/1000`.

```
|ker|,|coset| 32 32
EB zeros on X: [(0,0,0,0,1,0)]  Eeps zeros: []  Eeps min 1/1000
agree on ker EB=Eeps=1: True
sup_X |EB-Eeps| = 1/1000
grad EB(x0)=(1,1,1,1,-1,1) norm^2=6
grad norms^2 on X values: [0, 1, 6]
grad Eeps=(1-eps)grad EB factor 999/1000
max dist to x0 on X = sqrt(6); |EB|=1 off zero, so C=sqrt6 works
  for every alpha>0 in dist(x,Z) <= C|EB|^alpha
min nonzero |EB| on X = 1
h=prod x_i(1-x_i): h=0 on all vertices, h(center)=1/4096,
  EB(center)=63/64
M=-4096: EB+M*h at center = -1/64   (same values on all 64 vertices)
M=0:     EB+M*h at center =  63/64  (same values on all 64 vertices)
M=4096:  EB+M*h at center = 127/64  (same values on all 64 vertices)
RESULT exact EXIT:0
```

## Why it dies

1. **Łojasiewicz is local-to-a-zero/critical-point; it never creates
   a zero.** The inequality is a theorem about analytic functions
   near points already known to be critical / in `Z`. In the exact
   model both `E_B` (missing generator exists, unique zero `x0` in
   the coset) and `E_ε` (no zero anywhere, min `1/1000`) are
   polynomials, hence analytic, hence both satisfy Łojasiewicz
   wherever it applies; they agree exactly on all of `ker φ`,
   differ by `≤1/1000` uniformly on `X`, and their gradients differ
   by the factor `999/1000`. No inequality of Łojasiewicz shape,
   with any exponent `θ,α` or constant `C` not already encoding the
   answer, separates the two worlds. Assuming a `C,α` that does
   separate them is assuming the coset zero exists — the thing to
   be produced.
2. **On a finite candidate set the distance form is contentless.**
   `min nonzero |E_B|=1` on `X`, so `dist(x,Z)≤C|E_B|^α` holds with
   `C=√6` for *every* `α>0` simultaneously (exact check above).
   In general any `E` on a finite set has `min_{x∉Z}|E(x)|>0`, so
   some `C` always works when `Z≠∅`, and the statement is vacuous/
   inapplicable when `Z=∅`. The exponent — the entire content of
   Łojasiewicz in the continuum — carries no information discretely,
   and a near-miss with small-but-nonzero `E` is not forced near a
   zero in the coset; it is forced near nothing.
3. **Gradient flow is extension-dependent, hence not intrinsic to
   the candidate set.** `E` is only defined by screens on discrete
   candidates; its polynomial extension to `ℝ⁶` is arbitrary:
   `E_B+M∏xᵢ(1−xᵢ)` has identical values on all 64 vertices for
   every `M`, yet at the centre it is `−1/64`, `63/64`, or `127/64`
   for `M=−4096,0,4096` (exact above) — spurious interior zeros and
   flow limits appear/disappear with `M`. Finite-length convergence
   of the flow therefore converges to an artefact of the chosen
   extension, not to a Mumford divisor; and at the true zero itself
   `|∇E_B(x0)|²=6≠0`, so `x0` is not even a critical point for the
   flow to converge to. Any extension engineered so flow lands on
   `x0` already encodes `x0`, i.e. is the existing sieve in disguise.

No salvage as producer or certificate: what survives is only the
generic reminder that analytic energies have tame critical
behaviour, which neither finds a coset divisor nor bounds `δ_class`.
Critical path unchanged: C19 gap-1 / t12 gap-2 orbit-divisor
production, iso discharge, saturation/Coleman fusion, δ_class
formalisation.

## Friction

- 221 not on disk at distinctness-check time (parallel lane), so
  distinctness vs 221 rests on the obscurity of the mechanism name,
  same caveat as 220 vs 219.
- First candidate (Schoenberg–Bochner/Mercer RKHS) was dropped
  before writing: moonshot167 already runs a Hamming-RBF kernel
  surrogate, so RKHS would have been a relabel, not NEW. Checking
  the nearest neighbour's body, not just titles, caught it.
