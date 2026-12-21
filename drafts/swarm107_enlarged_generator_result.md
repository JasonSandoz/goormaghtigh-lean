# swarm107 — enlarged-Gamma generator extension (C13 + t15)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA by author.
Spec: `drafts/swarm105_orbit_cond2_lean_bridge_spec.md`. Verifier
discharged on record: `drafts/swarm105_orbit_cond2_verify.py` EXIT:0,
mutations 46/46; its artefact `drafts/swarm105_orbit_cond2_verify.json`
(sha256 `fc476b7bc7dbe25ff08b2fbafa4d11556e35e016e1d72edfb20bb132fa2b87c9`)
is the orbit input. H2 OPEN; `delta_paid=0`, `closes=0`. Quotable
form only: `tag=im_eq_pi2Gamma_enlarged, GRH=1, Stage-1` (+ `[269]`
at C13). Nothing here closes C13 or t15.

## What landed (working tree, uncommitted)

- `drafts/gen_cond2_bridge.py` extended (sha256
  `6057d16258a1ebbf8db16f73f9c392b24f987c3c2760fd3ab498fa69b94351ff`):
  `ENLARGED` registry (exactly C13/t15, tag
  `im_eq_pi2Gamma_enlarged`), `validate_enlarged` /
  `simulate_enlarged` / `enlarged_section`, header rows with §6
  ceilings, CLI flags `--c13-enlarged-selmer/-orbit`,
  `--t15-enlarged-selmer/-orbit`. Basis C13 D0,D5 (coords
  [1,1],[1,0]); t15 D0,D3,D6,D9,D15 (D0=[0,1,1,1,1] read from Selmer
  `d0Coords` and pinned in header; D3=[0,1,1,1,0], D6=[1,0,0,0,0],
  D9=[0,0,0,1,1], D15=[0,0,1,0,0]). Selmer inputs passed in and
  sha256-checked against spec pins (C13 `b7140d91…5967e`, t15
  `ab734961…bbd2c3`), never transcribed pins. Orbit artefact
  cross-checked field-by-field (labels tag/q_computed=0/GRH=1/
  certify=0/iso=0/omitted, basis name/order, basis+non-basis coords,
  families/phi, pairing = sigma*coords, relations A/B, D0
  calibration) and never trusted for span/pi2/im-sigma, which are
  re-derived and simulated theorem-by-theorem before emit.
- Refusals (labelled E1–E5, EXIT≠0, no partial write): supplied
  `--*-enlarged-q`; any `qSet`/`Y`/`cond2_tag=q_computed` field in
  either enlarged input; `q_computed≠0`; tag/slice outside table
  (t16 refused); GRH/certify/iso/omitted/kerDim/kerSigmaDim label
  flips; basis name/order/coords drift; non-basis promotion
  (D23/D25, D27/D29/D30); span not full; pi2≠im-sigma; artefact
  enumeration drop/duplicate/old-pi2(<D0>) substitution; wrong
  sha256; enlarged-only emit; C13 reuse without the q row.
- Fixed names emitted: `gammaCoords13Enlarged`,
  `pi2Gamma13Enlarged`, `imSigma13`, `gammaCoords15Enlarged`,
  `pi2Gamma15Enlarged`, `imSigma15`, new `sigmaCols15`/`sigmaD0_15`/
  `zero31`; theorems `shape_{c13,t15}_enlarged`,
  `span_gamma_{c13,t15}_enlarged_eq_univ`,
  `cond1_{c13,t15}_enlarged`,
  `cond2_{c13,t15}_im_eq_pi2Gamma_enlarged`, all `decide +kernel`.
  C13 reuses existing `sigmaCols13`/`sigmaD0_13`/`zero27`
  (render asserts byte-equality with the landed row); zero
  duplicated defs (uniq -d over def/theorem names: empty). No
  enlarged q-set def, no testLabels analogue; `qSet` occurs in the
  enlarged sections zero times (header refusal text only).
- Staging emit (bridge header NOT edited in place — main promotes):
  `drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean`, sha256
  `de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389`,
  1748 lines vs landed 1497. Diff vs landed bridge: 252 added lines,
  1 removed line (header title line, enlarged rows appended);
  existing 11-curve rows byte-unchanged, C13 `cond2_c13` q row
  untouched and still primary.
- `drafts/swarm107_enlarged_mutations.py`: mutation gate.

## Gates run (light Python, EXIT:0 each)

1. Regression: canonical command (docstring inputs) `--check`
   against landed bridge — PASS byte-identical,
   sha256 `0bc6d5d3…279a` (pre- and post-extension).
