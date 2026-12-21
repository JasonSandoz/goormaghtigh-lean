# t12 halving diagnostic pricing — cond1=true s=7 landed, diag N=5000 (swarm25 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
queues nothing by itself; main agent owns the slot decision, one
heavy CAS at a time, and t12 queues behind the in-flight t11
N=4200 escalation diag (Gate 0(iii)).

Sources: `drafts/t12_selmer_fast_v3.json` (sha256
`b5efe3fd…fb01`) + `drafts/pari_20261220_t12_selmer_v3.log`
(EXIT:0, RESULT below) + `drafts/t12_v3_verify.log` (PASS,
0 errors, 3 warnings); `drafts/t12_export_queue.md` /
`drafts/t12_launch_audit.md` (pinned constants/gates); driver
`drafts/stoll_halving.py` (sha256 `82e9b5ec…e7bd`) + helper
`drafts/stoll_halving_hilbert_fast.gp` (`a5143aeb…da07`), shas
rechecked at writing; anchors `drafts/t11_halving_diag_pricing.md`,
`drafts/t11_diag_reprice.md` + `drafts/halving_t11_diag_v6_n2100_20261220.log`
(EXIT:4 saturated) + `drafts/halving_t11_diag_v6_n4200_20261220.log`
(in flight at check, no RESULT/EXIT yet),
`drafts/halving_t10_diag_v6_n2000_20261220.log` (Lmax=1271),
`drafts/cond2_rollout_remaining.md` §2 (t12 row: order 4,
excl 126, e=23/T=56, amb 39, slack 2), `drafts/t5_diag_reprice.md`.
No `drafts/halving_t12*` / `drafts/stoll_q_t12*` existed at check.

**Verdict: GO-priced, not queued. The export already landed
cond1=true at full basis s=kerDim=7, so unlike t9 (cond1=0
blocked) and t11-at-pricing (v3 in flight), no adjudication gate
remains: toy+calibration at N=160, then ONE diagnostic tree at
N=5000 (stability pair 5000/5010), outer cap 1800s,
`--gp-timeout 600`, once Gate 0 (§3) passes — chiefly that the
t11 N=4200 diag has landed and does not reprice §2. Diag =
pricing data only, no PASS claim, never quoted as prod. The
pre-t11 ladder (t9 1800 / t10 2000 / t11 2100, +100/rung) is
void for t12: t11 saturated budget 2048 at depth 1, so t12 is
priced off t11's censored loss, not off t10's Lmax.**

## 1. t12 inputs (landed export, verbatim)

- Branch A, t=12, genus 11, degree e=23, ambientDim=39,
  S_fin = modelBadPrimes = [2, 3, 131, 1093, 1677323,
  30156950740058633], omitted=[], `minimalS=null`, targets
  [11,4,4,5,2,6], rank(M)=32, kerDim=7 < threshold=9, slack=2,
  kerDimUpper=7, Md0ok=1, kerEqD0=0, clgp=[1,[],[]] /
  fuCount=11, isoUsed=0, depUsed=0, gate=PASS_threshold,
  kernelCertOk=1. RESULT: `rank=32 kerDim=7 threshold=9 slack=2
  kerDimUpper=7 gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=0 certifyResult=0 sigma_rank=25/25 cond1=1 g0ok=1
  isoUsed=0 depUsed=0 clgp=[1, [], []]`, EXIT:0.
- stollSigma: prime 2, localDim=25=2t+1, rankAug=25/25,
  complete, sigmaMatrix 25x7 so **s=kerDim=7** (full kernel
  basis, not a `<d0>`-only s=1), kerSigmaDim=0,
  kerSigmaBasis=[], **cond1=true**, g0ok=1,
  d0Coords=[0,0,0,1,0,1,0],
  sigmaD0=[0,0,0,0,0,0,0,0,0,0,0,0,0,1,0,1,1,0,0,0,1,0,0,1,0]
  (weight 6, nonzero). Exclusion count 2^7−2=**126** — largest
  of the remaining curves (rollout §2); cond2 is far from
  vacuous and not pre-settled. rankSigma = s−kerSigmaDim = 7.
