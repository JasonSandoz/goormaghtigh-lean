-- lane129_3_delta.lean -- C13 delta_class consumption: fPole piece.
-- H2 OPEN, closes = 0, delta_paid = t9 only, promotions = 0.
-- Lean UNCHECKED (no local Lean / commit / dispatch in this lane).
--
-- State: lane128_3 gave the C13 r4 field shape with gamma
-- eliminated, remaining aPin / r1 / arch / fPole, where
--   fPole : 4 * poleIntegral / (cert.d : R)
--             = (poleTerm cert.M cert.g cert.stepH cert.d : R),
--   poleTerm M g h d = 2 * h * (sum g)^2 / (d * R0 M g),
-- certC13sub scalars M = 195, g = plateau 65, stepH = 1/2,
-- d = 512.  lane128_5/128_7 own gamma/arch; not duplicated.
-- BDF08 journal waiver-vs-fetch NOT decided (Jason's).
--
-- This shard advances fPole only.  Mathematics: fStep is the
-- piecewise-linear interpolation of fRat k = autocorr k / R0,
-- so on [k*h, (k+1)*h) it is affine (fStep_eq_affine_on_piece),
-- it vanishes for x >= M*h (fStep_eq_zero_of_ge), and its
-- trapezoid sum is exact:
--   sum_{k<195} (autocorr k + autocorr (k+1)) = (sum g)^2
--     = 72505225            (trapNat_c13, kernel decide)
-- hence h * sum_{k<195} (fRat k + fRat (k+1)) / 2
--     = (1/2) * 72505225 / (2 * 461955) = 1115465 / 28428,
-- and 4/512 times that is 1115465 / 3638784 = poleTerm C13
-- (matches lane128_3 pole = 0.306548836...).
-- fPole_c13_of_integral_eq therefore discharges the fPole
-- shape from the SINGLE remaining analytic identity
--   poleIntegral = integral over Ioi 0 of fStep C13,
-- i.e. modulo (i) the identification poleIntegral =
-- int fAnalytic and fAnalytic = fStep (F2, owed) and
-- (ii) integral assembly from the affine pieces + tail zero
-- proved pointwise here (195 affine pieces, endpoints null).
-- Nothing here proves aPin, r1, arch, m1, l5, fDom or
-- witnessData; delta_paid does not move.
-- Definitions autocorr / R0 / fRat / fStep / poleTerm are
-- copied verbatim in shape from drafts/PoitouBDDFCert.lean
-- (as inlined in lane128_3_delta.lean); drafts are not
-- importable in a slot, so identification at assembly is by
-- shape.  No repo dependencies.
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Interval
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

open MeasureTheory

namespace Lane129DeltaC13

/-- Discrete unnormalized autocorrelation, lane120 shape. -/
def autocorr (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℕ :=
  ∑ i : Fin M, if h : i.val + k < M then g i * g ⟨i.val + k, h⟩ else 0

/-- Energy term R_0, lane120 shape. -/
def R0 (M : ℕ) (g : Fin M → ℕ) : ℕ :=
  ∑ i : Fin M, g i * g i

/-- Normalized discrete autocorrelation, lane120 shape. -/
def fRat (M : ℕ) (g : Fin M → ℕ) (k : ℕ) : ℚ :=
  (autocorr M g k : ℚ) / (R0 M g : ℚ)

/-- Piecewise-linear interpolation, lane120 shape. -/
noncomputable def fStep (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (x : ℝ) : ℝ :=
  let t : ℝ := max 0 x / (h : ℝ)
  let k : ℕ := Nat.floor t
  let theta : ℝ := t - (k : ℝ)
  (1 - theta) * (fRat M g k : ℝ) + theta * (fRat M g (k + 1) : ℝ)

/-- Exact closed-form pole term, lane120 shape. -/
def poleTerm (M : ℕ) (g : Fin M → ℕ) (h : ℚ) (d : ℕ) : ℚ :=
  (2 * h * ((∑ i : Fin M, g i : ℕ) : ℚ) ^ 2) / ((d : ℚ) * (R0 M g : ℚ))

/-- Autocorrelation vanishes at and beyond the support. -/
theorem autocorr_eq_zero_of_le (M : ℕ) (g : Fin M → ℕ) {k : ℕ}
    (hk : M ≤ k) : autocorr M g k = 0 := by
  unfold autocorr
  apply Finset.sum_eq_zero
  intro i _
  have hnot : ¬ i.val + k < M := by omega
  simp [hnot]

/-- On the k-th piece [k*h, (k+1)*h), fStep is the affine
    interpolation between fRat k and fRat (k+1).  This is
    the pointwise input for the trapezoid integral assembly;
    the right endpoint is excluded (a null set per piece). -/
theorem fStep_eq_affine_on_piece (M : ℕ) (g : Fin M → ℕ) {h : ℚ}
    (hh : 0 < h) (k : ℕ) {x : ℝ}
    (hlo : (k : ℝ) * (h : ℝ) ≤ x)
    (hhi : x < ((k : ℝ) + 1) * (h : ℝ)) :
    fStep M g h x =
      (1 - (x / (h : ℝ) - (k : ℝ))) * (fRat M g k : ℝ)
        + (x / (h : ℝ) - (k : ℝ)) * (fRat M g (k + 1) : ℝ) := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  have hx0 : 0 ≤ x :=
    le_trans (mul_nonneg (Nat.cast_nonneg k) (le_of_lt hhR)) hlo
  have hfloor : Nat.floor (x / (h : ℝ)) = k := by
    rw [Nat.floor_eq_iff (Nat.cast_nonneg k)]
    constructor
    · rw [le_div_iff₀ hhR]
      calc (k : ℝ) * (h : ℝ) ≤ x := hlo
    · rw [div_lt_iff₀ hhR]
      calc x < ((k : ℝ) + 1) * (h : ℝ) := hhi
  show (1 - (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)
    + (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)
    = _
  rw [max_eq_right hx0, hfloor]

/-- fStep vanishes at and beyond M*h (tail for the integral
    assembly over Ioi 0). -/
theorem fStep_eq_zero_of_ge (M : ℕ) (g : Fin M → ℕ) {h : ℚ}
    (hh : 0 < h) {x : ℝ} (hx : (M : ℝ) * (h : ℝ) ≤ x) :
    fStep M g h x = 0 := by
  have hhR : (0 : ℝ) < (h : ℝ) := by exact_mod_cast hh
  have hx0 : 0 ≤ x :=
    le_trans (mul_nonneg (Nat.cast_nonneg M) (le_of_lt hhR)) hx
  have htM : (M : ℝ) ≤ x / (h : ℝ) := by
    rw [le_div_iff₀ hhR]
    exact hx
  have hkM : M ≤ Nat.floor (x / (h : ℝ)) := Nat.le_floor htM
  have hf1 : fRat M g (Nat.floor (x / (h : ℝ))) = 0 := by
    unfold fRat
    rw [autocorr_eq_zero_of_le M g hkM]
    simp
  have hf2 : fRat M g (Nat.floor (x / (h : ℝ)) + 1) = 0 := by
    unfold fRat
    rw [autocorr_eq_zero_of_le M g
      (le_trans hkM (Nat.le_succ _))]
    simp
  show (1 - (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ)))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ))) : ℝ)
    + (max 0 x / (h : ℝ)
        - (Nat.floor (max 0 x / (h : ℝ)) : ℝ))
      * (fRat M g (Nat.floor (max 0 x / (h : ℝ)) + 1) : ℝ)
    = 0
  rw [max_eq_right hx0, hf1, hf2]
  simp

