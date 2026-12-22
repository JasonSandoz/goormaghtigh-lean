# lane118-8 — Assembly venue land-ready manifest (re-verified @40163f3)

2026-12-22. Repo branch `Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
HEAD `40163f3bccb1e35587e27d4f14aafc05dc0815ea` = pushed ref
(`git ls-remote` same). No local Lean, no commit/push, no main-tree
edit by this lane; wrote only `drafts/lane118_assembly_*`; apply
tests in `/tmp/lane118_assembly` (extract of `git archive HEAD`).
H2 OPEN; wiring only, closes=0, nothing uploadable, no % move.

## Verdict: LAND-READY (apply-ready @40163f3); venue NOT on ref, smoke NOT-RUN pending coordinator commit

`git ls-tree HEAD` has `.github/workflows/heavy-slot.yml`,
`h2_spectral_bridge_full.lean`, `h2_y_mod4_eq2_kill.lean`,
`h2_eisenstein_inert_locks.lean`, and both lane117 patches tracked.
But the venue change itself is NOT landed: workflow on HEAD has
`repo_deps` count 0 and is still the pre-image. Dispatching smoke
with `-f repo_deps=...` against this ref would be vacuous/refused,
so smoke was NOT dispatched. This is the same gate state as
lane117, now re-verified at the newer head; the only new fact is
that nothing since lane117 disturbed the pre-images (see below).
Coordinator action needed is a commit, not another audit.

## Re-verification @40163f3 (this lane, all EXIT as shown)

Delta `35a99e1..40163f3` = 1 commit, 30 files, all `drafts/lane117_*`
(incl. the two assembly patches + `lane117_assembly.md`, now
tracked); no canonical target touched. Pre-images on HEAD and in
worktree identical to lane117, targets clean in `git status`:

| File | sha256 (pre) | Lines |
|---|---|---|
| `.github/workflows/heavy-slot.yml` | `f3a4219b34d46f63c2ffb85a6e5d427ce73e0a6fdca4e0764a30a135e245e98f` | 184 |
| `h2_spectral_bridge_full.lean` | `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a` | 3434 |
| `h2_y_mod4_eq2_kill.lean` | `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3` | — |
| `h2_eisenstein_inert_locks.lean` (smoke target) | `f863d33d2f1ebffcd76450c63489efcfc2b0c025588c64ead697975960d8b51e` | — |
| `drafts/lane117_assembly_venue.patch` | `6b2980b5bf9bdbf65eebe256632c63294eb874221c29f443c009375717c464f7` | 57 |
| `drafts/lane117_assembly_step4.patch` | `882968bb9bdd35a522b1a8b0d844b9ad3853d8670e92240c40250bd1463f245b` | 47 |

Scratch (`git archive HEAD` → `/tmp/lane118_assembly`):

| Test | EXIT |
|---|---|
| `git apply --check` venue alone | 0 (1 file, +33/−0) |
| `git apply --check` step4 alone | 0 (1 file, +12/−4) |
| `git apply --check` venue+step4 combined | 0 |
| Reverse `--check -R` each, unapplied | 1 / 1 (expected: not landed) |
| `cat venue step4 \| sha256sum` = lane116 patch sha | `154fbfec0eebf1b510f28feaf128258a4b99d1ffa0b3c68c3097d3f9a100d73d` = match |
| Scratch venue apply | 0 → workflow `06287bb2fdf53d048ece999b6a1040372ea190453d83880bbd1f697b3130cf45` (217 lines, `repo_deps` ×4), bridge still `0b7fda05…` |
| Scratch workflow YAML parse | 0 (inputs end `…, oai, repo_deps`; step `Build repo deps` after `Install OAI modules`) |
| Scratch step4 `--check` after venue, then apply | 0 / 0 → bridge `4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c` (3442 lines; `closed_mod4 :` ×0, `H.closed_mod4` ×0, `closed_mod4_of_rawSol` ×2, `import h2_y_mod4_eq2_kill` ×1) |
| Scratch reverse `--check -R` both, applied | 0 / 0 |
| Scratch second venue `--check` (idempotence probe) | 1 (refused, expected) |

BridgeInputs @HEAD = 8 fields (`hg`, `closed_small_assembly`,
`pronic_large_t`, `closed_mod4`, `closed_small_t`, `curve_A`,
`curve_B`, `curve_B_small`); step4 removes `closed_mod4` → 7.
Remaining 7 are real math debt; no further field is wire-only.

## Conflicts

None on canonical paths. Worktree is dirty elsewhere (STATUS/
README/OBLIGATIONS/agents/plan, lane116 drafts, pycache deletions,
untracked banked logs — pre-existing, untouched by this lane), but
`git status` for the four canonical targets above is empty, and no
lane118 file touches them. Coordinator must therefore commit by
exact path (below), never `git add -A` / sweep, or the dirty tree
rides along. Any pre-image sha mismatch at landing time = STOP,
regenerate patch, never hand-merge. Never atomic-apply both
halves: venue → smoke green → step4 → bridge slot, each gates next.

## Exact land sequence (coordinator/main only; caps frozen)

Caps: inner 3600 / job 180 / dep 1800 (dep cap is inside the venue
patch). Dedupe `gh run list --workflow heavy-slot.yml` for same
kind+target before each dispatch; always
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`; accept only
slot.log RESULT+EXIT (wrong-ref runs are vacuous).

