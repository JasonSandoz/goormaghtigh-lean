# Design a fix: δ_class / GRH removal for Goormaghtigh R1.H2

Date: 2026-12-21. Scope: design only. No Lean, git, or heavy CAS run.
This file authorises no computation and no cap change. Every cap above a
previously authorised cap is a Jason decision, named as such below.

## 0. The problem, stated for the agent who will fix it

Equation and curve:

```text
x^2 + x + 1 = R_{2t}(y) = 1 + y + ... + y^(2t-1)
C_t : X^2 = f_t(y),        genus g = t-1
K_t = Q[z]/(g_{2t}(z)),     g_{2t}(z) = z^(2t-1) + 4(z^(2t-2)+...+1)
deg K_t = 2t-1, signature (1,t-1), 2 totally ramified in K_t.
```

2-descent on `C_t` is done through the Schaefer map into the S-unit /
class-group ambient of `K_t`, for an explicit finite set `S` of rational
primes (the bad primes of the model, always containing 2 and 3). The
ambient group is

```text
K(S,2) = { a in K^*/K^*2 : v_p(a) even for all prime ideals p not above S }
```

with exact sequence

```text
0 -> U_S/U_S^2 -> K(S,2) -> Cl_S(K)[2] -> 0,
```

where `U_S` is the S-unit group and `Cl_S(K)` is the S-class group
(ideal classes modulo classes of primes above `S`).

PARI `bnfinit` computes a candidate class group, fundamental units, and
S-unit discrete logarithms. That computation is rigorous only under GRH
(the prime ideals used to generate the class group are only known to
generate under a GRH generation bound). Everything downstream — Selmer
matrices, local rows, Stoll sigma, Coleman logs — is unconditional
*given* the ambient. GRH enters only through `bnf`.

Define the defect of the computed ambient by

```text
delta_t = dim_{F2} K(S,2)_true - dim_{F2} K(S,2)_computed
        = delta_unit + delta_class,
delta_unit  = defect in the S-unit part  U_S/U_S^2,
delta_class = defect in the class part   Cl_S(K)[2]
              (true 2-rank minus computed contribution).
```

The computed Selmer kernel bound then degrades as

```text
dim Sel(C_t) <= kerDimUpper_t + delta_t,
```

and Chabauty needs `dim Sel <= t-3` (equivalently rank `<= t-3 = g-2`
after the known class `D0` is accounted). So the rank-bound close at
field `t` is exactly

```text
delta_t <= B_t := (t-3) - kerDimUpper_t        (honest slack).
```

Established input, do not redo: `delta_unit = 0` at every
GRH-conditional field (Legendre/phi sweep, rank = t, EXIT:0 logs
`drafts/delta_unit_legendre_*_20261220.log`), and Slot V S-unit
identification is complete (s = 0 at C7/C13/C19/t10-t18; identification
only, pays nothing toward `delta_class`). Therefore

```text
GRH removal (rank-bound form)  <=>  delta_class <= B_t   at every field.
```

Honest slack table (`B = threshold - kerDimUpper`, threshold `t-3`).
Use these numbers, not kerDim-based slacks; where an older sheet quotes
a larger B from `kerDim` instead of `kerDimUpper` (t17: 9 vs honest 7;
C19: 10 vs honest 9), the honest value governs.

| field | deg | B | log10\|d_K\| | root disc | computed clgp | certify status |
|---|---|---|---|---|---|---|
| t9  | 17 | 2 | 30.64 | 63.48  | [2]     | full/quotient EXIT:124 @900; diag cap600 EXIT:124 at 77.87% Phase 1 |
| t12 | 23 | 2 | 45.46 | 94.70  | trivial | full EXIT:124 @900 |
| t11 | 21 | 4 | 40.43 | 84.14  | trivial | full EXIT:124 @900 |
| t18 | 35 | 4 | 77.16 | 160.12 | trivial | never attempted |
| t10 | 19 | 5 | 35.48 | 73.72  | trivial | full EXIT:124 @900; quotient unattempted |
| t14 | 27 | 5 | 55.76 | 116.18 | trivial | never attempted |
| t15 | 29 | 7 | 60.06 | 117.78 | trivial | never attempted |
| t17 | 33 | 7 | 71.72 | 149.03 | trivial | never attempted |
| t16 | 31 | 8 | 66.34 | 138.01 | trivial | never attempted |
| C13 | 25 | 8 | 45.71 | 67.36  | trivial | full+quotient EXIT:124 @3600 |
| C19 | 37 | 9 | 82.64 | 171.25 | trivial | never attempted |

