# LTS fold-in — t6/t8 schema-v2 + C19 export

Date: 2026-12-20 (swarm10 6/10). Scope: how the t6/t8 v2 exports and
the C19 export fold into the LTS instance data described in
`drafts/lts_cond2_foldin.md`, and what stays null/blocked. No Lean
check, git, or heavy CAS was run; nothing committed/pushed/submitted.
This note edits no JSON — it is the fold-in spec, same discipline as
`lts_cond2_foldin.md`: overlay with precedence, every field carries
source + hash/log, nulls keep `*Status` siblings, warnings verbatim.

## 0. Headline: none of the three supplies cond2

All three exports contain **zero** occurrences of `cond2`/`stoll_q`
(checked in-file). There is no `drafts/stoll_q_{t6,t8,c19}_export.json`
and no cond2/halving log for any of them on disk. So, exactly as with
t4/t5 in `lts_cond2_foldin.md` §2:

- `otherCurvesCond2` in `drafts/lts_cond2_instance.json` **stays
  `null`**; only its status note refreshes (t6/t8 now schema-v2
  verifier-PASS + certified + cond1, cond2 owed; C19 now exported +
  verifier-PASS but GRH-conditional, cond2 owed). Do not replace the
  null with these objects.
- Per-curve `stollSigma.cond2 = null` for t6, t8, C19. Cond1 PASS +
  nonzero `sigmaD0` do not derive cond2; no vacuity screen is recorded
  for any of the three, so none may be recorded `"vacuous"` by analogy
  with C7; C7/C13 cond2 must not be extrapolated.
- There are no `drafts/lts_{t6,t8,c19}_*.json` skeletons to supersede:
  these fold in as **new per-curve objects** (t6/t8 Branch A, C19
  Branch B) in the merged instance, generated from the hashed exports
  — matrices/coeffs/witnesses by reference, never hand-copied.

## 1. Exact sources (verify logs are the authority)

| Curve | Export | Export sha256 (verify log) | Script sha256 (verify log) | Verify log |
|---|---|---|---|---|
| t6 | `drafts/t6_selmer_fast_v2.json` | `6249d794d6df84e2197fbc922cb3679b2e45f3aff24f8cae7b5b8d993d8489a8` | `b7f0a71d5ffc08b3833a46822bcd9eecf993c9c6c9d95028a7448b59640a57a0` (`drafts/t6_selmer_fast_v2.gp`) | `drafts/t6_v2_verify.log` |
| t8 | `drafts/t8_selmer_fast_v2.json` | `08109fd604ea7596e7f6eed877c4861ac966d9ec133c115af6766d7fde029824` | `31538e62a0dd5e5e671931389af4f9378f62c776a3cda5f58cd863f7a86bff58` (`drafts/t8_selmer_fast_v2.gp`) | `drafts/t8_v2_verify.log` |
| C19 | `drafts/c19_selmer_export.json` | `af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286` | — not in verify log; in-export `provenance.sha256` = `e5abc6baba3bc31ba5fc603c87bd4d0e0e572dea8b188336a1efece756465b1a  drafts/c19_exporter_port.gp` | `drafts/c19_verify.log` |

Asymmetry to preserve: t6/t8 verify logs hash **both** script and
export; `c19_verify.log` hashes only the export. The C19 script hash
is exporter-asserted in-export provenance, not verifier-log evidence —
record it under a differently-labelled field, do not present the three
script hashes as equal-strength. (In-export `provenance.sha256` for
t6/t8 matches their verify-log script lines; the generator should
assert that, and assert export sha256 = verify-log line, before
folding any field.)

Exporter RESULT lines (fold as fields, cf. t4/t5 `resultLine`):

