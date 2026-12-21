# H2 estimate re-judge 5 — 2026-12-20 ~02:31 PST (swarm25 9/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge4_20261220.md`
(~02:23 PST) at **~78% unconditional (72–84%) / ~51%
LTS-submittable (45–58%)**, which counted t10 prod cond2, t11
full-basis cond1=1, and t9 cond1 genuine + priced enlarged-Γ
rescue, and explicitly did **not** count the t11 diagnostic tree
then in flight or any t12 row. This sheet prices exactly the two
landings since: **t12 full-basis cond1=1 at s=7** (positive,
pre-registered trigger) and **t11 diagnostic EXIT:4 at N=2100**
(guard refusal, pre-registered non-move, small conditioning/
schedule cost). The t11 N=4200 escalation diagnostic launched
10:30:35Z is in flight at writing (46 log lines, no RESULT, no
EXIT line) and is not counted.

## Headline

- **~79% unconditional** (range 73–85%), up from ~78%.
- **~52% LTS-submittable** (range 46–58%), up from ~51%.

Net +1/+1: +~1.5 (t12 cond1) − ~0.5 (t11 EXIT:4 conditioning/
slot cost) = +1. The cond1 hazard cap — rejudge4 cap #2 — is
the thing that softens: the largest-s full-basis reading yet
(s=7, beyond C19's s=6 precedent) passes, leaving t18 s=11 as
the only remaining curve beyond measured precedent, plus the
t16/t17 iso epistemic hazard a pass would not retire. Against
that, t11 is now measured as the worst-conditioned Branch A
curve so far and its cond2 row is one escalation rung further
away than the N=2100 pricing assumed. Neither landing touches
the top cap (t9 rescue execution) or GRH removal, so the move
is deliberately small.

## 1. What moved

### 1.1 t12 full-basis cond1=1 at s=7 (+~1.5)

Landed: `RESULT t12_selmer schemaVersion=2 rank=32 kerDim=7
threshold=9 slack=2 kerDimUpper=7 gate=PASS_threshold Md0ok=1
kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
sigma_rank=25/25 cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1, [], []]`, EXIT:0 (`pari_20261220_t12_selmer_v3.log`),
verifier PASS 0 errors / 3 warnings, VERIFY_EXIT:0, with
`sigmaCols=7 kerDim=7 s=7`, ambientDim=39, rank(M)=32
(`t12_v3_verify.log`). Disqualifying tokens in the same
sentence, per the rejudge3 rule: **GRH-conditional**
(certifyMode=0/certifyResult=0, clgp trivial but uncertified;
verifier: "class/units GRH-CONDITIONAL"), and 6 quadpair +
5 divpoly witnesses exporter-asserted with only shape +
norm-square + bounded Hensel re-search independently rechecked.
This is a gate pass at full basis, not a t12 closure, not a
cond2 row, and not GRH removal.

This is rejudge4 §4's pre-registered up-trigger ("cond1=true at
t12 s=7, +~1, strongest hazard evidence available"), scored at
+1.5 — slightly above band, for two stated reasons. First, the
evidence is stronger than the trigger assumed: s=7=kerDim is
the largest full-basis s yet measured (t11 s=4, C19 s=6), so
the "beyond precedent" region shrinks to t18 s=11 alone among
non-iso curves; the hazard-rate update is on the dimension
that was actually feared (large s), not just another small-s
pass. Second, slack=2 (kerDim 7 ≤ threshold 9) holds at the
same time, so t12 needs no kerDim rescue either — both Stage-1
gates pass on one export. Why not more: GRH label unchanged,
cond2 tree at s=7 wholly untested (t11's EXIT:4 at s=4, §1.2,
is a reminder that cond1 pass ≠ cheap cond2), witnesses partly
exporter-asserted, and one pass does not retire t18 s=11 or
the t16/t17 iso hazard. The clgp discriminator (t9, the sole
genuine cond1=0, is the clgp-order-2 curve; t11/t12 trivial)
survives another test — supporting, not proving, t9-specific
rather than route-level failure.

### 1.2 t11 diagnostic EXIT:4 at N=2100 (−~0.5, not a cond2 failure)

Landed: `halving_t11_diag_v6_n2100_20261220.log` EXIT:4, no
RESULT, no export, no cond2 claim; toy/calib both EXIT:0
(pass=1/calib=1). Per `drafts/t11_diag_reprice.md` (swarm24):
the failing node (rep=16, depth=1, path=root/D0) has pairing
vector 0 — the class is divisible — and the deg_w=10=g
candidate died on `PrecisionExhaustedError` (leading coefficient
abs_prec=27 < T=52), hidden loss ≥2073, saturated against
budget 2048. **This is precision exhaustion with the guard
working, never a cond2 failure**: rejudge4 §4 pre-registered
exactly this distinction ("t11 prod genuine cond2 failure (not
EXIT:4 guard refusal)" is the down-trigger), so no cond2
downside is charged. Disqualifying tokens: **GRH-conditional**
ambient throughout, diagnostic ≠ production, and the N=4200
escalation now in flight (`halving_t11_diag_v6_n4200_20261220.log`,
START 10:30:35Z, cap 1800s, `--gp-timeout 600`) is uncounted
until it lands a RESULT or an EXIT.

The −0.5 is for what the EXIT:4 does measure. Conditioning:
t11's depth-0 rep32 double-back loss (1319) already exceeds
t10's whole-tree Lmax (1271) and t8's (1225), losses step in
exact v₂ progressions (+421/depth-0 double step), and the
depth-1 halve internal Cantor loss (≥2073 at input loss 996)
is a larger mechanism than the anchors priced — so per-curve
cond2 cost at s≥4 is worse than the t10-based rollout pricing
assumed, and t12 s=7 / t18 s=11 trees should be budgeted
accordingly. Schedule: one diagnostic slot burned, cond2 row
deferred by at least the N=4200 rung, and if N=4200 also
EXIT:4s the reprice sheet's rule is stop-and-report with no
automatic ladder — a real, if bounded, tail. Why only −0.5:
the failure mode is the designed one (refuse rather than
return an unverified half), wall cost to fail was ~76s, tree
shape through depth 1 matches t6/t8/t10 exactly, and the
escalation is priced from the saturated-loss rule rather than
guessed. No driver patch is indicated; pins unchanged.

Net: +1.5 − 0.5 = +1 on both numbers. LTS moves in lockstep:
t12 cond1 is a gate pass, not a packaging-consumable row, and
its GRH label and exporter-asserted witnesses add the same
packaging surface as every t≥9 export; t11's extra diagnostic
rung adds one log to the audit trail, roughly proportional to
its unconditional cost. No LTS-specific premium/discount.

## 2. What did not move (explicit non-moves)

- t11 cond2 (diag or prod): no RESULT at any N; N=4200 diag in
  flight, not counted; do not move again for toy/calib EXIT:0.
- t12 cond2/export→diag→prod: not started in anything counted
  here; cond1 pass earns no cond2 credit.
- t9 rescue: pair-check test B, D1 search, driver
  generalisation all still priced/specified, none landed.
  Still cap #1.
- GRH removal t9–t18/C13/C19: untouched; both landings are
  GRH-conditional and change no label. Certify timeouts stand
  (t12 clgp trivial is uncertified-trivial, not a removal).
- Coleman beyond t8 p3 Stage-1, theory identification
  B1/B2/C1/C2 + S1a/S1b/S1c, assembly wiring/pronic/curve_B,
  C13 [269], C19 isoUsed=1/kerDimUpper=7, t16/t17 iso rows:
  unchanged.
- Cond1 at t14–t18: still unmeasured at full basis (2026-12-19
  cond1=1 lines are the void s=1 form). t12's pass does not
  transfer; it reprices the hazard rate, nothing more.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged from rejudge4: known-
   blocked curve, priced but unexecuted rescue, D1 existence
   depends on unknown rank/image, driver generalisation
   unbuilt. Schedule-and-existence risk.
2. **Cond2 rollout completion + conditioning.** Promoted above
   the cond1 hazard: 1 prod row landed (t10, s=2), 8 curves
   remain, and t11 s=4 already needed an escalation rung past
   its priced N. s=7 (t12) and s=11 (t18) trees are untested
   and now budget-suspect.
3. **Cond1 hazard at remaining full-basis GRH curves.**
   Softened by t12 s=7: residual is t18 s=11 (beyond precedent),
   t14–t17 unmeasured, t16/t17 iso epistemic hazard. A second
   genuine cond1=0 remains a route-level event (−~4+).
4. **GRH removal past t8.** δ≤slack at ~11 curves where
   certify timed out; nothing landed.
5. **Theory identification (B1/B2/C1/C2, S1*) + Coleman
   promotion/assembly + LTS packaging volume.** Finite rows
   still not consumed by the main proof; caps LTS hardest —
   hence ~52%, not ~79%.

## 4. Next estimate moves (pre-registered)

Up: t11 N=4200 diag cond2=1 (small, diag cap as t10; also
retires the stop-and-report tail) then t11 prod cond2=1 +
Q-verifier ok (+~1, second prod row, first at s=4); t9
pair-check test B PASS (small); t9 D1 target hit (+~2–3) or
off-target class + executable finite-index route (+~1–2);
cond1=true at t18 s=11 (+~1, last beyond-precedent curve) or
at t14–t17 full basis (small each, cumulative); t6 Coleman row
PASS; any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one
discharged.
Down: t11 N=4200 EXIT:4 again (−~1, stop-and-report branch:
conditioning model wrong at s=4, reprices all s≥4 trees);
t11 prod genuine cond2 failure (not EXIT:4); t9 search
exhaustion with no class at searched height (−~2–3); cond1=0
at a second curve (−~4+, route-level); δ>slack at a large-t
curve; [269] audit failing; pair-check test B failure (−~2).
Not moves: t12 cond1 re-quoted, t11 diag quoted as prod, more
exports without an s=kerDim cond1 reading, toys/calibrations,
verifier PASSes on counted rows, pricing/spec/reprice sheets
themselves beyond what §1 already charges/credits, docs
fold-in.

## Friction footer

- Trouble: the t11 EXIT:4 and its N=4200 escalation landed
  across the rejudge4→5 boundary, so the "in flight, not
  counted" line had to be redrawn mid-sheet (N=2100 now
  landed-and-priced, N=4200 now the uncounted one); and t12's
  RESULT/verify logs arrived while the t11 reprice sheet was
  the freshest read, tempting a cond2-cost inference from a
  cond1 pass. Held apart: t12 earns hazard credit only, t11
  earns conditioning debit only.
- Guessed: +1.5 for t12 (0.5 above the pre-registered +~1
  band, on largest-s-yet + slack holding simultaneously — if
  that double-counts one export, the honest number is +1 and
  the headline is ~78.5%, i.e. ~79% only by rounding); −0.5
  for EXIT:4 (pre-registered as a non-move for cond2, charged
  only for conditioning/schedule — a stricter reader charges
  0 and lands at ~79.5%); that LTS again moves in lockstep.
- Rule: kept from rejudge3/4 — prior number + what it counted
  + pre-registered triggers stated up front, landings scored
  against those triggers before inventing new ones, every
  RESULT quoted with its disqualifying token in the same
  sentence (GRH-conditional, s=7=kerDim, diag≠prod, EXIT:4≠
  cond2 failure). New: when scoring above a pre-registered
  band, name the extra evidence and the rounding consequence
  in the same paragraph, so the next sheet can claw it back
  if the evidence thins.
