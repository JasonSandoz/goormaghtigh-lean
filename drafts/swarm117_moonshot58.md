# swarm117 lane121 moonshot58 — Bernstein batch gcd / product–remainder tree screening of the whole Mumford box

One new moonshot, cheap test run, verdict **KILLED**.
No Lean/GHA/git; this note is the only repo write (test script
`/tmp/m58_test.py`). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6 (missing `c5+c6=1`), delta_paid=0, closes=0, all GRH
labels whole.

## Distinctness

Not in theories/theories2 (t01–t25 ×2), B1–B50, or swarm117
moonshots present in `drafts/` at test time (1–53, 55–57, 59:
square sieve, GA, Bombieri–Pila, Vieta, Wagner, affine sieve,
CDCL, Coppersmith, NFS, Mason–Stothers, percolation, Gröbner/XL,
quantum ×2, homotopy, model theory, tensor network, ML,
SOS/Lasserre, Belyi, digit DP, BDD, dynamics, belief propagation,
TMF, Khovanskii, ISD ×2, Boolean Fourier, compressed sensing,
LLL-local-lemma, CAD, A*, free probability, MCTS, TDA, e-graphs,
theta/Kummer, RS list decoding ×2, optimal transport, QUBO/Ising,
lattice CVP, slice rank, parallel tempering, Okounkov/SAGBI,
FPT/kernelization, mixed-integer branch-and-cut,
decoupling/Vinogradov, graph cuts ×2, Fourier–Mukai,
sumcheck/SNARK, Bost–Connes, Freiman–Ruzsa, Kasteleyn dimer).
Grep `batch.?gcd|remainder tree|product tree|multipoint` over
all repo `*.md` = 0 hits. Distinct from moonshot5 (Wagner
assembly — combining lists to hit a target residue) and from
plain enumeration speedups: batch gcd / remainder trees are the
one classical technique that tests `N` candidates against a
shared target in near-`Õ(N)` total instead of `N` separate
gcd/reduction computations (Bernstein's batch smoothness /
batch gcd; multipoint evaluation). That amortisation is the
whole moonshot; the test attacks its precondition.

## Idea

Missing generator at C19 (span 5/6, raising iff `c5+c6=1`):
monic Mumford `u`, deg 17, `u | v² − f_t`,
`f_t = 1 + 4(y + … + y^{2t−1})`, unexecuted deg17 w7|3| box
`2,110,524,416` candidates (`drafts/swarm117_c19_gap.md`).
Two shared-target screens, both batchable in principle:

(S1) Bad-root screen at a prime `p`: with
`B_p(x) = ∏_{r ∈ F_p, f_t(r) non-residue ≠ 0} (x − r)`,
`u` passes `p` iff `gcd(u mod p, B_p) = 1`. A remainder tree
(product tree of all `u_i`, then `B_p` reduced down the tree)
computes every `B_p mod u_i` in one pass; one gcd per leaf
finishes. Batch over all screen primes at once via CRT if S1
works at one prime.

(S2) Resultant-square screen: monic `u | v² − f_t` forces
`Res(u, f_t) = ∏_{u(α)=0} f_t(α) = ∏ v(α)²`, a perfect square
in `Z`. Batch-compute all resultants via
`Res(∏u_i, f_t) = ∏Res(u_i, f_t)` + batch gcd to split the
product back into per-candidate factors.

Precondition for either to beat per-candidate screening: the
shared target must be *large* — remainder/batch-gcd wins when
one huge target (degree/size `≫` each candidate) is amortised
over `N` candidates. Here `deg f_19 = 37`, `deg B_101 = 43`,
candidate degree `d = 17`: target/candidate ratio ≈ 2.5.

## Cheap test (run this lane, seed 58, exact calibration)

S2 sanity (t17, known crack30 hit `u=[1,-1,-2,1,2,0,-1,0,1]`
low→high, from moonshot51): `Res(u, f_17) = 25375368535609`,
a perfect square, as required; reversed coefficients give a
non-square; 200 random monic deg8 `u` (coeffs −2..2): 0/200
positive-square resultants. S2 is a real screen — the question
is only whether batching it (or S1) is faster than screening
candidates one by one.

S1 benchmark, C19 scale (`t=19, d=17, p=101`, 43 bad roots,
random monic `u`, coeffs −3..3 — box weight constraint ignored,
stated; it does not affect per-candidate cost). Naive = evaluate
`u` at the 43 bad roots. Tree = FFT product tree mod 101 +
top-down remainders + per-leaf `gcd(u, B_101 mod u)`. Pass
counts agree exactly at every `N` (calibration):

