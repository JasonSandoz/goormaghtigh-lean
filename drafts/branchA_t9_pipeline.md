# Branch A t=9 pipeline — Selmer (threshold 6) + Coleman p=5

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Uncommitted until walls finished.
Inputs: `drafts/branchA_t8_t9_field_data.md` (field data, computed),
`drafts/branchA_t6_pipeline.md` (3|t template),
`drafts/coleman_alt_prime_3divt.md` (p=5 disks/gates),
`drafts/known_points_table.md`, `drafts/stoll_bypass_design.md`,
`drafts/mw_generators_rank_gt1.md`.
No class number, Selmer dimension, or rank is claimed here;
all targets pre-registered.

## 0. Shape of the problem

- Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
  t=9: n=18, genus g=8, curve `x^2+x = y+...+y^17`,
  Exact-3/Chabauty threshold **dim Sel^(2) <= t-3 = 6**
  (= g-2), rank <= 6 for Coleman. #C(F_2)=3 (field draft §7).
- Field (field draft, computed): `K = Q[z]/(g18)`,
  `g18 = z^17 + 4(z^16+...+1)`, degree 17 (prime: no
  subfields), irreducible (mod 5 irreducible; Newton at 2),
  signature (1,8), unit rank 8, index 256 = 2^8,
  `d_K = 2^16 * 3^16 * 71 * 131 * 9311 * 32939 * 548201`,
  |d_K| ~ 4.4e30, root disc ~63.5, ramified
  {2,3,71,131,9311,32939,548201}, 2 totally ramified
  (e=17), disc(f_9) = disc(g18) exact. Basis
  1..z^8, z^9/2..z^16/2 (SymPy; PARI confirmation owed).
- Slack prior (assessment): ambient unit dim r1+r2 = 9,
  repo unit bound t-2 = 7, threshold 6 — exactly 1 above
  threshold, as at t=8. Not zero-slack like t=6 prose, but
  no room for a large ker psi either: ker must land <= 6
  from the matrix, and fake=true needs Cl[2]=0 certified
  (or ker psi = 0 by another route). Nothing estimates
  fake dim; first job is computing it.
- 3 is heavily ramified (v3(d_K)=16) BUT 3 does not divide
  the index, so Dedekind applies: decomposition at 3 is
  settled, (e,f) = (8,1),(9,1), two primes (field draft
  §5; wild correction +1 at the e=9 prime, PARI to
  confirm). This is the structural advantage over t=6,
  where 3 | index left c3 unknown: every dimension below
  is a concrete number, no symbolic c3.
- Dead ends not to retry: norm-only Thue (recorded,
  field draft §7); composite pullback is divisibility
  only. Descent or mixed-beta coupling is the route.

## 1. Normalisation declaration (pinned, same as C7/t6/t8)

Model `X^2 = 4f_9(y)+1`, X = 2x+1, f_9 = y+...+y^17.
Descent field K = Q[z]/(g18), theta = 1/z root of f_9,
delta([P-inf]) = y0 - theta, D0 = (y,x) = (0,0),
delta(D0) = -z mod squares, N(-z) = 4, N(-1-z) = 3,
N(-3-z) = 1 (field draft §6). Ambient: S-unit, D0 counted,
torsion not subtracted (N0-N6 as C7). J(Q)[2] = 0 expected
from f irreducible (theory bridge, labelled). Model-bad
primes = disc prime divisors {2,3,71,131,9311,32939,548201}
(269 lesson: include all disc primes in S; 3 is bad and
ramified, so no separate anchor prime is needed or added).

## 2. The S set and dimensions (all concrete)

Decomposition (field draft §5, Dedekind at odd primes):

    v        types (e,f)                          #primes
    2        (17,1)                               1
    3        (8,1),(9,1)                          2
    71       (2,1),(1,2),(1,6),(1,7)              4
    131      (2,1),(1,1),(1,2),(1,3),(1,4),(1,5)  6
    9311     (2,1),(1,1),(1,4),(1,10)             4
    32939    (2,1),(1,15)                         2
    548201   (2,1),(1,1),(1,3),(1,11)             4

    S_fin = {2, 3, 71, 131, 9311, 32939, 548201}
    |S_K| = 1+2+4+6+4+2+4 = 23
    dim U   = r1+r2 = 9
    dim U_S = 9 + 23 = 32
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]

