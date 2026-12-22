# swarm117 lane88 — exact fixes3 C1/C2 fold into dispatch Step 6 (§H)

Paste-ready amendments to `drafts/swarm117_dispatch_g1g2_fixes.md`
(lane75) per `drafts/swarm117_dispatch_g1g2_review.md` (lane79)
§H items 1–3, folding `drafts/swarm117_c19_fixes3.md` (lane70,
C1/C2, amending fixes2 B4; apply-ready per
`swarm117_c19_fixes3_review.md` lane76). This sheet only; no
dispatch/Lean/GHA/git. Ceilings whole: H2 OPEN, `delta_paid=0`,
`closes=0`. No command, kind, cap, count, lane, or order moves;
the only substance is C1's invalid-monitored-batch clause and
C2's two table rows, both verbatim from lane70. Main pastes
§1–§4 below into lane75 (equivalently, into the dispatch sheet
as lane75 §A–§D are applied), re-runs Action 1 (§5), and the
sheet is then main-ready as lane79 ruled: A3/A1/A4/A2 from
lane54 + lane75 §A, A5 launchable, §7 quotable once lane75 §C
is pasted, A6 slot (i) still waiting on the §7 hardening commit.

Checked this lane: newest c19/dispatch-stem sheet on disk is
lane79's review itself (01:06:16 UTC), then fixes3_review
(lane76), lane75, fixes3 (lane70) — no fixes4 or later
co-governing sheet has landed since lane79. Census 79
`drafts/swarm117_*.md` (75 at lane79) — no census number is
authority; Action 1 cite-or-exclude (§5) is re-run at launch
regardless.

## 1. §H.1 — citation list, §1 row, Step 6 header (governing set + C1/C2)

In lane75 §A, immediately after the quoted
`swarm117_c19_fixes2.md` (lane50, B1–B5) citation block, add:

> **`swarm117_c19_fixes3.md` (lane70, C1/C2) — co-governing
> for A5 alongside `swarm117_c19_pilot_spec.md`,
> `swarm117_c19_pilot_fixes.md` (A1–A5), and
> `swarm117_c19_fixes2.md` (B1–B5)**; C1 amends fixes2 B4
> (invalid G4 / first-quarter monitored batch) and is folded
> into Step 6 below, C2's two rows ride with fixes2's
> verdict-path table. Where Step 6 and fixes3 disagree,
> fixes3 wins and Step 6 is stale.

Lane75 §A's §1 local-CPU row replacement becomes (superseding
lane75's wording): "internal order per pilot_spec as amended by
pilot_fixes" → "…as amended by pilot_fixes A1–A5, c19_fixes2
B1–B5, **and c19_fixes3 C1/C2**".

Lane75 §B Step 6 header, replace

> Governing: `swarm117_c19_pilot_spec.md` **as amended by
> `swarm117_c19_pilot_fixes.md` A1–A5 and
> `swarm117_c19_fixes2.md` B1–B5** (B-items supersede the
> A-clauses they name; everything else in A1–A5 stands).

with

> Governing: `swarm117_c19_pilot_spec.md` **as amended by
> `swarm117_c19_pilot_fixes.md` A1–A5,
> `swarm117_c19_fixes2.md` B1–B5, and
> `swarm117_c19_fixes3.md` C1/C2** (B-items supersede the
> A-clauses they name, C1 amends B4's validity rule for the
> G4 and first-quarter monitored batches; everything else in
> A1–A5 + B1–B5 stands).

Governing set everywhere thereafter: spec + A1–A5 + B1–B5 +
C1/C2.

## 2. §H.2 — C1 clause into Step 6 validity bullet (verbatim)

In lane75 §B Step 6, first bullet (**Concurrency + validity**),
insert immediately after "re-extended = next 2 half-lanes of
that class at 2." and before "Green licenses ≤ the piloted
number only", verbatim from lane70 C1 (no word changed):

