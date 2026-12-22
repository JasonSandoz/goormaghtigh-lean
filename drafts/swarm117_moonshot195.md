# swarm119 moonshot195 (swarm117 series) — Pfister forms / Milnor K-theory norm-residue symbols (u-invariant, Bloch–Kato) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.
Stub verified 1-line title-only before filling. A killed moonshot is not
progress: H2 OPEN, closes=0, δ_paid unchanged, GRH labels whole.

Distinctness: grep over `drafts/*.md` for `Pfister|Milnor` hits only this
file; not among B1–B50 as recorded, not moonshots ≤194. Nearest neighbours:
moonshot113 (Smith–Minkowski–Siegel mass / genus of quadratic forms —
averaging over a genus, not symbol calculus), moonshot93 (motivic
H²_M / indecomposable K₂ regulator), and the Cassels–Tate drafts (pairing
on Sha, not norm-residue symbols). None uses Pfister isotropy, the
u-invariant, or Bloch–Kato.

## The idea

Gap slices (currently C19 known orbit span 5/6, gap 1; t12 5/7, gap 2;
t17/t18 spans full) need one more independent generator with restricted
support, or a saturation certificate. Hope: encode the missing class as
an n-fold Pfister form `⟨⟨a₁,…,aₙ⟩⟩ = ⊗ᵢ⟨1,−aᵢ⟩`, use that it is isotropic
iff the Milnor symbol `{a₁,…,aₙ}` vanishes in `K_n^M(K)/2`, Bloch–Kato
(`K_n^M(K)/2 ≅ H^n(K, μ₂^{⊗n})`) to move to Galois cohomology, and the
u-invariant / Pfister norm principle to force a representing element —
the missing generator — from purely local/symbol data.

## Cheap test (run, exact Hilbert symbols over ℚ)

```
(a,b)_p at p = ∞,2,3,7,17   (all other p: +1, unramified; prod = 1)
(2,3)   : +1 −1 −1 +1 +1     symbol {2,3} ≠ 0, ramified exactly at 2,3
(2,7)   : +1 +1 +1 +1 +1     {2,7} = 0    (7   = 3² − 2·1²)
(2,17)  : +1 +1 +1 +1 +1     {2,17} = 0   (17  = 5² − 2·2²)
(2,119) : +1 +1 +1 +1 +1     {2,119} = 0  (119 = 11² − 2·1²)
squareclasses 1, 7, 17, 119 pairwise distinct (ratios 7,17,119,833,2023 nonsquare)
support blindness: 7 vs 7·11² = 847 — same squareclass, support {7} vs {7,11}
```

So the symbol map `a ↦ {2,a}` collapses four distinct squareclasses
(indeed the whole norm group of ℚ(√2)) to 0, while detecting `{2,3}`.
One Pfister symbol cannot distinguish candidate generators; separating
them needs `{b,a}` for all `b`, i.e. the full Hilbert pairing.

## Why it dies (structural)

1. **Wrong degree / wrong output type.** The missing generator is an
   H¹-level datum — a squareclass in `K*/K*² ≅ H¹(K,μ₂)` (Kummer) —
   *plus* a representative with restricted support (orbit divisor /
   S-unit, Mumford-box height). The 1-fold Pfister form `⟨⟨a⟩⟩=⟨1,−a⟩`
   is isotropic iff `a` is a square: that is the definition of the
   search, not a tool for it. For n ≥ 2 the symbol is a cup product of
   classes one must already have chosen; Bloch–Kato is an isomorphism
   identifying symbol-vanishing with cohomology-vanishing, not an
   existence theorem. The actual global-existence obstruction for
   prescribed local H¹ classes is Poitou–Tate / class field theory,
   already in the pipeline (Selmer matrices computed, Poitou gates) —
   symbol calculus repackages those local screens, it does not add a row.
2. **Symbol data is blind to exactly what is hard.** Every Pfister /
   `K_n^M/2` invariant factors through squareclasses: it is unchanged
   under `a ↦ a·s²`, while support and height are not (7 vs 847 above;
   `s` of arbitrary height). And per the test, a fixed symbol has a
   huge kernel (a norm group), so it cannot pin the missing coset;
   using all symbols is precisely the existing Hilbert-symbol local
   conditions. There is no intermediate regime where Pfister theory
   sees more than the Selmer matrix but less than the full pairing.
3. **u-invariant is vacuous or already-known for number fields.**
   Dichotomy: if `K` is formally real, `n×⟨1⟩` is anisotropic over ℝ
   for every n, so `u(K)=∞` and the bound says nothing. If `K` has no
   real places, `u(K)=4` — but that is Hasse–Minkowski plus the p-adic
   u-invariant 4, a purely local theorem already available; it gives
   isotropy of some form, with no control of the witness's height or
   support, which is the entire Mumford-box / orbit-divisor difficulty.
4. **Norm representation is circular.** `⟨⟨a₁,…,aₙ⟩⟩` represents `x`
   iff `x` is a norm from the multiquadratic extension
   `K(√a₁,…,√aₙ)` (Pfister norm principle). Producing the missing
   generator this way means solving a norm/S-unit equation of exactly
   the type already being searched; no algorithm, height bound, or
   support restriction comes with the reformulation.

## Verdict

**KILLED** — degree mismatch (H¹ datum + restricted-support
representative vs Hⁿ symbol of already-chosen classes), exact kernel
collisions showing a symbol cannot separate candidates while the full
symbol system is just the existing local screens, u-invariant either
∞ or Hasse–Minkowski, and norm representation circular. Effect:
closes=0, δ_paid unchanged, no span/saturation/cond2 movement; do not
re-run variants (higher-fold Pfister, level/sublevel, `I^n` filtration,
Bloch–Kato at odd ℓ — same degree/blindness argument). Revival would
require an explicit Pfister form whose isotropy is equivalent to the
missing coset *with* witness extraction bounding support/height; none
is known, and finding one would be a new idea, not this one.

## Friction footer

- Friction: stub title said "swarm119 … (swarm117 series)" while the
  filename is `swarm117_moonshot195.md`; kept as-is for continuity with
  moonshots 190–194. Distinctness grep false-positives on
  Hilbert/quaternion/Brauer in unrelated drafts (moonshots 47/65/146/
  149/153) — checked manually, none is Pfister/Milnor.
- Rule applied: verified 1-line stub first, cheap exact Hilbert-symbol
  computation before prose claims, only this file touched, no
  Lean/GHA/git.
