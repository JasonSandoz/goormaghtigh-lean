-- SINGLE-FILE PURE-MATHLIB CLOSURE: Goormaghtigh t = 19, Branch A (`GRH=0`)
-- Proves unconditionally (from the tightened spectral inequality in `T19SpectralTightDelta`):
--   ∀ {x y : ℕ}, 2001 ≤ y → y % 12 = 0 →
--     (slopeLB - 2/3) * 19 * log y ≤ (7/6 + radLossUB/37) * log y + constARaw →
--     (y - 1) * (x^2 + x + 1) = y^38 - 1 → False
-- Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.
-- Note: split into 8 shards `t19_branchA_shard_00..07.lean` verified 8/8 EXIT:0 on GHA (10–17s each!).
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum
import Mathlib.Analysis.Complex.ExponentialBounds
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

-- Standalone Mathlib-only 1-Mbit GMP periodic-bitmask kernel sieve engine for Goormaghtigh t = 19:
--   (y - 1) * (x^2 + x + 1) = y^38 - 1   (equivalently x^2 + x + 1 = repunit y 38 for y > 1)
-- Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.
-- Designed for fast pure-Lean `decide +kernel` reduction via GMP `Nat.land` / `Nat.shiftRight`.

namespace T19BranchABitmaskCore

/-! ### 1. Core `t = 19` (`n = 38`) algebraic bridge (standalone) -/

def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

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

/-! ### 2. `O(p)` bitmask QR discriminant checker for `decide +kernel` -/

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

/-- Discriminant `4 * R_n(r) - 3 (mod p)`, written without subtraction. -/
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

/-- Helper: setting bit `i` via `acc ||| (1 <<< i)` preserves all previously set bits. -/
theorem testBit_setBit_of_true {acc i j : ℕ} (h : acc.testBit j = true) :
    (acc ||| (1 <<< i)).testBit j = true := by
  rw [Nat.testBit_or, h, Bool.true_or]

theorem testBit_setBit_self (acc i : ℕ) :
    (acc ||| (1 <<< i)).testBit i = true := by
  rw [Nat.testBit_or, Nat.one_shiftLeft, Nat.testBit_two_pow_self, Bool.or_true]

theorem foldl_setBit_preserve {α : Type*} (f : α → ℕ) (xs : List α) (acc j : ℕ)
    (h : acc.testBit j = true) :
    (xs.foldl (fun m a => m ||| (1 <<< f a)) acc).testBit j = true := by
  induction xs generalizing acc with
  | nil => exact h
  | cons a rest ih => exact ih _ (testBit_setBit_of_true h)

theorem foldl_setBit_mem {α : Type*} (f : α → ℕ) (xs : List α) (acc : ℕ) {a : α}
    (ha : a ∈ xs) :
    (xs.foldl (fun m b => m ||| (1 <<< f b)) acc).testBit (f a) = true := by
  induction xs generalizing acc with
  | nil => cases ha
  | cons b rest ih =>
    rcases List.mem_cons.mp ha with rfl | hrest
    · exact foldl_setBit_preserve f rest _ (f a) (testBit_setBit_self acc (f a))
    · exact ih _ hrest

/-- Bitmask of all quadratic residues modulo `p` (computed in `O(p)` steps). -/
def qrMask (p : ℕ) : ℕ :=
  (List.range (p / 2 + 1)).foldl (fun acc a => acc ||| (1 <<< ((a * a) % p))) 0

theorem testBit_qrMask_sq {p a : ℕ} (ha : a ≤ p / 2) :
    (qrMask p).testBit ((a * a) % p) = true :=
  foldl_setBit_mem (fun a => (a * a) % p) (List.range (p / 2 + 1)) 0
    (List.mem_range.mpr (by omega))

/-- Fast `O(1)` lookup given precomputed `qr = qrMask p`. -/
def allowedResidueFast (p n qr r : ℕ) : Bool :=
  qr.testBit (discMod p n r)

theorem allowedResidueFast_eq_true_of_eq {p n x y : ℕ} (hp : 0 < p)
    (h : x ^ 2 + x + 1 = repunit y n) :
    allowedResidueFast p n (qrMask p) (y % p) = true := by
  unfold allowedResidueFast
  let u := (2 * x + 1) % p
  have hu : u < p := Nat.mod_lt _ hp
  let a := if u ≤ p / 2 then u else p - u
  have ha_le : a ≤ p / 2 := by dsimp only [a]; split_ifs <;> omega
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
  have hmod_eq : (a * a) % p = discMod p n (y % p) % p :=
    (ZMod.natCast_eq_natCast_iff (a * a) (discMod p n (y % p)) p).mp (ha_sq.trans hdisc_cast.symm)
  have hdisc_lt : discMod p n (y % p) < p := Nat.mod_lt _ hp
  rw [Nat.mod_eq_of_lt hdisc_lt] at hmod_eq
  rw [← hmod_eq]
  exact testBit_qrMask_sq ha_le

/-- Verify in `O(p)` steps that `seed` over-approximates allowed values of `j`
such that `(j * W) % p` can be `y % p` for a solution `y` of `x^2 + x + 1 = R_n(y)`. -/
def checkSeedMask (p W n seed : ℕ) : Bool :=
  let qr := qrMask p
  (List.range p).all fun j => !allowedResidueFast p n qr ((j * W) % p) || seed.testBit j

theorem checkSeedMask_sound {p W n seed j x y : ℕ} (hp : 0 < p) (hj : j < p)
    (hchk : checkSeedMask p W n seed = true)
    (heq : x ^ 2 + x + 1 = repunit y n)
    (hres : y % p = (j * W) % p) :
    seed.testBit j = true := by
  unfold checkSeedMask at hchk
  have hall := List.all_eq_true.mp hchk j (List.mem_range.mpr hj)
  have hallow := allowedResidueFast_eq_true_of_eq hp heq
  rw [hres] at hallow
  simp only [hallow, Bool.not_true, Bool.false_or] at hall
  exact hall

/-- Convenience checker for a residue bitmask `allowMask` directly on `y % p`. -/
def checkAllowedMask (p n allowMask : ℕ) : Bool :=
  let qr := qrMask p
  (List.range p).all fun r => !allowedResidueFast p n qr r || allowMask.testBit r

theorem checkAllowedMask_sound {p n allowMask x y : ℕ} (hp : 0 < p)
    (hchk : checkAllowedMask p n allowMask = true)
    (heq : x ^ 2 + x + 1 = repunit y n) :
    allowMask.testBit (y % p) = true := by
  unfold checkAllowedMask at hchk
  have hall := List.all_eq_true.mp hchk (y % p) (List.mem_range.mpr (Nat.mod_lt y hp))
  have hallow := allowedResidueFast_eq_true_of_eq hp heq
  simp only [hallow, Bool.not_true, Bool.false_or] at hall
  exact hall

/-- Fast 8-multiplication doubling evaluation of `repunit r 38 mod p`. -/
def repunit38Mod (r p : ℕ) : ℕ :=
  let r1 := r % p
  let s2 := (1 + r1) % p
  let r2 := (r1 * r1) % p
  let s4 := (s2 * (1 + r2)) % p
  let r4 := (r2 * r2) % p
  let s8 := (s4 * (1 + r4)) % p
  let r8 := (r4 * r4) % p
  let s16 := (s8 * (1 + r8)) % p
  let r16 := (r8 * r8) % p
  let s32 := (s16 * (1 + r16)) % p
  let r32 := (r16 * r16) % p
  (s32 + r32 * (s4 + r4 * s2)) % p

theorem repunit38Mod_cast (r p : ℕ) :
    ((repunit38Mod r p : ℕ) : ZMod p) = ∑ i ∈ Finset.range 38, (r : ZMod p) ^ i := by
  unfold repunit38Mod
  simp only [ZMod.natCast_mod, Nat.cast_add, Nat.cast_mul, Nat.cast_one]
  norm_num [Finset.sum_range_succ]
  ring

/-- Fast discriminant `4 * R_38(r) - 3 (mod p)` using `repunit38Mod`. -/
def discMod38 (p r : ℕ) : ℕ :=
  (4 * repunit38Mod r p + 3 * (p - 1)) % p

theorem discMod38_cast {p r : ℕ} (hp : 0 < p) :
    ((discMod38 p r : ℕ) : ZMod p) =
      4 * ∑ i ∈ Finset.range 38, (r : ZMod p) ^ i - 3 := by
  unfold discMod38
  have h3p : ((3 * (p - 1) : ℕ) : ZMod p) = -3 := by
    have h1 : (p - 1) + 1 = p := Nat.sub_add_cancel hp
    have h2 : ((p - 1 : ℕ) : ZMod p) = -1 := by
      have hc := congrArg (fun m : ℕ => (m : ZMod p)) h1
      simp only [Nat.cast_add, Nat.cast_one, ZMod.natCast_self] at hc
      exact eq_neg_of_add_eq_zero_left hc
    rw [Nat.cast_mul, h2]
    ring
  simp only [ZMod.natCast_mod, Nat.cast_add, Nat.cast_mul, repunit38Mod_cast, h3p]
  ring

theorem allowedResidue38_eq_true_of_eq {p x y : ℕ} (hp : 0 < p)
    (h : x ^ 2 + x + 1 = repunit y 38) :
    (qrMask p).testBit (discMod38 p (y % p)) = true := by
  let u := (2 * x + 1) % p
  have hu : u < p := Nat.mod_lt _ hp
  let a := if u ≤ p / 2 then u else p - u
  have ha_le : a ≤ p / 2 := by dsimp only [a]; split_ifs <;> omega
  have ha_sq : ((a * a : ℕ) : ZMod p) = ((2 * x + 1) ^ 2 : ZMod p) := by
    have hu_cast : (u : ZMod p) = (2 * x + 1 : ZMod p) := by
      simp [u, ZMod.natCast_mod]
    by_cases hle : u ≤ p / 2
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul, hu_cast]; ring
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul]
      have hsub : ((p - u : ℕ) : ZMod p) = -(u : ZMod p) := by
        rw [Nat.cast_sub (le_of_lt hu), ZMod.natCast_self, zero_sub]
      rw [hsub, hu_cast]; ring
  have hdisc_cast : ((discMod38 p (y % p) : ℕ) : ZMod p) = ((2 * x + 1) ^ 2 : ZMod p) := by
    rw [discMod38_cast hp]
    have h4 := four_mul_repunit_mod_eq_sq_add_three (p := p) h
    simp only [repunit, Nat.cast_sum, Nat.cast_pow, ZMod.natCast_mod] at h4 ⊢
    rw [h4]
    ring
  have hmod_eq : (a * a) % p = discMod38 p (y % p) % p :=
    (ZMod.natCast_eq_natCast_iff (a * a) (discMod38 p (y % p)) p).mp (ha_sq.trans hdisc_cast.symm)
  have hdisc_lt : discMod38 p (y % p) < p := Nat.mod_lt _ hp
  rw [Nat.mod_eq_of_lt hdisc_lt] at hmod_eq
  rw [← hmod_eq]
  exact testBit_qrMask_sq ha_le

