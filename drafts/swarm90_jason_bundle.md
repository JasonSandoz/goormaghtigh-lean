# swarm90 10/10 — Jason decisions bundle (now, residual only)

Date: 2026-12-21 ~09:30 PST. Scope ONLY this file. NO Lean/git/heavy/
dispatch run by author; nothing committed/pushed/submitted. Heads/run
ids as labelled in drafts (not git-verified here). H2 OPEN ~81%
unconditional / ~55% LTS-submittable (rejudge30 judgement, unchanged;
no priced predicate paid since). Nothing solved/uploadable.

**One-line reply that takes every default below:**
`1:D2-cap900-now 2:shard-hold-till-D1 3:t15-defer+structural 4:push-per-unit`
Silence = same defaults, except item 1 does not dispatch and item 4
pushes nothing.

## Settled halves — removed, do not re-ask

- **D1 (t9 bnfcertify diag cap1800) is already dispatched**, run
  50854840015 @`6076f52e`, `R4C_AUTHORIZED=1`, inner 1900, after Jason
  09:11 PST "Ok so do it" as read by main (`status_0920_fold.py:28`,
  `swarm90_unknown_run.md`). In progress at 17:28Z check, inside cap,
  expiry ~17:42–17:44Z, no RESULT yet — identity ≠ outcome.
  Acceptance: artefact `slot.log` EXIT + GP
  `RESULT t9_certify mode=diag cert=...` verbatim. cert=1 ⇒
  delta_class=delta_unit=0 at t9 only (B=2 paid, GRH removed at t9;
  cond1=0 defect and every other field untouched). EXIT:124 ⇒ expiry
  is the finding, Phase reached recorded, **no cap3600 without a new
  Jason decision naming it**. cert=0 ⇒ STOP t9 delta, re-derive.
  One asymmetry for Jason to correct if wrong: STATUS 09:11 fold said
  cap1800 *and* t15 ceiling stayed Jason's unless main read the
  instruction as covering them; main read it as covering D1, not t15.
  If that reading was wrong, say so — it changes nothing about the
  running slot, but it must not become precedent for cap3600/t15.
- R4b t9 diag cap600 done: EXIT:124 at 77.87% Phase 1
  (37,131,307/47,685,028, ~771s Phase-1 floor, Phase 2 unpriced).
  Naming, to stop double-counting: **R4c = D1** (t9 cap1800, running),
  **R4d = D2** (t10 quotient, item 1). Older sheets' "R4c/e =
  3600–7200s t9 / C13 rerun" naming is retired; neither is authorised.
- Shard calibration PASS (50857142544 @`bdb2b27`, [2,200000),
  tested=18472, bad=0, spot_ok=1, 17.3s ≈0.94ms/tested — inside both
  gates ≤4.3ms parity / ≤1.0ms 4×-win, small-p only). 16-shard
  partition of [2,47,685,028] emitted. FB-doubling STABLE t9/t12.
  All delta_paid=0, GRH labels whole, delta_class≤2 open at t9/t12.
- t15 B diag done: EXIT:4 precision exhaustion at N=6200 ceiling
  (50850926820), pooled Lmax≥6306 censored > budget 6132, DISCARD,
  labels whole (GRH-conditional, cond1=1, s=kerDim=5, slack=7,
  Stage-1 subset-diag, not true-Ann, no cond2 claim). EXIT:4 is never
  a cond2 failure and authorises no rerun/higher N.
- Pushes have landed per-approval to labelled heads …`78f404a` →
  `6076f52e` → `2501fa6` → `bdb2b27` (STATUS headline still 09:11/
  `78f404a`, ~4 heads stale — fold debt, main's, not Jason's).
  Per-target parallel GHA concurrency and gate B+D stand.

## 1. D2 = R4d: t10 quotient certify — cap and timing

