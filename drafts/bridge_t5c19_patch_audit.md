# Audit: combined t5 + C19 `gen_cond2_bridge.py` patch (queues vs current generator)

H2 swarm20 9/10. Audit only: **no Lean, no git, no heavy CAS, no code
edit; nothing committed/pushed/submitted.** This file is the only file
created. Sources: `drafts/t5_bridge_queue.md`,
`drafts/c19_bridge_queue.md`, current `drafts/gen_cond2_bridge.py`
(1197 lines, sha256 `230c92641ff3c586dbf3be14cdd4ecc7875deaddec34a46f1779d8c0b3202b8c`),
current `drafts/h2_stoll_cond2_bridge.lean` (sha256
`2f5b94d1fadf0e16ce09c4cda329ccee6c47791a9f2305d3edc52708b8d8c231`,
26 theorems), and the landed t5/C19/t4 JSONs + RESULT/verify logs
(light Python reads + sha256 only).

## Verdict

**The patch has not landed at all, and both queues are now
individually unblocked — but they cannot be applied verbatim in
either order or merged naively.** Each queue was written as the sole
fifth curve (append-last ORDER, gate 4, 33 theorems, warnings = 7).
A single combined patch is the right shape (one emit, one serialized
Lean check by main), provided the six merge conflicts in §2 are
resolved as specified there. Two findings go beyond both queues:
the diag exports of *both* curves would pass A1–A6 (Finding A), and
the explicit-`grh=false` certify gate is weaker than the
`grh=null` gate (Finding B).

## 0. State at audit (2026-12-20, read off disk)

- Generator is still C7/C13/t6/t8 only: `ORDER = ["c7","c13","t6","t8"]`
  (L91), no `CERTIFY_BACKED`, no `expected_iso_used`/`expected_dep_used`/
  `expected_ker_dim_upper`, no `scope_note`, no t4/t5/c19 registry rows.
  The A1 hardening from `drafts/gen_cond2_bridge_patch_audit.md`
  Finding 1 (certifyMode==2 + `type(certify_result) is int` +
  `"grh" in header`) **is** in, at L307–312 — but see Finding B.
- t5: prod + verifier landed exactly as t5 queue §0 states
  (`RESULT stoll_q t=5 s=2 cond2=1 … depth=4 |Y|=4 N=900/910 …
  GRH=unknown isoUsed=0`, verifier `ok=1`); export sha256
  `ca570485…2c6`, Selmer `61e42358…54b`, branch `zone3` in both JSONs,
  kerDim=s=2, localDim=11, d0Coords=`[0,1]`, depUsed=isoUsed=0,
  certifyMode/Result=2/1, `imSigmaBasis` **equals** sigma columns,
  Y duplicate-free, labels skip `ambient_a8`. All t5 queue §2.1 sha
  pins re-verified by author (C7 `b8e14a1b…6f3`, C13 `c2b3d040…aa3`,
  t6 `9a4964c4…144`/`b1567fed…4b6`, t8 `fca3a3c1…7fb9`/`24c65626…f781`,
  bridge `2f5b94d1…231`).
- C19: prod has landed since its queue was written, satisfying
  c19 queue §1 in full: `RESULT stoll_q t=19 s=6 cond2=1
  tag=q_computed depth=1 |Y|=4 N=200/210 stable=1 constancy=mod8
  calib=1 GRH=1 isoUsed=1`, `EXIT:0`
  (`drafts/halving_c19_prod_v6_n200_20261220.log`); verifier
  `RESULT stoll_q_verifier t=19 s=6 rankSigma=6 cond2=1 claimed=1
  excluded=0 consistent=1 ok=1`, `VERIFY_EXIT:0`
  (`drafts/stoll_q_c19_verify.log` — note: this log does **not**
  contain the export sha256 line c19 queue §1.3's command would
  have teed; the binding is by RESULT values + timing only. Re-tee
  with `sha256sum` in the patch slot, or record the sha in the slot
  report: export sha256
  `362d96ad40d93ed328517e0140c2a65611fae00a3997c097f0b48f98e6c542a2`).
  Header: branch `B`, grh=true, iso_used=1, disk 4 mod 8,
  N_pair=[200,210], constancy 8, reps [4,12,20,28],
  `selmer_json_sha256=af8a7938…3286` = frozen Selmer ✓. Selmer:
  kerDim=s=6, localDim=39, d0Coords=`[1,0,1,0,0,0]`, depUsed=0,
  isoUsed=1, kerDimUpper=7, kerDimNoIsoRows=6 (both top-level, as
  the queue guessed), certifyMode/Result=0/0. q sigmaMatrix/sigmaD0/
  testLabels identical to Selmer; labels skip a29/a34/a37/a40
  (39 labels, gaps are data). `imSigmaBasis` ≠ sigma columns but
  span-equal (author GF(2) ranks: cols/im/union = 6/6/6), so exactly
  one RREF warning is expected. |Y|=4, duplicate-free, depth=1 —
  no per-element split, no constancy split. The queue's §0 guesses
  all held.
