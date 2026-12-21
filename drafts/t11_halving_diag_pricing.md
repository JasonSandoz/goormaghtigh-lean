# t11 halving diagnostic pricing — conditional on cond1=1 export, diag N=2100 (swarm22 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
queues nothing by itself; main agent owns the slot decision, one
heavy CAS at a time.

Sources: `drafts/t11_export_queue.md` + `drafts/t11_launch_audit.md`
(pinned constants/gates), `drafts/pari_20261219_t11_selmer_fast1.log`
(v1), `drafts/pari_20261220_t11_selmer_v3.log` (in flight at check:
ends at `v=2 beta y0=5/4 span=3/10`, no RESULT, no
`drafts/t11_selmer_fast_v3.json`, no verify log yet); anchors
`drafts/t10_halving_diag_pricing.md`, `drafts/t9_halving_diag_pricing.md`,
`drafts/halving_t10_diag_v6_n2000_20261220.log` (landed since t9
sheet), `drafts/cond2_rollout_remaining.md` §2 (t11 row: order 3,
excl 14, e=21/T=52, amb 26, slack 4); driver
`drafts/stoll_halving.py` (sha256 `82e9b5ec…e7bd`) + helper
`drafts/stoll_halving_hilbert_fast.gp` (`a5143aeb…da07`), shas
rechecked at writing. No `drafts/halving_t11*` /
`drafts/stoll_q_t11*` existed at check.

**Verdict: conditional price only. Once a schema-v2 t11 export
lands with cond1=true (full kernel basis, s=kerDim) and verifier
PASS, and Gate 0 (§3) passes: toy+calibration at N=150, then ONE
diagnostic tree at N=2100 (stability pair 2100/2110), outer cap
1800s, `--gp-timeout 600`. Diag = pricing data only, no PASS
claim, never quoted as prod. Until then NO-GO at every N: the v1
`cond1=1` is not canonical (sigma wrt `<d0>` only, s=1, not the
4-dim kernel — export queue §0 / launch audit §1), and the v3 run
had produced no export at check. If v3 lands cond1=false (the t9
outcome), this sheet stays blocked exactly as
`t9_halving_diag_pricing.md` §1 describes — driver validation
refuses before toy/calib/tree, no N or `--force` fixes it, and the
fix is adjudication/re-export or a non-Stoll route, not halving.**

## 1. t11 inputs (pinned; export-dependent tokens marked)

- Branch A, t=11, genus 10, degree e=21, ambientDim=26,
  S_fin=[2,3,1933,13128136722805800971319222468217],
  modelBadPrimes=[2,1933,P29], omitted=[] required (269 rule),
  targets [10,4,4,3], M 26x26, sigma localDim=23=2t+1.
- Expected from v1 measurement (to be re-earned by v3, not
  assumed): rank=22, kerDim=4 < threshold=8, slack=4,
  kerDimUpper=4, isoUsed=0, depUsed=0, clgp=[1,[],[]], fu=10,
  d0=[1,1,1,0,1,0,0,0,0,0,0,0,…] (26 entries, export queue §1).
  d0Coords / kerSigmaDim / sigmaD0 weight are **unknown until the
  v3 JSON lands** — §4 gates read them off the export, never off
  v1. If s=kerDim=4 as expected: exclusion count 2^4−2=14,
  cond2 not vacuous (s≥2) and not pre-settled.
- **GRH-conditional, in every claim, same sentence:** certify
  mode=0/result=0 by construction; clgp trivial / fu=10 are GRH
  (`bnfinit` uncertified; t11 certify EXIT:124 @900s on record).
  Verifier warnings travel too (accept 2–3 only, from {GRH
  class/units, quadpair/divpoly exporter-asserted, fieldDisc
  cofactor}, launch audit F4). A halving PASS upgrades none of
  these labels; isoUsed>0 in the landed export would demote
  kerDim to kerDimUpper-only quoting and must be named in §4's
  claim sentence (expected 0).
- Trust floor T = 2e+10 = 4t+8 = **52** (driver `trust_floor`,
  checked before any pairing vector is consumed). Loss budget at
  N is N−52.
- Disk: Branch A mod-4, reps 4,8,12,16,20,24,28,32 — measured
  constancy shape at t5/t6/t8/t10 (rollout §2.1: reuse until a
  curve splits; never Branch B mod-8 reps 4,12,20,28).
  `--branch A`.

## 2. Pricing N=2100 (overshoot, not interpolation)

Measured Branch A depth-4 anchors (diag Lmax = max NODE
loss_from_N over both stability trees):

| curve | g | e | T | s | diag N | Lmax | prod N |
|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 600 | 567 | 610 |
| t5 | 4 | 9 | 28 | 2 | 1400 | 854 | 900 |
| t8 | 7 | 15 | 40 | 3 | 1400 | 1225 | 1280 |
| t10 | 9 | 19 | 48 | 2 | 2000 | 1271 | 1340 |
| **t11** | **10** | **21** | **52** | **4 exp.** | **2100** | **?** | ceil10(52+Lmax+15) |

