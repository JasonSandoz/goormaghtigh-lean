# t15 prod queue TEMPLATE — conditional, placeholders only (H2 swarm44 1/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted without Jason approval.
Source: `drafts/t15_diag_queue_exact.md` §4 (and its §0/§2 labels
and benign loss gate).

**Planning template only; this sheet authorises no run and queues
nothing.** It is not a prod queue sheet. Prod is priced only after
the t15 diag has landed, from t15's own measured `Lmax_diag`, in a
new sheet plus a main/Jason decision. **Never auto-queue prod from
the diag, from this template, or from any forecast.** In particular
the lane-budget forecast `Np̂ = 2690` in
`t15_diag_queue_exact.md` §1 is not a prod price and must not be
launched; the stale prices N=7180 and N=9000 named there likewise
must not be launched.

Labels with every t15 number, same sentence (carried from the
source sheet): **GRH-conditional** (certifyMode=0/certifyResult=0;
certify unattempted), cond1=1 at full basis s=kerDim=5,
kerSigmaDim=0, rankSigma=5, sigmaD0≠0, isoUsed=0, depUsed=0,
kerDimUpper=5, slack=7 (kerDim 5 < threshold 12),
Stage-1/halving, not true-Ann; e=29, g=14, T=68,
exclusions 2^5−2=30, reps 4,8,12,16,20,24,28,32 (Branch A mod-4).
"t15 norm-audit owed" travels with t15 quotes until the landing
discharge is recorded. A prod PASS upgrades none of these labels;
GRH removal, Coleman true-Ann, theory identification and Lean
wiring remain owed after any prod row. A landed t15 prod closes
neither t15, Branch A, nor H2 alone.

## 1. Fill-in placeholders (all required; none pre-filled)

Every `<...>` below is filled by main from the landed diag
log/export/verifier log verbatim when the real prod sheet is
written. Any placeholder left unfilled, or filled from a forecast,
another curve, or a censored/partial loss, means: not queueable,
stop. This template deliberately contains no measured diag values.

```
DIAG_LOG        = <landed diag log path, verbatim>
DIAG_JSON       = <landed diag export path, verbatim>
DIAG_VERIFY_LOG = <diag Q-verifier log path, verbatim>
DIAG_RESULT     = <RESULT line verbatim: stoll_q t=15 s=5 cond2=1
                   tag=q_computed depth=<d> |Y|=<n> N=3460/3470
                   stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0>
DIAG_EXIT       = <must be EXIT:0>
DIAG_VERIFY     = <must be ok=1 and VERIFY_EXIT:0>
LMAX_DIAG       = <per-stage/per-depth Lmax over BOTH stability
                   trees (halve / verify-L_cert / pairing
                   separately); record the overall max used>
DEPTH_DIAG      = <d>
Y_DIAG          = <Y set / |Y|=<n>, verbatim>
MIN_ABS_PREC_DIAG = <min_abs_prec over consumed nodes>
NORM_AUDIT_REF  = <landing-discharge record ref; unset = abort>
DRIVER_SHA      = <stoll_halving_v7.py sha256 at prod-sheet time>
HELPER_SHA      = <stoll_halving_hilbert_fast.gp sha256>
VERIFIER_SHA    = <stoll_q_verifier.py sha256>
SELMER_JSON_SHA = <t15 Selmer export sha256>
DIAG_JSON_SHA   = <diag export sha256>
NP              = <computed in §2, shown with arithmetic>
PROD_LOG        = <new prod log path, must not exist>
PROD_JSON       = <new prod export path, must not exist>
PROD_VERIFY_LOG = <new prod verifier log path, must not exist>
```

Driver/helper/verifier/export pin drift from the diag START header
= stop + reprice (toy/calib rerun mandatory on a new driver sha),
per the source sheet §0/§2. Never hand-edit cond1, no `--force`,
no `--allow-partition-union`, test elements echoed verbatim from
the JSON, never re-selected.

## 2. Prod price (arithmetic shown in the real sheet)

