# H2 estimate re-judge 17 — 2026-12-20 (swarm42 9/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge16_20261220.md`
at **~83% unconditional (78–87%) / ~55% LTS-submittable
(50–60%)**, scored ~82.75/~55.25, which pre-registered (§4):
up — loss-shift reconciliation with mechanism/bound + written
gate amendment, prod wording unheld (+~0.25 withheld half);
t14 diag EXIT:0 finite Lmax verifier ok=1 (+~0.5, +~0.25 more
if Lmax leaves ≥500 bits headroom at N=6680); down — a second
runtime restart killing a heavy job within ~hours of the first
(−~1.0), any heavy job silent death main-held cause unknown
(−~0.75), t14/t11-prod hitting cap with no RESULT (−~0.25).
This sheet prices all three landings since: **(i) t12 loss-shift
reconciliation landed benign, prod claim allowed; (ii) t14 diag
landed — but via EXIT:124 cap-hit at N=6680 then retry1
N=2800 RESULT EXIT:0, Lmax=2426, verifier ok=1; (iii) t14 prod
attempt1 at N=2510 died silent ~34s in, main-held, no EXIT,
cause restart/parent-run unconfirmed; retry1 relaunched
13:56:41Z and is running, uncounted here.** No t11-prod, veto,
iso, GRH-removal, Coleman, theory, or assembly landing counted.

## Headline

- **~83% unconditional** (range 78–87%), scored ~83.0.
- **~55% LTS-submittable** (range 50–60%), scored ~55.5
  (55.5 headlines ~55% under the ledger's .5-rounds-down
  convention, cf. 82.5→~82% at rejudge12/15; arithmetic, not
  signal).

Net +~0.25/+~0.25 on 82.75/55.25, in three priced parts:
t12 reconciliation +0.25 (§1, withheld half paid in full);
t14 diag +0.5 net (§2: +0.5 RESULT +0.25 headroom −0.25
cap-hit waste); t14 prod death −0.5 (§3: partial fire of the
−1.0/−0.75 down-clauses, not stacked). Ranges unchanged on
both: the reconciliation + diag landing retire downside
branches (unexplained drift, t14 EXIT:4 saturation, t14 N
uncertainty) while the prod death re-opens the restart-cadence
left tail by about as much; nothing touches the GRH/theory/
Coleman caps holding the ceiling. Against the rejudge12
baseline (82.5/55.0), the t12+t14 saga now nets +0.5 scored:
conversion/diag tranches are finally outrunning the death
charges, but only just, and §3 is why.

## 1. t12 reconciliation: withheld +~0.25 paid in full

Landed: `drafts/t12_loss_shift_reconcile.md` (swarm41 7/10).
Verdict: prod claim ALLOWED, exact-loss gate §3.2 superseded.
Both rejudge16 §4 conditions met as written: (a) mechanism +
transferable bound — prod loss ≤ diag loss at all 280 NODE
lines (Δ ∈ {0,−1,−2,−3,−4,−7}, never >0), shift created only
inside `halve`, 1–3 bits per halve, identified as the K₂-sqrt
Newton-termination tracked-precision sawtooth already
replay-proven at C19 and already accepted in production at t10
(diag→prod −1/−2/−3/−4/−4, prod claimed); margins hold even
charging diag losses throughout (worst node 74 = T+18 under
the distrustful reading). (b) written gate amendment — §4
replaces exact-loss with the C19 gate (min_abs_prec ≥ T at
consumed nodes, vectors/Y/depth identical, verifier ok=1,
prod Lmax recorded verbatim, expected shift ∈ [−10,0]), and
the t14 prod START header already carries it
(`loss-gate=benign-tolerance-Lmax_prod<=Lmax_diag+15-...`),
so the amendment is operative, not just proposed. Exact claim
wording is licensed with disqualifiers attached (GRH-conditional,
Stage-1/halving not true-Ann, isoUsed=0, driver-trust halves);
"Branch A/H2 closed" remains barred. Attribution is by
signature + precedent, no isolated sqrt replay — rejudge16
priced "mechanism (or bounds it as benign N-dependence with a
reason that transfers)", and this clears that bar; withholding
further for a replay would move the goalposts. Full +0.25,
no elegance premium (per §4). LTS same +0.25: the prod rung's
wording is now unheld, which was precisely the LTS-relevant
blocker. The t14 launch hold lifted on this verdict — and t14
did launch (§2), so no sequencing tax is charged; rejudge16's
"reconciliation stalls" −0.25 and both reconciliation-failure
branches (−0.25/−0.75) are retired unfired.

