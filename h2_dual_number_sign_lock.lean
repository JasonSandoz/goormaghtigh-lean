import Mathlib.Data.ZMod.Basic
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Algebra.Field.ZMod
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Goormaghtigh H2 (`n = 2t ≥ 4`) — Zone 5 Theorems T1-4 and T1-5:
# Dual-Number Sign Lock and Non-Principal Square-Base Kill

**STATUS: LEAN-GREEN** (check5.log: exit 0, 0 errors, 0 sorryAx,
standard axioms only, narrow imports). Zone 5 / R1.H2 remains open.

Credit: Gemini (Google) Neon High — theorem guidance.

Self-contained (Mathlib only) algebraic core of:

* **T1-4 (Dual-Number Sign Lock).** In `ℤ[√(y-1)]`, write a putative
  solution as `2y^t + X√(y-1) = α₀ ε₊^k` with
  `α₀ = u₀ + v₀√(y-1)`, `N(α₀) = 3y + 1`, and
  `ε₊ = T + W√(y-1)`, `N(ε₊) = +1`. Modulo `y - 1` the radical
  squares to `0` (dual numbers), so the first component satisfies
  `U_k ≡ u₀ T^k (mod y - 1)`, while `2y^t ≡ 2 (mod y - 1)`.
  Hence `u₀ T^k ≡ 2 (mod y - 1)`. At every odd prime `q ∣ y - 1`,
  `u₀ ≡ ±2` and `T ≡ ±1` in `ZMod q`, and the sign lock forces
  `(u₀, T^k) ≡ (2, 1)` or `(-2, -1)` modulo `q`.
  The positivity lock (both real embeddings of `α₀` share the sign
  of `u₀`) is proved over `ℝ`.

* **T1-5 (Non-principal classes on even square bases `y = z^2`).**
  With `ε₊ = z + √(z^2 - 1)`, parity of `k` gives
  `u₀ ≡ 2 (mod z^2 - 1)` for even `k` and
  `u₀ ≡ 2z (mod z^2 - 1)` for odd `k`. The Nagell bound
  `(3z^2 + 1)(z + 1) / 2 < (z^2 - 1)^2` for `z ≥ 4` is proved;
  given a minimal positive representative with `0 < u₀ < z^2 - 1`
  (supplied as a hypothesis — the Nagell reduction producing such
  a representative is **not** formalised here), the congruence
  collapses to exact equality: `u₀ = 2` is impossible
  (it would force `v₀^2 = -3`), and `u₀ = 2z` forces `v₀ = ±1`,
  the principal class only.

**Boundaries / not formalised here:** existence of the Pell-class
decomposition `α₀ ε₊^k` and of the Nagell minimal representative;
the `[62, 600]` survivor computation (including the truncated
`y = 542` and `y = 596` auxiliary-prime rows); the principal-class
kills `t ≥ z^2` (those live, unchecked, in
`h2_real_quad_theory1.lean`).
-/

namespace GoormaghtighH2DualSignLock

/-! ## 1. Real-quadratic arithmetic in `ℤ[√D]` -/

/-- Multiplication in `ℤ[√D]`, pairs `(u, v)` for `u + v√D`. -/
def dnMul (D : ℤ) (a b : ℤ × ℤ) : ℤ × ℤ :=
  (a.1 * b.1 + D * a.2 * b.2, a.1 * b.2 + a.2 * b.1)

/-- Norm `N(u + v√D) = u^2 - D v^2`. -/
def dnNorm (D : ℤ) (a : ℤ × ℤ) : ℤ :=
  a.1 ^ 2 - D * a.2 ^ 2

/-- Nonnegative powers in `ℤ[√D]`. -/
def dnPow (D : ℤ) (a : ℤ × ℤ) : ℕ → ℤ × ℤ
  | 0 => (1, 0)
  | n + 1 => dnMul D (dnPow D a n) a

/-! ## 2. T1-4: positivity lock -/

/-- If `u^2 - (y - 1) v^2 = 3y + 1` with `y ≥ 2`, then
`(y - 1) v^2 < u^2` and `u ≠ 0`: the radical part is strictly
smaller than the rational part. -/
theorem positivity_lock_sq {y u v : ℤ} (hy : 2 ≤ y)
    (h : u ^ 2 - (y - 1) * v ^ 2 = 3 * y + 1) :
    (y - 1) * v ^ 2 < u ^ 2 ∧ u ≠ 0 := by
  constructor
  · linarith
  · intro hu
    subst hu
    have hnonneg : 0 ≤ (y - 1) * v ^ 2 :=
      mul_nonneg (by omega) (sq_nonneg v)
    simp at h
    linarith