- t4: as t5 queue §5 (Selmer `5303c364…8818`, kerDim=s=1,
  localDim=9, branch `zone3`, certify 2/1, iso/dep 0/0). No q export.
- Name collisions: none. `zero11`, `zero39`, `sigmaCols5/19`,
  `sigmaD0_5/19`, `pi2Gamma5/19`, `qSet5/19`, `testLabels5/19` are
  all absent from the current bridge.

## 1. What each queue gets right (confirmed against code)

- t5 §1 trap is real: `validate_selmer` L193 and `validate_q` L299
  both hard-check branch against spec; `branch="A"` refuses,
  `branch="zone3"` alone disables every `branch == "A"` behaviour
  site (L307 grh=null, L345 certify backing, L534 data header,
  L604 shape Nodup, L994 extended doc, L1118 selmer-mandatory).
  The `CERTIFY_BACKED = {"t5","t6","t8"}` decoupling is the correct
  fix and touches exactly the sites listed.
- C19 §0 trap is real: `ker_theorem` else-branch (L634–639) prints
  "GRH-free input; depUsed = …" for any non-C7/C13 curve — false at
  C19 (GRH-ambient, isoUsed=1). `data_section` else-branch (L542–544)
  is generic-safe but label-free; C19 needs its own branch.
- Both provenance-gate designs (exact-int `expected_iso_used`/
  `expected_dep_used`, C19 additionally kerDimUpper=7/
  kerDimNoIsoRows=6/certify 0/0) are sound and, gated on spec-field
  presence, leave C7/C13/t6/t8 behaviour unchanged. Both q headers
  carry `iso_used` (t5: 0, C19: 1), so the agreement check both
  queues propose will actually fire-able, not vacuous.
- Append-last ORDER, selmer-mandatory for both new curves, shape
  Nodup for both (both Y duplicate-free), generic cond2 theorems
  (t5: 2 excluded; C19: 62 excluded, enumeration length 64),
  mutation-test discipline (re-pin q header sha when mutating
  Selmer) — all confirmed correct shapes.

## 2. Merge conflicts — resolve exactly like this in one combined patch

