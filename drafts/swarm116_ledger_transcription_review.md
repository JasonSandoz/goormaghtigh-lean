# swarm116 — ledger transcription fixes review

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Audited: `drafts/swarm116_ledger_transcription_fixes.md` F1–F9
against `drafts/swarm116_ledger_seed_spec.md` at HEAD
`850d7101c2459149b9d47b394e498366632b617b` (matches the fixes'
cohort pin) and `drafts/phi_t10_split/MANIFEST.sha256`.
Method: programmatic parse of the ````text FIND/REPLACE blocks,
exact substring counts in the seed spec, in-memory simulated
sequential apply F1→F9 (nothing written), field-order check per
row, sha256 of the actual Q3 files. No FIND/REPLACE text was
retyped for the checks.

## Verdict: PASS, one wording nit (below)

Safe for main to apply F1–F9 in order. The nit does not affect
any FIND, row, or sha, but fix/ignore it explicitly so F9 is
not skipped.

## 1. FIND exactly once: 9/9

Each F1–F9 FIND occurs exactly once in the seed spec, and each
REPLACE occurs 0 times (fixes not yet applied — no double-apply
risk). In the simulated sequential apply, every FIND still
counts exactly 1 at its own step (earlier replacements do not
create/destroy later FINDs), so the fixes' STOP rule will not
trip spuriously if the spec has not moved since HEAD above.

## 2. Rows: 15 × 22 fields, exact §1 order, no blanks

REPLACE row blocks: F3 Q2×1, F4 Q3×12, F5 Q1×1, F6 Q4×1 =
15 dispatch rows (Q2:1, Q3:12, Q1:1, Q4:1). Every row has
exactly 22 lines, keys exactly in the declared order
(q, status, ref, head, kind, target, target_sha256, args, env,
oai, repo_deps, inner_timeout_seconds, timeout_minutes,
run_id, attempt, run_conclusion, step_conclusions, slot_log,
oai_log, acceptance, shape, dedupe_checked_at), and no blank
values (ABSENT/EMPTY/<placeholder> spelled out; acceptance
keeps its spaces, so line-wise parsing as the fixes warn).

Counting trap for main: after applying F1–F9 the spec contains
16 ```text row-shaped blocks / 16 `dedupe_checked_at=` lines —
the 16th is the §1 schema template (`q=Q2|Q3|Q1|Q4`), not a
16th dispatch row. Seeded ledger must still be 15 dispatch +
4 exclusion = 19 rows; do not seed the schema block.

## 3. Q3 sha pairs: 12/12 row = MANIFEST = file

Cheap-first order confirmed: common, row2, row3, row6, row9,
row0, row1, row7, row8, row5, row4, assembly. Targets are
12 distinct, shas 12 distinct, no MANIFEST target missing and
no extra target. For every row, target_sha256 equals the
MANIFEST entry for that target and equals sha256 of the file
on disk (`sha256sum -c drafts/phi_t10_split/MANIFEST.sha256`
12/12 OK, EXIT:0):

| target | target_sha256 |
|---|---|
| drafts/phi_t10_split/common.lean | cd791036c44d88f4c9a7b8210d7c0e0b2fe63b498e1acbfa024992bd37590ce7 |
| drafts/phi_t10_split/row2.lean | 30f007c0c0d9b2e2c2d438c56e76a45f957db16f933cd425cb971bedeb9c4b67 |
| drafts/phi_t10_split/row3.lean | d775882c46831ec42f011ceebd5b8b63cc2fcbc1f48eb8e11ad759005978bcb2 |
| drafts/phi_t10_split/row6.lean | 403bb35359e1d571dd24fddd36f8d88832920e842cb12de1e22c2cf5ba4fdaae |
| drafts/phi_t10_split/row9.lean | 79f1ba850fe0cb74df208f426583bef6da6d05f6481e1ee297eaab193ce74766 |
| drafts/phi_t10_split/row0.lean | 3b1b9f0405506c832bd2ee5bdbafd632f908213a1b76034a33f91c8ec8512b63 |
| drafts/phi_t10_split/row1.lean | a9dcdff08ca61b51c1dd60134f027d15adf4be8edf756dd57b121d280332e33a |
| drafts/phi_t10_split/row7.lean | 846ee15feddf4ce0d47d01079e9cc1d65caabb419df56f03a1d56f7db3509663 |
| drafts/phi_t10_split/row8.lean | a07773114fac5c3cac1d24aaeddd4c96dc10a35c913edbf7fe83dbc9a576d4d4 |
| drafts/phi_t10_split/row5.lean | 3d4ab317b8ddfe35fe5d36cd3bc42a16ab3c744cfc1275b8ced12b0282c49509 |
| drafts/phi_t10_split/row4.lean | 6b701ab67c85795a39264a876c3b857b847e0c9d0852bdd242e319041a5e8a5d |
| drafts/phi_t10_split/assembly.lean | ad4cde0448ac979d9c43c65a72cad9732ef35d404214e199edb45579c22d3ec1 |

No swapped sha↔target pairing (the failure mode the fixes'
friction footer flags) is present.

## Nit (only finding)

Fixes preamble says "Main applies F1–F8 in order", but there
are nine fixes and the apply checklist correctly says F1–F9.
Follow the checklist (apply F9 too — exclusions first-class);
ideally main corrects the preamble when applying, since
following the preamble literally would leave F1's 19-row total
and F2's retired|hold enum without the F9 exclusion rows they
exist for. No other inconsistency found in the audited scope.

## Not verified (out of scope, unchanged)

Remote head / ls-remote agreement, GHA dedupe state
(`gh run list --limit 50`), OAI amendments, Q1/Q2/Q4 target
shas against built artefacts, and the ledger itself. This
review authorises no dispatch, cap raise, or same-shape retry;
caps frozen, delta_paid=0.

RESULT swarm116_ledger_transcription_review verdict=PASS_with_1_wording_nit finds_exactly_once=9/9 replace_already_present=0/9 simulated_sequential_apply_F1_to_F9=ok rows=15x22fields_exact_order_no_blanks q_counts=Q2:1,Q3:12,Q1:1,Q4:1 q3_sha_pairs_row_eq_manifest_eq_file=12/12 cheap_first_order=ok schema_block_is_16th_not_a_row nit=preamble_says_F1-F8_checklist_F1-F9_follow_checklist edits=0_except_this_note git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: a naive post-apply count gives 16 row blocks /
  16 dedupe lines, inviting a false "extra row" alarm or,
  worse, seeding the schema template. Fix: audit notes for
  FIND-REPLACE batches should state the expected post-apply
  block count including schema/template blocks. Measure: main
  seeds 19 rows (15+4), schema block excluded.
- Trouble: preamble range (F1–F8) drifted when F9 was added.
  Rule: when a fixes note gains a fix, grep its own preamble/
  checklist/RESULT for the old range before handoff. Measure:
  range mentions agree (here 1 stale of 2).
- What worked: parsing FIND/REPLACE blocks and simulating the
  apply in memory verified uniqueness-at-each-step and
  15×22 shape with zero retyping; keep this as the standard
  light-audit method for transcription fixes.