/-- Tail-recursive seed-mask verifier passing `qr = qrMask p` explicitly. -/
def checkSeedMask38Loop (p W qr seed : ℕ) : ℕ → Bool
  | 0 => true
  | j + 1 =>
    if !qr.testBit (discMod38 p ((j * W) % p)) || seed.testBit j then
      checkSeedMask38Loop p W qr seed j
    else false

def checkSeedMask38 (p W seed : ℕ) : Bool :=
  checkSeedMask38Loop p W (qrMask p) seed p

theorem checkSeedMask38Loop_sound {p W qr seed m j : ℕ}
    (hchk : checkSeedMask38Loop p W qr seed m = true)
    (hj : j < m)
    (hbit : qr.testBit (discMod38 p ((j * W) % p)) = true) :
    seed.testBit j = true := by
  induction m with
  | zero => omega
  | succ k ih =>
    unfold checkSeedMask38Loop at hchk
    cases hcond : (!qr.testBit (discMod38 p ((k * W) % p)) || seed.testBit k)
    · simp only [hcond, Bool.false_eq_true, ↓reduceIte] at hchk
    · simp only [hcond, ↓reduceIte] at hchk
      by_cases heq : j = k
      · subst heq
        simp only [hbit, Bool.not_true, Bool.false_or] at hcond
        exact hcond
      · exact ih hchk (by omega)

theorem checkSeedMask38_sound {p W seed j x y : ℕ} (hp : 0 < p) (hj : j < p)
    (hchk : checkSeedMask38 p W seed = true)
    (heq : x ^ 2 + x + 1 = repunit y 38)
    (hres : y % p = (j * W) % p) :
    seed.testBit j = true := by
  have hbit := allowedResidue38_eq_true_of_eq hp heq
  rw [hres] at hbit
  exact checkSeedMask38Loop_sound hchk hj hbit

/-! ### 3. Pure-`ℕ` sound periodic bitmask builder via `O(log B)` GMP doubling -/

def doubleMask (m cur : ℕ) : ℕ :=
  m ||| (m <<< cur)

def repeatMaskAux (m cur : ℕ) : ℕ → ℕ
  | 0 => m
  | fuel + 1 => repeatMaskAux (doubleMask m cur) (cur * 2) fuel

/-- Build a periodic bitmask covering `[0, B + p)` from a `< p`-bit seed mask
in `fuel` doubling steps (requires `B + p ≤ p * 2 ^ fuel`). -/
def mkPeriodicMask (B p seed fuel : ℕ) : ℕ :=
  (repeatMaskAux seed p fuel) &&& ((1 <<< (B + p)) - 1)

/-- Invariant: `cur` is a multiple of `p`, and for every `i < cur`,
if `f (i % p) = true` then bit `i` of `m` is `true`. -/
def CoversPer (f : ℕ → Bool) (p m cur : ℕ) : Prop :=
  p ∣ cur ∧ ∀ i < cur, f (i % p) = true → m.testBit i = true

theorem CoversPer.double {f : ℕ → Bool} {p m cur : ℕ}
    (h : CoversPer f p m cur) :
    CoversPer f p (doubleMask m cur) (cur * 2) := by
  rcases h with ⟨hdvd, hcov⟩
  refine ⟨dvd_mul_of_dvd_left hdvd 2, ?_⟩
  intro i hi hfi
  unfold doubleMask
  rw [Nat.testBit_or]
  by_cases hlt : i < cur
  · rw [hcov i hlt hfi, Bool.true_or]
  · have hge : cur ≤ i := Nat.le_of_not_lt hlt
    have hsub_lt : i - cur < cur := by omega
    have hmod_eq : (i - cur) % p = i % p := by
      rcases hdvd with ⟨q, hq⟩
      have hadd : (i - cur) + p * q = i := by omega
      conv_rhs => rw [← hadd]
      rw [Nat.add_mul_mod_self_left]
    have hbit : (m <<< cur).testBit i = true := by
      rw [Nat.testBit_shiftLeft]
      simp only [hge, decide_true, Bool.true_and]
      exact hcov (i - cur) hsub_lt (by rwa [hmod_eq])
    rw [hbit, Bool.or_true]

theorem CoversPer.repeat {f : ℕ → Bool} {p m cur : ℕ} (fuel : ℕ)
    (h : CoversPer f p m cur) :
    CoversPer f p (repeatMaskAux m cur fuel) (cur * 2 ^ fuel) := by
  induction fuel generalizing m cur with
  | zero => simpa [repeatMaskAux] using h
  | succ k ih =>
    have h' := ih h.double
    simp only [repeatMaskAux]
    convert h' using 1
    ring

theorem testBit_mkPeriodicMask {f : ℕ → Bool} {B p seed fuel i : ℕ}
    (hfuel : B + p ≤ p * 2 ^ fuel)
    (hseed : ∀ j < p, f j = true → seed.testBit j = true)
    (hi : i < B + p)
    (hfi : f (i % p) = true) :
    (mkPeriodicMask B p seed fuel).testBit i = true := by
  have hbase : CoversPer f p seed p := by
    refine ⟨dvd_refl p, ?_⟩
    intro j hj hfj
    rw [Nat.mod_eq_of_lt hj] at hfj
    exact hseed j hj hfj
  have hrep := CoversPer.repeat fuel hbase
  have hbit := hrep.2 i (lt_of_lt_of_le hi hfuel) hfi
  unfold mkPeriodicMask
  rw [Nat.testBit_and, hbit, Nat.one_shiftLeft, Nat.testBit_two_pow_sub_one,
      decide_eq_true hi, Bool.true_and]

/-! ### 4. Prime specification, prebuilt 1-Mbit mask, and early-exit `sieve_zero_sound` -/

structure PrimeSpec where
  p : ℕ
  W : ℕ
  invW : ℕ
  seed : ℕ
  fuel : ℕ

def checkPrimeSpec (B W : ℕ) (ps : PrimeSpec) : Bool :=
  Nat.blt 0 ps.p &&
  (ps.W == W) &&
  ((ps.invW * ps.W) % ps.p == 1) &&
  Nat.ble (B + ps.p) (ps.p * 2 ^ ps.fuel) &&
  checkSeedMask38 ps.p ps.W ps.seed

structure BuiltPrime where
  p : ℕ
  invW : ℕ
  mask : ℕ

def buildPrime (B : ℕ) (ps : PrimeSpec) : BuiltPrime :=
  { p := ps.p, invW := ps.invW, mask := mkPeriodicMask B ps.p ps.seed ps.fuel }

/-- Soundness invariant for a prebuilt periodic bitmask covering `k < B`
after shifting by `s = ((s0 % p) * invW) % p < p`. -/
def BuiltPrime.Sound (B W : ℕ) (bp : BuiltPrime) : Prop :=
  0 < bp.p ∧
  (bp.invW * W) % bp.p = 1 ∧
  ∀ i < B + bp.p, ∀ x y,
    x ^ 2 + x + 1 = repunit y 38 →
    y % bp.p = (i * W) % bp.p →
    bp.mask.testBit i = true

theorem buildPrime_sound {B W : ℕ} {ps : PrimeSpec}
    (hchk : checkPrimeSpec B W ps = true) :
    (buildPrime B ps).Sound B W := by
  unfold checkPrimeSpec at hchk
  simp only [Bool.and_eq_true, beq_iff_eq, Nat.blt_eq, Nat.ble_eq] at hchk
  rcases hchk with ⟨⟨⟨⟨hp, hW⟩, hinv⟩, hfuel⟩, hseed⟩
  refine ⟨hp, ?_, ?_⟩
  · simpa [buildPrime, hW] using hinv
  · intro i hi x y heq hres
    let f : ℕ → Bool := fun j => ps.seed.testBit j
    have hcov : (mkPeriodicMask B ps.p ps.seed ps.fuel).testBit i = true := by
      apply testBit_mkPeriodicMask (f := f) hfuel (fun _ _ h => h) hi
      have hmod_lt : i % ps.p < ps.p := Nat.mod_lt i hp
      have hres' : y % ps.p = ((i % ps.p) * ps.W) % ps.p := by
        dsimp only [buildPrime] at hres
        rw [Nat.mod_mul_mod, hW]
        exact hres
      exact checkSeedMask38_sound hp hmod_lt hseed heq hres'
    simpa [buildPrime] using hcov

theorem checkAllSpecs_sound {B W : ℕ} {specs : List PrimeSpec}
    (hchk : specs.all (checkPrimeSpec B W) = true) :
    ∀ bp ∈ specs.map (buildPrime B), bp.Sound B W := by
  intro bp hbp
  rcases List.mem_map.mp hbp with ⟨ps, hps, rfl⟩
  exact buildPrime_sound (List.all_eq_true.mp hchk ps hps)

/-- Early-exit GMP `Nat.land` + `Nat.shiftRight` sieve fold over prebuilt prime masks. -/
def sieveAux (acc s0 : ℕ) : List BuiltPrime → ℕ
  | [] => acc
  | bp :: rest =>
    if acc == 0 then 0
    else
      let s := ((s0 % bp.p) * bp.invW) % bp.p
      let m := if s == 0 then bp.mask else bp.mask >>> s
      sieveAux (acc &&& m) s0 rest

private theorem shift_mod_eq {p W invW s0 k : ℕ}
    (hinv : (invW * W) % p = 1) :
    (s0 + k * W) % p = ((((s0 % p) * invW) % p + k) * W) % p := by
  have hs : ((((s0 % p) * invW) % p) * W) % p = s0 % p := by
    calc ((((s0 % p) * invW) % p) * W) % p
        = (((s0 % p) * invW) * W) % p := Nat.mod_mul_mod _ _ _
      _ = ((s0 % p) * (invW * W)) % p := by rw [Nat.mul_assoc]
      _ = ((s0 % p) * ((invW * W) % p)) % p := by rw [Nat.mul_mod_mod]
      _ = (s0 % p * 1) % p := by rw [hinv]
      _ = s0 % p := by rw [Nat.mul_one, Nat.mod_mod]
  calc (s0 + k * W) % p
      = (s0 % p + (k * W) % p) % p := Nat.add_mod _ _ _
    _ = (((((s0 % p) * invW) % p) * W) % p + (k * W) % p) % p := by rw [hs]
    _ = (((s0 % p) * invW) % p * W + k * W) % p := (Nat.add_mod _ _ _).symm
    _ = ((((s0 % p) * invW) % p + k) * W) % p := by rw [← Nat.add_mul]

