# Branch A t=16 pipeline — Selmer + Coleman p=3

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
t=16: genus 15, degree 31, Exact-3/Chabauty threshold
`dim Sel^(2) <= t-3 = 13` (rank <= 13 = g-2 for Coleman).
Generalization order: shared 7/13/19 → 8 → 10 → 11 → 14 →
**16/17** → 20 → 3|t curves. t=17 (only 3 ramified primes,
field draft §5) may jump ahead of t=16 in the CAS queue;
that does not change this design. Do not start t=16 CAS
before the t=8 pilot outcome is known — if t=8 ker=6
(unit bound sharp), the t=16 prior shifts to ker=14
marginal and the marginal-machinery decision comes first.

Field (field draft §§1-6, computed/deduced there):
`K = Q[z]/(g32)`, `g32 = z^31 + 4(z^30+...+1)`, irreducible
(Newton at 2, slope -2/31), signature (1,15), unit rank 15,
index `32768 = 2^15`, basis `1..z^15, z^16/2..z^30/2`
(deduction, nfinit confirmation owed),
`d_K = -2^30 * 7 * 101 * 107 * 8651143 * P46`,
`P46 = 3093114177462977494686107993820441047204845537`,
`|d_K| ~ 2.2e66`, root discriminant ~138, ramified
`{2,7,101,107,8651143,P46}`, **3 unramified** (3∤disc
despite Branch A 3|y), 2 totally ramified (e=31). No
class/Selmer/rank data exists; none claimed here. Norms:
`N(-z)=4`, `N(-1-z)=3`, `N(-3-z)=1`, `N(1-z)=-125`
(field draft §6).

No gate-0 quotient check needed: degree 31 is prime, so
no subfields; Galois group deduced S31 in field draft §1
(labelled deduction). Contrast t=14 (degree 27 composite).

Slack prior: ambient unit dim 16, repo unit bound
`t-2 = 14`, threshold 13 — zero-to-negative slack as all
Branch A. Pre-registered outcomes in §4.

## 1. Normalisation and S set (pinned, C7/t8 shape)

Model `X^2 = 4f(y)+1`, desk `X = 2x+1`, `theta = 1/z`,
`delta(D0) = -z`, D0 = (0,0). Ambient S-unit, D0 counted,
torsion not subtracted (N0-N6). `disc(f) = disc(g32)`, so
model-bad primes = disc primes; index is pure 2-power, no
269-style unramified index prime at t=16 (contrast C13).
3 included as anchor/safety prime as C7/t8; minimal-S
cross-check drops it.

Decomposition types: ramified primes from field draft §5;
above 3 from mod-3 factor type `[1,2,2,2,4,4,8,8]`
(field draft §1). Degree sums rechecked this session
(each row sums to 31):

    S_fin = {2, 3, 7, 101, 107, 8651143, P46}
    above 2:       1 prime  (31,1)
    above 3:       8 primes (1,1),(1,2)x3,(1,4)x2,(1,8)x2
                   [degrees 1,2,2,2,4,4,8,8]
    above 7:       7 primes (2,1),(1,3)x2,(1,4)x2,(1,5),(1,10)
    above 101:     6 primes (2,1),(1,1),(1,3),(1,7),(1,8),(1,10)
    above 107:     3 primes (2,1),(1,12),(1,17)
    above 8651143: 5 primes (2,1),(1,3),(1,4),(1,7),(1,15)
    above P46:    10 primes (2,1),(1,1)x6,(1,3),(1,6),(1,14)
    |S_K| = 40        minimal S (drop 3): |S_K| = 32

    dim U   = 16
    dim U_S = 16 + 40 = 56   primary
            = 16 + 32 = 48   minimal
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]   (unknown)

