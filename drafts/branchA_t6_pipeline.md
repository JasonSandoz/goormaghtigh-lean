# Branch A t=6 pipeline — Selmer (threshold 3, zero slack) + Coleman p=5

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS. Uncommitted until walls finished.
Inputs: `drafts/branchA_t6_field_data.md` (field data, computed),
`drafts/branchA_t8_selmer_pipeline.md` (template),
`drafts/coleman_alt_prime_3divt.md` (p=5 disks/gates),
`drafts/branchA_pipeline_generalization.md` (order/gates).
No class number, Selmer dimension, or rank is claimed here;
all targets pre-registered.

## 0. Why t=6 is the 3|t pilot, and why it is zero-slack

- Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
  t=6: n=12, genus g=5, curve `x^2+x = f_6(y)`,
  `f_6 = y+...+y^11`, Exact-3/Chabauty threshold
  **dim Sel^(2) <= t-3 = 3** (= g-2), rank <= 3 for Coleman.
- Field (t6 field draft, computed): `K = Q[z]/(g12)`,
  `g12 = z^11 + 4(z^10+...+1)`, degree 11, irreducible
  (mod 7/13 irreducible; Newton at 2), signature (1,5),
  unit rank 5, index 96 = 2^5*3,
  `d_K = -2^10 * 3^9 * 47 * 8995391`, |d_K| ~ 8.5e15,
  ramified {2,3,47,8995391}, 2 totally ramified (e=11),
  disc(f_6) = disc(g12) exact. Smallest Branch A field;
  nfinit/bnfinit/bnfcertify plausibly seconds (assessment,
  C7 precedent) — cheapest Selmer computation in Branch A.
- **Zero slack, stated plainly:** ambient unit dim
  r1+r2 = 6, repo unit bound t-2 = 4, threshold 3. Repo
  prose claims unit Selmer dim = 3 already (UNVERIFIED,
  t6 field draft §7), i.e. the unit part alone saturates
  the threshold and any Cl_{K,S}[2]/Sha[2] contribution
  breaks Exact-3. Unlike Branch B (slack 3/7/10) there is
  no room: ker must come out <= 3 from the matrix itself,
  and h_K must certify trivial (or ker psi = 0 by another
  route) for fake = true. First job is recomputing the
  fake/unit dimension, not assuming prose 3.
- 3 is ramified (v3(d_K)=9, 3 | index): no Branch B local
  template at 3, decomposition of 3 not yet computed
  (t6 field draft §5). This is the structural unknown;
  everything below is symbolic in c3 = #primes above 3
  until `idealprimedec(nf,3)` lands.

## 1. Normalisation declaration (pinned, same as C7/t8)

Model `X^2 = 4f_6(y)+1`, X = 2x+1. Descent field
K = Q[z]/(g12), theta = 1/z root of f_6,
delta([P-inf]) = y0 - theta, D0 = (y,x) = (0,0),
delta(D0) = -z mod squares, N(-z) = 4, N(-1-z) = 3,
N(-3-z) = 1 (field draft §6). Ambient: S-unit, D0 counted,
torsion not subtracted (N0-N6 as C7). J(Q)[2] = 0 expected
from f irreducible (theory bridge, labelled). Model-bad
primes = disc prime divisors {2,3,47,8995391} (269 lesson:
include all disc primes in S; here 3 is bad and ramified,
so no separate anchor prime is needed or added).

## 2. The S set and dimensions

Decomposition (field draft §5): 2: (11,1) one prime;
47: (2,1),(1,1),(1,8) three primes; 8995391:
(2,1),(1,2),(1,7) three primes; 3: c3 primes, (e,f)
unknown, Dedekind invalid (3 | index), PARI owed.

    S_fin = {2, 3, 47, 8995391}, S = S_fin + {inf}
    |S_K| = 1 + c3 + 3 + 3 = 7 + c3
    dim U   = r1+r2 = 6
    dim U_S = 6 + 7 + c3 = 13 + c3     (est. 14-16 if c3 in 1..3)
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]

