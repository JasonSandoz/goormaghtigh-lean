# cond2 rows landed v6 — t5 + C19 finite-Lean rows LANDED; CAS rows as v5 (swarm47 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed_v5.md` (swarm45). Material delta vs v5:
**t5 and C19 finite-Lean (cond1+cond2 finite layer) rows are now
landed** in `drafts/h2_stoll_cond2_bridge.lean`, joining
C7/C13/t6/t8 (§2). t5 was absent from the v5 table entirely; its
CAS diag/prod/verifier rows are added here (§1, §3). C19's CAS
rows are unchanged from v5; only its finite-Lean cell changes.
All other CAS cells carried from v5 tracing (t15 diag EXIT:4
NOT landed, t14 prod retry1 landed, t12 prod ALLOWED amended,
t11 diag-only, t9/C13-verifier absences — see v5 §§2–4, not
re-derived here). "Landed" (CAS) = a `cond2=1` RESULT line at
that stage; "landed" (finite-Lean) = theorems present in the
bridge file at the sha below **and** main's serialized check +
axiom gate EXIT:0 on that sha. Neither closes any curve:
S1a/S1b/S1c identification, Coleman shape/vanishes / true-Ann
assembly, GRH removal (where applicable), and bridge wiring
(`curve_B` unchanged) remain per curve.

## 1. Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | finite-Lean row | GRH / labels |
|---|---|---|---|---|---|---|
| t5 (zone3) | 2 | ✅ `halving_t5_diag_v6_n1400_20261220.log`: cond2=1, depth4, \|Y\|=4, N=1400/1410 stable, mod4, calib=1, EXIT:0 | ✅ `halving_t5_prod_v6_n900_20261220.log`: cond2=1, depth4, \|Y\|=4, N=900/910 stable, mod4, calib=1, EXIT:0 | ✅ ok=1 `stoll_q_t5_verify.log` (rankSigma=2, excluded=0, consistent=1, VERIFY_EXIT:0; binds export sha256 `ca570485…2c6` per bridge header gate 4) | ✅ **NEW §2** `cond2_t5` + `cond2_t5_excluded` (2 excluded), `shape_t5`, `cond1_t5`, `ker_sigma_t5_trivial`, `sigmaD0_t5_eq`, `im_sigma_t5_enumeration` (4, Nodup); localDim=11 | **GRH-free via Selmer certify** (certifyMode/Result=2/1, `pari_20261219_t5_certify.log`; q header `grh=null`/`GRH=unknown` is driver ignorance, do not quote as conditional); depUsed=0, isoUsed=0; **zone3/closed_small_t slice only** (y>2000, 4\|y, reps 4,8,…,32), not all-y `h_zone3_t5`; second kernel vector UNIDENTIFIED (d0Coords=[0,1], never label d3) |
| t6 | 3 | ✅ v5: diag v6 N=600/610, cond2=1, depth4, EXIT:0 | ✅ v5: prod v7 retry N=610/620, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v5) | ✅ earlier: `cond2_t6` etc. in bridge; check `check_20261220_cond2_bridge_t6t8.log` EXIT:0 (10s, bridge sha `2f5b94d1…231`, pre-t5/C19) + axioms EXIT:0; re-checked as part of §2 file | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=1 — quote depUsed with every t6 claim) |
| t7 (=C7, Branch B) | 1 | n/a — cond2 vacuous | n/a (vacuity is the gate) | n/a for gate; validation-only q-run (v5) | ✅ earlier: `cond2_c7_im_eq_pi2Gamma` (im σ = π₂(Γ), no qSet transcribed — deliberate, avoids importing S1b), `shape_c7`, `cond1_c7`, `ker_sigma_c7_trivial`, `sigmaD0_c7_eq` | **Unconditional** (`GRH=0`, bnfcertify=1) |
| t8 | 3 | ✅ v5: diag v6 N=1400/1410, cond2=1, EXIT:0 | ✅ v5: prod v7 N=1280/1290, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v5) | ✅ earlier: `cond2_t8` etc.; same t6t8 check/axiom logs as t6; re-checked in §2 file | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=0) |
| t9 | 4 | ❌ none (v5 re-grep) | ❌ none | ❌ none | ❌ none (not in bridge) | GRH-conditional; cond1=0 route separate |
| t10 | 2 | ✅ v5: diag v6 N=2000/2010, cond2=1, EXIT:0 | ✅ v5: prod v7 N=1340/1350, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v5) | ❌ none yet (CAS landed, finite-Lean owed) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t11 | 4 | ✅ v5: diag v7 N=4200/4210, cond2=1, EXIT:0 | ❌ owed, priced Np=4030/4040 (v5; not re-examined here) | ✅ ok=1 on diag export verify2 (v5) | ❌ none (diag ≠ prod; no finite-Lean row) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t12 | 7 | ✅ v5: diag v7 retry3 N=5700/5710, cond2=1, EXIT:0 | ✅ v5: prod v7 N=1970/1980, cond2=1, EXIT:0, **ALLOWED amended gate** (v5 §2) | ✅ ok=1 diag + prod (v5) | ❌ none yet | **GRH-conditional** (`GRH=1`, isoUsed=0); Stage-1, not true-Ann |
| t14 | 6 | ✅ v5: diag v7 retry1 N=2800/2810, cond2=1, EXIT:0 | ✅ v5: prod v7 retry1 N=2510/2520, cond2=1, EXIT:0, quotable benign-tolerance (v5 §4) | ✅ ok=1 diag-retry1 + prod (v5) | ❌ none yet | **GRH-conditional** (`GRH=1`, isoUsed=0); Stage-1-not-trueAnn; H2 open |
| t15 | 5 | ❌ **NOT LANDED, EXIT:4** retry1 precision exhaustion (v5 §3) | ❌ none | ❌ none | ❌ none | **GRH-conditional**; EXIT:4 ≠ cond2=0, ≠ PASS |
| C13 (t=13, Branch B) | 2 | — (straight to prod-N) | ✅ v5: `stoll_q_c13_20261219_n170.log` cond2=1, depth1, N=170/180, EXIT:0 | ❌ not on record (v5 re-grep) | ✅ earlier but **not certificate-grade**: `cond2_c13` + `cond2_c13_columns_excluded`, `shape_c13`, `cond1_c13`, `ker_sigma_c13_trivial`, `sigmaD0_c13_eq`, `im_sigma_c13_enumeration` transcribed for finite check; Selmer verifier FAIL unadjudicated (bridge header gate 2), must not shrink `curve_B` | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ v5: diag v6 N=500/510, cond2=1, depth1, mod8, EXIT:0 | ✅ v5: prod v6 N=200/210, cond2=1, depth1, mod8, EXIT:0 | ✅ ok=1 `stoll_q_c19_verify.log` (rankSigma=6, excluded=0, consistent=1, VERIFY_EXIT:0) | ✅ **NEW §2** `cond2_c19` + `cond2_c19_excluded` (62 excluded), `shape_c19`, `cond1_c19`, `ker_sigma_c19_trivial`, `sigmaD0_c19_eq`, `im_sigma_c19_enumeration` (64, Nodup); localDim=39 | **GRH-conditional** (`GRH=1`, **isoUsed=1, kerDimUpper=7** — never bare "kerDim=6"); ALGEBRAIC-B2a iso row + S1a/S1b/S1c + Coleman labelled; disk 4 mod 8, reps [4,12,20,28] |

