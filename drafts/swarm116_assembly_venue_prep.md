# swarm116 — Assembly venue prep: exact heavy-slot repo-deps change for `h2_y_mod4_eq2_kill.olean` (audit)

Date: 2026-12-21. Light audit, read-only except this file: read
`drafts/swarm116_assembly_step4_prep.md`, `.github/workflows/heavy-slot.yml`
(183 lines, sha256 `86bad47d…0cea`), kill/bridge import heads, swarm112
route text; `ls`/`grep`/`git ls-files`/`sha256sum`. No edits elsewhere,
no git write, no Lean/GHA/CAS, no dispatch. H2 OPEN (~84% unconditional /
~58% LTS judgement; venue moves neither). This lane pays zero math debt;
it specifies the fix for step-4 blocker 2 only. Blocker 1 (8-field green
gate / recorded waiver) is untouched and still main's.

## Verified state (this slot)

- `h2_y_mod4_eq2_kill.lean` present (1967 lines, 102,808 B, sha256
  `7cd49811…e97a3`), imports Mathlib only (22 imports, no OAI, no repo
  module) — so its olean build needs no OAI closure. Banked GHA check
  `drafts/banked_20261221_assemblykill_50852376977.log`: target kill,
  head `6034bfd8…`, elapsed 29s, max RSS 4,151,500 KB, `EXIT:0` — under
  plain `lean -j1 -s65536` (no `-DautoImplicit=false`, no `-o`).
- `h2_y_mod4_eq2_kill.olean` **absent** on disk and untracked.
  `h2_t20_t21_finite.olean` (11,403,896 B) and `h2_t22_y4096_ext.olean`
  (312,288 B) are present **and tracked** (`git ls-files`) — resolves
  swarm112's "tracked-or-not unverifiable": the 8-field bridge's t20/t22
  imports resolve in GHA from the checkout alone; only the kill import
  (step 4) lacks a venue. No `.gitignore` exists.
- Workflow as-is: OAI step builds 7 modules with `-o` (yml:103,
  `timeout 1800` each, `set -e`, log `slot-out/oai.log`, exports
  `OAI_LEAN_PATH` via `GITHUB_ENV`); Run slot (yml:152) is plain
  `lean -j1 -s65536 <target>`, no `-o`, no repo-dep build, with
  `$GITHUB_WORKSPACE` first on `LEAN_PATH` (yml:150). Hence step-4
  bridge fails at `import h2_y_mod4_eq2_kill` in GHA as-is, and locally
  the kill's ~4.15 GB RSS exceeds the ~1.85 GiB effective host.
- Existing kill importers (smoke-test candidates, see below):
  `h2_eisenstein_inert_locks.lean:11` (345 lines),
  `h2_eisenstein_split_and_ternary.lean:10`.

## Recommended change (exact; main applies, not this lane)

Generic opt-in input, default empty = byte-for-byte current behaviour
for every existing dispatch shape. Two hunks in
`.github/workflows/heavy-slot.yml`, plus the header comment.

Hunk 1 — new input after `oai` (yml:33–36):

```yaml
      repo_deps:
        description: "Space-separated repo .lean files to build to .olean before target (lean only, in listed order)"
        required: false
        default: ""
```

Hunk 2 — new step immediately after "Install OAI modules" and before
"Install PARI/GP" (so deps may import OAI if `oai=true`, and
`OAI_LEAN_PATH` from `GITHUB_ENV` is already populated):

```yaml
      - name: Build repo deps
        if: inputs.kind == 'lean' && inputs.repo_deps != ''
        env:
          REPO_DEPS: ${{ inputs.repo_deps }}
        run: |
          set -ef
          mkdir -p slot-out
          exec > >(tee slot-out/repo-deps.log) 2>&1
          DEPS=$(ls -d "$HOME"/mathlib4/.lake/packages/*/.lake/build/lib/lean 2>/dev/null | paste -sd: -)
          export LEAN_PATH="$GITHUB_WORKSPACE${OAI_LEAN_PATH:+:$OAI_LEAN_PATH}:$HOME/mathlib4/.lake/build/lib/lean${DEPS:+:$DEPS}"
          echo "LEAN_PATH: $LEAN_PATH"
          for src in $REPO_DEPS; do
            case "$src" in
              /*|*..*|*[!A-Za-z0-9_./-]*)
                echo "REFUSE repo_dep path: '$src'"; exit 2 ;;
              *.lean) ;;
              *) echo "REFUSE repo_dep must end .lean: '$src'"; exit 2 ;;
            esac
            if ! test -f "$src"; then
              echo "REFUSE repo_dep not found on this ref: '$src'"; exit 2
            fi
            echo "building repo dep $src"
            sha256sum "$src"
            /usr/bin/time -v timeout 1800 lean -j1 -s65536 -o "${src%.lean}.olean" "$src"
            echo "REPO_DEP $src EXIT:0"
            ls -l "${src%.lean}.olean"
            sha256sum "${src%.lean}.olean"
          done
```

