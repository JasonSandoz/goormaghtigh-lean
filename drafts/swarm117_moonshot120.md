# swarm119 moonshot120 (swarm117 series) — ADMM / Douglas–Rachford operator splitting (consensus projections) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grepped `drafts/swarm117_moonshot{1..119}.md`, `drafts/theories/`
and `drafts/theories2/` (B1–B50 lineage) for
`ADMM|Douglas|Rachford|proximal|operator splitting|alternating
direction|consensus optim`: only hits are this file and a false
positive (`mrdouglasny`, a GitHub username, theories/t15.md:39).
Nearest neighbours are different machinery: moonshot2 (stochastic
local search / GA), moonshot45 (simulated annealing / parallel
tempering), moonshot49 (mixed-integer branch-and-cut — LP relaxation
+ cutting planes, no splitting), moonshot51/53 (graph-cut exact
minimisation of a submodular energy), moonshot43 (lattice CVP
sieving). Deterministic operator splitting / consensus ADMM as such
is untouched. (Caveat: moonshot118 is still a title-less placeholder,
so distinctness against it rests on nothing; see friction footer.)

## The idea

The live obstruction is the last orbit-span gap of 1 on hard slices
(t17 4/5, t18 10/11, C19 5/6, t12 6/7): one more independent
generator/divisor is owed, searched for in a Mumford-coefficient box,
with saturation/Coleman fusion still owed. Moonshot: split the
feasibility problem into two sets and run **consensus ADMM /
Douglas–Rachford** between them —

- A = { (u,v) : v² ≡ f_t (mod u), u monic } (the Mumford variety),
- B = { coefficient vectors in the box, integral, whose σ-image is
  outside the span of the known generators } (discreteness +
  independence),

alternating projections P_A, P_B with a dual variable enforcing
consensus x = z. Hope: each projection is cheap separately (algebra
on one side, rounding/box on the other), the augmented-Lagrangian
penalty ρ can be tuned for fast consensus, and the iterates converge
to a feasible point — the missing generator — without exhausting
the box, in the way ADMM routinely cracks large structured
feasibility problems in signal processing / control.

## Cheap test (numeric toy + structural, run this lane)

Toy analogue keeping the two essential features — a quadratic
equality set and an integer lattice box: A = {a² + b² = N},
B = ℤ² ∩ [−box, box]², scaled ADMM (= Douglas–Rachford for
indicator functions), 2000 iterations max, exact cycle detection,
random starts. Crucially the toy gives the moonshot its best case:
P_A is radial projection, O(1) and exact, which the real problem
does not have (below).

```
N=25      box=+-6    lattice_pts=12  box_size=169       feasible 16/300, cycle 230, timeout 54
N=65      box=+-10   lattice_pts=16  box_size=441       feasible 14/300, cycle 135, timeout 151
N=10007   box=+-200  lattice_pts=0   box_size=160801    feasible 0/300,  timeout 300   (infeasible)
N=1000037 box=+-2000 lattice_pts=8   box_size=16008001  feasible 0/300,  cycle 10, timeout 290
needle N=100352 (1 first-quadrant rep, box=+-500): feasible 0/200,   cycle 7,   timeout 193
needle N=103058:                                    feasible 0/200,   cycle 2,   timeout 198
needle N=103968:                                    feasible 1/200,   cycle 3,   timeout 196
```

Even in the dense toy (12–16 feasible points in a box of a few
hundred) ADMM finds one from only ~5% of starts; the rest cycle
exactly or fail to converge in 2000 iterations. In the needle
regime that matches gap = 1 (a handful of feasible points in a
large box) success is 0–1 in 200–300 starts. Nonconvex ADMM has no
convergence theorem to appeal to — both sets here are nonconvex
(quadratic equality; lattice) — and empirically it behaves like it.

Three structural kills compound this:

1. **ρ is a no-op, or else buys infeasibility.** For indicator
   functions of A and B the scaled ADMM iteration is independent of
   the penalty ρ (it cancels; the method is exactly
   Douglas–Rachford), so there is no tuning knob. Softening either
   constraint to make ρ meaningful means finite-ρ solutions are
   generically infeasible, and ρ → ∞ is exactly the ill-conditioned
   limit with no finite certificate.
2. **Neither real projection is cheap; P_A is the problem itself.**
   The Mumford condition v² ≡ f_t (mod u) is a congruence, not a
   real equation. Its real relaxation (introducing a quotient w,
   v² + uw = f_t over ℝ) makes P_A a nearest-point problem on a
   nonconvex algebraic variety — at least as hard as feasibility,
   NP-hard in general — and a real-relaxed point rounds to an exact
   congruence only once the consensus residual is below lattice
   scale, i.e. after the search is already done. P_B is no better:
   "σ-image outside the known span" is an 𝔽₂ parity condition, so B
   is a union of lattice cosets and P_B is a closest-vector-type
   projection (cf. moonshot43, killed on the lattice side). The toy
   succeeded as rarely as it did *with* an O(1) exact P_A; the real
   oracle does not exist.
3. **Non-convergence certifies nothing, and feasibility in-box is
   not known.** Gap = 1 says the known span is one short; it does
   not promise a new generator inside the current box (enlarged-Γ
   index-2 obstruction at t18/C19). The infeasible toy
   (N=10007) timed out 300/300, indistinguishable from the feasible
   needle cases timing out ~98% of the time. Lean needs an exact
   presence/absence/span statement; ADMM supplies neither a
   generator (except by luck, as a heuristic candidate) nor an
   infeasibility certificate, and says nothing about saturation or
   δ_class.

## Verdict: KILLED

Consensus ADMM / Douglas–Rachford fails already on the favourable
toy (≤5% success dense, ~0% needle, exact cycles common), the
penalty parameter is illusory for feasibility splitting, both real
projections are as hard as the original search (congruence variety
on one side, 𝔽₂-coset lattice on the other), and non-convergence is
uninformative exactly where a certificate is owed. At best it is a
candidate-generation heuristic strictly dominated by the already
tested GA/annealing lanes (moonshots 2/45). Do not revisit unless a
cheap exact P_A oracle for the Mumford congruence appears — which
would itself close the gap directly, making the splitting moot.

## Friction footer

- Friction: moonshot118 is still a title-less "DRAFT IN PROGRESS"
  placeholder, so distinctness against 118 could not be checked at
  all; 109–117 placeholders noted by earlier lanes have since been
  filled or titled, 118 has not.
- Smallest fixing rule: placeholder-first lanes must put the working
  title in the placeholder in the same write (as this lane did), so
  parallel lanes can check distinctness from titles alone.
- No Lean/GHA/git run, per brief; test was pure python3 arithmetic.
