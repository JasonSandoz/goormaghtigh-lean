# Branch A t=12 pipeline — Selmer (threshold 9, zero slack) + Coleman p=5 Exact-3

Date: 2026-12-19. FOCUS H2 swarm, disjoint scope: this file only.
No Lean, no git, no heavy CAS (light SymPy §7 only).
Uncommitted until walls finished.
Inputs: `drafts/branchA_t12_t13_field_data.md` (field data,
computed), `drafts/branchA_t6_pipeline.md` +
`drafts/branchA_t14_pipeline.md` (templates),
`drafts/coleman_alt_prime_3divt.md` (p=5 disks/gates),
`drafts/stoll_bypass_design.md` (sigma matrix, §5 below),
`drafts/branchA_pipeline_generalization.md` (order/gates).
No class number, Selmer dimension, or rank is claimed here;
all targets pre-registered.

## 0. Why t=12 is the cheapest Coleman case and a hard Selmer case

- Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
  t=12: n=24, genus g=11, curve `x^2+x = f_12(y)`,
  `f_12 = y+...+y^23`, Exact-3/Chabauty threshold
  **dim Sel^(2) <= t-3 = 9** (= g-2), rank <= 9 for Coleman.
- Field (t12 field draft, computed): `K = Q[z]/(g24)`,
  `g24 = z^23 + 4(z^22+...+1)`, degree 23 (prime: no
  subfields, no gate-0 quotient check needed, contrast
  t=14), irreducible (mod 17 irreducible; Newton at 2),
  signature (1,11), unit rank 11, index 2048 = 2^11
  (pure 2-power: no 269-style odd index prime),
  `d_K = -2^22 * 3^23 * 131 * 1093 * 1677323
  * 30156950740058633`, |d_K| ~ 2.9e45, root disc 94.7,
  ramified {2,3,131,1093,1677323,30156950740058633},
  2 totally ramified (e=23).
- **Zero slack, stated plainly:** ambient unit dim
  r1+r2 = 12, repo unit bound t-2 = 10, threshold 9.
  Unlike Branch B (slack 3/7/10) there is no room: ker
  must come out <= 9 from the matrix itself, and h_K must
  certify trivial (or ker psi = 0 by another route) for
  fake = true. No prose unit-Selmer dim is imported.
- Coleman side is the opposite: p=5 is Exact-3-shaped
  (#C_12(F_5) = 3, §5), both affine disks are known-point
  disks, lead gates are a0-unit checks only — no c0
  Coleman integral needed. Cheapest lead-gate structure
  in Branch A; genus-11 Frobenius scaling is the risk,
  not disk count. Selmer, not Coleman, is the gate here.

## 1. Normalisation declaration (pinned, same as C7/t6/t14)

Model `X^2 = 4f_12(y)+1`, X = 2x+1. Descent field
K = Q[z]/(g24), theta = 1/z root of f_12,
delta([P-inf]) = y0 - theta, D0 = (y,x) = (0,0),
delta(D0) = -z mod squares, N(-z) = 4, N(-1-z) = 3,
N(-3-z) = 1 (field draft §6). Ambient: S-unit, D0 counted,
torsion not subtracted (N0-N6 as C7). J(Q)[2] = 0 expected
from f irreducible (theory bridge, labelled). Model-bad
primes = disc prime divisors
{2,3,131,1093,1677323,30156950740058633} (269 lesson:
include all disc primes in S; here every bad prime is
ramified, so no separate anchor prime is needed or added).

## 2. The S set and dimensions

Decomposition (field draft §5, all Dedekind-valid since
index is a 2-power; large prime completed this session §7):

    v            (e,f) types                              c
    2            (23,1)                                    1
    3            (2,1),(3,1),(3,2),(3,2),(3,2)             5
    131          (2,1),(1,1),(1,2),(1,4),(1,14)            5
    1093         (2,1),(1,1),(1,2),(1,3),(1,7),(1,8)       6
    1677323      (2,1),(1,5),(1,16)                        3
    30156950740058633
                 (2,1),(1,1),(1,1),(1,2),(1,3),(1,7),(1,7) 7

    S_fin = {2,3,131,1093,1677323,30156950740058633}
    S = S_fin + {inf},  |S_K| = 1+5+5+6+3+7 = 27
    dim U   = r1+r2 = 12
    dim U_S = 12 + 27 = 39
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]

No minimal-S variant: every prime in S is ramified/bad,
none is a removable anchor (contrast C7/t8 dropping 3).
Cross-check instead: enlarged-S audit only if ker = 10
(§4 marginal), per generalization §2 step 5.

