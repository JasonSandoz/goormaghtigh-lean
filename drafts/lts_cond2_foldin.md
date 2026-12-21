# LTS cond2 fold-in — `lts_t45_cond2_update.json` + cond2 bridge v3

Date: 2026-12-19 (swarm9 7/10). Scope: how the two newest cond2-adjacent
artifacts fold into the LTS instance data, and what stays null/blocked.
No Lean check, git, or heavy CAS was run for this note; nothing is
committed, pushed, or submitted. This note edits no JSON — it is the
fold-in spec for whoever (main agent / generator owner) does the merge.

## 0. Naming disambiguation (read first — three different "v"s)

- **schema-v2** = the t4/t5 Selmer exports
  (`drafts/t{4,5}_selmer_fast_v2.json`) recorded by
  `drafts/lts_t45_cond2_update.json`. Despite that filename, it supplies
  **no cond2 for t4/t5** (`cond2Summary.t4 = cond2Summary.t5 = null`,
  `curves.t{4,5}.stollSigma.cond2 = null`).
- **cond2 bridge v3** = `drafts/check_20261219_cond2_bridge_v3.log`:
  `EXIT:0`, `elapsed_seconds: 1`, on `drafts/h2_stoll_cond2_bridge.lean`
  (C7/C13 finite layer), superseding v1/v2 `EXIT:1`
  (`OfNat ℕ 0` synthesis + non-reducing `decide`s; fixed via
  constructor-pattern `allCoeffs` + `decide +kernel`, no imports).
  Per `drafts/status_2217.md` this is **pending audit** — not yet a
  landed transcription claim.
- Not either: `stoll_halving.py v4` (the halving code behind the
  C7/C13 `stoll_q` exports) and `Cond2Evidence` "V3" in
  `drafts/gatecert3_theory_next.md` (the two-constructor evidence
  shape). Do not let a bare "v3" in a brief merge these.

## 1. What exists to fold into

There is no single merged LTS instance file yet; there are four
instance/update JSONs, each with the same null convention (owed /
unverified / not-in-source = `null` + sibling status note; a null is
never zero, proved, or discharged):

| File | Covers | State |
|---|---|---|
| `drafts/lts_c7_instance.json` | C7 calibration skeleton | cond2 `"vacuous"`; pre-v2 export |
| `drafts/lts_t45_instance.json` | t4/t5 skeletons | largely null; superseded in part (below) |
| `drafts/lts_cond2_instance.json` | C7/C13 cond2 only | `otherCurvesCond2 = null` |
| `drafts/lts_t45_cond2_update.json` | t4/t5 delta | schema-v2 PASS + certify; cond2 still null |

Fold-in is therefore an **overlay with precedence**, not an edit of the
skeletons in place: the update file itself says it "supersedes
`drafts/lts_t45_instance.json` t{4,5} skeleton fields named below; that
file is not edited by this update", and likewise it is a delta to the
`otherCurvesCond2` null in `drafts/lts_cond2_instance.json` — a delta
that, for cond2 proper, changes nothing (still null, now with a dated
reason). Keep that discipline in the merged instance: every field
carries its source file + hash/log, and superseded skeleton values are
retained or explicitly tombstoned, never silently overwritten.

## 2. Fold-in A: `lts_t45_cond2_update.json` → t4/t5 instance

### 2.1 Fields that flip from skeleton-null to populated

For both t4 (degree 7, genus 3) and t5 (degree 9, genus 4), zone3:

- **Export pointer**: `onDiskExport.path`
  `drafts/t4_selmer_fast_v2.json` (sha256
  `1309dc2c…27fd245c`, schema `t4-selmer-fast-v2`, script
  `drafts/t4_selmer_fast_v2.gp`) and `drafts/t5_selmer_fast_v2.json`
  (sha256 `b4ff5c38…73bb301`, schema `t5-selmer-fast-v2`, script
  `drafts/t5_selmer_fast_v2.gp`). Transcription rule carried verbatim:
  generator only — matrices/coeffs/witnesses are **not** hand-copied;
  the hashed v2 export is the source. (This is why
  `stollSigma.testCoeffs` stays `null` in the update: deliberate
  by-reference null, §4.)
