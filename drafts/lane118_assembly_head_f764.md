# lane118-9 — Assembly step4 venue @f764d4b + bridge slot dispatched

2026-12-22. HEAD=pushed ref `f764d4b406b2361cab1b3f1150d7ca35d196ac98`
(branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`, ls-remote match).
No commit, no local Lean, no main-tree edit; only this file
(`drafts/lane118_assembly*`); scratch `/tmp/lane118_assembly9`
(`git archive HEAD`). H2 OPEN, closes=0, no % move.

## Verdict: venue STILL unlanded; patches apply-ready; steps6/7 bridge slot DISPATCHED

Delta since lane118 manifest (@40163f3): HEAD f764d4b touched only
docs + lane116/moonshot drafts; canonical pre-images unchanged,
clean in `git status`:

| File | sha256 |
|---|---|
| `.github/workflows/heavy-slot.yml` (`repo_deps` count 0) | `f3a4219b34d46f63c2ffb85a6e5d427ce73e0a6fdca4e0764a30a135e245e98f` |
| `h2_spectral_bridge_full.lean` | `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a` |
| `h2_y_mod4_eq2_kill.lean` | `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3` |
| `drafts/lane117_assembly_venue.patch` | `6b2980b5bf9bdbf65eebe256632c63294eb874221c29f443c009375717c464f7` |
| `drafts/lane117_assembly_step4.patch` | `882968bb9bdd35a522b1a8b0d844b9ad3853d8670e92240c40250bd1463f245b` |

Scratch dry-run @f764d4b (all this lane):
`git apply --check` venue EXIT:0, step4 EXIT:0; venue apply EXIT:0
→ workflow `06287bb2fdf53d048ece999b6a1040372ea190453d83880bbd1f697b3130cf45`,
YAML parse EXIT:0 (inputs end `…, oai, repo_deps`; step
`Build repo deps` after `Install OAI modules`); step4 `--check`
after venue EXIT:0, apply EXIT:0 → bridge
`4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c`,
`closed_mod4 :` ×0, `closed_mod4_of_rawSol` ×2,
`import h2_y_mod4_eq2_kill` ×1.

BridgeInputs fields explicit grep pre→post: `hg` 1→1,
`closed_small_assembly` 1→1, `pronic_large_t` 1→1,
`closed_mod4` 1→0, `closed_small_t` 1→1, `curve_A` 1→1,
`curve_B` 1→1, `curve_B_small` 1→1. So 8→7; remaining 7 are
real math debt, none wire-only.

## GHA dispatch: what was / was not possible

- Venue smoke (`repo_deps=…`) NOT dispatchable: `repo_deps` absent
  on pushed ref; dispatching it would be refused/vacuous. Gate is
  unchanged: coordinator venue commit (ONLY
  `.github/workflows/heavy-slot.yml`, exact sequence in
  `drafts/lane118_assembly_manifest.md`) → smoke → step4 commit
  (ONLY bridge) → bridge slot with `repo_deps`. Never atomic.
- Instead dispatched the one useful slot available now, banking
  the steps-6/7-green log gap (no log names bridge sha
  `0b7fda05…`; last bridge EXIT:0 in STATUS is 2026-12-19,
  pre-steps6/7): current 8-field bridge needs no venue because
  `h2_t20_t21_finite.olean` + `h2_t22_y4096_ext.olean` are tracked
  (`git ls-files`), OAI via `oai=true`.
  ```sh
  gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180
  ```
  dispatch_EXIT:0, run **51154402659**
  (https://github.com/JasonSandoz/goormaghtigh-lean/actions/runs/51154402659),
  headSha f764d4b, queued→in_progress at report time.
  Dedupe caveat: two runs (51154123260, 51154130775, same head)
  were already in_progress; `gh run list/view --log` does not
  expose their targets while running, so same kind+target could
  not be excluded — concurrency group queues (cancel=false), so
  worst case is a duplicate banked log, no cancellation.
  Acceptance: harvest artifact, slot.log RESULT+EXIT:0 + oai.log
  7× EXIT:0 at head f764d4b = steps6/7 banked; red = triage
  steps6/7 surface BEFORE step4 ever lands (that is the point).

RESULT lane118_assembly9 head=f764d4b pushed_ref=f764d4b venue_on_ref=0 repo_deps_on_HEAD=0 fields=8->7 venue_patch_sha=6b2980b5 step4_patch_sha=882968bb apply_check_venue_EXIT:0 apply_check_step4_EXIT:0 scratch_sequential_apply_EXIT:0 yaml_EXIT:0 post_workflow_sha=06287bb2 post_bridge_sha=4e3ea054 smoke_dispatched=0 smoke_blocked=venue_unlanded bridge_slot_run=51154402659 bridge_slot_status=in_progress bridge_slot_head=f764d4b applied_main=0 lean_checked_local=0 closes=0 H2_open
EXIT:0

## Friction footer

- Trouble: 5th consecutive assembly lane (115→116→117→118→118-9)
  re-verifying identical shas; venue commit still unlanded, so
  step4 (8→7) remains gated on a one-file, default-empty workflow
  commit only the coordinator can make (no-commit scope here).
  `gh run list` hides dispatch targets, making dedupe unverifiable
  for in-progress runs.
- Rule: coordinator lands venue or explicitly declines this cycle;
  no further assembly re-audit lanes until venue head moves.
  Harvest 51154402659 slot.log into drafts/ (named with bridge
  sha) so steps6/7-green becomes artefact-backed.
- Measure: next assembly artefact = venue commit head + smoke
  repo-deps.log RESULT+EXIT, or a recorded decline; another
  identical-sha audit = pipeline stall, escalate.