No minimal-S variant: every prime in S is ramified/bad,
none is a removable anchor (contrast C7/t8 dropping 3).
Cross-check instead: enlarged-S audit only if ker = 4
(§5 marginal), per generalization §2 step 5.

h_K unknown (prose h_K=1 unverified). If bnfcertify gives
h_K=1, Cl[2]=0, ker psi=0, fake=true. If Cl[2] != 0 the
matrix measures fake dim only and true dim =
fake + dim ker psi with budget 3 - fake — at zero slack
any fake >= 3 with Cl[2] != 0 is likely fatal to the
Exact-3 route at t=6 (4-descent/sieve fallback, §5).
Do not assume h_K=1 in the export; GRH flags per artefact.

## 3. Ambient basis (13+c3 generators, pinned order)

As C7/t8 (principal generators, triangular valuations),
existence conditional on h_K=1:

    a0       = -1
    a1..a5   = fundamental units (bnf.fu, expect 5)
    a6       = pi_{P2} := z^6/2  (pinned; v_{P2}(z)=2 since
               N(z)=-4, e=11, so v(z^6/2) = 12-11 = 1)
    a7..     = bnfisprincipal generators of remaining
               6+c3 S-primes, idealprimedec order per prime,
               primes in S_fin order

Note: -1-z (N=3) is supported above 3 but, decomposition
unknown, is NOT pinned as a single-prime generator
(contrast t8 pi_{3,1}); use it as a valuation cross-check
once c3 types land: its valuation vector above 3 must
satisfy sum f_i v_i = 1. If some prime above 3 has f=1
and v=1 there, pin -1-z to that slot and drop one
bnfisprincipal call; record either way in export.

Assertions: each bnfisprincipal exponent vector e = 0
(nonzero e = h_K != 1 or matching bug — stop, switch to
bnfsunit ambient, record Cl_S presentation); valuation
matrix of a6.. is identity on S_K; bnfsunit cross-check
agrees. Export coefficient rows in power basis
1,z,...,z^10 (11 rationals), as C7. Integral basis from
nfinit must match field draft §3 (index 96) before any
of this is trusted.

D0 coordinates: (z) = P2^2, -z/a6^2 = -4/z^11
= 1/(1+z+...+z^10) =: u_D0, decompose via bnfisunit,
reduce mod 2: d0 = (torsion bit, 5 unit bits, 0,...,0)
in F2^(13+c3). Assertions: d0 != 0, d0 in ker M.
Failure = pipeline bug. Rank>=1 witness: -z non-square
prime search per C7 pattern (29/19/11 at t=7/13/19;
compute t=6 prime, do not import).

## 4. Norm matrix (5 x (13+c3)) and local rows (8+c3)

Norm rows: sign, v2, v3, v47, v8995391 mod 2, from exact
norm(a_j). Expected rank 5: a0 sign, a6 v2, f=1 generators
above 47 and 8995391, and v3 row via -1-z (N=3, odd
valuation sum) even if no f=1 prime above 3 exists.
Norm kernel dim 8+c3 expected.

Local rows (C7 §5 derivation: odd v with c components,
norm surjective, rows c-1; v=2 totally ramified degree
11, rows t-1 = 5):

    v          components  rows
    2          1           5
    3          c3          c3-1   (0 rows if c3=1)
    47         3           2
    8995391    3           2
    inf        1           0 (in norm sign row)
    total local rows = 8 + c3

Pairing functionals and beta generation exactly as C7
§5.1-5.2 (nfhilbert product, isotropy + span targets
5/(c3-1)/2/2, witnesses exported). Beta search specifics:
v=2 even integer y0, f_6(y0) a Q_2-square (val 0, unit
1 mod 8); odd v: Legendre f_6(y0) square mod v, avoid
double-root residue (inverse of squared-factor root of
g12 mod v; at v=3 the mod-3 shadow (z-1)^2(z+1)^3(z^2+1)^3
makes double-root avoidance and the square test genuinely
3-adic, not just Legendre — use Q_3-square test on
f_6(y0) directly, y0 range widened pre-registered).
Span short at v=2 (target 5) or v=3 is the likeliest
search failure — fallback rational y0 = a/p^k, then
conjugate-pair divisors flagged as extra theory.

