import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring.Basic
import Mathlib.Tactic.ByContra
import Mathlib.RingTheory.Ideal.Basic
import Mathlib.Algebra.Ring.Parity

/-!
# Quadratic-order bridge for H1 finite bases — SKELETON, UNCHECKED

Status: design skeleton, refactored 2026-12-16 per Jay.
NOT kernel-checked. No unfinished-proof markers. Everything not
yet proved is an explicit field of `BridgeInterface` below,
labelled INTERFACE. Nothing in this file may be cited as proved
until (a) it checks clean and (b) every interface field is
discharged by a real proof in this or a later file.

Ring choice (Jay): NOT `ℤ[θ]`, `θ² = -(a-1)(3a+1)`. For even
`a` that ring has conductor 2, `γ_u, γ₁, ᾱ_a ∉ ℤ[θ]`, and
ideals above `2 ∣ a` are not invertible — exactly the Rule A
obstruction at `a = 6`. Instead work in the quadratic order
`O_a = ℤ[ω_a]`, `ω_a² = r_a·ω_a - s_a`, by parity of `a`:

  a even: ω_a = (1+θ)/2, (r, s) = (1, a(3a-2)/4)
  a odd:  ω_a = θ/2,     (r, s) = (0, (a-1)(3a+1)/4)

Both parities: `disc = r² - 4s = -(a-1)(3a+1) ≡ 1 (mod a)`,
so every prime `p ∣ a` is unramified, coprime to the conductor,
and splits into explicit invertible primes — even when the
discriminant is not squarefree (`a = 10, 21, …`). Every ideal
touched has norm dividing a power of `a`. Units are `{±1}` for
all `a ≥ 3` with no exceptional cases (at `a = 5`,
`O_5 = ℤ[4i]` excludes `±i` by construction).

Algebra verified in Python (exact integer arithmetic, `a = 3..59`)
before writing: parity relations, `γ_u / γ₁ / ᾱ_a` formulas,
`γ₁² = -(a-1)·ᾱ_a`, `N(γ₁) = (a-1)a`, `N(ᾱ_a) = a²`,
`Tr(ᾱ_a) = a+1`, and the cross-products `betaMinus / betaPlus`
below. One correction to Jay's note: at `a = 6`,
`𝔓₂ = (2, ω₆)` satisfies `𝔓₂^8 = (8 - 3ω₆)`, NOT `(5 + 3ω₆)`;
the latter generates the conjugate prime `(2, ω₆+1)^8`
(HNF-verified: `𝔓₂^8` has basis `(256,0), (168,1)`, matching
principal `(8-3ω₆)`; `(5+3ω₆)` has basis `(256,0), (87,1)`).
-/

namespace GoormaghtighQuadBridge

/-- Element `x + y·ω` of the order `ℤ[ω]`, `ω² = r·ω - s`. -/
structure QuadElt where
  x : ℤ
  y : ℤ
deriving DecidableEq

namespace QuadElt

def add (α β : QuadElt) : QuadElt := ⟨α.x + β.x, α.y + β.y⟩
def neg (α : QuadElt) : QuadElt := ⟨-α.x, -α.y⟩
def sub (α β : QuadElt) : QuadElt := ⟨α.x - β.x, α.y - β.y⟩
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

theorem norm_mul (r s : ℤ) (α β : QuadElt) :
    norm r s (mul r s α β) = norm r s α * norm r s β := by
  dsimp [norm, mul]; ring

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

/-! ## The order `O_a` by parity -/

/-- `r_a`: `1` for even `a`, `0` for odd `a`. -/
def rOf (a : ℕ) : ℤ := if Even a then 1 else 0

/-- `s_a`: `a(3a-2)/4` for even `a`, `(a-1)(3a+1)/4` for odd `a`.
    Both divisions are exact on their parity branch. -/
def sOf (a : ℕ) : ℤ :=
  if Even a then (a : ℤ) * (3 * a - 2) / 4
  else ((a : ℤ) - 1) * (3 * a + 1) / 4

/-- `γ_u` for `u = 2b+1`, in `O_a` coordinates:
    even `((a-1)b + (a-2)/2) + ω_a`,
    odd  `((a-1)/2)(2b+1) + ω_a`. -/
def gammaElt (a b : ℕ) : QuadElt :=
  if Even a then ⟨(a - 1 : ℤ) * b + ((a : ℤ) - 2) / 2, 1⟩
  else ⟨((a : ℤ) - 1) / 2 * (2 * b + 1), 1⟩

