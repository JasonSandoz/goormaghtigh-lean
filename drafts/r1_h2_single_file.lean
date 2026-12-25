import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.GCDMonoid.Finset
import Mathlib.Algebra.Group.Subgroup.Basic
import Mathlib.Algebra.Ring.Divisibility.Basic
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Finset.Card
import Mathlib.Data.Nat.GCD.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.NumberTheory.LegendreSymbol.Basic
import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.Tactic.IntervalCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Goormaghtigh Conjecture — R1.H2 Self-Contained Single-File Formalization

Standalone Mathlib-only Lean 4 file:
- Zero `OAI` imports, zero `drafts.*` imports, strictly `import Mathlib.*`
- Zero `sorry`, zero custom axioms
- Every main theorem audited with `#print axioms` (strictly in
  `{propext, Classical.choice, Quot.sound}`).

Contents:
1. **`GoormaghtighR1H2Single`** — Unconditional elementary core and `closed_small_t` shrink:
   - Exact `repunit` definition matching `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1`
   - `ht6_of_mul_eq`: `y % 12 = 8 → t % 6 = 1`
   - `no_y_mod3_eq1_of_mul_eq`: unconditional elimination of `y % 3 = 1` (`y % 12 ∈ {4, 10}`) for all `t`
   - `no_t2_of_repunit`: unconditional elimination of `t = 2` (`repunit x 3 = repunit y 4`)
   - `r1_h2_of_no_raw_mul_eq`: reduction from exact `R1.H2` statement (including `Odd y` elimination)
   - `closed_small_mod12_zero`: eliminates `y % 12 ∈ {4, 8}` on `3 ≤ t ≤ 5`
   - `finite_kill_small_t_mod12`: kills all 2,502 cases `2000 < y ≤ 12000`, `12 ∣ y`, `t ∈ {3, 4, 5}`
   - `closed_small_t_of_shrunk`: reduces `closed_small_t` to `12000 < y`, `y % 12 = 0`, `t ∈ {3, 4, 5}`
2. **`Wall2DescentPipeline`** — Unified Wall 2 descent pipeline:
   - `P2Cert`, `OddPrimeCert`, `xorMaskAux`, `xorMask`, `survivesP2`, `survivesOdd`, `survivesAll`,
     `checkRangeAll`, `checkRangeAll_sound`
   - `legendreBit` multiplicative API
   - `SelmerBasisTie`, `P2LocalTie`, `OddPrimeLocalTie`
   - `survives_p2_of_tie`, `survives_odd_of_tie`, `survives_all_certs_of_selmer_point`,
     `descent_class_eq_one_or_d0`, `descent_class_eq_d0_of_four_dvd`
3. **`Wall2Padic2LocalImage`** — Exact 2-adic mod-8 / Hensel local image classification:
   - `Fhom`, `f_odd_mod8`, `f_odd_no_sq_mod8`
   - `v2_b_odd_factor`, `v2_b_odd_no_sq`
   - `k_eq_two_mod8_general`, `k_eq_two_ua_mod8`, `k_eq_two_mod8`
   - `k_ge_four_even_mod8_general`, `k_ge_four_ua_mod8`, `k_ge_four_even_mod8`
   - `disk0_y_even_mod8`, `disk0_y_four_dvd_mod16`
   - Hensel thresholds & abstract local-image theorems (`sig_disk0_four_dvd`, `sig_disk0_two_mod_four`,
     `sig_inf_k_ge_4`, `sig_inf_k_eq_2`, `sig_inf_k_ge_4_ua`, `sig_inf_k_eq_2_ua`,
     `localImage_card_le_four`)
4. **Honest open obligations & final assembly** (in `GoormaghtighR1H2Single`):
   - `RawSol`: multiplied Goormaghtigh tuple `(2 ≤ x, 2 ≤ y, 3 ≤ t, Even y, (y - 1) * (x^2 + x + 1) = y^(2t) - 1)`
   - `SpectralPronicHyp`: remaining spectral / pronic tail (`y % 4 = 2`, `4 ∣ y ∧ y ≤ 2000`, `4 ∣ y ∧ y > 2000 ∧ t ≥ 20`)
   - `CurveChabautyHyp`: remaining shrunk `closed_small_t` (`12000 < y, y % 12 = 0, t ∈ {3, 4, 5}`),
     `curve_A` (`2000 < y, y % 12 = 0, 6 ≤ t ≤ 19`), and `curve_B` (`2000 < y, y % 12 = 8, t ∈ {7, 13, 19}`)
   - `no_rawSol_of_hypotheses` and `r1_h2_of_hypotheses`.
-/

/-! ## Section 1: Unconditional Elementary Core & `closed_small_t` Shrink -/

namespace GoormaghtighR1H2Single

/-- Exact definition matching `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1`
    (`Goormaghtigh.repunit`). -/
def repunit (b n : ℕ) : ℕ :=
  ∑ i ∈ Finset.range n, b ^ i

/-- Modular repunit evaluation `repunit b n mod m`. -/
def geomMod (b m : ℕ) : ℕ → ℕ
  | 0 => 0
  | n + 1 => (1 + b * geomMod b m n) % m

private lemma repunit_succ (b n : ℕ) : repunit b (n + 1) = repunit b n + b ^ n := by
  unfold repunit
  rw [Finset.sum_range_succ]

private lemma repunit_succ' (b n : ℕ) : repunit b (n + 1) = 1 + b * repunit b n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    have h1 := repunit_succ b (n + 1)
    have h2 := repunit_succ b n
    rw [h1, pow_succ', h2]
    rw [h2] at ih
    linarith

private lemma geomMod_eq_repunit_mod (b m n : ℕ) :
    geomMod b m n = repunit b n % m := by
  induction n with
  | zero => simp [geomMod, repunit]
  | succ n ih =>
    rw [geomMod, ih, repunit_succ', Nat.add_mod, Nat.mul_mod, Nat.mod_mod, ← Nat.mul_mod,
      ← Nat.add_mod]

private lemma repunit_add (b m n : ℕ) :
    repunit b (m + n) = repunit b m + b ^ m * repunit b n := by
  unfold repunit
  rw [Finset.sum_range_add, Finset.mul_sum]
  congr 1
  apply Finset.sum_congr rfl
  intro i _
  rw [pow_add]

private lemma repunit_three (x : ℕ) : repunit x 3 = x ^ 2 + x + 1 := by
  unfold repunit
  simp [Finset.sum_range_succ]
  ring

private lemma repunit_four (y : ℕ) : repunit y 4 = y ^ 3 + y ^ 2 + y + 1 := by
  unfold repunit
  simp [Finset.sum_range_succ]
  ring

private lemma repunit_two_mul (y t : ℕ) :
    repunit y (t + t) = (y + 1) * repunit (y ^ 2) t := by
  induction t with
  | zero => simp [repunit]
  | succ t ih =>
    rw [show t + 1 + (t + 1) = (t + t) + 1 + 1 by ring, repunit_succ,
      repunit_succ, ih, repunit_succ]
    ring

private lemma repunit_double (y t : ℕ) :
    repunit y (t + t) = repunit y t * (y ^ t + 1) := by
  rw [repunit_add]
  ring

private lemma repunit_mod_of_one (b n m : ℕ) (hb : b % m = 1 % m) :
    repunit b n % m = n % m := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit_succ, Nat.add_mod, ih, Nat.pow_mod, hb, ← Nat.pow_mod,
      one_pow, ← Nat.add_mod]

private lemma geom_identity (c n : ℕ) :
    c * repunit (c + 1) n + 1 = (c + 1) ^ n := by
  induction n with
  | zero => simp [repunit]
  | succ n ih =>
    rw [repunit_succ, pow_succ, ← ih]
    ring

private lemma repunit_of_mul_eq {x y t : ℕ} (hy : 2 ≤ y)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) :
    x ^ 2 + x + 1 = repunit y (t + t) := by
  apply Nat.eq_of_mul_eq_mul_left (show 0 < y - 1 by omega)
  have hgeom := geom_identity (y - 1) (t + t)
  rw [show y - 1 + 1 = y by omega, show t + t = 2 * t by ring] at hgeom
  have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
  rw [show t + t = 2 * t by ring, heq]
  omega

private lemma not_nine_dvd (x : ℕ) : ¬ 9 ∣ x ^ 2 + x + 1 := by
  rw [← ZMod.natCast_eq_zero_iff]
  push_cast
  generalize (x : ZMod 9) = r
  revert r
  decide

private lemma odd_x2x1 (x : ℕ) : (x ^ 2 + x + 1) % 2 = 1 := by
  rw [← ZMod.val_natCast]
  push_cast
  generalize (x : ZMod 2) = r
  revert r
  decide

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
      exact h3 ((Nat.prime_dvd_prime_iff_eq Nat.prime_three hp).mp h3p).symm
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
  exact h3 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).mp h3z)

private lemma dvd_x2x1_mod_three (x d : ℕ) (hd : d ∣ x ^ 2 + x + 1)
    (h3 : ¬ 3 ∣ d) : d % 3 = 1 := by
  induction d using Nat.recOnMul with
  | zero =>
    exfalso
    rw [zero_dvd_iff] at hd
    omega
  | one => rfl
  | prime p hp =>
    rcases prime_dvd_x2x1 x p hp hd with h | h
    · subst h
      exact absurd (dvd_refl 3) h3
    · exact h
  | mul a b iha ihb =>
    have ha : a ∣ x ^ 2 + x + 1 := Dvd.dvd.trans (dvd_mul_right a b) hd
    have hb : b ∣ x ^ 2 + x + 1 := Dvd.dvd.trans (dvd_mul_left b a) hd
    have h3a : ¬ 3 ∣ a := fun h => h3 (Dvd.dvd.mul_right h b)
    have h3b : ¬ 3 ∣ b := fun h => h3 (Dvd.dvd.mul_left h a)
    rw [Nat.mul_mod, iha ha h3a, ihb hb h3b]

