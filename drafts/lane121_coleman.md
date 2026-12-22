# lane121-5 — Coleman axioms slot

Verdict first: **H2 OPEN, closes=0, promotions=0, true_ann=0.**
Axioms gate for the lane120 fused-t8 scratch now PASSED on GHA;
this discharges the axioms check only — cert instances still 0,
rows 87–97 OPEN 11/11, row 98 absent, labels presence-only, so
no promotion (true-ann gate not met).

## What ran

- lane120 artefacts were untracked/not on ref at caec247
  (head had advanced to e0c6233 by commit time). Committed exact
  paths only under git lock: `drafts/lane120_coleman_axioms.lean`
  (sha256 5c903a4c…11cf6, 19 `#print axioms`),
  `drafts/lane120_coleman.py`, `drafts/lane120_coleman.md`,
  this file (early draft) → c23062a, pushed, verified on ref
  via gh api (blob f04c5f8e, 16762 bytes).
- Dedupe: no in-progress/queued heavy-slot for this target
  (queued 51161470470 was at e0c6233, pre-target); grep found
  only lane120 md references.
- Dispatched once:
  `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f target=drafts/lane120_coleman_axioms.lean -f inner_timeout_seconds=1800 -f timeout_minutes=60`
  → run 51161531698, head c23062ac, completed success.
- slot.log (saved `drafts/lane121_coleman_slot.log`):
  target+head match, lean `EXIT:0`, elapsed 1s, 19/19 axiom
  lines, sorryAx=0:
  - none (9): alphaFull8_length, alphaHol8_length,
    alphaHol8_prefix, ortho_mod_3pow10, ortho_mod_3pow10_form,
    hol_dot_ne_zero, coeffVal8_zero_dummy, coeffVal8_one,
    fused_numerals
  - [propext] (8): pivot_unit, alpha0_unit, lead_zeroZero,
    lead_zeroNegOne, cond2_t8, cond2_t8_excluded,
    alpha0_unit_bound, p0_gate_t8_finite
  - [propext, Quot.sound] (1): checked_range_empty_t8
  - [propext, Classical.choice, Quot.sound] (1):
    no_slice_point8_of_fused
  All standard axioms only. Lane120 mutations 14/14 (predicate
  level, non-binding 2: alpha0 literal, digest value) unchanged.

RESULT lane121_coleman gha_run=51161531698 head=c23062ac target=drafts/lane120_coleman_axioms.lean axioms_sha256=5c903a4cfb7bd53c28c10bd068a58597173b6fd6c8850c0c1b8c16b626511cf6 theorems=19 none=9 propext=8 propext_quot=1 propext_classical_quot=1 sorryAx=0 mutations=14/14 cert_instances=0 rows87_97_open=11/11 row98=0 promotions=0 true_ann=0 closes=0 EXIT:0

## Friction footer
- Trouble: `gh run download` failed "no space left on device" —
  /tmp tmpfs 512M at 99% (other lanes' slot artefacts, e.g.
  318M lane118_assembly9). Workaround: TMPDIR under workspace,
  extract only slot.log, delete bulk artifact dir (it bundles
  all banked logs). Rule: set TMPDIR to workspace for artifact
  downloads; never keep the whole heavy-slot-log bundle.
- Trouble: head moved caec247→e0c6233 between brief and commit
  (parallel lane). Rule: fetch under lock and re-verify target
  absence on the fetched head before committing (done).
- Guessed: nothing load-bearing. Not verified: label maths,
  row 98, cert-instance packaging (digest-value theorem still
  owed per lane120).
