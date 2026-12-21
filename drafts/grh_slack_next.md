# GRH slack — next steps after t6/t8 certify

Date 2026-12-19 ~21:50 PST. Scope: this file only. No Lean, no git,
no heavy CAS run by this agent; proposed runs are for the main
agent's serialised CAS slot. Everything uncommitted (Jason).

Inputs: `drafts/grh_removal_plan.md` (δ ≤ slack reformulation,
inventory, routes), `drafts/status_2150.md` (ladder results),
`drafts/certify_ladder_scripts.md` (parametrised script/caps).
This sheet supersedes the ladder order in those files where the
measured cliff changes it; it does not supersede their semantics.

## 0. Measured state (do not re-derive, do not upgrade)

- **Unconditional (full `bnfcertify=1`, δ=0):** C7 ker1, t6 ker3
  (slack 0 — exactness was required and got), t8 ker3 (slack 2).
- **Full certify EXIT:124 @900s:** t9 (clgp order 2), t10, t11,
  t12. Logs stageless (START + clgp/fu only). GRH-conditional.
- **t9 quotient `bnfcertify(bnf,1)`:** launched, cap 900s, log
  `drafts/pari_20261219_t9_quotient.log` had START + `clgp 2`, no
  RESULT at last read. Read it before staffing anything below;
  missing RESULT at cap = expiry, class half unpaid.
- **C13:** full + quotient EXIT:124 @3600s (pre-registered
  no-rerun). **C19/t14–t18:** unattempted, larger than C13.
- Cliff is now mapped: success ≤ log10|d_K| 25.9 (t8), expiry
  ≥ 30.7 (t9) at 900s. Every remaining field is past the cliff.
  **Blind longer full-certify runs are off the table** without
  diagnostic stage evidence + Jason machine-commitment decision.

Remaining GRH-conditional fields, slack = (t−3) − kerDim:

| field | log10\|d_K\| | kerDim | slack | note |
|---|---|---|---|---|
| t9  | 30.7 | 4 | 2 | clgp order 2 in ambient; quotient pending |
| t10 | 35.5 | 2 | 5 | best slack/size ratio past cliff |
| t11 | 40.4 | 4 | 4 | |
| t12 | 45.5 | 7 | 2 | ≈ C13 size, C13 failed both routes |
| C13 | 45.7 | 2 | 8 | both routes EXIT:124 @3600s |
| t14 | 55.8 | 6 | 5 | |
| t15 | 60.1 | 5 | 7 | |
| t16 | 66.3 | 3 | 10 | 2 iso rows (separate debt, kerDimUpper 5) |
| t17 | 71.7 | 5 | 9 | 2 iso rows (kerDimUpper 7) |
| t18 | 77.2 | 11 | 4 | |
| C19 | 82.6 | 6 | 10 | 1 iso row (kerDimUpper 7); t19 reuses |

Reminder of what slack buys (`grh_removal_plan.md` §2): rank-bound
route closes iff ambient defect δ = δ_class + δ_unit ≤ slack.
σ route needs δ=0 or a per-field argument that missing ambient
directions cannot break cond1 — slack alone does not give that.
Every claim below must name its route. Iso rows are a separate
debt; neither debt pays the other, and kerDimUpper (iso rows
deleted) is the honest kerDim for C19/t16/t17 until replaced —
slack there is still ≥7 even on kerDimUpper, so iso replacement
stays off the GRH critical path.

## 1. Immediate queue (serialised CAS, cheapest evidence first)

1. **Read t9 quotient log.** Quotient=1 ⇒ δ_class=0 at t9
   (true Cl a quotient of C2, `dim Cl[2] ≤ 1` as computed);
   remaining debt is δ_unit ≤ 2. Expiry ⇒ quotient route is
   also past-cliff at 30.7, which kills quotient hopes for all
   larger fields at comparable caps — record and pivot to §2/§3,
   do not queue t10–t12 quotient runs on spec.
2. **One diagnostic, smallest expired field: t9 `MODE=diag`**
   (debug on, flag-1 bnf, cap 600s, parametrised script from
   `certify_ladder_scripts.md`). Question: generation check or
   unit-index saturation eating the time? t9 supersedes the
   earlier C13-diagnostic-first order: same stage question,
   smallest field, and its answer gates every field above it.
   If 600s of debug yields no stage output, that fact is the
   evidence — stop, do not escalate debug/cap without reporting.
   C13 diag only if t9 diag shows a stage structure worth
   comparing at larger size.
3. **No other certify slots** until 1–2 are read. In particular
   no t14–t18/C19 quotient attempts: C13 precedent + t9 expiry
   make success unlikely and each slot is an hour of the one
   heavy-CAS lane that Coleman/Stoll work also needs.

## 2. δ_unit research (the half quotient never pays)

