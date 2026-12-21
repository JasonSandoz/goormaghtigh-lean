# t6 halving execution sheet — v3/toy/calib PASS, tree STOPPED for repricing

Date: 2026-12-20 ~00:22 PST, updated ~00:32 PST (H2 swarm10 3/10).
Disjoint scope: this file only. **No Lean, no git, no heavy CAS run
by author; nothing committed/pushed/submitted.** Queue source:
`drafts/branchA_cond2_queue.md` (t6 pilot, §1–§2, §4). H2 remains
OPEN; cond2 for t6 is **unknown** (not failed, not passed): no
q-export exists, Slot V not reached.

## Status update 2026-12-20 ~00:26 PST (logs on disk)

- **Slot E-v3 DONE, gate PASS.** `drafts/t6_selmer_fast_v3.json`
  sha256 `b1567fed29fb2a190903ba299c8d5ad651b07043438e6aaaace05777a3f8f4b6`
  (gp `f3fdb55fac93c3f965dd00431897525cebb77305383d9fe4ef3c43fffacf6b46`);
  RESULT kerDim=3 threshold=3 slack=0 isoUsed=0 **depUsed=1**
  certifyMode=2 certifyResult=1 sigma_rank=13/13 cond1=1 g0ok=1
  (`drafts/pari_20261220_t6_selmer_v3.log`);
  `drafts/t6_v3_verify.log` PASS (0 errors, 1 quadpair warning),
  VERIFY_EXIT:0. Sigma is now s=3 on the full kernel, so cond1 is
  genuine (im sigma 3-dim vs pi2Gamma 2 elements), not the v2
  vacuity of §0.
- **Slot T DONE, PASS.** Toy (`drafts/halving_t6_toy_v3_20261220.log`):
  preflight `s=3 kerSigmaDim=0 rankSigma=3`, RESULT
  `stoll_q_toy t=6 s=3 mu1_zero=1 mu_minus_z_sigmaD0=1
  newton_e=11 newton_f=1 nprimes=1 pass=1`, 0.561s, EXIT:0
  (sage-env PATH fix worked). Calibration
  (`drafts/halving_t6_calib_v3_20261220.log`): reps
  [4,8,12,16,20,24,28,32], RESULT `calib=1 N=100`, 1.047s, EXIT:0.
- **Slot H STOPPED — ladder exhausted, stop-for-repricing**
  (`drafts/halving_t6_v3_20261220.log`, all EXIT:4, no RESULT, no
  export): N=100 guard-invariant FAIL; ladder +40 N=140 same
  guard-invariant FAIL; ladder +40 N=180 halve FAIL (below).
  That is the pre-registered max 2 ladder reruns (queue §2H);
  the next step is repricing from per-depth loss (§4.1), **not**
  a third ladder step. In particular the N=180 miss by 1 bit
  (min_abs_prec=31 < T=32) must not be "fixed" by N=181/190/220:
  L_max over the unvisited tree is unknown and the N=100/140
  failures are not explained by the N=180 loss number.

## 0. Why Slot T/H may NOT run yet (correction, checked 2026-12-20)

- Landed: `drafts/t6_selmer_fast_v2.json`
  sha256 `6249d794d6df84e2197fbc922cb3679b2e45f3aff24f8cae7b5b8d993d8489a8`,
  certified (certifyMode=2, certifyResult=1, log pointer
  `drafts/pari_20261219_t6_certify.log`), kerDim=3, threshold=3,
  slack=0, isoUsed=0, **depUsed=1** (quote in every claim; see §5),
  descentPrimes=[2,3,47,8995391], omittedModelBadPrimes=[].
  `drafts/t6_v2_verify.log` records PASS (0 errors, 1 warning) —
  **that PASS is stale and must not be quoted as halving-ready.**