The slot: `T=10 MODE=quotient` via pushed `drafts/certify_one.gp`
(quotient mode already in the script; no new artefact needed),
`bnfcertify(bnf,1)`. Computed clgp trivial ⇒ cert=1 forces
delta_class=0 at t10 (class half; delta_unit=0 already proved) —
STRONG, feeds sigma, B=5. Smallest unattempted quotient field
(deg 19, log10|d_K|=35.48). Honest odds: cliff evidence says success
unlikely (certify success ≤25.9 at t8; t9 quotient expired @900,
C13 full+quotient @3600). This is cheap optionality, not an expected
close. EXIT:124 ⇒ quotient priced dead at deg≥19, not retried at
larger fields. cert=0 ⇒ STOP-and-rederive at t10.

- **(A) cap900 now, parallel to D1 (default ask):** one 15-min GHA
  slot, distinct target, no contention with D1. Pre-registered cap;
  a raise is priced only if the expiry log shows Phase-1 fraction
  >50% (otherwise the gap is not cap-bridgeable).
- **(B) cap1800 now:** doubles slot cost for headroom no measurement
  justifies — t10 Phase-1 fraction is unmeasured, and D1's Phase-2
  reading (due within the hour) is the evidence that would price it.
  Buys only insurance against a Phase-2-dominant expiry at 900.
- **(C) Hold until D1 reports, then decide cap:** saves nothing but
  sequencing purity (design said D2 after D1's *decision*, which has
  happened); costs wall-clock on a parallel runner that is idle for
  this target. Only worth it if Jason wants one certify slot ever.
- **(D) Refuse:** complete answer; delta route goes to paper checks
  (Route 3/5 kills) and BDDF, t10 stays GRH-conditional.

Default if silent: **(C) in effect** — no dispatch without the word;
cap900 is the priced ask when he speaks.

## 2. Shard union: 16 shards over [2, 47,685,028]

What it buys, exactly: Phase-1 completeness in parallel
(`phase1_shards_complete=1`) and bad-prime localisation (a shard
timeout = localised candidate range, not silent failure). What it
never buys: cert=1. Union complete ≠ certified — Phase 2
(units/relations) still owed, no Phase-2-only slot is designed, and
the t3 toy equivalence gate (custom loop vs `bnfcertify` quotient)
is still owed before production trust. delta_paid=0 in every shard
RESULT. Calibration rate is small-p; per-prime cost at large p is
unmeasured, so shard wall is priced as cap, not forecast: ideal
~48s/shard + bootstrap if GP loop matches C loop, calibration says
it does at p<200k, extrapolation is the risk.

- **(A) Hold until D1 RESULT (default):** if D1 cert=1, union is
  redundant — 16 slots saved. If D1 EXIT:124 in Phase 1, union is
  the priced next step (dispatch then, caps below). If D1 expires
  Phase-2-dominant, union does not help and must not be dispatched
  as a substitute. Cost: at most ~1h delay vs dispatching now.
- **(B) Dispatch now as insurance:** 16 parallel slots, cap300 each
  (calibration cap; distinct targets `delta_shard_t9_s00..s15.gp`,
  already emitted — dispatch needs them in the pushed tree, item 4).
  Wall ~minutes if calibration extrapolates; worst case 16×300s
  runner-time and localised timeouts. Buys Phase-1 answer independent
  of D1; still delta_paid=0, Phase 2 + equivalence gate owed.
- **(C) Kill shard route:** single-slot certify only; loses the
  bad-prime localiser and the only parallel Phase-1 form.

Default if silent: **(A)**. Emission authorises nothing; (B) needs
Jason's word plus the item-4 push.

## 3. t15 ceiling: raise N, structural, or defer

State: Np=ceil10(L32+83) ≥6390 and unpriced above — 6306 is a
censored lower bound at depth 2 of 4, d3/d4 increments unmeasured,
loss may grow with N, and per-rep L16/L32 are still untranscribed
(pooled 6306, rep attribution unrecorded; artefact owed, expires
2027-03-21). Transcription is free, main-owned, and gates any
honest ceiling price — it happens under every option, no decision
needed. Structural facts: addition toll dominates (59% share),
rep32 is a singleton class so per-class N/dedup cannot cut its loss;
scaled-coordinate addition and equilibrated solve are the loss cuts.

- **(A) Defer + structural (default):** t18 leapfrog / t16–t17 iso
  first, attack rep32 depth-2 deg_a=14 node at fixed ceiling.
  Cost: t15 cond2 stays open longest. No ceiling precedent set.
