# t12 v7 diag queue — toy/calib N=160, diag N=5000 conditional, veto NOT lifted (swarm34 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Queue only —
this sheet authorises no run. Main agent owns the serial slot
(one heavy CAS at a time); every step below is main-scheduled.

**Verdict: exact commands priced, launch NO-GO today. IF (a) the
v7 audit clears STATUS gates 1–3 on the fixed driver sha, (b)
the t11 v7 diag (`drafts/t11_v7_diag_pricing.md`: toy/calib
N=150, one diag N=4200) lands RESULT/EXIT:0 with measured
per-stage losses satisfying the §3 veto-lift inequality, and
(c) main/Jason explicitly lift the t12 veto for this one diag,
the exact t12 v7 sequence is: toy N=160, calibration N=160,
then ONE diagnostic tree at N=5000 (stability pair 5000/5010,
guard 10, depth-cap 40), outer cap 1800s, `--gp-timeout 600`.
Diag = pricing data only, no PASS claim, never quoted as prod.
Prod N is priced afterwards from this diag by gate 4 (§5),
never auto-queued. Until (a)+(b)+(c), the veto stands at every
N and no t12 tree command may run.**

Labels travelling with every number below, same sentence:
**GRH-conditional** (t12 certifyMode=0/certifyResult=0, class/
units GRH; t9–t12 certify EXIT:124 @900s on record), cond1=1 at
full basis s=kerDim=7, kerSigmaDim=0, rankSigma=7, sigmaD0≠0
(weight 6), isoUsed=0, depUsed=0, slack=2 (kerDim 7 < threshold
9), Stage-1/halving diag, not true-Ann; e=23, g=11, T=56,
exclusions 126, reps 4,8,12,16,20,24,28,32 (Branch A mod-4).
No halving log, RESULT, export, or cond2 claim exists for t12
(`drafts/halving_t12*` / `drafts/stoll_q_t12*` absent at check).
Verifier's 3 warnings travel too: {GRH class/units, fieldDisc
large cofactor unresolved, 6 quadpair + 5 divpoly witnesses
exporter-asserted}. A diag/prod PASS upgrades none of these.

Pins (rechecked at writing): driver `drafts/stoll_halving_v7.py`
sha256 `5aacec3d…a7f9` (fixed halve-cert wiring; supersedes
`93922266…a74816`), helper `drafts/stoll_halving_hilbert_fast.gp`
`a5143aeb…da07`, Selmer `drafts/t12_selmer_fast_v3.json`
`b5efe3fd…fb01`. Any sha drift = stop and reprice; toy/calib
rerun is mandatory on a new driver sha.

## 1. Veto status (why NO-GO today, and what lifts it)

- **v6 N=5000: vetoed, permanently for v6.** Gate 0(iii) of
  `drafts/t12_halving_diag_pricing.md` fired when the t11 v6
  escalation diag N=4200 EXIT:4'd saturated a second time
  (hidden loss ≥4194 > ~4060 threshold;
  `drafts/halving_t11_diag_v6_n4200_20261220.log`), and
  `drafts/t12_diag_reprice2.md` deferred t12: the v6
  remaining-tree floor degree-scales to N≈8080, so N=5000
  (budget 4944) was a predictable saturated EXIT:4. That sheet's
  Step 3 is void, not postponed. Do not fall back to v6 diag.
- **v7 does not auto-lift the veto.** v7 deletes the Cantor-
  double amplifier that produced the ≈8080 floor (acceptance =
  Prop. 5.1 certificate (u,v,w,r,s) + quotient/Bézout witnesses,
  residuals certified zero mod 2^T at abs_prec ≥ T,
  `doubling_verified=false`; no double in acceptance or N
  pricing), so the v6 floor is void for v7 — but voiding the
  old floor is not a new price. `drafts/cond2_queue_after_t18.md`
  accordingly lists t12 diag N=5000 as a **vetoed ceiling /
  reference only**: the runnable N is set at Gate-T11 clearance
  from the t11 v7 loss table and must not exceed 5000 without a
  fresh Jason machine-commitment decision. This sheet prices
  exactly at that ceiling, conditional on §3.
