# swarm127 moonshot209 (swarm117 series) — Szemerédi–Trotter incidence bound / Guth polynomial partitioning for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤208) plus `drafts/theories{,2}/*.md`
(B1–B50 territory) for
`szemerédi.trotter|szemeredi.trotter|incidence bound|polynomial partitioning|guth`:
the only hits are incidental neighbour mentions — moonshot3 lists
`Guth–Katz` among distinct-distance neighbours of the determinant
method, moonshot50 is Bourgain–Demeter–Guth decoupling. Neither is
this mechanism. Closest neighbours, different mechanisms: moonshot116
(Szemerédi regularity/graphons — same namesake, no incidence bound),
moonshot193 (Dvir finite-field Kakeya polynomial method),
moonshot185 (Alon Combinatorial Nullstellenssatz). This lane is the
Szemerédi–Trotter bound `I(P,L) ≪ |P|^{2/3}|L|^{2/3}+|P|+|L|` and
Guth's polynomial-partitioning proof/recursion.

## The idea

Embed candidate Mumford coefficient tuples as points `P ⊂ R^n`,
encode each prime screen as a line/curve, and hope: (i) a
screen-good tuple is a *rich point* incident to many screen-lines,
so incidence theory locates one in the missing coset `φ=1`; or
(ii) polynomial partitioning recursively cuts the box into
equidistributed cells, and a cell/line rich in incidences must
contain the missing generator, giving a divide-and-conquer producer
or certificate.

## Cheap test (run, exact enumeration, `/tmp/m209.py`, EXIT:0)

C19-shaped model: ambient `F2^6` embedded in `R^6`, `φ=c5+c6`,
known hyperplane `φ=0` (32 points), missing coset `φ=1` (32).
Project to the `(c5,c6)` plane with the 6 natural lines
`x=0, x=1, y=0, y=1, x=y, x+y=1`; partition with the degree-2
`Q=(x1−1/2)(x2−1/2)` (sign cells).

```
proj P=4 L=6 incidences I=12 ST_shape=18.3203 I<=shape:True
 per-point incidences {(0,0):3,(0,1):3,(1,0):3,(1,1):3}
 phi {(0,0):0,(0,1):1,(1,0):1,(1,1):0}
known-only Pk=[(0,0),(1,1)] Ik=6 missing_points_in_Pk=0
known   |P|=32 cells 4 x (8 points, 0 phi1)   max_cell=8=|P|/4
ambient |P|=64 cells 4 x (16 points, 8 phi1)  max_cell=16=|P|/4
G0 phi1 good 0  G1 phi1 good 1  same ambient/lines/partition inputs: True
over F2 x^2+x values on {0,1}: [(0,0),(1,0)]
real phi-indicator x5+x6-2x5x6 matches phi on all 64: True
```

## Why it dies

1. **Szemerédi–Trotter is an upper bound; it cannot force a point
   to exist.** The known-only configuration satisfies it with
   `I=6` and zero missing points. Forcing a rich `φ=1` point would
   need a *lower* bound on incidences of screen-good points — and
   that input is exactly what is missing: if `P` = screen-good
   tuples, supplying `P` is the original search; if `P` = ambient
   grid, a rich point is merely ambient. In the model all four
   corners are equally rich (3 incidences each, `φ=0` and `φ=1`
   alike), so richness does not even correlate with the coset.
   Encoding a prime screen as a line is the other gap: goodness
   (`u ∣ f−v²`, mod-`p` screens, saturation) is an arithmetic
   predicate on coefficients, not collinearity; a curve family
   whose incidences *are* goodness must be built from the
   predicate itself, at which point incidence bounds only recount it.
2. **Partitioning subdivides a supplied set; it creates no points
   and tests no predicate.** On known points: 4 cells × 8, `φ=1`
   count 0 in every cell — perfect equidistribution, no missing
   generator. On the ambient grid: 4 cells × 16, half `φ=1` per
   cell — but those points were in the grid before partitioning,
   and which (if any) is screen-good is untouched. Recursion to
   smaller cells is just re-bucketing the same leaves: a
   divide-and-conquer *search order*, with the leaf test still the
   original Mumford/screen computation and no pruning theorem
   (the guarantee bounds points per cell, never goodness per cell).
3. **Indistinguishability.** `G0`=known-only goodness and
   `G1`=known plus one missing good point give identical ambient
   points, lines, incidences, and partition cells, while differing
   in exactly the fact to be produced. Any output computed from
   incidence/partition data alone is the same in both worlds.
4. **Wrong category for `φ`.** Partitioning is real sign-cell
   geometry; the Selmer functional lives over `F2`, where e.g.
   `x²+x` vanishes on all of `{0,1}` and signs do not exist. A real
   `φ`-indicator does exist (`c5+c6−2c5c6`, exact on all 64 points)
   but it merely restates `φ` — it encodes nothing about screens,
   so separating by it is separating by the known linear functional.

Pays 0 toward span, saturation, cond2, Coleman, or δ_class. No
named divisor, no Lean-checkable certificate.

Do not retry with higher-degree partitioning / ham-sandwich
recursion (same supplied-set subdivision), finite-field incidence
bounds (Bourgain–Katz–Tao; still upper bounds on supplied sets),
Elekes–Sharir / Guth–Katz distinct-distance transfer (counts
distances among supplied points, horn 1), or rich-line/rich-cell
ranking as a search heuristic (ranks by a quantity shown above to
be coset-blind; ranking lanes already killed).

Salvage: none for H2.

`RESULT swarm127_moonshot209 theory=szemeredi_trotter_polynomial_partitioning novel=1 rich_point_phi_blind=1 known_only_satisfies_ST=1 partition_creates_points=0 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first worked; distinctness grep needed both accented
  `szemerédi` and ASCII `szemeredi`, and the two `guth` hits had to
  be read in context (neighbour mention / decoupling namesake)
  rather than counted as collisions or ignored.
- The projection to `(c5,c6)` is the honest minimal model: it is
  where `φ` lives, and richness being exactly equal (3,3,3,3)
  across cosets is the kill, not an artefact of a bigger box.
- Tempting salvage — "partitioning as search pruning" — was
  rejected explicitly: equidistribution bounds points per cell,
  not good points per cell, so no cell can be discarded.
