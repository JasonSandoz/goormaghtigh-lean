import drafts.lane171_7_pronic_assembly
-- fix9_8 fix copy of lane180x_7 (slot10): BlockPos/BlockNeg and
-- MixedPos/NegData carry C / CA CB : ℤ data, so they are Type,
-- not Prop, and cannot be Or operands (slot9 error class). Wrap
-- every disjunct in Nonempty (prime_power_block, H1, H2 in+out);
-- extraction_of_holes stays pass-through. Needs fix9_1 on lane171_7.

/-!
# lane180x_7 pronic extraction supplier attempt (UNCHECKED)

Most promising supplier from the lane179x_7 census, constructed as
far as the in-tree primitives go:

* per prime power `q = p^e ∣ y`: Hensel root + sign dichotomy
  (`prime_power_block`, from `hensel_lift` +
  `h2_gamma_split_at_prime`);
* same-sign blocks combine over coprime moduli
  (`combine_pos` / `combine_neg`, from lane129_8
  `crt_combine_two_int` + phi transfer);
* hence a sign vector over the prime powers of `y` yields
  orientation data for `S = prod (+ blocks)`,
  `T = prod (- blocks)` (`mixedPos_of_blocks` /
  `mixedNeg_of_blocks` assemble the lane171_7 data structures).

Mirror (`lane180x_7_pronic_extraction_supplier.py`, EXIT:0):
pronic16 bases have r = 3 (12 bases) or r = 4 (4 bases) prime
powers; 160 sign vectors = 32 aligned + 32 k-split + 96 mixed
ordered (48 unordered = lane171_7 table, 48 pos / 48 neg, kill-side
swaps exactly at 156/1332); same-sign CRT combination verified
numerically at t = 2, 3 for all 160 vectors.  The naive dichotomy
for a composite block `D` is FALSE without sign-coherence inside
`D` (mirror counterexample: y = 132, D = 12, + at 4 and - at 3,
neither `144 ∣ phi C` nor `144 ∣ phi (conjRoot C)`), and the sign
dichotomy needs `hsol` (synthetic gamma counterexample in mirror).

NOT supplied (explicit hypotheses below, fields stay 5, closes=0):
(H1) `SignAssemblyHyp`: finite casing over the r = 3 / r = 4 prime
     powers of each pronic16 base, iterating `combine_pos/neg`
     (incl. empty product S = 1 or T = 1 via `unitBlockPos/Neg`,
     and `IsCoprime (D1 : ℤ) (D2 : ℤ)` from `Nat.Coprime`).
     Mechanical; mirror enumerates all 160 cases.  Not written out
     here: 160-case casing is bulk that only a slot check can
     validate, and this lane may not dispatch.
(H2) `ClassificationHyp`: coprime factor pair (S, T) at a pronic16
     base is aligned (S = 1 or T = 1, kill via lane128_8
     `aligned_false`), k-split ({S, T} = {k, k+1}, kill via
     lane127_8 `pronic_no_sol_of_orientation` + lane125_8
     `pronic19_witness`, both signs), or a lane171_7 table entry
     in kill-side order with pos/neg data.  Table part is finite
     (mirror 160/160); remainder kills ride the UNCHECKED
     lane127_8 patch + lane128_8 chain from lane179x_7.
First-check risks: cast/pow rewrites in `prime_power_block` and
`combine_pos/neg`; `RawSol` projection names; importing lane171_7
rechecks the whole mixed48 assembly in one slot.
-/

open GoormaghtighQuadBridge GoormaghtighHensel GoormaghtighH2TrackB
  GoormaghtighH2Spectral Lane1717PronicAssembly

namespace Lane180x7PronicExtraction

/-- One same-sign block: Hensel root at modulus `D` with `+` phi
divisibility.  `D` is a prime power or a product of same-sign
prime powers (or 1, the empty product). -/
structure BlockPos (y D x t : ℕ) where
  C : ℤ
  hpoly : (D : ℤ) ^ (2 * t) ∣ polyA y C
  hcongr : (D : ℤ) ∣ C - root0 y
  hphi : (D : ℤ) ^ (2 * t) ∣ phi C (gammaElt y x)

/-- One same-sign block with `-` (conjugate) phi divisibility. -/
structure BlockNeg (y D x t : ℕ) where
  C : ℤ
  hpoly : (D : ℤ) ^ (2 * t) ∣ polyA y C
  hcongr : (D : ℤ) ∣ C - root0 y
  hphi : (D : ℤ) ^ (2 * t) ∣ phi (conjRoot y C) (gammaElt y x)

/-- Empty product block, `+` side. -/
def unitBlockPos (y x t : ℕ) : BlockPos y 1 x t where
  C := root0 y
  hpoly := by simp
  hcongr := by simp
  hphi := by simp

/-- Empty product block, `-` side. -/
def unitBlockNeg (y x t : ℕ) : BlockNeg y 1 x t where
  C := root0 y
  hpoly := by simp
  hcongr := by simp
  hphi := by simp

