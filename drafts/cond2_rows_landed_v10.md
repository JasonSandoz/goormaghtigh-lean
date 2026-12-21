# cond2 rows landed v10 — C13 verifier PASS + bridge gate fold f2709ae3; C7 half OPEN (swarm54 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed_v9.md` (swarm51). Material delta vs v9:
**C13 Q-verifier PASS is now on record** (correcting v9's
stale ❌ cell, which saw only the self-test log) and the
**bridge header gates were folded in via the generator only**
— bridge still ten curves / **68 theorems**, new sha
`f2709ae30b1bf2d0b51f55b6b2daf8a247d45568c010d60fdea8e9428e7284f4`
(header-only diff vs v9 sha `dd0514a3…cb4dd`, theorem bodies
byte-identical, mutations not re-owed). Gate 1: **C13 half
DISCHARGED, C7 half OPEN**. Gate 2: C13 Selmer verifier
adjudicated (default-mode PASS), ceilings survive. All other
cells carried from v9 tracing (t10/t11 finite-Lean landed,
finite-Lean queue empty, t9/t15 CAS absences, etc. — see v9
§§1–4, not re-derived here). "Landed" definitions as v9.
Neither verifier PASS nor gate fold closes any curve:
S1a/S1b/S1c, Coleman true-Ann assembly, GRH removal (where
applicable), and bridge wiring (`curve_B` unchanged) remain
per curve; C13 must not shrink `curve_B` on logs alone.