- **GRH-conditional, in every claim, same sentence:**
  certifyMode=0/certifyResult=0; clgp trivial / fu=11 are GRH
  (`bnfinit` uncertified; t9–t12 certify EXIT:124 @900s on
  record). Verifier's 3 warnings travel too: {GRH class/units,
  fieldDisc large cofactor unresolved by trial division,
  6 quadpair + 5 divpoly witnesses exporter-asserted
  (square-in-extension not independently rechecked)}. A halving
  PASS upgrades none of these labels.
- Trust floor T = 2e+10 = 4t+8 = **56** (driver `trust_floor`,
  checked before any pairing vector is consumed). Loss budget
  at N is N−56.
- Disk: Branch A mod-4, reps 4,8,12,16,20,24,28,32 — measured
  constancy shape at t5/t6/t8/t10 and through t11 depth 1
  (rollout §2.1: reuse until a curve splits; never Branch B
  mod-8 reps 4,12,20,28). `--branch A`.

## 2. Pricing N=5000 (off t11's censored loss, not the ladder)

Measured/forecast Branch A anchors (diag Lmax = max NODE
loss_from_N over both stability trees, unless censored):

| curve | g | e | T | s | diag N | Lmax | prod N |
|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 600 | 567 | 610 |
| t5 | 4 | 9 | 28 | 2 | 1400 | 854 | 900 |
| t8 | 7 | 15 | 40 | 3 | 1400 | 1225 | 1280 |
| t10 | 9 | 19 | 48 | 2 | 2000 | 1271 | 1340 |
| t11 | 10 | 21 | 52 | 4 | 2100 | **≥2073 censored, forecast ≳3430** | ? |
| t11 esc. | 10 | 21 | 52 | 4 | 4200 | in flight | ? |
| **t12** | **11** | **23** | **56** | **7** | **5000** | **?** | ceil10(56+Lmax+15) |

- Why the ladder is void: t11 at N=2100 EXIT:4'd at depth 1
  (rep16 root/D0 halve; pairing vec 0, divisible class —
  precision exhaustion, never a cond2 failure). NODE max 1464
  understated the binding loss: hidden loss ≥2073
  (2100 − abs_prec 27 in the deg_w=10 diagnostic), saturated
  against budget 2048, and the remaining-tree forecast is
  Lmax ≳3430 (`t11_diag_reprice.md` §4: 2494 + 2·468). t11's
  d0 double-back at rep32 (1319) already exceeded t10's
  whole-tree Lmax. Any t12 N derived from t10 (e.g. 2200 by
  ladder, budget 2144) would sit below t11's *forecast* loss
  before t12's own conditioning is even sampled.
