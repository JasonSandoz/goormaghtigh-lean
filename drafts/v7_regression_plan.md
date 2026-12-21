# v7 regression plan — rerun t6 / t8 / t10 known rows, compare Y

Swarm31 9/10, 2026-12-20. **Plan only**: no Lean, no git, no CAS run
was made for this draft; nothing committed/pushed/submitted. Every
run below is main-scheduled, one heavy CAS at a time, and nothing
here authorises a v7 run (STATUS.md v7 paragraph, verbatim gate
below).

## 1. Purpose / what v7 changes

`drafts/stoll_halving_v7.py` (5006 lines, sha256 `93922266…a74816`,
STATUS.md ~03:03 PST fold) implements
`drafts/halving_verify_fix_spec.md`: halve acceptance by Stoll
Prop. 5.1 hypothesis certificate (u,v,w,r,s) + quotient/Bézout
witnesses, rechecked by polynomial multiplication only, residuals
certified zero mod 2^T with residual abs_prec ≥ T, unified
`HalfCert` also for identity/squarefree-only halves,
`doubling_verified=false` exported explicitly; no Cantor double in
acceptance or N pricing (self-test cross-check only). v6
`drafts/stoll_halving.py` remains the production driver behind
every cond2 row. As of the STATUS fold no v7
self-test/toy/calib/diag/prod log is quotable as a cond2 row
(self-test 17/17 is driver-only per `drafts/status_2217.md`).
Regression question: at the **same priced N** as the known v6
rows, does v7 reproduce the same `Y` (sorted deduped union of
pairing vectors over tree nodes/representatives), tree shape and
pairing vectors? Node losses **will** differ (no `double` stage) —
expected, not a failure (spec §7.2).

## 2. Known rows to rerun — v6 baseline (compare target)

All three: `cond2=1 tag=q_computed depth=4 |Y|=4 stable=1
constancy=mod4 calib=1 isoUsed=0 EXIT:0`, reps `[4,8,12,16,20,24,28,32]`,
disk `y ≡ 0 (mod 4)`, guard 10, sqrt-sign 1, d0-a `0,1`, d0-b `1`,
branch A. Y below as bitstrings in export order (row 0 = 0 vector).

| t | s | N pair | T | GRH | v6 prod log (cap) | v6 export (sha256 head) | header runtime |
|---|---|---|---|---|---|---|---|
| 6 | 3 | 610/620 | 32 | unknown (t6 unconditional via bnfcertify, not this tag) | `drafts/halving_t6_prod_v6_n610_20261220.log` (cap900) | `drafts/stoll_q_t6_export.json` `9a4964c42f8fc78d…` | 46.7s |
| 8 | 3 | 1280/1290 | 40 | unknown (t8 unconditional via bnfcertify) | `drafts/halving_t8_prod_v6_n1280_20261220.log` (cap900, "v6b") | `drafts/stoll_q_t8_export.json` `fca3a3c117652881…` | 67.8s |
| 10 | 2 | 1340/1350 | 48 | **1 — GRH-conditional, label travels** | `drafts/halving_t10_prod_v6_n1340_20261220.log` (cap1800, gp-timeout600) | `drafts/stoll_q_t10_export.json` `e432f263bcbc2761…` | 120.8s |

Selmer inputs (unchanged, do not regenerate):
`drafts/t6_selmer_fast_v3.json` (sha256 in export header
`b1567fed…`), `drafts/t8_selmer_fast_v3.json` (`24c65626…`),
`drafts/t10_selmer_fast_v3.json` (`339fa5af…`). Re-pin sha256 of
driver + selmer json + v6 export in each new log header before
running (standing rule; v6 logs do this).

Baseline Y (exact, from the v6 exports above):

- t6 (len 13): `0000000000000`, `0000000000010`,
  `0111000000100`, `0111000000110`
- t8 (len 17): `00000000000000000`, `00000000001111101`,
  `01001101000111111`, `01001101001000010`