- t6: `RESULT t6_selmer schemaVersion=2 rank=13 kerDim=3 threshold=3
  slack=0 kerDimUpper=3 gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=2 certifyResult=1 sigma_rank=13/13 cond1=1 g0ok=1
  isoUsed=0 depUsed=1 clgp=[1, [], []] json=drafts/t6_selmer_fast_v2.json`,
  `EXIT:0` (`drafts/pari_20261219_t6_selmer_v2b.log`; the earlier
  `…_t6_selmer_v2.log` run was SIGTERM'd with no RESULT — cite v2b).
- t8: `RESULT t8_selmer schemaVersion=2 rank=25 kerDim=3 threshold=5
  slack=2 kerDimUpper=3 gate=PASS_threshold Md0ok=1 kerEqD0=0 certOk=1
  certifyMode=2 certifyResult=1 sigma_rank=17/17 cond1=1 g0ok=1
  isoUsed=0 depUsed=0 clgp=[1, [], []] json=drafts/t8_selmer_fast_v2.json`,
  `EXIT:0` (`drafts/pari_20261219_t8_selmer_v2.log`).
- C19: `RESULT c19_selmer rank=46 kerDim=6 sigma_rank=39/39 cond1=1
  g0ok=1 isoUsed=1 depUsed=0 GRH=1`, `EXIT:0`
  (`drafts/pari_20261219_c19_selmer_export2.log`; the first
  `…_c19_selmer_export.log` ended with no RESULT/EXIT and no JSON —
  cite export2 only).

## 2. Fields that populate (per curve)

Common shape (mirror `lts_t45_cond2_update.json` curves.t4/t5):
`onDiskExport{path,schema,schemaVersion,script,scriptSha256,
exportSha256,exportDate}`, `selmerHeader{…}`, `stollSigma{prime,
localDim,rankAug,kerSigmaDim,cond1,d0Coords,sigmaD0,testLabels,
testCoeffs:null-by-reference,cond2:null}`, `certify{…}`, `grh{…}`,
`verifier{verdict,errors,warnings,warning(s) verbatim,exit,log,
witnessFamilies}`, `exporterTheoryValues{selmerDim,fakeDim,kerPsiDim,
rankBound,curveRank:null,status}`, `provenanceFlags` whole,
`nullsElsewhere{…}` (§3). Values:

### t6 (Branch A, degree 11, genus 5, zone per merged-instance convention)

- Export: schema `t6-selmer-fast-v2`, schemaVersion 2,
  `provenance.date=2026-12-20T08:16:11+00:00`, script
  `drafts/t6_selmer_fast_v2.gp`.
- Header: `ambientDim=16, localRows=16, matrixRank=13` (verify-log
  `rank(M)=13`), `kerDim=3, kerDimUpper=3, threshold=3,
  expectedKerDim=3, slack=0, gate=PASS_threshold, Md0ok=1, kerEqD0=0,
  isoUsed=0, depUsed=1, clgpOrder=1, clgpCyc=[], fuCount=5,
  kernelCertOk=1, descentPrimes=[2,3,47,8995391],
  modelBadPrimes=[2,3,47,8995391], omittedModelBadPrimes=[],
  fieldDisc=-8521364694518784, index=96, d0Coords=[1,1,0]`,
  `betaSpanDims={2:5,3:2,47:2,8995391:2}`, isotropy all true.
  **slack=0**: t6 is at threshold — any future δ/iso correction has no
  room; record slack as a load-bearing field, not decoration.
  `depUsed=1` (unlike t4/t5/t8) must fold in as-is.
- σ/cond1: `prime=2, localDim=13, complete=true, rankAug=13,
  ambientCandidateRank=12, kerSigmaDim=0, cond1=true, d0Coords=[1],
  sigmaD0=[0,0,0,0,0,0,0,0,0,0,0,1,0], g0PairVecEqual=true,
  nCandCols=55`, testLabels `ambient_a0…a11, one_plus_pi2_pow_2`
  (pin exactly; the non-ambient last label is part of the guard).
  Note `ambientCandidateRank=12 < localDim=13` — fold both, do not
  "fix" to equality.
- Certify/GRH: `certifyMode=2, certifyResult=1`,
  `certifyLog=drafts/pari_20261219_t6_certify.log`
  (`RESULT t6 certify done`; no EXIT line in that log — `logExit=null`
  not-recorded, as t4/t5). Verifier note verbatim:
  `CERTIFIED (mode=2, result=1)`. Class/units GRH removed for that
  input; not a leaf discharge.
- Verifier: `PASS, errors=0, warnings=1, VERIFY_EXIT:0`, witness
  families `point=8, quadpair=3`, warning verbatim: "3 quadpair + 0
  divpoly witness(es): square-in-extension certificate
  exporter-asserted (ideallog/Hensel); verifier recomputed shape +
  norm-square necessary condition (+ bounded Hensel re-search) only,
  beta in Im delta_v not independently rechecked".
- Theory values (labelled, B2b/B3): `selmerDim=3, fakeDim=3,
  kerPsiDim=0, rankBound=3`; `curveRank=null`. `minimalS=null` in
  export (not-recorded; contrast t8/C19).

### t8 (Branch A, degree 15, genus 7)

- Export: schema `t8-selmer-fast-v2`, schemaVersion 2,
  `provenance.date=2026-12-20T08:17:42+00:00`, script
  `drafts/t8_selmer_fast_v2.gp`.
- Header: `ambientDim=28, localRows=28, matrixRank=25, kerDim=3,
  kerDimUpper=3, threshold=5, expectedKerDim=3, slack=2,
  gate=PASS_threshold, Md0ok=1, kerEqD0=0, isoUsed=0, depUsed=0,
  clgpOrder=1, clgpCyc=[], fuCount=7, kernelCertOk=1,
  descentPrimes=[2,3,107,6357811,7446626992967],
  modelBadPrimes=[2,107,6357811,7446626992967],
  omittedModelBadPrimes=[], fieldDisc=-82998631300132522071801856,
  index=128, d0Coords=[1,0,1], minimalS={size:22,rank:19,kerDim:3}`.
  Note descent primes ⊋ model-bad primes (3 is descent-only) — fold
  both lists, do not merge.
- σ/cond1: `prime=2, localDim=17, complete=true, rankAug=17,
  ambientCandidateRank=17, kerSigmaDim=0, cond1=true, d0Coords=[1],
  sigmaD0=[0,0,0,0,0,0,0,0,0,0,1,1,1,1,1,0,1], g0PairVecEqual=true,
  nCandCols=79`, testLabels `ambient_a0…a11, a13, a14, a15, a16, a21`
  (skipped a12, a17–a20 — pin exactly).
- Certify/GRH: `certifyMode=2, certifyResult=1`,
  `certifyLog=drafts/pari_20261219_t8_certify.log`
  (`RESULT t8 certify done`, `logExit=null` not-recorded); verifier
  note `CERTIFIED (mode=2, result=1)`.
- Verifier: `PASS, errors=0, warnings=2, VERIFY_EXIT:0`, families
  `point=16, quadpair=6`, **both** warnings verbatim: (i) "fieldDisc
  has a large cofactor not resolved against S by trial division; check
  ramified support in the CAS log"; (ii) the quadpair warning with
  "6 quadpair + 0 divpoly …". Warning (i) is not in t6 — per-curve
  warning lists, never a shared template.
- Theory values: `selmerDim=3, fakeDim=3, kerPsiDim=0, rankBound=3`;
  `curveRank=null`.

### C19 (Branch B, degree 37, genus 18) — different schema strength

C19 is **not** a `t19-selmer-fast-v2` export: `schemaVersion=2` but
**no `schema` field**, script `drafts/c19_exporter_port.gp`,
`provenance.date=2026-12-20T08:13:35+00:00`, tool string carries the
PARI version (`GP/PARI CALCULATOR Version 2.17.4 (released)` — with
leading spaces in-export; fold trimmed + note, or verbatim, but pick
one and say which). Several t6/t8 header fields are **absent**, and
absence must fold as not-recorded null + status, never backfilled from
the RESULT line or by analogy:

- Present: `ambientDim=52, localRows=52, matrixRank=46, kerDim=6,
  kerDimUpper=7, kerDimNoIsoRows=6, threshold=16, expectedKerDim=6,
  isoUsed=1, depUsed=0, descentPrimes=modelBadPrimes=
  [2,3,433,467,22259,393611657377,
  362510470041896853815854444840444253302767198698173],
  omittedModelBadPrimes=[], index=262144, d0Coords=[1,0,1,0,0,0],
  minimalS={size:49,rank:43,kerDim:6,…}`.
  **Quote `kerDimUpper=7`, never bare `kerDim=6`** (iso completion;
  provenance flags say so explicitly). Slack is not an export field;
  if the merged instance wants it, it is a *derived* field
  (`threshold − kerDimUpper = 9`) labelled derived — do not write
  `slack=10` (threshold − kerDim) anywhere.
- Absent (→ null + "not in export" status): `schema, clgpOrder,
  clgpCyc, fuCount, slack, gate, Md0ok, kerEqD0, kernelCertOk`
  (kernelCert object itself is present; its Ok flag is not — do not
  infer `kernelCertOk=1` from verifier PASS). No `certifyLog` either.
- σ/cond1: `prime=2, localDim=39, complete=true, rankAug=39,
  ambientCandidateRank=39, kerSigmaDim=0, cond1=true,
  d0Coords=[1,0,1,0,0,0]` (length 6 = kerDim, unlike t6/t8 `[1]` —
  fold as-is; σ is wrt the full kernel basis here),
  `sigmaD0=[0×23,1,0,1,0,0,1,1,0,0,1,1,0,0,0,0,1]` (length 39; generator
  copies exact vector from hashed export), `g0PairVecEqual=true,
  nCandCols=169`, testLabels `ambient_a0…a28, a30, a31, a32, a33, a35,
  a36, a38, a39, a41, a42` (39 labels, skips pinned).
- Certify/GRH: `certifyMode=0, certifyResult=0`; verifier note
  verbatim `GRH-CONDITIONAL (mode=0, result=0)`; RESULT line `GRH=1`;
  provenance: "class/units GRH-CONDITIONAL (bnfinit; bnfcertify never
  run at C19, full certify at deg 37 is not a plan)". Fold
  `grh.conditional=true` with that status — C19 must never be quoted
  at t6/t8 (certified) strength. GRH removal route is δ≤slack, not
  certify (per `lts_cond2_foldin.md` §4 discipline; do not silently
  extend certify caps).
