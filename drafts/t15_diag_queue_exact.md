# t15 diag queue exact — N=3460, main-held launch block (H2 swarm43 7/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted without Jason approval.
**Planning only; this sheet authorises no run.** Main agent owns
the serial slot and launches §3 main-held foreground (one heavy
CAS at a time); Jason owns any cap/N increase. Source ordering:
`drafts/next_slots_after_t14diag.md` §2 (t15 diag N=3460 first,
then L1, then t11 prod).

**Verdict: queue-ready conditional on the §2 gates — toy+calib at
N=190, then ONE diagnostic tree at N=3460 (stability pair
3460/3470, guard 10, depth-cap 40, cap 1800s, `--gp-timeout 600`),
then Q-verifier on the diag export, all in one main-held
foreground chain (§3) stopping at the first nonzero EXIT. Diag =
pricing data only, no PASS/cond2 claim, never quoted as prod;
prod is priced afterwards from t15's own Lmax (§4), never
auto-queued. Stale prices N=7180 (t11-anchored table,
`cond2_remaining_queue.md` §3) and N=9000
(`t15_halving_diag_pricing.md`, veto-era) must not be launched:
on the t14 pair (>1800s cap-expired @6680, ≤694s @2800) either
cap-expires before measuring anything.**

Labels with every t15 number, same sentence: **GRH-conditional**
(certifyMode=0/certifyResult=0; certify unattempted),
cond1=1 at full basis s=kerDim=5, kerSigmaDim=0, rankSigma=5,
sigmaD0≠0, isoUsed=0, depUsed=0, kerDimUpper=5, slack=7
(kerDim 5 < threshold 12), Stage-1/halving diag, not true-Ann;
e=29, g=14, T=68, exclusions 2^5−2=30, reps 4,8,12,16,20,24,28,32
(Branch A mod-4), depth 4 assumed (measurement, not claim).
"t15 norm-audit owed" travels with t15 quotes until the §2
Gate-2 landing discharge is recorded. A diag/prod PASS upgrades
none of these labels; GRH removal, Coleman true-Ann, theory
identification and Lean wiring remain owed after any prod row.

## 0. Verified from disk at writing (not invented)

- Selmer export `drafts/t15_selmer_fast_v3.json`, sha256
  `ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3`
  (68306 bytes): t=15, branch A, genus 14, degree 29,
  threshold 12, kerDim=5, ambientDim=38, localRows=38, slack=7,
  isoUsed=0, depUsed=0, kerDimUpper=5, gate=PASS_threshold,
  Md0ok=1, kerEqD0=0, d0Coords=[0,1,1,1,1], clgpOrder=1,
  fuCount=14; stollSigma localDim=rankAug=31, complete=true,
  kerSigmaDim=0, cond1=true, sigmaMatrix 31×5, sigmaD0≠0;
  provenance certifyMode=0, certifyResult=0, script
  `drafts/t15_selmer_fast_v3.gp` sha256 `8e57939c…43cb`.
- Export log `drafts/pari_20261220_t15_selmer_v3.log`: RESULT
  `t15_selmer schemaVersion=2 rank=33 kerDim=5 threshold=12
  slack=7 kerDimUpper=5 gate=PASS_threshold Md0ok=1 kerEqD0=0
  certOk=1 certifyMode=0 certifyResult=0 sigma_rank=31/31
  cond1=1 g0ok=1 isoUsed=0 depUsed=0 clgp=[1, [], []]`, EXIT:0.
  Verifier `drafts/t15_v3_verify.log`: PASS (0 errors,
  3 warnings {GRH class/units, fieldDisc large cofactor,
  6 quadpair + 6 divpoly witnesses exporter-asserted}),
  VERIFY_EXIT:0. Warnings travel with every quote.
- Driver/helper/verifier pins (rechecked at writing; any drift =
  stop + reprice, toy/calib rerun mandatory on a new driver sha):
  driver `drafts/stoll_halving_v7.py`
  `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`;
  helper `drafts/stoll_halving_hilbert_fast.gp`
  `a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`;
  Q-verifier `drafts/stoll_q_verifier.py`
  `0f864e91596c1e99991647815ce8f467d81431b734a0db10f331dc8a031e97ee`.
  Driver/helper shas match the landed t14 diag/prod START headers.
- No t15 halving log/export exists yet (no `halving_t15_*` /
  `stoll_q_t15_*` on disk); §3 output names are absent at writing.
