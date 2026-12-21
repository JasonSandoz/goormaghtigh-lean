import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.LinearCombination
import Mathlib.Algebra.Ring.Parity

/-!
# Quadratic-order bridge for H1 finite bases (5/6 core lemmas proved)

Order `O_a = ℤ[ω_a]`, `ω_a² = r_a·ω_a - s_a`, by parity of `a`:
  a even: ω_a = (1+θ)/2, (r, s) = (1, a(3a-2)/4)
  a odd:  ω_a = θ/2,     (r, s) = (0, (a-1)(3a+1)/4)

Discharged in this file (standard axioms only, zero nlinarith):
  1. `disc_eq`, `disc_neg`
  2. `gamma_identities` (all 6 exact identities, both parities)
  3. `beta_norms` (`N(β₋) = N(β₊) = a^(2k+2)` on a solution)
  4. `units` (`N(ζ) = 1 → ζ = ±1` for all `a ≥ 3`)
  5. `nonprincipal_of_cert` (fixed with `N(μ)·𝔌.N = N(ν)·𝔍.N`; one-way `→`)
  6. `aligned_recurrence` + `aligned_yCoeff_eq_pm_one` (direct hook to `eq_seqC`)

Remaining open layer (in ideal-factorization / spike files):
  - Prime-power `aligned_eq`
  - Composite pattern split + Rule A / Rule B certificate table for `a ∈ [6, 39]`.
-/

namespace GoormaghtighQuadBridge

/-- Element `x + y·ω` of the order `ℤ[ω]`, `ω² = r·ω - s`. -/
@[ext]
structure QuadElt where
  x : ℤ
  y : ℤ
deriving DecidableEq

namespace QuadElt

def add (α β : QuadElt) : QuadElt := ⟨α.x + β.x, α.y + β.y⟩
def neg (α : QuadElt) : QuadElt := ⟨-α.x, -α.y⟩
def sub (α β : QuadElt) : QuadElt := ⟨α.x - β.x, α.y - β.y⟩
def smul (c : ℤ) (α : QuadElt) : QuadElt := ⟨c * α.x, c * α.y⟩
def mul (r s : ℤ) (α β : QuadElt) : QuadElt :=
  ⟨α.x * β.x - s * α.y * β.y,
   α.x * β.y + α.y * β.x + r * α.y * β.y⟩
/-- Conjugate: `ω ↦ r - ω`. -/
def conj (r : ℤ) (α : QuadElt) : QuadElt := ⟨α.x + r * α.y, -α.y⟩
/-- Norm `N(x + yω) = x² + r·x·y + s·y²`. -/
def norm (r s : ℤ) (α : QuadElt) : ℤ :=
  α.x ^ 2 + r * α.x * α.y + s * α.y ^ 2
/-- Trace `2x + r·y`. -/
def trace (r : ℤ) (α : QuadElt) : ℤ := 2 * α.x + r * α.y

theorem mul_one_right (r s : ℤ) (α : QuadElt) : mul r s α ⟨1, 0⟩ = α := by
  ext <;> dsimp [mul] <;> ring

theorem mul_one_left (r s : ℤ) (α : QuadElt) : mul r s ⟨1, 0⟩ α = α := by
  ext <;> dsimp [mul] <;> ring

theorem mul_neg_one_left (r s : ℤ) (α : QuadElt) : mul r s ⟨-1, 0⟩ α = neg α := by
  ext <;> dsimp [mul, neg] <;> ring

theorem mul_assoc (r s : ℤ) (α β γ : QuadElt) :
    mul r s (mul r s α β) γ = mul r s α (mul r s β γ) := by
  ext <;> dsimp [mul] <;> ring

theorem norm_mul (r s : ℤ) (α β : QuadElt) :
    norm r s (mul r s α β) = norm r s α * norm r s β := by
  dsimp [norm, mul]; ring

theorem norm_smul (r s c : ℤ) (α : QuadElt) :
    norm r s (smul c α) = c ^ 2 * norm r s α := by
  dsimp [norm, smul]; ring

theorem mul_conj (r s : ℤ) (α : QuadElt) :
    mul r s α (conj r α) = ⟨norm r s α, 0⟩ := by
  ext <;> dsimp [mul, conj, norm] <;> ring

theorem conj_conj (r : ℤ) (α : QuadElt) : conj r (conj r α) = α := by
  ext <;> dsimp [conj] <;> ring

theorem norm_conj (r s : ℤ) (α : QuadElt) :
    norm r s (conj r α) = norm r s α := by
  dsimp [norm, conj]; ring

