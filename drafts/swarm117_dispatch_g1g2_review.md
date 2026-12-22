# swarm117 lane79 — review of dispatch G1/G2 fixes (lane75)

Audit of `drafts/swarm117_dispatch_g1g2_fixes.md` (lane75)
against `drafts/swarm117_dispatch_fixed_review.md` (lane63)
G1/G2, the governing sheets (`swarm117_c19_pilot_fixes.md`
A1–A5, `swarm117_c19_fixes2.md` B1–B5), the sheet being
corrected (`swarm117_dispatch_order_fixed.md` lane54,
Staleness/Action 1/§1/Step 6/§7), the two A6 artefacts +
`bddf_plateau.py` (imports, `gp_path()`, line counts, sha256
prefixes re-measured this lane: 506 ln `2c16f59a…`, 312 ln
`b611249c…`, `1b34c350…` — exact), and
`.github/workflows/heavy-slot.yml`. This sheet only; no
dispatch/Lean/GHA/git. Ceilings whole: H2 OPEN,
`delta_paid=0`, `closes=0`.

## Verdict: G1/G2 exact as scoped — but NOT main-ready verbatim for A5 (G1 recurrence #2, fixes3); G2 main-ready, A3/A1/A4/A2 ready

Lane75 closes lane63's G1 and G2 exactly (detail below):
Step 6's B1–B5 fold is faithful, §7's corrected rationale
is artefact-true, no command/kind/cap/order moves. But the
same failure recurred one layer up while lane75 was being
written: **`swarm117_c19_fixes3.md` (lane70, C1/C2) landed
01:01:15 UTC, ~97 s before lane75 (01:02:52), is nowhere
cited in lane75, and amends B4** — the invalid-monitored-
batch clause for the G4 and first-quarter batches. Its
review `swarm117_c19_fixes3_review.md` (lane76, 01:03:41)
rules A1–A5 + B1–B5 + C1/C2 apply-ready as a set. By
lane75 §A's own cite-or-exclude-regardless-of-age rule,
A5 is blocked until fixes3 is cited and C1 folded; §D's
"A5 launchable once §A+§B are pasted" is therefore stale
as written. The fold needed is small and exact (§H below);
with it, the whole sheet is main-ready. Nothing here
blocks A3/A1/A4/A2 (after Action 1 as widened) or quoting
§7 once §C is pasted. Census 75 `drafts/swarm117_*.md` at
this lane (67 at lane75) — no census number is authority,
as lane75 §A says.

## G1 audit — exact vs lane63, except the fixes3 omission

