# final_t18 — t18 cond2 diag: final execute-or-STOP trigger (swarm15 7/10)

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS run by
author; nothing committed/pushed/submitted. Leaf: R1.H2.R1.H1 (Branch A,
y≡0 mod 6) first, per Jason's one-reduction-at-a-time order
(R1.H2.R1.H1 → R1.H2.R1.H2 Branch B → R1.H2.R2 → R1.H2.R3 last).
H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged), nothing solved, nothing uploadable to Left to Solve.

## State, quoted whole

t18: GRH-conditional (certify unattempted, certify-cliff precedent),
Stage-1 halving, not true-Ann; rank37, kerDim=11, threshold15,
slack B=4, kerDimUpper=11, cond1=1, isoUsed=0, s=11, e=35, T=80;
δ_unit=0, δ_class unbounded (debt δ_class≤4); no spectral fallback
(t=18 has no height bound at any constant, F(18)<0). Cond2 not landed
for t18; remaining cond2 t15/t16/t17/t18, t9 blocked by the cond1=0
defect (paircheck PASS, enlarged-Γ owed). Labels travel whole with
every t18 number; no number below drops GRH/Stage-1/not-true-Ann.

Gate artefact already landed: t15 B GHA run 50850926820, toy/calib
PASS, tree EXIT:4 precision exhaustion at the N=6200 ceiling
(rep32 depth2, loss_from_N=6306 censored), export DISCARD, no cond2
claim, no rerun/higher N authorised, C1 moot. That censored outcome
kills the skeleton's Lmax-shift arming rule; cross-curve anchoring
from t15 is dead and must not be resurrected.

Pre-state re-verified at writing: `drafts/impl_t18_wrapper.py`
present and disarmed (`DIAG_N = None`, band 6500–7500, fails closed),
`drafts/t18_b_gha_wrapper.py` absent, no t18 diag slot.log exists.
This is the final trigger sheet in this lane: after it, the lane is
returned unstaffed until a gate log or a dated STOP exists.

## Final: the only next step

Arm and dispatch, or record a dated STOP. No third option, no
further t18 prep sheet — this sheet itself breaches the expiry in
`later_t18.md`/`after_t18.md` and is logged as such below.

1. Main pick **DIAG_N=7500** (top of the pre-registered 6500–7500
   band), recorded in the wrapper header as judgement, not pricing,
   inside existing defaults so no fresh Jason decision is needed.
   Above-band N is a Jason decision; stale 8660 banned.
2. Arm `drafts/t18_b_gha_wrapper.py` by porting the t15 B wrapper
   chain (`drafts/t15_b_gha_wrapper.py`): toy cap600 → calib
   (y0=16) cap600 → subset tree reps 16,32 at N=7500 cap1800,
   gp-timeout 600, export DISCARD, no verifier, no cond2 claim.
   Caps frozen; dispatch `timeout_minutes=60` is job headroom only,
   never an inner-cap extension. Pins re-measured at arming time;
   pin drift = STOP.
3. Push within Jason's approval scope, then GHA heavy-slot dispatch
   (kind=python, target=drafts/t18_b_gha_wrapper.py), parallel-safe
   per-target concurrency (separate runners; local Lean/CAS
   serialisation unchanged, local B+D mem gate does not block GHA).
   Acceptance parsed from artefact `slot.log`, never run conclusion:
   EXIT + RESULT required, missing RESULT = failure (driver/GP
   green ≠ pass, GP can exit 0 on syntax error).

## Pre-registered readings

- EXIT:0 — prices prod Np only (Np from measured Lmax); subset
  labels quarantined, no cond2/constancy claim, prod launch still
  needs its own card/decision. δ_class≤4, Coleman true-Ann,
  Lean wiring and LTS packaging still owed after any PASS.
- EXIT:4 — censored at band top; stop-and-report, jointly pricing
  the t15+t18 structural-loss decision for Jason (structural loss
  work vs raise ceiling vs defer/leapfrog). No rerun, no in-slot
  N/cap raise, no second t18 diag.
- EXIT:124 — inner-timeout wall, censored; same routing, caps frozen.
- Toy/calib failure or Y16≠Y32 — stop-and-report verbatim, no tree
  claim, one fix per slot.

## Do-not list

No cap/N extension without Jason; no verifier on DISCARD export;
no subset-diag number quoted as cond2; no bare "H1" (fully-qualified
leaf names only); no LTS upload until a leaf is actually proved
(checked EXIT:0, standard axioms only, LTS lint clean, credits);
R3 held; certify caps and R6 defer unchanged.

## Friction footer

Trouble: the t18 lane has stacked prep sheets (build/impl/now/next/
then/after/later/final) with zero gate logs; the arming rule depended
on a t15 artefact that landed censored, and expiry clauses in prior
sheets were breached by staffing this one — expiry written but
unenforced is not a rule, and sheet-shaped readiness is the recurring
failure mode of this swarm pattern.
Rule: every diag card pre-registers its censored-outcome branch (what
arms next, at what in-band constant, or dated STOP) before dispatch;
a lane whose gate artefact has landed gets one execute-or-STOP
trigger, then is returned unstaffed until a gate log or dated STOP
exists, and staffing a further prep sheet in that lane is returned
unstaffed rather than written. Trigger/action/expected effect stated
so the rule can be measured, not just quoted.
Measure next swarm by artefact kind: ≥1 gate log (armed wrapper +
diag slot.log), 0 new t18 prep sheets; freed slots move to leapfrog
lanes (t16 iso, t17) same swarm. Keep/revise/prune on that count.
