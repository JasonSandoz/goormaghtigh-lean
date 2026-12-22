# swarm116 — audit of swarm116_gitignore_sequence_fixes.md R1–R5 (2026-12-21)

Read-only except this note. No edits/git writes/Lean/GHA in repo.
Target chain: `swarm116_gitignore_sequence_fixes.md` (R1–R5) →
`swarm116_gitignore_fixes.md`, per `swarm116_gitignore_fixes_review.md`
Fix A/B. Verdict: **R1–R5 correct and apply-ready, with one must-fix
wording hole in R4's whole-tree exact count (below)**; everything
else verified exactly, including a sandbox run of the R4 formula in
the `Np ≠ P0` case the snapshot does not exercise.

## Verified

- **FINDs**: machine-checked — each of the 5 FIND blocks occurs
  exactly once in the target; spans disjoint and in order
  (R4/R5 adjacent, separated by one newline; applying R5 before R4
  leaves R4's FIND intact). Simulated full application: post-apply
  grep `same landing|≈55` = 0 hits, `57 .pyc`/`57 untracked` gone;
  only snapshot `57`s remain (header "57 tracked" and R4's
  `Np = P0 = 57` example), correctly non-gating.
- **Snapshot claims re-verified at audit**: HEAD `850d710`, index
  empty (`diff --cached` 0 lines), no `.gitignore`, `Np = 57`
  (all 57 tracked files in `drafts/__pycache__` are `.pyc`),
  `P0 = 57` (52 ` D` + 1 ` M` + 4 `??`), summary + shard0/1/31
  `??`, `agents.md` clean. Whole-tree `C0 = 451` at audit instant
  (drifts by the minute — see hole).
- **R1/R3 (agents.md conflict)**: own commit at 0b, before step 1,
  removes the step-3 "0 `.md`" contradiction and puts the
  never-`clean -X` rule in place before shards become ignored.
  Correct resolution of Fix A's second half.
- **R2/R5 (index sweep)**: every commit now has an index guard —
  assert-empty → stage one path → re-assert-only-that-file (steps
  0, 0b), and step 4 re-asserts immediately before committing
  (closing the step-3→4 staging window the review flagged "for
  symmetry"). "Stop, do not unstage others' work" is the right
  failure mode. Residual TOCTOU between final assert and `commit`
  is seconds-wide and unavoidable without path-scoped commit;
  acceptable, but see nit 2.
- **R4 formula**: derivation correct. Pre-commit pycache lines
  transform to `Np` staged `D ` (untracked pycache files vanish
  under `__pycache__/`, clean tracked files gain a `D ` line),
  shards 1–31 drop 31, staged `.gitignore` adds 1:
  `C0 - 31 + 1 + (Np - P0)`; post-commit `C0 - 31 - P0`.
  Sandbox-verified with `Np=3, P0=4` (1 deleted + 1 modified +
  1 clean tracked, 2 untracked, 32 shards): predicted pre 5 /
  post 1, observed pre 5 / post 1 exactly. Snapshot arithmetic
  `C0-30` / `C0-88` also correct. This fully fixes Fix B.
- **Nits 1–3 exclusion** is stated honestly; note nit 1 (unscoped
  `ls-files --others` in step 3) therefore remains live in the
  target — main will see hundreds of lines there and must
  path-scope mentally to shard0.

## Must-fix hole (R4): whole-tree `C0` exact equality in a live tree

`C0` counts the **entire** status (451 lines at audit, mostly
unrelated `??` swarm notes). Between recording at step 0b and the
step-3/4 checks, any live lane landing a note (this audit note
itself is +1) breaks exact equality through no fault of the
sequence — main either churns/stops or learns to wave the gate
through, which defeats it. The original `≈` wording was wrong in
value but right in tolerance. Fix: keep the formula, but make the
**scoped recount** the gate — status path-scoped to
`.gitignore drafts/__pycache__ drafts/banked_t14_shard*/` should
read `Np + 2` lines pre-commit (`A .gitignore` + `Np` `D ` +
shard0 `??`) and `1` post-commit (shard0 only); whole-tree `C0`
delta is then advisory, with any mismatch required to be
attributable to paths outside that scope. (Scoped counts follow
from the same sandbox run: pre lines were exactly
`.gitignore` + 3 `D ` + shard0.)

## Nits (non-blocking)

1. R2 defines `P0` as "same count path-scoped to
   `drafts/__pycache__`" without the literal command; write
   `git status --porcelain -uall -- drafts/__pycache__ | wc -l`
   so main cannot improvise a non-`-uall` variant (collapse would
   undercount).
2. Steps 0/0b could eliminate TOCTOU entirely with path-scoped
   `git commit -- <path>` (review offered it as the alternative);
   guards as written are sufficient, this is belt-and-braces.
   Do **not** path-scope step 4 untested — partial-commit
   re-staging semantics with `rm --cached` deletions + ignored
   on-disk files were not sandbox-verified here.
3. R2's agents.md guard checks the index, not the worktree:
   pre-existing uncommitted `agents.md` edits by another lane
   would be staged wholesale into 0b. `agents.md` is clean at
   audit; add "assert `agents.md` clean before editing, diff
   shows only the rule" for symmetry with the index guard.
   Same shape, lesser: summary file content finality at step 0
   is assumed, not asserted.
4. Steps 0/0b commits are only pushed at step 4; an abort between
   leaves unpushed local commits — harmless, but main should know
   the push covers all three commits, not just cleanup.
5. R5 message wording "`Np` untracked `.pyc`" reads as a noun
   (untracked files) where the verb (newly untracked) is meant;
   inherited from the target, cosmetic.

RESULT swarm116_gitignore_seq_review finds=5_each_once_disjoint_simulated_apply_clean snapshot_HEAD850d710_index_empty_Np57_P0_57_C0_451 R1R3_agentsmd_own_commit_ok R2R5_index_guards_all_commits_ok R4_formula_sandbox_exact_Np_ne_P0_case mustfix=R4_wholetree_C0_exact_gate_live_lane_churn_use_scoped_Np+2_pre_1_post nits=P0_literal_cmd_pathscoped_commit_0_0b_agentsmd_worktree_guard_push_covers_3_commits verdict=apply_ready_after_R4_scoping edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: R4's exact formula is mathematically right but
  operationally fragile — precision was bought by widening scope
  to the whole tree. Rule: count gates in a live tree are
  path-scoped to the paths the sequence touches; whole-tree
  counts are advisory with attribution, never exact gates.
- Trouble: none verifying FINDs/formula — machine count +
  simulated apply + sandbox with `Np ≠ P0` settled all of it.
  Rule: audit a formula in a case where its variables differ,
  not only at the snapshot where they coincide (57 = 57 hides
  sign errors).
