# Final status — R1.H2.R1.H1 (Branch A first)

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## Headline, quoted whole

H2 OPEN. Judgement estimate ~81% unconditional / ~55% LTS-submittable
(unchanged; judgement, not measurement). One reduction at a time:
R1.H2.R1 leaf H1 = Branch A (y≡0 mod 6) first, then leaf H2 = Branch B
(y≡2 mod 18), then R1.H2.R2, then R1.H2.R3 last (held). Nothing solved,
nothing uploadable to Left to Solve yet; Jason's standing instruction is
that a genuinely solved leaf (checked EXIT:0, standard axioms only, LTS
lint clean, zero labelled debt) gets packaged and uploaded with credits.

Defaults authorised 2026-12-21: `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`;
t15 N ceiling 6200 / cap1800 frozen (Jason delegated: "Your choice").
Venue: local VM balloon 6,443,824 kB (~6.15 GiB) makes local heavy
Lean/CAS effectively impossible; GitHub Actions `heavy-slot` workflow
runs heavy slots in parallel per-target (separate runners, 15 GiB each),
caps via inner timeout, job timeout = headroom only. Local Lean stays
serialized; parallel is GHA-only. Head at last fold: `5d136d3` (H2 branch);
workflow also on default R1.H1 branch (dispatch requirement).

## Landed gate artefacts, with ceilings

- GHA smoke: Lean EXIT:0, peak RSS ~2.03 GB (alone exceeds local
  effective memory) — venue proof only.
- t9 paircheck PASS (GHA 50848701579): `v_all_plus=1 d0_pattern_ok=1
  calls=38`, EXIT:0. Ceiling: cond1=0 at t9 is genuine
  (kerSigmaDim=1, s=4, slack B=2, GRH-conditional); enlarged-Γ repair
  is live but repairs nothing alone. First paircheck dispatch was void
  (GP multi-line literals, EXIT:0/no RESULT = failure).
- t3 probe ran; disc adjudicated: measured field disc d_K=89424 vs
  polynomial disc(g)=1430784, ratio 16=index² (index 4). Not a field
  mismatch; ramified {2,3,23}, clgp=1, fu=2. G2 Selmer owed
  (amb=8, targets=[2,1,1], cap900); threshold 0 fails by design.
- δ Slot V landings: C7 11/7, C13 32/13, C19 33/19, t16 PASS
  rankV=40/kerVdim=16 (GHA 50851319589), t15/t10 Slot V success.
  Ceiling quoted with every one: s=0 identification, pays nothing
  toward δ_class. GRH removal still turns on δ_class≤slack alone
  (δ_unit=0 everywhere; tightest t9/t12 B=2). Route A dead every t,
  immunity R3 dead, R1 literature / all six R5 routes killed;
  R6 deferred to δ-exhaustion / pre-R3.
- t15 B subset diag: toy/calib PASS, tree EXIT:4 at N=6200 ceiling
  (GHA 50850926820) — precision exhaustion, rep32 depth2,
  loss_from_N=6306 censored above ceiling, export DISCARD, labels
  GRH-conditional / cond1=1 / s=kerDim=5 / isoUsed=0 / Stage-1 /
  not true-Ann. No cond2 claim, no rerun/higher N authorised,
  C1 dedup moot. Priced Jason decision: structural loss work vs
  raise ceiling vs defer/leapfrog (t18 DIAG_N=7500 band-top arming
  recommended, inside defaults; stale 8660 banned).
- Assembly kill `h2_y_mod4_eq2_kill.lean`: first GHA check EXIT:1,
  sole error unsolved goals :130 (`Nat.Prime 3` by norm_num, missing
  extension — import/tactic gap, not math failure). One-line fix
  `Nat.prime_three` applied, rerun dispatched (50852376977), in flight
  at last check. Kill is UNCHECKED until rerun slot.log shows EXIT:0;
  no field 6→7→4 wiring on its strength yet.
- Void/refused dispatches recorded, not hidden: t3 probe cancelled by
  old single concurrency group; φ first run SIGTERM inconclusive;
  δ t16 first dispatch refused (missing `--main-agent-held`), then PASS.

## In flight at last check

- φ t10 Lean check (GHA 50847253259): in progress. Per-row split,
  generator --check PASS; prior SIGTERM inconclusive, monolith shape
  OOM-killed locally (do not retry same shape). Ceiling: finite layer
  only, δ_class open (B=5), GRH unmoved. Axioms scratch + mutations
  owed after EXIT:0 fold.
