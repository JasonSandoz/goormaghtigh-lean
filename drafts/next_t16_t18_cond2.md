# Next: t16–t18 cond2 (R1.H2.R1.H1, Branch A)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author. H2 OPEN; no curve/revision solved by cond2 alone.
Sequencing: Jason one-reduction-at-a-time, R1.H2.R1 leaf H1
(Branch A y≡0 mod 6) first; defaults go
(1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3), t15 N ceiling 6200,
caps frozen. Heavy slots run on GitHub Actions `heavy-slot.yml`
(parallel per kind+target, runner 15 GiB); local balloon/B+D gate
no longer blocks dispatch, but caps/acceptance/labels unchanged.
Sources: `drafts/r1h1_t15_t18_close.md`,
`drafts/iso_routeA_t16t17_plan.md`, v3 RESULT logs below.
On conflict latest RESULT wins. This sheet authorises no run
beyond Jason's defaults; main dispatches.

## Measured state (all GRH-conditional, Stage-1, not true-Ann)

| curve | v3 RESULT (grep-verified) | cond2 |
|---|---|---|
| t16 | rank53 kerDim3 thr13 kerDimUpper5, sigma33/33, cond1=1, isoUsed=2, clgp trivial, certifyMode=0 | none; iso-gated |
| t17 | rank26 kerDim5 thr14 kerDimUpper7, sigma35/35, cond1=1, isoUsed=2, clgp trivial, certifyMode=0 | none; iso-gated |
| t18 | rank37 kerDim11 thr15 kerDimUpper11, sigma37/37, cond1=1, isoUsed=0, clgp trivial, certifyMode=0 | none; ungated |

Honest slack (kerDimUpper basis): t16 8, t17 7, t18 4.
δ_unit^hi=0 all three; δ_class unbounded all three
(σ needs δ_class=0, rank needs ≤slack). s=kerDim 3/5/11;
t18 has 2^11−2=2046 exclusions, the widest halving tree here.
t17 v3 RESULT now landed (supersedes iso-plan "pending" note);
cond1=1 is measured, not assumed, for all three.
Stale Ns banned (t16 7670, t17 8170, t18 8660 and all
cross-curve-anchored forecasts; t15 falsified that pricing).
EXIT:4 = precision exhaustion, never cond2 failure.
C1 v₂-dedup UNSOUND standalone (circular for mod-4 constancy);
split-tree/per-class-N form needs its own Jason/main decision.

## Order (parallel GHA lanes allowed; caps frozen)

1. **t18 first** (ungated, leapfrogs t16/t17):
   toy/calib cap600 → subset diag reps 16,32, N band
   6500–7500 re-fixed from t15 B outcome, export DISCARD,
   claims nothing → prod priced own-Lmax only,
   Np=ceil10(80+Lmax_own+15), cap decision Jason's with
   Lmax in hand. Diag EXIT:4/124 = censored bound,
   stop-and-report, no auto N/cap raise, no ladder.
   Driver pin: v7 only if regression-clean at dispatch;
   else v6 (t18 update gate 7). `--gp-timeout 600`,
   depth-cap 40.
2. **t16 iso discharge, then halving**: Route A exact
   square cert in A₂=Q₂[y]/(P) (factorpadic + per-component
   idealstar/ideallog), toy-first incl. non-unit-sqrt edge
   case, retest uncertifiedIndependent pool (81+39),
   swap 2 iso witnesses for certified divpoly, verifier
   accepts exact-cert text, re-export cond1 re-earned
   isoUsed=0, kerDimUpper recomputed. Route C (accept
   ALGEBRAIC-B2a in writing) only as explicit Jason/main
   decision; then isoUsed=2/kerDimUpper ride every claim
   forever. No halving before discharge; partial keeps
   gate closed. Then toy/calib cap600 → diag (own-Lmax
   pricing) → prod Np=ceil10(72+Lmax_own+15).
3. **t17 iso discharge, then halving**: as t16, pool
   27+36, ≤63 exact tests; prod Np=ceil10(76+Lmax_own+15).
   t16 before t17 (smaller pool, template first).
4. Parallelism: t18 lane and t16-iso lane are independent
   targets — dispatch both; t17 iso after t16 template
   lands. Same-target slots still serialize (concurrency
   group per kind+target). Download log artifact and fold
   STATUS/plan/OBLIGATIONS same turn as each RESULT.

## Acceptance (pre-registered, every prod)

`RESULT cond2=1 tag=q_computed stable=1 calib=1` + EXIT:0 +
Q-verifier ok=1 same slot; Lmax_prod ≤ Lmax_diag+15;
min_abs_prec ≥ T every node; Y/depth/vec/stable match diag;
N→N+10 stability. Pins: driver/helper/verifier/Selmer-JSON
sha256 (drift = stop+reprice). Labels GRH/s/isoUsed/
kerDimUpper/Stage1-not-trueAnn ride every number. Fresh
dated logs, never overwrite, no widened tolerance, no
in-slot cap/N extension. Missing RESULT = failure even if
EXIT:0 (GP exits 0 on syntax error).

## What PASS does not finish

Per curve after cond2: δ_class ≤ slack / =0 for σ
(R2 Slot V + R4b diag + R6 deferred fallback; Route A/
immunity/R1/R5 dead), Coleman true-Ann (α₀-unit/c_e
Newton gate, never j0; promotions=0), Lean bridge wiring,
LTS theory fields B1/B2/C1/C2. Cond2 PASS closes no curve,
no leaf, no revision by itself; nothing uploads to Left
to Solve until a leaf is proved EXIT:0 standard-axioms.

## Friction footer

- Slowed by: iso-plan sheet predates t17 v3 RESULT —
  stale "pending" state in a live plan. Rule: state tables
  re-grepped from RESULT logs at writing; superseded
  sheets marked in place, one live queue per lane.
- Guessed: nothing new; N bands/formulas inherited,
  own-Lmax pricing only, caps frozen.
- Rule: next artefact per lane is a gate log (t18 toy,
  t16 iso toy), not another sheet; venue+gate+cap named
  in every dispatch brief.
