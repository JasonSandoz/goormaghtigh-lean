# t15 halving diagnostic pricing — conditional on cond1 + norm-audit discharge, diag N=9000, t11 veto FIRED (swarm27 8/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
queues nothing by itself; main agent owns the slot decision, one
heavy CAS at a time, and t15 queues behind t12/t14 in rollout
order (`drafts/t15_export_queue.md` header: order 6, after
t10→t9→t11→t12→t14; `drafts/cond2_rollout_remaining.md` §2 row
`t15*`, excl 30, e=29/T=68, slack 7).

Sources: `drafts/t15_export_queue.md` (pinned constants/gates,
norm-audit star §0), `drafts/pari_20261219_t15_selmer_fast1.log`
(v1), `drafts/t15_selmer_fast_v3.gp` (generated, sha256
`8e57939c…a1043cb`, rechecked at writing; corrected normTest at
line 706, no as-executed residue entries — see Gate A),
`drafts/pari_20261220_t15_selmer_v3.log` (in flight at check:
START 2026-12-20T10:40:58Z, disc/index/sign/clgp/dec lines match
export queue §1, ends in gram2 b idx=31, no RESULT, no EXIT, no
`drafts/t15_selmer_fast_v3.json`, no verify log yet); anchors
`drafts/t14_halving_diag_pricing.md` (N=8000, veto-gated),
`drafts/t12_halving_diag_pricing.md`, `drafts/t11_diag_reprice.md`,
`drafts/halving_t11_diag_v6_n2100_20261220.log` (EXIT:4,
hidden ≥2073), `drafts/halving_t11_diag_v6_n4200_20261220.log`
(EXIT:4, hidden ≥4194), `drafts/status_2217.md` (t11 STOP
ruling), `drafts/halving_t10_diag_v6_n2000_20261220.log`
(Lmax=1271); driver `drafts/stoll_halving.py` (sha256
`82e9b5ec…e7bd`) + helper `drafts/stoll_halving_hilbert_fast.gp`
(`a5143aeb…da07`), shas rechecked at writing. No
`drafts/halving_t15*` / `drafts/stoll_q_t15*` existed at check.

**Verdict: conditional price only, and currently NO-GO three
ways. Exact price, once all gates clear: toy+calibration at
N=190, then ONE diagnostic tree at N=9000 (stability pair
9000/9010), outer cap 1800s, `--gp-timeout 600`. Gate A
(cond1 + norm-audit star): a schema-v2 t15 export must land
with cond1=true at full kernel basis s=kerDim=5, verifier
PASS, and the norm-audit star discharged per export queue
§0/§2/§4 gate 5 — at check the v3 run had produced no export,
and the v1 `cond1=1` is not canonical (sigma wrt `<d0>` only,
s=1, not the 5-dim kernel — export queue §0). Gate B (t11
veto, §3 Gate 0(iii)): FIRED — t11's N=4200 escalation EXIT:4'd
saturated again (hidden loss ≥4194 > budget 4148,
rep32/depth1), which under `drafts/t11_diag_reprice.md` /
`drafts/status_2217.md` is STOP: no ladder, no widened
tolerance, no cond2 claim; t12's N=5000 and t14's N=8000 are
vetoed as priced ahead of t15, and t15 does not leapfrog them.
Gate C (order): t12/t14 diag repriced/run, or main records why
t15 goes first. Until the t11 stop is lifted by a documented
main/Jason decision of the form §3 specifies, the commands in
§3 must not run at any N, even if cond1 lands true tomorrow.
Diag = pricing data only, no PASS claim, never quoted as prod.**

## 1. t15 inputs (pinned; export-dependent tokens marked)

- Branch A, t=15, genus 14, degree e=29, ambientDim=38,
  S_fin = modelBadPrimes = [2,3,3559559,338336653,43188611737,
  3606249139079] (all model-bad, no anchor), omitted=[]
  required, targets [14,3,3,4,4,3], M 38x38, sigma
  localDim=31=2t+1, minimalS=null required (3 ramified,
  v3(disc)=28; a non-null minimalS is a generator/verifier
  mismatch = STOP, same shape as t9/t12, contrast t11/t14 —
  export queue §1).