1. **Venue commit/push — commit ONLY `.github/workflows/heavy-slot.yml`.**
   The lane117 patches are already tracked @40163f3; do NOT
   re-commit them, and do not include this manifest in the venue
   commit (land it separately/with the next drafts sweep if wanted).
   ```sh
   sha256sum .github/workflows/heavy-slot.yml   # must be f3a4219b…2e98f, else STOP
   git apply drafts/lane117_assembly_venue.patch
   sha256sum .github/workflows/heavy-slot.yml h2_spectral_bridge_full.lean
   # must be 06287bb2…0cf45 and 0b7fda05…8e25a (bridge untouched), else STOP
   git add -- .github/workflows/heavy-slot.yml
   git commit -m "H2 assembly venue: heavy-slot repo_deps input (lane117 venue patch)"
   git push origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
   git ls-remote origin Goormaghtigh.goormaghtigh_conjecture.R1.H2  # = new head; record it
   ```
   `repo_deps` defaults `""`, so existing dispatches are
   behaviour-identical until smoke uses it.
2. **Smoke dispatch** (only once step 1 is on the pushed ref —
   re-verify `repo_deps` present on that ref in the same turn):
   ```sh
   gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=false -f target=h2_eisenstein_inert_locks.lean -f repo_deps=h2_y_mod4_eq2_kill.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180
   ```
   Accept conjunctively: repo-deps.log shows kill sha `7cd49811…7a3`
   and `REPO_DEP h2_y_mod4_eq2_kill.lean EXIT:0`; slot.log
   RESULT+EXIT:0; run head = venue head. Dep red = venue/kill-build
   failure, STOP (do not land step4); dep green + target red =
   triage target, venue itself proven.
3. **Step4 commit/push — commit ONLY `h2_spectral_bridge_full.lean`**
   (only after smoke green):
   ```sh
   sha256sum h2_spectral_bridge_full.lean   # must be 0b7fda05…8e25a, else STOP
   git apply drafts/lane117_assembly_step4.patch
   sha256sum h2_spectral_bridge_full.lean   # must be 4e3ea054…b1c4c, fields 8→7, else STOP
   git add -- h2_spectral_bridge_full.lean
   git commit -m "H2 assembly step4: discharge BridgeInputs.closed_mod4 via h2_y_mod4_eq2_kill (8->7 fields)"
   git push origin Goormaghtigh.goormaghtigh_conjecture.R1.H2
   ```