- Defect: sigma was computed on Bmat=<d0>, not the full kernel:
  `drafts/t6_selmer_fast_v2.gp:1062`
  `sigStageFast(gens, 16, 6, dec[1][1], 7, matrix(16,1,i,j,d0[i]), d0, [1])`.
  Hence stollSigma.sigmaMatrix is 13x1 (s=1), stollSigma.d0Coords=[1],
  kerSigmaDim=0, cond1=true **vacuously** — with s=1,
  im(sigma)={0,sigmaD0}=pi2Gamma by construction, so cond1/cond2
  test nothing. Provenance says so itself: "sigmaPairing
  THEORY-BRIDGE-B2a/Stoll-S1a wrt <d0>, canonical only if ker=<d0>"
  (kerDim=3, so not canonical). Top-level d0Coords=[1,1,0] in the
  same JSON is the full-kernel solve; sigma never saw it.
- Halving preflight confirmed the vacuity:
  `drafts/halving_t6_toy_20261220.log` prints
  `stoll_q preflight t=6 s=1 kerSigmaDim=0 rankSigma=1 ...`.
  A tree run on v2 would "pass" cond2 against a 1-column sigma
  while the true exclusion set is 2^3-2=6 elements. **Forbidden.**
- The verifier now catches this: `drafts/generic_selmer_verifier.py`
  (stollSigma full-kernel check, ~line 547: sigmaMatrix cols must
  equal kerDim, stollSigma.d0Coords len must equal kerDim).
  Re-run by author 2026-12-20 (light Python, no CAS):
  `FAIL (2 errors, 1 warnings)`, errors exactly
  "sigmaMatrix cols [1,...] != kerDim 3" and
  "stollSigma.d0Coords len != kerDim 3", exit 1. The v2 PASS log
  predates that check.
- Toy log also records two driver traps, both priced into §2:
  (a) first attempt EXIT:2 — toy-batch still requires
  `--t --selmer-json --N`; (b) retry EXIT:4
  `FAIL: GP binary 'gp' not found` — bare `gp` is not on PATH and
  the driver has **no --gp-binary flag**
  (`GpPairingOracle(..., gp_binary="gp")` default in
  `drafts/stoll_halving.py`); exact gp must be supplied via PATH:
  `~/miniforge3/envs/sage/bin/gp`. That EXIT:4 is gp-not-found,
  not a trust-floor refusal and not a cond2 failure; never quote
  it as either.

## 1. Slot E-v3 — full-kernel re-export (gate; cap 1800s, queue §2E)

Main-agent heavy-CAS slot only, one heavy job machine-wide.
Patch spec for `drafts/t6_selmer_fast_v3.gp` (copy of v2, minimal
diff; do not edit v2 in place — its sha256 is pinned above):

1. Move/repeat the sigma stage **after** kerBasis and the
   d0Coords solve exist (v2 computes sigma at line 1062, before
   the solve at ~1088-1131). Call with Bmat=kerBasis (16x3) and
   the solved d0coords (length 3; v2 top-level value [1,1,0] is
   the expected cross-check, recomputed in-script, never
   hardcoded): `sigStageFast(gens, 16, 6, dec[1][1], 7, kerBasis,
   d0, d0coords)`. sigStageFast already asserts
   Bmat*d0coords=d0vec, so a wrong solve fails loudly.
2. Provenance flags: drop "wrt <d0>, canonical only if ker=<d0>";
   sigmaPairing label becomes full-kernel-basis wording, still
   THEORY-BRIDGE-B2a/Stoll-S1a. Everything else verbatim:
   certifyMode=2, certifyResult=1, certifyLog pointer,
   depUsed=1, isoUsed=0, expectedKerDim=3. Never in-script certify.
3. Output `drafts/t6_selmer_fast_v3.json`; RESULT line must match
   v2 on kerDim=3/threshold=3/slack=0/isoUsed=0/depUsed=1 and
   differ exactly where sigma widens: sigma_rank reported over
   localDim=13 with s=3 columns, cond1 recomputed (no longer
   vacuous — a cond1=0 here is a stop-and-diagnose, queue §4).

Gate to Slot T (ALL required, same turn the export lands):

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/t6_selmer_fast_v3.gp drafts/t6_selmer_fast_v3.json
python3 drafts/generic_selmer_verifier.py --canonical \
  --expect-t 6 --expect-primes 2,3,47,8995391 \
  drafts/t6_selmer_fast_v3.json \
  > drafts/t6_v3_verify.log 2>&1; echo "EXIT:$?" >> drafts/t6_v3_verify.log
