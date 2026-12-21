# go_status — H2 swarm9 10/10 status sheet

Scope: ONLY this file. NO Lean/git/heavy CAS run by this agent.

## Headline (quotable whole)

H2 OPEN. Judgement estimate unchanged: **~81% unconditional /
~55% LTS-submittable** (estimates, not measurements; no gate
artefact since last estimate moves either number). Sequence:
one reduction at a time inside H2, leaf **R1.H2.R1.H1**
(Branch A, y≡0 mod 6) first, then R1.H2.R1.H2 (Branch B),
then R1.H2.R2, then R1.H2.R3 last (held). **Nothing solved,
nothing uploadable to Left to Solve** — upload commitment is
conditional on a genuine solve (checked EXIT:0, standard
axioms only, LTS lint clean, zero labelled debt).

Head at writing: `81bb8c3` on
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` (pushed);
workflow-only copy on default branch R1.H1 (`9ac88bc`).
Venue: GitHub Actions heavy-slot, parallel per-target
concurrency, inner-timeout caps frozen, job timeout =
headroom only. Local VM balloon (~6.15 GiB) makes local
heavy Lean/CAS gate possibly never-passable; Lean checks
serialized locally, parallel per-target on GHA.

Defaults in force (Jason 2026-12-21 08:15 PST):
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`; t15 N ceiling
6200 / cap1800 frozen (Jason "Your choice", set by main).

## Landed gate artefacts (with ceilings)

- GHA smoke `h2_valuation_kill.lean` EXIT:0, peak RSS
  ~2.03 GB (run 50845431550). Venue proof only.
- **t9 paircheck PASS** (run 50848701579):
  `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1
  calls=38`, EXIT:0. Ceiling: cond1=0 is genuine
  (kerSigmaDim=1, s=4, slack B=2, GRH-conditional);
  enlarged-Γ repair is live, nothing repaired yet.
- **t3 probe** (run 50848709075): clgp_order=1, fu=2,
  n2=1, `disc_ok=0` adjudicated — probe measured field
  disc d_K=89424=2⁴·3⁵·23, acceptance constant was
  polynomial disc(g)=1430784, ratio 16=index² (index 4).
  Ramified {2,3,23} unchanged; G2 Selmer (amb=8,
  targets=[2,1,1], cap900) is next, exporter .gp absent.
- **δ Slot V landings pay nothing toward δ_class**:
  C7 rankV/kerVdim 11/7, C13 32/13, C19 33/19,
  t16 (run 50851319589) `rankV=40 kerVdim=16 s=0`
  identification, t15/t10 Slot V success (RESULT to copy
  verbatim from artefact at fold). δ_unit=0 everywhere;
  GRH removal still turns on **δ_class≤slack alone**,
  tightest t9/t12 B=2, δ_class unbounded. Route A dead
  every t, immunity R3 dead, R6 deferred.
- **t15 B EXIT:4 at ceiling** (run 50850926820): toy and
  calib PASS, tree precision exhaustion at rep32 depth2,
  loss_from_N=6306 censored above N=6200 ceiling.
  Labels whole: GRH-conditional, cond1=1, s=kerDim=5,
  isoUsed=0, Stage-1/halving subset-diag reps 16,32,
  export DISCARD, no cond2 claim. EXIT:4 is precision
  exhaustion, never a cond2 failure. Pre-registered
  reading: **no rerun / higher N authorised**, C1 dedup
  moot until structural decision. Priced Jason decision:
  structural loss work vs raise ceiling vs defer/leapfrog
  t18 (default defer→structural). Caps never silently
  extended.
- **Assembly kill EXIT:1** (run 50851678582):
  `h2_y_mod4_eq2_kill.lean:130:47: error: unsolved goals`.
  Kill file is not checked-green; wiring owed, zero math
  debt paid by wiring alone. Bridge check venue-blocked:
  OAI imports exclude GHA until OAI workflow patch+smoke;
  BridgeInputs still 10 fields, wire-only order 6→7→4.
- Void/failed dispatches recorded, not hidden: φ first
  run SIGTERM inconclusive (50845845193), t3 probe first
  dispatch cancelled by old single concurrency group
  (50846493139), paircheck first run GP syntax errors at
  EXIT:0/no RESULT = failure (50846501482), δ t16 first
  dispatch refused missing `--main-agent-held` (50850933151).

## In flight at writing