> The same inconclusive rule applies to the G4 batch and the
> first quarter batch, substitution of a non-canonical lane
> (B3) counting as invalidity: an invalid monitored batch
> issues no licence and no class/sub-class red verdict;
> bankable lanes in it still count (B2), a timed-out piece is
> still quarter-replaced (B2a) with its quarters queued at
> its B3 position once the relevant verdict releases them,
> and an assert failure still stops the class (B2b).
> Re-selection is the next lanes in canonical order for the
> same batch type — G4: next unbanked corner lane plus the
> next Lc−1 unbanked endpoint non-corner fillers at exactly
> Lc concurrent, monitored; quarter: the next batch of 4
> quarters, monitored as a first batch — repeated until a
> valid batch decides. Sole exception: a quarter lane
> >260 s or timing out is terminal even in an invalid batch
> (no eighth-split exists to re-monitor toward).

Also retitle that bullet "(A2 as tightened by B4)" →
"(A2 as tightened by B4 and C1)" — label only.

Cross-reference only (no rule change, prevents the G4/quarter
bullet being read alone as lane79 flagged): in Step 6's
**Quarter + G4 concurrency/verdicts (B4)** bullet, retitle to
"(B4, valid batches; invalid batch ⇒ C1 in the validity bullet
above — no licence, no red, no drop-to-2 from timing alone)".

Applier reading (lane70's reading notes, binding, not paste
text): invalidity wins over timing — G4 corner >260 s (EXIT:0)
in an invalid batch is bankable iff G0 but does not
quarter-split corners; first quarter batch max (200,260] s in
an invalid batch neither licenses ≤4 nor drops remainder to
≤2. Only bankability (B2), timed-out-piece quarter-replacement
(B2a, quarters held at B3 position), assert-failure class stop
(B2b), and terminal quarter >260 s/timeout survive invalidity.
"Next unbanked" skips banked and quarter-replaced pieces;
re-selection consumes canonical queue, no lane re-run, no cap
moves; queue exhausted with no valid batch ⇒ no verdict, no
licence by default, further concurrency needs a new card.

## 3. §H.2 — C2 rows ride with the verdict-path table (verbatim)

Step 6's closing sentence "Verdict-path consequences are
fixes2's table (entry route × outcome); Step 6 does not
re-decide them." becomes "Verdict-path consequences are
fixes2's table (entry route × outcome) **as amended by fixes3
C2's two invalid-batch rows**; Step 6 does not re-decide them."
Wherever that table is copied or applied, insert after the
"G4 corner … corner >260/timeout" row and after the "quarter
lane … >260 or timeout" row respectively (lane70 C2 verbatim):

| batch | entry | outcome | consequence |
|---|---|---|---|
| G4 corner | endpoint green Lc | invalid log/window/extra heavy/substituted lane | inconclusive; no corner licence, no corner red; coverage counts iff G0, timed-out piece quarter-replaced (quarters held for verdict), assert fail stops class; re-select next unbanked corner + next Lc−1 unbanked non-corner fillers at exactly Lc, monitored, until a valid batch decides |
| quarter first batch | red class | invalid log/window/extra heavy/substituted lane | inconclusive; no ≤4 licence, no drop-to-2 verdict; coverage counts iff G0, assert fail stops class; next batch of 4 quarters monitored as a first batch, until a valid batch decides — except any quarter >260 s/timeout is terminal even here: stop, diagnose, re-price; no eighth-split |

## 4. §H.3 — §D A5 launch gate

Lane75 §D, replace the A5 bullet with:

> - A5: launchable once §A+§B **+ the fixes3 fold
>   (`swarm117_dispatch_h_fold.md` lane88, per
>   `swarm117_dispatch_g1g2_review.md` lane79 §H)** are pasted
>   (governing set = spec + pilot_fixes A1–A5 + fixes2 B1–B5
>   + fixes3 C1/C2); B5's two spec pastes (closing RESULT
>   line, §1 xref) are part of the fold, not optional
>   follow-ups.