- **Gap flagged, not filled:** norm-audit landing discharge is
  not recorded on disk. Generation half is discharged (corrected
  normTest in the v3 exporter; export-log START header says
  "norm-audit corrected"), but `cond2_remaining_queue.md` §3 /
  `next_slots_after_t14diag.md` §2 require the landing discharge
  recorded in the diag START header. §3 therefore aborts unless
  main sets `NORM_AUDIT_REF` to that record; this sheet does not
  invent the reference or declare the star discharged.
- Predecessor state has moved since the ordering sheet: t14 prod
  retry1 has landed clean — RESULT cond2=1, EXIT:0
  (`drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`),
  Q-verifier ok=1 VERIFY_EXIT:0
  (`drafts/stoll_q_t14_prod_v7_verify_20261220.log`), benign loss
  gate met (Lmax_prod=2425 ≤ Lmax_diag+15=2441, minprec=95≥64,
  Y equal; main NOTE in the prod log). That is the clean branch
  of `next_slots_after_t14diag.md` §5, so t15 diag is next.
  GRH-conditional, Stage1-not-trueAnn in every t14 quote.

## 1. The N=3460 price (arithmetic, anchor, what it is not)

Sequential reprice rule (`cond2_remaining_queue.md` §2) off the
most recent measured diag, t14 Lmax=2426 @N=2800 (retry1 RESULT
cond2=1 depth=4 |Y|=4 stable=1, EXIT:0, Q-verifier ok=1):

```
N_diag(t15) = ceil10(T15 + 1.3·(e15/e14)·Lmax_t14)
            = ceil10(68 + 1.3·(29/27)·2426)
            = ceil10(3455.4) = 3460     loss budget 3460−68 = 3392
L̂(t15)      = (29/27)·2426 ≈ 2606
Np̂          = ceil10(68 + 2606 + 15) = 2690   (prod forecast ONLY)
```

Np̂ is lane budgeting; the binding prod rule stays
`Np = ceil10(68 + Lmax_diag + 15)` from t15's own diag (§4).
Toy/calib N=190 = T+122 (ladder …160 t12 → 180 t14 → 190 t15).
Caps: toy/calib 600s with `--gp-timeout 300`, diag 1800s with
`--gp-timeout 600` — ceilings, not predictions. Wall estimate
~950–1150s tree+export, slot budget 20 min incl. toy/calib
(~10–25s each by ladder precedent) and ~1s verifier
(`next_slots_after_t14diag.md` §2). Any cap/N increase is a
Jason machine-commitment decision made before launch and
recorded in the START header — never an in-slot extension;
expiry = record + diagnose.

Risk, stated plainly: budget 3392 is 1.30× the degree-scaled t14
loss but below t11's measured Lmax=3958. If t15 conditioning is
t11-like, the diag EXIT:4s saturated — a diagnosis, not a cond2
failure (§4). Do not pre-empt by inflating N toward 4200+: that
trades a possible cheap EXIT:4 for a near-certain cap-tail burn.
The 1.3 factor is the agreed headroom; no post-hoc trim/pad.

## 2. Gates (all required, in order, else stop)

1. **Slot/order.** t14 prod retry1 clean branch (§0) stands; no
   other heavy GP/Sage/Lean job live (one heavy CAS at a time);
   main hold ≥~25 min for the full slot main-held foreground —
   detached/parent-run death is the documented failure mode
   (t14 prod attempt1, t12 deaths), so no `setsid`/`nohup`
   detachment and no launching from a turn that may end mid-tree.
   If the hold fragments below that, defer t15 (t11 prod filler
   per `next_slots_after_t14diag.md` §1) rather than detach.
2. **Norm-audit landing discharge.** Main records it and sets
   `NORM_AUDIT_REF` (§0 gap) before launch; §3 aborts if unset
   and echoes it into every START header. Silence/elapsed time/
   the corrected-normTest generation half do not substitute.
3. **Export/driver pins.** §0 shas match; §3 preflight re-asserts
   cond1=true, s=kerDim=5, localDim=rankAug=31, kerSigmaDim=0,
   sigmaD0≠0, isoUsed=depUsed=0, slack=7, kerDimUpper=5,
   certifyMode/Result=0 mechanically. Drift = stop, quote
   nothing, adjudication/re-export — never hand-edit cond1, no
   `--force`, no `--allow-partition-union`, test elements echoed
   verbatim from the JSON, never re-selected. No iso gate
   (isoUsed=0; t16/t17 star-defer does not touch t15).
4. **Memory/outputs/binaries.** memGate: available ≥300Mi
   checked before toy and again before the diag tree (the §3
   block enforces both; record avail in START headers), gp is
   `/home/hatch/miniforge3/envs/sage/bin/gp` never bare `gp`,
   `PATH` pinned before sage-env python, every wrapper binary
   `test -x`-checked (no `/usr/bin/time` on this box), all
   output log/export names absent (never overwrite; re-date if
   run after 2026-12-20, retry-name if a prior attempt died).
