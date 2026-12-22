# swarm116 — .gitignore + pycache cleanup spec (2026-12-21)

Read-only audit + spec only. No edits besides this note, no git writes, no
Lean/GHA. Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, HEAD
`850d7101c2459149b9d47b394e498366632b617b` at audit. Counts are a live
snapshot (swarm116 lanes still writing; dirty total was 403 porcelain lines
and drifting) — recount immediately before applying.

## Findings

1. **No `.gitignore` exists** anywhere in the repo (root or `drafts/`),
   no `.gitattributes`, no `core.excludesFile`, `.git/info/exclude` empty.
   `git check-ignore` confirms nothing is ignored. Two draft patch specs
   (`hensel_module_fix.md`, `h2_check_extension_patch.md`) already assume
   a `.gitignore` with `.h2build/` in it — that assumption is currently
   false.
2. **Pycache is tracked**: 57 `drafts/__pycache__/*.cpython-312.pyc` in
   HEAD (of 2319 tracked files). Working tree at audit: 52 deleted,
   1 modified (`mumford_gap`), 3 untracked (`crack19`, `crack33`,
   `generic_selmer_verifier`); 8 `.pyc` present on disk (292 KB). Every
   Python run in `drafts/` re-dirties the tree, and a sweep commit would
   bank binary churn.
3. **Banked logs are evidence, two different kinds**:
   - 70 tracked `drafts/banked_20261221_*.log` (15.9 MB total) — GHA
     RESULT/EXIT records. These are the quotable bank; **never ignore
     or untrack them**. Likewise 521 tracked `*.log` repo-wide are
     largely check evidence, so a blanket `*.log` ignore is wrong here
     (it would silently hide new RESULT/EXIT logs, e.g. the 3 untracked
     `swarm112_*_verify.log`).
   - 32 untracked dirs `drafts/banked_t14_shard{0..31}/slot.log`,
     202,397,021 bytes total (~5.7–8.1 MB each), 32/32 one RESULT +
     `EXIT:0`, `delta_paid=0 grh=1`. Raw commit = ~202 MB permanent
     history bloat. RESULT/EXIT + per-shard sha256 are already extracted
     in `drafts/swarm116_banked_t14_result_summary.md` (untracked at
     audit — commit that summary before any raw-log deletion).
   - **Shard0 exception**: `swarm116_main_apply_order.md` commit C (Q4)
     plans to commit `drafts/banked_t14_shard0/slot.log` (8,147,629 B)
     as the GHA verifier input, explicitly *not* shards 1–31. A blanket
     `drafts/banked_t14_shard*/` ignore would hide shard0 and break
     that plan (plain `git add` would silently skip it).
4. Other build artefacts: `.h2build/` exists (empty, untracked),
   `.lake/` absent. Two tracked root `*.olean`
   (`h2_t20_t21_finite.olean` 11.4 MB, `h2_t22_y4096_ext.olean`) and
   16 tracked `drafts/t12_reduced/*.gz`, 1 tracked `*.gp.bak` — all
   deliberate banks; do not blanket-ignore `*.olean`/`*.gz`/`*.bak`.
   `.git` is 66 MB; `drafts/` on disk 267 MB, mostly the t14 shards.

## Proposed `.gitignore` (repo root, minimal)

```gitignore
# Python bytecode — regenerated on every run, never evidence
__pycache__/
*.py[cod]

# Lean build output (tracked root *.olean banks are unaffected)
.h2build/
.lake/

# Raw GHA slot-log banks: RESULT/EXIT summary is committed instead.
# Shard0 is carved out: it is the planned Q4 verifier input (commit C).
drafts/banked_t14_shard*/
!drafts/banked_t14_shard0/
!drafts/banked_t14_shard0/slot.log

.DS_Store
```

Deliberately **not** ignored: `*.log`, `drafts/banked_*.log`, `*.olean`,
`*.json`, `*.gz`, `*.md`, `*.py` — all are evidence or source in this
repo. Future banked dirs: prefer extending the narrow pattern per
campaign (e.g. `drafts/banked_t17_shard*/`) over a general
`drafts/banked_*/`, which would also hide a future verifier-input log
that *must* be committed; if generalised, keep the summary-first rule
below and expect `git add -f` for any verifier input.

## Cleanup sequence (main agent only, separate commit)

Preconditions: swarm116 lanes touching `drafts/__pycache__` done or
paused; recount `git status --porcelain -uall | wc -l`; the 5 modified
tracked sources (`bddf_t14_shards.py`, `gen_cond2_bridge.py`,
`t17_selmer_fast_v4.gp`, `t17_v4_dispatch.py`, `verify_t17_v4.py`) are
live-lane property and must not be swept in.

1. Create `.gitignore` exactly as above. (Ignore rules alone do **not**
   untrack the 57 tracked `.pyc` — step 2 does.)
