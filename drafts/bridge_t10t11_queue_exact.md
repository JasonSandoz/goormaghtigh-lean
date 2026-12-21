# Exact main slot: t10/t11 cond2 bridge extension after bridge54 (68 theorems)

H2 swarm49 9/10. Queue sheet only: **no Lean, no git, no CAS, no
commit by author; this file is the only file created.** Predecessor:
`drafts/bridge_t12t14_queue_exact.md` (swarm47), executed and landed
as bridge54 (below). Main executes this as **one serialized slot**:
generator edit → light-Python staged emits/refusals → diff audit →
main-only Lean check + axiom gate. No subagent runs Lean. Nothing
committed, pushed, or submitted without Jason approval.
`--allow-synthetic` / `--allow-y-missing-pi2` banned throughout.

## 0. Landed bridge54 state (author-verified on disk; re-verify at slot start)

- `drafts/h2_stoll_cond2_bridge.lean` sha256 =
  `c4ce01802c420cbf211972fef6c6e9719fb941d81bb0aec6246b1b4232d7bf65`,
  54 `theorem` lines; serialized check
  `drafts/check_20261220_cond2_bridge_t12t14.log` EXIT:0 (36s) and
  axiom gate `drafts/check_20261220_cond2_t12t14_axioms.log` EXIT:0
  (30s), both on that sha. Curves: C7/C13/t6/t8/t5/C19/t12/t14.
- `drafts/gen_cond2_bridge.py` sha256 =
  `c3a351957bcff4b4a015928194190ef942e6041c407459db9c27c3a74da8c580`;
  `ORDER = ["c7","c13","t6","t8","t5","c19","t12","t14","t4"]`
  (t4 last, refuse-first), `CERTIFY_BACKED = {"t5","t6","t8"}`.
  Already generic (no edit needed, verify in diff): `claim_note` /
  `verifier_log` / `enum_nodup` registry fields, claim-note branches
  in `data_section` + `ker_theorem`, dynamic gate counter, generic
  `allCoeffs` doc tier (max s = 7 already), `grh` → "; GRH too."
  evidence suffix.
- Frozen t10/t11 inputs (any mismatch = stop, re-pin by human, do
  not edit registry to match):
  - t10 q `e432f263bcbc2761ab3c048a30ff46aa803100a03751a60b799560e715d6a2e2`,
    Selmer `339fa5af1a06b6b8608247f92d487afccbc076dedcc5f070a57484aa078ccdaf`,
    s=2, localDim 21, d0Coords `[1,1]`, N_pair [1340,1350],
    labels `ambient_a0..a19, ambient_a22` (a20/a21 absent).
  - t11 q `e0eef35bcf5a4972cfcc9a1d22f426901f78cd44f5009f34dc1a931684314bde`,
    Selmer `dc21cc7ac8979ef301b30c9f324f7c2441ebd6c2517b4b7ba121d596dc66bc28`,
    s=4, localDim 23, d0Coords `[1,0,1,0]`, N_pair [4030,4040],
    labels `ambient_a0..a19, ambient_a22, ambient_a23,
    one_plus_pi2_pow_3` (a20/a21 absent).
  - Both: branch A, `q_computed` depth 4, |Y|=4, Y duplicate-free,
    grh=true, disk 0 mod 4, constancy mod 4, kerDim=kerDimUpper=s,
    kerSigmaDim=0, rankSigma=s, isoUsed=depUsed=0, certify 0/0,
    acceptance all-true, excluded=[], imSigmaBasis is an RREF basis
    (≠ sigma columns, span rank s — one RREF warning each, §3).
    Prod RESULTs: `halving_t10_prod_v7_n1340_20261220.log`,
    `halving_t11_prod_v7_n4030_20261220.log` (cond2=1, EXIT:0;
    t11 Lmax=3957, benign-tolerance PASS).
  - Q-verifier PASS logs to cite (bind the prod export sha):
    t10 `drafts/stoll_q_t10_verify.log` (ok=1 on `e432f263…`) —
    **not** `stoll_q_t10_v7_verify2.log`, which binds the regression
    export `0142848f…`; t11
    `drafts/stoll_q_t11_prod_v7_verify_20261220.log` (ok=1 on
    `e0eef35b…`, rankSigma=4, excluded=0, consistent=1).