python3 - <<'PY'
import json
d = json.load(open("drafts/t6_selmer_fast_v3.json"))
ss = d["stollSigma"]
assert d["kerDim"] == 3 and d["threshold"] == 3 and d["depUsed"] == 1
assert all(len(r) == d["kerDim"] for r in ss["sigmaMatrix"]), "sigmaCols != kerDim"
assert len(ss["d0Coords"]) == 3 and ss["d0Coords"] == d["d0Coords"]
assert ss["cond1"] is True and any(ss["sigmaD0"])
print("SIGMA_GATE PASS s=3 sigmaCols=kerDim=3 depUsed=1")
PY
```

Verifier PASS with no saved log is unverified (agents.md brief
checklist #6); the explicit sigmaCols assert is kept even though
the verifier now checks it, because the v2 episode shows a PASS
log can predate the check that matters. Record v3 JSON sha256 in
the Slot H log header and pin it in the q-export (driver does
this; Slot V re-checks).

### Filename mismatch (queue vs disk) — resolved here

Queue §2 Slot V writes the verifier's second argument as
`drafts/t{t}_selmer_export.json`, i.e. `drafts/t6_selmer_export.json`.
**That file does not exist** (checked 2026-12-20); Branch A exports
are named `t{t}_selmer_fast_v{n}.json` (actual: v2 above, v3 after
§1). Do NOT copy/rename v3 to the queue name: provenance.script,
the header sha256 pin, and `stoll_q_verifier.py`'s filename/sha
checks all bind to the real file. Every command below uses
`drafts/t6_selmer_fast_v3.json`; queue §2's template name is
superseded for t6 by this sheet (main agent to fold the naming
fix into the queue when ticking Slot E).

## 2. Pre-flight (every heavy slot, queue §4)

```sh
cd ~/workspace/goormaghtigh-lean
free -h   # confirm no other heavy GP/Sage/Lean job; one CAS at a time
export PATH="$HOME/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print .../miniforge3/envs/sage/bin/gp, never bare/missing
sha256sum drafts/stoll_halving.py drafts/stoll_halving_hilbert_fast.gp \
          drafts/t6_selmer_fast_v3.json
```

Driver sha256 at writing: stoll_halving.py
`a88af702b66ddcff386dd613c0a761abd54c22cbd653f6ea9b29a8050c6f67fd`
(re-hash at run time; a changed driver reprices trust in §3-§4
expectations). Helper is passed explicitly
(`--gp-helper drafts/stoll_halving_hilbert_fast.gp`); the driver
default is the non-fast `stoll_halving_hilbert.gp` — do not
silently inherit it. Missing RESULT line = failure regardless of
EXIT; cap expiry = record + diagnose, never silently extend
(beyond-cap is a Jason machine-commitment decision).

## 3. Slot T — toy + calibration (cap 600s total, queue §2T)

Only after §1 gate PASS. Disk is Branch A X_A={y = 0 mod 4}
(never Branch B's y = 4 mod 8); pilot reps 4,8,...,32 (4 reps per
mod-8 subclass, slice reps 12/24 included, y=0 avoided); N=100
(queue N_start for t6; trust floor T=4t+8=32, driver precision
floor max(2e+guard,T)=max(22+10,32)=32 — N=100 clears both, the
ladder in §4 is the guarantee, not this arithmetic).

```sh
timeout 600 python3 drafts/stoll_halving.py --toy-batch \
  --t 6 --selmer-json drafts/t6_selmer_fast_v3.json \
  --N 100 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  > drafts/halving_t6_toy_v3.log 2>&1; echo "EXIT:$?" >> drafts/halving_t6_toy_v3.log

timeout 600 python3 drafts/stoll_halving.py --calibration-only \
  --t 6 --selmer-json drafts/t6_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 100 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  > drafts/halving_t6_calib_v3.log 2>&1; echo "EXIT:$?" >> drafts/halving_t6_calib_v3.log
