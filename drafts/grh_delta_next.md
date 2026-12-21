# GRH δ — next steps (consolidated)

Date: 2026-12-20 ~02:37 PST. Scope: this file only. No Lean, no git,
no heavy CAS run by this agent; nothing committed/pushed. Proposed
runs are for the main agent's serialised slots (light Python first,
one heavy CAS at a time, caps pre-registered, no silent extension).

Supersedes as the single live δ queue: `grh_delta_next_exec.md`
(its C13 experiment has landed), `grh_slack_next.md`,
`grh_c13_c19_next.md` §3 ordering. Detail sheets remain authoritative
for their fields: `grh_delta_c13_t9.md`, `grh_delta_t9t10_next.md`,
`grh_delta_rest.md`, `delta_class_gs_shaving.md`,
`delta_unit_results.md`, `delta_unit_bound_plan.md`.

## 0. Accounting rules (non-negotiable in every quote)

δ = δ_class + δ_unit is the ambient defect from GRH-conditional
`bnf` (class group + fundamental-unit generation + discrete logs).
Local rows / σ / Coleman / spectral / finite certs are unconditional
*given* the ambient; Stoll σ does not bypass GRH, because its
robustness assumes ambient exhaustiveness — exactly the
GRH-conditioned part.

- **Rank-bound route** closes iff proved
  `δ_class^hi + δ_unit^hi ≤ slack`, slack = (t−3) − kerDim,
  quoted on **honest slack** (kerDimUpper, iso-completion rows
  deleted) until iso rows land. Any such close is PROVISIONAL until
  computed-ambient injection (bridge B1/B2a) is proved.
- **σ/Stoll route** needs δ = 0 total or a per-field cond1/cond2
  immunity proof. Slack absorption alone never closes σ.
- **Full** `bnfcertify(bnf)=1` ⇒ δ=0, both routes.
  **Quotient** `bnfcertify(bnf,1)=1` ⇒ δ_class=0 only, never
  "field certified". **φ Legendre rank** ⇒ δ_unit ≤ t − rank φ,
  unit half only. **GS** ⇒ conditional dim Cl_K[2] bound only,
  tower finiteness unproved, δ_unit untouched.
- Slack is headroom, not progress. Verifier PASS / cond2=1 /
  EXIT:0 never upgrade a GRH label; a certify claim cites a RESULT
  line, never a filename (cf. discarded no-RESULT t4 log).

## 1. Measured state

Unconditional by full certify (δ=0): **t4, t5, t6, C7, t8**.
Every field from t9 up plus C13/C19 remains GRH-labelled.
Certify cliff is mapped: success ≤ log10|d_K| 25.9 (t8);
t9 full+quotient+diag EXIT:124 (900/900/600s, log10|d_K| 30.7);
t10–t12 full EXIT:124 @900s; C13 full+quotient EXIT:124 @3600s
(45.7), pre-registered no-rerun. **No further certify slot is
authorised on spec past the cliff** — any longer run is a Jason
machine-commitment decision with cap/log name pre-registered,
`certify_one.gp` only, diagnostic at the smallest expired field
(t9) first.

