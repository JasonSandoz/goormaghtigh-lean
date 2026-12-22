# swarm125 — Assembly venue: exact `repo_deps` patch for heavy-slot.yml (prep only)

2026-12-22. FAST prep per `drafts/swarm123_assembly_next.md` step (a),
spec from `drafts/swarm116_assembly_venue_prep.md`. **Workflow NOT
edited by this lane** (diff in this file only); no GHA/git/Lean.
H2 OPEN; venue moves no % and pays no leaf. Bridge still 8 fields,
step 4 (`closed_mod4`) still gated on Q2 green + this venue.

## Verified this slot

- `.github/workflows/heavy-slot.yml`: 183 lines, sha256
  `86bad47dbe03f732951af82d17ad724b64abf078e8861f8d8bd19325b5502cea`
  (unchanged since swarm116), `repo_deps` count = 0.
- `h2_spectral_bridge_full.lean` sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
  (swarm123 pin, unchanged); `h2_y_mod4_eq2_kill.lean` sha256
  `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3`,
  Mathlib-only imports, `h2_y_mod4_eq2_kill.olean` absent on disk.
- Diff below was generated against the current file, applied to a
  scratch copy in /tmp (`patch -p1`, clean), and the patched copy
  YAML-parses (`yaml.safe_load`: inputs end `…, oai, repo_deps`;
  steps `…, Install OAI modules, Build repo deps, Install PARI/GP, …`).
  Patched-file sha256 (scratch):
  `f87212ab377345ca4f5edf68634a1cd88f55fa82aa303684580aebe8d9b03c9f`,
  216 lines (+33, -0). Live workflow sha re-checked unchanged after.

## Exact diff (main applies; own commit, nothing stacked)

Apply with e.g. extract the fenced block to a file and
`patch -p1 < repo_deps.diff` (or `git apply`), then confirm
`sha256sum .github/workflows/heavy-slot.yml` =
`f87212ab…03c9f` above before committing. If the pre-image sha is
not `86bad47d…2cea`, STOP and regenerate — do not hand-merge.

```diff
--- a/.github/workflows/heavy-slot.yml
+++ b/.github/workflows/heavy-slot.yml
@@ -3,6 +3,7 @@
 # leaves ~1.8 GiB effective). Manual dispatch only; parallel per
 # kind+target via concurrency group. Pins: Lean v4.34.1,
 # Mathlib d13f23b7, Sage 10.10 (conda-forge), OAI d8a83e95 (oai=true only).
+# repo_deps=<files> builds repo oleans in-job (lean only, default empty).
 on:
   workflow_dispatch:
     inputs:
@@ -33,6 +34,10 @@
         description: "Build OAI 7-module closure (lean only)"
         required: false
         default: "false"
+      repo_deps:
+        description: "Space-separated repo .lean files to build to .olean before target (lean only, in listed order)"
+        required: false
+        default: ""
 concurrency:
   group: heavy-slot-${{ inputs.kind }}-${{ inputs.target }}
   cancel-in-progress: false
@@ -105,6 +110,34 @@
           done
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
+          DEPS=$(ls -d "$HOME"/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
+          export LEAN_PATH="$GITHUB_WORKSPACE${OAI_LEAN_PATH:+:$OAI_LEAN_PATH}:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"
+          echo "LEAN_PATH: $LEAN_PATH"
+          for src in $REPO_DEPS; do
+            case "$src" in
+              /*|*..*|*[!A-Za-z0-9_./-]*)
+                echo "REFUSE repo_dep path: '$src'"; exit 2 ;;
+              *.lean) ;;
+              *) echo "REFUSE repo_dep must end .lean: '$src'"; exit 2 ;;
+            esac
+            if ! test -f "$src"; then
+              echo "REFUSE repo_dep not found on this ref: '$src'"; exit 2
+            fi
+            echo "building repo dep $src"
+            sha256sum "$src"
+            /usr/bin/time -v timeout 1800 lean -j1 -s65536 -o "${src%.lean}.olean" "$src"
+            echo "REPO_DEP $src EXIT:0"
+            ls -l "${src%.lean}.olean"
+            sha256sum "${src%.lean}.olean"
+          done
       - name: Install PARI/GP
         if: inputs.kind == 'gp' || inputs.kind == 'python'
         run: |
```

## Why this shape (swarm116, unchanged)

- Opt-in, default `""` = byte-for-byte current behaviour for every
  existing dispatch; step skipped unless `kind=lean` and non-empty.
- Step sits after "Install OAI modules" (so `OAI_LEAN_PATH` is in
  `GITHUB_ENV` and deps may import OAI) and before PARI/Sage/Run slot.
