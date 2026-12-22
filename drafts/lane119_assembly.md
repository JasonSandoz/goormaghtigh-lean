# lane119-6 — Assembly venue land sequence / smoke re-verified @e40beb8

2026-12-22. Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`.
Brief head `e40beb827ce988caec5b20d101250a4e95c045bb` (= pushed ref at
lane start). No local Lean; wrote only `drafts/lane119_assembly*`;
scratch was minimal pathspec extract in `/tmp` (full-tree archive
ENOSPC, see friction). H2 OPEN, closes=0, wiring only, no % move.

## Verdict: venue STILL NOT on ref — smoke NOT dispatched; both patches now applied-uncommitted in shared worktree, land by exact-path split commits

At brief head e40beb8 and at every recheck since (head churned
e40beb8 -> a5dd1d6 -> 25fd628 -> 44b1c1f during this lane, all
`drafts/lane119_*` commits only, canonical files untouched on HEAD),
`git show HEAD:.github/workflows/heavy-slot.yml | grep -c repo_deps`
= 0 and HEAD = `git ls-remote` each time. So the venue is not on the
pushed ref and a smoke dispatch with `-f repo_deps=...` would still
be refused/vacuous: smoke NOT dispatched, per gate. Dedupe also not
clean: heavy-slot run 51156480742 (head a5dd1d6) in_progress with
target not exposed by `gh run list`, so same kind+target cannot be
excluded even if the venue lands this cycle.

New state vs lane118 manifest/head_f764: the shared worktree now has
BOTH patches applied, uncommitted, by the separate coordinator —
exactly the post-image shas, nothing else canonical dirty:

| File | HEAD (pre, on ref) | Worktree (post, uncommitted) |
|---|---|---|
| `.github/workflows/heavy-slot.yml` | `f3a4219b34d46f63c2ffb85a6e5d427ce73e0a6fdca4e0764a30a135e245e98f`, repo_deps x0 | `06287bb2fdf53d048ece999b6a1040372ea190453d83880bbd1f697b3130cf45`, repo_deps x4 |
| `h2_spectral_bridge_full.lean` | `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a` | `4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c` |
| `h2_y_mod4_eq2_kill.lean` | `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3` | clean |
| `h2_eisenstein_inert_locks.lean` (smoke target) | `f863d33d2f1ebffcd76450c63489efcfc2b0c025588c64ead697975960d8b51e` | clean |
| `drafts/lane117_assembly_venue.patch` | `6b2980b5bf9bdbf65eebe256632c63294eb874221c29f443c009375717c464f7` | clean |
| `drafts/lane117_assembly_step4.patch` | `882968bb9bdd35a522b1a8b0d844b9ad3853d8670e92240c40250bd1463f245b` | clean |

`git diff --stat` on the two canonical files = workflow +33/-0,
bridge +12/-4, matching the two patches exactly. This is safe ONLY
if landed as split exact-path commits with the smoke between pushes
(sequence below); a single commit containing both, or any
`git add -A`/sweep (tree also has pycache deletions/modifications,
untracked banked logs, other lanes' drafts), breaks the gate.

## Apply-check re-verification @e40beb8 (scratch, this lane)

Delta f764d4b..e40beb8 = 1 commit, 54 files, all `drafts/lane118_*`;
e40beb8..44b1c1f = 7 commits, 27 files, all `drafts/lane119_*`; no
canonical target touched on HEAD in either delta. Minimal scratch
(`git archive e40beb8` pathspec: workflow, bridge, kill, smoke
target, both patches; 280K):

| Test | EXIT |
|---|---|
| `git apply --check` venue alone / step4 alone / combined | 0 / 0 / 0 |
| Reverse `--check -R` each, unapplied | 1 / 1 (expected: not landed) |
| `cat venue step4 \| sha256sum` | `154fbfec0eebf1b510f28feaf128258a4b99d1ffa0b3c68c3097d3f9a100d73d` = lane116 concat |
| Scratch venue apply | 0 -> workflow `06287bb2...0cf45` (217 lines, repo_deps x4), bridge still `0b7fda05...` |
| Scratch workflow YAML parse | 0 (inputs end `..., oai, repo_deps`) |
| Scratch step4 `--check` after venue, then apply | 0 / 0 -> bridge `4e3ea054...b1c4c` (3442 lines; `closed_mod4 :` x0, `closed_mod4_of_rawSol` x2, `import h2_y_mod4_eq2_kill` x1) |
| Scratch reverse `--check -R` both, applied | 0 / 0 |
| Scratch second venue `--check` (idempotence probe) | 1 (refused, expected) |

BridgeInputs fields: `closed_small_assembly`, `pronic_large_t`,
`closed_small_t`, `curve_A`, `curve_B`, `curve_B_small` each 1->1,
`closed_mod4` 1->0 (plus `hg` unchanged); 8->7, remaining 7 are real
math debt, none wire-only. Scratch post shas = current worktree
shas, confirming the worktree application is exactly these patches.

## Steps-6/7 bridge slot: run-level green, RESULT line still unbanked

Run 51154402659 (dispatched lane118-9, head f764d4b, target
`h2_spectral_bridge_full.lean` pre-image `0b7fda05...`, unchanged
through e40beb8/44b1c1f) completed success. Workflow log verified
this lane: target bridge, OAI 7x `EXIT:0`, target `EXIT:0`. Artifact
`heavy-slot-log` (10.7MB) extract to /tmp failed ENOSPC (tmpfs 91%
full from other lanes), so slot.log RESULT line was not harvested
into the repo: quote steps6/7 as run-level green at f764d4b, not
artefact-banked. Impact on sequence: step4's bridge slot no longer
carries first-check risk for the steps6/7 surface (that surface is
green at identical bridge sha); residual risk is step4 defeq
(`closed_mod4_of_rawSol`) + venue import path only.

## Updated land sequence (coordinator/main; caps frozen inner 3600 / job 180 / dep 1800)

Gate on shas, not head sha — head is churning with drafts-only
commits. Any sha mismatch below = STOP, regenerate, never hand-merge,
never re-apply a patch whose post-image is already in the worktree.
Always `--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`; accept
only slot.log RESULT+EXIT (wrong-ref runs are vacuous); dedupe
`gh run list --workflow heavy-slot.yml` before each dispatch (note
in-progress targets are not exposed — wait for 51156480742 or
identify it before dispatching smoke/bridge).

1. **Venue commit/push — commit ONLY `.github/workflows/heavy-slot.yml`**
   (already applied in worktree; do NOT re-apply, do NOT include the
   bridge or this file):
   ```sh
   sha256sum .github/workflows/heavy-slot.yml h2_spectral_bridge_full.lean
   # must be 06287bb2...0cf45 and 4e3ea054...b1c4c, else STOP
   git show HEAD:.github/workflows/heavy-slot.yml | grep -c repo_deps  # must be 0
   git add -- .github/workflows/heavy-slot.yml
   git commit -m "H2 assembly venue: heavy-slot repo_deps input (lane117 venue patch)"
   git push origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
   git ls-remote origin Goormaghtigh.goormaghtigh_conjecture.R1.H2  # record venue head
   git show HEAD:.github/workflows/heavy-slot.yml | grep -c repo_deps  # must now be 4
   ```
   `repo_deps` defaults `""`; existing dispatches behaviour-identical.
   After this commit the bridge remains modified-uncommitted — that
   is expected; protect it from sweeps/resets until step 3.
2. **Smoke dispatch** (only once step 1 is on the pushed ref and
   dedupe is clean):
   ```sh
   gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=false -f target=h2_eisenstein_inert_locks.lean -f repo_deps=h2_y_mod4_eq2_kill.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180
   ```
   Accept conjunctively: run head = venue head; repo-deps.log shows
   kill sha `7cd49811...7a3` and `REPO_DEP h2_y_mod4_eq2_kill.lean
   EXIT:0`; slot.log RESULT+EXIT:0. Dep red = venue/kill-build
   failure, STOP (bridge stays uncommitted); dep green + target red
   = triage target, venue proven.
3. **Step4 commit/push — commit ONLY `h2_spectral_bridge_full.lean`**
   (only after smoke green; already applied, do NOT re-apply):
   ```sh
   sha256sum h2_spectral_bridge_full.lean  # must be 4e3ea054...b1c4c, else STOP
   git add -- h2_spectral_bridge_full.lean
   git commit -m "H2 assembly step4: discharge BridgeInputs.closed_mod4 via h2_y_mod4_eq2_kill (8->7 fields)"
   git push origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
   ```
4. **Bridge slot:**
   ```sh
   gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean -f repo_deps=h2_y_mod4_eq2_kill.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180
   ```
   Acceptance (conjunctive): slot.log + oai.log + repo-deps.log
   banked; 7x `OAI <m> EXIT:0`; `REPO_DEP ... EXIT:0` with kill sha
   `7cd49811...`; slot.log RESULT+EXIT:0; elapsed+RSS+head recorded;
   fields=7 against that log; axioms scratch
   (`closed_mod4_of_rawSol`/`not_mod12_four`/`no_rawSol` subset of
   {propext, Classical.choice, Quot.sound}, sorryAx = FAIL);
   STATUS/plan/README/OBLIGATIONS 8->7 same turn as EXIT:0 (separate
   docs commit). Import failure = venue gap, step4 stays
   applied-unchecked, not "discharged"; defeq failure at
   `closed_mod4_of_rawSol` = STOP, budget `show` + re-pinned patch,
   never reshape kill theorem. Kill's trailing `#print axioms` rides
   the import (strip only in LTS copy).

