# swarm110 — Assembly BridgeInputs wire audit (EXECUTE light)

Date: 2026-12-21. Scope ONLY this file. No git/Lean/heavy/GHA/CAS
run by author; grep/sed + one applier dry-run only. H2 OPEN
(~84% unconditional / ~58% LTS judgement per latest memory;
wiring moves neither). Nothing solved/uploadable. Wiring 6→7→4
pays zero math debt.

## Verified pre-state (this slot)

- `h2_spectral_bridge_full.lean` sha256 `72dc569a…150c39c`
  (unchanged since swarm6/93 pins); `structure BridgeInputs`
  :3037, **10 fields, steps 6/7/4 all UNAPPLIED**:
  `closed_mod4`:3060, `prime_factor`:3070,
  `exists_prime_two_mod_three`:3075; use sites
  `H.exists_prime_two_mod_three`:3155, `H.prime_factor`:3158,
  `H.closed_mod4`:3319.
- Step-6 applier dry-run PASS this slot:
  `RESULT assembly_step6_apply fields=10->9 apply=0
  in_sha256=72dc569a… out_sha256=a529416d… lean_checked=0`.
  Anchors are live; no re-design needed.
- **Venue changed since exec/run/do sheets**: those say
  `grep -c oai heavy-slot.yml = 0`. Now 25 hits — `oai` input
  exists, clones openai/math @ `d8a83e95f278…`, sha256-pins and
  builds 7-module closure, exports `OAI_LEAN_PATH`. The old
  "GHA venue-blocked" STOP is stale. No banked OAI-smoke /
  bridge-check slot.log found in drafts/ this slot, so first
  bridge dispatch still doubles as smoke — fold its
  `slot.log`+`oai.log` (7× OAI EXIT:0, target EXIT, RSS, head
  sha) before quoting anything.
- Kill input checked: `h2_y_mod4_eq2_kill.lean` GHA 50852376977
  EXIT:0 (banked log, RSS ~4.15 GB, 29 s). Kill slot ≠ bridge
  check; no olean returns from GHA.

## Exact remaining wiring (main-only, serialized checks)

Source of truth: `drafts/assembly_fields_6_7_4.patch.txt` +
count-asserted `drafts/assembly_step{6,7,4}_apply.py` over
`assembly_apply.py` (dry-run default, `--apply` atomic,
anchor/field-count drift aborts with no write). Order fixed
6→7→4; per-step acceptance = field+doc grep-gone, use site
rewired, bridge EXIT:0 log + file sha256 + peak RSS banked.
Edits without EXIT:0 = applied-unchecked, never "discharged".
Copied glue bodies verbatim, never edited to fit; copied-body
failure = STOP.

1. **Step 6 `prime_factor` 10→9** (wire-only): imports
   `Mathlib.Data.ZMod.Basic`, `Mathlib.FieldTheory.Finite.Basic`,
   `Mathlib.Tactic.NormNum.Prime` (last up front — exact gap
   that failed 50851678582); inline `prime_dvd_x2x1` +
   `prime_factor_of_rawSol` (glue `RawSol` is a distinct type,
   defeq will not save an import — Route I inline); delete
   field; `:3158` `H.prime_factor` → `prime_factor_of_rawSol`.
   Then bridge check (GHA `oai=true`, correct R1.H2 ref, or
   local B+D gate at launch minute).
2. **Step 7 `exists_prime_two_mod_three` 9→8** (wire-only,
   gated on step-6 green anchor): import
   `Mathlib.Data.Nat.Factorization.Induction`; inline proof
   (`Nat.recOnMul`, glue:224); delete field; drop `H` binder
   from `not_mod12_four` and rewrite both use sites
   (`:3155`, `not_mod12_four H s` → `not_mod12_four s`).
   6+7 may share one EXIT:0 only if both deletions recorded
   against that single log; default is separate checks.
