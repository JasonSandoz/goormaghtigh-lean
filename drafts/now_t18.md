# Now: t18 cond2 subset-diag — arm and dispatch (R1.H2.R1.H1, Branch A)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/dispatched by this agent.
Sequence: Jason 2026-12-21 one reduction at a time, first =
R1.H2.R1.H1 (Branch A); defaults go (1:R4b 2:defer 3:B+C
4:B+D 5:hold-R3). t15 B has now returned, so the t18 leapfrog
trigger in `drafts/go_t15.md` / `drafts/build_t18_diag_card.md`
is live. This sheet supersedes those two as the t18 dispatch
trigger; their state/acceptance text stands where not updated
below.

## State quotable whole (GRH-conditional, Stage-1 not true-Ann)

t18 v3 (`drafts/pari_20261220_t18_selmer_v3.log` EXIT:0,
verifier `drafts/t18_v3_verify.log` VERIFY_EXIT:0): rank=37,
kerDim=11, threshold=15, slack=4, kerDimUpper=11, cond1=1,
isoUsed=0, depUsed=0, clgp trivial,
certifyMode=0/certifyResult=0 (GRH-conditional, certify
unattempted), s=11, e=35, T=80, 2046 cond2 exclusions, no
cond2 claim exists. δ_unit^hi=0; δ_class unbounded (rank needs
≤4, σ needs =0). No spectral height fallback at t18 (F(18)<0):
cond2 is critical-path, not optional. H2 open; nothing solved
or uploadable from this lane.

Pins re-measured at writing (drift at arming = STOP):
- `drafts/t18_selmer_fast_v3.json`
  sha256 `4ae025ab3243c7e11f51ff1558e214041cb7b72a3ac57c5e2ef02b3ae0c40850`
- `drafts/stoll_halving_v7.py`
  sha256 `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`
- `drafts/impl_t18_wrapper.py` (disarmed skeleton, DIAG_N=None,
  chain not yet ported)
  sha256 `9fd69663fcb0455559f7aee3cba488ce1767c0212ee5561b142d1672a53c5802`
- `drafts/t18_b_gha_wrapper.py`: absent (measured) — arming
  creates it; dispatching the skeleton burns a slot on rc=2.

## What t15 B changed (the arming input)

t15 B GHA run 50850926820: toy PASS, calib PASS, tree EXIT:4
precision exhaustion at rep32 depth2, loss_from_N=6306
censored above the N=6200 ceiling, export DISCARD, no cond2
claim, no rerun/higher N authorised for t15, C1 moot
(`drafts/fold_t15b_exit4.md`, `drafts/go_t15.md`).

