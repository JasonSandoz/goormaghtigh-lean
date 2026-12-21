# after_sage — Sage-on-GHA lane: execute-or-STOP trigger (swarm13 1/10)

Scope: ONLY this file. NO Lean/git/heavy CAS run by author; nothing
committed/pushed/submitted. Leaf in force: **R1.H2.R1.H1** (Branch A,
y≡0 mod 6) first, then R1.H2.R1.H2 (Branch B), then R1.H2.R2, then
R1.H2.R3 last/held. Fully-qualified names only — bare "H1" is returned
unstaffed (R1.H1 = odd-n Yuan step, R3.H1 = spectral-tail leaf).

## State, quoted whole

- H2 **OPEN**, ~81% unconditional / ~55% LTS-submittable (judgement
  estimate, unchanged 2026-12-20 → 2026-12-21; not a measurement).
  Nothing solved, nothing uploadable to Left to Solve. Jason's standing
  instruction (2026-12-21): if a leaf/reduction is genuinely solved
  (checked EXIT:0, standard axioms only, LTS lint clean), package and
  upload it — that condition is not met.
- Coleman: Stage-1 exports = 4 (C7/C13/C19/t8), promotions /
  true-annihilator / Coleman-closed = 0. t8 finite layer checked
  EXIT:0, gate = alpha0-unit (`alpha0_hol_mod3=1`), c_e not needed,
  j0 criterion banned/insufficient. t8 promotion blocked on
  MAIN_LABELS (2 label fixes + 11 main picks owed); generator refuses
  fused emit until filled. t10/t11/t12/t14 cond2 landed (GRH-conditional,
  Stage-1, not true-Ann) but Coleman Stage-1 exports absent for all
  four. Every Coleman brief/export carries a `gate=` field; gates are
  stated on integral coefficients c_e Newton polygon or α₀-unit, never
  α_j patterns alone.
- δ/GRH: GRH removal turns on δ_class ≤ slack alone (δ_unit sweep done,
  dunit_hi=0 for C13/C19/t9–t18; tightest slacks t9/t12 = 2). Route A
  dead at every t, immunity R3 dead, R1 literature / all six R5 routes
  killed. Live: R2 Slot V (passed C13/C7/C19; t16 PASS rankV=40/
  kerVdim=16, s=0 identification, pays nothing toward δ_class), R4b t9
  diag in flight (cap600 frozen), R6 deferred. No cap escalation
  without Jason decision.
- t15 B diag: EXIT:4 at N=6200 ceiling (precision exhaustion,
  loss 6306 censored), toy/calib PASS, export DISCARD, no cond2 claim,
  no rerun/higher N authorised; C1 dedup moot until structural-loss
  work or a Jason cap decision. t9 cond1=0 genuine (paircheck PASS
  v_all_plus=1, d0_pattern_ok=1, calls=38); enlarged-Γ repair owed.
- Venue: local VM balloon 6,443,824 kB (~6.15 GiB) leaves ~1.8 GiB
  effective; B+D gate (MemAvailable ≥1024 MiB + SwapFree ≥512 MiB)
  possibly never-passable locally. Heavy slots run on GitHub Actions
  (`heavy-slot.yml`, parallel per-target concurrency, env/inner-timeout
  inputs, artefact = `slot-out/` incl. `drafts/*.log` + `drafts/*.json`).
  Local Lean checks remain serialized, main agent only; GHA independent
  targets parallel. Caps frozen; job timeout = headroom only, inner
  timeout enforces the cap. Acceptance = artefact `slot.log` RESULT +
  EXIT (+ export/verifier where applicable); missing RESULT = failure
  (GP exits 0 on syntax error). Killed/SIGTERM run = inconclusive.

## Pre-state, re-measured at writing

- Head `df1dbdf` ("Then sheets"), branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`; default branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H1` carries workflow copy only.
- `grep -ci sage .github/workflows/heavy-slot.yml` = **0** — Sage kind
  patch still unapplied; no Sage smoke artefact exists. Smoke target
  `drafts/coleman_t8_export_fix.py` present; landed t8 export on record
  kernel_dim=13, alpha0_hol_pass_rows=1 (labels whole: Stage-1,
  gate=alpha0-unit, promotions=0).
