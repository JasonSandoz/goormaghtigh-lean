# swarm116 — Assembly step 4 prep: `closed_mod4` 8→7 (lane 10 audit)

Date: 2026-12-21. Light audit, read-only except this file: read
`drafts/swarm116_next_critical.md` lane 10, `drafts/swarm112_assembly_next.md`,
`drafts/swarm112_bridge_banking.md`, `drafts/assembly_step4_apply.py`,
`drafts/assembly_apply.py` step "4", `drafts/assembly_fields_6_7_4.patch.txt`;
grep/sed/sha256/ls + one applier **dry-run (no write)**. No edits elsewhere,
no git/Lean/GHA/CAS, no dispatch, no cap change. H2 OPEN (~84% unconditional /
~58% LTS judgement; wiring moves neither). Nothing solved/uploadable;
applied ≠ discharged; this lane pays zero math debt.

## Verdict

Applier and out-sha **verified exact** (below), but step 4 is **not yet
applyable**: both swarm112 blockers still stand on disk, and lane 10's
"apply, then bridge check covering 6+7+4" wording silently relaxes the
first. Do not apply until main either (a) folds the 8-field green, or
(b) records an explicit stacking waiver with combined 6+7+4 attribution —
and in both cases the kill-olean venue (blocker 2) must exist first,
else the check fails at import regardless.

## Verified state (this slot)

- `h2_spectral_bridge_full.lean` (3434 lines) sha256
  `0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a`,
  unchanged before/after dry-run. `structure BridgeInputs` :3103, 8 fields:
  `hg` :3107, `closed_small_assembly` :3113, `pronic_large_t` :3122,
  `closed_mod4` :3126, `closed_small_t` :3130, `curve_A` :3139,
  `curve_B` :3143, `curve_B_small` :3150. Steps 6/7 markers present
  (`prime_factor_of_rawSol` :3071, `exists_prime_two_mod_three` :3075,
  `not_mod12_four (s : RawSol)` :3206); sole use site
  `· exact H.closed_mod4 s hmod4` :3374; no `closed_mod4_of_rawSol`,
  no kill import yet.
- Dry-run reproduced the predicted out-sha exactly:

```
$ python3 drafts/assembly_step4_apply.py
RESULT assembly_step4_apply fields=8->7 apply=0 target=/home/hatch/workspace/goormaghtigh-lean/h2_spectral_bridge_full.lean in_sha256=0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a out_sha256=4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c lean_checked=0
EXIT:0
```

- Four hunks (`assembly_apply.py` `STEPS["4"]`, each anchor count-asserted
  =1 pre-state, else `STOP … anchor count N != 1; no write`):
  1. after `import h2_t20_t21_finite` + `import h2_t22_y4096_ext` (:16–17)
     append `import h2_y_mod4_eq2_kill` — sole new import;
  2. insert `CLOSED_BODY` before `/-- Log split for the t=22 dispatch:`
     (:3274): `theorem closed_mod4_of_rawSol (s : RawSol)
     (hmod4 : s.y % 4 = 2) : False :=
     GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible s.hy hmod4
     (by omega : 2 ≤ s.t) (repunit_sum_eq_of_rawSol s (2 * s.t) rfl)`
     — verbatim, never edit to fit;
  3. delete field + doc `closed_mod4 : ∀ s : RawSol, s.y % 4 = 2 → False`
     (:3124–3126) — fields 8→7, last wire-only field;
  4. use site :3374 → `· exact closed_mod4_of_rawSol s hmod4`.
- Conversion facts re-checked: kill theorem
  `h2_y_mod4_eq2_impossible` (`h2_y_mod4_eq2_kill.lean:1938`, namespace
  `GoormaghtighH2YMod4Eq2` :54) takes `2 ≤ y`, `y % 4 = 2`, `2 ≤ t`,
  `x^2+x+1 = repunit y (2*t)`; kill `repunit` (:59) is literally
  `∑ i ∈ Finset.range n, y ^ i`, identical to the RHS of bridge
  `repunit_sum_eq_of_rawSol` (:3238) — defeq is the one real elaboration
  risk. Kill source checked: banked
  `drafts/banked_20261221_assemblykill_50852376977.log` (`EXIT:0`,
  elapsed 29s; ~4.15 GB RSS per swarm112). Kill trailing
  `#print axioms` (:1964) rides the import: fine in repo bridge,
  strip only in the LTS copy, never edit the kill file in this lane.