- Expected from v1 measurement (to be re-earned by v3, not
  assumed): rank=33, kerDim=5 < threshold=12, slack=7,
  kerDimUpper=5, isoUsed=0, depUsed=0, clgp=[1,[],[]],
  fu=14, d0=[0,0,0,1,1,1,0,1,1,1,0,0,1,1,1,0×23] (38 entries,
  export queue §1). d0Coords / kerSigmaDim / sigmaD0 weight
  are **unknown until the v3 JSON lands** — §4 gates read them
  off the export, never off v1. If s=kerDim=5 as expected:
  exclusion count 2^5−2=30, cond2 not vacuous (s≥2) and not
  pre-settled.
- **Norm-audit star (`t15*`), status at check: generation half
  discharged, landing half owed.** The generated v3 exporter
  carries the corrected norm tests
  `[[-1,2,5],[2,3],[11,3559559],[2,338336653],
  [5,43188611737],[11,3606249139079]]` (line 706, grep-verified
  at writing; the v1 as-executed residue entries
  `[2,3559559]`, `[2,43188611737]`, `[2,3606249139079]` are
  absent). That alone does not discharge the star: discharge
  additionally requires the landed export to satisfy export
  queue §4 gate 5 — isoUsed=0 as expected, or, if isoUsed>0,
  `iso norm constraint rank=2/2` (odd v; 3/3 at v=2) in the
  log at every iso place plus ker quoted only as kerDimUpper
  with the ALGEBRAIC-B2a flag, in which case this sheet's
  Gate 0 python (isoUsed==0) blocks and main must amend the
  sheet before halving trusts im σ. Until discharge is
  recorded, every t15 claim carries "norm-audit owed"
  alongside GRH-conditional.
- **GRH-conditional, in every claim, same sentence:** certify
  mode=0/result=0 by construction; clgp trivial / fu=14 are
  GRH (`bnfinit` uncertified; certify unattempted at t15, no
  certify log exists, log10|d_K|≈60.1 past the mapped cliff —
  export queue §5). Verifier warnings travel too (expect the
  t10-v3 family, ~3, from {GRH class/units, quadpair/divpoly
  exporter-asserted, fieldDisc cofactor}; any warning outside
  that family = stop and classify). A halving PASS upgrades
  none of these labels. GRH removal is the δ≤slack=7 route
  (export queue §5: t15 first in consumption order for the
  rank-bound claim; σ/cond2 route needs δ=0 or a per-field
  missing-directions argument — slack alone does not close
  it), never a blind certify rerun.
- Trust floor T = 2e+10 = 4t+8 = **68** (driver `trust_floor`,
  checked before any pairing vector is consumed). Loss budget
  at N is N−68.
- Disk: Branch A mod-4, reps 4,8,12,16,20,24,28,32 — measured
  constancy shape at t5/t6/t8/t10 and through t11 depth 1
  (rollout §2.1: reuse until a curve splits; never Branch B
  mod-8 reps 4,12,20,28). `--branch A`.

## 2. Pricing N=9000 (off t11's second censored loss, veto-gated)

Measured/forecast Branch A anchors (diag Lmax = max NODE
loss_from_N over both stability trees, unless censored):

| curve | g | e | T | s | diag N | Lmax | prod N |
|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 600 | 567 | 610 |
| t5 | 4 | 9 | 28 | 2 | 1400 | 854 | 900 |
| t8 | 7 | 15 | 40 | 3 | 1400 | 1225 | 1280 |
| t10 | 9 | 19 | 48 | 2 | 2000 | 1271 | 1340 |
| t11 | 10 | 21 | 52 | 4 | 2100 | ≥2073 censored, d1 rep16 | — |
| t11 esc. | 10 | 21 | 52 | 4 | 4200 | **≥4194 censored, d1 rep32, EXIT:4** | — |
| t12 | 11 | 23 | 56 | 7 | 5000 priced | vetoed, not run | ? |
| t14 | 13 | 27 | 64 | 6 exp. | 8000 priced | vetoed, not run | ? |
| **t15** | **14** | **29** | **68** | **5 exp.** | **9000** | **?** | ceil10(68+Lmax+15) |

