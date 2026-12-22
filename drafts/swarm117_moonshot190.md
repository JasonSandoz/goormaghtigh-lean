# swarm119 moonshot190 (swarm117 series) — Grothendieck inequality / Krivine–Goemans–Williamson SDP rounding for the missing generator

**Verdict: KILLED** (as a missing-generator producer and as a certificate;
no live salvage beyond generic heuristic search already covered by other
lanes). Cheap test below, exact arithmetic, <0.1s, no Lean/GHA/git.

## Distinctness

Grep over `drafts/swarm117_moonshot*.md` (titles 1–189 as present on disk;
185 still a placeholder title and 188 absent at writing time — concurrent
lanes) plus `drafts/theories{,2}` (B1–B50) for
`Grothendieck inequality|Goemans|Krivine|hyperplane rounding`: zero hits.
Nearest neighbours, all different mechanisms:

- moonshot19 (sum-of-squares / Lasserre moment-SDP *certificate*): that is
  the dual side — an exact infeasibility proof if the SDP is infeasible.
  This moonshot is the primal side — *rounding* an SDP optimum to a sign
  vector hoping it is the missing generator. Opposite direction, opposite
  exactness properties (see Kill 2).
- moonshot42 (QUBO/Ising ground state), moonshot45 (annealing/Wang–Landau),
  moonshot51/53 (graph cuts): exact or heuristic optimisation of a
  bad-root energy. GW rounding would be one more heuristic optimiser of
  the same energy, with a weaker (ratio-only) guarantee than exact QUBO.
- moonshot146 (Galois isotypic projection) and moonshot155 (Gaussian
  comparison) mention Grothendieck/Talagrand-adjacent names in passing;
  neither is SDP rounding.

## Setting (what it would have to produce)

Gap-1 slices: known orbit divisors span codimension 1 of the relevant
Selmer/kernel space (t17 4/5, t18 10/11, C19 5/6, t12 6/7). A producer must
output a divisor class on `J_t` (equivalently a Mumford pair `(u,v)`,
`v² ≡ f_t mod u`, or a 2-Selmer class) linearly independent of the known
span, with a checkable certificate. A method whose output is only
"probably near-optimal" in some encoding, or whose failure is
inconclusive, pays 0: the survivor, if it exists in the box, is a single
exact algebraic object, not a near-optimum.

## The moonshot

Grothendieck's inequality: for a real matrix `A` with
`|∑ a_ij x_i y_j| ≤ 1` for all sign vectors `x,y ∈ {±1}^n`, one has
`|∑ a_ij ⟨u_i,v_j⟩| ≤ K_G` for all unit vectors `u_i,v_j`, with
`1.67… ≤ K_G ≤ 1.78…`. Krivine / Goemans–Williamson turn this into an
algorithm for quadratic pseudo-boolean optimisation
`max ∑ a_ij x_i x_j`, `x ∈ {±1}^n`: solve the SDP relaxation
`max ∑ a_ij ⟨v_i,v_j⟩`, `‖v_i‖=1`, then round by a random hyperplane,
`x_i = sign⟨v_i, r⟩`. Since
`E[x_i x_j] = (2/π) arcsin⟨v_i,v_j⟩`, for MaxCut-type objectives this
guarantees an `α_GW ≈ 0.87856` fraction of the SDP (hence integer)
optimum in expectation.

Proposed use: encode Mumford-box candidates / prime-screen conditions as
sign variables with a quadratic objective rewarding satisfied screens,
solve the SDP, round, and hope the rounded sign vector decodes to the
missing generator — with the Grothendieck constant supposedly bridging
the continuous relaxation and the discrete survivor.

## Kill

**Kill 1 — encoding type mismatch.** Grothendieck/GW applies to a *real
bilinear/quadratic form in sign variables*. The defining conditions here
are not of that form: Mumford coefficients range over integers in a box
(not `±1`), the condition `v² ≡ f_t (mod u)` is a polynomial congruence
of degree > 2 over `ℤ`/`F_p`, and each prime screen is a condition mod
`p` for many different `p`. Bit-encoding coefficients and congruences
into a quadratic pseudo-boolean form requires auxiliary variables and
penalty terms for every carry/modular reduction; the resulting objective
is an artefact of the encoding, its optimum is dominated by penalty
weights, and the `α_GW` ratio guarantee then bounds a quantity with no
arithmetic meaning. There is no theorem transporting `K_G` across this
encoding: the inequality compares two optima of the *same* real matrix
`A`, and no canonical `A` is attached to `J_t`, its Selmer group, or the
screen system.