/-- Same-sign CRT combination, `+` blocks over coprime moduli.
This is the induction step of the supplier; sign-coherence of the
two blocks is essential (mirror counterexample otherwise). -/
noncomputable def combine_pos {y x t D1 D2 : ℕ} (ht : 1 ≤ t)
    (hD1 : D1 ∣ y) (hD2 : D2 ∣ y)
    (hcop : IsCoprime (D1 : ℤ) (D2 : ℤ))
    (b1 : BlockPos y D1 x t) (b2 : BlockPos y D2 x t) :
    BlockPos y (D1 * D2) x t := by
  obtain ⟨C, hCpoly, hCcongr, hCc1, hCc2⟩ := Classical.indefiniteDescription _
    (Lane1298Pronic.crt_combine_two_int (a := y) (M := 2 * t)
      (D1 := D1) (D2 := D2) (by omega) hD1 hD2 hcop
      b1.hpoly b1.hcongr b2.hpoly b2.hcongr)
  refine ⟨C, hCpoly, hCcongr, ?_⟩
  have hcopM : IsCoprime ((D1 : ℤ) ^ (2 * t)) ((D2 : ℤ) ^ (2 * t)) :=
    hcop.pow_left.pow_right
  have heq : ((D1 * D2 : ℕ) : ℤ) ^ (2 * t)
      = (D1 : ℤ) ^ (2 * t) * (D2 : ℤ) ^ (2 * t) := by
    push_cast; rw [mul_pow]
  rw [heq]
  exact mul_dvd_of_isCoprime hcopM
    ((dvd_phi_iff_of_congr hCc1 _).mpr b1.hphi)
    ((dvd_phi_iff_of_congr hCc2 _).mpr b2.hphi)

/-- Same-sign CRT combination, `-` blocks over coprime moduli. -/
noncomputable def combine_neg {y x t D1 D2 : ℕ} (ht : 1 ≤ t)
    (hD1 : D1 ∣ y) (hD2 : D2 ∣ y)
    (hcop : IsCoprime (D1 : ℤ) (D2 : ℤ))
    (b1 : BlockNeg y D1 x t) (b2 : BlockNeg y D2 x t) :
    BlockNeg y (D1 * D2) x t := by
  obtain ⟨C, hCpoly, hCcongr, hCc1, hCc2⟩ := Classical.indefiniteDescription _
    (Lane1298Pronic.crt_combine_two_int (a := y) (M := 2 * t)
      (D1 := D1) (D2 := D2) (by omega) hD1 hD2 hcop
      b1.hpoly b1.hcongr b2.hpoly b2.hcongr)
  refine ⟨C, hCpoly, hCcongr, ?_⟩
  have hcopM : IsCoprime ((D1 : ℤ) ^ (2 * t)) ((D2 : ℤ) ^ (2 * t)) :=
    hcop.pow_left.pow_right
  have heq : ((D1 * D2 : ℕ) : ℤ) ^ (2 * t)
      = (D1 : ℤ) ^ (2 * t) * (D2 : ℤ) ^ (2 * t) := by
    push_cast; rw [mul_pow]
  rw [heq]
  exact mul_dvd_of_isCoprime hcopM
    (Lane1298Pronic.dvd_phi_conj_transfer hCc1 b1.hphi)
    (Lane1298Pronic.dvd_phi_conj_transfer hCc2 b2.hphi)

/-- Per-prime-power sign block: the dichotomy input.  Needs `hsol`;
without it neither sign need hold (mirror counterexample). -/
theorem prime_power_block {y x t p e : ℕ} (hp : Nat.Prime p)
    (he : 1 ≤ e) (hpe : p ^ e ∣ y)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t)) :
    Nonempty (BlockPos y (p ^ e) x t) ∨ Nonempty (BlockNeg y (p ^ e) x t) := by
  obtain ⟨c, hpoly, hcongr⟩ := hensel_lift (a := y) (d := p ^ e) hpe (2 * t)
  have hcast : ((p ^ e : ℕ) : ℤ) = (p : ℤ) ^ e := by exact_mod_cast rfl
  have hpoly' : (p : ℤ) ^ (e * (2 * t)) ∣ polyA y c := by
    rw [pow_mul, ← hcast]; exact hpoly
  have hpdvd : (p : ℤ) ∣ ((p ^ e : ℕ) : ℤ) := by
    rw [hcast]; exact dvd_pow_self (p : ℤ) (by omega)
  have hcongr' : (p : ℤ) ∣ c - root0 y := dvd_trans hpdvd hcongr
  rcases h2_gamma_split_at_prime hp he hpe hsol hpoly' hcongr'
    with h | h
  · refine Or.inl ⟨⟨c, hpoly, hcongr, ?_⟩⟩
    rw [pow_mul, ← hcast] at h; exact h
  · refine Or.inr ⟨⟨c, hpoly, hcongr, ?_⟩⟩
    rw [pow_mul, ← hcast] at h; exact h

