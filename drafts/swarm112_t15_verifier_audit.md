# swarm112 — t15 enlarged span 5/5: independent-verifier audit

Scope honoured: light audit only. No git, no Lean, no GHA, no verifier
re-run (re-running `swarm105` would overwrite its artefact); only this
file written. Static reads + hash/JSON/AST inspection via `python3 -u`.

## Verdict (two parts — do not collapse)

1. **Core claim: YES, independently verified, comparable to t18.**
   t15 enlarged span 5/5 is not producer-self-checked. It has
   `drafts/swarm105_orbit_cond2_verify.py` + `.json` — in fact the
   independence pattern the swarm112 t18 verifier copied
   (`swarm112_t18_verifier_spec.md` §4 cites it as such). No new
   mathematical verifier is owed for the span/coords claim itself.
2. **Artefact package: NO, not fully comparable to swarm112 t18.**
   swarm105 predates the enlarged Lean bridge, so it carries no
   Lean-literal binding, no preserved accepting log, and no
   `inputs`/`independence`/`verdict` block. That binding layer is
   owed as a small addendum (spec in §3), not a re-verification.

Ceilings unchanged throughout: `tag=im_eq_pi2Gamma_enlarged, GRH=1,
Stage-1 not true-annihilator, q_computed=0, delta_paid=0, closes=0`.
Nothing here closes t15.

## 1. What exists for t15 (verified statically this run)

| artefact | identity |
|---|---|
| `drafts/swarm105_orbit_cond2_verify.py` | 42,583 B, 1,031 lines, sha256 `5b123233684fe89ceaab8b9a32dd9aba2891914d73dbbe167031c8456981f291` |
| `drafts/swarm105_orbit_cond2_verify.json` | 38,290 B, sha256 `fc476b7bc7dbe25ff08b2fbafa4d11556e35e016e1d72edfb20bb132fa2b87c9`, schema `swarm105_orbit_cond2_verify/v1` |
| `drafts/t15_selmer_fast_v3.json` (pinned input) | sha256 `ab73496125d116a0eee7b9d2da5c62e952fbc0bd84cc0cb8538ac112fcbbd2c3` = artefact slice-15 `export_sha256` |
| producer `drafts/orbit_cond2.py` | 11,713 B, sha256 `1775a3f2d07813fd60d635c29e773a7d4d6382dd3dbe2d75c4f2f120a348d90f` (not hash-pinned inside swarm105 — see §2) |

Slice `"15"` in the artefact: branch A, `kerDim=5`, `local_dim=31`,
`sigma_shape=[31,5]`, basis `D0,D3,D6,D9,D15` with coords
`[0,1,1,1,1] / [0,1,1,1,0] / [1,0,0,0,0] / [0,0,0,1,1] / [0,0,1,0,0]`,
`span_enlarged=5`, `cond1_enlarged=cond2_vacuous_enlarged=
pi2_eq_im_sigma=1`, `|pi2|=|im_sigma|=32`,
`pi2_sha256=im_sigma_sha256=
3e60fa456e8ac6581a454e28b79e8bf86c9a0cebca5c308e043b72b29d2004b1`
(canonicalisation: sha256 of newline-joined sorted 0/1 strings,
`enumeration_hash`), `extra_old_Gamma_D0=30`, labels
`{GRH:1, certifyResult:0, isoUsed:0, omittedModelBadPrimes:[],
q_computed:0, tag:im_eq_pi2Gamma_enlarged}`. All 8 coords
(D0 + orbit D3,D6,D9,D15,D27,D29,D30) recomputed, not transcribed
from the producer.