## 1. Pre-flight (before any edit; all must pass or stop)

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/h2_stoll_cond2_bridge.lean drafts/gen_cond2_bridge.py \
  drafts/stoll_q_t10_export.json drafts/t10_selmer_fast_v3.json \
  drafts/stoll_q_t11_export.json drafts/t11_selmer_fast_v3.json
cp drafts/gen_cond2_bridge.py /tmp/gen_cond2_bridge_54.py
cp drafts/h2_stoll_cond2_bridge.lean /tmp/h2_stoll_cond2_bridge_54.lean
BASE=(--c7 drafts/stoll_q_c7_export.json
      --c13 drafts/stoll_q_c13_export.json
      --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json
      --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json
      --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json
      --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json
      --t12 drafts/stoll_q_t12_export.json --t12-selmer drafts/t12_selmer_fast_v3.json
      --t14 drafts/stoll_q_t14_export.json --t14-selmer drafts/t14_selmer_fast_v3.json)
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" --check \
  --out drafts/h2_stoll_cond2_bridge.lean   # expect PASS, sha c4ce0180…
grep -c 'cond2_t1[01]' drafts/h2_stoll_cond2_bridge.lean   # expect 0
```

Bridge54 check+axiom EXIT:0 are already on record (§0) — no
predecessor Lean re-run owed. If `--check` fails or any sha differs:
**stop**; do not absorb drift into this slot.

## 2. Generator edits (only `drafts/gen_cond2_bridge.py`)

Placement decision: **append t10/t11 after t14** (t4 stays last),
not numeric order — existing 54-theorem sections stay byte-identical
and in place; non-numeric ORDER is deliberate, do not "fix" it.
`enum_nodup=True` for both (s=2 → 4 elements, s=4 → 16; well inside
the C19/t14 s=6 Nodup precedent).

(a) Registry: insert after `"t14"`, before `"t4"`; all three
`*_note` fields present (unconditional indexing):

```python
"t10": dict(key="t10", display="t10", suffix="10", infix="t10", t=10,
            branch="A", local_dim=21, expected_ker_dim=2,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=True,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=2,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[1340, 1350],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (21 labels; a20/a21 absent, "
                        "ends ambient_a22)",
            claim_note="Stage-1 not true-annihilator; prod claimed "
                       "at N=1340/1350 (diag-to-prod benign loss "
                       "shift precedent, "
                       "drafts/t12_loss_shift_reconcile.md)",
            verifier_log="drafts/stoll_q_t10_verify.log"),
"t11": dict(key="t11", display="t11", suffix="11", infix="t11", t=11,
            branch="A", local_dim=23, expected_ker_dim=4,
            tag="q_computed", grh=True, disk=(4, 0),
            emit_qset=True, vacuity=False, enum_nodup=True,
            expected_iso_used=0, expected_dep_used=0,
            expected_ker_dim_upper=4,
            expected_certify_mode=0, expected_certify_result=0,
            expected_n_pair=[4030, 4040],
            sigma_cols_note="", sigma_d0_note="",
            labels_note=" (23 labels; a20/a21 absent, ends "
                        "one_plus_pi2_pow_3)",
            claim_note="quotable under benign tolerance "
                       "(Lmax=3957); Stage-1 not true-annihilator",
            verifier_log="drafts/stoll_q_t11_prod_v7_verify_20261220.log"),
ORDER = ["c7", "c13", "t6", "t8", "t5", "c19",
         "t12", "t14", "t10", "t11", "t4"]
```

No `expected_ker_dim_no_iso` (field absent in both Selmer exports;
adding it would refuse on `None`). `expected_n_pair` mandatory:
diag exports on disk must refuse, not pass A1–A6.

(b) Shape `qSet.Nodup` predicate in `shape_theorem`: key set
`{"c19","t12","t14"}` → `{"c19","t12","t14","t10","t11"}` (both Y
duplicate-free; conjunct required).
(c) Selmer-mandatory predicate in `main`: same extension —
`--t10`/`--t11` without `--*-selmer` refuses; t4 refuse-first
unchanged. (Spec-flag migration still deferred; key-set extension
is the byte-preserving in-slot move, second use.)
(d) `header_text` intro GRH line: replace the hard-coded
`{"t12","t14"}` branch with a present-curves list built in ORDER —
`GRH at C13/C19` + `/t12` `/t14` `/t10` `/t11` for each present —
so bridge54-only emit stays byte-identical (`C13/C19/t12/t14`),
staged t10 reads `…/t12/t14/t10`, combined `…/t12/t14/t10/t11`.
No staged emit may name an absent curve. C19-only and C13-only
fallback branches unchanged.
(e) Pending gates: loop tuple `("t12","t14")` →
`("t12","t14","t10","t11")` (dynamic counter: combined gates
8 = t10, 9 = t11; staged single-curve gate 8), each recording
Q-verifier PASS log (`verifier_log`), GRH=true / certify 0/0 owed,
`claim_note` verbatim, S1a/S1b/S1c + Coleman labelled. Existing
gates 1–7 verbatim; t6/t8 GRH-free and C19 iso sentences must not
cover t10/t11.
(f) cond2 section paras in `render`: add t10 para (s=2, 2
non-π₂(Γ) members, `cond2_t10_excluded`) and t11 para (s=4, 14
members, `cond2_t11_excluded`) as separate conditional paras after
t14, in ORDER order; do not widen the t5/t6/t8 paras.
(g) Docstring: canonical command gains the two t10/t11 lines after
t14; deterministic-order line becomes "C7, C13, t6, t8, t5, C19,
t12, t14, t10, t11". Nothing else in docstring churns.
(h) No other edits: `data_section`/`ker_theorem` claim-note branch,
enumeration length∧Nodup (`enum_nodup` flag + `simulate` mirror),
`allCoeffs` generic tier, and evidence-shape GRH suffix are already
generic — if the diff shows churn there, stop.

Emit shape per curve (unchanged templates): `zero21`/`zero23`,
`sigmaCols10/11`, `sigmaD0_10/11`, `pi2Gamma10/11`, `qSet10/11`
(export order, never sorted/deduped), `testLabels10/11` verbatim;
7 theorems each — `shape_t10`, `cond1_t10`, `ker_sigma_t10_trivial`,
`sigmaD0_t10_eq`, `cond2_t10`, `cond2_t10_excluded`,
`im_sigma_t10_enumeration` (length∧Nodup, 4 elements), and the t11
analogues (16 elements) — `decide +kernel`, no imports, no
`native_decide`, Bool literals only.

## 3. Staged emits (light Python, /tmp outs; exact counts or stop)

```sh
T10=(--t10 drafts/stoll_q_t10_export.json --t10-selmer drafts/t10_selmer_fast_v3.json)
T11=(--t11 drafts/stoll_q_t11_export.json --t11-selmer drafts/t11_selmer_fast_v3.json)
python3 drafts/gen_cond2_bridge.py --t10-selmer drafts/t10_selmer_fast_v3.json
python3 drafts/gen_cond2_bridge.py --t11-selmer drafts/t11_selmer_fast_v3.json
#   selmer-only: s=2/4, d0Coords as §0, iso/dep 0/0, certify 0/0,
#   gates=PASS emitted=nothing
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" --out /tmp/bridge_54_regress.lean
cmp /tmp/bridge_54_regress.lean /tmp/h2_stoll_cond2_bridge_54.lean
#   byte-identical, 54 theorems, warnings=10 (proves §2 churn-free)
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T10[@]}" --out /tmp/bridge_t10.lean
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T11[@]}" --out /tmp/bridge_t11.lean
#   each: 61 theorems, warnings=11 (one RREF span warning), RESULT
#   order ends …t14 t10 / …t14 t11, header GRH list names only the
#   staged curve, its gate is 8
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T10[@]}" "${T11[@]}" \
  --out drafts/h2_stoll_cond2_bridge.lean
