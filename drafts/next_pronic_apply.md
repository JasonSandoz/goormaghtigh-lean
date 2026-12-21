# Next pronic apply — main-agent execution card

Date: 2026-12-21. Scope: this sheet only; author ran no
Lean/git/heavy CAS. Payloads: `drafts/swarm80_pronic_edits.md`
(final checklist, swarm79 wins on conflict),
`drafts/pronic_hensel_exact.md`, `drafts/finish_pronic.md`.
Do not re-derive payload text here.

## Pre-state re-verified at writing (light grep only)

- `hensel_split_full.lean` present, no `hensel_split.lean`:
  rename NOT applied.
- `h2_check.sh` 43 lines: extension NOT applied.
- `Q ≠ 0` count in `h2_pronic_complete_bhv.lean`: 0: BHV
  repair NOT applied.
Any deviation at apply time = partial apply: STOP, diff
against payload docs, never stack a second apply.

## Apply order (main only, hand edits, no git apply)

1. Stage A harness extension verbatim per
   `h2_check_extension_apply.md` (extraction asserts,
   backup, `.gitignore=.h2build/`, lint exactness).
2. Stage B rename: `mv hensel_split_full.lean
   hensel_split.lean`; B1 uncomment `import
   quad_ideal_bridge` at :12 by hand; B2–B4 three
   `qadic_aligned` → `qadic_aligned_jay` import edits;
   B5 text refs README:2485, OBLIGATIONS:2293-2294,
   h2_free_aligned:14.
3. BHV `Q ≠ 0` two-hunk repair, source + concatenated
   copy (structure + call site `pow_ne_zero`).
4. General-k bridge check only after rename checks pass.

## Venue update (2026-12-21, supersedes local gate prose)

Local B+D memory gate no longer blocks checks: GitHub
heavy-slot runners (15 GiB, parallel per-target) are the
venue. Caveat: workflow LEAN_PATH has workspace root +
Mathlib, but local-dep oleans (quad_ideal_bridge,
hensel_split, qadic_aligned_jay, small_bases) are not
built on the runner — dispatching an importer directly
fails missing-olean. Either (a) extend workflow with a
local-dep build step in topo order, or (b) dispatch
leaf modules first and accept no cross-run olean reuse.
Option (a) is the real fix; record choice in dispatch log.

Acceptance per check: EXIT:0 + log artefact folded +
sha256 in STATUS same turn; axioms scratch standard-only
for BHV/general-k; no pronic_large_t claim from rename
alone (closes no curve).

## Friction footer
- Pronic sheets stacked (20+ files) over zero applied
  edits: next artefact must be the applied rename diff
  or a dated STOP, not another checklist.
- Venue change (GHA) invalidates gate prose in older
  sheets: every apply card must name venue + dep-olean
  handling at dispatch time.
- `git apply` of pronic_hensel_patch.md is corrupt
  (swarm79): hand edits only, anchors re-grepped first.
