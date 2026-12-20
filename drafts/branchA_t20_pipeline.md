# Branch A t=20 pipeline — C70 cofactor gate, Selmer, Coleman p=3

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS. Light Python this
session marked computed; rest is design with pre-registered
targets. Uncommitted until both walls finish. Templates:
`drafts/branchA_t18_pipeline.md`,
`drafts/branchA_t14_pipeline.md` (composite-degree gate 0),
`drafts/branchA_t20_t21_field_data.md` (field data),
`drafts/branchA_pipeline_generalization.md`,
`drafts/stoll_bypass_design.md` (sigma matrix, §5).

## 0. Position and headline blocker

Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
t=20: genus 19, degree 39, threshold
`dim Sel^(2) <= t-3 = 17` (rank <= 17 = g-2 for Coleman).
Generalization order: shared 7/13/19 → 8 → 10 → 11 → 14
→ 16/17 → **20** → 3|t by size. t=20 is the largest
3∤t Branch A curve and the only one whose S set cannot
even be written down yet:

    disc(g40) = -2^76 * 11135027 * C70
    C70 = 4987458368620855930264968946860906647446105228817981743262763923459333
          (70 digits, composite, unsplit)

(field draft §2, product re-multiplied exact there).
**Gate C70 (§1) blocks everything Selmer-shaped**: S must
contain every disc prime (269 lesson), so until C70
factors there is no S, no |S_K|, no matrix size, no
exporter invocation. Coleman p=3 design (§5) does not
block on C70 but is gated on Selmer rank input anyway.

Field (field draft §§1-6, computed there):
`K = Q[z]/(g40)`, `g40 = z^39 + 4(z^38+...+1)`, irreducible
(mod 5 irreducible deg 39; Newton at 2 slope -2/39, 2
totally ramified e=39), signature (1,19), unit rank 19,
**3 unramified** (3 ∤ disc; decomposition (1,1), 3x(1,2),
8x(1,4), so 12 primes above 3), 11135027 ramified with
decomposition (2,1),(1,2),(1,10),(1,25) (4 primes).
Index/integral basis/d_K NOT computed (SymPy
integral_basis not attempted at deg 39 after t21 timeout;
PARI nfinit is the route). Constraints: index = 2^a*m,
a<=38, m^2 | 11135027*C70, 11135027 ∤ index (exponent 1).
Root-disc scenarios (computed this session from
|disc| = 10^99.62): index 1 → root ~358; half-power prior
index 2^19 (t8-t11 pattern, prior only, not data) → root
~182; maximal 2-part index 2^38 → root ~93. Even the best
case is a very large discriminant deg-39 field:
bnfcertify is not a plan; GRH-conditional bnfinit itself
is uncertain (C19 deg 37 took 112.9s with trivial clgp
and root disc far smaller). Plan fake-dim export + Stoll
as primary (§§4-5). Norms: N(-z)=4, N(-1-z)=3,
N(-3-z)=1, g(1)=157 so N(1-z)=-157. No class/Selmer/rank
data exists; none claimed here.

Slack prior: ambient unit dim 20, repo unit bound
t-2 = 18, threshold 17 — zero-to-negative slack as all
Branch A. Local cuts must remove >=3 from the unit part
before any Cl_S[2] slack. Pre-registered outcomes §4.

## 1. Gate C70: factor the cofactor (first, cheap, decisive)

Known about C70: composite (SymPy isprime False), no
prime factor <1e6 (field draft trial division), Pollard
rho unsplit in 90s (field draft). **Computed this
session** (light, ~3s): no prime factor <= 1e7 (sieve
trial division), not a perfect power (k=2..9 checked),
C70 mod 3 = 2 (consistent with 3 ∤ disc). Pollard rho
failure + no small factor says the smallest prime factor
is large; that is exactly the regime where ECM beats rho
— precedent in-repo: t17 63-digit odd part, no factor
<1e6, split by SymPy ECM (`factorint(..., use_ecm=True,
use_trial=False)`) in ~125s into 25- and 38-digit primes
(t16/t17 field draft §2). C70 is 7 digits larger; if its
smallest factor is <= ~30 digits ECM should split it in
minutes, if it is a product of two ~35-digit primes it
may take much longer. That uncertainty is the gate.

