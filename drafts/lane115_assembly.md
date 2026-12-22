# lane115-10 — Assembly step4: exact blocker + apply-ready patches

2026-12-22. Head `7a4d9f3`. No git/Lean local by author; grep/sha/
dry-runs + scratch-copy patch tests in /tmp only. H2 OPEN; wiring
8→7 moves no %, closes=0, nothing uploadable.

## Diagnosis: one blocker left, and it is venue, not proof

- Bridge `h2_spectral_bridge_full.lean` sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
  (3434 lines, unchanged since swarm112), `structure BridgeInputs`
  :3103, 8 fields: `hg`, `closed_small_assembly`, `pronic_large_t`,
  `closed_mod4` :3126, `closed_small_t`, `curve_A`, `curve_B`,
  `curve_B_small`. Steps 6/7 in-file (`prime_factor_of_rawSol`
  :3071, `exists_prime_two_mod_three` :3075); brief states 6/7
  green — **evidence gap**: no banked log in drafts/ names sha
  `0b7fda05…` (grep count 0 this slot), so main must fold that
  slot.log (RESULT+EXIT:0, head, RSS) before/with step4 dispatch
  or 6/7-green remains unquotable from the repo.
- Step4 supplier is proved and checked:
  `GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible`
  (`h2_y_mod4_eq2_kill.lean:1938`, namespace :54), signature
  `(hy : 2 ≤ y) (hmod4 : y % 4 = 2) (ht : 2 ≤ t)
  (hsol : x^2+x+1 = repunit y (2*t)) : False`, banked GHA
  50852376977 EXIT:0, 29s, RSS 4,151,500 KB. Kill `repunit` :59
  is literally `∑ i ∈ Finset.range n, y ^ i`, identical to RHS of
  bridge `repunit_sum_eq_of_rawSol` :3238 — defeq conversion,
  the only elaboration risk, failure = STOP (budget a `show` +
  re-pinned applier, never reshape kill theorem).
- **Blocker (exact):** `.github/workflows/heavy-slot.yml`
  (184 lines, sha256
  `f3a4219b34d46f63c2ffb85a6e5d427ce73e0a6fdca4e0764a30a135e245e98f`,
  `repo_deps` count 0) builds only the OAI closure with `-o`
  (:103); Run slot is plain `lean -j1 -s65536 <target>` (:153, no
  `-o`, no repo-dep build) with `$GITHUB_WORKSPACE` first on
  LEAN_PATH (:151). `h2_y_mod4_eq2_kill.olean` is absent on disk
  (t20/t22 oleans present), so a step4 bridge fails at
  `import h2_y_mod4_eq2_kill` in GHA as-is; locally the kill's
  ~4.15 GB RSS exceeds the ~1.85 GiB effective host. Nothing
  else blocks: applier dry-run this slot PASS, out-sha exact.

## Static import verification (pin: Lean v4.34.1, Mathlib
## d13f23b723b8…, OAI d8a83e95f278…, per workflow :5/:71/:84)

Post-step4 bridge has 18 real imports (a 19th grep hit at :58 is
inside a comment). All resolve at the pin by construction/evidence:

- OAI ×3 (`Cyclic.Global`, `Cyclic.Local`, `Jets.Cast`): all in
  the workflow's pinned sha256 list (:90/:91/:94) and 7-module
  build loop (:100); already imported by the 8-field bridge.
- Mathlib ×12 (bridge) + ×22 (kill, all Mathlib, no repo/OAI
  imports — verified by grep): kill's 22 resolved in banked
  EXIT:0 run at this pin; bridge's 12 already in the 6/7-green
  file. No new Mathlib module is introduced by step4.
- Repo ×3: `h2_t20_t21_finite`, `h2_t22_y4096_ext` (sources +
  oleans on disk, already imported), and the sole new import
  `h2_y_mod4_eq2_kill` (source at repo root, sha256
  `7cd498116e8ee102042ea39a68797b80abf8a666cebfb1611228b153718e97a3`,
  olean absent — exactly what the venue patch builds in-job).
  Kill's trailing `#print axioms` rides the import: fine in repo
  bridge, strip only in LTS copy.

## Apply-ready patches (both scratch-verified this slot)

1. `drafts/lane115_assembly_venue.patch` — regenerated against
   current workflow `f3a4219b…` (swarm125's diff is stale:
   pre-image `86bad47d…`, sympy line landed since). +33/−0:
   opt-in `repo_deps` input (default `""` = current behaviour)
   + "Build repo deps" step after Install OAI, before PARI/GP:
   path-refusal guards (absolute/`..`/bad-charset/non-`.lean`
   → exit 2), `lean -j1 -s65536 -o <src>.olean <src>` in listed
   order, `REPO_DEP <src> EXIT:0` + source/olean sha256 to
   `slot-out/repo-deps.log`, fail-closed `set -ef`, input via
   `env:` (no script interpolation). Scratch test: `patch -p1`
   clean, YAML parses (inputs end `…, oai, repo_deps`; steps
   `…, Install OAI modules, Build repo deps, Install PARI/GP, …`),
   patched sha256
   `06287bb2fdf53d048ece999b6a1040372ea190453d83880bbd1f697b3130cf45`
   (217 lines). Apply only if pre-image sha = `f3a4219b…2e98f`,
   else STOP/regenerate. Own commit (one-commit revert).
