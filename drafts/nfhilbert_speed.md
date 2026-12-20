# nfhilbert speed at deg 13, ramified prime above 2 — why slow, alternatives

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Light GP toy at deg 5 only (§3).
Context: C7 Selmer export (`drafts/c7_selmer_export.gp`) local-rows
stage; last line of `drafts/pari_20261219_c7_selmer_v3.log` at
writing is `v=2 beta y0=2 span=2/6`, i.e. the v=2 beta search is
where wall time is going. Companion docs:
`drafts/idealstar_crosscheck_patch.md`,
`drafts/user_sigma_snippet_audit.md` §2–3, `drafts/sigma_export_patch.md`.

## 0. Headline

`nfhilbert` is not slow because of one expensive call; it is slow
because the exporters call it **thousands of times, each call
re-deriving the same wild-ramified local structure from scratch**,
when the mathematically sufficient data is a single
(2t+1)-dimensional F2 coordinate system at 𝔓₂ computed **once**.
`idealstar` + `ideallog` is that coordinate system; per-element
cost drops ~70–100× at deg 5 (§3), and bilinearity then makes
every pairing row an F2 dot product. Recommendation: promote
idealstar coordinates from cross-check to primary for the
*pairing arithmetic* (keep nfhilbert for a one-time Gram-matrix
calibration and spot checks), gated on the C7 structure timing
already specified in `idealstar_crosscheck_patch.md` §0.1.

## 1. Where the calls are (C7 counts)

