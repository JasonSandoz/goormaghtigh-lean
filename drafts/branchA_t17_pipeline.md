# Branch A t=17 pipeline — Selmer + Coleman p=3

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS. Light Python
computations this session marked computed; rest is design
with pre-registered targets. Uncommitted until both walls
finish. Templates: `drafts/branchA_t8_selmer_pipeline.md`
(pilot, 3∤t shape), `drafts/branchA_t14_pipeline.md`,
`drafts/branchA_t16_t17_field_data.md` (field data),
`drafts/branchA_pipeline_generalization.md`,
`drafts/stoll_bypass_design.md` (sigma matrix, §5 below).

## 0. Position in Branch A order

Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
t=17: genus 16, degree 33, Exact-3/Chabauty threshold
`dim Sel^(2) <= t-3 = 14` (rank <= 14 = g-2 for Coleman).

t=17 is the paradox curve: **smallest S of any large t**
(only 3 ramified primes, §2; the generalization draft's
"if cofactor prime, jump queue" condition has now resolved
even better — odd disc part split as P25·P38, still only
two odd ramified primes) but **largest field difficulty**
(root disc ~149, `|d_K| ~ 5.2e71`, unit rank 16; field
draft §3: hardest Branch A field data by disc). Matrix
size (31×31, §4) is the smallest of t≥14; bnfinit/
bnfcertify cost is the whole risk. Queue: behind C13
certify, C7 export, t=8 pilot; ahead of t=14/t=16 for the
Selmer matrix *if* bnfinit returns inside its timebox
(§6), since every downstream step at t=17 is cheaper than
at t=14 (47×47) once units exist. Do not start t=17 CAS
before t=8 pilot outcome: if t=8 ker=6 (unit bound sharp),
t=17 prior shifts to ker=15 marginal and the marginal
machinery decision comes first.

Field (field draft §§1-6, computed/deduced there):
`K = Q[z]/(g34)`, `g34 = z^33 + 4(z^32+...+1)`, irreducible
(Newton at 2, slope -2/33), signature (1,16), unit rank
16, index `65536 = 2^16`, basis `1..z^16, z^17/2..z^32/2`,
`d_K = 2^32 * 3405562174779838581949267
      * 35742965420537345919218091786679028107`,
`|d_K| ~ 5.23e71`, log10|d_K| = 71.72, root disc ~149,
ramified `{2, P25, P38}` only, **3 unramified** (3∤disc
despite Branch A 3|y; 3∤t), 2 totally ramified (e=33).
No class/Selmer/rank data exists; none claimed here.
Norms: `N(-z)=4`, `N(-1-z)=3`, `N(-3-z)=1`,
`N(1-z)=-133 = -7*19` (7,19 unramified; no norm anchor
for ramified primes from 1-z).

Slack prior: ambient unit dim 17, repo unit bound
`t-2 = 15`, threshold 14 — zero-to-negative slack as all
Branch A. Pre-registered outcomes in §4.

## 1. Gate 0: quotient/subfield check (cheap, expected dead)

Degree 33 composite, but field draft §1 deduces Galois
group S33 (mod-23 type [5,28] gives a 5-cycle; tame e=2
ramification gives a transposition; Jordan) — label:
deduction, not computed. If S33 stands there are no
subfields and no Jacobian quotient shortcut, unlike t=14
where gate 0 is genuinely open. Cheap serialized confirm
only if it does not block the queue: `nfsubfields` on
`nfinit(g34)`; do **not** run `polgalois` at degree 33
(expensive, and S33 absence-of-subfields is all the
pipeline needs). A subfield found here would contradict
the §1 deduction — stop and recheck the mod-23 factor
type before any Selmer spend, since it would also reopen
the quotient route.

## 2. Normalisation and S set (pinned, C7/t8 shape)

Model `X^2 = 4f(y)+1`, desk `X = 2x+1`, `theta = 1/z`,
`delta(D0) = -z`, D0 = (0,0). Ambient S-unit, D0 counted,
torsion not subtracted (N0-N6). `disc(f) = disc(g34)`
(field draft §0), so model-bad primes = disc primes
`{2, P25, P38}`; index is pure 2-power, no 269-style
unramified index prime at t=17 (contrast C13). 3 included
as anchor/safety prime as C7/t8/t14; minimal-S cross-check
drops it. S is unusually small — no small odd ramified
prime at all; both odd S primes are ≥25 digits, so
`bnfisprincipal`/`nfhilbert` cost at P25/P38 is a named
unknown (§3), partially offset by there being only two.