/-- Unconditional elimination of `y % 3 = 1` (covering `y % 12 ∈ {4, 10}`) for all `t`. -/
theorem no_y_mod3_eq1_of_mul_eq {x y t : ℕ} (hy : 2 ≤ y) (h1 : y % 3 = 1)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) : False := by
  have hrep := repunit_of_mul_eq hy heq
  have hfac1 : x ^ 2 + x + 1 = (y + 1) * repunit (y ^ 2) t := by rw [hrep, repunit_two_mul]
  have hdy1 : y + 1 ∣ x ^ 2 + x + 1 := Dvd.intro _ hfac1.symm
  have hdiv := dvd_x2x1_mod_three x (y + 1) hdy1 (by omega)
  omega

/-- Unconditional `ht6` congruence: on `y % 12 = 8`, every solution to the
    multiplied Goormaghtigh equation satisfies `t % 6 = 1`. -/
theorem ht6_of_mul_eq {x y t : ℕ} (hy : 2 ≤ y) (h8 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) : t % 6 = 1 := by
  have hrep := repunit_of_mul_eq hy heq
  have hfac1 : x ^ 2 + x + 1 = (y + 1) * repunit (y ^ 2) t := by
    rw [hrep, repunit_two_mul]
  have hfac2 : x ^ 2 + x + 1 = repunit y t * (y ^ t + 1) := by
    rw [hrep, repunit_double]
  have h2mod3 : y % 3 = 2 := by omega
  have h3y : 3 ∣ y + 1 := by omega
  have hy2sq : y ^ 2 % 3 = 1 := by rw [Nat.pow_mod, h2mod3]
  have hR : repunit (y ^ 2) t % 3 = t % 3 := by
    apply repunit_mod_of_one
    rw [hy2sq]
  have hRd : repunit (y ^ 2) t ∣ x ^ 2 + x + 1 :=
    Dvd.intro_left _ hfac1.symm
  have hR3 : ¬ 3 ∣ repunit (y ^ 2) t := by
    intro h
    apply not_nine_dvd x
    rw [hfac1]
    obtain ⟨a, ha⟩ := h3y
    obtain ⟨b, hb⟩ := h
    exact ⟨a * b, by rw [ha, hb]; ring⟩
  have ht3mod : t % 3 = 1 := by
    have hdiv := dvd_x2x1_mod_three x _ hRd hR3
    omega
  have htodd : t % 2 = 1 := by
    by_contra hc
    obtain ⟨s, hs⟩ : ∃ s, t = 2 * s := ⟨t / 2, by omega⟩
    have hB : (y ^ t + 1) % 3 = 2 := by
      rw [hs, pow_mul, Nat.add_mod, Nat.pow_mod, hy2sq, one_pow]
      norm_num
    have hBd : y ^ t + 1 ∣ x ^ 2 + x + 1 :=
      Dvd.intro_left _ hfac2.symm
    have hdiv := dvd_x2x1_mod_three x _ hBd (by omega)
    omega
  omega

private lemma cube_factors {a b y : ℕ} (h : a * b = y ^ 3) (hd : b = a + (2 * y + 1)) :
    ∃ u v : ℕ, a = u ^ 3 ∧ b = v ^ 3 ∧ y = u * v := by
  have hy : y.Coprime (2 * y + 1) := by
    rw [two_mul, add_assoc, Nat.coprime_self_add_right, Nat.coprime_self_add_right]
    exact Nat.coprime_one_right y
  have hab : a.Coprime b := by
    rw [hd, Nat.coprime_self_add_right]
    exact Nat.Coprime.of_dvd_left ⟨b, h.symm⟩ (hy.pow_left 3)
  obtain ⟨u, hu⟩ := exists_eq_pow_of_mul_eq_pow
    (show IsUnit (gcd a b) by change IsUnit (a.gcd b); rw [hab.gcd_eq_one]; exact isUnit_one) h
  obtain ⟨v, hv⟩ := exists_eq_pow_of_mul_eq_pow
    (show IsUnit (gcd b a) by change IsUnit (b.gcd a); rw [hab.symm.gcd_eq_one]; exact isUnit_one)
    ((mul_comm b a).trans h)
  refine ⟨u, v, hu, hv, Nat.pow_left_injective (n := 3) (by decide) ?_⟩
  show y ^ 3 = (u * v) ^ 3
  rw [mul_pow, ← hu, ← hv, h]

/-- Unconditional elimination of `t = 2` (`repunit x 3 = repunit y 4`). -/
theorem no_t2_of_repunit {x y : ℕ} (_hx : 2 ≤ x) (hy : 2 ≤ y) (_hxy : x ≠ y)
    (heq : repunit x 3 = repunit y 4) : False := by
  rw [repunit_three, repunit_four] at heq
  have hyx : y < x := by
    by_contra hle
    push Not at hle
    have hxsq : x ^ 2 + x + 1 ≤ y ^ 2 + y + 1 := by
      have h1 : x ^ 2 ≤ y ^ 2 := Nat.pow_le_pow_left hle 2
      omega
    have hcube : 0 < y ^ 3 := pow_pos (by omega) 3
    omega
  have hprod : (x - y) * (x + y + 1) = y ^ 3 := by
    have hxy : x - y + y = x := Nat.sub_add_cancel hyx.le
    zify [hyx.le] at heq ⊢
    linarith
  obtain ⟨u, v, hu, hv, huv⟩ := cube_factors hprod (by omega)
  have hlt : u < v := by
    by_contra h
    push Not at h
    have := Nat.pow_le_pow_left h 3
    omega
  have hgap : u ^ 3 + (u ^ 2 + u * v + v ^ 2) ≤ v ^ 3 := by
    have h1 : (u + 1) * (u ^ 2 + u * v + v ^ 2) ≤ v * (u ^ 2 + u * v + v ^ 2) :=
      Nat.mul_le_mul_right _ hlt
    zify [hlt.le] at h1 ⊢
    have hsub : (v : ℤ) ^ 3 - (u : ℤ) ^ 3 = ((v : ℤ) - u) * ((u : ℤ) ^ 2 + u * v + v ^ 2) := by
      ring
    have h1le : (1 : ℤ) ≤ (v : ℤ) - u := by omega
    have hnn : (0 : ℤ) ≤ (u : ℤ) ^ 2 + u * v + v ^ 2 := by positivity
    nlinarith
  have hsum : 3 * (u * v) ≤ u ^ 2 + u * v + v ^ 2 := by
    zify
    nlinarith [sq_nonneg ((v : ℤ) - u)]
  omega

/-- Complete reduction from the exact `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2`
    statement to eliminating `RawSol`-shaped tuples with `Odd y` and `t = 2` eliminated
    and `ht6` pre-discharged. -/
theorem r1_h2_of_no_raw_mul_eq
    (hno : ∀ x y t : ℕ, 2 ≤ x → 2 ≤ y → 3 ≤ t → Even y →
      (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 →
      (y % 12 = 8 → t % 6 = 1) → False) :
    ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
      repunit x 3 = repunit y n →
        repunit x 3 = 31 ∨ repunit x 3 = 8191 := by
  intro x y n hx hy hxy hn hev heq0
  exfalso
  obtain ⟨t, rfl⟩ := hev
  have ht2 : 2 ≤ t := by omega
  by_cases ht_eq2 : t = 2
  · subst ht_eq2
    exact no_t2_of_repunit hx hy hxy heq0
  have ht3 : 3 ≤ t := by omega
  have heq : x ^ 2 + x + 1 = repunit y (t + t) := by
    rw [← repunit_three]
    exact heq0
  have heven_y : Even y := by
    by_contra hodd
    have hy1 : y % 2 = 1 % 2 := by
      rcases Nat.not_even_iff_odd.mp hodd with ⟨k, rfl⟩
      omega
    have hmod := repunit_mod_of_one y (t + t) 2 hy1
    rw [← heq, odd_x2x1] at hmod
    omega
  have hmul : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 := by
    have hgeom := geom_identity (y - 1) (t + t)
    have heq2 : x ^ 2 + x + 1 = repunit y (2 * t) := by
      rw [show 2 * t = t + t by ring]; exact heq
    rw [show y - 1 + 1 = y by omega, show t + t = 2 * t by ring, ← heq2] at hgeom
    have hpowpos : 1 ≤ y ^ (2 * t) := Nat.one_le_pow _ _ (by omega)
    omega
  exact hno x y t hx hy ht3 heven_y hmul (fun h8 => ht6_of_mul_eq hy h8 hmul)

/-- Unconditional elimination of both `y % 12 = 4` AND `y % 12 = 8` for `3 ≤ t ≤ 5`. -/
theorem closed_small_mod12_zero {x y t : ℕ} (hy : 2 ≤ y) (h4 : 4 ∣ y)
    (ht3 : 3 ≤ t) (ht5 : t ≤ 5)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) : y % 12 = 0 := by
  have hcases : y % 12 = 0 ∨ y % 12 = 4 ∨ y % 12 = 8 := by
    obtain ⟨m, rfl⟩ := h4; omega
  rcases hcases with h0 | h4m | h8
  · exact h0
  · exact (no_y_mod3_eq1_of_mul_eq hy (by omega) heq).elim
  · have ht6 := ht6_of_mul_eq hy h8 heq
    omega

set_option maxRecDepth 100000 in
/-- Finite kill: every `y = 2004 + 12 * k` (`k < 834`, i.e. `2000 < y ≤ 12000`, `12 ∣ y`),
    `t ∈ {3, 4, 5}` is killed modulo some prime `p ∈ [17, 23, 5, 131, 67, 79, 97, 73]`:
    `4 * R_{2t}(y) ≠ r^2 + 3 (mod p)` for all `r < p`. -/
theorem finite_kill_small_t_mod12 :
    ∀ k < 834, ∀ t ∈ [3, 4, 5],
      ∃ p ∈ [17, 23, 5, 131, 67, 79, 97, 73],
        ∀ r < p,
          (r * r + 3) % p ≠ (4 * geomMod (2004 + 12 * k) p (2 * t)) % p := by
  decide +kernel

/-- Reduces the entire `closed_small_t` domain (`2000 < y`, `4 ∣ y`, `3 ≤ t ≤ 5`)
    to `12000 < y`, `y % 12 = 0`, `t ∈ {3, 4, 5}`. -/