Staff as swarm research with toy calibration, no large-field
claims without it. Calibration fields are the certified ones
(C7/t6/t8, known δ=0) plus t9 if quotient lands.

1. **2-saturation primitive:** does PARI (`bnfsunit`, saturation
   routines) or Sage expose a check that computed S-units are
   2-saturated in true S-units, at degrees 17–37? Toy first:
   reproduce δ_unit=0 on t6/t8, and a negative control (drop a
   unit / square a generator, check the test detects it).
   A working test pays δ_unit=0 outright — with quotient=1 that
   is δ=0, stronger than slack needs.
2. **Index prime-divisor statement:** citable Buchmann-algorithm
   result constraining prime divisors of the computed unit index
   for our `bnfinit` parameters. Goal is only ruling out / bounding
   the 2-part: δ_unit ≤ slack − δ_class suffices (t10 needs
   ≤5, C13 ≤8, t16/C19 ≤10 — generous targets if any bound exists).
   Exact statement + hypotheses or it does not get staffed;
   folklore here is how GRH labels get silently upgraded.
3. **Killed, do not re-staff:** regulator lower bounds
   (Zimmert/Friedman — computed regulators astronomically larger),
   Minkowski/Zimmert generation, analytic h_K, genus theory.
   Reasons in `grh_removal_plan.md` §4–§5.

## 3. δ_class bounds for large fields (slack is headroom, not progress)

No current route bounds δ_class at t14+/C13/C19. Options ranked
by honesty of payoff:

1. **S-class shaving of GS bound:** Golod–Shafarevich gives
   d ≤ 9–10 vs slacks 8–10 (C19/t16 exact, C13/t17 off by 1)
   *conditional on 2-tower finiteness* (unproved, root
   discriminants in infinite-tower territory) and bounding
   `dim Cl_K[2]`, not δ. Research question with a real payoff
   shape: does passing to Cl_S (S = ramified + bad primes)
   shave the genus part enough to cover the off-by-1 fields,
   and is there an S-tower variant finite for a proved reason?
   Until both answered: conditional observation, never quoted
   without the finiteness hypothesis in the same sentence.
2. **Hecke.jl/KASH literature check** (half-hour swarm task):
   unconditional class-group proof mode, if any, and its
   generation bound vs Minkowski scale at log10|d_K| 45–83.
   No install/run at degree 25–37 without a cited bound that
   beats the cliff. Magma stays pruned (no licence, do not re-ask).
3. **Machine commitment** (days, checkpointed, debug-instrumented,
   possibly independent fields in parallel within 7.8 GiB):
   Jason decision, only with §1 diagnostic stage evidence in
   hand. Pre-register field order by slack/size: t10 (5/35.5)
   before t11 (4/40.4) before t9/t12 (slack 2); C13's slack 8
   does not outrank its two 3600s expiries.

## 4. Fallback discipline (unchanged, restated so it isn't lost)

If §2–§3 produce no δ bound, H2 ships GRH-conditional with the
hypothesis named in statement/leaf, per-field conditional surface
shrunk to exactly the table in §0. OBLIGATIONS rows stay
OPEN-conditional; R3 (last slot) is not spent on leaves a
conditional proof cannot discharge without a Jason decision.
Per-field wins still count: t9 quotient=1 + δ_unit ≤ 2, or any
single δ bound inside slack, removes one named field.

## 5. Acceptance criteria for any GRH-removal claim

1. Log self-describes: tool + version that actually ran, exact
   command/flags, START/stage/RESULT, EXIT; missing RESULT =
   failure even on EXIT:0.
2. clgp/`#fu` matched Selmer-log values before the expensive call
   (provenance assert; cert outcome reported, never asserted).
3. Claim states δ accounting (class half + unit half) against
   the field's slack, and names the route (rank-bound vs σ).
   Quotient=1 is never "field certified".
4. STATUS/OBLIGATIONS updated same turn; labels shrink
   field-by-field, never wholesale; iso-row debt untouched.

## Friction footer

- Trouble: ladder caps were improvised in-shell (900s vs
  pre-registered 1800/3600s) and expiry logs are stageless, so
  the cliff is mapped in size but not in stage; earlier plan
  ordered C13 diagnostic first although t9 is now the smallest
  expired field and answers the same question cheaper; slack
  table invites reading headroom (t16/C19 slack 10) as progress
  although no δ bound exists at those sizes.
- Rule: next certify slot is diagnostic-shaped (debug, stage
  prints, parametrised script) at the smallest expired field
  before any longer/quotient/larger run; every slack quote
  carries its δ-bound status ("slack 10, δ unbounded") and route;
  caps come from the pre-registered sheet or the deviation is
  logged same turn with reason.
- Expected effect: one 600s diagnostic decides whether machine
  commitment is even rational, quotient slots stop being spent
  on spec past the cliff, and GRH surface shrinks only on
  δ-vs-slack evidence.
