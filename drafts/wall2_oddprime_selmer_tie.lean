/-
  Wall 2 Concrete OddPrime & Selmer Tie (`namespace Wall2OddPrimeSelmerTie`).

  Standalone Mathlib-only Lean 4 module (zero `drafts.*` imports, zero `OAI` imports,
  zero `sorry`, zero `native_decide`).

  Contents:
  1. **Concrete Legendre-character homomorphism (`p` odd prime)**:
     - `legendreChar (p : ℕ) [Fact p.Prime] (hp : p ≠ 2) : (ZMod p)ˣ →* Multiplicative (ZMod 2)`
       mapping squares to `1` (`toAdd = 0`) and non-squares to `ofAdd 1` (`toAdd = 1`).
     - `legendreChar_sq`, `legendreChar_eq_one_iff_isSquare`,
       `legendreChar_eq_of_eq_mul_sq`, `legendreChar_mul_eq_add`,
       and Euler's criterion tie `legendreChar_eq_one_iff_pow`.
  2. **Verbatim mirror of `Wall2DescentPipeline` certificate/tie interfaces**:
     - `P2Cert`, `OddPrimeCert`, `xorMaskAux`, `xorMask`, `survivesP2`, `survivesOdd`,
       `survivesAll`, `checkRangeAll`, `legendreBit`, `basisProd`,
       `SelmerBasisTie`, `P2LocalTie`, `OddPrimeLocalTie`, and the pipeline theorems.
  3. **Concrete `OddPrimeLocalTie` constructor via residue-norm Legendre characters**:
     - `residueLegendreSig (p : ℕ) [Fact p.Prime] (hp : p ≠ 2) {m : ℕ} {K : Type*} [Field K]
       (normAt : Fin m → Kˣ →* (ZMod p)ˣ) : Kˣ →* Multiplicative (Fin m → ZMod 2)`
     - `residueLegendreSig_eq_one_of_sq`, `residueLegendreSig_eq_one_iff_forall_isSquare`,
       `toAdd_residueLegendreSig_eq_legendreBit`
     - `mkOddPrimeLocalTie_of_residue_norms` (bridging `IsSquare`-based allowed-mask
       soundness to `legendreBit` via `legendreChar_eq_one_iff_isSquare`)
     - `oddPrime_survives_of_descent_point`.
  4. **Compact bitmask `SelmerCert` rank certificate engine & `SelmerBasisTie` wiring**:
     - Mirror of `Wall2Grh0T4T10SelmerCerts.SelmerCert` (`M * B = 0`, `L * B = I_r`,
       `B * L + P * M = I_n` over `ZMod 2` ⇒ `Module.finrank (ZMod 2) (LinearMap.ker M.mulVecLin) = r`),
       plus pure-`decide` bitmask checkers (`ofBitmasks`).
     - `mkSelmerBasisTie_of_cl_trivial` wiring a unit-quotient equivalence
       `S.unit K ⧸ (S.unit K)² ≃* K⟮S, 2⟯` (from `Cl_S(K)[2] = 0`) and a finite `𝔽_2`-coordinate
       isomorphism to `SelmerBasisTie R K S s`.
     - `concrete_descent_eq_d0_of_four_dvd`: unified end-to-end theorem combining
       `mkSelmerBasisTie_of_cl_trivial` + `P2LocalTie` + `List OddPrimeCert` (via
       `mkOddPrimeLocalTie_of_residue_norms`), showing any descent point `δ ∈ K⟮S, 2⟯`
       with `4 ∣ y` (`sig2 δ = sig2 d0 ≠ 1`) lands in class `[d0]` in `Kˣ ⧸ (Kˣ)²`.

  ## Honesty note: what remains global
  This file completely discharges the local odd-prime Legendre-character formalism,
  the `OddPrimeLocalTie` construction from residue norm maps, the `ZMod 2` kernel-rank
  certificate soundness, and the wiring from a `Cl_S(K)[2] = 0` unit-quotient basis
  to `SelmerBasisTie` and `descent_class_eq_d0_of_four_dvd`.
  The following global arithmetic inputs remain external per-curve obligations:
  - Concrete `β_j` generator tables for each field `K_t` (their explicit `S`-unit
    coordinates witnessing `sunitCoords` / `hβ_coord`, their `p = 2` local-image
    signatures for `P2LocalTie`, and their mod-`p` residue norms matching
    `OddPrimeCert.lamCols` and `OddPrimeCert.mu`).
  - Unconditional class-group certification (`GRH = 0`) on the curves `t = 12` and
    `t = 14, 15, 16, 17, 18` (where the `Cl_S(K_t)[2] = 0` input supplying `selEquiv`
    currently depends on `GRH = 1`).
-/

import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Matrix.Basic
import Mathlib.Data.Nat.Bitwise
import Mathlib.Data.ZMod.Basic
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.LinearAlgebra.Matrix.ToLin
import Mathlib.NumberTheory.LegendreSymbol.Basic
import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.RingTheory.DedekindDomain.SInteger
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace Wall2OddPrimeSelmerTie

open scoped BigOperators WithZero
open IsDedekindDomain

local notation:max K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

private instance instFactPrimeTwo : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩

/-! ### Part 1: Concrete Legendre-character homomorphism (`p` odd prime) -/

/-- Auxiliary: `(u : ZMod p)` is nonzero as an integer-cast residue. -/
private theorem zmod_unit_val_cast_ne_zero {p : ℕ} [Fact p.Prime] (u : (ZMod p)ˣ) :
    ((((u : ZMod p).val : ℤ)) : ZMod p) ≠ 0 := by
  simp

/-- Multiplicativity of `legendreSym p` on `ZMod.val` representatives. -/
private theorem legendreSym_val_mul {p : ℕ} [Fact p.Prime] (a b : ZMod p) :
    legendreSym p ((a * b).val : ℤ) =
      legendreSym p (a.val : ℤ) * legendreSym p (b.val : ℤ) := by
  rw [← legendreSym.mul, ZMod.val_mul, Int.natCast_emod, Int.natCast_mul]
  exact (legendreSym.mod p ((a.val : ℤ) * (b.val : ℤ))).symm

/-- Concrete quadratic (Legendre) character `(ZMod p)ˣ →* Multiplicative (ZMod 2)` for an odd
    prime `p`, sending quadratic residues to `1` (`toAdd = 0`) and non-residues to
    `Multiplicative.ofAdd 1` (`toAdd = 1`). -/
def legendreChar (p : ℕ) [Fact p.Prime] (_hp : p ≠ 2) :
    (ZMod p)ˣ →* Multiplicative (ZMod 2) where
  toFun u :=
    Multiplicative.ofAdd (if legendreSym p ((u : ZMod p).val : ℤ) = -1 then 1 else 0)
  map_one' := by
    have h1 : ((1 : (ZMod p)ˣ) : ZMod p).val = 1 := ZMod.val_one p
    rw [h1, Nat.cast_one, legendreSym.at_one]
    decide
  map_mul' u v := by
    have hu_pm := legendreSym.eq_one_or_neg_one p (zmod_unit_val_cast_ne_zero u)
    have hv_pm := legendreSym.eq_one_or_neg_one p (zmod_unit_val_cast_ne_zero v)
    have hmul : legendreSym p (((u * v : (ZMod p)ˣ) : ZMod p).val : ℤ) =
        legendreSym p ((u : ZMod p).val : ℤ) * legendreSym p ((v : ZMod p).val : ℤ) := by
      rw [Units.val_mul]
      exact legendreSym_val_mul (u : ZMod p) (v : ZMod p)
    apply Multiplicative.toAdd.injective
    simp only [toAdd_mul, toAdd_ofAdd, hmul]
    rcases hu_pm with hu | hu <;> rcases hv_pm with hv | hv <;> rw [hu, hv] <;> decide

theorem toAdd_legendreChar_eq_one_iff {p : ℕ} [Fact p.Prime] (hp : p ≠ 2) (u : (ZMod p)ˣ) :
    Multiplicative.toAdd (legendreChar p hp u) = 1 ↔
      legendreSym p ((u : ZMod p).val : ℤ) = -1 := by
  change (if legendreSym p ((u : ZMod p).val : ℤ) = -1 then (1 : ZMod 2) else 0) = 1 ↔
    legendreSym p ((u : ZMod p).val : ℤ) = -1
  by_cases h : legendreSym p ((u : ZMod p).val : ℤ) = -1
  · rw [ite_eq_left h]
    exact ⟨fun _ => h, fun _ => rfl⟩
  · rw [ite_eq_right h]
    exact ⟨fun h01 => absurd h01 (by decide), fun hc => absurd hc h⟩