1. **ORDER.** t5 queue: `c7,c13,t6,t8,t5` then `t4` after t5.
   C19 queue: `c7,c13,t6,t8,c19`. Combined:
   `ORDER = ["c7","c13","t6","t8","t5","c19","t4"]` — emitted
   curves contiguous in landing order, t4 (selmer-only, never a
   curve) last so it can never interleave into render loops.
   Header curve list reads "C7, C13, t6, t8, t5, C19" (accepted
   artefact, both queues' precedent). Docstring canonical command
   updated once, with both new lines.
2. **Counts.** Combined emit: 26 + 7 + 7 = **40 theorems**, not 33.
   Warnings: 6 existing + t5 grh=null + C19 RREF = **8**, not 7.
   Any slot report quoting 33/7 for the combined emit is quoting a
   single-curve queue — stop. (Staged /tmp emits, §3, still give
   33/7 each and are the attribution check.)
3. **Header gates.** Both queues claim gate 4. Numbering is dynamic
   (`gate` counter, L903–939), so emit t5 gate then C19 gate (ORDER
   order) ⇒ gates 4 and 5; existing gates 1–3 verbatim. Note gate 3
   ("t6/t8 verifier must be on record") is now stale —
   `stoll_q_t6_verify.log`/`stoll_q_t8_verify.log` both `ok=1`.
   Fixing it is header churn: do it only **after** the §3
   byte-identical regression is recorded, and re-baseline
   explicitly (t5 queue §3.4 note); never let it ride in silently.
4. **`allCoeffs` doc (the sharpest conflict).** C19 queue §2.6(d)
   rewrites `ALLCOEFFS_DOC_EXTENDED` "s ≤ 3" → "s ≤ 6"; t5 queue
   §3.8 requires the patched generator on canonical 4-curve inputs
   to be **byte-identical** to the current bridge. Naively editing
   the constant breaks that regression (t6/t8 present ⇒ extended
   doc ⇒ churned line). Resolve by selecting the doc on max s
   present: legacy (s≤2 text) / extended (s≤3 text, byte-identical
   to today) / new s≤6 text only when a curve with s>3 (C19) is
   present. `render`'s `extended` flag (L994) becomes
   max-s-based, subsuming t5 queue's CERTIFY_BACKED version
   (t5-only emit at s=2 still gets the s≤3 doc — true, as t5 queue
   notes). This also keeps a C19-only emit's churn to exactly the
   one doc line C19 queue predicts.
5. **Predicate unification at shared sites.** Do not stack the two
   queues' predicates (`branch=="A"` → CERTIFY_BACKED from t5;
   "Branch A or C19" from C19) as nested special cases. One
   predicate per site:
   - grh=null relaxation + certify backing (L307, L345):
     `key in CERTIFY_BACKED` only. C19 (grh=true spec) must refuse
     null/false — mutation-test the leak explicitly (§3).
   - selmer-mandatory (L1118): `key in CERTIFY_BACKED or key == "c19"`,
     with the t4 q-refuse checked **first** (its message is
     distinct: selmer-only vacuity, not missing-Selmer).
   - shape Nodup (L604): `(key in CERTIFY_BACKED or key == "c19")
     and y_nodup`. C7/C13 shapes byte-identical.
   - `data_section` (L530–544): c13 branch / CERTIFY_BACKED branch
     (t6/t8 bytes unchanged, t5 inherits) / c19 branch
     (GRH-ambient + isoUsed=1 + kerDimUpper=7) / generic else.
   - `ker_theorem` (L626–639): c7 / c13 / CERTIFY_BACKED
     ("GRH-free input; depUsed = …", t6/t8 bytes unchanged) / c19
     ("GRH-ambient + isoUsed = 1 input; see header gates") /
     **neutral generic fallback** (no GRH sentence at all) so the
     next curve cannot inherit either claim — t5 queue §3.2's
     C19-lesson point, applied to both directions.
   - render cond2 paras (L1041–1065): keep the t6/t8 para keyed on
     `keys & {"t6","t8"}` with names/excl filtered to t6/t8
     **explicitly** — if it is re-keyed on CERTIFY_BACKED, t5 gets
     swept into the "s = 3 — six non-π₂(Γ) members" sentence, which
     is false at t5 (s=2, two members). Add t5 para and C19 para
     (62 members) as separate conditional paras, ORDER order.
   - header evidence shape (L951–973): generic branch is right for
     t5 (no GRH suffix; scope lives in gate 4 + scope_note line);
     extend for C19 with `+ isoUsed = 1 (kerDimUpper = 7)` per
     C19 queue §2.6(c). Also flag: header intro L834 "(+ S1b and
     GRH at C13)" becomes misleading once C19 (GRH + iso) is in
     the file — neither queue mentions it. Make it conditional on
     c19 presence (e.g. "GRH at C13/C19, iso row at C19"), churn
     confined to emits containing C19, regression unaffected.