/-- Generic pole algebra: if poleIntegral is the trapezoid
    value h * (sum g)^2 / (2 * R0), the fPole shape holds.
    Pure field algebra; R0 and d nonzero are the only side
    conditions. -/
theorem fPole_of_poleIntegral_eq (M : ℕ) (g : Fin M → ℕ)
    (h : ℚ) (d : ℕ) (poleIntegral : ℝ)
    (hR0 : R0 M g ≠ 0) (hd : d ≠ 0)
    (hInt : poleIntegral =
      (h : ℝ) * ((∑ i : Fin M, g i : ℕ) : ℝ) ^ 2
        / (2 * (R0 M g : ℝ))) :
    4 * poleIntegral / (d : ℝ) = (poleTerm M g h d : ℝ) := by
  rw [hInt]
  unfold poleTerm
  push_cast
  field_simp
  ring

/-! === C13 scalars: M = 195, plateau 65, h = 1/2, d = 512 === -/

/-- C13 plateau weights, certC13sub shape. -/
def gC13 : Fin 195 → ℕ :=
  fun i => min (i.val + 1) (min (195 - i.val) 65)

theorem sum_gC13 : (∑ i : Fin 195, gC13 i) = 8515 := by
  decide +kernel

theorem R0_gC13 : R0 195 gC13 = 461955 := by
  decide +kernel

/-- Exact trapezoid numerator identity at C13:
    sum_{k<195} (autocorr k + autocorr (k+1)) = (sum g)^2.
    (In general this is R0 + 2 * sum_{k>=1} autocorr k with
    autocorr 195 = 0; here it is kernel-decided at the
    concrete plateau, 196 autocorrelation sums.) -/