- The t11 veto is inherited, not re-litigated: the t12 sheet's
  Gate 0(iii) required stopping if t11's N=4200 diag measured
  Lmax ≳4060 or EXIT:4'd saturated again. It did both
  (hidden ≥4194 = max(NODE max 3570, 4200−6 from the
  deg_w=10=g leading coefficient at abs_prec=6), exceeding
  budget 4148 at depth 1, tree incomplete). t12 N=5000 and
  t14 N=8000 are therefore vetoed as written; t15 inherits
  the same veto (§3), it does not leapfrog either.
- Why N alone cannot fix t11, and why t15 is veto-gated
  rather than merely upsized: t11's binding loss **grew with
  N** (hidden ≥2073 at N=2100 rep16 → ≥4194 at N=4200
  rep32; rep16 d1 double-back NODE loss 3570 at N=4200 vs
  d0 double 898 at N=2100), while non-binding nodes were
  N-invariant (rep8 d1 double 895→897, rep32 d1 input
  1464→1465). A censored loss that tracks the censoring
  point is consistent with a structural mechanism (e.g.
  degree drop in the true half, so the deg_w=g leading
  coefficient is exactly zero and abs_prec stays ~0 at any
  N) as well as with extreme conditioning. If structural
  and shared across Branch A at high-v₂ reps, no N prices
  t15 — a bigger rung just saturates later. Hence Gate B:
  the t11 stop must be diagnosed/lifted first (§3), and
  N=9000 is the price *conditional on that diagnosis*, not
  a substitute for it.
