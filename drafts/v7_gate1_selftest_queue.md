# v7 gate 1–2 queue — exact commands + log names (NOT authorised for production)

Swarm32 10/10, 2026-12-20. **Queue only**: no Lean, no git, no CAS
run was made for this draft; nothing committed/pushed/submitted.
This sheet authorises nothing. Each step is main-scheduled, one
heavy CAS at a time (check no other CAS/Lean job running first),
stop at first failure, no silent cap extension / N bump / retry.
Governing text: STATUS.md "Halving driver v7 candidate — NOT
authorised for production", gates (1)–(4); plan detail in
`drafts/v7_regression_plan.md` §3–§4. This queue covers **gate 1**
and the **gate-2 pre-rungs only** (see §4 caveat). No tree/prod/
diag run, no export, no cond2 claim, no repricing, no t11 N is
queued or authorised here; v6 `drafts/stoll_halving.py` remains
the production driver behind every quoted cond2 row.

Driver pinned: `drafts/stoll_halving_v7.py` sha256
`93922266773753034bea85a93324250e67cca0a34555af997a2d126aaca74816`
(verified by sha256sum while writing this sheet; re-pin in each
log header at run time — if it differs, stop, do not run).

## 0. Preflight (before every step, logged in that step's log)

gp is `/home/hatch/miniforge3/envs/sage/bin/gp`, **never bare
`gp`** (agents.md item 5; bare PATH gp is a different binary and
has caused EXIT:4/127). v7 defaults to the right path
(`stoll_halving_v7.py:2725`) but the wrapper still preflights:

```bash
cd ~/workspace/goormaghtigh-lean
test -x /home/hatch/miniforge3/envs/sage/bin/gp
export PATH="/home/hatch/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print /home/hatch/miniforge3/envs/sage/bin/gp
```

Each log below starts with a START header (UTC timestamp, cap,
free memory via `free -m | head -2`) and sha256 pins, and ends
with `EXIT:$?` appended by the wrapper — a log with no EXIT line
is unverified, dead pid + no EXIT is not a result. Log names are
new and dated; if a named log already exists at run time, stop
and re-date, never overwrite/append to a prior run's log.

## 1. Gate 1 — §6 self-tests, logged

Log: `drafts/halving_v7_selftest_20261220.log` (does not exist
yet). Light (no GP, no Lean per `--self-test` help), cap 600s
for uniformity with the v6 toy/calib caps.

```bash
cd ~/workspace/goormaghtigh-lean
export PATH="/home/hatch/miniforge3/envs/sage/bin:$PATH"
{ echo "START v7 self-test cap600 $(date -u +%FT%TZ) PATH sage-env"
  free -m | head -2
  sha256sum drafts/stoll_halving_v7.py
} > drafts/halving_v7_selftest_20261220.log 2>&1
timeout 600 python3 drafts/stoll_halving_v7.py --self-test \
  >> drafts/halving_v7_selftest_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_v7_selftest_20261220.log
```

Pass = `EXIT:0` and final line
`RESULT self_test stoll_halving_v7 groups=<g> pass=<g> halve=stoll-5.1-c4-cert-v7 gp=not-run synthetic_oracles=labelled`
with `groups == pass`, including the
`halve-cert-verify-no-cantor-double` check (mumford_double
count == 0) and the mutation refusals. Re-quote the group count
(e.g. the 17/17 in `drafts/status_2217.md`) **only** from this
log. Any FAIL/exception/EXIT≠0: gate 1 not passed, stop — do
not proceed to §2, do not patch-and-rerun inside this queue.

## 2. Gate 2 pre-rungs — toy + calibration, t6 only, priced N=100

One completed unconditional curve satisfies gate 2 (STATUS);
t6 is cheapest (v6 toy 0.561s, calib 1.047s) and unconditional
via bnfcertify. t8/t10 are **not** in this queue (t8 = optional
confirming curve, t10 = GRH-conditional extra regression; both
per `drafts/v7_regression_plan.md` §3, separately scheduled).
Flags are the v6 t6 commands (`drafts/t6_halving_exec.md`
§ toy/calib) with only the driver swapped to v7; priced N,
guard, disk, reps, d0, gp-helper, gp-timeout unchanged. Selmer
input unchanged, do not regenerate:
`drafts/t6_selmer_fast_v3.json` sha256
`b1567fed29fb2a190903ba299c8d5ad651b07043438e6aaaace05777a3f8f4b6`.

Mode discipline (v7 `run_driver`, ~line 3474): `--toy-batch` /
`--calibration-only` write **no export** and refuse
`--output`/`--force`/`--allow-partition-union`/
`--validation-only` (ConfigError, EXIT:2) — so no `--output`
flag below, correcting `drafts/v7_regression_plan.md` §4B which
listed one. Toy also drops disk flags; calibration requires
them and drops `--output`.

### 2a. Toy batch

Log: `drafts/halving_t6_toy_v7_20261220.log` (does not exist yet).
Baseline: `drafts/halving_t6_toy_v3_20261220.log`.

