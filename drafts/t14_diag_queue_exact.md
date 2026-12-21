# t14 diag queue exact — N=6680 estimate, sequential-reprice + Jason-ceiling gates (swarm37 9/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. **This sheet
authorises no run.** Main agent owns the serial slot (one heavy
CAS at a time) and launches detached (§3); Jason owns any
machine-commitment decision past the ceiling in §2.

**Verdict: queue-ready conditional. Toy/calib at N=180, then ONE
diagnostic tree at N=6680 (pair 6680/6690, guard 10, depth-cap
40, cap 1800s, `--gp-timeout 600`) — but 6680 is the
t11-anchored estimate from `drafts/cond2_remaining_queue.md` §3,
not a launch constant: the sequential reprice rule (§2) can only
raise it from the landed t12 diag loss, and any repriced
N > 8000 needs an explicit Jason decision before launch. At
writing the t12 diag retry is still in flight
(`drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`, START
2026-12-20T12:07:55Z, no RESULT/EXIT yet; first attempt died
with no RESULT/EXIT, parent-run-end/unknown, depth-1 partial
loss max seen 674 — censored, prices nothing), so §2 Gate 1 is
currently unmet and nothing here may launch yet. Diag = pricing
data only, no PASS claim, never quoted as prod; prod is priced
afterwards from this diag (§4), never auto-queued.**

Labels with every t14 number, same sentence: **GRH-conditional**
(certifyMode=0/certifyResult=0 in export provenance; certify
unattempted, past cliff), cond1=1 at full basis s=kerDim=6,
kerSigmaDim=0, rankSigma=6, sigmaD0≠0 (weight 4), isoUsed=0,
depUsed=0, kerDimUpper=6, slack=5 (kerDim 6 < threshold 11),
Stage-1/halving diag, not true-Ann; e=27, g=13, T=64,
exclusions 2^6−2=62, reps 4,8,12,16,20,24,28,32 (Branch A
mod-4). Export verifier PASS 0 errors / 3 warnings
(`drafts/t14_v3_verify.log`, VERIFY_EXIT:0; warnings {GRH
class/units, fieldDisc large cofactor, 7 quadpair + 7 divpoly
witnesses exporter-asserted} travel with every quote). No t14
halving log/RESULT/export exists yet. A diag/prod PASS upgrades
none of these labels; GRH removal (δ≤slack=5 for rank-bound,
δ=0/missing-directions for σ/cond2), Coleman true-Ann, theory
identification and Lean wiring remain owed after any prod row.

Pins (rechecked at writing; any drift = stop + reprice, toy/calib
rerun mandatory on a new driver sha):

- driver `drafts/stoll_halving_v7.py` sha256
  `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`
  (same sha as landed t11 v7 diag and in-flight t12 retry)
- helper `drafts/stoll_halving_hilbert_fast.gp`
  `a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`
- Selmer `drafts/t14_selmer_fast_v3.json`
  `c98391f18d8e17e0efadddb762c130e90aa94416f91835960955a7a854dc022a`
  (RESULT `t14_selmer schemaVersion=2 rank=41 kerDim=6
  threshold=11 slack=5 kerDimUpper=6 gate=PASS_threshold …
  sigma_rank=29/29 cond1=1 g0ok=1 isoUsed=0 depUsed=0`,
  `drafts/pari_20261220_t14_selmer_v3.log`, EXIT:0 — this
  supersedes the v6 pricing sheet's Gate A/B framing:
  `drafts/t14_halving_diag_pricing.md` priced N=8000 off t11's
  censored v6 loss behind a veto that the landed t11 v7 diag
  has since discharged; its 8000 survives here only as the
  Jason ceiling reference, its commands/driver are void.)

## 1. The N=6680 estimate (arithmetic, anchor, what it is not)

From `drafts/cond2_remaining_queue.md` §§2–3, one formula, no
per-curve fudge, anchor t11 v7 diag L_t11=3958 (pairing-bound;
halve/verify 3919; RESULT cond2=1 depth=4 |Y|=4 N=4200/4210
stable=1, EXIT:0, Q-verifier ok=1):

```
N_diag(t14) = ceil10( T + 1.3·(e/21)·L_t11 )
            = ceil10( 64 + 1.3·(27/21)·3958 )
            = ceil10( 6679.51 ) = 6680        loss budget 6616
L_hat       = (27/21)·3958 = 5089            (central loss forecast)
Np_hat      = ceil10( 64 + 5089 + 15 ) = 5170 (prod forecast ONLY)
```

