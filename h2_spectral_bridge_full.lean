import OAI.NumberTheory.Beal.Cyclic.Global
import OAI.NumberTheory.Beal.Cyclic.Local
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Factorization.Induction
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.NormNum.Prime
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Tactic.GCongr
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Analysis.Complex.ExponentialBounds
import OAI.NumberTheory.Beal.Jets.Cast
import Mathlib.Tactic.IntervalCases
import h2_t20_t21_finite
import h2_t22_y4096_ext
import h2_y_mod4_eq2_kill
import h2_frontier_62_to_2000_rq
import h2_closed_small_52
import h2_trackB_closed

/-!
# H2 spectral tail — adapter conditional on `hg : Global Shape.Local`

STATUS: COMPILE-CHECKED 2026-12-18 (Lean 4.34.1, Mathlib
`d13f23b7`, OAI modules at openai/math `d8a83e95f278`; check log
`h2_spectral_adapter_check.log`, ~8s). No `sorry`; `#print axioms`
for the three main theorems: `propext`, `Classical.choice`,
`Quot.sound` only. Every remaining obligation is a labelled field
of `AdapterInputs`, in the repo's labelled-hypothesis style, and
`hg` itself is still a hypothesis here — so this is conditional,
not LEAN-GREEN closure of R1.H2. Section 7 discharges four fields
unconditionally: `log_y_of_sol`, `gain_finite_of_sol`,
`envelope_of_sol`, `arch_of_sol` (all axiom-clean). Section 8
discharges `active_y_of_sol` (Active at `p ∣ y`, axiom-clean).
Section 9 discharges `three_X_of_sol` and `other_of_sol`
(Inactive units, axiom-clean). Remaining: `inactive_N`,
`light_D`, and `primeSum_lower`.

Desk letters: `x^2 + x + 1 = R_{2t}(y)`, `y` small base, `x` large
base, `X = 2x+1`, `D = y-1`, `N = 3y+1`, `(2y^t)^2 - D X^2 = N`.
Slice: `4 ∣ y`, `y > 2000`, `y % 12 ∈ {0, 8}`, `t ≥ 6` — the open
remainder of R1.H2 after the repo's `y ≡ 2 (mod 4)` and `y ≤ 2000`
closures. See `h2_spectral_tail_audit.md` for the mathematics and
`h2_cyclic_signatures.md` for the exact upstream signatures.

Conditional conclusion: `t ≤ 22`, and `t ≤ 21` once
`log y ≥ 8.2` (in particular `y > 3700`). With exact (unrounded)
constants the audit threshold for `t ≤ 21` is `y > ~3010`; the
rounded constants below (`slopeLB`, `radLossUB`, `constUB`) are
what this file proves from, hence the weaker stated threshold.

The hypothesis `hg : Global Shape.Local` is discharged upstream by
`global_of_spectral @Spectral.inequality localBridge`
(openai/math `d8a83e95f278`), mirroring Tariolle's
`lean/Conditional.lean`. This file deliberately does not import
the spectral inequality itself.

Imports are minimal on purpose (faster checking): no `import
Mathlib`. The local-class discharge file (jets) will additionally
import `OAI.NumberTheory.Beal.Jets.Algebra`,
`OAI.NumberTheory.Beal.Jets.Cast`, and
`OAI.NumberTheory.Beal.Cyclic.PrimeSum`; this adapter core does
not need them because the local obligations are labelled fields.
`Real.log` API, `PadicAlgCl`, `HasFiniteSupport`, and `Fintype`
arrive transitively through `Cyclic.Global`.

Credit: spectral input OpenAI openai/math `d8a83e95f278`;
oriented-bound pattern Tariolle arXiv:2612.26449v1; repo
convention credit for H2 material: Gemini (Google) Neon High —
theorem guidance.
-/

namespace GoormaghtighH2Spectral

open OAI.NumberTheory.Beal OAI.NumberTheory.Beal.Cyclic

noncomputable section

local instance : DecidableEq Qbar := Classical.decEq _

/-! ## 1. The solution slice -/

/-- A putative H2 solution on the open slice, in desk letters.
`heq` is `(y-1) * R_3(x) = y^(2t) - 1`, i.e. `R_{2t}(y) = x^2+x+1`
for `y > 1`. -/
structure Sol where
  x : ℕ
  y : ℕ
  t : ℕ
  hy : 2000 < y
  h4 : 4 ∣ y
  hmod : y % 12 = 0 ∨ y % 12 = 8
  ht : 6 ≤ t
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

/-- `D = y - 1`. -/
def D (s : Sol) : ℕ := s.y - 1

/-- `N = 3y + 1`. -/
def N (s : Sol) : ℕ := 3 * s.y + 1

/-- `X = 2x + 1`. -/
def X (s : Sol) : ℕ := 2 * s.x + 1

/-- Norm form: `(2y^t)^2 = D X^2 + N` over `ℤ`. -/
theorem norm_eq_int (s : Sol) :
    (2 * (s.y : ℤ) ^ s.t) ^ 2
      = ((s.y : ℤ) - 1) * (2 * s.x + 1) ^ 2 + (3 * s.y + 1) := by
  have hy : 1 ≤ s.y := by have := s.hy; omega
  have h := s.heq
  zify [hy, Nat.one_le_pow (2 * s.t) s.y (by omega)] at h
  have hpow : ((s.y : ℤ) ^ s.t) ^ 2 = (s.y : ℤ) ^ (2 * s.t) := by
    rw [← pow_mul, Nat.mul_comm]
  linear_combination 4 * hpow - 4 * h

/-! ## 2. The quadratic pair in `Qbar = AlgebraicClosure ℚ`

For `δ^2 = D`: `a₁ = Xδ + 2y^t`, `b₁ = Xδ - 2y^t`,
`a₁ * b₁ = -N`, `a₁ - b₁ = 4y^t`, `z₁ = a₁ / b₁`,
`z₁ - 1 = 4y^t / b₁`, `z₁ + 1 = 2Xδ / b₁`. -/

/-- `a₁ = Xδ + 2y^t`. -/
def a1 (s : Sol) (δ : Qbar) : Qbar :=
  (X s : Qbar) * δ + 2 * (s.y : Qbar) ^ s.t

/-- `b₁ = Xδ - 2y^t`. -/
def b1 (s : Sol) (δ : Qbar) : Qbar :=
  (X s : Qbar) * δ - 2 * (s.y : Qbar) ^ s.t

/-- `z₁ = a₁ / b₁`. -/
def z1 (s : Sol) (δ : Qbar) : Qbar := a1 s δ / b1 s δ

theorem a1_sub_b1 (s : Sol) (δ : Qbar) :
    a1 s δ - b1 s δ = 4 * (s.y : Qbar) ^ s.t := by
  unfold a1 b1; ring

theorem a1_add_b1 (s : Sol) (δ : Qbar) :
    a1 s δ + b1 s δ = 2 * (X s : Qbar) * δ := by
  unfold a1 b1; ring

theorem a1_mul_b1 (s : Sol) {δ : Qbar} (hδ : δ ^ 2 = ((D s : ℕ) : Qbar)) :
    a1 s δ * b1 s δ = -((N s : ℕ) : Qbar) := by
  have hy : 1 ≤ s.y := by have := s.hy; omega
  have hδ' : δ ^ 2 = (s.y : Qbar) - 1 := by
    rw [hδ]
    unfold D
    rw [Nat.cast_sub hy]
    simp
  have hnorm : (2 * (s.y : Qbar) ^ s.t) ^ 2
      = ((s.y : Qbar) - 1) * (2 * (s.x : Qbar) + 1) ^ 2
        + (3 * (s.y : Qbar) + 1) := by
    exact_mod_cast norm_eq_int s
  unfold a1 b1 X N
  push_cast
  linear_combination (2 * (s.x : Qbar) + 1) ^ 2 * hδ' - hnorm

theorem z1_sub_one (s : Sol) {δ : Qbar} (hb : b1 s δ ≠ 0) :
    z1 s δ - 1 = 4 * (s.y : Qbar) ^ s.t / b1 s δ := by
  rw [z1, div_sub_one hb, a1_sub_b1]

theorem z1_add_one (s : Sol) {δ : Qbar} (hb : b1 s δ ≠ 0) :
    z1 s δ + 1 = 2 * (X s : Qbar) * δ / b1 s δ := by
  rw [z1, div_add_one hb, a1_add_b1]

/-! ## 3. Gain function, Archimedean bound, rounded constants

`q = 7/4` throughout. Gain classes, in order (they are disjoint
by the gcd facts `gcd(2y, D) = gcd(2y, N) = gcd(D, N) =
gcd(X, 2yN) = 1`, `p ∣ D → p ∤ X`; see audit §5):

* `p ∣ y`: Active, short side, `m = t·v_p(y)` (`+2` at `p = 2`),
  `c = depth`, `d = c - 1`.
* `p ∣ N`: Inactive, `D_jet = 1`, gain `min 0 (-1 + v_p(N)/3)`.
* `p ∣ D`: Light, long side, gain `min 0 (v_p(D)/2 - 1)`.
* `p = 3` (so `y ≡ 8 (mod 12)` and `3 ∣ X`): Inactive, `-1/2`.
* else: `0` (Light at `p ∣ X`, `p ≠ 3`; Inactive elsewhere). -/

/-- Active jet depth parameter at `p ∣ y`. -/
def mActive (s : Sol) (p : Nat.Primes) : ℝ :=
  (s.t : ℝ) * (s.y.factorization p.val : ℝ)
    + if p.val = 2 then 2 else 0

/-- `c = depth(hex, p, short, mActive)`. -/
def cActive (s : Sol) (p : Nat.Primes) : ℝ :=
  Shape.hex.depth p.val true (mActive s p)

/-- The gain function `g` fed to `Global`. -/
def gain (s : Sol) (p : Nat.Primes) : ℝ :=
  if p.val ∣ s.y then
    2 * Shape.hex.vf p.val true
      + Shape.score (7 / 4) (Shape.hex.weightLog true)
          (cActive s p) (cActive s p - 1)
  else if p.val ∣ N s then
    min 0 (-1 + ((N s).factorization p.val : ℝ) / 3)
  else if p.val ∣ D s then
    min 0 (((D s).factorization p.val : ℝ) / 2 - 1)
  else if p.val = 3 then
    -1 / 2
  else
    0

/-- Archimedean bound `A = (2/3)·t·log y + (2/3)·log 4 + 1/1000`.
The `1/1000` absorbs the small embedding term; see audit §3. -/
def Aarch (s : Sol) : ℝ :=
  2 / 3 * (s.t : ℝ) * Real.log s.y + 2 / 3 * Real.log 4 + 1 / 1000

/-- Global overhead `½log 3 + max 0 (log 3 + budget (7/4))`
(`= 1.12405…`; the numeric bound is only needed when discharging
`primeSum_lower`, not in this adapter). -/
def overhead : ℝ :=
  1 / 2 * Real.log 3 + max 0 (Real.log 3 + budget (7 / 4))

/-- Rounded-down active slope `S_+(7/4) = 0.73639967…`. -/
def slopeLB : ℝ := 73639 / 100000

/-- Rounded-up radical-loss coefficient `3.40306633…`. -/
def radLossUB : ℝ := 34032 / 10000

/-- Rounded-up assembled constant (exact worst branch `2.3091…`
plus ε-losses; see audit §3). -/
def constUB : ℝ := 235 / 100

/-- Branch A (`y % 12 = 0`, so `3 ∣ y`) assembled constant.
Exact requirement from the `primeSum_lower_of_sol` proof inputs
(`overhead ≤ 113/100`, d9 log bounds) is `≈ 2.01965`; see
`drafts/spectral_branchA_p3_audit.md` §4. Margin `≈ 0.00035`. -/
def constA : ℝ := 202 / 100

/-- `hex.delta = ½log 3`. -/
theorem delta_hex : Shape.hex.delta = 1 / 2 * Real.log 3 := by
  have h : (4 : ℝ) - ((Shape.hex.e : ℕ) : ℝ) ^ 2 = 3 := by
    norm_num [Shape.e]
  rw [Shape.delta, h, Real.log_sqrt (by norm_num)]
  ring

/-! ## 4. Pure-arithmetic cutoffs

From `(slopeLB - 2/3)·t·L ≤ (7/6 + radLossUB/(2t-1))·L + constUB`
with `L = log y`: `t ≥ 23` contradicts `L ≥ 7.6` (i.e. `y > 2000`,
since `log 2000 = 7.6009…`), and `t ≥ 22` contradicts `L ≥ 8.2`. -/

private theorem cutoff_23 {t : ℕ} {L : ℝ} (ht : 23 ≤ t)
    (hL : 76 / 10 ≤ L)
    (h : (slopeLB - 2 / 3) * (t : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (t : ℝ) - 1)) * L + constUB) :
    False := by
  have htR : (23 : ℝ) ≤ t := by exact_mod_cast ht
  have hLpos : 0 < L := by linarith
  have hrad : radLossUB / (2 * (t : ℝ) - 1) ≤ radLossUB / 45 := by
    gcongr <;> norm_num [radLossUB]; linarith
  have hRHS : (7 / 6 + radLossUB / (2 * (t : ℝ) - 1)) * L + constUB
      ≤ 1243 / 1000 * L + 235 / 100 := by
    have h1 : (7 / 6 + radLossUB / (2 * (t : ℝ) - 1)) * L
        ≤ (7 / 6 + radLossUB / 45) * L :=
      mul_le_mul_of_nonneg_right (by linarith [hrad]) hLpos.le
    have h2 : (7 / 6 : ℝ) + radLossUB / 45 ≤ 1243 / 1000 := by
      norm_num [radLossUB]
    have h3 := mul_le_mul_of_nonneg_right h2 hLpos.le
    unfold constUB
    linarith
  have hLHS : (697 / 10000 : ℝ) * 23 * L
      ≤ (slopeLB - 2 / 3) * (t : ℝ) * L := by
    have h1 : (697 / 10000 : ℝ) ≤ slopeLB - 2 / 3 := by
      norm_num [slopeLB]
    have h2 : (23 : ℝ) * L ≤ (t : ℝ) * L :=
      mul_le_mul_of_nonneg_right htR hLpos.le
    calc (697 / 10000 : ℝ) * 23 * L = (697 / 10000) * (23 * L) := by
          ring
      _ ≤ (slopeLB - 2 / 3) * ((t : ℝ) * L) :=
          mul_le_mul h1 h2 (by positivity) (by linarith)
      _ = (slopeLB - 2 / 3) * (t : ℝ) * L := by ring
  have := le_trans hLHS (le_trans h hRHS)
  linarith

private theorem cutoff_22 {t : ℕ} {L : ℝ} (ht : 22 ≤ t)
    (hL : 82 / 10 ≤ L)
    (h : (slopeLB - 2 / 3) * (t : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (t : ℝ) - 1)) * L + constUB) :
    False := by
  have htR : (22 : ℝ) ≤ t := by exact_mod_cast ht
  have hLpos : 0 < L := by linarith
  have hrad : radLossUB / (2 * (t : ℝ) - 1) ≤ radLossUB / 43 := by
    gcongr <;> norm_num [radLossUB]; linarith
  have hRHS : (7 / 6 + radLossUB / (2 * (t : ℝ) - 1)) * L + constUB
      ≤ 1246 / 1000 * L + 235 / 100 := by
    have h1 : (7 / 6 + radLossUB / (2 * (t : ℝ) - 1)) * L
        ≤ (7 / 6 + radLossUB / 43) * L :=
      mul_le_mul_of_nonneg_right (by linarith [hrad]) hLpos.le
    have h2 : (7 / 6 : ℝ) + radLossUB / 43 ≤ 1246 / 1000 := by
      norm_num [radLossUB]
    have h3 := mul_le_mul_of_nonneg_right h2 hLpos.le
    unfold constUB
    linarith
  have hLHS : (697 / 10000 : ℝ) * 22 * L
      ≤ (slopeLB - 2 / 3) * (t : ℝ) * L := by
    have h1 : (697 / 10000 : ℝ) ≤ slopeLB - 2 / 3 := by
      norm_num [slopeLB]
    have h2 : (22 : ℝ) * L ≤ (t : ℝ) * L :=
      mul_le_mul_of_nonneg_right htR hLpos.le
    calc (697 / 10000 : ℝ) * 22 * L = (697 / 10000) * (22 * L) := by
          ring
      _ ≤ (slopeLB - 2 / 3) * ((t : ℝ) * L) :=
          mul_le_mul h1 h2 (by positivity) (by linarith)
      _ = (slopeLB - 2 / 3) * (t : ℝ) * L := by ring
  have := le_trans hLHS (le_trans h hRHS)
  linarith


/-- Pure-arithmetic cutoff at `t = 19`: the master inequality
forces `L < 36`. Exact coefficients: LHS `397423/300000`,
RHS `174637/138750`, difference `733691/11100000`, so
`L ≤ 26085000/733691 = 35.5531... < 36`. -/
private theorem cutoff_19 {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB) :
    L < 36 := by
  have h' : (733691 / 11100000 : ℝ) * L ≤ 235 / 100 := by
    have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constUB)
        = (733691 / 11100000 : ℝ) * L - 235 / 100 := by
      unfold slopeLB radLossUB constUB
      ring
    linarith
  linarith

/-! ## 5. Labelled adapter obligations -/

/-- Pure-arithmetic cutoff at `t = 20` on Branch A: difference
`1827/13000`, so `L ≤ 26260/1827 = 14.37328…`. -/
private theorem cutoff_20_branchA {L : ℝ}
    (h : (slopeLB - 2 / 3) * (20 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (20 : ℝ) - 1)) * L + constA) :
    L ≤ 26260 / 1827 := by
  have h' : (1827 / 13000 : ℝ) * L ≤ 202 / 100 := by
    have heq : (slopeLB - 2 / 3) * (20 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (20 : ℝ) - 1)) * L + constA)
        = (1827 / 13000 : ℝ) * L - 202 / 100 := by
      unfold slopeLB radLossUB constA
      ring
    linarith
  linarith

/-- Pure-arithmetic cutoff at `t = 21` on Branch A: difference
`2638577/12300000`, so `L ≤ 24846000/2638577 = 9.41643…`. -/
private theorem cutoff_21_branchA {L : ℝ}
    (h : (slopeLB - 2 / 3) * (21 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (21 : ℝ) - 1)) * L + constA) :
    L ≤ 24846000 / 2638577 := by
  have h' : (2638577 / 12300000 : ℝ) * L ≤ 202 / 100 := by
    have heq : (slopeLB - 2 / 3) * (21 : ℝ) * L
        - ((7 / 6 + radLossUB / (2 * (21 : ℝ) - 1)) * L + constA)
        = (2638577 / 12300000 : ℝ) * L - 202 / 100 := by
      unfold slopeLB radLossUB constA
      ring
    linarith
  linarith

/-! Every field is a hypothesis to be discharged in later files,
never an axiom. The five local fields are split by prime class
so each can be proved independently; each must also give
`padMin = 0` (i.e. `min (padVal (σ a₁)) (padVal (σ b₁)) = 0`,
from `a₁b₁ = -N`). Note `σ a₁ / σ b₁` is the image of `z₁`
under `σ`, so each field covers both orientations
`z₁, z₁⁻¹` as `σ` varies. -/

/-- Remaining obligations for the spectral adapter at one
solution `s`. -/
structure AdapterInputs (s : Sol) : Prop where
  /-- Active class `p ∣ y`: `JBound (σ z₁ - 1) m (m-1)` with
  `m = mActive s p`, then `Shape.Local.active true (cActive s p)
  (cActive s p - 1)`. Includes `p = 2` (`m = t·v₂(y)+2`) and
  `p = 3` depth/vf accounting. -/
  active_y : ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → p.val ∣ s.y →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0
  /-- Inactive class `p ∣ N`: `JExact (σ z₁) m (m-1)`,
  `|m| = v_p(N)`, via the Hensel/derivation lift on
  `p^k u₀² ∓ 4y^t u₀ + N/p^k = 0`; then
  `Shape.Local.inactive` with `D_jet = 1`. -/
  inactive_N : ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      p.val ∣ N s →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0
  /-- Light class `p ∣ D`: `JBound (σ z₁ + 1) (v_p(D)/2)
  (v_p(D)/2 - 1)`; then `Shape.Local.light false`. -/
  light_D : ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      ¬ p.val ∣ N s → p.val ∣ D s →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0
  /-- `p = 3` off the `y`/`N`/`D` classes: then `y ≡ 8 (mod 12)`
  and `3 ∣ X`; Inactive with `JExact (σ z₁) 0 0`, gain `-1/2`. -/
  three_X : ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      ¬ p.val ∣ N s → ¬ p.val ∣ D s → p.val = 3 →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0
  /-- Remaining primes: gain `0`. Light false at `p ∣ X`
  (`p ≠ 3`), Inactive `JExact (σ z₁) 0 0` elsewhere. -/
  other : ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      ¬ p.val ∣ N s → ¬ p.val ∣ D s → p.val ≠ 3 →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0
  /-- Archimedean: every complex embedding sends `δ` to `±√D`
  (real), so `{|σ a₁|, |σ b₁|} = {X√D + 2y^t, N / (X√D + 2y^t)}`
  up to order. Exponent `(2:ℝ)/3` is `2 / Shape.hex.n`. -/
  arch : ∀ (σ : Qbar →+* ℂ) (δ : Qbar),
      δ ^ 2 = ((D s : ℕ) : Qbar) →
      Real.log (‖σ (a1 s δ)‖ ^ ((2 : ℝ) / 3)
        + ‖σ (b1 s δ)‖ ^ ((2 : ℝ) / 3)) ≤ Aarch s
  /-- Envelope: `R = {z₁, z₁⁻¹}` inverse-stable w.r.t. any hex
  root `w`, avoiding `0, 1, -1`, with `R.card = 2`. Via
  `∀ σ, σ z₁ = z₁ ∨ σ z₁ = z₁⁻¹` (`D` non-square on this slice:
  `D ≡ 11 (mod 12)` if `y ≡ 0`, leaf H2 `¬IsSquare (y-1)` if
  `y ≡ 8`). -/
  envelope : ∀ (w : Qbar), Shape.hex.Root w → ∀ (δ : Qbar),
      δ ^ 2 = ((D s : ℕ) : Qbar) →
      inverseStable w {z1 s δ, (z1 s δ)⁻¹}
        ∧ (∀ t ∈ ({z1 s δ, (z1 s δ)⁻¹} : Finset Qbar),
            t ≠ 0 ∧ t ≠ 1 ∧ t ≠ -1)
        ∧ ({z1 s δ, (z1 s δ)⁻¹} : Finset Qbar).card = 2
  /-- Finite support: `gain s p ≠ 0` only for `p ∣ 2yDNX` or
  `p = 3`. -/
  gain_finite : (gain s).HasFiniteSupport
  /-- Prime-sum assembly (audit §3): active gain minus
  `N`/`D`/`3` costs, with branch-exclusive `p = 3` accounting,
  `p = 2` gain `+2·S₊·log 2`, and ε-losses absorbed into
  `constUB`. Stated so that combining with the `Global`
  conclusion is pure `linarith`. -/
  primeSum_lower :
    slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (constUB - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s)
  /-- `log y ≥ 7.6` from `y > 2000` (`log 2000 = 7.6009…`).
  Numeric obligation; discharge via `Real.log` bounds. -/
  log_y : 76 / 10 ≤ Real.log s.y

/-- Assemble the five local classes. -/
theorem local_of_inputs (s : Sol) (H : AdapterInputs s)
    (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val) (δ : Qbar)
    (hδ : δ ^ 2 = ((D s : ℕ) : Qbar)) :
    Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
        (gain s p)
      ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0 := by
  by_cases h1 : p.val ∣ s.y
  · exact H.active_y p σ δ hδ h1
  by_cases h2 : p.val ∣ N s
  · exact H.inactive_N p σ δ hδ h1 h2
  by_cases h3 : p.val ∣ D s
  · exact H.light_D p σ δ hδ h1 h2 h3
  by_cases h4 : p.val = 3
  · exact H.three_X p σ δ hδ h1 h2 h3 h4
  · exact H.other p σ δ hδ h1 h2 h3 h4

