import drafts.lane173_7_pronic_remainder

/-!
# lane174_7 pronic wiring: `BridgeInputs` 5 fields -> 4 (UNCHECKED)

Head 10611ea.  Downstream adapter only; canonical
`h2_spectral_bridge_full.lean` is NOT edited by this lane and must
not be edited to consume the pronic proof in place:
`drafts/lane168_7_pronic_merge.lean` imports
`h2_spectral_bridge_full`, and lane173_7 reaches lane168_7 via
lane172_7 -> lane180x_7 -> lane171_7, so an import of lane173_7
(or any pronic cert shard) from the canonical bridge file would
close an import cycle
bridge -> 173 -> 172 -> 180x -> 171 -> 168 -> bridge.
The literal "delete `pronic_large_t` at the use site in
`h2_spectral_bridge_full.lean`" wiring note in lane171/172/173_7
is therefore not directly executable; the executable form is
this downstream 4-field structure, whose `toBridgeInputs`
supplies the pronic field from lane173_7
`pronic16_large_t` through lane168_7
`BridgeInputsShrunk16.toBridgeInputs` (which itself discharges
the even-`t` and r=2 bases 72/272/992 cases).

Fields stay 5 and `pronic_large_t` stays LABELLED until, in
order: lane135_8 patch parts 1+2 applied+committed; every slot
in the lane174_7 slot order (127_8 post-patch, 128_8, 129_8,
168_7, 169_7, 175x_7, 176x_7, 170_7, 171_7, 180x_7, 172_7,
173_7, then this shard) returns slot.log RESULT+EXIT:0 with
standard axioms only (propext/Classical.choice/Quot.sound, no
sorryAx) on every `#print axioms`; and the coordinator folds
STATUS/OBLIGATIONS/README in the same turn.  Only then is
"fields 5 -> 4" quotable, with `BridgeInputs4` below as the
remaining labelled-input structure.  `BridgeInputs` itself
keeps 5 fields as an internal dispatch interface; nothing here
closes H2 (closes = 0).

Field types below are copied verbatim from canonical
`BridgeInputs` (h2_spectral_bridge_full.lean, structure at
line 3107 at head 10611ea) minus `pronic_large_t`, in the same
order; lane174_7's mirror script asserts byte-equality of the
whitespace-normalised types against both canonical
`BridgeInputs` and lane168_7 `BridgeInputsShrunk16`.
-/

open GoormaghtighH2Spectral OAI.NumberTheory.Beal
  OAI.NumberTheory.Beal.Cyclic

namespace Lane1747PronicWiring

/-- Remaining labelled inputs after the pronic discharge:
exactly canonical `BridgeInputs` minus `pronic_large_t`.
Quotable as "fields = 4" only after the slot order above
passes; until then this is UNCHECKED wiring prep. -/
structure BridgeInputs4 where
  hg : Global Shape.Local
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Supply the shrunk pronic field from lane173_7; the other
four fields pass through unchanged. -/
def BridgeInputs4.toShrunk16 (H : BridgeInputs4) :
    Lane1668Pronic.BridgeInputsShrunk16 where
  hg := H.hg
  pronic16_large_t := Lane1737PronicRemainder.pronic16_large_t
  closed_small_t := H.closed_small_t
  curve_A := H.curve_A
  curve_B := H.curve_B

/-- Full canonical inputs from the 4 remaining fields.
`pronic_large_t` is constructed, not assumed: lane168_7's
`toBridgeInputs` combines lane173_7 `pronic16_large_t` with
the closed-small assembly congruence and the lane129_8 r=2
kill for bases 72/272/992. -/
def BridgeInputs4.toBridgeInputs (H : BridgeInputs4) :
    BridgeInputs :=
  H.toShrunk16.toBridgeInputs

/-- Full dispatch modulo the 4 remaining labelled fields
(plus the leaf `ht6` congruence, as in canonical
`no_rawSol`).  Closes nothing by itself. -/
theorem no_rawSol4 (H : BridgeInputs4) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  no_rawSol H.toBridgeInputs s ht6

/-- Conclusion shape modulo the 4 remaining fields. -/
theorem conclusion4 (H : BridgeInputs4) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) :
    s.x ^ 2 + s.x + 1 = 31 ∨ s.x ^ 2 + s.x + 1 = 8191 :=
  conclusion_of_no_rawSol H.toBridgeInputs s ht6

#print axioms BridgeInputs4.toShrunk16
#print axioms BridgeInputs4.toBridgeInputs
#print axioms no_rawSol4
#print axioms conclusion4

end Lane1747PronicWiring
