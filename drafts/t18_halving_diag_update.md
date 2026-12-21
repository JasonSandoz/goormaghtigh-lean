# t18 halving diag update — cond1 gate lifted, remaining veto gates repriced

Date: 2026-12-20 (H2 swarm33 9/10). Scope: this file only. No Lean,
no git, no CAS run by author; nothing committed/pushed/submitted.
Update to `drafts/t18_halving_diag_pricing.md` (swarm31, veto in
force) after the t18 v3 RESULT landed. Caps are ceilings, not
predictions; extrapolations labelled.

## 0. Verdict

**The cond1 ground of the t18 halving-diag veto is lifted. The
veto itself is narrowed, not lifted.** Two of the six §5 gates in
`t18_halving_diag_pricing.md` are now clear and a third is
vacuously clear; the remaining gates are all cost/driver gates,
not mathematics gates. Staffing order from here: toy/calibration
first (cheap, prices the e=35 GP call), diag only after it plus a
main-registered cap and an explicit diag-N decision (§3). Do not
staff diag blind, and do not staff it on driver v7 (§2, gate 7).

## 1. What landed (cond1 gate lifted)

- `drafts/pari_20261220_t18_selmer_v3.log`: `RESULT t18_selmer
  schemaVersion=2 rank=37 kerDim=11 threshold=15 slack=4
  kerDimUpper=11 gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=37/37 cond1=1 g0ok=1
  isoUsed=0 depUsed=0 clgp=[1, [], []]`, `EXIT:0`;
  `sigmaFast rankAug=37/37 ambientCandRank=37 sel=37
  kerSigmaDim=0 cond1=1`. Full basis: s = kerDim = 11, all 11
  kernel directions paired — this replaces, and must not be
  confused with, the void 2026-12-19 s=1 `cond1=1` (σ against
  ⟨d0⟩ only).
- `drafts/t18_v3_verify.log`: `PASS (0 errors, 3 warnings)`,
  `VERIFY_EXIT:0`; `stollSigma sigmaCols=11 kerDim=11 s=11`,
  `ambientDim=48 rank(M)=37 kerDim=11 threshold=15`. Warnings
  carried, not cleared: GRH-conditional class/units;
  `fieldDisc` large cofactor unresolved against S by trial
  division; 6 quadpair + 9 divpoly witnesses exporter-asserted
  (β ∈ Im δ_v not independently rechecked). Witness families
  point=26, quadpair=6, divpoly=9.
- Family consequence (per `cond1_family_complete_next.md` §3,
  pass branch): cond1 family complete, **15 pass / 1 fail**,
  t9 the sole cond1=0; t9 reprices as single-curve repair, not
  family hazard. t18's trivial clgp is GRH-conditional
  (certifyMode=0), so the t9 clgp discriminator survives but
  t18's row stays conditional in the same sentence as any number.
- Unchanged t18 shape: exclusions 2^11 − 2 = 2046 (trivial F₂
  bookkeeping, not a cost axis), e = 35, trust floor T = 80,
  localDim/s = 37/11 ≈ 3.4 (thinnest margin), depth and loss
  Lmax still unmeasured, no spectral height fallback (F(18) < 0,
  critical path, last in slot order).

## 2. Remaining veto gates repriced

Gate numbering = `t18_halving_diag_pricing.md` §5, plus gate 7
new since that sheet.

| # | gate | status now | price / what clears it |
|---|---|---|---|
| 1 | accepted schema-v2 JSON, verifier PASS, sigmaCols=11 | **CLEAR** | sunk; RESULT + verifier above |
| 2 | cond1=1 at full s=11 | **CLEAR** | sunk; kerSigmaDim=0. The ≤4200s blind-diag at-risk spend's worst void mode (cond1=0 reroute) is retired |
| 3 | t12/t14/t15 diag losses landed, or main accepts t11-class-loss diag-N pricing | **OPEN — repriced worse** | no `halving_t{12,14,15}_diag*` log exists; and t11-class is no longer "start at N≈4200": t11 diag EXIT:4 at both N=2100 and N=4200 (rep32/depth1, hidden loss, rollout: "STOP, no ladder"). Predecessor losses therefore price t18 diag N *less* reliably than §5 assumed — diag must be budgeted purely as measurement, one escalation rung max, EXIT:4 = diagnosis not cond2 failure |
| 4 | toy/calibration EXIT:0 at t18 | **OPEN — now the cheapest next slot** | ≤600s ceiling; prices GP batch cost at e=35 and normalisation before any tree. Failure = stop, diagnose, no diag |
| 5 | diag cap explicitly pre-registered by main for e=35/depth-4 (not inherited 1800s), `--gp-timeout` 600s, `--depth-cap 40` FAIL cap | **OPEN — main decision, 0 CAS seconds** | 1800s remains a placeholder ceiling only; C19 deg-37 depth-1 prod took 700.3s elapsed, Branch A depth-4 at e=35 unmeasured. Anything beyond a pre-registered cap is a Jason machine-commitment decision |
| 6 | isoUsed>0 ⇒ corrected norm tests + constraint-rank asserts | **VACUOUSLY CLEAR** | isoUsed=0, depUsed=0; kerDimUpper=kerDim=11, quote bare ker11 (unlike t16/t17) |
| 7 | **driver version (new)** | **OPEN if v7, clear on v6** | v7 self-test 17/17 EXIT:0 (`halving_v7_selftest_20261220.log`) but t6 v7 prod regression FAIL EXIT:4 (`halving_t6_prod_v7_n610_20261220.log`: halve must return (half, HalfCert), got un-unpackable Mumford). v7 not authorised for production; t18 toy/calib/diag must pin v6 `drafts/stoll_halving.py` unless main re-authorises v7 after fix+regression. A t18 diag on v7 today would spend the serial lane re-discovering a known defect at e=35 |

