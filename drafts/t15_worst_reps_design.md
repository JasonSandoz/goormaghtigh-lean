# t15 worst-reps-only diag queue exact — reps 16,32 (rep32 path), N=6200 (swarm46 1/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted without Jason approval.
**Design only; this sheet authorises no run.** It makes Option B of
`drafts/t15_exit4_fork.md` §2 launch-exact. Launch needs Jason's
subset-diag decision (fork §5.2) + main-held serial slot, recorded
before launch. No +60 ladder, no widened tolerance/trust floor, no
in-slot cap extension, no auto-rerun on any outcome.

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, not true-Ann; e=29, g=14, T=68, full reps
4,8,12,16,20,24,28,32 (Branch A y≡0 mod 4). Measured so far
(fork §0): full tree N=3460 EXIT:4 at 409.6s, rep32 depth1
path=root/D0 hidden loss 4024 > budget 3392, **true Lmax ≥ 4024
censored**, no t15 cond2 claim exists. EXIT:4 is precision
exhaustion, never a cond2 failure.

## 0. Design choice: reps 16,32 — not rep32 alone, not 4,8,16,32

- **Reps `--disk-reps 16,32`** (v₂=4,5). Rep32 is the binding
  node on every completed curve and the measured t15 failure
  path; rep16 is second-worst (d1 half loss 2524 vs rep32 hidden
  4024; fork §0 table). Together they are the two reps whose
  whole-tree losses can plausibly set Lmax; v₂≤3 classes sit
  ≥880 bits/step below on the affine d1-input slope
  (+878/+880/+880 per v₂ step), so their whole-tree Lmax
  exceeding rep32's would contradict the class structure seen on
  t11/t12/t14/t15-d0/d1 — possible in principle, priced in §4,
  and exactly why subset success proves no full-disk claim.
- **Rep32-only rejected:** calibration runs on reps[0], so
  rep32-only moves calibration to y0=32, never exercised on any
  curve (full t15 calib passed at y0=4, RESULT calib=1,
  `drafts/halving_t15_calib_v7_retry1_20261220.log`); a calib
  failure there would burn the slot on a normalisation question
  instead of measuring loss. It also drops the rep16 cross-check
  (second-worst loss + Y16=Y32 sanity) to save only rep16's
  share of an already cap-fitting run. Reps 16,32 put calib at
  y0=16 — still new, still a gate (§3 Gate 6), but one v₂ step
  from the exercised classes, and fork §2 already priced it.
- **Unique-class {4,8,16,32} rejected here:** that is fork
  Option C1's dedup hypothesis (64% of NODEs), which needs its
  soundness audit first. This sheet must not smuggle C1 in as a
  diag: reps 4,8 add wall and a constancy-looking export while
  adding no Lmax information beyond the affine-class bound.
- Driver facts the design relies on (fork §2, rechecked against
  `drafts/stoll_halving_v7.py` grep at writing): any
  `--disk-reps` subset is accepted; constancy is computed only
  over reps actually run (`constancy = all(y == Y_per[0] …)`)
  yet labelled `constancy_at_mod=disk_mod=4` in the export. A
  subset export therefore **wears a mod-4 constancy label it did
  not earn** — §2/§3 quarantine naming + discarded export +
  no verifier step are load-bearing, not decoration.

## 1. N pricing: N=6200, budget 6132, cap 1800s

```
hidden loss measured (rep32 d1 half)      ≥ 4024   censored
post-d1 increment, stage-aligned analogues:
  t12 873→1889 (+1016)  t14 1118→2426 (+1308)  t11 2153→3958 (+1805)
⇒ t15 Lmax ≈ 4024 + [1016..1805] = 5040..5829   (fork §0; low end
  optimistic — t15 d1 conditioning is worse than all three)
N = 6200   budget = 6200 − T(68) = 6132
headroom over analogue-range top 5829  = 303 bits
headroom over measured hidden 4024     = 2108 bits
stability pair 6200/6210 (guard 10), depth-cap 40
```

Why the top of fork's 6000–6200 band, not 6000: budget 5932 at
N=6000 leaves only 103 bits over the analogue top, and the
analogue transfer is judgement with t15 conditioning worse than
every analogue — the tail risk is one-sided. Wall cost of
6000→6200 is ~+4% (wall ∝ N^~1.1 off the t14 pair
≤694s@2800 / >1800s@6680), negligible against +200 budget bits.
Why not above 6200: each further +200 buys the same ~4% wall
against a cap that is already the binding constraint (below),
and fork §5.5 (N ceiling / abandon-to-backup) is Jason's call
to make before this run returns, not a number this sheet
extends by drift. **N=6200 is the pre-registered ceiling of
this design; EXIT:4 here does not authorise N=6400.**

