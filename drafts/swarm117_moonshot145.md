# swarm119 moonshot145 (swarm117 series) — Atiyah–Singer index / APS eta invariant / Ray–Singer analytic torsion of a prime-screen Dirac operator for the missing generator

Status: **KILLED (cheap, exact symmetry + isospectral pair, <1s compute)** — no
Lean/GHA/git used.

## Distinctness

Grepped `drafts/swarm117_moonshot*.md` (1–144): no Atiyah, eta invariant, heat
kernel, analytic torsion, or index-theory title (nearest neighbours are
moonshot98 Morse/Witten, 112 spectral sparsification, 135 Voronoi/Delaunay —
none uses index/eta/torsion). Distinct from B1–B50 as far as titles/grep show.

## Setting (what it would have to produce)

Gap-1 slices: t17 span 4/5, t18 10/11, C19 5/6, t12 6/7 in the Selmer kernel.
Owed: an actual missing generator (Mumford coordinates / orbit divisor) plus
saturation — a discrete point in a coset with ≥2^(d−1) Selmer representatives
(d = kerDim: 16, 1024, 32, 64 respectively), and far more Mumford lifts.
Idea: build a Dirac-type operator D from the prime-screen matrix / known span
(K, dim d−1, inside ambient Mumford/height space R^N, N > d) and read the
missing direction u ∈ K^⊥ off an index-theoretic invariant: Fredholm index,
APS eta invariant η(D) = Σ sign(λ)|λ|^(−s)|_{s=0}, heat trace
Tr e^(−tD²), or Ray–Singer torsion (zeta-regularised det′).

## Cheap test (run, seed 145)

For (d,N) = (5,12), (6,14), (7,16), (11,24) [t17, C19, t12, t18 kerDims]:
random orthonormal K (dim d−1), u ∈ K^⊥, screen-like symmetric
A = K diag(·) Kᵀ + 0.7 uuᵀ + 0.3·(rest of K^⊥), Dirac-type
D = [[0,A],[A,0]]. Then rotate by R fixing K pointwise and moving u to u₂
with cos(u,u₂) = 0.6216 (θ = 0.9 toward another K^⊥ direction), A₂ = RARᵀ.

```
d=5  N=12 cos(u,u2)=0.6216 eta=4.44e-16/-9.10e-15 heatdiff=3.55e-15 index=0/0 specdiff=1.11e-15 coset_reps>=16
d=6  N=14 cos(u,u2)=0.6216 eta=-3.22e-15/9.99e-16  heatdiff=0.00e+00 index=0/0 specdiff=2.22e-15 coset_reps>=32
d=7  N=16 cos(u,u2)=0.6216 eta=-5.88e-15/1.31e-14  heatdiff=1.07e-14 index=0/0 specdiff=2.22e-15 coset_reps>=64
d=11 N=24 cos(u,u2)=0.6216 eta=-1.09e-14/2.22e-15  heatdiff=7.11e-15 index=0/0 specdiff=2.22e-15 coset_reps>=1024
log-torsion diff (d=5,11): 3.6e-15, 1.2e-14
```

## Why it is killed (structural, not just numeric)

1. **Eta ≡ 0 by chirality.** Any Dirac-type D is odd for the grading
   Γ = diag(I,−I): ΓDΓ = −D, so the spectrum is symmetric λ ↔ −λ and
   η(D) = 0 identically, for every candidate u. Zero bits. (APS boundary
   eta can be nonzero only after choosing a boundary condition / breaking
   the grading — that choice is extra input data, i.e. it smuggles in the
   answer or an arbitrary convention, it does not extract u.)
2. **Index = already-known data.** ind = dim ker A − dim ker Aᵀ; for a
   screen/span operator this is the codimension count we already have
   (gap = 1). It certifies the gap exists; it does not name a generator.
   The real/mod-2 index variant yields at most one parity bit — and parity
   is already a named ingredient of the main Stoll σ + parity route.
3. **Heat trace / torsion are spectral scalars; isospectral ambiguity.**
   Tr e^(−tD²) and zeta-det′ depend only on singular values. The test pair
   (A, u) vs (RARᵀ, Ru), R fixing all known data K, has identical spectrum,
   heat trace and torsion (diffs ~1e-14, i.e. rounding) but a genuinely
   different missing direction (cos = 0.62, not ±1). Finite analogue of
   isospectral non-isometric examples: no function of the spectrum alone
   can select u among ≥16–1024 coset representatives. Output type is a
   scalar; owed output is a discrete Mumford point.
4. **The only escape is not index theory.** Extracting an eigenvector /
   smallest singular vector of the screen Gram matrix could in principle
   point at a candidate — but that is plain SVD/linear algebra on data the
   sieve already has (cf. moonshots 112/135 territory), contributes no
   saturation certificate, and gains nothing from Atiyah–Singer/APS/
   Ray–Singer packaging. Conversely, any operator whose invariants *do*
   depend on u beyond its spectrum was built using u — circular.

## Verdict

KILLED as a missing-generator producer and as a saturation certificate.
No follow-up slot recommended; do not spend Lean/GHA on it. (If eigenvector
heuristics on the screen matrix are ever wanted, brief them as SVD, not
index theory.)

## Friction footer

- Friction: none material. Title-first file written before the test, per
  brief; distinctness checked by title list + keyword grep over moonshots
  1–144 rather than reading all files. Toy ambient dims N are illustrative
  (only N > d and dim K^⊥ ≥ 2 matter); no repo data files were needed, so
  no claim about actual screen matrices is made — the kill is by symmetry/
  isospectrality and applies to any such operator.
- Rule applied: cheap exact/structural kill before any heavy machinery;
  scalar-invariant output type checked against discrete owed output first.
