# H2 estimate re-judge 2 — 2026-12-20 ~02:10 PST (swarm19 9/10)

Scope: this file only. No Lean, no git, no heavy CAS; nothing
committed/pushed/submitted. Judgement estimate, not a result.
H2 remains **open**. Prior: `drafts/estimate_rejudge_20261220.md`
(swarm17, ~02:00 PST) at **~78% unconditional / ~50%
LTS-submittable**, which already counted t6/t8 prod cond2,
C19 prod cond2 (GRH=1, isoUsed=1), the checked cond2 Lean
bridge (C7/C13/t6/t8), and t4/t5 v3 unconditionality. This
sheet counts only what landed after that: t5 prod cond2,
first Coleman row (t8 p3), t10 v3 Selmer export. A t9 v3
export was in flight at writing (log tail mid-local-rows, no
RESULT) and is **not** counted.

## Headline

- **~81% unconditional** (range 75–86%), up from ~78%.
- **~54% LTS-submittable** (range 47–60%), up from ~50%.

Both moves were pre-registered as "up" triggers in the prior
sheet (first real Coleman row; t5 diag PASS → priced prod).
t10 was not pre-registered and earns only a fraction of a
point: it is an enabling export, not a cond2 row. The caps
in §3, not effort, set the ceiling.

## 1. What moved

1. **t5 prod cond2 — last unconditional cond2 hole closed.**
   Diag N=1400/1410 PASS (`LMAX 854`) priced prod at
   N=ceil10(854+28+15)=900; prod landed
   `RESULT stoll_q t=5 s=2 cond2=1 tag=q_computed depth=4
   |Y|=4 N=900/910 stable=1 constancy=mod4 calib=1
   GRH=unknown isoUsed=0`, EXIT:0, 11.6s
   (`halving_t5_prod_v6_n900_20261220.log`), Q-verifier
   `ok=1 VERIFY_EXIT:0` (`stoll_q_t5_verify.log`).
   Unconditionality is the v3 certify=1, never the driver
   tag. With C7/t4 vacuous and t6/t8 prod, every
   unconditional curve now has cond2 settled at finite-row
   level; the earlier EXIT:4 repricing stop is retired, not
   merely bypassed. Caveats travelling with the quote:
   second kernel vector UNIDENTIFIED, disk/slice scope as
   pinned, and one unreconciled detail — prod log tail says
   `LMAX 851` vs diag `854`, while the predraft acceptance
   gate (`t5_prod_sheet_predraft.md` §3.3) required equality.
   Depth/|Y|/stability/verifier all match, so this reads as
   an extraction-definition discrepancy to reconcile in
   writing, but until reconciled t5 is counted at slightly
   less than full weight — that discount is in the +3, not
   hidden by it.
