# swarm119 moonshot128 (swarm117 series) — Physarum / Tero adaptive-network (slime-mold transport optimisation) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Target

The live gap (STATUS ~12:15 PST): one more independent orbit-divisor
generator at each hard slice — t17 span 4/5, t18 10/11, C19 5/6
(t12 6/7) — i.e. a Mumford pair (u,v), u monic of degree ≤ g with
v² ≡ f_t (mod u), whose class in the 2-Selmer kernel is F₂-independent
of the known span. Any producer must output an exact discrete object
satisfying a parity (F₂-linear) independence condition plus the exact
congruence v² ≡ f (mod u), with a checkable certificate.

## Idea

*Physarum polycephalum* builds near-optimal transport networks; the
Tero–Kobayashi–Nakagaki model captures this as conductivities D_ij on
graph edges evolving by

  Q_ij = (D_ij/L_ij)(p_i − p_j),   dD_ij/dt = |Q_ij|^γ − D_ij,

with pressures p from Kirchhoff's law (a Laplacian linear solve each
step). Moonshot: encode Mumford candidates as edges of a graph whose
source–sink paths are candidate u's, set edge lengths L from a
bad-root / parity-mismatch energy, let the adaptive dynamics
concentrate conductivity on the "best" path, and read off the missing
generator from the surviving tube. Distinct from prior lanes:
moonshot63 (DNA strand displacement — molecular, discrete), 11
(percolation cluster exploration), 2 (GA/hill-climbing), 71
(chip-firing — discrete Laplacian critical group, no conductivity
adaptation), 119 (hard-core cluster expansion), 120 (ADMM consensus
projections). Grep for physarum/slime/tero/steiner over `drafts/` +
root .md: no prior hit; title scan of moonshot1–127 + B1–B50
(theories/theories2) shows no transport-network/biological-optimisation
lane. This is not a re-skin of a killed lane: the mechanism (continuous
conductivity adaptation minimising transport cost) is new here.

## Cheap test (run, Python, exact output)

Two parallel s→t edges: edge 1 in the WRONG F₂ parity class
(already in the known span), length L₁=1.0; edge 2 the target
independent class, L₂=1.1. γ=1, unit injected current, Euler dt=0.01,
20000 steps:

```
D_final [1.0, 0.0] Q_final [1.0, 0.0]
swapped D_final [0.0, 1.0]
deg=13 B=2 candidates=6.104e+09
deg=16 B=2 candidates=7.629e+11
deg=13 B=5 candidates=3.797e+14
```

## Why it dies

1. **Objective mismatch, by construction.** The dynamics minimises a
   transport functional (roughly Σ D_ij L_ij subject to flow
   conservation); it has no term that sees F₂-independence from the
   known span. The test shows selection tracks edge length only:
   with the target 10% "longer" its conductivity decays to exactly
   0.0 and the wrong-parity edge takes all flow; swapping lengths
   flips the winner. Parity is invisible to the functional, so the
   surviving tube is generically a generator we already have (or a
   non-generator), and there is no principled length assignment that
   encodes "independent of span S" — that is a global linear-algebra
   property of the candidate's Selmer vector, not a sum of per-edge
   costs. Any L that did encode it would require evaluating the
   parity/mismatch of every candidate first, i.e. doing the search
   the moonshot was meant to avoid.
2. **Output-type / exactness mismatch.** The state is real-valued
   conductivities converging asymptotically; extracting a candidate
   needs an arbitrary threshold, and near-degenerate lengths give
   split tubes (both D_ij bounded away from 0) with no exact
   tie-break. The deliverable needs exact v² ≡ f (mod u) over ℤ and
   an F₂ rank certificate; a thresholded tube supplies neither, and
   verifying a read-off candidate is just the existing checker — the
   dynamics adds no certificate content.
3. **No compression.** The graph needs ≥1 edge/path per Mumford
   candidate: even a toy box (deg 13, coefficients in [−2,2]) is
   6.1×10⁹ candidates, deg 16 is 7.6×10¹¹ — before any real height
   bound. Each step is a Laplacian solve on that graph, so the
   encoding is strictly larger than the box enumeration it replaces.
   (No complexity claim needed: the kill is 1+2 even if the graph
   were free.)

Salvage: none. As a heuristic ranking of candidates it is dominated
by directly sorting on the mismatch energy (moonshot18/2 territory),
and the parity-blindness in (1) is fatal for the actual gap, which is
independence, not low energy.

## Verdict

**KILLED** (cheap, structural + numeric). Closes nothing; span gaps
t17 4/5, t18 10/11, C19 5/6, t12 6/7 unchanged; delta_paid=0,
closes=0. Not progress — a tested-and-killed moonshot only.

## Friction footer

- Friction: brief said "distinct B1–B50/swarm117 1–127" but several
  sibling files (117, 120, 122, 123, 125) were still placeholders/
  in-progress at scan time, so distinctness vs those rests on their
  titles only; 126/127 did not exist yet. Smallest fix: moonshot
  briefs should name the scan basis (titles vs full text) — done
  explicitly above.
- Friction: none else; title-first then fill worked, cheap test was
  pure Python, no Lean/GHA/git touched.