- **φ t10 Lean check** run 50847253259, in_progress.
  Per-row split, generator `--check` PASS, Lean-unchecked
  until artefact `slot.log` shows EXIT:0. SIGTERM again →
  generator shape fixes (progress markers, split row_ok_4,
  timeout≥60), never hand-edit, never retry local monolith
  shape (OOM EXIT:-9 on record). Finite layer only;
  δ_class B=5 open, GRH unmoved.
- **R4b t9 certify diag** run 50850919084, in_progress,
  cap600 inner timeout, `T=9 MODE=diag`. Diagnostic only:
  cert=1 shrinks GRH for t9 only; EXIT:124 = pricing only,
  R4d priced not authorised, no cap escalation.

## What is left (Branch A leaf critical path)

1. cond2 t15 (decision above) / t16 / t17 (isoUsed=2
   gated) / t18 (ungated, N band 6500–7500 re-fixed from
   t15 B outcome — now EXIT:4, so band needs main/Jason
   re-fix, stale 8660 banned); t9 enlarged-Γ (driver
   skeleton calibration OK, boxes + exact verifier owed,
   cap3600 frozen).
2. Coleman true-annihilator promotions: Stage-1 exports 4,
   promotions/true-Ann/closed = 0. t8 template first
   (MAIN_LABELS picks owed), Sage-on-GHA smoke (t8
   re-export cap900 reproducing kernel_dim=13) before
   production exports t10→t5/t6→t12/t14→t11. j0 banned;
   gate = α₀-unit / c_e Newton polygon, `gate=` mandatory.
3. δ_class≤slack (tightest t9/t12 B=2): Slot V t12 build
   (script absent) → t11/t18→t14→t17 cap300 frozen;
   R4b fold; R6 deferred to δ-exhaustion/pre-R3.
4. φ check fold + axioms scratch + mutations.
5. Assembly fields 6→7→4 (OAI venue first), pronic
   hensel rename + BHV `Q ≠ 0` repair + topo check,
   small-t t3 G2, LTS packaging (B1/B2/C1/C2 theory
   fields are blockers, R3 held, submission pin v4.33.1
   port risk).

## Fold execution (main, same turn as each landing)

Parse artefact `slot.log` RESULT+EXIT (missing RESULT =
failure, run conclusion alone never accepted) → supersede
status headline in place (one live sheet max) → fold
STATUS/plan/OBLIGATIONS/README where superseded →
stale-phrase grep → record gate/cap supersessions in START
headers → launch replacement work before reporting →
commit/push only within Jason's approval scope (R3 spend,
cap raises, ceiling raises are Jason decisions).

Acceptance for any "solved" claim: exact fully-qualified
leaf statement, EXIT:0 log+sha, axioms ⊆ {propext,
Classical.choice, Quot.sound}, LTS token lint, single-file
minimal Mathlib imports within CI budget, zero labelled
debt/GRH/CAS conditions, credits whole, docs same turn.
Literature citation ≠ discharge.

## Friction footer

- Status-lane prep:gate failure: multiple status sheets
  stacked while `STATUS.md`/`status_2217.md` headlines
  lagged landed artefacts. Rule: fold is part of the slot —
  every dispatch ships its fold card, landing folds
  same-turn supersede-in-place, sheet expires after one
  swarm unapplied; measure next swarm by artefact kind
  (gate logs vs prep sheets), target ≥1 gate log, 0 new
  prep sheets in expired lanes.
- Venue change (local balloon → GHA parallel) invalidated
  queue discipline mid-plan and burned slots (concurrency
  cancellation, SIGTERM, missing-flag refusal, artifact
  glob gap). Rule: every brief names check venue per file
  with import-closure evidence, artefact-copy globs
  grep-verified against acceptance bundle pre-dispatch,
  acceptance lines must live in uploaded artefact files.
- GP exits 0 on syntax error: RESULT-required acceptance
  everywhere; per-row GP assignments + definitions-load
  toy RESULT before dispatch.
- Bare "H1" collides (R1.H1 Yuan / R1.H2.R1.H1 Branch A /
  R3.H1 tail): fully-qualified leaf names in every brief
  and claim, bare names returned unstaffed.
- Labels travel whole with every number (GRH, cond1/cond2,
  s/kerDim/kerDimUpper, isoUsed, slack, Stage-1 vs
  true-Ann); s=0 Slot V never quoted as δ progress.