- t10 (len 21): `000000000000000000000`,
  `000000000000000001000`, `000000111100010000011`,
  `000000111100010001011`

Toy/calib baselines (no Y — pre-rungs only): t6 toy+calib N=100
(`halving_t6_toy_v3_20261220.log` pass=1 newton_e=11;
`halving_t6_calib_v3_20261220.log` calib=1), t8 toy+calib N=120
(`halving_t8_toycalib_v3_20261220.log`, newton_e=15), t10 toy+calib
N=140 (`halving_t10_toy_v6_20261220.log` pass=1 newton_e=19;
`halving_t10_calib_v6_20261220.log` calib=1), all EXIT:0.

## 3. Gates per STATUS v7 paragraph (do not reorder/skip)

STATUS.md, "Halving driver v7 candidate — NOT authorised for
production", gates before any production use (spec §7,
main-scheduled, one heavy CAS at a time; nothing here authorises
a v7 run):

1. §6 self-tests pass, logged.
2. Toy + calibration rerun at existing priced N on **one**
   completed unconditional curve (**t6 or t8**), Y/tree
   shape/pairing vectors identical to the v6 export.
3. Cross-validation diag — cert acceptance at every node where
   v6 double acceptance held, any disagreement fail-closed.
4. Only then reprice `N ≥ T + max(L_half, L_Q+D0, L_pairing,
   L_cert)` from a fresh diag — v6 double-loss columns are void
   for v7 and must not be carried over; t11 gets no N from v7 or
   the spec (overshoot diag = main/Jason machine-commitment
   decision; t11 stop-and-report stands).

Consequences for this plan: (a) gate 2 is satisfied by **one** of
t6/t8 — run t6 first (cheapest, unconditional); t8 is the
confirming second curve, t10 is **extra** regression only
(GRH-conditional, cannot satisfy gate 2, never upgrades GRH).
(b) Toy/calib alone produce no Y, so the Y comparison needs the
prod-N tree rerun in §4 step C — label it regression/diag, not
production, until gates 1–3 pass and main folds it in.
(c) No repricing, no t11 N, no cond2 claim for v7 from any step
here; quote v7 only as cert driver + self-test until a RESULT
log exists.

## 4. Rerun procedure (exact shape; main schedules each step)

**gp absolute-path note (standing rule, agents.md item 5):** gp is
`/home/hatch/miniforge3/envs/sage/bin/gp` (symlink → `gp-2.17`),
**never bare `gp`** — bare PATH gp is a different binary
(`/usr/bin/gp`, 2.15.4 per `drafts/sage_availability.md`) and
bare-gp defaults have already caused EXIT:4/127 failures
(agents.md swarm5/6/10; t17 retry1 EXIT:127 gp-not-on-PATH).
v7 hardcodes the right default (`stoll_halving_v7.py:2725`,
`Path.home()/"miniforge3/envs/sage/bin/gp"`), but every wrapper
still preflights and logs it:

```bash
test -x /home/hatch/miniforge3/envs/sage/bin/gp
export PATH="/home/hatch/miniforge3/envs/sage/bin:$PATH"
command -v gp   # must print /home/hatch/miniforge3/envs/sage/bin/gp
```

Order (stop at first failure, §6; one heavy CAS at a time, check
no other CAS/Lean job running first):

- **A. Self-test (gate 1):** `python3 drafts/stoll_halving_v7.py
  --self-test`, logged to a new dated log; must show §6 tests
  incl. `halve-cert-verify-no-cantor-double` (mumford_double
  count == 0) and mutation refusals. Re-quote 17/17 only from
  this log.
