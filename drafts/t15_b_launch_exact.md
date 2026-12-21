# t15 B worst-reps launch — exact (swarm74 2/7, 2026-12-21)

Scope: this file only. No Lean/git/heavy CAS run by author;
nothing committed/pushed/submitted without Jason approval.
This sheet makes the authorised t15 B slot launch-exact; it
does not launch it. Main runs it foreground, serial heavy
lane, after R4b (defaults_launch order) unless main
re-sequences on the record.

**Authorisation, verbatim chain:** Jason 2026-12-21 08:15 PST
"Defaults go, remember your rules tho" = `3:B+C` (B worst-reps
diag + C1 audit, cap1800 held, A/A′ and any cap >1800 not
authorised); N ceiling, owed by `drafts/defaults_launch.md`
item 3, delegated by Jason ("Your choice") and set by main:
**N ceiling 6200, cap 1800 frozen**. That closes the owed
sub-decision before B returns, as required; EXIT:4 at 6200
does not authorise N=6400 or any rerun — abandon-to-backup /
structural / cap-raise is then a fresh Jason decision.

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1
at s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5,
slack=7, Stage-1/halving diag, not true-Ann; e=29, g=14,
T=68, full reps 4,8,12,16,20,24,28,32 (Branch A y≡0 mod 4).
Measured: full tree N=3460 EXIT:4 at 409.6s, rep32 depth1
hidden loss 4024 > budget 3392, **true Lmax ≥ 4024 censored**,
no t15 cond2 claim exists. EXIT:4 is precision exhaustion,
never a cond2 failure. H2 OPEN.

## 1. What B is (and is not)

Reps **16,32 only** (v₂=4,5; rep32 binding path, rep16
second-worst + calib y0=16) at **N=6200/6210** (budget 6132;
analogue Lmax range 5040–5829, headroom 303 over the top;
wall priced ~880–1900s against cap1800 — top ~100s of the
band does not fit, residual EXIT:124 risk accepted, cap not
raised). Pre-registered **diag-only: export discarded, no
constancy/cond2 claim, no Q-verifier step**. Load-bearing:
the driver computes constancy only over reps run yet labels
it `constancy=mod4`, so a subset export wears a label it did
not earn — quarantine is the DISCARD filename + no verifier
log + STATUS recording Lmax/depth/per-rep losses only.
Design source: `drafts/t15_worst_reps_design.md` (reps16,32
vs rep32-only vs {4,8,16,32} adjudicated there §0; do not
re-litigate in-slot). Fork source: `drafts/t15_exit4_fork.md`
Option B. Warning carried in: `drafts/t15_structural_diag.md`
verdict (5) — slope-scaled transfer puts Lmax ~7000–7500,
above budget 6132, vs absolute-increment 5040–5829. B is
therefore also the discriminator between the two transfers;
EXIT:4 is a priced, informative outcome, not a surprise.

## 2. Gates (all required, in order; any fail = do not launch)

1. **Authorisation on record:** §header chain. If Jason
   instead raises the cap, this sheet is superseded by an A′
   sheet — never launch this block with a bigger cap/N.
2. **Serial slot:** no other heavy GP/Sage/Lean live; main
   hold ≥~35 min foreground (toy+calib ~2 min + tree ≤1800s
   + extraction); no `setsid`/`nohup` detachment.
3. **Memory gate B+D** (defaults item 4, supersedes the
   300Mi gate in the design sheet): MemAvailable ≥1024 MiB
   **and** SwapFree ≥512 MiB at the launch minute, logged,
   re-checked before the tree step; heartbeat + peak-RSS
   recorded. Below either = record and wait; never lowered
   in-slot. (At writing, 2026-12-21 ~08:17 PST:
   MemAvailable 409216 kB, SwapFree 886116 kB — gate FAILS on
   MemAvailable; B is not launchable this minute.)
4. **Pins (verified at writing, re-printed in-block):**
   driver `drafts/stoll_halving_v7.py`
   `5aacec3dc7600403d1a9bea6e8dc61b61d883af1568629fea246033e3f21a7f9`,
   helper `drafts/stoll_halving_hilbert_fast.gp`
   `a5143aeb506c4886165052a47919d44dd38332fb78fd14fa449747c9c4e6da07`,
   Selmer `drafts/t15_selmer_fast_v3.json`
   `ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3`.
   Drift = stop + reprice + toy/calib rerun on new pin.
5. **Norm-audit ref** echoed verbatim:
   `OBLIGATIONS.md:730-row48-norm-audit-star-discharged-corrected-normTest-t15_selmer_fast_v3.gp:706-isoUsed=0`.