Np_hat is lane budgeting; the binding prod rule stays
`Np = ceil10(64 + Lmax_diag + 15)` from t14's own diag (§4).
Toy/calib N=180 = T+116 (queue table; ladder 160 t12 → 180 t14
skipping t13=C13). Caps 600/600/1800s, `--gp-timeout` 300 toy/
calib, 600 tree: ceilings, not predictions (t11 diag ≈456s at
N=4200/s=4; no wall-clock datum at N≥5700 or s≥6 until t12
lands). Any cap increase is a Jason machine-commitment decision
made before launch and recorded in the START header — never an
in-slot extension; expiry = record + diagnose.

Caveats: loss is per-curve conditioning, non-monotone at
t5/t6/t8, so degree scaling is a prior, not a bound; s=6/62
exclusions enter only via the 1.3 headroom; depth assumed 4 as
at every Branch A diag/prod so far — a deeper tree reprices
everything downstream before the next row runs. EXIT:4
saturated is diagnosis, not cond2 failure (§4).

## 2. Gates (all required, in order, else stop)

1. **t12 sequential reprice (binding; currently unmet).** t12
   diag must land RESULT + EXIT:0 (retry log above or a named
   successor; the dead first attempt prices nothing). Main
   extracts per-stage Lmax over both stability trees and
   Lmax_t12 = max(halve, verify/L_cert, pairing). Then

   ```
   N_final = max( 6680, ceil10( 64 + 1.3·(27/23)·Lmax_t12 ) )
   ```

   i.e. 6680 stands iff Lmax_t12 ≤ 4335; above that the larger
   repriced number governs — never trim the 1.3 post hoc to fit
   a ceiling. If t12 EXIT:4s saturated: stop-and-report, no t14
   launch at any N from a censored loss; next step is a t12
   reprice/escalation decision (next N ≥ ceil10(3/2·5700)=8550
   or worst reps alone) by fresh main/Jason decision, and t14
   inherits nothing until a measured Lmax exists. Depth ≠ 4 or
   constancy split at t12 likewise stops this queue for reprice.
   Main also records slot order vs the separately priced t11
   prod (Np=4030/4040, `drafts/t11_prod_price.md`) — this sheet
   does not jump t14 ahead of a main-ordered t11 prod, and diag
   is never relabelled prod for either curve.
2. **Jason ceiling.** The v6 ceiling reference for t14 is 8000
   (`drafts/t14_halving_diag_pricing.md`, retained in
   `cond2_remaining_queue.md` §3). N_final=6680 sits inside it,
   so no new ceiling decision is implied by the estimate — but
   the reprice crosses 8000 iff Lmax_t12 > 5200, and then
   launch requires an explicit Jason machine-commitment
   decision for that exact N_final (plus any cap change),
   recorded as `jasonCeiling=<ref>` in the diag START header
   before the detached launch. Silence/elapsed time/t12 landing
   do not substitute. §3 enforces this mechanically: the launch
   block aborts if N_final > 8000 with JASON_REF unset.
3. **Export/driver pins.** §0 shas match; §3 preflight re-asserts
   cond1=true, s=kerDim=6, localDim=rankAug=29, kerSigmaDim=0,
   sigmaD0≠0, isoUsed=depUsed=0, slack=5, certifyMode/Result=0
   mechanically. Drift = stop, quote nothing, adjudication/
   re-export — never hand-edit cond1, no `--force`, no
   `--allow-partition-union`, test elements echoed verbatim
   from the JSON, never re-selected. No iso gate (isoUsed=0;
   t16/t17 star-defer does not touch t14).
4. **Slot/memory/outputs.** No other heavy GP/Sage/Lean job live
   (one heavy CAS at a time; in particular not while the t12
   retry or any t11 prod runs), `free -h` recorded with
   available ≥ 300Mi (reqFree convention of recent START
   headers) checked before launch, gp is
   `/home/hatch/miniforge3/envs/sage/bin/gp` never bare `gp`,
   `PATH` pinned before sage-env python, every wrapper binary
   `test -x`-checked (no `/usr/bin/time` on this box), all
   output log/export names absent (never overwrite; re-date if
   run after 2026-12-20).

## 3. Exact commands (main agent only, detached; DO NOT RUN until §2 gates clear)