| field | kerDim (upper) | thr | honest slack | δ_unit | δ_class | notes |
|---|---|---|---|---|---|---|
| t9  | 4 (4) | 6  | **2** | unbounded | unbounded | clgp order 2 (computed dim Cl[2]=1); σ cond1=0, kerSigmaDim=1 — σ repair owed regardless of δ |
| t10 | 2 (2) | 7  | **5** | unbounded | unbounded | cond2=1 computed-ambient, GRH=1 |
| t11 | 4 (4) | 8  | **4** | unbounded | unbounded | cond2 diag blocked (hidden loss), no cond2 claim |
| t12 | 7 (7) | 9  | **2** | unbounded | unbounded | v3 cond1=1, verifier PASS, GRH |
| C13 | 2 (2) | 10 | **8** | **= 0** (φ rank 13/13, pmax_used=19, `delta_unit_legendre_c13_20261220.log` EXIT:0) | unbounded; GS+shave target ≤8 conditional | cond2=1 GRH=1; sole rank-bound debt is δ_class ≤ 8 |
| t14 | 6 (6) | 11 | **5** | unbounded | unbounded | v3 export running at last fold, no RESULT quoted |
| t15 | 5 (5) | 12 | **7** | unbounded | unbounded | best budget-per-size in t14–t18 set |
| t16 | 3 (5) | 13 | **8** (nominal 10) | unbounded | unbounded | 2 iso rows owed; never quote nominal |
| t17 | 5 (7) | 14 | **7** (nominal 9) | unbounded | unbounded | 2 iso rows owed |
| t18 | 11 (11) | 15 | **4** | unbounded | unbounded | worst slack/size ratio; last |
| C19 (=t19) | 6 (7) | 16 | **9** (nominal 10) | unbounded | unbounded | 1 iso row owed; cond2=1 GRH=1; one closure pays t19 too |

φ calibration: t4 4/4, t5 5/5, C7 7/7, controls exact
(t−1/t−1/t−2/t/t), then C13 production rank 13. t6/t8 calibration
still owed for plan-grade "calibration complete" wording; it does
not gate production runs, whose kept `(p,h,bits)` rows are
self-verifying evidence.

## 2. Next queue, in order

### Step 1 (light, immediate): φ δ_unit rollout t9, t10, then ascending

The cheapest δ evidence available anywhere: pure Python, no CAS
slot, certificate rows recomputable from `g` + unit coefficients.
Loader patch to `drafts/delta_unit_legendre.py` per field (separate
scope), mirroring the C13 loader: coefficients
`ambientGeneratorCoeffs[0..t−1]` from the v3 export JSON,
provenance asserts before any row (`a_0=-1`, exact norms ±1,
`disc(g)=fieldDisc·index²`, generator count/length; fu/clgp only
where the source actually carries them — C13's export dropped
them, do not assume one schema). Positive-only first; controls
afterwards only if wanted, separately capped. Pre-register per
field: `Pmax=2000`, cap 300s, log
`drafts/delta_unit_legendre_t<N>_20261220.log` with
START/stage/row/RESULT/EXIT (missing RESULT = failure even on
EXIT:0), certificate rows as JSON beside the log.

Order: **t9 → t10 → t11 → t12 → t14 → t15 → t16 → t17 → C19 → t18**
(smallest/cheapest first; t18 last). Report exactly:
`RESULT delta_unit t<N> rank=<r> t=<t> dunit_hi=<t-r> rows=<n>
pmax_used=<p> GRH_class=open slack=<honest slack>`.
Expected `r=t ⇒ δ_unit=0`, isolating δ_class as sole debt.
Partial rank still pays (`δ_unit ≤ t−r`); it is an upper bound
only, never evidence δ_unit>0. Stall (`r<t` at Pmax): one
pre-registered Pmax extension, then direct square tests `X²−a`
on kernel combinations in the main CAS slot — never a certify
rerun, never a silent cap extension.

Identification debt (parallel, not blocking): unit-only δ_unit
equals the ambient S-unit defect only given S-generator valuation
exactness (nf-only `idealval` permutation-matrix check, cap 300s,
per field as in `delta_unit_results.md` §4(d)); fallback is φ on
all ambient columns, `δ_S-unit ≤ ambientDim − rank`. Until one
lands, quote "δ_unit (units) ≤ t−r; S-unit identification owed"
with δ_class status, honest slack, and route in the same sentence.

### Step 2: C13 δ_class ≤ 8 — GS shaving (only field where GS can pay)

C13 is the unique field where the designed class payoff completes
a budget: δ_unit=0 landed, slack 8, GS gives d ≤ 9 conditional on
2-tower finiteness, so exactly one shave is needed
(`delta_class_gs_shaving.md`): (A) S-quotient shave ≥1 — certify
some 𝔭∈S_K with [𝔭]∉2·Cl(K); or (B) relation shave ≥2
(r−d ≤ 11; shave of 1 is arithmetically useless alone).
Honesty: until tower finiteness lands, δ_class ≤ 8 trades GRH for
a named unproved hypothesis — never quote the number without that
hypothesis in the same sentence; and it closes only the rank-bound
route, provisionally (B1/B2a), never σ.

