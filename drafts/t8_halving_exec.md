# t8 halving execution sheet — v3-gated, ladder exhausted, diagnosis next

Date: 2026-12-20 ~00:37 PST (H2 swarm10 4/10). Disjoint scope: this
file only. **No Lean, no git, no heavy CAS run by author; nothing
committed/pushed/submitted.** Sources: `drafts/t8_v2_verify.log`,
`drafts/pari_20261219_t8_selmer_v2.log`,
`drafts/t{6,8}_v3_verify.log`,
`drafts/pari_20261220_t{6,8}_selmer_v3.log`,
`drafts/halving_t6_{toy,calib}_v3_20261220.log`,
`drafts/halving_t6_v3_20261220.log`,
`drafts/halving_t8_{toycalib,v3}_20261220.log`,
`drafts/branchA_cond2_queue.md`, `drafts/branchA_cond2_rollout.md`,
`drafts/stoll_halving.py` CLI/`validate_selmer`.

**Headline: do not launch another t8 halving run from this sheet.**
The v3 gate below was satisfied and the run happened during this
swarm: toy + calibration PASS at N=120, then the tree refused
EXIT:4 (Mumford guard precision) at N=120, 160, and 200 — the
pre-registered ladder (start + max 2 reruns of +40) is exhausted.
Queue rule: a third refusal stops the curve for repricing/diagnosis;
N=240 by inertia is forbidden. No `stoll_q_t8_export.json` exists;
cond2 at t8 is **not** computed, and EXIT:4 is a guard refusal,
never a cond2 failure.

## 1. The v2 trap (why v2 PASS did not authorise halving)

`drafts/t8_selmer_fast_v2.json` verifier-PASSed
(`drafts/t8_v2_verify.log`, VERIFY_EXIT:0) and its kernel/certify
content stands: ambientDim=28, rank(M)=25, kerDim=3, threshold=5,
slack=2, isoUsed=0, depUsed=0, certify CERTIFIED (mode=2,
result=1), kerDimUpper=3. But its σ is vacuous w.r.t. that kernel:
`t8_selmer_fast_v2.gp:1065` calls `sigStageFast(..., matrix(28,1,
i,j,d0[i]), d0, [1])`, i.e. Bmat = ⟨d0⟩, s=1, while kerBasis is
28×3. Exported `stollSigma.sigmaMatrix` is 17×1, `d0Coords=[1]`;
cond1=1 then says only σ(d0)≠0 and says nothing about the other
two kernel directions. Halving against it would test
Y ∩ im σ ⊆ {0, σD0} with im σ = ⟨σD0⟩ — true by construction,
excluding none of the 2^3−2=6 elements cond2 must exclude. Same
defect at t6/t4/t5 v2 (t6 v2: kerDim=3, sigmaMatrix 13×1).
**v2 JSONs are kernel-bound/certify evidence only; never halving
input, never quoted for cond1/cond2.**

Gate that replaced it (now satisfied, §2): v3 re-export with
Bmat = full kerBasis, s = kerDim = 3, and a verifier assert
sigmaCols = kerDim (now in `generic_selmer_verifier.py`: every
sigmaMatrix row length must equal kerDim, d0Coords length =
kerDim; `make_exporter.py` now generates
`sigStageFast(..., kerBasis, d0, d0coordsSig)`). Note the driver
alone is **not** this gate: `stoll_halving.py validate_selmer`
derives s from sigmaMatrix row length and never compares it to
kerDim, so it would happily run the vacuous v2. The external
verifier PASS + explicit s check (§3, step 0) are mandatory
pre-flight, not decoration.

## 2. What actually ran (2026-12-20, main agent, serialized)