Net repricing of the chain (serial-lane ceilings, one heavy CAS
at a time): export ≤1800s is sunk and EXIT:0, so remaining
ceiling is toy/calib ≤600s + diag ≤1800s (placeholder, gate 5) +
prod ≤1800s + N+10 stability ≤1800s ≈ **≤6000s**, down from
≤7800s, and — more important than the seconds — the remaining
void modes are all *bounded-loss*: toy/calib failure (≤600s),
diag EXIT:4/cap expiry (≤1800s, buys a loss lower bound),
depth >4 or finer disk splitting (stop/escalate). None reroutes
the curve. That is what cond1=1 bought: diag failure is now a
pricing event, not a route event.

## 3. Decision rule (replaces pricing §5)

**Staff toy/calibration now-ish** (main scheduling, v6 pinned,
cap ≤600s, log dated, EXIT line required) — it is the only
remaining gate that buys information about gates 3/5.

**VETO diag staffing while any holds:** toy/calib not EXIT:0;
diag cap not pre-registered by main for e=35; diag N not chosen
by explicit main decision (either predecessor t12/t14/t15 diag
losses landed, or t11-class acceptance *with the N=4200 EXIT:4
saturation on the record* — i.e. N chosen as measurement start,
not as expected-sufficient); driver not pinned v6 (or v7
re-authorised post-fix); another heavy CAS/Lean job in lane.

**Lift to diag-as-measurement** when those clear. Prod N from
t18's own diag Lmax only; no other curve's N/depth/runtime
transfers. Diag buys depth, |Y|, per-depth δ, Lmax — no cond2
claim, never quoted as prod.

**Not diag gates, still closure gates** (do not let cond1=1
blur them): GRH removal δ ≤ slack=4 (worst ratio in set, t18
last there too; certify unattempted, log10|d_K| ≈ 77.2),
verifier's 3 warnings above, Coleman true-Ann / theory bridge,
Lean instantiation. cond2 PASS, when it lands, closes nothing
alone.

## 4. Risks and unknowns

- Loss could exceed even t11's saturated regime at e=35/s=11;
  one rung then reprice, no tolerance widening, no auto-ladder.
- Depth >4 / disk constancy finer than mod 4 reprices the tree.
- Wall-time per GP call at e=35 unmeasured until toy/calib;
  every second figure here is a cap, not a forecast.
- Queue starvation risk inverted: with cond1 clear, "last in
  slot order" is now the only reason t18 waits, and it is
  critical-path — toy/calib is cheap enough that deferring it
  behind full predecessor diag chains needs its own justification.

## Friction footer

- Slowed by: the gate list had to be reconstructed from the
  pricing sheet while two of its inputs moved underneath it —
  t11 diag saturation (gate 3's fallback pricing) and the v7
  t6 prod FAIL (new gate 7) both landed in logs, not in any
  sheet's gate table; `cond1_family_complete_next.md` still
  quotes t18 unmeasured/running, so three sheets now disagree
  on t18's headline state until main folds the RESULT.
- Guessed: depth-4 shape retained from Branch A precedent
  (unmeasured at t18); 1800s diag/prod ceilings retained as
  placeholders pending main's e=35 registration; toy/calib
  ≤600s inherited cap. Each guess is gated above.
- Rule that would help: when a RESULT lands that lifts a named
  veto gate, the fold-in should update that curve's gate table
  in place (status + date per gate) in the same pass that
  updates status/estimate sheets — otherwise every swarm
  re-derives the gate state from logs and stale "unmeasured"
  quotes survive in sibling sheets.
