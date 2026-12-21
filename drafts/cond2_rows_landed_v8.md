# cond2 rows landed v8 — t12/t14 finite-Lean rows LANDED; all else as v7 (swarm49 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed_v7.md` (swarm48). Material delta vs v7:
**t12 and t14 finite-Lean rows landed** (§2) — bridge grows
six → eight curves (C7/C13/t6/t8/t5/C19/t12/t14); finite-Lean
owed queue shrinks to **t10, t11** only. All other cells carried
from v7 tracing (t11 prod CAS landed, t5/C19 finite-Lean landed,
t15 diag EXIT:4 NOT landed, t9/C13-verifier absences, C13 finite
row not certificate-grade — see v7 §§1–4, not re-derived here).
"Landed" (CAS) = a `cond2=1` RESULT line at that stage; "landed"
(finite-Lean) = theorems in `drafts/h2_stoll_cond2_bridge.lean`
+ main's serialized check + axiom gate EXIT:0 on that sha (§2:
sha `c4ce0180…bf65`, eight curves). Neither closes any curve:
S1a/S1b/S1c identification, Coleman shape/vanishes / true-Ann
assembly, GRH removal (where applicable), and bridge wiring
(`curve_B` unchanged) remain per curve.

## 1. Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | finite-Lean row | GRH / labels |
|---|---|---|---|---|---|---|
| t5 (zone3) | 2 | ✅ v7: diag v6 N=1400/1410, cond2=1, depth4, EXIT:0 | ✅ v7: prod v6 N=900/910, cond2=1, EXIT:0 | ✅ ok=1 (v7) | ✅ v7: `cond2_t5` etc., localDim=11, check+axioms EXIT:0 (re-checked on §2 sha) | **GRH-free via Selmer certify 2/1**; depUsed=isoUsed=0; zone3/closed_small_t slice only, second kernel vector UNIDENTIFIED (never d3) |
| t6 | 3 | ✅ v7: diag v6 N=600/610, cond2=1, EXIT:0 | ✅ v7: prod v7 retry N=610/620, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v7) | ✅ earlier: `cond2_t6` etc. in bridge (re-checked §2) | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=1 — quote depUsed with every t6 claim) |
| t7 (=C7, Branch B) | 1 | n/a — cond2 vacuous | n/a (vacuity is the gate) | n/a for gate; validation-only q-run (v7) | ✅ earlier: `cond2_c7_im_eq_pi2Gamma` etc. (re-checked §2) | **Unconditional** (`GRH=0`, bnfcertify=1) |
| t8 | 3 | ✅ v7: diag v6 N=1400/1410, cond2=1, EXIT:0 | ✅ v7: prod v7 N=1280/1290, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v7) | ✅ earlier: `cond2_t8` etc. in bridge (re-checked §2) | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=0) |
| t9 | 4 | ❌ none (v7) | ❌ none | ❌ none | ❌ none (not in bridge) | GRH-conditional; cond1=0 route separate |
| t10 | 2 | ✅ v7: diag v6 N=2000/2010, cond2=1, EXIT:0 | ✅ v7: prod v7 N=1340/1350, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v7) | ❌ none yet (CAS landed, finite-Lean owed; grep `cond2_t10`=0 this turn) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t11 | 4 | ✅ v7: diag v7 N=4200/4210, cond2=1, depth4, EXIT:0 | ✅ v7: prod v7 N=4030/4040, cond2=1, depth4, \|Y\|=4, stable, mod4, calib=1, EXIT:0, Lmax=3957 benign-tolerance | ✅ ok=1 prod export (v7) | ❌ none yet (CAS landed, finite-Lean owed; grep `cond2_t11`=0 this turn) | **GRH-conditional** (`GRH=1`, isoUsed=0, certify EXIT:124 @900s on record); Stage-1/halving, not true-Ann |
| t12 | 7 | ✅ v7: diag v7 retry3 N=5700/5710, cond2=1, EXIT:0 | ✅ v7: prod v7 N=1970/1980, cond2=1, EXIT:0, ALLOWED amended gate | ✅ ok=1 diag + prod (v7) | ✅ **NEW §2**: `cond2_t12` + excluded (126) + shape/cond1/ker/σ(D0)/enum, localDim=25, check+axioms EXIT:0 on sha `c4ce0180…bf65` | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); amended gate, benign sqrt-Newton sawtooth, exact-loss gate NOT met as written; Stage-1, not true-Ann |
| t14 | 6 | ✅ v7: diag v7 retry1 N=2800/2810, cond2=1, EXIT:0 | ✅ v7: prod v7 retry1 N=2510/2520, cond2=1, EXIT:0, benign-tolerance | ✅ ok=1 diag-retry1 + prod (v7) | ✅ **NEW §2**: `cond2_t14` + excluded (62) + shape/cond1/ker/σ(D0)/enum+Nodup, localDim=29, check+axioms EXIT:0 on sha `c4ce0180…bf65` | **GRH-conditional** (`GRH=true`, isoUsed=depUsed=0, certify 0/0); benign tolerance; Stage-1-not-trueAnn; H2 open |
| t15 | 5 | ❌ **NOT LANDED, EXIT:4** retry1 precision exhaustion (v7) | ❌ none | ❌ none | ❌ none | **GRH-conditional**; EXIT:4 ≠ cond2=0, ≠ PASS |
| C13 (t=13, Branch B) | 2 | — (straight to prod-N) | ✅ v7: `stoll_q_c13_20261219_n170.log` cond2=1, depth1, N=170/180, EXIT:0 | ❌ not on record (v7) | ✅ earlier but **not certificate-grade**: `cond2_c13` etc. transcribed (re-checked §2); Selmer verifier FAIL unadjudicated (bridge gate 2), must not shrink `curve_B` | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ v7: diag v6 N=500/510, cond2=1, depth1, mod8, EXIT:0 | ✅ v7: prod v6 N=200/210, cond2=1, depth1, mod8, EXIT:0 | ✅ ok=1 (v7) | ✅ v7: `cond2_c19` + excluded (62), localDim=39, check+axioms EXIT:0 (re-checked §2) | **GRH-conditional** (`GRH=1`, **isoUsed=1, kerDimUpper=7** — never bare "kerDim=6"); disk 4 mod 8, reps [4,12,20,28] |

