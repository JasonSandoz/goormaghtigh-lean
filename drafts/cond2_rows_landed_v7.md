# cond2 rows landed v7 — t11 prod row LANDED; all else as v6 (swarm48 7/10)

Date: 2026-12-20. Scope: this file only. No Lean, no git, no CAS
run by author; nothing committed/pushed/submitted. Supersedes
`cond2_rows_landed_v6.md` (swarm47). Material delta vs v6:
**t11 prod row landed** (§2) — t11 moves from diag-only to
diag+prod+prod-verifier, joining t5/t6/t8/t10/t12/t14/C19 as
CAS-complete at Stage-1; its finite-Lean row is now owed (not
landed). All other cells carried from v6 tracing (t5/C19
finite-Lean landed, t15 diag EXIT:4 NOT landed, t9/C13-verifier
absences, C13 finite row not certificate-grade — see v6
§§2–4, not re-derived here). "Landed" (CAS) = a `cond2=1`
RESULT line at that stage; "landed" (finite-Lean) = theorems in
`drafts/h2_stoll_cond2_bridge.lean` + main's serialized check +
axiom gate EXIT:0 on that sha (v6 §2: sha `bfa2782d…f13`,
six curves C7/C13/t6/t8/t5/C19 — t11 not among them, grep
`cond2_t11` = 0 this turn). Neither closes any curve:
S1a/S1b/S1c identification, Coleman shape/vanishes / true-Ann
assembly, GRH removal (where applicable), and bridge wiring
(`curve_B` unchanged) remain per curve.

## 1. Table

| curve | s | diag row | prod row | Q-verifier (on q-export) | finite-Lean row | GRH / labels |
|---|---|---|---|---|---|---|
| t5 (zone3) | 2 | ✅ v6: diag v6 N=1400/1410, cond2=1, depth4, EXIT:0 | ✅ v6: prod v6 N=900/910, cond2=1, EXIT:0 | ✅ ok=1 (v6) | ✅ v6: `cond2_t5` etc., localDim=11, check+axioms EXIT:0 | **GRH-free via Selmer certify 2/1**; depUsed=isoUsed=0; zone3/closed_small_t slice only, second kernel vector UNIDENTIFIED (never d3) |
| t6 | 3 | ✅ v6: diag v6 N=600/610, cond2=1, EXIT:0 | ✅ v6: prod v7 retry N=610/620, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v6) | ✅ earlier: `cond2_t6` etc. in bridge | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=1 — quote depUsed with every t6 claim) |
| t7 (=C7, Branch B) | 1 | n/a — cond2 vacuous | n/a (vacuity is the gate) | n/a for gate; validation-only q-run (v6) | ✅ earlier: `cond2_c7_im_eq_pi2Gamma` etc. | **Unconditional** (`GRH=0`, bnfcertify=1) |
| t8 | 3 | ✅ v6: diag v6 N=1400/1410, cond2=1, EXIT:0 | ✅ v6: prod v7 N=1280/1290, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v6) | ✅ earlier: `cond2_t8` etc. in bridge | **Unconditional** (bnfcertify=1, isoUsed=0, depUsed=0) |
| t9 | 4 | ❌ none (v6) | ❌ none | ❌ none | ❌ none (not in bridge) | GRH-conditional; cond1=0 route separate |
| t10 | 2 | ✅ v6: diag v6 N=2000/2010, cond2=1, EXIT:0 | ✅ v6: prod v7 N=1340/1350, cond2=1, EXIT:0 | ✅ ok=1 verify2 (v6) | ❌ none yet (CAS landed, finite-Lean owed) | **GRH-conditional** (`GRH=1`, isoUsed=0) |
| t11 | 4 | ✅ diag v7 N=4200/4210, cond2=1, depth4, \|Y\|=4, stable, mod4, calib=1, EXIT:0 (`halving_t11_diag_v7_n4200_20261220.log`, Lmax_diag=3958 per `t11_prod_queue_v2.md`) | ✅ **NEW §2** `halving_t11_prod_v7_n4030_20261220.log`: cond2=1, depth4, \|Y\|=4, N=4030/4040 stable, mod4, calib=1, EXIT:0, Lmax=3957, benign-tolerance loss gate PASS | ✅ **NEW §2** ok=1 on prod export `stoll_q_t11_prod_v7_verify_20261220.log` (rankSigma=4, excluded=0, consistent=1, VERIFY_EXIT:0); diag-export verify2 ok=1 earlier | ❌ none yet (**now eligible**: CAS prod landed; generator extension + serialized main check owed) | **GRH-conditional** (`GRH=1`, isoUsed=0, certify EXIT:124 @900s on record); Stage-1/halving, not true-Ann; kerSigmaDim=0, rankSigma=4, σ(D0)≠0, T=52, disk 0 mod 4, reps 4,8,…,32 |
| t12 | 7 | ✅ v6: diag v7 retry3 N=5700/5710, cond2=1, EXIT:0 | ✅ v6: prod v7 N=1970/1980, cond2=1, EXIT:0, ALLOWED amended gate | ✅ ok=1 diag + prod (v6) | ❌ none yet | **GRH-conditional** (`GRH=1`, isoUsed=0); Stage-1, not true-Ann |
| t14 | 6 | ✅ v6: diag v7 retry1 N=2800/2810, cond2=1, EXIT:0 | ✅ v6: prod v7 retry1 N=2510/2520, cond2=1, EXIT:0, benign-tolerance | ✅ ok=1 diag-retry1 + prod (v6) | ❌ none yet | **GRH-conditional** (`GRH=1`, isoUsed=0); Stage-1-not-trueAnn; H2 open |
| t15 | 5 | ❌ **NOT LANDED, EXIT:4** retry1 precision exhaustion (v6) | ❌ none | ❌ none | ❌ none | **GRH-conditional**; EXIT:4 ≠ cond2=0, ≠ PASS |
| C13 (t=13, Branch B) | 2 | — (straight to prod-N) | ✅ v6: `stoll_q_c13_20261219_n170.log` cond2=1, depth1, N=170/180, EXIT:0 | ❌ not on record (v6) | ✅ earlier but **not certificate-grade**: `cond2_c13` etc. transcribed; Selmer verifier FAIL unadjudicated (bridge gate 2), must not shrink `curve_B` | **GRH-conditional** (`GRH=1`, isoUsed=0), [269] audit owed |
| C19 (t=19, Branch B) | 6 | ✅ v6: diag v6 N=500/510, cond2=1, depth1, mod8, EXIT:0 | ✅ v6: prod v6 N=200/210, cond2=1, depth1, mod8, EXIT:0 | ✅ ok=1 (v6) | ✅ v6: `cond2_c19` + excluded (62), localDim=39, check+axioms EXIT:0 | **GRH-conditional** (`GRH=1`, **isoUsed=1, kerDimUpper=7** — never bare "kerDim=6"); disk 4 mod 8, reps [4,12,20,28] |

