# fold_sage_exec — fold procedure when the Sage-on-GHA exec lands

Scope: ONLY this file. No Lean/git/heavy CAS run by author.
Date: 2026-12-21. Head at writing: `0e7d291` (measured, read-only).
Leaf in force: **R1.H2.R1.H1 (Branch A, y≡0 mod 6) first**, then
R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last/held.
H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged by anything in this sheet). Nothing solved, nothing
uploadable to Left to Solve from this lane.

## 0. Pre-state at writing (measured, not assumed)

- `grep -c sage .github/workflows/heavy-slot.yml` = **0**: the Sage
  `kind` patch is still unapplied. No smoke run exists.
- Prep stack in this lane: `build_coleman_sage_gha.md` →
  `impl_sage_workflow_patch.md` → `apply_sage_workflow.md` →
  `gate_sage_apply_exec.md` → `exec_sage_patch_apply.md` →
  `run_sage_patch.md` → `do_sage.md`. Six-plus sheets, zero gate
  logs. This sheet is the **fold card that ships with the exec**,
  not another design sheet: it tells main exactly how to fold the
  smoke artefact the moment it lands, and expires after one swarm
  if the exec has not run (see friction footer).
- Exec order itself is owned by `exec_sage_patch_apply.md` /
  `do_sage.md` and is not restated as design here: count-asserted
  apply (dead artifact-copy hunk excluded — workflow already copies
  `drafts/*.json` since 482f1c8), YAML gate, push R1.H2 +
  workflow-only copy to default branch R1.H1, binding t8 smoke
  dispatch (inner cap900 frozen, `timeout_minutes=60` is install
  headroom only, never a cap extension).

## 1. What the smoke is (labels whole, ceiling first)

- Target: t8 Coleman Stage-1 re-export on the runner, reproducing
  the landed local export. t8 labels quoted whole wherever its
  numbers appear: cond2 production landed verifier ok=1 (N=1280),
  field bnfcertify=1 (unconditional field) with driver GRH label
  quoted on the same line, Stage-1 **not true-annihilator**,
  gate=alpha0-unit (`alpha0_hol_mod3=1`, c_e not needed, j0
  unused), finite layer `drafts/h2_coleman_t8_finite.lean`
  sha `ba005bcd…` checked EXIT:0, promotion not started
  (MAIN_LABELS picks owed), promotions/true-Ann/Coleman-closed = 0.
- Smoke PASS reproduces t8 only. It pays **zero** math debt: no
  promotion, no true-Ann intersection, no δ_class movement
  (δ_class still unbounded; tightest slacks t9/t12 B=2), no leaf
  or reduction closed, no LTS upload. Its value is venue proof:
  Sage 10.10 runs on GHA with artefact evidence, unlocking the
  Coleman Stage-1 export queue (t10 p3 → t5/t6 p5 → t12 p5 →
  t14/t11 p3) as parallel per-target dispatches.

## 2. Fold procedure (same turn the smoke artefact lands)

1. **Fetch + verify bundle before quoting anything.** Download the
   run artefact; parse `slot.log`, never the run conclusion (GP/
   Sage green ≠ pass; missing RESULT = failure). Required greps,
   all conjunctive: `EXIT:0`, exact `RESULT` line, export JSON
   present in artefact with sha256 recorded, `kernel_dim=13`,
   `alpha0_hol_pass_rows=1`, Sage version line = 10.10, head sha
   in log = dispatched head, elapsed + peak RSS lines present.
   Any missing line = fold as failure (step 4), not as partial
   PASS.
2. **Record provenance whole.** Runner Sage version vs local
   Sage-env 10.10, install route actually taken (micromamba/cache
   vs fallback), inner cap900 vs job headroom, per-target
   concurrency group, dispatch inputs verbatim. Version drift
   (≠10.10) is a finding, not a footnote: fold it as
   reproduction-with-drift and do not start production exports
   until main adjudicates.