- **Gate T11 still blocks.** The t11 stop-and-report (two
  saturated v6 EXIT:4, hidden ≥2073 at N=2100 and ≥4194 at
  N=4200) stands until main/Jason lift it for the one priced
  v7 diag N=4200, and that diag lands a measured Lmax +
  `L_cert`. No `drafts/halving_t11_*_v7*` log exists at check,
  so condition (b) is unmet and t12 inherits no number yet.
  If the t11 v7 diag EXIT:4s saturated: stop, report, t12 veto
  stands, downstream repriced only under the saturated-loss
  rule by a fresh main/Jason decision — never from a censored
  t11 loss, never by leapfrogging to t12.
- **Gate V7 / STATUS gates 1–4: partially landed, audit owed.**
  Gate 1: self-test 17/17 EXIT:0 on the fixed sha
  (`drafts/halving_v7_selftest_fix_20261220.log`, driver
  `5aacec3d…a7f9`). Gate 2: t6 toy/calib N=100 EXIT:0 — but on
  the *pre-fix* sha `93922266…a74816`
  (`drafts/halving_t6_toy_v7_20261220.log`,
  `drafts/halving_t6_calib_v7_20261220.log`); rerun on the fixed
  sha is still owed before gate 2 is clean. Prod-path smoke /
  gate 3 evidence landed since the queue sheet: t6 v7 prod
  regression N=610 retry EXIT:0, RESULT `cond2=1 depth=4 |Y|=4
  N=610/620 stable=1 constancy=mod4 calib=1 GRH=unknown
  isoUsed=0` (`drafts/halving_t6_prod_v7_n610_retry_20261220.log`,
  fixed sha; GRH=unknown is correct for unconditional t6), and
  t8 v7 prod regression N=1280 EXIT:0, same shape
  (`drafts/halving_t8_prod_v7_n1280_20261220.log`). t10 v7 prod
  regression N=1340 was in flight at check (START
  2026-12-20T11:45:25Z, no RESULT/EXIT yet in
  `drafts/halving_t10_prod_v7_n1340_20261220.log`) — not quoted
  as landed. What remains for audit GO: Y/tree-shape/pairing-
  vector identity vs the v6 exports, cert acceptance at every
  node where v6 double acceptance held (disagreement
  fail-closed), and the fixed-sha toy/calib rerun. STATUS.md
  still describes the pre-fix EXIT:4 state; trust the logs.
  Gate 4 (reprice from a fresh diag, §5) cannot be evaluated
  for t12 until this sheet's diag runs — that is its purpose.
- **No iso gate for t12** (isoUsed=0); t16/t17 iso star-defer
  does not affect t12's head-of-queue position
  (`drafts/cond2_queue_after_t18.md` §2, row 1).

## 2. N pricing (overshoot measurement rung, not a bound)

Toy/calib **N=160** = T+104, unchanged from the v6 sheet
(ladder t9 130 / t10 140 / t11 150 / t12 160): v7 changes halve
acceptance, not the toy/calib constructions, and calibration
losses are ≤1 wherever measured. Caps 600s outer /
`--gp-timeout 300` each; calib only if toy EXIT:0, diag only
if calib EXIT:0. Toy/calib PASS says nothing about tree N, but
validates the s=7 export shape at trivial cost; they may run
ahead of the diag only under the same (a) audit gate and main
slot decision — if the slot is contested, t11's diag outranks
them.

Diag **N=5000** (budget 4944), derivation:

- v7-relevant anchors (non-double columns only; every v6 double
  column and both saturated hidden losses are void for v7):
  t11 max measured loss 1465 (rep32 d1 input/pairing), max
  completed half 1374 (rep16 d1), rep32 d1 half unmeasured
  (censored by the v6 double), extrapolated ≈2935 in
  `drafts/t11_v7_diag_pricing.md` §2.2 (half−input increment
  +94/+98 → +377, ×~3.9 — a labelled guess). Degree-scaled to
  t12: 2935·23/21 ≈ 3214. Budget 4944 sits **≈1730 bits above**
  that scaled extrapolation and 4944−1465·23/21 ≈ 3340 above the
  scaled max measured loss — headroom for `L_cert`, depth ≥2
  steps (t11 d1-input steps were +466/+468), s=7/126-exclusion
  tree-shape risk, and a t11→t12 conditioning step.