python3 drafts/gen_cond2_bridge.py "${BASE[@]}" "${T10[@]}" "${T11[@]}" \
  --check --out drafts/h2_stoll_cond2_bridge.lean
grep -c '^theorem ' drafts/h2_stoll_cond2_bridge.lean   # 68
```

Combined target: **68 theorems, warnings=12** (10 + 2 RREF; no
grh=null warnings), RESULT order
`C7 C13 t6 t8 t5 C19 t12 t14 t10 t11`, `--check` PASS. Any report
quoting 54/10 or 40+28 for the combined emit is a stale baseline —
stop.

Diff audit vs `/tmp/h2_stoll_cond2_bridge_54.lean` before Lean:
allowed diffs exhaustively (a) header frozen-inputs/gates/evidence
gain t10/t11 lines (gates 8–9, intro GRH list); (b) cond2 paras
gain t10/t11; (c) new zero/data/theorem sections appended in ORDER
position. All bridge54 data sections and 54 theorems byte-identical
and in place; `allCoeffs` doc unchanged. Any other diff = stop, do
not hand-merge.

## 4. Refusal matrix (/tmp mutations only; each exit 1, --out untouched)

- t10/t11 header.grh = null; header.grh = false (relaxation must
  not leak from `CERTIFY_BACKED`).
- Diag exports as q input:
  `drafts/stoll_q_t10_diag_v6_n2000_export.json`,
  `drafts/stoll_q_t11_diag_v7_n4200_export.json`
  (`expected_n_pair` refusal).
- Selmer mutations (re-pin q header sha where the mutation is
  Selmer-side): isoUsed=1, isoUsed=true, depUsed=1,
  kerDimUpper≠2/4, certifyResult=1.
- `--t10` / `--t11` without `--*-selmer`; t11 Selmer fed as
  `--t10-selmer` and vice versa (sha pin); σ bit-flip; Y truncation
  and Y bit-flip per curve.
- `--t4 <anything>` still gives the selmer-only refusal (ORDER
  insertion didn't break refuse-first).

## 5. Lean slot (main only, serialized, one check at a time)

- Serialized check of `drafts/h2_stoll_cond2_bridge.lean` under
  main's standing cap (do not silently extend; bridge54 took 36s);
  log starts with sha256sum of the checked file, records EXIT and
  wall time.
- Axiom gate over all 68 theorems (`#print axioms` on a /tmp copy,
  bridge file itself untouched): `cond2_t10`, `cond2_t10_excluded`,
  `cond2_t11`, `cond2_t11_excluded` axioms ⊆ {propext};
  shape/cond1/ker/sigmaD0/enumeration none. Red flags
  `sorryAx` / `Lean.ofReduceBool` / `Classical.choice` /
  `Quot.sound` anywhere = stop.