All paths under `drafts/`.

## 2. t11 prod landing (new in v7)

Traced this turn from RESULT/EXIT/LOSSCHECK/REPRO lines (no CAS
run by author):

- Launch: `halving_t11_prod_v7_n4030_20261220.log` START
  2026-12-20T14:38:24Z, gp sage-env, memGate=PASS
  (avail 1843Mi ≥ reqFree 300Mi), GRH-conditional, cap1800,
  gp-timeout600, queue `t11_prod_queue_v2.md`, price
  `t11_prod_price.md`; driver `stoll_halving_v7.py` sha256
  `5aacec3d…a7f9`, Selmer `t11_selmer_fast_v3.json` sha256
  `dc21cc7a…bc28`. Preflight: s=kerDim=4, kerSigmaDim=0,
  rankSigma=4, sigmaD0_nonzero=1, mode=tree, N=4030, floor
  T=52, reps=[4,8,12,16,20,24,28,32].
- RESULT: `RESULT stoll_q t=11 s=4 cond2=1 tag=q_computed
  depth=4 |Y|=4 N=4030/4040 stable=1 constancy=mod4 calib=1
  GRH=1 isoUsed=0`, **EXIT:0**. Price check: Np=4030/4040 =
  ceil10(52+3958+15) from diag Lmax=3958 (queue v2) — prod
  ran at exactly the priced N, no reprice/escalation.
- Loss gate (benign-tolerance, per START header
  `Lmax_prod<=Lmax_diag+15, minprec>=52, Yequal`):
  `LOSSCHECK per_depth={0:259, 1:2153, 2:3377, 3:3918,
  4:3957} Lmax=3957 cert_nodes=30 cert_min=90` —
  Lmax_prod=3957 ≤ 3958+15 ✓ (in fact 1 under diag);
  deepest node min_abs_prec=83 ≥ T=52 ✓;
  `REPRO depth=4/4 Y_equal=True acceptance={N_stability,
  calibration_pass, constancy_or_partition_union,
  depth_lt_cap, excluded_empty, newton_cert_ok, overall:
  all True} excluded=[]` ✓. Quotable benign-tolerance (same
  reading as t14 prod, v6), not exact-loss.
