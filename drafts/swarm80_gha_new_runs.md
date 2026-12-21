# swarm80 9/10 — GHA runs 50848709075 / 50848701579 / 50847253259 identified

Date: 2026-12-21 (~16:46Z check). Scope ONLY this file. NO Lean/git/
heavy CAS/dispatch by author; light `gh run view/list --log` + artifacts
API only. Nothing committed/pushed/submitted. Queue reference:
`drafts/swarm79_queue.md` (§0 precondition + slots 1–9).

## Verdict up front

- **50848701579** = swarm79 §0's paircheck, but at a NEW head:
  kind=gp, target=`drafts/t9_paircheck_ready.gp`, headSha
  `832c958e58fd7d58674bfa9cc044cea94506be76`, **PASS-shaped**
  (EXIT:0, exact RESULT, 3s). §0's expected head `68807b0` and its
  "local fix `1a789ab` unpushed / push question" are superseded by
  events — main must confirm `832c958` contains the fix before quoting.
- **50848709075** = swarm79 slot 1 (t3 field probe requeue), same new
  head `832c958…`: kind=gp, target=`drafts/smallt_t3_probe_ready.gp`,
  EXIT:0 in 0s **but `disc_ok=0`** — by slot 1's own pass bar this is
  NOT a pass; it is the pre-registered disc-mismatch branch (no G2).
- **50847253259** is **NOT the paircheck** swarm79 §0 assumed: it is
  kind=**lean** (Lean install ran, PARI skipped), headSha
  `68807b049cbd2edd718bb126345652321ff83d59`, Run slot already
  **failed** after ~277s, Upload log **skipped**, 0 artifacts, job
  stuck in "Complete job" — target not recoverable from the API while
  in_progress. §0 identity check = STOP/mismatch branch, as written.
- Discipline breach to fold, whatever the intent: the two 16:40Z gp
  runs were dispatched 2s apart and ran **concurrently with each
  other and with 50847253259 still in_progress** — three heavy-slot
  runs live at once, against swarm79's one-at-a-time rule. The pushed
  concurrency group evidently does not serialize across targets
  (cf. `swarm79_t3_ready.md` discrepancy: local workflow group is
  `heavy-slot-${kind}-${target}`).

## Run-by-run identity (GHA-reported)

### 50848701579 — t9 paircheck gp, PASS-shaped