Decomposition types all from field draft §5 (mod-p factor
degrees computed there; Dedekind valid: odd p, p ∤ index;
squared linear factor = (2,1); above 3 from mod-3 type
[1,16,16], §1):

    S_fin = {2, 3, P25, P38}
      P25 = 3405562174779838581949267
      P38 = 35742965420537345919218091786679028107
    above 2:   1 prime  (33,1)
    above 3:   3 primes (1,1),(1,16)x2
    above P25: 6 primes (2,1),(1,1)x2,(1,9)x2,(1,11)
    above P38: 4 primes (2,1),(1,6),(1,8),(1,17)
    |S_K| = 14        minimal S (drop 3): |S_K| = 11

    dim U   = 17
    dim U_S = 17 + 14 = 31   primary
            = 17 + 11 = 28   minimal
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]   (unknown)

(Generalization draft estimated dim ~25 assuming the
63-digit cofactor prime and ~3 primes above it; exact
count is 31 — splitting types were the missing input,
now closed from the field draft. Still the smallest
matrix of t≥14; size is not the risk, §0/§6.)

`Cl_S(K)[2]` unknown: h_K not computed, root disc ~149
is the largest in Branch A; bnfcertify unconditional is
not assumed feasible (field draft §3), C13 certify still
running at writing with no calibration. If clgp trivial
+ quotient/full certify returns 1: fake=true. If
Cl[2]≠0: matrix measures fake dim, true dim = fake +
dim ker psi, ker budget `14 - fake` — with zero slack
prior this is likely fatal to Exact-3 at t=17 unless
fake ≤ 13. Export must not assume h_K=1. Stoll bypass
(§5) is the hedge: it consumes fake Selmer directly.

## 3. Ambient basis, D0, norm + local rows

Ambient 31, pinned order as t8/t14:
`a0=-1`, `a1..a16` fundamental units (expect 16),
`a17 = pi_{P2} := z^17/2` (v_{P2} = 34-33 = 1),
`a18 = pi_{3,1} := -1-z` (N=3, (1,1) prime above 3),
remaining 12 via `bnfisprincipal`, e=0 asserted per slot
(nonzero e = h_K≠1 or matching bug — stop, switch to
bnfsunit ambient, record Cl_S presentation). Valuation
matrix identity on S_K asserted; coefficient rows in
power basis `1,z,...,z^32` (33 rationals — widest rows
in Branch A; export size dominated by 31×33 coeffs,
still trivial).

D0: `(z) = P2^2`, `-z/a17^2 = -4/z^33 = 1/(1+z+...+z^32)`
(using `z^33 = -4(1+...+z^32)`), decompose via
`bnfisunit`, d0 ∈ F2^31, assertions `d0 != 0`,
`d0 in ker M`. Rank≥1 witness prime search per pattern
29/19/11 (Branch B) — owed, cheap; note mod-19 type
[1,1,1,2,28] and mod-29 type [1,6,8,19] (field draft §1)
are candidate inputs, witness not claimed here.

