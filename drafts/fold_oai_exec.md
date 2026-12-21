# Fold/exec: OAI heavy-slot workflow patch (swarm8 4/10)

Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## State, quotable whole

H2 OPEN (~81% unconditional / ~55% LTS-submittable, judgement).
Current leaf R1.H2.R1.H1 (Branch A) first; nothing solved,
nothing uploadable to Left to Solve. The spectral bridge
(`h2_spectral_bridge_full.lean`, BridgeInputs:3037, 10 fields)
imports OAI modules, so it cannot check on GitHub Actions until
the heavy-slot workflow gains the OAI closure; locally it is
balloon/B+D-gate blocked. Assembly fields 6→7→4 wiring is
venue-blocked on exactly this patch. OAI modules are not
LTS-legal imports; credits travel whole (Gemini Neon High;
spectral additionally OpenAI openai/math `d8a83e95f278` and
Tariolle arXiv:2612.26449).

Pre-state re-verified at writing (head `0e7d291`):
`grep -c -i oai .github/workflows/heavy-slot.yml` = 0 — patch
still unapplied. Seven prep sheets exist in this lane
(build/impl/apply/gate/exec/run/do) with zero gate logs; all
expired. This sheet is the fold trigger, not new design: the
next OAI artefact must be an applied diff + dispatch artefact,
or a dated STOP recorded in STATUS. An eighth prep sheet is
returned unstaffed.

## Exec order (main only, verbatim from prior sheets)

1. Apply `impl_oai_workflow_patch.md` Patch 1–4 plus the gate
   amendment in the same edit: OAI step tees to
   `slot-out/oai.log` under `set -euo pipefail` (job-log-only
   output is not evidence; upload is `slot-out/` only).
   New `oai` input defaults false; `oai=false` slots must stay
   byte-identical in behaviour.
2. YAML-validate; diff-check that no non-OAI path changed.
3. Commit/push workflow to R1.H2 and the identical copy to the
   default branch R1.H1 (dispatch requires default branch),
   within Jason's approval scope; record both head shas.
4. Dispatch bridge target with `oai=true`, inner cap3600 /
   per-module cap1800 frozen, job timeout = install headroom
   only. In parallel, one non-OAI regression slot.
5. Fold artefact same turn (below) before reporting; launch
   replacement work (assembly fields 6→7→4) only on PASS.

## Acceptance (conjunctive, parsed from artefact, not run conclusion)

- `slot-out/oai.log`: sha256 OK ×7 (source pins measured from
  local bytes; local oai-lean tree has no `.git`, so rev alone
  is not a gate), `OAI <module> EXIT:0` ×7 in h2_check.sh
  build order, `oai_rev` line present.
- `slot-out/slot.log`: target EXIT:0, elapsed, peak RSS,
  head sha. Missing RESULT/EXIT line = failure, whatever the
  run conclusion says. Killed run = inconclusive, shape fix
  before retry, never same-shape rerun.
- Regression slot EXIT:0 (non-OAI path unbroken).
- Clone/hash failure = STOP; vendoring OAI sources only with
  licence check + Jason approval. No unpinned clone.
- Caps frozen; no in-slot raise. Labels whole in every quote.

## Fold on landing

- STATUS.md / drafts/status_2217.md (supersede in place, one
  live sheet), plan.md, OBLIGATIONS.md, README.md where
  superseded: record run id, head shas both branches, EXIT,
  peak RSS, and ceiling verbatim — bridge EXIT:0 is a venue
  unblock only; it discharges no hg/spectral/leaf debt,
  closes no curve, and nothing becomes LTS-uploadable.
- Stale-phrase grep for "cannot check on GHA" / venue-blocked
  assembly claims; supersede, don't stack.
- agents.md friction entry if the patch/dispatch hits trouble:
  smallest rule, applied in next swarm briefs.

## Ceiling / do-not list

- Bridge check ≠ spectral closure ≠ leaf solved. δ_class
  still unbounded (tightest t9/t12 B=2); B1/B2/C1/C2 theory
  fields still labelled; R3 held behind Jason approval.
- Do not dispatch OAI targets before the patch lands on both
  branches; do not widen caps to make a red slot green; do
  not quote a green run conclusion without the artefact lines.

## Friction footer

Trouble: seven prep sheets, zero gate logs — expiry clauses
written but unenforced, lane staffed past expiry repeatedly.
Rule: a main-held-edit lane gets one execute/fold trigger
sheet, then is returned unstaffed until the applied diff +
gate artefact lands or a dated STOP is recorded; briefs for
expired lanes name the gate artefact, never a new sheet.
Measure next swarm: lanes staffed past expiry (target 0),
prep:gate ratio per lane. Apply immediately: this sheet is
the trigger; staffing another OAI prep sheet before a gate
log is the logged violation.
