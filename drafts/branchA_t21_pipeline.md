# Branch A t=21 pipeline — Selmer + Coleman p=5

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS. Light SymPy
computations this session marked computed; rest is design
with pre-registered targets. Uncommitted until both walls
finish. Templates: `drafts/branchA_t6_pipeline.md` (3|t
pilot), `drafts/branchA_t18_pipeline.md` (3|t, unknown
index/c3 shape), `drafts/branchA_t20_t21_field_data.md`
(field data), `drafts/coleman_alt_prime_3divt.md` (p=5),
`drafts/stoll_bypass_design.md` (sigma matrix, §5 below),
`drafts/known_points_table.md` (known points).

## 0. Position in Branch A order

Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`
(t=22 eliminated; tail leaves t<=22, so t=21 is needed).
t=21: genus 20, degree 41, Exact-3/Chabauty threshold
`dim Sel^(2) <= t-3 = 18` (rank <= 18 = g-2 for Coleman).
Generalization order: shared 7/13/19 → 8 → 10 → 11 → 14
→ 16/17 → 20 → 3|t by size (6, 9, 12, 15, 18, **21**).
t=21 is the last and hardest Branch A curve: largest genus,
largest field degree, 3 heavily ramified. Do not start
t=21 CAS before (a) t=6 pilot ker outcome (zero-slack
prior test for all 3|t), (b) C13 certify calibration,
(c) t=12/t=15/t=18 Sage p=5 scaling data, and (d) the
t=18 nfinit/bnfinit outcome at deg 35/wild 3 (the only
precedent for deg 41/wild 3). If t=6 ker=4 (unit bound
sharp), t=21 prior shifts to ker=19 marginal and the
marginal machinery decision comes first.

Field (field draft §§1-6, computed there):
`K = Q[z]/(g42)`, `g42 = z^41 + 4(z^40+...+1)`, irreducible
(Newton at 2, slope -2/41, gcd 1: irreducible over Q2;
mod-29/mod-13 factor-type pair), signature (1,20), unit
rank 20, 2 totally ramified (e=41),
`disc(g42) = 2^80 * 3^41 * 167 * 197 * 31195559
             * 142894667505048616705541866041522669838804523099527`
(106 digits, fully factored, P51 prime). **Index and
integral basis NOT computed** (SymPy integral_basis timed
out 280s at deg 41; do not retry — PARI nfinit is the
route). Known exactly: index `= 2^a * 3^b`, a<=40, b<=20
(odd exponent-1 primes ramify, p ∤ index, v_p(d_K)=1);
`v3(d_K) = 41 - 2b` is odd, so 3 ramifies regardless;
`v2(d_K) = 80 - 2a`. Root-disc scenarios (computed this
session, index `= 2^20 * 3^b`, the half-power 2-part prior
from smaller t — prior only, not data): b=0 root ~194,
b=10 root ~113, b=20 root ~66; log10|d_K| 93.8/84.2/74.7.
Even the best case is a very large-discriminant deg-41
field; landscape verdict stands: quotient/mixed cuts
before deg-41 Selmer, Selmer unlikely certifiable. No
class/Selmer/rank data exists; none claimed here. Norms:
`N(-z)=4`, `N(-1-z)=3`, `N(-3-z)=1`, `N(1-z)=-165=-3*5*11`
(field draft §6). Known rational points exactly
`(y,x)=(0,0),(0,-1),∞` known (known_points_table; same
three at every t, completeness is the closure target).

Slack prior: ambient unit dim 21, repo unit bound
`t-2 = 19`, threshold 18 — zero-to-negative slack as all
Branch A. Local cuts must remove ≥3 from the unit part
alone before any Cl_S[2] slack. Pre-registered outcomes §4.

## 1. Gate 0: no subfields; mixed cuts only

Degree 41 is **prime**: no nontrivial subfields, so the
t=14/t=18 quotient gate is vacuous here — record that and
do not spend a `nfsubfields`/`polgalois` job on it (nfinit
is still owed for index/basis/decomposition of 3, §6).
What composite t=21=3*7 does give is mixed cuts only:
no pullback, only `R_{2d} | x^2+x+1` divisibility for
d|t, d∈{3,7}. Check whether small-t d=3 and Branch B d=7
curve data, once landed, cut the t=21 slice before Selmer
spend; design owed only if those outcomes make it live.
Gate 0 must not block the C13/C7/t=6 CAS queue.

## 2. Normalisation and S set (pinned, C7/t6 shape)

Model `X^2 = 4f(y)+1`, desk `X = 2x+1`, `theta = 1/z`,
`delta(D0) = -z`, D0 = (0,0). Ambient S-unit, D0 counted,
torsion not subtracted (N0-N6). Model-bad primes = disc
primes; all six are ramified, so **no removable anchor
prime and no minimal-S variant** (t6/t18 shape, contrast
t=8/t=14 where 3 is an anchor). 269 lesson: include every
disc prime in S; here that is automatic. Index primes
beyond {2,3} are excluded for odd p≠3 by the exponent-1
argument; 2 and 3 are already in S.

Decomposition types: 167, 197, 31195559 from field draft
§5; P51 **computed this session** (SymPy `factor_list`
mod P51, 1.2s, Dedekind valid: odd p, p ∤ index by
exponent-1 argument; squared linear factor = (2,1);
degree sum 2+3+15+21=41). The three smaller types were
re-verified this session (≤0.2s each, sums check to 41):

    S_fin = {2, 3, 167, 197, 31195559,
             142894667505048616705541866041522669838804523099527}
    above 2:          1 prime  (41,1)
    above 3:          c3 primes, UNKNOWN
                      (g42 mod 3 factor-type shadow
                       [(1,2),(1,3),(6,3),(6,3)]
                       is power-basis only, 3 | index
                       open; idealprimedec required,
                       wild ramification, v3(disc)=41)
    above 167:        4 primes (2,1),(1,1),(1,3),(1,35)
    above 197:        3 primes (2,1),(1,17),(1,22)
    above 31195559:   4 primes (2,1),(1,6),(1,14),(1,19)
    above P51:        4 primes (2,1),(1,3),(1,15),(1,21)
    |S_K| = 16 + c3       (no minimal-S variant)

    dim U   = 21
    dim U_S = 21 + (16 + c3) = 37 + c3
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]   (unknown)

Everything dimensional is symbolic in c3 until
`idealprimedec(nf,3)` lands (t6 rule). c3 also decides
whether `-1-z` (N=3) is a single-prime uniformizer or
spread over several primes above 3 (§3). The
generalization draft's ~42 estimate for dim U_S would
correspond to c3≈5; that is an estimate, not data — do
not quote 42 as the ambient dim.

`Cl_S(K)[2]` unknown and likely to stay that way:
bnfcertify is **not a plan** at deg 41/root-disc ≥66
(field draft §7); even GRH-conditional bnfinit is
uncertain (C19 took 112.9s at deg 37 with trivial clgp
and 3 unramified; t=21 is larger with a wild 3-part).
Plan on fake-dim export + Stoll (§5) as the primary
route, with certify attempted only if bnfinit returns
trivial clgp fast and C13 calibration says quotient
certify is cheap at this scale. If Cl[2]≠0 or
uncertified: matrix measures fake dim, true dim =
fake + dim ker psi, ker budget `18 - fake` — with zero
slack prior, fake ≥ 19 is fatal to Exact-3 at t=21.
Export must not assume h_K=1, and GRH-conditional flags
must survive into every downstream claim (no silent
upgrade).

## 3. Ambient basis, D0, norm + local rows

Ambient 37+c3, pinned order as t6/t18:
`a0=-1`, `a1..a20` fundamental units (expect 20, GRH flag
attached), `a21 = pi_{P2} := z^21/2` (v_{P2} = 42-41 = 1,
since v_{P2}(z)=2, e=41), remaining 15+c3 via
`bnfisprincipal`, e=0 asserted per slot (nonzero e =
h_K≠1 or matching bug — stop, switch to bnfsunit ambient,
record Cl_S presentation). `-1-z` (N=3) is **not pinned**
until c3 and the 3-decomposition land: if a single (1,1)
prime above 3 carries it, pin it as that slot; if spread,
leave it to bnfisprincipal slots and record its valuation
vector as a consistency check. Valuation matrix identity
on S_K asserted; coefficient rows in power basis
`1,z,...,z^40` (41 rationals — largest coefficient export
in Branch A; JSON size is a real cost, measure it).

D0: `(z) = P2^2`, `-z/a21^2 = -4/z^42`, decompose via
`bnfisunit`, d0 ∈ F2^(37+c3), assertions `d0 != 0`,
`d0 in ker M`. Rank≥1 witness prime search per pattern
29/19/11 (Branch B) — owed, cheap; mod-p factor types in
field draft §1 (e.g. mod 11 has linear factors) are
starting points, non-square test still owed.

Norm rows: sign + 6 valuations = 7×(37+c3), expected
rank 7. Local rows (C7 §5 derivation; v=2 target t-1=20,
odd v target #primes-above-v − 1):

    v            components  rows
    2            1           20
    3            c3          c3-1
    167          4           3
    197          3           2
    31195559     4           3
    P51          4           3
    total local rows = 30 + c3

Beta generation/pairing as C7 §5.1-5.2 (`nfhilbert`
product, isotropy + span targets above, witnesses
exported). Likeliest search failures, in order: (1) v=3
span c3-1 — genuinely 3-adic square test at wild primes,
no template from Branch B (3 unramified there); t=6/t=18
pilots are the only precedents, scale their beta
candidate ranges before promising t=21. (2) v=2 span 20
from even y0 — largest v=2 target in Branch A; fallback
rational y0=a/2^k per t8 §4. (3) `nfhilbert`/
`bnfisprincipal` cost at P51 (~1.4e50) unknown; stage
timing in log decides, checkpoint per prime so a timeout
at P51 does not lose the rest.

## 4. Stacked matrix, pre-registered outcomes

    M = [ norm 7x(37+c3); local (30+c3)x(37+c3) ]
      : (37+c3) x (37+c3) over F2

    ker dim <= 18  PASS: threshold met. With Cl[2]=0
                   certified (unlikely, §2) dim Sel <= 18;
                   otherwise fake dim <= 18 and Coleman
                   needs rank<=18 generator span or Stoll
                   cond1-2 (§5 gate). Fake-only pass is
                   still progress: it is the Stoll input.
    ker dim = 19   MARGINAL: unit bound t-2 sharp. Selmer
                   alone does not bound rank <= 18. Options
                   as t8 §5: 4-descent/Sha[2], Coleman at
                   rank 19 = g-1 (annihilator dim 1, no
                   slack), MW-sieve hybrid, Stoll bypass.
    ker dim >= 20  STOP: contradicts unit bound if
                   normalisations match; diagnose beta span
                   (v=3 first) / pairing / S omission.
    d0 not in ker  STOP: pipeline bug.

No minimal-S cross-check exists (no anchor to drop, §2);
substitute cross-check: enlarged-S variant adding one
unramified prime with a (1,1) component (e.g. from mod-11
types, field draft §1) must give the same ker dim, or the
S-omission diagnosis in the STOP branch is untestable.
Pre-register the enlarged prime at export time, run only
on PASS/MARGINAL (it is a second CAS job, not free).

Export JSON general schema (`selmer_export_general.gp`,
SELMER_T=21, SELMER_S pinned to §2 list so any splitting
mismatch surfaces loudly, exploratory SELMER_THRESHOLD=99
first per zero-slack rule, canonical rerun on pass) +
F2KernelCert projection identities verified in Python;
(37+c3)^2 decide cost in Lean is a separate warning
(C13 45x45 precedent) — measure shape before committing
instantiation. Sigma matrix (§5) must be in the export
before it runs.

## 5. Coleman p=5 + generator/Stoll gates

3|t, so p=3 is bad reduction (`deg gcd(g,g') mod 3 = 40`,
recomputed this session); p=5 good reduction (gcd degree
0 mod 5, recomputed), `#C(F_5)=6`: affine disks
`(0,0),(0,4),(1,2),(2,1),(2,3)` plus infinity (alt-prime
draft §1; disk list and `f_t(y) mod 5 = 0,1,2,3,4` for
y=0..4 recomputed this session). Branch A `y%12=0` gives
**no mod-5 restriction** — genuine 5-disk Chabauty, not a
single endgame disk. Known-point disks (0,0)/(0,4):
rational centres (0,0)=D0 and (0,-1), parameter u=y,
c0=0, **lead gate: some annihilator row with 5∤a0**.
Ramified disk (1,2): parameter u=x-2 (`f_t'(1)≡1 mod 5`,
alt-prime draft), centre Hensel-lifted P*, **lead gate:
v5(c0)=0 for some row**, c0 = integral (0,0)→P*. Other
disks (2,1)/(2,3): parameter u=y-2 (2x+1=±3 unit),
same v5(c0)=0 gate. Backup primes rejected (alt-prime
draft §1: #C(F7)=15, too many disks; no t=15-style p=11
Exact-3 backup is recorded at t=21 — check before
assuming one). Gate failure continuation: more rows →
subdisk refinement → MW sieve, not silent prime switch.
Sage BBK Frobenius 40x40, genus 20: largest in the
project, unbenchmarked; probe only after t=12 (genus 11),
t=15 (genus 14) and t=18 (genus 17) p=5 timing/RSS
measured and extrapolated inside RAM (7.8 GiB, serialize
Sage like Lean/CAS) — do not promise t=21 Coleman data
before that extrapolation. Lean delta: p5 bridge draft
shape (checked EXIT:0) with t=21 disk table incl. the
ramified (1,2) u=x-2 parameter; C3 disk membership by
mod-5 finite enumeration.