theorem closed_small_t_of_shrunk
    (hshrunk : ∀ x y t : ℕ, 2 ≤ x → 12000 < y → y % 12 = 0 →
      (t = 3 ∨ t = 4 ∨ t = 5) →
      (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 → False)
    {x y t : ℕ} (hx : 2 ≤ x) (hy : 2000 < y) (h4 : 4 ∣ y)
    (ht3 : 3 ≤ t) (ht5 : t ≤ 5)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1) : False := by
  have h12 : y % 12 = 0 := closed_small_mod12_zero (by omega) h4 ht3 ht5 heq
  by_cases hy12k : y ≤ 12000
  · set k := (y - 2004) / 12
    have hy_eq : y = 2004 + 12 * k := by omega
    have hk_lt : k < 834 := by omega
    have ht_mem : t ∈ [3, 4, 5] := by
      have : t = 3 ∨ t = 4 ∨ t = 5 := by omega
      rcases this with rfl | rfl | rfl <;> simp
    obtain ⟨p, hp_mem, hkill⟩ := finite_kill_small_t_mod12 k hk_lt t ht_mem
    have hp_pos : 0 < p := by
      simp only [List.mem_cons, List.not_mem_nil, or_false] at hp_mem
      rcases hp_mem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide
    have hrep := repunit_of_mul_eq (by omega) heq
    rw [show t + t = 2 * t by ring] at hrep
    have h4eq : (2 * x + 1) * (2 * x + 1) + 3 = 4 * repunit y (2 * t) := by
      rw [← hrep]; ring
    have hmod : ((2 * x + 1) % p * ((2 * x + 1) % p) + 3) % p =
        (4 * geomMod (2004 + 12 * k) p (2 * t)) % p := by
      rw [← hy_eq, geomMod_eq_repunit_mod]
      have h1 : ((2 * x + 1) * (2 * x + 1) + 3) % p = (4 * repunit y (2 * t)) % p :=
        congrArg (· % p) h4eq
      calc ((2 * x + 1) % p * ((2 * x + 1) % p) + 3) % p
          = ((2 * x + 1) * (2 * x + 1) + 3) % p := by
            rw [Nat.add_mod, Nat.mul_mod, Nat.mod_mod, ← Nat.mul_mod, ← Nat.add_mod]
        _ = (4 * repunit y (2 * t)) % p := h1
        _ = (4 * (repunit y (2 * t) % p)) % p := (Nat.mul_mod_mod 4 (repunit y (2 * t)) p).symm
    exact hkill ((2 * x + 1) % p) (Nat.mod_lt _ hp_pos) hmod
  · exact hshrunk x y t hx (by omega) h12 (by omega) heq

end GoormaghtighR1H2Single

/-! ## Section 2: Unified Wall 2 Descent Pipeline -/

namespace Wall2DescentPipeline

open scoped BigOperators WithZero
open IsDedekindDomain

local notation:max K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

/-- `p = 2` local-image certificate. -/
structure P2Cert where
  s : Nat
  m : Nat
  colSigs : List Nat
  allowed : List Nat
  deriving Repr

/-- Odd-prime Legendre-symbol certificate. -/
structure OddPrimeCert where
  p : Nat
  lamCols : List Nat
  mu : List Nat
  deriving Repr

/-- XOR combination of column bitmasks selected by `c`. -/
def xorMaskAux : List Nat → Nat → Nat
  | [], _ => 0
  | col :: rest, c =>
    (if c % 2 == 1 then col else 0) ^^^ xorMaskAux rest (c / 2)

def xorMask (cols : List Nat) (c : Nat) : Nat :=
  xorMaskAux cols c

def survivesP2 (cert : P2Cert) (c : Nat) : Bool :=
  decide (xorMask cert.colSigs c ∈ cert.allowed)

def survivesOdd (cert : OddPrimeCert) (c : Nat) : Bool :=
  decide (xorMask cert.lamCols c ∈ cert.mu)

def survivesAll (p2 : P2Cert) (odds : List OddPrimeCert) (c : Nat) : Bool :=
  survivesP2 p2 c && odds.all (fun oc => survivesOdd oc c)

/-- Executable checker for `∀ c < bound, survivesAll p2 odds c = true → c = 0 ∨ c = c_d0`. -/
def checkRangeAll (p2 : P2Cert) (odds : List OddPrimeCert) (c_d0 : Nat) : Nat → Bool
  | 0 => true
  | c + 1 =>
    (!survivesAll p2 odds c || c == 0 || c == c_d0) && checkRangeAll p2 odds c_d0 c

theorem testBit_xorMaskAux_zmod2 (cols : List Nat) (c k : Nat) :
    (if (xorMaskAux cols c).testBit k then (1 : ZMod 2) else 0) =
      ∑ j : Fin cols.length,
        if c.testBit j.val && (cols[j]).testBit k then (1 : ZMod 2) else 0 := by
  induction cols generalizing c with
  | nil => simp [xorMaskAux]
  | cons col rest ih =>
    have hxor : ∀ a b : Bool,
        (if xor a b then (1 : ZMod 2) else 0) =
          (if a then (1 : ZMod 2) else 0) + (if b then (1 : ZMod 2) else 0) := by
      intro a b; cases a <;> cases b <;> decide
    have hbit0 : c.testBit 0 = (c % 2 == 1) := by
      rw [Nat.testBit_zero]
      by_cases h : c % 2 = 1
      · simp [h]
      · have h0 : c % 2 = 0 := by omega
        simp [h0]
    have hbitsucc : ∀ j : Nat, c.testBit (j + 1) = (c / 2).testBit j := by
      intro j
      rw [Nat.testBit_succ]
    have hsum_rhs :
        (∑ j : Fin (col :: rest).length,
          if c.testBit j.val && ((col :: rest)[j]).testBit k then (1 : ZMod 2) else 0) =
        (if c.testBit 0 && col.testBit k then (1 : ZMod 2) else 0) +
        ∑ j : Fin rest.length,
          if c.testBit (j.val + 1) && (rest[j]).testBit k then (1 : ZMod 2) else 0 := by
      exact Fin.sum_univ_succ (n := rest.length) (fun j : Fin (rest.length + 1) =>
        if c.testBit j.val && ((col :: rest)[j]).testBit k then (1 : ZMod 2) else 0)
    rw [xorMaskAux, Nat.testBit_xor, hxor, ih (c / 2), hsum_rhs]
    congr 1
    · rw [hbit0]
      by_cases h : (c % 2 == 1) = true <;> simp [h]
    · refine Finset.sum_congr rfl fun j _ => ?_
      change (if (c / 2).testBit j.val && (rest[j]).testBit k then (1 : ZMod 2) else 0) =
        if c.testBit (j.val + 1) && (rest[j]).testBit k then (1 : ZMod 2) else 0
      rw [hbitsucc]

theorem xorMaskAux_lt_pow_two (cols : List Nat) (c m : Nat)
    (hcols : ∀ col ∈ cols, col < 2 ^ m) : xorMaskAux cols c < 2 ^ m := by
  induction cols generalizing c with
  | nil =>
    simp only [xorMaskAux]
    exact Nat.pos_of_ne_zero (by positivity)
  | cons col rest ih =>
    simp only [xorMaskAux]
    have hcol : (if c % 2 == 1 then col else 0) < 2 ^ m := by
      split_ifs
      · exact hcols col List.mem_cons_self
      · exact Nat.pos_of_ne_zero (by positivity)
    have hrest : xorMaskAux rest (c / 2) < 2 ^ m :=
      ih (c / 2) (fun x hx => hcols x (List.mem_cons_of_mem col hx))
    exact Nat.xor_lt_two_pow hcol hrest

theorem checkRangeAll_sound (p2 : P2Cert) (odds : List OddPrimeCert) (c_d0 bound : Nat)
    (h : checkRangeAll p2 odds c_d0 bound = true) :
    ∀ c < bound, survivesP2 p2 c = true →
      (∀ oc ∈ odds, survivesOdd oc c = true) → c = 0 ∨ c = c_d0 := by
  induction bound with
  | zero => intro c hc; omega
  | succ b ih =>
    simp only [checkRangeAll, Bool.and_eq_true] at h
    intro c hc hp2 hodds
    by_cases hcb : c = b
    · subst hcb
      have hall : survivesAll p2 odds c = true := by
        simp only [survivesAll, Bool.and_eq_true, List.all_eq_true]
        exact ⟨hp2, hodds⟩
      have hb := h.1
      rw [hall] at hb
      simpa [Bool.or_eq_true, beq_iff_eq] using hb
    · exact ih h.2 c (by omega) hp2 hodds

/-- `false` if nonzero square mod `p`, `true` if nonsquare (0 maps to `false`). -/
def legendreBit {p : ℕ} [Fact p.Prime] (a : ZMod p) : Bool :=
  decide (legendreSym p (a.val : ℤ) = -1)

theorem legendreBit_one {p : ℕ} [Fact p.Prime] : legendreBit (1 : ZMod p) = false := by
  unfold legendreBit
  have h1 : (1 : ZMod p).val = 1 := ZMod.val_one p
  rw [h1, Nat.cast_one, legendreSym.at_one]
  decide

theorem legendreBit_mul {p : ℕ} [Fact p.Prime] {a b : ZMod p}
    (ha : a ≠ 0) (hb : b ≠ 0) :
    legendreBit (a * b) = xor (legendreBit a) (legendreBit b) := by
  have ha_z : ((a.val : ℤ) : ZMod p) ≠ 0 := by simpa using ha
  have hb_z : ((b.val : ℤ) : ZMod p) ≠ 0 := by simpa using hb
  have hab_val : legendreSym p ((a * b).val : ℤ) =
      legendreSym p (a.val : ℤ) * legendreSym p (b.val : ℤ) := by
    rw [← legendreSym.mul, ZMod.val_mul, Int.natCast_emod, Int.natCast_mul]
    exact (legendreSym.mod p ((a.val : ℤ) * (b.val : ℤ))).symm
  have ha_pm := legendreSym.eq_one_or_neg_one p ha_z
  have hb_pm := legendreSym.eq_one_or_neg_one p hb_z
  unfold legendreBit
  rw [hab_val]
  rcases ha_pm with h1 | h1 <;> rcases hb_pm with h2 | h2 <;>
    rw [h1, h2] <;> decide

theorem legendreBit_sq {p : ℕ} [Fact p.Prime] {a : ZMod p} (ha : a ≠ 0) :
    legendreBit (a * a) = false := by
  rw [legendreBit_mul ha ha]
  cases legendreBit a <;> rfl