/-! ## 6. Main conditional theorems -/

/-- The spectral inequality for one solution, conditional on
`hg : Global Shape.Local` and the labelled adapter inputs.
Instantiation: `s = hex`, `ι = Unit`, `a = a₁`, `b = b₁`,
`q = 7/4`, `cap = 0`, `R = {z₁, z₁⁻¹}`. -/
theorem spectral_ineq_of_primeSum_lower (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s) {C : ℝ}
    (hlower : slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (C - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s)) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + C := by
  obtain ⟨u, hu⟩ := IsAlgClosed.exists_pow_nat_eq
    (-3 : Qbar) (by norm_num : 0 < 2)
  set w : Qbar := (u - 1) / 2 with hw_def
  have hw : Shape.hex.Root w := by
    unfold Shape.Root Shape.e
    norm_num
    rw [hw_def]
    linear_combination hu / 4
  obtain ⟨δ, hδ⟩ := IsAlgClosed.exists_pow_nat_eq
    (((D s : ℕ) : Qbar)) (by norm_num : 0 < 2)
  obtain ⟨henv, havoid, hcard⟩ := H.envelope w hw δ hδ
  have hnine : 9 + primeSum (fun _ : Nat.Primes => (0 : ℝ))
      ≤ Aarch s := by
    have hps : primeSum (fun _ : Nat.Primes => (0 : ℝ)) = 0 := by
      simp [primeSum]
    rw [hps, add_zero]
    unfold Aarch
    have htR : (6 : ℝ) ≤ s.t := by exact_mod_cast s.ht
    have hlog4 : 0 ≤ Real.log 4 := Real.log_nonneg (by norm_num)
    have htL : 6 * Real.log s.y ≤ (s.t : ℝ) * Real.log s.y :=
      mul_le_mul_of_nonneg_right htR (by linarith [H.log_y])
    linarith [H.log_y]
  have h := hg Shape.hex w {z1 s δ, (z1 s δ)⁻¹}
    (fun _ : Unit => a1 s δ) (fun _ : Unit => b1 s δ)
    (7 / 4) (Aarch s) (gain s) (fun _ : Nat.Primes => (0 : ℝ))
    hw henv havoid
    (by intro i; show a1 s δ / b1 s δ ∈ _; rw [← z1]
        exact Finset.mem_insert_self _ _)
    (by norm_num)
    H.gain_finite
    Function.hasFiniteSupport_zero
    (by intro i σ; exact H.arch σ δ hδ)
    (by
      intro p σ
      obtain ⟨hloc, hpad⟩ := local_of_inputs s H p σ δ hδ
      refine ⟨fun _ : Unit => gain s p, fun i => ⟨hloc, by simp [hpad]⟩,
        ?_⟩
      simp [hpad])
    hnine
  -- `h : primeSum (gain s) ≤ Aarch s + hex.delta
  --        + max 0 (log (hex.n * R.card / 2) + budget (7/4))`
  rw [delta_hex, hcard] at h
  have hn : Shape.hex.n = 3 := rfl
  rw [hn] at h
  norm_num at h
  unfold Aarch at h
  unfold overhead at hlower
  linarith