Independence, as strong as t18's core: stdlib-only imports
(`ast,copy,fractions,hashlib,json,os,sys` — identical set to the
t18 verifier), AST guard asserting `orbit_coords`/`orbit_cond2`
neither imported nor in `sys.modules` (lines 95–97), disjoint
implementations (Möbius-product `Phi_d` vs producer recursion;
own dyadic local log in `R2/8R2`, `pi=z^t/2`; F2 bitmask algebra vs
producer list RREF), coords recomputed from the sha256-pinned
Selmer export, D0 calibration, local-log self-tests, relations
A/B, ambiguity dim 0. Mutations: 46 total, **26 at t15** (coord
bit-flips incl. non-basis D27, all 5 basis drops, kerDim ±1, swap,
label/tag/q flips, sigmaD0/hash/size/span/extra_old tampering),
all rejected by the same checker that accepts the claim.
Acceptance on record: `swarm107_enlarged_generator_result.md`
quotes `swarm105… EXIT:0, mutations 46/46` with the artefact hash
above. No Mumford section is needed at t15 (basis is D0 + orbit
divisors only, `phi(d) ≤ 8 < g=14`) — t18's Mumford exactness
lane has no t15 analogue owed.

## 2. Gaps vs the swarm112 t18 package

t18 package = spec (`swarm112_t18_verifier_spec.md`) + verifier
`.py` (69,738 B) + artefact `.json` (41,805 B, schema
`…_independent_verify/v1`, 136 mutations) + accepting `.log`
ending in RESULT/EXIT:0. Against that bar, t15 lacks:

1. **Lean-literal binding (the substantive gap).** swarm105 emits
   no `lean_binding` and never reads a Lean file — it predates
   `swarm107_h2_stoll_cond2_bridge_enlarged.lean` (77 thm, sha256
   `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389`)
   and the current `swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean`
   (81 thm, sha256
   `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e`),
   both of which carry `gammaCoords15Enlarged`, `sigmaCols15`,
   `sigmaD0_15`, `pi2Gamma15Enlarged`, `imSigma15`. Transcription
   into Lean is currently covered only by the generator
   (`gen_cond2_bridge.py --check` byte-identical, 51/51 mutations,
   swarm108 preflight) — generator self-consistency, not an
   independent verifier binding the verified coords to the Lean
   literals. Spot-check this run: `gammaCoords15Enlarged` rows in
   both Lean files equal the swarm105 basis coords in basis order
   exactly, so the gap is artefact-formal, with no numeric
   mismatch found; `sigmaCols15`/`pi2`/`im` literals were not
   independently re-bound here.
2. **No preserved accepting log.** `swarm105_orbit_cond2_verify.log`
   does not exist; the RESULT/EXIT:0 survives only as a quotation
   in swarm107's result file. t18 preserves its log as an artefact.
3. **No `inputs`/`independence`/`verdict` block.** Artefact top
   level is `{claim_source, imports_orbit_coords_or_cond2:0,
   labels, mutations, mutations_rejected, producer, schema,
   slices}` — no `independent_verifier_owed:0` verdict, no pinned
   hash of the producer (`orbit_cond2.py`) or of the claim source
   (`swarm103_orbit_cond2_integration.md`, from which the claim
   coords are transcribed in-code), no Lean pin.
4. **Write discipline.** swarm105 writes its JSON directly
   (`open(out_path,'w')`), not atomically (tmp+rename, only on
   full pass) as the t18 spec §1/§3 requires.
5. Slice sharing with C13 (one artefact, mutations split 26/20)
   is cosmetic, not a defect; listed only so nobody quotes
   "46 mutations at t15".

## 3. Owed addendum — spec (binding layer only, no new math)

Do **not** rewrite the swarm105 recomputation (a copy would be
common-mode with it and add no independence). Owed is one small
binding verifier whose chain — swarm105 math independence +
addendum Lean binding — is then comparable to the t18 package:

- Produce `drafts/swarm112_t15_enlarged_binding_verify.py`
  (stdlib only, light), `.json` (schema
  `swarm112_t15_enlarged_binding_verify/v1`), `.log` (accepting
  run, RESULT + EXIT:0 last). Atomic JSON write, only on full
  pass; labelled refusal + EXIT≠0 + no artefact on any failure.
