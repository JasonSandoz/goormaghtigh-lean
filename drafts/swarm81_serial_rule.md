# swarm81 4/10 — agents.md rule draft: one heavy slot, restored

Date: 2026-12-21. Scope ONLY this file. NO Lean/git/heavy CAS/dispatch
by author. **Draft only — do not apply**: main integrates into
`agents.md` (and any workflow change is a separate, Jason-approved
push). Evidence base: `drafts/swarm80_gha_new_runs.md` (read in full);
local workflow `.github/workflows/heavy-slot.yml:31-33`; existing
`agents.md` Never-stop / Swarm / Lean-check rules.

## The breach this rule closes

- The pushed/local workflow serializes by
  `concurrency.group: heavy-slot-${{ inputs.kind }}-${{ inputs.target }}`
  (`cancel-in-progress: false`). That is a **per-target** lock: it
  stops the same kind+target twice, and nothing else. Distinct
  targets — or same target, different kind — run in parallel.
- Demonstrated 2026-12-21: lean run `50847253259` (head `68807b0…`,
  created 16:33:12Z, still in_progress at ~16:46Z) overlapped gp
  runs `50848701579` (`drafts/t9_paircheck_ready.gp`, created
  16:40:33Z) and `50848709075` (`drafts/smallt_t3_probe_ready.gp`,
  created 16:40:35Z), the latter two dispatched 2s apart at head
  `832c958e58fd7d58674bfa9cc044cea94506be76`. Three heavy-slot runs
  live at once, against the standing one-heavy-CAS / serialized-Lean
  discipline (`agents.md` Never-stop rule: "one heavy CAS job at a
  time"; Lean-check rule: "only one Lean check at a time, ever").
- Compounding it: none of the three dispatches had a repo dispatch
  record (grep 2026-12-21, per swarm80 sheet), and head `832c958…`
  was itself unrecorded. The queue sheet therefore anchored on a
  wrong identity ("50847253259 = paircheck @68807b0") and only the
  identity-before-fold rule caught it. Inputs such as
  `timeout_minutes` are not exposed by `gh run view` after the fact,
  so a record not written at dispatch time is partly unrecoverable.
- Conclusion: the concurrency group provides **no** one-heavy-slot
  guarantee across targets. Until/unless the workflow group is
  changed (separate change, below), the dispatcher's slot-free check
  plus same-minute dispatch record are the only guards, so both must
  be rule-bound, not customary.

## Proposed rule text (paste-ready for agents.md)

Suggested placement: new subsection immediately after the Lean check
rule, or as a dated entry in the self-improving log cross-referencing
Never-stop + Lean-check. Wording:

> ## One heavy slot rule (local + GHA, 2026-12-21)
>
> - There is exactly **one heavy slot**, shared across local heavy
>   CAS, local serialized Lean checks, and every GHA `heavy-slot`
>   dispatch of any kind (`lean`/`gp`/other) and any target. At most
>   one heavy job runs at a time, ever. The workflow's
>   `concurrency.group: heavy-slot-${kind}-${target}` is a per-target
>   duplicate guard only — it does **not** serialize across targets
>   (breach 2026-12-21: runs 50847253259 + 50848701579 + 50848709075
>   concurrent, the gp pair dispatched 2s apart at head `832c958…`)
>   and must never be cited as slot discipline.
> - **Slot-free check before every dispatch/launch.** The dispatcher
>   (main agent) verifies, in the same minute as dispatch, that
>   (i) `gh run list --workflow heavy-slot` shows zero
>   `in_progress` and zero `queued` runs, and (ii) no local heavy
>   CAS / Lean check is live. The check output (or its timestamp +
>   "0 in_progress/queued") is quoted in the dispatch record. No
>   slot-free evidence = no dispatch, however short the job is
>   priced; a 3s gp probe occupies the slot exactly as a cap900
>   Selmer run does.
> - **Dispatch record at dispatch time, never reconstructed.** In
>   the same command sequence as the dispatch, the dispatcher
>   appends one record per dispatch to the queue sheet (or a
>   dedicated append-only `drafts/heavy_slot_dispatch_log.md` if
>   main prefers) with: run id (captured from `gh workflow run`
>   output or an immediate `gh run list`), UTC dispatch time, kind,
>   target, args, headSha, cap / `timeout_minutes`, queue-sheet slot
>   reference, script sha256 pin, unpushed-fix flag (yes/no + fix
>   sha if the run depends on one), and the slot-free evidence
>   above. A run with no same-minute record is unidentified by
>   definition: its numbers are not quotable and it staffs no
>   downstream slot until main reconstructs and labels the record
>   RECONSTRUCTED with what could not be recovered (e.g.
>   `timeout_minutes`, which `gh` does not expose).
> - **No successor until folded.** The next heavy slot (local or
>   GHA) does not launch until the previous run has completed, its
>   EXIT/RESULT (or failure/void status) is observed, and its fold
>   line is written. "Completed on GHA but not yet looked at" is
>   still slot-occupied. Re-sequencing the queue order is allowed
>   and recorded; running two slots concurrently is not a
>   re-sequencing.
> - **Breach handling.** If ≥2 heavy runs are ever found live at
>   once, or a run's kind/target/headSha differs from its queue
>   sheet: fold the breach/mismatch first, results second, however
>   good a RESULT looks. Each overlapping run is named in the fold
>   with run id + kind + target + headSha + EXIT + cap; no result
>   from an overlapping window is quoted until its dispatch record
>   exists and main has stated which run is authoritative (cf.
>   paircheck 50848701579 authoritative vs 50846501482
>   superseded/void). Do not cancel a running slot to restore
>   discipline unless Jason directs it — let it finish, fold it,
>   then resume serial order.
> - **Exceptions:** none by agent discretion. Parallel heavy slots
>   require an explicit Jason instruction naming the runs; the
>   instruction is quoted in both dispatch records. Short/cheap
>   pricing, "read-only probe", and per-target-group arguments are
>   explicitly not exceptions.
> - Measure: next 10 dispatches each carry a same-minute record +
>   slot-free listing; zero windows with ≥2 heavy runs
>   in_progress/queued; every fold quotes run id + kind + target +
>   headSha + EXIT + cap with no reconstruction. Any miss re-opens
>   this rule in the trouble log the same turn.

## Optional workflow hardening (separate change, NOT part of applying this draft)

- Changing the group to a constant `group: heavy-slot` would make
  GHA itself serialize across targets. Caveats main must weigh
  before proposing it to Jason: (i) it is a pushed-workflow change
  needing Jason approval like any push; (ii) GitHub concurrency
  keeps at most one running + one pending run per group — a third
  dispatch can displace the pending one, so a constant group turns
  an accidental parallel dispatch into a possibly *silently dropped*
  queued run, which is worse than a visible breach unless the
  dispatch-record rule above is already in force; (iii) it does
  nothing for local-vs-GHA overlap. Recommendation: adopt the
  procedural rule first; treat the constant group as belt-and-braces
  only after the dispatch log has a clean streak, and never as a
  substitute for the slot-free check.

## What applying this draft does and does not do

- Does: give main paste-ready rule text + placement + measure, so
  integration is one edit to `agents.md` plus (if chosen) creating
  the dispatch-log file header.
- Does not: edit `agents.md`, edit the workflow, dispatch/cancel any
  run, or retroactively legitimize the 2026-12-21 overlapping
  window — those three runs still owe dispatch records (labelled
  RECONSTRUCTED where inputs are unrecoverable) and the `832c958…`
  head-identity statement before their numbers are quoted, per
  `drafts/swarm80_gha_new_runs.md` queue consequences 1/3/5.

FOLD: swarm81 4/10 draft only — main to paste §"Proposed rule text" into agents.md (after Lean check rule), decide queue-sheet vs drafts/heavy_slot_dispatch_log.md for records, backfill RECONSTRUCTED records for runs 50847253259/50848701579/50848709075 + head 832c958 identity before quoting any of their numbers; workflow constant-group change held as separate Jason-approved push, not applied here.

## Friction footer

- Trouble: the one-heavy-slot discipline existed in `agents.md`
  prose and in queue sheets, but the mechanism everyone implicitly
  trusted (workflow concurrency group) only ever serialized
  same kind+target, and no dispatch record was required at dispatch
  time — so three runs overlapped, at an unrecorded head, and the
  queue anchored on a wrong run identity until a swarm sheet caught
  it after the fact.
- Rule: as drafted above — one slot across local+GHA+all kinds/
  targets; slot-free check quoted in a same-minute dispatch record
  (run id/kind/target/args/headSha/cap/slot ref/script pin/
  unpushed-fix flag); no successor until previous run completed and
  folded; breach folded before results; no agent-discretion
  exceptions.
- Measure: next 10 dispatches 10/10 same-minute record + slot-free
  evidence; zero ≥2-live windows; zero folds needing reconstruction.
- Guessed: nothing about run identities (taken from swarm80 sheet);
  whether main prefers records in the queue sheet vs a dedicated
  dispatch log (both offered); GitHub one-pending-per-group behaviour
  stated from platform semantics, not re-verified here — main to
  confirm before any workflow change. Not applied anywhere, per brief.
