# swarm116 — review of gitignore R4 scoping fix S1/S2 (2026-12-21)

Read-only except this note. No edits/git writes/Lean/GHA.
Target: `drafts/swarm116_gitignore_R4_scoping_fix.md` (S1 scoped
gate `Np + 2` pre / `1` post, S2 R5 tail, pathspec trap).
Verdict: **sound — apply as written.** All claims reproduced;
two nits below, neither blocking.

## Verified

- **FINDs:** S1 and S2 FIND each occur exactly once in
  `swarm116_gitignore_sequence_fixes.md`, 0× in
  `swarm116_gitignore_fixes.md` (R1–R5 not yet applied — correct).
  Simulated both orders in memory (S→seq then R→fixes; R→fixes
  then S→fixes): S FINDs occur once each post-R, and the two
  final texts are **byte-identical**. The "same pair also works
  if R4/R5 already applied" claim holds.
- **Post-apply grep claims:** final text has `Np + 2` ×1 (R4);
  spaced `C0 - 31 - P0` ×2, both labelled advisory (R4, step 4).
- **Pathspec trap, live** (HEAD `850d710`, index empty, no
  `.gitignore`): scoped
  `git status --porcelain -uall -- .gitignore drafts/__pycache__ 'drafts/banked_t14_shard*'`
  = **89** = 57 pycache + 32 shard `slot.log` lines; slash variant
  `'drafts/banked_t14_shard*/'` = **57** (all shards silently
  invisible). Exactly as claimed. `Np = P0 = 57` (pycache: 52
  ` D`, 1 ` M`, 4 `??`; 57 tracked).
- **Sandbox** (`/tmp`, `Np = 3`, `P0 = 4`: tracked deleted +
  modified + clean, 2 untracked `.pyc`, 32 shards, exact
  `.gitignore` block): pre-commit scoped = **5 = `Np + 2`** with
  exact composition (`A  .gitignore`, 3× `D  …pyc`,
  `?? …shard0/slot.log`); slash variant = 4 (shard0 invisible);
  post-commit scoped = **1** (shard0 only). Composition gate also
  catches `AM .gitignore` / extra shard0 files by construction.
- **Pathspec overreach is fail-safe:** `'drafts/banked_t14_shard*'`
  also catches a future `shard32/`, `shard0_backup/`, or a stray
  `banked_t14_shard*.log` file (sandbox shard32: scoped 1→2) —
  gate stops for inspection rather than passing blind. Desired,
  but main should expect a stop, not a pass, if a new campaign
  lands shard dirs before the cleanup commit.

## Nits (non-blocking)

1. **Advisory whole-tree formula** omits other newly-ignored
   lines (`.lake/`, `.h2build/`, `.DS_Store`, `*.pyc` outside
   `drafts/__pycache__`): any such line in `C0` vanishes at
   step 1 unaccounted (sandbox with one `.lake/x`: predicted
   pre 6 vs observed 5, post 2 vs 1). Live tree today has **0**
   such lines (whole-tree 472, none outside
   `drafts/__pycache__`), so the formula is currently exact;
   and since it is advisory with the outside-scope clause, a
   future deviation cannot block or falsely pass the sequence.
2. **Stale labels after applying S to the sequence note:** its
   RESULT line still describes the old whole-tree gate
   (`fixB=R4_precommit_C0-31+1+…`) and the R4 heading still reads
   "status drop: pre-commit ≈31". The S-note's post-apply check
   doesn't flag either. Cosmetic; fix only if main touches that
   note anyway — the operative REPLACE text is unambiguous.

RESULT swarm116_gitignore_scoping_review verdict=sound_apply_as_written S1S2_finds=each_once_seq_0_base_both_orders_byte_identical postapply_grep=Np+2_x1_C0form_x2_advisory live_scoped=89_slash57_NpP0_57 sandbox_Np3_P0_4_pre5_exact_composition_post1_slash4 pathspec_overreach=shard32_stops_gate_failsafe nits=advisory_formula_omits_other_ignored_lines_live0_stale_RESULT_heading edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: none reproducing — author's live counts and sandbox
  numbers matched exactly, including the silent-zero slash
  pathspec. Rule (kept, author's): gate commands are run once
  against live tree/sandbox with observed count recorded;
  this review re-ran rather than re-read, which is what makes
  the confirmation worth anything.
- Trouble: the one deviation found (advisory formula vs
  `.lake/`) only appeared because the sandbox included a
  `.lake/x` the author's didn't. Rule: sandbox fixtures for a
  `.gitignore` gate should include one file per ignore pattern,
  not only the paths the gate scopes to — unscoped patterns are
  where count formulas silently leak.