- Export: `stoll_q_t11_export.json` sha256
  `e0eef35bcf5a4972cfcc9a1d22f426901f78cd44f5009f34dc1a931684314bde`,
  header branch=A, grh=true, iso_used=0, disk y≡0 mod 4,
  constancy_at_mod=4, trust_floor_T=52, runtime 429.4s
  (inside the queue's ~400–456s anchor), code_hash matches
  START driver sha. Prod log sha256 `fc6e1c11…237a`.
- Verifier: `stoll_q_t11_prod_v7_verify_20261220.log` pins
  export sha above + verifier `stoll_q_verifier.py` sha256
  `0f864e91…ee`, `RESULT stoll_q_verifier t=11 s=4
  rankSigma=4 cond2=1 claimed=1 excluded=0 consistent=1
  ok=1`, VERIFY_EXIT:0. (Diag-export verify2 ok=1 predates
  v7; prod verifier supersedes it for quoting.)
- Finite-Lean: **not landed** — bridge still six curves
  (C7/C13/t6/t8/t5/C19), no `cond2_t11`. t11 now joins
  t10/t12/t14 in the finite-Lean-owed queue; generator
  extension is a separate swarm item, serialized check
  main-only (not done here, per scope).

Quotable wording: "t11 cond2 Stage-1 CAS row landed at prod
N=4030/4040 (`halving_t11_prod_v7_n4030_20261220.log`,
cond2=1, depth4, |Y|=4, stable, mod4, calib=1, EXIT:0,
Lmax=3957 benign-tolerance vs diag 3958, Y_equal, excluded
empty; prod-export verifier ok=1) — **GRH-conditional**,
isoUsed=0, s=4; finite-Lean row, S1a/S1b/S1c + Coleman
true-Ann assembly, GRH removal still owed, no curve closed,
`curve_B` unchanged." Never bare "t11 cond2 proved/closed",
never relabel diag as prod (now moot), never drop GRH.

## 3. Reading notes / traps

- **CAS-complete ≠ curve closed** for every ✅ row: Stage-1
  halving only; S1a/S1b/S1c, Coleman true-Ann, GRH removal
  (t9–t12, t14, t15, C13, C19), bridge wiring remain.
  Unconditional CAS = t5 (certify), t6, t8, C7 only.
- t11 prod N (4030) < diag N (4200) is expected (priced from
  measured diag loss +15 tolerance +T, rounded up to 10);
  Lmax_prod 3957 vs diag 3958 is within benign tolerance,
  not an exact-loss identity — quote the gate name.
- t11 runtime 429s at N=4030 vs diag anchor 456s@4200:
  consistent; no wallclock anomaly to carry.
- v6 traps unchanged: t7=C7, C13=t13, C19=t19; t5 zone3
  slice only, second kernel vector unidentified; C19
  kerDimUpper=7 with isoUsed=1; C13 finite row not
  certificate-grade; amended/benign loss gates at
  t11/t12/t14; EXIT:4/124 are not cond2 failures; t15 loss
  busts its t14-scaled anchor.

## 4. Owed, in order (delta vs v6 §5)

1. Finite-Lean rows for CAS-landed **t10, t11 (new), t12,
   t14** — generator extension + one serialized main check
   per batch; C13 Q-verifier + Selmer-FAIL adjudication
   before its finite row is certificate-grade.
2. t15 diag rerun at higher N (unchanged).
3. C13 Q-verifier run (light, unchanged).
4. ~~t11 prod~~ **DONE §2** — removed from queue; no rerun
   owed, prod export/verifier are the quotable artifacts.
5. t9 cond2 via cond1=0 route (unchanged).
6. S1a/S1b/S1c + Coleman true-Ann assembly, GRH removal
   (t9–t12, t14, t15, C13, C19), bridge wiring — unchanged;
   t11 prod landing removes none of these.

## Friction footer

- Slowed by: prod log is ~43k chars of NODE lines; RESULT/
  LOSSCHECK/REPRO sit at the tail — first full `cat` flooded
  context and truncated before the RESULT. Recovered with
  anchored grep (`^(RESULT|EXIT|LOSSCHECK|REPRO|START)`).
  Diag log has no LOSSCHECK line (older driver output), so
  Lmax_diag=3958 had to be sourced from `t11_prod_queue_v2.md`
  rather than the diag log itself.
- Guessed: nothing — t11 cells trace to START/RESULT/EXIT/
  LOSSCHECK/REPRO + verifier RESULT + export header/sha
  quoted in §2; all other cells explicitly carried from v6.
- Rule that would help: row-sheet briefs name the grep anchor
  set for halving logs (never `cat` a prod log whole), and
  every queue sheet quotes diag Lmax + gate form in its
  header (queue v2 already does — keep it mandatory) so the
  landing sheet need not reopen the diag log at all.
