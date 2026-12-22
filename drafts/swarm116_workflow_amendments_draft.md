# swarm116 — Amended `repo_deps` workflow diff, F1–F4 applied (draft for main)

Date: 2026-12-21. Light audit, read-only except this file: read
`drafts/swarm116_workflow_repo_deps_review.md` (F1–F6),
`drafts/swarm116_assembly_venue_prep.md`, and
`.github/workflows/heavy-slot.yml` in full (183 lines, sha256
`86bad47dbe03f732951af82d17ad724b64abf078e8861f8d8bd19325b5502cea`,
unchanged from venue sheet). No edits elsewhere, no git write, no
Lean/GHA/CAS, no dispatch. H2 OPEN (~84% unconditional / ~58% LTS
judgement; this lane moves neither, closes=0). This note is the exact
diff main can apply; it does not apply it.

## F1–F4 → where each lands in the diff

- **F1 (leading-dash = Lean option):** subsumed by F2's positive
  regex — first character must be `[A-Za-z_]`, so `-Dfoo.lean` and
  `.foo.lean` refuse before any argv use. Belt-and-braces
  `sha256sum --` / `ls -l --`. No `lean --` (unverified on 4.34;
  guard makes `$src` and the `-o` path incapable of leading `-`).
- **F2 (non-module paths / symlink escape):** positive module-path
  regex `^[A-Za-z_][A-Za-z0-9_]*(/[A-Za-z_][A-Za-z0-9_]*)*\.lean$`
  (refuses `./x`, `a//b`, `a/./b`, `.github/…`, hyphenated
  `bgk1-jay.lean`, `..`, absolute), explicit `slot-out/*` refusal,
  `[ -L "$src" ]` / `[ -L "${src%.lean}.olean" ]` refusal, and
  `realpath -m` containment under `$GITHUB_WORKSPACE/` (catches a
  symlinked intermediate directory). All validation runs in a first
  pass, before anything builds — an invalid 3rd dep no longer leaves
  deps 1–2 built.
- **F3 (count × 1800s cap bypass):** hard cap **≤4 deps**, refused
  in the validation pass before any build; `timeout -k 30s 1800`
  (TERM-ignoring dep gets KILL 30s later instead of hanging to job
  timeout and losing the log); aggregate worst case echoed into
  `repo-deps.log` and stated in the dispatch checklist below.
  Per-dep stays 1800 (tightening to 600 is a cap decision for
  main/Jason, not taken here). F6's one-liner is folded in:
  whitespace-only `repo_deps` (count 0 after splitting) refuses
  instead of succeeding vacuously — delete those 3 lines if main
  wants F1–F4 only, nothing else depends on them.
- **F4 (failure evidence not head-bound):** `head: $(git rev-parse
  HEAD)` and `repo_deps: $REPO_DEPS` are the first two lines written
  to `repo-deps.log`, before validation, so even a REFUSE log binds
  to a commit and records what was asked. `REPO_DEP … EXIT:0` kept
  as a success marker with an in-script comment that under `set -e`
  it is tautological — the step's GHA conclusion is the exit check,
  do not quote the marker as independent.

Unchanged from venue sheet: opt-in input, default `""` = current
behaviour byte-for-byte, `env:` not script interpolation, `set -ef`,
fail-closed before Run slot, workspace-first `LEAN_PATH` copied from
Run slot, `-j1 -s65536` mirroring banked kill check (no
`-DautoImplicit=false`), source+olean sha256, listed-order chaining,
concurrency group, Run slot, upload. F5 (shadowing by design) needs
no code; the head+sha log is its mitigation, now head-bound per F4.

## Exact diff (main applies; commit alone)

