# swarm81 6/10 — R4b next-eligible slot readiness after GHA fold

Scope: ONLY this file. NO Lean/git/heavy CAS/dispatch run by author.
Checked 2026-12-21 ~08:51 PST against `drafts/swarm80_gha_new_runs.md`,
`drafts/swarm80_r4b_card_fix.md`, `drafts/swarm79_queue.md`,
`drafts/swarm79_r4b_ready.md`, card + pins + `/proc/meminfo`
(author-measured below). Nothing committed/pushed/submitted.

## Verdict: next eligible, NOT launchable — two desk gates + gate B

R4b (t9 `MODE=diag`, cap600, LOCAL main-held) is the next eligible
heavy slot after the GHA events fold — swarm79 slot 1 (t3) is spent
on its disc-mismatch branch and the paircheck precondition has its
RESULT in — but it must not launch this minute, for three
independent reasons, in the order main can close them:

1. **GHA fold not yet landed** (desk work, closable below gate).
   `swarm80_gha_new_runs.md` identifies: paircheck run
   50848701579 PASS-shaped (EXIT:0, exact RESULT, headSha
   `832c958e58fd7d58674bfa9cc044cea94506be76`, not the expected
   `68807b0`); t3 run 50848709075 EXIT:0 but `disc_ok=0`
   (disc 89424 vs 1430784) = slot-1 kill branch, no G2 insert;
   run 50847253259 = kind=lean, Run slot failed ~277s, Upload log
   skipped, 0 artifacts, still in_progress at that check, target
   unrecoverable from API. Until main folds these (checklist §A),
   slot-free is unproven and the one-heavy-at-a-time lane is not
   demonstrably clear — the two gp runs already ran concurrently
   with each other and with 50847253259.
2. **Card fixes a–e still unapplied** (desk work, closable below
   gate). Card `drafts/t9_r4b_launch_exact.md` sha256
   `0e4d253b31b9e6c120bd6e873cfe5d849fc96fb9de4ae95448a7d88e800a42b6`
   author-recomputed — byte-identical to the swarm78-audited
   version, fourth consecutive swarm (78 audit → 79 readiness →
   80 exact-edit sheet → 81 this sheet) with the sha unmoved.
   Pasting it as-is can still launch below gate while writing a
   literal `memGate=pass…` header, truncate an existing log, and
   eyeball-only the script pin. Exact edits are already specified:
   `swarm80_r4b_card_fix.md` §F consolidated block (a–d) + §e prose;
   main applies that, not a re-derivation.
3. **Gate B failing.** Brief reading ~401 MiB MemAvailable;
   author re-read at writing: MemAvailable 271,248 kB (~265 MiB)
   **< 1024 MiB ✗** (short ~759 MiB); SwapFree 857,072 kB
   (~837 MiB) ≥ 512 MiB ✓. Either reading fails; thresholds are
   never lowered in-slot, and no stale passing reading (swarm78
   ~1693 MiB) licenses a launch. Gate B is launch-minute by design.

Authorization is NOT a remaining gate: Jason defaults 2026-12-21
`1:R4b 2:defer 3:B+C 4:B+D 5:hold-R3` already authorize the local
run (diagnostic only, R4d held until R4b reports, R4c/e
unauthorized, no auto-escalation, differing-discipline condition
met per swarm78 §2 / swarm79). No new Jason pick is needed locally.
GHA lane remains NOT dispatchable and is not the fallback for a
closed gate B: no `drafts/t9_r4b_wrapper.py` (author-checked
absent), workflow cannot pass `T=9 MODE=diag` env or enforce
cap600, push would need fresh Jason approval; a runner rate does
not answer the card's local-contention question anyway. Queue
item 4 form stays blocked, never dispatched as written.

Already satisfied (do not re-litigate): script pin
`drafts/certify_one.gp` sha256
`ed07a4fea721608df320d55e592ce222283a21472e1f3232ca6bb16d6fb49df8`
author-recomputed, matches card; fresh log
`drafts/pari_20261221_t9_certify_diag2.log` absent (name free, and
a below-gate abort under §F does not consume it); no
`gp`/`sage`/`lean`/`lake` process visible locally at writing
(snapshot only — re-confirm at launch minute, and GHA slot-free is
checklist §A.4, not this snapshot).