Lane75 §D's other bullets (A3/A1/A4/A2, A6, caps/Jason) stand
unchanged. Lane75's preamble sentence "Main applies §A–§D
below verbatim, then A5 may launch" is stale without this
sheet and must not be quoted alone (lane79 verdict).

## 5. Action 1 re-run at launch + lane79 G1 application nit

Action 1 cite-or-exclude (all ages, lane75 §A) is re-run at
launch against the dispatch sheet **and** lane75/lane88
themselves. Sheets this fold cites, so the pass can exclude
them as already-folded rather than re-open them:
`swarm117_c19_fixes3.md` (lane70, folded §1–§3),
`swarm117_c19_fixes3_review.md` (lane76, apply-ready),
`swarm117_c19_fixes2_review.md` (lane59),
`swarm117_dispatch_g1g2_review.md` (lane79, §H source), and
this sheet (lane88). Anything else on an A-item stem, of any
age, uncited and unexcluded blocks its A-item only.

Lane79's non-blocking G1 nit, exact form so main need not
improvise: paste lane75 §A's quoted block into Staleness, and
in Action 1 replace its first sentence with "Re-`ls …`;
cite-or-exclude every A-item-stem sheet on disk regardless of
age; anything uncited and unexcluded blocks dispatch of its
A-item only", retaining Action 1's head/dedupe/ledger remainder
verbatim — do not leave Action 1 reading "confirm nothing
newer than this sheet".

## Net effect

With §1–§5 applied: governing set spec + A1–A5 + B1–B5 +
C1/C2 everywhere (citation list, §1 row, Step 6 header);
Step 6 validity covers all four monitored batch types (pilot,
extended, G4, first quarter) with invalidity beating timing
except the named survivors; C2 rows present; A5 launch gate
names the fold. Nothing raises a cap, adds a lane, or moves
span/delta/closes/GRH; caps/B0/retry/mass-queue raises remain
Jason's. A6 slot (i) still waits on the §7 hardening commit.

RESULT swarm117_dispatch_h_fold fold=sectionH_exact_cite_fixes3_lane70_C1C2_cogoverning_A5_amends_B4_governing_set_spec_A1A5_B1B5_C1C2_step6_header_and_section1_row_updated C1=verbatim_into_step6_validity_bullet_after_reextended_before_green_licenses_invalid_G4_firstquarter_substitution_is_invalidity_no_licence_no_red_bankable_counts_timedout_quarter_replaced_B3_position_assert_stops_reselect_next_canonical_monitored_until_valid_terminal_quarter_exception C2=two_rows_verbatim_ride_fixes2_table D_A5=launchable_once_A_B_plus_fixes3_fold action1=rerun_all_ages_cited_lane59_70_76_79_88 newest_stem_sheet=lane79_review_no_fixes4 census_now=79 delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: the fold's insertion anchor in lane70 C1 ("…at 2
  concurrent", before the missing-log sentence) does not exist
  verbatim in lane75's reworded validity bullet (missing-log
  clause moved earlier, re-extended sentence shortened), so a
  blind paste-by-anchor would fail or land in the wrong place.
  Rule: a fold sheet re-anchors quoted insertions to the exact
  sentences of the sheet actually being pasted into, and says
  so. Measure: zero fold sheets whose anchors are quoted from
  a governing sheet rather than the target sheet.
- Trouble: G1 recurred twice at ~2-minute scale (fixes2 vs
  lane54, fixes3 vs lane75); this sheet therefore re-listed
  c19/dispatch stems as its first check and named the newest
  sheet + census in its header, per lane79's rule. Measure:
  zero fixes/fold sheets whose governing set is missing a
  sheet landed before their own mtime.
- Guessed: nothing load-bearing; C1/C2 transcribed verbatim
  from lane70, anchors checked against lane75 text this lane.
  Not verified: remote head / in-flight runs (no gh/git this
  lane), sheets on stems other than c19/dispatch.
