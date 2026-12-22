# swarm117 lane72 — review of t12 F5 fixed text (G1–G5 audit)

Date: 2026-12-21. Review only: no execution, Lean, GHA, or git;
this file is the only write. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH=1. Audited: `drafts/swarm117_t12_f5_fixed.md` (exact R9/R10,
R3 amendment, consequential edits §2, alternates §3) against
`drafts/swarm117_t12_f5_review.md` G1–G5 + its two minor pins,
with `drafts/swarm117_t12_ratify_fixed.md` R1–R8 and
`drafts/swarm117_t12_dispatch_spec.md` §§1/2/4/5/6 as the
collision surface.

## Verdict

**Record-ready modulo the two priced exceptions** — main
explicitly accepting **backstop-450 occupancy** and **peak-10
concurrency** (or selecting the pure-A / V2 alternate text in
§3 of the fixed draft, which needs no redraft). G1–G5 are each
genuinely applied, not merely cited; both minor pins (verifier
cap must bite; wrapper kills the process group) are in the
text. Two mechanical fold clauses (H1–H2 below, exact wording
supplied) should ride in the same sign-off; neither reopens a
design choice, a count, a denominator, a screen, a subset cap,
or null wording. Dispatch then waits only on the fold/grep/
C8-checklist gates, as claimed. Counted-work allowance is
unchanged throughout; aggregate occupancy (450s backstop, 10th
slot) is recorded as the explicit exception it is, exactly as
R7 recorded 2×300s.

## G1–G5 audit

- **G1 PASS.** R3 amendment adds `elapsed_s`, `overrun_s` to
  both the P1–P3 and P4 non-segment lists at exact insertion
  points, so R3's closing exhaustiveness sentence covers R9's
  fields instead of forbidding them; wrapper records are
  explicitly scoped outside R3 as non-RESULTs with their own
  exhaustive field sets. `overrun_s = max(0, elapsed_s − 300)`
  is in R9 (and R10). Clock epoch pinned: slot process start,
  calibration included, no re-zeroing; end pinned: RESULT
  emission after last PROGRESS flush and log asserts;
  `elapsed_s` integer ceiling of monotonic elapsed.
  `stop=deadline` token defined for normal exhaustion with
  precedence for every specific termination token
  (`cap_abort`, PARI-timeout abort, calibration failure,
  `two_e_types_candidate`) and complete-assigned-work excluded.
  Verifier RESULT carries `overrun_s` — the all-slot
  inconsistency is closed. The epoch choice (incl. calibration)
  is the conservative reading under cap-freeze and is flagged
  as a judgement pin in the header, as the review required a
  choice be made and recorded.
- **G2 PASS.** In-flight unit counts **iff it completes**;
  PARI-120s-timeout block aborts segment incomplete, counts 0;
  P4 `census_v0_cap` hit is `stop=cap_abort`, in no counter;
  both keep §4 semantics regardless of start time. Backstop
  kill likewise counts the in-flight unit 0 unless completion
  was already flushed to PROGRESS.
- **G3 PASS.** Wrapper is named author of both failure
  records, with exact field sets: `record=wrapper_kill`
  (lane/shard, segment identity per lane class,
  `stop=backstop_kill`, `elapsed_s`, `overrun_s`, GRH/
  delta/closes; no counters, no `log_asserts_ok`) and
  `record=wrapper_unverified` (`lane=verifier`,
  `candidate_ref`, `u`, `verdict ∈ {unverified_timeout,
  unverified_crash}`, elapsed/overrun, GRH/delta/closes;
  `log_asserts_ok`/`coords`/`e_type` absent). Both are
  explicitly not RESULTs, invent no RESULT field, and the
  counted prefix still derives from PROGRESS under R6.
  `log_asserts_ok=1` appears only in slot/verifier-emitted
  RESULTs. Minor pin applied: wrapper kills the whole process
  group incl. any `pari_sqrt` subprocess, for both the 450s
  backstop and the verifier hard kill — the orphan-subprocess
  risk the review flagged for option C is closed.
- **G4 PASS.** Verifier field list now carries
  `reduction_debt` (=1 iff `deg_u==11`) and, present iff
  producer is P4, `owner_lane`, `factor_subset` (identity +
  exponent profile), `v_mod` for the quote gate. `coords` is
  verifier-recomputed in the pinned basis, mismatch ⇒
  `verdict=rejected`, `reject_reason=coords_mismatch`.
  `candidate_ref` is lane-base-anchored global index (P3b-pos
  ≥153,433, never segment offsets; P4 shard + global v
  index). `e_type` format pinned `(a,b)`, `a,b ∈ {0,1}`,
  `(0,0)` ⇒ rejected/`e_zero`. Duplicates deduped by exact
  `u` before spawn, first HIT spawns, later duplicates spawn
  nothing and ride in `also_refs` or inherit as aliases at
  merge. Both §2 qualifiers restated: no import of the
  producer coords path (t18 deg-15 precedent; inputs are `u`,
  `v`, `candidate_ref`, pinned export sha256), and no spawn
  once §6's two-verified-types stop has fired.
  `reject_reason` token set is new but flagged in the friction
  footer and named from §6's exact-check list; it covers every
  §6 check (monic, deg range, c0, squarefree, deg v, divisor,
  coords, e-zero, rank cross-check).
- **G5 PASS.** Queue state on unverified is explicit:
  producer dispatch exactly as §6 left it; if two candidate
  types stopped new dispatch it **stays stopped**, no
  auto-resume on unverified (contrast §6 rejected-resume);
  running slots unaffected; resume / fresh verifier slot /
  abandonment only by main's explicit act. Mirrored into §6's
  outcome matrix by consequential edit 7. Unverified banks no
  `e` type and satisfies no quote gate; rejected kills that
  candidate only.