5. **Benign loss gate pre-registered** (for the future prod, and
   recorded in the diag START header so it cannot be renegotiated
   after seeing Lmax): prod acceptance is
   `Lmax_prod ≤ Lmax_diag+15`, `min_abs_prec ≥ T=68` at every
   consumed node, Y/depth equal to diag, Q-verifier ok=1 on the
   prod export — never exact per-depth loss equality, which the
   t12 reconciliation (`drafts/t12_loss_shift_reconcile.md`)
   proved is not how tracked precision behaves across N
   (t14 landed 2425 vs diag 2426 under exactly this gate).
   A shift beyond tolerance or a Y change at prod = stop, quote
   neither run as prod, diagnose before any further CAS slot.

## 3. Exact launch block (main agent only, foreground; DO NOT RUN until §2 gates clear)

Main sets only `NORM_AUDIT_REF` (Gate 2); everything else is
verbatim. The chain runs in the foreground of the main-held
slot, stops at the first nonzero EXIT, and each step appends
its own EXIT line. Poll RESULT lines, not exit codes alone;
missing RESULT = failure regardless of EXIT:0.

```sh
cd ~/workspace/goormaghtigh-lean || exit 1
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
test -x "$HOME/miniforge3/envs/sage/bin/gp" && test -x "$(command -v timeout)" \
  || { echo "GATE FAIL: gp/timeout not executable"; exit 1; }
NORM_AUDIT_REF=   # Gate 2: main fills the landing-discharge record ref; unset = abort below
[ -n "$NORM_AUDIT_REF" ] || { echo "GATE FAIL: norm-audit landing discharge unrecorded (t15 norm-audit owed); not queueable"; exit 1; }
SELMER_JSON=drafts/t15_selmer_fast_v3.json
sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp \
  drafts/stoll_q_verifier.py "$SELMER_JSON"
# must read 5aacec3d…a7f9 / a5143aeb…da07 / 0f864e91…7ee / ab734961…c3, else stop+reprice
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE FAIL: export shape drift; t15 diag not queueable as priced"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 15 and d["branch"] == "A" and d["degree"] == 29
assert s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"]) == 31 and len(s["sigmaMatrix"][0]) == d["kerDim"] == 5, "s != kerDim=5"
assert s["localDim"] == s["rankAug"] == 31 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"]), "kerSigmaDim/sigmaD0 drift"
assert d["isoUsed"] == 0 and d["depUsed"] == 0 and d["slack"] == 7 and d["kerDimUpper"] == 5
assert d["threshold"] == 12 and d["gate"] == "PASS_threshold" and d["Md0ok"] == 1
assert d["provenance"]["certifyMode"] == 0 and d["provenance"]["certifyResult"] == 0
print("GATE OK cond1=true s=kerDim=5 kerSigmaDim=0 isoUsed=0 slack=7 GRH-conditional")
EOF
memgate() {  # memGate: available >= 300Mi, else stop (Gate 4)
  avail_kib=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
  echo "memGate avail=$((avail_kib/1024))Mi reqFree=300Mi"
  [ "$avail_kib" -ge 307200 ] || { echo "GATE FAIL: memGate avail < 300Mi"; return 1; }
}
TOY_LOG=drafts/halving_t15_toy_v7_20261220.log
CAL_LOG=drafts/halving_t15_calib_v7_20261220.log
DIAG_LOG=drafts/halving_t15_diag_v7_n3460_20261220.log
DIAG_JSON=drafts/stoll_q_t15_diag_v7_n3460_export.json
VER_LOG=drafts/stoll_q_t15_diag_v7_n3460_verify.log
for f in "$TOY_LOG" "$CAL_LOG" "$DIAG_LOG" "$DIAG_JSON" "$VER_LOG"; do
  test ! -e "$f" || { echo "GATE FAIL: $f exists; never overwrite, re-date/retry-name"; exit 1; }; done
memgate || exit 1

# Step 1 — toy, N=190, cap600/gp-timeout300 (only after all gates above)
{ echo "START t15 toy v7 N190 cap600 gp-timeout300 $(date -u +%FT%TZ) IN-RUN main-held reqFree=300Mi queue=drafts/t15_diag_queue_exact.md GRH-conditional cond1=true s=kerDim=5 isoUsed=0 normAudit=$NORM_AUDIT_REF diag-not-prod";
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$TOY_LOG"
timeout 600 python3 drafts/stoll_halving_v7.py --toy-batch --t 15 \
  --selmer-json "$SELMER_JSON" --N 190 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 >> "$TOY_LOG" 2>&1
echo "EXIT:$?" >> "$TOY_LOG"; grep -q "^EXIT:0$" "$TOY_LOG" || exit 1

# Step 2 — calibration, N=190, cap600/gp-timeout300 (toy EXIT:0 only)
{ echo "START t15 calib v7 N190 cap600 gp-timeout300 $(date -u +%FT%TZ) IN-RUN main-held disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A GRH-conditional cond1=true s=kerDim=5 isoUsed=0 normAudit=$NORM_AUDIT_REF diag-not-prod";
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$CAL_LOG"
timeout 600 python3 drafts/stoll_halving_v7.py --calibration-only --t 15 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 190 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> "$CAL_LOG" 2>&1
echo "EXIT:$?" >> "$CAL_LOG"; grep -q "^EXIT:0$" "$CAL_LOG" || exit 1

# Step 3 — diagnostic tree, N=3460/3470, cap1800/gp-timeout600 (calib EXIT:0 only)
memgate || exit 1
{ echo "START t15 DIAGNOSTIC v7 N3460 cap1800 gp-timeout600 $(date -u +%FT%TZ) IN-RUN main-held reqFree=300Mi queue=drafts/t15_diag_queue_exact.md no-PASS-claim GRH-conditional cond1=true s=kerDim=5 isoUsed=0 kerDimUpper=5 slack=7 Stage1-not-trueAnn normAudit=$NORM_AUDIT_REF diag-not-prod loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=68-Yequal";
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32";
  echo "REPRICE N3460=ceil10(68+1.3*29/27*2426) anchor=t14-diag-Lmax2426@N2800 supersedes=7180,9000 budget=3392";
  free -h;
  sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"; } > "$DIAG_LOG"
timeout 1800 python3 drafts/stoll_halving_v7.py \
  --t 15 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 3460 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output "$DIAG_JSON" >> "$DIAG_LOG" 2>&1
echo "EXIT:$?" >> "$DIAG_LOG"; grep -q "^EXIT:0$" "$DIAG_LOG" || exit 1

# Step 4 — Q-verifier chain on the diag export (diag EXIT:0 only)
{ echo "START t15 diag Q-verifier $(date -u +%FT%TZ) GRH-conditional diag-not-prod";
  sha256sum "$DIAG_JSON" drafts/stoll_q_verifier.py "$SELMER_JSON";
  echo "CMD python3 drafts/stoll_q_verifier.py $DIAG_JSON $SELMER_JSON"; } > "$VER_LOG"
python3 drafts/stoll_q_verifier.py "$DIAG_JSON" "$SELMER_JSON" >> "$VER_LOG" 2>&1
echo "VERIFY_EXIT:$?" >> "$VER_LOG"
grep -q "ok=1" "$VER_LOG" && grep -q "^VERIFY_EXIT:0$" "$VER_LOG" \
  || { echo "GATE FAIL: Q-verifier not ok=1/VERIFY_EXIT:0; diag not landed"; exit 1; }
echo "CHAIN DONE $(date -u +%FT%TZ) diag=$DIAG_LOG export=$DIAG_JSON verify=$VER_LOG"
```

