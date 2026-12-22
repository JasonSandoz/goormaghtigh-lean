# swarm119 moonshot116 (swarm117 series) — Szemerédi regularity / graphon limit of the prime-screen incidence graph for the missing generator

Status: filled. No Lean/GHA/git. Cheap test only (arithmetic below, run locally in Python).
Verdict: **KILLED** as producer and as filter. delta_paid=0, closes=0.

## Target

Hard slices have orbit-divisor span gap 1 (t17 4/5, t18 10/11, C19 5/6,
t12 6/7): one missing Selmer/Mumford generator per slice. Any moonshot must
either produce that exact vector/divisor or certify a new exact constraint
that cuts the search. Approximate structure theorems do neither unless the
approximation error is provably below the signal of a single vector.

## Novelty check

Grepped `szemer|graphon|regularity lemma|ramsey` over
`drafts/swarm117_moonshot*.md`, `theories-h2.md`, `master-theory.md`.
Only hits: moonshot81 (Furstenberg–Sárközy / polynomial Szemerédi
*recurrence* — ergodic density argument, killed on density-zero) and an
aside in moonshot7. Graphon limits / the regularity *partition* lemma as a
compression of the screen-incidence matrix is not moonshot81 and not in
B1–B50 as far as those greps show. (First candidate, tropical/Berkovich,
was already killed in theories2 t01 per moonshots112/113 friction notes —
pivoted before filling.)

## Steelman mechanism

Build bipartite graph G: left = Mumford-box candidates (N rows), right =
screen primes/conditions (P columns), edge = candidate passes/fails screen
(Legendre-type symbols give density ≈ 1/2, so G is genuinely dense — the
one point in regularity's favour). Apply Szemerédi regularity: partition
into M(ε) parts, most pairs ε-regular with near-constant density; replace
G by its block-density (graphon/stepfunction) approximation. Hope: the
missing generator is the unique row whose block-density profile is
anomalous, or the compressed profile determines the F₂ kernel of the
screen matrix at a fraction of the cost, guiding search to the gap-1 vector.

## Cheap kill test (run)

Signal size: the missing generator is **one row**. Changing/adding it moves
the cut norm / edge density by at most a fraction 1/N of all entries. For
the approximation to even *see* it need ε ≲ 1/(2N). But the regularity
lemma's part bound M(ε) is tower-type in 1/ε (and Gowers-type examples show
tower dependence is essentially necessary in general); even using a very
weak surrogate lower scale 2^(1/ε²) for illustration:

```
N=100    eps_needed<5.00e-03  log10(2^(1/eps^2))=1.204e+04  >> log10(N)=2.0
N=1000   eps_needed<5.00e-04  log10(2^(1/eps^2))=1.204e+06  >> log10(N)=3.0
N=10000  eps_needed<5.00e-05  log10(2^(1/eps^2))=1.204e+08  >> log10(N)=4.0
N=100000 eps_needed<5.00e-06  log10(2^(1/eps^2))=1.204e+10  >> log10(N)=5.0
```

At any feasible ε (say 0.1), approximation error is ~10% of entries while
the single-row signal is ≤1% for N≥100 — error/signal ≥10, growing with N.
The partition that could resolve one row has astronomically more parts than
there are rows: it is the identity partition in disguise, i.e. no compression.

## Structural kills (independent of constants)

1. **Exactness mismatch.** The gap is F₂-linear algebra: rank/kernel of a
   specific matrix over F₂. Cut-norm/graphon closeness is real-valued and
   discontinuous w.r.t. F₂ rank — flipping a single entry (cut distance
   1/(NP), invisible to any fixed ε) can change rank and kernel. A graphon
   limit therefore cannot certify span, gap, or the missing vector, even
   with unlimited computation.
2. **No producer.** Regularity outputs a partition/densities, not a divisor,
   Mumford pair (u,v), or Selmer class. Lifting a block profile back to an
   exact candidate is the original search, unreduced.
3. **Wrong scale.** The exact matrices here are already tiny (kerDim ≤ 11 on
   hard slices; screens in the hundreds). Exact Gaussian elimination over F₂
   is microseconds; there is no large dense matrix whose compression buys
   anything. Regularity is a tool for N→∞ combinatorics; we need one exact
   vector at fixed small N.

## Live residue

None for H2. Block-density profiling of screen matrices is strictly
dominated by exact F₂ linear algebra at our sizes, and by moonshot81's
already-killed density argument at large sizes. Do not dispatch.

```
RESULT swarm117_moonshot116 theory=szemeredi_regularity_graphon novel=1 signal_frac=1/N eps_needed=1/(2N) parts_scale=tower(1/eps) exact_F2_rank_preserved=0 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

## Friction footer

- Friction: first candidate (tropical/Berkovich skeleton) was already
  killed in theories2 t01, caught only by grepping prior moonshots'
  friction notes (112/113), not titles. Rule: novelty grep must include
  friction footers/full text, not just `#` titles — applied here, pivot
  cost one grep.
- Friction: none else; no Lean/GHA/git touched, caps untouched.
