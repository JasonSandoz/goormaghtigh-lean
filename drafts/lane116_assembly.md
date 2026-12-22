# lane116-8 — Assembly step4 integration: single apply-ready patch

2026-12-22. Head `7a4d9f3`, lane115 uncommitted. No git writes, no
local Lean; `git apply --check` on main tree (read-only) + scratch
copies in /tmp only. Wrote only `drafts/lane116_assembly*`.
H2 OPEN; this is wiring prep, closes=0, nothing uploadable, no % move.

## Verdict: APPLY-READY, no conflicts to resolve

`drafts/lane116_assembly.patch` (sha256
`154fbfec0eebf1b510f28feaf128258a4b99d1ffa0b3c68c3097d3f9a100d73d`,
104 lines) = lane115 venue patch + lane115 step4 patch verbatim,
with `diff --git` headers added. 2 files, +45/−4:
`.github/workflows/heavy-slot.yml` +33/−0,
`h2_spectral_bridge_full.lean` +12/−4. The two halves touch
disjoint files, so order between them is a *dispatch* constraint
(venue first, §Checklist), not a patch conflict.

Pre-images on main tree match lane115 exactly (re-verified):
bridge `0b7fda05…98e25a` (3434 lines, 8 BridgeInputs fields),
workflow `f3a4219b…2e98f` (184 lines, `repo_deps` absent),
kill source `7cd49811…97a3`.

## Apply-check evidence (this slot)

| Test | RESULT | EXIT |
|---|---|---|
| `git apply --check` venue alone (main) | clean | 0 |
| `git apply --check` step4 alone (main) | clean | 0 |
| `git apply --check` both / combined lane116 (main) | clean | 0 |
| `--check --include=<each file>` on combined | clean, other half skipped | 0 |
| Reverse `--check -R` on main (not yet applied) | fails as expected | 1 |
| Scratch apply venue→step4 | post shas exact (below) | 0 |
| Scratch apply step4→venue | identical post shas | 0 |
| Scratch staged `--include` venue, then step4 | intermediate + final shas exact | 0 |
| Scratch atomic combined apply | final shas exact | 0 |
| Second apply in scratch (idempotence probe) | refused both halves | 1 |
| Reverse `--check -R` in scratch (applied) | clean | 0 |
| Mutated-context probe (1 import line edited) | refused, no fuzz | 1 |
| `drafts/assembly_step4_apply.py` dry-run | fields=8->7, out-sha = patch post-sha | 0 |

Post-images (all scratch modes identical):
workflow `06287bb2…cf45` (217 lines), bridge `4e3ea054…17b1c4c`
(3442 lines). YAML parses: inputs end `…, oai, repo_deps`; steps
`…, Install OAI modules, Build repo deps, Install PARI/GP, …`.
Post-step4 `BridgeInputs` fields = 7 (`hg`,
`closed_small_assembly`, `pronic_large_t`, `closed_small_t`,
`curve_A`, `curve_B`, `curve_B_small`); `closed_mod4` field and
`H.closed_mod4` gone, `closed_mod4_of_rawSol` ×2 (def + use site),
18 real imports (19th grep hit is a comment) incl. new
`h2_y_mod4_eq2_kill`. Main tree untouched: both target files
still at pre-image shas, no status entries for them.

## Integration checklist / order vs other lanes

No other lane115 artefact touches the workflow or the bridge
(grep: only assembly files name them; poitou/t16/t17 merely
dispatch heavy-slot). `repo_deps` defaults to `""`, so every
existing dispatch (t16 shards, poitou/t18 redispatches, t17)
is behaviour-identical whether venue lands before or after them.
Sole conflict risk: any lane editing `heavy-slot.yml` or
`h2_spectral_bridge_full.lean` before integration moves a
pre-image → STOP, regenerate, never hand-merge (lane115 rule).

Main only, in order (caps frozen: inner 3600 / job 180, dep 1800):

1. [ ] Fold the steps-6/7-green slot.log against bridge sha
   `0b7fda05…` (still brief-only; lane115 evidence gap stands).