Wall: reps 16+32 = 114/280 = 41% of NODEs on t11/t14 trees,
wall share judgementally 40–60% (worst reps are deepest);
fork §2 prices N=6000–6200 subset at ~880–1900s. Against
**cap 1800s, `--gp-timeout 600`** (unchanged from the full-tree
queue; ceilings, not predictions): most of the band fits, the
top ~100s does not. That residual EXIT:124 risk is accepted
deliberately — raising the cap to cover it is fork §5.1, Jason's
machine-commitment decision, and if he raises it the honest
comparison is against A′ (full tree N≥5900, cap 2700–3600s),
not against this sheet with a quietly larger cap. Toy/calib
N=190, cap600/gp-timeout300, as landed in retry1 (~40s each
measured: toy 39.6s, calib 39.8s runtime_seconds).

Loss is N-invariant once N clears it (t14 diag 2426 vs prod
2425), so a subset Lmax measured at 6200 transfers to full-tree
pricing without an N-correction term; the benign gate
(§4) absorbs the ±15 wobble.

## 2. What a RESULT would / would not prove

Pre-registered reading, fixed before launch so no outcome gets
renegotiated after the fact. All readings GRH-conditional,
Stage-1, s=kerDim=5, isoUsed=0.

**EXIT:0 + RESULT `stoll_q t=15 s=5 cond2=1 … depth=<d> |Y|=<n>
N=6200/6210 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0`
WOULD prove, and only this:**

1. Measured Lmax over reps 16,32 across **both** stability trees
   (extraction §3 Step 4: max NODE `loss_from_N` by
   stage/rep/depth; no FAIL line exists on EXIT:0, so no hidden
   term) — replacing censored ≥4024 with a number, *provided*
   rep32's deepest nodes are in the log (check depth reached
   ≥ the depth at which rep16 terminated; a shallower rep32
   tree would mean the binding path was not exercised — record
   per-rep depth, do not assume).
2. Y16 = Y32 and N/N+10 stability on those two reps; calib=1
   at y0=16. Depth <d> and |Y| <n> for the subset.
3. Exact pricing inputs for the unavoidable next decision:
   full-tree/prod Np = ceil10(68 + Lmax + 15) and its wall
   (full tree at that N, fork §1 scaling ~1750–3100s for
   Np≈5100–5900) — i.e. the size of the cap raise (fork §5.1)
   or the necessity of C1 dedup/split, with no gamble left in
   the loss term.

**It would NOT prove:** cond2 for t15 (constancy over 2 of 8
reps, both ≡0 mod 16, says nothing about reps 4,8,12,20,24,28;
the RESULT's `cond2=1 constancy=mod4` tokens are subset-scoped
driver labels and must never be quoted without
"subset-diag reps16,32 export-discarded" in the same sentence);
full-disk Y or depth; that Lmax_subset = Lmax_full (affine-class
argument, §0 — strong, unproven); GRH removal; true-Ann;
t15/Branch A/H2 closure. The export is **discarded**: written
only because the driver requires `--output`, named
`…_export_DISCARD.json`, never fed to the Q-verifier (no
verifier step in §3 — a floating `ok=1` log is a misquote
waiting to happen, and verifier consistency adds nothing to a
loss measurement), never entered in STATUS as a row. STATUS
records only: subset-diag Lmax/depth/per-rep losses + labels.

**Other outcomes, pre-registered:**

- **EXIT:4:** hidden loss > 6132 (extract per fork §4 rule:
  max of NODE max, embedded deg_w=14=g `loss_from_N=`,
  6200−abs_prec; never NODE max alone, never deg_w<14
  rejected candidates). Lmax censored again, deeper. Reading:
  analogue transfer falsified adversely a second time;
  structural route (fork C) or A′ cap raise becomes mandatory,
  fork §5.5 N-ceiling decision is live. No rerun at higher N
  under this sheet.
- **EXIT:124 / missing RESULT:** wall-censored. Extract NODE
  max + deepest rep/depth/path reached as partial data
  (censored, not Lmax). Reading: subset wall share >60% or
  N-scaling worse than anchored; split-tree/checkpoint (C1)
  becomes mandatory before any full-tree attempt. No in-slot
  cap extension, no detached relaunch.
