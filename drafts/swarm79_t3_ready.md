# swarm79 6/10 — t3 requeue readiness (exact pre-flight state)

Date: 2026-12-21. Scope: this file only. Author ran NO Lean / git /
heavy CAS / dispatch (`gh` included). Source card:
`drafts/swarm78_t3_dispatch.md` §2 (t3 probe GHA requeue, queue
position 3, cap300, job `timeout_minutes=30`). Items verifiable from
the local filesystem are verified below with values; items needing
git/`gh` are marked UNVERIFIED — not assumed — and remain the main
agent's (sole dispatcher) to close at the dispatch minute. Nothing
here authorizes commit/push/submit; push needs Jason approval for
that push.

## Verdict

**Locally ready; NOT dispatch-ready from this sheet alone.** Three
of five pre-flight items are closed on local evidence (§2.2, §2.4,
§2.5) and the local half of §2.1 matches exactly. Dispatch is
blocked on: (a) §2.1 pushed-head confirmation, (b) §2.3 slot-free +
queue slots 1–2 finished with artefacts downloaded, and (c) a
workflow-text discrepancy found below (concurrency group) that the
dispatcher must resolve against the *pushed* workflow before firing.

## Pre-flight checklist (card §2, item by item)

- [~] **1. Pushed target — local half PASS, pushed half UNVERIFIED.**
  Local `drafts/smallt_t3_probe_ready.gp`: 66 lines, 3901 bytes,
  sha256
  `9bc5314a5e6ce72ebef7b44e3fa2d553106ad7b4f808acb0630df92a11d03103`
  — character-identical to the card §2.1 sha. Whether that exact
  blob sits at the pushed head of branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2` was NOT checked
  (git/`gh` out of scope). Dispatcher: verify pushed blob sha
  before dispatch; if unpushed/different, STOP per card (commit/push
  only with Jason approval for that push; checkout sees pushed head
  only, never the local copy).
- [x] **2. No-overwrite — PASS (local, re-check at dispatch minute).**
  `drafts/pari_20261219_t3_field_probe1.log` is absent locally at
  this check, and no other t3 field-probe log exists in `drafts/`
  (only `pari_20261219_t3_certify_toy1.log` / `..._toy2.log`, which
  the card says to cite toy2 from and never rerun). If the probe log
  appears before dispatch: STOP and read it — it is the artefact.
- [ ] **3. Slot free — UNVERIFIED, and queue state says not yet.**
  No `gh run list/view` was run (out of scope), so: no confirmation
  that no `heavy-slot` run is in_progress/queued, and run
  `50846493139`'s completed/cancelled state is taken from the card,
  not re-verified. Worse, `drafts/r1h1_gha_queue.md` at its writing
  had slot 1 (φ t10 lean, run 50845845193) in progress and slot 2
  (t9 paircheck gp, run 50846501482) pending; card §1 allows the t3
  requeue only after slots 1–2 finish *and* their artefacts are
  downloaded. That queue state is stale by construction — dispatcher
  must refresh it live; until slots 1–2 are confirmed done, t3 is
  not dispatchable regardless of slot-free.
- [x] **4. parisize / venue — CLOSED on paper, no edit.**
  `.gp` line 48: `default(parisize,2000000000);` (≈1907 MiB), as
  audited (`drafts/swarm77_smallt_t3_audit.md` verdict READY, gate B
  cap300, §3.1 parisize-vs-floor decision). On the GHA runner
  (15 GiB) the local gate-B floor is moot — audit option (a) by
  venue, per card §2.4. Do NOT edit the .gp: any edit breaks the
  §2.1 sha and needs re-audit. Workflow Machine report (`free -h`,
  head sha) is the gate reading of record.
- [x] **5. Cap frozen — PASS as written.**
  Probe acceptance cap is 300s of slot runtime (card §4.2,
  `elapsed_seconds` ≤ 300); `timeout_minutes=30` in the §3 dispatch
  is the job timeout (apt install + checkout included), not a cap
  raise. Note the workflow's own default is `timeout_minutes: 120`,
  so the explicit `-f timeout_minutes=30` in the card's verbatim
  command is load-bearing — do not omit it. No in-slot extension.

## Discrepancy found: concurrency group text

Card §2.3/§5 and `r1h1_gha_queue.md` describe concurrency group
`heavy-slot` (`cancel-in-progress: false`) cancelling a pending run
when a newer dispatch arrives — the mechanism that ate run
50846493139. The **local** `.github/workflows/heavy-slot.yml`
(lines 23–25) instead reads:

```yaml
concurrency:
  group: heavy-slot-${{ inputs.kind }}-${{ inputs.target }}
  cancel-in-progress: false
