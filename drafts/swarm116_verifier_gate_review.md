# swarm116 — review of verifier gate fix draft (B′ + hunk F)

Date: 2026-12-21. Light audit, read-only except this file: no
verifier edit, no git/Lean/GHA/CAS. Subject:
`drafts/swarm116_verifier_gate_fix_draft.md` against
`drafts/swarm116_verifier_patch_fixes.md` (hunks A–E),
`drafts/swarm116_verifier_fixes_review.md` §3–§4, and current
`drafts/generic_selmer_verifier.py` (1401 lines, patch still
unlanded: `ker_no_iso_recomp`/`fam_mutated_msg` count 0).
H2 OPEN; GRH=1, `delta_paid=0`, `closes=0`; iso not discharged.

## 0. Verdict

**Land A + B′ + C + D + E + F as drafted.** Every claim in the
gate draft replicates exactly in-memory (§1–§2); the corrected
safety proof is sound (§3). Two optional, non-blocking
strengthenings of F noted in §4 — neither gates landing.

## 1. Textual exactness — verified mechanically

Hunks machine-extracted from both notes (no retyping):

- §1 FIND occurs exactly once in hunk B, zero times in the
  current verifier (as the draft states — main lands B′
  directly, not B-then-replace). B with FIND→REPLACE applied
  equals B′ minus exactly the 5-line gate comment, byte-for-byte:
  B′ is B + comment + gate restructure, nothing else moves.
  Order-error trigger, `None` sentinel (B2), `want_labels`
  note (B1), equality/warn gating all untouched.
- Line citations check out: bad-v `continue` ll.796–798 before
  `fam_counts[fam] += 1` l.805; B′ insertion after l.990 /
  before `dep_used` l.991; F anchor `isoUsed=0` expect l.1200
  unique; `copy` in scope (ll.1193/1203); spans early return
  l.653. Fork files `verify_t16_v4.py`/`verify_t17_v4.py`
  exist — do-not-sync-in-same-edit warning stands.

## 2. Validation — independently replicated (in-memory, timeout 300)

A + B′ + C + D + E + F applied by string replacement, every
anchor asserted unique, patched file 1477 lines (matches
draft), `exec`d in memory, verifier untouched:

- `self_test()` exit 0, PASS, incl. B1 note assert, M1/M3
  substring asserts, and `ok: bad-v raw iso witness: errors,
  no crash`; pre-existing expects unchanged.
- Bad-v appended on `c13_like` shape: exactly the 2 claimed
  errors (`localWitnesses: expected 5 … got 6`,
  `localWitnesses[5].v=999 not in descentPrimes`), no
  `kerDimNoIsoRows` note, no crash. Bad-v in-bounds
  (`localWitnesses[0]` replaced): 2 errors (v=999, v=2 count
  4→3), no spurious note.
- **Isolation proven, not assumed:** same harness with old
  hunk B + F → `self_test` raises `IndexError: list index out
  of range`; old B alone on appended case → `IndexError`;
  old B in-bounds → spurious note
  `isoRows=['loc2_1'] recomputed=3` plus a bogus equality
  error (3 errors). F sits on the right fixture: `c13_like`
  (field present, zero counted iso) is the crashing corner;
  `fam_export` would not regress it, as drafted.
- Extra corners probed under B′, all clean: field-absent +
  bad-v iso only → 2 errors, no note/warn (outer gate skips;
  warn correctly stays on counted iso); non-dict witness
  appended → 2 errors, note `recomputed=2 isoRows=[]`;
  reversed no-iso + field → 0 errors, note+equality;
  broken `localMatrix` (`okM` false) + field → shape error
  only, no note/equality/warn.
- C19/C13/t16/t17 notes not re-run here either — carried from
  fixes-review §2/§4, which measured them byte-identical under
  this exact gate; the only delta since is the comment, and
  §1 above proves comment-only. Acceptance = fixes §5 +
  review §4 + F expect passing; any traceback = patch bug.

## 3. Safety proof — sound

Recompute runs only when `grouped or not iso_rows` (raw list).
Grouped ⇒ witness v-sequence equals the spans expansion ⇒
`len(wit) = local_total` (spans validated, early return l.653),
so iso rows `≤ 1+len(primes)+local_total-1 =
len(want_labels)-1`. Ungrouped ⇒ `iso_rows == []` by the gate
itself, note indexes nothing. `keep ⊆ range(ambient)` + `okM`
(ambient×ambient) ⇒ `M[i]` safe. `fam_counts` now gates only
the order error and absent-field warn, where its skip-bad-v
semantics are correct (bad-v already carries v/count errors).
No input class found that reaches the note with an
out-of-range or unvalidated iso row.

## 4. Non-blocking nits (optional, do not gate landing)

- F asserts only `bool(errors)`; a future regression that
  re-admits the spurious note while keeping the 2 v/count
  errors would still pass F. Asserting no `kerDimNoIsoRows`
  note (needs `verify(...).notes`) would pin the in-bounds
  half too. The crash half — the actual blocker — is fully
  pinned as drafted.
- F covers appended bad-v only, not in-bounds replacement;
  both measured clean here (§2). One extra expect would close
  it if main is editing anyway.

Landing still only makes `kerDimNoIsoRows=6`
verifier-recomputed under grouped witness order; ALGEBRAIC-B2a
warning remains, iso not discharged, no GRH/delta/closes
change, no cap/slot authorised.

RESULT swarm116_verifier_gate_review verdict=land_A_Bprime_C_D_E_F_as_drafted find_once_in_B_zero_in_verifier Bprime_eq_B_plus_5line_comment_plus_gate_byte_exact anchors_unique_patched_1477_lines self_test_PASS_incl_F_bad_v_expect bad_v_appended=2errors_no_note_no_crash inbounds=2errors_no_spurious_note old_B_plus_F=self_test_IndexError_isolation_proven old_inbounds=spurious_loc2_1_note_plus_bogus_equality extra_corners=field_absent_badv_nondict_reversed_okMfalse_all_clean safety_proof=sound_grouped_bounded_ungrouped_iso_rows_empty nits=F_asserts_errors_only_no_note_assert_optional verifier_edited=0 iso_discharged=0 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material — both notes' hunks were
  machine-extractable, so exactness (FIND count, B′=B+comment
  byte equality) and the old-vs-new isolation run were
  paste-free.
- Guessed: nothing — all outcomes measured in-memory;
  C19/C13/t16/t17 notes explicitly carried from fixes-review
  §2/§4 with the comment-only delta proven, not re-measured.
- Rule that would help: when a draft claims "only delta is a
  comment", reviewers should prove it by byte-diff of
  extracted hunks rather than eyeballing — measure: next
  gate/patch review states the diff result for any
  comment-only claim it relies on.