- Sizing, conditional on Gate B clearing with t11 explained
  as conditioning (not structural): t11 depth-1 censored
  ≥4194 + two remaining halve depths at the largest observed
  t11 increment +468 (`t11_diag_reprice.md` §4, no decay
  assumed) ⇒ t11-equivalent forecast ≳5130; degree-scaled
  29/21 ≈ 7084, +T 68 ⇒ ≈7152 floor before censoring
  excess. (Cross-check: t14's priced 8000 scaled by 29/27
  ≈ 8593.) **N=9000** (budget 8932 = 1.26× the degree-scaled
  forecast, 2.13× t11's censored 4194, 1.125× t14's vetoed
  8000) leaves ≈1848 bits headroom over that floor,
  absorbing (a) censoring excess in ≥4194, (b) a
  t11→t15 conditioning step across two unmeasured rungs
  (t12/t14, both vetoed — no intermediate Lmax exists to
  interpolate from), and (c) s=5 node-count risk (30
  exclusions vs t11's 14) priced as headroom, not as a loss
  formula — s has bought no tree shape change so far, but
  depth/|Y| for t15 are measurements, not claims.
  Genus/degree interpolation is still not a formula (loss
  is per-curve conditioning); degree scaling sizes overshoot
  off the worst anchor only.
- Overshoot is cheap relative to a burned slot: t11 failed
  in ~76s at N=2100 and ~205s at N=4200 (START-to-mtime),
  t10's full diag at N=2000 took ~166s against an 1800s
  cap. One rung at N=9000 is the cheap option even if Lmax
  lands near t10's 1271; a saturated EXIT:4 here would
  itself be the finding (conditioning/structural loss
  >1.26× the degree-scaled t11 forecast).
- Toy/calib N=190 = T+122, on the t9/t10/t11/t12/t14 ladder
  (130/140/150/160/180, +10/rung): enough for calibration
  pairing at y0=4, far below any tree budget. Toy/calib
  PASS says nothing about tree N.
- Caps: outer **1800s**, `--gp-timeout 600` (t9–t14 caps,
  unchanged). Rollout §2.1 warns depth-4 caps at e≥27
  deserve explicit main pricing rather than inherited
  defaults: this sheet explicitly retains 1800/600 as
  ceilings (not predictions) given the elapsed anchors
  above; if main wants a larger cap at N=9000/e=29, that
  is a Jason machine-commitment decision made *before* the
  run and recorded in the START header — never an in-slot
  extension. `--depth-cap 40` stays a FAIL cap, not a target.

## 3. Exact commands (main agent only, one heavy CAS at a time; DO NOT RUN until Gate 0 passes)

**Gate 0 (all required, else stop):** (i) **cond1 +
norm-audit gate:** schema-v2 export landed —
`drafts/t15_selmer_fast_v3.json` present with sha256 recorded,
RESULT line + EXIT:0 in `drafts/pari_20261220_t15_selmer_v3.log`
(or its re-dated successor), verifier PASS 0 errors in its
verify log, **and** norm-audit star discharged in the landing
note (export queue §2 grep output on the generated `.gp` —
corrected set present, residue entries absent — plus §4 gate 5
evidence: isoUsed=0, or iso rank lines + ALGEBRAIC-B2a flag
with a sheet amendment, §1); the pre-check below re-enforces
cond1=true, s=kerDim=5, localDim=rankAug=31, sigmaD0≠0
mechanically. If v3 lands cond1=false (the t9 outcome) or
rankAug<31, this sheet stays blocked — driver validation
refuses before toy/calib/tree, no N or `--force` fixes it,
and the fix is adjudication/re-export or a non-Stoll route,
not halving. If a later adjudicated export supersedes the
v3 JSON, substitute its path for `SELMER_JSON`, record its
sha256, re-derive every s/kerSigmaDim/isoUsed token in §4
from it, and re-discharge the norm-audit star against the
superseding generation; N/T/caps/disk do not change.
(ii) driver/helper shas match §0 pins or stop and reprice
(a driver fix for the t11 mechanism changes the sha and
reprices everything, including toy/calib reruns).
(iii) **t11 veto — FIRED at writing, must be lifted in
writing before any step runs:** t11 N=4200 EXIT:4, hidden
≥4194 > budget 4148
(`drafts/halving_t11_diag_v6_n4200_20261220.log`,
`drafts/status_2217.md` STOP ruling). The veto lifts only
by a documented main/Jason decision recording one of:
(a) t11 diag landed RESULT with measured Lmax_t11 satisfying
the headroom check Lmax_t11·29/21 + 68 ≤ 9000−1000, i.e.
**Lmax_t11 ≤ 5743** — record Lmax_t11 in the diag START
header; if Lmax_t11 > 5743 or t11 saturates EXIT:4 again,
N=9000 is vetoed as priced, reprice from that measurement;
(b) a written diagnosis of the loss-grows-with-N mechanism
(structural degree-drop vs conditioning) showing why t15
is not subject to it, or a driver fix under (ii) with its
own validation; or (c) an explicit main/Jason override
accepting a possibly-saturated rung, recorded as such.
Silence, elapsed time, cond1 landing, or the norm-audit
star discharging do not lift it. (iv) t12's vetoed N=5000
and t14's vetoed N=8000 have been repriced/run or main
records why t15 goes first (rollout order); if a t12 or t14
diag lands saturated EXIT:4 before t15 runs, that reprices
§2 the same way. (v) no other heavy GP/Sage/Lean job live,
`free -h` recorded, outputs absent. No `--force`, no
`--allow-partition-union`, no re-selected test elements —
the JSON is echoed verbatim. Never hand-edit cond1.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
SELMER_JSON=drafts/t15_selmer_fast_v3.json
python3 - "$SELMER_JSON" <<'EOF' || { echo "GATE0 FAIL: export shape drift; t15 halving not queueable as priced"; exit 1; }
import json, sys
d = json.load(open(sys.argv[1])); s = d["stollSigma"]
assert d["t"] == 15 and s["cond1"] is True, s.get("cond1")
assert len(s["sigmaMatrix"]) == 31 and len(s["sigmaMatrix"][0]) == d["kerDim"] == 5, "s != kerDim=5"
assert s["localDim"] == s["rankAug"] == 31 and s["complete"] is True
assert s["kerSigmaDim"] == 0 and any(s["sigmaD0"]), "kerSigmaDim/sigmaD0 drift"
assert d["isoUsed"] == 0 and d["depUsed"] == 0 and d["slack"] == 7
print("GATE0 OK cond1=true s=kerDim=5 kerSigmaDim=0 isoUsed=0 slack=7 (norm-audit discharge checked in landing note, not here)")
EOF
test ! -e drafts/halving_t15_toy_v6_20261220.log
test ! -e drafts/halving_t15_calib_v6_20261220.log
test ! -e drafts/halving_t15_diag_v6_n9000_20261220.log
test ! -e drafts/stoll_q_t15_diag_v6_n9000_export.json

# Step 1 — toy (cap 600s; only after Gate 0, incl. t11 veto lift + norm-audit discharge)
{ echo "START t15 toy v6 $(date -u +%FT%TZ) pricing drafts/t15_halving_diag_pricing.md GRH-conditional cond1=true s=5 norm-audit-discharged"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t15_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 15 \
  --selmer-json "$SELMER_JSON" --N 190 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t15_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t15_toy_v6_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t15 calib v6 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A"; \
  sha256sum drafts/stoll_halving.py "$SELMER_JSON"; } \
  > drafts/halving_t15_calib_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 15 \
  --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 190 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t15_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t15_calib_v6_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0)
{ echo "START t15 DIAGNOSTIC v6 N9000 cap1800 gp-timeout600 $(date -u +%FT%TZ) pricing drafts/t15_halving_diag_pricing.md overshoot-off-t11-censored4194 t11-veto-lifted-per-Gate0iii norm-audit-discharged no-PASS-claim GRH-conditional cond1=true s=kerDim=5 isoUsed=0"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    "$SELMER_JSON"; } \
  > drafts/halving_t15_diag_v6_n9000_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 15 --selmer-json "$SELMER_JSON" \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 9000 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t15_diag_v6_n9000_export.json \
  >> drafts/halving_t15_diag_v6_n9000_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t15_diag_v6_n9000_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export.)

## 4. Gates

- **Toy gate:** preflight `t=15 s=5 kerDim=5 kerSigmaDim=0
  rankSigma=5 sigmaD0_nonzero=1 mode=toy_batch … N=190
  floor=68`, RESULT `stoll_q_toy t=15 s=5 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=29 newton_f=1 nprimes=1
  pass=1`, EXIT:0. Anything else = stop; do not run calib/tree
  on a failed toy. A `CONFIG/VALIDATION ERROR: … cond1=… is not
  true` + EXIT:2 at any step means the JSON drifted from the
  Gate 0 pin — stop, quote nothing, return to adjudication;
  never a cond2 failure, never answered by editing cond1.
- **Calib gate:** RESULT `stoll_q_calibration t=15 s=5 y0=4
  calib=1 N=190 newton_e=29 …`, EXIT:0. Else stop.
- **Diag preflight:** `t=15 s=5 kerDim=5 kerSigmaDim=0
  rankSigma=5 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed
  N=9000 floor=68 reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=68 N=9000 loss_budget=8932`; anything else =
  stop before tree.
- **Diag success:** RESULT `stoll_q t=15 s=5 cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=9000/9010 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0` + EXIT:0. (`GRH=1`
  is the expected token — driver derives it from "GRH" in
  provenance flags, C19/t10 pattern; `GRH=unknown`/`GRH=0`
  means provenance drift = stop, never quote as an upgrade.)
  Record Lmax = max NODE loss_from_N over **both** stability
  trees, depth, |Y|; label **diag** in every quote, never prod.
  Then prod is priced, not auto-queued:
  `Np = ceil10(68 + Lmax + 15)`, fresh tree, export
  `drafts/stoll_q_t15_export.json`, Q-verifier
  (`drafts/stoll_q_verifier.py`) ok=1 same slot; claim wording
  carries GRH-conditional + isoUsed=0 + norm-audit-discharged
  + the verifier-warning labels in one sentence. Cond2 alone
  closes neither t15, Branch A, nor H2 (Coleman true-Ann,
  GRH removal via δ≤slack=7 / δ=0 for the σ route, theory
  identification, Lean wiring remain).
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=14=g diagnostic,
  `9000 − abs_prec` for any negative/low-abs_prec leading
  coefficient) — **not** NODE max alone, **not** any deg_w<14
  rejected-candidate loss (`t5_diag_reprice.md` §4 rule; t11
  understated by ≥609 bits on NODE max alone at N=2100 and
  ≥624 at N=4200). Record failing rep/depth/path, stop,
  reprice from per-depth increments + remaining tree; **no
  automatic rerun, no +60 ladder, no widened tolerance/trust
  floor.** A saturated EXIT:4 at budget 8932, after the t11
  veto was lifted under §3(iii)(a)/(b), would falsify that
  lift's premise — report it as such (structural-mechanism
  evidence), one-escalation-rung-max (rollout §2.1) before
  any second diag, sized by a reprice sheet off the extracted
  hidden loss, not by doubling reflexively.
