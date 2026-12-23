import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/- Lane137-3 Coleman t5/t6 C0T transversal (UNCHECKED).
   Finite layer only. t5: tail-zero row alpha = [1,81883,0,1,0,0,0,0]
   annihilates scaled D0 row mod 5^10, A(2) = 163775; exact lift at
   hol pivot col 1 preserves alpha0 and tail-zero, A(2) changes by
   2*delta, c0 changes by delta*I_1 (valuations python-verified:
   v5 delta >= 8, v5 I_1 = 1). No C0T label at t5.
   t6: torsion label T (I_full = -s_true, Weierstrass centre) gives
   c0(e_9) v5 = -1 and true c0 = 0; gate reshaped to d1 v5 = 1.
   Labels carried, none discharged: L1 row identification,
   L2 basis-factor pin, F Coleman/Frobenius correctness,
   T torsion/involution integral identity (t6), S Stoll cond2
   consumption (second-generator row not needed on slice route;
   true-Ann undecidable from D0 bytes, countermodel in md).
   Even a green slot: promotions = 0. -/

namespace Lane1373Coleman

/-- Explicit 8-term dot (2g = 8 at t5). -/
def dot8 (a s : Nat → ℚ) : ℚ :=
  a 0 * s 0 + a 1 * s 1 + a 2 * s 2 + a 3 * s 3 +
  a 4 * s 4 + a 5 * s 5 + a 6 * s 6 + a 7 * s 7

/-- Holomorphic gate functional A(2) = sum_{j<4} a_j 2^j. -/
def Ahol2 (a : Nat → ℚ) : ℚ := a 0 + 2 * a 1 + 4 * a 2 + 8 * a 3

/-- Correction supported at holomorphic pivot col 1 (t5 tail-zero
    lift; tail cols 4..7 stay zero, alpha0 stays fixed). -/
def corr1 (a : Nat → ℚ) (d : ℚ) : Nat → ℚ :=
  fun i => if i = 1 then a 1 + d else a i

theorem corr1_alpha0 (a : Nat → ℚ) (d : ℚ) : corr1 a d 0 = a 0 := by
  simp only [corr1]
  norm_num

theorem corr1_tail (a : Nat → ℚ) (d : ℚ) (i : Nat) (hi : i ≠ 1) :
    corr1 a d i = a i := by
  simp only [corr1, if_neg hi]

theorem Ahol2_corr1 (a : Nat → ℚ) (d : ℚ) :
    Ahol2 (corr1 a d) = Ahol2 a + 2 * d := by
  simp only [Ahol2, corr1]
  norm_num
  ring

theorem dot8_corr1 (a s : Nat → ℚ) (d : ℚ) :
    dot8 (corr1 a d) s = dot8 a s + d * s 1 := by
  simp only [dot8, corr1]
  norm_num
  ring

/-- Exact tail-zero lift: corrected row annihilates s exactly,
    alpha0 and tail preserved, A(2) moves by 2*delta only. -/
theorem tailzero_lift (a s : Nat → ℚ) (hs : s 1 ≠ 0) :
    dot8 (corr1 a (-(dot8 a s) / s 1)) s = 0 ∧
    corr1 a (-(dot8 a s) / s 1) 0 = a 0 ∧
    Ahol2 (corr1 a (-(dot8 a s) / s 1)) =
      Ahol2 a + 2 * (-(dot8 a s) / s 1) := by
  refine ⟨?_, corr1_alpha0 a _, Ahol2_corr1 a _⟩
  rw [dot8_corr1]
  field_simp

/-- Labels carried unconsumed. No C0T field: discharged at t5 by
    construction, at t6 under T (v5 (c0 (e_9)) = -1). -/
structure ColemanLabels (L1 L2 F T S : Prop) : Prop where
  l1 : L1
  l2 : L2
  f : F
  t : T
  s : S

theorem tailzero_lift_of_labels {L1 L2 F T S : Prop}
    (_h : ColemanLabels L1 L2 F T S)
    (a s : Nat → ℚ) (hs : s 1 ≠ 0) :
    dot8 (corr1 a (-(dot8 a s) / s 1)) s = 0 :=
  (tailzero_lift a s hs).1

/- Finite rows bound to export bytes (python-verified):
   t5 tail-zero alpha_hol = [1,81883,0,1], A(2) = 163775 (v5 = 2);
   t6 named A_hol(1) = 5 (v5 = 1, d1 gate), g6'(1) = 264 unit. -/
theorem t5_A2_value :
    Ahol2 (fun i => if i = 0 then 1 else if i = 1 then 81883
            else if i = 3 then 1 else 0) = 163775 := by
  simp only [Ahol2]
  norm_num

theorem t5_A2_v5 : (163775 : Nat) % 25 = 0 ∧ (163775 / 25) % 5 = 1 := by
  decide

theorem t6_d1_finite : (5 : Nat) % 5 = 0 ∧ (264 : Nat) % 5 = 4 := by
  decide

#print axioms corr1_alpha0
#print axioms Ahol2_corr1
#print axioms dot8_corr1
#print axioms tailzero_lift
#print axioms tailzero_lift_of_labels
#print axioms t5_A2_value
#print axioms t5_A2_v5
#print axioms t6_d1_finite

end Lane1373Coleman