Unconditional already (`bnfcertify = 1`): t4, t5, C7, t6, t8. Do not
re-staff them.

Two ceilings bind every claim in this design:

1. `delta_class <= B_t` closes only the **rank-bound** leaf, and only
   provisionally until the computed-ambient injection (bridge fields
   B1/B2a) is proved in Lean. The Stoll sigma / cond2 route needs
   `delta = 0` **total**, or a per-field cond1/cond2 immunity proof.
   A `delta_class <= B` result with `B > 0` never de-conditions a
   cond2 production row. Only `delta_class = 0` (certify-class
   outcomes) feeds both routes.
2. Labels shrink field by field, never by analogy. A result at t9 says
   nothing about t12 except through shared *method* pricing.

t9 accounting flag: computed `clgp = [2]`, so at t9
`delta_class = dim Cl_S(K)[2]_true - (computed contribution)`, not
simply `dim Cl_S(K)[2]_true`. Any t9 argument must re-derive this
accounting in its first section before quoting a number. The target
inequality is still `delta_class <= 2`.

## 1. Exact mathematical statement to prove, per field

For each field `t` in {9,10,11,12,14,15,16,17,18} (Branch A) and
C13/C19 (Branch B, behind Branch A in queue order), prove ONE of:

```text
(STRONG)  delta_class = 0,
          i.e. the computed Cl_S(K)[2] contribution is the true one;
(WEAK)    delta_class <= B_t   with B_t from the table above.
```

Equivalent formulations the fix may target, in decreasing strength:

```text
(a) Cl_K computed by bnfinit is the true class group, and the computed
    fundamental units generate the true unit group modulo torsion.
    [bnfcertify(bnf) = 1]
(b) True Cl_K is a quotient of computed Cl_K, with the S-part and
    2-part accounting made explicit, forcing delta_class = 0.
    [bnfcertify(bnf,1) = 1, quotient mode]
(c) dim_{F2} Cl_S(K)[2]_true <= dim computed + B_t.
    [2-part-only bound; WEAK]
(d) dim_{F2} Cl_K[2] <= d for some d with d - (computed) <= B_t,
    via Golod-Shafarevich + shaves. [WEAK, conditional on 2-tower
    finiteness; see Route 5 — mostly dead, see §3]
```

Note (c) is strictly weaker than (a)/(b) and is all the rank bound
needs. Note also what is *not* sufficient: a bound on `h_K` alone, a
bound on `dim Cl_K[2]` that does not pass to `Cl_S` (quotienting by
S-prime classes can only help, but the computed contribution must be
subtracted correctly, especially at t9), or a GRH-conditional bound of
any kind (circular).

## 2. Candidate routes, ranked

Ranking criterion: probability of a decision-grade artefact per unit
machine/agent time, discounted by conditionality of the output.
Routes 1-2 can produce STRONG. Routes 3-4 produce WEAK. Route 5 is
conditional and largely dead. Route 6 is the fallback label.

### Route 1 — Longer `bnfcertify`, t9 first (STRONG; Jason-gated cap)

Mechanism. `bnfcertify(bnf)` unconditionally verifies that the prime
ideals used by `bnfinit` generate `Cl_K` and that the computed units
are fundamental, by checking generation up to an unconditional bound
(Bach-type bound made unconditional by exhaustive prime-ideal testing
in Phase 1, then relation/regulator verification in Phase 2). Success
gives (a), hence `delta_class = 0`, hence both rank-bound and sigma
routes de-condition at that field.

Evidence and pricing (measured, not extrapolated folklore):

- Certify cliff on record: full certify success at
  `log10|d_K| <= 25.9` (t8), expiry at `>= 30.7` (t9 full @900s).
  t9 at 30.64 is the smallest expired field and the only one within
  reach of a cap raise.
- t9 diag cap600 on GitHub Actions (run 50850919084, apt GP 2.17.3):
  EXIT:124, Phase 1 reached `passing p = 37131307 / 47685028`
  = 77.87%, no bad prime in the tested range, peak RSS ~26 MB,
  single-core bound. Rate 61,886 p-units/s. Linear Phase-1 total
  ≈ 771 s, ≈171 s beyond cap600. Phase 2 cost unmeasured.