theorem toAdd_legendreChar_eq_zero_iff {p : ℕ} [Fact p.Prime] (hp : p ≠ 2) (u : (ZMod p)ˣ) :
    Multiplicative.toAdd (legendreChar p hp u) = 0 ↔
      legendreSym p ((u : ZMod p).val : ℤ) = 1 := by
  have hpm := legendreSym.eq_one_or_neg_one p (zmod_unit_val_cast_ne_zero u)
  change (if legendreSym p ((u : ZMod p).val : ℤ) = -1 then (1 : ZMod 2) else 0) = 0 ↔
    legendreSym p ((u : ZMod p).val : ℤ) = 1
  rcases hpm with h1 | hm1
  · rw [h1, ite_eq_right (by norm_num)]
    exact ⟨fun _ => rfl, fun _ => rfl⟩
  · rw [hm1, ite_eq_left rfl]
    exact ⟨fun h10 => absurd h10 (by decide), fun h => absurd h (by norm_num)⟩

theorem legendreChar_mul_eq_add {p : ℕ} [Fact p.Prime] (hp : p ≠ 2) (u v : (ZMod p)ˣ) :
    Multiplicative.toAdd (legendreChar p hp (u * v)) =
      Multiplicative.toAdd (legendreChar p hp u) +
        Multiplicative.toAdd (legendreChar p hp v) := by
  rw [map_mul, toAdd_mul]

theorem legendreChar_sq {p : ℕ} [Fact p.Prime] (hp : p ≠ 2) (u : (ZMod p)ˣ) :
    legendreChar p hp (u ^ 2) = 1 := by
  rw [sq, map_mul]
  apply Multiplicative.toAdd.injective
  rw [toAdd_mul, toAdd_one]
  exact CharTwo.add_self_eq_zero _

theorem legendreChar_eq_one_iff_isSquare {p : ℕ} [Fact p.Prime] (hp : p ≠ 2) (u : (ZMod p)ˣ) :
    legendreChar p hp u = 1 ↔ IsSquare (u : ZMod p) := by
  have h1 : legendreChar p hp u = 1 ↔ Multiplicative.toAdd (legendreChar p hp u) = 0 := by
    constructor
    · intro h; rw [h]; rfl
    · intro h; exact Multiplicative.toAdd.injective (by simpa using h)
  rw [h1, toAdd_legendreChar_eq_zero_iff hp u,
      legendreSym.eq_one_iff p (zmod_unit_val_cast_ne_zero u)]
  simp

theorem legendreChar_eq_one_iff_isSquare_units {p : ℕ} [Fact p.Prime] (hp : p ≠ 2)
    (u : (ZMod p)ˣ) :
    legendreChar p hp u = 1 ↔ IsSquare u := by
  rw [legendreChar_eq_one_iff_isSquare hp u]
  constructor
  · rintro ⟨a, ha⟩
    have ha0 : a ≠ 0 := by
      intro h0
      rw [h0, mul_zero] at ha
      exact u.ne_zero ha
    exact ⟨Units.mk0 a ha0, Units.ext (by simpa using ha)⟩
  · rintro ⟨v, hv⟩
    exact ⟨(v : ZMod p), by rw [hv, Units.val_mul]⟩

theorem legendreChar_eq_of_eq_mul_sq {p : ℕ} [Fact p.Prime] (hp : p ≠ 2)
    {u v w : (ZMod p)ˣ} (h : u = v * w ^ 2) :
    legendreChar p hp u = legendreChar p hp v := by
  rw [h, map_mul, legendreChar_sq hp w, mul_one]

/-- Euler's criterion tie: `legendreChar p hp u = 1 ↔ (u : ZMod p) ^ (p / 2) = 1`. -/
theorem legendreChar_eq_one_iff_pow {p : ℕ} [Fact p.Prime] (hp : p ≠ 2) (u : (ZMod p)ˣ) :
    legendreChar p hp u = 1 ↔ (u : ZMod p) ^ (p / 2) = 1 := by
  rw [legendreChar_eq_one_iff_isSquare hp u, ZMod.euler_criterion p u.ne_zero]

/-- Unit form of Euler's criterion tie: `legendreChar p hp u = 1 ↔ u ^ (p / 2) = 1`. -/
theorem legendreChar_eq_one_iff_pow_units {p : ℕ} [Fact p.Prime] (hp : p ≠ 2) (u : (ZMod p)ˣ) :
    legendreChar p hp u = 1 ↔ u ^ (p / 2) = 1 := by
  rw [legendreChar_eq_one_iff_pow hp u]
  constructor
  · intro h; exact Units.ext (by simpa using h)
  · intro h; simpa using congrArg (fun x : (ZMod p)ˣ => (x : ZMod p)) h

/-- Non-residue Euler's criterion tie:
    `legendreChar p hp u = Multiplicative.ofAdd 1 ↔ (u : ZMod p) ^ (p / 2) = -1`. -/
theorem legendreChar_eq_ofAdd_one_iff_pow_eq_neg_one {p : ℕ} [Fact p.Prime] (hp : p ≠ 2)
    (u : (ZMod p)ˣ) :
    legendreChar p hp u = Multiplicative.ofAdd 1 ↔ (u : ZMod p) ^ (p / 2) = -1 := by
  have h1 : legendreChar p hp u = Multiplicative.ofAdd 1 ↔
      Multiplicative.toAdd (legendreChar p hp u) = 1 := by
    constructor
    · intro h; rw [h]; rfl
    · intro h; exact Multiplicative.toAdd.injective (by simpa using h)
  rw [h1, toAdd_legendreChar_eq_one_iff hp u]
  have hpow : (legendreSym p ((u : ZMod p).val : ℤ) : ZMod p) = (u : ZMod p) ^ (p / 2) := by
    simpa using legendreSym.eq_pow p ((u : ZMod p).val : ℤ)
  have hne : (1 : ZMod p) ≠ -1 := by
    intro heq
    have h2 : ((2 : ℕ) : ZMod p) = 0 := by
      have : (1 : ZMod p) + 1 = 0 := by
        calc (1 : ZMod p) + 1 = 1 + (-1) := by rw [← heq]
          _ = 0 := add_neg_cancel 1
      simpa [one_add_one_eq_two] using this
    have hdvd : p ∣ 2 := (ZMod.natCast_eq_zero_iff 2 p).mp h2
    have hle : p ≤ 2 := Nat.le_of_dvd (by decide) hdvd
    have hge : 2 ≤ p := (Fact.out : p.Prime).two_le
    exact hp (le_antisymm hle hge)
  rw [← hpow]
  rcases legendreSym.eq_one_or_neg_one p (zmod_unit_val_cast_ne_zero u) with hpos | hneg
  · rw [hpos]
    simp [hne]
  · rw [hneg]
    simp

/-! ### Part 2: Verbatim mirror of `Wall2DescentPipeline` definitions & theorems -/

/-- `p = 2` local-image certificate. -/
structure P2Cert where
  s : Nat
  m : Nat
  colSigs : List Nat
  allowed : List Nat
  deriving Repr

/-- Odd-prime Legendre-symbol certificate (matches `FakeSelmerExactCerts.PrimeCert`). -/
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
      legendreSym p (a.val : ℤ) * legendreSym p (b.val : ℤ) :=
    legendreSym_val_mul a b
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

/-- Explicitly named global `K⟮S, 2⟯` basis obligation:
    the `s` elements `β_0, ..., β_{s-1} ∈ Kˣ` represent an `F_2`-spanning set
    of `K⟮S, 2⟯`, and `c_d0 < 2^s` represents the base-point class `d0`. -/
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
    norm homomorphisms `normAt k : Kˣ →* ZMod p` (one per splitting factor of `g_{2t}` mod `p`). -/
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
      (powMonoidHom 2 : Kˣ →* Kˣ).range :=
    (QuotientGroup.eq).mp hrep.symm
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
      (powMonoidHom 2 : Kˣ →* Kˣ).range :=
    (QuotientGroup.eq).mp hrep.symm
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