Expected shapes (drift = stop; no gate overrides a failed step):

- Toy preflight `t=15 s=5 kerDim=5 kerSigmaDim=0 rankSigma=5
  sigmaD0_nonzero=1 mode=toy_batch … N=190 floor=68`, RESULT
  `stoll_q_toy t=15 s=5 mu1_zero=1 mu_minus_z_sigmaD0=1
  newton_e=29 newton_f=1 nprimes=1 pass=1`, EXIT:0.
- Calib RESULT `stoll_q_calibration t=15 s=5 y0=4 calib=1
  N=190 newton_e=29 …`, EXIT:0.
- Diag preflight `t=15 s=5 kerDim=5 kerSigmaDim=0 rankSigma=5
  sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=3460
  floor=68 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=68 N=3460 loss_budget=3392`; anything else =
  stop before tree. `CONFIG/VALIDATION ERROR … cond1 …` +
  EXIT:2 at any step = JSON drifted from the pin: stop, quote
  nothing, adjudication; never a cond2 failure, never answered
  by editing cond1.

If the chain dies with no EXIT in the active step log, that
attempt is dead — priced for a named retry (`_retry1`, fresh
outputs, PRIOR_ATTEMPT line), never silently relaunched over
the same filenames, and a partial loss in the dead log is
censored data, not an Lmax.

## 4. Outcomes (prod priced from this diag, never auto-queued)