6. **Export shape** asserted in-block (cond1=true,
   s=kerDim=5, localDim=rankAug=31, kerSigmaDim=0, sigmaD0≠0,
   isoUsed=depUsed=0, slack=7, kerDimUpper=5,
   certifyMode/Result=0). Test elements verbatim from JSON;
   no `--force`, no `--allow-partition-union`.
7. **Calib-at-y0=16 acknowledged** as the one unexercised
   element; its failure stops the chain (§4).
8. **Binaries/outputs:** gp =
   `/home/hatch/miniforge3/envs/sage/bin/gp`, never bare `gp`;
   PATH pinned; all output names absent (never overwrite;
   `_retry1` + PRIOR_ATTEMPT line if a prior subset attempt
   died). Names below are dated 20261221 and absent at
   writing.

## 3. Exact launch block (main only, foreground)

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
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE FAIL: export shape drift"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 15 and d["branch"] == "A" and d["degree"] == 29
assert s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"]) == 31 and len(s["sigmaMatrix"][0]) == d["kerDim"] == 5
assert s["localDim"] == s["rankAug"] == 31 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"])
assert d["isoUsed"] == 0 and d["depUsed"] == 0 and d["slack"] == 7 and d["kerDimUpper"] == 5
assert d["threshold"] == 12 and d["gate"] == "PASS_threshold" and d["Md0ok"] == 1
assert d["provenance"]["certifyMode"] == 0 and d["provenance"]["certifyResult"] == 0
print("GATE OK cond1=true s=kerDim=5 kerSigmaDim=0 isoUsed=0 slack=7 GRH-conditional")
EOF
memgate() {  # gate B+D, defaults item 4
  avail_kib=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
  swap_kib=$(awk '/^SwapFree:/ {print $2}' /proc/meminfo)
  echo "memGateB avail=$((avail_kib/1024))Mi req>=1024Mi swapFree=$((swap_kib/1024))Mi req>=512Mi"
  [ "$avail_kib" -ge 1048576 ] && [ "$swap_kib" -ge 524288 ] \
    || { echo "GATE FAIL: memGateB; record and wait, never lower in-slot"; return 1; }
}
TOY_LOG=drafts/halving_t15_subsetdiag_toy_v7_20261221.log
CAL_LOG=drafts/halving_t15_subsetdiag_calib16_v7_20261221.log
DIAG_LOG=drafts/halving_t15_subsetdiag16_32_v7_n6200_20261221.log
DIAG_JSON=drafts/stoll_q_t15_subsetdiag16_32_v7_n6200_export_DISCARD.json
for f in "$TOY_LOG" "$CAL_LOG" "$DIAG_LOG" "$DIAG_JSON"; do
  test ! -e "$f" || { echo "GATE FAIL: $f exists; never overwrite"; exit 1; }; done
memgate || exit 1

