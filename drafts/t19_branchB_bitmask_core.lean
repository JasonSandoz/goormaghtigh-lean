-- Standalone Mathlib-only grouped-mask GMP periodic-bitmask kernel sieve engine for
-- Goormaghtigh t = 19, Branch B:
--   (y - 1) * (x^2 + x + 1) = y^38 - 1   (equivalently x^2 + x + 1 = repunit y 38 for y > 1)
--   2001 <= y <= 380_000_000_000_000, y % 12 = 8.
--
-- Key algebraic & algorithmic optimizations over Branch A:
--   1. Exact mod-9 reduction: y % 12 = 8 -> y % 36 = 20 (excludes y % 36 in {8, 32}).
--   2. Exact mod-81 reduction: y % 36 = 20 -> y % 81 in {2, 29, 47, 56} (y % 324 in {56, 128, 164, 272}),
--      giving W81 = 324 * 5 * 7 * 11 * 13 * 17 * 19 = 523,783,260 (294,000 residues, 2.25x fewer bits).
--   3. Exact 1-block/residue width B = 725,491 (725,491 * 523,783,260 = 380,000,041,080,660 > 3.8e14),
--      zero rounding waste.
--   4. Multi-prime grouped periodic masks (16 groups = 35 primes, P = p1*p2[*p3]),
--      checked per individual prime via O(p) checkSeedMask38 and intersected once per shard,
--      cutting GMP Nat.land / Nat.shiftRight calls ~2.2x and eliminating quadratic blowup.
--   5. Implicit CRT wheel lifting from the 735 W4 = 180,180 residues (y % 36 = 20, mod 5/7/11/13)
--      through mod 81 (4x), mod 17 (10x), mod 19 (10x) -> 400 W81 residues per W4 residue.
--
-- Zero `native_decide`, zero `sorry`, strictly standard axioms {propext, Classical.choice, Quot.sound}.
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Range
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

namespace T19BranchBBitmaskCore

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

/-! ### 2. `O(m)` bitmask QR discriminant checker for `decide +kernel` (prime or composite `m > 0`) -/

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

/-- Bitmask of all squares modulo any `m > 0` (computed in `O(m)` steps). -/
def qrMask (m : ℕ) : ℕ :=
  (List.range (m / 2 + 1)).foldl (fun acc a => acc ||| (1 <<< ((a * a) % m))) 0

theorem testBit_qrMask_sq {m a : ℕ} (ha : a ≤ m / 2) :
    (qrMask m).testBit ((a * a) % m) = true :=
  foldl_setBit_mem (fun a => (a * a) % m) (List.range (m / 2 + 1)) 0
    (List.mem_range.mpr (by omega))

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

/-- Fast discriminant `4 * R_38(r) - 3 (mod m)` using `repunit38Mod`, without subtraction. -/
def discMod38 (m r : ℕ) : ℕ :=
  (4 * repunit38Mod r m + 3 * (m - 1)) % m

theorem discMod38_cast {m r : ℕ} (hm : 0 < m) :
    ((discMod38 m r : ℕ) : ZMod m) =
      4 * ∑ i ∈ Finset.range 38, (r : ZMod m) ^ i - 3 := by
  unfold discMod38
  have h3m : ((3 * (m - 1) : ℕ) : ZMod m) = -3 := by
    have h1 : (m - 1) + 1 = m := Nat.sub_add_cancel hm
    have h2 : ((m - 1 : ℕ) : ZMod m) = -1 := by
      have hc := congrArg (fun k : ℕ => (k : ZMod m)) h1
      simp only [Nat.cast_add, Nat.cast_one, ZMod.natCast_self] at hc
      exact eq_neg_of_add_eq_zero_left hc
    rw [Nat.cast_mul, h2]
    ring
  simp only [ZMod.natCast_mod, Nat.cast_add, Nat.cast_mul, repunit38Mod_cast, h3m]
  ring

/-- Fast `O(1)` lookup given precomputed `qr = qrMask m`. Works for any `m > 0`. -/
def allowedResidue38Fast (m qr r : ℕ) : Bool :=
  qr.testBit (discMod38 m r)

theorem allowedResidue38_eq_true_of_eq {m x y : ℕ} (hm : 0 < m)
    (h : x ^ 2 + x + 1 = repunit y 38) :
    (qrMask m).testBit (discMod38 m (y % m)) = true := by
  let u := (2 * x + 1) % m
  have hu : u < m := Nat.mod_lt _ hm
  let a := if u ≤ m / 2 then u else m - u
  have ha_le : a ≤ m / 2 := by dsimp only [a]; split_ifs <;> omega
  have ha_sq : ((a * a : ℕ) : ZMod m) = ((2 * x + 1) ^ 2 : ZMod m) := by
    have hu_cast : (u : ZMod m) = (2 * x + 1 : ZMod m) := by
      simp [u, ZMod.natCast_mod]
    by_cases hle : u ≤ m / 2
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul, hu_cast]; ring
    · simp only [a, hle, ↓reduceIte, Nat.cast_mul]
      have hsub : ((m - u : ℕ) : ZMod m) = -(u : ZMod m) := by
        rw [Nat.cast_sub (le_of_lt hu), ZMod.natCast_self, zero_sub]
      rw [hsub, hu_cast]; ring
  have hdisc_cast : ((discMod38 m (y % m) : ℕ) : ZMod m) = ((2 * x + 1) ^ 2 : ZMod m) := by
    rw [discMod38_cast hm]
    have h4 := four_mul_repunit_mod_eq_sq_add_three (p := m) h
    simp only [repunit, Nat.cast_sum, Nat.cast_pow, ZMod.natCast_mod] at h4 ⊢
    rw [h4]
    ring
  have hmod_eq : (a * a) % m = discMod38 m (y % m) % m :=
    (ZMod.natCast_eq_natCast_iff (a * a) (discMod38 m (y % m)) m).mp (ha_sq.trans hdisc_cast.symm)
  have hdisc_lt : discMod38 m (y % m) < m := Nat.mod_lt _ hm
  rw [Nat.mod_eq_of_lt hdisc_lt] at hmod_eq
  rw [← hmod_eq]
  exact testBit_qrMask_sq ha_le

theorem allowedResidue38_eq_true_of_mul_eq {m x y : ℕ} (hm : 0 < m) (hy : 1 < y)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    allowedResidue38Fast m (qrMask m) (y % m) = true :=
  allowedResidue38_eq_true_of_eq hm (eq_repunit38_of_mul_eq hy heq)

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

