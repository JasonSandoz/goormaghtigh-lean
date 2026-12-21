# H2 estimate re-judge — 2026-12-20 ~02:00 PST (swarm17 8/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Sources: `drafts/status_2217.md` (01:49 PST
update, incl. its owed-re-judgement note), cond2 logs/verifier
logs named below, `drafts/branchB_cond2_closeout.md`,
`drafts/next_cas_lane_order.md`.

## Headline

- **~78% unconditional** (range 72–83%), up from swarm12's held
  ~73% (itself up from ~68% at 2026-12-19 22:03 PST).
- **~50% LTS-submittable** (range 43–56%), up from swarm12's
  ~43% (from ~38% at 22:03 PST).

Both moves are earned by named landings, not by elapsed effort.
Neither number is a closure claim; the caps in §3 are why
neither is higher, and they bind harder than the wins push.

## 1. What moved since swarm12's 73/43

1. **t6 prod cond2, unconditional curve.** N=610,
   `cond2=1 depth=4 |Y|=4 stable=1 constancy=mod4 calib=1
   GRH=unknown isoUsed=0`, EXIT:0
   (`halving_t6_prod_v6_n610_20261220.log`), Q-verifier ok=1.
   Unconditionality is the separate v3 certify=1, never the
   halving tag. First Branch A cond2 row.
2. **t8 prod cond2, unconditional curve.** N=1280, same shape,
   EXIT:0 (`halving_t8_prod_v6_n1280_20261220.log`), verifier
   ok=1, export sha256 pinned. The N=1400 diag stays diag.
3. **Cond2 Lean bridge checked.** `h2_stoll_cond2_bridge.lean`
   (C7/C13/t6/t8) EXIT:0 in 10s, axioms ⊆ {propext}
   (`check_20261220_cond2_bridge_t6t8.log`,
   `check_20261220_cond2_t6t8_axioms.log`). Transcription gap
   for t6/t8 is closed — but the bridge proves transcribed-list
   finite statements only; theory identification is untouched.
4. **C19 prod cond2 landed after status_2217's 01:49 update.**
   `halving_c19_prod_v6_n200_20261220.log` ends
   `RESULT stoll_q t=19 s=6 cond2=1 tag=q_computed depth=1
   |Y|=4 N=200/210 stable=1 constancy=mod8 calib=1 GRH=1
   isoUsed=1`, EXIT:0, 700.3s, Lmax 91; `stoll_q_c19_verify.log`:
   verifier ok=1, VERIFY_EXIT:0. This is exactly the named
   estimate move status_2217 pre-registered ("C19 prod N=200
   cond2 PASS + verifier ok; diag N=500 alone does not move
   it"). Quote whole: **GRH-conditional ambient, isoUsed=1,
   kerDim=6 / kerDimUpper=7** — never unconditional, never bare.
   Branch B cond2 finite evidence is now complete at all three
   curves (C7 vacuous/unconditional, C13 q_computed GRH=1 with
   [269] audit owed, C19 prod GRH=1 isoUsed=1).
5. **t4/t5 v3 unconditional** (certify=1, verifier PASS, sigma
   uniformity closed at t4) — already partly in swarm12's
   number; counted here only as de-risking the small-t end.

Why only +5/+7: items 1–4 retire *mechanism* risk (halving
works at depth 4 on Branch A, at s=6 on Branch B, transcription
checks in seconds) but retire almost no *coverage* risk — see
caps. LTS moves slightly more than unconditional because the
checked bridge + complete Branch B finite layer is precisely
the kind of artifact LTS packaging consumes, whereas
unconditional still waits on GRH removal everywhere past t8.

## 2. What did not move (explicit non-moves)

- t5 cond2: diag N=460/500/590 all EXIT:4 depth1, reruns
  exhausted, **no cond2 claim**. Guard success, not failure —
  but t5 is now the only unconditional curve with a priced-and-
  refused cond2, and repricing (N=1400 diag queued) is unrun.
- No real Coleman row on any curve. Stage-1 rows remain
  necessary-not-sufficient; true-Ann assembly unstarted at
  named-row level (t8 p3 queued, t6 exporter unwritten).
- C13 class half: GRH_class=open; [269] omission audit owed.
  C13 cond2 does not upgrade either.
- GRH removal t9–t18/C13/C19: certify route timed out
  (C13 3600s, t9–t12 900s caps — do not silently extend);
  δ≤slack route is the plan, not a landed result.
- Theory fields B1/B2/C1/C2 + S1a/S1b/S1c identification:
  open. This is the single largest LTS cap.
- Assembly wiring / pronic bridge / `curve_B` instantiation:
  open. Finite rows are not yet consumed by the main proof.

## 3. Caps (why not higher)

Unconditional ~78% is capped by, in binding order:

1. **Cond2 rollout t9–t18 (10 curves) + t4 + repriced t5.**
   Mechanism proven, but Branch A depth-4 loss grows with t
   (t6 N=610, t8 N=1280; scaling past t=13 unpriced) and each
   curve is a separate diag+prod pair on the one heavy-CAS
   slot. A single curve where cond2 genuinely fails (not
   EXIT:4 guard refusal) forces parity/two-cover fallback —
   that tail is most of the missing 22%.
2. **GRH removal past t8.** δ≤slack must work at ~12 curves
   where certify already timed out. If slack is negative at
   even one large-t curve, unconditional stalls there.
3. **Coleman true-Ann assembly.** Zero named rows; the
   endgame argument has never run end-to-end on one curve.
   Until C7 (vacuous cond2, unconditional) or t8 produces a
   real row, this is unpriced theory+computation risk.
4. **Theory identification (B1/B2/C1/C2, S1*).** If the
   transcribed finite statements don't identify with Stoll's
   hypotheses as needed, cond2 rows are inert. Caps both
   numbers; caps LTS hardest.

LTS ~50% additionally capped by: packaging/theory-field
formalisation volume, assembly wiring, and the fact that LTS
needs the *whole* chain submittable, so it inherits every
unconditional cap at full strength plus its own.

## 4. Next estimate moves (pre-registered)

Up: first real Coleman row (t8 p3 or C7 fused field);
t5 N=1400 diag PASS → priced prod; t4 cond2; any GRH removal
(δ≤slack) landing at t9+; B1/B2/C1/C2 any one discharged;
cond2 prod at any t≥9 (scaling evidence past t8).
Down: cond2 genuine failure at any curve; δ>slack at a
large-t curve; Coleman row contradicting Stage-1 shape;
[269] audit failing to justify omission.
Not moves: more calibrations/toys, diag quoted as prod,
EXIT:4s, verifier PASSes on already-counted rows, docs fold-in.

## Friction footer

- Trouble: status_2217 (01:49) already declared C19 prod
  "running, no result" while its log had landed PASS by
  ~01:58 — estimate briefs must re-read the newest log tail,
  not trust the status sheet's in-flight labels. Also the
  prior estimate chain (68/38 → 73/43) lives only inside
  status sheets/memory, so re-judging required reconstructing
  what swarm12 had already counted to avoid double-counting
  t4/t5.
- Rule: every estimate sheet states prior number + date +
  what it already included, and checks tails of any log the
  status sheet calls "running" before writing. Expected
  effect: moves attributed once, landed results never missed
  or double-counted.
