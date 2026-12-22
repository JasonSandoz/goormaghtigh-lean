# lane122-5 — cond2 consumption split: t12 row alone, t17 row alone

Verdict first: **H2 OPEN ~86% uncond / ~60% LTS judgement, closes=0,
delta_paid t9 only, BridgeInputs fields unchanged (7).** Wiring prep,
not math. The lane121 consumption patch (+474L into the 5968L venue,
patched 6442L sha `d6d23a0a…a73`, undispatched) is now split into two
separately dispatchable pieces, each dispatched once and Lean-checked
EXIT:0 with clean axioms (below). `lane121_status.patch` STALE, not
applied. No C19 cap400, no R3, no Magma, caps frozen.

## Shape, and why not venue+one-row

Rejected: venue+t12 (6305L), venue+t17 (6116L), and
fragment+`repo_deps`=venue — all three re-elaborate the venue monolith,
which already failed same-shape (run 50969258636, ~48min, no artifact,
`crack104d_t18_bridge_resplit.md`: do not re-dispatch same-shape; 6146L
SIGTERM precedent 51148214964/51148230432). A split that re-pays the
monolith twice is not a split.

Chosen: one small prelude module + one target per row, imported via
heavy-slot `repo_deps`:

- `drafts/lane122_cond2_prelude.lean` (84L, sha `cd15d811…6fa`):
  ONLY the verbatim venue slice the rows reference — helpers
  `xorVec/combo/allCoeffs` + `zero*` defs (venue namespace block) and
  `sigmaCols12/sigmaD0_12` (venue t12 data block), inside
  `namespace GoormaghtighH2StollCond2`. Prelude names (18) ⊆ venue
  names, asserted.
- `drafts/lane122_cond2_t12.lean` (351L, sha `5acdabc0…ecb`):
  `import drafts.lane122_cond2_prelude`, namespace reopened, t12
  fragment verbatim (`lane119_t12_row.txt`, sha `9dccd0ad…3e4`),
  4× `#print axioms`.
- `drafts/lane122_cond2_t17.lean` (163L, sha `46f88720…cc4`):
  same shape, t17 fragment verbatim (`lane116_t17_only.lean:49-185`
  via `lane121_cond2consume_t17_row.txt`).

Each row thus elaborates in the venue namespace against venue-verbatim
helpers/data, in a separate module — the consumption topology S1c will
use to cite `cond2_t12/t17_im_eq_pi2Gamma_enlarged` — without
re-checking C13/t15/t18. This also first-proves `import drafts.…`
resolution under `repo_deps` (previously only root-level kill file
proved; Poitou `import drafts.PoitouBDDFCert` never slot-proved).

## Verification (gen `lane122_cond2_gen.py` → `.log`, EXIT:0)

- Source shas pinned+asserted: venue `afa12638…d7e`, t12 row
  `9dccd0ad…3e4`, t17 src `dfc7126c…252e`, lane121 patch `5ee4e663…601`.
- Prelude slices verbatim substrings of venue; row fragments verbatim
  substrings of sources.
- **Partition check:** t12 fragment + lane121 t17 header/fragment
  re-inserted before venue end-namespace (line 5911) reconstructs the
  lane121 patched venue exactly: 6442L, sha `d6d23a0a…a73`. The split
  pieces are the same +474L insertion, checked separately.
- New names t12=7, t17=10 (17 total = lane121); collisions vs venue 0,
  vs prelude 0, t12∩t17 0, duplicate names 0; sorry=0 in all three
  files; imports: prelude 0, targets exactly
  `import drafts.lane122_cond2_prelude`; axiom prints 4+4.

## Dispatch + harvest (each once, dedupe first)

