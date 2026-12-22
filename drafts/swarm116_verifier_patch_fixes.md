# swarm116 — C19 verifier patch: exact corrected text (B1/B2 fixes)

Date: 2026-12-21. Light audit, read-only except this file: no
verifier edit, no git/Lean/GHA/CAS. Subject:
`drafts/swarm116_c19_verifier_mutation_spec.md` §2–§4 as
corrected by `drafts/swarm116_verifier_patch_review.md` §1
(blockers B1/B2), §2 (non-blocking corrections), §4 (landable
form). Below is the **exact text main lands** in
`drafts/generic_selmer_verifier.py` — five hunks, anchors
checked unique against the current tree (1401 lines; patch
still unlanded, `ker_no_iso_recomp` absent). H2 OPEN; GRH=1,
`delta_paid=0`, `closes=0` unchanged; iso not discharged.

## 0. What changed vs spec §2, and why

- **B1 (labels shadowed):** note uses `want_labels` (l.703,
  checked `== rowLabels` l.706), never `labels` (rebound to
  `poolLabels` l.918). Fixture note reads
  `isoRows=['loc3_1']` instead of `IndexError` (row 7 vs pool
  len 3); C19 reads `loc2_18`, not pool label #25.
- **B2 (unbound on skip):** `ker_no_iso_recomp = None`
  sentinel; note/equality/absent-field-warn all gated on
  `is not None`. M3 (order broken, field present) now yields
  the `"witness->row mapping undefined"` error, no
  `NameError`; malformed-M likewise reports its shape error.
- Review §2 folded in: order-error trigger narrowed to
  `fam_counts["iso"] > 0` (field-present/no-iso still
  recomputes + equality-checks, C13 path; shuffled legacy
  export does not newly fail); `isinstance(w, dict)` guards
  in both comprehensions (non-dict witness already errored
  ll.792–794, treated as `v=None`, family≠iso); note gated to
  field-or-iso (no churn on the 16 exports with neither);
  header says "under grouped witness order" (residual trust:
  within-place witness↔row order and the `family=="iso"`
  labels stay exporter-asserted, ALGEBRAIC-B2a warning kept).

Safety of the note indexing, for the record: recomp is
computed only when `grouped or not fam_counts["iso"]`;
grouped ⇒ `len(wit) = sum(spans) = local_total` (spans
validated, early return ll.647–653), so every iso row
`≤ 1+len(primes)+local_total-1 = len(want_labels)-1`;
no-iso ⇒ `iso_rows=[]`. `keep ⊆ range(ambient)` and `okM`
gives M ambient×ambient (l.709), so `M[i]` is safe.

## 1. Hunk A — header doc (replace ll.52–53)

```diff
-  kerDimNoIsoRows/depUsed cross-checked when present (quote
-  kerDimUpper, not bare kerDim, when iso rows are used);
+  kerDimNoIsoRows recomputed from localMatrix minus
+  iso-labelled rows under grouped witness order and required
+  equal when present, depUsed cross-checked when present
+  (quote kerDimUpper, not bare kerDim, when iso rows are
+  used);
```

## 2. Hunk B — recompute block (insert after l.990, before `dep_used = ...` l.991)

Existing range check ll.984–990 stays untouched above it.

```python
    # kerDimNoIsoRows recompute: delete iso-labelled rows.
    # Witness i maps to row 1+len(primes)+i only under grouped
    # witness order (descentPrimes order, matching rowLabels);
    # within-place order and the family=="iso" labels themselves
    # stay exporter-asserted (ALGEBRAIC-B2a). NOTE: `labels` was
    # rebound to poolLabels at the iso branch above -- the row
    # labels for the note are `want_labels`, never `labels`.
    ker_no_iso_recomp = None
    if ker_no_iso is not None or fam_counts["iso"]:
        grouped = [w.get("v") if isinstance(w, dict) else None
                   for w in wit] == \
            [p for p in primes for _ in range(spans[str(p)])]
        if fam_counts["iso"]:
            rep.check(grouped,
                      "localWitnesses not grouped by descentPrimes "
                      "order: witness->row mapping undefined, "
                      "kerDimNoIsoRows not recomputable")
        if okM and (grouped or not fam_counts["iso"]):
            iso_rows = [1 + len(primes) + i
                        for i, w in enumerate(wit)
                        if isinstance(w, dict)
                        and w.get("family") == "iso"]
            keep = [i for i in range(ambient) if i not in iso_rows]
            ker_no_iso_recomp = ambient - rank_f2([M[i] for i in keep])
            rep.note(f"kerDimNoIsoRows recomputed={ker_no_iso_recomp} "
                     f"field={ker_no_iso!r} "
                     f"isoRows={[want_labels[i] for i in iso_rows]} "
                     f"rankNoIso={ambient - ker_no_iso_recomp}")
    if ker_no_iso is not None and ker_no_iso_recomp is not None:
        rep.check(ker_no_iso == ker_no_iso_recomp,
                  f"kerDimNoIsoRows: field {ker_no_iso!r} != recomputed "
                  f"ambientDim-rank(M minus iso rows)="
                  f"{ker_no_iso_recomp}")
    elif ker_no_iso is None and fam_counts["iso"] \
            and ker_no_iso_recomp is not None:
        rep.warn("iso witnesses present but kerDimNoIsoRows absent; "
                 "recomputed value in note line, quote that, not "
                 "kerDimUpper arithmetic")
```

