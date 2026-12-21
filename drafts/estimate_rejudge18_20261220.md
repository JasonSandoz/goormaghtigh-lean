# H2 estimate re-judge 18 — 2026-12-20 (swarm43 9/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge17_20261220.md`
at **~83% unconditional (78–87%) / ~55% LTS-submittable
(50–60%)**, scored ~83.0/~55.5, which pre-registered (§6):
up — t14 prod retry1 (or further retry, same N=2510/caps,
amended loss gate) EXIT:0 verifier ok=1 Y-equal (+~0.5
diag-to-prod conversion at s=6, GRH label attached; no clawback
of §3's −0.5 restart-cadence charge, no speed premium);
down — t14 prod retry silent death or attempt1 cause confirmed
runtime restart (−~0.5, completing §3's clause), third main-held
silent death within ~hours (−~0.75), t14 prod EXIT:4 / constancy
split / Y mismatch under amended gate (−~0.75). This sheet
prices the one landing since: **t14 prod retry1 landed clean,
exactly on the pre-registered predicate.** No t11-prod, veto,
t15-diag, iso, GRH-removal, Coleman, theory, or assembly landing
counted; nothing else since rejudge17 is priced here.

## Headline

- **~83% unconditional** (range 78–87%), scored ~83.5
  (83.5 headlines ~83% under the ledger's .5-rounds-down
  convention, cf. 82.5→~82% at rejudge12/15 and 55.5→~55% at
  rejudge17; arithmetic, not signal).
- **~56% LTS-submittable** (range 50–60%), scored ~56.0.

Net +~0.5/+~0.5 on 83.0/55.5, single priced part (§1). Ranges
unchanged on both: the landing retires the t14-prod branches
(amended-gate prod failure, Y mismatch, retry death completing
the restart clause) but touches none of the caps holding the
ceiling (GRH removal, theory, Coleman, t9) and none of the
left-tail drivers (restart cadence, rollout volume) — a clean
run does not retire restart risk (rejudge14/16/17 rule, held
here). Against the rejudge12 baseline (82.5/55.0) the t12+t14
saga now nets +1.0 scored unconditional / +1.0 LTS: two s≥6
curves at claimed prod rung, paid for with one 1800s cap-hit,
two silent deaths, and one exact-loss-gate amendment.

## 1. t14 prod landing: pre-registered +~0.5 fires in full

Landed: `drafts/halving_t14_prod_v7_n2510_retry1_20261220.log`,
START 13:56:41Z IN-RUN main-held, N=2510 cap1800 gp-timeout600,
amended loss gate in header
(`loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-minprec>=64-Yequal`),
same pinned driver/helper/Selmer shas as diag and attempt1,
wall ~681s to main NOTE 14:08Z:

```
RESULT stoll_q t=14 s=6 cond2=1 tag=q_computed depth=4 |Y|=4 N=2510/2520 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
LOSSCHECK per_depth={0:134, 1:1117, 2:1891, 3:2420, 4:2425} Lmax=2425 vs diag 2426, minprec=95>=64, Y_equal=True acceptance overall True excluded=[]
GATES result=cond2_1 loss_benign=1 verifier=ok1 claim=quotable_benign_tolerance GRH=1 Stage1-not-trueAnn H2-open
RESULT stoll_q_verifier t=14 s=6 rankSigma=6 cond2=1 claimed=1 excluded=0 consistent=1 ok=1
VERIFY_EXIT:0
```

(export `drafts/stoll_q_t14_export.json`, verifier log
`drafts/stoll_q_t14_prod_v7_verify_20261220.log`.) Every element
of the rejudge17 §6 predicate holds as written — same N/caps,
amended gate, EXIT:0, verifier ok=1, Y-equal — so this is the
first clean clause fire in three sheets, no predicate-not-token
judgement call needed. Full +0.5, both ledgers: a second claimed
prod rung at s≥6 (t12 s=7, t14 s=6) with GRH label attached,
and specifically the first prod landing *under the amended
benign-tolerance gate*, which is what §1 of rejudge17 licensed
but had not yet seen exercised end-to-end. The loss numbers
corroborate the amendment's mechanism rather than merely
passing it: prod Lmax=2425 vs diag 2426, Δ=−1, inside the
pre-registered expected shift ∈ [−10,0] and the t12 signature
(prod ≤ diag, small negative); per-depth deltas {0, −1, −1, −1,
−1} — no depth exceeds diag. minprec=95 ≥ T=64 with 31 bits to
spare. Disqualifiers in-sentence: GRH=1, Stage-1/halving not
true-Ann, isoUsed=0, halve acceptance driver-trust. This closes
neither Branch A nor H2; "t14 cond2 PASS (prod, GRH-conditional,
Stage-1)" is now quotable in the gate's exact wording, nothing
stronger.

Explicitly not credited, per §6 as written:

- **No clawback of rejudge17 §3's −0.5.** Retry1 surviving
  ~11.4 min main-held is one clean slot; the cadence evidence
  (t12 restart ~12:29Z, t14 attempt1 death 13:53Z) stands, and
  only checkpoint/resume or a restart-surviving launch mode
  claws restart charges back (+0.25 clause carried to §4).
  The armed remainder (−0.5 if attempt1's cause is confirmed
  runtime restart) also stays armed: a clean retry neither
  confirms nor refutes the cause, which remains header-hedge
  grade. Both directions held, not just the favourable one.
- **No speed premium — and no speed charge either.** §6 priced
  the conversion, not the clock, and pre-empted a premium.
  For the record the clock was not fast: ~681s at N=2510,
  against rejudge17's "~5-minute slot by the t12 prod anchor"
  expectation and essentially equal to the N=2800 diag's
  ~11.5 min. Charging a penalty §6 did not register would be
  the mirror image of the token-pricing rejudge17 refused;
  the correct handling is to carry the corrected slot-cost
  anchor into §4's t15 pricing and the friction footer, where
  it reprices future slots, not this landing.

## 2. Down-clauses: none fired, two retired, one still armed

- Retry silent death (−0.5 completing §3): **retired unfired**
  for t14 prod specifically; the generic third-death clause
  (−0.75) remains live for the rollout.
- EXIT:4 / constancy split / Y mismatch under amended gate
  (−0.75, would have impeached the gate): **retired unfired**,
  and the gate is now exercised-clean once, which is the
  substance behind §1's full payment rather than a split.
- Attempt1 cause confirmed runtime restart (−0.5 remainder):
  **still armed**, unchanged by this landing (see §1).

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked, priced,
   unexecuted.
2. **Cond2 rollout completion + veto + restart cadence.** The
   lane is now twice-traversed end-to-end at s≥6 under the
   amended gate, so mathematical traversability is no longer
   the question at these sizes; what binds is volume × death
   probability × slot cost — t11 prod, diag+prod at
   t15–t18/C13/C19, each slot restart-exposed, no resume, and
   prod slots now measured ~11 min at N≈2500 rather than the
   ~5 min assumed when the rollout was first priced. Thinner
   on mathematics, thicker on operations than at rejudge17,
   again.
3. **Cond1 hazard.** Residual: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4. t12/t14 GRH=1 prod landings do not move it.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~56%, not ~83%.

## 4. Next estimate moves (pre-registered)

Up: t15 diag (repriced N=3460 per
`drafts/next_slots_after_t14diag.md`, main-held, amended-gate
headers) EXIT:0 finite Lmax verifier ok=1 (+~0.5, +~0.25 more
if Lmax ≤ t14-anchored forecast minus 500; slot-cost anchor for
judging waste is now ~11 min at N≈2500, scaling up, not ~5);
t11 prod EXIT:0 verifier PASS under amended gate (+~0.75–1);
veto lift taken (+~0.25); checkpoint/resume or
restart-surviving launch mode proven (+~0.25, only this claws
back restart charges, in part); t16/t17 iso discharge (+0.25
each); t9 pair-check B PASS (small), D1 hit (+~2–3); any
δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one discharged.
Down: attempt1 cause confirmed runtime restart (−~0.5,
completing rejudge17 §3); a third main-held silent death
within ~hours (−~0.75, cadence confirmed hourly-scale, rollout
expected slot cost reprices); t15 diag cap-hit with first tree
incomplete (−~0.5; with first tree complete and repricing
information, −~0.25 by the rejudge17 §2 analogy, stated now so
it is not negotiated after); t11 prod EXIT:4 or split (−~1);
veto lift deferred across further swarms (−~0.5); t16/t17
cond1=0 on re-reading (−~2–3 each); t9 exhaustion (−~2–3);
δ>slack at t18 (−~1). Not moves: t14 prod Lmax=2425 quoted
without the diag-2426/Δ=−1 loss sentence or without GRH/Stage-1
disqualifiers; "Branch A done" on t12+t14 prod rungs;
attempt1's death quoted as confirmed restart (or as confirmed
non-restart) without new evidence; pricing/spec sheets
themselves.