- R4b t9 certify diag cap600 (GHA 50850919084): in progress,
  `T=9 MODE=diag`. Diagnostic only; cert=1 would shrink GRH label for
  t9 only, EXIT:124 = pricing only, no cap escalation, R4d not
  authorised.
- Assembly kill rerun (above).

## Unapplied, gating next work

- Sage-on-GHA workflow patch: unapplied (`grep sage` in workflow = 0
  at last measure). Gates Coleman Stage-1 exports; binding smoke =
  t8 re-export cap900 reproducing kernel_dim=13 /
  alpha0_hol_pass_rows=1, rollback after two toolchain failures.
- OAI workflow patch: unapplied (`grep -ci oai` = 0). Gates assembly
  bridge check on GHA (bridge imports OAI modules; local B+D gate
  possibly never-passable under balloon).
- agents.md Heavy-slot rule: unapplied; contradicting "only one Lean
  check at a time, ever" bullet still live. Edit A scopes serialization
  locally, Edit B inserts Heavy-slot section; scripted count-asserted
  edit or dated refusal.
- Pronic: hensel rename / h2_check extension / BHV `Q ≠ 0` repair all
  unapplied; general-k bridge UNCHECKED; BHV OPEN-PUBLISHED, false as
  quantified. Pronic19 unconditional, 4 surviving splits.
- t9 enlarged-Γ driver: skeleton calibration OK
  (`CALIBRATE_OK aux=64`), installed driver + exact verifier + toy
  gate (α-sign anchor u=y⇒(1,0,0,1)) owed before any search box;
  cap3600 frozen.
- Coleman: Stage-1 exports 4, promotions/true-Ann/closed = 0.
  t8 finite layer EXIT:0, gate=alpha0-unit, MAIN_LABELS blocker
  (2 fixes + 11 main picks). t10/t11/t12/t14 cond2 landed, Stage-1
  absent. j0 banned; `gate=` mandatory; gate = α₀-unit or c_e Newton
  polygon. C13/C19 promotions label-gated behind Branch A leaf.
- Cond2 remaining: t15 (EXIT:4 ceiling, Jason decision), t16/t17
  iso-gated (isoUsed=2), t18 ungated s=11, t9 blocked by cond1 defect.
- δ Slot V scripts t11/t12/t14/t17/t18 absent; t12 build precedes
  dispatch (expected rankV=27/kerVdim=12, cap300 frozen).

## Branch A critical path left

Cond2 t15–t18 + t9 enlarged-Γ → Coleman true-Ann promotions (t8
template first) → δ_class≤slack (tightest B=2) → φ fold/axioms →
assembly fields 10→7→4 → pronic/small-t wiring → LTS packaging
(B1/B2/C1/C2 theory fields are blockers, R3 held last). Then Branch B
leaf, then R2, then R3. Caps frozen everywhere; longer certify caps,
t15 ceiling raise, R6 fallback, R3 spend/submit are Jason decisions —
price options, never silently extend.

## Acceptance discipline (every slot)

Parse artefact `slot.log`, not run conclusion: EXIT + RESULT required
(missing RESULT = failure, GP exits 0 on syntax error), head sha,
peak RSS, tool/version provenance (apt GP ≠ Sage-env 2.17.4), labels
travel whole with every number. Killed run = inconclusive. Fold into
STATUS/status sheet/plan/OBLIGATIONS/README same turn, supersede in
place, stale-phrase grep, replacement work launched before reporting.
Solved-leaf bar: exact statement, EXIT:0 log+sha, axioms ⊆
{propext, Classical.choice, Quot.sound}, LTS token lint, single-file
minimal Mathlib imports, zero labelled debt/GRH/CAS conditions,
credits (Gemini Neon High; spectral also OpenAI math + Tariolle).

## Friction footer

Trouble: prep:gate failure across lanes — many sheets (sage/oai/
agents/t3/pronic/t9/δ/status each ≥7) with zero gate logs, expiry
clauses written then breached by staffing the next sheet; STATUS/
status_2217 headline lagged landings. Rule: a lane gets design →
impl → one execute-or-STOP trigger, then is returned unstaffed until
a gate log or dated STOP lands; fold is part of the slot (same-turn
supersession, one live status sheet); acceptance lines must live in
uploaded artefact files, glob grep-verified pre-dispatch; fully-
qualified leaf names only (R1.H1 vs R1.H2.R1.H1 vs R3.H1). Measure
next swarm by artefact kind: ≥1 gate log per staffed lane, 0 new
prep sheets in expired lanes; keep/revise/prune by that count.
