# C19 halving — execution sheet (toy / calibration / N=230/240 tree)

Date: 2026-12-20 (PST). Scope: this file only; no Lean, no git, no heavy
CAS run in this slot, nothing committed. Source of truth:
`drafts/c19_halving_runbook.md` §4–§6, updated for the now-existing Selmer
JSON. Driver CLI verified this slot against
`python3 drafts/stoll_halving.py --help` (exit 0) and the argparse /
`run_driver` source in `drafts/stoll_halving.py` (lines ~2469–2636);
every flag below exists with the spelling shown. Run all commands from
repo root `~/workspace/goormaghtigh-lean`, one heavy CAS job at a time,
main agent serializes the slot. Nothing committed/pushed/submitted
without Jason approval.

## 0. What changed since the runbook: exporter gate is CLEARED

Runbook §0/§2 blocked halving on a missing Selmer JSON. That block is
gone — do not redo the exporter step:

- `drafts/c19_selmer_export.json` EXISTS.
  sha256 `af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`
  (matches the sha line in `drafts/c19_verify.log`).
- `drafts/c19_verify.log`: generic verifier **PASS (0 errors, 4 warnings)**,
  `VERIFY_EXIT:0`. Warnings are the expected labels, not defects:
  GRH-CONDITIONAL class/units, fieldDisc cofactor note, 2 quadpair +
  14 divpoly exporter-asserted square-in-extension certs, 1 iso witness
  (ALGEBRAIC-B2a; quote kerDimUpper, not bare kerDim).
- JSON pins (read this slot): t=19, genus 18, degree 37, ambientDim 52,
  expectedKerDim 6, threshold 16, `isoUsed=1`, `kerDimUpper=7`,
  `kerDimNoIsoRows=6` (runbook §7 unknown #2 resolved: dropping the iso
  row leaves kerDim 6), provenance script `drafts/c19_exporter_port.gp`,
  certifyMode=0/certifyResult=0 (bnfcertify never run — do not start it
  in the halving slot).
- `stollSigma`: localDim=39, rankAug=39, complete=true, cond1=true,
  kerSigmaDim=0, testLabels 39, testCoeffs 39×37, sigmaMatrix 39×6,
  sigmaD0 length 39 nonzero, d0Coords `[1,0,1,0,0,0]`.
- No `drafts/stoll_q_c19_export.json` and no `drafts/stoll_q_c19*.log`
  yet (verified absent) — the commands below are first-run commands,
  hence no `--force` anywhere.

Expected driver preflight on every step: `s=6 kerSigmaDim=0 rankSigma=6
sigmaD0_nonzero=1`. Anything else = STOP, the export is not the pinned
one (check sha256 first).

## 1. Caps and pins (runbook §4–§5, unchanged)

- **N=230, stability pair 230/240** in one tree invocation (driver reruns
  the tree at N+10 internally; there is no `--N2` flag). Trust floor
  T=2e+10=84 (e=37), loss budget 146. Do not use C13's 170 (budget 86 <
  genus-scaled loss ≈110) and do not use floor 84.
- `--guard 10` and `--depth-cap 40` passed explicitly (both happen to be
  the argparse defaults; explicit beats default if defaults ever move).
  Depth cap is a pre-registered FAIL cap, never raised to force a pass.
- `--gp-timeout` is **per GP batch** and its argparse default is 3600 —
  always pass it explicitly: **600** toy/calibration, **900** tree.
  Outer wrappers: `timeout 900` toy, `timeout 900` calibration,
  `timeout 3600` tree. Never silently extend a cap; expiry = record +
  diagnose, longer = Jason machine-commitment decision.
- Fast helper only: `--gp-helper drafts/stoll_halving_hilbert_fast.gp`
  (zero `nfhilbert` calls). The naive helper is dead at deg 25 and a
  non-starter at deg 37; a naive-helper run is void, not slow. If
  `--gp-helper` is omitted the driver defaults to the naive
  `stoll_halving_hilbert.gp` next to itself — omission is a runbook
  violation, check the command line before launching.