# Step 1 — toy, N=190, cap600/gp-timeout300 (pin continuity)
{ echo "START t15 subsetdiag toy v7 N190 cap600 gp-timeout300 $(date -u +%FT%TZ) IN-RUN main-held memGateB queue=drafts/t15_b_launch_exact.md GRH-conditional cond1=true s=kerDim=5 isoUsed=0 normAudit=$NORM_AUDIT_REF subset-diag-not-prod export-discarded";
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$TOY_LOG"
timeout 600 python3 drafts/stoll_halving_v7.py --toy-batch --t 15 \
  --selmer-json "$SELMER_JSON" --N 190 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 >> "$TOY_LOG" 2>&1
echo "EXIT:$?" >> "$TOY_LOG"; grep -q "^EXIT:0$" "$TOY_LOG" || exit 1

# Step 2 — calibration at y0=16 (reps[0]), N=190, cap600/gp-timeout300
{ echo "START t15 subsetdiag calib v7 N190 cap600 gp-timeout300 $(date -u +%FT%TZ) IN-RUN main-held disk y==0 mod4 reps=16,32 calib-y0=16 branch A GRH-conditional cond1=true s=kerDim=5 isoUsed=0 normAudit=$NORM_AUDIT_REF subset-diag-not-prod export-discarded";
  free -h; sha256sum drafts/stoll_halving_v7.py "$SELMER_JSON"; } > "$CAL_LOG"
timeout 600 python3 drafts/stoll_halving_v7.py --calibration-only --t 15 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 16,32 \
  --N 190 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> "$CAL_LOG" 2>&1
echo "EXIT:$?" >> "$CAL_LOG"; grep -q "^EXIT:0$" "$CAL_LOG" || exit 1
# expected RESULT: stoll_q_calibration t=15 s=5 y0=16 calib=1 N=190 …; y0!=16 = stop

# Step 3 — subset diagnostic tree reps16,32, N=6200/6210, cap1800/gp-timeout600
memgate || exit 1
{ echo "START t15 SUBSET-DIAG reps16,32 v7 N6200-ceiling cap1800-frozen gp-timeout600 $(date -u +%FT%TZ) IN-RUN main-held memGateB queue=drafts/t15_b_launch_exact.md auth=defaults-B+C+Nceiling6200 no-cond2-claim no-constancy-claim export-DISCARDED no-verifier GRH-conditional cond1=true s=kerDim=5 isoUsed=0 kerDimUpper=5 slack=7 Stage1-not-trueAnn normAudit=$NORM_AUDIT_REF subset-diag-not-prod";
  echo "DISK branch A y==0 mod4 FULL reps=4,8,12,16,20,24,28,32 RUN reps=16,32 ONLY (v2=4,5 worst classes; rep32 binding path)";
  echo "PRICE N6200 budget=6132 hidden>=4024 analogue-Lmax=5040..5829 slope-scaled-Lmax~7000..7500 headroom-over-analogue-top=303 cap1800-held-no-extension";
  free -h;
  sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"; } > "$DIAG_LOG"
( while sleep 60; do echo "HEARTBEAT $(date -u +%FT%TZ) $(grep -c '^NODE' "$DIAG_LOG") NODEs"; done ) &
HB=$!
/usr/bin/time -v timeout 1800 python3 drafts/stoll_halving_v7.py \
  --t 15 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 16,32 \
  --N 6200 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output "$DIAG_JSON" >> "$DIAG_LOG" 2>&1
echo "EXIT:$?" >> "$DIAG_LOG"; kill $HB 2>/dev/null
grep -E "^(RESULT|FAIL|EXIT:)" "$DIAG_LOG" | tail -5
grep -E "Maximum resident|Elapsed" "$DIAG_LOG" | tail -2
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
reps=[16, 32]`, `trust_floor T=68 N=6200 loss_budget=6132`
— reps listing anything else = stop before quoting. Chain
dies with no EXIT in active log: dead attempt, `_retry1`
names + PRIOR_ATTEMPT line, partial losses censored, never
relaunched over the same filenames, no detached relaunch.

## 4. Acceptance — pre-registered readings (fixed before launch)

Bundle for this slot = gate-B readings + RESULT/EXIT verbatim
+ extraction (Step 4) + peak RSS, folded same turn into
STATUS/status sheet with "subset-diag reps16,32
export-discarded GRH-conditional" labels. No verifier exists
for this slot by design; acceptance never includes one.

- **EXIT:0 + RESULT `cond2=1 … N=6200/6210 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0`** proves ONLY:
  measured Lmax over reps16,32 across both stability trees
  (max NODE `loss_from_N` by stage/rep/depth; confirm rep32
  depth reached ≥ rep16 terminal depth, else binding path
  unexercised — record per-rep depth); Y16=Y32 + N/N+10
  stability on those reps; subset depth/|Y|. It prices the
  next decision exactly: prod Np=ceil10(68+Lmax+15), full-tree
  wall ~1750–3100s at Np≈5100–5900 ⇒ cap raise (fresh Jason
  decision) or C1 dedup/split landed first. It does **not**
  prove t15 cond2, full-disk Y/depth/constancy,
  Lmax_subset=Lmax_full, GRH removal, true-Ann, or closure;
  `cond2=1 constancy=mod4` tokens are subset-scoped driver
  labels, never quoted without "subset-diag reps16,32
  export-discarded" in the same sentence. Export stays on
  disk under its DISCARD name (audit trail), never a STATUS
  row. Successor (direct prod vs full diag first) is a fresh
  sheet + decision, never auto-queued.
- **EXIT:4:** hidden loss >6132 (extract max of NODE max,
  embedded deg_w=14=g `loss_from_N=`, 6200−abs_prec; never
  NODE max alone). Slope-scaled transfer (~7000–7500)
  corroborated, absolute-increment falsified. N ceiling 6200
  reached: **no rerun at higher N under defaults**;
  structural route / A′ cap raise / backup route (Coleman
  p=11) becomes a fresh Jason decision with this number in
  hand. Not a cond2 failure.
- **EXIT:124 / missing RESULT:** wall-censored; extract NODE
  max + deepest rep/depth/path as partial censored data.
  Reading: subset wall share >60% or N-scaling worse than
  anchored; C1 split/dedup mandatory before any full-tree
  attempt. No in-slot cap extension.
- **Y16≠Y32 or stable=0:** stop-and-report, major finding;
  never `--allow-partition-union` in-slot; not a cond2
  failure claim (subset scope).
- **Calib fail at y0=16:** chain stops pre-tree; reading is
  calibration normalisation at a new y0, not loss/cond2;
  fallback needs its own sheet, no in-slot `--disk-reps`
  improvisation.
- **`GRH=unknown/0`, preflight drift, EXIT:2:** provenance/
  shape drift = stop, quote nothing, adjudicate; never an
  upgrade, never answered by editing cond1/`--force`.

## 5. C1 audit checklist (swarm lane, parallel; no heavy CAS)

C1 = unique-class dedup: compute one rep per v₂ class
{4,8,16,32} (178/280 = 64% of NODEs on t11/t14 trees,
~36% wall saving ≈ cap overrun) + cheap per-rep verification
for {12,20,24,28}, instead of all 8 reps. Audit must deliver
a soundness verdict with the saving measured, not assumed;
**no driver patch until the audit proves C1 sound**, and any
patch is a further Jason/main decision. B is unaffected
either way (reps16,32 are singleton classes).

- [ ] **Evidence inventory:** within-class identity exact at
  t15 d0/d1 (4=12=20=28, 8=24, losses + pairing vectors to
  the bit, `t15_structural_diag.md` §1); check the same in
  t11/t12/t14 landed logs (note t11-v6 reps8/24 diverged
  623/627 at d1 — v6 mechanism or genuine class-breaking?
  adjudicate, do not wave through).
- [ ] **Theorem or accident:** identify the invariant forcing
  class identity (v₂(rep) determines the subdisk conditioning
  / Mumford-coordinate valuations?) or state plainly that
  none is known and identity is empirical to measured depth.
  Empirical-only ⇒ dedup may price/diag but cannot carry a
  cond2 constancy claim without per-rep verification below.
- [ ] **What must transfer, itemised:** per-rep Y value,
  pairing vector, depth/termination, loss/Lmax contribution,
  stability-tree agreement. For each: proved identical,
  verified cheaply per rep (state the check + its cost), or
  not transferred (⇒ dedup unsound for that consumer).
- [ ] **Per-rep verification design:** exact cheap check for
  skipped reps (e.g. pairing-vector recomputation / Y
  membership) with priced cost per rep; total dedup wall =
  64% tree + verification, measured against the ~36% saving
  claim, not asserted.
- [ ] **Constancy-label integrity:** dedup export must record
  reps computed vs reps verified (`reps_run`/`reps_verified`
  RESULT fields) so it cannot wear an unearned mod-4 label —
  same quarantine problem as B, solved in the driver or not
  at all.
- [ ] **Patch scope if sound:** driver patch + self-test +
  toy/calib rerun on new pins, t15+ only, never retro-applied
  to landed rows; pin-continuity break stated in every
  downstream quote. Split-tree/checkpoint alternative priced
  alongside (`drafts/stoll_checkpoint_design.md` precedent).
- [ ] **Interaction with B's outcome:** if B EXIT:0, C1 is
  what makes prod fit cap1800; if B EXIT:4 (Lmax >6132), C1
  saves wall but not loss — audit states whether dedup still
  matters or structural loss work (addition-first,
  structural diag verdict 2) takes the lane.
- [ ] **Verdict form:** SOUND (theorem) / SOUND-WITH-VERIFY
  (empirical + priced per-rep check) / UNSOUND, each with
  measured wall saving and the exact next decision it prices.
  Anything else is not an audit result.

## 6. Guessed vs measured

- Measured: hidden loss 4024, class table, EXIT:4 wall,
  analogue increments, NODE shares (41% subset, 64% dedup),
  toy/calib walls, pins re-verified at writing, gate-B
  readings at writing, within-class identity at t15 d0/d1.
- Guessed: Lmax range (two transfers disagree by >1500 bits:
  5040–5829 vs ~7000–7500 — B discriminates), subset wall
  880–1900s, calib passes at y0=16, rep32 binding at all
  depths, C1 saving ~36% before verification cost.

## Friction footer

- Slowed by: authorisation state was split across three
  sheets (design: no run authorised; defaults: B+C authorised,
  N ceiling owed; main/Jason exchange: ceiling 6200 set) —
  this sheet had to re-chain them verbatim before the launch
  block could be exact, and the design sheet's 300Mi memGate
  is silently superseded by gate B+D. A launch sheet that
  doesn't restate its authorisation chain + current gate is
  one stale number away from an unauthorised run.
- Guessed: §6 list; in particular B may EXIT:4 on the
  slope-scaled transfer — accepted and pre-registered (§4)
  rather than hidden by treating 5040–5829 as the range.
- Rule that would help: when a defaults/decision pick
  supersedes a gate or ceiling in an older queue sheet, the
  deciding sheet names every superseded number (300Mi→gate
  B+D, N-band→6200 ceiling) in one line, so launch-exact
  sheets copy instead of archaeology; and driver RESULT gains
  `reps_run=[…]` (repeated from fork/design footers — B's
  whole quarantine exists only until that lands).