Do **not** staff GS for t9/t10 (shave ≥5/≥3 needed vs exactly-1
designed at C13) or t14–t18/C19 (GS shortfalls −1 to −6 vs honest
slack even conditionally; t16/C19 nominal-exact only under triple
caveat iso rows + δ_unit=0 + finiteness). GS numbers always travel
with finiteness + δ_unit caveats.

### Step 3: δ_class routes for the rest (research, after Steps 1–2)

With δ_unit=0 in hand per field, remaining budgets are
δ_class^hi ≤ honest slack: t15/t17 ≤7, t16 ≤8, C19 ≤9 are the
tolerable targets; t9/t12 ≤2 and t18 ≤4 need near-exact bounds.
Candidate routes, in order: quotient certify only under a Jason
machine-commitment decision (Step 0 cliff discipline; t10 quotient
is the smallest unattempted, still past the cliff); S-class GS
shaving generalised only if a candidate-space computation first
shows the needed shave is possible; Hecke/KASH literature check
before any install (Magma pruned, no licence). Killed, do not
retry without a new idea: regulator lower bounds, Minkowski,
analytic h_K/Louboutin/Odlyzko, genus theory, blind certify reruns.

Consumption order for any future δ-bound method (from
`grh_delta_rest.md` §4): **t15 > t14 > t16 > C19 > t17 > t18**;
if the bound is size-independent theory (uniform δ ≤ k), C19
jumps first (honest slack 9, pays t19 too). Uniform-bound closure
order by honest slack: C19 (9) > t16 = C13 (8) > t15 = t17 (7) >
t10 = t14 (5) > t11 = t18 (4) > t9 = t12 (2).

### Step 4: fallback discipline

If δ_class does not land: GRH-conditional H2 labelled as such in
statement/leaf, per-field labels shrink only as fields actually
close, R3 leaf shapes unchanged (no slot spent re-cutting for a
conditional label). Jason decision points, explicitly his:
longer certify runs, GRH-conditional submission vs waiting,
Hecke/KASH install.

## 3. Acceptance for any δ claim

Log self-describes (tool/version, command/flags, START/stage/
RESULT, EXIT; missing RESULT = failure even on EXIT:0);
provenance asserts passed before rows; claim states
δ_class + δ_unit against honest slack and names the route
(rank-bound vs σ) and every conditional hypothesis (GRH,
tower finiteness, B1/B2a provisional) in the same sentence;
STATUS/OBLIGATIONS updated same turn; labels shrink field-by-field,
never by analogy from a neighbouring field.

## Friction footer

- Trouble: δ state was scattered across ≥6 sheets at different
  dates — `grh_c13_c19_next.md` still says "no half of δ is
  bounded" at C13 after φ rank 13 landed δ_unit=0;
  `grh_delta_next_exec.md` pre-registers an experiment already
  run; nominal slacks (t16/C19 10) and nominal-exact GS numbers
  invite quoting budgets iso debt and δ_unit already spent;
  "δ_unit = 0" is quotable-sounding while δ_class remains
  unbounded at exactly the fields where payoff is wanted.
- Rule: one live δ queue (this file) superseded in place on every
  RESULT that changes a δ bound; detail sheets keep field
  arithmetic, this file owns ordering and current bounds; budgets
  quoted on honest (kerDimUpper) slack with nominal in parentheses
  only; every δ claim travels with the other half's status, honest
  slack, route, and conditional hypotheses in the same sentence.
- Expected effect: φ rollout (light, self-verifying) runs before
  any GS/certify spend; C13's sole debt δ_class ≤ 8 is the only
  GS slot staffed; no budget is overstated by iso debt, stale
  sheets, or a half-bound quoted as a closure.
