# R1.H1-first 5/10 — t15–t18 close

Date: 2026-12-21. Scope: this file only. No Lean/git/heavy CAS
run by author; nothing committed/pushed/submitted by this agent.
Jason 2026-12-21: solve one revision/reduction at a time, start
with the first, keep going until all solved; defaults go
(1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3), t15 N ceiling 6200 set by
main on Jason's "Your choice", cap1800 frozen. Heavy slots now
run on GitHub Actions `heavy-slot.yml` (runner 15 GiB, serialized
concurrency group) — local B+D mem gate no longer blocks dispatch,
but caps, acceptance bundles and labels are unchanged. Source of
truth: `drafts/finish_t15_t18.md` + `drafts/cond2_queue_t15_t18.md`;
on conflict latest RESULT lines win. This sheet authorises no run
beyond Jason's defaults; main owns the serial slot.

## State (measured, all GRH-conditional, Stage-1 not true-Ann)

| curve | cond1 / s / isoUsed / kerDimUpper | honest slack | cond2 |
|---|---|---|---|
| t15 | 1 / 5 / 0 / 5 | 7 | diag N=3460 EXIT:4, Lmax≥4024 censored, no claim |
| t16 | 1 / 3 / **2** / 5 | 8 | none; iso-gated |
| t17 | 1 / 5 / **2** / 7 | 7 | none; iso-gated |
| t18 | 1 / 11 / 0 / 11 | 4 | none; ungated, 2046 exclusions |

δ_unit^hi=0 all four; δ_class unbounded all four (σ needs
δ_class=0, rank needs ≤slack). EXIT:4 = precision exhaustion,
never cond2 failure. Cross-curve N anchoring dead (t15 falsified);
stale Ns banned (t16 7670, t17 8170, t18 8660, prod forecasts,
veto ceilings, 1.3× values).

C1 verdict (2026-12-21 audit): v₂-dedup UNSOUND as standalone
proof-carrying dedup (circular for mod-4 constancy; loss identity
falsified t11 623/627, t12 spread 18, t14 +2); SOUND-WITH-VERIFY
only split-tree/per-class-N, needing its own Jason/main decision
after B returns. B unaffected: reps 16,32 are singleton classes.

## Close order (serial GHA slots, caps frozen, raises = Jason pre-launch)

1. **t15 B diag** (authorised): worst-reps (16,32) subset
   N=6200/6210 cap1800, export discarded, claims nothing.
   EXIT:4/124 = censored bound, stop-and-report, no auto
   N/cap raise, no rerun at higher N. Then prod priced
   own-Lmax only Np=ceil10(68+Lmax+15); prod cap decision
   (1800 vs 2700–3600) is Jason's with Lmax in hand.
2. **t18 leapfrogs t16/t17**: subset diag reps 16,32, N band
   6500–7500 re-fixed from t15 outcome, export discarded;
   prod Np=ceil10(80+Lmax_own+15). If t15 parked, t18 heads lane.
3. **t16 iso discharge** (Route A exact square cert ≤120 tests
   toy-first, or Route C B2a accepted in writing); re-export,
   cond1 re-earned isoUsed=0. No halving before discharge;
   partial keeps gate closed. Then diag → prod
   Np=ceil10(72+Lmax_own+15).
4. **t17 iso discharge** as t16 (≤63 tests), diag → prod
   Np=ceil10(76+Lmax_own+15). t16 before t17.

Toy/calib pre-rungs cap600 where owed, calib only if toy EXIT:0.
`--gp-timeout 600` on diags. GHA dispatch one at a time
(concurrency group cancels queued duplicates — dispatch serially,
wait for completion, download log artifact same slot).

## Acceptance (pre-registered, every prod)

`RESULT cond2=1 tag=q_computed stable=1 calib=1` + EXIT:0 +
Q-verifier ok=1 same slot; Lmax_prod ≤ Lmax_diag+15;
min_abs_prec ≥ T every node; Y/depth/vec/stable match diag.
Pins: driver/helper/verifier/Selmer-JSON sha256 (drift =
stop+reprice), GRH/s/isoUsed/kerDimUpper/Stage1-not-trueAnn
labels ride every number, fresh dated logs, never overwrite,
no ladder, no widened tolerance, no in-slot extension.

## What PASS does not finish

Per curve after cond2: δ_class ≤ slack / =0 for σ (R2 + R4b +
R6 deferred fallback; R1/R5/immunity dead), Coleman true-Ann
(α₀-unit/c_e gate, never j0; promotions=0), Lean bridge wiring,
LTS theory fields B1/B2/C1/C2. Route-C t16/t17 keep
isoUsed=2/kerDimUpper in every claim forever. Cond2 PASS closes
no curve and no revision by itself.

## Friction footer

- Slowed by: GHA route landed mid-swarm; older sheets still
  state local mem gate as blocker — superseded for dispatch,
  not for caps/acceptance. Gate-precedence must be restated
  in every launch card (local B+D vs GHA runner vs per-job
  stricter gates).
- Guessed: nothing new; Ns inherited, own-Lmax pricing only.
- Rule: one live queue file, RESULT+log+verifier bundle same
  slot, fold into STATUS/plan/OBLIGATIONS same turn; next
  artefact for this lane is the t15 B diag log, not a sheet.