- Disk: `--disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28`,
  `--branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1` (all explicit; argparse
  defaults for sqrt-sign/d0 match but branch defaults to `unspecified`).
- First run: **no** `--allow-partition-union`, **no** `--force`,
  **no** `--validation-only` (C7-only; C19 tag must be `q_computed`).
  Driver mode discipline (verified in source): `--toy-batch` and
  `--calibration-only` are mutually exclusive, and either one combined
  with `--output`/`--force`/`--allow-partition-union`/`--validation-only`
  is a ConfigError (exit 2). Toy drops disk flags; calibration drops
  `--output`; tree requires disk flags + `--output`.
- Helper sets `default(parisize, 4000000000)` (4 GB): confirm free memory
  in pre-flight; no concurrent Selmer/certify/Lean job.

Pre-flight (light, no CAS): sha256 of `drafts/c19_selmer_export.json`
matches §0, verifier PASS on record (`drafts/c19_verify.log`), output
`drafts/stoll_q_c19_export.json` absent, no other heavy job, free
memory ≥ 4 GB. Log filenames below use the actual run date 20261220;
if the slot slips, rename to the real date — do not backdate.

## 2. Step A — self-tests (light Python, no GP)

```sh
python3 drafts/stoll_halving.py --self-test
python3 drafts/stoll_q_verifier.py --self-test
```

Gate: both exit 0; record the actual lines. Any failure = stop before
any GP batch.

## 3. Step B — GP toy gate (first C19 GP use; prices deg-37 batches)

```sh
timeout 900 python3 drafts/stoll_halving.py --toy-batch \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --N 230 --guard 10 --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 600 \
  > drafts/stoll_q_c19_toy_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_toy_20261220.log
```

(No disk flags, no `--output` — driver refuses them in toy mode.)
Expected log lines:

```
stoll_q preflight t=19 s=6 kerSigmaDim=0 rankSigma=6 sigmaD0_nonzero=1 mode=toy_batch cond2_tag=q_computed N=230 floor=84 reps=[]
stoll_q trust_floor T=84 N=230 loss_budget=146 (...)
RESULT stoll_q_toy t=19 s=6 mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=37 newton_f=1 nprimes=1 pass=1 runtime_seconds=<...>
EXIT:0
```

NEWTON e=37/f=1/nprimes=1 is the exported J(Q₂)[2]=0 certificate.
Gate: RESULT present with pass=1 and EXIT:0, else STOP — definitions/
toy diagnosis before any tree batch. Record wall time: if the toy batch
exceeds ~300 s, stop and reprice Step D caps from the measured batch
price before the tree slot; do not just raise caps.

## 4. Step C — calibration-only (production pairing path, no tree/export)

```sh
timeout 900 python3 drafts/stoll_halving.py --calibration-only \
  --t 19 --selmer-json drafts/c19_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 230 --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 600 \
  > drafts/stoll_q_c19_calib_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_calib_20261220.log
```

(No `--output` — driver refuses it in calibration mode.) Internally
asserts `vec(i(P_4)) = vec(D0) = sigmaD0` and `vec(i(P_4)+D0) = 0`
(length 39). Expected:

```
stoll_q preflight t=19 s=6 kerSigmaDim=0 rankSigma=6 sigmaD0_nonzero=1 mode=calibration_only cond2_tag=q_computed N=230 floor=84 reps=[4, 12, 20, 28]
RESULT stoll_q_calibration t=19 s=6 y0=4 calib=1 N=230 newton_e=37 newton_f=1 nprimes=1 runtime_seconds=<...>
EXIT:0
```

Gate: calib=1 + EXIT:0. Failure = normalisation/sign/model mismatch:
fix the declaration, do not run the tree. No skip flag exists.

## 5. Step D — halving tree, N=230/240 pair, export

Only after Steps A–C pass in order, same serialized slot discipline:

