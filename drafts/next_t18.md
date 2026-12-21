# next_t18 — arm wrapper at DIAG_N=7500, dispatch diag (swarm11 7/10)

Scope: this file only. No Lean/git/heavy CAS run by author.

## State, quoted whole

Leaf R1.H2.R1.H1 (Branch A) first; H2 open, ~81% unconditional /
~55% LTS-submittable (judgement, unchanged). t18: GRH-conditional,
Stage-1 not true-Ann, rank37, kerDim=11, threshold15, slack4,
kerDimUpper=11, cond1=1, isoUsed=0, s=11, e=35, T=80, δ_class
unbounded, no spectral fallback. Nothing solved or LTS-uploadable.

t15 B gate artefact landed: GHA run 50850926820, toy/calib PASS,
tree EXIT:4 precision exhaustion at the N=6200 ceiling, loss 6306
censored above the ceiling, export DISCARD, no cond2 claim, no
rerun/higher N authorised, C1 moot. That censored outcome is the
input to this lane: the skeleton's Lmax-shift arming rule
(`drafts/impl_t18_wrapper.py`, DIAG_N=None, disarmed, chain
unported) has no Lmax to shift from, and cross-curve anchoring
from t15 is dead.

## Next artefact (main, same turn)

1. Arm `drafts/t18_b_gha_wrapper.py` (absent at writing) by
   porting the t15 wrapper chain (`drafts/t15_b_gha_wrapper.py`:
   toy cap600 → calib cap600 → tree reps 16,32 cap1800,
   gp-timeout 600, export DISCARD, no verifier, no cond2 claim)
   with t18 constants and pins re-measured at arming time
   (Selmer JSON, driver, skeleton sha256 recorded in header;
   drift = STOP, never re-derive silently).
2. **DIAG_N=7500** — top of the pre-registered 6500–7500 band.
   Basis recorded in the wrapper header: judgement, not pricing;
   t15's censored loss gives no measurement to price from, and
   anything inside the band is inside existing defaults, so no
   fresh Jason decision is needed. Below 7500 needs a stated
   reason; above 7500 is a band shift = Jason decision. Stale
   N=8660 banned. Skeleton already fails closed outside the band.
3. Push within Jason's approval scope, then dispatch on GHA
   heavy-slot: kind=python, target=drafts/t18_b_gha_wrapper.py,
   timeout_minutes=60 (install headroom only; inner caps frozen
   600/600/1800), parallel-safe per-target concurrency.

## Acceptance, pre-registered (parse slot.log, not run conclusion)

- EXIT:0 + RESULT + DISCARD export in artefact: prices prod
  Np only (Np from measured Lmax); no cond2 claim from the diag,
  subset labels quarantined, verifier runs on prod only.
- EXIT:4: censored at 7500 — live outcome given t15. Stop and
  report; t15+t18 jointly price the structural-loss vs
  raise-ceiling decision for Jason. No rerun, no N raise, no
  tolerance widening in-slot.
- EXIT:124 / toy or calib failure / Y16≠Y32: censored or
  pre-tree failure; stop-and-report verbatim, no cap extension.
- Missing RESULT = failure even if the run is green.

After any PASS, still owed before t18 closes: prod cond2 run at
priced Np + verifier, δ_class≤4, Coleman true-Ann, Lean row,
LTS packaging. Diag PASS alone closes nothing.

## Do not

- No N/cap raise, no stale 8660, no subset-diag cond2 claim, no
  verifier on the DISCARD export, no bare "H1" (fully-qualified
  leaf names), no LTS upload from this lane.
- No further t18 prep sheet: this lane's next artefact is the
  armed wrapper + diag slot.log, or a dated STOP.

## Friction footer

Friction: diag cards pre-registered the success pricing branch
but the arming rule assumed an uncensored predecessor; t15 B
returned EXIT:4 censored, leaving DIAG_N unpriceable and the
lane sheet-stacked. Rule: every diag card pre-registers the
censored-outcome branch (band-top judgement pick + joint
structural decision on second censoring) at card-writing time,
so a censored predecessor arms the next diag same turn instead
of spawning another sheet. Measure next swarm by artefact kind:
≥1 gate log (t18 diag), 0 new t18 prep sheets.
