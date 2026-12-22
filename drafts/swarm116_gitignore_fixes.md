# swarm116 — .gitignore spec, 3 review fixes applied (2026-12-21)

Read-only except this note. No edits/git writes/Lean/GHA in repo.
Applies the 3 fixes from `swarm116_gitignore_review.md` to
`swarm116_gitignore_spec.md`. HEAD `850d710`, branch
`Goormaghtigh.goormaghtigh_conjecture.R1.H2` at writing; re-verified:
no `.gitignore`, 57 tracked `.pyc`, summary
`drafts/swarm116_banked_t14_result_summary.md` still `??`, shard0/1
still `??`, shard0+shard31 each contain only `slot.log`.
Amended patterns + probes sandbox-tested in throwaway `/tmp` repo
(observed output below, not expected).

## Fix 1 — probe corrected (was broken)

Spec step 3 used `git check-ignore -v …` expecting exit 1 for shard0;
with `-v` a negation match prints the `!…` line and exits **0**, so
the probe inverted its own signal. Amended probes use **no `-v`**,
exit-code only, one path per call (`-q`), plus positive-visibility
and boundary probes. Observed in sandbox with the exact amended
`.gitignore` below:

```
drafts/banked_t14_shard0/slot.log  exit=1   (visible — Q4 input)
drafts/banked_t14_shard1/slot.log  exit=0   (ignored)
drafts/banked_t14_shard9/slot.log  exit=0   (ignored, [1-9] edge)
drafts/banked_t14_shard10/slot.log exit=0   (ignored, 1[0-9] edge)
drafts/banked_t14_shard31/slot.log exit=0   (ignored, 3[01] edge)
drafts/banked_t14_shard32/slot.log exit=1   (visible — future campaign fails safe)
drafts/__pycache__/x.pyc           exit=0   (ignored)
drafts/banked_20261222_x.log       exit=1   (visible — new evidence never hidden)
.h2build/x.olean                   exit=0   (ignored)
.lake/x                            exit=0   (ignored)
drafts/foo.pyd                     exit=1   (visible — see Fix 2 narrowing)
```

Positive visibility (observed): `git ls-files --others
--exclude-standard` lists `drafts/banked_t14_shard0/slot.log` (and
shard32, the hypothetical banked log); `git status --porcelain -uall
--ignored=matching -- drafts/banked_t14_shard0/slot.log
drafts/banked_t14_shard1/slot.log` prints `?? …shard0/slot.log` /
`!! …shard1/`. Note `-uall` is required — plain porcelain collapses
to `?? drafts/` and the shard0 line never appears.

## Fix 2 — enumeration replaces wildcard+negation; `*.pyc` not `*.py[cod]`