- **B. Toy + calib, t6 then t8 (gate 2 pre-rungs):** same flags
  as v6 pricing sheets, driver swapped to v7, priced N unchanged
  (t6 N=100, t8 N=120; t10 N=140 only in step D):
  `timeout 600 python3 drafts/stoll_halving_v7.py --toy-batch
  --t 6 --selmer-json drafts/t6_selmer_fast_v3.json --N 100
  --guard 10 --branch A --sqrt-sign 1 --d0-a 0,1 --d0-b 1
  --gp-helper drafts/stoll_halving_hilbert_fast.gp
  --gp-timeout 300 --output drafts/stoll_q_t6_toy_v7_export.json`
  and `--calibration-only` with `--disk-mod 4 --disk-residue 0
  --disk-reps 4,8,12,16,20,24,28,32` added. Expect pass=1 /
  calib=1, same newton_e (11 / 15). New log/export names only —
  never overwrite v6 exports.
- **C. Prod-N Y regression, t6 → t8:** tree mode at v6 priced N
  (t6 N=610 cap900, t8 N=1280 cap900), same selmer json/reps/
  guard/d0 flags, `--output drafts/stoll_q_t{6,8}_v7_regression_export.json`.
  This doubles as gate-3 cross-validation material: cert
  acceptance must hold at every node v6 accepted.
- **D. t10 last, only after A–C pass:** toy/calib N=140, then
  tree N=1340 cap1800 gp-timeout600, GRH=1 on every line quoted.

## 5. Comparison / pass-fail criteria for Y

Compare v7 regression export vs v6 export (§2) field-wise
(light python json diff, not CAS):

- **Must be identical:** `Y` (exact list, §2 bitstrings),
  `Y_per_representative`, `depth=4`, tree shape
  (rep/depth/path per node), pairing vectors per node,
  `cond2=true`, `excluded=[]`, sigma block (`sigmaMatrix`,
  `sigmaD0`, `rankSigma`, `s`), selmer-json sha256, N pair,
  representatives, constancy mod 4. RESULT line must read
  `cond2=1 depth=4 |Y|=4 stable=1 calib=1` with GRH tag as §2.
- **Must differ (expected):** driver sha/code_version,
  `doubling_verified=false`, HalfCert fields present with
  residual abs_prec ≥ T at every node, node loss columns (no
  `double` stage), runtime. A v7 export claiming
  `doubling_verified=true` is an automatic FAIL (spec §6.11).
- **Fail-closed:** any Y/tree/pairing mismatch, cert refusal at a
  v6-accepted node, EXIT≠0, or timeout ⇒ stop rollout, no N
  bump, no silent retry at larger N (that is gate 4 repricing,
  main/Jason decision). Log RESULT/EXIT verbatim either way.

## 6. Failure triage

First suspects per spec §7.3: transcription/sign bugs the double
used to catch — §2 residual-trust list, `k_s` factor `(-4)^da`
vs `(-1)^da`, `(s,u,v)→(-s,-u,-v)` symmetry, witness abs_prec
fabrication. Distinguish infra failure (gp path EXIT:127,
timeout EXIT:124 — check §4 preflight, do not extend caps
silently) from mathematical disagreement (Y mismatch with clean
EXIT:0 — the serious case; v6 rows stay quotable, v7 stays
unauthorised). Either way STATUS/README/OBLIGATIONS/agents.md
fold-in is the integration slot (spec §7.5), not this plan.

## 7. Friction footer

- Slowed: gate 2 as written (toy+calib, one curve) produces no
  Y, while the brief asks Y comparison on three curves — plan
  had to split pre-rungs (B) from prod-N Y regression (C/D) and
  demote t10 to extra, GRH-labelled regression so the plan does
  not over-authorise past STATUS.
- Guessed: v7 CLI flag-compatibility with v6 pricing-sheet
  commands (argparse surface matches at `stoll_halving_v7.py:3610+`,
  unexecuted here); caps copied from v6 START lines (900/900/1800)
  should be ample given v6 runtimes 47/68/121s and no double
  stage, but cert-check cost at prod N is unmeasured.
- Rule: a regression brief naming more curves than the governing
  gate must state which single run satisfies the gate and label
  the rest extra — otherwise "rerun t6/t8/t10" reads as three
  production authorisations STATUS never gave.
