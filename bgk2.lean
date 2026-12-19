import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.RingTheory.Binomial
import Mathlib.Topology.Algebra.InfiniteSum.Basic

/-!
# BGK Module B skeleton: Pade approximants, Q1 odd, 4 ∣ t

UNCHECKED SKELETON (zero Lean checks run). Honest status:
- Definitions and the elementary assembly lemmas below are written as
  ordinary Lean; they have NOT been kernel-checked.
- The hard arithmetic (term integrality for odd primes, Q1 odd,
  C0P1 divisibility, convolution vanishing, delta bound, Pfaff Q bound,
  numerics) appears ONLY as explicitly labelled hypothesis fields in
  `ModuleB`, `ModuleC`, `ModuleD`, `ModuleE`. Nothing here claims those
  are proved. No `sorry` is used to hide them.

Notation (fixed): H1 is `R_M(a) = R_3(b)`, `M = 2*m0+1`, `a` the smaller
base, `b` the larger base. Desk leaf R1.H1.R2.H2 flips letters
(desk x = b, y = a, n = M); every statement here is in a, b, m0.

Target cutoff: `a ≥ 40`, `m0 ≥ 7` in the assembly (M ≥ 15; smaller odd M
are Runge/chunk1 territory). Parameter choice `m1 = floor(59*m0/200)`
(≈ 0.295*m0, so `λ = m1/m0 ≤ 0.295`; the ceil choice makes
the Module E numerics false at 19 values `m0 ≤ 58` at a = 40, while floor
keeps the Q1 margin `E_Q(λ, 40) ≥ E_Q(0.295, 40) ≈ +0.0427` for every
`m0 ≥ 1` and still clears the delta margin), `m2 = m0 + m1`, so
the determinant gap `m2 - m1 = m0` is exact. Finite table `m0 ∈ [7, 199]`
(193 values, exact `C2(m2)`; see Module D), tail `m0 ≥ 200`, where floor
gives `λ ∈ [0.290, 0.295]` and both margins stay positive.

Bridge target (bgk1-jay.lean, checked separately):
  q1_lower_bound_of_four_dvd (ha : 2 ≤ a)
    (h : repunit a (2*m0+1) = repunit b 3)
    (Q1 C0P1 : ℤ) (hQ1odd : Odd Q1)
    (hC0 : ∃ t : ℤ, C0P1 = (a:ℤ)^m0 * t ∧ (4:ℤ) ∣ t)
    (hdelta : |(C0P1:ℝ) - Real.sqrt ((a-1:ℝ)/a) * Q1| ≤ 1/6) :
    (1/2:ℝ) * (a:ℝ)^(2*m0) ≤ |(Q1:ℝ)|
Module B supplies `hQ1odd` and `hC0` (with `hm0 : 2 ≤ m0` giving 4 ∣ t);
Module D supplies `hdelta`; Module E supplies the opposing upper bound.
-/

namespace GoormaghtighBGK2

/-- Local repunit, matching bgk1-jay.lean (submission files are standalone). -/
def repunit (base digits : ℕ) : ℕ := ∑ i ∈ Finset.range digits, base ^ i

/-- `m1 = floor(59*m0/200) ≈ 0.295 * m0` (Nat division is floor).
    At `m0 = 7`, `m1 = 2`. -/
def m1Of (m0 : ℕ) : ℕ := (59 * m0) / 200

/-- `m2 = m0 + m1`; determinant gap `m2 - m1 = m0`. -/
def m2Of (m0 : ℕ) : ℕ := m0 + m1Of m0

/-- `C(k) = 2^(k + v2(k!))`, Legendre product form for kernel evaluation.
    Identity with the v2 form is a Module B lemma, not assumed here. -/
def C2 (k : ℕ) : ℕ := ∏ e ∈ Finset.range (k + 1), 2 ^ (k / 2 ^ e)