3 is wild: v3(d_K) = 23, three primes with e=3=p.
Decomposition is explicit without PARI (3 ∤ index,
contrast t=6), but the v=3 local rows (§3) have no
Branch B template and are the structural unknown, as
at t=6. t=6 pilot outcome shifts the t=12 prior.

h_K unknown. Bach base ~1.3e5 (field draft §3) is
routine size for bnfinit (assessment; C13 precedent
1.1s at similar |d_K|), but bnfcertify at deg 23 /
|d_K| ~ 2.9e45 is C13-sized and C13 certify is the
running calibration — quotient certify first (§6),
pre-registered timebox. If h_K=1 certifies, Cl[2]=0,
ker psi=0, fake=true. If Cl[2] != 0 the matrix measures
fake dim only and true dim = fake + dim ker psi with
budget 9 - fake — at zero slack any fake >= 9 with
Cl[2] != 0 is likely fatal to Exact-3 at t=12
(4-descent/sieve/Stoll fallback, §§4-5). Do not assume
h_K=1 in the export; GRH flags per artefact.

## 3. Ambient basis (39 generators), norm and local rows

Ambient as C7/t6 (principal generators, triangular
valuations), existence conditional on h_K=1:

    a0       = -1
    a1..a11  = fundamental units (bnf.fu, expect 11)
    a12      = pi_{P2} := z^12/2  (pinned; v_{P2}(z)=2
               since N(z)=-4, e=23, so v(z^12/2)=24-23=1)
    a13..a38 = bnfisprincipal generators of remaining
               26 S-primes, idealprimedec order per prime,
               primes in S_fin order

-1-z (N=3): sum_i f_i v_i = v3(N) = 1 over the five
primes above 3, so it has v=1 at exactly one f=1 prime
((2,1) or (3,1)) and v=0 elsewhere above 3. Pin it to
that slot once idealprimedec matching identifies which,
dropping one bnfisprincipal call; record either way.
This is a sharper cross-check than t=6 (where c3 itself
was unknown).

Assertions: each bnfisprincipal exponent vector e = 0
(nonzero e = h_K != 1 or matching bug — stop, switch to
bnfsunit ambient, record Cl_S presentation); valuation
matrix of a12..a38 is identity on S_K; bnfsunit
cross-check agrees. Export coefficient rows in power
basis 1,z,...,z^22 (23 rationals), as C7. Integral basis
from nfinit must match field draft §3 (index 2048,
basis 1..z^11, z^12/2..z^22/2) before any of this is
trusted.

D0 coordinates: (z) = P2^2, -z/a12^2 = -4/z^23
= 1/(1+z+...+z^22) =: u_D0, decompose via bnfisunit,
reduce mod 2: d0 = (torsion bit, 11 unit bits, 0,...,0)
in F2^39. Assertions: d0 != 0, d0 in ker M. Failure =
pipeline bug. Rank>=1 witness: -z non-square prime
search per C7 pattern (29/19/11 at t=7/13/19; compute
t=12 prime, do not import).

Norm rows: sign, v2, v3, v131, v1093, v1677323, vP mod 2,
from exact norm(a_j): 7 rows, expected rank 7 (a0 sign,
a12 v2, f=1 generators above each odd ramified prime —
every odd v in S has an f=1 prime, §2 table).
Norm kernel dim 32 expected.

Local rows (C7 §5 derivation: odd v with c components,
norm surjective, rows c-1; v=2 totally ramified degree
23, rows t-1 = 11):

    v            c    rows
    2            1    11
    3            5    4
    131          5    4
    1093         6    5
    1677323      3    2
    P            7    6
    inf          1    0 (in norm sign row)
    total local rows = 32

Pairing functionals and beta generation exactly as C7
§5.1-5.2 (nfhilbert product, isotropy + span targets
11/4/4/5/2/6, witnesses exported). Beta search specifics:
v=2 even integer y0, f_12(y0) a Q_2-square (val 0, unit
1 mod 8); odd v >= 131: Legendre f_12(y0) square mod v,
avoid double-root residue; v=3: genuinely 3-adic
Q_3-square test on f_12(y0) directly (wild ramification,
mod-3 shadow has repeated factors — Legendre-only test
is wrong here, as t=6 §4), y0 range widened
pre-registered. Span short at v=2 (target 11) or v=3
(target 4) is the likeliest search failure — fallback
rational y0 = a/p^k, then conjugate-pair divisors
flagged as extra theory. nfhilbert/bnfisprincipal cost
at P ~ 3e16 unmeasured; stage timing in log.