4. **Bridge slot:**
   ```sh
   gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean -f repo_deps=h2_y_mod4_eq2_kill.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180
   ```
   Acceptance (lane116, conjunctive): slot.log + oai.log +
   repo-deps.log banked; 7× `OAI <m> EXIT:0`, sha256 OK ×7,
   `REPO_DEP … EXIT:0` with kill sha `7cd49811…`, target EXIT:0,
   elapsed+RSS+head recorded; fields=7 against that log; axioms
   scratch (`closed_mod4_of_rawSol`/`not_mod12_four`/`no_rawSol`
   ⊆ {propext, Classical.choice, Quot.sound}, sorryAx = FAIL);
   STATUS/plan/README/OBLIGATIONS 8→7 same turn as EXIT:0 (separate
   docs commit — those files are already dirty, reconcile first).
   Import failure = venue gap, edits stay applied-unchecked, not
   "discharged"; defeq failure at `closed_mod4_of_rawSol` = STOP,
   budget `show` + re-pinned patch, never reshape kill theorem.
   Kill's trailing `#print axioms` rides the import (strip only in
   LTS copy).

## Steps-6/7-green log absence: impact (honest)

Still absent @40163f3: `grep -rl 0b7fda05 drafts --include='*.log'`
= 0 hits; only 5 logs name `h2_spectral_bridge_full`, all
`check_20261219_*` (2026-12-19/20), predating steps 6/7
application (2026-12-21). So "steps6/7 green" remains brief-only /
applied-unchecked in repo evidence — do not quote it as
artefact-backed. Impact: none on venue landing or smoke (neither
touches the bridge). It does mean step 4's bridge slot is the
first banked check of the post-step6/7+step4 bridge, carrying two
steps' first-check risk: if it fails, triage step6/7 surface vs
step4 defeq (`closed_mod4_of_rawSol`) before blaming step4, and
budget the slot accordingly (it is not a formality).

RESULT lane118_assembly verdict=land_ready_apply_ready_venue_unlanded_smoke_not_run head=40163f3 pushed_ref=40163f3 venue_on_ref=0 repo_deps_on_HEAD=0 smoke_dispatched=0 venue_patch=drafts/lane117_assembly_venue.patch venue_patch_sha=6b2980b5 step4_patch=drafts/lane117_assembly_step4.patch step4_patch_sha=882968bb concat_eq_lane116=1 pre_workflow_sha=f3a4219b pre_bridge_sha=0b7fda05 post_workflow_sha=06287bb2 post_bridge_sha=4e3ea054 kill_sha=7cd49811 apply_check_venue_EXIT:0 apply_check_step4_EXIT:0 apply_check_combined_EXIT:0 scratch_sequential_apply_EXIT:0 yaml_EXIT:0 conflicts=none_on_canonical_paths commit1=.github/workflows/heavy-slot.yml commit2=h2_spectral_bridge_full.lean steps67_green_log=absent_gap fields=8->7 applied_main=0 lean_checked=0 closes=0 H2_open
EXIT:0

## Friction footer

- Trouble: third consecutive assembly lane (115→116→117→118)
  re-verifying the same apply-ready patches while the venue commit
  — a one-file, behaviour-identical-default change — remains
  unlanded; each re-audit is correct but buys zero H2 progress, and
  the steps-6/7-green log gap persists unbanked.
- Rule: an apply-ready patch with a named gate gets landed or
  explicitly declined by the coordinator in the same cycle; a
  second re-audit lane for an unchanged pre-image is a staffing
  bug — spend the slot on the 7 remaining fields' math debt or on
  banking the steps-6/7 bridge check.
- Measure: next assembly artefact must be venue commit head +
  smoke slot.log/repo-deps.log (RESULT+EXIT); if the next lane118+
  assembly report again says venue_unlanded with identical shas,
  escalate as pipeline stall, not progress.