- First `L_cert` data now exists and is benign at completed
  curves: in the fixed-sha t6/t8 v7 prod logs, max NODE
  `loss_from_N` by stage is halve 503 / verify 503 (t6, N=610)
  and halve 1036 / verify 1036 (t8, N=1280), pairing 508/1044 —
  cert verification has so far cost no loss beyond the half it
  certifies. That supports (does not prove) treating `L_cert`
  as covered by half-loss headroom at t12; the diag must still
  log it per stage (§4).
- N=5000 is the queue ceiling, chosen over e.g. 4200 because
  overshoot is cheap and undershoot burns the slot: t11's v6
  partial trees took ~76s (N=2100) / ~205s (N=4200) against the
  1800s cap, and a saturated t12 EXIT:4 would spend the
  head-of-queue slot re-measuring an undershoot. Rejected
  above: any N>5000 prices a censored anchor and is a new
  Jason machine commitment, not a ladder step. Caps 1800s /
  `--gp-timeout 600` inherited from the t11 v7 diag price;
  caps are ceilings, not predictions; expiry = record +
  diagnose, never silently extend. `--depth-cap 40` is a FAIL
  cap, not a target. One heavy CAS at a time; do not compete
  with a running Selmer/halving/Lean job.

## 3. Veto-lift inequality (mechanical, checked before launch)

Run the §4 diag at N=5000 **only if** the t11 v7 diag landed
RESULT/EXIT:0 (both stability trees) with measured
`L_t11 = max(L_half, L_Q+D0, L_pairing, L_cert)` satisfying

```
ceil10(56 + 1.3 · (23/21) · L_t11) ≤ 5000    ⇔    L_t11 ≤ 3472
```

(the reprice2 §4 formula `N_t12 = ceil10(56 + 1.3·(23/21)·L)`,
floor 5000, evaluated against the ceiling; 1.3 absorbs the
conditioning step + s=7 shape risk). If `L_t11 > 3472`, or the
t11 diag EXIT:4'd / EXIT:124'd / lacks RESULT: **veto stands**,
do not run N=5000 into a known undershoot, and the next sheet
reprices from the measured t11 table (any N>5000 is then an
explicit Jason decision, recorded as such). Record `L_t11`,
its per-stage split, and the inequality evaluation in the diag
START header. Audit GO (condition (a)) and explicit main/Jason
lift (condition (c)) are additionally required; this inequality
alone authorises nothing.

## 4. Exact commands (main agent only; DO NOT RUN until §1/§3 clear)

CLI flags verified against `build_arg_parser` in
`drafts/stoll_halving_v7.py` (`--toy-batch`,
`--calibration-only`, `--t`, `--selmer-json`, `--disk-mod`,
`--disk-residue`, `--disk-reps`, `--N`, `--guard`,
`--depth-cap`, `--branch`, `--sqrt-sign`, `--d0-a`, `--d0-b`,
`--gp-helper`, `--gp-timeout`, `--output`). No `--force`, no
`--allow-partition-union`, no re-selected test elements — the
JSON is echoed verbatim. Never hand-edit cond1. gp is
`/home/hatch/miniforge3/envs/sage/bin/gp`, never bare `gp`.
Re-date filenames if run on a later date; never overwrite an
existing log/export.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
SELMER_JSON=drafts/t12_selmer_fast_v3.json
sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"
# must read 5aacec3d…a7f9 / a5143aeb…da07 / b5efe3fd…fb01, else stop+reprice
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE FAIL: export shape drift; t12 v7 diag not queueable as priced"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 12 and s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"]) == 25 and len(s["sigmaMatrix"][0]) == d["kerDim"] == 7, "s != kerDim=7"
assert s["localDim"] == s["rankAug"] == 25 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"]), "kerSigmaDim/sigmaD0 drift"
assert d["isoUsed"] == 0 and d["depUsed"] == 0 and d["slack"] == 2
print("GATE OK cond1=true s=kerDim=7 kerSigmaDim=0 isoUsed=0 slack=2 GRH-conditional")
EOF
test ! -e drafts/halving_t12_toy_v7_20261220.log
test ! -e drafts/halving_t12_calib_v7_20261220.log
test ! -e drafts/halving_t12_diag_v7_n5000_20261220.log
test ! -e drafts/stoll_q_t12_diag_v7_n5000_export.json

