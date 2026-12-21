# t12 prod queue exact — Np=1970/1980 main-held (swarm40 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
fixes the exact launch queue; it does not authorise the run —
main/Jason do, in a free heavy-CAS slot.

Price (measured, `drafts/status_2217.md` swarm40 fold): diag v7
retry3 N=5700/5710 completed, Lmax=1896, T=56, so
Np=ceil10(56+1896+15)=ceil10(1967)=**1970**, pair 1970/1980.
Diag is never relabelled prod; prod is a fresh tree at N=1970.

Labels travelling with every t12 number: **GRH-conditional**
(certify EXIT:124 @900s on record for t9–t12; driver prints
`GRH=1`), Stage-1/halving, not true-Ann; t=12, s=kerDim=7,
kerSigmaDim=0, rankSigma=7, sigmaD0≠0, isoUsed=0, T=56,
reps 4,8,12,16,20,24,28,32, disk y≡0 mod 4, constancy mod4,
halve acceptance driver-trust (cert witnesses unexported).

## 0. Gate state at writing (recheck at launch minute)

- **Diag + verifier gate CLEARED:** `drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`
  reads `RESULT stoll_q t=12 s=7 cond2=1 tag=q_computed depth=4
  |Y|=4 N=5700/5710 stable=1 constancy=mod4 calib=1 GRH=1
  isoUsed=0`, `EXIT:0`; preflight `t=12 s=7 kerDim=7
  kerSigmaDim=0 rankSigma=7 sigmaD0_nonzero=1 mode=tree
  cond2_tag=q_computed N=5700 floor=56 reps=[4, 8, 12, 16, 20,
  24, 28, 32]`, trust_floor T=56 loss_budget=5644, runtime
  1194.5s (export header). Per-depth NODE loss maxima measured
  from that log: {0:116, 1:875, 2:1464, 3:1876, 4:1896},
  Lmax=1896 (depth4 root/D0/D0/D0/D0 pairing, rep32);
  cert_nodes=30, cert_min=3823 at N=5700.
  `drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log` reads
  `RESULT stoll_q_verifier t=12 s=7 rankSigma=7 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1`, `VERIFY_EXIT:0`, on
  diag export sha256
  `5c8cf91c8939f885e471cba0e1fbb81c149dd87af68da59c56f7b67c502ef992`.
  Diag stays diag-labelled forever — verifier ok=1 upgrades
  verification, not rung.
- **Pins (rechecked at writing, recheck in §1):** driver
  `drafts/stoll_halving_v7.py` sha256
  `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`,
  helper `drafts/stoll_halving_hilbert_fast.gp` sha256
  `a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`,
  Selmer `drafts/t12_selmer_fast_v3.json` sha256
  `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`,
  verifier `drafts/stoll_q_verifier.py` sha256
  `0f864e91596c1e99991647815ce8f467d81431b734a0db10f331dc8a031e97ee`
  (verifier sha may differ only if main records why; driver/
  helper/Selmer drift = stop, toy/calib rerun + reprice decision,
  never silent prod on new code).
- **Outputs absent at writing:** `drafts/stoll_q_t12_export.json`
  and `drafts/halving_t12_prod_v7_n1970_20261220.log` do not
  exist. Re-date the log if launched on a later date (and the
  verify log in §3 likewise); never overwrite an existing
  log/export, no `--force`, no `--allow-partition-union`, no
  tolerance/trust-floor widening, no resume from diag.
- **Slot:** one heavy CAS at a time. Do not launch while any
  other heavy CAS (driver or gp) is live; queue position vs
  t14 diag / t11 prod / Lean L1 is main's call — this sheet only
  fixes the command once the slot is free.

## 1. Foreground preflight (main only; all must pass, else stop)

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print /home/hatch/miniforge3/envs/sage/bin/gp
sha256sum drafts/stoll_halving_v7.py \
  drafts/stoll_halving_hilbert_fast.gp \
  drafts/t12_selmer_fast_v3.json drafts/stoll_q_verifier.py