- **Selmer header**: t4 `ambientDim=14, matrixRank=13, kerDim=1,
  kerDimUpper=1, slack=0, gate=PASS_threshold, Md0ok=1, kerEqD0=1,
  isoUsed=0, depUsed=0, clgpOrder=1, descentPrimes=[2,3,23,282809]`;
  t5 `ambientDim=15, matrixRank=13, kerDim=2, kerDimUpper=2, slack=0,
  gate=PASS_threshold, Md0ok=1, kerEqD0=0, isoUsed=0, depUsed=0,
  clgpOrder=1, descentPrimes=[2,3,16739804569]`. Model-bad primes
  clean on both (`omittedModelBadPrimes=[]`; the swarm7 `-1` sentinel
  blocker is gone). `provenanceFlags` string folds in whole — it is
  where the THEORY-BRIDGE labels live (pairing rows B2a,
  `fake=true/kerPsiDim=0` B2b, `rankBound` B3, σ-pairing B2a/S1a).
- **σ / cond1**: t4 `prime=2, localDim=9, rankAug=9, kerSigmaDim=0,
  cond1=true, d0Coords=[1], sigmaD0=[0,0,0,0,0,0,1,0,1]`, testLabels
  `ambient_a0…a8`; t5 `localDim=11, rankAug=11, kerSigmaDim=0,
  cond1=true, d0Coords=[1], sigmaD0=[0,0,0,0,0,0,0,0,0,1,0]`,
  testLabels `ambient_a0…a7,a9,a10,a11` (note the skipped `a8` — pin
  labels exactly; a re-export permuting/renumbering test elements must
  invalidate the folded vectors, same guard as `testLabels7/13` in the
  cond2 bridge).
- **Certify / GRH**: `certify.mode=2` (full `bnfcertify`, class+units),
  `result=1`, `mergedInExport=true`, result lines
  `RESULT t4_certify mode=full cert=1 clgp=1 fu=3` /
  `RESULT t5_certify mode=full cert=1 clgp=1 fu=4`;
  `grh.bnfcertify=1`. This supersedes the skeleton's
  conditional-pending-merge: class/units GRH is removed **for that
  input**. It is not a leaf discharge.
- **Verifier**: `verdict=PASS, errors=0, exit=0 (VERIFY_EXIT:0)`,
  logs `drafts/t{4,5}_v2_verify.log`, certify-flag note
  `CERTIFIED (mode=2, result=1)` — **and the warning verbatim**
  (t4: 1 quadpair witness, t5: 2; square-in-extension certificate
  exporter-asserted via ideallog/Hensel; verifier recomputed shape +
  norm-square necessary condition + bounded Hensel re-search only;
  β ∈ Im δ_v not independently rechecked). The warning is a field,
  not a footnote: a merged instance that keeps `PASS` and drops the
  warning has silently upgraded the evidence.
- **Exporter theory values, labelled as such**: t4
  `selmerDim=1, fakeDim=1, kerPsiDim=0, rankBound=1`; t5
  `selmerDim=2, fakeDim=2, kerPsiDim=0, rankBound=2` — with their
  status string (B2b/B3 provenance; not proved by the finite verifier
  PASS). `curveRank` stays `null` (`rankBound` is not curve rank).

### 2.2 Fields that do **not** flip

`cond2Summary.t4/t5`, `curves.t{4,5}.stollSigma.cond2`, and everything
under `nullsElsewhere` (§4). In particular: cond1 PASS + nonzero
`sigmaD0` do **not** derive cond2 here, and C7/C13 cond2 must not be
extrapolated to t4/t5 — both stated in the update's `cond2Status`.
No vacuity screen result for t4/t5 is recorded in the update either,
so the merged instance must not record cond2 as `"vacuous"` by
analogy with C7; if a screen is run, it lands as its own dated field
with its criterion (cf. `drafts/cond2_vacuity_screen.md`,
`drafts/branchA_cond2_rollout.md`).

### 2.3 Effect on `lts_cond2_instance.json`

`otherCurvesCond2` remains `null`, but its status note should be
refreshed on fold-in to point at the update: t4/t5 now have
schema-v2 verifier-PASS + certified class/units and cond1, with cond2
explicitly owed; C19 and Branch A t-values still have no `stoll_q`
export/log in scope. Do not replace the null with the t4/t5 objects —
that would read as cond2 data where there is none. The t4/t5 objects
belong in the per-curve instance; the cond2 instance keeps only the
cross-reference.

## 3. Fold-in B: cond2 bridge v3 → C7/C13 cond2 instance

`drafts/lts_cond2_instance.json` currently has, for both C7 and C13:
`cond2=true` (C7 tag `q_computed_validation`, GRH=false, N=[90,100],
export sha256 `b8e14a1b…656f3`; C13 tag `q_computed`, GRH=true,
iso_used=0, N=[170,180], export sha256 `c2b3d040…aa3aa3`), depth 1,
`|Y|=4`, `excluded=[]`, `cond2ExcludedInY=[]`, acceptance all true —
and `leanInstance=null`, `theoryBridge=null`, `verifierRerun=null`.