## Exact launch checklist (main only, in order; stop at first ✗)

### A. Fold the GHA events first (light/desk; no gate B needed)

1. [ ] Dispatch records written for all three runs (run id / kind /
   target / headSha / cap), incl. what head `832c958…` contains
   and by whose approval it was pushed; timeout_minutes inputs
   recorded from dispatcher, not reconstructed from `gh run view`.
2. [ ] Paircheck: 50848701579 named authoritative, 50846501482
   named superseded/void (never quote its EXIT:0); run script
   sha256 verified vs pin or successor pin; `slot.log` banked
   fresh-dated; verifier run same slot; fold STATUS → plan →
   README → OBLIGATIONS → agents.md same turn, labels whole
   (v3 + GRH-conditional + kerDim 4/threshold 6/slack 2 +
   kerDimUpper=4 + s=4=kerDim + cond1=0/kerSigmaDim=1 + isoUsed=0
   + depUsed=0 + clgp order 2 + verifier PASS; pays σ pairing
   values only — no cond1→1, no GRH drop, no halving/cond2,
   H2 OPEN, % unchanged). If `832c958…` carries the paircheck
   fix, §0.3 push question + conditional rerun insert are
   discharged — do not re-dispatch.
3. [ ] t3: 50848709075 folded as spent disc-mismatch branch
   (`disc_ok=0` in every sentence quoting clgp_order=1 /
   fu_count=2 / n2=1; bnfinit GRH-rigorous until certify); log
   banked as `pari_20261219_t3_field_probe1.log` (absent at
   swarm80 check; never overwrite); manual zk/fu judgements
   written; NO G2 insert; next t3 step is a fresh sheet
   explaining disc 89424 vs 1430784 (×16), not a re-run.
4. [ ] 50847253259: target identified from dispatcher record;
   folded VOID/failed lean slot, no artifact, EXIT/RESULT
   unrecoverable beyond step timings; upload `if: always()`
   fix noted as owed in pushed workflow before any further GHA
   lean slot. **Slot-free verified**: `gh run list` shows zero
   in_progress/queued heavy-slot runs at that minute (the
   per-kind+target concurrency group serializes nothing).
5. [ ] Concurrency breach (three heavy runs live at once)
   recorded in the fold with the swarm80 rule: dispatch record
   in the same command sequence as dispatch; slot-free listing
   at dispatch minute is the only guard.

### B. Apply card fixes a–e (desk; no gate B needed)

6. [ ] Apply `swarm80_r4b_card_fix.md` §F as ONE consolidated
   replacement of card lines 52–64 (a: gate enforced in code,
   actual readings logged, below-gate abort creates no log;
   b: fresh-log existence abort + `set -C`; c: full-sha pin
   abort before gate read/log creation; d: INT/TERM trap,
   exactly one EXIT line, subshell, `exit "$RC"`) plus §e prose
   (lines 13–14, 87–91: cert=1 pre-registered reading). Do not
   apply a–d as four sequential patches to overlapping lines.
7. [ ] Verify: card sha256 has CHANGED from `0e4d253b…a42b6`
   and the audit is cited on-card; extracted snippet passes
   `bash -n` and `sh -n`; authorization / cap600 / command /
   acceptance bundle otherwise unchanged. If main instead
   rejects any of a–e, rejection is recorded on-card — silent
   non-application is what produced swarms 79–81.

### C. Launch minute (only when A + B done and gate B passes)

8. [ ] Exclusivity re-confirm: main-held, one heavy CAS at a
   time across lanes (local + GHA + Lean same lane), R4b before
   t15 B, no live `gp`/`sage`/`lean`/`lake`, zero in_progress
   heavy-slot runs. A finishing slot never auto-launches R4b;
   this checklist is re-read after the fold.
9. [ ] Gate B fresh snapshot, both values from one
   `/proc/meminfo` pass: MemAvailable ≥ 1,048,576 kB **and**
   SwapFree ≥ 524,288 kB. Below either: record the readings,
   do not launch, log name stays unconsumed, wait for a
   deflation window and re-read — never launch on the ~401 MiB
   brief reading, this sheet's ~265 MiB, or any older pass.
