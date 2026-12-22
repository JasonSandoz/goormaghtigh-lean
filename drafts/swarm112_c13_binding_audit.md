# swarm112 — C13 enlarged span 2/2: verifier-package / binding audit

Scope honoured: light audit only. No git, no Lean, no GHA, no verifier
re-run (re-running swarm105 would overwrite its artefact); only this
file written. Static reads + hash/JSON/literal inspection via
`python3 -u` (timeout ≤300).

## Verdict (two parts — do not collapse)

1. **Core claim: YES, independently verified, comparable to t15/t18.**
   C13 enlarged span 2/2 is not producer-self-checked. It is slice
   `"13"` of `drafts/swarm105_orbit_cond2_verify.py` + `.json`, the
   same independent verifier that covers t15 span 5/5 and that the
   swarm112 t18 verifier copied as its independence pattern. No new
   mathematical verifier is owed for the span/coords claim itself.
2. **Artefact package: NO, not comparable to current t15/t18.**
   t15 has since gained its binding addendum
   (`swarm112_t15_enlarged_binding_verify.{py,json,log}`, 33/33
   mutations, `lean_binding=1`, preserved RESULT/EXIT:0 log, verdict
   block) and t18 ships all of that in one package
   (`swarm112_t18_enlarged_independent_verify.{py,json,log}`, 136/136).
   C13 has none of the binding layer: no `lean_binding`, no preserved
   accepting log, no `inputs`/`independence`/`verdict` block. That
   layer is owed as a small addendum (spec in §3), not a
   re-verification. C13 is now the only enlarged full-span slice
   (C13 2/2, t15 5/5, t18 11/11) without it.

Ceilings unchanged throughout: `tag=im_eq_pi2Gamma_enlarged, GRH=1,
certifyResult=0, isoUsed=0, omittedModelBadPrimes=[269],
Stage-1 not true-annihilator, q_computed=0, delta_paid=0, closes=0`.
Nothing here closes C13; the `[269]` completeness debt stands (if its
discharge finds dim Sel = 3, this verdict is void until recomputed).

## 1. What exists for C13 (verified statically this run)

| artefact | identity |
|---|---|
| `drafts/swarm105_orbit_cond2_verify.py` | 42,583 B, sha256 `5b123233684fe89ceaab8b9a32dd9aba2891914d73dbbe167031c8456981f291` |
| `drafts/swarm105_orbit_cond2_verify.json` | 38,290 B, sha256 `fc476b7bc7dbe25ff08b2fbafa4d11556e35e016e1d72edfb20bb132fa2b87c9`, schema `swarm105_orbit_cond2_verify/v1` |
| `drafts/c13_selmer_export.json` (pinned input) | 80,645 B, sha256 `b7140d9146aeb5c4212e2a4f5d2faf2af98e95d38ef09ae69006192fafd5967e` = artefact slice-13 `export_sha256` ✓ |
| producer `drafts/orbit_cond2.py` | 11,713 B, sha256 `1775a3f2d07813fd60d635c29e773a7d4d6382dd3dbe2d75c4f2f120a348d90f` (not hash-pinned inside swarm105 — see §2) |
| Lean bridge (current) `drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean` | 1,157,405 B, sha256 `afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99466fbce8c6d7e` |