All paths under `drafts/`. Finite-Lean "earlier" rows
(C7/C13/t6/t8) landed at bridge sha `2f5b94d1…231`
(`check_20261220_cond2_bridge_t6t8.log`, 2026-12-20T09:24:41Z,
EXIT:0, 10s; `check_20261220_cond2_t6t8_axioms.log` EXIT:0);
they are present unchanged in the §2 file and covered by its
check, but their landing event is not new in v6.

## 2. t5 + C19 finite-Lean landing (new in v6)

File: `drafts/h2_stoll_cond2_bridge.lean` (generated by
`drafts/gen_cond2_bridge.py`, do not hand-edit Bool lists;
Prelude-only, no imports, `decide +kernel`, never
`native_decide`), now six curves C7, C13, t6, t8, t5, C19.
Header (lines 1–9) is explicit: standalone finite checks only,
no bridge edit, `curve_B` in `h2_spectral_bridge_full.lean`
unchanged and still open, "Nothing here closes C7, C13, t6,
t8, t5, C19."

Serialized check (main-only, already run — not by author):

- `drafts/check_20261220_cond2_bridge_t5c19.log`:
  2026-12-20T14:36:08Z, bridge sha256
  `bfa2782d386a9eb171c285093629e5e46380a6987595397ef5d6460ea8a42f13`,
  Lean 4.34.1, **EXIT:0, elapsed 23s**.
