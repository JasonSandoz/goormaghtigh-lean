# t15 EXIT:4 fork — price the three options, no auto-rerun (swarm45 7/10)

Date: 2026-12-20. Scope: this file only. No Lean/git/CAS run by
author; nothing committed/pushed/submitted without Jason approval.
**This sheet authorises no run.** It prices the fork pre-registered
in `drafts/t15_diag_queue_exact.md` §4; whichever option is chosen
needs its own queue sheet + main/Jason decision recorded before
launch. No +60 ladder, no widened tolerance/trust floor, no
in-slot cap extension, under any option.

Labels with every t15 number: **GRH-conditional**
(certifyMode=0/certifyResult=0, certify unattempted), cond1=1 at
s=kerDim=5, kerSigmaDim=0, isoUsed=0, kerDimUpper=5, slack=7,
Stage-1/halving diag, not true-Ann; e=29, g=14, T=68, reps
4,8,12,16,20,24,28,32 (Branch A y≡0 mod 4). EXIT:4 is the trust
floor working — precision exhaustion, **never a cond2 failure**,
and no t15 cond2 claim exists.

## 0. Measured (retry1 log; attempt1 died silently, prices nothing)

`drafts/halving_t15_diag_v7_n3460_retry1_20261220.log`: START
14:16:52Z, N=3460 (budget 3392), cap1800/gp-timeout600,
**EXIT:4 at 409.6s** (START→mtime), no RESULT/export. FAIL halve
rep32 depth1 path=root/D0: input loss_from_N=2717
(min_abs_prec=743); deg_w=14=g half candidate min_abs_prec=−564
< T=68, **hidden loss 4024 > budget 3392** (queue §4 extraction:
max of NODE max 2717, embedded deg_w=g loss 4024 — NODE max
alone understates). Depth 0: all 8 reps halved+verified. Depth 1:
reps 8/24 (loss 1031) and 16 (2524) halved+verified; rep32
failed. Depths 2–4 unmeasured; **true Lmax ≥ 4024, censored** —
no downstream row inherits a number from it.

Loss by v₂(rep) class (exact within class, cf.
`drafts/halving_conditioning_survey.md`):

| v₂ class | reps | d0 half loss | d1 input loss | d1 half loss |
|---|---|---|---|---|
| 2 | 4,12,20,28 | 24 | 79 | terminal |
| 3 | 8,24 | 133 | 957 | 1031 |
| 4 | 16 | 244 | 1837 | 2524 |
| 5 | 32 | 355 | 2717 | **4024 hidden, FAIL** |

Slopes are affine to ±2 bits: d0 +≈110/v₂-step, d1 input
+878/+880/+880. This is systematic conditioning, t11-like
(t11 Lmax=3958) not t12/t14-like (1889/2426), and ≥1.55× the
sequential-rule forecast L̂≈2606 that priced N=3460. The 1.3×
anchor rule is falsified at its first out-of-sample curve;
t16–t18 table Ns are stale in the adverse direction.

**How much loss is still hiding?** Stage-aligned analogue
increment from d1-half loss to whole-tree Lmax (rep32):
t12 873→1889 (+1016), t14 1118→2426 (+1308), t11 2153→3958
(+1805). Absolute-increment transfer ⇒ t15 Lmax ≈ 5040–5829;
ratio transfer (×1.84–2.17) is worse. t15's d1 conditioning is
worse than all three analogues, so the low end is optimistic.
Any N whose budget (N−68) is under ~5800 is a gamble on the
increment, not a measurement plan. (Loss is N-invariant once N
clears it: t14 diag Lmax 2426 vs prod 2425.)

Wall anchors: t14 diag ≤694s @N2800 EXIT:0; >1800s cap-expired
@N6680; t14 prod ~681s @N2510. Queue-sheet scaling puts a full
t15 tree at N=5190 at ~1750–2400s. EXIT:4 rows price
time-to-abort only, never completion.

## 1. Option A — full tree at N≥5190, cap 1800s (the pre-registered floor)

N=5190 = ceil10(3/2·3460), budget 5122, headroom over hidden
4024 = **1098 bits** — less than the post-d1 increment on two of
three analogues (+1308 t14, +1805 t11). Wall ~1750–2400s
against cap 1800s: at/over cap before loss is even considered.
Doubly marginal: it can EXIT:4 on loss, EXIT:124 on wall, or
both races at once, and each failure is censored again.

Raising N inside cap1800 does not fix it: N=5900 (budget 5832,
covers the analogue Lmax range) wall-scales to ~2130–3080s off
the t14 anchor — a near-certain cap burn. **There is no N that
both covers the plausible Lmax range and fits cap1800 for a
full 8-rep × 2-stability-tree run.** That is the fork, stated
plainly.

Even the success branch is not the end: diag EXIT:0 measures
Lmax, then prod is priced Np=ceil10(68+Lmax+15) ≈ 5100–5900
with the same ~1750–3100s wall — a second cap decision, not
auto-queued (`drafts/t15_prod_queue_template.md`). Option A
commits Jason to that second decision with no new information
about wall.

Price: one main-held slot, expected burn 1800s (cap) with
success probability judgementally <50% at exactly 5190;
failure burns 750–1800s and returns a deeper censored loss.
Only rational if Jason simultaneously raises the cap
(e.g. 2700–3600s — his machine-commitment call, recorded in
the START header, never in-slot) **and** accepts N≥5900; that
is a different option from the one priced here and should be
named as such.

## 2. Option B — worst-reps-only diagnostic (measure Lmax, claim nothing)