## Friction footer

- Trouble: the slot-cost anchor was wrong by ~2.3× in the
  optimistic direction (~5 min assumed, 681s measured at
  N=2510; diag N=2800 also ~11.5 min, so wall time is nearly
  N-insensitive in this range and the t12-prod anchor does not
  transfer). Same family as rejudge17's 6680 overshoot —
  conservative on N, optimistic on wall — and the two errors
  compound in rollout planning: fewer, longer slots than
  priced, each carrying the §3 death probability for longer.
  Smallest fixing rule: next diag/prod queue sheet states wall
  anchors measured (t14 diag ~690s @2800, t14 prod ~681s
  @2510) alongside N anchors, and prices expected rollout cost
  as slots × ~11 min × death exposure, not slots × ~5. Measure
  by whether t15 diag lands inside its stated wall expectation.
- Trouble: none in the landing itself — first clean clause
  fire in three sheets, predicate met as written, loss Δ
  inside the pre-registered band. Worth recording because the
  ledger's recent judgement-call density (rejudge17 friction)
  was itself a precision concern; one clean fire does not
  retire it, but the amended gate producing an in-band Δ on
  first exercise is the mechanism working as specified.
- Guessed: ranges unchanged despite two down-branches retiring
  (a reader narrowing the floor up by 1 charges the ceiling
  caps less than this sheet does; headline unchanged either
  way); no speed charge for the 681s wall (§1 reasoning — the
  alternative, −0.25 for anchor falsification, would put scored
  at 83.25/55.75 and change no headline).
- Rule: kept from rejudge3–17 — prior number + counted scope +
  pre-registered triggers up front, disqualifying tokens
  in-sentence, price the predicate not the token, overlapping
  down-clauses for one event never stack, clean runs don't
  retire restart risk. New: when a pre-registered clause fires
  clean but an unregistered parameter (wall time) falsifies
  the planning anchor behind it, price the clause as written
  and carry the falsified anchor into the next sheet's
  pre-registration — never retro-fit a charge or premium the
  clause did not contain.
