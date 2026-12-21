# H2 estimate re-judge 19 — 2026-12-20 (swarm45 9/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. **Judgement estimate, not a result.**
H2 remains **open**. Prior: `drafts/estimate_rejudge18_20261220.md`
at **~83% unconditional (78–87%) / ~56% LTS-submittable
(50–60%)**, scored 83.5/56.0, which pre-registered (§4):
up — t15 diag (N=3460, main-held, amended-gate headers) EXIT:0
finite Lmax verifier ok=1 (+~0.5, +~0.25 more if Lmax ≤ forecast
−500); down — t15 diag cap-hit with first tree incomplete (−~0.5;
with first tree complete and repricing information, −~0.25), a
third main-held silent death within ~hours (−~0.75), t14
attempt1 cause confirmed runtime restart (−~0.5). This sheet
prices the t15 landing since: **attempt1 died silently, retry1
EXIT:4'd — neither pre-registered token exactly, both priced by
their nearest clauses below, split so each can be audited.**
No t11-prod, veto, iso, GRH-removal, Coleman, theory, or
assembly landing counted; nothing else since rejudge18 is
priced here.

## Headline (judgement)

- **~82% unconditional** (range 77–87%), scored ~82.25.
- **~55% LTS-submittable** (range 49–60%), scored ~54.75.

Net −~1.25/−~1.25 on 83.5/56.0, two priced parts (§1 EXIT:4
−0.5, §2 third silent death −0.75; distinct events, so the
never-stack rule for overlapping clauses on one event does not
merge them). Floors drop 1 point on both ledgers, ceilings
unchanged: the landing worsens the rollout-cost/restart left
tail and pushes t15 (and by re-anchor t16–t18) into a cap fork,
but touches none of the ceiling caps (GRH removal, theory,
Coleman, t9) and contains no cond2=0, constancy split, or
cond1=0 token. Against the rejudge12 baseline (82.5/55.0) the
ledger is now −0.25 scored unconditional / −0.25 LTS: the
t12+t14 prod gains (+1.0) have been more than paid back in
restart cadence and loss-anchor falsification, with no curve
mathematically lost. That sentence is the state of the lane:
mathematics traversing, operations and conditioning eating it.

## 1. t15 diag EXIT:4: −~0.5 (cap-hit-incomplete analogy, stated)

Landed: `drafts/halving_t15_diag_v7_n3460_retry1_20261220.log`,
START 14:16:52Z IN-RUN main-held, N=3460 cap1800 gp-timeout600,
amended loss-gate header, toy/calib retry1 EXIT:0 first
(`halving_t15_{toy,calib}_v7_retry1_20261220.log`), wall ~6–7 min
to EXIT:4 (log mtime 14:23Z):

```
FAIL stage=halve rep=32 depth=1 path=root/D0 deg_a=14
  min_abs_prec=743 loss_from_N=2717 :: no minimal monic w in
  deg 0..14 produced a certificate-verified half (N=3460, T=68);
  deg_w=14: PrecisionExhaustedError: trust floor violated
  min_abs_prec=-564 < T=68, loss_from_N=4024
EXIT:4
```

No RESULT, no export, no verifier line — diag not landed, no
cond2 claim either way, GRH/Stage-1 labels moot. Per
`drafts/t15_diag_queue_exact.md` §4 this is precision
exhaustion, **never a cond2 failure**, and this sheet prices it
as such: no mathematical impeachment, no −1 (that was
rejudge18's t11 *prod* EXIT:4 clause; a diag guard refusal at
a deliberately un-inflated N is a different predicate).

