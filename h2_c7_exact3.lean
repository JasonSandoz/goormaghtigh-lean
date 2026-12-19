import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FinCases
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.NumberTheory.Padics.PadicNumbers
import Mathlib.Data.Fin.VecNotation

/-!
# Goormaghtigh H2, `t = 7`: exact-3 `p = 2` Chabauty formalization design

Curve `C₇ : x² + x = S(y)`, `S(y) = y + … + y¹³`, equivalently
`X² = f(y) = 1 + 4S(y)`, `X = 2x + 1`, genus `g = 6`, known affine
rational points `(x, y) = (0, 0), (-1, 0)` plus `∞`.

Status (2026-12-19, UNCHECKED draft — hg closure build running,
serialized check owed): conditional closure design.  Inputs already
discharged computationally, unconditional (no GRH):

* `dim Sel⁽²⁾(J/ℚ) = 1`, hence `rank J(ℚ) = 1`
  (`drafts/h2_c7_selmer.md`; `bnfcertify = 1`, class number 1).
* Coleman log `L_j = ∫_∞^{(0,0)} ω_j`, `ω_j = y^j dy / X`, `j = 0..5`,
  has 2-adic valuations `v₂(L) = (1, 1, 5, 2, 1, 3)` (corrected)
  (`drafts/h2_c7_coleman.py`, PARI padic, precision `O(2³⁶)`;
  method: `#J(𝔽₂) = 63`, `63·D₀` in the formal group, Mumford roots
  split `v₂(y) = 2, 1` affine / `-2, -2/3, -2/3, -2/3` at `∞`,
  tiny-integral sum `= 63L`, Coleman constants `±L` cancel).

Consequence: the single differential
`ω = ω₀ + a₄ ω₄ + ω₅`, `a₄ = -(L₀ + L₅)/L₄`, annihilates `J(ℚ)`
(rank 1, generator class `D₀ = [(0,0) - ∞]` up to the saturation
obligation below), with coefficients `c₀ = 1` (odd), `c₁ = 0`
(even), `c₄ = a₄` a 2-adic unit (`v₂(L₀ + L₅) = 1 = v₂(L₄)` since
`v₂(L₅) = 3`), `c₅ = 1` (odd).  By the exact-3 template
(`ct_padic2_chabauty_exact3.lean`: `ct_mod2_exact_three`,
`central_binom_even`, `padic2_tail_strict_deg1`), this one
differential kills all three `𝔽₂`-disks `{∞, (0,0), (0,-1)}`:
affine disks by `c₀` odd / `c₁` even, disk `∞` by `c₅ = 1` odd.
No two/three-differential resonance
analysis is needed at `t = 7` — `dim V_ann = 5`, not `2`.

Layers, cloning `h2_n6_chabauty.lean`:
1. Finite certificates proved here (intended; check owed).
2. Labelled hypotheses (`C7Exact3Hypotheses`) — NOT proved, NOT
   axioms.  Mathlib lacks Jacobians, 2-descent/Selmer, Coleman
   integration, and formal-group logarithm of `J`.
3. Elementary consequences: `rank = 1`, rational points contained
   in the known set, no `repunit y 14` solution with `y ≥ 2`
   (both branch A `y ≡ 0 (12)` and branch B `y ≡ 20 (36)`).
-/

namespace GoormaghtighH2C7Exact3

/-- Local repunit, matching `Goormaghtigh.repunit`. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- `S(y) = y + … + y¹³`, right side of `C₇ : x² + x = S(y)`.
Only a semiring is needed, so that `S y` also elaborates at `y : ℕ`
(`ℕ` is not a `CommRing`); used at `ℤ` and `ZMod 2` below. -/
def S {R : Type*} [CommSemiring R] (y : R) : R :=
  ∑ j ∈ Finset.range 13, y ^ (j + 1)

theorem repunit_fourteen (y : ℕ) :
    repunit y 14 = S y + 1 := by
  simp [repunit, S, Finset.sum_range_succ]
  ring

/-- A putative `t = 7` solution lies on `C₇`. -/
theorem curve_of_repunit_fourteen {x y : ℕ}
    (hsol : x ^ 2 + x + 1 = repunit y 14) :
    (x : ℤ) ^ 2 + x = S (y : ℤ) := by
  rw [repunit_fourteen] at hsol
  have hsolZ : (x : ℤ) ^ 2 + x + 1 = S (y : ℤ) + 1 := by
    -- `exact_mod_cast` alone cannot see through `S`; unfold it so the
    -- cast of the sum/powers pushes through.
    have h := congrArg (fun n : ℕ => (n : ℤ)) hsol
    simpa [S] using h
  linarith

