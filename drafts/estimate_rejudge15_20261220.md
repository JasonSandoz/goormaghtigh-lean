# H2 estimate re-judge 15 — 2026-12-20 (swarm40 10/10)

Scope: this file only. No Lean, no git, no CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge14_20261220.md`
at **~82% unconditional (77–86%) / ~54% LTS-submittable
(49–59%)**, scored ~81.75/~54.25, which pre-registered (§5,
Up) three tranches on t12 diag retry3 landing clean:
"+~0.25, the unpaid half of the tranche §2 split; +~0.25
more if measured Lmax leaves ≥500 bits headroom at N=5700,
i.e. Lmax ≤5144 …; +~0.25 clawback of rejudge13's −0.5,
main-held surviving to EXIT being the mitigation proven —
the restart −0.5 of §1 is not clawed back by a clean run".
This sheet prices exactly that landing: **t12 diag v7
N=5700 retry3 RESULT EXIT:0, verifier ok=1, measured
Lmax=1896** — all three tranches fire, no more. No t11-prod,
veto, iso, GRH-removal, Coleman, theory, or assembly landing
is counted here.

## Headline

- **~82% unconditional** (range 78–87%), scored ~82.5.
- **~55% LTS-submittable** (range 50–60%), scored ~55.0.

Net +~0.75/+~0.75 on 81.75/54.25, in the three pre-registered
parts (§1): +0.25 unpaid RESULT half-tranche, +0.25 headroom,
+0.25 main-held clawback. Unconditional headline holds at 82
by the ledger's rounding (82.5 scored was headlined ~82% at
rejudge12; same convention kept, not rounded up to 83);
LTS headline rises a point because it sat on the integer.
That asymmetry is arithmetic, not signal — both scored values
rose the same three quarters. Floor +1/+1 (the EXIT:4
saturated branch at t12 is dead and main-held survival to
EXIT is now demonstrated, §1); ceiling +1/+1 (headroom
de-risks the t14 N and t12 prod forecast, §2). The ranges
thereby return to rejudge12's 78–87/50–60 at the same scored
values — the t12 success gains (+1.0 of tranches against the
rejudge12 baseline) were exactly consumed by the three
deaths and the restart charge (−0.5 rejudge13, −0.25 net
rejudge14, +0.25 early-information already inside that net).
Net zero over four sheets is the honest summary: t12 is
measured, and it cost what it earned.

## 1. What landed, and the three tranches (+~0.75)

Landed: t12 diag v7 N=5700/5710 retry3, START
2026-12-20T12:29:53Z IN-RUN main-held, GRH-conditional
diag-not-prod, cap1800, gp-timeout600
(`drafts/halving_t12_diag_v7_n5700_retry3_20261220.log`):

```
RESULT stoll_q t=12 s=7 cond2=1 tag=q_computed depth=4 |Y|=4 N=5700/5710 stable=1 constancy=mod4 calib=1 GRH=1 isoUsed=0
EXIT:0
```

Verifier (`drafts/stoll_q_t12_diag_v7_n5700_retry3_verify.log`,
export sha256 `5c8cf91c…ef992`):

```
RESULT stoll_q_verifier t=12 s=7 rankSigma=7 cond2=1 claimed=1 excluded=0 consistent=1 ok=1
VERIFY_EXIT:0
```

Measured Lmax=1896 (max NODE `loss_from_N` over both trees;
argmax rep32/depth4, the same terminal node retry2's first
tree reached). Every token carries its disqualifiers:
GRH=1 (certifyMode=0; t12 certify EXIT:124 @900s on record),
diag-not-prod, Stage-1/halving wording only, not true-Ann.
This closes neither t12-as-prod, Branch A, nor H2.

Tranche by tranche, against rejudge14 §5 verbatim:

- **+~0.25 unpaid half of the RESULT tranche.** Predicate met
  verbatim: RESULT EXIT:0, finite measured Lmax, verifier
  ok=1 on the retry3 export. The other half was paid early at
  rejudge14 §2 on the completed first tree; it is not paid
  again. That measured Lmax equals retry2's partial
  loss_max_seen=1896 exactly is determinism confirmation
  (same pinned shas/reps/N, stability tree reproduced), and
  retroactively validates the early half-tranche — it earns
  no fourth tranche of its own.
- **+~0.25 headroom.** Lmax=1896 ≤ 5144 by a wide margin:
  headroom against loss_budget=5644 is 3748 bits, binding
  min_abs_prec at N=5700 is 3804 against floor T=56. The
  EXIT:4 saturated outcome rejudge14 called "remote but
  formally still armed" is now simply dead; its −0.75
  down-clause is retired unfired. Downstream, by the
  pre-registered formulas (`drafts/t12_retry3_closeout_exact.md`
  §3): t14 diag N_final=6680 stands (1896 ≤ 4335 threshold;
  repriced value would be 2960), and the t12 prod forecast
  is Np=ceil10(56+1896+15)=1970 — a forecast, not a prod
  claim; diag is never relabelled prod.
- **+~0.25 clawback of rejudge13's −0.5.** Main-held
  execution has now survived to EXIT on a ~20-minute heavy
  job (START 12:29:53Z, log complete by the verifier's
  12:49:54Z start; inside cap1800), against detached
  lifetimes of 6m50s/2m34s. The parent-run-end reaping path
  is closed by main-held launch, as rejudge14 §1(a) argued
  from retry2's 17m21s survival; retry3 is the proof to
  EXIT. Only half of rejudge13's −0.5 returns: the sunk
  serial-slot waste of the two detached deaths and the
  standing scheduling tax (heavy CAS competes with main's
  turn lifetime, cannot be fire-and-forget) are not
  refunded by one clean run. Rejudge14's restart −0.5 is
  likewise **not** clawed back, per its own clause: a clean
  run says nothing about restart cadence, and no launch
  mode yet survives a restart. LTS takes the same +0.75:
  a submittable artefact needs exactly these verified,
  EXIT-terminated runs, and inherits the same remaining
  restart exposure.

Why not more. (a) This is one curve's diag, GRH-conditional,
at s=7; the rollout still owes diag→prod volume at
t11(prod)–t18/C13/C19, larger s and N, each carrying the
unmeasured restart tax. (b) Lmax=1896 is comfortable but
was already half-priced: the first tree told us the number
before the RESULT did, which is precisely why rejudge14
split the tranche. Paying a fresh surprise premium now
would double-count §2's information. (c) Nothing here
touches GRH removal, Coleman, theory, or assembly — the
caps that hold LTS at ~55% rather than ~82% (§3).

## 2. What did not move (explicit non-moves)

- t12 prod: not run. Np=1970/1980 is a forecast pending a
  prod sheet and main/Jason decision. No cond2 prod claim,
  no GRH removal at t12 (GRH=1 stands), no true-Ann.
- Restart exposure: unchanged. One restart observed,
  cadence unmeasured, no checkpoint/resume, no
  restart-surviving mode. Rejudge14's −0.5 and its
  second-restart down-clause (§4) remain fully armed.
- Verifier ok=1 on t6/t8/t10/t11-diag exports: stands;
  t10/t11-diag remain GRH-conditional, t11 diag-only.
  t12 joins that list as diag-only; it does not upgrade
  any of them.
- t11 veto lift / prod, cond2 rollout t14–t18/C13/C19,
  t16/t17 iso discharge (withheld +0.25 each), t9 rescue,
  GRH removal past t8 (t18 slack=4 binding), Coleman beyond
  t8, theory B1/B2/C1/C2 + S1*, assembly wiring/pronic/
  curve_B, C13 [269], C19 isoUsed=1: all untouched.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked curve,
   priced but unexecuted rescue.
2. **Cond2 rollout completion + veto.** Mechanism confirmed
   (t11), t12 diag now measured with deep headroom and t14's
   N=6680 confirmed unrepriced; what remains is volume —
   per-curve diag → prod at t11–t18/C13/C19 — under a
   one-mode operational tax: main-held launch is proven
   (detached death path closed, clawback paid), but no mode
   survives a runtime restart, there is no checkpoint/
   resume, and restart cadence is unmeasured. This cap
   absorbed the +0.75; it is thinner than at rejudge14 and
   still binding.
3. **Cond1 hazard.** Residual only: t16/t17 iso-replacement
   re-readings. Unchanged.
4. **GRH removal past t8.** δ≤slack at ~11 curves, t18
   slack=4 binding. t12's GRH=1 diag does not move it.
5. **Theory + Coleman + LTS packaging.** B1/B2/C1/C2,
   Coleman true-annihilator assembly, packaging. Still caps
   LTS hardest — hence ~55%, not ~82%.

## 4. Next estimate moves (pre-registered)

Up: t14 diag (N_final=6680, main-held, pinned sha) RESULT
EXIT:0 with finite Lmax and verifier ok=1 (+~0.5, the same
tranche shape as t12's, unsplit unless a censored first tree
again earns an early half; +~0.25 more if Lmax leaves ≥500
bits headroom at N=6680); t11 prod EXIT:0 verifier PASS
(+~0.75–1, GRH label attached); t12 prod at Np=1970/1980
EXIT:0 verifier PASS, if separately authorised (+~0.5,
GRH label attached — diag-to-prod conversion at s=7, not
double-counted with the diag tranches above); veto lift
taken (+~0.25); checkpoint/resume or any launch mode proven
to survive a runtime restart with RESULT/EXIT on record
(+~0.25, and only this claws back rejudge14's restart
−0.5, in part); t16/t17 iso discharge (+0.25 each); t9
pair-check B PASS (small), D1 hit (+~2–3); any δ≤slack GRH
removal at t9+; B1/B2/C1/C2 any one discharged. Down: a
second runtime restart killing a heavy job within ~hours
of the first, whenever it lands (−~1.0: cadence is high,
expected slot cost of every remaining heavy job reprices —
carried from rejudge14 §5, still armed, supersedes any
bare-death clause); any heavy job silent death main-held
with cause unknown or parent-run-end (−~0.75: mitigation
failed as originally meant, and it would now contradict a
proven-to-EXIT mode, so it prices above a first offence);
t14 diag EXIT:4 saturated at N=6680 (−~0.75); t14/t11-prod
hitting cap/gp-timeout with no RESULT (−~0.25, volume worse
than t12's ~20min pace at N=5700/s=7); t11 prod EXIT:4 or
constancy split (−~1); veto lift deferred across further
swarms (−~0.5); t16/t17 cond1=0 on re-reading (−~2–3
each); t9 exhaustion (−~2–3); δ>slack at t18 (−~1). Not
moves: Lmax=1896 re-quoted without GRH-conditional
diag-not-prod tokens, or fed into any N other than by the
pre-registered formulas; retry3's clean run quoted as
restart-risk retired; verifier ok=1 re-quoted as prod/
unconditional; "t12 done" quoted as Branch A/H2 progress
beyond one diag row; pricing/spec sheets themselves.

## Friction footer

- Trouble: the three tranches summing to a return to exactly
  rejudge12's scored values and ranges invites a "nothing
  happened" reading, and the opposite temptation — to add a
  relief premium because the four-launch t12 saga finally
  ended. Both are refused above: the ledger arithmetic is
  shown (§Headline) so the net-zero is auditable, and no
  fourth tranche was invented for saga-ending. If a future
  sheet finds itself paying for narrative closure, that is
  the discipline breaking.
- Trouble: Lmax landing exactly on retry2's censored
  1896 makes rejudge14's early half-tranche look prescient;
  it was a judgement that a completed first tree is
  evidence, and one exact reproduction does not prove the
  general rule (a stability tree could still have saturated
  in another curve). Kept as precedent with its deduction
  discipline (early payment deducted from the RESULT
  tranche), not upgraded to a standing rule that partials
  price at half.
- Trouble: headline rounding at 82.5 is a convention choice
  that moves the quoted number by a point; kept at
  rejudge12's precedent (82.5 → ~82%) and stated in-line,
  since silently switching to round-half-up here would
  manufacture a headline rise the scored values do not
  support relative to that baseline.
- Guessed: floor/ceiling +1/+1 (symmetric restoration to
  rejudge12 ranges; a reader who holds the ceiling down
  for unmeasured restart cadence gets 78–86/50–59 at the
  same scored values); t14 tranche shape mirroring t12's
  +0.5/+0.25; t12 prod +0.5 if authorised; ~20min runtime
  from START-to-verifier timestamps, not a logged duration.
- Rule: kept from rejudge3–14 — prior number + counted
  scope + pre-registered triggers up front, disqualifying
  tokens in-sentence, price the predicate not the token,
  deaths priced by cause class. New: when a multi-tranche
  pre-registration pays out in full, the sheet reconciles
  against the baseline the tranches were written from
  (here rejudge12), not only against the immediately prior
  sheet, so sunk process charges stay visible instead of
  being laundered by successive small moves.