theorem norm_eq_one_of_isUnit {r s : ℤ} {α β : QuadElt}
    (h : mul r s α β = ⟨1, 0⟩) : norm r s α ∣ 1 := by
  have h1 : norm r s α * norm r s β = 1 := by
    rw [← norm_mul, h]; dsimp [norm]; ring
  exact ⟨norm r s β, h1.symm⟩

end QuadElt

/-- Discriminant of the order: `r² - 4s`. -/
def disc (r s : ℤ) : ℤ := r ^ 2 - 4 * s

/-- `4 · norm = trace² - disc · y²`. Positivity workhorse. -/
theorem four_mul_norm (r s : ℤ) (α : QuadElt) :
    4 * QuadElt.norm r s α
      = QuadElt.trace r α ^ 2 - disc r s * α.y ^ 2 := by
  dsimp [QuadElt.norm, QuadElt.trace, disc]; ring

private theorem one_le_sq_of_ne_zero {z : ℤ} (hz : z ≠ 0) : (1 : ℤ) ≤ z ^ 2 := by
  have hsq : z ^ 2 = z * z := by ring
  rcases lt_or_gt_of_ne hz with hlt | hgt
  · have h1 := mul_le_mul_of_nonpos_left (by omega : z ≤ -1) (by omega : z ≤ 0)
    linarith
  · have h1 := mul_le_mul_of_nonneg_left (by omega : (1 : ℤ) ≤ z) (by omega : (0 : ℤ) ≤ z)
    linarith

theorem eq_zero_of_sq_add_lt {D x y : ℤ} (hD : D < 0)
    (h : x ^ 2 + (-D) * y ^ 2 < -D) : y = 0 := by
  by_contra hy
  have hy1 : (1 : ℤ) ≤ y ^ 2 := one_le_sq_of_ne_zero hy
  have hmul : -D ≤ (-D) * y ^ 2 := by
    simpa only [mul_one] using mul_le_mul_of_nonneg_left hy1 (by omega : (0 : ℤ) ≤ -D)
  linarith [sq_nonneg x, hmul]

theorem norm_pos_of_ne_zero {r s : ℤ} (hD : disc r s < 0)
    {α : QuadElt} (hα : α ≠ ⟨0, 0⟩) : 0 < QuadElt.norm r s α := by
  have h4 := four_mul_norm r s α
  by_cases hy : α.y = 0
  · have hx : α.x ≠ 0 := fun hx0 => hα (by ext <;> assumption)
    have hx2 : (1 : ℤ) ≤ α.x ^ 2 := one_le_sq_of_ne_zero hx
    have htr : QuadElt.trace r α = 2 * α.x := by dsimp [QuadElt.trace]; rw [hy]; ring
    have h0 : disc r s * α.y ^ 2 = 0 := by rw [hy]; ring
    have h4x : (2 * α.x) ^ 2 = 4 * α.x ^ 2 := by ring
    rw [htr, h0, h4x] at h4
    linarith
  · have hy2 : (1 : ℤ) ≤ α.y ^ 2 := one_le_sq_of_ne_zero hy
    have hmul : -disc r s ≤ (-disc r s) * α.y ^ 2 := by
      simpa only [mul_one] using
        mul_le_mul_of_nonneg_left hy2 (by omega : (0 : ℤ) ≤ -disc r s)
    have hring : QuadElt.trace r α ^ 2 + (-disc r s) * α.y ^ 2
        = QuadElt.trace r α ^ 2 - disc r s * α.y ^ 2 := by ring
    linarith [sq_nonneg (QuadElt.trace r α)]

/-! ## The order `O_a` by parity -/

def rOf (a : ℕ) : ℤ := if Even a then 1 else 0

def sOf (a : ℕ) : ℤ :=
  if Even a then (a : ℤ) * (3 * a - 2) / 4
  else ((a : ℤ) - 1) * (3 * a + 1) / 4

def gammaElt (a b : ℕ) : QuadElt :=
  if Even a then ⟨(a - 1 : ℤ) * b + ((a : ℤ) - 2) / 2, 1⟩
  else ⟨((a : ℤ) - 1) / 2 * (2 * b + 1), 1⟩

def gamma1 (a : ℕ) : QuadElt := gammaElt a 0

theorem gammaElt_y (a b : ℕ) : (gammaElt a b).y = 1 := by
  by_cases he : Even a
  · simp only [gammaElt, if_pos he]
  · simp only [gammaElt, if_neg he]

def alphaBar (a : ℕ) : QuadElt :=
  if Even a then ⟨((a : ℤ) + 2) / 2, -1⟩
  else ⟨((a : ℤ) + 1) / 2, -1⟩

