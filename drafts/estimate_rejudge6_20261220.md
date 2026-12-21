# H2 estimate re-judge 6 — 2026-12-20 ~02:41 PST (swarm27 9/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge5_20261220.md`
(~02:31 PST) at **~79% unconditional (73–85%) / ~52%
LTS-submittable (46–58%)**, which counted t12 full-basis
cond1=1 at s=7 and the first t11 diagnostic EXIT:4 at N=2100,
and explicitly did not count the t11 N=4200 escalation then in
flight or any t14 row. This sheet prices exactly the two
landings since: **t14 full-basis cond1=1 at s=6** (positive,
pre-registered small up-trigger) and **t11 second EXIT:4 at
N=4200** (pre-registered down-trigger, stop-and-report branch).
The t15 v3 export launched 10:40:58Z
(`drafts/pari_20261220_t15_selmer_v3.log`, no RESULT, no EXIT
line at check) is in flight and is not counted.

## Headline

- **~78.5% unconditional** (range 72–85%), down from ~79%.
- **~51.5% LTS-submittable** (range 45–58%), down from ~52%.

Net −0.5/−0.5: +~0.5 (t14 cond1) − ~1 (t11 second EXIT:4,
exactly rejudge5 §4's pre-registered band) = −0.5. The two
landings pull opposite caps: the cond1 hazard cap softens
again (fourth consecutive full-basis pass at s≥4: t11 s=4,
t12 s=7, now t14 s=6, on top of C19 s=6), while the cond2
conditioning cap hardens into a decision gate — t11 halving
is now STOP, not merely expensive, and the veto it fires
blocks the priced t12/t14 diagnostic slots behind it. Neither
landing touches the top cap (t9 rescue execution) or GRH
removal, so the move is deliberately small, and the range
widens only on the downside.

## 1. What moved

### 1.1 t14 full-basis cond1=1 at s=6 (+~0.5)

Landed: `RESULT t14_selmer schemaVersion=2 rank=41 kerDim=6
threshold=11 slack=5 kerDimUpper=6 gate=PASS_threshold
Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
sigma_rank=29/29 cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1, [], []]`, EXIT:0
(`drafts/pari_20261220_t14_selmer_v3.log`), verifier PASS
0 errors / 3 warnings, VERIFY_EXIT:0, with
`sigmaCols=6 kerDim=6 s=6`, ambientDim=47, rank(M)=41
(`drafts/t14_v3_verify.log`). Disqualifying tokens in the
same sentence: **GRH-conditional** (certifyMode=0/
certifyResult=0, clgp trivial but uncertified, certify
unattempted at t14; verifier: "class/units
GRH-CONDITIONAL"), and 7 quadpair + 7 divpoly witnesses
exporter-asserted with only shape + norm-square + bounded
Hensel re-search independently rechecked, plus the
fieldDisc-cofactor warning. This is a gate pass at full
basis, not a t14 closure, not a cond2 row, and not GRH
removal.

This is rejudge5 §4's pre-registered up-trigger ("cond1=true
at t14–t17 full basis (small each, cumulative)"), scored at
+0.5, the small end, for stated reasons. For: slack=5
(kerDim 6 ≤ threshold 11) is the fattest margin yet at
s≥6, so t14 needs no kerDim rescue and has the most δ
headroom for the eventual GRH-removal route; the pass
extends the run of full-basis cond1 passes and keeps the
clgp discriminator alive (t9, the sole genuine cond1=0,
remains the clgp-order-2 curve; t11/t12/t14 all trivial).
Against more: s=6 is inside already-measured precedent
(C19 s=6, t12 s=7), so unlike t12 it shrinks no
"beyond precedent" region — t18 s=11 still stands alone
there, with t15/t16/t17 unmeasured and the t16/t17 iso
epistemic hazard untouched; GRH label unchanged; and per
§1.2 the cond2 slot this pass would staff is veto-blocked,
so the pass banks hazard evidence but unlocks no immediate
spend. Cond1 pass ≠ cheap cond2, again.

### 1.2 t11 second EXIT:4 at N=4200 (−~1, stop-and-report)

Landed: `drafts/halving_t11_diag_v6_n4200_20261220.log`
EXIT:4, no RESULT, no export, no cond2 claim. Per
`drafts/t11_conditioning_diagnosis.md` (swarm26): the same
node fails (rep=32, depth=1, path=root/D0, pairing vector 0
— the class is divisible), deg_w=10=g candidate died on
`PrecisionExhaustedError` in the Cantor double-back
verification (leading coefficient abs_prec=6 < T=52),
hidden loss ≥4194, saturated against budget 4148. The
reprice forecast (Lmax ≳3430) is falsified already at
rep16, whose depth-1 double loss is 3570 (double−half
amplification +2196, vs +274/+290 at v₂=3 and +179/+165
for t10/t8 rep32). **This is precision exhaustion with the
guard working, never a cond2 failure** — but it is exactly
rejudge5 §4's pre-registered down-trigger ("t11 N=4200
EXIT:4 again (−~1, stop-and-report branch: conditioning
model wrong at s=4, reprices all s≥4 trees)"), scored at
the full −1, no more, no less.

What the −1 buys, concretely. (i) The one-escalation rule
is spent: per `drafts/t11_diag_reprice.md` and the
diagnosis sheet §5, t11 halving is STOP pending a
Jason/main decision among instrumented diagnosis, proof
audit + driver change, deferral behind Coleman, or an
explicitly authorised larger-N machine commitment — every
option is a decision + build, not a slot. (ii) The veto
propagates: `drafts/t14_halving_diag_pricing.md` records
Gate B fired, so the priced t14 diagnostic (N=8000) and
by the same rule the t12 tree must not run at any N until
the stop is lifted by a documented decision — the cond2
rollout queue behind t11 is frozen, not just t11 itself.
(iii) The conditioning model, not just one curve, is
repriced: loss is per-curve (survey: depth-0 double slope
421 bits/v₂-step at t11 vs 21–41 at t6/t8/t10), so no
s/genus formula prices the remaining trees; each needs its
own overshoot diagnostic, and the amplifier (double-back
verification) can jump superlinearly past the last
completed node. Why only −1: the failure mode is the
designed one (refuse rather than return an unverified
half), the diagnosis localises the mechanism (Cantor
reduction normalisation by tiny leading coefficients on a
model bad at 2, possibly partly bookkeeping pessimism),
tree shape through depth 1 still matches t6/t8/t10, and
the Coleman-bypass option means t11 cond2 was never
singly load-bearing. No cond2 downside beyond conditioning/
schedule/decision cost is charged.

Net: +0.5 − 1 = −0.5 on both numbers. LTS moves in
lockstep: t14 cond1 is a gate pass, not a
packaging-consumable row, and its GRH label and
exporter-asserted witnesses add the same packaging surface
as every t≥9 export; t11's stop adds a decision record and
a diagnosis sheet to the audit trail, roughly proportional
to its unconditional cost. No LTS-specific premium/discount.

## 2. What did not move (explicit non-moves)

- t11 cond2 (diag or prod): no RESULT at any N; STOP, no
  ladder authorised; do not move again for the diagnosis/
  survey/pricing sheets themselves — §1.2 already charges
  what they establish.
- t12/t14 cond2: priced but veto-blocked (Gate B); cond1
  passes earn no cond2 credit and staff no spend while the
  veto stands.
- t15 cond1: export in flight, uncounted until RESULT +
  verifier PASS land together; START header's s=5 is an
  expectation, not a reading.
- t9 rescue: pair-check test B, D1 search, driver
  generalisation all still priced/specified, none landed.
  Still cap #1.
- GRH removal t9–t18/C13/C19: untouched; both landings are
  GRH-conditional and change no label. t14 slack=5 is
  headroom for a future δ≤slack argument, not a removal.
- Coleman beyond t8 p3 Stage-1, theory identification
  B1/B2/C1/C2 + S1a/S1b/S1c, assembly wiring/pronic/curve_B,
  C13 [269], C19 isoUsed=1/kerDimUpper=7, t16/t17 iso rows:
  unchanged.
- Cond1 at t15–t18: still unmeasured at full basis
  (2026-12-19 cond1=1 lines are the void s=1 form). t14's
  pass does not transfer; it reprices the hazard rate,
  nothing more.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked
   curve, priced but unexecuted rescue, D1 existence
   depends on unknown rank/image, driver generalisation
   unbuilt. Schedule-and-existence risk.
2. **Cond2 rollout completion + conditioning + veto.**
   Hardened: 1 prod row landed (t10, s=2), t11 STOP with
   a decision owed, t12/t14 trees priced but veto-frozen,
   per-curve conditioning unpriceable by formula. The cap
   is now partly a decision-latency risk, not only CAS.
3. **Cond1 hazard at remaining full-basis GRH curves.**
   Softened again by t14 s=6: residual is t18 s=11
   (beyond precedent), t15–t17 unmeasured, t16/t17 iso
   epistemic hazard. A second genuine cond1=0 remains a
   route-level event (−~4+).
4. **GRH removal past t8.** δ≤slack at ~11 curves where
   certify timed out; t14 slack=5 helps that curve's
   arithmetic, nothing landed.
5. **Theory identification (B1/B2/C1/C2, S1*) + Coleman
   promotion/assembly + LTS packaging volume.** Finite
   rows still not consumed by the main proof; caps LTS
   hardest — hence ~51.5%, not ~78.5%.

## 4. Next estimate moves (pre-registered)

Up: t11 stop lifted by a documented decision with a
priced route (small — decision alone, no row) then t11
diag cond2=1 (small, diag cap as t10) and prod cond2=1 +
Q-verifier ok (+~1, second prod row, first at s=4); veto
lift + t12 or t14 diag cond2=1 (small each, first s≥6
tree); t9 pair-check test B PASS (small); t9 D1 target hit
(+~2–3) or off-target class + executable finite-index
route (+~1–2); cond1=true at t18 s=11 (+~1, last
beyond-precedent curve) or at t15–t17 full basis (small
each, cumulative); t6 Coleman row PASS; any δ≤slack GRH
removal at t9+; B1/B2/C1/C2 any one discharged.
Down: t11 route decision deferred while rollout stays
frozen across further swarms (−~0.5, latency becoming
schedule); instrumented diagnosis showing intrinsic (not
bookkeeping) loss at rep32 (−~0.5–1, algorithm switch
forced); t12/t14 diag EXIT:4 once veto lifts (−~1 each,
conditioning not t11-specific); t9 search exhaustion with
no class at searched height (−~2–3); cond1=0 at a second
curve (−~4+, route-level); δ>slack at a large-t curve;
[269] audit failing; pair-check test B failure (−~2).
Not moves: t14 cond1 re-quoted, t11 diag quoted as prod,
more exports without an s=kerDim cond1 reading, toys/
calibrations, verifier PASSes on counted rows, pricing/
spec/diagnosis sheets themselves beyond what §1 already
charges/credits, docs fold-in.

## Friction footer

- Trouble: t14's RESULT landed while its own pricing sheet
  still described the v3 run as in flight with Gate A
  unmet, and the t15 export started mid-sheet — three
  generations of "in flight / landed / counted" to keep
  apart in one paragraph. Held apart: t14 counted (RESULT
  + verify together), t15 named uncounted, pricing sheet
  quoted only for the veto it records.
- Guessed: +0.5 for t14 (small end of "small each", on
  s=6 being inside precedent and the veto blocking spend —
  a reader weighting slack=5 + fourth consecutive pass
  charges +1 and lands at ~79%, i.e. no net move); −1 for
  the second EXIT:4 taken at the pre-registered band
  without an extra charge for veto propagation, on the
  grounds the band's own text ("reprices all s≥4 trees")
  already priced the freeze — if the veto outlives one
  decision cycle, §4's latency down-trigger is where the
  extra cost lands, not here; that LTS again moves in
  lockstep.
- Rule: kept from rejudge3/4/5 — prior number + what it
  counted + pre-registered triggers stated up front,
  landings scored against those triggers before inventing
  new ones, every RESULT quoted with its disqualifying
  token in the same sentence (GRH-conditional, s=6=kerDim,
  diag≠prod, EXIT:4≠cond2 failure, STOP≠failure). New:
  when a landing's consequence is a freeze on other
  curves' priced slots, name the frozen slots in the same
  section that scores the landing, so the next sheet can
  tell decision-latency cost from fresh evidence.