/-- Main unified descent theorem:
    `δ ∈ K⟮S, 2⟯` has class `1` or `[d0]` in `Kˣ ⧸ (Kˣ)²`. -/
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

/-- `4 ∣ y` corollary: when `sig2 δ = sig2 d0 ≠ 1`, the trivial class is excluded. -/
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
    have hsq : δ ∈ (powMonoidHom 2 : Kˣ →* Kˣ).range :=
      (QuotientGroup.eq_one_iff δ).mp h1
    rcases hsq with ⟨u, hu⟩
    have hsig1 : p2tie.sig2 δ = 1 := by
      have : δ = u ^ 2 := by simpa [powMonoidHom_apply] using hu.symm
      rw [this, p2tie.hsig_sq u]
    exact hd0_ne (h4dvd.symm.trans hsig1)
  · exact hd0

/-! ### Part 3: Concrete `OddPrimeLocalTie` constructor via `residueLegendreSig` -/

/-- Product of `m` residue-norm Legendre characters `Kˣ →* Multiplicative (Fin m → ZMod 2)`. -/
def residueLegendreSig (p : ℕ) [Fact p.Prime] (hp : p ≠ 2) {m : ℕ} {K : Type*} [Field K]
    (normAt : Fin m → Kˣ →* (ZMod p)ˣ) :
    Kˣ →* Multiplicative (Fin m → ZMod 2) where
  toFun u :=
    Multiplicative.ofAdd (fun k => Multiplicative.toAdd (legendreChar p hp (normAt k u)))
  map_one' := by
    apply Multiplicative.toAdd.injective
    ext k
    simp [map_one]
  map_mul' u v := by
    apply Multiplicative.toAdd.injective
    ext k
    simp [map_mul, toAdd_mul]

/-- Component `k` of `residueLegendreSig` agrees with `legendreBit` of the residue norm. -/
theorem toAdd_residueLegendreSig_eq_legendreBit (p : ℕ) [Fact p.Prime] (hp : p ≠ 2)
    {m : ℕ} {K : Type*} [Field K] (normAt : Fin m → Kˣ →* (ZMod p)ˣ)
    (u : Kˣ) (k : Fin m) :
    Multiplicative.toAdd (residueLegendreSig p hp normAt u) k =
      if legendreBit ((normAt k u : (ZMod p)ˣ) : ZMod p) then 1 else 0 := by
  change (if legendreSym p (((normAt k u : (ZMod p)ˣ) : ZMod p).val : ℤ) = -1
      then (1 : ZMod 2) else 0) =
    if decide (legendreSym p (((normAt k u : (ZMod p)ˣ) : ZMod p).val : ℤ) = -1) = true
      then (1 : ZMod 2) else 0
  by_cases h : legendreSym p (((normAt k u : (ZMod p)ˣ) : ZMod p).val : ℤ) = -1
  · rw [ite_eq_left h, decide_eq_true h, ite_eq_left rfl]
  · rw [ite_eq_right h, decide_eq_false h, ite_eq_right (by decide)]

/-- Component `k` of `residueLegendreSig` is `1` iff the `k`-th residue norm is a non-square. -/
theorem toAdd_residueLegendreSig_eq_one_iff_not_isSquare (p : ℕ) [Fact p.Prime] (hp : p ≠ 2)
    {m : ℕ} {K : Type*} [Field K] (normAt : Fin m → Kˣ →* (ZMod p)ˣ)
    (u : Kˣ) (k : Fin m) :
    Multiplicative.toAdd (residueLegendreSig p hp normAt u) k = 1 ↔
      ¬ IsSquare ((normAt k u : (ZMod p)ˣ) : ZMod p) := by
  rw [← legendreChar_eq_one_iff_isSquare hp (normAt k u)]
  change Multiplicative.toAdd (legendreChar p hp (normAt k u)) = 1 ↔ _
  constructor
  · intro h1 hchar
    rw [hchar, toAdd_one] at h1
    exact zero_ne_one h1
  · intro hne
    have hne0 : Multiplicative.toAdd (legendreChar p hp (normAt k u)) ≠ 0 :=
      fun h0 => hne (Multiplicative.toAdd.injective (by simpa using h0))
    have hcases : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
    exact (hcases _).resolve_left hne0

/-- `residueLegendreSig` kills all squares in `Kˣ`. -/
theorem residueLegendreSig_eq_one_of_sq (p : ℕ) [Fact p.Prime] (hp : p ≠ 2)
    {m : ℕ} {K : Type*} [Field K] (normAt : Fin m → Kˣ →* (ZMod p)ˣ) (u : Kˣ) :
    residueLegendreSig p hp normAt (u ^ 2) = 1 := by
  apply Multiplicative.toAdd.injective
  ext k
  change Multiplicative.toAdd (legendreChar p hp (normAt k (u ^ 2))) = 0
  rw [map_pow, legendreChar_sq hp (normAt k u), toAdd_one]

theorem residueLegendreSig_eq_of_eq_mul_sq (p : ℕ) [Fact p.Prime] (hp : p ≠ 2)
    {m : ℕ} {K : Type*} [Field K] (normAt : Fin m → Kˣ →* (ZMod p)ˣ)
    {δ γ u : Kˣ} (h : δ = γ * u ^ 2) :
    residueLegendreSig p hp normAt δ = residueLegendreSig p hp normAt γ := by
  rw [h, map_mul, residueLegendreSig_eq_one_of_sq p hp normAt u, mul_one]

theorem residueLegendreSig_eq_one_iff_forall_isSquare (p : ℕ) [Fact p.Prime] (hp : p ≠ 2)
    {m : ℕ} {K : Type*} [Field K] (normAt : Fin m → Kˣ →* (ZMod p)ˣ) (u : Kˣ) :
    residueLegendreSig p hp normAt u = 1 ↔
      ∀ k : Fin m, IsSquare ((normAt k u : (ZMod p)ˣ) : ZMod p) := by
  constructor
  · intro h k
    have hk : Multiplicative.toAdd (legendreChar p hp (normAt k u)) = 0 :=
      congrFun (congrArg Multiplicative.toAdd h) k
    exact (legendreChar_eq_one_iff_isSquare hp (normAt k u)).mp
      (Multiplicative.toAdd.injective (by simpa using hk))
  · intro hall
    apply Multiplicative.toAdd.injective
    ext k
    have hk : legendreChar p hp (normAt k u) = 1 :=
      (legendreChar_eq_one_iff_isSquare hp (normAt k u)).mpr (hall k)
    change Multiplicative.toAdd (legendreChar p hp (normAt k u)) = 0
    rw [hk, toAdd_one]

/-- Helper converting `legendreBit` of a `(ZMod p)ˣ` residue to `decide (¬ IsSquare _)`,
    routed through `legendreChar_eq_one_iff_isSquare`. -/
theorem legendreBit_unit_eq_decide_not_isSquare {p : ℕ} [Fact p.Prime] (hp : p ≠ 2)
    (u : (ZMod p)ˣ) :
    legendreBit (u : ZMod p) = decide (¬ IsSquare (u : ZMod p)) := by
  have h1 : legendreChar p hp u = 1 ↔ IsSquare (u : ZMod p) :=
    legendreChar_eq_one_iff_isSquare hp u
  have hpm := legendreSym.eq_one_or_neg_one p (zmod_unit_val_cast_ne_zero u)
  unfold legendreBit
  by_cases hsq : IsSquare (u : ZMod p)
  · have hch : legendreChar p hp u = 1 := h1.mpr hsq
    have h0 : Multiplicative.toAdd (legendreChar p hp u) = 0 := by rw [hch]; rfl
    have hpos : legendreSym p ((u : ZMod p).val : ℤ) = 1 :=
      (toAdd_legendreChar_eq_zero_iff hp u).mp h0
    rw [hpos, decide_eq_false (by norm_num), decide_eq_false (not_not.mpr hsq)]
  · have hch : legendreChar p hp u ≠ 1 := fun hc => hsq (h1.mp hc)
    have hne : Multiplicative.toAdd (legendreChar p hp u) ≠ 0 :=
      fun h0 => hch (Multiplicative.toAdd.injective (by simpa using h0))
    have hneg : legendreSym p ((u : ZMod p).val : ℤ) = -1 := by
      rcases hpm with hpos | hneg
      · exfalso; exact hne ((toAdd_legendreChar_eq_zero_iff hp u).mpr hpos)
      · exact hneg
    rw [hneg, decide_eq_true rfl, decide_eq_true hsq]