# must read 5aacec3d…a7f9 / a5143aeb…da07 / b5efe3fd…fb01 /
# 0f864e91…ee97ee (full hashes §0), else stop
grep -E '^RESULT stoll_q .* N=5700/5710 .* GRH=1 isoUsed=0$|^EXIT:0$' \
  drafts/halving_t12_diag_v7_n5700_retry3_20261220.log
grep -E '^RESULT stoll_q_verifier .* ok=1$|^VERIFY_EXIT:0$' \
  drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log
# all four lines required (diag + verifier gates); missing = stop
pgrep -af 'stoll_halving_v7|/bin/gp' || true
# must show no live heavy CAS; otherwise wait — do not double-queue
test ! -e drafts/halving_t12_prod_v7_n1970_20261220.log
test ! -e drafts/stoll_q_t12_export.json
test ! -e drafts/stoll_q_t12_prod_v7_verify_20261220.log
free -h; grep -E 'MemAvailable|SwapFree' /proc/meminfo
# advisory only — the binding avail memGate is computed in §2
```

CLI parity: flags below are the diag invocation (export header:
branch A, disk_mod 4, disk_residue 0, reps 4..32 step4,
guard 10, depth_cap 40, sqrt_sign 1, d0 a=[0,1] b=[1]) with only
N, output, log, START header changed. Do not invent flags.

## 2. Main-held launch (main only; paste as one block, wait on it)

**Main-held IN-RUN, foreground — not detached.** Attempt1/retry1
died detached at parent-run end; retry3 completed main-held.
Main launches and waits; do not background, do not `setsid`.
Caps unchanged from diag: outer `timeout 1800`, `--gp-timeout
600`, depth-cap 40, guard 10. Per `drafts/inrun_cas_protocol.md`
a cap >1200s is class C: launch only if main can hold the full
cap + ~180s closeout (§3) in this run; if it cannot, **defer**
(record why) — never trim the cap to fit the run, never detach
as a workaround without a fresh main/Jason decision. The wrapper
computes the avail memGate itself — MemAvailable ≥ 300 MiB
(reqFree=300Mi precedent) from `/proc/meminfo` at launch minute,
**available, not free** — and refuses (EXIT:99 in-log, driver
never started) below it. No escalation ladder: any non-zero
EXIT, constancy split, stable=0, or missing RESULT = record +
diagnose + stop; further rungs are a fresh main/Jason decision,
caps never silently extended.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
LOG=drafts/halving_t12_prod_v7_n1970_20261220.log
AVAIL_MI=$(awk '/^MemAvailable:/{printf "%d", $2/1024}' /proc/meminfo)
if [ "$AVAIL_MI" -ge 300 ]; then GATE=PASS; else GATE=FAIL; fi
{
  echo "START t12 prod v7 N1970 $(date -u +%FT%TZ) IN-RUN main-held gp=$HOME/miniforge3/envs/sage/bin/gp pid=$$ reqFree=300Mi avail=${AVAIL_MI}Mi memGate=$GATE GRH-conditional cap1800 gp-timeout600 queue=drafts/t12_prod_queue_exact.md diag=drafts/halving_t12_diag_v7_n5700_retry3_20261220.log Lmax=1896 export=drafts/stoll_q_t12_export.json"
  free -h
  grep -E 'MemAvailable|SwapFree' /proc/meminfo
  sha256sum drafts/stoll_halving_v7.py \
    drafts/stoll_halving_hilbert_fast.gp \
    drafts/t12_selmer_fast_v3.json
} > "$LOG"
if [ "$GATE" != PASS ]; then
  echo "REFUSE memGate avail=${AVAIL_MI}Mi reqFree=300Mi driver-not-started" >> "$LOG"
  echo "EXIT:99" >> "$LOG"
  echo "REFUSED: see $LOG"
else
  timeout 1800 python3 drafts/stoll_halving_v7.py \
    --t 12 --selmer-json drafts/t12_selmer_fast_v3.json \
    --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
    --N 1970 --guard 10 --depth-cap 40 \
    --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
    --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
    --output drafts/stoll_q_t12_export.json \
    >> "$LOG" 2>&1
  echo "EXIT:$?" >> "$LOG"
  grep -E '^(START|RESULT|EXIT)' "$LOG"; tail -n 3 "$LOG"
fi
```

