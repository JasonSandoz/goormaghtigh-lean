# swarm117 lane71 moonshot17 — Tensor-network / TT-cross (MPS/DMRG-style) contraction of the Mumford box indicator

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test script
in `/tmp/m17_test.py`). **A killed moonshot is not progress:** H2
OPEN, C19 span 5/6 missing `c5+c6=1`, delta_paid=0, closes=0, all
GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25` (incl.
theories2 t01's N01–N25 list), `drafts/b26_*.py` (B26–B50
headers), and `drafts/swarm117_moonshot*.md` on disk
(1–10, 12, 13, 14; 11/15/16 absent at writing) for:
`tensor network`, `matrix product state`, `DMRG`, `tensor train`,
`belief propagation`, `survey propagation`. **Zero hits.**
Adjacent but distinct: moonshot2 (stochastic local search / GA),
moonshot7 (CDCL/SMT bit-blasting), moonshot12 (Gröbner/XL) all
attack the same existential Mumford system, but none uses
low-rank tensor factorisation of the solution indicator —
TT-cross/ACA sampling, MPS bond dimension, or DMRG-style
alternating optimisation. That mechanism is this lane.

## The moonshot

C19 closing generator (moonshot12's encoding): monic Mumford
`u` of degree `m=14`, coefficients `c_i ∈ [−3,3]`, with
`u | v² − f`, `f = 4R₃₈(y) − 3`. View the box indicator
`I(c_0,…,c_13) ∈ {0,1}` ("`f` is a square mod `u`") as an
order-14 tensor with mode size 7. Moonshot: `I` has low
tensor-train (TT/MPS) rank `χ ≪ 7⁷`, so TT-cross approximation
recovers a compressed representation from `O(m · 7 · χ²)`
sampled entries — each sample one square-mod-`u` check — and
contracting / maximising the TT then either exhibits a
generator or certifies the box empty, at cost unrelated to
`7¹⁴ ≈ 6.8×10¹¹`. This is exactly how MPS/DMRG beats
exponential Hilbert spaces in condensed matter: it works iff
every bipartition unfolding of the tensor is numerically
low-rank (small "entanglement" across every cut).

Two regimes, both must be priced:

1. **Relaxation tensor.** The exact integer indicator is a
   sparse spike tensor (a handful of generators in `7¹⁴`
   entries); a single spike has TT rank 1, but TT-cross can
   only find it by sampling the spike — needle-in-haystack,
   no guidance. The usable object is a smooth relaxation,
   e.g. `I₇(c) = 1` iff `f` is a square in `F₇[y]/(u)`
   (necessary condition; box `[−3,3]` = all of `F₇`, so the
   mode size and domain match exactly). If `I₇` compresses,
   cross-sampling it prunes/guides the box search.
2. **Exact tensor.** Only helps if samples hit spikes, i.e.
   it presupposes the search it was meant to replace.

So the cheap decisive test is regime 1: compute `I₇` exactly
for small `m` on the actual C19 polynomial `f = 4R₃₈ − 3`
over `F₇`, and measure the unfolding rank at **every**
bipartition of the coefficient modes (any TT ordering / tree
tensor network needs some cut; all cuts saturated kills all
orderings). Square-mod-`u` decided exactly by factoring `u`
over `F₇` (trial irreducibles of degree ≤2, remainder
irreducible for `m ≤ 5`), then per prime power `π^e`:
valuation of `f mod π^e` even or full, unit part a square in
`F_{7^{deg π}}` (Legendre via `a^{(7^d−1)/2} mod π`), Hensel
lifts since char ≠ 2. Sanity: brute-force over all
`v ∈ F₇³` at `m=3`, mismatches `0/343`.

## Cheap test (run here, python3 + numpy, EXIT:0)

```
m=2 N=49    density=0.4898 cnt=24   cut=1|1 maxrank=7
  ranks: (0,):6  (1,):6
m=3 N=343   density=0.3907 cnt=134  cut=1|2 maxrank=7
  ranks: (0,):7  (1,):7  (2,):7
m=4 N=2401  density=0.3515 cnt=844  cut=2|2 maxrank=49
  ranks: all 6 bipartitions 49/49 (min singular value ≥ 0.053)
m=5 N=16807 density=0.3151 cnt=5296 cut=2|3 maxrank=49
  ranks: all 10 bipartitions 49/49 (min singular value ≥ 4.90)
sanity m=3 brute mismatches=0/343
```

Unfolding rank is **saturated** — full `7^{⌊m/2⌋}` — at every
bipartition for `m=3,4,5`, with smallest singular values
bounded well away from 0 (at `m=5`, `σ_min ≥ 4.90` against
`‖I₇‖_F = √5296 ≈ 72.8`: not merely full rank, well
conditioned, so no numerically-low-rank truncation exists
either). Density stays `≈0.3–0.5`, i.e. the relaxation is a
generic-looking dense tensor, and generic dense tensors have
maximal unfolding rank — the test confirms this one is
generic in exactly the sense that kills MPS compression.

Extrapolation to the real target `m=14`: bond dimension
`χ = 7⁷ = 823,543` at the middle cut. TT-cross would need
`O(m·7·χ²) ≈ 10¹⁴` sampled entries — worse than the
`7¹⁴ ≈ 6.8×10¹¹` box itself — and a single TT core would
hold `7χ² ≈ 4.7×10¹²` numbers. No ordering or tree topology
escapes: all bipartitions saturate already at `m=4,5`.

## Verdict: KILLED

- The mod-7 relaxation indicator — the only tensor with
  enough density for cross-sampling to see — has maximal,
  well-conditioned unfolding rank at every cut for
  `m=3,4,5` on the actual C19 `f`. There is no low-rank
  structure for TT/MPS/DMRG to exploit; bond dimension grows
  as `7^{m/2}`, i.e. tensor contraction degenerates to
  meet-in-the-middle enumeration with `χ²` overhead.
- The exact integer indicator is the opposite extreme
  (rank-1 spikes, zero sampling guidance), so it does not
  revive the idea: TT-cross on it is blind search.
- Same moral as moonshots 7/12 from the tensor side: the
  existential Mumford encoding is generic — no algebraic,
  Boolean, or low-rank intermediate structure. Do not staff
  tensor-network search, do not install a TT/DMRG library
  for this.
- Revival condition (only one): a relaxation with provably
  or empirically sub-maximal unfolding rank at some cut
  (e.g. a weighted/soft indicator whose `m=5` unfolding
  rank is `≪49`), demonstrated on the small-`m` test above
  before any `m=14` pricing. Absent that, dead.

## Friction footer

- Friction: moonshots 11/15/16 were absent from disk while
  12–14 had landed, so novelty could only be checked against
  files present; a sibling lane could in principle be
  writing the same mechanism concurrently. Rule: swarm
  briefs should name sibling lanes' mechanisms, or accept a
  re-grep immediately before writing (done here; still zero
  hits).
- Friction: first instinct was a treewidth/clique bound on
  the MQ constraint graph, which only kills exact tensor
  contraction of the equation network, not TT-cross on the
  indicator — the unfolding-rank test is the one that
  decides the actual proposal. Rule: price the mechanism
  as proposed (sampling + low rank), not its exact-contraction
  cousin.
- Friction: exact square-mod-`u` check needed the
  prime-power/Hensel case analysis (valuation parity +
  residue-field Legendre); brute `v` enumeration would have
  capped the test at `m=3`. Rule: for finite-field
  analogues, implement the factorisation-based decision
  first and brute-force only as a sanity check on the
  smallest case (done: `0/343` mismatches).
- No Lean/GHA/git touched; only this file written in-repo.
