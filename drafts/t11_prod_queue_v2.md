# t11 prod queue v2 — main-held exact launch block, after L1 (swarm46 3/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted without Jason
approval. Sources: `drafts/t11_prod_after_t15.md` (verdict/gates/
sequencing; supersedes the exact-loss gate) and
`drafts/t11_prod_queue_exact.md` §2 (exact invocation, converted
detached → main-held foreground per after_t15 §4). This sheet
authorises no run — main/Jason do, in a free serial slot.

Labels travelling with every t11 number, same sentence:
**GRH-conditional** (certify EXIT:124 @900s on record; driver prints
`GRH=1`), Stage-1/halving, not true-Ann; t=11, s=kerDim=4,
kerSigmaDim=0, rankSigma=4, sigmaD0≠0, isoUsed=0, T=52, e=21, g=10,
reps 4,8,12,16,20,24,28,32, disk y≡0 mod 4, constancy mod4, halve
acceptance driver-trust (cert witnesses unexported). Never
"t11/Branch A/H2 closed": GRH removal, Coleman true-Ann assembly,
theory-bridge fields, Lean instantiation remain separate gates.

## 0. Sequencing (after L1)

Order: **t15 diag N=3460/3470 → L1 → t11 prod N=4030/4040
last/filler** (after_t15 §0/§2; t11 prod is claim hygiene only,
~400–456s wall anchor from diag 456s@4200, slot ~8 min; skipping
prod outright remains legitimate, relabelling diag as prod is not).
Filler exception: a ≥15 min main hold too short for t15/L1 may run
t11 prod first; t15 at first ≥25 min hold, L1 at first ≥2 h hold.
t11 prod never jumps ahead of a *running* heavy CAS (one heavy CAS
at a time; Lean checks main-only serialised, untouched here), and
its slot is never used to extend t15/L1 caps — cap expiry anywhere
is record + diagnose + stop; further rungs are a fresh main/Jason
machine-commitment decision. If t15/L1 fails with a harness/driver-
shaped mode (death with no EXIT, sha drift, verifier mismatch),
t11 prod is held until main records the mode (shared driver/
helper/verifier); a pure t15 loss-saturation does not hold t11.
t15/L1 landed-vs-queued status is rechecked by main at launch
minute — this sheet asserts neither.

Price unchanged: Np=**4030/4040** = ceil10(52+3958+15) from t11's
own diag Lmax=3958; nothing t12/t14/t15 measured reprices t11.

## 1. Ceilings (no escalation ladder)

Outer `timeout 1800`, `--gp-timeout 600`, `--depth-cap 40`,
`--guard 10` (pair 4030/4040), memGate MemAvailable ≥300 MiB
evaluated at launch minute inside the wrapper (available, not
free; refusal = in-log EXIT:99, driver never started, re-date with
fresh log name when avail recovers). No `--force`, no
`--allow-partition-union`, no tolerance/trust-floor widening, no
resume from diag, no overwriting any existing log/export (re-date
all filenames below consistently if launched on a later date).
Invocation = diag invocation with only N, output, log, START
header changed; main confirms CLI parity, invents no flags.

## 2. Foreground preflight (main only; all must pass, else stop)

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print /home/hatch/miniforge3/envs/sage/bin/gp
sha256sum drafts/stoll_halving_v7.py \
  drafts/stoll_halving_hilbert_fast.gp \
  drafts/t11_selmer_fast_v3.json drafts/stoll_q_verifier.py
# must read 5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9 /
# a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07 /
# dc21cc7ac8979ef301b30c9f324f7c2441ebd6c2517b4b7ba121d596dc66bc28 /
# 0f864e91596c1e99991647815ce8f467d81431b734a0db10f331dc8a031e97ee
# any drift = stop, toy/calib rerun + reprice decision, never
# silent prod on new code
grep -E '^RESULT stoll_q_verifier .* ok=1$|^VERIFY_EXIT:0$' \
  drafts/stoll_q_t11_diag_v7_verify2.log