10. [ ] Launch exactly the §F block (Sage-env `gp` via PATH):
    `T=9 MODE=diag /usr/bin/time -v timeout 600 gp -q drafts/certify_one.gp`
    into fresh `drafts/pari_20261221_t9_certify_diag2.log`,
    cap600 binding, no extension/escalation/parisize change.
11. [ ] Same-slot acceptance bundle (never RESULT alone): gate
    line with actual readings + `script_sha256` + start, EXIT
    line (exactly one), log-as-export + its sha256, peak RSS
    (`Maximum resident`), last passing-p + count, verifier
    greps, rate recomputed vs 2026-12-19 baseline
    (12,502,027 / 47,685,028 = 26.22%, ~2,289s Phase-1 linear
    floor — pricing floor, not prediction).
12. [ ] Reading per pre-registered §e: cert=1 + verifier bundle
    ⇒ main folds t9 δ=0 (class + units, full `bnfcertify`) into
    STATUS/plan/README/OBLIGATIONS/status sheet same turn;
    until that fold t9 stays quoted GRH-labelled (t9 slack B=2,
    cond1/σ repair owed regardless; cond1 defect untouched
    either way). Expiry EXIT:124 ⇒ recorded timeout, t9 stays
    GRH-conditional, rate/RSS price the next ask, R4d stays
    held until R4b reports. Then re-read gate/queue before any
    successor slot (t15 B next in defaults order).

Forbidden forms, restated once: pasting the pre-fix snippet;
lowering gate B or launching on a stale reading; cap extension
or same-shape blind rerun; R4d before R4b reports; GHA item-4
dispatch; running R4b concurrently with any heavy slot to
"use" a gate window; quoting paircheck/t3 numbers before §A.

## While gate B is closed (what "next eligible" buys now)

§A and §B are both desk work and neither needs gate B — closing
them during the closed window is the whole point of eligibility:
when MemAvailable next crosses 1024 MiB, launch is checklist
§C.8–9 (two re-reads) + paste, not another audit cycle. Light
swarm work continues alongside; no successor heavy slot jumps
R4b except by recorded re-sequencing (R4b-before-t15-B order is
fixed; a GHA slot that is genuinely dispatch-ready may be
re-sequenced ahead only with that decision recorded in the fold,
one heavy job either way).

FOLD: R4b is next eligible heavy slot post-GHA-events (t3 spent disc_ok=0, paircheck RESULT in at 832c958) but NOT launchable: GHA fold (§A) + card fixes a–e (§B, card sha still 0e4d253b…a42b6) are desk-closable now, gate B failing (~401 MiB brief / 271,248 kB author re-read < 1024 MiB, SwapFree pass) gates §C launch; authorization stands, GHA lane blocked, cap600/R4d-held unchanged.

## Friction footer

- Trouble: fourth consecutive swarm re-deriving R4b readiness
  because neither the card sha nor the queue state moved between
  audits, while gate B oscillated through at least one passing
  window (swarm78 ~1693 MiB) that no launch could use — the
  fixes were specified but unapplied, so eligibility never
  converted to a spendable slot.
- Rule (restated with trigger): the integration turn that folds
  a dispatch audit applies its card fixes (card sha changes,
  audit cited on-card) or records rejection on-card, in that
  same turn, gate B or no gate B — desk gates close during
  closed-gate windows so a passing window is spent launching,
  not auditing. If card sha equals the audited sha at next
  swarm, that swarm writes no new R4b readiness verdict, only
  the one-line sha + gate reading.
- Expected effect: next gate-B window is consumed by the cap600
  run itself; readiness checks collapse to `sha256sum` + one
  `/proc/meminfo` read + slot-free listing.
- Guessed: nothing in pins/readings (author-measured above);
  GHA run states taken from `swarm80_gha_new_runs.md` (~16:46Z
  check), not re-queried — 50847253259 may have completed since,
  which §A.4 re-verifies; ~401 MiB brief reading vs 271,248 kB
  author re-read both fail gate B, so the verdict does not
  depend on which is fresher.
