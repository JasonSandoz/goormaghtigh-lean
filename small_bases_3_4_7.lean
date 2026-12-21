import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Prime.Int
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination

/- Unconditional p-adic closure of the three remaining small prime/prime-power
   bases a ∈ {3, 4, 7} for H1 (M = 2*k + 1 >= 5, i.e. k >= 2).
   Recurrence: c_0 = 1, c_1 = 1, c_{k+2} = (a + 1) * c_{k+1} - a^2 * c_k.
   Proved via a self-contained 2x2 integer matrix lifting lemma:
     if M = I + p^e * A (p prime, e >= 2) and p ∤ (A * v).1,
     then (M^n * v).1 ≠ v.1 for all n >= 1.
   Instances:
     a = 3: stride r = 4, p = 2, e = 3 (mod 8)
     a = 4: stride r = 3, p = 3, e = 2 (mod 9)
     a = 7: stride r = 4, p = 2, e = 4 (mod 16)
   Zero non-standard axioms, zero nlinarith, zero decide. -/

namespace GoormaghtighSmallBases

/-- Lightweight 2×2 integer matrix to avoid Mathlib Matrix API overhead. -/
@[ext]
structure Mat2 where
  m00 : ℤ
  m01 : ℤ
  m10 : ℤ
  m11 : ℤ

namespace Mat2

def zero : Mat2 := ⟨0, 0, 0, 0⟩
def one : Mat2 := ⟨1, 0, 0, 1⟩

def add (A B : Mat2) : Mat2 :=
  ⟨A.m00 + B.m00, A.m01 + B.m01, A.m10 + B.m10, A.m11 + B.m11⟩

def mul (A B : Mat2) : Mat2 :=
  ⟨A.m00 * B.m00 + A.m01 * B.m10,
   A.m00 * B.m01 + A.m01 * B.m11,
   A.m10 * B.m00 + A.m11 * B.m10,
   A.m10 * B.m01 + A.m11 * B.m11⟩

def smul (c : ℤ) (A : Mat2) : Mat2 :=
  ⟨c * A.m00, c * A.m01, c * A.m10, c * A.m11⟩

def pow (A : Mat2) : ℕ → Mat2
  | 0 => one
  | n + 1 => mul (pow A n) A

def mulVec (A : Mat2) (v : ℤ × ℤ) : ℤ × ℤ :=
  (A.m00 * v.1 + A.m01 * v.2, A.m10 * v.1 + A.m11 * v.2)

theorem mul_assoc (A B C : Mat2) : mul (mul A B) C = mul A (mul B C) := by
  ext <;> dsimp [mul] <;> ring

theorem one_mul (A : Mat2) : mul one A = A := by
  ext <;> dsimp [one, mul] <;> ring

theorem mul_one (A : Mat2) : mul A one = A := by
  ext <;> dsimp [one, mul] <;> ring

theorem mulVec_one (v : ℤ × ℤ) : mulVec one v = v := by
  ext <;> dsimp [one, mulVec] <;> ring

theorem mulVec_mul (A B : Mat2) (v : ℤ × ℤ) :
    mulVec (mul A B) v = mulVec A (mulVec B v) := by
  ext <;> dsimp [mul, mulVec] <;> ring

theorem pow_succ_comm (A : Mat2) (n : ℕ) :
    mul (pow A n) A = mul A (pow A n) := by
  induction n with
  | zero => simp only [pow, one_mul, mul_one]
  | succ n ih => rw [pow, ih, mul_assoc, ih]

theorem mulVec_pow_succ (A : Mat2) (n : ℕ) (v : ℤ × ℤ) :
    mulVec (pow A (n + 1)) v = mulVec A (mulVec (pow A n) v) := by
  rw [pow, pow_succ_comm, mulVec_mul]

theorem pow_add (A : Mat2) (m n : ℕ) :
    pow A (m + n) = mul (pow A m) (pow A n) := by
  induction n with
  | zero => simp only [Nat.add_zero, pow, mul_one]
  | succ n ih => rw [← Nat.add_assoc, pow, pow, ih, mul_assoc]

theorem pow_mul (A : Mat2) (m n : ℕ) :
    pow A (m * n) = pow (pow A m) n := by
  induction n with
  | zero => simp only [Nat.mul_zero, pow]
  | succ n ih => rw [Nat.mul_succ, pow_add, pow, ih]