Header comment: append `repo_deps=<files> builds repo oleans in-job`
to the pins line. Nothing else changes: concurrency group, caps
(`inner_timeout_seconds`/`timeout_minutes` untouched), Run slot,
upload (`slot-out/` now also carries `repo-deps.log` via `always()`).

Why this shape, point by point:

- **Root olean resolves the import.** Kill source is at repo root, so
  `-o h2_y_mod4_eq2_kill.olean` lands in `$GITHUB_WORKSPACE`, already
  first on the Run slot's `LEAN_PATH` (yml:150) — `import
  h2_y_mod4_eq2_kill` resolves with zero Run-slot change. No `-R`
  needed (OAI's `-R .` is for its `OAI/…` module tree).
- **Flags mirror the banked kill check exactly** (`-j1 -s65536`, plus
  `-o`): deliberately no `-DautoImplicit=false` (OAI-only flag; adding
  it would elaborate the kill differently from its banked `EXIT:0`).
- **`LEAN_PATH` construction copied verbatim** from Run slot (yml:149–150),
  so dep build and target see identical search paths; kill needs only
  the Mathlib part, OAI part is inert when present.
- **Fail-closed.** `set -e`: any dep failure fails the step, Run slot
  never executes, no target check against a missing/stale olean;
  `Upload log` (`always()`) still ships `repo-deps.log`. Contrast
  current failure mode (import error inside target log, ambiguous with
  proof failure).
- **Input via `env:`, not `${{ }}` interpolation into the script**
  (the existing target/args interpolation is pre-existing; don't widen
  it). Word-splitting of `$REPO_DEPS` is intended; `set -f` disables
  globbing; charset/`..`/absolute/non-`.lean` paths refused with
  `exit 2`, mirroring the target guard (yml:47–59).
- **Listed order = build order**, so chained repo deps work if a later
  dep imports an earlier one's fresh olean (workspace already on path).

Dispatch for step 4 then adds one flag to the step4-prep command:
`-f repo_deps=h2_y_mod4_eq2_kill.lean` (with `kind=lean oai=true
target=h2_spectral_bridge_full.lean inner 3600 / minutes 180`, R1.H2
ref, after blockers clear per that sheet).

## Alternatives considered

- **Commit the kill olean** (t20/t22 precedent, now verified tracked):
  rejected, per swarm112/116. Needs a GHA build + artifact download +
  binary commit of unknown size; olean silently stales against source
  edits (no sha binding in the import path); every kill-source change
  re-opens the venue. Repo-deps rebuilds from the pinned ref's source
  each run (29s) and logs both shas — self-verifying.
- **Hardcode kill build when target is the bridge**: rejected; brittle,
  invisible at dispatch, and the next repo import re-opens this audit.
  Generic input also serves the existing kill importers above.
- **Always build kill when `oai=true`**: rejected; taxes/breaks
  unrelated OAI slots, couples venue to an orthogonal flag.
- **Local build under mem gate B+D**: priced out by 4.15 GB RSS vs
  ~1.85 GiB effective host (swarm112); unchanged.

## Risks / main decisions

1. **`timeout 1800` per dep is a new sub-cap** (mirrors OAI per-module
   1800, yml:103; kill needs 29s). It is *outside* `inner_timeout_seconds`
   (which wraps only the target), so worst case dep 1800 + target 3600
   + installs/OAI must fit `timeout_minutes=180` — comfortably true for
   one kill dep, but main owns approving 1800/dep; caps otherwise frozen.
   If main prefers, tie dep timeout to `inner_timeout_seconds` instead —
   but then a 3600 inner silently doubles the job's Lean budget.
2. **Workflow edits are untested until dispatched.** YAML syntax check
   locally before commit (e.g. `python3 -c 'import yaml,sys;
   yaml.safe_load(open(".github/workflows/heavy-slot.yml"))'` — main's
   call, not run here); first real exercise is a dispatch (smoke below).
   A YAML break takes down *all* heavy slots, not just bridge — commit
   it alone, not stacked with the step-4 apply, so revert is one commit.
3. **Omission risk**: dispatching step 4 without `-f repo_deps=…`
   reproduces today's import failure. Mitigation is procedural: the
   flag belongs in the step-4 dispatch checklist (step4-prep sheet's
   command sequence needs the flag added by main when venue lands).
4. **`tee` process-substitution tail race** (same pattern as OAI step):
   on dep failure the last log lines may truncate; the `REPO_DEP …
   EXIT:0` line is emitted only after success, so absence of that line
   + step failure is still unambiguous evidence. Do not "fix" by
   restructuring the OAI step in the same commit.