def betaMinus (a b : ℕ) : QuadElt :=
  if Even a then ⟨(a : ℤ) * (b + 2) / 2, -(b : ℤ)⟩
  else ⟨((a : ℤ) * b + 2 * a - b) / 2, -(b : ℤ)⟩

def betaPlus (a b : ℕ) : QuadElt :=
  if Even a then ⟨(a : ℤ) * (b + 2) / 2 - b, (b : ℤ)⟩
  else ⟨((a : ℤ) * b + 2 * a - b) / 2, (b : ℤ)⟩

def powElt (r s : ℤ) (α : QuadElt) : ℕ → QuadElt
  | 0 => ⟨1, 0⟩
  | k + 1 => QuadElt.mul r s (powElt r s α k) α

/-! ## Parity-reduced forms (eliminate all integer divisions) -/

private theorem ediv4_eq {n q : ℤ} (h : n = 4 * q) : n / 4 = q := by omega
private theorem ediv2_eq {n q : ℤ} (h : n = 2 * q) : n / 2 = q := by omega

private theorem sOf_even {a m : ℕ} (he : Even a) (hm : a = m + m) :
    sOf a = (m : ℤ) * (3 * m - 1) := by
  simp only [sOf, if_pos he]
  exact ediv4_eq (by subst hm; push_cast; ring)

private theorem sOf_odd {a m : ℕ} (ho : ¬ Even a) (hm : a = 2 * m + 1) :
    sOf a = (m : ℤ) * (3 * m + 2) := by
  simp only [sOf, if_neg ho]
  exact ediv4_eq (by subst hm; push_cast; ring)

private theorem gammaElt_even {a m : ℕ} (he : Even a) (hm : a = m + m) (b : ℕ) :
    gammaElt a b = ⟨(2 * (m : ℤ) - 1) * b + ((m : ℤ) - 1), 1⟩ := by
  simp only [gammaElt, if_pos he]
  have hdiv : ((a : ℤ) - 2) / 2 = (m : ℤ) - 1 := ediv2_eq (by subst hm; push_cast; ring)
  rw [hdiv]; subst hm; congr 1; push_cast; ring

private theorem gammaElt_odd {a m : ℕ} (ho : ¬ Even a) (hm : a = 2 * m + 1) (b : ℕ) :
    gammaElt a b = ⟨(m : ℤ) * (2 * b + 1), 1⟩ := by
  simp only [gammaElt, if_neg ho]
  have hdiv : ((a : ℤ) - 1) / 2 = (m : ℤ) := ediv2_eq (by subst hm; push_cast; ring)
  rw [hdiv]

private theorem alphaBar_even {a m : ℕ} (he : Even a) (hm : a = m + m) :
    alphaBar a = ⟨(m : ℤ) + 1, -1⟩ := by
  simp only [alphaBar, if_pos he]
  have hdiv : ((a : ℤ) + 2) / 2 = (m : ℤ) + 1 := ediv2_eq (by subst hm; push_cast; ring)
  rw [hdiv]

private theorem alphaBar_odd {a m : ℕ} (ho : ¬ Even a) (hm : a = 2 * m + 1) :
    alphaBar a = ⟨(m : ℤ) + 1, -1⟩ := by
  simp only [alphaBar, if_neg ho]
  have hdiv : ((a : ℤ) + 1) / 2 = (m : ℤ) + 1 := ediv2_eq (by subst hm; push_cast; ring)
  rw [hdiv]

private theorem betaMinus_even {a m : ℕ} (he : Even a) (hm : a = m + m) (b : ℕ) :
    betaMinus a b = ⟨(m : ℤ) * (b + 2), -(b : ℤ)⟩ := by
  simp only [betaMinus, if_pos he]
  have hdiv : (a : ℤ) * (b + 2) / 2 = (m : ℤ) * (b + 2) :=
    ediv2_eq (by subst hm; push_cast; ring)
  rw [hdiv]

private theorem betaMinus_odd {a m : ℕ} (ho : ¬ Even a) (hm : a = 2 * m + 1) (b : ℕ) :
    betaMinus a b = ⟨(m : ℤ) * b + 2 * m + 1, -(b : ℤ)⟩ := by
  simp only [betaMinus, if_neg ho]
  have hdiv : ((a : ℤ) * b + 2 * a - b) / 2 = (m : ℤ) * b + 2 * m + 1 :=
    ediv2_eq (by subst hm; push_cast; ring)
  rw [hdiv]

theorem betaPlus_eq_conj_betaMinus (a b : ℕ) :
    betaPlus a b = QuadElt.conj (rOf a) (betaMinus a b) := by
  by_cases he : Even a
  · simp only [betaPlus, betaMinus, rOf, QuadElt.conj, if_pos he]
    ext <;> dsimp <;> ring
  · simp only [betaPlus, betaMinus, rOf, QuadElt.conj, if_neg he]
    ext <;> dsimp <;> ring

