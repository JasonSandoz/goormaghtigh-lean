# cond2 queue after t18 — t12/t14/t15/t16/t17/t18 diag→prod, gated t11/v7/iso (swarm33 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Queue only —
this sheet authorises no run. Main agent owns the serial slot
(one heavy CAS at a time); every step below is main-scheduled.

**Headline: the cond1 family is now complete and t18 passed, so
no curve in this queue is cond1-blocked; the whole queue is
instead gated on (a) the v7 driver bug found at t6 prod, (b) the
t11 stop / v7 diag measurement, and (c) iso discharge at t16/t17
only. Nominal order t12 → t14 → t15 → t16 → t17 → t18, with the
standing star-defer rule: if t16/t17 iso is undis-charged when
their turn comes, t18 (isoUsed=0) leapfrogs them and they rejoin
behind it — never block the lane on a star.**

## 0. Landed state this queue rests on (exact logs)

All six curves: GRH-conditional (certifyMode=0, certifyResult=0),
Stage-1/halving, not true-Ann; no cond2 claim exists for any of
them; no halving log exists for any of them (absent at check).

| curve | cond1 quote (s = sigmaCols = kerDim, same sentence) | ker/thr/slack | verifier |
|---|---|---|---|
| t12 | cond1=1, s=kerDim=7, isoUsed=0 (`drafts/pari_20261220_t12_selmer_v3.log`) | 7/9/2 | PASS (`drafts/t12_v3_verify.log`) |
| t14 | cond1=1, s=kerDim=6, isoUsed=0 (`drafts/pari_20261220_t14_selmer_v3.log`) | 6/11/5 | PASS (`drafts/t14_v3_verify.log`) |
| t15 | cond1=1, s=kerDim=5, isoUsed=0 (`drafts/pari_20261220_t15_selmer_v3.log`) | 5/12/7 | PASS (`drafts/t15_v3_verify.log`) |
| t16 | cond1=1, s=kerDim=3, isoUsed=2, kerDimUpper=5 (`drafts/pari_20261220_t16_selmer_v3.log`) | 3 (upper 5)/13/10 (honest 8) | PASS (`drafts/t16_v3_verify.log`) |
| t17 | cond1=1, s=kerDim=5, isoUsed=2, kerDimUpper=7 (`drafts/pari_20261220_t17_selmer_v3_retry2.log`) | 5 (upper 7)/14/9 (honest 7) | PASS 0/4 (`drafts/t17_v3_verify.log`) |
| t18 | cond1=1, s=kerDim=11, isoUsed=0, kerDimUpper=11 (`drafts/pari_20261220_t18_selmer_v3.log`) | 11/15/4 | PASS 0/3, sigmaCols=11 (`drafts/t18_v3_verify.log`) |

t18's pass retires the last cond1 exposure (supersedes the
"unmeasured / veto on cond1 grounds" state in
`drafts/t18_halving_diag_pricing.md` §1–2 and
`drafts/cond1_family_complete_next.md` §0/§3; t9 remains the sole
cond1=0 in the family). t15's norm-audit star: landed isoUsed=0
is the expected-discharge branch of its export-queue gate 5 —
main records the discharge in the t15 START header; until then
"t15 norm-audit owed" travels with t15 quotes. t16/t17 quote
kerDimUpper=5/7, never bare kerDim, while iso rows stand.

## 1. Gates — nothing in §2 runs until its gate clears

### Gate V7 (blocks every row; currently FAILED at prod regression)
- Passed: gate 1 self-test 17/17 EXIT:0
  (`drafts/halving_v7_selftest_20261220.log`); gate 2 pre-rungs
  t6 toy/calib EXIT:0 (`drafts/halving_t6_toy_v7_20261220.log`,
  `drafts/halving_t6_calib_v7_20261220.log`).
- **Failed: t6 v7 prod regression N=610 EXIT:4 at first halve**
  (rep4 depth0): `halve_fn must return (half, HalfCert), got
  un-unpackable result (cannot unpack non-iterable Mumford
  object)` (`drafts/halving_t6_prod_v7_n610_20261220.log`).
  Driver sha256 `93922266…a74816` is therefore not
  production-authorised; STATUS gates (1)–(4) stand.
- Clearance sequence, in order, one slot each: fix the
  halve-return wiring → new sha pinned → rerun gate 1 self-test
  → rerun t6 toy/calib at priced N → rerun t6 prod regression
  N=610, Y/tree/pairing vectors identical to the v6 export →
  gate 3 cross-validation diag (cert acceptance wherever v6
  double acceptance held, disagreement fail-closed). Any
  EXIT≠0 stops the sequence; no patch-and-rerun inside a slot.