/-- Concrete constructor building `OddPrimeLocalTie β cert` from `m` residue-norm
    homomorphisms `normAt : Fin m → Kˣ →* (ZMod cert.p)ˣ`, column-bit agreement with
    `residueLegendreSig`, and `IsSquare`-based allowed-mask soundness `h_mu`. -/
def mkOddPrimeLocalTie_of_residue_norms {K : Type*} [Field K] {s : Nat}
    (β : Fin s → Kˣ) (cert : OddPrimeCert)
    (hprime : Fact cert.p.Prime)
    (hp : cert.p ≠ 2)
    (hs : cert.lamCols.length = s)
    (m : Nat)
    (hcols_lt : ∀ col ∈ cert.lamCols, col < 2 ^ m)
    (normAt : Fin m → Kˣ →* (ZMod cert.p)ˣ)
    (hcol_bit : ∀ (k : Fin m) (j : Fin cert.lamCols.length),
      (if (cert.lamCols[j]).testBit k.val then (1 : ZMod 2) else 0) =
        Multiplicative.toAdd (@residueLegendreSig cert.p hprime hp m K _ normAt (β (Fin.cast hs j))) k)
    (h_mu : ∀ (δ : Kˣ) (d : Nat),
      (∀ k : Nat, d.testBit k =
        if hk : k < m then
          decide (¬ IsSquare ((normAt ⟨k, hk⟩ δ : (ZMod cert.p)ˣ) : ZMod cert.p))
        else false) →
      d ∈ cert.mu) :
    OddPrimeLocalTie β cert where
  hprime := hprime
  hs := hs
  m := m
  hcols_lt := hcols_lt
  normAt := fun k => (Units.coeHom (ZMod cert.p)).comp (normAt k)
  hnorm_ne := fun k u => (normAt k u).ne_zero
  hcol_bit := fun k j => by
    let _ := hprime
    have hz := hcol_bit k j
    rw [toAdd_residueLegendreSig_eq_legendreBit cert.p hp normAt (β (Fin.cast hs j)) k] at hz
    change (cert.lamCols[j.val]).testBit k.val =
      legendreBit ((normAt k (β (Fin.cast hs j)) : (ZMod cert.p)ˣ) : ZMod cert.p)
    cases h1 : (cert.lamCols[j.val]).testBit k.val <;>
      cases h2 : legendreBit ((normAt k (β (Fin.cast hs j)) : (ZMod cert.p)ˣ) : ZMod cert.p)
    · rfl
    · rw [Fin.getElem_fin, h1, h2] at hz; exact absurd hz (by decide)
    · rw [Fin.getElem_fin, h1, h2] at hz; exact absurd hz (by decide)
    · rfl
  h_mu := fun δ d hd => by
    let _ := hprime
    refine h_mu δ d fun k => ?_
    rw [hd k]
    by_cases hk : k < m
    · rw [dite_eq_left hk, dite_eq_left hk]
      exact legendreBit_unit_eq_decide_not_isSquare hp (normAt ⟨k, hk⟩ δ)
    · rw [dite_eq_right hk, dite_eq_right hk]

/-- Direct survival corollary for a descent point represented by bitmask `c`, constructed from
    concrete residue-norm Legendre characters without manually assembling `OddPrimeLocalTie`. -/
theorem oddPrime_survives_of_descent_point {K : Type*} [Field K] {s : Nat}
    (β : Fin s → Kˣ) (cert : OddPrimeCert)
    (hprime : Fact cert.p.Prime)
    (hp : cert.p ≠ 2)
    (hs : cert.lamCols.length = s)
    (m : Nat)
    (hcols_lt : ∀ col ∈ cert.lamCols, col < 2 ^ m)
    (normAt : Fin m → Kˣ →* (ZMod cert.p)ˣ)
    (hcol_bit : ∀ (k : Fin m) (j : Fin cert.lamCols.length),
      (if (cert.lamCols[j]).testBit k.val then (1 : ZMod 2) else 0) =
        Multiplicative.toAdd (@residueLegendreSig cert.p hprime hp m K _ normAt (β (Fin.cast hs j))) k)
    (h_mu : ∀ (δ : Kˣ) (d : Nat),
      (∀ k : Nat, d.testBit k =
        if hk : k < m then
          decide (¬ IsSquare ((normAt ⟨k, hk⟩ δ : (ZMod cert.p)ˣ) : ZMod cert.p))
        else false) →
      d ∈ cert.mu)
    {δ : Kˣ} {c : Nat}
    (hrep : QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ = basisProd β c) :
    survivesOdd cert c = true :=
  survives_odd_of_tie
    (mkOddPrimeLocalTie_of_residue_norms β cert hprime hp hs m hcols_lt normAt hcol_bit h_mu)
    hrep

/-- Bundled concrete residue-norm witness for an `OddPrimeCert`. -/
structure OddPrimeNormWitness {K : Type*} [Field K] {s : Nat} (β : Fin s → Kˣ)
    (cert : OddPrimeCert) where
  hprime : Fact cert.p.Prime
  hp : cert.p ≠ 2
  hs : cert.lamCols.length = s
  m : Nat
  hcols_lt : ∀ col ∈ cert.lamCols, col < 2 ^ m
  normAt : Fin m → Kˣ →* (ZMod cert.p)ˣ
  hcol_bit : ∀ (k : Fin m) (j : Fin cert.lamCols.length),
    (if (cert.lamCols[j]).testBit k.val then (1 : ZMod 2) else 0) =
      Multiplicative.toAdd (@residueLegendreSig cert.p hprime hp m K _ normAt (β (Fin.cast hs j))) k
  h_mu : ∀ (δ : Kˣ) (d : Nat),
    (∀ k : Nat, d.testBit k =
      if hk : k < m then
        decide (¬ IsSquare ((normAt ⟨k, hk⟩ δ : (ZMod cert.p)ˣ) : ZMod cert.p))
      else false) →
    d ∈ cert.mu

/-- Convert an `OddPrimeNormWitness` into an `OddPrimeLocalTie`. -/
def OddPrimeNormWitness.toLocalTie {K : Type*} [Field K] {s : Nat} {β : Fin s → Kˣ}
    {cert : OddPrimeCert} (w : OddPrimeNormWitness β cert) : OddPrimeLocalTie β cert :=
  mkOddPrimeLocalTie_of_residue_norms β cert w.hprime w.hp w.hs w.m w.hcols_lt
    w.normAt w.hcol_bit w.h_mu

/-! ### Part 4: Diamond-free `ZMod 2`-modules & compact bitmask `SelmerCert` engine -/

