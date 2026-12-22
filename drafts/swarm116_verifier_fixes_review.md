# swarm116 — review of verifier patch fixes (hunks A–E)

Date: 2026-12-21. Light audit, read-only except this file: no
verifier edit, no git/Lean/GHA/CAS. Subject:
`drafts/swarm116_verifier_patch_fixes.md` against current
`drafts/generic_selmer_verifier.py` (1401 lines, patch still
unlanded: `ker_no_iso_recomp`/`fam_mutated_msg` count 0).
H2 OPEN; GRH=1, `delta_paid=0`, `closes=0`; iso not discharged.

## 0. Verdict

**Land A, C, D, E verbatim; land B with one gate change.**
Every anchor, line citation, and §5 validation claim
replicates exactly (§1–§2), but B as written crashes on one
malformed input class its own safety proof claims to cover
(§3). The fix is a two-line restructure, validated in-memory
with all §5 results unchanged (§4). Severity is low — the
input already errors — but the note's acceptance rule is
"any traceback = patch bug", and the review's dict-guard fix
was explicitly about not crashing on malformed witnesses.

## 1. Anchors / hunks — all verified unique and correctly placed

- A: old text ll.52–53 occurs exactly once; replacement is
  doc-only, says "under grouped witness order", keeps
  depUsed/kerDimUpper wording. Net +3 lines.
- B: anchor `dep_used = data.get("depUsed")` l.991 unique;
  range check ll.984–990 untouched above. All names used are
  in scope at insertion: `ker_no_iso` l.984, `fam_counts`
  l.781, `wit` l.773 (coerced `[]` if non-list), `primes`
  l.587, `spans` l.646 (validated, early return ll.650–653,
  so `spans[str(p)]` cannot KeyError), `ambient` l.551
  (positive int, early return), `okM`/`M` ll.700/709
  (`check_f2_matrix` enforces ambient×ambient when `okM`),
  `want_labels` l.703, `rank_f2` l.148, `rep.note/check/warn`.
  B1 fix correct: note uses `want_labels`, never `labels`
  (rowLabels l.702, rebound to poolLabels l.918). B2 fix
  correct: `None` sentinel gates note/equality/warn.
- C: anchor l.1191 unique; `rep` there is the fam_export
  report (l.1184), fixture iso witness is index 4 at v=3,
  row `1+2+4=7` = `loc3_1` in `want_labels` (poolLabels
  len 3 — the original B1 IndexError). Assert text matches
  the emitted note byte-for-byte (measured, §2).
- D: anchor l.1207 unique, after `fam_mutated` def
  ll.1202–1205 + blank l.1206; helper mirrors `fam_mutated`
  with substring check. E: anchor l.1248 unique, keeps
  out-of-range mutation ll.1246–1247 above. M2 flips
  `localMatrix[2]` = `norm_3` row; M3 swaps wit[3] (v=2) and
  wit[4] (v=3, iso), breaking grouped order. Fork warning
  stands: shadowing line exists in `verify_t16_v4.py` l.935
  and `verify_t17_v4.py` l.960; do not sync in same edit.
- Note-gating denominator verified: 20 dict-`betaSpanDims`
  witness JSONs in `drafts/`, 16 with neither field nor iso,
  exactly 4 triggering (C13/C19/t16/t17) as claimed.

## 2. Validation claims — independently replicated

Exact hunks A–E extracted from the fixes note, anchors
asserted unique, applied by string replacement, `exec`d
in memory (patched file 1466 lines; verifier untouched),
timeout 300:

- `self_test()` exit 0, PASS, incl. B1 note assert and
  M1/M2/M3 substring asserts; pre-existing expects unchanged.
- C19 (sha256 `af8a7938…`): errors=[], note exactly
  `kerDimNoIsoRows recomputed=6 field=6 isoRows=['loc2_18']
  rankNoIso=46`. C13: errors=[], `recomputed=2 field=2
  isoRows=[] rankNoIso=43`. t16 v3: `recomputed=3 field=None
  isoRows=['loc2_14', 'loc2_15'] rankNoIso=53` + absent-field
  warning, errors=[]. t17 v3: `recomputed=5 field=None
  isoRows=['loc2_15', 'loc2_16'] rankNoIso=26` + warning,
  errors=[].
- Malformed probes as claimed: C13 `localWitnesses[0]="junk"`
  → no crash, 2 errors (shape + v=2 count), note emitted;
  C13 witnesses reversed (no iso, field present) →
  errors=[], note+equality, no order error.