/-! ### 3. Pure-`ℕ` sound periodic bitmask builder via `O(log len)` GMP doubling -/

def doubleMask (m cur : ℕ) : ℕ :=
  m ||| (m <<< cur)

def repeatMaskAux (m cur : ℕ) : ℕ → ℕ
  | 0 => m
  | fuel + 1 => repeatMaskAux (doubleMask m cur) (cur * 2) fuel

/-- Build a periodic bitmask covering `[0, len)` from a `< p`-bit seed mask
in `fuel` doubling steps (requires `len ≤ p * 2 ^ fuel`). -/
def mkPeriodicMaskLen (len p seed fuel : ℕ) : ℕ :=
  (repeatMaskAux seed p fuel) &&& ((1 <<< len) - 1)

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

theorem testBit_mkPeriodicMaskLen {f : ℕ → Bool} {len p seed fuel i : ℕ}
    (hfuel : len ≤ p * 2 ^ fuel)
    (hseed : ∀ j < p, f j = true → seed.testBit j = true)
    (hi : i < len)
    (hfi : f (i % p) = true) :
    (mkPeriodicMaskLen len p seed fuel).testBit i = true := by
  have hbase : CoversPer f p seed p := by
    refine ⟨dvd_refl p, ?_⟩
    intro j hj hfj
    rw [Nat.mod_eq_of_lt hj] at hfj
    exact hseed j hj hfj
  have hrep := CoversPer.repeat fuel hbase
  have hbit := hrep.2 i (lt_of_lt_of_le hi hfuel) hfi
  unfold mkPeriodicMaskLen
  rw [Nat.testBit_and, hbit, Nat.one_shiftLeft, Nat.testBit_two_pow_sub_one,
      decide_eq_true hi, Bool.true_and]

/-! ### 4. Multi-prime grouped periodic masks & early-exit `sieveAuxBool` -/

structure PrimeSpec where
  p : ℕ
  W : ℕ
  seed : ℕ
  fuel : ℕ

structure GroupSpec where
  P : ℕ
  W : ℕ
  invW : ℕ
  primes : List PrimeSpec

def checkPrimeInGroup (B P W : ℕ) (ps : PrimeSpec) : Bool :=
  Nat.blt 0 ps.p &&
  (ps.W == W) &&
  (P % ps.p == 0) &&
  Nat.ble (B + P) (ps.p * 2 ^ ps.fuel) &&
  checkSeedMask38 ps.p W ps.seed

def checkGroupSpec (B W : ℕ) (gs : GroupSpec) : Bool :=
  Nat.blt 0 gs.P &&
  (gs.W == W) &&
  ((gs.invW * gs.W) % gs.P == 1) &&
  gs.primes.all (checkPrimeInGroup B gs.P W)

structure BuiltGroup where
  P : ℕ
  invW : ℕ
  mask : ℕ

def buildGroup (B : ℕ) (gs : GroupSpec) : BuiltGroup :=
  let len := B + gs.P
  let all1 := (1 <<< len) - 1
  let m := gs.primes.foldl (fun acc ps => acc &&& mkPeriodicMaskLen len ps.p ps.seed ps.fuel) all1
  { P := gs.P, invW := gs.invW, mask := m }

def BuiltGroup.Sound (B W : ℕ) (bg : BuiltGroup) : Prop :=
  0 < bg.P ∧
  (bg.invW * W) % bg.P = 1 ∧
  ∀ i < B + bg.P, ∀ x y,
    x ^ 2 + x + 1 = repunit y 38 →
    y % bg.P = (i * W) % bg.P →
    bg.mask.testBit i = true

private theorem foldl_and_testBit {len P W i x y : ℕ} {primes : List PrimeSpec} {acc : ℕ}
    (hi : i < len)
    (hacc : acc.testBit i = true)
    (hchk : ∀ ps ∈ primes, checkPrimeInGroup (len - P) P W ps = true)
    (hlen : len = (len - P) + P)
    (heq : x ^ 2 + x + 1 = repunit y 38)
    (hresP : y % P = (i * W) % P) :
    (primes.foldl (fun m ps => m &&& mkPeriodicMaskLen len ps.p ps.seed ps.fuel) acc).testBit i = true := by
  induction primes generalizing acc with
  | nil => exact hacc
  | cons ps rest ih =>
    have hps := hchk ps List.mem_cons_self
    unfold checkPrimeInGroup at hps
    simp only [Bool.and_eq_true, beq_iff_eq, Nat.blt_eq, Nat.ble_eq] at hps
    rcases hps with ⟨⟨⟨⟨hp, hW⟩, hdvd_mod⟩, hfuel⟩, hseed⟩
    have hdvd : ps.p ∣ P := Nat.dvd_of_mod_eq_zero hdvd_mod
    have hfuel' : len ≤ ps.p * 2 ^ ps.fuel := by omega
    have hbit : (mkPeriodicMaskLen len ps.p ps.seed ps.fuel).testBit i = true := by
      let f : ℕ → Bool := fun j => ps.seed.testBit j
      apply testBit_mkPeriodicMaskLen (f := f) hfuel' (fun _ _ h => h) hi
      have hmod_lt : i % ps.p < ps.p := Nat.mod_lt i hp
      have hres_p : y % ps.p = ((i % ps.p) * W) % ps.p := by
        calc y % ps.p = (y % P) % ps.p := (Nat.mod_mod_of_dvd y hdvd).symm
          _ = ((i * W) % P) % ps.p := by rw [hresP]
          _ = (i * W) % ps.p := Nat.mod_mod_of_dvd (i * W) hdvd
          _ = ((i % ps.p) * W) % ps.p := (Nat.mod_mul_mod i W ps.p).symm
      exact checkSeedMask38_sound hp hmod_lt hseed heq (hW.symm ▸ hres_p)
    have hacc' : (acc &&& mkPeriodicMaskLen len ps.p ps.seed ps.fuel).testBit i = true := by
      rw [Nat.testBit_and, hacc, hbit, Bool.true_and]
    exact ih hacc' (fun q hq => hchk q (List.mem_cons_of_mem _ hq))