```diff
--- a/.github/workflows/heavy-slot.yml
+++ b/.github/workflows/heavy-slot.yml
@@ -4,3 +4,4 @@
 # kind+target via concurrency group. Pins: Lean v4.34.1,
 # Mathlib d13f23b7, Sage 10.10 (conda-forge), OAI d8a83e95 (oai=true only).
+# repo_deps=<files> builds repo oleans in-job (lean only, max 4 module paths).
 on:
@@ -32,5 +33,9 @@
       oai:
         description: "Build OAI 7-module closure (lean only)"
         required: false
         default: "false"
+      repo_deps:
+        description: "Space-separated repo module .lean files to build to .olean before target (lean only, max 4, in listed order)"
+        required: false
+        default: ""
 concurrency:
@@ -106,3 +111,54 @@
           echo "OAI_LEAN_PATH=$HOME/oai-lean/lean" >> "$GITHUB_ENV"
           echo "oai_rev: d8a83e95f2784780115951f4e26343f0de305676"
+      - name: Build repo deps
+        if: inputs.kind == 'lean' && inputs.repo_deps != ''
+        env:
+          REPO_DEPS: ${{ inputs.repo_deps }}
+        run: |
+          set -ef
+          mkdir -p slot-out
+          exec > >(tee slot-out/repo-deps.log) 2>&1
+          echo "head: $(git rev-parse HEAD)"
+          echo "repo_deps: $REPO_DEPS"
+          count=0
+          for src in $REPO_DEPS; do
+            count=$((count+1))
+            if [ "$count" -gt 4 ]; then
+              echo "REFUSE repo_deps count > 4 (aggregate cap 4x1800s)"; exit 2
+            fi
+            case "$src" in
+              slot-out/*)
+                echo "REFUSE repo_dep under slot-out/: '$src'"; exit 2 ;;
+            esac
+            if ! printf '%s\n' "$src" | grep -Eq '^[A-Za-z_][A-Za-z0-9_]*(/[A-Za-z_][A-Za-z0-9_]*)*\.lean$'; then
+              echo "REFUSE repo_dep must be a module path (components [A-Za-z_][A-Za-z0-9_]*, ending .lean): '$src'"; exit 2
+            fi
+            if [ -L "$src" ] || [ -L "${src%.lean}.olean" ]; then
+              echo "REFUSE repo_dep or its .olean is a symlink: '$src'"; exit 2
+            fi
+            real=$(realpath -m -- "$src")
+            case "$real" in
+              "$GITHUB_WORKSPACE"/*) ;;
+              *) echo "REFUSE repo_dep escapes workspace: '$src' -> '$real'"; exit 2 ;;
+            esac
+            if ! test -f "$src"; then
+              echo "REFUSE repo_dep not found on this ref: '$src'"; exit 2
+            fi
+          done
+          if [ "$count" -eq 0 ]; then
+            echo "REFUSE repo_deps set but empty after splitting"; exit 2
+          fi
+          echo "repo_deps_count: $count (worst case ${count}x1800s dep Lean; dispatch timeout_minutes must also cover inner timeout + installs/OAI)"
+          DEPS=$(ls -d "$HOME"/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
+          export LEAN_PATH="$GITHUB_WORKSPACE${OAI_LEAN_PATH:+:$OAI_LEAN_PATH}:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"
+          echo "LEAN_PATH: $LEAN_PATH"
+          for src in $REPO_DEPS; do
+            echo "building repo dep $src"
+            sha256sum -- "$src"
+            /usr/bin/time -v timeout -k 30s 1800 lean -j1 -s65536 -o "${src%.lean}.olean" "$src"
+            # Marker only: under set -e this prints solely on success; the step conclusion is the exit check.
+            echo "REPO_DEP $src EXIT:0"
+            ls -l -- "${src%.lean}.olean"
+            sha256sum -- "${src%.lean}.olean"
+          done
       - name: Install PARI/GP
```

Notes on spelling choices main may second-guess:

- `grep -Eq` on `printf '%s\n'`: `src` cannot contain a newline
  (it came from IFS splitting), so line-anchored `^…$` is exact.
- `realpath -m --`: GNU coreutils on `ubuntu-latest`; `-m` so a
  not-yet-existing path still canonicalises (existence is the
  separate `test -f` after it, so a missing file inside the
  workspace reports "not found", not "escapes").
- Symlink check precedes `test -f`, so a dangling symlink reports
  as symlink, not missing. A symlinked *directory* component is
  caught by containment, not by `-L` on the file.
- Count refusal fires on the 5th token even if it is also malformed;
  either refusal is correct, count is the cap statement.
- Duplicate deps still rebuild twice (F6: fine); chained deps still
  need listed order (F6: fail-closed at import otherwise).

## Apply + dispatch checklist (main)

