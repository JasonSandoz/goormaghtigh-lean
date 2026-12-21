# swarm108 — t17 enlarged-Gamma cond2 vacuity feasibility

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA by author;
exact F2 + integer arithmetic, timeouts ≤300s (both checks ~2s,
EXIT:0). Same question as C13/t15 (`drafts/orbit_cond2.py`,
swarm103/105/107): with Gamma enlarged beyond <D0> by all known
rational divisor classes, is cond2 vacuous, i.e. pi2(Gamma) =
im(sigma) as sets, q uncomputed? **Answer at t17: NO — not yet.
Span is 4/5, pi2 is a proper half of im(sigma); exactly one more
independent generator is missing, and the iso gate blocks quoting
even a full-span result until discharged.** H2 OPEN;
`delta_paid=0`, `closes=0`.

## 0. Correction to the brief's provenance

The reported span 4/5 is **correct as a number, wrong as to
source**: it is not crack19. crack19 (ternary u, deg 5..12) and
crack20 (sparse u to genus) both left t17 at 3/5 (crack20 header
Result block: "t17/t18: no raising hit"; crack21 header context
line still quotes t17 3/5 after crack20). The raising hit is
**crack21** (dense ternary u, deg 13..16; header Result block,
EXIT:0, 81.6s): u = [1,0,-1,0,1,0,-1,0,1,1,-1,-1,1,1,-1,-1,1]
(deg 16, irreducible), v = [3,2,-2,-2,0,0,-2,-2,2,4,0,-4,0,2,-2,-4],
kernel coords [1,1,0,0,1], span 3->4 of kerDim 5. No RESULT log
file for crack19/20/21 exists in drafts/ — verdicts live in script
header Result blocks (see friction footer).

## 1. Recomputation (this slot, from tree data only)

Inputs: `drafts/t17_selmer_fast_v3.json` (sha256
`7c4f7f18f98d12ada29b63b87712fd05d5e5925baeb601dda063ae1268808769`),
`drafts/orbit_coords.py` machinery (LocalRing dyadic log +
exported `sigmaPairingMatrix`; no CAS, no nfhilbert), crack21
u/v above. Calibrations asserted in-run: `sigmaMatrix ==
sigmaPairingMatrix * kernelBasis`; ker(Aamb) ⊆ ker(P) (pairing
well-defined); delta(D0) = -z reproduces exported
`d0Coords = [1,0,1,0,0]` and `sigmaD0` exactly; every orbit
divisor identity Phi_d | v^2 - f_17 re-verified exactly
(`verify_orbit_divisor`); ambiguity dim 0 for every coordinate
below (kerSigmaDim = 0, so coords are unique, not cosets).
crack21 hit re-verified independently: exact division
v^2 - f_17 ≡ 0 (mod u) over Z (remainder []), and coords
recomputed from delta = rev(u) (deg 16 even) via the local-log
route = [1,1,0,0,1], matching the header quote.

Known generators and kernel coords (F2^5, exported kernel basis):

| generator | source | coords |
|---|---|---|
| D0 | export / delta=-z | [1,0,1,0,0] |
| D3 (A, phi=2) | orbit | [1,0,0,0,0] |
| D11 (A, phi=10) | orbit | [1,1,0,0,0] |
| D31 (B, phi=30) | orbit | [1,0,1,0,0] (= D0, non-basis) |
| D33 (A, phi=20) | orbit | [1,1,1,0,0] (non-basis) |
| crack21 deg-16 | crack21 header, re-verified | [1,1,0,0,1] |

Span/pi2/im-sigma (enumerated as explicit sets):

- span rank **4 / kerDim 5** (basis e.g. D0, D3, D11, crack21);
  |span| = 16. Orbit-only span was 3/5; crack21 supplies the
  fourth direction. Every known generator has 4th coordinate 0,
  and rank 4 in F2^5, so **span = {x : x_4 = 0} exactly**;
  quotient F2^5/span has the single nontrivial coset rep
  [0,0,0,1,0].
- rank sigma = 5 = kerDim (kerSigmaDim = 0, cond1 = true in
  export; cond1 automatic, enlargement irrelevant to it).
- |im sigma| = 32; |pi2(Gamma_enlarged)| = 16;
  pi2 ⊊ im sigma, **|im sigma \ pi2| = 16** elements a q-set
  would still have to exclude. (Old Gamma=<D0>: |pi2| = 2,
  30 exclusions — the vacuity screen's t17 row. Enlargement
  halves the exclusion set; it does not delete it.)
- Therefore tag `im_eq_pi2Gamma_enlarged` is **not available**
  at t17 today, and no generator/bridge row may be staffed for
  it (swarm105 §2 refusal: span not full — correctly refused).

## 2. Exact missing artefacts (both required, neither sufficient)

1. **One more rational divisor class** on C_17 whose kernel
   coords lie outside the current span — equivalently, by §1,
   coords with **4th coordinate = 1** (any values elsewhere).
   Certificate shape, as for crack21: Mumford (u, v) with exact
   u | v^2 - f_17 over Z, coords recomputed via local log +
   pairing matrix, ambiguity dim 0. That single hit makes
   span 5/5, |pi2| = |im sigma| = 32, cond2 vacuous relative
   to the computed kernel.