- **Diag EXIT:0** with RESULT `stoll_q t=15 s=5 cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=3460/3470 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0` (`GRH=1` expected
  token; `GRH=unknown`/`GRH=0` = provenance drift = stop, never
  an upgrade) and Q-verifier `ok=1` + VERIFY_EXIT:0 in
  `$VER_LOG`: record per-stage/per-depth Lmax over **both**
  stability trees (halve / verify-L_cert / pairing separately),
  depth, |Y|, min_abs_prec, shas — label **diag** in every
  quote, no cond2 claim from the diag alone. Then prod is priced
  as a new sheet + main/Jason decision:
  `Np = ceil10(68 + Lmax_diag + 15)`, pair Np/Np+10, cap 1800s,
  gp-timeout 600, Q-verifier ok=1 on the prod export in the same
  slot, accepted only under the §2 Gate-5 benign loss gate
  (`Lmax_prod ≤ Lmax_diag+15`, `min_abs_prec ≥ 68`, Y/depth
  equal to diag). Prod cond2 = RESULT cond2=1 stable=1 calib=1
  + EXIT:0 + verifier ok=1, claimed only with GRH-conditional +
  s=kerDim=5 + isoUsed=0 in the same sentence; it closes neither
  t15, Branch A, nor H2 alone (§0 labels). A landed t15 diag
  also re-anchors t16–t18 via the sequential rule — their table
  N values (7670/8170/8660) must not be launched as written.
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=14=g diagnostic,
  `3460 − abs_prec` for low-abs_prec leading coefficients) —
  never NODE max alone, never deg_w<14 rejected-candidate
  losses. Record failing rep/depth/path/stage, stop-and-report;
  no automatic rerun, no +60 ladder, no widened tolerance/trust
  floor. Retry pricing N ≥ ceil10(3/2·3460)=5190 wall-scales to
  ~1750–2400s off the t14 anchor (at/over cap), so a saturated
  t15 is a genuine fork — cap decision (Jason) vs worst-reps-only
  vs structural-loss diagnosis — under a fresh reprice sheet;
  no downstream row inherits a number from the censored loss.
- **Constancy split** (reps disagree mod 4): stop;
  partition-union only under its own priced sheet/main decision,
  never `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0 / verifier ok=0:**
  record + diagnose; never export truncated Y, never extend
  caps in-slot, never quote the diag as prod to fill the gap.
- **Bookkeeping same turn (main):** RESULT/EXIT verbatim + shas
  + per-stage Lmax/depth/|Y| + norm-audit ref into STATUS/status
  sheet with GRH/diag labels; `cond2_remaining_queue.md` t15
  cell updated from stale 7180 to landed state, t16–t18 flagged
  stale pending reprice. Nothing committed/pushed/submitted
  without Jason approval.

## 5. Guessed vs measured

- Measured: t15 export/cond1/verifier pins (§0), t14 diag
  Lmax=2426 and prod benign-gate landing (2425), t14 walls
  (>1800s@6680, ≤694s@2800 diag, ~681s@2510 prod).
- Guessed: 3460 itself (1.3 × degree-scaled t14 loss), wall band
  ~950–1150s (exponent censored from below by t14 attempt1),
  depth-4 shape by Branch A analogy, toy/calib 190 by ladder.
  The EXIT:4 contingency (§4) is priced, not quantified: t15
  conditioning t11-like vs t12/t14-like is unknown until measured.

## Friction footer

- Slowed by: three generations of t15 price on disk (9000
  veto-era, 7180 t11-anchored, 3460 sequential-rule) with the
  older two unmarked as superseded in their own sheets, plus the
  norm-audit star split across sheets (generation half discharged
  in the exporter, landing discharge recorded nowhere) — the
  launch block has to abort on an unset ref rather than quote a
  discharge that does not exist; also predecessor state moved
  mid-swarm (t14 prod retry1 landed clean after the ordering
  sheet was written), so §0 re-verifies it from the log NOTE
  instead of branching on the sheet's §5.
- Guessed: wall band and depth-4 shape (above); that main-held
  foreground for the whole toy→calib→diag→verify chain is the
  right hold shape vs the t14 sheet's detached chain — chosen
  because the ordering sheet and the landed t14 prod both say
  main-held, and parent-run death is the observed failure mode,
  at the cost of main holding the slot for the full ~20 min.
- Rule that would help: when a diag lands, the same main turn
  appends `REPRICE next=<curve> N=<sequential-rule value>
  supersedes=<old N> in <sheet>` to the diag log tail and marks
  the superseded price in its own sheet; and every star
  (norm-audit/iso) gets a single landing-discharge line in the
  export verify log, so queue sheets stop aborting on refs that
  live only as prose requirements in other sheets.
