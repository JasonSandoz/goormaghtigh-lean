# swarm117 lane95 moonshot32 — Real quantifier elimination / CAD (Tarski–Seidenberg, Collins, QEPCAD) for the missing generator

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the
only repo write (test script `/tmp/m32_test.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span
5/6 (missing `c5+c6=1`), delta_paid=0, closes=0, GRH
labels whole.

## Novelty check (done before proposing)

Grep for `cylindrical algebraic|Tarski|Seidenberg|
quantifier elimination|real closed|QEPCAD|Basu` over
`drafts/theories/*.md`, `drafts/theories2/*.md`,
`drafts/swarm117_moonshot*.md`: no hits. Nearest cousin,
distinct: Pila–Wilkie / o-minimal *counting* on Coleman
disks (theories2 t01 N08, = B47) — an asymptotic count of
rational points in a definable set, not a decision
procedure; and SOS/Lasserre (moonshot19), CDCL bit-blasting
(moonshot7), homotopy continuation (moonshot15) — none is
exact real QE/CAD. This lane claims novelty only for
CAD/QE as an exact solver/pruner, and its kill below uses
o-minimality (the B47-adjacent fact) as one leg — stated
plainly.

## Idea

The live C19 producer hunt seeks a Mumford pair `(u,v)`,
`u` monic degree `d=17`, `deg v < 17`, `u | v^2 - f_t`
(`C_t: X^2 = f_t(y)`, `f_t = 4R_{2t}(y)-3`, `t=19`,
`deg f_t = 37`), sparse (next unexhausted territory per
ledger via moonshot27: deg17, weight 7, coeffs `-3..3`,
`|3|` present, box 2,110,524,416), with Selmer coords
hitting `c5+c6=1`. Writing `v^2 - f_t - u h = 0` gives 38
quadratic equations. Real QE is *decidable* (Tarski–
Seidenberg) and CAD (Collins; QEPCAD) decides such
systems exactly over `R`, with Basu–Pollack–Roy giving
singly-exponential-in-`n` algorithms. Bait: fix a support
(7 nonzero slots of 34), and CAD decides real feasibility
of 38 quadrics in 7 unknowns — overdetermined by 31, so
most supports should be real-infeasible, pruning the box
without enumerating values. Or, grander: one QE formula
for the whole search.

## Cheap test (run, `/tmp/m32_test.py`, EXIT:0)

(1) The unconstrained real relaxation is trivially SAT
with a 17-dimensional solution family: for any 17 distinct
`y_i >= 0` (so `f_t(y_i) > 0`), let `u = prod(y-y_i)` and
`v` the degree-<17 interpolant of `sqrt(f_t(y_i))`
(signs arbitrary); then `u(y_i)=0`, `v(y_i)^2=f_t(y_i)`,
distinct roots, so `u | v^2-f_t` over `R` exactly.
Numerically (seed 32, `y_i in [0,0.9]`):

```
trial0 max|v(y_i)^2-f(y_i)|=4.754e-12 max|u_coeff|=55.6 max|v_coeff|=3.704e+04 coeffs_in_[-3,3]=False
trial1 max|v(y_i)^2-f(y_i)|=3.446e-12 max|u_coeff|=30.1 max|v_coeff|=7.220e+03 coeffs_in_[-3,3]=False
supports C(34,7)=5379616 ledger_box=2110524416 breakeven_checks_per_support=392.3
value_assignments_per_support 6^7=279936  bounded_coeff_disjunction 7^34=5.412e+28
BPR-style (s*d)^n s=38 d=2: n=34 log10=63.9; n=7 fixed-support log10=13.2
RESULT moonshot32 real_relaxation_SAT=1 (17-dim family) integer_definable_in_RCF=0 verdict=KILLED
EXIT:0
```

(2) Pricing: `C(34,7) = 5,379,616` supports; against the
ledger box 2,110,524,416, per-support CAD breaks even
only if one CAD call costs less than ~392 candidate
checks. (3) Complexity scales: BPR-style `(s d)^n`,
`s=38`, `d=2`: `10^63.9` at `n=34`, `10^13.2` even at
fixed-support `n=7` (bounds, not runtimes — but CAD
projection alone on 38 quadrics in 7 vars produces
thousands of projection polynomials, far past 392 simple
checks per support, times 5.38M supports).

## Why killed

1. **The real relaxation carries no information.** QE's
   natural formula (existence of real `(u,v,h)`) is SAT
   for a 17-parameter family of reasons having nothing to
   do with sparse integer points — generic real solutions
   have coefficients of size `10^1`–`10^4`, nowhere near
   the `-3..3` box. Decidability is not the bottleneck;
   the *discreteness* is, and that is exactly what RCF
   cannot see.
2. **Integrality is not definable in RCF.** `Z` is not
   definable in `(R,+,.)` (o-minimality of real closed
   fields). A bounded box can only be encoded as a finite
   disjunction — `7^34 ≈ 5.4e28` assignments, or per
   support `6^7 = 279,936` value assignments — i.e.
   enumeration wearing a QE costume, strictly worse than
   checking candidates directly. Weight/sparsity and the
   target `c5+c6=1` (an `F_2` Selmer-coord condition,
   depending on factorisation/Legendre data) are likewise
   not real-algebraic conditions on `(u,v)`.
3. **The one non-vacuous niche (per-support real
   pruning) is priced out.** Real-infeasibility of a
   support is a valid necessary condition, and with 38
   equations in 7 unknowns it would presumably prune
   most supports. But break-even is ~392 candidate
   checks per support across 5,379,616 supports; a single
   CAD/QEPCAD call on 38 quadrics in 7 variables costs
   orders of magnitude more than that (projection phase
   alone), before any cell lifting. Cheaper real
   relaxations (interval/Bernstein subdivision) are a
   different, already-adjacent idea (theories2 t18
   mention), not CAD, and are not claimed here.

Verdict: **KILLED**, do not staff. No QE/CAD formulation
expresses the actual target (sparse + integer + coord
condition), and its only expressible fragment
(per-support real feasibility) loses to direct enumeration
by the break-even count. Nothing here moves span,
saturation, Coleman, or delta.

## Friction footer

- Decidability bait: "Tarski says decidable" priced a
  decision problem (real existence) that is trivially SAT
  and orthogonal to the discrete search. Rule: before
  pricing any exact-solver moonshot, check that its native
  semantics can *express* all three target constraints
  (here: sparsity, integrality, `F_2` coords) — moonshot27
  (ISD, no `H`) and this lane are the same failure shape.
- Conditioning trap in the test: verifying `u | v^2-f`
  by polynomial remainder failed numerically (cancellation
  at `|v| ~ 1e4`); verifying at the roots `y_i` is exact
  and stable. Rule: verify constructed objects at their
  defining points, not via the ill-conditioned derived
  quantity.
- Guessed: nothing load-bearing; `deg f_t = 37`, deg17
  territory, box 2,110,524,416, and `c5+c6=1` quoted from
  moonshot27/ledger; `(sd)^n` figures are complexity-scale
  bounds, labelled as such, not measured runtimes.