2. Staging emit canonical + `--c13-enlarged-selmer
   drafts/c13_selmer_export.json --c13-enlarged-orbit
   drafts/swarm105_orbit_cond2_verify.json --t15-enlarged-selmer
   drafts/t15_selmer_fast_v3.json --t15-enlarged-orbit
   drafts/swarm105_orbit_cond2_verify.json --out
   drafts/swarm107_h2_stoll_cond2_bridge_enlarged.lean` — emitted,
   C13-enlarged |pi2|=|im|=4, t15-enlarged |pi2|=|im|=32,
   q_computed=0.
3. `--check` same inputs vs staging — PASS byte-identical.
4. `python3 drafts/swarm107_enlarged_mutations.py` — rejected
   51/51 labelled mutations + CLI q refusal + unknown-slice refusal
   + reuse gate, EXIT:0.

## Serialized Lean acceptance (main agent only, exact)

Promote by regenerating (not hand-copying), then check + axioms:

```sh
cd ~/workspace/goormaghtigh-lean
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json \
  --t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json \
  --t10 drafts/stoll_q_t10_export.json --t10-selmer drafts/t10_selmer_fast_v3.json \
  --t11 drafts/stoll_q_t11_export.json --t11-selmer drafts/t11_selmer_fast_v3.json \
  --t4-selmer drafts/t4_selmer_fast_v3.json \
  --c13-enlarged-selmer drafts/c13_selmer_export.json \
  --c13-enlarged-orbit drafts/swarm105_orbit_cond2_verify.json \
  --t15-enlarged-selmer drafts/t15_selmer_fast_v3.json \
  --t15-enlarged-orbit drafts/swarm105_orbit_cond2_verify.json \
  --out drafts/h2_stoll_cond2_bridge.lean
# expect sha256 de60d0e1b47f36d5e0e2cf54e51209023de502da88dafd7fc3c71f03b06d6389
sha256sum drafts/h2_stoll_cond2_bridge.lean \
  | tee drafts/check_20261221_cond2_bridge_enlarged.log
timeout 600 lean drafts/h2_stoll_cond2_bridge.lean \
  >> drafts/check_20261221_cond2_bridge_enlarged.log 2>&1; echo EXIT:$?
cp drafts/h2_stoll_cond2_bridge.lean drafts/cond2_enlarged_axioms_scratch.lean
cat >> drafts/cond2_enlarged_axioms_scratch.lean <<'LEAN'
#print axioms GoormaghtighH2StollCond2.shape_c13_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_c13_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_c13_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_c13_im_eq_pi2Gamma_enlarged
#print axioms GoormaghtighH2StollCond2.shape_t15_enlarged
#print axioms GoormaghtighH2StollCond2.span_gamma_t15_enlarged_eq_univ
#print axioms GoormaghtighH2StollCond2.cond1_t15_enlarged
#print axioms GoormaghtighH2StollCond2.cond2_t15_im_eq_pi2Gamma_enlarged
LEAN
timeout 600 lean drafts/cond2_enlarged_axioms_scratch.lean \
  > drafts/check_20261221_cond2_bridge_enlarged_axioms.log 2>&1; echo EXIT:$?
# expect 8x "does not depend on any axioms" (no native_decide, no sorryAx)
```

Only after both EXIT:0: status/queue sheets (t15 halving fork
retired-for-cond2, C13 second route, vacuity-screen headline
superseded dated), S1c basis-only wording (spec §6) into
obligations, main decides C13 primary row. Coleman logs of new
basis generators, delta_class/GRH removal, C13 `[269]` discharge
remain separate owed lanes.

RESULT swarm107_enlarged_generator tag=im_eq_pi2Gamma_enlarged slices=C13,t15 basis_C13=D0,D5 basis_t15=D0,D3,D6,D9,D15 qSet_refused=1 duplicated_defs=0 regression_check=PASS staging_check=PASS mutations=51/51 lean_run=0 bridge_in_place_edited=0 delta_paid=0 closes=0 EXIT:0

Friction footer: spec §1 assumed an orbit artefact shape
(`basis=[{name,d,family,phi,coords}]`) that the discharged verifier
did not emit (basis name list + basis_coords/coords dicts + orbit
dict); generator had to adapt to the real artefact while keeping
every §2 refusal. Smallest fixing rule: a bridge spec that assumes
an artefact shape names the producing script and pins its schema
string, or the verifier slot and generator slot agree the schema
before either is staffed. Measure: next generator slot starts from
a schema string present in both spec and artefact (here
`swarm105_orbit_cond2_verify/v1`, now checked by the generator).