theorem sieveAux_testBit_of_sol {B W r0 start k x acc : ℕ} {bps : List BuiltPrime}
    (hk : k < B)
    (hsound : ∀ bp ∈ bps, bp.Sound B W)
    (hacc : acc.testBit k = true)
    (heq : x ^ 2 + x + 1 = repunit (r0 + (start + k) * W) 38) :
    (sieveAux acc (r0 + start * W) bps).testBit k = true := by
  induction bps generalizing acc with
  | nil => exact hacc
  | cons bp rest ih =>
    unfold sieveAux
    cases h0 : (acc == 0)
    · simp only [Bool.false_eq_true, ↓reduceIte]
      have hbp : bp.Sound B W := hsound bp (List.mem_cons_self)
      have hrest : ∀ q ∈ rest, q.Sound B W := fun q hq => hsound q (List.mem_cons_of_mem _ hq)
      rcases hbp with ⟨hp, hinv, hcov⟩
      let s0 := r0 + start * W
      let s := ((s0 % bp.p) * bp.invW) % bp.p
      have hs_lt : s < bp.p := Nat.mod_lt _ hp
      have hsk_lt : s + k < B + bp.p := by omega
      have hy_eq : r0 + (start + k) * W = s0 + k * W := by
        dsimp only [s0]; ring
      have hres : (r0 + (start + k) * W) % bp.p = ((s + k) * W) % bp.p := by
        rw [hy_eq]
        exact shift_mod_eq hinv
      have hmask_bit : bp.mask.testBit (s + k) = true := hcov (s + k) hsk_lt x _ heq hres
      have hshifted : (if s == 0 then bp.mask else bp.mask >>> s).testBit k = true := by
        cases hs0 : (s == 0)
        · simp only [Bool.false_eq_true, ↓reduceIte, Nat.testBit_shiftRight]
          exact hmask_bit
        · have hs_eq : s = 0 := beq_iff_eq.mp hs0
          simp only [↓reduceIte]
          simpa [hs_eq] using hmask_bit
      apply ih hrest
      rw [Nat.testBit_and, hacc, hshifted, Bool.true_and]
    · exfalso
      have heq0 : acc = 0 := beq_iff_eq.mp h0
      rw [heq0, Nat.zero_testBit] at hacc
      exact Bool.false_ne_true hacc

/-- Main single-block soundness theorem: if `sieveAux` initialized with `(1 <<< B) - 1`
reduces to `0`, then NO `k < B` yields a `t = 19` solution `y = r0 + (start + k) * W`. -/
theorem sieve_zero_sound {B W r0 start k x : ℕ} {bps : List BuiltPrime}
    (h1 : 1 < r0 + start * W)
    (hk : k < B)
    (hsound : ∀ bp ∈ bps, bp.Sound B W)
    (hzero : sieveAux ((1 <<< B) - 1) (r0 + start * W) bps = 0)
    (heq : (r0 + (start + k) * W - 1) * (x ^ 2 + x + 1) = (r0 + (start + k) * W) ^ 38 - 1) :
    False := by
  have hy_ge : r0 + start * W ≤ r0 + (start + k) * W := by
    have hmul : start * W ≤ (start + k) * W := Nat.mul_le_mul_right W (Nat.le_add_right start k)
    omega
  have hy : 1 < r0 + (start + k) * W := lt_of_lt_of_le h1 hy_ge
  have hr : x ^ 2 + x + 1 = repunit (r0 + (start + k) * W) 38 := eq_repunit38_of_mul_eq hy heq
  have hinit : ((1 <<< B) - 1).testBit k = true := by
    rw [Nat.one_shiftLeft, Nat.testBit_two_pow_sub_one, decide_eq_true hk]
  have ht := sieveAux_testBit_of_sol hk hsound hinit hr
  rw [hzero, Nat.zero_testBit] at ht
  exact Bool.false_ne_true ht

/-! ### 5. Shared-mask batch sieve for multi-block shards -/

/-- Run `sieveAux` over a batch of `s0 = r0 + start * W` values sharing `allOnes` and `bps`. -/
def sieveBatch (allOnes : ℕ) (bps : List BuiltPrime) : List ℕ → Bool
  | [] => true
  | s0 :: rest =>
    if sieveAux allOnes s0 bps == 0 then sieveBatch allOnes bps rest
    else false

theorem sieveBatch_mem_zero {allOnes : ℕ} {bps : List BuiltPrime} {s0s : List ℕ} {s0 : ℕ}
    (hbatch : sieveBatch allOnes bps s0s = true)
    (hmem : s0 ∈ s0s) :
    sieveAux allOnes s0 bps = 0 := by
  induction s0s with
  | nil => cases hmem
  | cons a rest ih =>
    unfold sieveBatch at hbatch
    cases ha : (sieveAux allOnes a bps == 0)
    · simp only [ha, Bool.false_eq_true, ↓reduceIte] at hbatch
    · simp only [ha, ↓reduceIte] at hbatch
      rcases List.mem_cons.mp hmem with rfl | hrest
      · exact beq_iff_eq.mp ha
      · exact ih hbatch hrest

/-- Entry point for a shard: constructs `allOnes` and `bps` ONCE and checks all `s0s`. -/
def checkBatch (B : ℕ) (specs : List PrimeSpec) (s0s : List ℕ) : Bool :=
  let allOnes := (1 <<< B) - 1
  let bps := specs.map (buildPrime B)
  sieveBatch allOnes bps s0s

theorem checkBatch_sound {B W : ℕ} {specs : List PrimeSpec} {s0s : List ℕ}
    {r0 start k x : ℕ}
    (hspecs : specs.all (checkPrimeSpec B W) = true)
    (hbatch : checkBatch B specs s0s = true)
    (hmem : r0 + start * W ∈ s0s)
    (h1 : 1 < r0 + start * W)
    (hk : k < B)
    (heq : (r0 + (start + k) * W - 1) * (x ^ 2 + x + 1) = (r0 + (start + k) * W) ^ 38 - 1) :
    False := by
  have hsound := checkAllSpecs_sound hspecs
  have hzero := sieveBatch_mem_zero hbatch hmem
  exact sieve_zero_sound h1 hk hsound hzero heq

/-- Convenience wrapper for consecutive blocks `start, start + B, ..., start + (numBlocks - 1) * B`
of a single residue `r0` (eliminates writing long `s0` lists in shard files). -/
def mkRangeS0 (W B r0 start numBlocks : ℕ) : List ℕ :=
  (List.range numBlocks).map fun i => r0 + (start + i * B) * W

theorem mem_mkRangeS0 {W B r0 start numBlocks i : ℕ} (hi : i < numBlocks) :
    r0 + (start + i * B) * W ∈ mkRangeS0 W B r0 start numBlocks :=
  List.mem_map.mpr ⟨i, List.mem_range.mpr hi, rfl⟩

/-- Check `numBlocks` consecutive `B`-bit blocks for each `(r0, start)` pair in `entries`. -/
def checkResidueRanges (B W numBlocks : ℕ) (specs : List PrimeSpec)
    (entries : List (ℕ × ℕ)) : Bool :=
  let allOnes := (1 <<< B) - 1
  let bps := specs.map (buildPrime B)
  entries.all fun (r0, start) =>
    sieveBatch allOnes bps (mkRangeS0 W B r0 start numBlocks)

theorem checkResidueRanges_sound {B W numBlocks : ℕ} {specs : List PrimeSpec}
    {entries : List (ℕ × ℕ)} {r0 start i k x : ℕ}
    (hspecs : specs.all (checkPrimeSpec B W) = true)
    (hres : checkResidueRanges B W numBlocks specs entries = true)
    (hmem : (r0, start) ∈ entries)
    (hi : i < numBlocks)
    (h1 : 1 < r0 + start * W)
    (hk : k < B)
    (heq : (r0 + (start + i * B + k) * W - 1) * (x ^ 2 + x + 1) =
      (r0 + (start + i * B + k) * W) ^ 38 - 1) :
    False := by
  have hsound := checkAllSpecs_sound hspecs
  have hbatch := List.all_eq_true.mp hres (r0, start) hmem
  have hzero := sieveBatch_mem_zero hbatch (mem_mkRangeS0 hi)
  have h1' : 1 < r0 + (start + i * B) * W := by
    have hmul : start * W ≤ (start + i * B) * W :=
      Nat.mul_le_mul_right W (Nat.le_add_right start (i * B))
    omega
  exact sieve_zero_sound h1' hk hsound hzero heq

/-! ### 6. Branch A wheel-4 (`W = 60,060 = 12 * 5 * 7 * 11 * 13`) soundness helper -/

def wheel4AllowedBool (r : ℕ) : Bool :=
  allowedResidueFast 5 38 (qrMask 5) (r % 5) &&
  allowedResidueFast 7 38 (qrMask 7) (r % 7) &&
  allowedResidueFast 11 38 (qrMask 11) (r % 11) &&
  allowedResidueFast 13 38 (qrMask 13) (r % 13)

theorem wheel4AllowedBool_eq_true_of_mul_eq {x y : ℕ} (hy : 1 < y)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    wheel4AllowedBool (y % 60060) = true := by
  have hr := eq_repunit38_of_mul_eq hy heq
  have h5 := allowedResidueFast_eq_true_of_eq (p := 5) (by norm_num) hr
  have h7 := allowedResidueFast_eq_true_of_eq (p := 7) (by norm_num) hr
  have h11 := allowedResidueFast_eq_true_of_eq (p := 11) (by norm_num) hr
  have h13 := allowedResidueFast_eq_true_of_eq (p := 13) (by norm_num) hr
  unfold wheel4AllowedBool
  have m5 : y % 60060 % 5 = y % 5 := Nat.mod_mod_of_dvd y (by norm_num)
  have m7 : y % 60060 % 7 = y % 7 := Nat.mod_mod_of_dvd y (by norm_num)
  have m11 : y % 60060 % 11 = y % 11 := Nat.mod_mod_of_dvd y (by norm_num)
  have m13 : y % 60060 % 13 = y % 13 := Nat.mod_mod_of_dvd y (by norm_num)
  simp only [m5, m7, m11, m13, h5, h7, h11, h13, Bool.and_self]