The v3 bridge (`drafts/h2_stoll_cond2_bridge.lean`, namespace
`GoormaghtighH2StollCond2`, no imports, `decide +kernel` throughout)
is the first candidate to populate a Lean field. Fold it in as a
**new, narrower field**, not by flipping `leanInstance` to a bare
path/true:

```json
"leanFiniteLayer": {
  "file": "drafts/h2_stoll_cond2_bridge.lean",
  "checkLog": "drafts/check_20261219_cond2_bridge_v3.log",
  "checkExit": 0, "checkElapsedSeconds": 1,
  "supersedesCheckLogs": ["…cond2_bridge.log (EXIT:1)",
                          "…cond2_bridge_v2.log (EXIT:1)"],
  "auditStatus": "pending — status_2217: do not overclaim",
  "theorems": { "C7": ["shape_c7","cond1_c7","ker_sigma_c7_trivial",
                        "sigmaD0_c7_eq","cond2_c7_im_eq_pi2Gamma"],
                "C13": ["shape_c13","cond1_c13","ker_sigma_c13_trivial",
                         "sigmaD0_c13_eq","cond2_c13",
                         "cond2_c13_columns_excluded",
                         "im_sigma_c13_enumeration"] }
}
```

Why narrower: (i) the check is pending audit (what exactly v3 states,
axioms, imports, whether the enumeration genuinely evaluates — a 1s
green check on ≤27-bit vectors / ≤4 combos is plausible but must be
confirmed, per `status_2217.md`); (ii) the bridge header itself lists
two pending gates — no independent `stoll_q_verifier.py` PASS +
mutation tests on the landed exports yet (acceptance.overall is
exporter-asserted), and the C13 Selmer verifier FAIL
(`drafts/c13_verify_report.md`) unadjudicated, so C13 rows are
transcribed-but-not-certificate-grade; (iii) it is a standalone finite
layer — `curve_B` in `h2_spectral_bridge_full.lean` is unchanged, and
S1a/S1c identification, S1b (C13), GRH (C13), and Coleman
shape/vanishes remain labelled obligations outside it. Until audit +
gates clear, `leanInstance` stays `null` with its status updated to
point at `leanFiniteLayer`; after they clear, `leanInstance` may cite
the bridge file + v3 log + audit record together — never the log
alone.

Evidence-shape asymmetry must survive the fold (this is the
`Cond2Evidence` two-constructor point): C7's Lean cond2 is
`cond2_c7_im_eq_pi2Gamma` (im σ = π₂(Γ) = {0, σ(D0)}, σ(D0)≠0 —
vacuity route, **no qSet transcribed**, deliberately: wiring the
validation Y-set as the C7 proof would import the S1b obligation
vacuity avoids; `lts_c7_instance.json` already records
`cond2="vacuous"`, and the `q_computed_validation` Y in
`lts_cond2_instance.json` must stay labelled validation-only,
`VALIDATION-ONLY-NOT-C7-GATE`). C13's is `cond2_c13`
(Y ∩ im σ ⊆ π₂(Γ), both σ columns absent from Y) — first real gate
candidate, but GRH-conditional and S1b-owed. A merged schema with a
mandatory `qSet` field for every curve would falsify C7; keep
per-curve evidence shape explicit.

Generator provenance also folds in: the bridge's Bool lists are
generated from `drafts/stoll_q_c{7,13}_export.json` (sigmaCols =
transpose of `sigma.sigmaMatrix`, etc., with pre-emit assertions
recorded in the header) and must regenerate byte-identically — but the
generator script itself was not persisted (disjoint scope). Record
that as an owed field (`generatorScript: null`) until main homes it;
regeneration-from-header-description is not a diff.

## 4. Remaining nulls, by kind (do not collapse these)

**Owed — real blockers, evidence does not exist yet:**

- t4/t5: `stollSigma.cond2` (no `stoll_q` export/log, no recorded
  vacuity screen); `theoryObligations.{B1,B2a,B2b,B3,S1a}`;
  `gateCert3.{row,gateValue,shape,vanishes}`; `leanInstance`;
  `imports.candidateUnion` (specific Mathlib only, never wholesale);
  `measurement.{totalLines,totalBytes,decideCountByKind,
  checkWallTimeRepoPin,peakMemoryRepoPin}` (estimates are not
  measurements); quadpair β ∈ Im δ_v independent recheck (the
  verifier warning); t5 second kernel vector identification
  (`kerEqD0=0`; never label it d3 without D3 descent coords —
  `secondKernelVector` null is *unidentified*, not absent).