1. Apply diff alone (no step-4 apply stacked), YAML syntax-check
   before commit:
   `python3 -c 'import yaml; yaml.safe_load(open(".github/workflows/heavy-slot.yml"))'`
   This lane verified in memory only (no writes): diff context
   matches the current file at all 3 hunks, patched YAML parses
   (183→239 lines, `repo_deps` input present, "Build repo deps"
   step between "Install OAI modules" and "Install PARI/GP"),
   embedded script passes `bash -n`, and the module regex accepts
   `h2_y_mod4_eq2_kill.lean` / `A/B_c1.lean` while refusing
   `-Dfoo.lean`, `./x.lean`, `a//b.lean`, `.github/x.lean`,
   `bgk1-jay.lean`, `slot-out/x.lean`, `../x.lean`, `9x.lean`.
   Main still re-runs the syntax check on the applied file.
   A YAML break takes down all heavy slots; revert must be one commit.
2. Aggregate cap arithmetic at dispatch (F3):
   `count×1800s + inner_timeout_seconds + installs/OAI ≤ timeout_minutes×60`.
   Step 4 shape: 1×1800 + 3600 = 5400s = 90min + installs/OAI,
   inside `timeout_minutes=180`. Worst legal shape: 4×1800 + inner
   — a 4-dep dispatch with inner 3600 needs ≥180min before installs,
   so it does not fit 180; price it before dispatching, do not
   discover it via job timeout. `timeout_minutes` itself remains
   dispatcher-set (`fromJSON`, unvalidated) — unchanged, per review.
3. Smoke before step 4 relies on it (venue sheet, unchanged):
   `kind=lean oai=false target=h2_eisenstein_inert_locks.lean
   repo_deps=h2_y_mod4_eq2_kill.lean`, `--ref
   Goormaghtigh.goormaghtigh_conjecture.R1.H2`. Banked
   `repo-deps.log` must now show, in order: `head: …`,
   `repo_deps: h2_y_mod4_eq2_kill.lean`, `repo_deps_count: 1 …`,
   source sha256, `REPO_DEP h2_y_mod4_eq2_kill.lean EXIT:0`, olean
   size + sha256; plus slot.log `EXIT:0` + same head.
4. Step 4 dispatch adds `-f repo_deps=h2_y_mod4_eq2_kill.lean`
   (`kind=lean oai=true target=h2_spectral_bridge_full.lean`,
   inner 3600 / minutes 180), after blocker 1 clears — untouched
   by this lane.

## STOP criteria

- Diff applied with any of F1–F4 edited out without explicit main
  waiver per finding → do not dispatch step 4 on it (review STOP).
- Smoke dep-build green but import fails → venue sheet STOP stands
  (falsifies root-olean resolution); do not widen `LEAN_PATH` ad hoc.
- Any REFUSE on the kill dep (`h2_y_mod4_eq2_kill.lean` passes the
  regex: components `h2_y_mod4_eq2_kill`) → the applied YAML differs
  from this diff; diff them before re-dispatching.
- Dep count >4, per-dep >1800, or `timeout_minutes` >180 needed →
  main/Jason cap decision, not a workflow edit in passing.

## Friction footer

- Trouble: review F1–F4 were prose amendments ("cap dep count, e.g.
  ≤4", "exact shell spelling is main's"), so the next lane would
  have re-derived spellings and could silently drop one — the same
  failure the venue sheet's friction footer named for blocker 2.
- Rule: an approve-with-amendments review is not discharged until a
  follow-up sheet carries the exact amended diff with each finding
  mapped to its lines; main then applies or waives, never re-derives.
- Measure: workflow commit diff matches the block above (or waiver
  per deviation); smoke `repo-deps.log` carries head + repo_deps +
  count lines. A dispatch on venue-sheet YAML without F1–F4 = rule
  failed.

RESULT swarm116_workflow_amendments_draft diff=exact_3hunks F1=positive_regex_first_char+sha_ls_dashdash F2=module_regex+slot_out_refuse+symlink_refuse+realpath_containment+validate_before_build F3=count_cap_4+timeout_k_30s_1800+aggregate_checklist F4=head+repo_deps_first_log_lines F6_zero_count_refuse=folded_in_deletable per_dep_1800=kept_cap_decision_main workflow_sha256=86bad47dbe03f732951af82d17ad724b64abf078e8861f8d8bd19325b5502cea applied=0 yaml_checked=inmemory_patched_ok bash_n=0 regex_spotchecks=13 lean_checked=0 dispatched=0 closes=0
EXIT:0