# Step 1 — toy (cap 600s; only after §1(a) audit GO + main slot)
{ echo "START t12 toy v7 $(date -u +%FT%TZ) queue drafts/t12_v7_diag_queue.md GRH-conditional cond1=true s=7"; \
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } \
  > drafts/halving_t12_toy_v7_20261220.log
timeout 600 python3 drafts/stoll_halving_v7.py --toy-batch --t 12 \
  --selmer-json "$SELMER_JSON" --N 160 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t12_toy_v7_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t12_toy_v7_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t12 calib v7 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A GRH-conditional"; \
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } \
  > drafts/halving_t12_calib_v7_20261220.log
timeout 600 python3 drafts/stoll_halving_v7.py --calibration-only --t 12 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 160 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t12_calib_v7_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t12_calib_v7_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0 AND §3
# inequality holds AND main/Jason lifted the veto for this one diag)
{ echo "START t12 DIAGNOSTIC v7 N5000 cap1800 gp-timeout600 $(date -u +%FT%TZ) queue drafts/t12_v7_diag_queue.md no-PASS-claim GRH-conditional cond1=true s=kerDim=7 isoUsed=0"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  echo "VETO-LIFT t11-v7-diag L_t11=<measured> per-stage=<L_half/L_Q+D0/L_pairing/L_cert> ceil10(56+1.3*23/21*L_t11)=<value> <=5000 auditGO=<ref> lift=<ref>"; \
  free -h; \
  sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t12_diag_v7_n5000_20261220.log
timeout 1800 python3 drafts/stoll_halving_v7.py \
  --t 12 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 5000 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t12_diag_v7_n5000_export.json \
  >> drafts/halving_t12_diag_v7_n5000_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t12_diag_v7_n5000_20261220.log
```

Expected shapes (drift = stop; audit GO does not override a
failed rerun):

- Toy preflight `t=12 s=7 kerDim=7 kerSigmaDim=0 rankSigma=7
  sigmaD0_nonzero=1 mode=toy_batch … N=160 floor=56`, RESULT
  `stoll_q_toy t=12 s=7 mu1_zero=1 mu_minus_z_sigmaD0=1
  newton_e=23 newton_f=1 nprimes=1 pass=1`, EXIT:0.
- Calib RESULT `stoll_q_calibration t=12 s=7 y0=4 calib=1
  N=160 newton_e=23 …`, EXIT:0.
- Diag preflight `t=12 s=7 kerDim=7 kerSigmaDim=0 rankSigma=7
  sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=5000
  floor=56 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=56 N=5000 loss_budget=4944`; anything else =
  stop before the tree. `CONFIG/VALIDATION ERROR … cond1 …`
  + EXIT:2 at any step = JSON drifted from the pin: stop,
  quote nothing, return to adjudication; never a cond2 failure.

## 5. Outcomes and gate 4 (prod priced from this diag, never auto-queued)

- **Diag EXIT:0** with RESULT (`stoll_q t=12 s=7 cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=5000/5010 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0`; `GRH=1` is the
  expected token — `GRH=unknown`/`GRH=0` = provenance drift =
  stop, never quote as an upgrade): record Lmax over **both**
  stability trees by stage — `L_half, L_Q+D0, L_pairing,
  L_cert` separately (verify-stage NODE losses), double columns
  absent/void, `doubling_verified=false` in the export — label
  **diag** in every quote, never prod, no cond2 claim from the
  diag alone. Then gate 4 prices prod, as a new sheet +
  main/Jason decision:
  `Np = ceil10(56 + max(L_half, L_Q+D0, L_pairing, L_cert) + 15)`
  (STATUS gate 4 `N ≥ T + max(…)` with the queue's +15 guard),
  stability pair Np/Np+10, Q-verifier ok=1 same slot,
  prod-vs-diag tolerance `Lmax_prod ≤ Lmax_diag + 15`,
  min_abs_prec ≥ T. **v7 prod remains unauthorised** after
  every step above, including a diag EXIT:0. Cond2 alone would
  close neither t12, Branch A, nor H2 (Coleman true-Ann, GRH
  removal via δ≤slack=2 — joint-tightest with t9 — theory
  identification, Lean wiring remain).
- **EXIT:4 again:** precision exhaustion, never a cond2
  failure. Extract hidden loss by the saturated rule (max of
  NODE max, embedded `loss_from_N=` in the deg_w=11=g
  diagnostic, `5000 − abs_prec` for low-abs_prec leading
  coefficients; never NODE max alone, never deg_w<11 rejected-
  candidate losses), record failing rep/depth/path/**stage**
  (a cert-stage saturation is new information about `L_cert`;
  a half-stage one reprices the §2 extrapolation), stop and
  report. No automatic ladder, no +60 bump, no second rung
  in-slot; one escalation rung max, sized by a reprice sheet
  (next N ≥ ceil10(3/2·5000)=7500 or worst reps alone, per the
  saturated rule) under a fresh main/Jason decision — and
  downstream t14/t15 diag prices are repriced before any
  further row runs.
- **Constancy split / EXIT:124 / missing RESULT / stable=0 /
  cert-vs-v6 disagreement at a previously-doubled node:**
  record + diagnose, never export truncated Y, never extend
  caps in-slot, partition-union only under its own priced
  sheet; disagreement is fail-closed for v7 generally and goes
  back to audit.
- **Bookkeeping same turn (main):** RESULT/EXIT verbatim +
  shas + per-stage Lmax/depth/|Y| into STATUS/status sheet,
  GRH-conditional and diag labels travelling with every quoted
  number; rollout/queue t12 cell updated from vetoed-ceiling to
  its landed state. Nothing committed/pushed/submitted without
  Jason approval.

## 6. Guessed vs measured

- Measured: t12 export pins above; t11 non-double losses
  (1465/1374, increments +94/+98/+377, input steps +466/+468);
  fixed-sha self-test 17/17 and t6/t8 v7 prod regressions
  EXIT:0 with verify-stage max loss = half-stage max loss
  (503/1036); pre-fix t6 toy/calib EXIT:0; t10 v7 regression
  in flight, unmeasured.
- Guessed: rep32 t11 half ≈2935 and its degree scaling to
  ≈3214 at t12; `L_cert` staying ≤ half loss at s=7/depth ≥2;
  depth-4/|Y|=4 shape by Branch A analogy; v7 wall-clock at
  N=5000 for two full stability trees; the 1.3 headroom factor
  in §3. Hence N=5000 is an overshoot measurement price at the
  queue ceiling, not a bound: it can still EXIT:4, and §5
  prices that outcome as data + stop, not as a cue to escalate.

## Friction

- Friction: three generations of sheets disagree with landed
  state (STATUS still shows pre-fix v7 EXIT:4 and old sha
  `93922266…a74816`; the cond2 queue sheet says gate V7 FAILED
  while fixed-sha t6/t8 prod regressions have since landed
  EXIT:0; t6 toy/calib PASS is on the pre-fix sha, so gate 2
  looks done but is not clean) — this queue was rebuilt from
  log RESULT/EXIT lines and sha headers, not sheet headlines.
  Rule candidate (repeat from cond2 queue): when a gate log
  lands, stamp the queueing sheet same turn.
- Friction: the exact-N ask collides with the standing veto —
  resolved by pricing N=5000 exactly but conditioning launch on
  audit GO + t11 v7 measured `L_t11 ≤ 3472` + explicit lift,
  with NO-GO/veto-stands in the verdict, §1 and §3 so a skim
  cannot mistake this for a launch authorisation.
- Friction: `L_cert` is now logged (verify stage) on t6/t8 but
  only at completed prod N on benign curves; until the t11 v7
  diag logs it on a conditioning-blow-up curve, every tail
  diag price (t12–t18) remains overshoot-by-analogy. The t11
  diag START header should be required to carry the per-stage
  split so §3's inequality is arithmetic, not archaeology.