No minimal-S variant: every prime in S is ramified/bad,
none is a removable anchor (contrast C7/t8 dropping 3).
Cross-check instead: enlarged-S audit only if ker = 7
(§5 marginal).

h_K unknown. If bnfcertify (quotient variant first,
|d_K| ~ 4.4e30, Minkowski ~6.2e9 is not the route) gives
h_K=1 or Cl[2]=0, ker obstruction vanishes and
fake=true. If Cl[2] != 0 the matrix measures fake dim
only, true dim = fake + dim ker psi, budget 6 - fake.
Do not assume h_K=1 in the export; GRH flags per artefact.
Stoll bypass (§6) consumes fake Selmer directly and is
robust to uncertified h_K — a reason to export the
sigma matrix regardless of certify outcome.

## 3. Ambient basis (32 generators, pinned order)

As C7/t6 (principal generators, triangular valuations),
existence conditional on h_K=1:

    a0       = -1
    a1..a8   = fundamental units (bnf.fu, expect 8)
    a9       = pi_{P2} := z^9/2  (pinned; v_{P2}(z)=2 since
               N(z)=-4, e=17, so v(z^9/2) = 18-17 = 1)
    a10..a31 = bnfisprincipal generators of remaining 22
               S-primes, idealprimedec order per prime,
               primes in S_fin order

Note: -1-z (N=3) is supported above 3; both primes
above 3 have f=1, so its valuations satisfy v1+v2 = 1
(norm valuation), i.e. exactly one of v1,v2 is 1 and
the other 0, provided -1-z is integral at 3 (it is:
z integral, so -1-z in O_K). So -1-z IS a single-prime
generator above 3 and can be pinned to whichever slot
idealprimedec order gives v=1, dropping one
bnfisprincipal call; record which slot in the export
and assert the valuation vector is a unit vector.
Do not guess the slot from e=8 vs e=9 — PARI decides.

Assertions: each bnfisprincipal exponent vector e = 0
(nonzero e = h_K != 1 or matching bug — stop, switch to
bnfsunit ambient, record Cl_S presentation); valuation
matrix of a9..a31 is identity on S_K; bnfsunit
cross-check agrees. Export coefficient rows in power
basis 1,z,...,z^16 (17 rationals), as C7. Integral basis
from nfinit must match field draft §3 (index 256)
before any of this is trusted.

D0 coordinates: (z) = P2^2, -z/a9^2 = -4/z^17
= 1/(1+z+...+z^16) =: u_D0, decompose via bnfisunit,
reduce mod 2: d0 = (torsion bit, 8 unit bits, 0,...,0)
in F2^32. Assertions: d0 != 0, d0 in ker M. Failure =
pipeline bug. Rank>=1 witness: -z non-square prime
search per C7 pattern (compute t=9 prime, do not import).

**Sigma matrix (export before first run, Stoll design):**
include `sigmaPairingMatrix` (ambient x ambient nfhilbert
pairings at the prime above 2) in the exporter from the
start; retrofitting after the Selmer run wastes the CAS
slot. Rank gate and ker sigma derivation per
`drafts/stoll_bypass_design.md`.

## 4. Norm matrix (8 x 32) and local rows (24)

Norm rows: sign, v2, v3, v71, v131, v9311, v32939,
v548201 mod 2, from exact norm(a_j). Expected rank 8:
a0 sign, a9 v2, f=1 generators above each odd prime
(every odd v has an f=1 prime, §2 table; at 3 both
primes have f=1). Norm kernel dim 24 expected.

Local rows (C7 derivation: odd v with c components,
norm surjective, rows c-1; v=2 totally ramified degree
17, rows t-1 = 8):

    v          components  rows
    2          1           8
    3          2           1
    71         4           3
    131        6           5
    9311       4           3
    32939      2           1
    548201     4           3
    inf        1           0 (in norm sign row)
    total local rows = 24

Pairing functionals and beta generation exactly as C7
(Cassels pairing, nfhilbert product, isotropy + span
targets 8/1/3/5/3/1/3, witnesses exported). Beta search
specifics: v=2 even integer y0, f_9(y0) a Q_2-square
(val 0, unit 1 mod 8), span target 8 is the largest
v=2 target so far in Branch A — widen y0 range
pre-registered, fallback rational y0 = a/2^k. Odd v:
Legendre f_9(y0) square mod v, avoid double-root
residue; at v=3 the mod-3 shadow (z-1)^8(z+1)^9 makes
the square test genuinely 3-adic, not just Legendre —
use Q_3-square test on f_9(y0) directly (only 1 row
needed at v=3, cheapest ramified-3 test in the family;
if the v=3 row cannot be produced here, t=6/12/15/18/21
v=3 rows are all in doubt).

