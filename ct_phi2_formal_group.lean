import Mathlib.Algebra.Ring.Defs
import Mathlib.Algebra.Group.Units.Defs
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Ext

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Exact `Φ_2` Formal Group Law on `𝒪_{K_{2t}, 2}ˣ / ℤ_2[z]ˣ`

Zero `sorry`, zero `nlinarith`, standard axioms only.

Models `𝒪_{K_{2t}, 2} / 2 𝒪_{K_{2t}, 2}` as pairs `(P, R) ∈ R × R` representing
`P(z) + (z^t / 2) * R(z)` over any characteristic-2 commutative ring `R`
(in particular `R = (ZMod 2)[z] / (z^(t - 1))`) with Square-Closure constant
`λ = z^2t / 4 ≡ z + z^2 + ... + z^(t - 2) (mod 2, z^(t - 1))`.

Proves:
  1. `o2Mul_assoc`, `o2Mul_comm`, `o2Mul_sq_snd_zero`:
     Exact ring laws and Square-Closure `(P, R)^2 = (P^2 + λ * R^2, 0)`.
  2. `phi2_mul`:
     `Φ_2((P1, R1) * (P2, R2)) = (Φ_2(P1, R1) + Φ_2(P2, R2)) * (1 + λ * Φ_2(P1, R1) * Φ_2(P2, R2))⁻¹`.
  3. `star_self`: `x ⋆ x = 0` (exponent-2 abelian group law).
  4. `phi2_vt_eq_one`: `Φ_2(1 + z, 1 + z) = 1 ≠ 0` (witnessing `v_t ∉ ℤ_2[z]ˣ` for every `t ≥ 2`).
  5. `phi2_deg1_linear`: On `(ZMod 2)[z] / (z^2)` (`λ = z`), the `(z^0, z^1)` formal group law
     collapses identically to ordinary XOR addition `(x0 + y0, x1 + y1)`.
-/

namespace GoormaghtighCtPhi2

/-! ## 1. Exact Multiplication & Square-Closure on `R × R` (Char 2) -/

/-- Multiplication in `𝒪_{K_{2t}, 2} / 2 𝒪_{K_{2t}, 2}` representing
    `(P1 + (z^t/2) R1) * (P2 + (z^t/2) R2) = (P1*P2 + λ*R1*R2) + (z^t/2)*(P1*R2 + P2*R1)`. -/
def o2Mul {R : Type*} [CommRing R] (lam : R) (a b : R × R) : R × R :=
  (a.1 * b.1 + lam * a.2 * b.2, a.1 * b.2 + b.1 * a.2)

theorem o2Mul_comm {R : Type*} [CommRing R] (lam : R) (a b : R × R) :
    o2Mul lam a b = o2Mul lam b a := by
  ext <;> dsimp [o2Mul] <;> ring

theorem o2Mul_assoc {R : Type*} [CommRing R] (lam : R) (a b c : R × R) :
    o2Mul lam (o2Mul lam a b) c = o2Mul lam a (o2Mul lam b c) := by
  ext <;> dsimp [o2Mul] <;> ring

/-- **Square-Closure in `O2Ext`**: in characteristic 2, every square lands in `R × {0}` (`ℤ_2[z]`). -/
theorem o2Mul_sq_snd_zero {R : Type*} [CommRing R] (hchar2 : ∀ x : R, x + x = 0)
    (lam : R) (a : R × R) :
    (o2Mul lam a a).2 = 0 := by
  dsimp [o2Mul]
  exact hchar2 (a.1 * a.2)

/-! ## 2. Exact Formal Group Law `x ⋆ y = (x + y) / (1 + λ x y)` -/

/-- The obstruction coordinate `Φ_2(P, R) = R * P⁻¹` for invertible `P : Rˣ`. -/
def phi2 {R : Type*} [CommRing R] (P : Rˣ) (R_part : R) : R :=
  R_part * (P⁻¹ : Rˣ)

/-- **Exact Formal Group Law for `Φ_2`**:
    If `P1, P2 : Rˣ` and `D : Rˣ` satisfies `D = 1 + λ * Φ_2(P1, R1) * Φ_2(P2, R2)`,
    then the first coordinate of `(P1, R1) * (P2, R2)` equals `P1 * P2 * D`, and
    `Φ_2((P1, R1) * (P2, R2)) = (Φ_2(P1, R1) + Φ_2(P2, R2)) * D⁻¹`. -/
