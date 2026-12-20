# Branch A t=18 pipeline — Selmer + Coleman p=5

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS. Light SymPy
computations this session marked computed; rest is design
with pre-registered targets. Uncommitted until both walls
finish. Templates: `drafts/branchA_t6_pipeline.md` (3|t
pilot), `drafts/branchA_t14_pipeline.md` (composite-degree
gate 0, exact splitting), `drafts/branchA_t18_t19_field_data.md`
(field data), `drafts/coleman_alt_prime_3divt.md` (p=5),
`drafts/stoll_bypass_design.md` (sigma matrix, §5 below).

## 0. Position in Branch A order

Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
t=18: genus 17, degree 35, Exact-3/Chabauty threshold
`dim Sel^(2) <= t-3 = 15` (rank <= 15 = g-2 for Coleman).
Generalization order: shared 7/13/19 → 8 → 10 → 11 → 14
→ 16/17 → 20 → 3|t by size (6, 9, 12, 15, **18**, 21).
t=18 is the second-hardest 3|t curve: deg-35 field at
C19 scale (deg 37) but with 3 heavily ramified (t6-like
local-at-3 problem), where C19 has 3 unramified. Do not
start t=18 CAS before (a) t=6 pilot ker outcome (zero-slack
prior test for all 3|t), (b) C13 certify calibration, and
(c) t=12/t=15 Sage p=5 scaling data. If t=6 ker=4 (unit
bound sharp), t=18 prior shifts to ker=16 marginal and the
marginal machinery decision comes first.

Field (field draft §§1-6, computed there):
`K = Q[z]/(g36)`, `g36 = z^35 + 4(z^34+...+1)`, irreducible
(Newton at 2, slope -2/35; mod-13/mod-5 factor-type pair),
signature (1,17), unit rank 17, 2 totally ramified (e=35),
`disc(g36) = -2^68 * 3^34 * 179 * 891571
             * 246392311046971547
             * 12692574480911494768673177`
(88 digits, fully factored). **Index and integral basis NOT
computed** (SymPy integral_basis timed out at deg 35; do
not retry — PARI nfinit is the route). Known exactly: odd
part of index is a 3-power only (other odd disc exponents
are 1, so those primes ramify with v_p(d_K)=1, p ∤ index);
`v3(d_K) = 34 - 2 v3(index)`, `v2(d_K) = 68 - 2 v2(index)`,
both unknown. Root-disc scenarios (field draft §3, index
`= 2^17 * 3^k`): k=0 root ~160, k=8 root ~97, k=16 root
~59. Even the best case is a large-discriminant deg-35
field; landscape verdict stands: "Selmer unlikely
certifiable", quotient check + mixed cuts before deg-35
Selmer spend. No class/Selmer/rank data exists; none
claimed here. Norms: `N(-z)=4`, `N(-1-z)=3`, `N(-3-z)=1`,
`N(1-z)=-141 = -3*47` (field draft §6).

Slack prior: ambient unit dim 18, repo unit bound
`t-2 = 16`, threshold 15 — zero-to-negative slack as all
Branch A. Local cuts must remove ≥3 from the unit part
alone before any Cl_S[2] slack. Pre-registered outcomes §4.

## 1. Gate 0: quotient/subfield check (before any Selmer)

Degree 35 = 5*7 composite: subfields of degree 5 or 7 not
ruled out (field draft §1; factor types suggest S35, not
computed). Landscape advice: quotient check first, as at
t=14 (deg 27). Cheap serialized PARI steps, in order:

1. `nfsubfields(nfinit(g36))` / `polgalois(g36)` — settle
   subfields. Note nfinit itself is owed (§6 step 2) and
   settles index/basis/decomposition of 3 in the same job;
   gate 0 rides on it, it is not a separate heavy job.
   If a degree-5/7 subfield exists, assess Jacobian
   quotient / norm descent to the subfield for a
   lower-genus Chabauty or Selmer shortcut before paying
   deg-35 bnfinit. If none, record and proceed — absence
   kills the quotient hope for t=18 and informs t=20
   (deg 39) / t=21 (deg 41).
2. Mixed cuts (landscape): composite t gives no pullback,
   only `R_{2d} | x^2+x+1` divisibility for d|t; check
   whether d=6/9 curve data, once landed, cuts the t=18
   slice before Selmer spend. Design owed only if gate 0
   or t=6/t=9 outcomes make it live.