- **Verifier-cap minor pin PASS.** Hard 300s kill, verifier
  only, same epoch (verifier process start), process-group
  kill, no 450s backstop extension, rationale stated (atomic
  check, no counted prefix to protect). The advertised cap is
  now the effective cap; timeout/crash ⇒ unverified, never
  rejected-by-timeout, no auto-retry.

## Consequential edits and alternates

The §2 edit set is the full set the review found missing:
R3 amendment, §5 preamble clause, §1 item 4 exact replacement
sentence naming R9/R10, §2 verifier append, §4 cap-bullet
rename, §4 early-stop append (`stop=deadline` /
`stop=backstop_kill` as involuntary terminations), §6
unverified branch, RESULT-token append. Each is exact text or
exact insertion point, diffable at fold time. Alternates are
genuinely drop-in: pure-A R9 (deletion range + exact
substitute + its four consequential adjustments + token
variant) and V2 R10 (exact first-sentence replacement + §2/
preamble/§1/token variants), so declining either priced
exception costs main no redraft round. Judgement pins
(epoch incl. calibration, hard-300 verifier, `log_asserts_ok`
absent not 0, dedup-by-`u`, reject-token set) are all flagged
in the header/footer rather than smuggled.

## Residual fold clauses (H1–H2, mechanical, same sign-off)

- **H1 (coords/e_type on early rejection).** R10's exact field
  list implies `coords` and `e_type` always present, but a
  candidate rejected before the coords stage (e.g.
  `not_divisor`, `not_monic`) has no verifier-recomputed
  coords and hence no `e_type`; no absent/NA convention is
  stated, unlike `reject_reason` and the P4 fields, whose
  present-iff conditions are pinned. Fold clause: "Checks run
  in §6's listed order; `coords` and `e_type` are present iff
  the coords stage was reached (so present for
  `coords_mismatch`, `e_zero`, `rank_crosscheck` and any
  confirmed verdict), absent otherwise, never NA or invented."
- **H2 (inputs-only vs comparison/pass-through metadata).**
  R10 says verifier inputs are `u`, `v`, `candidate_ref`,
  export sha256 **only**, yet the verifier-emitted RESULT
  must detect `coords_mismatch` against the producer HIT
  record and carry P4 `owner_lane`/`factor_subset`/`v_mod`
  and `also_refs` — none of which it can know under a literal
  inputs-only reading. Independence is about recomputation,
  not metadata blindness. Fold clause: "Computational inputs
  are `u`, `v`, `candidate_ref`, and the pinned export sha256
  only; producer coords (comparison target, consulted only
  after recomputation), P4 owner/factor-subset/`v_mod`, and
  `also_refs` are pass-through metadata, never inputs to the
  recomputation."

Minor nits, non-blocking: R10's parenthetical that verifier
`overrun_s` is 0 in any emitted RESULT can be beaten by a
ceiling/emission race at the 300s boundary — the formula
governs, so soften to "normally 0" at fold; `wrapper_kill`'s
"lane (P4: shard)" should pin the field name (`lane`, value =
shard id for P4, or a `shard` field) since the set is claimed
exact; the V2 alternate's replacement first sentence drops
R10's no-spawn-after-two-verified-types qualifier (retained
in the §2 append) and should carry it if V2 is chosen; §4's
timeout/crash/no-auto-resume bullet does not name
`stop=deadline`/`backstop_kill` segments returning to main —
the §4 early-stop append covers classification, and resume
remains a fresh main allocation under §4/R6 either way.

With main accepting backstop-450 + peak-10 (or picking an
alternate) and H1–H2 folded, the F5 review's verdict condition
is met: **record-ready**, dispatch waiting only on fold/grep/
C8-checklist gates. `delta_paid=0`, `closes=0`, GRH=1
untouched; no cap raise smuggled.

RESULT swarm117_t12_f5_fixed_review verdict=record_ready_modulo_priced_exceptions_backstop450_peak10_plus_fold_clauses_H1_H2 G1=PASS_R3_both_lists_overrun_formula_epoch_slot_start_incl_calibration_end_RESULT_emission_stop_deadline_precedence_verifier_overrun G2=PASS_counts_iff_completes_PARI_timeout_cap_abort_0 G3=PASS_wrapper_kill_unverified_exact_sets_not_RESULT_no_log_asserts_ok_PROGRESS_R6_process_group G4=PASS_reduction_debt_P4_fields_coords_recomputed_candidate_ref_anchored_e_type_dedup_exact_u_qualifiers_restated G5=PASS_unverified_holds_dispatch_stopped_main_act_only verifier_cap=hard300_bites_no_backstop consequential=full_set_exact alternates=pureA_V2_drop_in H1=coords_e_type_absent_before_coords_stage H2=inputs_only_vs_passthrough_metadata_clarify GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: verifying G1–G5 required diffing the fixed text
  against three scopes at once (F5 review, ratify_fixed R3/§5
  preamble, dispatch spec §§1/2/4/6) — the same blast radius
  the fixed draft's §2 edit set now documents; H1/H2 only
  surface when R10's field list is read against §6's check
  order and its own inputs-only sentence simultaneously.
- Guessed: nothing computational. Judgement, flagged: H1/H2
  classified as fold clauses riding the same sign-off rather
  than a new G-round, because exact wording is supplied here
  and neither touches a priced exception, count, or cap; the
  four minor nits are recorded as non-blocking on the same
  basis.
- Rule that would help: exact field lists state present-iff
  conditions for every field whose existence depends on how
  far a check pipeline ran, and "inputs only" clauses
  distinguish computational inputs from comparison/pass-through
  metadata in the same sentence — both are one-clause pins at
  draft time and a review round if left implicit.
