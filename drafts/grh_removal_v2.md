# GRH removal v2 — δ ≤ slack next steps, per curve

Date: 2026-12-20 ~06:31 PST (H2 swarm46 6/10). Scope: this file
only. No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted; generator/bridge Lean untouched.
Planning sheet only — it authorises no run by itself.

Source of record for every number below:
`drafts/grh_removal_after_t14prod.md` (swarm44, post-t14-prod).
Companions named there stay authoritative for detail:
`drafts/grh_removal_queue.md` (per-curve δ table),
`drafts/grh_delta_next.md` (accounting + φ rollout design),
`drafts/gs_delta_class_c13_exec.md` (C13 GS experiment, exact),
`drafts/status_2217.md` (live status). If a newer RESULT line
contradicts a row here, the RESULT line wins and this sheet is
superseded in place, not stacked.

## 0. Rules that bind every curve below

- δ = δ_class + δ_unit, ambient defect of GRH-conditional `bnf`
  (class group + fundamental-unit generation + discrete logs).
- **Rank-bound close** for a field iff proved
  `δ_class^hi + δ_unit^hi ≤ honest slack`, honest slack =
  threshold − kerDimUpper (iso-completion rows deleted; never
  quote nominal slack for C19/t16/t17). Any such close is
  PROVISIONAL until computed-ambient injection (bridge B1/B2a)
  is proved.
- **σ/Stoll route** needs δ = 0 total or a per-field cond1/cond2
  immunity proof. Slack absorption alone never closes σ: a
  δ ≤ slack close does **not** by itself de-condition a cond2
  prod row (t12, t14). Name the route in every claim sentence.
- φ Legendre rank ⇒ δ_unit^hi = t − rank φ, unit half only.
  Full `bnfcertify=1` ⇒ δ = 0. Quotient `bnfcertify(bnf,1)=1`
  ⇒ δ_class = 0 only. GS ⇒ conditional dim Cl_K[2] bound only,
  tower finiteness unproved, δ_unit untouched.
- Slack is headroom, not progress. A δ claim cites a RESULT
  line, never a filename. Verifier-ok / benign-tolerance /
  cond2 = 1 never upgrade a GRH label.
- **No certify cap extension.** No post-cliff certify slot is
  queued by this sheet, for any curve, at any cap. Cliff as
  measured: success ≤ log10|d_K| 25.9 (t8); t9 full+quotient+
  diag EXIT:124 (900/900/600s, 30.7); t10–t12 full EXIT:124
  @900s; C13 full+quotient EXIT:124 @3600s (45.7),
  pre-registered no-rerun. Any longer certify run is a Jason
  machine-commitment decision, explicitly his, cap and log name
  pre-registered, `certify_one.gp` only, stage prints mandatory,
  diagnostic at t9 (smallest expired field) before any
  production field. Until Jason decides otherwise, δ ≤ slack
  is the only GRH-removal route staffed past t8.
- Killed δ_class routes stay killed (grh_removal_plan §4–§5):
  no Minkowski/analytic/genus bounds. Reopening one needs new
  mathematics cited, not a slot.
- Labels shrink field-by-field, never by analogy from a
  neighbouring field's prod landing.

## 1. Already unconditional — no next step

t4, t5, t6, C7, t8: full `bnfcertify=1`, δ = 0. No φ, no GS,
no certify work owed for GRH removal. Sole residual: t6/t8 φ
calibration debt for "calibration complete" wording only; it
does not gate production φ runs (kept `(p,h,bits)` rows are
self-verifying). Slot t6/t8 φ only in otherwise-idle light time.

Everything from t9 up plus C13/C19 is GRH-labelled. Only
measured δ half anywhere past the cliff: C13 δ_unit = 0
(φ rank 13/13, pmax_used=19,
`delta_unit_legendre_c13_20261220.log` RESULT + EXIT:0).

## 2. Shared φ protocol (Step 1, light, immediate)

Cheapest δ evidence: pure Python
(`drafts/delta_unit_legendre.py` template), no heavy-CAS slot,
certificate rows recomputable from `g` + unit coefficients.
Runs in heavy-slot gaps, main-held, one at a time, caps
pre-registered; does not compete with heavy diag/prod slots.

Queue order (t14 promoted ahead of t15 post-prod; deviation
from grh_removal_queue flagged in source §2, record the chosen
order in the first φ log header):

**t10 → t11 → t14 → t15 → C19 → t16 → t17 → t12 → t18 → t9**
(C13 is not in the φ queue: its δ_unit is already 0; see §4.)

Per field, before any row is computed:

1. Loader patch mirroring the C13 loader (separate scope per
   field): coefficients `ambientGeneratorCoeffs[0..t−1]` from
   the v3 export JSON; provenance asserts first (`a_0=-1`,
   exact norms ±1, `disc(g)=fieldDisc·index²`, generator
   count/length, threshold/kerDim/slack arithmetic,
   certifyMode=0). fu/clgp asserts only where the source
   actually carries them — C13's export dropped them; do not
   assume one schema across fields.
