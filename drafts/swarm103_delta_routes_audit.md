# swarm103 — delta_class / GRH remaining-routes audit (light)

Date: 2026-12-21. Sources: `STATUS.md` top folds (~09:02–09:11 PST) and
`drafts/design_delta_class_fix.md` (§§0–6). No git/Lean/heavy/GHA run.
This file authorises nothing and changes no cap.

## Honest accounting first

- `delta_paid=0`. No GRH-conditional field has had any part of
  `delta_class` paid: `delta_class` is unbounded at every such field
  (t9–t12, t14–t18, C13, C19); GRH labels unchanged everywhere.
- What *is* paid, and must not be re-sold as delta progress:
  `delta_unit=0` at every GRH-conditional field (Legendre/phi sweep,
  EXIT:0), and Slot V S-unit identification complete (s=0 at
  C7/C13/C19/t10–t18; STATUS routes script: `r2_paying_open=0
  delta_paid=0`). Identification pays nothing toward `delta_class`.
- Target: `delta_class <= B_t` (WEAK, rank-bound only) or
  `delta_class = 0` (STRONG; only form that also de-conditions the
  Stoll sigma/cond2 ambient). Honest B (design §0, sole quotable
  source): t9/t12=2, t11/t18=4, t10/t14=5, t15/t17=7, t16/C13=8,
  C19=9. WEAK with B>0 never de-conditions a cond2 row.
- Unconditional already (`bnfcertify=1`): t4, t5, C7, t6, t8 — do not
  re-staff. t9 flag: computed clgp=[2], so its accounting is
  true-minus-computed-contribution, target still `delta_class<=2`.

## Naming reconciliation (a real friction source)

Two numbering schemes coexist. STATUS's older queue: **R2** = Slot V
coord-0 contingency, **R4** = certify (R4b t9 diag cap600 landed,
EXIT:124 at 77.87% Phase 1; R4c longer t9 / R4d t10 quotient /
R4e C13 rerun not authorised under defaults), **R6** = labelled
GRH fallback (deferred by Jason defaults `1:R4b 2:defer 3:B+C
4:B+D 5:hold-R3`, 2026-12-21 08:15 PST). The design file renumbers
its candidate routes 1–6; its Route 1/2 are the R4-family certify
slots, its Route 6 is STATUS R6, and its Routes 3–5 are new paper
lanes. STATUS R2 is *not* design Route 2. Quote route + mechanism,
never a bare number.

## Live routes (only these)

1. **Certify t9, diag cap1800 (design Route 1 / R4c-family; STRONG).**
   Only field within reach of a cap raise: Phase 1 priced ~771s from
   R4b (61,886 p-units/s, no bad prime to p=37,131,307/47,685,028),
   Phase 2 unpriced; cap1800 tolerates Phase 2 up to 1.34x Phase 1.
   Wrapper `drafts/delta_t9_r4c_wrapper.py` built, fail-closed
   (`R4C_AUTHORIZED=1` required). Success pays t9 only; it does not
   price t10+ (size gap 10–15 orders in |d_K|).
2. **Quotient certify t10, cap900 frozen (design Route 2 / R4d;
   STRONG for class half).** Smallest unattempted field; cliff
   evidence (quotient expired C13 @3600, t9 @900) says success
   unlikely, but it is the cheapest remaining STRONG test. Expiry
   prices quotient dead at deg>=19; no retry at larger fields.
3. **Paper checks, no CAS (design Routes 3b/3c/5 remnants; WEAK at
   best, expected kills).** (a) 3c: cited unconditional
   Odlyzko/Diaz-y-Diaz maximal unramified 2-extension degree at t9
   root disc 63.48 — dead if it allows degree >=2^3 beyond computed.
   (b) 3b: cited analytic index bound evaluated at a specific field;
   reopening needs index<2 on paper, else filed kill. (c) Route 5:
   exact Shafarevich correction at C13 (needs r-d<=11; c=1 is a
   kill) + cited finiteness thresholds at t9/C13/t10. None closes a
   Branch A field; each delivers a cited number or a cited kill in
   one swarm, then stops.
4. **R6 labelled GRH-conditional fallback (design Route 6).** Live
   only as a deferred decision, not as work: minimal hypothesis
   field (`delta_class<=B_t` per field), never bare "assume GRH";
   trigger is delta-exhaustion (routes 1–2 expired/refused + paper
   kills) or a proposed R3 spend, whichever first.