theorem pow_three (A : Mat2) : pow A 3 = mul (mul A A) A := by
  change mul (mul (mul one A) A) A = mul (mul A A) A
  rw [one_mul]

theorem pow_four (A : Mat2) : pow A 4 = mul (mul (mul A A) A) A := by
  change mul (mul (mul (mul one A) A) A) A = mul (mul (mul A A) A) A
  rw [one_mul]

/-- Exact second-order expansion `(I + q * A)^m = I + m*q*A + q^2 * B`. -/
theorem pow_one_add_smul (q : ℤ) (A : Mat2) (m : ℕ) :
    ∃ B : Mat2,
      pow (add one (smul q A)) m
        = add (add one (smul ((m : ℤ) * q) A)) (smul (q ^ 2) B) := by
  induction m with
  | zero =>
    refine ⟨zero, ?_⟩
    ext <;> dsimp [pow, one, zero, add, smul] <;> ring
  | succ m ih =>
    obtain ⟨B, hB⟩ := ih
    refine ⟨add (add (smul (m : ℤ) (mul A A)) B) (smul q (mul B A)), ?_⟩
    rw [pow, hB]
    ext <;> dsimp [one, add, mul, smul] <;> ring

/-- Universal p-adic matrix lifting kill (no binomials or padicValNat needed):
    if `M = I + p^e * A` with `p` prime, `e >= 2`, and `p ∤ (A * v).1`,
    then `(M^n * v).1 ≠ v.1` for every `n >= 1`. -/
