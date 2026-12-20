# h2_check.sh extension — exact apply steps (main agent, serialized)

Date: 2026-12-19. FOCUS H2: this is the prerequisite for checking
any local-importing file non-concatenated (Track B /
`closed_small_assembly` wiring); current `h2_check.sh` builds no
local dep oleans. Source of truth for the new script text:
`drafts/h2_check_extension_patch.md` (285 lines, pre-tested
lint-only in /tmp by its author; full Lean path untested).
Companion: `drafts/hensel_split_fix_patch.md` §4.1 (apply this
extension FIRST, then hensel rename, then its check order).
No Lean/git/heavy CAS run by this agent; nothing applied.
Jason rule: leave uncommitted until both walls finish — this
change is working-tree only, no commit/push.

## 0. Verified pre-state (2026-12-19, this agent, light checks)

- `h2_check.sh` = 43 lines, contract
  `./h2_check.sh <file.lean> [logfile]`, pins Lean v4.34.1 /
  Mathlib `d13f23b7` / OAI 7-module. Extension preserves the
  contract and pins; adds import-closure lint (exit 3 before
  Lean on missing module), serialized topo local-olean build
  into `.h2build/` with sha256 manifest, minImports linter
  options (opt-out `H2_MINIMPORTS=0`), RESULT last line.
- bash 5.2.21 on this machine — empty-array `"${LINT_OPTS[@]}"`
  under `set -u` is safe (needs ≥4.4; patch's flagged risk is
  closed here, re-verify only if machine changes).
- No `.gitignore`, no `.h2build/`, no `hensel_split.lean`
  (still `hensel_split_full.lean`) — extension not yet applied,
  hensel rename not yet applied. `bgk4_jay.lean`,
  `h2_c7_certs.lean`, `h2_trackB_closed.lean` present for the
  test sequence below.
- Pre-flight per agents.md before any Lean step: quiesce swarm,
  check memory (`free -h`), one heavy CAS at a time
  (bnfcertify C13 owns CAS; Lean lane is serialized main-agent
  only — do not parallelize steps 3–6 with anything).

## 1. Apply (mechanical extraction, no hand transcription)

Do NOT copy-paste the ~200-line script from the patch doc by
hand — extract it programmatically so the applied file is
byte-identical to the reviewed text, then diff-verify.

```bash
cd ~/workspace/goormaghtigh-lean
cp h2_check.sh drafts/h2_check_pre_extension_backup.sh
python3 - <<'PY'
import pathlib, re
doc = pathlib.Path('drafts/h2_check_extension_patch.md').read_text()
m = re.search(r'## Exact patch: replace whole `h2_check\.sh` with\s*```bash\n(.*?)```', doc, re.S)
assert m, 'patch block not found — doc changed, stop and re-read'
script = m.group(1)
assert script.startswith('#!/usr/bin/env bash')
assert 'H2_LINT_ONLY' in script and 'RESULT file=' in script
pathlib.Path('h2_check.sh.new').write_text(script)
print('extracted lines:', script.count('\n'))
PY
bash -n h2_check.sh.new && echo SYNTAX_OK
diff drafts/h2_check_pre_extension_backup.sh h2_check.sh.new | head -50
mv h2_check.sh.new h2_check.sh
chmod +x h2_check.sh
printf '.h2build/\n' > .gitignore
```

Notes:

- If the assert fires, the patch doc drifted since this apply
  doc was written — stop, re-read the patch doc, do not
  improvise extraction.
- `.gitignore` does not exist today, so create (not append).
  If it exists by apply time, append `.h2build/` only if absent:
  `grep -qx '.h2build/' .gitignore || echo '.h2build/' >> .gitignore`.
- The diff is expected to be large (whole-file replacement);
  eyeball only that pins/usage header survived and no
  `-DautoImplicit=false` was added to local builds (repo files
  historically checked without it; OAI build keeps it).
- `shellcheck h2_check.sh` if installed; warnings about
  unquoted `$TOPO` / `set -- $TOPO` are intended (see patch
  Known limits) — record, don't "fix" in this change.

## 2. Lint-only tests (no Lean; seconds each; stop on any mismatch)

```bash
cd ~/workspace/goormaghtigh-lean
H2_LINT_ONLY=1 ./h2_check.sh bgk4_jay.lean drafts/check_20261219_lint_bgk4.log; echo EXIT:$?
H2_LINT_ONLY=1 ./h2_check.sh h2_trackB_closed.lean drafts/check_20261219_lint_trackB_pre_hensel.log; echo EXIT:$?
H2_LINT_ONLY=1 ./h2_check.sh h2_c7_certs.lean drafts/check_20261219_lint_c7.log; echo EXIT:$?
```

Expected, exactly:

1. bgk4: `MISSING MODULE bgk3` (+ SKELETON warning for bgk2),
   `RESULT ... exit=3 lint=fail`, shell EXIT:3, no Lean started.
2. Track B pre-hensel-rename: `MISSING MODULE hensel_split`,
   exit=3 lint=fail. (This is the disease the extension exists
   to surface; it must fail HERE, fast, not inside Lean.)
3. C7 certs: `lint: ok`, `local topo: h2_c7_certs` (itself
   only), `RESULT ... exit=0 lint=only
   unused_import_warnings=0`, EXIT:0.

Any deviation = extraction or lint bug; rollback (§5) and log
verbatim in STATUS, do not proceed to Lean steps.

## 3. First full check, small known-good (serialized Lean)