- Genus/degree interpolation is still not a formula
  (`t5_diag_reprice.md` §2.1: loss is per-curve conditioning);
  degree scaling is used only to size overshoot off the worst
  anchor. t11 forecast 3430 scaled by 23/21 ≈ 3757, +T 56 ⇒
  ≈3813 before conditioning surprise. **N=5000** (budget 4944
  = 1.44× t11 forecast, 1.18× t11 escalation budget 4148)
  leaves ≈1187 bits headroom over the degree-scaled forecast,
  absorbing (a) censoring excess in t11's ≥2073 (the true t11
  Lmax is unknown until N=4200 lands), (b) a t11→t12
  conditioning step of the size t10→t11 just exhibited, and
  (c) s=7 node-count risk (126 exclusions vs t11's 14) priced
  as headroom, not as a loss formula — s has bought no tree
  shape change so far (t11 shape through d1 = t6/t8/t10), but
  depth/|Y| for t12 are measurements, not claims.
- Overshoot is cheap, undershoot costs a slot per node: t11
  failed in ~76s, t10 diag at N=2000 took ~166s against an
  1800s cap. One rung at N=5000 is the cheap option even if
  Lmax lands near t10's 1271; a saturated EXIT:4 here would
  itself be the finding (conditioning >1.44× t11 forecast).
- Toy/calib N=160 = T+104, on the t5/t8/t9/t10/t11 ladder
  (100/120/130/140/150): enough for calibration pairing at
  y0=4, far below any tree budget. Toy/calib PASS says nothing
  about tree N.
- Caps: outer **1800s**, `--gp-timeout 600` (t9/t10/t11 caps,
  unchanged at N=4200 for t11). Caps are ceilings, not
  predictions; expiry = record + diagnose, never silently
  extend — beyond cap is a Jason machine-commitment decision.
  `--depth-cap 40` stays a FAIL cap, not a target.

## 3. Exact commands (main agent only, one heavy CAS at a time; DO NOT RUN until Gate 0 passes)

**Gate 0 (all required, else stop):** (i) export identity:
`drafts/t12_selmer_fast_v3.json` sha256 `b5efe3fd…fb01`,
RESULT line + EXIT:0 in `drafts/pari_20261220_t12_selmer_v3.log`,
verifier PASS 0 errors in `drafts/t12_v3_verify.log` — all
already on disk; the pre-check below re-enforces cond1=true,
s=kerDim=7, localDim=rankAug=25, sigmaD0≠0 mechanically. If a
later adjudicated export supersedes this JSON, substitute its
path for `SELMER_JSON`, record its sha256, and re-derive every
s/kerSigmaDim/isoUsed token in §4 from it; N/T/caps/disk do not
change. (ii) driver/helper shas match §0 pins or stop and
reprice. (iii) **t11 N=4200 diag has landed** (RESULT or EXIT
in its log) and does not reprice §2: if its measured Lmax
exceeds 4148−718=3430 by enough that degree-scaled
Lmax·23/21 + 56 > 5000−500 (i.e. t11 Lmax ≳4060), or it
EXIT:4s saturated again, stop and reprice t12 from that
measurement before running — do not run N=5000 into a known
undershoot. If t11 Lmax ≤ ~4060, proceed as written and record
the t11 Lmax in the diag START header. (iv) no other heavy
GP/Sage/Lean job live, `free -h` recorded, outputs absent.
No `--force`, no `--allow-partition-union`, no re-selected test
elements — the JSON is echoed verbatim. Never hand-edit cond1.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
SELMER_JSON=drafts/t12_selmer_fast_v3.json
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE0 FAIL: export shape drift; t12 halving not queueable as priced"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 12 and s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"]) == 25 and len(s["sigmaMatrix"][0]) == d["kerDim"] == 7, "s != kerDim=7"
assert s["localDim"] == s["rankAug"] == 25 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"]), "kerSigmaDim/sigmaD0 drift"
assert d["isoUsed"] == 0 and d["depUsed"] == 0 and d["slack"] == 2
print("GATE0 OK cond1=true s=kerDim=7 kerSigmaDim=0 isoUsed=0 slack=2")
EOF
test ! -e drafts/halving_t12_toy_v6_20261220.log
test ! -e drafts/halving_t12_calib_v6_20261220.log
test ! -e drafts/halving_t12_diag_v6_n5000_20261220.log
test ! -e drafts/stoll_q_t12_diag_v6_n5000_export.json

# Step 1 — toy (cap 600s; only after Gate 0)
{ echo "START t12 toy v6 $(date -u +%FT%TZ) pricing drafts/t12_halving_diag_pricing.md GRH-conditional cond1=true s=7"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t12_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 12 \
  --selmer-json "$SELMER_JSON" --N 160 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t12_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t12_toy_v6_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t12 calib v6 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t12_calib_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 12 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 160 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t12_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t12_calib_v6_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0)
{ echo "START t12 DIAGNOSTIC v6 N5000 cap1800 gp-timeout600 $(date -u +%FT%TZ) pricing drafts/t12_halving_diag_pricing.md overshoot-off-t11-forecast3430 no-PASS-claim GRH-conditional cond1=true s=kerDim=7 isoUsed=0"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t12_diag_v6_n5000_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 12 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 5000 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t12_diag_v6_n5000_export.json \
  >> drafts/halving_t12_diag_v6_n5000_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t12_diag_v6_n5000_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export.)

## 4. Gates

- **Toy gate:** preflight `t=12 s=7 kerDim=7 kerSigmaDim=0
  rankSigma=7 sigmaD0_nonzero=1 mode=toy_batch … N=160
  floor=56`, RESULT `stoll_q_toy t=12 s=7 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=23 newton_f=1 nprimes=1
  pass=1`, EXIT:0. Anything else = stop; do not run calib/tree
  on a failed toy. A `CONFIG/VALIDATION ERROR: … cond1=… is not
  true` + EXIT:2 at any step means the JSON drifted from the
  Gate 0 pin — stop, quote nothing, return to adjudication;
  never a cond2 failure, never answered by editing cond1.
