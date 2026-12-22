# Swarm122 C19 verifier — Step-0 kerDimNoIsoRows recomputation LANDED

Date: 2026-12-22. Implements swarm121_c19_iso.md step 1 in
`drafts/generic_selmer_verifier.py`. Light check only; no Lean/GHA/git.
Ceilings unchanged: span 5/6, missing c5+c6=1, isoUsed=1,
kerDimUpper=7 (arithmetic), s∈{5,6} now gate-enforced, GRH=1,
delta_paid=0, closes=0. H2 OPEN; iso NOT discharged (true v=2 row
still owed, span 17/18; exact cap400 still Jason decision).

## What landed

- Helpers (ll.197–224): `ker_dim_without_rows(M, drop, ambient)`
  = ambient − rank_F2(M minus dropped rows);
  `sensitive_iso_flip_col(kernelBasis)` = first column with nonzero
  kernelBasis row; `first_essential_row(M, drop, ambient)` = first
  non-dropped row whose deletion raises the recomputed value by 1.
- Gate (ll.1022–1058, after the old range check, which is kept):
  when `kerDimNoIsoRows` is present or iso witnesses exist, witness
  order must equal rowLabels order (grouped by descent prime;
  fail-closed error otherwise, since witness i ↦ row (1+|S|)+i is
  the iso-row mapping), iso rows are deleted from `localMatrix`,
  recomputed value is noted, and equality with the field is
  required when the field is present. Iso exports lacking the
  field (t16/t17 v3) get the note only — no new requirement, so
  they are not broken by this landing.
- Docstring updated to state the recomputation.

## Verification (light, timeout 300 each, all <3s)

- `--self-test`: PASS, EXIT:0, incl. new checks: in-range-but-wrong
  `kerDimNoIsoRows=2` on iso fixture (recomputes 3) caught;
  recomputed-note present; sensitive flip col=0 on fixture and
  flipping iso row there caught; dependent-iso unit fixture
  (iso row = XOR of non-iso rows, C19 regime): recomputes 1,
  sensitive flip (col 2) raises rank 2→3, deleting first
  essential non-iso row raises recomputed value 1→2.
- Pinned C19 (`c19_selmer_export.json`, sha256 `af8a7938…c3286`
  re-verified this lane): PASS 0 errors/4 warnings, EXIT:0, note
  `kerDimNoIsoRows recomputed=6 (ambientDim 52 - rank(M minus iso
  rows ['loc2_18'] 46))`. C13 (isoUsed=0) also PASS, recomputed=2.
- Sensitive mutations on pinned C19 bytes, in-memory only:
  flip `loc2_18` col 0 (sensitive col) → full rank 46→47,
  verify() 4 errors; first essential non-iso row = `norm_sign`,
  deleting it → recomputed kerDimNoIsoRows 6→7; field mutated
  6→7 (in range [6,7], previously range-passed) → exactly 1 error,
  the new recomputation mismatch. Vacuous sites avoided per
  swarm116 step0 (33/52 flips, 37/51 deletions undetectable).

## Consequence

s≤6 / s∈{5,6} is now enforced by the verifier gate every re-export
passes through, not only by the swarm116 audit note. This satisfies
swarm121 step 1 and the precondition for route (B) substitution
(closing generator + span 6 ⇒ s=6) counting as discharge, modulo
the main/Jason-visible enlarged-emit rule amendment. Next per
swarm121: step 2 exactSquareCert port (light), step 3 GHA exact
cap400 (Jason decision owed, not dispatched here).

RESULT swarm122_c19_verifier step0_recompute=LANDED_generic_selmer_verifier kerDimNoIsoRows_c19=recomputed6_rank46_loc2_18_deleted ambient52 field_mutation7_caught sensitive_flip_col0_rank47_caught essential_norm_sign_delete_ker7 selftest=PASS c19=PASS_0err c13=PASS s_in_5_6=gate_enforced iso_discharged=0 span=5/6 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: `labels` in verify() is shadowed by iso `poolLabels`
  (l.949), so first note printed iso row index `[25]` not
  `loc2_18`; fixed by using validated `want_labels`. Also had to
  check t16/t17 v3 exports carry iso rows without
  `kerDimNoIsoRows` before deciding note-only vs required there.
- Guessed: nothing numeric; witness-order mapping verified on
  C19/C13 bytes and enforced fail-closed rather than assumed.
- Rule that would help: rename shadowed locals in verifier
  (`labels`→`pool_labels`) or lint for redefinition in verify();
  measure: next verifier lane's first run prints labels, not
  indices, with zero debugging iterations.