2. [ ] Venue half only, own commit:
   `git apply --include='.github/workflows/heavy-slot.yml' drafts/lane116_assembly.patch`
   → verify sha `06287bb2…cf45`, commit/push, record head.
   (Do NOT atomic-apply both halves: smoke must precede step4
   reliance, and venue stays one-commit revertible.)
3. [ ] Smoke dispatch (build+import kill olean) per lane115 §2:
   `heavy-slot.yml --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2
   kind=lean oai=false target=h2_eisenstein_inert_locks.lean
   repo_deps=h2_y_mod4_eq2_kill.lean`. Accept:
   `REPO_DEP … EXIT:0` + kill source sha `7cd49811…` in
   repo-deps.log, slot.log RESULT+EXIT:0 (triage venue vs file
   if dep green / target red).
4. [ ] Step4 half: verify bridge sha `0b7fda05…` (STOP else),
   then either applier (`assembly_step4_apply.py --apply`,
   count-asserted, preferred) or
   `git apply --include='h2_spectral_bridge_full.lean' drafts/lane116_assembly.patch`
   → verify sha `4e3ea054…17b1c4c` (STOP else), commit/push
   within standing scope, record head, dedupe `gh run list`.
5. [ ] Step4 slot: `kind=lean oai=true
   target=h2_spectral_bridge_full.lean
   repo_deps=h2_y_mod4_eq2_kill.lean`, same ref/caps.
6. [ ] Acceptance (conjunctive, lane115): slot.log + oai.log +
   repo-deps.log banked; 7× `OAI <m> EXIT:0`, sha256 OK ×7,
   `REPO_DEP … EXIT:0`, target EXIT:0, elapsed+RSS+head;
   fields=7 recorded against that log; axioms scratch
   (`closed_mod4_of_rawSol`/`not_mod12_four`/`no_rawSol`
   ⊆ {propext, Classical.choice, Quot.sound}, sorryAx = FAIL);
   STATUS/plan/README/OBLIGATIONS 8→7 same turn as EXIT:0.

## Blockers remaining (none is patch-level)

- Steps-6/7-green log unfolded (checklist 1) — quotability only.
- Venue unlanded + smoke unrun (2–3): kill olean still absent,
  step4 bridge cannot import in GHA until then; local check
  impossible (~4.15 GB kill RSS vs ~1.85 GiB effective host).
- Defeq risk at `closed_mod4_of_rawSol` (kill `repunit` vs
  Finset-sum form): only elaboration risk; failure = STOP,
  budget a `show` + re-pinned applier, never reshape kill theorem.
- Import failure after landing = venue gap, edits stay
  applied-unchecked — not proof failure, not "discharged".
- Remaining 7 fields are real math debt; no field beyond
  step4 is wire-only. Kill's trailing `#print axioms` rides
  the import (fine in repo, strip only in LTS copy).

RESULT lane116_assembly verdict=apply_ready patch=drafts/lane116_assembly.patch patch_sha=154fbfec files=2 ins=45 del=4 apply_check=clean apply_EXIT:0 staged_include=ok atomic=ok both_orders_identical=1 post_workflow_sha=06287bb2 post_bridge_sha=4e3ea054 fields=8->7 conflicts=0 other_lane_overlap=0 applied=0 lean_checked=0 closes=0 H2_open
EXIT:0

## Friction footer

- Trouble: none in the patches — lane115's shas, post-images
  and applier out-sha all reproduced exactly; the only
  friction is process: assembly has been re-audited for many
  lanes while the two main actions (fold 6/7 log, land venue)
  remain undone, and each re-audit risks the venue pre-image
  going stale again (as swarm125's did within a day).
- Rule: combined patches ship with `--include` staging
  instructions whenever halves have a dispatch-order
  constraint, so "single patch" never collapses a
  smoke-before-reliance sequence into an atomic landing.
- Measure: next assembly artefact must be checklist items
  1–3 evidence (folded log, venue commit head, smoke
  slot.log); a third consecutive apply-ready audit with
  pre-images unmoved = lane unstaffed, spend slot on the
  7 remaining fields' math debt.