## 1. Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | finite-Lean row | GRH / labels |
|---|---|---|---|---|---|---|
| t5 (zone3) | 2 | ✅ v8: diag v6 N=1400/1410, cond2=1, depth4, EXIT:0 | ✅ v8: prod v6 N=900/910, cond2=1, EXIT:0 | ✅ ok=1 (v8) | ✅ v8: `cond2_t5` etc., localDim=11, check+axioms EXIT:0 (re-checked on §2 sha) | **GRH-free via Selmer certify 2/1**; depUsed=isoUsed=0; zone3/closed_small_t slice only, second kernel vector UNIDENTIFIED (never d3) |
| t6 | 3 | ✅ v8: diag v6 N=600/610, cond2=1, EXIT:0 | ✅ v8: prod v7 retry N=610/620, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v8) | ✅ earlier: `cond2_t6` etc. in bridge (re-checked §2) | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=1 — quote depUsed with every t6 claim) |
| t7 (=C7, Branch B) | 1 | n/a — cond2 vacuous | n/a (vacuity is the gate) | ❌ **gate 1 C7 half OPEN**: no independent PASS (+mutations) on record; validation-only q-run, acceptance exporter-asserted (§2) | ✅ earlier: `cond2_c7_im_eq_pi2Gamma` etc. (re-checked §2) | **Unconditional** (`GRH=0`, bnfcertify=1) |
| t8 | 3 | ✅ v8: diag v6 N=1400/1410, cond2=1, EXIT:0 | ✅ v8: prod v7 N=1280/1290, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v8) | ✅ earlier: `cond2_t8` etc. in bridge (re-checked §2) | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=0) |
| t9 | 4 | ❌ none (v8) | ❌ none | ❌ none | ❌ none (not in bridge) | GRH-conditional; cond1=0 route separate |
| t10 | 2 | ✅ v8: diag v6 N=2000/2010, cond2=1, EXIT:0 | ✅ v8: prod v7 N=1340/1350, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v8); gate 8 cites `stoll_q_t10_verify.log` | ✅ v9 §2: `cond2_t10` + excluded (2) + shape/cond1/ker/σ(D0)/enum+Nodup, localDim=21, check+axioms+mutations on v9 sha, re-checked §2 sha | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); prod at N=1340/1350 under diag-to-prod benign loss-shift precedent (gate 8); Stage-1, not true-Ann |
| t11 | 4 | ✅ v8: diag v7 N=4200/4210, cond2=1, depth4, EXIT:0 | ✅ v8: prod v7 N=4030/4040, cond2=1, depth4, \|Y\|=4, stable, mod4, calib=1, EXIT:0, Lmax=3957 benign-tolerance | ✅ ok=1 prod export (v8); gate 9 cites `stoll_q_t11_prod_v7_verify_20261220.log` | ✅ v9 §2: `cond2_t11` + excluded (14) + shape/cond1/ker/σ(D0)/enum+Nodup, localDim=23, check+axioms+mutations on v9 sha, re-checked §2 sha | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0; certify EXIT:124 @900s on record); benign tolerance Lmax=3957 (gate 9); Stage-1/halving, not true-Ann |
| t12 | 7 | ✅ v8: diag v7 retry3 N=5700/5710, cond2=1, EXIT:0 | ✅ v8: prod v7 N=1970/1980, cond2=1, EXIT:0, ALLOWED amended gate | ✅ ok=1 diag + prod (v8) | ✅ v8: `cond2_t12` + excluded (126) + shape/cond1/ker/σ(D0)/enum, localDim=25 (re-checked §2) | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); amended gate, benign sqrt-Newton sawtooth, exact-loss gate NOT met as written; Stage-1, not true-Ann |
| t14 | 6 | ✅ v8: diag v7 retry1 N=2800/2810, cond2=1, EXIT:0 | ✅ v8: prod v7 retry1 N=2510/2520, cond2=1, EXIT:0, benign-tolerance | ✅ ok=1 diag-retry1 + prod (v8) | ✅ v8: `cond2_t14` + excluded (62) + shape/cond1/ker/σ(D0)/enum+Nodup, localDim=29 (re-checked §2) | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); benign tolerance; Stage-1-not-trueAnn; H2 open |
| t15 | 5 | ❌ **NOT LANDED, EXIT:4** retry1 precision exhaustion (v8) | ❌ none | ❌ none | ❌ none | **GRH-conditional**; EXIT:4 ≠ cond2=0, ≠ PASS |
| C13 (t=13, Branch B) | 2 | — (straight to prod-N) | ✅ v8: `stoll_q_c13_20261219_n170.log` cond2=1, depth1, N=170/180, EXIT:0 | ✅ **NEW §2**: ok=1 `stoll_q_c13_verify_20261220.log` + self-test PASS; Selmer default PASS 0 err/4 warn | ✅ earlier, re-checked on §2 sha; gate 2 adjudicated but ceilings survive, must not shrink `curve_B` on logs alone | **GRH-conditional** (`GRH=1`, isoUsed=0), **[269] completeness debt** (no `--canonical` gating), exporter-asserted quadpair/divpoly certs, Stage-1 not true-Ann |
| C19 (t=19, Branch B) | 6 | ✅ v8: diag v6 N=500/510, cond2=1, depth1, mod8, EXIT:0 | ✅ v8: prod v6 N=200/210, cond2=1, depth1, mod8, EXIT:0 | ✅ ok=1 (v8) | ✅ v8: `cond2_c19` + excluded (62), localDim=39 (re-checked §2) | **GRH-conditional** (`GRH=1`, **isoUsed=1, kerDimUpper=7** — never bare "kerDim=6"); disk 4 mod 8, reps [4,12,20,28] |

All paths under `drafts/`.

## 2. C13 verifier PASS + bridge gate fold (new in v10)

Traced this turn from logs + bridge header (no Lean/CAS run
by author):

- Q-verifier: `stoll_q_c13_verify_20261220.log` —
  `RESULT stoll_q_verifier t=13 s=2 rankSigma=2 cond2=1
  claimed=1 excluded=0 consistent=1 ok=1`, VERIFY_EXIT:0.
  Self-test: `stoll_q_verifier_selftest_c13_20261220.log`,
  self_test=PASS failures=0, EXIT:0. (v9 §3 correctly warned
  the self-test alone was not an export PASS; the export PASS
  has since landed — v9's ❌ cell is superseded, not an error
  in v9 at its writing.)
- Generic Selmer verifier, default mode:
  `c13_selmer_verify_20261220.log` — PASS (0 errors,
  4 warnings), VERIFY_EXIT:0. Warnings/ceilings: GRH
  class/units, omitted model-bad prime [269], exporter-asserted
  quadpair/divpoly certs. Do NOT gate on `--canonical`;
  canonical FAIL is the known [269] debt.
