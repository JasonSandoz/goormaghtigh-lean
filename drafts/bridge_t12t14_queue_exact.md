# Exact main slot: t12/t14 cond2 bridge extension (54 theorems)

H2 swarm47 9/10. Queue sheet only: **no Lean, no git, no CAS, no
commit by author; this file is the only file created.** Source design:
`drafts/bridge_t12t14_gen_design.md` (swarm46 4/10), re-based below on
the actually-landed L1 generator/bridge, read on disk by author.
Main executes this as **one serialized slot**: generator edit →
light-Python staged emits/refusals → diff audit → main-only Lean
check + axiom gate. No subagent runs Lean. Nothing committed,
pushed, or submitted without Jason approval.
`--allow-synthetic` / `--allow-y-missing-pi2` banned throughout.

## 0. Landed L1 state (author-verified on disk; re-verify at slot start)

- `drafts/h2_stoll_cond2_bridge.lean` sha256 =
  `bfa2782d386a9eb171c285093629e5e46380a6987595397ef5d6460ea8a42f13`
  (the given L1 pin `bfa2782d…`), 40 `theorem` lines.
- `drafts/gen_cond2_bridge.py` sha256 =
  `1a1de1127fe355c807485c71448dab4c9367d1b21f5ee77eb182de8995deddea`;
  `ORDER = ["c7","c13","t6","t8","t5","c19","t4"]` (t4 last),
  `CERTIFY_BACKED = {"t5","t6","t8"}`.
- Landed field names differ from the design sketch: provenance pins
  are `expected_certify_mode` / `expected_certify_result` (not an
  `expected_certify` tuple); `claim_note`/`verifier_log`/`enum_nodup`
  do not exist yet and are added in §2. Certify backing gate already
  rekeyed on `CERTIFY_BACKED` (design §2.1 fixed — no fix needed;
  grep-confirm only).
- Frozen t12/t14 inputs (swarm44 §0; any mismatch = stop, re-pin by
  human, do not edit registry to match):
  - t12 q `ea180a414e656d147a348dadd6bc006cef05808541d5f126d7d5a7006b8e40f1`,
    Selmer `b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01`,
    s=7, localDim 25, d0Coords `[0,0,0,1,0,1,0]`, N_pair [1970,1980].
  - t14 q `44ae54628ee412b43aa3d2c1ca1ec646fa4209c4d85b1519a830968c244f1362`,
    Selmer `c98391f18d8e17e0efadddb762c130e90aa94416f91835960955a7a854dc022a`,
    s=6, localDim 29, d0Coords `[0,1,1,0,0,0]`, N_pair [2510,2520].
  - Both: branch A, `q_computed` depth 4, |Y|=4, grh=true,
    disk 4 mod 4, constancy mod 4, kerDim=kerDimUpper=s,
    isoUsed=depUsed=0, certify 0/0, Q-verifier PASS
    (`drafts/stoll_q_t12_prod_v7_verify_20261220.log`,
    `drafts/stoll_q_t14_prod_v7_verify_20261220.log`).

## 1. Pre-flight (before any edit; all must pass or stop)

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/h2_stoll_cond2_bridge.lean drafts/gen_cond2_bridge.py \
  drafts/stoll_q_t12_export.json drafts/t12_selmer_fast_v3.json \
  drafts/stoll_q_t14_export.json drafts/t14_selmer_fast_v3.json
cp drafts/gen_cond2_bridge.py /tmp/gen_cond2_bridge_l1.py
cp drafts/h2_stoll_cond2_bridge.lean /tmp/h2_stoll_cond2_bridge_l1.lean
BASE=(--c7 drafts/stoll_q_c7_export.json
      --c13 drafts/stoll_q_c13_export.json
      --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json
      --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json
      --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json
      --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json)
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" --check \
  --out drafts/h2_stoll_cond2_bridge.lean   # expect PASS, sha bfa2782d…
```

- Confirm the L1 serialized Lean check (40 theorems, incl. C19 s=6
  enumeration length∧Nodup) is on record EXIT:0 within its cap. If
  not on record, main runs it first as its own serialized check
  before editing. If it failed or hit cap: **stop** — the §2
  `enum_nodup` decision below is void; requeue with both `False`
  (design §3 unfired branch). Do not flip flags inside this slot.
- Grep-confirm no `branch == "A"` certify-backing gate survives in
  the generator (design §2.1); if one does, stop and requeue —
  it is not absorbed silently here.

## 2. Generator edits (only `drafts/gen_cond2_bridge.py`)

Decision fired (design §3, C19 s=6 Nodup precedent): **t14
`enum_nodup=True`, t12 `enum_nodup=False`** (s=7, 128 elements).
Pair uniformity is explicitly not a goal.

(a) Registry: insert before `"t4"` (t4 stays last in `CURVES` and
`ORDER`); all three `*_note` fields present (unconditional indexing):

```python
"t12": dict(key="t12", display="t12", suffix="12", infix="t12", t=12,
            branch="A", local_dim=25, expected_ker_dim=7,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=False,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=7,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[1970, 1980],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (25 labels; a22/a25 absent, ends ambient_a26)",
            claim_note="quotable under amended gate, benign sqrt-Newton "
                       "sawtooth (drafts/t12_loss_shift_reconcile.md); "
                       "exact-loss gate NOT met as written",
            verifier_log="drafts/stoll_q_t12_prod_v7_verify_20261220.log"),
