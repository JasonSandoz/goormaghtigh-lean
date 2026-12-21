# t12 v7 diag reprice after t11 — L_t11=3958, inequality FAILS at 5000, exact N=5700 (swarm35 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
reprices; it authorises no run. Main agent owns the serial slot
(one heavy CAS at a time).

**Verdict: the `drafts/t12_v7_diag_queue.md` §3 veto-lift
inequality FAILS on the landed t11 v7 diag, so its N=5000 diag
command is void (known undershoot — do not run it). Applying
that sheet's own reprice formula to the measured loss gives
exactly one diagnostic tree at N=5700 (stability pair 5700/5710,
guard 10, depth-cap 40), toy/calib N=160 unchanged, outer cap
1800s, `--gp-timeout 600`. Because 5700 exceeds the queue's
5000 ceiling, launch additionally requires an explicit Jason
machine-commitment decision for this one diag (recorded in the
START header), plus audit GO and explicit main/Jason veto lift.
Diag = pricing data only, no PASS claim, never quoted as prod;
prod N is priced afterwards from this diag, never auto-queued.**

Labels travelling with every t12 number below, same sentence:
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
sha256 `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`,
helper `drafts/stoll_halving_hilbert_fast.gp`
`a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`,
Selmer `drafts/t12_selmer_fast_v3.json`
`b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`.
Any sha drift = stop and reprice; toy/calib rerun is mandatory
on a new driver sha.

## 1. The landed t11 anchor (measured, not extrapolated)

`drafts/halving_t11_diag_v7_n4200_20261220.log` (START
2026-12-20T11:47:56Z, driver sha as above, GRH-conditional,
diag-not-prod) ends:

```
RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed depth=4 |Y|=4 N=4200/4210 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
```

Per-stage NODE `loss_from_N` maxima over both stability trees
(extracted mechanically from the log):

| stage | max loss | where |
|---|---|---|
| pairing / pairing_result | **3958** | rep32 depth4 `root/D0/D0/D0/D0` coset D0, min_abs_prec 252 |
| halve (role=half) | 3919 | rep32 depth3, min_abs_prec 291 |
| verify (half_cert, `L_cert`) | 3919 | rep32 depth3, residual_min_abs_prec 269 |

So `L_t11 = max(L_half, L_Q+D0, L_pairing, L_cert) = 3958`,
pairing-stage, at the deepest node. Two facts matter for t12:
(i) `L_cert` again costs no loss beyond the half it certifies
(3919 = 3919), now on a conditioning-blow-up curve, not only
benign t6/t8; (ii) the loss is still climbing at depth 4
(rep32 D0 chain: 1465 → 2970 → 3805 → 3958 pairing), i.e. the
pre-diag extrapolation ≈2935 for the rep32 half was low by
~1000 — the queue sheet's guessed anchor is superseded by
measurement. Wall-clock ≈456s (START header to log mtime
11:55:32Z) against the 1800s cap. The t11 RESULT is diag data:
GRH-conditional, Stage-1, not a prod/cond2 row for t11, and it
prices t12 only through §2.

## 2. Inequality evaluation and exact N

Queue §3 veto-lift test, verbatim formula
`N_t12 = ceil10(56 + 1.3·(23/21)·L_t11)`, ceiling 5000:

```
L_t11 = 3958  >  3472        (queue §3 threshold)
ceil10(56 + 1.3·(23/21)·3958) = ceil10(5691.44) = 5700  >  5000
```

**Inequality fails.** Per queue §3's own instruction ("veto
stands, do not run N=5000 into a known undershoot, and the
next sheet reprices from the measured t11 table"), this is
that sheet, and the repriced exact diag price is:

- **Diag N=5700**, loss budget 5700−56 = **5644**, stability
  pair 5700/5710, guard 10, depth-cap 40 (FAIL cap, not target).
- Toy/calib **N=160** unchanged (T+104; v7 changes halve
  acceptance, not toy/calib constructions).
- Caps unchanged from the queue price: toy/calib 600s outer /
  `--gp-timeout 300`; diag **1800s outer / `--gp-timeout 600`**.
  Caps are ceilings, not predictions (t11 diag used ≈456s at
  N=4200/s=4; t12 s=7/126 exclusions at N=5700 has no measured
  wall-clock). Expiry = record + diagnose, never silently
  extend in-slot.