```sh
timeout 3600 python3 drafts/stoll_halving.py \
  --t 19 \
  --selmer-json drafts/c19_selmer_export.json \
  --disk-mod 8 --disk-residue 4 --disk-reps 4,12,20,28 \
  --N 230 --guard 10 --depth-cap 40 \
  --branch B --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp \
  --gp-timeout 900 \
  --output drafts/stoll_q_c19_export.json \
  > drafts/stoll_q_c19_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_c19_20261220.log
```

One invocation does: calibration + tree at N=230, calibration + tree at
N=240, Y/depth/node-vec stability assert, constancy assert across the
4 reps, export write. Expected on PASS:

```
stoll_q preflight t=19 s=6 kerSigmaDim=0 rankSigma=6 sigmaD0_nonzero=1 mode=tree cond2_tag=q_computed N=230 floor=84 reps=[4, 12, 20, 28]
stoll_q trust_floor T=84 N=230 loss_budget=146 (...)
RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=<d> |Y|=<n> N=230/240 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1
EXIT:0
```

Missing RESULT line = failure whatever the exit code. Runtime estimate
order 10–15 min at depth 1 (~6 Gram-dominated batches) — estimate, not
a promise; depth/|Y|/ν at C19 are UNKNOWN until this runs.

## 6. Step E — verifier, same slot, immediately after (only if export exists)

```sh
python3 drafts/stoll_q_verifier.py drafts/stoll_q_c19_export.json drafts/c19_selmer_export.json
```

Gate: verifier PASS before the result is quoted anywhere. (Verifier does
not recheck halving arithmetic beyond doubling flags, tree completeness,
disk constancy, σ correctness, or the Newton cert — S1b labels stand.)

## 7. Quoting rule: isoUsed=1 + GRH, always

- Expected RESULT suffix is `GRH=1 isoUsed=1`. If it prints `isoUsed=0`
  or `unknown` (or `GRH=unknown`), provenance inheritance broke — STOP,
  do not accept the run. (C7's `isoUsed=unknown` was a legacy export and
  is not acceptable at C19.)
- A cond2 PASS reads, verbatim strength: **"cond2=1 modulo GRH ambient
  + ALGEBRAIC-B2a iso row at v=2 (true span 17/18, kerDimUpper=7) +
  B2a/S1a pairing identification"** — never at C13 (`isoUsed=0`)
  strength, never bare "cond2=1", never bare kerDim=6 where the bound
  is used (quote kerDimUpper=7; threshold 16, slack 9 on the upper).
- Why: the iso completion row can only shrink the exported kernel below
  the true Selmer kernel; true s may be 7 and exported σ (39×6) may be
  missing a column, making cond2's exclusion set incomplete
  (runbook §3). `kerDimNoIsoRows=6` does not discharge this — it says
  the bound survives dropping the row, not that the row is a true local
  row.
- Discharge routes (not part of this slot): (a) true-row replacement via
  exact square test, re-export isoUsed=0, halving rerun if σ/testCoeffs
  change; or (b) written B2a justification that the completion row lies
  in the true annihilator. Y data stays reusable under (a) iff
  testLabels/testCoeffs are unchanged — record which case holds.
- Iso resolution is NOT a prerequisite for running Steps A–E; it is a
  prerequisite for trusting/quoting cond2 at full strength.

## 8. Stop rules (runbook §6; exit codes verified in `main`)

Exit codes: `0` acceptance.overall true; `2` config/Selmer-validation
error (incl. N below floor 84, rep off-disk, output exists without
`--force`, mode-discipline violations); `3` TODO gate (helper missing;
constancy failure without `--allow-partition-union` — no PASS export);
`4` halving failure OR export written with acceptance.overall false
(distinguish by export + RESULT existence).

- **PASS** (exit 0, cond2=1, stable=1, constancy=mod8, calib=1,
  depth<40, excluded empty, `GRH=1 isoUsed=1`): accept only after
  Step E verifier PASS; quote per §7.