/-- Completeness helper: if `y % 12 = 0` and `y` is a `t = 19` solution with `2001 ≤ y ≤ 610_000_000_000`,
then `y = r0 + (start + i * 2^20 + k) * 60060` with `r0 = y % 60060`, `wheel4AllowedBool r0 = true`,
`start = if r0 ≤ 2000 then 1 else 0`, `i < 10`, and `k < 2^20`. -/
theorem branchA_wheel4_decomp {x y : ℕ}
    (hlo : 2001 ≤ y) (hhi : y ≤ 610000000000)
    (h12 : y % 12 = 0)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    let r0 := y % 60060
    let start := if r0 ≤ 2000 then 1 else 0
    r0 < 60060 ∧
    r0 % 12 = 0 ∧
    wheel4AllowedBool r0 = true ∧
    1 < r0 + start * 60060 ∧
    ∃ i k, i < 10 ∧ k < 2 ^ 20 ∧ y = r0 + (start + i * 2 ^ 20 + k) * 60060 := by
  intro r0 start
  have hr_lt : r0 < 60060 := Nat.mod_lt y (by norm_num)
  have hr_12 : r0 % 12 = 0 := by
    have : y % 60060 % 12 = y % 12 := Nat.mod_mod_of_dvd y (by norm_num)
    rw [this, h12]
  have hw4 : wheel4AllowedBool r0 = true :=
    wheel4AllowedBool_eq_true_of_mul_eq (by omega) heq
  have h1 : 1 < r0 + start * 60060 := by
    dsimp only [start]; split_ifs <;> omega
  let q := y / 60060
  have hdiv : y = r0 + q * 60060 := by
    have := Nat.mod_add_div y 60060
    omega
  have hq_ge : start ≤ q := by
    dsimp only [start]
    split_ifs with hle
    · by_contra hlt
      have hq0 : q = 0 := by omega
      rw [hq0, zero_mul, add_zero] at hdiv
      omega
    · exact Nat.zero_le q
  have hq_sub : q - start < 10 * 2 ^ 20 := by
    have hq_le : q ≤ 10156510 := by
      have hmul : q * 60060 ≤ 610000000000 :=
        calc q * 60060 ≤ r0 + q * 60060 := Nat.le_add_left _ _
          _ = y := hdiv.symm
          _ ≤ 610000000000 := hhi
      by_contra hgt
      have hge : 10156511 ≤ q := by omega
      have hbig : 10156511 * 60060 ≤ q * 60060 := Nat.mul_le_mul_right 60060 hge
      have hover : 610000000000 < 10156511 * 60060 := by norm_num
      exact not_lt_of_ge (le_trans hbig hmul) hover
    have hpow : 10156510 < 10 * 2 ^ 20 := by norm_num
    omega
  refine ⟨hr_lt, hr_12, hw4, h1, (q - start) / 2 ^ 20, (q - start) % 2 ^ 20, ?_, ?_, ?_⟩
  · exact Nat.div_lt_of_lt_mul (by rwa [mul_comm])
  · exact Nat.mod_lt _ (by norm_num)
  · have hdm := Nat.div_add_mod (q - start) (2 ^ 20)
    have hq_eq : q = start + ((q - start) / 2 ^ 20) * 2 ^ 20 + (q - start) % 2 ^ 20 := by
      have hcomm : (q - start) / 2 ^ 20 * 2 ^ 20 = 2 ^ 20 * ((q - start) / 2 ^ 20) := mul_comm _ _
      rw [hcomm]; omega
    calc y = r0 + q * 60060 := hdiv
      _ = r0 + (start + ((q - start) / 2 ^ 20) * 2 ^ 20 + (q - start) % 2 ^ 20) * 60060 := by
          rw [← hq_eq]

/-! ### 7. Verified Branch A 30-prime spec table & 10-block 1-Mbit end-to-end test -/

/-- Optimal top-30 filter primes (excluding wheel-4 `{2,3,5,7,11,13}`) ordered by survival density.
Empirically kills all `7,350` 1-Mbit blocks covering `[2001, 610_000_000_000]` with `y % 12 = 0`
(average `18.55` ops/block, max `30` ops/block, `0` survivors). -/
def branchASpecs30 : List PrimeSpec := [
  { p := 89, W := 60060, invW := 83, seed := 0x1b4eb896a49100f300b4403, fuel := 14 },
  { p := 191, W := 60060, invW := 20, seed := 0x33f30122e620b62aec266324000adc1420ef220a86714d85, fuel := 13 },
  { p := 173, W := 60060, invW := 6, seed := 0x1600c5d78de4b657072d3f61c1e29614b410238002c5, fuel := 13 },
  { p := 233, W := 60060, invW := 151, seed := 0x1d2c1000c888abe44f3c71d02527a88a09ee68375f19bc17243e32f800b, fuel := 13 },
  { p := 137, W := 60060, invW := 33, seed := 0x3616e78810a0713c7bd405f545d28e601b, fuel := 13 },
  { p := 193, W := 60060, invW := 120, seed := 0x1b70cf44e424658b558f16df00f4457924b08f87899062015, fuel := 13 },
  { p := 313, W := 60060, invW := 113, seed := 0x53ad1d5c1051a1b01fd4102ede33a583816d5a6e1c2701f92dfa2850683b778e5c017785400277, fuel := 12 },
  { p := 643, W := 60060, invW := 271, seed := 0x1f4513088ec287c4c2ec1d340e484f45b83c4612b1f96f1b9e6e4a04ebeedb4cad766f8820f9ad14ac9c194ad8e0d9a9d9622a1f4bf48f12d6d42956008a925b181d5528f16509409260804525403e7f, fuel := 11 },
  { p := 257, W := 60060, invW := 56, seed := 0x1873cc57c220ace03ae3433b62bd600f492949bd424e7e635806d1c6a55604f1, fuel := 12 },
  { p := 283, W := 60060, invW := 199, seed := 0x2da0b500aadfdc26017e35c0154c437123ffc3c2b050708cbbc392a08bfd6983310cee1, fuel := 12 },
  { p := 317, W := 60060, invW := 248, seed := 0xd9f42b8c691353547889d402ec848355e11c7e6d2a7e418b899df167bd882cee0a2b060f00c8553, fuel := 12 },
  { p := 577, W := 60060, invW := 344, seed := 0x4f318b170960c24c0eb9c4001047a1e0ac42312e1eb22464b4e616c37d0e51f2a991d34ed384e905246e4246b63dfe8768a9c4c1eddbf557fdd6e33674780c51c150152806dee859, fuel := 11 },
  { p := 73, W := 60060, invW := 23, seed := 0x10aba874b2423e0f52b, fuel := 14 },
  { p := 47, W := 60060, invW := 39, seed := 0x29f94bcd04c1, fuel := 15 },
  { p := 863, W := 60060, invW := 683, seed := 0x4b5575664143867dc8d0c43cf4180d8b1402f151dded9aef8aa1df20e59d6a0946eb082475ac080d955e8d41589417ec76ac4253954ae98e69ef5ed4741e3c6aaeaba778ceda0f440cab9c463c3ccd8b413d208112a186540d3aa4aa18c91005eb5f3ede047093c8175c55ad, fuel := 11 },
  { p := 487, W := 60060, invW := 438, seed := 0x35a308a8243b1211b64c83126b44741d1947fdc6bb3a26075fe75e587a7054ff95c8428a1926fc951905c9056241ea8ec462ee61ca337b931c90e77651, fuel := 12 },
  { p := 991, W := 60060, invW := 147, seed := 0x457e56c5dd9143d0783ce41f4d14a33e4217f1126b8652034449a8b92e9c97c2a09bbd30a68a06db246c9786a6d01610a47ea760ab1964b0c37d7599088a42767a3b0dfbd63d130fc4a06146c670ef46ec088412359a1f901b5b38c72d21c4b5b67ec8359971ced9c0922964473c9c342f46ef20cd976cbd8057851b, fuel := 11 },
  { p := 857, W := 60060, invW := 453, seed := 0x1df29f0479f468813189505eabf104a658a438b30e356f166868a1448dd9fc74d7b2dad2c11916d1e7fcf8d489a0e67d9ce1d2b21432536120068e03dd416a928c0d564001e92d235f74784f89acca77dcd1be804175a4ad33cff2c4a15419c5abc2432d9146dca70b99c01, fuel := 11 },
  { p := 199, W := 60060, invW := 89, seed := 0xd26dce7fe0e62194a563048f13d919c3c527d2ea54c360631, fuel := 13 },
  { p := 419, W := 60060, invW := 126, seed := 0x5645816bbb034e10089224a6409c19719532b7dfc6bb85a201a6ff92d17d9385e727c54314cba36d0dde66aa89ec3810c71534637, fuel := 12 },
  { p := 823, W := 60060, invW := 693, seed := 0x3c720e19e36a1aed60a2e443986c4102d229faf0fa5af1d6e66e31fc658ea80d2c55c0ae8e5cc68ce48142c614a1578536e128064eed7479547f6268129ce932695c477b433809e5143a34ce089ddd426f38d6ca6b8d5612569fb17da510ac1b1c1f8774305c0d, fuel := 11 },
  { p := 607, W := 60060, invW := 515, seed := 0x50ae3fd35968fc8550a54384c587089c2b531a7dcbd43384ada7a39aad0c7a59796dee5683d083ebb722891a81d14b97acc61266f86408d9cad5e00b82fd2522924be38189a21036c9c16ccf, fuel := 11 },
  { p := 683, W := 60060, invW := 357, seed := 0x3a7f4a80108868cbc55dea09a56900c163055c6ac511968b722604aaa0d673b79f75fe0bfe260d26c1d0f040f0ab4bdf3140222aae47f21de162937b995d63cf3564dc40eb359a7228d18e554045e54ff6ea585dc01, fuel := 11 },
  { p := 617, W := 60060, invW := 193, seed := 0x6cbc2248c61cdbdf8a7a462f485393ca36a29b8297583ee21611a977a73763268281da844f94b5b0c94b2191bce5fc23e3cea78909a6419b5a448618ba84510e06ad63005f6aed785f687a3b11, fuel := 11 },
  { p := 131, W := 60060, invW := 112, seed := 0x3808cd65db4ce3ea15e839300fcd2d489, fuel := 13 },
  { p := 647, W := 60060, invW := 204, seed := 0x9dad3acc2bc172177cce2154d6f382b584918e09321f0210b16ed91d97804442422c27f918c70603c2ec476aeb3bb3745e2f6a1b418ee08b870c29d1c8ba7f26d5d34092dfb73f4d8a8e6ec28844be83f, fuel := 11 },
  { p := 109, W := 60060, invW := 1, seed := 0x1b7c6e231f22b2c8881d1df42a25, fuel := 14 },
  { p := 383, W := 60060, invW := 178, seed := 0x1e9c6461a8c6705c93b9344b26802f05a47e13d12e0958ec4f55fa8700af3dea6ebf1abb1888a44013dcb85671fec88d, fuel := 12 },
  { p := 307, W := 60060, invW := 74, seed := 0x1833286b129f11e30a3420af480986c32feb9ec1cf0dd6f8b42449e9cf5bcc826f4b556e8c90d, fuel := 12 },
  { p := 167, W := 60060, invW := 64, seed := 0x785524b86f64609571e80bcbf6522d434d111f9687, fuel := 13 }
]

