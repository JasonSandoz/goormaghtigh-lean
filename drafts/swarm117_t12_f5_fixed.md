# swarm117 lane66 — t12 F5 corrected R9/R10 recording text (G1–G5 applied)

Date: 2026-12-21. Draft only: no execution, Lean, GHA, or git;
this file is the only write. H2 OPEN; `delta_paid=0`, `closes=0`,
GRH=1. Input: `drafts/swarm117_t12_f5_review.md` G1–G5 (plus its
two minor pins: verifier cap must bite; wrapper kills the process
group) against `drafts/swarm117_t12_f5_draft.md` R9/R10,
`drafts/swarm117_t12_ratify_fixed.md` R1–R8, and
`drafts/swarm117_t12_dispatch_spec.md` §§1/2/4/5/6. Below is the
exact corrected recording text: R9/R10 to append to §5 after R8,
the exact R3 amendment G1 requires, and the full consequential-edit
set. Nothing here moves a count, denominator, screen, subset cap,
or null wording; counted-work allowance is unchanged. Two priced
exceptions remain main's to accept explicitly (not assumed):
**backstop-450 occupancy** and **peak-10 concurrency**; exact
alternate text for declining either (pure-A R9, V2 R10) is in §3
so the choice needs no redraft.

Judgement pins made where the review offered a choice, flagged:
clock epoch = slot process start incl. calibration (literal
"cap per slot", conservative under cap-freeze); verifier cap =
hard 300s kill, verifier only (atomic check, no counted prefix to
protect — the review's second option); `log_asserts_ok` **absent**
(not 0) in wrapper-authored records; duplicate candidates deduped
by exact `u` before spawn (not accepted-cost duplicate
verification).

## 1. Exact R9/R10 text (append to dispatch-spec §5 after R8)

> - **R9 (300s is a start-deadline, F5a; all producer slots).**
>   The 300s slot cap is a deadline on starting work, on a
>   monotonic clock whose epoch is slot process start
>   (calibration included; no post-calibration re-zeroing): no
>   block (P1–P3) / v (P4) starts at or after 300s elapsed. The
>   unit in flight at 300s runs to completion and counts under
>   R2/R6 **iff it completes**; a block whose passer hits the
>   120s `pari_sqrt` timeout aborts the segment incomplete and
>   counts 0, and a P4 v hitting `census_v0_cap` is
>   `stop=cap_abort` and in no counter — both keep their §4
>   semantics regardless of start time (G2). Every
>   producer-emitted segment RESULT records `elapsed_s`
>   (integer seconds, ceiling of monotonic elapsed from slot
>   process start to RESULT emission, after the last unit's
>   PROGRESS flush and log asserts) and
>   `overrun_s = max(0, elapsed_s − 300)`; these two fields are
>   admitted to both R3 non-segment lists by the R3 amendment
>   below and to no other list (G1). Normal deadline exhaustion
>   — slot ends because no new unit may start, assigned work
>   incomplete, and no other termination fired — is
>   `stop=deadline`; any specific termination token
>   (`cap_abort`, PARI-timeout abort, calibration failure,
>   `two_e_types_candidate`) takes precedence over `deadline`,
>   and a slot whose in-flight unit completes the assigned work
>   is complete, not `stop=deadline`. An external backstop kill
>   at 450s elapsed (same epoch) bounds slot occupancy only and
>   grants no additional counted work; the wrapper kills the
>   whole process group (incl. any `pari_sqrt` subprocess), and
>   the in-flight unit counts 0 unless its completion was
>   already flushed to PROGRESS. A backstop-killed slot emits
>   no RESULT: the wrapper writes a kill record with exactly
>   the fields `record=wrapper_kill`, lane (P4: shard),
>   segment identity (`segment_start_index` + `lane_base` for
>   P1–P3; `segment_start` + shard for P4),
>   `stop=backstop_kill`, `elapsed_s`, `overrun_s`, `GRH=1`,
>   `delta_paid=0`, `closes=0` — no counters and no
>   `log_asserts_ok`. That record is **not a RESULT** and
>   invents no RESULT field: the counted prefix derives from
>   PROGRESS under R6 exactly as for any hard-killed slot (G3).
>   `pari_sqrt` 120s and `census_v0_cap=200000` unchanged.
> - **R10 (verifier slot, F5b).** Each HIT candidate spawns an
>   independent verifier as an extra slot (peak 10),
>   immediately, preempting nothing and pausing nothing —
>   unless §6's two-verified-types stop has already fired, in
>   which case no verifier spawns for a later HIT (§2's
>   qualifier, restated). The verifier does not import the
>   producer coords path (t18 deg-15 precedent): its inputs are
>   the candidate `u`, `v`, `candidate_ref`, and the pinned
>   export sha256 only, and it recomputes coords, `e(c)`, and
>   the rank cross-check itself. Duplicate candidates — same
>   exact `u` coeff tuple HIT in two lanes/segments — are
>   deduped by exact `u` **before** spawn: the first HIT
>   spawns the verifier, later duplicates spawn nothing, are
>   carried in the verifier RESULT's `also_refs` if known at
>   emission, and otherwise inherit the verdict at merge as
>   aliases of the first `candidate_ref` (G4). Verifiers run
>   one at a time in HIT order, a second-distinct-`e`-type
>   candidate first. The verifier cap is a **hard 300s kill**
>   (same clock epoch as R9: verifier process start), enforced
>   by the wrapper killing the process group; there is no
>   450s backstop extension for the verifier, since the check
>   is atomic and has no counted prefix to protect — its
>   effective cap is the advertised 300s. No auto-retry:
>   timeout/crash ⇒ candidate **unverified**, returned to main,
>   never rejected-by-timeout. A verifier-emitted RESULT has
>   exactly these fields: `lane=verifier`; `candidate_ref`
>   (producer lane + lane-base-anchored global enumeration
>   index — P3b-pos refs are ≥153,433, never segment offsets;
>   P4: shard + global v index); `also_refs` (possibly empty);
>   `u`; `v`; `coords` (**verifier-recomputed** in the pinned
>   basis; mismatch with the producer HIT record's coords ⇒
>   `verdict=rejected`, `reject_reason=coords_mismatch`);
>   `e_type` in the exact format `(a,b)`, `a,b ∈ {0,1}`
>   (confirmed ⇒ one of `(1,0)`, `(0,1)`, `(1,1)`; `(0,0)` ⇒
>   rejected, `reject_reason=e_zero`); `deg_u`;
>   `reduction_debt` (=1 iff `deg_u==11`, else 0, carried from
>   §6's HIT record); `export_sha256`; `verdict ∈ {confirmed,
>   rejected}`; `reject_reason` (present iff rejected, naming
>   the failed exact check: `not_monic`, `deg_u_range`,
>   `c0_zero`, `not_squarefree`, `deg_v_range`,
>   `not_divisor`, `coords_mismatch`, `e_zero`,
>   `rank_crosscheck`); `elapsed_s`; `overrun_s =
>   max(0, elapsed_s − 300)` (0 in any verifier-emitted RESULT,
>   since the hard kill fires at 300s; present for R9
>   consistency, G1); `GRH=1`; `delta_paid=0`; `closes=0`;
>   `log_asserts_ok=1`. Present iff the producer is P4, absent
>   otherwise: `owner_lane`, `factor_subset` (subset identity +
>   exponent profile), `v_mod` — §6's P4 HIT-record fields,
>   carried through for the quote gate (G4). A crashed or
>   hard-killed verifier emits no RESULT: the wrapper authors
>   the unverified record with exactly `record=
>   wrapper_unverified`, `lane=verifier`, `candidate_ref`, `u`,
>   `verdict ∈ {unverified_timeout, unverified_crash}`,
>   `elapsed_s`, `overrun_s`, `GRH=1`, `delta_paid=0`,
>   `closes=0` — `log_asserts_ok`, `coords`, and `e_type`
>   absent, nothing invented (G3). Only a verifier-emitted
>   `verdict=confirmed` satisfies the §6 verifier-before-quote
>   gate; rejected kills that candidate only, never the cell;
>   unverified is neither and banks no `e` type. Queue state
>   while a candidate sits unverified (G5): producer dispatch
>   is exactly as §6 left it — in particular, if two candidate
>   types have stopped new producer dispatch, dispatch **stays
>   stopped** and does not auto-resume on an unverified
>   verdict (contrast §6's rejected-resume); running slots are
>   unaffected; dispatch resumes, a fresh verifier slot is
>   allocated, or the candidate is abandoned only by main's
>   explicit act. Verifier records emit no counters and never
>   merge into producer denominators.

## 2. Exact consequential edits (apply with R9/R10)

1. **R3 amendment (G1).** In R3, P1–P3 list: after
   "`log_asserts_ok` (=1 in any emitted RESULT)" insert
   ", `elapsed_s`, `overrun_s` (R9)". P4 list: after "plus
   `log_asserts_ok`" insert ", plus `elapsed_s`, `overrun_s`
   (R9)". No other R3 wording changes; the closing sentence
   ("no field outside these lists") then covers R9's fields
   instead of forbidding them. Wrapper kill/unverified records
   are not segment RESULTs and are outside R3's scope (R9/R10
   pin their field sets exhaustively).
2. **§5 preamble.** Replace "segment-only (R1–R6) is the only
   implementable semantics as spec'd; R7–R8 ratify the two
   judgement calls this spec makes beyond the pins" with
   "segment-only (R1–R6) is the only implementable semantics
   as spec'd; R7–R8 ratify the two judgement calls this spec
   makes beyond the pins; R9–R10 record the F5 decisions
   (300s start-deadline + 450s occupancy backstop; verifier
   extra slot, peak 10, hard 300s)".
3. **§1 item 4** — replace the ratify_fixed sentence with
   exactly: "Ratification R1–R10 recorded in each header (§5:
   segment-only semantics R1–R6, P3b always-sharded R7,
   `block_size=8192` R8, 300s start-deadline + 450s backstop
   R9, verifier extra slot R10). This is the one main-agent
   sign-off dispatch waits on."
4. **§2 verifier bullet** — append exactly: "(R10: extra slot,
   peak 10, hard 300s, preempts nothing, dedup by exact `u`
   before spawn; no spawn once the two-verified-types stop has
   fired.)"
5. **§4 first bullet** — replace "**300s hard cap per slot**"
   with "**300s start-deadline cap per slot (R9; external
   backstop kill at 450s, occupancy only)**"; rest of bullet
   unchanged (deadline-between-blocks/v is now the recorded
   semantics, not a contradiction).
6. **§4 early-stop bullet** (as amended by ratify_fixed fix 4)
   — append exactly: "`stop=deadline` (R9 normal exhaustion)
   and `stop=backstop_kill` (R9 wrapper record) are
   involuntary terminations, not early stops."
7. **§6 outcome matrix, two-types bullet** — append exactly:
   "A verifier timeout/crash leaves its candidate unverified
   (R10): dispatch stays stopped, nothing is quoted, and
   neither resume nor re-verification happens without main's
   explicit act."
8. **RESULT token** — append to the ratify_fixed token:
   `,R9_soft_start_deadline_300s_elapsed_overrun_stop_deadline_backstop450_wrapper_kill,R10_verifier_extra_slot_peak10_hard300_dedup_exact_u_unverified_holds_dispatch`.

With R1–R10 recorded and main accepting backstop-450 + peak-10,
the F5 review's verdict condition is met: **record-ready**,
dispatch waiting only on fold/grep/C8-checklist gates.
`delta_paid=0`, `closes=0`, GRH=1 untouched; no cap raise is
smuggled (counted-work allowance unchanged), but aggregate
occupancy (450s backstop, 10th slot) is recorded as the explicit
exception it is, exactly as R7 recorded 2×300s.

## 3. Alternate text if main declines a priced exception

- **Pure-A R9 (main reads frozen cap strictly, no backstop):**
  delete R9's backstop sentences (from "An external backstop
  kill at 450s" through "exactly as for any hard-killed slot
  (G3)") and substitute exactly: "There is no external
  backstop: slot occupancy is 300s plus the in-flight unit,
  unbounded in principle for a pathological unit; a crashed
  slot merges from PROGRESS under R6 with no wrapper record."
  Consequential: §5 preamble and §1 item 4 drop "+ 450s
  backstop" / "occupancy backstop"; §4 first bullet reads
  "(R9; no backstop)"; §4 early-stop append drops the
  `backstop_kill` clause; RESULT token R9 segment becomes
  `R9_soft_start_deadline_300s_elapsed_overrun_stop_deadline_no_backstop`.
- **V2 R10 (9 is a hard concurrency ceiling):** replace R10's
  first sentence with exactly: "Each HIT candidate spawns an
  independent verifier that heads the dispatch queue and runs
  in the next producer slot to free (peak 9, preempts nothing;
  §2's 'immediately / without pausing the queue' is thereby
  relaxed in the saturated case, and the quoting gate may wait
  one producer slot)." Rest of R10 unchanged. Consequential:
  §2 append reads "(R10: next-free-slot priority, peak 9, hard
  300s, preempts nothing, dedup by exact `u` before spawn; no
  spawn once the two-verified-types stop has fired.)"; §5
  preamble / §1 item 4 read "verifier next-free-slot, peak 9";
  RESULT token R10 segment becomes
  `R10_verifier_next_free_slot_peak9_hard300_dedup_exact_u_unverified_holds_dispatch`.

RESULT swarm117_t12_f5_fixed G1=R3_amended_elapsed_overrun_both_lists_overrun_formula_clock_epoch_slot_start_incl_calibration_end_RESULT_emission_stop_deadline_token_precedence_verifier_overrun_present G2=inflight_counts_iff_completes_PARI_timeout_cap_abort_count_0 G3=wrapper_kill_and_wrapper_unverified_exact_field_sets_not_RESULT_no_log_asserts_ok_prefix_PROGRESS_R6_process_group_kill G4=reduction_debt_P4_owner_factor_subset_v_mod_coords_recomputed_mismatch_rejected_candidate_ref_lane_base_anchored_e_type_format_dedup_exact_u_also_refs_no_producer_coords_path_no_spawn_after_two_verified_stop G5=unverified_holds_dispatch_stopped_no_auto_resume_main_act_only verifier_cap=hard300_kill_no_backstop_extension consequential=R3,sec5_preamble,sec1_item4_exact,sec2,sec4_cap_bullet,sec4_stop_enum,sec6_unverified,RESULT_token alternates=pureA_R9_no_backstop,V2_R10_next_free_slot_peak9 main_acceptance_owed=backstop450,peak10 GRH=1 delta_paid=0 closes=0 EXIT:0

## Friction footer

- Slowed by: G1–G5 each touch a different artefact scope (R3
  lists, §4 stop enum, §6 HIT record + outcome matrix, §2 spawn
  qualifiers), so exact text had to be diffed against
  ratify_fixed and the dispatch spec simultaneously rather than
  patched into the F5 draft alone — the same blast-radius issue
  the review flagged, one level down.
- Guessed: nothing computational. Judgement pins, flagged in
  the header: clock epoch incl. calibration, hard-300 verifier
  kill over stage-deadline, `log_asserts_ok` absent over 0,
  dedup-by-`u` over accepted duplicate verification, and the
  `reject_reason` token set (named from §6's exact-check list,
  not quoted from a source enum).
- Rule that would help: ratification drafts that add fields or
  slot classes ship the full consequential-edit set (field
  lists, preamble, gate sentence, stop/verdict enums, outcome
  matrix) in the same file as the new items — adopted here as
  §2; make it the template so the next F5-class review has
  nothing to reconstruct.