"t14": dict(key="t14", display="t14", suffix="14", infix="t14", t=14,
            branch="A", local_dim=29, expected_ker_dim=6,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=True,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=6,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[2510, 2520],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (29 labels; a20/a24/a29/a30 absent, "
                        "ends ambient_a32)",
            claim_note="quotable under benign tolerance; Stage-1 not "
                       "true-annihilator",
            verifier_log="drafts/stoll_q_t14_prod_v7_verify_20261220.log"),
ORDER = ["c7", "c13", "t6", "t8", "t5", "c19", "t12", "t14", "t4"]
```

No `expected_ker_dim_no_iso` (field absent in both Selmer exports;
adding it would refuse on `None`). `expected_n_pair` mandatory:
diag exports on disk must refuse, not pass A1–A6.

(b) Shape `qSet.Nodup` predicate in `shape_theorem`: extend key set
to `CERTIFY_BACKED or key in {"c19","t12","t14"}` (both Y
duplicate-free; conjunct required).
(c) Selmer-mandatory predicate in `main`: same extension —
`--t12`/`--t14` without `--*-selmer` refuses; t4 refuse-first
unchanged. (Spec-flag migration deferred; key-set extension is the
byte-preserving in-slot move.)
(d) `data_section` + `ker_theorem` doc: add one branch keyed on
`spec.get("claim_note")` presence (not curve names):
"GRH-conditional (certify 0/0); <claim_note> (see header gates)".
C13/C19/CERTIFY_BACKED bytes unchanged; neutral fallback retained.
(e) `header_text`: intro GRH line becomes "GRH at C13/C19/t12/t14,
iso row at C19" iff t12/t14 present (churn confined to those
emits); pending gates gain gate 6 = t12, gate 7 = t14 (dynamic
counter; staged single-curve emits show gate 6), each recording:
Q-verifier PASS log (`verifier_log`), GRH=true / certify 0/0 owed,
`claim_note` verbatim, S1a/S1b/S1c + Coleman labelled. Existing
gates 1–5 verbatim; t6/t8 GRH-free and C19 iso sentences must not
cover t12/t14. Evidence-shape suffix: t12/t14 take the existing
`grh` → "; GRH too." branch (no edit needed; verify in diff).
(f) `allCoeffs` doc: add fourth s-generic tier (first coordinate
fastest, s=2 example kept, **no numeric bound**) selected iff
max s > 6 in `render`. Emits with max s ≤ 6 byte-identical.
(g) cond2 section paras in `render`: add t12 para (s=7, 126
non-π₂(Γ) members, `cond2_t12_excluded`) and t14 para (s=6, 62
members, `cond2_t14_excluded`) as separate conditional paras in
ORDER order; do not widen the t6/t8 para.
(h) Enumeration: in `cond2_theorems` non-C13 branch, emit
length∧Nodup iff `spec.get("enum_nodup", True)`, else length only
(t12). Mirror exactly in `simulate` (length always; distinctness
only when flag true). No tactic/`simp` restatement.
(i) Docstring: canonical command gains the two t12/t14 lines;
deterministic-order line becomes "C7, C13, t6, t8, t5, C19, t12,
t14". Nothing else in docstring churns.

Emit shape per curve (unchanged templates): `zero25`/`zero29`,
`sigmaCols12/14`, `sigmaD0_12/14`, `pi2Gamma12/14`, `qSet12/14`
(export order, never sorted/deduped), `testLabels12/14` verbatim;
7 theorems each — `shape_t12`, `cond1_t12`, `ker_sigma_t12_trivial`,
`sigmaD0_t12_eq`, `cond2_t12`, `cond2_t12_excluded`,
`im_sigma_t12_enumeration`, and the t14 analogues — `decide
+kernel`, no imports, no `native_decide`, Bool literals only.

## 3. Staged emits (light Python, /tmp outs; exact counts or stop)

```sh
T12=(--t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json)
T14=(--t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json)
python3 drafts/gen_cond2_bridge.py --t12-selmer drafts/t12_selmer_fast_v3.json
python3 drafts/gen_cond2_bridge.py --t14-selmer drafts/t14_selmer_fast_v3.json
#   selmer-only: s=7/6, d0Coords as §0, iso/dep 0/0, certify 0/0,
#   gates=PASS emitted=nothing
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" --out /tmp/bridge_l1_regress.lean
cmp /tmp/bridge_l1_regress.lean /tmp/h2_stoll_cond2_bridge_l1.lean
#   byte-identical, 40 theorems, warnings=8 (proves §2 churn-free)
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T12[@]}" --out /tmp/bridge_t12.lean
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T14[@]}" --out /tmp/bridge_t14.lean
#   each: 47 theorems, warnings=9 (one RREF span warning), RESULT
#   order ends …C19 t12 / …C19 t14
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T12[@]}" "${T14[@]}" \
  --out drafts/h2_stoll_cond2_bridge.lean
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T12[@]}" "${T14[@]}" \
  --check --out drafts/h2_stoll_cond2_bridge.lean
