# swarm119 moonshot158 (swarm117 series) — Wilsonian renormalization group / Kadanoff block-spin coarse-graining of prime screens for the missing generator

Status: **KILLED** (cheap exact test + CRT factorization argument).
No Lean/GHA/git. delta_paid=0, closes=0. Nothing here touches
saturation, cond2, Coleman fusion, or delta_class.

## Distinctness

Checked titles of swarm117 moonshots 1–157 (157 not yet present at read
time; 155 a TBD title, 156 title-only) and grep for
renormalization/Kadanoff/Wilsonian/block-spin over moonshots and
theories/theories2 (B1–B50): no hit. Nearest neighbours are different
mechanisms: 36 TDA/persistent homology (shape of a point cloud),
68 homogeneous-dynamics equidistribution, 92 wavelet multiresolution
search (basis change on the box, not prime-scale flow),
109 Rauzy/interval-exchange renormalization (a specific dynamical
renormalization on a translation surface — not Wilsonian
coarse-graining of screens), 116 Szemerédi regularity/graphon limit,
123 thermodynamic formalism/Ruelle operator, 137 Bakry–Émery mixing.
This lane is specifically: block primes by scale, integrate out a
block, read off a running coupling and its fixed point / relevant
directions.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim): t12 6/7,
t17 4/5, t18 10/11, C19 5/6. A missing generator should have a Mumford
representative `u` somewhere in a coefficient box; prime screens
(local solvability mod p) kill most candidates. Wilsonian hope: group
primes into dyadic scale blocks `[2^k, 2^{k+1})`, define a block spin
= survivor density of the block, and a running coupling
`K_k = -sum_{p in block k} log rho_p` (rho_p = local-good density).
If the screen system had a scale-invariant fixed point, `K_k` per unit
log-scale would settle, the relevant eigen-direction of the linearized
flow would point at the surviving coset/coordinate pattern, and
extrapolating the flow to infinite scale would predict whether a
non-known survivor must exist (relevant) or cannot (irrelevant) —
a generator producer / saturation certificate from universality.

## Cheap exact test (degree-2 local screens, p <= 61)

Exact enumeration, reusing `drafts/crack4.py:remainder_mod_quad`
(`f_t mod (y^2+ay+b) = Ay+B` over Z). `(a,b) mod p` is locally good iff
some `(c,d) mod p` satisfies `A = 2cd - a c^2`, `B = d^2 - b c^2 (mod p)`.
rho_p = |good|/p^2 computed exactly for p <= 61 at t = 12, 17, 18, 19
(C19 read as t=19 slice). Block couplings `K_k`:

| block | t12 K | t17 K | t18 K | t19 K | K/#primes range |
|---|---|---|---|---|---|
| [2,4)   | 0.000 | 0.405 | 0.118 | 1.099 | 0.000–0.549 |
| [4,8)   | 0.952 | 1.812 | 1.171 | 1.448 | 0.476–0.906 |
| [8,16)  | 1.436 | 1.908 | 1.129 | 1.789 | 0.565–0.954 |
| [16,32) | 4.590 | 4.181 | 3.713 | 4.280 | 0.743–0.918 |
| [32,64) | 5.725 | 6.717 | 5.992 | 6.400 | 0.818–0.960 |

Sample rho_p (t17): 1, .667, .320, .510, .339, .438, .419, .424,
.546, .362, .436, .347, .371, .457, .381, .391, .363, .380 for
p = 2..61. No fixed point: `K_k` grows with block prime count
(~2^k/k primes, each contributing `-log rho_p ~ 0.85`), so per
log-scale `K_k/log 2` runs 0.59 -> 2.61 -> 2.75 -> 6.03 -> 9.69 (t17)
— divergent, not scale-invariant. Normalizing per prime instead gives
a jittery mean kill rate (0.20 -> 0.91 -> 0.95 -> 0.84 -> 0.96 at t17;
t12 starts at exactly 0 because rho_2 = rho_3 = 1) with no monotone
flow, no universal value across slices, and no eigen-direction: it is
one scalar per block, and the "relevant operator" would have to be
invented from coordinate-resolved data the block spin threw away.

## Why it is dead in principle, not just numerically

1. **CRT: there is no inter-prime coupling to renormalize.** Local
   screens at distinct primes act on independent CRT coordinates of
   `(a,b)`. Verified exactly at M = 2*3*5*7 = 210: joint good count
   over `(Z/210)^2` is 17028 / 4800 / 12160 / 3456 (t12/17/18/19),
   density 0.386122 / 0.108844 / 0.275737 / 0.078367, in each case
   *exactly* `prod rho_p` (joint count = product of per-prime good
   counts). Block-spin coarse-graining of a product measure is a
   product measure: the RG transformation is the identity on the only
   thing that matters (the density product = the ordinary sieve
   already in use). Wilsonian RG earns its keep when integrating out
   a scale *generates* new interactions; here it provably generates
   none. Finite-box deviations from the product are boundary effects
   of the box, not interactions, and shrink relative to volume.
2. **Wrong observable.** Even a perfect flow predicts a survivor
   *density*, i.e. an expected count in a box. The gap is a span
   statement in `F_2^{kerDim}`: produce a class outside the known
   span or prove saturation. A density cannot name a `u`, cannot
   distinguish known-orbit survivors from a missing one, and the
   degree-2 survivors are already known exactly (cyclotomic
   `(±1,1)`/`(1,1)`, cf. moonshot152). Extrapolation to infinite
   scale is exactly the sieve-density heuristic, already known to sit
   orders of magnitude above the `< 1` new-survivor threshold.
3. **No scale separation in the real problem.** Representatives may
   need Mumford degree up to `g = t-1` (t9's D1 had degree 8); the
   "lattice" being coarse-grained would be `(2B+1)^g` with screens
   whose rho_p -> ~0.4-ish per prime, so every block is strongly
   killing and there is no critical surface to sit on — RG without a
   critical point is just bookkeeping.

Residual value: the exact rho_p table (p <= 61, four gap slices) as a
sieve-density reference; it confirms per-prime kill rates ~0.82–0.96
nats at large p with slice-specific small-p anomalies (rho_2 = 1
everywhere; rho_3 = 1 at t12, 1/3 at t19). Do not dispatch follow-ups.

## Friction footer

- Friction: moonshot numbering still racy (155 TBD, 156 title-only,
  157 absent at read time) — distinctness rests on titles + keyword
  grep, with in-flight lanes unknowable. Smallest fix already in
  force: title line first; lanes that skip it (155) are the residue.
- Friction: first CRT cross-check formula in the test script was
  wrong (`prod len(good_p)*(M/p)^2`); the density comparison
  (`joint/M^2` vs `prod rho_p`, exact to 6dp, and joint = prod of
  good counts) is the correct invariant and is what is quoted above.
  Caught by sanity-checking magnitudes before writing — keep doing
  that; do not quote script intermediates unverified.
- Friction: none in tooling; `crack4.py` helpers imported cleanly,
  whole test ~11 s.
