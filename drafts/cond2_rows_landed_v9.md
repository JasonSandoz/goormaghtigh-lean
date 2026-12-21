# cond2 rows landed v9 — bridge68: t10/t11 finite-Lean rows LANDED; finite-Lean queue EMPTY (swarm51 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed_v8.md` (swarm49). Material delta vs v8:
**t10 and t11 finite-Lean rows landed** (§2) — bridge grows
eight → **ten curves / 68 theorems** ("bridge68":
C7/C13/t6/t8/t5/C19/t12/t14/t10/t11); the CAS-complete
finite-Lean owed queue (v8: t10, t11) is now **empty**. Every
curve with a landed CAS cond2 row now has a finite-Lean row.
Remaining cond2 absences are CAS-side only: **t9, t15** (no CAS
row), plus C13's certificate-grade caveats. All other cells
carried from v8 tracing (t12/t14 finite-Lean landed, t11 prod
CAS landed, t5/C19 finite-Lean landed, t15 diag EXIT:4 NOT
landed, t9 absence, C13 finite row not certificate-grade —
see v8 §§1–4, not re-derived here). "Landed" (CAS) = a
`cond2=1` RESULT line at that stage; "landed" (finite-Lean) =
theorems in `drafts/h2_stoll_cond2_bridge.lean` + main's
serialized check + axiom gate EXIT:0 on that sha (§2: sha
`dd0514a3…cb4dd`, ten curves, 68 theorems). Neither closes
any curve: S1a/S1b/S1c identification, Coleman shape/vanishes /
true-Ann assembly, GRH removal (where applicable), and bridge
wiring (`curve_B` unchanged) remain per curve.

## 1. Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | finite-Lean row | GRH / labels |
|---|---|---|---|---|---|---|
| t5 (zone3) | 2 | ✅ v8: diag v6 N=1400/1410, cond2=1, depth4, EXIT:0 | ✅ v8: prod v6 N=900/910, cond2=1, EXIT:0 | ✅ ok=1 (v8) | ✅ v8: `cond2_t5` etc., localDim=11, check+axioms EXIT:0 (re-checked on §2 sha) | **GRH-free via Selmer certify 2/1**; depUsed=isoUsed=0; zone3/closed_small_t slice only, second kernel vector UNIDENTIFIED (never d3) |
| t6 | 3 | ✅ v8: diag v6 N=600/610, cond2=1, EXIT:0 | ✅ v8: prod v7 retry N=610/620, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v8) | ✅ earlier: `cond2_t6` etc. in bridge (re-checked §2) | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=1 — quote depUsed with every t6 claim) |
| t7 (=C7, Branch B) | 1 | n/a — cond2 vacuous | n/a (vacuity is the gate) | n/a for gate; validation-only q-run (v8) | ✅ earlier: `cond2_c7_im_eq_pi2Gamma` etc. (re-checked §2) | **Unconditional** (`GRH=0`, bnfcertify=1) |
| t8 | 3 | ✅ v8: diag v6 N=1400/1410, cond2=1, EXIT:0 | ✅ v8: prod v7 N=1280/1290, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v8) | ✅ earlier: `cond2_t8` etc. in bridge (re-checked §2) | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=0) |
| t9 | 4 | ❌ none (v8) | ❌ none | ❌ none | ❌ none (not in bridge) | GRH-conditional; cond1=0 route separate |
| t10 | 2 | ✅ v8: diag v6 N=2000/2010, cond2=1, EXIT:0 | ✅ v8: prod v7 N=1340/1350, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v8); gate 8 cites `stoll_q_t10_verify.log` | ✅ **NEW §2**: `cond2_t10` + excluded (2) + shape/cond1/ker/σ(D0)/enum+Nodup, localDim=21, check+axioms+mutations on sha `dd0514a3…cb4dd` | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); prod at N=1340/1350 under diag-to-prod benign loss-shift precedent (gate 8); Stage-1, not true-Ann |
| t11 | 4 | ✅ v8: diag v7 N=4200/4210, cond2=1, depth4, EXIT:0 | ✅ v8: prod v7 N=4030/4040, cond2=1, depth4, \|Y\|=4, stable, mod4, calib=1, EXIT:0, Lmax=3957 benign-tolerance | ✅ ok=1 prod export (v8); gate 9 cites `stoll_q_t11_prod_v7_verify_20261220.log` | ✅ **NEW §2**: `cond2_t11` + excluded (14) + shape/cond1/ker/σ(D0)/enum+Nodup, localDim=23, check+axioms+mutations on sha `dd0514a3…cb4dd` | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0; certify EXIT:124 @900s on record); benign tolerance Lmax=3957 (gate 9); Stage-1/halving, not true-Ann |
| t12 | 7 | ✅ v8: diag v7 retry3 N=5700/5710, cond2=1, EXIT:0 | ✅ v8: prod v7 N=1970/1980, cond2=1, EXIT:0, ALLOWED amended gate | ✅ ok=1 diag + prod (v8) | ✅ v8: `cond2_t12` + excluded (126) + shape/cond1/ker/σ(D0)/enum, localDim=25 (re-checked §2) | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); amended gate, benign sqrt-Newton sawtooth, exact-loss gate NOT met as written; Stage-1, not true-Ann |
| t14 | 6 | ✅ v8: diag v7 retry1 N=2800/2810, cond2=1, EXIT:0 | ✅ v8: prod v7 retry1 N=2510/2520, cond2=1, EXIT:0, benign-tolerance | ✅ ok=1 diag-retry1 + prod (v8) | ✅ v8: `cond2_t14` + excluded (62) + shape/cond1/ker/σ(D0)/enum+Nodup, localDim=29 (re-checked §2) | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); benign tolerance; Stage-1-not-trueAnn; H2 open |
| t15 | 5 | ❌ **NOT LANDED, EXIT:4** retry1 precision exhaustion (v8) | ❌ none | ❌ none | ❌ none | **GRH-conditional**; EXIT:4 ≠ cond2=0, ≠ PASS |
| C13 (t=13, Branch B) | 2 | — (straight to prod-N) | ✅ v8: `stoll_q_c13_20261219_n170.log` cond2=1, depth1, N=170/180, EXIT:0 | ❌ not on record (v8; §3 note) | ✅ earlier but **not certificate-grade**: `cond2_c13` etc. transcribed (re-checked §2); Selmer verifier FAIL unadjudicated (bridge gate 2), must not shrink `curve_B` | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ v8: diag v6 N=500/510, cond2=1, depth1, mod8, EXIT:0 | ✅ v8: prod v6 N=200/210, cond2=1, depth1, mod8, EXIT:0 | ✅ ok=1 (v8) | ✅ v8: `cond2_c19` + excluded (62), localDim=39 (re-checked §2) | **GRH-conditional** (`GRH=1`, **isoUsed=1, kerDimUpper=7** — never bare "kerDim=6"); disk 4 mod 8, reps [4,12,20,28] |