6. **Registry-row completeness.** Existing code indexes
   `spec["sigma_cols_note"]`, `spec["sigma_d0_note"]`,
   `spec["labels_note"]` unconditionally (L546–578); C19 queue's
   row sketch omits all three ⇒ KeyError on first emit. t5 queue's
   row is complete; give C19 the same fields (labels_note should
   record the a29/a34/a37/a40 gaps, mirroring t5's a8 note).
   `scope_note` (t5) and kerDimUpper extra line (C19) must be
   `.get`-gated so existing curves emit byte-identically.
   `validate_selmer` must return `ker_dim_upper`/`ker_dim_no_iso`
   (top-level fields confirmed present at C19; t5 kerDimUpper=2,
   kerDimNoIsoRows absent — do not gate t5 on either).
   t4 row: `tag=None, disk=None` is safe **only** because main
   refuses `--t4` before `validate_q`; `header_text` L877 indexes
   `spec['disk'][1]` and would crash if t4 ever became a curve —
   the refuse is load-bearing, mutation-test it (§3).

## 3. Findings beyond both queues

**Finding A — diag exports pass A1–A6 for both curves; add an
N_pair (or q-sha) spec gate.** Author-checked: t5 diag
(`stoll_q_t5_diag_v6_n1400_export.json`, N=1400/1410) and C19 diag
(`stoll_q_c19_diag_v6_n500_export.json` sha256 `5c3c14f2…9c29`,
N=500/510) carry the same branch/grh/iso_used/disk/Selmer-sha-pin/
sigma/Y shape as prod. The generator has no N_pair gate and no
q-export sha pin, so either diag fed as `--t5`/`--c19` would emit.
t5 queue accepts this (external sha pin §2.1 is the guard); C19
queue §2.7 says if the diag passes A1–A6 "main must add an explicit
guard before emit" — it does pass, so that condition has triggered.
Cheapest guard consistent with both queues: `expected_n_pair` spec
field (t5 `[900,910]`, C19 `[200,210]`, unset elsewhere) checked
exact in `validate_q`. A prod re-run at a different N then refuses
for human re-pinning — same discipline as isoUsed. Mutation-test:
both diags refuse; prod emits.

**Finding B — explicit-`grh=false` certify gate is weaker than the
null gate.** L307–312 (null) requires certifyMode==2 +
`type(certify_result) is int` + result==1 + `"grh" in header`.
L345–349 (backing gate, fires when grh=false is written explicitly)
requires only `certify_result == 1` — so `grh=false` with
certifyMode=1, or `certifyResult=true` (bool), emits today for
t6/t8 and would for t5. No live input triggers it (all certify
2/1 ints), but the combined patch touches this site anyway:
strengthen L345 to the same mode/type/result triple, keyed on
CERTIFY_BACKED. Regression must stay byte-identical (it will:
t6/t8 inputs satisfy the stronger gate).

**Finding C — provenance gates belong in `validate_selmer`, not
`validate_q`.** C19 queue allows either; t5 queue is ambiguous.
Selmer-only mode (`--t4-selmer`, `--t5-selmer`, `--c19-selmer`)
prints `gates=PASS` from `validate_selmer` alone — if
iso/dep/kerDimUpper/certify expectations are checked only in
`validate_q`, a drifted Selmer still prints PASS in the exact
pre-check both queues prescribe. Put all spec-expectation checks
in `validate_selmer` (exact-int, bool rejected); keep only the
q-header `iso_used` agreement check in `validate_q`.

Minor: CERTIFY_BACKED data header prints "GRH-free (bnfcertify=1)"
while the backing is certifyMode=2 — inherited wording, true in
substance (mode 2 ⊇ mode 1), but t5's header gate already quotes
2/1 precisely; leave t6/t8 bytes alone, do not "fix" in this patch.

## 4. Required test matrix for the combined patch slot

All light Python, `/tmp` copies/`--out` only, recorded in slot
report; mutated-Selmer cases re-pin q header sha (patch-audit
method). Union of both queues' matrices plus the cross terms:

- *Regression:* canonical 4-curve inputs ⇒ byte-identical,
  sha256 `2f5b94d1…231` (proves §2.4/§2.5/Finding B churn-free).
- *Staged positives:* +t5 only ⇒ 33 theorems, warnings=7 (t5
  grh=null; no RREF); +C19 only ⇒ 33 theorems, warnings=7 (C19
  RREF; depth=1, |Y|=4 in RESULT); combined ⇒ **40 theorems,
  warnings=8**, RESULT order `C7 C13 t6 t8 t5 C19` with
  `t5(s=2,|Y|=4,d0Coords=[0, 1]) C19(s=6,|Y|=4,d0Coords=[1, 0, 1, 0, 0, 0])`.
  `--check` PASS after combined emit; existing blocks byte-identical
  and in place; new names exactly as both queues list.
- *Selmer-only:* `--t5-selmer`, `--c19-selmer`, `--t4-selmer` lines
  exactly as the queues prescribe (C19: `isoUsed=1 certify=0/0
  sha256=af8a7938…3286`), exit 0, nothing emitted.
- *Refusals* (exit 1, `--out` untouched): t5 grh=true; t5 grh=null
  with certifyMode=1 / grh key deleted / branch mutated to `"A"`
  in either JSON; **C19 grh=null and grh=false** (relaxation-leak
  cross term); C19 Selmer isoUsed=0, isoUsed=true, depUsed=1,
  kerDimUpper=6, kerDimNoIsoRows≠6, certifyResult=1; t5 Selmer
  isoUsed=1, depUsed=1; `--t5`/`--c19` without `--*-selmer`;
  `--t4 <anything>` (selmer-only message); **both diag exports**
  as `--t5`/`--c19` (Finding A gate); sigma bit-flip and Y
  bit-flip/truncation per curve (A2/A4/A5); swapped t5↔C19 Selmer
  files (sha pin).
- Then main-only serialized Lean check + axiom gate over all 40
  theorems (union of both queues' §6/§4 lists; `cond2_t5`,
  `cond2_t5_excluded`, `cond2_c19`, `cond2_c19_excluded` ⊆
  {propext}, shape/ker/sigmaD0/enumeration none; red flags as
  queued) + /tmp mutations (flip `sigmaCols5`/`sigmaCols19` bit;
  append excluded element to `qSet5`/`qSet19`). No subagent runs
  Lean. Claim wording: each queue's labelled sentence separately —
  t5 zone3/`closed_small_t` slice, second kernel vector
  UNIDENTIFIED, unconditional via certify 2/1; C19 modulo GRH +
  ALGEBRAIC-B2a iso row, kerDimUpper=7 quoted, never bare kerDim=6.
  Neither curve closed; t4 vacuity recorded, not in bridge.

## 5. Refuse / stop conditions

- Any §0 sha/RESULT drift, diag substituted for prod, or C19
  verify log re-tee showing a different export sha than
  `362d96ad…542a2`: stop, re-queue.
- Regression not byte-identical, staged/combined counts ≠
  33/7, 33/7, 40/8, `--check` drift, existing-block churn:
  stop before the Lean slot; never hand-edit the `.lean`/JSONs.
- `--allow-synthetic`/`--allow-y-missing-pi2` banned for prod emit.
- t4 section in the bridge, or any claim beyond the queues'
  ceilings: stop-the-line.
- Commit/push/submit: Jason approval first, always.

## Friction footer

- Slowed by: the two queues each assume sole-fifth-curve status,
  so every count (ORDER tail, gate number, theorems, warnings)
  needed re-derivation for the combined patch, and C19's state had
  moved since its queue was written (prod landed depth=1/|Y|=4,
  verifier PASS) — §0 had to be re-derived from logs/JSONs before
  the queues could even be compared. The C19 verify log also lacks
  the sha256 line its own queue prescribed, weakening the binding
  the audit wanted to check.
- Guessed: one combined patch + staged /tmp emits is preferable to
  two sequential fifth-curve patches (one serialized Lean check,
  attribution preserved by staging); `expected_n_pair` is an
  acceptable new frozen spec field rather than relying on external
  sha-pin discipline alone; max-s doc selection is the intended
  reading of the two queues' conflicting allCoeffs/regression
  requirements.
- Rule that would help: when two queue sheets target the same
  generator, the second sheet should state its interaction with
  the first (ORDER tail, gate numbering, theorem/warning counts,
  shared predicate sites) or explicitly declare "sole next curve,
  re-queue if another lands first" — merge conflicts here were
  all in bookkeeping, not mathematics, and a five-line interaction
  note in either queue would have pre-resolved them. Verifier
  slots should always tee the export sha256 with the RESULT line.