/-- **Positivity lock over `ℝ`:** if `u > 0` and
`u^2 - (y - 1) v^2 = 3y + 1` with `y ≥ 2`, both real embeddings
`u ± v√(y - 1)` are positive, i.e. share the sign of `u`.
Hence `U_k = 2y^t > 0` forces `u₀ > 0` in any Pell-class
decomposition (the decomposition itself is an input, not proved
here). -/
theorem positivity_lock_embeddings {y u v : ℝ} (hy : 2 ≤ y) (hu : 0 < u)
    (h : u ^ 2 - (y - 1) * v ^ 2 = 3 * y + 1) :
    0 < u + v * Real.sqrt (y - 1) ∧ 0 < u - v * Real.sqrt (y - 1) := by
  have hsq : (v * Real.sqrt (y - 1)) ^ 2 < u ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (by linarith)]
    linarith
  have habs := abs_lt_of_sq_lt_sq hsq hu.le
  rw [abs_lt] at habs
  constructor <;> linarith [habs.1, habs.2]

/-! ## 3. T1-4: dual-number collapse modulo `y - 1` -/

/-- First component of `ε^k` modulo `D`: since `√D` squares to `D`,
`(ε^k).1 ≡ T^k (mod D)` where `T = ε.1`. -/
theorem dnPow_first_dvd (D : ℤ) (e : ℤ × ℤ) :
    ∀ k : ℕ, D ∣ (dnPow D e k).1 - e.1 ^ k
  | 0 => by simp [dnPow]
  | k + 1 => by
    have ih := dnPow_first_dvd D e k
    obtain ⟨c, hc⟩ := ih
    refine ⟨(dnPow D e k).2 * e.2 + e.1 * c, ?_⟩
    rw [dnPow]
    dsimp [dnMul]
    have h1 : (dnPow D e k).1 = e.1 ^ k + D * c := by linarith [hc]
    rw [h1, pow_succ]
    ring

/-- **Dual-number collapse:** the first component of `α₀ ε^k`
satisfies `U_k ≡ u₀ T^k (mod D)`. For `D = y - 1` this is the
congruence in `(ℤ/(y-1))[δ]/(δ^2)`. -/
theorem dual_number_first_dvd (D : ℤ) (a e : ℤ × ℤ) (k : ℕ) :
    D ∣ (dnMul D a (dnPow D e k)).1 - a.1 * e.1 ^ k := by
  obtain ⟨c, hc⟩ := dnPow_first_dvd D e k
  refine ⟨a.1 * c + a.2 * (dnPow D e k).2, ?_⟩
  dsimp [dnMul]
  have h1 : (dnPow D e k).1 = e.1 ^ k + D * c := by linarith [hc]
  rw [h1]
  ring

/-- Norm congruence for `α₀`: `N(α₀) = 3y + 1` gives
`u₀^2 ≡ 4 (mod y - 1)`. -/
theorem alpha_norm_congr {y : ℤ} {a : ℤ × ℤ}
    (h : dnNorm (y - 1) a = 3 * y + 1) :
    (y - 1) ∣ a.1 ^ 2 - 4 := by
  refine ⟨a.2 ^ 2 + 3, ?_⟩
  dsimp [dnNorm] at h
  linear_combination h

/-- Norm congruence for `ε₊`: `N(ε₊) = 1` gives
`T^2 ≡ 1 (mod y - 1)`. -/
theorem eps_norm_congr {y : ℤ} {e : ℤ × ℤ}
    (h : dnNorm (y - 1) e = 1) :
    (y - 1) ∣ e.1 ^ 2 - 1 := by
  refine ⟨e.2 ^ 2, ?_⟩
  dsimp [dnNorm] at h
  linear_combination h