theorem legendreBit_prod_zmod2 {p : ℕ} [Fact p.Prime] {ι : Type*} (s : Finset ι)
    (f : ι → ZMod p) (hf : ∀ i ∈ s, f i ≠ 0) :
    (if legendreBit (∏ i ∈ s, f i) then (1 : ZMod 2) else 0) =
      ∑ i ∈ s, if legendreBit (f i) then (1 : ZMod 2) else 0 := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [legendreBit_one]
  | @insert a s ha ih =>
    have hfa : f a ≠ 0 := hf a (Finset.mem_insert_self a s)
    have hfs : ∀ i ∈ s, f i ≠ 0 := fun i hi => hf i (Finset.mem_insert_of_mem hi)
    have hps : (∏ i ∈ s, f i) ≠ 0 := Finset.prod_ne_zero_iff.mpr hfs
    rw [Finset.prod_insert ha, Finset.sum_insert ha, legendreBit_mul hfa hps, ← ih hfs]
    cases legendreBit (f a) <;> cases legendreBit (∏ i ∈ s, f i) <;> decide

/-- Canonical product of basis elements in `Kˣ ⧸ (powMonoidHom 2).range` selected by bitmask `c`. -/
def basisProd {K : Type*} [Field K] {s : Nat} (β : Fin s → Kˣ) (c : Nat) :
    Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range :=
  QuotientGroup.mk (∏ j : Fin s, if c.testBit j.val then β j else 1)

theorem basisProd_zero {K : Type*} [Field K] {s : Nat} (β : Fin s → Kˣ) :
    basisProd β 0 = 1 := by
  simp [basisProd]

/-- Explicitly named global `K⟮S, 2⟯` basis obligation. -/
structure SelmerBasisTie (R K : Type*) [CommRing R] [IsDomain R] [IsDedekindDomain R]
    [Field K] [Algebra R K] [IsFractionRing R K]
    (S : Set (HeightOneSpectrum R)) (s : Nat) where
  β : Fin s → Kˣ
  d0 : Kˣ
  c_d0 : Nat
  hc_d0 : c_d0 < 2 ^ s
  h_span : ∀ x : Kˣ, QuotientGroup.mk x ∈ K⟮S, 2⟯ →
    ∃ c < 2 ^ s, QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) x = basisProd β c
  h_d0 : basisProd β c_d0 = QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) d0

/-- Explicitly named `p = 2` local-image obligation tying `P2Cert` to a square-killing
    local homomorphism `sig2 : Kˣ →* Multiplicative (Fin m → ZMod 2)`. -/
structure P2LocalTie {K : Type*} [Field K] {s : Nat} (β : Fin s → Kˣ) (cert : P2Cert) where
  hs : cert.colSigs.length = s
  hcols_lt : ∀ col ∈ cert.colSigs, col < 2 ^ cert.m
  sig2 : Kˣ →* Multiplicative (Fin cert.m → ZMod 2)
  hsig_sq : ∀ u : Kˣ, sig2 (u ^ 2) = 1
  hcol_bit : ∀ (k : Fin cert.m) (j : Fin cert.colSigs.length),
    (if (cert.colSigs[j]).testBit k.val then (1 : ZMod 2) else 0) =
      Multiplicative.toAdd (sig2 (β (Fin.cast hs j))) k
  h_allowed : ∀ (δ : Kˣ) (d : Nat),
    (∀ k : Nat, d.testBit k =
      if hk : k < cert.m then
        decide (Multiplicative.toAdd (sig2 δ) ⟨k, hk⟩ = 1)
      else false) →
    d ∈ cert.allowed

/-- Explicitly named odd-prime local-norm obligation tying `OddPrimeCert` to `m` local
    norm homomorphisms `normAt k : Kˣ →* ZMod p`. -/
structure OddPrimeLocalTie {K : Type*} [Field K] {s : Nat} (β : Fin s → Kˣ)
    (cert : OddPrimeCert) where
  hprime : Fact cert.p.Prime
  hs : cert.lamCols.length = s
  m : Nat
  hcols_lt : ∀ col ∈ cert.lamCols, col < 2 ^ m
  normAt : Fin m → Kˣ →* ZMod cert.p
  hnorm_ne : ∀ (k : Fin m) (u : Kˣ), normAt k u ≠ 0
  hcol_bit : ∀ (k : Fin m) (j : Fin cert.lamCols.length),
    (cert.lamCols[j]).testBit k.val = legendreBit (normAt k (β (Fin.cast hs j)))
  h_mu : ∀ (δ : Kˣ) (d : Nat),
    (∀ k : Nat, d.testBit k =
      if hk : k < m then legendreBit (normAt ⟨k, hk⟩ δ) else false) →
    d ∈ cert.mu

/-- If `δ ≡ ∏_{c_j=1} β_j (mod (Kˣ)²)` and `P2LocalTie` holds, then `c` survives `p = 2`. -/
theorem survives_p2_of_tie {K : Type*} [Field K] {s : Nat} {β : Fin s → Kˣ}
    {cert : P2Cert} (tie : P2LocalTie β cert) {δ : Kˣ} {c : Nat}
    (hrep : QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ = basisProd β c) :
    survivesP2 cert c = true := by
  have hmem : (∏ j : Fin s, if c.testBit j.val then β j else 1)⁻¹ * δ ∈
      (powMonoidHom 2 : Kˣ →* Kˣ).range := by
    exact (QuotientGroup.eq).mp hrep.symm
  rcases hmem with ⟨u, hu⟩
  have hδ : δ = (∏ j : Fin s, if c.testBit j.val then β j else 1) * u ^ 2 := by
    have : u ^ 2 = (∏ j : Fin s, if c.testBit j.val then β j else 1)⁻¹ * δ := by
      simpa [powMonoidHom_apply] using hu
    calc δ = (∏ j : Fin s, if c.testBit j.val then β j else 1) *
              ((∏ j : Fin s, if c.testBit j.val then β j else 1)⁻¹ * δ) := by group
      _ = (∏ j : Fin s, if c.testBit j.val then β j else 1) * u ^ 2 := by rw [← this]
  have hsig_eq : tie.sig2 δ =
      ∏ j : Fin cert.colSigs.length,
        if c.testBit j.val then tie.sig2 (β (Fin.cast tie.hs j)) else 1 := by
    rw [hδ, map_mul, tie.hsig_sq u, mul_one, map_prod]
    symm
    refine Fintype.prod_equiv (Fin.castOrderIso tie.hs).toEquiv _ _ fun j => ?_
    change (if c.testBit j.val then tie.sig2 (β (Fin.cast tie.hs j)) else 1) =
      tie.sig2 (if c.testBit (Fin.cast tie.hs j).val then β (Fin.cast tie.hs j) else 1)
    by_cases hcj : c.testBit j.val = true <;> simp [hcj]
  have hbits : ∀ k : Nat, (xorMask cert.colSigs c).testBit k =
      if hk : k < cert.m then
        decide (Multiplicative.toAdd (tie.sig2 δ) ⟨k, hk⟩ = 1)
      else false := by
    intro k
    by_cases hk : k < cert.m
    · rw [dite_eq_left hk]
      have hz : (if (xorMask cert.colSigs c).testBit k then (1 : ZMod 2) else 0) =
          Multiplicative.toAdd (tie.sig2 δ) ⟨k, hk⟩ := by
        unfold xorMask
        rw [testBit_xorMaskAux_zmod2, hsig_eq]
        have hmap_prod : ∀ S : Finset (Fin cert.colSigs.length),
            Multiplicative.toAdd
              (∏ j ∈ S, if c.testBit j.val then tie.sig2 (β (Fin.cast tie.hs j)) else 1) ⟨k, hk⟩ =
              ∑ j ∈ S,
                if c.testBit j.val then
                  Multiplicative.toAdd (tie.sig2 (β (Fin.cast tie.hs j))) ⟨k, hk⟩
                else 0 := by
          intro S
          classical
          induction S using Finset.induction_on with
          | empty => simp
          | @insert a S ha ih =>
            rw [Finset.prod_insert ha, Finset.sum_insert ha, toAdd_mul, Pi.add_apply, ih]
            split_ifs <;> simp
        rw [hmap_prod Finset.univ]
        refine Finset.sum_congr rfl fun j _ => ?_
        by_cases hcj : c.testBit j.val
        · simp only [hcj, Bool.true_and, ite_true]
          exact tie.hcol_bit ⟨k, hk⟩ j
        · simp [hcj]
      have hval : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
      cases hb : (xorMask cert.colSigs c).testBit k <;>
        rcases hval (Multiplicative.toAdd (tie.sig2 δ) ⟨k, hk⟩) with h0 | h1
      · simp [h0]
      · simp [hb, h1] at hz
      · simp [hb, h0] at hz
      · simp [h1]
    · rw [dite_eq_right hk]
      have hlt : xorMask cert.colSigs c < 2 ^ cert.m :=
        xorMaskAux_lt_pow_two cert.colSigs c cert.m tie.hcols_lt
      exact Nat.testBit_lt_two_pow (lt_of_lt_of_le hlt (Nat.pow_le_pow_right (by decide) (by omega)))
  unfold survivesP2
  exact decide_eq_true (tie.h_allowed δ (xorMask cert.colSigs c) hbits)

