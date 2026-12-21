# t10 halving diagnostic pricing — first diag N=2000, cap 1800s (swarm19 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. This sheet
prices the diagnostic only — it queues nothing by itself; main
agent owns the slot decision, one heavy CAS at a time.

Sources: `drafts/t10_selmer_fast_v3.json` (sha256
`339fa5af…ccdaf`) + `drafts/pari_20261220_t10_selmer_v3.log`
(EXIT:0) + `drafts/t10_v3_verify.log` (PASS, 0 errors, 3
warnings); prior halving sheets/logs `drafts/t5_diag_reprice.md`,
`drafts/cond2_rollout_remaining.md` §0/§2,
`drafts/halving_{t5,t6,t8}_prod_v6_*_20261220.log`,
`drafts/halving_t8_diag_v6_n1400_20261220.log`,
`drafts/t8_halving_exec.md`; driver `drafts/stoll_halving.py`
(sha256 `82e9b5ec…e7bd`, same as every v6 log) + helper
`drafts/stoll_halving_hilbert_fast.gp` (`a5143aeb…da07`).
No `drafts/halving_t10*` / `drafts/stoll_q_t10*` existed at
check — t10 has no halving anchor of its own.

**Verdict: toy+calibration at N=140, then ONE diagnostic tree at
N=2000 (stability pair 2000/2010), outer cap 1800s,
`--gp-timeout 600`. Diag = pricing data only, no PASS claim,
never quoted as prod. The stale `t10 N_start 140/150` in
`branchA_t9t10_export_queue.md` §4 is pre-v6 genus pricing and
is void for the tree (140 survives only as the toy/calib N,
§2); `cond2_rollout_remaining.md` §2.1 already forbids
inheriting it.**

## 1. t10 inputs (from the landed JSON, echoed verbatim)

- Branch A, t=10, genus 9, degree e=19, ambientDim=39,
  S_fin=[2,3,3253,346501,17594986063,58665747109],
  omittedModelBadPrimes=[] (modelBadPrimes all in S).
- kerDim=2 < threshold=7, slack=5, kerDimUpper=2, Md0ok=1,
  kerEqD0=0, d0Coords=[1,1] (D0 is the diagonal, neither basis
  vector alone — exclusion set is the other 2^2−2=2 elements).
- stollSigma: prime 2, localDim=21, rankAug=21/21, complete,
  kerSigmaDim=0, cond1=true, g0ok, sigmaD0 has exactly one 1
  (index 17) ⇒ sigmaD0_nonzero=1. So s=kerDim=2, rankSigma=2;
  cond2 is not vacuous (s≥2) and not pre-settled.
- **GRH-conditional, in every claim, same sentence:**
  certifyMode=0, certifyResult=0, clgpOrder=1 / fuCount=9 are
  GRH (`bnfinit` uncertified; t9–t12 certify EXIT:124 @900s on
  record). isoUsed=0, depUsed=0 — clean, no iso/kerDimUpper
  caveat. Verifier warnings travel too: 4 quadpair + 6 divpoly
  witnesses are exporter-asserted square-in-extension
  certificates (shape + norm-square rechecked only), and
  fieldDisc has a large cofactor unresolved against S by trial
  division. A halving PASS upgrades none of these labels.
- Trust floor T = 2e+10 = 4t+8 = **48** (driver
  `trust_floor`, checked before any pairing vector is
  consumed). Loss budget at N is N−48.
