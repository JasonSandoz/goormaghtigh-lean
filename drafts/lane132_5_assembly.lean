import h2_spectral_bridge_full
import OAI.NumberTheory.Beal.SpectralBound.Inequality
import OAI.NumberTheory.Beal.Cyclic.LocalEstimate
import OAI.NumberTheory.Beal.Cyclic.Bridge

/-!
# lane132-5 assembly: discharge `BridgeInputs.hg` (fields 5 → 4)

`BridgeInputs` (`h2_spectral_bridge_full.lean:3107`, 5 fields,
checked-quotable, bridge slot 51204205704 PASS EXIT:0):
`hg, pronic_large_t, closed_small_t, curve_A, curve_B`.

`hg : Global Shape.Local` is the only field with a complete
supplier already in tree: `hg_proved` in
`h2_spectral_hg_full.lean:2788`, proved by the upstream term
`global_of_spectral @Spectral.inequality localBridge`
(openai/math `d8a83e95f278`), axioms
`[propext, Classical.choice, Quot.sound]`, check log
`h2_spectral_hg_check.log` EXIT:0.  It was never wired into the
bridge copy because the bridge deliberately keeps minimal imports
(7-module OAI closure in the heavy-slot venue); the supplier term
needs the 798-module spectral closure
(`drafts/hg_discharge_plan.md` §2).  Doctrine there (§4): keep
the `hg` discharge in a separate final-assembly file so the
bridge's fast check stays intact — this shard is that file.  The
canonical bridge is NOT edited; `BridgeInputs` stays 5 fields
there, and the 5 → 4 reduction lives in this assembly layer
(`BridgeInputs4` + `no_rawSol4`) until final integration.

Venue ceiling, exact: this shard is Lean-UNCHECKED.  Neither the
local tree (7 OAI oleans) nor heavy-slot `oai=true` (builds the
same 7 modules: Cyclic/{Cover,Global,Local}, Jets,
Jets/{Valuation,Algebra,Cast}) can elaborate the three spectral
root imports.  Checking it needs a venue that builds the
798-module closure at the pin first (workflow change, coordinator
scope; card in `drafts/lane132_5_assembly.md`).  Do not quote
fields=4 as checked, and do not dispatch this target into the
current venue — it would fail at import, which is a venue
verdict, not a math verdict.

Remaining four fields are restated verbatim; no other field is
touched, shrunk, or relabelled here.  `pronic_large_t` stays
LABELLED (m=1 bridge owed, never BHV), `closed_small_t` /
`curve_A` / `curve_B` stay open per STATUS.
-/

open GoormaghtighH2Spectral OAI.NumberTheory.Beal
  OAI.NumberTheory.Beal.Cyclic

namespace Lane132Assembly

/-- `BridgeInputs.hg`, discharged by the upstream spectral term.
Same proof term as `hg_proved`
(`h2_spectral_hg_full.lean:2788-2789`); restated here because
that file is a second full adapter copy and importing it would
duplicate every adapter declaration. -/
theorem hg_of_spectral : Global Shape.Local :=
  global_of_spectral @Spectral.inequality localBridge

/-- The four `BridgeInputs` fields remaining after discharging
`hg` (types verbatim from the canonical bridge). -/
structure BridgeInputs4 where
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Wiring: four fields + proved `hg` = `BridgeInputs`. -/
def BridgeInputs4.toBridgeInputs (H : BridgeInputs4) :
    BridgeInputs where
  hg := hg_of_spectral
  pronic_large_t := H.pronic_large_t
  closed_small_t := H.closed_small_t
  curve_A := H.curve_A
  curve_B := H.curve_B

/-- Full dispatch from the four remaining fields. -/
theorem no_rawSol4 (H : BridgeInputs4) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  no_rawSol H.toBridgeInputs s ht6

/-- H2 conclusion shape from the four remaining fields. -/
theorem conclusion_of_no_rawSol4 (H : BridgeInputs4) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) :
    s.x ^ 2 + s.x + 1 = 31 ∨ s.x ^ 2 + s.x + 1 = 8191 :=
  conclusion_of_no_rawSol H.toBridgeInputs s ht6

#print axioms hg_of_spectral
#print axioms no_rawSol4
#print axioms conclusion_of_no_rawSol4

end Lane132Assembly