Launch-minute checks (main reads the log head while it runs;
any mismatch = record + stop, do not relaunch in-slot): START
line carries `avail=<n>Mi memGate=PASS` with n≥300 and the three
§0 shas; preflight reads exactly `stoll_q preflight t=12 s=7
kerDim=7 kerSigmaDim=0 rankSigma=7 sigmaD0_nonzero=1 mode=tree
cond2_tag=q_computed N=1970 floor=56 reps=[4, 8, 12, 16, 20, 24,
28, 32]` and `stoll_q trust_floor T=56 N=1970 loss_budget=1914`
(loss_budget = 1970−56; headroom over Lmax=1896 is 18, binding
min_abs_prec predicted 74). A `memGate=FAIL`/`EXIT:99` log is a
refusal, not a failed prod: re-date/retry only when avail
recovers, under main's slot call, with a fresh log name (never
overwrite the refusal log).

While running: quote only as "t12 prod v7 N=1970/1980 main-held
running, GRH-conditional, no RESULT yet". Diag wall was 1194.5s
at N=5700; prod is a fresh tree at far lower N — no wall-clock
promise under the 1800s cap. If main's run is killed mid-flight
(retry2 precedent: runtime restart), the attempt is dead: named
retry with fresh log/export/verifier names + PRIOR_ATTEMPT line,
never relaunch over the same filenames, and partial losses are
censored, never merged into an Lmax.

## 3. Acceptance gates (all required; same slot, main only)

Only after `EXIT:` appears in the prod log:

1. RESULT exactly `RESULT stoll_q t=12 s=7 cond2=1
   tag=q_computed depth=4 |Y|=4 N=1970/1980 stable=1
   constancy=mod4 calib=1 GRH=1 isoUsed=0` and `EXIT:0`.
   Missing RESULT = failure regardless of EXIT; `GRH≠1` =
   provenance break, stop.
2. Reproduction vs diag: depth/|Y|/Y identical to
   `drafts/stoll_q_t12_diag_v7_n5700_retry3_export.json`; NODE
   Lmax = 1896 with per-depth maxima 116/875/1464/1876/1896
   (loss N-independence; any change = precision story broken,
   stop, quote neither run as prod until reconciled). Append
   the extraction to the prod log tail before quoting:

   ```sh
   python3 - <<'EOF' >> drafts/halving_t12_prod_v7_n1970_20261220.log
   import json, re
   log = open("drafts/halving_t12_prod_v7_n1970_20261220.log").read()
   per = {}
   for depth, loss in re.findall(
           r"^NODE .* depth=(\d+) .* loss_from_N=(\d+)", log, re.M):
       per[int(depth)] = max(per.get(int(depth), 0), int(loss))
   prod = json.load(open("drafts/stoll_q_t12_export.json"))
   diag = json.load(open(
       "drafts/stoll_q_t12_diag_v7_n5700_retry3_export.json"))
   cert = [n["cert_residual_min_abs_prec"] for n in prod["tree"]
           if n.get("half_verification") == "stoll51-cert-v1"]
   print("LOSSCHECK per_depth=%s Lmax=%d cert_nodes=%d cert_min=%s"
         % (dict(sorted(per.items())), max(per.values()),
            len(cert), min(cert) if cert else None))
   print("REPRO depth=%s/%s Y_equal=%s acceptance=%s excluded=%s"
         % (prod["depth"], diag["depth"], prod["Y"] == diag["Y"],
            prod["acceptance"], prod["cond2_excluded_in_Y"]))
   EOF
   tail -n 4 drafts/halving_t12_prod_v7_n1970_20261220.log
   # require per_depth {0:116,1:875,2:1464,3:1876,4:1896},
   # Lmax=1896, cert_nodes=30, cert_min>=56 (predicted ~93),
   # Y_equal=True, acceptance all True, excluded=[]
   ```

   (Export key spellings above follow the diag export as read
   at writing; if a KeyError fires, inspect keys — do not edit
   the export to fit the checker.)
