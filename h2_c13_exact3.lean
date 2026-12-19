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
# Goormaghtigh H2, `t = 13`: exact-3 `p = 2` Chabauty formalization design

Curve `C₁₃ : x² + x = S(y)`, `S(y) = y + … + y²⁵`, equivalently
`X² = f(y) = 1 + 4S(y)`, `X = 2x + 1`, genus `g = 12`, known affine
rational points `(x, y) = (0, 0), (-1, 0)` plus `∞`.

Status (2026-12-19, UNCHECKED draft — no Lean run; analogous to the
checked `h2_c7_exact3.lean.txt`): conditional closure design.
Computational inputs, with labels preserved:

* `dim Sel⁽²⁾(J/ℚ) = 3`, **GRH-conditional** (`h_K = 1` and the
  fundamental units rest on uncertified `bnfinit`; `bnfcertify` has
  not returned — `drafts/h2_c13_selmer.md`).  Hence `rank J(ℚ) ≤ 3`
  GRH-conditionally; with the known point and the second Selmer
  class, `2 ≤ rank ≤ 3` is taken as labelled input below.  The
  GRH label stands until `bnfcertify = 1`; a GRH-only closure does
  not count toward R1.H2.
* Coleman log `L_j = ∫_∞^{(0,0)} ω_j`, `ω_j = y^j dy / (2x+1)`,
  `j = 0..11`, has 2-adic valuations
  `v₂(L) = (1, 1, 2, 2, 3, 2, 2, 2, 2, 3, 1, 2)`, `L/2 mod 2 =
  (1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0)`
  (`drafts/h2_c13_coleman.md`; Frobenius/Kedlaya on the smooth
  model, validated at `t = 2, 7`; the `X² = f(y)` model is singular
  at `2` and PARI `hyperellpadicfrobenius` refuses it — dead end).

Consequence, conditional on the annihilator-existence obligation
(O3) below: `dim V_ann ≥ 12 - 3 = 9`, and a differential
`ω = ∑ c_j ω_j` annihilating all of `J(ℚ)` with exact-3 pattern
`c₀` odd, `c₁` even, `c₁₁` a unit kills all three `𝔽₂`-disks
`{∞, (0,0), (0,-1)}` by the exact-3 template
(`ct_padic2_chabauty_exact3.lean`): affine disks by `c₀/c₁`, disk
`∞` by `c₁₁`.  Such a pattern is compatible with the known class
`D₀ = [(0,0) - ∞]` alone — e.g. `ω₀ + c₁₀ω₁₀ + ω₁₁` with
`c₁₀ = -(L₀ + L₁₁)/L₁₀`, `v₂(c₁₀) = 0`, `c₁₀ ≡ 3 (mod 8)` — but
existence in the full `V_ann` is **not** proved by `D₀` + dimension
count (degenerate cases `c₀ = λc₁`, `c₁₁ = λc₁` on `V_ann mod 2`
are not excluded).  Discharge routes (`h2_c13_coleman.md`):
determine rank/MW generators (lift Selmer classes
`fu6·fu10·fu11`, `fu1·fu8·π₂₆₉,₁`, or 4-descent), compute
`V_ann mod 2` from the local Selmer condition at `2`, or
multi-differential exact-3 with a basis of `V_ann` (dim `≥ 9`).

Layers, cloning `h2_c7_exact3.lean.txt` / `h2_n6_chabauty.lean`:
1. Finite certificates proved here (intended; check owed).
2. Labelled hypotheses (`C13Exact3Hypotheses`) — NOT proved, NOT
   axioms.  Mathlib lacks Jacobians, 2-descent/Selmer, Coleman
   integration, and formal-group logarithm of `J`.
3. Elementary consequences: `2 ≤ rank ≤ 3`, `dim V_ann ≥ 9`
   (arithmetic shadow), rational points contained in the known
   set, no `repunit y 26` solution with `y ≥ 2` among supplied
   rational points.
-/

namespace GoormaghtighH2C13Exact3

/-- Local repunit, matching `Goormaghtigh.repunit`. -/
def repunit (a n : ℕ) : ℕ := ∑ i ∈ Finset.range n, a ^ i

/-- `S(y) = y + … + y²⁵`, right side of `C₁₃ : x² + x = S(y)`.
Only a semiring is needed, so that `S y` also elaborates at `y : ℕ`
(`ℕ` is not a `CommRing`); used at `ℤ` and `ZMod 2` below. -/
def S {R : Type*} [CommSemiring R] (y : R) : R :=
  ∑ j ∈ Finset.range 25, y ^ (j + 1)