- Hash-pin and refuse on mismatch, before any check:
  `swarm105_orbit_cond2_verify.py` `5b123233…f291`,
  `swarm105_orbit_cond2_verify.json` `fc476b7b…c9`,
  `t15_selmer_fast_v3.json` `ab734961…d2c3`, producer
  `orbit_cond2.py` `1775a3f2…8d90f`, and the Lean file being bound
  (state which: `swarm111_…_t18.lean` `afa12638…c6d7e` if that is
  the dispatch candidate; re-pin if the bridge moves — never edit
  a pin to make it pass).
- Checks: artefact schema/labels/ceilings exactly as §1
  (GRH=1, q_computed=0, tag, omitted=[], certify/iso=0;
  any `qSet`/`Y` key anywhere = refuse); slice-15 basis/coords/
  span/pi2-hash as §1; Lean literals parsed statically (no Lean
  run): `gammaCoords15Enlarged` = 5 basis rows in order,
  `sigmaCols15` = transpose of Selmer `sigmaMatrix` (31×5),
  `sigmaD0_15` = artefact/Selmer `sigmaD0`,
  `pi2Gamma15Enlarged` and `imSigma15` each 32 rows, as sets
  equal to artefact `pi2_enlarged`/`im_sigma` and hashing to
  `3e60fa45…4b1` under swarm105's stated canonicalisation
  (reproduce the hash on the artefact enumeration first, then
  compare — t18 spec §3 pattern); negative control
  `|pi2(<D0>)|=2`, `extra_old=30`.
- Mutations (same checker accepts truth, rejects all; floor 20):
  bit-flip each gamma row, sigmaCols/sigmaD0 bit-flips, pi2/im
  row drop/duplicate/bit-flip, basis reorder, label/tag/q flips,
  each input-hash flip. Emit `mutations:[{id,label,rejected:1}]`.
- Output top level exactly `{schema, verifier, inputs, labels,
  independence, slices:{"15":{…lean_binding:{gamma_rows:5,
  sigma_cols:5, pi2_rows:32, im_rows:32, all_equal:1}}},
  mutations, mutations_rejected, verdict:
  {independent_verifier_owed:0, quotable_tag:
  im_eq_pi2Gamma_enlarged, GRH:1, stage1_not_true_ann:1,
  closes:0, delta_paid:0}}`; enumerations not re-emitted
  (hashes+sizes only). `independence` must state honestly
  `{math_verifier:"drafts/swarm105_orbit_cond2_verify.py",
  imports_producer:0, binding_only:1}` — it binds, it does not
  re-derive coords.
- Acceptance RESULT shape:
  `RESULT swarm112_t15_enlarged_binding_verify span=5/5
  basis=D0,D3,D6,D9,D15 pi2=32 im_sigma=32 pi2_eq_im=1
  lean_binding=1 mutations=N/N GRH=1 stage1=1 q_computed=0
  delta_paid=0 closes=0 EXIT:0`, quotable only jointly with
  swarm105 EXIT:0 and the Lean EXIT:0 + axioms gate.

Until the addendum lands, quotable form for t15 is: "span 5/5
independently verified (swarm105, 26 t15 mutations, GRH=1,
Stage-1, q_computed=0); Lean-literal binding covered by generator
--check/preflight only, binding-verifier addendum owed."

RESULT swarm112_t15_verifier_audit t15_span=5/5 independent_verifier_exists=1 core_comparable_to_t18=1 package_comparable=0 verifier=swarm105_orbit_cond2_verify mutations_t15=26 lean_binding=0 log_preserved=0 verdict_block=0 owed=binding_addendum_spec_section3 GRH=1 stage1=1 q_computed=0 delta_paid=0 closes=0 EXIT:0
Friction footer: t15 looked unverified next to the new t18 package only because its verifier is older, shared with C13, and named for the producer claim (orbit_cond2) rather than the slice — while actually being the pattern t18 copied. Rule: when a new verifier standard lands (spec+py+json+log+lean_binding), audit older slices against the package checklist, not just the math, and record the gap as a binding addendum instead of re-staffing a duplicate verifier. Measure: next slice promoted to the bridge ships with lean_binding + preserved log in its verifier artefact, or an explicit owed-addendum line like §3.