# both lines required (verifier gate); missing = do not launch
pgrep -af 'stoll_halving_v7|/bin/gp' || true
# must show no live heavy CAS, and the predecessor (t15/L1) log
# must show EXIT: — otherwise wait, do not double-queue
test ! -e drafts/halving_t11_prod_v7_n4030_20261220.log
test ! -e drafts/stoll_q_t11_export.json
test ! -e drafts/stoll_q_t11_prod_v7_verify_20261220.log
free -h; grep -E 'MemAvailable|SwapFree' /proc/meminfo
# advisory only — binding avail memGate is inside §3 wrapper
```

## 3. Main-held launch block (main only; paste as one block)

Foreground, main-held (after_t15 §4: t14 attempt1 and t12 attempt1
died detached/harness-side with no EXIT/RESULT; for an ~8 min slot
main-held is preferred when main's hold covers the slot — log tail
witnessed live, death recorded same-turn). Detached
(`setsid`+`nohup`, queue_exact §2) only if the hold might end
mid-tree, and then pid + START timestamp go on the status sheet
until EXIT is recorded. START header carries the amended loss
gate verbatim in substance — the queue_exact §3.2 exact-loss gate
(per-depth {259,2153,3377,3919,3958} reproduced exactly, "any
change = precision story broken") is **superseded and must not be
launched under** (t12/t14 prod proved tracked-precision loss shifts
benignly downward as N drops).

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
LOG=drafts/halving_t11_prod_v7_n4030_20261220.log
AVAIL_MI=$(awk "/^MemAvailable:/{printf \"%d\", \$2/1024}" /proc/meminfo)
if [ "$AVAIL_MI" -ge 300 ]; then GATE=PASS; else GATE=FAIL; fi
{
  echo "START t11 prod v7 N4030 $(date -u +%FT%TZ) gp=$HOME/miniforge3/envs/sage/bin/gp pid=$$ reqFree=300Mi avail=${AVAIL_MI}Mi memGate=$GATE GRH-conditional cap1800 gp-timeout600 loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=52-Yequal queue=drafts/t11_prod_queue_v2.md price=drafts/t11_prod_price.md"
  free -h
  grep -E "MemAvailable|SwapFree" /proc/meminfo
  sha256sum drafts/stoll_halving_v7.py \
    drafts/stoll_halving_hilbert_fast.gp \
    drafts/t11_selmer_fast_v3.json
} > "$LOG"
if [ "$GATE" != PASS ]; then
  echo "REFUSE memGate avail=${AVAIL_MI}Mi reqFree=300Mi driver-not-started" >> "$LOG"
  echo "EXIT:99" >> "$LOG"
  tail -n 3 "$LOG"
else
  timeout 1800 python3 drafts/stoll_halving_v7.py \
    --t 11 --selmer-json drafts/t11_selmer_fast_v3.json \
    --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
    --N 4030 --guard 10 --depth-cap 40 \
    --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
    --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
    --output drafts/stoll_q_t11_export.json \
    >> "$LOG" 2>&1
  echo "EXIT:$?" >> "$LOG"
  head -n 10 "$LOG"
  tail -n 5 "$LOG"
fi
```

Launch-head checks (any mismatch = record + stop, no in-slot
relaunch): START carries `avail=<n>Mi memGate=PASS` n≥300, the
three shas, GRH-conditional, cap1800/gp-timeout600, and
`loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=52-Yequal`;
preflight reads exactly `stoll_q preflight t=11 s=4 kerDim=4
kerSigmaDim=0 rankSigma=4 sigmaD0_nonzero=1 mode=tree
cond2_tag=q_computed N=4030 floor=52 reps=[4, 8, 12, 16, 20, 24,
28, 32]` and `stoll_q trust_floor T=52 N=4030 loss_budget=3978`.
A `memGate=FAIL`/`EXIT:99` log is a refusal, not a failed prod:
re-date/retry only when avail recovers, fresh log name, never
overwrite the refusal log. A no-EXIT death is a harness event,
not a cond2 failure: record mode, do not auto-relaunch blind a
second time in-slot; retry is a fresh main decision at same
N/caps/gate with a fresh log name. While running, quote only
"t11 prod v7 N=4030/4040 running, GRH-conditional, no RESULT
yet"; no wall-clock promise under the 1800s cap.

## 4. Acceptance gates (all required; same slot, main only)

Only after `EXIT:` appears in the prod log:

1. RESULT exactly `RESULT stoll_q t=11 s=4 cond2=1
   tag=q_computed depth=4 |Y|=4 N=4030/4040 stable=1
   constancy=mod4 calib=1 GRH=1 isoUsed=0` and `EXIT:0`.
   Missing RESULT = failure regardless of EXIT; `GRH≠1` =
   provenance break, stop.
2. **Amended loss gate (supersedes queue_exact §3.2 exact
   equality):** depth/|Y|/Y identical to diag export
   (`drafts/stoll_q_t11_diag_v7_n4200_export.json`); per-depth
   NODE loss maxima and Lmax recorded verbatim in the log tail
   (extraction below); expect Lmax_prod − 3958 ∈ [−10, 0]
   typically (t12: −7, t14: −1; ΔN only −170, so 0…−few
   expected — prediction, not gate). Gate: Lmax_prod ≤
   3958+15=3973 **and** worst-node min_abs_prec ≥ T=52 **and**
   Y/depth equal. Positive shift eating the margin, Lmax beyond
   tolerance, or Y/depth movement = stop, quote neither run as
   prod until reconciled. Cert nodes =30, cert_min ≥52
   (predicted ≈89 by 1:1 N-shift from diag min 259; gate ≥52,
   prediction is not). Export acceptance all true,
   `cond2_excluded_in_Y=[]`.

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
   # require Lmax<=3973 (expect 3948..3958), cert_nodes=30,
   # cert_min>=52, Y_equal=True, acceptance all True, excluded=[]
   ```

   (If a KeyError fires, inspect export keys — do not edit the
   export to fit the checker.)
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
calib=1, EXIT:0, Q-verifier ok=1 — GRH-conditional, Stage-1/halving
not true-Ann, isoUsed=0, halve acceptance driver-trust (cert
witnesses unexported), benign-tolerance loss gate (Lmax_prod vs
diag 3958 recorded verbatim)." Fold-in on landing (main):
STATUS/plan/OBLIGATIONS/README/agents.md + cond2 queue Gate-T11
line; diag log/export and both diag verify logs kept as
provenance. Nothing committed/pushed/submitted without Jason
approval.

## 5. Unknowns (none may be guessed)

1. Whether main/Jason want the prod rung at all — hygiene only,
   N drops 4200→4030 (−4%); skipping legitimate, relabelling
   diag not.
2. Prod Lmax shift (expect 0…−few) and cert_min (≈89 predicted);
   gates are §4 tolerance/floor, not predictions.
3. Prod wall-clock at N=4030 (anchor diag 456s@4200; fresh tree)
   and slot timing vs t15 diag/L1 — main's call at launch minute.
4. t15/L1 outcomes; per §0 they move t11 only via shared-harness
   failure modes, never via their Lmax.

## Friction

- Friction: this is the third sheet carrying the exact-loss-gate
  correction (queue_exact §3.2 → t12 reconcile → after_t15 §3 →
  here); the stale gate survives in queue_exact §3.2 verbatim, so
  anyone launching from that sheet alone still hits it. Rule
  candidate (smallest): queue/pricing sheets grep themselves for
  "any change = precision story broken" / exact `Lmax =` equality
  before handoff; superseded sheets get a one-line SUPERSEDED
  banner at the gate, not just a successor sheet. Measure:
  t11 prod passes with no supersession note.
- Friction: launch mode (detached vs main-held) is re-litigated
  per sheet — queue_exact §2 detached, after_t15 §4 main-held,
  this sheet converts the block by hand, risking transcription
  drift in flags/caps. Rule candidate: queue template picks mode
  from expected wall vs hold length in one line and carries one
  canonical block with mode as a wrapper toggle, so conversion is
  mechanical, not retyped.
- Friction: sequencing "after L1" is a condition, not a state —
  neither predecessor's landed/queued status could be asserted
  from the two source sheets alone, so §0/§2 push the check to
  launch minute (pgrep + predecessor EXIT). Rule candidate:
  queue sheets name the exact predecessor log filename whose
  EXIT: gates launch, so the check is a grep, not a judgement.
- Guessed: Lmax shift 0…−few at ΔN=−170 (t12/t14 envelope, not
  measured for t11); cert_min ≈89; prod wall ~400–456s.
  Everything else traced to the sheets/logs quoted above; no
  CAS/Lean/git run by author to verify the block executes.