2. Stage only: `.gitignore` + pycache deletions/untracking, path-scoped,
   e.g. `git add .gitignore` and `git add -u drafts/__pycache__`
   (records the 52 deletions + `mumford_gap` modification as a deletion
   only if the file is removed first; cleaner: `git rm -r --cached
   drafts/__pycache__` then delete the on-disk dir, so all 57 leave the
   index in one shape). Never `git add -A` / `git add drafts/` /
   `git commit -a` in this tree.
3. Verify before committing:
   - `git diff --cached --stat`: expect `.gitignore` + 57 `.pyc`
     removals only; 0 `slot.log`, 0 of the 5 modified sources,
     0 `.md`/`.py` notes.
   - `git check-ignore -v drafts/__pycache__/x.pyc
     drafts/banked_t14_shard1/slot.log .h2build/x.olean` → all ignored;
     `git check-ignore -v drafts/banked_t14_shard0/slot.log
     drafts/banked_20261221_t9box_50854096868.log` → **not** ignored
     (exit 1). If the shard0 negation does not re-include, do not
     commit — fall back to enumerating shards 1–31
     (`drafts/banked_t14_shard[1-9]/`, `…shard1[0-9]/`, `…shard2[0-9]/`,
     `…shard3[01]/`) and re-probe.
   - `git status --porcelain` drops by ~55 pycache lines + 31 shard
     dirs; shard0 still shows `??` until commit C banks it.
4. Commit as its own cleanup commit (message names the 57 untracked
   `.pyc` + banked-shard exclusion), push within standing H2 approval,
   record new head. Do not fold into a notes/code/Q4 commit.
5. Optional follow-up, separate decision: `PYTHONDONTWRITEBYTECODE=1`
   in local Python dispatch habits so `__pycache__` stops regenerating
   on disk at all. Not required once ignored.

## Banked-log retention rule

- Ignoring shards 1–31 does not delete them. The t14 verifier fold
  (`bddf_t14_shards.py --verify-log drafts/banked_t14_shard*/slot.log`)
  still needs the raw files locally (or re-downloaded GHA artefacts,
  whose retention is unverified). **Do not delete raw slot.logs** until
  (a) `swarm116_banked_t14_result_summary.md` (RESULT/EXIT + sha256 per
  shard) is committed, and (b) the fold has run or main explicitly
  archives the raw logs outside git. After the fold, removal is a disk
  decision, not a git one.
- Shard0 stays visible/committable until Q4 + fold complete; only then
  consider dropping the negation (and `git rm --cached` if it was
  banked and no longer needed as a GHA input).
- Every future raw-log bank: extract RESULT/EXIT + sha256 summary
  first, commit the summary, ignore the raw dir in the same change.

## Risks

- **Evidence hiding** (main risk): over-broad patterns (`*.log`,
  `drafts/banked_*/` without carve-out) silently swallow RESULT/EXIT
  banks; a missed bank looks identical to a run that never happened.
  Mitigated by narrow patterns + check-ignore probes in step 3.
- **Negation fragility**: `!` re-inclusion fails if a parent dir is
  excluded; here `drafts/` itself is not excluded, but probe shard0
  explicitly (fallback patterns given).
- **History bloat is one-way**: one `git add -A` before this lands
  banks ~202 MB of slot.logs + pycache churn permanently; fixing needs
  history rewrite. Until the cleanup commit lands, path-scoped adds
  only (per `swarm116_dirty_tree_triage.md`).
- **Live-lane collision**: pycache deletions/modification are partly
  side effects of running lanes; untracking mid-flight is safe for
  Python (bytecode regenerates) but the commit must not capture the
  5 modified sources or half-written swarm116 notes.
- **Stale tracked banks**: `.gitignore` does not shrink history — the
  57 `.pyc`, 70 banked logs, 11.4 MB `.olean` already in history stay.
  No history rewrite proposed; that would need Jason.
- Rollback: reverting the cleanup commit restores tracked `.pyc`
  (contents in history) and removes ignore rules; no data loss either
  way, since raw slot.logs are never deleted by this spec.

RESULT swarm116_gitignore_spec gitignore_present=0 tracked_pyc=57 pyc_status=52D_1M_3untracked banked_tracked_logs=70_15.9MB_keep banked_t14_shards=32_202397021B_ignore_except_shard0_Q4_input blanket_log_ignore=rejected_evidence proposal=root_gitignore_9_lines cleanup=separate_pathscoped_commit probes=check-ignore_5_paths raw_log_deletion=held_until_summary_committed_plus_fold edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: two draft specs already assumed `.h2build/` was gitignored;
  it is not — no `.gitignore` exists at all. Smallest fix: this spec's
  root file + probe step; future patch specs should `git check-ignore`
  before assuming.
- Trouble: counts drifted during the audit (dirty 403 and growing,
  untracked pyc 2→3 since the triage note minutes earlier). Rule:
  every count in a swarm note is a snapshot; main recounts at apply
  time (already in the sequence above).
- Trouble: shard0 carve-out is only discoverable by cross-reading
  `swarm116_main_apply_order.md`; a gitignore lane working alone would
  have hidden the Q4 input. Rule: banked-log exclusion always checks
  for a planned verifier-input commit first.
