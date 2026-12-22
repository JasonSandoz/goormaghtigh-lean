# swarm117 lane96 moonshot33 — A*/branch-and-bound admissible pruning of the Mumford coefficient tree

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test scripts in `/tmp`). **A killed moonshot is
not progress:** H2 OPEN, delta_paid=0, closes=0, all GRH
labels whole; C19 span 5/6 missing `c5+c6=1`, isoUsed=1,
kerDimUpper=7 (per `drafts/swarm116_moonshot_ledger.md`).

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1..30}.md` present on disk for
`branch.and.bound`, `best.first`, `A* search`,
`admissible heuristic`, `partial.assignment prun`: zero
hits. Nearest neighbours are distinct mechanisms: CDCL/SMT
bit-blasting (moonshot7, clause learning over a bit
encoding), belief/survey propagation (moonshot24, soft
message passing, no admissible bound), finite-state digit
DP (moonshot21, automaton over digits of `y`, not a
coefficient search tree), stochastic local search
(moonshot2) and ML candidate ranking (moonshot18), both
non-admissible orderings with no completeness-preserving
prune. Nobody has asked whether the producer coefficient
tree admits an admissible partial-assignment bound at all.

## The moonshot

Gap-1 producer search (C19: monic Mumford `u`,
`u | v² − f₁₉`, `f_t = 4R_{2t}(y) − 3`, missing functional
`c5+c6=1`) currently enumerates flat coefficient boxes
(e.g. deg17 w7 |3| = 2,110,524,416 candidates, ledger) and
screens leaves: simple-bad-root screen (primes 5..101: no
simple root `r mod p` of `u` with `f_t(r)` a nonzero
non-residue), then norm-QR, then exact norm/coords
(crack30 header). Moonshot: organise the box as a
coefficient-assignment tree (assign `c₀, c₁, …` in some
order) and run branch-and-bound / A*: at each internal
node, an admissible bound certifies that *every*
completion is screen-dead, pruning the whole subtree
without visiting its leaves. If the bound bites at shallow
depth, the 2.1B box collapses by the subtree factor; this
is the classic exact-search accelerator flat enumeration
lacks.

## Cheap test (run here, python3+numpy, ~15 s total)

**1. Single-witness pruning is impossible at any internal
node (lemma, any degree, any bound `H ≥ 1`, any prime).**
A node is pruned by one bad-root witness `(p, r)` only if
every completion has `u(r) ≡ 0 (mod p)` (and
`u'(r) ≢ 0`). If some coefficient `cᵢ` is still free and
`r ≠ 0`, then `u(r)` as a function of `cᵢ` is
`A + cᵢrⁱ` with `rⁱ ≢ 0`; for odd `p` the free range
(e.g. `−3..3`, or `c₀ ∈ {±1,±2,±3}`) always contains two
values distinct mod `p`, so `u(r)` takes ≥2 distinct
values and is not identically `0` (`p = 2` is vacuous:
there is no nonzero non-residue mod 2, hence no bad root
at all). If `r = 0`, then `u(0) = c₀ ≠ 0` by the
box constraint, and anyway `f_t(0) = 1` is a residue, so
`r = 0` is never a bad root. Hence no internal node —
depth `< deg`, at any prime — has a single-witness
admissible prune. The only nodes a bad-root witness can
kill are leaves, which is exactly the existing flat
screen. (Weight/support fixing is not a counterexample:
forcing remaining coefficients to `0` by an exhausted
weight budget is the sparse-box enumeration already
staffed, not a bound.)

**2. Multi-witness (exact) bounds cost more than the flat
screen they replace (empirical, C19 profile).** Full box:
monic deg7, `c₀ ∈ {±1,±2,±3}`, `c₁..c₆ ∈ −3..3`,
705,894 leaves — same |3| coefficient profile as the live
C19 boxes, small enough to enumerate exactly. Bad roots
verified in-test (p=3: {1}; p=5,7: {3,4}; p=11:
{1,6,7,10}). Results:

