# Branch A t=15 pipeline — Selmer (threshold 12, zero slack) + Coleman p=5 (p=11 backup)

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS. Light SymPy
computations this session marked computed; rest is design
with pre-registered targets. Uncommitted until both walls
finish. Templates: `drafts/branchA_t6_pipeline.md` (3|t
pilot), `drafts/branchA_t14_pipeline.md` (large root disc),
`drafts/branchA_t14_t15_field_data.md` (field data),
`drafts/coleman_alt_prime_3divt.md` (p=5 disks/gates),
`drafts/stoll_bypass_design.md` (sigma matrix, §5).

## 0. Position and headline risks

Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
t=15: genus 14, degree 29, Exact-3/Chabauty threshold
`dim Sel^(2) <= t-3 = 12` (rank <= 12 = g-2 for Coleman).
3|t order (generalization + alt-prime drafts): t=6 pilot →
t=12/t=9 Coleman probes → **t=15** → t=18 → t=21. Do not
start t=15 CAS before the t=6 Selmer outcome and a genus
≥8 Sage p=5 scaling measurement exist: t=15 combines the
two expensive unknowns (ramified-3 local rows, root disc
~118 certify) at genus 14, and both are priced cheaper at
t=6/t=12 first.

Field (field draft §§1-6, computed there): `K = Q[z]/(g30)`,
`g30 = z^29 + 4(z^28+...+1)`, irreducible (Newton at 2;
also irreducible mod 5), signature (1,14), unit rank 14,
index `49152 = 2^14*3`, basis `1..z^14, z^15/2..z^27/2`
plus one mixed element (field draft §3),
`d_K = 2^28 * 3^28 * 3559559 * 338336653 * 43188611737
      * 3606249139079`,
`|d_K| ~ 1.15e60`, root disc ~117.8, ramified
`{2,3,3559559,338336653,43188611737,3606249139079}`,
2 totally ramified (e=29), **3 heavily ramified**
(v3(d_K)=28, 3 | index). Degree 29 prime: no subfields,
no quotient shortcut (S_29 deduced in field draft §1,
labelled deduction) — unlike t=14 there is no gate 0;
descent is the route. No class/Selmer/rank data exists;
none claimed here. Norms: `N(-z)=4`, `N(-1-z)=3`,
`N(-3-z)=1`, `N(1-z)=117=9*13` (field draft §6).

Slack prior: ambient unit dim 15, repo unit bound
`t-2 = 13`, threshold 12 — zero slack as all Branch A.
Pre-registered outcomes in §4.

## 1. Normalisation and S set (pinned, C7/t6 shape)

Model `X^2 = 4f(y)+1`, desk `X = 2x+1`, `theta = 1/z`,
`delta(D0) = -z`, D0 = (0,0). Ambient S-unit, D0 counted,
torsion not subtracted (N0-N6). `disc(f) = disc(g30)`
(field draft §0), so model-bad primes = disc primes
`{2,3,3559559,338336653,43188611737,3606249139079}` —
all six in S, no omission to justify (269 lesson), and
no separate anchor prime: 3 is bad and ramified, so
there is **no minimal-S cross-check** at t=15 (contrast
t=14; same as t=6). Index has odd part 3, but 3 ∈ S
already, so no 269-style unramified index prime either.

Decomposition types: 2 and 3559559 from field draft §5;
the three larger ramified primes **computed this
session** (SymPy `factor_list` mod p, ≤0.3s each,
Dedekind valid: odd p, p ∤ index=2^14*3; squared linear
factor = (2,1), v_p(d_K)=1 tame):

    S_fin = {2, 3, 3559559, 338336653,
             43188611737, 3606249139079}
    above 2:            1 prime  (29,1)
    above 3:            c3 primes, (e,f) UNKNOWN
    above 3559559:      4 primes (2,1),(1,9)x3
    above 338336653:    5 primes (2,1),(1,1)x2,(1,2),(1,23)
    above 43188611737:  5 primes (2,1),(1,2),(1,4)x2,(1,17)
    above 3606249139079:4 primes (2,1),(1,2),(1,7),(1,18)
    |S_K| = 19 + c3

    dim U   = 15
    dim U_S = 15 + 19 + c3 = 34 + c3
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]   (unknown)

3 is the structural unknown, exactly as t=6: v3(d_K)=28
and 3 | index, so Dedekind does not apply and the mod-3
factor type [1,1,4,4] with multiplicities [2,3,3,3]
(field draft §5) is only the power-basis shadow. c3 and
the (e,f) types come from `idealprimedec(nf,3)` in the
serialized queue (§6 step 2); everything below is
symbolic in c3 until then. Do not import t=6 or t=14
local data at 3 — no template exists.