(t10 row is new since the t9 sheet: diag RESULT cond2=1 depth=4
|Y|=4 N=2000/2010 stable=1, Lmax=1271 recomputed from NODE lines,
prod 1340=ceil10(48+1271+15) landed EXIT:0. It supersedes t8 as
worst anchor and confirms the overshoot standard — budget 1952
measured Lmax 1271 in one rung, ~166s wall.)

- Genus interpolation is void (`t5_diag_reprice.md` §2.1: loss is
  per-curve conditioning, not a genus function; s=4 buys nothing
  predictable about tree shape/depth). N is deliberate overshoot
  from the worst anchor: t10 Lmax=1271 scaled by degree ratio
  21/19 ≈ 1405, +T 52 ⇒ ≈1457 before conditioning surprise.
  **N=2100** (budget 2048 = 1.61× t10 Lmax, 1.67× t8 Lmax)
  leaves ≈643 bits headroom over the degree-scaled anchor, and
  sits one rung above t10's 2000 in line with e=21>19 (t9 e=17
  priced 1800 on the same ladder). s=4 vs t10's s=2 is priced as
  node-count risk inside that headroom, not as a loss formula.
- Overshoot is cheap, undershoot costs a slot per node: t10 diag
  at N=2000 took ~166s against an 1800s cap. One rung at N=2100
  is the cheap option even if Lmax lands near t6's 567.
- Depth is a measurement, not an assumption: Branch A rows are
  depth 4 / |Y|=4 so far (t10 included), but the sheet does not
  claim t11's; `--depth-cap 40` stays a FAIL cap, not a target.
- Toy/calib N=150 = T+98, on the t5/t8/t9/t10 ladder
  (100/120/130/140): enough for calibration pairing at y0=4, far
  below any tree budget. Toy/calib PASS says nothing about tree N.
- Caps: outer **1800s**, `--gp-timeout 600` (t9/t10 caps; rollout
  §2.1 expects at least t8 scale for t≥9, t11 is e=21/N=2100 with
  two stability trees). Caps are ceilings, not predictions;
  expiry = record + diagnose, never silently extend — beyond cap
  is a Jason machine-commitment decision.

## 3. Exact commands (main agent only, one heavy CAS at a time; DO NOT RUN until Gate 0 passes)

**Gate 0 (all required, else stop — this is the cond1 gate):**
(i) v3 export landed: RESULT line in its log (missing RESULT =
fail at any EXIT), `drafts/t11_selmer_fast_v3.json` present,
verifier PASS 0 errors in `drafts/t11_v3_verify.log` (launch
audit §3 Step 4 shape, no `--canonical`); (ii) that JSON has
`stollSigma.cond1=true`, s=kerDim, localDim=rankAug=23,
sigmaD0≠0 — enforced mechanically by the pre-check below, which
fails today (no JSON) by design; if the adjudicated export is a
later file, substitute its path for `SELMER_JSON` and record its
sha256, every other token unchanged; (iii) no newer landed diag
(e.g. a t9 unblock) has an Lmax repricing §2; (iv) no other heavy
GP/Sage/Lean job live, `free -h` recorded, outputs absent,
driver/helper shas match §0 pins or stop and reprice. No
`--force`, no `--allow-partition-union`, no re-selected test
elements — the JSON is echoed verbatim. Never hand-edit cond1:
that is exactly the vacuous-cond1 failure the full-basis gate
exists to stop (v1's s=1 cond1 is the cautionary instance).

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
SELMER_JSON=drafts/t11_selmer_fast_v3.json   # Gate 0: substitute adjudicated cond1=true export if later
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE0 FAIL: no cond1=true export / shape drift; t11 halving stays blocked"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 11 and s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"][0]) == d["kerDim"], "s != kerDim"
assert s["localDim"] == s["rankAug"] == 23 and s["complete"] is True
assert any(s["sigmaD0"]), "sigmaD0 zero"
print("GATE0 OK cond1=true s=kerDim=%d kerSigmaDim=%s isoUsed=%s" % (d["kerDim"], s["kerSigmaDim"], d.get("isoUsed")))
EOF
test ! -e drafts/halving_t11_toy_v6_20261220.log
test ! -e drafts/halving_t11_calib_v6_20261220.log
test ! -e drafts/halving_t11_diag_v6_n2100_20261220.log
test ! -e drafts/stoll_q_t11_diag_v6_n2100_export.json

# Step 1 — toy (cap 600s; only after Gate 0)
{ echo "START t11 toy v6 $(date -u +%FT%TZ) pricing drafts/t11_halving_diag_pricing.md GRH-conditional cond1-export"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t11_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 11 \
  --selmer-json "$SELMER_JSON" --N 150 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t11_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t11_toy_v6_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t11 calib v6 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t11_calib_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 11 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 150 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t11_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t11_calib_v6_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0)
{ echo "START t11 DIAGNOSTIC v6 N2100 cap1800 gp-timeout600 $(date -u +%FT%TZ) pricing drafts/t11_halving_diag_pricing.md overshoot-from-t10-Lmax1271 no-PASS-claim GRH-conditional"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t11_diag_v6_n2100_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 11 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 2100 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t11_diag_v6_n2100_export.json \
  >> drafts/halving_t11_diag_v6_n2100_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t11_diag_v6_n2100_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export.)

