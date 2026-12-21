# H2 estimate re-judge 16 — 2026-12-20 (swarm41 10/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge15_20261220.md`
at **~82% unconditional (78–87%) / ~55% LTS-submittable
(50–60%)**, scored ~82.5/~55.0, which pre-registered (§4, Up):
"t12 prod at Np=1970/1980 EXIT:0 verifier PASS, if separately
authorised (+~0.5, GRH label attached — diag-to-prod conversion
at s=7, not double-counted with the diag tranches above)".
This sheet prices that landing with its one blemish attached:
**t12 prod v7 N=1970/1980 RESULT EXIT:0 in 287.7s, verifier
ok=1, Y identical to diag — but per-depth losses shifted down
1–7 bits against the exact-loss gate in
`drafts/t12_prod_queue_exact.md` §3.2, which as written is NOT
met; main has held the prod claim wording pending swarm41
reconciliation and barred t14 launch until reconciled**
(prod log tail NOTE, 2026-12-20T13:00Z). Half the tranche is
paid now; half is withheld on that reconciliation (§1). No
t11-prod, t14, veto, iso, GRH-removal, Coleman, theory, or
assembly landing is counted here.

## Headline

- **~83% unconditional** (range 78–87%), scored ~82.75.
- **~55% LTS-submittable** (range 50–60%), scored ~55.25.

