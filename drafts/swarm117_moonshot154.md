# swarm119 moonshot154 (swarm117 series) — Operads / Koszul duality (bar–cobar, Ginzburg–Kapranov) for the missing generator

Status: **KILLED (cheap, exact toy + one-line closure obstruction).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress; do not staff.

## Target

Gap-1 orbit-divisor slices: t17 span 4/5, t18 10/11, C19 5/6
(kerDim 5/11/6). One more independent Selmer/Jacobian generator per
slice would close the span (saturation/Coleman/delta still owed even
then). This lane asks whether operadic algebra manufactures it.

## Idea (steelmanned)

Divisor/Jacobian addition is a binary operation with relations
(associativity, commutativity, unit, Mumford reduction relations).
Encode it as a quadratic operad `P` (a deformation of `Com`, or a
`P`-algebra structure on the divisor monoid / on `J_t`). If `P` is
Koszul (Ginzburg–Kapranov), its bar–cobar resolution
`ΩP^! → P` is a small free resolution: syzygies among the known
generators become explicit, and — the hope — a higher syzygy /
`Tor` class, or a Maurer–Cartan element in the deformation complex,
detects/produces the missing class in the 1-dim quotient
`V / span(known)`, `V = F2^kerDim`, without a new divisor search.
Variants: `E∞`/`E2` (little disks) lift of the group law, Koszul
dual cooperad `Com^! = Lie` (up to suspension), deformation theory
of the Mumford relations as an `L∞` algebra.

## Distinctness

`grep -rin 'operad|koszul|bar.cobar|Ginzburg.Kapranov|little disks'
drafts/ --include='*.md'` → **0 hits** (run this lane). Not B1–B50,
not swarm117 moonshots 1–153 (titles scanned; nearest neighbours are
categorical but different: 37 e-graph equality saturation, 52
Fourier–Mukai/spherical twists, 105 Bridgeland stability, 136
ZX-calculus, 139 Lorentzian/matroid Hodge, 143 Jones subfactor —
none is operadic/Koszul, and none has this closure argument).

## Cheap test (run, exact, <1 s)

Toy gap-1 slice `V = F2^6` (C19 shape), known generators
`e1..e5`, missing direction `e6`. Enumerate **every** operation the
algebra structure provides: over `F2` a `Com`-algebra/Lawvere
operation in the known generators is `Σ c_i x_i`, `c_i ∈ F2`
(arity-`n` `Com(n)` is 1-dimensional, the sum/product of all inputs;
repetitions and constants only give such coefficient vectors;
integer coefficients reduce mod 2 in `V`).

```
operations=32 distinct_outputs=32 outputs_with_coord6=1:0 span_dim=5 target_dim=6
arity<=6 Com ops with repetitions=19530 escaping_span=0
```

## Why it dies (structural, not just toy)

1. **Closure.** Every operadic construction from the known
   generators using only the algebra structure (group law) is a
   word/polynomial in them, hence lies in the subgroup/span they
   already generate. The missing generator is by definition outside
   that span. No resolution changes this: bar–cobar terms are tensor
   powers of the *same* algebra, differentials are sums of the same
   operations — syzygies *among* known generators, valued in their
   span. `Tor`/cohomology classes so obtained classify relations and
   deformations of the structure, not new elements of `V`.
2. **Wrong output type.** Koszulness is a property of the operad
   (true and classical for `Com`/`Lie`/`Ass`), independent of `t`,
   the curve, and which slice is gap-1. A `t`-independent theorem
   cannot select the `t`-specific missing coset in
   `V/span(known) ≅ F2`; the only `t`-dependence available is the
   input generators themselves, already exhausted by (1).
3. **Enrichment = old route.** To escape the span one must feed in
   extra structure — curve equations, Mumford `(u,v)` coordinates,
   prime screens, Coleman logs. But then the work is done by that
   input (existing orbit/Mumford/Coleman search), and the operad is
   packaging: a quadratic presentation of Mumford reduction is a
   re-skin of moonshot 12 (Gröbner/XL on the Mumford system) /
   37 (e-graph saturation), both killed. `E∞` lifts likewise add
   coherence data, not elements; over `F2` the Dyer–Lashof-type
   operations act on homology of spaces, and no space with
   `H_*(−;F2) = V` and a computable missing class is on offer —
   constructing one from `J_t` is the original problem.
4. **No delta/saturation payoff either.** Even a perfect resolution
   says nothing about `δ_class` (class-group 2-part) or saturation
   of `Γ`; it neither bounds `Cl(K_t)[2]` nor certifies index.

## Verdict

**KILLED.** Operads/Koszul duality reorganise relations among
generators one already has; gap-1 needs an element one does not
have, and closure under the group law is exactly the span already
known. Do not staff operad/Koszul/bar–cobar/`E∞`-lift variants for
the missing generator, δ_class, or saturation. The live need is
unchanged: one more independent generator at each of t17/t18/C19
by divisor/orbit search, then saturation + Coleman fusion.

## Friction

- Novelty grep was clean on first try; the expensive part of these
  lanes is scanning 153 prior titles, most already killed by the
  same closure/type argument in different vocabulary. A one-line
  ledger of *kill reasons* (not just titles) would let a lane check
  "is my obstruction already the recorded one?" in seconds.
- Toy-first worked: 5-line exact enumeration settled it before any
  literature detour into Koszulness criteria. Keep requiring the
  toy to model the actual gap-1 shape (`F2^s`, span `s−1`).
