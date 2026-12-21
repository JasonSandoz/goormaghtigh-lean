# final_oai — OAI heavy-slot patch: final execute-or-STOP trigger

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch run by author;
nothing committed/pushed/submitted. Main agent executes.

## State, quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement
estimates, unchanged). One reduction at a time: R1.H2.R1.H1
(Branch A, y≡0 mod 6) first, then R1.H2.R1.H2 (Branch B), then
R1.H2.R2, then R1.H2.R3 last/held. Nothing solved, nothing
uploadable to Left to Solve. δ_class unbounded, tightest slack
B=2 (t9/t12); δ_unit=0. Coleman promotions/true-Ann/closed = 0.
Caps frozen; no cap/N extension without Jason. OAI modules are
not LTS-legal; credits travel whole (Gemini Neon High guidance;
spectral tail additionally OpenAI openai/math d8a83e95f278 and
Tariolle arXiv:2612.26449).

## Measured pre-state at writing

- `.github/workflows/heavy-slot.yml`: `grep -ci oai` = **0** —
  OAI patch still unapplied; no `oai` input/step, so targets
  importing OAI modules (spectral bridge/adapter/hg_full class)
  cannot check on GitHub Actions and stay gated by the local
  VM memory balloon (~6.15 GiB balloon, ~1.8 GiB effective).
- Assembly bridge imports OAI modules, venue-blocking assembly
  wire-only fields 6→7→4 until this patch lands + smokes.
- 14 prior `drafts/*oai*.md` sheets on disk, zero OAI gate logs.
  This sheet breaches the prior sheets' expiry by existing; that
  breach is logged here, not hidden. It is the last one: the
  lane is returned unstaffed after this trigger until a gate
  artefact or dated STOP exists.

## Execute-or-STOP order for main (no third option)

1. Apply impl Patch 1–4 from the OAI impl sheet **plus** the
   tee-to-`slot-out/oai.log` amendment in the same edit, so every
   acceptance line lives in an uploaded artefact file, not only
   the job log.
2. Invariant: `oai=false` path byte-identical to current slots.
3. YAML-validate; push workflow to R1.H2 and the identical
   workflow-only copy to default branch R1.H1 (dispatch requires
   the workflow on the default branch), within Jason's approval
   scope for the authorised GHA queue.
4. Dispatch bridge target with `oai=true`, inner cap3600 /
   per-module cap1800 frozen, job timeout = install headroom
   only; parallel non-OAI regression slot alongside (per-target
   concurrency).
5. Same-turn fold of the artefact into STATUS/plan/OBLIGATIONS/
   status sheet; launch replacement work before reporting.

Or: record a dated STOP in STATUS naming why the patch is not
being applied. Another prep sheet is not an option.

## Conjunctive acceptance (artefact-parsed, not run conclusion)

All required, missing line = failure:

- sha256 OK ×7 for the pinned OAI source files, verified
  on-runner before build (local tree has no `.git`, rev alone
  is not a gate);
- `OAI <module> EXIT:0` ×7 in `slot-out/oai.log`;
- `oai_rev` recorded (pinned rev d8a83e95f278…);
- slot `EXIT:0` + elapsed + peak RSS + head sha in `slot.log`;
- non-OAI regression slot still green.

Clone/hash failure = STOP and report; vendoring OAI sources
only with licence check + Jason approval. Killed/SIGTERM run =
inconclusive, shape fix before retry, never a pass.

## Ceiling

PASS = venue unblock only: bridge/assembly checks become
dispatchable on GHA. It closes no hg/spectral/leaf claim,
pays no δ_class, discharges no theory field (B1/B2/C1/C2 stay
labelled), and makes nothing LTS-uploadable. Assembly fields
6→7→4 still need their own EXIT:0 + axioms + docs fold.

## Friction footer

Trouble: OAI lane is 14+ prep sheets, zero applied diffs, zero
gate logs — prep:gate failure, with expiry clauses written in
sheet after sheet and breached by staffing the next one
(including this one). Rule (smallest fix): a main-held
workflow-patch lane gets ONE execute-or-STOP trigger sheet;
after that it is returned unstaffed until an applied diff +
dispatch artefact or a dated STOP exists, and freed swarm slots
move to lanes with a live gate. Acceptance lines must live in
uploaded artefact files, glob/tee grep-verified pre-dispatch —
job-log-only output is not evidence. Measure next swarm by
artefact kind: target ≥1 OAI gate log, 0 new OAI prep sheets,
0 lanes staffed past expiry. Keep/revise/prune this rule by
that measurement.