## 5. Stacked matrix and pre-registered outcomes

    M = [ norm 5x(13+c3); local (8+c3)x(13+c3) ] square F2
    rank(M) = (13+c3) - dim Sel_fake  (pinned normalisation)

    ker <= 3  PASS: threshold met (rank >= 10+c3). With
              h_K certified trivial: dim Sel <= 3, rank <= 3,
              Coleman p=5 step (§6) needs MW generators.
              ker < 3 also pass; record exact dim, do not
              round up to prose 3.
    ker = 4   MARGINAL: unit bound t-2 sharp, zero slack
              exhausted. Selmer alone does not bound
              rank <= 3. Options in order: enlarged-S audit
              (rule out S omission), Coleman with rank
              exactly 4 = g-1 (annihilator dim 1, lead
              gates still possible, no slack), MW-sieve
              hybrid, 4-descent/Sha[2] analysis. Decide
              with data; do not re-run hoping.
    ker >= 5  STOP: contradicts unit bound 4 if
              normalisations match; diagnose beta span /
              pairing / 3-adic local rows / S omission
              before any conclusion. Prime suspect at t=6
              is the v=3 local condition (no template).
    d0 not in ker  STOP: pipeline bug.

Export: JSON as C7 §8 with t=6, ambientDim=13+c3,
fakeDim=ker dim as computed, kerPsiDim/selmerDim/rank
only as certified, c3 and 3-decomposition types recorded
verbatim. F2KernelCert projection identities verified in
Python before Lean; matrix <= 16x16, decide cost trivial
by C13 45x45 standards (assessment).

## 6. Coleman p=5 disks (p=3 dead: bad reduction)

