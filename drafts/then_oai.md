# then_oai — OAI heavy-slot lane: execute-or-STOP trigger

Date: 2026-12-21. Scope: ONLY this file. NO Lean/git/heavy CAS run by author.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement estimates,
unchanged). Order: one reduction at a time inside H2 — R1.H2.R1 leaf H1
(Branch A, y≡0 mod 6) first, then leaf H2 (Branch B), then R1.H2.R2,
then R1.H2.R3 last/held. Nothing solved, nothing uploadable to Left to
Solve. δ_class unbounded (tightest slack B=2 at t9/t12), Coleman
promotions/true-Ann = 0, caps frozen, R3 spend/submit needs Jason
approval. OAI modules are not LTS-legal; credits (Gemini Neon High;
spectral additionally OpenAI openai/math + Tariolle) travel whole.

## Measured pre-state at writing

- `.github/workflows/heavy-slot.yml`: `grep -ci oai` = **0** — OAI patch
  still unapplied; no `oai` input/step on the runner.
- `h2_spectral_bridge_full.lean:1-2` imports
  `OAI.NumberTheory.Beal.Cyclic.Global` / `.Local` (verified by head),
  so bridge/assembly targets venue-blocked on GHA until the patch lands;
  local check remains balloon/B+D-gated.
- 11 prior `drafts/*oai*.md` sheets exist, zero gate logs. This sheet
  breaches their expiry clauses by being staffed; logged, not hidden.

## Then: execute order for main (same turn, or dated STOP)

1. Apply impl Patch 1–4 from `drafts/impl_oai_workflow_patch.md` plus the
   tee-to-`slot-out/oai.log` amendment in the **same** edit (acceptance
   lines must live in the uploaded artefact, not the job log).
2. Invariant: `oai=false` path byte-identical to current workflow;
   YAML-validate before any push.
3. Push workflow to R1.H2 and identical copy to default branch R1.H1
   (dispatch requires default branch), within Jason's approval scope.
4. Dispatch bridge target with `oai=true`, inner cap 3600 / per-module
   1800 frozen, job timeout = headroom only; parallel non-OAI regression
   slot alongside (per-target concurrency).
5. Same-turn fold of the artefact into STATUS/status sheet/plan/
   OBLIGATIONS; replacement work launched before reporting.

## Acceptance (conjunctive, parsed from artefact)

- sha256 OK ×7 for the pinned OAI sources, `OAI <m> EXIT:0` ×7,
  `oai_rev` recorded, slot `EXIT:0` + head sha + peak RSS in `slot.log`.
- Missing any line = failure, whatever the run conclusion says.
- Clone/hash failure = STOP; vendoring only with licence check + Jason
  approval. No unpinned clone, no cap raise in-slot.

## Ceiling

Venue unblock only. Bridge EXIT:0 ≠ hg/spectral discharge, ≠ leaf or
reduction closure, ≠ LTS upload. Assembly fields 6→7→4 still owed after
the venue opens; δ_class, Coleman true-Ann, cond2 t15–t18/t9 repair all
still owed on the Branch A critical path.

## Friction footer

Trouble: eleven OAI prep sheets, zero applied diffs/gate logs — prep:gate
failure with expiry clauses written but unenforced, because the lane is
main-held (workflow edit + push + dispatch) while swarm briefs keep
staffing sheet-writers. Smallest fixing rule: a main-held-edit lane gets
**one** execute-or-STOP trigger sheet, then is returned unstaffed until
an applied diff + dispatch artefact or a dated STOP lands; freed slots
move to gate-able lanes same swarm. Apply in next briefs; measure lanes
staffed past expiry (target 0) and prep:gate ratio by artefact kind.
Next OAI artefact must be the dispatch artefact or dated STOP — a
twelfth prep sheet is returned unstaffed.