- Priced caps (`drafts/delta_r4d_pricing.py`): cap900 leaves ~129 s
  for Phase 2 (fragile, do not use); **cap1800 tolerates Phase 2 up
  to 1.34x Phase 1**; cap3600 up to 3.67x. Recommendation: cap1800.
- Wrapper already built and fail-closed:
  `drafts/delta_t9_r4c_wrapper.py` refuses (exit 2) unless
  `R4C_AUTHORIZED=1`, heartbeats every 60 s (elapsed, last passing p,
  rate, RSS), preserves GP rc verbatim, missing GP RESULT => exit 4.

Computation that proves it: one slot,
`T=9 MODE=diag timeout 1800 gp -q drafts/certify_one.gp` via the
wrapper, dispatched with explicit `--ref` to the R1.H2 branch,
`inner_timeout_seconds=1900`, `timeout_minutes=60`. Toy rung first
(T=3, already PASS in wrapper self-test).

Acceptance (all conjunctive, parsed from artefact `slot.log`, never
from workflow conclusion — GP exits 0 on syntax error and on missing
input file, both observed):

```text
RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=<n>
EXIT:0, head sha = dispatch head, gp version line present.
```

Failure branches, pre-registered:

- `cert=0` with RESULT present: a genuine counterexample to the
  computed bnf (bad prime or missing relation found). STOP all
  delta work at t9, re-derive the Selmer ambient from the corrected
  class group; every t9 number downstream (kerDim=4, cond1=0) is
  suspect until re-exported. This is a finding, not a failure of the
  slot.
- EXIT:124 at cap1800: expiry is the finding. Record last passing p
  and Phase reached. No cap escalation without a new Jason decision
  naming the new cap; cap3600 is the next priced rung, not an
  automatic retry. If Phase 1 completed and Phase 2 expired, the
  pricing model changes (Phase 2 dominant) and Route 2/3 pricing must
  be redone before any further certify slot anywhere.
- Missing RESULT at any EXIT: slot failure, inconclusive, fix the
  harness, do not interpret.

Sequencing after t9: a t9 success does **not** price t10+ (log10|d_K|
35.48 and up, all beyond the cliff). It buys exactly one field's
STRONG close plus a Phase-2 cost measurement. Do not queue t11/t12
full certify on t9 success; their size gap (10-15 orders of magnitude
in |d_K|) is not bridged by a 3x cap.

Decision point D1 (Jason): authorise t9 diag cap1800, yes/no.
Default if unanswered: do not run; Routes 3-4 design work proceeds.

### Route 2 — Quotient certify `bnfcertify(bnf,1)` at t10 (STRONG for class half)

Mechanism. Quotient mode certifies that the true class group is a
quotient of the computed one. With computed `clgp` trivial (t10), that
forces `Cl_K` trivial, hence `delta_class = 0`. It does not certify
units; `delta_unit = 0` is already proved separately, so the sum
closes. Never quote quotient success as "field certified"; quote it as
"class half of delta = 0, unit half from delta_unit sweep".

Evidence: quotient expired at C13 @3600s and t9 @900s; unattempted at
t10 (smallest unattempted field, deg 19, log10|d_K| 35.48). Cliff
evidence says success is unlikely; it is still the cheapest STRONG
test in the queue, and STRONG is the only outcome that feeds sigma.

Computation: `T=10 MODE=quotient` via `drafts/certify_one.gp`,
cap900 frozen, diag stage prints mandatory, explicit `--ref`,
artefact acceptance as Route 1 with

```text
RESULT t10_certify mode=quotient cert=1 clgp=1 fu=9 total_ms=<n>
```

Failure branches: EXIT:124 = expiry finding, quotient route then
priced dead at deg >= 19 and not retried at larger fields; `cert=0`
= computed clgp wrong, STOP-and-rederive as Route 1. Cap raise beyond
900 is a Jason decision (D2), priced only if the expiry log shows
Phase-1 fraction > 50% (otherwise the gap is not cap-bridgeable).

Order note: Route 2 runs after Route 1's decision, not in parallel
with an unauthorised cap. If D1 is refused, Route 2 still needs its
own authorisation (it is a new machine commitment at a new field);
bundle D1+D2 into one Jason question.

### Route 3 — 2-part-only bound via relation lattice + generation subset (WEAK)

This is the main design work. We do not need `Cl_K`; we need

```text
dim_{F2} Cl_S(K)[2] <= computed + B_t,   B_t in {2,4,5,7,8,9}.
```

