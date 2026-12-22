# swarm116 — verifier gate fix: exact FIND–REPLACE + regression

Date: 2026-12-21. Light audit, read-only except this file: no
verifier edit, no git/Lean/GHA/CAS. Subject: the sole blocker in
`drafts/swarm116_verifier_fixes_review.md` §3–§4 against hunk B of
`drafts/swarm116_verifier_patch_fixes.md`. Current
`drafts/generic_selmer_verifier.py` is 1401 lines and the A–E patch
is still unlanded (`ker_no_iso_recomp`/`fam_mutated_msg` absent), so
the FIND text below is in **hunk B as drafted**, not in the current
verifier: main lands B′ (§2, B with the §1 replacement already
applied) directly, plus A/C/D/E verbatim from the fixes note and
the §3 regression. H2 OPEN; GRH=1, `delta_paid=0`, `closes=0`;
iso not discharged.

## 0. Blocker recap (one line)

`fam_counts["iso"] == 0` does **not** imply no raw iso witness:
the counting loop `continue`s on bad `v` at ll.796–798, before
`fam_counts[fam] += 1` at l.805, so `{"v": 999, "family": "iso", …}`
is invisible to `fam_counts` but visible to hunk B's `iso_rows`
comprehension (family-only check). Gating recompute on
`grouped or not fam_counts["iso"]` then recomputes ungrouped:
appended past the row budget it `IndexError`s in the note's
`want_labels[i]`; in-bounds it prints a spurious `isoRows` label
and equality-checks an unvalidated mapping. Re-measured here
in-memory: old gate + appended bad-v iso on the `c13_like` shape
→ `IndexError: list index out of range`, pre-existing v/count
errors never reported.

## 1. Exact FIND–REPLACE (inside hunk B)

FIND (exact, occurs once in hunk B):

```python
        if okM and (grouped or not fam_counts["iso"]):
            iso_rows = [1 + len(primes) + i
                        for i, w in enumerate(wit)
                        if isinstance(w, dict)
                        and w.get("family") == "iso"]
```

REPLACE:

```python
        iso_rows = [1 + len(primes) + i
                    for i, w in enumerate(wit)
                    if isinstance(w, dict)
                    and w.get("family") == "iso"]
        if okM and (grouped or not iso_rows):
```

That is the whole gate fix: hoist `iso_rows` above the gate and
gate on the raw list, not on the counter. Nothing else in B
changes semantically. In particular the order-error trigger stays
`fam_counts["iso"]` (a bad-v witness already carries its v/count
errors; no new error), the `None` sentinel (B2) and `want_labels`
note (B1) are untouched, and the note/equality/warn gating below
is untouched. §2 adds a 5-line comment recording why, so the next
editor does not "simplify" the gate back to `fam_counts`.