- Extra edges measured: `okM` false + field present → shape
  error only, no note/equality/warn; iso+ungrouped+field
  absent (C19 reversed, field deleted) → order error only,
  no note/warn, no crash. Edge table in fixes §2 holds for
  every case except §3 below.

## 3. Blocker (small): `fam_counts["iso"]==0` does not imply `iso_rows==[]`

The safety proof (fixes §0) argues the no-iso branch is safe
because `iso_rows=[]`. False for malformed witnesses: the
counting loop `continue`s on bad `v` at ll.796–798, *before*
`fam_counts[fam] += 1` at l.805, so a raw
`{"v": 999, "family": "iso", ...}` witness is invisible to
`fam_counts` but visible to B's `iso_rows` comprehension
(which checks only `family`). With the field present, B
recomputes (`grouped or not fam_counts["iso"]`), and:

- appended beyond the row budget (C13 + bad-v iso witness):
  **IndexError** in the note (`want_labels[46]`-style index
  past end) — measured crash, contradicting "field+no-iso
  (any order) → note+equality" and the no-crash-on-malformed
  intent. The pre-existing v/count errors never get reported.
- in-bounds (C13 wit[0] replaced): no crash, but note prints
  a spurious `isoRows=['loc2_1']` and equality is checked
  against a mapping the order check never validated.

Grouped branch is genuinely safe (grouped ⇒
`len(wit)=local_total` ⇒ iso rows bounded by
`len(want_labels)-1`); `keep ⊆ range(ambient)` + `okM`
make `M[i]` safe as claimed. Only the ungrouped/no-counted-iso
corner is wrong.

## 4. Landable B (exact delta) + regression probe

Hoist `iso_rows` above the gate and gate on it, not on
`fam_counts`:

```python
        iso_rows = [1 + len(primes) + i
                    for i, w in enumerate(wit)
                    if isinstance(w, dict)
                    and w.get("family") == "iso"]
        if okM and (grouped or not iso_rows):
```

(replacing `if okM and (grouped or not fam_counts["iso"]):`
plus the inner `iso_rows = ...` block; rest of B unchanged.
Order-error trigger stays `fam_counts["iso"]` — bad-v input
already carries its v/count errors, no new error needed.)
Validated in-memory: self-test PASS; C19/C13/t16/t17 notes
byte-identical to §2; non-dict and reversed probes unchanged;
bad-v appended → 2 errors, no note, no crash; bad-v in-bounds
→ 2 errors, no spurious note.

Add one regression assert after the `c13_like` expect
(l.1200) — `fam_mutated` on `fam_export` cannot regress this
(its counted iso fires the order error first):

```python
    bad_v_iso = copy.deepcopy(c13_like)
    bad_v_iso["localWitnesses"].append(
        {"v": 999, "family": "iso", "poolExponents": [1],
         "poolLabels": ["x"]})
    expect("bad-v raw iso witness: errors, no crash",
           bool(verify(bad_v_iso).errors))
```

Acceptance otherwise as fixes §5 + review §4. Landing still
only makes `kerDimNoIsoRows=6` verifier-recomputed under
grouped witness order; ALGEBRAIC-B2a warning remains, iso
not discharged, no GRH/delta/closes change.

RESULT swarm116_verifier_fixes_review verdict=land_A_C_D_E_verbatim_B_with_gate_fix anchors=all_unique_lines_exact B1_want_labels_B2_sentinel_confirmed validation_replicated=self_test_PASS_M1_M2_M3_B1 C19=recomputed6_loc2_18_rank46 C13=2_rank43 t16=3_warn t17=5_warn nondict_no_crash reversed_noiso_passes neither=16of20 blocker=fam_counts_iso0_not_imply_iso_rows_empty_bad_v_continue_ll796_798_before_count_l805 appended_bad_v_raw_iso_field_present=IndexError_note inbounds=spurious_isoRows_label fix=hoist_iso_rows_gate_grouped_or_not_iso_rows_validated_all_notes_unchanged regression=c13_like_bad_v_append_assert verifier_edited=0 iso_discharged=0 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material — hunks were machine-extractable
  from the fixes note, so replication was paste-free; the only
  extra work was probing malformed corners beyond §5's list,
  which is where the blocker lived.
- Guessed: nothing — every claim above re-measured in-memory
  against the current tree and artefacts; the §4 delta was
  run, not eyeballed.
- Rule that would help: safety proofs for verifier patches
  must state what each counter does *not* count (early
  `continue`s before increment) — measure: next patch note's
  proof names the counting loop's skip paths for every
  `fam_counts`-style gate it relies on.