- `drafts/check_20261220_cond2_t5c19_axioms.log`: same sha,
  **EXIT:0, elapsed 19s**. Axiom profile for the new rows:
  `shape_t5`, `shape_c19`, `cond1_t5`, `cond1_c19`,
  `ker_sigma_t5_trivial`, `ker_sigma_c19_trivial`,
  `sigmaD0_t5_eq`, `sigmaD0_c19_eq`,
  `im_sigma_t5_enumeration`, `im_sigma_c19_enumeration`
  depend on **no axioms**; `cond2_t5`, `cond2_t5_excluded`,
  `cond2_c19`, `cond2_c19_excluded` depend on **[propext]
  only** (same profile as cond2_t6/t8/c13; cond2_c7 vacuity
  row is axiom-free). No `sorryAx`, no native-code axiom in
  the log.

New theorems (namespace `GoormaghtighH2StollCond2`):

- t5 (localDim=11, s=2, kerSigmaDim=0, d0Coords=[0,1]):
  `shape_t5` (sigmaCols5 length 2, qSet5 length 4 Nodup,
  pi2Gamma5=[zero11, sigmaD0_5], allCoeffs 2 length 4);
  `cond1_t5` (ker σ ⊆ {0, [false,true]});
  `ker_sigma_t5_trivial` (stronger: only zero coeffs map to
  zero); `sigmaD0_t5_eq` (`combo sigmaCols5 [false,true] =
  sigmaD0_5`); `cond2_t5` (∀ y ∈ qSet5, y ∈ im σ →
  y = zero11 ∨ y = sigmaD0_5); `cond2_t5_excluded` (the 2
  non-π₂(Γ) colspace members ∉ qSet5);
  `im_sigma_t5_enumeration` (colspace length 4, Nodup).
- C19 (localDim=39, s=6, kerSigmaDim=0,
  d0Coords=[1,0,1,0,0,0]): `shape_c19` (sigmaCols19 length 6,
  qSet19 length 4 Nodup, pi2Gamma19=[zero39, sigmaD0_19],
  allCoeffs 6 length 64); `cond1_c19`;
  `ker_sigma_c19_trivial`; `sigmaD0_c19_eq`;
  `cond2_c19` (∀ y ∈ qSet19, y ∈ im σ → y = zero39 ∨
  y = sigmaD0_19); `cond2_c19_excluded` (62 excluded);
  `im_sigma_c19_enumeration` (length 64, Nodup).

Frozen inputs pinned in bridge header: t5 q export
`stoll_q_t5_export.json` sha256
`ca5704858827b89aedcab00f8106fb9e7607de0cac340538925693f82a11b2c6`,
Selmer `t5_selmer_fast_v3.json` sha256
`61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b`,
N_pair=[900,910], tag=q_computed, branch=zone3, disk 0 mod 4,
depth=4, |Y|=4, constancy mod4, s=kerDim=2; C19 q export
`stoll_q_c19_export.json` sha256
`362d96ad40d93ed328517e0140c2a65611fae00a3997c097f0b48f98e6c542a2`,
Selmer `c19_selmer_export.json` sha256
`af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`,
N_pair=[200,210], tag=q_computed, GRH=true, branch=B,
disk 4 mod 8, depth=1, |Y|=4, constancy mod8, s=kerDim=6,
isoUsed=1, kerDimUpper=7, kerDimNoIsoRows=6,
certifyMode/Result=0/0. Generator warnings carried, not
absorbed: t5 `header.grh=null` accepted only via Selmer
certifyResult=1; C19 `imSigmaBasis` is RREF basis, bridge
enumerates im σ from sigmaMatrix columns (span equality
rank=s verified by generator).

Pending gates that survive this landing (bridge header
gates 4–5): t5/C19 Q-verifier PASSes are on record
(`stoll_q_t5_verify.log`, `stoll_q_c19_verify.log`, ok=1)
but not asserted by the generator; S1b (qSet ⊇ q(i(X)+Γ))
and S1a/S1c + Coleman remain labelled obligations outside
the file for both; t5 scope is the zone3 slice only with
second kernel vector unidentified and quadpair warning
carried; C19 remains GRH + isoUsed=1 (kerDimUpper=7).
Quotable wording: "t5 and C19 cond1+cond2 finite checks are
Lean-checked (`cond2_t5`/`cond2_c19`, Y ∩ im σ ⊆ π₂(Γ), in
`drafts/h2_stoll_cond2_bridge.lean` sha256 `bfa2782d…f13`,
serialized check EXIT:0 23s + axiom gate EXIT:0, cond2 rows
propext-only) — t5 GRH-free via certify 2/1, zone3 slice
only, depUsed=isoUsed=0; C19 GRH-conditional, isoUsed=1,
kerDimUpper=7; S1a/S1b/S1c + Coleman assembly still labelled,
no curve closed, `curve_B` unchanged." Never bare "t5/C19
cond2 proved/closed in Lean" without the finite-layer +
labelled-obligation qualifiers.