- Verifier: `PASS, errors=0, warnings=4, VERIFY_EXIT:0`, families
  `point=27, quadpair=2, divpoly=14, iso=1`, all four warnings
  verbatim: (i) "class/units GRH-CONDITIONAL: dim Sel conclusion stays
  conditional"; (ii) fieldDisc large-cofactor (as t8); (iii) "2
  quadpair + 14 divpoly witness(es): … beta in Im delta_v not
  independently rechecked"; (iv) "1 iso witness(es):
  maximal-isotropic completion, ALGEBRAIC-B2a; quote
  kerDimUpper=kerDim+isoUsed, not bare kerDim".
- Theory values: `selmerDim=6, fakeDim=6, kerPsiDim=0, rankBound=6`,
  GRH-conditional via Cl_S[2]=0 (B2b) per provenance flags;
  `curveRank=null`.

## 3. Remaining nulls / blockers (by kind, do not collapse)

**Owed — evidence does not exist yet (all three curves):**
`stollSigma.cond2` (no `stoll_q` export/log, no vacuity screen;
Branch A pilot is t6/t8 per `drafts/branchA_cond2_rollout.md`, C19
halving was pre-registered N=230/240 in `lts_cond2_foldin.md` §4 —
neither has landed); `theoryObligations.{B1,B2a,B2b,B3,S1a}` (plus S1b
analogue if/when cond2 lands); `gateCert3.{row,gateValue,shape,
vanishes}`; `leanInstance` and `leanFiniteLayer` (no Lean transcription
of t6/t8/C19 σ/kernel data exists — the cond2 bridge v3 covers C7/C13
only, pending audit); `imports.candidateUnion` (specific Mathlib only);
`measurement.{totalLines,totalBytes,decideCountByKind,
checkWallTimeRepoPin,peakMemoryRepoPin}`; quadpair/divpoly
β ∈ Im δ_v independent recheck (verifier warnings: t6 3, t8 6,
C19 2+14 witnesses); kernel-vector identification beyond D0
(`kerEqD0=0` at t6/t8 with kerDim=3 — the other two kernel vectors are
unidentified, not absent; C19 `kerEqD0` not recorded at all).