## 5. Stacked matrix and pre-registered outcomes

    M = [ norm 8x32; local 24x32 ] square F2, 32x32
    rank(M) = 32 - dim Sel_fake  (pinned normalisation)

    ker <= 6  PASS: threshold met (rank >= 26). With h_K
              certified trivial: dim Sel <= 6, rank <= 6,
              Coleman p=5 step (§6) needs MW generators
              or Stoll. ker < 6 also pass; record exact
              dim, do not round to unit bound 7.
    ker = 7   MARGINAL: unit bound t-2 sharp. Selmer alone
              does not bound rank <= 6. Options in order:
              enlarged-S audit (rule out S omission),
              Coleman with rank exactly 7 = g-1
              (annihilator dim 1, 6 disk gates, no slack —
              weak), MW-sieve hybrid, 4-descent/Sha[2].
              Decide with data; do not re-run hoping.
    ker >= 8  STOP: contradicts unit bound 7 if
              normalisations match; diagnose beta span /
              pairing / v=3 row / S omission before any
              conclusion.
    d0 not in ker  STOP: pipeline bug.

Export: JSON schema v2 as general exporter, t=9,
ambientDim=32, fakeDim=ker dim as computed,
kerPsiDim/selmerDim/rank only as certified, sigma
matrix, kernel basis (needed for generator lift /
Stoll even if ker > 1), -1-z valuation check (§3).
F2KernelCert projection identities verified in Python
before Lean; 32x32 decide cost trivial by C13 45x45
standards (assessment). Generic verifier, not the
C7-hardcoded one.

## 6. Coleman p=5 disks (p=3 dead: bad reduction)