`Cl_S(K)[2]` unknown: h_K not computed, root disc ~118
puts bnfcertify in C13-or-harder league (C13 certify
still running at writing, no calibration). If clgp
trivial + quotient/full certify returns 1: fake=true.
If Cl[2]≠0: matrix measures fake dim, true dim =
fake + dim ker psi, ker budget `12 - fake` — zero-slack
prior makes this likely fatal unless fake ≤ 11. Export
must not assume h_K=1.

## 2. Ambient basis, D0, norm + local rows

Ambient 34+c3, pinned order as t6/t14:
`a0=-1`, `a1..a14` fundamental units (expect 14),
`a15 = pi_{P2} := z^15/2` (v_{P2} = 30-29 = 1).
`-1-z` (N=3) is **not** pinned: 3 ramified with unknown
decomposition, so its support above 3 is unknown until
step 2 — it enters via `bnfisprincipal` matching like
every other slot. Remaining 18+c3 slots via
`bnfisprincipal`, e=0 asserted per slot (nonzero e =
h_K≠1 or matching bug — stop, switch to bnfsunit
ambient, record Cl_S presentation). Valuation matrix
identity on S_K asserted; coefficient rows in power
basis `1,z,...,z^28` (29 rationals). Mixed basis element
(field draft §3) means coefficient conversion must go
through the PARI integral basis, not the half-power
pattern — assert round-trip per row.

D0: `(z) = P2^2`, `-z/a15^2 = -4/z^29 = 1/(1+z+...+z^28)`,
decompose via `bnfisunit`, d0 ∈ F2^(34+c3), assertions
`d0 != 0`, `d0 in ker M`. Rank≥1 witness prime search
per pattern 29/19/11 (Branch B) — owed, cheap.

