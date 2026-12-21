# cond2 queue t15–t18 — exact next slots, caps frozen (swarm68 8/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted without Jason approval.
**Queue only — authorises no run.** Main owns the serial slot (one
heavy CAS at a time, Lean main-only serialised). **No cap is
extended by this sheet**: every cap below is the standing cap;
any raise is a Jason decision recorded pre-launch, never in-slot.

**Headline: cond2 remains open at exactly t15/t16/t17/t18 in this
family. t15 is a Jason fork (below), t16/t17 are iso-gated,
t18 is ungated and leapfrogs them. Cross-curve N anchoring is
dead (t15 falsified it): each curve measures its own Lmax by
worst-reps subset diag, then prod is priced from that alone.**

## 0. Landed state (measured)

All four: **GRH-conditional** (certifyMode=0/certifyResult=0),
Stage-1/halving, not true-Ann; no cond2 claim exists for any.
cond1 quoted only with s/isoUsed in the same sentence:

| curve | cond1 quote | e/T/thr/honest slack | halving state |
|---|---|---|---|
| t15 | cond1=1, s=kerDim=5, isoUsed=0, kerDimUpper=5 | 29/68/12/7 | full diag N=3460 **EXIT:4** @409.6s, rep32 d1 hidden loss 4024 > budget 3392, Lmax ≥4024 censored |
| t16 | cond1=1, s=kerDim=3, **isoUsed=2**, kerDimUpper=5 | 31/72/13/8 | no halving log; iso gate closed |
| t17 | cond1=1, s=kerDim=5, **isoUsed=2**, kerDimUpper=7 | 33/76/14/7 | no halving log; iso gate closed |
| t18 | cond1=1, s=kerDim=11, isoUsed=0, kerDimUpper=11 | 35/80/15/4 | no halving log; ungated, 2046 exclusions |

Sources: `drafts/t15_decision_brief.md`, `drafts/t15_exit4_fork.md`
§0, `drafts/t16_t18_reprice_v2.md` §§0,4, `drafts/cond2_rows_landed_v10.md`
§1. EXIT:4 = precision exhaustion, **never a cond2 failure**.
Stale Ns banned as prices (reprice v2 §5): t16 diag 7670, t17
8170, t18 8660, prod forecasts 5930/6320/6700, veto ceilings
10000/11000, any 1.3× formula value — coincidence with scenario
ranges does not revive them.

## 1. Slot order (serial; each slot separately decided, none auto-queued)

