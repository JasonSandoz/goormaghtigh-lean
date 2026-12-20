# Branch A t=14 pipeline — Selmer + Coleman p=3

Date: 2026-12-19. FOCUS H2 swarm 1/10, disjoint scope (this
file only). No Lean, no git, no heavy CAS. Light SymPy
computations this session marked computed; rest is design
with pre-registered targets. Uncommitted until both walls
finish. Templates: `drafts/branchA_t8_selmer_pipeline.md`
(pilot, 3∤t shape), `drafts/branchA_t14_t15_field_data.md`
(field data), `drafts/branchA_pipeline_generalization.md`,
`drafts/stoll_bypass_design.md` (sigma matrix, §5 below).

## 0. Position in Branch A order

Branch A slice `y % 12 = 0`, `y > 2000`, `6 <= t <= 21`.
t=14: genus 13, degree 27, Exact-3/Chabauty threshold
`dim Sel^(2) <= t-3 = 11` (rank <= 11 = g-2 for Coleman).
Generalization order: shared 7/13/19 → 8 → 10 → 11 → **14**
→ 16/17 → 20 → 3|t curves. t=14 is the first 3∤t curve
where degree is composite (27) and root discriminant is
large (~116, field draft §3): it tests both the quotient
question and bnfcertify scaling beyond C13. Do not start
t=14 CAS before t=8 pilot outcome is known — if t=8 ker=6
(unit bound sharp), t=14 prior shifts to ker=12 marginal
and the marginal machinery decision comes first.

Field (field draft §§1-6, computed there): `K = Q[z]/(g28)`,
`g28 = z^27 + 4(z^26+...+1)`, irreducible (Newton at 2),
signature (1,13), unit rank 13, index `8192 = 2^13`, basis
`1..z^13, z^14/2..z^26/2`,
`d_K = -2^26 * 487 * 48779677 * 172948729
      * 125247914016097 * 1659235422904441`,
`|d_K| ~ 5.73e55`, ramified
`{2,487,48779677,172948729,125247914016097,1659235422904441}`,
**3 unramified** (3∤disc despite Branch A 3|y), 2 totally
ramified (e=27). No class/Selmer/rank data exists; none
claimed here. Norms: `N(-z)=4`, `N(-1-z)=3`, `N(-3-z)=1`,
`N(1-z)=109` (recomputed this session).

Slack prior: ambient unit dim 14, repo unit bound
`t-2 = 12`, threshold 11 — zero-to-negative slack as all
Branch A. Pre-registered outcomes in §4.

## 1. Gate 0: quotient/subfield check (before any Selmer)

Degree 27 composite: subfields of degree 3 or 9 not ruled
out (field draft §1; no irreducible mod p found, Galois
group not computed). Landscape advice: "quotient check
before any deg-27 Selmer attempt". Cheap serialized PARI
steps, in order:

1. `nfsubfields(nfinit(g28))` / `polgalois(g28)` — settle
   subfields. If a degree-3/9 subfield exists, assess
   whether Jacobian quotient / norm descent to subfield
   gives a lower-genus Chabauty or a Selmer shortcut
   before paying deg-27 bnfcertify. If none, record and
   proceed — absence is also a result (kills quotient
   hope for t=14, informs t=20 composite degree 39).
2. Only then §6 order. Do not let gate 0 block t=8/10/11
   CAS queue; it is one light job in the serial queue.

## 2. Normalisation and S set (pinned, C7/t8 shape)

Model `X^2 = 4f(y)+1`, desk `X = 2x+1`, `theta = 1/z`,
`delta(D0) = -z`, D0 = (0,0). Ambient S-unit, D0 counted,
torsion not subtracted (N0-N6). `disc(f) = disc(g28)`
(field draft §0), so model-bad primes = disc primes;
index is pure 2-power, no 269-style unramified index prime
at t=14 (contrast C13). 3 included as anchor/safety prime
as C7/t8; minimal-S cross-check drops it.