```

(Log filenames: use actual run date suffix if not run 2026-12-20;
do not backdate, do not overwrite the v2 toy log — it is the
EXIT:2/EXIT:4 evidence.)

Gates: preflight line must read `t=6 s=3` (s=1 = wrong JSON,
stop immediately), sigmaD0_nonzero=1, mode=toy_batch /
calibration_only, reps as above. Toy RESULT:
`RESULT stoll_q_toy t=6 s=3 mu1_zero=1 mu_minus_z_sigmaD0=1
newton_e=11 newton_f=1 nprimes=1 pass=1 ...` + EXIT:0
(newton e=2t-1=11 is the J(Q2)[2]=0 certificate shape).
Calibration RESULT `... calib=1 N=100 ...` + EXIT:0, i.e.
vec(i(P_4))=vec(D0)=sigmaD0 and vec(i(P_4)+D0)=0 at length 13
(driver calibrates on reps[0]=4). Record wall times — they price
Slot H. Either failure = stop curve, diagnose
normalisation/sign/model, no tree (queue §2T/§4).

## 4. Slot H — halving tree (whole-run cap 900s, queue §2H)

```sh
timeout 900 python3 drafts/stoll_halving.py \
  --t 6 --selmer-json drafts/t6_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 100 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  --output drafts/stoll_q_t6_export.json \
  > drafts/halving_t6_v3.log 2>&1; echo "EXIT:$?" >> drafts/halving_t6_v3.log