| step | evidence | result |
|---|---|---|
| t6 v3 export | `pari_20261220_t6_selmer_v3.log` | EXIT:0, kerDim=3, thr=3, slack=0, depUsed=1, sigma_rank=13/13, cond1=1 |
| t6 v3 verify | `t6_v3_verify.log` | PASS, VERIFY_EXIT:0; sigmaMatrix 13×3, d0Coords=[1,1,0], kerSigmaDim=0 |
| t6 toy N=100 | `halving_t6_toy_v3_20261220.log` | RESULT pass=1, s=3, EXIT:0 (0.561s) |
| t6 calib N=100 | `halving_t6_calib_v3_20261220.log` | calib=1, EXIT:0 (1.047s) |
| t6 tree 8 reps | `halving_t6_v3_20261220.log` | EXIT:4 at N=100, 140, 180 (Mumford guard; N=180 halve diagnostics loss_from_N=149, min_abs_prec=31 < T=32) |
| t8 v3 export | `pari_20261220_t8_selmer_v3.log` | EXIT:0, kerDim=3, thr=5, slack=2, isoUsed=depUsed=0, sigma_rank=17/17, cond1=1 |
| t8 v3 verify | `t8_v3_verify.log` | PASS (2 warnings: fieldDisc cofactor, quadpair exporter-asserted), VERIFY_EXIT:0; sigmaMatrix 17×3, d0Coords=[1,0,1], kerSigmaDim=0 |
| t8 toy+calib N=120 | `halving_t8_toycalib_v3_20261220.log` | toy pass=1 (4.244s), calib=1 (8.296s), s=3, T=40, floor=40 |
| t8 tree 8 reps | `halving_t8_v3_20261220.log` | EXIT:4 at N=120, 160, 200 (Mumford guard precision, remainder vals ≈ −0.8N) |

sha256 pins: t8 v3 gp `99250446…a708`, json `24c65626…f781`
(full in `t8_v3_verify.log`); t6 v3 json `b1567fed…b6`. Earlier
t6 toy attempt on v2 (`halving_t6_toy_20261220.log`) failed
EXIT:2 (missing `--N`) then EXIT:4 (`gp` not on PATH) — both
config errors, superseded; every command in §3 carries `--N` and
the sage-env PATH prefix for exactly this reason.

Consequences already locked in:

- **t6 constancy is unsettled.** The pilot produced no Y at any N,
  so neither constancy_at_mod=4 nor a mod-8 split was observed.
  The t8 tree therefore correctly ran the full 8-rep set
  (`4,8,12,16,20,24,28,32`, log header
  `8reps t6-constancy-unsettled`), and any rerun keeps 8 reps
  until a t6 (or t8) Y actually lands. Dropping to the 4 slice
  reps `12,24,36,48` is authorised only by an observed
  Y-identical-across-8 outcome; `--allow-partition-union` only by
  an observed exact mod-8 split. Neither has happened; using
  either now would fabricate the constancy shape.
