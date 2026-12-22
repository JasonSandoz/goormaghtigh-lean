# swarm119 moonshot185 (swarm117 series) — Alon Combinatorial Nullstellenssatz coefficient extraction for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write.
**A killed moonshot is not progress:** H2 OPEN, gap-1 slices
still span s−1 (t17 4/5, t18 10/11, C19 5/6, t12 6/7 per
STATUS/memory state), delta_paid=0 there, closes=0.

## Distinctness

Grepped `drafts/swarm117_moonshot*.md`, `theories-h2.md`,
`drafts/theories2/`, `master-theory.md` for
`nullstellenssatz`: zero hits (`alon` hits are all the
substring in "alone"). Nearest neighbours are distinct
mechanisms: moonshot44 (slice rank / Croot–Lev–Pach tensor
partition rank of the indicator), moonshot104
(Chevalley–Warning / EGZ zero-sum forcing from a degree
condition), moonshot61 (Delsarte LP bound). None extracts
the top grid coefficient of an indicator polynomial as an
existence certificate for the missing span vector, and the
claim below is not in B1–B50 / swarm117 1–184.

## The moonshot

On a gap-1 slice the known orbit/Selmer span has codimension
1 in an `s`-dimensional `F2` space (`s = kerDim`: t17 s=5,
t18 s=11, C19 s=6, t12 s=7). Let `ℓ` be a linear functional
annihilating the known span; a missing generator is a vector
`v ∈ {0,1}^s` with `ℓ(v)=1` satisfying the screen/Mumford
constraints `P_i(v)=0`. Form the indicator polynomial over
`F2`

  `F(v) = ℓ(v) · ∏_i (1 + P_i(v))`,

so `F(v)=1` exactly on desired vectors. Alon's Combinatorial
Nullstellenssatz: if `deg F = Σ(|S_i|−1)` on a grid
`S_1×…×S_s` and the coefficient of `∏ x_i^{|S_i|−1}` is
nonzero, some grid point has `F ≠ 0`. Hope: compute that top
coefficient in closed form (symmetry / character sums over
the screens) and thereby *certify* the missing generator
exists — or, contrapositively, certify the coset is empty —
with no box search and no saturation input.

## Cheap test (run, EXIT:0, pure Python)

1. **Top coefficient = parity of the desired set.** Reduce
   `F` modulo `x_i²−x_i` (grid values unchanged) to multilinear
   form. Summing over the cube, `Σ_v ∏_{i∈A} v_i = 2^{s−|A|}`,
   which is `0 mod 2` unless `A` is all coordinates. Hence
   the Nullstellenssatz top coefficient over `F2` is exactly
   `#{desired v} mod 2`. Computing it by the grid sum costs
   `2^s` evaluations: t17 32, t18 2048, C19 64, t12 128 —
   i.e. precisely the box enumeration the moonshot was meant
   to replace, at sizes already trivial for the existing span
   computation.
2. **Parity cancellation kills the certificate generically.**
   Toy analogue `s=2`, `F=x_1`: desired set `{(1,0),(1,1)}`,
   count 2, top coefficient `0 mod 2` — theorem silent although
   desired vectors exist. Worse, this is the generic shape
   here: the `ℓ=1` coset alone has `2^{s−1}` vectors
   (t17 16, t18 1024, C19 32, t12 64, all even), and whenever
   the constraints are linear — as Selmer/screen constraints
   are — the desired set is an affine subspace, of cardinality
   a power of 2. The coefficient is nonzero only in the
   singleton case (dimension 0); every positive-dimensional
   solution set, the expected situation for a missing
   *generator* (its coset-mates `v + known span` also qualify
   at the linear level), is invisible to the certificate.
3. **No producer even when it fires.** The theorem is pure
   existence: a nonzero coefficient does not name `v`, so
   recovering the actual generator still requires searching
   the box — which step 1 shows is the whole cost anyway.
   Embedding into a larger grid `F_p^s` only worsens this:
   top degree `s(p−1)`, `p^s` grid points, and Fermat
   indicators `1−P_i^{p−1}` blow up constraint degrees.

## Why it dies

The Nullstellenssatz coefficient over `F2` is not a compressed
invariant of the desired set; it is its cardinality mod 2.
For affine desired sets of dimension ≥ 1 that is identically
0, so the certificate is silent exactly when a missing
generator exists in the expected form, and computing it costs
the enumeration it was supposed to avoid. Sufficient-but-not-
necessary existence, with no vector produced, buys nothing
toward span, saturation, Coleman fusion, or delta_class on
any gap-1 slice.

## Residual value

None as a producer or certificate. At most a parity sanity
check on an already-enumerated box, dominated by the existing
span computation. Do not staff further; caps and critical
path unchanged.

## Friction footer

- Friction: first candidates (Bilu–Tichy standard pairs,
  Poonen–Rains Selmer distribution) had name/mechanism
  adjacency in `drafts/theories2/` (N24, t14 average-Selmer
  barrier) despite zero hits in the moonshot series; pivoted
  to a zero-hit mechanism before writing the body. Title-first
  placeholder write was done per brief, then replaced.
- Rule check: distinctness asserted by grep above plus
  mechanism distinction from moonshots 44/61/104; cheap test
  is exact counting/parity, no Lean/GHA/git touched.