**Owed — C19 only:** GRH removal (δ≤slack route; certify is explicitly
not a plan at degree 37); iso-row discharge or permanent
`kerDimUpper=7` quoting; fieldDisc cofactor/ramified-support check
(also t8, warning (i) — owed as a check, even though
`omittedModelBadPrimes=[]`).

**Deliberate by-reference nulls:** `stollSigma.testCoeffs`,
`sigmaMatrix`, pairing matrices, `kernelCert.*`, `localMatrix`,
`localWitnesses`, `localRowsFast` Gram/coords (t6/t8) — all in the
hashed exports; flip only via generator with assertions. Note C19
`localRowsFast` has only `{mode,coordDims,setupMs,nfhilbertCalls,
places,flags}` (no gram/coordGens/betaCoords keys) — a merged schema
requiring those keys would falsify C19; keep per-curve shape explicit,
same lesson as C7's no-qSet cond2.

**Not-recorded nulls (must not read as owed/conditional):** t6/t8
`certify.logExit` (no EXIT line in certify logs), `grh.selmerRunGRH`
(no GRH flag in v2 exports; null ≠ conditional — contrast C19
`GRH=1`), t6 `minimalS`, C19 absent-field list in §2, C19 script-hash
verifier coverage (exporter-asserted only). Each keeps its status
sibling through the merge.