/-- `γ₁ = gammaElt a 0`. -/
def gamma1 (a : ℕ) : QuadElt := gammaElt a 0

/-- `ᾱ_a`: even `(a+2)/2 - ω_a`, odd `(a+1)/2 - ω_a`.
    `N(ᾱ_a) = a²`, `Tr(ᾱ_a) = a + 1`, `γ₁² = -(a-1)·ᾱ_a`. -/
def alphaBar (a : ℕ) : QuadElt :=
  if Even a then ⟨((a : ℤ) + 2) / 2, -1⟩
  else ⟨((a : ℤ) + 1) / 2, -1⟩

/-- Cross-product `β₋ = γ_u · conj(γ₁) / (a-1)`, reconstructed
    from `γ_u·conj(γ₁) = (a-1)·β₋` with
    `β₋ = (du + 3a + 1 + (1-u)θ)/4`, `d = a-1`, `u = 2b+1`,
    converted to `O_a` coordinates:
    even `a(b+2)/2 - b·ω_a`, odd `(ab + 2a - b)/2 - b·ω_a`.
    `N(β₋) = a^(M+1)` on a solution. The `d`-part of `(γ_u)`
    never needs factoring: `β₋` is integral in `O_a` directly. -/
def betaMinus (a b : ℕ) : QuadElt :=
  if Even a then ⟨(a : ℤ) * (b + 2) / 2, -(b : ℤ)⟩
  else ⟨((a : ℤ) * b + 2 * a - b) / 2, -(b : ℤ)⟩

/-- Cross-product `β₊ = conj(γ_u) · γ₁ / (a-1)`:
    even `a(b+2)/2 - b + b·ω_a`, odd `(ab + 2a - b)/2 + b·ω_a`.
    `N(β₊) = a^(M+1)` on a solution. -/
def betaPlus (a b : ℕ) : QuadElt :=
  if Even a then ⟨(a : ℤ) * (b + 2) / 2 - b, (b : ℤ)⟩
  else ⟨((a : ℤ) * b + 2 * a - b) / 2, (b : ℤ)⟩

def powElt (r s : ℤ) (α : QuadElt) : ℕ → QuadElt
  | 0 => ⟨1, 0⟩
  | k + 1 => QuadElt.mul r s (powElt r s α k) α

/-! ## Units: `{±1}` for all `a ≥ 3`, no patches

Numeric core: `4·N(α) = Tr(α)² + (a-1)(3a+1)·y²` once
`disc = -(a-1)(3a+1)`. If `N(α) = 1` and `y ≠ 0` then
`(a-1)(3a+1) ≤ 4`, but `a ≥ 3` gives `(a-1)(3a+1) ≥ 20`.
Even branch in Jay's form: `4N = (2x+y)² + (a-1)(3a+1)y²`,
`(a-1)(3a+1) ≥ 39` for even `a ≥ 4`. Odd branch:
`N = x² + ((a-1)(3a+1)/4)y²`, coefficient `≥ 5` for odd `a ≥ 3`.
The disc identity itself is INTERFACE (`disc_eq` below) until
the parity division arithmetic is formalized. -/

theorem eq_zero_of_sq_add_lt {D x y : ℤ} (hD : D < 0)
    (h : x ^ 2 + (-D) * y ^ 2 < -D) : y = 0 := by
  by_contra hy
  have hy1 : 1 ≤ y ^ 2 := by
    have : 0 < y ^ 2 := by positivity
    omega
  have hx : 0 ≤ x ^ 2 := sq_nonneg x
  have hDpos : 0 < -D := by omega
  nlinarith [mul_le_mul_of_nonneg_left hy1 hDpos.le]

/-! ## Primitive ideals and the non-principality certificate

An ideal is represented only by what certificates need: a norm
`N ≥ 1`, a membership predicate, primitivity, and principality
as membership-equals-divisibility by some generator. Certificate
form (Jay): exhibit `μ, ν ∈ O_a`, `ν ≠ 0`, and a primitive
ideal `𝔍` with `1 < N(𝔍) < (a-1)(3a+1)/4` such that
`μ·𝔌 = ν·𝔍` as sets. If `𝔌 = (η)` then `μη = ντ`, `τ ∈ 𝔍`,
cancelling `ν` in the domain `O_a` gives `𝔍 = (τ)`, and the
norm bound forces `τ ∈ ℤ`, contradicting primitivity.
The cancellation lemma is INTERFACE (`nonprincipal_of_cert`)
until domain cancellation in `O_a` is formalized; its numeric
core is `eq_zero_of_sq_add_lt` above. -/