2. Pre-register: `Pmax=2000`, cap 300s, positive-only first,
   log `drafts/delta_unit_legendre_t<N>_20261220.log` with
   START/stage/row/RESULT/EXIT (missing RESULT = failure even
   on EXIT:0), certificate rows as JSON beside the log.
3. Rank < t is still a result: finite δ_unit^hi = t − rank.
   Record it; do not discard as failure and do not silently
   raise Pmax/cap to chase rank t — a bigger scan is a fresh
   pre-registered decision.

Decision gate after each φ RESULT: remaining class budget
B = honest slack − δ_unit^hi.

- B < 0, or B = 0 with δ_class unbounded: rank-bound route
  dead for that field unless δ_class = 0 is proved outright.
  Say so in the queue row the same swarm; do not keep it in
  the δ_class queue on hope.
- B ≥ 1: field joins the Step-2 δ_class queue with exactly
  budget B, in φ-landing order. Each then needs its own
  pre-registered δ_class design (GS arithmetic redone per
  field: signature, computed clgp, S-quotient shave candidate
  space). Do not transplant C13's numbers.

Rank arithmetic per curve (δ_unit^hi = t − rank φ;
B = slack − δ_unit^hi): "rank ≥ r₀" keeps B ≥ 0,
"rank ≥ r₁" keeps B ≥ 1, rank = t gives δ_unit^hi = 0 and
B = slack. These are gates, not predictions.

## 3. Per-curve next steps (φ queue order)

### t10 — φ first
kerDim 2 (upper 2), thr 7, honest slack **5**;
δ_unit, δ_class both unbounded. Certify: full EXIT:124 @900s
— no rerun, no cap extension.
Next: φ loader + run (§2). Gates: rank ≥ 5 ⇒ B ≥ 0;
rank ≥ 6 ⇒ B ≥ 1; rank 10 ⇒ δ_unit^hi = 0, B = 5.
Then: δ_class design only if B ≥ 1, budget exactly B.
Close condition (rank-bound, provisional B1/B2a):
δ_class^hi + δ_unit^hi ≤ 5.

### t11 — φ second
kerDim 4 (upper 4), thr 8, honest slack **4**;
both δ halves unbounded. Certify: full EXIT:124 @900s —
no rerun, no cap extension.
Next: φ loader + run (§2). Gates: rank ≥ 7 ⇒ B ≥ 0;
rank ≥ 8 ⇒ B ≥ 1; rank 11 ⇒ δ_unit^hi = 0, B = 4.
Then: δ_class design only if B ≥ 1, budget exactly B.
Close: δ_class^hi + δ_unit^hi ≤ 4 (rank-bound, provisional).

### t14 — φ third (promoted post-prod)
kerDim 6 (upper 6), thr 11, honest slack **5**;
both δ halves unbounded; no certify attempted past the cliff
— none queued, no cap to extend. Prod row quotable
(cond2=1, depth4, |Y|=4, stable mod4, verifier ok=1,
Stage1-not-trueAnn) **with GRH=1 travelling**; the prod
landing changed the payoff of closing δ, not the budget.
Next: φ loader + run (§2), ahead of t15 because the prod row
is quotable and the field is smaller. Gates: rank ≥ 9 ⇒ B ≥ 0;
rank ≥ 10 ⇒ B ≥ 1; rank 14 ⇒ δ_unit^hi = 0, B = 5.
Then: δ_class design only if B ≥ 1, budget exactly B.
Close: δ_class^hi + δ_unit^hi ≤ 5 closes the **rank-bound
leaf only** (provisional B1/B2a); it does not de-condition
the cond2 prod row — that needs δ = 0 or a cond1/cond2
immunity proof, budgeted as separate theory work. Every t14
quote carries GRH=1 + Stage1-not-trueAnn until a δ RESULT
line says otherwise.

### t15 — φ fourth
kerDim 5 (upper 5), thr 12, honest slack **7** (best
budget-per-size in t14–t18); both δ halves unbounded.
No certify queued, no cap extension; the t15 diag heavy slot
is a separate budget and φ runs in its gaps.
Next: φ loader + run (§2), immediately behind t14.
Gates: rank ≥ 8 ⇒ B ≥ 0; rank ≥ 9 ⇒ B ≥ 1;
rank 15 ⇒ δ_unit^hi = 0, B = 7.
Then: δ_class design only if B ≥ 1, budget exactly B.
Close: δ_class^hi + δ_unit^hi ≤ 7 (rank-bound, provisional).
t14's prod landing says nothing about t15's GRH label.

