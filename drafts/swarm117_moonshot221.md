# swarm133 moonshot221 (swarm117 series) — Representation stability / FI-modules (Church–Ellenberg–Farb, Nagpal) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (1–220 on disk), `drafts/theories/`,
`drafts/theories2/` (B1–B50 territory), `theories-h2.md`,
`master-theory.md`, `dead_end.md` for
`representation stability|FI-module|FI module|Church–Ellenberg|Specht`
= 0 hits. Nearest neighbours, different mechanisms: 99 (symbolic
regression cross-slice formula discovery — curve-fitting the
t-sequence, no functor/category structure), 97 (causal invariance
across prime environments), 146 (finite Galois-group isotypic
projection at a fixed slice), 154 (operads/Koszul duality),
208 (Burnside/Pólya orbit counting). None is representation
stability: an FI-module is a functor `V : FI → Mod_R` from finite
sets and injections, so each `V_n` is an `S_n`-representation with
maps `V_n → V_m` for every injection; finitely generated
FI-modules are representation-stable (Church–Ellenberg–Farb;
Nagpal: FI-modules over a Noetherian ring are Noetherian) —
eventually polynomial dimension, eventually stable multiplicities
(char 0 form), generation in bounded degree.

## The idea (steelman)

Arrange the slices as a sequence `V_t` = Selmer kernel space at
slice `t`, with known orbit-divisor span `W_t ⊂ V_t` and gap
quotient `Q_t = V_t/W_t` (dim 1 at C19, dim 2 at t12). If `V_•`
(or `Q_•`) were a finitely generated FI-module in `t` — or in the
number of prime screens — stability would bound the degree in
which new generators can appear, force `Q_t` to be generated from
low slices, and perhaps force the missing `φ=1` generator at
C19/t12 to exist (or the gap to close) without sieving the coset.

## Cheap test (run, exact, inline python3, EXIT:0)

Real kerDim sequence (STATUS.md:2570–2573, Branch A) plus exact
finite models:

```
S6=720 phi_preserving=48 phi_moving=672 formula_2!4!=48
distinct_phi_images=15 C(6,2)=15
kerDim {6:3, 8:3, 9:4, 10:2, 11:4, 12:7, 14:6, 15:5, 16:3, 17:5, 18:11}
decreases [(9,10,4,2), (12,14,7,6), (14,15,6,5), (15,16,5,3)] n_decreases=4
diff1 [0, 1, -2, 2, 3, -1, -1, -2, 2, 6]
points=11 degree<=10 interpolant_always_exists=1
dims_identical_AB True gapA_t12 0 gapB_t12 2 C19_gap 1
M1 dims n=6,12,18,19: [6, 12, 18, 19]
M19 dims n=12,18,19,20: [0, 0, 121645100408832000, 2432902008176640000]
F2S2 (1+g)^2 coeffs: (0, 0) 1+g nonzero, nilpotent, not semisimple
kerDim=6 possible_(span,gap)=[(0,6),(1,5),(2,4),(3,3),(4,2),(5,1),(6,0)] actual_gap=1
kerDim=7 possible_(span,gap)=[(0,7),(1,6),(2,5),(3,4),(4,3),(5,2),(6,1),(7,0)] actual_gap=2
RESULT exact EXIT:0
```

(`M(d)` = free FI-module generated in degree `d`,
`dim M(d)_n = #{injections [d]→[n]} = n!/(n−d)!` for `n≥d`, else 0.
Worlds A/B share the identical kerDim sequence; A has gap 0 at
t12, B has the actual gap 2 — likewise C19 kerDim 6 is compatible
with every `(span,gap)` split above, actual `(5,1)`.)

## Why it dies

