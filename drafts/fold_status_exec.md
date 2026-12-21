# Fold status exec — swarm8 10/10

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS run by
author; nothing committed/pushed/submitted. Main executes the fold.

## Headline, quotable whole

H2 OPEN. Judgement estimate unchanged: ~81% unconditional in-repo /
~55% LTS-submittable. One reduction at a time, first leaf
R1.H2.R1.H1 (Branch A, y≡0 mod 6), then R1.H2.R1.H2 (Branch B),
then R1.H2.R2, then R1.H2.R3 last/held. Nothing solved, nothing
uploadable to Left to Solve yet; Jason's standing instruction is to
upload only when a leaf is genuinely proved (checked EXIT:0,
standard axioms only, LTS lint clean, zero labelled debt).
Defaults authorised 2026-12-21: `1:R4b 2:defer 3:B+C 4:B+D
5:hold-R3`; t15 N ceiling 6200 / cap1800 frozen (main-set under
Jason "Your choice"). Heavy venue is now GitHub Actions
`heavy-slot.yml`, parallel per-target concurrency, separate runners
~15 GiB; local VM balloon ~6.44 GB makes the local B+D gate
(MemAvailable ≥1024 MiB + SwapFree ≥512 MiB) possibly never-passable.
Caps frozen everywhere; no silent cap extension, no gate lowering.

## Landed since the stale status headline — fold these, with ceilings

- GHA smoke EXIT:0, peak RSS ~2.03 GB (alone exceeds local effective
  memory) — venue proof, not math progress.
- t9 paircheck PASS: `v_all_plus=1 d0_pattern_ok=1 calls=38`,
  EXIT:0. Ceiling: cond1=0 for t9 is genuine (kerSigmaDim=1);
  paircheck repairs nothing alone; enlarged-Γ search is the live
  next step, existence not guaranteed (r∈{2,4}).
- t3 probe disc adjudicated: measured field disc d_K=89424=2⁴·3⁵·23
  vs pre-registered polynomial disc(g)=1430784; ratio 16=index²,
  index 4. Not a field mismatch; ramified {2,3,23} unchanged,
  clgp=1, fu=2. Ceiling: G2 Selmer still owed; threshold 0 fails
  by design for t3.
- δ Slot V landings: C7 11/7, C13 32/13, C19 33/19, t16
  rankV=40/kerVdim=16 s=0, t15 and t10 Slot V success. Ceiling,
  quoted with every such RESULT: s=0 identification pays nothing
  toward δ_class; δ_class still unbounded, tightest slacks
  t9/t12 B=2; δ_unit=0 already known; GRH labels unchanged.
- t15 B subset diag EXIT:4 at N=6200 ceiling: toy and calib PASS,
  tree precision exhaustion at rep32 depth2, loss_from_N up to
  6306 > budget. Ceiling: EXIT:4 is precision exhaustion, never a
  cond2 failure; export DISCARD, no cond2 claim; EXIT:4 at the
  authorised ceiling authorises no rerun/higher N — structural
  loss work or a fresh Jason decision is next. C1 dedup moot until
  then. Labels whole: GRH-conditional, cond1=1, s=kerDim=5,
  isoUsed=0, Stage-1/halving diag, not true-Ann.
- Assembly kill check FAIL: `h2_y_mod4_eq2_kill.lean:130:47:
  error: unsolved goals`, EXIT:1 on GHA. Ceiling: venue failure ≠
  proof failure is false here — this is a genuine unsolved-goals
  error at the named line; field wiring claims depending on this
  kill are applied-unchecked at best until a green artefact lands.
- Void/failed dispatches recorded, not hidden: first δ t16 dispatch
  refused (missing `--main-agent-held`), redispatched and PASS;
  φ first run SIGTERM inconclusive; t3 first dispatch cancelled by
  the old single concurrency group; paircheck first run GP syntax
  errors at EXIT:0 with no RESULT = failure (per-row assignments
  fix landed).

## In flight at writing — re-check at fold minute, never quote stale

- φ t10 Lean check rerun (per-row split, generator `--check` PASS;
  ceiling: finite layer only, δ_class open B=5, GRH unmoved).
- R4b t9 certify diag cap600 (`T=9 MODE=diag`); branches
  pre-registered: cert=1 pays t9 δ_class only, EXIT:124 is pricing
  only, missing RESULT = failure, no cap escalation either way.

## Fold execution order (main, same turn as each landing)

1. Parse artefact `slot.log` for RESULT + EXIT + head sha + peak
   RSS. Run conclusion alone is never acceptance; missing RESULT
   on a GP/python slot = failure, however green the run looks.
2. Supersede the live status headline in place (one live sheet max;
   `drafts/status_2217.md` headline still predates the GHA
   landings). Quote the headline above whole; do not drop labels
   (GRH-conditional, Stage-1/not-true-Ann, isoUsed, slack B) from
   any number that carries them.
3. Fold into `STATUS.md` top, then `plan.md`, `OBLIGATIONS.md`,
   `README.md` where superseded; record gate/cap/venue
   supersessions explicitly (GHA runner vs local gate-B/Sage GP;
   apt GP version ≠ Sage-env 2.17.4, logged per run).
4. Stale-phrase grep after the fold: old head shas, "no pick",
   pre-GHA queue discipline, bare "H1" (fully-qualified leaf names
   only: R1.H1 ≠ R1.H2.R1.H1 ≠ R3.H1), any "solved"/"closed"
   wording for a leaf that has not met the solved bar.
5. Launch replacement work before reporting status to Jason; every
   status reply opens with what is running (agents + GHA slots,
   with timestamps), last gate artefact, and next dispatch/gate —
   never bare reassurance.
6. Commit/push only within Jason's approval scope (he authorised
   committing everything and continuing the GHA queue on
   2026-12-21; R3 spend/submit, longer certify caps, t15 N above
   6200, and any LTS upload of unsolved work still need fresh
   approval). Report the hash when a commit lands.

## Acceptance for the fold itself

- Every landed artefact above traceable to a run id / slot.log
  RESULT+EXIT; ceilings quoted in the same breath as the result.
- Estimate denominators both present, labelled judgement, with what
  moved (nothing since ~81%/55%; t15 EXIT:4 and assembly-kill
  failure are priced in as open work, not hidden).
- No leaf/reduction described as solved; upload-to-LTS commitment
  stated as conditional on the solved bar only.
- One live status sheet; superseded sheets carry a pointer, not a
  competing headline.

## Friction footer

Trouble: status-lane prep:gate failure — multiple status sheets
(next/build/gate/exec/run/do) stacked while the live headline stayed
stale and gate artefacts (t15 EXIT:4, assembly-kill EXIT:1) landed
unfolded; Jason has repeatedly had to ask "status?" / "you keep
stopping", which is the user-visible cost of an unfolded headline.
Smallest fixing rule: the fold is part of the slot — a landing is
not done until RESULT+EXIT are parsed from the artefact and the
live headline + STATUS top are superseded in the same turn, with
replacement work launched before any status reply; a status sheet
that is not itself the fold expires after one swarm and the lane is
returned unstaffed. Trigger: any GHA slot completion or swarm
return. Expected effect: status replies quote running artefacts and
the last gate result from a current headline, prep:gate ratio in
the status lane goes to ≤1 sheet per landing. Measure next swarm:
count status-lane sheets vs folded gate artefacts; target ≥1 fold,
0 new prep sheets. Keep/revise/prune after that measurement.
