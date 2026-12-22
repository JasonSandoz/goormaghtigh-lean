# swarm112 — Assembly next step after step 7 (EXECUTE light)

Date: 2026-12-21. Scope ONLY this file. No git/Lean/GHA run by
author; grep/sed/sha256 + one applier dry-run (no write) only.
H2 OPEN (~84% unconditional / ~58% LTS judgement; wiring moves
neither). Nothing solved/uploadable. Wiring pays zero math debt.

## Current state: BridgeInputs = 8 fields (step 7 APPLIED, unchecked)

- `h2_spectral_bridge_full.lean` sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`
  — exactly the out-sha predicted in
  `drafts/swarm110_assembly_step7_prep.md`, so step 7
  (`exists_prime_two_mod_three`, 9→8) was applied via the
  count-asserted applier with no drift. On disk verified:
  `theorem exists_prime_two_mod_three` :3075,
  `theorem not_mod12_four (s : RawSol)` :3206 (H binder dropped),
  use sites :3210 / :3381 rewired, field gone.
- `structure BridgeInputs` :3103, **8 fields**:
  `hg` :3107, `closed_small_assembly` :3113,
  `pronic_large_t` :3122, `closed_mod4` :3126,
  `closed_small_t` :3130, `curve_A` :3139, `curve_B` :3143,
  `curve_B_small` :3150.
- **Applied ≠ discharged**: no folded slot.log in drafts/ names
  sha `0b7fda05…` or a bridge target EXIT:0 post-step-6/7
  (grep this slot: only the step-7 prep sheet mentions the sha).
  Steps 6+7 therefore sit applied-unchecked until main folds a
  bridge check log (7× `OAI <m> EXIT:0`, sha256 `OK` ×7, target
  `EXIT:0`, elapsed/RSS/head sha) against this sha — or records
  one EXIT:0 explicitly covering both deletions (audit default
  was separate checks; do not silently merge attribution).

## Next wire step (exact): step 4, `closed_mod4`, 8→7

Last of the 6→7→4 wire-only sequence; after it no field is
wiring. Applier `drafts/assembly_step4_apply.py` (hunks in
`drafts/assembly_apply.py` step "4", spec
`drafts/assembly_fields_6_7_4.patch.txt`). Dry-run this slot PASS,
no write (bridge sha re-verified unchanged after):

```
$ python3 drafts/assembly_step4_apply.py
RESULT assembly_step4_apply fields=8->7 apply=0 target=.../h2_spectral_bridge_full.lean in_sha256=0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a out_sha256=4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c lean_checked=0
EXIT:0
```

Apply must reproduce out_sha256 `4e3ea054…17b1c4c` or STOP.
Four hunks, each anchor count-asserted =1 pre-state:

| # | Anchor (pre, current lines) | Change |
|---|---|---|
| 1 | `import h2_t20_t21_finite` + `import h2_t22_y4096_ext` (:16–17) | append `import h2_y_mod4_eq2_kill` after them (only new import) |
| 2 | `/-- Log split for the t=22 dispatch:` (:3274) | insert `CLOSED_BODY` before it: `theorem closed_mod4_of_rawSol (s : RawSol) (hmod4 : s.y % 4 = 2) : False := GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible s.hy hmod4 (by omega : 2 ≤ s.t) (repunit_sum_eq_of_rawSol s (2 * s.t) rfl)` — verbatim, never edit to fit |
| 3 | field + doc `closed_mod4 : ∀ s : RawSol, s.y % 4 = 2 → False` (:3124–3126) | delete (fields 8→7) |
| 4 | `  · exact H.closed_mod4 s hmod4` (:3374) | → `  · exact closed_mod4_of_rawSol s hmod4` |

Postconditions asserted by applier (else abort, no write):
present-once = kill import, `closed_mod4_of_rawSol`, kill theorem
name, rewired use site; absent = `H.closed_mod4`, field decl;
steps 6/7 surface and all 7 remaining fields survive verbatim;
preconditions = step-6/7 markers present, step-4 marker absent,
fields 8 pre / 7 post. Conversion facts: kill theorem
`h2_y_mod4_eq2_impossible` (`h2_y_mod4_eq2_kill.lean:1938`,
namespace `GoormaghtighH2YMod4Eq2`) takes `2 ≤ y`, `y % 4 = 2`,
`2 ≤ t`, `x^2+x+1 = repunit y (2*t)`; bridge conversion
`repunit_sum_eq_of_rawSol` :3238 supplies the repunit equation,
kill `repunit` unfolds to the identical Finset sum (defeq —
the one real elaboration risk; failure = STOP, budget a `show`,
do not reshape the kill theorem). Kill file's trailing
`#print axioms` (:1964) rides the import: fine in repo bridge,
strip only in the LTS copy.