```

Explicitly absent on first run: `--validation-only` (tag must be
q_computed; t6 is not a validation curve), `--allow-partition-union`,
`--force` (output must not pre-exist; if it does, stop and ask
why). Caps per queue: whole run 900s (t6/t8 band),
--gp-timeout 300s per batch (t<=11 band), --depth-cap 40 as FAIL
cap (hit = reported FAIL with partial path, never truncated Y,
never raised to force PASS). Driver internally reruns at
N+10=110 and asserts identical Y/depth/node vecs (stability);
the N pair to quote is 100/110.

Constancy outcomes (queue §2H, this pilot settles it for Branch A):
- Y identical across all 8 reps => constancy_at_mod=4; t8 onward
  drops to 4 slice reps 12,24,36,48.
- Y splits exactly by mod-8 class => rerun is a new, repriced
  slot with `--allow-partition-union` on the same 8 reps
  (partition exported, Y=union; GP calls double vs 4-rep plan —
  reprice before t8 Slot H). Driver without the flag refuses
  PASS export on non-constancy; that refusal is the guard
  working, not a cond2 failure.
- Y splits finer than mod 8 => **stop the whole queue**,
  subdivide mod 16, reprice before any further slot. Never
  export truncated Y.
- Record the conjugate-sign symmetry argument (i(Pbar)=-i(P),
  F2 pairing unchanged) in the t6 q-export provenance; second
  pilot slot only if the bridge reviewer demands a spot run.

N ladder: require N >= T+L (L=max loss_from_N over tree);
stability rerun at 110 identical Y; refusal => N+=40, whole tree
rerun, no resume across N, max 2 ladder reruns each under the
same 900s cap; third refusal stops the curve for repricing from
logged per-depth delta. EXIT:4 trust-floor refusal is the guard
working (C13 N=130 precedent), never a cond2 failure — and
distinguish it in the log from the v2 toy's EXIT:4 gp-not-found.

Gate to Slot V: `RESULT stoll_q t=6 s=3 cond2=1 tag=q_computed
depth=<d> |Y|=<n> N=<a>/<a+10> stable=1 constancy=<...> calib=1
GRH=0 isoUsed=0` + EXIT:0, export
`drafts/stoll_q_t6_export.json` with acceptance block all true,
cond2_excluded_in_Y=[], Selmer (v3) sha256 pinned. Depth 1 /
|Y|=4 is the C7/C13 observation, not a t6 expectation; depth>=2
is a measurement that reprices L via delta, not a failure.
cond2=0 with a consistent export is a genuine inclusion failure
(6 excluded candidates at s=3) — route per plan, do not rerun
to shop for a PASS. (N=100/110 above is superseded by §4.1
repricing; the command block is kept as the executed record.)

### 4.1 Repricing from per-depth loss (current state; do not extend ladder)

Executed attempts (`drafts/halving_t6_v3_20261220.log`):

| N | failure | numbers |
|---|---|---|
| 100 | Mumford invariant unverifiable at guard precision | remainder vals [-66,-68,-71,-71,-73], abs_precs [-44,-46,-49,-49,-51] |
| 140 | same | vals [-99,-102,-106,-107,-110], abs_precs [-70,-73,-77,-78,-81] |
| 180 | halve: no minimal monic w deg 0..5 verified (deg a=5) | deg_w=5 loss_from_N=149, min_abs_prec=31 < T=32 |

Reading, carefully:

1. **deg_w=5 is the only consistent degree, and that part is
   mathematics, not precision.** deg_w=0..4 are inconsistent with
   residual rhs val=3 (deg_w=3: val=6) at abs_prec 114–145, far
   above T=32: those systems are genuinely inconsistent, higher
   N will not (and must not) make them consistent. The candidate
   half has full-degree w (deg_w=5=g, deg a=5); only its
   double-back verification ran out of precision, by 1 bit.
   So the tree reached a real divisible class whose half is
   full-genus — consistent with the ill-conditioning mechanism
   in `drafts/halving_guard_repricing.md` §1.2 (disk-clustered
   Mumford data, Vandermonde denominators at 2).
2. **The three FAILs are not three points on one loss curve.**
   Remainder vals shift by ~-33..-37 when N goes 100→140
   (abs_prec min -51→-81), i.e. the guard-invariant remainder
   scales with N, while the N=180 halve node reports
   loss_from_N=149 (min_abs_prec=31). A fixed-node,
   N-independent loss L (repricing §1.2 point-sum behaviour)
   cannot simultaneously give loss≈151 at N=100, ≈221 at
   N=140, and 149 at N=180 — so either the failures are at
   different nodes/depths (higher N survives further into the
   tree before tripping), or the invariant-check abs_prec
   accounting (remainder of b^2-g_t mod a, `check_invariant` in
   `drafts/stoll_halving.py`) understates known bits by a
   denominator-valuation term that grows with the coefficients.
   Existing logs cannot distinguish these: **FAIL lines carry no
   rep, depth, node path, or deg_a** — per-depth δ is simply
   not in the record. That instrumentation gap, not N, is the
   blocker.
3. Therefore N must be repriced as N >= T + L_max + margin with
   L_max **measured per depth**, not by continuing +40 steps
   until EXIT:0 (which would also silently consume the queue's
   stop rule and could land a PASS whose unvisited-node loss
   was never bounded — stability N/N+10 does not bound loss at
   nodes neither run reached... both runs reach the same nodes
   only if both complete).

Repricing protocol (in order; steps 1–2 are code/light, step 3
is one main-agent CAS slot, step 4 is the production slot):

1. **Instrument** `drafts/stoll_halving.py` (disjoint code scope,
   self-test must stay green): every tree node logs
   `rep, depth, path, deg_a, min_abs_prec, loss_from_N` at
   pairing, halve, and double-back; every FAIL line carries the
   same fields plus, for invariant failures, the a/b coefficient
   vals and abs_precs (not just remainder). No tolerance change.
2. **Audit the invariant-check accounting** against the logged
   node: is remainder abs_prec = (known bits) or
   (val + known bits) double-counting a denominator? A planted
   self-test (exact half doubled back at known N) must show
   remainder abs_prec >= T whenever min_abs_prec >= T, else the
   guard is mispriced by construction and no N fixes it
   proportionally (vals scaling with N is the symptom to
   explain or refute).
3. **Diagnostic run** (not a ladder step, no PASS claim even if
   it completes): same command as §4 with instrumented driver,
   N_diag chosen to cover the worst observed loss with headroom
   — loss 149 observed at the halve node, guard failures
   suggesting effective loss up to ~221 if read naively — e.g.
   N_diag=260 (covers L<=228 at T=32), cap 900s, gp-timeout
   300s, output to a diagnostic filename, never
   `stoll_q_t6_export.json`. Purpose is the L(depth) curve:
   L_0, per-depth increments δ, L_max, depth reached, reps
   completed. GP/Python cost is not the constraint (toy 0.56s,
   calib 1.05s, tree attempts ~17s/~48s wall at N=100/140).
   If it aborts, the abort node + L(depth) so far is the
   deliverable; reprice again from that, still no blind +40.
4. **Production run** at N_prod = T + L_max + 10 (margin),
   rounded up to 10, stability pair N_prod/N_prod+10, fresh
   whole tree, §4 gates unchanged (constancy outcomes, depth
   cap 40 FAIL cap, RESULT or failure). Only this run may
   produce `drafts/stoll_q_t6_export.json` and feed Slot V.
   If L_max from step 3 implies N_prod > ~300 or δ per depth
   is large (>=~30) with depth still growing, stop and price
   the model/coordinate alternative (repricing §5) instead of
   buying bits — that is a main/Jason decision, not a ladder
   step.

## 5. Slot V — Q-verifier (light, same turn Slot H lands)

```sh
python3 drafts/stoll_q_verifier.py \
  drafts/stoll_q_t6_export.json drafts/t6_selmer_fast_v3.json \
  > drafts/stoll_q_t6_verify.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_t6_verify.log