theorem branchASpecs30_ok :
    branchASpecs30.all (checkPrimeSpec (2 ^ 20) 60060) = true := by
  decide +kernel

def shard00Entries : List (ℕ × ℕ) := [(0, 1), (132, 1), (156, 1), (240, 1), (420, 1), (432, 1), (552, 1), (576, 1), (636, 1), (756, 1), (792, 1), (852, 1), (1020, 1), (1056, 1), (1092, 1), (1212, 1), (1356, 1), (1380, 1), (1416, 1), (1476, 1), (1512, 1), (1560, 1), (1632, 1), (1680, 1), (1692, 1), (1716, 1), (1980, 1), (2112, 0), (2136, 0), (2340, 0), (2352, 0), (2472, 0), (2616, 0), (2736, 0), (2772, 0), (2820, 0), (2940, 0), (3036, 0), (3072, 0), (3096, 0), (3192, 0), (3276, 0), (3360, 0), (3396, 0), (3432, 0), (3540, 0), (3600, 0), (3660, 0), (3696, 0), (3852, 0), (3876, 0), (4020, 0), (4320, 0), (4332, 0), (4380, 0), (4452, 0), (4536, 0), (4656, 0), (4752, 0), (4800, 0), (4920, 0), (4992, 0), (5076, 0), (5112, 0), (5256, 0), (5280, 0), (5376, 0), (5412, 0), (5460, 0), (5472, 0), (5580, 0), (5592, 0), (5700, 0), (6000, 0), (6036, 0), (6096, 0), (6252, 0), (6312, 0), (6372, 0), (6396, 0), (6516, 0), (6636, 0), (6792, 0), (6840, 0), (6972, 0), (7020, 0), (7092, 0), (7152, 0), (7176, 0), (7260, 0), (7296, 0), (7440, 0), (7560, 0), (7572, 0), (7656, 0), (7716, 0), (7812, 0), (8076, 0), (8112, 0), (8220, 0)]
def shard01Entries : List (ℕ × ℕ) := [(8232, 0), (8280, 0), (8352, 0), (8496, 0), (8556, 0), (8580, 0), (8736, 0), (8820, 0), (8892, 0), (8976, 0), (9000, 0), (9156, 0), (9276, 0), (9336, 0), (9372, 0), (9480, 0), (9672, 0), (9792, 0), (9900, 0), (9960, 0), (9996, 0), (10092, 0), (10212, 0), (10260, 0), (10296, 0), (10452, 0), (10536, 0), (10620, 0), (10716, 0), (10740, 0), (10872, 0), (10920, 0), (10932, 0), (10992, 0), (11052, 0), (11352, 0), (11460, 0), (11520, 0), (11676, 0), (11712, 0), (11772, 0), (11856, 0), (11940, 0), (11976, 0), (12012, 0), (12180, 0), (12252, 0), (12276, 0), (12300, 0), (12336, 0), (12432, 0), (12600, 0), (12636, 0), (12720, 0), (12900, 0), (13032, 0), (13116, 0), (13176, 0), (13236, 0), (13260, 0), (13392, 0), (13572, 0), (13656, 0), (13692, 0), (13860, 0), (13896, 0), (13956, 0), (13992, 0), (14016, 0), (14040, 0), (14160, 0), (14280, 0), (14316, 0), (14352, 0), (14436, 0), (14520, 0), (14580, 0), (14616, 0), (14820, 0), (14832, 0), (14940, 0), (14952, 0), (15216, 0), (15240, 0), (15360, 0), (15372, 0), (15420, 0), (15552, 0), (15576, 0), (15612, 0), (15672, 0), (15756, 0), (15840, 0), (15876, 0), (15996, 0), (16032, 0), (16080, 0), (16140, 0), (16200, 0), (16296, 0)]
def shard02Entries : List (ℕ × ℕ) := [(16332, 0), (16392, 0), (16500, 0), (16536, 0), (16800, 0), (16812, 0), (16920, 0), (16932, 0), (16956, 0), (17136, 0), (17292, 0), (17316, 0), (17400, 0), (17472, 0), (17556, 0), (17592, 0), (17712, 0), (17736, 0), (17796, 0), (17856, 0), (18012, 0), (18060, 0), (18180, 0), (18216, 0), (18480, 0), (18516, 0), (18576, 0), (18636, 0), (18720, 0), (18852, 0), (19032, 0), (19116, 0), (19140, 0), (19200, 0), (19272, 0), (19320, 0), (19452, 0), (19500, 0), (19572, 0), (19776, 0), (19896, 0), (19980, 0), (20040, 0), (20196, 0), (20232, 0), (20256, 0), (20292, 0), (20592, 0), (20700, 0), (20760, 0), (20820, 0), (20832, 0), (20880, 0), (20916, 0), (21012, 0), (21036, 0), (21180, 0), (21216, 0), (21300, 0), (21492, 0), (21540, 0), (21756, 0), (21840, 0), (21912, 0), (21960, 0), (21972, 0), (22080, 0), (22272, 0), (22416, 0), (22440, 0), (22476, 0), (22596, 0), (22632, 0), (22752, 0), (22860, 0), (22896, 0), (22932, 0), (23016, 0), (23100, 0), (23196, 0), (23256, 0), (23400, 0), (23472, 0), (23520, 0), (23532, 0), (23556, 0), (23676, 0), (23820, 0), (23940, 0), (23952, 0), (24156, 0), (24180, 0), (24192, 0), (24312, 0), (24456, 0), (24576, 0), (24600, 0), (24612, 0), (24660, 0), (24732, 0)]
def shard03Entries : List (ℕ × ℕ) := [(24780, 0), (24816, 0), (24876, 0), (24912, 0), (25080, 0), (25116, 0), (25236, 0), (25272, 0), (25380, 0), (25440, 0), (25500, 0), (25536, 0), (25656, 0), (25716, 0), (25740, 0), (25872, 0), (26052, 0), (26136, 0), (26160, 0), (26172, 0), (26292, 0), (26376, 0), (26496, 0), (26532, 0), (26592, 0), (26640, 0), (26760, 0), (26796, 0), (26832, 0), (26952, 0), (27060, 0), (27096, 0), (27120, 0), (27216, 0), (27252, 0), (27300, 0), (27372, 0), (27420, 0), (27432, 0), (27456, 0), (27720, 0), (27852, 0), (27876, 0), (27900, 0), (28092, 0), (28152, 0), (28212, 0), (28356, 0), (28476, 0), (28512, 0), (28560, 0), (28680, 0), (28776, 0), (28812, 0), (28932, 0), (29016, 0), (29100, 0), (29136, 0), (29280, 0), (29400, 0), (29412, 0), (29436, 0), (29496, 0), (29616, 0), (30060, 0), (30072, 0), (30120, 0), (30192, 0), (30276, 0), (30336, 0), (30396, 0), (30420, 0), (30492, 0), (30540, 0), (30660, 0), (30732, 0), (30816, 0), (30996, 0), (31116, 0), (31152, 0), (31176, 0), (31200, 0), (31212, 0), (31320, 0), (31332, 0), (31512, 0), (31596, 0), (31680, 0), (31740, 0), (31836, 0), (31992, 0), (32052, 0), (32100, 0), (32136, 0), (32256, 0), (32376, 0), (32520, 0), (32580, 0), (32712, 0), (32760, 0)]
def shard04Entries : List (ℕ × ℕ) := [(32772, 0), (32832, 0), (32892, 0), (32916, 0), (33000, 0), (33180, 0), (33192, 0), (33300, 0), (33312, 0), (33360, 0), (33396, 0), (33552, 0), (33696, 0), (33816, 0), (33852, 0), (33972, 0), (34020, 0), (34092, 0), (34116, 0), (34236, 0), (34320, 0), (34452, 0), (34476, 0), (34560, 0), (34740, 0), (34872, 0), (34896, 0), (34956, 0), (35016, 0), (35076, 0), (35112, 0), (35376, 0), (35412, 0), (35532, 0), (35700, 0), (35736, 0), (35796, 0), (35832, 0), (35880, 0), (35952, 0), (36000, 0), (36036, 0), (36192, 0), (36276, 0), (36300, 0), (36360, 0), (36456, 0), (36612, 0), (36660, 0), (36672, 0), (36792, 0), (37056, 0), (37092, 0), (37140, 0), (37200, 0), (37260, 0), (37392, 0), (37416, 0), (37452, 0), (37512, 0), (37596, 0), (37680, 0), (37716, 0), (37752, 0), (37920, 0), (37980, 0), (38016, 0), (38040, 0), (38172, 0), (38340, 0), (38376, 0), (38460, 0), (38640, 0), (38652, 0), (38772, 0), (38856, 0), (38976, 0), (39072, 0), (39132, 0), (39240, 0), (39312, 0), (39396, 0), (39432, 0), (39576, 0), (39600, 0), (39636, 0), (39696, 0), (39732, 0), (39780, 0), (39900, 0), (39912, 0), (40020, 0), (40056, 0), (40320, 0), (40356, 0), (40416, 0), (40560, 0), (40572, 0), (40692, 0), (40836, 0)]
def shard05Entries : List (ℕ × ℕ) := [(40956, 0), (40980, 0), (41112, 0), (41160, 0), (41292, 0), (41316, 0), (41340, 0), (41412, 0), (41496, 0), (41580, 0), (41616, 0), (41736, 0), (41760, 0), (41820, 0), (41880, 0), (42036, 0), (42072, 0), (42132, 0), (42240, 0), (42432, 0), (42540, 0), (42552, 0), (42600, 0), (42660, 0), (42672, 0), (42876, 0), (43056, 0), (43140, 0), (43212, 0), (43296, 0), (43332, 0), (43476, 0), (43596, 0), (43692, 0), (43752, 0), (43800, 0), (43920, 0), (44112, 0), (44220, 0), (44256, 0), (44280, 0), (44316, 0), (44532, 0), (44592, 0), (44616, 0), (44772, 0), (44856, 0), (44940, 0), (45012, 0), (45036, 0), (45060, 0), (45192, 0), (45240, 0), (45312, 0), (45372, 0), (45516, 0), (45780, 0), (45936, 0), (45996, 0), (46032, 0), (46296, 0), (46332, 0), (46440, 0), (46500, 0), (46572, 0), (46620, 0), (46656, 0), (46752, 0), (46776, 0), (46920, 0), (46956, 0), (47040, 0), (47220, 0), (47280, 0), (47496, 0), (47556, 0), (47580, 0), (47700, 0), (47712, 0), (47892, 0), (47976, 0), (48012, 0), (48180, 0), (48216, 0), (48312, 0), (48336, 0), (48372, 0), (48480, 0), (48600, 0), (48636, 0), (48672, 0), (48756, 0), (48840, 0), (48900, 0), (48936, 0), (49140, 0), (49152, 0), (49212, 0), (49260, 0), (49272, 0)]
def shard06Entries : List (ℕ × ℕ) := [(49296, 0), (49560, 0), (49680, 0), (49692, 0), (49740, 0), (49896, 0), (49932, 0), (49992, 0), (50052, 0), (50076, 0), (50160, 0), (50196, 0), (50316, 0), (50352, 0), (50400, 0), (50472, 0), (50520, 0), (50556, 0), (50616, 0), (50652, 0), (50820, 0), (50856, 0), (50976, 0), (51120, 0), (51240, 0), (51252, 0), (51276, 0), (51396, 0), (51456, 0), (51480, 0), (51612, 0), (51792, 0), (51876, 0), (51900, 0), (51912, 0), (52032, 0), (52116, 0), (52176, 0), (52236, 0), (52332, 0), (52380, 0), (52500, 0), (52536, 0), (52572, 0), (52800, 0), (52836, 0), (52956, 0), (52992, 0), (53040, 0), (53160, 0), (53172, 0), (53352, 0), (53436, 0), (53460, 0), (53520, 0), (53592, 0), (53640, 0), (53772, 0), (53832, 0), (53892, 0), (54096, 0), (54216, 0), (54252, 0), (54300, 0), (54360, 0), (54420, 0), (54516, 0), (54552, 0), (54612, 0), (54672, 0), (54756, 0), (54840, 0), (55020, 0), (55140, 0), (55152, 0), (55176, 0), (55200, 0), (55236, 0), (55356, 0), (55536, 0), (55620, 0), (55812, 0), (55860, 0), (55932, 0), (56016, 0), (56076, 0), (56160, 0), (56232, 0), (56280, 0), (56292, 0), (56400, 0), (56736, 0), (56796, 0), (56856, 0), (56916, 0), (56940, 0), (56952, 0), (57072, 0), (57216, 0), (57252, 0)]
def shard07Entries : List (ℕ × ℕ) := [(57336, 0), (57420, 0), (57576, 0), (57720, 0), (57792, 0), (57840, 0), (57876, 0), (57996, 0), (58116, 0), (58140, 0), (58260, 0), (58452, 0), (58476, 0), (58500, 0), (58512, 0), (58632, 0), (58896, 0), (58920, 0), (58932, 0), (58980, 0), (59040, 0), (59052, 0), (59100, 0), (59136, 0), (59232, 0), (59292, 0), (59400, 0), (59436, 0), (59556, 0), (59592, 0), (59712, 0), (59760, 0), (59820, 0), (59856, 0), (59976, 0)]

