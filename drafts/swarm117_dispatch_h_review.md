# swarm117 lane93 — review of dispatch §H fold (lane88)

Audit of `drafts/swarm117_dispatch_h_fold.md` (lane88) against
§H of `drafts/swarm117_dispatch_g1g2_review.md` (lane79), the
sheet it amends (`swarm117_dispatch_g1g2_fixes.md` lane75), and
the source clause (`swarm117_c19_fixes3.md` lane70 C1/C2).
This sheet only; no dispatch/Lean/GHA/git. Ceilings whole:
H2 OPEN, `delta_paid=0`, `closes=0`.

## Verdict: main-ready — A5 launchable once main pastes lane88 §1–§5 into lane75 and re-runs Action 1 at launch

Lane88 implements lane79 §H.1–§H.3 exactly, with two
label-only additions that change no rule. Nothing in it
raises a cap, adds a lane, moves a command/kind/order, or
re-decides a verdict. A5 is **not** launchable from lane75
alone (its preamble "Main applies §A–§D below verbatim, then
A5 may launch" remains stale, as lane88 §4 itself flags);
it becomes launchable only with the fold pasted, B5's two
spec pastes included, and Action 1 cite-or-exclude (all
ages) re-run at launch. A3/A1/A4/A2 and §7 quotability stand
as lane79 ruled; A6 slot (i) still waits on the §7 hardening
commit. Caps/B0/retry/mass-queue raises remain Jason's.

Freshness check this lane: lane88 (01:08:03 UTC) is still
the newest c19/dispatch-stem sheet on disk — no fixes4 or
later co-governing sheet has landed since lane79, so the G1
recurrence lane79 caught does not recur here. Census is now
83 `drafts/swarm117_*.md` vs lane88's stated 79 (moonshot/
other-stem sheets landed while lane88 was writing); no
census number is authority and none of the additions is on
an A-item stem, so this is non-blocking — Action 1 at launch
is the authority regardless.

## §H audit, item by item

- **§H.1 (citation list, §1 row, Step 6 header): exact.**
  Lane88 §1 adds the fixes3 co-governing citation (lane70,
  C1/C2, amending fixes2 B4) immediately after lane75 §A's
  fixes2 block, extends the §1 local-CPU row to "pilot_fixes
  A1–A5, c19_fixes2 B1–B5, and c19_fixes3 C1/C2", and
  replaces the Step 6 header — quoted old text verified
  verbatim against lane75 — with the governing set spec +
  A1–A5 + B1–B5 + C1/C2, C1's amendment of B4 named. The
  added precedence line ("Where Step 6 and fixes3 disagree,
  fixes3 wins and Step 6 is stale") mirrors lane75's own
  fixes2 precedence and is the right rule.
- **§H.2 C1 insertion: verbatim, correctly re-anchored.**
  The inserted clause is word-for-word lane70 C1 (checked
  normalised-whitespace-equal this lane): substitution =
  invalidity, no licence, no class/sub-class red, bankable
  counts (B2), timed-out piece quarter-replaced with
  quarters held at B3 position (B2a), assert failure stops
  the class (B2b), re-selection next canonical lanes for the
  same batch type (G4: next unbanked corner + Lc−1 fillers
  at exactly Lc, monitored; quarter: next 4 monitored as a
  first batch) until a valid batch decides, sole terminal
  quarter >260 s/timeout exception. Lane88 correctly
  re-anchors to lane75's actual sentences (after
  "re-extended = next 2 half-lanes of that class at 2.",
  before "Green licenses ≤ the piloted number only" — both
  anchors verified present in lane75) rather than lane70's
  B4 anchor, which does not exist in lane75's rewording.
  The applier reading (invalidity beats timing; G4 corner
  >260 s bankable-iff-G0 but no corner quarter-split; first
  quarter (200,260] neither licenses ≤4 nor drops to ≤2;
  named survivors only; "next unbanked" skips banked and
  quarter-replaced; queue exhaustion ⇒ no verdict, no
  licence by default, new card) is a faithful condensation
  of lane70's reading notes, marked binding-but-not-paste.
  The two retitles — validity bullet "(A2 as tightened by
  B4 and C1)" and the Quarter+G4 bullet cross-reference
  "(B4, valid batches; invalid batch ⇒ C1 …)" — are
  label-only and close exactly the read-alone hazard lane79
  flagged; the terminal-quarter exception remains stated in
  the C1 text itself, so the cross-reference cannot be read
  to override it.
