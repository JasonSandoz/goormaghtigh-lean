# swarm121 moonshot196 (swarm117 series) — Dvoretzky–Milman / John-ellipsoid isotropic position + almost-Euclidean sections of the Mumford box for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

Distinctness: title grep over `drafts/*moonshot*.md` (≤195) gives 0 hits for
Dvoretzky, John ellipsoid, Lewis weights, isotropic position; not in B1–B50
as recorded. Closest neighbours, all different mechanisms: moonshot43
(lattice sieving/CVP — discrete lattice reduction, not convex-body
sections), moonshot135 (Banaszczyk discrepancy balancing), moonshot155
(Gaussian comparison/generic chaining — suprema of processes, no section
theorem), moonshot40 (entropic optimal transport).

## The idea

Live gaps are C19 span 5/6 (gap 1) and t12 span 5/7 (gap 2): one/two more
independent orbit-divisor generators, in specific missing cosets of the
Selmer kernel, inside a Mumford coefficient box `[-B,B]^g` (g ≤ 11 in the
slices at issue) cut by prime screens. Convex geometry offers:

1. **John ellipsoid / isotropic position**: put the (weighted) box in
   isotropic position so height is Euclidean, then concentration of
   measure says most of the mass lies in a thin spherical shell — search
   the shell, skip the interior/exterior waste.
2. **Dvoretzky–Milman**: every g-dimensional normed space has a
   k-dimensional almost-Euclidean section, `k ≳ c·log g`; restrict to
   such a section where the bad-root energy is near-isotropic and a
   spherical-code / net argument forces a survivor in the missing coset.
3. **Lewis weights** to reweight coordinates/primes to isotropic measure,
   evening out screen influence.

## Cheap test (run, exact)

```
g=6   d_BM(l_inf,l_2)=sqrt(g)=2.449  vol(cube)/vol(John ball)=12.38    log2(g)=2.58
g=8   d_BM(l_inf,l_2)=sqrt(g)=2.828  vol(cube)/vol(John ball)=63.07    log2(g)=3.00
g=11  d_BM(l_inf,l_2)=sqrt(g)=3.317  vol(cube)/vol(John ball)=1086.99  log2(g)=3.46
g=6 B=3: box=117649, rational hyperplane section sum x_i=0: 9331 (frac 0.0793)
g=8 B=2: box=390625, rational hyperplane section sum x_i=0: 38165 (frac 0.0977)
irrational section x1+sqrt2 x2+sqrt3 x3=0: integer points = {0} exactly
  (1, sqrt2, sqrt3 linearly independent over Q)
```

## Why it dies (structural)

1. **Dimension is far too small, and the cube is the extremal bad case.**
   Dvoretzky only promises `k ≳ c·log g`; for `g ≤ 11` that is `k ≈ 2–3`
   before constants, and `ℓ∞^g` — exactly our box — is the standard
   example showing `k = O(log g)` is best possible. There is no
   high-dimensional concentration regime to harvest; the `(1+ε)` in
   "almost-Euclidean" and the Milman constants swallow g=11 whole.
2. **Isotropic position of a box is no position at all.** The John
   ellipsoid of the symmetric cube is the Euclidean ball and isotropic
   position is the identity up to scale; for a weighted box it is a
   diagonal rescaling — i.e. re-choosing the side lengths `B_i`, a free
   parameter the box search already tunes. Worse, swapping box for its
   John ball *discards* a factor 12–1087 (table above) of candidate
   volume: the volume ratio is a loss already implicit in sieve counts,
   not a surplus to spend. Shell concentration likewise only restates
   that most lattice points have height `≈ B√(g/3)`, which the existing
   enumeration already knows.
3. **Sections destroy the arithmetic they were meant to serve.** A
   generic real k-plane through the origin contains no nonzero integer
   point at all (irrational-coefficient example above). The only usable
   sections are rational, and a rational section is just imposing linear
   equations on the coordinates — mod p, an `F_p`-linear condition, i.e.
   one more screen. It retains the CRT-predicted fraction (0.079/0.098
   in the toy, matching the Gaussian heuristic to 2–3 digits), so it
   multiplies survivor density by exactly the sieve factor and creates
   no surplus survivor. Lewis-weight reweighting is the same story:
   screens are hard 0/1 conditions; reweighting coordinates does not
   manufacture a point satisfying all of them.
4. **Coset-blindness.** The missing generator is not "some point in a
   convex body" but a point in a specified coset of the known span in
   the `F_2` Selmer kernel. Convexity, isotropy and Euclidean sections
   are invariant under `x → -x` and closed under convex combinations,
   neither of which preserves the quadratic Mumford condition, the
   clopen congruence screens, or the coset. The Euclidean structure sees
   only height, which is already fully used as the box bound.

No live sub-idea survives beyond diagonal box reweighting, which is
already a tuning knob of the existing producer boxes. **KILLED**; do not
revisit via Banach–Mazur/Lewis-weight variants — same four obstructions.

## Friction footer

- Friction: file was a 1-line TBD under a stale swarm119 header; title
  written first, then filled, per brief. Neighbour check was title-grep
  only (fast, as briefed) — body mentions in ≤195 not exhaustively scanned.
- Rule candidate: none new; existing "title first, then fill" worked.
