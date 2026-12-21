# Later status — R1.H2.R1.H1 Branch A first

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS run.

## Headline, quotable whole

H2 OPEN. ~81% unconditional / ~55% LTS-submittable (judgement estimates,
unchanged). Order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) → R1.H2.R1.H2
(Branch B) → R1.H2.R2 → R1.H2.R3 (held, last LTS slot). Nothing solved,
nothing uploadable to Left to Solve yet; upload only on a genuinely proved
leaf (checked EXIT:0, standard axioms only, LTS lint clean, credits).
Defaults authorised 2026-12-21: R4b, R6 defer, t15 B+C (N=6200 ceiling,
cap1800 frozen), mem gate B+D, hold R3. Heavy venue: GitHub Actions
heavy-slot, parallel per-target; local VM balloon ~6.15 GiB makes local
heavy Lean/CAS gate possibly never-passable.

## Landed gate artefacts, with ceilings

- GHA smoke EXIT:0, peak RSS ~2.03 GB (venue proof only).
- t9 paircheck PASS `v_all_plus=1 d0_pattern_ok=1 calls=38` — cond1=0 is
  genuine (kerSigmaDim=1, s=4, slack B=2, GRH-conditional); enlarged-Γ
  repair live, D1 alone closes nothing.
- t3 probe: disc adjudicated d_K=89424 vs disc(g)=1430784 (ratio 16 =
  index²); clgp=1, fu=2. G2 Selmer owed.
- δ Slot V landings C7/C13/C19/t16 (rankV=40, kerVdim=16, s=0)/t15/t10 —
  identification only, pays nothing toward δ_class. δ_unit=0 everywhere;
  GRH removal turns on δ_class≤slack alone, tightest t9/t12 B=2. Route A
  and immunity dead; R2/R4b live, R6 deferred.
- t15 B diag EXIT:4 at N=6200 ceiling (precision exhaustion, loss 6306
  censored, toy/calib PASS, export DISCARD, GRH-conditional, s=5,
  isoUsed=0, no cond2 claim). No rerun/higher N authorised; C1 moot;
  structural-loss vs raise-ceiling vs defer/leapfrog t18 is a Jason
  decision, default defer-then-structural.
- Assembly kill EXIT:1 unsolved goals :130 (missing norm_num prime
  extension); `Nat.prime_three` fix applied, rerun dispatched — kill
  UNCHECKED until slot.log EXIT:0 lands.
- Void dispatches recorded (concurrency cancellation, GP syntax-error
  green with no RESULT, missing `--main-agent-held` refusal): missing
  RESULT = failure, killed run = inconclusive.

## In flight / unapplied at writing

- φ t10 Lean check and R4b t9 certify diag (cap600) in flight on GHA;
  fold slot.log RESULT+EXIT same turn on landing. φ SIGTERM again →
  generator shape fix, never hand-edit, never retry monolith locally.
- Sage-on-GHA and OAI workflow patches unapplied (grep sage=0, oai=0 in
  heavy-slot.yml at writing), gating Coleman Stage-1 exports and
  assembly bridge checks respectively. Coleman: Stage-1 exports 4,
  promotions/true-Ann/closed 0, t8 MAIN_LABELS blocker.
- agents.md Heavy-slot rule unapplied; contradicting "only one Lean
  check at a time, ever" bullet still live — amend same edit as insert.

## Branch A critical path left

Cond2 t15–t18 (t15 decision, t18 leapfrog, t16/t17 iso) + t9 enlarged-Γ;
Coleman true-Ann promotions (t8 template first); δ_class≤slack;
φ fold + axioms; assembly fields 6→7→4; pronic hensel/BHV repair;
small-t t3 G2; LTS packaging (B1/B2/C1/C2 theory fields, R3 held).
Caps frozen; no silent cap/N/gate changes; labels travel whole.

## Fold execution order

Parse artefact slot.log (RESULT+EXIT+RSS+head sha) → supersede live
status headline in place → fold STATUS/plan/OBLIGATIONS/README where
superseded → stale-phrase grep → launch replacement work before
reporting → commit/push only within Jason's approval scope. One live
status sheet max; this sheet expires after one swarm.

## Friction footer

Trouble: status-lane prep:gate failure — repeated status sheets while
STATUS.md/status_2217 headline lags landed gate artefacts; sheets
themselves log expiry breaches. Rule: fold is part of the slot —
landing artefact and same-turn supersession are one unit; a status
sheet unapplied after one swarm is returned unstaffed, next artefact
must be a gate log or the applied fold. Measure next swarm by
artefact kind (≥1 gate log, 0 new status prep sheets). Also: fully-
qualified leaf names only (R1.H1 ≠ R1.H2.R1.H1 ≠ R3.H1); acceptance
parses slot.log, not run conclusion; venue + artefact-glob named in
every dispatch card.
