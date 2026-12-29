-- Standalone Mathlib-only 1-Mbit GMP periodic-bitmask kernel sieve engine for Goormaghtigh t = 19:
--   (y - 1) * (x^2 + x + 1) = y^38 - 1   (equivalently x^2 + x + 1 = repunit y 38 for y > 1)
-- Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.
-- Designed for fast pure-Lean `decide +kernel` reduction via GMP `Nat.land` / `Nat.shiftRight`.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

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

theorem branchA_r0_zero_10blks_ok :
    checkResidueRanges (2 ^ 20) 60060 10 branchASpecs30 [(0, 1)] = true := by
  decide +kernel

/-- End-to-end proof for residue `r0 = 0` (all 10 1-Mbit blocks, covering every
`2001 ≤ y ≤ 610_000_000_000` with `y % 60060 = 0`). -/
theorem branchA_r0_zero_no_sol {x y : ℕ}
    (hlo : 2001 ≤ y) (hhi : y ≤ 610000000000)
    (h60060 : y % 60060 = 0)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have h12 : y % 12 = 0 := by
    have : y % 60060 % 12 = y % 12 := Nat.mod_mod_of_dvd y (by norm_num)
    rw [← this, h60060]
  obtain ⟨_, _, _, h1, i, k, hi, hk, hy⟩ := branchA_wheel4_decomp hlo hhi h12 heq
  rw [h60060] at hy h1
  simp only [Nat.zero_le, ↓reduceIte] at hy h1
  rw [hy] at heq
  exact checkResidueRanges_sound branchASpecs30_ok branchA_r0_zero_10blks_ok
    (by simp) hi h1 hk heq

end T19BranchABitmaskCore