Consequence for t18 N: the skeleton arming rule ("shift up by
any Lmax excess over 5829") has no Lmax to consume — 6306 is a
censored loss bound at t15 (e=29, T=68, s=5), not a measured
Lmax, and cross-curve anchoring is dead. t18 is strictly
harder on every axis (e=35, T=80, s=11, 2046 exclusions vs
t15's 30). Any N inside the pre-registered 6500–7500 band is
therefore a judgement pick, not a priced one, and must be
recorded as such in the wrapper header before dispatch.

Recommended pick for main: **DIAG_N=7500, top of the authorised
band**, basis recorded verbatim as: t15 censored loss 6306 at
N=6200 ceiling; t18 larger e/T/s; band top is the only pick
that does not pretend to a pricing formula. This stays inside
the band Jason's defaults already cover — it is not a ceiling
raise and needs no fresh Jason decision. Picking below 7500
needs a stated reason; picking above 7500 is a band shift and
needs a Jason decision on record (skeleton preflight enforces
the band, rc=2 outside it). Stale N=8660 banned.

## Arm (main only, same commit as dispatch)

1. Port the toy/calib/tree chain verbatim from
   `drafts/t15_b_gha_wrapper.py` into a new
   `drafts/t18_b_gha_wrapper.py`, t18 constants only: reps
   16,32 (v₂=4,5 worst classes; full Branch A reps
   4,8,12,16,20,24,28,32; C1 dedup not invoked — UNSOUND
   standalone), DIAG_N=7500 with the basis above in the header,
   caps toy600/calib600/tree1800 frozen, `--gp-timeout 600`,
   export DISCARD to
   `slot-out/stoll_q_t18_subsetdiag16_32_v7_export_DISCARD.json`,
   no Q-verifier, no cond2/constancy claim, no arguments
   accepted, GHA-only gp-symlink fail-closed discipline and
   pin asserts carried over unchanged.
2. Re-verify the three pins above at arming; drift = STOP,
   do not re-pin silently.
3. Commit + push within Jason's approval scope (he authorised
   committing everything and continuing the queue 2026-12-21;
   wrapper push was the flagged step — bundle and report hash).

## Dispatch (main only)

GitHub Actions `heavy-slot.yml`, kind=python,
target=`drafts/t18_b_gha_wrapper.py`, timeout_minutes=60
(job headroom only, never an inner-cap extension). Parallel
per-target concurrency: may run alongside φ/R4b/other targets,
never a second t18 diag. Local B+D mem gate does not block GHA
dispatch; caps/acceptance/labels unchanged. Chain: toy cap600
→ calib cap600 (only if toy EXIT:0) → subset tree reps 16,32
cap1800.

## Acceptance (pre-registered, parse slot.log not run conclusion)

Bundle same slot: slot.log with RESULT + EXIT + elapsed +
peak RSS + head sha, DISCARD export in artifact, labels whole
(GRH-conditional, cond1=1, s=11, isoUsed=0, kerDimUpper=11,
slack=4, Stage-1-not-trueAnn) on every number quoted. Missing
RESULT = failure even on a green run.
- EXIT:0: proves only measured subset Lmax and Y16/Y32
  agreement; prices prod Np=ceil10(80+Lmax_own+15). Prod cap
  (1800 vs longer) is a Jason decision with Lmax in hand.
  Not cond2, not constancy, closes no curve/revision/leaf.
- EXIT:4: precision exhaustion, censored Lmax bound only,
  never a cond2 failure. Stop-and-report; no rerun at higher
  N and no band shift without a fresh Jason decision. Given
  the t15 censored loss, EXIT:4 at 7500 is a live outcome and
  would price the structural-loss vs raise-ceiling decision
  jointly for t15+t18 — record it that way, do not spend a
  second diag.
- EXIT:124: inner-timeout wall, censored. Stop-and-report,
  caps frozen.
- Toy/calib failure, pin drift, or Y16≠Y32: stop, no tree /
  no prod pricing, report verbatim.

## After diag

Prod (full reps, own-Lmax Np) → Q-verifier ok=1 same slot →
δ_class ≤4/=0 (R2/R4b, R6 deferred) → Coleman true-Ann
(α₀-unit/c_e gate, never j0) → Lean bridge wiring → LTS
fields. Cond2 PASS alone closes nothing; t16 iso and t17
lanes proceed in parallel regardless of t18 outcome; t15 stays
deferred pending Jason's structural/ceiling decision.

## Friction footer

- Slowed by: t18 N was defined as a function of a t15 artefact
  that returned censored (EXIT:4, loss 6306 > ceiling), so the
  pricing rule had no input; ≥5 t18 prep sheets preceded any
  gate log, and the wrapper still ships as a disarmed skeleton
  with the chain unported.
- Guessed: DIAG_N=7500 is band-top judgement, not measurement;
  reps 16,32 worst-class transfer from t15 shape is unmeasured
  at t18; depth/|Y| unknown until run.
- Rule: when a diag N depends on a prior diag, pre-register
  the censored-outcome branch (band-top pick + basis recorded
  in wrapper header) in the same card, so a censored return
  arms the next lane same-turn instead of spawning a sheet;
  next artefact for t18 must be the armed wrapper + diag
  slot.log, not another sheet. Measure next swarm by artefact
  kind: ≥1 gate log in this lane, 0 new t18 prep sheets.
