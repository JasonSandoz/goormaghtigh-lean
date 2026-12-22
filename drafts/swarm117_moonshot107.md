# swarm119 moonshot107 (swarm117 series) — Rough paths / Lyons signature of the Coleman path for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness
Checked titles of swarm117 moonshots 1–106 present in `drafts/` (some numbers
absent/concurrent placeholders) and grep for `rough path|lyons|signature.*path|
regularity structure|hairer` over `drafts/swarm117_moonshot*.md`: no hits.
Not B1–B50 literature routes as recorded in memory (those are arithmetic-
geometry routes: Stoll/Selmer/Coleman/Poitou/orbit divisors, reciprocity,
immunity, etc.). Nearest neighbours, and why distinct: moonshot64
(resurgence/exact WKB for the Coleman integral — asymptotic analysis of the
integral itself), moonshot66 (diffusion sampling), moonshot36 (persistent
homology). None uses path signatures / controlled rough paths as the encoding.
This is not the existing Coleman true-annihilator route; it proposes replacing
its linear algebra by signature linear algebra.

## Target gap
Orbit-divisor span is gap-1 on the hard slices (t17 4/5, t18 10/11, C19 5/6,
t12 6/7; full at C13, t15). One missing generator / span vector per hard slice
would, with saturation + Coleman fusion, close that slice. Any producer must
output an exact algebraic object (Mumford `(u,v)` / divisor class) whose
F2 Selmer/box coordinates are certifiably outside the known span.

## Moonshot
Encode a candidate divisor class by a path: e.g. a Coleman-integration path
between residue disks, or a real path in `J_t(R)`/`J_t(C)` from 0 to the class.
Take its Lyons signature
`S(X) = (1, ∫dX, ∫∫dX⊗dX, …)` in the tensor algebra. By Stone–Weierstrass /
signature universality, linear functionals of the truncated signature
approximate any continuous function of the path. Hope: (i) signature
coordinates of known orbit divisors span a hyperplane, (ii) a linear
functional vanishing on them but not on the Selmer kernel detects/produces the
missing direction, (iii) invert signature → endpoint/divisor.

## Cheap test (analytic + numeric, run)
1. **No canonical path, wrong category.** Coleman integration is p-adic and
   (where defined) path-independent up to Frobenius equivariance — that
   independence is the content. A real/complex path in `J_t` requires choosing
   an embedding and a lift/path; signature is invariant only up to
   reparametrisation and tree-like equivalence, and changes with the chosen
   path between the same endpoints (level ≥2 records signed areas / Lie
   brackets). So signature is not a function of the divisor class, hence not
   Galois-, Frobenius-, or Selmer-equivariant. A functional separating known
   signatures need not separate classes; same class, different path ⇒
   different signature. Fatal type mismatch, no computation can repair it
   without first quotienting by exactly the relations that make it Coleman.
2. **No inverse / no producer.** Signature universality is approximation of
   functions *on path space*. Evaluating a signature functional on the
   missing generator requires already having a path representing it — i.e.
   already having the generator. There is no map from a separating linear
   functional to Mumford coefficients `(u,v)`, and tree-like non-injectivity
   means even a full signature does not determine a unique endpoint path,
   let alone an algebraic divisor with exact F2 box coordinates.
3. **Exactness.** The gap is an exact rank statement over F2 (gap exactly 1).
   Signature coordinates are real/p-adic analytic quantities; approximate
   separation (universality is a density theorem, no effective level bound
   here) cannot certify mod-2 linear independence. Any rounding step is
   precisely the unproved step.
4. **Dimension blow-up (numeric).** Truncated signature dimension at path
   dimension `d`, level `L` is `Σ_{k=0}^L d^k`. Computed:
   `d=6: L=3→259, L=5→9331, L=8→2,015,539`;
   `d=11: L=3→1464, L=5→177,156, L=8→235,794,769`
   (using hard-slice kerDims 5/6/7/11 as a generous proxy for `d`; coset
   counts are only `2^5=32 … 2^11=2048`). Even level 3 already exceeds the
   whole F2 coset space it is meant to search, with no effective bound
   saying level 3 suffices. Strictly worse than direct box linear algebra.

## Verdict: KILLED
Structural, not a tuning problem: signature is a path invariant, the missing
object is a divisor class; Coleman theory's value is path-independence, which
signature discards. No producer map, no exact F2 certificate, dimension
blow-up. Buys nothing toward span gap-1, saturation, Coleman fusion, or
δ_class. Do not revisit unless someone exhibits a canonical, Galois-equivariant
path lift of divisor classes — that would be a new theorem, not this moonshot.
Real-math progress: none. Prep/infrastructure: none. Dead end recorded only.

## Friction footer
- Friction: moonshot numbers 76/79/85 absent and 100/105 still placeholders
  from concurrent lanes, so distinctness had to be checked by title+grep over
  present files rather than a single index; a maintained one-line-per-moonshot
  index would make this O(1). Smallest fix proposed: append title+verdict to
  a shared `drafts/swarm117_moonshot_index.md` in each lane brief (not done
  here — disjoint scope, this lane owns only moonshot107).
- No Lean/GHA/git run, per brief. Caps untouched.