/-- The spectral inequality for one solution, conditional on
`hg : Global Shape.Local` and the labelled adapter inputs.
Statement unchanged from before the Branch A refactor. -/
theorem spectral_ineq_of_global (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constUB :=
  spectral_ineq_of_primeSum_lower hg s H H.primeSum_lower

/-- Tail bound on the whole open remainder: `t ≤ 22`. -/
theorem t_le_22_of_global (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s) : s.t ≤ 22 := by
  by_contra hcon
  push Not at hcon
  exact cutoff_23 (by omega) H.log_y
    (spectral_ineq_of_global hg s H)

/-- Sharper tail bound once `log y ≥ 8.2` (e.g. `y > 3700`):
`t ≤ 21`. On `y ≡ 8 (mod 12)` this leaves `t ∈ {7, 13, 19}`
given every prime factor of `t` is `≡ 1 (mod 6)` (leaf H2). -/
theorem t_le_21_of_global (hg : Global Shape.Local)
    (s : Sol) (H : AdapterInputs s)
    (hlog : 82 / 10 ≤ Real.log s.y) : s.t ≤ 21 := by
  by_contra hcon
  push Not at hcon
  exact cutoff_22 (by omega) hlog
    (spectral_ineq_of_global hg s H)


/-! ## 7. Discharging the easy `AdapterInputs` fields -/

/-- `log_y`: `log y ≥ log 2000 > 7.6`, via
`log 2048 = 11 log 2` and `log(2048/2000) ≤ 0.024`. -/
theorem log_y_of_sol (s : Sol) : 76 / 10 ≤ Real.log s.y := by
  have h2000 : (76 / 10 : ℝ) ≤ Real.log 2000 := by
    have h1 : Real.log 2048 = 11 * Real.log 2 := by
      rw [show (2048 : ℝ) = 2 ^ 11 by norm_num, Real.log_pow]
      norm_num
    have h2 : Real.log (2048 / 2000) ≤ 24 / 1000 := by
      have h := Real.log_le_sub_one_of_pos
        (show (0 : ℝ) < 2048 / 2000 by norm_num)
      linarith
    have h3 : Real.log (2048 / 2000)
        = Real.log 2048 - Real.log 2000 := by
      rw [Real.log_div (by norm_num) (by norm_num)]
    have h4 := Real.log_two_gt_d9
    linarith
  refine le_trans h2000 ?_
  apply Real.log_le_log (by norm_num)
  exact_mod_cast s.hy.le

/-- `gain_finite`: `gain s p ≠ 0` only for `p ∣ y·N·D·3`. -/
theorem gain_finite_of_sol (s : Sol) :
    (gain s).HasFiniteSupport := by
  have hy : 0 < s.y := by have := s.hy; omega
  have hN : 0 < N s := by unfold N; omega
  have hD : 0 < D s := by unfold D; have := s.hy; omega
  have hM : s.y * N s * D s * 3 ≠ 0 := by positivity
  apply Set.Finite.subset
    (s := {p : Nat.Primes | p.val ∣ s.y * N s * D s * 3})
  · have hfin : ((fun p : Nat.Primes => p.val) ⁻¹'
        ↑(Nat.divisors (s.y * N s * D s * 3)) :
        Set Nat.Primes).Finite :=
      Set.Finite.preimage
        (by intro a _ b _ h; apply Subtype.ext; exact h)
        (Nat.divisors _).finite_toSet
    apply hfin.subset
    intro p hp
    simp only [Set.mem_ofPred_eq] at hp
    simp only [Set.mem_preimage, Finset.mem_coe, Nat.mem_divisors]
    exact ⟨hp, hM⟩
  · intro p hp
    simp only [Function.support, Set.mem_ofPred_eq] at hp
    by_contra hnot
    simp only [Set.mem_ofPred_eq] at hnot
    have h1 : ¬ p.val ∣ s.y := fun h =>
      hnot (Dvd.dvd.mul_right (Dvd.dvd.mul_right
        (Dvd.dvd.mul_right h (N s)) (D s)) 3)
    have h2 : ¬ p.val ∣ N s := fun h =>
      hnot (Dvd.dvd.mul_right (Dvd.dvd.mul_right
        (dvd_mul_of_dvd_right h (s.y)) (D s)) 3)
    have h3 : ¬ p.val ∣ D s := fun h =>
      hnot (Dvd.dvd.mul_right
        (dvd_mul_of_dvd_right h (s.y * N s)) 3)
    have h4 : p.val ≠ 3 := fun h =>
      hnot (h ▸ dvd_mul_left p.val _)
    unfold gain at hp
    simp [h1, h2, h3, h4] at hp

/-- `envelope`: `σ z₁ ∈ {z₁, z₁⁻¹}` for every `σ`, since
`σ δ = ±δ`; the root `w` is irrelevant. -/
theorem envelope_of_sol (s : Sol) :
    ∀ (w : Qbar), Shape.hex.Root w → ∀ (δ : Qbar),
      δ ^ 2 = ((D s : ℕ) : Qbar) →
      inverseStable w {z1 s δ, (z1 s δ)⁻¹}
        ∧ (∀ t ∈ ({z1 s δ, (z1 s δ)⁻¹} : Finset Qbar),
            t ≠ 0 ∧ t ≠ 1 ∧ t ≠ -1)
        ∧ ({z1 s δ, (z1 s δ)⁻¹} : Finset Qbar).card = 2 := by
  intro w _hw δ hδ
  have hy : 0 < s.y := by have := s.hy; omega
  have hD : 0 < D s := by unfold D; have := s.hy; omega
  have hN : 0 < N s := by unfold N; omega
  have hδ0 : δ ≠ 0 := by
    intro h
    rw [h] at hδ
    simp at hδ
    have : D s = 0 := by exact_mod_cast hδ.symm
    exact hD.ne' this
  have hab := a1_mul_b1 s hδ
  have ha0 : a1 s δ ≠ 0 := by
    intro h
    rw [h, zero_mul] at hab
    have hcast : ((N s : ℕ) : Qbar) = 0 := by
      linear_combination hab
    have : N s = 0 := by exact_mod_cast hcast
    exact hN.ne' this
  have hb0 : b1 s δ ≠ 0 := by
    intro h
    rw [h, mul_zero] at hab
    have hcast : ((N s : ℕ) : Qbar) = 0 := by
      linear_combination hab
    have : N s = 0 := by exact_mod_cast hcast
    exact hN.ne' this
  have hz0 : z1 s δ ≠ 0 := div_ne_zero ha0 hb0
  have hz1 : z1 s δ ≠ 1 := by
    intro h
    rw [z1, div_eq_one_iff_eq hb0] at h
    have hsub := a1_sub_b1 s δ
    rw [h, sub_self] at hsub
    have : (4 : Qbar) * (s.y : Qbar) ^ s.t = 0 := hsub.symm
    simp [hy.ne'] at this
  have hzneg1 : z1 s δ ≠ -1 := by
    intro h
    have h' : a1 s δ = -b1 s δ := by
      rw [z1, div_eq_iff hb0] at h
      linear_combination h
    have hadd := a1_add_b1 s δ
    rw [h'] at hadd
    simp at hadd
    rcases hadd with hX | hδ'
    · have : X s = 0 := by exact_mod_cast hX
      unfold X at this
      omega
    · exact hδ0 hδ'
  have hσz : ∀ σ : Qbar →+* Qbar,
      σ (z1 s δ) = z1 s δ ∨ σ (z1 s δ) = (z1 s δ)⁻¹ := by
    intro σ
    have hσδ : σ δ = δ ∨ σ δ = -δ := by
      have h : (σ δ) ^ 2 = δ ^ 2 := by
        rw [← map_pow, hδ]
        simp
      exact sq_eq_sq_iff_eq_or_eq_neg.mp h
    have hσa : σ (a1 s δ) = (X s : Qbar) * σ δ
        + 2 * (s.y : Qbar) ^ s.t := by
      unfold a1
      simp [map_add, map_mul, map_pow, map_natCast, map_ofNat]
    have hσb : σ (b1 s δ) = (X s : Qbar) * σ δ
        - 2 * (s.y : Qbar) ^ s.t := by
      unfold b1
      simp [map_sub, map_mul, map_pow, map_natCast, map_ofNat]
    have hσz' : σ (z1 s δ) = σ (a1 s δ) / σ (b1 s δ) := by
      rw [z1, map_div₀]
    rcases hσδ with h | h
    · left
      rw [hσz', hσa, hσb, h]
      rfl
    · right
      rw [hσz', hσa, hσb, h]
      have e1 : (X s : Qbar) * -δ + 2 * (s.y : Qbar) ^ s.t
          = -b1 s δ := by unfold b1; ring
      have e2 : (X s : Qbar) * -δ - 2 * (s.y : Qbar) ^ s.t
          = -a1 s δ := by unfold a1; ring
      rw [e1, e2, neg_div_neg_eq, z1, inv_div]
  refine ⟨?_, ?_, ?_⟩
  · intro t ht σ
    simp only [Finset.mem_insert, Finset.mem_singleton] at ht
    have hmem : σ t ∈ ({z1 s δ, (z1 s δ)⁻¹} : Finset Qbar)
        ∧ (σ t)⁻¹ ∈ ({z1 s δ, (z1 s δ)⁻¹} : Finset Qbar) := by
      rcases ht with rfl | rfl
      · rcases hσz σ with h | h <;> rw [h] <;> simp
      · rw [map_inv₀]
        rcases hσz σ with h | h <;> rw [h] <;> simp
    exact ⟨fun _ => hmem.1, fun _ => hmem.2⟩
  · intro t ht
    simp only [Finset.mem_insert, Finset.mem_singleton] at ht
    rcases ht with rfl | rfl
    · exact ⟨hz0, hz1, hzneg1⟩
    · refine ⟨inv_ne_zero hz0, ?_, ?_⟩
      · exact fun h => hz1 (by
          simpa using congrArg Inv.inv h)
      · intro h
        apply hzneg1
        have := congrArg Inv.inv h
        simpa using this
  · apply Finset.card_pair
    intro h
    have h2 : (z1 s δ) ^ 2 = 1 := by
      have hmul := congrArg (· * z1 s δ) h
      rw [inv_mul_cancel₀ hz0] at hmul
      rw [sq]
      exact hmul
    rcases sq_eq_one_iff.mp h2 with h' | h'
    · exact hz1 h'
    · exact hzneg1 h'


/-- `arch`: `σ δ = ±√D` (real), so
`{‖σ a₁‖, ‖σ b₁‖} = {A + B, A - B}` with `A = 2y^t`,
`B = X√D`, `A² - B² = N`, hence `A - B ≤ 1` and
`A + B ≤ 2A = 4y^t`. Then
`log((4y^t)^{2/3} + 1) ≤ (2/3)(log 4 + t log y) + 1/1000`
since `(4y^t)^{2/3} ≥ 1000`. -/
theorem arch_of_sol (s : Sol) :
    ∀ (σ : Qbar →+* ℂ) (δ : Qbar),
      δ ^ 2 = ((D s : ℕ) : Qbar) →
      Real.log (‖σ (a1 s δ)‖ ^ ((2 : ℝ) / 3)
        + ‖σ (b1 s δ)‖ ^ ((2 : ℝ) / 3)) ≤ Aarch s := by
  intro σ δ hδ
  have hy : 0 < s.y := by have := s.hy; omega
  have hyR : (2000 : ℝ) < s.y := by exact_mod_cast s.hy
  have hD : 0 < D s := by unfold D; have := s.hy; omega
  have hDR : (0 : ℝ) < D s := by exact_mod_cast hD
  -- `σ δ` is real, `±√D`
  have hσδ2 : (σ δ) ^ 2 = ((D s : ℕ) : ℂ) := by
    rw [← map_pow, hδ]
    simp
  have hre : (σ δ).re ^ 2 - (σ δ).im ^ 2 = (D s : ℝ) := by
    have h := congrArg Complex.re hσδ2
    simp [pow_two, Complex.mul_re] at h
    linarith [h]
  have him : (σ δ).im = 0 := by
    have him2 : 2 * (σ δ).re * (σ δ).im = 0 := by
      have h := congrArg Complex.im hσδ2
      simp [pow_two, Complex.mul_im] at h
      linarith [h]
    rcases mul_eq_zero.mp him2 with h1 | h1
    · rcases mul_eq_zero.mp h1 with h2 | h2
      · norm_num at h2
      · have h3 : (σ δ).im ^ 2 = -(D s : ℝ) := by
          rw [h2] at hre
          linarith
        nlinarith [sq_nonneg (σ δ).im]
    · exact h1
  have hre2 : (σ δ).re ^ 2 = (D s : ℝ) := by
    rw [him] at hre
    simpa using hre
  have hz : σ δ = ((σ δ).re : ℂ) := by
    rw [← Complex.re_add_im (σ δ), him]
    simp
  set r : ℝ := (σ δ).re with hr
  have hr_abs : |r| = Real.sqrt (D s) := by
    rw [← hre2, Real.sqrt_sq_eq_abs]
  -- abbreviations
  set A : ℝ := 2 * (s.y : ℝ) ^ s.t with hA
  set B : ℝ := (X s : ℝ) * Real.sqrt (D s) with hB
  set M : ℝ := 4 * (s.y : ℝ) ^ s.t with hM
  have hApos : 0 < A := by
    rw [hA]
    positivity
  have hBnn : 0 ≤ B := by
    rw [hB]
    positivity
  have hMpos : 0 < M := by
    rw [hM]
    positivity
  have hMeq : M = 2 * A := by rw [hM, hA]; ring
  -- norm equation over `ℝ`: `A² - B² = N`
  have hnormR : A ^ 2 - B ^ 2 = (N s : ℝ) := by
    have h := norm_eq_int s
    have hR : (2 * (s.y : ℝ) ^ s.t) ^ 2
        = ((s.y : ℝ) - 1) * (2 * s.x + 1) ^ 2
          + (3 * s.y + 1) := by exact_mod_cast h
    have hDcast : ((D s : ℕ) : ℝ) = (s.y : ℝ) - 1 := by
      unfold D
      rw [Nat.cast_sub (by omega : 1 ≤ s.y)]
      simp
    rw [hA, hB, hDcast]
    unfold N X
    push_cast
    have hsqrt : Real.sqrt ((s.y : ℝ) - 1) ^ 2
        = (s.y : ℝ) - 1 :=
      Real.sq_sqrt (by linarith)
    nlinarith [hR, hsqrt]
  have hBle : B ≤ A := by
    have h : B ^ 2 ≤ A ^ 2 := by
      have hN : (0 : ℝ) ≤ N s := by positivity
      linarith [hnormR]
    have := abs_le_of_sq_le_sq h hApos.le
    rwa [abs_of_nonneg hBnn] at this
  have hBlt : B < A := by
    by_contra hcon
    push Not at hcon
    have hAB : A = B := le_antisymm hcon hBle
    rw [hAB] at hnormR
    simp at hnormR
    have hNpos : (0 : ℝ) < N s := by
      have : 0 < N s := by unfold N; omega
      exact_mod_cast this
    linarith [hnormR, hNpos]
  have hNleA : (N s : ℝ) ≤ A := by
    have hpow : (s.y : ℝ) ^ 2 ≤ (s.y : ℝ) ^ s.t :=
      pow_le_pow_right₀ (by linarith) (by have := s.ht; omega)
    rw [hA]
    unfold N
    push_cast
    nlinarith [hpow, hyR]
  have hAminusB : A - B ≤ 1 := by
    by_contra hcon
    push Not at hcon
    have hprod : (A - B) * (A + B) = (N s : ℝ) := by
      have : (A - B) * (A + B) = A ^ 2 - B ^ 2 := by ring
      rw [this, hnormR]
    have hlt : (1 : ℝ) * (A + B) < (A - B) * (A + B) :=
      mul_lt_mul_of_pos_right hcon (by linarith)
    rw [hprod] at hlt
    linarith [hNleA, hBnn]
  -- norms of `σ a₁`, `σ b₁`
  have hσa : σ (a1 s δ) = (((X s : ℝ) * r + A : ℝ) : ℂ) := by
    unfold a1
    simp [map_add, map_mul, map_pow, map_natCast, map_ofNat, hz, hA]
  have hσb : σ (b1 s δ) = (((X s : ℝ) * r - A : ℝ) : ℂ) := by
    unfold b1
    simp [map_sub, map_mul, map_pow, map_natCast, map_ofNat, hz, hA]
  have hXr : (X s : ℝ) * r = B ∨ (X s : ℝ) * r = -B := by
    rcases (abs_eq (Real.sqrt_nonneg _)).mp hr_abs with h | h
    · left
      rw [hB, h]
    · right
      rw [hB, h]
      ring
  have hsum : ‖σ (a1 s δ)‖ ^ ((2 : ℝ) / 3)
      + ‖σ (b1 s δ)‖ ^ ((2 : ℝ) / 3)
      ≤ M ^ ((2 : ℝ) / 3) + 1 := by
    have hbig : (A + B) ^ ((2 : ℝ) / 3) ≤ M ^ ((2 : ℝ) / 3) := by
      apply Real.rpow_le_rpow (by linarith) _ (by norm_num)
      rw [hMeq]
      linarith [hBle]
    have hsmall : (A - B) ^ ((2 : ℝ) / 3) ≤ 1 := by
      have h := Real.rpow_le_rpow (by linarith [hBle]) hAminusB
        (show (0 : ℝ) ≤ 2 / 3 by norm_num)
      rwa [Real.one_rpow] at h
    rw [hσa, hσb, Complex.norm_real, Complex.norm_real,
      Real.norm_eq_abs, Real.norm_eq_abs]
    rcases hXr with h | h <;> rw [h]
    · have e1 : |B + A| = A + B := by
        rw [abs_of_nonneg (by linarith)]
        ring
      have e2 : |B - A| = A - B := by
        rw [abs_of_nonpos (by linarith)]
        ring
      rw [e1, e2]
      linarith [hbig, hsmall]
    · have e1 : |-B + A| = A - B := by
        rw [abs_of_nonneg (by linarith)]
        ring
      have e2 : |-B - A| = A + B := by
        rw [abs_of_nonpos (by linarith)]
        ring
      rw [e1, e2]
      linarith [hbig, hsmall]
  have hsumpos : 0 < ‖σ (a1 s δ)‖ ^ ((2 : ℝ) / 3)
      + ‖σ (b1 s δ)‖ ^ ((2 : ℝ) / 3) := by
    apply add_pos_of_nonneg_of_pos
      (Real.rpow_nonneg (norm_nonneg _) _)
    apply Real.rpow_pos_of_pos
    rw [hσb, Complex.norm_real, Real.norm_eq_abs]
    rcases hXr with h | h <;> rw [h]
    · rw [abs_pos]
      intro hcon
      linarith [hBlt, hApos]
    · rw [abs_pos]
      intro hcon
      linarith [hBnn, hApos]
  -- `(4y^t)^{2/3} ≥ 1000`
  have h1000 : (1000 : ℝ) ≤ M ^ ((2 : ℝ) / 3) := by
    by_contra hcon
    push Not at hcon
    have hcube : (M ^ ((2 : ℝ) / 3)) ^ 3 < (1000 : ℝ) ^ 3 :=
      pow_lt_pow_left₀ hcon (Real.rpow_nonneg hMpos.le _) (by norm_num)
    have hcube_eq : (M ^ ((2 : ℝ) / 3)) ^ 3 = M ^ 2 := by
      rw [← Real.rpow_natCast, ← Real.rpow_mul hMpos.le]
      norm_num
    rw [hcube_eq] at hcube
    have hpow : (s.y : ℝ) ^ 2 ≤ (s.y : ℝ) ^ s.t :=
      pow_le_pow_right₀ (by linarith) (by have := s.ht; omega)
    have hMge : (16000000 : ℝ) ≤ M := by
      rw [hM]
      nlinarith [hpow, hyR, sq_nonneg ((s.y : ℝ) - 2000)]
    have hM2 : (1000 : ℝ) ^ 3 ≤ M ^ 2 := by
      have h := pow_le_pow_left₀ (by norm_num : (0 : ℝ) ≤ 16000000)
        hMge 2
      norm_num at h ⊢
      linarith [h]
    linarith [hcube, hM2]
  -- logarithm bound
  have hlog : Real.log (M ^ ((2 : ℝ) / 3) + 1)
      ≤ 2 / 3 * (Real.log 4 + s.t * Real.log s.y) + 1 / 1000 := by
    have hMrpow_pos : 0 < M ^ ((2 : ℝ) / 3) :=
      Real.rpow_pos_of_pos hMpos _
    have hfactor : M ^ ((2 : ℝ) / 3) + 1
        = M ^ ((2 : ℝ) / 3) * (1 + (M ^ ((2 : ℝ) / 3))⁻¹) := by
      field_simp
    have hlogM : Real.log M
        = Real.log 4 + s.t * Real.log s.y := by
      rw [hM, Real.log_mul (by norm_num)
        (by positivity : (s.y : ℝ) ^ s.t ≠ 0), Real.log_pow]
    have hu : (M ^ ((2 : ℝ) / 3))⁻¹ ≤ 1 / 1000 := by
      have h := inv_anti₀ (by norm_num : (0 : ℝ) < 1000) h1000
      norm_num at h ⊢
      linarith [h]
    have hlog1u : Real.log (1 + (M ^ ((2 : ℝ) / 3))⁻¹)
        ≤ 1 / 1000 := by
      have h := Real.log_le_sub_one_of_pos
        (show (0 : ℝ) < 1 + (M ^ ((2 : ℝ) / 3))⁻¹ by positivity)
      linarith [h, hu]
    rw [hfactor, Real.log_mul hMrpow_pos.ne' (by positivity),
      Real.log_rpow hMpos, hlogM]
    linarith [hlog1u]
  refine le_trans (Real.log_le_log hsumpos hsum) ?_
  unfold Aarch
  linarith [hlog]


/-! ## 8. Local classes: Active at `p ∣ y`

Key jet facts. For `p ∤ D`, `σ δ` is a unit with
`JExact (σ δ) 0 (-v_p(2))`: from `JExact (D : PadicAlgCl p) 0 0`
(the `JBound.natCast` derivative bound `0`, not the weaker
`JExact.natCast` bound `-1`) via `JExact.of_pow`. The loss
`v_p(2) ≤ 1` is exactly absorbed by the `+2` in `mActive` at
`p = 2`. -/

/-- `JExact (σ δ) 0 (-v_p(2))` when `p ∤ D`. -/
theorem jexact_sigma_delta (s : Sol) (p : Nat.Primes)
    (σ : Qbar →+* PadicAlgCl p.val) (δ : Qbar)
    (hδ : δ ^ 2 = ((D s : ℕ) : Qbar)) (hpD : ¬ p.val ∣ D s) :
    JExact (σ δ) 0 (-(padicValNat p.val 2 : ℝ)) := by
  have : Fact p.val.Prime := ⟨p.property⟩
  have hDne : D s ≠ 0 := by
    unfold D
    have := s.hy
    omega
  have hJ : JExact ((D s : ℕ) : PadicAlgCl p.val) 0 0 := by
    apply (JBound.natCast (D s)).exact
    have h := VExact.natCast (p := p.val) hDne
    rw [padicValNat.eq_zero_of_not_dvd hpD] at h
    exact_mod_cast h
  have hσδ2 : (σ δ) ^ 2 = ((D s : ℕ) : PadicAlgCl p.val) := by
    rw [← map_pow, hδ]
    simp
  have h := JExact.of_pow (x := σ δ) (n := 2) (a := 0) (d := 0)
    (by rwa [hσδ2, sub_zero])
    (VExact.natCast (p := p.val) (by norm_num : (2 : ℕ) ≠ 0))
  simpa using h

/-- `active_y`: Active short side at `p ∣ y`, with
`z₁ - 1 = 4y^t / b₁`, `v_p(4y^t) = mActive`, `b₁` a unit with
derivative loss `v_p(2) ≤ 1`; also `padMin = 0`. -/
theorem active_y_of_sol (s : Sol) :
    ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → p.val ∣ s.y →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0 := by
  intro p σ δ hδ hpy
  have : Fact p.val.Prime := ⟨p.property⟩
  have hp : p.val.Prime := p.property
  have hy0 : s.y ≠ 0 := by have := s.hy; omega
  have hD0 : D s ≠ 0 := by unfold D; have := s.hy; omega
  have hN0 : N s ≠ 0 := by unfold N; omega
  have hpD : ¬ p.val ∣ D s := by
    intro h
    have h1 : p.val ∣ s.y - D s := Nat.dvd_sub hpy h
    unfold D at h1
    rw [Nat.sub_sub_self (by have := s.hy; omega : 1 ≤ s.y)] at h1
    exact hp.not_dvd_one h1
  have hpN : ¬ p.val ∣ N s := by
    intro h
    have h3y : p.val ∣ 3 * s.y := Dvd.dvd.mul_left hpy 3
    have h1 : p.val ∣ N s - 3 * s.y := Nat.dvd_sub h h3y
    unfold N at h1
    rw [Nat.add_sub_cancel_left] at h1
    exact hp.not_dvd_one h1
  set b : ℝ := (padicValNat p.val 2 : ℝ) with hb
  have hbnn : 0 ≤ b := by rw [hb]; positivity
  have hb1 : b ≤ 1 := by
    rw [hb]
    by_cases h2 : p.val = 2
    · rw [h2, padicValNat.self (by norm_num)]
      norm_num
    · have hndvd : ¬ p.val ∣ 2 := by
        intro h
        exact h2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h)
      rw [padicValNat.eq_zero_of_not_dvd hndvd]
      norm_num
  have hδJ := jexact_sigma_delta s p σ δ hδ hpD
  -- `JBound (σ a₁) 0 (-b)` and `JBound (σ b₁) 0 (-b)`
  have hXδ : JBound ((X s : PadicAlgCl p.val) * σ δ) 0 (-b) := by
    have h := (JBound.natCast (X s)).mul hδJ.bound
    simpa [← hb, min_eq_left (show -b ≤ 0 by linarith)] using h
  have hσa : σ (a1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        + ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold a1
    simp [map_add, map_mul, map_pow, map_natCast, map_ofNat]
  have hσb : σ (b1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        - ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold b1
    simp [map_sub, map_mul, map_pow, map_natCast, map_ofNat]
  have hJa : JBound (σ (a1 s δ)) 0 (-b) := by
    rw [hσa]
    have h := hXδ.add_min (JBound.natCast (2 * s.y ^ s.t))
    simpa [min_eq_left (show -b ≤ 0 by linarith)] using h
  have hJb : JBound (σ (b1 s δ)) 0 (-b) := by
    rw [hσb]
    have h := hXδ.sub_min (JBound.natCast (2 * s.y ^ s.t))
    simpa [min_eq_left (show -b ≤ 0 by linarith)] using h
  -- both are units: `σ a₁ * σ b₁ = -N`, `p ∤ N`
  have hVprod : VExact p.val (σ (a1 s δ) * σ (b1 s δ)) 0 := by
    have heq : σ (a1 s δ) * σ (b1 s δ)
        = -((N s : ℕ) : PadicAlgCl p.val) := by
      rw [← map_mul, a1_mul_b1 s hδ]
      simp
    rw [heq]
    apply VExact.neg
    have h := VExact.natCast (p := p.val) hN0
    rw [padicValNat.eq_zero_of_not_dvd hpN] at h
    exact_mod_cast h
  have hnorm_prod : ‖σ (a1 s δ)‖ * ‖σ (b1 s δ)‖ = 1 := by
    have h := hVprod
    unfold VExact at h
    rw [norm_mul] at h
    simpa using h
  have hna_le : ‖σ (a1 s δ)‖ ≤ 1 := by
    have h := hJa.val
    unfold VBound at h
    simpa using h
  have hnb_le : ‖σ (b1 s δ)‖ ≤ 1 := by
    have h := hJb.val
    unfold VBound at h
    simpa using h
  have hna : ‖σ (a1 s δ)‖ = 1 := by
    apply le_antisymm hna_le
    have h := mul_le_mul_of_nonneg_left hnb_le (norm_nonneg (σ (a1 s δ)))
    rw [mul_one, hnorm_prod] at h
    exact h
  have hnb : ‖σ (b1 s δ)‖ = 1 := by
    apply le_antisymm hnb_le
    have h := mul_le_mul_of_nonneg_right hna_le (norm_nonneg (σ (b1 s δ)))
    rw [one_mul, hnorm_prod] at h
    exact h
  have hVb : VExact p.val (σ (b1 s δ)) 0 := by
    unfold VExact
    simp [hnb]
  have hJbExact : JExact (σ (b1 s δ)) 0 (-b) := hJb.exact hVb
  -- numerator `4y^t` has exact valuation `mActive`
  have hmActive_eq : (padicValNat p.val (4 * s.y ^ s.t) : ℝ)
      = mActive s p := by
    have h4 : padicValNat p.val 4
        = if p.val = 2 then 2 else 0 := by
      by_cases h2 : p.val = 2
      · simp only [h2, ↓reduceIte]
        have : (4 : ℕ) = 2 ^ 2 := by norm_num
        rw [this, padicValNat.pow, padicValNat.self (by norm_num)]
      · simp only [h2, ↓reduceIte]
        apply padicValNat.eq_zero_of_not_dvd
        intro h
        apply h2
        have h2dvd : p.val ∣ 2 := by
          have h' : p.val ∣ 2 ^ 2 := by
            have : (4 : ℕ) = 2 ^ 2 := by norm_num
            rwa [this] at h
          exact (Nat.Prime.dvd_of_dvd_pow hp h')
        exact (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h2dvd
    rw [padicValNat.mul (by norm_num) (by positivity),
      padicValNat.pow, h4,
      ← Nat.factorization_def s.y hp]
    unfold mActive
    push_cast
    ring
  have hnum : JExact ((4 * s.y ^ s.t : ℕ) : PadicAlgCl p.val)
      (mActive s p) (mActive s p - 1) := by
    have h := JExact.natCast (p := p.val)
      (n := 4 * s.y ^ s.t) (by positivity)
    rwa [hmActive_eq] at h
  -- `JBound (z₁ - 1) m (m - 1)`
  have hb0 : σ (b1 s δ) ≠ 0 := hVb.ne
  have hJz : JBound (σ (a1 s δ) / σ (b1 s δ) - 1)
      (mActive s p) (mActive s p - 1) := by
    have heq : σ (a1 s δ) / σ (b1 s δ) - 1
        = ((4 * s.y ^ s.t : ℕ) : PadicAlgCl p.val)
          / σ (b1 s δ) := by
      rw [div_sub_one hb0]
      congr 1
      rw [← map_sub, a1_sub_b1]
      simp [map_mul, map_pow, map_natCast, map_ofNat]
    rw [heq]
    have h := hnum.bound.div hJbExact
    apply h.mono (by simp) _
    simp only [neg_zero, zero_add]
    exact le_min (by linarith [hb1]) le_rfl
  -- size of `mActive`
  have hm6 : (6 : ℝ) ≤ mActive s p := by
    unfold mActive
    have hfact : 1 ≤ s.y.factorization p.val :=
      hp.factorization_pos_of_dvd hy0 hpy
    have ht : (6 : ℝ) ≤ s.t := by exact_mod_cast s.ht
    have hfactR : (1 : ℝ) ≤ s.y.factorization p.val := by
      exact_mod_cast hfact
    split_ifs <;> nlinarith [ht, hfactR]
  have hwild : Shape.hex.wild p.val ≤ 1 := by
    unfold Shape.wild Shape.n
    split_ifs <;> norm_num
  have hvd : Shape.hex.vd p.val ≤ 1 / 2 := by
    have h : Shape.hex.vd p.val = Shape.hex.wild p.val / 2 := rfl
    rw [h]
    linarith [hwild]
  have hdepth : cActive s p
      = mActive s p - Shape.hex.wild p.val - Shape.hex.vd p.val := by
    unfold cActive Shape.depth Shape.vf
    simp
    ring
  refine ⟨?_, ?_⟩
  · apply Shape.Local.active true (cActive s p) (cActive s p - 1)
      (m := mActive s p)
    · exact hJz
    · have hwild' : Shape.hex.wild p.val ≤ 1 := hwild
      linarith [hm6, hvd, hwild']
    · exact le_rfl
    · exact le_rfl
    · rw [hdepth]
      linarith [hm6, hvd, hwild]
    · linarith
    · unfold gain
      simp only [hpy, ↓reduceIte]
      exact le_rfl
  · unfold Shape.padMin padVal
    rw [hna, hnb]
    simp


/-! ## 9. Local classes: Inactive units (`three_X`, `other`)

For `p ∤ N` and `p ∤ D`, both `σ a₁, σ b₁` are units with
derivative loss `v_p(2)`. When moreover `p ≠ 2` (in `three_X`
since `p = 3`; in `other` since `2 ∣ y` but `p ∤ y`), the loss
vanishes and `JExact (σ a₁ / σ b₁) 0 0`, so `Local.inactive`
with `m = D_jet = 0` applies — no Light case needed at `p ∣ X`. -/

/-- `JExact (σ a₁) 0 (-v_p(2))`, `JExact (σ b₁) 0 (-v_p(2))`,
and both norms `1`, when `p ∤ N` and `p ∤ D`. -/
theorem jexact_sigma_a1_b1 (s : Sol) (p : Nat.Primes)
    (σ : Qbar →+* PadicAlgCl p.val) (δ : Qbar)
    (hδ : δ ^ 2 = ((D s : ℕ) : Qbar))
    (hpN : ¬ p.val ∣ N s) (hpD : ¬ p.val ∣ D s) :
    JExact (σ (a1 s δ)) 0 (-(padicValNat p.val 2 : ℝ))
      ∧ JExact (σ (b1 s δ)) 0 (-(padicValNat p.val 2 : ℝ))
      ∧ ‖σ (a1 s δ)‖ = 1 ∧ ‖σ (b1 s δ)‖ = 1 := by
  have : Fact p.val.Prime := ⟨p.property⟩
  have hN0 : N s ≠ 0 := by unfold N; omega
  set b : ℝ := (padicValNat p.val 2 : ℝ) with hb
  have hbnn : 0 ≤ b := by rw [hb]; positivity
  have hδJ := jexact_sigma_delta s p σ δ hδ hpD
  have hXδ : JBound ((X s : PadicAlgCl p.val) * σ δ) 0 (-b) := by
    have h := (JBound.natCast (X s)).mul hδJ.bound
    simpa [← hb, min_eq_left (show -b ≤ 0 by linarith)] using h
  have hσa : σ (a1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        + ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold a1
    simp [map_add, map_mul, map_pow, map_natCast, map_ofNat]
  have hσb : σ (b1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        - ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold b1
    simp [map_sub, map_mul, map_pow, map_natCast, map_ofNat]
  have hJa : JBound (σ (a1 s δ)) 0 (-b) := by
    rw [hσa]
    have h := hXδ.add_min (JBound.natCast (2 * s.y ^ s.t))
    simpa [min_eq_left (show -b ≤ 0 by linarith)] using h
  have hJb : JBound (σ (b1 s δ)) 0 (-b) := by
    rw [hσb]
    have h := hXδ.sub_min (JBound.natCast (2 * s.y ^ s.t))
    simpa [min_eq_left (show -b ≤ 0 by linarith)] using h
  have hVprod : VExact p.val (σ (a1 s δ) * σ (b1 s δ)) 0 := by
    have heq : σ (a1 s δ) * σ (b1 s δ)
        = -((N s : ℕ) : PadicAlgCl p.val) := by
      rw [← map_mul, a1_mul_b1 s hδ]
      simp
    rw [heq]
    apply VExact.neg
    have h := VExact.natCast (p := p.val) hN0
    rw [padicValNat.eq_zero_of_not_dvd hpN] at h
    exact_mod_cast h
  have hnorm_prod : ‖σ (a1 s δ)‖ * ‖σ (b1 s δ)‖ = 1 := by
    have h := hVprod
    unfold VExact at h
    rw [norm_mul] at h
    simpa using h
  have hna_le : ‖σ (a1 s δ)‖ ≤ 1 := by
    have h := hJa.val
    unfold VBound at h
    simpa using h
  have hnb_le : ‖σ (b1 s δ)‖ ≤ 1 := by
    have h := hJb.val
    unfold VBound at h
    simpa using h
  have hna : ‖σ (a1 s δ)‖ = 1 := by
    apply le_antisymm hna_le
    have h := mul_le_mul_of_nonneg_left hnb_le
      (norm_nonneg (σ (a1 s δ)))
    rw [mul_one, hnorm_prod] at h
    exact h
  have hnb : ‖σ (b1 s δ)‖ = 1 := by
    apply le_antisymm hnb_le
    have h := mul_le_mul_of_nonneg_right hna_le
      (norm_nonneg (σ (b1 s δ)))
    rw [one_mul, hnorm_prod] at h
    exact h
  have hVa : VExact p.val (σ (a1 s δ)) 0 := by
    unfold VExact
    simp [hna]
  have hVb : VExact p.val (σ (b1 s δ)) 0 := by
    unfold VExact
    simp [hnb]
  exact ⟨hJa.exact hVa, hJb.exact hVb, hna, hnb⟩

/-- Shared Inactive-unit conclusion for `three_X`/`other`:
`JExact (σ a₁ / σ b₁) 0 0` and `padMin = 0` when
`p ∤ N`, `p ∤ D`, `p ≠ 2`. -/
theorem jexact_z1_unit (s : Sol) (p : Nat.Primes)
    (σ : Qbar →+* PadicAlgCl p.val) (δ : Qbar)
    (hδ : δ ^ 2 = ((D s : ℕ) : Qbar))
    (hpN : ¬ p.val ∣ N s) (hpD : ¬ p.val ∣ D s)
    (hp2 : p.val ≠ 2) :
    JExact (σ (a1 s δ) / σ (b1 s δ)) 0 0
      ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0 := by
  have : Fact p.val.Prime := ⟨p.property⟩
  obtain ⟨hJa, hJb, hna, hnb⟩ :=
    jexact_sigma_a1_b1 s p σ δ hδ hpN hpD
  have hb0 : (padicValNat p.val 2 : ℝ) = 0 := by
    have hndvd : ¬ p.val ∣ 2 := by
      intro h
      exact hp2 ((Nat.prime_dvd_prime_iff_eq p.property
        Nat.prime_two).mp h)
    rw [padicValNat.eq_zero_of_not_dvd hndvd]
    norm_num
  rw [hb0] at hJa hJb
  simp only [neg_zero] at hJa hJb
  refine ⟨?_, ?_⟩
  · have hJa' : JExact (σ (a1 s δ)) 0 (0 - 0) := by
      simpa using hJa
    have hJb' : JExact (σ (b1 s δ)) 0 (0 - 0) := by
      simpa using hJb
    have h := JExact.div_loss (d := 0) hJa' hJb'
    simpa using h
  · unfold Shape.padMin padVal
    rw [hna, hnb]
    simp

/-- `three_X`: `p = 3`, gain `-1/2`, Inactive with
`m = D_jet = 0` (`vd = 1/2`, `wild = 1`). -/
theorem three_X_of_sol (s : Sol) :
    ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      ¬ p.val ∣ N s → ¬ p.val ∣ D s → p.val = 3 →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0 := by
  intro p σ δ hδ hpy hpN hpD hp3
  obtain ⟨hJz, hpad⟩ := jexact_z1_unit s p σ δ hδ hpN hpD
    (by rw [hp3]; norm_num)
  refine ⟨?_, hpad⟩
  apply Shape.Local.inactive (m := 0) (D := 0)
  · simpa using hJz
  · norm_num
  · have hgain : gain s p = -1 / 2 := by
      unfold gain
      rw [ite_eq_right hpy, ite_eq_right hpN, ite_eq_right hpD,
        ite_eq_left hp3]
    rw [hgain]
    unfold Shape.vd Shape.wild Shape.n
    simp [hp3]
    norm_num

/-- `other`: gain `0`, Inactive with `m = D_jet = 0`
(`vd = wild = 0` since `p ≠ 3`; `p ≠ 2` since `2 ∣ y`). -/
theorem other_of_sol (s : Sol) :
    ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      ¬ p.val ∣ N s → ¬ p.val ∣ D s → p.val ≠ 3 →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0 := by
  intro p σ δ hδ hpy hpN hpD hp3
  have hp2 : p.val ≠ 2 := by
    intro h
    apply hpy
    rw [h]
    have h4 := s.h4
    omega
  obtain ⟨hJz, hpad⟩ := jexact_z1_unit s p σ δ hδ hpN hpD hp2
  refine ⟨?_, hpad⟩
  apply Shape.Local.inactive (m := 0) (D := 0)
  · simpa using hJz
  · norm_num
  · have hgain : gain s p = 0 := by
      unfold gain
      simp [hpy, hpN, hpD, hp3]
    rw [hgain]
    unfold Shape.vd Shape.wild Shape.n
    simp [hp3]

/-!
## 10. Local classes: Inactive at `p ∣ N`

No new imports: `OAI.NumberTheory.Beal.Jets.Cast` transitively
brings in `Jets.Algebra`/`Jets.Valuation`.

Upstream `Cyclic/LocalInactive.lean` (openai/math `d8a83e95f278`) was
checked and is NOT used: its only public results are
`JBound.of_wronskian` and
`Cyclic.Shape.witness_inactive {q m} (hq : 1 < q) (hw : s.Root w)
  (hne : z ^ s.n ≠ 1) (hz : JExact (z ^ s.n) m (m - D))
  (hg : g ≤ min (-s.vd p) (s.vd p - s.wild p - D + |m| / s.n)) :
  s.Witness hq w z g`,
i.e. it proves a Spectral `Witness` from a `JExact (z^n)` hypothesis
(the converse direction from what we need), and it imports
`Cyclic.LocalWitness`, a heavy dependency closure.  We need
`Shape.Local.inactive`, whose hypothesis is exactly the
`JExact (σ a₁ / σ b₁) m (m - 1)` proved below.

Mathematics.  Write `u = σ a₁`, `v = σ b₁`, `k = v_p(N) ≥ 1`.
`p ∣ N = 3y+1` with `4 ∣ y` gives `p ≠ 2`; `p ∣ N` gives `p ≠ 3`;
`N = 3D + 4` gives `p ∤ D` (else `p ∣ 4`).  Hence
`JExact (σ δ) 0 0` and `JBound u 0 0`, `JBound v 0 0`.
Also `u - v = 4y^t` is a unit (`p ∤ 2y`) and
`JExact (u * v) k (k - 1)` since `u * v = -N`.
Valuations `α = v_p(u)`, `β = v_p(v)` satisfy `α, β ≥ 0`,
`α + β = k`, and `min α β = 0` (else `v_p(u - v) > 0`).
So `{α, β} = {0, k}`: one factor is a unit with `JExact _ 0 0`,
and the other is recovered as `(u * v) / (unit)`, so `div_loss`
with loss `1` gives it `JExact _ k (k - 1)` — this division
identity is the whole Hensel/derivative boost; no `Jet.Proxy`
linear algebra and no `p ∤ X` fact are needed.
A final `div_loss` gives `JExact (u / v) m (m - 1)`, `m = ±k`,
and `Local.inactive` with `D_jet = 1` closes since `vd = wild = 0`
(`p ≠ 3`) and `gain = min 0 (-1 + k/3)`.
`padMin = 0` since `padVal u = α`, `padVal v = β`, `min α β = 0`.
-/

/-- `inactive_N`: Inactive at `p ∣ N` with `D_jet = 1`,
`m = ±v_p(N)`, via `JExact (σ a₁ / σ b₁) m (m - 1)`. -/
theorem inactive_N_of_sol (s : Sol) :
    ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      p.val ∣ N s →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0 := by
  intro p σ δ hδ hpy hpN
  have : Fact p.val.Prime := ⟨p.property⟩
  have hp : p.val.Prime := p.property
  have hy0 : s.y ≠ 0 := by have := s.hy; omega
  have hN0 : N s ≠ 0 := by unfold N; omega
  -- `p ≠ 2`, `p ≠ 3`, `p ∤ D`
  have hp2 : p.val ≠ 2 := by
    intro h
    rw [h] at hpN
    have h4 := s.h4
    unfold N at hpN
    omega
  have hp3 : p.val ≠ 3 := by
    intro h
    rw [h] at hpN
    unfold N at hpN
    omega
  have hpD : ¬ p.val ∣ D s := by
    intro h
    have hND : N s = 3 * D s + 4 := by
      unfold N D
      have := s.hy
      omega
    have h4 : p.val ∣ 4 := by
      have h' := Nat.dvd_sub hpN (Dvd.dvd.mul_left h 3)
      rwa [hND, Nat.add_sub_cancel_left] at h'
    have h2dvd : p.val ∣ 2 := by
      have h' : p.val ∣ 2 ^ 2 := by
        have h4' : (4 : ℕ) = 2 ^ 2 := by norm_num
        rwa [h4'] at h4
      exact hp.dvd_of_dvd_pow h'
    exact hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h2dvd)
  -- `k = v_p(N) ≥ 1`
  set k : ℝ := ((N s).factorization p.val : ℝ) with hk
  have hk1 : (1 : ℝ) ≤ k := by
    rw [hk]
    have hfact : 1 ≤ (N s).factorization p.val :=
      hp.factorization_pos_of_dvd hN0 hpN
    exact_mod_cast hfact
  -- `JBound (σ a₁) 0 0`, `JBound (σ b₁) 0 0` (loss `v_p(2) = 0`)
  have hδJ : JExact (σ δ) 0 0 := by
    have h := jexact_sigma_delta s p σ δ hδ hpD
    have hb0 : (padicValNat p.val 2 : ℝ) = 0 := by
      have hndvd : ¬ p.val ∣ 2 := by
        intro h'
        exact hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h')
      rw [padicValNat.eq_zero_of_not_dvd hndvd]
      norm_num
    rwa [hb0, neg_zero] at h
  have hXδ : JBound ((X s : PadicAlgCl p.val) * σ δ) 0 0 := by
    have h := (JBound.natCast (X s)).mul hδJ.bound
    simpa using h
  have hσa : σ (a1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        + ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold a1
    simp [map_add, map_mul, map_pow, map_natCast, map_ofNat]
  have hσb : σ (b1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        - ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold b1
    simp [map_sub, map_mul, map_pow, map_natCast, map_ofNat]
  have hJa0 : JBound (σ (a1 s δ)) 0 0 := by
    rw [hσa]
    have h := hXδ.add_min (JBound.natCast (2 * s.y ^ s.t))
    simpa using h
  have hJb0 : JBound (σ (b1 s δ)) 0 0 := by
    rw [hσb]
    have h := hXδ.sub_min (JBound.natCast (2 * s.y ^ s.t))
    simpa using h
  -- `JExact (σ a₁ * σ b₁) k (k - 1)` from `a₁ * b₁ = -N`
  have hJuv : JExact (σ (a1 s δ) * σ (b1 s δ)) k (k - 1) := by
    have heq : σ (a1 s δ) * σ (b1 s δ)
        = -((N s : ℕ) : PadicAlgCl p.val) := by
      rw [← map_mul, a1_mul_b1 s hδ]
      simp
    rw [heq]
    have h := (JExact.natCast (p := p.val) hN0).neg
    rw [hk, Nat.factorization_def (N s) hp]
    exact h
  -- `σ a₁ - σ b₁ = 4y^t` is a unit
  have hVdiff : VExact p.val (σ (a1 s δ) - σ (b1 s δ)) 0 := by
    have heq : σ (a1 s δ) - σ (b1 s δ)
        = ((4 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
      rw [← map_sub, a1_sub_b1]
      simp [map_mul, map_pow, map_natCast, map_ofNat]
    rw [heq]
    have hndvd : ¬ p.val ∣ 4 * s.y ^ s.t := by
      intro h
      rcases (Nat.Prime.dvd_mul hp).mp h with h4 | hyt
      · have h' : p.val ∣ 2 ^ 2 := by
          have h4' : (4 : ℕ) = 2 ^ 2 := by norm_num
          rwa [h4'] at h4
        exact hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp
          (hp.dvd_of_dvd_pow h'))
      · exact hpy (hp.dvd_of_dvd_pow hyt)
    have h := VExact.natCast (p := p.val)
      (n := 4 * s.y ^ s.t) (by positivity)
    rw [padicValNat.eq_zero_of_not_dvd hndvd] at h
    exact_mod_cast h
  -- valuations of the two factors
  have hu0 : σ (a1 s δ) ≠ 0 :=
    fun h => hJuv.val.ne (by rw [h, zero_mul])
  have hv0 : σ (b1 s δ) ≠ 0 :=
    fun h => hJuv.val.ne (by rw [h, mul_zero])
  obtain ⟨α, hα⟩ := VExact.exists (p := p.val) hu0
  obtain ⟨β, hβ⟩ := VExact.exists (p := p.val) hv0
  have hα0 : (0 : ℝ) ≤ α := hα.bound_iff.mp hJa0.val
  have hβ0 : (0 : ℝ) ≤ β := hβ.bound_iff.mp hJb0.val
  have hαβ : α + β = k := (hα.mul hβ).unique hJuv.val
  have hmin : min α β = 0 :=
    le_antisymm
      (hVdiff.bound_iff.mp (hα.bound.sub_min hβ.bound))
      (le_min hα0 hβ0)
  -- one factor is a unit, the other has valuation `k`;
  -- recover the divisible factor as `(u * v) / (unit)`
  obtain ⟨m, hmabs, hJz⟩ :
      ∃ m : ℝ, |m| = k ∧
        JExact (σ (a1 s δ) / σ (b1 s δ)) m (m - 1) := by
    rcases min_choice α β with h | h
    · -- `α = 0`, `β = k`, `m = -k`
      rw [hmin] at h
      have hβk : β = k := by linarith [hαβ, h]
      have hJu00 : JExact (σ (a1 s δ)) 0 0 :=
        hJa0.exact (h.symm ▸ hα)
      have hJu' : JExact (σ (a1 s δ)) 0 (0 - 1) := by
        simpa using hJu00.mono (by norm_num : (-1 : ℝ) ≤ 0)
      have hJv : JExact (σ (b1 s δ)) k (k - 1) := by
        have hdiv := JExact.div_loss (d := 1) hJuv hJu'
        rw [mul_div_cancel_left₀ _ hu0] at hdiv
        simpa using hdiv
      refine ⟨-k, by rw [abs_neg, abs_of_nonneg (by linarith)], ?_⟩
      have hdiv := JExact.div_loss (d := 1) hJu' hJv
      simpa using hdiv
    · -- `β = 0`, `α = k`, `m = k`
      rw [hmin] at h
      have hαk : α = k := by linarith [hαβ, h]
      have hJv00 : JExact (σ (b1 s δ)) 0 0 :=
        hJb0.exact (h.symm ▸ hβ)
      have hJv' : JExact (σ (b1 s δ)) 0 (0 - 1) := by
        simpa using hJv00.mono (by norm_num : (-1 : ℝ) ≤ 0)
      have hJu : JExact (σ (a1 s δ)) k (k - 1) := by
        have hdiv := JExact.div_loss (d := 1) hJuv hJv'
        rw [mul_comm (σ (a1 s δ)) (σ (b1 s δ)),
          mul_div_cancel_left₀ _ hv0] at hdiv
        simpa using hdiv
      refine ⟨k, abs_of_nonneg (by linarith), ?_⟩
      have hdiv := JExact.div_loss (d := 1) hJu hJv'
      simpa using hdiv
  refine ⟨?_, ?_⟩
  · apply Shape.Local.inactive (m := m) (D := 1)
    · exact hJz
    · norm_num
    · have hgain : gain s p = min 0 (-1 + k / 3) := by
        unfold gain
        rw [ite_eq_right hpy, ite_eq_left hpN]
      have hvd : Shape.hex.vd p.val = 0 := by
        unfold Shape.vd Shape.wild Shape.n
        simp [hp3]
      have hwild : Shape.hex.wild p.val = 0 := by
        unfold Shape.wild Shape.n
        simp [hp3]
      rw [hgain, hvd, hwild, hmabs]
      simp [Shape.n]
  · -- `padVal (σ a₁) = α`, `padVal (σ b₁) = β`, `min α β = 0`
    unfold Shape.padMin padVal
    rw [hα.log_eq, hβ.log_eq, hmin]
    simp [Shape.n]


/-! ## 11. Local class: Light at `p ∣ D`

For `p ∣ D = y - 1` with `¬ p ∣ y`, `¬ p ∣ N`: `p` is odd
(`4 ∣ y`, so `D` is odd) and `p ≠ 3` (`y % 12 ∈ {0, 8}`, so
`3 ∤ y - 1`). Light long side (`short = false`) with
`m = v_p(D)/2`: `z₁ + 1 = 2Xδ / b₁`, `JExact (σ δ) m (m - 1)`
via `JExact.of_pow` (loss `v_p(2) = 0`), `b₁` a unit with
derivative bound `min (m - 1) 0 ≥ -1`, so division keeps
`JBound (z₁ + 1) m (m - 1)`. Gain `min 0 (m - 1)` matches
`2 * vf + min 0 (depth - 1)` since `vd = wild = vf = 0`
(`p ≠ 3`) and `depth = m`. -/

/-- `light_D`: Light long side at `p ∣ D`. -/
theorem light_D_of_sol (s : Sol) :
    ∀ (p : Nat.Primes) (σ : Qbar →+* PadicAlgCl p.val)
      (δ : Qbar), δ ^ 2 = ((D s : ℕ) : Qbar) → ¬ p.val ∣ s.y →
      ¬ p.val ∣ N s → p.val ∣ D s →
      Shape.Local Shape.hex p (7 / 4) (σ (a1 s δ) / σ (b1 s δ))
          (gain s p)
        ∧ Shape.hex.padMin (σ (a1 s δ)) (σ (b1 s δ)) = 0 := by
  intro p σ δ hδ hpy hpN hpD
  have : Fact p.val.Prime := ⟨p.property⟩
  have hp : p.val.Prime := p.property
  have hD0 : D s ≠ 0 := by unfold D; have := s.hy; omega
  have hN0 : N s ≠ 0 := by unfold N; omega
  -- `p` is odd and `p ≠ 3`
  have hp2 : p.val ≠ 2 := by
    intro h
    rw [h] at hpD
    unfold D at hpD
    have h4 := s.h4
    have hy := s.hy
    omega
  have hp3 : p.val ≠ 3 := by
    intro h
    rw [h] at hpD
    unfold D at hpD
    have hmod := s.hmod
    have hy := s.hy
    omega
  have hp2ndvd : ¬ p.val ∣ 2 := by
    intro h
    exact hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).mp h)
  -- `m = v_p(D)/2 ≥ 1/2`
  set m : ℝ := ((D s).factorization p.val : ℝ) / 2 with hm
  have hk1 : 1 ≤ (D s).factorization p.val :=
    hp.factorization_pos_of_dvd hD0 hpD
  have hkR : (1 : ℝ) ≤ ((D s).factorization p.val : ℝ) := by
    exact_mod_cast hk1
  have hmpos : 0 < m := by rw [hm]; linarith
  have hmhalf : 1 / 2 ≤ m := by rw [hm]; linarith
  -- `JExact (σ δ) m (m - 1)` via `of_pow`, loss `v_p(2) = 0`
  have hδJ : JExact (σ δ) m (m - 1) := by
    have hDcast : JExact ((D s : ℕ) : PadicAlgCl p.val)
        ((D s).factorization p.val : ℝ)
        (((D s).factorization p.val : ℝ) - 1) := by
      have h := JExact.natCast (p := p.val) hD0
      rwa [← Nat.factorization_def (D s) hp] at h
    have hσδ2 : (σ δ) ^ 2 = ((D s : ℕ) : PadicAlgCl p.val) := by
      rw [← map_pow, hδ]
      simp
    have h2V : VExact p.val ((2 : ℕ) : PadicAlgCl p.val) 0 := by
      have h := VExact.natCast (p := p.val) (by norm_num : (2 : ℕ) ≠ 0)
      rw [padicValNat.eq_zero_of_not_dvd hp2ndvd] at h
      exact_mod_cast h
    have h := JExact.of_pow (x := σ δ) (n := 2)
      (a := ((D s).factorization p.val : ℝ)) (d := 1)
      (by rwa [hσδ2]) h2V
    simpa only [Nat.cast_ofNat, sub_zero, ← hm] using h
  -- `JBound (X σ δ) m (m - 1)` and numerator `2X σ δ`
  have hXδ : JBound ((X s : PadicAlgCl p.val) * σ δ) m (m - 1) := by
    have h := (JBound.natCast (X s)).mul hδJ.bound
    simpa [min_eq_left (show m - 1 ≤ m by linarith)] using h
  have hnum : JBound (((2 * X s : ℕ) : PadicAlgCl p.val) * σ δ)
      m (m - 1) := by
    have h := (JBound.natCast (2 * X s)).mul hδJ.bound
    simpa [min_eq_left (show m - 1 ≤ m by linarith)] using h
  -- `JBound (σ a₁) 0 (min (m-1) 0)`, same for `σ b₁`
  have hσa : σ (a1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        + ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold a1
    simp [map_add, map_mul, map_pow, map_natCast, map_ofNat]
  have hσb : σ (b1 s δ)
      = (X s : PadicAlgCl p.val) * σ δ
        - ((2 * s.y ^ s.t : ℕ) : PadicAlgCl p.val) := by
    unfold b1
    simp [map_sub, map_mul, map_pow, map_natCast, map_ofNat]
  have hJa : JBound (σ (a1 s δ)) 0 (min (m - 1) 0) := by
    rw [hσa]
    have h := hXδ.add_min (JBound.natCast (2 * s.y ^ s.t))
    simpa [min_eq_right hmpos.le] using h
  have hJb : JBound (σ (b1 s δ)) 0 (min (m - 1) 0) := by
    rw [hσb]
    have h := hXδ.sub_min (JBound.natCast (2 * s.y ^ s.t))
    simpa [min_eq_right hmpos.le] using h
  -- both are units: `σ a₁ * σ b₁ = -N`, `p ∤ N` (as in §9)
  have hVprod : VExact p.val (σ (a1 s δ) * σ (b1 s δ)) 0 := by
    have heq : σ (a1 s δ) * σ (b1 s δ)
        = -((N s : ℕ) : PadicAlgCl p.val) := by
      rw [← map_mul, a1_mul_b1 s hδ]
      simp
    rw [heq]
    apply VExact.neg
    have h := VExact.natCast (p := p.val) hN0
    rw [padicValNat.eq_zero_of_not_dvd hpN] at h
    exact_mod_cast h
  have hnorm_prod : ‖σ (a1 s δ)‖ * ‖σ (b1 s δ)‖ = 1 := by
    have h := hVprod
    unfold VExact at h
    rw [norm_mul] at h
    simpa using h
  have hna_le : ‖σ (a1 s δ)‖ ≤ 1 := by
    have h := hJa.val
    unfold VBound at h
    simpa using h
  have hnb_le : ‖σ (b1 s δ)‖ ≤ 1 := by
    have h := hJb.val
    unfold VBound at h
    simpa using h
  have hna : ‖σ (a1 s δ)‖ = 1 := by
    apply le_antisymm hna_le
    have h := mul_le_mul_of_nonneg_left hnb_le
      (norm_nonneg (σ (a1 s δ)))
    rw [mul_one, hnorm_prod] at h
    exact h
  have hnb : ‖σ (b1 s δ)‖ = 1 := by
    apply le_antisymm hnb_le
    have h := mul_le_mul_of_nonneg_right hna_le
      (norm_nonneg (σ (b1 s δ)))
    rw [one_mul, hnorm_prod] at h
    exact h
  have hVb : VExact p.val (σ (b1 s δ)) 0 := by
    unfold VExact
    simp [hnb]
  have hJbExact : JExact (σ (b1 s δ)) 0 (min (m - 1) 0) :=
    hJb.exact hVb
  -- `JBound (z₁ + 1) m (m - 1)`
  have hb0 : σ (b1 s δ) ≠ 0 := hVb.ne
  have hJz : JBound (σ (a1 s δ) / σ (b1 s δ) - Shape.ε false)
      m (m - 1) := by
    have heq : σ (a1 s δ) / σ (b1 s δ) - Shape.ε false
        = ((2 * X s : ℕ) : PadicAlgCl p.val) * σ δ
          / σ (b1 s δ) := by
      have hε : Shape.ε false = (-1 : PadicAlgCl p.val) := by
        simp [Shape.ε]
      rw [hε, sub_neg_eq_add, div_add_one hb0]
      congr 1
      rw [← map_add, a1_add_b1]
      simp only [map_mul, map_natCast, map_ofNat,
        Nat.cast_mul, Nat.cast_ofNat]
    rw [heq]
    have h := hnum.div hJbExact
    apply h.mono (by simp) _
    simp only [neg_zero, zero_add, mul_zero, sub_zero]
    refine le_min ?_ le_rfl
    have he : (-1 : ℝ) ≤ min (m - 1) 0 :=
      le_min (by linarith) (by norm_num)
    linarith
  refine ⟨?_, ?_⟩
  · apply Shape.Local.light false (m := m)
    · exact hJz
    · unfold Shape.vd Shape.wild Shape.n
      simp [hp3, hmpos]
    · have hgain : gain s p = min 0 (m - 1) := by
        unfold gain
        rw [ite_eq_right hpy, ite_eq_right hpN, ite_eq_left hpD]
      rw [hgain]
      unfold Shape.depth Shape.vf Shape.vd Shape.wild Shape.n
      simp [hp3]
  · unfold Shape.padMin padVal
    rw [hna, hnb]
    simp

/-! ## 12. Active score lower bound (supporting `primeSum_lower`)

DRAFT — unchecked (main agent serializes Lean checks).

Numerics (python3-verified):
`K := exp(-(log (4/3)/4)/2) * sqrt (7/4) = α√q ≈ 1.27614987`,
`S = (8/3)(K-1) ≈ 0.73639967 ≥ slopeLB = 0.73639`,
`radCoeff = (8/3)K ≈ 3.40306633 ≤ radLossUB = 3.4032`.
Both follow from the rational sandwich
`1276147/1000000 ≤ K ≤ 12762/10000`, proved via
`K^8 = (3/4) * (7/4)^4 = 7203/1024` and rational `norm_num`
checks `(1276147/1000000)^8 ≤ 7203/1024 ≤ (12762/10000)^8`
(margins `1.27e-4` and `2.21e-3` in the eighth powers;
slope margin `(8/3)(1276147/1000000 - 1) - slopeLB = 2e-6`).

Score form: for `c ≥ 1`,
`score (7/4) (log (4/3)/4) c (c-1)
  = (8/3) * (K * sqrt (c^2-1) - c)
  ≥ slopeLB * c - radLossUB / (2*c-1)`,
using `sqrt (c^2-1) ≥ c - 1/(2*c-1)`
(equivalently `c - sqrt (c^2-1) = 1/(c + sqrt (c^2-1)) ≤ 1/(2*c-1)`).

Per-prime consequences for `p ∣ y` (with `v = v_p(y) ≥ 1`,
`t ≥ 6`, so `mActive ≥ t ≥ 6` and `radLossUB/(2*mActive-1)
≤ radLossUB/(2*t-1) * v`):
* `p ≠ 3`: `gain ≥ slopeLB*(t*v) - radLossUB/(2*t-1)*v
  + (if p = 2 then 2*slopeLB else 0)`.
  (Worst margin over `t ≥ 6, v ≥ 1` numerically `8.1e-4`.)
* `p = 3`: `gain ≥ slopeLB*(t*v) - radLossUB/(2*t-1)*v - 23/100`.
  Here `2*vf = 1`, `c = t*v - 3/2`; the constant loss is
  `3*slopeLB/2 - 1 ≈ 0.104585` plus radical-denominator excess
  `radLossUB/(2*t-4) - radLossUB/(2*t-1) ≤ 0.11602 ≤ 12/100`
  (max at `t = 6`), total `≤ 0.224585 ≤ 23/100`.
  In the prime sum this costs `(23/100) * log 3 ≈ 0.2527`,
  vs audit exact `(3*S/2-1)*log 3 ≈ 0.1152`; the `y ≡ 0 (mod 12)`
  branch total moves `1.8747 → ≈2.012`, still well under
  `constUB = 2.35`. Worst margin numerically `0.0519` at
  `t = 6, v = 1`.

No new imports expected beyond the adapter's current set
(`Real.exp/log/sqrt` API arrives via `Cyclic.Global`/`Cover`;
`gcongr` already imported as a fallback for div monotonicity).
Uncertain lemma names flagged inline with `(-- CHECK: ... --)`. -/

/-- `K = α√q` at `q = 7/4`, `α = exp (-(log (4/3)/4)/2)`. -/
def scoreK : ℝ :=
  Real.exp (-(Real.log (4 / 3) / 4) / 2) * Real.sqrt (7 / 4)

theorem scoreK_pos : 0 < scoreK := by
  unfold scoreK
  positivity

/-- `K^8 = 7203/1024` exactly. -/
theorem scoreK_pow_eight : scoreK ^ 8 = 7203 / 1024 := by
  unfold scoreK
  rw [mul_pow]
  have hexp : (Real.exp (-(Real.log (4 / 3) / 4) / 2)) ^ 8
      = 3 / 4 := by
    rw [← Real.exp_nat_mul]
    have harg : ((8 : ℕ) : ℝ) * (-(Real.log (4 / 3) / 4) / 2)
        = -Real.log (4 / 3) := by
      push_cast
      ring
    rw [harg, Real.exp_neg, Real.exp_log (by norm_num)]
    norm_num
  have hsqrt : (Real.sqrt (7 / 4)) ^ 8 = (7 / 4) ^ 4 := by
    rw [show (8 : ℕ) = 2 * 4 from rfl, pow_mul,
      Real.sq_sqrt (by norm_num)]
  rw [hexp, hsqrt]
  norm_num

/-- Rational lower bound `1276147/1000000 ≤ K`. -/
theorem scoreK_lower : 1276147 / 1000000 ≤ scoreK := by
  by_contra h
  push Not at h
  have h8 : scoreK ^ 8 < (1276147 / 1000000 : ℝ) ^ 8 :=
    pow_lt_pow_left₀ h scoreK_pos.le (by norm_num)
  rw [scoreK_pow_eight] at h8
  norm_num at h8

/-- Rational upper bound `K ≤ 12762/10000`. -/
theorem scoreK_upper : scoreK ≤ 12762 / 10000 := by
  by_contra h
  push Not at h
  have h8 : (12762 / 10000 : ℝ) ^ 8 < scoreK ^ 8 :=
    pow_lt_pow_left₀ h (by norm_num) (by norm_num)
  rw [scoreK_pow_eight] at h8
  norm_num at h8

/-- Slope: `slopeLB ≤ (8/3)(K - 1)`. -/
theorem slopeLB_le_scoreK : slopeLB ≤ 8 / 3 * (scoreK - 1) := by
  unfold slopeLB
  linarith [scoreK_lower]

/-- Radical coefficient: `(8/3)K ≤ radLossUB`. -/
theorem scoreK_le_radLossUB : 8 / 3 * scoreK ≤ radLossUB := by
  unfold radLossUB
  linarith [scoreK_upper]

/-- Score lower bound at `d = c - 1`, `c ≥ 1`:
`score ≥ slopeLB * c - radLossUB / (2*c - 1)`. -/
theorem score_lower {c : ℝ} (hc : 1 ≤ c) :
    slopeLB * c - radLossUB / (2 * c - 1)
      ≤ Shape.score (7 / 4) (Real.log (4 / 3) / 4) c (c - 1) := by
  have hden : (0 : ℝ) < 2 * c - 1 := by linarith
  have hsqrt : c - 1 / (2 * c - 1) ≤ Real.sqrt (c ^ 2 - 1) := by
    apply Real.le_sqrt_of_sq_le
    -- CHECK: name `Real.le_sqrt_of_sq_le : x^2 ≤ y → x ≤ sqrt y`
    -- (fallback: `Real.le_sqrt (hx : 0 ≤ x)` iff form).
    -- goal after apply: (c - 1/(2*c-1))^2 ≤ c^2 - 1
    have hbase : c - 1 / (2 * c - 1)
        = (2 * c ^ 2 - c - 1) / (2 * c - 1) := by
      have hne : (2 * c - 1) ≠ 0 := by linarith
      rw [eq_div_iff hne, sub_mul, div_mul_cancel₀ _ hne]
      ring
    rw [hbase, div_pow, div_le_iff₀ (by positivity)]
    nlinarith [hc]
  have hscore : Shape.score (7 / 4) (Real.log (4 / 3) / 4) c (c - 1)
      = 8 / 3 * (scoreK * Real.sqrt (c ^ 2 - 1) - c) := by
    unfold Shape.score scoreK
    have hrad : (c - 1) * (2 * c - (c - 1)) = c ^ 2 - 1 := by ring
    rw [hrad]
    ring
  rw [hscore]
  have hK := scoreK_pos.le
  have hmul : scoreK * (c - 1 / (2 * c - 1))
      ≤ scoreK * Real.sqrt (c ^ 2 - 1) :=
    mul_le_mul_of_nonneg_left hsqrt hK
  have hslope : slopeLB * c ≤ 8 / 3 * (scoreK - 1) * c :=
    mul_le_mul_of_nonneg_right slopeLB_le_scoreK (by linarith)
  have hrad : 8 / 3 * scoreK / (2 * c - 1)
      ≤ radLossUB / (2 * c - 1) :=
    by gcongr; exact scoreK_le_radLossUB
  have hexpand : scoreK * (c - 1 / (2 * c - 1))
      = scoreK * c - scoreK / (2 * c - 1) := by
    field_simp
  have hslope2 : 8 / 3 * (scoreK - 1) * c
      = 8 / 3 * scoreK * c - 8 / 3 * c := by ring
  have hrad2 : 8 / 3 * scoreK / (2 * c - 1)
      = 8 / 3 * (scoreK / (2 * c - 1)) := by ring
  linarith [hmul, hslope, hrad, hexpand, hslope2, hrad2]

/-- `vf = 0`, `cActive = mActive` for `p ≠ 3`. -/
theorem vf_cActive_ne_three (s : Sol) (p : Nat.Primes)
    (hp3 : p.val ≠ 3) :
    Shape.hex.vf p.val true = 0 ∧ cActive s p = mActive s p := by
  constructor
  · unfold Shape.vf Shape.vd Shape.wild Shape.n
    simp [hp3]
  · unfold cActive Shape.depth Shape.vf Shape.vd Shape.wild Shape.n
    simp [hp3]

/-- Per-prime Active gain bound, `p ∣ y`, `p ≠ 3`
(includes the `p = 2` extra `2 * slopeLB`). -/
theorem gain_active_lower_ne_three (s : Sol) (p : Nat.Primes)
    (hpy : p.val ∣ s.y) (hp3 : p.val ≠ 3) :
    slopeLB * ((s.t : ℝ) * (s.y.factorization p.val : ℝ))
        - radLossUB / (2 * (s.t : ℝ) - 1)
          * (s.y.factorization p.val : ℝ)
        + (if p.val = 2 then 2 * slopeLB else 0)
      ≤ gain s p := by
  obtain ⟨hvf, hcAct⟩ := vf_cActive_ne_three s p hp3
  have hy0 : s.y ≠ 0 := by have := s.hy; omega
  have hv1 : 1 ≤ s.y.factorization p.val :=
    p.property.factorization_pos_of_dvd hy0 hpy
  set v : ℝ := (s.y.factorization p.val : ℝ) with hv
  have hvR : (1 : ℝ) ≤ v := by rw [hv]; exact_mod_cast hv1
  have htR : (6 : ℝ) ≤ s.t := by exact_mod_cast s.ht
  have hm : mActive s p
      = (s.t : ℝ) * v + (if p.val = 2 then 2 else 0) := by
    unfold mActive
    rw [hv]
  have hm_ge : (s.t : ℝ) ≤ mActive s p := by
    rw [hm]
    split_ifs <;> nlinarith [htR, hvR]
  have hgain : gain s p
      = Shape.score (7 / 4) (Real.log (4 / 3) / 4)
          (mActive s p) (mActive s p - 1) := by
    unfold gain
    rw [ite_eq_left hpy, hvf, hcAct]
    simp [Shape.weightLog]
  rw [hgain]
  have hscore := score_lower (c := mActive s p) (by linarith [hm_ge, htR])
  have hrad : radLossUB / (2 * mActive s p - 1)
      ≤ radLossUB / (2 * (s.t : ℝ) - 1) * v := by
    have h1 : radLossUB / (2 * mActive s p - 1)
        ≤ radLossUB / (2 * (s.t : ℝ) - 1) := by
      apply div_le_div_of_nonneg_left
      -- CHECK: name/signature; fallback:
      -- `gcongr` with side goals `0 ≤ radLossUB`, `0 < 2*t-1`,
      -- `2*t-1 ≤ 2*mActive-1` (unfold radLossUB for positivity).
      · unfold radLossUB; norm_num
      · linarith [htR]
      · linarith [hm_ge]
    have h2 : radLossUB / (2 * (s.t : ℝ) - 1)
        ≤ radLossUB / (2 * (s.t : ℝ) - 1) * v := by
      apply le_mul_of_one_le_right _ hvR
      -- CHECK: `le_mul_of_one_le_right : 0 ≤ a → 1 ≤ b → a ≤ a * b`.
      apply div_nonneg
      · unfold radLossUB; norm_num
      · linarith [htR]
    linarith [h1, h2]
  have hslope_m : slopeLB * mActive s p
      = slopeLB * ((s.t : ℝ) * v)
        + (if p.val = 2 then 2 * slopeLB else 0) := by
    rw [hm]
    split_ifs <;> ring
  linarith [hscore, hrad, hslope_m]

/-- Per-prime Active gain bound, `p = 3 ∣ y`:
constant loss `23/100` (see header numerics). -/
theorem gain_active_lower_three (s : Sol) (p : Nat.Primes)
    (hpy : p.val ∣ s.y) (hp3 : p.val = 3) :
    slopeLB * ((s.t : ℝ) * (s.y.factorization p.val : ℝ))
        - radLossUB / (2 * (s.t : ℝ) - 1)
          * (s.y.factorization p.val : ℝ)
        - 23 / 100
      ≤ gain s p := by
  have hy0 : s.y ≠ 0 := by have := s.hy; omega
  have hv1 : 1 ≤ s.y.factorization p.val :=
    p.property.factorization_pos_of_dvd hy0 hpy
  set v : ℝ := (s.y.factorization p.val : ℝ) with hv
  have hvR : (1 : ℝ) ≤ v := by rw [hv]; exact_mod_cast hv1
  have htR : (6 : ℝ) ≤ s.t := by exact_mod_cast s.ht
  have hm : mActive s p = (s.t : ℝ) * v := by
    unfold mActive
    rw [hv, hp3]
    norm_num
  have hvf : Shape.hex.vf p.val true = 1 / 2 := by
    unfold Shape.vf Shape.vd Shape.wild Shape.n
    simp [hp3]
  have hcAct : cActive s p = (s.t : ℝ) * v - 3 / 2 := by
    unfold cActive Shape.depth Shape.vf Shape.vd Shape.wild Shape.n
    rw [hm]
    simp [hp3]
    ring
  have hgain : gain s p
      = 1 + Shape.score (7 / 4) (Real.log (4 / 3) / 4)
          ((s.t : ℝ) * v - 3 / 2) ((s.t : ℝ) * v - 3 / 2 - 1) := by
    unfold gain
    rw [ite_eq_left hpy, hvf, hcAct]
    simp [Shape.weightLog]
  rw [hgain]
  have hc_ge : (9 : ℝ) / 2 ≤ (s.t : ℝ) * v - 3 / 2 := by
    nlinarith [htR, hvR]
  have hscore := score_lower (c := (s.t : ℝ) * v - 3 / 2)
    (by linarith [hc_ge])
  have hrad : radLossUB / (2 * ((s.t : ℝ) * v - 3 / 2) - 1)
      ≤ radLossUB / (2 * (s.t : ℝ) - 1) * v + 12 / 100 := by
    have h1 : radLossUB / (2 * ((s.t : ℝ) * v - 3 / 2) - 1)
        ≤ radLossUB / (2 * (s.t : ℝ) - 4) := by
      apply div_le_div_of_nonneg_left
      -- CHECK: as above; fallback `gcongr`.
      · unfold radLossUB; norm_num
      · linarith [htR]
      · nlinarith [htR, hvR]
    have h2 : radLossUB / (2 * (s.t : ℝ) - 4)
        ≤ radLossUB / (2 * (s.t : ℝ) - 1) + 12 / 100 := by
      have hdiff : radLossUB / (2 * (s.t : ℝ) - 4)
          - radLossUB / (2 * (s.t : ℝ) - 1) ≤ 12 / 100 := by
        rw [div_sub_div _ _ (by linarith [htR]) (by linarith [htR]),
          div_le_iff₀ (mul_pos (by linarith [htR]) (by linarith [htR]))]
        -- CHECK: `div_sub_div : a/b - c/d = (a*d - c*b)/(b*d)`.
        unfold radLossUB
        nlinarith [htR, sq_nonneg ((s.t : ℝ) - 6)]
      linarith [hdiff]
    have h3 : radLossUB / (2 * (s.t : ℝ) - 1)
        ≤ radLossUB / (2 * (s.t : ℝ) - 1) * v := by
      apply le_mul_of_one_le_right _ hvR
      apply div_nonneg
      · unfold radLossUB; norm_num
      · linarith [htR]
    linarith [h1, h2, h3]
  have hconst : (1 : ℝ) - 3 / 2 * slopeLB - 12 / 100 ≥ -23 / 100 := by
    unfold slopeLB
    norm_num
  linarith [hscore, hrad, hconst]

/-! ## 13. Prime-sum infrastructure

Support lemmas for `primeSum_lower`: factorisation-log identity,
class splitting of `primeSum (gain s)`, and the `p ∣ N` / `p ∣ D`
class cost bounds. To be appended inside
`namespace GoormaghtighH2Spectral`, before the `#print axioms` lines.

Imports: everything used should already arrive transitively
(`Mathlib.Data.Nat.Factorization.Basic` is imported directly;
`Real.log_prod`, `finsum_eq_sum_of_support_subset`, `Finset.sum_union`
via `Cyclic.Global` / `ExponentialBounds`). If a name is not found,
the likely additions are `Mathlib.Data.Nat.PrimeFin` (for
`Nat.mem_primeFactors`) and
`Mathlib.Analysis.SpecialFunctions.Log.Basic` (for `Real.log_prod`).
No new OAI imports.

UNCERTAIN (flagged for the serialized check):
* `primeDivisors` def: `Nat.Primes` is a plain `def` for
  `{p // p.Prime}`, so the `Finset.subtype` result needs defeq
  unfolding to typecheck as `Finset Nat.Primes`. If it fails, use
  `show Finset {q // q.Prime} from ...` inside, or the attach/image
  construction noted at the def.
* `finsum_eq_sum_of_support_subset` is the additive name generated
  from `finprod_eq_prod_of_mulSupport_subset` (verified in
  Mathlib source, `Algebra/BigOperators/Finprod.lean:351`).
* `Finset.sum_map` / `Finset.subtype_map_of_mem` names verified in
  source; `Embedding.subtype` coercion in `sum_primeDivisors_eq`
  may need `simp` massaging (`Function.Embedding.coeFn_mk`).
* `Nat.prod_factorization_pow_eq_self` verified in
  `Data/Nat/Factorization/Defs.lean:97` (the old name
  `factorization_prod_pow_eq_self` is deprecated).
-/

/-- Prime divisors of `n` as a finset of `Nat.Primes`. -/
def primeDivisors (n : ℕ) : Finset Nat.Primes :=
  (n.primeFactors.subtype (fun q => Nat.Prime q)).map
    ⟨fun p => p, fun _a _b h => h⟩

theorem mem_primeDivisors {n : ℕ} {p : Nat.Primes} :
    p ∈ primeDivisors n ↔ p.val ∣ n ∧ n ≠ 0 := by
  constructor
  · intro hp
    obtain ⟨q, hq, hqp⟩ := Finset.mem_map.mp hp
    have hqmem : q.val ∈ n.primeFactors :=
      Finset.mem_subtype.mp hq
    rw [Nat.mem_primeFactors] at hqmem
    have hval : q.val = p.val := congrArg Subtype.val hqp
    exact ⟨hval ▸ hqmem.2.1, hqmem.2.2⟩
  · rintro ⟨h1, h2⟩
    apply Finset.mem_map.mpr
    exact ⟨⟨p.val, p.property⟩,
      Finset.mem_subtype.mpr
        (show p.val ∈ n.primeFactors from
          Nat.mem_primeFactors.mpr ⟨p.property, h1, h2⟩), rfl⟩

/-- Sums over `primeDivisors n` of a function of `p.val` are sums
over `n.primeFactors`. -/
theorem sum_primeDivisors_eq (n : ℕ) (F : ℕ → ℝ) :
    ∑ p ∈ primeDivisors n, F p.val = ∑ q ∈ n.primeFactors, F q := by
  apply Finset.sum_bij (fun p _ => p.val)
  · intro p hp
    rw [mem_primeDivisors] at hp
    rw [Nat.mem_primeFactors]
    exact ⟨p.property, hp.1, hp.2⟩
  · intro p _ q _ h
    exact Subtype.ext h
  · intro q hq
    rw [Nat.mem_primeFactors] at hq
    exact ⟨(⟨q, hq.1⟩ : Nat.Primes),
      mem_primeDivisors.mpr ⟨hq.2.1, hq.2.2⟩, rfl⟩
  · intro p _
    rfl

/-- `∑_{p ∣ n} v_p(n) log p = log n`. -/
theorem sum_factorization_mul_log {n : ℕ} (hn : n ≠ 0) :
    ∑ p ∈ primeDivisors n,
        (n.factorization p.val : ℝ) * Real.log p.val
      = Real.log n := by
  rw [sum_primeDivisors_eq n (fun q => (n.factorization q : ℝ) * Real.log q)]
  have hprod : (n : ℝ)
      = ∏ q ∈ n.primeFactors, (q : ℝ) ^ (n.factorization q) := by
    have h := Nat.prod_factorization_pow_eq_self hn
    rw [Finsupp.prod, Nat.support_factorization] at h
    exact_mod_cast h.symm
  rw [hprod, Real.log_prod]
  · apply Finset.sum_congr rfl
    intro q hq
    rw [Real.log_pow]
  · intro q hq
    have hqprime := Nat.prime_of_mem_primeFactors hq
    exact pow_ne_zero _ (Nat.cast_ne_zero.mpr hqprime.pos.ne')

/-- Finsum form of the factorisation-log identity. -/
theorem finsum_factorization_mul_log {n : ℕ} (hn : n ≠ 0) :
    ∑ᶠ p : Nat.Primes,
        (n.factorization p.val : ℝ) * Real.log p.val
      = Real.log n := by
  rw [finsum_eq_sum_of_support_subset _
    (s := primeDivisors n) ?_]
  · exact sum_factorization_mul_log hn
  · intro p hp
    simp only [Function.support, Set.mem_ofPred_eq, ne_eq,
      mul_eq_zero, not_or] at hp
    rw [Finset.mem_coe, mem_primeDivisors]
    refine ⟨?_, hn⟩
    -- `factorization p ≠ 0` and `p` prime give `p ∣ n`.
    by_contra hndvd
    apply hp.1
    have h : n.factorization p.val = 0 := by
      rw [Nat.factorization_def n p.property]
      exact padicValNat.eq_zero_of_not_dvd hndvd
    rw [h]
    norm_num

/-- `∑_{p ∣ n} log p ≤ log n` (each `v_p(n) ≥ 1` on the class). -/
theorem sum_log_primeDivisors_le {n : ℕ} (hn : n ≠ 0) :
    ∑ p ∈ primeDivisors n, Real.log p.val ≤ Real.log n := by
  rw [← sum_factorization_mul_log hn]
  apply Finset.sum_le_sum
  intro p hp
  rw [mem_primeDivisors] at hp
  have hfact : 1 ≤ n.factorization p.val :=
    p.property.factorization_pos_of_dvd hn hp.1
  have hlog : 0 ≤ Real.log p.val :=
    Real.log_nonneg (by exact_mod_cast p.property.one_le)
  have hfactR : (1 : ℝ) ≤ n.factorization p.val := by
    exact_mod_cast hfact
  nlinarith [hlog, hfactR]

/-! ### Gain values by class -/

theorem gain_of_dvd_N {s : Sol} {p : Nat.Primes}
    (hpy : ¬ p.val ∣ s.y) (hpN : p.val ∣ N s) :
    gain s p = min 0 (-1 + ((N s).factorization p.val : ℝ) / 3) := by
  unfold gain
  rw [ite_eq_right hpy, ite_eq_left hpN]

theorem gain_of_dvd_D {s : Sol} {p : Nat.Primes}
    (hpy : ¬ p.val ∣ s.y) (hpN : ¬ p.val ∣ N s)
    (hpD : p.val ∣ D s) :
    gain s p = min 0 (((D s).factorization p.val : ℝ) / 2 - 1) := by
  unfold gain
  rw [ite_eq_right hpy, ite_eq_right hpN, ite_eq_left hpD]

theorem gain_eq_zero_of_not_dvd {s : Sol} {p : Nat.Primes}
    (hpy : ¬ p.val ∣ s.y) (hpN : ¬ p.val ∣ N s)
    (hpD : ¬ p.val ∣ D s) (hp3 : p.val ≠ 3) :
    gain s p = 0 := by
  unfold gain
  rw [ite_eq_right hpy, ite_eq_right hpN, ite_eq_right hpD,
    ite_eq_right hp3]

/-! ### Disjointness of the classes -/

theorem primeDivisors_disjoint_of_forall {a b : ℕ}
    (h : ∀ p : Nat.Primes, p.val ∣ a → ¬ p.val ∣ b) :
    Disjoint (primeDivisors a) (primeDivisors b) := by
  rw [Finset.disjoint_left]
  intro p hp hp'
  rw [mem_primeDivisors] at hp hp'
  exact h p hp.1 hp'.1

theorem not_dvd_N_of_dvd_y {s : Sol} {p : Nat.Primes}
    (hpy : p.val ∣ s.y) : ¬ p.val ∣ N s := by
  intro hpN
  have h3y : p.val ∣ 3 * s.y := Dvd.dvd.mul_left hpy 3
  have h1 : p.val ∣ N s - 3 * s.y := Nat.dvd_sub hpN h3y
  unfold N at h1
  rw [Nat.add_sub_cancel_left] at h1
  exact p.property.not_dvd_one h1

theorem not_dvd_D_of_dvd_y {s : Sol} {p : Nat.Primes}
    (hpy : p.val ∣ s.y) : ¬ p.val ∣ D s := by
  intro hpD
  have h1 : p.val ∣ s.y - D s := Nat.dvd_sub hpy hpD
  unfold D at h1
  rw [Nat.sub_sub_self (by have := s.hy; omega : 1 ≤ s.y)] at h1
  exact p.property.not_dvd_one h1

theorem not_dvd_D_of_dvd_N {s : Sol} {p : Nat.Primes}
    (hpN : p.val ∣ N s) : ¬ p.val ∣ D s := by
  intro hpD
  -- Common divisor of `N = 3y+1` and `D = y-1` divides `4`;
  -- but `D` is odd (`y` even), so `p ≠ 2`, contradiction.
  have h4 : p.val ∣ 4 := by
    have h1 : p.val ∣ N s - 3 * D s :=
      Nat.dvd_sub hpN (Dvd.dvd.mul_left hpD 3)
    have hy : 1 ≤ s.y := by have := s.hy; omega
    have heq : N s - 3 * D s = 4 := by
      unfold N D
      omega
    rwa [heq] at h1
  have hp2 : p.val ∣ 2 := by
    have h' : p.val ∣ 2 ^ 2 := by
      have h42 : (4 : ℕ) = 2 ^ 2 := by norm_num
      rwa [h42] at h4
    exact p.property.dvd_of_dvd_pow h'
  have hpeq2 : p.val = 2 :=
    (Nat.prime_dvd_prime_iff_eq p.property Nat.prime_two).mp hp2
  rw [hpeq2] at hpD
  unfold D at hpD
  have h4y := s.h4
  have hy := s.hy
  omega

theorem disjoint_primeDivisors_y_N (s : Sol) :
    Disjoint (primeDivisors s.y) (primeDivisors (N s)) :=
  primeDivisors_disjoint_of_forall fun _ hpy => not_dvd_N_of_dvd_y hpy

theorem disjoint_primeDivisors_y_D (s : Sol) :
    Disjoint (primeDivisors s.y) (primeDivisors (D s)) :=
  primeDivisors_disjoint_of_forall fun _ hpy => not_dvd_D_of_dvd_y hpy

theorem disjoint_primeDivisors_N_D (s : Sol) :
    Disjoint (primeDivisors (N s)) (primeDivisors (D s)) :=
  primeDivisors_disjoint_of_forall fun _ hpN => not_dvd_D_of_dvd_N hpN

/-! ### Class cost bounds

Termwise: for `k = v_p(N) ≥ 1`,
`min 0 (-1 + k/3) ≥ -(2/3) k` (both branches: `0 ≥ -(2/3)k` and
`-1 + k/3 + (2/3)k = k - 1 ≥ 0`). Similarly
`min 0 (k/2 - 1) ≥ -(1/2) k` for `k ≥ 1`. Summing against
`log p ≥ 0` and using the factorisation-log identity gives the
audit §3 costs `-(2/3) log N` and `-(1/2) log D` directly,
without the `∑_{p∣N} log p ≤ log N` detour. -/

theorem sum_gain_N_ge (s : Sol) :
    -(2 / 3) * Real.log (N s)
      ≤ ∑ p ∈ primeDivisors (N s), gain s p * Real.log p.val := by
  have hN0 : N s ≠ 0 := by unfold N; omega
  rw [← sum_factorization_mul_log hN0, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro p hp
  rw [mem_primeDivisors] at hp
  have hpy : ¬ p.val ∣ s.y := by
    intro h
    exact not_dvd_N_of_dvd_y h hp.1
  rw [gain_of_dvd_N hpy hp.1]
  have hfact : 1 ≤ (N s).factorization p.val :=
    p.property.factorization_pos_of_dvd hN0 hp.1
  have hfactR : (1 : ℝ) ≤ (N s).factorization p.val := by
    exact_mod_cast hfact
  have hlog : 0 ≤ Real.log p.val :=
    Real.log_nonneg (by exact_mod_cast p.property.one_le)
  have hgain : -(2 / 3) * ((N s).factorization p.val : ℝ)
      ≤ min 0 (-1 + ((N s).factorization p.val : ℝ) / 3) := by
    apply le_min
    · nlinarith [hfactR]
    · linarith [hfactR]
  calc -(2 / 3) * (((N s).factorization p.val : ℝ) * Real.log p.val)
      = (-(2 / 3) * ((N s).factorization p.val : ℝ))
          * Real.log p.val := by ring
    _ ≤ min 0 (-1 + ((N s).factorization p.val : ℝ) / 3)
          * Real.log p.val :=
        mul_le_mul_of_nonneg_right hgain hlog

theorem sum_gain_D_ge (s : Sol) :
    -(1 / 2) * Real.log (D s)
      ≤ ∑ p ∈ primeDivisors (D s), gain s p * Real.log p.val := by
  have hD0 : D s ≠ 0 := by unfold D; have := s.hy; omega
  rw [← sum_factorization_mul_log hD0, Finset.mul_sum]
  apply Finset.sum_le_sum
  intro p hp
  rw [mem_primeDivisors] at hp
  have hpy : ¬ p.val ∣ s.y := by
    intro h
    exact not_dvd_D_of_dvd_y h hp.1
  have hpN : ¬ p.val ∣ N s := by
    intro h
    exact not_dvd_D_of_dvd_N h hp.1
  rw [gain_of_dvd_D hpy hpN hp.1]
  have hfact : 1 ≤ (D s).factorization p.val :=
    p.property.factorization_pos_of_dvd hD0 hp.1
  have hfactR : (1 : ℝ) ≤ (D s).factorization p.val := by
    exact_mod_cast hfact
  have hlog : 0 ≤ Real.log p.val :=
    Real.log_nonneg (by exact_mod_cast p.property.one_le)
  have hgain : -(1 / 2) * ((D s).factorization p.val : ℝ)
      ≤ min 0 (((D s).factorization p.val : ℝ) / 2 - 1) := by
    apply le_min
    · nlinarith [hfactR]
    · linarith [hfactR]
  calc -(1 / 2) * (((D s).factorization p.val : ℝ) * Real.log p.val)
      = (-(1 / 2) * ((D s).factorization p.val : ℝ))
          * Real.log p.val := by ring
    _ ≤ min 0 (((D s).factorization p.val : ℝ) / 2 - 1)
          * Real.log p.val :=
        mul_le_mul_of_nonneg_right hgain hlog

/-! ### Splitting `primeSum (gain s)` -/

/-- The prime `3` as an element of `Nat.Primes`. -/
def primeThree : Nat.Primes := ⟨3, by decide⟩

theorem primeThree_val : primeThree.val = 3 := rfl

theorem not_three_dvd_N (s : Sol) : ¬ 3 ∣ N s := by
  intro h
  obtain ⟨k, hk⟩ := h
  unfold N at hk
  omega

theorem not_three_dvd_D (s : Sol) : ¬ 3 ∣ D s := by
  unfold D
  have hy := s.hy
  rcases s.hmod with h | h <;> omega

/-- Exact splitting of `primeSum (gain s)` into the three divisor
classes plus the `p = 3` term, present exactly when `3 ∤ y`
(the `y ≡ 8 (mod 12)` branch; when `3 ∣ y` the prime 3 is already
in the Active class and there is no extra term — branch
exclusivity from audit §3). -/
theorem primeSum_gain_eq (s : Sol) :
    primeSum (gain s)
      = (∑ p ∈ primeDivisors s.y, gain s p * Real.log p.val)
        + (∑ p ∈ primeDivisors (N s), gain s p * Real.log p.val)
        + (∑ p ∈ primeDivisors (D s), gain s p * Real.log p.val)
        + (if 3 ∣ s.y then 0 else -(1 / 2) * Real.log 3) := by
  have hy0 : s.y ≠ 0 := by have := s.hy; omega
  have hN0 : N s ≠ 0 := by unfold N; omega
  have hD0 : D s ≠ 0 := by unfold D; have := s.hy; omega
  set T : Finset Nat.Primes :=
    primeDivisors s.y ∪ primeDivisors (N s) ∪ primeDivisors (D s)
      ∪ {primeThree} with hT
  have hsum : primeSum (gain s)
      = ∑ p ∈ T, gain s p * Real.log p.val := by
    unfold primeSum
    apply finsum_eq_sum_of_support_subset
    intro p hp
    simp only [Function.support, Set.mem_ofPred_eq, ne_eq,
      mul_eq_zero, not_or] at hp
    by_contra hpT
    rw [hT] at hpT
    have hpT1 : p ∉ primeDivisors s.y ∪ primeDivisors (N s)
        ∪ primeDivisors (D s) := fun h =>
      hpT (Finset.mem_union.mpr (Or.inl h))
    have hpT2 : p ≠ primeThree := fun h =>
      hpT (Finset.mem_union.mpr
        (Or.inr (Finset.mem_singleton.mpr h)))
    have hpTy : p ∉ primeDivisors s.y := fun h =>
      hpT1 (Finset.mem_union.mpr (Or.inl
        (Finset.mem_union.mpr (Or.inl h))))
    have hpTN : p ∉ primeDivisors (N s) := fun h =>
      hpT1 (Finset.mem_union.mpr (Or.inl
        (Finset.mem_union.mpr (Or.inr h))))
    have hpTD : p ∉ primeDivisors (D s) := fun h =>
      hpT1 (Finset.mem_union.mpr (Or.inr h))
    -- Outside `T`: `p ∤ y, N, D` and `p ≠ 3`, so `gain s p = 0`.
    have hpy : ¬ p.val ∣ s.y := fun h =>
      hpTy (mem_primeDivisors.mpr ⟨h, hy0⟩)
    have hpN : ¬ p.val ∣ N s := fun h =>
      hpTN (mem_primeDivisors.mpr ⟨h, hN0⟩)
    have hpD : ¬ p.val ∣ D s := fun h =>
      hpTD (mem_primeDivisors.mpr ⟨h, hD0⟩)
    have hp3 : p.val ≠ 3 := by
      intro h
      exact hpT2 (Subtype.ext h)
    exact hp.1 (gain_eq_zero_of_not_dvd hpy hpN hpD hp3)
  rw [hsum, hT]
  have hdisj1 : Disjoint
      (primeDivisors s.y ∪ primeDivisors (N s))
      (primeDivisors (D s)) := by
    rw [Finset.disjoint_union_left]
    exact ⟨disjoint_primeDivisors_y_D s,
      disjoint_primeDivisors_N_D s⟩
  by_cases h3y : 3 ∣ s.y
  · -- `primeThree` already in the Active class; no extra term.
    have hmem : primeThree ∈ primeDivisors s.y := by
      rw [mem_primeDivisors, primeThree_val]
      exact ⟨h3y, hy0⟩
    have hT' : primeDivisors s.y ∪ primeDivisors (N s)
        ∪ primeDivisors (D s) ∪ {primeThree}
        = primeDivisors s.y ∪ primeDivisors (N s)
          ∪ primeDivisors (D s) := by
      rw [Finset.union_eq_left]
      intro p hp
      rw [Finset.mem_singleton] at hp
      rw [hp]
      exact Finset.mem_union_left _ (Finset.mem_union_left _ hmem)
    rw [hT', Finset.sum_union hdisj1,
      Finset.sum_union (disjoint_primeDivisors_y_N s),
      ite_eq_left h3y]
    ring
  · -- `primeThree` in no class; contributes `-(1/2) log 3`.
    have hnotmem : primeThree ∉ primeDivisors s.y
        ∪ primeDivisors (N s) ∪ primeDivisors (D s) := by
      simp only [Finset.mem_union, mem_primeDivisors,
        primeThree_val, not_or, not_and]
      exact ⟨⟨fun h _ => h3y h,
        fun h _ => not_three_dvd_N s h⟩,
        fun h _ => not_three_dvd_D s h⟩
    have hdisj2 : Disjoint
        (primeDivisors s.y ∪ primeDivisors (N s)
          ∪ primeDivisors (D s)) {primeThree} := by
      rw [Finset.disjoint_singleton_right]
      exact hnotmem
    have hgain3 : gain s primeThree = -1 / 2 := by
      unfold gain
      rw [primeThree_val, ite_eq_right h3y,
        ite_eq_right (not_three_dvd_N s),
        ite_eq_right (not_three_dvd_D s), ite_eq_left rfl]
    rw [Finset.sum_union hdisj2, Finset.sum_union hdisj1,
      Finset.sum_union (disjoint_primeDivisors_y_N s),
      Finset.sum_singleton, hgain3, primeThree_val,
      ite_eq_right h3y]
    ring

/-- Interface form for the assembly: per-class lower bounds plus
the branch-exclusive `p = 3` term bound `primeSum (gain s)`
from below. The assembly supplies the Active-class bound `A`;
`B = -(2/3) log (N s)` and `C = -(1/2) log (D s)` can be taken
from `sum_gain_N_ge` / `sum_gain_D_ge`. -/
theorem primeSum_gain_ge_of_classes (s : Sol) {A B C : ℝ}
    (hA : A ≤ ∑ p ∈ primeDivisors s.y,
      gain s p * Real.log p.val)
    (hB : B ≤ ∑ p ∈ primeDivisors (N s),
      gain s p * Real.log p.val)
    (hC : C ≤ ∑ p ∈ primeDivisors (D s),
      gain s p * Real.log p.val) :
    A + B + C + (if 3 ∣ s.y then 0 else -(1 / 2) * Real.log 3)
      ≤ primeSum (gain s) := by
  rw [primeSum_gain_eq]
  linarith [hA, hB, hC]

/-- Specialised interface with the `N`/`D` costs already inserted:
only the Active-class lower bound remains to be supplied. -/
theorem primeSum_gain_ge_of_active (s : Sol) {A : ℝ}
    (hA : A ≤ ∑ p ∈ primeDivisors s.y,
      gain s p * Real.log p.val) :
    A + (-(2 / 3) * Real.log (N s)) + (-(1 / 2) * Real.log (D s))
        + (if 3 ∣ s.y then 0 else -(1 / 2) * Real.log 3)
      ≤ primeSum (gain s) :=
  primeSum_gain_ge_of_classes s hA (sum_gain_N_ge s)
    (sum_gain_D_ge s)

/-! ## 14. Prime-sum assembly: `primeSum_lower`

Discharges the last `AdapterInputs` field from the checked §12
per-prime Active bounds and §13 prime-sum infrastructure.
Branch-exclusive `p = 3` accounting: if `3 ∣ y` the Active class
pays `(23/100) log 3` and there is no off-class term; if `3 ∤ y`
there is no Active `p = 3` loss and the off-class term is
`-(1/2) log 3`.  The `p = 2` Active extra contributes
`+2 * slopeLB * log 2`.  Constant slack in the worst branch
(`3 ∤ y`), with `overhead ≤ 1.13`: `≈ 0.0337` (python3-checked;
see header of `drafts/primeSum_lower.lean.txt` for the same
accounting).  No new imports. -/

/-- The prime `2` as an element of `Nat.Primes`. -/
def primeTwo : Nat.Primes := ⟨2, Nat.prime_two⟩

theorem primeTwo_val : primeTwo.val = 2 := rfl

/-- `overhead ≤ 1.13` (exact value `1.12405…`).  Uses
`7^5 < 3^3 * 5^4` for `log 7`, since `ExponentialBounds` has no
`log_seven` bound. -/
theorem overhead_le : overhead ≤ 113 / 100 := by
  have hlog7 : Real.log 7 ≤ 194672 / 100000 := by
    have h1 : Real.log ((7 : ℝ) ^ 5) ≤ Real.log (3 ^ 3 * 5 ^ 4 : ℝ) := by
      apply Real.log_le_log (by positivity)
      norm_num
    rw [Real.log_pow, Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow] at h1
    have h3 := Real.log_three_lt_d9
    have h5 := Real.log_five_lt_d9
    push_cast at h1
    linarith
  have hbudget : budget (7 / 4)
      = 20 / 3 * Real.log 7 - 28 / 3 * Real.log 2
        - 2 * Real.log 3 - 483 / 100 := by
    unfold budget
    have h4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
      norm_num
    have h34 : Real.log (7 / 4 - 1 : ℝ)
        = Real.log 3 - 2 * Real.log 2 := by
      rw [show (7 / 4 - 1 : ℝ) = 3 / 4 by norm_num,
        Real.log_div (by norm_num) (by norm_num), h4]
    rw [Real.log_div (by norm_num) (by norm_num), h34, h4]
    ring
  have h2lo := Real.log_two_gt_d9
  have h3lo := Real.log_three_gt_d9
  have h3hi := Real.log_three_lt_d9
  unfold overhead
  rw [hbudget]
  have hmax : max 0 (Real.log 3
      + (20 / 3 * Real.log 7 - 28 / 3 * Real.log 2
        - 2 * Real.log 3 - 483 / 100)) ≤ 5805 / 10000 := by
    apply max_le (by norm_num)
    linarith
  linarith

/-- Active-class sum bound: §12 per-prime bounds summed against
`log p`, using `∑_{p ∣ y} v_p(y) log p = log y`.  The `p = 2`
extra gives `+2 * slopeLB * log 2`; the `p = 3` loss
`(23/100) log 3` appears only when `3 ∣ y`. -/
theorem sum_gain_y_ge (s : Sol) :
    slopeLB * (s.t : ℝ) * Real.log s.y
        - radLossUB / (2 * (s.t : ℝ) - 1) * Real.log s.y
        + 2 * slopeLB * Real.log 2
        - (if 3 ∣ s.y then 23 / 100 * Real.log 3 else 0)
      ≤ ∑ p ∈ primeDivisors s.y, gain s p * Real.log p.val := by
  have hy0 : s.y ≠ 0 := by have := s.hy; omega
  -- Per-prime lower bound, with the `p = 2` / `p = 3` extra
  -- folded into one term.
  set extra : Nat.Primes → ℝ := fun p =>
    if p.val = 2 then 2 * slopeLB
    else if p.val = 3 then -23 / 100 else 0 with hextra_def
  have hper : ∀ p ∈ primeDivisors s.y,
      (slopeLB * ((s.t : ℝ) * (s.y.factorization p.val : ℝ))
          - radLossUB / (2 * (s.t : ℝ) - 1)
            * (s.y.factorization p.val : ℝ)
          + extra p) * Real.log p.val
        ≤ gain s p * Real.log p.val := by
    intro p hp
    rw [mem_primeDivisors] at hp
    have hlog : 0 ≤ Real.log p.val :=
      Real.log_nonneg (by exact_mod_cast p.property.one_le)
    apply mul_le_mul_of_nonneg_right _ hlog
    by_cases hp3 : p.val = 3
    · have h := gain_active_lower_three s p hp.1 hp3
      have he : extra p = -23 / 100 := by
        rw [hextra_def]
        simp [hp3]
      rw [he]
      linarith [h]
    · have h := gain_active_lower_ne_three s p hp.1 hp3
      have he : extra p
          = if p.val = 2 then 2 * slopeLB else 0 := by
        rw [hextra_def]
        simp [hp3]
      rw [he]
      linarith [h]
  have hsum_le := Finset.sum_le_sum hper
  -- Evaluate the lower-bound sum.
  have hsum_eq :
      ∑ p ∈ primeDivisors s.y,
          (slopeLB * ((s.t : ℝ) * (s.y.factorization p.val : ℝ))
              - radLossUB / (2 * (s.t : ℝ) - 1)
                * (s.y.factorization p.val : ℝ)
              + extra p) * Real.log p.val
        = slopeLB * (s.t : ℝ) * Real.log s.y
            - radLossUB / (2 * (s.t : ℝ) - 1) * Real.log s.y
            + ∑ p ∈ primeDivisors s.y, extra p * Real.log p.val := by
    have hcong : ∀ p ∈ primeDivisors s.y,
        (slopeLB * ((s.t : ℝ) * (s.y.factorization p.val : ℝ))
            - radLossUB / (2 * (s.t : ℝ) - 1)
              * (s.y.factorization p.val : ℝ)
            + extra p) * Real.log p.val
          = (slopeLB * (s.t : ℝ))
              * ((s.y.factorization p.val : ℝ) * Real.log p.val)
            - (radLossUB / (2 * (s.t : ℝ) - 1))
              * ((s.y.factorization p.val : ℝ) * Real.log p.val)
            + extra p * Real.log p.val := by
      intro p _
      ring
    rw [Finset.sum_congr rfl hcong, Finset.sum_add_distrib,
      Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.mul_sum,
      sum_factorization_mul_log hy0]
  -- Bound the extra sum from below by its `p = 2` and `p = 3`
  -- terms (the latter present only when `3 ∣ y`).
  have hslope_pos : 0 < slopeLB := by
    unfold slopeLB; norm_num
  have h2mem : primeTwo ∈ primeDivisors s.y := by
    rw [mem_primeDivisors]
    refine ⟨?_, hy0⟩
    exact dvd_trans (by norm_num : 2 ∣ 4) s.h4
  have h3mem : primeThree ∈ primeDivisors s.y ↔ 3 ∣ s.y := by
    rw [mem_primeDivisors, primeThree_val]
    exact ⟨fun h => h.1, fun h => ⟨h, hy0⟩⟩
  have hextra_ge :
      2 * slopeLB * Real.log 2
          - (if 3 ∣ s.y then 23 / 100 * Real.log 3 else 0)
        ≤ ∑ p ∈ primeDivisors s.y, extra p * Real.log p.val := by
    have hpoint : ∀ p ∈ primeDivisors s.y,
        (if primeTwo = p then 2 * slopeLB * Real.log 2 else 0)
            + (if primeThree = p
                then -(23 / 100 * Real.log 3) else 0)
          ≤ extra p * Real.log p.val := by
      intro p _
      by_cases hp2 : p.val = 2
      · have hpeq : primeTwo = p := Subtype.ext hp2.symm
        have hp3 : primeThree ≠ p := by
          intro h
          have : (3 : ℕ) = 2 := by
            have h1 := congrArg Subtype.val h
            rw [primeThree_val, hp2] at h1
            exact h1
          norm_num at this
        rw [ite_eq_left hpeq, ite_eq_right hp3, hextra_def]
        simp [hp2]
      · by_cases hp3 : p.val = 3
        · have hpeq : primeThree = p := Subtype.ext hp3.symm
          have hp2' : primeTwo ≠ p := by
            intro h
            have : (2 : ℕ) = 3 := by
              have h1 := congrArg Subtype.val h
              rw [primeTwo_val, hp3] at h1
              exact h1
            norm_num at this
          rw [ite_eq_right hp2', ite_eq_left hpeq, hextra_def]
          simp only [hp3]
          norm_num
        · have hp2' : primeTwo ≠ p := by
            intro h
            apply hp2
            have h1 := congrArg Subtype.val h
            rw [primeTwo_val] at h1
            exact h1.symm
          have hp3' : primeThree ≠ p := by
            intro h
            apply hp3
            have h1 := congrArg Subtype.val h
            rw [primeThree_val] at h1
            exact h1.symm
          rw [ite_eq_right hp2', ite_eq_right hp3', hextra_def]
          simp [hp2, hp3]
    have hgsum :
        ∑ p ∈ primeDivisors s.y,
            ((if primeTwo = p then 2 * slopeLB * Real.log 2 else 0)
              + (if primeThree = p
                  then -(23 / 100 * Real.log 3) else 0))
          = 2 * slopeLB * Real.log 2
            - (if 3 ∣ s.y then 23 / 100 * Real.log 3 else 0) := by
      rw [Finset.sum_add_distrib, Finset.sum_ite_eq,
        Finset.sum_ite_eq, ite_eq_left h2mem]
      by_cases h3 : 3 ∣ s.y
      · rw [ite_eq_left (h3mem.mpr h3), ite_eq_left h3]
        ring
      · rw [ite_eq_right (fun h => h3 (h3mem.mp h)), ite_eq_right h3]
        ring
    rw [← hgsum]
    exact Finset.sum_le_sum hpoint
  linarith [hsum_le, hsum_eq, hextra_ge]

/-- The `primeSum_lower` field of `AdapterInputs`, discharged.
Constant accounting (worst branch `3 ∤ y`, slack `≈ 0.0337`):
`constUB - (2/3)log 4 - 1/1000 - overhead + 2·slopeLB·log 2
  - (7/6)log 3 - (2/3)/3000 ≥ 0`, where `(7/6)log 3` is the
`N`-cost `(2/3)log 3` plus the off-class `(1/2)log 3`; in the
`3 ∣ y` branch `(7/6)log 3` is replaced by
`(2/3 + 23/100)log 3`, with larger slack. -/
theorem primeSum_lower_of_sol (s : Sol) :
    slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (constUB - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s) := by
  have hyR : (2000 : ℝ) ≤ s.y := by
    have := s.hy
    exact_mod_cast this.le
  have hypos : (0 : ℝ) < s.y := by linarith
  have hlogN : Real.log (N s)
      ≤ Real.log s.y + Real.log 3 + 1 / 3000 := by
    have hN_eq : (N s : ℝ) = s.y * (3 + 1 / s.y) := by
      unfold N
      push_cast
      field_simp
    rw [hN_eq, Real.log_mul hypos.ne' (by positivity)]
    have h1 : Real.log (3 + 1 / (s.y : ℝ))
        ≤ Real.log 3 + 1 / 3000 := by
      have h2 : (3 : ℝ) + 1 / s.y ≤ 3 * (1 + 1 / 3000) := by
        have h3 : (1 : ℝ) / s.y ≤ 1 / 2000 := by
          apply one_div_le_one_div_of_le (by norm_num) hyR
        linarith
      calc Real.log (3 + 1 / (s.y : ℝ))
          ≤ Real.log (3 * (1 + 1 / 3000 : ℝ)) :=
            Real.log_le_log (by positivity) h2
        _ = Real.log 3 + Real.log (1 + 1 / 3000 : ℝ) := by
            rw [Real.log_mul (by norm_num) (by norm_num)]
        _ ≤ Real.log 3 + 1 / 3000 := by
            have h := Real.log_le_sub_one_of_pos
              (show (0 : ℝ) < 1 + 1 / 3000 by norm_num)
            linarith
    linarith
  have hlogD : Real.log (D s) ≤ Real.log s.y := by
    apply Real.log_le_log
    · have hy := s.hy
      unfold D
      exact_mod_cast (by omega : 0 < s.y - 1)
    · unfold D
      exact_mod_cast Nat.sub_le s.y 1
  have hover := overhead_le
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
    norm_num
  have hmain := primeSum_gain_ge_of_active s (sum_gain_y_ge s)
  have hexpand :
      (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        = 7 / 6 * Real.log s.y
          + radLossUB / (2 * (s.t : ℝ) - 1) * Real.log s.y := by
    ring
  rw [hexpand]
  unfold slopeLB at hmain ⊢
  unfold constUB
  by_cases h3 : 3 ∣ s.y
  · rw [ite_eq_left h3, ite_eq_left h3] at hmain
    linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]
  · rw [ite_eq_right h3, ite_eq_right h3] at hmain
    linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]

/-- Branch A sharpening of `primeSum_lower_of_sol`: on
`s.y % 12 = 0` the `3 ∣ y` branch is forced, and its constant
accounting closes at `constA = 202/100` (required `≈ 2.01965`,
margin `≈ 0.00035`; audit `drafts/spectral_branchA_p3_audit.md`
§4). Proof copied from `primeSum_lower_of_sol` with the
`3 ∤ y` branch deleted. -/
theorem primeSum_lower_branchA (s : Sol) (hA : s.y % 12 = 0) :
    slopeLB * (s.t : ℝ) * Real.log s.y
        - (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        - (constA - 2 / 3 * Real.log 4 - 1 / 1000 - overhead)
      ≤ primeSum (gain s) := by
  have hyR : (2000 : ℝ) ≤ s.y := by
    have := s.hy
    exact_mod_cast this.le
  have hypos : (0 : ℝ) < s.y := by linarith
  have hlogN : Real.log (N s)
      ≤ Real.log s.y + Real.log 3 + 1 / 3000 := by
    have hN_eq : (N s : ℝ) = s.y * (3 + 1 / s.y) := by
      unfold N
      push_cast
      field_simp
    rw [hN_eq, Real.log_mul hypos.ne' (by positivity)]
    have h1 : Real.log (3 + 1 / (s.y : ℝ))
        ≤ Real.log 3 + 1 / 3000 := by
      have h2 : (3 : ℝ) + 1 / s.y ≤ 3 * (1 + 1 / 3000) := by
        have h3 : (1 : ℝ) / s.y ≤ 1 / 2000 := by
          apply one_div_le_one_div_of_le (by norm_num) hyR
        linarith
      calc Real.log (3 + 1 / (s.y : ℝ))
          ≤ Real.log (3 * (1 + 1 / 3000 : ℝ)) :=
            Real.log_le_log (by positivity) h2
        _ = Real.log 3 + Real.log (1 + 1 / 3000 : ℝ) := by
            rw [Real.log_mul (by norm_num) (by norm_num)]
        _ ≤ Real.log 3 + 1 / 3000 := by
            have h := Real.log_le_sub_one_of_pos
              (show (0 : ℝ) < 1 + 1 / 3000 by norm_num)
            linarith
    linarith
  have hlogD : Real.log (D s) ≤ Real.log s.y := by
    apply Real.log_le_log
    · have hy := s.hy
      unfold D
      exact_mod_cast (by omega : 0 < s.y - 1)
    · unfold D
      exact_mod_cast Nat.sub_le s.y 1
  have hover := overhead_le
  have h2lo := Real.log_two_gt_d9
  have h2hi := Real.log_two_lt_d9
  have h3hi := Real.log_three_lt_d9
  have hlog4 : Real.log (4 : ℝ) = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
    norm_num
  have hmain := primeSum_gain_ge_of_active s (sum_gain_y_ge s)
  have hexpand :
      (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        = 7 / 6 * Real.log s.y
          + radLossUB / (2 * (s.t : ℝ) - 1) * Real.log s.y := by
    ring
  rw [hexpand]
  unfold slopeLB at hmain ⊢
  unfold constA
  have h3 : 3 ∣ s.y := Nat.dvd_of_mod_eq_zero (by omega)
  rw [ite_eq_left h3, ite_eq_left h3] at hmain
  linarith [hmain, hlogN, hlogD, hover, h2lo, h2hi, h3hi, hlog4]

-- Suggested additions to the `#print axioms` block:
-- #print axioms overhead_le
-- #print axioms sum_gain_y_ge
-- #print axioms primeSum_lower_of_sol

/-! ## 15. Final assembly: conditional only on `hg`

All ten `AdapterInputs` fields are now discharged
unconditionally (§7: `arch`, `envelope`, `gain_finite`,
`log_y`; §8: `active_y`; §9: `three_X`, `other`; plus
`inactive_N`, `light_D`, `primeSum_lower`), so the spectral
tail bound for the open H2 slice (`4 ∣ y`, `y > 2000`,
`y % 12 ∈ {0, 8}`, `t ≥ 6`) is conditional on the single
hypothesis `hg : Global Shape.Local`:

* `t_le_22`: `t ≤ 22` on the whole open remainder;
* `t_le_21`: `t ≤ 21` once `log y ≥ 8.2` (in particular
  `y > 3700`; with exact unrounded constants the audit
  threshold is `y > ~3010`, but the rounded constants in
  this file prove the stated one).

Discharging `hg` itself is upstream work, deliberately not
imported here: at openai/math `d8a83e95f278` it is
`global_of_spectral @Spectral.inequality localBridge`,
mirroring Tariolle's `lean/Conditional.lean`
(arXiv:2612.26449v1). Wiring that in means importing the
spectral-inequality and local-bridge modules and supplying
that term for `hg`; nothing else in this file changes.

This does not close R1.H2. It reduces the open remainder to
finitely many fixed-`t` curves `x^2 + x + 1 = R_{2t}(y)`
with `6 ≤ t ≤ 22` (and `t ≤ 21` for `log y ≥ 8.2`); on
`y ≡ 8 (mod 12)`, where every prime factor of `t` is
`≡ 1 (mod 6)`, only `t ∈ {7, 13, 19}` survive. Composite
`t` do not pull back to lower curves (`d ∣ t` gives
divisibility `R_{2d}(y) ∣ x^2 + x + 1`, not equality on
the lower curve), so each remaining `t` still needs its
own argument. -/

/-- All adapter inputs, assembled from the discharged fields.
Field order in `AdapterInputs`: `active_y`, `inactive_N`,
`light_D`, `three_X`, `other`, `arch`, `envelope`,
`gain_finite`, `primeSum_lower`, `log_y`. -/
theorem adapter_inputs_of_sol (s : Sol) : AdapterInputs s where
  active_y := active_y_of_sol s
  inactive_N := inactive_N_of_sol s
  light_D := light_D_of_sol s
  three_X := three_X_of_sol s
  other := other_of_sol s
  arch := arch_of_sol s
  envelope := envelope_of_sol s
  gain_finite := gain_finite_of_sol s
  primeSum_lower := primeSum_lower_of_sol s
  log_y := log_y_of_sol s

/-- The spectral inequality conditional only on
`hg : Global Shape.Local`. -/
theorem spectral_ineq (hg : Global Shape.Local) (s : Sol) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constUB :=
  spectral_ineq_of_global hg s (adapter_inputs_of_sol s)

/-- Spectral inequality on Branch A with the sharper constant. -/
theorem spectral_ineq_branchA (hg : Global Shape.Local) (s : Sol)
    (hA : s.y % 12 = 0) :
    (slopeLB - 2 / 3) * (s.t : ℝ) * Real.log s.y
      ≤ (7 / 6 + radLossUB / (2 * (s.t : ℝ) - 1)) * Real.log s.y
        + constA :=
  spectral_ineq_of_primeSum_lower hg s (adapter_inputs_of_sol s)
    (primeSum_lower_branchA s hA)

/-- Tail bound on the whole open remainder, conditional only
on `hg : Global Shape.Local`: `t ≤ 22`. -/
theorem t_le_22 (hg : Global Shape.Local) (s : Sol) :
    s.t ≤ 22 :=
  t_le_22_of_global hg s (adapter_inputs_of_sol s)

/-- Sharper tail bound once `log y ≥ 8.2` (e.g. `y > 3700`),
conditional only on `hg : Global Shape.Local`: `t ≤ 21`.
On `y ≡ 8 (mod 12)` this leaves `t ∈ {7, 13, 19}` given
every prime factor of `t` is `≡ 1 (mod 6)` (leaf H2). -/
theorem t_le_21 (hg : Global Shape.Local) (s : Sol)
    (hlog : 82 / 10 ≤ Real.log s.y) : s.t ≤ 21 :=
  t_le_21_of_global hg s (adapter_inputs_of_sol s) hlog

/-- Height bound on curve C19, conditional only on
`hg : Global Shape.Local`: a `Sol` with `t = 19` has
`log y < 36` (in fact `log y ≤ 26085000/733691`). -/
theorem log_y_lt_36_of_t_eq_19 (hg : Global Shape.Local) (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 36 := by
  have h := spectral_ineq hg s
  have htR : (s.t : ℝ) = 19 := by
    rw [ht]
    norm_num
  rw [htR] at h
  exact cutoff_19 h

/-- Weaker form matching the brief target: `t = 19` forces
`log y < 42`, conditional only on `hg : Global Shape.Local`.
Equivalently, no `Sol` with `t = 19` has `42 ≤ log y`. -/
theorem log_y_lt_42_of_t_eq_19 (hg : Global Shape.Local) (s : Sol)
    (ht : s.t = 19) : Real.log s.y < 42 := by
  have h36 := log_y_lt_36_of_t_eq_19 hg s ht
  linarith

/-- Branch A height bound at `t = 20`: `y < 1800000`.
`log y ≤ 26260/1827 = 14.37328…` and
`log 1800000 = 6 log 2 + 2 log 3 + 5 log 5 > 14.403` by d9. -/
theorem y_lt_1800000_of_t_eq_20_branchA (hg : Global Shape.Local)
    (s : Sol) (hA : s.y % 12 = 0) (ht : s.t = 20) :
    s.y < 1800000 := by
  have h := spectral_ineq_branchA hg s hA
  have htR : (s.t : ℝ) = 20 := by rw [ht]; norm_num
  rw [htR] at h
  have hL := cutoff_20_branchA h
  by_contra hcon
  push Not at hcon
  have hlog : Real.log 1800000 ≤ Real.log s.y :=
    Real.log_le_log (by norm_num) (by exact_mod_cast hcon)
  have hfact : Real.log (1800000 : ℝ)
      = 6 * Real.log 2 + 2 * Real.log 3 + 5 * Real.log 5 := by
    rw [show (1800000 : ℝ) = 2 ^ 6 * 3 ^ 2 * 5 ^ 5 by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow, Real.log_pow]
    norm_num
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith

/-- Branch A height bound at `t = 21`: `y < 12800`.
`log y ≤ 24846000/2638577 = 9.41643…` and
`log 12800 = 9 log 2 + 2 log 5 > 9.457` by d9. -/
theorem y_lt_12800_of_t_eq_21_branchA (hg : Global Shape.Local)
    (s : Sol) (hA : s.y % 12 = 0) (ht : s.t = 21) :
    s.y < 12800 := by
  have h := spectral_ineq_branchA hg s hA
  have htR : (s.t : ℝ) = 21 := by rw [ht]; norm_num
  rw [htR] at h
  have hL := cutoff_21_branchA h
  by_contra hcon
  push Not at hcon
  have hlog : Real.log 12800 ≤ Real.log s.y :=
    Real.log_le_log (by norm_num) (by exact_mod_cast hcon)
  have hfact : Real.log (12800 : ℝ)
      = 9 * Real.log 2 + 2 * Real.log 5 := by
    rw [show (12800 : ℝ) = 2 ^ 9 * 5 ^ 2 by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow]
    norm_num
  have h2 := Real.log_two_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith

#print axioms adapter_inputs_of_sol
#print axioms spectral_ineq
#print axioms t_le_22
#print axioms t_le_21
#print axioms spectral_ineq_branchA
#print axioms y_lt_1800000_of_t_eq_20_branchA
#print axioms y_lt_12800_of_t_eq_21_branchA

#print axioms spectral_ineq_of_global
#print axioms t_le_22_of_global
#print axioms t_le_21_of_global
#print axioms log_y_of_sol
#print axioms gain_finite_of_sol
#print axioms envelope_of_sol
#print axioms arch_of_sol
#print axioms jexact_sigma_delta
#print axioms active_y_of_sol
#print axioms jexact_sigma_a1_b1
#print axioms three_X_of_sol
#print axioms other_of_sol
#print axioms inactive_N_of_sol
#print axioms light_D_of_sol
#print axioms primeSum_lower_of_sol
#print axioms adapter_inputs_of_sol
#print axioms t_le_22
#print axioms t_le_21

end

end GoormaghtighH2Spectral
-- Bridge (second namespace): conditional on the labelled
-- `BridgeInputs` fields below — no `sorry` anywhere; every
-- unproved input is a field naming its discharge route, and
-- a discharged field is deleted with the theorem supplied
-- at the use site. Wiring landing 2026-12-19: t=20/21
-- Branch A discharged in dispatch (height modulo `hg` +
-- `h2_t20_t21_finite.lean` certificate), t=22 discharged
-- (finite y ≤ 4096 + log split modulo `hg`), small base
-- split into `closed_small_assembly` + `pronic_large_t`,
-- `curve_A` shrunk to t ≤ 19, `curve_B_small` to t ≤ 21.
-- Status of this text is whatever
-- `drafts/check_20261219_bridge_wiring.log` records — cite
-- that log, not this header, for checked/EXIT:0 claims.
--
-- Bridge: repunit equation x^2+x+1 = R_{2t}(y) (desk letters:
-- y small base, x large base) → adapter Sol slice or a closed
-- region → finite-curve dispatch.
--
-- Credit: Gemini (Google) Neon High — theorem guidance.
-- Spectral input: OpenAI openai/math d8a83e95f278;
-- oriented-bound pattern: Tariolle arXiv:2612.26449v1.
-- Leaf reduction: @rickmanelius (lab/tree/R1.H2.R1.lean).

-- Minimal imports: adapter brings Real.log, Global/Shape, tactics
-- Linarith/NormNum/LinearCombination transitively. This file adds
-- IntervalCases (dispatch lists) and the two finite-certificate
-- files `h2_t20_t21_finite` + `h2_t22_y4096_ext` (oleans prebuilt
-- per the wiring sheet §1) — omega/ring are core.

namespace GoormaghtighH2Spectral

open OAI.NumberTheory.Beal OAI.NumberTheory.Beal.Cyclic

/-! ## 0. Equation form

Primary form is the multiplied-out equation, matching `Sol.heq`:

  heq : (y - 1) * (x^2 + x + 1) = y^(2*t) - 1

Conversion from `Goormaghtigh.repunit x 3 = Goormaghtigh.repunit
y (2*t)` happens where the FormalConjectures import exists
(lab/tree files), via `repunit_three` (proved in
lab/tree/R1.H2.R1.lean) and the geometric-sum identity
`(y-1) * R_{2t}(y) = y^(2t) - 1`. That conversion is NOT reproved
here, to keep this file FormalConjectures-free; it is the one
glue lemma owed at the leaf interface (see notes). -/

/-- Putative solution data, before slicing. `hy_even` is proved in
the R1/R1.H2.R1 reduction (odd y: R_{2t}(y) is a sum of 2t odd
terms, hence even, but x^2+x+1 is odd); taken as a hypothesis
here because parity is invisible in the multiplied-out form. -/
structure RawSol where
  x : ℕ
  y : ℕ
  t : ℕ
  hx : 2 ≤ x
  hy : 2 ≤ y
  ht : 3 ≤ t
  hy_even : Even y
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

/-- The 19 pronic bases surviving the small-base assembly
(verbatim list, `h2_assembly_restatement.lean:33-35`). Canonical
copy lives here until `h2_closed_small_assembly.lean` checks and
is imported instead. -/
def pronic19 : List ℕ :=
  [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
   1056, 1260, 1332, 1560, 1640, 1892, 1980]

private lemma prime_dvd_x2x1 (x p : ℕ) (hp : p.Prime)
    (h : p ∣ x ^ 2 + x + 1) : p = 3 ∨ p % 3 = 1 := by
  have := Fact.mk hp
  by_contra hcon
  rw [not_or] at hcon
  obtain ⟨h3, h1⟩ := hcon
  have h2 : p % 3 = 2 := by
    have hlt := Nat.mod_lt p (show 3 > 0 by norm_num)
    interval_cases hr : p % 3
    · exfalso
      have h3p : 3 ∣ p := Nat.dvd_of_mod_eq_zero hr
      exact h3 ((Nat.prime_dvd_prime_iff_eq (by norm_num) hp).mp h3p).symm
    · exact absurd rfl h1
    · rfl
  have hx : (x : ZMod p) ^ 2 + x + 1 = 0 := by
    have := (ZMod.natCast_eq_zero_iff (x ^ 2 + x + 1) p).mpr h
    push_cast at this
    exact this
  have hx3 : (x : ZMod p) ^ 3 = 1 := by
    have e : (x : ZMod p) ^ 3 - 1 =
        ((x : ZMod p) - 1) * ((x : ZMod p) ^ 2 + x + 1) := by ring
    rw [hx, mul_zero] at e
    exact sub_eq_zero.mp e
  have hx0 : (x : ZMod p) ≠ 0 := by
    intro h0
    rw [h0] at hx
    simp at hx
  have hferm := ZMod.pow_card_sub_one_eq_one hx0
  obtain ⟨k, hk⟩ : ∃ k, p - 1 = 3 * k + 1 := ⟨p / 3, by omega⟩
  rw [hk, pow_succ, pow_mul, hx3, one_pow, one_mul] at hferm
  rw [hferm] at hx
  have h3z : ((3 : ℕ) : ZMod p) = 0 := by
    rw [← hx]
    norm_num
  rw [ZMod.natCast_eq_zero_iff] at h3z
  exact h3 ((Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp h3z)

theorem prime_factor_of_rawSol (s : RawSol) (p : ℕ) (hp : p.Prime)
    (h : p ∣ s.x ^ 2 + s.x + 1) : p = 3 ∨ p % 3 = 1 :=
  prime_dvd_x2x1 s.x p hp h

theorem exists_prime_two_mod_three (n : ℕ) (hn : 1 < n)
    (h3 : n % 3 = 2) :
    ∃ p : ℕ, p.Prime ∧ p ∣ n ∧ p % 3 = 2 := by
  induction n using Nat.recOnMul with
  | zero => omega
  | one => omega
  | prime p hp =>
    exact ⟨p, hp, dvd_refl p, h3⟩
  | mul a b iha ihb =>
    have hab : (a % 3) * (b % 3) % 3 = 2 := by
      rw [← Nat.mul_mod]
      exact h3
    have ha3 : a % 3 = 0 ∨ a % 3 = 1 ∨ a % 3 = 2 := by omega
    have hb3 : b % 3 = 0 ∨ b % 3 = 1 ∨ b % 3 = 2 := by omega
    rcases ha3 with ha | ha | ha <;> rcases hb3 with hb | hb | hb <;>
      simp [ha, hb] at hab
    · obtain ⟨p, hp, hpd, hp3⟩ := ihb (by omega) hb
      exact ⟨p, hp, Dvd.dvd.trans hpd (dvd_mul_left b a), hp3⟩
    · obtain ⟨p, hp, hpd, hp3⟩ := iha (by omega) ha
      exact ⟨p, hp, Dvd.dvd.trans hpd (dvd_mul_right a b), hp3⟩
/-! ## 1. Labelled inputs: exactly what is assumed

Each field names the repo result that should discharge it.
Status at writing (2026-12-18): hg build running (798-module
closure); closed regions LEAN-GREEN per repo README but their
theorem names/statements must be matched at integration;
finite curves open. -/

structure BridgeInputs where
  /-- Spectral inequality, discharged upstream by
  `global_of_spectral @Spectral.inequality localBridge`
  (openai/math d8a83e95f278) once the closure build lands. -/
  hg : Global Shape.Local
  /-- LABELLED: pronic base at `t ≥ 2521` impossible. Discharge
  route: m=1 pronic bridge (solution → `pronicSeq = ±1`, owed)
  + checked unconditional non-Wieferich sequence kill
  (`h2_pronic_universal.lean`). NOT BHV: `BHVOddLehmerHyp` is
  false as quantified (Q=0 counterexample); never wire it
  unrepaired, never write "closed modulo BHV". OBLIGATIONS row
  required; never absorb silently. -/
  pronic_large_t : ∀ s : RawSol, s.y ∈ pronic19 →
    2521 ≤ s.t → False
  /-- Zone 3: t ∈ {3,4,5} on the remaining slice. Repo status:
  conditional (Chabauty/Coleman gap); this field is where that
  conditionality enters — do not discharge it silently. -/
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  /-- Branch A finite curves: y ≡ 0 (mod 12), t ∈ {6,…,19}.
  OPEN — per-curve Selmer/cond2/Coleman assembly (composite t
  does NOT pull back to C_d). t=20/21 discharged in dispatch
  (height constA=202/100 + `h2_t20_t21_finite.lean`, both
  EXIT:0 2026-12-19); t=22 discharged in dispatch (finite
  y ≤ 4096 + log split). Never restate to ≤21: proved slices
  must not re-enter the hypothesis. -/
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  /-- Branch B finite curves, large y: y ≡ 8 (mod 12),
  log y ≥ 8.2, t ∈ {7,13,19}. OPEN — rank/Selmer recon first. -/
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-! ## 2. y % 12 = 4 exclusion (proved here, modulo inputs)

y ≡ 4 (mod 12) ⇒ y ≡ 1 (mod 3) ⇒ y + 1 ≡ 2 (mod 3).
y + 1 ∣ x^2+x+1: modulo y+1, heq gives (-2)(x^2+x+1) ≡ 0,
so y+1 ∣ 2(x^2+x+1); y even ⇒ y+1 odd ⇒ coprime to 2.
Then y+1 has a prime factor p ≡ 2 (mod 3), p ∣ N, p ≠ 3,
contradicting prime_factor. -/

theorem dvd_N_of_heq (s : RawSol) : s.y + 1 ∣ s.x ^ 2 + s.x + 1 := by
  -- Work in ℤ to avoid Nat subtraction: cast heq, use y ≥ 2.
  have hy1 : (1 : ℤ) ≤ s.y := by exact_mod_cast (by have := s.hy; omega : 1 ≤ s.y)
  have heqZ : ((s.y : ℤ) - 1) * (s.x ^ 2 + s.x + 1)
      = (s.y : ℤ) ^ (2 * s.t) - 1 := by
    have h := s.heq
    have h1 : (s.y - 1 : ℕ) = s.y - 1 := rfl
    -- Nat.cast_sub needs 1 ≤ y; pow cast is push_cast.
    have hcast : ((s.y - 1 : ℕ) : ℤ) = (s.y : ℤ) - 1 := by
      rw [Nat.cast_sub (by have := s.hy; omega : 1 ≤ s.y)]; norm_num
    have hcast2 : ((s.y ^ (2 * s.t) - 1 : ℕ) : ℤ)
        = (s.y : ℤ) ^ (2 * s.t) - 1 := by
      rw [Nat.cast_sub (Nat.one_le_pow (2*s.t) s.y (by have:=s.hy; omega))]
      push_cast; ring
    have := congrArg (fun n : ℕ => (n : ℤ)) h
    push_cast [hcast] at this
    rw [hcast2] at this
    convert this using 1 <;> ring
  -- (y+1) ∣ 2N: 2N = (y+1)N - (y-1)N = (y+1)N - (y^(2t) - 1),
  -- and y^(2t) - 1 = (y^2)^t - 1 is divisible by y^2 - 1, hence
  -- by y + 1.
  have hdvd : (s.y + 1 : ℤ) ∣ 2 * (s.x ^ 2 + s.x + 1) := by
    have hpow : (s.y + 1 : ℤ) ∣ (s.y : ℤ) ^ (2 * s.t) - 1 := by
      have h2 : (s.y : ℤ) ^ (2 * s.t) - 1
          = ((s.y : ℤ) ^ 2) ^ s.t - 1 := by ring
      rw [h2]
      exact dvd_trans (by use s.y - 1; ring)
        (sub_one_dvd_pow_sub_one ((s.y : ℤ) ^ 2) s.t)
    have : 2 * ((s.x : ℤ) ^ 2 + s.x + 1)
        = (s.y + 1) * ((s.x : ℤ) ^ 2 + s.x + 1)
          - ((s.y : ℤ) ^ (2 * s.t) - 1) := by
      rw [← heqZ]; ring
    rw [this]
    exact dvd_sub (dvd_mul_right _ _) hpow
  -- Descend to ℕ and remove the factor 2 (y + 1 odd).
  have hdvdN : s.y + 1 ∣ 2 * (s.x ^ 2 + s.x + 1) := by
    have h := Int.ofNat_dvd.mp (by exact_mod_cast hdvd)
    exact h
  obtain ⟨k, hk⟩ := s.hy_even
  have hcop : Nat.Coprime (s.y + 1) 2 := by
    rw [Nat.coprime_two_right]
    exact ⟨k, by omega⟩
  exact hcop.dvd_of_dvd_mul_left hdvdN

theorem not_mod12_four (s : RawSol) :
    s.y % 12 ≠ 4 := by
  intro h4
  obtain ⟨p, hp, hpdvd, hp3⟩ :=
    exists_prime_two_mod_three (s.y + 1) (by omega) (by omega)
  have hpN : p ∣ s.x ^ 2 + s.x + 1 :=
    dvd_trans hpdvd (dvd_N_of_heq s)
  rcases prime_factor_of_rawSol s p hp hpN with h | h <;> omega

/-! ## 3. Slice membership

On the open remainder (y > 2000, 4 ∣ y, t ≥ 6, y % 12 ≠ 4):
y % 12 ∈ {0, 8} by omega, and RawSol restricts to adapter Sol. -/

def solOfRaw (s : RawSol) (hy : 2000 < s.y) (h4 : 4 ∣ s.y)
    (hmod : s.y % 12 = 0 ∨ s.y % 12 = 8) (ht : 6 ≤ s.t) : Sol :=
  ⟨s.x, s.y, s.t, hy, h4, hmod, ht, s.heq⟩

/-! ## 3.5 Wiring glue: t = 20/21/22 Branch A slices, discharged

Height theorems consume adapter `Sol`; dispatch has `RawSol` +
`hsmall : 2000 < s.y` + `h4` + `h0`, i.e. exactly
`solOfRaw s hsmall h4 (Or.inl h0) (by omega)`, and
`(solOfRaw …).y` is definitionally `s.y`. Finite theorems consume
repunit form; `RawSol.heq` is multiplied form — converted once
below. `12 ≤ s.y` from `h0` + `s.hy` by omega. -/

/-- Multiplied form → sum (repunit) form at length `n = 2 * s.t`.
Geometric identity in ℤ via `geom_sum_mul`, cancel `y - 1 > 0`.
The conclusion is defeq to both
`GoormaghtighH2T20T21Finite.repunit s.y n` and
`GoormaghtighH2T22Ext.repunit s.y n` (identical sum bodies). -/
theorem repunit_sum_eq_of_rawSol (s : RawSol) (n : ℕ)
    (hn : n = 2 * s.t) :
    s.x ^ 2 + s.x + 1 = ∑ i ∈ Finset.range n, s.y ^ i := by
  have hy1 : (1 : ℤ) < s.y := by
    have := s.hy; exact_mod_cast (by omega : 1 < s.y)
  have hgeom : ((s.y : ℤ) - 1)
        * ((∑ i ∈ Finset.range n, s.y ^ i : ℕ) : ℤ)
      = (s.y : ℤ) ^ n - 1 := by
    rw [Nat.cast_sum]
    simp only [Nat.cast_pow]
    have h := geom_sum_mul (s.y : ℤ) n
    linear_combination h
  have heqZ : ((s.y : ℤ) - 1) * (s.x ^ 2 + s.x + 1)
      = (s.y : ℤ) ^ n - 1 := by
    rw [hn]
    have h := s.heq
    have hcast : ((s.y - 1 : ℕ) : ℤ) = (s.y : ℤ) - 1 := by
      rw [Nat.cast_sub (by have := s.hy; omega : 1 ≤ s.y)]; norm_num
    have hcast2 : ((s.y ^ (2 * s.t) - 1 : ℕ) : ℤ)
        = (s.y : ℤ) ^ (2 * s.t) - 1 := by
      rw [Nat.cast_sub
        (Nat.one_le_pow (2 * s.t) s.y (by have := s.hy; omega))]
      push_cast; ring
    have := congrArg (fun m : ℕ => (m : ℤ)) h
    push_cast [hcast] at this
    rw [hcast2] at this
    convert this using 1 <;> ring
  have hcancel : ((s.y : ℤ) - 1) * (s.x ^ 2 + s.x + 1)
      = ((s.y : ℤ) - 1)
        * ((∑ i ∈ Finset.range n, s.y ^ i : ℕ) : ℤ) := by
    rw [heqZ, hgeom]
  have hZ : (s.x : ℤ) ^ 2 + s.x + 1
      = ((∑ i ∈ Finset.range n, s.y ^ i : ℕ) : ℤ) :=
    mul_left_cancel₀ (ne_of_gt (by linarith [hy1] : (0 : ℤ) < (s.y : ℤ) - 1)) hcancel
  exact_mod_cast hZ

/-- closed_mod4 discharged: kill theorem (repunit form) +
`repunit_sum_eq_of_rawSol` conversion. Kill `repunit` unfolds to
the identical Finset sum, so the sum-form equation is defeq to
`hsol`'s type. hy_even unused (kill derives Even from hmod4). -/
theorem closed_mod4_of_rawSol (s : RawSol)
    (hmod4 : s.y % 4 = 2) : False :=
  GoormaghtighH2YMod4Eq2.h2_y_mod4_eq2_impossible
    s.hy hmod4 (by have := s.ht; omega : 2 ≤ s.t)
    (repunit_sum_eq_of_rawSol s (2 * s.t) rfl)

/-- Log split for the t=22 dispatch: `y > 4096 = 2^12` gives
`log y > 12 log 2 > 8.2`. Pattern: `log_y_of_sol`. -/
theorem log_ge_of_gt_4096 (s : RawSol) (hy : 4096 < s.y) :
    82 / 10 ≤ Real.log s.y := by
  have h1 : Real.log 4096 = 12 * Real.log 2 := by
    rw [show (4096 : ℝ) = 2 ^ 12 by norm_num, Real.log_pow]
    norm_num
  have h2 := Real.log_two_gt_d9
  have h3 : Real.log 4096 ≤ Real.log s.y :=
    Real.log_le_log (by norm_num) (by exact_mod_cast hy.le)
  linarith

/-- `geomMod y p n = (1 + y + … + y^(n-1)) % p`, computed by
append-recursion so the kernel `decide` below stays in `ℕ`. -/
def geomMod (y p : ℕ) : ℕ → ℕ
  | 0 => 0
  | n + 1 => (geomMod y p n + y ^ n) % p

theorem geomMod_modEq (y p n : ℕ) :
    geomMod y p n ≡ ∑ i ∈ Finset.range n, y ^ i [MOD p] := by
  induction n with
  | zero =>
    simp only [geomMod, Finset.range_zero, Finset.sum_empty]
    exact Nat.ModEq.refl 0
  | succ n ih =>
    have h : geomMod y p (n + 1) ≡ geomMod y p n + y ^ n [MOD p] :=
      Nat.mod_modEq _ _
    rw [Finset.sum_range_succ]
    exact h.trans (ih.add_right _)

set_option maxRecDepth 100000 in
/-- Finite kill: every `y = 12k + 8 ≤ 4088`, `t ∈ {7, 13, 19}` is
killed modulo some prime `p ∈ {5, 7, 11, 13, 17, 19, 23, 29, 31,
37, 43}`: `4 * R_{2t}(y)` is never `r^2 + 3` mod `p`. -/
theorem finite_kill_curve_B_small :
    ∀ k < 341, ∀ t ∈ [7, 13, 19],
      ∃ p ∈ [5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 43],
        ∀ r < p,
          (r * r + 3) % p ≠ (4 * geomMod (12 * k + 8) p (2 * t)) % p := by
  decide +kernel

/-- `curve_B_small` discharged unconditionally (lane122-9):
`log_ge_of_gt_4096` bounds `y ≤ 4096`, `t ∈ {7, 13, 19}`, and
`finite_kill_curve_B_small` kills every case modulo a prime
`p ≤ 43`, since the equation forces `4 * R_{2t}(y) = (2x+1)^2 + 3`.
Formerly a `BridgeInputs` field; no field remains for this slice. -/
theorem curve_B_small_of_rawSol (s : RawSol) (h8 : s.y % 12 = 8)
    (hlog : Real.log s.y < 82 / 10) (ht7 : 7 ≤ s.t)
    (ht21 : s.t ≤ 21) (ht6 : s.t % 6 = 1) : False := by
  have hy4096 : s.y ≤ 4096 := by
    by_contra h
    push Not at h
    have hlog' := log_ge_of_gt_4096 s h
    linarith
  have htmem : s.t ∈ [7, 13, 19] := by
    simp only [List.mem_cons, List.not_mem_nil, or_false]
    omega
  have hy_eq : s.y = 12 * (s.y / 12) + 8 := by omega
  obtain ⟨p, hp, hkill⟩ :=
    finite_kill_curve_B_small (s.y / 12) (by omega) s.t htmem
  rw [← hy_eq] at hkill
  have hp5 : 5 ≤ p := by
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hp
    omega
  have hsum := repunit_sum_eq_of_rawSol s (2 * s.t) rfl
  have hmod : 4 * geomMod s.y p (2 * s.t)
      ≡ (2 * s.x + 1) ^ 2 + 3 [MOD p] := by
    have h1 := (geomMod_modEq s.y p (2 * s.t)).mul_left 4
    rw [← hsum] at h1
    have heq4 : 4 * (s.x ^ 2 + s.x + 1) = (2 * s.x + 1) ^ 2 + 3 := by
      ring
    rw [heq4] at h1
    exact h1
  refine hkill ((2 * s.x + 1) % p)
    (Nat.mod_lt _ (by omega)) ?_
  have h2 : ((2 * s.x + 1) % p) * ((2 * s.x + 1) % p) + 3
      ≡ (2 * s.x + 1) ^ 2 + 3 [MOD p] := by
    have hpow := (Nat.mod_modEq (2 * s.x + 1) p).pow 2
    rw [pow_two] at hpow
    exact hpow.add_right 3
  exact h2.trans hmod.symm

/-- t=20 Branch A, discharged in dispatch: height (`hg`,
constA=202/100, `y < 1800000`) + finite certificate. No field. -/
theorem no_t20_of_rawSol (H : BridgeInputs) (s : RawSol)
    (hsmall : 2000 < s.y) (h4 : 4 ∣ s.y)
    (h0 : s.y % 12 = 0) (ht : s.t = 20) : False := by
  have hbound : s.y < 1800000 :=
    y_lt_1800000_of_t_eq_20_branchA H.hg
      (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) h0 ht
  exact GoormaghtighH2T20T21Finite.no_t20_branchA
    (by have := s.hy; omega) hbound h0
    (repunit_sum_eq_of_rawSol s 40 (by omega))

/-- t=21 Branch A, discharged in dispatch: height (`y < 12800`)
+ finite certificate. No field. -/
theorem no_t21_of_rawSol (H : BridgeInputs) (s : RawSol)
    (hsmall : 2000 < s.y) (h4 : 4 ∣ s.y)
    (h0 : s.y % 12 = 0) (ht : s.t = 21) : False := by
  have hbound : s.y < 12800 :=
    y_lt_12800_of_t_eq_21_branchA H.hg
      (solOfRaw s hsmall h4 (Or.inl h0) (by omega)) h0 ht
  exact GoormaghtighH2T20T21Finite.no_t21_branchA
    (by have := s.hy; omega) hbound h0
    (repunit_sum_eq_of_rawSol s 42 (by omega))

/-- t=22 Branch A, bounded range `2000 < y ≤ 4096`: finite
certificate. The `y > 4096` half is the log split in dispatch
(`log_ge_of_gt_4096` + `t_le_21`), not a field. -/
theorem no_t22_of_rawSol (s : RawSol) (hy1 : 2000 < s.y)
    (hy2 : s.y ≤ 4096) (h0 : s.y % 12 = 0) (ht : s.t = 22) :
    False :=
  GoormaghtighH2T22Ext.no_t22_branchA_y4096 hy1 hy2 h0
    (repunit_sum_eq_of_rawSol s 44 (by omega))

/-! ## 4. Leaf-facing corollaries

Leaf H1 (y % 6 = 0) ∩ slice: y % 12 = 0, t ≤ 22 (branch A).
Leaf H2 (y % 18 = 2, t % 6 = 1) ∩ slice: y % 12 = 8;
log y ≥ 8.2 ⇒ t ≤ 21 ⇒ t ∈ {7,13,19} (branch B).
Leaf Jacobi/cube/divisor hypotheses are not needed here. -/

theorem branchA_t_le (H : BridgeInputs) (s : RawSol)
    (hy : 2000 < s.y) (h4 : 4 ∣ s.y) (h6 : s.y % 6 = 0)
    (ht : 6 ≤ s.t) : s.y % 12 = 0 ∧ s.t ≤ 22 := by
  have h4' := h4
  obtain ⟨k, hk⟩ := h4
  have hmod : s.y % 12 = 0 ∨ s.y % 12 = 8 := by omega
  exact ⟨by omega, t_le_22 H.hg (solOfRaw s hy h4' hmod ht)⟩

theorem branchB_t_mem (H : BridgeInputs) (s : RawSol)
    (hy : 2000 < s.y) (h4 : 4 ∣ s.y) (h18 : s.y % 18 = 2)
    (ht : 7 ≤ s.t) (ht6 : s.t % 6 = 1)
    (hlog : 82 / 10 ≤ Real.log s.y) :
    s.y % 12 = 8 ∧ (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) := by
  have h4' := h4
  obtain ⟨k, hk⟩ := h4
  have hmod : s.y % 12 = 0 ∨ s.y % 12 = 8 := by omega
  have h21 : s.t ≤ 21 :=
    t_le_21 H.hg (solOfRaw s hy h4' hmod (by omega)) hlog
  exact ⟨by omega, by omega⟩

/-! ## 4b. closed_small_assembly discharged (lane123_7,
inlined verbatim; formerly a BridgeInputs field). -/

/-- The 323 even bases in [62, 2000] not killed by the mod-4 /
mod-12 filters: 269 frontier + 52 closed52 + {128, 512}. -/
def smallBases : List ℕ :=
  [
    68, 72, 80, 84, 92, 96, 104, 108, 116, 120, 128, 132,
    140, 144, 152, 156, 164, 168, 176, 180, 188, 192, 200, 204,
    212, 216, 224, 228, 236, 240, 248, 252, 260, 264, 272, 276,
    284, 288, 296, 300, 308, 312, 320, 324, 332, 336, 344, 348,
    356, 360, 368, 372, 380, 384, 392, 396, 404, 408, 416, 420,
    428, 432, 440, 444, 452, 456, 464, 468, 476, 480, 488, 492,
    500, 504, 512, 516, 524, 528, 536, 540, 548, 552, 560, 564,
    572, 576, 584, 588, 596, 600, 608, 612, 620, 624, 632, 636,
    644, 648, 656, 660, 668, 672, 680, 684, 692, 696, 704, 708,
    716, 720, 728, 732, 740, 744, 752, 756, 764, 768, 776, 780,
    788, 792, 800, 804, 812, 816, 824, 828, 836, 840, 848, 852,
    860, 864, 872, 876, 884, 888, 896, 900, 908, 912, 920, 924,
    932, 936, 944, 948, 956, 960, 968, 972, 980, 984, 992, 996,
    1004, 1008, 1016, 1020, 1028, 1032, 1040, 1044, 1052, 1056, 1064, 1068,
    1076, 1080, 1088, 1092, 1100, 1104, 1112, 1116, 1124, 1128, 1136, 1140,
    1148, 1152, 1160, 1164, 1172, 1176, 1184, 1188, 1196, 1200, 1208, 1212,
    1220, 1224, 1232, 1236, 1244, 1248, 1256, 1260, 1268, 1272, 1280, 1284,
    1292, 1296, 1304, 1308, 1316, 1320, 1328, 1332, 1340, 1344, 1352, 1356,
    1364, 1368, 1376, 1380, 1388, 1392, 1400, 1404, 1412, 1416, 1424, 1428,
    1436, 1440, 1448, 1452, 1460, 1464, 1472, 1476, 1484, 1488, 1496, 1500,
    1508, 1512, 1520, 1524, 1532, 1536, 1544, 1548, 1556, 1560, 1568, 1572,
    1580, 1584, 1592, 1596, 1604, 1608, 1616, 1620, 1628, 1632, 1640, 1644,
    1652, 1656, 1664, 1668, 1676, 1680, 1688, 1692, 1700, 1704, 1712, 1716,
    1724, 1728, 1736, 1740, 1748, 1752, 1760, 1764, 1772, 1776, 1784, 1788,
    1796, 1800, 1808, 1812, 1820, 1824, 1832, 1836, 1844, 1848, 1856, 1860,
    1868, 1872, 1880, 1884, 1892, 1896, 1904, 1908, 1916, 1920, 1928, 1932,
    1940, 1944, 1952, 1956, 1964, 1968, 1976, 1980, 1988, 1992, 2000
  ]

/-- Coverage: every even y in (60, 2000] with y % 4 ≠ 2 and
y % 12 ≠ 4 is in `smallBases`. -/
theorem smallBases_cover :
    (List.range 2001).all (fun y =>
      decide (¬ (Even y ∧ 60 < y ∧ y % 4 ≠ 2 ∧ y % 12 ≠ 4)
        ∨ y ∈ smallBases)) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
/-- `BridgeInputs.closed_small_assembly`, discharged
unconditionally modulo the imported pieces checking. -/
theorem closed_small_assembly_of_rawSol (s : RawSol)
    (hy : s.y ≤ 2000) :
    s.t % 2520 = 1 ∧ s.y ∈ pronic19 := by
  have hsum := repunit_sum_eq_of_rawSol s (2 * s.t) rfl
  by_cases h60 : s.y ≤ 60
  · exact (GoormaghtighH2TrackBClosed.h2_trackB_closed s.hy h60
      (by have := s.ht; omega) hsum).elim
  by_cases hmod4 : s.y % 4 = 2
  · exact (closed_mod4_of_rawSol s hmod4).elim
  by_cases hmod12 : s.y % 12 = 4
  · exact (not_mod12_four s hmod12).elim
  have hmem : s.y ∈ smallBases := by
    have h := List.all_eq_true.mp smallBases_cover s.y
      (List.mem_range.mpr (by omega))
    simp only [decide_eq_true_eq] at h
    rcases h with h | h
    · exact absurd ⟨s.hy_even, by omega, hmod4, hmod12⟩ h
    · exact h
  simp only [smallBases, List.mem_cons, List.not_mem_nil,
    or_false] at hmem
  rcases hmem with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y68 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y80 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y84 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y92 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y96 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y104 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y108 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y116 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y120 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2TrackB.h2_prime_power_impossible (p := 2) (e := 7) (by norm_num) (by have := s.ht; omega) (by norm_num) (by norm_num) (by norm_num) (GoormaghtighH2Free.h2_quad_eq (by norm_num) hsum)).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y140 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y144 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y152 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y164 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y168 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y176 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y188 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y204 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y212 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y216 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y224 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y228 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y236 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y248 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y252 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y260 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y264 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y276 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y284 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y288 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y296 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y300 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y308 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y320 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y324 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y332 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y336 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y344 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y348 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y356 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y360 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y368 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y372 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y384 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y392 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y396 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y404 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y408 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y428 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y440 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y444 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y452 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y456 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y464 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y468 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y476 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y480 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y488 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y492 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y500 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y504 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2TrackB.h2_prime_power_impossible (p := 2) (e := 9) (by norm_num) (by have := s.ht; omega) (by norm_num) (by norm_num) (by norm_num) (GoormaghtighH2Free.h2_quad_eq (by norm_num) hsum)).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y516 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y524 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y528 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y536 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y540 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y548 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y560 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y564 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y572 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y584 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y588 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y608 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y612 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y620 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y624 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y636 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y644 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y648 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y656 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y660 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y668 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y672 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y680 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y684 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y692 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y696 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y704 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y708 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y716 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y728 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y732 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y744 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y752 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y764 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y768 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y776 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y780 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y788 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y792 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y800 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y804 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y824 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y828 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y836 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y840 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y848 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y860 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y864 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y872 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y876 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y884 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y888 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y896 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y900 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y908 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y912 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y920 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y924 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y932 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y936 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y944 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y948 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y956 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y960 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y968 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y980 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y984 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y996 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1004 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1008 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1016 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1028 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1040 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1044 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1052 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1064 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1068 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1076 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1080 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1088 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1092 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1104 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1112 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1116 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1124 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1128 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1140 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1148 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1160 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1164 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1172 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1176 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1184 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1188 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1196 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1208 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1212 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1220 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1224 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1232 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1236 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1244 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1248 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1256 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1268 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1272 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1280 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1284 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1292 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1304 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1308 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1316 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1320 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1328 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1340 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1344 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1352 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1356 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1364 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1368 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1376 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1380 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1388 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1392 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1400 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1404 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1412 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1424 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1428 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1436 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1440 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1448 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1464 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1472 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1476 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1484 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1488 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1496 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1508 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1512 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1520 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1524 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1536 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1544 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1548 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1556 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1568 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1572 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1580 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1584 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1592 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1596 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1604 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1608 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1616 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1628 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1632 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1644 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1652 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1656 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1664 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1668 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1676 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1680 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1688 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1700 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1704 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1712 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1716 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1724 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1728 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1736 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1740 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1748 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1752 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1760 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1764 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1772 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1784 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1788 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1796 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1800 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1808 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1812 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1824 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1832 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1836 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1844 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1848 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1856 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1868 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1872 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1880 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1884 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1904 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1908 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1916 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1920 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1928 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1932 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1940 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1944 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1952 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1956 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1964 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1968 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1976 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y1988 (by have := s.ht; omega) hsum).elim
  · rw [h] at hsum ⊢
    exact GoormaghtighH2ClosedSmall52.closed_small_52 s.ht (by decide) hsum
  · rw [h] at hsum ⊢
    exact (GoormaghtighH2Frontier2000.h2_y2000 (by have := s.ht; omega) hsum).elim

/-! ## 5. Full dispatch

Every RawSol is impossible, given BridgeInputs. Case tree:
y ≤ 2000 → closed_small_assembly + pronic_large_t
(t % 2520 = 1 ∧ t ≥ 3 ⇒ t ≥ 2521). y > 2000: y even ⇒
y % 4 ∈ {0,2}; = 2 → closed_mod4; = 0 ⇒ 4 ∣ y. t ≤ 5 →
closed_small_t; t ≥ 6: y % 12 ∈ {0,4,8}; 4 excluded (§2);
0 → tail t ≤ 22, then t ≤ 19 → curve_A; 20/21 →
height+finite glue; 22 → finite y ≤ 4096 + log split;
8 → tail t ≤ 22, then log split: ≥ 8.2 needs t % 6 = 1 to
list {7,13,19} — that congruence comes from leaf H2, NOT
from RawSol alone, so dispatch takes ht6 as an extra
hypothesis on the y % 12 = 8 side (equivalently: run
dispatch inside leaf H2, where ht6 is preloaded); log < 8.2
→ curve_B_small (t ≤ 21). Without ht6, branch B large-y
list is t ∈ {6,…,21} — curve_B would need strengthening;
flagged in notes. -/

theorem no_rawSol (H : BridgeInputs) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False := by
  by_cases hsmall : s.y ≤ 2000
  · obtain ⟨hmod, hpronic⟩ := closed_small_assembly_of_rawSol s hsmall
    have ht3 := s.ht
    exact H.pronic_large_t s hpronic (by omega)
    -- t % 2520 = 1 ∧ t ≥ 3 ⇒ t ≥ 2521
  push Not at hsmall
  obtain ⟨k, hk⟩ := s.hy_even
  by_cases hmod4 : s.y % 4 = 2
  · exact closed_mod4_of_rawSol s hmod4
  have h4 : 4 ∣ s.y := by
    have : s.y % 4 = 0 := by omega
    exact Nat.dvd_of_mod_eq_zero this
  by_cases ht5 : s.t ≤ 5
  · exact H.closed_small_t s hsmall h4 ht5
  push Not at ht5
  have hne4 : s.y % 12 ≠ 4 := not_mod12_four s
  have hmod : s.y % 12 = 0 ∨ s.y % 12 = 8 := by
    obtain ⟨m, hm⟩ := h4; omega
  have ht22 : s.t ≤ 22 :=
    t_le_22 H.hg (solOfRaw s hsmall h4 hmod (by omega))
  rcases hmod with h0 | h8
  · by_cases ht19 : s.t ≤ 19
    · exact H.curve_A s h0 (by omega) ht19
    by_cases ht20 : s.t = 20
    · exact no_t20_of_rawSol H s hsmall h4 h0 ht20
    by_cases ht21 : s.t = 21
    · exact no_t21_of_rawSol H s hsmall h4 h0 ht21
    have ht_eq : s.t = 22 := by omega
    by_cases hy4096 : s.y ≤ 4096
    · exact no_t22_of_rawSol s hsmall hy4096 h0 ht_eq
    · have hlog : 82 / 10 ≤ Real.log s.y :=
        log_ge_of_gt_4096 s (Nat.lt_of_not_ge hy4096)
      have h21 : s.t ≤ 21 :=
        t_le_21 H.hg (solOfRaw s hsmall h4 (Or.inl h0)
          (by omega)) hlog
      omega
  · by_cases hlog : 82 / 10 ≤ Real.log s.y
    · have h21 : s.t ≤ 21 :=
        t_le_21 H.hg (solOfRaw s hsmall h4 (Or.inr h8)
          (by omega)) hlog
      have ht6' := ht6 h8
      -- t ≥ 6, t ≤ 21, t % 6 = 1 ⇒ t ∈ {7,13,19} (t=1 excluded)
      exact H.curve_B s h8 hlog (by omega)
    · push Not at hlog
      exact curve_B_small_of_rawSol s h8 hlog (by omega)
        (by omega) (ht6 h8)

/-! ## 6. 31 / 8191 identification

H2 conclusion shape (lab/tree/R1.lean): repunit x 3 = 31 ∨
= 8191. Both known solutions have odd length (31 = R_5(2),
8191 = R_13(2)); on the even-length side there are no
solutions at all, so the conclusion follows from False.
The identification lemma below is pure arithmetic; the
repunit rewriting (repunit x 3 = x^2+x+1) lives at the leaf
interface. -/

theorem conclusion_of_no_rawSol (H : BridgeInputs) (s : RawSol)
    (ht6 : s.y % 12 = 8 → s.t % 6 = 1) :
    s.x ^ 2 + s.x + 1 = 31 ∨ s.x ^ 2 + s.x + 1 = 8191 :=
  (no_rawSol H s ht6).elim

/-- Sanity: the known solutions are not RawSol-shaped
(even length): 31 = x^2+x+1 ⇒ x = 5, and R_{2t}(2) = 31
would need 2t = 5. Recorded as arithmetic checks only. -/
example : 5 ^ 2 + 5 + 1 = 31 ∧ 90 ^ 2 + 90 + 1 = 8191 := by
  norm_num

end GoormaghtighH2Spectral