Detached by design: the t12 first attempt died with its parent
run (no RESULT/EXIT), so the whole toy→calib→diag→verify chain
runs under `setsid` + `nohup`, surviving the launching turn;
main polls the logs, never the parent. Main sets `LMAX_T12`
from Gate 1 (and `JASON_REF` only if Gate 2 triggered) — those
two assignments are the only edits; everything else is verbatim.
Chain stops at the first nonzero EXIT; each step appends its own
EXIT line; heartbeat every 60s to the runner log (dead pid + no
EXIT = dead, priced for rerun same turn; live pid + stale mtime
= hung, reported not assumed progressing).

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
test -x "$HOME/miniforge3/envs/sage/bin/gp" && test -x "$(command -v timeout)" \
  && test -x "$(command -v setsid)" && test -x "$(command -v nohup)"
SELMER_JSON=drafts/t14_selmer_fast_v3.json
sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"
# must read 5aacec3d…a7f9 / a5143aeb…da07 / c98391f1…022a, else stop+reprice
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE FAIL: export shape drift; t14 diag not queueable as priced"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 14 and s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"]) == 29 and len(s["sigmaMatrix"][0]) == d["kerDim"] == 6, "s != kerDim=6"
assert s["localDim"] == s["rankAug"] == 29 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"]), "kerSigmaDim/sigmaD0 drift"
assert d["isoUsed"] == 0 and d["depUsed"] == 0 and d["slack"] == 5
assert d["provenance"]["certifyMode"] == 0 and d["provenance"]["certifyResult"] == 0
print("GATE OK cond1=true s=kerDim=6 kerSigmaDim=0 isoUsed=0 slack=5 GRH-conditional")
EOF