All paths under `drafts/`.

## 2. t10/t11 finite-Lean landing — bridge68 (new in v9)

Traced this turn from bridge header/theorems + check/axiom/
mutation logs (no Lean run by author):

- Bridge: `h2_stoll_cond2_bridge.lean`, 1447 lines, **68
  theorems** (author grep `^theorem ` = 68 this turn; matches
  the pre-registered target in `bridge_t10t11_queue_exact.md`
  "68 theorems, warnings=12"), sha256
  `dd0514a37d3a5d298cbc262c327f9880454ee4c270c5ac0c1cfda8675c5cb4dd`
  (author re-hashed this turn, matches check + axiom logs);
  generator `gen_cond2_bridge.py` sha256 `49026830…db85`.
  Header now "curves C7, C13, t6, t8, t5, C19, t12, t14, t10,
  t11", generated-file warning, Prelude-only / `decide
  +kernel`, no `sorry`/`admit` (grep count 0), `curve_B`
  unchanged, "Nothing here closes C7, C13, t6, t8, t5, C19,
  t12, t14, t10, t11." Pending gates now 1–9 (new gates 8/9 =
  t10/t11, below); header S1b/GRH line names
  C13/C19/t12/t14/t10/t11.
- Frozen inputs pinned in header — t10: q export
  `stoll_q_t10_export.json` sha256 `e432f263…a2e2`, Selmer
  `t10_selmer_fast_v3.json` `339fa5af…daf`, N_pair [1340,1350],
  `q_computed`, GRH=true, branch A, disk 0 mod 4, depth4,
  |Y|=4, constancy mod4, s=kerDim=2, d0Coords [1,1],
  code_hash `82e9b5ec…7bd`, depUsed=isoUsed=0, certify 0/0.
  t11: q export `stoll_q_t11_export.json` `e0eef35b…4bde`,
  Selmer `t11_selmer_fast_v3.json` `dc21cc7a…bc28`, N_pair
  [4030,4040], GRH=true, branch A, disk 0 mod 4, depth4,
  |Y|=4, constancy mod4, s=kerDim=4, d0Coords [1,0,1,0],
  code_hash `5aacec3d…a7f9`, depUsed=isoUsed=0, certify 0/0.
  Generator warnings (both): imSigmaBasis is RREF basis, not
  σ columns; span equality rank=s verified, bridge enumerates
  im(σ) from sigmaMatrix columns (12 warnings total, as
  pre-registered). Gate 8 (t10): Q-verifier PASS on record
  (`stoll_q_t10_verify.log`, ok=1 — author re-read: RESULT
  t=10 s=2 rankSigma=2 cond2=1 claimed=1 excluded=0
  consistent=1 ok=1), generator does not assert it; GRH/certify
  owed; Stage-1 not true-annihilator; prod claimed at
  N=1340/1350 under diag-to-prod benign loss-shift precedent
  (`t12_loss_shift_reconcile.md`); S1a/S1b/S1c + Coleman
  labelled. Gate 9 (t11): Q-verifier PASS on record
  (`stoll_q_t11_prod_v7_verify_20261220.log`, ok=1, VERIFY_EXIT:0
  — author re-read), generator does not assert it; GRH/certify
  owed; quotable under benign tolerance (Lmax=3957); Stage-1
  not true-annihilator; S1a/S1b/S1c + Coleman labelled.
- Theorems (7 per curve): `shape_t10`/`shape_t11`,
  `cond1_t10`/`cond1_t11` (kernel coeffs = {0, d0Coords}:
  t10 `[true,true]`, t11 `[true,false,true,false]`),
  `ker_sigma_t10_trivial`/`ker_sigma_t11_trivial`,
  `sigmaD0_t10_eq`/`sigmaD0_t11_eq`, `cond2_t10`/`cond2_t11`
  (∀ y∈qSet, y∈im σ → y=0 ∨ y=σ(D0); qSet10 localDim21,
  qSet11 localDim23, |Y|=4 each), `cond2_t10_excluded`
  (**2** excluded im-σ elements) / `cond2_t11_excluded`
  (**14**), `im_sigma_t10_enumeration` (length=4 ∧ Nodup) /
  `im_sigma_t11_enumeration` (length=16 ∧ Nodup). **Both new
  enumerations carry the Nodup conjunct** — unlike t12
  (length=128 only, v8 §2; that asymmetry stands, do not
  retro-claim t12 distinctness). testLabels pinned: t10 21
  labels (a20/a21 absent, ends ambient_a22), t11 23 labels
  (a20/a21 absent, ends one_plus_pi2_pow_3).
- Serialized check: `check_20261220_cond2_bridge_t10t11.log`,
  2026-12-20T14:57:16Z, Lean 4.34.1, sha `dd0514a3…cb4dd`,
  **EXIT:0**, elapsed 35s; mutations pre-registered in the log
  header (t10 sigmaCols10 col1 flip, d0Coords=[1,1], expect
  `sigmaD0_t10_eq` fail; t11 qSet11 append sigmaCols11 col1,
  expect `cond2_t11` fail). Axiom gate:
  `check_20261220_cond2_t10t11_axioms.log`, same sha,
  **EXIT:0**, elapsed 29s; all ten curves listed —
  shape/cond1/ker/σ(D0)/enumeration depend on no axioms;
  `cond2_*`/`cond2_*_excluded` (incl. t10/t11) depend on
  `[propext]` only (`cond2_c7_im_eq_pi2Gamma` no axioms). No
  sorryAx. Mutations:
  `check_20261220_cond2_t10t11_mutations.log` — both
  pre-registered mutations **failed as expected**
  (MUT_EXIT 1 each: t10 flip breaks `sigmaD0_t10_eq` decide at
  /tmp/mut68.lean:1171; t11 append breaks decide at :997 and
  :1375), i.e. the finite checks are non-vacuous on the
  mutated data. This re-checks the prior eight curves on the
  new sha, so v8 finite-Lean cells remain quotable at
  `dd0514a3…cb4dd` (superseding v8 sha `c4ce0180…bf65` for
  quoting).

Quotable wording: "t10/t11 cond2 finite-Lean rows landed in
`h2_stoll_cond2_bridge.lean` (bridge68: sha `dd0514a3…cb4dd`,
ten curves, 68 theorems; `cond2_t10` localDim21 s=2
excluded2, `cond2_t11` localDim23 s=4 excluded14,
shape/cond1/ker/σ(D0)/enum+Nodup each; main serialized check
EXIT:0 35s + axiom gate EXIT:0 29s, propext-only on
cond2/excluded, both pre-registered mutations MUT_EXIT 1 as
expected) — both **GRH-conditional**, isoUsed=depUsed=0,
certify 0/0, t10 benign loss-shift / t11 benign-tolerance
(Lmax=3957) Stage-1 only; S1a/S1b/S1c + Coleman true-Ann
assembly, GRH removal still owed, no curve closed, `curve_B`
unchanged. Finite-Lean queue for CAS-landed curves is now
empty; cond2 absences remaining are t9/t15 (CAS-side) and
C13 certificate-grade." Never bare "t10/t11 cond2
proved/closed", never drop GRH or the benign gate names,
never claim t12 enumeration Nodup by analogy.

## 3. Reading notes / traps

- **Finite-Lean landed ≠ curve closed** for every ✅ row:
  finite intersection check only; S1a/S1b/S1c, Coleman true-Ann,
  GRH removal (t9–t12, t14, t15, C13, C19), bridge wiring
  remain. Unconditional finite rows = t5 (certify), t6, t8, C7
  only; t10/t11 join C13/C19/t12/t14 as GRH-conditional finite
  rows (6 of the 10).
- Finite-Lean scoreboard now: landed C7, C13 (not
  certificate-grade), t5, t6, t8, C19, t12, t14, t10, t11
  (**10, queue empty**); no CAS row yet t9, t15. Any future
  finite-Lean batch is gated on a new CAS row (t9/t15) or on
  C13 adjudication, not on generator extension.
- C13 Q-verifier cell stays ❌: the newest C13-adjacent log,
  `stoll_q_verifier_selftest_c13_20261220.log` (2026-12-20T15:00:08Z,
  self_test=PASS failures=0 EXIT:0, pins C13 export
  `c2b3d040…aa3` / Selmer `b7140d91…967` — matching bridge
  header pins), is a verifier **self-test**, not a verifier
  PASS on the C13 export. Do not upgrade the cell on it;
  gate 1 (no independent PASS on C7/C13 exports) and gate 2
  (Selmer FAIL unadjudicated) stand as written in the header.
- v8 traps unchanged: t7=C7, C13=t13, C19=t19; t5 zone3 slice
  only, second kernel vector unidentified; C19 kerDimUpper=7
  with isoUsed=1; C13 finite row not certificate-grade;
  amended/benign loss gates at t10/t11/t12/t14; EXIT:4/124 are
  not cond2 failures; t15 loss busts its t14-scaled anchor;
  t12 enumeration length-only (no Nodup), t10/t11/t14/C19
  length∧Nodup.

## 4. Owed, in order (delta vs v8 §4)

1. ~~Finite-Lean rows for t10, t11~~ **DONE §2 (bridge68)** —
   finite-Lean queue empty. Next finite-Lean work only after
   a t9/t15 CAS row lands.
2. C13 Q-verifier run on the export (light; self-test PASS
   §3 is not it) + Selmer-FAIL adjudication before its finite
   row is certificate-grade — now the only certificate-grade
   gap among landed finite rows.
3. t15 diag rerun at higher N (unchanged).
4. t9 cond2 via cond1=0 route (unchanged).
5. S1a/S1b/S1c + Coleman true-Ann assembly, GRH removal
   (t9–t12, t14, t15, C13, C19), bridge wiring — unchanged;
   t10/t11 finite landing removes none of these. With the
   finite layer complete for all CAS-landed curves, this
   assembly/GRH block is now the whole cond2 critical path
   besides t9/t15 CAS.

## Friction footer

- Slowed by: little — check/axiom/mutation logs are short and
  sha-pinned, bridge header carries frozen inputs/gates 8–9,
  and `bridge_t10t11_queue_exact.md` pre-registered the
  68-theorem/warnings=12 target and both mutations, so landing
  verification was a diff against the registration. One trap:
  the fresh C13 self-test log (15:00Z, PASS) sits next to the
  bridge68 logs and invites upgrading C13's Q-verifier cell;
  it is a self-test, not an export PASS (§3). Second trap:
  t10/t11 enumerations both have Nodup, which invites
  retro-flattening t12's length-only enumeration.
- Guessed: nothing — t10/t11 cells trace to header pins,
  theorem statements, and the three EXIT:0/MUT_EXIT logs
  quoted in §2; all other cells explicitly carried from v8.
- Rule that would help: row-sheet briefs name (a) the
  enumeration-shape check per curve (length vs length∧Nodup,
  incl. not retro-claiming earlier curves) and (b) a
  "newest-log sweep" distinguishing self-test logs from
  export-PASS logs before any verifier cell changes.