/-- **T1-4 sign-lock congruence:** if the first component of
`α₀ ε₊^k` equals `2y^t` (the putative solution), then
`u₀ T^k ≡ 2 (mod y - 1)`, for every `t`. -/
theorem sign_lock_congr {y : ℤ} {a e : ℤ × ℤ} {k t : ℕ}
    (hsol : (dnMul (y - 1) a (dnPow (y - 1) e k)).1 = 2 * y ^ t) :
    (y - 1) ∣ a.1 * e.1 ^ k - 2 := by
  have h1 := dual_number_first_dvd (y - 1) a e k
  rw [hsol] at h1
  have h2 : (y - 1) ∣ 2 * y ^ t - 2 := by
    have hdvd : y - 1 ∣ y ^ t - 1 ^ t := sub_dvd_pow_sub_pow y 1 t
    have h := dvd_mul_of_dvd_right hdvd 2
    simp only [one_pow] at h
    rwa [show (2:ℤ) * (y ^ t - 1) = 2 * y ^ t - 2 by ring] at h
  have h3 := dvd_sub h1 h2
  have hrew : 2 * y ^ t - a.1 * e.1 ^ k - (2 * y ^ t - 2)
      = -(a.1 * e.1 ^ k - 2) := by ring
  rw [hrew] at h3
  exact dvd_neg.mp h3

/-! ## 4. T1-4: simultaneous sign system at odd primes `q ∣ y - 1` -/

/-- In `ZMod q` (`q` prime), `u^2 = 4` gives `u = ±2` and
`T^2 = 1` gives `T = ±1`. -/
theorem sign_cases_zmod {q : ℕ} [Fact q.Prime]
    {u T : ZMod q} (hu : u ^ 2 = 4) (hT : T ^ 2 = 1) :
    (u = 2 ∨ u = -2) ∧ (T = 1 ∨ T = -1) := by
  constructor
  · have hfact : (u - 2) * (u + 2) = 0 := by linear_combination hu
    rcases mul_eq_zero.mp hfact with h | h
    · exact Or.inl (eq_of_sub_eq_zero h)
    · exact Or.inr (by linear_combination h)
  · have hfact : (T - 1) * (T + 1) = 0 := by linear_combination hT
    rcases mul_eq_zero.mp hfact with h | h
    · exact Or.inl (eq_of_sub_eq_zero h)
    · exact Or.inr (by linear_combination h)

private theorem four_ne_zero_zmod {q : ℕ} [Fact q.Prime] (hq : 3 ≤ q) :
    (4 : ZMod q) ≠ 0 := by
  intro h4
  have hdvd : q ∣ 4 := by
    have h4' : ((4 : ℕ) : ZMod q) = 0 := by exact_mod_cast h4
    exact (ZMod.natCast_eq_zero_iff 4 q).mp h4'
  have hq2 : q ∣ 2 := by
    have hp := Fact.out (p := q.Prime)
    have : q ∣ 2 ^ 2 := by simpa using hdvd
    exact hp.dvd_of_dvd_pow this
  have := Nat.le_of_dvd (by omega) hq2
  omega

/-- **T1-4 simultaneous sign system:** at an odd prime `q`, if
`u^2 = 4`, `T^2 = 1` in `ZMod q` and `u * T^k = 2`, then either
`(u, T^k) = (2, 1)` or `(u, T^k) = (-2, -1)`. Applied with
`q ∣ y - 1`, `u = u₀`, `T = ε₊.1`, this is the sign lock every
solution must satisfy for every `t ≥ 1`. -/
theorem sign_lock_zmod {q : ℕ} [Fact q.Prime] (hq : 3 ≤ q)
    {u T : ZMod q} {k : ℕ}
    (hu : u ^ 2 = 4) (hT : T ^ 2 = 1) (h : u * T ^ k = 2) :
    (u = 2 ∧ T ^ k = 1) ∨ (u = -2 ∧ T ^ k = -1) := by
  obtain ⟨hu_cases, hT_cases⟩ := sign_cases_zmod hu hT
  have hTk : T ^ k = 1 ∨ T ^ k = -1 := by
    rcases hT_cases with rfl | rfl
    · exact Or.inl (one_pow k)
    · rcases Nat.even_or_odd k with hk | hk
      · exact Or.inl hk.neg_one_pow
      · exact Or.inr hk.neg_one_pow
  have h4 := four_ne_zero_zmod hq
  rcases hu_cases with rfl | rfl <;> rcases hTk with hk | hk <;>
    rw [hk] at h
  · exact Or.inl ⟨rfl, hk⟩
  · exfalso; apply h4; linear_combination -h
  · exfalso; apply h4; linear_combination -h
  · exact Or.inr ⟨rfl, hk⟩

/-! ## 5. T1-5: Nagell bound and exact collapse on square bases -/