def allBranchAEntries : List (ℕ × ℕ) :=
  shard00Entries ++ shard01Entries ++ shard02Entries ++ shard03Entries ++ shard04Entries ++ shard05Entries ++ shard06Entries ++ shard07Entries

/-- Lockstep sorted completeness check over `r = 0, 12, 24, ..., 60048` (`5,005` steps). -/
def checkWheel4SortedAux (r : ℕ) : ℕ → List (ℕ × ℕ) → Bool
  | 0, _ => true
  | fuel + 1, [] => !wheel4AllowedBool r && checkWheel4SortedAux (r + 12) fuel []
  | fuel + 1, (er, ef) :: rest =>
    if er == r then
      (ef == (if Nat.ble r 2000 then 1 else 0)) && checkWheel4SortedAux (r + 12) fuel rest
    else
      !wheel4AllowedBool r && checkWheel4SortedAux (r + 12) fuel ((er, ef) :: rest)

theorem checkWheel4SortedAux_sound :
    ∀ (fuel r : ℕ) (es : List (ℕ × ℕ)),
      checkWheel4SortedAux r fuel es = true →
      ∀ (k : ℕ), k < fuel → wheel4AllowedBool (r + 12 * k) = true →
        (r + 12 * k, if r + 12 * k ≤ 2000 then 1 else 0) ∈ es := by
  intro fuel
  induction fuel with
  | zero => intro _ _ _ k hk; omega
  | succ fuel ih =>
    intro r es hok k hk hsurv
    cases es with
    | nil =>
      simp only [checkWheel4SortedAux, Bool.and_eq_true, Bool.not_eq_true'] at hok
      cases k with
      | zero =>
        simp only [mul_zero, add_zero] at hsurv
        rw [hsurv] at hok; cases hok.1
      | succ k' =>
        have hstep : r + 12 + 12 * k' = r + 12 * (k' + 1) := by ring
        have hmem := ih (r + 12) [] hok.2 k' (by omega) (by rwa [hstep])
        cases hmem
    | cons hd tl =>
      rcases hd with ⟨er, ef⟩
      simp only [checkWheel4SortedAux] at hok
      split at hok
      · rename_i heq
        simp only [beq_iff_eq] at heq
        simp only [Bool.and_eq_true, beq_iff_eq] at hok
        cases k with
        | zero =>
          simp only [mul_zero, add_zero]
          have hfl : ef = (if r ≤ 2000 then 1 else 0) := by
            rw [hok.1]
            by_cases hr : r ≤ 2000
            · simp [Nat.ble_eq.mpr hr, hr]
            · have hb : Nat.ble r 2000 = false := by
                cases h : Nat.ble r 2000
                · rfl
                · exfalso; exact hr (Nat.ble_eq.mp h)
              simp [hb, hr]
          subst heq hfl
          exact List.mem_cons_self
        | succ k' =>
          have hstep : r + 12 + 12 * k' = r + 12 * (k' + 1) := by ring
          have hmem := ih (r + 12) tl hok.2 k' (by omega) (by rwa [hstep])
          rw [← hstep]
          exact List.mem_cons_of_mem _ hmem
      · simp only [Bool.and_eq_true, Bool.not_eq_true'] at hok
        cases k with
        | zero =>
          simp only [mul_zero, add_zero] at hsurv
          rw [hsurv] at hok; cases hok.1
        | succ k' =>
          have hstep : r + 12 + 12 * k' = r + 12 * (k' + 1) := by ring
          have hmem := ih (r + 12) ((er, ef) :: tl) hok.2 k' (by omega) (by rwa [hstep])
          rwa [← hstep]

theorem allBranchA_wheel4_complete :
    checkWheel4SortedAux 0 5005 allBranchAEntries = true := by
  decide +kernel

theorem mem_allBranchAEntries_of_wheel4 {r0 : ℕ}
    (hr_lt : r0 < 60060) (hr_12 : r0 % 12 = 0)
    (hw4 : wheel4AllowedBool r0 = true) :
    (r0, if r0 ≤ 2000 then 1 else 0) ∈ allBranchAEntries := by
  have hk_eq : r0 = 0 + 12 * (r0 / 12) := by omega
  have hk_lt : r0 / 12 < 5005 := by omega
  rw [hk_eq]
  exact checkWheel4SortedAux_sound 5005 0 allBranchAEntries
    allBranchA_wheel4_complete (r0 / 12) hk_lt (by rwa [← hk_eq])

/-- Pure-kernel 1-Mbit GMP sieve across ALL `735/735` wheel-4 residues (`7,350` blocks),
chunked as 8 per-shard theorems matching GHA runs `52623570935..52623598618` so each
kernel reduction stays bounded to ≤ 1,000 1-Mbit blocks. -/
theorem shard00_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard00Entries = true := by
  decide +kernel

theorem shard01_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard01Entries = true := by
  decide +kernel

theorem shard02_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard02Entries = true := by
  decide +kernel

theorem shard03_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard03Entries = true := by
  decide +kernel

theorem shard04_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard04Entries = true := by
  decide +kernel

theorem shard05_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard05Entries = true := by
  decide +kernel

theorem shard06_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard06Entries = true := by
  decide +kernel

theorem shard07_sieve_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 shard07Entries = true := by
  decide +kernel

/-- **Unconditional `GRH=0` closure of `t = 19`, Branch A for `2001 ≤ y ≤ 610,000,000,000`.** -/
theorem t19_branchA_no_sol {x y : ℕ}
    (hlo : 2001 ≤ y) (hhi : y ≤ 610000000000)
    (h12 : y % 12 = 0)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  obtain ⟨hr_lt, hr_12, hw4, h1, i, k, hi, hk, hy⟩ := branchA_wheel4_decomp hlo hhi h12 heq
  have hmem := mem_allBranchAEntries_of_wheel4 hr_lt hr_12 hw4
  rw [hy] at heq
  unfold allBranchAEntries at hmem
  simp only [List.mem_append] at hmem
  rcases hmem with (((((((h | h) | h) | h) | h) | h) | h) | h)
  · exact checkResidueRanges_sound branchASpecs30_ok shard00_sieve_ok h hi h1 hk heq
  · exact checkResidueRanges_sound branchASpecs30_ok shard01_sieve_ok h hi h1 hk heq
  · exact checkResidueRanges_sound branchASpecs30_ok shard02_sieve_ok h hi h1 hk heq
  · exact checkResidueRanges_sound branchASpecs30_ok shard03_sieve_ok h hi h1 hk heq
  · exact checkResidueRanges_sound branchASpecs30_ok shard04_sieve_ok h hi h1 hk heq
  · exact checkResidueRanges_sound branchASpecs30_ok shard05_sieve_ok h hi h1 hk heq
  · exact checkResidueRanges_sound branchASpecs30_ok shard06_sieve_ok h hi h1 hk heq
  · exact checkResidueRanges_sound branchASpecs30_ok shard07_sieve_ok h hi h1 hk heq

end T19BranchABitmaskCore