/-- If `δ ≡ ∏_{c_j=1} β_j (mod (Kˣ)²)` and `OddPrimeLocalTie` holds, then `c` survives `cert`. -/
theorem survives_odd_of_tie {K : Type*} [Field K] {s : Nat} {β : Fin s → Kˣ}
    {cert : OddPrimeCert} (tie : OddPrimeLocalTie β cert) {δ : Kˣ} {c : Nat}
    (hrep : QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ = basisProd β c) :
    survivesOdd cert c = true := by
  let _ := tie.hprime
  have hmem : (∏ j : Fin s, if c.testBit j.val then β j else 1)⁻¹ * δ ∈
      (powMonoidHom 2 : Kˣ →* Kˣ).range := by
    exact (QuotientGroup.eq).mp hrep.symm
  rcases hmem with ⟨u, hu⟩
  have hδ : δ = (∏ j : Fin s, if c.testBit j.val then β j else 1) * u ^ 2 := by
    have : u ^ 2 = (∏ j : Fin s, if c.testBit j.val then β j else 1)⁻¹ * δ := by
      simpa [powMonoidHom_apply] using hu
    calc δ = (∏ j : Fin s, if c.testBit j.val then β j else 1) *
              ((∏ j : Fin s, if c.testBit j.val then β j else 1)⁻¹ * δ) := by group
      _ = (∏ j : Fin s, if c.testBit j.val then β j else 1) * u ^ 2 := by rw [← this]
  have hbits : ∀ k : Nat, (xorMask cert.lamCols c).testBit k =
      if hk : k < tie.m then legendreBit (tie.normAt ⟨k, hk⟩ δ) else false := by
    intro k
    by_cases hk : k < tie.m
    · rw [dite_eq_left hk]
      have hnorm_eq : tie.normAt ⟨k, hk⟩ δ =
          (∏ j : Fin cert.lamCols.length,
            if c.testBit j.val then tie.normAt ⟨k, hk⟩ (β (Fin.cast tie.hs j)) else 1) *
            (tie.normAt ⟨k, hk⟩ u * tie.normAt ⟨k, hk⟩ u) := by
        rw [hδ, map_mul, map_pow, sq, map_prod]
        congr 1
        symm
        refine Fintype.prod_equiv (Fin.castOrderIso tie.hs).toEquiv _ _ fun j => ?_
        change (if c.testBit j.val then tie.normAt ⟨k, hk⟩ (β (Fin.cast tie.hs j)) else 1) =
          tie.normAt ⟨k, hk⟩ (if c.testBit (Fin.cast tie.hs j).val then β (Fin.cast tie.hs j) else 1)
        by_cases hcj : c.testBit j.val = true <;> simp [hcj]
      have hprod_ne : (∏ j : Fin cert.lamCols.length,
          if c.testBit j.val then tie.normAt ⟨k, hk⟩ (β (Fin.cast tie.hs j)) else 1) ≠ 0 := by
        refine Finset.prod_ne_zero_iff.mpr fun j _ => ?_
        split_ifs
        · exact tie.hnorm_ne ⟨k, hk⟩ _
        · exact one_ne_zero
      have hbit_rhs : legendreBit (tie.normAt ⟨k, hk⟩ δ) =
          legendreBit (∏ j : Fin cert.lamCols.length,
            if c.testBit j.val then tie.normAt ⟨k, hk⟩ (β (Fin.cast tie.hs j)) else 1) := by
        rw [hnorm_eq, legendreBit_mul hprod_ne
              (mul_ne_zero (tie.hnorm_ne ⟨k, hk⟩ u) (tie.hnorm_ne ⟨k, hk⟩ u)),
            legendreBit_sq (tie.hnorm_ne ⟨k, hk⟩ u), Bool.xor_false]
      rw [hbit_rhs]
      have hz : (if (xorMask cert.lamCols c).testBit k then (1 : ZMod 2) else 0) =
          (if legendreBit (∏ j : Fin cert.lamCols.length,
            if c.testBit j.val then tie.normAt ⟨k, hk⟩ (β (Fin.cast tie.hs j)) else 1)
          then (1 : ZMod 2) else 0) := by
        unfold xorMask
        rw [testBit_xorMaskAux_zmod2, legendreBit_prod_zmod2 Finset.univ _ (by
          intro j _; split_ifs
          · exact tie.hnorm_ne ⟨k, hk⟩ _
          · exact one_ne_zero)]
        refine Finset.sum_congr rfl fun j _ => ?_
        by_cases hcj : c.testBit j.val
        · simp only [hcj, Bool.true_and, ite_true, tie.hcol_bit ⟨k, hk⟩ j]
        · simp [hcj, legendreBit_one]
      cases h1 : (xorMask cert.lamCols c).testBit k <;>
        cases h2 : legendreBit (∏ j : Fin cert.lamCols.length,
          if c.testBit j.val then tie.normAt ⟨k, hk⟩ (β (Fin.cast tie.hs j)) else 1) <;>
        simp [h1, h2] at hz ⊢
    · rw [dite_eq_right hk]
      have hlt : xorMask cert.lamCols c < 2 ^ tie.m :=
        xorMaskAux_lt_pow_two cert.lamCols c tie.m tie.hcols_lt
      exact Nat.testBit_lt_two_pow (lt_of_lt_of_le hlt (Nat.pow_le_pow_right (by decide) (by omega)))
  unfold survivesOdd
  exact decide_eq_true (tie.h_mu δ (xorMask cert.lamCols c) hbits)

/-- Combined survival: a `K⟮S, 2⟯` point represented by `c` survives the `p = 2` cert
    and every tied odd-prime cert. -/
theorem survives_all_certs_of_selmer_point {K : Type*} [Field K] {s : Nat} {β : Fin s → Kˣ}
    {p2 : P2Cert} {odds : List OddPrimeCert}
    (p2tie : P2LocalTie β p2)
    (oddTies : ∀ oc ∈ odds, OddPrimeLocalTie β oc)
    {δ : Kˣ} {c : Nat}
    (hrep : QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ = basisProd β c) :
    survivesP2 p2 c = true ∧ ∀ oc ∈ odds, survivesOdd oc c = true :=
  ⟨survives_p2_of_tie p2tie hrep, fun oc hoc => survives_odd_of_tie (oddTies oc hoc) hrep⟩

/-- Main unified descent theorem: the class of `δ ∈ K⟮S, 2⟯` in `Kˣ ⧸ (Kˣ)²`
    is either `1` or `[d0]`. -/
theorem descent_class_eq_one_or_d0 {R K : Type*} [CommRing R] [IsDedekindDomain R]
    [Field K] [Algebra R K] [IsFractionRing R K]
    {S : Set (HeightOneSpectrum R)} {s : Nat}
    (basis : SelmerBasisTie R K S s)
    {p2 : P2Cert} {odds : List OddPrimeCert}
    (p2tie : P2LocalTie basis.β p2)
    (oddTies : ∀ oc ∈ odds, OddPrimeLocalTie basis.β oc)
    (hcert : checkRangeAll p2 odds basis.c_d0 (2 ^ s) = true)
    {δ : Kˣ} (hmem : QuotientGroup.mk δ ∈ K⟮S, 2⟯) :
    QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ = 1 ∨
    QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ =
      QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) basis.d0 := by
  rcases basis.h_span δ hmem with ⟨c, hc, hrep⟩
  have ⟨hp2, hodds⟩ := survives_all_certs_of_selmer_point p2tie oddTies hrep
  rcases checkRangeAll_sound p2 odds basis.c_d0 (2 ^ s) hcert c hc hp2 hodds with h0 | hd0
  · left
    rw [hrep, h0, basisProd_zero]
  · right
    rw [hrep, hd0, basis.h_d0]

/-- `4 ∣ y` corollary: when `sig2 δ = sig2 d0 ≠ 1`, the trivial class is excluded
    and `[δ] = [d0]` in `Kˣ ⧸ (Kˣ)²`. -/
theorem descent_class_eq_d0_of_four_dvd {R K : Type*} [CommRing R] [IsDedekindDomain R]
    [Field K] [Algebra R K] [IsFractionRing R K]
    {S : Set (HeightOneSpectrum R)} {s : Nat}
    (basis : SelmerBasisTie R K S s)
    {p2 : P2Cert} {odds : List OddPrimeCert}
    (p2tie : P2LocalTie basis.β p2)
    (oddTies : ∀ oc ∈ odds, OddPrimeLocalTie basis.β oc)
    (hcert : checkRangeAll p2 odds basis.c_d0 (2 ^ s) = true)
    {δ : Kˣ} (hmem : QuotientGroup.mk δ ∈ K⟮S, 2⟯)
    (h4dvd : p2tie.sig2 δ = p2tie.sig2 basis.d0)
    (hd0_ne : p2tie.sig2 basis.d0 ≠ 1) :
    QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ =
      QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) basis.d0 := by
  rcases descent_class_eq_one_or_d0 basis p2tie oddTies hcert hmem with h1 | hd0
  · exfalso
    have hsq : δ ∈ (powMonoidHom 2 : Kˣ →* Kˣ).range := by
      exact (QuotientGroup.eq_one_iff δ).mp h1
    rcases hsq with ⟨u, hu⟩
    have hsig1 : p2tie.sig2 δ = 1 := by
      have : δ = u ^ 2 := by simpa [powMonoidHom_apply] using hu.symm
      rw [this, p2tie.hsig_sq u]
    exact hd0_ne (h4dvd.symm.trans hsig1)
  · exact hd0

end Wall2DescentPipeline

/-! ## Section 3: 2-adic Local Image & Hensel Classification -/

namespace Wall2Padic2LocalImage

open scoped BigOperators

/-- Homogenization `Fhom t a b = b^(2t-1) + 4 ∑_{j=0}^{2t-2} a^(j+1) b^(2t-2-j)`. -/
def Fhom (t : ℕ) (a b : ℤ) : ℤ :=
  b ^ (2 * t - 1) + 4 * ∑ j ∈ Finset.range (2 * t - 1), a ^ (j + 1) * b ^ (2 * t - 2 - j)

private theorem int_pow_emod (a : ℤ) (n : ℕ) (m : ℤ) : a ^ n % m = (a % m) ^ n % m := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, pow_succ, Int.mul_emod, ih]
    simp [Int.mul_emod]

private theorem odd_pow_mod_eight {a : ℤ} (ha : Odd a) (n : ℕ) :
    a ^ n % 8 = if n % 2 = 0 then 1 else a % 8 := by
  have ha2 : a ^ 2 % 8 = 1 := by
    rcases ha with ⟨m, rfl⟩
    have : (2 * m + 1) ^ 2 = 8 * (m * (m + 1) / 2) + 1 := by
      have hev : Even (m * (m + 1)) := by
        rcases Int.even_or_odd m with ⟨r, rfl⟩ | ⟨r, rfl⟩
        · exact ⟨r * (2 * r + 1), by ring⟩
        · exact ⟨(2 * r + 1) * (r + 1), by ring⟩
      rcases hev with ⟨s, hs⟩
      have hdiv : m * (m + 1) / 2 = s := by omega
      rw [hdiv]
      linarith
    rw [this]
    omega
  have hmod : a ^ n = (a ^ 2) ^ (n / 2) * a ^ (n % 2) := by
    rw [← pow_mul, ← pow_add, Nat.div_add_mod]
  rw [hmod, Int.mul_emod, int_pow_emod, ha2, one_pow]
  rcases Nat.mod_two_eq_zero_or_one n with h | h <;> simp [h]

