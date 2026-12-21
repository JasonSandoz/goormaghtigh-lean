# swarm81 3/10 — VOID fold: GHA lean run 50847253259 (failed slot, stuck Complete job)

Date: 2026-12-21 (~16:52Z re-check). Scope ONLY this file. NO Lean/git/
heavy CAS/dispatch by author; light `gh` read-only used. Nothing
committed/pushed/submitted; workflow fix below is a SPEC, NOT applied.
Sources: `drafts/swarm80_gha_new_runs.md` (16:46Z identification),
`drafts/swarm78_fold_prep.md`, `drafts/swarm79_queue.md` §0, fresh
`gh run view` / artifacts API / workflow-contents API at 16:52Z.

## Verdict: VOID — bank nothing, retry nothing same-shape

Run 50847253259 is a **VOID failed lean slot**: Run slot failed, Upload
log skipped, 0 artifacts, job stuck in "Complete job", target unknown.
It pays no theorem, no EXIT/RESULT, no verifier, no % movement, and no
label change anywhere. It is **not** the t9 paircheck swarm78/79 §0
assumed (that landed separately as gp run 50848701579 at head
`832c958…`, per swarm80) — §0's identity rule ("mismatch = STOP, fold
nothing") is discharged by this VOID fold, not by quoting any number
from this run. Whatever its target was, a ~277s lean failure with zero
diagnostic bytes is inconclusive: never a same-shape retry, never
evidence the target is false/slow/OOM — all three remain open until a
logged run exists.

## Identity (GHA-reported, re-verified 16:52Z)

- URL https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50847253259
  workflow `heavy-slot`, `workflow_dispatch`, attempt 1, branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, created
  2026-12-21T16:33:12Z, headSha
  `68807b049cbd2edd718bb126345652321ff83d59`.
- Status at 16:52Z: still `in_progress`, conclusion null, **0
  artifacts** (artifacts API `total_count=0`, unchanged from 16:46Z).
- Steps (job 156934634921): checkout ✓ 16:33:24Z; Machine report ✓;
  Install Lean + Mathlib cache ✓ 16:33:24→16:35:16Z; Install PARI/GP
  **skipped** ⇒ kind=lean; Run slot 16:35:16→16:39:53Z (**~277s,
  conclusion failure**); Upload log **skipped** 16:39:53Z; Post
  checkout skipped; **Complete job in_progress since 16:39:54Z** —
  ~13 min stuck at re-check, ~19 min since dispatch.
- Target/args/env/timeout_minutes: still NOT recoverable from `gh`
  (inputs not exposed; no log/artifact while in_progress). Do not
  guess (φ t10 re-dispatch vs assembly/pronic/W1 lean checks all
  remain candidates by queue shape only — swarm80). Dispatcher
  one-line record (kind/target/headSha/cap) is still owed; without it
  this run cannot even be assigned to a queue slot.
- Slot-free is therefore still FALSE under one-heavy-at-a-time: no
  successor heavy slot (local or GHA) until this job reaches a
  terminal state and main folds it, or main/Jason explicitly records
  a cancellation/abandonment decision. Cancelling is main/Jason's
  call, not this sheet's — note it may forfeit whatever partial job
  log exists, and 0 artifacts means there is currently nothing else
  to lose; waiting is bounded only by the unknown `timeout_minutes`
  input (default 120).

## Correction to swarm80: upload-always was ALREADY present

swarm80 inferred "the pushed workflow at `68807b0` lacks
`if: always()` on upload". **That inference is wrong.** Workflow
contents API at headSha `68807b0…` (and at `832c958…`, and local
`.github/workflows/heavy-slot.yml`) all show, verbatim in substance:

```yaml
      - name: Upload log
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: heavy-slot-log
          path: slot-out/
```

Yet the step was **skipped** and Post-checkout skipped with it, and
Complete job hangs. `if: always()` runs after an ordinary step
failure; a skip despite `always()` + teardown hang points at
runner/job-teardown failure (runner agent lost/killed, e.g. host
memory pressure from the lean process, or a cancellation/teardown
path), not at a missing condition. So "add `if: always()`" would be
a no-op fix. The real defects the spec below must close:

1. **Failure is signalled by the Run-slot step itself**
   (`exit "$ec"`), so the only copy of `slot.log` sits on a runner
   whose teardown is exactly what failed.
2. **Lean output is not streamed**: `lean … >>"$LOG" 2>&1` with only
   a final `tail -50` — if the runner dies, the Actions job log has
   the header/`LEAN_PATH` lines and nothing of lean's own output
   (same zero-diagnostic-bytes mode as φ run 50845845193).
3. **Artifact name is constant** (`heavy-slot-log`): concurrent runs
   (three were live at 16:40Z) upload indistinguishable artifacts;
   run-id must be in the name for the acceptance bundle.
4. Adjacent, recorded not fixed here: concurrency group regressed
   from plain `heavy-slot` at `68807b0` (serial) to
   `heavy-slot-${kind}-${target}` at `832c958`/local (parallel across
   targets) — that, not operator error alone, allowed the 16:40Z
   three-run overlap. Main should decide restoring the single group
   in the same workflow edit; this sheet's spec does not silently
   bundle it.

## Upload-always fix SPEC for `.github/workflows/heavy-slot.yml` (DO NOT APPLY here)

Principle: **the slot step never fails the job; upload happens
before any failure is raised; output streams so a dead runner still
leaves a partial job log.** Exact changes, in order:

1. Run slot step: keep `set +e` and the `ec` capture, but replace
   final `exit "$ec"` with:
   ```yaml
        id: slot
        # … existing body, except last lines:
          echo "ec=$ec" >> "$GITHUB_OUTPUT"
          exit 0
   ```
   (`id: slot` already exists.) Also write `EXIT:$ec` /
   `elapsed_seconds:` to `$GITHUB_STEP_SUMMARY` so the result is
   visible even if artifact upload itself fails.
2. Stream the payload instead of redirect-only, all three kinds:
   `… 2>&1 | tee -a "$LOG"; ec=${PIPESTATUS[0]}` (with
   `/usr/bin/time -v` retained; note `time -v` writes to stderr, so
   it streams too). This makes the Actions log a second copy of
   `slot.log` up to the moment of any runner death.
3. Upload step: keep `if: always()`, add run-unique name and
   non-fatal missing-files behaviour:
   ```yaml
      - name: Upload log
        if: always()
        uses: actions/upload-artifact@v4
        with:
          name: heavy-slot-log-${{ github.run_id }}-${{ inputs.kind }}
          path: slot-out/
          if-no-files-found: warn
   ```
4. New final step, AFTER upload, re-raising the slot result so the
   run conclusion still tells the truth:
   ```yaml
      - name: Fail if slot failed
        if: always() && steps.slot.outputs.ec != '0'
        run: |
          echo "slot EXIT:${{ steps.slot.outputs.ec }}"
          exit "${{ steps.slot.outputs.ec }}"
   ```
   Guard the empty-output case (slot step never ran / runner died
   before writing `ec`): `ec` empty ⇒ this step's condition is true
   (`'' != '0'`) and `exit ""` errors — use
   `ec="${{ steps.slot.outputs.ec }}"; exit "${ec:-1}"` so a
   missing ec fails the job as EXIT:1-shaped, never passes silently.
5. Acceptance test before the next GHA lean slot relies on it
   (main-dispatched, Jason-approved push first — nothing here is
   applied or pushed by this sheet): one deliberately-failing cheap
   dispatch (e.g. kind=lean, nonexistent target) must show Run slot
   success-with-ec≠0, Upload log **success** with a downloadable
   `slot.log` containing `EXIT:<ec>`, final step failure, run
   conclusion failure. Only then is a real lean slot (φ slot 3 etc.)
   dispatchable to GHA; until then GHA lean remains VOID-prone and
   swarm79 slot 3's prep requirement stands unmet.
6. Honest limit: if the runner agent itself dies (the suspected
   mode here), no step ordering guarantees upload — items 2+1 are
   the mitigation (streamed partial log + summary), and a run that
   still returns zero bytes is folded VOID again, not retried
   same-shape.

## Fold instructions for main (same turn this is accepted)

1. STATUS.md dated line: run 50847253259 VOID (lean, head `68807b0`,
   Run slot failure ~277s, Upload skipped despite `if: always()`,
   0 artifacts, Complete job stuck since 16:39:54Z, target
   unrecorded); pays nothing; % and all GRH/Stage-1/iso/s=kerDim
   labels unchanged; H2 OPEN. Correct swarm80's "lacks if: always()"
   inference wherever it was folded — do not stack both wordings.
2. Queue: slot-free FALSE until terminal state or recorded
   cancel/abandon decision; successor order otherwise per swarm79/
   swarm80 (paircheck 50848701579 fold + t3 disc-mismatch branch are
   separate folds, not discharged here).
3. When/if the job terminates: re-check artifacts + job log once;
   if a log appears, bank it fresh-dated, name target/EXIT from it,
   and supersede this sheet's "target unknown" line explicitly; if
   it terminates with still 0 artifacts, this VOID fold is final.
4. Workflow edit = §SPEC items 1–4 (+ main's decision on the
   concurrency-group regression, item 4 above), Jason-approved push,
   then item 5's deliberate-failure acceptance dispatch before any
   real GHA lean slot.

FOLD: main to add STATUS VOID line for 50847253259 (above wording),
correct the swarm80 upload inference, keep slot-free=false, and queue
the §SPEC workflow edit + acceptance dispatch — no number from this
run is quotable.

## Friction footer

- Trouble: two swarm sheets (78/79) anchored on a briefing identity
  for this run that was wrong (paircheck vs lean), swarm80 then
  inferred a missing `if: always()` from the skipped upload without
  reading the pushed workflow — the condition was present at both
  heads; the failure is runner teardown + non-streamed output +
  fail-in-slot-step ordering. Each wrong layer would have produced a
  no-op fix and another zero-byte lean slot.
- Rule: before specifying a workflow fix, read the workflow **as
  pushed at the run's headSha** (contents API), not the local file
  and not by inference from step conclusions; a step skipped despite
  `if: always()` is a runner/teardown signal — spec streaming +
  upload-before-fail, not another condition. Dispatch record at
  dispatch time (swarm79) remains the root fix for "target unknown".
- Measure: next GHA lean slot returns a banked `slot.log` with
  `EXIT:<ec>` even on failure (acceptance dispatch first); zero
  future runs folded with target unknown; zero workflow-fix specs
  written without the pushed-at-headSha file quoted.
- Guessed: runner-death mechanism (inferred from skip-despite-always
  + Complete-job hang, not proven); target/args/timeout_minutes
  (explicitly not guessed); whether cancellation would preserve a
  partial job log (flagged for main/Jason, not asserted).
