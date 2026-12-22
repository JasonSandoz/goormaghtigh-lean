# lane122-9 assembly next field — curve_B_small discharge
Verdict: H2 OPEN ~86% uncond / ~60% LTS (judgement), closes=0,
delta_paid t9 only. BridgeInputs 7 fields (lane121, bridge slot
51164128146 EXIT:0, closed_mod4 discharged). This lane: discharge
`curve_B_small` in `drafts/lane122_assembly.lean` (canonical bridge
untouched; exact patch in `drafts/lane122_assembly.patch`).
Field count 7→6 only on slot EXIT:0 + clean axioms, and in the
canonical file only once the coordinator applies the patch.

## The 7 fields, cheapest-first justification
1. `curve_B_small` (y%12=8, log y<8.2, 7≤t≤21, t%6=1) — CHEAPEST,
   picked. Finite: bridge's own `log_ge_of_gt_4096` gives y≤4096,
   t∈{7,13,19}; every (y,t), y=12k+8, k<341, is killed mod some
   prime p≤43 (4·R_{2t}(y) ≢ r²+3 mod p ∀r; equation forces
   4·R=(2x+1)²+3). One `decide +kernel`, unconditional, no CAS.
2. `hg` — proved elsewhere (`hg_proved`, h2_spectral_hg_full.lean)
   but needs OAI SpectralBound.Inequality/LocalEstimate/Bridge,
   beyond the venue's 7-module OAI closure; workflow edit out of
   this lane's write scope.
3. `closed_small_assembly` — h2_closed_small_assembly.lean absent;
   970-base assembly + hensel_split import blocker.
4. `pronic_large_t` — m=1 pronic bridge + 134 patterns owed.
5. `closed_small_t` — t∈{3,4,5} Chabauty/Coleman conditional.
6. `curve_A` — t∈{6..19} Selmer/cond2/Coleman/δ_class per curve.
7. `curve_B` — C7/C13/C19 walls (C19 span 5/6, iso, saturation).

## Artefact
`drafts/lane122_assembly.lean`: `geomMod`/`geomMod_modEq`,
`finite_kill` (decide +kernel, maxRecDepth 100000),
`curve_B_small_of_rawSol` (field type verbatim), `BridgeInputs6`
(remaining 6, verbatim), `toBridgeInputs`, `no_rawSol6`,
`#print axioms` ×3. Imports: bridge + Finset.Basic only.
Dispatch: heavy-slot kind=lean oai=true
repo_deps="h2_t20_t21_finite.lean h2_t22_y4096_ext.lean
h2_y_mod4_eq2_kill.lean h2_spectral_bridge_full.lean"
target=drafts/lane122_assembly.lean. Dedupe: target file new this
lane, no prior dispatch possible; concurrency group is per-target.
Slot1 51166991232 @c30542b EXIT:1 (5s): finite_kill decide PASS
axioms [propext], repo_deps 4/4 EXIT:0; 4 glue errors (zero-case
ModEq, set_option after doc comment, hp omega mem_nil tail,
Nat.ModEq.of_eq unknown). Fixes in 0240ebc.
Slot2 51168232789 @0240ebc EXIT:0 elapsed=6s repo_deps 4/4 EXIT:0;
axioms finite_kill [propext], curve_B_small_of_rawSol and
no_rawSol6 [propext, Classical.choice, Quot.sound], sorryAx=0.
Log: drafts/lane122_assembly_slot/slot.log. Patch
drafts/lane122_assembly.patch git-apply --check OK at head;
applying it (coordinator, canonical bridge out of this lane's
scope) deletes the field + inlines the discharge: 7→6 fields
(hg, closed_small_assembly, pronic_large_t, closed_small_t,
curve_A, curve_B). Docs 7→6 owed on apply.
RESULT lane122_assembly verdict=curve_B_small_DISCHARGED_unconditional slot=51168232789 EXIT:0 axioms=standard sorryAx=0 fields=7->6_on_patch_apply closes=0 delta_paid=t9_only H2_open
EXIT:0
## Friction footer
- Trouble: set_option-in after doc comment parse error; simp
  mem_cons tail p∈[] invisible to omega; Nat.ModEq.of_eq absent;
  shared-WT head churn (0153376→0240ebc+ during lane).
- Rule: set_option-in goes before the doc comment; list-membership
  simp sets need List.not_mem_nil+or_false before omega; ModEq from
  equality via rw of the ring equality.
- Measure: patch apply + bridge slot EXIT:0 next; re-deriving the
  finite kill = failure.
