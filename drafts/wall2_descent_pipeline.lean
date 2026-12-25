/-
  Wall 2 Task 6: Unified descent pipeline (`namespace Wall2DescentPipeline`).

  Connects:
  - Task 3 (`wall2_selmer_S_exact_seq.lean`): `K⟮S, 2⟯` S-unit / class-group exact sequence
  - Task 4 (`wall2_point_x_minus_T.lean`): point-level descent map `δ(a, b) = (-z) * b * (b - a*z)`
    into `K⟮S, 2⟯` and odd-prime Legendre-bit certificate soundness (`OddPrimeCert`)
  - Task 5 (`wall2_padic2_local_image.lean`): 2-adic local image / Hensel classification
    and `p = 2` certificate soundness (`P2Cert`)
  - Finite certs (`fake_selmer_p2_certs.lean`, `fake_selmer_exact_certs.lean`):
    combined survival checker `checkRangeAll`

  All remaining global/local arithmetic ties are factored into explicitly named,
  typed obligation structures (zero hidden axioms, zero `sorry`):
  - `SelmerBasisTie`: `F_2`-basis `β : Fin s → Kˣ` spanning `K⟮S, 2⟯` with `d0` index `c_d0`
  - `P2LocalTie`: local homomorphism `sig2 : Kˣ →* A` killing squares, matching `P2Cert.colSigs`
    bit-by-bit and capturing `sig2 δ ∈ P2Cert.allowed`
  - `OddPrimeLocalTie`: local norm map mod `p` matching `OddPrimeCert.lamCols` via `legendreBit`
    and capturing `legendreBit (deltaB k)` in `OddPrimeCert.mu`

  Main theorems:
  - `survives_p2_of_tie`
  - `survives_odd_of_tie`
  - `survives_all_certs_of_selmer_point`
  - `descent_class_eq_one_or_d0`
  - `descent_class_eq_d0_of_four_dvd`
-/

import Mathlib.RingTheory.DedekindDomain.SelmerGroup
import Mathlib.NumberTheory.LegendreSymbol.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

namespace Wall2DescentPipeline

open scoped BigOperators WithZero
open IsDedekindDomain

local notation:max K "⟮" S "," n "⟯" => @selmerGroup _ _ _ K _ _ _ S n

/-! ### Part 1: Bitmask & certificate definitions (exact match to Tasks 4 & 5) -/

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

/-! ### Part 2: Odd-prime Legendre bit helpers -/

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

/-! ### Part 3: Typed global/local obligation structures -/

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

/-! ### Part 4: Unified descent pipeline theorems -/

/-- If `δ ≡ ∏_{c_j=1} β_j (mod (Kˣ)²)` and `P2LocalTie` holds, then `c` survives `p = 2`. -/
theorem survives_p2_of_tie {K : Type*} [Field K] {s : Nat} {β : Fin s → Kˣ}
    {cert : P2Cert} (tie : P2LocalTie β cert) {δ : Kˣ} {c : Nat}
    (hrep : QuotientGroup.mk (s := (powMonoidHom 2 : Kˣ →* Kˣ).range) δ = basisProd β c) :
    survivesP2 cert c = true := by
  -- Extract the square witness `u` with `δ = (∏_{c_j=1} β_j) * u^2`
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
  -- Show the bitmask `xorMask cert.colSigs c` encodes `sig2 δ`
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

/-- **Main unified descent theorem**:
    Given a point `δ ∈ K⟮S, 2⟯`, the global basis tie, the `p = 2` and odd-prime local ties,
    and a verified finite certificate `checkRangeAll p2 odds basis.c_d0 (2 ^ s) = true`,
    the class of `δ` in `Kˣ ⧸ (Kˣ)²` is either `1` or `[d0]`. -/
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

/-- **`4 ∣ y` corollary**: if the 2-adic signature of `δ` agrees with `sig2 d0`
    (as proved on `4 ∣ y` by `Wall2Padic2LocalImage.sig_disk0_four_dvd`) and `sig2 d0 ≠ 1`,
    then the trivial class `1` is excluded and `[δ] = [d0]` in `Kˣ ⧸ (Kˣ)²`. -/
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

end Wall2DescentPipeline