/-- **Nagell bound inequality:** for `z ≥ 4`,
`(3z^2 + 1)(z + 1) < 2 (z^2 - 1)^2`, i.e.
`(3z^2 + 1)(z + 1) / 2 < (z^2 - 1)^2` (at `z = 4`: `122.5 < 225`). -/
theorem nagell_bound_lt {z : ℤ} (hz : 4 ≤ z) :
    (3 * z ^ 2 + 1) * (z + 1) < 2 * (z ^ 2 - 1) ^ 2 := by
  have ht : (0 : ℤ) ≤ z - 4 := by omega
  nlinarith [pow_nonneg ht 2, pow_nonneg ht 3, pow_nonneg ht 4, ht]

/-- A congruence `u ≡ c (mod d)` with `|u - c| < d` is exact
equality `u = c`. -/
theorem eq_of_dvd_sub_of_bounds {d u c : ℤ} (hd : 0 < d)
    (h1 : -d < u - c) (h2 : u - c < d) (h : d ∣ u - c) :
    u = c := by
  obtain ⟨m, hm⟩ := h
  rcases lt_trichotomy m 0 with hm0 | hm0 | hm0
  · have hle : d * m ≤ d * (-1) :=
      mul_le_mul_of_nonneg_left (by omega) hd.le
    linarith
  · subst hm0; simp at hm; linarith
  · have hle : d * 1 ≤ d * m :=
      mul_le_mul_of_nonneg_left (by omega) hd.le
    linarith

/-- **T1-5 exact collapse:** for `z ≥ 4`, a representative
`(u, v)` with `u^2 - (z^2 - 1) v^2 = 3z^2 + 1`,
`0 < u < z^2 - 1` (Nagell minimal representative, supplied as
hypothesis), and `u ≡ 2` or `u ≡ 2z (mod z^2 - 1)`, must satisfy
`u = 2z` and `v = ±1` — the principal class only. The case
`u = 2` would force `(z^2 - 1) v^2 = 3 - 3z^2 < 0`, impossible. -/
theorem t15_collapse {z u v : ℤ} (hz : 4 ≤ z)
    (hnorm : u ^ 2 - (z ^ 2 - 1) * v ^ 2 = 3 * z ^ 2 + 1)
    (hu_pos : 0 < u) (hu_lt : u < z ^ 2 - 1)
    (hcongr : (z ^ 2 - 1) ∣ u - 2 ∨ (z ^ 2 - 1) ∣ u - 2 * z) :
    u = 2 * z ∧ (v = 1 ∨ v = -1) := by
  have hd : (0 : ℤ) < z ^ 2 - 1 := by nlinarith
  rcases hcongr with h | h
  · exfalso
    have hu2 : u = 2 :=
      eq_of_dvd_sub_of_bounds hd (by nlinarith) (by linarith) h
    subst hu2
    have hnonneg : 0 ≤ (z ^ 2 - 1) * v ^ 2 :=
      mul_nonneg hd.le (sq_nonneg v)
    nlinarith
  · have hu2z : u = 2 * z :=
      eq_of_dvd_sub_of_bounds hd (by nlinarith) (by nlinarith) h
    refine ⟨hu2z, ?_⟩
    subst hu2z
    have hfact : (z ^ 2 - 1) * (v ^ 2 - 1) = 0 := by
      linear_combination -hnorm
    rcases mul_eq_zero.mp hfact with h0 | h0
    · linarith
    · have hv2 : v ^ 2 = 1 := by linarith [eq_of_sub_eq_zero h0]
      have hfact2 : (v - 1) * (v + 1) = 0 := by linear_combination hv2
      rcases mul_eq_zero.mp hfact2 with hv | hv
      · exact Or.inl (eq_of_sub_eq_zero hv)
      · exact Or.inr (by linear_combination hv)