Everything else is dead and must not be re-staffed: Route A u0-line
(reciprocity, every t), immunity R3 (immunity iff delta_class=0),
R1 literature, all six R5 routes, analytic h_K standalone, Minkowski
enumeration, Bach invocation (circular), Frobenius spanning by
enumeration, genus theory as upper bound, GS CAS / `nfhilbert` at
P2 e>=13 (C13 GS EXIT:124 @600 is undecided, not live), Slot V
reruns as delta progress, same-cap certify reruns. **t12 has no live
route** except R6 or a genuinely new method — say so plainly; its
probe gram-assert repair is a v=2 row defect check, not delta work
(`s_needed=7 pays=0`). Fields t11/t14–t18/C13/C19: no certify slot
without per-field diag pricing + a Jason cap decision; B-order
staffing is wrong, size/shave binds.

## Jason decisions still owed

- **D1 (owed, blocking route 1):** authorise t9 diag cap1800,
  yes/no. Ambiguity to resolve, not assume: STATUS 09:11 fold
  records Jason "Ok so do it" for the delta design execution but
  explicitly leaves "the t9 certify cap1800 and t15 ceiling
  decisions stay Jason's unless that instruction is read as covering
  them by main". Main must either record that reading or put D1 to
  Jason; the wrapper stays fail-closed until then. Default if
  unanswered: do not run.
- **D2 (owed, bundle with D1):** authorise t10 quotient cap900 as a
  new machine commitment at a new field. Any cap above 900 needs a
  further named decision, priced only if expiry shows Phase-1
  fraction >50%.
- **D3 (not yet owed):** R6 fallback invocation — deferred by
  standing defaults; owed only at the delta-exhaustion / pre-R3
  trigger above. LTS submission of a conditional leaf would need
  separate approval.
- **D4 (not yet owed):** Tier-1 external certificate as submission
  basis — only when a leaf is otherwise proved.
- Not delta, do not conflate: t15 N ceiling (owed before t15 B
  returns) and R3 spend (`5:spend-R3`) are separate Jason items.

## Cheapest next executable step (frozen caps)

No Jason decision is needed to read, so the cheapest step that can
start now is the **parallel paper-check bundle (route 3a–c), one
swarm, no CAS, caps untouched**: each lane returns a cited number
or a cited kill with the pre-registered reading in design §§2–3,
and expiry of the timebox is recorded as a kill, not another sheet.
In parallel, main puts the D1+D2 bundle to Jason (one question,
priced in design §2) — that, not more design, is the gate to the
only STRONG slots. If D1 is authorised, the executable slot is
exactly: toy rung (done) then one t9 diag cap1800 slot via the
fail-closed wrapper, explicit `--ref`, `inner_timeout_seconds=1900`,
acceptance `RESULT t9_certify mode=diag cert=1 clgp=2 fu=8` +
EXIT:0 + head-sha match in artefact `slot.log` (missing RESULT =
failure at any EXIT); `cert=0` triggers STOP-and-rederive, EXIT:124
records phase/last-p with no auto-escalation (cap3600 is a new
decision). Expected honest outcome even on t9 success:
`delta_class<=B` still open at t11/t12/t14–t18/C13/C19, forcing D3
or a new method — a t9 win must never be quoted as "GRH removal
solved".

RESULT swarm103_delta_routes_audit live_routes=4 certify_t9_cap1800=Jason_D1_owed quotient_t10_cap900=Jason_D2_owed paper_checks=executable_now r6=deferred t12=no_live_route delta_paid=0
EXIT:0

## Friction footer

- Trouble: two route-numbering schemes (STATUS R2/R4/R6 vs design
  Routes 1–6) collide — "Route 2" means Slot V in one file and t10
  quotient certify in the other; bare numbers in briefs will
  mis-staff slots. Rule: always quote route + mechanism + field/cap
  (e.g. "design-Route-2 t10 quotient cap900"), never a bare R-number.
- Trouble: Jason's 09:11 "Ok so do it" sits next to a fail-closed
  wrapper and an explicit STATUS caveat that cap1800 stays his —
  exactly the shape that produces either an unauthorised cap raise
  or a stalled slot nobody owns. Rule: main records the reading of
  that instruction (covers D1 or not) in STATUS before any dispatch;
  silence = not authorised.
- Trouble: this lane keeps producing audit/design sheets (this one
  included) while decision-grade artefacts are only certify logs and
  cited kills. Rule: measure the next delta swarm by artefact kind —
  D1/D2 decision record, slot.log RESULT/expiry tail, or cited
  paper kill; target 0 further delta prep sheets until one lands.
- Measure: D1/D2 answered or explicitly still-owed in next status;
  paper bundle returns 3 cited verdicts in one swarm; delta_paid
  stays 0 in every quote until a cert=1 RESULT lands.
