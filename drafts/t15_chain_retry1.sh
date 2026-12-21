cd ~/workspace/goormaghtigh-lean || exit 1
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
test -x "$HOME/miniforge3/envs/sage/bin/gp" && test -x "$(command -v timeout)" \
  || { echo "GATE FAIL: gp/timeout not executable"; exit 1; }
NORM_AUDIT_REF='OBLIGATIONS.md:730-row48-norm-audit-star-discharged-corrected-normTest-t15_selmer_fast_v3.gp:706-isoUsed=0'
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
TOY_LOG=drafts/halving_t15_toy_v7_retry1_20261220.log
CAL_LOG=drafts/halving_t15_calib_v7_retry1_20261220.log
DIAG_LOG=drafts/halving_t15_diag_v7_n3460_retry1_20261220.log
DIAG_JSON=drafts/stoll_q_t15_diag_v7_n3460_retry1_export.json
VER_LOG=drafts/stoll_q_t15_diag_v7_n3460_retry1_verify.log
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
{ echo "START t15 DIAGNOSTIC retry1 PRIOR_ATTEMPT=halving_t15_diag_v7_n3460_20261220.log-dead-no-RESULT-no-EXIT-runtime-restart v7 N3460 cap1800 gp-timeout600 $(date -u +%FT%TZ) IN-RUN main-held reqFree=300Mi queue=drafts/t15_diag_queue_exact.md no-PASS-claim GRH-conditional cond1=true s=kerDim=5 isoUsed=0 kerDimUpper=5 slack=7 Stage1-not-trueAnn normAudit=$NORM_AUDIT_REF diag-not-prod loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=68-Yequal";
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
