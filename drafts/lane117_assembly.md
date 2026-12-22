# lane117-8 — Assembly venue smoke gate + step4 staged split

2026-12-22. Read `drafts/lane116_assembly.md` fully. No git writes,
no local Lean, main-tree workflow/bridge NOT edited. Wrote only
`drafts/lane117_assembly*`; scratch apply in `/tmp` only.
H2 OPEN; wiring only, closes=0, nothing uploadable, no % move.

## Verdict: SPLIT STAGED + APPLY-READY; venue NOT landed, smoke NOT dispatched

Head moved during this lane: briefed `b314a9f` → `35a99e1`
("Moonshots230-239…", 21 moonshot files only, verified via
`gh api …/commits/35a99e1…`). Pushed ref rechecked twice
(`git ls-remote`): first `b314a9f`, then `35a99e1` = local HEAD.
Venue is on neither: workflow still pre-image, `repo_deps` absent
(grep count 0). Per gate, smoke dispatch was therefore NOT run
(dispatching `repo_deps=` against a ref whose workflow lacks the
input would be vacuous/refused). Coordinator must land venue
(step 1 below) before any smoke.

Pre-images re-verified at both heads, exact vs lane116:
workflow `f3a4219b34d46f63c2ffb85a6e5d427ce73e0a6fdca4e0764a30a135e245e98f`
(184 lines, `repo_deps` absent);
bridge `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
(3434 lines, `closed_mod4` field :3126, `H.closed_mod4` :3374);
kill `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3`;
smoke target `h2_eisenstein_inert_locks.lean`
`f863d33d2f1ebffcd76450c63489efcfc2b0c025588c64ead697975960d8b51e`.

## Staged split (deliverables)

Split of `drafts/lane116_assembly.patch`
(`154fbfec0eebf1b510f28feaf128258a4b99d1ffa0b3c68c3097d3f9a100d73d`)
at the second `diff --git` header; concatenation byte-identical
to lane116 (sha256 of `cat venue step4` = `154fbfec…`):

| Patch | Lines | sha256 | Stat |
|---|---|---|---|
| `drafts/lane117_assembly_venue.patch` | 57 | `6b2980b5bf9bdbf65eebe256632c63294eb874221c29f443c009375717c464f7` | workflow +33/−0 |
| `drafts/lane117_assembly_step4.patch` | 47 | `882968bb9bdd35a522b1a8b0d844b9ad3853d8670e92240c40250bd1463f245b` | bridge +12/−4 |

Each = corresponding lane115 patch + one `diff --git` header line
(diff vs lane115: exactly that line).

## Apply-check evidence (this lane)

| Test | EXIT |
|---|---|
| `git apply --check` venue alone, main tree @b314a9f and @35a99e1 | 0 / 0 |
| `git apply --check` step4 alone, main tree @b314a9f and @35a99e1 | 0 / 0 |
| `git apply --check` venue+step4 combined, main @both heads | 0 / 0 |
| `git apply --check` lane116 combined, main | 0 |
| Reverse `--check -R` each half, main (not applied) | 1 / 1 (expected) |
| Scratch (/tmp) venue apply | 0 |
| Scratch step4 apply after venue | 0 |
| Scratch reverse `--check -R` both (applied) | 0 |
| Scratch second venue apply (idempotence probe) | 1 (refused) |
| Scratch workflow YAML parse | 0 |

Scratch post-images exact vs lane116:
workflow `06287bb2fdf53d048ece999b6a1040372ea190453d83880bbd1f697b3130cf45`
(217 lines; YAML inputs end `…, oai, repo_deps`, steps include
`Build repo deps` after `Install OAI modules`, dep build
`timeout 1800 lean -j1 -s65536`);
bridge `4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c`
(3442 lines; `closed_mod4 :` field count 0, `H.closed_mod4` 0,
`closed_mod4_of_rawSol` ×2, `import h2_y_mod4_eq2_kill` ×1;
fields 8→7 per lane116). Intermediate scratch state (venue only)
left bridge at pre-image `0b7fda05…`, as staged sequence requires.
Main tree untouched: both targets still pre-image, no status
entries for them; only the two new lane117 patches untracked.

## Steps-6/7-green evidence: GAP (not foldable from drafts logs)

Searched `drafts/**/*.log` recursively: 0 logs contain bridge sha
`0b7fda05`; only 5 logs name `h2_spectral_bridge_full`, all
`check_20261219_*` (2026-12-19/20, head `1c3418e…`), predating
steps 6/7 application (2026-12-21). `0b7fda05` occurs only in
`.md` predictions/audits (swarm110 step7 prep out-sha prediction,
swarm112 banking: "banked_bridge_logs=0/70", lane115/116).
So steps-6/7 "green" remains brief-only / applied-unchecked in
repo evidence; do not quote it as artefact-backed. This does not
block venue or smoke. It does mean the step4 bridge slot (step 4
below) is the first banked check of the post-step6/7+step4 bridge:
if it fails, triage step6/7 surface vs step4 defeq
(`closed_mod4_of_rawSol`) — failure is not automatically step4's.

## Exact gated sequence (coordinator/main only; caps frozen)

Caps: inner 3600 / job 180 / dep 1800 (dep cap is in the venue
patch itself). Never atomic-apply both halves; each stage gates
the next. Any pre-image sha mismatch = STOP, regenerate, never
hand-merge. Dedupe `gh run list` for same kind+target before
each dispatch; dispatch always
`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`; accept only
slot.log RESULT+EXIT (wrong-ref runs are vacuous).

1. **Venue commit/push.** Verify workflow sha `f3a4219b…2e98f`
   (STOP else). `git apply drafts/lane117_assembly_venue.patch`
   → verify workflow sha `06287bb2…0cf45`, bridge still
   `0b7fda05…`. Commit ONLY `.github/workflows/heavy-slot.yml`,
   push, record head; confirm pushed ref (`git ls-remote`) =
   that head and `repo_deps` present on it. `repo_deps` defaults
   `""`, so existing dispatches are behaviour-identical.
2. **Smoke dispatch** (only once venue is on pushed ref):
   `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=false -f target=h2_eisenstein_inert_locks.lean -f repo_deps=h2_y_mod4_eq2_kill.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180`
   Harvest bounded; accept conjunctively: repo-deps.log shows
   kill source sha `7cd49811…7a3` and
   `REPO_DEP h2_y_mod4_eq2_kill.lean EXIT:0`, slot.log
   RESULT+EXIT:0, head = venue head. Dep red = venue/kill-build
   failure, STOP (do not land step4); dep green + target red =
   triage target, venue itself proven.
3. **Step4 commit/push** (only after smoke green). Verify bridge
   sha `0b7fda05…8e25a` (STOP else).
   `git apply drafts/lane117_assembly_step4.patch`
   → verify bridge sha `4e3ea054…b1c4c` (STOP else), fields=7.
   Commit ONLY `h2_spectral_bridge_full.lean`, push, record head.
4. **Bridge slot:**
   `gh workflow run heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean -f repo_deps=h2_y_mod4_eq2_kill.lean -f inner_timeout_seconds=3600 -f timeout_minutes=180`
   Acceptance (lane116, conjunctive): slot.log + oai.log +
   repo-deps.log banked; 7× `OAI <m> EXIT:0`, sha256 OK ×7,
   `REPO_DEP … EXIT:0` with kill sha `7cd49811…`, target
   EXIT:0, elapsed+RSS+head recorded; fields=7 against that log;
   axioms scratch (`closed_mod4_of_rawSol`/`not_mod12_four`/
   `no_rawSol` ⊆ {propext, Classical.choice, Quot.sound},
   sorryAx = FAIL); STATUS/plan/README/OBLIGATIONS 8→7 same
   turn as EXIT:0. Import failure = venue gap, edits stay
   applied-unchecked, not "discharged"; defeq failure at
   `closed_mod4_of_rawSol` = STOP, budget `show` + re-pinned
   patch, never reshape kill theorem.

Remaining after step4: 7 BridgeInputs fields are real math debt;
no further field is wire-only. Kill's trailing `#print axioms`
rides the import (strip only in LTS copy).