```
Np = ceil10(68 + Lmax_diag + 15)
   = ceil10(68 + <LMAX_DIAG> + 15)
   = <NP>          stability pair <NP>/<NP+10>
```

- `Lmax_diag` is t15's own measured diag loss only (§1). No
  degree scaling, no anchor curve, no forecast substitution.
- Cap 1800s, `--gp-timeout 600` (source §4). Caps are ceilings,
  not predictions. Any cap/N increase is a Jason
  machine-commitment decision made before launch and recorded in
  the START header — never an in-slot extension; expiry = record
  + diagnose.
- If the diag did not land clean (EXIT:4 guard refusal,
  constancy split, EXIT:124, missing RESULT, stable=0, verifier
  ok=0), this template does not apply at all: follow the source
  sheet §4 outcome for that branch under a fresh reprice sheet.
  No downstream row inherits a number from a censored loss.

## 3. Gates (all required, in order, else stop)

1. **Diag landed clean.** §1 placeholders show diag EXIT:0,
   RESULT as above (`GRH=1` expected token; `GRH=unknown`/`GRH=0`
   = provenance drift = stop, never an upgrade), Q-verifier
   ok=1 + VERIFY_EXIT:0. Diag quoted as diag in every quote, no
   cond2 claim from the diag alone.
2. **Decision recorded.** A new prod sheet (not this template)
   plus main/Jason decision to queue at `<NP>`; nothing in this
   file, the diag landing, or elapsed time auto-queues prod.
3. **Slot/order.** No other heavy GP/Sage/Lean job live (one
   heavy CAS at a time); main-held foreground for the full slot,
   no `setsid`/`nohup` detachment and no launching from a turn
   that may end mid-tree. If the hold fragments, defer rather
   than detach.
4. **Norm-audit landing discharge.** `NORM_AUDIT_REF` set and
   echoed into every START header; unset = abort. Silence, the
   corrected-normTest generation half, or this template do not
   substitute.
5. **Pins/shape.** §1 shas match disk; preflight re-asserts
   cond1=true, s=kerDim=5, localDim=rankAug=31, kerSigmaDim=0,
   sigmaD0≠0, isoUsed=depUsed=0, slack=7, kerDimUpper=5,
   certifyMode/Result=0 mechanically. Drift = stop, quote
   nothing, adjudication/re-export.
6. **Memory/outputs/binaries.** memGate available ≥300Mi before
   the prod tree (record avail in START header), gp is
   `/home/hatch/miniforge3/envs/sage/bin/gp` never bare `gp`,
   `PATH` pinned before sage-env python, every wrapper binary
   `test -x`-checked, all prod output names absent (never
   overwrite; re-date/retry-name as needed).
7. **Benign loss gate pre-registered** (source §2 Gate 5,
   recorded in the prod START header so it cannot be
   renegotiated after seeing the result): prod acceptance is
   `Lmax_prod ≤ Lmax_diag+15`, `min_abs_prec ≥ T=68` at every
   consumed node, Y/depth equal to diag, Q-verifier ok=1 on the
   prod export — never exact per-depth loss equality. A shift
   beyond tolerance or a Y change at prod = stop, quote neither
   run as prod, diagnose before any further CAS slot.

## 4. Launch skeleton (main agent only, foreground; NOT runnable as written)

The real prod sheet copies this skeleton, substitutes every
placeholder, and re-verifies Gates 1–7. As written here it must
abort: placeholders are unset by construction.