**Kill 2 — ratio guarantee ≠ exact survivor; integrality gap is real.**
Even granting a perfect quadratic encoding, GW guarantees only
`E[value] ≥ 0.87856 · OPT`. The gap-1 problem needs the exact optimum
(the unique independent class) or an exact proof of absence; a
12%-of-optimum shortfall is exactly where a sole survivor hides, and
rounding failure is inconclusive (rounding miss vs. genuine absence are
indistinguishable). The SDP optimum itself does not certify the integer
optimum, by the standard integrality gap. Cheap exact test
(MaxCut form `max ∑_{i<j} (1−x_i x_j)/2` on `K_n`; SDP value attained by
simplex vectors with `⟨v_i,v_j⟩ = −1/(n−1)`):

```
K3:  pairs=3   integer_opt=2   simplex_SDP_value=9/4   = 2.2500  gap=0.2500
K5:  pairs=10  integer_opt=6   simplex_SDP_value=25/4  = 6.2500  gap=0.2500
K7:  pairs=21  integer_opt=12  simplex_SDP_value=49/4  = 12.2500 gap=0.2500
K11: pairs=55  integer_opt=30  simplex_SDP_value=121/4 = 30.2500 gap=0.2500
triangle disequalities x1!=x2, x2!=x3, x1!=x3:
  integer max satisfied = 2 of 3;  SDP (120° vectors) value = 2.25
alpha_GW approx = 0.87857  (ratio guarantee, not exactness)
```

So already on `K_3` the relaxation overstates the discrete optimum by
`1/4` — a threshold test on the SDP value cannot certify that a sign
assignment attaining it exists, and symmetrically a rounded assignment
falling short certifies nothing. Contrast moonshot19: an *infeasible*
Lasserre SDP is an exact certificate; a *feasible* GW SDP plus rounding
is neither a producer with guarantees nor a certificate of absence.

**Kill 3 — needle probability.** Where the SDP optimum is degenerate or
near-degenerate (generic once penalty terms from Kill 1 flatten the
objective), hyperplane rounding is essentially a random sign vector:
hitting a specified survivor pattern (up to flip) in `n` sign variables
has probability `2^(1−n)` — `1.5e-5` at `n=17`, `6.0e-8` at `n=25`.
Repeating rounding to compensate is just random search over the box,
strictly dominated by the existing deterministic prime screens, which
already enumerate/kill candidates exactly. GW adds no screening power:
every rounded candidate still needs the usual Mumford/Selmer check, and
every non-rounded candidate remains unexcluded.

**No salvage reading.** If the quadratic encoding were exact and small
enough for GW to matter, exact QUBO/branch-and-cut (moonshots 42/49)
would solve it exactly and GW would be a downgrade. If it is large,
Kills 1–3 apply. The Grothendieck constant itself is a statement about
real Banach-space geometry; nothing in it references `f_t`, `J_t`, or
2-Selmer classes, and importing it would require first building the
encoding whose absence is Kill 1 — i.e. the whole problem.

## Salvage

None for production or certification. Pays 0 toward gap-1, δ_class, and
saturation. Do not revisit unless someone exhibits a *canonical* real
matrix `A` attached to a gap-1 slice whose sign-optimum provably decodes
to the missing class — that would be a new theorem, not an application
of GW rounding.

## Friction footer

- 185 was still a placeholder title and 188 absent on disk at writing
  time (concurrent lanes), so distinctness is against 1–184/186/187/189
  present plus the B1–B50 theories grep; a collision with an in-flight
  185/188 on SDP rounding is possible in principle but unlikely given
  the grep-clean history. Title-first drafting made the in-flight lanes
  visible; no rule change needed.
- The `K_n` gap test is a mechanism test (integrality gap + ratio-only
  guarantee), not a computation on `J_t`; the load-bearing kills are
  Kill 1 (no canonical quadratic encoding of the congruence/screen
  system) and Kill 2 (exact survivor vs. 0.878-ratio guarantee).
- No Lean, no GHA, no git, per brief.
