# swarm116 — Adversarial review of proposed `repo_deps` workflow change (audit)

Date: 2026-12-21. Light audit, read-only except this file: read
`drafts/swarm116_assembly_venue_prep.md` and
`.github/workflows/heavy-slot.yml` in full; `ls`/`grep`/`git ls-files -s`
(no tracked symlinks in repo today; root has hyphenated `.lean` files,
e.g. `bgk1-jay.lean`; kill importers at root: inert_locks,
split_and_ternary, eq0_local_obstruction). No edits elsewhere, no git
write, no Lean/GHA/CAS, no dispatch. H2 OPEN (~84% / ~58% judgement;
this lane moves neither, closes=0).

## Verdict

**Approve the shape, with four amendments before main commits it.**
The core design is sound: opt-in input, default empty = current
behaviour, `env:` instead of `${{ }}` script interpolation, `set -ef`,
fail-closed before Run slot, workspace-first `LEAN_PATH` copied from
Run slot, flags mirroring the banked kill check, sha256 of source and
olean. Threat model first, because it calibrates everything below:
`workflow_dispatch` requires repo write access, and any dispatched
Lean target already executes arbitrary elaborator/IO code on the
runner. So `repo_deps` injection is **not a privilege boundary** —
nobody gains runner access they did not already have. The real risks
are (a) accidental/mis-typed dispatch silently checking the target
against something other than the reviewed source (evidence integrity),
(b) unbounded time burn against frozen caps, (c) failure evidence
that cannot be banked. Findings are ranked on that basis.

## Findings

### F1 (amend): leading-dash dep is parsed as a Lean option

Charset `[!A-Za-z0-9_./-]` admits `-` anywhere, including first
character. `repo_deps=-Dfoo.lean` (or any `-…​.lean` token) passes the
case guard and `test -f`, then `lean -j1 -s65536 -o … "$src"` parses
`$src` as a command-line option, not a file; same for
`sha256sum "$src"` and `ls -l "${src%.lean}.olean"`. Today no such
file exists, so this needs a crafted filename committed first — but
the guard's whole purpose is refusing weird paths, and it misses the
one character class that changes argv semantics. Fix is one pattern:
refuse `-*` and `.*` leading, or tighten to a positive shape (F2).
Belt-and-braces: `sha256sum -- "$src"`, `ls -l -- …`, and
`lean … -- "$src"` if Lean 4.34 accepts `--` (unverified here; the
guard fix alone suffices and does not depend on that).

### F2 (amend): path guard admits non-module paths and symlink escapes

The guard refuses absolute/`..`/bad-charset/non-`.lean`, but admits:
`./x.lean`, `a//b.lean`, `a/./b.lean`, `.github/x.lean`,
`slot-out/x.lean` (olean then lands in the uploaded artifact —
exactly the bloat/commit-an-olean path the venue sheet rejects),
hyphenated components (`bgk1-jay.lean` exists at root; its olean can
never be imported under a valid module name, so building it is pure
waste that looks like success), and — the integrity-relevant one —
**symlinked components**: `dir/link.lean` where `dir` is a symlink
out of the workspace makes `lean -o dir/link.olean` write outside
`$GITHUB_WORKSPACE`, potentially overwriting a Mathlib/OAI olean and
poisoning the very target check the slot exists to certify; a
pre-existing symlinked `${src%.lean}.olean` does the same via `-o`
following the link. No tracked symlinks exist today
(`git ls-files -s`, mode 120000: none), so this is a future-commit
hazard, not a live one — but the guard is being written now, once.
Replace the case block with a positive module-path shape plus a
realpath containment check:

```bash
case "$src" in
  *[!A-Za-z0-9_/]*.lean|/*|*//*|*/|slot-out/*) refuse ;;
esac
# each component must be a valid module component; no dot/hyphen/leading digit-or-dash
echo "$src" | grep -Eq '^[A-Za-z_][A-Za-z0-9_]*(/[A-Za-z_][A-Za-z0-9_]*)*\.lean$' || refuse
real=$(realpath -m "$src"); case "$real" in "$GITHUB_WORKSPACE"/*) ;; *) refuse ;; esac
[ -L "$src" ] && refuse; [ -L "${src%.lean}.olean" ] && refuse
```

This also subsumes F1 and the `..` check, and makes the subdirectory
constraint (venue risk 5) explicit: only paths that *are* module
names are buildable. Note it refuses building the hyphenated root
files as deps — correct, they are unimportable anyway. (Exact shell
spelling is main's; the invariant is: positive shape + containment +
no symlink at source or output.)

### F3 (amend): dep count unbounded × 1800s each = cap bypass by list length