5. **Subdirectory deps**: olean lands beside source; import resolves
   only if the path mirrors the module name under workspace root. True
   for root-level kill; a future `drafts/foo.lean` dep would need its
   import spelled accordingly. Documented constraint, not a blocker.
6. **Concurrency group excludes `repo_deps`**: same kind+target with
   different deps queues serially (`cancel-in-progress: false`) —
   correct, just note a venue smoke run queues behind a bridge run.
7. **Olean not uploaded**: each run rebuilds (29s, negligible); do not
   add oleans to `slot-out/` (t20 olean is 11 MB; artifact bloat, and
   a downloaded olean invites the commit-it path rejected above).
8. **Source drift**: repo-deps builds whatever kill source is on the
   dispatched ref; `sha256sum` of source + olean in `repo-deps.log`
   plus slot.log head bind the evidence. If kill source changed since
   banked head `6034bfd8…`, the dep build is a fresh check of the new
   source — quote it as such, not as the banked result.

## Evidence owed (conjunctive, when main lands it)

- Workflow commit alone (no step-4 apply stacked), head recorded;
  diff = input + step + header line only.
- Smoke dispatch proving build **and import** before step 4 relies on
  it, cheapest first: `kind=lean oai=false
  target=h2_eisenstein_inert_locks.lean
  repo_deps=h2_y_mod4_eq2_kill.lean` (imports kill at :11; caveat: that
  file's own greenness is not established by this audit — a failure
  there needs triage between venue and file). Alternatively/additionally
  carry `repo_deps=h2_y_mod4_eq2_kill.lean` on the owed 8-field bridge
  gate dispatch (`oai=true`): proves the build step in situ alongside
  OAI, but the 8-field bridge does not import kill, so import
  resolution is then first proven by the step-4 run itself.
- Banked `repo-deps.log`: `building repo dep h2_y_mod4_eq2_kill.lean`,
  source sha256, `REPO_DEP h2_y_mod4_eq2_kill.lean EXIT:0`, olean
  size + sha256, elapsed/RSS from `/usr/bin/time -v`; plus slot.log
  target `EXIT:0` and head, per standing RESULT+EXIT rule. Wrong-ref
  runs vacuous — dispatch `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
- Regression: one dispatch *without* `repo_deps` still behaves as
  today (any already-queued slot counts; do not burn a slot solely
  for this if the smoke + step-4 runs bracket it).
- Ceiling quoted whole: venue ≠ discharge. Step 4 still needs blocker
  1 cleared/waived, apply at out-sha `4e3ea054…17b1c4c`, bridge
  `EXIT:0`, axioms scratch ⊆ standard three. closes=0, δ/GRH unmoved,
  no % bump from the venue alone.

## STOP criteria

- Dep build `EXIT≠0`, `REFUSE`, or missing `REPO_DEP … EXIT:0` line →
  STOP: venue not established; do not apply step 4, do not hand-edit
  bridge/kill to fit, do not commit an olean as a workaround without
  main reversing the swarm112 route decision.
- Smoke import failure with dep build green → STOP and triage
  `LEAN_PATH`/module-name mismatch before any bridge dispatch; that
  outcome would falsify the root-olean resolution claim above.
- Any need to raise dep timeout past 1800, `timeout_minutes` past 180,
  or inner past 3600 → main/Jason cap decision, not this lane.
- No local Lean (RSS), no R3 move, no LTS copy edit in this lane.

## Friction footer

- Trouble: blocker 2 survived three sheets (swarm110/112/116) as prose
  ("workflow repo-deps step") without the exact YAML, and swarm112
  could not even verify t20/t22 tracked status in its slot — so the
  venue looked bigger than it is: exactly one module lacks an olean,
  and the fix is one opt-in input + one step, no Run-slot change.
- Rule: a venue/blocker named in two consecutive sheets must get its
  exact diff (or exact command) written in the next sheet that touches
  it, with tracked/untracked status verified by `git ls-files`, not
  carried as "unverifiable".
- Measure: next assembly artefact is the workflow commit + banked
  `repo-deps.log` smoke (or the 8-field gate log carrying it); another
  venue/prep sheet without one = lane unstaffed, spend the slot on
  curve/δ/Coleman debts.

RESULT swarm116_assembly_venue_prep repo_deps_input=proposed run_slot_change=0 kill_olean=absent kill_src_sha256=7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3 kill_banked_exit=0 kill_elapsed_s=29 kill_rss_kb=4151500 t20_t22_oleans=tracked workflow_sha256=86bad47dbe03f732951af82d17ad724b64abf078e8861f8d8bd19325b5502cea applied=0 lean_checked=0 dispatched=0 closes=0
EXIT:0