```sh
cd ~/workspace/goormaghtigh-lean || exit 1
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
# Placeholders — main fills ALL of these in the real prod sheet.
# Any empty value below = abort; this template never auto-queues.
NORM_AUDIT_REF=   # <landing-discharge record ref>
LMAX_DIAG=        # <measured t15 diag Lmax, both stability trees>
NP=               # <ceil10(68 + LMAX_DIAG + 15), arithmetic in sheet>
PROD_LOG=         # <new path, must not exist>
PROD_JSON=        # <new path, must not exist>
PROD_VERIFY_LOG=  # <new path, must not exist>
SELMER_JSON=drafts/t15_selmer_fast_v3.json
for v in NORM_AUDIT_REF LMAX_DIAG NP PROD_LOG PROD_JSON PROD_VERIFY_LOG; do
  eval "[ -n \"\$$v\" ]" || { echo "GATE FAIL: $v unset; template only, prod not queueable"; exit 1; }
done
# Arithmetic re-check: NP must equal ceil10(68 + LMAX_DIAG + 15).
python3 - "$LMAX_DIAG" "$NP" <<'EOF' || { echo "GATE FAIL: Np arithmetic mismatch"; exit 1; }
import math, sys
lmax, np_ = int(sys.argv[1]), int(sys.argv[2])
assert np_ == math.ceil((68 + lmax + 15) / 10) * 10, (lmax, np_)
print(f"GATE OK Np={np_} = ceil10(68 + {lmax} + 15) pair {np_}/{np_+10}")
EOF
test -x "$HOME/miniforge3/envs/sage/bin/gp" && test -x "$(command -v timeout)" \
  || { echo "GATE FAIL: gp/timeout not executable"; exit 1; }
sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp \
  drafts/stoll_q_verifier.py "$SELMER_JSON"
# must match <DRIVER_SHA>/<HELPER_SHA>/<VERIFIER_SHA>/<SELMER_JSON_SHA>
# from the diag START header, else stop+reprice
for f in "$PROD_LOG" "$PROD_JSON" "$PROD_VERIFY_LOG"; do
  test ! -e "$f" || { echo "GATE FAIL: $f exists; never overwrite, re-date/retry-name"; exit 1; }; done
avail_kib=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
echo "memGate avail=$((avail_kib/1024))Mi reqFree=300Mi"
[ "$avail_kib" -ge 307200 ] || { echo "GATE FAIL: memGate avail < 300Mi"; exit 1; }

# Prod tree, pair NP/NP+10, cap1800/gp-timeout600 (Gates 1-7 only)
{ echo "START t15 PROD v7 N$NP cap1800 gp-timeout600 $(date -u +%FT%TZ) IN-RUN main-held reqFree=300Mi queue=<real prod sheet path> GRH-conditional cond1=true s=kerDim=5 isoUsed=0 kerDimUpper=5 slack=7 Stage1-not-trueAnn normAudit=$NORM_AUDIT_REF loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=68-Yequal Lmax_diag=$LMAX_DIAG";
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32";
  echo "PRICE Np=$NP=ceil10(68+$LMAX_DIAG+15) diag=<DIAG_LOG> depth_diag=<DEPTH_DIAG> Y_diag=<Y_DIAG>";
  free -h;
  sha256sum drafts/stoll_halving_v7.py drafts/stoll_halving_hilbert_fast.gp "$SELMER_JSON"; } > "$PROD_LOG"
timeout 1800 python3 drafts/stoll_halving_v7.py \
  --t 15 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N "$NP" --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output "$PROD_JSON" >> "$PROD_LOG" 2>&1
echo "EXIT:$?" >> "$PROD_LOG"; grep -q "^EXIT:0$" "$PROD_LOG" || exit 1

# Q-verifier on the prod export, same slot (prod EXIT:0 only)
{ echo "START t15 prod Q-verifier $(date -u +%FT%TZ) GRH-conditional";
  sha256sum "$PROD_JSON" drafts/stoll_q_verifier.py "$SELMER_JSON";
  echo "CMD python3 drafts/stoll_q_verifier.py $PROD_JSON $SELMER_JSON"; } > "$PROD_VERIFY_LOG"
python3 drafts/stoll_q_verifier.py "$PROD_JSON" "$SELMER_JSON" >> "$PROD_VERIFY_LOG" 2>&1
echo "VERIFY_EXIT:$?" >> "$PROD_VERIFY_LOG"
grep -q "ok=1" "$PROD_VERIFY_LOG" && grep -q "^VERIFY_EXIT:0$" "$PROD_VERIFY_LOG" \
  || { echo "GATE FAIL: Q-verifier not ok=1/VERIFY_EXIT:0; prod not landed"; exit 1; }
echo "CHAIN DONE $(date -u +%FT%TZ) prod=$PROD_LOG export=$PROD_JSON verify=$PROD_VERIFY_LOG"
```