/-- Assemble lane171_7 pos data from a `+` block at `S` and a `-`
block at `T` (kill-side order is the caller's choice of S, T). -/
def mixedPos_of_blocks {y S T x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    (bS : BlockPos y S x t) (bT : BlockNeg y T x t) :
    MixedPosData y S T x t where
  ht := ht
  hsol := hsol
  CA := bS.C
  CB := bT.C
  hCAp := bS.hpoly
  hCAc := bS.hcongr
  hCBp := bT.hpoly
  hCBc := bT.hcongr
  hA := bS.hphi
  hB := bT.hphi

/-- Assemble lane171_7 neg data from a `-` block at `S` and a `+`
block at `T`. -/
def mixedNeg_of_blocks {y S T x t : ℕ} (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    (bS : BlockNeg y S x t) (bT : BlockPos y T x t) :
    MixedNegData y S T x t where
  ht := ht
  hsol := hsol
  CA := bS.C
  CB := bT.C
  hCAp := bS.hpoly
  hCAc := bS.hcongr
  hCBp := bT.hpoly
  hCBc := bT.hcongr
  hA := bS.hphi
  hB := bT.hphi

/-- Bridge `RawSol` equation to the quad form every block lemma
consumes (same proof as lane128_8 `rawsol_quad`, bridge type). -/
theorem rawsol_hsol (s : RawSol) :
    ((s.y : ℤ) - 1) * (2 * (s.x : ℤ) + 1) ^ 2 + (3 * (s.y : ℤ) + 1)
      = 4 * (s.y : ℤ) ^ (2 * s.t) := by
  have hy : 2 ≤ s.y := s.hy
  have hpow : 1 ≤ s.y ^ (2 * s.t) :=
    Nat.one_le_pow (2 * s.t) s.y (by omega)
  have heq := s.heq
  have hnat : (s.y - 1) * (s.x ^ 2 + s.x + 1) + 1 = s.y ^ (2 * s.t) := by
    omega
  have h := congrArg (fun n : ℕ => (n : ℤ)) hnat
  have hsub : ((s.y - 1 : ℕ) : ℤ) = (s.y : ℤ) - 1 := by
    rw [Nat.cast_sub (show 1 ≤ s.y by omega), Nat.cast_one]
  simp only [Nat.cast_add, Nat.cast_mul, Nat.cast_pow, Nat.cast_one] at h
  rw [hsub] at h
  linear_combination 4 * h

/-- HOLE H1 (labelled, not supplied): sign-vector assembly.
For each pronic16 base, casing the signs from
`prime_power_block` over its r = 3 or r = 4 prime powers and
iterating `combine_pos/neg` (empty product via unit blocks)
yields a coprime factor pair with orientation data.  Mirror
enumerates all 160 sign vectors; the Lean casing is owed. -/
def SignAssemblyHyp : Prop :=
  ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
    s.t % 2520 = 1 → 2521 ≤ s.t →
    ∃ S T, S * T = s.y ∧ Nat.Coprime S T ∧
      (Nonempty (MixedPosData s.y S T s.x s.t) ∨ Nonempty (MixedNegData s.y S T s.x s.t))

/-- HOLE H2 (labelled, not supplied): finite classification plus
remainder kills.  Coprimality is essential: non-unitary pairs
(e.g. y = 132, S = 2, T = 66) are not sign-vector pairs and are
not classified by the table (mirror-checked).  Aligned and
k-split cases must return `False` via the lane127_8/128_8 chain;
mixed cases return the table entry in kill-side order, converting
pos/neg when the kill side is the `-` block (156/1332 swaps). -/
def ClassificationHyp : Prop :=
  ∀ (y S T x t : ℕ), y ∈ Lane1668Pronic.pronic16 →
    S * T = y → Nat.Coprime S T → t % 2520 = 1 → 2521 ≤ t →
    (Nonempty (MixedPosData y S T x t) ∨ Nonempty (MixedNegData y S T x t)) →
    (∃ S' T', (y, S', T') ∈ mixed48KillTable ∧
      (Nonempty (MixedPosData y S' T' x t) ∨ Nonempty (MixedNegData y S' T' x t)))
    ∨ False

/-- Supplier modulo the two labelled holes: exactly lane171_7's
`Pronic16Extraction`.  Fields stay 5 until H1/H2 are proved and
this shard plus its imports check EXIT:0 in a slot. -/
theorem extraction_of_holes (H1 : SignAssemblyHyp)
    (H2 : ClassificationHyp) : Pronic16Extraction := by
  intro s hy hmod ht
  obtain ⟨S, T, hST, hcop, hdata⟩ := H1 s hy hmod ht
  exact H2 s.y S T s.x s.t hy hST hcop hmod ht hdata

/-- Shrunk pronic field modulo the two labelled holes. -/
theorem pronic16_large_t_of_holes (H1 : SignAssemblyHyp)
    (H2 : ClassificationHyp) :
    ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
      s.t % 2520 = 1 → 2521 ≤ s.t → False :=
  pronic16_large_t_of_extraction (extraction_of_holes H1 H2)

#print axioms combine_pos
#print axioms combine_neg
#print axioms prime_power_block
#print axioms rawsol_hsol
#print axioms extraction_of_holes
#print axioms pronic16_large_t_of_holes

end Lane180x7PronicExtraction