- **Constancy split Y16≠Y32 or stable=0:** stop-and-report,
  major finding either way (first subset-level disagreement /
  precision instability inside budget). Never
  `--allow-partition-union` in-slot; partition question gets
  its own sheet. Not a cond2 failure claim — subset scope.
- **Calib fail at y0=16 (Step 2 EXIT≠0):** chain stops before
  the tree; reading is calibration-normalisation at a new y0,
  not loss, not cond2. Fallback (separate decision, not
  in-slot): calib design at an exercised y0 + tree reps 16,32
  needs driver support or a sheet of its own — do not improvise
  `--disk-reps` permutations in the slot.
- **`GRH=unknown`/`GRH=0` token, preflight drift, EXIT:2:**
  provenance/shape drift = stop, quote nothing, adjudicate;
  never an upgrade, never answered by editing cond1/`--force`.

## 3. Gates + exact launch block (main only, foreground; DO NOT RUN until gates clear)

Gates, all required in order:

1. **Jason decision recorded:** subset diag reps16,32 @N6200,
   export discarded, cap held at 1800s (fork §5.1/§5.2). If
   Jason instead raises the cap, this sheet is superseded by
   an A′ sheet — do not launch this block with a bigger cap.
2. **Slot:** no other heavy GP/Sage/Lean job live (one heavy
   CAS at a time); main hold ≥~35 min foreground (toy+calib
   ~2 min + tree up to cap 1800s + extraction); no
   `setsid`/`nohup` detachment (parent-run death is the
   documented failure mode).
3. **Pins:** driver `drafts/stoll_halving_v7.py`
   `5aacec3d…a7f9`, helper `drafts/stoll_halving_hilbert_fast.gp`
   `a5143aeb…da07`, Selmer `drafts/t15_selmer_fast_v3.json`
   `ab734961…c3` (full shas in `drafts/t15_diag_queue_exact.md`
   §0; §3 block re-prints them). Any drift = stop + reprice +
   toy/calib rerun on the new pin. Q-verifier pin not needed —
   no verifier step (§2).
4. **Norm-audit ref:** `OBLIGATIONS.md:730-row48-norm-audit-star-discharged-corrected-normTest-t15_selmer_fast_v3.gp:706-isoUsed=0`
   (as recorded in `drafts/t15_chain_retry1.sh` START header);
   echoed verbatim, not re-derived.
5. **Export shape** mechanically asserted in-block (cond1=true,
   s=kerDim=5, localDim=rankAug=31, kerSigmaDim=0, sigmaD0≠0,
   isoUsed=depUsed=0, slack=7, kerDimUpper=5,
   certifyMode/Result=0). Test elements verbatim from JSON,
   never re-selected; no `--force`, no partition-union flag.
6. **Calib-at-y0=16 acknowledged** as the one unexercised
   element (§0/§2); its failure stops the chain, priced above.
7. **Memory/outputs/binaries:** memGate avail ≥300Mi before toy
   and again before tree; gp is
   `/home/hatch/miniforge3/envs/sage/bin/gp`, never bare `gp`;
   PATH pinned; wrapper binaries `test -x`; all output names
   absent (never overwrite; re-date if run after 2026-12-20,
   `_retry1` suffix if a prior subset attempt died).