- Do **not** fall back to v6 diag for this queue: the t11 v6
  stop (two saturated EXIT:4, hidden losses ≥2073 at N=2100 in
  `drafts/halving_t11_diag_v6_n2100_20261220.log` and ≥4194 at
  N=4200 in `drafts/halving_t11_diag_v6_n4200_20261220.log`)
  vetoed the v6 diag prices below, and v6 double-loss columns
  are void for v7 pricing (STATUS gate 4).

### Gate T11 (blocks diag pricing for every row)
- t11 stop-and-report stands until main/Jason explicitly lift it
  for exactly one v7 diag per `drafts/t11_v7_diag_pricing.md`:
  toy/calib N=150, then one diag tree N=4200 (pair 4200/4210,
  guard 10, depth-cap 40), outer cap 1800s, `--gp-timeout 600`.
  That diag is pricing data only; t11 prod is priced after it,
  never auto-queued, and is not part of this sheet's order.
- Clearance = diag RESULT/EXIT:0 with Lmax and the never-yet-
  logged `L_cert` recorded per (rep, depth). If it EXIT:4s
  saturated: stop, report, downstream N repriced only under the
  saturated-loss rule (next N ≥ ceil10(3/2·N_failed) or worst
  reps alone) by a fresh main/Jason decision — no row in §2
  inherits a number from a censored t11 loss.
- Why t11 prices the tail: it is the only measured conditioning
  blow-up (max completed v7-relevant loss 1374, d1-input 1465,
  rep32 half censored); every §2 diag N is repriced from its
  v7 loss table, not from the void v6 ladder.

### Gate ISO (blocks t16/t17 rows only)
- t16 and t17 each carry 2 iso-completion rows at v=2
  (isoUsed=2). A diag on the with-iso kernel prices a kernel
  that may be smaller than true Selmer — the direction that
  voids cond2 — so no t16/t17 toy/calib/diag/prod until either
  Route A (exact square cert replaces both rows, re-export,
  cond1 re-earned on the re-export; candidate budgets t16
  81+39, t17 27+36 per `drafts/iso_routeA_t16t17_plan.md`) or
  Route C (B2a justification accepted by main in writing).
  One CAS slot per curve for Route A, toy-validate the exact
  test first, stop at span target, no Route-B chaining.
- Iso is not otherwise critical-path (kerDimUpper 5/7 well under
  thresholds 13/14): if undis-charged at their turn, star-defer
  behind t18 per the headline rule rather than staff Route A
  under time pressure.

## 2. The queue (serial, diag before prod, per curve)

Per-curve sequence, identical shape for all six:
toy (cap 600s) → calibration (cap 600s, only if toy EXIT:0) →
ONE diag tree (cap 1800s, `--gp-timeout 600`, depth-cap 40 as
FAIL cap; pricing data, no PASS claim) → main reprices prod
from that curve's own diag → prod at
Np = ceil10(T + Lmax_diag + 15) with Np/Np+10 stability pair
(cap 1800s each) → Q-verifier `ok=1` on the prod export in the
same slot. **Prod cond2** means exactly: `RESULT … cond2=1
tag=q_computed … stable=1 calib=1` + EXIT:0 + Q-verifier ok=1.
Diag EXIT:4 (precision exhaustion) is diagnosis, never a cond2
failure: one escalation rung max, then stop-and-report and
reprice downstream before any further row runs.

Diag N column: the v6-sheet numbers are **vetoed ceilings /
reference only**, not v7 prices. The runnable diag N for each
row is set by main at Gate-T11 clearance from the t11 v7 loss
table (and each predecessor diag in this queue), recorded in
that row's START header; it must not exceed the ceiling without
a fresh Jason machine-commitment decision. Toy/calib N are
unchanged by v7 (halve acceptance only) but rerun is mandatory
on the new driver sha.

