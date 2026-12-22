/-
  lane122 cond2 consumption prelude: verbatim slice of the enlarged
  cond2 venue drafts/swarm111_h2_stoll_cond2_bridge_enlarged_t18.lean
  (5968L, sha256 afa126388405bcdbc9bcb253f4dd8698e39f162912af2ccbe99
  466fbce8c6d7e): helpers xorVec/combo/allCoeffs + zero* defs
  (venue namespace block, before C7 data) and sigmaCols12/sigmaD0_12
  (venue t12 data block). Nothing else from the venue: the venue
  monolith failed same-shape (50969258636) and must not be
  re-elaborated to consume one row. Imported via heavy-slot
  repo_deps by lane122_cond2_t12.lean / lane122_cond2_t17.lean.
  Wiring prep only; closes=0, BridgeInputs unchanged (7).
-/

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

/-- Columns of σ at t12. -/
def sigmaCols12 : List (List Bool) :=
  [
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, true, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, true, true, false, false, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, false, true, true, false, false, true, false, false],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, true, true, false, true, false, true, true],
    [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, false, false, false, true, true, true, false, false, false, false]
  ]

/-- σ(D0) at t12, d0Coords = [0, 0, 0, 1, 0, 1, 0]. -/
def sigmaD0_12 : List Bool :=
  [false, false, false, false, false, false, false, false, false, false, false, false, false, true, false, true, true, false, false, false, true, false, false, true, false]

end GoormaghtighH2StollCond2
