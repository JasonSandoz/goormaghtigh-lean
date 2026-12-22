-- lane128_4 Coleman finite shadows (UNCHECKED; coordinator dispatch).
-- Scaled logD0 row 9*(I/2) and scaled logD5 row 27*logD5, mod 3^10,
-- from drafts/lane128_4_coleman.py (EXIT:0, checks 13/13, mut 6/6).
-- No imports. Promotions=0: no unit 2x2 minor (rows congruent mod 3).

def s0 : List Nat :=
  [4536, 24381, 17091, 25218, 53352, 5670, 18927, 37692, 42282,
   52569, 12474, 8397, 36036, 13515, 43458, 27681, 18704, 50687,
   23627, 8071, 52102, 6748, 8712, 2304]

def s5 : List Nat :=
  [7614, 9963, 40176, 20763, 25218, 21384, 1674, 39285, 36045,
   38961, 31266, 44847, 52128, 35727, 465, 24252, 24218, 17996,
   35819, 48340, 1498, 44020, 13611, 2604]

theorem rows_len : s0.length = 24 ∧ s5.length = 24 := by decide

-- Scaled rows are congruent mod 3 entrywise (unit block identical).
theorem rows_congruent_mod3 :
    s0.map (· % 3) = s5.map (· % 3) := by decide

-- But not mod 9 (rows are independent; Ann intersection dim 22).
theorem rows_not_congruent_mod9 :
    s0.map (· % 9) ≠ s5.map (· % 9) := by decide

-- Minor at cols (16,22): det = 14766 ≡ 6 (mod 9), valuation exactly 1.
theorem minor_16_22_det_mod9 :
    ((s0[16]! : Int) * s5[22]! - s0[22]! * s5[16]!) % 9 = 6 := by
  decide

-- No unit 2x2 minor over any column pair: every det ≡ 0 (mod 3).
theorem no_unit_minor :
    ∀ a ∈ List.range 24, ∀ b ∈ List.range 24,
      ((s0[a]! : Int) * s5[b]! - s0[b]! * s5[a]!) % 3 = 0 := by
  decide

#print axioms rows_len
#print axioms rows_congruent_mod3
#print axioms rows_not_congruent_mod9
#print axioms minor_16_22_det_mod9
#print axioms no_unit_minor
