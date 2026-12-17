import Mathlib

-- ===== quad_ideal_bridge.lean =====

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


end GoormaghtighQuadBridge

-- ===== small_bases_3_4_7.lean =====

/- Unconditional p-adic closure of the three remaining small prime/prime-power
   bases a ∈ {3, 4, 7} for H1 (M = 2*k + 1 >= 5, i.e. k >= 2).
   Recurrence: c_0 = 1, c_1 = 1, c_{k+2} = (a + 1) * c_{k+1} - a^2 * c_k.
   Proved via a self-contained 2x2 integer matrix lifting lemma:
     if M = I + p^e * A (p prime, e >= 2) and p ∤ (A * v).1,
     then (M^n * v).1 ≠ v.1 for all n >= 1.
   Instances:
     a = 3: stride r = 4, p = 2, e = 3 (mod 8)
     a = 4: stride r = 3, p = 3, e = 2 (mod 9)
     a = 7: stride r = 4, p = 2, e = 4 (mod 16)
   Zero non-standard axioms, zero nlinarith, zero decide. -/

namespace GoormaghtighSmallBases

/-- Lightweight 2×2 integer matrix to avoid Mathlib Matrix API overhead. -/
@[ext]
structure Mat2 where
  m00 : ℤ
  m01 : ℤ
  m10 : ℤ
  m11 : ℤ

namespace Mat2

def zero : Mat2 := ⟨0, 0, 0, 0⟩
def one : Mat2 := ⟨1, 0, 0, 1⟩

def add (A B : Mat2) : Mat2 :=
  ⟨A.m00 + B.m00, A.m01 + B.m01, A.m10 + B.m10, A.m11 + B.m11⟩

def mul (A B : Mat2) : Mat2 :=
  ⟨A.m00 * B.m00 + A.m01 * B.m10,
   A.m00 * B.m01 + A.m01 * B.m11,
   A.m10 * B.m00 + A.m11 * B.m10,
   A.m10 * B.m01 + A.m11 * B.m11⟩

def smul (c : ℤ) (A : Mat2) : Mat2 :=
  ⟨c * A.m00, c * A.m01, c * A.m10, c * A.m11⟩

def pow (A : Mat2) : ℕ → Mat2
  | 0 => one
  | n + 1 => mul (pow A n) A

def mulVec (A : Mat2) (v : ℤ × ℤ) : ℤ × ℤ :=
  (A.m00 * v.1 + A.m01 * v.2, A.m10 * v.1 + A.m11 * v.2)

theorem mul_assoc (A B C : Mat2) : mul (mul A B) C = mul A (mul B C) := by
  ext <;> dsimp [mul] <;> ring

theorem one_mul (A : Mat2) : mul one A = A := by
  ext <;> dsimp [one, mul] <;> ring

theorem mul_one (A : Mat2) : mul A one = A := by
  ext <;> dsimp [one, mul] <;> ring

theorem mulVec_one (v : ℤ × ℤ) : mulVec one v = v := by
  ext <;> dsimp [one, mulVec] <;> ring

theorem mulVec_mul (A B : Mat2) (v : ℤ × ℤ) :
    mulVec (mul A B) v = mulVec A (mulVec B v) := by
  ext <;> dsimp [mul, mulVec] <;> ring

theorem pow_succ_comm (A : Mat2) (n : ℕ) :
    mul (pow A n) A = mul A (pow A n) := by
  induction n with
  | zero => simp only [pow, one_mul, mul_one]
  | succ n ih => rw [pow, ih, mul_assoc, ih]

theorem mulVec_pow_succ (A : Mat2) (n : ℕ) (v : ℤ × ℤ) :
    mulVec (pow A (n + 1)) v = mulVec A (mulVec (pow A n) v) := by
  rw [pow, pow_succ_comm, mulVec_mul]

theorem pow_add (A : Mat2) (m n : ℕ) :
    pow A (m + n) = mul (pow A m) (pow A n) := by
  induction n with
  | zero => simp only [Nat.add_zero, pow, mul_one]
  | succ n ih => rw [← Nat.add_assoc, pow, pow, ih, mul_assoc]

theorem pow_mul (A : Mat2) (m n : ℕ) :
    pow A (m * n) = pow (pow A m) n := by
  induction n with
  | zero => simp only [Nat.mul_zero, pow]
  | succ n ih => rw [Nat.mul_succ, pow_add, pow, ih]

theorem pow_three (A : Mat2) : pow A 3 = mul (mul A A) A := by
  change mul (mul (mul one A) A) A = mul (mul A A) A
  rw [one_mul]

theorem pow_four (A : Mat2) : pow A 4 = mul (mul (mul A A) A) A := by
  change mul (mul (mul (mul one A) A) A) A = mul (mul (mul A A) A) A
  rw [one_mul]

/-- Exact second-order expansion `(I + q * A)^m = I + m*q*A + q^2 * B`. -/
theorem pow_one_add_smul (q : ℤ) (A : Mat2) (m : ℕ) :
    ∃ B : Mat2,
      pow (add one (smul q A)) m
        = add (add one (smul ((m : ℤ) * q) A)) (smul (q ^ 2) B) := by
  induction m with
  | zero =>
    refine ⟨zero, ?_⟩
    ext <;> dsimp [pow, one, zero, add, smul] <;> ring
  | succ m ih =>
    obtain ⟨B, hB⟩ := ih
    refine ⟨add (add (smul (m : ℤ) (mul A A)) B) (smul q (mul B A)), ?_⟩
    rw [pow, hB]
    ext <;> dsimp [one, add, mul, smul] <;> ring

/-- Universal p-adic matrix lifting kill (no binomials or padicValNat needed):
    if `M = I + p^e * A` with `p` prime, `e >= 2`, and `p ∤ (A * v).1`,
    then `(M^n * v).1 ≠ v.1` for every `n >= 1`. -/
theorem mulVec_fst_ne_of_one_add_prime_pow {p : ℕ} (hp : Nat.Prime p)
    (v : ℤ × ℤ) :
    ∀ n : ℕ, 1 ≤ n → ∀ e : ℕ, 2 ≤ e → ∀ A : Mat2,
      ¬ ((p : ℤ) ∣ (mulVec A v).1) →
      (mulVec (pow (add one (smul ((p : ℤ) ^ e) A)) n) v).1 ≠ v.1 := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn e he A hndvd
    by_cases hdiv : p ∣ n
    · obtain ⟨n', rfl⟩ := hdiv
      have hn'1 : 1 ≤ n' := by
        rcases Nat.eq_zero_or_pos n' with rfl | hpos
        · omega
        · exact hpos
      have hn'lt : n' < p * n' := by
        calc n' = 1 * n' := (Nat.one_mul n').symm
          _ < p * n' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      obtain ⟨B, hB⟩ := pow_one_add_smul ((p : ℤ) ^ e) A p
      have h1 : (p : ℤ) * (p : ℤ) ^ e = (p : ℤ) ^ (e + 1) := by
        rw [pow_succ, mul_comm]
      have h2 : ((p : ℤ) ^ e) ^ 2 = (p : ℤ) ^ (e + 1) * (p : ℤ) ^ (e - 1) := by
        rw [← _root_.pow_mul, mul_comm e 2]
        have hexp : 2 * e = (e + 1) + (e - 1) := by omega
        rw [hexp, _root_.pow_add]
      set A' : Mat2 := add A (smul ((p : ℤ) ^ (e - 1)) B)
      have hMp : pow (add one (smul ((p : ℤ) ^ e) A)) p
          = add one (smul ((p : ℤ) ^ (e + 1)) A') := by
        rw [hB, h1, h2]
        ext <;> dsimp [A', one, add, smul] <;> ring
      have hndvd' : ¬ ((p : ℤ) ∣ (mulVec A' v).1) := by
        intro hdvd
        apply hndvd
        have heq : (mulVec A' v).1
            = (mulVec A v).1 + (p : ℤ) ^ (e - 1) * (mulVec B v).1 := by
          dsimp [A', add, smul, mulVec]; ring
        rw [heq] at hdvd
        obtain ⟨k, hk⟩ := hdvd
        have hp_pow : (p : ℤ) ∣ (p : ℤ) ^ (e - 1) :=
          dvd_pow_self (p : ℤ) (by omega)
        obtain ⟨r, hr⟩ := hp_pow
        exact ⟨k - r * (mulVec B v).1, by linear_combination hk - hr * (mulVec B v).1⟩
      rw [pow_mul, hMp]
      exact ih n' hn'lt hn'1 (e + 1) (by omega) A' hndvd'
    · obtain ⟨B, hB⟩ := pow_one_add_smul ((p : ℤ) ^ e) A n
      intro heq
      rw [hB] at heq
      have hzero : (p : ℤ) ^ e *
          ((n : ℤ) * (mulVec A v).1 + (p : ℤ) ^ e * (mulVec B v).1) = 0 := by
        have hsimp : (mulVec (add (add one (smul ((n : ℤ) * (p : ℤ) ^ e) A))
            (smul (((p : ℤ) ^ e) ^ 2) B)) v).1
            = v.1 + (p : ℤ) ^ e *
              ((n : ℤ) * (mulVec A v).1 + (p : ℤ) ^ e * (mulVec B v).1) := by
          dsimp [one, add, smul, mulVec]; ring
        linarith [hsimp, heq]
      have hpe_ne : (p : ℤ) ^ e ≠ 0 :=
        pow_ne_zero e (by exact_mod_cast hp.ne_zero)
      have hsum0 : (n : ℤ) * (mulVec A v).1 + (p : ℤ) ^ e * (mulVec B v).1 = 0 :=
        (mul_eq_zero.mp hzero).resolve_left hpe_ne
      have hp_pow : (p : ℤ) ∣ (p : ℤ) ^ e := dvd_pow_self (p : ℤ) (by omega)
      obtain ⟨r, hr⟩ := hp_pow
      have hp_prod : (p : ℤ) ∣ (n : ℤ) * (mulVec A v).1 :=
        ⟨-(r * (mulVec B v).1), by linear_combination hsum0 - hr * (mulVec B v).1⟩
      have hp_int : Prime (p : ℤ) := Nat.prime_iff_prime_int.mp hp
      rcases hp_int.dvd_or_dvd hp_prod with hpn | hpA
      · exact hdiv (Int.ofNat_dvd.mp hpn)
      · exact hndvd hpA

end Mat2

/-- Recurrence `c_0 = 1, c_1 = 1, c_{k+2} = (a + 1) c_{k+1} - a^2 c_k`
    giving the `θ`-coefficient of `γ_1 * ᾱ_a^k`. -/
def seqC (a : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => 1
  | k + 2 => (a + 1) * seqC a (k + 1) - a ^ 2 * seqC a k

@[simp] theorem seqC_zero (a : ℤ) : seqC a 0 = 1 := rfl
@[simp] theorem seqC_one (a : ℤ) : seqC a 1 = 1 := rfl
theorem seqC_succ_succ (a : ℤ) (k : ℕ) :
    seqC a (k + 2) = (a + 1) * seqC a (k + 1) - a ^ 2 * seqC a k := rfl

theorem seqC_two (a : ℤ) : seqC a 2 = a + 1 - a ^ 2 := by
  change (a + 1) * seqC a 1 - a ^ 2 * seqC a 0 = a + 1 - a ^ 2
  simp only [seqC_zero, seqC_one]; ring

theorem seqC_three (a : ℤ) : seqC a 3 = (a + 1) * (a + 1 - a ^ 2) - a ^ 2 := by
  change (a + 1) * seqC a 2 - a ^ 2 * seqC a 1 = _
  rw [seqC_two, seqC_one]; ring

/-- Bridge helper: any sequence satisfying the H1 recurrence equals `seqC a`. -/
theorem eq_seqC {a : ℤ} {f : ℕ → ℤ} (h0 : f 0 = 1) (h1 : f 1 = 1)
    (hrec : ∀ k, f (k + 2) = (a + 1) * f (k + 1) - a ^ 2 * f k) (k : ℕ) :
    f k = seqC a k := by
  have hpair : ∀ n, f n = seqC a n ∧ f (n + 1) = seqC a (n + 1) := by
    intro n
    induction n with
    | zero => exact ⟨h0, h1⟩
    | succ n ih =>
      refine ⟨ih.2, ?_⟩
      rw [hrec n, seqC_succ_succ, ih.1, ih.2]
  exact (hpair k).1

def companion (a : ℤ) : Mat2 := ⟨0, 1, -(a ^ 2), a + 1⟩

theorem mulVec_companion_pair (a : ℤ) (k : ℕ) :
    Mat2.mulVec (companion a) (seqC a k, seqC a (k + 1))
      = (seqC a (k + 1), seqC a (k + 2)) := by
  ext <;> dsimp [companion, Mat2.mulVec]
  · ring
  · rw [seqC_succ_succ]; ring

theorem mulVec_companion_pow (a : ℤ) (k s : ℕ) :
    Mat2.mulVec (Mat2.pow (companion a) k) (seqC a s, seqC a (s + 1))
      = (seqC a (s + k), seqC a (s + k + 1)) := by
  induction k with
  | zero =>
    simp only [Mat2.pow, Mat2.mulVec_one, Nat.add_zero]
  | succ k ih =>
    rw [Mat2.mulVec_pow_succ, ih, mulVec_companion_pair]
    rfl

theorem seqC_stride (a : ℤ) (r n s : ℕ) :
    seqC a (r * n + s)
      = (Mat2.mulVec (Mat2.pow (Mat2.pow (companion a) r) n)
          (seqC a s, seqC a (s + 1))).1 := by
  rw [← Mat2.pow_mul, mulVec_companion_pow, Nat.add_comm s (r * n)]

theorem seqC_stride_mod {a q : ℤ} {r : ℕ} {A : Mat2}
    (hM : Mat2.pow (companion a) r = Mat2.add Mat2.one (Mat2.smul q A))
    (n s : ℕ) : q ∣ seqC a (r * n + s) - seqC a s := by
  rw [seqC_stride, hM]
  obtain ⟨B, hB⟩ := Mat2.pow_one_add_smul q A n
  rw [hB]
  refine ⟨(n : ℤ) * (Mat2.mulVec A (seqC a s, seqC a (s + 1))).1
      + q * (Mat2.mulVec B (seqC a s, seqC a (s + 1))).1, ?_⟩
  dsimp [Mat2.one, Mat2.add, Mat2.smul, Mat2.mulVec]
  ring

/-- Master stride theorem: kills `seqC a k = ±1` for all `k >= 2`
    given `T_a^r = I + p^e * A` and local mod-`p^e` exclusions. -/
theorem seqC_ne_pm_one_of_stride {a : ℤ} {p e r : ℕ} (hp : Nat.Prime p)
    (he : 2 ≤ e) (hr : 2 ≤ r) (A : Mat2)
    (hM : Mat2.pow (companion a) r = Mat2.add Mat2.one (Mat2.smul ((p : ℤ) ^ e) A))
    (hA0 : ¬ ((p : ℤ) ∣ (Mat2.mulVec A (seqC a 0, seqC a 1)).1))
    (hA1 : ¬ ((p : ℤ) ∣ (Mat2.mulVec A (seqC a 1, seqC a 2)).1))
    (hmod_neg : ∀ s < r, ¬ ((p : ℤ) ^ e ∣ -1 - seqC a s))
    (hmod_pos : ∀ s < r, 2 ≤ s → ¬ ((p : ℤ) ^ e ∣ 1 - seqC a s))
    {k : ℕ} (hk : 2 ≤ k) :
    seqC a k ≠ 1 ∧ seqC a k ≠ -1 := by
  set n := k / r
  set s := k % r
  have hk_eq : r * n + s = k := Nat.div_add_mod k r
  have hs : s < r := Nat.mod_lt k (by omega)
  have hdvd : (p : ℤ) ^ e ∣ seqC a k - seqC a s := by
    rw [← hk_eq]
    exact seqC_stride_mod hM n s
  constructor
  · intro hk1
    by_cases hs2 : 2 ≤ s
    · rw [hk1] at hdvd
      exact hmod_pos s hs hs2 hdvd
    · have hn1 : 1 ≤ n := by
        rcases Nat.eq_zero_or_pos n with hn0 | hpos
        · rw [hn0, Nat.mul_zero, Nat.zero_add] at hk_eq; omega
        · exact hpos
      have hs01 : s = 0 ∨ s = 1 := by omega
      rcases hs01 with hs0 | hs1
      · have hne := Mat2.mulVec_fst_ne_of_one_add_prime_pow hp
          (seqC a 0, seqC a 1) n hn1 e he A hA0
        rw [← hM, ← seqC_stride a r n 0] at hne
        dsimp only at hne
        rw [seqC_zero, ← hs0, hk_eq] at hne
        exact hne hk1
      · have hne := Mat2.mulVec_fst_ne_of_one_add_prime_pow hp
          (seqC a 1, seqC a 2) n hn1 e he A hA1
        rw [← hM, ← seqC_stride a r n 1] at hne
        dsimp only at hne
        rw [seqC_one, ← hs1, hk_eq] at hne
        exact hne hk1
  · intro hkm1
    rw [hkm1] at hdvd
    exact hmod_neg s hs hdvd

/-- Base a = 3: `c_k ≠ ±1` for all `k >= 2` (stride 4, 2-adic `e = 3`). -/
theorem seqC_three_ne_pm_one {k : ℕ} (hk : 2 ≤ k) :
    seqC 3 k ≠ 1 ∧ seqC 3 k ≠ -1 := by
  refine seqC_ne_pm_one_of_stride Nat.prime_two (e := 3) (r := 4)
    (by omega) (by omega) ⟨-8, -1, 9, -12⟩ ?_ ?_ ?_ ?_ ?_ hk
  · rw [Mat2.pow_four]
    apply Mat2.ext <;> dsimp [Mat2.mul, Mat2.one, Mat2.add, Mat2.smul, companion] <;> norm_num
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_zero, seqC_one] at hq
    norm_num at hq; omega
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_one, seqC_two] at hq
    norm_num at hq; omega
  · intro s hs ⟨q, hq⟩
    have hcases : s = 0 ∨ s = 1 ∨ s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl | rfl | rfl <;>
      (simp only [seqC_zero, seqC_one, seqC_two, seqC_three] at hq;
       norm_num at hq; omega)
  · intro s hs hs2 ⟨q, hq⟩
    have hcases : s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl <;>
      (simp only [seqC_two, seqC_three] at hq; norm_num at hq; omega)

/-- Base a = 4: `c_k ≠ ±1` for all `k >= 2` (stride 3, 3-adic `e = 2`). -/
theorem seqC_four_ne_pm_one {k : ℕ} (hk : 2 ≤ k) :
    seqC 4 k ≠ 1 ∧ seqC 4 k ≠ -1 := by
  refine seqC_ne_pm_one_of_stride Nat.prime_three (e := 2) (r := 3)
    (by omega) (by omega) ⟨-9, 1, -16, -4⟩ ?_ ?_ ?_ ?_ ?_ hk
  · rw [Mat2.pow_three]
    apply Mat2.ext <;> dsimp [Mat2.mul, Mat2.one, Mat2.add, Mat2.smul, companion] <;> norm_num
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_zero, seqC_one] at hq
    norm_num at hq; omega
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_one, seqC_two] at hq
    norm_num at hq; omega
  · intro s hs ⟨q, hq⟩
    have hcases : s = 0 ∨ s = 1 ∨ s = 2 := by omega
    rcases hcases with rfl | rfl | rfl <;>
      (simp only [seqC_zero, seqC_one, seqC_two] at hq; norm_num at hq; omega)
  · intro s hs hs2 ⟨q, hq⟩
    have hcases : s = 2 := by omega
    subst hcases
    simp only [seqC_two] at hq; norm_num at hq; omega

/-- Base a = 7: `c_k ≠ ±1` for all `k >= 2` (stride 4, 2-adic `e = 4`, mod 16). -/
theorem seqC_seven_ne_pm_one {k : ℕ} (hk : 2 ≤ k) :
    seqC 7 k ≠ 1 ∧ seqC 7 k ≠ -1 := by
  refine seqC_ne_pm_one_of_stride Nat.prime_two (e := 4) (r := 4)
    (by omega) (by omega) ⟨-46, -17, 833, -182⟩ ?_ ?_ ?_ ?_ ?_ hk
  · rw [Mat2.pow_four]
    apply Mat2.ext <;> dsimp [Mat2.mul, Mat2.one, Mat2.add, Mat2.smul, companion] <;> norm_num
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_zero, seqC_one] at hq
    norm_num at hq; omega
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_one, seqC_two] at hq
    norm_num at hq; omega
  · intro s hs ⟨q, hq⟩
    have hcases : s = 0 ∨ s = 1 ∨ s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl | rfl | rfl <;>
      (simp only [seqC_zero, seqC_one, seqC_two, seqC_three] at hq;
       norm_num at hq; omega)
  · intro s hs hs2 ⟨q, hq⟩
    have hcases : s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl <;>
      (simp only [seqC_two, seqC_three] at hq; norm_num at hq; omega)


end GoormaghtighSmallBases

-- ===== hensel_split_full.lean =====
-- import quad_ideal_bridge (concatenated in check assemblies)

/-!
# Hensel prime-splitting layer for H1 finite bases — Part 1 of 2

Built directly on `QuadElt` and `IdealCert` from `quad_ideal_bridge.lean` (zero `Ideal`, `IsDedekindDomain`, or `ClassGroup` imports; zero `nlinarith`).

Part 1 proves:
  1. Elementary `QuadElt` & `powElt` ring laws + domain cancellation
  2. Minimal polynomial `polyA`, canonical root `root0 a = (alphaBar a).x`
     with `polyA a (root0 a) = a^2` and `polyDerivA a (root0 a) = a + 1`
  3. Evaluation map `phi c α = α.x + c * α.y`, its four exact `ℤ`-identities,
     multiplicativity (`dvd_phi_mul_of_dvd`, `dvd_phi_pow_of_dvd`), and
     exact divisibility (`dvd_of_phi_both`)
  4. Hensel lift & uniqueness for any divisor `d ∣ a` (`hensel_lift`, `hensel_unique`)
  5. Primitive-element prime dichotomy (`gamma_split_at_prime`, `gamma_split_exclusive`)
  6. `modIdeal` (`IdealCert`), `isPrincipal_of_mem_and_norm`, congruence transfer,
     and `crt_lift`.

Part 2 appends right before `end GoormaghtighHensel`:
  `betaSame`, Master Theorems 1–3 (Aligned Collapse, Order-Divisibility / Rule A,
  Rule B Collapse & Valuation Kill), and the end-to-end `a = 6` smoke test. -/

namespace GoormaghtighHensel

open GoormaghtighQuadBridge

/-! ## 1. Elementary `QuadElt` & `powElt` algebra -/

theorem mul_comm_qe (r s : ℤ) (α β : QuadElt) :
    QuadElt.mul r s α β = QuadElt.mul r s β α := by
  ext <;> dsimp [QuadElt.mul] <;> ring

theorem conj_mul_qe (r s : ℤ) (α β : QuadElt) :
    QuadElt.conj r (QuadElt.mul r s α β)
      = QuadElt.mul r s (QuadElt.conj r α) (QuadElt.conj r β) := by
  ext <;> dsimp [QuadElt.conj, QuadElt.mul] <;> ring

theorem mul_smul_left (r s c : ℤ) (α β : QuadElt) :
    QuadElt.mul r s (QuadElt.smul c α) β = QuadElt.smul c (QuadElt.mul r s α β) := by
  ext <;> dsimp [QuadElt.mul, QuadElt.smul] <;> ring

theorem mul_smul_right (r s c : ℤ) (α β : QuadElt) :
    QuadElt.mul r s α (QuadElt.smul c β) = QuadElt.smul c (QuadElt.mul r s α β) := by
  ext <;> dsimp [QuadElt.mul, QuadElt.smul] <;> ring

theorem smul_mul_smul (c1 c2 : ℤ) (α : QuadElt) :
    QuadElt.smul c1 (QuadElt.smul c2 α) = QuadElt.smul (c1 * c2) α := by
  ext <;> dsimp [QuadElt.smul] <;> ring

theorem smul_one_eq (α : QuadElt) : QuadElt.smul 1 α = α := by
  ext <;> dsimp [QuadElt.smul] <;> ring

theorem smul_eq_mul (r s c : ℤ) (α : QuadElt) :
    QuadElt.smul c α = QuadElt.mul r s ⟨c, 0⟩ α := by
  ext <;> dsimp [QuadElt.smul, QuadElt.mul] <;> ring

theorem conj_smul (r c : ℤ) (α : QuadElt) :
    QuadElt.conj r (QuadElt.smul c α) = QuadElt.smul c (QuadElt.conj r α) := by
  ext <;> dsimp [QuadElt.conj, QuadElt.smul] <;> ring

theorem smul_cancel {c : ℤ} (hc : c ≠ 0) {α β : QuadElt}
    (h : QuadElt.smul c α = QuadElt.smul c β) : α = β := by
  have hx : c * α.x = c * β.x := congrArg QuadElt.x h
  have hy : c * α.y = c * β.y := congrArg QuadElt.y h
  exact QuadElt.ext (mul_left_cancel₀ hc hx) (mul_left_cancel₀ hc hy)

theorem mul_left_cancel_qe {r s : ℤ} (hD : disc r s < 0)
    {γ α β : QuadElt} (hγ : γ ≠ ⟨0, 0⟩)
    (h : QuadElt.mul r s γ α = QuadElt.mul r s γ β) : α = β := by
  have hNpos : 0 < QuadElt.norm r s γ := norm_pos_of_ne_zero hD hγ
  have h1 := congrArg (QuadElt.mul r s (QuadElt.conj r γ)) h
  rw [← QuadElt.mul_assoc, ← QuadElt.mul_assoc,
      mul_comm_qe r s (QuadElt.conj r γ) γ, QuadElt.mul_conj,
      ← smul_eq_mul, ← smul_eq_mul] at h1
  exact smul_cancel (by omega) h1

theorem powElt_zero (r s : ℤ) (α : QuadElt) : powElt r s α 0 = ⟨1, 0⟩ := rfl

theorem powElt_one (r s : ℤ) (α : QuadElt) : powElt r s α 1 = α :=
  QuadElt.mul_one_left r s α

theorem powElt_add (r s : ℤ) (α : QuadElt) (m n : ℕ) :
    powElt r s α (m + n)
      = QuadElt.mul r s (powElt r s α m) (powElt r s α n) := by
  induction n with
  | zero => simp only [Nat.add_zero, powElt, QuadElt.mul_one_right]
  | succ n ih => rw [← Nat.add_assoc, powElt, powElt, ih, QuadElt.mul_assoc]

theorem powElt_mul (r s : ℤ) (α : QuadElt) (m n : ℕ) :
    powElt r s α (m * n) = powElt r s (powElt r s α m) n := by
  induction n with
  | zero => simp only [Nat.mul_zero, powElt]
  | succ n ih => rw [Nat.mul_succ, powElt_add, powElt, ih]

theorem norm_powElt (r s : ℤ) (α : QuadElt) (n : ℕ) :
    QuadElt.norm r s (powElt r s α n) = (QuadElt.norm r s α) ^ n := by
  induction n with
  | zero => dsimp [powElt, QuadElt.norm]; ring
  | succ n ih => rw [powElt, QuadElt.norm_mul, ih, pow_succ]

theorem conj_powElt (r s : ℤ) (α : QuadElt) (n : ℕ) :
    QuadElt.conj r (powElt r s α n) = powElt r s (QuadElt.conj r α) n := by
  induction n with
  | zero => ext <;> dsimp [powElt, QuadElt.conj] <;> ring
  | succ n ih => rw [powElt, powElt, conj_mul_qe, ih]

theorem powElt_mul_distr (r s : ℤ) (α β : QuadElt) (n : ℕ) :
    powElt r s (QuadElt.mul r s α β) n
      = QuadElt.mul r s (powElt r s α n) (powElt r s β n) := by
  induction n with
  | zero => dsimp [powElt]; rw [QuadElt.mul_one_left]
  | succ n ih =>
    rw [powElt, powElt, powElt, ih, QuadElt.mul_assoc, QuadElt.mul_assoc]
    congr 1
    rw [← QuadElt.mul_assoc, mul_comm_qe r s (powElt r s β n) α, QuadElt.mul_assoc]

theorem powElt_smul (r s c : ℤ) (α : QuadElt) (n : ℕ) :
    powElt r s (QuadElt.smul c α) n = QuadElt.smul (c ^ n) (powElt r s α n) := by
  induction n with
  | zero => dsimp [powElt]; rw [pow_zero, smul_one_eq]
  | succ n ih =>
    rw [powElt, powElt, ih, mul_smul_left, mul_smul_right, smul_mul_smul, pow_succ]

/-! ## 2. Minimal polynomial, canonical root `root0`, and evaluation
`phi` -/

/-- Minimal polynomial `f_a(c) = c² - r_a·c + s_a` of `ω_a`. -/
def polyA (a : ℕ) (c : ℤ) : ℤ := c ^ 2 - rOf a * c + sOf a

/-- Derivative `f_a'(c) = 2c - r_a`. -/
def polyDerivA (a : ℕ) (c : ℤ) : ℤ := 2 * c - rOf a

/-- Canonical starting root `c₀ = (ᾱ_a).x = ⌊a/2⌋ + 1`. -/
def root0 (a : ℕ) : ℤ := (alphaBar a).x

/-- Conjugate root `c̄ = r_a - c`. -/
def conjRoot (a : ℕ) (c : ℤ) : ℤ := rOf a - c

/-- Evaluation homomorphism modulo `f_a(c)`: `φ_c(x + y·ω_a) = x +
c·y`. -/
def phi (c : ℤ) (α : QuadElt) : ℤ := α.x + c * α.y

theorem alphaBar_y (a : ℕ) : (alphaBar a).y = -1 := by
  by_cases he : Even a
  · simp only [alphaBar, if_pos he]
  · simp only [alphaBar, if_neg he]

/-- `f_a(c₀) = N(ᾱ_a) = a²`, directly from `gamma_identities`. -/
theorem polyA_root0 (a : ℕ) : polyA a (root0 a) = (a : ℤ) ^ 2 := by
  have hN := (gamma_identities a 0).2.1
  have hy := alphaBar_y a
  dsimp [QuadElt.norm] at hN
  rw [hy] at hN
  dsimp [polyA, root0]
  linear_combination hN

/-- `f_a'(c₀) = Tr(ᾱ_a) = a + 1`, directly from `gamma_identities`. -/
theorem polyDerivA_root0 (a : ℕ) : polyDerivA a (root0 a) = (a : ℤ) + 1 := by
  have htr := (gamma_identities a 0).2.2.2.1
  have hy := alphaBar_y a
  dsimp [QuadElt.trace] at htr
  rw [hy] at htr
  dsimp [polyDerivA, root0]
  linear_combination htr

theorem polyA_conjRoot (a : ℕ) (c : ℤ) : polyA a (conjRoot a c) = polyA a c := by
  dsimp [polyA, conjRoot]; ring

theorem polyDerivA_conjRoot (a : ℕ) (c : ℤ) :
    polyDerivA a (conjRoot a c) = -polyDerivA a c := by
  dsimp [polyDerivA, conjRoot]; ring

theorem conjRoot_conjRoot (a : ℕ) (c : ℤ) : conjRoot a (conjRoot a c) = c := by
  dsimp [conjRoot]; ring

theorem polyA_sub_dvd (a : ℕ) {N c1 c2 : ℤ} (h : N ∣ c1 - c2) :
    N ∣ polyA a c1 - polyA a c2 := by
  obtain ⟨k, hk⟩ := h
  refine ⟨k * (c1 + c2 - rOf a), ?_⟩
  dsimp [polyA]
  linear_combination (c1 + c2 - rOf a) * hk

theorem polyDerivA_sub_dvd (a : ℕ) {N c1 c2 : ℤ} (h : N ∣ c1 - c2) :
    N ∣ polyDerivA a c1 - polyDerivA a c2 := by
  obtain ⟨k, hk⟩ := h
  refine ⟨2 * k, ?_⟩
  dsimp [polyDerivA]
  linear_combination 2 * hk

/-- Identity (1): `φ_c(αβ) = φ_c(α)φ_c(β) - (c² - r·c + s)·α.y·β.y`.
-/
theorem phi_mul (r s c : ℤ) (α β : QuadElt) :
    phi c (QuadElt.mul r s α β)
      = phi c α * phi c β - (c ^ 2 - r * c + s) * α.y * β.y := by
  dsimp [phi, QuadElt.mul]; ring

/-- Identity (2): `N(α) = φ_c(α)·φ_{r-c}(α) + (c² - r·c + s)·α.y²`. -/
theorem norm_eq_phi_mul (r s c : ℤ) (α : QuadElt) :
    QuadElt.norm r s α
      = phi c α * phi (r - c) α + (c ^ 2 - r * c + s) * α.y ^ 2 := by
  dsimp [phi, QuadElt.norm]; ring

/-- Identity (3): `φ_c(ᾱ) = φ_{r-c}(α)`. -/
theorem phi_conj (r c : ℤ) (α : QuadElt) :
    phi c (QuadElt.conj r α) = phi (r - c) α := by
  dsimp [phi, QuadElt.conj]; ring

/-- Identity (4): `φ_c(α) - φ_{r-c}(α) = (2c - r)·α.y`. -/
theorem phi_sub_conj (r c : ℤ) (α : QuadElt) :
    phi c α - phi (r - c) α = (2 * c - r) * α.y := by
  dsimp [phi]; ring

theorem phi_smul (c k : ℤ) (α : QuadElt) :
    phi c (QuadElt.smul k α) = k * phi c α := by
  dsimp [phi, QuadElt.smul]; ring

theorem phi_one (c : ℤ) : phi c ⟨1, 0⟩ = 1 := by
  dsimp [phi]; ring

theorem phi_congr {N c1 c2 : ℤ} (h : N ∣ c1 - c2) (α : QuadElt) :
    N ∣ phi c1 α - phi c2 α := by
  obtain ⟨k, hk⟩ := h
  exact ⟨k * α.y, by dsimp [phi]; linear_combination α.y * hk⟩

theorem dvd_phi_iff_of_congr {N c1 c2 : ℤ} (h : N ∣ c1 - c2) (α : QuadElt) :
    N ∣ phi c1 α ↔ N ∣ phi c2 α := by
  obtain ⟨k, hk⟩ := phi_congr h α
  constructor
  · intro ⟨m, hm⟩
    exact ⟨m - k, by linear_combination -hk + hm⟩
  · intro ⟨m, hm⟩
    exact ⟨m + k, by linear_combination hk + hm⟩

theorem phi_root0_alphaBar (a : ℕ) : phi (root0 a) (alphaBar a) = 0 := by
  dsimp [phi, root0]; rw [alphaBar_y]; ring

theorem phi_root0_gamma1 (a : ℕ) : phi (root0 a) (gamma1 a) = (a : ℤ) := by
  by_cases he : Even a
  · obtain ⟨m, hm⟩ := he
    have he' : Even a := ⟨m, hm⟩
    simp only [phi, root0, gamma1, gammaElt, alphaBar, if_pos he',
      Nat.cast_zero, mul_zero, zero_add, mul_one]
    subst hm; push_cast; omega
  · obtain ⟨m, hm⟩ := Nat.not_even_iff_odd.mp he
    simp only [phi, root0, gamma1, gammaElt, alphaBar, if_neg he,
      Nat.cast_zero, mul_zero, zero_add, mul_one]
    subst hm; push_cast; omega

/-! ## 3. Multiplicativity of `N ∣ phi c _` and exact divisibility in
`O_a` -/

theorem dvd_of_isCoprime_mul_left {N x y : ℤ} (hcop : IsCoprime N x)
    (h : N ∣ x * y) : N ∣ y := by
  obtain ⟨u, v, huv⟩ := hcop
  obtain ⟨k, hk⟩ := h
  exact ⟨u * y + v * k, by linear_combination -y * huv + v * hk⟩

theorem dvd_of_isCoprime_mul_right {N x y : ℤ} (hcop : IsCoprime N y)
    (h : N ∣ x * y) : N ∣ x :=
  dvd_of_isCoprime_mul_left hcop (by rw [mul_comm]; exact h)

theorem mul_dvd_of_isCoprime {N1 N2 z : ℤ} (hcop : IsCoprime N1 N2)
    (h1 : N1 ∣ z) (h2 : N2 ∣ z) : N1 * N2 ∣ z := by
  obtain ⟨k1, hk1⟩ := h1
  have h2' : N2 ∣ N1 * k1 := by rw [← hk1]; exact h2
  obtain ⟨k2, hk2⟩ := dvd_of_isCoprime_mul_left hcop.symm h2'
  exact ⟨k2, by rw [hk1, hk2]; ring⟩

theorem isCoprime_of_dvd_sub {N x y : ℤ} (hcop : IsCoprime N x)
    (hsub : N ∣ y - x) : IsCoprime N y := by
  obtain ⟨u, v, huv⟩ := hcop
  obtain ⟨k, hk⟩ := hsub
  exact ⟨u - v * k, v, by linear_combination huv + v * hk⟩

theorem isCoprime_of_prime_not_dvd {p : ℕ} (hp : Nat.Prime p) {x : ℤ}
    (hndvd : ¬ ((p : ℤ) ∣ x)) : IsCoprime (p : ℤ) x := by
  have hnat : Nat.Coprime p x.natAbs := by
    rw [hp.coprime_iff_not_dvd]
    intro ⟨q, hq⟩
    apply hndvd
    rcases Int.natAbs_eq x with hpos | hneg
    · exact ⟨(q : ℤ), by rw [hpos, hq]; push_cast; ring⟩
    · have hqZ : (x.natAbs : ℤ) = (p : ℤ) * (q : ℤ) := by exact_mod_cast hq
      exact ⟨-(q : ℤ), by linear_combination hneg - hqZ⟩
  have hcop : IsCoprime (p : ℤ) (x.natAbs : ℤ) := hnat.isCoprime
  obtain ⟨u, v, huv⟩ := hcop
  rcases Int.natAbs_eq x with hpos | hneg
  · exact ⟨u, v, by rw [hpos]; exact huv⟩
  · exact ⟨u, -v, by linear_combination huv - v * hneg⟩

theorem not_dvd_of_isCoprime_prime {p : ℕ} (hp : Nat.Prime p) {x : ℤ}
    (hcop : IsCoprime (p : ℤ) x) : ¬ ((p : ℤ) ∣ x) := by
  intro ⟨k, hk⟩
  obtain ⟨u, v, huv⟩ := hcop
  have h1 : (p : ℤ) ∣ 1 := ⟨u + v * k, by linear_combination -huv + v * hk⟩
  have hle := Int.le_of_dvd (by omega : (0 : ℤ) < 1) h1
  have hp2 : (2 : ℤ) ≤ (p : ℤ) := by exact_mod_cast hp.two_le
  omega

theorem dvd_phi_mul_of_dvd {a : ℕ} {N1 N2 c : ℤ}
    (hpoly : N1 * N2 ∣ polyA a c) {α β : QuadElt}
    (hα : N1 ∣ phi c α) (hβ : N2 ∣ phi c β) :
    N1 * N2 ∣ phi c (QuadElt.mul (rOf a) (sOf a) α β) := by
  have hEq := phi_mul (rOf a) (sOf a) c α β
  obtain ⟨k1, hk1⟩ := hα
  obtain ⟨k2, hk2⟩ := hβ
  obtain ⟨kp, hkp⟩ := hpoly
  refine ⟨k1 * k2 - kp * α.y * β.y, ?_⟩
  dsimp [polyA] at hkp
  linear_combination hEq + phi c β * hk1 + (N1 * k1) * hk2 - α.y * β.y * hkp

theorem dvd_phi_mul_left {a : ℕ} {N c : ℤ} (hpoly : N ∣ polyA a c)
    {α : QuadElt} (hα : N ∣ phi c α) (β : QuadElt) :
    N ∣ phi c (QuadElt.mul (rOf a) (sOf a) α β) := by
  have h := dvd_phi_mul_of_dvd (a := a) (N1 := N) (N2 := 1) (β := β)
    (by simpa only [mul_one] using hpoly) hα (one_dvd (phi c β))
  simpa only [mul_one] using h

theorem dvd_phi_mul_right {a : ℕ} {N c : ℤ} (hpoly : N ∣ polyA a c)
    (α : QuadElt) {β : QuadElt} (hβ : N ∣ phi c β) :
    N ∣ phi c (QuadElt.mul (rOf a) (sOf a) α β) := by
  rw [mul_comm_qe]
  exact dvd_phi_mul_left hpoly hβ α

theorem dvd_phi_pow_of_dvd {a : ℕ} {N c : ℤ} {α : QuadElt} :
    ∀ n : ℕ, N ^ n ∣ polyA a c → N ∣ phi c α →
      N ^ n ∣ phi c (powElt (rOf a) (sOf a) α n)
  | 0, _, _ => by rw [pow_zero]; exact one_dvd _
  | n + 1, hpoly, hα => by
    rw [pow_succ] at hpoly ⊢
    have hpoly_n : N ^ n ∣ polyA a c := dvd_trans (dvd_mul_right (N ^ n) N) hpoly
    exact dvd_phi_mul_of_dvd hpoly (dvd_phi_pow_of_dvd n hpoly_n hα) hα

/-- Exact divisibility in `O_a`: vanishing under both `φ_c` and
`φ_{c̄}`
    with `IsCoprime N f_a'(c)` forces `N ∣ α` coordinatewise. -/
theorem dvd_of_phi_both {a : ℕ} {N c : ℤ} {α : QuadElt}
    (h1 : N ∣ phi c α) (h2 : N ∣ phi (conjRoot a c) α)
    (hcop : IsCoprime N (polyDerivA a c)) :
    ∃ α' : QuadElt, α = QuadElt.smul N α' := by
  have hdiff : N ∣ polyDerivA a c * α.y := by
    have hsub : N ∣ phi c α - phi (conjRoot a c) α := dvd_sub h1 h2
    rw [conjRoot, phi_sub_conj] at hsub
    exact hsub
  obtain ⟨y', hy'⟩ := dvd_of_isCoprime_mul_left hcop hdiff
  obtain ⟨z, hz⟩ := h1
  refine ⟨⟨z - c * y', y'⟩, QuadElt.ext ?_ ?_⟩
  · dsimp [QuadElt.smul]
    dsimp [phi] at hz
    linear_combination hz - c * hy'
  · dsimp [QuadElt.smul]; exact hy'

/-! ## 4. Hensel lifting and uniqueness for any divisor `d ∣ a` -/

theorem isCoprime_dvd_polyDerivA_root0 {a d : ℕ} (hda : d ∣ a) :
    IsCoprime (d : ℤ) (polyDerivA a (root0 a)) := by
  obtain ⟨q, hq⟩ := hda
  refine ⟨-(q : ℤ), 1, ?_⟩
  rw [polyDerivA_root0, hq]; push_cast; ring

theorem isCoprime_pow_polyDerivA {a d : ℕ} (hda : d ∣ a) {c : ℤ}
    (hcongr : (d : ℤ) ∣ c - root0 a) (n : ℕ) :
    IsCoprime ((d : ℤ) ^ n) (polyDerivA a c) :=
  (isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hda)
    (polyDerivA_sub_dvd a hcongr)).pow_left

private theorem hensel_lift_succ {a d : ℕ} (hda : d ∣ a) :
    ∀ m : ℕ, ∃ c : ℤ, (d : ℤ) ^ (m + 1) ∣ polyA a c ∧ (d : ℤ) ∣ c - root0 a
  | 0 => by
    refine ⟨root0 a, ?_, by rw [sub_self]; exact dvd_zero _⟩
    rw [pow_one, polyA_root0]
    obtain ⟨q, hq⟩ := hda
    exact ⟨(q : ℤ) * (a : ℤ), by rw [hq]; push_cast; ring⟩
  | m + 1 => by
    obtain ⟨c, hc_poly, hc_congr⟩ := hensel_lift_succ hda m
    obtain ⟨q, hq⟩ := hc_poly
    have hcop_d : IsCoprime (d : ℤ) (polyDerivA a c) :=
      isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hda)
        (polyDerivA_sub_dvd a hc_congr)
    obtain ⟨v, u, huv⟩ := hcop_d
    set t : ℤ := (d : ℤ) ^ (m + 1) * (u * q)
    refine ⟨c - t, ?_, ?_⟩
    · refine ⟨q * v + (d : ℤ) ^ m * (u * q) ^ 2, ?_⟩
      have hexp : polyA a (c - t) = polyA a c - t * polyDerivA a c + t ^ 2 := by
        dsimp [polyA, polyDerivA]; ring
      have hpow1 : (d : ℤ) ^ (m + 2) = (d : ℤ) ^ (m + 1) * (d : ℤ) := by
        rw [pow_succ]
      have hpow2 : ((d : ℤ) ^ (m + 1)) ^ 2 = (d : ℤ) ^ (m + 2) * (d : ℤ) ^ m := by
        rw [← pow_mul, mul_comm (m + 1) 2,
            show 2 * (m + 1) = (m + 2) + m by omega, pow_add]
      dsimp only [t] at hexp ⊢
      linear_combination hexp + hq - (d : ℤ) ^ (m + 1) * q * huv
        + (u * q) ^ 2 * hpow2 - q * v * hpow1
    · obtain ⟨k, hk⟩ := hc_congr
      have hd_pow : (d : ℤ) ∣ (d : ℤ) ^ (m + 1) := dvd_pow_self (d : ℤ) (by omega)
      obtain ⟨w, hw⟩ := hd_pow
      refine ⟨k - w * (u * q), ?_⟩
      dsimp only [t]
      linear_combination hk - (u * q) * hw

/-- Hensel lift to arbitrary precision `d^n` for any `d ∣ a` (prime or
composite). -/
theorem hensel_lift {a d : ℕ} (hda : d ∣ a) :
    ∀ n : ℕ, ∃ c : ℤ, (d : ℤ) ^ n ∣ polyA a c ∧ (d : ℤ) ∣ c - root0 a
  | 0 => ⟨root0 a, by rw [pow_zero]; exact one_dvd _, by rw [sub_self]; exact dvd_zero _⟩
  | m + 1 => hensel_lift_succ hda m

/-- Uniqueness of Hensel lifts mod `d^n`: links any lift to concrete
certificate roots. -/
theorem hensel_unique {a d n : ℕ} (hda : d ∣ a) {c1 c2 : ℤ}
    (h1 : (d : ℤ) ^ n ∣ polyA a c1) (h2 : (d : ℤ) ^ n ∣ polyA a c2)
    (hc1 : (d : ℤ) ∣ c1 - root0 a) (hc2 : (d : ℤ) ∣ c2 - root0 a) :
    (d : ℤ) ^ n ∣ c1 - c2 := by
  have hprod : (d : ℤ) ^ n ∣ (c1 - c2) * (c1 + c2 - rOf a) := by
    have hsub : (d : ℤ) ^ n ∣ polyA a c1 - polyA a c2 := dvd_sub h1 h2
    have hfac : polyA a c1 - polyA a c2 = (c1 - c2) * (c1 + c2 - rOf a) := by
      dsimp [polyA]; ring
    rwa [hfac] at hsub
  have hsum_congr : (d : ℤ) ∣ (c1 + c2 - rOf a) - polyDerivA a (root0 a) := by
    have hadd := dvd_add hc1 hc2
    have heq : (c1 - root0 a) + (c2 - root0 a)
        = (c1 + c2 - rOf a) - polyDerivA a (root0 a) := by
      dsimp [polyDerivA]; ring
    rwa [heq] at hadd
  have hcop : IsCoprime ((d : ℤ) ^ n) (c1 + c2 - rOf a) :=
    (isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hda) hsum_congr).pow_left
  exact dvd_of_isCoprime_mul_right hcop hprod

/-! ## 5. Primitive-element prime dichotomy on H1 solutions -/

/-- Norm of `γ_u` on an H1 solution: `N(γ_u) = (a - 1) · a^(2k + 1)`.
-/
theorem norm_gammaElt {a b k : ℕ}
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    QuadElt.norm (rOf a) (sOf a) (gammaElt a b)
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1) := by
  have h4 := four_mul_norm (rOf a) (sOf a) (gammaElt a b)
  rw [trace_gammaElt, disc_eq, gammaElt_y] at h4
  have h4' : 4 * QuadElt.norm (rOf a) (sOf a) (gammaElt a b)
      = 4 * (((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1)) := by
    linear_combination h4 + ((a : ℤ) - 1) * hsol
  linarith

/-- General prime-power split: if `p^n ∣ N(α)`, `p^n ∣ f_a(c)`, and `p
∤ f_a'(c)·α.y`,
    then `p^n` divides either `φ_c(α)` or `φ_{c̄}(α)`. -/
theorem prime_pow_split_of_norm {a p n : ℕ} (hp : Nat.Prime p)
    {α : QuadElt} {c : ℤ}
    (hnorm : (p : ℤ) ^ n ∣ QuadElt.norm (rOf a) (sOf a) α)
    (hpoly : (p : ℤ) ^ n ∣ polyA a c)
    (hndvd_diff : ¬ ((p : ℤ) ∣ polyDerivA a c * α.y)) :
    (p : ℤ) ^ n ∣ phi c α ∨ (p : ℤ) ^ n ∣ phi (conjRoot a c) α := by
  have hprod : (p : ℤ) ^ n ∣ phi c α * phi (conjRoot a c) α := by
    have hEq := norm_eq_phi_mul (rOf a) (sOf a) c α
    obtain ⟨k1, hk1⟩ := hnorm
    obtain ⟨k2, hk2⟩ := hpoly
    refine ⟨k1 - k2 * α.y ^ 2, ?_⟩
    dsimp [polyA, conjRoot] at hk2 ⊢
    linear_combination -hEq + hk1 - α.y ^ 2 * hk2
  by_cases h1 : (p : ℤ) ∣ phi c α
  · left
    have h2 : ¬ ((p : ℤ) ∣ phi (conjRoot a c) α) := by
      intro h2'
      apply hndvd_diff
      have hsub : (p : ℤ) ∣ phi c α - phi (conjRoot a c) α := dvd_sub h1 h2'
      rw [conjRoot, phi_sub_conj] at hsub
      exact hsub
    exact dvd_of_isCoprime_mul_right (isCoprime_of_prime_not_dvd hp h2).pow_left hprod
  · right
    exact dvd_of_isCoprime_mul_left (isCoprime_of_prime_not_dvd hp h1).pow_left hprod

/-- H1 prime dichotomy: for any prime `p` with `p^e ∣ a` (`e ≥ 1`),
    `p^(e*(2k+1))` divides either `φ_c(γ_u)` or `φ_{c̄}(γ_u)`. -/
theorem gamma_split_at_prime {a b k p e : ℕ} (hp : Nat.Prime p)
    (he : 1 ≤ e) (hpe : p ^ e ∣ a)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {c : ℤ} (hpoly : (p : ℤ) ^ (e * (2 * k + 1)) ∣ polyA a c)
    (hcongr : (p : ℤ) ∣ c - root0 a) :
    (p : ℤ) ^ (e * (2 * k + 1)) ∣ phi c (gammaElt a b) ∨
    (p : ℤ) ^ (e * (2 * k + 1)) ∣ phi (conjRoot a c) (gammaElt a b) := by
  have hpa : p ∣ a := dvd_trans (dvd_pow_self p (by omega)) hpe
  have hcop : IsCoprime (p : ℤ) (polyDerivA a c) :=
    isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hpa)
      (polyDerivA_sub_dvd a hcongr)
  have hndvd : ¬ ((p : ℤ) ∣ polyDerivA a c * (gammaElt a b).y) := by
    rw [gammaElt_y, mul_one]
    exact not_dvd_of_isCoprime_prime hp hcop
  have hnorm : (p : ℤ) ^ (e * (2 * k + 1))
      ∣ QuadElt.norm (rOf a) (sOf a) (gammaElt a b) := by
    rw [norm_gammaElt hsol]
    have hpeZ : (p : ℤ) ^ e ∣ (a : ℤ) := by exact_mod_cast hpe
    have hpow : (p : ℤ) ^ (e * (2 * k + 1)) ∣ (a : ℤ) ^ (2 * k + 1) := by
      rw [pow_mul]
      exact pow_dvd_pow_of_dvd hpeZ (2 * k + 1)
    exact dvd_mul_of_dvd_right hpow _
  exact prime_pow_split_of_norm hp hnorm hpoly hndvd

/-- Mutual exclusivity of the two branches at any prime `p ∣ a`. -/
theorem gamma_split_exclusive {a b p : ℕ} (hp : Nat.Prime p) (hpa : p ∣ a)
    {c : ℤ} (hcongr : (p : ℤ) ∣ c - root0 a) :
    ¬ ((p : ℤ) ∣ phi c (gammaElt a b) ∧ (p : ℤ) ∣ phi (conjRoot a c) (gammaElt a b)) := by
  rintro ⟨h1, h2⟩
  have hcop : IsCoprime (p : ℤ) (polyDerivA a c) :=
    isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hpa)
      (polyDerivA_sub_dvd a hcongr)
  have hsub : (p : ℤ) ∣ phi c (gammaElt a b) - phi (conjRoot a c) (gammaElt a b) :=
    dvd_sub h1 h2
  rw [conjRoot, phi_sub_conj, gammaElt_y, mul_one] at hsub
  exact not_dvd_of_isCoprime_prime hp hcop hsub

/-! ## 6. Modular ideals `modIdeal`, principality witness, and CRT
lift -/

/-- Congruence ideal `{ α ∈ O_a : N ∣ φ_C(α) }` as an `IdealCert`. -/
def modIdeal (a N : ℕ) (hN : 0 < N) (C : ℤ) (hC : (N : ℤ) ∣ polyA a C) :
    IdealCert (rOf a) (sOf a) where
  N := N
  hN := hN
  mem := fun α => (N : ℤ) ∣ phi C α
  primitive := by
    intro m hm
    dsimp [phi] at hm
    simpa only [mul_zero, add_zero] using hm
  norm_dvd := by
    intro α hα
    have hEq := norm_eq_phi_mul (rOf a) (sOf a) C α
    obtain ⟨k1, hk1⟩ := hα
    obtain ⟨k2, hk2⟩ := hC
    refine ⟨k1 * phi (rOf a - C) α + k2 * α.y ^ 2, ?_⟩
    dsimp [polyA] at hk2
    linear_combination hEq + phi (rOf a - C) α * hk1 + α.y ^ 2 * hk2

/-- Any element `η ∈ modIdeal a N hN C hC` of exact norm `N` generates
the ideal. -/
theorem isPrincipal_of_mem_and_norm {a N : ℕ} (hN : 0 < N) {C : ℤ}
    (hC : (N : ℤ) ∣ polyA a C)
    (hcop : IsCoprime (N : ℤ) (polyDerivA a C))
    {η : QuadElt} (hmem : (N : ℤ) ∣ phi C η)
    (hnorm : QuadElt.norm (rOf a) (sOf a) η = (N : ℤ)) :
    (modIdeal a N hN C hC).IsPrincipal := by
  refine ⟨η, hnorm, fun β => ?_⟩
  dsimp only [modIdeal]
  constructor
  · intro hβ
    have h1 : (N : ℤ) ∣ phi C (QuadElt.mul (rOf a) (sOf a) β (QuadElt.conj (rOf a) η)) :=
      dvd_phi_mul_left hC hβ (QuadElt.conj (rOf a) η)
    have h2 : (N : ℤ) ∣ phi (conjRoot a C)
        (QuadElt.mul (rOf a) (sOf a) β (QuadElt.conj (rOf a) η)) := by
      have hCbar : (N : ℤ) ∣ polyA a (conjRoot a C) := by
        rw [polyA_conjRoot]; exact hC
      have hmem_bar : (N : ℤ) ∣ phi (conjRoot a C) (QuadElt.conj (rOf a) η) := by
        rw [phi_conj, show rOf a - conjRoot a C = C by dsimp [conjRoot]; ring]
        exact hmem
      exact dvd_phi_mul_right hCbar β hmem_bar
    obtain ⟨γ, hγ⟩ := dvd_of_phi_both h1 h2 hcop
    have hmul := congrArg (fun x => QuadElt.mul (rOf a) (sOf a) x η) hγ
    rw [QuadElt.mul_assoc, mul_comm_qe (rOf a) (sOf a) (QuadElt.conj (rOf a) η) η,
        QuadElt.mul_conj, hnorm, mul_comm_qe (rOf a) (sOf a) β ⟨(N : ℤ), 0⟩,
        ← smul_eq_mul, mul_smul_left, mul_comm_qe (rOf a) (sOf a) γ η] at hmul
    have hN0 : (N : ℤ) ≠ 0 := by exact_mod_cast (by omega : N ≠ 0)
    exact ⟨γ, smul_cancel hN0 hmul⟩
  · rintro ⟨γ, rfl⟩
    exact dvd_phi_mul_left hC hmem γ

/-- Principality of `modIdeal` depends only on `C (mod N)`. -/
theorem isPrincipal_modIdeal_iff_of_congr {a N : ℕ} (hN : 0 < N)
    {C1 C2 : ℤ} (hC1 : (N : ℤ) ∣ polyA a C1) (hC2 : (N : ℤ) ∣ polyA a C2)
    (hcongr : (N : ℤ) ∣ C1 - C2) :
    (modIdeal a N hN C1 hC1).IsPrincipal ↔ (modIdeal a N hN C2 hC2).IsPrincipal := by
  constructor
  · rintro ⟨α, hαN, hαmem⟩
    refine ⟨α, hαN, fun β => ?_⟩
    dsimp only [modIdeal] at hαmem ⊢
    exact (dvd_phi_iff_of_congr hcongr β).symm.trans (hαmem β)
  · rintro ⟨α, hαN, hαmem⟩
    refine ⟨α, hαN, fun β => ?_⟩
    dsimp only [modIdeal] at hαmem ⊢
    exact (dvd_phi_iff_of_congr hcongr β).trans (hαmem β)

/-- CRT combiner for coprime moduli `N1, N2`. -/
theorem crt_lift {a : ℕ} {N1 N2 C1 C2 : ℤ}
    (hcopN : IsCoprime N1 N2)
    (h1 : N1 ∣ polyA a C1) (h2 : N2 ∣ polyA a C2)
    (hcop1 : IsCoprime N1 (polyDerivA a C1))
    (hcop2 : IsCoprime N2 (polyDerivA a C2)) :
    ∃ C : ℤ, N1 * N2 ∣ polyA a C ∧ N1 ∣ C - C1 ∧ N2 ∣ C - C2 ∧
      IsCoprime (N1 * N2) (polyDerivA a C) := by
  have ⟨u, v, huv⟩ := hcopN
  set C : ℤ := C1 * (v * N2) + C2 * (u * N1)
  have hsub1 : N1 ∣ C - C1 :=
    ⟨(C2 - C1) * u, by dsimp only [C]; linear_combination C1 * huv⟩
  have hsub2 : N2 ∣ C - C2 :=
    ⟨(C1 - C2) * v, by dsimp only [C]; linear_combination C2 * huv⟩
  have hpoly1 : N1 ∣ polyA a C := by
    obtain ⟨k1, hk1⟩ := polyA_sub_dvd a hsub1
    obtain ⟨k2, hk2⟩ := h1
    exact ⟨k1 + k2, by linear_combination hk1 + hk2⟩
  have hpoly2 : N2 ∣ polyA a C := by
    obtain ⟨k1, hk1⟩ := polyA_sub_dvd a hsub2
    obtain ⟨k2, hk2⟩ := h2
    exact ⟨k1 + k2, by linear_combination hk1 + hk2⟩
  have hcop1' : IsCoprime N1 (polyDerivA a C) :=
    isCoprime_of_dvd_sub hcop1 (polyDerivA_sub_dvd a hsub1)
  have hcop2' : IsCoprime N2 (polyDerivA a C) :=
    isCoprime_of_dvd_sub hcop2 (polyDerivA_sub_dvd a hsub2)
  exact ⟨C, mul_dvd_of_isCoprime hcopN hpoly1 hpoly2, hsub1, hsub2,
    hcop1'.mul_left hcop2'⟩


/-! ## 7. Algebraic glue: `alphaElt`, trace-conjugate trick, and `ℕ` Bézout -/

/-- Conjugate of `ᾱ_a`: `α_a = conj(ᾱ_a)`, with `N(α_a) = a²` and `α_a·ᾱ_a = a²`. -/
def alphaElt (a : ℕ) : QuadElt := QuadElt.conj (rOf a) (alphaBar a)

theorem norm_alphaElt (a : ℕ) :
    QuadElt.norm (rOf a) (sOf a) (alphaElt a) = (a : ℤ) ^ 2 := by
  rw [alphaElt, QuadElt.norm_conj]
  exact (gamma_identities a 0).2.1

theorem powElt_int (r s c : ℤ) : ∀ n : ℕ, powElt r s ⟨c, 0⟩ n = ⟨c ^ n, 0⟩
  | 0 => by simp [powElt]
  | n + 1 => by
    rw [powElt, powElt_int r s c n]
    apply QuadElt.ext <;> dsimp [QuadElt.mul] <;> ring

theorem mul_alphaElt_alphaBar (a : ℕ) :
    QuadElt.mul (rOf a) (sOf a) (alphaElt a) (alphaBar a) = ⟨(a : ℤ) ^ 2, 0⟩ := by
  rw [alphaElt, mul_comm_qe, QuadElt.mul_conj]
  exact QuadElt.ext (gamma_identities a 0).2.1 rfl

theorem powElt_alphaElt_mul_alphaBar (a k : ℕ) :
    QuadElt.mul (rOf a) (sOf a)
      (powElt (rOf a) (sOf a) (alphaElt a) k)
      (powElt (rOf a) (sOf a) (alphaBar a) k) = ⟨(a : ℤ) ^ (2 * k), 0⟩ := by
  rw [← powElt_mul_distr, mul_alphaElt_alphaBar, powElt_int, ← pow_mul]

theorem powElt_conj_mul_self (r s : ℤ) (α : QuadElt) (n : ℕ) :
    QuadElt.mul r s (powElt r s (QuadElt.conj r α) n) (powElt r s α n)
      = ⟨(QuadElt.norm r s α) ^ n, 0⟩ := by
  rw [← powElt_mul_distr, mul_comm_qe, QuadElt.mul_conj, powElt_int]

theorem isCoprime_sub_one_of_dvd {a d : ℕ} (hda : d ∣ a) :
    IsCoprime ((a : ℤ) - 1) (d : ℤ) := by
  obtain ⟨q, hq⟩ := hda
  refine ⟨-1, (q : ℤ), ?_⟩
  have hqZ : (a : ℤ) = (d : ℤ) * (q : ℤ) := by exact_mod_cast hq
  linear_combination -hqZ

theorem smul_mul_of_isCoprime {N1 N2 : ℤ} {α : QuadElt}
    (hcop : IsCoprime N1 N2)
    (h1 : ∃ β1, α = QuadElt.smul N1 β1)
    (h2 : ∃ β2, α = QuadElt.smul N2 β2) :
    ∃ β, α = QuadElt.smul (N1 * N2) β := by
  obtain ⟨β1, hβ1⟩ := h1
  obtain ⟨β2, hβ2⟩ := h2
  have hx : N1 * N2 ∣ α.x :=
    mul_dvd_of_isCoprime hcop ⟨β1.x, congrArg QuadElt.x hβ1⟩ ⟨β2.x, congrArg QuadElt.x hβ2⟩
  have hy : N1 * N2 ∣ α.y :=
    mul_dvd_of_isCoprime hcop ⟨β1.y, congrArg QuadElt.y hβ1⟩ ⟨β2.y, congrArg QuadElt.y hβ2⟩
  obtain ⟨x', hx'⟩ := hx
  obtain ⟨y', hy'⟩ := hy
  exact ⟨⟨x', y'⟩, QuadElt.ext hx' hy'⟩

theorem smul_of_isCoprime_smul {N M : ℤ} {α : QuadElt}
    (hcop : IsCoprime N M) (h : ∃ β, QuadElt.smul M α = QuadElt.smul N β) :
    ∃ α', α = QuadElt.smul N α' := by
  obtain ⟨β, hβ⟩ := h
  have hx : N ∣ α.x := dvd_of_isCoprime_mul_left hcop ⟨β.x, congrArg QuadElt.x hβ⟩
  have hy : N ∣ α.y := dvd_of_isCoprime_mul_left hcop ⟨β.y, congrArg QuadElt.y hβ⟩
  obtain ⟨x', hx'⟩ := hx
  obtain ⟨y', hy'⟩ := hy
  exact ⟨⟨x', y'⟩, QuadElt.ext hx' hy'⟩

theorem dvd_phi_cancel_smul {N M C : ℤ} {α : QuadElt} (hN : N ≠ 0)
    (h : N * M ∣ phi C (QuadElt.smul N α)) : M ∣ phi C α := by
  rw [phi_smul] at h
  obtain ⟨k, hk⟩ := h
  exact ⟨k, mul_left_cancel₀ hN (by linear_combination hk)⟩

/-- `γ·α + γ·ᾱ = Tr(α)·γ`, eliminating parity-split `betaSame` formulas. -/
theorem add_mul_conj_eq_smul_trace (r s : ℤ) (γ α : QuadElt) :
    QuadElt.add (QuadElt.mul r s γ α) (QuadElt.mul r s γ (QuadElt.conj r α))
      = QuadElt.smul (QuadElt.trace r α) γ := by
  ext <;> dsimp [QuadElt.add, QuadElt.mul, QuadElt.conj, QuadElt.smul, QuadElt.trace] <;> ring

theorem trace_gamma1 (a : ℕ) : QuadElt.trace (rOf a) (gamma1 a) = (a : ℤ) - 1 := by
  unfold gamma1
  rw [trace_gammaElt]
  ring

theorem mul_gamma1_dvd_of_conj {a : ℕ} {γ : QuadElt}
    (h : ∃ β, QuadElt.mul (rOf a) (sOf a) γ (QuadElt.conj (rOf a) (gamma1 a))
      = QuadElt.smul ((a : ℤ) - 1) β) :
    ∃ β', QuadElt.mul (rOf a) (sOf a) γ (gamma1 a) = QuadElt.smul ((a : ℤ) - 1) β' := by
  obtain ⟨β, hβ⟩ := h
  have hsum := add_mul_conj_eq_smul_trace (rOf a) (sOf a) γ (gamma1 a)
  rw [trace_gamma1, hβ] at hsum
  refine ⟨QuadElt.sub γ β, QuadElt.ext ?_ ?_⟩
  · have hx := congrArg QuadElt.x hsum
    dsimp [QuadElt.add, QuadElt.smul, QuadElt.sub] at hx ⊢
    linear_combination hx
  · have hy := congrArg QuadElt.y hsum
    dsimp [QuadElt.add, QuadElt.smul, QuadElt.sub] at hy ⊢
    linear_combination hy

theorem mul_conj_gamma1_of_conj (a b : ℕ) :
    ∃ β, QuadElt.mul (rOf a) (sOf a)
        (QuadElt.conj (rOf a) (gammaElt a b)) (QuadElt.conj (rOf a) (gamma1 a))
      = QuadElt.smul ((a : ℤ) - 1) β := by
  have hsum := add_mul_conj_eq_smul_trace (rOf a) (sOf a)
    (QuadElt.conj (rOf a) (gammaElt a b)) (gamma1 a)
  rw [trace_gamma1, (gamma_identities a b).2.2.2.2.2] at hsum
  refine ⟨QuadElt.sub (QuadElt.conj (rOf a) (gammaElt a b)) (betaPlus a b), QuadElt.ext ?_ ?_⟩
  · have hx := congrArg QuadElt.x hsum
    dsimp [QuadElt.add, QuadElt.smul, QuadElt.sub] at hx ⊢
    linear_combination hx
  · have hy := congrArg QuadElt.y hsum
    dsimp [QuadElt.add, QuadElt.smul, QuadElt.sub] at hy ⊢
    linear_combination hy

theorem dvd_phi_alphaBar_of_sq {a d : ℕ} (hda : d ∣ a) {C : ℤ}
    (hpoly : (d : ℤ) ^ 2 ∣ polyA a C) (hcongr : (d : ℤ) ∣ C - root0 a) :
    (d : ℤ) ^ 2 ∣ phi C (alphaBar a) := by
  have hpoly0 : (d : ℤ) ^ 2 ∣ polyA a (root0 a) := by
    rw [polyA_root0]
    have hdZ : (d : ℤ) ∣ (a : ℤ) := by exact_mod_cast hda
    exact pow_dvd_pow_of_dvd hdZ 2
  have hC2 : (d : ℤ) ^ 2 ∣ C - root0 a :=
    hensel_unique hda hpoly hpoly0 hcongr (by rw [sub_self]; exact dvd_zero _)
  rw [dvd_phi_iff_of_congr hC2, phi_root0_alphaBar]
  exact dvd_zero _

theorem dvd_phi_conj_alphaElt_of_sq {a d : ℕ} (hda : d ∣ a) {C : ℤ}
    (hpoly : (d : ℤ) ^ 2 ∣ polyA a C) (hcongr : (d : ℤ) ∣ C - root0 a) :
    (d : ℤ) ^ 2 ∣ phi (conjRoot a C) (alphaElt a) := by
  rw [alphaElt, phi_conj, show rOf a - conjRoot a C = C by dsimp [conjRoot]; ring]
  exact dvd_phi_alphaBar_of_sq hda hpoly hcongr

theorem dvd_phi_gamma1_of_dvd {a d : ℕ} (hda : d ∣ a) {C : ℤ}
    (hcongr : (d : ℤ) ∣ C - root0 a) : (d : ℤ) ∣ phi C (gamma1 a) := by
  rw [dvd_phi_iff_of_congr hcongr, phi_root0_gamma1]
  exact_mod_cast hda

theorem dvd_phi_conj_gamma1_of_dvd {a d : ℕ} (hda : d ∣ a) {C : ℤ}
    (hcongr : (d : ℤ) ∣ C - root0 a) :
    (d : ℤ) ∣ phi (conjRoot a C) (QuadElt.conj (rOf a) (gamma1 a)) := by
  rw [phi_conj, show rOf a - conjRoot a C = C by dsimp [conjRoot]; ring]
  exact dvd_phi_gamma1_of_dvd hda hcongr

/-- Positive `ℕ` Bézout identity: `gcd M t ∣ s` yields `x ≥ 1, y` with `x * M = y * t + s`. -/
theorem exists_nat_bezout {M t s : ℕ} (hM : 0 < M) (ht : 0 < t) (hs : 1 ≤ s)
    (hdvd : Nat.gcd M t ∣ s) :
    ∃ x y : ℕ, 1 ≤ x ∧ x * M = y * t + s := by
  obtain ⟨q, hq⟩ := hdvd
  have hbez := Nat.gcd_eq_gcd_ab M t
  set u : ℤ := Nat.gcdA M t * (q : ℤ)
  set v : ℤ := Nat.gcdB M t * (q : ℤ)
  have hsZ : (s : ℤ) = (M : ℤ) * u + (t : ℤ) * v := by
    have hqZ : (s : ℤ) = (Nat.gcd M t : ℤ) * (q : ℤ) := by exact_mod_cast hq
    dsimp only [u, v]
    linear_combination hqZ + (q : ℤ) * hbez
  set K : ℤ := (u.natAbs : ℤ) + (v.natAbs : ℤ) + 1
  have hu_le : -(u.natAbs : ℤ) ≤ u := by rcases Int.natAbs_eq u with h | h <;> omega
  have hv_le : v ≤ (v.natAbs : ℤ) := by rcases Int.natAbs_eq v with h | h <;> omega
  have hKt : K ≤ K * (t : ℤ) := by
    simpa only [mul_one] using
      mul_le_mul_of_nonneg_left (by omega : (1 : ℤ) ≤ t) (by omega : 0 ≤ K)
  have hKM : K ≤ K * (M : ℤ) := by
    simpa only [mul_one] using
      mul_le_mul_of_nonneg_left (by omega : (1 : ℤ) ≤ M) (by omega : 0 ≤ K)
  have hx_nn : 0 ≤ u + K * (t : ℤ) := by omega
  have hy_nn : 0 ≤ K * (M : ℤ) - v := by omega
  set x : ℕ := (u + K * (t : ℤ)).toNat
  set y : ℕ := (K * (M : ℤ) - v).toNat
  have hxZ : (x : ℤ) = u + K * (t : ℤ) := Int.toNat_of_nonneg hx_nn
  have hyZ : (y : ℤ) = K * (M : ℤ) - v := Int.toNat_of_nonneg hy_nn
  have heqZ : (x : ℤ) * (M : ℤ) = (y : ℤ) * (t : ℤ) + (s : ℤ) := by
    linear_combination (M : ℤ) * hxZ - (t : ℤ) * hyZ - hsZ
  have heq : x * M = y * t + s := by exact_mod_cast heqZ
  have hx1 : 1 ≤ x := by
    rcases Nat.eq_zero_or_pos x with hx0 | hpos
    · rw [hx0, Nat.zero_mul] at heq; omega
    · exact hpos
  exact ⟨x, y, hx1, heq⟩

/-! ## 8. Master Theorem 1: Aligned Collapse (Prime Powers + Composite Pattern 1) -/

/-- Core aligned collapse for either `γ = γ_u` or `γ = conj(γ_u)`. -/
theorem aligned_eq_of_dvd_phi_core {a k : ℕ} (ha : 3 ≤ a) {γ : QuadElt} {C : ℤ}
    (hN : QuadElt.norm (rOf a) (sOf a) γ = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1))
    (hbeta : ∃ β, QuadElt.mul (rOf a) (sOf a) γ (QuadElt.conj (rOf a) (gamma1 a))
      = QuadElt.smul ((a : ℤ) - 1) β)
    (hpoly : (a : ℤ) ^ (2 * k + 1) ∣ polyA a C)
    (hcongr : (a : ℤ) ∣ C - root0 a)
    (hphi : (a : ℤ) ^ (2 * k + 1) ∣ phi C γ) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      γ = QuadElt.mul (rOf a) (sOf a) ζ
        (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
          (powElt (rOf a) (sOf a) (alphaBar a) k)) := by
  have ha0 : (a : ℤ) ≠ 0 := by omega
  have ha2k0 : (a : ℤ) ^ (2 * k) ≠ 0 := pow_ne_zero (2 * k) ha0
  have ha10 : (a : ℤ) - 1 ≠ 0 := by omega
  have hprod0 : ((a : ℤ) - 1) * (a : ℤ) ≠ 0 := mul_ne_zero ha10 ha0
  set P := QuadElt.mul (rOf a) (sOf a) γ (powElt (rOf a) (sOf a) (alphaElt a) k)
  -- Step 1: a^(2k) divides P under both φ_C and φ_{C̄}.
  have hP_pos : (a : ℤ) ^ (2 * k + 1) ∣ phi C P :=
    dvd_phi_mul_left hpoly hphi _
  have hP_pos2k : (a : ℤ) ^ (2 * k) ∣ phi C P :=
    dvd_trans (pow_dvd_pow (a : ℤ) (by omega : 2 * k ≤ 2 * k + 1)) hP_pos
  have hP_neg2k : (a : ℤ) ^ (2 * k) ∣ phi (conjRoot a C) P := by
    cases k with
    | zero => rw [pow_zero]; exact one_dvd _
    | succ k' =>
      have hpoly2 : (a : ℤ) ^ 2 ∣ polyA a C :=
        dvd_trans (pow_dvd_pow (a : ℤ) (by omega : 2 ≤ 2 * (k' + 1) + 1)) hpoly
      have hα := dvd_phi_conj_alphaElt_of_sq (dvd_refl a) hpoly2 hcongr
      have hpoly_bar : ((a : ℤ) ^ 2) ^ (k' + 1) ∣ polyA a (conjRoot a C) := by
        rw [polyA_conjRoot, ← pow_mul]
        exact dvd_trans (pow_dvd_pow (a : ℤ) (by omega : 2 * (k' + 1) ≤ 2 * (k' + 1) + 1)) hpoly
      have hpow : (a : ℤ) ^ (2 * (k' + 1))
          ∣ phi (conjRoot a C) (powElt (rOf a) (sOf a) (alphaElt a) (k' + 1)) := by
        rw [pow_mul]
        exact dvd_phi_pow_of_dvd (k' + 1) hpoly_bar hα
      have hpoly_bar' : (a : ℤ) ^ (2 * (k' + 1)) ∣ polyA a (conjRoot a C) := by
        rwa [← pow_mul] at hpoly_bar
      exact dvd_phi_mul_right hpoly_bar' γ hpow
  obtain ⟨η, hη⟩ := dvd_of_phi_both hP_pos2k hP_neg2k
    (isCoprime_pow_polyDerivA (dvd_refl a) hcongr (2 * k))
  -- Step 2: N(η) = (a - 1) * a and a ∣ phi C η.
  have hη_norm : QuadElt.norm (rOf a) (sOf a) η = ((a : ℤ) - 1) * (a : ℤ) := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hη
    dsimp only [P] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, norm_alphaElt, QuadElt.norm_smul] at h1
    have hpow_eq : ((a : ℤ) ^ (2 * k)) ^ 2 * QuadElt.norm (rOf a) (sOf a) η
        = ((a : ℤ) ^ (2 * k)) ^ 2 * (((a : ℤ) - 1) * (a : ℤ)) := by
      have hp1 : ((a : ℤ) ^ (2 * k)) ^ 2 * (a : ℤ)
          = (a : ℤ) ^ (2 * k + 1) * ((a : ℤ) ^ 2) ^ k := by
        rw [← pow_mul, ← pow_mul, ← pow_succ, ← pow_add]
        congr 1; omega
      linear_combination -h1 + ((a : ℤ) - 1) * hp1
    exact mul_left_cancel₀ (pow_ne_zero 2 ha2k0) hpow_eq
  have hη_phi : (a : ℤ) ∣ phi C η := by
    rw [hη, show (a : ℤ) ^ (2 * k + 1) = (a : ℤ) ^ (2 * k) * (a : ℤ) by rw [pow_succ]] at hP_pos
    exact dvd_phi_cancel_smul ha2k0 hP_pos
  -- Step 3: (a - 1) * a divides η * conj(γ₁).
  set Q := QuadElt.mul (rOf a) (sOf a) η (QuadElt.conj (rOf a) (gamma1 a))
  have hpoly1 : (a : ℤ) ∣ polyA a C :=
    dvd_trans (dvd_pow_self (a : ℤ) (by omega)) hpoly
  have hQ_a : ∃ w1, Q = QuadElt.smul (a : ℤ) w1 := by
    have h1 : (a : ℤ) ∣ phi C Q := dvd_phi_mul_left hpoly1 hη_phi _
    have h2 : (a : ℤ) ∣ phi (conjRoot a C) Q := by
      have hpoly1_bar : (a : ℤ) ∣ polyA a (conjRoot a C) := by rwa [polyA_conjRoot]
      exact dvd_phi_mul_right hpoly1_bar η (dvd_phi_conj_gamma1_of_dvd (dvd_refl a) hcongr)
    exact dvd_of_phi_both h1 h2
      (by simpa only [pow_one] using isCoprime_pow_polyDerivA (dvd_refl a) hcongr 1)
  have hQ_a1 : ∃ w2, Q = QuadElt.smul ((a : ℤ) - 1) w2 := by
    obtain ⟨β, hβ⟩ := hbeta
    have hmul : QuadElt.smul ((a : ℤ) ^ (2 * k)) Q
        = QuadElt.smul ((a : ℤ) - 1)
            (QuadElt.mul (rOf a) (sOf a) β (powElt (rOf a) (sOf a) (alphaElt a) k)) := by
      dsimp only [Q]
      rw [← mul_smul_left, ← hη]
      dsimp only [P]
      rw [QuadElt.mul_assoc, mul_comm_qe (rOf a) (sOf a)
          (powElt (rOf a) (sOf a) (alphaElt a) k) (QuadElt.conj (rOf a) (gamma1 a)),
          ← QuadElt.mul_assoc, hβ, mul_smul_left]
    exact smul_of_isCoprime_smul (isCoprime_sub_one_of_dvd (dvd_refl a)).pow_right ⟨_, hmul⟩
  obtain ⟨ζ, hζ⟩ := smul_mul_of_isCoprime (isCoprime_sub_one_of_dvd (dvd_refl a)) hQ_a1 hQ_a
  -- Step 4: N(ζ) = 1 and cancel γ₁, α_a^k to recover γ = ζ·γ₁·ᾱ_a^k.
  have hζ_norm : QuadElt.norm (rOf a) (sOf a) ζ = 1 := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hζ
    dsimp only [Q] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj,
        (gamma_identities a 0).1, QuadElt.norm_smul] at h1
    have h2 : (((a : ℤ) - 1) * (a : ℤ)) ^ 2 * QuadElt.norm (rOf a) (sOf a) ζ
        = (((a : ℤ) - 1) * (a : ℤ)) ^ 2 * 1 := by linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 hprod0) h2
  have hη_eq : η = QuadElt.mul (rOf a) (sOf a) ζ (gamma1 a) := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf a) (sOf a) x (gamma1 a)) hζ
    dsimp only [Q] at h1
    rw [QuadElt.mul_assoc, mul_comm_qe (rOf a) (sOf a) (QuadElt.conj (rOf a) (gamma1 a)) (gamma1 a),
        QuadElt.mul_conj, (gamma_identities a 0).1,
        mul_comm_qe (rOf a) (sOf a) η ⟨((a : ℤ) - 1) * (a : ℤ), 0⟩,
        ← smul_eq_mul, mul_smul_left] at h1
    exact smul_cancel hprod0 h1
  have hγ_eq : γ = QuadElt.mul (rOf a) (sOf a) ζ
      (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
        (powElt (rOf a) (sOf a) (alphaBar a) k)) := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf a) (sOf a) x
      (powElt (rOf a) (sOf a) (alphaBar a) k)) hη
    dsimp only [P] at h1
    rw [QuadElt.mul_assoc, powElt_alphaElt_mul_alphaBar,
        mul_comm_qe (rOf a) (sOf a) γ ⟨(a : ℤ) ^ (2 * k), 0⟩,
        ← smul_eq_mul, mul_smul_left, hη_eq, QuadElt.mul_assoc] at h1
    exact smul_cancel ha2k0 h1
  exact ⟨ζ, hζ_norm, hγ_eq⟩

/-- Master Theorem 1 (`+` branch): `a^(2k+1) ∣ phi C γ_u` implies aligned. -/
theorem aligned_eq_of_dvd_phi_pos {a b k : ℕ} (ha : 3 ≤ a)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {C : ℤ} (hpoly : (a : ℤ) ^ (2 * k + 1) ∣ polyA a C)
    (hcongr : (a : ℤ) ∣ C - root0 a)
    (hphi : (a : ℤ) ^ (2 * k + 1) ∣ phi C (gammaElt a b)) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      gammaElt a b = QuadElt.mul (rOf a) (sOf a) ζ
        (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
          (powElt (rOf a) (sOf a) (alphaBar a) k)) :=
  aligned_eq_of_dvd_phi_core ha (norm_gammaElt hsol)
    ⟨betaMinus a b, (gamma_identities a b).2.2.2.2.1⟩ hpoly hcongr hphi

/-- Master Theorem 1 (`-` branch): `a^(2k+1) ∣ phi (conjRoot a C) γ_u` implies aligned. -/
theorem aligned_eq_of_dvd_phi_neg {a b k : ℕ} (ha : 3 ≤ a)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {C : ℤ} (hpoly : (a : ℤ) ^ (2 * k + 1) ∣ polyA a C)
    (hcongr : (a : ℤ) ∣ C - root0 a)
    (hphi : (a : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a C) (gammaElt a b)) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      QuadElt.conj (rOf a) (gammaElt a b) = QuadElt.mul (rOf a) (sOf a) ζ
        (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
          (powElt (rOf a) (sOf a) (alphaBar a) k)) := by
  have hN : QuadElt.norm (rOf a) (sOf a) (QuadElt.conj (rOf a) (gammaElt a b))
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1) := by
    rw [QuadElt.norm_conj]; exact norm_gammaElt hsol
  have hphi' : (a : ℤ) ^ (2 * k + 1) ∣ phi C (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj]; exact hphi
  exact aligned_eq_of_dvd_phi_core ha hN (mul_conj_gamma1_of_conj a b) hpoly hcongr hphi'

/-- Prime-power corollary: every H1 solution at `a = p^e ≥ 3` is unconditionally aligned. -/
theorem aligned_eq_of_prime_power {a b k p e : ℕ} (ha : 3 ≤ a)
    (hp : Nat.Prime p) (he : 1 ≤ e) (hape : a = p ^ e)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      (gammaElt a b = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)) ∨
       QuadElt.conj (rOf a) (gammaElt a b)
         = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k))) := by
  obtain ⟨C, hpoly, hcongr⟩ := hensel_lift (dvd_refl a) (2 * k + 1)
  have hpa : p ∣ a := by
    rw [hape]; exact dvd_pow_self p (by omega)
  have hpe_a : p ^ e ∣ a := by rw [hape]
  have haZ : (a : ℤ) = (p : ℤ) ^ e := by exact_mod_cast hape
  have hpoly_p : (p : ℤ) ^ (e * (2 * k + 1)) ∣ polyA a C := by
    rwa [haZ, ← pow_mul] at hpoly
  have hcongr_p : (p : ℤ) ∣ C - root0 a :=
    dvd_trans (by exact_mod_cast hpa : (p : ℤ) ∣ (a : ℤ)) hcongr
  rcases gamma_split_at_prime hp he hpe_a hsol hpoly_p hcongr_p with hpos | hneg
  · have hpos_a : (a : ℤ) ^ (2 * k + 1) ∣ phi C (gammaElt a b) := by
      rwa [haZ, ← pow_mul]
    obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_pos ha hsol hpoly hcongr hpos_a
    exact ⟨ζ, hζN, Or.inl hζeq⟩
  · have hneg_a : (a : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a C) (gammaElt a b) := by
      rwa [haZ, ← pow_mul]
    obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_neg ha hsol hpoly hcongr hneg_a
    exact ⟨ζ, hζN, Or.inr hζeq⟩

/-! ## 9. Master Theorem 2: Unified Order-Divisibility & Rule A Kill -/

/-- From a non-aligned split `a = A * B` (`A+`, `B-` on `γ`), construct `ρ ∈ 𝔄^(2M)`
    with exact norm `A^(2M)`, `M = 2k + 1`. -/
theorem exists_rho_of_split {a k A B : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B) {γ : QuadElt} {CA CB : ℤ}
    (hN : QuadElt.norm (rOf a) (sOf a) γ = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1))
    (hbeta : ∃ β, QuadElt.mul (rOf a) (sOf a) γ (QuadElt.conj (rOf a) (gamma1 a))
      = QuadElt.smul ((a : ℤ) - 1) β)
    (hCA_poly : (A : ℤ) ^ (2 * (2 * k + 1)) ∣ polyA a CA)
    (hCA_congr : (A : ℤ) ∣ CA - root0 a)
    (hCB_poly : (B : ℤ) ^ (2 * k + 2) ∣ polyA a CB)
    (hCB_congr : (B : ℤ) ∣ CB - root0 a)
    (hA : (A : ℤ) ^ (2 * k + 1) ∣ phi CA γ)
    (hB : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) γ) :
    ∃ ρ : QuadElt,
      QuadElt.norm (rOf a) (sOf a) ρ = (A : ℤ) ^ (2 * (2 * k + 1)) ∧
      (A : ℤ) ^ (2 * (2 * k + 1)) ∣ phi CA ρ := by
  have hAa : A ∣ a := ⟨B, hAB⟩
  have hBa : B ∣ a := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  have hA0 : (A : ℤ) ≠ 0 := by
    intro h0
    have hA_nat : A = 0 := by exact_mod_cast h0
    rw [hA_nat, Nat.zero_mul] at hAB; omega
  have hB0 : (B : ℤ) ≠ 0 := by
    intro h0
    have hB_nat : B = 0 := by exact_mod_cast h0
    rw [hB_nat, Nat.mul_zero] at hAB; omega
  have ha10 : (a : ℤ) - 1 ≠ 0 := by omega
  have haZ : (a : ℤ) = (A : ℤ) * (B : ℤ) := by exact_mod_cast hAB
  have hcopAB_Z : IsCoprime (A : ℤ) (B : ℤ) := hcopAB.isCoprime
  -- Step 1: Norm of β is a^(2k+2), and A ∣ β yielding δ with N(δ) = A^(2k) * B^(2k+2).
  obtain ⟨β, hβ⟩ := hbeta
  have hβ_norm : QuadElt.norm (rOf a) (sOf a) β = (a : ℤ) ^ (2 * k + 2) := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hβ
    rw [QuadElt.norm_mul, hN, QuadElt.norm_conj,
        (gamma_identities a 0).1, QuadElt.norm_smul] at h1
    have hpow : (a : ℤ) ^ (2 * k + 2) = (a : ℤ) ^ (2 * k + 1) * (a : ℤ) := by
      rw [show 2 * k + 2 = (2 * k + 1) + 1 by omega, pow_succ]
    have h2 : ((a : ℤ) - 1) ^ 2 * QuadElt.norm (rOf a) (sOf a) β
        = ((a : ℤ) - 1) ^ 2 * (a : ℤ) ^ (2 * k + 2) := by
      linear_combination -h1 + ((a : ℤ) - 1) ^ 2 * hpow
    exact mul_left_cancel₀ (pow_ne_zero 2 ha10) h2
  have hCA_polyM : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA :=
    dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * k + 1 ≤ 2 * (2 * k + 1))) hCA_poly
  have hCA_poly1 : (A : ℤ) ∣ polyA a CA :=
    dvd_trans (dvd_pow_self (A : ℤ) (by omega)) hCA_polyM
  have hβ_A_pos : (A : ℤ) ^ (2 * k + 1) ∣ phi CA β := by
    have h1 : (A : ℤ) ^ (2 * k + 1) ∣ phi CA (QuadElt.smul ((a : ℤ) - 1) β) := by
      rw [← hβ]; exact dvd_phi_mul_left hCA_polyM hA _
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hAa).symm.pow_left h1
  have hβ_A_neg : (A : ℤ) ∣ phi (conjRoot a CA) β := by
    have hpoly1_bar : (A : ℤ) ∣ polyA a (conjRoot a CA) := by rwa [polyA_conjRoot]
    have h1 : (A : ℤ) ∣ phi (conjRoot a CA) (QuadElt.smul ((a : ℤ) - 1) β) := by
      rw [← hβ]
      exact dvd_phi_mul_right hpoly1_bar γ (dvd_phi_conj_gamma1_of_dvd hAa hCA_congr)
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hAa).symm h1
  obtain ⟨δ, hδ⟩ := dvd_of_phi_both
    (dvd_trans (dvd_pow_self (A : ℤ) (by omega)) hβ_A_pos)
    hβ_A_neg (by simpa only [pow_one] using isCoprime_pow_polyDerivA hAa hCA_congr 1)
  have hδ_A : (A : ℤ) ^ (2 * k) ∣ phi CA δ := by
    rw [hδ, show (A : ℤ) ^ (2 * k + 1) = (A : ℤ) * (A : ℤ) ^ (2 * k) by
      rw [pow_succ, mul_comm]] at hβ_A_pos
    exact dvd_phi_cancel_smul hA0 hβ_A_pos
  have hδ_B : (B : ℤ) ^ (2 * k + 2) ∣ phi (conjRoot a CB) δ := by
    have hpolyB_bar : (B : ℤ) ^ (2 * k + 1) * (B : ℤ) ∣ polyA a (conjRoot a CB) := by
      rw [polyA_conjRoot, ← pow_succ]; exact hCB_poly
    have h1 : (B : ℤ) ^ (2 * k + 2) ∣ phi (conjRoot a CB) (QuadElt.smul ((a : ℤ) - 1) β) := by
      rw [← hβ, show 2 * k + 2 = (2 * k + 1) + 1 by omega, pow_succ]
      exact dvd_phi_mul_of_dvd hpolyB_bar hB (dvd_phi_conj_gamma1_of_dvd hBa hCB_congr)
    rw [hδ, smul_mul_smul, phi_smul] at h1
    have hcop1 : IsCoprime ((B : ℤ) ^ (2 * k + 2)) ((a : ℤ) - 1) :=
      (isCoprime_sub_one_of_dvd hBa).symm.pow_left
    have hcop2 : IsCoprime ((B : ℤ) ^ (2 * k + 2)) (A : ℤ) :=
      hcopAB_Z.symm.pow_left
    exact dvd_of_isCoprime_mul_left (hcop1.mul_right hcop2) h1
  -- Step 2: B^(2k+2) divides δ * ᾱ_a^(k+1), yielding ρ.
  set W := QuadElt.mul (rOf a) (sOf a) δ (powElt (rOf a) (sOf a) (alphaBar a) (k + 1))
  have hW_B_neg : (B : ℤ) ^ (2 * k + 2) ∣ phi (conjRoot a CB) W := by
    have hpolyB_bar : (B : ℤ) ^ (2 * k + 2) ∣ polyA a (conjRoot a CB) := by
      rwa [polyA_conjRoot]
    exact dvd_phi_mul_left hpolyB_bar hδ_B _
  have hW_B_pos : (B : ℤ) ^ (2 * k + 2) ∣ phi CB W := by
    have hpolyB2 : (B : ℤ) ^ 2 ∣ polyA a CB :=
      dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 ≤ 2 * k + 2)) hCB_poly
    have hαB := dvd_phi_alphaBar_of_sq hBa hpolyB2 hCB_congr
    have hpoly_pow : ((B : ℤ) ^ 2) ^ (k + 1) ∣ polyA a CB := by
      rw [← pow_mul, show 2 * (k + 1) = 2 * k + 2 by omega]; exact hCB_poly
    have hpow : (B : ℤ) ^ (2 * k + 2)
        ∣ phi CB (powElt (rOf a) (sOf a) (alphaBar a) (k + 1)) := by
      rw [show 2 * k + 2 = 2 * (k + 1) by omega, pow_mul]
      exact dvd_phi_pow_of_dvd (k + 1) hpoly_pow hαB
    exact dvd_phi_mul_right hCB_poly δ hpow
  obtain ⟨ρ, hρ⟩ := dvd_of_phi_both hW_B_pos hW_B_neg
    (isCoprime_pow_polyDerivA hBa hCB_congr (2 * k + 2))
  -- Step 3: Check N(ρ) = A^(2M) and A^(2M) ∣ phi CA ρ.
  have hρ_norm : QuadElt.norm (rOf a) (sOf a) ρ = (A : ℤ) ^ (2 * (2 * k + 1)) := by
    have hδ_norm : (A : ℤ) ^ 2 * QuadElt.norm (rOf a) (sOf a) δ
        = (A : ℤ) ^ (2 * k + 2) * (B : ℤ) ^ (2 * k + 2) := by
      have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hδ
      rw [hβ_norm, QuadElt.norm_smul, haZ, mul_pow] at h1
      exact h1.symm
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hρ
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, (gamma_identities a 0).2.1,
        QuadElt.norm_smul, haZ, mul_pow] at h1
    have hscale : (A : ℤ) ^ 2 * ((B : ℤ) ^ (2 * k + 2)) ^ 2 * QuadElt.norm (rOf a) (sOf a) ρ
        = (A : ℤ) ^ 2 * ((B : ℤ) ^ (2 * k + 2)) ^ 2 * (A : ℤ) ^ (2 * (2 * k + 1)) := by
      have hpA : (A : ℤ) ^ (2 * k + 2) * ((A : ℤ) ^ 2) ^ (k + 1)
          = (A : ℤ) ^ 2 * (A : ℤ) ^ (2 * (2 * k + 1)) := by
        rw [← pow_mul, ← pow_add, ← pow_add]; congr 1; omega
      have hpB : (B : ℤ) ^ (2 * k + 2) * ((B : ℤ) ^ 2) ^ (k + 1)
          = ((B : ℤ) ^ (2 * k + 2)) ^ 2 := by
        rw [← pow_mul, ← pow_mul, ← pow_add]; congr 1; omega
      have hmp : ((A : ℤ) ^ 2 * (B : ℤ) ^ 2) ^ (k + 1)
          = ((A : ℤ) ^ 2) ^ (k + 1) * ((B : ℤ) ^ 2) ^ (k + 1) := mul_pow _ _ _
      linear_combination -(A : ℤ) ^ 2 * h1 + ((A : ℤ) ^ 2 * (B : ℤ) ^ 2) ^ (k + 1) * hδ_norm
        + ((B : ℤ) ^ (2 * k + 2)) ^ 2 * hpA
        + (A : ℤ) ^ (2 * k + 2) * ((A : ℤ) ^ 2) ^ (k + 1) * hpB
        + ((A : ℤ) ^ (2 * k + 2) * (B : ℤ) ^ (2 * k + 2)) * hmp
    have hne : (A : ℤ) ^ 2 * ((B : ℤ) ^ (2 * k + 2)) ^ 2 ≠ 0 :=
      mul_ne_zero (pow_ne_zero 2 hA0) (pow_ne_zero 2 (pow_ne_zero _ hB0))
    exact mul_left_cancel₀ hne hscale
  have hρ_phi : (A : ℤ) ^ (2 * (2 * k + 1)) ∣ phi CA ρ := by
    have hpolyA2 : (A : ℤ) ^ 2 ∣ polyA a CA :=
      dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 ≤ 2 * (2 * k + 1))) hCA_poly
    have hαA := dvd_phi_alphaBar_of_sq hAa hpolyA2 hCA_congr
    have hpolyA_pow : ((A : ℤ) ^ 2) ^ (k + 1) ∣ polyA a CA := by
      rw [← pow_mul]
      exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * (k + 1) ≤ 2 * (2 * k + 1))) hCA_poly
    have hpowA : (A : ℤ) ^ (2 * k + 2)
        ∣ phi CA (powElt (rOf a) (sOf a) (alphaBar a) (k + 1)) := by
      rw [show 2 * k + 2 = 2 * (k + 1) by omega, pow_mul]
      exact dvd_phi_pow_of_dvd (k + 1) hpolyA_pow hαA
    have hpoly_prod : (A : ℤ) ^ (2 * k) * (A : ℤ) ^ (2 * k + 2) ∣ polyA a CA := by
      rw [← pow_add, show 2 * k + (2 * k + 2) = 2 * (2 * k + 1) by omega]; exact hCA_poly
    have hW_A : (A : ℤ) ^ (2 * (2 * k + 1)) ∣ phi CA W := by
      rw [show 2 * (2 * k + 1) = 2 * k + (2 * k + 2) by omega, pow_add]
      exact dvd_phi_mul_of_dvd hpoly_prod hδ_A hpowA
    rw [hρ, phi_smul] at hW_A
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.pow_left.pow_right) hW_A
  exact ⟨ρ, hρ_norm, hρ_phi⟩

/-- Master Theorem 2 (Bézout elimination): if `ρ ∈ 𝔄^(2M)` (`N = A^(2M)`),
    `ψ0 ∈ 𝔄^(2t)` (`N = A^(2t)`), and `𝔄^(2s)` is non-principal, then `¬ (gcd M t ∣ s)`. -/
theorem order_dvd_of_nonprincipal {a A M t s : ℕ}
    (hAa : A ∣ a) (hA : 1 ≤ A) (hM : 0 < M) (ht : 0 < t) (hs : 1 ≤ s)
    {ρ ψ0 : QuadElt} {CM Ct Cs : ℤ}
    (hCM_poly : (A : ℤ) ^ (2 * M) ∣ polyA a CM) (hCM_congr : (A : ℤ) ∣ CM - root0 a)
    (hρ_norm : QuadElt.norm (rOf a) (sOf a) ρ = (A : ℤ) ^ (2 * M))
    (hρ_mem : (A : ℤ) ^ (2 * M) ∣ phi CM ρ)
    (hCt_poly : (A : ℤ) ^ (2 * t) ∣ polyA a Ct) (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * t))
    (hψ0_mem : (A : ℤ) ^ (2 * t) ∣ phi Ct ψ0)
    (hCs_poly : (A : ℤ) ^ (2 * s) ∣ polyA a Cs) (hCs_congr : (A : ℤ) ∣ Cs - root0 a)
    (hnp : ¬ (modIdeal a (A ^ (2 * s)) (pow_pos (by omega : 0 < A) (2 * s)) Cs
      (by exact_mod_cast hCs_poly)).IsPrincipal) :
    ¬ (Nat.gcd M t ∣ s) := by
  intro hdvd
  obtain ⟨x, y, hx1, hbez⟩ := exists_nat_bezout hM ht hs hdvd
  have hA0 : (A : ℤ) ≠ 0 := by omega
  obtain ⟨C, hC_poly, hC_congr⟩ := hensel_lift hAa (2 * (x * M))
  have hle_M : 2 * M ≤ 2 * (x * M) := by
    have : M ≤ x * M := Nat.le_mul_of_pos_left M (by omega)
    omega
  have hle_yt : 2 * (y * t) ≤ 2 * (x * M) := by omega
  have hle_s : 2 * s ≤ 2 * (x * M) := by omega
  -- Transfer ρ to C and raise to x.
  have hC_CM : (A : ℤ) ^ (2 * M) ∣ C - CM :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_M) hC_poly) hCM_poly hC_congr hCM_congr
  have hρ_C : (A : ℤ) ^ (2 * M) ∣ phi C ρ := (dvd_phi_iff_of_congr hC_CM ρ).mpr hρ_mem
  have hρx : (A : ℤ) ^ (2 * (x * M)) ∣ phi C (powElt (rOf a) (sOf a) ρ x) := by
    have hpoly_x : ((A : ℤ) ^ (2 * M)) ^ x ∣ polyA a C := by
      rw [← pow_mul, show 2 * M * x = 2 * (x * M) by ring]; exact hC_poly
    rw [show 2 * (x * M) = 2 * M * x by ring, pow_mul]
    exact dvd_phi_pow_of_dvd x hpoly_x hρ_C
  -- Transfer conj(ψ0) to conjRoot C and raise to y.
  have hψy : (A : ℤ) ^ (2 * (y * t))
      ∣ phi (conjRoot a C) (powElt (rOf a) (sOf a) (QuadElt.conj (rOf a) ψ0) y) := by
    cases y with
    | zero => rw [Nat.zero_mul, Nat.mul_zero, pow_zero]; exact one_dvd _
    | succ y' =>
      have hle_t : 2 * t ≤ 2 * (x * M) := by
        have : t ≤ (y' + 1) * t := Nat.le_mul_of_pos_left t (by omega)
        omega
      have hC_Ct : (A : ℤ) ^ (2 * t) ∣ C - Ct :=
        hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_t) hC_poly)
          hCt_poly hC_congr hCt_congr
      have hψ0_C : (A : ℤ) ^ (2 * t) ∣ phi (conjRoot a C) (QuadElt.conj (rOf a) ψ0) := by
        rw [phi_conj, show rOf a - conjRoot a C = C by dsimp [conjRoot]; ring]
        exact (dvd_phi_iff_of_congr hC_Ct ψ0).mpr hψ0_mem
      have hpoly_y : ((A : ℤ) ^ (2 * t)) ^ (y' + 1) ∣ polyA a (conjRoot a C) := by
        rw [polyA_conjRoot, ← pow_mul, show 2 * t * (y' + 1) = 2 * ((y' + 1) * t) by ring]
        exact dvd_trans (pow_dvd_pow (A : ℤ) hle_yt) hC_poly
      rw [show 2 * ((y' + 1) * t) = 2 * t * (y' + 1) by ring, pow_mul]
      exact dvd_phi_pow_of_dvd (y' + 1) hpoly_y hψ0_C
  -- Divide A^(2*y*t) out of W = ρ^x * conj(ψ0)^y.
  set W := QuadElt.mul (rOf a) (sOf a)
    (powElt (rOf a) (sOf a) ρ x) (powElt (rOf a) (sOf a) (QuadElt.conj (rOf a) ψ0) y)
  have hW_pos : (A : ℤ) ^ (2 * (x * M)) ∣ phi C W := dvd_phi_mul_left hC_poly hρx _
  have hW_pos_yt : (A : ℤ) ^ (2 * (y * t)) ∣ phi C W :=
    dvd_trans (pow_dvd_pow (A : ℤ) hle_yt) hW_pos
  have hW_neg_yt : (A : ℤ) ^ (2 * (y * t)) ∣ phi (conjRoot a C) W := by
    have hpoly_yt : (A : ℤ) ^ (2 * (y * t)) ∣ polyA a (conjRoot a C) := by
      rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_yt) hC_poly
    exact dvd_phi_mul_right hpoly_yt _ hψy
  obtain ⟨η, hη⟩ := dvd_of_phi_both hW_pos_yt hW_neg_yt
    (isCoprime_pow_polyDerivA hAa hC_congr (2 * (y * t)))
  -- N(η) = A^(2s) and A^(2s) ∣ phi C η ⟹ modIdeal Cs is principal, contradiction.
  have hη_norm : QuadElt.norm (rOf a) (sOf a) η = (A : ℤ) ^ (2 * s) := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hη
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, norm_powElt, QuadElt.norm_conj,
        hρ_norm, hψ0_norm, QuadElt.norm_smul] at h1
    have h2 : ((A : ℤ) ^ (2 * (y * t))) ^ 2 * QuadElt.norm (rOf a) (sOf a) η
        = ((A : ℤ) ^ (2 * (y * t))) ^ 2 * (A : ℤ) ^ (2 * s) := by
      have hp : ((A : ℤ) ^ (2 * M)) ^ x * ((A : ℤ) ^ (2 * t)) ^ y
          = ((A : ℤ) ^ (2 * (y * t))) ^ 2 * (A : ℤ) ^ (2 * s) := by
        rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, ← pow_add]
        congr 1; linear_combination 2 * hbez
      linear_combination -h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hη_phi : (A : ℤ) ^ (2 * s) ∣ phi C η := by
    have hexp : (A : ℤ) ^ (2 * (x * M)) = (A : ℤ) ^ (2 * (y * t)) * (A : ℤ) ^ (2 * s) := by
      rw [← pow_add]; congr 1; omega
    rw [hη, hexp] at hW_pos
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) hW_pos
  have hC_poly_s : ((A ^ (2 * s) : ℕ) : ℤ) ∣ polyA a C := by
    push_cast; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_s) hC_poly
  have hcop_s : IsCoprime ((A ^ (2 * s) : ℕ) : ℤ) (polyDerivA a C) := by
    push_cast; exact isCoprime_pow_polyDerivA hAa hC_congr (2 * s)
  have hprin_C := isPrincipal_of_mem_and_norm (a := a) (N := A ^ (2 * s))
    (pow_pos (by omega : 0 < A) (2 * s)) hC_poly_s hcop_s
    (by push_cast; exact hη_phi) (by push_cast; exact hη_norm)
  have hC_Cs : ((A ^ (2 * s) : ℕ) : ℤ) ∣ C - Cs := by
    push_cast
    exact hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_s) hC_poly)
      hCs_poly hC_congr hCs_congr
  exact hnp ((isPrincipal_modIdeal_iff_of_congr _ _ _ hC_Cs).mp hprin_C)

/-- Rule A kill (core): even order `t = 2 * s` with `𝔄^(2s)` non-principal kills any odd `M`. -/
theorem ruleA_kill_core {a k A B s : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hs : 1 ≤ s)
    {γ : QuadElt} {CA CB Ct Cs : ℤ}
    (hN : QuadElt.norm (rOf a) (sOf a) γ = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1))
    (hbeta : ∃ β, QuadElt.mul (rOf a) (sOf a) γ (QuadElt.conj (rOf a) (gamma1 a))
      = QuadElt.smul ((a : ℤ) - 1) β)
    (hCA_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA) (hCA_congr : (A : ℤ) ∣ CA - root0 a)
    (hCB_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB) (hCB_congr : (B : ℤ) ∣ CB - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi CA γ)
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) γ)
    {ψ0 : QuadElt}
    (hCt_poly : (A : ℤ) ^ (2 * (2 * s)) ∣ polyA a Ct) (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * s)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * s)) ∣ phi Ct ψ0)
    (hCs_poly : (A : ℤ) ^ (2 * s) ∣ polyA a Cs) (hCs_congr : (A : ℤ) ∣ Cs - root0 a)
    (hnp : ¬ (modIdeal a (A ^ (2 * s)) (pow_pos (by omega : 0 < A) (2 * s)) Cs
      (by exact_mod_cast hCs_poly)).IsPrincipal) :
    False := by
  have hAa : A ∣ a := ⟨B, hAB⟩
  have hBa : B ∣ a := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (2 * (2 * k + 1))
  obtain ⟨CB', hCB'_poly, hCB'_congr⟩ := hensel_lift hBa (2 * k + 2)
  have hCA'_CA : (A : ℤ) ^ (2 * k + 1) ∣ CA' - CA :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA'_poly)
      hCA_poly hCA'_congr hCA_congr
  have hCB'_CB : (B : ℤ) ^ (2 * k + 1) ∣ CB' - CB :=
    hensel_unique hBa (dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB'_poly)
      hCB_poly hCB'_congr hCB_congr
  have hA' : (A : ℤ) ^ (2 * k + 1) ∣ phi CA' γ := (dvd_phi_iff_of_congr hCA'_CA γ).mpr hA_mem
  have hB' : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB') γ := by
    have hbar : (B : ℤ) ^ (2 * k + 1) ∣ conjRoot a CB' - conjRoot a CB := by
      have heq : conjRoot a CB' - conjRoot a CB = -(CB' - CB) := by dsimp [conjRoot]; ring
      rw [heq]; exact dvd_neg.mpr hCB'_CB
    exact (dvd_phi_iff_of_congr hbar γ).mpr hB_mem
  obtain ⟨ρ, hρ_norm, hρ_mem⟩ :=
    exists_rho_of_split ha hAB hcopAB hN hbeta hCA'_poly hCA'_congr hCB'_poly hCB'_congr hA' hB'
  have hndvd := order_dvd_of_nonprincipal (t := 2 * s) hAa hA (by omega) (by omega) hs
    hCA'_poly hCA'_congr hρ_norm hρ_mem hCt_poly hCt_congr hψ0_norm hψ0_mem
    hCs_poly hCs_congr hnp
  apply hndvd
  have hodd_gcd : Nat.Coprime (Nat.gcd (2 * k + 1) (2 * s)) 2 := by
    rw [Nat.coprime_comm, Nat.prime_two.coprime_iff_not_dvd]
    intro h2
    have h2M : 2 ∣ 2 * k + 1 := dvd_trans h2 (Nat.gcd_dvd_left _ _)
    omega
  exact hodd_gcd.dvd_of_dvd_mul_left (Nat.gcd_dvd_right (2 * k + 1) (2 * s))

/-- Rule A kill (`A+`, `B-` orientation on `γ_u`). -/
theorem ruleA_kill_pos {a b k A B s : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hs : 1 ≤ s)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {CA CB Ct Cs : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA) (hCA_congr : (A : ℤ) ∣ CA - root0 a)
    (hCB_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB) (hCB_congr : (B : ℤ) ∣ CB - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi CA (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) (gammaElt a b))
    {ψ0 : QuadElt}
    (hCt_poly : (A : ℤ) ^ (2 * (2 * s)) ∣ polyA a Ct) (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * s)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * s)) ∣ phi Ct ψ0)
    (hCs_poly : (A : ℤ) ^ (2 * s) ∣ polyA a Cs) (hCs_congr : (A : ℤ) ∣ Cs - root0 a)
    (hnp : ¬ (modIdeal a (A ^ (2 * s)) (pow_pos (by omega : 0 < A) (2 * s)) Cs
      (by exact_mod_cast hCs_poly)).IsPrincipal) :
    False :=
  ruleA_kill_core ha hAB hcopAB hA hs (norm_gammaElt hsol)
    ⟨betaMinus a b, (gamma_identities a b).2.2.2.2.1⟩
    hCA_poly hCA_congr hCB_poly hCB_congr hA_mem hB_mem
    hCt_poly hCt_congr hψ0_norm hψ0_mem hCs_poly hCs_congr hnp

/-- Rule A kill (`A-`, `B+` orientation on `γ_u`, reusing the exact same certificate). -/
theorem ruleA_kill_neg {a b k A B s : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hs : 1 ≤ s)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {CA CB Ct Cs : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA) (hCA_congr : (A : ℤ) ∣ CA - root0 a)
    (hCB_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB) (hCB_congr : (B : ℤ) ∣ CB - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA) (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi CB (gammaElt a b))
    {ψ0 : QuadElt}
    (hCt_poly : (A : ℤ) ^ (2 * (2 * s)) ∣ polyA a Ct) (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * s)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * s)) ∣ phi Ct ψ0)
    (hCs_poly : (A : ℤ) ^ (2 * s) ∣ polyA a Cs) (hCs_congr : (A : ℤ) ∣ Cs - root0 a)
    (hnp : ¬ (modIdeal a (A ^ (2 * s)) (pow_pos (by omega : 0 < A) (2 * s)) Cs
      (by exact_mod_cast hCs_poly)).IsPrincipal) :
    False := by
  have hN : QuadElt.norm (rOf a) (sOf a) (QuadElt.conj (rOf a) (gammaElt a b))
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1) := by
    rw [QuadElt.norm_conj]; exact norm_gammaElt hsol
  have hA' : (A : ℤ) ^ (2 * k + 1) ∣ phi CA (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj]; exact hA_mem
  have hB' : (B : ℤ) ^ (2 * k + 1)
      ∣ phi (conjRoot a CB) (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj, show rOf a - conjRoot a CB = CB by dsimp [conjRoot]; ring]; exact hB_mem
  exact ruleA_kill_core ha hAB hcopAB hA hs hN (mul_conj_gamma1_of_conj a b)
    hCA_poly hCA_congr hCB_poly hCB_congr hA' hB'
    hCt_poly hCt_congr hψ0_norm hψ0_mem hCs_poly hCs_congr hnp

/-- Rule B Step 1 (no `padicValNat`): if `q` is prime, `q^e ∣ t`, `t = q * s`,
    and `𝔄^(2s)` is non-principal, then `q^e ∣ M`. -/
theorem order_prime_pow_dvd {a A M t q e s : ℕ}
    (hAa : A ∣ a) (hA : 1 ≤ A) (hM : 0 < M) (hs : 1 ≤ s)
    (hq : Nat.Prime q) (htq : t = q * s) (hqe : q ^ e ∣ t)
    {ρ ψ0 : QuadElt} {CM Ct Cs : ℤ}
    (hCM_poly : (A : ℤ) ^ (2 * M) ∣ polyA a CM) (hCM_congr : (A : ℤ) ∣ CM - root0 a)
    (hρ_norm : QuadElt.norm (rOf a) (sOf a) ρ = (A : ℤ) ^ (2 * M))
    (hρ_mem : (A : ℤ) ^ (2 * M) ∣ phi CM ρ)
    (hCt_poly : (A : ℤ) ^ (2 * t) ∣ polyA a Ct) (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * t))
    (hψ0_mem : (A : ℤ) ^ (2 * t) ∣ phi Ct ψ0)
    (hCs_poly : (A : ℤ) ^ (2 * s) ∣ polyA a Cs) (hCs_congr : (A : ℤ) ∣ Cs - root0 a)
    (hnp : ¬ (modIdeal a (A ^ (2 * s)) (pow_pos (by omega : 0 < A) (2 * s)) Cs
      (by exact_mod_cast hCs_poly)).IsPrincipal) :
    q ^ e ∣ M := by
  have ht_pos : 0 < t := by
    rw [htq]; exact Nat.mul_pos hq.pos (by omega)
  have hndvd := order_dvd_of_nonprincipal hAa hA hM ht_pos hs
    hCM_poly hCM_congr hρ_norm hρ_mem hCt_poly hCt_congr hψ0_norm hψ0_mem
    hCs_poly hCs_congr hnp
  set g := Nat.gcd M t
  obtain ⟨u, hu⟩ := Nat.gcd_dvd_right M t
  have hnot_qu : ¬ (q ∣ u) := by
    intro ⟨u', hu'⟩
    apply hndvd
    refine ⟨u', ?_⟩
    have hq0 : q ≠ 0 := hq.ne_zero
    have heq : q * s = q * (g * u') := by
      calc q * s = t := htq.symm
        _ = g * u := hu
        _ = g * (q * u') := by rw [hu']
        _ = q * (g * u') := by ring
    exact Nat.eq_of_mul_eq_mul_left hq.pos heq
  have hcop : Nat.Coprime (q ^ e) u := (hq.coprime_iff_not_dvd.mpr hnot_qu).pow_left e
  rw [hu] at hqe
  exact dvd_trans (hcop.dvd_of_dvd_mul_right hqe) (Nat.gcd_dvd_left M t)

/-! ## 10. Master Theorem 3: Rule B Collapse & Valuation Kill -/

/-- Rule B collapse (core): once odd `t = 2*t0 + 1` divides `M = t * (2*ℓ + 1)`,
    explicit `Ψ, Φ` satisfy `γ = ζ · Ψ · Φ^ℓ` with `N(ζ) = 1`. -/
theorem ruleB_collapse_core {a k A B t0 ℓ : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B)
    (hM_eq : 2 * k + 1 = (2 * t0 + 1) * (2 * ℓ + 1))
    {γ ψ0 Ψ Φ : QuadElt} {CA0 CB0 Ct : ℤ}
    (hN : QuadElt.norm (rOf a) (sOf a) γ = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1))
    (hbeta : ∃ β, QuadElt.mul (rOf a) (sOf a) γ (QuadElt.conj (rOf a) (gamma1 a))
      = QuadElt.smul ((a : ℤ) - 1) β)
    (hCA0_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA0) (hCA0_congr : (A : ℤ) ∣ CA0 - root0 a)
    (hCB0_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB0) (hCB0_congr : (B : ℤ) ∣ CB0 - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi CA0 γ)
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB0) γ)
    (hCt_poly : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ polyA a Ct)
    (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * t0 + 1)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ phi Ct ψ0)
    (hΨ_eq : QuadElt.smul ((A : ℤ) ^ (2 * t0 + 1)) Ψ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 (QuadElt.conj (rOf a) (gamma1 a)))
          (powElt (rOf a) (sOf a) (alphaElt a) t0))
    (hΦ_eq : QuadElt.smul ((A : ℤ) ^ (2 * (2 * t0 + 1))) Φ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0)
          (powElt (rOf a) (sOf a) (alphaElt a) (2 * t0 + 1))) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      γ = QuadElt.mul (rOf a) (sOf a) ζ
        (QuadElt.mul (rOf a) (sOf a) Ψ (powElt (rOf a) (sOf a) Φ ℓ)) := by
  set t := 2 * t0 + 1
  have ht1 : 1 ≤ t := by omega
  have hM_split : 2 * t * ℓ + t = 2 * k + 1 := by
    dsimp only [t] at hM_eq ⊢; linear_combination -hM_eq
  have hAa : A ∣ a := ⟨B, hAB⟩
  have hBa : B ∣ a := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  have ha0 : (a : ℤ) ≠ 0 := by omega
  have ha10 : (a : ℤ) - 1 ≠ 0 := by omega
  have hA0 : (A : ℤ) ≠ 0 := by
    intro h0; have : A = 0 := by exact_mod_cast h0
    rw [this, Nat.zero_mul] at hAB; omega
  have hB0 : (B : ℤ) ≠ 0 := by
    intro h0; have : B = 0 := by exact_mod_cast h0
    rw [this, Nat.mul_zero] at hAB; omega
  have haZ : (a : ℤ) = (A : ℤ) * (B : ℤ) := by exact_mod_cast hAB
  have hcopAB_Z : IsCoprime (A : ℤ) (B : ℤ) := hcopAB.isCoprime
  -- Step 1: High-precision Hensel lifts CA and CB.
  obtain ⟨CA, hCA_poly, hCA_congr⟩ := hensel_lift hAa (4 * t + (2 * k + 1))
  obtain ⟨CB, hCB_poly, hCB_congr⟩ := hensel_lift hBa (2 * t + (2 * k + 1))
  have hγ_A : (A : ℤ) ^ (2 * k + 1) ∣ phi CA γ := by
    have h := hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
      hCA0_poly hCA_congr hCA0_congr
    exact (dvd_phi_iff_of_congr h γ).mpr hA_mem
  have hγ_B : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) γ := by
    have h := hensel_unique hBa (dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly)
      hCB0_poly hCB_congr hCB0_congr
    have hbar : (B : ℤ) ^ (2 * k + 1) ∣ conjRoot a CB - conjRoot a CB0 := by
      have heq : conjRoot a CB - conjRoot a CB0 = -(CB - CB0) := by dsimp [conjRoot]; ring
      rw [heq]; exact dvd_neg.mpr h
    exact (dvd_phi_iff_of_congr hbar γ).mpr hB_mem
  have hψ0_CA : (A : ℤ) ^ (2 * t) ∣ phi CA ψ0 := by
    have h := hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
      hCt_poly hCA_congr hCt_congr
    exact (dvd_phi_iff_of_congr h ψ0).mpr hψ0_mem
  -- Step 2: Norms and φ-divisibilities of Φ and Ψ.
  have hΦ_norm : QuadElt.norm (rOf a) (sOf a) Φ = (a : ℤ) ^ (2 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hΦ_eq
    rw [QuadElt.norm_smul, QuadElt.norm_mul, QuadElt.norm_mul, norm_powElt,
        hψ0_norm, norm_alphaElt] at h1
    have h2 : ((A : ℤ) ^ (2 * t)) ^ 2 * QuadElt.norm (rOf a) (sOf a) Φ
        = ((A : ℤ) ^ (2 * t)) ^ 2 * (a : ℤ) ^ (2 * t) := by
      have hp : (A : ℤ) ^ (2 * t) * (A : ℤ) ^ (2 * t) * ((a : ℤ) ^ 2) ^ t
          = ((A : ℤ) ^ (2 * t)) ^ 2 * (a : ℤ) ^ (2 * t) := by
        rw [← pow_mul]; ring
      linear_combination h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hΨ_norm : QuadElt.norm (rOf a) (sOf a) Ψ = ((a : ℤ) - 1) * (a : ℤ) ^ t := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hΨ_eq
    rw [QuadElt.norm_smul, QuadElt.norm_mul, QuadElt.norm_mul, QuadElt.norm_conj,
        norm_powElt, hψ0_norm, (gamma_identities a 0).1, norm_alphaElt] at h1
    have h2 : ((A : ℤ) ^ t) ^ 2 * QuadElt.norm (rOf a) (sOf a) Ψ
        = ((A : ℤ) ^ t) ^ 2 * (((a : ℤ) - 1) * (a : ℤ) ^ t) := by
      have hpA : (A : ℤ) ^ (2 * t) = ((A : ℤ) ^ t) ^ 2 := by rw [← pow_mul, mul_comm]
      have hpa : (a : ℤ) * ((a : ℤ) ^ 2) ^ t0 = (a : ℤ) ^ t := by
        rw [← pow_mul, show t = 2 * t0 + 1 by rfl, pow_succ, mul_comm]
      linear_combination h1 + (((a : ℤ) - 1) * (a : ℤ) * ((a : ℤ) ^ 2) ^ t0) * hpA
        + (((A : ℤ) ^ t) ^ 2 * ((a : ℤ) - 1)) * hpa
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hΦ_A : (A : ℤ) ^ (2 * t) ∣ phi CA Φ := by
    have hpoly4t : (A : ℤ) ^ (2 * t) * (A : ℤ) ^ (2 * t) ∣ polyA a CA := by
      rw [← pow_add]
      exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t + 2 * t ≤ 4 * t + (2 * k + 1))) hCA_poly
    have hψ2 : (A : ℤ) ^ (2 * t) * (A : ℤ) ^ (2 * t)
        ∣ phi CA (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0) :=
      dvd_phi_mul_of_dvd hpoly4t hψ0_CA hψ0_CA
    have h1 : (A : ℤ) ^ (2 * t) * (A : ℤ) ^ (2 * t)
        ∣ phi CA (QuadElt.smul ((A : ℤ) ^ (2 * t)) Φ) := by
      rw [hΦ_eq]; exact dvd_phi_mul_left hpoly4t hψ2 _
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
  have hB2_alpha : (B : ℤ) ^ 2 ∣ phi (conjRoot a CB) (alphaElt a) :=
    dvd_phi_conj_alphaElt_of_sq hBa
      (dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 ≤ 2 * t + (2 * k + 1))) hCB_poly) hCB_congr
  have hΦ_B : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot a CB) Φ := by
    have hpolyB2t : ((B : ℤ) ^ 2) ^ t ∣ polyA a (conjRoot a CB) := by
      rw [polyA_conjRoot, ← pow_mul]
      exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 * t ≤ 2 * t + (2 * k + 1))) hCB_poly
    have hαt : (B : ℤ) ^ (2 * t)
        ∣ phi (conjRoot a CB) (powElt (rOf a) (sOf a) (alphaElt a) t) := by
      rw [pow_mul]; exact dvd_phi_pow_of_dvd t hpolyB2t hB2_alpha
    have h1 : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot a CB) (QuadElt.smul ((A : ℤ) ^ (2 * t)) Φ) := by
      rw [hΦ_eq]
      exact dvd_phi_mul_right (by rwa [← pow_mul] at hpolyB2t) _ hαt
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h1
  have hΨ_A : (A : ℤ) ^ t ∣ phi CA Ψ := by
    have hpoly2t : (A : ℤ) ^ (2 * t) ∣ polyA a CA :=
      dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t ≤ 4 * t + (2 * k + 1))) hCA_poly
    have h1 : (A : ℤ) ^ t * (A : ℤ) ^ t ∣ phi CA (QuadElt.smul ((A : ℤ) ^ t) Ψ) := by
      rw [hΨ_eq, ← pow_add, show t + t = 2 * t by omega]
      exact dvd_phi_mul_left hpoly2t (dvd_phi_mul_left hpoly2t hψ0_CA _) _
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
  have hΨ_B : (B : ℤ) ^ t ∣ phi (conjRoot a CB) Ψ := by
    have hpolyB2t0 : ((B : ℤ) ^ 2) ^ t0 ∣ polyA a (conjRoot a CB) := by
      rw [polyA_conjRoot, ← pow_mul]
      exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 * t0 ≤ 2 * t + (2 * k + 1))) hCB_poly
    have hαt0 : (B : ℤ) ^ (2 * t0)
        ∣ phi (conjRoot a CB) (powElt (rOf a) (sOf a) (alphaElt a) t0) := by
      rw [pow_mul]; exact dvd_phi_pow_of_dvd t0 hpolyB2t0 hB2_alpha
    have hpolyBt : (B : ℤ) * (B : ℤ) ^ (2 * t0) ∣ polyA a (conjRoot a CB) := by
      rw [polyA_conjRoot, show (B : ℤ) * (B : ℤ) ^ (2 * t0) = (B : ℤ) ^ t by
        rw [show t = 2 * t0 + 1 by rfl, pow_succ, mul_comm]]
      exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega : t ≤ 2 * t + (2 * k + 1))) hCB_poly
    have hprod : (B : ℤ) ^ t
        ∣ phi (conjRoot a CB)
            (QuadElt.mul (rOf a) (sOf a) (QuadElt.conj (rOf a) (gamma1 a))
              (powElt (rOf a) (sOf a) (alphaElt a) t0)) := by
      rw [show t = 2 * t0 + 1 by rfl, pow_succ, mul_comm]
      exact dvd_phi_mul_of_dvd hpolyBt (dvd_phi_conj_gamma1_of_dvd hBa hCB_congr) hαt0
    have h1 : (B : ℤ) ^ t ∣ phi (conjRoot a CB) (QuadElt.smul ((A : ℤ) ^ t) Ψ) := by
      rw [hΨ_eq, QuadElt.mul_assoc]
      have hpolyBt' : (B : ℤ) ^ t ∣ polyA a (conjRoot a CB) := by
        rw [show t = 2 * t0 + 1 by rfl, pow_succ, mul_comm]; exact hpolyBt
      exact dvd_phi_mul_right hpolyBt' ψ0 hprod
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h1
  -- Step 3: a^(2tℓ) divides γ * conj(Φ)^ℓ, giving η with N(η) = (a-1)*a^t.
  set P := QuadElt.mul (rOf a) (sOf a) γ (powElt (rOf a) (sOf a) (QuadElt.conj (rOf a) Φ) ℓ)
  have hle_2tℓ : 2 * t * ℓ ≤ 2 * k + 1 := by omega
  have hP_A : ∃ wA, P = QuadElt.smul ((A : ℤ) ^ (2 * t * ℓ)) wA := by
    have h1 : (A : ℤ) ^ (2 * t * ℓ) ∣ phi CA P :=
      dvd_trans (pow_dvd_pow (A : ℤ) hle_2tℓ)
        (dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hγ_A _)
    have hpoly_bar : ((A : ℤ) ^ (2 * t)) ^ ℓ ∣ polyA a (conjRoot a CA) := by
      rw [polyA_conjRoot, ← pow_mul]
      exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly
    have hΦbar : (A : ℤ) ^ (2 * t) ∣ phi (conjRoot a CA) (QuadElt.conj (rOf a) Φ) := by
      rw [phi_conj, show rOf a - conjRoot a CA = CA by dsimp [conjRoot]; ring]; exact hΦ_A
    have h2 : (A : ℤ) ^ (2 * t * ℓ) ∣ phi (conjRoot a CA) P := by
      have hpow : (A : ℤ) ^ (2 * t * ℓ)
          ∣ phi (conjRoot a CA) (powElt (rOf a) (sOf a) (QuadElt.conj (rOf a) Φ) ℓ) := by
        rw [pow_mul]; exact dvd_phi_pow_of_dvd ℓ hpoly_bar hΦbar
      exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_bar) γ hpow
    exact dvd_of_phi_both h1 h2 (isCoprime_pow_polyDerivA hAa hCA_congr (2 * t * ℓ))
  have hP_B : ∃ wB, P = QuadElt.smul ((B : ℤ) ^ (2 * t * ℓ)) wB := by
    have h1 : (B : ℤ) ^ (2 * t * ℓ) ∣ phi (conjRoot a CB) P :=
      dvd_trans (pow_dvd_pow (B : ℤ) hle_2tℓ)
        (dvd_phi_mul_left (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly) hγ_B _)
    have hpoly_pos : ((B : ℤ) ^ (2 * t)) ^ ℓ ∣ polyA a CB := by
      rw [← pow_mul]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have hΦbar : (B : ℤ) ^ (2 * t) ∣ phi CB (QuadElt.conj (rOf a) Φ) := by
      rw [phi_conj]; exact hΦ_B
    have h2 : (B : ℤ) ^ (2 * t * ℓ) ∣ phi CB P := by
      have hpow : (B : ℤ) ^ (2 * t * ℓ)
          ∣ phi CB (powElt (rOf a) (sOf a) (QuadElt.conj (rOf a) Φ) ℓ) := by
        rw [pow_mul]; exact dvd_phi_pow_of_dvd ℓ hpoly_pos hΦbar
      exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_pos) γ hpow
    exact dvd_of_phi_both h2 h1 (isCoprime_pow_polyDerivA hBa hCB_congr (2 * t * ℓ))
  obtain ⟨η, hη⟩ := smul_mul_of_isCoprime (hcopAB_Z.pow_left.pow_right) hP_A hP_B
  rw [← mul_pow, ← haZ] at hη
  have hη_norm : QuadElt.norm (rOf a) (sOf a) η = ((a : ℤ) - 1) * (a : ℤ) ^ t := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hη
    dsimp only [P] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, QuadElt.norm_conj, hΦ_norm, QuadElt.norm_smul] at h1
    have h2 : ((a : ℤ) ^ (2 * t * ℓ)) ^ 2 * QuadElt.norm (rOf a) (sOf a) η
        = ((a : ℤ) ^ (2 * t * ℓ)) ^ 2 * (((a : ℤ) - 1) * (a : ℤ) ^ t) := by
      have hp : (a : ℤ) ^ (2 * k + 1) * ((a : ℤ) ^ (2 * t)) ^ ℓ
          = ((a : ℤ) ^ (2 * t * ℓ)) ^ 2 * (a : ℤ) ^ t := by
        rw [← pow_mul, ← pow_mul, ← pow_add, ← pow_add]
        congr 1; omega
      linear_combination -h1 + ((a : ℤ) - 1) * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ ha0)) h2
  have hη_A : (A : ℤ) ^ t ∣ phi CA η := by
    have h1 : (A : ℤ) ^ (2 * k + 1) ∣ phi CA P :=
      dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hγ_A _
    rw [hη, haZ, mul_pow, ← hM_split, pow_add, ← smul_mul_smul] at h1
    have h2 := dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
    rw [phi_smul] at h2
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.pow_left.pow_right) h2
  have hη_B : (B : ℤ) ^ t ∣ phi (conjRoot a CB) η := by
    have h1 : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) P :=
      dvd_phi_mul_left (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly) hγ_B _
    rw [hη, haZ, mul_pow, mul_comm ((A : ℤ) ^ (2 * t * ℓ)), ← hM_split, pow_add, ← smul_mul_smul] at h1
    have h2 := dvd_phi_cancel_smul (pow_ne_zero _ hB0) h1
    rw [phi_smul] at h2
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h2
  -- Step 4: (a - 1) * a^t divides η * conj(Ψ), yielding unit ζ and γ = ζ·Ψ·Φ^ℓ.
  set Q := QuadElt.mul (rOf a) (sOf a) η (QuadElt.conj (rOf a) Ψ)
  have hQ_A : ∃ w1, Q = QuadElt.smul ((A : ℤ) ^ t) w1 := by
    have hpolyAt : (A : ℤ) ^ t ∣ polyA a CA :=
      dvd_trans (pow_dvd_pow (A : ℤ) (by omega : t ≤ 4 * t + (2 * k + 1))) hCA_poly
    have h1 : (A : ℤ) ^ t ∣ phi CA Q := dvd_phi_mul_left hpolyAt hη_A _
    have h2 : (A : ℤ) ^ t ∣ phi (conjRoot a CA) Q := by
      have hΨbar : (A : ℤ) ^ t ∣ phi (conjRoot a CA) (QuadElt.conj (rOf a) Ψ) := by
        rw [phi_conj, show rOf a - conjRoot a CA = CA by dsimp [conjRoot]; ring]; exact hΨ_A
      exact dvd_phi_mul_right (by rwa [polyA_conjRoot]) η hΨbar
    exact dvd_of_phi_both h1 h2 (isCoprime_pow_polyDerivA hAa hCA_congr t)
  have hQ_B : ∃ w2, Q = QuadElt.smul ((B : ℤ) ^ t) w2 := by
    have hpolyBt : (B : ℤ) ^ t ∣ polyA a CB :=
      dvd_trans (pow_dvd_pow (B : ℤ) (by omega : t ≤ 2 * t + (2 * k + 1))) hCB_poly
    have h1 : (B : ℤ) ^ t ∣ phi (conjRoot a CB) Q :=
      dvd_phi_mul_left (by rwa [polyA_conjRoot]) hη_B _
    have h2 : (B : ℤ) ^ t ∣ phi CB Q := by
      have hΨbar : (B : ℤ) ^ t ∣ phi CB (QuadElt.conj (rOf a) Ψ) := by
        rw [phi_conj]; exact hΨ_B
      exact dvd_phi_mul_right hpolyBt η hΨbar
    exact dvd_of_phi_both h2 h1 (isCoprime_pow_polyDerivA hBa hCB_congr t)
  have hQ_at : ∃ w3, Q = QuadElt.smul ((a : ℤ) ^ t) w3 := by
    obtain ⟨w, hw⟩ := smul_mul_of_isCoprime (hcopAB_Z.pow_left.pow_right) hQ_A hQ_B
    rw [← mul_pow, ← haZ] at hw
    exact ⟨w, hw⟩
  have hQ_a1 : ∃ w4, Q = QuadElt.smul ((a : ℤ) - 1) w4 := by
    obtain ⟨β, hβ⟩ := hbeta
    have hη_conjg1 : ∃ β1, QuadElt.mul (rOf a) (sOf a) η (QuadElt.conj (rOf a) (gamma1 a))
        = QuadElt.smul ((a : ℤ) - 1) β1 := by
      have hmul : QuadElt.smul ((a : ℤ) ^ (2 * t * ℓ))
            (QuadElt.mul (rOf a) (sOf a) η (QuadElt.conj (rOf a) (gamma1 a)))
          = QuadElt.smul ((a : ℤ) - 1)
              (QuadElt.mul (rOf a) (sOf a) β
                (powElt (rOf a) (sOf a) (QuadElt.conj (rOf a) Φ) ℓ)) := by
        rw [← mul_smul_left, ← hη]
        dsimp only [P]
        rw [QuadElt.mul_assoc,
            mul_comm_qe (rOf a) (sOf a) (powElt (rOf a) (sOf a) (QuadElt.conj (rOf a) Φ) ℓ)
              (QuadElt.conj (rOf a) (gamma1 a)),
            ← QuadElt.mul_assoc, hβ, mul_smul_left]
      exact smul_of_isCoprime_smul (isCoprime_sub_one_of_dvd (dvd_refl a)).pow_right ⟨_, hmul⟩
    obtain ⟨β2, hβ2⟩ := mul_gamma1_dvd_of_conj hη_conjg1
    have hconjΨ := congrArg (QuadElt.conj (rOf a)) hΨ_eq
    rw [conj_smul, conj_mul_qe, conj_mul_qe, QuadElt.conj_conj] at hconjΨ
    have hmulQ : QuadElt.smul ((A : ℤ) ^ t) Q
        = QuadElt.smul ((a : ℤ) - 1)
            (QuadElt.mul (rOf a) (sOf a) β2
              (QuadElt.mul (rOf a) (sOf a) (QuadElt.conj (rOf a) ψ0)
                (QuadElt.conj (rOf a) (powElt (rOf a) (sOf a) (alphaElt a) t0)))) := by
      dsimp only [Q]
      rw [← mul_smul_right, hconjΨ,
          ← QuadElt.mul_assoc, ← QuadElt.mul_assoc,
          mul_comm_qe (rOf a) (sOf a) (QuadElt.mul (rOf a) (sOf a) η (QuadElt.conj (rOf a) ψ0))
            (gamma1 a),
          ← QuadElt.mul_assoc, mul_comm_qe (rOf a) (sOf a) (gamma1 a) η, hβ2,
          mul_smul_left, mul_smul_left, QuadElt.mul_assoc]
    exact smul_of_isCoprime_smul (isCoprime_sub_one_of_dvd hAa).pow_right ⟨_, hmulQ⟩
  obtain ⟨ζ, hζ⟩ := smul_mul_of_isCoprime
    (isCoprime_sub_one_of_dvd (dvd_refl a)).pow_right hQ_a1 hQ_at
  have hprod0 : ((a : ℤ) - 1) * (a : ℤ) ^ t ≠ 0 := mul_ne_zero ha10 (pow_ne_zero t ha0)
  have hζ_norm : QuadElt.norm (rOf a) (sOf a) ζ = 1 := by
    have h1 := congrArg (QuadElt.norm (rOf a) (sOf a)) hζ
    dsimp only [Q] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj, hΨ_norm, QuadElt.norm_smul] at h1
    have h2 : (((a : ℤ) - 1) * (a : ℤ) ^ t) ^ 2 * QuadElt.norm (rOf a) (sOf a) ζ
        = (((a : ℤ) - 1) * (a : ℤ) ^ t) ^ 2 * 1 := by linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 hprod0) h2
  have hη_eq : η = QuadElt.mul (rOf a) (sOf a) ζ Ψ := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf a) (sOf a) x Ψ) hζ
    dsimp only [Q] at h1
    rw [QuadElt.mul_assoc, mul_comm_qe (rOf a) (sOf a) (QuadElt.conj (rOf a) Ψ) Ψ,
        QuadElt.mul_conj, hΨ_norm,
        mul_comm_qe (rOf a) (sOf a) η ⟨((a : ℤ) - 1) * (a : ℤ) ^ t, 0⟩,
        ← smul_eq_mul, mul_smul_left] at h1
    exact smul_cancel hprod0 h1
  have hγ_eq : γ = QuadElt.mul (rOf a) (sOf a) ζ
      (QuadElt.mul (rOf a) (sOf a) Ψ (powElt (rOf a) (sOf a) Φ ℓ)) := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf a) (sOf a) x
      (powElt (rOf a) (sOf a) Φ ℓ)) hη
    dsimp only [P] at h1
    rw [QuadElt.mul_assoc, powElt_conj_mul_self, hΦ_norm, ← pow_mul,
        mul_comm_qe (rOf a) (sOf a) γ ⟨(a : ℤ) ^ (2 * t * ℓ), 0⟩,
        ← smul_eq_mul, mul_smul_left, hη_eq, QuadElt.mul_assoc] at h1
    exact smul_cancel (pow_ne_zero _ ha0) h1
  exact ⟨ζ, hζ_norm, hγ_eq⟩

/-- Rule B valuation kill: if `g ≥ 2` divides both `Ψ.y` and `Φ.y`, then
    no solution with `γ = ζ·Ψ·Φ^ℓ` (`N(ζ) = 1`, `γ.y = ±1`) can exist. -/
theorem ruleB_gcd_kill {a ℓ : ℕ} (ha : 3 ≤ a) {γ Ψ Φ ζ : QuadElt} {g : ℤ}
    (hg : 2 ≤ g) (hΨy : g ∣ Ψ.y) (hΦy : g ∣ Φ.y)
    (hγy : γ.y = 1 ∨ γ.y = -1)
    (hζN : QuadElt.norm (rOf a) (sOf a) ζ = 1)
    (heq : γ = QuadElt.mul (rOf a) (sOf a) ζ
      (QuadElt.mul (rOf a) (sOf a) Ψ (powElt (rOf a) (sOf a) Φ ℓ))) :
    False := by
  have hpow_dvd : ∀ n : ℕ, g ∣ (QuadElt.mul (rOf a) (sOf a) Ψ
      (powElt (rOf a) (sOf a) Φ n)).y := by
    intro n
    induction n with
    | zero =>
      dsimp only [powElt]; rw [QuadElt.mul_one_right]; exact hΨy
    | succ n ih =>
      dsimp only [powElt]
      rw [← QuadElt.mul_assoc]
      set R := QuadElt.mul (rOf a) (sOf a) Ψ (powElt (rOf a) (sOf a) Φ n)
      obtain ⟨k1, hk1⟩ := ih
      obtain ⟨k2, hk2⟩ := hΦy
      refine ⟨R.x * k2 + k1 * Φ.x + rOf a * k1 * Φ.y, ?_⟩
      dsimp [QuadElt.mul]
      linear_combination R.x * hk2 + Φ.x * hk1 + rOf a * Φ.y * hk1
  have hgdvd : g ∣ γ.y := by
    rcases units ha ζ hζN with rfl | rfl
    · rw [QuadElt.mul_one_left] at heq
      rw [heq]; exact hpow_dvd ℓ
    · rw [QuadElt.mul_neg_one_left] at heq
      rw [heq]; dsimp only [QuadElt.neg]; exact dvd_neg.mpr (hpow_dvd ℓ)
  have hg1 : g ∣ 1 := by
    rcases hγy with h1 | hm1
    · rwa [h1] at hgdvd
    · rw [hm1] at hgdvd; exact dvd_neg.mp hgdvd
  have hle := Int.le_of_dvd (by omega : (0 : ℤ) < 1) hg1
  omega

/-- An odd divisor of an odd number has an odd quotient. -/
theorem odd_quot_of_dvd_odd {k t0 : ℕ} (hdvd : (2 * t0 + 1) ∣ (2 * k + 1)) :
    ∃ ℓ : ℕ, 2 * k + 1 = (2 * t0 + 1) * (2 * ℓ + 1) := by
  obtain ⟨m, hm⟩ := hdvd
  rcases Nat.even_or_odd m with ⟨ℓ, rfl⟩ | ⟨ℓ, rfl⟩
  · exfalso
    have heven : 2 * k + 1 = 2 * ((2 * t0 + 1) * ℓ) := by
      rw [hm]; ring
    omega
  · exact ⟨ℓ, hm⟩

/-- Lift `(A+, B-)` on `γ_u` at exponent `M = 2k+1` to `ρ ∈ 𝔄^(2M)` for `order_prime_pow_dvd`. -/
theorem exists_rho_of_sol_pos {a b k A B : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {CA CB : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA) (hCA_congr : (A : ℤ) ∣ CA - root0 a)
    (hCB_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB) (hCB_congr : (B : ℤ) ∣ CB - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi CA (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB) (gammaElt a b)) :
    ∃ (CA' : ℤ) (ρ : QuadElt),
      (A : ℤ) ^ (2 * (2 * k + 1)) ∣ polyA a CA' ∧
      (A : ℤ) ∣ CA' - root0 a ∧
      QuadElt.norm (rOf a) (sOf a) ρ = (A : ℤ) ^ (2 * (2 * k + 1)) ∧
      (A : ℤ) ^ (2 * (2 * k + 1)) ∣ phi CA' ρ := by
  have hAa : A ∣ a := ⟨B, hAB⟩
  have hBa : B ∣ a := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (2 * (2 * k + 1))
  obtain ⟨CB', hCB'_poly, hCB'_congr⟩ := hensel_lift hBa (2 * k + 2)
  have hCA'_CA : (A : ℤ) ^ (2 * k + 1) ∣ CA' - CA :=
    hensel_unique hAa
      (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * k + 1 ≤ 2 * (2 * k + 1))) hCA'_poly)
      hCA_poly hCA'_congr hCA_congr
  have hCB'_CB : (B : ℤ) ^ (2 * k + 1) ∣ CB' - CB :=
    hensel_unique hBa
      (dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 * k + 1 ≤ 2 * k + 2)) hCB'_poly)
      hCB_poly hCB'_congr hCB_congr
  have hA' : (A : ℤ) ^ (2 * k + 1) ∣ phi CA' (gammaElt a b) :=
    (dvd_phi_iff_of_congr hCA'_CA _).mpr hA_mem
  have hB' : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB') (gammaElt a b) := by
    have hbar : (B : ℤ) ^ (2 * k + 1) ∣ conjRoot a CB' - conjRoot a CB := by
      have heq : conjRoot a CB' - conjRoot a CB = -(CB' - CB) := by dsimp [conjRoot]; ring
      rw [heq]; exact dvd_neg.mpr hCB'_CB
    exact (dvd_phi_iff_of_congr hbar _).mpr hB_mem
  obtain ⟨ρ, hρ_norm, hρ_mem⟩ := exists_rho_of_split ha hAB hcopAB (norm_gammaElt hsol)
    ⟨betaMinus a b, (gamma_identities a b).2.2.2.2.1⟩
    hCA'_poly hCA'_congr hCB'_poly hCB'_congr hA' hB'
  exact ⟨CA', ρ, hCA'_poly, hCA'_congr, hρ_norm, hρ_mem⟩

/-- Lift `(A-, B+)` on `γ_u` at exponent `M = 2k+1` to `ρ ∈ 𝔄^(2M)` for `order_prime_pow_dvd`. -/
theorem exists_rho_of_sol_neg {a b k A B : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {CA CB : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA) (hCA_congr : (A : ℤ) ∣ CA - root0 a)
    (hCB_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB) (hCB_congr : (B : ℤ) ∣ CB - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA) (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi CB (gammaElt a b)) :
    ∃ (CA' : ℤ) (ρ : QuadElt),
      (A : ℤ) ^ (2 * (2 * k + 1)) ∣ polyA a CA' ∧
      (A : ℤ) ∣ CA' - root0 a ∧
      QuadElt.norm (rOf a) (sOf a) ρ = (A : ℤ) ^ (2 * (2 * k + 1)) ∧
      (A : ℤ) ^ (2 * (2 * k + 1)) ∣ phi CA' ρ := by
  have hAa : A ∣ a := ⟨B, hAB⟩
  have hBa : B ∣ a := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (2 * (2 * k + 1))
  obtain ⟨CB', hCB'_poly, hCB'_congr⟩ := hensel_lift hBa (2 * k + 2)
  have hCA'_CA : (A : ℤ) ^ (2 * k + 1) ∣ CA' - CA :=
    hensel_unique hAa
      (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * k + 1 ≤ 2 * (2 * k + 1))) hCA'_poly)
      hCA_poly hCA'_congr hCA_congr
  have hCB'_CB : (B : ℤ) ^ (2 * k + 1) ∣ CB' - CB :=
    hensel_unique hBa
      (dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 * k + 1 ≤ 2 * k + 2)) hCB'_poly)
      hCB_poly hCB'_congr hCB_congr
  have hN : QuadElt.norm (rOf a) (sOf a) (QuadElt.conj (rOf a) (gammaElt a b))
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1) := by
    rw [QuadElt.norm_conj]; exact norm_gammaElt hsol
  have hA' : (A : ℤ) ^ (2 * k + 1) ∣ phi CA' (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj]
    have hbar : (A : ℤ) ^ (2 * k + 1) ∣ conjRoot a CA' - conjRoot a CA := by
      have heq : conjRoot a CA' - conjRoot a CA = -(CA' - CA) := by dsimp [conjRoot]; ring
      rw [heq]; exact dvd_neg.mpr hCA'_CA
    exact (dvd_phi_iff_of_congr hbar _).mpr hA_mem
  have hB' : (B : ℤ) ^ (2 * k + 1)
      ∣ phi (conjRoot a CB') (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj, show rOf a - conjRoot a CB' = CB' by dsimp [conjRoot]; ring]
    exact (dvd_phi_iff_of_congr hCB'_CB _).mpr hB_mem
  obtain ⟨ρ, hρ_norm, hρ_mem⟩ := exists_rho_of_split ha hAB hcopAB hN
    (mul_conj_gamma1_of_conj a b) hCA'_poly hCA'_congr hCB'_poly hCB'_congr hA' hB'
  exact ⟨CA', ρ, hCA'_poly, hCA'_congr, hρ_norm, hρ_mem⟩

/-- Rule B collapse (`A+`, `B-` orientation on `γ_u`). -/
theorem ruleB_collapse_pos {a b k A B t0 ℓ : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B)
    (hM_eq : 2 * k + 1 = (2 * t0 + 1) * (2 * ℓ + 1))
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {ψ0 Ψ Φ : QuadElt} {CA0 CB0 Ct : ℤ}
    (hCA0_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA0) (hCA0_congr : (A : ℤ) ∣ CA0 - root0 a)
    (hCB0_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB0) (hCB0_congr : (B : ℤ) ∣ CB0 - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi CA0 (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB0) (gammaElt a b))
    (hCt_poly : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ polyA a Ct)
    (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * t0 + 1)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ phi Ct ψ0)
    (hΨ_eq : QuadElt.smul ((A : ℤ) ^ (2 * t0 + 1)) Ψ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 (QuadElt.conj (rOf a) (gamma1 a)))
          (powElt (rOf a) (sOf a) (alphaElt a) t0))
    (hΦ_eq : QuadElt.smul ((A : ℤ) ^ (2 * (2 * t0 + 1))) Φ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0)
          (powElt (rOf a) (sOf a) (alphaElt a) (2 * t0 + 1))) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      gammaElt a b = QuadElt.mul (rOf a) (sOf a) ζ
        (QuadElt.mul (rOf a) (sOf a) Ψ (powElt (rOf a) (sOf a) Φ ℓ)) :=
  ruleB_collapse_core ha hAB hcopAB hM_eq (norm_gammaElt hsol)
    ⟨betaMinus a b, (gamma_identities a b).2.2.2.2.1⟩
    hCA0_poly hCA0_congr hCB0_poly hCB0_congr hA_mem hB_mem
    hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq

/-- Rule B collapse (`A-`, `B+` orientation on `γ_u`, reusing the same certificate). -/
theorem ruleB_collapse_neg {a b k A B t0 ℓ : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B)
    (hM_eq : 2 * k + 1 = (2 * t0 + 1) * (2 * ℓ + 1))
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {ψ0 Ψ Φ : QuadElt} {CA0 CB0 Ct : ℤ}
    (hCA0_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA0) (hCA0_congr : (A : ℤ) ∣ CA0 - root0 a)
    (hCB0_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB0) (hCB0_congr : (B : ℤ) ∣ CB0 - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA0) (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi CB0 (gammaElt a b))
    (hCt_poly : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ polyA a Ct)
    (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * t0 + 1)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ phi Ct ψ0)
    (hΨ_eq : QuadElt.smul ((A : ℤ) ^ (2 * t0 + 1)) Ψ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 (QuadElt.conj (rOf a) (gamma1 a)))
          (powElt (rOf a) (sOf a) (alphaElt a) t0))
    (hΦ_eq : QuadElt.smul ((A : ℤ) ^ (2 * (2 * t0 + 1))) Φ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0)
          (powElt (rOf a) (sOf a) (alphaElt a) (2 * t0 + 1))) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      QuadElt.conj (rOf a) (gammaElt a b) = QuadElt.mul (rOf a) (sOf a) ζ
        (QuadElt.mul (rOf a) (sOf a) Ψ (powElt (rOf a) (sOf a) Φ ℓ)) := by
  have hN : QuadElt.norm (rOf a) (sOf a) (QuadElt.conj (rOf a) (gammaElt a b))
      = ((a : ℤ) - 1) * (a : ℤ) ^ (2 * k + 1) := by
    rw [QuadElt.norm_conj]; exact norm_gammaElt hsol
  have hA' : (A : ℤ) ^ (2 * k + 1) ∣ phi CA0 (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj]; exact hA_mem
  have hB' : (B : ℤ) ^ (2 * k + 1)
      ∣ phi (conjRoot a CB0) (QuadElt.conj (rOf a) (gammaElt a b)) := by
    rw [phi_conj, show rOf a - conjRoot a CB0 = CB0 by dsimp [conjRoot]; ring]; exact hB_mem
  exact ruleB_collapse_core ha hAB hcopAB hM_eq hN (mul_conj_gamma1_of_conj a b)
    hCA0_poly hCA0_congr hCB0_poly hCB0_congr hA' hB'
    hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq

/-- Rule B direct kill (`A+`, `B-` orientation on `γ_u`). -/
theorem ruleB_kill_pos {a b k A B t0 : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B)
    (ht_dvd : (2 * t0 + 1) ∣ (2 * k + 1))
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {ψ0 Ψ Φ : QuadElt} {CA0 CB0 Ct g : ℤ}
    (hCA0_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA0) (hCA0_congr : (A : ℤ) ∣ CA0 - root0 a)
    (hCB0_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB0) (hCB0_congr : (B : ℤ) ∣ CB0 - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi CA0 (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CB0) (gammaElt a b))
    (hCt_poly : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ polyA a Ct)
    (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * t0 + 1)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ phi Ct ψ0)
    (hΨ_eq : QuadElt.smul ((A : ℤ) ^ (2 * t0 + 1)) Ψ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 (QuadElt.conj (rOf a) (gamma1 a)))
          (powElt (rOf a) (sOf a) (alphaElt a) t0))
    (hΦ_eq : QuadElt.smul ((A : ℤ) ^ (2 * (2 * t0 + 1))) Φ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0)
          (powElt (rOf a) (sOf a) (alphaElt a) (2 * t0 + 1)))
    (hg : 2 ≤ g) (hΨy : g ∣ Ψ.y) (hΦy : g ∣ Φ.y) :
    False := by
  obtain ⟨ℓ, hM_eq⟩ := odd_quot_of_dvd_odd ht_dvd
  obtain ⟨ζ, hζN, heq⟩ := ruleB_collapse_pos ha hAB hcopAB hM_eq hsol
    hCA0_poly hCA0_congr hCB0_poly hCB0_congr hA_mem hB_mem
    hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq
  exact ruleB_gcd_kill ha hg hΨy hΦy (Or.inl (gammaElt_y a b)) hζN heq

/-- Rule B direct kill (`A-`, `B+` orientation on `γ_u`). -/
theorem ruleB_kill_neg {a b k A B t0 : ℕ} (ha : 3 ≤ a)
    (hAB : a = A * B) (hcopAB : Nat.Coprime A B)
    (ht_dvd : (2 * t0 + 1) ∣ (2 * k + 1))
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1))
    {ψ0 Ψ Φ : QuadElt} {CA0 CB0 Ct g : ℤ}
    (hCA0_poly : (A : ℤ) ^ (2 * k + 1) ∣ polyA a CA0) (hCA0_congr : (A : ℤ) ∣ CA0 - root0 a)
    (hCB0_poly : (B : ℤ) ^ (2 * k + 1) ∣ polyA a CB0) (hCB0_congr : (B : ℤ) ∣ CB0 - root0 a)
    (hA_mem : (A : ℤ) ^ (2 * k + 1) ∣ phi (conjRoot a CA0) (gammaElt a b))
    (hB_mem : (B : ℤ) ^ (2 * k + 1) ∣ phi CB0 (gammaElt a b))
    (hCt_poly : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ polyA a Ct)
    (hCt_congr : (A : ℤ) ∣ Ct - root0 a)
    (hψ0_norm : QuadElt.norm (rOf a) (sOf a) ψ0 = (A : ℤ) ^ (2 * (2 * t0 + 1)))
    (hψ0_mem : (A : ℤ) ^ (2 * (2 * t0 + 1)) ∣ phi Ct ψ0)
    (hΨ_eq : QuadElt.smul ((A : ℤ) ^ (2 * t0 + 1)) Ψ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 (QuadElt.conj (rOf a) (gamma1 a)))
          (powElt (rOf a) (sOf a) (alphaElt a) t0))
    (hΦ_eq : QuadElt.smul ((A : ℤ) ^ (2 * (2 * t0 + 1))) Φ
      = QuadElt.mul (rOf a) (sOf a)
          (QuadElt.mul (rOf a) (sOf a) ψ0 ψ0)
          (powElt (rOf a) (sOf a) (alphaElt a) (2 * t0 + 1)))
    (hg : 2 ≤ g) (hΨy : g ∣ Ψ.y) (hΦy : g ∣ Φ.y) :
    False := by
  obtain ⟨ℓ, hM_eq⟩ := odd_quot_of_dvd_odd ht_dvd
  obtain ⟨ζ, hζN, heq⟩ := ruleB_collapse_neg ha hAB hcopAB hM_eq hsol
    hCA0_poly hCA0_congr hCB0_poly hCB0_congr hA_mem hB_mem
    hCt_poly hCt_congr hψ0_norm hψ0_mem hΨ_eq hΦ_eq
  have hcg : (QuadElt.conj (rOf a) (gammaElt a b)).y = -1 := by
    dsimp [QuadElt.conj]; rw [gammaElt_y]
  exact ruleB_gcd_kill ha hg hΨy hΦy (Or.inr hcg) hζN heq

/-! ## 11. End-to-end `a = 6` smoke test (Rule A kills both non-aligned splits) -/

private theorem modIdeal_six_16_nonprincipal (hC8 : ((2 ^ (2 * 2) : ℕ) : ℤ) ∣ polyA 6 8) :
    ¬ (modIdeal 6 (2 ^ (2 * 2)) (pow_pos (by omega : 0 < 2) (2 * 2)) 8 hC8).IsPrincipal := by
  intro ⟨α, hαN, hαmem⟩
  dsimp only [modIdeal] at hαmem
  have hr6 : rOf 6 = 1 := by decide
  have hs6 : sOf 6 = 24 := by decide
  rw [hr6, hs6] at hαmem
  apply spikeJ_nonprincipal
  refine ⟨α, by
    show QuadElt.norm (rOf 6) (sOf 6) α
      = ((modIdeal 6 (2 ^ (2 * 2)) (pow_pos (by omega : 0 < 2) (2 * 2)) 8 hC8).N : ℤ)
    exact hαN, fun β => ?_⟩
  have hiff : (16 : ℤ) ∣ β.x - 8 * β.y ↔ ((2 ^ (2 * 2) : ℕ) : ℤ) ∣ phi 8 β := by
    norm_num [phi]
    constructor
    · intro ⟨k, hk⟩; exact ⟨k + β.y, by linear_combination hk⟩
    · intro ⟨k, hk⟩; exact ⟨k - β.y, by linear_combination hk⟩
  exact hiff.trans (hαmem β)

/-- End-to-end `a = 6` integration test: every H1 solution at `a = 6` is aligned
    (both non-aligned splits `(2+, 3-)` and `(2-, 3+)` die via `spikeJ_nonprincipal`). -/
theorem six_implies_aligned (b k : ℕ)
    (hsol : ((6 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 6 + 1)
        = 4 * (6 : ℤ) ^ (2 * k + 1)) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf 6) (sOf 6) ζ = 1 ∧
      (gammaElt 6 b = QuadElt.mul (rOf 6) (sOf 6) ζ
          (QuadElt.mul (rOf 6) (sOf 6) (gamma1 6)
            (powElt (rOf 6) (sOf 6) (alphaBar 6) k)) ∨
       QuadElt.conj (rOf 6) (gammaElt 6 b)
         = QuadElt.mul (rOf 6) (sOf 6) ζ
          (QuadElt.mul (rOf 6) (sOf 6) (gamma1 6)
            (powElt (rOf 6) (sOf 6) (alphaBar 6) k))) := by
  set M := 2 * k + 1
  have hr6 : rOf 6 = 1 := by decide
  have hs6 : sOf 6 = 24 := by decide
  have hroot6 : root0 6 = 4 := by decide
  obtain ⟨c2, hc2_poly, hc2_congr⟩ := hensel_lift (a := 6) (d := 2) (by decide) M
  obtain ⟨c3, hc3_poly, hc3_congr⟩ := hensel_lift (a := 6) (d := 3) (by decide) M
  have h2split := gamma_split_at_prime (a := 6) (b := b) (k := k) (p := 2) (e := 1)
    Nat.prime_two (by omega) (by decide) hsol
    (by rwa [Nat.one_mul]) hc2_congr
  have h3split := gamma_split_at_prime (a := 6) (b := b) (k := k) (p := 3) (e := 1)
    Nat.prime_three (by omega) (by decide) hsol
    (by rwa [Nat.one_mul]) hc3_congr
  rw [Nat.one_mul] at h2split h3split
  -- Certificate data for 𝔓₂^8 = (8 - 3ω₆) and 𝔓₂^4 = spikeJ.
  have hCt_poly : (2 : ℤ) ^ (2 * (2 * 2)) ∣ polyA 6 88 := by
    rw [polyA, hr6, hs6]; exact ⟨30, by norm_num⟩
  have hCt_congr : (2 : ℤ) ∣ 88 - root0 6 := by rw [hroot6]; exact ⟨42, by norm_num⟩
  have hψ0_norm : QuadElt.norm (rOf 6) (sOf 6) ⟨8, -3⟩ = (2 : ℤ) ^ (2 * (2 * 2)) := by
    rw [hr6, hs6]; exact spike_gen_norm
  have hψ0_mem : (2 : ℤ) ^ (2 * (2 * 2)) ∣ phi 88 ⟨8, -3⟩ :=
    ⟨-1, by norm_num [phi]⟩
  have hCs_poly : (2 : ℤ) ^ (2 * 2) ∣ polyA 6 8 := by
    rw [polyA, hr6, hs6]; exact ⟨5, by norm_num⟩
  have hCs_congr : (2 : ℤ) ∣ 8 - root0 6 := by rw [hroot6]; exact ⟨2, by norm_num⟩
  have hcop23 : IsCoprime ((2 : ℤ) ^ M) ((3 : ℤ) ^ M) :=
    (by decide : Nat.Coprime 2 3).isCoprime.pow_left.pow_right
  -- Combine c2, c3 via CRT for the two aligned branches.
  obtain ⟨C, hC_poly', hC_c2, hC_c3, _⟩ := crt_lift hcop23 hc2_poly hc3_poly
    (isCoprime_pow_polyDerivA (by decide : 2 ∣ 6) hc2_congr M)
    (isCoprime_pow_polyDerivA (by decide : 3 ∣ 6) hc3_congr M)
  have hC_poly : (6 : ℤ) ^ M ∣ polyA 6 C := by
    have h6 : (6 : ℤ) ^ M = (2 : ℤ) ^ M * (3 : ℤ) ^ M := by
      rw [← mul_pow]; norm_num
    rwa [h6]
  have hC_congr : (6 : ℤ) ∣ C - root0 6 := by
    have h2 : (2 : ℤ) ∣ C - root0 6 := by
      have h1 : (2 : ℤ) ∣ C - c2 := dvd_trans (dvd_pow_self (2 : ℤ) (by omega)) hC_c2
      have := dvd_add h1 hc2_congr
      simpa only [sub_add_sub_cancel] using this
    have h3 : (3 : ℤ) ∣ C - root0 6 := by
      have h1 : (3 : ℤ) ∣ C - c3 := dvd_trans (dvd_pow_self (3 : ℤ) (by omega)) hC_c3
      have := dvd_add h1 hc3_congr
      simpa only [sub_add_sub_cancel] using this
    have h6 : (6 : ℤ) = (2 : ℤ) * (3 : ℤ) := by norm_num
    rw [h6]
    exact mul_dvd_of_isCoprime (by decide : Nat.Coprime 2 3).isCoprime h2 h3
  rcases h2split with h2p | h2n
  · rcases h3split with h3p | h3n
    · -- (2+, 3+): aligned
      have h2C : (2 : ℤ) ^ M ∣ phi C (gammaElt 6 b) := (dvd_phi_iff_of_congr hC_c2 _).mpr h2p
      have h3C : (3 : ℤ) ^ M ∣ phi C (gammaElt 6 b) := (dvd_phi_iff_of_congr hC_c3 _).mpr h3p
      have h6C : (6 : ℤ) ^ M ∣ phi C (gammaElt 6 b) := by
        have h6 : (6 : ℤ) ^ M = (2 : ℤ) ^ M * (3 : ℤ) ^ M := by
          rw [← mul_pow]; norm_num
        rw [h6]; exact mul_dvd_of_isCoprime hcop23 h2C h3C
      obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_pos (a := 6) (by omega) hsol hC_poly hC_congr h6C
      exact ⟨ζ, hζN, Or.inl hζeq⟩
    · -- (2+, 3-): killed by Rule A
      exact False.elim (ruleA_kill_pos (a := 6) (A := 2) (B := 3) (s := 2)
        (by omega) rfl (by decide) (by omega) (by omega) hsol
        hc2_poly hc2_congr hc3_poly hc3_congr h2p h3n
        hCt_poly hCt_congr hψ0_norm hψ0_mem hCs_poly hCs_congr
        (modIdeal_six_16_nonprincipal _))
  · rcases h3split with h3p | h3n
    · -- (2-, 3+): killed by Rule A
      exact False.elim (ruleA_kill_neg (a := 6) (A := 2) (B := 3) (s := 2)
        (by omega) rfl (by decide) (by omega) (by omega) hsol
        hc2_poly hc2_congr hc3_poly hc3_congr h2n h3p
        hCt_poly hCt_congr hψ0_norm hψ0_mem hCs_poly hCs_congr
        (modIdeal_six_16_nonprincipal _))
    · -- (2-, 3-): aligned
      have hCbar_c2 : (2 : ℤ) ^ M ∣ conjRoot 6 C - conjRoot 6 c2 := by
        have heq : conjRoot 6 C - conjRoot 6 c2 = -(C - c2) := by dsimp [conjRoot]; ring
        rw [heq]; exact dvd_neg.mpr hC_c2
      have hCbar_c3 : (3 : ℤ) ^ M ∣ conjRoot 6 C - conjRoot 6 c3 := by
        have heq : conjRoot 6 C - conjRoot 6 c3 = -(C - c3) := by dsimp [conjRoot]; ring
        rw [heq]; exact dvd_neg.mpr hC_c3
      have h2C : (2 : ℤ) ^ M ∣ phi (conjRoot 6 C) (gammaElt 6 b) :=
        (dvd_phi_iff_of_congr hCbar_c2 _).mpr h2n
      have h3C : (3 : ℤ) ^ M ∣ phi (conjRoot 6 C) (gammaElt 6 b) :=
        (dvd_phi_iff_of_congr hCbar_c3 _).mpr h3n
      have h6C : (6 : ℤ) ^ M ∣ phi (conjRoot 6 C) (gammaElt 6 b) := by
        have h6 : (6 : ℤ) ^ M = (2 : ℤ) ^ M * (3 : ℤ) ^ M := by
          rw [← mul_pow]; norm_num
        rw [h6]; exact mul_dvd_of_isCoprime hcop23 h2C h3C
      obtain ⟨ζ, hζN, hζeq⟩ := aligned_eq_of_dvd_phi_neg (a := 6) (by omega) hsol hC_poly hC_congr h6C
      exact ⟨ζ, hζN, Or.inr hζeq⟩


end GoormaghtighHensel

-- ===== qadic_aligned_jay.lean =====

/-!
# Generic q-adic kill for aligned H1 solutions & prime-power closure

Zero `sorry`, zero `nlinarith`, zero `padicValNat`, standard axioms only.

Proves:
  1. Binomial-transform identity `seqC a k = ∑ j, C(k, j) * seqU a j`,
     with `(a - 1) ^ ((j + 1) / 2) ∣ seqU a j` for all `j ≥ 1`.
  2. `seqC_ne_pm_one_of_qadic`: kills `seqC a k = ±1` (`k ≥ 2`) whenever
     `q ≥ 5` divides `a - 1`, or `9 ∣ a - 1`, or `4 ∣ a - 1`.
  3. `seqC_ne_pm_one_all` & `aligned_impossible`: combines (2) with
     `small_bases_3_4_7.lean` (`a ∈ {3, 4, 7}`) to kill ALL aligned H1
     solutions for ALL `a ≥ 3` and `k ≥ 2` (`M = 2k + 1 ≥ 5`).
  4. `prime_power_impossible`: unconditionally closes EVERY prime-power
     base `a = p^e ≥ 3` for all odd `M ≥ 5`.
  5. `six_impossible`: end-to-end closure of composite base `a = 6` (`M ≥ 5`).
-/

namespace GoormaghtighQAdic

open GoormaghtighSmallBases
open GoormaghtighQuadBridge
open GoormaghtighHensel

/-! ## 1. Auxiliary sequence `seqU` and binomial-transform identity -/

/-- Auxiliary sequence `u_j = (γ₁ · (ᾱ_a - 1)^j).y`:
    `u_0 = 1`, `u_1 = 0`, `u_{j+2} = (a - 1) u_{j+1} - (a - 1) a u_j`. -/
def seqU (a : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => 0
  | j + 2 => (a - 1) * seqU a (j + 1) - (a - 1) * a * seqU a j

@[simp] theorem seqU_zero (a : ℤ) : seqU a 0 = 1 := rfl
@[simp] theorem seqU_one (a : ℤ) : seqU a 1 = 0 := rfl
theorem seqU_succ_succ (a : ℤ) (j : ℕ) :
    seqU a (j + 2) = (a - 1) * seqU a (j + 1) - (a - 1) * a * seqU a j := rfl

theorem seqU_two (a : ℤ) : seqU a 2 = -(a - 1) * a := by
  change (a - 1) * seqU a 1 - (a - 1) * a * seqU a 0 = -(a - 1) * a
  simp only [seqU_zero, seqU_one]; ring

/-- Divisibility growth: `(a - 1) ^ ⌈j / 2⌉ ∣ seqU a j` for all `j ≥ 1`. -/
theorem seqU_dvd (a : ℤ) : ∀ j : ℕ, 1 ≤ j → (a - 1) ^ ((j + 1) / 2) ∣ seqU a j := by
  intro j
  induction j using Nat.strong_induction_on with
  | h j ih =>
    intro hj
    rcases j with _ | _ | _ | m
    · omega
    · rw [seqU_one]; exact dvd_zero _
    · rw [seqU_two]
      exact ⟨-a, by norm_num; ring⟩
    · rw [seqU_succ_succ]
      have h1 : (a - 1) ^ ((m + 3) / 2) ∣ seqU a (m + 2) := ih (m + 2) (by omega) (by omega)
      have h2 : (a - 1) ^ ((m + 2) / 2) ∣ seqU a (m + 1) := ih (m + 1) (by omega) (by omega)
      have hexp : (m + 4) / 2 = (m + 2) / 2 + 1 := by omega
      rw [hexp, pow_succ, mul_comm ((a - 1) ^ ((m + 2) / 2)) (a - 1)]
      apply dvd_sub
      · exact mul_dvd_mul_left (a - 1) (dvd_trans (pow_dvd_pow (a - 1) (by omega)) h1)
      · rw [mul_assoc]
        exact mul_dvd_mul_left (a - 1) (dvd_mul_of_dvd_right h2 a)

def binomTransform (f : ℕ → ℤ) (k : ℕ) : ℤ :=
  ∑ j ∈ Finset.range (k + 1), (Nat.choose k j : ℤ) * f j

theorem binomTransform_succ (f : ℕ → ℤ) (k : ℕ) :
    binomTransform f (k + 1) = binomTransform (fun j => f j + f (j + 1)) k := by
  unfold binomTransform
  rw [Finset.sum_range_succ']
  have hstep : ∑ j ∈ Finset.range (k + 1), (Nat.choose (k + 1) (j + 1) : ℤ) * f (j + 1)
      = (∑ j ∈ Finset.range (k + 1), (Nat.choose k j : ℤ) * f (j + 1))
      + (∑ j ∈ Finset.range (k + 1), (Nat.choose k (j + 1) : ℤ) * f (j + 1)) := by
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_congr rfl
    intro j _
    rw [Nat.choose_succ_succ]
    push_cast; ring
  have hshift : (∑ j ∈ Finset.range (k + 1), (Nat.choose k (j + 1) : ℤ) * f (j + 1))
      + (Nat.choose (k + 1) 0 : ℤ) * f 0
      = ∑ j ∈ Finset.range (k + 1), (Nat.choose k j : ℤ) * f j := by
    have h0 : (Nat.choose (k + 1) 0 : ℤ) = (Nat.choose k 0 : ℤ) := by
      simp only [Nat.choose_zero_right]
    rw [h0, ← Finset.sum_range_succ' (fun j => (Nat.choose k j : ℤ) * f j) (k + 1),
        Finset.sum_range_succ, Nat.choose_eq_zero_of_lt (Nat.lt_succ_self k)]
    simp only [Nat.cast_zero, zero_mul, add_zero]
  rw [hstep, add_assoc, hshift, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro j _
  ring

theorem seqC_eq_binomTransform (a : ℤ) (k : ℕ) :
    seqC a k = binomTransform (seqU a) k := by
  symm
  refine eq_seqC ?_ ?_ ?_ k
  · simp only [binomTransform, Nat.zero_add, Finset.sum_range_one, Nat.choose_self,
      Nat.cast_one, one_mul, seqU_zero]
  · rw [binomTransform_succ]
    simp only [binomTransform, Nat.zero_add, Finset.sum_range_one, Nat.choose_self,
      Nat.cast_one, one_mul, seqU_zero, seqU_one, add_zero]
  · intro n
    have h1 := binomTransform_succ (seqU a) n
    have h2 := (binomTransform_succ (seqU a) (n + 1)).trans
      (binomTransform_succ (fun j => seqU a j + seqU a (j + 1)) n)
    rw [h2, h1]
    unfold binomTransform
    have hzero :
        (∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ)
            * ((seqU a j + seqU a (j + 1)) + (seqU a (j + 1) + seqU a (j + 2))))
        - (a + 1) * (∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ)
            * (seqU a j + seqU a (j + 1)))
        + a ^ 2 * (∑ j ∈ Finset.range (n + 1), (Nat.choose n j : ℤ) * seqU a j) = 0 := by
      rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
      apply Finset.sum_eq_zero
      intro j _
      rw [seqU_succ_succ]
      ring
    linarith

theorem seqC_add_two_split (a : ℤ) (m : ℕ) :
    seqC a (m + 2) = 1 - (Nat.choose (m + 2) 2 : ℤ) * (a - 1) * a
      + ∑ i ∈ Finset.range m, (Nat.choose (m + 2) (i + 3) : ℤ) * seqU a (i + 3) := by
  rw [seqC_eq_binomTransform, binomTransform]
  rw [Finset.sum_range_succ', Finset.sum_range_succ', Finset.sum_range_succ']
  simp only [Nat.zero_add, Nat.choose_zero_right, Nat.cast_one, one_mul, seqU_zero,
    seqU_one, mul_zero]
  have h2 := seqU_two a
  linear_combination (Nat.choose (m + 2) 2 : ℤ) * h2

/-! ## 2. Elementary binomial and prime-power arithmetic (zero `padicValNat`) -/

private theorem two_mul_choose_two : ∀ m : ℕ, 2 * Nat.choose (m + 2) 2 = (m + 2) * (m + 1)
  | 0 => by decide
  | m + 1 => by
    rw [Nat.choose_succ_succ, Nat.choose_one_right, Nat.mul_add, two_mul_choose_two m]
    ring

private theorem succ_mul_choose_eq_self :
    ∀ n r : ℕ, (n + 1) * Nat.choose n r = Nat.choose (n + 1) (r + 1) * (r + 1)
  | 0, 0 => by decide
  | 0, r + 1 => by
    rw [Nat.choose_eq_zero_of_lt (show 0 < r + 1 by omega)]
    simp only [Nat.zero_add, Nat.choose_eq_zero_of_lt (show 1 < r + 1 + 1 by omega),
      zero_mul, mul_zero]
  | n + 1, 0 => by
    simp only [Nat.choose_zero_right, Nat.zero_add, Nat.choose_one_right, mul_one]
  | n + 1, r + 1 => by
    have ih1 := succ_mul_choose_eq_self n r
    have ih2 := succ_mul_choose_eq_self n (r + 1)
    have hsplit : Nat.choose (n + 2) (r + 2)
        = Nat.choose (n + 1) (r + 1) + Nat.choose (n + 1) (r + 2) := Nat.choose_succ_succ _ _
    have hbase : Nat.choose (n + 1) (r + 1)
        = Nat.choose n r + Nat.choose n (r + 1) := Nat.choose_succ_succ _ _
    calc (n + 2) * Nat.choose (n + 1) (r + 1)
        = (n + 1) * Nat.choose n r + (n + 1) * Nat.choose n (r + 1)
          + Nat.choose (n + 1) (r + 1) := by rw [hbase]; ring
      _ = Nat.choose (n + 1) (r + 1) * (r + 1) + Nat.choose (n + 1) (r + 2) * (r + 2)
          + Nat.choose (n + 1) (r + 1) := by rw [ih1, ih2]
      _ = (Nat.choose (n + 1) (r + 1) + Nat.choose (n + 1) (r + 2)) * (r + 2) := by ring
      _ = Nat.choose (n + 2) (r + 2) * (r + 2) := by rw [← hsplit]

private theorem choose_mul_pair (m r : ℕ) :
    (r + 2) * (r + 1) * Nat.choose (m + 2) (r + 2)
      = (m + 2) * (m + 1) * Nat.choose m r := by
  have h1 := succ_mul_choose_eq_self (m + 1) (r + 1)
  have h2 := succ_mul_choose_eq_self m r
  calc (r + 2) * (r + 1) * Nat.choose (m + 2) (r + 2)
      = (Nat.choose (m + 2) (r + 2) * (r + 2)) * (r + 1) := by ring
    _ = ((m + 2) * Nat.choose (m + 1) (r + 1)) * (r + 1) := by rw [← h1]
    _ = (m + 2) * (Nat.choose (m + 1) (r + 1) * (r + 1)) := by ring
    _ = (m + 2) * ((m + 1) * Nat.choose m r) := by rw [← h2]
    _ = (m + 2) * (m + 1) * Nat.choose m r := by ring

theorem exists_prime_pow_mul_not_dvd {p : ℕ} (hp : Nat.Prime p) :
    ∀ n : ℕ, 0 < n → ∃ f m : ℕ, n = p ^ f * m ∧ ¬ (p ∣ m) := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn
    by_cases hdiv : p ∣ n
    · obtain ⟨n', rfl⟩ := hdiv
      have hn' : 0 < n' := by
        rcases Nat.eq_zero_or_pos n' with rfl | hpos
        · omega
        · exact hpos
      have hlt : n' < p * n' := by
        calc n' = 1 * n' := (Nat.one_mul n').symm
          _ < p * n' := Nat.mul_lt_mul_of_pos_right hp.one_lt hn'
      obtain ⟨f, m, hfm, hndvd⟩ := ih n' hlt hn'
      refine ⟨f + 1, m, ?_, hndvd⟩
      rw [hfm, pow_succ]; ring
    · exact ⟨0, n, by rw [pow_zero, Nat.one_mul], hdiv⟩

theorem le_of_pow_dvd_pow_mul_not_dvd {p e f m : ℕ} (hp : Nat.Prime p)
    (hndvd : ¬ (p ∣ m)) (hdvd : p ^ e ∣ p ^ f * m) : e ≤ f := by
  by_contra hlt
  have hfe : f + 1 ≤ e := by omega
  have h1 : p ^ (f + 1) ∣ p ^ f * m := dvd_trans (pow_dvd_pow p hfe) hdvd
  rw [pow_succ] at h1
  obtain ⟨k, hk⟩ := h1
  have hm : m = p * k := Nat.eq_of_mul_eq_mul_left (pow_pos hp.pos f)
    (calc p ^ f * m = p ^ f * p * k := hk
      _ = p ^ f * (p * k) := by ring)
  exact hndvd ⟨k, hm⟩

private theorem pow_dvd_consec_le {p r j : ℕ} (hp : Nat.Prime p) (hj : 3 ≤ j)
    (hdvd : p ^ r ∣ j * (j - 1)) : p ^ r ≤ j := by
  by_cases hqj : p ∣ j
  · have hndvd : ¬ (p ∣ j - 1) := by
      intro hqj1
      obtain ⟨u, hu⟩ := hqj
      obtain ⟨v, hv⟩ := hqj1
      have h1 : p ∣ 1 := ⟨u - v, by
        have huv : p * u - p * v = 1 := by omega
        rw [← Nat.mul_sub_left_distrib] at huv
        exact huv.symm⟩
      have := Nat.le_of_dvd (by omega) h1
      have := hp.two_le
      omega
    have hcop : Nat.Coprime (p ^ r) (j - 1) := (hp.coprime_iff_not_dvd.mpr hndvd).pow_left r
    exact Nat.le_of_dvd (by omega) (hcop.dvd_of_dvd_mul_right hdvd)
  · have hcop : Nat.Coprime (p ^ r) j := (hp.coprime_iff_not_dvd.mpr hqj).pow_left r
    have hle : p ^ r ≤ j - 1 := Nat.le_of_dvd (by omega) (hcop.dvd_of_dvd_mul_left hdvd)
    omega

private theorem five_pow_ge : ∀ r : ℕ, 1 ≤ r → 2 * r + 3 ≤ 5 ^ r
  | 0, hr => by omega
  | 1, _ => by norm_num
  | r + 2, _ => by
    have ih := five_pow_ge (r + 1) (by omega)
    rw [pow_succ]; omega

private theorem three_pow_ge : ∀ r : ℕ, 2 ≤ r → r + 3 ≤ 3 ^ r
  | 0, hr => by omega
  | 1, hr => by omega
  | 2, _ => by norm_num
  | r + 3, _ => by
    have ih := three_pow_ge (r + 2) (by omega)
    rw [pow_succ]; omega

private theorem two_pow_ge : ∀ r : ℕ, 3 ≤ r → r + 2 ≤ 2 ^ r
  | 0, hr => by omega
  | 1, hr => by omega
  | 2, hr => by omega
  | 3, _ => by norm_num
  | r + 4, _ => by
    have ih := two_pow_ge (r + 3) (by omega)
    rw [pow_succ]; omega

private theorem exp_bound_qadic {q f r j : ℕ} (hq : Nat.Prime q) (hj : 3 ≤ j)
    (hcase : (5 ≤ q ∧ 1 ≤ f) ∨ (q = 3 ∧ 2 ≤ f) ∨ (q = 2 ∧ 2 ≤ f))
    (hr : q ^ r ∣ j * (j - 1)) :
    r + 1 ≤ (if q = 2 then 1 else 0) + f * ((j + 1) / 2 - 1) := by
  have hle_j : q ^ r ≤ j := pow_dvd_consec_le hq hj hr
  have hhalf : 1 ≤ (j + 1) / 2 - 1 := by omega
  rcases hcase with ⟨hq5, hf1⟩ | ⟨rfl, hf2⟩ | ⟨rfl, hf2⟩
  · have hqne2 : ¬ (q = 2) := by omega
    rw [if_neg hqne2, Nat.zero_add]
    have hstep : r + 1 ≤ (j + 1) / 2 - 1 := by
      rcases Nat.eq_zero_or_pos r with rfl | hr1
      · omega
      · have h5r : 5 ^ r ≤ q ^ r := Nat.pow_le_pow_left hq5 r
        have h5 : 2 * r + 3 ≤ 5 ^ r := five_pow_ge r hr1
        omega
    exact le_trans hstep (Nat.le_mul_of_pos_left _ hf1)
  · rw [if_neg (by norm_num), Nat.zero_add]
    have hstep : r + 1 ≤ 2 * ((j + 1) / 2 - 1) := by
      by_cases hr2 : 2 ≤ r
      · have h3 := three_pow_ge r hr2
        omega
      · omega
    exact le_trans hstep (Nat.mul_le_mul_right _ hf2)
  · rw [if_pos rfl]
    have hstep : r ≤ 2 * ((j + 1) / 2 - 1) := by
      by_cases hr3 : 3 ≤ r
      · have h2 := two_pow_ge r hr3
        omega
      · omega
    have hmul : 2 * ((j + 1) / 2 - 1) ≤ f * ((j + 1) / 2 - 1) :=
      Nat.mul_le_mul_right _ hf2
    omega

/-! ## 3. Generic q-adic kill for `seqC a k` -/

/-- `(a - 1) ∣ seqC a k - 1`, immediately killing `seqC a k = -1` for all `a ≥ 4`. -/
theorem seqC_ne_neg_one_of_four_le {a : ℕ} (ha : 4 ≤ a) (k : ℕ) :
    seqC (a : ℤ) k ≠ -1 := by
  intro hm1
  have hdvd : ((a : ℤ) - 1) ∣ seqC (a : ℤ) k - 1 := by
    rw [seqC_eq_binomTransform, binomTransform, Finset.sum_range_succ']
    simp only [Nat.choose_zero_right, Nat.cast_one, one_mul, seqU_zero, add_sub_cancel_right]
    apply Finset.dvd_sum
    intro j _
    have h1 := seqU_dvd (a : ℤ) (j + 1) (by omega)
    have h2 : ((a : ℤ) - 1) ∣ ((a : ℤ) - 1) ^ ((j + 1 + 1) / 2) :=
      dvd_pow_self _ (by omega)
    exact dvd_mul_of_dvd_right (dvd_trans h2 h1) _
  rw [hm1] at hdvd
  have hdvd2 : ((a : ℤ) - 1) ∣ 2 := by
    have hneg : ((a : ℤ) - 1) ∣ -2 := by simpa using hdvd
    exact dvd_neg.mp hneg
  have hle := Int.le_of_dvd (by omega : (0 : ℤ) < 2) hdvd2
  omega

/-- Generic `q`-adic kill for `seqC a k = 1` (`k ≥ 2`) under any of:
    `(q ≥ 5, q ∣ a - 1)`, `(q = 3, 9 ∣ a - 1)`, or `(q = 2, 4 ∣ a - 1)`. -/
theorem seqC_ne_one_of_qadic {a k q e : ℕ} (ha : 4 ≤ a) (hk : 2 ≤ k)
    (hq : Nat.Prime q) (hcase : (5 ≤ q ∧ e = 1) ∨ (q = 3 ∧ e = 2) ∨ (q = 2 ∧ e = 2))
    (hqe : q ^ e ∣ a - 1) :
    seqC (a : ℤ) k ≠ 1 := by
  intro hk1
  set m := k - 2
  have hkm : k = m + 2 := by omega
  rw [hkm] at hk1
  -- Extract exact q-parts of (a - 1) and (m + 2) * (m + 1).
  obtain ⟨f, d', hd_eq, hndvd_d'⟩ := exists_prime_pow_mul_not_dvd hq (a - 1) (by omega)
  have hef : e ≤ f := le_of_pow_dvd_pow_mul_not_dvd hq hndvd_d' (hd_eq ▸ hqe)
  have hcase_f : (5 ≤ q ∧ 1 ≤ f) ∨ (q = 3 ∧ 2 ≤ f) ∨ (q = 2 ∧ 2 ≤ f) := by
    rcases hcase with ⟨h1, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact Or.inl ⟨h1, by omega⟩
    · exact Or.inr (Or.inl ⟨rfl, by omega⟩)
    · exact Or.inr (Or.inr ⟨rfl, by omega⟩)
  obtain ⟨t, w, hw_eq, hndvd_w⟩ :=
    exists_prime_pow_mul_not_dvd hq ((m + 2) * (m + 1)) (Nat.mul_pos (by omega) (by omega))
  have hq0 : (q : ℤ) ≠ 0 := by exact_mod_cast hq.ne_zero
  have hdZ : (a : ℤ) - 1 = (q : ℤ) ^ f * (d' : ℤ) := by
    have hnat : (a - 1 : ℕ) = q ^ f * d' := hd_eq
    have hcast : ((a - 1 : ℕ) : ℤ) = ((q ^ f * d' : ℕ) : ℤ) := congrArg Nat.cast hnat
    push_cast [Nat.cast_sub (by omega : 1 ≤ a)] at hcast
    exact hcast
  have hqfd : (q : ℤ) ^ f ∣ (a : ℤ) - 1 := ⟨(d' : ℤ), hdZ⟩
  -- Multiply seqC_add_two_split by 2: leading term equals sum of j >= 3 terms.
  have hsplit := seqC_add_two_split (a : ℤ) m
  rw [hk1] at hsplit
  have h2choose : (2 : ℤ) * (Nat.choose (m + 2) 2 : ℤ)
      = ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) := by
    exact_mod_cast two_mul_choose_two m
  have hlead_eq : ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) * ((a : ℤ) - 1) * (a : ℤ)
      = ∑ i ∈ Finset.range m,
          2 * (Nat.choose (m + 2) (i + 3) : ℤ) * seqU (a : ℤ) (i + 3) := by
    have h2s : (2 : ℤ) * (Nat.choose (m + 2) 2 : ℤ) * ((a : ℤ) - 1) * (a : ℤ)
        = (2 : ℤ) * ∑ i ∈ Finset.range m,
            (Nat.choose (m + 2) (i + 3) : ℤ) * seqU (a : ℤ) (i + 3) := by
      linear_combination 2 * hsplit
    rw [h2choose, Finset.mul_sum] at h2s
    refine h2s.trans (Finset.sum_congr rfl fun i _ => by ring)
  -- Every j = i + 3 term in the sum is divisible by q^(t + f + 1).
  have hsum_dvd : (q : ℤ) ^ (t + f + 1)
      ∣ ∑ i ∈ Finset.range m,
          2 * (Nat.choose (m + 2) (i + 3) : ℤ) * seqU (a : ℤ) (i + 3) := by
    apply Finset.dvd_sum
    intro i _
    set j := i + 3
    have hj3 : 3 ≤ j := by omega
    have hj_pred : j - 1 = i + 2 := by omega
    obtain ⟨r, s, hrs, hndvd_s⟩ :=
      exists_prime_pow_mul_not_dvd hq (j * (j - 1)) (Nat.mul_pos (by omega) (by omega))
    have hch : j * (j - 1) * Nat.choose (m + 2) j
        = (m + 2) * (m + 1) * Nat.choose m (i + 1) := by
      rw [hj_pred]; exact choose_mul_pair m (i + 1)
    have hchZ : ((j * (j - 1) : ℕ) : ℤ) * (Nat.choose (m + 2) j : ℤ)
        = (((m + 2) * (m + 1) : ℕ) : ℤ) * (Nat.choose m (i + 1) : ℤ) := by
      exact_mod_cast hch
    have hident : (q : ℤ) ^ r * ((s : ℤ) * (2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j))
        = 2 * (((m + 2) * (m + 1) : ℕ) : ℤ) * seqU (a : ℤ) j * (Nat.choose m (i + 1) : ℤ) := by
      have hrsZ : ((j * (j - 1) : ℕ) : ℤ) = (q : ℤ) ^ r * (s : ℤ) := by exact_mod_cast hrs
      linear_combination 2 * seqU (a : ℤ) j * hchZ
        - 2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j * hrsZ
    set eps : ℕ := if q = 2 then 1 else 0
    have hdvd_2 : (q : ℤ) ^ eps ∣ (2 : ℤ) := by
      by_cases hq2 : q = 2
      · subst hq2; simp only [eps, if_pos rfl, pow_one]; exact dvd_refl _
      · simp only [eps, if_neg hq2, pow_zero]; exact one_dvd _
    have hdvd_m : (q : ℤ) ^ t ∣ (((m + 2) * (m + 1) : ℕ) : ℤ) :=
      ⟨(w : ℤ), by exact_mod_cast hw_eq⟩
    have hdvd_u : (q : ℤ) ^ (f * ((j + 1) / 2)) ∣ seqU (a : ℤ) j := by
      have hu1 := seqU_dvd (a : ℤ) j (by omega)
      have hu2 : ((q : ℤ) ^ f) ^ ((j + 1) / 2) ∣ ((a : ℤ) - 1) ^ ((j + 1) / 2) :=
        pow_dvd_pow_of_dvd hqfd _
      rw [← pow_mul] at hu2
      exact dvd_trans hu2 hu1
    have hdvd_rhs : (q : ℤ) ^ (eps + t + f * ((j + 1) / 2))
        ∣ 2 * (((m + 2) * (m + 1) : ℕ) : ℤ) * seqU (a : ℤ) j * (Nat.choose m (i + 1) : ℤ) := by
      rw [pow_add, pow_add]
      exact dvd_mul_of_dvd_left (mul_dvd_mul (mul_dvd_mul hdvd_2 hdvd_m) hdvd_u) _
    have hexp_le : r + (t + f + 1) ≤ eps + t + f * ((j + 1) / 2) := by
      have hqr : q ^ r ∣ j * (j - 1) := ⟨s, hrs⟩
      have hb := exp_bound_qadic hq hj3 hcase_f hqr
      have hmul_eq : f * ((j + 1) / 2) = f * ((j + 1) / 2 - 1) + f := by
        have h1 : 1 ≤ (j + 1) / 2 := by omega
        calc f * ((j + 1) / 2) = f * (((j + 1) / 2 - 1) + 1) := by congr 1; omega
          _ = f * ((j + 1) / 2 - 1) + f := by ring
      dsimp only [eps]
      omega
    have hdvd_lhs : (q : ℤ) ^ (r + (t + f + 1))
        ∣ (q : ℤ) ^ r * ((s : ℤ) * (2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j)) := by
      rw [hident]
      exact dvd_trans (pow_dvd_pow (q : ℤ) hexp_le) hdvd_rhs
    obtain ⟨c, hc⟩ := hdvd_lhs
    rw [pow_add, mul_assoc] at hc
    have hcancel : (s : ℤ) * (2 * (Nat.choose (m + 2) j : ℤ) * seqU (a : ℤ) j)
        = (q : ℤ) ^ (t + f + 1) * c := by
      apply mul_left_cancel₀ (pow_ne_zero r hq0)
      linear_combination hc
    have hcop_s : IsCoprime ((q : ℤ) ^ (t + f + 1)) (s : ℤ) :=
      (isCoprime_of_prime_not_dvd hq (fun h => hndvd_s (Int.ofNat_dvd.mp h))).pow_left
    exact dvd_of_isCoprime_mul_left hcop_s ⟨c, hcancel⟩
  -- Contradiction: q^(t + f + 1) divides q^(t + f) * (w * d' * a), forcing q ∣ w * d' * a.
  rw [← hlead_eq] at hsum_dvd
  have hlead_fac : ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) * ((a : ℤ) - 1) * (a : ℤ)
      = (q : ℤ) ^ (t + f) * ((w : ℤ) * (d' : ℤ) * (a : ℤ)) := by
    have hwZ : ((m + 2 : ℕ) : ℤ) * ((m + 1 : ℕ) : ℤ) = (q : ℤ) ^ t * (w : ℤ) := by
      exact_mod_cast hw_eq
    rw [hwZ, hdZ, pow_add]; ring
  rw [hlead_fac] at hsum_dvd
  obtain ⟨c, hc⟩ := hsum_dvd
  rw [pow_succ, mul_assoc] at hc
  have hq_prod : (q : ℤ) ∣ (w : ℤ) * (d' : ℤ) * (a : ℤ) :=
    ⟨c, by
      apply mul_left_cancel₀ (pow_ne_zero (t + f) hq0)
      linear_combination hc⟩
  have hq_int : Prime (q : ℤ) := Nat.prime_iff_prime_int.mp hq
  have hndvd_a : ¬ ((q : ℤ) ∣ (a : ℤ)) := by
    intro ⟨u, hu⟩
    have hq_d : (q : ℤ) ∣ (a : ℤ) - 1 :=
      dvd_trans (dvd_pow_self (q : ℤ) (by
        rcases hcase_f with ⟨_, hf⟩ | ⟨_, hf⟩ | ⟨_, hf⟩ <;> omega)) hqfd
    obtain ⟨v, hv⟩ := hq_d
    have h1 : (q : ℤ) ∣ 1 := ⟨u - v, by linear_combination hu - hv⟩
    have hle := Int.le_of_dvd (by omega : (0 : ℤ) < 1) h1
    have hq2 : (2 : ℤ) ≤ (q : ℤ) := by exact_mod_cast hq.two_le
    omega
  rcases hq_int.dvd_or_dvd hq_prod with hwd | ha_dvd
  · rcases hq_int.dvd_or_dvd hwd with hw_dvd | hd_dvd
    · exact hndvd_w (Int.ofNat_dvd.mp hw_dvd)
    · exact hndvd_d' (Int.ofNat_dvd.mp hd_dvd)
  · exact hndvd_a ha_dvd

/-! ## 4. Complete classification of `a ≥ 3` & universal aligned closure -/

private theorem exists_two_three_pow :
    ∀ n : ℕ, 1 ≤ n → (∀ q : ℕ, Nat.Prime q → 5 ≤ q → ¬ (q ∣ n)) →
      ∃ r s : ℕ, n = 2 ^ r * 3 ^ s := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn hno
    rcases eq_or_lt_of_le hn with rfl | hn2
    · exact ⟨0, 0, by norm_num⟩
    · set p := Nat.minFac n
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      have hpn : p ∣ n := Nat.minFac_dvd n
      have hlt5 : p < 5 := by
        by_contra hge
        exact hno p hp (by omega) hpn
      obtain ⟨n', hn'eq⟩ := hpn
      have hn'pos : 1 ≤ n' := by
        rcases Nat.eq_zero_or_pos n' with rfl | hpos
        · rw [Nat.mul_zero] at hn'eq; omega
        · exact hpos
      have hn'lt : n' < n := by
        rw [hn'eq]
        calc n' = 1 * n' := (Nat.one_mul n').symm
          _ < p * n' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      have hno' : ∀ q : ℕ, Nat.Prime q → 5 ≤ q → ¬ (q ∣ n') :=
        fun q hq hq5 hqn' => hno q hq hq5 (dvd_trans hqn' ⟨p, by rw [hn'eq, mul_comm]⟩)
      obtain ⟨r, s, hrs⟩ := ih n' hn'lt hn'pos hno'
      have hp2 : 2 ≤ p := hp.two_le
      have hpcases : p = 2 ∨ p = 3 ∨ p = 4 := by omega
      rcases hpcases with hp_eq | hp_eq | hp_eq
      · refine ⟨r + 1, s, ?_⟩
        rw [hn'eq, hp_eq, hrs, pow_succ]; ring
      · refine ⟨r, s + 1, ?_⟩
        rw [hn'eq, hp_eq, hrs, pow_succ]; ring
      · rw [hp_eq] at hp; norm_num at hp

theorem exists_qadic_witness {a : ℕ} (ha : 3 ≤ a) (h3 : a ≠ 3) (h4 : a ≠ 4) (h7 : a ≠ 7) :
    (∃ q : ℕ, Nat.Prime q ∧ 5 ≤ q ∧ q ∣ a - 1) ∨
    9 ∣ a - 1 ∨
    4 ∣ a - 1 := by
  by_contra hnone
  have hno5 : ∀ q : ℕ, Nat.Prime q → 5 ≤ q → ¬ (q ∣ a - 1) :=
    fun q hq hq5 hd => hnone (Or.inl ⟨q, hq, hq5, hd⟩)
  have hno9 : ¬ (9 ∣ a - 1) := fun h => hnone (Or.inr (Or.inl h))
  have hno4 : ¬ (4 ∣ a - 1) := fun h => hnone (Or.inr (Or.inr h))
  obtain ⟨r, s, hrs⟩ := exists_two_three_pow (a - 1) (by omega) hno5
  have hr2 : r ≤ 1 := by
    by_contra hr
    apply hno4
    rw [hrs]
    exact dvd_mul_of_dvd_left
      (dvd_trans (by norm_num : (4 : ℕ) ∣ 2 ^ 2) (pow_dvd_pow 2 (by omega : 2 ≤ r))) _
  have hs2 : s ≤ 1 := by
    by_contra hs
    apply hno9
    rw [hrs]
    exact dvd_mul_of_dvd_right
      (dvd_trans (by norm_num : (9 : ℕ) ∣ 3 ^ 2) (pow_dvd_pow 3 (by omega : 2 ≤ s))) _
  have hrc : r = 0 ∨ r = 1 := by omega
  have hsc : s = 0 ∨ s = 1 := by omega
  rcases hrc with rfl | rfl <;> rcases hsc with rfl | rfl <;> (norm_num at hrs; omega)

/-- Universal recurrence kill: `seqC a k ≠ ±1` for ALL `a ≥ 3` and ALL `k ≥ 2`. -/
theorem seqC_ne_pm_one_all {a k : ℕ} (ha : 3 ≤ a) (hk : 2 ≤ k) :
    seqC (a : ℤ) k ≠ 1 ∧ seqC (a : ℤ) k ≠ -1 := by
  by_cases h3 : a = 3
  · subst h3; exact seqC_three_ne_pm_one hk
  by_cases h4 : a = 4
  · subst h4; exact seqC_four_ne_pm_one hk
  by_cases h7 : a = 7
  · subst h7; exact seqC_seven_ne_pm_one hk
  have ha4 : 4 ≤ a := by omega
  refine ⟨?_, seqC_ne_neg_one_of_four_le ha4 k⟩
  rcases exists_qadic_witness ha h3 h4 h7 with ⟨q, hq, hq5, hqd⟩ | h9 | h4d
  · exact seqC_ne_one_of_qadic ha4 hk hq (Or.inl ⟨hq5, rfl⟩) (by simpa using hqd)
  · exact seqC_ne_one_of_qadic ha4 hk Nat.prime_three (Or.inr (Or.inl ⟨rfl, rfl⟩))
      (by simpa using h9)
  · exact seqC_ne_one_of_qadic ha4 hk Nat.prime_two (Or.inr (Or.inr ⟨rfl, rfl⟩))
      (by simpa using h4d)

/-- Universal aligned-solution kill: no aligned H1 solution exists for any `a ≥ 3`, `k ≥ 2`. -/
theorem aligned_impossible {a b k : ℕ} (ha : 3 ≤ a) (hk : 2 ≤ k)
    (haligned : ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      (gammaElt a b = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)) ∨
       QuadElt.conj (rOf a) (gammaElt a b)
         = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)))) :
    False := by
  have hy := aligned_yCoeff_eq_pm_one ha b k haligned
  have heq : yCoeff a k = seqC (a : ℤ) k :=
    eq_seqC (yCoeff_zero a) (yCoeff_one a) (yCoeff_succ_succ a) k
  have hne := seqC_ne_pm_one_all ha hk
  rw [heq] at hy
  rcases hy with h1 | hm1
  · exact hne.1 h1
  · exact hne.2 hm1

/-! ## 5. Prime-power closure (all `a = p^e ≥ 3`) & `a = 6` end-to-end closure -/

/-- Unconditional H1 closure for EVERY prime power `a = p^e ≥ 3` and ALL odd `M = 2k + 1 ≥ 5`. -/
theorem prime_power_impossible {a b k p e : ℕ} (ha : 3 ≤ a) (hk : 2 ≤ k)
    (hp : Nat.Prime p) (he : 1 ≤ e) (hape : a = p ^ e)
    (hsol : ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1)) :
    False :=
  aligned_impossible ha hk (aligned_eq_of_prime_power ha hp he hape hsol)

/-- End-to-end unconditional H1 closure for composite base `a = 6`, all odd `M = 2k + 1 ≥ 5`. -/
theorem six_impossible {b k : ℕ} (hk : 2 ≤ k)
    (hsol : ((6 : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * 6 + 1)
        = 4 * (6 : ℤ) ^ (2 * k + 1)) :
    False :=
  aligned_impossible (a := 6) (by omega) hk (six_implies_aligned b k hsol)


end GoormaghtighQAdic

-- ===== h2_free_kills.lean =====

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Universal Free Kills & Quadratic Bridge

Zero `sorry`, zero `nlinarith`, standard axioms only.

Proves for any solution `x^2 + x + 1 = repunit y (2 * t)` (`y ≥ 2`, `t ≥ 2`):
  1. `repunit_even_factor`: `repunit y (2 * t) = (y ^ t + 1) * repunit y t`
  2. `h2_quad_eq`: `(y - 1) * (2 * x + 1)^2 + (3 * y + 1) = 4 * y^(2 * t)`
  3. `h2_even_y`: `Even y` (kills all odd `y`)
  4. `h2_not_mod_three_eq_one`: `y % 3 ≠ 1` (kills all `y ≡ 4 (mod 6)`)
  5. `h2_odd_t_of_mod_three_eq_two`: `y % 3 = 2 → Odd t`
  6. `h2_no_prime_two_mod_three_dvd_factor`: no prime `p ≡ 2 (mod 3)` divides `y ^ t + 1`
     (and for `Odd t`, none divides `y + 1`)
  7. `h2_nine_not_dvd_factor`: `¬ (9 ∣ y ^ t + 1)` (kills `y ≡ 8 (mod 9)` when `Odd t`)
  8. `h2_sub_one_not_sq`: `y - 1 ≠ c ^ 2` for all `c : ℕ`. -/

namespace GoormaghtighH2Free

/-- Local repunit definition matching `Goormaghtigh.repunit` (swap to
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

theorem sub_one_mul_repunit_add_one {a : ℕ} (ha : 1 ≤ a) :
    ∀ n : ℕ, (a - 1) * repunit a n + 1 = a ^ n
  | 0 => by simp [repunit]
  | n + 1 => by
    have ih := sub_one_mul_repunit_add_one ha n
    rw [repunit, Finset.sum_range_succ, ← repunit, Nat.mul_add, pow_succ]
    zify [ha] at ih ⊢
    linear_combination ih

theorem repunit_even_factor {y : ℕ} (hy : 2 ≤ y) (t : ℕ) :
    repunit y (2 * t) = (y ^ t + 1) * repunit y t := by
  apply Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1)
  have h1 := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) (2 * t)
  have h2 := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) t
  zify [show 1 ≤ y by omega] at h1 h2 ⊢
  have hsq : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [← pow_mul, mul_comm]
  linear_combination h1 - ((y : ℤ) ^ t + 1) * h2 - hsq

/-- Quadratic-order equation for H2: `(y - 1) * (2 * x + 1)^2 + (3 * y
+ 1) = 4 * y^(2 * t)`. -/
theorem h2_quad_eq {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
      = 4 * (y : ℤ) ^ (2 * t) := by
  have hgeom := sub_one_mul_repunit_add_one (by omega : 1 ≤ y) (2 * t)
  rw [← hsol] at hgeom
  zify [show 1 ≤ y by omega] at hgeom
  linear_combination 4 * hgeom

/-- Free Kill 1 (Parity): `y` must be even. -/
theorem h2_even_y {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : Even y := by
  rw [repunit_even_factor hy t] at hsol
  have hodd_lhs : Odd (x ^ 2 + x + 1) := by
    rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
    · exact ⟨2 * k ^ 2 + k, by ring⟩
    · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩
  by_contra hnot
  rw [Nat.not_even_iff_odd] at hnot
  have heven_fac : Even (y ^ t + 1) := by
    obtain ⟨k, hk⟩ := hnot.pow (n := t)
    exact ⟨k + 1, by omega⟩
  have heven_rhs : Even ((y ^ t + 1) * repunit y t) := heven_fac.mul_right _
  rw [← hsol] at heven_rhs
  exact (Nat.not_even_iff_odd.mpr hodd_lhs) heven_rhs

/-- Free Kill 2 (Mod 3): `y % 3 ≠ 1`, eliminating all `y ≡ 4 (mod 6)`.
-/
theorem h2_not_mod_three_eq_one {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : y % 3 ≠ 1 := by
  intro hy1
  have hq := h2_quad_eq hy hsol
  have hy3 : (3 : ℤ) ∣ (y : ℤ) - 1 := by omega
  obtain ⟨k, hk⟩ := hy3
  have hpow : (3 : ℤ) ∣ (y : ℤ) ^ (2 * t) - 1 := by
    have h1 : (y : ℤ) % 3 = 1 := by omega
    have hmod : ∀ n : ℕ, ((y : ℤ) ^ n) % 3 = 1 := by
      intro n
      induction n with
      | zero => norm_num
      | succ n ih => rw [pow_succ, Int.mul_emod, ih, h1]; norm_num
    have := hmod (2 * t)
    omega
  obtain ⟨m, hm⟩ := hpow
  -- From hq: 3*(y) + 1 ≡ 4 (mod 3), while 4*y^(2t) ≡ 4 (mod 3) — use factor directly!
  -- Direct factor check: y^t + 1 ≡ 2 (mod 3), so some prime p ≡ 2 (mod 3) divides y^t + 1.
  clear hq hk hm hpow
  rw [repunit_even_factor hy t] at hsol
  have hfac_mod : (y ^ t + 1) % 3 = 2 := by
    have hpow3 : ∀ n : ℕ, y ^ n % 3 = 1 := by
      intro n
      induction n with
      | zero => norm_num
      | succ n ih => rw [pow_succ, Nat.mul_mod, ih, hy1]
    rw [Nat.add_mod, hpow3 t]
  -- Every prime factor of x^2 + x + 1 is 3 or ≡ 1 (mod 3), so no divisor can be ≡ 2 (mod 3).
  have hdiv : (y ^ t + 1) ∣ x ^ 2 + x + 1 := ⟨repunit y t, hsol⟩
  have hno2 : ∀ d : ℕ, d ∣ x ^ 2 + x + 1 → d % 3 ≠ 2 := by
    intro d
    induction d using Nat.strong_induction_on with
    | h d ih =>
      intro hdvd hd2
      have hd1 : 2 ≤ d := by omega
      set p := Nat.minFac d
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      obtain ⟨d', hd'⟩ := Nat.minFac_dvd d
      have hp_dvd_x : p ∣ x ^ 2 + x + 1 := dvd_trans ⟨d', hd'⟩ hdvd
      have hp_ne2 : p % 3 ≠ 2 := by
        intro hp2
        -- In ZMod p, (2*x + 1)^2 = -3, so (-3) is a square mod p; impossible for p ≡ 2 (mod 3).
        haveI : Fact (Nat.Prime p) := ⟨hp⟩
        have hodd_p : p ≠ 2 := by
          intro h2; subst h2
          have hodd : Odd (x ^ 2 + x + 1) := by
            rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
            · exact ⟨2 * k ^ 2 + k, by ring⟩
            · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩
          exact (Nat.not_even_iff_odd.mpr hodd) (even_iff_two_dvd.mpr hp_dvd_x)
        have hsq : IsSquare (-3 : ZMod p) := by
          refine ⟨(2 * x + 1 : ZMod p), ?_⟩
          have h4 : (p : ℤ) ∣ (2 * (x : ℤ) + 1) ^ 2 + 3 := by
            obtain ⟨q, hq⟩ := hp_dvd_x
            refine ⟨4 * (q : ℤ), ?_⟩
            have hqZ : ((x ^ 2 + x + 1 : ℕ) : ℤ) = (p : ℤ) * (q : ℤ) := by exact_mod_cast hq
            push_cast at hqZ
            linear_combination 4 * hqZ
          have h0 : ((2 * (x : ℤ) + 1) ^ 2 + 3 : ZMod p) = 0 :=
            (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr h4
          push_cast at h0
          linear_combination -h0
        have hleg := legendreSym.eq_one_iff_isSquare (p := p) (a := -3)
          (by
            intro h3
            have h3p : (p : ℤ) ∣ -3 := (ZMod.intCast_zmod_eq_zero_iff_dvd (-3) p).mp h3
            have h3n : p ∣ 3 := by exact_mod_cast dvd_neg.mp h3p
            have := Nat.le_of_dvd (by omega) h3n
            have := hp.two_le
            omega)
        have hleg1 : legendreSym p (-3) = 1 := hleg.mpr hsq
        have hleg_val := legendreSym.mod_three_eq_neg_one (p := p) hp2
        -- Direct Euler/quadratic reciprocity via legendreSym.at_neg_three:
        have hneg3 := legendreSym.at_neg_three (p := p) hodd_p (by
          intro h3; subst h3; omega)
        rw [hleg1] at hneg3
        have : (p % 3 : ZMod 3) = 2 := by rw [hp2]; rfl
        have hmod3 : (p : ZMod 3) = 2 := by
          rw [← Nat.mod_add_div p 3, hp2]; push_cast; ring
        rw [hmod3] at hneg3
        norm_num at hneg3
      have hd'_pos : 1 ≤ d' := by
        rcases Nat.eq_zero_or_pos d' with rfl | hpos
        · rw [Nat.mul_zero] at hd'; omega
        · exact hpos
      have hd'_lt : d' < d := by
        rw [hd']
        calc d' = 1 * d' := (Nat.one_mul d').symm
          _ < p * d' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      have hp_mod : p % 3 = 0 ∨ p % 3 = 1 := by omega
      rcases hp_mod with hp0 | hp1
      · have : d % 3 = 0 := by rw [hd', Nat.mul_mod, hp0]; norm_num
        omega
      · have hd'2 : d' % 3 = 2 := by
          have : d % 3 = (p % 3 * (d' % 3)) % 3 := by rw [hd', Nat.mul_mod]
          rw [hp1, Nat.one_mul, Nat.mod_mod] at this
          omega
        exact ih d' hd'_lt (dvd_trans ⟨p, by rw [hd', mul_comm]⟩ hdvd) hd'2
  exact hno2 (y ^ t + 1) hdiv hfac_mod

/-- Free Kill 3: `y ≡ 2 (mod 3)` forces `Odd t`. -/
theorem h2_odd_t_of_mod_three_eq_two {x y t : ℕ} (hy : 2 ≤ y) (hy2 : y % 3 = 2)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : Odd t := by
  by_contra hnot
  rw [Nat.not_odd_iff_even] at hnot
  obtain ⟨s, rfl⟩ := hnot
  have h2s : s + s = 2 * s := by omega
  rw [h2s] at hsol
  -- For even t = 2s, y^(2s) ≡ 1 (mod 3), so y^(2s) + 1 ≡ 2 (mod 3).
  have hpow : ∀ n : ℕ, y ^ (2 * n) % 3 = 1 := by
    intro n
    induction n with
    | zero => norm_num
    | succ n ih =>
      rw [show 2 * (n + 1) = 2 * n + 2 by omega, pow_add, pow_two, Nat.mul_mod, ih,
          Nat.mul_mod, hy2]
  have hq := h2_quad_eq hy hsol
  -- Direct mod-9 check on (2x + 1)^2 + 3 = 4*(x^2 + x + 1) is unnecessary; reuse factor mod 3:
  rw [repunit_even_factor hy (2 * s)] at hsol
  have hfac : (y ^ (2 * s) + 1) % 3 = 2 := by rw [Nat.add_mod, hpow s]
  -- Same prime-factor obstruction: y^(2s) + 1 ≡ 2 (mod 3) has a prime factor p ≡ 2 (mod 3).
  have hdiv : (y ^ (2 * s) + 1) ∣ x ^ 2 + x + 1 := ⟨repunit y (2 * s), hsol⟩
  have hno2 : ∀ d : ℕ, d ∣ x ^ 2 + x + 1 → d % 3 ≠ 2 := by
    intro d
    induction d using Nat.strong_induction_on with
    | h d ih =>
      intro hdvd hd2
      set p := Nat.minFac d
      have hp : Nat.Prime p := Nat.minFac_prime (by omega)
      obtain ⟨d', hd'⟩ := Nat.minFac_dvd d
      have hp_dvd_x : p ∣ x ^ 2 + x + 1 := dvd_trans ⟨d', hd'⟩ hdvd
      have hp_ne2 : p % 3 ≠ 2 := by
        intro hp2
        haveI : Fact (Nat.Prime p) := ⟨hp⟩
        have hodd_p : p ≠ 2 := by
          intro h2; subst h2
          have hodd : Odd (x ^ 2 + x + 1) := by
            rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
            · exact ⟨2 * k ^ 2 + k, by ring⟩
            · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩
          exact (Nat.not_even_iff_odd.mpr hodd) (even_iff_two_dvd.mpr hp_dvd_x)
        have hsq : IsSquare (-3 : ZMod p) := by
          refine ⟨(2 * x + 1 : ZMod p), ?_⟩
          have h4 : (p : ℤ) ∣ (2 * (x : ℤ) + 1) ^ 2 + 3 := by
            obtain ⟨q, hq⟩ := hp_dvd_x
            refine ⟨4 * (q : ℤ), ?_⟩
            have hqZ : ((x ^ 2 + x + 1 : ℕ) : ℤ) = (p : ℤ) * (q : ℤ) := by exact_mod_cast hq
            push_cast at hqZ
            linear_combination 4 * hqZ
          have h0 : ((2 * (x : ℤ) + 1) ^ 2 + 3 : ZMod p) = 0 :=
            (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr h4
          push_cast at h0
          linear_combination -h0
        have hleg1 : legendreSym p (-3) = 1 :=
          (legendreSym.eq_one_iff_isSquare (p := p) (a := -3) (by
            intro h3
            have h3p : (p : ℤ) ∣ -3 := (ZMod.intCast_zmod_eq_zero_iff_dvd (-3) p).mp h3
            have h3n : p ∣ 3 := by exact_mod_cast dvd_neg.mp h3p
            have := Nat.le_of_dvd (by omega) h3n
            have := hp.two_le
            omega)).mpr hsq
        have hneg3 := legendreSym.at_neg_three (p := p) hodd_p (by intro h3; subst h3; omega)
        rw [hleg1] at hneg3
        have hmod3 : (p : ZMod 3) = 2 := by
          rw [← Nat.mod_add_div p 3, hp2]; push_cast; ring
        rw [hmod3] at hneg3
        norm_num at hneg3
      have hd'_pos : 1 ≤ d' := by
        rcases Nat.eq_zero_or_pos d' with rfl | hpos
        · rw [Nat.mul_zero] at hd'; omega
        · exact hpos
      have hd'_lt : d' < d := by
        rw [hd']
        calc d' = 1 * d' := (Nat.one_mul d').symm
          _ < p * d' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      have hp_mod : p % 3 = 0 ∨ p % 3 = 1 := by omega
      rcases hp_mod with hp0 | hp1
      · have : d % 3 = 0 := by rw [hd', Nat.mul_mod, hp0]; norm_num
        omega
      · have hd'2 : d' % 3 = 2 := by
          have : d % 3 = (p % 3 * (d' % 3)) % 3 := by rw [hd', Nat.mul_mod]
          rw [hp1, Nat.one_mul, Nat.mod_mod] at this
          omega
        exact ih d' hd'_lt (dvd_trans ⟨p, by rw [hd', mul_comm]⟩ hdvd) hd'2
  exact hno2 (y ^ (2 * s) + 1) hdiv hfac

/-- Free Kill 4 (Mod 9): `9 ∤ x^2 + x + 1`, hence `9 ∤ y^t + 1`. -/
theorem h2_nine_not_dvd_factor {x y t : ℕ} (hy : 2 ≤ y)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : ¬ (9 ∣ y ^ t + 1) := by
  intro h9
  rw [repunit_even_factor hy t] at hsol
  have h9x : 9 ∣ x ^ 2 + x + 1 := by
    rw [hsol]; exact dvd_mul_of_dvd_left h9 _
  have hmod : (x ^ 2 + x + 1) % 9 = 0 := Nat.mod_eq_zero_of_dvd h9x
  have hx9 : x % 9 < 9 := Nat.mod_lt x (by omega)
  have hrew : (x ^ 2 + x + 1) % 9 = ((x % 9) ^ 2 + (x % 9) + 1) % 9 := by
    simp [Nat.add_mod, Nat.mul_mod, pow_two]
  rw [hrew] at hmod
  set r := x % 9
  interval_cases r <;> omega

/-- Free Kill 5 (Square `y - 1`): `y - 1` cannot be a perfect square
for any `y ≥ 2, t ≥ 2`. -/
theorem h2_sub_one_not_sq {x y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    (c : ℤ) (hc : (y : ℤ) - 1 = c ^ 2) : False := by
  set c' : ℤ := |c|
  have hc' : (y : ℤ) - 1 = c' ^ 2 := by rw [hc]; exact (sq_abs c).symm
  have hc'_nn : 0 ≤ c' := abs_nonneg c
  have hfac : (2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1))
      * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1)) = 3 * (y : ℤ) + 1 := by
    have hpow : (y : ℤ) ^ (2 * t) = ((y : ℤ) ^ t) ^ 2 := by rw [← pow_mul, mul_comm]
    linear_combination -hsol + 4 * hpow + (2 * (x : ℤ) + 1) ^ 2 * hc'
  have hsum_ge : 2 * (y : ℤ) ^ t ≤ 2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1) := by
    have : 0 ≤ c' * (2 * (x : ℤ) + 1) := mul_nonneg hc'_nn (by omega)
    linarith
  have hy_sq : (y : ℤ) ^ 2 ≤ (y : ℤ) ^ t := pow_le_pow_right₀ (by omega) ht
  have hbig : 3 * (y : ℤ) + 1 < 2 * (y : ℤ) ^ 2 := by
    set u : ℤ := (y : ℤ) - 2
    have hu : 0 ≤ u := by dsimp only [u]; omega
    have hy_eq : (y : ℤ) = u + 2 := by dsimp only [u]; omega
    have hdiff : 2 * (y : ℤ) ^ 2 - (3 * (y : ℤ) + 1) = 2 * u ^ 2 + 5 * u + 1 := by
      rw [hy_eq]; ring
    have hpos : (0 : ℤ) < 2 * u ^ 2 + 5 * u + 1 := by positivity
    linarith
  have hsum_gt : 3 * (y : ℤ) + 1 < 2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1) := by linarith
  have hdiff_pos : 0 < 2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1) := by
    by_contra hle
    have hprod_le : (2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1))
        * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1)) ≤ 0 :=
      mul_nonpos_of_nonpos_of_nonneg (by linarith) (by linarith)
    linarith
  have hmul_ge : 1 * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1))
      ≤ (2 * (y : ℤ) ^ t - c' * (2 * (x : ℤ) + 1))
        * (2 * (y : ℤ) ^ t + c' * (2 * (x : ℤ) + 1)) :=
    mul_le_mul_of_nonneg_right (by omega) (by linarith)
  linarith


end GoormaghtighH2Free

-- ===== h2_trackB_engine.lean =====

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Track B Engine in `O_y = ℤ[ω_y]`

Reuses `quad_ideal_bridge.lean` and `hensel_split.lean` directly. Zero `sorry`, zero `nlinarith`, zero `ClassGroup`, zero Gauss reduction for Rule A.

Proves:
  1. `h2_no_elem_norm_sub_one`: no `ζ ∈ O_y` has `N(ζ) = y - 1` on any H2 solution (`y ≥ 2, t ≥ 2`).
  2. `h2_aligned_impossible_pos` / `neg` & `h2_prime_power_impossible`:
     kills EVERY aligned H2 branch and EVERY prime-power base `y = p^e ≥ 2`
     (hence ALL `y = 2^e` unconditionally without Ramanujan–Nagell).
  3. `h2_exists_eta_rho_of_split`: on any non-aligned split `y = A * B` (`Even y`),
     builds `η` (`N(η) = (y - 1) * A^(4t)`) and `ρ = η^2 / (y - 1)` (`N(ρ) = A^(8t)`).
  4. `h2_ruleA_kill_pos` / `h2_ruleA_kill_neg`:
     ONE-ELEMENT KILL for any split with `ψ0 ∈ modIdeal y (A^d) Cd` of norm `A^d` and `¬ (8 ∣ d)`
     (kills `y ∈ {18, 24, 36, 38, 48, 60, ...}` with zero non-principality certificates). -/

namespace GoormaghtighH2TrackB

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free

/-! ## 1. Norm of `γ_u` on H2 & impossibility of `N(ζ) = y - 1` -/

theorem norm_gammaElt_h2 {y x t : ℕ}
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t)) :
    QuadElt.norm (rOf y) (sOf y) (gammaElt y x)
      = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
  have h4 := four_mul_norm (rOf y) (sOf y) (gammaElt y x)
  rw [trace_gammaElt, disc_eq, gammaElt_y] at h4
  have h4' : 4 * QuadElt.norm (rOf y) (sOf y) (gammaElt y x)
      = 4 * (((y : ℤ) - 1) * (y : ℤ) ^ (2 * t)) := by
    linear_combination h4 + ((y : ℤ) - 1) * hsol
  linarith

/-- On any H2 solution (`y ≥ 2, t ≥ 2`), no element `ζ ∈ O_y` can have
norm `y - 1`. -/
theorem h2_no_elem_norm_sub_one {y x t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {ζ : QuadElt} (hN : QuadElt.norm (rOf y) (sOf y) ζ = (y : ℤ) - 1) : False := by
  have h4 := four_mul_norm (rOf y) (sOf y) ζ
  rw [hN, disc_eq] at h4
  have hy0 : ζ.y = 0 := by
    by_contra hne
    have hy2 : 1 ≤ ζ.y ^ 2 := by
      have : 1 ≤ |ζ.y| := by omega
      have hsq : 1 * 1 ≤ |ζ.y| * |ζ.y| := mul_le_mul this this (by norm_num) (abs_nonneg _)
      rw [← sq, sq_abs] at hsq
      linarith
    have htr_nn : 0 ≤ (QuadElt.trace (rOf y) ζ) ^ 2 := sq_nonneg _
    have hterm : ((y : ℤ) - 1) * (3 * (y : ℤ) + 1)
        ≤ ((y : ℤ) - 1) * (3 * (y : ℤ) + 1) * ζ.y ^ 2 := by
      simpa only [mul_one] using
        mul_le_mul_of_nonneg_left hy2 (mul_nonneg (by omega) (by omega))
    have hgt : 4 * ((y : ℤ) - 1) < ((y : ℤ) - 1) * (3 * (y : ℤ) + 1) := by
      have h1 : (4 : ℤ) < 3 * (y : ℤ) + 1 := by omega
      exact mul_lt_mul_of_pos_left h1 (by omega)
    linarith
  have hsq : (y : ℤ) - 1 = ζ.x ^ 2 := by
    dsimp [QuadElt.norm] at hN
    rw [hy0] at hN
    linear_combination -hN
  exact h2_sub_one_not_sq hy ht hsol ζ.x hsq

/-! ## 2. H2 Prime Dichotomy, Aligned Collapse & All Prime Powers `y =
p^e ≥ 2` -/

theorem h2_gamma_split_at_prime {y x t p e : ℕ} (hp : Nat.Prime p)
    (he : 1 ≤ e) (hpe : p ^ e ∣ y)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {c : ℤ} (hpoly : (p : ℤ) ^ (e * (2 * t)) ∣ polyA y c)
    (hcongr : (p : ℤ) ∣ c - root0 y) :
    (p : ℤ) ^ (e * (2 * t)) ∣ phi c (gammaElt y x) ∨
    (p : ℤ) ^ (e * (2 * t)) ∣ phi (conjRoot y c) (gammaElt y x) := by
  have hpy : p ∣ y := dvd_trans (dvd_pow_self p (by omega)) hpe
  have hcop : IsCoprime (p : ℤ) (polyDerivA y c) :=
    isCoprime_of_dvd_sub (isCoprime_dvd_polyDerivA_root0 hpy) (polyDerivA_sub_dvd y hcongr)
  have hndvd : ¬ ((p : ℤ) ∣ polyDerivA y c * (gammaElt y x).y) := by
    rw [gammaElt_y, mul_one]
    exact not_dvd_of_isCoprime_prime hp hcop
  have hnorm : (p : ℤ) ^ (e * (2 * t)) ∣ QuadElt.norm (rOf y) (sOf y) (gammaElt y x) := by
    rw [norm_gammaElt_h2 hsol]
    have hpeZ : (p : ℤ) ^ e ∣ (y : ℤ) := by exact_mod_cast hpe
    have hpow : (p : ℤ) ^ (e * (2 * t)) ∣ (y : ℤ) ^ (2 * t) := by
      rw [pow_mul]; exact pow_dvd_pow_of_dvd hpeZ (2 * t)
    exact dvd_mul_of_dvd_right hpow _
  exact prime_pow_split_of_norm hp hnorm hpoly hndvd

/-- Core aligned collapse for H2: `y^(2t) ∣ phi C γ` (`N(γ) =
(y-1)*y^(2t)`) is impossible. -/
theorem h2_aligned_impossible_core {y x t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {γ : QuadElt} {C : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hpoly : (y : ℤ) ^ (2 * t) ∣ polyA y C)
    (hcongr : (y : ℤ) ∣ C - root0 y)
    (hphi : (y : ℤ) ^ (2 * t) ∣ phi C γ) : False := by
  have hy0 : (y : ℤ) ≠ 0 := by omega
  have hy2t0 : (y : ℤ) ^ (2 * t) ≠ 0 := pow_ne_zero (2 * t) hy0
  set P := QuadElt.mul (rOf y) (sOf y) γ (powElt (rOf y) (sOf y) (alphaElt y) t)
  have hP_pos : (y : ℤ) ^ (2 * t) ∣ phi C P := dvd_phi_mul_left hpoly hphi _
  have hP_neg : (y : ℤ) ^ (2 * t) ∣ phi (conjRoot y C) P := by
    have hpoly2 : (y : ℤ) ^ 2 ∣ polyA y C :=
      dvd_trans (pow_dvd_pow (y : ℤ) (by omega : 2 ≤ 2 * t)) hpoly
    have hα := dvd_phi_conj_alphaElt_of_sq (dvd_refl y) hpoly2 hcongr
    have hpoly_bar : ((y : ℤ) ^ 2) ^ t ∣ polyA y (conjRoot y C) := by
      rw [polyA_conjRoot, ← pow_mul]; exact hpoly
    have hpow : (y : ℤ) ^ (2 * t)
        ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (alphaElt y) t) := by
      rw [pow_mul]; exact dvd_phi_pow_of_dvd t hpoly_bar hα
    exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_bar) γ hpow
  obtain ⟨η, hη⟩ := dvd_of_phi_both hP_pos hP_neg
    (isCoprime_pow_polyDerivA (dvd_refl y) hcongr (2 * t))
  have hη_norm : QuadElt.norm (rOf y) (sOf y) η = (y : ℤ) - 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hη
    dsimp only [P] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, norm_alphaElt, QuadElt.norm_smul] at h1
    have hp : (y : ℤ) ^ (2 * t) * ((y : ℤ) ^ 2) ^ t = ((y : ℤ) ^ (2 * t)) ^ 2 := by
      rw [← pow_mul, ← pow_mul, ← pow_add]; congr 1; omega
    have h2 : ((y : ℤ) ^ (2 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) η
        = ((y : ℤ) ^ (2 * t)) ^ 2 * ((y : ℤ) - 1) := by
      linear_combination -h1 + ((y : ℤ) - 1) * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 hy2t0) h2
  exact h2_no_elem_norm_sub_one hy ht hsol hη_norm

/-- Unconditional H2 closure for EVERY prime power `y = p^e ≥ 2` (all
`y = 2^e`, no Ramanujan–Nagell). -/
theorem h2_prime_power_impossible {y x t p e : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hp : Nat.Prime p) (he : 1 ≤ e) (hype : y = p ^ e)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t)) : False := by
  obtain ⟨C, hpoly, hcongr⟩ := hensel_lift (dvd_refl y) (2 * t)
  have hpy : p ∣ y := by rw [hype]; exact dvd_pow_self p (by omega)
  have hpe_y : p ^ e ∣ y := by rw [hype]
  have hyZ : (y : ℤ) = (p : ℤ) ^ e := by exact_mod_cast hype
  have hpoly_p : (p : ℤ) ^ (e * (2 * t)) ∣ polyA y C := by rwa [hyZ, ← pow_mul] at hpoly
  have hcongr_p : (p : ℤ) ∣ C - root0 y :=
    dvd_trans (by exact_mod_cast hpy : (p : ℤ) ∣ (y : ℤ)) hcongr
  rcases h2_gamma_split_at_prime hp he hpe_y hsol hpoly_p hcongr_p with hpos | hneg
  · have hpos_y : (y : ℤ) ^ (2 * t) ∣ phi C (gammaElt y x) := by rwa [hyZ, ← pow_mul]
    exact h2_aligned_impossible_core hy ht hsol (norm_gammaElt_h2 hsol) hpoly hcongr hpos_y
  · have hneg_y : (y : ℤ) ^ (2 * t) ∣ phi C (QuadElt.conj (rOf y) (gammaElt y x)) := by
      rw [phi_conj]; rwa [hyZ, ← pow_mul]
    have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
        = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
      rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
    exact h2_aligned_impossible_core hy ht hsol hNc hpoly hcongr hneg_y

/-! ## 3. Non-aligned split `η`, ramified squaring `ρ = η^2 / (y -
1)`, and Zero-Gauss Rule A -/

private theorem polyA_half_even {y : ℕ} (he : Even y) :
    ((y : ℤ) - 1) ∣ polyA y ((y / 2 : ℕ) : ℤ) := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hhalf : (m + m) / 2 = m := by omega
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have hs : sOf (m + m) = ((m : ℤ) * (3 * (m : ℤ) - 1)) := by
    simp only [sOf, if_pos he']
    have hdiv : (m + m) * (3 * (m + m) - 2) / 4 = m * (3 * m - 1) := by
      rcases m with _ | m'
      · norm_num
      · have h1 : (m' + 1 + (m' + 1)) * (3 * (m' + 1 + (m' + 1)) - 2)
            = 4 * ((m' + 1) * (3 * (m' + 1) - 1)) := by omega
        omega
    rw [hdiv]
    rcases m with _ | m'
    · norm_num
    · push_cast [Nat.cast_sub (by omega : 1 ≤ 3 * (m' + 1))]; ring
  rw [polyA, hhalf, hr, hs]
  refine ⟨2 * (m : ℤ), ?_⟩
  push_cast; ring

private theorem sq_dvd_sub_one_of_phi_half {y : ℕ} (he : Even y) {η : QuadElt}
    (hphi : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η) :
    ∃ ρ : QuadElt, QuadElt.mul (rOf y) (sOf y) η η = QuadElt.smul ((y : ℤ) - 1) ρ := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hhalf : (m + m) / 2 = m := by omega
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have hs : sOf (m + m) = (m : ℤ) * (3 * (m : ℤ) - 1) := by
    simp only [sOf, if_pos he']
    have hdiv : (m + m) * (3 * (m + m) - 2) / 4 = m * (3 * m - 1) := by
      rcases m with _ | m'
      · norm_num
      · omega
    rw [hdiv]
    rcases m with _ | m'
    · norm_num
    · push_cast [Nat.cast_sub (by omega : 1 ≤ 3 * (m' + 1))]; ring
  rw [hhalf] at hphi
  obtain ⟨q, hq⟩ := hphi
  dsimp [phi] at hq
  have hx : η.x = (2 * (m : ℤ) - 1) * q - (m : ℤ) * η.y := by
    push_cast at hq; linear_combination hq
  refine ⟨⟨(2 * (m : ℤ) - 1) * q ^ 2 - 2 * (m : ℤ) * q * η.y - (m : ℤ) * η.y ^ 2,
           2 * q * η.y - η.y ^ 2⟩, ?_⟩
  rw [hr, hs]
  apply QuadElt.ext
  · dsimp [QuadElt.mul, QuadElt.smul]
    push_cast; rw [hx]; ring
  · dsimp [QuadElt.mul, QuadElt.smul]
    push_cast; rw [hx]; ring

private theorem dvd_phi_half_gammaElt {y x : ℕ} (he : Even y) :
    ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (gammaElt y x) := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have htr := trace_gammaElt (m + m) x
  have hy := gammaElt_y (m + m) x
  rw [hr] at htr
  dsimp [QuadElt.trace] at htr
  rw [hy] at htr
  refine ⟨(x : ℤ) + 1, ?_⟩
  have hhalf : (m + m) / 2 = m := by omega
  rw [hhalf]
  dsimp [phi]
  rw [hy]
  push_cast at htr ⊢
  linarith

private theorem dvd_phi_half_conj_gammaElt {y x : ℕ} (he : Even y) :
    ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (QuadElt.conj (rOf y) (gammaElt y x)) := by
  obtain ⟨m, rfl⟩ := he
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have htr := trace_gammaElt (m + m) x
  have hy := gammaElt_y (m + m) x
  rw [hr] at htr ⊢
  dsimp [QuadElt.trace] at htr
  rw [hy] at htr
  refine ⟨(x : ℤ), ?_⟩
  have hhalf : (m + m) / 2 = m := by omega
  rw [hhalf]
  dsimp [phi, QuadElt.conj]
  rw [hy]
  push_cast at htr ⊢
  linarith

/-- On any non-aligned H2 split `y = A * B` (`Even y`), build `η` (`N
= (y-1)*A^(4t)`)
    and `ρ = η^2 / (y - 1)` (`N = A^(8t)`). -/
theorem h2_exists_eta_rho_of_split {y t A B : ℕ} (hy : 2 ≤ y) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) {γ : QuadElt} {CA CB : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (8 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ) :
    ∃ η ρ : QuadElt,
      QuadElt.norm (rOf y) (sOf y) η = ((y : ℤ) - 1) * (A : ℤ) ^ (4 * t) ∧
      (A : ℤ) ^ (4 * t) ∣ phi CA η ∧
      QuadElt.norm (rOf y) (sOf y) ρ = (A : ℤ) ^ (8 * t) ∧
      (A : ℤ) ^ (8 * t) ∣ phi CA ρ := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hBa : B ∣ y := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  have hB0 : (B : ℤ) ≠ 0 := by
    intro h0; have : B = 0 := by exact_mod_cast h0
    rw [this, Nat.mul_zero] at hAB; omega
  have hy10 : (y : ℤ) - 1 ≠ 0 := by omega
  have hyZ : (y : ℤ) = (A : ℤ) * (B : ℤ) := by exact_mod_cast hAB
  have hcopAB_Z : IsCoprime (A : ℤ) (B : ℤ) := hcopAB.isCoprime
  -- Step 1: B^(2t) divides W = γ * ᾱ_y^t, giving η.
  set W := QuadElt.mul (rOf y) (sOf y) γ (powElt (rOf y) (sOf y) (alphaBar y) t)
  have hW_B_neg : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) W :=
    dvd_phi_mul_left (by rwa [polyA_conjRoot]) hB _
  have hW_B_pos : (B : ℤ) ^ (2 * t) ∣ phi CB W := by
    cases t with
    | zero => rw [Nat.mul_zero, pow_zero]; exact one_dvd _
    | succ t' =>
      have hpolyB2 : (B : ℤ) ^ 2 ∣ polyA y CB :=
        dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 ≤ 2 * (t' + 1))) hCB_poly
      have hαB := dvd_phi_alphaBar_of_sq hBa hpolyB2 hCB_congr
      have hpoly_pow : ((B : ℤ) ^ 2) ^ (t' + 1) ∣ polyA y CB := by
        rw [← pow_mul]; exact hCB_poly
      have hpow : (B : ℤ) ^ (2 * (t' + 1))
          ∣ phi CB (powElt (rOf y) (sOf y) (alphaBar y) (t' + 1)) := by
        rw [pow_mul]; exact dvd_phi_pow_of_dvd (t' + 1) hpoly_pow hαB
      exact dvd_phi_mul_right hCB_poly γ hpow
  obtain ⟨η, hη⟩ := dvd_of_phi_both hW_B_pos hW_B_neg
    (isCoprime_pow_polyDerivA hBa hCB_congr (2 * t))
  -- Step 2: Norm and φ-divisibilities of η.
  have hη_norm : QuadElt.norm (rOf y) (sOf y) η = ((y : ℤ) - 1) * (A : ℤ) ^ (4 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hη
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, (gamma_identities y 0).2.1,
        QuadElt.norm_smul, hyZ, mul_pow, mul_pow] at h1
    have hpA : (A : ℤ) ^ (2 * t) * ((A : ℤ) ^ 2) ^ t = (A : ℤ) ^ (4 * t) := by
      rw [← pow_mul, ← pow_add]; congr 1; omega
    have hpB : (B : ℤ) ^ (2 * t) * ((B : ℤ) ^ 2) ^ t = ((B : ℤ) ^ (2 * t)) ^ 2 := by
      rw [← pow_mul, ← pow_mul, ← pow_add]; congr 1; omega
    have hmp : ((A : ℤ) ^ 2 * (B : ℤ) ^ 2) ^ t = ((A : ℤ) ^ 2) ^ t * ((B : ℤ) ^ 2) ^ t :=
      mul_pow _ _ _
    have h2 : ((B : ℤ) ^ (2 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) η
        = ((B : ℤ) ^ (2 * t)) ^ 2 * (((y : ℤ) - 1) * (A : ℤ) ^ (4 * t)) := by
      linear_combination -h1 + ((y : ℤ) - 1) * ((A : ℤ) ^ (2 * t) * (B : ℤ) ^ (2 * t)) * hmp
        + ((y : ℤ) - 1) * ((B : ℤ) ^ (2 * t)) ^ 2 * hpA
        + ((y : ℤ) - 1) * ((A : ℤ) ^ (2 * t) * ((A : ℤ) ^ 2) ^ t) * hpB
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hB0)) h2
  have hη_A : (A : ℤ) ^ (4 * t) ∣ phi CA η := by
    have hW_A : (A : ℤ) ^ (4 * t) ∣ phi CA W := by
      cases t with
      | zero => rw [Nat.mul_zero, pow_zero]; exact one_dvd _
      | succ t' =>
        have hpolyA2 : (A : ℤ) ^ 2 ∣ polyA y CA :=
          dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 ≤ 8 * (t' + 1))) hCA_poly
        have hαA := dvd_phi_alphaBar_of_sq hAa hpolyA2 hCA_congr
        have hpoly_pow : ((A : ℤ) ^ 2) ^ (t' + 1) ∣ polyA y CA := by
          rw [← pow_mul]
          exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * (t' + 1) ≤ 8 * (t' + 1))) hCA_poly
        have hpow : (A : ℤ) ^ (2 * (t' + 1))
            ∣ phi CA (powElt (rOf y) (sOf y) (alphaBar y) (t' + 1)) := by
          rw [pow_mul]; exact dvd_phi_pow_of_dvd (t' + 1) hpoly_pow hαA
        have hpoly4t : (A : ℤ) ^ (2 * (t' + 1)) * (A : ℤ) ^ (2 * (t' + 1)) ∣ polyA y CA := by
          rw [← pow_add]
          exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly
        rw [show 4 * (t' + 1) = 2 * (t' + 1) + 2 * (t' + 1) by omega, pow_add]
        exact dvd_phi_mul_of_dvd hpoly4t hA hpow
    rw [hη, phi_smul] at hW_A
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.pow_left.pow_right) hW_A
  have hη_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η := by
    have hW_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) W :=
      dvd_phi_mul_left (polyA_half_even he) hR _
    rw [hη, phi_smul] at hW_R
    exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hBa).pow_right hW_R
  -- Step 3: Square η and divide out (y - 1) to obtain ρ.
  obtain ⟨ρ, hρ⟩ := sq_dvd_sub_one_of_phi_half he hη_R
  have hρ_norm : QuadElt.norm (rOf y) (sOf y) ρ = (A : ℤ) ^ (8 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hρ
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_smul] at h1
    have hp : (A : ℤ) ^ (4 * t) * (A : ℤ) ^ (4 * t) = (A : ℤ) ^ (8 * t) := by
      rw [← pow_add]; congr 1; omega
    have h2 : ((y : ℤ) - 1) ^ 2 * QuadElt.norm (rOf y) (sOf y) ρ
        = ((y : ℤ) - 1) ^ 2 * (A : ℤ) ^ (8 * t) := by
      linear_combination -h1 + ((y : ℤ) - 1) ^ 2 * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 hy10) h2
  have hρ_A : (A : ℤ) ^ (8 * t) ∣ phi CA ρ := by
    have hη2_A : (A : ℤ) ^ (8 * t) ∣ phi CA (QuadElt.mul (rOf y) (sOf y) η η) := by
      rw [show 8 * t = 4 * t + 4 * t by omega, pow_add]
      exact dvd_phi_mul_of_dvd (by rw [← pow_add, show 4 * t + 4 * t = 8 * t by omega]; exact hCA_poly)
        hη_A hη_A
    rw [hρ, phi_smul] at hη2_A
    exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hAa).symm.pow_left hη2_A
  exact ⟨η, ρ, hη_norm, hη_A, hρ_norm, hρ_A⟩

/-- Core H2 Rule A kill (ZERO Gauss reduction): any generator `ψ0 ∈
modIdeal y (A^d) Cd`
    of norm `A^d` with `¬ (8 ∣ d)` kills the split for ALL `t ≥ 2`. -/
theorem h2_ruleA_kill_core {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d) (hd8 : ¬ (8 ∣ d))
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {γ ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ)
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hA0 : (A : ℤ) ≠ 0 := by omega
  -- Upgrade CA to precision 8*t and build η, ρ.
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (8 * t)
  have hCA'_CA : (A : ℤ) ^ (2 * t) ∣ CA' - CA :=
    hensel_unique hAa
      (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t ≤ 8 * t)) hCA'_poly)
      hCA_poly hCA'_congr hCA_congr
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA' γ := (dvd_phi_iff_of_congr hCA'_CA γ).mpr hA_mem
  obtain ⟨η, ρ, hη_norm, hη_A, hρ_norm, hρ_A⟩ :=
    h2_exists_eta_rho_of_split hy he hAB hcopAB hN hR hCA'_poly hCA'_congr hCB_poly hCB_congr hA' hB_mem
  -- Because 8 ∤ d, gcd(8*t, d) ∣ 4*t, so Bézout yields xb ≥ 1, yb with xb * (8*t) = yb * d + 4*t.
  have hgcd_dvd : Nat.gcd (8 * t) d ∣ 4 * t := by
    obtain ⟨k, hk⟩ := Nat.gcd_dvd_left (8 * t) d
    by_cases h2 : 2 ∣ k
    · obtain ⟨k', rfl⟩ := h2
      exact ⟨k', by omega⟩
    · have hcop : Nat.Coprime 8 k := by
        have hcop2 : Nat.Coprime 2 k := Nat.prime_two.coprime_iff_not_dvd.mpr h2
        simpa [show (8 : ℕ) = 2 ^ 3 by norm_num] using hcop2.pow_left 3
      have h8g : 8 ∣ Nat.gcd (8 * t) d := hcop.dvd_of_dvd_mul_right ⟨t, by linarith⟩
      exact False.elim (hd8 (dvd_trans h8g (Nat.gcd_dvd_right (8 * t) d)))
  obtain ⟨xb, yb, hxb1, hbez⟩ := exists_nat_bezout (by omega : 0 < 8 * t) (by omega : 0 < d)
    (by omega : 1 ≤ 4 * t) hgcd_dvd
  -- High-precision Hensel lift C to modulus A^(xb * (8 * t)).
  obtain ⟨C, hC_poly, hC_congr⟩ := hensel_lift hAa (xb * (8 * t))
  have hle_8t : 8 * t ≤ xb * (8 * t) := Nat.le_mul_of_pos_left (8 * t) (by omega)
  have hle_ybd : yb * d ≤ xb * (8 * t) := by omega
  have hC_CA' : (A : ℤ) ^ (8 * t) ∣ C - CA' :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_8t) hC_poly) hCA'_poly hC_congr hCA'_congr
  have hρ_C : (A : ℤ) ^ (8 * t) ∣ phi C ρ := (dvd_phi_iff_of_congr hC_CA' ρ).mpr hρ_A
  have hρx : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C (powElt (rOf y) (sOf y) ρ xb) := by
    have hpoly_x : ((A : ℤ) ^ (8 * t)) ^ xb ∣ polyA y C := by
      rw [← pow_mul, mul_comm]; exact hC_poly
    rw [mul_comm xb (8 * t), pow_mul]
    exact dvd_phi_pow_of_dvd xb hpoly_x hρ_C
  have hψy : (A : ℤ) ^ (yb * d)
      ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb) := by
    cases yb with
    | zero => rw [Nat.zero_mul, pow_zero]; exact one_dvd _
    | succ yb' =>
      have hle_d : d ≤ xb * (8 * t) := by
        have : d ≤ (yb' + 1) * d := Nat.le_mul_of_pos_left d (by omega)
        omega
      have hC_Cd : (A : ℤ) ^ d ∣ C - Cd :=
        hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_d) hC_poly) hCd_poly hC_congr hCd_congr
      have hψ0_C : (A : ℤ) ^ d ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ψ0) := by
        rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]
        exact (dvd_phi_iff_of_congr hC_Cd ψ0).mpr hψ0_mem
      have hpoly_y : ((A : ℤ) ^ d) ^ (yb' + 1) ∣ polyA y (conjRoot y C) := by
        rw [polyA_conjRoot, ← pow_mul, mul_comm]
        exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly
      rw [mul_comm (yb' + 1) d, pow_mul]
      exact dvd_phi_pow_of_dvd (yb' + 1) hpoly_y hψ0_C
  -- Divide A^(yb * d) out of ρ^xb * conj(ψ0)^yb to get ξ of norm A^(4*t).
  set W := QuadElt.mul (rOf y) (sOf y)
    (powElt (rOf y) (sOf y) ρ xb) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb)
  have hW_pos : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C W := dvd_phi_mul_left hC_poly hρx _
  have hW_pos_yb : (A : ℤ) ^ (yb * d) ∣ phi C W :=
    dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hW_pos
  have hW_neg_yb : (A : ℤ) ^ (yb * d) ∣ phi (conjRoot y C) W :=
    dvd_phi_mul_right (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly) _ hψy
  obtain ⟨ξ, hξ⟩ := dvd_of_phi_both hW_pos_yb hW_neg_yb
    (isCoprime_pow_polyDerivA hAa hC_congr (yb * d))
  have hξ_norm : QuadElt.norm (rOf y) (sOf y) ξ = (A : ℤ) ^ (4 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hξ
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, norm_powElt, QuadElt.norm_conj,
        hρ_norm, hψ0_norm, QuadElt.norm_smul] at h1
    have hp : ((A : ℤ) ^ (8 * t)) ^ xb * ((A : ℤ) ^ d) ^ yb
        = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by
      rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, ← pow_add]
      congr 1; linear_combination hbez
    have h2 : ((A : ℤ) ^ (yb * d)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ξ
        = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by
      linear_combination -h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hξ_A : (A : ℤ) ^ (4 * t) ∣ phi C ξ := by
    have hexp : (A : ℤ) ^ (xb * (8 * t)) = (A : ℤ) ^ (yb * d) * (A : ℤ) ^ (4 * t) := by
      rw [← pow_add]; congr 1; omega
    rw [hξ, hexp] at hW_pos
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) hW_pos
  -- Divide A^(4*t) out of η * conj(ξ) to obtain ζ of norm y - 1 ⟹ contradiction!
  have hη_C : (A : ℤ) ^ (4 * t) ∣ phi C η :=
    (dvd_phi_iff_of_congr (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ 8 * t)) hC_CA') η).mpr hη_A
  set Z := QuadElt.mul (rOf y) (sOf y) η (QuadElt.conj (rOf y) ξ)
  have hpoly4t : (A : ℤ) ^ (4 * t) ∣ polyA y C :=
    dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ xb * (8 * t))) hC_poly
  have hZ_pos : (A : ℤ) ^ (4 * t) ∣ phi C Z := dvd_phi_mul_left hpoly4t hη_C _
  have hZ_neg : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) Z := by
    have hξbar : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ξ) := by
      rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]; exact hξ_A
    exact dvd_phi_mul_right (by rwa [polyA_conjRoot]) η hξbar
  obtain ⟨ζ, hζ⟩ := dvd_of_phi_both hZ_pos hZ_neg
    (isCoprime_pow_polyDerivA hAa hC_congr (4 * t))
  have hζ_norm : QuadElt.norm (rOf y) (sOf y) ζ = (y : ℤ) - 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hζ
    dsimp only [Z] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj, hξ_norm, QuadElt.norm_smul] at h1
    have h2 : ((A : ℤ) ^ (4 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ζ
        = ((A : ℤ) ^ (4 * t)) ^ 2 * ((y : ℤ) - 1) := by
      linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  exact h2_no_elem_norm_sub_one hy ht hsol hζ_norm

/-- H2 Rule A kill (`A+`, `B-` orientation on `γ_u`). -/
theorem h2_ruleA_kill_pos {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d) (hd8 : ¬ (8 ∣ d))
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x))
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x))
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False :=
  h2_ruleA_kill_core hy ht he hAB hcopAB hA hd hd8 hsol
    (norm_gammaElt_h2 hsol) (dvd_phi_half_gammaElt he)
    hCA_poly hCA_congr hCB_poly hCB_congr hA_mem hB_mem
    hCd_poly hCd_congr hψ0_norm hψ0_mem

/-- H2 Rule A kill (`A-`, `B+` orientation on `γ_u`, reusing the exact
same single `ψ0`). -/
theorem h2_ruleA_kill_neg {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d) (hd8 : ¬ (8 ∣ d))
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x))
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x))
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False := by
  have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
      = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
    rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA (QuadElt.conj (rOf y) (gammaElt y x)) := by
    rw [phi_conj]; exact hA_mem
  have hB' : (B : ℤ) ^ (2 * t)
      ∣ phi (conjRoot y CB) (QuadElt.conj (rOf y) (gammaElt y x)) := by
    rw [phi_conj, show rOf y - conjRoot y CB = CB by dsimp [conjRoot]; ring]; exact hB_mem
  exact h2_ruleA_kill_core hy ht he hAB hcopAB hA hd hd8 hsol
    hNc (dvd_phi_half_conj_gammaElt he)
    hCA_poly hCA_congr hCB_poly hCB_congr hA' hB'
    hCd_poly hCd_congr hψ0_norm hψ0_mem


end GoormaghtighH2TrackB

-- ===== h2_trackB_ruleB.lean =====

/-!
# Goormaghtigh H2 — Track B Rule B Collapse, GCD Kill & Pronic p-adic Stride Kill

Zero `sorry`, zero `nlinarith`, standard axioms only.

Exports:
  1. `h2_pronic_y_ne_pm_one`: kills `(Ψ · Φ^ℓ).y = ±1` for all `ℓ ≥ 1` whenever
     `p ≥ 3` is prime, `Φ^r ≡ ⟨1, 0⟩ (mod p^2)`, `p ∤ (Ψ · Δ).y`, and no `j ∈ [1, r-1]`
     has `(Ψ · Φ^j).y ≡ ±1 (mod p^2)`.
  2. `h2_ruleB_collapse_core`: given `t = m * (2 * ℓ + 1)` and exact generators
     `η0` (`N = (y-1)*A^(4m)`) and `ψ0` (`N = A^(8m)`), collapses `γ = ζ · Ψ · Φ^ℓ`
     with `N(ζ) = 1`.
  3. `h2_ruleB_gcd_kill_pos` / `neg`: 1-line kill when `g ≥ 2` divides `Ψ.y` and `Φ.y`
     (kills `y = 30 (A=2,3)`, `y = 42 (A=3)`, `y = 54 (A=2)`).
  4. `h2_ruleB_pronic_kill_pos` / `neg`: kills all 6 pronic bases `y ∈ {6, 12, 20, 30, 42, 56}`
     for all `ℓ ≥ 1` (`t = 2ℓ + 1 ≥ 3`). -/

namespace GoormaghtighH2RuleB

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighQAdic
open GoormaghtighH2Free
open GoormaghtighH2TrackB

/-! ## 1. Binomial expansion in `O_y` & `h2_pronic_y_ne_pm_one` -/

private theorem qe_add_comm (α β : QuadElt) : QuadElt.add α β = QuadElt.add β α := by
  ext <;> dsimp [QuadElt.add] <;> ring

private theorem qe_add_assoc (α β γ : QuadElt) :
    QuadElt.add (QuadElt.add α β) γ = QuadElt.add α (QuadElt.add β γ) := by
  ext <;> dsimp [QuadElt.add] <;> ring

private theorem qe_mul_add (r s : ℤ) (α β γ : QuadElt) :
    QuadElt.mul r s α (QuadElt.add β γ)
     = QuadElt.add (QuadElt.mul r s α β) (QuadElt.mul r s α γ) := by
  ext <;> dsimp [QuadElt.mul, QuadElt.add] <;> ring

private theorem qe_add_mul (r s : ℤ) (α β γ : QuadElt) :
    QuadElt.mul r s (QuadElt.add α β) γ
     = QuadElt.add (QuadElt.mul r s α γ) (QuadElt.mul r s β γ) := by
  ext <;> dsimp [QuadElt.mul, QuadElt.add] <;> ring

private theorem qe_smul_add (c : ℤ) (α β : QuadElt) :
    QuadElt.smul c (QuadElt.add α β) = QuadElt.add (QuadElt.smul c α) (QuadElt.smul c β) := by
  ext <;> dsimp [QuadElt.smul, QuadElt.add] <;> ring

private theorem qe_add_smul (c1 c2 : ℤ) (α : QuadElt) :
    QuadElt.smul (c1 + c2) α = QuadElt.add (QuadElt.smul c1 α) (QuadElt.smul c2 α) := by
  ext <;> dsimp [QuadElt.smul, QuadElt.add] <;> ring

/-- Coordinatewise `y`-formula for `Ψ · (1 + c·Δ)^q` via binomial
theorem. -/
theorem mul_pow_one_add_smul_y (r s c : ℤ) (Ψ Δ : QuadElt) :
    ∀ q : ℕ,
     (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q)).y
       = ∑ i ∈ Finset.range (q + 1),
           (Nat.choose q i : ℤ) * c ^ i
             * (QuadElt.mul r s Ψ (powElt r s Δ i)).y
  | 0 => by
    simp only [powElt, QuadElt.mul_one_right, Finset.sum_range_one, Nat.choose_self,
     Nat.cast_one, pow_zero, one_mul]
  | q + 1 => by
    have ih := mul_pow_one_add_smul_y r s c Ψ Δ q
    have ihΔ := mul_pow_one_add_smul_y r s c (QuadElt.mul r s Ψ Δ) Δ q
    have hstep : QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) (q + 1))
       = QuadElt.add
           (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q))
           (QuadElt.smul c (QuadElt.mul r s (QuadElt.mul r s Ψ Δ)
             (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q))) := by
     rw [powElt, qe_mul_add, QuadElt.mul_one_right, mul_smul_right, qe_mul_add, mul_smul_right]
     congr 1
     rw [QuadElt.mul_assoc, QuadElt.mul_assoc]
     congr 1
     rw [mul_comm_qe r s Δ]
    rw [hstep]
    change (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q)).y
       + c * (QuadElt.mul r s (QuadElt.mul r s Ψ Δ)
           (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul c Δ)) q)).y = _
    rw [ih, ihΔ, Finset.mul_sum]
    have hshift : ∑ i ∈ Finset.range (q + 1),
         c * ((Nat.choose q i : ℤ) * c ^ i
           * (QuadElt.mul r s (QuadElt.mul r s Ψ Δ) (powElt r s Δ i)).y)
       = ∑ i ∈ Finset.range (q + 1),
           (Nat.choose q i : ℤ) * c ^ (i + 1)
             * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y := by
     apply Finset.sum_congr rfl
     intro i _
     rw [pow_succ c i, QuadElt.mul_assoc, powElt, mul_comm_qe r s Δ (powElt r s Δ i)]
     ring
    rw [hshift, Finset.sum_range_succ' (fun i => (Nat.choose (q + 1) i : ℤ) * c ^ i
       * (QuadElt.mul r s Ψ (powElt r s Δ i)).y) (q + 1)]
    rw [Finset.sum_range_succ' (fun i => (Nat.choose q i : ℤ) * c ^ i
       * (QuadElt.mul r s Ψ (powElt r s Δ i)).y) q]
    have hlast : (Nat.choose q (q + 1) : ℤ) = 0 := by
     simp [Nat.choose_eq_zero_of_lt (Nat.lt_succ_self q)]
    have hsum_eq :
       (∑ i ∈ Finset.range q, (Nat.choose q (i + 1) : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y)
       + (∑ i ∈ Finset.range (q + 1), (Nat.choose q i : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y)
       = ∑ i ∈ Finset.range (q + 1), (Nat.choose (q + 1) (i + 1) : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y := by
     rw [Finset.sum_range_succ (fun i => (Nat.choose q i : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y) q,
         Finset.sum_range_succ (fun i => (Nat.choose (q + 1) (i + 1) : ℤ) * c ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y) q,
         ← add_assoc, ← Finset.sum_add_distrib]
     congr 1
     · apply Finset.sum_congr rfl
       intro i _
       rw [Nat.choose_succ_succ]; push_cast; ring
     · simp only [Nat.choose_self]
    simp only [Nat.choose_zero_right, Nat.cast_one, pow_zero, one_mul]
    linarith

private theorem three_pow_ge_mul_two : ∀ e : ℕ, 1 ≤ e → e + 2 ≤ 3 ^ e
  | 0, he => by omega
  | 1, _ => by norm_num
  | e + 2, _ => by
    have ih := three_pow_ge_mul_two (e + 1) (by omega)
    rw [pow_succ]; omega

private theorem odd_prime_padic_kill {r s : ℤ} {p : ℕ} (hp : Nat.Prime p) (hp3 : 3 ≤ p)
    {Ψ Δ : QuadElt} (hΨy : Ψ.y = 1) (hndvd : ¬ ((p : ℤ) ∣ (QuadElt.mul r s Ψ Δ).y))
    {q : ℕ} (hq : 1 ≤ q) :
    (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ)) q)).y ≠ 1 ∧
    (QuadElt.mul r s Ψ (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ)) q)).y ≠ -1 := by
  have hbin := mul_pow_one_add_smul_y r s ((p : ℤ) ^ 2) Ψ Δ q
  rw [Finset.sum_range_succ'] at hbin
  simp only [Nat.choose_zero_right, Nat.cast_one, pow_zero, one_mul, powElt,
    QuadElt.mul_one_right, hΨy] at hbin
  -- First kill -1: sum is ≡ 1 (mod p^2), and p^2 ≥ 9 ∤ 2.
  have hne_neg : (QuadElt.mul r s Ψ
     (powElt r s (QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ)) q)).y ≠ -1 := by
    intro hm1
    rw [hm1] at hbin
    have hdvd : (p : ℤ) ^ 2 ∣ (-2 : ℤ) := by
     have hsum : (p : ℤ) ^ 2 ∣ ∑ i ∈ Finset.range q,
         (Nat.choose q (i + 1) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y := by
       apply Finset.dvd_sum
       intro i _
       exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (dvd_pow_self _ (by omega)) _) _
     have heq : ∑ i ∈ Finset.range q,
         (Nat.choose q (i + 1) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 1)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 1))).y = -2 := by linarith
     rwa [heq] at hsum
    have h2 : (p : ℤ) ^ 2 ∣ 2 := dvd_neg.mp hdvd
    have hle := Int.le_of_dvd (by omega) h2
    have hp9 : (9 : ℤ) ≤ (p : ℤ) ^ 2 := by
     have hpZ : (3 : ℤ) ≤ (p : ℤ) := by exact_mod_cast hp3
     have := mul_le_mul hpZ hpZ (by omega) (by omega)
     linarith [show (p : ℤ) ^ 2 = (p : ℤ) * (p : ℤ) by ring]
    omega
  refine ⟨?_, hne_neg⟩
  -- Kill +1 via exact p-adic valuation of q * p^2 * (Ψ * Δ).y:
  intro h1
  rw [h1] at hbin
  obtain ⟨v, w, hqw, hndvd_w⟩ := exists_prime_pow_mul_not_dvd hp q (by omega)
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  -- Split off i = 0 (which is the i_orig = 1 term) from Finset.range q:
  set q' := q - 1
  have hqq' : q = q' + 1 := by omega
  rw [hqq', Finset.sum_range_succ'] at hbin
  simp only [Nat.choose_one_right, pow_one, powElt_one] at hbin
  have hlead_eq : -(((q' + 1 : ℕ) : ℤ) * (p : ℤ) ^ 2 * (QuadElt.mul r s Ψ Δ).y)
     = ∑ i ∈ Finset.range q',
         (Nat.choose (q' + 1) (i + 2) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 2)
           * (QuadElt.mul r s Ψ (powElt r s Δ (i + 2))).y := by linarith
  -- Every i + 2 term is divisible by p^(v + 3):
  have htail_dvd : (p : ℤ) ^ (v + 3) ∣ ∑ i ∈ Finset.range q',
     (Nat.choose (q' + 1) (i + 2) : ℤ) * ((p : ℤ) ^ 2) ^ (i + 2)
       * (QuadElt.mul r s Ψ (powElt r s Δ (i + 2))).y := by
    apply Finset.dvd_sum
    intro i _
    set j := i + 2
    obtain ⟨e, u, hju, hndvd_u⟩ := exists_prime_pow_mul_not_dvd hp j (by omega)
    have hch : j * Nat.choose (q' + 1) j = (q' + 1) * Nat.choose q' (i + 1) := by
     have := Nat.choose_succ_right_eq (q' + 1) (i + 1)
     -- j * C(q' + 1, j) = (q' + 1) * C(q', i + 1)
     rw [show j = (i + 1) + 1 by omega, mul_comm]
     exact (Nat.succ_mul_choose_eq q' (i + 1)).symm |> fun h => by
       have h1 := Nat.choose_mul_factorial_mul_factorial (show i + 2 ≤ q' + 1 by omega)
       -- Use succ_mul_choose_eq directly: (q'+1) * C(q', i+1) = C(q'+1, i+2) * (i+2)
       -- Wait: Nat.succ_mul_choose_eq is (n + 1) * C(n, k) = C(n + 1, k + 1) * (k + 1)
       exact (Nat.succ_mul_choose_eq q' (i + 1)).symm
    have hexp : e + (v + 3) ≤ v + 2 * j := by
     by_cases he0 : e = 0
     · omega
     · have hpe : p ^ e ≤ j := by
         rw [hju]
         have hu1 : 1 ≤ u := by
           rcases Nat.eq_zero_or_pos u with rfl | hpos
           · rw [Nat.mul_zero] at hju; omega
           · exact hpos
         exact Nat.le_mul_of_pos_right _ hu1
       have h3e : 3 ^ e ≤ p ^ e := Nat.pow_le_pow_left hp3 e
       have h3b := three_pow_ge_mul_two e (by omega)
       omega
    have hchZ : ((j : ℕ) : ℤ) * (Nat.choose (q' + 1) j : ℤ)
       = ((q' + 1 : ℕ) : ℤ) * (Nat.choose q' (i + 1) : ℤ) := by exact_mod_cast hch
    have hqwZ : ((q' + 1 : ℕ) : ℤ) = (p : ℤ) ^ v * (w : ℤ) := by
     rw [← hqq']; exact_mod_cast hqw
    have hjuZ : (j : ℤ) = (p : ℤ) ^ e * (u : ℤ) := by exact_mod_cast hju
    have hdvd_mul : (p : ℤ) ^ (e + (v + 3))
       ∣ (p : ℤ) ^ e * ((u : ℤ) * ((Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ 2) ^ j)) := by
     have hrew : (p : ℤ) ^ e * ((u : ℤ) * ((Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ 2) ^ j))
         = (p : ℤ) ^ (v + 2 * j) * ((w : ℤ) * (Nat.choose q' (i + 1) : ℤ)) := by
       rw [← pow_mul, pow_add]
       linear_combination ((p : ℤ) ^ (2 * j)) * hchZ
         - (Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ (2 * j)) * hjuZ
         + (Nat.choose q' (i + 1) : ℤ) * ((p : ℤ) ^ (2 * j)) * hqwZ
     rw [hrew]
     exact dvd_mul_of_dvd_left (pow_dvd_pow (p : ℤ) hexp) _
    obtain ⟨c, hc⟩ := hdvd_mul
    rw [pow_add, mul_assoc] at hc
    have hcancel : (u : ℤ) * ((Nat.choose (q' + 1) j : ℤ) * ((p : ℤ) ^ 2) ^ j)
       = (p : ℤ) ^ (v + 3) * c := mul_left_cancel₀ (pow_ne_zero e hp0) hc
    have hcop_u : IsCoprime ((p : ℤ) ^ (v + 3)) (u : ℤ) :=
     (isCoprime_of_prime_not_dvd hp (fun h => hndvd_u (Int.ofNat_dvd.mp h))).pow_left
    exact dvd_mul_of_dvd_left (dvd_of_isCoprime_mul_left hcop_u ⟨c, hcancel⟩) _
  -- Contradiction: p^(v + 3) divides p^(v + 2) * (w * (Ψ * Δ).y).
  rw [← hlead_eq] at htail_dvd
  have hpos_dvd : (p : ℤ) ^ (v + 3) ∣ ((q' + 1 : ℕ) : ℤ) * (p : ℤ) ^ 2 * (QuadElt.mul r s Ψ Δ).y :=
    dvd_neg.mp htail_dvd
  have hqwZ : ((q' + 1 : ℕ) : ℤ) = (p : ℤ) ^ v * (w : ℤ) := by
    rw [← hqq']; exact_mod_cast hqw
  rw [hqwZ] at hpos_dvd
  have hfac : (p : ℤ) ^ v * (w : ℤ) * (p : ℤ) ^ 2 * (QuadElt.mul r s Ψ Δ).y
     = (p : ℤ) ^ (v + 2) * ((w : ℤ) * (QuadElt.mul r s Ψ Δ).y) := by
    rw [pow_add]; ring
  rw [hfac] at hpos_dvd
  obtain ⟨c, hc⟩ := hpos_dvd
  rw [show v + 3 = (v + 2) + 1 by omega, pow_succ, mul_assoc] at hc
  have hp_prod : (p : ℤ) ∣ (w : ℤ) * (QuadElt.mul r s Ψ Δ).y :=
    ⟨c, mul_left_cancel₀ (pow_ne_zero (v + 2) hp0) hc⟩
  rcases (Nat.prime_iff_prime_int.mp hp).dvd_or_dvd hp_prod with hw_d | hΔ_d
  · exact hndvd_w (Int.ofNat_dvd.mp hw_d)
  · exact hndvd hΔ_d

private theorem qe_mod_congr_mul (r s m : ℤ) {α1 α2 β1 β2 : QuadElt}
    (h1x : m ∣ α1.x - α2.x) (h1y : m ∣ α1.y - α2.y)
    (h2x : m ∣ β1.x - β2.x) (h2y : m ∣ β1.y - β2.y) :
    m ∣ (QuadElt.mul r s α1 β1).x - (QuadElt.mul r s α2 β2).x ∧
    m ∣ (QuadElt.mul r s α1 β1).y - (QuadElt.mul r s α2 β2).y := by
  obtain ⟨a, ha⟩ := h1x; obtain ⟨b, hb⟩ := h1y
  obtain ⟨c, hc⟩ := h2x; obtain ⟨d, hd⟩ := h2y
  constructor
  · refine ⟨a * β1.x + α2.x * c - s * (b * β1.y + α2.y * d), ?_⟩
    dsimp [QuadElt.mul]; linear_combination β1.x * ha + α2.x * hc - s * β1.y * hb - s * α2.y * hd
  · refine ⟨a * β1.y + α2.x * d + b * β1.x + α2.y * c + r * (b * β1.y + α2.y * d), ?_⟩
    dsimp [QuadElt.mul]
    linear_combination β1.y * ha + α2.x * hd + β1.x * hb + α2.y * hc + r * β1.y * hb + r * α2.y * hd

/-- Master pronic stride kill: kills `(Ψ · Φ^ℓ).y = ±1` for ALL `ℓ ≥
1`. -/
theorem h2_pronic_y_ne_pm_one {r s : ℤ} {p rad : ℕ} (hp : Nat.Prime p) (hp3 : 3 ≤ p)
    (hrad : 1 ≤ rad) {Ψ Φ Δ : QuadElt}
    (hΨy : Ψ.y = 1)
    (hΦr : powElt r s Φ rad = QuadElt.add ⟨1, 0⟩ (QuadElt.smul ((p : ℤ) ^ 2) Δ))
    (hndvd : ¬ ((p : ℤ) ∣ (QuadElt.mul r s Ψ Δ).y))
    (hres : ∀ j : ℕ, 1 ≤ j → j < rad →
     ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y - 1) ∧
     ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1))
    {ℓ : ℕ} (hℓ : 1 ≤ ℓ) :
    (QuadElt.mul r s Ψ (powElt r s Φ ℓ)).y ≠ 1 ∧
    (QuadElt.mul r s Ψ (powElt r s Φ ℓ)).y ≠ -1 := by
  set q := ℓ / rad
  set j := ℓ % rad
  have hdiv : ℓ = rad * q + j := (Nat.div_add_mod ℓ rad).symm
  have hj_lt : j < rad := Nat.mod_lt ℓ (by omega)
  rcases Nat.eq_zero_or_pos j with hj0 | hj1
  · have hq1 : 1 ≤ q := by omega
    rw [hdiv, hj0, Nat.add_zero, powElt_mul, hΦr]
    exact odd_prime_padic_kill hp hp3 hΨy hndvd hq1
  · -- For 1 ≤ j < rad, (Ψ · Φ^(rad*q + j)).y ≡ (Ψ · Φ^j).y (mod p^2), contradicting hres.
    have hpow_congr : ∀ n : ℕ,
       (p : ℤ) ^ 2 ∣ (powElt r s (powElt r s Φ rad) n).x - 1 ∧
       (p : ℤ) ^ 2 ∣ (powElt r s (powElt r s Φ rad) n).y - 0 := by
     intro n
     induction n with
     | zero => simp [powElt]
     | succ n ih =>
       rw [powElt, hΦr]
       have hstep := qe_mod_congr_mul r s ((p : ℤ) ^ 2)
         (α2 := ⟨1, 0⟩) (β2 := ⟨1, 0⟩) ih.1 ih.2
         ⟨Δ.x, by dsimp [QuadElt.add, QuadElt.smul]; ring⟩
         ⟨Δ.y, by dsimp [QuadElt.add, QuadElt.smul]; ring⟩
       simpa [QuadElt.mul] using hstep
    have hcongr_y : (p : ℤ) ^ 2 ∣
       (QuadElt.mul r s Ψ (powElt r s Φ ℓ)).y - (QuadElt.mul r s Ψ (powElt r s Φ j)).y := by
     rw [hdiv, powElt_add, powElt_mul, ← QuadElt.mul_assoc,
         mul_comm_qe r s Ψ (powElt r s (powElt r s Φ rad) q), QuadElt.mul_assoc]
     have h := qe_mod_congr_mul r s ((p : ℤ) ^ 2)
       (α2 := ⟨1, 0⟩) (β2 := QuadElt.mul r s Ψ (powElt r s Φ j))
       (hpow_congr q).1 (hpow_congr q).2 (by simp) (by simp)
     simpa [QuadElt.mul_one_left] using h.2
    have hres_j := hres j hj1 hj_lt
    constructor
    · intro h1
     apply hres_j.1
     rw [h1] at hcongr_y
     exact dvd_neg.mp (by simpa [neg_sub] using hcongr_y)
    · intro hm1
     apply hres_j.2
     rw [hm1] at hcongr_y
     have : -1 - (QuadElt.mul r s Ψ (powElt r s Φ j)).y
         = -((QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1) := by ring
     rw [this] at hcongr_y
     exact dvd_neg.mp hcongr_y

/-! ## 2. H2 Rule B Collapse (`t = m * (2 * ℓ + 1)`) -/

/-- Core H2 Rule B collapse: once `t = m * (2 * ℓ + 1)` with exact
generators
    `η0 ∈ R_{y-1} · 𝔄^(4m)` and `ψ0 ∈ 𝔄^(8m)`, `γ = ζ · Ψ · Φ^ℓ` with `N(ζ) = 1`. -/
theorem h2_ruleB_collapse_core {y t A B m ℓ : ℕ} (hy : 3 ≤ y) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hm : 1 ≤ m)
    (ht_eq : t = m * (2 * ℓ + 1))
    {γ η0 ψ0 Ψ Φ : QuadElt} {CA0 CB0 C4m C8m : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA0_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA0) (hCA0_congr : (A : ℤ) ∣ CA0 - root0 y)
    (hCB0_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB0) (hCB0_congr : (B : ℤ) ∣ CB0 - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA0 γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB0) γ)
    (hC4m_poly : (A : ℤ) ^ (4 * m) ∣ polyA y C4m) (hC4m_congr : (A : ℤ) ∣ C4m - root0 y)
    (hη0_norm : QuadElt.norm (rOf y) (sOf y) η0 = ((y : ℤ) - 1) * (A : ℤ) ^ (4 * m))
    (hη0_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η0)
    (hη0_A : (A : ℤ) ^ (4 * m) ∣ phi C4m η0)
    (hC8m_poly : (A : ℤ) ^ (8 * m) ∣ polyA y C8m) (hC8m_congr : (A : ℤ) ∣ C8m - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ (8 * m))
    (hψ0_A : (A : ℤ) ^ (8 * m) ∣ phi C8m ψ0)
    (hΨ_eq : QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ
     = QuadElt.mul (rOf y) (sOf y) η0 (powElt (rOf y) (sOf y) (alphaElt y) m))
    (hΦ_eq : QuadElt.smul ((A : ℤ) ^ (4 * m)) Φ
     = QuadElt.mul (rOf y) (sOf y) ψ0 (powElt (rOf y) (sOf y) (alphaElt y) (2 * m))) :
    ∃ ζ : QuadElt, QuadElt.norm (rOf y) (sOf y) ζ = 1 ∧
     γ = QuadElt.mul (rOf y) (sOf y) ζ
       (QuadElt.mul (rOf y) (sOf y) Ψ (powElt (rOf y) (sOf y) Φ ℓ)) := by
  have ht_split : 4 * m * ℓ + 2 * m = 2 * t := by linear_combination -2 * ht_eq
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hBa : B ∣ y := ⟨A, by rw [hAB, Nat.mul_comm]⟩
  have hy0 : (y : ℤ) ≠ 0 := by omega
  have hy10 : (y : ℤ) - 1 ≠ 0 := by omega
  have hA0 : (A : ℤ) ≠ 0 := by
    intro h0; have : A = 0 := by exact_mod_cast h0
    rw [this, Nat.zero_mul] at hAB; omega
  have hB0 : (B : ℤ) ≠ 0 := by
    intro h0; have : B = 0 := by exact_mod_cast h0
    rw [this, Nat.mul_zero] at hAB; omega
  have hyZ : (y : ℤ) = (A : ℤ) * (B : ℤ) := by exact_mod_cast hAB
  have hcopAB_Z : IsCoprime (A : ℤ) (B : ℤ) := hcopAB.isCoprime
  -- Step 1: High-precision lifts CA and CB.
  obtain ⟨CA, hCA_poly, hCA_congr⟩ := hensel_lift hAa (8 * m + 2 * t)
  obtain ⟨CB, hCB_poly, hCB_congr⟩ := hensel_lift hBa (4 * m + 2 * t)
  have hγ_A : (A : ℤ) ^ (2 * t) ∣ phi CA γ :=
    (dvd_phi_iff_of_congr (hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
     hCA0_poly hCA_congr hCA0_congr) γ).mpr hA_mem
  have hγ_B : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ := by
    have h := hensel_unique hBa (dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly)
     hCB0_poly hCB_congr hCB0_congr
    have hbar : (B : ℤ) ^ (2 * t) ∣ conjRoot y CB - conjRoot y CB0 := by
     have heq : conjRoot y CB - conjRoot y CB0 = -(CB - CB0) := by dsimp [conjRoot]; ring
     rw [heq]; exact dvd_neg.mpr h
    exact (dvd_phi_iff_of_congr hbar γ).mpr hB_mem
  have hη0_CA : (A : ℤ) ^ (4 * m) ∣ phi CA η0 :=
    (dvd_phi_iff_of_congr (hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
     hC4m_poly hCA_congr hC4m_congr) η0).mpr hη0_A
  have hψ0_CA : (A : ℤ) ^ (8 * m) ∣ phi CA ψ0 :=
    (dvd_phi_iff_of_congr (hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly)
     hC8m_poly hCA_congr hC8m_congr) ψ0).mpr hψ0_A
  -- Step 2: Norms and φ-divisibilities of Φ and Ψ.
  have hΦ_norm : QuadElt.norm (rOf y) (sOf y) Φ = (y : ℤ) ^ (4 * m) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hΦ_eq
    rw [QuadElt.norm_smul, QuadElt.norm_mul, norm_powElt, hψ0_norm, norm_alphaElt] at h1
    have hp : (A : ℤ) ^ (8 * m) * ((y : ℤ) ^ 2) ^ (2 * m)
       = ((A : ℤ) ^ (4 * m)) ^ 2 * (y : ℤ) ^ (4 * m) := by
     rw [← pow_mul, ← pow_mul]; congr 1; ring
    have h2 : ((A : ℤ) ^ (4 * m)) ^ 2 * QuadElt.norm (rOf y) (sOf y) Φ
       = ((A : ℤ) ^ (4 * m)) ^ 2 * (y : ℤ) ^ (4 * m) := by linear_combination h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hΨ_norm : QuadElt.norm (rOf y) (sOf y) Ψ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * m) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hΨ_eq
    rw [QuadElt.norm_smul, QuadElt.norm_mul, norm_powElt, hη0_norm, norm_alphaElt] at h1
    have hp : (A : ℤ) ^ (4 * m) * ((y : ℤ) ^ 2) ^ m
       = ((A : ℤ) ^ (2 * m)) ^ 2 * (y : ℤ) ^ (2 * m) := by
     rw [← pow_mul, ← pow_mul]; congr 1; ring
    have h2 : ((A : ℤ) ^ (2 * m)) ^ 2 * QuadElt.norm (rOf y) (sOf y) Ψ
       = ((A : ℤ) ^ (2 * m)) ^ 2 * (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) := by
     linear_combination h1 + ((y : ℤ) - 1) * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hΦ_A : (A : ℤ) ^ (4 * m) ∣ phi CA Φ := by
    have h1 : (A : ℤ) ^ (4 * m) * (A : ℤ) ^ (4 * m)
       ∣ phi CA (QuadElt.smul ((A : ℤ) ^ (4 * m)) Φ) := by
     rw [hΦ_eq, ← pow_add, show 4 * m + 4 * m = 8 * m by omega]
     exact dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hψ0_CA _
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
  have hB2_alpha : (B : ℤ) ^ 2 ∣ phi (conjRoot y CB) (alphaElt y) :=
    dvd_phi_conj_alphaElt_of_sq hBa
     (dvd_trans (pow_dvd_pow (B : ℤ) (by omega : 2 ≤ 4 * m + 2 * t)) hCB_poly) hCB_congr
  have hΦ_B : (B : ℤ) ^ (4 * m) ∣ phi (conjRoot y CB) Φ := by
    have hpoly : ((B : ℤ) ^ 2) ^ (2 * m) ∣ polyA y (conjRoot y CB) := by
     rw [polyA_conjRoot, ← pow_mul]
     exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have hα : (B : ℤ) ^ (4 * m) ∣ phi (conjRoot y CB) (powElt (rOf y) (sOf y) (alphaElt y) (2 * m)) := by
     rw [show 4 * m = 2 * (2 * m) by omega, pow_mul]; exact dvd_phi_pow_of_dvd (2 * m) hpoly hB2_alpha
    have h1 : (B : ℤ) ^ (4 * m) ∣ phi (conjRoot y CB) (QuadElt.smul ((A : ℤ) ^ (4 * m)) Φ) := by
     rw [hΦ_eq]; exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly) ψ0 hα
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h1
  have hΨ_A : (A : ℤ) ^ (2 * m) ∣ phi CA Ψ := by
    have h1 : (A : ℤ) ^ (2 * m) * (A : ℤ) ^ (2 * m)
       ∣ phi CA (QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ) := by
     rw [hΨ_eq, ← pow_add, show 2 * m + 2 * m = 4 * m by omega]
     exact dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hη0_CA _
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
  have hΨ_B : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) Ψ := by
    have hpoly : ((B : ℤ) ^ 2) ^ m ∣ polyA y (conjRoot y CB) := by
     rw [polyA_conjRoot, ← pow_mul]
     exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have hα : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) (powElt (rOf y) (sOf y) (alphaElt y) m) := by
     rw [pow_mul]; exact dvd_phi_pow_of_dvd m hpoly hB2_alpha
    have h1 : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) (QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ) := by
     rw [hΨ_eq]; exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly) η0 hα
    rw [phi_smul] at h1
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h1
  -- Step 3: y^(4mℓ) divides γ * conj(Φ)^ℓ, giving η with N(η) = (y-1)*y^(2m).
  set P := QuadElt.mul (rOf y) (sOf y) γ (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) Φ) ℓ)
  have hle_4mℓ : 4 * m * ℓ ≤ 2 * t := by omega
  have hP_A : ∃ wA, P = QuadElt.smul ((A : ℤ) ^ (4 * m * ℓ)) wA := by
    have h1 : (A : ℤ) ^ (4 * m * ℓ) ∣ phi CA P :=
     dvd_trans (pow_dvd_pow (A : ℤ) hle_4mℓ)
       (dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hγ_A _)
    have hpoly_bar : ((A : ℤ) ^ (4 * m)) ^ ℓ ∣ polyA y (conjRoot y CA) := by
     rw [polyA_conjRoot, ← pow_mul]
     exact dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly
    have hΦbar : (A : ℤ) ^ (4 * m) ∣ phi (conjRoot y CA) (QuadElt.conj (rOf y) Φ) := by
     rw [phi_conj, show rOf y - conjRoot y CA = CA by dsimp [conjRoot]; ring]; exact hΦ_A
    have h2 : (A : ℤ) ^ (4 * m * ℓ) ∣ phi (conjRoot y CA) P := by
     have hpow : (A : ℤ) ^ (4 * m * ℓ)
         ∣ phi (conjRoot y CA) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) Φ) ℓ) := by
       rw [pow_mul]; exact dvd_phi_pow_of_dvd ℓ hpoly_bar hΦbar
     exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_bar) γ hpow
    exact dvd_of_phi_both h1 h2 (isCoprime_pow_polyDerivA hAa hCA_congr (4 * m * ℓ))
  have hP_B : ∃ wB, P = QuadElt.smul ((B : ℤ) ^ (4 * m * ℓ)) wB := by
    have h1 : (B : ℤ) ^ (4 * m * ℓ) ∣ phi (conjRoot y CB) P :=
     dvd_trans (pow_dvd_pow (B : ℤ) hle_4mℓ)
       (dvd_phi_mul_left (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly) hγ_B _)
    have hpoly_pos : ((B : ℤ) ^ (4 * m)) ^ ℓ ∣ polyA y CB := by
     rw [← pow_mul]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have hΦbar : (B : ℤ) ^ (4 * m) ∣ phi CB (QuadElt.conj (rOf y) Φ) := by
     rw [phi_conj]; exact hΦ_B
    have h2 : (B : ℤ) ^ (4 * m * ℓ) ∣ phi CB P := by
     have hpow : (B : ℤ) ^ (4 * m * ℓ)
         ∣ phi CB (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) Φ) ℓ) := by
       rw [pow_mul]; exact dvd_phi_pow_of_dvd ℓ hpoly_pos hΦbar
     exact dvd_phi_mul_right (by rwa [← pow_mul] at hpoly_pos) γ hpow
    exact dvd_of_phi_both h2 h1 (isCoprime_pow_polyDerivA hBa hCB_congr (4 * m * ℓ))
  obtain ⟨η, hη⟩ := smul_mul_of_isCoprime (hcopAB_Z.pow_left.pow_right) hP_A hP_B
  rw [← mul_pow, ← hyZ] at hη
  have hη_norm : QuadElt.norm (rOf y) (sOf y) η = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * m) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hη
    dsimp only [P] at h1
    rw [QuadElt.norm_mul, hN, norm_powElt, QuadElt.norm_conj, hΦ_norm, QuadElt.norm_smul] at h1
    have hp : (y : ℤ) ^ (2 * t) * ((y : ℤ) ^ (4 * m)) ^ ℓ
       = ((y : ℤ) ^ (4 * m * ℓ)) ^ 2 * (y : ℤ) ^ (2 * m) := by
     rw [← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; omega
    have h2 : ((y : ℤ) ^ (4 * m * ℓ)) ^ 2 * QuadElt.norm (rOf y) (sOf y) η
       = ((y : ℤ) ^ (4 * m * ℓ)) ^ 2 * (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) := by
     linear_combination -h1 + ((y : ℤ) - 1) * hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hy0)) h2
  have hη_A : (A : ℤ) ^ (2 * m) ∣ phi CA η := by
    have h1 : (A : ℤ) ^ (2 * t) ∣ phi CA P :=
     dvd_phi_mul_left (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly) hγ_A _
    rw [hη, hyZ, mul_pow, ← ht_split, pow_add, ← smul_mul_smul] at h1
    have h2 := dvd_phi_cancel_smul (pow_ne_zero _ hA0) h1
    rw [phi_smul] at h2
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.pow_left.pow_right) h2
  have hη_B : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) η := by
    have h1 : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) P :=
     dvd_phi_mul_left (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly) hγ_B _
    rw [hη, hyZ, mul_pow, mul_comm ((A : ℤ) ^ (4 * m * ℓ)), ← ht_split, pow_add, ← smul_mul_smul] at h1
    have h2 := dvd_phi_cancel_smul (pow_ne_zero _ hB0) h1
    rw [phi_smul] at h2
    exact dvd_of_isCoprime_mul_left (hcopAB_Z.symm.pow_left.pow_right) h2
  -- Step 4: (y - 1) * y^(2m) divides η * conj(Ψ), yielding unit ζ and γ = ζ·Ψ·Φ^ℓ.
  set Q := QuadElt.mul (rOf y) (sOf y) η (QuadElt.conj (rOf y) Ψ)
  have hQ_A : ∃ w1, Q = QuadElt.smul ((A : ℤ) ^ (2 * m)) w1 := by
    have hpoly : (A : ℤ) ^ (2 * m) ∣ polyA y CA :=
     dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hCA_poly
    have h1 : (A : ℤ) ^ (2 * m) ∣ phi CA Q := dvd_phi_mul_left hpoly hη_A _
    have h2 : (A : ℤ) ^ (2 * m) ∣ phi (conjRoot y CA) Q := by
     have hΨbar : (A : ℤ) ^ (2 * m) ∣ phi (conjRoot y CA) (QuadElt.conj (rOf y) Ψ) := by
       rw [phi_conj, show rOf y - conjRoot y CA = CA by dsimp [conjRoot]; ring]; exact hΨ_A
     exact dvd_phi_mul_right (by rwa [polyA_conjRoot]) η hΨbar
    exact dvd_of_phi_both h1 h2 (isCoprime_pow_polyDerivA hAa hCA_congr (2 * m))
  have hQ_B : ∃ w2, Q = QuadElt.smul ((B : ℤ) ^ (2 * m)) w2 := by
    have hpoly : (B : ℤ) ^ (2 * m) ∣ polyA y CB :=
     dvd_trans (pow_dvd_pow (B : ℤ) (by omega)) hCB_poly
    have h1 : (B : ℤ) ^ (2 * m) ∣ phi (conjRoot y CB) Q :=
     dvd_phi_mul_left (by rwa [polyA_conjRoot]) hη_B _
    have h2 : (B : ℤ) ^ (2 * m) ∣ phi CB Q := by
     have hΨbar : (B : ℤ) ^ (2 * m) ∣ phi CB (QuadElt.conj (rOf y) Ψ) := by
       rw [phi_conj]; exact hΨ_B
     exact dvd_phi_mul_right hpoly η hΨbar
    exact dvd_of_phi_both h2 h1 (isCoprime_pow_polyDerivA hBa hCB_congr (2 * m))
  have hQ_y2m : ∃ w3, Q = QuadElt.smul ((y : ℤ) ^ (2 * m)) w3 := by
    obtain ⟨w, hw⟩ := smul_mul_of_isCoprime (hcopAB_Z.pow_left.pow_right) hQ_A hQ_B
    rw [← mul_pow, ← hyZ] at hw
    exact ⟨w, hw⟩
  -- For (y - 1) ∣ Q: both η and conj(Ψ) lie in R_{y-1} (ramified), so their product is divisible by y - 1.
  have hQ_y1 : ∃ w4, Q = QuadElt.smul ((y : ℤ) - 1) w4 := by
    obtain ⟨m', hm'⟩ := he
    have he' : Even (m' + m') := ⟨m', rfl⟩
    have hr : rOf y = 1 := by rw [hm']; simp [rOf, he']
    have hs : sOf y = (m' : ℤ) * (3 * (m' : ℤ) - 1) := by
     rw [hm']; simp only [sOf, if_pos he']
     have hdiv : (m' + m') * (3 * (m' + m') - 2) / 4 = m' * (3 * m' - 1) := by
       rcases m' with _ | m''
       · norm_num
       · omega
     rw [hdiv]
     rcases m' with _ | m''
     · norm_num
     · push_cast [Nat.cast_sub (by omega : 1 ≤ 3 * (m'' + 1))]; ring
    have hhalf : y / 2 = m' := by omega
    have hpolyR : ((y : ℤ) - 1) ∣ polyA y ((y / 2 : ℕ) : ℤ) := by
     rw [polyA, hhalf, hr, hs]
     refine ⟨2 * (m' : ℤ), ?_⟩
     have hy_m : (y : ℤ) = 2 * (m' : ℤ) := by exact_mod_cast (by omega : y = 2 * m')
     rw [hy_m]; ring
    have hη_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) η := by
     have h1 : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) P := dvd_phi_mul_left hpolyR hR _
     rw [hη, phi_smul] at h1
     exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd (dvd_refl y)).pow_right h1
    have hΨ_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) Ψ := by
     have h1 : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (QuadElt.smul ((A : ℤ) ^ (2 * m)) Ψ) := by
       rw [hΨ_eq]; exact dvd_phi_mul_left hpolyR hη0_R _
     rw [phi_smul] at h1
     exact dvd_of_isCoprime_mul_left (isCoprime_sub_one_of_dvd hAa).pow_right h1
    have hΨbar_R : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) (QuadElt.conj (rOf y) Ψ) := by
     rw [phi_conj, hr, hhalf]
     have hcongr : ((y : ℤ) - 1) ∣ (1 - (m' : ℤ)) - (m' : ℤ) := by
       refine ⟨-1, ?_⟩
       have hy_m : (y : ℤ) = 2 * (m' : ℤ) := by exact_mod_cast (by omega : y = 2 * m')
       linarith
     exact (dvd_phi_iff_of_congr hcongr Ψ).mpr (by rwa [hhalf] at hΨ_R)
    rw [hhalf] at hη_R hΨbar_R
    obtain ⟨q1, hq1⟩ := hη_R
    obtain ⟨q2, hq2⟩ := hΨbar_R
    dsimp [phi] at hq1 hq2
    have hy_m : (y : ℤ) = 2 * (m' : ℤ) := by exact_mod_cast (by omega : y = 2 * m')
    set Ψc := QuadElt.conj (rOf y) Ψ
    have hx1 : η.x = (2 * (m' : ℤ) - 1) * q1 - (m' : ℤ) * η.y := by linear_combination hq1 + q1 * hy_m
    have hx2 : Ψc.x = (2 * (m' : ℤ) - 1) * q2 - (m' : ℤ) * Ψc.y := by linear_combination hq2 + q2 * hy_m
    refine ⟨⟨(2 * (m' : ℤ) - 1) * q1 * q2 - (m' : ℤ) * (q1 * Ψc.y + q2 * η.y) - (m' : ℤ) * η.y * Ψc.y,
            q1 * Ψc.y + q2 * η.y - η.y * Ψc.y⟩, ?_⟩
    dsimp only [Q]
    rw [hr, hs]
    apply QuadElt.ext
    · dsimp [QuadElt.mul, QuadElt.smul]; rw [hy_m, hx1, hx2]; ring
    · dsimp [QuadElt.mul, QuadElt.smul]; rw [hy_m, hx1, hx2]; ring
  obtain ⟨ζ, hζ⟩ := smul_mul_of_isCoprime
    (isCoprime_sub_one_of_dvd (dvd_refl y)).pow_right hQ_y1 hQ_y2m
  have hprod0 : ((y : ℤ) - 1) * (y : ℤ) ^ (2 * m) ≠ 0 := mul_ne_zero hy10 (pow_ne_zero _ hy0)
  have hζ_norm : QuadElt.norm (rOf y) (sOf y) ζ = 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hζ
    dsimp only [Q] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj, hΨ_norm, QuadElt.norm_smul] at h1
    have h2 : (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ζ
       = (((y : ℤ) - 1) * (y : ℤ) ^ (2 * m)) ^ 2 * 1 := by linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 hprod0) h2
  have hη_eq : η = QuadElt.mul (rOf y) (sOf y) ζ Ψ := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf y) (sOf y) x Ψ) hζ
    dsimp only [Q] at h1
    rw [QuadElt.mul_assoc, mul_comm_qe (rOf y) (sOf y) (QuadElt.conj (rOf y) Ψ) Ψ,
       QuadElt.mul_conj, hΨ_norm,
       mul_comm_qe (rOf y) (sOf y) η ⟨((y : ℤ) - 1) * (y : ℤ) ^ (2 * m), 0⟩,
       ← smul_eq_mul, mul_smul_left] at h1
    exact smul_cancel hprod0 h1
  have hγ_eq : γ = QuadElt.mul (rOf y) (sOf y) ζ
     (QuadElt.mul (rOf y) (sOf y) Ψ (powElt (rOf y) (sOf y) Φ ℓ)) := by
    have h1 := congrArg (fun x => QuadElt.mul (rOf y) (sOf y) x
     (powElt (rOf y) (sOf y) Φ ℓ)) hη
    dsimp only [P] at h1
    rw [QuadElt.mul_assoc, powElt_conj_mul_self, hΦ_norm, ← pow_mul,
       mul_comm_qe (rOf y) (sOf y) γ ⟨(y : ℤ) ^ (4 * m * ℓ), 0⟩,
       ← smul_eq_mul, mul_smul_left, hη_eq, QuadElt.mul_assoc] at h1
    exact smul_cancel (pow_ne_zero _ hy0) h1
  exact ⟨ζ, hζ_norm, hγ_eq⟩


end GoormaghtighH2RuleB

#print axioms GoormaghtighH2RuleB.h2_pronic_y_ne_pm_one
#print axioms GoormaghtighH2RuleB.h2_ruleB_collapse_core


/-!
# Goormaghtigh H2 — Track B Glue Helpers (`2 ≤ y ≤ 60`)

Zero `sorry`, zero `nlinarith`, standard axioms only. Provides:
  1. `h2_bad_prime_dvd_succ`: kills `y ≡ 2 (mod 3)` when a prime `p ≡ 2 (mod 3)` divides `y + 1`.
  2. `h2_bezout_kill_core`: kills any split whenever `Nat.gcd (8 * t) d ∣ 4 * t`.
  3. `h2_gcd_nonprincipal_kill_core`: kills strict-divisor `g = Nat.gcd (8 * t) d` via `nonprincipal_of_cert`.
  4. `h2_ruleB_gcd_kill_pos` / `neg` and `h2_ruleB_pronic_kill_pos` / `neg`.
  5. `h2_split_two_primes` and `h2_split_three_primes`: dispatches prime-power signs to aligned or split callbacks. -/

namespace GoormaghtighH2Helpers

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB

/-! ## 1. Bad prime `p ≡ 2 (mod 3)` dividing `y + 1` (for `y ≡ 2 (mod
3)`) -/

private theorem succ_dvd_pow_add_one_of_odd {y t : ℕ} (ht : Odd t) : y + 1 ∣ y ^ t + 1 := by
  obtain ⟨k, rfl⟩ := ht
  induction k with
  | zero => simp
  | succ k ih =>
    have hstep : y ^ (2 * (k + 1) + 1) + 1 = y ^ 2 * (y ^ (2 * k + 1) + 1) - (y ^ 2 - 1) := by
       have : y ^ (2 * (k + 1) + 1) = y ^ 2 * y ^ (2 * k + 1) := by
         rw [← pow_add]; congr 1; omega
       have hy1 : 1 ≤ y ^ 2 := by
         rcases Nat.eq_zero_or_pos y with rfl | hp
         · simp at this ⊢; omega
         · exact Nat.one_le_pow 2 y hp
       zify [hy1]
       rw [this]; push_cast; ring
    have h2 : y + 1 ∣ y ^ 2 - 1 := by
       refine ⟨y - 1, ?_⟩
       rcases Nat.eq_zero_or_pos y with rfl | hp
       · simp
       · zify [hp, show 1 ≤ y ^ 2 from Nat.one_le_pow 2 y hp]; ring
    -- Avoid Nat subtraction by rewriting directly:
    have hadd : y ^ (2 * (k + 1) + 1) + 1 + (y ^ 2 - 1) = y ^ 2 * (y ^ (2 * k + 1) + 1) := by
       rcases Nat.eq_zero_or_pos y with rfl | hp
       · simp
       · have hy1 : 1 ≤ y ^ 2 := Nat.one_le_pow 2 y hp
         zify [hy1]
         have : (y : ℤ) ^ (2 * (k + 1) + 1) = (y : ℤ) ^ 2 * (y : ℤ) ^ (2 * k + 1) := by
           rw [← pow_add]; congr 1; omega
         linear_combination this
    exact (Nat.dvd_add_left h2).mp (hadd ▸ dvd_mul_of_dvd_right ih (y ^ 2))

/-- Kills any H2 base `y ≡ 2 (mod 3)` when a prime `p ≡ 2 (mod 3)`
divides `y + 1` (e.g. `14, 44, 50`). -/
theorem h2_bad_prime_dvd_succ {x y t p : ℕ} (hy : 2 ≤ y) (hy2 : y % 3 = 2)
    (hp : Nat.Prime p) (hp2 : p % 3 = 2) (hpdvd : p ∣ y + 1)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have hodd_t := h2_odd_t_of_mod_three_eq_two hy hy2 hsol
  have hfac : y + 1 ∣ y ^ t + 1 := succ_dvd_pow_add_one_of_odd hodd_t
  rw [repunit_even_factor hy t] at hsol
  have hp_dvd_x : p ∣ x ^ 2 + x + 1 :=
    dvd_trans hpdvd (dvd_trans hfac ⟨repunit y t, hsol⟩)
  haveI : Fact (Nat.Prime p) := ⟨hp⟩
  have hodd_p : p ≠ 2 := by
    intro h2; subst h2
    have hodd : Odd (x ^ 2 + x + 1) := by
       rcases Nat.even_or_odd x with ⟨k, rfl⟩ | ⟨k, rfl⟩
       · exact ⟨2 * k ^ 2 + k, by ring⟩
       · exact ⟨2 * k ^ 2 + 3 * k + 1, by ring⟩
    exact (Nat.not_even_iff_odd.mpr hodd) (even_iff_two_dvd.mpr hp_dvd_x)
  have hsq : IsSquare (-3 : ZMod p) := by
    refine ⟨(2 * x + 1 : ZMod p), ?_⟩
    have h4 : (p : ℤ) ∣ (2 * (x : ℤ) + 1) ^ 2 + 3 := by
       obtain ⟨q, hq⟩ := hp_dvd_x
       refine ⟨4 * (q : ℤ), ?_⟩
       have hqZ : ((x ^ 2 + x + 1 : ℕ) : ℤ) = (p : ℤ) * (q : ℤ) := by exact_mod_cast hq
       push_cast at hqZ; linear_combination 4 * hqZ
    have h0 : ((2 * (x : ℤ) + 1) ^ 2 + 3 : ZMod p) = 0 :=
       (ZMod.intCast_zmod_eq_zero_iff_dvd _ p).mpr h4
    push_cast at h0; linear_combination -h0
  have hleg1 : legendreSym p (-3) = 1 :=
    (legendreSym.eq_one_iff_isSquare (p := p) (a := -3) (by
       intro h3
       have h3p : (p : ℤ) ∣ -3 := (ZMod.intCast_zmod_eq_zero_iff_dvd (-3) p).mp h3
       have h3n : p ∣ 3 := by exact_mod_cast dvd_neg.mp h3p
       have := Nat.le_of_dvd (by omega) h3n
       have := hp.two_le; omega)).mpr hsq
  have hneg3 := legendreSym.at_neg_three (p := p) hodd_p (by intro h3; subst h3; omega)
  rw [hleg1] at hneg3
  have hmod3 : (p : ZMod 3) = 2 := by rw [← Nat.mod_add_div p 3, hp2]; push_cast; ring
  rw [hmod3] at hneg3
  norm_num at hneg3

/-! ## 2. Modular `powElt` for fast pronic residue verification -/

def powEltMod (r s m : ℤ) (α : QuadElt) : ℕ → QuadElt
  | 0 => ⟨1 % m, 0⟩
  | n + 1 =>
    let p := powEltMod r s m α n
    let q := QuadElt.mul r s p α
    ⟨q.x % m, q.y % m⟩

theorem powEltMod_congr (r s m : ℤ) (α : QuadElt) :
    ∀ n : ℕ, m ∣ (powElt r s α n).x - (powEltMod r s m α n).x ∧
              m ∣ (powElt r s α n).y - (powEltMod r s m α n).y
  | 0 => by
    simp only [powElt, powEltMod, sub_self, dvd_zero, and_true]
    exact ⟨1 / m, by linarith [Int.ediv_add_emod 1 m]⟩
  | n + 1 => by
    obtain ⟨hx, hy⟩ := powEltMod_congr r s m α n
    obtain ⟨a, ha⟩ := hx
    obtain ⟨b, hb⟩ := hy
    set p := powElt r s α n
    set pm := powEltMod r s m α n
    set q := QuadElt.mul r s pm α
    have hqx : m ∣ (QuadElt.mul r s p α).x - q.x := by
       refine ⟨a * α.x - s * b * α.y, ?_⟩
       dsimp only [q, QuadElt.mul]; linear_combination α.x * ha - s * α.y * hb
    have hqy : m ∣ (QuadElt.mul r s p α).y - q.y := by
       refine ⟨a * α.y + b * α.x + r * b * α.y, ?_⟩
       dsimp only [q, QuadElt.mul]; linear_combination α.y * ha + α.x * hb + r * α.y * hb
    have hmx : m ∣ q.x - q.x % m := ⟨q.x / m, by linarith [Int.ediv_add_emod q.x m]⟩
    have hmy : m ∣ q.y - q.y % m := ⟨q.y / m, by linarith [Int.ediv_add_emod q.y m]⟩
    exact ⟨by simpa [powElt, powEltMod] using dvd_add hqx hmx,
            by simpa [powElt, powEltMod] using dvd_add hqy hmy⟩

/-- Fast decidable check for `hres` in `h2_pronic_y_ne_pm_one`: only
reduces mod `p^2`. -/
def pronicResCheck (r s p2 rad : ℕ) (Ψ Φ : QuadElt) : Bool :=
  (List.range rad).all fun j =>
    if j == 0 then true
    else
       let yv := (QuadElt.mul r s Ψ (powEltMod r s p2 Φ j)).y % (p2 : ℤ)
       (yv != 1) && (yv != ((p2 : ℤ) - 1))

theorem pronicResCheck_sound {r s : ℤ} {p rad : ℕ} (hp3 : 3 ≤ p)
    {Ψ Φ : QuadElt} (hchk : pronicResCheck r.toNat s.toNat (p ^ 2) rad Ψ Φ = true)
    (hr0 : 0 ≤ r) (hs0 : 0 ≤ s) :
    ∀ j : ℕ, 1 ≤ j → j < rad →
       ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y - 1) ∧
       ¬ ((p : ℤ) ^ 2 ∣ (QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1) := by
  intro j hj1 hjlt
  have hmem : j ∈ List.range rad := List.mem_range.mpr hjlt
  have hall := (List.all_eq_true.mp hchk) j hmem
  have hne0 : (j == 0) = false := by simp; omega
  rw [hne0] at hall; simp only [Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true, bne_iff_ne] at hall
  have hr_eq : (r.toNat : ℤ) = r := Int.toNat_of_nonneg hr0
  have hs_eq : (s.toNat : ℤ) = s := Int.toNat_of_nonneg hs0
  have hp2_pos : (0 : ℤ) < (p : ℤ) ^ 2 := by positivity
  rw [hr_eq, hs_eq] at hall
  obtain ⟨hx, hy⟩ := powEltMod_congr r s ((p : ℤ) ^ 2) Φ j
  obtain ⟨a, ha⟩ := hx; obtain ⟨b, hb⟩ := hy
  have hdiff : (p : ℤ) ^ 2 ∣
       (QuadElt.mul r s Ψ (powElt r s Φ j)).y - (QuadElt.mul r s Ψ (powEltMod r s ((p : ℤ) ^ 2) Φ j)).y := by
    refine ⟨Ψ.x * b + Ψ.y * a + r * Ψ.y * b, ?_⟩
    dsimp [QuadElt.mul]; linear_combination Ψ.x * hb + Ψ.y * ha + r * Ψ.y * hb
  set ym := (QuadElt.mul r s Ψ (powEltMod r s ((p : ℤ) ^ 2) Φ j)).y
  have hmod1 : (1 : ℤ) % (p : ℤ) ^ 2 = 1 := Int.emod_eq_of_lt (by omega) (by
    have hpZ : (3 : ℤ) ≤ p := by exact_mod_cast hp3
    have := mul_le_mul hpZ hpZ (by omega) (by omega)
    linarith [show (p : ℤ) ^ 2 = (p : ℤ) * (p : ℤ) by ring])
  have hmodm1 : (-1 : ℤ) % (p : ℤ) ^ 2 = (p : ℤ) ^ 2 - 1 := by
    have : (-1 : ℤ) = (-1) * (p : ℤ) ^ 2 + ((p : ℤ) ^ 2 - 1) := by ring
    rw [this, Int.mul_add_emod_self_right]
    exact Int.emod_eq_of_lt (by
       have hpZ : (3 : ℤ) ≤ p := by exact_mod_cast hp3
       have := mul_le_mul hpZ hpZ (by omega) (by omega)
       linarith [show (p : ℤ) ^ 2 = (p : ℤ) * (p : ℤ) by ring]) (by omega)
  constructor
  · intro hd1
    have h1 : (p : ℤ) ^ 2 ∣ ym - 1 := by
       have := dvd_sub hd1 hdiff
       simpa [sub_sub_sub_cancel_left] using this
    have heq : ym % (p : ℤ) ^ 2 = 1 := by
       have h0 := Int.emod_eq_zero_of_dvd h1
       have : ym % (p : ℤ) ^ 2 = 1 % (p : ℤ) ^ 2 := Int.emod_eq_emod_iff_emod_sub_eq_zero.mpr h0
       rwa [hmod1] at this
    exact hall.1 (by exact_mod_cast heq)
  · intro hdm1
    have h1 : (p : ℤ) ^ 2 ∣ ym - (-1) := by
       have := dvd_sub hdm1 hdiff
       have hrew : (QuadElt.mul r s Ψ (powElt r s Φ j)).y + 1
           - ((QuadElt.mul r s Ψ (powElt r s Φ j)).y - ym) = ym - (-1) := by ring
       rwa [hrew] at this
    have heq : ym % (p : ℤ) ^ 2 = (p : ℤ) ^ 2 - 1 := by
       have h0 := Int.emod_eq_zero_of_dvd h1
       have : ym % (p : ℤ) ^ 2 = (-1) % (p : ℤ) ^ 2 := Int.emod_eq_emod_iff_emod_sub_eq_zero.mpr h0
       rwa [hmodm1] at this
    exact hall.2 (by exact_mod_cast heq)

/-! ## 3. Generalized Bézout Kill (`gcd(8t, d) ∣ 4t`) & Strict-Divisor
Non-Principality Kill -/

/-- Kills any split whenever `Nat.gcd (8 * t) d ∣ 4 * t` (covers both
Rule A and Rule B even-ratio `t`). -/
theorem h2_bezout_kill_core {y x t A B d : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d)
    (hgcd_dvd : Nat.gcd (8 * t) d ∣ 4 * t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1) = 4 * (y : ℤ) ^ (2 * t))
    {γ ψ0 : QuadElt} {CA CB Cd : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ)
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0) : False := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hA0 : (A : ℤ) ≠ 0 := by omega
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (8 * t)
  have hCA'_CA : (A : ℤ) ^ (2 * t) ∣ CA' - CA :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t ≤ 8 * t)) hCA'_poly)
       hCA_poly hCA'_congr hCA_congr
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA' γ := (dvd_phi_iff_of_congr hCA'_CA γ).mpr hA_mem
  obtain ⟨η, ρ, hη_norm, hη_A, hρ_norm, hρ_A⟩ :=
    h2_exists_eta_rho_of_split hy he hAB hcopAB hN hR hCA'_poly hCA'_congr hCB_poly hCB_congr hA' hB_mem
  obtain ⟨xb, yb, hxb1, hbez⟩ := exists_nat_bezout (by omega : 0 < 8 * t) (by omega : 0 < d)
    (by omega : 1 ≤ 4 * t) hgcd_dvd
  obtain ⟨C, hC_poly, hC_congr⟩ := hensel_lift hAa (xb * (8 * t))
  have hle_8t : 8 * t ≤ xb * (8 * t) := Nat.le_mul_of_pos_left (8 * t) (by omega)
  have hle_ybd : yb * d ≤ xb * (8 * t) := by omega
  have hC_CA' : (A : ℤ) ^ (8 * t) ∣ C - CA' :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_8t) hC_poly) hCA'_poly hC_congr hCA'_congr
  have hρ_C : (A : ℤ) ^ (8 * t) ∣ phi C ρ := (dvd_phi_iff_of_congr hC_CA' ρ).mpr hρ_A
  have hρx : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C (powElt (rOf y) (sOf y) ρ xb) := by
    have hpoly_x : ((A : ℤ) ^ (8 * t)) ^ xb ∣ polyA y C := by rw [← pow_mul, mul_comm]; exact hC_poly
    rw [mul_comm xb (8 * t), pow_mul]; exact dvd_phi_pow_of_dvd xb hpoly_x hρ_C
  have hψy : (A : ℤ) ^ (yb * d)
       ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb) := by
    cases yb with
    | zero => rw [Nat.zero_mul, pow_zero]; exact one_dvd _
    | succ yb' =>
       have hle_d : d ≤ xb * (8 * t) := by
         have : d ≤ (yb' + 1) * d := Nat.le_mul_of_pos_left d (by omega); omega
       have hC_Cd : (A : ℤ) ^ d ∣ C - Cd :=
         hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_d) hC_poly) hCd_poly hC_congr hCd_congr
       have hψ0_C : (A : ℤ) ^ d ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ψ0) := by
         rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]
         exact (dvd_phi_iff_of_congr hC_Cd ψ0).mpr hψ0_mem
       have hpoly_y : ((A : ℤ) ^ d) ^ (yb' + 1) ∣ polyA y (conjRoot y C) := by
         rw [polyA_conjRoot, ← pow_mul, mul_comm]
         exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly
       rw [mul_comm (yb' + 1) d, pow_mul]; exact dvd_phi_pow_of_dvd (yb' + 1) hpoly_y hψ0_C
  set W := QuadElt.mul (rOf y) (sOf y)
    (powElt (rOf y) (sOf y) ρ xb) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb)
  have hW_pos : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C W := dvd_phi_mul_left hC_poly hρx _
  have hW_pos_yb : (A : ℤ) ^ (yb * d) ∣ phi C W := dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hW_pos
  have hW_neg_yb : (A : ℤ) ^ (yb * d) ∣ phi (conjRoot y C) W :=
    dvd_phi_mul_right (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly) _ hψy
  obtain ⟨ξ, hξ⟩ := dvd_of_phi_both hW_pos_yb hW_neg_yb (isCoprime_pow_polyDerivA hAa hC_congr (yb * d))
  have hξ_norm : QuadElt.norm (rOf y) (sOf y) ξ = (A : ℤ) ^ (4 * t) := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hξ
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, norm_powElt, QuadElt.norm_conj,
         hρ_norm, hψ0_norm, QuadElt.norm_smul] at h1
    have hp : ((A : ℤ) ^ (8 * t)) ^ xb * ((A : ℤ) ^ d) ^ yb
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by
       rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; linear_combination hbez
    have h2 : ((A : ℤ) ^ (yb * d)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ξ
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ (4 * t) := by linear_combination -h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hξ_A : (A : ℤ) ^ (4 * t) ∣ phi C ξ := by
    have hexp : (A : ℤ) ^ (xb * (8 * t)) = (A : ℤ) ^ (yb * d) * (A : ℤ) ^ (4 * t) := by
       rw [← pow_add]; congr 1; omega
    rw [hξ, hexp] at hW_pos
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) hW_pos
  have hη_C : (A : ℤ) ^ (4 * t) ∣ phi C η :=
    (dvd_phi_iff_of_congr (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ 8 * t)) hC_CA') η).mpr hη_A
  set Z := QuadElt.mul (rOf y) (sOf y) η (QuadElt.conj (rOf y) ξ)
  have hpoly4t : (A : ℤ) ^ (4 * t) ∣ polyA y C :=
    dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 4 * t ≤ xb * (8 * t))) hC_poly
  have hZ_pos : (A : ℤ) ^ (4 * t) ∣ phi C Z := dvd_phi_mul_left hpoly4t hη_C _
  have hZ_neg : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) Z := by
    have hξbar : (A : ℤ) ^ (4 * t) ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ξ) := by
       rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]; exact hξ_A
    exact dvd_phi_mul_right (by rwa [polyA_conjRoot]) η hξbar
  obtain ⟨ζ, hζ⟩ := dvd_of_phi_both hZ_pos hZ_neg (isCoprime_pow_polyDerivA hAa hC_congr (4 * t))
  have hζ_norm : QuadElt.norm (rOf y) (sOf y) ζ = (y : ℤ) - 1 := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hζ
    dsimp only [Z] at h1
    rw [QuadElt.norm_mul, hη_norm, QuadElt.norm_conj, hξ_norm, QuadElt.norm_smul] at h1
    have h2 : ((A : ℤ) ^ (4 * t)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ζ
         = ((A : ℤ) ^ (4 * t)) ^ 2 * ((y : ℤ) - 1) := by linear_combination -h1
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  exact h2_no_elem_norm_sub_one hy ht hsol hζ_norm

/-- Kills a strict divisor `g = Nat.gcd (8 * t) d` using a Gauss
non-principality proof for `A^g`. -/
theorem h2_gcd_nonprincipal_kill_core {y t A B d g : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) (he : Even y)
    (hAB : y = A * B) (hcopAB : Nat.Coprime A B) (hA : 1 ≤ A) (hd : 1 ≤ d)
    (hg : Nat.gcd (8 * t) d = g)
    {γ ψ0 : QuadElt} {CA CB Cd Cg : ℤ}
    (hN : QuadElt.norm (rOf y) (sOf y) γ = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t))
    (hR : ((y : ℤ) - 1) ∣ phi ((y / 2 : ℕ) : ℤ) γ)
    (hCA_poly : (A : ℤ) ^ (2 * t) ∣ polyA y CA) (hCA_congr : (A : ℤ) ∣ CA - root0 y)
    (hCB_poly : (B : ℤ) ^ (2 * t) ∣ polyA y CB) (hCB_congr : (B : ℤ) ∣ CB - root0 y)
    (hA_mem : (A : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB_mem : (B : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) γ)
    (hCd_poly : (A : ℤ) ^ d ∣ polyA y Cd) (hCd_congr : (A : ℤ) ∣ Cd - root0 y)
    (hψ0_norm : QuadElt.norm (rOf y) (sOf y) ψ0 = (A : ℤ) ^ d)
    (hψ0_mem : (A : ℤ) ^ d ∣ phi Cd ψ0)
    (hCg_poly : (A : ℤ) ^ g ∣ polyA y Cg) (hCg_congr : (A : ℤ) ∣ Cg - root0 y)
    (hnp : ¬ IsPrincipal y (modIdeal y (A ^ g) Cg) (A ^ g)) : False := by
  have hAa : A ∣ y := ⟨B, hAB⟩
  have hA0 : (A : ℤ) ≠ 0 := by omega
  have hg_pos : 1 ≤ g := by rw [← hg]; exact Nat.gcd_pos_of_pos_right _ (by omega)
  obtain ⟨CA', hCA'_poly, hCA'_congr⟩ := hensel_lift hAa (8 * t)
  have hCA'_CA : (A : ℤ) ^ (2 * t) ∣ CA' - CA :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega : 2 * t ≤ 8 * t)) hCA'_poly)
       hCA_poly hCA'_congr hCA_congr
  have hA' : (A : ℤ) ^ (2 * t) ∣ phi CA' γ := (dvd_phi_iff_of_congr hCA'_CA γ).mpr hA_mem
  obtain ⟨_, ρ, _, _, hρ_norm, hρ_A⟩ :=
    h2_exists_eta_rho_of_split hy he hAB hcopAB hN hR hCA'_poly hCA'_congr hCB_poly hCB_congr hA' hB_mem
  obtain ⟨xb, yb, hxb1, hbez⟩ := exists_nat_bezout (by omega : 0 < 8 * t) (by omega : 0 < d)
    hg_pos (hg ▸ dvd_refl g)
  obtain ⟨C, hC_poly, hC_congr⟩ := hensel_lift hAa (xb * (8 * t))
  have hle_8t : 8 * t ≤ xb * (8 * t) := Nat.le_mul_of_pos_left (8 * t) (by omega)
  have hle_ybd : yb * d ≤ xb * (8 * t) := by omega
  have hC_CA' : (A : ℤ) ^ (8 * t) ∣ C - CA' :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_8t) hC_poly) hCA'_poly hC_congr hCA'_congr
  have hρ_C : (A : ℤ) ^ (8 * t) ∣ phi C ρ := (dvd_phi_iff_of_congr hC_CA' ρ).mpr hρ_A
  have hρx : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C (powElt (rOf y) (sOf y) ρ xb) := by
    have hpoly_x : ((A : ℤ) ^ (8 * t)) ^ xb ∣ polyA y C := by rw [← pow_mul, mul_comm]; exact hC_poly
    rw [mul_comm xb (8 * t), pow_mul]; exact dvd_phi_pow_of_dvd xb hpoly_x hρ_C
  have hψy : (A : ℤ) ^ (yb * d)
       ∣ phi (conjRoot y C) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb) := by
    cases yb with
    | zero => rw [Nat.zero_mul, pow_zero]; exact one_dvd _
    | succ yb' =>
       have hle_d : d ≤ xb * (8 * t) := by
         have : d ≤ (yb' + 1) * d := Nat.le_mul_of_pos_left d (by omega); omega
       have hC_Cd : (A : ℤ) ^ d ∣ C - Cd :=
         hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) hle_d) hC_poly) hCd_poly hC_congr hCd_congr
       have hψ0_C : (A : ℤ) ^ d ∣ phi (conjRoot y C) (QuadElt.conj (rOf y) ψ0) := by
         rw [phi_conj, show rOf y - conjRoot y C = C by dsimp [conjRoot]; ring]
         exact (dvd_phi_iff_of_congr hC_Cd ψ0).mpr hψ0_mem
       have hpoly_y : ((A : ℤ) ^ d) ^ (yb' + 1) ∣ polyA y (conjRoot y C) := by
         rw [polyA_conjRoot, ← pow_mul, mul_comm]
         exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly
       rw [mul_comm (yb' + 1) d, pow_mul]; exact dvd_phi_pow_of_dvd (yb' + 1) hpoly_y hψ0_C
  set W := QuadElt.mul (rOf y) (sOf y)
    (powElt (rOf y) (sOf y) ρ xb) (powElt (rOf y) (sOf y) (QuadElt.conj (rOf y) ψ0) yb)
  have hW_pos : (A : ℤ) ^ (xb * (8 * t)) ∣ phi C W := dvd_phi_mul_left hC_poly hρx _
  have hW_pos_yb : (A : ℤ) ^ (yb * d) ∣ phi C W := dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hW_pos
  have hW_neg_yb : (A : ℤ) ^ (yb * d) ∣ phi (conjRoot y C) W :=
    dvd_phi_mul_right (by rw [polyA_conjRoot]; exact dvd_trans (pow_dvd_pow (A : ℤ) hle_ybd) hC_poly) _ hψy
  obtain ⟨ξ, hξ⟩ := dvd_of_phi_both hW_pos_yb hW_neg_yb (isCoprime_pow_polyDerivA hAa hC_congr (yb * d))
  have hξ_norm : QuadElt.norm (rOf y) (sOf y) ξ = (A : ℤ) ^ g := by
    have h1 := congrArg (QuadElt.norm (rOf y) (sOf y)) hξ
    dsimp only [W] at h1
    rw [QuadElt.norm_mul, norm_powElt, norm_powElt, QuadElt.norm_conj,
         hρ_norm, hψ0_norm, QuadElt.norm_smul] at h1
    have hp : ((A : ℤ) ^ (8 * t)) ^ xb * ((A : ℤ) ^ d) ^ yb
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ g := by
       rw [← pow_mul, ← pow_mul, ← pow_mul, ← pow_add, ← pow_add]; congr 1; linear_combination hbez
    have h2 : ((A : ℤ) ^ (yb * d)) ^ 2 * QuadElt.norm (rOf y) (sOf y) ξ
         = ((A : ℤ) ^ (yb * d)) ^ 2 * (A : ℤ) ^ g := by linear_combination -h1 + hp
    exact mul_left_cancel₀ (pow_ne_zero 2 (pow_ne_zero _ hA0)) h2
  have hξ_C : (A : ℤ) ^ g ∣ phi C ξ := by
    have hexp : (A : ℤ) ^ (xb * (8 * t)) = (A : ℤ) ^ (yb * d) * (A : ℤ) ^ g := by
       rw [← pow_add]; congr 1; omega
    rw [hξ, hexp] at hW_pos
    exact dvd_phi_cancel_smul (pow_ne_zero _ hA0) hW_pos
  have hC_Cg : (A : ℤ) ^ g ∣ C - Cg :=
    hensel_unique hAa (dvd_trans (pow_dvd_pow (A : ℤ) (by omega)) hC_poly) hCg_poly hC_congr hCg_congr
  have hξ_Cg : (A : ℤ) ^ g ∣ phi Cg ξ := (dvd_phi_iff_of_congr hC_Cg ξ).mp hξ_C
  exact hnp (isPrincipal_of_mem_and_norm (pow_pos (by omega : 0 < A) g)
    (by exact_mod_cast hCg_poly) (by exact_mod_cast hξ_Cg) (by exact_mod_cast hξ_norm))

/-! ## 4. Two-Prime and Three-Prime Split Dispatchers for H2 -/

private theorem crt_combine_two_h2 {y M1 M2 : ℕ} (hM1 : M1 ∣ y) (hM2 : M2 ∣ y)
    (hcop : Nat.Coprime M1 M2) (e : ℕ) (he : 1 ≤ e) {γ : QuadElt} {C1 C2 : ℤ}
    (hC1_poly : (M1 : ℤ) ^ e ∣ polyA y C1) (hC1_congr : (M1 : ℤ) ∣ C1 - root0 y)
    (hC2_poly : (M2 : ℤ) ^ e ∣ polyA y C2) (hC2_congr : (M2 : ℤ) ∣ C2 - root0 y)
    (h1 : (M1 : ℤ) ^ e ∣ phi C1 γ) (h2 : (M2 : ℤ) ^ e ∣ phi C2 γ) :
    ∃ C : ℤ, ((M1 * M2 : ℕ) : ℤ) ^ e ∣ polyA y C ∧ ((M1 * M2 : ℕ) : ℤ) ∣ C - root0 y ∧
       ((M1 * M2 : ℕ) : ℤ) ^ e ∣ phi C γ := by
  have hcop_pow : IsCoprime ((M1 : ℤ) ^ e) ((M2 : ℤ) ^ e) := hcop.isCoprime.pow_left.pow_right
  obtain ⟨C, hC1, hC2⟩ := crt_lift hcop_pow C1 C2
  have hpoly1 : (M1 : ℤ) ^ e ∣ polyA y C := (dvd_polyA_iff_of_congr y hC1).mpr hC1_poly
  have hpoly2 : (M2 : ℤ) ^ e ∣ polyA y C := (dvd_polyA_iff_of_congr y hC2).mpr hC2_poly
  have hpoly : ((M1 * M2 : ℕ) : ℤ) ^ e ∣ polyA y C := by
    rw [Nat.cast_mul, mul_pow]; exact hcop_pow.mul_dvd hpoly1 hpoly2
  have hcongr1 : (M1 : ℤ) ∣ C - root0 y := by
    have h1' : (M1 : ℤ) ∣ C - C1 := dvd_trans (dvd_pow_self (M1 : ℤ) (by omega)) hC1
    have hsum := dvd_add h1' hC1_congr
    rwa [show (C - C1) + (C1 - root0 y) = C - root0 y by ring] at hsum
  have hcongr2 : (M2 : ℤ) ∣ C - root0 y := by
    have h2' : (M2 : ℤ) ∣ C - C2 := dvd_trans (dvd_pow_self (M2 : ℤ) (by omega)) hC2
    have hsum := dvd_add h2' hC2_congr
    rwa [show (C - C2) + (C2 - root0 y) = C - root0 y by ring] at hsum
  have hcongr : ((M1 * M2 : ℕ) : ℤ) ∣ C - root0 y := by
    rw [Nat.cast_mul]; exact hcop.isCoprime.mul_dvd hcongr1 hcongr2
  have hphi : ((M1 * M2 : ℕ) : ℤ) ^ e ∣ phi C γ := by
    rw [Nat.cast_mul, mul_pow]
    exact hcop_pow.mul_dvd ((dvd_phi_iff_of_congr hC1 γ).mpr h1) ((dvd_phi_iff_of_congr hC2 γ).mpr h2)
  exact ⟨C, hpoly, hcongr, hphi⟩

theorem h2_split_two_primes {y x t p1 e1 p2 e2 : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hp1 : Nat.Prime p1) (hp2 : Nat.Prime p2) (he1 : 1 ≤ e1) (he2 : 1 ≤ e2)
    (hcop : Nat.Coprime (p1 ^ e1) (p2 ^ e2)) (hy_eq : y = p1 ^ e1 * p2 ^ e2)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1) = 4 * (y : ℤ) ^ (2 * t))
    (hkill_pos : ∀ (CA CB : ℤ),
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hkill_neg : ∀ (CA CB : ℤ),
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False) : False := by
  have h1y : p1 ^ e1 ∣ y := ⟨p2 ^ e2, hy_eq⟩
  have h2y : p2 ^ e2 ∣ y := ⟨p1 ^ e1, by rw [hy_eq, Nat.mul_comm]⟩
  obtain ⟨C1, hC1_poly, hC1_congr⟩ := hensel_lift h1y (2 * t)
  obtain ⟨C2, hC2_poly, hC2_congr⟩ := hensel_lift h2y (2 * t)
  have hs1 := h2_gamma_split_at_prime hp1 he1 h1y hsol
    (by push_cast at hC1_poly; rwa [← pow_mul] at hC1_poly)
    (dvd_trans (by exact_mod_cast dvd_pow_self p1 (by omega)) hC1_congr)
  have hs2 := h2_gamma_split_at_prime hp2 he2 h2y hsol
    (by push_cast at hC2_poly; rwa [← pow_mul] at hC2_poly)
    (dvd_trans (by exact_mod_cast dvd_pow_self p2 (by omega)) hC2_congr)
  have hs1' : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi C1 (gammaElt y x) ∨
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C1) (gammaElt y x) := by
    push_cast; rwa [← pow_mul]
  have hs2' : ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi C2 (gammaElt y x) ∨
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C2) (gammaElt y x) := by
    push_cast; rwa [← pow_mul]
  rcases hs1' with h1p | h1n <;> rcases hs2' with h2p | h2n
  · obtain ⟨C, hCp, hCc, hCphi⟩ := crt_combine_two_h2 h1y h2y hcop (2 * t) (by omega)
       hC1_poly hC1_congr hC2_poly hC2_congr h1p h2p
    rw [← hy_eq] at hCp hCc hCphi
    exact h2_aligned_impossible_core hy ht hsol (norm_gammaElt_h2 hsol) hCp hCc hCphi
  · exact hkill_pos C1 C2 hC1_poly hC1_congr hC2_poly hC2_congr h1p h2n
  · exact hkill_neg C1 C2 hC1_poly hC1_congr hC2_poly hC2_congr h1n h2p
  · have h1c : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi C1 (QuadElt.conj (rOf y) (gammaElt y x)) := by
       rw [phi_conj]; exact h1n
    have h2c : ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi C2 (QuadElt.conj (rOf y) (gammaElt y x)) := by
       rw [phi_conj]; exact h2n
    obtain ⟨C, hCp, hCc, hCphi⟩ := crt_combine_two_h2 h1y h2y hcop (2 * t) (by omega)
       hC1_poly hC1_congr hC2_poly hC2_congr h1c h2c
    rw [← hy_eq] at hCp hCc hCphi
    have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
         = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
       rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
    exact h2_aligned_impossible_core hy ht hsol hNc hCp hCc hCphi

theorem h2_split_three_primes {y x t p1 e1 p2 e2 p3 e3 : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hp1 : Nat.Prime p1) (hp2 : Nat.Prime p2) (hp3 : Nat.Prime p3)
    (he1 : 1 ≤ e1) (he2 : 1 ≤ e2) (he3 : 1 ≤ e3)
    (hc12 : Nat.Coprime (p1 ^ e1) (p2 ^ e2)) (hc13 : Nat.Coprime (p1 ^ e1) (p3 ^ e3))
    (hc23 : Nat.Coprime (p2 ^ e2) (p3 ^ e3))
    (hy_eq : y = p1 ^ e1 * p2 ^ e2 * p3 ^ e3)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1) = 4 * (y : ℤ) ^ (2 * t))
    (hk1p : ∀ (CA CB : ℤ), ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hk1n : ∀ (CA CB : ℤ), ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p1 ^ e1 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p2 ^ e2 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False)
    (hk2p : ∀ (CA CB : ℤ), ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p2 ^ e2 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hk2n : ∀ (CA CB : ℤ), ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p2 ^ e2 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p1 ^ e1 * p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False)
    (hk3p : ∀ (CA CB : ℤ), ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p3 ^ e3 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi CA (gammaElt y x) →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CB) (gammaElt y x) → False)
    (hk3n : ∀ (CA CB : ℤ), ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CA → ((p3 ^ e3 : ℕ) : ℤ) ∣ CA - root0 y →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ polyA y CB → ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ∣ CB - root0 y →
       ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y CA) (gammaElt y x) →
       ((p1 ^ e1 * p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi CB (gammaElt y x) → False) : False := by
  have h1y : p1 ^ e1 ∣ y := ⟨p2 ^ e2 * p3 ^ e3, by rw [hy_eq]; ring⟩
  have h2y : p2 ^ e2 ∣ y := ⟨p1 ^ e1 * p3 ^ e3, by rw [hy_eq]; ring⟩
  have h3y : p3 ^ e3 ∣ y := ⟨p1 ^ e1 * p2 ^ e2, by rw [hy_eq]; ring⟩
  obtain ⟨C1, hC1p, hC1c⟩ := hensel_lift h1y (2 * t)
  obtain ⟨C2, hC2p, hC2c⟩ := hensel_lift h2y (2 * t)
  obtain ⟨C3, hC3p, hC3c⟩ := hensel_lift h3y (2 * t)
  have hs1 : ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi C1 (gammaElt y x) ∨
       ((p1 ^ e1 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C1) (gammaElt y x) := by
    push_cast; rw [← pow_mul]
    exact h2_gamma_split_at_prime hp1 he1 h1y hsol (by push_cast at hC1p; rwa [← pow_mul] at hC1p)
       (dvd_trans (by exact_mod_cast dvd_pow_self p1 (by omega)) hC1c)
  have hs2 : ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi C2 (gammaElt y x) ∨
       ((p2 ^ e2 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C2) (gammaElt y x) := by
    push_cast; rw [← pow_mul]
    exact h2_gamma_split_at_prime hp2 he2 h2y hsol (by push_cast at hC2p; rwa [← pow_mul] at hC2p)
       (dvd_trans (by exact_mod_cast dvd_pow_self p2 (by omega)) hC2c)
  have hs3 : ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi C3 (gammaElt y x) ∨
       ((p3 ^ e3 : ℕ) : ℤ) ^ (2 * t) ∣ phi (conjRoot y C3) (gammaElt y x) := by
    push_cast; rw [← pow_mul]
    exact h2_gamma_split_at_prime hp3 he3 h3y hsol (by push_cast at hC3p; rwa [← pow_mul] at hC3p)
       (dvd_trans (by exact_mod_cast dvd_pow_self p3 (by omega)) hC3c)
  rcases hs1 with h1p | h1n <;> rcases hs2 with h2p | h2n <;> rcases hs3 with h3p | h3n
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c h1p h2p
    obtain ⟨C, hCp, hCc, hCm⟩ := crt_combine_two_h2 ⟨p3 ^ e3, hy_eq⟩ h3y (hc13.mul_left hc23)
       (2 * t) (by omega) h12p h12c hC3p hC3c h12m h3p
    rw [← hy_eq] at hCp hCc hCm
    exact h2_aligned_impossible_core hy ht hsol (norm_gammaElt_h2 hsol) hCp hCc hCm
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c h1p h2p
    exact hk3n C3 C12 hC3p hC3c h12p h12c h3n h12m
  · obtain ⟨C13, h13p, h13c, h13m⟩ := crt_combine_two_h2 h1y h3y hc13 (2 * t) (by omega)
       hC1p hC1c hC3p hC3c h1p h3p
    exact hk2n C2 C13 hC2p hC2c h13p h13c h2n h13m
  · obtain ⟨C23, h23p, h23c, h23m⟩ := crt_combine_two_h2 h2y h3y hc23 (2 * t) (by omega)
       hC2p hC2c hC3p hC3c (by rw [phi_conj]; exact h2n) (by rw [phi_conj]; exact h3n)
    exact hk1p C1 C23 hC1p hC1c h23p h23c h1p (by rwa [phi_conj] at h23m)
  · obtain ⟨C23, h23p, h23c, h23m⟩ := crt_combine_two_h2 h2y h3y hc23 (2 * t) (by omega)
       hC2p hC2c hC3p hC3c h2p h3p
    exact hk1n C1 C23 hC1p hC1c h23p h23c h1n h23m
  · obtain ⟨C13, h13p, h13c, h13m⟩ := crt_combine_two_h2 h1y h3y hc13 (2 * t) (by omega)
       hC1p hC1c hC3p hC3c (by rw [phi_conj]; exact h1n) (by rw [phi_conj]; exact h3n)
    exact hk2p C2 C13 hC2p hC2c h13p h13c h2p (by rwa [phi_conj] at h13m)
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c (by rw [phi_conj]; exact h1n) (by rw [phi_conj]; exact h2n)
    exact hk3p C3 C12 hC3p hC3c h12p h12c h3p (by rwa [phi_conj] at h12m)
  · obtain ⟨C12, h12p, h12c, h12m⟩ := crt_combine_two_h2 h1y h2y hc12 (2 * t) (by omega)
       hC1p hC1c hC2p hC2c (by rw [phi_conj]; exact h1n) (by rw [phi_conj]; exact h2n)
    obtain ⟨C, hCp, hCc, hCm⟩ := crt_combine_two_h2 ⟨p3 ^ e3, hy_eq⟩ h3y (hc13.mul_left hc23)
       (2 * t) (by omega) h12p h12c hC3p hC3c h12m (by rw [phi_conj]; exact h3n)
    rw [← hy_eq] at hCp hCc hCm
    have hNc : QuadElt.norm (rOf y) (sOf y) (QuadElt.conj (rOf y) (gammaElt y x))
         = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
       rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
    exact h2_aligned_impossible_core hy ht hsol hNc hCp hCc hCm

#print axioms h2_bad_prime_dvd_succ
#print axioms pronicResCheck_sound
#print axioms h2_bezout_kill_core
#print axioms h2_gcd_nonprincipal_kill_core
#print axioms h2_split_two_primes
#print axioms h2_split_three_primes

end GoormaghtighH2Helpers


/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Complete Track B Closure (`2 ≤ y ≤ 60`)

Auto-generated by `gen_h2_trackB_certs.py`. Zero `sorry`, zero `nlinarith`, standard axioms only. -/

namespace GoormaghtighH2TrackBClosed

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB
open GoormaghtighH2Helpers 
private theorem h2_split_18_2_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((18 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (18 : ℤ) + 1) = 4 * (18 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 18 CA) (hCAc : (2 : ℤ) ∣ CA - root0 18)
    (hCBp : (9 : ℤ) ^ (2 * t) ∣ polyA 18 CB) (hCBc : (9 : ℤ) ∣ CB - root0 18)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 18 x)) (hB : (9 : ℤ) ^ (2 * t) ∣ phi (conjRoot 18 CB) (gammaElt 18 x)) : False :=
  h2_ruleA_kill_pos (y := 18) (A := 2) (B := 9) (d := 14)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-118, -3⟩) (Cd := 5422)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1794, by norm_num [polyA, rOf, sOf]⟩
    ⟨2706, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1, by norm_num [phi]⟩ 
private theorem h2_split_18_2_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((18 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (18 : ℤ) + 1) = 4 * (18 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 18 CA) (hCAc : (2 : ℤ) ∣ CA - root0 18)
    (hCBp : (9 : ℤ) ^ (2 * t) ∣ polyA 18 CB) (hCBc : (9 : ℤ) ∣ CB - root0 18)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi (conjRoot 18 CA) (gammaElt 18 x)) (hB : (9 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 18 x)) : False :=
  h2_ruleA_kill_neg (y := 18) (A := 2) (B := 9) (d := 14)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-118, -3⟩) (Cd := 5422)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1794, by norm_num [polyA, rOf, sOf]⟩
    ⟨2706, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1, by norm_num [phi]⟩ 
private theorem h2_split_24_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((24 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (24 : ℤ) + 1) = 4 * (24 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 24 CA) (hCAc : (3 : ℤ) ∣ CA - root0 24)
    (hCBp : (8 : ℤ) ^ (2 * t) ∣ polyA 24 CB) (hCBc : (8 : ℤ) ∣ CB - root0 24)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 24 x)) (hB : (8 : ℤ) ^ (2 * t) ∣ phi (conjRoot 24 CB) (gammaElt 24 x)) : False :=
  h2_ruleA_kill_pos (y := 24) (A := 3) (B := 8) (d := 13)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1261, -2⟩) (Cd := 796531)
    hCAp hCAc hCBp hCBc hA hB
    ⟨397950, by norm_num [polyA, rOf, sOf]⟩
    ⟨265506, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1, by norm_num [phi]⟩ 
private theorem h2_split_24_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((24 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (24 : ℤ) + 1) = 4 * (24 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 24 CA) (hCAc : (3 : ℤ) ∣ CA - root0 24)
    (hCBp : (8 : ℤ) ^ (2 * t) ∣ polyA 24 CB) (hCBc : (8 : ℤ) ∣ CB - root0 24)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 24 CA) (gammaElt 24 x)) (hB : (8 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 24 x)) : False :=
  h2_ruleA_kill_neg (y := 24) (A := 3) (B := 8) (d := 13)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1261, -2⟩) (Cd := 796531)
    hCAp hCAc hCBp hCBc hA hB
    ⟨397950, by norm_num [polyA, rOf, sOf]⟩
    ⟨265506, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1, by norm_num [phi]⟩ 
private theorem h2_split_36_4_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((36 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (36 : ℤ) + 1) = 4 * (36 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 36 CA) (hCAc : (4 : ℤ) ∣ CA - root0 36)
    (hCBp : (9 : ℤ) ^ (2 * t) ∣ polyA 36 CB) (hCBc : (9 : ℤ) ∣ CB - root0 36)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 36 x)) (hB : (9 : ℤ) ^ (2 * t) ∣ phi (conjRoot 36 CB) (gammaElt 36 x)) : False :=
  h2_ruleA_kill_pos (y := 36) (A := 4) (B := 9) (d := 14)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-12619, 345⟩) (Cd := 20229955)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1524579, by norm_num [polyA, rOf, sOf]⟩
    ⟨5057484, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨26, by norm_num [phi]⟩ 
private theorem h2_split_36_4_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((36 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (36 : ℤ) + 1) = 4 * (36 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 36 CA) (hCAc : (4 : ℤ) ∣ CA - root0 36)
    (hCBp : (9 : ℤ) ^ (2 * t) ∣ polyA 36 CB) (hCBc : (9 : ℤ) ∣ CB - root0 36)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 36 CA) (gammaElt 36 x)) (hB : (9 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 36 x)) : False :=
  h2_ruleA_kill_neg (y := 36) (A := 4) (B := 9) (d := 14)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-12619, 345⟩) (Cd := 20229955)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1524579, by norm_num [polyA, rOf, sOf]⟩
    ⟨5057484, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨26, by norm_num [phi]⟩ 
private theorem h2_split_38_2_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((38 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (38 : ℤ) + 1) = 4 * (38 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 38 CA) (hCAc : (2 : ℤ) ∣ CA - root0 38)
    (hCBp : (19 : ℤ) ^ (2 * t) ∣ polyA 38 CB) (hCBc : (19 : ℤ) ∣ CB - root0 38)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 38 x)) (hB : (19 : ℤ) ^ (2 * t) ∣ phi (conjRoot 38 CB) (gammaElt 38 x)) : False :=
  h2_ruleA_kill_pos (y := 38) (A := 2) (B := 19) (d := 18)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-424, 9⟩) (Cd := 233064)
    hCAp hCAc hCBp hCBc hA hB
    ⟨207209, by norm_num [polyA, rOf, sOf]⟩
    ⟨116522, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨8, by norm_num [phi]⟩ 
private theorem h2_split_38_2_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((38 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (38 : ℤ) + 1) = 4 * (38 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 38 CA) (hCAc : (2 : ℤ) ∣ CA - root0 38)
    (hCBp : (19 : ℤ) ^ (2 * t) ∣ polyA 38 CB) (hCBc : (19 : ℤ) ∣ CB - root0 38)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi (conjRoot 38 CA) (gammaElt 38 x)) (hB : (19 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 38 x)) : False :=
  h2_ruleA_kill_neg (y := 38) (A := 2) (B := 19) (d := 18)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-424, 9⟩) (Cd := 233064)
    hCAp hCAc hCBp hCBc hA hB
    ⟨207209, by norm_num [polyA, rOf, sOf]⟩
    ⟨116522, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨8, by norm_num [phi]⟩ 
private theorem h2_split_42_2_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (2 : ℤ) ∣ CA - root0 42)
    (hCBp : (21 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (21 : ℤ) ∣ CB - root0 42)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 42 x)) (hB : (21 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CB) (gammaElt 42 x)) : False :=
  h2_ruleA_kill_pos (y := 42) (A := 2) (B := 21) (d := 28)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨14894, -195⟩) (Cd := 228514362)
    hCAp hCAc hCBp hCBc hA hB
    ⟨194530239, by norm_num [polyA, rOf, sOf]⟩
    ⟨114257170, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-166, by norm_num [phi]⟩ 
private theorem h2_split_42_2_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (2 : ℤ) ∣ CA - root0 42)
    (hCBp : (21 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (21 : ℤ) ∣ CB - root0 42)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CA) (gammaElt 42 x)) (hB : (21 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 42 x)) : False :=
  h2_ruleA_kill_neg (y := 42) (A := 2) (B := 21) (d := 28)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨14894, -195⟩) (Cd := 228514362)
    hCAp hCAc hCBp hCBc hA hB
    ⟨194530239, by norm_num [polyA, rOf, sOf]⟩
    ⟨114257170, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-166, by norm_num [phi]⟩ 
private theorem h2_split_48_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((48 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (48 : ℤ) + 1) = 4 * (48 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 48 CA) (hCAc : (3 : ℤ) ∣ CA - root0 48)
    (hCBp : (16 : ℤ) ^ (2 * t) ∣ polyA 48 CB) (hCBc : (16 : ℤ) ∣ CB - root0 48)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 48 x)) (hB : (16 : ℤ) ^ (2 * t) ∣ phi (conjRoot 48 CB) (gammaElt 48 x)) : False :=
  h2_ruleA_kill_pos (y := 48) (A := 3) (B := 16) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-91891446193, 523512040⟩) (Cd := 1489779465865789223374)
    hCAp hCAc hCBp hCBc hA hB
    ⟨250418408314733484814, by norm_num [polyA, rOf, sOf]⟩
    ⟨496593155288596407783, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨87997623, by norm_num [phi]⟩ 
private theorem h2_split_48_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((48 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (48 : ℤ) + 1) = 4 * (48 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 48 CA) (hCAc : (3 : ℤ) ∣ CA - root0 48)
    (hCBp : (16 : ℤ) ^ (2 * t) ∣ polyA 48 CB) (hCBc : (16 : ℤ) ∣ CB - root0 48)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 48 CA) (gammaElt 48 x)) (hB : (16 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 48 x)) : False :=
  h2_ruleA_kill_neg (y := 48) (A := 3) (B := 16) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-91891446193, 523512040⟩) (Cd := 1489779465865789223374)
    hCAp hCAc hCBp hCBc hA hB
    ⟨250418408314733484814, by norm_num [polyA, rOf, sOf]⟩
    ⟨496593155288596407783, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨87997623, by norm_num [phi]⟩ 
private theorem h2_split_60_4_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((60 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (60 : ℤ) + 1) = 4 * (60 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 60 CA) (hCAc : (4 : ℤ) ∣ CA - root0 60)
    (hCBp : (15 : ℤ) ^ (2 * t) ∣ polyA 60 CB) (hCBc : (15 : ℤ) ∣ CB - root0 60)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 60 x)) (hB : (15 : ℤ) ^ (2 * t) ∣ phi (conjRoot 60 CB) (gammaElt 60 x)) : False :=
  h2_ruleA_kill_pos (y := 60) (A := 4) (B := 15) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1192274159239, -1361415249975⟩) (Cd := 2252012421372782423761869775)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1024193374693845771786898620, by norm_num [polyA, rOf, sOf]⟩
    ⟨563003105343195605940467436, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-619158431809, by norm_num [phi]⟩ 
private theorem h2_split_60_4_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((60 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (60 : ℤ) + 1) = 4 * (60 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 60 CA) (hCAc : (4 : ℤ) ∣ CA - root0 60)
    (hCBp : (15 : ℤ) ^ (2 * t) ∣ polyA 60 CB) (hCBc : (15 : ℤ) ∣ CB - root0 60)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 60 CA) (gammaElt 60 x)) (hB : (15 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 60 x)) : False :=
  h2_ruleA_kill_neg (y := 60) (A := 4) (B := 15) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-1192274159239, -1361415249975⟩) (Cd := 2252012421372782423761869775)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1024193374693845771786898620, by norm_num [polyA, rOf, sOf]⟩
    ⟨563003105343195605940467436, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-619158431809, by norm_num [phi]⟩ 
private theorem h2_split_60_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((60 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (60 : ℤ) + 1) = 4 * (60 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 60 CA) (hCAc : (3 : ℤ) ∣ CA - root0 60)
    (hCBp : (20 : ℤ) ^ (2 * t) ∣ polyA 60 CB) (hCBc : (20 : ℤ) ∣ CB - root0 60)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 60 x)) (hB : (20 : ℤ) ^ (2 * t) ∣ phi (conjRoot 60 CB) (gammaElt 60 x)) : False :=
  h2_ruleA_kill_pos (y := 60) (A := 3) (B := 20) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨17410346819, -1793772848⟩) (Cd := 8538469813800754158343)
    hCAp hCAc hCBp hCBc hA hB
    ⟨8225880151360593017944, by norm_num [polyA, rOf, sOf]⟩
    ⟨2846156604600251386104, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1728103605, by norm_num [phi]⟩ 
private theorem h2_split_60_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((60 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (60 : ℤ) + 1) = 4 * (60 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 60 CA) (hCAc : (3 : ℤ) ∣ CA - root0 60)
    (hCBp : (20 : ℤ) ^ (2 * t) ∣ polyA 60 CB) (hCBc : (20 : ℤ) ∣ CB - root0 60)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 60 CA) (gammaElt 60 x)) (hB : (20 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 60 x)) : False :=
  h2_ruleA_kill_neg (y := 60) (A := 3) (B := 20) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨17410346819, -1793772848⟩) (Cd := 8538469813800754158343)
    hCAp hCAc hCBp hCBc hA hB
    ⟨8225880151360593017944, by norm_num [polyA, rOf, sOf]⟩
    ⟨2846156604600251386104, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-1728103605, by norm_num [phi]⟩ 
private theorem h2_split_60_5_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((60 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (60 : ℤ) + 1) = 4 * (60 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 60 CA) (hCAc : (5 : ℤ) ∣ CA - root0 60)
    (hCBp : (12 : ℤ) ^ (2 * t) ∣ polyA 60 CB) (hCBc : (12 : ℤ) ∣ CB - root0 60)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 60 x)) (hB : (12 : ℤ) ^ (2 * t) ∣ phi (conjRoot 60 CB) (gammaElt 60 x)) : False :=
  h2_ruleA_kill_pos (y := 60) (A := 5) (B := 12) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-5095979969540651, -207609509391504⟩) (Cd := 14166936212188059661947660223681)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1412315343886424623949033196030, by norm_num [polyA, rOf, sOf]⟩
    ⟨2833387242437611932389532044730, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-20696789429891, by norm_num [phi]⟩ 
private theorem h2_split_60_5_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((60 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (60 : ℤ) + 1) = 4 * (60 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 60 CA) (hCAc : (5 : ℤ) ∣ CA - root0 60)
    (hCBp : (12 : ℤ) ^ (2 * t) ∣ polyA 60 CB) (hCBc : (12 : ℤ) ∣ CB - root0 60)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 60 CA) (gammaElt 60 x)) (hB : (12 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 60 x)) : False :=
  h2_ruleA_kill_neg (y := 60) (A := 5) (B := 12) (d := 46)
    (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) (by omega)
    hsol (ψ0 := ⟨-5095979969540651, -207609509391504⟩) (Cd := 14166936212188059661947660223681)
    hCAp hCAc hCBp hCBc hA hB
    ⟨1412315343886424623949033196030, by norm_num [polyA, rOf, sOf]⟩
    ⟨2833387242437611932389532044730, by norm_num [root0]⟩
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-20696789429891, by norm_num [phi]⟩ 
private theorem h2_np_30_2_8 :
    ¬ IsPrincipal 30 (modIdeal 30 (2 ^ 8) 164) (2 ^ 8) :=
  nonprincipal_of_cert (a := 30) (N := 2 ^ 8) (C := 164)
    (a0 := 25) (b0 := 19) (c0 := 30)
    (u11 := -2) (u12 := -1) (u21 := -3) (u22 := -2)
    (by omega) (pow_pos (by omega : 0 < 2) 8) (by norm_num [polyA, rOf, sOf])
    (by omega) (by omega) (by omega) (by omega) (by norm_num)
    (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) 
private theorem h2_np_30_2_16 :
    ¬ IsPrincipal 30 (modIdeal 30 (2 ^ 16) 17316) (2 ^ 16) :=
  nonprincipal_of_cert (a := 30) (N := 2 ^ 16) (C := 17316)
    (a0 := 29) (b0 := 29) (c0 := 30)
    (u11 := -14) (u12 := -5) (u21 := -53) (u22 := -19)
    (by omega) (pow_pos (by omega : 0 < 2) 16) (by norm_num [polyA, rOf, sOf])
    (by omega) (by omega) (by omega) (by omega) (by norm_num)
    (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) 
private theorem h2_split_30_2_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 30) (sOf 30) γ = ((30 : ℤ) - 1) * (30 : ℤ) ^ (2 * t))
    (hR : ((30 : ℤ) - 1) ∣ phi ((30 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (2 : ℤ) ∣ CA - root0 30)
    (hCBp : (15 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (15 : ℤ) ∣ CB - root0 30)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (15 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CB) γ) : False := by
  by_cases hbez : Nat.gcd (8 * t) 32 ∣ 4 * t
  · exact h2_bezout_kill_core (y := 30) (A := 2) (B := 15) (d := 32)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hbez hsol
       (ψ0 := ⟨61876, 795⟩) (Cd := 3814146980)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨3387154355, by norm_num [polyA, rOf, sOf]⟩ ⟨1907073482, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨706, by norm_num [phi]⟩
  · by_cases hodd : t % 8 = 4
    · set ℓ := t / 8
       have ht_eq : t = 4 * (2 * ℓ + 1) := by omega
       obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 30) (A := 2) (B := 15) (m := 4) (ℓ := ℓ)
         (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
         (η0 := ⟨-244, 53⟩) (ψ0 := ⟨61876, 795⟩)
         (Ψ := ⟨3978060, -72731⟩) (Φ := ⟨-425299808460, 19771267771⟩)
         (C4m := 17316) (C8m := 3814146980)
         hN hR hCAp hCAc hCBp hCBc hA hB
         ⟨4575, by norm_num [polyA, rOf, sOf]⟩ ⟨8650, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨19, by norm_num [phi]⟩ ⟨14, by norm_num [phi]⟩
         ⟨3387154355, by norm_num [polyA, rOf, sOf]⟩ ⟨1907073482, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨706, by norm_num [phi]⟩
         (by decide) (by decide)
       have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 30) hζN
       have hy_pm : (QuadElt.mul (rOf 30) (sOf 30) ⟨3978060, -72731⟩
           (powElt (rOf 30) (sOf 30) ⟨-425299808460, 19771267771⟩ ℓ)).y = 1 ∨
         (QuadElt.mul (rOf 30) (sOf 30) ⟨3978060, -72731⟩
           (powElt (rOf 30) (sOf 30) ⟨-425299808460, 19771267771⟩ ℓ)).y = -1 := by
         rcases hunit with rfl | rfl
         · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
         · have hneg : γ.y = -(QuadElt.mul (rOf 30) (sOf 30) ⟨3978060, -72731⟩
               (powElt (rOf 30) (sOf 30) ⟨-425299808460, 19771267771⟩ ℓ)).y := by
             rw [hγ_eq]; dsimp [QuadElt.mul]; ring
           omega
       exact ruleB_gcd_kill (r := rOf 30) (s := sOf 30) (g := 72731) (by omega)
         (α := ⟨3978060, -72731⟩) (β := ⟨-425299808460, 19771267771⟩)
         ⟨-1, by norm_num⟩ ⟨271841, by norm_num⟩ ℓ hy_pm
    · have hcase : Nat.gcd (8 * t) 32 = 8 ∨ Nat.gcd (8 * t) 32 = 16 := by
         have hrem : Nat.gcd (8 * t) 32 = Nat.gcd (8 * (t % 8)) 32 := by
           have hdiv : t = 8 * (t / 8) + t % 8 := (Nat.div_add_mod t 8).symm
           conv_lhs => rw [hdiv, show 8 * (8 * (t / 8) + t % 8)
             = 8 * (t % 8) + 32 * (2 * (t / 8)) by omega]
           exact Nat.gcd_add_mul_right_left _ _ _
         have hbez' : ¬ (Nat.gcd (8 * (t % 8)) 32 ∣ 4 * (t % 8)) := by
           intro h; apply hbez
           have hdiv : t = 8 * (t / 8) + t % 8 := (Nat.div_add_mod t 8).symm
           rw [hrem]
           conv_rhs => rw [hdiv, show 4 * (8 * (t / 8) + t % 8)
             = 32 * (t / 8) + 4 * (t % 8) by omega]
           exact dvd_add (dvd_mul_of_dvd_left (Nat.gcd_dvd_right _ _) _) h
         rw [hrem]
         set rem := t % 8
         have hrem_lt : rem < 8 := Nat.mod_lt t (by omega)
         interval_cases rem <;> simp_all
       rcases hcase with h0 | h1 
 · have hgc : Nat.gcd (8 * t) 32 = 8 := by omega
    exact h2_gcd_nonprincipal_kill_core (y := 30) (A := 2) (B := 15) (d := 32) (g := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgc
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨3387154355, by norm_num [polyA, rOf, sOf]⟩ ⟨1907073482, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨706, by norm_num [phi]⟩
       ⟨107, by norm_num [polyA, rOf, sOf]⟩ ⟨74, by norm_num [root0]⟩ h2_np_30_2_8
 · have hgc : Nat.gcd (8 * t) 32 = 16 := by omega
    exact h2_gcd_nonprincipal_kill_core (y := 30) (A := 2) (B := 15) (d := 32) (g := 16)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgc
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨3387154355, by norm_num [polyA, rOf, sOf]⟩ ⟨1907073482, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨706, by norm_num [phi]⟩
       ⟨4575, by norm_num [polyA, rOf, sOf]⟩ ⟨8650, by norm_num [root0]⟩ h2_np_30_2_16

private theorem h2_split_30_2_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (2 : ℤ) ∣ CA - root0 30)
    (hCBp : (15 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (15 : ℤ) ∣ CB - root0 30)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 30 x))
    (hB : (15 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CB) (gammaElt 30 x)) : False :=
  h2_split_30_2_core ht hsol (Or.inl (gammaElt_y 30 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 30 x; have hy1 := gammaElt_y 30 x
       rw [show rOf 30 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_30_2_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (2 : ℤ) ∣ CA - root0 30)
    (hCBp : (15 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (15 : ℤ) ∣ CB - root0 30)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CA) (gammaElt 30 x))
    (hB : (15 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 30 x)) : False :=
  h2_split_30_2_core ht hsol (γ := QuadElt.conj (rOf 30) (gammaElt 30 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 30 x; have hy1 := gammaElt_y 30 x
       rw [show rOf 30 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 30 - conjRoot 30 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_np_30_3_8 :
    ¬ IsPrincipal 30 (modIdeal 30 (3 ^ 8) 5785) (3 ^ 8) :=
  nonprincipal_of_cert (a := 30) (N := 3 ^ 8) (C := 5785)
    (a0 := 25) (b0 := -19) (c0 := 30)
    (u11 := 7) (u12 := -15) (u21 := 8) (u22 := -17)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by norm_num [polyA, rOf, sOf])
    (by omega) (by omega) (by omega) (by omega) (by norm_num)
    (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) 
private theorem h2_np_30_3_16 :
    ¬ IsPrincipal 30 (modIdeal 30 (3 ^ 16) 31321438) (3 ^ 16) :=
  nonprincipal_of_cert (a := 30) (N := 3 ^ 16) (C := 31321438)
    (a0 := 29) (b0 := 29) (c0 := 30)
    (u11 := -195) (u12 := 772) (u21 := -268) (u22 := 1061)
    (by omega) (pow_pos (by omega : 0 < 3) 16) (by norm_num [polyA, rOf, sOf])
    (by omega) (by omega) (by omega) (by omega) (by norm_num)
    (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) 
private theorem h2_split_30_3_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 30) (sOf 30) γ = ((30 : ℤ) - 1) * (30 : ℤ) ^ (2 * t))
    (hR : ((30 : ℤ) - 1) ∣ phi ((30 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (3 : ℤ) ∣ CA - root0 30)
    (hCBp : (10 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (10 : ℤ) ∣ CB - root0 30)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (10 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CB) γ) : False := by
  by_cases hbez : Nat.gcd (8 * t) 32 ∣ 4 * t
  · exact h2_bezout_kill_core (y := 30) (A := 3) (B := 10) (d := 32)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hbez hsol
       (ψ0 := ⟨40098989, -640520⟩) (Cd := 753830206128385)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨306666912260500, by norm_num [polyA, rOf, sOf]⟩ ⟨251276735376123, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-260571, by norm_num [phi]⟩
  · by_cases hodd : t % 8 = 4
    · set ℓ := t / 8
       have ht_eq : t = 4 * (2 * ℓ + 1) := by omega
       obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 30) (A := 3) (B := 10) (m := 4) (ℓ := ℓ)
         (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
         (η0 := ⟨34789, -268⟩) (ψ0 := ⟨40098989, -640520⟩)
         (Ψ := ⟨-3060935, -118669⟩) (Φ := ⟨2585663585, 25536500779⟩)
         (C4m := 31321438) (C8m := 753830206128385)
         hN hR hCAp hCAc hCBp hCBc hA hB
         ⟨22789946, by norm_num [polyA, rOf, sOf]⟩ ⟨10440474, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1061, by norm_num [phi]⟩ ⟨-195, by norm_num [phi]⟩
         ⟨306666912260500, by norm_num [polyA, rOf, sOf]⟩ ⟨251276735376123, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-260571, by norm_num [phi]⟩
         (by decide) (by decide)
       have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 30) hζN
       have hy_pm : (QuadElt.mul (rOf 30) (sOf 30) ⟨-3060935, -118669⟩
           (powElt (rOf 30) (sOf 30) ⟨2585663585, 25536500779⟩ ℓ)).y = 1 ∨
         (QuadElt.mul (rOf 30) (sOf 30) ⟨-3060935, -118669⟩
           (powElt (rOf 30) (sOf 30) ⟨2585663585, 25536500779⟩ ℓ)).y = -1 := by
         rcases hunit with rfl | rfl
         · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
         · have hneg : γ.y = -(QuadElt.mul (rOf 30) (sOf 30) ⟨-3060935, -118669⟩
               (powElt (rOf 30) (sOf 30) ⟨2585663585, 25536500779⟩ ℓ)).y := by
             rw [hγ_eq]; dsimp [QuadElt.mul]; ring
           omega
       exact ruleB_gcd_kill (r := rOf 30) (s := sOf 30) (g := 118669) (by omega)
         (α := ⟨-3060935, -118669⟩) (β := ⟨2585663585, 25536500779⟩)
         ⟨-1, by norm_num⟩ ⟨215191, by norm_num⟩ ℓ hy_pm
    · have hcase : Nat.gcd (8 * t) 32 = 8 ∨ Nat.gcd (8 * t) 32 = 16 := by
         have hrem : Nat.gcd (8 * t) 32 = Nat.gcd (8 * (t % 8)) 32 := by
           have hdiv : t = 8 * (t / 8) + t % 8 := (Nat.div_add_mod t 8).symm
           conv_lhs => rw [hdiv, show 8 * (8 * (t / 8) + t % 8)
             = 8 * (t % 8) + 32 * (2 * (t / 8)) by omega]
           exact Nat.gcd_add_mul_right_left _ _ _
         have hbez' : ¬ (Nat.gcd (8 * (t % 8)) 32 ∣ 4 * (t % 8)) := by
           intro h; apply hbez
           have hdiv : t = 8 * (t / 8) + t % 8 := (Nat.div_add_mod t 8).symm
           rw [hrem]
           conv_rhs => rw [hdiv, show 4 * (8 * (t / 8) + t % 8)
             = 32 * (t / 8) + 4 * (t % 8) by omega]
           exact dvd_add (dvd_mul_of_dvd_left (Nat.gcd_dvd_right _ _) _) h
         rw [hrem]
         set rem := t % 8
         have hrem_lt : rem < 8 := Nat.mod_lt t (by omega)
         interval_cases rem <;> simp_all
       rcases hcase with h0 | h1 
 · have hgc : Nat.gcd (8 * t) 32 = 8 := by omega
    exact h2_gcd_nonprincipal_kill_core (y := 30) (A := 3) (B := 10) (d := 32) (g := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgc
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨306666912260500, by norm_num [polyA, rOf, sOf]⟩ ⟨251276735376123, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-260571, by norm_num [phi]⟩
       ⟨5100, by norm_num [polyA, rOf, sOf]⟩ ⟨1923, by norm_num [root0]⟩ h2_np_30_3_8
 · have hgc : Nat.gcd (8 * t) 32 = 16 := by omega
    exact h2_gcd_nonprincipal_kill_core (y := 30) (A := 3) (B := 10) (d := 32) (g := 16)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgc
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨306666912260500, by norm_num [polyA, rOf, sOf]⟩ ⟨251276735376123, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-260571, by norm_num [phi]⟩
       ⟨22789946, by norm_num [polyA, rOf, sOf]⟩ ⟨10440474, by norm_num [root0]⟩ h2_np_30_3_16

private theorem h2_split_30_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (3 : ℤ) ∣ CA - root0 30)
    (hCBp : (10 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (10 : ℤ) ∣ CB - root0 30)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 30 x))
    (hB : (10 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CB) (gammaElt 30 x)) : False :=
  h2_split_30_3_core ht hsol (Or.inl (gammaElt_y 30 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 30 x; have hy1 := gammaElt_y 30 x
       rw [show rOf 30 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_30_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (3 : ℤ) ∣ CA - root0 30)
    (hCBp : (10 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (10 : ℤ) ∣ CB - root0 30)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CA) (gammaElt 30 x))
    (hB : (10 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 30 x)) : False :=
  h2_split_30_3_core ht hsol (γ := QuadElt.conj (rOf 30) (gammaElt 30 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 30 x; have hy1 := gammaElt_y 30 x
       rw [show rOf 30 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 30 - conjRoot 30 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_np_42_3_8 :
    ¬ IsPrincipal 42 (modIdeal 42 (3 ^ 8) 742) (3 ^ 8) :=
  nonprincipal_of_cert (a := 42) (N := 3 ^ 8) (C := 742)
    (a0 := 18) (b0 := -7) (c0 := 73)
    (u11 := -1) (u12 := 1) (u21 := -9) (u22 := 8)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by norm_num [polyA, rOf, sOf])
    (by omega) (by omega) (by omega) (by omega) (by norm_num)
    (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) 
private theorem h2_split_42_3_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 42) (sOf 42) γ = ((42 : ℤ) - 1) * (42 : ℤ) ^ (2 * t))
    (hR : ((42 : ℤ) - 1) ∣ phi ((42 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (3 : ℤ) ∣ CA - root0 42)
    (hCBp : (14 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (14 : ℤ) ∣ CB - root0 42)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (14 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CB) γ) : False := by
  by_cases hbez : Nat.gcd (8 * t) 56 ∣ 4 * t
  · exact h2_bezout_kill_core (y := 42) (A := 3) (B := 14) (d := 56)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hbez hsol
       (ψ0 := ⟨14501427379241, 484812162640⟩) (Cd := 435971622649181835069861277)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨363183558614515989159574274, by norm_num [polyA, rOf, sOf]⟩ ⟨145323874216393945023287085, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨403869879001, by norm_num [phi]⟩
  · by_cases hodd : t % 14 = 7
    · set ℓ := t / 14
       have ht_eq : t = 7 * (2 * ℓ + 1) := by omega
       obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 42) (A := 3) (B := 14) (m := 7) (ℓ := ℓ)
         (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
         (η0 := ⟨-27591959, -357880⟩) (ψ0 := ⟨14501427379241, 484812162640⟩)
         (Ψ := ⟨-251415386579, -40216036459⟩) (Φ := ⟨-49818376282472625792181, 532663177914656190883⟩)
         (C4m := 9084684438580) (C8m := 435971622649181835069861277)
         hN hR hCAp hCAc hCBp hCBc hA hB
         ⟨3607651357202, by norm_num [polyA, rOf, sOf]⟩ ⟨3028228146186, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-856279, by norm_num [phi]⟩ ⟨-142119, by norm_num [phi]⟩
         ⟨363183558614515989159574274, by norm_num [polyA, rOf, sOf]⟩ ⟨145323874216393945023287085, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨403869879001, by norm_num [phi]⟩
         (by decide) (by decide)
       have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 42) hζN
       have hy_pm : (QuadElt.mul (rOf 42) (sOf 42) ⟨-251415386579, -40216036459⟩
           (powElt (rOf 42) (sOf 42) ⟨-49818376282472625792181, 532663177914656190883⟩ ℓ)).y = 1 ∨
         (QuadElt.mul (rOf 42) (sOf 42) ⟨-251415386579, -40216036459⟩
           (powElt (rOf 42) (sOf 42) ⟨-49818376282472625792181, 532663177914656190883⟩ ℓ)).y = -1 := by
         rcases hunit with rfl | rfl
         · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
         · have hneg : γ.y = -(QuadElt.mul (rOf 42) (sOf 42) ⟨-251415386579, -40216036459⟩
               (powElt (rOf 42) (sOf 42) ⟨-49818376282472625792181, 532663177914656190883⟩ ℓ)).y := by
             rw [hγ_eq]; dsimp [QuadElt.mul]; ring
           omega
       exact ruleB_gcd_kill (r := rOf 42) (s := sOf 42) (g := 40216036459) (by omega)
         (α := ⟨-251415386579, -40216036459⟩) (β := ⟨-49818376282472625792181, 532663177914656190883⟩)
         ⟨-1, by norm_num⟩ ⟨13245044137, by norm_num⟩ ℓ hy_pm
    · have hcase : Nat.gcd (8 * t) 56 = 8 := by
         have hrem : Nat.gcd (8 * t) 56 = Nat.gcd (8 * (t % 14)) 56 := by
           have hdiv : t = 14 * (t / 14) + t % 14 := (Nat.div_add_mod t 14).symm
           conv_lhs => rw [hdiv, show 8 * (14 * (t / 14) + t % 14)
             = 8 * (t % 14) + 56 * (2 * (t / 14)) by omega]
           exact Nat.gcd_add_mul_right_left _ _ _
         have hbez' : ¬ (Nat.gcd (8 * (t % 14)) 56 ∣ 4 * (t % 14)) := by
           intro h; apply hbez
           have hdiv : t = 14 * (t / 14) + t % 14 := (Nat.div_add_mod t 14).symm
           rw [hrem]
           conv_rhs => rw [hdiv, show 4 * (14 * (t / 14) + t % 14)
             = 56 * (t / 14) + 4 * (t % 14) by omega]
           exact dvd_add (dvd_mul_of_dvd_left (Nat.gcd_dvd_right _ _) _) h
         rw [hrem]
         set rem := t % 14
         have hrem_lt : rem < 14 := Nat.mod_lt t (by omega)
         interval_cases rem <;> simp_all
       rcases hcase with h0 
 · have hgc : Nat.gcd (8 * t) 56 = 8 := by omega
    exact h2_gcd_nonprincipal_kill_core (y := 42) (A := 3) (B := 14) (d := 56) (g := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgc
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨363183558614515989159574274, by norm_num [polyA, rOf, sOf]⟩ ⟨145323874216393945023287085, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨403869879001, by norm_num [phi]⟩
       ⟨84, by norm_num [polyA, rOf, sOf]⟩ ⟨240, by norm_num [root0]⟩ h2_np_42_3_8

private theorem h2_split_42_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (3 : ℤ) ∣ CA - root0 42)
    (hCBp : (14 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (14 : ℤ) ∣ CB - root0 42)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 42 x))
    (hB : (14 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CB) (gammaElt 42 x)) : False :=
  h2_split_42_3_core ht hsol (Or.inl (gammaElt_y 42 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 42 x; have hy1 := gammaElt_y 42 x
       rw [show rOf 42 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_42_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (3 : ℤ) ∣ CA - root0 42)
    (hCBp : (14 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (14 : ℤ) ∣ CB - root0 42)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CA) (gammaElt 42 x))
    (hB : (14 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 42 x)) : False :=
  h2_split_42_3_core ht hsol (γ := QuadElt.conj (rOf 42) (gammaElt 42 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 42 x; have hy1 := gammaElt_y 42 x
       rw [show rOf 42 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 42 - conjRoot 42 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_np_54_2_8 :
    ¬ IsPrincipal 54 (modIdeal 54 (2 ^ 8) 112) (2 ^ 8) :=
  nonprincipal_of_cert (a := 54) (N := 2 ^ 8) (C := 112)
    (a0 := 38) (b0 := 5) (c0 := 57)
    (u11 := -1) (u12 := 0) (u21 := -2) (u22 := -1)
    (by omega) (pow_pos (by omega : 0 < 2) 8) (by norm_num [polyA, rOf, sOf])
    (by omega) (by omega) (by omega) (by omega) (by norm_num)
    (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) (by norm_num [polyA, rOf, sOf]) 
private theorem h2_split_54_2_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((54 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (54 : ℤ) + 1) = 4 * (54 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 54) (sOf 54) γ = ((54 : ℤ) - 1) * (54 : ℤ) ^ (2 * t))
    (hR : ((54 : ℤ) - 1) ∣ phi ((54 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 54 CA) (hCAc : (2 : ℤ) ∣ CA - root0 54)
    (hCBp : (27 : ℤ) ^ (2 * t) ∣ polyA 54 CB) (hCBc : (27 : ℤ) ∣ CB - root0 54)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (27 : ℤ) ^ (2 * t) ∣ phi (conjRoot 54 CB) γ) : False := by
  by_cases hbez : Nat.gcd (8 * t) 88 ∣ 4 * t
  · exact h2_bezout_kill_core (y := 54) (A := 2) (B := 27) (d := 88)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hbez hsol
       (ψ0 := ⟨-17139613937968, 89365928421⟩) (Cd := 75707249386776545928354160)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨18519758398056900569595600, by norm_num [polyA, rOf, sOf]⟩ ⟨37853624693388272964177066, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨21860989757, by norm_num [phi]⟩
  · by_cases hodd : t % 22 = 11
    · set ℓ := t / 22
       have ht_eq : t = 11 * (2 * ℓ + 1) := by omega
       obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 54) (A := 2) (B := 27) (m := 11) (ℓ := ℓ)
         (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
         (η0 := ⟨-3303856, -652387⟩) (ψ0 := ⟨-17139613937968, 89365928421⟩)
         (Ψ := ⟨-79254276330998222352, -503935225012200377⟩) (Φ := ⟨108164278886278027855124361243666366288, 1511924412511122423316383341457498029⟩)
         (C4m := 3341260626288) (C8m := 75707249386776545928354160)
         hN hR hCAp hCAc hCBp hCBc hA hB
         ⟨634601211276, by norm_num [polyA, rOf, sOf]⟩ ⟨1670630313130, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-394685, by norm_num [phi]⟩ ⟨-123907, by norm_num [phi]⟩
         ⟨18519758398056900569595600, by norm_num [polyA, rOf, sOf]⟩ ⟨37853624693388272964177066, by norm_num [root0]⟩
         (by norm_num [QuadElt.norm, rOf, sOf]) ⟨21860989757, by norm_num [phi]⟩
         (by decide) (by decide)
       have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 54) hζN
       have hy_pm : (QuadElt.mul (rOf 54) (sOf 54) ⟨-79254276330998222352, -503935225012200377⟩
           (powElt (rOf 54) (sOf 54) ⟨108164278886278027855124361243666366288, 1511924412511122423316383341457498029⟩ ℓ)).y = 1 ∨
         (QuadElt.mul (rOf 54) (sOf 54) ⟨-79254276330998222352, -503935225012200377⟩
           (powElt (rOf 54) (sOf 54) ⟨108164278886278027855124361243666366288, 1511924412511122423316383341457498029⟩ ℓ)).y = -1 := by
         rcases hunit with rfl | rfl
         · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
         · have hneg : γ.y = -(QuadElt.mul (rOf 54) (sOf 54) ⟨-79254276330998222352, -503935225012200377⟩
               (powElt (rOf 54) (sOf 54) ⟨108164278886278027855124361243666366288, 1511924412511122423316383341457498029⟩ ℓ)).y := by
             rw [hγ_eq]; dsimp [QuadElt.mul]; ring
           omega
       exact ruleB_gcd_kill (r := rOf 54) (s := sOf 54) (g := 503935225012200377) (by omega)
         (α := ⟨-79254276330998222352, -503935225012200377⟩) (β := ⟨108164278886278027855124361243666366288, 1511924412511122423316383341457498029⟩)
         ⟨-1, by norm_num⟩ ⟨3000235620509597077, by norm_num⟩ ℓ hy_pm
    · have hcase : Nat.gcd (8 * t) 88 = 8 := by
         have hrem : Nat.gcd (8 * t) 88 = Nat.gcd (8 * (t % 22)) 88 := by
           have hdiv : t = 22 * (t / 22) + t % 22 := (Nat.div_add_mod t 22).symm
           conv_lhs => rw [hdiv, show 8 * (22 * (t / 22) + t % 22)
             = 8 * (t % 22) + 88 * (2 * (t / 22)) by omega]
           exact Nat.gcd_add_mul_right_left _ _ _
         have hbez' : ¬ (Nat.gcd (8 * (t % 22)) 88 ∣ 4 * (t % 22)) := by
           intro h; apply hbez
           have hdiv : t = 22 * (t / 22) + t % 22 := (Nat.div_add_mod t 22).symm
           rw [hrem]
           conv_rhs => rw [hdiv, show 4 * (22 * (t / 22) + t % 22)
             = 88 * (t / 22) + 4 * (t % 22) by omega]
           exact dvd_add (dvd_mul_of_dvd_left (Nat.gcd_dvd_right _ _) _) h
         rw [hrem]
         set rem := t % 22
         have hrem_lt : rem < 22 := Nat.mod_lt t (by omega)
         interval_cases rem <;> simp_all
       rcases hcase with h0 
 · have hgc : Nat.gcd (8 * t) 88 = 8 := by omega
    exact h2_gcd_nonprincipal_kill_core (y := 54) (A := 2) (B := 27) (d := 88) (g := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgc
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨18519758398056900569595600, by norm_num [polyA, rOf, sOf]⟩ ⟨37853624693388272964177066, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨21860989757, by norm_num [phi]⟩
       ⟨57, by norm_num [polyA, rOf, sOf]⟩ ⟨42, by norm_num [root0]⟩ h2_np_54_2_8

private theorem h2_split_54_2_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((54 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (54 : ℤ) + 1) = 4 * (54 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 54 CA) (hCAc : (2 : ℤ) ∣ CA - root0 54)
    (hCBp : (27 : ℤ) ^ (2 * t) ∣ polyA 54 CB) (hCBc : (27 : ℤ) ∣ CB - root0 54)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 54 x))
    (hB : (27 : ℤ) ^ (2 * t) ∣ phi (conjRoot 54 CB) (gammaElt 54 x)) : False :=
  h2_split_54_2_core ht hsol (Or.inl (gammaElt_y 54 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 54 x; have hy1 := gammaElt_y 54 x
       rw [show rOf 54 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_54_2_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((54 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (54 : ℤ) + 1) = 4 * (54 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 54 CA) (hCAc : (2 : ℤ) ∣ CA - root0 54)
    (hCBp : (27 : ℤ) ^ (2 * t) ∣ polyA 54 CB) (hCBc : (27 : ℤ) ∣ CB - root0 54)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi (conjRoot 54 CA) (gammaElt 54 x))
    (hB : (27 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 54 x)) : False :=
  h2_split_54_2_core ht hsol (γ := QuadElt.conj (rOf 54) (gammaElt 54 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 54 x; have hy1 := gammaElt_y 54 x
       rw [show rOf 54 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 54 - conjRoot 54 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_split_6_2_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((6 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (6 : ℤ) + 1) = 4 * (6 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 6) (sOf 6) γ = ((6 : ℤ) - 1) * (6 : ℤ) ^ (2 * t))
    (hR : ((6 : ℤ) - 1) ∣ phi ((6 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 6 CA) (hCAc : (2 : ℤ) ∣ CA - root0 6)
    (hCBp : (3 : ℤ) ^ (2 * t) ∣ polyA 6 CB) (hCBc : (3 : ℤ) ∣ CB - root0 6)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 6 CB) γ) : False := by
  rcases Nat.even_or_odd t with ⟨k, rfl⟩ | ⟨ℓ, rfl⟩
  · have hgcd : Nat.gcd (8 * (k + k)) 8 ∣ 4 * (k + k) := by
       have : Nat.gcd (8 * (k + k)) 8 = 8 := by
         rw [show 8 * (k + k) = 8 * (2 * k) by omega]; exact Nat.gcd_mul_left_right 8 (2 * k)
       rw [this]; exact ⟨k, by omega⟩
    exact h2_bezout_kill_core (y := 6) (A := 2) (B := 3) (d := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd hsol
       (ψ0 := ⟨-8, 3⟩) (Cd := 88)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨30, by norm_num [polyA, rOf, sOf]⟩ ⟨42, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩
  · have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 6) (A := 2) (B := 3) (m := 1) (ℓ := ℓ)
       (by omega) (by decide) (by norm_num) (by decide) (by omega) (by omega)
       (η0 := ⟨8, -1⟩) (ψ0 := ⟨-8, 3⟩)
       (Ψ := ⟨12, 1⟩) (Φ := ⟨-24, -5⟩)
       (C4m := 8) (C8m := 88)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨5, by norm_num [polyA, rOf, sOf]⟩ ⟨2, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩ ⟨0, by norm_num [phi]⟩
       ⟨30, by norm_num [polyA, rOf, sOf]⟩ ⟨42, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩
       (by decide) (by decide)
    have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 6) hζN
    have hy_pm : (QuadElt.mul (rOf 6) (sOf 6) ⟨12, 1⟩
         (powElt (rOf 6) (sOf 6) ⟨-24, -5⟩ ℓ)).y = 1 ∨
       (QuadElt.mul (rOf 6) (sOf 6) ⟨12, 1⟩
         (powElt (rOf 6) (sOf 6) ⟨-24, -5⟩ ℓ)).y = -1 := by
       rcases hunit with rfl | rfl
       · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
       · have hneg : γ.y = -(QuadElt.mul (rOf 6) (sOf 6) ⟨12, 1⟩
             (powElt (rOf 6) (sOf 6) ⟨-24, -5⟩ ℓ)).y := by
           rw [hγ_eq]; dsimp [QuadElt.mul]; ring
         omega
    have hne := h2_pronic_y_ne_pm_one (r := rOf 6) (s := sOf 6) (p := 5) (rad := 5)
       (by norm_num) (by omega) (by omega)
       (Ψ := ⟨12, 1⟩) (Φ := ⟨-24, -5⟩) (Δ := ⟨1893455, 270259⟩)
       rfl (by decide) (by norm_num [QuadElt.mul, rOf, sOf])
       (pronicResCheck_sound (r := rOf 6) (s := sOf 6) (p := 5) (rad := 5) (by omega)
         (by decide) (by decide) (by decide))
       hℓ
    rcases hy_pm with h1 | hm1
    · exact hne.1 h1
    · exact hne.2 hm1

private theorem h2_split_6_2_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((6 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (6 : ℤ) + 1) = 4 * (6 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 6 CA) (hCAc : (2 : ℤ) ∣ CA - root0 6)
    (hCBp : (3 : ℤ) ^ (2 * t) ∣ polyA 6 CB) (hCBc : (3 : ℤ) ∣ CB - root0 6)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 6 x))
    (hB : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 6 CB) (gammaElt 6 x)) : False :=
  h2_split_6_2_core ht hsol (Or.inl (gammaElt_y 6 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 6 x; have hy1 := gammaElt_y 6 x
       rw [show rOf 6 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_6_2_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((6 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (6 : ℤ) + 1) = 4 * (6 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (2 : ℤ) ^ (2 * t) ∣ polyA 6 CA) (hCAc : (2 : ℤ) ∣ CA - root0 6)
    (hCBp : (3 : ℤ) ^ (2 * t) ∣ polyA 6 CB) (hCBc : (3 : ℤ) ∣ CB - root0 6)
    (hA : (2 : ℤ) ^ (2 * t) ∣ phi (conjRoot 6 CA) (gammaElt 6 x))
    (hB : (3 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 6 x)) : False :=
  h2_split_6_2_core ht hsol (γ := QuadElt.conj (rOf 6) (gammaElt 6 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 6 x; have hy1 := gammaElt_y 6 x
       rw [show rOf 6 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 6 - conjRoot 6 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_split_12_3_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((12 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (12 : ℤ) + 1) = 4 * (12 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 12) (sOf 12) γ = ((12 : ℤ) - 1) * (12 : ℤ) ^ (2 * t))
    (hR : ((12 : ℤ) - 1) ∣ phi ((12 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 12 CA) (hCAc : (3 : ℤ) ∣ CA - root0 12)
    (hCBp : (4 : ℤ) ^ (2 * t) ∣ polyA 12 CB) (hCBc : (4 : ℤ) ∣ CB - root0 12)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 12 CB) γ) : False := by
  rcases Nat.even_or_odd t with ⟨k, rfl⟩ | ⟨ℓ, rfl⟩
  · have hgcd : Nat.gcd (8 * (k + k)) 8 ∣ 4 * (k + k) := by
       have : Nat.gcd (8 * (k + k)) 8 = 8 := by
         rw [show 8 * (k + k) = 8 * (2 * k) by omega]; exact Nat.gcd_mul_left_right 8 (2 * k)
       rw [this]; exact ⟨k, by omega⟩
    exact h2_bezout_kill_core (y := 12) (A := 3) (B := 4) (d := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd hsol
       (ψ0 := ⟨-11, 8⟩) (Cd := 4102)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨2564, by norm_num [polyA, rOf, sOf]⟩ ⟨1365, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨5, by norm_num [phi]⟩
  · have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 12) (A := 3) (B := 4) (m := 1) (ℓ := ℓ)
       (by omega) (by decide) (by norm_num) (by decide) (by omega) (by omega)
       (η0 := ⟨23, -2⟩) (ψ0 := ⟨-11, 8⟩)
       (Ψ := ⟨38, 1⟩) (Φ := ⟨-122, -7⟩)
       (C4m := 52) (C8m := 4102)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨34, by norm_num [polyA, rOf, sOf]⟩ ⟨15, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩ ⟨-1, by norm_num [phi]⟩
       ⟨2564, by norm_num [polyA, rOf, sOf]⟩ ⟨1365, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨5, by norm_num [phi]⟩
       (by decide) (by decide)
    have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 12) hζN
    have hy_pm : (QuadElt.mul (rOf 12) (sOf 12) ⟨38, 1⟩
         (powElt (rOf 12) (sOf 12) ⟨-122, -7⟩ ℓ)).y = 1 ∨
       (QuadElt.mul (rOf 12) (sOf 12) ⟨38, 1⟩
         (powElt (rOf 12) (sOf 12) ⟨-122, -7⟩ ℓ)).y = -1 := by
       rcases hunit with rfl | rfl
       · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
       · have hneg : γ.y = -(QuadElt.mul (rOf 12) (sOf 12) ⟨38, 1⟩
             (powElt (rOf 12) (sOf 12) ⟨-122, -7⟩ ℓ)).y := by
           rw [hγ_eq]; dsimp [QuadElt.mul]; ring
         omega
    have hne := h2_pronic_y_ne_pm_one (r := rOf 12) (s := sOf 12) (p := 7) (rad := 21)
       (by norm_num) (by omega) (by omega)
       (Ψ := ⟨38, 1⟩) (Φ := ⟨-122, -7⟩) (Δ := ⟨7904948355059717705867192822823272538608565, 4165968636526382684045387181946025047195385⟩)
       rfl (by decide) (by norm_num [QuadElt.mul, rOf, sOf])
       (pronicResCheck_sound (r := rOf 12) (s := sOf 12) (p := 7) (rad := 21) (by omega)
         (by decide) (by decide) (by decide))
       hℓ
    rcases hy_pm with h1 | hm1
    · exact hne.1 h1
    · exact hne.2 hm1

private theorem h2_split_12_3_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((12 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (12 : ℤ) + 1) = 4 * (12 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 12 CA) (hCAc : (3 : ℤ) ∣ CA - root0 12)
    (hCBp : (4 : ℤ) ^ (2 * t) ∣ polyA 12 CB) (hCBc : (4 : ℤ) ∣ CB - root0 12)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 12 x))
    (hB : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 12 CB) (gammaElt 12 x)) : False :=
  h2_split_12_3_core ht hsol (Or.inl (gammaElt_y 12 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 12 x; have hy1 := gammaElt_y 12 x
       rw [show rOf 12 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_12_3_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((12 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (12 : ℤ) + 1) = 4 * (12 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 12 CA) (hCAc : (3 : ℤ) ∣ CA - root0 12)
    (hCBp : (4 : ℤ) ^ (2 * t) ∣ polyA 12 CB) (hCBc : (4 : ℤ) ∣ CB - root0 12)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 12 CA) (gammaElt 12 x))
    (hB : (4 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 12 x)) : False :=
  h2_split_12_3_core ht hsol (γ := QuadElt.conj (rOf 12) (gammaElt 12 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 12 x; have hy1 := gammaElt_y 12 x
       rw [show rOf 12 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 12 - conjRoot 12 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_split_20_4_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((20 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (20 : ℤ) + 1) = 4 * (20 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 20) (sOf 20) γ = ((20 : ℤ) - 1) * (20 : ℤ) ^ (2 * t))
    (hR : ((20 : ℤ) - 1) ∣ phi ((20 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 20 CA) (hCAc : (4 : ℤ) ∣ CA - root0 20)
    (hCBp : (5 : ℤ) ^ (2 * t) ∣ polyA 20 CB) (hCBc : (5 : ℤ) ∣ CB - root0 20)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 20 CB) γ) : False := by
  rcases Nat.even_or_odd t with ⟨k, rfl⟩ | ⟨ℓ, rfl⟩
  · have hgcd : Nat.gcd (8 * (k + k)) 8 ∣ 4 * (k + k) := by
       have : Nat.gcd (8 * (k + k)) 8 = 8 := by
         rw [show 8 * (k + k) = 8 * (2 * k) by omega]; exact Nat.gcd_mul_left_right 8 (2 * k)
       rw [this]; exact ⟨k, by omega⟩
    exact h2_bezout_kill_core (y := 20) (A := 4) (B := 5) (d := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd hsol
       (ψ0 := ⟨11, 15⟩) (Cd := 48059)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨35242, by norm_num [polyA, rOf, sOf]⟩ ⟨12012, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨11, by norm_num [phi]⟩
  · have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 20) (A := 4) (B := 5) (m := 1) (ℓ := ℓ)
       (by omega) (by decide) (by norm_num) (by decide) (by omega) (by omega)
       (η0 := ⟨49, -3⟩) (ψ0 := ⟨11, 15⟩)
       (Ψ := ⟨85, 1⟩) (Φ := ⟨-365, -9⟩)
       (C4m := 187) (C8m := 48059)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨137, by norm_num [polyA, rOf, sOf]⟩ ⟨44, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩ ⟨-2, by norm_num [phi]⟩
       ⟨35242, by norm_num [polyA, rOf, sOf]⟩ ⟨12012, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨11, by norm_num [phi]⟩
       (by decide) (by decide)
    have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 20) hζN
    have hy_pm : (QuadElt.mul (rOf 20) (sOf 20) ⟨85, 1⟩
         (powElt (rOf 20) (sOf 20) ⟨-365, -9⟩ ℓ)).y = 1 ∨
       (QuadElt.mul (rOf 20) (sOf 20) ⟨85, 1⟩
         (powElt (rOf 20) (sOf 20) ⟨-365, -9⟩ ℓ)).y = -1 := by
       rcases hunit with rfl | rfl
       · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
       · have hneg : γ.y = -(QuadElt.mul (rOf 20) (sOf 20) ⟨85, 1⟩
             (powElt (rOf 20) (sOf 20) ⟨-365, -9⟩ ℓ)).y := by
           rw [hγ_eq]; dsimp [QuadElt.mul]; ring
         omega
    have hne := h2_pronic_y_ne_pm_one (r := rOf 20) (s := sOf 20) (p := 3) (rad := 3)
       (by norm_num) (by omega) (by omega)
       (Ψ := ⟨85, 1⟩) (Φ := ⟨-365, -9⟩) (Δ := ⟨-2521574, -386121⟩)
       rfl (by decide) (by norm_num [QuadElt.mul, rOf, sOf])
       (pronicResCheck_sound (r := rOf 20) (s := sOf 20) (p := 3) (rad := 3) (by omega)
         (by decide) (by decide) (by decide))
       hℓ
    rcases hy_pm with h1 | hm1
    · exact hne.1 h1
    · exact hne.2 hm1

private theorem h2_split_20_4_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((20 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (20 : ℤ) + 1) = 4 * (20 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 20 CA) (hCAc : (4 : ℤ) ∣ CA - root0 20)
    (hCBp : (5 : ℤ) ^ (2 * t) ∣ polyA 20 CB) (hCBc : (5 : ℤ) ∣ CB - root0 20)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 20 x))
    (hB : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 20 CB) (gammaElt 20 x)) : False :=
  h2_split_20_4_core ht hsol (Or.inl (gammaElt_y 20 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 20 x; have hy1 := gammaElt_y 20 x
       rw [show rOf 20 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_20_4_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((20 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (20 : ℤ) + 1) = 4 * (20 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 20 CA) (hCAc : (4 : ℤ) ∣ CA - root0 20)
    (hCBp : (5 : ℤ) ^ (2 * t) ∣ polyA 20 CB) (hCBc : (5 : ℤ) ∣ CB - root0 20)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 20 CA) (gammaElt 20 x))
    (hB : (5 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 20 x)) : False :=
  h2_split_20_4_core ht hsol (γ := QuadElt.conj (rOf 20) (gammaElt 20 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 20 x; have hy1 := gammaElt_y 20 x
       rw [show rOf 20 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 20 - conjRoot 20 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_split_30_5_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 30) (sOf 30) γ = ((30 : ℤ) - 1) * (30 : ℤ) ^ (2 * t))
    (hR : ((30 : ℤ) - 1) ∣ phi ((30 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (5 : ℤ) ∣ CA - root0 30)
    (hCBp : (6 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (6 : ℤ) ∣ CB - root0 30)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (6 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CB) γ) : False := by
  rcases Nat.even_or_odd t with ⟨k, rfl⟩ | ⟨ℓ, rfl⟩
  · have hgcd : Nat.gcd (8 * (k + k)) 8 ∣ 4 * (k + k) := by
       have : Nat.gcd (8 * (k + k)) 8 = 8 := by
         rw [show 8 * (k + k) = 8 * (2 * k) by omega]; exact Nat.gcd_mul_left_right 8 (2 * k)
       rw [this]; exact ⟨k, by omega⟩
    exact h2_bezout_kill_core (y := 30) (A := 5) (B := 6) (d := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd hsol
       (ψ0 := ⟨91, 24⟩) (Cd := 309241)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨244812, by norm_num [polyA, rOf, sOf]⟩ ⟨61845, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨19, by norm_num [phi]⟩
  · have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 30) (A := 5) (B := 6) (m := 1) (ℓ := ℓ)
       (by omega) (by decide) (by norm_num) (by decide) (by omega) (by omega)
       (η0 := ⟨89, -4⟩) (ψ0 := ⟨91, 24⟩)
       (Ψ := ⟨159, 1⟩) (Φ := ⟨-849, -11⟩)
       (C4m := 491) (C8m := 309241)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨386, by norm_num [polyA, rOf, sOf]⟩ ⟨95, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩ ⟨-3, by norm_num [phi]⟩
       ⟨244812, by norm_num [polyA, rOf, sOf]⟩ ⟨61845, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨19, by norm_num [phi]⟩
       (by decide) (by decide)
    have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 30) hζN
    have hy_pm : (QuadElt.mul (rOf 30) (sOf 30) ⟨159, 1⟩
         (powElt (rOf 30) (sOf 30) ⟨-849, -11⟩ ℓ)).y = 1 ∨
       (QuadElt.mul (rOf 30) (sOf 30) ⟨159, 1⟩
         (powElt (rOf 30) (sOf 30) ⟨-849, -11⟩ ℓ)).y = -1 := by
       rcases hunit with rfl | rfl
       · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
       · have hneg : γ.y = -(QuadElt.mul (rOf 30) (sOf 30) ⟨159, 1⟩
             (powElt (rOf 30) (sOf 30) ⟨-849, -11⟩ ℓ)).y := by
           rw [hγ_eq]; dsimp [QuadElt.mul]; ring
         omega
    have hne := h2_pronic_y_ne_pm_one (r := rOf 30) (s := sOf 30) (p := 11) (rad := 55)
       (by norm_num) (by omega) (by omega)
       (Ψ := ⟨159, 1⟩) (Φ := ⟨-849, -11⟩) (Δ := ⟨-7532951386451659803684947370707769295905062668131608560400055312547248955350597809148492404548425682737664240315986538686281551487178578187805583451915455471290, 939776842676929593644603725091677058285523797817620326803898365878991749602614219219269041146107471310731852162903177223198416452456178749110738002913018851749⟩)
       rfl (by decide) (by norm_num [QuadElt.mul, rOf, sOf])
       (pronicResCheck_sound (r := rOf 30) (s := sOf 30) (p := 11) (rad := 55) (by omega)
         (by decide) (by decide) (by decide))
       hℓ
    rcases hy_pm with h1 | hm1
    · exact hne.1 h1
    · exact hne.2 hm1

private theorem h2_split_30_5_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (5 : ℤ) ∣ CA - root0 30)
    (hCBp : (6 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (6 : ℤ) ∣ CB - root0 30)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 30 x))
    (hB : (6 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CB) (gammaElt 30 x)) : False :=
  h2_split_30_5_core ht hsol (Or.inl (gammaElt_y 30 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 30 x; have hy1 := gammaElt_y 30 x
       rw [show rOf 30 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_30_5_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((30 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (30 : ℤ) + 1) = 4 * (30 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 30 CA) (hCAc : (5 : ℤ) ∣ CA - root0 30)
    (hCBp : (6 : ℤ) ^ (2 * t) ∣ polyA 30 CB) (hCBc : (6 : ℤ) ∣ CB - root0 30)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 30 CA) (gammaElt 30 x))
    (hB : (6 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 30 x)) : False :=
  h2_split_30_5_core ht hsol (γ := QuadElt.conj (rOf 30) (gammaElt 30 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 30 x; have hy1 := gammaElt_y 30 x
       rw [show rOf 30 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 30 - conjRoot 30 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_split_42_7_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 42) (sOf 42) γ = ((42 : ℤ) - 1) * (42 : ℤ) ^ (2 * t))
    (hR : ((42 : ℤ) - 1) ∣ phi ((42 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (7 : ℤ) ∣ CA - root0 42)
    (hCBp : (6 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (6 : ℤ) ∣ CB - root0 42)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (6 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CB) γ) : False := by
  rcases Nat.even_or_odd t with ⟨k, rfl⟩ | ⟨ℓ, rfl⟩
  · have hgcd : Nat.gcd (8 * (k + k)) 8 ∣ 4 * (k + k) := by
       have : Nat.gcd (8 * (k + k)) 8 = 8 := by
         rw [show 8 * (k + k) = 8 * (2 * k) by omega]; exact Nat.gcd_mul_left_right 8 (2 * k)
       rw [this]; exact ⟨k, by omega⟩
    exact h2_bezout_kill_core (y := 42) (A := 7) (B := 6) (d := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd hsol
       (ψ0 := ⟨1639, 48⟩) (Cd := 840666)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨122592, by norm_num [polyA, rOf, sOf]⟩ ⟨120092, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨7, by norm_num [phi]⟩
  · have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 42) (A := 7) (B := 6) (m := 1) (ℓ := ℓ)
       (by omega) (by decide) (by norm_num) (by decide) (by omega) (by omega)
       (η0 := ⟨-127, 8⟩) (ψ0 := ⟨1639, 48⟩)
       (Ψ := ⟨-267, 1⟩) (Φ := ⟨-1707, 13⟩)
       (C4m := 316) (C8m := 840666)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨42, by norm_num [polyA, rOf, sOf]⟩ ⟨42, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩ ⟨1, by norm_num [phi]⟩
       ⟨122592, by norm_num [polyA, rOf, sOf]⟩ ⟨120092, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨7, by norm_num [phi]⟩
       (by decide) (by decide)
    have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 42) hζN
    have hy_pm : (QuadElt.mul (rOf 42) (sOf 42) ⟨-267, 1⟩
         (powElt (rOf 42) (sOf 42) ⟨-1707, 13⟩ ℓ)).y = 1 ∨
       (QuadElt.mul (rOf 42) (sOf 42) ⟨-267, 1⟩
         (powElt (rOf 42) (sOf 42) ⟨-1707, 13⟩ ℓ)).y = -1 := by
       rcases hunit with rfl | rfl
       · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
       · have hneg : γ.y = -(QuadElt.mul (rOf 42) (sOf 42) ⟨-267, 1⟩
             (powElt (rOf 42) (sOf 42) ⟨-1707, 13⟩ ℓ)).y := by
           rw [hγ_eq]; dsimp [QuadElt.mul]; ring
         omega
    have hne := h2_pronic_y_ne_pm_one (r := rOf 42) (s := sOf 42) (p := 13) (rad := 39)
       (by norm_num) (by omega) (by omega)
       (Ψ := ⟨-267, 1⟩) (Φ := ⟨-1707, 13⟩) (Δ := ⟨11932754488466371641404562626807187313531677088287228022621244463175541902069120981746782626291140715390817921488730859618020, -591167860175067854481898565340202325473881543334020499264886802674541175396045928492735556372302640686922309796926319453595⟩)
       rfl (by decide) (by norm_num [QuadElt.mul, rOf, sOf])
       (pronicResCheck_sound (r := rOf 42) (s := sOf 42) (p := 13) (rad := 39) (by omega)
         (by decide) (by decide) (by decide))
       hℓ
    rcases hy_pm with h1 | hm1
    · exact hne.1 h1
    · exact hne.2 hm1

private theorem h2_split_42_7_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (7 : ℤ) ∣ CA - root0 42)
    (hCBp : (6 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (6 : ℤ) ∣ CB - root0 42)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 42 x))
    (hB : (6 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CB) (gammaElt 42 x)) : False :=
  h2_split_42_7_core ht hsol (Or.inl (gammaElt_y 42 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 42 x; have hy1 := gammaElt_y 42 x
       rw [show rOf 42 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_42_7_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((42 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (42 : ℤ) + 1) = 4 * (42 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 42 CA) (hCAc : (7 : ℤ) ∣ CA - root0 42)
    (hCBp : (6 : ℤ) ^ (2 * t) ∣ polyA 42 CB) (hCBc : (6 : ℤ) ∣ CB - root0 42)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi (conjRoot 42 CA) (gammaElt 42 x))
    (hB : (6 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 42 x)) : False :=
  h2_split_42_7_core ht hsol (γ := QuadElt.conj (rOf 42) (gammaElt 42 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 42 x; have hy1 := gammaElt_y 42 x
       rw [show rOf 42 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 42 - conjRoot 42 CB = CB by dsimp [conjRoot]; ring]; exact hB) 
private theorem h2_split_56_7_core {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((56 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (56 : ℤ) + 1) = 4 * (56 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 56) (sOf 56) γ = ((56 : ℤ) - 1) * (56 : ℤ) ^ (2 * t))
    (hR : ((56 : ℤ) - 1) ∣ phi ((56 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 56 CA) (hCAc : (7 : ℤ) ∣ CA - root0 56)
    (hCBp : (8 : ℤ) ^ (2 * t) ∣ polyA 56 CB) (hCBc : (8 : ℤ) ∣ CB - root0 56)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (8 : ℤ) ^ (2 * t) ∣ phi (conjRoot 56 CB) γ) : False := by
  rcases Nat.even_or_odd t with ⟨k, rfl⟩ | ⟨ℓ, rfl⟩
  · have hgcd : Nat.gcd (8 * (k + k)) 8 ∣ 4 * (k + k) := by
       have : Nat.gcd (8 * (k + k)) 8 = 8 := by
         rw [show 8 * (k + k) = 8 * (2 * k) by omega]; exact Nat.gcd_mul_left_right 8 (2 * k)
       rw [this]; exact ⟨k, by omega⟩
    exact h2_bezout_kill_core (y := 56) (A := 7) (B := 8) (d := 8)
       (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd hsol
       (ψ0 := ⟨617, 48⟩) (Cd := 4924088)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨4205980, by norm_num [polyA, rOf, sOf]⟩ ⟨703437, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨41, by norm_num [phi]⟩
  · have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 56) (A := 7) (B := 8) (m := 1) (ℓ := ℓ)
       (by omega) (by decide) (by norm_num) (by decide) (by omega) (by omega)
       (η0 := ⟨223, -6⟩) (ψ0 := ⟨617, 48⟩)
       (Ψ := ⟨412, 1⟩) (Φ := ⟨-3044, -15⟩)
       (C4m := 2038) (C8m := 4924088)
       hN hR hCAp hCAc hCBp hCBc hA hB
       ⟨1730, by norm_num [polyA, rOf, sOf]⟩ ⟨287, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨1, by norm_num [phi]⟩ ⟨-5, by norm_num [phi]⟩
       ⟨4205980, by norm_num [polyA, rOf, sOf]⟩ ⟨703437, by norm_num [root0]⟩
       (by norm_num [QuadElt.norm, rOf, sOf]) ⟨41, by norm_num [phi]⟩
       (by decide) (by decide)
    have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := norm_one_unit (by omega : 3 ≤ 56) hζN
    have hy_pm : (QuadElt.mul (rOf 56) (sOf 56) ⟨412, 1⟩
         (powElt (rOf 56) (sOf 56) ⟨-3044, -15⟩ ℓ)).y = 1 ∨
       (QuadElt.mul (rOf 56) (sOf 56) ⟨412, 1⟩
         (powElt (rOf 56) (sOf 56) ⟨-3044, -15⟩ ℓ)).y = -1 := by
       rcases hunit with rfl | rfl
       · rw [QuadElt.mul_one_left] at hγ_eq; rwa [← hγ_eq]
       · have hneg : γ.y = -(QuadElt.mul (rOf 56) (sOf 56) ⟨412, 1⟩
             (powElt (rOf 56) (sOf 56) ⟨-3044, -15⟩ ℓ)).y := by
           rw [hγ_eq]; dsimp [QuadElt.mul]; ring
         omega
    have hne := h2_pronic_y_ne_pm_one (r := rOf 56) (s := sOf 56) (p := 5) (rad := 5)
       (by norm_num) (by omega) (by omega)
       (Ψ := ⟨412, 1⟩) (Φ := ⟨-3044, -15⟩) (Δ := ⟨-4692199661988909, -231073387140423⟩)
       rfl (by decide) (by norm_num [QuadElt.mul, rOf, sOf])
       (pronicResCheck_sound (r := rOf 56) (s := sOf 56) (p := 5) (rad := 5) (by omega)
         (by decide) (by decide) (by decide))
       hℓ
    rcases hy_pm with h1 | hm1
    · exact hne.1 h1
    · exact hne.2 hm1

private theorem h2_split_56_7_pos {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((56 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (56 : ℤ) + 1) = 4 * (56 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 56 CA) (hCAc : (7 : ℤ) ∣ CA - root0 56)
    (hCBp : (8 : ℤ) ^ (2 * t) ∣ polyA 56 CB) (hCBc : (8 : ℤ) ∣ CB - root0 56)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 56 x))
    (hB : (8 : ℤ) ^ (2 * t) ∣ phi (conjRoot 56 CB) (gammaElt 56 x)) : False :=
  h2_split_56_7_core ht hsol (Or.inl (gammaElt_y 56 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 56 x; have hy1 := gammaElt_y 56 x
       rw [show rOf 56 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

private theorem h2_split_56_7_neg {x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((56 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (56 : ℤ) + 1) = 4 * (56 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 56 CA) (hCAc : (7 : ℤ) ∣ CA - root0 56)
    (hCBp : (8 : ℤ) ^ (2 * t) ∣ polyA 56 CB) (hCBc : (8 : ℤ) ∣ CB - root0 56)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi (conjRoot 56 CA) (gammaElt 56 x))
    (hB : (8 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 56 x)) : False :=
  h2_split_56_7_core ht hsol (γ := QuadElt.conj (rOf 56) (gammaElt 56 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 56 x; have hy1 := gammaElt_y 56 x
       rw [show rOf 56 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 56 - conjRoot 56 CB = CB by dsimp [conjRoot]; ring]; exact hB) 

/-- **Complete H2 Track B Closure (`2 ≤ y ≤ 60`, all even `n = 2t ≥
4`)**:
    `x^2 + x + 1 = repunit y (2 * t)` has NO solutions for any `2 ≤ y ≤ 60` and `t ≥ 2`. -/
theorem h2_trackB_closed {x y t : ℕ} (hy2 : 2 ≤ y) (hy60 : y ≤ 60) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  have heven := h2_even_y hy2 hsol
  have hmod3 := h2_not_mod_three_eq_one hy2 hsol
  have hq := h2_quad_eq hy2 hsol
  have hy_cases : y = 2 ∨ y = 6 ∨ y = 8 ∨ y = 12 ∨ y = 14 ∨ y = 18 ∨ y = 20 ∨ y = 24 ∨
       y = 26 ∨ y = 30 ∨ y = 32 ∨ y = 36 ∨ y = 38 ∨ y = 42 ∨ y = 44 ∨ y = 48 ∨
       y = 50 ∨ y = 54 ∨ y = 56 ∨ y = 60 := by
    obtain ⟨k, rfl⟩ := heven; omega
  rcases hy_cases with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
       rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact h2_prime_power_impossible (p := 2) (e := 1) (by omega) ht (by norm_num) (by omega) (by norm_num) hq
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_6_2_pos ht hq) (h2_split_6_2_neg ht hq)
  · exact h2_prime_power_impossible (p := 2) (e := 3) (by omega) ht (by norm_num) (by omega) (by norm_num) hq
  · exact h2_split_two_primes (p1 := 3) (e1 := 1) (p2 := 2) (e2 := 2) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_12_3_pos ht hq) (h2_split_12_3_neg ht hq)
  · exact h2_bad_prime_dvd_succ (p := 5) (by omega) (by norm_num) (by norm_num) (by norm_num) (by decide) hsol
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 2) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_18_2_pos ht hq) (h2_split_18_2_neg ht hq)
  · exact h2_split_two_primes (p1 := 2) (e1 := 2) (p2 := 5) (e2 := 1) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_20_4_pos ht hq) (h2_split_20_4_neg ht hq)
  · exact h2_split_two_primes (p1 := 3) (e1 := 1) (p2 := 2) (e2 := 3) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_24_3_pos ht hq) (h2_split_24_3_neg ht hq)
  · have hodd_t := h2_odd_t_of_mod_three_eq_two (by omega) (by norm_num) hsol
    exact h2_nine_not_dvd_factor (by omega) hsol
       (dvd_trans (by decide : 9 ∣ 26 + 1) (by
         obtain ⟨k, rfl⟩ := hodd_t
         have : ∀ n : ℕ, 26 + 1 ∣ 26 ^ (2 * n + 1) + 1 := by
           intro n; induction n with
           | zero => simp
           | succ n ih =>
             have hadd : 26 ^ (2 * (n + 1) + 1) + 1 + (26 ^ 2 - 1) = 26 ^ 2 * (26 ^ (2 * n + 1) + 1) := by
               rw [show 2 * (n + 1) + 1 = 2 + (2 * n + 1) by omega, pow_add]; omega
             exact (Nat.dvd_add_left (by decide : 27 ∣ 26 ^ 2 - 1)).mp
               (hadd ▸ dvd_mul_of_dvd_right ih _)
         exact this k))
  · exact h2_split_three_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1) (p3 := 5) (e3 := 1)
       (by omega) ht (by norm_num) (by norm_num) (by norm_num)
       (by omega) (by omega) (by omega) (by decide) (by decide) (by decide) (by norm_num) hq
       (h2_split_30_2_pos ht hq) (h2_split_30_2_neg ht hq)
       (h2_split_30_3_pos ht hq) (h2_split_30_3_neg ht hq)
       (h2_split_30_5_pos ht hq) (h2_split_30_5_neg ht hq)
  · exact h2_prime_power_impossible (p := 2) (e := 5) (by omega) ht (by norm_num) (by omega) (by norm_num) hq
  · exact h2_split_two_primes (p1 := 2) (e1 := 2) (p2 := 3) (e2 := 2) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_36_4_pos ht hq) (h2_split_36_4_neg ht hq)
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 19) (e2 := 1) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_38_2_pos ht hq) (h2_split_38_2_neg ht hq)
  · exact h2_split_three_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 1) (p3 := 7) (e3 := 1)
       (by omega) ht (by norm_num) (by norm_num) (by norm_num)
       (by omega) (by omega) (by omega) (by decide) (by decide) (by decide) (by norm_num) hq
       (h2_split_42_2_pos ht hq) (h2_split_42_2_neg ht hq)
       (h2_split_42_3_pos ht hq) (h2_split_42_3_neg ht hq)
       (h2_split_42_7_pos ht hq) (h2_split_42_7_neg ht hq)
  · exact h2_bad_prime_dvd_succ (p := 5) (by omega) (by norm_num) (by norm_num) (by norm_num) (by decide) hsol
  · exact h2_split_two_primes (p1 := 3) (e1 := 1) (p2 := 2) (e2 := 4) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_48_3_pos ht hq) (h2_split_48_3_neg ht hq)
  · exact h2_bad_prime_dvd_succ (p := 17) (by omega) (by norm_num) (by norm_num) (by norm_num) (by decide) hsol
  · exact h2_split_two_primes (p1 := 2) (e1 := 1) (p2 := 3) (e2 := 3) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_54_2_pos ht hq) (h2_split_54_2_neg ht hq)
  · exact h2_split_two_primes (p1 := 7) (e1 := 1) (p2 := 2) (e2 := 3) (by omega) ht
       (by norm_num) (by norm_num) (by omega) (by omega) (by decide) (by norm_num) hq
       (h2_split_56_7_pos ht hq) (h2_split_56_7_neg ht hq)
  · exact h2_split_three_primes (p1 := 2) (e1 := 2) (p2 := 3) (e2 := 1) (p3 := 5) (e3 := 1)
       (by omega) ht (by norm_num) (by norm_num) (by norm_num)
       (by omega) (by omega) (by omega) (by decide) (by decide) (by decide) (by norm_num) hq
       (h2_split_60_4_pos ht hq) (h2_split_60_4_neg ht hq)
       (h2_split_60_3_pos ht hq) (h2_split_60_3_neg ht hq)
       (h2_split_60_5_pos ht hq) (h2_split_60_5_neg ht hq)

#print axioms h2_trackB_closed

end GoormaghtighH2TrackBClosed 