Dedupe: `gh run list` in-progress runs all predated these targets on
their refs; grep of `drafts/*.md` for the target names 0 hits.
Committed `611ba4e` (own files only), pushed; dispatch ref head
`38a4e29` (one parallel commit ahead, `611ba4e` ancestor verified).
Caps: `timeout_minutes=60` (t12 standalone precedent), no inner
timeout, `oai=false`, `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
`repo_deps=drafts/lane122_cond2_prelude.lean`. Lean slots carry
EXIT+axioms, no RESULT token.

| row | run | slot.log | axioms (4 thms) | elapsed / max RSS |
|---|---|---|---|---|
| t12 | 51166678873 | kind=lean target=`drafts/lane122_cond2_t12.lean` head=`38a4e29…` EXIT:0; REPO_DEP prelude EXIT:0 | shape none, span propext, cond1 propext, cond2 none (2 none/2 propext, sorryAx=0) | 22s / 3,885,496 KB |
| t17 | 51166687345 | kind=lean target=`drafts/lane122_cond2_t17.lean` head=`38a4e29…` EXIT:0; REPO_DEP prelude EXIT:0 | shape none, span propext, cond1 propext, cond2 none (2 none/2 propext, sorryAx=0) | 2s / 844,192 KB |

Logs banked: `lane122_cond2_t12_slot.log`, `lane122_cond2_t17_slot.log`,
`lane122_cond2_t12_repodeps.log`, `lane122_cond2_t17_repodeps.log`
(slot.log + repo-deps.log only; artifact bulk `drafts/*.log` copies
not banked).

## Ceilings whole (never bare "cond2=1")

- t12: tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous enlarged,
  GRH=1, certify 0/0, isoUsed=depUsed=0, kerDim=kerDimUpper=7,
  s=kerDim=7, span 7/7, π₂=im σ 128=128, Stage-1 not
  true-annihilator, 5-saturation UNKNOWN.
- t17: tag=im_eq_pi2Gamma_enlarged, q_computed=0 vacuous enlarged,
  GRH=1, certify 0/0, isoUsed=0 (discharged 51136831968),
  kerDim=kerDimUpper=5, s=kerDim=5, span 5/5, π₂=im σ 32=32,
  Stage-1 not true-annihilator.

## What this does / does not buy

Buys: each enlarged row is now Lean-checked as a separate module
against venue-verbatim context, names resolved in the venue namespace,
so the lane121 patch insertion (or S1c citing these modules directly)
needs no further row-level check; `import drafts.…`+`repo_deps` venue
capability proved. Does not buy: any BridgeInputs field (still 7),
`curve_A` still open — S1a/S1c identification, Coleman logs/shape,
saturation, delta_class/GRH removal still owed per curve. Venue file
itself untouched (write scope `drafts/lane122_cond2*` only); applying
lane121 patch to the venue remains coordinator's call, and a 6442L
monolith slot remains do-not-retry shape.

RESULT lane122_cond2 split=t12_alone+t17_alone shape=prelude_slice_repo_deps_import venue_monolith_recheck=0 partition_eq_lane121_patch=1 patched_sha=d6d23a0a t12_run=51166678873 t12_EXIT:0 t17_run=51166687345 t17_EXIT:0 axioms_t12=2none_2propext axioms_t17=2none_2propext sorryAx=0 collisions=0 sorry=0 bridgeinputs_fields=7 delta_paid=t9_only closes=0 H2_open
EXIT:0

Friction footer: (1) Brief suggested "venue+one row each" — that shape
re-elaborates a venue already failed same-shape (50969258636); briefs
splitting a patch should name the venue's own check status, else lanes
re-derive it. Rule applied: split at the dependency slice, not the
file. (2) Artifact harvest: heavy-slot artifact is 10.8MB because the
workflow copies all `drafts/*.log` into slot-out; extracting
slot.log/repo-deps.log only kept the commit small — workflow could
copy only target-stem logs. (3) Head churn: dispatch ref moved
0153376→3b6c6c8→611ba4e→38a4e29 during the lane; ancestor check
(`gh api compare`) before claiming files-on-ref is now routine.