theorem known_points_on_curve :
    (0 : ℤ) ^ 2 + 0 = S 0 ∧ (-1 : ℤ) ^ 2 + (-1) = S 0 := by
  norm_num [S]

/-! ## Layer 1a: exactly three `𝔽₂`-disks (specialised exact-3 core) -/

/-- Over `𝔽₂`, `C₇` has only the affine points `(y, x) = (0, 0), (0, 1)`;
with `∞`, `#C₇(𝔽₂) = 3`.  Specialisation of `ct_mod2_exact_three`. -/
theorem c7_mod2_exact_three (y x : ZMod 2)
    (hpt : x ^ 2 + x = S y) :
    (y = 0 ∧ x = 0) ∨ (y = 0 ∧ x = 1) := by
  have hlhs : x ^ 2 + x = 0 := by fin_cases x <;> decide
  rw [hlhs] at hpt
  have hy : y = 0 ∨ y = 1 := (by decide : ∀ z : ZMod 2, z = 0 ∨ z = 1) y
  have hx : x = 0 ∨ x = 1 := (by decide : ∀ z : ZMod 2, z = 0 ∨ z = 1) x
  rcases hy with rfl | rfl
  · rcases hx with rfl | rfl
    · exact Or.inl ⟨rfl, rfl⟩
    · exact Or.inr ⟨rfl, rfl⟩
  · exfalso
    have hrhs : S (1 : ZMod 2) = 1 := by decide
    rw [hrhs] at hpt
    exact zero_ne_one hpt

/-- `C₇` is smooth at `p = 2` in the `x`-model: `2x + 1 = 1` mod `2`.
(The `X² = f(y)` model is singular at `2`; PARI
`hyperellpadicfrobenius` refuses it — dead end, see companion note.) -/
theorem smooth_at_two : ∀ x : ZMod 2, 2 * x + 1 = 1 := by decide

/-! ## Layer 1b: discriminant factorisation arithmetic -/

/-- `disc f = 2²⁴ · 17 · 30337082355658157` (value itself is layer 2;
factorisation arithmetic is finite). -/
theorem disc_value_factorisation :
    2 ^ 24 * 17 * 30337082355658157 = 8652520319341317276565504 := by
  norm_num

/-! ## Layer 1c: tail bound for the single-differential kill

Copied shape from `ct_padic2_chabauty_exact3.padic2_tail_strict_deg1`:
for a disk parameter of valuation `k ≥ 1`, every tail term
`bₙ tⁿ / n` (`n ≥ 3` at `∞`; `n ≥ 2` affine with `c₁` even) has
valuation `> k`, so the integral has a unique zero in the disk. -/

private theorem two_pow_ge_add_two : ∀ e : ℕ, 3 ≤ e → e + 2 ≤ 2 ^ e
  | 0, h => by omega
  | 1, h => by omega
  | 2, h => by omega
  | 3, _ => by norm_num
  | e + 4, _ => by
    have ih := two_pow_ge_add_two (e + 3) (by omega)
    rw [pow_succ]; omega

theorem padic2_tail_strict_deg1 {n k e : ℕ} (hn : 3 ≤ n) (hk : 1 ≤ k)
    (hdvd : 2 ^ e ∣ n) : k + e + 1 ≤ n * k := by
  have hmul : (n - 1) ≤ (n - 1) * k := Nat.le_mul_of_pos_right (n - 1) (by omega)
  have hsplit : n * k = (n - 1) * k + k := by
    calc n * k = ((n - 1) + 1) * k := by congr 1; omega
      _ = (n - 1) * k + k := by ring
  match e with
  | 0 => omega
  | 1 =>
    have h4 : 4 ≤ n := by obtain ⟨q, rfl⟩ := hdvd; omega
    omega
  | 2 =>
    have h4 : 4 ≤ n := Nat.le_of_dvd (by omega) hdvd
    omega
  | e + 3 =>
    have hle : 2 ^ (e + 3) ≤ n := Nat.le_of_dvd (by omega) hdvd
    have h2 := two_pow_ge_add_two (e + 3) (by omega)
    omega