### C19 (= t19) — φ fifth
kerDim 6 (upper 7; 1 iso-completion row, not critical-path),
thr 16, honest slack **9** — never quote nominal 10.
Both δ halves unbounded. No certify queued, no cap extension.
Next: φ loader + run (§2); do not block on the iso row.
Gates: rank ≥ 10 ⇒ B ≥ 0; rank ≥ 11 ⇒ B ≥ 1;
rank 19 ⇒ δ_unit^hi = 0, B = 9.
Then: δ_class design only if B ≥ 1, budget exactly B;
GS arithmetic redone for this field, C13 numbers not imported.
Close: δ_class^hi + δ_unit^hi ≤ 9 (rank-bound, provisional);
one closure pays t19.

### t16 — φ after C19
kerDim 3 (upper 5; 2 iso-completion rows, not critical-path),
thr 13, honest slack **8** — never quote nominal 10.
Both δ halves unbounded. No certify queued, no cap extension.
Next: φ loader + run (§2); do not block on iso rows.
Gates: rank ≥ 8 ⇒ B ≥ 0; rank ≥ 9 ⇒ B ≥ 1;
rank 16 ⇒ δ_unit^hi = 0, B = 8.
Then: δ_class design only if B ≥ 1, budget exactly B.
Close: δ_class^hi + δ_unit^hi ≤ 8 (rank-bound, provisional).

### t17 — φ after t16
kerDim 5 (upper 7; 2 iso-completion rows, not critical-path),
thr 14, honest slack **7** — never quote nominal 9.
Both δ halves unbounded. No certify queued, no cap extension.
Next: φ loader + run (§2); do not block on iso rows.
Gates: rank ≥ 10 ⇒ B ≥ 0; rank ≥ 11 ⇒ B ≥ 1;
rank 17 ⇒ δ_unit^hi = 0, B = 7.
Then: δ_class design only if B ≥ 1, budget exactly B.
Close: δ_class^hi + δ_unit^hi ≤ 7 (rank-bound, provisional).

### t12 — φ late
kerDim 7 (upper 7), thr 9, honest slack **2**;
both δ halves unbounded; prod cond2 row GRH=1.
Certify: full EXIT:124 @900s — no rerun, no cap extension.
Next: φ loader + run (§2), late in queue (thin slack).
Gates: rank ≥ 10 ⇒ B ≥ 0; rank ≥ 11 ⇒ B ≥ 1;
rank 12 ⇒ δ_unit^hi = 0, B = 2. Anything below rank 10
kills the rank-bound route unless δ_class = 0 outright.
Then: δ_class design only if B ≥ 1, budget exactly B (≤ 2 —
expect this to be the binding constraint; do not staff it
before the φ RESULT).
Close: δ_class^hi + δ_unit^hi ≤ 2 closes rank-bound leaf
only (provisional); cond2 prod row still needs δ = 0 or
immunity proof.

### t18 — φ near-last
kerDim 11 (upper 11), thr 15, honest slack **4**
(worst slack/size ratio in the queue);
both δ halves unbounded. No certify queued, no cap extension.
Next: φ loader + run (§2), near-last.
Gates: rank ≥ 14 ⇒ B ≥ 0; rank ≥ 15 ⇒ B ≥ 1;
rank 18 ⇒ δ_unit^hi = 0, B = 4.
Then: δ_class design only if B ≥ 1, budget exactly B.
Close: δ_class^hi + δ_unit^hi ≤ 4 (rank-bound, provisional).

### t9 — φ last; σ repair owed regardless
kerDim 4 (upper 4), thr 6, honest slack **2**;
both δ halves unbounded. Certify: full+quotient+diag
EXIT:124 (900/900/600s) — no rerun, no cap extension;
t9 is the designated diagnostic field if Jason ever
authorises a longer certify, before any production field.
Next: φ loader + run (§2), last (diagnostic field only).
Gates: rank ≥ 7 ⇒ B ≥ 0; rank ≥ 8 ⇒ B ≥ 1;
rank 9 ⇒ δ_unit^hi = 0, B = 2.
Independent debt: σ repair (cond1=0, kerSigmaDim=1) owed
regardless of δ outcome; a δ ≤ 2 close does not discharge it.
Close: δ_class^hi + δ_unit^hi ≤ 2 (rank-bound, provisional).

## 4. C13 — Step 2, the only staffed δ_class slot

kerDim 2 (upper 2), thr 10, honest slack **8**.
δ_unit^hi = **0** already (φ 13/13, RESULT + EXIT:0, §1) —
no φ step remains. Sole rank-bound debt: **δ_class ≤ 8**.
Certify: full+quotient EXIT:124 @3600s, pre-registered
no-rerun — no cap extension, no exceptions in this sheet.

Next, in order:

1. Exact GS experiment per `gs_delta_class_c13_exec.md`
   (Route A S-quotient shave ≥1; Route B relation shave ≥2
   literature check only).