3. Do not let gate 0 block the C13/C7/t=6 CAS queue; it is
   one light job in the serial queue, after nfinit inputs
   exist.

## 2. Normalisation and S set (pinned, C7/t6 shape)

Model `X^2 = 4f(y)+1`, desk `X = 2x+1`, `theta = 1/z`,
`delta(D0) = -z`, D0 = (0,0). Ambient S-unit, D0 counted,
torsion not subtracted (N0-N6). Model-bad primes = disc
primes; all six are ramified-or-3, so **no removable anchor
prime and no minimal-S variant** (t6 shape, contrast
t=8/t=14 where 3 is an anchor). 269 lesson: include every
disc prime in S; here that is automatic. One caveat the
269 audit does not cover: index is unknown and divisible
by 3 possibly to a high power — if nfinit shows an
unramified index prime beyond {2,3} (excluded for odd
p ≠ 3 by exponent-1 argument above, so only 2/3 can occur),
record it; both are already in S.

Decomposition types: 2, 179, 891571 from field draft §5;
the two large ramified primes **computed this session**
(SymPy `factor_list` mod p, 0.4s/0.6s, Dedekind valid:
odd p, p ∤ index by exponent-1 argument; squared linear
factor = (2,1); degree sums check to 35):

    S_fin = {2, 3, 179, 891571, 246392311046971547,
             12692574480911494768673177}
    above 2:                    1 prime  (35,1)
    above 3:                    c3 primes, UNKNOWN
                                (g36 mod 3 = (z-1)^8 (z+1)^9
                                 (z^2+1)^9 is power-basis
                                 shadow only, 3 | index
                                 expected; idealprimedec
                                 required, wild ramification
                                 possible, v3(disc)=34)
    above 179:                  6 primes (2,1),(1,1)x3,
                                         (1,10),(1,20)
    above 891571:              10 primes (2,1),(1,1)x4,
                                         (1,2)x2,(1,3),
                                         (1,4),(1,18)
    above 246392311046971547:   4 primes (2,1),(1,1),
                                         (16,1),(16,1)
    above 12692574480911494768673177:
                                6 primes (2,1),(1,1)x3,
                                         (12,1),(18,1)
    |S_K| = 27 + c3       (no minimal-S variant)

    dim U   = 18
    dim U_S = 18 + (27 + c3) = 45 + c3
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]   (unknown)

Everything dimensional is symbolic in c3 until
`idealprimedec(nf,3)` lands (t6 rule). c3 also decides
whether `-1-z` (N=3) is a single-prime uniformizer or
spread over several primes above 3 (§3).

`Cl_S(K)[2]` unknown and likely to stay that way:
bnfcertify is **not a plan** at deg 35/root-disc ≥59
(field draft §7); even GRH-conditional bnfinit is
uncertain (C19 took 112.9s at deg 37 with trivial clgp;
t=18 disc is smaller but the 3-part is wild). Plan on
fake-dim export + Stoll (§5) as the primary route, with
certify attempted only if bnfinit returns trivial clgp
fast and C13 calibration says quotient certify is cheap
at this scale. If Cl[2]≠0 or uncertified: matrix measures
fake dim, true dim = fake + dim ker psi, ker budget
`15 - fake` — with zero slack prior, fake ≥ 16 is fatal
to Exact-3 at t=18. Export must not assume h_K=1, and
GRH-conditional flags must survive into every downstream
claim (no silent upgrade).

## 3. Ambient basis, D0, norm + local rows

Ambient 45+c3, pinned order as t6/t14:
`a0=-1`, `a1..a17` fundamental units (expect 17, GRH flag
attached), `a18 = pi_{P2} := z^18/2` (v_{P2} = 36-35 = 1,
since v_{P2}(z)=2, e=35), remaining 26+c3 via
`bnfisprincipal`, e=0 asserted per slot (nonzero e =
h_K≠1 or matching bug — stop, switch to bnfsunit ambient,
record Cl_S presentation). `-1-z` (N=3) is **not pinned**
until c3 and the 3-decomposition land: if a single (1,1)
prime above 3 carries it, pin it as that slot (t14 shape);
if spread, leave it to bnfisprincipal slots and record its
valuation vector as a consistency check. Valuation matrix
identity on S_K asserted; coefficient rows in power basis
`1,z,...,z^34` (35 rationals — largest coefficient export
in Branch A; JSON size is a real cost, measure it).