Three sub-designs, in order of concreteness.

#### 3a. Prime-ideal generation subset + quotient bound

Choose an explicit norm bound `X`. Let `P_X` be the set of prime
ideals of norm `<= X`, `H_X <= Cl_K` the subgroup they generate, and
`R_X` the relation lattice from elements `alpha in K^*` whose ideal
`(alpha)` factors over `P_X` (smooth elements found by lattice /
S-unit search over the factor base). Computed data gives a presented
group `Z^{P_X} / R_X` surjecting onto `H_X`. The defect splits as

```text
delta_class <= [2-rank defect of Z^{P_X}/R_X vs H_X]      (relations)
             + dim_{F2} (Cl_S(K)/H_X,S)[2]                  (generation)
```

where `H_X,S` is the image in `Cl_S`. The relation term is controlled
if the saturation index `[R_true : R_X]` is odd (then the 2-parts
agree); saturation is checked by Smith normal form of the relation
matrix plus a determinant/index bound (see 3b). The generation term
is the hard half: bounding classes not represented below `X` needs an
effective generation theorem.

Unconditional generation bound (Minkowski): every ideal class contains
an integral ideal of norm at most

```text
M_K = (n!/n^n) * (4/pi)^{r2} * sqrt|d_K|,   n = 2t-1, r2 = t-1.
```

`log10 M_K` at t9 is ≈ 9.9 (`M_K ~ 7e9`); at t12 ≈ 15.7. Enumerating
prime ideals to `M_K` is infeasible beyond t9, and even at t9 the
factor base size (prime ideals of norm <= 7e9 in a degree-17 field)
is far beyond relation search. Minkowski generation is therefore
**dead as a direct route** (already on the killed list; do not
re-propose). Its only use here: as the denominator in a hybrid bound
where `X << M_K` and the generation quotient is bounded by 3c.

GRH generation bound (Bach): prime ideals of norm
`<= 12 (log|d_K|)^2` generate. This is what `bnfinit` uses; invoking
it is circular for GRH removal. Any design step that says "by Bach"
without "unconditional verification up to that bound" (which is
exactly what `bnfcertify` Phase 1 does) is a defect. Flag and reject.

#### 3b. Relation-lattice saturation with odd index

Design: enlarge the relation set beyond `bnfinit`'s internal one
(more smooth elements, larger smoothness bound, targeted search for
relations involving the prime ideals that carry the 2-part), compute
the relation matrix `R` (rows = relations, columns = factor-base
prime ideals), and prove:

```text
(i)   Z^{P}/R has 2-rank <= computed + B_t   [finite F2 linear algebra]
(ii)  [R_true : R] is odd                    [saturation]
(iii) P generates Cl_S(K)/2Cl_S(K)           [generation, 3a/3c]
```

(ii) via index bound: `|det|`-type bounds comparing the computed
regulator/class-number product against an unconditional analytic
upper bound for `h_K * R_K` (Louboutin-type explicit bounds). This
was assessed before and is on the killed list (analytic h_K /
Louboutin / Odlyzko as a standalone route): the bounds are too weak
at these root discriminants (63-171) to force an odd index. Reopening
requires a cited explicit bound evaluated at the specific field
showing index < 2, i.e. a paper computation first, no slot. Expected
kill; the deliverable is the cited evaluation, filed once, so the
route stops being re-proposed.

#### 3c. Generation quotient bounded by Golod-Shafarevich / tower degree

If `H_X` is generated below a feasible `X`, the unknown quotient
`Q = Cl_S(K)/H_X,S` satisfies: `dim Q[2]` independent classes give an
elementary abelian unramified 2-extension of `K` of degree
`2^{dim Q[2]}` (compositum of the corresponding quadratic extensions,
unramified outside S; S-ramification must be tracked — this is where
the S-tower variant died, see §3). Root discriminant is preserved
under unramified extension, so Odlyzko-type lower bounds on root
discriminant as a function of degree/signature bound `dim Q[2]`.
At root disc 63.48 (t9) this is the only field where explicit
Odlyzko/Diaz-y-Diaz tables might bound the degree of an unramified
2-extension tightly enough to matter; at root disc >= 94 (t12+)
they will not. Design task (paper, no CAS): pull the exact explicit
bound, evaluate maximal unramified 2-extension degree at t9
signature ratio `r1/n = 1/17`, and check whether
`dim Q[2] <= 2 - (relation defect)` follows. Pre-registered reading:
if the bound allows degree >= 2^3 beyond computed, Route 3c is dead
at t9 too and is recorded as such. GRH-conditional Odlyzko is
circular, never progress.

