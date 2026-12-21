# H2 swarm7 10/10 — do assembly (dated STOP / venue gate)

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS run by
this agent. Leaf in force: **R1.H2.R1.H1** (Branch A, y≡0 mod 6) —
fully-qualified name only; bare "H1" is returned unstaffed (R1.H1 is
the odd-n Yuan step, R3.H1 is R3's spectral-tail leaf; neither is the
current target). H2 is OPEN, ~81% unconditional / ~55%
LTS-submittable (judgement estimates, unchanged). Nothing is solved,
nothing is uploadable to Left to Solve from this lane.

## Verdict: do not staff another assembly sheet — execute on venue, or STOP

The assembly lane is venue-blocked, not design-blocked. The exec card
(`drafts/exec_assembly_card.md`) and run trigger
(`drafts/run_assembly.md`) already specify the work verbatim. This
sheet is the dated STOP those cards demanded: the next assembly
artefact must be a gate log (EXIT:0 + sha + axioms) or this STOP
stands. A further prep sheet without a gate log is returned
unstaffed.

## Pre-state, re-verified at writing (grep only)

- `h2_spectral_bridge_full.lean`: `BridgeInputs` structure at :3037,
  10 fields; t20/t21/22 dispatch landed, `curve_A ≤19`,
  `no_rawSol:3309` (per prior grep-verification).
- OAI imports at :1–2 and :10
  (`OAI.NumberTheory.Beal.Cyclic.Global/.Local`,
  `OAI.NumberTheory.Beal.Jets.Cast`); Mathlib imports are minimal
  per-module, plus `h2_t20_t21_finite` at :12.
- `.github/workflows/heavy-slot.yml`: `grep -c oai` = 0 — no `oai`
  input/step yet, so the bridge cannot check on GitHub Actions until
  the OAI closure patch (clone openai/math at pinned rev
  `d8a83e95f278`, 7 modules, sha256 pins, tee to `slot-out/oai.log`)
  lands and its smoke artefact exists.
- Local venue: VM balloon ~6.44 GB, effective ~1.8 GiB; B+D gate
  (MemAvailable ≥1024 MiB + SwapFree ≥512 MiB at launch minute) is
  possibly never-passable locally. Kill file alone is GHA-checkable;
  a kill slot is not a bridge check and returns no olean.

## Do, in order, only when a venue opens

Venue (a): local B+D gate passes at the launch minute, logged; or
venue (b): GHA OAI patch pushed (R1.H2 + identical workflow-only
R1.H1 default-branch copy) and smoke artefact shows sha256 OK ×7,
`OAI <m> EXIT:0` ×7, `oai_rev`, target EXIT:0.

Then execute the exec card verbatim, serialized, main-held:

1. Field 6 (`closed_mod4`): inline copy of `prime_dvd_x2x1` — glue
   `RawSol` is a distinct type, defeq will not save it.
2. Field 7 (`prime_factor`): genuinely wire-only; add
   `Mathlib.Data.Nat.Factorization.Induction`.
3. Field 4 (`exists_prime_two_mod_three`): wire + conversion;
   `eq_repunit_of_mul` copy owed; kill olean absent locally, and
   kill:1964 `#print axioms` rides the import (LTS flag — strip
   before any submission file).
4. Per-step acceptance: EXIT:0 log + file sha256 + peak RSS + head
   sha, parsed from the artefact `slot.log` (not the run
   conclusion); missing EXIT/RESULT line = failure; killed run =
   inconclusive, shape fix before retry, never hand-edit generated
   output.
5. Axioms scratch (byte copy + `#print axioms`, scratch only, no
   `#` in submission files): axioms ⊆ {propext, Classical.choice,
   Quot.sound}; `sorryAx` = FAIL.
6. Docs same turn: STATUS.md / plan.md / OBLIGATIONS.md / README.md /
   live status sheet superseded in place (BridgeInputs 10→7 fields),
   stale-phrase grep, friction footer, replacement work launched
   before reporting.

## Ceiling — what this does not finish

Zero math debt paid. Wiring fields 6→7→4 discharges no curve, no
δ_class bound (tightest t9/t12 B=2, δ_class still unbounded),
no Coleman true-annihilator, no cond2 row. Remaining BridgeInputs
fields, theory bridges B1/B2a/B2b/B3 and Coleman C1/C2 stay labelled
blockers; spectral stays a labelled leaf (hg). Applied-unchecked ≠
discharged; venue failure ≠ proof failure; copied bodies are never
edited — a copied-body failure is a STOP, not a patch site. No leaf
or reduction closes here; no LTS upload from assembly wiring alone
(solved-leaf bar: checked EXIT:0 + standard axioms + LTS lint +
zero labelled debt/GRH/CAS conditions + credits, then upload per
Jason's standing instruction). R3 stays held, last slot; caps frozen;
no cap escalation, no gate lowering in-slot.

## Friction footer

- Trouble: assembly lane stacked prep sheets (design → apply → gate →
  exec → run → this) while the bridge sat venue-blocked behind OAI
  imports and the local balloon; prep:gate ratio in this lane is
  sheets:0 gate logs.
- Rule (smallest fix): a venue-blocked lane gets exactly one dated
  STOP naming the two venue-opening artefacts (local B+D pass log, or
  GHA OAI smoke artefact with 7× OAI EXIT:0); further prep sheets in
  that lane are returned unstaffed until a gate log lands. Every
  apply/exec sheet names check venue per file with import-closure
  evidence; dispatch without it is returned unstaffed.
- Apply: next swarm briefs cite this STOP instead of re-staffing
  assembly design; staff the OAI workflow patch lane (the actual
  unblock) instead.
- Measure: next swarm, count assembly artefacts by kind — target
  ≥1 gate log, 0 new prep sheets; lanes staffed past expiry target 0.
  Keep/revise/prune the rule by that count.