3. Q-verifier same slot, new log, never overwriting diag logs:

   ```sh
   cd ~/workspace/goormaghtigh-lean
   { echo "START t12 prod Q-verifier $(date -u +%FT%TZ)"
     sha256sum drafts/stoll_q_verifier.py \
       drafts/stoll_q_t12_export.json \
       drafts/t12_selmer_fast_v3.json
     echo "CMD python3 drafts/stoll_q_verifier.py drafts/stoll_q_t12_export.json drafts/t12_selmer_fast_v3.json"
     python3 drafts/stoll_q_verifier.py \
       drafts/stoll_q_t12_export.json \
       drafts/t12_selmer_fast_v3.json
     echo "VERIFY_EXIT:$?"
   } > drafts/stoll_q_t12_prod_v7_verify_20261220.log 2>&1
   cat drafts/stoll_q_t12_prod_v7_verify_20261220.log
   # require RESULT stoll_q_verifier t=12 s=7 rankSigma=7
   # cond2=1 claimed=1 excluded=0 consistent=1 ok=1, VERIFY_EXIT:0
   ```

   Scope honesty: verifier checks claim shape, not halving
   arithmetic; ok=1 is not independent cert checking.

Claim wording, only after all gates: "t12 cond2 q_computed PASS
(v7 prod), depth 4, |Y|=4, N=1970/1980 stable=1, constancy=mod4,
calib=1, EXIT:0, Q-verifier ok=1 — GRH-conditional, Stage-1/
halving not true-Ann, isoUsed=0, halve acceptance driver-trust
(cert witnesses unexported)." Never "t12/Branch A/H2 closed":
GRH removal, Coleman true-Ann assembly, theory-bridge fields,
and Lean instantiation remain separate gates. Fold-in on landing
(main): STATUS/plan/OBLIGATIONS/README/agents.md + cond2 queue
Gate-T12 line + status_2217.md in place; diag log/export/verify
log kept as provenance. Nothing committed/pushed/submitted
without Jason approval.

## 4. Unknowns (none may be guessed)

1. Whether main/Jason want the prod rung at all now that diag +
   verifier (ok=1) exist — claim hygiene, priced N drops
   5700→1970; skipping prod is legitimate, relabelling diag as
   prod is not.
2. Prod wall-clock at N=1970 under the 1800s cap (fresh tree,
   not a replay; diag runtime 1194.5s at N=5700 is the only
   measured anchor, and it does not scale by N alone). If it
   overruns main's hold, §2 deferral applies — cap is not
   trimmed and the job is not detached mid-flight.
3. Prod cert-residual minimum (predicted ≈93 by 1:1 N-shift
   from diag 3823; gate is ≥56).
4. Slot timing/order vs t14 diag, t11 prod, Lean L1 is main's
   call at launch minute; avail at that minute decides the
   memGate, not this sheet.

## Friction

- Friction: main-held vs cap class conflict is now explicit in
  a queue sheet — diag cap1800 inherited verbatim makes prod
  class C under `inrun_cas_protocol.md` (>1200s cap), yet the
  brief says main-held and detached is what killed attempt1/
  retry1. This sheet resolves it as "hold the full cap or
  defer", but that decision is being re-derived per sheet.
  Rule candidate: queue sheets state class + cap + hold budget
  in §0, and any cap above the in-run class needs its route
  (hold/defer/detach/Jason) named before the command block.
- Friction: prod price existed only inside the status fold
  (`status_2217.md`: "Np=1970 priced, NOT run") with no prod
  sheet; the per-depth loss table and cert_min needed for §3
  gates had to be re-extracted from the diag log/export by
  hand. Rule candidate: the closeout that measures Lmax also
  emits the per-depth table + cert stats into the status fold,
  so the prod sheet copies gates instead of recomputing them.
- Friction: `memGate` in prior START headers was a label main
  asserted; nothing in the command enforced it, and "free" vs
  "available" differ by ~3× on this balloon VM. This sheet
  computes avail inside the launch block on MemAvailable with
  an in-log refusal EXIT:99 (t11 queue precedent). Rule
  candidate: every heavy-CAS launch block, held or detached,
  computes avail itself and writes PASS/FAIL + avail into START;
  foreground `free -h` is advisory only.
- Guessed: avail threshold 300 MiB (inherited reqFree
  precedent, applied to MemAvailable); cert_min ≈93; prod
  wall-clock. Everything else measured from the diag
  log/export, verify log, and status fold quoted above.