3 | t => p=3 bad reduction (deg gcd(g,g') mod 3 = 10),
Branch B p=3 design does not transfer. p=5 good
reduction, #C_6(F_5) = 4 (alt-prime draft §1, sympy
exact): affine disks (y,x) = (0,0), (0,4), (1,2), plus
inf. Branch A endgame y%12=0 gives NO mod-5 restriction:
all three affine disks can occur, genuine multi-disk
Chabauty, but only 3 gates at genus 5 — cheapest 3|t
Coleman probe, Frobenius matrix 10x10.

Basis omega_i = y^i dy/(2x+1), i=0..4 (Sage basis half
ours, factor 2 a 5-adic unit, record in export).
Annihilator rows alpha = sum a_i omega_i from Coleman
log matrix of MW generators; rank <= 3 gives >= 2 rows.
F_alpha(P) = int_inf^P alpha vanishes at rational points
given rank input. Per disk (alt-prime draft §2):

- Known-point disks (0,0), (0,4)=(0,-1): centres rational,
  c0 = 0, parameter u = y, c1 = +-a0. Lead gate:
  **some annihilator row with v5(a0) = 0**. Then only
  zero in disk is centre; endgame y > 2000 excluded.
- Ramified disk (1,2): x0=2, 2x0+1 = 0 mod 5, parameter
  u = x-2, f_6'(1) = 1 mod 5 (unit), centre P* Hensel
  lift, no known rational point (recheck known-points
  list on import). Lead gate: **some row with
  v5(c0) = 0**, c0 = int_{(0,0)}^{P*} alpha, genuine
  Coleman integral via Sage coleman_integral.
- Inf disk: basepoint only, no data.
- Gate failure continuation: more rows if rank slack;
  subdisk refinement mod 25/125 (cap in export); MW sieve
  at auxiliary prime. No backup Coleman prime at t=6
  (#C(F_7)=13, #C(F_11)=12, #C(F_13)=25 — all rejected);
  p=2 Exact-3 remains the fallback with its data problem
  (no Sage, Magma/formal-group), not a silent switch.

Precision/export: prec with 5^prec modulus, guard digits,
ortho_mod 5^prec | dot(row, log gen), minor det prime
to 5, rows labelled mod-5^prec reductions (integer rows
do not exactly annihilate), P* coordinates to working
precision, stability at prec+4, F_alpha((0,-1)) = 0 and
c1 = +-a0 exact checks, Python JSON verifier from
exported integers only.

**Critical gate (same as t8 §6):** annihilator rows need
explicit MW generators spanning J(Q) (x) Q, rank r <= 3,
not just the Selmer bound. Known points give only D0.
If rank > 1, generators from descent/Selmer kernel basis
lifted to points (export kernel basis even if ker > 1),
or MW-sieve variants. Selmer first, Coleman spend only
if ker <= 3 (or ker = 4 marginal decision taken).

Lean consumed form: p3 bridge variant with prime 5,
disk list {(0,0),(0,4),(1,2)}, lead_spec per disk
(not 5 | a0 known-point form; not 5 | c0 ramified form),
tail 5*K in parameter u, disk membership by mod-5 finite
enumeration (preferred over labelled C3). Assembly:
rank+2 <= 5 -> cert -> CurveSol 6 -> False; slice
y%12=0, y>2000 only excludes centres and inf. Closing
C_6 closes t=6 in both branches.

## 7. Order of operations (main agent, serialized CAS)

1. nfinit(g12): confirm d_K, index 96, sign [1,5], basis
   vs field draft §3. idealprimedec at 2,3,47,8995391:
   settle c3 and 3-types (the open item blocking §2 dims).
2. bnfinit(g12): clgp, fu count 5, tu, reg. GRH-labelled.
   Gate: clgp trivial? If not, record Cl[2] rank; pipeline
   continues as fake-dim measurement (§2).
3. bnfcertify / quotient variant: elapsed + result logged;
   quotient suffices for h_K=1 if clgp trivial. Expected
   cheap at |d_K| ~ 8.5e15 (assessment).
4. Ambient + D0 + norm matrix (§§3-4) with assertions;
   pin -1-z slot if 3-types allow.
5. Beta spans + pairing rows (§4), isotropy checks;
   v=3 square test 3-adic, not Legendre-only.
6. Stack M, rank/ker vs §5 outcomes, export JSON +
   Python verifier (projection identities).
7. Sage (once installed): genus-5 p=5 probe — log matrix
   for available generators, a0 gate, (1,2) c0 gate —
   labelled partial until MW span certified. Kill
   criterion: genus-5 BBK infeasible in RAM/time =>
   p=5 route dead for all 3|t, escalate.
8. Only then Lean instantiation (F2KernelCert <=16x16 +
   p=5 bridge variant §6).

Every PARI script: header tool/version/flags, quit;,
timeout, tee log, RESULT line. One heavy CAS at a time;
steps 1-3 expected light (assessment), step 5 v=3 is the
unknown.

## 8. What t=6 pilot proves for 3|t generally

If ker <= 3 and h_K certifies: ramified-3 local rows and
p=5 multi-disk Coleman both work at smallest genus;
template transfers to t=9,12,15,18,21 with S/disk tables
from alt-prime draft (t=12 Exact-3-shaped at p=5, 2 gates;
t=9 most gates, 6). If ker = 4: zero-slack prior is real
and every Branch A t likely needs marginal machinery —
learn it at t=6, cheapest, before computing 13 curves.
If v=3 rows or p=5 gates fail here, they fail everywhere
3|t; escalate route (4-descent / p=2 data / Magma access)
once, with t=6 evidence, not per-t.

## Friction footer

- Slowed by: c3 (decomposition of 3) genuinely unknown in
  repo, forcing symbolic dims 13+c3 throughout; prose
  unit-Selmer dim 3 and h_K=1 unverified and mutually
  load-bearing at zero slack, so neither could be used.
- Guessed: c3 in 1..3 for size estimate only (labelled);
  beta targets at v=3 from c-1 formula assume norm
  surjectivity at ramified 3 as at odd unramified v —
  theory bridge B2a, flagged in §4 square-test note.
- Rule that would help: field-data briefs for 3|t curves
  should run idealprimedec at 3 (light PARI, deg <= 41)
  or state explicitly that 3-decomposition is deferred to
  pipeline step 1, since S_K dims, beta targets, and
  -1-z pinning all block on c3.