Generator gate (critical, all curves): annihilator rows
need explicit MW generators spanning rank r≤18, not just
Selmer bound. Known points give only D0. Parity: r ≡ s
mod 2 (mod CT2 labelled bridge), s=ker dim — search
target s−1 independent classes forces r=s; at s near 18
that is up to 17 extra classes, the largest generator
search in the project. Mumford divisor search design
exists for C13; t=21 version owed only if ker≤18 lands
and Stoll fails — do not pre-build it.

Stoll bypass: add `sigmaPairingMatrix` (43×(37+c3)
ambient pairing at P2, Σ = sigma·B is 43×s) to the export
**before the t=21 export runs** (`stoll_bypass_design.md`
§5, `sigma_export_patch.md`) — retrofitting costs a
second deg-41 CAS run, the most expensive retrofit in
Branch A. Cond1 ker Σ ⊆ ⟨d0⟩, cond2 halving set; bypass
consumes fake Selmer directly, robust to uncertified
h_K — at t=21, where certify is not a plan (§2), Stoll
is arguably the primary route and the Selmer matrix
should be designed as its input first, Coleman generator
input second. Note the user-supplied sigma snippet
(2026-12-19) is valuation-rows-only with no unit
characters and does not by itself give this matrix; the
nfhilbert pairing design in sigma_export_patch.md is the
one to implement (audit owed at integration).