D0: `(z) = P2^2`, `-z/a18^2 = -4/z^36`, decompose via
`bnfisunit`, d0 ∈ F2^(45+c3), assertions `d0 != 0`,
`d0 in ker M`. Rank≥1 witness prime search per pattern
29/19/11 (Branch B) — owed, cheap; note mod-p factor types
already in field draft §1 (e.g. mod 29 has linear factors)
as starting points, non-square test still owed.

Norm rows: sign + 6 valuations = 7×(45+c3), expected
rank 7. Local rows (C7 §5 derivation; v=2 target t-1=17,
odd v target #primes-above-v − 1):

    v                             components  rows
    2                             1           17
    3                             c3          c3-1
    179                           6           5
    891571                        10          9
    246392311046971547            4           3
    12692574480911494768673177    6           5
    total local rows = 38 + c3

Beta generation/pairing as C7 §5.1-5.2 (`nfhilbert`
product, isotropy + span targets above, witnesses
exported). Likeliest search failures, in order: (1) v=3
span c3-1 — genuinely 3-adic square test at wild primes,
no template from Branch B (3 unramified there) or t=14;
t=6 pilot is the only precedent, scale its beta candidate
ranges before promising t=18. (2) v=2 span 17 from even
y0 — fallback rational y0=a/2^k per t8 §4. (3)
`nfhilbert`/`bnfisprincipal` cost at p~1.3e25 unknown;
stage timing in log decides, checkpoint per prime so a
timeout at the largest prime does not lose the rest.

## 4. Stacked matrix, pre-registered outcomes

    M = [ norm 7x(45+c3); local (38+c3)x(45+c3) ]
      : (45+c3) x (45+c3) over F2

    ker dim <= 15  PASS: threshold met. With Cl[2]=0
                   certified (unlikely, §2) dim Sel <= 15;
                   otherwise fake dim <= 15 and Coleman
                   needs rank<=15 generator span or Stoll
                   cond1-2 (§5 gate). Fake-only pass is
                   still progress: it is the Stoll input.
    ker dim = 16   MARGINAL: unit bound t-2 sharp. Selmer
                   alone does not bound rank <= 15. Options
                   as t8 §5: 4-descent/Sha[2], Coleman at
                   rank 16 = g-1 (annihilator dim 1, no
                   slack), MW-sieve hybrid, Stoll bypass.
    ker dim >= 17  STOP: contradicts unit bound if
                   normalisations match; diagnose beta span
                   (v=3 first) / pairing / S omission.
    d0 not in ker  STOP: pipeline bug.

No minimal-S cross-check exists (no anchor to drop, §2);
substitute cross-check: enlarged-S variant adding one
unramified prime with a (1,1) component (e.g. from mod-29
types) must give the same ker dim, or the S-omission
diagnosis in the STOP branch is untestable. Pre-register
the enlarged prime at export time, run only on PASS/
MARGINAL (it is a second CAS job, not free).

Export JSON general schema (`selmer_export_general.gp`,
SELMER_T=18, SELMER_S pinned to §2 list so any splitting
mismatch surfaces loudly, exploratory SELMER_THRESHOLD=99
first per zero-slack rule, canonical rerun on pass) +
F2KernelCert projection identities verified in Python;
(45+c3)^2 decide cost in Lean is a separate warning
(C13 45x45 precedent, t=18 is at least that) — measure
shape before committing instantiation.

## 5. Coleman p=5 + generator/Stoll gates

3|t, so p=3 is bad reduction (`deg gcd(g,g') mod 3 = 34`);
p=5 good reduction, `#C(F_5)=5` (alt-prime draft §1,
transcribed): affine disks `(0,0),(0,4),(1,0),(1,4)` plus
infinity. Branch A `y%12=0` gives **no mod-5 restriction**
— genuine 4-disk Chabauty, not a single endgame disk.
Known-point disks (0,0)/(0,4): rational centres (0,0)=D0
and (0,-1), parameter u=y, c0=0, **lead gate: some
annihilator row with 5∤a0**. Other disks (1,0)/(1,4):
centres Hensel-lifted P*, parameter u=y-1 (2x+1=±1 unit),
**lead gate: v5(c0)=0 for some row**, c0 = integral
(0,0)→P*. Backup primes rejected (alt-prime draft §1:
#C(F7)=15, #C(F11)=15, #C(F13)=17 — too many disks; the
t=15 p=11 Exact-3 backup does not exist at t=18). Gate
failure continuation: more rows → subdisk refinement →
MW sieve, not silent prime switch. Sage BBK Frobenius
34x34, genus 17: probe only after t=12 (genus 11) and
t=15 (genus 14) p=5 timing/RSS measured; extrapolate
before promising t=18 data. Lean delta: p5 bridge draft
shape (checked EXIT:0) with t=18 disk table; C3 disk
membership by mod-5 finite enumeration.

Generator gate (critical, all curves): annihilator rows
need explicit MW generators spanning rank r≤15, not just
Selmer bound. Known points give only D0. Parity: r ≡ s
mod 2 (mod CT2 labelled bridge), s=ker dim — search
target s−1 independent classes forces r=s; at s near 15
that is up to 14 extra classes, the largest generator
search in Branch A. Mumford divisor search design exists
for C13; t=18 version owed only if ker≤15 lands and Stoll
fails — do not pre-build it.

Stoll bypass: add `sigmaPairingMatrix` (37×(45+c3)
ambient pairing at P2, Σ = sigma·B is 37×s) to the export
**before the t=18 export runs** (`stoll_bypass_design.md`
§5) — retrofitting costs a second deg-35 CAS run, the
most expensive retrofit in Branch A. Cond1 ker Σ ⊆ ⟨d0⟩,
cond2 halving set; bypass consumes fake Selmer directly,
robust to uncertified h_K — at t=18, where certify is
not a plan (§2), Stoll is arguably the primary route and
the Selmer matrix should be designed as its input first,
Coleman generator input second.

## 6. Order of operations (main agent, serialized CAS)

1. Queue gate: C13 certify → C7 export → t=6 pilot →
   t=8 pilot outcomes known before t=18 spend (§0).
2. `nfinit(g36)`: settle index/basis/d_K/sign;
   `idealprimedec` at S_fin, above all at 3 (settles c3,
   §2-§3 dimensions, `-1-z` pinning). Gate 0 (§1)
   nfsubfields/polgalois on the same nf.
3. Quotient/subfield found → redesign before Selmer
   spend. None → record, proceed.
4. `bnfinit(g36)`: clgp, fu=17, tu, reg; GRH-labelled,
   timeout pre-registered (C19 112.9s is the only deg-35+
   calibration; wild 3-part may dominate). Timeout or
   nontrivial clgp → fake-dim/Stoll-only export design,
   no silent GRH upgrade, STATUS same turn.
5. Certify decision only on fast trivial clgp + C13
   calibration (§2); default is no certify attempt.
6. Ambient/D0/norm (§3) assertions; beta spans (v=3
   first, checkpointed per prime); stack M; sigma matrix;
   export + verifier; enlarged-S cross-check on PASS/
   MARGINAL only (§4).
7. Sage genus-17 p=5 probe (after t=12/t=15 scaling):
   D0 log, lead gates on known-span annihilator, labelled
   partial until MW span/Stoll cond1-2 certified.
8. Lean instantiation last ((45+c3)^2 decide cost
   measured first).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT/EXIT line, STATUS same turn
(agents.md). One heavy CAS at a time; t=18 queues behind
C13 certify, C7 export, t=6 and t=8 pilots, and the
3|t curves below it in that order.

## Friction footer

- Slowed by: index/basis/c3 all unknown (field draft
  SymPy timeouts), so every dimension is symbolic in c3
  and `-1-z` pinning cannot be decided here; large-prime
  splitting was again missing from the field draft —
  closed this session in ~1s total SymPy, third occurrence
  of the same gap (t=8, t=14, now t=18).
- Guessed: nothing numeric. bnfinit cost at deg 35/wild 3,
  nfhilbert cost at p~1.3e25, beta span at v=3 and v=2,
  subfield existence, and Sage genus-17 scaling are all
  gated unknowns, pre-registered above. c3 range not even
  estimated — a guessed c3 would contaminate every size
  quoted downstream.
- Rule that would help: field-data briefs require splitting
  types at **all** ramified primes regardless of size
  (t8/t14 rule, still not applied) and, for 3|t, either
  run `idealprimedec` at 3 via PARI or explicitly mark
  c3 as the blocking unknown in the draft headline, since
  pipeline dimensions, beta targets, and ambient pinning
  all block on it; pipeline briefs for composite degree
  state gate-0 (subfields) explicitly.
