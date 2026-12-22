# swarm117 lane155 moonshot92 — Wavelet / multiresolution (Haar) adaptive search for the missing generator

## Verdict: KILLED (cheap test, analytic + numeric)

## Distinctness
Grep `wavelet|haar|multiresolution` over `drafts/swarm117_moonshot*.md`,
`drafts/theories/`, `drafts/theories2/`: the only "Haar" hits are Haar
*measure* (moonshots 34/68/84, theories2 t01) — no wavelet/multiresolution
proposal. Adjacent but distinct: moonshot28 (Boolean Fourier/Walsh —
global characters, not localised multiresolution), moonshot29 (ℓ₁ sparse
recovery), moonshot33 (A*/branch-and-bound on the coefficient tree),
moonshot75 (streaming sketches/random projections). This lane is the
localised-basis / quadtree-coefficient version, tested on its own terms.

## Idea
Let `F` be the raising-hit indicator on the Mumford coefficient box
(e.g. C19 deg17 w7: box size `N = 2,110,524,416 ≈ 2^31`, per moonshot45;
raising density ~3×10⁻⁸ at t17, 0 observed at C19 in that box).
Expand `F` in an orthonormal Haar wavelet basis over the box's dyadic
partition tree. Hope: `F` is compressible (few large coefficients), so an
adaptive multiresolution search — estimate coarse-scale coefficients,
descend only into blocks with large detail coefficients — locates the
missing generator in `≪ N` oracle queries, each query being one Mumford
validity + label evaluation.

## Cheap test
Model `F` as what the data says it is: `O(1)` deltas (≤10 hits) in a box
of `N ≈ 2.11×10⁹`, density ≤ 4.7×10⁻⁹. For a single delta, the
orthonormal Haar coefficient of the block of size `B` containing it has
magnitude exactly `1/√B`, and there is exactly one nonzero coefficient
per scale — energy is spread *equally over all ~31 scales*, the opposite
of compressibility at coarse scales:

| block size B | coeff magnitude 1/√B | samples for 50% detection of the hit by random sampling in-block |
|---|---|---|
| 2 | 0.707 | — |
| 256 | 0.0625 | 177 |
| 65,536 | 0.00391 | 45,426 |
| 2²⁰ | 9.77×10⁻⁴ | 726,817 |
| 2³¹ | 2.16×10⁻⁵ | ~1.5×10⁹ |

(Computed directly; detection samples `= log(1/2)/log(1−1/B) ≈ 0.693·B`.)

Two fatal consequences:

1. **No block-sum oracle.** A Haar coefficient is a signed sum of `F` over
   a whole dyadic block. We have only pointwise queries (one candidate =
   one Mumford check). Exact coefficient = enumerating the block, so exact
   adaptive descent costs `Θ(N)` — identical to exhaustive search, with
   tree overhead. Wavelet machinery adds nothing without a fast
   block-aggregate oracle, and none exists: validity/labels do not
   aggregate over coefficient blocks by any known identity (that would
   itself be a breakthrough of Wagner/CRT type, moonshot5's territory).
2. **Sampling cannot see the signal.** Estimating a coarse coefficient by
   sampling needs `Ω(B)` samples to detect a single hit in a block of
   size `B` (table), i.e. constant fraction of the block at every scale.
   Summed over the descent path this is again `Θ(N)`-scale work, and
   worse, a miss at any scale prunes the branch containing the generator
   — so the method is not even sound as a kill certificate, unlike the
   exhaustive screens already banked. This is the same density wall that
   killed moonshots 11/45-style reordering, but sharper: multiresolution
   gains require either smoothness (neighbouring coefficients correlated —
   measured false, moonshot11) or a block oracle; a delta-like `F` is the
   worst case for Haar at coarse scales by construction.

## What would revive it
A provable fast block-sum/block-parity identity for the raising label
over dyadic coefficient blocks (then this becomes a genuine `O(log N)`-ish
descent, and equally revives quadtree search generally). No such identity
is known or hinted at in the orbit-divisor data; searching for one is
moonshot5 (Wagner assembly) restated, not a wavelet question.

## Friction
- Distinctness grep needed care: "Haar" collides with Haar measure in
  four prior files; only reading the hits separated measure from wavelet.
  Smallest fix applied: grep the mechanism-specific term (`wavelet`,
  `multiresolution`) first, treat generic names as suspect.
- No Lean/GHA/git used; box size/density reused from moonshot45 rather
  than recomputed — flagged as borrowed inputs, verdict is insensitive to
  their exact values (any density ≪1 with O(1) hits kills it).