/-- **T1-5 parity congruence:** on the square base `y = z^2` with
`ε₊ = (z, 1)`, a solution first component `2 (z^2)^t` forces
`u₀ ≡ 2 (mod z^2 - 1)` when `k` is even and
`u₀ ≡ 2z (mod z^2 - 1)` when `k` is odd. -/
theorem t15_parity_congr {z : ℤ} {a : ℤ × ℤ} {k t : ℕ}
    (hsol : (dnMul (z ^ 2 - 1) a (dnPow (z ^ 2 - 1) (z, 1) k)).1
      = 2 * (z ^ 2) ^ t) :
    (Even k → (z ^ 2 - 1) ∣ a.1 - 2)
      ∧ (Odd k → (z ^ 2 - 1) ∣ a.1 - 2 * z) := by
  have hsign : (z ^ 2 - 1) ∣ a.1 * z ^ k - 2 := by
    have h := sign_lock_congr (y := z ^ 2) (a := a) (e := (z, 1))
      (k := k) (t := t) hsol
    simpa using h
  constructor
  · rintro ⟨m, rfl⟩
    have hdvd : z ^ 2 - 1 ∣ z ^ (2 * m) - 1 := by
      have h := sub_dvd_pow_sub_pow (z ^ 2) (1 : ℤ) m
      have hpow : z ^ (2 * m) = (z ^ 2) ^ m := by ring
      rw [hpow]
      simpa using h
    have hsign' : z ^ 2 - 1 ∣ a.1 * z ^ (2 * m) - 2 := by
      have : m + m = 2 * m := by ring
      rwa [this] at hsign
    have h := dvd_sub hsign' (dvd_mul_of_dvd_right hdvd a.1)
    have hrew : a.1 * z ^ (2 * m) - 2 - a.1 * (z ^ (2 * m) - 1)
        = a.1 - 2 := by ring
    rwa [hrew] at h
  · rintro ⟨m, rfl⟩
    have hdvd : z ^ 2 - 1 ∣ z ^ (2 * m + 1) - z := by
      have h := sub_dvd_pow_sub_pow (z ^ 2) (1 : ℤ) m
      have hpow : z ^ (2 * m + 1) - z = z * ((z ^ 2) ^ m - 1) := by ring
      rw [hpow]
      exact dvd_mul_of_dvd_right (by simpa using h) z
    have h1 := dvd_sub hsign (dvd_mul_of_dvd_right hdvd a.1)
    have hrew1 : a.1 * z ^ (2 * m + 1) - 2
        - a.1 * (z ^ (2 * m + 1) - z) = a.1 * z - 2 := by ring
    rw [hrew1] at h1
    have h2 := dvd_sub (dvd_mul_of_dvd_right h1 z)
      (dvd_mul_of_dvd_right (dvd_refl (z ^ 2 - 1)) a.1)
    have hrew2 : z * (a.1 * z - 2) - a.1 * (z ^ 2 - 1)
        = a.1 - 2 * z := by ring
    rwa [hrew2] at h2

/-- **T1-5 non-principal class kill (conditional form):** for even
square bases `y = z^2`, `z ≥ 4`, any Pell-class representative
`α₀ = (u₀, v₀)` with `N(α₀) = 3z^2 + 1`, Nagell-minimal
`0 < u₀ < z^2 - 1` (hypothesis), whose `ε₊^k` orbit hits a
solution first component `2 (z^2)^t`, is necessarily the principal
class `u₀ = 2z`, `v₀ = ±1`. Combined with the principal-class
kills in `h2_real_quad_theory1.lean` (unchecked), this would force
`t ≥ z^2 = y` with no principal-class caveat. -/
theorem t15_nonprincipal_kill {z : ℤ} (hz : 4 ≤ z) {a : ℤ × ℤ}
    {k t : ℕ}
    (hnorm : dnNorm (z ^ 2 - 1) a = 3 * z ^ 2 + 1)
    (hu_pos : 0 < a.1) (hu_lt : a.1 < z ^ 2 - 1)
    (hsol : (dnMul (z ^ 2 - 1) a (dnPow (z ^ 2 - 1) (z, 1) k)).1
      = 2 * (z ^ 2) ^ t) :
    a.1 = 2 * z ∧ (a.2 = 1 ∨ a.2 = -1) := by
  obtain ⟨heven, hodd⟩ := t15_parity_congr hsol
  have hcongr : (z ^ 2 - 1) ∣ a.1 - 2 ∨ (z ^ 2 - 1) ∣ a.1 - 2 * z := by
    rcases Nat.even_or_odd k with hk | hk
    · exact Or.inl (heven hk)
    · exact Or.inr (hodd hk)
  exact t15_collapse hz (by simpa [dnNorm] using hnorm)
    hu_pos hu_lt hcongr

#print axioms positivity_lock_embeddings
#print axioms dual_number_first_dvd
#print axioms sign_lock_congr
#print axioms sign_lock_zmod
#print axioms nagell_bound_lt
#print axioms t15_collapse
#print axioms t15_parity_congr
#print axioms t15_nonprincipal_kill

end GoormaghtighH2DualSignLock
