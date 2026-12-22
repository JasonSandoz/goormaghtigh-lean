# swarm117 lane136 moonshot73 — Control theory: Kalman observability / D-optimal sensor placement over primes

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m73_test.py`). **A killed moonshot is not
progress:** H2 OPEN (~84% unconditional / ~58% LTS,
judgement), gap-1 slices t17 4/5, t18 10/11, C19 5/6,
delta_paid=0, closes=0, all GRH/Stage-1 labels whole.

## Distinctness

Grepped `drafts/*.md`, `theories-h2.md`, `STATUS.md`,
`master-theory.md` for `kalman|riccati|observability
gramian|state-space|sensor placement`: **0 hits**. Not in
theories/B1–B50 or swarm117 moonshots on disk (1–72, 74,
75, 77 checked by title) as far as the corpus shows.
Nearest neighbours are distinct mechanisms: moonshot18
(ML ranking of candidates — no state/dynamics), moonshot24
(belief/survey propagation — message passing on a fixed
factor graph, no observability Gramian or Riccati
recursion), moonshot67 (polar codes — channel transform,
no dynamics), moonshot75 (streaming sketches/random
projections — compressing a known vector, not estimating
a hidden state from a sensor sequence), moonshot51/53
(submodular/graph-cut energy minimisation — the D-optimal
subset choice below is a different objective, and §Why
killed shows it cannot help anyway). Kalman filtering's
specific claim — a hidden state becomes reconstructible
because dynamics `A` rotates it past a fixed sensor `C`,
quantified by the observability Gramian — is none of those.

## The moonshot

Model the missing generator on a gap-1 slice (say C19:
known orbit span dim 5 in a 6-dim coordinate space,
missing functional φ) as a hidden state `x ∈ R^6` in a
linear state-space system indexed by primes: dynamics
`x_{k+1} = A x_k + w_k` (hope: `A` = Frobenius/isogeny
action transporting the divisor class between local
conditions), observations `y_k = C_k x_k + noise` (local
Selmer rows at prime `k`). Choose primes by D-optimal
sensor placement (maximise `log det W`, `W` the
observability Gramian `Σ (A^k)ᵀCᵀCA^k`), run a Kalman
filter / Rauch–Tung–Striebel smoother, threshold the
posterior mean of the φ-coordinate to `F2`, and
Mumford-check the resulting candidate. Hope: dynamics
makes the one unobserved direction observable over time,
so the missing generator is estimated rather than
searched, uniformly on t17/t18/C19.

## Cheap test (run, EXIT:0)

Exact/numeric linear algebra on the gap-1 shape `n=6`,
missing direction `v=e₆`: (i) all 4096 subsets of a
12-row pool of candidate prime-observation rows lying in
the known annihilator (orthogonal to `v`), `A=I`
Gramian `W=CᵀC`; (ii) fabricated dynamics `A=` cyclic
shift with a single sensor `C=e₁ᵀ`; (iii) Kalman posterior
mean of the missing coordinate from one observation
`y=1` as a function of invented prior correlation `ρ`;
(iv) `F2` vs `R` dot-product mismatch over all
`c≠0`, `x∈{0,1}⁶`.

```text
A=I pool=12 subsets=4096 max_rank=5 best_lambda_min=0.00e+00 gramian_kernel_contains_missing=1
fabricated_shift rank_obs=6 obs_matrix_is_permutation=True required_observations_are_coordinates_of_x=1
rho=-0.9 kalman_missing_estimate=-0.891
rho=-0.5 kalman_missing_estimate=-0.495
rho=+0.0 kalman_missing_estimate=+0.000
rho=+0.5 kalman_missing_estimate=+0.495
rho=+0.9 kalman_missing_estimate=+0.891
F2_vs_R pairs=4032 mod2_zero_but_integer_positive=1351
RESULT moonshot73 kalman_max_rank=5 lambda_min_always_0=1 fabricated_dynamics_rank6=1 estimate_depends_on_invented_rho=1 new_arithmetic_input=0 verdict=KILLED EXIT:0
```

## Why killed (structural, not just numeric)

1. **There is no dynamics, and without it this is the
   Selmer matrix again.** The missing generator is a
   static divisor class; it does not evolve between
   primes. With the honest `A=I`, the Gramian is
   `W=CᵀC` for the chosen observation rows, observability
   is exactly their row span, and D-optimal placement is
   subset selection inside linear algebra already
   computed. Test (i): over all 4096 subsets of the pool,
   max rank is 5 and `λ_min(W)=0` always, with `v` in the
   Gramian kernel for every subset — sensor placement
   cannot manufacture the sixth direction, because every
   available row already annihilates it. That is the
   gap-1 statement restated, not a route past it.
2. **With invented dynamics, observability is fabricated.**
   Test (ii): a cyclic-shift `A` and one sensor give a
   full-rank observability matrix — because the required
   observations `C A^k x` are literally the coordinates
   of `x` itself. In the arithmetic problem we do not
   have `c·A^k x` for any nontrivial `A`: no theorem
   transports the unknown Selmer coordinate vector by a
   known matrix between primes while keeping the
   transported values computable without knowing `x`.
   Frobenius acts on Galois/Tate-module data, not as a
   known rotation of this finite `F2` coordinate vector
   with readable outputs; supplying such an `A` plus
   readable `CA^k x` would be precisely the missing
   arithmetic input, assumed.
3. **The filter output is prior invention, over the wrong
   field.** Test (iii): with no observation of the missing
   coordinate, its Kalman estimate is `0` at prior
   correlation `ρ=0` and `±0.891` at `ρ=±0.9` — the
   "estimate" is whatever correlation/noise covariances
   `Q,R` one invents, while the truth is fixed; there is
   no canonical noise model on Selmer coordinates.
   Test (iv) compounds this: real-linear observability
   does not respect the `F2` structure (1351/4032 pairs
   have `c·x ≡ 0 (mod 2)` but `c·x > 0` over `Z`), and
   thresholding a posterior mean gives a vector with no
   reason to satisfy the nonlinear Mumford condition
   `v² ≡ f (mod u)`, which the filter never checks.

Resurrection condition (none met): a genuine dynamics
theorem — a known matrix `A` acting on the actual
coordinate space of the unknown class, with values
`c·A^k x` computable from local data without knowing
`x`, and `φ` observable under that pair `(A,C)`. That is
new arithmetic of exactly the strength of the missing
generator itself; control theory supplies none of it:
new_arithmetic_input=0.

## Friction footer

- Friction: first candidate (prismatic/δ-ring Frobenius
  lift) collided mid-lane — parallel lanes landed
  moonshot72 and moonshot77 on prismatic cohomology
  while this lane was testing it, so the mechanism was
  abandoned and re-grepped before committing. Rule
  sharpened: re-check `drafts/swarm117_moonshot*.md`
  titles *immediately before writing*, not only at lane
  start, since sibling lanes land during the cheap test.
- A degree-bound subtlety in the abandoned test (lift
  ansatz inconsistent at small degree bound, consistent
  with free dimension >0 at larger bound) cost one
  iteration; pricing the bound from `deg f'(x^p)` first
  would have avoided it.
- Cheap-test pricing was fine here (4096 subsets of
  6×6 Grams, no exhaustive candidate search).
- No Lean/GHA/git/CAS-heavy run; caps frozen; ceilings
  whole: H2 OPEN, gap-1 t17/t18/C19, delta_paid=0,
  closes=0, GRH labels intact.