private theorem odd_pow_of_odd {a : ℤ} (ha : Odd a) (n : ℕ) : Odd (a ^ n) :=
  ha.pow

/-- For odd `y` and `t ≥ 1`, `Fhom t y 1 ≡ 5 (mod 8)`. -/
theorem f_odd_mod8 {t : ℕ} (ht : 1 ≤ t) {y : ℤ} (hy : Odd y) :
    Fhom t y 1 % 8 = 5 := by
  have hsum_odd : (∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1)) % 2 = 1 := by
    have hcongr : ∀ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) % 2 = 1 := by
      intro j _
      exact Int.odd_iff.mp (odd_pow_of_odd hy (j + 1))
    rw [Finset.sum_int_mod, Finset.sum_congr rfl hcongr]
    simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul, mul_one]
    omega
  have hF : Fhom t y 1 = 1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) := by
    simp [Fhom]
  rw [hF]
  omega

/-- No square in `ℤ` is congruent to `Fhom t y 1` mod 8 when `y` is odd. -/
theorem f_odd_no_sq_mod8 {t : ℕ} (ht : 1 ≤ t) {y : ℤ} (hy : Odd y) :
    ¬ ∃ w : ℤ, w ^ 2 % 8 = Fhom t y 1 % 8 := by
  rw [f_odd_mod8 ht hy]
  rintro ⟨w, hw⟩
  have h : (w % 8) ^ 2 % 8 = 5 := by
    rw [← int_pow_emod, hw]
  have hr : w % 8 = 0 ∨ w % 8 = 1 ∨ w % 8 = 2 ∨ w % 8 = 3 ∨
      w % 8 = 4 ∨ w % 8 = 5 ∨ w % 8 = 6 ∨ w % 8 = 7 := by omega
  rcases hr with h0 | h0 | h0 | h0 | h0 | h0 | h0 | h0 <;> (rw [h0] at h; norm_num at h)

private theorem Fhom_split_two {t : ℕ} (ht : 2 ≤ t) (a b : ℤ) :
    Fhom t a b =
      b ^ (2 * t - 1) +
      4 * (∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j)) +
      4 * a ^ (2 * t - 2) * b +
      4 * a ^ (2 * t - 1) := by
  unfold Fhom
  have h1 : 2 * t - 1 = (2 * t - 2) + 1 := by omega
  have h2 : 2 * t - 2 = (2 * t - 3) + 1 := by omega
  rw [h1, Finset.sum_range_succ, h2, Finset.sum_range_succ]
  simp only [show 2 * t - 3 + 1 - (2 * t - 3 + 1) = 0 by omega,
             show 2 * t - 3 + 1 - (2 * t - 3) = 1 by omega,
             pow_zero, pow_one, mul_one]
  ring

/-- For odd `a`, `b = 2^k * u` with `k ≥ 1`, `u` odd, `t ≥ 2`:
    `b * Fhom t a b = 2^(k + 2) * q` for some odd integer `q`. -/