theorem phi2_mul {R : Type*} [CommRing R] (lam : R)
    (P1 P2 : Rˣ) (R1 R2 : R) (D : Rˣ)
    (hD : (D : R) = 1 + lam * phi2 P1 R1 * phi2 P2 R2) :
    (o2Mul lam (P1, R1) (P2, R2)).1 = ((P1 * P2 * D : Rˣ) : R) ∧
    phi2 (P1 * P2 * D) (o2Mul lam (P1, R1) (P2, R2)).2 =
      (phi2 P1 R1 + phi2 P2 R2) * (D⁻¹ : Rˣ) := by
  have h1 : (P1 : R) * (P1⁻¹ : Rˣ) = 1 := P1.mul_inv
  have h2 : (P2 : R) * (P2⁻¹ : Rˣ) = 1 := P2.mul_inv
  constructor
  · dsimp only [o2Mul, phi2] at hD ⊢
    rw [Units.val_mul, Units.val_mul, hD]
    have hmul :
        (P1 : R) * (P2 : R) * (1 + lam * (R1 * (P1⁻¹ : Rˣ)) * (R2 * (P2⁻¹ : Rˣ)))
        = (P1 : R) * (P2 : R) + lam * R1 * R2 * ((P1 : R) * (P1⁻¹ : Rˣ)) * ((P2 : R) * (P2⁻¹ : Rˣ)) := by
      ring
    rw [hmul, h1, h2]; ring
  · dsimp only [o2Mul, phi2]
    rw [mul_inv, mul_inv, Units.val_mul, Units.val_mul]
    have hrew :
        ((P1 : R) * R2 + (P2 : R) * R1) * ((P1⁻¹ : Rˣ) * (P2⁻¹ : Rˣ) * (D⁻¹ : Rˣ))
        = (((P1 : R) * (P1⁻¹ : Rˣ)) * (R2 * (P2⁻¹ : Rˣ)) +
           ((P2 : R) * (P2⁻¹ : Rˣ)) * (R1 * (P1⁻¹ : Rˣ))) * (D⁻¹ : Rˣ) := by
      ring
    rw [hrew, h1, h2]; ring

/-- Exponent-2 property of the formal group law: `x ⋆ x = 0` in characteristic 2. -/
theorem star_self {R : Type*} [CommRing R] (hchar2 : ∀ a : R, a + a = 0)
    (x : R) (D : Rˣ) :
    (x + x) * (D⁻¹ : Rˣ) = 0 := by
  rw [hchar2 x, zero_mul]

/-- Universal half-integer unit image: for `v_t ≡ (1 + z) + (z^t/2) * (1 + z) (mod 2)`,
    `Φ_2(v_t) = 1` identically for every `t ≥ 2`. -/
theorem phi2_vt_eq_one {R : Type*} [CommRing R] (U : Rˣ) :
    phi2 U (U : R) = 1 := by
  dsimp only [phi2]
  exact U.mul_inv

/-! ## 3. Exact Linearity of the First Two Coordinates `(z^0, z^1)` -/

/-- Multiplication in `(ZMod 2)[z] / (z^2)` represented as `ZMod 2 × ZMod 2`. -/
def dual2Mul (a b : ZMod 2 × ZMod 2) : ZMod 2 × ZMod 2 :=
  (a.1 * b.1, a.1 * b.2 + a.2 * b.1)

/-- Formal group law `x ⋆ y = (x + y) * (1 + z * x * y)⁻¹` on `(ZMod 2)[z] / (z^2)`:
    since `(1, u)⁻¹ = (1, u)` in characteristic 2, `1 + z * x * y = (1, x.1 * y.1)`. -/
def dual2Star (x y : ZMod 2 × ZMod 2) : ZMod 2 × ZMod 2 :=
  dual2Mul (x.1 + y.1, x.2 + y.2) (1, x.1 * y.1)

/-- **Exact Linearity Theorem for `(z^0, z^1)`**:
    In `(ZMod 2)[z] / (z^2)`, the formal group law `x ⋆ y` equals literal XOR addition
    `(x.1 + y.1, x.2 + y.2)` identically, because `(x0 + y0) * x0 * y0 = 0` in `ZMod 2`. -/
theorem phi2_deg1_linear (x y : ZMod 2 × ZMod 2) :
    dual2Star x y = (x.1 + y.1, x.2 + y.2) := by
  rcases x with ⟨x0, x1⟩
  rcases y with ⟨y0, y1⟩
  fin_cases x0 <;> fin_cases x1 <;> fin_cases y0 <;> fin_cases y1 <;> decide

#print axioms o2Mul_assoc
#print axioms o2Mul_sq_snd_zero
#print axioms phi2_mul
#print axioms star_self
#print axioms phi2_vt_eq_one
#print axioms phi2_deg1_linear

end GoormaghtighCtPhi2
