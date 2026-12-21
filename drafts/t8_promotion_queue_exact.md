# t8 Coleman promotion — exact queue slot (swarm48 10/10)

Date: 2026-12-20. Source: `drafts/coleman_trueann_v2.md` only.
This file creates no run and authorises none: main owns
sequencing; Lean checks are main-only serialized; one heavy CAS
at a time. No Lean/git/CAS run by author; generator/bridge
untouched; nothing committed/pushed/submitted.

**Unchanged counts (source, at writing): Coleman Stage-1 exports
on disk = 4 (C7, C13, C19, t8); promotions / true-Ann assemblies
= 0; curves closed by Coleman = 0; H2 open.**

## Slot identity

- **Step 1 — G1 t8 promotion. Template; first.** Do not
  parallel-staff a second promotion shape before it lands; every
  later promotion copies this shape.
- Rationale (source): cleanest instance; a shape defect found at
  t14 instead of t8 costs a GRH curve's slot to debug.

## Inputs already on disk (preconditions, not to re-derive here)

- Stage-1 row: `coleman_t8_p3_logD0_export_v2.json`
- Gate: `alpha0_hol_mod3=1`; precision `prec10/guard15`, stable.
- cond2: prod PASS + verifier `ok=1`.
- Label: **unconditional** (bnfcertify=1 class with t6/C7; lends
  nothing to GRH neighbours, and no label is imported across
  curves).
- Dimension guard: Stage-1 `kernel_dim = 2g−1 = 13` (D0-log) ≠
  Selmer `kerDim = 3`. Dimension counting never yields a gate row.

## Ceiling until this slot closes

Quotable now, whole: **"both halves landed, promotion owed"**
(row + cond2 both on disk). Not a true annihilator, not an exact
differential, not membership beyond cond2, not "t8 closed".
True-Ann only when all five assembly parts close for t8 with
labels stated; "curve closed" additionally needs bridge/LTS
wiring (outside this slot).

## Ordered work in the slot

Assembly position: parts (i) Stage-1 gate row and (iii) Stoll
cond1/cond2 membership are landed; promotion = closing
(ii) + (iv) + (v) on top of both halves. No part substitutes
for another.

1. **Basis-factor / pivot audit** of the landed row.
2. **Exact lift:** `α = ω₀ + c·ω₁₃` with `c ≡ 19980 (mod 3^10)`.
3. **Theory labels:** S1a / S1b / S1c identified and labelled
   (shape/theory part (iv), with B1/B2/C1/C2 as applicable per
   source §2; source gives no t8-specific values for these —
   main supplies them, do not invent here).
4. **Single-row fused certificate.** Explicitly forbidden
   substitutes: no vacuous log fill, no two-row rank
   substitution. No hand-edited JSON, no hand-copied row tables
   into Lean — generator-transcribed, byte-identical
   regeneration (constraint on the slot; this sheet touches no
   generator).
5. **Serialized Lean check (main only):** EXIT:0 with standard
   axioms recorded. Finite-data ceiling applies until wired:
   audited transcribed data, not wired into `curve_A`/`curve_B`,
   closes no curve by itself. Source names no Lean file/target
   or command for this step — main pins them before the check;
   this sheet must not guess them.

## Slot discipline if any Coleman re-export is needed

The landed row needs no new export slot. If main nonetheless
re-runs an export: one serialized CAS slot, cap 900s judgement
(~30× t8's 29.08s anchor; expiry = record + reprice, never
silent extension), validator `--strict` + eyeball pins
(basis_factor shape, branch/slice/gate_disks are validator gaps)
+ sha256 in the same slot, or it did not happen. Gate-failure
routing pre-registered: c_e polygon rows → subdisk refinement →
backup prime (new bridge cost) → Route B generator search for
this curve only on a logged Route-A failure (precision EXIT:4
is not that failure; Route B unpriceable, no Magma). No silent
cap extension on EXIT:4/124.

## Exit criterion (exactly one of)

- **Pass:** t8 true-Ann quotable under source §1.5 (all five
  parts closed, labels stated: unconditional,
  `alpha0_hol_mod3=1`, prec10/guard15), becoming the template
  shape for Steps 2–5; **or**
- **Logged shape defect** that reprices Steps 2–5 before any of
  them start.

Anything short of either leaves the ceiling at "both halves
landed, promotion owed" and the counts at the head of this file
unchanged; no % bump, no unqualified "true-Ann".

## Friction footer
- Trouble: "exact slot" extraction from one sheet tempts filling
  gaps (Lean target/command, S1a/S1b/S1c and B1/B2/C1/C2 values,
  row sha256) from neighbouring drafts, creating a second
  wording home. Rule applied: every value above is verbatim
  from `coleman_trueann_v2.md`; each gap is named as main-owned
  instead of guessed. Measure: main can pin the three named gaps
  (Lean target, theory-field values, any re-export sha) without
  editing any inherited value in this file.
- Trouble: §2 slot discipline is written for Coleman *exports*,
  but t8 promotion consumes a landed row; copying the 900s cap
  as if a re-export were queued would silently spend a CAS slot.
  Rule applied: cap stated conditionally ("if any re-export is
  needed"), default = no new export slot.
- Guessed: nothing measured; all counts, caps, congruences, and
  label strings inherited from the source sheet and go stale on
  the next landing.
