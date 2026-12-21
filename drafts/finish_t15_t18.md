# Finish t15–t18 (cond2 lane)

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/submitted without Jason
approval. Queue only — authorises no run. Main owns serial slot
(one heavy CAS, Lean main-only). Source of truth:
`drafts/cond2_queue_t15_t18.md` (swarm68); this sheet is the
finish checklist, not a second queue — on conflict, that file
and latest RESULT lines win.

## State (measured, all GRH-conditional, Stage-1 not true-Ann)

| curve | cond1 / s / isoUsed / kerDimUpper | honest slack | cond2 |
|---|---|---|---|
| t15 | 1 / 5 / 0 / 5 | 7 | diag N=3460 EXIT:4, Lmax≥4024 censored, no claim |
| t16 | 1 / 3 / **2** / 5 | 8 | none; iso-gated |
| t17 | 1 / 5 / **2** / 7 | 7 | none; iso-gated |
| t18 | 1 / 11 / 0 / 11 | 4 | none; ungated, 2046 exclusions |

δ_unit^hi=0 all four; δ_class unbounded all four (σ needs
δ_class=0, rank needs ≤slack). EXIT:4 = precision exhaustion,
never cond2 failure. Cross-curve N anchoring dead (t15
falsified); stale Ns banned (t16 7670, t17 8170, t18 8660,
prod forecasts, veto ceilings, 1.3× values).

## Finish order (serial, caps frozen 1800s, raises = Jason pre-launch)

1. **t15 fork — Jason decision, nothing authorised yet.**
   Default B+C: worst-reps (16,32) subset diag N=6200/6210
   cap1800, export discarded, claims nothing; + C1 v₂-dedup
   audit (desk). Then prod priced own-Lmax only:
   Np=ceil10(68+Lmax+15), second cap decision (1800 vs
   2700–3600) with Lmax in hand; N ceiling/abandon decided
   before diag returns. EXIT:4/124 = censored bound,
   stop-and-report, no auto N/cap raise.
2. **t18 leapfrogs t16/t17**: subset diag reps 16,32,
   N 6500–7500 band re-fixed from t15 outcome, export
   discarded; prod Np=ceil10(80+Lmax_own+15). If t15 parked
   (option D), t18 heads lane immediately.
3. **t16 iso discharge** (Route A exact square cert ≤120
   tests toy-first, or Route C B2a accepted in writing);
   re-export, cond1 re-earned isoUsed=0. No halving at any N
   before discharge; partial discharge keeps gate closed.
   Then subset diag → prod Np=ceil10(72+Lmax_own+15).
4. **t17 iso discharge** as t16 (≤63 tests), then diag →
   prod Np=ceil10(76+Lmax_own+15). t16 before t17.

Toy/calib pre-rungs cap600 each where owed, calib only if
toy EXIT:0. `--gp-timeout 600` on diags.

## Acceptance (pre-registered, every prod)

`RESULT cond2=1 tag=q_computed stable=1 calib=1` + EXIT:0 +
Q-verifier ok=1 same slot; Lmax_prod ≤ Lmax_diag+15;
min_abs_prec ≥ T every node; Y/depth/vec/stable match diag.
Queue sheet pins driver/helper/verifier/Selmer-JSON sha256
(drift = stop+reprice), GRH/s/isoUsed/kerDimUpper/
Stage1-not-trueAnn labels, reqFree, main-held foreground,
stop at first nonzero EXIT, fresh dated logs, never
overwrite. No ladder, no widened tolerance, no in-slot
extension, no auto-rerun.

## What PASS does not finish

Per curve still owed after cond2: δ_class ≤ slack / =0 for σ
(R2 contingency + R4 Jason certify + R6 labelled fallback;
R1/R5/immunity dead), Coleman true-Ann assembly (P₀
α₀-unit/c_e gate, never j0; promotions=0), Lean bridge
wiring, LTS theory fields. Route-C t16/t17 keep
isoUsed=2/kerDimUpper in every claim forever.

## Friction footer

- Slowed by: state scattered across status_2217 superseded
  titles + cond2_queue_t15_t18 + decision briefs; had to
  grep-verify no newer RESULT before writing.
- Guessed: nothing new — Ns/bands inherited judgement from
  queue sheet, own-Lmax may land far lower (cheap error).
- Rule: finish sheets cite the one live queue file and date
  of last RESULT check in header; fold-ins update that queue
  same turn, never spawn parallel queues.
