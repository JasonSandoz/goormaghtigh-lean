# H2 estimate re-judge 7 — 2026-12-20 ~02:48 PST (swarm28 9/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge6_20261220.md`
(~02:41 PST) at **~78.5% unconditional (72–85%) / ~51.5%
LTS-submittable (45–58%)**, which counted t14 full-basis
cond1=1 at s=6 and the t11 second EXIT:4 at N=4200, and
explicitly did not count the t15 v3 export then in flight.
This sheet prices exactly that landing: **t15 full-basis
cond1=1 at s=5**. The t16 v3 export launched 10:48:20Z
(`drafts/pari_20261220_t16_selmer_v3.log`, no RESULT, no EXIT
line at check) is in flight and is not counted; nor is any
halving/cond2, Coleman, t9-rescue, or GRH-removal landing,
none of which has occurred since rejudge6.

## Headline

- **~79% unconditional** (range 73–85%), up from ~78.5%.
- **~52% LTS-submittable** (range 46–58%), up from ~51.5%.

Net +0.5/+0.5: rejudge6 §4's pre-registered up-trigger
("cond1=true at t15–t17 full basis (small each, cumulative)"),
scored at +0.5, the same small unit as t14. The cond1 hazard
cap softens for the fifth consecutive full-basis pass at
s≥4 (t11 s=4, t12 s=7, t14 s=6, now t15 s=5, on top of C19
s=6), and the measured set now covers every Branch A curve
except t16/t17 (iso-epistemic) and t18 (s=11, beyond
precedent). Nothing else moved: the t11 STOP/veto still
freezes the cond2 queue this pass would staff, t9 rescue is
still cap #1, and the GRH label is unchanged — so the move
is deliberately one small unit and the range shifts up only
at its floor.

## 1. What moved

### 1.1 t15 full-basis cond1=1 at s=5 (+~0.5)