```sh
cd ~/workspace/goormaghtigh-lean || exit 1
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
test -x "$HOME/miniforge3/envs/sage/bin/gp" && test -x "$(command -v timeout)" \
  || { echo "GATE FAIL: gp/timeout not executable"; exit 1; }
NORM_AUDIT_REF='OBLIGATIONS.md:730-row48-norm-audit-star-discharged-corrected-normTest-t15_selmer_fast_v3.gp:706-isoUsed=0'
SELMER_JSON=drafts/t15_selmer_fast_v3.json
sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"
# must read 5aacec3d…a7f9 / a5143aeb…da07 / ab734961…c3, else stop+reprice
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE FAIL: export shape drift; subset diag not queueable as priced"; exit 1; }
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
memgate() {
  avail_kib=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
  echo "memGate avail=$((avail_kib/1024))Mi reqFree=300Mi"
  [ "$avail_kib" -ge 307200 ] || { echo "GATE FAIL: memGate avail < 300Mi"; return 1; }
}
TOY_LOG=drafts/halving_t15_subsetdiag_toy_v7_20261220.log
CAL_LOG=drafts/halving_t15_subsetdiag_calib16_v7_20261220.log
DIAG_LOG=drafts/halving_t15_subsetdiag16_32_v7_n6200_20261220.log
DIAG_JSON=drafts/stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json
for f in "$TOY_LOG" "$CAL_LOG" "$DIAG_LOG" "$DIAG_JSON"; do
  test ! -e "$f" || { echo "GATE FAIL: $f exists; never overwrite, re-date/retry-name"; exit 1; }; done
memgate || exit 1

# Step 1 — toy, N=190, cap600/gp-timeout300 (pin continuity; retry1 toy already EXIT:0)
{ echo "START t15 subsetdiag toy v7 N190 cap600 gp-timeout300 $(date -u +%FT%TZ) IN-RUN main-held reqFree=300Mi queue=drafts/t15_worst_reps_design.md GRH-conditional cond1=true s=kerDim=5 isoUsed=0 normAudit=$NORM_AUDIT_REF subset-diag-not-prod export-discarded";
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$TOY_LOG"
timeout 600 python3 drafts/stoll_halving_v7.py --toy-batch --t 15 \
  --selmer-json "$SELMER_JSON" --N 190 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 >> "$TOY_LOG" 2>&1
echo "EXIT:$?" >> "$TOY_LOG"; grep -q "^EXIT:0$" "$TOY_LOG" || exit 1

# Step 2 — calibration at y0=16 (reps[0]), N=190, cap600/gp-timeout300 (toy EXIT:0 only)
{ echo "START t15 subsetdiag calib v7 N190 cap600 gp-timeout300 $(date -u +%FT%TZ) IN-RUN main-held disk y==0 mod4 reps=16,32 calib-y0=16 branch A GRH-conditional cond1=true s=kerDim=5 isoUsed=0 normAudit=$NORM_AUDIT_REF subset-diag-not-prod export-discarded";
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$CAL_LOG"
timeout 600 python3 drafts/stoll_halving_v7.py --calibration-only --t 15 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 16,32 \
  --N 190 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> "$CAL_LOG" 2>&1
echo "EXIT:$?" >> "$CAL_LOG"; grep -q "^EXIT:0$" "$CAL_LOG" || exit 1
# expected RESULT: stoll_q_calibration t=15 s=5 y0=16 calib=1 N=190 … ; y0!=16 = stop, design assumption broken

# Step 3 — subset diagnostic tree reps16,32, N=6200/6210, cap1800/gp-timeout600 (calib EXIT:0 only)
memgate || exit 1
{ echo "START t15 SUBSET-DIAG reps16,32 v7 N6200 cap1800 gp-timeout600 $(date -u +%FT%TZ) IN-RUN main-held reqFree=300Mi queue=drafts/t15_worst_reps_design.md fork=drafts/t15_exit4_fork.md-OptionB no-cond2-claim no-constancy-claim export-DISCARDED no-verifier GRH-conditional cond1=true s=kerDim=5 isoUsed=0 kerDimUpper=5 slack=7 Stage1-not-trueAnn normAudit=$NORM_AUDIT_REF subset-diag-not-prod";
  echo "DISK branch A y==0 mod4 FULL reps=4,8,12,16,20,24,28,32 RUN reps=16,32 ONLY (v2=4,5 worst classes; rep32 binding path)";
  echo "PRICE N6200 budget=6132 hidden>=4024 analogue-Lmax=5040..5829 headroom-over-top=303 cap1800-held-no-extension";
  free -h;
  sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"; } > "$DIAG_LOG"
timeout 1800 python3 drafts/stoll_halving_v7.py \
  --t 15 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 16,32 \
  --N 6200 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output "$DIAG_JSON" >> "$DIAG_LOG" 2>&1
echo "EXIT:$?" >> "$DIAG_LOG"
grep -E "^(RESULT|FAIL|EXIT:)" "$DIAG_LOG" | tail -5
# NO Q-verifier step by design (discarded export). Poll RESULT, not EXIT alone.

# Step 4 — extraction (read-only; run whatever Step 3's EXIT was)
echo "NODE max loss by rep/stage (both stability trees):"
grep '^NODE' "$DIAG_LOG" | sed -E 's/.*stage=([a-z_]+) rep=([0-9]+) depth=([0-9]+).*loss_from_N=([0-9]+).*/\4 rep=\2 stage=\1 depth=\3/' \
  | sort -rn | head -10
echo "deepest depth per rep:"; grep '^NODE' "$DIAG_LOG" \
  | sed -E 's/.*rep=([0-9]+) depth=([0-9]+).*/\1 \2/' | sort -k1,1n -k2,2nr | awk '!seen[$1]++'
grep -oE 'loss_from_N=[0-9]+' "$DIAG_LOG" | sort -t= -k2 -rn | head -3
echo "CHAIN DONE $(date -u +%FT%TZ) diag=$DIAG_LOG export_DISCARD=$DIAG_JSON"
```