## 4. Gates (conditional on Gate 0; s/kerSigmaDim/isoUsed from the landed export)

- **Toy gate:** preflight `t=11 s=<s> kerDim=<s>
  kerSigmaDim=<k> rankSigma=<s−k> sigmaD0_nonzero=1
  mode=toy_batch … N=150 floor=52`, RESULT `stoll_q_toy t=11
  s=<s> mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=21
  newton_f=1 nprimes=1 pass=1`, EXIT:0. Anything else = stop;
  do not run calib/tree on a failed toy. A
  `CONFIG/VALIDATION ERROR: … cond1=… is not true` + EXIT:2 at
  any step means Gate 0 was bypassed or the JSON drifted — stop,
  quote nothing, return to adjudication; never a cond2 failure,
  never answered by editing cond1.
- **Calib gate:** RESULT `stoll_q_calibration t=11 s=<s> y0=4
  calib=1 N=150 newton_e=21 …`, EXIT:0. Else stop.
- **Diag preflight:** `t=11 s=<s> kerDim=<s> kerSigmaDim=<k>
  rankSigma=<s−k> sigmaD0_nonzero=1 mode=tree
  cond2_tag=q_computed N=2100 floor=52
  reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=52 N=2100 loss_budget=2048`; anything else =
  stop before tree. (Expected s=4/k=0; if the export lands
  s≠4, exclusion count 2^s−2 and every s-token update from that
  export; N, T, caps, disk do not.)
- **Diag success:** RESULT `stoll_q t=11 s=<s> cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=2100/2110 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=<i>` + EXIT:0.
  (`GRH=1` is the expected token — driver derives it from "GRH"
  in provenance flags, C19/t10 pattern; `GRH=unknown`/`GRH=0`
  means provenance drift = stop, never quote as an upgrade.)
  Record Lmax = max NODE loss_from_N over **both** stability
  trees, depth, |Y|; label **diag** in every quote, never prod.
  Then prod is priced, not auto-queued:
  `Np = ceil10(52 + Lmax + 15)`, fresh tree, export
  `drafts/stoll_q_t11_export.json`, Q-verifier
  (`drafts/stoll_q_verifier.py`) ok=1 same slot; claim wording
  carries GRH-conditional + isoUsed + witness-warning labels in
  one sentence. Cond2 alone closes neither t11, Branch A, nor H2
  (Coleman true-Ann, GRH removal via δ≤slack=4, theory
  identification, Lean wiring remain).
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=10=g diagnostic,
  `2100 − abs_prec` for any negative-abs_prec leading
  coefficient) — **not** NODE max alone, **not** any deg_w<10
  rejected-candidate loss (`t5_diag_reprice.md` §4 rule).
  Record failing rep/depth/path, stop, reprice from per-depth
  increments + remaining tree; **no automatic rerun, no +60
  ladder, no widened tolerance/trust floor.** An EXIT:4 at
  budget 2048 would mean t11 conditioning is >1.61× t10's — a
  finding to report; one-escalation-rung-max (rollout §2.1)
  before any second diag.
- **Constancy split** (reps disagree mod 4): stop; partition-
  union only under its own priced sheet/main decision, never by
  adding `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0:** record + diagnose;
  never export truncated Y, never extend caps in-slot.
- **Bookkeeping same turn (main):** RESULT lines verbatim +
  shas + Lmax/depth/|Y| into STATUS/status sheet with GRH
  labels; rollout table t11 cell updated. Nothing
  committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: t11's cond1 state is three-layered (v1 cond1=1 invalid
  at s=1, v3 in flight with no RESULT/JSON at check, t9's landed
  cond1=0 as the live failure mode), so the sheet had to price a
  diag that is not yet queueable without reading as queueable;
  t10's diag also landed between the t9 sheet and this one,
  moving the worst anchor 1225→1271 and retiring t9 sheet's
  "t10 running, no RESULT" row.
- Guessed: N=2100 itself (degree-scaled t10 anchor + ~643
  headroom, one rung over t10), depth-4/|Y|=4 shape by Branch A
  analogy, caps 1800/gp600 inherited from t9/t10, s=4/k=0/
  isoUsed=0 carried as expectations from v1 — all labelled;
  Gate 0 + §4 read every export-dependent token off the landed
  JSON and treat depth/Lmax/elapsed as measurements.
- Rule: a conditional diag sheet must name which artefact would
  falsify its condition (here: v3 landing cond1=false, t9-style)
  and gate its commands mechanically on that artefact, and must
  refresh its anchor table from any diag that landed since the
  previous curve's sheet — stale "running" rows otherwise price
  the next curve off a superseded worst case.
