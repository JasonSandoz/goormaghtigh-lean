# GRH-removal queue — δ ≤ slack per curve

Date: 2026-12-20 ~03:59 PST (swarm36 8/10). Scope: this file only.
No Lean, no git, no CAS run by this agent; nothing committed/pushed.
Consolidates `grh_delta_next.md` (02:37 PST, single live δ queue),
`status_2150.md`, `grh_delta_rest.md`, `grh_delta_t9t10_next.md`,
`delta_unit_results.md`. Those sheets stay authoritative for detail;
this is the per-curve queue view for scheduling the next slot.

## Accounting (quote verbatim, never upgrade)

δ = δ_class + δ_unit, ambient defect of GRH-conditional `bnf`
(class group + fundamental-unit generation + discrete logs).
Rank-bound route closes iff proved
`δ_class^hi + δ_unit^hi ≤ honest slack`, honest slack =
threshold − kerDimUpper (iso-completion rows deleted; never quote
nominal slack for C19/t16/t17). Any such close is PROVISIONAL
until computed-ambient injection (bridge B1/B2a) is proved.
σ/Stoll route needs δ=0 total or per-field cond1/cond2 immunity;
slack absorption alone never closes σ. Full `bnfcertify=1` ⇒ δ=0.
Quotient `bnfcertify(bnf,1)=1` ⇒ δ_class=0 only. φ Legendre rank
⇒ δ_unit ≤ t − rank φ, unit half only. GS ⇒ conditional
dim Cl_K[2] bound only. Slack is headroom, not progress; a certify
claim cites a RESULT line, never a filename.

## Per-curve queue

| curve | kerDim (upper) | thr | honest slack | δ_unit^hi | δ_class^hi | δ≤slack? | certify status | next step |
|---|---|---|---|---|---|---|---|---|
| t4 | — | — | — | 0 | 0 | **yes, δ=0** | full =1 | none (unconditional) |
| t5 | — | — | — | 0 | 0 | **yes, δ=0** | full =1 | none |
| t6 | 3 (3) | 3 | 0 | 0 | 0 | **yes, δ=0** | full =1, EXIT:0 <1s, clgp1 fu5 | none; zero-slack needed exactly this |
| C7 | 1 (1) | 4* | — | 0 | 0 | **yes, δ=0** | full =1 | none; cond2 vacuous |
| t8 | 3 (3) | 5 | 2 | 0 | 0 | **yes, δ=0** | full =1, EXIT:0, clgp1 fu7 | none; last field below cliff (log10\|d_K\| 25.9) |
| t9 | 4 (4) | 6 | **2** | unbounded | unbounded | no | full+quotient+diag EXIT:124 (900/900/600s, 30.7) | diagnostic field only; σ cond1=0/kerSigmaDim=1 repair owed regardless of δ; no certify rerun on spec |
| t10 | 2 (2) | 7 | **5** | unbounded | unbounded | no | full EXIT:124 @900s; quotient unattempted | **best δ target**: φ Legendre run first (light), then class bound ≤5−δ_unit^hi; quotient gated, not queued |
| t11 | 4 (4) | 8 | **4** | unbounded | unbounded | no | full EXIT:124 @900s; quotient unattempted | second target, same shape as t10; cond2 diag blocked, no cond2 claim |
| t12 | 7 (7) | 9 | **2** | unbounded | unbounded | no | full EXIT:124 @900s | worst slack/size; closes only if a method proved at t10/t11/C13 transfers at ≤2 total |
| C13 | 2 (2) | 10 | **8** | **0** (φ rank 13/13, pmax_used=19, `delta_unit_legendre_c13_20261220.log` EXIT:0) | unbounded; GS+shave target ≤8 conditional | **half**: unit done, class owed | full+quotient EXIT:124 @3600s, pre-registered no-rerun | sole debt δ_class ≤ 8 via non-certify bound; GS gives 9 conditional (off by 1) + tower finiteness unproved |
| t14 | 6 (6) | 11 | **5** | unbounded | unbounded | no | not attempted past cliff | φ run after t10/t11 template; no certify slot |
| t15 | 5 (5) | 12 | **7** | unbounded | unbounded | no | not attempted | best budget-per-size in t14–t18; φ early in that batch |
| t16 | 3 (5) | 13 | **8** (nominal 10) | unbounded | unbounded | no | not attempted | 2 iso rows owed; quote honest 8 only |
| t17 | 5 (7) | 14 | **7** (nominal 9) | unbounded | unbounded | no | not attempted | 2 iso rows owed |
| t18 | 11 (11) | 15 | **4** | unbounded | unbounded | no | not attempted | worst ratio in set; last |
| C19 (=t19) | 6 (7) | 16 | **9** (nominal 10) | unbounded | unbounded | no | not attempted | 1 iso row owed; one closure pays t19 too; cond2=1 GRH=1 |

*C7 threshold not load-bearing (δ=0, cond2 vacuous); do not quote
a C7 slack figure from this sheet.

## Queue order (next slots, main-agent serialised)

1. **φ Legendre δ_unit runs** (light Python, `delta_unit_legendre.py`
   template, positive-only, cap pre-registered): t10 → t11 → t15 →
   t14 → C19 → t16 → t17 → t12 → t18 → t9. C13 already 0.
   Calibration debt: t6/t8 φ still owed for "calibration complete"
   wording (t4 4/4, t5 5/5, C7 7/7 on record).
2. **δ_class bounds** only where δ_unit^hi leaves a reachable
   budget: C13 first (≤8, GS shave ≥1 + tower finiteness), then
   t10/t11 if φ lands low. No Minkowski/analytic/genus routes
   (killed, `grh_removal_plan.md` §4–§5).
3. **Certify: no slot authorised past the cliff on spec.** Cliff:
   success ≤25.9 (t8); t9 30.7 expired all routes; C13 45.7
   expired @3600s no-rerun. Any longer run = Jason
   machine-commitment decision, cap/log pre-registered,
   `certify_one.gp` only, diagnostic at t9 first, stage prints
   mandatory (expiry logs so far carry no stage evidence).
4. Iso-completion rows (C19:1, t16:2, t17:2) are not
   critical-path for δ (honest slack already absorbs them);
   do not block φ runs on them.

## What would change this sheet

- Any φ RESULT line (rank < t still gives a finite δ_unit^hi —
  record it, do not discard as failure).
- A proved δ_class^hi for any field, or GS tower-finiteness proof.
- Jason authorising a post-cliff certify cap.
- Bridge B1/B2a injection proof (upgrades PROVISIONAL closes).

## Friction footer

- Trouble: δ state was spread over ≥6 sheets (`grh_delta_next`,
  `_rest`, `_t9t10_next`, `_c13_t9`, `grh_slack_next`,
  `grh_c13_c19_next`) with overlapping tables; assembling one
  queue required re-deriving honest-vs-nominal slack per curve.
- Rule: this file is the single per-curve δ≤slack queue; detail
  sheets link here and do not restate the table. Update the row
  in the same swarm that lands a φ/certify/GS RESULT.
- Expected effect: next-slot choice is a table read, not a
  six-file merge; nominal-slack misquotes have one place to die.