## 4. Stacked matrix and pre-registered outcomes

    M = [ norm 7x39; local 32x39 ] square F2
    rank(M) = 39 - dim Sel_fake  (pinned normalisation)

    ker <= 9  PASS: threshold met (rank >= 30). With h_K
              certified trivial: dim Sel <= 9, rank <= 9,
              Coleman p=5 step (§5) needs MW span/Stoll.
              ker < 9 also pass; record exact dim.
    ker = 10  MARGINAL: unit bound t-2 sharp, zero slack
              exhausted. Selmer alone does not bound
              rank <= 9. Options in order: enlarged-S audit
              (rule out S omission), Coleman with rank
              exactly 10 = g-1 (annihilator dim 1, a0 gates
              still possible, no slack), Stoll bypass (§5),
              MW-sieve hybrid, 4-descent/Sha[2] analysis.
              Decide with data; do not re-run hoping.
    ker >= 11 STOP: contradicts unit bound 10 if
              normalisations match; diagnose beta span /
              pairing / v=3 local rows / S omission before
              any conclusion. Prime suspect is v=3.
    d0 not in ker  STOP: pipeline bug.

Export: JSON as C7 §8 / general schema v2 with t=12,
ambientDim=39, fakeDim=ker dim as computed,
kerPsiDim/selmerDim/rank only as certified, S and
decomposition types verbatim, omittedModelBadPrimes
empty. F2KernelCert projection identities verified in
Python (generic verifier) before Lean; 39x39 decide
cost measured first (C13 45x45 precedent, assessment).

## 5. Coleman p=5 Exact-3 disks + generator/Stoll gates