- **Beta rows** (`rowfor`, c7 script line 47): one row =
  18 ambient gens × (#primes above v) `nfhilbert` calls. At v=2
  there is one prime (totally ramified, e=13, f=1), so 18 calls
  per candidate beta that passes `issquareQp`. The v=2 candidate
  list has ~340 entries; every square-class survivor that is
  tested costs a full 18-call row **even if it does not raise the
  span**, plus isotropy asserts `pairing(beta,betas[k])` (18 more
  calls each, line 298) on acceptance. Span target is only 6, but
  the search pays per candidate tried, not per row kept.
- **Sigma stage** (`sigStage`, lines 118–131): candidate pool
  18 ambient + 3 + 4t + 2t = 63 elements at t=7; full row per
  candidate against all 63 columns ⇒ up to ~63×63 ≈ 4000 calls,
  no symmetry exploitation (matrix is symmetric; diagonal is
  (α,−1)), early break only after rank 15 **and** past ambient.
- **Other places**: v=3, 17, P rows multiply by 3, 3, 4 primes
  above v respectively (`pairing` is a product over `prs`), and
  those primes include e=6, e=10, e=5 ramified factors — same
  wild/tame local machinery per factor.
- Scaling: C13 amb=45, pool ~45+3+52+26=126 ⇒ sigma alone up to
  ~16k calls at deg 25, e=25; C19 amb=52, pool ~169 ⇒ ~28k calls
  at deg 37, e=37 (matches audit §2 estimate). Per-call cost also
  grows with e (below), so total cost is superlinear in t twice
  over.

## 2. Why each call is expensive at deg 13, e=13

1. **Wild ramification.** 𝔓₂ is totally ramified of index
   e=2t−1=13 over Q₂, residue field F₂. The Hilbert symbol at a
   wild 2-adic prime is not a tame residue-field Legendre symbol;
   it is decided by the norm group of the quadratic extension
   K_𝔓(√β)/K_𝔓, equivalently by unit square classes in
   (1+𝔪)/(1+𝔪^{2e+1}) — precision exponent 2e+1=27 at C7
   (51 at C13, 75 at C19), modulus norm 2²⁷. PARI must solve /
   test a norm equation in a degree-26 extension of Q₂ (deg 13
   base, quadratic on top) essentially from scratch per call.
2. **No caching across calls.** `nfhilbert(nf,a,b,pr)` takes no
   precomputed local structure argument. Whatever it derives —
   uniformizer, residue system, local norm machinery, precision
   lifting — is re-derived for every (a,b) pair, although the
   prime, the field, and usually one of the two arguments (the
   18 gens; the pool elements) are fixed across thousands of
   calls. This is the single biggest structural waste: the local
   square-class group K_𝔓*/K_𝔓*² is a fixed F2-space of
   dimension 2t+1=15, and a pairing is a bilinear form on it;
   15 coordinates per element determine everything.
3. **Element size.** Arguments are not toy elements: ambient gens
   are `bnfsunit` S-unit generators and principal generators at
   S-primes (large coefficients in the power/integral basis),
   betas are `y0 − 1/z` with rational y0 of growing height from
   the candidate list, sigma pool includes `1+π₂^k`, `1+z^k`.
   Each call reduces these mod 𝔓^precision in degree 13; height
   growth in the candidate search makes later calls slower than
   early ones. (Deg-5 toy: big-coefficient element was *not*
   slower per call, §3 — so this is a secondary effect; the
   dominant term is 1+2.)
4. **GP-level multiplication.** All loops are interpreted GP;
   `rowfor`/`sigStage` also recompute `matrank` over growing
   matrices per candidate. Minor next to nfhilbert itself, but it
   means there is no vectorised batch path to fall back on.

## 3. Deg-5 toy timings (this session, light)

Field g=x⁵+4(x⁴+…+1) (t=3 toy), P2 e=5 f=1, GP 2.17.4 from the
Sage env (`~/miniforge3/envs/sage/bin/gp`; note version differs
from the 2.15.4 recorded for production runs — timings are
indicative, not a production benchmark):

- 1000 × `nfhilbert` at P2 (pool elements): **1007 ms** (~1 ms/call).
- 200 × `nfhilbert` with a 74-bit-coefficient unit argument:
  91 ms (~0.45 ms/call) — coefficient size is not the driver.
- `idealstar(nf, P2^11, 2, 2)` structure: **1 ms**,
  `cyc=[2,2,2,2,2,2]` (all even, 6=2t components as required).
- `ideallog` on non-unit elements errors (`elements not coprime
  in zlog_prk1`) — must strip π^v first, exactly as `coord2` in
  audit §2 does. With stripping, audit measured 1000 ideallog =
  7 ms vs 1000 nfhilbert = 505 ms at deg 5 (~70×).

Extrapolation warning: deg 5→13 is e 5→13, modulus norm
2¹¹→2²⁷. Per-call nfhilbert cost at C7 is unmeasured in isolation
(stage timing in the exporter will price it), but the v=2 beta
stage consuming minutes at span 2/6 with ≤18 calls per candidate
implies per-call cost in the 10²–10³ ms range at deg 13, i.e.
~100–1000× the deg-5 rate. That is consistent with wild-ramified
norm-equation cost growing fast in e, and it is why call-count
reduction, not micro-optimisation, is the fix.

## 4. Alternatives, ranked

### 4.1 idealstar coordinates as primary pairing arithmetic (recommended)

Compute `bid = idealstar(nf, 𝔓₂^{2e+1}, 2, 2)` once (early, per
crosscheck patch §0.2), `coord2(α) ∈ F2^{2t+1}` per element via
valuation parity + `ideallog(unit part) % 2`. Then:

- **Sigma stage**: ker Σ is read off the coord matrix of the
  kernel basis directly; no pairing matrix needed at all if
  coord2 is accepted as the σ coordinate map (that identification
  is the labelled B2a/Stoll-S1a theory field either way).
  Pool rank check = rank of coord matrix. Cost: ~63 ideallog
  calls + one structure computation, vs ~4000 nfhilbert.
- **Beta rows**: row entries are pairings (gen_j, β). With coords
  for gens and β and the Gram matrix G of the Hilbert pairing in
  coord basis, row = G·coord(β) contracted against gen coords —
  F2 linear algebra. G is calibrated **once per prime** from
  basis representatives (π₂ + idealstar gens): (2t+1)² = 225
  nfhilbert calls at C7, once, vs 18 per candidate forever.
  Same construction at v=3,17,P per prime above v (smaller e,
  cheaper; or keep nfhilbert there if stage timing shows those
  places are not the bottleneck — measure first).
- **Verification**: spot-check a random sample of rows against
  direct nfhilbert (say first accepted beta per place + d0 row),
  assert equality; export G and coord matrix so the verifier can
  recompute rows without trusting GP. This keeps an independent
  nfhilbert anchor in the certificate while removing it from the
  inner loop.
- Risk: idealstar structure cost at modulus norm 2²⁷ (C7) /
  2⁵¹ / 2⁷⁵ unmeasured; no catchable internal timeout (alarm +
  iferr trap, crosscheck patch §0.1). Hence the existing gate:
  C7 structure ≤60 s ⇒ enable C13; >300 s or failure ⇒ fall back
  to 4.2/4.3. Structure computed first, before expensive stages,
  so a hang costs ~nothing.

### 4.2 Bilinearity caching without idealstar (fallback, no new machinery)

Even staying with nfhilbert: fix a basis of test elements
spanning K_𝔓*/squares (pool already contains one: rank-15
augmented set). Precompute pairings of the 18 gens against the
15 basis elements once (270 calls); each candidate β then needs
only its 15 symbols against the basis to determine its full row
via the Gram matrix — barely better than 18. Real win is
elsewhere: (a) memoise `pairing` on (element-id, prime) pairs —
sigma matrix symmetric, compute upper triangle only, diagonal
via (α,−1); (b) drop per-acceptance isotropy asserts after the
first place (theory-guaranteed if beta construction is right;
keep one assert per place as a bug trap); (c) prefilter beta
candidates by a cheap necessary condition before the 18-call row
(e.g. norm/sign rows already computed, or coord2 if available).
Expected saving ~2–3×, not orders of magnitude. Use only if
idealstar structure fails its timing gate.

### 4.3 Hand-rolled local square-class coordinates (only if idealstar blows up)

Implement coord2 directly: valuation parity + unit part reduced
mod 𝔓^{2e+1}, against a precomputed F2 basis of
(1+𝔪)/(1+𝔪^{2e+1}) modulo squares, via log/exp or Artin–Hasse
series in the degree-13 local ring. One-time basis construction
is F2 linear algebra on 27×13 coefficient data; per element is
series arithmetic. This is reimplementing idealstar for the
specific totally-ramified, residue-F₂ case — feasible and
certificate-friendly (basis exported, verifier recomputes), but
new code with its own correctness surface. Staff only on
idealstar gate failure; do not build speculatively.

### 4.4 Local-norm reformulation per pair (not a speedup)

(α,β)_𝔓=1 iff α is a norm from K_𝔓(√β). Solving that norm
equation per pair is what nfhilbert already does; reformulating
in GP (e.g. via `nfelt...` norm equations or quadratic-extension
arithmetic) moves the same work into interpreted code. The only
norm-based win is fixing β and computing its norm-group
coordinates once — which is exactly 4.1/4.3. Do not pursue
per-pair norm solving.

### 4.5 Reduce candidate count (orthogonal, cheap)

The v=2 beta search tries candidates in list order until span 6.
With coords (4.1) each candidate is ~free, so this stops
mattering; without coords, order candidates by expected
independence (distinct y0 mod higher powers of 2 first) and cap
tries per span level with a logged RESULT token rather than
grinding. Also: beta span target 6 = dim Im δ₂; candidates from
known rational points / D0 multiples are guaranteed dependent —
exclude y0 giving β in span of previous betas by construction
where recognisable.

## 5. Decision summary

1. Keep current C7 run as the nfhilbert timing baseline; record
   per-stage ms when it lands (stage prints already in script;
   note gettime() reset trap — crosscheck patch §1 — use
   getwalltime() diffs in any new timing code).
2. Next exporter revision: idealstar structure early + coord2
   primary for sigma and beta rows at v=2, Gram calibration +
   spot-check asserts via nfhilbert, coords/G exported for the
   verifier. Gate C13/C19 enablement on C7 structure time per
   crosscheck patch §0.1 thresholds.
3. If idealstar structure >300 s at deg 13: fall back to 4.2
   (~2–3×) and staff 4.3; do not simply raise the export timeout
   and hope — C13/C19 call counts × per-call cost make that a
   losing bet.
4. Theory labelling unchanged: coord2 identification with
   K₂*/K₂*² and σ stays B2a/Stoll-S1a labelled; this is a
   computation-speed change, not a proof-strength change. Gram
   calibration via nfhilbert actually strengthens the audit trail
   (pairing values anchored to PARI's Hilbert symbol on a basis,
   extended by bilinearity — state that extension explicitly in
   the export flags).

## Friction footer

- Trouble: nfhilbert cost was budgeted from deg-5 toy rates
  (~0.5–1 ms/call) while deg-13 wild-ramified per-call cost is
  evidently 10²–10³× that; call counts (beta candidates × 18,
  sigma pool²) were in the scripts but never multiplied by a
  measured deg-13 per-call price before the run.
- Rule: exporter briefs state (a) total nfhilbert call count by
  stage as a formula in amb/t, (b) a measured per-call price at
  the target degree/e from a ≤20-call timing probe run before
  the full export, (c) the coord/Gram alternative and its gate.
  Timing code uses getwalltime(), never gettime() (reset trap).
  GP version used for any timing is recorded (2.17.4 Sage-env vs
  2.15.4 production discrepancy found this session).
- Expected effect: stage budgets become arithmetic before launch;
  a >10 min stage is a pre-registered decision, not a surprise
  discovered at span 2/6.
