# swarm123 t12 fold/grep audit — P2 pilot (swarm122)

Date: 2026-12-22. FAST grep audit only: no full run/Lean/GHA/git.
H2 OPEN, span 5/7 gap 2, GRH=1, `delta_paid=0`, `closes=0`, caps
frozen. Artefacts: `drafts/swarm122_t12_p2.md`,
`drafts/t12_p2_pilot.py` (sha256 `2e13a9ca…bda75b`), against
`swarm117_t12_signoff_package.md` §C/§D,
`swarm117_t12_dispatch_spec.md` §1/§5,
`swarm117_t12_f5_fixed.md` R9/R10, `swarm121_t12_gap2_next.md` step 2.

## Verdict first

**`fold_ok=0`. Do not dispatch P2 yet under the ratified-text
gate.** The pilot's arithmetic pins are right, but the fold itself
has not been applied: dispatch spec still carries R1–R6 only,
H1/H2 + nits D exist only as sign-off-package text, there is no
E1 wrapper (swarm122 says so itself), the HIT line emits no
`candidate_ref` for the R10/H2 verifier contract, and the pilot
RESULT/PROGRESS field sets do not match pins (a)–(b)/R2/R3/R6.
None of this impugns the screen/denominator; all blockers are
record/wrapper/sign-off surface, fixable in one small lane +
main's signature. Alternatively main may explicitly waive the
strict R2/R3/R6 field semantics for a P2-pilot-alone run — but
that is a waiver to record, not `fold_ok=1`.

## What passes (grep-verified)

- Pins/constants: export sha256 recomputed
  `b5efe3fd…fb01` = pinned; basis {D0,D3,D6,D7,D12}, screen
  `e(c)=(c[4],c[3]^c[5])`, denominator triple 45900/47320/1420,
  `block_size=8192`, 300s start-deadline incl. calibration,
  `counters_scope=segment`, `reduction_debt` on HIT,
  `overrun_s=max(0,elapsed_s-300)` formula in RESULT.
- Grep gates (pilot): `calib_recovered`=1 present, `calib_ok`=0
  absent (correct for P1–P3), `reject_nonsquarefree` only in
  exact-stage context, no `partitioning [0,` merge sentence.
- H1 behaviour (producer side) is consistent: HIT/IN_SPAN carry
  `coords`+`e_type`, OUTSIDE_AMBIENT carries neither, early
  rejects are counters only — nothing invented. H2 is stated
  correctly in swarm122 (verifier inputs `u,v,candidate_ref,sha256`
  only). Nits D: V2 no-spawn nit is N/A if E2 accepted; the
  `overrun_s` governing formula is implemented.

## Blockers

- **B1 Sign-off unsigned + gate unvalidated.** Sign-off package
  `signed=0 applied=0`; swarm122 dispatch line has placeholder
  `signed:<main> <date/time>`. Pilot refuses only an *empty*
  `--ratification` (`if not a.ratification`); any non-empty string
  runs — the sign line's content (R1–R10/E1/E2/H1H2/nits) is not
  checked. Main must sign and, ideally, pilot asserts substrings.
- **B2 Fold not applied to dispatch spec.** Grep dispatch spec:
  `R7|R8|R9|R10`=0 hits, `elapsed_s`/`overrun_s`=0, H1/H2 clauses
  absent, nits D absent, §5 stops at R6, RESULT token unappended.
  swarm121 step 2 (apply ratify fixes 1–5 + f5 edits 1–8 + H1/H2
  + nits to §5/§1/§2/§4/§6) has not happened in any artefact.
- **B3 No dispatch wrapper (E1/R9 + R10).** No t12 wrapper script
  exists; `record=wrapper_kill` appears only in spec/review/
  sign-off/swarm122 prose. swarm122's `timeout 450s … | tee`
  core explicitly does not kill the process group (PARI child
  orphan risk) and emits no exact-field `wrapper_kill` record
  (`record,lane,segment_start_index+lane_base,stop=backstop_kill,
  elapsed_s,overrun_s,GRH,delta_paid,closes`; no counters, no
  `log_asserts_ok`). Nits-D `lane`-field pin therefore unapplied.
  Likewise no `wrapper_unverified`, no peak-10/hard-300s verifier
  spawn/kill mechanism — all main-manual, unspecified as commands.
- **B4 H2/R10 input contract not emitted.** Pilot grep:
  `candidate_ref`=0, `also_refs`=0, `reject_reason`=0. HIT carries
  u,v,coords,e_type,deg,index,reduction_debt,sha256 — index could
  anchor a ref, but no `candidate_ref` field exists for dedup-by-
  exact-`u`/alias inheritance, and H1's verifier-record field
  presence rule has no verifier record to attach to. H1/H2 exact
  wording is in neither pilot header nor dispatch spec.