Why not trim the 1.3 factor to fit under 5000: the factor was
pre-registered (queue §3 / reprice2 §4) to absorb the t11→t12
conditioning step + s=7 shape risk, and the t11 measurement
just falsified the optimistic anchor it was applied to
(≈2935 guessed vs 3958 measured, +35%). Cutting 1.3 → ~1.13
post hoc to land at 5000 would spend the head-of-queue slot
on a price chosen to fit a ceiling, not the data; the raw
degree-scaled loss alone is 3958·23/21 ≈ 4335, leaving only
4944−4335 = 609 bits at N=5000 for the conditioning step,
deeper-than-4 tree shape, and s=7 risk combined. Rejected
alternatives, for the record: N=5000 (void, above); any
N in (5000, 5700) (unprincipled interpolation, same Jason
decision needed anyway); N>5700 (prices beyond the formula —
a further Jason commitment, not this sheet). N=5700 is an
overshoot measurement price, not a bound: it can still
EXIT:4, and §4 prices that outcome as data + stop.

Launch gates, all required, none discharged by this sheet:
(a) v7 audit GO on the fixed driver sha (queue §1: fixed-sha
toy/calib rerun, Y/tree-shape/pairing identity vs v6,
cert-vs-double agreement fail-closed); (b) explicit main/Jason
lift of the t12 veto for this one diag; (c) explicit Jason
machine-commitment decision for N=5700 > 5000 ceiling. Record
all three refs in the diag START header (§3). Until then the
veto stands at every N and no t12 tree command may run.
No iso gate for t12 (isoUsed=0).

## 3. Exact commands (main agent only; DO NOT RUN until §2 gates clear)

CLI flags as verified in the queue sheet against
`build_arg_parser` in `drafts/stoll_halving_v7.py`. No
`--force`, no `--allow-partition-union`, no re-selected test
elements — the JSON is echoed verbatim. Never hand-edit cond1.
gp is `/home/hatch/miniforge3/envs/sage/bin/gp`, never bare
`gp`. Re-date filenames if run on a later date; never overwrite
an existing log/export. One heavy CAS at a time; do not compete
with a running Selmer/halving/Lean job.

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
test ! -e drafts/halving_t12_diag_v7_n5700_20261220.log
test ! -e drafts/stoll_q_t12_diag_v7_n5700_export.json

