# φ queue — t10 first slot (exact protocol)

Date: 2026-12-20 (H2 swarm50 5/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing
committed/pushed/submitted; generator/bridge Lean untouched.
Planning/queue sheet only — it authorises no run by itself.

Source of record: `drafts/grh_removal_v2.md` (§0 rules,
§2 shared φ protocol, §3 t10, §5 table, §6 acceptance).
Companions named there stay authoritative for detail:
`drafts/grh_removal_after_t14prod.md`,
`drafts/grh_removal_queue.md`, `drafts/grh_delta_next.md`,
`drafts/gs_delta_class_c13_exec.md`, `drafts/status_2217.md`.
If a newer RESULT line contradicts a row here, the RESULT
line wins and this sheet is superseded in place, not stacked.

## 1. Slot identity — t10 is φ first

Queue order (§2, t14 promoted ahead of t15 post-prod;
deviation from `grh_removal_queue.md` flagged in source):

**t10 → t11 → t14 → t15 → C19 → t16 → t17 → t12 → t18 → t9**

C13 is not in the φ queue: its δ_unit is already 0
(φ rank 13/13, pmax_used=19,
`delta_unit_legendre_c13_20261220.log` RESULT + EXIT:0).

Record the chosen queue order above in the first φ log
header (i.e. the t10 log header, §3 below).

t10 state (§3/§5): kerDim 2 (upper 2), thr 7, honest
slack **5**; δ_unit, δ_class both unbounded.
Certify: full EXIT:124 @900s — no rerun, no cap extension
(no post-cliff certify slot is queued for any curve at any
cap; any longer certify run is a Jason machine-commitment
decision, explicitly his, cap and log name pre-registered,
`certify_one.gp` only, stage prints mandatory, diagnostic
at t9 before any production field).

Already unconditional (no φ owed): t4, t5, t6, C7, t8
(full `bnfcertify=1`, δ = 0). t6/t8 φ calibration debt
gates "calibration complete" wording only, not this slot.

## 2. What φ proves, and what it does not (§0)

- δ = δ_class + δ_unit, ambient defect of GRH-conditional
  `bnf` (class group + fundamental-unit generation +
  discrete logs).
- φ Legendre rank ⇒ δ_unit^hi = t − rank φ, unit half
  only. For t10: δ_unit^hi = 10 − rank φ.
- **Rank-bound close** iff proved
  `δ_class^hi + δ_unit^hi ≤ honest slack` = 5 for t10.
  Any such close is PROVISIONAL until computed-ambient
  injection (bridge B1/B2a) is proved.
- **σ/Stoll route** needs δ = 0 total or a per-field
  cond1/cond2 immunity proof. Slack absorption alone
  never closes σ: a δ ≤ slack close does not by itself
  de-condition a cond2 prod row. Name the route in every
  claim sentence.
- Full `bnfcertify=1` ⇒ δ = 0. Quotient
  `bnfcertify(bnf,1)=1` ⇒ δ_class = 0 only. GS ⇒
  conditional dim Cl_K[2] bound only, tower finiteness
  unproved, δ_unit untouched. None of these is this slot.
- Slack is headroom, not progress. A δ claim cites a
  RESULT line, never a filename. Verifier-ok /
  benign-tolerance / cond2 = 1 never upgrade a GRH label.
- Killed δ_class routes stay killed
  (`grh_removal_plan` §4–§5): no Minkowski/analytic/genus
  bounds. Reopening one needs new mathematics cited,
  not a slot.
- Labels shrink field-by-field, never by analogy from a
  neighbouring field's prod landing.

## 3. Exact t10 protocol (§2, applied to t10)

Cheapest δ evidence: pure Python
(`drafts/delta_unit_legendre.py` template), no heavy-CAS
slot, certificate rows recomputable from `g` + unit
coefficients. Runs in heavy-slot gaps, main-held, one at
a time, caps pre-registered; does not compete with heavy
diag/prod slots. One heavy CAS at a time is unaffected:
this slot is not a heavy CAS slot.

Before any row is computed:

1. Loader patch mirroring the C13 loader (separate scope
   for this field): coefficients
   `ambientGeneratorCoeffs[0..9]` (i.e. `[0..t−1]`,
   t = 10) from the v3 export JSON; provenance asserts
   first (`a_0=-1`, exact norms ±1,
   `disc(g)=fieldDisc·index²`, generator count/length,
   threshold/kerDim/slack arithmetic — thr 7, kerDim 2
   (upper 2), honest slack 5 — certifyMode=0). fu/clgp
   asserts only where the source actually carries them —
   C13's export dropped them; do not assume one schema
   across fields.
2. Pre-register: `Pmax=2000`, cap 300s, positive-only
   first, log `drafts/delta_unit_legendre_t10_20261220.log`
   with START/stage/row/RESULT/EXIT (missing RESULT =
   failure even on EXIT:0), certificate rows as JSON
   beside the log. Record the §1 queue order in this
   log's header (first φ log).
3. Rank < 10 is still a result: finite
   δ_unit^hi = 10 − rank. Record it; do not discard as
   failure and do not silently raise Pmax/cap to chase
   rank 10 — a bigger scan is a fresh pre-registered
   decision.

## 4. Decision gate on the t10 φ RESULT (§2/§3)

Remaining class budget B = honest slack − δ_unit^hi
= 5 − (10 − rank φ) = rank φ − 5.

Gates (gates, not predictions):

- rank ≥ 5 ⇒ B ≥ 0;
- rank ≥ 6 ⇒ B ≥ 1;
- rank 10 ⇒ δ_unit^hi = 0, B = 5.

Then:

- B < 0 (rank ≤ 4), or B = 0 (rank = 5) with δ_class
  unbounded: rank-bound route dead for t10 unless
  δ_class = 0 is proved outright. Say so in the queue
  row the same swarm; do not keep t10 in the δ_class
  queue on hope.
- B ≥ 1 (rank ≥ 6): t10 joins the Step-2 δ_class queue
  with exactly budget B, in φ-landing order (t10 lands
  first, so first in that queue if it qualifies). It
  then needs its own pre-registered δ_class design (GS
  arithmetic redone per field: signature, computed
  clgp, S-quotient shave candidate space). Do not
  transplant C13's numbers. No δ_class slot is staffed
  for t10 until its φ RESULT leaves B ≥ 1.

Close condition (rank-bound, provisional B1/B2a):
δ_class^hi + δ_unit^hi ≤ 5. This closes the rank-bound
leaf only; σ still needs δ = 0 or an immunity proof.

Next after t10 lands (whatever the gate outcome): t11 φ
second (kerDim 4 (4), thr 8, slack 4; rank ≥ 7 ⇒ B ≥ 0,
rank ≥ 8 ⇒ B ≥ 1, rank 11 ⇒ δ_unit^hi = 0, B = 4),
then the §1 queue in order. C13 remains the only staffed
δ_class slot until a φ RESULT leaves B ≥ 1 elsewhere
(C13: δ_unit^hi = 0 already, sole debt δ_class ≤ 8,
GS conditional on unproved 2-tower finiteness — never
quote that number without the hypothesis in the same
sentence).

## 5. Acceptance for the t10 δ claim (§6)

Log self-describes (tool/version, command/flags,
START/stage/RESULT, EXIT; missing RESULT = failure even
on EXIT:0); provenance asserts passed before rows; claim
states δ_class^hi + δ_unit^hi against honest slack 5
and names the route (rank-bound vs σ) and every
conditional hypothesis (GRH, tower finiteness, B1/B2a
provisional) in the same sentence; STATUS/OBLIGATIONS
updated same turn. Update the t10 row in
`drafts/grh_removal_v2.md` §5 and in
`drafts/grh_removal_queue.md` in the same swarm that
lands the φ RESULT; supersede in place rather than
stacking a v3 beside it.

Fallback if δ_class does not land anywhere:
GRH-conditional H2 labelled as such in statement/leaf,
per-field labels shrink only as fields actually close,
R3 leaf shapes unchanged. Jason decision points,
explicitly his: longer certify runs (no cap extension
without him), GRH-conditional submission vs waiting,
Hecke/KASH install.

## Friction footer

- Trouble: this sheet is a fifth δ surface beside
  grh_removal_queue / grh_delta_next /
  grh_removal_after_t14prod / grh_removal_v2 unless it
  stays a single-slot extract that defers to v2; t10's
  slack 5 invites reading a rank ≥ 6 φ landing (B ≥ 1)
  as a δ close when δ_class is still unbounded; the
  expired t10 certify cap (EXIT:124 @900s) invites a
  quiet "one more try" instead of the φ slot; loader
  schema differs per field (C13 dropped fu/clgp), so a
  copy-pasted C13 loader can assert on absent fields.
- Rule: v2 remains the per-curve δ view — this file
  only pins the t10 first slot exactly; update v2 §5 +
  grh_removal_queue rows in the swarm that lands the
  t10 RESULT and supersede this sheet in place; every
  δ claim names route + hypotheses in the same
  sentence; no t10 δ_class slot until φ leaves B ≥ 1;
  no certify cap grows without Jason's explicit
  machine-commitment decision, t9 diagnostic first;
  fu/clgp asserts only where the t10 export carries
  them.
- Expected effect: t10 φ can start in the next
  heavy-slot gap with loader asserts, Pmax/cap/log
  pre-registered and rank gates (5/6/10) pre-computed,
  so its RESULT immediately yields a keep/kill budget
  decision (B = rank − 5) and the queue advances to
  t11 without re-deriving protocol; no budget quoted
  on nominal slack; no GRH label upgraded by prod
  landings, verifier-ok, or neighbouring fields.
