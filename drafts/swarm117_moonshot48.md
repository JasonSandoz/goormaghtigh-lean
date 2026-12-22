# swarm117 lane111 moonshot48 — Parameterized complexity: FPT branching / kernelization / color-coding in weight w

HEAD `acb792a`. One new moonshot, cheap test run, verdict
**KILLED** below. No Lean/GHA/git run; this note is the only
repo write (test script `/tmp/m48_test.py`).
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6
(missing functional `c5+c6=1`), delta_paid=0, closes=0, all
GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot*.md` on disk (1–46, 49, 50 present
at writing; 39/41 are the Reed–Solomon duplicate pair, not
re-proposed here) for
`parameterized|kernelization|fixed.parameter|color.coding`:
**0 hits** (grep EXIT:1). Nearest neighbours, distinct
mechanisms: A*/branch-and-bound (moonshot33 — admissible
heuristic pruning, no parameter, no kernel, no color-coding
DP), CDCL/SMT (moonshot7 — Boolean encoding, no FPT
measure), MIP branch-and-cut (moonshot49 — LP relaxation +
cuts, landed concurrently; this lane is not LP-based),
compressed sensing (moonshot29 — ℓ₁ recovery of a sparse
vector from measurements, not exact FPT search over a sparse
support). None is Downey–Fellows FPT / kernelization /
Alon–Yuster–Zwick color-coding.

## The moonshot

C19 is `t=19`: `X^2 = f(y) = 1+4y+...+4y^37` (deg 37, genus
`g=18`). A missing generator has a Mumford pair `(u,v)`, `u`
monic of deg `<=18`, `deg v <= 17`, `u | v^2 - f`, with
Selmer coords satisfying `c5+c6=1` over F2. Producer hunts
enumerate sparse `u` boxes (next live C19 box deg17, weight
`w=7`, `|coeff|<=3`, 2,110,524,416 candidates per
`swarm116_moonshot_ledger.md`).

Hope: the small weight `w=7` (and span gap `=1`) is a
parameter. Parameterized complexity promises algorithms in
time `f(w)·poly(g)`, polynomial kernels compressing the
instance to `poly(w)` size, bounded search trees branching
on violated constraints, and color-coding DP over subsets of
`w` colors to find a sparse support in `2^w·poly` time.
If any of these beat the 2.1e9 box, the missing generator
falls out of a textbook FPT toolkit.

## Cheap test (exact arithmetic, `/tmp/m48_test.py`, EXIT:0)

1. **Bounded search tree recounts the box, with worse
   constants.** Branching on the 17 free coefficients of a
   deg17 `u` (zero vs one of 6 nonzero values in `-3..3`),
   `T(n,w) = T(n-1,w) + 6·T(n-1,w-1)`, gives leaf count
   `sum_{i<=7} C(17,i)·6^i = 6,072,964,231` — 2.88× the
   already-pruned ledger box (2,110,524,416). The parameter
   alone prunes nothing: fixing a coefficient does not reduce
   `w` unless it is set to zero, and no constraint is
   "violated" until `u` is fully chosen (the remainder
   condition `v^2 ≡ f (mod u)` is global in `u`, unlike
   vertex-cover-style local constraints where branching
   gains). The sparse box *is* the FPT enumeration; FPT
   theory adds no new pruning rule here.
2. **Color-coding overhead exceeds the box by an order of
   magnitude.** A random 7-coloring of coefficient positions
   gives the true support all distinct colors with
   probability `7!/7^7 = 0.00612`; 99% success needs 751
   repetitions (derandomized perfect-hash families are the
   same order). Per repetition the subset DP still faces
   `2^7 = 128` color subsets × `6^7 = 279,936` coefficient
   value assignments ≈ 3.58e7 leaf-equivalents, for a total
   ≈ 2.69e10 — ~13× the direct box. Color-coding pays when
   the support is hidden in a large graph; here the position
   set has 17 elements and supports are already enumerated
   by `C(17,7) = 19,448` choices. There is nothing to hide.
3. **Kernelization has nothing to compress.** The instance
   is `f` (38 coefficients in `{1,4}`), the target parity
   bit, and `w=7`: ~115 bits of input. A `poly(w)` kernel
   cannot meaningfully shrink a 115-bit instance, and
   equivalence-preserving compression does not touch the
   2.1e9-candidate search, which is a constant-factor
   enumeration cost, not input size. Likewise FPT in the
   gap parameter (`gap=1`) would need a theorem bounding the
   required weight `w` by a function of the gap as `t`
   grows; none is known, and at fixed `w` enumeration is
   already polynomial in `t` (`C(t-1,7)·6^7`: 8.9e9 at
   `t=19`, 2.3e12 at `t=37`) — the entire difficulty is the
   constant `f(7)`, which FPT asymptotics explicitly refuse
   to bound.

## Verdict

**KILLED.** The sparse-box producer hunt already *is* the
FPT algorithm for parameter `w`; bounded search trees
recount it at 2.88× the pruned box, color-coding costs ~13×
the box in repetition overhead, and kernelization cannot
compress a ~115-bit instance or the constant-factor search
it induces. No staffing: do not re-propose FPT/kernel/
color-coding variants for the missing generator (same count
at t17/t18/t12 with their weights; the defect is structural:
global remainder constraint + tiny input + constant-factor
cost). This buys nothing: H2 OPEN, C19 span 5/6,
delta_paid=0, closes=0, GRH labels whole. Live routes
unchanged (last orbit gap + saturation/Coleman fusion,
delta_class formalisation, Coleman true-annihilator).

```
RESULT fpt_kernel_colorcoding leaves_recount_box=1 color_p=0.00612 reps99=751 overhead_gt_box=1 input_bits~115 kernel_gain=0 verdict=KILLED
EXIT:0
```

## Friction footer

- Friction: first candidate this lane was Benders
  decomposition / Dantzig–Wolfe column generation (grep
  clean), but moonshot49 (MIP branch-and-cut) landed
  concurrently and the two are the same LP-relaxation family;
  pivoted to parameterized complexity before writing. Rule:
  re-list `drafts/swarm117_moonshot*.md` titles immediately
  before writing, not just at lane start — concurrent lanes
  land during the novelty grep.
- Friction: the naive branching leaf count (6.07e9) does not
  equal the ledger box (2.11e9), which carries extra
  pruning; reported as a ratio (2.88×) rather than forcing
  equality. Rule: when a recount disagrees with a ledger
  number, state both and the ratio; do not silently adopt
  either as the other's definition.