| # | curve | e / T=4t+8 / s / excl | toy+calib N | diag N ceiling (v6 sheet, vetoed) | extra gate |
|---|---|---|---|---|---|
| 1 | t12 | 23 / 56 / 7 / 126 | 160 | 5000 (`drafts/t12_halving_diag_pricing.md`; N=5000 vetoed by `drafts/t12_diag_reprice2.md`) | — |
| 2 | t14 | 27 / 64 / 6 / 62 | 180 | 8000 (`drafts/t14_halving_diag_pricing.md`) | — |
| 3 | t15 | 29 / 68 / 5 / 30 | 190 | 9000 (`drafts/t15_halving_diag_pricing.md`) | norm-audit discharge recorded (§0) |
| 4 | t16 | 31 / 72 / 3 (upper 5) / 6 nominal | 200 | 10000 (`drafts/t16_halving_diag_pricing.md`) | ISO |
| 5 | t17 | 33 / 76 / 5 (upper 7) / 30 nominal | 210 | 11000 (`drafts/t17_halving_diag_pricing.md`) | ISO |
| 6 | t18 | 35 / 80 / 11 / 2046 | 220 (ladder extrapolation +10/t; main confirms) | none priced; t11-rung regime N≈4200 fallback only if predecessors stall (`drafts/t18_halving_diag_pricing.md` §4–5), else priced from t12/t14/t15 diag losses | cap explicitly pre-registered for e=35/depth-4 before staffing |

Ordering rationale: t12 first — smallest degree, largest
measured s among iso-free rows, slack 2 (tightest), and its
diag loss is the first real v7 tail datum after t11. t14/t15
ascend in degree with s falling; their losses price t18.
t16/t17 sit behind their iso gate and star-defer behind t18 if
needed. t18 last in slot order but critical-path (no spectral
height bound): last must not become starved — if t16/t17 iso
or any predecessor diag stalls, main either leapfrogs t18 or
records why not, same turn.

Ceiling arithmetic (caps, not forecasts): per curve
600+600+1800+1800+1800 = 6600s serial ceiling for
toy+calib+diag+prod+stability; six curves ≤ 39600s of lane
ceiling plus Gate V7/T11/ISO slots. Expiry of any cap =
record + diagnose, never silently extend.

## 3. Launch checklist (every slot, no exceptions)

- Preflight in the log header: START UTC, cap, `free -m`
  head, required free memory (300Mi per recent START headers)
  checked before launch, pid + heartbeat ≥ every 60s, EXIT by
  trap; dead pid + no EXIT = dead, priced for rerun same turn.
- gp is `/home/hatch/miniforge3/envs/sage/bin/gp`, never bare
  `gp`; `PATH=$HOME/miniforge3/envs/sage/bin:$PATH` pinned
  before any sage-env python; every wrapper binary in the
  command `test -x`-checked before the queue entry is written
  (no `/usr/bin/time` on this machine — python RSS wrapper).
- Driver + Selmer JSON sha256 pinned in header and matching the
  gate-cleared sha; mismatch = stop, do not run. Test elements
  echoed verbatim from the JSON, never re-selected; halving
  before its JSON is forbidden.
- Preflight assert in-driver: `s = sigmaCols = kerDim`,
  kerSigmaDim=0, sigmaD0≠0, isoUsed as in §0 (0, or 2 only
  under a written Route-C acceptance). Wrapper greps RESULT,
  not exit code; missing RESULT = failure regardless of EXIT:0.
- New dated log names, never overwrite a prior run's log;
  verifier log saved for every export (PASS with no saved log
  is unverified). Prod-vs-diag Lmax gate is a tolerance:
  Lmax_prod ≤ Lmax_diag + 15, min_abs_prec ≥ T, nodes/depth/
  vec/stable match diag; any delta logged with explanation.
- Labels in every START header and claim sentence:
  GRH-conditional, s/kerDim/isoUsed, diag-vs-prod, Stage-1 not
  true-Ann. A cond2 PASS upgrades none of these.

## 4. What this queue does not do

No t9 (cond1=0 special route), no t11 prod, no Branch B, no
GRH removal, no Coleman/true-Ann assembly, no Lean. Each prod
row landed here still owes GRH removal and assembly wiring
before it closes anything in H2.

## Friction footer
- Trouble: three pricing-sheet generations disagree with landed
  state (t18 "cond1 unmeasured", t14–t17 "export in flight",
  v6 diag N presented as prices) and STATUS still says no v7
  log exists, while the t6 v7 prod EXIT:4 bug log already
  landed — the queue had to be rebuilt from RESULT lines, not
  sheet headlines.
- Guess: t18 toy/calib N=220 by the +10/t ladder, and that
  main will treat v6 diag N as ceilings rather than discard
  them outright; both flagged in-table for main to confirm.
- One rule: when a gate log lands (self-test, regression,
  diag), the sheet that queued it gets a one-line landed-state
  stamp the same turn, so the next queue never prices off a
  superseded headline.