theorem trapNat_c13 :
    (∑ k ∈ Finset.range 195,
      (autocorr 195 gC13 k + autocorr 195 gC13 (k + 1)))
      = 72505225 := by
  decide +kernel

theorem sum_gC13_sq : (∑ i : Fin 195, gC13 i) ^ 2 = 72505225 := by
  rw [sum_gC13]
  norm_num

/-- Trapezoid value of the C13 fStep integral, exact:
    (1/2) * sum_{k<195} (fRat k + fRat (k+1)) / 2
      = 1115465 / 28428. -/
theorem trapValue_c13 :
    (1 / 2 : ℚ) * (∑ k ∈ Finset.range 195,
        (fRat 195 gC13 k + fRat 195 gC13 (k + 1)) / 2)
      = 1115465 / 28428 := by
  have hterm : ∀ k ∈ Finset.range 195,
      (fRat 195 gC13 k + fRat 195 gC13 (k + 1)) / 2
        = ((autocorr 195 gC13 k
            + autocorr 195 gC13 (k + 1) : ℕ) : ℚ)
          / (2 * 461955) := by
    intro k _
    unfold fRat
    rw [R0_gC13]
    push_cast
    ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_div,
    ← Nat.cast_sum, trapNat_c13]
  norm_num

/-- C13 pole term, exact: poleTerm 195 gC13 (1/2) 512
    = 1115465 / 3638784 = 0.306548836... (lane128_3). -/
theorem poleTerm_c13 :
    poleTerm 195 gC13 (1 / 2) 512 = 1115465 / 3638784 := by
  unfold poleTerm
  rw [sum_gC13, R0_gC13]
  norm_num

/-- fPole at C13 from the single remaining analytic identity:
    poleIntegral equals the Ioi-0 integral of fStep C13 AND
    that integral equals its trapezoid value.  The two
    hypotheses are kept separate and named: hIdent is the
    F2/poleIntegral identification (owed), hAssembly is the
    measure-theoretic assembly from fStep_eq_affine_on_piece
    + fStep_eq_zero_of_ge + trapValue_c13 (owed, standard:
    195 affine pieces on [0, 195/2), tail zero, endpoints
    null).  Everything else in fPole is discharged here. -/
theorem fPole_c13_of_integral_eq (poleIntegral : ℝ)
    (hIdent : poleIntegral =
      ∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
    (hAssembly :
      (∫ x in Set.Ioi (0 : ℝ), fStep 195 gC13 (1 / 2) x)
        = 1115465 / 28428) :
    4 * poleIntegral / ((512 : ℕ) : ℝ)
      = (poleTerm 195 gC13 (1 / 2) 512 : ℝ) := by
  rw [hIdent, hAssembly, poleTerm_c13]
  norm_num

/-- Same conclusion with the trapezoid hypothesis in the
    generic shape consumed by fPole_of_poleIntegral_eq, for
    assembly wiring against lane128_3's hfPole binder
    (certC13sub.d = 512, .M = 195, .g = gC13, .stepH = 1/2
    by rfl at the cert literal). -/
theorem fPole_c13_of_trap (poleIntegral : ℝ)
    (hInt : poleIntegral =
      ((1 / 2 : ℚ) : ℝ) * ((∑ i : Fin 195, gC13 i : ℕ) : ℝ) ^ 2
        / (2 * (R0 195 gC13 : ℝ))) :
    4 * poleIntegral / ((512 : ℕ) : ℝ)
      = (poleTerm 195 gC13 (1 / 2) 512 : ℝ) :=
  fPole_of_poleIntegral_eq 195 gC13 (1 / 2) 512 poleIntegral
    (by rw [R0_gC13]; norm_num) (by norm_num) hInt

end Lane129DeltaC13

#print axioms Lane129DeltaC13.autocorr_eq_zero_of_le
#print axioms Lane129DeltaC13.fStep_eq_affine_on_piece
#print axioms Lane129DeltaC13.fStep_eq_zero_of_ge
#print axioms Lane129DeltaC13.fPole_of_poleIntegral_eq
#print axioms Lane129DeltaC13.sum_gC13
#print axioms Lane129DeltaC13.R0_gC13
#print axioms Lane129DeltaC13.trapNat_c13
#print axioms Lane129DeltaC13.trapValue_c13
#print axioms Lane129DeltaC13.poleTerm_c13
#print axioms Lane129DeltaC13.fPole_c13_of_integral_eq
#print axioms Lane129DeltaC13.fPole_c13_of_trap
