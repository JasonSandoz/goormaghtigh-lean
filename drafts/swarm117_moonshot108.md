# swarm119 moonshot108 — Cellular sheaf / sheaf-Laplacian consensus for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git. Placeholder was written first, then filled.
Ceilings whole: H2 OPEN, closes=0, delta_paid=0; hard slices
still span gap 1 (t17 4/5, t18 10/11, C19 5/6, t12 6/7).
This lane moves none of those numbers; it only kills a
producer idea. A killed moonshot is not progress.

## Distinctness

Grep for `cellular sheaf|sheaf laplacian|sheaf-laplacian|
hansen-ghrist|harmonic cochain|global section` over
`drafts/theories/`, `drafts/theories2/` (B1–B50),
`drafts/swarm117_moonshot*.md` (1–107), `theories-h2.md`,
`master-theory.md`: **0 hits** (this file excluded).
Nearest neighbours, and why this is not them: moonshot24
(belief/survey propagation — probabilistic message passing
on a factor graph, no stalks/restriction maps/Laplacian),
moonshot36 (persistent homology of a point cloud),
moonshot51/53 (graph-cut minimisation of a bad-root
energy), moonshot52/87 (coherent sheaf `O(D)` / divisor
class on `J_t` in the algebraic-geometry sense — the word
"sheaf" there is not a cellular sheaf on a graph and no
consensus dynamics is run), moonshot73 (Kalman
observability / sensor placement), moonshot40 (optimal
transport barycentre, "consensus" only as a gloss).
The mechanism here — Hansen–Ghrist cellular sheaf,
coboundary `δ: C⁰→C¹`, sheaf Laplacian `L = δᵀδ`,
consensus flow `x' = −Lx` converging to harmonic
cochains / global sections `H⁰ = ker δ` — is new to
the list.

## The idea (steelmanned)

Hard slices sit at span gap 1: known orbit divisors span
all but one dimension of the Selmer kernel (C19 5/6,
missing functional e.g. `c5+c6=1`), and what is owed is
one more generator — a Mumford pair `(u,v)`,
`v² ≡ f_t (mod u)`, realising the missing direction,
plus saturation/Coleman fusion. Cellular-sheaf consensus
looks tailor-made for "local data that must agree":
put a stalk at each prime / local condition / coefficient
block, restriction maps encoding compatibility on edges,
seed the cochain with known orbit divisors plus local
candidate data, and let `x' = −Lx` diffuse to a harmonic
cochain. Hope: the limit is a global section outside the
known span (the missing generator), or `H¹` detects the
obstruction in a way that names it — no Mumford-box
enumeration.

## Cheap test (run, python3, <1s, seed 108)

0. **Native setting works — the algorithm is not the
   problem.** Triangle graph, stalks `ℝ`, identity
   restrictions: `δ` rank 2, `dim H⁰ = 1`, sheaf-Laplacian
   eigenvalues `{0, 3, 3}`; consensus converges to the
   constant global sections exactly as theory says.
1. **Over `ℝ` the Laplacian can annihilate exactly the
   `F₂` direction we need.** The Selmer kernel is an
   `F₂` object; sheaf consensus is real linear algebra,
   and `ker_{F₂}` vs `ker_ℝ` of an integer matrix differ.
   Exact toy: `A = [[1,1],[1,3]]`, `det = 2`.
   `A·(1,1) = (2,4) ≡ 0 (mod 2)` — `(1,1)` is a genuine
   `F₂`-kernel vector — but `L = AᵀA` has eigenvalues
   `0.343, 11.657 > 0`, so consensus from `x₀=(1,1)`
   decays `‖x(t)‖: 1.414 → 0.384 (t=1) → 0.097 (t=5) →
   5.7e-4 (t=20) → 0`. The missing direction is precisely
   the kind of vector (2-primary, invisible over `ℝ`
   after clearing denominators) that harmonic projection
   sends to zero. Running the sheaf over `F₂` instead
   removes the inner product, the Laplacian, and the
   flow — what remains is `ker δ` over `F₂`, i.e. the
   Selmer matrix kernel already computed (kerDim known
   on every slice).
2. **Weights/tuning buy nothing.** Soft/weighted sheaf
   (`Wδ`, positive diagonal `W` = per-edge confidence)
   has `ker(Wδ) = ker δ` for any invertible `W`.
   Numeric check, toy `δ` 8×6 with 1-dim kernel, three
   random `W` with entries in `[0.1,10]`: rank 5,
   kerDim 1, every time. Tuning changes the projection,
   never the harmonic space — and the harmonic space is
   the already-known abstract kernel. Indeed the
   "success" is vacuous: projecting a random seed onto
   the toy kernel already gives `ℓ(proj) = 2.60 ≠ 0` in
   one step. An abstract kernel vector with `ℓ=1` was
   never owed; a Mumford realisation `(u,v)` is, and a
   cochain limit contains no `u`.
3. **Encoding the Mumford condition destroys the sheaf.**
   If stalks carry actual local Mumford data and
   restriction maps enforce `v² ≡ f_t (mod u)`, the
   valid set is quadratic, not a vector space, and
   consensus averaging leaves it. Exact toy with the
   same shape (`x²+y²=z²`): `(3,4,5)` and `(5,12,13)`
   are both valid, their consensus midpoint `(4,8,9)`
   has `16+64−81 = −1 ≠ 0`. There is no linear
   restriction map, no `δᵀδ`, no harmonic theory for
   the nonlinear locus; what remains is constraint
   satisfaction on a factor graph — moonshot24 / box
   search territory, already staffed and exhausted at
   C19 scale.

## Why this kills it (dilemma)

Every variant lands in one of three bins:
(a) **Linear sheaf over `ℝ`** — harmonic space is a real
kernel that can strictly miss the `F₂` Selmer direction
(test 1), and even when it doesn't, output is an abstract
coordinate vector, not a divisor/Mumford pair (test 2).
(b) **Linear sheaf over `F₂`** — no Laplacian/flow;
exactly the Selmer kernel computation already done,
gap 1 included. `H¹` in either case is rank-nullity of
the same matrix: it counts inconsistency, it does not
name a generator.
(c) **Nonlinear "sheaf" encoding Mumford validity** —
not a sheaf of vector spaces; averaging exits the locus
(test 3), and the residue is factor-graph search.
No variant produces `(u,v)`, a saturation certificate,
or a Coleman input. Do not staff.

## What would revive it

A sheaf whose global sections are *by construction*
Mumford pairs (stalks = local `(u,v)` data with a
gluing theorem producing a global `u` with
`v² ≡ f_t (mod u)` and controlled degree/height) —
that gluing theorem is the missing mathematics itself,
not Hansen–Ghrist off the shelf. Nothing in the repo
points to one.

## Friction footer

- Sibling moonshots 100/105/107 were still stubs at check
  time, so distinctness vs those numbers rests on the
  full-text grep above, not their titles. Re-grep before
  banking if a sibling later claims cellular sheaves.
- B1–B50 have no single title index; distinctness was
  checked by full-text grep over `drafts/theories{,2}/`,
  `theories-h2.md`, `master-theory.md` rather than a
  ledger — a B-lane using the idea under different
  vocabulary would be missed. Smallest fix (repeat of
  moonshot106's): moonshot ledger should carry one-line
  titles for B1–B50.
- Toy tests are mechanism-level (`F₂`-vs-`ℝ` kernel,
  weight invariance, quadratic-vs-averaging), not H2
  data; the kill rests on the dilemma (a)–(c), with the
  toys as exact finite witnesses. No Lean/GHA/git used,
  per brief.