All paths under `drafts/`.

## 2. t12/t14 finite-Lean landing (new in v8)

Traced this turn from bridge header/theorems + check/axiom logs
(no Lean run by author):

- Bridge: `h2_stoll_cond2_bridge.lean`, 1185 lines, sha256
  `c4ce01802c420cbf211972fef6c6e9719fb941d81bb0aec6246b1b4232d7bf65`
  (author re-hashed this turn, matches both logs); generator
  `gen_cond2_bridge.py` sha256 `c3a35195…c580`. Header now
  "curves C7, C13, t6, t8, t5, C19, t12, t14", generated-file
  warning, Prelude-only / `decide +kernel`, no `sorry`/`admit`
  (grep count 0), `curve_B` unchanged, "Nothing here closes
  C7, C13, t6, t8, t5, C19, t12, t14."
- Frozen inputs pinned in header — t12: q export
  `stoll_q_t12_export.json` sha256 `ea180a41…0f1`, Selmer
  `t12_selmer_fast_v3.json` `b5efe3fd…b01`, N_pair [1970,1980],
  `q_computed`, GRH=true, branch A, disk 0 mod 4, depth4, |Y|=4,
  constancy mod4, s=kerDim=7, d0Coords [0,0,0,1,0,1,0],
  depUsed=isoUsed=0, certify 0/0. t14: q export
  `stoll_q_t14_export.json` `44ae5462…362`, Selmer
  `t14_selmer_fast_v3.json` `c98391f1…022a`, N_pair [2510,2520],
  GRH=true, branch A, disk 0 mod 4, depth4, |Y|=4, constancy
  mod4, s=kerDim=6, d0Coords [0,1,1,0,0,0], depUsed=isoUsed=0,
  certify 0/0. Both code_hash `5aacec3d…a7f9`. Generator
  warnings (both): imSigmaBasis is RREF basis, not σ columns;
  span equality rank=s verified, bridge enumerates im(σ) from
  sigmaMatrix columns. Pending gates 6/7 in header: Q-verifier
  PASS on record (`stoll_q_t12_prod_v7_verify_20261220.log`,
  `stoll_q_t14_prod_v7_verify_20261220.log`), generator does
  not assert it; GRH/certify owed; t12 quotable under amended
  gate only (exact-loss NOT met), t14 benign tolerance,
  Stage-1 not true-annihilator; S1a/S1b/S1c + Coleman labelled.