```
N=1024:  naive 43.5us/u  pass=660   remtree 406.7us/u  ratio  9.3x  tree 189 coeff/u
N=4096:  naive 42.2us/u  pass=2466  remtree 463.9us/u  ratio 11.0x  tree 223 coeff/u
N=16384: naive 41.2us/u  pass=9957  remtree 714.2us/u  ratio 17.3x  tree 257 coeff/u
box=2,110,524,416: product tree ~ N*d*log2(N) = 1.11e12 coefficients
  = 1.11 TB at 1 byte/coeff (mod 101), 8.9 TB at 8 bytes/coeff;
  leaves alone 3.59e10 coefficients
```

(Python timings; constants would shrink in C, but the ratio
*grows* with `N` — 9.3× → 17.3× — and tree coefficients per
candidate grow like `d·log2 N`, so no constant-factor rescue
changes the ordering. Chunking the tree to fit memory just
re-runs the measured per-chunk product build.)

## Why killed

1. **Precondition absent (fatal, structural).** Batch gcd /
   remainder trees amortise one *large* shared target over many
   small candidates. Our shared targets are tiny: `deg B_p ≤ 50`
   for `p ≤ 101`, `deg f_19 = 37`, against candidate degree 17.
   Naive per-candidate screen cost is already `O(|bad|·d) ≈ 731`
   modular multiplications at `p=101` — within a small constant
   of the `Ω(d)` cost of merely reading the candidate. There is
   no large per-candidate cost for batching to amortise; the
   tree instead *adds* `Θ(d log N)` coefficients of product-tree
   work per candidate (measured 189→257 coeff/u and rising).
2. **Input-size lower bound.** The box is explicit: `2.11×10⁹`
   candidates × 17 coefficients `= 3.59×10¹⁰` coefficients must
   be generated/read by any method that certifies each candidate
   individually, and the full product tree is `1.11×10¹²`
   coefficients (≥1.1 TB even packed mod 101). Batch methods are
   near-linear in input size, never sublinear; they cannot turn
   a `2.1×10⁹`-candidate box into a feasible one when the
   per-candidate naive cost is already near the reading bound.
   (Contrast Bernstein batch smoothness, where each candidate is
   a large integer and the shared primorial is enormous — the
   opposite size regime.)
3. **S2 batching is circular.** Splitting `∏Res(u_i, f_t)` by
   batch gcd requires the individual `Res(u_i, f_t)` (or
   `Res(u_i, f_t) mod M` for a shared `M`) as inputs — computing
   them is exactly the per-candidate resultant the batch was
   meant to avoid, and `deg f_t = 37` makes each one cheap
   anyway. And both screens are only necessary conditions:
   survivors still need an actual `v` with `u | v² − f_t` and
   the F2 raising condition `c5+c6=1`, about which batch gcd
   says nothing. Single-prime pass rate measured ≈ 61%
   (9957/16384 at `p=101`), so even the screen's pruning is
   spread over all primes 5..101, multiplying the target-size
   problem by CRT rather than fixing it.

## Verdict

**KILLED.** Bernstein batch gcd / product–remainder tree
screening is structurally inapplicable at C19 scale: shared
targets (`deg ≤ 50`) are the same size as candidates (deg 17),
so there is nothing to amortise; measured tree screening is
9–17× *slower* than naive per-candidate screening with the gap
growing in `N`, and the full-box product tree is ≥1.1 TB.
Closes=0, delta_paid=0, C19 span unchanged 5/6. Do not
re-propose batch/remainder-tree screening without first
exhibiting a shared target whose size is `≫ d` *and* whose
per-candidate test is currently the bottleneck — neither half
is available; the bottleneck is the `2.1×10⁹` explicit box
itself, which no near-linear-in-input method shrinks.

## Friction footer

- Friction: moonshot files landed during this lane (52/53/55/
  56/57/59 appeared between first listing and writing; 47/54
  absent at test time), so distinctness is stated against files
  present at test time + repo-wide keyword grep, not the nominal
  1–57 list — same friction as moonshots 38/45/51. Smallest fix
  (unchanged proposal): one ledger file updated per swarm.
  Applied the grep workaround here.
- First version of the test finished the tree with
  `B_p mod u` evaluated at bad roots — identically 0, since bad
  roots are roots of `B_p`; pass counts disagreed with naive
  (425 vs 660) and caught it. Fix: per-leaf `gcd(u, B_p mod u)`,
  after which pass counts agree exactly. Lesson: always print
  the naive/tree pass counts side by side as calibration, not
  just timings.
- No Lean/GHA/git touched; only this file written.
