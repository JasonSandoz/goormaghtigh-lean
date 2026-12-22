# swarm119 moonshot162 (swarm117 series) — Stochastic block model / Kesten–Stigum community detection (non-backtracking spectral recovery) for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

Distinctness: checked titles of swarm117 moonshots 1–161 on disk (159/160
titles still pending, 161 not yet on disk at check time) and theories/
theories2 (B1–B50 line); `kesten-stigum`/`stochastic block` occur in none.
Nearest neighbours are different mechanisms: graphon/Szemerédi regularity
(116, limit objects), MSS spectral sparsification (112, preserving a
quadratic form), Cheeger/expander mixing (153, gap of a given Cayley
graph), sheaf-Laplacian consensus (108), Markov-basis MCMC (106). None
poses hidden-label recovery up to an information-theoretic threshold.

## The idea

Gap-1 slices (t12 6/7, t17 4/5, t18 10/11, C19 5/6 known orbit-divisor
span vs Selmer kerDim) need one more independent generator. Pose the
candidate cosets (e.g. t18: 2^11 = 2048 cosets) as nodes of a graph whose
edges encode shared prime-screen survival patterns, with a planted
two-community stochastic block model (SBM): "true/compatible" vs
"eliminated", within-community mean degree `a`, between `b`. Recover the
hidden partition spectrally (second eigenvector, or non-backtracking /
Bethe–Hessian in the sparse regime). Kesten–Stigum says recovery is
information-theoretically possible iff `(a-b)^2 > 2(a+b)`. Hope: even
when individual screens don't isolate the survivor, community structure
in the aggregate incidence graph points at the missing coset, hence at
where to hunt the divisor.

## Cheap test (run, seed 162, numpy, n=512, 20 reps/point)

Spectral recovery behaves exactly as Kesten–Stigum predicts — and that
is the problem:

| a | b | (a-b)²/(2(a+b)) | spectral accuracy |
|---|---|---|---|
| 16 | 4 | 3.600 | 0.953 |
| 9  | 4 | 0.962 | 0.601 |
| 6  | 4 | 0.200 | 0.528 |
| 5  | 4 | 0.056 | 0.520 |

Exact-intersection baseline on the same t18-sized problem (2048 cosets,
each independent parity screen killing ~half the false cosets):
11 screens → 0.9995 expected false survivors; 15 → 0.0625; 20 → 0.0020,
at 2048·m ≈ 2–4×10⁴ bit operations, with accuracy exactly 1.000 by
construction. Perfectly correlated (duplicated) screens show the model
mismatch in miniature: 20 screens built from 10 independent ones leave
1.999 expected false survivors, not 0.0020 — SBM independence is false
for screens sharing Frobenius/Chebotarev structure.

## Why killed (three independent reasons)

1. **No hidden labels, no noise.** SBM recovery solves inference of
   unobserved labels from random edges. Here every screen outcome is
   observed exactly and deterministically; the survivor set is a plain
   intersection / F₂-linear-algebra computation already done exactly
   and cheaply. Spectral recovery is a lossy, threshold-limited
   (≤0.953 even at 3.6× the KS threshold) approximation to a
   computation that is exact at 10⁴ bit-ops. It can only lose
   information relative to the incumbent.
2. **Wrong output type.** Even perfect community recovery returns a
   label partition of cosets. The gap-1 obstruction is *production and
   certification*: an actual orbit divisor realising the missing span
   vector, plus saturation/Coleman fusion and a Lean-checkable witness.
   A partition produces no divisor, no Mumford coordinates, no
   certificate — closes stay 0.
3. **Model assumptions false where it would matter.** KS/non-backtracking
   guarantees need (near-)independent edges given labels and a planted
   partition of comparable blocks. Prime screens are deterministic and
   correlated; the "true" block is a singleton (or empty — that is the
   point of the sieve), not a Θ(n) community, so the two-block SBM is
   misspecified exactly in the regime of interest. Degree correction /
   bipartite SBM variants fix none of 1–2.

No live sub-case: relabelling screens as a bipartite SBM, using
belief propagation at the KS threshold, or degree-corrected variants
all still approximate an exact intersection and still emit labels, not
divisors. Do not revisit unless a future slice has genuinely unobserved
noisy labels — the opposite of a certificate-driven sieve.

## Friction footer

- Friction: moonshots 159/160 on disk with placeholder titles and 161
  absent at check time, so distinctness vs 159–161 could only be
  checked against on-disk titles; grep-based distinctness over
  `drafts/` is polluted by substring hits (e.g. "runge" inside pronic
  filenames' contents), forcing per-pattern greps restricted to
  moonshot/theories files.
- Friction: dense `eigh` on 512×512 × 80 reps took ~29 s on the shared
  VM and backgrounded; a sparse eigensolver or fewer reps would have
  sufficed for a kill this structural.
- Rule candidate: moonshot lanes should claim their title in the file
  within the first minute (as briefed) so sibling distinctness checks
  see real titles, not placeholders.
