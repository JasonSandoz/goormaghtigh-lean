# swarm117 lane114 moonshot51 — Graph cuts: exact submodular / s–t min-cut (QPBO, α-expansion) minimization of the Mumford bad-root energy

One new moonshot, cheap test run, verdict **KILLED**.
No Lean/GHA/git; this note is the only repo write (test script
`/tmp/m51_test.py`). **A killed moonshot is not progress:** H2 OPEN,
C19 span 5/6 (missing `c5+c6=1`), delta_paid=0, closes=0, all GRH
labels whole.

## Distinctness

Not in theories/theories2 (t01–t25 ×2), B1–B50, or swarm117
moonshots 1–50 present in `drafts/` at test time (square sieve,
GA, Bombieri–Pila, Vieta, Wagner, affine sieve, CDCL, Coppersmith,
NFS, Mason–Stothers, percolation, Gröbner/XL, quantum ×2,
homotopy, model theory, tensor network, ML, SOS/Lasserre, Belyi,
digit DP, BDD, dynamics, belief propagation, TMF, Khovanskii,
ISD ×2, Boolean Fourier, compressed sensing, LLL-local-lemma,
CAD, A*, free probability, MCTS, TDA, e-graphs, theta/Kummer,
RS list decoding ×2, optimal transport, QUBO/Ising, lattice CVP,
slice rank, parallel tempering, Okounkov/SAGBI, mixed-integer
branch-and-cut, decoupling/Vinogradov). Grep
`graph.?cut|submodular|max.?flow|min.?cut|qpbo|alpha-expansion|
boy[kt]ov` over theories-h2.md, drafts/theories{,2},
drafts/swarm117_moonshot*.md, master-theory.md = 0 hits.
Distinct from moonshot49 (LP relaxation + cutting planes over
reals — a polyhedral method) and moonshot42 (QUBO ground state —
no exactness claim): graph cuts are the one classical method
that minimizes a binary energy *exactly in polynomial time*,
via one s–t min-cut, when the energy is submodular. That
exactness is the whole moonshot; the test below attacks
exactly its precondition.

## Idea

Missing generator at C19 (span 5/6, raising iff `c5+c6=1`) and
any future gap slice: monic Mumford `u`, small coeffs,
`u | v² − f_t`, `f_t = 1 + 4(y + … + y^{2t−1})`. Encode each
coefficient in unary threshold bits (`c_i = −2 + Σ_{k=1..4}
b_{i,k}`, `b ∈ {0,1}`, monotone chain enforced by infinite
penalty — itself submodular), and minimize the crack30
bad-root energy

  E(u) = #{(p,r): p ∈ primes 5..101, r ∈ F_p, u(r)=0, u′(r)≠0,
           f_t(r) a nonzero non-residue mod p}

(E=0 is necessary for an exact hit) by graph cut: if E, as a
function of the bits, were a sum of unary + pairwise
submodular terms, one min-cut (Boykov–Kolmogorov) would find
the *global* minimum over the whole box in milliseconds —
no enumeration, no landscape drift needed (the failure mode
that killed moonshots 2/35/45), scaling to the unexecuted
C19 deg17 w7 box (2.1×10⁹) trivially. Fallbacks if only
mostly submodular: QPBO (roof duality; labels a persistent
subset exactly) or α-expansion on one-hot labels.

Preconditions, both checkable cheaply and exactly:
(P1) pairwise representability — E must equal a sum of
unary+pairwise terms in the bits, equivalently every
third-order finite difference of E vanishes;
(P2) submodularity — for every pair of bits and every fixing
of the rest, `E(00)+E(11) ≤ E(01)+E(10)`.

## Cheap test (run this lane, exact counts, seed 51)

t17, deg8, unary bits (32 bits, coeffs −2..2), E over the
24 primes 5..101. Calibration: known crack30 raising hit
`u=[1,-1,-2,1,2,0,-1,0,1]` gives E=0, also via its unary
encoding. Then:

```
pair submodularity (random bits, random pair, 4 corners):
  violations 223/400 = 0.557   mean Δ = +1.87
  mean violation magnitude 16.37   max Δ = 56
  same-coefficient pairs:  220/400 = 0.550 violate
  cross-coefficient pairs: 189/400 = 0.472 violate
third-order finite difference nonzero: 197/200 = 0.985
  (0 required for any pairwise energy)
```
where `Δ = E(00)+E(11)−E(01)−E(10)`; submodularity needs
`Δ ≤ 0` always.

## Why killed

1. **P1 fails almost everywhere (fatal, structural).** 98.5%
   of sampled third-order differences are nonzero, so E is
   not a pairwise function of the unary bits at all — there
   is no graph whose cut capacity equals E, before
   submodularity even arises. Mechanism: one bad root
   `(p,r)` contributes iff `u(r)=0`, a condition on *all*
   coefficients jointly mod p; E is a sum of high-order
   (degree-8, in bits degree-32) terms, and higher-order
   graph-cut reductions (Kolmogorov–Zabih / P³ Potts) only
   represent higher-order terms that are themselves
   submodular, which (2) rules out.
2. **P2 fails at coin-flip rate with large magnitude.**
   55.7% of pair fixings are supermodular, mean violation
   16.4 against an E-scale whose mean is ~12 (moonshot45,
   same prime set) — not a small non-submodular residue
   QPBO could absorb. Roof duality on a pairwise surrogate
   would carry no exactness/persistency guarantee worth
   the name, and the surrogate's optimum need not be E=0,
   need not divide `v²−f_t`, and says nothing about the
   F2-linear raising functional `c5+c6` — E=0 is only the
   screen's necessary condition in the first place.
3. **No encoding rescue within this family.** Binary
   (base-2) bits and one-hot labels are relabelings of the
   same coefficient lattice; α-expansion additionally needs
   the energy to decompose as per-coefficient terms plus
   pairwise *metric* label costs, which the joint mod-p
   root condition does not. The obstruction is the same
   one measured in moonshots 2/45 from the landscape side —
   a coefficient step re-randomises `u mod p` at every
   screen prime at once — here seen from the representability
   side: interactions are genuinely high-order and
   sign-indefinite, so no exact polynomial-time binary
   minimizer of this energy exists via cuts. (Exact
   minimization of a general binary energy is NP-hard;
   submodularity was the only loophole, and it is absent.)

## Verdict

**KILLED.** Graph-cut / QPBO / α-expansion minimization of
the bad-root energy is structurally inapplicable: E is
98.5%-non-pairwise in unary bits and 55.7% supermodular
where pairwise differences are sampled. Closes=0,
delta_paid=0, C19 span unchanged 5/6. Do not re-propose
cut-based exact minimization without first exhibiting an
energy (not E) that is provably pairwise submodular in some
encoding *and* whose global minimum certifies a raising
generator — neither half is currently available.

## Friction footer

- Friction: moonshot files landed during this lane (46/49/50
  appeared between first listing and writing; 47/48 still
  absent), so distinctness is stated against files present
  at test time + keyword grep, not the nominal 1–50 list —
  same friction as moonshots 38/45. Smallest fix (unchanged
  proposal): one ledger file updated per swarm. Applied the
  grep workaround here.
- The Δ magnitudes look surprising against Emean≈12 until
  one notes E ranges over tens (≤8 bad roots × 24 primes);
  quote the E-scale alongside Δ (done above) or the
  violation magnitude reads as a bug.
- No Lean/GHA/git touched; only this file written.