3. **Step 4 `closed_mod4` 8→7** (wire + conversion, NOT
   wire-only): precondition `h2_y_mod4_eq2_kill.olean` built
   in the check venue and on LEAN_PATH — **open question for
   GHA**: workflow builds OAI closure + target; whether it
   builds repo-import oleans (`h2_t20_t21_finite`,
   `h2_t22_y4096_ext`, kill) must be confirmed from the first
   slot.log / workflow lean step before dispatching step 4
   there, else step 4 is local-venue or needs a workflow
   repo-deps step. Inline `closed_mod4_of_rawSol` (kill
   theorem in repunit form + `repunit_sum_eq_of_rawSol`
   conversion; budget defeq `show`s); delete field; `:3319`
   rewire. Kill `#print axioms` rides the import — fine in
   repo bridge, LTS-strip flag in docs, strip only in LTS copy.
4. **Axioms scratch** after final step (byte copy + `#print
   axioms`, scratch only): `not_mod12_four`, `no_rawSol`
   ⊆ {propext, Classical.choice, Quot.sound}; sorryAx = FAIL.
5. **Docs same turn as final EXIT:0**: STATUS/plan/README/
   OBLIGATIONS/status sheet 10→7 fields, log+sha cited,
   labels whole. Commit/push only within Jason approval.

## Blockers per field (all 10)

Wire-only, ready now (3): `prime_factor` (step 6),
`exists_prime_two_mod_three` (step 7), `closed_mod4`
(step 4, conversion + kill-olean venue question above).

Real debts remaining at 7 fields — none is wiring:
- `hg` — `hg_proved` exists in `h2_spectral_hg_full.lean`:2788
  (checked elsewhere, standard axioms) but NOT wired into
  bridge copy; packaging/import-shape owed, not a field
  deletion until the bridge copy itself checks with it.
- `closed_small_assembly` — discharge file
  `h2_closed_small_assembly.lean` **absent** (verified);
  970/970 script-verified only, conclusion is pronic
  survivor not False. Formalization owed.
- `pronic_large_t` — labelled; m=1 pronic bridge
  (`pronicSeq = ±1`) owed + `h2_pronic_universal.lean` kill.
  NOT BHV (false as quantified, Q=0); never wire unrepaired.
- `closed_small_t` — t∈{3,4,5} Zone 3, conditional
  Chabauty/Coleman; conditionality enters here, do not
  discharge silently.
- `curve_A` (t 6–19, y≡0 mod 12) — per-curve
  Selmer/cond2/Coleman assembly; orbit-span gap-1 slices +
  saturation/Coleman fusion owed (t20/21/22 already in
  dispatch, never restate ≤21).
- `curve_B` (t∈{7,13,19}, log y ≥ 8.2) — same assembly debt
  on Branch B slices.
- `curve_B_small` (y≲3641, t≤21, t≡1 mod 6) — frontier-style
  finite computation to ~3641 or sharper tail; owed.

## Cheapest executable next (one action)

Main: `python3 drafts/assembly_step6_apply.py --apply`
(dry-run already PASS, out sha `a529416d…`), then dispatch
ONE GHA heavy slot, kind=lean, `oai=true`, target
`h2_spectral_bridge_full.lean`, ref
`Goormaghtigh.goormaghtigh_conjecture.R1.H2`; fold
slot.log+oai.log RESULT/EXIT/RSS/head-sha. That single slot
is simultaneously step-6 acceptance and the missing OAI
smoke. If OAI/repo-import build fails = venue gap, edits stay
applied-unchecked, route to workflow lane — not proof failure,
not a reason to re-staff assembly design. Steps 7 then 4
follow only on green, same pattern (step 4 after kill-olean
venue question answered from that slot.log).

## Friction footer

- Trouble: exec/run/do assembly sheets still describe a
  venue (no `oai` input) that no longer exists; lane kept
  getting re-audited (this is at least the 7th assembly
  sheet) while the appliers sat dry-run-green and unapplied.
  Also numbering drift: do_assembly.md mislabels fields
  6/7/4 vs exec card/appliers (6=prime_factor,
  7=exists_prime_two_mod_three, 4=closed_mod4) — appliers
  are authoritative.
- Rule: assembly lane staffs only on a gate artefact (applied
  diff, slot.log fold, axioms scratch) or a dated STOP citing
  current workflow grep; any brief quoting venue state must
  re-grep `heavy-slot.yml` that slot. Field numbers always
  paired with field names.
- Measure: next assembly artefact kind — applied diff +
  slot.log = rule works; another audit sheet = return lane
  unstaffed and spend slots on curve/δ/Coleman debts.
