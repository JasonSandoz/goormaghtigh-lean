# lane125_1 harvest (2026-12-22)

Verdict: H2 OPEN, closes=0 (delta 0), delta_paid=t9 only — does NOT
move. Real: lane124_7 t14 FP bin certificate is now Lean-checked
EXIT:0 at d2e1946 (51186168777, axioms standard, sorryAx=0):
binAgg_binsT14=46647789, numeric margin, generic coeff_sum_le /
margin_of_binAgg. Still owed (unchanged from lane124_7 md):
hTerm/hAgg/hS/hCeil discharge and hMargin-variant linkage
consumption — margin_of_binAgg takes them as hypotheses, so no
delta_class payment at t14. Both failures were the same target
pre-fix, fully explained below; no new blocker. Head verified
d2e1946 at harvest start (branch
Goormaghtigh.goormaghtigh_conjecture.R1.H2; shared tree moved on
during harvest, untouched). Canonical md NOT touched, no commit.

## Runs harvested (artifact slot.log, TMPDIR=~/workspace/gh_tmp)

All three: kind=lean, target=drafts/lane124_7_t14_fp.lean,
`timeout 1800 lean -j1 -s65536`, elapsed_seconds=2, and the same
in-file RESULT line (printed even on failure — RESULT alone is
not acceptance; EXIT+axioms decide):
`RESULT lane124_7_t14_fp binAgg=46647789 S_fp=2322740 C_fp=48244128 bin_scaled_margin=726401`

- 51186168777 SUCCESS: head=d2e19463516dbc59b0ed3a7ba645aee609b4297e,
  EXIT:0, elapsed_seconds=2 (wall 0:01.79, max RSS 1846364 KB),
  error:=0, sorryAx=0. Axioms from slot.log verbatim:
  - `'Lane124T14FP.binAgg_binsT14' depends on axioms: [propext, Quot.sound]`
  - `'Lane124T14FP.numeric_margin_t14' depends on axioms: [propext, Classical.choice, Quot.sound]`
  - `'Lane124T14FP.margin_of_binAgg' depends on axioms: [propext, Classical.choice, Quot.sound]`
  - `'Lane124T14FP.coeff_sum_le' depends on axioms: [propext, Classical.choice, Quot.sound]`
  Sole warning: :1069:2 `push_neg` deprecated (cosmetic).
  This fills lane124_7 md `lean_dispatch=PENDING`: dispatch done,
  EXIT:0, standard axioms x4.
- 51185595560 FAILURE: head=03bc52cc7fdebadda0bc099f1bd6dea00e569680,
  EXIT:1, elapsed_seconds=2 (wall 0:02.49), sorryAx=0, axioms
  standard x4 (identical four lines as 51186168777). Sole error:
  `drafts/lane124_7_t14_fp.lean:60:2: error: No goals to be solved`
  — the surplus final `ring` in binAgg_append after `rw [h]`
  already closed the goal (line 60 at 03bc52c). Plus the same
  push_neg deprecation warning at :1070:2.
- 51184973779 FAILURE (the original dispatch): head=
  e2736f89e34dd99e2e416cd0efe4758be15e6bed, EXIT:1,
  elapsed_seconds=2 (wall 0:02.44), error:=10, sorryAx=4.
  Exact error lines: `unknown tactic` x3 at :57:7, :85:53,
  :1074:28 (the three `ring` sites: binAgg_append cons case,
  coeff_sum_le hexp, margin_of_binAgg hexp — file imported only
  Mathlib.Tactic.Linarith), each cascading to `unsolved goals`,
  7 total at :53:18, :44:49, :85:49, :83:6, :68:53, :1074:24,
  :1063:64 (last: margin_of_binAgg ⊢ False). Axioms tainted x4:
  binAgg_binsT14=[propext, sorryAx, Quot.sound], other three
  =[propext, sorryAx, Classical.choice, Quot.sound].

## Fix chain (verified by diff, not just commit messages)

- 51184973779 -> 03bc52c `add Mathlib.Tactic.Ring import` (+1 line
  .lean and .py emitter): correct and sufficient for that failure.
  Evidence: 51185595560 has zero unknown-tactic/unsolved-goals
  errors and standard axioms; the Ring import also exposed the
  previously masked surplus `ring` (with ring unknown, that line
  never errored as no-goals).
- 51185595560 -> d2e1946 `drop surplus ring in binAgg_append`
  (-1 line .lean and .py): YES, addresses it exactly. Target-file
  diff 03bc52c..d2e1946 is only deletion of line-60 `ring` after
  `rw [h]`; 51186168777 same target/kind EXIT:0, error:=0,
  sorryAx=0, axioms unchanged standard x4. No other target change
  between the failing and passing runs.
- Net: three dispatches, two one-line fixes, t14 FP artefact
  banked. Remaining t14 work is mathematical (hTerm interval
  monotonicity, hAgg aggregate identity, hMargin linkage
  variant), not artefact repair. No redispatch needed.

RESULT lane125_1_harvest run51186168777_EXIT0_head_d2e1946_elapsed2s_axioms_std_x4_sorryAx0 run51185595560_EXIT1_head_03bc52c_no_goals_60_2_axioms_std_x4 run51184973779_EXIT1_head_e2736f8_unknown_tactic_ring_x3_unsolved_x7_sorryAx4 fix_d2e1946_addresses_51185595560=yes closes=0 closes_delta=0 delta_paid=t9_only
EXIT:0

## Friction footer
- Trouble: `gh run view --log` tail echo truncated 51184973779 to
  its last error (unsolved goals :1063:64), hiding the 3
  unknown-tactic ring errors; artifact slot.log (6.8K) is
  authoritative and contradicted the --log-only read. Rule:
  harvest failures from artifact slot.log, use --log only for
  target/head identification; RESULT line prints even on EXIT:1
  (all 3 runs), so acceptance = EXIT + axiom lines, never RESULT
  alone. Artifact still bundles whole logs dir (10.9MB/run);
  downloaded to TMPDIR=~/workspace/gh_tmp, slot.log extracted,
  bulk deleted.
- What worked: head-to-head target diff isolated each fix to one
  line, making fix attribution exact without a local Lean run.