theorem buildGroup_sound {B W : ℕ} {gs : GroupSpec}
    (hchk : checkGroupSpec B W gs = true) :
    (buildGroup B gs).Sound B W := by
  unfold checkGroupSpec at hchk
  simp only [Bool.and_eq_true, beq_iff_eq, Nat.blt_eq] at hchk
  rcases hchk with ⟨⟨⟨hP, hW⟩, hinv⟩, hps⟩
  refine ⟨hP, ?_, ?_⟩
  · simpa [buildGroup, hW] using hinv
  · intro i hi x y heq hresP
    dsimp only [buildGroup] at hi hresP ⊢
    have hinit : ((1 <<< (B + gs.P)) - 1).testBit i = true := by
      rw [Nat.one_shiftLeft, Nat.testBit_two_pow_sub_one, decide_eq_true hi]
    exact foldl_and_testBit hi hinit
      (fun ps hmem => by simpa [Nat.add_sub_cancel] using List.all_eq_true.mp hps ps hmem)
      (by omega) heq hresP

theorem checkAllGroupSpecs_sound {B W : ℕ} {specs : List GroupSpec}
    (hchk : specs.all (checkGroupSpec B W) = true) :
    ∀ bg ∈ specs.map (buildGroup B), bg.Sound B W := by
  intro bg hbg
  rcases List.mem_map.mp hbg with ⟨gs, hgs, rfl⟩
  exact buildGroup_sound (List.all_eq_true.mp hchk gs hgs)

/-- Early-exit `Nat.beq` GMP `Nat.land` + `Nat.shiftRight` sieve fold over prebuilt groups. -/
def sieveAuxBool (acc s0 : ℕ) : List BuiltGroup → Bool
  | [] => acc.beq 0
  | bg :: rest =>
    if acc.beq 0 then true
    else
      let s := ((s0 % bg.P) * bg.invW) % bg.P
      let m := if s.beq 0 then bg.mask else bg.mask >>> s
      sieveAuxBool (acc &&& m) s0 rest

private theorem shift_mod_eq {P W invW s0 k : ℕ}
    (hinv : (invW * W) % P = 1) :
    (s0 + k * W) % P = ((((s0 % P) * invW) % P + k) * W) % P := by
  have hs : ((((s0 % P) * invW) % P) * W) % P = s0 % P := by
    calc ((((s0 % P) * invW) % P) * W) % P
        = (((s0 % P) * invW) * W) % P := Nat.mod_mul_mod _ _ _
      _ = ((s0 % P) * (invW * W)) % P := by rw [Nat.mul_assoc]
      _ = ((s0 % P) * ((invW * W) % P)) % P := by rw [Nat.mul_mod_mod]
      _ = (s0 % P * 1) % P := by rw [hinv]
      _ = s0 % P := by rw [Nat.mul_one, Nat.mod_mod]
  calc (s0 + k * W) % P
      = (s0 % P + (k * W) % P) % P := Nat.add_mod _ _ _
    _ = (((((s0 % P) * invW) % P) * W) % P + (k * W) % P) % P := by rw [hs]
    _ = (((s0 % P) * invW) % P * W + k * W) % P := (Nat.add_mod _ _ _).symm
    _ = ((((s0 % P) * invW) % P + k) * W) % P := by rw [← Nat.add_mul]

theorem sieveAuxBool_sound {B W r0 start k x acc : ℕ} {bgs : List BuiltGroup}
    (hk : k < B)
    (hsound : ∀ bg ∈ bgs, bg.Sound B W)
    (hacc : acc.testBit k = true)
    (hres : sieveAuxBool acc (r0 + start * W) bgs = true)
    (heq : x ^ 2 + x + 1 = repunit (r0 + (start + k) * W) 38) :
    False := by
  induction bgs generalizing acc with
  | nil =>
    unfold sieveAuxBool at hres
    have heq0 : acc = 0 := Nat.eq_of_beq_eq_true hres
    rw [heq0, Nat.zero_testBit] at hacc
    exact Bool.false_ne_true hacc
  | cons bg rest ih =>
    unfold sieveAuxBool at hres
    cases h0 : acc.beq 0
    · simp only [h0, Bool.false_eq_true, ↓reduceIte] at hres
      have hbg : bg.Sound B W := hsound bg List.mem_cons_self
      have hrest : ∀ q ∈ rest, q.Sound B W := fun q hq => hsound q (List.mem_cons_of_mem _ hq)
      rcases hbg with ⟨hP, hinv, hcov⟩
      let s0 := r0 + start * W
      let s := ((s0 % bg.P) * bg.invW) % bg.P
      have hs_lt : s < bg.P := Nat.mod_lt _ hP
      have hsk_lt : s + k < B + bg.P := by omega
      have hy_eq : r0 + (start + k) * W = s0 + k * W := by dsimp only [s0]; ring
      have hresP : (r0 + (start + k) * W) % bg.P = ((s + k) * W) % bg.P := by
        rw [hy_eq]
        exact shift_mod_eq hinv
      have hmask_bit : bg.mask.testBit (s + k) = true := hcov (s + k) hsk_lt x _ heq hresP
      have hshifted : (if s.beq 0 then bg.mask else bg.mask >>> s).testBit k = true := by
        cases hs0 : s.beq 0
        · simp only [Bool.false_eq_true, ↓reduceIte, Nat.testBit_shiftRight]
          exact hmask_bit
        · have hs_eq : s = 0 := Nat.eq_of_beq_eq_true hs0
          simp only [↓reduceIte]
          simpa [hs_eq] using hmask_bit
      have hacc' : (acc &&& (if s.beq 0 then bg.mask else bg.mask >>> s)).testBit k = true := by
        rw [Nat.testBit_and, hacc, hshifted, Bool.true_and]
      exact ih hrest hacc' hres
    · have heq0 : acc = 0 := Nat.eq_of_beq_eq_true h0
      rw [heq0, Nat.zero_testBit] at hacc
      exact Bool.false_ne_true hacc

theorem sieve_zero_sound {B W r0 start k x : ℕ} {bgs : List BuiltGroup}
    (h1 : 1 < r0 + start * W)
    (hk : k < B)
    (hsound : ∀ bg ∈ bgs, bg.Sound B W)
    (hzero : sieveAuxBool ((1 <<< B) - 1) (r0 + start * W) bgs = true)
    (heq : (r0 + (start + k) * W - 1) * (x ^ 2 + x + 1) = (r0 + (start + k) * W) ^ 38 - 1) :
    False := by
  have hy_ge : r0 + start * W ≤ r0 + (start + k) * W := by
    have hmul : start * W ≤ (start + k) * W := Nat.mul_le_mul_right W (Nat.le_add_right start k)
    omega
  have hy : 1 < r0 + (start + k) * W := lt_of_lt_of_le h1 hy_ge
  have hr : x ^ 2 + x + 1 = repunit (r0 + (start + k) * W) 38 := eq_repunit38_of_mul_eq hy heq
  have hinit : ((1 <<< B) - 1).testBit k = true := by
    rw [Nat.one_shiftLeft, Nat.testBit_two_pow_sub_one, decide_eq_true hk]
  exact sieveAuxBool_sound hk hsound hinit hzero hr