RESULT lane117_assembly verdict=staged_apply_ready_venue_unlanded_smoke_not_dispatched head_briefed=b314a9f head_now=35a99e1 pushed_ref=35a99e1 venue_on_pushed_ref=0 smoke_dispatched=0 venue_patch=drafts/lane117_assembly_venue.patch venue_patch_sha=6b2980b5 step4_patch=drafts/lane117_assembly_step4.patch step4_patch_sha=882968bb concat_eq_lane116=1 pre_workflow_sha=f3a4219b pre_bridge_sha=0b7fda05 post_workflow_sha=06287bb2 post_bridge_sha=4e3ea054 kill_sha=7cd49811 apply_check_venue_EXIT:0 apply_check_step4_EXIT:0 apply_check_combined_EXIT:0 scratch_apply_EXIT:0 steps67_green_log=absent_gap fields=8->7 applied_main=0 lean_checked=0 closes=0 H2_open
EXIT:0

## Friction footer

- Trouble: head moved mid-lane (b314a9f→35a99e1, moonshot commit
  by coordinator) — pre-images happened to be untouched, but a
  venue smoke gate keyed to "pushed ref" must recheck at dispatch
  time, not brief time; also steps-6/7-green is still unbanked
  after many lanes, so step4's bridge slot carries two steps'
  worth of first-check risk.
- Rule: split patches (one file/commit each) whenever a smoke
  must gate reliance; re-verify pre-image shas + pushed ref in
  the same turn as any dispatch, and treat "green" claims
  without a banked log naming the sha as applied-unchecked.
- Measure: next assembly artefact must be venue commit head +
  smoke slot.log/repo-deps.log; another apply-ready re-audit
  with venue unlanded = lane unstaffed, spend slot on the
  7 remaining fields' math debt.