/-
  Standalone Mathlib-only formalization of the exact `t = 19` spectral
  tightening constants, radical-loss savings, and Branch A / Branch B
  height cutoffs matching `h2_spectral_bridge_full.lean`.

  Constants matching `h2_spectral_bridge_full.lean`:
    slopeLB   = 73639 / 100000
    radLossUB = 34032 / 10000
    overhead  ≤ 113 / 100  (and sharpened here to ≤ 11241 / 10000)

  Results (`namespace T19SpectralTightDelta`):
    1. Tight `log 7` and `overhead` bounds (`overhead_le_tight`, `overhead_le_113`).
    2. Exact `p = 2` radical-loss saving at `t = 19` for all `v ≥ 2` (`4 ∣ y`):
         121 / 2923 ≤ v / 37 - 1 / (2 * (19 * v + 2) - 1)
       yielding saving `radLossUB * (121 / 2923) * Real.log 2`.
    3. Exact `p = 3` active-loss bound at `t = 19` for all `v ≥ 1` (`3 ∣ y`):
         (3 * slopeLB / 2 - 1) + radLossUB * (1 / 34 - 1 / 37)
           = 14177753 / 125800000 ≤ 113 / 1000
       replacing the generic `23 / 100` charge in `gain_active_lower_three`.
    4. Branch A (`y ≡ 0 mod 12`):
         C_A ≤ 17932 / 10000
           ⇒ Real.log y ≤ 271293 / 10000
           ⇒ y ≤ 610000000000 (covered by `drafts/t19_qr_sieve_branchA.log`).
    5. Branch B (`y ≡ 20 mod 36`):
         C_B ≤ 22187 / 10000
           ⇒ Real.log y ≤ 335667 / 10000
           ⇒ y ≤ 380000000000000 (covered by `drafts/t19_qr_sieve_branchB.log`).
    6. Exact `Real.exp` inequalities:
         Real.exp (271293 / 10000) < 610000000000
         Real.exp (335667 / 10000) < 380000000000000
-/


namespace T19SpectralTightDelta

noncomputable section

/-! ### 1. Constants matching `h2_spectral_bridge_full.lean` -/

/-- Rounded-down active slope `S_+(7/4)` matching `h2_spectral_bridge_full.lean`. -/
def slopeLB : ℝ := 73639 / 100000

/-- Rounded-up radical-loss coefficient matching `h2_spectral_bridge_full.lean`. -/
def radLossUB : ℝ := 34032 / 10000

/-- Closed form of `budget (7/4)` from `h2_spectral_bridge_full.lean:2482`. -/
noncomputable def budget74 : ℝ :=
  20 / 3 * Real.log 7 - 28 / 3 * Real.log 2 - 2 * Real.log 3 - 483 / 100

/-- Global spectral overhead `½ log 3 + max 0 (log 3 + budget (7/4))`. -/
noncomputable def overhead : ℝ :=
  1 / 2 * Real.log 3 + max 0 (Real.log 3 + budget74)

/-- Spectral slope gap at `t = 19`. -/
def gap19 : ℝ := 733691 / 11100000

/-- Exact `p = 2` radical-loss saving coefficient `2/37 - 1/79 = 121/2923`. -/
def p2RadSavingCoeff : ℝ := 121 / 2923

/-- Exact `p = 3` active-loss coefficient at `t = 19`. -/
def p3LossExact : ℝ := (3 * slopeLB / 2 - 1) + radLossUB * (1 / 34 - 1 / 37)

/-- Rounded-up `p = 3` active-loss coefficient at `t = 19`. -/
def p3LossUB19 : ℝ := 113 / 1000

/-- Assembled Branch A (`y ≡ 0 mod 12`) constant upper bound at `t = 19`. -/
def constA19 : ℝ := 17932 / 10000

/-- Assembled Branch B (`y ≡ 20 mod 36`) constant upper bound at `t = 19`. -/
def constB19 : ℝ := 22187 / 10000

/-- Branch A log cutoff at `t = 19`. -/
def logBoundA19 : ℝ := 271293 / 10000

/-- Branch B log cutoff at `t = 19`. -/
def logBoundB19 : ℝ := 335667 / 10000

/-- Branch A integer cutoff covered by `drafts/t19_qr_sieve_branchA.log`. -/
def yBoundA19 : ℕ := 610000000000

/-- Branch B integer cutoff covered by `drafts/t19_qr_sieve_branchB.log`. -/
def yBoundB19 : ℕ := 380000000000000

/-- Tight `Real.log 7` upper bound from `7^4 = 2400 * (1 + 1/2400)`. -/
theorem log_seven_lt_tight : Real.log 7 ≤ 19459102 / 10000000 := by
  have h1 : Real.log ((7 : ℝ) ^ 4)
      = Real.log (2 ^ 5 * 3 * 5 ^ 2 : ℝ) + Real.log (1 + 1 / 2400 : ℝ) := by
    rw [← Real.log_mul (by norm_num) (by norm_num)]
    congr 1
    norm_num
  rw [Real.log_pow, Real.log_mul (by norm_num) (by norm_num),
    Real.log_mul (by norm_num) (by norm_num),
    Real.log_pow, Real.log_pow] at h1
  have hsub : Real.log (1 + 1 / 2400 : ℝ) ≤ 1 / 2400 := by
    have h := Real.log_le_sub_one_of_pos (show (0 : ℝ) < 1 + 1 / 2400 by norm_num)
    linarith
  have h2 := Real.log_two_lt_d9
  have h3 := Real.log_three_lt_d9
  have h5 := Real.log_five_lt_d9
  push_cast at h1
  linarith

/-- Sharpened overhead bound `overhead ≤ 11241 / 10000` (exact `1.124054…`). -/
theorem overhead_le_tight : overhead ≤ 11241 / 10000 := by
  have h7 := log_seven_lt_tight
  have h2lo := Real.log_two_gt_d9
  have h3lo := Real.log_three_gt_d9
  have h3hi := Real.log_three_lt_d9
  unfold overhead budget74
  have hmax : max 0 (Real.log 3
      + (20 / 3 * Real.log 7 - 28 / 3 * Real.log 2
        - 2 * Real.log 3 - 483 / 100)) ≤ 57479 / 100000 := by
    apply max_le (by norm_num)
    linarith
  linarith

/-- Coarse overhead bound matching `h2_spectral_bridge_full.lean:2471`. -/
theorem overhead_le_113 : overhead ≤ 113 / 100 := by
  linarith [overhead_le_tight]

/-! ### 2. Exact `p = 2` radical-loss saving at `t = 19` -/

theorem p2_rad_coeff_eq : (2 : ℝ) / 37 - 1 / 79 = 121 / 2923 := by
  norm_num

/-- For all `v ≥ 2` (`4 ∣ y`), the `p = 2` shift `m = 19 * v + 2` saves at least
`121 / 2923` of the `radLossUB` coefficient. -/
theorem p2_rad_coeff_saving {v : ℝ} (hv : 2 ≤ v) :
    121 / 2923 ≤ v / 37 - 1 / (2 * (19 * v + 2) - 1) := by
  have h1 : (2 : ℝ) / 37 ≤ v / 37 := by linarith
  have h2 : 1 / (2 * (19 * v + 2) - 1) ≤ (1 : ℝ) / 79 := by
    apply one_div_le_one_div_of_le (by norm_num)
    linarith
  linarith [p2_rad_coeff_eq]

/-- Weighted `p = 2` radical-loss saving at `t = 19`:
`radLossUB * (121 / 2923) * Real.log 2`. -/
theorem p2_rad_saving_t19 {v : ℝ} (hv : 2 ≤ v) :
    radLossUB * (121 / 2923) * Real.log 2
      ≤ (radLossUB / 37 * v - radLossUB / (2 * (19 * v + 2) - 1)) * Real.log 2 := by
  have hcoeff := p2_rad_coeff_saving hv
  have hrad : 0 ≤ radLossUB := by unfold radLossUB; norm_num
  have hlog2 : 0 ≤ Real.log 2 := Real.log_nonneg (by norm_num)
  have hmul : radLossUB * (121 / 2923)
      ≤ radLossUB * (v / 37 - 1 / (2 * (19 * v + 2) - 1)) :=
    mul_le_mul_of_nonneg_left hcoeff hrad
  have heq : radLossUB * (v / 37 - 1 / (2 * (19 * v + 2) - 1))
      = radLossUB / 37 * v - radLossUB / (2 * (19 * v + 2) - 1) := by
    ring
  rw [heq] at hmul
  exact mul_le_mul_of_nonneg_right hmul hlog2

/-- Tightened per-prime `p = 2` active lower bound expression at `t = 19`. -/
theorem p2_active_bound_t19 {v : ℝ} (hv : 2 ≤ v) :
    slopeLB * (19 * v) - radLossUB / 37 * v
        + 2 * slopeLB + radLossUB * (121 / 2923)
      ≤ slopeLB * (19 * v + 2) - radLossUB / (2 * (19 * v + 2) - 1) := by
  have hcoeff := p2_rad_coeff_saving hv
  have hrad : 0 ≤ radLossUB := by unfold radLossUB; norm_num
  have hmul := mul_le_mul_of_nonneg_left hcoeff hrad
  have heq : radLossUB * (v / 37 - 1 / (2 * (19 * v + 2) - 1))
      = radLossUB / 37 * v - radLossUB / (2 * (19 * v + 2) - 1) := by
    ring
  rw [heq] at hmul
  linarith

/-! ### 3. Exact `p = 3` active-loss bound at `t = 19` -/

theorem p3_loss_exact_eq : p3LossExact = 14177753 / 125800000 := by
  unfold p3LossExact slopeLB radLossUB
  norm_num

/-- Exact `p = 3` active-loss bound at `t = 19` (`≈ 0.1127007 ≤ 0.113`),
replacing the generic `23 / 100` charge in `gain_active_lower_three`. -/
theorem p3_loss_exact_le_113 : p3LossExact ≤ 113 / 1000 := by
  rw [p3_loss_exact_eq]
  norm_num

/-- Saving relative to the generic `23 / 100` constant in `gain_active_lower_three`. -/
theorem p3_loss_saving_vs_generic :
    (117 : ℝ) / 1000 ≤ 23 / 100 - p3LossExact := by
  linarith [p3_loss_exact_le_113]

/-- Per-prime `p = 3` active lower bound expression at `t = 19` for all `v ≥ 1`. -/
theorem p3_active_bound_t19 {v : ℝ} (hv : 1 ≤ v) :
    -radLossUB / 37 * v - p3LossExact
      ≤ 1 - 3 / 2 * slopeLB - radLossUB / (2 * (19 * v - 3 / 2) - 1) := by
  have hrad : 0 ≤ radLossUB := by unfold radLossUB; norm_num
  have h1 : radLossUB / (2 * (19 * v - 3 / 2) - 1) ≤ radLossUB / 34 := by
    apply div_le_div_of_nonneg_left hrad (by norm_num)
    linarith
  have h2 : radLossUB / 37 ≤ radLossUB / 37 * v := by
    apply le_mul_of_one_le_right _ hv
    positivity
  unfold p3LossExact
  linarith

/-- Same `p = 3` active bound with the rounded `113 / 1000` constant. -/
theorem p3_active_bound_t19_113 {v : ℝ} (hv : 1 ≤ v) :
    -radLossUB / 37 * v - 113 / 1000
      ≤ 1 - 3 / 2 * slopeLB - radLossUB / (2 * (19 * v - 3 / 2) - 1) := by
  linarith [p3_active_bound_t19 hv, p3_loss_exact_le_113]