/-- `ZMod 2`-module structure on any additive commutative monoid killed by `2`. -/
@[instance_reducible]
def zmod2ModuleOfTwoNsmul {A : Type*} [AddCommMonoid A] (h2 : ∀ x : A, (2 : ℕ) • x = 0) :
    Module (ZMod 2) A where
  smul a x := (a.val : ℕ) • x
  one_smul x := one_nsmul x
  mul_smul a b x := by
    change ((a * b).val : ℕ) • x = (a.val : ℕ) • ((b.val : ℕ) • x)
    rw [ZMod.val_mul, ← mul_nsmul']
    have hmod : a.val * b.val = a.val * b.val % 2 + (a.val * b.val / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  smul_zero a := nsmul_zero _
  smul_add a x y := nsmul_add x y _
  add_smul a b x := by
    change ((a + b).val : ℕ) • x = (a.val : ℕ) • x + (b.val : ℕ) • x
    rw [ZMod.val_add, ← add_nsmul]
    have hmod : a.val + b.val = (a.val + b.val) % 2 + ((a.val + b.val) / 2) * 2 :=
      (Nat.div_add_mod _ 2).symm.trans (by ring)
    conv_rhs => rw [hmod]
    rw [add_nsmul, mul_nsmul', h2, nsmul_zero, add_zero]
  zero_smul x := zero_nsmul x

section GenericSelmer2

variable {R K : Type*} [CommRing R] [IsDedekindDomain R]
  [Field K] [Algebra R K] [IsFractionRing R K]

theorem selmer2_sq_eq_one (S : Set (HeightOneSpectrum R)) (x : K⟮S, 2⟯) :
    x ^ 2 = 1 := by
  rcases x with ⟨q, _⟩
  obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective q
  apply Subtype.ext
  change (QuotientGroup.mk u : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) ^ 2 = 1
  rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
  exact ⟨u, rfl⟩

theorem sunitQuot2_sq_eq_one (S : Set (HeightOneSpectrum R))
    (x : S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) :
    x ^ 2 = 1 := by
  obtain ⟨u, rfl⟩ := QuotientGroup.mk_surjective x
  rw [← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
  exact ⟨u, rfl⟩

theorem selmer2_two_nsmul_eq_zero (S : Set (HeightOneSpectrum R))
    (x : Additive (K⟮S, 2⟯)) :
    (2 : ℕ) • x = 0 := by
  show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
  rw [selmer2_sq_eq_one]

theorem sunitQuot2_two_nsmul_eq_zero (S : Set (HeightOneSpectrum R))
    (x : Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range)) :
    (2 : ℕ) • x = 0 := by
  show Additive.ofMul (Additive.toMul x ^ 2) = Additive.ofMul 1
  rw [sunitQuot2_sq_eq_one]

@[instance_reducible]
noncomputable def instZMod2Selmer2 (S : Set (HeightOneSpectrum R)) :
    Module (ZMod 2) (Additive (K⟮S, 2⟯)) :=
  zmod2ModuleOfTwoNsmul (selmer2_two_nsmul_eq_zero S)

@[instance_reducible]
noncomputable def instZMod2SUnitQuot2 (S : Set (HeightOneSpectrum R)) :
    Module (ZMod 2) (Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range)) :=
  zmod2ModuleOfTwoNsmul (sunitQuot2_two_nsmul_eq_zero S)

end GenericSelmer2

/-- Decode a natural number bitmask into a length-`n` vector over `ZMod 2`. -/
def bitVecZ2 (n : ℕ) (a : ℕ) : Fin n → ZMod 2 :=
  fun j => if a.testBit j.val then 1 else 0

/-- Decode a list of row bitmasks into an `m × n` matrix over `ZMod 2`. -/
def matOfRowMasks (m n : ℕ) (masks : List ℕ) : Matrix (Fin m) (Fin n) (ZMod 2) :=
  fun i j => if (masks.getD i.val 0).testBit j.val then 1 else 0

private theorem bitVecZ2_zero (n : ℕ) : bitVecZ2 n 0 = 0 := by
  ext j
  simp [bitVecZ2, Nat.zero_testBit]

private theorem bitVecZ2_xor (n a b : ℕ) :
    bitVecZ2 n (a ^^^ b) = bitVecZ2 n a + bitVecZ2 n b := by
  ext j
  simp only [bitVecZ2, Pi.add_apply, Nat.testBit_xor]
  cases a.testBit j.val <;> cases b.testBit j.val <;> decide

private theorem bitVecZ2_two_pow_apply {n : ℕ} (i j : Fin n) :
    bitVecZ2 n (2 ^ i.val) j = if i = j then 1 else 0 := by
  simp only [bitVecZ2, Nat.testBit_two_pow]
  by_cases h : i.val = j.val
  · rw [ite_eq_left (Fin.ext h)]
    simp [h]
  · rw [ite_eq_right (fun heq => h (congrArg Fin.val heq))]
    simp [h]

/-- Recursive XOR combination of rows of `bs` selected by bits of `rowA` starting at offset `k`. -/
def mulRowMaskAux (rowA : ℕ) (k : ℕ) : List ℕ → ℕ
  | [] => 0
  | b :: bs => (if rowA.testBit k then b else 0) ^^^ mulRowMaskAux rowA (k + 1) bs

private theorem bitVecZ2_mulRowMaskAux_apply {n : ℕ} (rowA k : ℕ) (bs : List ℕ) (j : Fin n) :
    bitVecZ2 n (mulRowMaskAux rowA k bs) j =
      ∑ idx : Fin bs.length,
        (if rowA.testBit (k + idx.val) then (1 : ZMod 2) else 0) *
        (if (bs.getD idx.val 0).testBit j.val then 1 else 0) := by
  induction bs generalizing k with
  | nil =>
    simp [mulRowMaskAux, bitVecZ2_zero]
  | cons b bs ih =>
    rw [mulRowMaskAux, bitVecZ2_xor, Pi.add_apply, ih (k + 1)]
    symm
    change ∑ idx : Fin (bs.length + 1),
      (if rowA.testBit (k + idx.val) then (1 : ZMod 2) else 0) *
      (if ((b :: bs).getD idx.val 0).testBit j.val then 1 else 0) = _
    rw [Fin.sum_univ_succ]
    symm
    congr 1
    · simp only [bitVecZ2, Fin.val_zero, add_zero, List.getD_cons_zero]
      cases rowA.testBit k <;> cases h2 : b.testBit j.val <;>
        simp [h2, Nat.zero_testBit]
    · refine Finset.sum_congr rfl fun idx _ => ?_
      have hidx : k + 1 + idx.val = k + (idx.val + 1) := by omega
      simp [Fin.val_succ, hidx]

private theorem matMul_apply_eq_bitVecZ2 {m k n : ℕ}
    (as bs : List ℕ) (hB : bs.length = k) (i : Fin m) (j : Fin n) :
    (matOfRowMasks m k as * matOfRowMasks k n bs) i j =
      bitVecZ2 n (mulRowMaskAux (as.getD i.val 0) 0 bs) j := by
  rw [bitVecZ2_mulRowMaskAux_apply, Matrix.mul_apply]
  let e : Fin bs.length ≃ Fin k := finCongr hB
  rw [← Equiv.sum_comp e]
  refine Finset.sum_congr rfl fun idx _ => ?_
  have hval : (e idx).val = idx.val := rfl
  simp [matOfRowMasks, hval]

/-- Parity (dot product mod 2) of bits of `a &&& b` over positions `0..k-1`. -/
def dotBitAux (a b : ℕ) : ℕ → Bool
  | 0 => false
  | k + 1 => xor (a.testBit k && b.testBit k) (dotBitAux a b k)

private theorem bool_xor_and_z2 (x y z : Bool) :
    (if xor (x && y) z then (1 : ZMod 2) else 0) =
      (if z then 1 else 0) + (if x then 1 else 0) * (if y then 1 else 0) := by
  cases x <;> cases y <;> cases z <;> decide

private theorem dotBitAux_spec (a b k : ℕ) :
    (if dotBitAux a b k then (1 : ZMod 2) else 0) =
      ∑ idx : Fin k,
        (if a.testBit idx.val then (1 : ZMod 2) else 0) *
        (if b.testBit idx.val then 1 else 0) := by
  induction k with
  | zero => simp [dotBitAux]
  | succ k ih =>
    rw [dotBitAux, Fin.sum_univ_castSucc]
    simp only [Fin.val_castSucc, Fin.val_last]
    rw [← ih]
    exact bool_xor_and_z2 (a.testBit k) (b.testBit k) (dotBitAux a b k)

/-- Check `A * B = 0` for `m × k` times `k × n` row-bitmask matrices. -/
def checkMatMulZero (as bs : List ℕ) (m k : ℕ) : Bool :=
  bs.length == k &&
    (List.range m).all fun i => mulRowMaskAux (as.getD i 0) 0 bs == 0

/-- Check `A * B = I_m` for `m × k` times `k × m` row-bitmask matrices. -/
def checkMatMulOne (as bs : List ℕ) (m k : ℕ) : Bool :=
  bs.length == k &&
    (List.range m).all fun i => mulRowMaskAux (as.getD i 0) 0 bs == 2 ^ i

/-- Check `B * L + P * M = I_n` for `n × r`, `r × n`, `n × m`, `m × n` row-bitmask matrices. -/
def checkBLAddPM (bs ls ps ms : List ℕ) (m n r : ℕ) : Bool :=
  ls.length == r && ms.length == m &&
    (List.range n).all fun i =>
      (mulRowMaskAux (bs.getD i 0) 0 ls ^^^ mulRowMaskAux (ps.getD i 0) 0 ms) == 2 ^ i

/-- Check `M.mulVec v = 0` for an `m × n` row-bitmask matrix `M` and bitmask vector `v`. -/
def checkMulVecZero (ms : List ℕ) (v m n : ℕ) : Bool :=
  (List.range m).all fun i => dotBitAux (ms.getD i 0) v n == false

/-- Check `A.mulVec v = w` for an `m × n` row-bitmask matrix `A` and bitmask vectors `v, w`. -/
def checkMulVecEq (as : List ℕ) (v w m n : ℕ) : Bool :=
  (List.range m).all fun i => dotBitAux (as.getD i 0) v n == w.testBit i

/-- Check that `bitVecZ2 n v ≠ 0` by finding a set bit below `n`. -/
def checkBitVecNeZero (v n : ℕ) : Bool :=
  (List.range n).any fun j => v.testBit j

theorem matMul_eq_zero_of_check {m k n : ℕ} (as bs : List ℕ)
    (h : checkMatMulZero as bs m k = true) :
    matOfRowMasks m k as * matOfRowMasks k n bs = 0 := by
  simp only [checkMatMulZero, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    List.mem_range] at h
  ext i j
  rw [matMul_apply_eq_bitVecZ2 as bs h.1 i j, h.2 i.val i.isLt, bitVecZ2_zero]
  rfl

theorem matMul_eq_one_of_check {m k : ℕ} (as bs : List ℕ)
    (h : checkMatMulOne as bs m k = true) :
    matOfRowMasks m k as * matOfRowMasks k m bs = 1 := by
  simp only [checkMatMulOne, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    List.mem_range] at h
  ext i j
  rw [matMul_apply_eq_bitVecZ2 as bs h.1 i j, h.2 i.val i.isLt, bitVecZ2_two_pow_apply,
    Matrix.one_apply]

theorem matBLAddPM_eq_one_of_check {m n r : ℕ} (bs ls ps ms : List ℕ)
    (h : checkBLAddPM bs ls ps ms m n r = true) :
    matOfRowMasks n r bs * matOfRowMasks r n ls +
      matOfRowMasks n m ps * matOfRowMasks m n ms = 1 := by
  simp only [checkBLAddPM, Bool.and_eq_true, beq_iff_eq, List.all_eq_true,
    List.mem_range] at h
  ext i j
  rw [Matrix.add_apply, matMul_apply_eq_bitVecZ2 bs ls h.1.1 i j,
    matMul_apply_eq_bitVecZ2 ps ms h.1.2 i j, ← Pi.add_apply, ← bitVecZ2_xor,
    h.2 i.val i.isLt, bitVecZ2_two_pow_apply, Matrix.one_apply]

theorem mulVec_eq_zero_of_check (m n : ℕ) (ms : List ℕ) (v : ℕ)
    (h : checkMulVecZero ms v m n = true) :
    (matOfRowMasks m n ms).mulVec (bitVecZ2 n v) = 0 := by
  simp only [checkMulVecZero, List.all_eq_true, List.mem_range, beq_iff_eq] at h
  ext i
  rw [Matrix.mulVec, dotProduct]
  change ∑ idx : Fin n,
    (if (ms.getD i.val 0).testBit idx.val then (1 : ZMod 2) else 0) *
    (if v.testBit idx.val then 1 else 0) = 0
  rw [← dotBitAux_spec, h i.val i.isLt]
  rfl

theorem mulVec_eq_of_check (m n : ℕ) (as : List ℕ) (v w : ℕ)
    (h : checkMulVecEq as v w m n = true) :
    (matOfRowMasks m n as).mulVec (bitVecZ2 n v) = bitVecZ2 m w := by
  simp only [checkMulVecEq, List.all_eq_true, List.mem_range, beq_iff_eq] at h
  ext i
  rw [Matrix.mulVec, dotProduct]
  change ∑ idx : Fin n,
    (if (as.getD i.val 0).testBit idx.val then (1 : ZMod 2) else 0) *
    (if v.testBit idx.val then 1 else 0) = if w.testBit i.val then 1 else 0
  rw [← dotBitAux_spec, h i.val i.isLt]

theorem bitVecZ2_ne_zero_of_check (n v : ℕ)
    (h : checkBitVecNeZero v n = true) :
    bitVecZ2 n v ≠ 0 := by
  simp only [checkBitVecNeZero, List.any_eq_true, List.mem_range] at h
  obtain ⟨j, hj, hbit⟩ := h
  intro hz
  have := congrFun hz ⟨j, hj⟩
  simp [bitVecZ2, hbit] at this

/-- Parameterized `ZMod 2` exact-kernel certificate for an `m × n` matrix `M`
    with `r`-dimensional kernel spanned by the columns of `B`. -/
structure SelmerCert (m n r : ℕ) where
  M : Matrix (Fin m) (Fin n) (ZMod 2)
  B : Matrix (Fin n) (Fin r) (ZMod 2)
  L : Matrix (Fin r) (Fin n) (ZMod 2)
  P : Matrix (Fin n) (Fin m) (ZMod 2)
  hMB : M * B = 0
  hLB : L * B = 1
  hBLPM : B * L + P * M = 1

namespace SelmerCert

/-- Construct a `SelmerCert m n r` directly from bitmask rows and pure-`decide` checks. -/
def ofBitmasks {m n r : ℕ} (ms bs ls ps : List ℕ)
    (hMB : checkMatMulZero ms bs m n = true)
    (hLB : checkMatMulOne ls bs r n = true)
    (hBLPM : checkBLAddPM bs ls ps ms m n r = true) : SelmerCert m n r where
  M := matOfRowMasks m n ms
  B := matOfRowMasks n r bs
  L := matOfRowMasks r n ls
  P := matOfRowMasks n m ps
  hMB := matMul_eq_zero_of_check ms bs hMB
  hLB := matMul_eq_one_of_check ls bs hLB
  hBLPM := matBLAddPM_eq_one_of_check bs ls ps ms hBLPM

variable {m n r : ℕ} (c : SelmerCert m n r)

theorem M_mulVec_B (v : Fin r → ZMod 2) : c.M.mulVec (c.B.mulVec v) = 0 := by
  rw [Matrix.mulVec_mulVec, c.hMB, Matrix.zero_mulVec]

theorem L_mulVec_B (v : Fin r → ZMod 2) : c.L.mulVec (c.B.mulVec v) = v := by
  rw [Matrix.mulVec_mulVec, c.hLB, Matrix.one_mulVec]

theorem basis_injective : Function.Injective c.B.mulVecLin := by
  intro u v huv
  have h := congrArg c.L.mulVec huv
  simpa [c.L_mulVec_B] using h

theorem ker_eq_range :
    LinearMap.ker c.M.mulVecLin = LinearMap.range c.B.mulVecLin := by
  ext x
  rw [LinearMap.mem_ker, LinearMap.mem_range]
  constructor
  · intro hx
    refine ⟨c.L.mulVec x, ?_⟩
    have hmul : (c.B * c.L + c.P * c.M).mulVec x = x := by
      rw [c.hBLPM, Matrix.one_mulVec]
    rw [Matrix.add_mulVec, ← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec,
      show c.M.mulVec x = 0 from hx, Matrix.mulVec_zero, add_zero] at hmul
    exact hmul
  · rintro ⟨v, rfl⟩
    exact c.M_mulVec_B v

/-- Linear equivalence `(Fin r → ZMod 2) ≃ₗ[ZMod 2] ker(M)`. -/
noncomputable def kerEquiv :
    (Fin r → ZMod 2) ≃ₗ[ZMod 2] LinearMap.ker c.M.mulVecLin :=
  LinearEquiv.ofBijective
    (c.B.mulVecLin.codRestrict (LinearMap.ker c.M.mulVecLin) (fun v => c.M_mulVec_B v))
    ⟨fun _ _ h => c.basis_injective (congrArg Subtype.val h),
     fun ⟨x, hx⟩ => by
       have hmem : x ∈ LinearMap.range c.B.mulVecLin := c.ker_eq_range ▸ hx
       obtain ⟨v, hv⟩ := hmem
       exact ⟨v, Subtype.ext hv⟩⟩

/-- Unconditional kernel-verified `F_2`-dimension: `dim_{F_2} ker(M) = r`. -/
theorem finrank_ker_eq :
    Module.finrank (ZMod 2) (LinearMap.ker c.M.mulVecLin) = r := by
  rw [← c.kerEquiv.finrank_eq, Module.finrank_fin_fun]

/-- When `r = 1`, any nonzero vector `d0 ∈ ker(M)` spans `ker(M)`. -/
theorem ker_eq_span_d0 (c : SelmerCert m n 1) (d0 : Fin n → ZMod 2)
    (hd0_ker : c.M.mulVec d0 = 0) (hd0_ne : d0 ≠ 0) :
    LinearMap.ker c.M.mulVecLin = Submodule.span (ZMod 2) {d0} := by
  symm
  apply Submodule.eq_of_le_of_finrank_eq
  · exact Submodule.span_le.mpr (Set.singleton_subset_iff.mpr hd0_ker)
  · rw [finrank_span_singleton hd0_ne, c.finrank_ker_eq]

section SelmerRankBound

variable {R K : Type*} [CommRing R] [IsDedekindDomain R]
  [Field K] [Algebra R K] [IsFractionRing R K]
attribute [local instance] instZMod2Selmer2 instZMod2SUnitQuot2

/-- General `dim_{F_2} Sel^2 ≤ r` bound from a `SelmerCert m n r`, a multiplicative equivalence
    `S.unit K / (S.unit K)² ≃* K⟮S, 2⟯` (from `Cl_S(K)[2] = 0`), and an `S`-unit mod-squares
    coordinate isomorphism. -/
theorem finrank_selmer2_le_of_selEquiv
    (S : Set (HeightOneSpectrum R))
    (selEquiv : (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃* K⟮S, 2⟯)
    (sunitCoords :
      Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃ₗ[ZMod 2] (Fin n → ZMod 2))
    (Sel2 : Submodule (ZMod 2) (Additive (K⟮S, 2⟯)))
    (hlocal : ∀ x ∈ Sel2,
      c.M.mulVec (sunitCoords (Additive.ofMul (selEquiv.symm (Additive.toMul x)))) = 0) :
    Module.finrank (ZMod 2) Sel2 ≤ r := by
  let selAddEquiv : Additive (K⟮S, 2⟯) ≃ₗ[ZMod 2]
      Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) :=
    { toFun := fun x => Additive.ofMul (selEquiv.symm (Additive.toMul x))
      invFun := fun y => Additive.ofMul (selEquiv (Additive.toMul y))
      left_inv := fun x => by simp
      right_inv := fun y => by simp
      map_add' := fun x y => by
        show Additive.ofMul (selEquiv.symm (Additive.toMul x * Additive.toMul y)) = _
        rw [map_mul]; rfl
      map_smul' := fun a x => by
        dsimp only [RingHom.id_apply]
        change Additive.ofMul (selEquiv.symm (Additive.toMul x ^ a.val)) =
          Additive.ofMul (selEquiv.symm (Additive.toMul x) ^ a.val)
        rw [map_pow] }
  let coords : Additive (K⟮S, 2⟯) ≃ₗ[ZMod 2] (Fin n → ZMod 2) := selAddEquiv.trans sunitCoords
  let Ksub : Submodule (ZMod 2) (Fin n → ZMod 2) := LinearMap.ker c.M.mulVecLin
  have hle : Sel2.map coords.toLinearMap ≤ Ksub := by
    rintro _ ⟨x, hx, rfl⟩
    exact hlocal x hx
  have hfin_map : Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) =
      Module.finrank (ZMod 2) Sel2 :=
    (Submodule.equivMapOfInjective coords.toLinearMap coords.injective Sel2).symm.finrank_eq
  calc Module.finrank (ZMod 2) Sel2
      = Module.finrank (ZMod 2) (Sel2.map coords.toLinearMap) := hfin_map.symm
    _ ≤ Module.finrank (ZMod 2) Ksub := Submodule.finrank_mono hle
    _ = r := c.finrank_ker_eq

end SelmerRankBound

end SelmerCert

/-! ### Part 5: Concrete `SelmerBasisTie` wiring & unified end-to-end theorem -/

/-- Encode a vector `v : Fin s → ZMod 2` as a bitmask `c < 2 ^ s`. -/
def natOfZMod2Vec : ∀ {s : ℕ}, (Fin s → ZMod 2) → ℕ
  | 0, _ => 0
  | _ + 1, v => (if v 0 = 1 then 1 else 0) + 2 * natOfZMod2Vec (fun j => v j.succ)

theorem natOfZMod2Vec_lt_two_pow : ∀ {s : ℕ} (v : Fin s → ZMod 2), natOfZMod2Vec v < 2 ^ s
  | 0, _ => by simp [natOfZMod2Vec]
  | s + 1, v => by
    have ih := natOfZMod2Vec_lt_two_pow (fun j : Fin s => v j.succ)
    unfold natOfZMod2Vec
    rw [pow_succ']
    split_ifs <;> omega

theorem testBit_natOfZMod2Vec :
    ∀ {s : ℕ} (v : Fin s → ZMod 2) (j : Fin s),
      (natOfZMod2Vec v).testBit j.val = decide (v j = 1)
  | 0, _, j => Fin.elim0 j
  | s + 1, v, j => by
    refine Fin.cases ?_ ?_ j
    · simp only [natOfZMod2Vec, Fin.val_zero, Nat.testBit_zero]
      have hval : ∀ x : ZMod 2, x = 0 ∨ x = 1 := by decide
      rcases hval (v 0) with h0 | h1
      · simp [h0]
      · simp [h1]
    · intro k
      simp only [natOfZMod2Vec, Fin.val_succ, Nat.testBit_succ]
      have hdiv : ((if v 0 = 1 then 1 else 0) + 2 * natOfZMod2Vec (fun i : Fin s => v i.succ)) / 2 =
          natOfZMod2Vec (fun i : Fin s => v i.succ) := by
        split_ifs <;> omega
      rw [hdiv]
      exact testBit_natOfZMod2Vec (fun i : Fin s => v i.succ) k

section ConcreteSelmerBasisTie

variable {R K : Type*} [CommRing R] [IsDedekindDomain R]
  [Field K] [Algebra R K] [IsFractionRing R K]

attribute [local instance] instZMod2SUnitQuot2

/-- Concrete constructor for `SelmerBasisTie R K S s` from the `Cl_S(K)[2] = 0` unit-quotient
    equivalence `selEquiv : S.unit K ⧸ (S.unit K)² ≃* K⟮S, 2⟯` (matching
    `Wall2SelmerSExactSeq.selmerSTwoEquivOfOddSClassNumber`), compatibility with `QuotientGroup.mk`,
    and a finite `𝔽_2`-coordinate isomorphism `sunitCoords` sending `β j ↦ Pi.single j 1`. -/
def mkSelmerBasisTie_of_cl_trivial
    (S : Set (HeightOneSpectrum R)) {s : ℕ}
    (selEquiv : (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃* K⟮S, 2⟯)
    (hcompat : ∀ u : S.unit K,
      ((selEquiv (QuotientGroup.mk u)).val : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) =
        QuotientGroup.mk u.1)
    (β : Fin s → S.unit K)
    (sunitCoords :
      Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃ₗ[ZMod 2] (Fin s → ZMod 2))
    (hβ_coord : ∀ j : Fin s,
      sunitCoords (Additive.ofMul (QuotientGroup.mk (β j))) = Pi.single j 1)
    (d0 : Kˣ) (c_d0 : Nat) (hc_d0 : c_d0 < 2 ^ s)
    (h_d0 : basisProd (fun j => (β j).1) c_d0 =
      QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) d0) :
    SelmerBasisTie R K S s where
  β := fun j => (β j).1
  d0 := d0
  c_d0 := c_d0
  hc_d0 := hc_d0
  h_d0 := h_d0
  h_span := fun x hx => by
    let q : S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range :=
      selEquiv.symm ⟨QuotientGroup.mk x, hx⟩
    let v : Fin s → ZMod 2 := sunitCoords (Additive.ofMul q)
    let c : Nat := natOfZMod2Vec v
    refine ⟨c, natOfZMod2Vec_lt_two_pow v, ?_⟩
    let prodS : S.unit K := ∏ j : Fin s, if c.testBit j.val then β j else 1
    have hcoord_prod :
        sunitCoords (Additive.ofMul (QuotientGroup.mk prodS)) = v := by
      have hmk : QuotientGroup.mk (s := (powMonoidHom 2 : S.unit K →* S.unit K).range) prodS =
          ∏ j : Fin s,
            if c.testBit j.val then
              (QuotientGroup.mk (β j) :
                S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range)
            else 1 := by
        dsimp only [prodS]
        rw [← QuotientGroup.mk'_apply, map_prod]
        refine Finset.prod_congr rfl fun j _ => ?_
        split_ifs <;> rfl
      rw [hmk]
      have hsum : ∀ T : Finset (Fin s),
          sunitCoords
            (Additive.ofMul
              (∏ j ∈ T,
                if c.testBit j.val then
                  (QuotientGroup.mk (β j) :
                    S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range)
                else 1)) =
            ∑ j ∈ T, if c.testBit j.val then Pi.single j (1 : ZMod 2) else 0 := by
        intro T
        classical
        induction T using Finset.induction_on with
        | empty => simp
        | @insert a T ha ih =>
          rw [Finset.prod_insert ha, Finset.sum_insert ha, ofMul_mul, map_add, ih]
          congr 1
          by_cases hca : c.testBit a.val
          · simp [hca, hβ_coord a]
          · simp [hca]
      rw [hsum Finset.univ]
      ext k
      rw [Finset.sum_apply, Finset.sum_eq_single k]
      · have hbit : c.testBit k.val = decide (v k = 1) := testBit_natOfZMod2Vec v k
        rw [hbit]
        have hval : ∀ z : ZMod 2, z = 0 ∨ z = 1 := by decide
        rcases hval (v k) with h0 | h1
        · simp [h0]
        · simp [h1]
      · intro j _ hjk
        split_ifs
        · simp [Pi.single_eq_of_ne (Ne.symm hjk)]
        · rfl
      · intro hk; exact (hk (Finset.mem_univ k)).elim
    have hq_eq : q = QuotientGroup.mk prodS := by
      apply Additive.ofMul.injective
      exact sunitCoords.injective (hcoord_prod.symm)
    have hval_eq :
        ((selEquiv q).val : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) =
          QuotientGroup.mk prodS.1 := by
      rw [hq_eq, hcompat prodS]
    have hq_self :
        ((selEquiv q).val : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) = QuotientGroup.mk x := by
      dsimp only [q]
      rw [MulEquiv.apply_symm_apply]
    have hprod_coe : prodS.1 = ∏ j : Fin s, if c.testBit j.val then (β j).1 else 1 := by
      dsimp only [prodS]
      change (S.unit K).subtype (∏ j : Fin s, if c.testBit j.val then β j else 1) = _
      rw [map_prod]
      refine Finset.prod_congr rfl fun j _ => ?_
      split_ifs <;> rfl
    rw [← hq_self, hval_eq, hprod_coe]
    rfl

/-- **Unified concrete end-to-end descent theorem (`4 ∣ y`)**:
    Combines:
    - `Cl_S(K)[2] = 0` unit-quotient basis wiring (`mkSelmerBasisTie_of_cl_trivial`)
    - `p = 2` local-image certificate (`P2LocalTie`)
    - `List OddPrimeCert` tied via concrete residue-norm Legendre characters
      (`OddPrimeNormWitness.toLocalTie` / `mkOddPrimeLocalTie_of_residue_norms`)
    - kernel-checked finite range certificate `checkRangeAll p2 odds c_d0 (2 ^ s) = true`
    to conclude that every descent point `δ ∈ K⟮S, 2⟯` with `sig2 δ = sig2 d0 ≠ 1`
    satisfies `[δ] = [d0]` in `Kˣ ⧸ (Kˣ)²`. -/
theorem concrete_descent_eq_d0_of_four_dvd
    (S : Set (HeightOneSpectrum R)) {s : ℕ}
    (selEquiv : (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃* K⟮S, 2⟯)
    (hcompat : ∀ u : S.unit K,
      ((selEquiv (QuotientGroup.mk u)).val : Kˣ ⧸ (powMonoidHom 2 : Kˣ →* Kˣ).range) =
        QuotientGroup.mk u.1)
    (β : Fin s → S.unit K)
    (sunitCoords :
      Additive (S.unit K ⧸ (powMonoidHom 2 : S.unit K →* S.unit K).range) ≃ₗ[ZMod 2] (Fin s → ZMod 2))
    (hβ_coord : ∀ j : Fin s,
      sunitCoords (Additive.ofMul (QuotientGroup.mk (β j))) = Pi.single j 1)
    (d0 : Kˣ) (c_d0 : Nat) (hc_d0 : c_d0 < 2 ^ s)
    (h_d0 : basisProd (fun j => (β j).1) c_d0 =
      QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) d0)
    {p2 : P2Cert} {odds : List OddPrimeCert}
    (p2tie : P2LocalTie (fun j => (β j).1) p2)
    (oddWitnesses : ∀ oc ∈ odds, OddPrimeNormWitness (fun j => (β j).1) oc)
    (hcert : checkRangeAll p2 odds c_d0 (2 ^ s) = true)
    {δ : Kˣ} (hmem : QuotientGroup.mk δ ∈ K⟮S, 2⟯)
    (h4dvd : p2tie.sig2 δ = p2tie.sig2 d0)
    (hd0_ne : p2tie.sig2 d0 ≠ 1) :
    QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ =
      QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) d0 :=
  descent_class_eq_d0_of_four_dvd
    (mkSelmerBasisTie_of_cl_trivial S selEquiv hcompat β sunitCoords hβ_coord d0 c_d0 hc_d0 h_d0)
    p2tie
    (fun oc hoc => (oddWitnesses oc hoc).toLocalTie)
    hcert
    hmem
    h4dvd
    hd0_ne

end ConcreteSelmerBasisTie

#print axioms legendreChar
#print axioms legendreChar_mul_eq_add
#print axioms legendreChar_sq
#print axioms legendreChar_eq_one_iff_isSquare
#print axioms legendreChar_eq_one_iff_isSquare_units
#print axioms legendreChar_eq_of_eq_mul_sq
#print axioms legendreChar_eq_one_iff_pow
#print axioms legendreChar_eq_one_iff_pow_units
#print axioms legendreChar_eq_ofAdd_one_iff_pow_eq_neg_one
#print axioms testBit_xorMaskAux_zmod2
#print axioms xorMaskAux_lt_pow_two
#print axioms checkRangeAll_sound
#print axioms legendreBit_one
#print axioms legendreBit_mul
#print axioms legendreBit_sq
#print axioms legendreBit_prod_zmod2
#print axioms basisProd_zero
#print axioms survives_p2_of_tie
#print axioms survives_odd_of_tie
#print axioms survives_all_certs_of_selmer_point
#print axioms descent_class_eq_one_or_d0
#print axioms descent_class_eq_d0_of_four_dvd
#print axioms residueLegendreSig
#print axioms toAdd_residueLegendreSig_eq_legendreBit
#print axioms toAdd_residueLegendreSig_eq_one_iff_not_isSquare
#print axioms residueLegendreSig_eq_one_of_sq
#print axioms residueLegendreSig_eq_of_eq_mul_sq
#print axioms residueLegendreSig_eq_one_iff_forall_isSquare
#print axioms legendreBit_unit_eq_decide_not_isSquare
#print axioms mkOddPrimeLocalTie_of_residue_norms
#print axioms oddPrime_survives_of_descent_point
#print axioms matMul_eq_zero_of_check
#print axioms matMul_eq_one_of_check
#print axioms matBLAddPM_eq_one_of_check
#print axioms mulVec_eq_zero_of_check
#print axioms mulVec_eq_of_check
#print axioms bitVecZ2_ne_zero_of_check
#print axioms SelmerCert.ofBitmasks
#print axioms SelmerCert.ker_eq_range
#print axioms SelmerCert.finrank_ker_eq
#print axioms SelmerCert.ker_eq_span_d0
#print axioms SelmerCert.finrank_selmer2_le_of_selEquiv
#print axioms natOfZMod2Vec_lt_two_pow
#print axioms testBit_natOfZMod2Vec
#print axioms mkSelmerBasisTie_of_cl_trivial
#print axioms concrete_descent_eq_d0_of_four_dvd

end Wall2OddPrimeSelmerTie