Landed: `RESULT t15_selmer schemaVersion=2 rank=33 kerDim=5
threshold=12 slack=7 kerDimUpper=5 gate=PASS_threshold
Md0ok=1 kerEqD0=0 certOk=1 certifyMode=0 certifyResult=0
sigma_rank=31/31 cond1=1 g0ok=1 isoUsed=0 depUsed=0
clgp=[1, [], []]`, EXIT:0
(`drafts/pari_20261220_t15_selmer_v3.log`), verifier PASS
0 errors / 3 warnings, VERIFY_EXIT:0, with
`sigmaCols=5 kerDim=5 s=5`, ambientDim=38, rank(M)=33
(`drafts/t15_v3_verify.log`). Disqualifying tokens in the
same sentence: **GRH-conditional** (certifyMode=0/
certifyResult=0, clgp trivial but uncertified, certify
unattempted at t15; verifier: "class/units
GRH-CONDITIONAL"), and 6 quadpair + 6 divpoly witnesses
exporter-asserted with only shape + norm-square + bounded
Hensel re-search independently rechecked, plus the
fieldDisc-cofactor warning. This is a gate pass at full
basis, not a t15 closure, not a cond2 row, and not GRH
removal.

Scored +0.5, for stated reasons. For: slack=7 (kerDim 5 ≤
threshold 12) is the fattest margin yet anywhere in the
family, so t15 needs no kerDim rescue and has the most δ
headroom for the eventual GRH-removal route; the START
header records "norm-audit corrected", discharging the
specific flag that put t15 at hazard rank 4= in
`drafts/cond1_hazard_screen.md` (wrong least-nonsquare
entries, span-full) — the measured kernel is the audited
one, not merely a computed one; isoUsed=0/depUsed=0, so
unlike the coming t16/t17 readings this pass is complete,
not shrunk-kernel; and the clgp discriminator survives
another trial (t9, the sole genuine cond1=0, remains the
clgp-order-2 curve; t11/t12/t14/t15 all trivial). Against
more: s=5 is well inside already-measured precedent
(C19/t14 s=6, t12 s=7), so unlike t12 it shrinks no
"beyond precedent" region — t18 s=11 still stands alone
there, and t16/t17's iso epistemic hazard is untouched by
a clean pass elsewhere; GRH label unchanged; and per
`drafts/t15_halving_diag_pricing.md` the priced t15
diagnostic (N=9000) inherits the t11 veto (Gate B FIRED)
behind t12/t14 and does not leapfrog them, so the pass
banks hazard evidence but unlocks no immediate spend.
Cond1 pass ≠ cheap cond2, again.

Net +0.5 on both numbers. LTS moves in lockstep: t15 cond1
is a gate pass, not a packaging-consumable row, and its GRH
label and exporter-asserted witnesses add the same
packaging surface as every t≥9 export. No LTS-specific
premium/discount.

## 2. What did not move (explicit non-moves)

- t15 cond2 (diag or prod): priced at N=9000, veto-blocked
  (Gate B); cond1 pass earns no cond2 credit and staffs no
  spend while the veto stands.
- t11 cond2: still STOP after the second EXIT:4; no route
  decision landed since rejudge6, so no latency charge yet
  either — rejudge6 §4's −~0.5 latency trigger needs the
  freeze to persist across further swarms, and one swarm
  is not that.
- t16 cond1: export in flight (s=3 expected, iso-star),
  uncounted until RESULT + verifier PASS land together;
  when it lands it will still carry the isoUsed epistemic
  caveat, so expect less than the clean +0.5 unit.
- t9 rescue: pair-check test B, D1 search, driver
  generalisation all still priced/specified, none landed.
  Still cap #1.
- GRH removal t9–t18/C13/C19: untouched; t15 is
  GRH-conditional and changes no label. Slack=7 is headroom
  for a future δ≤slack argument, not a removal.
- Coleman beyond t8 p3 Stage-1, theory identification
  B1/B2/C1/C2 + S1a/S1b/S1c, assembly wiring/pronic/curve_B,
  C13 [269], C19 isoUsed=1/kerDimUpper=7, t16/t17 iso rows:
  unchanged.
- Cond1 at t16–t18: still unmeasured at full basis
  (2026-12-19 cond1=1 lines are the void s=1 form). t15's
  pass does not transfer; it reprices the hazard rate,
  nothing more. Remaining exposure is now concentrated:
  t18 s=11 (beyond precedent) plus the two iso curves.

## 3. Caps (why not higher), binding order

1. **t9 rescue execution.** Unchanged: known-blocked
   curve, priced but unexecuted rescue, D1 existence
   depends on unknown rank/image, driver generalisation
   unbuilt. Schedule-and-existence risk.
2. **Cond2 rollout completion + conditioning + veto.**
   Unchanged since rejudge6: 1 prod row landed (t10, s=2),
   t11 STOP with a decision owed, t12/t14/t15 trees priced
   but veto-frozen, per-curve conditioning unpriceable by
   formula. Partly a decision-latency risk, not only CAS.
3. **Cond1 hazard at remaining full-basis GRH curves.**
   Softened again by t15 s=5: residual is t18 s=11
   (beyond precedent) and t16/t17 iso epistemic hazard.
   A second genuine cond1=0 remains a route-level event
   (−~4+), now with fewer curves left to produce it.
4. **GRH removal past t8.** δ≤slack at ~11 curves where
   certify timed out; t15 slack=7 helps that curve's
   arithmetic, nothing landed.
5. **Theory identification (B1/B2/C1/C2, S1*) + Coleman
   promotion/assembly + LTS packaging volume.** Finite
   rows still not consumed by the main proof; caps LTS
   hardest — hence ~52%, not ~79%.

## 4. Next estimate moves (pre-registered)

Up: t16 or t17 cond1=true at full basis (small each, less
than +0.5 while iso rows stand; full unit only with iso
rows replaced/justified); cond1=true at t18 s=11 (+~1, last
beyond-precedent curve, closes cap 3's computed part);
t11 stop lifted by a documented decision with a priced
route (small — decision alone, no row) then t11 diag
cond2=1 (small, diag cap as t10) and prod cond2=1 +
Q-verifier ok (+~1, second prod row, first at s=4); veto
lift + t12/t14/t15 diag cond2=1 (small each, first s≥5
tree); t9 pair-check test B PASS (small); t9 D1 target hit
(+~2–3) or off-target class + executable finite-index
route (+~1–2); t6 Coleman row PASS; any δ≤slack GRH
removal at t9+; B1/B2/C1/C2 any one discharged.
Down: t11 route decision deferred while rollout stays
frozen across further swarms (−~0.5, latency becoming
schedule); instrumented diagnosis showing intrinsic (not
bookkeeping) loss at rep32 (−~0.5–1, algorithm switch
forced); t12/t14/t15 diag EXIT:4 once veto lifts (−~1
each, conditioning not t11-specific); t9 search exhaustion
with no class at searched height (−~2–3); cond1=0 at a
second curve (−~4+, route-level; t18 the likeliest
remaining candidate); δ>slack at a large-t curve; [269]
audit failing; pair-check test B failure (−~2).
Not moves: t15 cond1 re-quoted, t11 diag quoted as prod,
more exports without an s=kerDim cond1 reading, toys/
calibrations, verifier PASSes on counted rows, pricing/
spec/diagnosis sheets themselves beyond what §1 already
credits, docs fold-in.

## Friction footer

- Trouble: rejudge6 left t15 as "in flight, uncounted" and
  its pricing sheet still describes the export as running
  with Gate A unmet, while the t16 export started before
  this sheet was written — same three-generation
  in-flight/landed/counted tangle as last sheet, one curve
  further along. Held apart: t15 counted (RESULT + verify
  together), t16 named uncounted, pricing sheet quoted
  only for the veto and N it records.
- Guessed: +0.5 for t15 (same small unit as t14 — slack=7
  and the discharged norm-audit flag argue for more,
  s=5-inside-precedent and the veto blocking spend argue
  for less; a reader weighting the audit discharge charges
  +1 and lands at ~79.5%); range floor +1 with ceiling
  held, on hazard concentration rather than hazard removal;
  that LTS again moves in lockstep; that one swarm of
  veto persistence does not yet fire the latency trigger.
- Rule: kept from rejudge3/4/5/6 — prior number + what it
  counted + pre-registered triggers stated up front,
  landings scored against those triggers before inventing
  new ones, every RESULT quoted with its disqualifying
  token in the same sentence (GRH-conditional, s=5=kerDim,
  isoUsed=0, EXIT:4≠cond2 failure, STOP≠failure). New:
  when a curve's hazard-screen flag is discharged before
  its measurement (here norm-audit corrected), say so in
  the scoring paragraph — a pass on an audited kernel is
  worth more than the same pass on a flagged one, and the
  next sheet should not have to re-derive which it was.