Why −0.5 and not 0: rejudge18 §4 registered no EXIT:4 token
for t15 diag (only cap-hit −0.5/−0.25 and EXIT:0 +0.5) — a
pre-registration gap, owned in the friction footer. Pricing by
the nearest registered clause: first tree incomplete (failed
depth 1 of an expected depth-4 shape; depth 0 all 8 reps
halved+verified, depth 1 reps 8/24 loss 1031 and rep 16 loss
2524 succeeded, rep 32 failed) with repricing information
that is adverse, not neutral — hidden loss 4024 (deg_w=14=g
diagnostic, per queue §4 extraction rule; NODE max 2717 alone
would understate) against budget 3392 and forecast
L̂≈2606, i.e. ≥1.55× forecast, t11-like (t11 Lmax=3958)
rather than t12/t14-like, and censored: true Lmax ≥4024 with
depths 2–4 unmeasured. Consequences already priced into the
−0.5, not charged again elsewhere: (i) the sequential-rule
1.3× anchor is falsified at its first out-of-sample curve, so
t16–t18 table N values (7670/8170/8660) are stale in the
adverse direction and no downstream row inherits a number
from the censored loss; (ii) retry pricing N≥ceil10(3/2·3460)
=5190 wall-scales to ~1750–2400s, at/over the 1800s cap, so
t15 is now a genuine fork (Jason cap decision vs
worst-reps-only vs structural-loss diagnosis,
`drafts/t15_exit4_fork.md` in progress) with no auto-rerun
authorised — a decision gate inserted into the critical path
that rejudge18's +0.5 branch assumed away. Mitigants keeping
it at −0.5 rather than −0.75: failure is concentrated (rep 32:
depth-0 loss 355 vs ≤133 others; depth-1 input loss 2717 vs
957/1837), so worst-reps/structural routes are live options,
not formalities; EXIT:4 arrived cheap (~6–7 min, inside even
the corrected ~11-min slot anchor) instead of burning the
1800s cap; and the guard refused rather than returning an
unverified half — the trust floor doing its job is not
evidence against the lane.

Explicitly not credited/charged: no partial + for depth-0/1
halves (diag-not-prod, no RESULT — pricing partial trees
would be token-pricing); no charge for toy/calib (EXIT:0,
ladder precedent, already assumed); the ~6–7 min wall earns
no speed premium (rejudge18 rule), it only bounds the waste.

## 2. t15 attempt1 silent death: −~0.75 (third-death clause fires)

`drafts/halving_t15_diag_v7_n3460_20261220.log`: START
14:12:55Z IN-RUN main-held, same N/caps/headers, log ends
mid-tree (rep 8 depth 0 halve input), no RESULT, no EXIT.
Retry1's START header records it verbatim:
`PRIOR_ATTEMPT=...-dead-no-RESULT-no-EXIT-runtime-restart`.
That is the third main-held silent death within ~hours (t12
restart ~12:29Z, t14 prod attempt1 13:53Z, t15 diag attempt1
~14:13Z), firing rejudge18 §4's −~0.75 clause as written:
cadence is now hourly-scale, and expected rollout slot cost
reprices accordingly — every remaining diag/prod slot
(t11 prod, t15 fork retry, t16–t18/C13/C19 diag+prod) carries
a material death probability per ~11-min exposure with no
resume. Charged once, both ledgers, not stacked with §1
(different event, different clause) and not stacked with
rejudge18's still-armed −0.5 for *t14* attempt1's cause:
t15's header assertion "runtime-restart" is header-grade, not
confirmation of t14's cause, and this sheet does not spend it
as such. Retry1 then surviving to a clean EXIT:4 claws back
nothing (clean runs don't retire restart risk, rejudge14/16/
17/18 rule); only checkpoint/resume or a restart-surviving
launch mode does (+0.25 clause carried to §4).

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked, priced,
   unexecuted.
2. **Cond2 rollout completion + veto + restart cadence +
   conditioning.** Now the binding cap by a wider margin:
   t15 in a cap fork at N≥5190, t16–t18 anchors stale-adverse,
   third silent death confirming hourly cadence, slot cost
   ~11 min at N≈2500 and rising with N. The lane's mathematics
   has not failed anywhere; its loss conditioning at s=5
   (t15, like t11) and its operations are what bind.
3. **Cond1 hazard.** Residual: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4. Unchanged by t15 (no export to remove GRH from).
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~55%, not ~82%.

## 4. Next estimate moves (pre-registered)

