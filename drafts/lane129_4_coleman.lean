-- lane129_4 Coleman Ann([logD0;logD5]) finite shard (C13, p=3).
-- Reps: s0 = 9*logD0, s5 = 27*logD5, mod 3^9 (corroborated ceiling;
-- see lane129_4_coleman.md).  Basis rows mod 9: saturated Z3-kernel
-- basis (free coord = e_j, pivots 16/22), gate A(2) on row 0.
-- Finite reps arithmetic only; no label discharged, promotions = 0.
-- UNCHECKED (no local Lean run this lane).
namespace Lane1294

def s0 : List Int :=
  [4536, 4698, 17091, 5535, 13986, 5670, 18927, 18009, 2916, 13203, 12474, 8397, 16353, 13515, 4092, 7998, 18704, 11321, 3944, 8071, 12736, 6748, 8712, 2304]
def s5 : List Int :=
  [7614, 9963, 810, 1080, 5535, 1701, 1674, 19602, 16362, 19278, 11583, 5481, 12762, 16044, 465, 4569, 4535, 17996, 16136, 8974, 1498, 4654, 13611, 2604]
def pinRow : List Int :=
  [4536, 4698, 17091, 5535, 13986, 5670, 18927, 18009, 2916, 13203, 12474, 8397, 16353, 13515, 4092, 7998, 18704, 11321, 3944, 8071, 12736, 6748, 8712, 2304]
def basis : List (List Int) :=
  [[1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 6, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 6, 0, 0, 0, 0, 0, 0, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 6, 0, 0, 0, 0, 0, 6, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 1, 0, 0, 0, 0, 6, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 1, 0, 0, 0, 6, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 3, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 1, 0, 3, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 3, 0],
   [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 1]]
def freeCols : List Nat := [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20, 21, 23]

def det (r1 r2 : List Int) (a b : Nat) : Int :=
  r1[a]! * r2[b]! - r1[b]! * r2[a]!

theorem rows_mod3_equal : s0.map (· % 3) = s5.map (· % 3) := by decide

theorem no_unit_minor :
    (List.range 24).all (fun a => (List.range 24).all
      (fun b => det s0 s5 a b % 3 == 0)) = true := by decide

theorem minor_16_22_v1 :
    det s0 s5 16 22 % 3 = 0 ∧ det s0 s5 16 22 % 9 ≠ 0 := by decide

theorem basis_ortho_mod9 :
    basis.all (fun row =>
      (List.range 24).foldl (fun acc k => acc + row[k]! * s0[k]!) 0 % 9 == 0 &&
      (List.range 24).foldl (fun acc k => acc + row[k]! * s5[k]!) 0 % 9 == 0)
      = true := by decide

theorem gate_basis0 :
    (List.range 12).foldl (fun acc k => acc + basis[0]![k]! * 2 ^ k) 0 % 3 = 1 ∧
    (List.range 24).foldl (fun acc k => acc + basis[0]![k]! * 2 ^ k) 0 % 3 = 1 := by
  decide

theorem basis_free_identity_mod3 :
    (List.range 22).all (fun t => (List.range 22).all
      (fun u => basis[t]![freeCols[u]!]! % 3 == (if t == u then 1 else 0)))
      = true := by decide

theorem s0_eq_pin_mod3pow9 : s0 = pinRow := by decide

theorem flip_creates_unit_minor :
    (List.range 24).any (fun a => (List.range 24).any
      (fun b => det s0 (s5.set 0 ((s5[0]! + 1) % 19683)) a b % 3 != 0))
      = true := by decide

#print axioms rows_mod3_equal
#print axioms no_unit_minor
#print axioms minor_16_22_v1
#print axioms basis_ortho_mod9
#print axioms gate_basis0
#print axioms basis_free_identity_mod3
#print axioms s0_eq_pin_mod3pow9
#print axioms flip_creates_unit_minor

end Lane1294