- Root olean: `-o h2_y_mod4_eq2_kill.olean` lands in
  `$GITHUB_WORKSPACE`, already first on Run slot `LEAN_PATH`, so
  step-4 `import h2_y_mod4_eq2_kill` resolves with zero Run-slot change.
- Flags mirror the banked kill check (`-j1 -s65536`, plus `-o`; no
  `-DautoImplicit=false`); `LEAN_PATH` copied verbatim from Run slot.
- Fail-closed (`set -ef`): dep failure fails the step, target never
  runs against a missing/stale olean; `slot-out/repo-deps.log` ships
  via the existing `always()` upload. Input via `env:` (no new
  `${{ }}` script interpolation); absolute/`..`/bad-charset/non-`.lean`
  paths refused `exit 2`, mirroring the target guard. Listed order =
  build order (chained deps work). Source + olean sha256 logged.
- `timeout 1800`/dep mirrors OAI per-module cap (kill banked 29s,
  RSS 4,151,500 KB); it sits outside `inner_timeout_seconds`, inside
  `timeout_minutes`. Caps otherwise frozen; no cap raise here.

## Order of operations (swarm123, do not reorder silently)

1. Q2 first, as sheeted: 8-field bridge gate, `kind=lean oai=true
   target=h2_spectral_bridge_full.lean inner=3600 minutes=180`,
   `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`, dedupe first.
   Do **not** pass `-f repo_deps=…` on Q2 (input absent until this
   patch lands; no piggyback even if it lands first).
2. Land this patch alone (own commit; a YAML break would take down
   all heavy slots, so revert must be one commit). Record head.
3. Smoke proving build **and import** before step 4 relies on it:
   `kind=lean oai=false target=h2_eisenstein_inert_locks.lean
   repo_deps=h2_y_mod4_eq2_kill.lean` (imports kill :11; that file's
   own greenness unestablished — triage venue vs file on failure).
   Acceptance: `repo-deps.log` has `building repo dep
   h2_y_mod4_eq2_kill.lean`, source sha `7cd49811…e97a3`,
   `REPO_DEP h2_y_mod4_eq2_kill.lean EXIT:0`, olean size+sha; slot.log
   `EXIT:0` + head. Wrong-ref runs vacuous.
4. Only after Q2 green folds **and** venue+smoke banked: apply step 4
   (`drafts/assembly_step4_apply.py`, expect out sha `4e3ea054…17b1c4c`),
   re-dispatch bridge shape + `-f repo_deps=h2_y_mod4_eq2_kill.lean`;
   acceptance RESULT+EXIT:0, axioms ⊆ standard three, fields 8→7;
   update STATUS/plan/README/OBLIGATIONS same turn.

## STOP / do-not-write

- Pre-image sha ≠ `86bad47d…2cea`, patched sha ≠ `f87212ab…03c9f`,
  dep `EXIT≠0`/`REFUSE`/missing `REPO_DEP … EXIT:0`, or smoke import
  failure with dep green → STOP, triage; no olean-commit workaround,
  no hand-edit of bridge/kill to fit.
- Venue ≠ discharge: fields stay 8, step 4 unapplied, closes=0,
  δ/GRH unmoved, no % bump. Do not write Q2 dispatched/banked,
  6/7 discharged, or step 4 "ready" without gate+venue+smoke.
- Subdirectory deps: olean lands beside source; import resolves only
  if path mirrors module name under workspace root (root kill fine).
  Concurrency group excludes `repo_deps` (same kind+target queues
  serially — correct). Oleans not uploaded (rebuild 29s/run).

RESULT swarm125_assembly_venue workflow_sha=86bad47d_unchanged repo_deps=absent_live diff_lines=+33/-0 patched_sha=f87212ab patched_lines=216 yaml_parse=ok_scratch patch_apply=ok_scratch workflow_edited=0 dispatched=0 lean=0 git=0 fields=8 step4=gated_Q2_plus_venue closes=0 H2_open EXIT:0

## Friction footer

- Trouble: venue spec has existed exact since swarm116, yet
  swarm123 still lists it as a live blocker — the artefact owed is
  a workflow commit + banked `repo-deps.log`, and prep lanes keep
  re-deriving the same diff instead. This sheet therefore pins
  pre/post shas so main's apply is a checksum, not a re-read.
- Rule: no further venue/assembly prep lane until either the patch
  lands or Q2 dispatches; if neither has happened by next swarm,
  main records why in STATUS rather than staffing another audit.
- Expected effect: next assembly artefact is a banked slot.log or
  the workflow commit, not another sheet.