Up: t15 fork resolved and diag EXIT:0 finite Lmax verifier
ok=1 at whatever N/route the fork sheet prices (+~0.5,
restoring §1; +~0.25 more if Lmax ≤5190-anchored forecast
minus 500 or worst-reps/structural route lands it inside the
1800s cap — route invention is worth what anchor repair was);
t11 prod EXIT:0 verifier PASS under amended gate (+~0.75–1);
veto lift taken (+~0.25); checkpoint/resume or
restart-surviving launch mode proven (+~0.25, only this claws
back restart charges, in part); t16/t17 iso discharge (+0.25
each); t9 pair-check B PASS (small), D1 hit (+~2–3); any
δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one discharged.
Down: t15 EXIT:4 again at N≥5190 or structural diagnosis
shows loss growth superlinear in depth (−~0.75, fork becomes
a wall); t15 fork left undecided across further swarms while
slots burn elsewhere (−~0.25, decision-gate drag, stated now
so deferral is not free); a fourth main-held silent death
(−~0.75, cadence confirmed sub-hourly in expectation); t14
attempt1 cause confirmed runtime restart (−~0.5, completing
rejudge17 §3, still armed); t11 prod EXIT:4 or split (−~1);
veto lift deferred across further swarms (−~0.5); t16/t17
cond1=0 on re-reading (−~2–3 each); t9 exhaustion (−~2–3);
δ>slack at t18 (−~1). Not moves: t15 hidden loss 4024 quoted
as Lmax (it is a censored lower bound at depth 1); NODE max
2717 quoted as the loss; "t15 cond2 fail" from EXIT:4;
attempt1's death quoted as confirmed restart cause for t14;
partial depth-0/1 halves quoted as progress toward a claim;
pricing/fork sheets themselves.

## Friction footer

- Trouble: rejudge18 §4 pre-registered t15 diag EXIT:0 and
  cap-hit but not EXIT:4, even though the queue sheet (§4)
  named EXIT:4 the priced contingency and t11 had already
  EXIT:4'd twice — the estimate ledger's trigger list lagged
  the queue sheet's outcome list, forcing an analogy price
  (§1) where a registered clause should have fired clean.
  Smallest fixing rule: every §4 pre-registration for a diag/
  prod slot copies the queue sheet's full outcome taxonomy
  (EXIT:0 / EXIT:4 / EXIT:124 / split / silent death) with a
  price or an explicit "not a move" for each. Measure by
  whether the next landing prices by clause-fire, not analogy.
- Trouble: the 1.3× sequential anchor failed out-of-sample in
  the direction the queue sheet itself flagged (budget 3392
  below t11's 3958; "if t15 conditioning is t11-like, the diag
  EXIT:4s saturated") — the risk was written down and still
  the +0.5 branch was the only t15 branch with a number in
  rejudge18 §4. Same family as the wall-anchor error:
  conservative where cheap, optimistic where it sets the
  headline branch. Rule: when a queue sheet states a named
  adverse conditioning scenario, the estimate sheet must price
  that scenario's token explicitly, however unlikely.
- Guessed: −0.5 for EXIT:4 by cap-hit analogy (a reader
  pricing the fork-insertion alone might say −0.25, headline
  ~83%/~55% either way on LTS, unconditional headline flips;
  a reader stacking §1+§2 as one t15 event would charge
  −0.75 total, scored 82.75/55.25 — rejected here because
  death and conditioning are independent failure modes with
  independent fixes); floors −1 with ceilings held; rep-32
  concentration read as structural-route promise rather than
  noise (one rep, depth 1 — thin).
- Rule: kept from rejudge3–18 — prior number + counted scope +
  pre-registered triggers up front, disqualifying tokens
  in-sentence, price the predicate not the token, overlapping
  down-clauses for one event never stack, clean runs don't
  retire restart risk, falsified anchors carried forward not
  retro-charged. New: copy the queue sheet's outcome taxonomy
  into §4 with a price per outcome (above); a censored hidden
  loss is quoted only as a lower bound with its depth.