3. **Docs fold same turn.** STATUS.md top fold + `drafts/status_2217.md`
   supersede-in-place (one live sheet; pointer to this card and
   the artefact), plan.md/OBLIGATIONS.md/README.md only where the
   venue fact supersedes a stated blocker ("Coleman exports
   balloon-gated locally" → "Sage-on-GHA smoke PASS, production
   queue dispatchable"). Stale-phrase grep after edit: no live
   line may still claim Sage unavailable on GHA or Coleman
   exports blocked on local memory. agents.md: add/keep the
   heavy-slot rule citation (venue per brief, RESULT-required
   acceptance, caps via inner timeout) — amend contradicting
   lines in the same edit, never stack a second rule.
4. **Failure routing (pre-registered).** Toolchain/install
   failure: one fix per smoke, re-dispatch smoke only, production
   queue stays closed; **two toolchain smoke failures = rollback**
   the sage kind (revert workflow hunk on both branches) and fold
   a dated STOP with the two slot.logs as evidence. RESULT
   mismatch (kernel_dim/gate rows differ): stop-and-re-derive —
   do not tweak script or precision in-slot, caps frozen,
   prec10 frozen; fold both exports' shas side by side.
   EXIT:124 at cap900: expiry is a finding (install+run priced),
   no cap raise without Jason decision.
5. **Launch replacement work before reporting.** On PASS: dispatch
   t10 Stage-1 export (p=3, gate= α₀-unit then c_e Newton
   polygon, j0 banned, `gate=` field mandatory) as its own
   per-target slot; t5/t6 p5 may dispatch in parallel (separate
   runners). On failure/rollback: staff the dated-STOP fold and
   the next Coleman unblock (t8 MAIN_LABELS picks) instead.
   Never end the turn with the queue merely queued.
6. **Commit within approval scope.** Fold commit carries: workflow
   hunk (both branches, R1.H1 workflow-file only), smoke artefact
   log/sha record, docs fold. Nothing submitted to LTS; R3 held;
   no cap/N/precision change rides along.

## 3. Acceptance for this fold (conjunctive)

- Artefact bundle parsed (step 1 greps all present, or failure
  folded with the missing lines named).
- Labels travel whole in every folded line (Stage-1, not
  true-Ann, gate=alpha0-unit, promotions=0, δ_class unbounded).
- Docs superseded in place, stale-phrase grep clean, one live
  status sheet.
- Replacement dispatch(es) actually running, named with run ids,
  before any status reply.
- Ceiling stated in the fold: venue proof only, H2 open,
  ~81%/55% judgement unchanged, nothing uploadable.

## 4. Do-not list

- Do not quote run conclusion as PASS; slot.log RESULT+EXIT or it
  did not happen.
- Do not start production Coleman exports before smoke PASS, and
  do not batch them into one job (per-target parallel, one
  artefact bundle each).
- Do not raise cap900/prec10, widen tolerance, or hand-edit the
  export to match on mismatch.
- Do not claim promotion/true-Ann/closure from a Stage-1
  reproduction; C13/C19 Coleman stays label-gated behind the
  Branch A leaf.
- Do not write a seventh sage prep sheet. This card + the exec
  sheets are the whole prep; next artefact is a gate log or a
  dated STOP.

## Friction footer

- Trouble: sage lane prep:gate = 6+ sheets : 0 gate logs; each
  swarm re-verified "patch unapplied" instead of executing.
  Rule (smallest fix): a venue/toolchain lane gets design →
  impl → one exec card with fold procedure attached; after that
  it is returned unstaffed until a gate log or dated STOP lands.
  This sheet is that fold attachment and expires after one swarm
  unexecuted — measure next swarm by artefact kind (target:
  ≥1 smoke slot.log, 0 new sage sheets).
- Trouble: acceptance lines that live only in job logs are
  unfoldable (OAI lane catch, same pattern). Rule: every
  workflow patch names which uploaded artefact file carries each
  acceptance line, grep-verified before dispatch; here that file
  is `slot.log` + export JSON under the existing `drafts/*.json`
  copy glob — verify the glob in the same commit as the patch.
- Trouble: bare "H1" name collisions across R1.H1 / R1.H2.R1.H1 /
  R3.H1. Rule: fully-qualified leaf names in every brief, fold,
  and status line.
