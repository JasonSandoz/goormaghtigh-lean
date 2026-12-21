# t11 v7 diag pricing — toy/calib N=150, diag N=4200 exact if audit GO (swarm31 10/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Sources (grep
t11 diag only): `drafts/halving_t11_toy_v6_20261220.log`,
`drafts/halving_t11_calib_v6_20261220.log`,
`drafts/halving_t11_diag_v6_n2100_20261220.log` (EXIT:4),
`drafts/halving_t11_diag_v6_n4200_20261220.log` (EXIT:4),
`drafts/t11_halving_diag_pricing.md`, `drafts/t11_diag_reprice.md`,
`drafts/t11_conditioning_diagnosis.md`, STATUS.md v7 paragraph,
`drafts/halving_verify_fix_spec.md` §§1/7 (t11 lines only).

**Verdict: conditional price only. IF the v7 audit returns GO
(and STATUS gates 1–3 below pass, and main/Jason explicitly
authorise lifting the t11 stop for this one diag), the exact t11
v7 sequence is: toy N=150, calibration N=150, then ONE diagnostic
tree at N=4200 (stability pair 4200/4210, guard 10, depth-cap 40),
outer cap 1800s, `--gp-timeout 600`. Diag = pricing data only, no
PASS claim, never quoted as prod. v7 is NOT authorised for
production by this sheet, by an audit GO, or by a diag EXIT:0:
prod N is priced afterwards from the fresh diag (gate 4), never
auto-queued. Until audit GO + gates + main/Jason authorisation,
NO-GO at every N — the t11 stop-and-report after the second
EXIT:4 stands.**

Labels travelling with every number below, same sentence:
**GRH-conditional** (t11 certify EXIT:124 @900s on record; v3
cond1=1 at s=kerDim=4, kerSigmaDim=0, rankSigma=4, sigmaD0≠0,
isoUsed=0, depUsed=0 in both diag preflights), Stage-1/halving
diag, not true-Ann; T=52, e=21, g=10, reps 4,8,12,16,20,24,28,32.
No RESULT/export/cond2 claim exists for t11; v6 remains the
production driver behind every quoted cond2 row; v7 self-test
17/17 (`drafts/stoll_halving_v7.py`, sha256 `93922266…a74816`,
STATUS) is driver-only and closes nothing.

## 1. What v6 measured (the only pricing inputs)

- Toy v6: N=150, floor=52, loss_budget=98, RESULT
  `stoll_q_toy t=11 s=4 mu1_zero=1 mu_minus_z_sigmaD0=1
  newton_e=21 newton_f=1 nprimes=1 pass=1`, 4.581s, EXIT:0.
- Calib v6: N=150, reps=[4..32], RESULT
  `stoll_q_calibration t=11 s=4 y0=4 calib=1 N=150 newton_e=21`,
  4.427s, EXIT:0. Calibration NODE losses ≤1.
- Diag v6 N=2100 (budget 2048): EXIT:4 at rep16 depth1 halve,
  deg_w=10=g, Cantor-reduction lc abs_prec=27 < T=52, hidden loss
  ≥2073, saturated. ~76s wall (START 10:23:02Z, mtime 10:24:18Z).
- Diag v6 N=4200 (budget 4148, the one authorised escalation):
  EXIT:4 at rep32 depth1 halve, deg_w=10=g, lc abs_prec=6 < T=52,
  hidden loss ≥4194, saturated (exceeds budget by 46). ~205s wall
  (START 10:30:35Z, mtime 10:34:00Z), 101 NODE lines. Pairing
  vector at the failing coset is 0 (divisible class): precision
  exhaustion, never a cond2 failure.
- Non-double losses at N=4200 (NODE `loss_from_N`, N-independent
  to ±1 vs N=2100 at common nodes) — these are the only columns
  v7 may inherit, and only as diag sizing, not as prod pricing:

  | v₂ | reps | d0 half | d1 input (Q+D0) | d1 half |
  |---|---|---|---|---|
  | 2 | 4,12,20,28 | 24 | 63 | — (terminal d1) |
  | 3 | 8 / 24 | 101 | 529 | 623 / 627 |
  | 4 | 16 | 180 | 997 | 1374 |
  | 5 | 32 | 259 | 1465 | unmeasured (censored by v6 double) |

  Max measured v7-relevant loss: **1465** (rep32 d1 input /
  pairing); max completed half: **1374** (rep16 d1). Half−input
  increment: +94/+98 (v₂=3) → +377 (v₂=4) → unknown (v₂=5).