## 2. t14 diag landing: +~0.5 net (gross +0.75, cap waste −0.25)

Path, not as pre-registered: attempt1 N=6680/6690, START
13:09:28Z main-held, **EXIT:124 at cap1800** — first tree
complete to depth4/rep32, max loss 2432, second stability
tree died depth1, no RESULT/export
(`drafts/halving_t14_diag_v7_n6680_20261220.log` NOTE 13:40Z).
Retry1 N=2800/2810 (=ceil10(64+2432+304 headroom), fresh main
decision, not a cap extension), START 13:40:37Z main-held:

```
RESULT stoll_q t=14 s=6 cond2=1 tag=q_computed depth=4 |Y|=4 N=2800/2810 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
LOSSCHECK per_depth={0: 134, 1: 1118, 2: 1892, 3: 2421, 4: 2426} Lmax=2426 prod_Np=ceil10(64+Lmax+15)=2510
RESULT stoll_q_verifier t=14 s=6 rankSigma=6 cond2=1 claimed=1 excluded=0 consistent=1 ok=1
VERIFY_EXIT:0
```

(~11.5 min wall to export 13:52:11Z.) Disqualifiers in-sentence:
GRH=1, diag-not-prod, Stage-1/halving not true-Ann, isoUsed=0,
halve acceptance driver-trust. This closes neither t14-as-prod,
Branch A, nor H2.

Tranche accounting against rejudge16 §4 verbatim:

- **+~0.5 RESULT tranche: fires.** Predicate was "t14 diag
  (N_final=6680, main-held, pinned sha, launched only after
  reconciliation) RESULT EXIT:0 with finite Lmax and verifier
  ok=1". N differs (2800 retry, repriced from measured first-tree
  loss after the 6680 cap-hit) but every substantive element
  holds: main-held, same pinned driver/helper/Selmer shas,
  post-reconciliation launch, EXIT:0, finite Lmax, ok=1,
  depth4/|Y|=4/stable/constancy/calib all as the t12 pattern.
  Pricing the N literal over the predicate would repeat the
  exact-loss-gate error §1 just retired. No split: unlike
  rejudge14's censored first tree, this is a complete two-tree
  landing; the early-information half-tranche logic is absorbed
  here, not paid twice.