Slice `"13"`: branch B, `kerDim=2`, `local_dim=27`,
`sigma_shape=[27,2]`, `pairing_shape=[27,45]`, basis `D0,D5` with
coords `D0=[1,1]`, `D5=[1,0]`; non-basis orbit coords recomputed too
(`D23=[1,1]`, `D25=[0,1]` — note D23 collides with D0's coords, the
swap trap below), `span_enlarged=2`,
`cond1_enlarged=cond2_vacuous_enlarged=pi2_eq_im_sigma=1`,
`|pi2|=|im_sigma|=4`,
`pi2_sha256=im_sigma_sha256=
58a1840868d165dcb78c6b47db992480f91a05dd789f9bb3bbb7bfd3d023b900`
(canonicalisation: sha256 of newline-joined sorted 0/1 strings —
reproduced on the artefact enumeration this run ✓),
`extra_old_Gamma_D0=2` (old `pi2(<D0>)` has 2 of the 4 vectors),
labels `{GRH:1, certifyResult:0, isoUsed:0,
omittedModelBadPrimes:[269], q_computed:0,
tag:im_eq_pi2Gamma_enlarged}`, top-level
`C13_omitted269_debt=1`. (`amb_dim=45`, `ker_aamb_dim=18` are ambient
dimensions, not coord ambiguity; uniqueness/ambiguity-dim-0 is
asserted by the verifier's checks.)

Independence, as strong as t15/t18 core: stdlib-only imports
(`ast,copy,fractions,hashlib,json,os,sys` — identical set to the t18
verifier), AST guard asserting `orbit_coords`/`orbit_cond2` neither
imported nor in `sys.modules`, disjoint implementations
(Möbius-product `Phi_d` vs producer recursion; own dyadic local log
in `R2/8R2`, `pi=z^13/2`; F2 bitmask algebra vs producer list RREF),
all 4 coords (D0 + orbit D5,D23,D25) recomputed from the
sha256-pinned Selmer export, D0 calibration, local-log self-tests,
relations A/B, `ker(sigma)=0`, `sigmaMatrix == P*kernelBasis`.
Mutations: 46 total, **20 at C13** (coord bit-flips incl. non-basis
D23, both basis drops, kerDim ±1, D5↔D23 coord swap,
certify/iso/GRH/omitted/tag/q flips, sigmaD0/export-hash/pi2-hash/
pi2-size/span/extra_old tampering), all rejected by the same checker
that accepts the claim. Acceptance on record:
`swarm107_enlarged_generator_result.md` quotes
`swarm105… EXIT:0, mutations 46/46` with the artefact hash above.
No Mumford lane is owed at C13 (basis is D0 + orbit divisor D5,
`phi(5)=4 < g=12`); t18's Mumford exactness section has no C13
analogue.

Static Lean-literal spot-check this run (audit only, not a preserved
verifier): in `swarm111_…_t18.lean`, `gammaCoords13Enlarged`
(`[[1,1],[1,0]]`), `sigmaCols13` (= transpose of Selmer
`stollSigma.sigmaMatrix`, 27×2), `sigmaD0_13` (= artefact/Selmer
`sigmaD0`), `pi2Gamma13Enlarged` and `imSigma13` (each 4×27, equal
as sets and row-for-row to artefact `pi2_enlarged`/`im_sigma`,
hashing to `58a18408…b900`) all match exactly; F2 check
`sigma(gammaCoords)` spans `pi2` with first row `sigmaD0`; old
`pi2Gamma13 = {0, sigmaD0}`. So the gap is artefact-formal, with no
numeric mismatch found — but a spot-check in an audit file is not a
binding artefact, exactly as at t15 before its addendum.

## 2. Gaps vs the t15/t18 standard

Standard now = verifier `.py` + artefact `.json` with top-level
`{schema, verifier, inputs, labels, independence, slices, mutations,
mutations_rejected, verdict}` incl. per-slice `lean_binding`, +
preserved accepting `.log` ending RESULT/EXIT:0 (t15:
`swarm112_t15_enlarged_binding_verify.*`, schema `…/v1`, 33
mutations; t18: `swarm112_t18_enlarged_independent_verify.*`, 136
mutations). Against that bar, C13 lacks:

1. **Lean-literal binding (the substantive gap).** swarm105 emits no
   `lean_binding` and predates the enlarged bridge; the C13 literals
   (`gammaCoords13Enlarged`, `sigmaCols13`, `sigmaD0_13`,
   `pi2Gamma13Enlarged`, `imSigma13`, in both
   `swarm107_h2_stoll_cond2_bridge_enlarged.lean`
   `de60d0e1…6389` and current `swarm111_…_t18.lean` `afa12638…c6d7e`)
   are covered only by generator `--check`/preflight
   self-consistency plus this audit's spot-check — no independent
   artefact binds verified coords to the Lean literals. Repo-wide,
   `lean_binding` occurs only in the t15/t18 packages and their specs;
   no `*c13*enlarged*` / `*c13*binding*` file exists.
2. **No preserved accepting log.** `swarm105_orbit_cond2_verify.log`
   does not exist; RESULT/EXIT:0 survives only as a quotation in
   swarm107's result file. t15/t18 preserve their logs as artefacts.
3. **No `inputs`/`independence`/`verdict` block.** Artefact top level
   is `{claim_source, imports_orbit_coords_or_cond2:0, labels,
   mutations, mutations_rejected, producer, schema, slices}` — no
   `independent_verifier_owed:0` verdict, no pinned hash of producer
   `orbit_cond2.py` or claim source
   `swarm103_orbit_cond2_integration.md`, no Lean pin. (Slice sharing
   with t15, mutations split 20/26, is cosmetic; listed only so
   nobody quotes "46 mutations at C13".)
4. **Write discipline.** swarm105 writes its JSON directly, not
   atomically (tmp+rename, only on full pass) as the t18 spec
   requires and the t15 addendum follows.
5. **C13-specific labelling risk the addendum must pin, which t15
   did not have:** `omittedModelBadPrimes=[269]` (not `[]`), and the
   enlarged row coexists with the landed C13 `q_computed` row /
   `qSet13` in the same bridge file — the binding must refuse any
   `qSet`/`Y` leakage into the enlarged claim and must not be read
   as deciding the C13 primary row (main's decision, still owed per
   bridge header).

## 3. Owed addendum — spec (binding layer only, no new math)

Do **not** rewrite the swarm105 recomputation (a copy would be
common-mode with it and add no independence). Mirror
`swarm112_t15_enlarged_binding_verify.py` at slice 13; owed is one
small binding verifier whose chain — swarm105 math independence +
addendum Lean binding — is then comparable to t15/t18:

- Produce `drafts/swarm112_c13_enlarged_binding_verify.py`
  (stdlib only, light), `.json` (schema
  `swarm112_c13_enlarged_binding_verify/v1`), `.log` (accepting run,
  RESULT + EXIT:0 last). Atomic JSON write, only on full pass;
  labelled refusal + EXIT≠0 + no artefact on any failure.
- Hash-pin and refuse on mismatch, before any check:
  `swarm105_orbit_cond2_verify.py` `5b123233…f291`,
  `swarm105_orbit_cond2_verify.json` `fc476b7b…c9`,
  `c13_selmer_export.json` `b7140d91…5967e`, producer
  `orbit_cond2.py` `1775a3f2…8d90f`, and the Lean file being bound
  (state which: `swarm111_…_t18.lean` `afa12638…c6d7e` if that is
  the dispatch candidate; re-pin if the bridge moves — never edit a
  pin to make it pass).
- Checks: artefact schema/labels/ceilings exactly as §1 (GRH=1,
  q_computed=0, tag, omitted=`[269]`, certify/iso=0,
  `C13_omitted269_debt=1`; any `qSet`/`Y` key anywhere in the
  enlarged claim = refuse); slice-13 basis/coords/span/pi2-hash as
  §1; Lean literals parsed statically (no Lean run):
  `gammaCoords13Enlarged` = `[[1,1],[1,0]]` in basis order D0,D5
  (order matters: D23's coords `[1,1]` must not be substitutable
  for D0), `sigmaCols13` = transpose of Selmer `sigmaMatrix`
  (27×2), `sigmaD0_13` = artefact/Selmer `sigmaD0`,
  `pi2Gamma13Enlarged` and `imSigma13` each 4 rows, as sets equal
  to artefact `pi2_enlarged`/`im_sigma` and hashing to
  `58a18408…b900` under swarm105's canonicalisation (reproduce the
  hash on the artefact enumeration first, then compare — t18 spec
  pattern); F2: `sigma(gammaCoords)` spans pi2, first mapped row =
  `sigmaD0`; negative controls `|pi2(<D0>)|=2`, `extra_old=2`, and
  old `pi2Gamma13 = {0, sigmaD0}` ≠ enlarged (guards the
  old/enlarged def-name confusion).
