# GRH removal after t14 prod — next δ ≤ slack steps

Date: 2026-12-20 ~06:11 PST (H2 swarm44 5/10). Scope: this file
only. No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted. Planning sheet for the main agent's
serialised slots; it authorises no run by itself.

Companions (detail stays authoritative there):
`drafts/grh_removal_queue.md` (per-curve δ table, swarm36),
`drafts/grh_delta_next.md` (accounting + φ rollout design),
`drafts/gs_delta_class_c13_exec.md` (C13 GS experiment, exact),
`drafts/status_2217.md` (live status, swarm43 t14 prod fold-in).

## 0. What t14 prod changed — and what it did not

Landed (status_2217, swarm43): t14 prod retry1 N=2510/2520
RESULT cond2=1 depth4 |Y|=4 stable mod4 **GRH=1** isoUsed=0
EXIT:0 wall~681s, verifier ok=1, Lmax=2425 vs diag 2426,
minprec=95, Y_equal=True, claim quotable-benign-tolerance,
Stage1-not-trueAnn. H2 remains open.

GRH consequence: **none yet.** The prod row is quotable only
with GRH=1 travelling; verifier-ok / benign-tolerance /
cond2=1 never upgrade a GRH label. t14's δ state is exactly
what it was before the prod slot: kerDim 6 (upper 6),
threshold 11, honest slack **5**, δ_unit unbounded,
δ_class unbounded, no certify attempted past the cliff.
What changed is the *payoff* of closing t14's δ: it would now
de-condition a quotable prod row, not just a diag row. That
promotes t14 within the φ queue (§2) but changes no budget.

## 1. Accounting (quote verbatim, never upgrade)

δ = δ_class + δ_unit, ambient defect of GRH-conditional `bnf`
(class group + fundamental-unit generation + discrete logs).

- **Rank-bound route** closes a field iff proved
  `δ_class^hi + δ_unit^hi ≤ honest slack`, honest slack =
  threshold − kerDimUpper (iso-completion rows deleted; never
  quote nominal slack for C19/t16/t17). Any such close is
  PROVISIONAL until computed-ambient injection (bridge
  B1/B2a) is proved.
- **σ/Stoll route** needs δ=0 total or a per-field cond1/cond2
  immunity proof. Slack absorption alone never closes σ — so
  a δ ≤ slack close at t14 does **not** by itself make the
  t14 prod cond2 row unconditional; it closes the rank-bound
  leaf for t14. Say which route in every claim sentence.
- Full `bnfcertify=1` ⇒ δ=0. Quotient `bnfcertify(bnf,1)=1`
  ⇒ δ_class=0 only. φ Legendre rank ⇒ δ_unit ≤ t − rank φ,
  unit half only. GS ⇒ conditional dim Cl_K[2] bound only,
  tower finiteness unproved, δ_unit untouched.
- Slack is headroom, not progress. A certify/δ claim cites a
  RESULT line, never a filename.

Unconditional by full certify (δ=0): t4, t5, t6, C7, t8.
Everything from t9 up plus C13/C19 is GRH-labelled. Only
measured δ half anywhere past the cliff: C13 δ_unit=0
(φ rank 13/13, pmax_used=19,
`delta_unit_legendre_c13_20261220.log` RESULT + EXIT:0);
C13's sole rank-bound debt is δ_class ≤ 8.

## 2. Next steps, in order

### Step 1 (light, immediate): φ δ_unit rollout

Cheapest δ evidence available: pure Python
(`drafts/delta_unit_legendre.py` template), no heavy-CAS
slot, certificate rows recomputable from `g` + unit
coefficients. It therefore does not compete with the t15
diag heavy slot (next_slots_after_t14diag: t15 diag N=3460
→ L1 → t11 prod); schedule φ runs in the gaps, main-held,
one at a time, caps pre-registered.

Order (one deviation from grh_removal_queue §queue-1,
flagged): **t10 → t11 → t14 → t15 → C19 → t16 → t17 →
t12 → t18 → t9.** t14 moves ahead of t15 because its prod
row is now quotable (§0) and its field is smaller; t15's
larger slack (7 vs 5) still makes it the best
budget-per-size in t14–t18, so it stays immediately behind.
If main prefers zero churn over this promotion, the old
order loses nothing mathematical — record which was chosen
in the first φ log header.