Edge behaviour (all measured, §5): field+iso+grouped →
note+equality; field absent+iso+grouped → note+warn;
field+no-iso (any order) → note+equality, no order error;
iso+ungrouped → order error only, no note/equality/warn, no
crash (M3); `okM` false → no recomp, shape error stands;
neither field nor iso → no note, no churn.

## 3. Hunk C — B1 regression assert (insert before l.1191 `# C7-style ...`)

```python
    expect("kerDimNoIsoRows note recomputed=3 isoRows loc3_1",
           any("kerDimNoIsoRows recomputed=3 field=3 "
               "isoRows=['loc3_1'] rankNoIso=5" in n
               for n in rep.notes))
```

## 4. Hunks D+E — substring helper + M1–M3

Hunk D: insert before l.1207 (`fam_mutated("quadpair with
fabricated y0", ...)`), after `fam_mutated` def ll.1202–1205:

```python
    def fam_mutated_msg(name, fn, substring):
        mut = copy.deepcopy(fam_export)
        fn(mut)
        expect(name, any(substring in e
                         for e in verify(mut).errors))

```

Hunk E: insert before l.1248 (`fam_mutated("ALGEBRAIC-B2a
flag dropped", ...)`), keeping ll.1246–1247 out-of-range
mutation above it:

```python
    fam_mutated_msg("kerDimNoIsoRows in-range mismatch (M1)",
                    lambda m: m.update(kerDimNoIsoRows=2),
                    "kerDimNoIsoRows: field 2 != recomputed")
    def _flip_norm3(m):
        row = m["kernelCert"]["localMatrix"][2]
        row[2] = 1 - row[2]
    fam_mutated_msg("essential non-iso row flip (M2)", _flip_norm3,
                    "kerDimNoIsoRows: field 3 != recomputed "
                    "ambientDim-rank(M minus iso rows)=4")
    def _swap_wit34(m):
        wit = m["localWitnesses"]
        wit[3], wit[4] = wit[4], wit[3]
    fam_mutated_msg("witness order broken (M3)", _swap_wit34,
                    "witness->row mapping undefined")
```

M3 is the B2 regression test: substring error, no traceback.
Do not sync `verify_t16_v4.py`/`verify_t17_v4.py` forks in
the same edit (spec §2.5); if main syncs later, B1/B2 fixes
port too — the l.918-equivalent shadowing exists in both.

## 5. Validation (in-memory only, timeout 300, nothing written)

Exact hunks A–E applied by string
replacement (each anchor asserted unique) to the current
file text, `exec`d in memory — verifier file untouched:

- `self_test()` exit 0, PASS, incl. new lines: B1 note
  assert ok, M1/M2/M3 substring asserts ok, all pre-existing
  expects unchanged.
- C19: `errors=[]`, note exactly `kerDimNoIsoRows
  recomputed=6 field=6 isoRows=['loc2_18'] rankNoIso=46`.
- C13: `errors=[]`, `recomputed=2 field=2 isoRows=[]
  rankNoIso=43`.
- t16 v3: `errors=[]`, `recomputed=3 field=None
  isoRows=['loc2_14', 'loc2_15'] rankNoIso=53` + absent-field
  warning. t17 v3: `errors=[]`, `recomputed=5 field=None
  isoRows=['loc2_15', 'loc2_16'] rankNoIso=26` + warning.
- Malformed probes: C13 with `localWitnesses[0]="junk"` →
  no crash, 2 errors (pre-existing shape/count), note still
  emitted; C13 witnesses reversed (no iso, field present) →
  `errors=[]` (trigger narrowing works as intended).

Acceptance for the landing edit = spec §4 commands +
review §4 additions (M3 substring with no traceback; fixture
note `isoRows=['loc3_1']`). Any traceback = patch bug, stop.
Landing makes `kerDimNoIsoRows=6` verifier-recomputed under
grouped witness order; ALGEBRAIC-B2a warning remains, iso
not discharged, no GRH/delta/closes change, no cap/slot
authorised.

RESULT swarm116_verifier_patch_fixes exact_hunks=A_header_grouped_order,B_recompute_insert_after_l990,C_B1_note_assert,D_fam_mutated_msg,E_M1_M3 B1=want_labels_never_labels_l918_shadow B2=None_sentinel_gates_note_equality_warn_M3_substring_no_NameError folded=trigger_iso_only,dict_guards,note_gated_field_or_iso,header_residual_trust validated_in_memory=self_test_PASS_M1_M2_M3_B1_ok C19_note=recomputed6_field6_loc2_18_rank46_errors0 C13=2of2_rank43 t16=3_warn t17=5_warn malformed_nondict_no_crash shuffled_noiso_field_passes verifier_edited=0 iso_discharged=0 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material — review §4 already enumerated
  every fix; the only extra work was proving note-index
  safety on malformed wit/ambient (grouped ⇒ bounded) so
  Hunk B needs no extra guard.
- Guessed: nothing — all five hunks measured in-memory
  against the real artefacts, not eyeballed.
- Rule that would help: corrected-patch notes ship the exact
  hunks plus an in-memory apply-and-run transcript (anchors
  asserted unique), so main lands by paste, not re-derivation
  — measure: next patch-fix note contains hunks + PASS line.