- Void for v7, must not be priced from: every double column
  (d0 double ≤1320, rep16 d1 double 3570, double−half +2196 at
  v₂=4), the saturated hidden losses 2073/4194 (censoring points,
  agents.md saturated-loss rule), the deg_w=9 near-miss embedded
  loss 1530 (deg_w<g trap), deg_w=0..8 inconsistencies (genuine,
  abs_prec≈2759 ≫ T). v7 acceptance is the Prop. 5.1 certificate
  (u,v,w,r,s) + quotient/Bézout witnesses, residuals certified
  zero mod 2^T at abs_prec ≥ T, `doubling_verified=false`; no
  Cantor double in acceptance or N pricing (spec §1, STATUS).
  That deletes the measured amplifier but, per spec §1, "does not
  by itself price t11: the binding loss moves to half / Q+D0 /
  cert-witness precision and still needs a diag" — `L_cert` has
  never been logged on any curve.

## 2. Exact N if audit GO

### 2.1 Toy N=150, calibration N=150 (unchanged, rerun mandatory)

Sha change ⇒ toy/calib rerun (standing rule; spec §7 gate 2 is
the same rerun on t6-or-t8 first, §3 below). N=150 = T+98 is the
existing priced t11 toy/calib N (both EXIT:0 at v6, ~4.5s each);
nothing in the diag logs reprices it: toy/calib losses ≤1, and
v7 changes halve acceptance, not the toy/calib constructions.
Caps inherited: outer 600s each, `--gp-timeout 300`, calib only
if toy EXIT:0, diag only if calib EXIT:0. Expected RESULT lines
identical in shape to §1 (pass=1 / calib=1, newton_e=21); any
drift = stop, audit GO does not override a failed rerun.

### 2.2 Diag N=4200 (stability pair 4200/4210), cap 1800s, gp-timeout 600

Derivation — overshoot sizing for a measurement rung, explicitly
not the gate-4 prod formula `N ≥ T + max(L_half, L_Q+D0,
L_pairing, L_cert)`, which cannot be evaluated until this diag
logs `L_cert` and the rep32/deeper half losses:

- Budget at N=4200 is 4148, i.e. **2683 bits above the max
  measured v7-relevant loss (1465)** and 2774 above the max
  completed half (1374). The unmeasured rep32 d1 half is the
  first thing the rung must reach: extrapolating the half−input
  increment (+94/+98 → +377, ×~3.9) gives ~+1470, half loss
  ~2935 — a guess, labelled as such — leaving ~1213 bits of
  budget for cert-witness loss plus deeper levels (d1 input
  steps were +466/+468 per v₂/depth step, so ~2.6 such steps).
  That is sized to measure the whole tree in one rung if the
  v7 binding losses behave like the measured non-double columns,
  and to fail informatively (saturated, stop) if they do not.
- N=4200 is **not a second escalation**: it is the same N, caps,
  guard, depth-cap and stability-pair shape as the already-run
  v6 escalation rung, with the amplifier removed. Node-by-node
  comparability against the v6 N=4200 log (101 NODE lines, losses
  N-independent ±1) is free and is the cross-check that v7 cert
  acceptance agrees wherever v6 double acceptance held.
- Rejected below: N=3150 (budget 3098) sits ~163 bits above the
  extrapolated rep32 half alone, with no room for `L_cert` or
  depth ≥2 — predictably burns the rung on a third EXIT:4
  before measuring anything new. Any N ≤ 2100 is worse: budget
  2048 < extrapolated half ~2935.
- Rejected above: N=6300/8400 price the saturated censor 4194
  (void) and are a new machine commitment with no measured
  basis; spec §7/STATUS reserve the t11 overshoot size to
  main/Jason, and this sheet's recommendation to them is the
  already-committed magnitude, 4200. If main/Jason want larger,
  that is their explicit decision, recorded as such — not a
  ladder step and not implied by audit GO.
- Wall-clock: v6 partial trees took ~76s (N=2100) / ~205s
  (N=4200) against the 1800s cap; v7 replaces Cantor doubles
  with polynomial-multiplication cert checks, but the tree may
  now run past depth1 at rep32, so no tighter cap is priced.
  Caps are ceilings, not predictions; expiry = record +
  diagnose, never silently extend. One heavy CAS at a time; do
  not compete with a running Selmer/halving job.

### 2.3 Command shape (main agent only; DO NOT RUN until §3 passes)

Same shape as `t11_diag_reprice.md` §4 with the v7 driver
substituted; audit GO must confirm CLI/flag parity
(`--toy-batch`, `--calibration-only`, `--N`, `--guard 10`,
`--depth-cap 40`, `--gp-helper`, `--gp-timeout`, Selmer JSON
`drafts/t11_selmer_fast_v3.json` sha256 `dc21cc7a…bc28`) before
any launch — this sheet does not invent v7 flags. Log names must
say v7 and diag, e.g. `drafts/halving_t11_toy_v7_20261220.log`,
`drafts/halving_t11_calib_v7_20261220.log`,
`drafts/halving_t11_diag_v7_n4200_20261220.log`, each with START
header (driver sha256 `93922266…a74816` rechecked, GRH-conditional,
no-PASS-claim), pid/heartbeat, and trap-written EXIT in-log.
Preflight must read `t=11 s=4 kerDim=4 kerSigmaDim=0 rankSigma=4
sigmaD0_nonzero=1 cond2_tag=q_computed floor=52` with N=150/150/
4200 and `trust_floor T=52` loss_budget 98/98/4148 respectively;
anything else = stop before the tree runs.