Expected shape (drift = stop): RESULT `stoll_q t=15 s=5 cond2=1
tag=q_computed depth=<DEPTH_DIAG> |Y|=<n> N=<NP>/<NP+10> stable=1
constancy=mod4 calib=1 GRH=1 isoUsed=0`, EXIT:0, verifier ok=1.
Poll RESULT lines, not exit codes alone; missing RESULT = failure
regardless of EXIT:0. `CONFIG/VALIDATION ERROR … cond1 …` +
EXIT:2 = JSON drifted from the pin: stop, quote nothing,
adjudication; never a cond2 failure, never answered by editing
cond1. If the chain dies with no EXIT in the active log, that
attempt is dead — priced for a named retry (`_retry1`, fresh
outputs, PRIOR_ATTEMPT line), never silently relaunched over the
same filenames, and a partial loss in the dead log is censored
data, not an Lmax.

Toy/calib: not repeated here by default (diag slot ran them at
N=190); rerun mandatory if the driver sha changed since the diag
(Gate 5), priced in the real prod sheet, not assumed.

## 5. Outcomes

- **Prod landed + benign gate met** (`Lmax_prod ≤ Lmax_diag+15`,
  `min_abs_prec ≥ 68`, Y/depth equal to diag, verifier ok=1 +
  VERIFY_EXIT:0, RESULT cond2=1 stable=1 calib=1, EXIT:0): prod
  cond2 claimed only with GRH-conditional + s=kerDim=5 +
  isoUsed=0 in the same sentence; closes neither t15, Branch A,
  nor H2 alone. Record RESULT/EXIT verbatim + shas + per-stage
  Lmax/depth/|Y| + norm-audit ref into STATUS/status sheet with
  GRH labels; update the queue sheets' t15 cell to landed state.
  A landed t15 diag also re-anchors t16–t18 via the sequential
  rule — their table N values must not be launched as written.
- **Benign gate missed** (loss shift > +15, min_abs_prec < 68,
  or Y/depth change): stop, quote neither diag nor prod as prod,
  diagnose before any further CAS slot. No widened tolerance, no
  in-slot rerun at a padded N.
- **EXIT:4 / EXIT:124 / missing RESULT / stable=0 / verifier
  ok=0 / constancy split:** record + diagnose under a fresh
  sheet; never export truncated Y, never extend caps in-slot,
  never `--allow-partition-union` in-slot, never quote the diag
  as prod to fill the gap.
- Nothing committed/pushed/submitted without Jason approval.

## 6. Guessed vs measured

- Measured (source sheet): t15 export/cond1/verifier pins, diag
  price N=3460 and its gates, benign loss gate shape.
- Not measured here, by design: `Lmax_diag`, depth, Y, `Np`, prod
  wall — all placeholders until the diag lands. This template
  asserts no prod number.

## Friction footer

- Slowed by: the prod rule lives as one paragraph inside the
  diag sheet's §4, so a template has to re-derive the gate list
  from §0/§2/§4 prose while a main CAS is running and its logs
  are off-limits — placeholders-only is the safe shape, but it
  means the real sheet still needs a careful fill-in pass against
  the landed diag log, with the forecast Np̂=2690 sitting nearby
  as an attractive wrong number to copy.
- Guessed: that toy/calib need not repeat at prod absent driver
  drift (stated as a gate, not assumed silently); that the
  abort-on-unset-placeholder skeleton is the right guard against
  accidental launch vs omitting the launch block entirely —
  chosen because main otherwise re-derives flags under time
  pressure, and the skeleton aborts before any CAS step.
- Rule that would help: every diag queue sheet ships its prod
  template in the same swarm (placeholders + benign gate +
  abort skeleton), so the post-diag turn is fill-in-and-verify
  rather than re-derivation; and forecast prices are always
  written with a `FORECAST-NOT-LAUNCHABLE` tag in the same line.