Corrected safety proof (replaces fixes §0's last paragraph):
recompute runs only when `grouped or not iso_rows`. Grouped ⇒
`len(wit) = sum(spans) = local_total` (spans validated, early
return ll.647–653), so every iso row
`≤ 1+len(primes)+local_total-1 = len(want_labels)-1`. Not grouped
⇒ `iso_rows == []` by the gate itself, so the note prints
`isoRows=[]` and indexes nothing. `keep ⊆ range(ambient)` and
`okM` gives M ambient×ambient, so `M[i]` is safe. The counter
`fam_counts` is now used only where its skip semantics are
correct: triggering the order error and the absent-field warning
for *counted* (valid-v) iso witnesses.

## 2. Hunk B′ — full landable text (insert after l.990, before `dep_used = ...` l.991)

```python
    # kerDimNoIsoRows recompute: delete iso-labelled rows.
    # Witness i maps to row 1+len(primes)+i only under grouped
    # witness order (descentPrimes order, matching rowLabels);
    # within-place order and the family=="iso" labels themselves
    # stay exporter-asserted (ALGEBRAIC-B2a). NOTE: `labels` was
    # rebound to poolLabels at the iso branch above -- the row
    # labels for the note are `want_labels`, never `labels`.
    # Gate on raw iso_rows, NOT fam_counts["iso"]: the counting
    # loop continues on bad v (ll.796-798) before incrementing
    # fam_counts (l.805), so a raw bad-v iso witness is invisible
    # to fam_counts but visible here; gating on fam_counts would
    # recompute ungrouped and index want_labels out of range.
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
        iso_rows = [1 + len(primes) + i
                    for i, w in enumerate(wit)
                    if isinstance(w, dict)
                    and w.get("family") == "iso"]
        if okM and (grouped or not iso_rows):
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

## 3. Regression (hunk F — insert after the `c13_like` expect, l.1200)

FIND (exact, unique in current verifier):

```python
    expect("isoUsed=0 bookkeeping passes", not verify(c13_like).errors)
```

REPLACE:

```python
    expect("isoUsed=0 bookkeeping passes", not verify(c13_like).errors)
    bad_v_iso = copy.deepcopy(c13_like)
    bad_v_iso["localWitnesses"].append(
        {"v": 999, "family": "iso", "poolExponents": [1],
         "poolLabels": ["x"]})
    expect("bad-v raw iso witness: errors, no crash",
           bool(verify(bad_v_iso).errors))
```

Why on `c13_like`, not via `fam_mutated`/`fam_mutated_msg` on
`fam_export`: `fam_export` already has a counted iso witness, so
appending a bad-v iso there fires the grouped-order error and
skips recompute under **both** gates — it cannot regress this
blocker. `c13_like` has `kerDimNoIsoRows=2` present and zero
counted iso, which is exactly the crashing corner; under the old
gate this expect raises `IndexError` (self-test traceback =
patch bug), under B′ it passes with the 2 pre-existing errors
(witness count, `v=999 not in descentPrimes`) and no note.
`copy` is already in scope in `self_test` (used ll.1193/1203).

## 4. Validation (in-memory only, timeout 300, nothing written)

A + B′ + C + D + E + F applied by string replacement to the
current file text (every anchor asserted unique; patched file
1477 lines), `exec`d in memory, verifier untouched:

- `self_test()` exit 0, PASS, incl. B1 note assert, M1/M2/M3
  substring asserts, and the new
  `ok: bad-v raw iso witness: errors, no crash`; all
  pre-existing expects unchanged.
- Bad-v appended (`c13_like` shape): 2 errors
  (`localWitnesses: expected 5 … got 6`,
  `localWitnesses[5].v=999 not in descentPrimes`), no
  `kerDimNoIsoRows` note, no crash. Bad-v in-bounds
  (`localWitnesses[0]` replaced): 2 errors
  (`v=999 not in descentPrimes`, v=2 count), no spurious note.
- Old gate (B as drafted) on the appended case, same harness:
  `IndexError: list index out of range` — blocker reproduced,
  fix is what removes it.
- C19/C13/t16/t17 notes: not re-run here; review §4 already
  measured them byte-identical under this exact gate change
  (C19 `recomputed=6 field=6 isoRows=['loc2_18'] rankNoIso=46`,
  C13 `2/2/[]/43`, t16 `3/None/[loc2_14,loc2_15]/53` + warn,
  t17 `5/None/[loc2_15,loc2_16]/26` + warn). The only delta from
  review §4's validated text is the 5-line gate comment in B′.

Acceptance for the landing edit = fixes §5 + review §4 + this
§3 expect present and passing; any traceback = patch bug, stop.
Do not sync `verify_t16_v4.py`/`verify_t17_v4.py` forks in the
same edit; if synced later, B1/B2 and this gate fix port together.
Landing still only makes `kerDimNoIsoRows=6` verifier-recomputed
under grouped witness order; ALGEBRAIC-B2a warning remains, iso
not discharged, no GRH/delta/closes change, no cap/slot
authorised.

RESULT swarm116_verifier_gate_fix_draft blocker=fam_counts_iso0_not_imply_iso_rows_empty_bad_v_continue_ll796_798_before_count_l805 find_replace=hoist_iso_rows_gate_grouped_or_not_iso_rows_full_Bprime_given regression=hunkF_after_c13_like_expect_l1200_bad_v_append validated_in_memory=A_Bprime_C_D_E_F_self_test_PASS_1477_lines bad_v_appended=2errors_no_note_no_crash inbounds=2errors_no_spurious_note old_gate_appended=IndexError_reproduced verifier_edited=0 iso_discharged=0 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material — review §4 already had the exact
  delta and regression; the only extra work was re-running the
  full A–F stack in-memory to confirm B′ (with comment) + F as
  pasted, and reproducing the old-gate `IndexError` in the same
  harness so the regression is proven isolating, not assumed.
- Guessed: nothing — anchors asserted unique against the current
  1401-line file, all outcomes measured; C19/C13/t16/t17 notes
  explicitly carried from review §4 rather than re-measured.
- Rule that would help: a regression for a malformed-input
  blocker must be shown to crash/fail under the old code in the
  same harness that passes it under the fix (isolating test),
  and must sit on a fixture that reaches the corner (here
  `c13_like`, not `fam_export`) — measure: next verifier patch
  note states old-code outcome for each new expect.