Per field, before any row is computed:

- Loader patch mirroring the C13 loader (separate scope per
  field): coefficients `ambientGeneratorCoeffs[0..t−1]` from
  the v3 export JSON; provenance asserts first (`a_0=-1`,
  exact norms ±1, `disc(g)=fieldDisc·index²`, generator
  count/length, threshold/kerDim/slack arithmetic,
  certifyMode=0). fu/clgp asserts only where the source
  actually carries them — C13's export dropped them; do not
  assume one schema across fields.
- Pre-register: `Pmax=2000`, cap 300s, positive-only first,
  log `drafts/delta_unit_legendre_t<N>_20261220.log` with
  START/stage/row/RESULT/EXIT (missing RESULT = failure
  even on EXIT:0), certificate rows as JSON beside the log.
- A rank < t is still a result: it gives finite
  δ_unit^hi = t − rank. Record it; do not discard as
  failure and do not silently raise Pmax/cap to chase
  rank t — a bigger scan is a fresh pre-registered decision.
- Calibration debt (t6/t8 φ) still owed for "calibration
  complete" wording; it does not gate production runs,
  whose kept `(p,h,bits)` rows are self-verifying. Slot
  t6/t8 φ only in otherwise-idle light time.

Decision gate after each φ RESULT: remaining class budget
= honest slack − δ_unit^hi. If ≤ 0 with δ_class unbounded,
that field's rank-bound route is dead unless δ_class=0 is
proved outright — say so in the queue row the same swarm,
do not keep it in the δ_class queue on hope. If ≥ 1, the
field joins the Step-2 queue with that exact budget.

### Step 2: δ_class bounds, only where budget survives

- **C13 first and currently only staffed slot:**
  δ_class ≤ 8 via the exact GS experiment in
  `gs_delta_class_c13_exec.md` (Route A S-quotient shave
  ≥1; Route B relation shave ≥2 literature check only).
  Honesty gate: until a cited unconditional tower-finiteness
  threshold > root discriminant 67.36 lands, any GS
  δ_class ≤ 8 is conditional on unproved 2-tower finiteness
  — it trades GRH for a named hypothesis, it does not
  remove the GRH label. Never quote the number without
  that hypothesis in the same sentence. S-unit
  identification (stage V1 there) is owed before the
  δ_unit=0 half and the GS half can be summed in a claim.
- t10/t11/t14/t15 (in φ-landing order) join only if φ
  leaves a reachable budget; each then needs its own
  pre-registered δ_class design (GS arithmetic redone per
  field: signature, computed clgp, S-quotient shave
  candidate space). Do not transplant C13's numbers.
- Killed routes stay killed (grh_removal_plan §4–§5):
  no Minkowski/analytic/genus δ_class bounds. Reopening
  one needs new mathematics cited, not a slot.

### Step 3: certify — no cap extension, no slot on spec

**No certify cap is extended by this sheet, and no post-cliff
certify slot is queued.** Cliff as measured: success
≤ log10|d_K| 25.9 (t8); t9 full+quotient+diag EXIT:124
(900/900/600s, 30.7); t10–t12 full EXIT:124 @900s; C13
full+quotient EXIT:124 @3600s (45.7), pre-registered
no-rerun. t14 prod landing changes none of this — halving
wall and certify wall are unrelated budgets.

Any longer certify run is a Jason machine-commitment
decision, explicitly his, with cap and log name
pre-registered, `certify_one.gp` only, stage prints
mandatory (expiry logs so far carry no stage evidence),
and a diagnostic at the smallest expired field (t9) before
any production field. Quotient certify, if ever authorised,
proves δ_class=0 only and must be quoted as such. Until
Jason decides otherwise, δ ≤ slack (Steps 1–2) is the only
GRH-removal route staffed past t8.

### Step 4: route honesty — rank-bound vs σ, bridge debt