- **(B) Raise diag ceiling, named N (6500 or 7000), cap1800 frozen:**
  one diag slot, reps16,32, DISCARD. N=6390 prices only the censored
  node; 6500–7000 is a guess against possibly N-growing loss. Even
  EXIT:0 buys a measured L32 (then prod Np priced), not prod itself;
  EXIT:4 buys a new censoring point. Jason must name the N — main
  will not pick it under the 09:11 instruction (see asymmetry note).
- **(C) Raise straight to prod N:** not priced, not recommended —
  no measured L32 exists to price prod from; any N is a guess and a
  prod-shaped EXIT:4 wastes the larger slot. Listed only to close it.

Default if silent: **(A)**; no N>6200, no rerun, cap1800 unchanged.

## 4. Pushes: next units, per-unit approval

Standing rule unchanged: nothing committed/pushed/submitted without
Jason approval for that push; defaults and the 09:11 instruction are
not blanket push licence. GHA sees only pushed trees, so each
dispatchable artefact needs its push first; workflow file changes
need both branches and never land mid-flight between probe and slot.

Candidate units, cheapest first:

- **(a) md-only fold** (STATUS headline to current head + README/plan
  sync + OBLIGATIONS/agents.md): no dispatch surface, closes the
  4-head staleness. Do first, one approval.
- **(b) Shard files** (`delta_certify_shard.py` + `delta_shard_t9_*`):
  only if item 2(B) is chosen, or pre-positioned under 2(A) so a
  Phase-1-expiry branch dispatches without a push round-trip.
  D2 (item 1) needs no push — `certify_one.gp` quotient mode is
  already in the pushed tree as far as drafts record; main verifies
  sha at dispatch and stops if not.
- **(c) Everything else in flight** (Coleman validator tier, t9 bind,
  phi/theory artefacts): bundled only with sha-quoted manifest;
  split approvals keep blast radius small at the cost of round-trips.

Pricing: one bundled push = one approval, fastest unblock, largest
review surface; split (a)/(b)/(c) = three approvals, incremental
unblock. Default if silent: **nothing pushed** — desk/swarm work
continues, GHA queue stalls exactly at unpushed artefacts, and no
slot dispatches from local files.

## Ask order

Items 1 and 3 are the proactive asks (D2 cap/timing; t15 override
only if Jason rejects defer+structural). Item 2 triggers on D1's
RESULT (~17:44Z) unless Jason pre-authorises 2(B). Item 4(a) can be
approved in the same reply; 4(b) only with 2(B) or as pre-positioning.

FOLD: residual Jason bundle = (1) D2/R4d t10 quotient cap900-now
(default ask; cap1800 unjustified pre-D1-Phase-2, hold/refuse priced,
EXIT:124 kills quotient deg≥19), (2) shard union HOLD till D1 RESULT
50854840015 (cert=1 makes 16×cap300 redundant, Phase-1 expiry makes
it next, Phase-2 expiry makes it useless; union≠cert, Phase 2 +
t3 equivalence owed, delta_paid=0), (3) t15 defer+structural default
(Np≥6390 censored/unpriced, L16/L32 transcription free and gating,
raise only with Jason-named N 6500/7000 diag cap1800, prod raise
closed), (4) pushes per-unit sha-quoted (md fold first, shard files
only with 2B/pre-position, D2 needs no push); settled halves removed
(D1 cap1800 dispatched under 09:11 reading — asymmetry vs t15 flagged
for correction, R4b/shard-cal/FB/t15B done, heads to bdb2b27);
one-line default reply in header, silence = defaults minus dispatch/push.
Friction: D1/D2 vs R4c/R4d naming collided across sheets (R4c also =
3600–7200/C13 in older menu) and D1 was dispatched under a general
instruction whose scope STATUS itself left ambiguous — a bundle that
re-asked D1 or double-counted R4d would waste Jason's decision.
Rule: every decisions bundle opens with settled-halves-removed
(run ids/heads/instruction reading, ambiguities flagged for
correction), maps alias names to one slot each, and prices only
residuals with a silent-default and ask trigger. Measure: Jason's
reply needs no clarification round-trip; zero re-asked settled items.