- **N pricing is falsified as a fixed-loss model at t6/t8.**
  Rollout priced t8 N_start=120 from T=40, L_pred≈44, +30 margin.
  Observed guard failure at 120/160/200 with remainder valuations
  scaling with N (≈−95…−103 at 120, ≈−108…−122 at 200) is not a
  constant L that +40 steps outrun; it looks structural
  (ill-conditioned Mumford coordinates / near degree drop, per
  the driver's own message). Quote L_pred/N_start never again as
  anything but the falsified starting guess.
- Toy + calibration PASS at s=3 is real progress: GP helper,
  Newton (e=15, f=1), pairing normalisation (mu=1→0,
  mu=−z→sigmaD0), and calib at y0=4 all green through the
  production path. The failure is in tree Cantor arithmetic
  precision, not in σ, disk config, or the helper protocol.

## 3. Exact commands — gated rerun only, after §4 diagnosis

Nothing in this section runs until §4's diagnosis gate is met and
main re-staffs the slot. One heavy CAS job at a time, machine-wide;
Lean serialized, main only, never in a CAS slot. Caps are
pre-registered (queue §2): toy+calib 600s, tree 900s whole-run,
`--gp-timeout 300` per batch (t≤11), `--depth-cap 40` as FAIL cap.
Cap expiry = record + diagnose, never silently extend; beyond-cap
is a Jason machine-commitment decision.

Step 0 — pre-flight (light, every slot):

```bash
cd ~/workspace/goormaghtigh-lean
free -h   # and confirm no other heavy GP/Sage/Lean job running
sha256sum drafts/t8_selmer_fast_v3.gp drafts/t8_selmer_fast_v3.json \
  drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp
python3 -c "
import json; d=json.load(open('drafts/t8_selmer_fast_v3.json'))
ss=d['stollSigma']
assert d['kerDim']==3 and len(ss['sigmaMatrix'])==17
assert all(len(r)==d['kerDim'] for r in ss['sigmaMatrix']), 'sigmaCols != kerDim: vacuous sigma, STOP'
assert len(ss['d0Coords'])==d['kerDim'] and ss['cond1'] is True
print('s=3 full-kerBasis sigma OK')"
python3 drafts/generic_selmer_verifier.py --canonical --expect-t 8 \
  --expect-primes 2,3,107,6357811,7446626992967 \
  drafts/t8_selmer_fast_v3.json; echo VERIFY_EXIT:$?
```

Any assert/verifier failure = stop; fix exporter, never hand-patch
JSON, never fall back to v2.

Step 1 — toy + calibration at the repriced N (call it N0; 120 only
if diagnosis says the tree failure was not N-structural):

```bash
export PATH=$HOME/miniforge3/envs/sage/bin:$PATH
timeout 600 python3 drafts/stoll_halving.py --toy-batch --t 8 \
  --selmer-json drafts/t8_selmer_fast_v3.json --N 120 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 300 --d0-a 0,1 --d0-b 1; echo TOY_EXIT:$?
timeout 600 python3 drafts/stoll_halving.py --calibration-only --t 8 \
  --selmer-json drafts/t8_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 120 --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 300 --sqrt-sign 1 --d0-a 0,1 --d0-b 1; echo CALIB_EXIT:$?
```

Gate: `RESULT stoll_q_toy t=8 s=3 … pass=1` and
`RESULT stoll_q_calibration t=8 s=3 … calib=1`, both EXIT:0,
preflight line showing `s=3 kerSigmaDim=0 rankSigma=3`. s=1 in
preflight = wrong JSON (v2) = abort before any tree. Calibration
failure = stop curve, diagnose normalisation, no tree.

Step 2 — tree, disk reps conditional on constancy evidence:

```bash
# Branch A disk X_A = {y = 0 mod 4}; NEVER Branch B y=4 mod 8 / reps 4,12,20,28.
# (a) constancy still unsettled (current state) OR t6 Y split by mod-8:
REPS=4,8,12,16,20,24,28,32
# (b) ONLY if a landed Y was identical across all 8 reps (constancy_at_mod=4):
# REPS=12,24,36,48
timeout 900 python3 drafts/stoll_halving.py --t 8 \
  --selmer-json drafts/t8_selmer_fast_v3.json --branch A \
  --disk-mod 4 --disk-residue 0 --disk-reps $REPS \
  --N 120 --depth-cap 40 --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --output drafts/stoll_q_t8_export.json; echo EXIT:$?
```

Add `--allow-partition-union` **only** in case (a)-split, where a
landed run exported Y differing exactly by mod-8 class; never
pre-emptively, never to silence a finer split (finer than mod 8 =
stop queue, subdivide mod 16, reprice). Refuse to overwrite an
existing `stoll_q_t8_export.json` without reconciling it first
(no `--force` by default).

N ladder inside the slot: start N0 (120 as priced, or the
diagnosis-repriced value), stability rerun at N0+10 must give
identical Y (so the intended pair is 120/130 at current pricing);
trust-floor/guard refusal ⇒ N += 40, whole tree rerun, no resume
across N, max 2 ladder reruns, each under the same 900s cap; a
third refusal stops the curve. **This ladder has already been
consumed once at 120/160/200** — a rerun slot must state in its
log header what changed (driver fix / repriced N0 / new δ model)
or it is just a fourth refusal being purchased.

Step 3 — Q-verifier (light, same turn the export lands):

```bash
python3 drafts/stoll_q_verifier.py drafts/stoll_q_t8_export.json \
  drafts/t8_selmer_fast_v3.json; echo QVERIFY_EXIT:$?
```

Until its RESULT exists, wording is "exporter-asserted", never
"verifier-passed", for the q-export.

## 4. Diagnosis gate before any rerun (the actual next step)

The tree failure must be localised before more CAS time is spent:
which rep / node / depth first loses guard precision, whether the
loss is at a degree-drop Mumford coordinate (structural, N-scaling)
or a fixable driver precision-tracking bug, and what per-depth δ
actually is on Branch A reps. Inputs already on record: t6 N=180
halve diagnostics (deg a=5, loss_from_N=149, inconsistent rows at
residual val 3–6 with abs_prec 114–145 for deg_w≤4 — i.e. most
w-degrees fail by inconsistency, not precision) and the t8
remainder-val scaling. A diagnosis that concludes "raise N" must
explain the N-scaling vals; one that concludes "driver bug" must
name the fix and rerun `--self-test` plus t6/t8 toy+calib before
any tree. Either way t6 and t8 share the failure mode, so diagnose
once, on the cheaper t6, and apply to both — do not burn parallel
slots rediscovering it per curve.

## 5. Acceptance and quoting discipline

PASS requires all of: EXIT:0 **and**
`RESULT stoll_q t=8 s=3 cond2=1 tag=q_computed depth=<d> |Y|=<n>
N=<a>/<b> stable=1 constancy=<…> calib=1 GRH=0 isoUsed=0`,
export acceptance block all true, `cond2_excluded_in_Y=[]`,
Selmer v3 JSON sha256 pinned in the export, then Q-verifier
RESULT. Missing RESULT = failure even on EXIT:0. Depth 1 / |Y|=4
is the C7/C13 observation, not a t8 expectation.

Allowed claim after full PASS, labels in the same sentence: "t8
cond2 `q_computed` PASS, depth d, |Y|=…, N=a/b stable, constancy
<shape>, calib=1, EXIT:0 — unconditional (bnfcertify=1, isoUsed=0,
depUsed=0), Q-verifier <status>." Cond2 PASS alone closes no
curve: theory-bridge fields, Coleman true-Ann assembly, and Lean
instantiation remain.

Forbidden: halving on v2 (s=1) or quoting its cond1; quoting
kerDim=3/threshold=5 as cond2 progress (it is the Selmer bound,
already banked); quoting EXIT:4/EXIT:124 as cond2 failures;
dropping to 4 reps or `--allow-partition-union` without observed
Y; Branch B disk/reps on Branch A; re-selected test elements;
extrapolating C7/C13 depth/N/runtime to Branch A; silently
extending caps or the ladder; commit/push/submit without Jason
approval.

## Friction footer

- Slowed by: the brief said "t8 v2 verifier PASS, clean" and the
  PASS was real but scoped to kernel/certify — σ width was checked
  by nobody until the correction landed mid-swarm; meanwhile main
  executed v3 + toy/calib + full ladder during the drafting
  window, so a forward-looking exec sheet would have been stale
  on arrival. Re-reading the newest logs before writing saved it.
- Guessed: that the N-scaling remainder vals mean structural
  ill-conditioning rather than a driver precision bug — §4 is
  written so either diagnosis has a named gate, but the sheet
  cannot distinguish them from logs alone.
- Rule that would help: every Selmer verifier PASS line should
  print `sigmaCols=<s> kerDim=<k>` beside kerDim/threshold (the
  assert now exists; surface it in the note line), and every
  halving brief should state ladder state ("120/160/200 consumed,
  EXIT:4 ×3") in its first line so no swarm re-staffs a spent
  ladder. A curve counts as halving-ready only with JSON +
  verifier PASS + sigmaCols=kerDim + sha256 on record.
