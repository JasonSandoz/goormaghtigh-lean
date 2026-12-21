# Exec assembly card — BridgeInputs 10→7 (main-only)

Swarm5 10/10, 2026-12-21. Author: no Lean/git/heavy CAS.
Scope ONLY this file. Supersedes gate/next assembly sheets
as the execution card; sources `assembly_wire_only_exact.md`,
`gate_assembly_wire_exec.md`, `impl_assembly_kill_gha.md`.
Leaf R1.H2.R1.H1 Branch A first. Wiring pays zero math
debt: H2 open, ~81%/~55% judgement, R3 held, nothing
solved/uploadable. Credits Gemini Neon High; spectral
OpenAI d8a83e95f278 + Tariolle arXiv:2612.26449.

## Pre-state verified at writing (re-grep before editing)

`h2_spectral_bridge_full.lean`: BridgeInputs:3037, 10
fields incl. closed_mod4:3060, prime_factor:3070,
exists_prime_two_mod_three:3075; use sites :3155, :3158,
:3319. Imports OAI :1-2,:10 + repo `h2_t20_t21_finite`.
Workflow has no `oai` input (grep empty) → bridge check
cannot run on GHA yet. Kill file exists standalone.

## Gate 0 — venue, decide before any edit

Bridge check venue is exactly one of:
(a) local serialized main-only, B+D gate read at launch
    minute (MemAvailable ≥1024 MiB, SwapFree ≥512 MiB,
    logged; below = do not launch, record, wait), or
(b) GHA after OAI-closure workflow patch lands AND its
    smoke slot.log shows 7× OAI EXIT:0 + target EXIT:0.
Kill-file GHA slot (dispatched) is parallel-safe but is
NOT a bridge check; fold its slot.log EXIT/RSS/head-sha
before F4, and note no repo olean returns from GHA.
OAI import failure = venue gap, never proof failure.

## Exec order (main only, one check per step)

1. **F6 prime_factor**: add named imports only
   (`Mathlib.Data.ZMod.Basic`,
   `Mathlib.FieldTheory.Finite.Basic` — verify exact names
   in Mathlib d13f23b7 before editing); inline glue:155-194
   verbatim as private lemma before BridgeInputs (glue
   RawSol is a distinct type; defeq will not save a direct
   import); delete field+doc; :3158 drop `H.`.
2. **F7 exists_prime_two_mod_three**: import
   `Mathlib.Data.Nat.Factorization.Induction`; inline
   glue:224-245 verbatim; delete field+doc; :3155 drop
   `H.`; unused-`H` binder at not_mod12_four:3151 decided
   and recorded, never silently kept/dropped.
3. **F4 closed_mod4**: only after kill GHA EXIT:0 folded;
   build kill olean in the chosen venue; import kill;
   inline repunit conversion (glue:47,103-131) +
   closed_mod4_of_rawSol; delete field; :3319 rewire.
   Kill `#print axioms`:1964 rides the import — LTS-strip
   flag recorded in docs fold, not silently removed here.
4. **Check per step**: serialized bridge check, log saved
   with EXIT + sha256 of file + peak RSS. F6+F7 may share
   one check only if both deletions are recorded against
   that single EXIT:0 log. Axioms scratch after final
   step: not_mod12_four, no_rawSol ⊆ {propext,
   Classical.choice, Quot.sound}; sorryAx = FAIL.
5. **Docs same turn as final EXIT:0**: STATUS/plan/
   README/OBLIGATIONS/status sheet 10→7 fields (hg,
   closed_small_assembly, pronic_large_t, closed_small_t,
   curve_A≤19, curve_B, curve_B_small), log+sha cited,
   labels whole. Commit/push only within Jason approval.

## Acceptance / routing

Accept a step iff field+doc grep-gone, use site rewired,
EXIT:0 log+sha on disk. Edits without EXIT:0 =
applied-unchecked, never "discharged". Import gap → add
the one named module, recheck. Copied-body failure →
STOP, never edit copied bodies to fit. Venue failure →
OAI patch lane, edits stay applied-unchecked.
Remaining 7 fields still owe hg packaging, closed_small,
pronic_large_t, Coleman true-Ann + δ_class≤slack.
No curve/leaf/reduction closed by this card; no LTS
upload; solved-leaf bar unchanged (checked EXIT:0 +
standard axioms + LTS lint + zero labelled debt).

## Friction footer

- Trouble: assembly sheets stacked (next/gate/impl/exec)
  while the bridge is venue-blocked; prep:gate ratio bad,
  green kill slot misreadable as bridge progress.
- Rule: this card expires after one swarm unexecuted;
  next assembly artefact must be a gate log (kill slot.log
  fold, OAI smoke, or bridge EXIT:0) or a dated STOP —
  no fifth assembly sheet. Venue + import-closure named
  per file in every brief.
- Effect: measured by next artefact kind; if it is a
  sheet, rule failed and lane is returned unstaffed.