Main-agent serialized job (one heavy CAS at a time;
queues behind C13 certify / C7 export, ahead of any t=20
nfinit spend since it decides whether t=20 is tractable
at all):

    timeout 1800 python3 -u -c "
    import sympy as sp, time
    C = 4987458368620855930264968946860906647446105228817981743262763923459333
    t0 = time.time()
    print(sp.factorint(C, use_ecm=True, use_trial=False))
    print('seconds', time.time()-t0)" \
      > drafts/ecm_20261219_t20_c70.log 2>&1; echo EXIT:$?

(PARI `factor(C70)` with its ECM stage is an acceptable
substitute; record tool/version/params in the log header
either way. Do NOT use plain `factorint` — it hung >120s
on the t20 disc, field draft §8 — and do not rerun
Pollard rho, already known to fail at 90s scale.)

Pre-registered outcomes:

- **Split, all exponents 1** (expected pattern: every
  other odd disc exponent at every t so far is 1 except
  3|t 3-parts): each prime factor ramifies, ∤ index.
  S becomes writable (§2), r = #distinct C70 primes,
  proceed to gate 0 / nfinit (§6). Splitting types at
  each new prime via SymPy factor_list mod p (t8/t14/t18
  rule: all ramified primes regardless of size; each
  <1s at t18 for p~1e25).
- **Split with a squared factor p^2 | C70**: p may be an
  index prime (unramified, model-bad) or ramified with
  v_p(d_K) >= 1. S still includes p (269 lesson), but
  Dedekind decomposition from mod-p type is NOT valid
  until nfinit settles p | index; flag p in the export
  provenance as index-ambiguous. This outcome would also
  break the squarefree-odd-disc pattern and should be
  double-checked by re-multiplying the factorisation.
- **Timeout at 1800s unsplit**: t=20 Selmer is parked,
  not failed — record smallest-factor lower bound implied
  by ECM curves run (log must state B1/curves so the
  bound is citable), move on to 3|t curves, revisit with
  larger ECM budget or CADO-NFS assessment only after
  every other t attempted once (generalization kill
  criterion). Do not start nfinit/bnfinit hoping PARI
  factors disc internally as a side effect: if it does,
  that is the same ECM job with worse logging.

Note nfinit does not logically need C70 factored to
return index/basis, but spending deg-39 nfinit before
knowing S is writable risks a large job whose output
cannot feed the exporter; C70 first is strictly cheaper
and decisive.

## 2. Gate 0 + normalisation and S set (symbolic until §1)

Degree 39 = 3*13 composite: subfields of degree 3 or 13
not ruled out (field draft §1: 39-cycle + tame
transposition suggests S39, deduction not computed).
Gate 0 as t14/t18: `nfsubfields`/`polgalois(g40)` rides
on the nfinit job (§6 step 3); a degree-3/13 subfield
would reopen quotient/norm-descent shortcuts before
deg-39 Selmer spend. Landscape advice (quotient/
cyclotomic scoping before Selmer at composite t) stands,
but C70 (§1) is cheaper than gate 0 and goes first.

Normalisation pinned (C7 shape): model X^2 = 4f(y)+1,
desk X = 2x+1, theta = 1/z, delta(D0) = -z, D0 = (0,0).
Ambient S-unit, D0 counted, torsion not subtracted
(N0-N6). S = {2,3} ∪ disc primes; 3 is an unramified
anchor (removable → minimal-S variant exists, contrast
t18), 2 and 11135027 ramified, C70 primes per §1
outcome. Decomposition counts known exactly for the
known part; symbolic in the C70 part:

    above 2:         1 prime   (39,1) total ramification
    above 3:         12 primes (1,1), 3x(1,2), 8x(1,4)
    above 11135027:  4 primes  (2,1),(1,2),(1,10),(1,25)
    above p | C70:   c_p primes each, UNKNOWN until §1
                     (+ idealprimedec / mod-p types)
    r := #distinct prime divisors of C70
    R := sum_{p|C70} c_p
    |S_K|   = 17 + R
    dim U_S = 20 + 17 + R = 37 + R
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]  (unknown)

