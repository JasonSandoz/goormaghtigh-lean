# swarm117 lane112 moonshot49 — Mixed-integer branch-and-cut (LP relaxation + cutting planes) on the linearized Mumford system

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write
(test script `/tmp/m49_test.py`).
**A killed moonshot is not progress:** H2 OPEN, span gaps stand
(C19 5/6, t17 4/5, t18 10/11, t12 6/7 per standing state),
delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/swarm116_moonshot_ledger.md`, and
`drafts/swarm117_moonshot*.md` on disk for
`branch.and.cut|cutting plane|mixed.integer|gomory|chvatal|mccormick`:
only hit is this file's own skeleton title. Nearest neighbours,
distinct mechanisms: SoS/Lasserre SDP (moonshot19 — moment
matrix, not LP relaxation of a linearized integer system),
Gröbner/XL (moonshot12 — algebraic elimination, no relaxation),
CDCL/SMT bit-blasting (moonshot7 — Boolean encoding; see escape
hatch below), A*/branch-and-bound (moonshot33 — admissible
heuristic on the coefficient tree, no LP bound, no cuts),
Coppersmith lattice (moonshot8). None is MIP branch-and-cut:
linearize products, solve LP relaxation, separate fractional
vertices with Gomory/Chvátal cuts, branch on fractional vars.

## The moonshot

C19 is `t=19`: `X^2 = f(y) = 1+4y+...+4y^37` (deg 37, genus 18).
A missing generator has Mumford pair `(u,v)`, `u` monic deg 18,
`deg v <= 17`, `u | v^2 - f`, i.e. `v^2 - f = u*w` for some `w`
of deg 19. Producer hunts enumerate `u` in sparse boxes (next
live C19 box 2,110,524,416 candidates per
`swarm116_moonshot_ledger.md`).

Hope: hand the whole quadratic system to a MIP solver instead of
enumerating. Introduce a product variable for every `v_i v_j`
and `u_i w_j`, constrain each by its McCormick envelope over the
box `|coeff| <= 3`, and let branch-and-cut do the work: the LP
relaxation should bound/prune most of the box, and cutting
planes should separate the fractional junk, so the search tree
is far smaller than 2.1e9 enumerated candidates. Objective:
e.g. minimize `sum |coeff|` (sparsity) subject to the 38
coefficient equations.

## Cheap test (exact counts, `/tmp/m49_test.py`, EXIT:0)

1. **Size.** Base vars: `u` 18 + `v` 18 + `w` 20 = 56. Product
   vars: `v_i v_j` 171 + `u_i w_j` 360 = 531. Total 587 vars,
   38 equations, 2,124 McCormick inequalities. Already large,
   and dishonest: eq `k=37` forces `w_19 = -4` (outside the
   `|3|` box — `w` is not sparse-boxed), eq `k=36` gives
   `w_18 = 4u_17 - 4`, and recursively `w = w(u)` is linear in
   `u`, so substituting makes the residual system **cubic** in
   `u`. Honest linearization needs triple products on top of
   the 531 counted.
2. **Relaxation is feasible at the origin.** For `z = xy` with
   `x,y in [-3,3]`, the McCormick envelope at `x = y = 0`
   reduces to `z in [-9,9]`, and each product variable couples
   only to its own two factors. So at `u = v = 0` every product
   variable ranges freely and independently in `[-9,9]`, and
   the script verifies all 37 nontrivial equations (`k=0..36`,
   RHS `f_k in {1,4}`) are satisfiable by product variables
   alone. The LP relaxation therefore contains the origin —
   which is not a generator (`u=y^18, v=0` fails the true
   divisibility) — with objective value 0, the global minimum
   of the sparsity objective. The relaxation bound is vacuous.
3. **Branching doesn't fix it.** An equation can only become
   relaxation-infeasible once every product term in it has both
   factors fixed; until then a free `z in [-9,9]` absorbs the
   residual (RHS `<= 4`). Fixing all 18 `v`-coeffs still leaves
   a `u_i w_j` term absorbing each equation `k<=36`; fixing
   all 18 `u`-coeffs still leaves `v_i v_j` terms for `k<=34`.
   So nodes stay relaxation-feasible until near-total branching
   on the 56 base vars: the branch-and-cut tree is the box
   enumeration it was meant to replace. Gomory/Chvátal cuts are
   generated from this same relaxation; with the origin feasible
   at every shallow node, no cheap cut separates it — cut
   generation would have to encode the quadratic relations
   themselves, i.e. re-derive the system the solver was handed.
4. **Escape hatch is not MIP.** Binary-encoding each coefficient
   and letting conflict learning work is CDCL bit-blasting —
   moonshot7, already tested. Spatial branch-and-bound on the
   continuous relaxation inherits point 2 verbatim.

## Verdict

**KILLED.** The Mumford system's quadratic terms are exactly
what LP relaxation cannot see: McCormick envelopes decouple at
the origin, the relaxation is feasible with optimal objective
at a non-solution, and neither branching (until ~all 56 vars)
nor cutting planes generated from that relaxation prune the
2.1e9-candidate box. No MIP formulation staffs; the only
solver-shaped variant left standing is the already-tested CDCL
encoding. H2 state unchanged: OPEN, closes=0, delta_paid=0.

## Friction footer

- Friction: first candidates (tropical/Berkovich, Stepanov,
  Frey/modular, Heegner) all already in theories2/swarm117;
  novelty grep across six corpora before proposing caught each.
  Smallest fixing rule (already the norm, reconfirmed): grep
  the mechanism name, not the application, before writing.
- Friction: first test run had eq `k=37` "unreachable" — the
  monic-term `w_19=-4` was mishandled; correcting it strengthened
  the kill (cubic residual). Rule: when a cheap test flags one
  equation, check the leading-coefficient equation by hand
  before trusting the count.
- No Lean/GHA/git run; only write is this file.
