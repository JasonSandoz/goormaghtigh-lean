# swarm116 STATUS fold draft (main folds; STATUS.md NOT edited here)

Scope: crack97 cells 28, 32–35; crack100/101; t17 diag + Route B
cap400 decision owed; phi t10 0/11. All RESULT/EXIT below are from
the swarm116 sheets cited; no git/Lean/GHA run in this lane.
Headline unchanged by this fold: H2 OPEN, ~84% unconditional /
~58% LTS (judgement, STATUS 12:15 PST stands — nothing here closes
a leaf, pays delta, or moves either %; closes=0, delta_paid=0,
grh=1 on every line below).

## Proposed STATUS headline insertion

Swarm116 landed, ceilings whole: (a) C19 crack97 deg16 w7
|3|-present cells 28=(2,2) and 32–35=(3,-1),(3,1),(3,2),(3,3)
each exhausted, RESULT hits=0 raising_hits=0
kill_subcell<N>_as_producer=1, EXIT:0 (116.0/195.5/169.1/191.0/
179.4s; tested 33,793,760 + 4×38,918,880 = 189,469,280), t19 span
5/6→5/6 throughout, delta_paid=0 closes=0 grh=1
(`drafts/swarm116_crack97_cell{28,32,33,34,35}.md`). With the
swarm116 coverage audit (cells 0–6 banked under crack81 label,
23 further cells quotable under crack97 in 0–31), this scope
leaves cell7 as the only unaccounted cell of the 36-cell
1,319,077,760 partition — main to confirm/fold any cell7 sheet
separately before quoting 35/36 or 36/36. (b) C19 deg14 w7
|3|-present cell CLOSED as producer: crack100 c0=+1/half0 and
crack101 c0=+1/half1 each RESULT tested=36,516,480 hits=0
raising_hits=0 kill_subcell_c0_plus1_half{0,1}_as_producer=1,
EXIT:0 (185.8s / 145.1s); prior_done=379,222,272 + 2×36,516,480
= 452,255,232 = full cell, no deferred subcell remains in deg14,
span still 5/6→5/6, c5+c6 gap still missing, delta_paid=0
closes=0 grh=1 (`drafts/swarm116_crack100.md`,
`drafts/swarm116_crack101.md`; each sheet's deferred_count names
the other half, now executed — quote the pair, not either alone).
(c) t17 diag run 50900521298 (correct ref @850d710, kind=python
target=drafts/t17_v4_dispatch.py --run-diag-slot) quotable as
diagnostic, NOT iso discharge: RESULT verdict=
genuine_routeA_closed kerDim=5 kerDimUpper=7 isoUsed=2
exactCertAccepted=0 exactTests=70 control=7/7 GRH=1 closes=0,
final EXIT:0; quote kerDimUpper=7 never bare kerDim=5, span gap
unchanged, certify 0/0 owed (`drafts/swarm116_t17_gha_audit.md`).
Route B precondition thereby met; next is one GHA Route B slot
m5 then m6, but exact cap 120→400 is a cap raise = Jason decision
owed, dispatch_by_author=0, all other caps frozen
(toy120/exporter900/verifier300/inner1500/timeout60), kill on
routeb_exhausted_lt2 only (`drafts/swarm116_t17_routeB_prep.md`
RESULT … jason_owed=cap400_dispatch_only … EXIT:0). Do not
dispatch Route B at 400 without that approval; do not re-run diag
post-Route-B. (d) Phi t10 split still NOT banked: manifest 12/12
OK EXIT:0 but banked_common_rows=0/11, assembly_banked=0
(assembly sha ad4cde04… fix2 unrun), dispatched=0 lean_run=0
closes=0 EXIT:0 (`drafts/swarm116_phi_t10_verify.md`); on repo
evidence dispatch set is 12 targets, assembly-only only if main
first folds external green artefacts for common+row0–row9 at
manifest shas. Never quote "phi split checked"; never re-dispatch
un-split shape.

## What this does / does not buy

- Buys: deg14 C19 producer cell fully exhausted (negative);
  deg16 partition down to (at most, in this scope) cell7; t17
  Route A exact-cert closed as genuine negative, Route B priced
  and gated on one named Jason decision.
- Does not buy: any span raise (C19 5/6, t17 kerDimUpper=7),
  delta payment, certify discharge, phi banking, leaf closure, or
  % movement. Saturation/Coleman/delta_class and iso discharge
  still owed exactly as before.

## Jason decision owed (single, unbundled)

Approve one t17 Route B GHA slot at exact cap400 (120→400, all
other caps frozen, kill routeb_exhausted_lt2 only) — yes/no.
Nothing else in this fold needs Jason.

Friction footer: STATUS head (12:15) predates swarm115/116 crack
cells, so coverage had to be re-derived from
swarm116_crack97_coverage.md rather than STATUS; crack100/101
sheets each name the other half as deferred, inviting a stale
"1 subcell deferred" quote if folded singly — rule: fold
complementary-half pairs together with the summed cell total.
Cell7 sheet exists on disk but was outside this lane's assigned
scope, hence the explicit confirm-before-quoting flag above
rather than a silent 36/36 claim. No git/Lean/GHA; STATUS.md
unedited; this note only.