Generalization estimate was dim ~35+; exact base is
already 37 before any C70 prime, so t=20 matrix will be
>= 38x38 and plausibly mid-40s (r=2-3 primes with
c_p ~3-6 each, by C13/C19 pattern — estimate only).
Minimal-S (drop anchor 3): dim 25 + R, ker dim must
agree. Cl_S(K)[2] unknown, certify not a plan (§0):
matrix measures fake dim, true dim = fake + dim ker psi,
ker budget 17 - fake; fake >= 18 fatal to Exact-3 at
t=20. Export must not assume h_K = 1; GRH flags survive
downstream, no silent upgrade.

## 3. Ambient basis, D0, norm + local rows

Ambient 37+R, pinned order: a0 = -1, a1..a19 fundamental
units (expect 19, GRH flag attached), a20 = pi_{P2} :=
z^20/2 (v_{P2}(z)=2, e=39, so v_{P2}(z^20/2) = 40-39 = 1),
a21 = -1-z candidate pi_3 (N=3; pin ONLY after valuation
check confirms it is carried by the single (1,1) prime
above 3 — if spread, leave to bnfisprincipal and record
its valuation vector), remaining slots via
bnfisprincipal, e=0 asserted per slot (nonzero e =
h_K != 1 or matching bug — stop, bnfsunit ambient,
record Cl_S presentation). Valuation identity on S_K
asserted; coefficient rows in power basis 1,z,...,z^38
(39 rationals per generator — JSON export size is a real
cost at dim ~40+, measure it, checkpoint ambient to disk
before beta stage).

D0: (z) = P2^2, -z/a20^2 = -4/z^40, decompose via
bnfisunit, assertions d0 != 0, d0 in ker M. Rank>=1
witness prime search owed (pattern 29/19/11 Branch B;
field draft mod-p types give starting points, e.g. mod 19
type [1,1,4,5,6,7,15] has linear factors; non-square
test still owed).

Norm rows: sign + |S_fin| valuations = (4+r) x (37+R),
expected rank 4+r. Local rows (C7 derivation; v=2 target
t-1 = 19, odd v target #primes-above-v - 1):

    v              components  rows
    2              1           19
    3              12          11
    11135027       4           3
    p | C70        c_p         c_p - 1 each, sum R - r
    total local rows = 33 + R - r
    stacked M: (4+r) + (33+R-r) = 37+R square. ✓

Beta generation/pairing as C7 (nfhilbert product,
isotropy + span targets, witnesses exported). Likeliest
failures: (1) v=2 span 19 from even y0 — largest v=2
target in Branch A, fallback rational y0 = a/2^k per t8;
(2) nfhilbert/bnfisprincipal cost at C70 primes if any
is ~1e30+ — stage timing, checkpoint per prime;
(3) v=3 span 11 (3 unramified, Branch-B-like, template
exists from C13/C19 — lowest risk of the three).

## 4. Stacked matrix, pre-registered outcomes

    ker dim <= 17  PASS: threshold met (fake dim if
                   uncertified — still the Stoll input).
    ker dim = 18   MARGINAL: unit bound t-2 sharp.
                   Options as t8: 4-descent/Sha[2],
                   Coleman at rank 18 = g-1 (annihilator
                   dim 1), MW-sieve hybrid, Stoll.
    ker dim >= 19  STOP: diagnose beta span (v=2 first)
                   / pairing / S omission (recheck C70
                   factorisation completeness first —
                   a missed C70 prime is the t=20-specific
                   S-omission mode).
    d0 not in ker  STOP: pipeline bug.

Export: general schema (`selmer_export_general.gp`,
SELMER_T=20, SELMER_S pinned to §2 list once §1 lands so
splitting mismatch surfaces loudly, exploratory
SELMER_THRESHOLD=99 first per zero-slack rule, canonical
rerun on pass) + F2KernelCert identities verified in
Python + minimal-S (25+R) ker agreement. Lean decide
cost at (37+R)^2 measured before instantiation
(C13 45x45 precedent).

## 5. Coleman p=3 + generator/Stoll gates

3∤t, 3 unramified: p=3 good reduction, Sage BBK applies.
#C(F_3) = 6 (field draft §7 point counts p=2..17:
3,6,3,9,5,19,13). Branch A endgame y%12=0 ⇒ y≡0 mod 3,
disks (0,0) and (0,2) over rational points (0,0)=D0 and
(0,-1), centres rational, c0=0, **lead gate: some
annihilator row with 3 ∤ a0** on each disk (easier than
Branch B c0-unit gate). Sage Frobenius 38x38, genus 19 —
largest BBK job in the programme; probe only after
t=8 (genus 7) → t=14 (13) → t=16/17 (15/16) scaling
measured, extrapolate time/RSS/precision loss before
promising t=20 data. Lean: p3 bridge two-disk variant,
lead_spec ¬3∣c1, tail 3K form.

