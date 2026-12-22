# swarm117 lane84 moonshot23 — Arithmetic dynamics: dynatomic / canonical-height / equidistribution on the repunit orbit

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline
python3/sympy). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6, delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25` (incl.
theories2 t01's N01–N25 list), `drafts/batchP*.md`,
`drafts/b26_*.py` (B26–B50 headers: projector/expander/C\*/amplifier/
density, period/delta-prism/cluster/mixed-Tate/tower, inert cone/
dual lattice/energy/CSS/Catalan, Li2/Massey/inertia/deformed-EF/
Arakelov, G-function/o-minimal/even-y/order-norm/SoS), and
`drafts/swarm117_moonshot{1–16,19}.md` (square sieve, stochastic
search, Bombieri–Pila, Vieta, Wagner, affine sieve, CDCL/SMT,
Coppersmith, NFS index calculus, Mason–Stothers, Gröbner/XL,
quantum ×2, homotopy, model theory, SoS/Lasserre) for:
`arithmetic dynamics`, `dynatomic`, `canonical height` (hits are
Jacobian Néron–Tate, not dynamical), `portrait`, `equidistribution`,
`Bilu`, `Yuan–Zhang`, `preperiodic`, `Call–Silverman`.
Zero hits for the dynamical package. Distinct from B45 (Arakelov
height on `J_t`) and theories t20 (height bounds): this is
polynomial dynamics on `P^1`, not heights on the Jacobian.

## The moonshot

The repunit is an orbit: for the affine map `A_y(z) = y·z + 1`,

```
A_y^n(0) = 1 + y + … + y^(n−1) = R_n(y).
```

So a Goormaghtigh equality `R_m(x) = R_n(y)` says two dynamical
systems `A_x`, `A_y` reach a common value from `0` at times `m ≠ n`.
Moonshot: import arithmetic dynamics — Call–Silverman canonical
height `ĥ`, dynatomic curves `Φ_n(z,c)=0`, preperiodic-portrait
rigidity, and Bilu / Yuan–Zhang equidistribution of small points —
to force `x, y` into a finite portrait list, bypassing the Selmer /
delta_class / Coleman stack entirely (in particular the C19 span
gap and t17/t18/C19 GRH-conditional delta rows).

## Cheap test (run, exact + numeric)

1. **Orbit identity confirmed:** symbolically `A_y^n(0) = R_n(y)`
   for `n = 1..9`. The dynamical reading is exact, not an analogy.
2. **Degree obstruction (exact):** the first three orbit points
   `(0, R_1) = (0,1)`, `(R_1, R_2) = (1, 1+y)`,
   `(R_2, R_3) = (1+y, 1+y+y²)` are collinear: both secant slopes
   equal `y`, second divided difference `= 0`. Hence any quadratic
   polynomial `P(z) = a z² + b z + 1` over `Q(y)` realising the
   orbit `0 ↦ R_1 ↦ R_2 ↦ R_3` has `a = 0`, `b = y` — it *is*
   `A_y`. No degree-≥2 polynomial dynamics realises the repunit
   orbit; degree is a conjugacy invariant, so no change of
   coordinate repairs this.
3. **Growth obstruction (numeric, `y=2`):** `R_n(2) = 2^n − 1`,
   so `log log R_n / n → 0` (0.194, 0.131, 0.083, 0.050 at
   `n = 10, 20, 40, 80`). A degree-`d ≥ 2` polynomial orbit is
   either preperiodic (bounded) or doubly exponential with
   `log log |P^n(0)| / n → log d ≥ log 2 = 0.693`. Singly
   exponential repunit growth sits strictly between the two
   dynamical regimes — exactly the degree-1 case.
4. **Portrait triviality:** `A_y` has the single fixed point
   `z* = 1/(1−y)` and is globally linearisable,
   `A_y^k(z) − z* = y^k (z − z*)`. Preperiodic points satisfy
   `(y^k − 1)(z − z*) = 0`: for `|y| > 1` the only preperiodic
   point is `z*` itself. Dynatomic curves degenerate, the
   canonical height is `ĥ(z) = log|z − z*|`-type with no Northcott
   property, and equidistribution hypotheses (degree ≥ 2,
   `ĥ → 0` sequences of distinct points) cannot be met.

## Verdict

**KILLED, structurally, at the hypothesis check.** Arithmetic
dynamics' effective machinery (canonical height + Northcott,
dynatomic finiteness, equidistribution) requires degree ≥ 2;
the repunit orbit is intrinsically degree 1, proved three
independent ways above (collinearity `a=0`, growth exponent,
linearisability). Embedding into a quadratic family (e.g.
`z² + c`) destroys the orbit identity `A_y^n(0) = R_n(y)`, which
was the entire content of the proposal. Nothing here touches
kerDim, span, delta_class, or Coleman; no follow-up lane priced.
Do not re-propose under names: preperiodic portrait, dynatomic,
dynamical canonical height, small-points equidistribution on
`R_n`, Lattès-map disguise (Lattès maps are degree ≥ 2 and
inherit obstruction 2).

```
RESULT swarm117_moonshot23 theory=arithmetic_dynamics_dynatomic novel=1 affine_iterate_eq_Rn=1 quad_coeff_a=0 growth_loglog_over_n_to_0=1 preperiodic_trivial=1 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

## Friction footer

Friction: "canonical height" grep hits (Jacobian Néron–Tate) nearly
masked the novelty check — same-name-different-object again, as with
B-series letter reuse. Rule: novelty greps for imported machinery
must include the object's home context (`dynatomic`, `preperiodic`,
`degree ≥ 2`) not just the shared noun (`height`); and every
dynamics/height moonshot states the degree of its map and the
growth type of its orbit before any theorem is quoted — here that
one line (`deg A_y = 1`, singly exponential) was the whole kill.