## 6. Order of operations (main agent, serialized CAS)

1. Queue gate: C13 certify → C7 export → t=6 pilot →
   t=8 pilot → 3|t curves below 21 outcomes known before
   t=21 spend (§0).
2. `nfinit(g42)`: settle index/basis/d_K/sign;
   `idealprimedec` at S_fin, above all at 3 (settles c3,
   §2-§3 dimensions, `-1-z` pinning). No gate-0 subfield
   job (deg 41 prime, §1); mixed-cut check (d=3,7) is
   paper work, not CAS.
3. `bnfinit(g42)`: clgp, fu=20, tu, reg; GRH-labelled,
   timeout pre-registered (C19 112.9s at deg 37/3
   unramified is the only calibration; wild 3-part and
   deg 41 may dominate). Timeout or nontrivial clgp →
   fake-dim/Stoll-only export design, no silent GRH
   upgrade, STATUS same turn.
4. Certify decision only on fast trivial clgp + C13
   calibration (§2); default is no certify attempt.
5. Ambient/D0/norm (§3) assertions; beta spans (v=3
   first, checkpointed per prime); stack M; sigma matrix;
   export + verifier; enlarged-S cross-check on PASS/
   MARGINAL only (§4).
6. Sage genus-20 p=5 probe (after t=12/t=15/t=18
   scaling): D0 log, lead gates on known-span annihilator,
   labelled partial until MW span/Stoll cond1-2 certified.