Norm rows: sign + 6 valuations = 7×(34+c3), expected
rank 7. Local rows (C7 §5 derivation; v=2 target
t-1=14, odd v target #primes-above-v − 1):

    v              components  rows
    2              1           14
    3              c3          c3-1
    3559559        4           3
    338336653      5           4
    43188611737    5           4
    3606249139079  4           3
    total local rows = 27 + c3

Beta generation/pairing as C7 §5.1-5.2 (`nfhilbert`
product, isotropy + span targets above, witnesses
exported). Two likeliest search failures, pre-registered:
(i) v=2 span 14 from even y0 — fallback rational
y0=a/2^k per t8 §4; (ii) v=3 span c3-1 — the square
test at 3 is genuinely 3-adic (ramified, no Legendre
shortcut), beta candidates need the t=6 v=3 treatment,
whatever it turns out to be; if t=6 v=3 rows needed a
new idea, t=15 inherits that blocker, not a fresh one.
`nfhilbert`/`bnfisprincipal` cost at p~3.6e12 unknown;
stage timing in log decides.

## 3. Stacked matrix, pre-registered outcomes

    M = [ norm 7; local 27+c3 ] : (34+c3) x (34+c3) over F2

    ker dim <= 12  PASS: threshold met. With Cl[2]=0
                   certified, dim Sel <= 12; Coleman
                   needs rank<=12 generator span (§5).
    ker dim = 13   MARGINAL: unit bound t-2 sharp.
                   Selmer alone does not bound rank
                   <= 12. Options as t8 §5: 4-descent/
                   Sha[2], Coleman at rank 13 = g-1
                   (annihilator dim 1, no slack),
                   MW-sieve hybrid, Stoll bypass (§5).
    ker dim >= 14  STOP: contradicts unit bound if
                   normalisations match; diagnose v=3
                   beta span / pairing / S omission
                   first (prime suspect: v=3 rows).
    d0 not in ker  STOP: pipeline bug.

No minimal-S variant (3 ∈ S by ramification, §1);
cross-check instead: enlarged-S audit only if ker=13
marginal, per t6 §5 pattern. Export JSON general schema
(`selmer_export_general.gp`, SELMER_T=15, SELMER_S pinned
to §1 list so any splitting mismatch surfaces loudly,
exploratory SELMER_THRESHOLD=99 first per zero-slack
rule, canonical rerun on pass) + F2KernelCert projection
identities verified in Python; (34+c3)^2 decide cost in
Lean measured before committing instantiation (C13
45×45 precedent).

## 4. Coleman: p=3 bad, p=5 primary, p=11 backup

p=3 is bad reduction for all 3|t (alt-prime draft §0);
Branch B/t=14 p=3 design does not transfer. p=5 good
reduction, `#C(F_5)=5` — recomputed this session, affine
disks `(0,0),(0,4),(2,1),(2,3)`. Branch A `y%12=0` gives
**no mod-5 restriction**: genuine 4-disk Chabauty.
Lead gates (alt-prime draft §2): known-point disks
(0,0),(0,-1) need some annihilator row with a0 a 5-adic
unit (c0=0); disks (2,1),(2,3) need v5(c0)=0 for some
row, c0 = integral from (0,0) to Hensel centre.
Gate failure continuation: more rows → subdisk
refinement → backup prime, not silent prime switch.

Backup is unusually good at t=15: `#C(F_11)=3`, disks
`(0,0),(0,10),∞` only — recomputed this session —
Exact-3-shaped, both affine disks known-point a0-unit
gates. Keep p=11 as cross-check/fallback if a p=5
(2,±1) c0 gate fails; do not lead with it (p=5 scaling
data from t=6/9/12 probes transfers, p=11 does not).
Sage BBK Frobenius 28×28 at genus 14: probe only after
t=9/t=12 genus-8/11 timing/RSS measured; extrapolate
before promising t=15 data. Lean side: checked p=5
multi-disk bridge (`h2_coleman_p5_bridge.lean`, EXIT:0)
already covers t=15 disk table shape; p=11 would need
its own instantiation of the same shape, not new design.

Generator gate (critical, all curves): annihilator rows
need explicit MW generators spanning rank r≤12, not
just Selmer bound. Known points give only D0. Parity:
r ≡ s mod 2 (mod CT2 labelled bridge), s=ker dim —
search target s−1 independent classes forces r=s.
Mumford divisor search design exists for C13; t=15
version owed only if ker≤12 lands and Stoll fails.

Stoll bypass: add `sigmaPairingMatrix` (31×(34+c3)
ambient pairing at P2, Σ = sigma·B is 31×s) to the
export **before the t=15 export runs**
(`stoll_bypass_design.md` §5) — retrofitting costs a
second CAS run. Cond1 ker Σ ⊆ ⟨d0⟩, cond2 halving set;
bypass consumes fake Selmer directly, robust to
uncertified h_K — particularly valuable at t=15 where
certify is the expensive unknown.

## 5. Order of operations (main agent, serialized CAS)

Queue position: behind C13 certify, C7 export, t=6
Selmer pilot, t=8 pilot; Coleman probe behind t=9/t=12
Sage scaling. Within t=15:

1. `nfinit(g30)`: confirm d_K/index/sign/basis vs field
   draft §3 (incl. mixed basis element).
2. `idealprimedec` at S_fin: settle c3 and (e,f) at 3
   (the symbolic blocker), confirm §1 types elsewhere.
3. `bnfinit(g30)`: clgp, fu=14, tu, reg; GRH-labelled.
   Bach bound ~2.3e5 (field draft estimate) — feasible
   size, time unmeasured at deg 29.
4. Certify decision with C13 calibration in hand:
   quotient `bnfcertify(bnf,1)` first if clgp trivial
   (h_K=1 suffices; units uncertified flag exported).
   Timebox pre-registered; expiry → fake-dim-only export
   + Stoll route, not silent GRH upgrade.
5. Ambient/D0/norm (§2) assertions; beta spans (v=3
   square test genuinely 3-adic); stack M; sigma matrix;
   export + verifier.
6. Sage genus-14 p=5 probe (after t=9/t=12 scaling):
   D0 log, lead gates on known-span annihilator,
   labelled partial until MW span/Stoll cond1-2
   certified; p=11 probe only on p=5 gate failure.
7. Lean instantiation last (F2KernelCert decide cost
   measured first; p=5 bridge already checked).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT/EXIT line, STATUS same turn
(agents.md). One heavy CAS at a time.

## Friction footer

- Slowed by: c3 (decomposition of 3) missing from field
  draft — same symbolic blocker as t=6, unavoidable
  without PARI `idealprimedec` (Dedekind inapplicable,
  3 | index); dims/row targets therefore symbolic in
  c3 throughout. Large-prime splitting again missing
  from field draft, closed here in ≤0.3s each SymPy.
- Guessed: nothing numeric. c3, bnfinit/bnfcertify cost
  at deg 29/root-disc 118, nfhilbert cost at p~3.6e12,
  beta spans 14 at v=2 and c3-1 at v=3, Sage genus-14
  scaling, and p=5/p=11 lead gates are gated unknowns,
  pre-registered above.
- Rule that would help: 3|t pipeline briefs state up
  front that c3 is symbolic until `idealprimedec` and
  name which earlier 3|t curve prices the v=3 beta
  treatment (here t=6), so agents do not re-derive the
  blocker or import a wrong local template at 3.
  Splitting at all ramified odd primes not dividing
  the index belongs in field-data briefs (t8/t14 rule,
  still not applied).