/-- Pade coefficient `T_k = C(m2) * binom(m1 - 1/2, k) * binom(m1+m2-k, m1)`
    as a rational. Module B must prove `T_k ∈ ℤ` (odd primes: AP valuation
    counting; p = 2: explicit v2 formula) and its parity. -/
def Tcoeff (m1 m2 k : ℕ) : ℚ :=
  (C2 m2 : ℚ) * Ring.choose ((m1 : ℚ) - 1 / 2) k
    * (Nat.choose (m1 + m2 - k) m1 : ℚ)

/-- `Q1 = a^m2 * C(m2) * Q(-1/a) = ∑_k (-1)^k a^(m2-k) T_k`, rational form.
    Module B must prove this is an odd integer: k = m2 term odd,
    k < m2 terms even by v2(T_k) ≥ m2 - k ≥ 1. -/
def Q1rat (a m0 : ℕ) : ℚ :=
  ∑ k ∈ Finset.range (m2Of m0 + 1),
    (-1 : ℚ) ^ k * (a : ℚ) ^ (m2Of m0 - k) * Tcoeff (m1Of m0) (m2Of m0) k

/-- Extended coefficient `q~_k = binom(m1-1/2,k) * binom_gen(m1+m2-k, m1)`,
    generalized binomial in the second factor (Module C). -/
def qTilde (m1 m2 k : ℕ) : ℚ :=
  Ring.choose ((m1 : ℚ) - 1 / 2) k * Ring.choose ((m1 + m2 : ℚ) - k) m1

/-- Convolution `F_N = ∑_{k≤N} q~_k * binom(1/2, N-k)` with sqrt(1+z)
    coefficients. Module C must prove `F_N = 0` for `N > m1`
    (falling-factorial expansion + generalized Chu-Vandermonde). -/
def Fconv (m1 m2 N : ℕ) : ℚ :=
  ∑ k ∈ Finset.range (N + 1), qTilde m1 m2 k * Ring.choose (1 / 2 : ℚ) (N - k)

/-- `C0P1 = a^m2 * C(m2) * P~(-1/a)`, `P~(z) = ∑_{N≤m1} F_N z^N`, rational
    form. Defined directly by convolution; no identification with BGK's
    P polynomial is needed. Module B must prove each term is an integer
    divisible by `a^m0 * 2^m0`. -/
def C0P1rat (a m0 : ℕ) : ℚ :=
  ∑ N ∈ Finset.range (m1Of m0 + 1),
    (-1 : ℚ) ^ N * (a : ℚ) ^ (m2Of m0 - N) * (C2 (m2Of m0) : ℚ)
      * Fconv (m1Of m0) (m2Of m0) N

/-! ## Elementary parameter arithmetic (written, unchecked) -/

/-- Floor bounds: `200*m1 ≤ 59*m0 < 200*m1 + 200` (i.e. `λ ≤ 0.295`
    with rounding loss `< 1`), `m1 < m0`, and `1 ≤ m1` once `m0 ≥ 4`
    (the assembly has `m0 ≥ 7`, where in fact `2 ≤ m1`). -/
theorem m1Of_bounds {m0 : ℕ} (hm0 : 4 ≤ m0) :
    200 * m1Of m0 ≤ 59 * m0 ∧ 59 * m0 < 200 * m1Of m0 + 200
    ∧ m1Of m0 < m0 ∧ 1 ≤ m1Of m0 := by
  unfold m1Of
  omega

theorem m1Of_ge_two {m0 : ℕ} (hm0 : 7 ≤ m0) : 2 ≤ m1Of m0 := by
  unfold m1Of
  omega

/-- Tail bounds: for `m0 ≥ 200`, `58*m0 ≤ 200*m1 ≤ 59*m0`, i.e.
    `λ = m1/m0 ∈ [0.290, 0.295]`. This is what shrinks the finite
    table to `m0 ∈ [7, 199]`: on the tail `E_Q(λ, 40) ≥ E_Q(0.295, 40)
    ≈ +0.0427` (decreasing in `λ`) and `E_delta(λ, 40) ≥
    E_delta(0.290, 40) ≈ +0.00202` (increasing on `(0, 0.295]`). -/