```bash
./h2_check.sh h2_c7_certs.lean drafts/check_20261219_h2_c7_certs_ext.log; echo EXIT:$?
tail -2 drafts/check_20261219_h2_c7_certs_ext.log
```

Expected: `building local h2_c7_certs`, EXIT:0, RESULT last
line with `lint=ok local_modules=1 rebuilt=1 cached=0`.
h2_c7_certs previously checked EXIT:0 under the old script, so
a failure here isolates the extension (linter options /
LEAN_PATH order / `-R` flag), not the file. If it fails only
with linter options, rerun once with `H2_MINIMPORTS=0` to
confirm attribution, record in STATUS, and keep default-on
unless the linter itself is broken on the pin.

## 4. Cache + staleness behaviour (serialized, same sitting)

```bash
./h2_check.sh h2_c7_certs.lean drafts/check_20261219_h2_c7_certs_ext_rerun.log; echo EXIT:$?
```

Expected: `cached h2_c7_certs`, RESULT `rebuilt=0 cached=1`,
elapsed ≈ lint only. Then (only after hensel patch lands, §6)
the downstream-rebuild property is exercised for real by the
Track B sequence: touching/rebuilding a dep must rebuild all
downstream modules in topo order, upstream stays cached —
verify from the `building local`/`cached` lines in that log
rather than a synthetic touch test on a real source file.
Do not `touch` a repo `.lean` just to test: manifest is
sha256-of-content, so touch alone correctly does NOT rebuild;
a content edit for test purposes pollutes the uncommitted tree.

Optional, only if a scratch file is handy: unused-import
surfacing (patch test 6) and broken-file RESULT (patch test 7).
Neither blocks §6; record outcome either way.
`unused_import_warnings=0` means none surfaced, NOT proof none
exist (minImports linter fires only if transitively imported) —
never cite it as minimization evidence; minimization stays
serialized-recheck per agents.md.

## 5. Rollback (exact inverse, any point)

```bash
cd ~/workspace/goormaghtigh-lean
cp drafts/h2_check_pre_extension_backup.sh h2_check.sh
chmod +x h2_check.sh
rm -rf .h2build
# .gitignore: remove the .h2build/ line; delete file if now empty
```

Rollback loses only cached oleans (rebuildable) and lint/RESULT
logging; no source file is touched by the extension. After a
Lean/Mathlib pin change, `rm -rf .h2build` is mandatory even
without rollback (manifest hashes source only; header logs both
pins so staleness is diagnosable).

## 6. Then: hensel rename + Track B sequence

Immediately after §2–§4 pass, apply
`drafts/hensel_split_fix_patch.md` §1 (plain `mv`, uncomment
`import quad_ideal_bridge` :12, 3 qadic import edits, text
refs) and run its §4.1 check order verbatim: lint negatives →
quad → hensel → small_bases → qadic_jay → free_kills → engine →
ruleB → helpers → `h2_trackB_closed` → composite_helpers →
composite_certs, each EXIT:0 required, stop on first failure.
Post-rename lint of `h2_trackB_closed` must show the 9-module
topo list from hensel patch §2 with no SKELETON/open warnings.
Do not skip to `h2_trackB_closed` — extension builds the same
chain in one log with worse failure attribution.

## 7. Doc updates, same turn as §3 first EXIT:0

- STATUS.md: record extension applied, lint test outcomes,
  C7 rebuilt/cached RESULT lines, log paths; remove/qualify
  any "h2_check cannot build local deps" statement. Do NOT
  record as H2 mathematical progress — assembly prerequisite
  only (hensel patch §3 wording).
- OBLIGATIONS.md: only rows whose evidence changes (check
  harness / hensel rows 69/70 per hensel patch §4.1 step 7).
- agents.md trouble log: if any step deviates from Expected,
  log friction + smallest fixing rule same turn (self-improving
  loop), and apply it in the next swarm briefs.
- plan.md/README.md: only if they contradict the new harness.
- Nothing committed/pushed/submitted (Jason leave-uncommitted
  until both walls finished). `.h2build/` stays gitignored;
  backup script in drafts/ is uncommitted like everything else.

## 8. Acceptance criteria

- §2 three lint outcomes exact, incl. exit codes 3/3/0 and
  RESULT as last log line each time (`tail -1` parses).
- §3 C7 full check EXIT:0, `rebuilt=1`; §4 rerun EXIT:0,
  `cached=1`, lint-speed elapsed.
- Applied `h2_check.sh` byte-identical to patch-doc block
  (extraction assert + diff eyeball in §1); `.gitignore`
  contains `.h2build/`; old script preserved in drafts/.
- STATUS updated same turn; tree still uncommitted.
- Unblocks §6 hensel/Track B sequence — that sequence, not
  this doc, is the assembly milestone.

## Friction footer

- Slowed: patch doc already contained exact script + test plan;
  the apply risk was transcription drift of a ~200-line bash
  block, hence mechanical extraction with asserts (§1) instead
  of restating the script here — a second copy in this doc
  would be a third divergent source.
- Guessed: nothing about Lean behaviour (no Lean run, per swarm
  rule); C7 elapsed under extension unknown until §3. Bash
  empty-array risk from patch doc verified closed (5.2.21).
- Rule candidate: any whole-file replacement patch ships with
  a mechanical extraction command + content asserts, never
  hand-copy instructions; apply docs name the single source of
  truth file and refuse to duplicate its payload.