```bash
cd ~/workspace/goormaghtigh-lean
export PATH="/home/hatch/miniforge3/envs/sage/bin:$PATH"
{ echo "START t6 toy-batch v7 N100 cap600 $(date -u +%FT%TZ) PATH sage-env"
  free -m | head -2
  sha256sum drafts/stoll_halving_v7.py drafts/t6_selmer_fast_v3.json
} > drafts/halving_t6_toy_v7_20261220.log 2>&1
timeout 600 python3 drafts/stoll_halving_v7.py --toy-batch \
  --t 6 --selmer-json drafts/t6_selmer_fast_v3.json \
  --N 100 --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t6_toy_v7_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t6_toy_v7_20261220.log
```

Pass = `EXIT:0` and
`RESULT stoll_q_toy t=6 s=3 mu1_zero=1 mu_minus_z_sigmaD0=1 newton_e=11 newton_f=1 nprimes=1 pass=1`
(runtime may differ), preflight `mode=toy_batch N=100 floor=32
reps=[]`, trust floor `T=32 loss_budget=68` — identical to the
`drafts/halving_t6_toy_v3_20261220.log` except driver/runtime lines.

### 2b. Calibration only (only after 2a passes, logged)

Log: `drafts/halving_t6_calib_v7_20261220.log` (does not exist
yet). Baseline: `drafts/halving_t6_calib_v3_20261220.log`.

```bash
cd ~/workspace/goormaghtigh-lean
export PATH="/home/hatch/miniforge3/envs/sage/bin:$PATH"
{ echo "START t6 calibration v7 N100 cap600 $(date -u +%FT%TZ) PATH sage-env"
  free -m | head -2
  sha256sum drafts/stoll_halving_v7.py drafts/t6_selmer_fast_v3.json
} > drafts/halving_t6_calib_v7_20261220.log 2>&1
timeout 600 python3 drafts/stoll_halving_v7.py --calibration-only \
  --t 6 --selmer-json drafts/t6_selmer_fast_v3.json \
  --disk-mod 4 --disk-residue 0 --disk-reps 4,8,12,16,20,24,28,32 \
  --N 100 --guard 10 --depth-cap 40 \
  --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1 \
  --gp-helper drafts/stoll_halving_hilbert_fast.gp --gp-timeout 300 \
  >> drafts/halving_t6_calib_v7_20261220.log 2>&1
echo "EXIT:$?" >> drafts/halving_t6_calib_v7_20261220.log
```

Pass = `EXIT:0` and
`RESULT stoll_q_calibration t=6 s=3 y0=4 calib=1 N=100 newton_e=11 newton_f=1 nprimes=1`
(runtime may differ), preflight `mode=calibration_only N=100
floor=32 reps=[4, 8, 12, 16, 20, 24, 28, 32]`.

## 3. Failure triage (fail-closed)

- EXIT:2 = config/mode refusal (e.g. stray `--output`); fix the
  command sheet, not the driver, and re-queue — not a math result.
- EXIT:3 = TODO gate; EXIT:4 = driver FAIL (incl. gp-not-found
  if preflight was skipped — check `command -v gp` first, never
  quote as cond2/trust-floor failure); EXIT:124 = timeout —
  do not extend the 600s cap silently (main/Jason decision).
- RESULT mismatch vs §2 baselines (pass/calib/newton_e) with
  clean EXIT:0 is the serious case: stop rollout, v6 rows stay
  quotable, v7 stays unauthorised; first suspects per
  `drafts/v7_regression_plan.md` §6 / spec §7.3.
- Quote RESULT/EXIT verbatim with the full log path either way;
  STATUS/README/OBLIGATIONS/agents.md fold-in is the main
  integration slot, not this queue.

## 4. What this queue does NOT close

Gate 2 as written in STATUS also requires Y/tree shape/pairing
vectors identical to the v6 export
(`drafts/stoll_q_t6_export.json`, sha256
`9a4964c42f8fc78d2288681e4cfe5300e2f89d3cf92045d7b3608fb8802a3144`;
Y in `drafts/v7_regression_plan.md` §2). Toy+calib produce no
Y and no export, so §1+§2 passing closes gate 1 and the gate-2
pre-rungs only; the prod-N (t6 N=610) Y regression is a
separate, later, main-scheduled step
(`drafts/v7_regression_plan.md` §4C, labelled regression/diag,
not production), and gates 3–4 (cross-validation diag,
repricing) remain untouched. Nothing in this queue authorises
that run or any production use of v7.

## 5. Friction footer

- Slowed: `drafts/v7_regression_plan.md` §4B lists `--output`
  on the toy command, which v7 mode discipline refuses
  (EXIT:2) — had to read `run_driver` (~line 3474) to catch it
  before copying the command into this queue.
- Guessed: cap 600s for the self-test (no v6 precedent; toy/
  calib caps are 600 in the t6 START headers, v6 runtimes
  ~0.6–1.0s, so ample, but v7 cert-check cost is unmeasured);
  log-name stem `halving_v7_selftest_` follows the
  `halving_t6_toy_v3_` pattern with no existing v7 log to copy.
- Rule: a queue sheet copying a command from a plan must check
  it against the driver's mode-discipline refusals, not just
  argparse — a flag that parses can still be refused at runtime,
  and the resulting EXIT:2 would burn a scheduled CAS slot.