Wildcard `banked_t14_shard*/` + `!…shard0/` negation deleted.
Enumeration covers exactly shards 1–31, needs no negation, leaves
shard0 and any future shard (32+, `shard0_backup/`) visible —
fail-safe for evidence, immune to append-order accidents, and
future campaigns add their own lines (spec's stated preference).
Also `*.py[cod]` → `*.pyc`: `[cod]` also matches `*.pyd` (compiled
extension, plausible deliberate artefact; none tracked today) and
`__pycache__/` already covers the churn.

Exact amended `.gitignore` (repo root, verbatim — apply as-is):

```gitignore
__pycache__/
*.pyc
.h2build/
.lake/
# Raw t14 slot.log evidence, shards 1-31: sole copy on this disk until
# fold; summary in drafts/swarm116_banked_t14_result_summary.md.
# NEVER git clean -X/-x. Shard0 deliberately visible: Q4 verifier input.
drafts/banked_t14_shard[1-9]/
drafts/banked_t14_shard1[0-9]/
drafts/banked_t14_shard2[0-9]/
drafts/banked_t14_shard3[01]/
.DS_Store
```

Still deliberately not ignored: `*.log`, `drafts/banked_*.log`,
`*.olean`, `*.json`, `*.gz`, `*.md`, `*.py`, `*.pyd`. Known
residual: shard patterns ignore *every* file in shards 1–31, not
just `slot.log` (moot today, 32/32 slot.log only) — lanes must not
write per-shard notes inside shard dirs. `.h2build/`/`.lake/` must
never become evidence locations.

## Fix 3 — clean-`-X` hazard + summary-first reorder

Ignoring converts shards 1–31 (~194 MB sole-copy evidence; GHA
artefact retention unverified) from untracked (survives
`git clean -fd`) to ignored (exactly what `git clean -fdX`/`-fdx`
and `git stash -a` delete). Sandbox `git clean -ndX` with amended
patterns: `Would remove drafts/banked_t14_shard{1,9,10,31}/` (+
`.h2build/ .lake/ drafts/__pycache__/`). Hiding is recoverable;
clean is not — this is the main risk, now stated in the
`.gitignore` comment itself. Main should also add the
never-`clean -X/-x` rule to agents.md in the same landing (the
person running clean will not re-read this note). False-clean
effect: after landing, `git status` no longer hints shards exist;
a fresh clone has summary+sha256 but no fold inputs — acceptable
only because the fold runs locally; say so in the commit message.

## Amended sequence (main agent only; supersedes spec steps 1–4)

Preconditions unchanged: lanes touching `drafts/__pycache__` done/
paused; recount `git status --porcelain -uall | wc -l` at apply
time (counts are snapshots); live-lane modified sources not swept.

0. **Summary first (new, before .gitignore):** commit
   `drafts/swarm116_banked_t14_result_summary.md` path-scoped
   (`git add drafts/swarm116_banked_t14_result_summary.md` only).
   No window where raw logs are invisible+cleanable while their
   sha256 record is itself one stray `git clean -fd` from gone.
1. Create `.gitignore` exactly as above. (Ignore ≠ untrack.)
2. Untrack pycache: `git rm -r --cached drafts/__pycache__`
   (sandbox-verified exit 0 even with modified `mumford_gap.pyc`
   present; file stays on disk). The spec's `git add -u
   drafts/__pycache__` alternative is **deleted** — it stages the
   modification as content, not deletion. Do **not** delete the
   on-disk `__pycache__` (unnecessary once ignored, races live
   lanes' imports). Stage `.gitignore` path-scoped. Never
   `git add -A` / `git add drafts/` / `git commit -a`.
3. Verify before committing:
   - `git diff --cached --stat`: `.gitignore` + 57 `.pyc` removals
     only; 0 `slot.log`, 0 modified sources, 0 `.md`/`.py`.
   - Probes from Fix 1, all 11 paths, no `-v`, assert exit codes
     exactly as observed; plus `ls-files --others
     --exclude-standard` lists shard0/slot.log and the `-uall
     --ignored=matching` `??`/`!!` pair.
   - `git clean -ndX` reviewed by eye: expect shards 1–31 +
     build dirs listed; confirm nobody runs it for real.
   - `git status --porcelain -uall` drop ≈55 pycache + 31 shard
     lines (recount with `-uall`; porcelain collapse makes a
     mismatch non-fatal without checking).
4. Own cleanup commit; message names 57 untracked `.pyc`, shard
   1–31 exclusion, sole-copy/clean-`-X` warning, local-fold
   assumption. Push within standing H2 approval; record new head.
   Not folded into notes/code/Q4 commit. Rollback note: revert
   restores tracked `.pyc` but may silently overwrite regenerated
   ignored bytecode at those paths — harmless; raw slot.logs
   untouched either way.

Retention unchanged and now load-bearing: do not delete raw
slot.logs until summary committed (step 0) **and** t14 fold run or
main archives raw logs outside git. Shard0 stays visible until Q4
commit C + fold complete.

RESULT swarm116_gitignore_fixes fix1_probe=no_v_exitcode_plus_visibility_boundary_sandbox_observed fix2_enumeration_1-31_no_negation_pyc_not_pycod fix3_cleanX_hazard_in_comment_summary_committed_first sequence=0summary_1gitignore_2rm_cached_only_3probes_4own_commit gitignore_exact_block_above edits=1_note_only git_writes=0 lean_run=0 gha_run=0 closes=0 EXIT:0

## Friction footer

- Trouble: review's recommended block had no observed probe output
  attached; had to sandbox-run it here to paste real exits (all as
  review predicted). Rule (review's, applied): probe specs paste
  observed sandbox output, never expected.
- Trouble: `git status --porcelain --ignored=matching` without
  `-uall` collapses to `?? drafts/`, hiding the very shard0 line
  the probe asserts. Rule: visibility probes always `-uall` or
  path-scoped to the file.
- Trouble: none in repo state — HEAD/counts/summary-untracked all
  matched review exactly; snapshot discipline held.
