# swarm116 — C19 iso Step 0: deleted-row rank recomputation

Date: 2026-12-21. Light audit per `swarm116_c19_iso_pricing.md`
Step 0. No git/Lean/GHA/CAS; this file is the only write
(verifier not edited — mutation spec below is for main to land).
H2 OPEN; GRH=1, `delta_paid=0`, `closes=0` unchanged.

## Verdict: VERIFIED (pricing outcome (a))

`kerDimNoIsoRows=6` is **recomputed from the pinned JSON bytes**,
not merely range-checked: deleting the iso row does not change
the F₂ rank or the kernel. Hence, per pricing §1–2, quote
**s ≤ 6, s ∈ {5,6}** (lower bound = known span 5, not
recomputed here) instead of s ∈ {5,6,7}; `kerDimUpper=7` is
retained only as the arithmetic field until re-export. This does
**not** discharge iso (exactness s=6 vs s=5 still open; missing
true v=2 row still owed, span 17/18), and does not by itself
authorise any cap/slot.

## Recomputation (timeout 300, ran in <1s)

Input: `drafts/c19_selmer_export.json`, 134399 bytes,
sha256 `af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286`
(matches pin `af8a7938…c3286`). Fields read: `kerDim=6`,
`kerDimUpper=7`, `kerDimNoIsoRows=6`, `isoUsed=1`,
`ambientDim=52`. Matrix `kernelCert.localMatrix` is 52×52,
entries ∈ {0,1}.

Iso-row identification (not guessed): exporter
`c19_exporter_port.gp` ll.1172–1182 keeps rows 1–8 (norm) plus
`8+i` for each non-iso witness `i` (1-based, 44 witnesses).
Exactly one witness has `family="iso"`: witness 18 (v=2), i.e.
matrix row 26 (1-based) / index 25, label `loc2_18`, row
weight 16. Kept rows: 51.

Independent F₂ Gaussian elimination (bitset rows):

- rank(full M) = **46**, ker = 52−46 = **6** ✓ (= `kerDim`)
- rank(M with `loc2_18` deleted) = **46**,
  kerDimNoIsoRows = 52−46 = **6** ✓ (= pinned field)
- Explicit dependence: iso row = XOR of these 19 non-iso rows
  (verified by direct XOR equality):
  `loc2_2, loc2_3, loc2_7, loc2_13, loc2_14, loc2_16,
  loc433_1, loc433_2, loc433_3, loc433_5, loc433_6,
  loc467_3, loc467_4, loc22259_2, loc22259_5,
  loc393611657377_1, loc393611657377_2, loc393611657377_4,
  loc393611657377_5`.
  (No norm rows in this support; solution not unique — 51 rows,
  rank 46 — this is one certificate, checkable by XOR alone.)
- Kernel unchanged: `kernelCert.kernelBasis` K (52×6) has
  column rank 6, M·K = 0, M_noiso·K = 0, and
  `basisLeftInv·K = I₆`. Since dim ker(M_noiso) = 6 and it
  contains span(K) of dim 6, ker(M_noiso) = ker(M) = span(K).

## Mutation check (sensitivity of the recomputation)

Both mutations are detected **only if chosen at a sensitive
site** — a naive mutation can pass vacuously, so the verifier
mutation must use the sites below (or assert sensitivity):

1. **Flip one iso-row entry:** flipping column 0 of `loc2_18`
   makes it leave the non-iso row span (dependence solve
   returns none), rank(no-iso + mutated iso) = 47, ker would
   drop to 5 ≠ 6 — detected. But only columns **0–18** detect
   (19/52); flips at columns 19–51 are rank-undetectable
   (equivalently K rows 19–51 are all zero, so e_j lies in the
   row space there). A verifier mutation flipping e.g. the
   last entry would prove nothing.
2. **Delete a certified row:** deleting `norm_sign` from the
   no-iso matrix drops rank 46→45, ker 6→7 — detected.
   Essential rows (deletion drops rank): exactly 14 — all 8
   norm rows plus `loc2_4, loc2_5, loc2_8, loc2_15, loc3_1,
   loc3_2`. The other 37 non-iso rows are redundant; deleting
   any of them leaves kerDimNoIsoRows=6 and detects nothing.

Suggested verifier addition (for main; not landed here):
recompute rank of M minus iso-labelled rows from
`localMatrix`/`localWitnesses` and require
`ambientDim − rank == kerDimNoIsoRows`, with mutations
"flip iso row at first column with nonzero kernelBasis row"
and "delete first essential (rank-dropping) non-iso row",
each required to change the recomputed value.

RESULT swarm116_c19_iso_step0 verdict=VERIFIED sha256=af8a79385febcfdfe73fe8e2eebe74fed14ee5752e2b0828554928c2b70c3286 bytes=134399 iso_row=loc2_18_row26of52_v2 rank_full=46 ker_full=6 rank_noiso=46 kerDimNoIsoRows_recomputed=6 dependence_support=19rows_xor_verified kernel_unchanged=MK0_MnoisoK0_Krank6_leftInvK_I6 mutation_flip_iso_col0=rank47_ker5_detected_detecting_cols=0to18of52 mutation_delete_norm_sign=rank45_ker7_detected_essential_rows=14of51 quote=s_le_6_s_in_5_6 iso_discharged=0 verifier_edited=0 grh=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: nothing material; iso-row↔witness mapping had to
  be re-derived from exporter source (ll.1172–1182) because
  `rowLabels` does not mark the iso row — a label like
  `loc2_18_iso` or an `isoRowIndices` field would make this
  audit one step instead of three.
- Guessed: nothing; every number above is recomputed from the
  pinned bytes. Lower bound s≥5 (known span) is quoted from
  pricing, not re-verified in this slot.
- Rule that would help: mutation tests must assert the mutation
  site is sensitive (here 33/52 iso flips and 37/51 row
  deletions are vacuous) — measure: next verifier mutation
  names its detecting site and the changed value it requires.
