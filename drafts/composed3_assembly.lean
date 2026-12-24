import drafts.lane132_5_assembly
import drafts.lane174_7_pronic_wiring

namespace Composed3Assembly

open GoormaghtighH2Spectral

/-- Remaining labelled inputs after the pronic and hg drops:
canonical `BridgeInputs` minus `pronic_large_t` minus `hg`,
types verbatim. Quotable as fields=3 only after this file's
own oai_full slot PASSes; until then UNCHECKED wiring prep. -/
structure BridgeInputs3 where
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Supply `hg` from the checked spectral term; the target is
`F4[-pronic]` (`Lane1747PronicWiring.BridgeInputs4`), whose
`toBridgeInputs` supplies `pronic_large_t`. Sole new assignment. -/
def BridgeInputs3.toPronic4 (H : BridgeInputs3) :
    Lane1747PronicWiring.BridgeInputs4 where
  hg := Lane132Assembly.hg_of_spectral
  closed_small_t := H.closed_small_t
  curve_A := H.curve_A
  curve_B := H.curve_B

/-- Full canonical inputs from the 3 remaining fields. -/
def BridgeInputs3.toBridgeInputs (H : BridgeInputs3) :
    BridgeInputs :=
  H.toPronic4.toBridgeInputs

theorem no_rawSol3 (H : BridgeInputs3) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  Lane1747PronicWiring.no_rawSol4 H.toPronic4 s ht6

theorem conclusion3 (H : BridgeInputs3) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) :
    s.x ^ 2 + s.x + 1 = 31 ∨ s.x ^ 2 + s.x + 1 = 8191 :=
  Lane1747PronicWiring.conclusion4 H.toPronic4 s ht6

#print axioms BridgeInputs3.toPronic4
#print axioms BridgeInputs3.toBridgeInputs
#print axioms no_rawSol3
#print axioms conclusion3

end Composed3Assembly
