# Run assembly — dated STOP / main run trigger

Swarm6 10/10, 2026-12-21. Author: no Lean/git/heavy CAS.
Scope ONLY this file.

This is **not** a new assembly design. `exec_assembly_card.md`
(sha256 `04a6522d…eb6eb`) already states: next assembly artefact
must be a gate log or dated STOP, no fifth sheet. This file is
that dated STOP record plus the exact main-only run trigger, so
the lane is not staffed again until a gate artefact exists.

## State, quoted whole

Leaf R1.H2.R1.H1 (Branch A, y≡0 mod 6) first; H2 OPEN,
~81% unconditional / ~55% LTS-submittable (judgement, unchanged);
R3 held; nothing solved, nothing uploadable to Left to Solve.
Wiring BridgeInputs 10→7 pays zero math debt. Credits: Gemini
Neon High; spectral OpenAI `openai/math d8a83e95f278` +
Tariolle arXiv:2612.26449, in any derived submission.

## Pre-state re-verified at writing (grep/sed only)

- `h2_spectral_bridge_full.lean` sha256 `72dc569a…150c39c`;
  `structure BridgeInputs` :3037, 10 fields; targets
  `closed_mod4` :3060-ish, `prime_factor`,
  `exists_prime_two_mod_three` still present as fields.
- Imports :1–2,:10 are `OAI.*`; repo imports
  `h2_t20_t21_finite`, `h2_t22_y4096_ext`.
- `.github/workflows/heavy-slot.yml`: no `oai` input (grep
  empty) → bridge target cannot check on GHA yet; an OAI
  import failure there is a venue gap, never a proof failure.
- `h2_bridge_glue.lean` and `h2_y_mod4_eq2_kill.lean` exist.
  Kill-file GHA slot ≠ bridge check; no repo olean returns
  from GHA.

## Run trigger — main only, in this order, no re-planning

Run only when one venue is actually available; otherwise STOP
here and staff other lanes:

(a) Local: serialized, main-only, B+D gate read at launch
    minute (MemAvailable ≥1024 MiB and SwapFree ≥512 MiB,
    logged; below either = do not launch, record, wait); or
(b) GHA: OAI-closure workflow patch landed AND smoke
    artefact `slot.log`/`oai.log` shows 7× OAI EXIT:0 +
    target EXIT:0 (job-log-only output is not evidence).

Then execute `exec_assembly_card.md` verbatim: F6
`prime_factor` → F7 `exists_prime_two_mod_three` → F4
`closed_mod4` (F4 only after kill GHA EXIT:0 folded), named
Mathlib imports only (never wholesale), copied glue bodies
verbatim and never edited to fit, one serialized check per
step (F6+F7 may share one EXIT:0 log if recorded as such),
axioms scratch for `not_mod12_four`/`no_rawSol`
⊆ {propext, Classical.choice, Quot.sound}, sorryAx = FAIL.
Docs fold same turn as final EXIT:0: STATUS/plan/README/
OBLIGATIONS/status sheet 10→7 fields (hg,
closed_small_assembly, pronic_large_t, closed_small_t,
curve_A≤19, curve_B, curve_B_small), log path + file sha256
+ peak RSS cited, labels whole. Commit/push only within
Jason's approval scope.

## Acceptance / routing

- Step accepted iff field+doc grep-gone, use site rewired,
  EXIT:0 log + sha256 on disk. Edits without EXIT:0 are
  applied-unchecked, never "discharged".
- Import gap → add the one named module, recheck.
  Copied-body failure → STOP. Venue failure → OAI patch
  lane; edits stay applied-unchecked.
- Remaining 7 fields still owe hg packaging, closed_small,
  pronic_large_t, Coleman true-annihilator, δ_class≤slack.
  No curve/leaf/reduction is closed by this run; solved-leaf
  bar unchanged (checked EXIT:0 + standard axioms + LTS
  lint + zero labelled debt/GRH/CAS conditions).

## Friction footer

- Trouble: assembly prep sheets stacked (next/gate/impl/
  exec, now run) while the bridge is venue-blocked — local
  balloon gate rarely passes, GHA lacks OAI closure;
  prep:gate ratio in this lane is a failure, and this sheet
  itself violates the exec card's "no fifth sheet" rule
  except as the dated STOP it demanded.
- Rule: assembly lane is returned unstaffed until a gate
  artefact lands (kill slot.log fold, OAI smoke artefact,
  or bridge EXIT:0 log). Any future assembly brief must
  name check venue + import closure per file up front, and
  cite this STOP; a further prep sheet without a gate log
  is returned unstaffed. Measure: kind of next assembly
  artefact; sheet = rule failed again.
- Effect: swarm capacity goes to lanes with runnable gates
  (δ, cond2, Coleman smoke, t9 search) instead of
  re-describing a blocked bridge.