- **Calib gate:** RESULT `stoll_q_calibration t=12 s=7 y0=4
  calib=1 N=160 newton_e=23 …`, EXIT:0. Else stop.
- **Diag preflight:** `t=12 s=7 kerDim=7 kerSigmaDim=0
  rankSigma=7 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
  N=5000 floor=56 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=56 N=5000 loss_budget=4944`; anything else =
  stop before tree.
- **Diag success:** RESULT `stoll_q t=12 s=7 cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=5000/5010 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0` + EXIT:0. (`GRH=1`
  is the expected token — driver derives it from "GRH" in
  provenance flags, C19/t10 pattern; `GRH=unknown`/`GRH=0`
  means provenance drift = stop, never quote as an upgrade.)
  Record Lmax = max NODE loss_from_N over **both** stability
  trees, depth, |Y|; label **diag** in every quote, never prod.
  Then prod is priced, not auto-queued:
  `Np = ceil10(56 + Lmax + 15)`, fresh tree, export
  `drafts/stoll_q_t12_export.json`, Q-verifier
  (`drafts/stoll_q_verifier.py`) ok=1 same slot; claim wording
  carries GRH-conditional + isoUsed=0 + the 3 verifier-warning
  labels in one sentence. Cond2 alone closes neither t12,
  Branch A, nor H2 (Coleman true-Ann, GRH removal via
  δ≤slack=2 — tight, theory identification, Lean wiring
  remain). Note slack=2 makes t12's GRH-removal δ budget the
  joint-tightest with t9; a cond2 PASS does not relax it.
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=11=g diagnostic,
  `5000 − abs_prec` for any negative/low-abs_prec leading
  coefficient) — **not** NODE max alone, **not** any deg_w<11
  rejected-candidate loss (`t5_diag_reprice.md` §4 rule; t11
  understated by ≥609 bits on NODE max alone). Record failing
  rep/depth/path, stop, reprice from per-depth increments +
  remaining tree; **no automatic rerun, no +60 ladder, no
  widened tolerance/trust floor.** An EXIT:4 at budget 4944
  would mean t12 conditioning is >1.44× t11's forecast — a
  finding to report; one-escalation-rung-max (rollout §2.1)
  before any second diag, sized by a reprice sheet off the
  extracted hidden loss, not by doubling reflexively.
- **Constancy split** (reps disagree mod 4): stop; partition-
  union only under its own priced sheet/main decision, never by
  adding `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0:** record + diagnose;
  never export truncated Y, never extend caps in-slot.
- **Bookkeeping same turn (main):** RESULT lines verbatim +
  shas + Lmax/depth/|Y| into STATUS/status sheet with GRH
  labels; rollout table t12 cell updated. Nothing
  committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: the anchor moved twice inside one pricing cycle —
  t11's sheet priced 2100 off t10, t11 then saturated at depth
  1 and repriced to 4200 with only a censored ≥2073/forecast
  ≳3430, and that escalation was still in flight (no
  RESULT/EXIT) while this sheet was written, so t12's N rests
  on a forecast, not a measured Lmax; Gate 0(iii) exists
  precisely so the landed t11 number can veto N=5000 before
  the slot is spent.
- Guessed: N=5000 itself (degree-scaled t11 forecast + ~1187
  headroom), depth-4/|Y|=4 shape by Branch A analogy, caps
  1800/gp600 inherited unchanged, s=7 priced as headroom rather
  than loss — all labelled; depth/Lmax/elapsed are
  measurements, and §4's EXIT:4 extraction rule is pre-registered
  so a saturated rung still yields a repriceable number.
- Rule: after a saturated EXIT:4, the next curve's diag sheet
  must price off the censored hidden loss + remaining-tree
  forecast (never the pre-failure ladder or NODE max alone)
  and must gate its commands on the escalation rung landing,
  with an explicit numeric veto threshold — otherwise the
  queue spends its next slot re-measuring an undershoot the
  previous curve already paid to reveal.