Decomposition types: 2,3,487 from field draft §5; the
four larger ramified primes **computed this session**
(SymPy `factor_list` mod p, ≤0.2s each, Dedekind valid:
odd p, p ∤ index=2^13; squared linear factor = (2,1)):

    S_fin = {2, 3, 487, 48779677, 172948729,
             125247914016097, 1659235422904441}
    above 2:                1 prime  (27,1)
    above 3:                6 primes (1,1),(1,2),(1,6)x4
    above 487:              4 primes (2,1),(1,1),(1,2),(1,22)
    above 48779677:         5 primes (2,1),(1,1),(1,3),(1,9),(1,12)
    above 172948729:        6 primes (2,1),(1,1)x2,(1,4)x2,(1,15)
    above 125247914016097:  3 primes (2,1),(1,2),(1,23)
    above 1659235422904441: 8 primes (2,1),(1,1)x2,(1,2),(1,3),
                                     (1,5),(1,6),(1,7)
    |S_K| = 33        minimal S (drop 3): |S_K| = 27

    dim U   = 14
    dim U_S = 14 + 33 = 47   primary
            = 14 + 27 = 41   minimal
    dim K(S,2) = dim U_S + dim Cl_S(K)[2]   (unknown)

(Generalization draft estimated dim ~42; exact count is
47 — large-prime splitting was the missing input, now
closed. Matrix size is not the risk; see §4.)

`Cl_S(K)[2]` unknown: h_K not computed, root disc ~116
puts bnfcertify in C13-or-harder league (field draft §3;
C13 certify still running at writing, no calibration yet).
If clgp trivial + quotient/full certify returns 1:
fake=true. If Cl[2]≠0: matrix measures fake dim, true
dim = fake + dim ker psi, ker budget `11 - fake` — with
zero slack prior this is likely fatal to Exact-3 at t=14
unless fake ≤ 10. Export must not assume h_K=1.

## 3. Ambient basis, D0, norm + local rows

Ambient 47, pinned order as t8 §3:
`a0=-1`, `a1..a13` fundamental units (expect 13),
`a14 = pi_{P2} := z^14/2` (v_{P2} = 28-27 = 1),
`a15 = pi_{3,1} := -1-z` (N=3, (1,1) prime above 3),
remaining 31 via `bnfisprincipal`, e=0 asserted per slot
(nonzero e = h_K≠1 or matching bug — stop, switch to
bnfsunit ambient, record Cl_S presentation). Valuation
matrix identity on S_K asserted; coefficient rows in
power basis `1,z,...,z^26` (27 rationals).

D0: `(z) = P2^2`, `-z/a14^2 = -4/z^28 = 1/(1+z+...+z^26)`,
decompose via `bnfisunit`, d0 ∈ F2^47, assertions
`d0 != 0`, `d0 in ker M`. Rank≥1 witness prime search
per pattern 29/19/11 (Branch B) — owed, cheap.