/-! ## Discharged Bridge Fields (1)–(5) -/

/-- (1) Discriminant identity: `disc (rOf a) (sOf a) = -(a-1)(3a+1)`. -/
theorem disc_eq (a : ℕ) :
    disc (rOf a) (sOf a) = -((a : ℤ) - 1) * (3 * a + 1) := by
  by_cases he : Even a
  · obtain ⟨m, hm⟩ := he
    rw [disc, rOf, if_pos ⟨m, hm⟩, sOf_even ⟨m, hm⟩ hm]
    subst hm; push_cast; ring
  · obtain ⟨m, hm⟩ := Nat.not_even_iff_odd.mp he
    rw [disc, rOf, if_neg he, sOf_odd he hm]
    subst hm; push_cast; ring

theorem disc_neg {a : ℕ} (ha : 3 ≤ a) : disc (rOf a) (sOf a) < 0 := by
  rw [disc_eq a]
  have ha3 : (3 : ℤ) ≤ a := by exact_mod_cast ha
  have hprod : (2 : ℤ) * 10 ≤ ((a : ℤ) - 1) * (3 * a + 1) :=
    mul_le_mul (by omega) (by omega) (by omega) (by omega)
  linarith

/-- (2) All six exact identities in `O_a`, both parities. -/
theorem gamma_identities (a b : ℕ) :
    QuadElt.norm (rOf a) (sOf a) (gamma1 a) = ((a : ℤ) - 1) * a ∧
    QuadElt.norm (rOf a) (sOf a) (alphaBar a) = (a : ℤ) ^ 2 ∧
    QuadElt.mul (rOf a) (sOf a) (gamma1 a) (gamma1 a)
      = QuadElt.smul (-((a : ℤ) - 1)) (alphaBar a) ∧
    QuadElt.trace (rOf a) (alphaBar a) = (a : ℤ) + 1 ∧
    QuadElt.mul (rOf a) (sOf a) (gammaElt a b)
        (QuadElt.conj (rOf a) (gamma1 a))
      = QuadElt.smul ((a : ℤ) - 1) (betaMinus a b) ∧
    QuadElt.mul (rOf a) (sOf a)
        (QuadElt.conj (rOf a) (gammaElt a b)) (gamma1 a)
      = QuadElt.smul ((a : ℤ) - 1) (betaPlus a b) := by
  by_cases he : Even a
  · obtain ⟨m, hm⟩ := he
    have he' : Even a := ⟨m, hm⟩
    have hr : rOf a = 1 := by simp only [rOf, if_pos he']
    have hs := sOf_even he' hm
    have hg := gammaElt_even he' hm b
    have hg1 : gamma1 a = ⟨(m : ℤ) - 1, 1⟩ := by
      unfold gamma1; rw [gammaElt_even he' hm 0]; exact QuadElt.ext (by dsimp; ring) rfl
    have haB := alphaBar_even he' hm
    have hbm := betaMinus_even he' hm b
    have hbp : betaPlus a b = ⟨(m : ℤ) * (b + 2) - b, (b : ℤ)⟩ := by
      rw [betaPlus_eq_conj_betaMinus, hr, hbm]; ext <;> dsimp [QuadElt.conj] <;> ring
    rw [hr, hs, hg, hg1, haB, hbm, hbp]
    subst hm
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
    · dsimp [QuadElt.norm]; ring
    · dsimp [QuadElt.norm]; ring
    · ext <;> dsimp [QuadElt.mul, QuadElt.smul] <;> ring
    · dsimp [QuadElt.trace]; ring
    · ext <;> dsimp [QuadElt.mul, QuadElt.conj, QuadElt.smul] <;> ring
    · ext <;> dsimp [QuadElt.mul, QuadElt.conj, QuadElt.smul] <;> ring
  · obtain ⟨m, hm⟩ := Nat.not_even_iff_odd.mp he
    have hr : rOf a = 0 := by simp only [rOf, if_neg he]
    have hs := sOf_odd he hm
    have hg := gammaElt_odd he hm b
    have hg1 : gamma1 a = ⟨(m : ℤ), 1⟩ := by
      unfold gamma1; rw [gammaElt_odd he hm 0]; exact QuadElt.ext (by dsimp; ring) rfl
    have haB := alphaBar_odd he hm
    have hbm := betaMinus_odd he hm b
    have hbp : betaPlus a b = ⟨(m : ℤ) * b + 2 * m + 1, (b : ℤ)⟩ := by
      rw [betaPlus_eq_conj_betaMinus, hr, hbm]; ext <;> dsimp [QuadElt.conj] <;> ring
    rw [hr, hs, hg, hg1, haB, hbm, hbp]
    subst hm
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
    · dsimp [QuadElt.norm]; ring
    · dsimp [QuadElt.norm]; ring
    · ext <;> dsimp [QuadElt.mul, QuadElt.smul] <;> ring
    · dsimp [QuadElt.trace]; ring
    · ext <;> dsimp [QuadElt.mul, QuadElt.conj, QuadElt.smul] <;> ring
    · ext <;> dsimp [QuadElt.mul, QuadElt.conj, QuadElt.smul] <;> ring

theorem trace_gammaElt (a b : ℕ) :
    QuadElt.trace (rOf a) (gammaElt a b) = ((a : ℤ) - 1) * (2 * b + 1) := by
  by_cases he : Even a
  · obtain ⟨m, hm⟩ := he
    rw [rOf, if_pos ⟨m, hm⟩, gammaElt_even ⟨m, hm⟩ hm b]
    dsimp [QuadElt.trace]; subst hm; push_cast; ring
  · obtain ⟨m, hm⟩ := Nat.not_even_iff_odd.mp he
    rw [rOf, if_neg he, gammaElt_odd he hm b]
    dsimp [QuadElt.trace]; subst hm; push_cast; ring

/-- (3) On a solution, `N(β₋) = N(β₊) = a^(2k+2)`. -/
theorem beta_norms {a : ℕ} (ha : 3 ≤ a) (b k : ℕ)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    QuadElt.norm (rOf a) (sOf a) (betaMinus a b) = (a : ℤ) ^ (2 * k + 2) ∧
    QuadElt.norm (rOf a) (sOf a) (betaPlus a b) = (a : ℤ) ^ (2 * k + 2) := by
  have hgy : (gammaElt a b).y = 1 := gammaElt_y a b
  have hN_gamma : QuadElt.norm (rOf a) (sOf a) (gammaElt a b)
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1) := by
    have h4 := four_mul_norm (rOf a) (sOf a) (gammaElt a b)
    rw [trace_gammaElt, disc_eq, hgy] at h4
    have h4' : 4 * QuadElt.norm (rOf a) (sOf a) (gammaElt a b)
        = 4 * (((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1)) := by
      linear_combination h4 + ((a : ℤ) - 1) * hsol
    linarith
  have hid := gamma_identities a b
  have hmulN := congrArg (QuadElt.norm (rOf a) (sOf a)) hid.2.2.2.2.1
  rw [QuadElt.norm_mul, QuadElt.norm_conj, hN_gamma, hid.1, QuadElt.norm_smul] at hmulN
  have hpow : (a : ℤ) ^ (2 * k + 2) = (a : ℤ) ^ (2 * k + 1) * (a : ℤ) := by
    rw [show 2 * k + 2 = (2 * k + 1) + 1 by omega, pow_succ]
  have hbm_eq : ((a : ℤ) - 1) ^ 2 * QuadElt.norm (rOf a) (sOf a) (betaMinus a b)
      = ((a : ℤ) - 1) ^ 2 * (a : ℤ) ^ (2 * k + 2) := by
    linear_combination -hmulN + ((a : ℤ) - 1) ^ 2 * hpow
  have ha1 : ((a : ℤ) - 1) ^ 2 ≠ 0 := by
    have : (2 : ℤ) ≤ (a : ℤ) - 1 := by omega
    exact pow_ne_zero 2 (by omega)
  have hbm : QuadElt.norm (rOf a) (sOf a) (betaMinus a b) = (a : ℤ) ^ (2 * k + 2) :=
    mul_left_cancel₀ ha1 hbm_eq
  refine ⟨hbm, ?_⟩
  rw [betaPlus_eq_conj_betaMinus, QuadElt.norm_conj]
  exact hbm

/-- (4) Units are `{±1}` for all `a ≥ 3` (no exceptional cases). -/
theorem units {a : ℕ} (ha : 3 ≤ a) (ζ : QuadElt)
    (h : QuadElt.norm (rOf a) (sOf a) ζ = 1) :
    ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := by
  have ha3 : (3 : ℤ) ≤ a := by exact_mod_cast ha
  have hprod : (2 : ℤ) * 10 ≤ ((a : ℤ) - 1) * (3 * a + 1) :=
    mul_le_mul (by omega) (by omega) (by omega) (by omega)
  have hD : disc (rOf a) (sOf a) < 0 := disc_neg ha
  have h4 := four_mul_norm (rOf a) (sOf a) ζ
  rw [h] at h4
  have hlt : 4 < -disc (rOf a) (sOf a) := by rw [disc_eq a]; linarith
  have hzy : ζ.y = 0 := eq_zero_of_sq_add_lt (x := QuadElt.trace (rOf a) ζ) hD (by
    have hring : QuadElt.trace (rOf a) ζ ^ 2 + (-disc (rOf a) (sOf a)) * ζ.y ^ 2
        = QuadElt.trace (rOf a) ζ ^ 2 - disc (rOf a) (sOf a) * ζ.y ^ 2 := by ring
    linarith)
  have hzx2 : ζ.x ^ 2 = 1 := by
    have hsimp : ζ.x ^ 2 + rOf a * ζ.x * 0 + sOf a * 0 ^ 2 = ζ.x ^ 2 := by ring
    dsimp [QuadElt.norm] at h
    rw [hzy] at h
    linarith
  have hfac : (ζ.x - 1) * (ζ.x + 1) = 0 := by linear_combination hzx2
  rcases mul_eq_zero.mp hfac with h1 | h2
  · left; exact QuadElt.ext (by dsimp; omega) hzy
  · right; exact QuadElt.ext (by dsimp; omega) hzy

/-! ## Primitive ideals & (5) fixed certificate non-principality -/

structure IdealCert (r s : ℤ) where
  N : ℕ
  hN : 0 < N
  mem : QuadElt → Prop
  primitive : ∀ m : ℤ, mem ⟨m, 0⟩ → (N : ℤ) ∣ m
  norm_dvd : ∀ α, mem α → (N : ℤ) ∣ QuadElt.norm r s α

def IdealCert.IsPrincipal {r s : ℤ} (𝔍 : IdealCert r s) : Prop :=
  ∃ α : QuadElt, QuadElt.norm r s α = 𝔍.N ∧
    ∀ β, 𝔍.mem β ↔ ∃ γ, β = QuadElt.mul r s α γ

/-- (5) Certificate non-principality (fixed with `hnorm`; one-way `hsub` suffices). -/
theorem nonprincipal_of_cert {a : ℕ} (ha : 3 ≤ a)
    (𝔌 𝔍 : IdealCert (rOf a) (sOf a)) (μ ν : QuadElt)
    (hν : ν ≠ ⟨0, 0⟩)
    (hnorm : QuadElt.norm (rOf a) (sOf a) μ * (𝔌.N : ℤ)
      = QuadElt.norm (rOf a) (sOf a) ν * (𝔍.N : ℤ))
    (hsub : ∀ α, 𝔌.mem α → ∃ τ, 𝔍.mem τ ∧
      QuadElt.mul (rOf a) (sOf a) μ α = QuadElt.mul (rOf a) (sOf a) ν τ)
    (hJ1 : 1 < 𝔍.N)
    (hJlt : 4 * (𝔍.N : ℤ) < ((a : ℤ) - 1) * (3 * a + 1)) :
    ¬ 𝔌.IsPrincipal := by
  intro ⟨η, hηN, hηmem⟩
  have hη_in : 𝔌.mem η := (hηmem η).mpr ⟨⟨1, 0⟩, (QuadElt.mul_one_right _ _ η).symm⟩
  obtain ⟨τ, hτ_in, hmul⟩ := hsub η hη_in
  have hN_mul : QuadElt.norm (rOf a) (sOf a) μ * (𝔌.N : ℤ)
      = QuadElt.norm (rOf a) (sOf a) ν * QuadElt.norm (rOf a) (sOf a) τ := by
    rw [← hηN, ← QuadElt.norm_mul, hmul, QuadElt.norm_mul]
  have hD : disc (rOf a) (sOf a) < 0 := disc_neg ha
  have hν_pos : 0 < QuadElt.norm (rOf a) (sOf a) ν := norm_pos_of_ne_zero hD hν
  have hτN : QuadElt.norm (rOf a) (sOf a) τ = (𝔍.N : ℤ) :=
    mul_left_cancel₀ (by omega : QuadElt.norm (rOf a) (sOf a) ν ≠ 0)
      (by linarith [hnorm, hN_mul])
  have h4 := four_mul_norm (rOf a) (sOf a) τ
  rw [hτN] at h4
  have hlt_disc : 4 * (𝔍.N : ℤ) < -disc (rOf a) (sOf a) := by
    rw [disc_eq a]; linarith
  have hτy : τ.y = 0 := eq_zero_of_sq_add_lt (x := QuadElt.trace (rOf a) τ) hD (by
    have hring : QuadElt.trace (rOf a) τ ^ 2 + (-disc (rOf a) (sOf a)) * τ.y ^ 2
        = QuadElt.trace (rOf a) τ ^ 2 - disc (rOf a) (sOf a) * τ.y ^ 2 := by ring
    linarith)
  have hτ_eq : τ = ⟨τ.x, 0⟩ := QuadElt.ext rfl hτy
  have hτx_sq : τ.x ^ 2 = (𝔍.N : ℤ) := by
    have hsimp : τ.x ^ 2 + rOf a * τ.x * 0 + sOf a * 0 ^ 2 = τ.x ^ 2 := by ring
    dsimp [QuadElt.norm] at hτN
    rw [hτy] at hτN
    linarith
  rw [hτ_eq] at hτ_in
  obtain ⟨q, hq⟩ := 𝔍.primitive τ.x hτ_in
  have hJN_pos : (0 : ℤ) < (𝔍.N : ℤ) := by exact_mod_cast 𝔍.hN
  have h1 : (𝔍.N : ℤ) * ((𝔍.N : ℤ) * q ^ 2) = (𝔍.N : ℤ) * 1 := by
    linear_combination hτx_sq - (τ.x + (𝔍.N : ℤ) * q) * hq
  have h2 : (𝔍.N : ℤ) * q ^ 2 = 1 := mul_left_cancel₀ (by omega) h1
  by_cases hq0 : q = 0
  · rw [hq0] at h2; norm_num at h2
  · have hq2 : (1 : ℤ) ≤ q ^ 2 := one_le_sq_of_ne_zero hq0
    have hJN2 : (2 : ℤ) ≤ (𝔍.N : ℤ) := by exact_mod_cast hJ1
    have hge : (2 : ℤ) * 1 ≤ (𝔍.N : ℤ) * q ^ 2 :=
      mul_le_mul hJN2 hq2 (by omega) (by omega)
    linarith

/-! ## (6) Recurrence hook to `small_bases_3_4_7.lean` and `qadic_aligned.lean` -/

/-- `ω_a`-coefficient of `γ₁ · ᾱ_a^k`. Matches `seqC a k` directly. -/
def yCoeff (a k : ℕ) : ℤ :=
  (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
    (powElt (rOf a) (sOf a) (alphaBar a) k)).y

theorem alphaBar_cayley_hamilton (a : ℕ) :
    QuadElt.mul (rOf a) (sOf a) (alphaBar a) (alphaBar a)
      = QuadElt.sub (QuadElt.smul ((a : ℤ) + 1) (alphaBar a))
          ⟨(a : ℤ) ^ 2, 0⟩ := by
  have hid := gamma_identities a 0
  have htr := hid.2.2.2.1
  have hN := hid.2.1
  dsimp [QuadElt.trace] at htr
  dsimp [QuadElt.norm] at hN
  ext <;> dsimp [QuadElt.mul, QuadElt.sub, QuadElt.smul]
  · linear_combination -hN + (alphaBar a).x * htr
  · linear_combination (alphaBar a).y * htr

theorem yCoeff_zero (a : ℕ) : yCoeff a 0 = 1 := by
  unfold yCoeff powElt
  rw [QuadElt.mul_one_right]
  exact gammaElt_y a 0

theorem yCoeff_one (a : ℕ) : yCoeff a 1 = 1 := by
  dsimp only [yCoeff, powElt]
  rw [QuadElt.mul_one_left]
  by_cases he : Even a
  · obtain ⟨m, hm⟩ := he
    have he' : Even a := ⟨m, hm⟩
    have hg1 : gamma1 a = ⟨(m : ℤ) - 1, 1⟩ := by
      unfold gamma1; rw [gammaElt_even he' hm 0]; exact QuadElt.ext (by dsimp; ring) rfl
    rw [rOf, if_pos he', hg1, alphaBar_even he' hm]
    dsimp [QuadElt.mul]; ring
  · obtain ⟨m, hm⟩ := Nat.not_even_iff_odd.mp he
    have hg1 : gamma1 a = ⟨(m : ℤ), 1⟩ := by
      unfold gamma1; rw [gammaElt_odd he hm 0]; exact QuadElt.ext (by dsimp; ring) rfl
    rw [rOf, if_neg he, hg1, alphaBar_odd he hm]
    dsimp [QuadElt.mul]; ring

theorem yCoeff_succ_succ (a k : ℕ) :
    yCoeff a (k + 2) = ((a : ℤ) + 1) * yCoeff a (k + 1) - (a : ℤ) ^ 2 * yCoeff a k := by
  unfold yCoeff
  set P := QuadElt.mul (rOf a) (sOf a) (gamma1 a)
    (powElt (rOf a) (sOf a) (alphaBar a) k) with hP
  have h1 : QuadElt.mul (rOf a) (sOf a) (gamma1 a)
      (powElt (rOf a) (sOf a) (alphaBar a) (k + 1))
      = QuadElt.mul (rOf a) (sOf a) P (alphaBar a) := by
    dsimp only [powElt]; rw [← QuadElt.mul_assoc, ← hP]
  have h2 : QuadElt.mul (rOf a) (sOf a) (gamma1 a)
      (powElt (rOf a) (sOf a) (alphaBar a) (k + 2))
      = QuadElt.mul (rOf a) (sOf a) P
          (QuadElt.mul (rOf a) (sOf a) (alphaBar a) (alphaBar a)) := by
    dsimp only [powElt]
    rw [← QuadElt.mul_assoc, ← QuadElt.mul_assoc, ← hP, QuadElt.mul_assoc]
  rw [h1, h2, alphaBar_cayley_hamilton a]
  dsimp [QuadElt.mul, QuadElt.sub, QuadElt.smul]; ring

/-- Any aligned solution forces `yCoeff a k = ±1`, feeding directly into `eq_seqC`. -/
theorem aligned_yCoeff_eq_pm_one {a : ℕ} (ha : 3 ≤ a) (b k : ℕ)
    (haligned : ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      (gammaElt a b = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)) ∨
       QuadElt.conj (rOf a) (gammaElt a b)
         = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)))) :
    yCoeff a k = 1 ∨ yCoeff a k = -1 := by
  obtain ⟨ζ, hζN, hor⟩ := haligned
  have hcg : (QuadElt.conj (rOf a) (gammaElt a b)).y = -1 := by
    dsimp [QuadElt.conj]; rw [gammaElt_y]
  rcases units ha ζ hζN with rfl | rfl
  · rcases hor with heq | heq
    · rw [QuadElt.mul_one_left] at heq
      left; exact (congrArg QuadElt.y heq).symm.trans (gammaElt_y a b)
    · rw [QuadElt.mul_one_left] at heq
      right; exact (congrArg QuadElt.y heq).symm.trans hcg
  · rcases hor with heq | heq
    · rw [QuadElt.mul_neg_one_left] at heq
      right
      have hy := congrArg QuadElt.y heq
      dsimp only [QuadElt.neg] at hy
      rw [gammaElt_y] at hy; unfold yCoeff; omega
    · rw [QuadElt.mul_neg_one_left] at heq
      left
      have hy := congrArg QuadElt.y heq
      dsimp only [QuadElt.neg] at hy
      rw [hcg] at hy; unfold yCoeff; omega