structure IdealCert (r s : ℤ) where
  N : ℕ
  hN : 0 < N
  mem : QuadElt → Prop
  /-- Primitivity: the only integers in `𝔍` are multiples of `N`. -/
  primitive : ∀ m : ℤ, mem ⟨m, 0⟩ → (N : ℤ) ∣ m
  /-- Norm of any member is divisible by `N`. -/
  norm_dvd : ∀ α, mem α → (N : ℤ) ∣ QuadElt.norm r s α

def IdealCert.IsPrincipal {r s : ℤ} (𝔍 : IdealCert r s) : Prop :=
  ∃ α : QuadElt, QuadElt.norm r s α = 𝔍.N ∧
    ∀ β, 𝔍.mem β ↔ ∃ γ, β = QuadElt.mul r s α γ

/-! ## `a = 6` spike data

`r = 1`, `s = 24`, `ω₆² = ω₆ - 24`, `disc = -95`.
`𝔓₂ = (2, ω₆)`: membership `x` even, norm `2`.
`𝔍 = 𝔓₂^4`: HNF basis `(16,0), (8,1)`, membership
`x ≡ 8y (mod 16)`, norm `16 < 95/4`, primitive.
`𝔓₂^8 = (8 - 3ω₆)`, `N(8-3ω₆) = 256 = 2^8`.
Jay's `(5 + 3ω₆)` is the conjugate: `(2, ω₆+1)^8 = (5+3ω₆)`.
Rule A at `a = 6`: `t₂ = ord(𝔓₂²) = 4` even, contra odd `M`;
certificate needs `𝔓₂^4` non-principal (norm `16`, and the only
elements of norm `16` are `±4`, since `x² + xy + 24y² = 16`
forces `y = 0`) plus `𝔓₂^8` principal as above. -/

def spikeP2 : IdealCert 1 24 where
  N := 2
  hN := by norm_num
  mem := fun α => 2 ∣ α.x
  primitive := fun m hm => hm
  norm_dvd := by
    intro α hα
    obtain ⟨k, hk⟩ := hα
    refine ⟨2 * k ^ 2 + k * α.y + 12 * α.y ^ 2, ?_⟩
    dsimp [QuadElt.norm]
    rw [hk]; ring

def spikeJ : IdealCert 1 24 where
  N := 16
  hN := by norm_num
  mem := fun α => (16 : ℤ) ∣ α.x - 8 * α.y
  primitive := by
    intro m hm
    simpa using hm
  norm_dvd := by
    intro α hα
    obtain ⟨k, hk⟩ := hα
    refine ⟨16 * k ^ 2 + 17 * k * α.y + 6 * α.y ^ 2, ?_⟩
    dsimp [QuadElt.norm]
    have hx : α.x = 16 * k + 8 * α.y := by linarith
    rw [hx]; ring

/-- `N(8 - 3ω₆) = 256`, generator of `𝔓₂^8` (ideal equality
    itself is INTERFACE / certificate table, HNF-verified). -/
theorem spike_gen_norm : QuadElt.norm 1 24 ⟨8, -3⟩ = 256 := by
  dsimp [QuadElt.norm]; norm_num

/-- `N(5 + 3ω₆) = 256`, generator of the conjugate prime power. -/
theorem spike_conj_gen_norm : QuadElt.norm 1 24 ⟨5, 3⟩ = 256 := by
  dsimp [QuadElt.norm]; norm_num

/-! ## INTERFACE — everything below is stated, not proved

Each field is a labelled hypothesis. Track B is done exactly
when every field is replaced by a proof. Order of attack:
(1) `disc_eq` + `gamma_identities` (parity arithmetic);
(2) `units` from `eq_zero_of_sq_add_lt`;
(3) `nonprincipal_of_cert` (domain cancellation);
(4) `aligned_eq` spike at `a = 6`, then certificate table
    for composite `a ∈ [6,39]`. -/