- **Inclusion FAIL** (export written, cond2=0, some excluded im-σ
  element in Y, exit 4): genuine mathematical outcome, not a bug by
  default — ≤62 excluded candidates at s=6 makes this the live risk.
  Recheck calibration + precision once (rerun N+20 ⇒ 250/260, same caps
  discipline), then route C19 to Route B (generator search/parity;
  parity at s≤7 via kerDimUpper until isoUsed=0, not s=6). Export the
  FAIL; never overwrite with `--force`, never widen partition or raise
  depth cap to pass. Record whether the offending element involves the
  iso-row kernel direction (§7 recomputation may apply).
- **Calibration / homomorphism FAIL** (`vec(Q+D0) ≠ vec(Q)+sigmaD0`),
  both-cosets-divisible, half does not double back mod 2^84,
  odd-valuation sqrt refusal: stop, no export; declaration or code bug
  until proven otherwise.
- **Trust-floor / precision abort** (`min_abs_prec < 84`): ladder —
  rerun whole tree at N+=40 (270/280), max 2 reruns, no resume across
  N, then stop and reprice from logged per-depth loss. Log the aborting
  node's loss_from_N; it replaces the §1 scaling estimate with a C19
  measurement.
- **Precision instability** (Y/depth/vecs differ 230 vs 240): no PASS
  export (driver raises before writing); +20 once (250/260), still
  unstable ⇒ log depth/ν evidence, stop.
- **Depth cap 40 hit**: exit 4, partial path in error message, no
  export. Record path vectors from log; never truncate/reconstruct Y
  by hand.
- **Constancy FAIL** (Y differs across reps 4,12,20,28): exit 3, no
  PASS export. Next step is a briefed decision (subdivide / labelled
  partition union), not an immediate `--allow-partition-union` rerun.
- **GP helper FAIL** (FAIL line, missing RESULT, wrong e/f/nprimes,
  PAIRVEC count/order/length mismatch — length must be 39 — batch
  timeout): abort; toy check before any rerun; confirm the fast helper
  was actually on the command line.
- **Preflight drift** (s≠6, kerSigmaDim≠0, rankSigma≠6, floor≠84,
  reps≠[4,12,20,28], sha256 mismatch): stop before consuming a CAS
  slot; the pins in §0 are void until re-pinned.
- **Cap expiry** (outer timeout or gp-timeout): record + diagnose; do
  not silently extend. Longer caps are a Jason machine-commitment
  decision.

Bookkeeping on RESULT (parent agent, same turn): STATUS row with
`s=6, kerSigmaDim=0, rankSigma=6, sigmaD0_nonzero=1, cond2
tag=q_computed, GRH=1, isoUsed=1, kerDimUpper=7`, depth/|Y|/runtime/
L_max recorded as Branch A t19 budget input (t19 reuses this
field/Selmer state; no duplicate bnfinit). Lean instantiation (σ 39×6,
qSet=Y) is a separate serialized main-only check, not part of the CAS
slot. Update STATUS/plan/README/OBLIGATIONS/agents.md on material
change. Nothing committed/pushed/submitted without Jason approval.

## Friction footer

- Slowed by: runbook §0/§2 still describes the exporter as the blocking
  step, but the JSON + verifier PASS landed after it was written, so
  this sheet had to re-verify every "owed" item against the actual
  JSON/log (sha, kerDimNoIsoRows=6, d0Coords) rather than trusting the
  runbook's unknowns register; log dates also rolled to 20261220.
- Guessed: nothing new — N=230/240, gp-timeout 600/900, outer
  900/900/3600 are carried verbatim from runbook §4–§5 as
  pre-registered estimates (genus-scaled C13 loss, Gram-column proxies)
  with their ladders; C19 depth/|Y|/loss/constancy remain UNKNOWN
  until Step D runs.
- Rule that would help: when a runbook's blocking artifact lands, the
  landing slot should stamp the runbook header "§0/§2 superseded,
  JSON sha … verifier PASS" in the same turn, so the next exec sheet
  starts from the gate state instead of re-deriving it.