- Forced-dead internal nodes via a single `(p,r)`,
  p ∈ {3,5,7}, every depth 0–6: **0** (lemma confirmed
  computationally; leaf kill rates 22.2% / 29.4% / 23.0%
  respectively, so the witnesses are live at leaves).
- Nodes whose *every* completion is dead (exact bound,
  witnesses pooled over primes ≤31, 62 bad-root checks):
  depth ≤4: **0** of 1 / 6 / 42 / 294 / 2,058 nodes;
  depth 5: 1,986 / 14,406 (13.8%, subtree 49 leaves);
  depth 6: 76,794 / 100,842 (76.1%, subtree 7 leaves).
  All-dead nodes exist only where the subtree is already
  ≤49 leaves.
- Certifying one such node requires evaluating the bound
  over its completions: at depth 6, pooling primes ≤31
  costs 62 bad-root checks per node (computing each
  partial sum `A_r` is one leaf-check unit) to prune 76%
  of 7-leaf subtrees, while flat early-exit screening of
  those 7 leaves costs ≲42 check-units (57.7% of leaves
  die within the first 5 checks, p≤7; 96.3% by p≤31).
  Cheaper bounds lose worse: primes ≤13 (15 checks/node)
  prune only 13.6% of depth-6 nodes and 0% at depth ≤5,
  saving ≈0.136·7 leaves ≈ 6 check-units against 15
  spent. Every point on the bound-cost/prune-rate curve
  is dominated by flat screening, before adding tree /
  priority-queue overhead, and the norm-QR + exact stages
  downstream are untouched either way.

**3. A\* proper has no goal distance to bound.** The
predicate (norm a square, then `c5+c6=1`) is
pseudorandom in the coefficients (norm-square heuristic
~10⁻¹⁰–10⁻¹³ per candidate, moonshot5); there is no
admissible heuristic `h(node)` estimating remaining work
to a hit other than the all-dead certificate above, which
is vacuous shallow and uneconomic deep. Dropping
admissibility (heuristic ordering / best-first by partial
score) is moonshot18/2 territory, already staffed, and
forfeits the completeness that was this moonshot's only
claim.

## Verdict

**KILLED.** Admissible branch-and-bound/A* cannot prune
the Mumford coefficient tree: single-witness bounds are
provably vacuous at every internal node, and exact
multi-witness bounds only fire within ≤49 leaves of the
bottom at a certification cost exceeding flat early-exit
screening of the same leaves. No box shrinks; do not
staff. This says nothing against non-admissible ordering
(moonshot2/18) or sparse-support enumeration (existing
crack lanes), which are different mechanisms.

```
RESULT swarm117_moonshot33 branch_and_bound_admissible_pruning=0 single_witness_internal_prunes=0_all_depths exact_alldead_depth_le4=0 depth5=1986/14406 depth6=76794/100842 bound_cost_dominated_by_flat_screen=1 verdict=KILLED delta_paid=0 closes=0 GRH=1 EXIT:0
```

## Friction footer

- The attractive intuition ("screens kill 96% of leaves,
  so bounds must prune subtrees") conflates leaf kill rate
  with node certifiability: a screen witness kills a
  `1/p` fraction of completions, never all of them, while
  any coefficient is free. Rule for future search-structure
  moonshots: state the node-level certificate and its
  evaluation cost in leaf-screen units before proposing;
  leaf statistics alone price nothing.
- Test box is deg7 dense |3|, not the live deg17 w7 |3|
  sparse box; the lemma (part 1) is degree/box-independent
  and carries the kill, the empirics only price the exact
  bound. Sparse weight budgets could in principle create
  all-dead nodes shallower via support exhaustion, but
  that is existing sparse enumeration, noted above, not
  re-tested here.
- Guessed: early-exit flat cost ≲42 check-units/depth-6
  node is an estimate from measured cumulative kill rates
  (57.7% by 5 checks, 96.3% by 62), not a timed benchmark;
  the margin vs the 62-check bound is wide enough that the
  verdict does not hinge on it.