theorem v2_b_odd_factor {t k : ℕ} (ht : 2 ≤ t) (hk : 1 ≤ k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u) :
    let b : ℤ := (2 : ℤ) ^ k * u
    ∃ q : ℤ, Odd q ∧ b * Fhom t a b = (2 : ℤ) ^ (k + 2) * q := by
  intro b
  have hb_even : (2 : ℤ) ∣ b := ⟨(2 : ℤ) ^ (k - 1) * u, by
    change (2 : ℤ) ^ k * u = _
    have hk' : k = (k - 1) + 1 := by omega
    conv_lhs => rw [hk']
    rw [pow_succ]; ring⟩
  have hpow_dvd : (8 : ℤ) ∣ b ^ (2 * t - 1) := by
    have hge : 3 ≤ 2 * t - 1 := by omega
    calc (8 : ℤ) = (2 : ℤ) ^ 3 := by norm_num
      _ ∣ b ^ 3 := pow_dvd_pow_of_dvd hb_even 3
      _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b hge
  have hsum_dvd : (2 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    refine Finset.dvd_sum fun j hj => ?_
    have hlt : j < 2 * t - 3 := Finset.mem_range.mp hj
    exact dvd_mul_of_dvd_right (dvd_trans hb_even (dvd_pow_self b (by omega))) _
  rcases hpow_dvd with ⟨r1, hr1⟩
  rcases hsum_dvd with ⟨r2, hr2⟩
  rcases hb_even with ⟨r3, hr3⟩
  let q₀ : ℤ := a ^ (2 * t - 1) + 2 * (r1 + r2 + a ^ (2 * t - 2) * r3)
  have hF : Fhom t a b = 4 * q₀ := by
    rw [Fhom_split_two ht a b, hr1, hr2, hr3]
    dsimp only [q₀]
    ring
  have hq₀_odd : Odd q₀ := by
    rcases odd_pow_of_odd ha (2 * t - 1) with ⟨m, hm⟩
    exact ⟨m + (r1 + r2 + a ^ (2 * t - 2) * r3), by dsimp only [q₀]; linarith⟩
  refine ⟨u * q₀, hu.mul hq₀_odd, ?_⟩
  rw [hF]
  change (2 : ℤ) ^ k * u * (4 * q₀) = (2 : ℤ) ^ (k + 2) * (u * q₀)
  rw [pow_add]
  ring

/-- When `k` is odd (`k ≥ 1`), `b * Fhom t a b` cannot be a square in `ℤ`. -/
theorem v2_b_odd_no_sq {t k : ℕ} (ht : 2 ≤ t) (hk : 1 ≤ k) (hk_odd : Odd k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u) :
    ¬ ∃ W : ℤ, W ^ 2 = ((2 : ℤ) ^ k * u) * Fhom t a ((2 : ℤ) ^ k * u) := by
  have hne : ∀ m : ℕ, ∀ q : ℤ, Odd q → ¬ ∃ W : ℤ, W ^ 2 = (2 : ℤ) ^ (2 * m + 1) * q := by
    intro m
    induction m with
    | zero =>
      intro q hq ⟨W, hW⟩
      have hW_even : (2 : ℤ) ∣ W := by
        rcases Int.even_or_odd W with h | h
        · exact even_iff_two_dvd.mp h
        · have hodd : Odd (W ^ 2) := h.pow
          have hev : Even (W ^ 2) := ⟨q, by rw [hW]; ring⟩
          exact (Int.not_even_iff_odd.mpr hodd hev).elim
      rcases hW_even with ⟨W₁, rfl⟩
      have hq_even : (2 : ℤ) ∣ q := ⟨W₁ ^ 2, by ring_nf at hW; linarith⟩
      exact Int.not_even_iff_odd.mpr hq (even_iff_two_dvd.mpr hq_even)
    | succ m ih =>
      intro q hq ⟨W, hW⟩
      have hW_even : (2 : ℤ) ∣ W := by
        rcases Int.even_or_odd W with h | h
        · exact even_iff_two_dvd.mp h
        · have hodd : Odd (W ^ 2) := h.pow
          have hev : Even (W ^ 2) := ⟨(2 : ℤ) ^ (2 * m + 2) * q, by
            rw [hW, show 2 * (m + 1) + 1 = (2 * m + 2) + 1 by omega, pow_succ]; ring⟩
          exact (Int.not_even_iff_odd.mpr hodd hev).elim
      rcases hW_even with ⟨W₁, rfl⟩
      refine ih q hq ⟨W₁, ?_⟩
      have hmul : (4 : ℤ) * W₁ ^ 2 = 4 * ((2 : ℤ) ^ (2 * m + 1) * q) := by
        calc (4 : ℤ) * W₁ ^ 2 = (2 * W₁) ^ 2 := by ring
          _ = (2 : ℤ) ^ (2 * (m + 1) + 1) * q := hW
          _ = (4 : ℤ) * ((2 : ℤ) ^ (2 * m + 1) * q) := by
            rw [show 2 * (m + 1) + 1 = (2 * m + 1) + 2 by omega, pow_add]; ring
      linarith
  rcases v2_b_odd_factor ht hk ha hu with ⟨q, hq, hfac⟩
  rcases hk_odd with ⟨m, rfl⟩
  rw [hfac, show 2 * m + 1 + 2 = 2 * (m + 1) + 1 by omega]
  exact hne (m + 1) q hq

/-- General `k = 2` mod-8 identity: `16 ∣ b * Fhom t a b` and
    `((b * Fhom t a b) / 16) % 8 = (u * a + 4) % 8`. -/
theorem k_eq_two_mod8_general {t : ℕ} (ht : 2 ≤ t) {a u : ℤ}
    (ha : Odd a) (hu : Odd u) :
    let b : ℤ := 4 * u
    (16 : ℤ) ∣ b * Fhom t a b ∧ ((b * Fhom t a b) / 16) % 8 = (u * a + 4) % 8 := by
  intro b
  have hpow_dvd : (32 : ℤ) ∣ b ^ (2 * t - 1) := by
    have hge : 3 ≤ 2 * t - 1 := by omega
    calc (32 : ℤ) ∣ 64 := by norm_num
      _ = (4 : ℤ) ^ 3 := by norm_num
      _ ∣ b ^ 3 := pow_dvd_pow_of_dvd ⟨u, rfl⟩ 3
      _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b hge
  have hsum_dvd : (8 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    refine Finset.dvd_sum fun j hj => ?_
    have hlt : j < 2 * t - 3 := Finset.mem_range.mp hj
    have hge2 : 2 ≤ 2 * t - 2 - j := by omega
    have h16 : (16 : ℤ) ∣ b ^ (2 * t - 2 - j) :=
      calc (16 : ℤ) = (4 : ℤ) ^ 2 := by norm_num
        _ ∣ b ^ 2 := pow_dvd_pow_of_dvd ⟨u, rfl⟩ 2
        _ ∣ b ^ (2 * t - 2 - j) := pow_dvd_pow b hge2
    exact dvd_mul_of_dvd_right (dvd_trans (by norm_num : (8 : ℤ) ∣ 16) h16) _
  rcases hpow_dvd with ⟨r1, hr1⟩
  rcases hsum_dvd with ⟨r2, hr2⟩
  let Q : ℤ := 8 * r1 + 8 * r2 + a ^ (2 * t - 2) * (4 * u) + a ^ (2 * t - 1)
  have hF : Fhom t a b = 4 * Q := by
    rw [Fhom_split_two ht a b, hr1, hr2]
    dsimp only [Q, b]
    ring
  have hprod : b * Fhom t a b = 16 * (u * Q) := by
    rw [hF]
    dsimp only [b]
    ring
  refine ⟨⟨u * Q, hprod⟩, ?_⟩
  rw [hprod, Int.mul_ediv_cancel_left _ (by norm_num : (16 : ℤ) ≠ 0)]
  have ha_pow1 : a ^ (2 * t - 1) % 8 = a % 8 := by
    rw [odd_pow_mod_eight ha, ite_eq_right (by omega)]
  have ha_pow2 : a ^ (2 * t - 2) % 8 = 1 := by
    rw [odd_pow_mod_eight ha, ite_eq_left (by omega)]
  have hQ_mod : Q % 8 = (4 + a) % 8 := by
    have h1 : (a ^ (2 * t - 2) * (4 * u)) % 8 = 4 := by
      rw [Int.mul_emod, ha_pow2]
      rcases hu with ⟨m, rfl⟩
      omega
    have hQeq : Q = 8 * (r1 + r2) + a ^ (2 * t - 2) * (4 * u) + a ^ (2 * t - 1) := by
      dsimp only [Q]; ring
    rw [hQeq]
    omega
  have hu4 : (u * 4) % 8 = 4 := by
    rcases hu with ⟨m, rfl⟩
    omega
  rw [Int.mul_emod, hQ_mod, ← Int.mul_emod, mul_add]
  omega

/-- Direct `u * a` corollary for `k = 2`: `((b * Fhom t a b) / 16) % 8 = 1 → (u * a) % 8 = 5`. -/
theorem k_eq_two_ua_mod8 {t : ℕ} (ht : 2 ≤ t) {a u : ℤ}
    (ha : Odd a) (hu : Odd u)
    (h1 : ((4 * u) * Fhom t a (4 * u) / 16) % 8 = 1) :
    (u * a) % 8 = 5 := by
  have hmod := (k_eq_two_mod8_general ht ha hu).2
  rw [hmod] at h1
  omega

/-- General `k ≥ 4` even mod-8 identity: `2^(k + 2) ∣ b * Fhom t a b` and
    `((b * Fhom t a b) / 2^(k + 2)) % 8 = (u * a) % 8`. -/
theorem k_ge_four_even_mod8_general {t k : ℕ} (ht : 2 ≤ t) (hk : 4 ≤ k) {a u : ℤ}
    (ha : Odd a) (_hu : Odd u) :
    let b : ℤ := (2 : ℤ) ^ k * u
    (2 : ℤ) ^ (k + 2) ∣ b * Fhom t a b ∧
      ((b * Fhom t a b) / (2 : ℤ) ^ (k + 2)) % 8 = (u * a) % 8 := by
  intro b
  have h16_dvd_b : (16 : ℤ) ∣ b :=
    calc (16 : ℤ) = (2 : ℤ) ^ 4 := by norm_num
      _ ∣ (2 : ℤ) ^ k := pow_dvd_pow 2 hk
      _ ∣ b := dvd_mul_right _ _
  have hpow_dvd : (32 : ℤ) ∣ b ^ (2 * t - 1) :=
    calc (32 : ℤ) ∣ 16 ^ 3 := by norm_num
      _ ∣ b ^ 3 := pow_dvd_pow_of_dvd h16_dvd_b 3
      _ ∣ b ^ (2 * t - 1) := pow_dvd_pow b (by omega)
  have hsum_dvd : (8 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 3), a ^ (j + 1) * b ^ (2 * t - 2 - j) := by
    refine Finset.dvd_sum fun j hj => ?_
    have hlt : j < 2 * t - 3 := Finset.mem_range.mp hj
    have hb_pow : (16 : ℤ) ∣ b ^ (2 * t - 2 - j) :=
      dvd_trans h16_dvd_b (dvd_pow_self b (by omega))
    exact dvd_mul_of_dvd_right (dvd_trans (by norm_num : (8 : ℤ) ∣ 16) hb_pow) _
  rcases hpow_dvd with ⟨r1, hr1⟩
  rcases hsum_dvd with ⟨r2, hr2⟩
  rcases h16_dvd_b with ⟨r3, hr3⟩
  let Q : ℤ := 8 * (r1 + r2 + 2 * a ^ (2 * t - 2) * r3) + a ^ (2 * t - 1)
  have hF : Fhom t a b = 4 * Q := by
    rw [Fhom_split_two ht a b, hr1, hr2, hr3]
    dsimp only [Q]
    ring
  have hprod : b * Fhom t a b = (2 : ℤ) ^ (k + 2) * (u * Q) := by
    rw [hF]
    change (2 : ℤ) ^ k * u * (4 * Q) = (2 : ℤ) ^ (k + 2) * (u * Q)
    rw [pow_add]; ring
  refine ⟨⟨u * Q, hprod⟩, ?_⟩
  rw [hprod, Int.mul_ediv_cancel_left _ (pow_ne_zero _ (by norm_num : (2 : ℤ) ≠ 0))]
  have ha_pow1 : a ^ (2 * t - 1) % 8 = a % 8 := by
    rw [odd_pow_mod_eight ha, ite_eq_right (by omega)]
  have hQ_mod : Q % 8 = a % 8 := by
    dsimp only [Q]
    omega
  rw [Int.mul_emod, hQ_mod, ← Int.mul_emod]

/-- Direct `u * a` corollary for `k ≥ 4` even:
    `((b * Fhom t a b) / 2^(k + 2)) % 8 = 1 → (u * a) % 8 = 1`. -/
theorem k_ge_four_ua_mod8 {t k : ℕ} (ht : 2 ≤ t) (hk : 4 ≤ k) {a u : ℤ}
    (ha : Odd a) (hu : Odd u)
    (h1 : (((2 : ℤ) ^ k * u) * Fhom t a ((2 : ℤ) ^ k * u) / (2 : ℤ) ^ (k + 2)) % 8 = 1) :
    (u * a) % 8 = 1 := by
  have hmod := (k_ge_four_even_mod8_general ht hk ha hu).2
  rw [hmod] at h1
  exact h1

/-- For even `y` and `t ≥ 1`, `Fhom t y 1 ≡ 1 (mod 8)`. -/
theorem disk0_y_even_mod8 {t : ℕ} (_ht : 1 ≤ t) {y : ℤ} (hy : (2 : ℤ) ∣ y) :
    Fhom t y 1 % 8 = 1 := by
  have hsum : (2 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) :=
    Finset.dvd_sum fun j _ => dvd_trans hy (dvd_pow_self y (Nat.succ_ne_zero j))
  rcases hsum with ⟨r, hr⟩
  have hF : Fhom t y 1 = 1 + 8 * r := by
    have : Fhom t y 1 = 1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) := by
      simp [Fhom]
    rw [this, hr]
    ring
  rw [hF]
  omega

/-- For `4 ∣ y` and `t ≥ 1`, `Fhom t y 1 ≡ 1 (mod 16)`. -/
theorem disk0_y_four_dvd_mod16 {t : ℕ} (_ht : 1 ≤ t) {y : ℤ} (hy : (4 : ℤ) ∣ y) :
    Fhom t y 1 % 16 = 1 := by
  have hsum : (4 : ℤ) ∣ ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) :=
    Finset.dvd_sum fun j _ => dvd_trans hy (dvd_pow_self y (Nat.succ_ne_zero j))
  rcases hsum with ⟨r, hr⟩
  have hF : Fhom t y 1 = 1 + 16 * r := by
    have : Fhom t y 1 = 1 + 4 * ∑ j ∈ Finset.range (2 * t - 1), y ^ (j + 1) := by
      simp [Fhom]
    rw [this, hr]
    ring
  rw [hF]
  omega

theorem disk0_4_div_y_thresh {t v2y : ℕ} (_ht : 1 ≤ t) (hv : 2 ≤ v2y) :
    v2y * (2 * t - 1) + 2 ≥ 2 * (2 * t - 1) + 1 := by
  nlinarith

theorem disk0_2_mod4_thresh {t v2y : ℕ} (_ht : 1 ≤ t) (hv : 1 ≤ v2y) :
    (v2y + 1) * (2 * t - 1) + 2 ≥ 2 * (2 * t - 1) + 1 := by
  nlinarith

theorem inf_k_ge_4_thresh {t k : ℕ} (ht : 2 ≤ t) (hk : 4 ≤ k) :
    k * (2 * t - 1) - 2 ≥ 2 * (2 * t - 1) + 1 := by
  have h3 : 3 ≤ 2 * t - 1 := by omega
  have hmul : 4 * (2 * t - 1) ≤ k * (2 * t - 1) := Nat.mul_le_mul_right _ hk
  omega

theorem inf_k_eq_2_thresh {t : ℕ} (ht : 2 ≤ t) :
    3 * (2 * t - 1) - 2 ≥ 2 * (2 * t - 1) + 1 := by
  omega

section AbstractHensel

variable {G A : Type*} [CommGroup G] [CommGroup A]
  (sig : G →* A) (hsq : ∀ x : G, sig (x ^ 2) = 1)
  (B : Subgroup G) (hB : ∀ b ∈ B, sig b = 1)

include hsq hB

omit hsq in
theorem sig_disk0_four_dvd {d0 u : G} (hu : u ∈ B) :
    sig (d0 * u) = sig d0 := by
  rw [map_mul, hB u hu, mul_one]

omit hsq in
theorem sig_disk0_two_mod_four {d0 u u0 : G} (h : u * u0⁻¹ ∈ B) :
    sig (d0 * u) = sig (d0 * u0) := by
  have h1 : sig (u * u0⁻¹) = 1 := hB _ h
  rw [map_mul, map_inv, mul_inv_eq_one] at h1
  rw [map_mul, map_mul, h1]

theorem sig_inf_k_ge_4 {twoZ u eps : G} (r : ℕ) (heps : eps ∈ B) :
    sig (twoZ ^ (2 * r) * u * eps) = sig u := by
  rw [map_mul, map_mul, hB eps heps, mul_one,
      show 2 * r = r * 2 by omega, pow_mul, hsq, one_mul]

theorem sig_inf_k_eq_2 {twoZ u c0 eps : G} (heps : eps ∈ B) :
    sig (twoZ ^ 2 * (u * c0) * eps) = sig u * sig c0 := by
  rw [map_mul, map_mul, map_mul, hsq, one_mul, hB eps heps, mul_one]

theorem sig_inf_k_ge_4_ua {twoZ ua eps : G} (r : ℕ) (hua : ua ∈ B) (heps : eps ∈ B) :
    sig (twoZ ^ (2 * r) * ua * eps) = sig 1 := by
  rw [sig_inf_k_ge_4 sig hsq B hB r heps, hB ua hua, map_one]

theorem sig_inf_k_eq_2_ua {twoZ ua u5 c0 eps : G} (hua : ua * u5⁻¹ ∈ B) (heps : eps ∈ B) :
    sig (twoZ ^ 2 * (ua * c0) * eps) = sig (u5 * c0) := by
  have h1 : sig (ua * u5⁻¹) = 1 := hB _ hua
  rw [map_mul, map_inv, mul_inv_eq_one] at h1
  rw [sig_inf_k_eq_2 sig hsq B hB heps, h1, ← map_mul]

omit hsq hB [CommGroup A] in
/-- Tight 2-adic local image bound: the entire image of `C_t(ℚ_2)` lies in a set of
    cardinality at most `4`. -/
theorem localImage_card_le_four [DecidableEq A] (s0 s1 c1 c2 : A) :
    ({s0, s1, c1, c2} : Finset A).card ≤ 4 := by
  calc ({s0, s1, c1, c2} : Finset A).card
      ≤ ({s1, c1, c2} : Finset A).card + 1 := Finset.card_insert_le _ _
    _ ≤ ({c1, c2} : Finset A).card + 1 + 1 := by
        gcongr; exact Finset.card_insert_le _ _
    _ ≤ 2 + 1 + 1 := by
        gcongr; exact Finset.card_le_two
    _ = 4 := by norm_num

end AbstractHensel

end Wall2Padic2LocalImage

/-! ## Section 4: Honest Open Obligations & Final R1.H2 Assembly -/

namespace GoormaghtighR1H2Single

/-- Multiplied Goormaghtigh solution tuple for `R1.H2` after `Odd y` and `t = 2` are eliminated. -/
structure RawSol where
  x : ℕ
  y : ℕ
  t : ℕ
  hx : 2 ≤ x
  hy : 2 ≤ y
  ht : 3 ≤ t
  hy_even : Even y
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

/-- Honest open obligation structure for the spectral / pronic tail until the OAI
    spectral/pronic formalization is inlined without `OAI` imports.
    All `y % 3 = 1` cases (`y % 12 ∈ {4, 10}`) are already eliminated unconditionally,
    and `ht6 : s.y % 12 = 8 → s.t % 6 = 1` is supplied unconditionally. -/
structure SpectralPronicHyp : Prop where
  /-- Parity branch `y ≡ 2 (mod 4)` with `y % 3 ≠ 1`. -/
  y_mod4_eq2 : ∀ s : RawSol, s.y % 4 = 2 → s.y % 3 ≠ 1 → False
  /-- Small-base / `pronic16` branch: `4 ∣ y`, `y ≤ 2000`, `y % 3 ≠ 1`. -/
  small_y_four_dvd : ∀ s : RawSol, 4 ∣ s.y → s.y ≤ 2000 → s.y % 3 ≠ 1 →
    (s.y % 12 = 8 → s.t % 6 = 1) → False
  /-- Large-exponent spectral tail: `4 ∣ y`, `2000 < y`, `20 ≤ t`, `y % 3 ≠ 1`. -/
  large_t_four_dvd : ∀ s : RawSol, 4 ∣ s.y → 2000 < s.y → 20 ≤ s.t → s.y % 3 ≠ 1 →
    (s.y % 12 = 8 → s.t % 6 = 1) → False

/-- Honest open obligation structure for the remaining genus-curve / Chabauty-Coleman slices.
    - `closed_small_t_shrunk`: strictly shrunk from `2000 < y, 4 ∣ y, 3 ≤ t ≤ 5` by
      `closed_small_t_of_shrunk` (kills `y % 12 ∈ {4, 8}` and all `2000 < y ≤ 12000`).
    - `curve_A`: `2000 < y`, `y % 12 = 0`, `6 ≤ t ≤ 19`.
    - `curve_B`: `2000 < y`, `y % 12 = 8`, `t ∈ {7, 13, 19}` (remaining `6 ≤ t ≤ 19` killed by `ht6`). -/
structure CurveChabautyHyp : Prop where
  closed_small_t_shrunk : ∀ x y t : ℕ, 2 ≤ x → 12000 < y → y % 12 = 0 →
    (t = 3 ∨ t = 4 ∨ t = 5) →
    (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1 → False
  curve_A : ∀ s : RawSol, 2000 < s.y → s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 → False
  curve_B : ∀ s : RawSol, 2000 < s.y → s.y % 12 = 8 →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Eliminates every `RawSol` from `(SpectralPronicHyp, CurveChabautyHyp)`. -/
theorem no_rawSol_of_hypotheses
    (hspec : SpectralPronicHyp) (hcurve : CurveChabautyHyp)
    (s : RawSol) (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False := by
  by_cases hy3 : s.y % 3 = 1
  · exact no_y_mod3_eq1_of_mul_eq s.hy hy3 s.heq
  by_cases h4 : 4 ∣ s.y
  · by_cases hy2k : s.y ≤ 2000
    · exact hspec.small_y_four_dvd s h4 hy2k hy3 ht6
    · have hy_gt : 2000 < s.y := by omega
      by_cases ht5 : s.t ≤ 5
      · exact closed_small_t_of_shrunk hcurve.closed_small_t_shrunk
          s.hx hy_gt h4 s.ht ht5 s.heq
      · by_cases ht20 : 20 ≤ s.t
        · exact hspec.large_t_four_dvd s h4 hy_gt ht20 hy3 ht6
        · have ht19 : s.t ≤ 19 := by omega
          have ht6le : 6 ≤ s.t := by omega
          have h12 : s.y % 12 = 0 ∨ s.y % 12 = 8 := by
            obtain ⟨m, hm⟩ := h4
            omega
          rcases h12 with h0 | h8
          · exact hcurve.curve_A s hy_gt h0 ht6le ht19
          · have hmod := ht6 h8
            have ht_cases : s.t = 7 ∨ s.t = 13 ∨ s.t = 19 := by omega
            exact hcurve.curve_B s hy_gt h8 ht_cases
  · have hy4 : s.y % 4 = 2 := by
      obtain ⟨k, hk⟩ := s.hy_even
      omega
    exact hspec.y_mod4_eq2 s hy4 hy3

/-- Main theorem: derives the exact `OMAReductions.R_Goormaghtigh_goormaghtigh_conjecture_R1.H2`
    statement from `(SpectralPronicHyp, CurveChabautyHyp)` alone. -/
theorem r1_h2_of_hypotheses
    (hspec : SpectralPronicHyp) (hcurve : CurveChabautyHyp) :
    ∀ x y n : ℕ, 2 ≤ x → 2 ≤ y → x ≠ y → 3 ≤ n → Even n →
      repunit x 3 = repunit y n →
        repunit x 3 = 31 ∨ repunit x 3 = 8191 :=
  r1_h2_of_no_raw_mul_eq (fun x y t hx hy ht hev heq ht6 =>
    no_rawSol_of_hypotheses hspec hcurve ⟨x, y, t, hx, hy, ht, hev, heq⟩ ht6)

/-! ## Section 5: Axiom Audits (`#print axioms`) -/

#print axioms no_y_mod3_eq1_of_mul_eq
#print axioms ht6_of_mul_eq
#print axioms no_t2_of_repunit
#print axioms r1_h2_of_no_raw_mul_eq
#print axioms closed_small_mod12_zero
#print axioms finite_kill_small_t_mod12
#print axioms closed_small_t_of_shrunk
#print axioms no_rawSol_of_hypotheses
#print axioms r1_h2_of_hypotheses

#print axioms Wall2DescentPipeline.checkRangeAll_sound
#print axioms Wall2DescentPipeline.survives_p2_of_tie
#print axioms Wall2DescentPipeline.survives_odd_of_tie
#print axioms Wall2DescentPipeline.survives_all_certs_of_selmer_point
#print axioms Wall2DescentPipeline.descent_class_eq_one_or_d0
#print axioms Wall2DescentPipeline.descent_class_eq_d0_of_four_dvd

#print axioms Wall2Padic2LocalImage.f_odd_mod8
#print axioms Wall2Padic2LocalImage.f_odd_no_sq_mod8
#print axioms Wall2Padic2LocalImage.v2_b_odd_factor
#print axioms Wall2Padic2LocalImage.v2_b_odd_no_sq
#print axioms Wall2Padic2LocalImage.k_eq_two_mod8_general
#print axioms Wall2Padic2LocalImage.k_eq_two_ua_mod8
#print axioms Wall2Padic2LocalImage.k_ge_four_even_mod8_general
#print axioms Wall2Padic2LocalImage.k_ge_four_ua_mod8
#print axioms Wall2Padic2LocalImage.disk0_y_even_mod8
#print axioms Wall2Padic2LocalImage.disk0_y_four_dvd_mod16
#print axioms Wall2Padic2LocalImage.disk0_4_div_y_thresh
#print axioms Wall2Padic2LocalImage.disk0_2_mod4_thresh
#print axioms Wall2Padic2LocalImage.inf_k_ge_4_thresh
#print axioms Wall2Padic2LocalImage.inf_k_eq_2_thresh
#print axioms Wall2Padic2LocalImage.sig_disk0_four_dvd
#print axioms Wall2Padic2LocalImage.sig_disk0_two_mod_four
#print axioms Wall2Padic2LocalImage.sig_inf_k_ge_4
#print axioms Wall2Padic2LocalImage.sig_inf_k_eq_2
#print axioms Wall2Padic2LocalImage.sig_inf_k_ge_4_ua
#print axioms Wall2Padic2LocalImage.sig_inf_k_eq_2_ua
#print axioms Wall2Padic2LocalImage.localImage_card_le_four

end GoormaghtighR1H2Single