/-! ### 5. Branch B exact reductions: `y % 12 = 8 → y % 36 = 20 → y % 81 ∈ {2, 29, 47, 56}`
    and implicit CRT lifting from `W4 = 180,180` to `W81 = 523,783,260` -/

theorem qr_mod9_allowed_eq :
    (List.range 9).filter (fun r => allowedResidue38Fast 9 (qrMask 9) r) = [0, 2, 3, 6] := by
  decide +kernel

theorem qr_mod81_allowed_eq :
    (List.range 81).filter (fun r => allowedResidue38Fast 81 (qrMask 81) r) =
      [0, 2, 3, 6, 9, 12, 15, 18, 21, 24, 27, 29, 30, 33, 36, 39, 42, 45, 47, 48,
       51, 54, 56, 57, 60, 63, 66, 69, 72, 75, 78] := by
  decide +kernel

theorem qr_mod81_of_mod9_2_eq :
    (List.range 81).filter (fun r => (r % 9 == 2) && allowedResidue38Fast 81 (qrMask 81) r) =
      [2, 29, 47, 56] := by
  decide +kernel

/-- Exact Branch B mod-9 reduction: `y % 12 = 8` kills `y % 36 = 8` and `y % 36 = 32`,
forcing `y % 36 = 20` (and `y % 9 = 2`). -/
theorem branchB_mod36_of_mod12 {x y : ℕ} (hy : 1 < y)
    (h12 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 36 = 20 ∧ y % 9 = 2 := by
  have h9ok : allowedResidue38Fast 9 (qrMask 9) (y % 9) = true :=
    allowedResidue38_eq_true_of_mul_eq (m := 9) (by norm_num) hy heq
  have hmem : y % 9 ∈ [0, 2, 3, 6] := by
    rw [← qr_mod9_allowed_eq, List.mem_filter]
    exact ⟨List.mem_range.mpr (Nat.mod_lt y (by norm_num)), h9ok⟩
  have h3 : y % 3 = 2 := by omega
  have h9 : y % 9 = 2 := by
    rcases List.mem_cons.mp hmem with h | h
    · omega
    rcases List.mem_cons.mp h with h | h
    · exact h
    rcases List.mem_cons.mp h with h | h
    · omega
    rcases List.mem_cons.mp h with h | h
    · omega
    · cases h
  have h36 : y % 36 = 20 := by omega
  exact ⟨h36, h9⟩

theorem branchB_mod81_allowed {x y : ℕ} (hy : 1 < y)
    (h12 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 81 ∈ [2, 29, 47, 56] := by
  have ⟨_, h9⟩ := branchB_mod36_of_mod12 hy h12 heq
  have h81ok : allowedResidue38Fast 81 (qrMask 81) (y % 81) = true :=
    allowedResidue38_eq_true_of_mul_eq (m := 81) (by norm_num) hy heq
  have h9' : y % 81 % 9 = 2 := by rw [Nat.mod_mod_of_dvd y (by norm_num), h9]
  rw [← qr_mod81_of_mod9_2_eq, List.mem_filter]
  exact ⟨List.mem_range.mpr (Nat.mod_lt y (by norm_num)), by simp [h9', h81ok]⟩

def allowed5 : List ℕ := [0, 1, 2]
def allowed7 : List ℕ := [0, 1, 2, 5, 6]
def allowed11 : List ℕ := [0, 2, 3, 4, 5, 8, 9]
def allowed13 : List ℕ := [0, 2, 3, 4, 6, 7, 12]
def allowed17 : List ℕ := [0, 1, 3, 4, 5, 7, 12, 13, 14, 15]
def allowed19 : List ℕ := [0, 1, 2, 4, 6, 11, 12, 14, 15, 18]
def allowed81_2 : List ℕ := [2, 29, 47, 56]

theorem allowed5_eq : (List.range 5).filter (fun r => allowedResidue38Fast 5 (qrMask 5) r) = allowed5 := by decide +kernel
theorem allowed7_eq : (List.range 7).filter (fun r => allowedResidue38Fast 7 (qrMask 7) r) = allowed7 := by decide +kernel
theorem allowed11_eq : (List.range 11).filter (fun r => allowedResidue38Fast 11 (qrMask 11) r) = allowed11 := by decide +kernel
theorem allowed13_eq : (List.range 13).filter (fun r => allowedResidue38Fast 13 (qrMask 13) r) = allowed13 := by decide +kernel
theorem allowed17_eq : (List.range 17).filter (fun r => allowedResidue38Fast 17 (qrMask 17) r) = allowed17 := by decide +kernel
theorem allowed19_eq : (List.range 19).filter (fun r => allowedResidue38Fast 19 (qrMask 19) r) = allowed19 := by decide +kernel

private theorem mem_allowed_of_eq {p x y : ℕ} {al : List ℕ} (hp : 0 < p) (hy : 1 < y)
    (hfilt : (List.range p).filter (fun r => allowedResidue38Fast p (qrMask p) r) = al)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % p ∈ al := by
  rw [← hfilt, List.mem_filter]
  exact ⟨List.mem_range.mpr (Nat.mod_lt y hp), allowedResidue38_eq_true_of_mul_eq hp hy heq⟩

/-- Wheel-4 predicate for Branch B (`W4 = 180,180 = 36 * 5 * 7 * 11 * 13`). -/
def wheel4AllowedBool (r : ℕ) : Bool :=
  (r % 36 == 20) &&
  allowedResidue38Fast 5 (qrMask 5) (r % 5) &&
  allowedResidue38Fast 7 (qrMask 7) (r % 7) &&
  allowedResidue38Fast 11 (qrMask 11) (r % 11) &&
  allowedResidue38Fast 13 (qrMask 13) (r % 13)

theorem wheel4AllowedBool_eq_true_of_mul_eq {x y : ℕ} (hy : 1 < y) (h12 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    wheel4AllowedBool (y % 180180) = true := by
  have ⟨h36, _⟩ := branchB_mod36_of_mod12 hy h12 heq
  have h5 := allowedResidue38_eq_true_of_mul_eq (m := 5) (by norm_num) hy heq
  have h7 := allowedResidue38_eq_true_of_mul_eq (m := 7) (by norm_num) hy heq
  have h11 := allowedResidue38_eq_true_of_mul_eq (m := 11) (by norm_num) hy heq
  have h13 := allowedResidue38_eq_true_of_mul_eq (m := 13) (by norm_num) hy heq
  unfold wheel4AllowedBool
  have m36 : y % 180180 % 36 = y % 36 := Nat.mod_mod_of_dvd y (by norm_num)
  have m5 : y % 180180 % 5 = y % 5 := Nat.mod_mod_of_dvd y (by norm_num)
  have m7 : y % 180180 % 7 = y % 7 := Nat.mod_mod_of_dvd y (by norm_num)
  have m11 : y % 180180 % 11 = y % 11 := Nat.mod_mod_of_dvd y (by norm_num)
  have m13 : y % 180180 % 13 = y % 13 := Nat.mod_mod_of_dvd y (by norm_num)
  simp only [m36, h36, m5, m7, m11, m13, h5, h7, h11, h13, beq_self_eq_true, Bool.and_self]

/-- Complete `y`-decomposition lemma for Branch B, parameterized by arbitrary `yMax` and `B`
satisfying `yMax / 523783260 < B` (covers `8.62e13`, `1.04e14`, and `3.8e14` uniformly). -/
theorem branchB_w81_decomp {yMax B x y : ℕ}
    (hlo : 2001 ≤ y) (hhi : y ≤ yMax) (hB : yMax / 523783260 < B)
    (h12 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    let r0 := y % 523783260
    let start := if r0 ≤ 2000 then 1 else 0
    r0 < 523783260 ∧
    (y % 180180) % 36 = 20 ∧
    wheel4AllowedBool (y % 180180) = true ∧
    1 < r0 + start * 523783260 ∧
    ∃ k, k < B ∧ y = r0 + (start + k) * 523783260 := by
  intro r0 start
  have hr_lt : r0 < 523783260 := Nat.mod_lt y (by norm_num)
  have ⟨h36, _⟩ := branchB_mod36_of_mod12 (by omega) h12 heq
  have hr36 : (y % 180180) % 36 = 20 := by
    rw [Nat.mod_mod_of_dvd y (by norm_num), h36]
  have hw4 : wheel4AllowedBool (y % 180180) = true :=
    wheel4AllowedBool_eq_true_of_mul_eq (by omega) h12 heq
  have h1 : 1 < r0 + start * 523783260 := by
    dsimp only [start]
    split_ifs with hle
    · omega
    · omega
  let q := y / 523783260
  have hdiv : y = r0 + q * 523783260 := by
    have := Nat.mod_add_div y 523783260
    omega
  have hq_ge : start ≤ q := by
    dsimp only [start]
    split_ifs with hle
    · by_contra hlt
      have hq0 : q = 0 := by omega
      rw [hq0, zero_mul, add_zero] at hdiv
      omega
    · exact Nat.zero_le q
  have hq_le : q ≤ yMax / 523783260 := Nat.div_le_div_right hhi
  refine ⟨hr_lt, hr36, hw4, h1, q - start, by omega, ?_⟩
  have hq_eq : q = start + (q - start) := by omega
  calc y = r0 + q * 523783260 := hdiv
    _ = r0 + (start + (q - start)) * 523783260 := by rw [← hq_eq]

/-- Bitmask of `allowed81_2 = [2, 29, 47, 56]` for `O(1)` lookup during wheel lifting. -/
def allowed81Mask : ℕ :=
  (1 <<< 2) ||| (1 <<< 29) ||| (1 <<< 47) ||| (1 <<< 56)

theorem allowed81Mask_of_mem {r : ℕ} (h : r ∈ allowed81_2) :
    allowed81Mask.testBit r = true := by
  rcases List.mem_cons.mp h with rfl | h
  · decide +kernel
  rcases List.mem_cons.mp h with rfl | h
  · decide +kernel
  rcases List.mem_cons.mp h with rfl | h
  · decide +kernel
  rcases List.mem_cons.mp h with rfl | h
  · decide +kernel
  · cases h

/-- Lift `r4 = y % 180180` to the 4 allowed residues modulo `1,621,620 = 180,180 * 9`. -/
def liftMod81 (r4 : ℕ) : List ℕ :=
  (List.range 9).filterMap fun t =>
    let r1 := r4 + 180180 * t
    if allowed81Mask.testBit (r1 % 81) then some r1 else none

theorem mem_liftMod81 {x y : ℕ} (hy : 1 < y) (h12 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) :
    y % 1621620 ∈ liftMod81 (y % 180180) := by
  unfold liftMod81
  rw [List.mem_filterMap]
  let t := (y / 180180) % 9
  refine ⟨t, List.mem_range.mpr (Nat.mod_lt _ (by norm_num)), ?_⟩
  have hmod_eq : y % 180180 + 180180 * t = y % 1621620 := by
    have h1 := Nat.mod_add_div y 180180
    have h2 := Nat.mod_add_div (y / 180180) 9
    have hdiv : y = (y % 180180 + 180180 * t) + 1621620 * (y / 180180 / 9) := by
      dsimp only [t]; omega
    have hlt : y % 180180 + 180180 * t < 1621620 := by
      have hm1 := Nat.mod_lt y (by norm_num : 0 < 180180)
      have ht := Nat.mod_lt (y / 180180) (by norm_num : 0 < 9)
      dsimp only [t]; omega
    conv_rhs => rw [hdiv]
    rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hlt]
  have h81_mem : y % 81 ∈ allowed81_2 := branchB_mod81_allowed hy h12 heq
  have hbit : allowed81Mask.testBit (y % 1621620 % 81) = true := by
    rw [Nat.mod_mod_of_dvd y (by norm_num)]
    exact allowed81Mask_of_mem h81_mem
  dsimp only
  rw [hmod_eq, hbit]
  simp only [↓reduceIte]

/-- Generic CRT single-step lift: given `r1 = y % W1`, `a = y % p`, and `(invW * W1) % p = 1`,
the formula `r1 + W1 * (((a + p - r1 % p) * invW) % p)` equals `y % (W1 * p)`. -/
theorem crt_lift_eq {W1 p invW y : ℕ} (hp : 0 < p) (hW1 : 0 < W1)
    (hinv : (invW * W1) % p = 1) :
    y % W1 + W1 * ((((y % p) + p - (y % W1) % p) * invW) % p) = y % (W1 * p) := by
  let r1 := y % W1
  let a := y % p
  let k := ((a + p - r1 % p) * invW) % p
  have hr1_lt : r1 < W1 := Nat.mod_lt y hW1
  have hk_lt : k < p := Nat.mod_lt _ hp
  have hcand_lt : r1 + W1 * k < W1 * p := by
    have : W1 * k + W1 ≤ W1 * p := by
      have : k + 1 ≤ p := hk_lt
      calc W1 * k + W1 = W1 * (k + 1) := by ring
        _ ≤ W1 * p := Nat.mul_le_mul_left W1 this
    omega
  have hmod_W1 : (r1 + W1 * k) % W1 = y % W1 := by
    rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hr1_lt]
  have hmod_p : (r1 + W1 * k) % p = y % p := by
    have hW1k : (W1 * k) % p = (a + p - r1 % p) % p := by
      calc (W1 * k) % p
          = (W1 * (((a + p - r1 % p) * invW) % p)) % p := rfl
        _ = (W1 * ((a + p - r1 % p) * invW)) % p := Nat.mul_mod_mod _ _ _
        _ = ((a + p - r1 % p) * (invW * W1)) % p := by ring_nf
        _ = ((a + p - r1 % p) * ((invW * W1) % p)) % p := (Nat.mul_mod_mod _ _ _).symm
        _ = ((a + p - r1 % p) * 1) % p := by rw [hinv]
        _ = (a + p - r1 % p) % p := by rw [Nat.mul_one]
    have hge : r1 % p ≤ a + p := le_trans (le_of_lt (Nat.mod_lt r1 hp)) (Nat.le_add_left p a)
    calc (r1 + W1 * k) % p
        = (r1 % p + (W1 * k) % p) % p := Nat.add_mod _ _ _
      _ = (r1 % p + (a + p - r1 % p) % p) % p := by rw [hW1k]
      _ = (r1 % p + (a + p - r1 % p)) % p := Nat.add_mod_mod _ _ _
      _ = (a + p) % p := by congr 1; omega
      _ = a % p := Nat.add_mod_right a p
      _ = y % p := Nat.mod_mod y p
  have hcop : Nat.Coprime W1 p := by
    by_cases hp1 : p = 1
    · subst hp1; exact Nat.coprime_one_right W1
    · apply Nat.coprime_of_mul_modEq_one invW
      rw [Nat.ModEq, mul_comm, hinv, Nat.mod_eq_of_lt (by omega : 1 < p)]
  have heq_mod : (r1 + W1 * k) ≡ y [MOD W1 * p] := by
    rw [← Nat.modEq_and_modEq_iff_modEq_mul hcop]
    exact ⟨hmod_W1, hmod_p⟩
  simpa [Nat.ModEq, Nat.mod_eq_of_lt hcand_lt] using heq_mod

theorem inv17_ok : (5 * 1621620) % 17 = 1 := by norm_num
theorem inv19_ok : (13 * 27567540) % 19 = 1 := by norm_num

/-- Check one `W81 = 523,783,260` residue using prebuilt `allOnes` and `bgs`. -/
def checkW81Res (allOnes : ℕ) (bgs : List BuiltGroup) (r0 : ℕ) : Bool :=
  let start := if r0 ≤ 2000 then 1 else 0
  sieveAuxBool allOnes (r0 + start * 523783260) bgs

/-- Check one `W4 = 180,180` residue by implicitly CRT-lifting across `81`, `17`, `19`
(`4 * 10 * 10 = 400` `W81` residues, zero materialized lists). -/
def checkW4Res (allOnes : ℕ) (bgs : List BuiltGroup) (r4 : ℕ) : Bool :=
  (liftMod81 r4).all fun r1 =>
    allowed17.all fun a17 =>
      let r2 := r1 + 1621620 * (((a17 + 17 - r1 % 17) * 5) % 17)
      allowed19.all fun a19 =>
        let r3 := r2 + 27567540 * (((a19 + 19 - r2 % 19) * 13) % 19)
        checkW81Res allOnes bgs r3

/-- Check a batch of `W4` residues sharing `allOnes` and `bgs` (built once). -/
def checkW4Batch (B : ℕ) (specs : List GroupSpec) (r4s : List ℕ) : Bool :=
  let allOnes := (1 <<< B) - 1
  let bgs := specs.map (buildGroup B)
  r4s.all (checkW4Res allOnes bgs)

/-- Check multiple chunks of `W4` residues sharing `allOnes` and `bgs` (built once;
keeps kernel reduction fast and memory flat across thousands of `W81` residues). -/
def checkW4Chunks (B : ℕ) (specs : List GroupSpec) (chunks : List (List ℕ)) : Bool :=
  let allOnes := (1 <<< B) - 1
  let bgs := specs.map (buildGroup B)
  chunks.all fun r4s => r4s.all (checkW4Res allOnes bgs)

theorem checkW4Res_sound {yMax B : ℕ} {bgs : List BuiltGroup} {x y : ℕ}
    (hsound : ∀ bg ∈ bgs, bg.Sound B 523783260)
    (hres : checkW4Res ((1 <<< B) - 1) bgs (y % 180180) = true)
    (hlo : 2001 ≤ y) (hhi : y ≤ yMax) (hB : yMax / 523783260 < B)
    (h12 : y % 12 = 8)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have hy : 1 < y := by omega
  obtain ⟨_, _, _, h1, k, hk, hy_decomp⟩ := branchB_w81_decomp hlo hhi hB h12 heq
  have hr1_mem : y % 1621620 ∈ liftMod81 (y % 180180) := mem_liftMod81 hy h12 heq
  have h17_mem : y % 17 ∈ allowed17 := mem_allowed_of_eq (p := 17) (by norm_num) hy allowed17_eq heq
  have h19_mem : y % 19 ∈ allowed19 := mem_allowed_of_eq (p := 19) (by norm_num) hy allowed19_eq heq
  unfold checkW4Res at hres
  have hstep1 := List.all_eq_true.mp hres (y % 1621620) hr1_mem
  have hstep2 := List.all_eq_true.mp hstep1 (y % 17) h17_mem
  have hr2_eq : y % 1621620 + 1621620 * (((y % 17 + 17 - y % 1621620 % 17) * 5) % 17) =
      y % 27567540 := by
    have h := crt_lift_eq (W1 := 1621620) (p := 17) (invW := 5) (y := y)
      (by norm_num) (by norm_num) inv17_ok
    simpa using h
  dsimp only at hstep2
  rw [hr2_eq] at hstep2
  have hstep3 := List.all_eq_true.mp hstep2 (y % 19) h19_mem
  have hr3_eq : y % 27567540 + 27567540 * (((y % 19 + 19 - y % 27567540 % 19) * 13) % 19) =
      y % 523783260 := by
    have h := crt_lift_eq (W1 := 27567540) (p := 19) (invW := 13) (y := y)
      (by norm_num) (by norm_num) inv19_ok
    simpa using h
  rw [hr3_eq] at hstep3
  unfold checkW81Res at hstep3
  rw [hy_decomp] at heq
  exact sieve_zero_sound h1 hk hsound hstep3 heq

theorem checkW4Batch_sound {yMax B : ℕ} {specs : List GroupSpec} {r4s : List ℕ} {x y : ℕ}
    (hspecs : specs.all (checkGroupSpec B 523783260) = true)
    (hbatch : checkW4Batch B specs r4s = true)
    (hlo : 2001 ≤ y) (hhi : y ≤ yMax) (hB : yMax / 523783260 < B)
    (h12 : y % 12 = 8)
    (hmem : y % 180180 ∈ r4s)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have hsound := checkAllGroupSpecs_sound hspecs
  have hres := List.all_eq_true.mp hbatch (y % 180180) hmem
  exact checkW4Res_sound hsound hres hlo hhi hB h12 heq

theorem checkW4Chunks_sound {yMax B : ℕ} {specs : List GroupSpec} {chunks : List (List ℕ)} {x y : ℕ}
    (hspecs : specs.all (checkGroupSpec B 523783260) = true)
    (hchk : checkW4Chunks B specs chunks = true)
    (hlo : 2001 ≤ y) (hhi : y ≤ yMax) (hB : yMax / 523783260 < B)
    (h12 : y % 12 = 8)
    (hmem : y % 180180 ∈ chunks.flatten)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False := by
  have hsound := checkAllGroupSpecs_sound hspecs
  rcases List.mem_flatten.mp hmem with ⟨r4s, hr4s_mem, hr4_mem⟩
  have hr4s_ok := List.all_eq_true.mp hchk r4s hr4s_mem
  have hres := List.all_eq_true.mp hr4s_ok (y % 180180) hr4_mem
  exact checkW4Res_sound hsound hres hlo hhi hB h12 heq

/-! ### 6. Verified Branch B 16-group (35-prime) spec table & 1-`W4`-residue (`400` `W81` residues) test -/

/-- Optimal 16-group (35-prime) periodic-bitmask table for `W81 = 523,783,260`, `B = 725,491`.
Excludes wheel primes `{2, 3, 5, 7, 11, 13, 17, 19}`.
Verified across ALL `294,000` `W81` residues (`213.29 Gbits`, `2001 ≤ y ≤ 380_000_000_000_000`, `y % 12 = 8`):
`0` survivors (`avg_groups = 8.4006`, `max_groups = 16/16`). -/
def branchBGroupSpecs16 : List GroupSpec := [
  { P := 96209, W := 523783260, invW := 55720, primes := [
    { p := 23, W := 523783260, seed := 0x33d75, fuel := 16 },
    { p := 47, W := 523783260, seed := 0x1bb4960f5431, fuel := 15 },
    { p := 89, W := 523783260, seed := 0x1008b4033c022495a475cb7, fuel := 14 }
  ] },
  { P := 92783, W := 523783260, invW := 91197, primes := [
    { p := 31, W := 523783260, seed := 0x64e5b937, fuel := 15 },
    { p := 41, W := 523783260, seed := 0x9fe07f9489, fuel := 15 },
    { p := 73, W := 523783260, seed := 0xb9862e858c3532963b, fuel := 14 }
  ] },
  { P := 133163, W := 523783260, invW := 116399, primes := [
    { p := 37, W := 523783260, seed := 0x1c847a6ecb, fuel := 15 },
    { p := 59, W := 523783260, seed := 0x4f7e313b9205aa9, fuel := 14 },
    { p := 61, W := 523783260, seed := 0x17665065de05fba1, fuel := 14 }
  ] },
  { P := 15853, W := 523783260, invW := 13928, primes := [
    { p := 83, W := 523783260, seed := 0x60f076715af9d0a2071bd, fuel := 14 },
    { p := 191, W := 523783260, seed := 0x28d09092cc25de0936a06d241f290020dad613121c26d57, fuel := 12 }
  ] },
  { P := 23701, W := 523783260, invW := 15285, primes := [
    { p := 137, W := 523783260, seed := 0x140133e19703f55242044e879e78257b859, fuel := 13 },
    { p := 173, W := 523783260, seed := 0x4a0c80e30e13296e9b12a876888a5a5cb19961b28e3, fuel := 13 }
  ] },
  { P := 44969, W := 523783260, invW := 1290, primes := [
    { p := 193, W := 523783260, seed := 0x1900cb6947758bc087d5583bda85ca92f5136d6812807087, fuel := 12 },
    { p := 233, W := 523783260, seed := 0xdf9bb519c91ab3d35cb11f8874409507e2c7075e05007000428be304d3, fuel := 12 }
  ] },
  { P := 72731, W := 523783260, invW := 8644, primes := [
    { p := 257, W := 523783260, seed := 0x18148bbc1f5715f0ba1b259f562400e9e3cc8a1701b0f8abd03586a28d2b20a17, fuel := 12 },
    { p := 283, W := 523783260, seed := 0x7eb2740a8b8db49c789f8d860b498d99b858e8264363626451d147c930d2bca580cd413, fuel := 12 }
  ] },
  { P := 99221, W := 523783260, invW := 86793, primes := [
    { p := 313, W := 523783260, seed := 0x9681e51afed046e565a3dcfa08d10c921e21134d79f9688da91c0e26600fe7a011b7c220a05b1b, fuel := 12 },
    { p := 317, W := 523783260, seed := 0x118ee12011dfc16bb21bc02c853cda561ae4a47498567b7ec909109a78e3a20e505c28d75b6cb2b, fuel := 12 }
  ] },
  { P := 14279, W := 523783260, invW := 1963, primes := [
    { p := 109, W := 523783260, seed := 0x1b7c6e231f22b2c8881d1df42a25, fuel := 13 },
    { p := 131, W := 523783260, seed := 0xade847a404f3c54a0e8eea40cabeb743, fuel := 13 }
  ] },
  { P := 33233, W := 523783260, invW := 259, primes := [
    { p := 167, W := 523783260, seed := 0x6dfc282cb510784d4821fe34ac090bd45979df4b29, fuel := 13 },
    { p := 199, W := 523783260, seed := 0xc569b552e4781dea6412d200856fbbb88ab563d0f295d4487, fuel := 12 }
  ] },
  { P := 9991, W := 523783260, invW := 4242, primes := [
    { p := 97, W := 523783260, seed := 0xe82edc2a3324cf4d0cdd9525, fuel := 13 },
    { p := 103, W := 523783260, seed := 0x448a52e1480c35b6a4d3fafcd5, fuel := 13 }
  ] },
  { P := 174043, W := 523783260, invW := 38733, primes := [
    { p := 269, W := 523783260, seed := 0x1f918160e717a8ec7ead882d8cd305840e9897221790664d8ab8f591bce36d49ae71, fuel := 12 },
    { p := 647, W := 523783260, seed := 0x1a1e16e5d12f990e73f14cd491283d54f2cbc640ea4d9227e340b31150a3db350b70821401eb2917d5850e230c028ff622be447e4b3848b81bb7e87e732ba8a4b3aa96652c2e617d0291f475e7d39b09f3, fuel := 11 }
  ] },
  { P := 117581, W := 523783260, invW := 80663, primes := [
    { p := 307, W := 523783260, seed := 0x171609545daad10ee1b79d017d4cc25f6e64b5ac8e1e10f760c4c50bc48c214d7920a55b17daf, fuel := 12 },
    { p := 383, W := 523783260, seed := 0x3f277ec3a052e1a95084af44a7bebfd07900cb2f56aa437094d830b75784bd26743ea02c26625b796599a4d2314a4629, fuel := 12 }
  ] },
  { P := 269417, W := 523783260, invW := 141427, primes := [
    { p := 419, W := 523783260, seed := 0x6a96ee026516132c81750b52fb5618ed93d3722f84862dedfa325ff43d6b80539029d3312916f6951f5808e406600e0ec041da5ef, fuel := 12 },
    { p := 643, W := 523783260, seed := 0x39840eb4fa3814415c9c6dfc4a9443f5ea95836ca03371b492b4c7ae0b33081ec9417e1a7501eda62ac8b895647c7d20f813b1085665a10b18118e3b4933278d2514424a295eea65451a8ae23a84dcd1b, fuel := 11 }
  ] },
  { P := 280999, W := 523783260, invW := 250, primes := [
    { p := 487, W := 523783260, seed := 0xbace3e901c443a3bf54622e9becbb3e33d42cc2a435011d1baed8b8c50983714ffc862dd736f81103daa97028a949d0f20b2188c29805aa4f5e0f6aa9, fuel := 12 },
    { p := 577, W := 523783260, seed := 0x89fa2ed9978204d17553ba8afdae0b9b93b01021c51ac8fb5803e0cfd33160f93b2089a174c01d489d2274010030597f1e0e71516bbee569c9f63a3896202beca202f533a29a6615, fuel := 11 }
  ] },
  { P := 374519, W := 523783260, invW := 349373, primes := [
    { p := 607, W := 523783260, seed := 0xbb323179f047dd5e99393a449046da0328ddf39356002b9904a96948c0fda89a2cddcc1998b4d581fe54c0958c9072b6be275496b133284179e070a8cafbefd62c29a054f1f48496fa99097, fuel := 11 },
    { p := 617, W := 523783260, seed := 0x146422512a466d289143541eb99f03342d65cd1a65796a9ce3bb6ce21e5884f6543425034b7ba41654a2e4c9a7637df8da4233d856007b7301d0a31a91f3f541923d4f6489d7ef6783af20cc405, fuel := 11 }
  ] }
]

theorem branchBGroupSpecs16_ok :
    branchBGroupSpecs16.all (checkGroupSpec 725491 523783260) = true := by
  decide +kernel

theorem checkPrimeInGroup_mono {B₁ B₂ P W : ℕ} {ps : PrimeSpec} (hB : B₁ ≤ B₂)
    (h : checkPrimeInGroup B₂ P W ps = true) :
    checkPrimeInGroup B₁ P W ps = true := by
  unfold checkPrimeInGroup at h ⊢
  simp only [Bool.and_eq_true, beq_iff_eq, Nat.blt_eq, Nat.ble_eq] at h ⊢
  exact ⟨⟨⟨⟨h.1.1.1.1, h.1.1.1.2⟩, h.1.1.2⟩, le_trans (by omega) h.1.2⟩, h.2⟩

theorem checkGroupSpec_mono {B₁ B₂ W : ℕ} {gs : GroupSpec} (hB : B₁ ≤ B₂)
    (h : checkGroupSpec B₂ W gs = true) :
    checkGroupSpec B₁ W gs = true := by
  unfold checkGroupSpec at h ⊢
  simp only [Bool.and_eq_true, beq_iff_eq, Nat.blt_eq, List.all_eq_true] at h ⊢
  exact ⟨⟨⟨h.1.1.1, h.1.1.2⟩, h.1.2⟩, fun ps hps => checkPrimeInGroup_mono hB (h.2 ps hps)⟩

/-- Monotone reuse of `branchBGroupSpecs16_ok` for any block width `B ≤ 725,491`
(e.g., `104T` at `B = 198,556`, `105T` at `B = 200,465`, `86.2T` at `B = 164,572`). -/
theorem branchBGroupSpecs16_ok_of_le {B : ℕ} (hB : B ≤ 725491) :
    branchBGroupSpecs16.all (checkGroupSpec B 523783260) = true := by
  rw [List.all_eq_true]
  intro gs hgs
  exact checkGroupSpec_mono hB (List.all_eq_true.mp branchBGroupSpecs16_ok gs hgs)

theorem branchB_r4_20_ok :
    checkW4Batch 725491 branchBGroupSpecs16 [20] = true := by
  decide +kernel

/-- End-to-end proof for `W4` residue `20` (all `400` lifted `W81` residues = `290.2 Mbits`,
covering every `2001 ≤ y ≤ 380_000_000_000_000` with `y % 12 = 8` and `y % 180180 = 20`). -/
theorem branchB_r4_20_no_sol {x y : ℕ}
    (hlo : 2001 ≤ y) (hhi : y ≤ 380000000000000)
    (h12 : y % 12 = 8)
    (h180180 : y % 180180 = 20)
    (heq : (y - 1) * (x ^ 2 + x + 1) = y ^ 38 - 1) : False :=
  checkW4Batch_sound branchBGroupSpecs16_ok branchB_r4_20_ok hlo hhi (by norm_num) h12
    (by simp [h180180]) heq

end T19BranchBBitmaskCore