/-! ## `a = 6` spike data (with direct non-principality proof!) -/

def spikeP2 : IdealCert 1 24 where
  N := 2
  hN := by norm_num
  mem := fun α => 2 ∣ α.x
  primitive := fun m hm => hm
  norm_dvd := by
    intro α ⟨k, hk⟩
    refine ⟨2 * k ^ 2 + k * α.y + 12 * α.y ^ 2, ?_⟩
    dsimp [QuadElt.norm]; rw [hk]; ring

def spikeJ : IdealCert 1 24 where
  N := 16
  hN := by norm_num
  mem := fun α => (16 : ℤ) ∣ α.x - 8 * α.y
  primitive := fun m hm => by simpa using hm
  norm_dvd := by
    intro α ⟨k, hk⟩
    refine ⟨16 * k ^ 2 + 17 * k * α.y + 6 * α.y ^ 2, ?_⟩
    dsimp [QuadElt.norm]
    have hx : α.x = 16 * k + 8 * α.y := by linarith
    rw [hx]; ring

theorem spike_gen_norm : QuadElt.norm 1 24 ⟨8, -3⟩ = 256 := by
  norm_num [QuadElt.norm]

/-- Immediate spike smoke test: `𝔓₂^4` (`spikeJ`) is non-principal in `O_6`. -/
private theorem spikeJ_nonprincipal_aux {r s : ℤ} (hr : r = rOf 6) (hs : s = sOf 6)
    (J : IdealCert r s) (hN : J.N = 16) : ¬ J.IsPrincipal := by
  subst hr; subst hs
  exact nonprincipal_of_cert (a := 6) (by omega) J J ⟨1, 0⟩ ⟨1, 0⟩
    (by decide) rfl (fun α hα => ⟨α, hα, rfl⟩) (by omega) (by omega)

theorem spikeJ_nonprincipal : ¬ spikeJ.IsPrincipal :=
  spikeJ_nonprincipal_aux (by decide) (by decide) spikeJ rfl

#print axioms disc_eq
#print axioms gamma_identities
#print axioms beta_norms
#print axioms units
#print axioms nonprincipal_of_cert
#print axioms aligned_yCoeff_eq_pm_one
#print axioms spikeJ_nonprincipal

end GoormaghtighQuadBridge
