# swarm78 1/10 — phi_t10 GHA failure analysis

Run: 50845845193 (heavy-slot, workflow_dispatch, head
1bdfe339d0301a9477db02bfca5ffc914e6c1fcf)
Target: drafts/h2_phi_t10_bridge.lean (644 lines, 23K, no imports,
per-row `decide +kernel` split, cheap-first, deg-17 row_ok_4 last)
Method: `gh run view 50845845193 [--log-failed]` + jobs API only.
No Lean, no dispatch, no CAS run here.

## Classification: external SIGTERM (timeout/cancel), NOT syntax, NOT proven OOM

Evidence, all from the failed-step log:

- Timeline (UTC 2026-12-21): job started 16:26:18, Lean+Mathlib
  install finished 16:27:52, "Run slot" step 16:27:52 → 16:31:41
  (lean itself ≈228 s), job total 5m24s, conclusion failure,
  annotation only "Process completed with exit code 143".
- 143 = 128+15 = SIGTERM. An OOM-killed lean child would be
  SIGKILL (137 / local EXIT:-9 as in the earlier monolithic shape,
  drafts/check_20261220_phi_t10_bridge.log: 73 s, peak RSS
  6,014,260 kB, EXIT:-9 on the ~1.8 GiB local VM).
- Decisive: the step script runs under `set +e` and after lean
  prints `elapsed_seconds:` / `EXIT:$ec` / `tail -50 "$LOG"`.
  None of those lines, and no `/usr/bin/time -v` summary, appear.
  So the shell never regained control — the whole step/job was
  terminated from outside, not just the lean child. Even the
  `if: always()` Upload-log step was skipped, consistent with
  job timeout / cancellation, not a lean failure.
- Runner had 15 GiB total / 13 GiB available at slot start
  (`free -h` in log); no memory pressure evidence, no dmesg/OOM
  annotation. OOM on GHA is unproven and not the observed signal.
- Not syntax/elaboration error: that fails in seconds with a
  located message; lean ran silently ≈228 s. The file also has
  no imports, so Mathlib-cache/LEAN_PATH failure is excluded
  (LEAN_PATH printed, lean 4.34.1 banner printed).
- Timeout vs manual cancel is indistinguishable from the log
  (dispatch inputs are not exposed by the API). Job wall 5m23s
  suggests `timeout_minutes` was set near 5 (workflow default is
  120, .github/workflows/heavy-slot.yml:19-29), or it was
  cancelled to free the `heavy-slot` concurrency group (further
  dispatches were already queued at 16:29). Either way the run
  is *inconclusive* about whether this shape ever finishes.

Underlying problem the SIGTERM exposed: per-row split did not
make the file finish within 228 s on a 15 GiB runner. Which
theorem it was stuck in is unknowable from this run — lean output
is redirected to slot-out/slot.log (not streamed), the file emits
no progress markers, and the log artifact upload was skipped.
Prime suspect by construction is row_ok_4 (p=7, deg-17 h, last):
`decide +kernel` must kernel-reduce rowOk → irreducible +
symbolMask over 10 unit rows, each symbolBit a powMod with
exponent (7^17-1)/2 ≈ 1.16e14 (≈47 squaring levels of deg<17
schoolbook mulMod/modFuel over structural-recursion lists).
Kernel whnf/brecOn unfolding of that nest is exactly what
OOM-killed the monolithic shape locally at 6 GiB RSS; splitting
per row bounds each theorem but row_ok_4 alone may still exceed
minutes/GBs in kernel reduction. Cheap rows (deg 1–3) may well
have passed already inside the 228 s — unprovable from this log.

## Exact next-shape fix (in order; do not re-dispatch identical)

1. Instrumentation before any longer run (generator-emitted, sole
   writer drafts/gen_phi_bridge.py; do not hand-edit the .lean):
   emit a progress marker after each row theorem, e.g.
   `#eval IO.println "row_ok_2 done"` … `"row_ok_4 done"`, and
   stream lean output in heavy-slot.yml instead of buffering it:
   `lean -j1 -s65536 "$target" 2>&1 | tee -a "$LOG"` with
   `ec=${PIPESTATUS[0]}`. Without this, every future timeout is
   again a zero-information 143.
2. Split row_ok_4 into its own emitted file (defs + unitCoeffs2 +
   row_ok_4 only) so the nine cheap rows + inv_ok/rows_ok-shape
   certify in one short slot independent of the deg-17 row.
   Dispatch (main agent only, serialized) with explicit
   `timeout_minutes: 60` minimum — never ~5; the install step
   alone eats ~90 s of job budget.
3. If row_ok_4 alone still does not finish in 60 min / blows
   memory: sub-split its proof, replacing the single
   `decide +kernel` with staged intermediate theorems each
   carrying one kernel reduction — `irreducible 7 h = true`,
   `modPoly 7 g h = []`, and ten `symbolBit 7 h coeffs_i = some b_i`
   — then assemble rowOk by `simp only [...]` rewriting as
   rows_ok already does. This bounds transient kernel term size
   per declaration instead of one monolithic reduction.
   `native_decide` only as a diagnostic to separate algorithm
   cost from kernel-reduction cost; it adds the ofReduceBool
   axiom and is not an LTS-submittable finish.
4. Record the outcome against head + file sha256 in the check
   log either way; a second silent 143 with markers at least
   names the stuck theorem.

## Friction footer

- Friction: a 5-minute-scale job budget was spent on a file whose
  previous shape OOM-killed at 6 GiB/73 s locally, with output
  buffered to a file whose upload is skipped on timeout — the
  run produced zero diagnostic bytes beyond exit 143.
- Smallest fixing rule: heavy-slot dispatches for decide+kernel
  files must (a) set timeout_minutes ≥60 explicitly, (b) stream
  output via tee, (c) target files with per-theorem progress
  markers. Add to agents.md dispatch checklist; measure by
  whether the next failed slot names its stuck theorem.