structure BridgeInterface (a : ℕ) (ha : 3 ≤ a) where
  /-- `disc (rOf a) (sOf a) = -(a-1)(3a+1)`, both parities.
      Hence `gcd(a, disc) = 1`: primes dividing `a` split. -/
  disc_eq : disc (rOf a) (sOf a) = -((a : ℤ) - 1) * (3 * a + 1)
  /-- Exact identities, Python-verified `a = 3..59`:
      `N(γ₁) = (a-1)a`, `N(ᾱ_a) = a²`, `γ₁² = -(a-1)ᾱ_a`,
      `Tr(ᾱ_a) = a+1`, and cross-products
      `γ_u·conj(γ₁) = (a-1)β₋`, `conj(γ_u)·γ₁ = (a-1)β₊`. -/
  gamma_identities : ∀ b : ℕ,
    QuadElt.norm (rOf a) (sOf a) (gamma1 a) = ((a : ℤ) - 1) * a ∧
    QuadElt.norm (rOf a) (sOf a) (alphaBar a) = (a : ℤ) ^ 2 ∧
    QuadElt.mul (rOf a) (sOf a) (gamma1 a) (gamma1 a)
      = ⟨-((a : ℤ) - 1) * (alphaBar a).x,
         -((a : ℤ) - 1) * (alphaBar a).y⟩ ∧
    QuadElt.trace (rOf a) (alphaBar a) = (a : ℤ) + 1 ∧
    QuadElt.mul (rOf a) (sOf a) (gammaElt a b)
        (QuadElt.conj (rOf a) (gamma1 a))
      = ⟨((a : ℤ) - 1) * (betaMinus a b).x,
         ((a : ℤ) - 1) * (betaMinus a b).y⟩ ∧
    QuadElt.mul (rOf a) (sOf a)
        (QuadElt.conj (rOf a) (gammaElt a b)) (gamma1 a)
      = ⟨((a : ℤ) - 1) * (betaPlus a b).x,
         ((a : ℤ) - 1) * (betaPlus a b).y⟩
  /-- On a solution, `N(β₋) = N(β₊) = a^(M+1)`, `M = 2k+1`.
      Every ideal touched has norm dividing a power of `a`. -/
  beta_norms : ∀ b k : ℕ,
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1) →
    QuadElt.norm (rOf a) (sOf a) (betaMinus a b)
        = (a : ℤ) ^ (2 * k + 2) ∧
    QuadElt.norm (rOf a) (sOf a) (betaPlus a b)
        = (a : ℤ) ^ (2 * k + 2)
  /-- Units are `{±1}` for all `a ≥ 3`. No exceptional cases:
      `O_a` is a proper order at `a = 5` (`ℤ[4i]`). -/
  units : ∀ ζ : QuadElt,
    QuadElt.norm (rOf a) (sOf a) ζ = 1 →
    ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩
  /-- Certificate non-principality (Jay's cancellation lemma):
      `μ·𝔌 = ν·𝔍` as sets, `ν ≠ 0`, `𝔍` primitive,
      `1 < N(𝔍)`, `4·N(𝔍) < (a-1)(3a+1)` ⟹ `𝔌` not principal. -/
  nonprincipal_of_cert : ∀ (𝔌 𝔍 : IdealCert (rOf a) (sOf a))
      (μ ν : QuadElt), ν ≠ ⟨0, 0⟩ →
    (∀ β, (∃ α, 𝔌.mem α ∧ β = QuadElt.mul (rOf a) (sOf a) μ α)
        ↔ ∃ τ, 𝔍.mem τ ∧ β = QuadElt.mul (rOf a) (sOf a) ν τ) →
    1 < 𝔍.N → 4 * (𝔍.N : ℤ) < ((a : ℤ) - 1) * (3 * a + 1) →
    ¬ 𝔌.IsPrincipal
  /-- Aligned factorization: a solution `γ_u`, `M = 2k+1`, gives
      `γ_u = ζ·γ₁·ᾱ_a^k` or its conjugate, `ζ` a unit.
      Non-aligned composite patterns are handled by the
      certificate table, not this field. -/
  aligned_eq : ∀ (b k : ℕ),
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1) →
    ∃ ζ : QuadElt, QuadElt.norm (rOf a) (sOf a) ζ = 1 ∧
      (gammaElt a b = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)) ∨
       QuadElt.conj (rOf a) (gammaElt a b)
         = QuadElt.mul (rOf a) (sOf a) ζ
          (QuadElt.mul (rOf a) (sOf a) (gamma1 a)
            (powElt (rOf a) (sOf a) (alphaBar a) k)))

/-! ## Hook to small bases

`small_bases_3_4_7.lean` exports `seqC a k ≠ ±1` for
`a ∈ {3,4,7}`, `k ≥ 2`, plus `eq_seqC`. The bridge must
produce, from `aligned_eq` + `units`, the recurrence
`c 0 = c 1 = 1`, `c (k+2) = (a+1) c (k+1) - a² c k` for the
normalized `ω`-coefficient of `γ₁·ᾱ_a^k`, with `c k = ±1`.
That production step is `qadic_aligned.lean`, NOT this file. -/

end GoormaghtighQuadBridge
