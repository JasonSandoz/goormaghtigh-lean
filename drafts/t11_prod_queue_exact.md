# t11 prod queue exact — Np=4030/4040 detached, main-only (swarm37 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Source price:
`drafts/t11_prod_price.md` (Np=ceil10(52+3958+15)=4030, pair
4030/4040). This sheet is the exact launch queue; it does not
authorise the run — main/Jason do, in a free heavy-CAS slot.

Labels travelling with every t11 number: **GRH-conditional**
(certify EXIT:124 @900s on record; driver prints `GRH=1`),
Stage-1/halving, not true-Ann; t=11, s=kerDim=4, kerSigmaDim=0,
rankSigma=4, sigmaD0≠0, isoUsed=0, T=52, e=21, g=10,
reps 4,8,12,16,20,24,28,32, disk y≡0 mod 4, constancy mod4,
halve acceptance driver-trust (cert witnesses unexported).

## 0. Gate state at writing (recheck at launch minute)

- **Verifier gate (§3 of price sheet) now CLEARED, superseding
  the price sheet's ok=0:** `drafts/stoll_q_t11_diag_v7_verify2.log`
  reads `RESULT stoll_q_verifier t=11 s=4 rankSigma=4 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1`, `VERIFY_EXIT:0`, on
  diag export sha256
  `cf035121300514f4bd88e1df6e02ffea0c21c27fc50d471e014a226f4a3d1541`;
  verifier self-test `drafts/stoll_q_verifier_selftest_v7_verify2.log`
  PASS failures=0. The old ok=0 log stays as stale-rule record;
  never overwrite either. Diag remains diag-labelled forever —
  verifier ok=1 upgrades verification, not rung.
- **Slot occupied at writing:** t12 diag v7 N=5700 retry1 detached
  RUNNING (START 2026-12-20T12:07:55Z, avail339 memGate=PASS,
  `drafts/halving_t12_diag_v7_n5700_retry1_20261220.log`, no
  RESULT/EXIT yet). **Do not launch t11 prod until that log has
  EXIT and no other heavy CAS is live** (one heavy CAS at a time).
  Queue position is main's call; this sheet only fixes the
  command once the slot is free.
- **Pins (rechecked at writing, recheck in §1):** driver
  `drafts/stoll_halving_v7.py` sha256
  `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`,
  helper `drafts/stoll_halving_hilbert_fast.gp` sha256
  `a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`,
  Selmer `drafts/t11_selmer_fast_v3.json` sha256
  `dc21cc7ac8979ef301b30c9f324f7c2441ebd6c2517b4b7ba121d596dc66bc28`,
  verifier `drafts/stoll_q_verifier.py` sha256
  `0f864e91596c1e99991647815ce8f467d81431b734a0db10f331dc8a031e97ee`
  (verifier sha may differ only if main records why; driver/
  helper/Selmer drift = stop, toy/calib rerun + reprice decision,
  never silent prod on new code).
- **Outputs absent at writing:** `drafts/stoll_q_t11_export.json`
  and `drafts/halving_t11_prod_v7_n4030_20261220.log` do not
  exist. Re-date the log if launched on a later date (and the
  verify log in §3 likewise); never overwrite an existing
  log/export, no `--force`, no `--allow-partition-union`, no
  tolerance/trust-floor widening, no resume from diag.

## 1. Foreground preflight (main only; all must pass, else stop)

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print /home/hatch/miniforge3/envs/sage/bin/gp
sha256sum drafts/stoll_halving_v7.py \
  drafts/stoll_halving_hilbert_fast.gp \
  drafts/t11_selmer_fast_v3.json drafts/stoll_q_verifier.py
# must read 5aacec3d…a7f9 / a5143aeb…da07 / dc21cc7a…bc28 /
# 0f864e91…ee97ee (full hashes §0), else stop
grep -E '^RESULT stoll_q_verifier .* ok=1$|^VERIFY_EXIT:0$' \
  drafts/stoll_q_t11_diag_v7_verify2.log