3 | t => p=3 bad reduction (deg gcd(g,g') mod 3 = 22,
recomputed §7), Branch B p=3 design does not transfer.
p=5 good reduction (gcd degree 0), #C_12(F_5) = 3
(alt-prime draft §1): affine disks (y,x) = (0,0), (0,4),
plus inf — Exact-3-shaped, and Branch A y%12=0 needs no
mod-5 restriction because there are no other disks.
f_12 mod 5 by y=0..4: 0,3,4,4,4 (recomputed §7).

Basis omega_i = y^i dy/(2x+1), i=0..10 (Sage basis half
ours, factor 2 a 5-adic unit, record in export).
Annihilator rows alpha = sum a_i omega_i from Coleman
log matrix of MW generators; rank <= 9 gives >= 2 rows.
Both disks are known-point disks (0,0), (0,-1): centres
rational, c0 = 0, parameter u = y, c1 = +-a0. Lead gate
per disk: **some annihilator row with v5(a0) = 0** (row
may depend on disk). Then only zero in each disk is the
centre; endgame y > 2000 excluded. No c0 integral, no
Hensel centre, no ramified-disk parameter — the whole
Coleman data problem at t=12 is the log matrix + a0.
Inf disk: basepoint only. Gate failure continuation:
more rows if rank slack; subdisk refinement mod 25/125
(cap in export); MW sieve. No backup prime (#C(F_11)=11,
alt-prime draft §1); p=2 Exact-3 fallback with its data
problem (no Sage, Magma/formal-group), not a silent switch.

Precision/export: prec with 5^prec modulus, guard digits,
ortho_mod 5^prec | dot(row, log gen), minor det prime
to 5, rows labelled mod-5^prec reductions (integer rows
do not exactly annihilate), stability at prec+4,
F_alpha((0,-1)) = 0 and c1 = +-a0 exact checks, Python
JSON verifier from exported integers only. Sage BBK
genus 11, Frobenius 22x22: probe order t6 -> t9 -> t12
(alt-prime draft §3); do not promise t=12 timing before
t=6/t=9 scaling measured. Kill criterion: genus-11 BBK
infeasible in RAM/time => p=5 route dead at t=12 even
though gates are trivial; escalate (Stoll still needs
the D0 log, §5 below — same Sage dependency).

**Critical gate (same as t6/t8/t14):** annihilator rows
need explicit MW generators spanning J(Q) (x) Q, rank
r <= 9, not just the Selmer bound. Known points give
only D0. Parity: r = s mod 2 (mod CT2 labelled bridge),
s = ker dim — s-1 independent classes force r = s.
Mumford divisor search design exists for C13
(`c13_generator_search_design.md`); t=12 version owed
only if ker <= 9 lands and Stoll fails. Selmer first,
Coleman spend only if ker <= 9 (or ker = 10 marginal
decision taken).

Stoll bypass: add `sigmaPairingMatrix` (25x39 ambient
pairing at P2, Sigma = sigma*B is 25xs) to the export
**before the t=12 export runs** (`stoll_bypass_design.md`
§5) — retrofitting costs a second CAS run. Cond1
ker Sigma subseteq <d0>, cond2 halving set; bypass
consumes fake Selmer directly, robust to uncertified
h_K — particularly valuable at t=12 where certify is
C13-sized. Note Stoll conclusion is saturation of <D0>,
then annihilator rows need only annihilate log D0:
one known log vector, a0 gate unchanged.

Lean consumed form: checked p=5 bridge
(`h2_coleman_p5_bridge.lean`, EXIT:0) instantiated at
t=12, disksOf 12 = {(0,0),(0,4)} known-disk gates
(not 5 | c1 form), tail factor u*5, disk membership by
mod-5 finite enumeration. Assembly: rank+2 <= 11 ->
cert -> CurveSol 12 -> False; slice y%12=0, y>2000 only
excludes centres and inf. Closing C_12 closes t=12 in
both branches (Branch B slice y%36=20 has t%6=1, so
t=12 occurs only in Branch A — curve closure is the
whole job).

## 6. Order of operations (main agent, serialized CAS)

1. nfinit(g24): confirm d_K, index 2048, sign [1,11],
   basis vs field draft §3. idealprimedec at S_fin
   confirm §2 types (incl. P, computed §7; identify
   which f=1 prime above 3 carries -1-z).
2. bnfinit(g24): clgp, fu=11, tu, reg. GRH-labelled.
   Gate: clgp trivial? If not, record Cl[2] rank;
   pipeline continues as fake-dim measurement (§2).
3. Certify decision with C13 calibration in hand:
   quotient `bnfcertify(bnf,1)` first if clgp trivial
   (h_K=1 suffices; units uncertified flag exported).
   Timebox pre-registered; expiry -> fake-dim-only
   export + Stoll route, not silent GRH upgrade.
4. Ambient/D0/norm (§3) assertions; beta spans (v=3
   square test 3-adic, not Legendre-only); stack M;
   sigma matrix; export + generic verifier.
5. Sage genus-11 p=5 probe (after t=6/t=9 scaling):
   D0 log, a0 gate on known-span annihilator, labelled
   partial until MW span/Stoll cond1-2 certified.
6. Lean instantiation last (F2KernelCert 39x39 +
   p=5 bridge t=12; decide cost measured first).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT/EXIT line, STATUS same turn
(agents.md). One heavy CAS at a time; t=12 queues behind
C13 certify, C7 export, t=6 pilot (3|t template) in
that order — t=6 ker/v=3 outcome is the cheapest
evidence about whether this pipeline's §3-4 can pass.

## 7. Light computation this session (SymPy, <3s)

```python
import sympy as sp
z = sp.symbols('z'); n = 23
g = z**n + 4*sum(z**i for i in range(n))
P = 30156950740058633
fl = sp.factor_list(g, modulus=P)   # 0.37s
print(sorted((sp.degree(f), e) for f, e in fl[1]))
# [(1,1),(1,1),(1,2),(2,1),(3,1),(7,1),(7,1)]
for p in [3, 5]:
    print(p, sp.degree(sp.gcd(g, sp.diff(g, z), modulus=p)))
# 3 -> 22 (bad), 5 -> 0 (good)
print([sum(y**i for i in range(1, 24)) % 5 for y in range(5)])
# [0, 3, 4, 4, 4]
```

P decomposition: Dedekind applies (P ∤ index 2048),
(e,f) = (2,1),(1,1),(1,1),(1,2),(1,3),(1,7),(1,7),
sum ef = 23. This completes |S_K| = 27 exactly — no
symbolic dimension anywhere in §§2-4 (contrast t=6 c3).

## Friction footer

- Slowed by: field draft missing large-prime splitting
  at P (again — t=14 same gap); closed in 0.37s light
  SymPy. Everything else (3-decomposition, index, basis)
  was already explicit, so dims are exact, not symbolic.
- Guessed: bnfinit/certify cost at deg 23 (C13 analogy,
  labelled assessment); beta target at v=3 from c-1
  formula assumes norm surjectivity at wild ramified 3
  as at odd unramified v — theory bridge B2a, flagged
  in §3 square-test note; known points exactly
  (0,0),(0,-1),inf assumed per alt-prime draft, recheck
  against known-points table on import.
- Rule that would help: field-data briefs compute
  splitting at all ramified primes regardless of size
  (P ~ 3e16 took 0.37s; t=14 primes <= 0.2s) — third
  pipeline in a row blocked on exactly this.
