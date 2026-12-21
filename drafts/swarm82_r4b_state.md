# swarm82 7/10 — R4b state (2026-12-21 ~08:56 PST)

Scope ONLY this file. NO Lean/git/heavy/dispatch by author.
Sources: card + `swarm80_r4b_card_fix.md` + `swarm81_r4b_next.md`
+ `build_status_fold_0855.md` (GHA run state, not re-queried)
+ author `sha256sum` / `/proc/meminfo` below.

## Launch readiness one-liner

**DO NOT launch R4b locally: card fixes a–e still unapplied
(sha unmoved), gate B failing, and R4b is already running on
GHA (run 50850919084 per build_status_fold_0855) — a local
launch would be an unsafe duplicate; readiness = wait for that
run's acceptance bundle, R4d held until it reports.**

## Card sha now — fixes applied? NO

- `drafts/t9_r4b_launch_exact.md` sha256
  `0e4d253b31b9e6c120bd6e873cfe5d849fc96fb9de4ae95448a7d88e800a42b6`
  (5189 B, author-recomputed 16:55–16:56Z) — byte-identical to
  swarm78 audit / 79 readiness / 80 fix sheet / 81 next sheet.
  Fifth consecutive swarm with sha unmoved.
- Fixes a–e (`swarm80_r4b_card_fix.md` §F + §e) **not applied**,
  verified on-card: literal `memGate=pass(>=1024Mi,>=512Mi)`
  header still present (a), no fresh-log existence abort /
  `set -C` (b), truncated eyeball pin `ed07a4fe…49df8` (c),
  no INT/TERM trap (d), old "Pays no field alone / δ_class
  half paid" reading (e). Pasting as-is can launch below gate
  while forging a pass header and truncating a log.
- Script pin itself is sound: `drafts/certify_one.gp` sha256
  `ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8`
  (author-recomputed, matches card's truncated form).
- Fresh local log `drafts/pari_20261221_t9_certify_diag2.log`
  absent (name unconsumed; no local attempt made).

## Gate B reading (local lane)

Gate B+D: MemAvailable ≥1,048,576 kB (1024 MiB) AND
SwapFree ≥524,288 kB (512 MiB), launch-minute, never lowered.

| reading (UTC) | MemAvailable | SwapFree | verdict |
|---|---|---|---|
| 16:55:56Z | 312,044 kB (~305 MiB) ✗ | 806,292 kB ✓ | FAIL |
| 16:56:14Z | 597,852 kB (~584 MiB) ✗ | 790,492 kB ✓ | FAIL |
| 16:56:40Z | 459,964 kB (~449 MiB) ✗ | 795,244 kB ✓ | FAIL |

MemAvailable oscillates ~300–600 MiB (balloon-held VM), short
~440–720 MiB every reading; SwapFree passes throughout.
No stale passing reading licenses a local launch.

## Gates now (in order)

1. **GHA R4b report (live gate).** Run 50850919084
   `kind=gp target=drafts/certify_one.gp env="T=9 MODE=diag"
   inner_timeout_seconds=600` (build_status_fold_0855; author
   did not re-query — main confirms status). Cap600 frozen,
   diagnostic only, no auto-escalate, R4c/e unauthorised.
2. **Acceptance bundle, same slot, never RESULT alone:**
   run id + banked slot.log (EXIT, elapsed, peak RSS, head sha)
   + RESULT/verifier greps + passing-p rate vs 2026-12-19
   baseline 12,502,027/47,685,028 = 26.22% (~2,289s Phase-1
   linear floor, pricing floor not prediction). Missing
   RESULT = failure even on EXIT:0; EXIT:124 = recorded
   timeout, t9 stays GRH-conditional. cert=1 reading is
   pre-registered in swarm80 §e (full bnfcertify ⇒ δ=0 on
   main's same-turn fold; label unchanged until that fold;
   t9 slack B=2, cond1 defect untouched either way).
3. **R4d held** until R4b reports (Jason defaults
   `1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3`); authorization for
   R4b itself stands, no new Jason pick needed.
4. **Local lane only if GHA route fails/is voided:** first
   apply swarm80 §F+§e as one consolidated edit (card sha
   must change, audit cited on-card; `bash -n`/`sh -n` the
   snippet), then fresh gate-B pass at launch minute +
   exclusivity re-confirm (one heavy at a time, R4b before
   t15 B locally). Until then local card is not paste-safe.
5. **No duplicate spend:** do not re-dispatch R4b on either
   lane while 50850919084 is live/unfolded; a finishing slot
   never auto-launches a successor — re-read gate/queue.

FOLD: R4b card sha still 0e4d253b…a42b6 (fixes a–e unapplied, 5th swarm), gate B FAIL (MemAvailable 312–598k kB <1,048,576 across 16:55–16:56Z, SwapFree pass), local launch NOT ready and must not duplicate GHA run 50850919084 already running cap600 diag; gates = that run's acceptance bundle → R4d unhold decision, local fallback only after §F card fix + fresh gate-B pass.

## Friction footer

- Trouble: swarm81's rule ("if card sha equals audited sha,
  write no new readiness verdict, only sha + gate reading")
  was itself overtaken within minutes by a venue change —
  R4b dispatched to GHA while the local card stayed unsafe —
  so a pure sha+gate line would now mislead (implies R4b
  unlaunched). Venue moves invalidate readiness sheets
  faster than audits do.
- Rule: every R4b/queue sheet opens with venue + live run id
  (or "none") before card/gate state; if a slot is live on
  another lane, the sheet's verdict is "wait + acceptance
  bundle", and local-card fixes are demoted to fallback-only
  (apply only if that run voids). Main either applies §F in
  the fold turn or records "fallback-only, unapplied" on-card
  so swarm83 does not re-audit a–e a sixth time.
- Expected effect: no duplicate cap600 spend, no sixth
  readiness re-derivation; next R4b artefact is a log bundle.
- Guessed: GHA run 50850919084 state taken from
  build_status_fold_0855 (~08:55 PST), not re-queried
  (no git/dispatch scope); if it has since finished, gate 1
  collapses to gate 2 unchanged. Pins/readings author-measured.