# Gate 1+2 arithmetic — main fills LMAX_T12 from the landed t12 diag;
# JASON_REF only on an explicit Jason decision if N_FINAL > 8000.
LMAX_T12=          # e.g. LMAX_T12=4335  (measured, both trees, max of stages)
JASON_REF=         # e.g. JASON_REF=jason-20261220-t14-nXXXX  (Gate 2 only)
N_FINAL=$(python3 -c "
import math,sys
L=float(sys.argv[1]); print(max(6680, math.ceil((64+1.3*(27/23)*L)/10)*10))" "$LMAX_T12") \
  || { echo "GATE FAIL: LMAX_T12 unset/unmeasured; t12 reprice gate unmet"; exit 1; }
if [ "$N_FINAL" -gt 8000 ] && [ -z "$JASON_REF" ]; then
  echo "GATE FAIL: N_FINAL=$N_FINAL > 8000 Jason ceiling; explicit Jason decision required"; exit 1; fi
echo "t14 diag N_FINAL=$N_FINAL (estimate 6680, Lmax_t12=$LMAX_T12, ceiling 8000, jasonRef=${JASON_REF:-not-needed})"
free -h   # available must be >= 300Mi, else stop (Gate 4)
TOY_LOG=drafts/halving_t14_toy_v7_20261220.log
CAL_LOG=drafts/halving_t14_calib_v7_20261220.log
DIAG_LOG=drafts/halving_t14_diag_v7_n${N_FINAL}_20261220.log
DIAG_JSON=drafts/stoll_q_t14_diag_v7_n${N_FINAL}_export.json
VER_LOG=drafts/stoll_q_t14_diag_v7_n${N_FINAL}_verify.log
RUN_LOG=drafts/halving_t14_diag_v7_n${N_FINAL}_runner_20261220.log
for f in "$TOY_LOG" "$CAL_LOG" "$DIAG_LOG" "$DIAG_JSON" "$VER_LOG" "$RUN_LOG"; do
  test ! -e "$f" || { echo "GATE FAIL: $f exists; never overwrite, re-date/retry-name"; exit 1; }; done

# Detached chain: toy (600s) -> calib (600s, toy EXIT:0 only) ->
# diag tree (1800s, calib EXIT:0 only) -> Q-verifier on diag export.
N_FINAL="$N_FINAL" LMAX_T12="$LMAX_T12" JASON_REF="$JASON_REF" \
TOY_LOG="$TOY_LOG" CAL_LOG="$CAL_LOG" DIAG_LOG="$DIAG_LOG" \
DIAG_JSON="$DIAG_JSON" VER_LOG="$VER_LOG" SELMER_JSON="$SELMER_JSON" \
setsid nohup bash -c '
  cd ~/workspace/goormaghtigh-lean || exit 1
  export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
  ( while :; do echo "HEARTBEAT $(date -u +%FT%TZ) pid=$$"; sleep 60; done ) &
  HB=$!; trap "kill $HB 2>/dev/null" EXIT
  { echo "START t14 toy v7 N180 $(date -u +%FT%TZ) pid=$$ reqFree=300Mi queue drafts/t14_diag_queue_exact.md GRH-conditional cond1=true s=kerDim=6 isoUsed=0 diag-not-prod";
    free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$TOY_LOG"
  timeout 600 python3 drafts/stoll_halving_v7.py --toy-batch --t 14 \
    --selmer-json "$SELMER_JSON" --N 180 \
    --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
    --d0-a 0,1 --d0-b 1 >> "$TOY_LOG" 2>&1
  echo "EXIT:$?" >> "$TOY_LOG"; grep -q "^EXIT:0$" "$TOY_LOG" || exit 1
  { echo "START t14 calib v7 N180 $(date -u +%FT%TZ) pid=$$ disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A GRH-conditional cond1=true s=kerDim=6 isoUsed=0 diag-not-prod";
    free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$CAL_LOG"
  timeout 600 python3 drafts/stoll_halving_v7.py --calibration-only --t 14 \
    --selmer-json "$SELMER_JSON" \
    --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
    --N 180 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
    --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
    >> "$CAL_LOG" 2>&1
  echo "EXIT:$?" >> "$CAL_LOG"; grep -q "^EXIT:0$" "$CAL_LOG" || exit 1
  { echo "START t14 DIAGNOSTIC v7 N$N_FINAL cap1800 gp-timeout600 $(date -u +%FT%TZ) pid=$$ reqFree=300Mi queue drafts/t14_diag_queue_exact.md no-PASS-claim GRH-conditional cond1=true s=kerDim=6 isoUsed=0 kerDimUpper=6 slack=5 Stage1-not-trueAnn diag-not-prod";
    echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32";
    echo "REPRICE estimate6680=ceil10(64+1.3*27/21*3958) Lmax_t12=$LMAX_T12 N_FINAL=max(6680,ceil10(64+1.3*27/23*Lmax_t12))=$N_FINAL ceiling8000 jasonRef=${JASON_REF:-not-needed}";
    free -h;
    sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"; } > "$DIAG_LOG"
  timeout 1800 python3 drafts/stoll_halving_v7.py \
    --t 14 --selmer-json "$SELMER_JSON" \
    --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
    --N "$N_FINAL" --guard 10 --depth-cap 40 \
    --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
    --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
    --output "$DIAG_JSON" >> "$DIAG_LOG" 2>&1
  echo "EXIT:$?" >> "$DIAG_LOG"; grep -q "^EXIT:0$" "$DIAG_LOG" || exit 1
  { sha256sum "$DIAG_JSON";
    echo "CMD python3 drafts/stoll_q_verifier.py $DIAG_JSON $SELMER_JSON"; } > "$VER_LOG"
  python3 drafts/stoll_q_verifier.py "$DIAG_JSON" "$SELMER_JSON" >> "$VER_LOG" 2>&1
  echo "VERIFY_EXIT:$?" >> "$VER_LOG"
  echo "CHAIN DONE $(date -u +%FT%TZ)"
' > "$RUN_LOG" 2>&1 < /dev/null &
echo "t14 diag chain detached pid=$! runner=$RUN_LOG diag=$DIAG_LOG N_FINAL=$N_FINAL"
disown
```

Main then polls `$RUN_LOG` heartbeat + step logs (RESULT lines,
not exit codes alone; missing RESULT = failure regardless of
EXIT:0) and records pid/START in the status sheet same turn. If
the chain dies with no EXIT in the active step log, that attempt
is dead — priced for a named retry (`_retry1`, fresh outputs,
PRIOR_ATTEMPT line as in the t12 retry header), never silently
relaunched over the same filenames, and a partial loss seen in
the dead log is censored data, not an Lmax.

Expected shapes (drift = stop; no gate overrides a failed step):

- Toy preflight `t=14 s=6 kerDim=6 kerSigmaDim=0 rankSigma=6
  sigmaD0_nonzero=1 mode=toy_batch … N=180 floor=64`, RESULT
  `stoll_q_toy t=14 s=6 mu1_zero=1 mu_minus_z_sigmaD0=1
  newton_e=27 newton_f=1 nprimes=1 pass=1`, EXIT:0.
- Calib RESULT `stoll_q_calibration t=14 s=6 y0=4 calib=1
  N=180 newton_e=27 …`, EXIT:0.
- Diag preflight `t=14 s=6 kerDim=6 kerSigmaDim=0 rankSigma=6
  sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
  N=<N_FINAL> floor=64 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=64 N=<N_FINAL> loss_budget=<N_FINAL−64>`
  (6616 at the 6680 estimate); anything else = stop before tree.
  `CONFIG/VALIDATION ERROR … cond1 …` + EXIT:2 at any step =
  JSON drifted from the pin: stop, quote nothing, adjudication;
  never a cond2 failure, never answered by editing cond1.

## 4. Outcomes (prod priced from this diag, never auto-queued)

- **Diag EXIT:0** with RESULT `stoll_q t=14 s=6 cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=<N_FINAL>/<N_FINAL+10>
  stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0` (`GRH=1`
  expected token; `GRH=unknown`/`GRH=0` = provenance drift =
  stop, never an upgrade) and Q-verifier `ok=1` in `$VER_LOG`:
  record per-stage Lmax over **both** stability trees
  (halve / verify-L_cert / pairing separately), depth, |Y|,
  shas — label **diag** in every quote, no cond2 claim from the
  diag alone. Then prod is priced as a new sheet + main/Jason
  decision: `Np = ceil10(64 + Lmax_diag + 15)`, pair Np/Np+10,
  cap 1800s each, Q-verifier ok=1 on the prod export in the
  same slot, prod-vs-diag tolerance `Lmax_prod ≤ Lmax_diag+15`,
  `min_abs_prec ≥ T=64`, nodes/depth/vec/stable matching diag.
  Prod cond2 = RESULT cond2=1 stable=1 calib=1 + EXIT:0 +
  verifier ok=1, claimed only with GRH-conditional + s=kerDim=6
  + isoUsed=0 in the same sentence; it closes neither t14,
  Branch A, nor H2 alone (§0 labels). The t15 row then reprices
  from this diag per the sequential rule before it staffs.
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=13=g diagnostic,
  `N_FINAL − abs_prec` for low-abs_prec leading coefficients) —
  never NODE max alone, never deg_w<13 rejected-candidate
  losses. Record failing rep/depth/path/stage, stop-and-report;
  no automatic rerun, no +60 ladder, no widened tolerance/trust
  floor. One escalation rung max, next N ≥ ceil10(3/2·N_FINAL)
  or worst reps alone, sized by a reprice sheet under fresh
  main/Jason decision (it will exceed the 8000 ceiling by
  construction — Jason gate again); no downstream row inherits
  a number from the censored loss.
- **Constancy split** (reps disagree mod 4): stop;
  partition-union only under its own priced sheet/main
  decision, never `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0 / verifier ok=0:**
  record + diagnose; never export truncated Y, never extend
  caps in-slot, never quote the diag as prod to fill the gap.
- **Bookkeeping same turn (main):** RESULT/EXIT verbatim +
  shas + per-stage Lmax/depth/|Y| + N_FINAL derivation
  (Lmax_t12, ceiling/Jason ref) into STATUS/status sheet with
  GRH/diag labels; `cond2_remaining_queue.md` t14 cell updated
  from estimate to landed state. Nothing
  committed/pushed/submitted without Jason approval.

## 5. Guessed vs measured

- Measured: t14 export/cond1/verifier pins (§0), t11 v7 anchor
  L=3958 and its per-stage split, t12 retry in flight with no
  RESULT at writing, dead first t12 attempt (censored partial
  674, prices nothing).
- Guessed: 6680 itself (1.3 × degree-scaled t11 loss), depth-4/
  |Y|=4 shape by Branch A analogy, caps retained at e=27/s=6,
  toy/calib 180 by ladder. The sequential reprice + Jason
  ceiling gates exist precisely so the guess is replaced by the
  t12 measurement before any machine time is committed, and so
  crossing 8000 is Jason's call, not the formula's.

## Friction footer

- Trouble: three t14 prices coexist (v6 N=8000 behind a
  now-discharged veto, queue estimate 6680, repriced N_final
  pending t12) and the t12 diag itself split into a dead
  attempt + detached retry mid-draft, so every gate had to be
  stated against RESULT/EXIT lines and log states, not sheet
  headlines; the 8000 number also had to be demoted from
  "price" to "ceiling reference" explicitly or it would be
  launched by inertia.
- Guess: that max(6680, sequential reprice) is the right floor
  semantics (queue sheet says larger governs on exceedance; it
  does not licence trimming below the table if t12 comes in
  light), and that a single detached chain with in-chain EXIT
  gates is preferable to main launching each step — chosen
  because the t12 parent-run death is the observed failure
  mode, at the cost of main polling logs instead of holding
  the process.
- One rule: every diag queue sheet states estimate, reprice
  formula, ceiling, and the exact L_prev thresholds that keep /
  raise / Jason-gate the number (here Lmax_t12 ≤4335 / ≤5200 /
  >5200) in the verdict block, so launch is substitution into
  pre-registered gates, never a fresh judgement call in-slot.
