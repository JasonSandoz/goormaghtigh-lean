# lane114 — Coleman t8 labels adopted (default combo): 2 defects found/fixed in scope copy

Head `d1b629d`. Scope only `drafts/lane114_coleman.*`; no git, no
local Lean. Ceiling whole: H2 OPEN, `true_ann=0`, promotions=0, t8
not closed, labels presence only (§12 rows 87–97 OPEN), fused
emission unimplemented/refusing, nothing uploadable. **No promotion
claim.**

## The 2 defects (measured, not quoted)

Adoption itself is clean (below), but
`python3 drafts/gen_t8_promotion.py --finite-only --check …`
REFUSEs `pin-drift` EXIT:1 — exactly 2 of its 18 pins drifted, so
the finite layer cannot even regenerate:

1. `drafts/coleman_t8_export_fix.py`: pin `340da923…669ad` ≠
   actual `9c0d9c6a…47b`.
2. `drafts/gen_cond2_bridge.py`: pin `b31c30b4…8395` ≠ actual
   `445129f9…d83` (the enlarged c13/t15/t18 generator; its sha is
   independently recorded in `drafts/swarm112_t17_cond2_spec.md`).

Other 16 pins match, incl. the consumed bridge
`drafts/h2_stoll_cond2_bridge.lean` (`0bc6d5d3…`, 69 theorems,
`cond2_t8`/`cond2_t8_excluded` present) — so this is pin-table
staleness, not a changed t8 artefact.

## Fix (scope copy + patch script; main applies)

`drafts/lane114_coleman.py` re-pins **only after semantic guards**
(gen rule: never edit a pin to fit): exporter anchors verified
(`omega_factor = 2·4^(i+1−t)`, factor applied once to log row `/2`,
kernel of scaled log row, `alpha_full` unweighted scale∈{1,2},
plain-dot ortho, `scaling_exponent`) + exporter `--self-test`
EXIT:0; gen_cond2 sha = swarm112-recorded + `ENLARGED_ORDER`
anchor + bridge pin/theorems above. Any guard failure ⇒ STOP, no
copy written. Default run wrote `drafts/lane114_coleman.patched.py`
— diff vs gen is exactly the 2 pin lines, labels byte-unchanged.
Main landing: `python3 drafts/lane114_coleman.py --apply-main`
(same guards, re-pins `gen_t8_promotion.py` in place), then delete
the scope copy. Not applied by this lane (scope).

## Validation (run this lane, EXIT:0)

- Labels 11/11: AST-parsed `MAIN_LABELS`(6)+`MAIN_DECISIONS`(5),
  key order exact, all non-empty strings, **verbatim vs
  `swarm117_coleman_labels.md` §1** (incl. L1 desk-coordinate fix
  `[(0,0) − infinity]`, no bare `[(0,1)` D0), no placeholders:
  `ADOPTED_BLOCK_OK keys=11 nonempty=11 verbatim_swarm117=11`.
- OBLIGATIONS rows 87–97: each present once, OPEN (91
  OPEN-PUBLISHED; 93/96/97 records).
- Patched copy: pins 18/18, `--finite-only` emit (temp) +
  `--check` byte-identical OK; bare run still REFUSEs
  `fused-emission-not-implemented`; `coleman_t8_promotion.py
  --selftest` green, `labels_missing=0` (presence only).

Residual, not fixed here (out of scope, for main's landing edit):
OBLIGATIONS §12 still cites gen `:150-164` / rows 94–95 `:158-164`
(adopted block is now gen :149–326), and rows 96/97 still say
"droppable to decisions-only at adoption" although the default
combo kept them as ledger rows. Neither affects labels/pins.

RESULT lane114_coleman labels=11/11_verbatim_swarm117 rows87-97=11_OPEN defects=2_pin_drifts_exporter+gen_cond2 fixed_in_scope_copy=1 diff_lines=2 pins_ok=18/18 finite_emit_check=OK fused_refuses=1 labels_missing=0 lean_fused_ready=1_presence_only true_ann=0 promotions=0 closes=0 EXIT:0

## Friction footer
- Trouble: adoption flipped `labels_missing=0` while gen's pin
  table was already stale on 2 artefacts, so the first downstream
  consumer (`--finite-only --check`) refuses for a reason no label
  sheet mentions. Rule: adoption edit sets must end with the
  generator's own `--check`/emit refusal quoted in RESULT, not
  just the presence flip. Measure: main's `--apply-main` run +
  gen `--finite-only --check` EXIT:0 quoted before emission work.
- Trouble: brief said "2 defects reported" without naming them;
  they were recoverable only by running the generator. Rule:
  defect briefs quote the failing command + first REFUSE line.
- Guessed: the 2 defects = the 2 pin drifts (exact count match,
  functional blocker). Not verified: label mathematics (main
  review gate, unchanged), exporter edit history (no git; guarded
  semantically instead), Lean (none run, per brief).