theorem m1Of_bounds_tail {m0 : ℕ} (hm0 : 200 ≤ m0) :
    58 * m0 ≤ 200 * m1Of m0 ∧ 200 * m1Of m0 ≤ 59 * m0 := by
  unfold m1Of
  omega

theorem m2Of_sub_m1Of (m0 : ℕ) : m2Of m0 - m1Of m0 = m0 := by
  unfold m2Of
  omega

/-- The `4 ∣ t` step is pure arithmetic once Module B gives the
    `2^m0` divisibility: `t = 2^m0 * s`, `m0 ≥ 2`. This is exactly the
    `hm0 : 2 ≤ m0` carry the bgk1 contract requires. -/
theorem four_dvd_t_of_two_pow {m0 : ℕ} (hm0 : 2 ≤ m0) (s : ℤ) :
    (4 : ℤ) ∣ 2 ^ m0 * s := by
  obtain ⟨r, hr⟩ : ∃ r, m0 = r + 2 := ⟨m0 - 2, by omega⟩
  use 2 ^ r * s
  rw [hr, pow_add]
  ring

/-! ## Labelled module interfaces (UNPROVED hypotheses)

Each structure field is a theorem still to be proved in its module file.
Consumers below take these structures as hypotheses, so the dependency
graph is explicit and no field can be silently assumed. -/

