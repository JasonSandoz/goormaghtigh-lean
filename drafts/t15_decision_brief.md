# t15 decision brief — Jason fork (swarm50 4/10, 2026-12-20)

**Ask:** pick a fork below. Nothing here authorises a run; the
chosen option still needs its queue sheet + recorded decision
before launch. No commit/push/submit without Jason approval.

## Where t15 stands (measured)

Labels on every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, **not true-Ann, no t15 cond2 claim exists**.
e=29, g=14, T=68, reps 4,8,12,16,20,24,28,32 (y≡0 mod 4).

Full-tree diag N=3460 (budget 3392), cap1800: **EXIT:4 at 409.6s**,
rep32 depth1 hidden loss **4024 > 3392**; true Lmax ≥4024,
censored (depths 2–4 unmeasured). EXIT:4 = trust floor /
precision exhaustion, **never a cond2 failure**. Loss is affine
in v₂(rep) (+≈110/step at d0, +≈880/step d1 input): systematic
conditioning, t11-like (Lmax 3958), not t12/t14-like (1889/2426).
Analogue post-d1 increments (t12 +1016, t14 +1308, t11 +1805)
put plausible Lmax ≈5040–5829 — transfer judgement, one-sided
tail; structural sheet warns the slope shape may make even that
optimistic. Source: `drafts/t15_exit4_fork.md` §0.

**The fork in one line:** no N both covers the plausible Lmax
range and fits cap1800s for a full 8-rep × 2-stability-tree run.

## Options

| # | Option | Price | Gets | Risk |
|---|---|---|---|---|
| A | Full tree N=5190, cap1800 (pre-registered floor) | ~1750–2400s wall vs cap; budget 5122, headroom 1098 < post-d1 increment on 2/3 analogues | Lmax if it finishes; then prod N≈5100–5900, same wall — a **second** cap decision | <50% success (judgement); EXIT:4 and/or EXIT:124, censored again |
| A′ | Full tree N≥5900 **+ cap raise 2700–3600s** | wall ~2130–3080s; prod expected to need the same again | One-shot path to diag+prod | Machine commitment; raise recorded pre-launch, never in-slot |
| B | **Worst-reps diag: reps 16,32 only, N=6200, cap1800** (design launch-exact: `drafts/t15_worst_reps_design.md`) | ~880–1900s, mostly inside cap; budget 6132 covers analogue range | Measured Lmax → prices full-tree/prod cap decision exactly | No cond2 row; export **discarded**, no constancy claim/verifier quote (subset export would wear an unearned mod-4 label); calib at y0=16 is a new gate |
| C | Structural desk audit, no CAS (parallel with B) | swarm time only | C1 class-dedup {4,8,16,32} = 64% of NODEs (~36% wall saving ≈ cap overrun) or split-tree checkpointing; per-class precision allocation; loss-structure options O1–O7 (`drafts/t15_structural_diag.md`) | Dedup needs soundness audit (theorem or accident?) before any driver patch; patch = new pins + toy/calib rerun, t15+ only, never retro-applied |
| D | Park t15 | serial slot to t11-prod lane / t16–t18 reprice | Progress elsewhere | t15 stays open; t16–t18 Ns stale (1.3× anchor falsified at t15) until repriced from own diags |

## Recommendation (override freely)

**B + C in parallel, hold cap1800, defer A.** B buys the one
number every later decision needs at ~half a slot inside the
existing cap; its failure mode is cheap and informative (deeper
censored loss ⇒ structural route mandatory). C1 is the only
route that makes the eventual full tree fit cap1800 without a
raise. A at 5190/1800 is worst-of-both. If one-shot completion
beats information, choose A′ knowingly as a cap raise, not A.

## Decisions needed from Jason

1. [ ] Cap: hold 1800s (⇒ B+C) or raise to 2700–3600s (⇒ A′)?
2. [ ] Subset diag B (reps 16,32, N=6200, export discarded,
       no claim) — accept?
3. [ ] C1 audit authorised? If it passes, driver patch +
       selftest + toy/calib on new pins (t15+ only)?
4. [ ] Ordering: t15 head of serial lane, or parked behind
       t11-prod / t16–t18 reprice while B/C run?
5. [ ] N ceiling: above what N is t15 halving abandoned for
       Coleman p=11 backup / other route? (Decide before B
       returns, not after.)

Guardrails under any option: no +60 ladder, no widened
tolerance/trust floor, no in-slot cap extension, no auto-rerun.

## Friction footer

- Slowed by: fork/structural/worst-reps sheets total ~900 lines
  with overlapping recommendations (structural sheet's T1-first
  sequencing vs fork's B-first) — brief had to reconcile, and
  the tension is flagged only implicitly above via the
  Lmax-range caveat.
- Guessed: nothing new; all numbers inherited labelled
  measured vs judgement from fork §0/§5. Wall/success figures
  are judgement, not measurements.
- Rule that would help: every fork sheet ends with a ≤15-line
  decision box (options, price, ask) so a brief is a copy, not
  a re-derivation; and when a later sheet supersedes a fork
  recommendation, it says so in its first section.
