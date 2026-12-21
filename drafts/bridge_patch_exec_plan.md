# Execution plan: combined t5 + C19 (+ t4 selmer-only) `gen_cond2_bridge.py` patch

H2 swarm22 10/10. Plan only: **no Lean, no git, no heavy CAS, no code
edit by author; nothing committed/pushed/submitted.** This file is the
only file created. It stages the single combined patch mandated by
`drafts/bridge_t5c19_patch_audit.md` (hereafter "audit"), resolving its
§2 merge conflicts and §3 Findings A–C exactly as specified there, over
`drafts/t5_bridge_queue.md` + `drafts/c19_bridge_queue.md`. Where a
queue and the audit disagree, **the audit wins** (notably: combined
counts are 40 theorems / warnings=8, not either queue's 33/7; both diag
exports must now *refuse*, superseding t5 queue §3.8's "expected to
emit" note).

## 0. Frozen starting state (re-verify at Stage 0; drift = stop)

Verified by author read-only (sha256 + RESULT greps), matching audit §0:

| item | value |
|---|---|
| generator | `drafts/gen_cond2_bridge.py`, 1197 lines, sha256 `230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c`, `ORDER = ["c7","c13","t6","t8"]` (L91) |
| bridge | `drafts/h2_stoll_cond2_bridge.lean`, sha256 `2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231`, 26 theorems |
| t5 prod | `RESULT stoll_q t=5 s=2 cond2=1 tag=q_computed depth=4 \|Y\|=4 N=900/910 stable=1 constancy=mod4 calib=1 GRH=unknown isoUsed=0`, export `drafts/stoll_q_t5_export.json` sha256 `ca5704858827b89aedcab00f8106fb9e7607de0cac340538925693f82a11b2c6`, verifier `ok=1` |
| t5 Selmer | `drafts/t5_selmer_fast_v3.json` sha256 `61e4235805c28d1de01e2512356f32f813f8b04a0e02e02e9b6ff637712c154b`; branch `zone3`, kerDim=s=2, localDim=11, d0Coords=`[0,1]`, isoUsed=depUsed=0, certify 2/1 |
| C19 prod | `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1 \|Y\|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1 isoUsed=1`, `EXIT:0`; export `drafts/stoll_q_c19_export.json` sha256 `362d96ad40d93ed328517e0140c2a65611fae00a3997c097f0b48f98e6c542a2`, verifier `ok=1`, `VERIFY_EXIT:0` |
| C19 Selmer | `drafts/c19_selmer_export.json` sha256 `af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`; branch `B`, kerDim=s=6, localDim=39, d0Coords=`[1,0,1,0,0,0]`, isoUsed=1, depUsed=0, kerDimUpper=7, kerDimNoIsoRows=6, certify 0/0, grh=true |
| t4 Selmer | `drafts/t4_selmer_fast_v3.json` sha256 `5303c3648271689ef1898e58d3cc6925d41cf0dc41c548624c6a8ed55b3e8818`; branch `zone3`, kerDim=s=1, localDim=9, d0Coords=`[1]`, isoUsed=depUsed=0, certify 2/1; **no q export, by design** |
| banned inputs | t5 diag `drafts/stoll_q_t5_diag_v6_n1400_export.json` (N=1400/1410); C19 diag `drafts/stoll_q_c19_diag_v6_n500_export.json` sha256 `5c3c14f2…9c29` (N=500/510). Never bridge input, never renamed to a prod path |
| name collisions | none: `zero11`, `zero39`, `sigmaCols5/19`, `sigmaD0_5/19`, `pi2Gamma5/19`, `qSet5/19`, `testLabels5/19` absent from current bridge |

Known binding weakness (audit §0): `drafts/stoll_q_c19_verify.log` lacks
the export-sha256 line. Stage 0 re-tees it (light `sha256sum` only; do
not re-run the verifier unless main directs) and the slot report records
`362d96ad…542a2` explicitly. A different sha = stop, re-queue.

## Stage map (one patch, one emit, one serialized Lean check)

| stage | owner | writes | exit criterion |
|---|---|---|---|
| 0 Preflight pins | patch agent (light) | `/tmp` backups only | §0 table re-verified verbatim |
| 1 Registry + predicates | patch agent, sole writer of generator | `drafts/gen_cond2_bridge.py` only | §2.1–2.2 shapes in; no other file touched |
| 2 Validation gates (Findings A/B/C) | same agent, same slot | generator only | §2.3 gates in `validate_selmer`/`validate_q` |
| 3 Header/render text | same agent, same slot | generator only | §2.4 text; gate-3 stale fix **excluded** |
| 4 Test matrix | same agent (light Python, `/tmp` only) | `/tmp` copies/outputs | audit §4 matrix all green, recorded |
| 5 Real emit + `--check` | same agent | `drafts/h2_stoll_cond2_bridge.lean` (generated only) | 40 theorems, warnings=8, `--check` PASS |
| 6 Lean + axioms + mutations | **main only, serialized** | check logs in `drafts/` | EXIT:0, axioms ⊆ {propext}, mutations fail |
| 7 Docs + claim wording | main | STATUS/plan/README/OBLIGATIONS/agents.md | labelled sentences only; no commit without Jason |

Stages 1–5 are one light-Python slot with a single writer for the
generator (no parallel edits to it from other swarm agents); Stages
1–3 are review checkpoints within that slot, not separate emits. No
subagent runs Lean at any stage. `--allow-synthetic` /
`--allow-y-missing-pi2` are banned for the Stage 5 emit (dry-run `/tmp`
only, and not needed by this plan).

Rollback discipline: Stage 0 copies the generator and bridge to `/tmp`
with shas recorded. If Stages 1–4 fail, the bridge on disk is still the
26-theorem file (nothing emitted) — fix the generator or restore the
`/tmp` generator copy and re-queue; never hand-edit the `.lean` or any
JSON to make a gate pass. If Stage 6 fails after a Stage 5 emit, keep
the emitted file + logs, diagnose elaboration vs data (A5 simulation
pre-verified the data), fix via generator change + re-emit + re-check;
do not silently revert or claim.

## Stage 0 — Preflight (light; any failure = stop before patching)

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/gen_cond2_bridge.py drafts/h2_stoll_cond2_bridge.lean \
  drafts/stoll_q_c7_export.json drafts/stoll_q_c13_export.json \
  drafts/stoll_q_t6_export.json drafts/t6_selmer_fast_v3.json \
  drafts/stoll_q_t8_export.json drafts/t8_selmer_fast_v3.json \
  drafts/stoll_q_t5_export.json drafts/t5_selmer_fast_v3.json \
  drafts/stoll_q_c19_export.json drafts/c19_selmer_export.json \
  drafts/t4_selmer_fast_v3.json
grep -h RESULT drafts/halving_t5_prod_v6_n900_20261220.log \
  drafts/stoll_q_t5_verify.log \
  drafts/halving_c19_prod_v6_n200_20261220.log \
  drafts/stoll_q_c19_verify.log
cp drafts/gen_cond2_bridge.py /tmp/gen_cond2_bridge_pre_t5c19.py
cp drafts/h2_stoll_cond2_bridge.lean /tmp/h2_stoll_cond2_bridge_pre_t5c19.lean
```

Require: §0 shas for generator/bridge/t5/C19/t4; C7 `b8e14a1b…6f3`,
C13 `c2b3d040…aa3`, t6 `9a4964c4…144`/`b1567fed…4b6`, t8
`fca3a3c1…7fb9`/`24c65626…f781` (full values in t5 queue §2.1 / current
bridge header); the four RESULT lines of §0 verbatim (missing RESULT =
failure regardless of EXIT). Record the C19 export sha line the verify
log omitted. Any drift, or a diag substituted for prod: stop, re-queue
(audit §5).

## Stage 1 — Registry, ORDER, predicate unification (audit §2.1, §2.5, §2.6)

Patch `drafts/gen_cond2_bridge.py` only.

1. **ORDER** (audit §2.1, overrides both queues):
   `ORDER = ["c7", "c13", "t6", "t8", "t5", "c19", "t4"]` — emitted
   curves contiguous in landing order; t4 (selmer-only, never a curve)
   last so it can never interleave into render loops. Header curve list
   will read "C7, C13, t6, t8, t5, C19" (accepted artefact). Update the
   module docstring canonical command **once**, adding the t5 and C19
   lines after t8 (t4 never appears in the emit command).
2. **CERTIFY_BACKED** near ORDER: `CERTIFY_BACKED = {"t5", "t6", "t8"}`
   — decouples certify-backed behaviour from the verbatim branch label
   (t5/t4 are `zone3`, not `A`; never edit JSON branch labels). t4 is
   deliberately **not** in the set: it has no q path.
3. **Registry rows**, each complete with `sigma_cols_note`,
   `sigma_d0_note`, `labels_note` (existing code indexes all three
   unconditionally at L546–578; C19 queue's sketch omitting them would
   KeyError — audit §2.6):
   - `t5`: t5 queue §3.1 row verbatim (`branch="zone3"`, local_dim=11,
     expected_ker_dim=2, tag=`q_computed`, grh=False, disk=(4,0),
     emit_qset=True, vacuity=False, expected_iso_used=0,
     expected_dep_used=0, a8-gap labels_note, UNIDENTIFIED-vector
     sigma_d0_note, `scope_note` = zone3/`closed_small_t` slice only),
     **plus** `expected_n_pair=[900, 910]` (Finding A) and
     `expected_certify_mode=2, expected_certify_result=1` (Finding C).
     Do **not** gate t5 on kerDimUpper/kerDimNoIsoRows (kerDimUpper=2,
     kerDimNoIsoRows absent — audit §2.6).
   - `c19`: `key="c19", display="C19", suffix="19", infix="c19", t=19,
     branch="B", local_dim=39, expected_ker_dim=6, tag="q_computed",
     grh=True, disk=(8,4), emit_qset=True, vacuity=False,
     expected_iso_used=1, expected_dep_used=0,
     expected_ker_dim_upper=7, expected_ker_dim_no_iso=6,
     expected_certify_mode=0, expected_certify_result=0,
     expected_n_pair=[200, 210]`, sigma_cols_note="",
     sigma_d0_note recording d0Coords=`[1,0,1,0,0,0]` (σ(D0) is the
     first column), labels_note recording the a29/a34/a37/a40 gaps
     (39 labels; gaps are data), mirroring t5's a8 note.
   - `t4`: `key="t4", display="t4", suffix="4", infix="t4", t=4,
     branch="zone3", local_dim=9, expected_ker_dim=1, tag=None,
     grh=False, disk=None, emit_qset=False, vacuity=True,
     expected_iso_used=0, expected_dep_used=0,
     expected_certify_mode=2, expected_certify_result=1`,
     sigma_cols_note/sigma_d0_note/labels_note all present (empty is
     fine). `tag=None, disk=None` is safe **only** because Stage 2's
     `--t4` refuse fires before `validate_q`/`header_text` (which
     indexes `spec['disk'][1]` at L877) — that refuse is load-bearing
     and mutation-tested in Stage 4.
4. **One predicate per shared site** (audit §2.5; do not stack the two
   queues' predicates as nested special cases):
   - grh=null relaxation (L307) + certify backing (L345):
     `key in CERTIFY_BACKED` only. C19 (grh=true spec) must refuse
     null/false — cross-term mutation in Stage 4.
   - selmer-mandatory (L1118, in `main`): `key in CERTIFY_BACKED or
     key == "c19"`, with the t4 q-refuse checked **first** (distinct
     message: selmer-only vacuity, not missing-Selmer). C7/C13 legacy
     omission unchanged.
   - shape Nodup (L604): `(key in CERTIFY_BACKED or key == "c19") and
     y_nodup`. C7/C13 shapes byte-identical.
   - `data_section` (L530–544): c13 branch / CERTIFY_BACKED branch
     (t6/t8 bytes unchanged, t5 inherits, incl. `depUsed = 0`) / c19
     branch (GRH-ambient + isoUsed=1 + kerDimUpper=7; qSet docstring in
     generic shape, no C13 text inherited) / generic else.
   - `ker_theorem` (L626–639): c7 / c13 / CERTIFY_BACKED ("GRH-free
     input; depUsed = …", t6/t8 bytes unchanged) / c19 ("GRH-ambient +
     isoUsed = 1 input; see header gates") / **neutral generic
     fallback with no GRH sentence at all**, so the next curve inherits
     neither claim.
   - render cond2 paras (L1041–1065): t6/t8 para stays keyed on
     `keys & {"t6","t8"}` with names/excl filtered to t6/t8
     **explicitly** (re-keying on CERTIFY_BACKED would sweep t5 into
     the false "s = 3 — six members" sentence). Add separate t5 para
     (s=2, two members col₁, col₁⊕col₂, `cond2_t5_excluded`) and C19
     para (62 members, `cond2_c19_excluded`), ORDER order.
   - header evidence shape (L951–973): generic branch for t5 (no GRH
     suffix; scope in gate 4 + scope_note); C19 extended with
     `+ isoUsed = 1 (kerDimUpper = 7)`. Header intro L834
     "(+ S1b and GRH at C13)" becomes conditional on c19 presence
     (e.g. "GRH at C13/C19, iso row at C19") — churn confined to emits
     containing C19, regression unaffected.
   - disk-refusal message generalised to print `spec['branch']`/
     `spec['disk']` (refuse-path text only, no emitted-byte change).

## Stage 2 — Validation gates: Findings A, B, C (audit §3)

1. **Finding C — provenance expectations in `validate_selmer`, not
   `validate_q`.** Selmer-only mode prints `gates=PASS` from
   `validate_selmer` alone, so every spec expectation is checked there:
   for each `expected_*` field present in the spec
   (`expected_iso_used`, `expected_dep_used`,
   `expected_ker_dim_upper`, `expected_ker_dim_no_iso`,
   `expected_certify_mode`, `expected_certify_result`), hard-refuse
   unless exact-int equality (`type(x) is int`; bool never passes as
   0/1). `validate_selmer` additionally returns
   `ker_dim_upper=data.get("kerDimUpper")`,
   `ker_dim_no_iso=data.get("kerDimNoIsoRows")` (top-level at C19,
   confirmed). Existing curves set none of these fields ⇒ behaviour
   unchanged. The only provenance check left in `validate_q` is the
   q-header `iso_used` agreement check (both new headers carry it:
   t5 0, C19 1 — so it can actually fire, not vacuous).
2. **Finding A — `expected_n_pair` gate in `validate_q`.** Both diag
   exports would pass A1–A6 today (same branch/grh/iso_used/disk/
   Selmer-pin/sigma/Y shape as prod; only N differs). Where
   `expected_n_pair` is set (t5 `[900,910]`, C19 `[200,210]`, unset
   elsewhere), require `header["N_pair"]` exact-equal as a list of
   exact ints. A prod re-run at a different N then refuses for human
   re-pinning — same discipline as isoUsed. This is the guard C19
   queue §2.7 demanded and t5 queue §2.1's external sha pin no longer
   has to carry alone.
3. **Finding B — strengthen the explicit-`grh=false` backing gate**
   (L345–349) to the same triple the null gate (L307–312) already
   requires: `certify_mode == 2 and type(certify_result) is int and
   certify_result == 1`, keyed on CERTIFY_BACKED. Today
   `grh=false` + certifyMode=1 or `certifyResult=true` (bool) emits
   for t6/t8 and would for t5. No live input triggers it; regression
   must stay byte-identical (t6/t8 satisfy the stronger gate).
4. **t4 refuse in `main`**, checked before the selmer-mandatory guard
   and before any `validate_q` call for t4: any `--t4 <anything>`
   (alone or alongside other curves) refuses with the selmer-only
   message (`A1 t4: selmer-only (vacuous im_eq_pi2Gamma, no q
   export); bridge section awaits selmer-only vacuity emit design —
   refusing`), exit 1, `--out` untouched. `--t4-selmer` alone remains
   the repeatable state check.
5. Nothing else changes: A1–A6 assertion logic beyond the above,
   templates, `LEGACY_FOOTERS`, atomic write, `--check` semantics
   untouched. Leave the CERTIFY_BACKED data header's inherited
   "GRH-free (bnfcertify=1)" wording alone (audit §3 minor note;
   t6/t8 bytes must not churn).

## Stage 3 — Header/render text (audit §2.2–2.4)

1. **Gates 4 and 5** (audit §2.3): dynamic numbering, ORDER order —
   t5 gate then C19 gate; existing gates 1–3 verbatim.
   - Gate 4 (t5, conditional on `"t5" in keys`): t5 queue §3.4 text —
     verifier PASS on record (`drafts/stoll_q_t5_verify.log`, ok=1,
     binds export sha256 `ca570485…2c6`), generator does not assert
     it; zone3/`closed_small_t` slice only (y>2000, 4∣y), disk
     y≡0 mod 4, reps 4,8,…,32, not all-y `h_zone3_t5`; second kernel
     vector UNIDENTIFIED (d0Coords=[0,1]; never label d3);
     isoUsed=0, depUsed=0, GRH-free via certify 2/1
     (`drafts/pari_20261219_t5_certify.log`), header.grh=null;
     quadpair warning carried; S1a/S1b/S1c + Coleman labelled.
   - Gate 5 (C19, conditional on `"c19" in keys`): verifier PASS not
     asserted by generator, must be on record
     (`drafts/stoll_q_c19_verify.log`, ok=1, export sha256
     `362d96ad…542a2` recorded per Stage 0) before C19 is quoted as
     cond2 PASS; GRH + ALGEBRAIC-B2a iso row (isoUsed=1,
     kerDimUpper=7 — quote 7, never bare kerDim=6) + S1a/S1b/S1c +
     Coleman remain labelled; depth=1, |Y|=4, N=200/210, constancy
     mod8, disk 4 mod 8, reps [4,12,20,28].
   - **Gate 3 stale fix excluded from this patch.** "t6/t8 verifier
     must be on record" is stale (both verify logs ok=1), but fixing
     it is header churn: it happens only in a separate header-only
     slot after the Stage 4 byte-identical regression is recorded,
     with explicit re-baselining. Never let it ride in silently.
2. **Frozen-inputs extras, `.get`-gated** so existing curves emit
   byte-identically (audit §2.6): `scope_note` emitted as an extra
   line for curves that set it (t5); C19 extra line carries
   `kerDimUpper = 7, kerDimNoIsoRows = 6` (from the gated Selmer
   values, not hardcoded prose alone) alongside the generic
   depUsed/isoUsed/certify 0/0 fields.
3. **`allCoeffs` doc by max s present** (audit §2.4, the sharpest
   conflict): legacy s≤2 text if max s ≤ 2; existing extended s≤3
   text (byte-identical to today) if max s = 3; new s≤6 text only
   when a curve with s>3 (C19) is present. `render`'s `extended`
   flag (L994) becomes this max-s selection, subsuming both queues'
   versions. Consequences that must hold: canonical 4-curve emit
   byte-identical; canonical+t5 (max s=3) keeps s≤3 doc;
   canonical+C19 churns exactly that one doc line to s≤6. Do **not**
   naively edit `ALLCOEFFS_DOC_EXTENDED` in place.

## Stage 4 — Test matrix (light Python, `/tmp` only; all recorded in slot report)

Harness discipline (patch-audit method): unmutated pinned files passed
by original repo path (re-serialising changes bytes and trips the sha
pin); mutated-Selmer cases re-pin the q header `selmer_json_sha256` to
the mutated file's sha so the gate under test is what fires; every
refusal case pre-writes a sentinel `--out` in `/tmp` and asserts exit 1
+ sentinel sha unchanged. Canonical input set below is abbreviated
CANON = `--c7 drafts/stoll_q_c7_export.json --c13
drafts/stoll_q_c13_export.json --t6 drafts/stoll_q_t6_export.json
--t6-selmer drafts/t6_selmer_fast_v3.json --t8
drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json`.

1. **Regression (first, before any staged emit):** patched generator,
   CANON, `--out /tmp/…` ⇒ byte-identical to current bridge, sha256
   `2f5b94d1…231`; equivalently `--check` CANON against
   `drafts/h2_stoll_cond2_bridge.lean` PASSes. Proves Stage 1–3
   predicates, max-s doc, and Finding B are churn-free. Failure =
   stop before Stage 5; do not proceed to staged positives on a
   churned base.
2. **Staged positives** (`/tmp --out` each; attribution check):
   - CANON + `--t5 … --t5-selmer …` ⇒ **33 theorems, warnings=7**
     (6 existing + t5 grh=null; no RREF — imSigmaBasis equals columns;
     no Y-duplicate/missing-π₂ warnings), RESULT tail
     `t5(s=2,|Y|=4,d0Coords=[0, 1])`.
   - CANON + `--c19 … --c19-selmer …` ⇒ **33 theorems, warnings=7**
     (6 existing + exactly one C19 RREF span-equality warning),
     RESULT tail `C19(s=6,|Y|=4,d0Coords=[1, 0, 1, 0, 0, 0])`,
     allCoeffs doc s≤6, header intro GRH-at-C13/C19 form.
   - CANON + t5 + C19 ⇒ **40 theorems, warnings=8**, RESULT order
     `C7 C13 t6 t8 t5 C19` with both tails above; existing
     C7/C13/t6/t8 blocks byte-identical and in place (diff vs
     `/tmp/h2_stoll_cond2_bridge_pre_t5c19.lean` is header + zero11/
     zero39 + t5/C19 data sections + cond2 paras + 14 new theorems
     within their groups + the one allCoeffs doc line); new names
     exactly `sigmaCols5 sigmaD0_5 pi2Gamma5 qSet5 testLabels5`,
     `sigmaCols19 sigmaD0_19 pi2Gamma19 qSet19 testLabels19`,
     `shape_t5 cond1_t5 ker_sigma_t5_trivial sigmaD0_t5_eq cond2_t5
     cond2_t5_excluded im_sigma_t5_enumeration`, `shape_c19 cond1_c19
     ker_sigma_c19_trivial sigmaD0_c19_eq cond2_c19
     cond2_c19_excluded im_sigma_c19_enumeration`; `shape_t5`/
     `shape_c19` include `qSet5.Nodup`/`qSet19.Nodup` and
     `(allCoeffs 2).length = 4`/`(allCoeffs 6).length = 64`;
     `cond1_t5` RHS `c = [false, false] ∨ c = [false, true]`;
     `cond1_c19` RHS `c = [false,false,false,false,false,false] ∨
     c = [true,false,true,false,false,false]`; sorry/native_decide
     grep hits prose only. Any slot report quoting 33/7 for the
     combined emit is quoting a single-curve queue — stop.
3. **Selmer-only positives** (exit 0, nothing emitted, exact lines):
   ```sh
   python3 drafts/gen_cond2_bridge.py --t5-selmer drafts/t5_selmer_fast_v3.json
   # RESULT selmer-only t5 s=2 kerDim=2 localDim=11 d0Coords=[0, 1]
   #   depUsed=0 isoUsed=0 certify=2/1 sha256=61e42358…54b gates=PASS emitted=nothing
   python3 drafts/gen_cond2_bridge.py --c19-selmer drafts/c19_selmer_export.json
   # RESULT selmer-only C19 s=6 kerDim=6 localDim=39 d0Coords=[1, 0, 1, 0, 0, 0]
   #   depUsed=0 isoUsed=1 certify=0/0 sha256=af8a7938…3286 gates=PASS emitted=nothing
   python3 drafts/gen_cond2_bridge.py --t4-selmer drafts/t4_selmer_fast_v3.json
   # RESULT selmer-only t4 s=1 kerDim=1 localDim=9 d0Coords=[1]
   #   depUsed=0 isoUsed=0 certify=2/1 sha256=5303c364…8818 gates=PASS emitted=nothing
   ```
4. **Refusals** (exit 1, `--out` sentinel untouched, REFUSE line
   recorded for each; mutated-Selmer cases re-pinned):
   - t5: `grh=true`; grh=null with certifyMode=1; grh key deleted;
     branch mutated to `"A"` in either JSON; Selmer isoUsed=1;
     depUsed=1; certifyResult=true (bool, Finding B/C); explicit
     `grh=false` with certifyMode=1 (Finding B); `--t5` without
     `--t5-selmer`.
   - C19: **grh=null and grh=false** (relaxation-leak cross term);
     Selmer isoUsed=0, isoUsed=true, depUsed=1, kerDimUpper=6,
     kerDimNoIsoRows≠6, certifyResult=1; `--c19` without
     `--c19-selmer`.
   - t4: `--t4 <anything>` (selmer-only message, incl. with
     `--t4-selmer` also passed and alongside CANON); drifted t4
     Selmer (isoUsed=1) in selmer-only mode refuses (Finding C).
   - **Both diag exports** as `--t5`/`--c19` refuse at the
     `expected_n_pair` gate (Finding A) — this supersedes t5 queue
     §3.8's documented-emit expectation; a diag emitting is now a
     stop-the-line patch bug, not a known gap.
   - Per curve: sigmaMatrix bit-flip (A2 vs Selmer), Y bit-flip
     putting an excluded element in Y (A5), Y truncated (A4);
     swapped t5↔C19 Selmer files (sha pin).
   - Selmer-only drift: t5 Selmer isoUsed=1 and C19 Selmer
     kerDimUpper=6 refuse in `--*-selmer` mode alone (proves
     Finding C placement; PASS must not print).

## Stage 5 — Real emit + `--check` (light Python, same slot, only after Stage 4 green)

```sh
cd ~/workspace/goormaghtigh-lean
sha256sum drafts/h2_stoll_cond2_bridge.lean   # pre-emit: 2f5b94d1…231
python3 drafts/gen_cond2_bridge.py \
  --c7 drafts/stoll_q_c7_export.json \
  --c13 drafts/stoll_q_c13_export.json \
  --t6 drafts/stoll_q_t6_export.json --t6-selmer drafts/t6_selmer_fast_v3.json \
  --t8 drafts/stoll_q_t8_export.json --t8-selmer drafts/t8_selmer_fast_v3.json \
  --t5 drafts/stoll_q_t5_export.json --t5-selmer drafts/t5_selmer_fast_v3.json \
  --c19 drafts/stoll_q_c19_export.json --c19-selmer drafts/c19_selmer_export.json \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "GEN_EXIT:$?"
# require exit 0, RESULT … C7(s=1,|Y|=4,d0Coords=[1]) C13(s=2,|Y|=4,d0Coords=[1, 1])
#   t6(s=3,|Y|=4,d0Coords=[1, 1, 0]) t8(s=3,|Y|=4,d0Coords=[1, 0, 1])
#   t5(s=2,|Y|=4,d0Coords=[0, 1]) C19(s=6,|Y|=4,d0Coords=[1, 0, 1, 0, 0, 0]) warnings=8
python3 drafts/gen_cond2_bridge.py --check <same inputs> \
  --out drafts/h2_stoll_cond2_bridge.lean
echo "CHECK_EXIT:$?"   # require RESULT check PASS … byte-identical, exit 0
grep -cE '^theorem' drafts/h2_stoll_cond2_bridge.lean   # require 40
grep -nE 'sorry|admit|native_decide|unsafe' drafts/h2_stoll_cond2_bridge.lean
diff /tmp/h2_stoll_cond2_bridge_pre_t5c19.lean drafts/h2_stoll_cond2_bridge.lean
```

Do not pass `--t4-selmer` in the emit command. Churn must match Stage
4.2's combined-diff expectation exactly; existing-block churn, counts
≠ 40/8, or `--check` drift = stop before Stage 6, never hand-merge.

## Stage 6 — Serialized Lean check + axiom gate + mutations (MAIN AGENT ONLY)

One Lean job at a time, ever; swarm quiesced, no other heavy
GP/Sage/Lean live, free-memory preflight first. No subagent runs this.
Same slot, in order: (a) check, (b) axioms over all 40, (c) mutations
on `/tmp` copies only. Log names use run date; bind EXIT:0 to exact
bytes via sha256, mirroring the t6t8 logs' header shape. (Plain `lean`
4.34.1 as in the t6t8 log header; import-free file, no lake build, no
Mathlib import — wholesale or otherwise.)

```sh
cd ~/workspace/goormaghtigh-lean
pgrep -ax 'gp|lean|lake|sage' && echo "REFUSE: heavy job live"
# (a) finite-layer check — imports nothing, decide +kernel only
{ echo "file: drafts/h2_stoll_cond2_bridge.lean"
  date -u +%FT%TZ; sha256sum drafts/h2_stoll_cond2_bridge.lean
  lean --version; free -h
  start=$(date +%s); timeout 600 lean drafts/h2_stoll_cond2_bridge.lean
  echo "EXIT:$?"; echo "elapsed_seconds: $(( $(date +%s) - start ))"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_bridge_t5c19.log

# (b) axiom gate: concatenated copy in /tmp, repo file untouched
cp drafts/h2_stoll_cond2_bridge.lean /tmp/cond2_t5c19_axiom_check.lean
for thm in shape_c7 shape_c13 shape_t6 shape_t8 shape_t5 shape_c19 \
           cond1_c7 cond1_c13 cond1_t6 cond1_t8 cond1_t5 cond1_c19 \
           ker_sigma_c7_trivial ker_sigma_c13_trivial \
           ker_sigma_t6_trivial ker_sigma_t8_trivial \
           ker_sigma_t5_trivial ker_sigma_c19_trivial \
           sigmaD0_c7_eq sigmaD0_c13_eq sigmaD0_t6_eq sigmaD0_t8_eq \
           sigmaD0_t5_eq sigmaD0_c19_eq \
           cond2_c7_im_eq_pi2Gamma cond2_c13 cond2_c13_columns_excluded \
           im_sigma_c13_enumeration cond2_t6 cond2_t6_excluded \
           im_sigma_t6_enumeration cond2_t8 cond2_t8_excluded \
           im_sigma_t8_enumeration cond2_t5 cond2_t5_excluded \
           im_sigma_t5_enumeration cond2_c19 cond2_c19_excluded \
           im_sigma_c19_enumeration; do
  echo "#print axioms GoormaghtighH2StollCond2.$thm" \
    >> /tmp/cond2_t5c19_axiom_check.lean
done
{ sha256sum drafts/h2_stoll_cond2_bridge.lean
  timeout 600 lean /tmp/cond2_t5c19_axiom_check.lean; echo "EXIT:$?"
} 2>&1 | tee drafts/check_$(date +%Y%m%d)_cond2_t5c19_axioms.log
```

Axiom expectations: all 40 theorems "does not depend on any axioms"
except `cond2_*`/`cond2_*_excluded`/`cond2_c13_columns_excluded` may
depend on `propext` only (quote as-is, never round to "no axioms");
specifically `cond2_t5`, `cond2_t5_excluded`, `cond2_c19`,
`cond2_c19_excluded` ⊆ {propext}, and shape/ker/sigmaD0/enumeration
theorems (incl. t5/C19) none. Red flags = stop, no claim: `sorryAx`,
`Lean.ofReduceBool`, `Classical.choice`, `Quot.sound`, or any axiom on
shape/ker/sigmaD0 theorems. Expected scale: t6t8 check took 10s; t5
(s=2) and C19 (s=6, 64 combos × 39-Bool, |Y|=4) are the same order —
timeout 600 is headroom, not a budget.

(c) Mutation sanity, same slot, `/tmp` copies only (proves the new
checks can fail; record both EXITs per curve): flip one `true` in
`sigmaCols5` ⇒ `ker_sigma_t5_trivial` or `sigmaD0_t5_eq` fails EXIT:1;
append col₁ (`[false,false,false,false,false,false,false,false,true,
false,false]`) to `qSet5` ⇒ `cond2_t5` fails. Flip one `true` in
`sigmaCols19` ⇒ `ker_sigma_c19_trivial` or `sigmaD0_c19_eq` fails;
append a non-π₂(Γ) im-σ element (take the first element named in
`cond2_c19_excluded`'s statement; record the vector used) to `qSet19`
⇒ `cond2_c19` fails.

Lean EXIT≠0/timeout/axiom red flag: diagnose elaboration vs data via
generator change + re-emit + re-check only — never hand-edits,
`native_decide`, or tactic swaps. Pre-registered fallbacks if decide
struggles at s=6 (C19 queue §5): Nodup-drop in `shape_c19`,
per-element `cond2_c19` split — either is a generator change that
re-runs Stages 4–6 and re-pins counts; neither is expected at |Y|=4.

## Stage 7 — Docs + claim wording (main; only after Stage 6 green)

Main updates STATUS/plan/README/OBLIGATIONS/agents.md per standing
rule, quoting each curve's labelled sentence **separately** (audit §4):
t5 as zone3/`closed_small_t` slice only, second kernel vector
UNIDENTIFIED, unconditional via certify 2/1 (driver GRH=unknown),
isoUsed=depUsed=0, quadpair warning carried; C19 modulo GRH +
ALGEBRAIC-B2a iso row, kerDimUpper=7 quoted, never bare kerDim=6,
never at C13 strength. Neither curve closed; cond2 PASS alone closes
no curve and no slice; S1a/S1b/S1c + Coleman remain labelled; t4
vacuity recorded, not in bridge, claim ceiling per t5 queue §5. The
gate-3 stale-header fix and the t4 selmer-only vacuity emit path are
separate follow-up slots, not riders on this patch. **Nothing
committed/pushed/submitted without Jason approval.**

## Refuse / stop conditions (audit §5; do not work around)

- Any §0 sha/RESULT drift, diag substituted for prod, or C19 re-tee
  showing export sha ≠ `362d96ad…542a2`: stop, re-queue.
- Regression not byte-identical, staged/combined counts ≠ 33/7,
  33/7, 40/8, `--check` drift, existing-block churn: stop before the
  Lean slot; never hand-edit the `.lean`/JSONs. A branch=`zone3`
  refusal means Stage 1 predicates were not applied — fix the
  generator, never the JSON label.
- Generator REFUSE (A1–A6): report the exact line to main.
  Provenance refusals (iso/dep/kerDimUpper/certify/N_pair drift) are
  status changes for human adjudication/re-pinning, not transcription
  details to patch around silently.
- `--allow-synthetic`/`--allow-y-missing-pi2` banned for prod emit.
- t4 section in the bridge, or any claim beyond the queues' ceilings:
  stop-the-line.
- Commit/push/submit: Jason approval first, always.

## Friction footer

- Slowed by: the audit already resolved the merge conflicts, but
  staging it faithfully still meant re-deriving which queue text
  survives where (counts, gate numbers, diag expectation, allCoeffs
  doc) and checking every line reference against the current
  1197-line generator; the C19 verify log's missing sha line also had
  to be carried as an explicit Stage 0 step rather than assumed.
- Guessed: Stages 1–3 as checkpoints inside one sole-writer slot
  (rather than three separately-owned patches) is the attribution
  shape main wants; adding `expected_certify_mode/result` for t5/t4
  alongside C19's is within Finding C's intent (selmer-only PASS must
  not print on drifted certify); deferring the gate-3 stale fix to
  its own slot beats re-baselining mid-patch.
- Rule that would help: when an audit supersedes queue sheets, the
  audit (or the exec plan staging it) should carry a one-line
  "superseded queue lines" list — here 33/7 counts, gate 4 claimed
  twice, t5 diag expected-to-emit, and the in-place allCoeffs edit —
  so the patch agent never has to diff three documents to learn which
  numbers are dead.