- URL https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50848701579
  workflow `heavy-slot`, `workflow_dispatch`, branch
  `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, created
  2026-12-21T16:40:33Z, completed 16:41:11Z, conclusion success.
- headSha `832c958e58fd7d58674bfa9cc044cea94506be76` (≠ §0-expected
  `68807b0`). Log header: `kind: gp`, `target:
  drafts/t9_paircheck_ready.gp`, `args:` empty, runner 15Gi/14Gi avail.
- `RESULT t9_cond1_paircheck v_all_plus=1 d0_pattern_ok=1 calls=38`;
  vsigns all +1 (19), dsigns pattern with −1 at j=12,13,17,19,
  `vbad=[] dbad=[]`; `elapsed_seconds: 3`, `EXIT:0`, peak RSS
  18000 KB. Artifact `heavy-slot-log` 1290 B, not expired.
- Fold implication vs swarm79 §0: this is the PASS branch's RESULT
  shape (σ pairing confirmed, t9 cond1=0 genuine — labels whole:
  v3 + GRH-conditional + kerDim 4/threshold 6/slack 2 +
  kerDimUpper=4 + s=4=kerDim + cond1=0/kerSigmaDim=1 + isoUsed=0 +
  depUsed=0 + clgp order 2 + verifier PASS; pays pairing values only,
  no cond1→1, no GRH drop, no halving/cond2, H2 OPEN, % unchanged),
  BUT two §0 gates are not closed by this sheet: (i) identity/head —
  §0 expected `68807b0` + unpushed fix `1a789ab`; actual head is
  `832c958…`, so main must state what `832c958` contains (fix pushed?
  by whose approval?) and verify the run script sha256 vs pin
  `9641f542…68b54` or its successor pin; (ii) acceptance bundle —
  bank `slot.log` fresh-dated + verifier same slot + same-turn md
  fold still owed; RESULT alone is not done. If `832c958` already
  carries the fix, §0.3's push question and the conditional
  paircheck-rerun slot-1 insert are both discharged by this run —
  do not re-dispatch. Local `drafts/t9_paircheck_ready.gp` sha256 is
  now `a479298bd4dc54ca4c910884281b65f097d0ced563494c5d680f5f8a3bed5885`
  (≠ old pin `9641f542…68b54`) — consistent with a fixed script, but
  whether the `832c958` blob equals this local file is main's
  pushed-head check, not verified here (no git). Note an earlier
  paircheck run 50846501482 (16:29:32Z, head `68807b0`, gp,
  same target, EXIT:0/elapsed 0s but a gp top-level error in the
  dsigns print and no RESULT in the tail) also exists — that is
  presumably the pre-fix run that motivated fix `1a789ab`; fold must
  name 50848701579 authoritative and 50846501482 superseded/void,
  never quote the earlier EXIT:0 as a pass.

### 50848709075 — t3 field probe gp, EXIT:0 but disc_ok=0 (slot-1 kill branch)

- URL https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50848709075
  created 2026-12-21T16:40:35Z, completed 16:41:38Z, conclusion
  success (workflow-level only). headSha `832c958…` (same as above).
- Log header: `kind: gp`, `target: drafts/smallt_t3_probe_ready.gp`,
  `args:` empty. `START t3_field_probe gp=[2, 17, 3]`;
  `disc=89424`, `dec p=2 n=1`, `p=3 n=2`, `p=23 n=2`,
  `clgp=[1, [], []]`, fu_count=2;
  `RESULT t3_field_probe disc=89424 disc_ok=0 clgp_order=1
  fu_count=2 n2=1 n3=2 n23=2 gp=[2, 17, 3]`;
  `elapsed_seconds: 0`, `EXIT:0`, peak RSS 18268 KB.
  Artifact `heavy-slot-log` 965 B, not expired.
- Fold implication vs swarm79 slot 1: pass bar was EXIT:0 +
  disc=1430784/disc_ok=1 + clgp_order=1 + fu_count=2 + n2=1. Got
  everything except disc: 89424 vs expected 1430784 (ratio exactly
  16 — main to judge: basis/index factor vs wrong field/polynomial;
  this sheet does not adapt constants). Pre-registered branch:
  "t3 kill (disc/basis mismatch) ⇒ no G2 on guessed amb/targets;
  re-examine first" — so the conditional G2 Selmer cap900 insert is
  NOT unlocked, and slot 1 is spent, not requeueable as-is. Labels:
  bnfinit GRH-rigorous until certify; clgp_order=1/fu_count=2/n2=1
  quotable only with disc_ok=0 in the same sentence. Manual zk/fu
  judgements (slot-1 pass item) still owed in the fold. Cap300 /
  timeout_minutes=30 compliance: elapsed 0s ✓; timeout_minutes input
  itself is not exposed by `gh run view` — dispatcher record owed.
  Also owed: bank log as `pari_20261219_t3_field_probe1.log` — still
  absent locally at this check, so that name is available; never
  overwrite. Local `drafts/smallt_t3_probe_ready.gp` sha256
  `9bc5314a5e6ce72ebef7b44e3fa2d553106ad7b4f808acb0630df92a11d03103`
  = card pin exactly, so the disc mismatch is not explained by a
  local script edit (pushed-blob equality remains main's check).

### 50847253259 — lean, Run slot failed, target unknown, still in_progress

- URL https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/50847253259
  created 2026-12-21T16:33:12Z, headSha
  `68807b049cbd2edd718bb126345652321ff83d59`, status in_progress at
  check (~16:46Z), no conclusion, **0 artifacts**.
- Steps: checkout ✓ 16:33:24Z; Machine report ✓; Install Lean +
  Mathlib cache ✓ 16:33:24→16:35:16Z; Install PARI/GP **skipped**
  ⇒ kind=lean (workflow: Lean step iff kind=lean, PARI iff ≠lean);
  Run slot 16:35:16→16:39:53Z (**~277s, conclusion failure**);
  Upload log **skipped**; Post checkout skipped; Complete job
  in_progress since 16:39:54Z (teardown hang; final conclusion will
  be failure when it lands, Run slot having failed).
- Target/args/timeout_minutes: NOT recoverable from `gh` while
  in_progress (no log download until completion; inputs not exposed).
  Do not guess: candidates by queue shape (φ t10 lean re-dispatch —
  but swarm79 slot 3 forbids identical re-dispatch and requires
  prep+`timeout_minutes≥60`; ~277s ≈ prior φ SIGTERM ~228s into lean
  on run 50845845193) vs assembly/pronic/W1 lean checks (slots 6/7/9,
  all carded LOCAL main-only) — dispatcher must supply the one-line
  dispatch record (kind/target/headSha/cap) swarm79 requires.
- Fold implication vs swarm79 §0: §0 assumed this run was the t9
  paircheck at `68807b0`. It is not (kind=lean). §0 step 1's own rule
  applies: "Mismatch with expectation = STOP, fold nothing, report
  mismatch." The paircheck §0 was written for has in fact landed as
  50848701579 at `832c958…` (above). Two further findings: (i) Upload
  log skipped on Run-slot failure ⇒ the pushed workflow at `68807b0`
  lacks `if: always()` on upload (local workflow has it) — a failed
  lean slot again returns zero diagnostic bytes, same failure mode
  as φ run 50845845193; when this run completes there may be no
  artifact to bank, so EXIT/RESULT may be unrecoverable beyond step
  timings. (ii) Whatever target it was, if it was a swarm79 slot
  3/6/7/9 lean check dispatched to GHA, its carded form (prep,
  timeout, local-only, gate B) needs explicit reconciliation in the
  fold — a ~277s failure with no log is VOID/inconclusive, never a
  same-shape retry.

## Queue consequences (swarm79 order, updated by events)

1. §0 precondition: paircheck RESULT is in (50848701579) but §0 fold
   is NOT done — head-identity (`832c958` contents/approval), script
   pin, banked log, verifier, authoritative-run naming vs
   50846501482, and the STATUS→plan→README→OBLIGATIONS→agents fold
   order all still owed, same turn as main accepts it. The §0.3 push
   question is moot only if main confirms the fix is in `832c958`.
2. Slot 1 (t3): spent, disc-mismatch branch. No G2 insert. Next t3
   step = fresh sheet explaining disc 89424 vs 1430784 (×16) before
   any re-dispatch; do not re-run as-is hoping for disc_ok=1.
3. 50847253259: identify target from dispatcher record; fold as
   VOID/failed lean slot with no artifact; fix upload `if: always()`
   in pushed workflow before any further GHA lean slot (slot 3 φ
   prep already requires tee/streaming — this run proves why).
4. Slots 2–9 otherwise unchanged in rank/readiness by these runs,
   except: slot-free is currently FALSE (50847253259 in_progress) —
   no successor heavy slot (local or GHA) until it completes and is
   folded, per one-at-a-time. R4b (slot 2) remains next eligible
   once §0 fold + slot-free both hold (or recorded 1↔2-style
   re-sequencing, which events have already overtaken).
5. Dispatch-record debt: none of the three runs appears in any repo
   .md yet (grep 2026-12-21); `832c958` likewise unrecorded. One line
   per dispatch (run id/kind/target/headSha/cap, unpushed-fix flag)
   is owed for all three before any of their numbers are quoted.

## Friction footer

- Trouble: swarm79 §0 + swarm78 fold_prep both anchored on
  "50847253259 = paircheck @68807b0" from briefing, with no repo
  dispatch record; the run was actually a lean slot, and the real
  paircheck + t3 probe landed 7 minutes later at an unrecorded head
  `832c958`, dispatched 2s apart in parallel with the still-running
  lean job. Three of swarm79's binding rules (identity-before-fold,
  one-heavy-at-a-time, dispatch record at dispatch time) were all
  stressed in one window, and only the first caught anything.
- Rule: dispatch record is written by the dispatcher in the same
  command sequence as the dispatch (run id captured from `gh workflow
  run` output/`gh run list` immediately after), never reconstructed;
  and "slot free" is verified by `gh run list` showing zero
  in_progress/queued heavy-slot runs at dispatch minute — the
  per-kind+target concurrency group provides no serialization, so
  the check is the only guard. A run whose kind/target/headSha
  differs from its queue sheet is folded as mismatch first, result
  second, however good the RESULT looks.
- Measure: next three dispatches each have a same-minute repo record
  and a slot-free listing; zero windows with ≥2 heavy-slot runs
  in_progress; every fold quotes run id + kind + target + headSha +
  EXIT + cap without reconstruction.
- Guessed: 50847253259's target (explicitly not guessed — left to
  dispatcher record); whether `832c958` contains fix `1a789ab`
  (main to confirm); disc ×16 factor meaning (flagged, not
  interpreted); timeout_minutes inputs for all three runs (not
  exposed by `gh run view`, dispatcher record owed).