Net +~0.25/+~0.25 on 82.5/55.0: the pre-registered +~0.5
diag-to-prod tranche, half paid, half withheld (§1). The
unconditional headline rises a point on a quarter-point scored
move because 82.75 crosses the rounding threshold 82.5 sat on
(rejudge12/15 headlined 82.5 as ~82%); LTS scored 55.25 still
headlines ~55%. That asymmetry is arithmetic, not signal.
Ranges are unchanged on both: the unresolved loss-shift is a
live downside branch that holds the floor where rejudge15 put
it, and nothing here touches the GRH/theory/Coleman caps that
hold the ceiling. Against the rejudge12 baseline (82.5/55.0,
the sheet the t12 tranches were written from), this is the
first net-positive scored value of the t12 saga: diag tranches
+1.0 (rejudge14 early half + rejudge15's three quarters) and
prod half-tranche +0.25 gross +1.25, against the deaths and
restart charges −1.0 (rejudge13 −0.5, rejudge14 −0.25 net,
with rejudge15's +0.25 clawback already inside that netting —
see rejudge15 Headline). A further +0.25 is still on the table,
withheld, not lost (§4).

## 1. What landed, the loss shift, and the split tranche (+~0.25 paid)

Landed: t12 prod v7 N=1970/1980, START 2026-12-20T12:54:32Z
IN-RUN main-held, GRH-conditional, cap1800, gp-timeout600,
memGate=PASS (avail=464Mi), export
`drafts/stoll_q_t12_export.json`
(`drafts/halving_t12_prod_v7_n1970_20261220.log`):

```
RESULT stoll_q t=12 s=7 cond2=1 tag=q_computed depth=4 |Y|=4 N=1970/1980 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
LOSSCHECK per_depth={0: 115, 1: 873, 2: 1460, 3: 1869, 4: 1889} Lmax=1889 cert_nodes=30 cert_min=100
REPRO depth=4/4 Y_equal=True acceptance={... 'overall': True} excluded=[]
```

Verifier (`drafts/stoll_q_t12_prod_v7_verify_20261220.log`,
export sha256 `ea180a41…b8e40f1`, verifier sha256
`0f864e91…ee97ee`, Selmer sha256 `b5efe3fd…fb01` — all as
pinned in the queue sheet §0):

```
RESULT stoll_q_verifier t=12 s=7 rankSigma=7 cond2=1 claimed=1 excluded=0 consistent=1 ok=1
VERIFY_EXIT:0
```

Runtime 287.695s (export `runtime_seconds`; brief's "288s")
against diag's 1194.5s at N=5700 and the 1800s cap. Every
token carries its disqualifiers: GRH=1 (t12 certify
EXIT:124 @900s on record), Stage-1/halving wording only, not
true-Ann, halve acceptance driver-trust (cert witnesses
unexported), verifier checks claim shape not halving
arithmetic. This closes neither Branch A nor H2, and — until
reconciliation — not even the t12 prod claim wording.

The loss shift, against diag retry3's per-depth maxima
(queue sheet §0, measured from the diag log):

| depth | diag N=5700 | prod N=1970 | Δ |
|---|---|---|---|
| 0 | 116 | 115 | −1 |
| 1 | 875 | 873 | −2 |
| 2 | 1464 | 1460 | −4 |
| 3 | 1876 | 1869 | −7 |
| 4 | 1896 | 1889 | −7 |

Lmax=1889, not 1896. Direction is benign on every axis that
touches soundness-at-priced-N: losses are *smaller*, so the
binding min_abs_prec is 91 against the 74 predicted by exact
N-shift (1970−1896) and floor T=56; cert_min=100 against the
queue sheet's predicted ≈93 and gate ≥56; Y, depth, |Y|,
excluded=[], stability, constancy, calib all reproduce
exactly; acceptance overall True. Nothing in the run looks
like a precision failure — it looks like loss_from_N is not
exactly N-independent, drifting a few bits (growing with
depth, saturating at 7) when N drops 5700→1970. But §3.2 was
written exactly to catch this: "NODE Lmax = 1896 with
per-depth maxima 116/875/1464/1876/1896 (loss
N-independence; any change = precision story broken, stop,
quote neither run as prod until reconciled)". The gate's
predicate failed as written, main's NOTE holds the wording
and the t14 launch, and this sheet does not override a
written gate by estimate. Hence the split:

- **+~0.25 paid now.** RESULT EXIT:0 at the forecast
  Np=1970/1980, verifier ok=1, Y_equal=True, acceptance
  overall True, cert_min above gate, all pins as queued.
  That is the diag-to-prod conversion evidence the tranche
  was buying, minus the exactness clause. The 288s wall is
  counted *inside* this half, not as a separate tranche:
  the queue sheet promised no wall ("diag runtime 1194.5s
  at N=5700 is the only measured anchor, and it does not
  scale by N alone"), and prod slots at priced N now
  measure ~5 minutes main-held against diag's ~20 — a
  quarter of the restart-exposure window and serial-slot
  cost for every remaining prod conversion. Real, but the
  pre-registration priced conversion, not wall; paying
  speed separately would inflate the tranche past its
  registration on the strength of one curve. It is instead
  why the paid half is a full half despite the held wording.
- **+~0.25 withheld, not charged.** Payable on swarm41
  reconciliation that (a) identifies the mechanism of the
  1–7-bit downward drift (or bounds it as benign
  N-dependence with a reason that transfers to other
  curves), and (b) amends the §3.2 exact-loss gate in
  writing to whatever predicate replaces it, so t11/t14
  prod gates are not written to fail the same way. Until
  then the prod claim wording stays held and t14 stays
  unlaunched, per main's NOTE — that sequencing cost is
  part of why the half is withheld rather than paid with
  a footnote.

Why not the full +0.5: it would price the token (EXIT:0,
ok=1) over the predicate, and §3.2's predicate was
deliberate — exact loss reproduction was the precision
story's testable form. Why not zero: that would price the
gate's letter over a complete, verified, Y-identical run
whose every soundness-relevant number moved the safe way;
rejudge14 already established split-payment discipline for
partial predicates, though the partiality differs (there a
censored run, here a complete run failing an auxiliary
exactness gate) and the withheld half here is gated on
explanation, not on more runtime. LTS takes the same +0.25:
a submittable artefact needs the prod rung's wording
unheld, which is precisely what is pending.

## 2. What did not move (explicit non-moves)

- t12 prod claim wording: held. No "t12 cond2 q_computed
  PASS (v7 prod)" quote is licensed by this sheet; GRH=1
  stands, no GRH removal at t12, no true-Ann.
- t14 diag: not launched, and now explicitly gated on the
  loss-shift reconciliation (main's NOTE), a sequencing
  dependency that did not exist at rejudge15. Its
  N_final=6680 and tranche shape are unchanged.
- Restart exposure: unchanged in kind. A 288s prod slot is
  a smaller target than a 1194s diag, but no launch mode
  survives a restart, there is no checkpoint/resume, and
  cadence is unmeasured. Rejudge14's restart −0.5 is not
  clawed back by a fast clean run, per its own clause.
- Diag rung: retry3 diag stays diag-labelled forever;
  prod landing does not relabel it, and the loss shift
  does not retroactively impeach its Lmax=1896 at N=5700.
- t11 veto lift / prod, cond2 rollout t14–t18/C13/C19,
  t16/t17 iso discharge (withheld +0.25 each), t9 rescue,
  GRH removal past t8 (t18 slack=4 binding), Coleman
  beyond t8, theory B1/B2/C1/C2 + S1*, assembly wiring/
  pronic/curve_B, C13 [269], C19 isoUsed=1: all untouched.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue.
2. **Cond2 rollout completion + veto.** t12 is now the
   second curve with a prod-rung run on record (after the
   t6/t8/t10 v7 prods) and the first at s=7, at a measured
   ~5-minute prod wall — the prod phase of the rollout is
   cheap. What remains is diag volume at t14–t18/C13/C19
   (the ~20-minute, restart-exposed phase), the veto, and
   now one new explicit gate in front of all of it: the
   loss-shift reconciliation, without which t14 does not
   launch and no future prod gate can be written honestly
   (exact-loss as written would presumably fail again,
   benignly, curve after curve). Still binding; thinner
   on wall-clock, thicker on gate hygiene than at
   rejudge15.
3. **Cond1 hazard.** Residual only: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4 binding. t12's GRH=1 prod does not move it.
5. **Theory + Coleman + LTS packaging.** B1/B2/C1/C2,
   Coleman true-annihilator assembly, packaging. Still caps
   LTS hardest — hence ~55%, not ~83%.

## 4. Next estimate moves (pre-registered)

Up: loss-shift reconciliation landing with mechanism/bound
plus written §3.2 gate amendment, prod wording unheld
(+~0.25, the withheld half — scored 83.0/55.5, headlines
~83%/~55% by the rounding convention above; no further
premium for the explanation being elegant); t14 diag
(N_final=6680, main-held, pinned sha, launched only after
reconciliation) RESULT EXIT:0 with finite Lmax and verifier
ok=1 (+~0.5, unsplit unless a censored first tree again
earns an early half; +~0.25 more if Lmax leaves ≥500 bits
headroom at N=6680); t11 prod EXIT:0 verifier PASS under
whatever loss gate replaces §3.2 (+~0.75–1, GRH label
attached); veto lift taken (+~0.25); checkpoint/resume or
any launch mode proven to survive a runtime restart with
RESULT/EXIT on record (+~0.25, and only this claws back
rejudge14's restart −0.5, in part); t16/t17 iso discharge
(+0.25 each); t9 pair-check B PASS (small), D1 hit
(+~2–3); any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any
one discharged. Down: reconciliation finds the drift
unexplained but Y/verifier/cert stand (−~0.25 clawback of
the paid half, back to 82.5/55.0 — an unexplained
precision-story wobble cannot carry paid conversion
credit, and the withheld half dies); reconciliation finds
the precision story actually broken at priced N (cert/Y
not trustworthy as exported, or drift adverse-direction
for other curves' priced N) (−~0.75 from here: paid half
clawed back plus −0.5 for every future prod gate needing
re-derivation, t14 N included); reconciliation stalls
across further swarms with t14 held (−~0.25, sequencing
tax made permanent); a second runtime restart killing a
heavy job within ~hours of the first (−~1.0, carried from
rejudge14/15, still armed); any heavy job silent death
main-held with cause unknown (−~0.75); t14 diag EXIT:4
saturated at N=6680 (−~0.75); t14/t11-prod hitting
cap/gp-timeout with no RESULT (−~0.25 — note prod wall
now measures 288s at s=7, so a prod cap-hit would price
worse than this clause's diag-era wording if it happens
at comparable s); t11 prod EXIT:4 or constancy split
(−~1); veto lift deferred across further swarms (−~0.5);
t16/t17 cond1=0 on re-reading (−~2–3 each); t9 exhaustion
(−~2–3); δ>slack at t18 (−~1). Not moves: 288s re-quoted
as restart risk retired or as a wall promise for larger
s/N; verifier ok=1 re-quoted as unconditional; Lmax=1889
fed into any N formula (priced N came from diag 1896 and
stands); the benign direction of the shift quoted as
reconciliation already done; "t12 done" quoted as Branch
A/H2 progress beyond one prod rung with wording held;
pricing/spec sheets themselves.

## Friction footer

- Trouble: the exact-loss gate failed in the benign
  direction, which is the hardest kind to price — every
  instinct says pay in full and amend the gate, but the
  gate was written by a sheet that knew losses might
  drift and chose exactness as the test. Splitting the
  tranche (half now, half on written reconciliation) is
  the compromise; if swarm41's mechanism turns out to be
  trivially benign (e.g. a precision cap or rounding at
  lower N), this sheet will have underpaid for one cycle,
  which is the correct side to err on against a written
  stop-gate.
- Trouble: 288s is seductive — it invites a speed tranche
  and a general "prod is cheap now" reprice of the whole
  rollout. Refused beyond counting it inside the paid
  half: one curve at s=7, diag phase still ~20 minutes
  and restart-exposed, and the pre-registration did not
  price wall. If t11/t14 prods also land ~5 minutes, a
  future sheet can price the pattern; one point is not a
  pattern.
- Trouble: headline 82.5→~82% (rejudge12/15) then
  82.75→~83% (here) makes a quarter-point look like a
  point. Stated in-line with scored values, as before;
  readers who track headlines only will over-read this
  sheet, and there is no rounding convention that fixes
  that without hiding the scored ledger.
- Guessed: half/half split of the +0.5 (a reader who
  weights the held wording and blocked t14 more heavily
  pays +0 now and +0.5 on reconciliation, same eventual
  total); ranges unchanged; down-clause magnitudes for
  the two reconciliation-failure branches (−0.25/−0.75),
  which have no precedent tranche to mirror.
- Rule: kept from rejudge3–15 — prior number + counted
  scope + pre-registered triggers up front, disqualifying
  tokens in-sentence, price the predicate not the token,
  reconcile against the baseline the tranches were
  written from. New: when a complete run fails a written
  auxiliary gate in the benign direction, pay the
  conversion evidence and withhold the exactness portion
  against a written gate amendment — never pay in full
  over a stop-gate, and never zero a verified run for a
  safe-direction miss.
