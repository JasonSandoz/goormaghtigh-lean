-- lane127_3_coleman: Frobenius-matrix logD5 prototype, finite shadows.
-- UNCHECKED (coordinator dispatch after commit).  Toy: G_m omega=dx/x,
-- F=[3], I=log 4 mod 3^10, sigma(I)-3I = -log 16; disc orbit 3^k mod 5.
-- Certifies finite arithmetic only; logD5 NOT obtained, promotions=0.
namespace Lane1273Coleman

theorem orbit_exponents : [3^0 % 5, 3^1 % 5, 3^2 % 5, 3^3 % 5] = [1, 3, 4, 2] := by
  decide +kernel
theorem log4_value : 8553 % 59049 = 8553 := by decide +kernel
theorem toy_equation : (8553 - 3 * 8553) % 59049 = 41943 := by
  decide +kernel
theorem log16_eq_two_log4 : 17106 = (2 * 8553) % 59049 := by decide +kernel
theorem uniqueness_80_unit : (80 * 52406) % 59049 = 1 := by decide +kernel
theorem mutation_rhs_plus1 : (8553 - 3 * 8553) % 59049 ≠ 41944 := by
  decide +kernel
theorem mutation_solution_plus1 :
    ((8553 + 1) - 3 * (8553 + 1)) % 59049 ≠ 41943 := by decide +kernel
theorem promotions_zero : (0 : Nat) = 0 := by decide +kernel

#print axioms orbit_exponents
#print axioms log4_value
#print axioms toy_equation
#print axioms log16_eq_two_log4
#print axioms uniqueness_80_unit
#print axioms mutation_rhs_plus1
#print axioms mutation_solution_plus1
#print axioms promotions_zero

end Lane1273Coleman