2. `drafts/lane115_assembly_step4.patch` — the 4 applier hunks
   as a unified diff (kill import after t20/t22; delete
   `closed_mod4` field+doc; insert `closed_mod4_of_rawSol`
   before t=22 log-split comment; use site :3374 →
   `exact closed_mod4_of_rawSol s hmod4`). Prefer the applier
   (count-asserted, atomic); patch is the reviewable equivalent.
   Scratch test: applies clean to a copy, result sha256 =
   applier out-sha
   `4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c`.

```
$ python3 drafts/assembly_step4_apply.py
RESULT assembly_step4_apply fields=8->7 apply=0 target=.../h2_spectral_bridge_full.lean in_sha256=0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a out_sha256=4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c lean_checked=0
EXIT:0
```

## Exact sequence (main only)

```bash
cd ~/workspace/goormaghtigh-lean
# 0. Fold the 6/7-green slot.log against sha 0b7fda05… (gap above).
# 1. Venue: apply lane115_assembly_venue.patch, verify patched sha
#    06287bb2…cf45, commit/push own commit, record head.
# 2. Smoke (build+import) before step4 relies on it:
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=false \
  -f target=h2_eisenstein_inert_locks.lean \
  -f repo_deps=h2_y_mod4_eq2_kill.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
#    accept: repo-deps.log REPO_DEP … EXIT:0 + source sha 7cd49811…,
#    slot.log RESULT+EXIT:0 (that target's greenness unestablished —
#    triage venue vs file if dep green but target red).
# 3. Step4:
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP else
python3 drafts/assembly_step4_apply.py   # expect fields=8->7 out 4e3ea054… EXIT:0
python3 drafts/assembly_step4_apply.py --apply
sha256sum h2_spectral_bridge_full.lean   # expect 4e3ea054…17b1c4c, STOP else
# commit/push within standing scope, record head, dedupe gh run list, then:
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true -f target=h2_spectral_bridge_full.lean \
  -f repo_deps=h2_y_mod4_eq2_kill.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance (conjunctive): slot.log+oai.log+repo-deps.log banked,
7× `OAI <m> EXIT:0`, sha256 `OK` ×7, `REPO_DEP … EXIT:0`,
target `EXIT:0`, elapsed+RSS+head, fields=7 recorded against
that log; axioms scratch (byte copy + `#print axioms`, scratch
only) for `closed_mod4_of_rawSol`/`not_mod12_four`/`no_rawSol`
⊆ {propext, Classical.choice, Quot.sound}, sorryAx = FAIL;
docs STATUS/plan/README/OBLIGATIONS 8→7 same turn as EXIT:0.
Caps frozen (inner 3600/180; dep timeout 1800 inside job cap).
Import failure = venue gap, edits stay applied-unchecked, not
proof failure, not "discharged". Remaining 7 fields are real
math debt (`hg`, `closed_small_assembly`, `pronic_large_t`,
`closed_small_t`, `curve_A`, `curve_B`, `curve_B_small`);
no field beyond step4 is wire-only.

RESULT lane115_assembly fields=8->7 blocker=kill_olean_venue_only gate67=green_per_brief_log_unfolded venue_patch=lane115_assembly_venue.patch venue_patched_sha=06287bb2 step4_patch=lane115_assembly_step4.patch step4_out_sha=4e3ea054 dry_run=pass scratch_patch_apply=ok yaml=ok imports_static=18of18_pin_resolvable kill_imports=22_all_mathlib applied=0 lean_checked=0 closes=0 H2_open
EXIT:0

## Friction footer

- Trouble: swarm125's venue diff went stale within a day
  (sympy workflow commit changed pre-image sha) and 6/7-green
  has no folded log, so "green" is brief-only; assembly has now
  been re-audited swarm110–125+lane115 with the bridge sha
  never moving — bottleneck is two main actions (fold log,
  land venue), not prep.
- Rule: venue/workflow patches carry pre+post sha and are
  regenerated, never hand-merged, when pre-image moves; a
  "green" claim without a banked slot.log naming target sha is
  recorded as brief-only until folded.
- Measure: next assembly artefact is the folded 6/7 log +
  venue commit + smoke slot.log, then step4 apply at
  `4e3ea054…`; another audit sheet without one = lane
  unstaffed, spend slot on curve/δ/Coleman debts.