# both lines required (verifier gate); missing = do not launch
tail -n 3 drafts/halving_t12_diag_v7_n5700_retry1_20261220.log
pgrep -af 'stoll_halving_v7|/bin/gp' || true
# t12 retry1 log must show EXIT:<n> AND pgrep must show no live
# heavy CAS (driver or gp); otherwise wait — do not double-queue
test ! -e drafts/halving_t11_prod_v7_n4030_20261220.log
test ! -e drafts/stoll_q_t11_export.json
test ! -e drafts/stoll_q_t11_prod_v7_verify_20261220.log
free -h; grep -E 'MemAvailable|SwapFree' /proc/meminfo
# advisory only — the binding avail memGate is inside the
# detached wrapper (§2), evaluated at launch minute
```

CLI parity: flags below verified against `build_arg_parser` in
`drafts/stoll_halving_v7.py` (`--t --selmer-json --disk-mod
--disk-residue --disk-reps --N --guard --depth-cap --branch
--sqrt-sign --d0-a --d0-b --gp-helper --gp-timeout --output`);
invocation = diag invocation with only N, output, log, START
header changed. Do not invent flags.

## 2. Detached launch (main only; paste as one block)

Detached (`setsid` + `nohup`, stdin closed) so a parent-run end
cannot kill the tree mid-flight (t12 attempt1 died exactly that
way: no RESULT/EXIT). The wrapper itself enforces the avail
memGate — MemAvailable ≥ 300 MiB (reqFree=300Mi precedent) read
from `/proc/meminfo` at launch minute, **available, not free** —
and refuses (EXIT:99 in-log, driver never started) below it.
Caps unchanged: outer `timeout 1800`, `--gp-timeout 600`,
depth-cap 40, guard 10. No escalation ladder: any non-zero EXIT,
constancy split, stable=0, or missing RESULT = record + diagnose
+ stop; further rungs are a fresh main/Jason decision, caps
never silently extended.

```sh
cd ~/workspace/goormaghtigh-lean
setsid nohup bash -c '
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
LOG=drafts/halving_t11_prod_v7_n4030_20261220.log
AVAIL_MI=$(awk "/^MemAvailable:/{printf \"%d\", \$2/1024}" /proc/meminfo)
if [ "$AVAIL_MI" -ge 300 ]; then GATE=PASS; else GATE=FAIL; fi
{
  echo "START t11 prod v7 N4030 $(date -u +%FT%TZ) gp=$HOME/miniforge3/envs/sage/bin/gp pid=$$ reqFree=300Mi avail=${AVAIL_MI}Mi memGate=$GATE GRH-conditional cap1800 gp-timeout600 queue=drafts/t11_prod_queue_exact.md price=drafts/t11_prod_price.md"
  free -h
  grep -E "MemAvailable|SwapFree" /proc/meminfo
  sha256sum drafts/stoll_halving_v7.py \
    drafts/stoll_halving_hilbert_fast.gp \
    drafts/t11_selmer_fast_v3.json
} > "$LOG"
if [ "$GATE" != PASS ]; then
  echo "REFUSE memGate avail=${AVAIL_MI}Mi reqFree=300Mi driver-not-started" >> "$LOG"
  echo "EXIT:99" >> "$LOG"
  exit 99
fi
timeout 1800 python3 drafts/stoll_halving_v7.py \
  --t 11 --selmer-json drafts/t11_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 4030 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t11_export.json \
  >> "$LOG" 2>&1
echo "EXIT:$?" >> "$LOG"
' > /dev/null 2>&1 < /dev/null &
echo "detached wrapper pid $!"
sleep 20
head -n 10 drafts/halving_t11_prod_v7_n4030_20261220.log
```

Launch-minute checks on that head (any mismatch = record + stop,
do not relaunch in-slot): START line carries `avail=<n>Mi
memGate=PASS` with n≥300 and the three §0 shas; preflight reads
exactly `stoll_q preflight t=11 s=4 kerDim=4 kerSigmaDim=0
rankSigma=4 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
N=4030 floor=52 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
`stoll_q trust_floor T=52 N=4030 loss_budget=3978`. A
`memGate=FAIL`/`EXIT:99` log is a refusal, not a failed prod:
re-date/retry only when avail recovers, under main's slot call,
with a fresh log name (never overwrite the refusal log).

While running: quote only as "t11 prod v7 N=4030/4040 detached
running, GRH-conditional, no RESULT yet". Poll the log tail, not
the process tree, for completion (`EXIT:` line); diag wall was
~456s runtime at N=4200, prod is a fresh tree — no wall-clock
promise under the 1800s cap.

## 3. Acceptance gates (all required; same slot, main only)

Only after `EXIT:` appears in the prod log:

1. RESULT exactly `RESULT stoll_q t=11 s=4 cond2=1
   tag=q_computed depth=4 |Y|=4 N=4030/4040 stable=1
   constancy=mod4 calib=1 GRH=1 isoUsed=0` and `EXIT:0`.
   Missing RESULT = failure regardless of EXIT; `GRH≠1` =
   provenance break, stop.
2. Reproduction vs diag: depth/|Y|/Y identical to
   `drafts/stoll_q_t11_diag_v7_n4200_export.json`; NODE Lmax
   = 3958 with per-depth maxima 259/2153/3377/3919/3958
   (loss N-independence; any change = precision story broken,
   stop, quote neither run as prod until reconciled). Append
   the extraction to the prod log tail before quoting:

   ```sh
   python3 - <<'EOF' >> drafts/halving_t11_prod_v7_n4030_20261220.log
   import json, re
   log = open("drafts/halving_t11_prod_v7_n4030_20261220.log").read()
   per = {}
   for depth, loss in re.findall(
           r"^NODE .* depth=(\d+) .* loss_from_N=(\d+)", log, re.M):
       per[int(depth)] = max(per.get(int(depth), 0), int(loss))
   prod = json.load(open("drafts/stoll_q_t11_export.json"))
   diag = json.load(open("drafts/stoll_q_t11_diag_v7_n4200_export.json"))
   cert = [n["cert_residual_min_abs_prec"] for n in prod["tree"]
           if n.get("half_verification") == "stoll51-cert-v1"]
   print("LOSSCHECK per_depth=%s Lmax=%d cert_nodes=%d cert_min=%s"
         % (dict(sorted(per.items())), max(per.values()),
            len(cert), min(cert) if cert else None))
   print("REPRO depth=%s/%s Y_equal=%s acceptance=%s excluded=%s"
         % (prod["depth"], diag["depth"], prod["Y"] == diag["Y"],
            prod["acceptance"], prod["cond2_excluded_in_Y"]))
   EOF
   tail -n 4 drafts/halving_t11_prod_v7_n4030_20261220.log
   # require per_depth {0:259,1:2153,2:3377,3:3919,4:3958},
   # Lmax=3958, cert_nodes=30, cert_min>=52 (predicted ~89),
   # Y_equal=True, acceptance all True, excluded=[]
   ```

   (Export key spellings above follow the diag export as read
   at writing; if a KeyError fires, inspect keys — do not edit
   the export to fit the checker.)