1. **There is no FI-module in hand — the input structure does not
   exist.** FI requires, for every injection, a map `V_n → V_m`,
   and in particular a full `S_n`-action permuting labels. The
   slices are different curves `C_t`, different fields, different
   prime sets `S_t`; no injection-induced maps `V_t → V_{t'}` are
   defined anywhere in the current data, and the coordinates are
   labelled by specific primes/places, not symmetric labels.
   Exact check: of the 720 permutations of the 6 C19 coordinates,
   only 48 preserve `φ=c5+c6`; 672 move it (15 distinct images).
   So the predicate that defines the missing coset is not
   `S_6`-invariant, and there is no label-permutation action for
   stability to act on. Building an FI structure would itself be
   the new theorem; stability cannot be *applied* to get it.
2. **Stability is eventual; C19/t12 are fixed finite slices.**
   `M(19)` is a finitely generated FI-module that is exactly 0
   through `n=18` and nonzero at `n=19` (dims above): the stable
   range of a finitely generated FI-module can exceed every H2
   slice. Without an explicit generation-degree / stable-range
   bound `≤ 12` (resp. `≤ 19`) — which nobody has, and which
   would need the missing structure from point 1 — "eventually
   polynomial/stable" says nothing at the slices that are open.
   On the finite range in hand the dimension test is vacuous:
   11 points always fit a degree-≤10 polynomial.
3. **Dimension/stability data is blind to the gap.** Worlds A/B
   above have identical kerDim sequences — hence identical
   dimension polynomials, identical eventual behaviour — but
   different gaps. `kerDim = span + gap` does not determine the
   split (all splits listed above are a priori compatible), and
   the screen-good predicate inside the `φ=1` coset is not a
   function of `dim V_t`. Any argument deciding A vs B must input
   the screen and search the coset: the existing sieve.
4. **The observed sequence is not in an injective/stable regime,
   and the screen direction is wrong.** kerDim decreases 4 times
   (9→10, 12→14, 14→15, 15→16), so no system of injective
   transition maps `V_t → V_{t+1}` fits the slices as ordered —
   at best stability has not begun, which is point 2. Indexing
   instead by number of prime screens at fixed `t` goes the wrong
   way: adding a screen imposes another condition, `V_{n+1} ⊆ V_n`
   (inverse system / intersection), not the covariant
   injection-pushforward FI requires; and `S` is finite, so there
   is no `n→∞` at a fixed slice anyway.
5. **Char 2 breaks the quoted form, and the output type is wrong
   regardless.** The Specht-multiplicity formulation of
   representation stability is characteristic 0; over `F2`,
   `F2[S_2]` is not semisimple (`1+g ≠ 0` but `(1+g)² = 0`,
   exact above), so multiplicities do not even parse for the
   Selmer `F2`-spaces. What survives over `F2` (Nagpal
   Noetherianity) is an abstract finite-generation statement —
   not a divisor, not a span certificate, no Lean-checkable
   artefact; pays 0 toward span, saturation, cond2, Coleman, or
   δ_class.

Do not retry with FI♯/VIC/OI-modules or twisted commutative
algebras (same eventual conclusion, same missing input structure,
points 1–2), FI-Gröbner bases (algorithm on an FI-module one does
not have), stability in the number of screens (wrong variance,
finite `S`, point 4), or "dimension polynomiality" as a
cross-slice extrapolation (vacuous on 11 points and gap-blind,
points 2–3; that is moonshot99's territory anyway).

Salvage: none for H2.

`RESULT swarm133_moonshot221 theory=representation_stability_FI_modules novel=1 phi_preserving=48/720 kerDim_decreases=4 M19_zero_through_18=1 dims_gap_blind=1 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + distinctness grep clean (0 hits incl. B1–B50
  territory); neighbours checked by title/mechanism, not just
  keywords — 99 is cross-slice curve-fitting, which is exactly
  the degenerate form this kill also closes, so it is named in
  both the distinctness and do-not-retry sections.
- Honest caveat recorded in-body: kerDim decreases do not
  disprove eventual stability (nothing finite can); the kill
  rests on missing FI input structure + eventual-vs-fixed-slice
  (`M(19)`) + gap-blindness, not on the decreases alone.
- Only this file written; no Lean/GHA/git/CAS beyond the inline
  exact enumeration. HEAD at check time `3204691`.