/-- Module B (this file's eventual content): term integrality/parity,
    Q1 odd, C0P1 form. Hard part: `T_int` for odd primes via
    AP valuation counting (no Mathlib API); estimated 180-300 lines. -/
structure ModuleB where
  T_int : ∀ {m1 m2 k : ℕ}, k ≤ m2 → ∃ t : ℤ, Tcoeff m1 m2 k = t
  T_parity : ∀ {m1 m2 k : ℕ}, k ≤ m2 →
    (k < m2 → ∃ t : ℤ, Tcoeff m1 m2 k = 2 * t)
    ∧ (k = m2 → ∃ t : ℤ, Tcoeff m1 m2 k = 2 * t + 1)
  Q1_odd : ∀ (a m0 : ℕ), ∃ Q1 : ℤ, Odd Q1 ∧ (Q1 : ℚ) = Q1rat a m0
  C0P1_form : ∀ (a m0 : ℕ), ∃ s : ℤ,
    C0P1rat a m0 = (a : ℚ) ^ m0 * (2 ^ m0 * s : ℤ)

/-- Module C: convolution vanishing and the exact delta series identity
    (Cauchy product at z = -1/a; tail terms positive after regrouping).
    Estimated 130-220 lines. -/
structure ModuleC where
  F_eq_zero : ∀ {m1 m2 N : ℕ}, m1 < N → Fconv m1 m2 N = 0
  delta_series : ∀ {a m0 : ℕ}, 2 ≤ a → 2 ≤ m0 →
    (C0P1rat a m0 : ℝ)
        - Real.sqrt ((a - 1 : ℝ) / a) * (Q1rat a m0 : ℝ)
      = (C2 (m2Of m0) : ℝ) * Real.sqrt ((a - 1 : ℝ) / a)
        * (a : ℝ) ^ (-((m1Of m0 : ℤ) + 1))
        * ∑' t : ℕ,
            |Ring.choose ((m1Of m0 : ℚ) - 1 / 2)
                (m1Of m0 + m2Of m0 + 1 + t)|
              * ((Nat.choose (m1Of m0 + t) (m1Of m0) : ℚ) : ℝ)
              * (a : ℝ) ^ (-(t : ℤ))

/-- Module D: delta bound at `a ≥ 40` (AM-GM remainder estimate, no Beta
    function; margin E_delta(40) ≈ +0.0229 nats/m0 at λ = 0.295).
    Supplies bgk1's `hdelta`. Split at the floor table/tail boundary:
    the finite table `m0 ∈ [7, 199]` must use the exact `C2(m2)`
    (= BGK's `C(m2, 2)`; e.g. at `m0 = 10`, `m1 = 2`, `m2 = 12`,
    `C2(12) = 2^22`, giving `|delta| ≤ 0.146 < 1/6`), NOT the coarse
    `C2(m2) ≤ (1/2) * 4^m2` + AM-GM bound, which at `m0 = 10`, `a = 40`
    only gives `|delta| ≤ 0.292 > 1/6`. The coarse bound is reserved
    for the tail `m0 ≥ 200`, where `λ ∈ [0.290, 0.295]`
    (`m1Of_bounds_tail`) keeps `E_delta` positive. -/
structure ModuleD where
  delta_le_table : ∀ {a m0 : ℕ}, 40 ≤ a → 7 ≤ m0 → m0 ≤ 199 →
    ∀ Q1 C0P1 : ℤ,
    (Q1 : ℚ) = Q1rat a m0 → (C0P1 : ℚ) = C0P1rat a m0 →
    |(C0P1 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * (Q1 : ℝ)| ≤ 1 / 6
  delta_le_tail : ∀ {a m0 : ℕ}, 40 ≤ a → 200 ≤ m0 → ∀ Q1 C0P1 : ℤ,
    (Q1 : ℚ) = Q1rat a m0 → (C0P1 : ℚ) = C0P1rat a m0 →
    |(C0P1 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * (Q1 : ℝ)| ≤ 1 / 6

/-- Module E: Q1 upper bound via the all-positive Pfaff identity
    (kills the (1+1/a)^m1 loss; Q/binom ≤ 1), sharp binomial bound,
    then the numeric contradiction, split at the floor table/tail
    boundary: finite table `m0 ∈ [7, 199]` (193 values, exact integer
    check at `a = 40`, monotone in `a`) plus tail `m0 ≥ 200`, where
    `λ ∈ [0.290, 0.295]` (`m1Of_bounds_tail`) and
    `E_Q(λ, 40) ≥ E_Q(0.295, 40) ≈ +0.0427` nats/m0. With ceil this
    numerics statement was false at 19 values `m0 ≤ 58`; with floor it
    holds at every `m0 ≥ 7` (exact-integer verified `m0 = 7..5000`
    at `a = 40`). -/
structure ModuleE where
  Q1_upper : ∀ {a m0 : ℕ}, 40 ≤ a → 7 ≤ m0 → ∀ Q1 : ℤ,
    (Q1 : ℚ) = Q1rat a m0 →
    |(Q1 : ℝ)| ≤ (Nat.choose (m1Of m0 + m2Of m0) (m1Of m0) : ℝ)
      * (C2 (m2Of m0) : ℝ) * (a : ℝ) ^ (m2Of m0)
  numerics_table : ∀ {a m0 : ℕ}, 40 ≤ a → 7 ≤ m0 → m0 ≤ 199 →
    2 * (Nat.choose (m1Of m0 + m2Of m0) (m1Of m0) : ℝ)
        * (C2 (m2Of m0) : ℝ)
      < (a : ℝ) ^ (m0 - m1Of m0)
  numerics_tail : ∀ {a m0 : ℕ}, 40 ≤ a → 200 ≤ m0 →
    2 * (Nat.choose (m1Of m0 + m2Of m0) (m1Of m0) : ℝ)
        * (C2 (m2Of m0) : ℝ)
      < (a : ℝ) ^ (m0 - m1Of m0)

/-- The bgk1 lower-bound contract, imported as a labelled hypothesis
    because submission/scratch files are standalone (no sibling import).
    In the assembled file this is replaced by the proved
    `q1_lower_bound_of_four_dvd` from bgk1-jay.lean verbatim. -/
structure LowerBound where
  q1_lower_bound_of_four_dvd : ∀ {a b m0 : ℕ}, 2 ≤ a →
    repunit a (2 * m0 + 1) = repunit b 3 →
    ∀ (Q1 C0P1 : ℤ), Odd Q1 →
    (∃ t : ℤ, C0P1 = (a : ℤ) ^ m0 * t ∧ (4 : ℤ) ∣ t) →
    |(C0P1 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * (Q1 : ℝ)| ≤ 1 / 6 →
    (1 / 2 : ℝ) * (a : ℝ) ^ (2 * m0) ≤ |(Q1 : ℝ)|

/-! ## Bridge assembly (written, unchecked)

This is the exact wiring Module B must feed: `Odd Q1`, `C0P1 = a^m0 * t`
with `4 ∣ t` from `hm0 : 2 ≤ m0`, delta from Module D, lower bound from
bgk1, upper bound + numerics from Module E, contradiction. -/

theorem no_solution_a_ge_40 (hB : ModuleB) (hD : ModuleD) (hE : ModuleE)
    (hL : LowerBound) {a b m0 : ℕ} (ha : 40 ≤ a) (hm0 : 7 ≤ m0)
    (h : repunit a (2 * m0 + 1) = repunit b 3) : False := by
  obtain ⟨Q1, hQ1odd, hQ1⟩ := hB.Q1_odd a m0
  obtain ⟨s, hs⟩ := hB.C0P1_form a m0
  -- C0P1 as an integer, with t = 2^m0 * s divisible by 4 (m0 ≥ 7 ≥ 2).
  set C0P1 : ℤ := (a : ℤ) ^ m0 * (2 ^ m0 * s) with hC0def
  have hC0rat : (C0P1 : ℚ) = C0P1rat a m0 := by
    rw [hs, hC0def]
    push_cast
    ring
  have hC0 : ∃ t : ℤ, C0P1 = (a : ℤ) ^ m0 * t ∧ (4 : ℤ) ∣ t :=
    ⟨2 ^ m0 * s, rfl, four_dvd_t_of_two_pow (by omega) s⟩
  have hdelta : |(C0P1 : ℝ) - Real.sqrt ((a - 1 : ℝ) / a) * (Q1 : ℝ)|
      ≤ 1 / 6 := by
    by_cases h200 : 200 ≤ m0
    · exact hD.delta_le_tail ha h200 Q1 C0P1 hQ1 hC0rat
    · exact hD.delta_le_table ha hm0 (by omega) Q1 C0P1 hQ1 hC0rat
  have hLower := hL.q1_lower_bound_of_four_dvd (by omega) h Q1 C0P1
    hQ1odd hC0 hdelta
  have hUpper := hE.Q1_upper ha hm0 Q1 hQ1
  have hNum : 2 * (Nat.choose (m1Of m0 + m2Of m0) (m1Of m0) : ℝ)
        * (C2 (m2Of m0) : ℝ)
      < (a : ℝ) ^ (m0 - m1Of m0) := by
    by_cases h200 : 200 ≤ m0
    · exact hE.numerics_tail ha h200
    · exact hE.numerics_table ha hm0 (by omega)
  -- (1/2) a^(2m0) ≤ |Q1| ≤ binom * C2 * a^m2 and
  -- 2 * binom * C2 < a^(m0-m1) with m2 + (m0-m1) = 2*m0: contradiction.
  have ha0 : (0 : ℝ) < a := by exact_mod_cast (by omega : 0 < a)
  have hm1le : m1Of m0 ≤ m0 := by
    have := (m1Of_bounds (by omega : 4 ≤ m0)).2.2.1
    omega
  have hsplit : (a : ℝ) ^ (2 * m0)
      = (a : ℝ) ^ (m2Of m0) * (a : ℝ) ^ (m0 - m1Of m0) := by
    rw [← pow_add]
    congr 1
    unfold m2Of
    omega
  have hpos : (0 : ℝ) < (a : ℝ) ^ (m2Of m0) := by positivity
  nlinarith [hLower, hUpper, hNum, hsplit, hpos,
    mul_pos hpos (show (0 : ℝ) < (a : ℝ) ^ (m0 - m1Of m0) by positivity)]

end GoormaghtighBGK2
