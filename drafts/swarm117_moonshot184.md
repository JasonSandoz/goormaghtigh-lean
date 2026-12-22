# swarm119 moonshot184 (swarm117 series) — Hahn–Banach / Mazur separating-hyperplane dual certificate for the missing generator

Status: **KILLED (cheap, exact; convex hulls literally intersect).** No Lean/GHA/git.

## Setting

Gap-1 slices t17 (span 4/5), t18 (10/11), C19 (5/6), t12 (6/7): known orbit
divisors span a hyperplane `H` of the `F_2`-Selmer kernel `V` (`dim V = kerDim`);
one more independent generator — a point of the nontrivial coset, realised as
an actual Mumford/orbit divisor — plus saturation/Coleman fusion is owed.
H2 remains OPEN (~84% unconditional / ~58% LTS, judgement); this lane moves
neither number.

## The moonshot

Embed `V = F_2^d` in `R^d` (0/1 coordinates), view known span `H` and missing
coset `c+H` as two sets, and invoke Hahn–Banach/Mazur separation: a real linear
functional `w` and threshold `t` with `w·H < t < w·(c+H)` would be a *dual
certificate* naming the missing direction; optimising/extremising `w` (or its
supporting hyperplane touching a candidate Mumford box) was to read off the
missing generator, or at least a new screen that only the missing coset passes.

Distinctness: `grep -ril 'Hahn.Banach|Mazur|separating.hyperplane'` over
`drafts/swarm117_moonshot*.md` = 0 hits before this file (only hit now is
184 itself); no Hahn–Banach entry in B1–B50.
Nearest neighbours are not this: moonshot28 Boolean Fourier/Walsh (characters
over `F_2`, i.e. the annihilator itself), 70 no-regret/Nash (minimax, not
separation of the cosets), 165 positroid total positivity. Separation as a
*producer* is new here — and dead on arrival, below.

## Cheap test (run, pure python, ~1.5 s)

Any nonzero `phi : F_2^d -> F_2` is, on its support coordinates, parity; so
wlog `H` = even-weight 0/1 vectors, `c+H` = odd-weight ones.

1. **Convex hulls intersect — Mazur's hypothesis fails.** The centroid of
   *each* coset is `(1/2, …, 1/2)` (every coordinate is 1 in exactly half of
   each coset, `d >= 2`). Hence `conv(H) ∩ conv(c+H) ∋ (1/2,…,1/2)`: the two
   sets are not separable by any real hyperplane, strictly or weakly, in this
   or any coordinate-permuted/sign-flipped 0/1 embedding.
2. **Elementary form:** `0, e_i+e_j ∈ H`, `e_i ∈ c+H`. If `w·H < t < w·(c+H)`
   then `0 = w·0 < t`, `w_i > t > 0`, but `w_i + w_j = w·(e_i+e_j) < t`,
   contradicting `w_i + w_j > 2t > t`. Reverse orientation symmetric.
   Exhaustive check agrees: integer `w ∈ [-2,2]^d \ {0}` separating parity
   cosets: `d=2: 0/24, d=3: 0/124, d=4: 0/624, d=5: 0/3124, d=6: 0/15624`.
3. **The dual object is already known and is not a generator.** Over `F_2`
   the annihilator of a hyperplane is `{0, phi}` — `phi` is *defined* by
   gap-1, so Hahn–Banach extension of the zero functional on `H` recovers
   exactly the data already in hand, no more. It names no point of the coset:
   coset sizes are t17 `2^4=16`, C19 `2^5=32`, t12 `2^6=64`, t18 `2^10=1024`,
   and picking/realising one as a divisor with saturation + Coleman fusion
   is precisely the original owed work. A nonlinear feature lift
   `x ↦ F(x)` that *does* separate must encode `phi` (e.g. `(-1)^{phi(x)}`),
   i.e. it assumes the answer and still outputs a sign, not a divisor.

## Verdict: KILLED

Separation is impossible where it would be new (real hulls share the centroid;
parity is the canonical non-linearly-separable function) and tautological
where it is possible (the `F_2` annihilator `phi` is gap-1 restated). No dual
certificate, screen, divisor, saturation, or Lean-consumable artefact results.
Do not revisit unless a genuinely convex, arithmetic (not 0/1-embedded) pair of
disjoint sets attached to the slices is exhibited — none is known; the cosets
are affine `F_2`-objects and any faithful real picture inherits the centroid
collision.

## Friction footer

- Friction: 182/183 not yet on disk when checked (178 moonshot files, max
  present 181) — siblings presumably in flight; distinctness checked against
  titles/grep of files present plus B1–B50 summary in STATUS/memory. Smallest
  fix: none needed; title-grep is fast and the zero-hit grep is recorded above
  so a later lane can re-check in one command.
- No Lean/GHA/git/CAS used; caps untouched.