/-! ## Layer 2: labelled hypotheses (NOT proved, NOT axioms)

Obligations, each with discharge route in `drafts/h2_c7_exact3.md`:
(O1) Selmer/rank, (O2) Coleman log valuations, (O3) annihilator
identification (saturation of `D₀`), (O4) exact-3 disk integral
expansions, (O5) rational-point set supplied by Coleman theory. -/

structure C7Exact3Hypotheses where
  /-- (O1) `rank J(C₇)(ℚ)`, supplied by the 2-descent. -/
  rank : ℕ
  rank_ge_one : 1 ≤ rank
  /-- (O1) `dim_{𝔽₂} Sel⁽²⁾(J/ℚ) = 1`, unconditional computation:
  `h_K = 1` certified, fake-Selmer dim 11, local conditions at
  `17, P = 30337082355658157, 2` cut to 1 (`h2_c7_selmer.md`). -/
  selmer_dim : ℕ
  selmer_dim_eq_one : selmer_dim = 1
  rank_le_selmer : rank ≤ selmer_dim
  /-- (O2) Coleman log `L_j = ∫_∞^{(0,0)} y^j dy / X ∈ ℚ₂`. -/
  coleman_log : Fin 6 → ℚ_[2]
  coleman_log_val : ∀ j : Fin 6,
    (coleman_log j).valuation = ![1, 1, 5, 2, 1, 3] j
  /-- (O3) Annihilating differential `ω = ω₀ + a₄ ω₄ + ω₅`: `a₄` a
  2-adic unit annihilating the Coleman log.  Existence from
  `rank = 1` with `D₀` generating `J(ℚ)` modulo torsion/saturation,
  plus `a₄ = -(L₀ + L₅)/L₄` from (O2) valuations
  `v₂(L₀) = v₂(L₄) = 1`, `v₂(L₅) = 3`. -/
  ann_a4 : ℚ_[2]
  ann_a4_val : ann_a4.valuation = 0
  ann_vanishes :
    coleman_log 0 + ann_a4 * coleman_log 4 + coleman_log 5 = 0
  /-- (O5) Affine rational points supplied externally. -/
  rational_points : Set (ℤ × ℤ)
  rational_points_on_curve :
    ∀ q ∈ rational_points, q.1 ^ 2 + q.1 = S q.2
  /-- (O4) Exact-3 conclusion: a rank-`≤ 1` annihilating differential
  `ω = ω₀ + a₄ ω₄ + ω₅` with `c₀ = 1`, `c₁ = 0`, `a₄` a unit,
  `c₅ = 1` kills all three `𝔽₂`-disks (layer 1a/1c algebra;
  Coleman integral expansions on each disk are the labelled
  content). -/
  exact3 : rank ≤ 1 → ann_a4.valuation = 0 →
    rational_points ⊆ {(0, 0), (-1, 0)}

/-! ## Layer 3: elementary consequences -/

theorem rank_eq_one (H : C7Exact3Hypotheses) : H.rank = 1 := by
  have hlo := H.rank_ge_one
  have h := H.rank_le_selmer
  rw [H.selmer_dim_eq_one] at h
  omega

theorem rational_points_subset (H : C7Exact3Hypotheses) :
    H.rational_points ⊆ {(0, 0), (-1, 0)} :=
  H.exact3 (by rw [rank_eq_one H]) H.ann_a4_val

/-- Conditional `t = 7` closure, both branches: no solution with
`y ≥ 2` among the supplied rational points.  Unconditional closure
awaits layer 2 formalisation; computational inputs (O1), (O2) are
already unconditional. -/
theorem no_repunit_fourteen_solution (H : C7Exact3Hypotheses)
    {x y : ℕ} (hy : 2 ≤ y)
    (hmem : ((x : ℤ), (y : ℤ)) ∈ H.rational_points) :
    x ^ 2 + x + 1 ≠ repunit y 14 := by
  intro _
  have hsub := rational_points_subset H hmem
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq] at hsub
  rcases hsub with ⟨-, hy0⟩ | ⟨-, hy0⟩ <;> omega

#print axioms c7_mod2_exact_three
#print axioms padic2_tail_strict_deg1
#print axioms no_repunit_fourteen_solution

end GoormaghtighH2C7Exact3
