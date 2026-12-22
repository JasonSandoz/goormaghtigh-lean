# swarm117 lane62 moonshot13 — Quantum: Grover search for the missing generator + Hallgren class group for delta_class

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write.
**A killed moonshot is not progress:** H2 OPEN, C19 span 5/6,
delta_paid=0, closes=0, all GRH labels whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25` (incl.
theories2 t01's N01–N25 list), `drafts/batchP*.md`,
`drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot{1,2,3,4,5,6,7,9,10}.md` (8/11/12 not
on disk at writing) for: `Grover`, `amplitude amplification`,
`Hallgren`, and word-boundary `Shor`/`qubit(s)`. **Zero hits**
for the mechanism (`quantum` occurs only for quasi-polynomial
quantum lattice-cryptography algorithms / quantum word RAM in
theories t11 — a lattice-reduction aside, no quantum algorithm
aimed at H2). Distinct from swarm117 moonshots on disk:
1 square sieve, 2 GA/hill-climbing, 3 determinant method,
4 Vieta jumping, 5 Wagner assembly, 6 affine sieve/expander,
7 CDCL/SMT, 9 NFS index calculus, 10 Mason–Stothers. Adjacent
but distinct: moonshot2/5/7 attack the same C19 existential
system classically (stochastic / meet-in-the-middle / clause
learning); this is amplitude amplification over that system,
plus a second prong (Hallgren) aimed at delta_class, where
moonshot9's classical index calculus died on complexity +
certification.

## The moonshot

Two prongs, one hardware assumption (fault-tolerant quantum
computer, FTQC):

1. **Grover (span gap).** C19: `X² = f(y)`, genus 18, span 5/6,
   missing functional `c5+c6=1`. A closing generator is a monic
   Mumford `u`, say deg `m=14`, coeffs in `[−3,3]` (box
   `7¹⁴ ≈ 6.8×10¹¹`, moonshot7's encoding), with `u | v²−f`.
   Build a reversible oracle for "`f mod u` is a square" and
   run amplitude amplification: `O(√(N/M))` oracle calls for
   `M` closing generators in the box, instead of enumerating
   `N`. Crucially, the output `(u, v)` is a **classically
   checkable certificate** — no trust in the quantum device,
   no formalisation of Grover needed for Lean consumption;
   the pair is verified exactly like any crack-lane hit.
   Same encoding applies to the t17/t18 gap-1 slices.
2. **Hallgren (delta_class).** Hallgren's algorithm computes
   the unit group and class group of a number field in quantum
   polynomial time in `log|D_K|` and degree. For the hard
   slices t17/t18/C19 (`n = 33/35/37`, `ln|D_K| ~ 165/178/190`),
   delta_class is currently GRH-conditional (BDDF deficits,
   Poitou formalisation owed); a Hallgren run would in
   principle read off `Cl(K_t)` and its 2-part directly,
   bypassing the explicit formula entirely — the quantum
   analogue of moonshot9's index calculus, but polynomial
   rather than `L(1/2) ~ 10¹³`.

## Cheap test (run here, python3, seconds, EXIT:0)

1. **Grover prong: quadratic speedup, astronomical constant.**
   `N = 7¹⁴ = 678,223,072,849` (39.3 bits). Iterations
   `(π/4)√(N/M)`: `6.5×10⁵` (M=1), `3.2×10⁵` (M=4),
   `1.6×10⁵` (M=16). But each oracle call is moonshot7's
   arithmetic circuit made reversible: 465 multipliers at
   honest 25–50-bit widths, order `2b²` gates per multiplier,
   ×2 for uncomputation ⇒ `~1.2×10⁶–4.7×10⁶` logical gates
   per oracle call (adders excluded, so this is a floor).
   Total: **`~7.5×10¹¹–3.0×10¹²` logical gates**, at logical
   error rates `≪10⁻¹²` per gate — i.e. deep surface-code
   fault tolerance, physical-qubit overhead orders of
   magnitude beyond the few-hundred logical qubits of state.
   No existing or announced machine is within many orders of
   magnitude of `10¹²` fault-tolerant logical gates. And the
   speedup bought is only quadratic over a box whose classical
   norm-screen enumeration is already the banked route; worse,
   if the box contains **zero** closing generators (larger
   `m`/box needed — not excluded), Grover returns nothing and
   proves nothing beyond the box, the same incompleteness as
   moonshot7's truncated encoding. `M` must also be estimated
   (amplitude estimation) to set the iteration count.
2. **Hallgren prong: polynomial in theory, uncertifiable in
   practice.** Register scale is not the blocker: `log₂|D_K| =
   238/257/274` bits for t17/t18/C19, so state registers are
   thousands of logical qubits at honest precision — large
   but not absurd *for an FTQC that does not exist*. The
   decisive blocker is the same one that killed moonshot9:
   **certification**. A Hallgren output (claimed `Cl(K_t)`
   structure, generators, relations) is a probabilistic
   quantum computation result; verifying *completeness*
   classically — that the claimed relations are all of them,
   i.e. that the factor base generates — still requires
   either Bach's bound `12(ln|D|)² = 326700/380208/433200`
   prime ideals (GRH, the label we are trying to remove) or
   Minkowski-scale enumeration (`log₁₀ ~ 35.8/38.7/41.3`), or
   an analytic class-number/regulator input — which is
   BDDF/Poitou again. Unlike prong 1, there is no short
   classically checkable certificate, so even a magic FTQC
   oracle does not produce a Lean/LTS-consumable delta_class
   discharge without formalising Hallgren's correctness
   (quantum Fourier analysis over infrastructure, ideal
   arithmetic in superposition) — vastly larger than the
   Poitou formalisation it would replace.

## Verdict: KILLED (both prongs, for different reasons)

Prong 1 (Grover) is killed by hardware: `~10¹²` fault-tolerant
logical gates for a merely quadratic speedup over a box that
may not even contain the generator. Its one virtue — output
is a classical certificate — is noted for the record.
Prong 2 (Hallgren) is killed twice: no FTQC, and even with
one, no classically verifiable certificate, so the GRH label
cannot be discharged in Lean from its output; the
certification wall from moonshot9 is algorithm-independent.
Do not staff: no oracle circuit design, no resource-estimate
refinement. Revival conditions: (a) a fault-tolerant machine
demonstrating `≥10⁹` logical gates at `≤10⁻¹⁰` logical error
(revisit prong 1 pricing then, and only if the classical box
search has by then failed); (b) a classically verifiable
certificate scheme for quantum class-group computation
(revisit prong 2). Neither is on any roadmap relevant to H2.
Nothing here moves span, delta, or closes: H2 OPEN, C19 5/6,
delta_paid=0, closes=0.

## Friction footer

- Friction: moonshots 8/11/12 were not on disk at writing, so
  distinctness vs those lanes is by grep over what existed,
  not inspection; parent should eyeball 8/11/12 vs this lane
  (quantum Grover/Hallgren) when they land.
- Friction: oracle gate count is an order-of-magnitude floor
  (multiplier-dominated, adders/Toffoli decomposition/surface-
  code overhead excluded); the kill margin is ~6+ orders, so
  refinement cannot revive it, but the number should not be
  quoted as a tight resource estimate.
- Rule candidate: moonshot briefs should name which sibling
  moonshot files existed at dispatch (same candidate as
  moonshot7's footer — second occurrence, worth adopting).
