# C13 verifier next steps — Q-verifier on-record + Selmer FAIL adjudication fold-in

Date: 2026-12-20 (H2 swarm50 3/10). Scope: this file only. No Lean,
no git, no CAS run by author; nothing committed/pushed/submitted.
Author did **not** run either verifier this turn — this is the exact
next-step sheet for main (light python, seconds; no CAS slot, no
serialized-Lean slot consumed).

## 0. State: both adjudications exist in prose, neither is on record

This is a recording/fold-in debt, not a mathematics debt. Do not
rerun halving, do not rerun Selmer export, do not touch either JSON.

| item | prose state | on-record state |
|---|---|---|
| Q-verifier on `stoll_q_c13_export.json` | PASS run in `drafts/c13_cond2_next.md` §1: `RESULT stoll_q_verifier t=13 s=2 rankSigma=2 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`, EXIT:0 | **No log**: no `drafts/stoll_q_c13*verify*`, no `RESULT stoll_q_verifier t=13` in any `drafts/*.log` (grep this turn, exit 1). `cond2_rows_landed_v8.md` C13 row + bridge gate 1 correctly say "not on record" |
| Selmer generic verifier on `c13_selmer_export.json` | FAIL adjudicated as **verifier bug**: `generic_selmer_verifier.py` docstring (swarm4 1/10) + `status_2217.md` deep section — `f_quad` loop `range(1,2t-1)` and divpoly `f_coeffs=[1]+[4]*(2t-2)` dropped top term `4y^(2t-1)` of `f=1+4·Σ_{i=1}^{2t-1} y^i`; with correct f all 12 divpoly + 3 quadpair pass norm-square + bounded Hensel; the 3 v=3 witnesses (idx 15, 17, 18) fail only under truncated f. No exporter fix owed | **No post-fix log**: `c13_verify_report.md` (6 errors/4 warnings, EXIT:1) is the only verdict file and is stale; bridge gate 2 + v8 row still say "FAIL unadjudicated / not certificate-grade" |

Frozen inputs (re-hashed this turn, match bridge header pins):

- `drafts/stoll_q_c13_export.json` sha256
  `c2b3d040cc1e818aa483c22c2e8073777bcfe346b996c5ccb5e5c86275ea1aa3`
  (159,174 B; cond2=1, depth1, |Y|=4, N=170/180, stable, mod8,
  calib=1, GRH=1, isoUsed=0 — `stoll_q_c13_20261219_n170.log`).
- `drafts/c13_selmer_export.json` sha256
  `b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e`
  (80,645 B; kerDim=2, ambientDim=45, rank 43, threshold 10,
  cond1=1, GRH=1).
- Current verifier bytes (bind these in the logs — both verifiers
  have changed since the prose runs, so the prose PASSes do not
  bind current code): `stoll_q_verifier.py` sha256
  `0f864e91596c1e99991647815ce8f467d81431b734a0db10f331dc8a031e97ee`;
  `generic_selmer_verifier.py` sha256
  `b2be8b34945c2be5312ca9836e18b490169a10e21d40bdc60050c592f4618a69`.

## 1. Exact runs for main (in order, light python only)

Preflight: re-hash the four files above; any mismatch vs §0 = stop,
the sheet no longer describes the bytes on disk.

```sh
cd ~/workspace/goormaghtigh-lean
# 1a. Q-verifier self-test (mutation coverage for bridge gate 1)
python3 drafts/stoll_q_verifier.py --self-test \
  > drafts/stoll_q_verifier_selftest_c13_20261220.log 2>&1; echo "EXIT:$?" >> drafts/stoll_q_verifier_selftest_c13_20261220.log
# 1b. Q-verifier on the frozen C13 pair
python3 drafts/stoll_q_verifier.py drafts/stoll_q_c13_export.json drafts/c13_selmer_export.json \
  > drafts/stoll_q_c13_verify_20261220.log 2>&1; echo "VERIFY_EXIT:$?" >> drafts/stoll_q_c13_verify_20261220.log
# 1c. Generic Selmer verifier, DEFAULT mode only (see §2 trap)
python3 drafts/generic_selmer_verifier.py drafts/c13_selmer_export.json \
  > drafts/c13_selmer_verify_20261220.log 2>&1; echo "VERIFY_EXIT:$?" >> drafts/c13_selmer_verify_20261220.log
```

Each log gets a header line appended/prepended by main with the
four sha256 pins from §0 + date, so the RESULT binds bytes, not
filenames (t11/t14 verify-log precedent).

Expected, if current code agrees with prose:

