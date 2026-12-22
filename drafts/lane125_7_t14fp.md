# lane125_7 t14 FP follow-through (2026-12-22)

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — does NOT move.
Real: t14 FP bin certificate Lean artefact now EXIT:0 at head
d2e1946 (run 51186168777), RESULT + standard axioms, after the
surplus-`ring` drop. Prep/owed unchanged: hTerm/hAgg discharge and
hMargin-variant linkage consumption (lane124_7); delta_paid t14=0.**

## Follow-through

- Head verified: branch Goormaghtigh.goormaghtigh_conjecture.R1.H2
  at d2e1946, matching origin (shared tree; only this file touched).
- Prior slot 51185595560 (@03bc52c, target
  drafts/lane124_7_t14_fp.lean, kind=lean): EXIT:1, sole error
  `lane124_7_t14_fp.lean:60:2: No goals to be solved` (surplus
  `ring` in binAgg_append); axioms already standard, RESULT present.
  d2e1946 dropped that `ring` in both .lean and generator .py.
- Redispatch dedupe: run 51186168777 was already dispatched at
  exactly d2e1946 for exactly drafts/lane124_7_t14_fp.lean
  (created 2026-12-22T22:26:26Z, just after the d2e1946 commit)
  before this lane ran, so no duplicate slot was dispatched;
  that run is harvested here instead. Same target/kind/ref as
  lane124_7 prescribes (heavy-slot, kind=lean,
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2).
- Harvest (gh run view --log, slot.log tail):
  - target: drafts/lane124_7_t14_fp.lean, kind: lean
  - head: d2e19463516dbc59b0ed3a7ba645aee609b4297e
  - elapsed_seconds: 2, EXIT:0, conclusion success
  - RESULT lane124_7_t14_fp binAgg=46647789 S_fp=2322740
    C_fp=48244128 bin_scaled_margin=726401
  - Axioms: binAgg_binsT14 [propext, Quot.sound];
    numeric_margin_t14, margin_of_binAgg, coeff_sum_le each
    [propext, Classical.choice, Quot.sound]. sorryAx=0;
    sorry/native_decide/admit grep in target = 0.
- No new error, so no minimal fix needed; target file untouched
  by this lane. Caps frozen, GHA only, no local Lean.

## What this buys / does not buy

Buys: chunked bin aggregate (binAgg_binsT14=46647789),
numeric_margin_t14, bin_margin_t14=726401 scaled (0.692750),
and generic coeff_sum_le / margin_of_binAgg are kernel-checked
with standard axioms. Does not buy: delta_paid at t14 — hTerm
(pointwise interval bound via logNatLower/fStep monotonicity)
and hAgg (bin counts = witness aggregate) remain named owed
hypotheses, and consumption still needs the hMargin variant of
delta_class_le_of_linkage (literal hC guard-dead at t14,
p<2^20 margin -4802752, lane124_7).

RESULT lane125_7_t14fp slice=t14 target=drafts/lane124_7_t14_fp.lean head=d2e1946 prior_run=51185595560_EXIT1_no_goals redispatch_run=51186168777_deduped EXIT=0 elapsed_s=2 binAgg=46647789 S_fp=2322740 C_fp=48244128 bin_scaled_margin=726401 axioms=standard_x4 sorryAx=0 delta_paid=0 closes=0
EXIT:0

## Friction footer
- Trouble: redispatch had already happened (51186168777 @d2e1946,
  EXIT:0) before this lane started; brief did not name it.
  Rule: before dispatching, list recent heavy-slot runs at head
  and match target in slot.log — dedupe saved a duplicate slot.
- What worked: prior EXIT:1 was a single surplus tactic with
  axioms/RESULT already clean, so the 1-line drop closed the
  artefact in a 2s slot; no fix iteration needed here.
- Note: lane124_7 md still says lean_dispatch=PENDING; this file
  supersedes that line (coordinator folds canonical md).
