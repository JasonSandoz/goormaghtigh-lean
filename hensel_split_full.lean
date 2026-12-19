import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Int.Basic
import Mathlib.Data.Int.GCD
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.RingTheory.Coprime.Lemmas
import Mathlib.Tactic.Ext
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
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

#print axioms hensel_lift
#print axioms hensel_unique
#print axioms gamma_split_at_prime
#print axioms isPrincipal_of_mem_and_norm
#print axioms crt_lift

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

#print axioms aligned_eq_of_prime_power
#print axioms order_dvd_of_nonprincipal
#print axioms ruleA_kill_pos
#print axioms ruleA_kill_neg
#print axioms order_prime_pow_dvd
#print axioms ruleB_collapse_core
#print axioms ruleB_gcd_kill
#print axioms six_implies_aligned
#print axioms ruleB_kill_pos
#print axioms ruleB_kill_neg

end GoormaghtighHensel
