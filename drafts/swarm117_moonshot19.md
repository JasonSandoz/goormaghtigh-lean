# swarm117 lane77 moonshot19 — Sum-of-squares / Lasserre moment-SDP certificate for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA run; this note is the only repo write (test script
in `/tmp/m19_test.py`). **A killed moonshot is not progress:**
H2 OPEN, C19 span 5/6, delta_paid=0, closes=0, all GRH labels
whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/swarm117_moonshot{1..10,12,13,14}.md` for
`sum-of-squares`, `Lasserre`, `Positivstellensatz`,
`moment matrix`: **zero hits**. `SDP`/`semidefinite` hits exist
only for the analytic-number-theory *kernel* SDP (Batch P/Q
kernel optimisation, `drafts/batchP_P19_threshold_freeze.md`,
B50's envelope SDP in `drafts/b26_5.py`) — optimising a test
function, not a Positivstellensatz infeasibility certificate
for a polynomial system. Distinct from swarm117 moonshots
1–10,12–14 (square sieve, GA search, determinant method,
Vieta jumping, Wagner assembly, affine sieve, CDCL/SMT,
Coppersmith, NFS index calculus, Mason–Stothers, Gröbner/XL,
quantum ×2): no characters, no search, no solver over bits or
finite fields — a real-algebraic dual certificate (SOS Gram
matrix) whose existence at bounded degree is an SDP, and which
would in principle be Lean-checkable as a polynomial identity.

## The moonshot

C19: `X² = f(y)`, `f = 4R₃₈(y) − 3 = 1 + 4y + … + 4y³⁷`,
genus 18, span 5/6, missing functional `c5+c6=1`. A closing
generator is monic Mumford `u` (deg `m`, say `m=14`, coeffs
`c_i ∈ [−3,3] ∩ Z`) with `v ∈ Z[y]`, `deg v < m`, `u | v²−f`,
i.e. polynomial equations `v² − f = u·q` in the coefficients
of `u, v, q` (`q` deg 23, leading coeff 4), plus box
inequalities `9 − c_i² ≥ 0`, plus the kernel-coord condition.
Hope: instead of enumerating the box (the crack-lane route),
find a Lasserre/Positivstellensatz certificate
`−1 = SOS + Σ (box polys)·SOS + Σ (equation polys)·(free polys)`
at some modest degree `2d`, proving no generator exists in
the box — or, dually, run the moment SDP to extract one.
Same hope applied directly to integral points `X² = f_t(y)`,
`|y| ≤ B`.

## Cheap test (run, `/tmp/m19_test.py`, EXIT:0)

Two facts kill it before any SDP is set up.

**1. The real relaxation is feasible — abundantly.** Drop
integrality, keep equations + box. Take 14 distinct real
roots `α_i = i/100`, `i = −6..7`, and `u = ∏(y − α_i)`.
Exact rational check: `f(α_i) > 0` for all `i`
(`min f(α_i) = 0.773585`), `u` monic deg 14 with
`max|c_i| = 0.070000 ≤ 3` (13/14 coeffs non-integer), and the
interpolant `v`, `deg v ≤ 13`, `v(α_i) = √f(α_i)`
(residual `1.4e-15`), satisfies `u | v² − f` in `R[y]` since
`v²−f` vanishes at every root of the separable `u`. So the
real variety of `v²−f = uq` meets the box: **no
Positivstellensatz certificate of any degree** using only
the equations and box inequalities can prove emptiness.
This is structural, not an accident of the example: for
*every* separable real `u` whose roots avoid `f < 0` (an
`m`-dimensional family), such a `v` exists. Integrality is
the entire content of the problem, and SOS sees integrality
only through explicit discreteness equations. (Same for
integral points directly: real points on `X² = f_t(y)` are
unbounded, discreteness in `y` has degree `2B+1`.)

**2. Adding discreteness prices the SDP out of existence.**
Encoding `c_i ∈ {−3,…,3}` needs
`∏_{k=−3}^{3} (c_i − k) = 0`, degree 7 per coefficient, so a
Lasserre certificate needs relaxation order `2d ≥ 7`, i.e.
`d ≥ 4` — before encoding integrality of `v, q` (coefficient
ranges far wider than `[−3,3]`, discreteness degree = range
width) and before the kernel-coord condition `c5+c6=1`,
which is `F₂`-linear in Selmer coords obtained by
factorisation/discrete-log, with no known low-degree
polynomial expression in the `c_i` at all. Variable count
`n = 14 (u) + 14 (v) + 23 (q, leading coeff fixed) = 51`;
moment-matrix order `C(n+d, d)`:

```
d=1: 52        d=2: 1,378      d=3: 24,804
d=4: 341,055   d=5: 3,819,816
```

At the first order that can even see discreteness (`d=4`)
the SDP has a `341,055 × 341,055` PSD variable
(~5.8×10¹⁰ entries) plus localising matrices for ~37
equations and 14 box inequalities — not solvable, and the
resulting SOS Gram matrix could never be a Lean-checkable
certificate. Sparsity/chordal exploitation does not rescue
it: the equations `v²−f = uq` couple essentially all
coefficients (convolution), so the correlative sparsity
graph is dense. And even a successful certificate would
only re-prove emptiness of a box the crack lanes already
enumerate — it says nothing about `delta_class`, saturation,
or Coleman, so the payoff ceiling was box-emptiness only.

```
RESULT moonshot19 real_relaxation_feasible=1
  sos_no_discreteness=impossible_any_degree discreteness_deg=7
  required_d>=4 moment_order_d4=341055 verdict=KILLED EXIT:0
```

**Verdict: KILLED.** Do not staff SOS/Lasserre/moment-SDP
certificates for the missing generator or for integral
points on `C_t`, at any degree: without discreteness the
real relaxation is feasible (certificate impossible in
principle), with discreteness the first admissible
relaxation order is already astronomically large. The
kernel-SDP of Batch P/Q is a different object and is not
affected by this kill.

## Friction footer

- First test draft verified `u | v²−f` by numeric polynomial
  division and got remainder `9.1e3` — pure ill-conditioning
  (interpolating at roots clustered in `[−0.06, 0.07]` makes
  `v`'s coefficients huge), not a counterexample. Replaced
  with the exact-rational check (`f(α_i) > 0`, `u` coeffs in
  box) plus the root-vanishing argument, which is the actual
  proof. Rule: for clustered-root constructions, verify at
  the roots / exactly, never by coefficient-space division.
- `SDP` grep hits (kernel SDP) initially looked like a
  collision; reading them showed a different mechanism.
  Rule: novelty greps need the hit context read, not just
  counts, when the term is overloaded.
- Guessed: nothing load-bearing. `n=51` and moment orders
  are exact combinatorics; the claim that `v, q` coefficient
  ranges exceed `[−3,3]` is used only qualitatively (it
  worsens an already-fatal count). No Lean/GHA/git run.