## Blockers (in order)

1. **Step-7 green gate (hard).** Do not apply step 4 until the
   8-field bridge at `0b7fda05…` has a folded EXIT:0 log (above).
   Stacking a third unchecked deletion destroys per-step
   attribution — same rule that gated 7 on 6.
2. **Kill-olean venue (the open question, now answered from the
   workflow).** `.github/workflows/heavy-slot.yml` lean step puts
   `$GITHUB_WORKSPACE` on LEAN_PATH but builds only the OAI
   7-module closure; it never builds repo-import oleans, and the
   target run is plain `lean -j1 -s65536 <target>` (no `-o`).
   On disk here: `h2_t20_t21_finite.olean` and
   `h2_t22_y4096_ext.olean` present, `h2_y_mod4_eq2_kill.olean`
   **absent** (tracked-or-not unverifiable this slot, no git).
   So step 4 as-is fails at import in any venue lacking the kill
   olean. Routes, main's call: (a) workflow repo-deps step —
   build `h2_y_mod4_eq2_kill.lean` (and t20/t22 if untracked)
   with `-o` into workspace root before the target, same slot;
   kill checked GHA 50852376977 EXIT:0, RSS ~4.15 GB, so it fits
   a GHA slot, not the local ~1.85 GiB effective host;
   (b) local check under mem gate B+D after building kill olean
   locally — priced out by that RSS unless gate says otherwise.
   Committing oleans is not proposed. Note the current 8-field
   bridge already imports t20/t22, so blocker 2's t20/t22 half
   is already live for the step-7 check in blocker 1 — its
   slot.log answers tracked-vs-not for free.
3. **Nothing else wireable after 7.** Remaining fields are real
   debts, none discharged by this lane: `hg` (proved elsewhere,
   packaging/import-shape owed), `closed_small_assembly`
   (discharge file absent), `pronic_large_t` (m=1 bridge owed;
   never BHV), `closed_small_t` (t∈{3,4,5} conditional
   Chabauty/Coleman), `curve_A` / `curve_B` / `curve_B_small`
   (per-curve Selmer/cond2/Coleman + orbit-span gap-1 +
   saturation fusion). Do not restate t≤21 slices into fields.

## Exact apply + dispatch (main only, after blockers 1–2 clear)

```bash
cd ~/workspace/goormaghtigh-lean
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a
python3 drafts/assembly_step4_apply.py   # expect fields=8->7 apply=0 out_sha256=4e3ea054… EXIT:0
python3 drafts/assembly_step4_apply.py --apply
sha256sum h2_spectral_bridge_full.lean   # expect 4e3ea054…17b1c4c
# commit/push within Jason's standing H2 approval scope, then:
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
```

Acceptance (conjunctive): folded slot.log+oai.log, 7×
`OAI <m> EXIT:0`, sha256 `OK` ×7, target `EXIT:0`, elapsed +
peak RSS + head sha, fields=7 recorded against that log;
axioms scratch (byte copy + `#print axioms`, scratch only) for
`closed_mod4_of_rawSol` / `not_mod12_four` / `no_rawSol` ⊆
{propext, Classical.choice, Quot.sound}, sorryAx = FAIL; docs
(STATUS/plan/README/OBLIGATIONS) 8→7 same turn as EXIT:0, by
main. Import failure = venue gap (blocker 2), edits stay
applied-unchecked, not proof failure, not "discharged".

## Friction footer

- Trouble: step 7 was applied exactly to spec (sha matches prep
  prediction) but no applied-sheet or slot.log fold for it exists
  in drafts/ — the lane's state had to be reconstructed from the
  bridge sha + grep. Sequencing visibility, again, is the only
  friction; appliers themselves are drift-free.
- Rule: whoever applies an assembly step writes the applied
  sheet (in/out sha, RESULT line) in the same turn, and main
  folds the slot.log against that sha before the next step is
  briefed; a prep sheet's predicted out-sha matching disk is
  evidence of application, never of discharge.
- Measure: next assembly artefact is the step-6/7 bridge
  slot.log fold (blocker 1) or the step-4 apply at out-sha
  `4e3ea054…`; another audit/prep sheet without one of those =
  lane unstaffed, spend the slot on curve/δ/Coleman debts.