```

Second argument is the v3 file actually consumed — NOT the
queue template's `drafts/t6_selmer_export.json` (§1 mismatch).
Until this RESULT exists, wording is "exporter-asserted", never
"verifier-passed" (C7/C13 still owe this; do not accumulate the
debt on Branch A). Only after Slot V may t6 be reported cond2
PASS, with labels in the same sentence: t6, tag=q_computed,
depth, |Y|, N=100/110 stable=1, constancy shape, calib=1,
EXIT:0, **unconditional (certifyMode=2/result=1), depUsed=1
flagged**, isoUsed=0, Q-verifier status. depUsed=1 travels
verbatim in every t6 claim until its reserve-row meaning is
discharged in the bridge — never dropped because kerDim=3=
threshold looks clean, never upgraded. Cond2 PASS alone closes
no curve: theory-bridge fields (B2a/B2b/B3/S1a/S1b), Coleman
true-Ann assembly, and Lean instantiation remain.

## 6. Stop rules recap (queue §4, t6 instance)

Stop + escalate to main, do not improvise: v3 RESULT mismatch vs
v2 landed numbers; verifier/sigmaCols gate FAIL; s!=3 preflight;
calibration failure; disk splits finer than mod 8; depth-cap
hit; third trust-floor refusal; cap expiry with no RESULT.
Forbidden: halving on v2 (or any s=1 sigma); re-selected test
elements (echoed from v3 JSON verbatim); Branch B disk/reps;
bare-gp invocation; quoting EXIT:2/EXIT:4/EXIT:124 as cond2
failures; silently extending caps; commit/push/submit without
Jason approval.

## Friction footer

- Slowed by: three stale-looking artefacts each told a different
  story — queue §0 "no Branch A Selmer JSON exists" (v2 landed
  since), t6_v2_verify.log PASS (predates the sigmaCols check),
  queue Slot V filename `t6_selmer_export.json` (never existed) —
  and the toy log's EXIT:4 needed driver-source reading to
  attribute to bare-gp PATH rather than trust floor. Then the
  tree FAIL lines carried no rep/depth/node, so three attempts
  (N=100/140/180) produced no per-depth loss curve to reprice
  from — the ladder was spent without buying the measurement
  the stop rule exists to force.
- Guessed: caps inherited from queue (900s/600s/300s) held with
  huge headroom (toy/calib ~1s, tree attempts <1min), but
  N_start=100 was far under the true loss (149 observed, guard
  failures worse); N_diag=260 in §4.1 is a headroom guess over
  the worst observed loss, explicitly a diagnostic, not a
  priced production N. Whether invariant-check abs_prec
  accounting double-counts a denominator is an open audit
  question (§4.1 step 2), not asserted.
- Rule that would help: (i) an export counts as halving-ready
  only with verifier PASS log + sigmaCols=kerDim assert +
  sha256 in the sheet that queues its halving slot, queue
  templates using on-disk `t{t}_selmer_fast_v{n}.json`; a PASS
  log without check version/date is stale on sight. (ii) No
  ladder rerun without per-node loss logging already in the
  driver: a FAIL line without rep/depth/path/deg_a/
  min_abs_prec/loss_from_N wastes the slot, because the
  stop-for-repricing rule can only fire on data the log
  actually contains.