## 3. Gates — audit GO is necessary, not sufficient

In order (STATUS v7 paragraph / spec §7; nothing here authorises
a v7 run):

1. §6 self-tests pass, logged (17/17 recorded, driver only).
2. Toy + calibration rerun at existing priced N on one completed
   unconditional curve (t6 or t8), Y/tree shape/pairing vectors
   identical to the v6 export.
3. Cross-validation diag on that curve: cert acceptance at every
   node where v6 double acceptance held, any disagreement
   fail-closed.
4. **Audit GO** on the above (the trigger this sheet prices
   against), plus explicit main/Jason authorisation to lift the
   t11 stop for this one overshoot diag — STATUS: "t11 gets no N
   from v7 or the spec (its overshoot diag remains a main/Jason
   machine-commitment decision; the t11 stop-and-report below
   stands)". This sheet supplies the exact N for that decision;
   it does not make it.
5. Only then the §2 sequence, main-scheduled, one heavy CAS at
   a time. **v7 prod remains unauthorised** after every step
   above, including a diag EXIT:0.

## 4. Outcomes

- **Diag EXIT:0** with RESULT (`stable=1 constancy=mod4 calib=1
  GRH=1 isoUsed=0`, depth/|Y| as measured, N=4200/4210): record
  Lmax over both stability trees by stage — `L_half, L_Q+D0,
  L_pairing, L_cert` separately, double columns absent/void —
  label **diag** in every quote, never prod, no cond2 claim from
  the diag alone. Then prod is priced, not auto-queued:
  `N_prod ≥ ceil10(T + max(L_half, L_Q+D0, L_pairing, L_cert)
  + guard)` per gate 4, as a new sheet + main/Jason decision.
- **EXIT:4 again:** extract hidden loss by the saturated rule
  (max of N−abs_prec over deg_w=g diagnostics), record failing
  rep/depth/path/stage (half vs cert matters: a cert-stage
  saturation is new information about `L_cert`, a half-stage one
  reprices the §2.2 extrapolation), stop and report. No
  automatic ladder, no +60 bump, no second v7 rung in-slot.
- **Constancy split / EXIT:124 / missing RESULT / stable=0 /
  cert-vs-v6 disagreement at a previously-doubled node:** record
  + diagnose; disagreement is fail-closed for v7 generally, not
  just t11, and goes back to audit.
- **Bookkeeping same turn (main):** RESULT/EXIT verbatim + shas
  into STATUS/status sheet; GRH-conditional and diag labels
  travel with every quoted number.

## 5. Guessed vs measured

- Measured: toy/calib N=150 EXIT:0 (~4.5s); both diag EXIT:4
  points, walls, NODE losses in §1 table; max non-double loss
  1465; half−input increments +94/+98/+377; input steps
  +466/+468; T=52, e=21, g=10, s=4.
- Guessed: rep32 d1 half ~2935 (×3.9 increment extrapolation —
  the increment could equally saturate or jump again, as the
  double did); `L_cert` scale (never logged anywhere); depth/|Y|
  for t11 (tree has never passed depth1 at rep32; depth-4 by
  t6/t8/t10 analogy is an unpriced guess); v7 wall-clock at
  N=4200 for a full tree; CLI parity of the v7 driver (audit to
  confirm).
- Therefore N=4200 is an overshoot measurement price with
  ~2683 bits over the largest measured relevant loss, not a
  bound: it can still EXIT:4, and §4 prices that outcome as
  data + stop, not as a cue to escalate.

## Friction

- Friction: the exact-N ask collides with STATUS/spec text
  saying "t11 gets no N from v7 or the spec" — resolved by
  pricing conditionally (audit GO + gates 1–3 + main/Jason
  lifting the stop) and recommending the already-committed
  N=4200 magnitude rather than a fresh escalation; a reader
  skimming only the title could still mistake this for a launch
  authorisation, hence NO-GO/prod-unauthorised in the verdict
  paragraph, §3 and §4.
- Friction: v7 CLI parity could not be verified under the
  grep-t11-diag-only scope, so §2.3 prices command shape, not
  literal commands; rule candidate — pricing briefs should
  state whether reading the new driver's `--help`/argparse is
  in scope, else every v7 sheet carries the same caveat.
- Friction: `L_cert` has never been logged, so every v7 diag
  price is overshoot-by-analogy until the first v7 diag lands;
  the t6/t8 cross-validation diag (gate 3) should be required
  to log per-stage `L_cert` so t11-class pricing stops being
  guesswork.