Run reps **16,32 only** (v₂=4,5; rep32 is the binding node on
every completed curve, rep16 second) at high N, pre-registered
**diag-only: export discarded, no constancy/cond2 claim, no
Q-verifier PASS quoted**. This caveat is load-bearing: the
driver accepts any `--disk-reps` subset and computes constancy
only over reps actually run (`stoll_halving_v7.py` run_tree /
constancy_at_mod=disk_mod), so a subset export would wear a
mod-4 constancy label it did not earn. The START header and
queue sheet must say subset-diag-not-prod, and the export must
not enter any status quote. Calibration runs on reps[0]=16.

Price: reps 16+32 are 114/280 = 41% of NODEs on t11/t14 trees;
wall share judgementally 40–60% (worst reps are the deepest).
At N=5190: ~700–1450s, fits cap1800 — but budget 5122 may
still EXIT:4 on the post-d1 increment, returning a deeper
censored bound. At **N=6000–6200** (budget 5932–6132, covers
the full analogue Lmax range): ~880–1900s, mostly inside cap,
and success converts censored ≥4024 into a measured Lmax.
That measurement then prices the unavoidable full-tree/prod
cap decision exactly, instead of gambling a full slot on it.

What B does not do: produce a cond2 row, or solve the full
tree's cap problem. It buys information at ~half a slot and
defers the cap decision to where it is unavoidable. Failure
mode is cheap and informative (deeper hidden loss, still
censored, structural option becomes mandatory).

## 3. Option C — structural diagnosis (no CAS first; attack wall or loss)

Desk work, one swarm, zero CAS slots, can run while B is
queued. Three live sub-questions, in order of expected value:

1. **Wall structure (most promising).** Within-class reps have
   identical losses and identical pairing vectors in the t15
   log (4≡12≡20≡28, 8≡24), as on t11/t12/t14. If Y/constancy
   only needs one computed rep per v₂ class plus a cheap
   per-rep verification, unique-class reps {4,8,16,32} are
   178/280 = 64% of NODEs — ~36% wall saving, which is
   roughly the cap overrun. Alternatively split the two
   stability trees (or rep classes) across separately capped
   slots with checkpointed assembly
   (`drafts/stoll_checkpoint_design.md` precedent). Either
   needs a soundness audit first (why are class reps
   identical — theorem or accident?), then a driver patch,
   self-test, toy/calib rerun on the new pin. Risk: patch
   invalidates pin continuity; contained if used for t15+
   only and re-verified, never retro-applied to landed rows.
2. **Loss structure.** Affine v₂ slopes (+110 d0, +880 d1)
   say the rep32 subdisk (y≡0 mod 32, v₂≥5) is intrinsically
   ill-conditioned near the degree drop in the FAIL
   diagnostics (deg_w=13 remainder vals 44–65). Subdividing
   the disk makes v₂ larger, i.e. worse. Open: different D0
   representative / sqrt-sign / Mumford rescaling that cuts
   the slope — testable cheaply at d0/d1 on rep32 only
   *after* the desk audit says what invariant would change.
   Prior is low: slope structure is identical in shape on
   every curve measured; only its size varies.
3. **Park t15.** Spend the serial slot on curves whose N
   already fits cap (t11 prod lane, t16–t18 repriced) and
   return to t15 with B's Lmax + C1's wall fix. Cost: t15
   stays open and t16–t18 pricing inherits the falsified
   anchor until repriced from their own diags.

Price: swarm time only for the audit; driver patch + selftest
is a further Jason/main decision if C1 survives audit. No
machine commitment, no cap decision needed to start.

## 4. Recommendation (for Jason/main to override)

**B at N=6000–6200 (reps 16,32, diag-only) + C desk audit in
parallel; defer A.** A at 5190/cap1800 is the worst of both:
full-slot burn, <50% success, censored on failure, and a
second identical cap decision on success. B measures the one
number (Lmax) every later decision needs, inside the existing
cap; C1 is the only route that makes the eventual full tree
fit cap1800 without a cap raise. If Jason prefers one-shot
completion over information, the honest form is A′: N≥5900
**and** cap 2700–3600s, named as a cap raise, with prod
expected to need the same again.

## 5. Jason decision points

1. **Cap:** hold 1800s (⇒ B+C, full tree later) or raise to
   2700–3600s for t15 diag+prod (⇒ A′ available)? Any raise
   is recorded pre-launch, never in-slot.
2. **Subset diag:** accept reps-16,32-only at N=6000–6200
   with export discarded / no claim, purely to measure Lmax?
3. **Driver work:** authorise the C1 audit, and if it passes,
   a class-dedup or split-tree patch + selftest + toy/calib
   rerun on new pins (t15+ only)?
4. **Ordering:** park t15 behind t11-prod / t16–t18 reprice
   while B/C run, or keep t15 at the head of the serial lane?
5. **N ceiling:** is there an N above which t15 halving is
   abandoned for the Coleman p=11 backup / other route,
   rather than chased? (Analogue range says decide before
   B returns, not after.)

## Friction footer

- Slowed by: the fork was pre-registered in one §4 bullet
  (queue sheet) with no priced sub-options, so wall/loss
  arithmetic had to be rebuilt from three analogue logs;
  stage-aligned loss comparison (d1-half → Lmax) is nowhere
  tabulated — NODE-max tables invite the wrong comparator.
- Guessed: analogue increment transfer (5040–5829), subset
  wall share 40–60%, A success <50% — all judgement, labelled
  as such; measured facts are §0 only.
- Rule that would help: every diag queue sheet pre-registers
  its EXIT:4 fork with the analogue post-failure-depth
  increment range and subset-diag price, so the fork sheet is
  an update, not a rebuild; and driver exports record
  reps-actually-run in the RESULT line so a subset export can
  never wear a full-disk constancy label unnoticed.
