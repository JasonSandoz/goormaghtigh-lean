# swarm119 moonshot148 (swarm117 series) — Ramsey / Hales–Jewett / van der Waerden monochromatic-line forcing of the missing generator

Status: **KILLED** (cheap, structural; no Lean/GHA/git used).
Distinctness: no Ramsey/Hales–Jewett/van der Waerden title among
swarm117 moonshots 1–147 (title scan 2026-12-21; 143–147 in flight/absent
at scan time, none with this mechanism in the titles present) and not a
B1–B50 theory (those are Selmer/Chabauty/Baker/Zsigmondy-type routes).
Nearest neighbours, different mechanism: moonshot31 LLL/Moser–Tardos
(avoidance, not monochromatic structure), 69 Borsuk–Ulam (topological
forcing), 74 matroid basis exchange, 89 hypergraph containers,
116 Szemerédi regularity (density structure of screen graph, not
colouring-forced configurations in the candidate cube).

## 1. The pitch

Gap-1 slices (known orbit-divisor span one short of the Selmer kernel:
t17 4/5, t18 10/11, C19 5/6, t12 6/7) need one more generator realising
the last Selmer class. Discretise candidates as a cube `{0,1}^n`
(orbit-divisor combinations, or Mumford coefficient bits), colour each
candidate by an invariant, and invoke Ramsey theory: Hales–Jewett
guarantees a monochromatic combinatorial line `{a, a+d}` (wildcard set
= supp d) in a large enough cube for any finite colouring; van der
Waerden likewise forces a monochromatic arithmetic progression
`a, a+d, a+2d, …` in a long enough coefficient range. Hope: the forced
configuration's difference `d` is a new kernel vector / generator that
search has missed, obtained by pure forcing instead of enumeration.

## 2. Cheap kill — both colourings fail, for opposite reasons

### 2a. Colour by Selmer syndrome `c(x) = Lx ∈ F2^k`: forcing = linear algebra already done

Monochromatic means `L(a+d) = La`, i.e. `d ∈ ker L`. So a monochromatic
line is exactly a kernel vector, no more: every nonzero `v ∈ ker L`
already *is* one (take `a = 0`, wildcard = supp v), and every
monochromatic line's difference lies in `ker L`. But `ker L` is not
the missing object — its dimension is already computed on every slice
(that is what "gap 1" is measured against). The missing object is a
divisor/point *realising* the last class (saturation/Coleman fusion),
which no statement about `d ∈ ker L` supplies. Ramsey forcing here
re-derives, at tower-type cost, what Gaussian elimination already gave.

Toy check (pure Python, seed 148, `n=10, k=6`, random `L`):

```
colour_classes=64 ker_size=16
monochromatic_lines=686 distinct_differences=15 ker_nonzero=15 diffs_subset_ker=True
random_pair_same_colour=7680/523776=0.0147  2^-k=0.0156
```

Distinct monochromatic differences = exactly the 15 nonzero kernel
vectors; same-colour pair rate = `2^-k`, i.e. plain pigeonhole. No
configuration beyond the kernel appears, as the algebra predicts.

Scale makes it worse, not better: syndrome colour count is `2^k`
(k = syndrome bits; already `2^20 ≈ 1.0e6` colours at k=20,
`2^30 ≈ 1.1e9` at k=30), and Hales–Jewett numbers grow tower-fast in
the colour count, while the actual Mumford/orbit boxes are finite and
far smaller. The forcing threshold is unreachable *and* the forced
object is already known.

### 2b. Colour by a finer invariant (Coleman-log bucket, bad-root pattern): no homomorphism, no conclusion

To get something beyond `ker L` one must colour by a finer,
non-linear invariant `c(x)` (discretised Coleman log, screen/bad-root
signature). Then monochromatic `c(a) = c(a+d)` implies nothing about
`d`: there is no group homomorphism, so `d` need not lie in any kernel,
need not correspond to a divisor relation, and the pair `(a, a+d)`
need not combine into a point on `C_t`/`J_t`. Ramsey theory forces
*pattern*, not *algebra*; the bridge "monochromatic ⇒ generator" is
exactly the missing theorem, and it is false for arbitrary colourings
(constant colouring: every line monochromatic, `d` arbitrary). Any
colouring for which the bridge holds must factor through a homomorphism
— which is case 2a again.

Van der Waerden variant dies the same way: monochromatic AP with
syndrome colouring gives `Ld = 0` (known kernel); with finer colouring
gives an AP in coefficient space with no divisor meaning. (AP/recurrence
forcing per se is also moonshot81 Furstenberg–Sárközy territory.)

### 2c. Box-shape mismatch (secondary)

Hales–Jewett needs a full cube `{0,1}^n` / alphabet power; the Mumford
box is a coefficient-bounded, non-cube set, and `a, a+d` both admissible
is an extra restriction that can exclude the very `v` one wants. Even a
hypothetical forcing theorem would first need a cube embedding
preserving admissibility and the invariant — unpriced and likely false
at the boundary.

## 3. Verdict

**KILLED.** Ramsey/HJ/vdW forcing either (syndrome colouring) returns
exactly the already-computed Selmer kernel at astronomically worse
cost, or (finer colouring) returns a pattern with no algebraic
consequence. It produces no realising divisor, pays nothing toward
saturation, δ_class, or cond2, and offers no Lean-checkable
certificate. Do not revisit unless someone exhibits a colouring with a
proved "monochromatic line ⇒ new generator" bridge that does not
factor through the syndrome map — that bridge, not Ramsey theory,
would be the actual result.

## Friction footer

- Friction: moonshot143–147 titles not all on disk at scan time (146 is
  a TBD stub), so distinctness vs 143–147 rests on titles present plus
  mechanism, not full text. Smallest fix: title-first stub (already the
  rule) makes the scan reliable — 146's stub should carry its intended
  mechanism in the title, not "TBD".
- No Lean/GHA/git used, per brief. Toy Python enumeration only
  (seed 148, reproduced inline above).
