# later_t18 — t18 cond2 diag: dated STOP / execute trigger, no new design

Date: 2026-12-21. Scope: ONLY this file. No Lean/git/heavy CAS run by
author; nothing committed/pushed/submitted. Leaf: R1.H2.R1.H1 (Branch A,
y≡0 mod 6) first, per Jason one-reduction-at-a-time order. H2 OPEN,
~81% unconditional / ~55% LTS-submittable (judgement, unchanged),
nothing solved, nothing uploadable to Left to Solve.

## State, quoted whole

t18: GRH-conditional (certify unattempted, certify-cliff precedent),
Stage-1 halving, not true-Ann; rank37, kerDim=11, threshold15,
slack B=4, kerDimUpper=11, cond1=1, isoUsed=0, s=11, e=35, T=80;
δ_unit=0, δ_class unbounded (debt δ_class≤4); no spectral fallback
(t=18 has no height bound at any constant). Cond2 not landed for t18;
remaining cond2 t15/t16/t17/t18, t9 blocked by cond1=0 defect
(paircheck PASS, enlarged-Γ owed).

Gate artefact already landed: t15 B GHA run 50850926820, toy/calib
PASS, tree EXIT:4 precision exhaustion at the N=6200 ceiling
(rep32 depth2, loss_from_N=6306 censored), export DISCARD, no cond2
claim, no rerun/higher N authorised, C1 moot. That censored outcome
kills the skeleton's Lmax-shift arming rule and all cross-curve
anchoring from t15; do not resurrect either.

Pre-state re-verified at head 5d136d3: `drafts/impl_t18_wrapper.py`
present and disarmed (DIAG_N=None, band 6500–7500, fails closed),
`drafts/t18_b_gha_wrapper.py` absent, no t18 diag slot.log exists.

## Later: the only two exits

This sheet is not new design. It is the execute-or-STOP trigger the
prior cards demanded, and staffing it breaches the expiry in
`after_t18.md` — logged in the friction footer, not excused.

Exit A — arm and dispatch (main-held):

1. Main pick **DIAG_N=7500** (top of the pre-registered 6500–7500
   band), recorded in the wrapper header as judgement, not pricing,
   inside existing defaults so no fresh Jason decision is needed.
   Above-band N is a Jason decision; stale 8660 banned.
2. Arm `drafts/t18_b_gha_wrapper.py` by porting the t15 B wrapper
   chain (`drafts/t15_b_gha_wrapper.py`): toy cap600 → calib (y0=16)
   cap600 → subset tree reps 16,32 at N=7500 cap1800, gp-timeout 600,
   export DISCARD, no verifier, no cond2/constancy claim. Caps frozen;
   dispatch `timeout_minutes=60` is job headroom only, never an
   inner-cap extension. Labels ride every number: GRH-conditional,
   cond1=1, s=11, isoUsed=0, slack4, Stage-1, not true-Ann.
3. Push within Jason's approval scope, then GHA dispatch
   (kind=python, target=drafts/t18_b_gha_wrapper.py), parallel-safe
   per-target concurrency. Acceptance parsed from artefact
   `slot.log`, never run conclusion: EXIT + RESULT required,
   missing RESULT = failure (driver green ≠ pass).

Exit B — dated STOP: record in STATUS that t18 diag is deferred
behind t16 iso / t17 leapfrog, with the re-entry artefact named
(armed wrapper at an in-band DIAG_N, or a Jason ceiling decision).
No third option; no further t18 prep sheet staffed until a gate log
or that STOP exists.

## Pre-registered readings (unchanged)

- EXIT:0 — prices prod Np only (Np from measured Lmax); subset labels
  quarantined, no cond2 claim, prod launch still needs its own
  card/decision. δ_class/Coleman true-Ann/Lean/LTS still owed.
- EXIT:4 — censored at band top; stop-and-report, jointly pricing
  the t15+t18 structural-loss decision for Jason (structural loss
  work vs raise ceiling vs defer). No rerun, no in-slot N/cap raise.
- EXIT:124 — inner-timeout wall, censored; same routing, caps frozen.
- Toy/calib failure or Y16≠Y32 — stop-and-report verbatim, no tree
  claim, one fix per slot.

## Do-not list

No cap/N extension without Jason; no verifier on DISCARD export; no
subset-diag number quoted as cond2; no bare "H1" (fully-qualified
leaf names only); no LTS upload until a leaf is actually proved
(checked EXIT:0, standard axioms only, LTS lint clean); R3 held;
caps frozen, labels whole.

## Friction footer

Trouble: t18 lane has stacked prep sheets (build/impl/now/next/then/
after/later) with zero gate logs; the arming rule depended on a t15
artefact that landed censored, and every expiry clause since has been
breached by staffing the next sheet — including this one. Expiry
written but unenforced is not a rule, and renaming the sheet does not
reset the count.
Rule: every diag card pre-registers its censored-outcome branch (what
arms next, at what in-band constant, or dated STOP) before dispatch;
a lane whose gate artefact has landed gets one execute-or-STOP
trigger, then is returned unstaffed until a gate log or dated STOP
exists, and a further prep assignment in that lane is returned
unstaffed rather than written. Expected effect: prep:gate ratio
falls, freed slots move to leapfrog lanes (t16 iso, t17) same swarm.
Measure next swarm by artefact kind: ≥1 gate log (armed wrapper +
diag slot.log) or one dated STOP, 0 new t18 prep sheets;
keep/revise/prune on that count.