3 | t => p=3 bad reduction (deg gcd(g,g') mod 3 = 16),
Branch B p=3 design does not transfer. p=5 good
reduction, #C_9(F_5) = 7 (alt-prime draft §1; recomputed
light this session: affine disks (y,x) = (0,0), (0,4),
(1,1), (1,3), (2,1), (2,3), plus inf — most gates of any
3|t curve). Branch A endgame y%12=0 gives NO mod-5
restriction: all six affine disks can occur, genuine
multi-disk Chabauty at genus 8, Frobenius matrix 16x16.

Basis omega_i = y^i dy/(2x+1), i=0..7 (Sage basis half
ours, factor 2 a 5-adic unit, record in export).
Annihilator rows alpha = sum a_i omega_i from Coleman
log matrix of MW generators; rank <= 6 gives >= 2 rows.
Per disk (alt-prime draft §2):

- Known-point disks (0,0), (0,4)=(0,-1): centres
  rational, c0 = 0, parameter u = y, c1 = +-a0. Lead
  gate: **some annihilator row with v5(a0) = 0**.
- Other disks (1,1), (1,3), (2,1), (2,3): 2x0+1 mod 5
  in {3,2} (units), parameter u = y-y0, centre P*
  Hensel lift, no known rational point (known-points
  table: only (0,0),(0,-1),inf). Lead gate per disk:
  **some row with v5(c0) = 0**, c0 = int_{(0,0)}^{P*}
  alpha, genuine Coleman integrals via Sage.
- Inf disk: basepoint only, no data.
- Gate failure continuation: more rows if rank slack;
  subdisk refinement mod 25/125 (cap in export); MW
  sieve at auxiliary prime. No silent prime switch;
  p=2 Exact-3 fallback carries its data problem
  (no Sage, Magma/formal-group).

Precision/export: as t6 §6 (5^prec modulus, guard
digits, ortho_mod, minor prime to 5, rows labelled
mod-5^prec reductions, P* coordinates, stability at
prec+4, F_alpha((0,-1)) = 0 and c1 = +-a0 checks,
Python verifier from exported integers only).

**Critical gate (same as t6/t8):** annihilator rows need
explicit MW generators spanning J(Q) (x) Q, rank r <= 6,
not just the Selmer bound. Known points give only D0.
Parity (CT design): r = s mod 2 up to Sha-div term, so
s-1 independent classes force r = s; search target is
s-1 extra classes, not s. Alternatives in order:
(1) Stoll bypass with Gamma=<D0> — annihilator rows
need only annihilate log D0, consumes fake Selmer +
sigma matrix, no generator search; cond1/cond2 finite
checks from export. (2) Descent/Mumford generator
search against Selmer kernel basis. Selmer first,
Coleman spend only if ker <= 6 (or ker = 7 marginal
decision taken), and Sage genus-8 p=5 scaling measured
at t=6 (genus 5) before promising t=9.

Lean consumed form: p5 bridge (checked EXIT:0) with
disk list {(0,0),(0,4),(1,1),(1,3),(2,1),(2,3)},
lead_spec per disk (not 5 | a0 known-point form;
not 5 | c0 other form), tail factor per disk type,
disk membership by mod-5 finite enumeration preferred.
Assembly: rank+2 <= 8 -> cert -> CurveSol 9 -> False;
slice y%12=0, y>2000 only excludes centres and inf.

## 7. Order of operations (main agent, serialized CAS)

Queue position: behind C13 certify, C7 export, t=8 pilot
(3 unramified, easier), and t=6 (cheapest 3|t, settles
v=3-row and p=5 feasibility at genus 5). t=9 ker outcome
prior shifts with t=6/t=8 results; do not jump queue
unless both pass cleanly.

1. nfinit(g18): confirm d_K, index 256, sign [1,8],
   basis vs field draft §3. idealprimedec at all
   ramified primes: confirm §2 table, esp. 3: (8,1),(9,1)
   and different exponents.
2. bnfinit(g18): clgp, fu count 8, tu, reg. GRH-labelled.
   Gate: clgp trivial? If not, record Cl[2] rank;
   pipeline continues as fake-dim measurement (§2).
3. bnfcertify quotient variant first, pre-registered
   timebox; expiry -> fake-dim export + Stoll, no silent
   GRH upgrade. Full certify only if quotient inconclusive
   and queue allows.
4. Ambient + D0 + norm matrix (§§3-4) with assertions,
   incl. -1-z unit-vector valuation check above 3 and sigma matrix.
5. Beta spans + pairing rows (§4), isotropy checks;
   v=2 span 8 and v=3 Q_3-square test are the risks.
6. Stack M, rank/ker vs §5 outcomes, export JSON +
   generic Python verifier (projection identities).
7. Sage (once installed, t=6 scaling measured): genus-8
   p=5 probe — D0 log, a0 gate, four c0 gates — labelled
   partial until MW span / Stoll conditions certified.
8. Only then Lean instantiation (F2KernelCert 32x32 +
   p5 bridge disk data §6).

Every PARI script: header tool/version/flags, quit;,
timeout, tee log, RESULT line, exploratory-then-canonical
threshold pattern (export before threshold assertion so
a marginal ker still yields the matrix). One heavy CAS
at a time.

## 8. What t=9 proves for 3|t generally

t=9 is the first 3|t curve with fully concrete dims
(Dedekind at 3) and the most p=5 gates (6). If ker <= 6
and gates pass: template scales to t=12 (Exact-3-shaped
at p=5, 2 gates — easier), 15, 18, 21 modulo genus
scaling. If ker = 7: unit-bound-sharp marginal is the
Branch A norm, not a t=6 accident — marginal machinery
(enlarged-S / sieve / 4-descent) becomes critical path
for all 13 curves. If v=3 row or p=5 c0 gates fail
here despite t=6 passing, genus scaling is the blocker;
escalate once with t=6+t=9 evidence.

## Friction footer

- Slowed by: -1-z pinning above ramified 3 (§3) — first
  draft used sum e_i v_i = 1 (wrong; norm valuation is
  sum f_i v_i = 1), caught on re-read; with f=1,1 the
  anchor is a clean single-prime generator. Disk table
  recomputed light to confirm model convention
  (x^2+x = y+...+y^17, not R_{2t}).
- Guessed: beta target at v=3 (c-1 = 1) assumes norm
  surjectivity at ramified 3 as at odd unramified v —
  theory bridge B2a, flagged §4; bnfcertify cost at
  |d_K| ~ 4.4e30 unmeasured, quotient-first is prior.
- Rule that would help: pipeline briefs should state
  anchor valuation equations as sum f_i v_i = v_p(N)
  (residue degrees, not ramification indices) — e/f
  confusion is silent and flips pinning decisions.
