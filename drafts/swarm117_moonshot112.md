# swarm119 moonshot112 (swarm117 series) — Marcus–Spielman–Srivastava interlacing families / spectral sparsification for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git; this note is the only repo write (test script
`/tmp/m112_test.py`). **A killed moonshot is not progress:** H2
OPEN (~84% unconditional / ~58% LTS, judgement), gap-1 slices
t17 4/5, t18 10/11, C19 5/6, delta_paid=0, closes=0, all
GRH/Stage-1 labels whole.

## Distinctness

Grepped `drafts/swarm117_moonshot*.md`, `drafts/theories/`,
`drafts/theories2/`, `theories-h2.md`, `master-theory.md` for
`kadison|interlacing famil|spectral sparsif|batson|spielman|
weaver conjecture|marcus.spielman`: **0 hits**. Not B1–B50 and
not swarm117 moonshots 1–111 by title on disk (100/107/109/111
were still untitled placeholders at check time; the grep above
covers their on-disk text). Nearest neighbours, distinct
mechanisms: moonshot73 (Kalman/D-optimal prime placement —
maximises `log det` of an observability Gramian, no signing or
spectrum-preservation theorem), moonshot34 (free probability
of Frobenius operators — limit spectral laws, no finite
signing/sparsifier), moonshot61 (Delsarte LP bound), moonshot6
(expander/affine sieve), moonshot43 (lattice CVP). This lane
is the finite, exact MSS theorem: given vectors with
`Σ vᵢvᵢᵀ = I`, a signing `εᵢ ∈ {±1}` exists with
`‖Σ εᵢvᵢvᵢᵀ‖ ≤ (1+√2)²` (Kadison–Singer/Weaver), and
Batson–Spielman–Srivastava sparsification: a reweighted subset
of rows preserving the whole quadratic form to `(1±ε)` over ℝ.

## The moonshot (steelmanned, three variants)

On a gap-1 slice (say C19: known orbit span `S`, dim 5 in
`F₂⁶`, missing functional `φ`, `φ = c₅+c₆` per moonshot34),
hope that spectrum-preservation manufactures the sixth
direction:

(a) **Signing:** lift the known orbit-divisor coordinate
vectors to `ℝ⁶`, apply MSS to sign them so the signed sum is
spectrally spread in all directions, reduce mod 2, and read
off a vector with `φ = 1`.

(b) **Sparsification:** take a large pool of auxiliary-prime
Selmer/Coleman evaluation rows, BSS-sparsify to a small
reweighted subset whose Gram matrix is `(1±ε)`-equivalent to
the pool's over ℝ; full rank over ℝ then (hopefully) forces
full rank / a nonzero determinant, hence the missing bit,
with far fewer primes than the current screens.

(c) **Weaver partition:** split the pool into two halves each
spectrally bounded, giving two independent well-conditioned
systems whose difference isolates `φ`.

## Cheap test (run, EXIT:0)

Exact arithmetic only: Sylvester Hadamard matrices `H₂,H₄,H₈`
(the optimally conditioned real objects, `HᵀH = nI`) and their
`F₂`-ranks; all `32 × 32` signing×subset combinations of a
basis of the C19-shaped `S = ker φ ⊂ F₂⁶`, checking `φ` of
every signed/subset sum mod 2.

```text
H2: H^T H = 2I over R: True, rank_R=2, rank_F2=1, det_abs=2 even=True
H4: H^T H = 4I over R: True, rank_R=4, rank_F2=1, det_abs=16 even=True
H8: H^T H = 8I over R: True, rank_R=8, rank_F2=1, det_abs=4096 even=True
signings x subsets=1024 reaching phi=1: 0
phi.v mod2 for all 32 vectors of S: [0]
RESULT moonshot112 hadamard_perfect_R_rankF2_collapse=1 signings_reaching_phi1=0/1024 mss_hypothesis_needs_missing_direction=1 new_arithmetic_input=0 verdict=KILLED EXIT:0
```

## Why killed (structural)

1. **Signing is the identity in the target.** The missing
   generator lives in an `F₂`-space, and `-1 ≡ +1 (mod 2)`.
   Every MSS signing of known generators reduces mod 2 to the
   unsigned sum, which lies in `S`; test: 0/1024
   signing×subset combinations reach `φ = 1`. Variants (a)
   and (c) are vacuous before any spectrum is computed —
   the theorem's entire output (the signs) is exactly the
   information `F₂` discards.

2. **The MSS hypothesis already contains the answer.**
   `Σ vᵢvᵢᵀ = I₆` requires the pool to have full component
   in every direction, in particular a vector with
   `φ ≠ 0` in the `F₂` sense that defines the gap. A pool
   drawn from known orbit divisors spans only `S`; a pool
   satisfying the hypothesis in the missing direction is a
   pool that already contains new arithmetic input equivalent
   to the missing generator. Interlacing families select
   among given vectors; they create no vector outside the
   given span, and span dimension is precisely the gap-1
   obstruction (same wall as moonshot73, reached by a
   different theorem).

3. **Optimal real conditioning is worst-case mod 2.**
   Variant (b) needs real full-rank ⇒ `F₂` full-rank (odd
   determinant). The test's Hadamard matrices are the
   extremal counterexample: `HᵀH = nI`, condition number 1,
   the best object BSS could ever return — and
   `rank_{F₂}(H) = 1` for `n = 2,4,8`, `|det|` a power of 2.
   Spectral approximation `(1±ε)` over ℝ controls eigenvalues,
   not determinant parity; nothing in MSS/BSS sees the prime
   2, which is the only prime the Selmer gap is about.
   Rounding BSS's positive real weights to `F₂` destroys the
   `(1±ε)` guarantee and collapses (b) to subset selection
   inside the existing row span — moonshot73's already-killed
   territory.

4. **No integrality/Mumford output.** Even a hypothetical
   well-conditioned real vector is not a divisor: no
   `u,v` with `v² ≡ f_t (mod u)`, no saturation, no Coleman
   label, no `delta_class` payment. The route pays none of
   the three owed currencies (generator, saturation,
   delta) even if its linear algebra worked.

## What would revive it

A genuinely 2-adic interlacing/sparsification theorem whose
conclusion is an **odd determinant** (rank over `F₂`), applied
to a pool of *new* prime rows with a proved nonzero `φ`
component. But producing such rows is the missing-generator
problem itself, so the revival condition assumes the
conclusion. Absent that, do not staff: no MSS/BSS variant
moves t17/t18/C19, Coleman, or delta.

## Friction footer
- Friction: several sibling moonshots (100/107/109/111) were
  untitled placeholders at check time, so distinctness vs
  those four rests on the keyword grep of on-disk text, not
  titles — a shared title-index file would remove this
  recurring uncertainty.
- Friction: first candidate (tropical/Berkovich) was already
  theories2 t01 N07, caught by grep before writing — the
  grep-first step in prior footers keeps paying for itself.
- No Lean/GHA/git run; caps untouched; only repo write is
  this file (placeholder written first, then filled).