2. **Iso discharge.** t17 export carries isoUsed = 2,
   kerDimUpper = 7 ≠ kerDim = 5. `orbit_cond2.py` asserts
   isoUsed = 0 and kerDim = kerDimUpper for C13/t15; t17 fails
   both, so even a 5/5 span is not quotable as a cond2 row
   until the iso-completion rows are replaced by exact rows
   (Route A, `drafts/iso_routeA_t16t17_plan.md`, t17 budget
   27+36 ≤ 63 tests, one CAS slot; `cond2_remaining_queue.md`
   §4 gate: no t17 diag/prod before Route A or written Route C)
   and cond1/kerDim are re-earned on the isoUsed=0 re-export.
   Note the direction of risk: true Selmer could be larger
   than the computed kernel (up to kerDimUpper 7), in which
   case full span in the computed kernel does not give
   pi2 = im(sigma_true).

## 3. Cheapest producers, in order

- **For (1): next unsearched Mumford box.** Searched and dead
  at t17: deg ≤4 boxes (mumford_gap), ternary deg 5..12
  (crack19), sparse/trinomial-quadrinomial to genus (crack20),
  dense ternary deg 13..16 (crack21, produced the 4th
  direction). Unsearched per crack21's own kill-criterion
  boundary: coefficients of magnitude ≥2 in deg 13..16 beyond
  crack20's sparse spaces, and non-ternary u generally
  (deg 17..18 ternary is non-reduced, m > g = 16 — usable as a
  divisor class only with the delta/reduction story stated,
  price separately). Cheapest next slot: a crack21-shaped
  light search (MITM simple-bad-root screen + norm filter +
  exact v reconstruction, ~80s at crack21 scale) over
  sparse quaternary u (coeffs in {-2..2}, bounded weight)
  deg 13..16, scored specifically on x_4 = 1; main prices the
  box before staffing. Absence in any such box proves nothing
  beyond the box.
- **For (2): iso Route A t17** as priced above (≤63 tests, one
  CAS slot, serialises with the halving lane; cheapest
  scheduling in a prod/Lean gap, t16 template first per
  `next_t16_t18_cond2.md`). This is owed on every t17 cond2
  route, vacuity or halving, so it is not wasted if (1) fails.
- **Fallback if (1) never lands:** q_computed halving at s=5
  with the enlarged Gamma — exclusion set is now 16 elements,
  not 30 — still iso-gated, N re-priced from t17's own diag
  (stale N=8170 banned, `cond2_remaining_queue.md` §3/§4).
  Do not staff halving before the (1) search and (2) discharge
  are decided; either could retire or reprice it.

## 4. Ceilings, whole

Finite F2 statement relative to the exported sigma / computed
(fake) Selmer kernel only. Labels: GRH-conditional ambient
(certifyResult = 0, delta_class owed — if true Selmer exceeds
the computed kernel, span fullness there gives neither rank
equality nor cond2), isoUsed = 2 / kerDimUpper = 7 (gate §2.2),
omittedModelBadPrimes = []. q not computed; no Y exists and
none may be fabricated. Saturation of the known generators,
independence in J(Q) ⊗ Q beyond delta-coords, Coleman
true-annihilator logs for the enlarged generators (incl.
Mumford reduction where phi(d) > g, e.g. D31 phi=30 > 16),
and any Lean bridge row are all still owed and untouched here.
Stage-1 / not true-Ann. Nothing here closes t17 or H2;
`delta_paid=0`, `closes=0`.

RESULT swarm108_t17_enlarged span=4/5 orbit_span=3/5 crack21_coords=[1,1,0,0,1]_reverified=1 span_eq_x4eq0=1 rank_sigma=5 im_sigma=32 pi2_enlarged=16 pi2_eq_im=0 exclusions_left=16 kerSigmaDim=0 cond1=1 isoUsed=2 kerDimUpper=7 certify=0 missing=one_generator_x4eq1+iso_discharge tag_im_eq_pi2Gamma_enlarged_available=0 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: the brief's "4/5 after crack19" provenance was
  wrong (crack21), and crack19/20/21 bank no RESULT log files —
  confirming span state meant reading three script headers and
  cross-checking their context lines against each other before
  trusting any of them. The recomputation itself was ~2s.
- Guessed: nothing in §1 (all recomputed/asserted in-run);
  §3 box choice (sparse quaternary deg 13..16) is judgement
  from crack21's stated unsearched boundary, unpriced.
- Rule that would help: every crack/search run banks its RESULT
  line in a file (or a dated findings block is mandatory in the
  header, as crack20/21 do and crack19 does not), and span
  claims in briefs cite the producing script + coords, not just
  the fraction — "4/5" without coords cannot be screened, and
  the x_4 = 1 characterisation of the missing direction is the
  actually staffable target.
