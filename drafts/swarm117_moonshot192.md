# swarm119 moonshot192 (swarm117 series) — Benjamini–Schramm local weak convergence / unimodular random rooted graph + mass-transport principle for the missing generator

**Verdict: KILLED** (as a missing-generator producer and as a certificate;
no live salvage). Cheap exact test below, <0.3s, no Lean/GHA/git.

## Distinctness

Grep over `drafts/swarm117_moonshot*.md` (1–191 as present on disk,
concurrent lanes aside) plus `drafts/theories/` and `drafts/theories2/`
(B1–B50) for `benjamini|local weak|unimodular|mass.transport`: zero hits.
Nearest neighbours, different mechanisms:

- moonshot116 (Szemerédi regularity / graphon limit): dense-graph limit,
  cut-metric quotients of a dense incidence matrix. This is the sparse
  counterpart — rooted-neighbourhood distributions. Both are limits, but
  the kill below is specific to locality, not density.
- moonshot153 (Cheeger / expander mixing / Alon–Boppana): spectral gap of
  one finite candidate Cayley graph; no limit object, no rooted law.
- moonshot163 (Galton–Watson survivor tree): a branching process is one
  possible BS limit, but that lane models the screen tree itself; here the
  claim would be that *any* BS limit / mass-transport identity determines
  the missing class. The counterexample kills that claim for every limit.

## Setting (what it would have to produce)

Gap-1 slices: known orbit divisors span codimension 1 of the relevant
Selmer/kernel space (t17 4/5, t18 10/11, C19 5/6, t12 6/7). A producer must
output one exact divisor class on `J_t` (Mumford pair `(u,v)`,
`v² ≡ f_t mod u`, or 2-Selmer class) independent of the known span, with a
checkable certificate. "One extra dimension exists in the limit" pays 0:
the object is a single finite algebraic class, and gap exactly 1 is a
global parity/rank fact about one finite matrix over `F₂`.

## The moonshot

Benjamini–Schramm convergence: a sequence of finite graphs `G_n` converges
if, for a uniformly random root, the law of the rooted `r`-neighbourhood
converges for every fixed `r`; the limit is a unimodular random rooted
graph `(G,o)`, characterised by the mass-transport principle
`E[∑_x f(G,o,x)] = E[∑_x f(G,x,o)]` for all nonnegative measurable `f`.
Proposed use: build the candidate/prime-screen incidence graph at
increasing box sizes or prime cutoffs, take its BS limit (presumably a
tree-like unimodular graph), and read off from a mass-transport identity —
e.g. expected root degree vs. expected number of screen constraints at the
root — that exactly one independent class survives, then "transport" that
density back to a generator. The seduction: mass transport is an exact
identity, so it feels like a certificate rather than a heuristic.

## Kill

**Kill 1 — locality cannot see the gap (exact counterexample).**
The gap is a nullity of a finite `F₂` system. Nullity is not a local
statistic: the cycle graphs `C_n` all have the same BS limit (the infinite
path `ℤ`, every `r`-neighbourhood a path on `2r+1` vertices for `n > 2r`),
yet the `F₂`-nullity of the adjacency/incidence system differs by parity.
Indeed the circulant symbol is `x⁻¹ + x = x⁻¹(1+x)²` over `F₂`, so
nullity `= deg gcd((1+x)², xⁿ−1)`: root `x=1` is simple in `xⁿ−1` for `n`
odd (nullity 1) and at least double for `n` even (nullity 2). Verified by
exact `F₂` Gaussian elimination:

```
n=101 rank_F2=100 nullity=1 nullity/n=0.00990 r10_hood=path21_all_vertices=True
n=102 rank_F2=100 nullity=2 nullity/n=0.01961 r10_hood=path21_all_vertices=True
n=201 rank_F2=200 nullity=1 nullity/n=0.00498 r10_hood=path21_all_vertices=True
n=202 rank_F2=200 nullity=2 nullity/n=0.00990 r10_hood=path21_all_vertices=True
```

Identical rooted-neighbourhood laws at every fixed radius (in the limit,
identical BS limit and identical mass-transport identities), different
nullity — and the difference is exactly the size of our gap: one extra
independent vector. Any argument using only the BS limit therefore proves
the same statement for a gap-0 and a gap-1 instance, i.e. proves neither.
This is not a defect of a particular encoding: the missing generator is
precisely a global `F₂` parity obstruction (a cycle-space / reciprocity
type condition), and parity around a long cycle is invisible in every
bounded neighbourhood. Enlarging `r` with `n` abandons BS convergence and
returns to finite linear algebra we already do exactly.

**Kill 2 — mass transport counts densities; the gap has density zero.**
Every conclusion of the mass-transport principle is an equality of
expected per-root quantities. One missing generator among `N` candidates
contributes `1/N → 0` (see `nullity/n` above: both parities → 0). So even
a perfect BS/mass-transport computation returns the same number whether
the span is full, gap 1, or gap any fixed `k`. The slices need the exact
integer `k=1` resolved and then a vector produced; a density identity
resolves neither. There is no "renormalised" version: dividing by `1/N`
is just finite counting of the original matrix, with the limit machinery
contributing nothing.

**Kill 3 — no sequence, no limit, no producer.** BS convergence needs a
sequence of graphs with `|V| → ∞` whose limit is identifiable. Here each
slice `t` is one fixed curve with one fixed finite box; varying the prime
cutoff or box changes the algebraic object (different screens, different
candidate set), and no theorem identifies a unimodular limit for it, let
alone a map from the limit back to a Mumford pair on `J_t`. Even granting
the limit, it is a probability law on rooted graphs — it contains no
divisor, no `u`, no certificate checkable in Lean. Failure (limit not
tree-like, mass transport inconclusive) would also be inconclusive, so
the route is not even a decision procedure.

## Salvage

None live. The only true statement nearby — local statistics of the
screen graph are parity-blind — is a warning against all purely local
heuristics, already implicit in the exact `F₂` rank computations that
established gap 1. It produces no generator, no bound on `δ_class`, and
no cond2/Coleman input. Do not dispatch.

## Friction footer

- Friction: novelty grep needed four patterns (`benjamini`, `local weak`,
  `unimodular`, `mass.transport`) because the sparse-limit idea sits
  between graphon (116) and Galton–Watson (163) titles that share no
  keyword with it. Rule: for limit-object moonshots, grep the limit's
  name *and* its characterising identity, then name the two nearest
  limit lanes explicitly in Distinctness.
- Friction: first candidate titles this lane (Cohn–Elkies LP bound,
  Birkhoff–von Neumann/permanent) were both already taken/adjacent
  (Delsarte LP 61; permanent/Birkhoff 95) — caught only by body grep, not
  title grep. Rule stands: grep bodies, not titles, before writing.
- No Lean/GHA/git run; caps untouched; nothing quotable toward H2 closure
  (`closes=0`, `delta_paid=0` unchanged).