| # | Slot | Exact shape | Cap (frozen) | Gate / stop rule |
|---|---|---|---|---|
| 1 | **t15 fork decision (Jason)** | Pick B+C (recommended), A′, or D per `t15_decision_brief.md` | — | No t15 CAS before the pick is recorded. A (N=5190/cap1800) is not queued: doubly marginal. |
| 2a | t15 subset diag (if B) | reps **16,32 only**, N=6200, pair 6200/6210, calib y0=16, export **discarded**, no constancy/cond2/verifier quote (`t15_worst_reps_design.md`) | **1800s**, `--gp-timeout 600` | EXIT:4/124 = deeper censored bound, stop-and-report; does **not** authorise N=6400 or a cap raise. EXIT:0 measures Lmax only. |
| 2b | t15 structural audit (if C, parallel desk work) | C1 v₂-class dedup {4,8,16,32} soundness audit; no CAS | swarm time | Driver patch only if audit passes + Jason authorises; new pins, selftest+toy/calib rerun, t15+ only. |
| 3 | t15 full-tree/prod pricing decision | From measured Lmax (2a): prod Np=ceil10(68+Lmax+15), pair Np/Np+10 | **1800s** unless Jason raises to 2700–3600 pre-launch (A′ terms) | Second cap decision, made with Lmax in hand; not pre-committed here. N ceiling / abandon-to-backup decided before 2a returns. |
| 4 | **t18 subset diag** (leapfrogs t16/t17 while iso undis-charged) | reps 16,32, N in 6500–7500 band fixed in its queue sheet from t15 outcome (shift up by any Lmax excess over 5829; do not reuse band blindly), export discarded | **1800s**, `--gp-timeout 600` | Cap/memory pre-registered before staffing (e=35, s=11, 2046 exclusions, no ceiling on record). Censored EXIT = bound only, no prod inherits it. |
| 5 | t18 prod | Np=ceil10(80+Lmax_own+15), pair Np/Np+10, Q-verifier ok=1 same slot | **1800s**; raise only by Jason pre-launch | Acceptance §2. Scenario Np ~6180–7130 is budgeting only, not a price. |
| 6 | t16 iso discharge | Route A exact square cert (≤120 tests, one CAS slot, toy-validate first, stop at span target) **or** Route C B2a justification accepted by main in writing | one slot, cap set in its queue sheet ≤ standing 1800s | No t16 toy/calib/diag/prod at any N before discharge. Partial (1 row) keeps gate closed. Re-export + cond1 re-earned isoUsed=0 (Route A); s/exclusions/toy N rechecked. |
| 7 | t17 iso discharge | As slot 6, ≤63 tests | one slot, ≤1800s | As slot 6. Never staff Route A under time pressure; star-defer stands. |
| 8 | t16 subset diag → prod | reps 16,32 subset (discarded) N 6500–7500 band re-fixed post-t15/t18; then Np=ceil10(72+Lmax_own+15) | **1800s** each, `--gp-timeout 600` | Only after slot 6. Order vs t17: t16 first. |
| 9 | t17 subset diag → prod | As slot 8; Np=ceil10(76+Lmax_own+15) | **1800s** each | Only after slot 7. |

If Jason parks t15 (option D), slots 4–5 (t18) move to head of
lane immediately; t16/t17 iso slots 6–7 may run in gaps but do
not leapfrog a live heavy CAS or Lean check. Toy/calib pre-rungs
where owed: cap **600s** each, calib only if toy EXIT:0.

## 2. Acceptance (every prod slot, pre-registered)

Prod cond2 means exactly: `RESULT … cond2=1 tag=q_computed …
stable=1 calib=1` + EXIT:0 + Q-verifier ok=1 in the same slot,
with `Lmax_prod ≤ Lmax_diag + 15`, `min_abs_prec ≥ T` every
node, Y/depth/vec/stable matching diag. Subset diags claim
nothing: START header says subset-diag-not-prod + reps run,
export discarded (driver constancy covers only reps run, so a
subset export would wear an unearned mod-4 label). Queue sheet
per slot pins driver/helper/verifier/Selmer-JSON sha256 (drift =
stop + reprice), GRH + s/kerDim/isoUsed/kerDimUpper +
Stage1-not-trueAnn labels, reqFree checked, main-held
foreground, stop at first nonzero EXIT, fresh dated log names,
never overwrite. No +60 ladder, no widened tolerance/trust
floor, no in-slot extension, no auto-rerun, under any slot.

## 3. What a PASS does not do

Any diag/prod PASS upgrades no label: GRH removal
(delta_class ≤ slack), Coleman true-Ann assembly, theory
identification, and Lean bridge wiring remain owed per curve.
t16/t17 under Route C keep isoUsed=2/kerDimUpper in every claim
sentence forever, never bare kerDim.

## Friction footer

- Slowed by: three generations of N (veto ceilings, t11 table,
  1.3× rule) plus scenario ranges that coincidentally bracket
  the stale values — each number had to be re-tagged
  price/scenario/banned before the queue could be exact.
- Guessed: subset-diag N band 6500–7500 and wall shares are
  inherited judgement from reprice v2 §3, not measurements;
  own-Lmax could land t14-like (~2600) and make the band
  overcautious — the cheap direction to be wrong.
- Rule that would help: queue sheets state "anchor: own
  subset-diag Lmax=<v> reps=<list>" or "subset-diag, export
  discarded" in the header, and fold-ins flag any cell whose N
  derivation names another curve (carried from reprice v2
  friction, still unimplemented); driver RESULT lines should
  record reps-actually-run.