Norm rows: sign + 4 valuations = 5×31, expected rank 5.
Local rows (C7 §5 derivation; v=2 target t-1=16, odd v
target #primes-above-v − 1):

    v     components  rows
    2     1           16
    3     3           2
    P25   6           5
    P38   4           3
    total local rows = 26

Beta generation/pairing as C7 §5.1-5.2 (`nfhilbert`
product, isotropy + span targets 16/2/5/3, witnesses
exported). Likeliest search failures, in order: (i) v=2
span 16 — largest v=2 target in Branch A so far (t14:
13); even-y0 search range must widen or fall back to
rational y0=a/2^k per t8 §4, pre-register the widening
before running, not after a short span. (ii)
`nfhilbert`/`bnfisprincipal` cost at P38 (~3.6e37):
no precedent this large in the pipeline (C19 P51 is
larger but unrun); stage timing in log decides, and
P25/P38 stages checkpoint separately so a timeout at P38
does not lose P25 rows.

## 4. Stacked matrix, pre-registered outcomes

    M = [ norm 5x31; local 26x31 ] : 31 x 31 over F2

    ker dim <= 14  PASS: threshold met (rank >= 17). With
                   Cl[2]=0 certified, dim Sel <= 14; Coleman
                   needs rank<=14 generator span (§5 gate).
    ker dim = 15   MARGINAL: unit bound t-2 sharp. Selmer
                   alone does not bound rank <= 14. Options
                   as t8 §5: 4-descent/Sha[2], Coleman at
                   rank 15 = g-1 (annihilator dim 1, no
                   slack), MW-sieve hybrid, Stoll bypass (§5).
    ker dim >= 16  STOP: contradicts unit bound if
                   normalisations match; diagnose beta span /
                   pairing / S omission first.
    d0 not in ker  STOP: pipeline bug.

Minimal-S cross-check: 28×28 (drop primes above 3, v3
norm row, v=3 local rows), same ker dim, d0 restricted.
Export JSON general schema (`selmer_export_general.gp`,
SELMER_T=17, SELMER_S pinned to §2 list so any splitting
mismatch surfaces loudly, exploratory
SELMER_THRESHOLD=99 first per zero-slack rule, canonical
rerun on pass) + F2KernelCert projection identities
verified in Python. 31×31 decide cost in Lean is below
the C13 45×45 precedent — measure shape at instantiation
anyway, do not assume.

## 5. Coleman p=3 + generator/Stoll gates

3∤t, good reduction at 3 (3∤disc). Desk points mod 3
**computed this session**: `(y,x) ∈ {(0,0),(0,2),(1,0),
(1,2),(2,1)}`, `#C(F_3)=6` with infinity (matches field
draft §7). Branch A endgame `y%12=0` ⇒ y≡0 mod 3, x≡0
or 2: two disks, rational centres (0,0)=D0 and (0,-1),
parameter y, c0=0, **lead gate: some annihilator row
with 3∤a0** — identical shape to t=8/t=14, genus 16.
Sage BBK Frobenius 32×32 is the largest 3∤t case except
t=20: probe only after t=8 genus-7 (and ideally t=14
genus-13) timing/RSS measured; extrapolate before
promising t=17 data. Selmer-gate first: no Coleman spend
if ker≥15 until marginal machinery is decided.

Generator gate (critical, all curves): annihilator rows
need explicit MW generators spanning rank r≤14, not just
Selmer bound. Known points give only D0. Parity: r ≡ s
mod 2 (mod CT2 labelled bridge), s=ker dim — search
target s−1 independent classes forces r=s; at s near 14
that search is far beyond C13 scale, so for t=17 the
Stoll bypass is not a fallback but the primary Coleman
input route unless ker lands far below threshold.
Mumford divisor search design exists for C13
(`c13_generator_search_design.md`); t=17 version owed
only if ker≤14 lands *and* Stoll cond1/cond2 fail.

Stoll bypass: add `sigmaPairingMatrix` (35×31 ambient
pairing at P2, Σ = sigma·B is 35×s) to the export
**before the t=17 export runs** (`stoll_bypass_design.md`
§5) — retrofitting costs a second CAS run, and at t=17
a second run may mean a second bnfinit at root-disc 149.
Cond1 ker Σ ⊆ ⟨d0⟩, cond2 halving set; bypass consumes
fake Selmer directly, robust to uncertified h_K —
particularly valuable at t=17 where certify is the
expensive unknown and generator search is unrealistic.

## 6. Order of operations (main agent, serialized CAS)

1. Gate 0 (§1): `nfsubfields` only if queue-free;
   expected no subfields (S33 deduction). Never blocks
   t=8/10/11.
2. `nfinit(g34)`: confirm d_K/index/sign/basis;
   `idealprimedec` at S_fin confirm §2 types (P38
   factorisation mod p was <1s in SymPy, field draft §8;
   PARI cost unmeasured).
3. `bnfinit(g34)`: clgp, fu=16, tu, reg; GRH-labelled.
   **Pre-registered timebox + checkpoint bnf to file
   before starting** — Bach bound ~327k (field draft
   estimate) is routine size, but unit rank 16 with
   unknown regulator at |d_K|~1e72 is the single largest
   compute unknown in Branch A. Timebox expiry ⇒ park
   t=17, record, move to t=16/t=14; do not let it starve
   the serial queue (C13 certify precedent).
4. Certify decision with C13 calibration in hand:
   quotient `bnfcertify(bnf,1)` first if clgp trivial
   (h_K=1 suffices; units uncertified flag exported).
   Timebox pre-registered; expiry → fake-dim-only export
   + Stoll route, not silent GRH upgrade.
5. Ambient/D0/norm (§3) assertions; beta spans (v=2
   widening pre-registered); stack M; minimal-S; sigma
   matrix; export + verifier. Checkpoint per S prime.
6. Sage genus-16 p=3 probe (after t=8/t=14 scaling
   data): D0 log, lead gate on known-span annihilator,
   labelled partial until Stoll cond1-2 certified.
7. Lean instantiation last (F2KernelCert 31×31 decide
   cost measured first).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT/EXIT line, STATUS same turn
(agents.md). One heavy CAS at a time; t=17 queues behind
C13 certify, C7 export, t=8 pilot in that order, and its
bnfinit timebox (§6.3) is agreed before it starts.

## Friction footer

- Slowed by: nothing material — field draft §§5/7 already
  contained all splitting types and point counts, so
  |S_K|/dim/rows were arithmetic, not computation. The
  generalization draft's dim~25 estimate (cofactor-prime
  assumption) vs exact 31 is the same estimate-vs-exact
  trap as t=14 (42 vs 47).
- Guessed: nothing numeric. bnfinit/bnfcertify cost at
  deg 33/root-disc 149, nfhilbert cost at P38~3.6e37,
  beta span 16 at v=2, and S33 (deduction in field
  draft) are all gated unknowns, pre-registered above.
- Rule that would help: pipeline briefs state the queue
  position and any pre-registered CAS timebox explicitly
  for outlier fields (t=17 smallest S, largest disc) —
  "jump queue if cofactor prime" in the generalization
  draft, read without the disc size, would have put the
  hardest bnfinit in Branch A at the front of the serial
  queue.
