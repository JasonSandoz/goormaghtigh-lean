import drafts.composed3_assembly
import drafts.r1_h2_ht6_uncond

/-!
# Composed3Assembly + Unconditional `ht6` → Exact `OMA.R1.H2` Target

Wires `Composed3Assembly` (`drafts/composed3_assembly.lean`, passed end-to-end
in GHA `oai_full` run `51516417282`, `EXIT:0`, standard axioms only,
reducing `BridgeInputs` from 5 → 3 fields: `closed_small_t`, `curve_A`,
`curve_B`) together with `GoormaghtighH2UncondHt6`
(`drafts/r1_h2_ht6_uncond.lean`, locally Lean 4.34.1 verified `EXIT:0`,
standard axioms only, unconditionally discharging `ht6`, `Odd y`, and `t = 2`).

Result:
- `no_rawSol3_uncond_ht6`: drops the extra `ht6` parameter from
  `Composed3Assembly.no_rawSol3`.
- `r1_h2_of_bridgeInputs3`: proves the exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2`
  statement from `BridgeInputs3` alone (the 3 remaining open fields:
  `closed_small_t`, `curve_A`, `curve_B`).

STATUS: **Lean-UNCHECKED wiring prep** pending an `oai_full` heavy-slot run
(because `drafts.composed3_assembly` imports the 798-module OAI spectral closure).
`drafts/r1_h2_ht6_uncond.lean` itself is verified locally `EXIT:0`.
`H2` remains **OPEN** (`closes=0`, 3 fields remain in `BridgeInputs3`).
-/

namespace Composed3R1H2

open GoormaghtighH2Spectral
open Composed3Assembly
open GoormaghtighH2UncondHt6

/-- Drops the `ht6` hypothesis from `Composed3Assembly.no_rawSol3` using the
    unconditional theorem `ht6_of_mul_eq`. -/
theorem no_rawSol3_uncond_ht6 (H : BridgeInputs3) (s : RawSol) : False :=
  no_rawSol3 H s (fun h8 => ht6_of_mul_eq s.hy h8 s.heq)

/-- Exact `OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2` target derived
    from the 3 remaining fields of `BridgeInputs3` alone. -/
theorem r1_h2_of_bridgeInputs3 (H : BridgeInputs3) :
    ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
      repunit x 3 = repunit y n →
        repunit x 3 = 31 ∨ repunit x 3 = 8191 :=
  r1_h2_of_no_raw_mul_eq
    (fun x y t hx hy ht heven heq ht6 =>
      no_rawSol3 H ⟨x, y, t, hx, hy, ht, heven, heq⟩ ht6)

#print axioms no_rawSol3_uncond_ht6
#print axioms r1_h2_of_bridgeInputs3

end Composed3R1H2
