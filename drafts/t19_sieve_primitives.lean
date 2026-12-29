-- Standalone Mathlib-only modular kill primitives for Goormaghtigh t = 19:
--   (y - 1) * (x^2 + x + 1) = y^38 - 1   (equivalently x^2 + x + 1 = repunit y 38 for y > 1)
-- Mirrors the zero-native_decide primitives of h2_t20_t21_finite.lean and adds
-- a fast Nat-based discriminant/QR filter proved via `decide +kernel` for wheel
-- and witness primes p in {5, 7, 11, 13, 17, 19, 23, 89}.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

namespace T19SievePrimitives

/-! ### Core repunit and modular-kill primitives (mirroring `h2_t20_t21_finite.lean`) -/

def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

theorem kill_mod_residue {n p x y r : ℕ} (hy : (y : ZMod p) = r)
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (r : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False := by
  apply hc (x : ZMod p)
  have h' := congrArg (fun m : ℕ => (m : ZMod p)) h
  simp only [repunit, Nat.cast_add, Nat.cast_pow, Nat.cast_one,
    Nat.cast_sum, hy] at h'
  exact h'

theorem kill_mod {n p x y : ℕ}
    (hc : ∀ a : ZMod p, a ^ 2 + a + 1
      ≠ ∑ i ∈ Finset.range n, (y : ZMod p) ^ i)
    (h : x ^ 2 + x + 1 = repunit y n) : False :=
  kill_mod_residue rfl hc h

theorem cast_eq_of_mod {p y r : ℕ} (hr : r < p) (h : y % p = r) :
    (y : ZMod p) = r := by
  rw [ZMod.natCast_eq_natCast_iff]
  show y % p = r % p
  rw [Nat.mod_eq_of_lt hr]
  exact h

/-! ### Exact algebraic bridge for `t = 19` (`n = 38`) -/

theorem repunit_mul_pred (y n : ℕ) :
    (y - 1) * repunit y n = y ^ n - 1 := by
  induction n with
  | zero => simp [repunit]
  | succ k ih =>
    simp only [repunit, Finset.sum_range_succ, mul_add]
    change (y - 1) * repunit y k + (y - 1) * y ^ k = y ^ (k + 1) - 1
    rw [ih]
    cases y with
    | zero => cases k <;> simp
    | succ m =>
      have h1 : 1 ≤ (m + 1) ^ k := Nat.one_le_pow k (m + 1) (Nat.succ_pos m)
      have h2 : (m + 1) ^ (k + 1) = (m + 1) ^ k + m * (m + 1) ^ k := by
        rw [pow_succ]; ring
      rw [Nat.add_sub_cancel, h2]
      omega

theorem eq_repunit_of_mul_eq {x y n : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ n - 1) :
    x ^ 2 + x + 1 = repunit y n := by
  have hmul : (y - 1) * (x ^ 2 + x + 1) = (y - 1) * repunit y n := by
    rw [h, repunit_mul_pred]
  exact Nat.eq_of_mul_eq_mul_left (by omega : 0 < y - 1) hmul

theorem eq_repunit38_of_mul_eq {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    x ^ 2 + x + 1 = repunit y 38 :=
  eq_repunit_of_mul_eq hy h

theorem four_mul_repunit_eq_sq_add_three {x y n : ℕ}
    (h : x ^ 2 + x + 1 = repunit y n) :
    4 * repunit y n = (2 * x + 1) ^ 2 + 3 := by
  rw [← h]; ring

theorem four_mul_repunit_mod_eq_sq_add_three {p x y n : ℕ}
    (h : x ^ 2 + x + 1 = repunit y n) :
    (4 * repunit y n : ZMod p) = (2 * (x : ZMod p) + 1) ^ 2 + 3 := by
  have h' := congrArg (fun m : ℕ => (m : ZMod p)) (four_mul_repunit_eq_sq_add_three h)
  simpa [Nat.cast_mul, Nat.cast_add, Nat.cast_pow, Nat.cast_one] using h'

theorem four_mul_repunit38_mod_of_mul_eq {p x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    (4 * repunit y 38 : ZMod p) = (2 * (x : ZMod p) + 1) ^ 2 + 3 :=
  four_mul_repunit_mod_eq_sq_add_three (eq_repunit38_of_mul_eq hy h)

/-! ### Fast pure-`ℕ` modular QR checker for `decide +kernel` -/

def repunitModAux (r p acc cur : ℕ) : ℕ → ℕ
  | 0 => acc
  | k + 1 => repunitModAux r p ((acc + cur) % p) ((cur * r) % p) k

theorem repunitModAux_cast (r p acc cur k : ℕ) :
    ((repunitModAux r p acc cur k : ℕ) : ZMod p) =
      (acc : ZMod p) + (cur : ZMod p) * ∑ i ∈ Finset.range k, (r : ZMod p) ^ i := by
  induction k generalizing acc cur with
  | zero => simp [repunitModAux]
  | succ m ih =>
    simp only [repunitModAux, ih, Finset.sum_range_succ', pow_zero, ZMod.natCast_mod,
      Nat.cast_add, Nat.cast_mul, pow_succ', mul_add, Finset.mul_sum, mul_one]
    have hsum : ∑ i ∈ Finset.range m, (cur : ZMod p) * (r : ZMod p) * (r : ZMod p) ^ i =
        ∑ i ∈ Finset.range m, (cur : ZMod p) * ((r : ZMod p) * (r : ZMod p) ^ i) :=
      Finset.sum_congr rfl fun _ _ => by ring
    rw [hsum]
    ring

def repunitMod (r n p : ℕ) : ℕ :=
  repunitModAux (r % p) p 0 (1 % p) n

theorem repunitMod_cast (r n p : ℕ) :
    ((repunitMod r n p : ℕ) : ZMod p) = ∑ i ∈ Finset.range n, (r : ZMod p) ^ i := by
  simp [repunitMod, repunitModAux_cast, ZMod.natCast_mod]

theorem repunitMod_eq_repunit_mod {y n p : ℕ} (hp : 0 < p) :
    repunitMod (y % p) n p = repunit y n % p := by
  have hcast : ((repunitMod (y % p) n p : ℕ) : ZMod p) = ((repunit y n : ℕ) : ZMod p) := by
    rw [repunitMod_cast]
    simp [repunit, Nat.cast_sum, Nat.cast_pow, ZMod.natCast_mod]
  have hmod := (ZMod.natCast_eq_natCast_iff (repunitMod (y % p) n p) (repunit y n) p).mp hcast
  have hlt : repunitMod (y % p) n p < p := by
    have haux : ∀ acc cur k, acc < p → repunitModAux ((y % p) % p) p acc cur k < p := by
      intro acc cur k hacc
      induction k generalizing acc cur with
      | zero => exact hacc
      | succ m ih => exact ih _ _ (Nat.mod_lt _ hp)
    exact haux 0 (1 % p) n hp
  change repunitMod (y % p) n p % p = repunit y n % p at hmod
  rwa [Nat.mod_eq_of_lt hlt] at hmod

/-- Discriminant `4 * R_n(r) - 3 (mod p)`, written without subtraction as
`(4 * R_n(r) + 3 * (p - 1)) % p`. -/
def discMod (p n r : ℕ) : ℕ :=
  (4 * repunitMod r n p + 3 * (p - 1)) % p

theorem discMod_cast {p n r : ℕ} (hp : 0 < p) :
    ((discMod p n r : ℕ) : ZMod p) =
      4 * ∑ i ∈ Finset.range n, (r : ZMod p) ^ i - 3 := by
  unfold discMod
  have h3p : ((3 * (p - 1) : ℕ) : ZMod p) = -3 := by
    have h1 : (p - 1) + 1 = p := Nat.sub_add_cancel hp
    have h2 : ((p - 1 : ℕ) : ZMod p) = -1 := by
      have hc := congrArg (fun m : ℕ => (m : ZMod p)) h1
      simp only [Nat.cast_add, Nat.cast_one, ZMod.natCast_self] at hc
      exact eq_neg_of_add_eq_zero_left hc
    rw [Nat.cast_mul, h2]
    ring
  simp only [ZMod.natCast_mod, Nat.cast_add, Nat.cast_mul, repunitMod_cast, h3p]
  ring

def isQuadResBool (p d : ℕ) : Bool :=
  (List.range (p / 2 + 1)).any (fun a => (a * a) % p == d % p)

def allowedResidueBool (p n r : ℕ) : Bool :=
  isQuadResBool p (discMod p n r)

theorem allowedResidueBool_eq_true_of_eq {p n x y : ℕ} (hp : 0 < p)
    (h : x ^ 2 + x + 1 = repunit y n) :
    allowedResidueBool p n (y % p) = true := by
  unfold allowedResidueBool isQuadResBool
  rw [List.any_eq_true]
  let u := (2 * x + 1) % p
  have hu : u < p := Nat.mod_lt _ hp
  let a := if u ≤ p / 2 then u else p - u
  refine ⟨a, List.mem_range.mpr (by dsimp only [a]; split_ifs <;> omega), ?_⟩
  rw [beq_iff_eq]
  have ha_sq : ((a * a : ℕ) : ZMod p) = ((2 * x + 1) ^ 2 : ZMod p) := by
    have hu_cast : (u : ZMod p) = (2 * x + 1 : ZMod p) := by
      simp [u, ZMod.natCast_mod]
    by_cases hle : u ≤ p / 2
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul, hu_cast]; ring
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul]
      have hsub : ((p - u : ℕ) : ZMod p) = -(u : ZMod p) := by
        rw [Nat.cast_sub (le_of_lt hu), ZMod.natCast_self, zero_sub]
      rw [hsub, hu_cast]; ring
  have hdisc_cast : ((discMod p n (y % p) : ℕ) : ZMod p) = ((2 * x + 1) ^ 2 : ZMod p) := by
    rw [discMod_cast hp]
    have h4 := four_mul_repunit_mod_eq_sq_add_three (p := p) h
    simp only [repunit, Nat.cast_sum, Nat.cast_pow, ZMod.natCast_mod] at h4 ⊢
    rw [h4]
    ring
  have heq_cast : ((a * a : ℕ) : ZMod p) = ((discMod p n (y % p) : ℕ) : ZMod p) :=
    ha_sq.trans hdisc_cast.symm
  exact (ZMod.natCast_eq_natCast_iff (a * a) (discMod p n (y % p)) p).mp heq_cast

/-- Generic prime kill helper: if `allowedResidueBool p n (y % p) = false`, no `x` satisfies
`x ^ 2 + x + 1 = repunit y n`. -/
theorem kill_by_prime {p n x y : ℕ} (hp : 0 < p)
    (hk : allowedResidueBool p n (y % p) = false)
    (h : x ^ 2 + x + 1 = repunit y n) : False := by
  have ht := allowedResidueBool_eq_true_of_eq hp h
  rw [hk] at ht
  exact Bool.false_ne_true ht

theorem kill_by_prime_of_mul_eq {p x y : ℕ} (hp : 0 < p) (hy : 1 < y)
    (hk : allowedResidueBool p 38 (y % p) = false)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False :=
  kill_by_prime hp hk (eq_repunit38_of_mul_eq hy h)

/-- Generic residue-set restriction lemma from a single `decide +kernel` filter equality. -/
theorem mem_allowed_of_filter {p n x y : ℕ} {allowed : List ℕ} (hp : 0 < p)
    (hfilt : (List.range p).filter (allowedResidueBool p n) = allowed)
    (h : x ^ 2 + x + 1 = repunit y n) :
    y % p ∈ allowed := by
  rw [← hfilt, List.mem_filter]
  exact ⟨List.mem_range.mpr (Nat.mod_lt y hp), allowedResidueBool_eq_true_of_eq hp h⟩

theorem mem_allowed_of_mul_eq {p x y : ℕ} {allowed : List ℕ} (hp : 0 < p) (hy : 1 < y)
    (hfilt : (List.range p).filter (allowedResidueBool p 38) = allowed)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % p ∈ allowed :=
  mem_allowed_of_filter hp hfilt (eq_repunit38_of_mul_eq hy h)

/-! ### Exact `mod 3` exclusion and Branch A / Branch B base wrappers -/

theorem mod3_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 3 ∈ [0, 2] :=
  mem_allowed_of_mul_eq (p := 3) (by norm_num) hy (by decide +kernel) h

theorem no_y_mod3_eq1_of_mul_eq {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 3 ≠ 1 := by
  intro h3
  have hm := mod3_allowed_t19 hy h
  rw [h3] at hm
  exact absurd hm (by decide +kernel)

/-- Branch A base congruence wrapper: `y % 12 = 0` implies `y % 3 = 0` (hence `y % 3 ≠ 1`). -/
theorem branchA_base_congr {x y : ℕ} (hy : 1 < y)
    (h12 : y % 12 = 0)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 12 = 0 ∧ y % 3 ≠ 1 :=
  ⟨h12, no_y_mod3_eq1_of_mul_eq hy h⟩

/-- Branch B base congruence wrapper: `y % 36 = 20` implies `y % 3 = 2` (hence `y % 3 ≠ 1`). -/
theorem branchB_base_congr {x y : ℕ} (hy : 1 < y)
    (h36 : y % 36 = 20)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 36 = 20 ∧ y % 3 ≠ 1 :=
  ⟨h36, no_y_mod3_eq1_of_mul_eq hy h⟩

/-! ### All 6 wheel primes for `t = 19` (`p ∈ {5, 7, 11, 13, 17, 19}`),
    matching `drafts/t19_qr_sieve.cpp`: counts `3/5, 5/7, 7/11, 7/13, 10/17, 10/19` -/

theorem mod5_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 5 ∈ [0, 1, 2] :=
  mem_allowed_of_mul_eq (p := 5) (by norm_num) hy (by decide +kernel) h

theorem mod7_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 7 ∈ [0, 1, 2, 5, 6] :=
  mem_allowed_of_mul_eq (p := 7) (by norm_num) hy (by decide +kernel) h

theorem mod11_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 11 ∈ [0, 2, 3, 4, 5, 8, 9] :=
  mem_allowed_of_mul_eq (p := 11) (by norm_num) hy (by decide +kernel) h

theorem mod13_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 13 ∈ [0, 2, 3, 4, 6, 7, 12] :=
  mem_allowed_of_mul_eq (p := 13) (by norm_num) hy (by decide +kernel) h

theorem mod17_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 17 ∈ [0, 1, 3, 4, 5, 7, 12, 13, 14, 15] :=
  mem_allowed_of_mul_eq (p := 17) (by norm_num) hy (by decide +kernel) h

theorem mod19_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 19 ∈ [0, 1, 2, 4, 6, 11, 12, 14, 15, 18] :=
  mem_allowed_of_mul_eq (p := 19) (by norm_num) hy (by decide +kernel) h

theorem wheel_counts_t19 :
    ([0, 1, 2].length,
     [0, 1, 2, 5, 6].length,
     [0, 2, 3, 4, 5, 8, 9].length,
     [0, 2, 3, 4, 6, 7, 12].length,
     [0, 1, 3, 4, 5, 7, 12, 13, 14, 15].length,
     [0, 1, 2, 4, 6, 11, 12, 14, 15, 18].length) =
    (3, 5, 7, 7, 10, 10) := by decide +kernel

/-- Combined wheel residue condition for all 6 wheel primes (`W = 5*7*11*13*17*19 = 1616615`,
with base `12` giving `19399380` or base `36` giving `58198140`; `73500` surviving residues). -/
theorem wheel6_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 5 ∈ [0, 1, 2] ∧
    y % 7 ∈ [0, 1, 2, 5, 6] ∧
    y % 11 ∈ [0, 2, 3, 4, 5, 8, 9] ∧
    y % 13 ∈ [0, 2, 3, 4, 6, 7, 12] ∧
    y % 17 ∈ [0, 1, 3, 4, 5, 7, 12, 13, 14, 15] ∧
    y % 19 ∈ [0, 1, 2, 4, 6, 11, 12, 14, 15, 18] :=
  ⟨mod5_allowed_t19 hy h,
   mod7_allowed_t19 hy h,
   mod11_allowed_t19 hy h,
   mod13_allowed_t19 hy h,
   mod17_allowed_t19 hy h,
   mod19_allowed_t19 hy h⟩

/-! ### Additional witness/filter primes `p = 23` (`12/23`) and `p = 89` (`35/89`),
    matching the first merged pair table `(23, 89)` in `drafts/t19_qr_sieve.cpp` -/

theorem mod23_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 23 ∈ [0, 2, 4, 7, 9, 10, 11, 14, 16, 17, 19, 20] :=
  mem_allowed_of_mul_eq (p := 23) (by norm_num) hy (by decide +kernel) h

theorem mod89_allowed_t19 {x y : ℕ} (hy : 1 < y)
    (h : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 89 ∈ [0, 2, 3, 5, 9, 10, 12, 15, 16, 19, 24, 25, 27, 28, 30, 32, 35, 36,
              39, 49, 52, 54, 57, 60, 61, 62, 63, 64, 71, 74, 75, 76, 77, 80, 81] :=
  mem_allowed_of_mul_eq (p := 89) (by norm_num) hy (by decide +kernel) h

end T19SievePrimitives
