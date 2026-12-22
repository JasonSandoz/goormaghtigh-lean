# swarm116 — audit of swarm116_gitignore_fixes.md (2026-12-21)

Read-only except this note. No edits/git writes/Lean/GHA in repo.
HEAD `850d710` unchanged. Verdict: **apply-ready after 2 sequence
wording fixes** (below); block and probes verified exactly.

## Verified (independent sandbox `/tmp`, exact amended block)

- Block byte-identical to review's recommended block (12 lines).
- All 11 probes reproduced with exact exit codes: shard0=1,
  shard1/9/10/31=0, shard32=1, `__pycache__/x.pyc`=0,
  `banked_20261222_x.log`=1, `.h2build/x.olean`=0, `.lake/x`=0,
  `foo.pyd`=1. Extra boundaries also fail-safe visible:
  `shard0_backup/slot.log`=1, `shard00/slot.log`=1.
- Visibility: `ls-files --others --exclude-standard` lists shard0;
  `status --porcelain -uall --ignored=matching -- <shard0> <shard1>`
  prints `?? …shard0/slot.log` / `!! …shard1/` exactly as claimed.
- `git clean -ndX` lists shard dirs 1–31 shape + build dirs, as
  claimed (sandbox also: `.DS_Store`, nested build dirs — see nit 3).
- `git rm -r --cached drafts/__pycache__` exit 0 with modified
  `mumford_gap` **and** a deleted tracked `.pyc` present (real tree
  has 52 D + 1 M); file stays on disk; `diff --cached --stat` =
  `.gitignore` + pyc removals only.
- Rollback claim confirmed: revert silently overwrites regenerated
  ignored `.pyc` at restored paths (modified content lost, harmless).
- Repo claims re-verified: no `.gitignore`; 57 tracked `.pyc`, all
  in `drafts/__pycache__`; 0 tracked `.pyd`/`.DS_Store`; summary +
  shard0/1 still `??`; 32/32 shards contain only `slot.log`;
  shards 1–31 = 194.25 MB decimal (202,397,021 − 8,147,629), "~194 MB"
  correct; summary carries per-shard sha256. Index currently clean
  (nothing staged) — but see fix A, that is a snapshot, not a guard.

## Fix A (sequence, must): step 0 can sweep a dirty index

Step 0 says path-scoped `git add <summary>` then commit — but a
plain `git commit` commits the **whole index**, including anything
a live lane staged meanwhile. Step 3's `diff --cached --stat` guard
protects the cleanup commit, not the summary commit. Amend step 0
(and step 4 for symmetry): assert `git diff --cached --stat` shows
only the summary before committing, or commit path-scoped
(`git commit -- drafts/swarm116_banked_t14_result_summary.md`).
Same-landing agents.md rule (Fix 3 text) likewise conflicts with
step 3's "0 `.md`" stat and step 4's own-commit rule: put agents.md
in its own commit or amend the expected stat — as written, main
following both instructions fails its own verify gate.

## Fix B (sequence, must): status-drop bullet is mistimed

Step 3 (pre-commit) expects porcelain drop "≈55 pycache + 31 shard".
Sandbox: staging transforms pycache lines to staged `D ` lines —
they do not drop pre-commit (real tree: 57 pycache lines now,
52 D + 1 M + 4 `??`, drifted +1 since the fixes note; staged they
become 57 `D `). Pre-commit drop ≈ 31 shard − ~0 pycache;
post-commit drop ≈ 57 + 31. As written main sees ~30 fewer dropped
than expected at the verify gate and may churn. Move the drop
check to after step 4, or restate pre-commit expectation.

## Nits (non-blocking)

1. Step 3 `ls-files --others --exclude-standard` lost the review's
   path argument; unscoped it lists hundreds of lines in this tree.
   Path-scope it to `drafts/banked_t14_shard0/slot.log`.
2. "`git stash -a` delete" overstates: `-a` removes ignored files
   from the worktree but stores them in the stash (recoverable
   until drop). Hazard direction right; wording only.
3. `.h2build/`, `.lake/`, `.DS_Store`, `__pycache__/` match at
   **any depth** (sandbox: `drafts/.h2build/y`, `sub/.lake/z`,
   `sub/.DS_Store` all ignored), not just root. Harmless here,
   but the "never evidence locations" rule extends to nested
   dirs of those names; `clean -ndX` expectation should include
   `.DS_Store`/nested build dirs, not only shards + root build dirs.

RESULT swarm116_gitignore_fixes_review block=byte_identical_to_review probes11=all_exact_sandbox boundaries_shard32_backup_00=visible rm_cached_modified_plus_deleted=ok rollback_overwrite=confirmed repo_claims=all_reverified pycache_lines_now=57_snapshot_drift fixes_needed=A_step0_index_sweep_guard_plus_agentsmd_stat_conflict B_status_drop_mistimed_precommit nits=lsfiles_unscoped_stash-a_wording_anydepth_patterns verdict=apply_ready_after_A_B edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: fixes note's step-3 drop figure was inherited from the
  spec ("~55 + 31") without re-deriving it against staged-state
  porcelain; sandbox staging exposed the timing error. Rule: any
  expected `git status` delta in a sequence states whether it is
  measured pre-stage, post-stage, or post-commit.
- Trouble: path-scoped `git add` was treated as path-scoped commit
  in step 0. Rule: sequence steps that commit name the index guard
  (`diff --cached --stat` assertion or `commit -- <path>`) for
  every commit, not only the final one.
- Trouble: none in block/probes — observed-output discipline from
  the review held; every claimed exit reproduced first try.