theorem mulVec_fst_ne_of_one_add_prime_pow {p : ℕ} (hp : Nat.Prime p)
    (v : ℤ × ℤ) :
    ∀ n : ℕ, 1 ≤ n → ∀ e : ℕ, 2 ≤ e → ∀ A : Mat2,
      ¬ ((p : ℤ) ∣ (mulVec A v).1) →
      (mulVec (pow (add one (smul ((p : ℤ) ^ e) A)) n) v).1 ≠ v.1 := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro hn e he A hndvd
    by_cases hdiv : p ∣ n
    · obtain ⟨n', rfl⟩ := hdiv
      have hn'1 : 1 ≤ n' := by
        rcases Nat.eq_zero_or_pos n' with rfl | hpos
        · omega
        · exact hpos
      have hn'lt : n' < p * n' := by
        calc n' = 1 * n' := (Nat.one_mul n').symm
          _ < p * n' := Nat.mul_lt_mul_of_pos_right hp.one_lt (by omega)
      obtain ⟨B, hB⟩ := pow_one_add_smul ((p : ℤ) ^ e) A p
      have h1 : (p : ℤ) * (p : ℤ) ^ e = (p : ℤ) ^ (e + 1) := by
        rw [pow_succ, mul_comm]
      have h2 : ((p : ℤ) ^ e) ^ 2 = (p : ℤ) ^ (e + 1) * (p : ℤ) ^ (e - 1) := by
        rw [← _root_.pow_mul, mul_comm e 2]
        have hexp : 2 * e = (e + 1) + (e - 1) := by omega
        rw [hexp, _root_.pow_add]
      set A' : Mat2 := add A (smul ((p : ℤ) ^ (e - 1)) B)
      have hMp : pow (add one (smul ((p : ℤ) ^ e) A)) p
          = add one (smul ((p : ℤ) ^ (e + 1)) A') := by
        rw [hB, h1, h2]
        ext <;> dsimp [A', one, add, smul] <;> ring
      have hndvd' : ¬ ((p : ℤ) ∣ (mulVec A' v).1) := by
        intro hdvd
        apply hndvd
        have heq : (mulVec A' v).1
            = (mulVec A v).1 + (p : ℤ) ^ (e - 1) * (mulVec B v).1 := by
          dsimp [A', add, smul, mulVec]; ring
        rw [heq] at hdvd
        obtain ⟨k, hk⟩ := hdvd
        have hp_pow : (p : ℤ) ∣ (p : ℤ) ^ (e - 1) :=
          dvd_pow_self (p : ℤ) (by omega)
        obtain ⟨r, hr⟩ := hp_pow
        exact ⟨k - r * (mulVec B v).1, by linear_combination hk - hr * (mulVec B v).1⟩
      rw [pow_mul, hMp]
      exact ih n' hn'lt hn'1 (e + 1) (by omega) A' hndvd'
    · obtain ⟨B, hB⟩ := pow_one_add_smul ((p : ℤ) ^ e) A n
      intro heq
      rw [hB] at heq
      have hzero : (p : ℤ) ^ e *
          ((n : ℤ) * (mulVec A v).1 + (p : ℤ) ^ e * (mulVec B v).1) = 0 := by
        have hsimp : (mulVec (add (add one (smul ((n : ℤ) * (p : ℤ) ^ e) A))
            (smul (((p : ℤ) ^ e) ^ 2) B)) v).1
            = v.1 + (p : ℤ) ^ e *
              ((n : ℤ) * (mulVec A v).1 + (p : ℤ) ^ e * (mulVec B v).1) := by
          dsimp [one, add, smul, mulVec]; ring
        linarith [hsimp, heq]
      have hpe_ne : (p : ℤ) ^ e ≠ 0 :=
        pow_ne_zero e (by exact_mod_cast hp.ne_zero)
      have hsum0 : (n : ℤ) * (mulVec A v).1 + (p : ℤ) ^ e * (mulVec B v).1 = 0 :=
        (mul_eq_zero.mp hzero).resolve_left hpe_ne
      have hp_pow : (p : ℤ) ∣ (p : ℤ) ^ e := dvd_pow_self (p : ℤ) (by omega)
      obtain ⟨r, hr⟩ := hp_pow
      have hp_prod : (p : ℤ) ∣ (n : ℤ) * (mulVec A v).1 :=
        ⟨-(r * (mulVec B v).1), by linear_combination hsum0 - hr * (mulVec B v).1⟩
      have hp_int : Prime (p : ℤ) := Nat.prime_iff_prime_int.mp hp
      rcases hp_int.dvd_or_dvd hp_prod with hpn | hpA
      · exact hdiv (Int.ofNat_dvd.mp hpn)
      · exact hndvd hpA

end Mat2

/-- Recurrence `c_0 = 1, c_1 = 1, c_{k+2} = (a + 1) c_{k+1} - a^2 c_k`
    giving the `θ`-coefficient of `γ_1 * ᾱ_a^k`. -/
def seqC (a : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => 1
  | k + 2 => (a + 1) * seqC a (k + 1) - a ^ 2 * seqC a k

@[simp] theorem seqC_zero (a : ℤ) : seqC a 0 = 1 := rfl
@[simp] theorem seqC_one (a : ℤ) : seqC a 1 = 1 := rfl
theorem seqC_succ_succ (a : ℤ) (k : ℕ) :
    seqC a (k + 2) = (a + 1) * seqC a (k + 1) - a ^ 2 * seqC a k := rfl

theorem seqC_two (a : ℤ) : seqC a 2 = a + 1 - a ^ 2 := by
  change (a + 1) * seqC a 1 - a ^ 2 * seqC a 0 = a + 1 - a ^ 2
  simp only [seqC_zero, seqC_one]; ring

theorem seqC_three (a : ℤ) : seqC a 3 = (a + 1) * (a + 1 - a ^ 2) - a ^ 2 := by
  change (a + 1) * seqC a 2 - a ^ 2 * seqC a 1 = _
  rw [seqC_two, seqC_one]; ring

/-- Bridge helper: any sequence satisfying the H1 recurrence equals `seqC a`. -/
theorem eq_seqC {a : ℤ} {f : ℕ → ℤ} (h0 : f 0 = 1) (h1 : f 1 = 1)
    (hrec : ∀ k, f (k + 2) = (a + 1) * f (k + 1) - a ^ 2 * f k) (k : ℕ) :
    f k = seqC a k := by
  have hpair : ∀ n, f n = seqC a n ∧ f (n + 1) = seqC a (n + 1) := by
    intro n
    induction n with
    | zero => exact ⟨h0, h1⟩
    | succ n ih =>
      refine ⟨ih.2, ?_⟩
      rw [hrec n, seqC_succ_succ, ih.1, ih.2]
  exact (hpair k).1

def companion (a : ℤ) : Mat2 := ⟨0, 1, -(a ^ 2), a + 1⟩

theorem mulVec_companion_pair (a : ℤ) (k : ℕ) :
    Mat2.mulVec (companion a) (seqC a k, seqC a (k + 1))
      = (seqC a (k + 1), seqC a (k + 2)) := by
  ext <;> dsimp [companion, Mat2.mulVec]
  · ring
  · rw [seqC_succ_succ]; ring

theorem mulVec_companion_pow (a : ℤ) (k s : ℕ) :
    Mat2.mulVec (Mat2.pow (companion a) k) (seqC a s, seqC a (s + 1))
      = (seqC a (s + k), seqC a (s + k + 1)) := by
  induction k with
  | zero =>
    simp only [Mat2.pow, Mat2.mulVec_one, Nat.add_zero]
  | succ k ih =>
    rw [Mat2.mulVec_pow_succ, ih, mulVec_companion_pair]
    rfl

theorem seqC_stride (a : ℤ) (r n s : ℕ) :
    seqC a (r * n + s)
      = (Mat2.mulVec (Mat2.pow (Mat2.pow (companion a) r) n)
          (seqC a s, seqC a (s + 1))).1 := by
  rw [← Mat2.pow_mul, mulVec_companion_pow, Nat.add_comm s (r * n)]

theorem seqC_stride_mod {a q : ℤ} {r : ℕ} {A : Mat2}
    (hM : Mat2.pow (companion a) r = Mat2.add Mat2.one (Mat2.smul q A))
    (n s : ℕ) : q ∣ seqC a (r * n + s) - seqC a s := by
  rw [seqC_stride, hM]
  obtain ⟨B, hB⟩ := Mat2.pow_one_add_smul q A n
  rw [hB]
  refine ⟨(n : ℤ) * (Mat2.mulVec A (seqC a s, seqC a (s + 1))).1
      + q * (Mat2.mulVec B (seqC a s, seqC a (s + 1))).1, ?_⟩
  dsimp [Mat2.one, Mat2.add, Mat2.smul, Mat2.mulVec]
  ring

/-- Master stride theorem: kills `seqC a k = ±1` for all `k >= 2`
    given `T_a^r = I + p^e * A` and local mod-`p^e` exclusions. -/
theorem seqC_ne_pm_one_of_stride {a : ℤ} {p e r : ℕ} (hp : Nat.Prime p)
    (he : 2 ≤ e) (hr : 2 ≤ r) (A : Mat2)
    (hM : Mat2.pow (companion a) r = Mat2.add Mat2.one (Mat2.smul ((p : ℤ) ^ e) A))
    (hA0 : ¬ ((p : ℤ) ∣ (Mat2.mulVec A (seqC a 0, seqC a 1)).1))
    (hA1 : ¬ ((p : ℤ) ∣ (Mat2.mulVec A (seqC a 1, seqC a 2)).1))
    (hmod_neg : ∀ s < r, ¬ ((p : ℤ) ^ e ∣ -1 - seqC a s))
    (hmod_pos : ∀ s < r, 2 ≤ s → ¬ ((p : ℤ) ^ e ∣ 1 - seqC a s))
    {k : ℕ} (hk : 2 ≤ k) :
    seqC a k ≠ 1 ∧ seqC a k ≠ -1 := by
  set n := k / r
  set s := k % r
  have hk_eq : r * n + s = k := Nat.div_add_mod k r
  have hs : s < r := Nat.mod_lt k (by omega)
  have hdvd : (p : ℤ) ^ e ∣ seqC a k - seqC a s := by
    rw [← hk_eq]
    exact seqC_stride_mod hM n s
  constructor
  · intro hk1
    by_cases hs2 : 2 ≤ s
    · rw [hk1] at hdvd
      exact hmod_pos s hs hs2 hdvd
    · have hn1 : 1 ≤ n := by
        rcases Nat.eq_zero_or_pos n with hn0 | hpos
        · rw [hn0, Nat.mul_zero, Nat.zero_add] at hk_eq; omega
        · exact hpos
      have hs01 : s = 0 ∨ s = 1 := by omega
      rcases hs01 with hs0 | hs1
      · have hne := Mat2.mulVec_fst_ne_of_one_add_prime_pow hp
          (seqC a 0, seqC a 1) n hn1 e he A hA0
        rw [← hM, ← seqC_stride a r n 0] at hne
        dsimp only at hne
        rw [seqC_zero, ← hs0, hk_eq] at hne
        exact hne hk1
      · have hne := Mat2.mulVec_fst_ne_of_one_add_prime_pow hp
          (seqC a 1, seqC a 2) n hn1 e he A hA1
        rw [← hM, ← seqC_stride a r n 1] at hne
        dsimp only at hne
        rw [seqC_one, ← hs1, hk_eq] at hne
        exact hne hk1
  · intro hkm1
    rw [hkm1] at hdvd
    exact hmod_neg s hs hdvd

/-- Base a = 3: `c_k ≠ ±1` for all `k >= 2` (stride 4, 2-adic `e = 3`). -/
theorem seqC_three_ne_pm_one {k : ℕ} (hk : 2 ≤ k) :
    seqC 3 k ≠ 1 ∧ seqC 3 k ≠ -1 := by
  refine seqC_ne_pm_one_of_stride Nat.prime_two (e := 3) (r := 4)
    (by omega) (by omega) ⟨-8, -1, 9, -12⟩ ?_ ?_ ?_ ?_ ?_ hk
  · rw [Mat2.pow_four]
    apply Mat2.ext <;> dsimp [Mat2.mul, Mat2.one, Mat2.add, Mat2.smul, companion] <;> norm_num
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_zero, seqC_one] at hq
    norm_num at hq; omega
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_one, seqC_two] at hq
    norm_num at hq; omega
  · intro s hs ⟨q, hq⟩
    have hcases : s = 0 ∨ s = 1 ∨ s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl | rfl | rfl <;>
      (simp only [seqC_zero, seqC_one, seqC_two, seqC_three] at hq;
       norm_num at hq; omega)
  · intro s hs hs2 ⟨q, hq⟩
    have hcases : s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl <;>
      (simp only [seqC_two, seqC_three] at hq; norm_num at hq; omega)

/-- Base a = 4: `c_k ≠ ±1` for all `k >= 2` (stride 3, 3-adic `e = 2`). -/
theorem seqC_four_ne_pm_one {k : ℕ} (hk : 2 ≤ k) :
    seqC 4 k ≠ 1 ∧ seqC 4 k ≠ -1 := by
  refine seqC_ne_pm_one_of_stride Nat.prime_three (e := 2) (r := 3)
    (by omega) (by omega) ⟨-9, 1, -16, -4⟩ ?_ ?_ ?_ ?_ ?_ hk
  · rw [Mat2.pow_three]
    apply Mat2.ext <;> dsimp [Mat2.mul, Mat2.one, Mat2.add, Mat2.smul, companion] <;> norm_num
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_zero, seqC_one] at hq
    norm_num at hq; omega
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_one, seqC_two] at hq
    norm_num at hq; omega
  · intro s hs ⟨q, hq⟩
    have hcases : s = 0 ∨ s = 1 ∨ s = 2 := by omega
    rcases hcases with rfl | rfl | rfl <;>
      (simp only [seqC_zero, seqC_one, seqC_two] at hq; norm_num at hq; omega)
  · intro s hs hs2 ⟨q, hq⟩
    have hcases : s = 2 := by omega
    subst hcases
    simp only [seqC_two] at hq; norm_num at hq; omega