- **+~0.25 headroom: fires, by a wide margin.** Lmax=2426
  against forecast 5089 — headroom at the pre-registered
  N=6680 would have been ~4190 bits, far past the ≥500-bit
  clause; even the censored first-tree 2432 already proved it.
  N=6680 overshot ~2.6× (main's NOTE). Value is not the bits
  themselves but what they price: t14 prod Np=2510 (a ~5-minute
  slot by the t12 prod anchor, not a ~20-minute diag), and a
  degree-scaling anchor for t15–t18 diag N forecasts that is
  now measured at t14 (s=6, Lmax 2426) rather than extrapolated
  from t12 (s=7, 1896) — the EXIT:4-saturated branch (−0.75
  clause) is dead at t14 and less live downstream. Not more
  than +0.25: one curve's Lmax does not reprice the whole
  t15–t18 lane, and the overshoot itself evidences forecast
  error in the conservative direction, which cuts both ways
  for slot planning.
- **−~0.25 cap-hit waste: charged.** Rejudge16's down-clause
  ("t14/t11-prod hitting cap/gp-timeout with no RESULT −~0.25")
  was worded for prod; the 6680 diag cap-hit is the same event
  class — 1800s of the one-heavy-CAS serial slot for no RESULT,
  the largest single slot waste since t12 retry2's restart —
  and exempting it on the diag/prod wording would be token-
  over-predicate in the favourable direction. Mitigants, already
  inside −0.25 rather than credited separately: the first tree
  completed and its 2432 directly priced the successful retry
  (information-bearing waste, unlike a silent death), relaunch
  was immediate, and caps were not extended. LTS takes the
  same net +0.5: a diag rung with verifier ok=1 and a priced
  prod N is submittable-artefact progress, GRH label attached.

## 3. t14 prod death: −~0.5 (partial fire, clauses not stacked)

Event: prod attempt1 N=2510, START 13:52:46Z IN-RUN main-held,
memGate PASS (avail 479Mi), amended loss gate in header; log
stopped 13:53:20Z mid depth0 rep4 halve, **no RESULT, no EXIT,
no export, no process at 13:54Z check**; main NOTE 13:56Z:
"restart/parent-run death, cf t12 attempt deaths", diag stands,
prod claim none, retry1 same N/caps relaunched (START
13:56:41Z, running at writing, uncounted).

Two down-clauses are candidates and they describe one event,
so they do not stack: "second runtime restart within ~hours
−1.0" and "silent death main-held cause unknown −0.75".
Neither fires in full, on the predicate-not-token discipline
rejudge14 set for exactly this situation:

- Cause is **not established** as a runtime restart. The NOTE
  hedges restart/parent-run; unlike t12 retry2 there is no
  corroborating memory-reset signature quoted (retry1 launch
  avail=341Mi vs attempt1 479Mi — no 1.9Gi reset), and a
  parent-run-end reaping of a main-held job would be a
  different, in some ways worse, fact than a restart. Charging
  the full −1.0 "second restart" clause on an unconfirmed
  attribution prices the token.
- Exposure and waste are **minimal**: ~34s of slot, against
  17m21s (t12 retry2) — the job died before it was heavy, the
  diag RESULT/verifier stand untouched, no claim was held or
  impeached, relaunch latency ~3.5 min. The −0.75 clause
  priced a heavy job's silent death; this is a light death
  with heavy implications, which is not the same charge.
- What **does** fire is the cadence evidence, and it is the
  bulk of the charge: t12 restart ~12:29Z, this death 13:53Z,
  ~84 minutes apart, main-held both times. Rejudge14 charged
  −0.5 partly because restart cadence was unmeasured and one
  observation could not separate "rare" from "every few
  hours"; a second main-held silent death inside ~1.5h shifts
  that posterior materially toward the bad branch. Every
  remaining diag (~10–20 min) and prod (~5 min) slot in the
  t11/t14–t18/C13/C19 rollout now carries a demonstrated,
  not hypothetical, per-slot death probability, with no
  checkpoint/resume and no surviving launch mode. That is a
  scheduling-model charge, and −0.5 — mirroring rejudge14's
  restart charge — is its size: the waste is far smaller than
  retry2's, the frequency evidence far worse, roughly offsetting.
  LTS same −0.5: submittable artefacts need runs that reach EXIT.

Explicitly not charged here, still armed: if the cause is
confirmed as a runtime restart, or retry1 also dies silent,
the remaining −0.5 of the −1.0 clause fires then (total −1.0
for the pair of deaths, not −1.0 more). Conversely a clean
retry1 EXIT:0 does **not** claw back this −0.5 (rejudge14/16
rule: clean runs don't retire restart risk; only checkpoint/
resume or a restart-surviving launch mode does, +0.25 clause
unchanged).

## 4. What did not move (explicit non-moves)

- t14 prod claim: none. Diag landing + prod death ≠ prod rung;
  retry1 in flight is not a result. No "t14 cond2 PASS (prod)"
  quote licensed; GRH=1 stands, no true-Ann.
- t12 prod claim: now allowed **only** in the reconciliation
  sheet's exact wording with loss sentence and disqualifiers;
  diag 1896 remains pricing-only, never prod's number.
- Restart exposure: worse in kind (§3), unchanged in remedy —
  no checkpoint/resume, no surviving launch mode, cadence now
  evidenced ~hourly-scale but still unmeasured as a rate.
- t11 veto lift/prod (its exact-loss gate still needs the §1
  amendment applied in writing before launch), cond2 rollout
  t15–t18/C13/C19, t16/t17 iso discharge (+0.25 each withheld),
  t9 rescue, GRH removal past t8 (t18 slack=4 binding),
  Coleman beyond t8, theory B1/B2/C1/C2 + S1*, assembly
  wiring/pronic/curve_B, C13 [269], C19 isoUsed=1: untouched.

## 5. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked, priced,
   unexecuted.
2. **Cond2 rollout completion + veto + restart cadence.** Two
   curves now have diag+prod-rung evidence at s≥6 (t12 prod
   claimed, t14 diag landed/prod priced N=2510) and the loss
   gate is fixed in writing — the mathematical lane is
   demonstrably traversable curve by curve. What binds is
   volume × death probability: t11 prod, t14 prod retry, diag+
   prod at t15–t18/C13/C19, each slot restart-exposed with
   ~hourly-scale death evidence and no resume. Thinner on
   mathematics, thicker on operations than at rejudge16.
3. **Cond1 hazard.** Residual: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4. t12/t14 GRH=1 landings do not move it.
5. **Theory + Coleman + LTS packaging.** Still caps LTS
   hardest — hence ~55%, not ~83%.

## 6. Next estimate moves (pre-registered)

Up: t14 prod retry1 (or a further retry, same N=2510/caps,
amended loss gate) EXIT:0 verifier ok=1 Y-equal (+~0.5
diag-to-prod conversion at s=6, GRH label attached; no
clawback of §3's −0.5, no speed premium — second prod point
at ~5 min would let a future sheet price the pattern, this
one does not); t11 prod EXIT:0 verifier PASS under amended
gate (+~0.75–1); veto lift taken (+~0.25); checkpoint/resume
or restart-surviving launch mode proven (+~0.25, only this
claws back restart charges, in part); t15 diag EXIT:0 finite
Lmax ok=1 (+~0.5, +~0.25 if Lmax ≤ t14-anchored forecast
minus 500); t16/t17 iso discharge (+0.25 each); t9 pair-check
B PASS (small), D1 hit (+~2–3); any δ≤slack GRH removal at
t9+; B1/B2/C1/C2 any one discharged. Down: t14 prod retry
silent death or cause of attempt1 confirmed runtime restart
(−~0.5, completing §3's clause); a third main-held silent
death within ~hours (−~0.75, cadence confirmed hourly-scale,
rollout expected slot cost reprices); t14 prod EXIT:4 /
constancy split / Y mismatch under amended gate (−~0.75:
first amended-gate prod failing substantively impeaches §1's
gate, not just the curve); t11 prod EXIT:4 or split (−~1);
any diag cap-hit with first tree incomplete (−~0.5, worse
than §2's information-bearing cap waste); veto lift deferred
across further swarms (−~0.5); t16/t17 cond1=0 on re-reading
(−~2–3 each); t9 exhaustion (−~2–3); δ>slack at t18 (−~1).
Not moves: retry1 merely running; diag Lmax=2426 quoted as
prod Lmax or fed back into Np; 6680 cap-hit quoted as
saturation evidence (it was overshoot, the opposite);
reconciliation quoted as GRH removal or true-Ann; "t14 done"
beyond diag rung; pricing/spec sheets themselves.

## Friction footer

- Trouble: three pre-registered clauses fired in mutated form
  in one cycle (diag at repriced N after cap-hit; death with
  unconfirmed cause at 34s), and every mutation tempted
  token-pricing in a different direction — full +0.75 ignoring
  the cap waste, full −1.0 ignoring the unconfirmed cause.
  Predicate-not-token (rejudge14 rule) handled both, but the
  ledger is accumulating judgement calls faster than clean
  clause fires; if the next sheet also mutates, the scored
  ledger's precision (±0.25) overstates its accuracy.
- Trouble: the 6680 overshoot (~2.6×) and the exact-loss gate
  are the same friction — a conservative forecast encoded as a
  hard slot parameter, falsified benignly at full slot cost
  (1800s). The loss gate got a written amendment; the diag-N
  forecast formula has not yet. Smallest fixing rule: next
  diag queue sheet states the N formula's measured anchors
  (t12 1896, t14 2426) and a pre-registered reduced-N retry
  price, so a cap-hit with complete first tree reprices
  mechanically instead of by fresh main decision. Measure by
  whether t15 diag lands in one slot.
- Trouble: cause attribution for silent deaths is still
  header-assertion-grade. t12 retry2 had a memory-reset
  signature; t14 prod has a hedge. Rule: every death NOTE
  records avail/swap/used at death-check and at relaunch
  (three numbers, already in START headers) so restart vs
  reaping is decidable from the log pair — §3's −0.5-vs−1.0
  call should not have had to be judgement.
- Guessed: −0.5 prod-death charge (a reader weighting cadence
  evidence over unconfirmed cause charges −0.75; weighting
  waste over cadence, −0.25 — scored range 82.75–83.25 either
  way, headline unchanged); cap-waste −0.25 by analogy to a
  prod-worded clause; ranges unchanged despite offsetting
  branch retirements/openings.
- Rule: kept from rejudge3–16 — prior number + counted scope
  + pre-registered triggers up front, disqualifying tokens
  in-sentence, price the predicate not the token, overlapping
  down-clauses for one event never stack. New: a mutated
  clause fire (repriced N, unconfirmed cause, early death)
  pays/charges the predicate's substance and explicitly arms
  the remainder against the confirming event, so partial
  payment is a ledger state, not a discount.