2. Honesty gate: until a cited unconditional tower-finiteness
   threshold > root discriminant 67.36 lands, any GS
   δ_class ≤ 8 is conditional on unproved 2-tower finiteness —
   it trades GRH for a named hypothesis, it does not remove
   the GRH label. Never quote the number without that
   hypothesis in the same sentence.
3. S-unit identification (stage V1 there) owed before the
   δ_unit = 0 half and the GS half can be summed in a claim.

Close: δ_class^hi ≤ 8 with tower-finiteness discharged
(or δ_class = 0 outright) ⇒ δ ≤ 8 = slack, rank-bound leaf
closed (provisional B1/B2a); σ route still needs δ = 0 or
immunity. C13's GS design is the template for Step-2 fields
in §3, but its numbers never transplant.

## 5. Summary table (honest slack only)

| field | kerDim (upper) | thr | slack | δ_unit^hi | δ_class^hi | next step |
|---|---|---|---|---|---|---|
| t10 | 2 (2) | 7 | 5 | unbounded | unbounded | φ 1st; rank≥6 keeps B≥1 |
| t11 | 4 (4) | 8 | 4 | unbounded | unbounded | φ 2nd; rank≥8 keeps B≥1 |
| t14 | 6 (6) | 11 | 5 | unbounded | unbounded | φ 3rd (promoted); rank≥10 keeps B≥1; prod GRH=1 |
| t15 | 5 (5) | 12 | 7 | unbounded | unbounded | φ 4th; rank≥9 keeps B≥1 |
| C19 | 6 (7) | 16 | 9 | unbounded | unbounded | φ 5th; rank≥11 keeps B≥1 |
| t16 | 3 (5) | 13 | 8 | unbounded | unbounded | φ 6th; rank≥9 keeps B≥1 |
| t17 | 5 (7) | 14 | 7 | unbounded | unbounded | φ 7th; rank≥11 keeps B≥1 |
| t12 | 7 (7) | 9 | 2 | unbounded | unbounded | φ 8th; rank≥11 keeps B≥1; prod GRH=1 |
| t18 | 11 (11) | 15 | 4 | unbounded | unbounded | φ 9th; rank≥15 keeps B≥1 |
| t9 | 4 (4) | 6 | 2 | unbounded | unbounded | φ last; rank≥8 keeps B≥1; σ repair owed |
| C13 | 2 (2) | 10 | 8 | **0** | unbounded; GS target ≤8 conditional | GS experiment + V1 S-unit ID |

Update the row here and in `grh_removal_queue.md` in the same
swarm that lands any φ/GS RESULT; supersede this sheet in
place rather than stacking a v3 beside it.

## 6. Acceptance for any δ claim

Log self-describes (tool/version, command/flags,
START/stage/RESULT, EXIT; missing RESULT = failure even on
EXIT:0); provenance asserts passed before rows; claim states
δ_class^hi + δ_unit^hi against honest slack and names the
route (rank-bound vs σ) and every conditional hypothesis
(GRH, tower finiteness, B1/B2a provisional) in the same
sentence; STATUS/OBLIGATIONS updated same turn.

Fallback if δ_class does not land anywhere: GRH-conditional
H2 labelled as such in statement/leaf, per-field labels shrink
only as fields actually close, R3 leaf shapes unchanged.
Jason decision points, explicitly his: longer certify runs
(no cap extension without him), GRH-conditional submission vs
waiting, Hecke/KASH install.

## Friction footer

- Trouble: δ state still lives in ≥3 sheets
  (grh_removal_queue, grh_delta_next,
  grh_removal_after_t14prod) and this v2 is a fourth unless it
  replaces the per-curve view; t14/t12 prod rows invite
  reading a future δ ≤ slack close as de-conditioning cond2
  (rank-bound ≠ σ); thin-slack fields (t9/t12, slack 2) invite
  staffing δ_class work before the φ RESULT that may kill
  their budget; expired certify caps invite quiet extension
  dressed as "one more try".
- Rule: this sheet is the per-curve δ view — update its row
  (and grh_removal_queue) in the swarm that lands a δ RESULT,
  supersede in place, no v3 stacked; every δ claim names its
  route + hypotheses in the same sentence; no δ_class slot is
  staffed for a field until its φ RESULT leaves B ≥ 1 (C13
  excepted, δ_unit already 0); no certify cap grows without
  Jason's explicit machine-commitment decision, t9 diagnostic
  first.
- Expected effect: φ rollout starts t10 in heavy-slot gaps
  with per-curve rank gates pre-computed, so each RESULT
  immediately yields a keep/kill budget decision; C13 GS
  remains the only staffed δ_class slot; no budget quoted on
  nominal slack; no GRH label upgraded by prod landings,
  verifier-ok, or neighbouring fields.
