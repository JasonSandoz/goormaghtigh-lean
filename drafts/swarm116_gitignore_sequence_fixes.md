# swarm116 — gitignore sequence fixes A/B, exact FIND–REPLACE (2026-12-21)

Read-only except this note. No edits/git writes/Lean/GHA in repo.
Target: `drafts/swarm116_gitignore_fixes.md` only, per
`swarm116_gitignore_fixes_review.md` Fix A (index-sweep guard +
agents.md stat conflict) and Fix B (status-drop mistimed). Block,
probes, steps 1–2 unchanged. Apply the 5 replacements below in any
order (disjoint, each FIND occurs once); nits 1–3 of the review are
not included. Snapshot at writing: HEAD `850d710`, index empty,
`Np = P0 = 57` (definitions in R2) — formulas, not 57, are the gate.

## R1 (A) — agents.md: own commit before step 1, not "same landing"

FIND:
```find
`.gitignore` comment itself. Main should also add the
never-`clean -X/-x` rule to agents.md in the same landing (the
person running clean will not re-read this note). False-clean
```

REPLACE:
```replace
`.gitignore` comment itself. Main should also add the
never-`clean -X/-x` rule to agents.md in its **own commit**
(step 0b below, after the summary commit and before step 1 creates
`.gitignore`) — not in the cleanup commit, whose step-3 stat gate
requires 0 `.md`; the rule is then in place before shards become
ignored (the person running clean will not re-read this note).
False-clean
```

## R2 (A) — step 0 index guard + step 0b + record counts for Fix B

FIND:
```find
0. **Summary first (new, before .gitignore):** commit
   `drafts/swarm116_banked_t14_result_summary.md` path-scoped
   (`git add drafts/swarm116_banked_t14_result_summary.md` only).
   No window where raw logs are invisible+cleanable while their
   sha256 record is itself one stray `git clean -fd` from gone.
```

REPLACE:
```replace
0. **Summary first (new, before .gitignore):** a path-scoped `add`
   does **not** make a plain `git commit` path-scoped — it commits
   the whole index, including anything a live lane staged. Guard:
   first assert `git diff --cached --stat` is **empty** (if not,
   stop; do not unstage or sweep another lane's work), then
   `git add drafts/swarm116_banked_t14_result_summary.md` only,
   re-assert `git diff --cached --stat` shows **only** that file,
   then commit. No window where raw logs are invisible+cleanable
   while their sha256 record is itself one stray `git clean -fd`
   from gone.
0b. **agents.md rule, own commit:** same guard — assert index empty,
   stage `agents.md` only, assert `git diff --cached --stat` shows
   only `agents.md`, commit. (Keeps step 3's "0 `.md`" gate true.)
   Then record, immediately before step 1: `C0` =
   `git status --porcelain -uall | wc -l`, `P0` = same count
   path-scoped to `drafts/__pycache__`, `Np` =
   `git ls-files drafts/__pycache__ | wc -l`.
```

## R3 (A) — step-3 stat gate: formula count, agents.md already landed

FIND:
```find
   - `git diff --cached --stat`: `.gitignore` + 57 `.pyc` removals
     only; 0 `slot.log`, 0 modified sources, 0 `.md`/`.py`.
```

REPLACE:
```replace
   - `git diff --cached --stat`: `.gitignore` + `Np` `.pyc` removals
     only; 0 `slot.log`, 0 modified sources, 0 `.md`/`.py`
     (summary and agents.md already landed in steps 0/0b).
```

## R4 (B) — status drop: pre-commit ≈31, pycache drop is post-commit

FIND:
```find
   - `git status --porcelain -uall` drop ≈55 pycache + 31 shard
     lines (recount with `-uall`; porcelain collapse makes a
     mismatch non-fatal without checking).
```

REPLACE:
```replace
   - `git status --porcelain -uall` count, **pre-commit** (measured
     against `C0` from step 0b): expect `C0 - 31 + 1 + (Np - P0)` —
     31 shard lines gone, 1 staged `.gitignore` line added, and
     pycache lines **transformed, not dropped** (staging turns them
     into `Np` staged `D ` lines). Snapshot `Np = P0 = 57` ⇒
     `C0 - 30`. Do not expect the pycache drop yet; it lands
     **post-commit** (step 4): expect `C0 - 31 - P0`
     (snapshot `C0 - 88`). Recount with `-uall`; porcelain collapse
     makes a mismatch non-fatal without checking.
```

## R5 (A) — step 4: re-assert index immediately before committing

FIND:
```find
4. Own cleanup commit; message names 57 untracked `.pyc`, shard
   1–31 exclusion, sole-copy/clean-`-X` warning, local-fold
   assumption. Push within standing H2 approval; record new head.
```

REPLACE:
```replace
4. Own cleanup commit: immediately before committing, re-run the
   step-3 `git diff --cached --stat` assertion (a lane may have
   staged since step 3; plain `git commit` would sweep it) and
   commit only if it still shows `.gitignore` + `Np` `.pyc`
   removals and nothing else — otherwise stop, do not unstage
   others' work. Message names `Np` untracked `.pyc`, shard
   1–31 exclusion, sole-copy/clean-`-X` warning, local-fold
   assumption. Push within standing H2 approval; record new head.
   Then run the post-commit status-count check from step 3
   (`C0 - 31 - P0`).
```

## Post-apply check (main, after replacements, before step 0)

- `grep -n "same landing\|≈55"` on the fixes note: no hits.
- Sequence reads 0 summary → 0b agents.md → 1 `.gitignore` →
  2 `rm --cached` → 3 verify (stat + probes + pre-commit count) →
  4 guarded cleanup commit + post-commit count; every commit has
  an index guard; step-3 "0 `.md`" and step-4 own-commit agree.

RESULT swarm116_gitignore_sequence_fixes fixA=R1_agentsmd_own_commit_0b+R2_step0_index_guard+R3_stat_formula+R5_step4_reassert_before_commit fixB=R4_precommit_C0-31+1+(Np-P0)_snapshot_C0-30_postcommit_C0-31-P0_snapshot_C0-88 finds=5_disjoint_each_once snapshot_HEAD=850d710_index_empty_Np57_P0_57 nits123=excluded edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: hard-coded 57 in step 3/4 would drift like the review's
  55→57 pycache count did. Rule: sequence gates use a recorded
  variable (`Np`/`P0`/`C0` at a named step) with the snapshot value
  as example only, never as the assertion.
- Trouble: none verifying FINDs — line-numbered read of the target
  made each FIND copyable verbatim. Rule: FIND–REPLACE specs are
  drafted from a numbered read and machine-checked for exactly-one
  occurrence before handoff.
