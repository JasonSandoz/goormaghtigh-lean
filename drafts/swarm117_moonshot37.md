# swarm117 lane100 moonshot37 — E-graph equality saturation for the Mumford certificate

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**
(as a producer/crack; live only as certificate pretty-printer).
No Lean/GHA/git. Ceilings: H2 OPEN, closes=0, delta_paid=0.

## Distinctness

Checked titles of swarm117 moonshots 1–30 on disk and theories/
theories2 headings (B1–B50 era): square sieve, GA, Bombieri–Pila,
Vieta/cluster, Wagner, affine sieve, CDCL/SMT, Coppersmith, NFS,
Mason–Stothers, Gröbner/XL, quantum (×2), homotopy, model theory,
tensor networks, ML surrogate, SOS/SDP, Belyi/dessin, digit DP,
dynamics, belief propagation, TMF, Khovanskii, ISD (×2), Boolean
Fourier, compressed sensing. None is equality saturation / e-graphs
(egg-style rewriting with extraction). This is not SMT (no search
over assignments) and not Gröbner (no ideal membership engine) —
which, per the test below, is exactly its problem.

## The moonshot

A missing span generator (e.g. C19, span 5/6) is certified by a
Mumford pair `(u,v)` with `v² ≡ f_t (mod u)`, i.e. a polynomial
identity `v² − f_t = u·w`. Idea: seed an e-graph with the atoms
`y`, the coefficients of `f_t`, and *symbolic* coefficients
`c_0..c_{d-1}` of a monic `u` of degree `d`; saturate under
(i) commutative-ring rewrites (assoc/comm/distrib, `a+0=a`, …),
(ii) the division rewrite `y^d → −(c_0+…+c_{d−1}y^{d−1})` (mod `u`),
(iii) `v² − f_t → 0`-style goal rewrites; then extract a smallest
term witnessing the identity, hoping saturation *discovers* the
coefficient relations (the missing generator) the way egg discovers
optimisations, instead of enumerating the coefficient box
(deg17 w7 |3| box alone is 2.11×10⁹, per swarm116 ledger).

## Cheap test (run, inline python3, <1s)

Two parts: a confluence argument, and a size census confirming it.

1. **Collapse argument.** Rewrites (i) are exactly the axioms of a
   commutative ring: the quotient of the term algebra by (i) is the
   polynomial ring, and every e-class has a unique normal form
   (expanded polynomial). Rewrite (ii) is polynomial division by the
   monic `u`: also confluent, unique remainder of degree `< d`.
   Hence saturation under (i)+(ii) computes *nothing beyond*
   `rem(v² − f_t, u)` as a polynomial in `y` with coefficients in
   `Z[c_0..c_{d−1}, v-coeffs]` — the same normal-form computation
   every crack lane already does per box point. The e-graph adds
   bookkeeping, not relations: the actual unknowns (integer values
   of the `c_i`) are atoms it cannot solve for. Setting the
   remainder coefficients to zero is precisely the quadratic system
   handed to Gröbner (moonshot12) / SMT (moonshot7); e-graph
   extraction only picks a smallest representative of an identity
   already known to hold.
2. **Census.** Expression trees over 6 atoms (`y`, constants
   −2..2) with ops `+,*`, vs distinct polynomial normal forms:

   | nodes ≤ | trees (cum.) | distinct normal forms (cum.) |
   |---|---|---|
   | 3 | 78 | 18 |
   | 5 | 1,806 | 60 |
   | 7 | 53,646 | 216 |
   | 9 | 1,795,470 | 838 |
   | 11 | 64,501,134 | 3,466 |

   `RESULT egraph_collapse trees11=64501134 normal_forms=3466`
   (max degree 6). Compression ≈ 18,600:1 already at toy size —
   saturation spends its budget re-deriving ring identities whose
   normal forms were known from the start, and the surviving
   3,466 classes are just small polynomials, containing no
   coefficient-solving power.

## Escape hatches, and why they leave the moonshot

- Add non-confluent rewrites (factorisation `a²−b² → (a−b)(a+b)`,
  introducing `√`, completing the square): now saturation is a
  heuristic search over factorisations — i.e. it re-becomes the
  existing factor/box search with worse indexing, or Gröbner with
  extra steps. No completeness or size bound is known that beats
  the exhausted-box ledger.
- Use extraction only, post-hoc, to minimise a *found* certificate
  `(u,v,w)` for Lean/LTS packaging: legitimate, cheap, and possibly
  useful for term size — but it produces no generator, pays no
  delta, closes nothing. Prep, not progress.

## Verdict

**KILLED as a crack/producer.** Equality saturation modulo ring
axioms + monic division is confluent to normal form; it cannot
discover the missing C19/t12 generator or pay delta_class. Do not
staff. Sole salvage: e-graph extraction as a certificate
minimiser if a future `(u,v,w)` is unwieldy in Lean — file under
packaging, not moonshots.

## Friction footer

- Friction: distinctness check required grepping 30 moonshot titles
  + theories headings by hand; a maintained one-line-per-moonshot
  index would make lane assignment collision-proof.
- Rule applied: cheap decisive test first (confluence + census,
  <1s) before any tooling; no Lean/GHA/git, write confined to this
  file. Kill stated with the salvage explicitly demoted to prep.