- **Constancy split** (reps disagree mod 4): stop; partition-
  union only under its own priced sheet/main decision, never by
  adding `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0:** record + diagnose;
  never export truncated Y, never extend caps in-slot.
- **Bookkeeping same turn (main):** RESULT lines verbatim +
  shas + Lmax/depth/|Y| into STATUS/status sheet with GRH +
  norm-audit labels; rollout table t15 cell updated (star
  removed only with the §3(i) discharge evidence cited).
  Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed: three gates stack on one price — t15's v3 export
  was still mid-run (gram2 stage, no RESULT/JSON) so every
  s/kerSigmaDim/sigmaD0 token is conditional; the norm-audit
  star is half-discharged (corrected normTest grep-verified
  in the generated `.gp`, but discharge formally needs the
  landed export's iso gate), which is easy to misread as
  either fully owed or fully discharged; and t11's N=4200
  EXIT:4 (hidden ≥4194) vetoes t12/t14 ahead of t15, so this
  sheet prices off a censored, N-tracking loss with no
  intermediate Lmax between t11 and t15 — Gate 0(iii)
  carries the load that N cannot.
- Guessed: N=9000 itself (degree-scaled t11 censored forecast
  ≳7084 + ~1848 headroom; cross-check t14's 8000·29/27≈8593),
  depth-4/|Y|=4 shape by Branch A analogy, caps 1800/gp600
  explicitly retained at e=29, s=5 priced as headroom rather
  than loss, toy/calib 190 by ladder — all labelled;
  depth/Lmax/elapsed are measurements, and §4's EXIT:4
  extraction rule is pre-registered so a saturated rung
  still yields a repriceable number.
- Rule: starred curves need their star state split into
  generation-half vs landing-half in every downstream sheet
  (here: corrected constants in the generated exporter ≠
  star discharged; discharge = landing-note grep + iso-gate
  evidence), and when a saturated EXIT:4's hidden loss
  tracks N (4194≈4200−6 after 2073≈2100−27), downstream
  diag sheets must gate on a written mechanism diagnosis /
  veto lift with a numeric headroom threshold (here
  Lmax_t11 ≤ 5743), not just a larger N — otherwise each
  successive curve spends its slot re-measuring the same
  censoring point at a higher price, and the queue mistakes
  overshoot for progress.