Norm rows: sign + 7 valuations = 8×47, expected rank 8.
Local rows (C7 §5 derivation; v=2 target t-1=13, odd v
target #primes-above-v − 1):

    v                 components  rows
    2                 1           13
    3                 6           5
    487               4           3
    48779677          5           4
    172948729         6           5
    125247914016097   3           2
    1659235422904441  8           7
    total local rows = 39

Beta generation/pairing as C7 §5.1-5.2 (`nfhilbert`
product, isotropy + span targets 13/5/3/4/5/2/7,
witnesses exported). Likeliest search failure: v=2 span
13 from even y0 — fallback rational y0=a/2^k per t8 §4.
`nfhilbert`/`bnfisprincipal` cost at p~1.7e15 unknown;
stage timing in log decides.

## 4. Stacked matrix, pre-registered outcomes

    M = [ norm 8x47; local 39x47 ] : 47 x 47 over F2

    ker dim <= 11  PASS: threshold met (rank >= 36). With
                   Cl[2]=0 certified, dim Sel <= 11; Coleman
                   needs rank<=11 generator span (§5 gate).
    ker dim = 12   MARGINAL: unit bound t-2 sharp. Selmer
                   alone does not bound rank <= 11. Options
                   as t8 §5: 4-descent/Sha[2], Coleman at
                   rank 12 = g-1 (annihilator dim 1, no
                   slack), MW-sieve hybrid, Stoll bypass (§5).
    ker dim >= 13  STOP: contradicts unit bound if
                   normalisations match; diagnose beta span /
                   pairing / S omission first.
    d0 not in ker  STOP: pipeline bug.

Minimal-S cross-check: 41×41 (drop primes above 3, v3
norm row, v=3 local rows), same ker dim, d0 restricted.
Export JSON general schema (`selmer_export_general.gp`,
SELMER_T=14, SELMER_S pinned to §2 list so any splitting
mismatch surfaces loudly, exploratory
SELMER_THRESHOLD=99 first per zero-slack rule, canonical
rerun on pass) + F2KernelCert projection identities
verified in Python; 47×47 decide cost in Lean is a
separate warning (C13 45×45 precedent) — measure shape
before committing instantiation.

## 5. Coleman p=3 + generator/Stoll gates

3∤t, good reduction at 3. Desk points mod 3 **computed
this session**: `(y,x) ∈ {(0,0),(0,2),(1,0),(1,2),(2,1)}`,
`#C(F_3)=6` with infinity (matches field draft §6).
Branch A endgame `y%12=0` ⇒ y≡0 mod 3, x≡0 or 2: two
disks, rational centres (0,0)=D0 and (0,-1), parameter y,
c0=0, **lead gate: some annihilator row with 3∤a0** —
identical shape to t=8, genus 13. Sage BBK Frobenius
26×26: probe only after t=8 genus-7 timing/RSS measured;
extrapolate before promising t=14 data.

Generator gate (critical, all curves): annihilator rows
need explicit MW generators spanning rank r≤11, not just
Selmer bound. Known points give only D0. Parity: r ≡ s
mod 2 (mod CT2 labelled bridge), s=ker dim — search
target s−1 independent classes forces r=s. Mumford
divisor search design exists for C13
(`c13_generator_search_design.md`); t=14 version owed
only if ker≤11 lands and Stoll fails.

Stoll bypass: add `sigmaPairingMatrix` (29×47 ambient
pairing at P2, Σ = sigma·B is 29×s) to the export
**before the t=14 export runs** (`stoll_bypass_design.md`
§5) — retrofitting costs a second CAS run. Cond1
ker Σ ⊆ ⟨d0⟩, cond2 halving set; bypass consumes fake
Selmer directly, robust to uncertified h_K — particularly
valuable at t=14 where certify is the expensive unknown.

## 6. Order of operations (main agent, serialized CAS)

1. Gate 0 (§1): nfsubfields/polgalois. Quotient found →
   redesign before Selmer spend.
2. `nfinit(g28)`: confirm d_K/index/sign/basis;
   `idealprimedec` at S_fin confirm §2 types.
3. `bnfinit(g28)`: clgp, fu=13, tu, reg; GRH-labelled.
   Bach bound ~2e5 (field draft estimate) — feasible size,
   time unmeasured at deg 27.
4. Certify decision with C13 calibration in hand:
   quotient `bnfcertify(bnf,1)` first if clgp trivial
   (h_K=1 suffices; units uncertified flag exported).
   Timebox pre-registered; expiry → fake-dim-only export
   + Stoll route, not silent GRH upgrade.
5. Ambient/D0/norm (§3) assertions; beta spans; stack M;
   minimal-S; sigma matrix; export + verifier.
6. Sage genus-13 p=3 probe (after t=8 scaling data):
   D0 log, lead gate on known-span annihilator, labelled
   partial until MW span/Stoll cond1-2 certified.
7. Lean instantiation last (F2KernelCert 47×47 decide
   cost measured first).

Every PARI script: header tool/version/flags, `quit;`,
timeout, tee log, RESULT/EXIT line, STATUS same turn
(agents.md). One heavy CAS at a time; t=14 queues behind
C13 certify, C7 export, t=8 pilot in that order.

## Friction footer

- Slowed by: field draft missing large-prime splitting
  types (same gap as t=8 draft) — closed here in <1s
  total SymPy; generalization estimate dim~42 vs exact
  47 shows estimates must not be quoted as sizes.
- Guessed: nothing numeric. bnfinit/bnfcertify cost at
  deg 27/root-disc 116, nfhilbert cost at p~1.7e15, beta
  span 13 at v=2, and subfield existence are all gated
  unknowns, pre-registered above.
- Rule that would help: field-data briefs require
  splitting types at **all** ramified primes (t8 rule,
  still not applied at t14/15 draft) and pipeline briefs
  state gate-0 checks (subfields for composite degree)
  explicitly, since landscape advice buried in a table
  row is easy to miss at swarm-brief length.