grep -c '^theorem ' drafts/h2_stoll_cond2_bridge.lean   # 54
```

Combined target: **54 theorems, warnings=10** (8 + 2 RREF; no
grh=null warnings), RESULT order `C7 C13 t6 t8 t5 C19 t12 t14`,
`--check` PASS. Any report quoting 40/8 or 26+14 for the combined
emit is a stale baseline — stop.

Diff audit vs `/tmp/h2_stoll_cond2_bridge_l1.lean` before Lean:
allowed diffs exhaustively (a) header frozen-inputs/gates/evidence
gain t12/t14 lines (gates 6–7, intro GRH list); (b) `allCoeffs`
doc → generic tier; (c) cond2 paras gain t12/t14; (d) new
zero/data/theorem sections. All L1 data sections and 40 theorems
byte-identical and in place. Any other diff = stop, do not
hand-merge.

## 4. Refusal matrix (/tmp mutations only; each exit 1, --out untouched)

- t12/t14 header.grh = null; header.grh = false (relaxation must
  not leak from `CERTIFY_BACKED`).
- Diag exports as q input: `drafts/stoll_q_t12_diag_v7_n5700_retry3_export.json`,
  `drafts/stoll_q_t14_diag_v7_n2800_retry1_export.json`
  (`expected_n_pair` refusal).
- Selmer mutations (re-pin q header sha where the mutation is
  Selmer-side): isoUsed=1, isoUsed=true, depUsed=1,
  kerDimUpper≠7/6, certifyResult=1.
- `--t12` / `--t14` without `--*-selmer`; t6 Selmer fed as
  `--t12-selmer` (sha pin); σ bit-flip; Y truncation and Y
  bit-flip per curve.
- `--t4 <anything>` still gives the selmer-only refusal (ORDER
  insertion didn't break refuse-first).

## 5. Lean slot (main only, serialized, one check at a time)

- Serialized check of `drafts/h2_stoll_cond2_bridge.lean` under
  main's standing cap (do not silently extend); log starts with
  sha256sum of the checked file, records EXIT and wall time.
- Axiom gate over all 54 theorems (`#print axioms` on a /tmp copy,
  bridge file itself untouched): `cond2_t12`, `cond2_t12_excluded`,
  `cond2_t14`, `cond2_t14_excluded` axioms ⊆ {propext};
  shape/cond1/ker/sigmaD0/enumeration none. Red flags
  `sorryAx` / `Lean.ofReduceBool` / `Classical.choice` /
  `Quot.sound` anywhere = stop.
- /tmp mutations must fail: flip a `sigmaCols12` bit ⇒
  `ker_sigma_t12_trivial` or `sigmaD0_t12_eq` fails; append an
  excluded element to a `qSet14` copy ⇒ `cond2_t14` fails.
- On success only: update STATUS/plan/README/OBLIGATIONS/agents.md
  material lines (54 theorems, t12/t14 finite layer, gates 6–7,
  GRH-conditional). No commit/push/submit without Jason approval.

Claim ceiling (verbatim discipline): t12/t14 cond1+cond2 finite
checks Lean-checked, q_computed depth 4, |Y|=4, N=1970/1980 and
2510/2520 stable, constancy mod 4, Q-verifier PASS,
**GRH-conditional** (certify 0/0), t12 amended-gate / t14
benign-tolerance loss wording, S1a/S1b/S1c + Coleman labelled —
neither curve closed, finite layer only.

## Friction footer

- Slowed by: design §1's registry sketch predates landed field
  names (`expected_certify` tuple vs mode/result split) and §3's
  enum-Nodup decision is conditional on an L1 Lean result this
  sheet cannot see — both resolved here by reading the landed
  generator and turning the condition into a §1 pre-flight gate
  rather than a guess.
- Guessed: L1 Lean check is on record EXIT:0 (sha `bfa2782d…`
  given as landed); if it is not, §1 runs it first and the
  t14-Nodup branch may void. Key-set predicate extension chosen
  over design's preferred spec flags for byte-preservation in one
  slot.
- Rule that would help: queue sheets should name the exact
  predecessor artifact sha + theorem/warning counts (done here:
  `bfa2782d…`, 40/8 → 54/10) and state which conditional design
  branches have fired; replace `CERTIFY_BACKED or key == …`
  key-sets with spec flags at next touch so each new curve costs
  one registry row, not a predicate audit.