Honest assessment of Route 3: no sub-design currently prices to a
proof at any field. 3a/3b are blocked on generation/saturation
theorems that are either infeasible (Minkowski) or circular (Bach)
or too weak (analytic). 3c is a bounded paper check at t9 only.
Staff 3c-paper and 3b-paper (cited evaluations), in parallel, cheap;
do not staff relation-search CAS until a paper check shows the
arithmetic can close. A relation matrix without (ii)+(iii) proves
nothing about `delta_class` and must not be sold as progress.

### Route 4 — Specific `delta_class <= 2` argument at t9/t12 (WEAK, tightest fields)

t9 and t12 are where B=2 binds; they are also where GS arithmetic is
worst (shave needed 6 and 7, Route 5). A bespoke argument must
exclude `delta_class >= 3`, i.e. exclude 3 independent unramified
(S-)quadratic characters beyond the computed contribution. Candidate
ingredients, each with its obstruction stated:

- **Genus theory / ramified-prime characters.** Quadratic characters
  of `Cl_K` from ramified primes: the family has few ramified primes
  (2 totally ramified, plus the odd ramified set in S), and unit
  signature/norm conditions cut the genus characters down. Obstruction:
  genus theory bounds a specific quotient of `Cl_K[2]` dual (the
  genus characters), giving lower-bound/structure information, not an
  upper bound on `dim Cl_S[2]`. It cannot exclude non-genus classes.
  Dead as an upper-bound route; useful only as a consistency check
  that computed characters match genus prediction.
- **Frobenius spanning.** Exhibit prime ideals `p_1..p_m` (small norm)
  such that any unramified quadratic character trivial on all `p_i`
  and on S is trivial. Obstruction: this is exactly generation of
  `Cl_S/2Cl_S` by the `p_i` (Route 3a generation term). Without an
  effective Chebotarev bound with feasible norm cap (unconditional
  bounds are astronomical; GRH bounds circular), the spanning claim
  is unprovable by enumeration. Killed on feasibility already;
  reopening needs a cited explicit bound, not a slot.
- **Unramified quadratic enumeration from computed ambient.** Finding
  characters gives lower bounds on `dim Cl[2]`, never the upper bound
  needed. Saturation of the enumeration is `delta_class` itself.
  Circular; this was Route A's candidate space.
- **Subfield/norm descent.** Stem fields of degree `2t-1` with
  (expected) full symmetric Galois group have no nontrivial subfields;
  no norm trick available. A Galois-group computation is justified
  only if a cited mechanism needs it. Not queued.
- **t12 probe repair.** `drafts/delta_class_t12_probe.gp` failed
  (run 50853710976): `FAIL gram diag`, assert `Gram[i,i]==0`, no
  RESULT, GP error masked as EXIT:0. The probe design (ker of dyadic
  coord matrix on units, coord-0 combos, inert-prime Legendre count)
  is Route-A-adjacent: even repaired, its own header states
  `s_needed=7 pays=0` — a coord-0 witness pays nothing alone toward
  `delta_class <= 2` at t12. Repair the gram convention from the t12
  export (do not drop the assert) only if the probe is needed as a
  defect check on the v=2 Selmer rows; do not staff it as delta work.

Conclusion for Route 4: no bespoke t9/t12 argument currently exists.
t9's realistic path is Route 1 (STRONG, cap-gated). t12 has no live
route except Route 6 fallback or a genuinely new method; say so
plainly in status rather than staffing t12 delta slots.

### Route 5 — Golod-Shafarevich shaving (WEAK, conditional; largely dead)

Arithmetic, for the record. With `d = dim Cl_K[2]`, Shafarevich gives
relation rank `r <= d + t` (signature (1,t-1), mu2 in K, mu4 not in K,
one dyadic prime). **If the maximal unramified 2-tower is finite**,
GS gives `d^2 < 4r <= 4(d+t)`, hence `d <= d_GS` with
`d_GS - B` = shave needed: C13/C19: 1; t16/t15: 2; t10/t17: 3;
t11/t14: 4; t18: 6; t9: 6; t12: 7. Shaves come from (s) independent
S-quotient characters (Route A: coord-0 alpha with Legendre -1 at an
odd prime of S_K) and/or (c) relation-rank refinement
`r - d <= t - c`.