3. Q-verifier same slot, new log, never overwriting diag logs:

   ```sh
   cd ~/workspace/goormaghtigh-lean
   { sha256sum drafts/stoll_q_t11_export.json \
       drafts/stoll_q_verifier.py
     echo "CMD python3 drafts/stoll_q_verifier.py drafts/stoll_q_t11_export.json drafts/t11_selmer_fast_v3.json"
   } > drafts/stoll_q_t11_prod_v7_verify_20261220.log
   python3 drafts/stoll_q_verifier.py \
     drafts/stoll_q_t11_export.json \
     drafts/t11_selmer_fast_v3.json \
     >> drafts/stoll_q_t11_prod_v7_verify_20261220.log 2>&1
   echo "VERIFY_EXIT:$?" >> drafts/stoll_q_t11_prod_v7_verify_20261220.log
   cat drafts/stoll_q_t11_prod_v7_verify_20261220.log
   # require RESULT stoll_q_verifier t=11 s=4 rankSigma=4
   # cond2=1 claimed=1 excluded=0 consistent=1 ok=1, VERIFY_EXIT:0
   ```

   Scope honesty: verifier checks claim shape, not halving
   arithmetic; ok=1 is not independent cert checking.

Claim wording, only after all gates: "t11 cond2 q_computed PASS
(v7 prod), depth 4, |Y|=4, N=4030/4040 stable=1, constancy=mod4,
calib=1, EXIT:0, Q-verifier ok=1 — GRH-conditional, Stage-1/
halving not true-Ann, isoUsed=0, halve acceptance driver-trust
(cert witnesses unexported)." Never "t11/Branch A/H2 closed":
GRH removal, Coleman true-Ann assembly, theory-bridge fields,
and Lean instantiation remain separate gates. Fold-in on landing
(main): STATUS/plan/OBLIGATIONS/README/agents.md + cond2 queue
Gate-T11 line; diag log/export and both diag verify logs kept as
provenance. Nothing committed/pushed/submitted without Jason
approval.

## 4. Unknowns (none may be guessed)

1. Whether main/Jason want the prod rung at all now that diag +
   fixed verifier (ok=1) exist — claim hygiene, priced N drops
   only 4200→4030; skipping prod is legitimate, relabelling
   diag as prod is not.
2. Prod wall-clock at N=4030 under the 1800s cap (fresh tree,
   not a replay; diag runtime 455.7s at N=4200 is the only
   measured anchor).
3. Prod cert-residual minimum (predicted ≈89 by 1:1 N-shift;
   gate is ≥52).
4. Slot timing: t12 retry1 outcome/wall and queue order vs
   other heavy CAS are main's call at launch minute.

## Friction

- Friction: the price sheet's blocking gate (§3, verifier ok=0)
  was already cleared by the time this queue sheet was written
  (verify2 ok=1, self-test PASS) — a queue sheet copied from
  the price sheet alone would have re-blocked prod on a stale
  gate. Rule candidate: queue sheets re-verify every gate the
  price sheet names against logs on disk at writing, and state
  supersessions in §0, not footnotes.
- Friction: "memGate" in prior START headers was a label main
  asserted (`reqFree=300Mi memGate=PASS`) with `free -h` pasted
  below it; nothing in the command enforced it, and "free" vs
  "available" differ by ~3× on this balloon VM (diag header:
  free 722Mi, available 892Mi; t12 retry1: free 286Mi, avail
  339Mi — a free-based 300Mi gate would have refused a launch
  that ran). This sheet moves the gate inside the detached
  wrapper on MemAvailable with an in-log refusal EXIT:99.
  Rule candidate: every detached heavy-CAS wrapper computes
  avail itself and writes PASS/FAIL + avail into START;
  foreground `free -h` is advisory only.
- Friction: detached launch trades parent-death risk for
  orphan risk — if main's session ends, the tree keeps the
  heavy slot with only the log as witness. Mitigation here is
  pid + START timestamp + EXIT-in-log; rule candidate: status
  sheets list detached pids/logs until EXIT is recorded.
- Guessed: avail threshold 300 MiB (inherited reqFree
  precedent, now applied to MemAvailable); cert_min ≈89;
  prod wall-clock. Everything else measured from the diag
  log/export, verify2 log, and driver parser quoted above.