- 1a: self-test all PASS, `failures=0`, EXIT:0.
- 1b: exactly `RESULT stoll_q_verifier t=13 s=2 rankSigma=2
  cond2=1 claimed=1 excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0.
- 1c: PASS verdict, VERIFY_EXIT:0, notes carrying t=13 /
  ambientDim=45 / rank(M)=43 / kerDim=2 / threshold=10 and
  GRH-CONDITIONAL. Warnings are expected and must be captured
  verbatim, not pre-counted here: GRH class/units, omitted [269],
  exporter-asserted quadpair/divpoly square-in-extension
  certificates (norm-square + bounded Hensel recomputed only,
  `beta in Im delta_v` not independently rechecked), possibly
  fieldDisc cofactor. Warning count post-fix is **not** asserted
  by this sheet — quote the log, not the stale "4 warnings".

Optional mutation spot-check (bridge gate 1 says "PASS (+ mutation
tests)"; 1a may suffice — main's call): copy q-export to /tmp,
flip one Y element to col0, expect verifier FAIL/nonzero; copy
Selmer export to /tmp, truncate f-witness coeffs, expect FAIL.
Mutations only on /tmp copies; frozen exports never edited
(sha-pinned evidence, stale provenance wording included).

## 2. Decision tree

- **All three EXIT:0** → §3 fold-in. C13 upgrades to: cond2
  q_computed + Q-verifier ok=1 on record; Selmer kerDim=2
  verifier-passed as finite data. Nothing else upgrades (§4).
- **1b FAIL** → first suspect plumbing/version drift, not cond2:
  diff FAIL lines against `c13_q_verify.md` §4 mismatch list
  (all 8 were fixed in driver v4; a recurrence means verifier
  alias regression). Consistent-but-cond2=0 (`consistent=1,
  cond2=0`, col0/col1 in Y) would be a genuine inclusion
  finding — stop and report, never patch Y/export to pass.
- **1c FAIL with the same 3 v=3 divpoly errors** → f-truncation
  regression in current verifier bytes: check both sites
  (`f_quad` range, divpoly `f_coeffs`) still include `4y^(2t-1)`
  and top-term regression pins still in self-test; fix verifier,
  never exporter. **1c FAIL with new errors** → new finding,
  stop and report verbatim; do not widen tolerances.
- **Trap — do not gate on `--canonical`**: canonical mode makes
  omitted [269] an error by design. A canonical FAIL is the
  known [269] completeness debt (§4), not a Selmer FAIL
  recurrence. If run at all, label it canonical/[269] only.

## 3. Fold-in owed on success (same turn as the logs)

1. Bridge header gates 1–2 (`h2_stoll_cond2_bridge.lean`): gate 1
   C13 half discharged by 1a+1b log paths (C7 half still open —
   do not discharge gate 1 wholesale); gate 2 replaced by
   adjudication + 1c log path. Via generator only, never
   hand-edit; any bridge byte change re-owes main serialized
   check + axiom gate before quoting (Lean main-only rule).
   Whether C13 row then counts "certificate-grade" is main's
   explicit call in the fold — **not** automatic, and
   `curve_B` must not shrink on verifier logs alone.
2. `cond2_rows_landed` next version: C13 Q-verifier cell ❌→✅
   with log path; finite-Lean cell drops "FAIL unadjudicated",
   keeps GRH + [269] labels verbatim.
3. `status_2217.md` (one live sheet, update in place): promote
   the deep-section adjudication to the C13 row; kill any
   remaining "verifier not on record / FAIL unadjudicated"
   wording at point of quote.
4. Superseded pointers (one line each, next md pass):
   `c13_verify_report.md` → superseded by 1c log + adjudication;
   `branchB_cond2_summary.md` §3.6 → superseded by 1b log;
   `c13_q_verify.md` already superseded wholesale per
   `c13_cond2_next.md` — confirm pointer exists.

## 4. Ceilings that survive both PASSes (quote with every claim)

- **GRH=1 travels**: bnfcertify full+quotient EXIT:124 @3600s,
  certify mode/result 0/0; ambient completeness, fake/kerPsi,
  σ correctness stay GRH-conditional (B2a/B2b labels). Verifier
  PASS never upgrades GRH; δ-route is separate work.
- **[269] completeness open**: kernel-pass half discharged
  exactly (`prime269_audit.md`, σ/Y unaffected); completeness
  half needs PT-269 theory-field adoption or enlarged-S run
  (`c13_cond2_next.md` §3 routes A/B) — neither is a verifier
  rerun, and halving rerun cannot discharge it.
- **Exporter-asserted residue**: quadpair/divpoly
  square-in-extension certs are norm-square + bounded-Hensel
  checked only; Q-verifier does not check halving arithmetic
  beyond doubling flags, tree completeness, disk constancy
  (Cor 3.2 label), or Newton cert behind J(Q₂)[2]=0 (S1b).
  Stage-1 evidence only, not true-annihilator/Coleman assembly.
- Forbidden after fold-in, same as before: "C13/Branch B/H2
  closed", bare "kerDim=2 proved" without GRH, dropping [269]
  before Route A/B, quoting `c13_verify_report.md` FAIL as
  current state.

Quotable on success: "C13 cond2 q_computed=1 (N=170/180, depth1,
|Y|=4, stable, mod8, calib=1) with Q-verifier ok=1 on record and
Selmer kerDim=2 generic-verifier PASS on record (pre-fix FAIL
adjudicated as verifier f-truncation bug, no exporter fix) —
GRH-conditional, [269] completeness open, B2a/S1b/Cor 3.2 labels
stand, Stage-1 only, no curve closed."

## Friction footer

- Slowed by: three generations of C13 verifier state coexist and
  disagree at grep level — `c13_verify_report.md` FAIL (stale),
  adjudication buried in verifier docstring + status deep
  section, Q-verifier PASS in `c13_cond2_next.md` prose with no
  log — while bridge header and cond2 v8 (the surfaces people
  actually quote) still carry the oldest state. Both closing
  runs are seconds of light python but were mentally bundled
  behind CAS/Lean slots, so they sat unrecorded across swarms.
- Guessed: expected 1c warning set (listed as possibilities, not
  asserted — post-fix count is on no record); that 1a self-test
  satisfies bridge gate 1's "(+ mutation tests)" for C13 (left
  as main's call with /tmp mutation option); log filenames
  follow t11/t14 verify precedent but are main's to rename.
- Rule that would help: a verifier PASS is not landed until a
  log file with RESULT + EXIT + input/verifier sha256 pins
  exists in drafts/ — prose PASSes in md/docstrings count as
  "not on record" in every table (v8 already enforces this;
  extend it to adjudications: a FAIL is not adjudicated until
  the post-fix PASS log exists). Light verifier runs are never
  queued behind CAS/Lean slots.
