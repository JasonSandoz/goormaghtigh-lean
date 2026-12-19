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
# Goormaghtigh H2, `t = 19`: exact-3 `p = 2` Chabauty formalization design

Curve `C₁₉ : x² + x = S(y)`, `S(y) = y + … + y³⁷`, equivalently
`X² = f(y) = 1 + 4S(y)`, `X = 2x + 1`, genus `g = 18`, known affine
rational points `(x, y) = (0, 0), (-1, 0)` plus `∞`.
Branch B (`y ≡ 20 (36)`, `t ∈ {7, 13, 19}` after spectral tail).

Status (2026-12-19, UNCHECKED draft — no Lean run; serialized check
owed). Conditional closure design, analogous to
`drafts/h2_c7_exact3.lean.txt` but with two extra labels C₇ did not
need: GRH (Selmer input) and full-annihilator existence.

Inputs discharged computationally:

* `dim Sel⁽²⁾(J/ℚ) = 6`, **GRH-conditional**
  (`drafts/h2_c19_selmer.md`: deg-37 field, `h_K = 1` from `bnfinit`,
  `bnfcertify` not attempted, `log|disc_K| ≈ 190`). Hence
  `1 ≤ rank J(ℚ) ≤ 6` (GRH label inherited), far below exact-3
  threshold `rank ≤ g - 2 = 16`; `dim V_ann ≥ 12`.
* Coleman log `L_j = ∫_∞^{(0,0)} ω_j`, `ω_j = y^j dy / X`,
  `j = 0..17`, valuations
  `v₂(L) = (1,1,2,2,3,3,2,2,2,3,3,≥3,2,1,1,2,2,1)`
  (`drafts/h2_c19_coleman.md`; Frobenius/Kedlaya, stability across
  precision/cap; `L₁₁` cap-dependent, only `v₂(L₁₁) ≥ 3` used —
  possible exact vanishing unproved). `L/2 mod 2` has support
  `{0, 1, 13, 14, 17}`.

Consequence for `D₀ = [(0,0) - ∞]` alone: the explicit differential
`ω = ω₀ + c₂ω₂ + ω₁₇`, `c₂ = -(L₀ + L₁₇)/L₂` a 2-adic unit
(`v₂(L₀+L₁₇) = 2 = v₂(L₂)`), annihilates `D₀` with exact-3 pattern
`c₀ = 1` odd, `c₁ = 0` even, `c₁₇ = 1` unit. **Not proved:** that a
good-pattern differential annihilates all of `J(ℚ)` — rank may be
up to 6 (5 extra Selmer classes: lift via height search or prove
Sha via 4-descent), and `D₀` + dimension count does not exclude
degenerate mod-2 annihilator image. This is obligation (O3) below,
discharged by MW generators, by `V_ann mod 2` from the local
Selmer condition at 2, or by multi-differential exact-3
(`dim V_ann ≥ 12`). If rank `= 1`, `ω` above works outright.

Layers, cloning C₇ / `h2_n6_chabauty.lean`:
1. Finite certificates proved here (intended; check owed).
2. Labelled hypotheses (`C19Exact3Hypotheses`) — NOT proved, NOT
   axioms. Mathlib lacks Jacobians, 2-descent/Selmer, Coleman
   integration, formal-group logarithm of `J`.
3. Elementary consequences: `rank ≤ 6`, rational points contained
   in the known set, no `repunit y 38` solution with `y ≥ 2`.
   All conditional on layer 2, incl. its GRH label.
-/

namespace GoormaghtighH2C19Exact3

/-- Local repunit, matching `Goormaghtigh.repunit`. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- `S(y) = y + … + y³⁷`, right side of `C₁₉ : x² + x = S(y)`. -/
def S {R : Type*} [CommSemiring R] (y : R) : R :=
  ∑ j ∈ Finset.range 37, y ^ (j + 1)

