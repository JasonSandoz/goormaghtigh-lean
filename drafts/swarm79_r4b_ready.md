# swarm79 5/10 — R4b card dispatch-ready?

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch run by this agent.
Checked 2026-12-21 ~08:41 PST: `drafts/swarm78_r4b_dispatch.md`,
STATUS.md defaults fold (Jason 2026-12-21 08:15 PST "Defaults go",
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`), launch card + pins + log
existence + `/proc/meminfo` + process list (author-measured below).

## Verdict

**NO — not dispatch-ready as-is in either lane; local lane is
5 snippet fixes + one gate-B pass away, GHA lane is not
dispatchable at all.**

- **Authorization is NOT a remaining gate.** STATUS defaults already
  authorize R4b (t9 `MODE=diag`, cap600, main-held, gate-B, diagnostic
  only, R4d held, R4c/e unauthorized, no auto-escalate). No new Jason
  pick is needed for the local run. "Defaults go" is not commit/push
  approval — irrelevant locally, blocking for GHA (below).
- **Local card: substance spendable, snippet not.** Card
  `drafts/t9_r4b_launch_exact.md` sha256 `0e4d253b…a42b6` is
  **byte-identical to the version swarm78 audited** — none of its
  fixes a–e has been applied since. Pasting it as-is can launch
  below gate while writing a literal `memGate=pass…` header
  (verified still at card line 59), truncate an existing log, and
  eyeball-only the script pin.
- **Gate B fails this minute anyway.** 08:41 PST author-measured:
  MemAvailable 989,944 kB (~967 MiB) **< 1024 MiB ✗**;
  SwapFree 1,048,180 kB (~1023 MiB) ≥ 512 MiB ✓. (swarm78 audit
  minute passed at ~1693 MiB; the gate is launch-minute by design
  and has closed again.) Even a fixed card must not launch now.
- **GHA: NOT dispatchable, unchanged.** `drafts/r1h1_gha_queue.md`
  item 4 still says "dispatch only with exact args copied from that
  sheet" — the sheet contains no GHA args, `heavy-slot.yml` cannot
  pass `T=9 MODE=diag` as env to `certify_one.gp` nor enforce
  cap600 (swarm78 §4), and the proposed wrapper
  `drafts/t9_r4b_wrapper.py` still does not exist (author-checked).
  Dispatching item 4 as written aborts on unset env or breaches
  cap600; it should be marked blocked, not queued-ready.

## Already satisfied (do not re-litigate)

- Differing-discipline condition (STATUS: state it or slot unspent):
  met and verified in swarm78 §2 (2026-12-19 expiry already had
  stage prints; repeat buys gate-B readings + peak RSS + rate under
  known memory; 818 passing-p, last 12,502,027/47,685,028 = 26.22%,
  linear Phase-1 floor ~2,289s — a pricing floor, not a prediction).
- Script pin: `drafts/certify_one.gp` sha256
  `ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8`
  author-recomputed, matches card/swarm78.
- Fresh log: `drafts/pari_20261221_t9_certify_diag2.log` absent
  (author-checked) — no overwrite collision yet.
- Slot exclusivity at check minute: no `gp`/`sage`/`lean`/`lake`
  process visible; R4b is first in STATUS launch order. (Re-confirm
  at launch minute; this is a snapshot, not a reservation.)

## Exact remaining gates — local lane, in order

1. **Apply swarm78 §3 fixes a–e to the card snippet (main, before
   spending):**
   a. Gate enforced in code: compute both readings, abort-and-record
      below 1,048,576 / 524,288 kB, log actual readings + verdict —
      delete the literal `memGate=pass(>=1024Mi,>=512Mi)`.
   b. `test ! -e "$LOG" || exit` before any `> $LOG` truncation.
   c. Abort on pin mismatch vs full `ed07a4fe…49df8`, not print-only.
   d. Heartbeat/trap: add interrupt trap appending EXIT/timestamp,
      or record on-card that passing-p stream + start/end is the
      heartbeat and trap is waived by main — not silent.
   e. Pre-register cert=1 reading per STATUS "changes no GRH label
      by itself": cert=1 + verifier bundle ⇒ main folds t9 δ=0 into
      STATUS/plan/README/OBLIGATIONS same turn; until that fold t9
      stays quoted GRH-labelled; cond1 defect untouched either way.
2. **Fresh gate-B pass at the launch minute** (≥1024 MiB
   MemAvailable **and** ≥512 MiB SwapFree, logged, thresholds never
   lowered in-slot). Currently failing on MemAvailable (above) —
   wait and re-read; do not launch on swarm78's passing reading.
3. **Launch-minute exclusivity re-confirm**: main-held, one heavy
   CAS at a time, R4b before t15 B; Sage-env `gp` via PATH.
4. **Then dispatch is exactly:**
   `T=9 MODE=diag /usr/bin/time -v timeout 600 gp -q drafts/certify_one.gp`
   into the fresh log, cap600 binding, no extension/escalation.
5. **Same-slot acceptance bundle** (never RESULT alone): EXIT +
   log-as-export + sha + gate line + peak RSS + last passing-p,
   main verifier greps + rate recompute vs 2026-12-19 baseline.
   Expiry ⇒ recorded timeout, t9 stays GRH-labelled, R4d stays held
   until R4b reports.

## Exact remaining gates — GHA lane (only if main re-sequences)

Not required under defaults; STATUS authorizes the local B-gated
run, and a runner rate does not answer the card's local-contention
question (swarm78 §4). If main wants it anyway, all of: (i) land
wrapper setting `T=9 MODE=diag` env + internal `timeout 600` +
`/usr/bin/time -v` + passing-p/RSS echo + child exit code;
(ii) Jason fresh approval to commit/push wrapper (+ verify target
at pushed head — unverified here, git out of scope);
(iii) recorded re-sequencing decision (edges toward unauthorized
R4c-shaped runner pricing); (iv) only then swarm78 §4's exact
`gh workflow run heavy-slot.yml … kind=python
target=drafts/t9_r4b_wrapper.py timeout_minutes=30` dispatch.
Until (i)–(iii), queue item 4 = blocked/not-dispatchable.

## Friction footer

- Trouble: swarm78 already priced this exactly ("spendable in
  substance, 4–5 fixes + fresh gate B"), yet one swarm later the
  card is byte-identical, gate B has re-closed, and the GHA queue
  item still reads dispatch-ready — audit findings are not landing
  as edits, so each swarm re-derives the same readiness answer.
- Rule: a dispatch audit's fixes get applied to the card (or
  explicitly rejected on the card) in the same integration turn
  that folds the audit; a queue item an audit marks
  not-dispatchable is relabelled blocked in that same turn. A card
  whose sha is unchanged since its audit is by definition not
  dispatch-ready, whatever the audit's verdict prose said.
- Expected effect: readiness becomes checkable by sha + gate
  reading alone; no slot spent pasting an unaudited-in-code snippet
  or dispatching mechanics the workflow cannot express.
- Guessed: nothing in pins/readings (author-measured above);
  pushed-head contents and workflow state taken from swarm78, not
  re-verified (git/dispatch out of scope); process snapshot does
  not prove the slot stays free until launch.