- Theorems (7 per curve): `shape_t12`/`shape_t14`,
  `cond1_t12`/`cond1_t14`, `ker_sigma_t12_trivial`/
  `ker_sigma_t14_trivial`, `sigmaD0_t12_eq`/`sigmaD0_t14_eq`,
  `cond2_t12`/`cond2_t14` (∀ y∈qSet, y∈im σ → y=0 ∨ y=σ(D0);
  qSet12 localDim25, qSet14 localDim29, |Y|=4 each),
  `cond2_t12_excluded` (126 excluded im-σ elements) /
  `cond2_t14_excluded` (62), `im_sigma_t12_enumeration` /
  `im_sigma_t14_enumeration`. **Asymmetry — do not flatten:**
  t14 enumeration is length=64 ∧ Nodup; t12 enumeration is
  length=128 **only, no Nodup conjunct** (s=7) — distinctness
  of the 128 t12 combos is not a landed theorem in this file
  (ker-triviality is, separately). testLabels pinned: t12
  25 labels (a22/a25 absent, ends ambient_a26), t14 29 labels
  (a20/a24/a29/a30 absent, ends ambient_a32).
- Serialized check: `check_20261220_cond2_bridge_t12t14.log`,
  2026-12-20T14:47:57Z, Lean 4.34.1, sha `c4ce0180…bf65`,
  **EXIT:0**, elapsed 36s. Axiom gate:
  `check_20261220_cond2_t12t14_axioms.log`, same sha, **EXIT:0**,
  elapsed 30s; all eight curves listed — shape/cond1/ker/σ(D0)/
  enumeration depend on no axioms; `cond2_*`/`cond2_*_excluded`
  (incl. t12/t14) depend on `[propext]` only. No sorryAx.
  This re-checks the prior six curves on the new sha, so v7
  finite-Lean cells remain quotable at `c4ce0180…bf65`
  (superseding v6 sha `bfa2782d…f13` for quoting).

Quotable wording: "t12/t14 cond2 finite-Lean rows landed in
`h2_stoll_cond2_bridge.lean` (sha `c4ce0180…bf65`, eight curves;
`cond2_t12` localDim25 s=7 excluded126, `cond2_t14` localDim29
s=6 excluded62, shape/cond1/ker/σ(D0) each; main serialized
check EXIT:0 36s + axiom gate EXIT:0 30s, propext-only on
cond2/excluded) — both **GRH-conditional**, isoUsed=depUsed=0,
certify 0/0, t12 amended-gate / t14 benign-tolerance Stage-1
only; S1a/S1b/S1c + Coleman true-Ann assembly, GRH removal
still owed, no curve closed, `curve_B` unchanged." Never bare
"t12/t14 cond2 proved/closed", never drop GRH or the
amended/benign gate names, never claim t12 enumeration Nodup.

## 3. Reading notes / traps

- **Finite-Lean landed ≠ curve closed** for every ✅ row:
  finite intersection check only; S1a/S1b/S1c, Coleman true-Ann,
  GRH removal (t9–t12, t14, t15, C13, C19), bridge wiring
  remain. Unconditional finite rows = t5 (certify), t6, t8, C7
  only; t12/t14 join C13/C19 as GRH-conditional finite rows.
- Finite-Lean scoreboard now: landed C7, C13 (not
  certificate-grade), t5, t6, t8, C19, t12, t14 (8); owed
  t10, t11 (CAS-complete); no CAS row yet t9, t15.
- v7 traps unchanged: t7=C7, C13=t13, C19=t19; t5 zone3 slice
  only, second kernel vector unidentified; C19 kerDimUpper=7
  with isoUsed=1; C13 finite row not certificate-grade;
  amended/benign loss gates at t11/t12/t14; EXIT:4/124 are not
  cond2 failures; t15 loss busts its t14-scaled anchor.

## 4. Owed, in order (delta vs v7 §4)

1. Finite-Lean rows for CAS-landed **t10, t11** only (t12/t14
   DONE §2) — generator extension + one serialized main check
   per batch; C13 Q-verifier + Selmer-FAIL adjudication before
   its finite row is certificate-grade.
2. t15 diag rerun at higher N (unchanged).
3. C13 Q-verifier run (light, unchanged).
4. t9 cond2 via cond1=0 route (unchanged).
5. S1a/S1b/S1c + Coleman true-Ann assembly, GRH removal
   (t9–t12, t14, t15, C13, C19), bridge wiring — unchanged;
   t12/t14 finite landing removes none of these.

## Friction footer

- Slowed by: nothing material — check/axiom logs are short and
  sha-pinned, bridge header carries frozen inputs/gates. One
  trap: t12 enumeration lacks the Nodup conjunct its t14/C19
  siblings have; a table-only skim would have claimed
  distinctness for all. Caught by reading the theorem
  statements, not just names.
- Guessed: nothing — t12/t14 cells trace to header pins,
  theorem statements, and both EXIT:0 logs quoted in §2; all
  other cells explicitly carried from v7.
- Rule that would help: row-sheet briefs for finite-Lean
  landings name the enumeration-shape check (length vs
  length∧Nodup per curve) so the asymmetry is verified, not
  assumed uniform across a batch.
