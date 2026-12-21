# R1.H1-first — δ order under one-reduction-at-a-time (7/10)

Date: 2026-12-21. Scope: this file only; no Lean/git/heavy CAS/
commit run by this agent. Planning sheet — authorises no run.
Jason sequencing (2026-12-21): solve one H2 revision/reduction
at a time, start with the first, keep going until all solved.
δ detail remains `drafts/finish_delta.md`; this sheet only
re-orders δ staffing under that sequencing.

## 0. Naming pin (three different H1s — do not conflate)

- `R1.H1` (`lab/tree/R1.lean:26`): odd n, Yuan 2005. **No δ
  field belongs to it.** δ is entirely an even-n (R1.H2)
  ambient-defect debt. Under strict one-at-a-time, δ slots do
  not jump ahead of the first reduction; they queue behind it
  in the order below, ready to fire (GitHub Actions heavy-slot
  now removes the local balloon gate; caps stay frozen).
- `R1.H2.R1.H1` (`lab/tree/R1.H2.R1.lean:63`): y ≡ 0 mod 6,
  t ≥ 3 — this is Branch A. Its δ fields are t9–t18 below
  (t6, t8 already unconditional).
- `R1.H2.R1.H2`: y ≡ 2 mod 18, every divisor of t ≡ 1 mod 6 —
  Branch B. Its δ fields are C13, C19 (C7 unconditional).
  Small-t t4/t5 unconditional, no δ debt.

## 1. δ state carried in (from finish_delta.md, quotable whole)

- δ_unit^hi = 0 at every GRH field (t9–t18, C13, C19); unit
  half done, do not re-staff.
- Unconditional (bnfcertify=1, δ=0): t4, t5, t6, C7, t8.
- Remaining debt: δ_class^hi ≤ B, B = (t−3) − kerDimUpper.
  Branch A: t9/t12 B=2, t11/t18 B=4, t10/t14 B=5,
  t15/t17 B=7, t16 B=8. Branch B: C13 B=8, C19 B=9.
- Dead, do not re-staff: Route A (reciprocity shave=0),
  immunity (iff δ_class=0), R1 literature, all R5,
  certify past cliff (t9 diag/full/quotient EXIT:124,
  C13 EXIT:124 @3600s, no-rerun pre-registered).
- Ceiling: δ_class ≤ B de-conditions the rank bound only
  (provisional on bridge B1/B2a); it never de-conditions a
  cond2/Stoll row, which needs δ=0 total. GS numbers carry
  unproved 2-tower finiteness in the same sentence, always.

## 2. Order under one-reduction-at-a-time

### Phase 0 — first reduction (R1.H1): δ idle
No δ slot is critical-path. Prep only: keep this order and
finish_delta.md current; any δ run launched now must be
labelled off-sequence prep, not progress on the first leaf.

### Phase 1 — Branch A (R1.H2.R1.H1), tightest B first
Serial heavy slots (GHA heavy-slot, one at a time, caps frozen,
RESULT+export+verifier bundle or it does not count):
1. **t9** — R4b diag cap600 (Jason defaults authorised;
   stage/heartbeat evidence, pays no field alone; t9 clgp [2]
   means δ_class definition re-derived before any t9 quote;
   σ cond1 repair is separate debt, not δ).
2. **t12** — B=2, no live paying route; Slot V identification
   only if staffed, never sold as δ progress.
3. **t11, t18** — B=4, identification queue.
4. **t10, t14** — B=5, identification queue (t10 after
   t16/t15 in R2 order).
5. **t15, t17** — B=7; t15 is R2-payable (s=2) after t16.
6. **t16** — B=8; R2 Slot V first in its queue (s=2 payable,
   expected s=0 = identification landed, not failure;
   kerDimUpper 5 isoUsed=2, honest B=8 not nominal 10).
   R2 order inside Phase 1: t16 → t15 → t10 → rest.
   C13 Slot GS EXIT:124 @cap600 undecided: zero-nfhilbert
   redesign required before any GS rerun, cap never extended.

### Phase 2 — Branch B (R1.H2.R1.H2)
7. **C13** — B=8, s=1 R2-payable; Slot V landed 32/13;
   [269] label and δ_class ≤ 8 ride every quote.
8. **C19** — B=9, s=1 R2-payable; Slot V landed 33/19;
   kerDimUpper=7 (isoUsed=1) rides every quote.
   C7 done (δ=0, Slot V 11/7) — calibration control only.

### Phase 3 — fallback decision (R6, deferred)
Only if δ_class lands nowhere by the time its leaf is the
active reduction: GRH-conditional H2 with hypothesis named
in statement/leaf, per-field label shrink, R3 spend choice
(hold / disclose / conditional if rules allow) taken then,
not now. Jason defaults: R6 defer, R3 held.

## 3. Acceptance (per field, unchanged)

δ finished per field iff: full certify=1 (δ=0), or
quotient=1 + δ_unit=0 + Slot V (δ_class=0), or proved
δ_class^hi ≤ B with hypotheses named in-quote (rank-bound
only). Every δ claim carries other half, honest B, route,
hypotheses, RESULT citation. Timeout = recorded, field stays
GRH-labelled, no auto-escalation, no cap growth in-slot.
A paying GS shave is conditional on tower finiteness and
forces δ re-derivation before any quote.

## Friction footer
- Trouble: "H1" names three different leaves (R1.H1 odd-n,
  R1.H2.R1.H1 Branch A, R3 H1 spectral tail); briefs saying
  "H1-first" without the full path staff the wrong queue —
  δ has zero fields in R1.H1 and would idle or, worse,
  jump the sequence Jason just set.
- Rule: every sequencing brief writes the full reduction
  path (R1.H1 / R1.H2.R1.H1 / R3.H1) and states which phase
  its slot belongs to; off-phase slots are labelled prep.
- Measure: next swarm briefs cite phase numbers from §2;
  any δ slot proposed during Phase 0 without the prep label,
  or any B quoted without kerDimUpper provenance, is logged
  as a rule violation, not run.