## Conflict risks

- Both post-images sit uncommitted in a tree shared by concurrent
  lanes/coordinators with heavy pycache/log churn: highest risk is a
  sweep commit landing venue+step4 atomically (gate broken, smoke
  meaningless) or a reset/checkout discarding the applied bridge.
  Mitigation is exact-path adds only, every lane, until step 3 lands.
- Head churn (3 heads during this lane, all drafts-only) makes any
  head-pinned instruction stale within minutes; sha gates above are
  the durable check. If a canonical file changes on HEAD, STOP.
- Dedupe blind spot: `gh run list` hides in-progress targets
  (51156480742 unknown); concurrency group queues (cancel=false),
  so worst case duplicate banked log, no cancellation.
- /tmp tmpfs 91% full: full-tree `git archive` scratch and artifact
  harvests ENOSPC; use pathspec extracts / harvest to workspace.

RESULT lane119_assembly verdict=venue_not_on_ref_smoke_not_dispatched_both_patches_applied_uncommitted_split_land_sequence brief_head=e40beb8 last_recheck_head=44b1c1f pushed_ref_eq_HEAD=1 venue_on_ref=0 repo_deps_on_HEAD=0 repo_deps_worktree=4 smoke_dispatched=0 dedupe_clean=0 inprogress_run=51156480742 venue_patch_sha=6b2980b5 step4_patch_sha=882968bb concat_sha=154fbfec pre_workflow_sha=f3a4219b post_workflow_sha=06287bb2 pre_bridge_sha=0b7fda05 post_bridge_sha=4e3ea054 kill_sha=7cd49811 apply_check_venue_EXIT:0 apply_check_step4_EXIT:0 apply_check_combined_EXIT:0 scratch_sequential_apply_EXIT:0 yaml_EXIT:0 worktree_applied_both=1 commit1=.github/workflows/heavy-slot.yml commit2=h2_spectral_bridge_full.lean bridge_slot_51154402659=success_run_level steps67_result_banked=0 fields=8->7 lean_checked_local=0 closes=0 H2_open
EXIT:0

## Friction footer

- Trouble: 6th consecutive assembly lane (115->116->117->118->118-9
  ->119-6) re-verifying identical shas; venue still unlanded, and
  now both halves sit applied-uncommitted in the shared tree, which
  converts a staffing stall into a live atomic-commit risk. Head
  moved 3x mid-lane; /tmp ENOSPC killed full-archive scratch and
  artifact harvest.
- Rule: coordinator executes the split land sequence this cycle or
  explicitly declines and reverts the worktree application; no
  further assembly re-audit lanes. Scratch = pathspec extract only;
  harvest artifacts to workspace, never /tmp.
- Measure: next assembly artefact = venue commit head + smoke
  slot.log/repo-deps.log RESULT+EXIT; another identical-sha audit,
  or a combined venue+step4 commit, = pipeline failure, escalate.