# Step 1 — toy (cap 600s; only after §2(a) audit GO + main slot)
{ echo "START t12 toy v7 $(date -u +%FT%TZ) reprice drafts/t12_v7_diag_reprice_after_t11.md GRH-conditional cond1=true s=7"; \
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

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0 AND
# §2 gates (a) audit GO + (b) veto lift + (c) Jason N=5700 decision)
{ echo "START t12 DIAGNOSTIC v7 N5700 cap1800 gp-timeout600 $(date -u +%FT%TZ) reprice drafts/t12_v7_diag_reprice_after_t11.md no-PASS-claim GRH-conditional cond1=true s=kerDim=7 isoUsed=0"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  echo "REPRICE t11-v7-diag L_t11=3958 per-stage=halve3919/verify3919/pairing3958 ceil10(56+1.3*23/21*3958)=5700 >5000-ceiling auditGO=<ref> lift=<ref> jasonN5700=<ref>"; \
  free -h; \
  sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t12_diag_v7_n5700_20261220.log
timeout 1800 python3 drafts/stoll_halving_v7.py \
  --t 12 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 5700 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t12_diag_v7_n5700_export.json \
  >> drafts/halving_t12_diag_v7_n5700_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t12_diag_v7_n5700_20261220.log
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
  sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=5700
  floor=56 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=56 N=5700 loss_budget=5644`; anything else =
  stop before the tree. `CONFIG/VALIDATION ERROR … cond1 …`
  + EXIT:2 at any step = JSON drifted from the pin: stop,
  quote nothing, return to adjudication; never a cond2 failure.

## 4. Outcomes and gate 4 (prod priced from this diag, never auto-queued)

- **Diag EXIT:0** with RESULT (`stoll_q t=12 s=7 cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=5700/5710 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0`; `GRH=1` is the
  expected token — `GRH=unknown`/`GRH=0` = provenance drift =
  stop, never quote as an upgrade): record Lmax over **both**
  stability trees by stage — `L_half, L_Q+D0, L_pairing,
  L_cert` separately (verify-stage NODE losses), double columns
  absent/void, `doubling_verified=false` in the export — label
  **diag** in every quote, never prod, no cond2 claim from the
  diag alone. Then gate 4 prices prod, as a new sheet +
  main/Jason decision:
  `Np = ceil10(56 + max(L_half, L_Q+D0, L_pairing, L_cert) + 15)`,
  stability pair Np/Np+10, Q-verifier ok=1 same slot,
  prod-vs-diag tolerance `Lmax_prod ≤ Lmax_diag + 15`,
  min_abs_prec ≥ T. **v7 prod remains unauthorised** after
  every step above, including a diag EXIT:0. Cond2 alone would
  close neither t12, Branch A, nor H2 (Coleman true-Ann, GRH
  removal via δ≤slack=2 — joint-tightest with t9 — theory
  identification, Lean wiring remain). Downstream t14/t15 diag
  prices reprice from the t12 loss table before any row runs.
- **EXIT:4 again:** precision exhaustion, never a cond2
  failure. Extract hidden loss by the saturated rule (max of
  NODE max, embedded `loss_from_N=` in the deg_w=11=g
  diagnostic, `5700 − abs_prec` for low-abs_prec leading
  coefficients; never NODE max alone, never deg_w<11 rejected-
  candidate losses), record failing rep/depth/path/**stage**
  (a cert-stage saturation would be first-of-kind information
  about `L_cert`, which has so far never exceeded half loss;
  a pairing-stage one extends the t11 depth-climb pattern),
  stop and report. No automatic ladder, no +60 bump, no second
  rung in-slot; one escalation rung max, sized by a reprice
  sheet (next N ≥ ceil10(3/2·5700)=8550 or worst reps alone,
  per the saturated rule) under a fresh main/Jason decision.
- **Constancy split / EXIT:124 / missing RESULT / stable=0 /
  cert-vs-v6 disagreement at a previously-doubled node:**
  record + diagnose, never export truncated Y, never extend
  caps in-slot, partition-union only under its own priced
  sheet; disagreement is fail-closed for v7 generally and goes
  back to audit.
- **Bookkeeping same turn (main):** RESULT/EXIT verbatim +
  shas + per-stage Lmax/depth/|Y| into STATUS/status sheet,
  GRH-conditional and diag labels travelling with every quoted
  number; queue t12 cell updated from vetoed-ceiling/5000 to
  its landed state, with this sheet as the price of record.
  Nothing committed/pushed/submitted without Jason approval.

## 5. Guessed vs measured

- Measured: t11 v7 diag RESULT/EXIT:0 at N=4200/4210, per-stage
  maxima 3958/3919/3919, rep32 depth-climb, ≈456s wall-clock;
  t12 export pins above; `L_cert` = half loss at t6/t8/t11.
- Guessed: that 1.3× degree-scaling of L_t11 covers t12's
  conditioning step + s=7/126-exclusion shape + any depth>4
  climb; depth-4/|Y|=4 shape by Branch A analogy; v7 wall-clock
  at N=5700/s=7 under the 1800s cap. Hence N=5700 is an
  overshoot measurement price from a pre-registered formula,
  not a bound.

## Friction

- Friction: the queue sheet's §3 was written exactly for this
  branch (inequality fail → reprice sheet), yet its §4 still
  carries a copy-pasteable N=5000 command block that a skim
  could launch into a known undershoot. This sheet voids it in
  the verdict and §2, but the stale block remains live text in
  `drafts/t12_v7_diag_queue.md`. Rule candidate: when a priced
  command is voided by measurement, stamp VOID + superseding
  sheet at the top of the old sheet same turn (main-owned edit;
  this swarm scope is one new file only).
- Friction: `L_t11` had to be extracted by hand from NODE lines
  (no per-stage summary line in the log) — third sheet in a row
  noting this. The extraction is mechanical (stage regex + max)
  and was done that way here; rule candidate stands: driver or
  START/RESULT discipline should emit per-stage loss maxima so
  repricing is arithmetic, not archaeology.
- Friction: the 5000 ceiling and the 1.3 factor were both
  pre-registered, but their interaction was not: measured
  L_t11 landing 14% over threshold forces either a ceiling
  breach (Jason decision, chosen here) or a factor cut (rejected
  §2). Future queue sheets should pre-register which of the two
  yields, so the reprice sheet is transcription, not judgement.