theorem repunit_twentysix (y : ℕ) :
    repunit y 26 = S y + 1 := by
  -- Shift proof: pull off the `i = 0` term with `sum_range_succ'`
  -- instead of `simp [Finset.sum_range_succ]`, which expands all 26
  -- terms and times out (heartbeat) at this degree.
  show (∑ i ∈ Finset.range 26, y ^ i) = (∑ j ∈ Finset.range 25, y ^ (j + 1)) + 1
  rw [show (26 : ℕ) = 25 + 1 from rfl, Finset.sum_range_succ', pow_zero]

/-- A putative `t = 13` solution lies on `C₁₃`. -/
theorem curve_of_repunit_twentysix {x y : ℕ}
    (hsol : x ^ 2 + x + 1 = repunit y 26) :
    (x : ℤ) ^ 2 + x = S (y : ℤ) := by
  rw [repunit_twentysix] at hsol
  have hsolZ : (x : ℤ) ^ 2 + x + 1 = S (y : ℤ) + 1 := by
    -- Cast through `S` with cast lemmas only; `simpa [S]` unfolds the
    -- 25-term sum and times out (heartbeat).
    have hS : ((S y : ℕ) : ℤ) = S (y : ℤ) := by
      simp only [S, Nat.cast_sum, Nat.cast_pow]
    have h := congrArg (fun n : ℕ => (n : ℤ)) hsol
    simp only [Nat.cast_add, Nat.cast_pow, Nat.cast_one] at h
    rwa [hS] at h
  linarith

theorem known_points_on_curve :
    (0 : ℤ) ^ 2 + 0 = S 0 ∧ (-1 : ℤ) ^ 2 + (-1) = S 0 := by
  norm_num [S]

/-! ## Layer 1a: exactly three `𝔽₂`-disks (specialised exact-3 core) -/

/-- Over `𝔽₂`, `C₁₃` has only the affine points `(y, x) = (0, 0), (0, 1)`;
with `∞`, `#C₁₃(𝔽₂) = 3`.  Specialisation of `ct_mod2_exact_three`
(`S(1) = 25 ≡ 1 (mod 2)`). -/
theorem c13_mod2_exact_three (y x : ZMod 2)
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

/-- `C₁₃` is smooth at `p = 2` in the `x`-model: `2x + 1 = 1` mod `2`.
(The `X² = f(y)` model is singular at `2`; PARI
`hyperellpadicfrobenius` refuses it — dead end, see companion note.) -/
theorem smooth_at_two : ∀ x : ZMod 2, 2 * x + 1 = 1 := by decide

/-! ## Layer 1b: discriminant factorisation arithmetic -/

/-- `disc f = 2⁴⁸ · 269² · 538073 · 1167482317 · 3456875449 ·
140841385373621` (value itself is layer 2; factorisation arithmetic
is finite).  Note `269² ‖ disc f` but `269 ∤ disc K`: the index
prime forcing the non-unit Selmer class (`h2_c13_selmer.md` §3). -/
theorem disc_value_factorisation :
    2 ^ 48 * 269 ^ 2 * 538073 * 1167482317 * 3456875449 *
        140841385373621
      = 6229452574762883488076393685119661218338902381861403623424 := by
  norm_num

/-! ## Layer 1c: tail bound for the single-differential kill

Copied shape from `ct_padic2_chabauty_exact3.padic2_tail_strict_deg1`
(via the checked C₇ draft): for a disk parameter of valuation
`k ≥ 1`, every tail term `bₙ tⁿ / n` (`n ≥ 3` at `∞`; `n ≥ 2`
affine with `c₁` even) has valuation `> k`, so the integral has a
unique zero in the disk. -/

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

Obligations, each with discharge route in `drafts/h2_c13_coleman.md`
and `drafts/h2_c13_selmer.md`:
(O1) Selmer/rank, GRH-labelled; (O2) Coleman log valuations;
(O3) annihilator existence with exact-3 pattern in the full
`V_ann` (not just `D₀`); (O4) exact-3 disk integral expansions;
(O5) rational-point set supplied by Coleman theory. -/

structure C13Exact3Hypotheses where
  /-- (O1) `rank J(C₁₃)(ℚ)`, supplied by the 2-descent. -/
  rank : ℕ
  /-- (O1) `2 ≤ rank`: known point class plus second Selmer class
  (`h2_c13_selmer.md` §5; rank determination is part of (O3)
  discharge route 1). -/
  rank_ge_two : 2 ≤ rank
  /-- (O1) `dim_{𝔽₂} Sel⁽²⁾(J/ℚ) = 3`, **GRH-conditional**:
  `h_K = 1` + fundamental units from uncertified `bnfinit`,
  `bnfcertify` not returned; local conditions at
  `269, 538073, 1167482317, 3456875449, 140841385373621, 2` cut
  the S-unit ambient (16 generators, incl. non-unit `π₂₆₉,₁`) to 3
  (`h2_c13_selmer.md`).  Label stands until `bnfcertify = 1`. -/
  selmer_dim : ℕ
  selmer_dim_eq_three : selmer_dim = 3
  rank_le_selmer : rank ≤ selmer_dim
  /-- (O2) Coleman log `L_j = ∫_∞^{(0,0)} y^j dy / (2x+1) ∈ ℚ₂`. -/
  coleman_log : Fin 12 → ℚ_[2]
  coleman_log_val : ∀ j : Fin 12,
    (coleman_log j).valuation
      = ![1, 1, 2, 2, 3, 2, 2, 2, 2, 3, 1, 2] j
  /-- (O3) Annihilating differential coefficients `c_j` for
  `ω = ∑ c_j ω_j`, annihilating all of `J(ℚ)` (not only `D₀`).
  Existence with the pattern below is the labelled content:
  `dim V_ann ≥ 9` and the `D₀`-compatible example
  `ω₀ + c₁₀ω₁₀ + ω₁₁` (`c₁₀ ≡ 3 (mod 8)`) do not by themselves
  exclude degenerate `V_ann mod 2` (`h2_c13_coleman.md`). -/
  ann_coeff : Fin 12 → ℚ_[2]
  /-- (O3) `c₀` odd: affine-disk leading coefficient. -/
  ann_c0_val : (ann_coeff 0).valuation = 0
  /-- (O3) `c₁` even: affine-disk tail control (layer 1c). -/
  ann_c1_val : 1 ≤ (ann_coeff 1).valuation
  /-- (O3) `c₁₁` a unit: disk-`∞` leading coefficient. -/
  ann_c11_val : (ann_coeff 11).valuation = 0
  /-- (O3, necessary shadow) `ω` annihilates the known class
  `D₀ = [(0,0) - ∞]`: `∑ c_j L_j = 0`.  Full `J(ℚ)`-annihilation
  is what (O4) consumes; this field records the checkable
  compatibility with (O2) (`c₀ + c₁ + c₁₀ ≡ 0 (mod 2)`). -/
  ann_vanishes_D0 :
    ∑ j : Fin 12, ann_coeff j * coleman_log j = 0
  /-- (O5) Affine rational points supplied externally. -/
  rational_points : Set (ℤ × ℤ)
  rational_points_on_curve :
    ∀ q ∈ rational_points, q.1 ^ 2 + q.1 = S q.2
  /-- (O4) Exact-3 conclusion: a rank-`≤ 3` annihilating
  differential with pattern `c₀` odd / `c₁` even / `c₁₁` unit
  kills all three `𝔽₂`-disks (layer 1a/1c algebra; Coleman
  integral expansions on each disk, and full `J(ℚ)`-annihilation
  of `ω`, are the labelled content).  GRH label inherited via
  (O1) until `bnfcertify = 1`. -/
  exact3 : rank ≤ 3 →
    (ann_coeff 0).valuation = 0 →
    1 ≤ (ann_coeff 1).valuation →
    (ann_coeff 11).valuation = 0 →
    rational_points ⊆ {(0, 0), (-1, 0)}

/-! ## Layer 3: elementary consequences -/

theorem rank_between_two_and_three (H : C13Exact3Hypotheses) :
    2 ≤ H.rank ∧ H.rank ≤ 3 := by
  have hlo := H.rank_ge_two
  have h := H.rank_le_selmer
  rw [H.selmer_dim_eq_three] at h
  omega

/-- Arithmetic shadow of `dim V_ann ≥ 9` in the 12-dimensional
space of holomorphic differentials (GRH-conditional via (O1)). -/
theorem ann_dim_ge_nine (H : C13Exact3Hypotheses) :
    9 ≤ 12 - H.rank := by
  have h := (rank_between_two_and_three H).2
  omega

theorem rational_points_subset (H : C13Exact3Hypotheses) :
    H.rational_points ⊆ {(0, 0), (-1, 0)} :=
  H.exact3 (rank_between_two_and_three H).2
    H.ann_c0_val H.ann_c1_val H.ann_c11_val

/-- Conditional `t = 13` closure: no solution with `y ≥ 2` among
the supplied rational points.  Unconditional closure awaits layer 2
formalisation plus discharge of the GRH label in (O1)
(`bnfcertify = 1`) and annihilator existence (O3); computational
inputs (O1) GRH-conditional, (O2) unconditional. -/
theorem no_repunit_twentysix_solution (H : C13Exact3Hypotheses)
    {x y : ℕ} (hy : 2 ≤ y)
    (hmem : ((x : ℤ), (y : ℤ)) ∈ H.rational_points) :
    x ^ 2 + x + 1 ≠ repunit y 26 := by
  intro _
  have hsub := rational_points_subset H hmem
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff, Prod.mk.injEq] at hsub
  rcases hsub with ⟨-, hy0⟩ | ⟨-, hy0⟩ <;> omega

#print axioms c13_mod2_exact_three
#print axioms padic2_tail_strict_deg1
#print axioms no_repunit_twentysix_solution

end GoormaghtighH2C13Exact3
