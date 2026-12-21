-- GateCert3: S-centred Coleman p=3 gate, Branch B t in {7,13,19}.
-- shape/vanishes are labelled theory (series + Wall 1 annihilator);
-- finite gate/margin/root checks and assembly are proved here.
-- Nothing closes C7/C13/C19 until shape+vanishes are discharged
-- with true-Ann provenance. Credit: Gemini (Google) Neon High.
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.BigOperators.Group.Finset.Basic

namespace GoormaghtighH2ColemanGate

def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

structure CurveSol (t : ℕ) where
  x : ℕ
  y : ℕ
  ht : t = 7 ∨ t = 13 ∨ t = 19
  hy : 2000 < y
  hmod : y % 36 = 20
  heq : x ^ 2 + x + 1 = repunit y (2 * t)

def evalCoeffs : List ℤ → ℤ → ℤ
  | [], _ => 0
  | c :: cs, v => c + v * evalCoeffs cs v

structure GateCert3 (t g : ℕ) (gateValue : CurveSol t → ℤ) where
  row : List ℤ
  row_length : row.length = g
  genus_eq : g + 1 = t
  gate : ¬ 3 ∣ evalCoeffs row 2
  shape : ∀ s : CurveSol t, ∃ K : ℤ,
    gateValue s = (2 * (s.x : ℤ) + 1)
      * (2 * evalCoeffs row 2 + 3 * K)
  vanishes : ∀ s : CurveSol t, gateValue s = 0

theorem gate_factor_ne_zero {A K : ℤ} (hA : ¬ 3 ∣ A) :
    2 * A + 3 * K ≠ 0 := by
  intro hzero
  apply hA
  omega

theorem no_curve_sol_of_gate3 {t g : ℕ}
    {gateValue : CurveSol t → ℤ}
    (cert : GateCert3 t g gateValue) (s : CurveSol t) :
    False := by
  obtain ⟨K, hshape⟩ := cert.shape s
  have hvanish := cert.vanishes s
  rw [hshape] at hvanish
  rcases mul_eq_zero.mp hvanish with hW | hfactor
  · have hx : (0 : ℤ) ≤ (s.x : ℤ) := Int.natCast_nonneg s.x
    omega
  · exact gate_factor_ne_zero cert.gate hfactor

theorem no_curve_sol_gate_t7 {gateValue : CurveSol 7 → ℤ}
    (cert : GateCert3 7 6 gateValue) (s : CurveSol 7) :
    False := no_curve_sol_of_gate3 cert s

theorem no_curve_sol_gate_t13 {gateValue : CurveSol 13 → ℤ}
    (cert : GateCert3 13 12 gateValue) (s : CurveSol 13) :
    False := no_curve_sol_of_gate3 cert s

theorem no_curve_sol_gate_t19 {gateValue : CurveSol 19 → ℤ}
    (cert : GateCert3 19 18 gateValue) (s : CurveSol 19) :
    False := no_curve_sol_of_gate3 cert s

def gAtTwo (t : ℕ) : ℤ := 4 * (repunit 2 (2 * t) : ℤ) - 3

def gDerivAtTwo (t : ℕ) : ℕ :=
  ∑ i ∈ Finset.range (2 * t), 4 * i * 2 ^ (i - 1)

theorem gate_root_t7 :
    gAtTwo 7 % 3 = 0 ∧ gDerivAtTwo 7 % 3 = 1 := by
  decide +kernel

theorem gate_root_t13 :
    gAtTwo 13 % 3 = 0 ∧ gDerivAtTwo 13 % 3 = 1 := by
  decide +kernel

theorem gate_root_t19 :
    gAtTwo 19 % 3 = 0 ∧ gDerivAtTwo 19 % 3 = 1 := by
  decide +kernel

theorem two_mul_add_one_lt_three_pow {k : ℕ} (hk : 1 ≤ k) :
    2 * k + 1 < 3 ^ (2 * k) := by
  induction k with
  | zero => omega
  | succ k ih =>
    by_cases hk0 : k = 0
    · subst hk0; norm_num
    · have ih' := ih (by omega)
      have hpow : 3 ^ (2 * (k + 1)) = 9 * 3 ^ (2 * k) := by
        rw [show 2 * (k + 1) = 2 * k + 2 by omega, pow_add,
          show (3 : ℕ) ^ 2 = 9 from rfl, mul_comm]
      omega

theorem margin_not_dvd {k : ℕ} (hk : 1 ≤ k) :
    ¬ 3 ^ (2 * k) ∣ 2 * k + 1 := by
  intro hdvd
  have hle : 3 ^ (2 * k) ≤ 2 * k + 1 :=
    Nat.le_of_dvd (by omega) hdvd
  have hlt := two_mul_add_one_lt_three_pow hk
  omega

/-- Stage-1 gate rows (holomorphic truncation of exported
index-0 row, A(2)=1). shape/vanishes supplied by discharge;
these defs alone close nothing. -/
def gateCert7 (gateValue : CurveSol 7 → ℤ)
    (shape : ∀ s : CurveSol 7, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs [1, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 7, gateValue s = 0) :
    GateCert3 7 6 gateValue where
  row := [1, 0, 0, 0, 0, 0]
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel
  shape := shape
  vanishes := vanishes

def gateCert13 (gateValue : CurveSol 13 → ℤ)
    (shape : ∀ s : CurveSol 13, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs
            [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 13, gateValue s = 0) :
    GateCert3 13 12 gateValue where
  row := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel
  shape := shape
  vanishes := vanishes

def gateCert19 (gateValue : CurveSol 19 → ℤ)
    (shape : ∀ s : CurveSol 19, ∃ K : ℤ,
      gateValue s = (2 * (s.x : ℤ) + 1)
        * (2 * evalCoeffs
            [1, 0, 0, 0, 0, 0, 0, 0, 0, 0,
             0, 0, 0, 0, 0, 0, 0, 0] 2 + 3 * K))
    (vanishes : ∀ s : CurveSol 19, gateValue s = 0) :
    GateCert3 19 18 gateValue where
  row := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  row_length := by decide +kernel
  genus_eq := by decide +kernel
  gate := by decide +kernel
  shape := shape
  vanishes := vanishes

end GoormaghtighH2ColemanGate

-- Friction footer:
-- Trouble: complete code lived only inside a draft sheet, so
-- transcription drift could masquerade as a toolchain failure.
-- Rule: extract the fenced block programmatically, verify by
-- diff against the source block, and lint the extracted bytes
-- before the serialized main-agent check.