- Mutations (same checker accepts truth, rejects all; floor 24):
  bit-flip each gamma row, gamma reorder (D0↔D5), D0-row replaced
  by D23 coords is *not* a mutation (identical `[1,1]`) — instead
  basis-label swap D5↔D23 in the claim, sigmaCols/sigmaD0
  bit-flips, pi2/im row drop/duplicate/bit-flip, artefact pi2
  bit-flip, Selmer sigmaMatrix bit-flip, label flips
  (GRH/certify/iso/omitted `[269]`→`[]`/tag/q_computed), each
  input-hash flip. Emit `mutations:[{id,label,rejected:1}]`.
- Output top level exactly `{schema, verifier, inputs, labels,
  independence, slices:{"13":{…lean_binding:{gamma_rows:2,
  sigma_cols:2, pi2_rows:4, im_rows:4, all_equal:1}}}, mutations,
  mutations_rejected, verdict:{independent_verifier_owed:0,
  quotable_tag:im_eq_pi2Gamma_enlarged, GRH:1,
  stage1_not_true_ann:1, omitted269_debt:1, closes:0,
  delta_paid:0}}`; enumerations not re-emitted (hashes+sizes only).
  `independence` must state honestly
  `{math_verifier:"drafts/swarm105_orbit_cond2_verify.py",
  imports_producer:0, binding_only:1}` — it binds, it does not
  re-derive coords.
- Acceptance RESULT shape:
  `RESULT swarm112_c13_enlarged_binding_verify span=2/2
  basis=D0,D5 pi2=4 im_sigma=4 pi2_eq_im=1 lean_binding=1
  mutations=N/N GRH=1 stage1=1 omitted269=1 q_computed=0
  delta_paid=0 closes=0 EXIT:0`, quotable only jointly with
  swarm105 EXIT:0 and the Lean EXIT:0 + axioms gate.

Until the addendum lands, quotable form for C13 is: "span 2/2
independently verified (swarm105, 20 C13 mutations, GRH=1, [269]
debt, Stage-1, q_computed=0); Lean-literal binding covered by
generator --check/preflight + swarm112 audit spot-check only,
binding-verifier addendum owed."

RESULT swarm112_c13_binding_audit c13_span=2/2 independent_verifier_exists=1 core_comparable_to_t15_t18=1 package_comparable=0 verifier=swarm105_orbit_cond2_verify mutations_c13=20 lean_binding=0 log_preserved=0 verdict_block=0 lean_literals_spotcheck_match=1 owed=binding_addendum_spec_section3 GRH=1 stage1=1 omitted269=1 q_computed=0 delta_paid=0 closes=0 EXIT:0

Friction footer: C13 was left behind by a standard it helped set —
t15's audit produced a t15-only addendum, so the shared swarm105
artefact's other slice silently stayed package-incomparable while
its literals already matched. Rule: when a binding addendum is
specced for one slice of a shared verifier artefact, spec/land it
for every slice of that artefact in the same round, or record the
remaining slices as explicitly owed in the addendum's RESULT.
Measure: no enlarged full-span slice quoted without `lean_binding`
+ preserved log, or an owed-addendum line naming it.
