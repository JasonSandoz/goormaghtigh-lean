# after_coleman — Coleman lane execute-or-STOP trigger (swarm13 9/10)

Scope: ONLY this file. No Lean/git/heavy CAS run by author.

## State quoted whole

H2 OPEN, ~81% unconditional / ~55% LTS-submittable (judgement,
unchanged). Leaf order: R1.H2.R1.H1 (Branch A, y≡0 mod 6) first,
then R1.H2.R1.H2 (Branch B), then R1.H2.R2, then R1.H2.R3 last
(held). Nothing solved, nothing uploadable to Left to Solve.

Coleman: Stage-1 exports = 4 (C7/C13/C19/t8); promotions /
true-annihilator / Coleman-closed = 0. t8 finite layer checked
EXIT:0 (`drafts/h2_coleman_t8_finite.lean`, sha `ba005bcd…`),
gate = alpha0-unit (`alpha0_hol_mod3=1`, c_e not needed, j0
unused); t8 promotion blocked on MAIN_LABELS (2 label fixes +
11 main picks: L1/L3/S1a/S1b/S1c/shape/B1/B2/fused-field/build).
t10/t11/t12/t14 cond2 landed (GRH-conditional, Stage-1 halving,
verifier ok=1) but Coleman Stage-1 absent all four. t15 B diag
EXIT:4 at N=6200 ceiling (precision exhaustion, loss 6306
censored; no rerun/higher N authorised — Jason decision priced:
structural loss vs raise ceiling vs defer/leapfrog t18). t9
cond1=0 genuine (paircheck PASS `v_all_plus=1 d0_pattern_ok=1
calls=38`), enlarged-Γ repair owed before t9 Coleman. j0
criterion banned; every brief/export carries `gate=` on integral
`c_e` Newton polygon or alpha0-unit, never α_j patterns alone.
Labels travel whole: GRH-conditional where certify absent,
Stage-1 ≠ true-Ann, δ_class unbounded (tightest slack B=2,
t9/t12), δ_unit=0.

Pre-state re-measured at head `df1dbdf`: workflow
`.github/workflows/heavy-slot.yml` `grep -c sage` = 0 — Sage
kind patch unapplied, no Sage-on-GHA smoke artefact exists.
Coleman production therefore cannot dispatch yet; this sheet
does not change that.

## After order (artefact gates, main executes)

0. **Sage-on-GHA smoke first.** Apply Sage workflow patch
   (count-asserted edit, YAML gate, push R1.H2 + workflow-only
   R1.H1 default-branch copy), dispatch t8 re-export smoke:
   kind=sage, inner cap900 frozen, timeout_minutes=60 install
   headroom only. PASS is conjunctive from artefact slot.log:
   EXIT:0 + RESULT + export JSON in artefact + `kernel_dim=13`
   + `alpha0_hol_pass_rows=1` + Sage 10.10 + head sha. Missing
   RESULT = failure (GP/Sage green ≠ pass). One fix per smoke;
   rollback after two toolchain failures. No production dispatch
   before smoke PASS.
1. **t8 promotion template.** Main fills MAIN_LABELS (2 fixes +
   11 picks) → fused emit `--check` PASS → serialized/GHA Lean
   check EXIT:0 → axioms scratch ⊆ {propext, Classical.choice,
   Quot.sound} + mutations binding → docs fold same turn.
   Promotions count moves 0→1 only on that bundle.
2. **Stage-1 exports, parallel per-target on GHA:** t10 p=3 →
   t5/t6 p=5 (3∣t multi-disk, one row gates all disks,
   intersection dimension first) → t12 p=5 → t14/t11 p=3.
   Each: RESULT + export JSON sha256 + validator + mutation +
   log, prec10 frozen, gate= field stated, scaled monic model /
   2g basis / A_full+A_hol pins from t8 template. Stage-1 is
   necessary-not-sufficient; never quoted as closure.
3. **Promotions true-Ann-first**, template order as exports
   land. C13/C19 promotions label-gated ([269] completeness,
   δ_class≤8, kerDimUpper=7 for C19) and behind Branch A leaf
   per one-reduction-at-a-time; Branch B Coleman does not jump
   the queue.
4. **t15–t18/t9 Coleman gated:** t15 on Jason ceiling decision,
   t18 diag (DIAG_N=7500 band-top arming) → t16/t17 isoUsed=2
   discharge before halving, t9 on enlarged-Γ D1 + cond2.
   Caps frozen (diag/prod 1800, N ceilings as authorised);
   no in-slot raise.
5. **Assembly `curve_A ≤19`** only after δ_class≤slack and
   true-Ann promotions; B1/B2/C1/C2 theory fields remain
   labelled blockers until discharged, never transcription-
   filled. R3 spend/submit needs Jason approval.

## Ceiling

Smoke PASS proves venue only. Stage-1 exports close no curve.
No LTS upload from Coleman alone; solved-leaf bar is checked
EXIT:0 + standard axioms + LTS lint + zero labelled debt/GRH.

## Do-not list

No j0 gate. No cap/prec raise in-slot. No Branch B jump ahead
of R1.H2.R1.H1. No new Coleman prep sheet after this one until
a gate log lands or a dated STOP is recorded in STATUS.

## Friction footer

Trouble: Coleman lane prep:gate failure — ≥8 prep sheets
(next/then/now/go/do/run/exec/gate/fold) with zero smoke logs,
zero promotions; each sheet's expiry clause breached by staffing
the next, including this one (logged, not excused). Root cause:
main-held workflow patch + MAIN_LABELS picks never executed
while swarm kept staffing the lane. Rule: a lane blocked on a
main-held edit gets ONE execute-or-STOP trigger sheet, then is
returned unstaffed until the gate artefact (smoke slot.log) or
a dated STOP lands; freed swarm slots move to unblocked lanes
same swarm. Expected effect: prep:gate → ≥1 gate log per lane
per swarm. Measure next swarm by artefact kind: target ≥1
Coleman gate log, 0 new Coleman prep sheets; lanes staffed past
expiry target 0. Keep/revise/prune this rule on that measure.