7. Lean instantiation last ((37+c3)^2 decide cost
   measured first).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT/EXIT line, STATUS same turn
(agents.md). One heavy CAS at a time; t=21 queues behind
C13 certify, C7 export, t=6 and t=8 pilots, and every
3|t curve below it in that order. It is the last Branch A
curve by design: every earlier outcome (ker prior, c3
behaviour, bnfinit cost at wild 3, Sage p=5 scaling)
reprices t=21 before any spend.

## Friction footer

- Slowed by: index/basis/c3 all unknown (field draft
  SymPy timeouts), so every dimension is symbolic in c3
  and `-1-z` pinning cannot be decided here; P51
  decomposition was missing from the field draft — closed
  this session in 1.2s SymPy `factor_list` mod P51 (the
  field draft had skipped it as light-CAS scope; it was
  in fact cheap, fourth occurrence of the splitting gap:
  t=8, t=14, t=18, now t=21).
- Guessed: nothing numeric. bnfinit cost at deg 41/wild 3,
  nfhilbert cost at P51, beta span at v=3 and v=2 (target
  20), c3, and Sage genus-20 scaling are all gated
  unknowns, pre-registered above. Root-disc scenarios use
  the half-power index prior, labelled as prior; c3 range
  not even estimated — a guessed c3 would contaminate
  every size quoted downstream (generalization ~42 not
  quoted as data).
- Rule that would help: field-data briefs require splitting
  types at **all** ramified primes regardless of size,
  including 50-digit primes (mod-p factorisation of a
  deg-41 polynomial was 1.2s — size of p is not the cost
  driver), and for 3|t either run `idealprimedec` at 3 via
  PARI or mark c3 as the blocking unknown in the draft
  headline; pipeline briefs state degree primality so
  gate-0 (subfields) is not copied from composite-degree
  templates where it is vacuous.