Expected shapes (drift = stop): toy RESULT `stoll_q_toy t=15
s=5 … pass=1` EXIT:0; calib RESULT `… y0=16 calib=1 …`
EXIT:0; tree preflight `… mode=tree … N=6200 floor=68
reps=[16, 32]` and `trust_floor T=68 N=6200 loss_budget=6132`
— reps listing anything else (full 8, or [32] alone) = stop
before quoting anything. If the chain dies with no EXIT in the
active log: dead attempt, named `_retry1` with PRIOR_ATTEMPT
line, partial losses censored, never relaunched over the same
filenames.

## 4. Downstream (priced by this run, never auto-queued)

On subset EXIT:0 with measured Lmax: two honest continuations,
Jason/main decision on a fresh sheet — this sheet queues
neither. **(P1) Direct full prod** at Np=ceil10(68+Lmax+15),
all 8 reps, accepted only under the benign gate vs the subset
diag (`Lmax_prod ≤ Lmax_subset+15`, min_abs_prec ≥68, Y16/Y32
and depth equal to subset, constancy over all 8 + stable=1 +
Q-verifier ok=1 on the *prod* export): sound because prod
itself checks every rep — if a v₂≤3 rep unexpectedly binds,
prod EXIT:4s/gate-fails and no false claim exists; saves one
full diag slot. **(P2) Full diag first** at N≥Np (precedent
pattern), then prod: costs an extra full-tree slot, buys
full-disk Lmax/Y before the claim run. Either way the wall
problem is untouched by this design: full tree at
Np≈5100–5900 scales to ~1750–3100s (fork §1), so P1/P2 each
need fork §5.1 cap raise **or** C1 dedup/split landed first.
Subset success converts that from a gamble into an exact
decision; it does not make the decision go away. t16–t18
repricing may use subset Lmax only as a flagged lower-bound
anchor (rep32-binding assumption stated), never as a measured
full-disk Lmax.

Bookkeeping same turn (main): RESULT/EXIT verbatim + shas +
per-rep/per-stage Lmax + depths into STATUS/status sheet with
"subset-diag reps16,32 export-discarded GRH-conditional"
labels; fork sheet §5.2 marked decided/executed; export file
left on disk under its DISCARD name (deletion would erase the
audit trail; the name is the quarantine). Nothing
committed/pushed/submitted without Jason approval.

## 5. Guessed vs measured

- Measured: hidden loss 4024 / class table / EXIT:4 wall
  (fork §0), analogue increments, NODE share 41%, toy/calib
  walls, pins, calib y0=reps[0] driver behaviour.
- Guessed: analogue Lmax range 5040–5829 (transfer, one-sided
  tail), subset wall share 40–60% and 880–1900s band, calib
  passes at y0=16, rep32 remains binding at all depths,
  depth shape by Branch A analogy. N=6200/cap1800 is a priced
  bet that budget headroom 303 over the analogue top matters
  more than the ~100s cap tail — stated so Jason can flip it
  knowingly (cap raise ⇒ A′ comparison, Gate 1).

## Friction footer

- Slowed by: "worst-reps-only (rep32 path)" is ambiguous
  between rep32-only and fork Option B's reps16,32; resolved
  by designing 16,32 and explicitly rejecting rep32-only (§0,
  calib-y0 argument), but a one-line scope convention
  ("rep32 path" = binding path, reps as fork) would have saved
  the detour. Also the subset-constancy mislabel lives only in
  fork prose + driver source; no RESULT-line field records
  reps-actually-run, so quarantine is naming discipline.
- Guessed: §5 list; in particular wall band top exceeds cap —
  accepted and pre-registered rather than hidden by picking
  N=6000, whose thinner budget trades a visible wall risk for
  an invisible loss risk.
- Rule that would help: driver RESULT/export gains
  `reps_run=[…]` (fork friction footer, repeated because this
  design's entire §2 quarantine exists only until that lands);
  and every subset-diag sheet states reps, calib y0, export
  disposition, and verifier disposition in its first section,
  as §0 does here.