/-! ### 4. Assembled Branch A and Branch B constants at `t = 19` -/

/-- Branch A (`y ≡ 0 mod 12`) assembled constant using the exact `p = 3` loss
and `p = 2` radical-loss saving. -/
noncomputable def constARaw : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - 2 * slopeLB * Real.log 2
    - radLossUB * (121 / 2923) * Real.log 2
    + (2 / 3 + p3LossExact) * Real.log 3
    + 1 / 4500

/-- Branch A constant with rounded `p3LossUB19 = 113 / 1000`. -/
noncomputable def constARawRounded : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - 2 * slopeLB * Real.log 2
    - radLossUB * (121 / 2923) * Real.log 2
    + (2 / 3 + p3LossUB19) * Real.log 3
    + 1 / 4500

/-- Branch B (`y ≡ 20 mod 36`, so `3 ∤ y`) assembled constant using the
`p = 2` radical-loss saving and the off-class `(1/2) log 3` charge. -/
noncomputable def constBRaw : ℝ :=
  2 / 3 * Real.log 4 + 1 / 1000 + overhead
    - 2 * slopeLB * Real.log 2
    - radLossUB * (121 / 2923) * Real.log 2
    + 7 / 6 * Real.log 3
    + 1 / 4500

private theorem log_four_eq : Real.log (4 : ℝ) = 2 * Real.log 2 := by
  rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]
  norm_num

/-- Branch A constant bound from `overhead ≤ 113 / 100` and exact `p = 3` loss. -/
theorem constARaw_le_of_oh113 {oh : ℝ} (hoh : oh ≤ 113 / 100) :
    2 / 3 * Real.log 4 + 1 / 1000 + oh
        - 2 * slopeLB * Real.log 2
        - radLossUB * (121 / 2923) * Real.log 2
        + (2 / 3 + p3LossExact) * Real.log 3
        + 1 / 4500
      ≤ constA19 := by
  rw [log_four_eq, p3_loss_exact_eq]
  unfold slopeLB radLossUB constA19
  have h2lo := Real.log_two_gt_d9
  have h3hi := Real.log_three_lt_d9
  linarith

/-- Branch A constant bound: `constARaw ≤ 17932 / 10000`. -/
theorem constARaw_le : constARaw ≤ constA19 := by
  unfold constARaw
  exact constARaw_le_of_oh113 overhead_le_113

/-- Branch A constant bound holds even with the rounded `p3LossUB19 = 113 / 1000`
using `overhead_le_tight : overhead ≤ 11241 / 10000`. -/
theorem constARawRounded_le : constARawRounded ≤ constA19 := by
  unfold constARawRounded
  rw [log_four_eq]
  unfold slopeLB radLossUB p3LossUB19 constA19
  have hoh := overhead_le_tight
  have h2lo := Real.log_two_gt_d9
  have h3hi := Real.log_three_lt_d9
  linarith

/-- Branch B constant bound from `overhead ≤ 113 / 100`. -/
theorem constBRaw_le_of_oh113 {oh : ℝ} (hoh : oh ≤ 113 / 100) :
    2 / 3 * Real.log 4 + 1 / 1000 + oh
        - 2 * slopeLB * Real.log 2
        - radLossUB * (121 / 2923) * Real.log 2
        + 7 / 6 * Real.log 3
        + 1 / 4500
      ≤ constB19 := by
  rw [log_four_eq]
  unfold slopeLB radLossUB constB19
  have h2lo := Real.log_two_gt_d9
  have h3hi := Real.log_three_lt_d9
  linarith

/-- Branch B constant bound: `constBRaw ≤ 22187 / 10000`. -/
theorem constBRaw_le : constBRaw ≤ constB19 := by
  unfold constBRaw
  exact constBRaw_le_of_oh113 overhead_le_113

/-! ### 5. Spectral cutoffs and exact `Real.exp` inequalities at `t = 19` -/

theorem gap19_eq :
    (slopeLB - 2 / 3) * (19 : ℝ) - (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1))
      = gap19 := by
  unfold slopeLB radLossUB gap19
  norm_num

/-- Branch A pure-arithmetic cutoff at `t = 19`: `L ≤ 271293 / 10000`. -/
theorem cutoff_19_branchA {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constA19) :
    L ≤ logBoundA19 := by
  have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
      - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constA19)
      = gap19 * L - constA19 := by
    rw [← gap19_eq]
    ring
  unfold gap19 at heq
  unfold constA19 at heq h
  unfold logBoundA19
  linarith

/-- Branch B pure-arithmetic cutoff at `t = 19`: `L ≤ 335667 / 10000`. -/
theorem cutoff_19_branchB {L : ℝ}
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * L
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constB19) :
    L ≤ logBoundB19 := by
  have heq : (slopeLB - 2 / 3) * (19 : ℝ) * L
      - ((7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * L + constB19)
      = gap19 * L - constB19 := by
    rw [← gap19_eq]
    ring
  unfold gap19 at heq
  unfold constB19 at heq h
  unfold logBoundB19
  linarith

/-- Exact numeric bound: `exp (271293 / 10000) < 610000000000` (`6.1 × 10^11`). -/
theorem exp_bound_branchA : Real.exp (271293 / 10000) < 610000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 610000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (610000000000 : ℝ)
      = 12 * Real.log 2 + Real.log 3 + 11 * Real.log 5 + Real.log (61 / 60 : ℝ) := by
    rw [show (610000000000 : ℝ) = 2 ^ 12 * 3 * 5 ^ 11 * (61 / 60) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (1 : ℝ) / 61 ≤ Real.log (61 / 60 : ℝ) := by
    have hinv : Real.log (60 / 61 : ℝ) ≤ 60 / 61 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (61 / 60 : ℝ) = -Real.log (60 / 61 : ℝ) := by
      rw [← Real.log_inv]
      norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith

/-- Exact numeric bound: `exp (335667 / 10000) < 380000000000000` (`3.8 × 10^14`). -/
theorem exp_bound_branchB : Real.exp (335667 / 10000) < 380000000000000 := by
  rw [← Real.exp_log (show (0 : ℝ) < 380000000000000 by norm_num)]
  apply Real.exp_lt_exp.mpr
  have hfact : Real.log (380000000000000 : ℝ)
      = 12 * Real.log 2 + Real.log 3 + 15 * Real.log 5 + Real.log (76 / 75 : ℝ) := by
    rw [show (380000000000000 : ℝ) = 2 ^ 12 * 3 * 5 ^ 15 * (76 / 75) by norm_num,
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_mul (by norm_num) (by norm_num),
      Real.log_pow, Real.log_pow]
    norm_num
  have hrem : (1 : ℝ) / 76 ≤ Real.log (76 / 75 : ℝ) := by
    have hinv : Real.log (75 / 76 : ℝ) ≤ 75 / 76 - 1 :=
      Real.log_le_sub_one_of_pos (by norm_num)
    have hneg : Real.log (76 / 75 : ℝ) = -Real.log (75 / 76 : ℝ) := by
      rw [← Real.log_inv]
      norm_num
    linarith
  have h2 := Real.log_two_gt_d9
  have h3 := Real.log_three_gt_d9
  have h5 := Real.log_five_gt_d9
  linarith

/-- Branch A height bound at `t = 19`: `y ≤ 610000000000` (in fact `<`). -/
theorem y_le_branchA_of_ineq {y : ℕ} (hy : 0 < y)
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * Real.log y + constARaw) :
    y ≤ yBoundA19 := by
  have hlog : Real.log (y : ℝ) ≤ logBoundA19 :=
    cutoff_19_branchA (by linarith [constARaw_le])
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 610000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp (271293 / 10000) := Real.exp_le_exp.mpr hlog
      _ < 610000000000 := exp_bound_branchA
  have hnat : y < yBoundA19 := by
    unfold yBoundA19
    exact_mod_cast hlt
  exact hnat.le

/-- Branch B height bound at `t = 19`: `y ≤ 380000000000000` (in fact `<`). -/
theorem y_le_branchB_of_ineq {y : ℕ} (hy : 0 < y)
    (h : (slopeLB - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + radLossUB / (2 * (19 : ℝ) - 1)) * Real.log y + constBRaw) :
    y ≤ yBoundB19 := by
  have hlog : Real.log (y : ℝ) ≤ logBoundB19 :=
    cutoff_19_branchB (by linarith [constBRaw_le])
  have hypos : (0 : ℝ) < y := by exact_mod_cast hy
  have hlt : (y : ℝ) < 380000000000000 := by
    calc (y : ℝ) = Real.exp (Real.log y) := (Real.exp_log hypos).symm
      _ ≤ Real.exp (335667 / 10000) := Real.exp_le_exp.mpr hlog
      _ < 380000000000000 := exp_bound_branchB
  have hnat : y < yBoundB19 := by
    unfold yBoundB19
    exact_mod_cast hlt
  exact hnat.le


end

end T19SpectralTightDelta

namespace T19BranchAClosedGRH0

/-- **End-to-end single-file `t = 19` Branch A closure (`GRH=0`, pure Mathlib Lean 4):**
from the tightened spectral inequality alone, no `t = 19` Branch A solution with `y ≥ 2001` exists. -/
theorem t19_branchA_no_sol_of_ineq {x y : ℕ}
    (hlo : 2001 ≤ y)
    (h12 : y % 12 = 0)
    (hspec : (T19SpectralTightDelta.slopeLB - 2 / 3) * (19 : ℝ) * Real.log y
      ≤ (7 / 6 + T19SpectralTightDelta.radLossUB / (2 * (19 : ℝ) - 1)) * Real.log y
        + T19SpectralTightDelta.constARaw)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have hhi : y ≤ 610000000000 :=
    T19SpectralTightDelta.y_le_branchA_of_ineq (by omega) hspec
  exact T19BranchABitmaskCore.t19_branchA_no_sol hlo hhi h12 heq

#print axioms T19BranchABitmaskCore.allBranchA_wheel4_complete
#print axioms T19BranchABitmaskCore.shard00_sieve_ok
#print axioms T19BranchABitmaskCore.shard01_sieve_ok
#print axioms T19BranchABitmaskCore.shard02_sieve_ok
#print axioms T19BranchABitmaskCore.shard03_sieve_ok
#print axioms T19BranchABitmaskCore.shard04_sieve_ok
#print axioms T19BranchABitmaskCore.shard05_sieve_ok
#print axioms T19BranchABitmaskCore.shard06_sieve_ok
#print axioms T19BranchABitmaskCore.shard07_sieve_ok
#print axioms T19BranchABitmaskCore.t19_branchA_no_sol
#print axioms t19_branchA_no_sol_of_ineq

end T19BranchAClosedGRH0