- C7/C13 cond2: `theoryBridge` (S1a/S1c both, S1b at C13);
  `verifierRerun` (independent `stoll_q` verifier PASS + mutations);
  C13 Selmer-verifier FAIL adjudication; C13 GRH removal (δ≤slack
  route, not certify — certify caps already hit, do not silently
  extend); `leanInstance` pending §3 audit/gates.
- All other curves: `otherCurvesCond2` — C19 cond2 not run (exporter
  relaunched 23:52 PST, occupies the one heavy-CAS slot; then
  pre-registered N=230/240 halving), Branch A cond2 rollout owed
  (`drafts/branchA_cond2_rollout.md`: pilot t6/t8; export reruns are
  the queue head). No extrapolation from C7/C13.

**Deliberate by-reference nulls — data exists, transcription is the
generator's job:** t4/t5 `stollSigma.testCoeffs` (in hashed v2
exports); C7/C13 `mumfordCoefficients`, `testCoeffs` (in ~100KB+
`stoll_q` exports, referenced by path+sha256); skeleton kernel-cert
matrices/witnesses. These flip only via generator output with
assertions, never hand-copy. Keep the sibling status saying so, or a
future reader will "helpfully" paste them.

**Not-recorded / not-applicable nulls — must not read as owed or
conditional:** t4/t5 `certify.logExit` (certify logs have no EXIT
line; do not fabricate one — selmer-log `EXIT:0` and
`VERIFY_EXIT:0` are separate evidence); `grh.selmerRunGRH` (no
`GRH=1` flag in v2 export/log; null ≠ conditional — contrast C13
`header.grh=true`); `exporterTheoryValues.curveRank` (not in
export/log); C7 `header.iso_used` (unknown in its log — contrast C13
`iso_used=0`; never quote C7 at C13 strength or vice versa);
`header.partition_used` (both curves); `treeSummary[].parent` (roots).
Each needs its status note preserved through the merge; a schema that
strips `*Status` siblings destroys exactly this distinction.

## 5. Merge procedure / acceptance tests

1. Generator (not hand-edit) produces the merged instance from the
   four JSONs + bridge header, asserting: export sha256s match §2/§3;
   t4/t5 `cond2` still null; C7 cond2 shape = vacuous/no-qSet, C13 =
   qSet-inclusion; testLabels pinned per curve; verifier warnings
   present verbatim; every null retains a status sibling; no field
   upgrades GRH/iso/provenance labels in transit.
2. Precedence: update > skeleton for named t4/t5 fields; cond2
   instance > C7 skeleton for C7 q-validation data, C7 skeleton >
   cond2 instance for the vacuity discharge wording. Conflicts fail
   the merge, they do not resolve by file mtime.
3. `leanFiniteLayer` lands with `auditStatus: pending`; flipping
   `leanInstance` non-null requires the audit record + §1 gates
   (stoll_q verifier PASS, C13 FAIL adjudication) cited in-field.
   Lean rechecks, if any, are serialized main-agent only.
4. Status/docs fold (`STATUS.md`/`plan.md`/`README.md`/
   `OBLIGATIONS`/`agents.md`) happens on the main agent's md pass
   from `status_2217.md`; this note does not do it (disjoint scope).

## 6. What this does not do

H2 remains open. Nothing here closes t4/t5 (cond2 + theory bridges +
GateCert3 + Lean instance owed), C7 (theory/Coleman/GateCert3 owed
despite vacuous cond2), or C13 (GRH + S1b + verifier gates owed
despite computed cond2 + v3 finite layer). No R3 slot is spent, no
leaf shape changes, nothing is committed/pushed/submitted without
Jason approval.

## Friction footer

- Trouble: the filename `lts_t45_cond2_update.json` advertises cond2
  it explicitly does not contain, "v3" names three different things
  (§0), and the four instance JSONs overlap (C7 in two files with
  different cond2 shapes; t4/t5 skeleton + update) with precedence
  stated only inside the files — a merger working from filenames or
  mtimes would promote t4/t5 cond2, wire C7's validation Y as its
  gate, or drop the quadpair warning, each silently.
- Rule: LTS fold-in briefs name the exact source files + hashes, the
  precedence order, and which nulls are owed vs by-reference vs
  not-recorded; merged instances keep `*Status` siblings and verbatim
  warnings as fields, and any `leanInstance` flip cites check log +
  audit + gates together, never a bare `EXIT:0`.
- Expected effect: t4/t5 can be cited as schema-v2 verifier-PASS with
  certified class/units and cond1, C7/C13 cond2 finite layer as
  checked-pending-audit, with cond2/theory/GRH obligations still
  visibly owed rather than upgraded by packaging.