Status: Route A is dead at every t (reciprocity: square ideal +
`coord_{P2}(alpha) = u0` is inconsistent; the u0 line cannot be
exhibited from computed units; narrow-class variant vacuous since
r1=1). Immunity is dead (immunity iff delta_class = 0). R1 literature
and all six R5 routes killed. Slot V landed s=0 everywhere, so no
coord-0 surprise exists in computed data. Relation shave c>=2 is a
literature question that pays only at C13 (c>=2 alone) and nowhere
else with a known mechanism; c=1 pays nowhere alone. Tower finiteness
itself is unproved and root discriminants (63-171) put these fields
in or beyond infinite-tower territory; GS output is conditional on
finiteness and must carry that hypothesis in the same sentence — it
trades GRH for a named hypothesis, it does not remove the label.

Remaining GS-adjacent work, paper only: (i) exact Shafarevich
correction terms at C13 (needed `r-d <= 11`; c=1 is a kill, record
it); (ii) cited unconditional Odlyzko/Martinet finiteness thresholds
at t9/C13/t10 root discriminants (expected kill, replaces folklore
with a number). Neither closes a Branch A field. Do not staff GS CAS
slots; `nfhilbert` at the dyadic prime is banned at e>=13 (single
call >2 min at e=25, C13 GS slot EXIT:124 @600 — undecided is not
live, and Route A death means no rerun is staffed regardless).

### Route 6 — Fallback: GRH-conditional leaf, labelled (no delta proof)

If Routes 1-2 expire and Route 3 paper checks kill, the honest
fallback is a GRH-conditional H2 leaf: GRH hypothesis named in the
leaf statement, `delta_class <= B` (or `delta = 0` for sigma rows)
carried as an explicit hypothesis field, R3 implications stated.
This is a Jason decision (D3) at delta-exhaustion / pre-R3 trigger,
deferred by the standing defaults (R6 defer). It is not a fix; it is
the priced alternative to one. Design requirement if invoked: the
hypothesis must be the *minimal* statement (`delta_class <= B_t` per
field, or GRH for the specific fields), never bare "assume GRH"
smuggled into a theorem name, and LTS submission of a conditional
leaf needs separate Jason approval.

Software note: Hecke.jl/Oscar/KASH proof-mode class groups rest on
the same generation check as PARI; installing one is a Jason decision
and is justified only by a cited capability PARI lacks (e.g. a
2-part-only certification mode with a stated bound). Magma is pruned
(no licence) — do not design around MW generators/saturation or
Magma class-group proof.

## 3. What NOT to retry (killed list, binding)

- Route A u0-line / narrow-class shave: dead every t, reciprocity.
  A future "shave=0 reason=sign" is a defect signal, not data.
- Immunity R3: immunity iff `delta_class = 0`; no bypass.
- R1 literature pack as a closer, all six R5 routes, finiteness/
  Route-B literature as a closer: killed.
- Analytic `h_K` bounds (Louboutin/Odlyzko) as standalone delta proof:
  too weak at these root discriminants; cited-evaluation kill only.
- Quotient bound / level-4 / saturation / MW sieve alone / alt
  descent / Jacobian factorisation / Poitou-Tate detector /
  cyclotomic quotient / genus-theory single-prime: dead ends from
  Wall 1, do not reopen without new mathematics cited.
- GS computation with `nfhilbert` at P2, e>=13: banned. Norm-image
  Gram is the v=2 mechanism. C13 GS EXIT:124 @600 is not a live slot.
- Minkowski enumeration, Bach-bound invocation (circular),
  Frobenius-spanning by enumeration, unramified-quadratic
  enumeration as upper bound: infeasible or circular, §2 Route 3/4.
- Certify reruns at the same cap, cap escalation without a Jason
  decision naming the cap, certify on spec past the cliff
  (log10|d_K| >= 35 full mode) without diag pricing first.
- Slot V reruns sold as delta progress: s=0 identification is landed;
  it pays nothing toward `delta_class`.
- Hand-copied survivor/RESULT tables into Lean; outcome-encoding
  asserts (expected dimensions are reports, never hard asserts that
  abort a correct run).

## 4. Certificate format Lean can consume

Two tiers. Be explicit about which tier any artefact is.

Tier 1 — external-computation certificate (repo-level GRH removal).
JSON + log bundle per field, schema:

```json
{
  "field": "t9", "t": 9, "deg": 17,
  "poly": "x^16 + 4*(x^15+...+1)  [g_{2t}, exact coefficients]",
  "S": [2, 3, "..."],
  "mode": "diag|full|quotient",
  "tool": "PARI/gp", "tool_version": "<exact, from slot.log>",
  "head_sha": "<dispatch head>", "run_id": "<GHA run>",
  "clgp_computed": [2], "fu_count": 8,
  "cert": 1,
  "delta_class_claim": 0,
  "delta_unit_claim": 0,
  "slack_B": 2,
  "result_line": "RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=<n>",
  "exit": 0, "peak_rss_kb": "<n>", "elapsed_s": "<n>",
  "grh": false
}
```

Lean consumption at Tier 1 is a labelled hypothesis field, e.g.
`delta_class_le : deltaClass t <= B` carried in the bridge input
structure with provenance comment (tool, version, run, sha). This is
honest repo-level de-conditioning; it is **not** an LTS-legal proof
term. LTS forbids external imports and unproved fields in the
submission file, so Tier 1 never uploads by itself.

Tier 2 — proof-carrying certificate (LTS-legal in principle).
Finite data Lean checks by `decide`/kernel computation plus named
theory fields that must themselves be proved or remain labelled:

```text
- factor base: prime ideals p_i (minimal polynomial + generator data),
- relation elements alpha_j in K^* (exact coefficient vectors),
  each with claimed factorisation (alpha_j) = prod p_i^{e_ij},
  verified in Lean by norm/ideal arithmetic identities,
- F2 relation matrix R mod 2 and its rank computation
  (matrix identities: R * P = 0, P * R' = I style kernel cert,
   same F2KernelCert pattern as the Selmer finite layer),
- generation statement: every class in Cl_S/2Cl_S is represented
  over the factor base [THEORY FIELD unless proved via a formalised
  generation theorem — currently unproved, this is the blocker],
- saturation statement: relation index odd [THEORY FIELD unless the
  index bound is formalised].
```

Design rule: a Tier-2 artefact must name its theory fields in the
concluding statement (B1 ambient injection, generation, saturation),
exactly as the C7 calibration file names B1/B2a. A certificate that
hides generation inside a JSON boolean is Tier 1 regardless of format.
Realistic expectation: Tier 2 generation/saturation formalisation is
a research project, not a slot; plan LTS packaging around labelled
fields or around fields where Tier 1 STRONG + B1/B2a discharge is
accepted by Jason as the submission basis. That acceptance is itself
a Jason decision (D4), not an agent assumption.

Acceptance lines per route (artefact `slot.log`, RESULT required,
missing RESULT = failure at any EXIT):

```text
Route 1: RESULT t9_certify mode=diag cert=1 clgp=2 fu=8 total_ms=<n>   EXIT:0
Route 2: RESULT t10_certify mode=quotient cert=1 clgp=1 fu=9 total_ms=<n> EXIT:0
Route 3: RESULT delta_2part t=<t> dimClS2_hi=<d> B=<B> gen=<theorem|none>
         sat_index_parity=<odd|unknown> grh=0        [gen=none => no claim]
Route 5: RESULT delta_gs t=<t> d_GS=<d> shave=<s> finiteness=assumed
         [conditional label mandatory in every quote]
```

Every delta claim in STATUS/plan/OBLIGATIONS/README must carry, in
the same sentence: route, `delta_class` status, slack B, GRH label
or its removal basis, and the sigma ceiling (rank-bound only vs
delta=0). Example of a legal sentence: "t9 delta_class=0 by
bnfcertify diag cap1800 (run <id>, head <sha>), B=2, GRH removed at
t9 for rank bound and sigma ambient; cond1=0 defect unchanged."
Example of an illegal sentence: "t9 is now unconditional." (cond1,
Coleman, theory bridges still open.)

## 5. Sequencing

Branch A first, tightest-binding first, one decision at a time:

1. **D1/D2 bundle to Jason**: t9 diag cap1800 (Route 1) and t10
   quotient cap900 (Route 2). Priced above; wrapper ready; refusal
   is a complete answer and routes work to step 3.
2. If authorised: toy rung (done in wrapper), then t9 slot, fold
   same turn (STATUS/plan/OBLIGATIONS/README), then t10 quotient.
   Parallel GHA slots allowed per kind+target; local heavy CAS stays
   serialised, one at a time, main-held.
