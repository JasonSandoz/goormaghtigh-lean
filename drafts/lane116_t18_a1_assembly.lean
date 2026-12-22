/- lane116 t18 A1 split: prelude+gamma verbatim from
   drafts/swarm121_t18_core_span.lean (zero*/sigma* dropped,
   unused by span); inverse-witness route, see lane116_t18.md. -/
set_option maxRecDepth 10000

namespace GoormaghtighH2StollCond2

/-- Coordinatewise xor of two F₂ vectors (zipWith; lengths are
    pinned by the shape guards below, so truncation never bites
    on the transcribed data). -/
def xorVec : List Bool → List Bool → List Bool :=
  List.zipWith Bool.xor

/-- F₂-linear combination of `cols` selected by `coeffs`:
    fold xor over the selected columns, starting from the zero
    vector of the first column's length (localDim). -/
def combo (cols : List (List Bool)) (coeffs : List Bool) :
    List Bool :=
  (cols.zip coeffs).foldl
    (fun acc p => if p.2 then xorVec acc p.1 else acc)
    (List.replicate
      (match cols with | [] => 0 | c :: _ => c.length) false)

/-- All 2^s coefficient vectors. Order: first coordinate
    fastest; for s = 2, [00, 10, 01, 11] reading each list
    left-to-right, so the colspace enumeration is
    [0, col₁, col₂, col₁ ⊕ col₂]. -/
def allCoeffs : Nat → List (List Bool)
  | Nat.zero => [[]]
  | Nat.succ n =>
      (allCoeffs n).flatMap fun c => [false :: c, true :: c]

/-- Basis coords of Gamma_enlarged at t18: D0, D3 (B/C, phi=2), D5 (A, phi=4), D6 (C, phi=2), D7 (A, phi=6), D9 (C, phi=6), D11 (B, phi=10), D12 (C, phi=4), D18 (C, phi=6), crack21_deg14 (Mumford deg 14, u|v^2-f_18 exact), crack24_deg14 (Mumford deg 14, u|v^2-f_18 exact);
    basis-only Gamma_enlarged, S1c wording in header. -/
def gammaCoords18Enlarged : List (List Bool) :=
  [
    [true, true, true, true, false, false, false, true, false, false, false],
    [true, true, true, false, false, true, true, false, true, false, false],
    [true, false, false, false, false, false, false, false, false, false, false],
    [false, false, true, false, false, false, false, false, false, false, false],
    [true, true, false, false, false, false, false, false, false, false, false],
    [true, true, false, false, false, true, false, false, true, false, false],
    [false, false, true, true, true, false, false, true, true, false, false],
    [false, false, false, true, false, false, false, false, false, false, false],
    [false, false, false, false, true, false, false, false, false, false, false],
    [true, false, false, true, false, true, true, true, false, true, false],
    [true, true, true, true, true, true, true, true, true, false, true]
  ]

/-- Inverse columns for gammaCoords18Enlarged over F2,
    computed/verified by drafts/lane116_t18_gen.py:
    combo gammaCoords18Enlarged (combo gammaInvCols18 c) = c
    for all 2048 c of length 11. -/
def gammaInvCols18 : List (List Bool) :=
  [
    [false, false, true, false, false, false, false, false, false, false, false],
    [false, false, true, false, true, false, false, false, false, false, false],
    [false, false, false, true, false, false, false, false, false, false, false],
    [false, false, false, false, false, false, false, true, false, false, false],
    [false, false, false, false, false, false, false, false, true, false, false],
    [true, false, false, false, false, true, true, false, true, false, false],
    [false, true, false, true, false, true, false, false, false, false, false],
    [true, false, false, true, true, false, false, true, false, false, false],
    [true, false, false, false, true, false, true, false, true, false, false],
    [false, true, true, false, true, false, true, false, true, true, false],
    [true, true, false, true, true, false, false, false, true, false, true]
  ]

theorem gamma_inv_eq :
    ∀ c ∈ allCoeffs 11,
      combo gammaCoords18Enlarged (combo gammaInvCols18 c) = c := by
  decide +kernel

theorem gamma_inv_length :
    ∀ c ∈ allCoeffs 11, (combo gammaInvCols18 c).length = 11 := by
  decide +kernel

theorem mem_allCoeffs_of_length :
    ∀ (n : Nat) (d : List Bool), d.length = n → d ∈ allCoeffs n
  | 0, [], _ => by simp [allCoeffs]
  | 0, _ :: _, h => by simp at h
  | _ + 1, [], h => by simp at h
  | n + 1, b :: d, h => by
      have hd : d ∈ allCoeffs n :=
        mem_allCoeffs_of_length n d (by simpa using h)
      have hmem : b :: d ∈ (allCoeffs n).flatMap
          (fun c => [false :: c, true :: c]) :=
        List.mem_flatMap.mpr ⟨d, hd, by cases b <;> simp⟩
      simpa [allCoeffs] using hmem

theorem span_gamma_t18_enlarged_eq_univ :
    ∀ c ∈ allCoeffs 11,
      c ∈ (allCoeffs 11).map (combo gammaCoords18Enlarged) := by
  intro c hc
  exact List.mem_map.mpr ⟨combo gammaInvCols18 c,
    mem_allCoeffs_of_length 11 _ (gamma_inv_length c hc),
    gamma_inv_eq c hc⟩

end GoormaghtighH2StollCond2