theorem repunit_thirtyeight (y : ℕ) :
    repunit y 38 = S y + 1 := by
  -- Shift proof: pull off the `i = 0` term with `sum_range_succ'`
  -- instead of `simp [Finset.sum_range_succ]`, which expands all 38
  -- terms and times out (heartbeat) at this degree.
  show (∑ i ∈ Finset.range 38, y ^ i) = (∑ j ∈ Finset.range 37, y ^ (j + 1)) + 1
  rw [show (38 : ℕ) = 37 + 1 from rfl, Finset.sum_range_succ', pow_zero]

/-- A putative `t = 19` solution lies on `C₁₉`. -/
theorem curve_of_repunit_thirtyeight {x y : ℕ}
    (hsol : x ^ 2 + x + 1 = repunit y 38) :
    (x : ℤ) ^ 2 + x = S (y : ℤ) := by
  rw [repunit_thirtyeight] at hsol
  have hsolZ : (x : ℤ) ^ 2 + x + 1 = S (y : ℤ) + 1 := by
    -- Cast through `S` with cast lemmas only; `simpa [S]` unfolds the
    -- 37-term sum and times out (heartbeat).
    have hS : ((S y : ℕ) : ℤ) = S (y : ℤ) := by
      simp only [S, Nat.cast_sum, Nat.cast_pow]
    have h := congrArg (fun n : ℕ => (n : ℤ)) hsol
    simp only [Nat.cast_add, Nat.cast_pow, Nat.cast_one] at h
    rwa [hS] at h
  linarith

theorem known_points_on_curve :
    (0 : ℤ) ^ 2 + 0 = S 0 ∧ (-1 : ℤ) ^ 2 + (-1) = S 0 := by
  norm_num [S]

/-! ## Layer 1a: exactly three `𝔽₂`-disks -/

/-- Over `𝔽₂`, `C₁₉` has only affine points `(y, x) = (0, 0), (0, 1)`
(`S(1) = 37 ≡ 1 mod 2`); with `∞`, `#C₁₉(𝔽₂) = 3`. -/
theorem c19_mod2_exact_three (y x : ZMod 2)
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

/-- `C₁₉` smooth at `p = 2` in `x`-model: `2x + 1 = 1` mod `2`. -/
theorem smooth_at_two : ∀ x : ZMod 2, 2 * x + 1 = 1 := by decide

/-! ## Layer 1b: discriminant factorisation arithmetic -/

/-- `disc f = 2⁷² · 433 · 467 · 22259 · 393611657377`
(`h2_c19_selmer.md`; value itself layer 2, arithmetic finite).
Check risk: `norm_num` on 43-digit product — fallback `by decide`
is worse; use `Nat.mul` certificate splitting if slow. -/
theorem disc_value_factorisation :
    2 ^ 72 * 433 * 467 * 22259 * 393611657377
      = 8366389249031901045858160116020474080657408 := by
  norm_num

/-! ## Layer 1c: tail bound (copied shape, C₇ layer 1c) -/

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

Obligations: (O1) Selmer/rank, GRH-labelled; (O2) Coleman log
valuations; (O3) full-annihilator existence with exact-3 pattern;
(O4) exact-3 disk integral expansions; (O5) rational-point set. -/

structure C19Exact3Hypotheses where
  /-- (O1) GRH label: `h_K = 1` for deg-37 field is `bnfinit`
  output, `bnfcertify` not attempted. This field records that the
  Selmer input below is conditional; it is discharged only by
  certification (or Lean class-group certificate), never absorbed.
  Stated as `Prop` data so downstream theorems must carry it. -/
  grh_input : Prop
  grh_input_holds : grh_input
  /-- (O1) `rank J(C₁₉)(ℚ)`, supplied by 2-descent. -/
  rank : ℕ
  rank_ge_one : 1 ≤ rank
  /-- (O1) `dim_{𝔽₂} Sel⁽²⁾(J/ℚ) = 6`, GRH-conditional
  computation (`h2_c19_selmer.md`). -/
  selmer_dim : ℕ
  selmer_dim_eq_six : selmer_dim = 6
  rank_le_selmer : rank ≤ selmer_dim
  /-- (O2) Coleman log `L_j = ∫_∞^{(0,0)} y^j dy / X ∈ ℚ₂`. -/
  coleman_log : Fin 18 → ℚ_[2]
  /-- (O2) Valuations except `j = 11`; entry 11 is a dummy `3`
  placeholder, use `coleman_log_val_eleven` for that index. -/
  coleman_log_val : ∀ j : Fin 18, j ≠ 11 →
    (coleman_log j).valuation
      = ![1, 1, 2, 2, 3, 3, 2, 2, 2, 3, 3, 3, 2, 1, 1, 2, 2, 1] j
  /-- (O2) `L₁₁` anomaly: only `v₂(L₁₁) ≥ 3` is stable/used. -/
  coleman_log_val_eleven : 3 ≤ (coleman_log 11).valuation
  /-- (O3) Annihilating differential coefficients `c₀..c₁₇` with
  exact-3 pattern. Existence in full `V_ann` is the obligation:
  `D₀`-only differential `ω₀ + c₂ω₂ + ω₁₇` (`c₂` unit) is computed,
  but rank up to 6 means it need not annihilate `J(ℚ)`. -/
  ann_coeff : Fin 18 → ℚ_[2]
  ann_c0 : ann_coeff 0 = 1
  ann_c1_val : 1 ≤ (ann_coeff 1).valuation
  ann_c17 : ann_coeff 17 = 1
  /-- (O3) `ω` annihilates `D₀` (necessary, computed-compatible). -/
  ann_vanishes_D0 :
    ∑ j : Fin 18, ann_coeff j * coleman_log j = 0
  /-- (O3) `ω` annihilates all of `J(ℚ)` — labelled content,
  discharge via MW generators / `V_ann mod 2` pairing /
  multi-differential variant. Recorded as `Prop` data. -/
  ann_annihilates_JQ : Prop
  ann_annihilates_JQ_holds : ann_annihilates_JQ
  /-- (O5) Affine rational points supplied externally. -/
  rational_points : Set (ℤ × ℤ)
  rational_points_on_curve :
    ∀ q ∈ rational_points, q.1 ^ 2 + q.1 = S q.2
  /-- (O4) Exact-3 conclusion: good-pattern annihilating
  differential kills all three `𝔽₂`-disks (layer 1a/1c algebra;
  Coleman expansions labelled). Rank bound `≤ 16` is the
  threshold; we supply `≤ 6` (GRH). -/
  exact3 : rank ≤ 16 → ann_coeff 0 = 1 →
    1 ≤ (ann_coeff 1).valuation → ann_coeff 17 = 1 →
    ann_annihilates_JQ →
    rational_points ⊆ {(0, 0), (-1, 0)}

/-! ## Layer 3: elementary consequences (GRH label carried) -/

theorem rank_le_six (H : C19Exact3Hypotheses) : H.rank ≤ 6 := by
  have h := H.rank_le_selmer
  rw [H.selmer_dim_eq_six] at h
  exact h

theorem rank_bounds (H : C19Exact3Hypotheses) :
    1 ≤ H.rank ∧ H.rank ≤ 6 :=
  ⟨H.rank_ge_one, rank_le_six H⟩

theorem rational_points_subset (H : C19Exact3Hypotheses) :
    H.rational_points ⊆ {(0, 0), (-1, 0)} :=
  H.exact3 (by have := rank_le_six H; omega) H.ann_c0 H.ann_c1_val
    H.ann_c17 H.ann_annihilates_JQ_holds

/-- Conditional `t = 19` closure: no solution `y ≥ 2` among supplied
rational points. Conditional on layer 2 incl. GRH input (O1) and
full-annihilator existence (O3); t=19 not claimed closed. -/
theorem no_repunit_thirtyeight_solution (H : C19Exact3Hypotheses)
    {x y : ℕ} (hy : 2 ≤ y)
    (hmem : ((x : ℤ), (y : ℤ)) ∈ H.rational_points) :
    x ^ 2 + x + 1 ≠ repunit y 38 := by
  intro _
  have hsub := rational_points_subset H hmem
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq] at hsub
  rcases hsub with ⟨-, hy0⟩ | ⟨-, hy0⟩ <;> omega

#print axioms c19_mod2_exact_three
#print axioms padic2_tail_strict_deg1
#print axioms no_repunit_thirtyeight_solution

end GoormaghtighH2C19Exact3