3. Paper checks in parallel, no CAS, no Jason decision needed to read:
   Route 3c Odlyzko evaluation at t9; Route 3b analytic index bound
   evaluation; Route 5 Shafarevich c at C13 + finiteness thresholds.
   Each delivers a cited number or a cited kill. Timebox: one swarm
   each; expiry = recorded kill, not another sheet.
4. t12: no delta slot staffed. Repair t12 probe gram assert only as
   a v=2 row defect check if main wants it; label it as such.
5. Remaining fields t11/t14/t15/t16/t17/t18, C13/C19: no certify
   slot without diag pricing at that field and a Jason cap decision.
   Their B (4-9) is larger but their size is far past the cliff;
   B-order staffing is exactly wrong — size/shave binds, not B.
6. D3 (R6 fallback) only at delta-exhaustion: Routes 1-2 expired or
   refused, Route 3/5 paper checks killed. Then price the labelled
   conditional leaf vs continued method search for Jason.
7. D4 (Tier-1-as-submission-basis) only when a leaf is otherwise
   proved; not before.

What success looks like, honestly: most likely outcome is t9 STRONG
(if cap1800 authorised and Phase 2 is not dominant), t10 quotient
expiry, paper kills elsewhere, and `delta_class <= B` still open at
t11/t12/t14-t18/C13/C19, forcing D3 or a new method. Plan status
reporting around that; do not let a t9 win be quoted as "GRH removal
solved".

## 6. Risks

- **Phase 2 dominance at t9**: Phase-1 linear pricing is measured;
  Phase 2 is not. Cap1800 failure with Phase 1 complete reprices
  every certify estimate. Mitigation: diag mode + heartbeat, so the
  expiry log localises the phase.
- **cert=0 surprise**: computed bnf wrong at some field invalidates
  downstream Selmer numbers at that field until re-export. Mitigation:
  pre-registered STOP-and-rederive branch; never patch around it.
- **False-green slots**: GP EXIT:0 on syntax error / missing file /
  wrong branch (all observed 2026-12-21). Mitigation: explicit
  `--ref`, workflow `test -f` guard, RESULT-required acceptance,
  head-sha check in artefact.
- **Slack misquote**: kerDim-based B overstates headroom (t17, C19).
  Mitigation: honest-B table in §0 is the only quotable source.
- **Conditionality laundering**: GS/finiteness or Bach inputs quoted
  without their hypothesis. Mitigation: same-sentence label rule §4.
- **Sigma overclaim**: `delta_class <= B` quoted as cond2
  de-conditioning. Mitigation: ceiling sentence mandatory.
- **Cap creep**: expiry followed by silent rerun at higher cap.
  Mitigation: fail-closed wrapper, caps named in Jason decisions.
- **Prep-sheet stacking**: this lane has repeatedly produced design
  sheets without gate artefacts. Mitigation: §5 step 3 timeboxes;
  next artefact per lane is a gate log or a cited kill, measured by
  artefact kind.

## Friction footer

- Trouble: delta lane accumulated design/queue sheets (queue v3,
  alternatives, GS shaving, exec/gate/fold series) while the only
  decision-grade artefacts are certify logs and the R4b diag; expiry
  clauses were written but unenforced, and B was quoted from kerDim
  in some sheets, overstating slack at t17/C19.
  Rule: one design (this file) -> Jason decision -> gate log or cited
  kill per lane; honest-B table is the single quotable slack source;
  measure next swarm by artefact kind (gate logs / cited kills vs
  new sheets), target 0 new delta prep sheets.
- Trouble: GP false-greens (syntax error, missing file, wrong-ref
  dispatch) masqueraded as success three times on 2026-12-21.
  Rule: explicit `--ref` on every dispatch, `test -f` workflow guard,
  RESULT-required acceptance parsed from artefact `slot.log` with
  head-sha match; workflow conclusion is never evidence.
- Trouble: R4b diag had no Phase-1 heartbeat timestamps; rate was
  endpoint-inferred and Phase 2 remains unpriced, so cap pricing is
  a lower bound dressed as an estimate if quoted carelessly.
  Rule: diag wrappers heartbeat elapsed/last-p/rate/RSS every 60 s
  (implemented in `delta_t9_r4c_wrapper.py`); pricing statements name
  unmeasured terms as sensitivity, never point estimates.
- Measure: D1/D2 decision recorded, then t9 slot.log RESULT or
  expiry tail; paper checks return cited numbers/kills in one swarm;
  0 new delta design sheets until one of those lands.
