# swarm119 moonshot156 (swarm117 series) — Dependent random choice (Fox–Sudakov) dense common-neighbourhood extraction for the missing generator

Date: 2026-12-21. Scope: one new moonshot, cheap live/killed test only.
No Lean, no GHA, no git.

## Distinctness

Dependent random choice (DRC, Fox–Sudakov) is not among B1–B50 or
swarm117 moonshots 1–155: a grep for `dependent random|Fox.Sudakov|common
neighbou?rhood` over `drafts/*.md` returns nothing. Nearest neighbours are
different tools: hypergraph containers (89, counting independent sets),
Szemerédi regularity/graphons (116, partition into quasirandom pairs),
Shearer/Loomis–Whitney (152, projection entropy), extractors (151,
randomness recycling). DRC is none of those: it picks `t` random vertices
and takes their common neighbourhood to get a large subset in which almost
every pair has many common neighbours.

## The pitch

Target: the gap-1 orbit-divisor slices (t12 span 6/7, t17 4/5, t18 10/11,
C19 5/6), where one more independent generator / a saturation certificate
is owed. Build a bipartite incidence graph: left side = Mumford-box
candidates `X`, `|X| = N`; right side = prime screens; edge `x ~ p` iff
candidate `x` passes screen `p`. Apply DRC: choose `t` screens at random,
let `U` = common neighbours (candidates passing all `t`), delete one
endpoint of each "bad pair" (pair in `U` with `< s` common screen
neighbours). Hope: the surviving dense, highly-overlapping `U'` either
contains a candidate outside the known span, or its pair-overlap structure
forces a new divisor class / saturation relation.

## Cheap test (analytic, done)

DRC bookkeeping, with pass density `α` (average degree `αN` on the
candidate side, in the usual one-graph formulation):

- `E|U| ≥ α^t N`.
- A bad pair (codegree `< s`) lands in `U` with probability `< (s/N)^t`,
  so `E[#bad pairs in U] ≤ N² (s/N)^t`. Deleting endpoints is affordable
  only if `N²(s/N)^t ≪ α^t N`, i.e. `s ≪ α N^{1−1/t}`.

Two horns, depending on what graph you feed it:

**Horn 1 — full pass-incidence graph (`α` moderate, e.g. `α ~ 1/2`).**
DRC "works" numerically (`N = 10^9, t = 3`: `E|U| ≈ 1.25×10^8`,
`s` up to `~5×10^5`), but the output is a subset of the candidates passing
`t` chosen screens — literally a `t`-screen sieve intersection, which the
existing Mumford sieve already computes (and with *all* screens, not `t`).
Every element of `U'` is an old box point; DRC manufactures no new
candidate, no divisor, and no vector outside the known span. The
pair-common-neighbour property is a statement about screen overlap between
pairs of candidates; there is no map from it to the `F₂`-linear span gap,
to saturation, or to Coleman annihilation. Density is the wrong category:
the gap is exact linear algebra over a finite set, not a Turán-type
forcing problem.

**Horn 2 — survivor graph (`α ~ O(1)/N`).** If instead edges encode
passing *all* screens (the set that actually matters), survivors are
`O(1)` in a box of size `N`, so `α ~ 1/N` and DRC is vacuous for every
`t ≥ 2`:

| N | α | t | E\|U\| = α^t N | s must be ≪ α N^{1−1/t} |
|---|---|---|---|---|
| 10^6 | 1/N | 2 | 10^-6 | 10^-3 |
| 10^9 | 1/N | 3 | 10^-18 | 10^-3 |
| 10^12 | 1/N | 5 | 10^-48 | 4×10^-3 |

`s < 1` means the "many common neighbours" conclusion is empty, and
`E|U| ≪ 1` means the common neighbourhood itself is empty. No choice of
`t` rescues this: `α^t N = N^{1−t} ≤ 1` for all `t ≥ 1` when `α ~ 1/N`.
(DRC needs `α ≥ N^{−c}` with `c < 1/t` for some `t`, i.e. polynomially
many survivors; gap-1 slices have `O(1)`.) Intermediate graphs
(pass a positive fraction of screens) interpolate between the horns:
either `U'` is a weak sieve intersection already dominated by the full
sieve, or it is empty. There is no regime where DRC output is both
nontrivial and new.

## Verdict: KILLED

DRC cannot produce the missing generator. On the dense graph it returns a
subset of an already-computed sieve intersection (no new element, wrong
category for an `F₂` span gap); on the survivor graph its hypotheses fail
by many orders of magnitude (`E|U| ≤ N^{1−t}`, `s ≪ 1`). No live residue:
screen-subset selection via DRC is strictly weaker than applying all
screens, which is already done. Do not revisit unless a future slice has
polynomially many (`N^{1−c}`, `c < 1`) survivors *and* a proved map from
pair-overlap structure to divisor classes — neither is on the horizon.

## Friction footer

- Friction: moonshots 149/155 are still TODO/TBD titles in parallel lanes,
  so distinctness had to be checked against titles + a keyword grep rather
  than finished texts; a colliding in-flight lane would not be visible.
- Rule applied: write title file first, then grep the series for the
  technique name before filling, so duplicates are caught cheaply.
- Cost: one grep pass + a 18-line threshold table; no Lean/GHA/git touched.
