/- swarm125 t18-A2 core cond1 shard (swarm121 resplit spec, target A2;
    per swarm124_t18_a1.md note). Verbatim extraction from
    drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean:
    prelude lines 325-376 (namespace, xorVec, combo, allCoeffs,
    zero* incl. zero37), core lines 1738-1773 (sigmaCols18,
    sigmaD0_18, gammaCoords18Enlarged), cond1 theorem lines
    5899-5902. No pi2Gamma18Enlarged/imSigma18 big literals.
    span is swarm121 target A1, deliberately not in this file.
    Do not hand-edit; re-extract from the monolith. -/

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

def zero15 : List Bool := List.replicate 15 false

def zero27 : List Bool := List.replicate 27 false

def zero13 : List Bool := List.replicate 13 false

def zero17 : List Bool := List.replicate 17 false

def zero11 : List Bool := List.replicate 11 false

def zero39 : List Bool := List.replicate 39 false

def zero25 : List Bool := List.replicate 25 false

def zero29 : List Bool := List.replicate 29 false

def zero21 : List Bool := List.replicate 21 false

def zero23 : List Bool := List.replicate 23 false

def zero9 : List Bool := List.replicate 9 false

def zero31 : List Bool := List.replicate 31 false

def zero37 : List Bool := List.replicate 37 false

/-- Columns of σ at t18 (enlarged row; no q export). -/
def sigmaCols18 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, true, true, false, true, false, false, true, false, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, false, true, false, false, false, true, false, false, true, true, true, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, true, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, true, false, true, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, true, false, false, true, true, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, true, true, false, true, false, true, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, true, false, true, false, true, true, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, false, true, false, true, true, true, false, true, false, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, false, false, true, false, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, false, true, true, false, true, true, true, false, false, true, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, true, true, false, true, false, false, true, false, false, true, true, false, true, false, false]
  ]

/-- σ(D0) at t18, d0Coords = [1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 0]. -/
def sigmaD0_18 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, true, false, false, false, false, false, true, true, true, false, false, false, true, true]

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

theorem cond1_t18_enlarged :
    ∀ c ∈ allCoeffs 11, combo sigmaCols18 c = zero37 →
      c ∈ (allCoeffs 11).map (combo gammaCoords18Enlarged) := by
  decide +kernel

end GoormaghtighH2StollCond2