## 4. Merge procedure / acceptance tests (extends lts_cond2_foldin §5)

1. Generator asserts: export sha256 = verify-log line (all three);
   script sha256 = verify-log line (t6/t8 only; C19 asserted against
   in-export provenance and labelled weaker); `cond2` still null ×3;
   `otherCurvesCond2` still null with refreshed status; testLabels
   pinned per curve incl. skips and t6's `one_plus_pi2_pow_2`;
   warnings verbatim with counts 1/2/4; C19 quoted via
   `kerDimUpper=7` and `grh.conditional=true`, absent fields null;
   t6 `slack=0, depUsed=1` preserved; no GRH/iso/provenance label
   upgrades in transit.
2. Precedence: these exports > any older fast-log numbers for
   t6/t8/C19 header fields (e.g. memory/status-sheet kerDims agree —
   t6=3, t8=3, C19=6/upper 7 — but the hashed export is now the
   citable source); `lts_cond2_foldin.md` §3 C7/C13 shapes unchanged.
3. Any future cond2 landing for t6/t8/C19 arrives as its own
   `stoll_q` export + verifier PASS + mutation tests, folded as a new
   dated field — never by flipping these nulls in place without the
   new source hash. Lean rechecks serialized main-agent only.
4. Status/docs fold on main agent's md pass; this note does not do it.

## 5. What this does not do

H2 remains open. t6/t8 can now be cited as schema-v2 verifier-PASS with
certified class/units and cond1 (t6 at slack 0), C19 as verifier-PASS
GRH-conditional with kerDimUpper=7 — none is closed: cond2, theory
bridges, GateCert3, Lean instance owed for all three, GRH owed for
C19. No R3 slot spent, nothing committed/pushed/submitted without
Jason approval.

## Friction footer

- Trouble: the three exports look like one family ("v2", verifier
  PASS) but differ in exactly the load-bearing ways — C19 has no
  schema name, no gate/slack/clgp fields, GRH-conditional, isoUsed=1,
  a 6-vector σ d0Coords, and a verify log that doesn't hash its
  script; t6 sits at slack=0 with depUsed=1 and a non-ambient test
  label; warning counts are 1/2/4 with non-overlapping content. A
  merger templating from t4/t5 (or from t6) would backfill C19 fields,
  quote bare kerDim=6, drop the fieldDisc/iso warnings, and read
  cond1+PASS as near-closure.
- Rule: LTS fold-in briefs state per-curve schema strength, absent
  fields, warning count+text, and which hashes the verify log actually
  covers; derived values (C19 slack) are labelled derived; cond2
  nulls refresh status text only until a hashed `stoll_q` export
  lands.
- Expected effect: t6/t8/C19 citable at their true strengths
  (certified/certified/GRH-conditional) with cond2/theory/GRH
  obligations visibly owed rather than upgraded by packaging.