## 3. t5 CAS rows (added to table; predate v6)

Traced this turn from RESULT/EXIT lines: diag
`halving_t5_diag_v6_n1400_20261220.log`:
`RESULT stoll_q t=5 s=2 cond2=1 tag=q_computed depth=4 |Y|=4
N=1400/1410 stable=1 constancy=mod4 calib=1 GRH=unknown
isoUsed=0`, EXIT:0; prod `halving_t5_prod_v6_n900_20261220.log`:
same RESULT at N=900/910, EXIT:0; verifier
`stoll_q_t5_verify.log`: `RESULT stoll_q_verifier t=5 s=2
rankSigma=2 cond2=1 claimed=1 excluded=0 consistent=1 ok=1`,
VERIFY_EXIT:0 (diag-export verifier
`stoll_q_t5_diag_v6_n1400_verify.log` likewise ok=1).
Earlier t5 diag attempts at N=460/500/590 EXIT:4 are
precision refusals, not cond2 failures (same reading as v5
§5). Prod N < diag N is expected (prod priced from measured
loss). `GRH=unknown` in both RESULTs is driver ignorance;
GRH-free status is sourced to Selmer certify 2/1, exactly as
t6/t8.

## 4. Reading notes / traps

- **Finite-Lean ≠ curve closed, for all six bridge curves.**
  The bridge is Stage-I standalone finite checks; wiring
  into `curve_B`/assembly, S1a/S1b/S1c, Coleman true-Ann,
  and (C13/C19) GRH + (C19) iso row remain. C13's finite
  row additionally is not certificate-grade (gate 2).
- **t5 is zone3, not Branch A/B**: disk 0 mod 4, depth4,
  mod4 like Branch A, but scope is the closed_small_t slice
  (y>2000, 4|y); do not quote as all-y t5, and never label
  the second kernel vector d3.
- **C19 kerDim**: s=kerDim=6 in export, but isoUsed=1 gives
  kerDimUpper=7 — quote 7 (or 6 only with isoUsed=1 attached).
- **Axiom profile is not "axiom-free" wholesale**: cond2 /
  excluded rows are propext-only; shape/cond1/ker/σ(D0)/
  enumeration rows are axiom-free. Quote per-row.
- CAS traps from v5 §5 unchanged: t7=C7, C13=t13, C19=t19;
  amended (not exact) loss gates at t12/t14; stale verifier
  ok=0 superseded by verify2; unconditional CAS = t5
  (certify), t6, t8, C7 only; EXIT:4/124/dead logs are not
  cond2 failures; t15 loss busts its t14-scaled anchor.

## 5. Owed, in order (delta vs v5 §6)

1. Finite-Lean rows for CAS-landed t10, t12, t14 (and t11
   only after prod; t9/t15 only after CAS rows exist) —
   generator extension + one serialized main check each
   batch; C13 Q-verifier + Selmer-FAIL adjudication before
   its finite row is certificate-grade.
2. t15 diag rerun at higher N (v5 §6.1, unchanged).
3. C13 Q-verifier run (light, v5 §6.2).
4. t11 prod (heavy CAS, serial main slot, v5 §6.3).
5. t9 cond2 via cond1=0 route (v5 §6.4).
6. S1a/S1b/S1c + Coleman true-Ann assembly, GRH removal
   (t9–t12, t14, t15, C13, C19), bridge wiring into
   assembly — unchanged; t5/C19 finite landing removes
   neither.

## Friction footer

- Slowed by: v5's table had no finite-Lean column and no t5
  row, so "update t5/C19 finite-Lean rows" required adding
  both a column and a row plus back-filling C7/C13/t6/t8
  finite status from the t6t8 check logs to avoid implying
  t5/C19 are the only finite rows; bridge header pending
  gates 3 (t6/t8 verifier "must be on record") read stale
  against v5's verify2 ok=1 rows — carried as generator
  non-assertion, not re-adjudicated here.
- Guessed: nothing — t5/C19 finite cells trace to bridge
  theorem names/header pins and the two t5c19 check/axiom
  logs quoted in §2; t5 CAS cells to RESULT/EXIT lines in
  §3; all other CAS cells explicitly carried from v5.
- Rule that would help: landed-row sheets keep a permanent
  finite-Lean column (even when all ❌) and a t5/zone3 row
  from first appearance, so a finite landing is a cell flip,
  not a schema change; bridge header gates get a dated
  "cleared-by <log>" annotation when a verifier lands, so
  row sheets need not reconcile stale gate text by eye.