/-- Base a = 7: `c_k ≠ ±1` for all `k >= 2` (stride 4, 2-adic `e = 4`, mod 16). -/
theorem seqC_seven_ne_pm_one {k : ℕ} (hk : 2 ≤ k) :
    seqC 7 k ≠ 1 ∧ seqC 7 k ≠ -1 := by
  refine seqC_ne_pm_one_of_stride Nat.prime_two (e := 4) (r := 4)
    (by omega) (by omega) ⟨-46, -17, 833, -182⟩ ?_ ?_ ?_ ?_ ?_ hk
  · rw [Mat2.pow_four]
    apply Mat2.ext <;> dsimp [Mat2.mul, Mat2.one, Mat2.add, Mat2.smul, companion] <;> norm_num
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_zero, seqC_one] at hq
    norm_num at hq; omega
  · intro ⟨q, hq⟩
    dsimp only [Mat2.mulVec] at hq
    simp only [seqC_one, seqC_two] at hq
    norm_num at hq; omega
  · intro s hs ⟨q, hq⟩
    have hcases : s = 0 ∨ s = 1 ∨ s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl | rfl | rfl <;>
      (simp only [seqC_zero, seqC_one, seqC_two, seqC_three] at hq;
       norm_num at hq; omega)
  · intro s hs hs2 ⟨q, hq⟩
    have hcases : s = 2 ∨ s = 3 := by omega
    rcases hcases with rfl | rfl <;>
      (simp only [seqC_two, seqC_three] at hq; norm_num at hq; omega)

#print axioms Mat2.mulVec_fst_ne_of_one_add_prime_pow
#print axioms seqC_three_ne_pm_one
#print axioms seqC_four_ne_pm_one
#print axioms seqC_seven_ne_pm_one

end GoormaghtighSmallBases