- /tmp mutations must fail: flip a `sigmaCols10` bit ⇒
  `ker_sigma_t10_trivial` or `sigmaD0_t10_eq` fails; append an
  excluded element to a `qSet11` copy ⇒ `cond2_t11` fails.
- On success only: update STATUS/plan/README/OBLIGATIONS/agents.md
  material lines (68 theorems, t10/t11 finite layer, gates 8–9,
  GRH-conditional). No commit/push/submit without Jason approval.

Claim ceiling (verbatim discipline): t10/t11 cond1+cond2 finite
checks Lean-checked, q_computed depth 4, |Y|=4, N=1340/1350 and
4030/4040 stable, constancy mod 4, Q-verifier PASS on the prod
export shas, **GRH-conditional** (certify 0/0), t11
benign-tolerance / t10 benign-loss-shift wording, S1a/S1b/S1c +
Coleman labelled — neither curve closed, finite layer only. After
this slot the CAS-landed finite-Lean-owed queue is empty until
t15/t9/C13-verifier move; do not invent rows for them here.

## Friction footer

- Slowed by: t10 verifier-log ambiguity — `cond2_rows_landed_v7.md`
  cites "ok=1 verify2", but `stoll_q_t10_v7_verify2.log` binds the
  regression export, not the prod export; resolved by reading the
  sha line in each log and pinning `stoll_q_t10_verify.log` (§0).
  Also ORDER placement (numeric vs append) had to be decided
  explicitly to protect the byte-identical regression.
- Guessed: append-after-t14 placement and dynamic GRH-list
  construction are this sheet's choices (byte-preservation over
  numeric tidiness); if main prefers numeric ORDER, that is a
  separate requeue with a weaker diff audit, not an in-slot flip.
  t10 claim_note wording rests on the t12-reconcile precedent row,
  there being no LOSSCHECK line in the t10 prod log.
- Rule that would help: verifier logs cited in landed-rows sheets
  should name the export sha they bind, not just ok=1; and the
  `CERTIFY_BACKED or key in {…}` key-sets (now three sites, five
  keys) should become spec flags at the next touch so each new
  curve costs one registry row, not a predicate audit.