```

Consequences, either way the pushed text falls:

- If this per-kind+target group is what is pushed: a newer dispatch
  of a *different* target no longer cancels a pending t3 run — but
  it also no longer serializes anything, so "one heavy slot at a
  time" becomes manual discipline only (parallel heavy runs become
  possible, against queue policy). A re-dispatch of the *same*
  kind+target still cancels the pending copy.
- If the pushed workflow still has plain `heavy-slot`: the card's
  cancellation warning stands exactly as written, and the local
  workflow file is an unpushed change whose push needs Jason
  approval like any other.

This sheet does not edit the workflow or the card (scope). Dispatcher
must read the pushed workflow text and state which group is live
before dispatching; the §2.3 slot-free check (`gh run list
--workflow heavy-slot.yml --limit 5`, `gh run view 50846493139`) is
required under both readings.

## Acceptance-side local preconditions (card §4, static half)

- Script emits what §4.4 requires present: `START` (line 49) + 4
  `HEARTBEAT`s (lines 50, 53, 61, 63, bracketing nfinit/bnfinit).
- `RESULT t3_field_probe` (line 65) carries exactly the §4.3 fields:
  `disc=`, `disc_ok=` (vs 1430784), `clgp_order=`, `fu_count=`,
  `n2=`, `n3=`, `n23=`, `gp=` version. Missing RESULT = failure even
  on EXIT:0 (script header line 17, card §4.1).
- Workflow gp mode runs `/usr/bin/time -v gp -q <target> <args>`
  (args default `""`, card §3 omits it on purpose), writes
  `kind:`/`target:`/`head:` header, `elapsed_seconds:`, `EXIT:<ec>`
  into `slot-out/slot.log`, uploads artefact `heavy-slot-log` with
  `if: always()` — matching card §3 download + §4.1 header checks.
- Labels unchanged: bnfinit GRH-rigorous until certify; certify=1
  cite is toy2 only; no probe number unconditional on its own
  (card §4.5). PASS unlocks only queueing G2 Selmer cap900 as its
  own serial slot; expected FAIL_ker_above_threshold (kerDim=1,
  slack=−1) pre-registered — no Exact-3/Stoll at t3.

## Exact remaining steps for the dispatcher (in order)

1. Refresh queue slots 1–2 live (`gh run list/view`); confirm both
   finished and artefacts downloaded; record run ids + EXIT in
   `drafts/r1h1_gha_queue.md`.
2. Confirm slot-free (§2.3) and run 50846493139 completed/cancelled.
3. Confirm pushed head carries the §2.1 .gp sha, and read the pushed
   workflow's concurrency group (discrepancy above); state which is
   live. Any push needed = Jason approval for that push first.
4. Re-check `drafts/pari_20261219_t3_field_probe1.log` still absent.
5. Dispatch verbatim per card §3 (kind=gp,
   target=drafts/smallt_t3_probe_ready.gp, timeout_minutes=30, args
   omitted), watch to completion, download artefact, copy to the
   probe log path only if still absent, grep per card §3, judge
   against card §4 (all five), route failures per card §5.

## Friction footer

- Trouble: the dispatch card and queue sheet describe concurrency
  group `heavy-slot`, but the local workflow file already says
  `heavy-slot-${kind}-${target}` — card, queue, and workflow drifted
  apart within a day, and which text is pushed decides whether
  pending-run cancellation or accidental parallelism is the live
  hazard. Rule: every dispatch card quotes the workflow's
  concurrency block verbatim with its source (local vs pushed) and
  date; a readiness check diffs card-vs-workflow text before
  declaring pre-flight closed. Measure: next readiness sheet finds
  zero card/workflow mismatches, or names the pushed text as the
  one of record.
- Trouble: two of five pre-flight items (§2.1 pushed half, §2.3)
  are structurally unverifiable by a no-git/no-`gh` swarm agent, so
  "readiness" sheets can read as greener than they are. Rule:
  readiness sheets split each item into local-verified vs
  dispatcher-verified halves with explicit UNVERIFIED marks (as
  above) and never collapse them into one checkbox. Measure: no
  dispatch fires on a sheet with an UNVERIFIED half still open.
- Guessed: nothing computational; runtime/cap expectations are the
  card's (seconds-scale, cap300), not re-derived here. Queue slot
  1–2 states are quoted from `r1h1_gha_queue.md` at its writing and
  flagged stale, not asserted current.