- Every δ ≤ slack close is PROVISIONAL until bridge
  B1/B2a computed-ambient injection is proved, and closes
  the rank-bound leaf only. Fields whose H2 leaf runs
  through σ/Stoll (incl. t14's cond2 row) additionally need
  δ=0 or a per-field cond1/cond2 immunity proof; budget
  that as separate theory work, do not let a slack close
  be quoted as de-conditioning a cond2 row.
- t9 σ repair (cond1=0, kerSigmaDim=1) is owed regardless
  of δ; t9 stays last in the φ queue (slack 2, diagnostic
  field only).
- Iso-completion rows (C19:1, t16:2, t17:2) are not
  critical-path for δ — honest slack already absorbs them;
  do not block φ runs on them, and never quote nominal
  slack (C19 10, t16 10, t17 9) in a δ budget.

## 3. Current δ state (one table, honest slack only)

| field | kerDim (upper) | thr | honest slack | δ_unit^hi | δ_class^hi | next |
|---|---|---|---|---|---|---|
| t9  | 4 (4)  | 6  | 2 | unbounded | unbounded | φ last; σ repair owed |
| t10 | 2 (2)  | 7  | 5 | unbounded | unbounded | φ first |
| t11 | 4 (4)  | 8  | 4 | unbounded | unbounded | φ second |
| t12 | 7 (7)  | 9  | 2 | unbounded | unbounded | φ late; prod cond2 GRH=1 |
| C13 | 2 (2)  | 10 | 8 | **0** (φ 13/13) | unbounded; GS target ≤8 conditional | Step-2 GS experiment |
| t14 | 6 (6)  | 11 | 5 | unbounded | unbounded | φ third (promoted, §0/§2); prod cond2 quotable GRH=1 |
| t15 | 5 (5)  | 12 | 7 | unbounded | unbounded | φ fourth; diag N=3460 is the heavy slot |
| t16 | 3 (5)  | 13 | 8 | unbounded | unbounded | φ after C19 |
| t17 | 5 (7)  | 14 | 7 | unbounded | unbounded | φ after t16 |
| t18 | 11 (11)| 15 | 4 | unbounded | unbounded | φ near-last; worst ratio |
| C19 (=t19) | 6 (7) | 16 | 9 | unbounded | unbounded | φ fifth; one closure pays t19 |

Update the row in this table (and grh_removal_queue) in the
same swarm that lands any φ/GS/certify RESULT; supersede
this sheet in place rather than stacking a new one.

## 4. Acceptance for any δ claim

Log self-describes (tool/version, command/flags,
START/stage/RESULT, EXIT; missing RESULT = failure even on
EXIT:0); provenance asserts passed before rows; claim states
δ_class^hi + δ_unit^hi against honest slack and names the
route (rank-bound vs σ) and every conditional hypothesis
(GRH, tower finiteness, B1/B2a provisional) in the same
sentence; STATUS/OBLIGATIONS updated same turn; labels
shrink field-by-field, never by analogy from a neighbouring
field (t14 prod quotable ⇒ nothing about t15's GRH label).

Fallback if δ_class does not land anywhere: GRH-conditional
H2 labelled as such in statement/leaf, per-field labels
shrink only as fields actually close, R3 leaf shapes
unchanged. Jason decision points, explicitly his: longer
certify runs, GRH-conditional submission vs waiting,
Hecke/KASH install.

## Friction footer

- Trouble: t14 prod landing invites two misquotes — reading
  verifier-ok/benign-tolerance as GRH progress (it is not;
  GRH=1 travels), and reading a future t14 δ ≤ 5 slack
  close as de-conditioning the cond2 prod row (rank-bound
  ≠ σ). Also the φ queue order in grh_removal_queue predates
  t14 prod, so its t15-before-t14 order no longer reflects
  payoff; and δ state still lives in ≥3 sheets
  (grh_removal_queue, grh_delta_next, this one).
- Rule: every t14 quote carries GRH=1 + Stage1-not-trueAnn
  until a δ RESULT line says otherwise; every δ claim names
  its route in the same sentence; φ order deviation (t14
  promoted) is flagged where it deviates and recorded in
  the first φ log header; this sheet + grh_removal_queue
  rows update in the swarm that lands a δ RESULT, no new
  sheet stacked.
- Expected effect: φ rollout (light, self-verifying) runs
  in heavy-slot gaps starting t10; C13 GS remains the only
  staffed δ_class slot; no certify cap quietly grows; no
  budget is quoted on nominal slack or upgraded by a
  neighbouring field's prod landing.