- **B5 Pins (a)–(b)/R2/R3/R6 field mismatch.** Pilot grep =0 for
  `lane_base`, `segment_start_index`, `segment_end_exclusive`,
  `raw_next`, `log_asserts_ok`, `block_id` — all required by
  dispatch §1 grep gates / R3 exact non-segment list. RESULT
  instead emits non-R3 fields (`start_index`, `skips_prefix/total`,
  `assigned_total`, `raw_total`, `complete`, `last_index`).
  Semantics diverge too: pilot `tested` = this segment's count,
  R2 `tested = segment_end_exclusive − lane_base` (prefix count,
  never summed); pilot `complete` requires `start_index=0`.
  PROGRESS lacks block interval/`block_id`/`raw_next`, so R6
  hard-kill merge (partition contiguity, raw_next tie) cannot be
  derived as specified. Flush-per-record: only PROGRESS has
  `flush=True`; HIT/IN_SPAN/OUTSIDE_AMBIENT prints are buffered
  and would be lost on wrapper kill.
- **B6 C8 checklist abbreviated.** Pilot header lists 10 items;
  dispatch §1.2 requires more, unmarked even as N/A: `qr_mask(0,p)`
  screen-zero assert (absent; `qr_mask` used, never asserted at 0),
  side/ramified counters + `log_partial_uncounted_*`, DIVISOR/HIT/
  DUPLICATE log-count asserts, dedup keys. Some may be P4/other-
  lane items — applicability must be marked, not silently dropped.
- **B7 Nits D text absent.** `normally 0`=0 hits everywhere;
  wrapper `lane` pin unapplied (B3). Non-blocking alone, but the
  sign line claims "nits D applied", so they gate the signature's
  truth, not the math.

## Minimal fix path (one lane + main)

1. Main signs R1–R10/E1/E2 (or alternates) with real sign line.
2. Fold lane: apply H1/H2 + nits D + R7–R10 text to dispatch spec
   (§5/§1/§2/§4/§6 + RESULT token), or record explicit P2-alone
   waiver of R2/R3/R6 field semantics with renamed RESULT fields.
3. Pilot patch (small): emit `candidate_ref` (+ `lane_base=0`,
   `segment_start_index/end_exclusive`, `raw_next`,
   `log_asserts_ok=1`, PROGRESS `block_id`+interval), flush every
   record, `qr_mask(0,p)` assert, ratification substring check.
4. Wrapper script: process-group kill at 450s, exact
   `wrapper_kill` record, verifier hard-300s + `wrapper_unverified`
   path; dry-test wrapper on `--self-test` only.
5. Re-run this grep audit; `fold_ok=1` only when B1–B7 all clear.

RESULT swarm123_t12_fold_audit fold_ok=0 pilot=drafts/t12_p2_pilot.py pilot_sha256=2e13a9ca export_sha256=b5efe3fdce4bffca7ee11592c438222ec41a0c42123e195261d9915a1c21fb01 pins_constants=PASS denominator=45900/47320/1420 block=8192 cap300_start_deadline calib_recovered=1 calib_ok=0 H1=behaviour_consistent_text_absent H2=stated_candidate_ref_absent nitsD=normally0_absent_lane_unpinned_V2_NA blockers=B1_unsigned_unvalidated_gate,B2_dispatch_fold_unapplied_R7_R10_absent,B3_no_E1_wrapper_no_wrapper_kill,B4_no_candidate_ref_also_refs_reject_reason,B5_lane_base_segment_raw_next_log_asserts_ok_block_id_all0_R2R3R6_mismatch_flush_PROGRESS_only,B6_C8_abbreviated_qr_mask0_assert_absent,B7_nitsD_text_absent span=5/7 gap=2 GRH=1 delta_paid=0 closes=0 full_run=0 EXIT:0

## Friction footer

- Slowed by: "fold" surface spread over sign-off package, f5_fixed,
  dispatch spec, pins_gap, swarm121/122 — no single artefact states
  the post-fold normative text, so audit = diffing five files'
  grep counts against each other.
- Guessed: strict reading (dispatch §1 gate as written) over
  pilot-alone pragmatism; flagged the waiver alternative explicitly
  so main can choose knowingly rather than by drift. Side/ramified
  C8 items treated as "mark applicability", not asserted required
  for P2.
- Rule that would help: a producer pilot claiming a ratified spec
  ships a field-by-field map (spec field → emitted name/line, or
  N/A+why) in its header; fold audits then become one grep pass
  instead of reconstructing R2/R3/R6 semantics from prose.
