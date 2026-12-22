# swarm119 lane3 moonshot96-retry — Ehrhart / Barvinok lattice-point counting for the missing generator

One new moonshot, cheap test run, verdict below. No Lean/GHA/git run;
this note is the only repo write (test inline, python3). **A killed
moonshot is not progress:** H2 OPEN, delta_paid=0, closes=0, all GRH
labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/`, `drafts/batchP*.md`, `drafts/b26_*.py`
(B26–B50 headers), and `drafts/swarm117_moonshot*.md` for:
`ehrhart`, `barvinok`, `lattice-point counting`,
`integer point transform`, `Brion`, `polytope.*Mumford`.
Only hits: an unrelated sphere-packing blog URL containing
"ehrhart" (`theories-h2.md:4716`, `drafts/theories/t19.md:84`).
Adjacent but distinct, already listed: SOS/Lasserre moment-SDP
(moonshot19 — SDP relaxation of the quadratic system, not exact
lattice counting), mixed-integer branch-and-cut (moonshot49 —
LP relaxation + cuts, a search), CAD/QE (moonshot32), lattice
sieving/CVP on the Coleman-log lattice (moonshot43 — a different
lattice entirely). None uses Ehrhart theory, Brion's theorem, or
Barvinok's signed-decomposition counting algorithm.

## The moonshot

C19 (and the other span-gap slices t12/t17/t18): a closing
generator is a monic Mumford pair `(u,v)`, `deg u = m`,
`deg v < m`, coeffs in a box (e.g. `m=14`, `c_i ∈ [-3,3]`,
box `7^14 ≈ 6.8×10^11`), with `u | v² − f`, `f = 4R_{38}(y) − 3`
for C19. Exhaustive box search is the expensive incumbent.

Moonshot: replace search by **counting**. Barvinok's algorithm
counts lattice points in a rational polytope in time polynomial
in the input size for fixed dimension (signed decomposition into
unimodular cones; Brion/Ehrhart generating functions). If the
feasible set `{(u,v) in box : u | v² − f}` were (the lattice
points of) a rational polytope — or a short signed sum of such —
then a count oracle on sub-boxes would extract a witness by
binary subdivision in `O(dim · log box)` counts, and a count of
0 would certify a box empty without enumerating it. Either way
the `6.8×10^11` enumeration collapses.

## Cheap test (run here, python3 exact, seconds)

1. **The feasible set is not convex, hence not a polytope's
   lattice points — already at `m=2,3`.** Exact enumeration
   (rational remainder of `v²−f` mod monic `u`):
   - `m=2`, coeffs in `[-3,3]`: box `2401`, feasible `2`,
     density `8.3×10⁻⁴`: `(u,v) = (y², −1−2y)` and `(y², 1+2y)`.
   - `m=3`, coeffs in `[-2,2]`: box `15625`, feasible `2`,
     density `1.3×10⁻⁴`: `(y³, −1−2y)` and `(y³, 1+2y)`.
   - Integral midpoints of feasible pairs lying back in the set:
     `2/4` in both cases — the cross midpoint `(y^m, 0)` is
     integral, lies in every convex set containing both feasible
     points, and is **not** feasible (`v²−f ≡ −(1+4y) mod y² ≠ 0`;
     checkable by hand: `(1+2y)² = 1+4y+4y² ≡ f (mod y²)` since
     `f = 1+4y+4y²+…`, while `0² − f ≡ −1−4y`).
   So no rational polytope has exactly the feasible set as its
   lattice points, at any `m ≥ 2` (the same pair `(y^m, ±(1+2y))`
   is feasible for all `m`, midpoint `(y^m,0)` never is). The
   hypothesis Barvinok/Brion needs fails structurally, not in
   constants: divisibility `u | v²−f` is a system of bilinear
   equations, and its solution set is a nonconvex algebraic set,
   not a polytope. Signed decompositions do not rescue this —
   they decompose a polytope one already has; producing a short
   signed-polytope representation of a quadratic variety's
   lattice points is the whole problem restated.

2. **What Ehrhart does count here is useless.** The box itself
   is a polytope with Ehrhart polynomial `(6n+1)^14`
   (`n=1: 678223072849 = 7^14`, `n=2: 3937376385699289`, …) —
   it counts candidates, says nothing about the quadratic
   constraint, and a candidate count is not a witness or an
   emptiness certificate for the feasible subset (density
   `~10⁻⁴` already at toy `m`, far sparser at `m=14`).

3. **Dimension is not fixed anyway.** Barvinok is polynomial
   only in fixed dimension; counting lattice points in general
   dimension is #P-hard. Here `dim = 2m` grows with the slice
   (`m=14` ⇒ 28, before any monomial lifting of the bilinear
   remainder equations, which pushes past 100 variables:
   `v_i v_j` alone is 105 monomials at `m=14`). Even if a
   polytope encoding existed, the fixed-dimension guarantee
   the moonshot leans on would not apply at the dimensions
   that matter.

## Verdict

**KILLED, in principle.** Mechanism is new to the
theories/B1–B50 and swarm117 moonshot lists, but the feasible
set is provably nonconvex (explicit midpoint counterexample,
valid at every `m ≥ 2`), so there is no polytope for
Ehrhart/Brion/Barvinok to count; the only Ehrhart polynomial
available counts the box, not solutions; and dimension `2m`
voids Barvinok's fixed-dimension polynomiality regardless.
Do not staff. Zero progress: no slice moved, delta_paid=0,
closes=0.

`RESULT swarm117_moonshot96 theory=ehrhart_barvinok_counting novel=1 feasible_m2=2/2401 feasible_m3=2/15625 midpoint_in_set=2/4 nonconvex=1 dim_2m=28 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Novelty grep friction: `ehrhart` hits an unrelated URL slug in
  theories-h2/t19, so a naive hit-count would have falsely
  flagged this as listed. Rule: inspect hit context, not just
  counts, before declaring adjacency.
- The toy-`m` enumeration only finds the trivial generator
  `(y^m, ±(1+2y))`; that is enough for the nonconvexity kill
  (one explicit pair + midpoint), but do not quote the toy
  densities as estimates for the `m=14` box.
- Guessed: nothing computational; counts above are from the run
  quoted. Barvinok fixed-dimension polynomiality / #P-hardness
  in varying dimension are standard results stated without a
  checked reference — adequate for a kill (the nonconvexity
  point alone suffices), do not quote as repo-verified.
