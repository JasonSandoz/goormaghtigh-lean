# swarm119 moonshot150 (swarm117 series) — Tensor-network / DMRG-MPS contraction of the Mumford prime-screen factor graph for the missing generator

**Verdict: KILLED (exact form by treewidth dichotomy; approximate form is a re-skin of
already-tested heuristic search, no certificate). No Lean/GHA/git used.**

## Target / context
Gap-1 orbit-span slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7): one missing
generator/divisor class per slice. Any candidate still needs exact verification +
saturation/Coleman fusion; a producer must either (a) certify exhaustiveness of a
Mumford box, or (b) actually emit the missing class. This moonshot promised (a)
cheaply via physics-style tensor contraction.

## The idea (steelman)
Write the Mumford-box sieve as a factor graph: variables = Mumford coordinates
(coefficients of u, v), one factor per prime screen p (reduction/root condition
mod p) plus box-bound factors. The survivor count / partition function
Z = Σ_x Π_p f_p(x) is a tensor-network contraction. Order variables linearly,
represent partial contractions as a matrix-product state (MPS) with bond dimension
χ, sweep DMRG-style truncating small singular values. If χ stayed small, one gets
exact-ish survivor counts, marginals per coordinate (guiding to the missing
generator's coordinates), and in the χ→∞ limit an exhaustiveness certificate —
all polynomial in n·W·χ² instead of W^n box enumeration.

## Why it dies: exact/approximate dichotomy
1. **Exact contraction gains nothing.** Each prime screen is a *global* factor:
   the Mumford condition u | (f − v²), and its mod-p shadow, couples every
   coefficient of u and v simultaneously. So every screen hyperedge contains all
   n variables; the primal graph is complete; treewidth = n−1. Exact contraction
   cost is Ω(W^n) — the box itself. There is no low-treewidth structure for TN
   machinery to exploit; the screens are precisely the coupling.
2. **No low-rank rescue.** MPS efficiency needs the unfolding of the screen
   tensor across a variable cut to be numerically low-rank. Global congruence /
   quadratic-residue-type conditions are generic, full-rank objects (cheap toy
   check below). Nothing in the arithmetic (no locality, no area law, no gap)
   forces singular-value decay — the "Hamiltonian" here is a product of global
   projectors, the opposite of the local gapped systems DMRG is built for.
3. **Truncated DMRG = heuristic search, already covered.** With χ capped, softened
   screens f_p → exp(−β·bad_p(x)) make this a variational sampler/optimizer over
   the same bad-root energy as moonshot44 (annealing/tempering) and moonshot42
   (QUBO/Ising). It can at best propose candidates for the existing exact verifier;
   it cannot certify span, saturation, or exhaustiveness, which is the actual
   owed step. β/χ tuning is the same energy-landscape problem in new notation.

## Cheap test run (toy, labelled as such)
Unfolding rank of a global quadratic screen factor
M_{a,b} = 1[(a²+ab+b²) mod p is a quadratic residue], a,b ∈ [0,W), p prime > W
(numpy SVD, this lane, seconds):

| W | p | rank(M) | χ for 1−10⁻⁶ mass |
|---|---|---|---|
| 16 | 101 | 16 (=W, full) | 16 |
| 32 | 257 | 32 (=W, full) | 32 |
| 64 | 521 | 64 (=W, full) | 64 |

Full rank, no truncation headroom even in 2 variables; with n coordinates the
required χ scales like the smaller side of the cut. This is evidence for the
genericity claim in (2), not a measurement on a real slice — but the burden is
reversed: a live version would need a *theorem* that real Mumford screens are
low-rank across some ordering, and no such mechanism is in sight. (If someone
wants the real-slice version: SVD one actual small-slice screen unfolding;
predicted χ ≈ full. That is a 10-minute check, not a research programme.)

## Distinctness
Not moonshot42 (QUBO ground state), 44 (annealing/tempering), 51/53 (graph cuts),
106 (Markov-basis MCMC on the fiber), 119 (cluster expansion/correlation decay),
or 137 (log-Sobolev mixing): those sample/optimise; this was exact contraction /
partition-function computation via MPS bond dimension. Distinct mechanism, same
wall: global coupling. B1–B50: no tensor-network/DMRG entry.

## Salvage / what would revive it
Only a factorisation of screens into subset factors (e.g. screens depending on
few coordinates each, giving bounded treewidth) — but that is new arithmetic
input about the sieve, not TN, and would immediately also speed up plain
variable elimination. Absent that: do not spend a slot.

## Friction footer
- Friction: filename/series mismatch in brief (swarm119 lane, swarm117 file) —
  followed the explicit filename; title records both.
- Friction: 146/147/149 titles in drafts are TBD/TODO placeholders, so
  distinctness vs those three is by title-scan only; checked keywords
  (tensor/DMRG/MPS/Wasserstein/etc.) across moonshot files — mentions are in
  distinctness sections, no prior TN moonshot.
- Rule applied: write title first, then fill; cheap toy labelled toy, not
  passed off as slice data; no Lean/GHA/git.