2. **First real Coleman row: t8 p3 Stage-1 export PASS.**
   `RESULT exit=0 schema=coleman_d0/v2 t=8 p=3
   gate=alpha0_hol_mod3=1 kernel_dim=13 alpha0_pass_rows=1
   prec=10 guard_prec=15 stable=1 ortho=1 elapsed=29.08`,
   EXIT:0 (`coleman_t8_p3_export_20261220.log`); strict
   validator PASS, `FULL_STAGE1_EXPORT` shape, export sha256
   pinned (`coleman_t8_p3_validate_20261220.log`); self-tests
   EXIT:0. This retires the prior sheet's cap 3 in its
   strongest form ("endgame has never run end-to-end on one
   curve / unpriced"): the α₀-unit gate passes on an
   unconditional curve, guard-stable, in 29s — Coleman rows
   are cheap and the t6 p5 analogue is now fully specced
   (`coleman_t6_exporter_spec.md`, incl. the PATH/gap lesson
   from the first t8 launch failure). Hard ceiling on the
   credit: **Stage-1, necessary-not-sufficient**. Membership
   promotion, identification, and Lean Coleman instantiation
   are untouched; no true-Ann claim; validator does not check
   basis-factor units for the emitted shape (eyeball pins
   owed per `coleman_t8_p3_gate_audit.md` §1.3/§3).
3. **t10 v3 Selmer export landed, GRH-conditional.**
   `RESULT t10_selmer … rank=37 kerDim=2 threshold=7 slack=5
   kerDimUpper=2 gate=PASS_threshold Md0ok=1 kerEqD0=0
   sigma_rank=21/21 cond1=1 g0ok=1 isoUsed=0 depUsed=0
   certifyMode=0 certifyResult=0`, EXIT:0
   (`pari_20261220_t10_selmer_v3.log`); verifier PASS,
   VERIFY_EXIT:0, 3 warnings (`t10_v3_verify.log`): class/
   units GRH-conditional, unresolved disc cofactor check,
   quadpair/divpoly witnesses exporter-asserted (β∈Im δ_v
   not independently rechecked). Value: the cond2 rollout's
   first GRH-labelled curve now has its full-basis JSON, so
   diag→prod halving is staffable, and kerDim/slack match
   the 2026-12-19 matrix exactly — no shape surprise at the
   first t≥9 export. Non-value: no cond2 row yet, no GRH
   removal (certify skipped by design), and cond1 here does
   not upgrade any label.

Why +3/+4 and not more: items 1–2 retire *mechanism* risk
(cond2 at every unconditional curve; Coleman gate real and
cheap) but almost no *coverage* risk — nine GRH curves still
lack prod cond2 (`cond2_rollout_remaining.md` §0: t9–t12,
t14–t18), and no theory field moved. LTS gains slightly more
because a Stage-1 Coleman artifact + complete unconditional
cond2 layer is exactly what packaging consumes; unconditional
still waits on GRH removal past t8, where nothing landed.

## 2. What did not move (explicit non-moves)

- GRH removal t9–t18/C13/C19: no δ≤slack landing; certify
  timeouts stand (caps not silently extendable). t10's
  export is GRH-conditional and changes no label.
- Cond2 prod at any t≥9: still zero. t10 export ≠ cond2;
  diag/prod halving unrun, depth/loss at e≥19 unmeasured.
- Coleman beyond Stage-1: membership promotion, true-Ann
  assembly, t6 exporter unwritten (spec only), Lean
  instantiation — all open.
- Theory identification B1/B2/C1/C2 + S1a/S1b/S1c: open;
  finite rows (cond2, Coleman) are not yet consumed by the
  main proof. Assembly wiring / pronic / `curve_B`: open.
- C13 [269] audit, GRH_class; C19 isoUsed=1 /
  kerDimUpper=7; t16/t17 iso rows; t15/t18 norm-test audit:
  unchanged.
- t5 LMAX 851-vs-854 reconciliation: owed (see §1.1).

## 3. Caps (why not higher), binding order

1. **Cond2 rollout, nine GRH curves.** Mechanism proven at
   t5/t6/t8 (depth 4, N=610–1280, loss non-monotone) and
   Branch B, but each of t9–t18 is its own export→diag→prod
   sequence on one heavy-CAS slot, scaling past t8
   unmeasured. One genuine cond2 failure (not EXIT:4 guard
   refusal) forces parity/two-cover fallback — most of the
   missing ~19%.
2. **GRH removal past t8.** δ≤slack must succeed at ~11
   curves where certify already timed out. Negative slack
   at one large-t curve stalls unconditional there.
3. **Theory identification (B1/B2/C1/C2, S1*).** If
   transcribed finite statements don't identify with
   Stoll's hypotheses as needed, cond2 + Coleman rows are
   inert. Caps both numbers; caps LTS hardest.
4. **Coleman promotion/assembly.** Stage-1 row exists;
   promotion to true-Ann and Lean instantiation have never
   run. Cheaper than feared after t8, still unproven.
5. **LTS packaging volume** (theory-field formalisation,
   assembly wiring): LTS inherits every cap above at full
   strength plus its own — hence ~54%, not ~81%.

## 4. Next estimate moves (pre-registered)

Up: cond2 prod at any t≥9 (first GRH-labelled prod row;
depth/Lmax scaling evidence); t6 Coleman row PASS (second
unconditional curve, c0/ramified-disk shape); Coleman
membership promotion or Lean instantiation EXIT:0 on any
curve; any δ≤slack GRH removal at t9+; B1/B2/C1/C2 any one
discharged; t5 LMAX reconciliation written (small).
Down: genuine cond2 failure at any curve; δ>slack at a
large-t curve; Coleman intersection-empty at t6 with no
polygon rescue; [269] audit failing; t5 LMAX gap turning
out to be a tree-completeness bug.
Not moves: more exports alone (t9/t11 JSONs), diags quoted
as prod, calibrations/toys, verifier PASSes on counted
rows, specs/sheets, docs fold-in.

## Friction footer

- Trouble: three landings in ~10 minutes meant the prior
  estimate, the rollout sheet ("t10 JSON absent"), and the
  t5 predraft ("not runnable") were all stale on arrival;
  only log tails + verifier logs were current. The t5
  LMAX 851/854 mismatch is visible only by comparing two
  log tails — no sheet records it, and the predraft gate
  that would have caught it was never marked discharged.
- Guessed: that 851-vs-854 is extraction-definition noise
  rather than a completeness bug (depth/|Y|/nodes/verifier
  all agree); the +3/+4 split between mechanism-retirement
  and coverage risk.
- Rule: every prod acceptance writes its gate checklist
  (incl. Lmax equality) into the prod log tail or a
  same-turn sheet, discharged or flagged — a gate stated
  in a predraft and never revisited is indistinguishable
  from a gate passed. Estimate sheets keep stating prior
  number + what it already counted (worked: no
  double-counting this round).