## Blockers (both still live; lane 10 understates #1)

1. **8-field green gate.** No banked bridge slot.log exists: grep for
   `0b7fda05` hits only prep/audit/queue sheets (swarm110/112/113/116),
   none a log; swarm112 banking found 0/70 banked logs naming the bridge,
   and no swarm113–116 sheet records a bridge EXIT since. Steps 6+7 sit
   applied-unchecked. Swarm112's rule was hard: do not stack step 4
   before the 8-field EXIT:0 fold, or per-step attribution is destroyed
   (already partly lost: 6 and 7 can now only share one combined check
   explicitly covering both). Lane 10's "apply step 4, then main folds
   bridge check covering steps 6+7+4" is a **waiver of that rule, not a
   consequence of it** — main must record it as such if taken; default
   remains gate-first.
2. **Kill-olean venue.** `h2_y_mod4_eq2_kill.olean` absent on disk
   (t20/t22 oleans present: 11,403,896 B / 312,288 B).
   `.github/workflows/heavy-slot.yml` builds only the OAI closure with
   `-o` (:103), then runs plain `lean -j1 -s65536 <target>` (:152, no
   `-o`, no repo-dep build) with `$GITHUB_WORKSPACE` on `LEAN_PATH`
   (:150) — so a step-4 bridge fails at `import h2_y_mod4_eq2_kill` in
   GHA as-is, and locally the kill's ~4.15 GB RSS exceeds the ~1.85 GiB
   effective host. Route (main's call, per swarm112): workflow repo-deps
   step building `h2_y_mod4_eq2_kill.lean` with `-o` into workspace root
   in the same job before the target (29s/4.15 GB fits a GHA slot), or
   equivalent wrapper kind. Committing oleans not proposed. Note the
   8-field bridge already imports t20/t22, so the owed 8-field check
   also answers their committed-status for free.

## Exact command sequence (main only, after blockers clear)

```bash
cd ~/workspace/goormaghtigh-lean
# Gate check first (blocker 1), unless waiver recorded; dedupe via
# gh run list for an existing bridge-target run before dispatching:
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a, STOP otherwise
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f oai=true \
  -f target=h2_spectral_bridge_full.lean \
  -f inner_timeout_seconds=3600 -f timeout_minutes=180
# After that green folds (fields=8, steps 6+7 both recorded against it)
# AND kill-olean venue exists (blocker 2):
sha256sum h2_spectral_bridge_full.lean   # expect 0b7fda05…98e25a
python3 drafts/assembly_step4_apply.py   # expect fields=8->7 apply=0 out_sha256=4e3ea054…17b1c4c EXIT:0
python3 drafts/assembly_step4_apply.py --apply
sha256sum h2_spectral_bridge_full.lean   # expect 4e3ea054…17b1c4c, STOP otherwise
# commit/push within Jason's standing H2 approval scope, record head, then
# same gh workflow run shape as above (kind=lean oai=true
# target=h2_spectral_bridge_full.lean inner 3600 / minutes 180, R1.H2 ref),
# in a job whose repo-deps step first builds the kill olean.
```

Caps frozen (inner 3600 / 180 min as sheeted); any change is main/Jason,
not this lane. Dispatch checks the pushed ref, not the working tree —
applied sha must be committed/pushed and head recorded before dispatch
(slot.log prints head/target/EXIT/elapsed/RSS, not target sha256).

## Evidence owed (conjunctive)

- Apply: applier RESULT `fields=8->7 apply=1 … out_sha256=4e3ea054…17b1c4c
  lean_checked=0` + post-apply `sha256sum` = predicted out-sha, recorded
  in an applied sheet the same turn (the step-7 omission must not repeat).
- Check: banked slot.log + oai.log, 7× `OAI <m> EXIT:0`, sha256 `OK` ×7,
  target `EXIT:0`, elapsed + peak RSS + head sha, fields=7 recorded
  against that log (plus, under waiver, explicit 6+7+4 combined
  attribution; never silent per-step claims).
- Axioms scratch (byte copy + `#print axioms`, scratch only) for
  `closed_mod4_of_rawSol` / `not_mod12_four` / `no_rawSol`
  ⊆ {propext, Classical.choice, Quot.sound}; sorryAx = FAIL.
- Docs (STATUS/plan/README/OBLIGATIONS) 8→7 same turn as EXIT:0, by main.
- Ceiling quoted whole: remaining 7 fields are real math debt (`hg`,
  `closed_small_assembly`, `pronic_large_t`, `closed_small_t`, `curve_A`,
  `curve_B`, `curve_B_small` — all asserted to survive verbatim by the
  applier), not wiring; closes=0, δ/GRH unmoved, no % bump.

## STOP criteria

- Pre-apply: in-sha ≠ `0b7fda05…98e25a`, dry-run out-sha ≠
  `4e3ea054…17b1c4c`, or either blocker uncleared without recorded
  waiver (blocker 1) / venue (blocker 2) → STOP, no apply.
- Applier-internal (all no-write, verified in source): step-4 marker
  already present; step-6 or step-7 marker missing; pre-fields ≠ 8;
  any hunk anchor count ≠ 1; post-fields ≠ 7; postcondition present-once
  failures (kill import, `closed_mod4_of_rawSol`, kill theorem name,
  rewired use site); `H.closed_mod4` or field decl still present;
  step-6/7 surface altered; any remaining-7 field count ≠ 1.
  `--apply` is atomic tmp+replace; a STOP leaves the bridge untouched.
- Post-apply: sha ≠ predicted out-sha → STOP, do not dispatch, do not
  hand-edit to fit. Import failure at check = venue gap (blocker 2),
  edits stay applied-unchecked — not proof failure, not "discharged".
  Defeq rejection of the repunit argument → STOP; the patch sheet's
  `show`/`unfold` fallbacks change the body and hence the out-sha, so
  they need a re-pinned applier + recorded form, never an in-place tweak,
  and never a reshaped kill theorem. sorryAx in axioms scratch = FAIL.
- No cap raise, no local Lean (RSS), no LTS copy edit, no R3 move in
  this lane; those are Jason/main decisions outside it.

## Friction footer

- Trouble: lane 10 (swarm116) compressed swarm112's two hard blockers
  into "apply, then check covering 6+7+4" — read alone it authorises
  stacking a third unchecked deletion into a venue that cannot even
  import the new dependency. The applier itself is drift-free
  (dry-run out-sha reproduced to the digit); all friction is sequencing
  visibility between sheets, again.
- Rule: a critical-path lane summary must carry forward hard gates and
  venue blockers verbatim from its source sheet, or explicitly mark
  their waiver as a main decision; "then check" never silently replaces
  "check first".
- Measure: next assembly artefact is the banked 8-field bridge slot.log
  (or a recorded waiver + repo-deps venue), then the step-4 apply at
  out-sha `4e3ea054…17b1c4c`; another prep/audit sheet without one of
  those = lane unstaffed, spend the slot on curve/δ/Coleman debts.

RESULT swarm116_assembly_step4_prep fields=8->7 dry_run=pass in_sha256=0b7fda05a189d034e46a97b5796362d642cad14f1a857da35204735a5a98e25a out_sha256=4e3ea054cc2184c1198c2273a4225083ab0f802e42aee7f5cc9b4e61617b1c4c hunks=4 blockers_live=2 gate8_green=absent kill_olean=absent applied=0 lean_checked=0 closes=0
EXIT:0