- **§A cite-or-exclude widening: exact.** Every A-item-stem
  sheet regardless of age, uncited/unexcluded blocks its
  A-item only; fixes2 cited co-governing for A5 in the
  staleness list and §1 local-CPU row ("pilot_fixes A1–A5
  and c19_fixes2 B1–B5"); "where Step 6 and fixes2
  disagree, fixes2 wins" is the right precedence.
  Application nit (non-blocking, main to follow): §A says
  replace the Staleness tail *and* Action 1's first clause
  with the one quoted block; pasted only into Staleness,
  Action 1 would still read "confirm nothing newer than
  this sheet". Main: paste the block in Staleness, and in
  Action 1 replace its first sentence with the same rule
  ("Re-`ls …`; cite-or-exclude every A-item-stem sheet on
  disk regardless of age; anything uncited and unexcluded
  blocks dispatch of its A-item only"), retaining Action
  1's head/dedupe/ledger remainder verbatim.
- **§B Step 6 replacement: faithful B1–B5 + surviving
  A1–A5, no superseded literal retained.** Checked
  clause-by-clause: exactly 4 pilot / 2 extended, **15 s
  window throughout** (pilot, extended, G4, first quarter),
  launcher-log validity (identity/argv/start/end/exit,
  exactly-prescribed count, non-empty common overlap, no
  non-batch heavy overlap, all `timeout 300`), sampled
  counts cross-check only, missing log = inconclusive,
  heavy-lane definition verbatim in substance, count-based
  contention assumption pre-registered, green licenses
  ≤ piloted number only (B4/A2). Quarter argv B1 exact:
  `<cell 0..35> q<0..3>` vs half `0|1`, mutually
  exclusive, reject list (`2`,`3`,`q4`,`Q0`,`--quarter`,
  missing, third arg), 4,004/2,002 supports,
  `SUPPORTS[2002*q:2002*(q+1)]`, quarter in half `q//2`,
  `piece=` echo, pre-RESULT asserts, `tested`
  13,517,504 / 15,567,552, creating-lane + header review
  precondition, no second syntax. Bankable-iff-G0 B2 exact
  incl. extended lanes, exhaustive non-bankable (a)
  timeout-124 → quarters `q(2h)`,`q(2h+1)`, never counted
  covered; (b) assert/wrong-`tested` stop-diagnose-re-lane
  same half, no masking split; (c) unwrapped/over-cap
  unbankable; persistent/extended amber = red however
  entered, one extended round per class (A3). Canonical
  order B3 exact: interior/endpoint/corner cell lists,
  ascending cell, half0 first, corners held out until G4
  releases, pre-launch recording, substitution voids,
  post-P1–P4 selections (cell7 halves; cell1 halves, cell0
  corner-held; first G4 = cell0 half0), quarter and mass
  queue orders. Quarter/G4 concurrency B4 exact: quarters
  exactly 4 → ≤2 on (200,260], >260/124 terminal any
  batch, later-batch (200,260] drops remainder to ≤2; G4
  exactly Lc concurrent, corner-lane verdict alone,
  ≤200 green at ≤Lc, (200,260] one corner extended lane
  (cell0 half1 + filler, exactly 2), >260/124 red,
  quarter-split unbanked corners, G4 half counts iff
  bankable / quarter-replaced iff timed out. Skew/ceilings
  A4/B5/A5 exact: >1.5× downgrades green→amber, never
  upgrades, not re-applied to extended pair,
  `skew=censored` on timeout, downgrade only both-banked
  max ≤200; `isoUsed=1 kerDimUpper=7` header+RESULT,
  missing = incomplete banking; B5's two spec pastes
  (closing RESULT line, §1 xref) correctly made part of
  the fold in §D, exact texts pulled from co-governing
  fixes2. R1/P1–P4/C1/C2 order, exclusive-slot rule,
  mass-queue = Jason (C3), verdict-path table by reference
  to fixes2: all preserved from lane54/fixes2, nothing
  re-decided. Follow-on exact forms for extended/G4 lanes
  are by reference to A1/B4 rather than reprinted — fine,
  those sheets are co-governing and cited.
- **The one gap (blocking for A5 only): fixes3 C1/C2
  uncited, Step 6 silent where C1 speaks.** Lane75's
  validity bullet gives inconclusive + re-selection for
  pilot/extended batches; for an *invalid* G4 or
  first-quarter batch it states only the general
  inconclusive/no-licence/bankable-counts rule. Read
  alone, its G4 bullet (corner >260 s ⇒ red, quarter-split
  corners) and quarter bullet (first batch (200,260] ⇒
  remainder ≤2) would fire on timing even in an invalid
  batch. Fixes3 C1 rules the opposite: invalidity wins
  over timing (no corner red, no ≤4 licence, no drop-to-2),
  substitution counts as invalidity, re-selection is the
  next canonical lanes for the same batch type (G4: next
  unbanked corner + Lc−1 fillers at exactly Lc, monitored;
  quarter: next 4 monitored as first batch) repeated until
  a valid batch decides, with only bankability,
  timed-out-piece quarter-replacement (quarters held at B3
  position), assert-failure stop, and the terminal
  quarter >260 s/timeout exception surviving invalidity.
  Lane76 verified C1/C2 apply-ready; this is not a
  judgement call left to main.

## G2 audit — exact, main-ready

- **Numpy claim corrected per artefact:** only
  `bddf_plateau_actual_t15_t16.py:92` imports numpy;
  `bddf_plateau_actual_t17_t19.py` (lines 40–45) and
  `bddf_plateau.py` (55–56) are numpy-free — re-grepped
  this lane. §C's "numpy forces sage for t15/t16, t17
  sage by uniformity, could run kind=python today" is
  exactly lane63's required wording.
- **GP discovery corrected:** both `gp_path()` bodies try
  `$GP`, `$GP_BIN`, `shutil.which("gp")`,
  `~/miniforge3/envs/sage/bin/gp`, skipping
  empty/non-existent; workflow installs apt `pari-gp` only
  for kind=gp/python, sets `GP_BIN="$(command -v gp ||
  true)"` in the outer shell, runs sage slots via
  `micromamba run -n sage-env python3 -u …`, and its sage
  version step runs `micromamba run -n sage-env gp
  --version` — all re-read this lane. "Via PATH/`which`,
  not `GP_BIN`" is right. One inference hedge
  (non-blocking): "GP_BIN is empty under kind=sage" rests
  on the runner image having no preinstalled gp, which the
  workflow file alone does not prove; if one existed,
  `GP_BIN` would point at it and the scripts would use it
  — gp discovery succeeds either way and the pin is
  unaffected. Main may add "(empty unless the runner
  preinstalls gp, in which case that path is used)" if it
  wants §7 quotable to the letter.
- **Pin, flip, never-mix:** `kind=sage` all three slots
  unchanged, commands/targets/args/inner-900/timeout-30/
  oai=false/acceptance untouched; flip condition scoped to
  t15/t16 on banked numpy-under-python evidence, t17 needs
  no such evidence; never-mix correctly demoted to lane54
  uniformity preference, serial one-A6-in-flight rule
  stands regardless. First-use sage-env risk priced
  (no banked `kind: sage` slot.log — re-checked this lane:
  0 of the banked logs, 32 `kind: gp`; t15-first ordering;
  ModuleNotFound/no-gp at slot (i) void-not-retry without
  Jason). RESULT token correction
  `A6_pins=kind_sage_uniform_…` and friction-footer
  supersession note: correct. Minor omission
  (non-blocking, inherited from lane54): §C's Selmer-export
  list names t15/t16/t17; the t17 script's `FIELDS` also
  lists t18/C19 exports, excluded only by the §7 `--t 17`
  hardening — add that clause if §7 is quoted as artefact
  truth pre-hardening.

## H. Exact fold main must add (fixes3), then main-ready

1. §A citation list and §1 local-CPU row: add
   **`swarm117_c19_fixes3.md` (lane70, C1/C2) —
   co-governing for A5, amending fixes2 B4** alongside
   pilot_spec + pilot_fixes A1–A5 + fixes2 B1–B5;
   governing set everywhere becomes spec + A1–A5 + B1–B5
   + C1/C2 (Step 6 header line included).
2. Step 6 validity bullet: after the re-pilot/re-extended
   re-selection sentences, insert fixes3 C1's clause
   verbatim (invalid G4/first-quarter batch: substitution
   = invalidity, no licence, no class/sub-class red,
   bankable counts, timed-out piece quarter-replaced with
   quarters held at B3 position, assert failure stops the
   class, re-select next canonical lanes for the same
   batch type monitored until a valid batch decides, sole
   terminal-quarter >260 s/timeout exception). C2's two
   table rows ride with the fixes2 verdict-path table
   Step 6 already references.
3. §D A5 line: "launchable once §A+§B **+ this fixes3
   fold** are pasted"; Action 1 cite-or-exclude (all ages)
   then re-run at launch as §A requires — fixes3_review
   (lane76, apply-ready) and fixes2_review (lane59) are
   the review sheets to cite-or-exclude in that pass.

With §H applied: A3/A1/A4/A2 dispatchable from lane54 +
lane75 §A verbatim; A5 launchable; A6 slot (i) still waits
on the §7 hardening commit, §C rationale quotable. Caps/
B0/retry/mass-queue raises remain Jason's; nothing in
lane75 or §H raises a cap, adds a lane, or moves
span/delta/closes/GRH.

RESULT swarm117_dispatch_g1g2_review verdict=G1G2_exact_as_scoped_not_main_ready_verbatim_A5_fixes3_C1C2_uncited_G2_main_ready_A3A1A4A2_ready census_now=75 G1=sectionA_cite_or_exclude_all_ages_exact_step6_B1B5_fold_faithful_15s_launcher_log_quarter_q0to3_bankable_iff_G0_canonical_corners_held_G4_Lc_skew_censored gap=fixes3_lane70_landed_97s_before_lane75_amends_B4_invalid_G4_firstquarter_batch_C1C2_apply_ready_lane76_step6_silent_invalidity_vs_timing G2=kind_sage_pin_stands_numpy_t15t16_only_t17_numpyfree_GP_via_which_not_GP_BIN_flip_scoped_never_mix_demoted commands_unchanged=1 fold_needed=sectionH_cite_fixes3_insert_C1_into_step6_validity_governing_set_plus_C1C2 delta_paid=0 closes=0 dispatched=0 lean_run=0 gha_run=0 git_write=0 EXIT:0

## Friction footer

- Trouble: G1 recurred at 97-second scale — fixes3 landed
  between lane63's review and lane75's fixes, so a sheet
  written to close "uncited co-governing sheet" itself
  shipped with an uncited co-governing sheet. Lane75's §A
  rule (cite-or-exclude regardless of age) is what catches
  it, but only if main actually runs Action 1 against the
  fixes sheet too, not just the order sheet. Rule: every
  fixes/review sheet re-lists A-item-stem sheets as its
  last act before RESULT and cites-or-excludes anything
  landed since its source review. Measure: zero fixes
  sheets whose governing set is missing a sheet landed
  before their own mtime.
- Trouble: verifying §C required distinguishing workflow-
  proven facts (apt scope, shell placement, micromamba
  invocation) from runner-image assumptions (no
  preinstalled gp, sage-env numpy) that lane63/lane75
  state flatly. Rule: pin rationale marks each claim
  workflow-proven vs first-slot-proves-it. Measure: zero
  §7-style claims quotable only under an unstated image
  assumption.
- Guessed: nothing load-bearing; G1/G2 checked
  clause-by-clause against A1–A5/B1–B5 and artefacts
  re-measured this lane. Not verified: remote head /
  in-flight runs (no gh/git this lane), sage-env contents,
  post-lane76 sheets beyond the c19/dispatch stems.