- Bridge fold via generator only: generator
  `gen_cond2_bridge.py` sha256 `0730899e…27b0`; bridge
  `h2_stoll_cond2_bridge.lean` sha256
  `f2709ae30b1bf2d0b51f55b6b2daf8a247d45568c010d60fdea8e9428e7284f4`,
  **68 theorems** (author grep `^theorem ` = 68), ten curves
  C7/C13/t6/t8/t5/C19/t12/t14/t10/t11, --check PASS,
  header-only diff vs bridge68 `dd0514a3…cb4dd` (bodies
  byte-identical; mutations explicitly not re-owed — quote
  per-mutation binding labels from v9, never bare).
  Serialized Lean: `check_20261220_cond2_bridge_c13gate.log`
  EXIT:0, 34s. Axioms:
  `check_20261220_cond2_c13gate_axioms.log` EXIT:0, 34s,
  `AXIOMS total=68 none=50 propext=18 other=0` (no
  sorryAx/ofReduceBool/Classical.choice/Quot.sound).
- Header gates now: gate 1 C13 half DISCHARGED (logs above;
  generator does not assert it), **C7 half OPEN** — no
  independent `stoll_q_verifier.py` PASS (+ mutation tests)
  on the C7 export on record, its `acceptance.overall=true`
  exporter-asserted; exact discharge protocol
  `drafts/c7_verifier_next.md` (validation-only vacuity route,
  s=1 Y-flip mutation non-binding — must not count toward
  coverage). Gate 2 adjudicated as above. Gates 3–9 carried
  (t6/t8, t5, C19, t12, t14, t10, t11) with their ceilings.

Quotable wording: "C13 cond2 Q-verifier PASS on record
(ok=1, VERIFY_EXIT:0) + Selmer default PASS 0 errors/
4 warnings, folded into bridge header gates via generator
only (bridge sha `f2709ae3…84f4`, 68 theorems, header-only
diff, Lean EXIT:0 + axioms 50 none/18 propext/0 other;
gate 1 C13 discharged, **C7 half open**) — C13 remains
**GRH-conditional**, [269] completeness debt, exporter-
asserted certs, Stage-1 not true-annihilator, must not shrink
`curve_B` on logs alone; S1a/S1b/S1c + Coleman + GRH removal
still owed, no curve closed." Never bare "C13 certificate-
grade/closed", never "gate 1 discharged" without the C7 half.

## 3. Reading notes / traps

- v9 traps unchanged except C13 verifier cells: finite-Lean
  landed ≠ curve closed; finite-Lean scoreboard 10 curves,
  queue empty; t9/t15 no CAS row; t5 zone3 slice only, second
  kernel vector UNIDENTIFIED; C19 kerDimUpper=7 isoUsed=1;
  amended/benign gates t10/t11/t12/t14; t12 enumeration
  length-only (no Nodup); EXIT:4/124 not cond2 failures.
- New trap: "gate fold landed" ≠ new mathematics — header
  text only; and C13 PASS ≠ certificate-grade while [269]/
  GRH/exporter-asserted ceilings stand. Conversely C7's open
  half is a recording debt on a vacuity-route curve, not a
  cond2 failure.

## 4. Owed, in order (delta vs v9 §4)

1. ~~C13 Q-verifier + Selmer adjudication~~ **DONE §2**
   (ceilings survive; [269] justification still owed before
   any `curve_B` shrink).
2. C7 verifier PASS + mutations per `c7_verifier_next.md`,
   then generator gate fold + serialized Lean/axiom re-owe.
3. t15 diag rerun / Jason fork decision (unchanged).
4. t9 cond2 via cond1=0 route (unchanged).
5. S1a/S1b/S1c + Coleman true-Ann, GRH removal
   (δ_class ≤ honest slack; δ_unit=0 already), bridge wiring
   — unchanged, now the whole cond2 critical path besides
   t9/t15 CAS and the C7 recording debt.

## Friction footer

- Trouble: v9's C13 ❌ cell was correct when written but
  stale within the hour (self-test log landed before export
  PASS; swarm51 agent saw only the former), and a header-only
  bridge sha change invites re-quoting all ten rows as new.
- Rule: verifier cells cite the export-PASS RESULT line, not
  the newest adjacent log; row-sheet deltas name exactly which
  cells changed and carry the rest by reference, with the
  surviving ceilings in the same sentence as any PASS.
- Expected effect: no stale ❌/✅ cells, no bare gate-discharged
  quotes (C7 half always named), no certificate-grade upgrade
  for C13 while [269]/GRH ceilings stand.