- Disk: Branch A mod-4, reps 4,8,12,16,20,24,28,32 — measured
  constancy shape at t5/t6/t8 (rollout §2.1: reuse until a
  curve splits; never Branch B mod-8 reps 4,12,20,28).
  `--branch A` (t6/t8 label; t5's `zone3` was its
  closed_small_t consumer scope, not t10's).

## 2. Pricing N=2000 (overshoot, not interpolation)

Measured Branch A depth-4 anchors (diag Lmax = max NODE
loss_from_N over both stability trees):

| curve | g | e | T | s | diag N | Lmax | prod N |
|---|---|---|---|---|---|---|---|
| t6 | 5 | 11 | 32 | 3 | 600 | 567 | 610 |
| t5 | 4 | 9 | 28 | 2 | 1400 | 854 | 900 |
| t8 | 7 | 15 | 40 | 3 | 1400 | 1225 | 1280 |
| **t10** | **9** | **19** | **48** | **2** | **2000** | **?** | ceil10(48+Lmax+15) |

Rules applied, all from landed sheets:

- **Genus interpolation is void** (`t5_diag_reprice.md` §2.1:
  g=4 t5 lost more than g=5 t6 at every node; loss is per-curve
  conditioning — double-back cancellation + Q+D0 addition —
  not a genus function; s=2 bought t5 nothing, tree shape was
  the same depth 4, |Y|=4). So no formula in g/e/s prices t10;
  N is set by deliberate overshoot from the worst anchor.
- Worst anchor Lmax=1225 (t8). Scaling that by degree ratio
  19/15 alone gives ≈1552, +T 48 ⇒ ≈1600 before any
  conditioning surprise. **N=2000** (budget 1952 = 1.59× t8
  Lmax, 2.29× t5 Lmax) leaves ≈400 bits of headroom over the
  degree-scaled anchor — the t5 sheet's standard ("sized so
  the guess can be wrong by ~300 bits and still measure the
  tree in one rung").
- Overshoot is cheap, undershoot costs a slot per node: t5
  diag N=1400 elapsed 16.4s (RSS wrapper in log), t8 diag
  N=1400 ≈5min; t5/t8 burned 3 and 6 diag rungs respectively
  on +60-margin ladders pricing NODE max instead of hidden
  loss. One rung at N=2000 is the cheap option even if Lmax
  lands near t6's 567.
- Depth is a measurement, not an assumption: Branch A rows are
  depth 4 / |Y|=4 so far, but the sheet does not claim t10's;
  `--depth-cap 40` stays a FAIL cap, not a target.
- Toy/calib N=140 = T+92, in line with t5 (100=T+72) and t8
  (120=T+80): enough for calibration pairing at y0=4, far
  below any tree budget. Toy/calib PASS says nothing about
  tree N.
- Caps: outer **1800s**, `--gp-timeout 600`. Rollout §2.1:
  expect at least t8 scale for t≥9 (t8: cap 900s,
  gp-timeout 300 at e=15/N=1400); t10 is e=19/N=2000 with two
  stability trees, so both caps double-ish rather than being
  inherited unexamined. Caps are ceilings, not predictions;
  expiry = record + diagnose, never silently extend — beyond
  cap is a Jason machine-commitment decision. (C19's e=37
  depth-1 diag needed 719.5s at N=500; that is the cautionary
  scale for GP batch degree, not a t10 forecast.)

## 3. Exact commands (main agent only, one heavy CAS at a time)

Pre-flight: no other heavy GP/Sage/Lean job live; `free -h`
recorded (recent logs ran at MemAvailable ≈300–450MiB — if
materially worse, main decides, this sheet does not); outputs
absent; shas match §0 pins or stop and reprice (a changed
driver/helper/Selmer sha voids this sheet). No `--force`, no
`--allow-partition-union`, no re-selected test elements — the
JSON is echoed verbatim.

```sh
cd ~/workspace/goormaghtigh-lean
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp
test ! -e drafts/halving_t10_toy_v6_20261220.log
test ! -e drafts/halving_t10_calib_v6_20261220.log
test ! -e drafts/halving_t10_diag_v6_n2000_20261220.log
test ! -e drafts/stoll_q_t10_diag_v6_n2000_export.json

# Step 1 — toy (cap 600s)
{ echo "START t10 toy v6 $(date -u +%FT%TZ) pricing drafts/t10_halving_diag_pricing.md GRH-conditional"; \
  sha256sum drafts/stoll_halving.py drafts/t10_selmer_fast_v3.json; } \
  > drafts/halving_t10_toy_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 10 \
  --selmer-json drafts/t10_selmer_fast_v3.json --N 140 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --d0-a 0,1 --d0-b 1 \
  >> drafts/halving_t10_toy_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t10_toy_v6_20261220.log

# Step 2 — calibration (cap 600s; only if toy EXIT:0)
{ echo "START t10 calib v6 $(date -u +%FT%TZ) disk y==0 mod4 reps=4,8,12,16,20,24,28,32 branch A"; \
  sha256sum drafts/stoll_halving.py drafts/t10_selmer_fast_v3.json; } \
  > drafts/halving_t10_calib_v6_20261220.log
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 10 \
  --selmer-json drafts/t10_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 140 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t10_calib_v6_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t10_calib_v6_20261220.log

# Step 3 — diagnostic tree (cap 1800s; only if calib EXIT:0)
{ echo "START t10 DIAGNOSTIC v6 N2000 cap1800 gp-timeout600 $(date -u +%FT%TZ) pricing drafts/t10_halving_diag_pricing.md overshoot-from-t8-Lmax1225 no-PASS-claim GRH-conditional"; \
  echo "DISK branch A y==0 mod4 reps=4,8,12,16,20,24,28,32"; \
  free -h; \
  sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
    drafts/t10_selmer_fast_v3.json; } \
  > drafts/halving_t10_diag_v6_n2000_20261220.log
timeout 1800 python3 drafts/stoll_halving.py \
  --t 10 --selmer-json drafts/t10_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 2000 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 600 \
  --output drafts/stoll_q_t10_diag_v6_n2000_export.json \
  >> drafts/halving_t10_diag_v6_n2000_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t10_diag_v6_n2000_20261220.log
```

(If run on a later date, re-date filenames; never overwrite an
existing log/export.)

## 4. Gates

- **Toy gate:** preflight `t=10 s=2 kerDim=2 kerSigmaDim=0
  rankSigma=2 sigmaD0_nonzero=1 mode=toy_batch … N=140
  floor=48`, RESULT `stoll_q_toy t=10 s=2 mu1_zero=1
  mu_minus_z_sigmaD0=1 newton_e=19 newton_f=1 nprimes=1
  pass=1`, EXIT:0. Anything else = stop; do not run calib/tree
  on a failed toy (mu=−z→sigmaD0 is the identification the
  whole tree consumes).
- **Calib gate:** RESULT `stoll_q_calibration t=10 s=2 y0=4
  calib=1 N=140 newton_e=19 …`, EXIT:0. Else stop.
- **Diag preflight:** `t=10 s=2 kerDim=2 kerSigmaDim=0
  rankSigma=2 sigmaD0_nonzero=1 mode=tree
  cond2_tag=q_computed N=2000 floor=48
  reps=[4, 8, 12, 16, 20, 24, 28, 32]` and
  `trust_floor T=48 N=2000 loss_budget=1952`; anything else =
  stop before tree.
- **Diag success:** RESULT `stoll_q t=10 s=2 cond2=1
  tag=q_computed depth=<d> |Y|=<n> N=2000/2010 stable=1
  constancy=mod4 calib=1 GRH=1 isoUsed=0` + EXIT:0.
  (`GRH=1` is the expected token — driver derives it from
  "GRH" in provenance flags, C19 pattern; `GRH=unknown` or
  `GRH=0` would mean provenance drift = stop and diagnose,
  never quote as an upgrade.) Record Lmax = max NODE
  loss_from_N over **both** stability trees, depth, |Y|;
  label **diag** in every quote, never prod. Then prod is
  priced, not auto-queued: `Np = ceil10(48 + Lmax + 15)`,
  fresh tree, export `drafts/stoll_q_t10_export.json`,
  Q-verifier (`drafts/stoll_q_verifier.py`) ok=1 same slot;
  claim wording carries GRH-conditional + isoUsed=0 +
  witness-warning labels in one sentence. Cond2 alone closes
  neither t10, Branch A, nor H2 (Coleman true-Ann, GRH
  removal via δ≤slack=5, theory identification, Lean wiring
  remain).
- **EXIT:4 (guard refusal):** precision exhaustion, never a
  cond2 failure. Extract hidden loss as max of (NODE max,
  embedded `loss_from_N=` in the deg_w=9=g diagnostic,
  `2000 − abs_prec` for any negative-abs_prec leading
  coefficient) — **not** NODE max alone, **not** any deg_w<9
  rejected-candidate loss (`t5_diag_reprice.md` §4 rule).
  Record failing rep/depth/path, stop, reprice from per-depth
  increments + remaining tree; **no automatic rerun, no +60
  ladder, no widened tolerance/trust floor.** An EXIT:4 at
  budget 1952 would mean t10 conditioning is >1.59× t8's —
  a finding to report, and the one-escalation-rung-max rule
  (rollout §2.1) applies before any second diag.
- **Constancy split** (reps disagree mod 4): stop; partition-
  union only under its own priced sheet/main decision, never
  by adding `--allow-partition-union` in-slot.
- **EXIT:124 / missing RESULT / stable=0:** record + diagnose;
  never export truncated Y, never extend caps in-slot.
- **Bookkeeping same turn (main):** RESULT lines verbatim +
  shas + Lmax/depth/|Y| into STATUS/status sheet with GRH
  labels; update rollout table cell (t10 JSON now landed —
  `cond2_rollout_remaining.md` §0/§2 t10 row is already stale
  on that point). Nothing committed/pushed/submitted without
  Jason approval.

## Friction footer

- Slowed: three different N numbers for t10 were on record
  (queue §4's stale 140/150, rollout's "no honest N before
  diag", and no anchor log at all), and the GRH token shape
  differs by provenance (`GRH=unknown` at unconditional
  t5/t6/t8 vs `GRH=1` at C19) — pinning the expected token
  required reading the driver's derivation, not the logs.
- Guessed: N=2000 itself (degree-scaled t8 anchor + ~400
  headroom), depth-4/|Y|=4 shape by Branch A analogy, and
  cap 1800/gp600 by doubling t8's caps for e=19/N=2000. All
  labelled forecasts; gates treat depth, Lmax, and elapsed
  as measurements, and EXIT:4/124 route to reprice, not
  ladder.
- Rule: a first-diag sheet must explicitly void any stale
  N_start for its curve and pin the expected RESULT token
  string (incl. GRH shape) from driver code + JSON provenance
  before the slot — otherwise the runner cannot distinguish
  provenance drift from a label upgrade at the gate.
