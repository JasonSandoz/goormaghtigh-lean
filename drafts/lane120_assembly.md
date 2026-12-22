# lane120-7 — Assembly step4 land sequence + smoke card @caec247

2026-12-22. Branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
HEAD=remote=`caec247c901a57c73b04a1f36966b25ceb76c2c0`. No local Lean,
no commit/revert/dispatch; wrote only this file; scratch = 280K pathspec
extract in /tmp, cleaned. H2 OPEN, closes=0, wiring only, no % move.

## Verdict: venue STILL not on ref; both patches applied-uncommitted exactly; dedupe now clean; smoke NOT dispatched (gate), card ready below

Unchanged from lane119-6 except head advanced (drafts-only commits;
`d8a8f2c` = lane119-6 itself) and its dedupe blocker cleared:
`gh run list --workflow heavy-slot.yml --status in_progress` and
`--status queued` both empty (51156480742 completed success).
`git show HEAD:.github/workflows/heavy-slot.yml | grep -c repo_deps`
= 0, so dispatching `-f repo_deps=...` now would still be refused/
vacuous. Assembly-only diff (`git diff -- <2 files>`; rest of tree =
pycache churn + other lanes' untracked drafts/logs, untouched here):

| File | HEAD (on ref) | Worktree (uncommitted) |
|---|---|---|
| `.github/workflows/heavy-slot.yml` | `f3a4219b34d46f63c2ffb85a6e5d427ce73e0a6fdca4e0764a30a135e245e98f` 184L repo_deps x0 | `06287bb2fdf53d048ece999b6a1040372ea190453d83880bbd1f697b3130cf45` 217L repo_deps x4 (+33/-0) |
| `h2_spectral_bridge_full.lean` | `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a` 3434L | `4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c` 3442L (+12/-4) |
| `h2_y_mod4_eq2_kill.lean` | `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3` | clean |
| `h2_eisenstein_inert_locks.lean` (smoke target) | `f863d33d2f1ebffcd76450c63489efcfc2b0c025588c64ead697975960d8b51e` | clean |
| `drafts/lane117_assembly_venue.patch` | `6b2980b5bf9bdbf65eebe256632c63294eb874221c29f443c009375717c464f7` | clean |
| `drafts/lane117_assembly_step4.patch` | `882968bb9bdd35a522b1a8b0d844b9ad3853d8670e92240c40250bd1463f245b` | clean |

Concat `cat venue step4 | sha256sum` =
`154fbfec0eebf1b510f28feaf128258a4b99d1ffa0b3c68c3097d3f9a100d73d`
(= lane116/117/118/119). Worktree diff = the two patches exactly
(only delta: git's hunk-header context suffixes, e.g. `@@ ... @@ jobs:`).

## Apply / idempotence verification (this lane, @caec247)

| Test | EXIT |
|---|---|
| Worktree (applied): `git apply --check` venue / step4 | 1 / 1 (refused — cannot double-apply) |
| Worktree (applied): `git apply --check -R` venue / step4 | 0 / 0 (exactly the patches, reversible) |
| Pristine scratch: fwd `--check` venue / step4 / combined | 0 / 0 / 0 |
| Pristine scratch: rev `--check -R` venue / step4 | 1 / 1 (not landed) |
| Scratch apply venue | 0 -> workflow `06287bb2...0cf45` = worktree |
| Scratch YAML parse | 0, inputs `[kind,target,args,env,inner_timeout_seconds,timeout_minutes,oai,repo_deps]` |
| Scratch 2nd venue `--check` (idempotence probe) | 1 (refused, expected) |
| Scratch step4 `--check` after venue, apply, 2nd `--check` | 0 / 0 -> bridge `4e3ea054...b1c4c` = worktree / 1 |
| Scratch rev `--check -R` both, applied | 0 / 0 |

Post-bridge markers: `closed_mod4 :` x0, `closed_mod4_of_rawSol` x2,
`import h2_y_mod4_eq2_kill` x1; BridgeInputs 8->7 (`closed_mod4`
discharged; remaining 7 = real math debt, none wire-only). Step4
content: import + delete field + `closed_mod4_of_rawSol` via
`GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible` +
`repunit_sum_eq_of_rawSol` + `no_rawSol` call-site swap. Venue
content: `repo_deps` input (default `""`, existing dispatches
behaviour-identical) + lean-only build step (path-guarded, dep cap
1800s, `REPO_DEP <src> EXIT:0` into `slot-out/repo-deps.log`).

## Land sequence (coordinator/main only; caps frozen inner 3600 / job 180 / dep 1800)

Gate on shas, not head (head churns drafts-only). Any sha mismatch =
STOP, regenerate, never hand-merge, never re-apply (post-images
already in worktree), never `git add -A` (pycache/log churn in tree;
a combined venue+step4 commit breaks the smoke gate). Always
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`; accept only
slot.log RESULT+EXIT; re-check dedupe (in_progress+queued empty)
immediately before each dispatch.

1. **Venue commit/push — ONLY `.github/workflows/heavy-slot.yml`:**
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
   Bridge stays modified-uncommitted after this — expected; protect
   from sweeps/resets until step 3.
2. **Smoke dispatch** — card below (only once step 1 is on pushed ref).
3. **Step4 commit/push — ONLY `h2_spectral_bridge_full.lean`**
   (only after smoke green):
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
   Accept conjunctively: slot.log+oai.log+repo-deps.log banked;
   7x `OAI <m> EXIT:0`; `REPO_DEP h2_y_mod4_eq2_kill.lean EXIT:0`
   with kill sha `7cd49811...7a3`; slot.log RESULT+EXIT:0;
   elapsed+RSS+head recorded; fields=7 against that log; axioms
   scratch (`closed_mod4_of_rawSol`/`not_mod12_four`/`no_rawSol`
   subset of {propext, Classical.choice, Quot.sound}, sorryAx=FAIL);
   STATUS/plan/README/OBLIGATIONS 8->7 same turn as EXIT:0 (separate
   docs commit). Import failure = venue gap, step4 applied-unchecked,
   not "discharged"; defeq failure at `closed_mod4_of_rawSol` = STOP,
   budget `show` + re-pinned patch, never reshape kill theorem.
   (Steps6/7 surface already run-level green at identical pre-bridge
   sha, run 51154402659; residual risk = step4 defeq + import path.)

## Smoke dispatch card (step 2, verbatim)

- Preconditions: venue head pushed (repo_deps x4 on HEAD), dedupe
  clean, bridge still uncommitted at `4e3ea054...b1c4c`.
- Command:
  ```sh
  gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=false -f target=h2_eisenstein_inert_locks.lean -f repo_deps=h2_y_mod4_eq2_kill.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180
  ```
- Why this target: small (345L, sha `f863d33d...51e`, clean on ref),
  exercises repo_deps build+import path without paying bridge cost;
  kill dep is the exact step4 dependency.
- Accept conjunctively: run head = venue head; repo-deps.log shows
  kill sha `7cd49811...7a3` + `REPO_DEP h2_y_mod4_eq2_kill.lean
  EXIT:0`; slot.log RESULT+EXIT:0; harvest both logs to workspace
  (not /tmp, 98% full).
- Failure triage: dep red = venue/kill-build failure, STOP (bridge
  stays uncommitted, do not land step4); dep green + target red =
  triage target only, venue proven, step4 may land; dispatch refused
  on unknown input = venue not actually on ref, recheck step 1.

## Conflict risks

- Both post-images uncommitted in a shared tree: sweep commit
  (venue+step4 atomic) or reset/checkout discarding bridge are the
  live risks; exact-path adds only, every lane, until step 3.
- Head-pinned instructions go stale in minutes; sha gates are durable.
- /tmp 98% full (11M free): pathspec scratch + workspace harvest only.

RESULT lane120_assembly verdict=venue_not_on_ref_smoke_not_dispatched_both_patches_applied_uncommitted_exact_dedupe_clean_split_land_sequence_and_smoke_card_ready head=caec247 remote_eq_HEAD=1 venue_on_ref=0 repo_deps_HEAD=0 repo_deps_WT=4 smoke_dispatched=0 dedupe_inprogress=0 dedupe_queued=0 venue_patch_sha=6b2980b5 step4_patch_sha=882968bb concat_sha=154fbfec pre_workflow_sha=f3a4219b post_workflow_sha=06287bb2 pre_bridge_sha=0b7fda05 post_bridge_sha=4e3ea054 kill_sha=7cd49811 smoke_target_sha=f863d33d wt_fwd_check=1/1 wt_rev_check=0/0 pristine_fwd_check=0/0/0 scratch_sequential_apply_EXIT:0 scratch_reproduces_WT_shas=1 second_apply_refused=1/1 yaml_EXIT:0 diff_eq_patches_mod_hunk_suffix=1 commit1=.github/workflows/heavy-slot.yml commit2=h2_spectral_bridge_full.lean fields=8->7 lean_checked_local=0 closes=0 H2_open
EXIT:0

## Friction footer

- Trouble: 7th consecutive assembly lane (115->116->117->118->118-9
  ->119-6->120-7) re-verifying identical shas; venue still unlanded
  though dedupe blocker has now cleared and both post-images sit
  applied-uncommitted in the shared tree (atomic-commit/reset risk).
  /tmp 98% full.
- Rule: coordinator executes split land sequence + smoke card this
  cycle or explicitly declines and reverts the worktree application;
  no further assembly re-audit lanes. Scratch = pathspec extract;
  harvest artifacts to workspace, never /tmp.
- Measure: next assembly artefact = venue commit head + smoke
  slot.log/repo-deps.log RESULT+EXIT; another identical-sha audit,
  or a combined venue+step4 commit, = pipeline failure, escalate.