- **§H.2 C2 rows: verbatim.** Both table rows are
  character-identical to lane70 C2 (checked line-equal this
  lane), insertion points after the "G4 corner … >260/
  timeout" and "quarter lane … >260 or timeout" rows match
  lane70, and Step 6's closing sentence is amended to
  "fixes2's table … as amended by fixes3 C2's two
  invalid-batch rows" (old sentence verified verbatim in
  lane75). Step 6 still does not re-decide verdict paths.
- **§H.3 (§D A5 gate + Action 1): exact, plus the G1 nit.**
  Lane88 §4 replaces the §D A5 bullet with "launchable once
  §A+§B + the fixes3 fold … are pasted", governing set
  spelled out, B5's two spec pastes retained as part of the
  fold; other §D bullets stand. §5 requires Action 1
  re-run at launch against the dispatch sheet and lane75/
  lane88 themselves, pre-citing lane59/70/76/79/88 so the
  pass excludes them as already-folded, anything else
  uncited/unexcluded blocking its A-item only — exactly
  lane79 §H.3. §5 also gives lane79's non-blocking G1
  application nit in exact form (block into Staleness;
  Action 1 first sentence replaced with the cite-or-exclude
  rule, remainder verbatim), so main need not improvise and
  Action 1 cannot be left reading "confirm nothing newer
  than this sheet".

## Residuals (none blocking A5)

- Lane88's census (79) is already stale (83 now); harmless
  for the reason above, but main must not quote it — the
  launch Action 1 pass replaces it.
- The §1-row amendment is given with an ellipsis prefix
  ("…as amended by …"); main retains lane75's row prefix.
  Unambiguous in context, noted only so the paste is not
  made literally with the ellipsis.
- Everything lane79 left non-blocking (G2 runner-image
  hedge, §C Selmer-export t17 clause) is untouched by
  lane88 and remains as lane79 ruled; §H neither required
  nor forbade folding those.

RESULT swarm117_dispatch_h_review verdict=main_ready_A5_launchable_once_lane88_sections1to5_pasted_into_lane75_plus_action1_rerun_at_launch_not_from_lane75_alone H1=citation_section1row_step6header_governing_spec_A1A5_B1B5_C1C2_exact H2_C1=verbatim_lane70_reanchored_to_lane75_sentences_invalidity_beats_timing_applier_reading_faithful_retitles_label_only H2_C2=two_rows_character_identical_insertion_points_match H3=D_A5_gate_names_fold_B5_pastes_retained_action1_all_ages_precited_lane59_70_76_79_88_G1_nit_exact_form freshness=lane88_newest_c19_dispatch_stem_no_fixes4 census_now=83_vs_stated79_nonblocking_no_Aitem_stem delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: lane88's census went stale (79 → 83) during its
  own writing, the same mtime-race shape as G1 twice before,
  saved only because the additions were off-stem and the
  sheet disclaimed census authority. Rule: a fold/review
  sheet states freshness by newest on-stem sheet + mtime
  (load-bearing) and either omits census or labels it
  as-of-check-time. Measure: zero sheets whose stated census
  is quotable as current at review time.
- Trouble: verifying "verbatim" required normalised-text
  extraction rather than eyeballing, because lane75/lane88
  re-wrap quoted blocks. Rule: fold sheets claiming verbatim
  should be checked by normalised equality against source,
  not visual diff. Measure: zero verbatim claims accepted on
  visual inspection alone.
- Guessed: nothing load-bearing; C1/C2, anchors, and quoted
  old text machine-checked against lane70/lane75 this lane.
  Not verified: remote head / in-flight runs (no gh/git this
  lane), sheets on stems other than c19/dispatch.
