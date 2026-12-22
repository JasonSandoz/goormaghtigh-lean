# swarm116 — ledger seed spec review (15 rows / dedupe / OAI slot)

2026-12-21. Light read-only audit; this note is the only write.
NO edits/git writes/Lean/GHA/dispatch. H2 OPEN, closes=0.
Reviewed: `drafts/swarm116_ledger_seed_spec.md` against
`swarm116_final_dispatch_checklist.md` (216 lines),
`swarm116_dispatch_checklist_review.md` (PASS),
`swarm116_oai_truncation_rule.md` (132 lines, unamended),
`swarm116_oai_rule_amendments.md` (P1–P7, P8 optional),
committed `.github/workflows/heavy-slot.yml`, and on-disk shas.
Verdict: **PASS with transcription fixes below** — seed from it,
but expand the shorthand rows; do not copy §2 blocks literally.

## 1. Fifteen rows — verified

- Count/order/cohorts correct: Q2×1 + Q3×12 + Q1×1 + Q4×1 = 15,
  dispatch order Q2, Q3, Q1, Q4; Q2/Q3 at
  `850d7101c2459149b9d47b394e498366632b617b` (local HEAD verified
  this lane; remote NOT checked — spec's ls-remote STOP stands),
  Q1/Q4 at pushed H1 after commits B/C. One row per dispatch,
  never per Q, is the right invariant (13 same-named artefacts).
- Q2 row verified: lean, `h2_spectral_bridge_full.lean`,
  sha256 `0b7fda05…98e25a` recomputed on disk, inner 3600 /
  job 180, oai=true, args/env EMPTY, repo_deps ABSENT (workflow
  has no such input), acceptance conjunctive incl. oai_rev pin,
  shape ABSENT pre-run (0..6 after). "Ready modulo §0 +
  amendments/prereg" is the correct quote.
- Q3 rows verified: cheap-first order `common, row2, row3, row6,
  row9, row0, row1, row7, row8, row5, row4, assembly` matches
  checklist; `sha256sum -c drafts/phi_t10_split/MANIFEST.sha256`
  = 12/12 OK this lane, assembly `ad4cde04…d3ec1`; each lean
  600/30, oai=false, quote n/12 only, run_id→target bound before
  artefact download. Assembly-only external-greens condition
  correctly carried.
- Q1 row verified: scratch `cond2_enlarged_t18_axioms_scratch.lean`
  ABSENT on disk, source sha256 `afa12638…d7e` recomputed
  (source untracked — commit B must include it), lean 1800/60,
  oai=false, acceptance EXIT:0 + exactly 81 reports + name-set +
  axiom subset + sorryAx/ofReduceBool hard FAIL + predicted
  63/18 + 10 mutations; ceiling `im_eq_pi2Gamma_enlarged`,
  GRH=1, Stage-1, q_computed=0. Target sha correctly a
  placeholder (built file does not exist yet).
- Q4 row verified: wrapper ABSENT, patched
  `drafts/bddf_t14_shards.py` sha256 `9aac97cb…4701` recomputed
  (working-tree modified vs HEAD — spec's "dispatch at 850d7101
  runs unpatched" warning is load-bearing), shard0 slot.log
  paired=14165 + EXIT:0, python 900/30, oai=false, exactly one
  dispatch, branch precedence D-common/C/A/B, A=verified=14165.
  Improvement: wrapper sha is not merely `a1c6ecf8…962e` — full
  `a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e`
  is pinned in `swarm116_bddf_t14_verifier_wrapper_spec.md`;
  main should seed the full sha now, not a placeholder, so the
  pre-commit hash-check has something to check against in-row.

## 2. Format defects to fix at transcription (not blockers)

- §1 mandates 22 fields, fixed order, none omitted, no blanks —
  but §2's compact seed blocks omit fields: Q2 omits
  `dedupe_checked_at`; Q3 shared fields omit `run_conclusion`,
  `step_conclusions`, `dedupe_checked_at`; Q1/Q4 omit the same
  three. Main must expand every row to all 22 fields
  (ABSENT/EMPTY spelled out) when seeding; a literal copy
  reintroduces exactly the blank-vs-unrecorded ambiguity §1 bans.
- Q4 `slot_log=drafts/banked_t14_verify_shard0/slot.log (ABSENT
  until banked)` contradicts §1 (`ABSENT` before banking) and is
  not a clean value. Seed `slot_log=ABSENT`; put the intended
  banked path in row notes (as Q1/Q4 ceilings already are).
- Status enum (§1: specced|preregistered|dispatched|
  run-unbanked|banked|void|negative) does not include the
  exclusion statuses `retired|hold` (§3), nor checklist §5's
  applied/committed-unrun counts. Extend the enum in the ledger
  header (add retired|hold) so exclusions are first-class rows,
  and state the total explicitly: 15 dispatch rows + 4 exclusion
  rows (Q6 retired, Q5 hold, step-4 gated, Q4 producers spent)
  = 19 rows, exclusions never counted in dispatch totals and
  never given a run_id. Step-4's exclusion row must name its
  kind+target (= Q2's) or it cannot dedupe against Q2.

## 3. Dedupe — verified, one gap

- Concurrency key `kind+target` verified against workflow:
  `group: heavy-slot-${{ inputs.kind }}-${{ inputs.target }}`,
  `cancel-in-progress: false` — args/env/repo_deps excluded, so
  wait-never-stack on same kind+target is correct.
- Identity tuple is exactly 11 fields (ref, head, kind, target,
  target_sha256, args, env, oai, repo_deps, inner, timeout);
  ABSENT-vs-value for repo_deps correctly a difference.
- Seed source `gh run list --workflow heavy-slot.yml --limit 50`
  + per-run inspection + residual warning + re-check per cohort
  (pre-Q2/Q3, post-H1 pre-Q1/Q4, latest check after ls-remote)
  all match checklist §0. Header-as-append-only-recheck is right.
- Gap: pre-existing runs do not carry `target_sha256` (or
  repo_deps) as inputs, so identity comparison against seeded
  historical runs is under-specified. Main should derive
  target_sha256 at each existing run's head (or record UNKNOWN
  and treat identity as unproven → wait/ask, never assume
  different). Same for `attempt`/conclusions on historical rows:
  record from run inspection, ABSENT only if truly unavailable.

## 4. OAI verbatim slot — verified word-for-word

- Amendments confirmed unapplied: rule file is 132 lines;
  P1 and P2 FINDs each occur exactly once in the canonical block.
- Assembling P1 REPLACE + unchanged middle + P2 REPLACE +
  unchanged tail and comparing word-for-word (line breaks
  ignored) against the spec's BEGIN/END slot: **498 words both,
  identical**. No sentence dropped at the seams (P1 conclusions
  sentence, P2 shape-6/TERM sentences, fixed-at-dispatch tail
  all present). Placeholders are head/run-id only.
- Spec's discipline is correct and must be kept: main applies
  P1–P7 in order (FIND exactly once else STOP; P8 whole or not
  at all; expected 132→164, +55/−23; with P8 170, +61/−23),
  copies the slot from the **applied** file (spec slot is the
  seam-check, not the source), STOPs on any word diff, and flips
  Q2 `specced→preregistered` only once the slot is filled —
  before `run_id` exists.

## 5. What this does / does not buy

Buys: a seedable 15-row (+4 exclusion) ledger spec whose rows,
caps, shas, dedupe keys and OAI slot all trace to checklist/
workflow/disk, with three transcription fixes (§2) and one
dedupe gap (§3) named before main seeds. Does not buy: the
ledger itself, remote-head or GHA dedupe state (not inspected
this lane), applied amendments, any dispatch, or % movement —
closes=0, delta_paid=0, caps frozen, no cap raise / same-shape
retry authorised.

RESULT swarm116_ledger_seed_review verdict=PASS_with_transcription_fixes rows=15_verified_Q2x1_Q3x12_Q1x1_Q4x1_order_cohorts_850d7101_vs_H1 shas=Q2_0b7fda05_Q3_manifest12of12_assembly_ad4cde04_Q1_source_afa12638_scratch_absent_Q4_shards_9aac97cb_wrapper_absent_full_sha_a1c6ecf8461ab4bca757d4085eddc9721adf24e5842436d823d24cd87254962e_pin_in_row format_fixes=expand_all_rows_to_22_fields_Q4_slot_log_ABSENT_enum_add_retired_hold_total19_with_exclusions dedupe=concurrency_kind_target_workflow_verified_identity11_limit50_residual_recheck_per_cohort gap=historical_run_target_sha256_derive_or_UNKNOWN oai_slot=498_words_identical_P1_P2_assembled_amendments_unapplied_132lines_copy_from_applied_file remote_unverified gha_uninspected edits=0 git_writes=0 lean_run=0 gha_run=0 dispatched=0 closes=0 H2_open EXIT:0

## Friction footer
- Trouble: §1's no-omitted-field rule is violated by §2's own
  shorthand blocks, so the spec's most likely failure mode is a
  faithful literal transcription. Rule: seed specs must either
  print one fully-expanded exemplar row per Q or state "shorthand
  — expand to §1" on each block. Measure: seeded ledger rows all
  have 22 fields, zero blanks, checked before first dispatch.
- Trouble: exclusion rows are required to live in the ledger but
  their status values are outside the §1 enum and their count
  (15 vs 19) is unstated, inviting a seeder to drop them or
  miscount dispatch totals. Rule: ledger specs state dispatch-row
  and exclusion-row counts separately and enum-cover both.
  Measure: header states 15+4; no exclusion row ever gets run_id.
- Guessed: nothing load-bearing; shas/order/workflow/slot
  verified in-lane. Not verified: remote head, GHA run/dedupe
  state, applied amendments (all main's §0, by design).