- Prior lane sheets (`impl_sage_workflow_patch.md`,
  `apply_sage_workflow.md`, `gate_sage_apply_exec.md`,
  `exec_sage_patch_apply.md`, `run_sage_patch.md`, `do_sage.md`,
  `go_sage.md`, `now_sage.md`, `next_sage.md`, `then_sage.md`) all
  expired unexecuted. Staffing this sheet breaches their expiry clauses;
  logged as such below, not disguised as new design.

## Execute-or-STOP order for main (same turn, no third option)

1. Apply the Sage-kind diff per `exec_sage_patch_apply.md` verbatim,
   excluding the superseded artefact-copy hunk (glob already
   `drafts/*.json` since 482f1c8 — do not re-add/revert). Count-asserted
   scripted edit; YAML-parse gate before any push; drift = STOP.
2. Push workflow to R1.H2 and identical workflow-only copy to default
   branch R1.H1 (dispatch requires workflow on default branch), within
   Jason's authorised GHA-queue scope; report both hashes.
3. Binding smoke dispatch: kind=sage, target
   `drafts/coleman_t8_export_fix.py`, inner timeout 900 (cap900 frozen),
   timeout_minutes=60 (install headroom only, never a cap extension).
4. Conjunctive PASS, parsed from artefact `slot.log` + export JSON, not
   run conclusion: EXIT:0 + RESULT line present + export JSON in
   artefact + kernel_dim=13 + alpha0_hol_pass_rows=1 + Sage 10.10
   version logged + head sha matches dispatch head. Any missing line =
   failure. PASS reproduces t8 Stage-1 only — promotions stay 0,
   true-Ann still owed, δ_class untouched, no LTS upload.
5. On PASS, same turn: launch Stage-1 production in parallel
   (t10 p=3 first; t5/t6 p=5 multi-disk; then t12 p5, t14/t11 p3),
   each with `gate=` field, RESULT+JSON sha+validator+mutation
   acceptance, caps frozen; fold STATUS/plan/OBLIGATIONS/README/
   status sheet supersede-in-place with stale-phrase grep; launch
   replacement swarm before reporting.
6. On failure: one fix per smoke, recorded verbatim; rollback the Sage
   kind after two toolchain smoke failures and record a dated STOP in
   STATUS instead. Mismatch vs kernel_dim=13/alpha0 rows =
   stop-and-re-derive, never tolerance widening. EXIT:124 = expiry
   finding, cap not raised in-slot.
7. If main does not execute: record dated STOP (reason + what unblocks)
   in STATUS same turn. Silence/queueing is not an outcome.

## Ceiling / do-not list

- Venue proof only. No δ_class, cond2, true-Ann, leaf, or LTS progress
  is claimed from a smoke PASS. C13/C19 Coleman promotions stay
  label-gated behind Branch A leaf. R3 spend/submit, longer certify
  caps, t15 N/cap raise, R6 fallback: Jason decisions, priced not taken.
- No Magma routes (no licence). No wholesale Mathlib imports. No
  hand-copied survivor tables into Lean. No further sage prep sheet:
  next sage artefact must be the smoke `slot.log` or the dated STOP.

## Friction footer

- Trouble: sage lane is sheets-only across ≥11 sheets with zero gate
  logs; every expiry clause written, none enforced, and this sheet
  itself was staffed past expiry. Prep:gate = ∞:0 in this lane while
  Coleman Stage-1 exports (t10/t5/t6/t12/t14/t11) wait on the venue.
- Rule (smallest fix): a main-held workflow-patch lane gets exactly one
  execute-or-STOP trigger sheet; after it, the lane is returned
  unstaffed until a gate artefact (applied diff + dispatch `slot.log`)
  or a dated STOP lands. Verified patch text ships as a count-asserted
  scripted edit in the same swarm that verifies it — sheets only for
  unverified anchors, with one-swarm expiry.
- Apply: this file is that trigger; main executes §1–6 or records the
  dated STOP, and the next swarm briefs must not staff sage prep.
- Measure: next swarm by artefact kind — target ≥1 sage gate log
  (smoke slot.log) and 0 new sage prep sheets; lanes staffed past
  expiry target 0. Keep/revise/prune the rule on that count.
