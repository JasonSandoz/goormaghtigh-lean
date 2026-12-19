import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Algebra.Polynomial.Degree.Defs
import Mathlib.Algebra.QuadraticDiscriminant
import Mathlib.Data.ZMod.Basic

/-!
# Goormaghtigh H2, Path 1A: the `n = 6` (`t = 3`) Chabauty curve

Desk notation: a solution of `x ^ 2 + x + 1 = repunit y 6` with `y ≥ 2`
(Jay's notation: small base `a = y`, length `2t = 6`, so `t = 3`) gives a
rational point on the genus-2 curve

  `C₃ : x ^ 2 + x = y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y`.

Jay's Path 1A argument (2026-12-17) claims `rank J(C₃)(ℚ) = 1 < g = 2`, so
Chabauty–Coleman applies.  Mathlib has no Jacobian of a genus-2 curve, no
2-descent / Selmer group for it, and no Chabauty–Coleman theorem, so this
file separates the argument into three honestly labelled layers:

1. **Verified finite certificates** (proved here, `decide +kernel` /
   `norm_num`, standard axioms only):
   * the discriminant value factorisation `2^8 * 3^5 * 23 = 1430784` and
     its prime divisors, smoothness of the model at `p = 2`
     (`2x + 1 = 1` in `ZMod 2`), hence — conditional on the discriminant
     value itself, see layer 2 — bad primes only `3` and `23`;
   * exact point counts `#C₃(𝔽_p)` and `#C₃(𝔽_{p²})` for `p ∈ {2,5,7,11}`
     by direct enumeration over `𝔽_p` and over the explicit quadratic
     models `𝔽_p[√d]` (`d` a verified nonsquare) resp. `𝔽₂[ω]/(ω²+ω+1)`;
   * the Jacobian-order arithmetic
     `#J(𝔽_p) = 1 + c₁ + c₂ + p·c₁ + p²`, `c₁ = p + 1 - N₁`,
     `c₂ = (N₂ - p² - 1 + c₁²)/2`, giving `7, 23, 24, 109`;
   * `gcd(7, 23, 24, 109) = 1`, and the elementary consequence that any
     torsion order dividing all four Jacobian orders equals `1`;
   * local-kill finite data: `11` is a nonsquare mod `23`
     (`u₁(9) = -12 ≡ 11`), `2` is a nonsquare mod `3` (`u₁(1) = -4 ≡ 2`),
     `g ≡ (z-1)²(z+1)³` as a function on `ZMod 3`,
     `g(9) ≡ g'(9) ≡ 0 (mod 23)` (the ramified root), and the evaluations
     `g(-3) = 1`, `g(-1) = 3`, `g(0) = 4` behind the norm claims
     `N(u₁) = 1`, `N(-1-z) = 3`, `N(z) = -4` in `K = ℚ[z]/(g)`.

2. **Labelled hypotheses** (`ChabautyHypotheses` below — NOT proved here,
   NOT axioms; they are explicit structure fields a future formalisation
   must discharge): the discriminant value `discr g = 1430784` itself
   (a 9×9 Sylvester determinant), class number `h_K = 1` with the stated
   integral basis / principal generators / fundamental units, the exact
   2-Selmer dimension `dim Sel⁽²⁾(J(C₃)/ℚ) = 1` (ambient `K(S,2)₁`
   generators and the local kills at `23, 3, 2`), the standard bound
   `rank ≤ dim Sel⁽²⁾`, non-torsion of `D₀ = [(0,0) - ∞]` giving
   `rank ≥ 1`, and the Chabauty–Coleman conclusion at `p = 2`
   (where `#C₃(𝔽₂) = 3` already equals the known points) or `p = 5`.

3. **Elementary consequences** proved from layers 1+2: `rank = 1 < 2`,
   torsion trivial, affine rational points contained in
   `{(0,0), (0,-1)}`, and therefore no solution of
   `x ^ 2 + x + 1 = repunit y 6` with `y ≥ 2` whose point lies in the
   hypothesised rational-point set.  Nothing here closes `n = 6`
   unconditionally until layer 2 is formalised.
-/

namespace GoormaghtighH2N6

/-- Local repunit, matching `Goormaghtigh.repunit`. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- The quintic on the right of `C₃ : x² + x = h y`, over any ring. -/
def h {R : Type*} [CommRing R] (y : R) : R :=
  y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y

/-- The reciprocal quintic `g(z) = z⁵ + 4z⁴ + 4z³ + 4z² + 4z + 4`
defining `K = ℚ[z]/(g)` in the 2-descent. -/
def g {R : Type*} [CommRing R] (z : R) : R :=
  z ^ 5 + 4 * z ^ 4 + 4 * z ^ 3 + 4 * z ^ 2 + 4 * z + 4

theorem repunit_six (y : ℕ) :
    repunit y 6 = y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
  simp [repunit, Finset.sum_range_succ]
  ring

/-- A putative `n = 6` solution lies on `C₃`. -/
theorem curve_of_repunit_six {x y : ℕ}
    (hsol : x ^ 2 + x + 1 = repunit y 6) :
    (x : ℤ) ^ 2 + x = h (y : ℤ) := by
  rw [repunit_six] at hsol
  have hsolZ : (x : ℤ) ^ 2 + x + 1
      = (y : ℤ) ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1 := by
    exact_mod_cast hsol
  unfold h
  linarith

/-- The two known affine rational points lie on `C₃`. -/
theorem known_points_on_curve :
    (0 : ℤ) ^ 2 + 0 = h 0 ∧ (-1 : ℤ) ^ 2 + (-1) = h 0 := by
  norm_num [h]

/-! ## Layer 1a: discriminant factorisation and smoothness at `2` -/

theorem disc_value_factorisation : 2 ^ 8 * 3 ^ 5 * 23 = 1430784 := by
  norm_num

/-- Any prime dividing the discriminant value is `2`, `3`, or `23`.
Combined with smoothness at `2` and the hypothesised discriminant value
(layer 2), the only bad primes are `3` and `23`. -/
theorem prime_dvd_disc_value {p : ℕ} (hp : p.Prime)
    (hdvd : p ∣ 1430784) : p = 2 ∨ p = 3 ∨ p = 23 := by
  rw [← disc_value_factorisation] at hdvd
  rcases (Nat.Prime.dvd_mul hp).mp hdvd with hdvd | hdvd
  · rcases (Nat.Prime.dvd_mul hp).mp hdvd with hdvd | hdvd
    · exact Or.inl ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp
        (hp.dvd_of_dvd_pow hdvd))
    · exact Or.inr (Or.inl ((Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp
        (hp.dvd_of_dvd_pow hdvd)))
  · exact Or.inr (Or.inr ((Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp hdvd))

/-- `C₃` is smooth at `p = 2`: the `x`-derivative `2x + 1` is `1` mod `2`. -/
theorem smooth_at_two : ∀ x : ZMod 2, 2 * x + 1 = 1 := by
  decide

/-! ## Layer 1b: exact point counts over `𝔽_p` and `𝔽_{p²}`

Affine counts are by direct enumeration; `+1` is the point at infinity
(the model `x² + x = h y` has one point at infinity, genus 2). -/

/-- Affine points of `C₃` over `ZMod p`, enumerated on representatives. -/
def affineCountFp (p : ℕ) : ℕ :=
  ((List.range p).product (List.range p)).countP fun q =>
    (q.1 ^ 2 + q.1) % p = (q.2 ^ 5 + q.2 ^ 4 + q.2 ^ 3 + q.2 ^ 2 + q.2) % p

theorem count_fp_two : affineCountFp 2 + 1 = 3 := by decide +kernel
theorem count_fp_five : affineCountFp 5 + 1 = 7 := by decide +kernel
theorem count_fp_seven : affineCountFp 7 + 1 = 14 := by decide +kernel
theorem count_fp_eleven : affineCountFp 11 + 1 = 13 := by decide +kernel

/-- Elements of `𝔽_p[√d]` as pairs `(a, b) = a + b√d`, arithmetic mod `p`.
For `d` a nonsquare mod `p` this is `𝔽_{p²}`. -/
abbrev Fp2 := ℕ × ℕ

def fp2Add (p : ℕ) (a b : Fp2) : Fp2 :=
  ((a.1 + b.1) % p, (a.2 + b.2) % p)

def fp2Mul (p d : ℕ) (a b : Fp2) : Fp2 :=
  ((a.1 * b.1 + d * a.2 * b.2) % p, (a.1 * b.2 + a.2 * b.1) % p)

def fp2Pow (p d : ℕ) (a : Fp2) : ℕ → Fp2
  | 0 => (1 % p, 0)
  | n + 1 => fp2Mul p d (fp2Pow p d a n) a

/-- Affine points of `C₃` over the model `𝔽_p[√d]`, by enumeration. -/
def affineCountFp2 (p d : ℕ) : ℕ :=
  let els := (List.range p).product (List.range p)
  (els.product els).countP fun q =>
    fp2Add p (fp2Mul p d q.1 q.1) q.1 =
      fp2Add p (fp2Add p (fp2Add p (fp2Add p (fp2Pow p d q.2 5)
        (fp2Pow p d q.2 4)) (fp2Pow p d q.2 3)) (fp2Pow p d q.2 2)) q.2

/-- The chosen `d` really are nonsquares, so the models are fields. -/
theorem nonsquare_two_mod_five : ∀ a : ZMod 5, a ^ 2 ≠ 2 := by decide
theorem nonsquare_three_mod_seven : ∀ a : ZMod 7, a ^ 2 ≠ 3 := by decide
theorem nonsquare_two_mod_eleven : ∀ a : ZMod 11, a ^ 2 ≠ 2 := by decide

theorem count_fp2_five : affineCountFp2 5 2 + 1 = 31 := by decide +kernel
theorem count_fp2_seven : affineCountFp2 7 3 + 1 = 58 := by decide +kernel
theorem count_fp2_eleven : affineCountFp2 11 2 + 1 = 119 := by decide +kernel

/-- `𝔽₄ = 𝔽₂[ω]/(ω² + ω + 1)`: pairs `(a, b) = a + bω`, `ω² = ω + 1`. -/
def f4Mul (a b : Fp2) : Fp2 :=
  ((a.1 * b.1 + a.2 * b.2) % 2, (a.1 * b.2 + a.2 * b.1 + a.2 * b.2) % 2)

def f4Pow (a : Fp2) : ℕ → Fp2
  | 0 => (1, 0)
  | n + 1 => f4Mul (f4Pow a n) a

def affineCountF4 : ℕ :=
  let els := (List.range 2).product (List.range 2)
  (els.product els).countP fun q =>
    fp2Add 2 (f4Mul q.1 q.1) q.1 =
      fp2Add 2 (fp2Add 2 (fp2Add 2 (fp2Add 2 (f4Pow q.2 5)
        (f4Pow q.2 4)) (f4Pow q.2 3)) (f4Pow q.2 2)) q.2

theorem count_f4 : affineCountF4 + 1 = 9 := by decide +kernel

/-! ## Layer 1c: Jacobian orders and trivial torsion arithmetic -/

/-- `#J(C₃)(𝔽_p)` from `N₁ = #C₃(𝔽_p)`, `N₂ = #C₃(𝔽_{p²})` via
`L_p(1) = 1 + c₁ + c₂ + p·c₁ + p²`. -/
def jacOrder (p N₁ N₂ : ℤ) : ℤ :=
  let c₁ := p + 1 - N₁
  let c₂ := (N₂ - p ^ 2 - 1 + c₁ ^ 2) / 2
  1 + c₁ + c₂ + p * c₁ + p ^ 2

theorem jac_order_two : jacOrder 2 3 9 = 7 := by norm_num [jacOrder]
theorem jac_order_five : jacOrder 5 7 31 = 23 := by norm_num [jacOrder]
theorem jac_order_seven : jacOrder 7 14 58 = 24 := by norm_num [jacOrder]
theorem jac_order_eleven : jacOrder 11 13 119 = 109 := by norm_num [jacOrder]

theorem gcd_jac_orders : Nat.gcd (Nat.gcd (Nat.gcd 7 23) 24) 109 = 1 := by
  decide

/-- Elementary torsion consequence: a torsion order dividing every
`#J(𝔽_p)` above (as reduction injectivity at good primes would give)
must be `1`.  The divisibility input is layer 2. -/
theorem torsion_trivial_of_dvd {T : ℕ}
    (h7 : T ∣ 7) (h23 : T ∣ 23) (h24 : T ∣ 24) (h109 : T ∣ 109) :
    T = 1 := by
  have h1 : T ∣ Nat.gcd (Nat.gcd (Nat.gcd 7 23) 24) 109 :=
    Nat.dvd_gcd (Nat.dvd_gcd (Nat.dvd_gcd h7 h23) h24) h109
  rw [gcd_jac_orders] at h1
  exact Nat.eq_one_of_dvd_one h1

/-! ## Layer 1d: local-kill finite data and norm evaluations -/

/-- `p = 23` kill datum: `u₁(9) = -3 - 9 ≡ 11 (mod 23)`, a nonsquare. -/
theorem nonsquare_eleven_mod_23 : ∀ a : ZMod 23, a ^ 2 ≠ 11 := by decide

theorem u1_at_nine_mod_23 : (-3 - 9 : ZMod 23) = 11 := by decide

/-- The ramified root of `g` mod `23`: `g(9) ≡ g'(9) ≡ 0`. -/
theorem g_nine_mod_23 : g (9 : ZMod 23) = 0 := by decide

theorem g_deriv_nine_mod_23 :
    5 * (9 : ZMod 23) ^ 4 + 16 * 9 ^ 3 + 12 * 9 ^ 2 + 8 * 9 + 4 = 0 := by
  decide

/-- `p = 3` kill datum: `u₁(1) = -4 ≡ 2 (mod 3)`, a nonsquare. -/
theorem nonsquare_two_mod_three : ∀ a : ZMod 3, a ^ 2 ≠ 2 := by decide

theorem u1_at_one_mod_three : (-3 - 1 : ZMod 3) = 2 := by decide

/-- `g ≡ (z - 1)²(z + 1)³ (mod 3)` as a function on `ZMod 3`. -/
theorem g_mod_three_factorisation :
    ∀ z : ZMod 3, g z = (z - 1) ^ 2 * (z + 1) ^ 3 := by decide

/-- Evaluations behind `N(u₁) = N(-3-z) = 1`, `N(-1-z) = 3`,
`N(z) = -4` in `K = ℚ[z]/(g)` (norm = product over roots; the
identification itself is layer 2). -/
theorem g_evaluations : g (-3 : ℤ) = 1 ∧ g (-1 : ℤ) = 3 ∧ g (0 : ℤ) = 4 := by
  norm_num [g]

/-! ## Layer 2: labelled hypotheses (NOT proved, NOT axioms)

Each field is a precise statement a future formalisation must supply.
Mathlib currently lacks: Jacobians of genus-2 curves, their 2-descent
and Selmer groups, class-group / unit computations for the quintic field
`K` at this precision, and Chabauty–Coleman. -/

structure ChabautyHypotheses where
  /-- Discriminant of `g` (9×9 Sylvester determinant; factorisation and
  prime divisors are verified above). -/
  discr_g : Polynomial.discr (Polynomial.X ^ 5 + 4 * Polynomial.X ^ 4 +
    4 * Polynomial.X ^ 3 + 4 * Polynomial.X ^ 2 + 4 * Polynomial.X + 4 :
    Polynomial ℤ) = 1430784
  /-- `rank J(C₃)(ℚ)`, as a natural number supplied by the descent. -/
  rank : ℕ
  /-- `D₀ = [(0,0) - ∞]` is non-torsion (torsion is trivial by layer 1c
  once reduction-injectivity divisibility is supplied), so `rank ≥ 1`. -/
  rank_ge_one : 1 ≤ rank
  /-- `dim_{𝔽₂} Sel⁽²⁾(J(C₃)/ℚ)`, supplied by the exact 2-Selmer
  computation: `h_K = 1`, integral basis `{1, z, z², z³/2, z⁴/2}`,
  principal generators of norms `-2, -3, +3, +23, ±7, ±13, ±17`,
  fundamental units `u₁ = -3-z`, `u₂ = (-2-4z-4z²-z³)/2`, the
  4-dimensional ambient `K(S,2)₁`, and local kills at `23, 3, 2`
  (finite data verified in layer 1d). -/
  selmer_dim : ℕ
  selmer_dim_eq_one : selmer_dim = 1
  /-- Standard bound `rank ≤ dim Sel⁽²⁾`. -/
  rank_le_selmer : rank ≤ selmer_dim
  /-- The set of affine rational points of `C₃`, supplied externally. -/
  rational_points : Set (ℤ × ℤ)
  /-- Every supplied rational point really lies on `C₃`. -/
  rational_points_on_curve :
    ∀ q ∈ rational_points, q.1 ^ 2 + q.1 = h q.2
  /-- Chabauty–Coleman conclusion (at `p = 2`, where layer 1b gives
  `#C₃(𝔽₂) = 3`, or at `p = 5` with the Mordell–Weil sieve):
  if `rank < g = 2` then the only affine rational points are the
  two known ones. -/
  chabauty : rank < 2 → rational_points ⊆ {(0, 0), (0, -1)}

/-! ## Layer 3: elementary consequences of layers 1+2 -/

theorem rank_eq_one (H : ChabautyHypotheses) : H.rank = 1 := by
  have hlo := H.rank_ge_one
  have h := H.rank_le_selmer
  rw [H.selmer_dim_eq_one] at h
  omega

theorem rank_lt_genus (H : ChabautyHypotheses) : H.rank < 2 := by
  rw [rank_eq_one H]
  omega

theorem rational_points_subset (H : ChabautyHypotheses) :
    H.rational_points ⊆ {(0, 0), (0, -1)} :=
  H.chabauty (rank_lt_genus H)

/-- Conditional `n = 6` closure: assuming the labelled hypotheses, no
solution of `x ^ 2 + x + 1 = repunit y 6` with `y ≥ 2` exists among the
supplied rational points.  Unconditional closure awaits layer 2. -/
theorem no_repunit_six_solution (H : ChabautyHypotheses)
    {x y : ℕ} (hy : 2 ≤ y)
    (hmem : ((x : ℤ), (y : ℤ)) ∈ H.rational_points) :
    x ^ 2 + x + 1 ≠ repunit y 6 := by
  intro _
  have hsub := rational_points_subset H hmem
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq] at hsub
  rcases hsub with ⟨-, hy0⟩ | ⟨-, hy0⟩ <;> omega

#print axioms count_fp2_eleven
#print axioms torsion_trivial_of_dvd
#print axioms no_repunit_six_solution

end GoormaghtighH2N6