(Generalization draft estimated dim ~40 from an unfactored
cofactor; exact count is 56 — full disc factorisation and
splitting types were the missing inputs, now closed.
Matrix size is not the risk; see §4. Note 56x56 exceeds
C19's 52x52, the largest Branch B matrix.)

`Cl_S(K)[2]` unknown: h_K not computed, root disc ~138
and `|d_K| ~ 2.2e66` put bnfinit/bnfcertify beyond C13
league (field draft §3: Bach bound ~2.8e5, unit rank 15;
bnfcertify unconditional not assumed feasible). If clgp
trivial + quotient/full certify returns 1: fake=true.
If Cl[2]≠0: matrix measures fake dim, true dim =
fake + dim ker psi, ker budget `13 - fake` — with zero
slack prior this is likely fatal to Exact-3 at t=16
unless fake ≤ 12. Export must not assume h_K=1; the
Stoll route (§5), which consumes fake Selmer directly,
is the hedge if certify is infeasible.

## 2. Ambient basis, D0, norm + local rows

Ambient 56, pinned order as t8 §3:
`a0=-1`, `a1..a15` fundamental units (expect 15),
`a16 = pi_{P2} := z^16/2` (v_{P2} = 32-31 = 1),
`a17 = pi_{3,1} := -1-z` (N=3, the (1,1) prime above 3),
remaining 38 via `bnfisprincipal`, e=0 asserted per slot
(nonzero e = h_K≠1 or matching bug — stop, switch to
bnfsunit ambient, record Cl_S presentation). Valuation
matrix identity on S_K asserted; coefficient rows in
power basis `1,z,...,z^30` (31 rationals).

D0: `(z) = P2^2`, `-z/a16^2 = -4/z^31 = 1/(1+z+...+z^30)`,
decompose via `bnfisunit`, d0 ∈ F2^56, assertions
`d0 != 0`, `d0 in ker M`. Rank≥1 witness prime search
per pattern 29/19/11 (Branch B) — owed, cheap.

Norm rows: sign + 7 valuations = 8×56, expected rank 8.
Local rows (C7 §5 derivation; v=2 target t-1=15, odd v
target #primes-above-v − 1):

    v          components  rows
    2          1           15
    3          8           7
    7          7           6
    101        6           5
    107        3           2
    8651143    5           4
    P46        10          9
    total local rows = 48

Beta generation/pairing as C7 §5.1-5.2 (`nfhilbert`
product, isotropy + span targets 15/7/6/5/2/4/9,
witnesses exported). Likeliest search failures: v=2 span
15 from even y0 (fallback rational y0=a/2^k per t8 §4)
and P46 span 9. `nfhilbert`/`bnfisprincipal` cost at
p~3.1e45 is the largest such prime in Branch A so far
(t14 max ~1.7e15, C19 P51 comparable); stage timing in
log decides, checkpoint ambient generators to file so a
late failure does not rerun the P46 slots.

## 3. Stacked matrix, pre-registered outcomes

    M = [ norm 8x56; local 48x56 ] : 56 x 56 over F2

    ker dim <= 13  PASS: threshold met (rank >= 43). With
                   Cl[2]=0 certified, dim Sel <= 13; Coleman
                   needs rank<=13 generator span (§5 gate).
    ker dim = 14   MARGINAL: unit bound t-2 sharp. Selmer
                   alone does not bound rank <= 13. Options
                   as t8 §5: 4-descent/Sha[2], Coleman at
                   rank 14 = g-1 (annihilator dim 1, no
                   slack), MW-sieve hybrid, Stoll bypass (§5).
    ker dim >= 15  STOP: contradicts unit bound if
                   normalisations match; diagnose beta span /
                   pairing / S omission first.
    d0 not in ker  STOP: pipeline bug.

Minimal-S cross-check: 48×48 (drop primes above 3, v3
norm row, v=3 local rows), same ker dim, d0 restricted.
Export JSON general schema (`selmer_export_general.gp`,
SELMER_T=16, SELMER_S pinned to §1 list so any splitting
mismatch surfaces loudly, exploratory
SELMER_THRESHOLD=99 first per zero-slack rule, canonical
rerun on pass) + F2KernelCert projection identities
verified in Python; 56×56 decide cost in Lean exceeds
the C13 45×45 precedent — measure shape before committing
instantiation, consider row-blocked certificate.

## 4. Coleman p=3 + generator/Stoll gates

3∤t, good reduction at 3. Desk points mod 3 **computed
this session**: `(y,x) ∈ {(0,0),(0,2),(2,1)}`,
`#C(F_3)=4` with infinity (matches field draft §7).
Branch A endgame `y%12=0` ⇒ y≡0 mod 3, x≡0 or 2: two
disks, rational centres (0,0)=D0 and (0,-1), parameter y,
c0=0, **lead gate: some annihilator row with 3∤a0** —
identical shape to t=8/t=14, genus 15. The (2,1) disk is
not an endgame disk; no data owed there. Sage BBK
Frobenius 30×30: probe only after t=8 genus-7 (and
ideally t=14 genus-13) timing/RSS measured; extrapolate
before promising t=16 data.

Generator gate (critical, all curves): annihilator rows
need explicit MW generators spanning rank r≤13, not just
Selmer bound. Known points give only D0. Parity: r ≡ s
mod 2 (mod CT2 labelled bridge), s=ker dim — search
target s−1 independent classes forces r=s. Mumford
divisor search design exists for C13
(`c13_generator_search_design.md`); t=16 version owed
only if ker≤13 lands and Stoll fails.

Stoll bypass: add `sigmaPairingMatrix` (33×56 ambient
pairing at P2, Σ = sigma·B is 33×s) to the export
**before the t=16 export runs** (`stoll_bypass_design.md`
§5) — retrofitting costs a second CAS run at P46 prices.
Cond1 ker Σ ⊆ ⟨d0⟩, cond2 halving set; bypass consumes
fake Selmer directly, robust to uncertified h_K —
particularly valuable at t=16 where certify at root
disc ~138 is the expensive unknown.

## 5. Order of operations (main agent, serialized CAS)

1. `nfinit(g32)`: confirm d_K/index/sign/basis (§0
   deduction); `idealprimedec` at S_fin confirm §1 types.
   (No gate-0: degree 31 prime, §0.)
2. `bnfinit(g32)`: clgp, fu=15, tu, reg; GRH-labelled.
   Bach bound ~2.8e5 (field draft estimate) — factor
   base routine size, time unmeasured at deg 31/unit
   rank 15. Pre-register budget + kill criterion and
   checkpoint bnf to file before starting (field draft
   §7 step 3).
3. Certify decision with C13/t14 calibration in hand:
   quotient `bnfcertify(bnf,1)` first if clgp trivial
   (h_K=1 suffices; units uncertified flag exported).
   Timebox pre-registered; expiry → fake-dim-only export
   + Stoll route, not silent GRH upgrade.
4. Ambient/D0/norm (§2) assertions, P46 slots
   checkpointed; beta spans; stack M; minimal-S; sigma
   matrix; export + verifier.
5. Sage genus-15 p=3 probe (after t=8/t=14 scaling
   data): D0 log, lead gate on known-span annihilator,
   labelled partial until MW span/Stoll cond1-2 certified.
6. Lean instantiation last (F2KernelCert 56×56 decide
   cost measured first).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT/EXIT line, STATUS same turn
(agents.md). One heavy CAS at a time; t=16 queues behind
C13 certify, C7 export, t=8 pilot, and the t=10/11/14
(and possibly t=17) Selmer runs in that order.

## Friction footer

- Slowed by: nothing material — field draft already had
  full disc factorisation and all splitting types
  (including P46), so exact dims (56, not the
  generalization estimate ~40) fell out by addition;
  only degree-sum recheck and mod-3 desk points were
  computed here. Contrast t=8/t=14, where large-prime
  splitting was missing.
- Guessed: nothing numeric. bnfinit/bnfcertify cost at
  deg 31/root-disc 138, nfhilbert/bnfisprincipal cost at
  P46~3.1e45, beta spans 15 at v=2 and 9 at P46, and
  Sage genus-15 scaling are gated unknowns,
  pre-registered above.
- Rule that would help: pipeline briefs state whether
  the field draft is complete (disc factored + all
  splitting types) or which pieces are missing, since
  that determines whether the pipeline agent must budget
  light computation or can go straight to design; and
  generalization-draft size estimates should be quoted
  with their missing-input caveat, never as sizes
  (t=16 estimate ~40 vs exact 56).