Generator gate: annihilator rows need MW generators
spanning rank r<=17; known points give only D0. Parity
r ≡ s (mod 2) mod CT2: search target s-1 independent
classes, up to 16 extra at s=17 — largest generator
search in Branch A, do not pre-build; owed only if
ker<=17 and Stoll fails.

Stoll bypass: sigmaPairingMatrix (41 x (37+R) ambient
pairing at P2, Σ = sigma·B is 41 x s) must be in the
export **before the t=20 export runs** — retrofit is a
second deg-39 CAS run. Cond1 ker Σ ⊆ ⟨d0⟩, cond2 halving
set. Bypass consumes fake Selmer directly, robust to
uncertified h_K; at t=20 (certify not a plan, §0) Stoll
is arguably primary, Selmer matrix designed as its input
first.

## 6. Order of operations (main agent, serialized CAS)

1. Queue gate: C13 certify → C7 export → t=8 pilot
   outcomes before t=20 spend, EXCEPT step 2 which is
   cheap and can slot into any CAS gap.
2. **Gate C70** (§1): ECM factorisation, 1800s timebox,
   log with tool/params/curves. Unsplit → park t=20,
   record bound, stop here.
3. Splitting types at C70 primes (SymPy mod-p, light);
   pin S, r, R, dim (§2); update this file's §2-§4
   numbers from symbolic to exact.
4. nfinit(g40): index/basis/d_K/sign; idealprimedec at
   S (settles index-ambiguous primes if §1 squared-factor
   outcome); gate 0 nfsubfields/polgalois on same nf.
   Subfield found → redesign before Selmer spend.
5. bnfinit(g40): clgp, fu=19, tu, reg; GRH-labelled,
   timeout pre-registered (deg 39, root disc >=93;
   C19 112.9s is a floor, not an estimate). Timeout or
   nontrivial clgp → fake-dim/Stoll-only design, STATUS
   same turn, no silent GRH upgrade.
6. No certify attempt by default (§0); revisit only if
   bnfinit returns trivial clgp fast AND C13 calibration
   says quotient certify is cheap at root-disc ~100+.
7. Ambient/D0/norm (§3) assertions, checkpoint; beta
   spans checkpointed per prime (v=2 first — likeliest
   failure, fail fast); stack M; sigma matrix; export +
   verifier + minimal-S agreement.
8. Sage genus-19 p=3 probe after t=16/17 scaling (§5);
   lead gates labelled partial until MW span / Stoll
   cond1-2 certified.
9. Lean instantiation last, decide cost measured first.

Every PARI/Python CAS script: header tool/version/flags,
quit; (GP), timeout, tee log, RESULT/EXIT line, STATUS
same turn (agents.md). One heavy CAS at a time.

## Friction footer

- Slowed by: C70 unsplit blocks S/dimensions/exporter
  pinning, so §§2-4 are symbolic in r,R; index/basis also
  unknown (no nfinit yet). The one cheap decisive job
  (ECM on C70) is heavy-CAS-queued, so this pipeline
  cannot self-close its headline number.
- Guessed: nothing numeric. r, R, c_p, index, bnfinit
  cost, v=2 beta span at target 19, Sage genus-19
  scaling all gated unknowns; dim mid-40s labelled
  estimate. Computed this session: no C70 factor
  <= 1e7, not a perfect power, root-disc scenarios.
- Rule that would help: disc-cofactor factorisation
  (ECM, timeboxed, params logged) is a named gate in
  every field-data/pipeline brief where disc is not fully
  factored — Pollard-rho failure must trigger ECM
  escalation in the same brief, not park the cofactor as
  "composite, unsplit" (t17 precedent existed and was not
  applied at t20); pipeline briefs state whether S is
  writable yet, since symbolic-r/R dimensions propagate
  through every downstream size.
