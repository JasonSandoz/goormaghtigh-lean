# swarm130 moonshot216 (swarm117 series) — Frostman lemma / Hausdorff dimension–energy + Marstrand projection / Falconer distance set for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (1–214 on disk; 215 not yet on disk
at check time, 214 = HMM/Viterbi–Baum–Welch) plus
`drafts/theories/`, `drafts/theories2/` (B1–B50 territory) for
`frostman|marstrand|falconer` = 0 hits; `potential theory`,
`energy integral`, `harmonic measure`, `distance set` also 0.
Only `hausdorff` hit is moonshot36 (TDA barcode stability,
Hausdorff distance between point clouds — no dimension/energy
lower bound); `capacity` hits are Hopfield/graph/channel capacity,
not potential-theoretic capacity. Nearest neighbours, different
mechanisms: moonshot36 (persistent homology), 200
(Brunn–Minkowski sumset growth), 204 (Helly/Radon/Carathéodory),
209 (Szemerédi–Trotter incidence) — none is geometric measure
theory: Frostman's lemma (a Borel set `E⊂R^n` has
`dim_H E ≥ s` iff it carries a nonzero finite measure `μ` with
`μ(B(x,r)) ≤ r^s`, equivalently finite `s`-energy
`I_s(μ)=∬|x−y|^{−s}dμdμ`), Marstrand's projection theorem
(`dim_H proj_θ E = min{1, dim_H E}` for a.e. `θ`), or Falconer's
distance-set theorem (`dim_H E > (n+1)/2 ⇒` distance set has
positive Lebesgue measure).

## The idea

Embed the Mumford coefficient box / known orbit divisors as a
point set `E ⊂ R^d`. Put a Frostman measure on the known
divisors, prove `dim_H E` is large, then use Marstrand (a.e.
projection onto the `φ=c5+c6` direction is full-dimensional,
hence hits the `φ=1` side) or Falconer (distance set has
positive measure, hence contains a displacement landing in the
missing coset) to force a screen-good `φ=1` generator at C19
(same shape t12), without sieving the coset.

## Cheap test (run, exact, `/tmp/m216.py`, EXIT:0)

C19-shaped model `X=F2^6` embedded as `{0,1}^6 ⊂ R^6`,
`φ=c5+c6`, known span `S=ker φ`, `|S|=32`, `φ=1` coset 32
points, uniform measure `μ` on `S`:

```
|X|=64 |ker phi|=32 |phi=1 coset|=32
atom_mass 1/32
s=1/2 r_min=0.000977   (Frostman needs r >= atom^(1/s) at atoms)
s=1   r_min=0.031250
s=2   r_min=0.176777
s=5   r_min=0.500000
s=6   r_min=0.561231
cover_sum s=1: eps=1e-3 -> 0.064, eps=1e-6 -> 6.4e-05  -> 0
s=0 bound mu(B)<=1 trivial, dim_lower_bound=0
dim_H(S)=0 dim_H(S union {x*})=0 identical_in_A_B=True
squared_distance_set_size 7 values [0,1,2,3,4,5,6] Lebesgue_measure=0
proj_R^1 size=2, proj_R^2 size=4, proj_R^5 size=32, Lebesgue_measure=0
continuum_segment_interior_in_F2^6=0_of_uncountably_many
```

## Why it dies (finite set ⇒ dimension 0, exact in the model)

1. **The known set is finite, so `dim_H = 0` and Frostman gives
   nothing.** Any finite `E` is covered by `|E|` balls of radius
   `ε`, cover sum `|E|(2ε)^s → 0` for every `s>0` (checked
   `s=1/2,1,2`). Dually, any measure on `S` has atoms; at an atom
   of mass `1/32`, Frostman's `μ(B(x,r)) ≤ r^s` forces
   `r ≥ (1/32)^{1/s}` (table above), so it fails for all
   sufficiently small `r`, for every `s>0`. The `s`-energy is
   likewise `+∞` from the diagonal atom term. Only `s=0`
   survives, i.e. `μ(B)≤1`, `dim_H ≥ 0` — vacuous, and far below
   Falconer's `(n+1)/2` threshold and below the `>0` needed for
   Marstrand to say anything beyond "projection of a finite set
   is finite" (sizes 2/4/32 above, Lebesgue measure 0; distance
   set is the 7 values `{0,…,6}`, measure 0).
2. **World A/B invariance.** `S` (world B, no missing generator)
   and `S∪{x*}` (world A, one exists) are both finite,
   `dim_H=0`, same Frostman/energy/projection/distance
   conclusions. Dimension is a continuum asymptotic invariant;
   adding or removing the single point that is the whole question
   cannot change it. Any argument from known-side dimension data
   is therefore identical in both worlds and cannot force `x*`.
3. **Continuum relaxation leaves the category.** Thickening `S`
   to a positive-dimension set (e.g. the segment in the `c5`
   direction from a `φ=0` point to a `φ=1` point, `dim_H=1`,
   projection onto `φ` full) fills in uncountably many interior
   points, none of which lies in `F2^6`, is a Mumford divisor,
   or has a defined prime screen. Marstrand/Falconer conclusions
   about that thickening concern those non-arithmetic points;
   intersecting back with the finite candidate box returns to
   point 1. There is no scale at which the box is both
   positive-dimensional and still the candidate set.
4. **Wrong output type regardless.** A dimension lower bound /
   positive-measure distance set is not a divisor, not a span
   certificate, and pays 0 toward span, saturation, cond2,
   Coleman, or δ_class; no Lean-checkable artefact.

Do not retry with Assouad/box-counting dimension (finite sets
still have dimension 0; box dimension of the `ε`-thickening
measures the thickening, point 3), multifractal spectra /
`L^q`-dimensions (same atoms, same invariance), Riesz capacity
of the thickened set (capacity of a continuum surrogate, not of
the candidate set), or Marstrand-type projection onto other
functionals (projection of a finite set is finite for *every*
direction, not just a.e.).

Salvage: none for H2.

`RESULT swarm130_moonshot216 theory=frostman_hausdorff_marstrand_falconer novel=1 dim_H_known=0 atom_mass=1/32 frostman_s_positive=0 distance_set_size=7 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep distinctness was clean (0 hits for
  frostman/marstrand/falconer incl. B1–B50 territory; 215 not
  yet on disk, so recheck against 215's title at integration).
- First candidates (decoupling, Pila–Wilkie/o-minimal,
  ham-sandwich/Tucker) were already taken (moonshots 50, B47,
  69) — grep before drafting saved three collisions; note
  `ham sandwich` with a space misses moonshot69's
  `ham.sandwich` grep pattern, so check neighbour titles, not
  just keyword counts.
- The kill is structural (finite ⇒ dim 0, world A/B invariant),
  so no parameter tuning was wasted; exact atom-mass table
  makes the Frostman failure quantitative at every `s>0`.