Venue risk 1 prices one dep (1800 + 3600 inner fits 180 min), but
nothing bounds the *number* of deps: `repo_deps` with 20 entries is
20×1800s = 10h of authorised Lean, truncated only by
`timeout_minutes` — which the dispatcher also sets (`fromJSON`, no
validation; GHA hard cap 360). Frozen caps are thereby soft: the
per-dep 1800 is a new sub-cap, and list length multiplies it. A hung
dep also burns the full 1800 before failing (kill needs 29s; 1800 is
62× headroom), and plain `timeout 1800` sends TERM only — a process
ignoring TERM hangs until job timeout, at which point the
`always()` upload may not complete and `repo-deps.log` evidence is
lost or truncated (compounding venue risk 4's tee race). Amendments,
main's choice of numbers: cap dep count (e.g. ≤4, refuse above),
`timeout -k 30s 1800`, and state the aggregate worst case
(count×1800 + inner + installs ≤ timeout_minutes) in the dispatch
checklist. Tightening per-dep to 600 (still 20× kill) is defensible
but a cap decision, not this lane's.

### F4 (amend): failure evidence is not head-bound

If the dep step fails, Run slot never executes, so `slot.log` (the
only uploaded file carrying `head:`) does not exist; Machine report
prints the head but is not uploaded. Banked `repo-deps.log` then
binds source/olean shas to no commit except via GHA run metadata —
weaker than the standing RESULT+EXIT+head rule, and exactly the
failure case where binding matters. One line in the dep step fixes
it: `echo "head: $(git rev-parse HEAD)"` before the loop (and echo
`REPO_DEPS` itself, so the log records what was asked, not only what
built). Relatedly, `REPO_DEP $src EXIT:0` under `set -e` is
tautological — it can only print on success — which is fine as a
marker but should not be quoted as an independent exit-code check;
the step's GHA conclusion is the check.

### F5 (note): shadowing is possible by design; sha log is the mitigation

Workspace is first on `LEAN_PATH`, so a root dep named e.g.
`Mathlib.lean` or colliding with an OAI module name shadows the real
module for both dep builds and the target. This requires committing
such a file (visible in diff) or listing an existing root file whose
module the target imports — the latter is the intended kill case.
Given dispatch already implies code execution, this is acceptable;
the source sha256 in `repo-deps.log` is what makes a shadowed check
detectable after the fact, which is another reason F4's head line
matters. Do not add a blocklist; it would rot.

### F6 (note): smaller items, no amendment required

- Word-splitting `$REPO_DEPS` on IFS whitespace including newlines:
  intended; every token still passes the guard; empty input never
  reaches the step (`if:` on `!= ''`), whitespace-only input reaches
  it and builds nothing, succeeding vacuously — harmless, but a
  dispatch typo (`repo_deps=" "`) then reproduces the import failure
  in Run slot rather than refusing early. Refusing when the loop
  built zero deps is a one-line guard worth adding with F3's count.
- Duplicate deps rebuild twice; out-of-order chained deps fail at
  import, fail-closed. Both fine.
- Dep importing a tracked-olean module (t20/t22) uses the tracked
  olean, stale-or-not — pre-existing Run-slot behaviour, not widened;
  listing t20 as an earlier dep is the available refresh.
- `if: inputs.kind == 'lean' && inputs.repo_deps != ''`: correct for
  string inputs; a `gp`/`python` dispatch with `repo_deps` set
  silently ignores it — acceptable, description already says lean.
- Concurrency group excluding `repo_deps` (venue risk 6): correct as
  analysed; a smoke queues behind a same-target bridge run, queue
  time not charged to `timeout_minutes`.
- YAML: input block and step are syntactically ordinary; the
  description string is quoted. Venue risk 2 stands — syntax-check
  before commit, commit alone. This review did not run a YAML parser
  (read-only lane); that check remains owed by main.
- Smoke choice: inert_locks imports kill at :11 (verified) and is
  Mathlib-only, so `oai=false` smoke is valid venue evidence; its
  own greenness caveat stands. eq0_local_obstruction is a third
  kill importer if inert_locks triage is ambiguous.

## What was checked and held

Env-var (not interpolation) input; `set -f` glob suppression;
fail-closed ordering (dep failure ⇒ no target run, upload still
fires); `LEAN_PATH` identical between dep step and Run slot
(yml:150 vs proposed); no `-DautoImplicit=false` drift from banked
kill check; default-empty byte-for-byte behaviour for existing
dispatch shapes (new step skipped, input unused); olean not
uploaded (modulo F2's `slot-out/` hole); listed-order chaining;
alternatives analysis (commit-olean / hardcode / always-build)
not re-litigated — no new evidence against it.

## STOP criteria

- Any of F1–F4 unamended at commit time → do not dispatch step 4 on
  it; F2/F3 are integrity/cap issues, not style.
- Smoke dep-build green but import fails → venue sheet's STOP stands
  (falsifies root-olean resolution); do not widen `LEAN_PATH` ad hoc.
- Dep timeout/count needing raise past amended caps → main/Jason.

## Friction footer

- Trouble: the venue sheet's guard *looks* like the target guard
  (yml:47–59) but is weaker where it matters — target guard refuses
  `../` forms yet also admits leading-dash, and neither guard
  considers symlinks or list-length multiplication. Copying a guard's
  shape without re-deriving its threat model imported its holes.
- Rule: any new workflow input that reaches a shell loop gets, in the
  proposing sheet itself: positive-shape validation (not blacklist),
  a count/aggregate-time bound, and head+input echo into the banked
  log. Review then checks invariants, not spellings.
- Measure: workflow commit diff shows F1–F4 amendments or explicit
  main waiver per finding; smoke `repo-deps.log` carries head line.
  A dispatch on the unamended YAML = rule failed.

RESULT swarm116_workflow_repo_deps_review verdict=approve_with_amendments findings=6 amend=F1_leading_dash_option,F2_positive_shape_symlink_containment,F3_count_cap_timeout_k,F4_head_binding note=F5_shadowing_by_design,F6_minor tracked_symlinks=0 kill_importers=3 applied=0 lean_checked=0 dispatched=0 closes=0
EXIT:0
