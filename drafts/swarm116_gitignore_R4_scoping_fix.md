# swarm116 — R4 must-fix: path-scoped status gate, exact FIND–REPLACE (2026-12-21)

Read-only except this note. No edits/git writes/Lean/GHA in repo.
Per `swarm116_gitignore_seq_review.md` must-fix: R4's whole-tree
`C0` exact equality breaks under any live lane landing a note
between step 0b and steps 3/4. Fix below makes the **scoped
recount the gate** and demotes whole-tree `C0` to advisory.
Apply the 2 replacements to `drafts/swarm116_gitignore_sequence_fixes.md`
(R4 REPLACE block + R5 tail) **before** applying R1–R5 to
`swarm116_gitignore_fixes.md`; the FIND texts are verbatim what
R4/R5 would insert, so the same pair also works on the fixes note
if R4/R5 were already applied. Each FIND occurs exactly once in
the sequence-fixes note (machine-checked).

**Pathspec trap (verified live + sandbox):** the review's literal
`drafts/banked_t14_shard*/` matches **0** lines silently (trailing
slash after `*`); the gate must use quoted `'drafts/banked_t14_shard*'`
(no slash). Live tree at writing: scoped count with the corrected
pathspec = 89 (`P0 = 57` pycache + 32 shard lines, no `.gitignore`
yet); with the slash variant = 57. Sandbox (`Np = 3`, `P0 = 4`,
32 shards, full sequence): pre-commit scoped = 5 = `Np + 2`
(`A  .gitignore`, 3× `D  drafts/__pycache__/…`,
`?? drafts/banked_t14_shard0/slot.log`), post-commit = 1
(shard0 only) — exactly as specified below; slash variant read
4 pre-commit (shard0 invisible to the gate).

## S1 — R4: scoped gate, whole-tree advisory

FIND:
```find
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

REPLACE:
```replace
   - **Path-scoped status count — this is the gate** (whole-tree
     counts churn under live lanes and must not gate):
     `git status --porcelain -uall -- .gitignore drafts/__pycache__ 'drafts/banked_t14_shard*'`
     (quoted, **no trailing slash** — `'drafts/banked_t14_shard*/'`
     silently matches nothing). **Pre-commit** expect exactly
     `Np + 2` lines with exactly this composition: `A  .gitignore`,
     `Np` × `D  drafts/__pycache__/…` (pycache lines transformed,
     not dropped — the drop lands post-commit), and
     `?? drafts/banked_t14_shard0/slot.log`; nothing else in scope.
     Snapshot `Np = 57` ⇒ 59. **Post-commit** (step 4) the same
     command must read exactly `1`: the shard0 line only. Any
     scoped mismatch: stop and inspect — do not commit. Whole-tree
     `git status --porcelain -uall | wc -l` vs `C0` (step 0b;
     `P0` = `git status --porcelain -uall -- drafts/__pycache__ | wc -l`)
     is **advisory only**: predicted `C0 - 31 + 1 + (Np - P0)`
     pre-commit (snapshot `C0 - 30`), `C0 - 31 - P0` post-commit
     (snapshot `C0 - 88`); a whole-tree mismatch does not stop the
     sequence if the scoped gate is exact and the differing lines
     are all outside the scoped paths (live-lane notes).
```

## S2 — R5 tail: post-commit check is the scoped count, not `C0`

FIND:
```find
   Then run the post-commit status-count check from step 3
   (`C0 - 31 - P0`).
```

REPLACE:
```replace
   Then run the post-commit scoped status check from step 3:
   the path-scoped command must read exactly `1`
   (`?? drafts/banked_t14_shard0/slot.log` only); whole-tree
   `C0 - 31 - P0` is advisory (live-lane churn outside scope
   does not fail it).
```

## Post-apply check (main)

- `grep -n "Np + 2"` on the amended note: hits in R4; the only
  `C0 - 31 - P0` mentions are labelled advisory (R4 + step 4).
- Sequence otherwise unchanged: 0 summary → 0b agents.md →
  1 `.gitignore` → 2 `rm --cached` → 3 verify (stat + probes +
  scoped pre-commit gate `Np + 2`) → 4 guarded cleanup commit +
  scoped post-commit gate `1`.

RESULT swarm116_gitignore_R4_scoping_fix mustfix=wholetree_C0_exact_gate_demoted_advisory gate=pathscoped_Np+2_pre_1_post_shard0_only pathspec_trap=shard_star_slash_matches_0_use_quoted_shard_star_no_slash live_scoped_now=89_P0_57_plus_32shards sandbox_Np3_P0_4_pre5_post1_exact finds=2_each_once edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: the review's suggested scoped pathspec
  (`drafts/banked_t14_shard*/`) silently matches 0 lines — copying
  it verbatim would have made the new gate blind to shard0, the
  one line it exists to protect. Rule: every pathspec in a gate
  command is run once against the live tree (or sandbox) and its
  observed count recorded before handoff; silent-zero pathspecs
  are indistinguishable from success.
- Trouble: none with the counts themselves — sandbox with
  `Np ≠ P0` reproduced `Np + 2` / `1` exactly, composition
  included. Rule (kept): gate on count **and** composition, so a
  compensating pair of errors cannot pass.
