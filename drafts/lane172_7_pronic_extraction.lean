-- fix11_4 fixed copy of drafts/lane172_7_pronic_extraction.lean (slot11,
-- log drafts/pronic_all13_slot11.log EXIT:1), UNCHECKED, no Lean run here.
-- Fixes: Nonempty wraps on every BlockPos/BlockNeg/MixedPosData/
-- MixedNegData Or-disjunct (Type, not Prop; slot9/10 PASS pattern),
-- rcases ⟨_⟩ unwraps + Or.inl ⟨mixedPos_of_blocks ..⟩ / ⟨_.swap⟩,
-- 6x drop '; ring' where rw [<- hprod] closes by rfl (No goals),
-- doc-comment -> plain comment before `set_option .. in`.
-- No theorem is Type-valued after wrapping (all Prop) and no
-- Exists->Type obtain occurs, so no noncomputable def /
-- indefiniteDescription conversion applies. Statements preserved
-- modulo Nonempty wraps; 7 axiom prints (ax7) unchanged.
-- Same namespace as canonical: do not co-import. See fix11_4_diff.md.

/- AUDIT6 lane4 fixed copy of drafts/lane172_7_pronic_extraction.lean
(byte-identical to lane194_2 fixed copy at audit time), UNCHECKED.
Fixes only: (1) binder commas removed, assemble3/assemble4
{y x t q1 q2 q3 : Nat} form (Lean binder syntax has no commas);
(2) unitBlockPos/Neg parenthesised at 4 sites (lines 87/94/103/118
of source): unparenthesised `mixedPos_of_blocks ht hsol POS
unitBlockNeg y x t` parses y x t as extra arguments to
mixedPos_of_blocks, not to unitBlockNeg. Statements, tables,
decides, axiom prints unchanged. Same namespace as source:
do not co-import. Inherited dep failure via lane180x_7 unchanged.
See drafts/audit6_4_pronic_slot11.md. -/

import drafts.lane180x_7_pronic_extraction_supplier

/- lane194_2 fixed copy of lane172_7 (slot11), UNCHECKED: 19 table
decides -> set_option maxRecDepth 10000 + decide +kernel; 104 bare
norm_num (Prime p / 1 <= e) -> decide +kernel. Statements and axiom
prints unchanged (revert = source bytes). Same namespace as canonical:
do not co-import. Inherited dep failure (lane128_8/lane170_7 via
lane180x_7 -> lane171_7) is NOT fixed by this copy. -/

/-!
# lane172_7 pronic extraction statement: H1 discharged, H2 reduced to remainder kills (UNCHECKED)

Head 10611ea.  Builds on lane171_7 (mixed48 dispatch, extraction
stated as `Pronic16Extraction`) and lane180x_7 (sign/CRT engine,
extraction split into holes H1 `SignAssemblyHyp` + H2
`ClassificationHyp`).  This shard, all UNCHECKED, no commit/push/
dispatch in this lane:

* `assemble3` / `assemble4`: generic same-sign assembly over
  r = 3 / r = 4 pairwise-coprime prime-power blocks (8 / 16 sign
  branches, empty side via unit blocks, composite-modulus
  divisibility and coprimality derived from the pairwise data).
* `sign_assembly`: H1 `SignAssemblyHyp` PROVED from
  `prime_power_block` at the concrete prime-power factorisation
  of each pronic16 base (12 bases r = 3, 420/1260/1560/1980 r = 4).
  Extraction needs only t >= 2; t % 2520 = 1 and t >= 2521 are
  consumed by the certs / remainder kills, not the supplier.
* Census/keying: `ordered160` = all 160 ordered sign-vector pairs
  (y, S, T), S = product of + blocks, T = product of - blocks;
  `alignedKsplit64` = the 64 with S = 1 or T = 1 (32) or
  {S, T} = {k, k+1} (32).  The other 96 are mixed ordered:
  exactly one of (y, S, T), (y, T, S) is in lane171_7
  `mixed48KillTable` (kill-side order; swapped entries
  (156, 39, 4), (1332, 333, 4) are where kill side is the larger
  factor, so a + block at 39/333 yields table entry only after
  the pos/neg swap lemmas below).  Keying is on the full triple,
  never on y or size alone.
* `finite_class`: every coprime factor pair S * T = y at a
  pronic16 base is aligned/k-split, a table entry, or a swapped
  table entry.  Per-base `decide` over S in range (y+1) with
  T = y / S (coprimality is essential: non-unitary pairs such as
  132 = 2 * 66 are not sign-vector pairs and are excluded).
* `classification_of_remainder` / `extraction_of_remainder` /
  `pronic16_large_t_of_remainder`: H2, hence extraction, hence
  the shrunk pronic field, modulo ONLY `RemainderKillHyp`
  (aligned16 + k-split16 kills, lane127_8/128_8 chain, still
  UNCHECKED and riding the lane135_8 patch) plus Lean checks of
  this shard and its import chain.  Fields stay 5, closes = 0,
  `pronic_large_t` stays LABELLED until remainder kills are
  supplied, every shard checks EXIT:0 with standard axioms, and
  `BridgeInputsShrunk16.toBridgeInputs` wiring deletes the field
  at the use site.  BHV alternative and bridge72 alternative are
  distinct routes (lane171_7 header); do not merge accountings.

First-check risks: `decide` over range (y+1) per base (kernel
cost, isolated per base); `Nat.Coprime.mul_left` / `.symm` /
`Nat.coprime_one_left/right` names; `MixedPosData` anonymous
constructor field order in swap lemmas; `prime_power_block`
numeral prime powers unifying with assemble q's; importing
lane180x_7 rechecks lane171_7 mixed48 assembly in one slot
(per-family cert slots first, lane179x_7 order).
-/

open GoormaghtighQuadBridge GoormaghtighHensel GoormaghtighH2TrackB
  GoormaghtighH2Spectral Lane1717PronicAssembly
  Lane180x7PronicExtraction

namespace Lane1727PronicExtraction

/-- Pos data at (S, T) is neg data at (T, S): kill-side swap. -/
def MixedPosData.swap {y S T x t : ℕ} (h : MixedPosData y S T x t) :
    MixedNegData y T S x t :=
  ⟨h.ht, h.hsol, h.CB, h.CA, h.hCBp, h.hCBc, h.hCAp, h.hCAc, h.hB, h.hA⟩

/-- Neg data at (S, T) is pos data at (T, S). -/
def MixedNegData.swap {y S T x t : ℕ} (h : MixedNegData y S T x t) :
    MixedPosData y T S x t :=
  ⟨h.ht, h.hsol, h.CB, h.CA, h.hCBp, h.hCBc, h.hCAp, h.hCAc, h.hB, h.hA⟩

theorem assemble3 {y x t q1 q2 q3 : ℕ} (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    (hprod : ((q1 * q2) * q3) = y) (hd1 : q1 ∣ y) (hd2 : q2 ∣ y) (hd3 : q3 ∣ y) (h12 : Nat.Coprime q1 q2) (h13 : Nat.Coprime q1 q3) (h23 : Nat.Coprime q2 q3) (hb1 : Nonempty (BlockPos y q1 x t) ∨ Nonempty (BlockNeg y q1 x t)) (hb2 : Nonempty (BlockPos y q2 x t) ∨ Nonempty (BlockNeg y q2 x t)) (hb3 : Nonempty (BlockPos y q3 x t) ∨ Nonempty (BlockNeg y q3 x t)) :
    ∃ S T, S * T = y ∧ Nat.Coprime S T ∧
      (Nonempty (MixedPosData y S T x t) ∨ Nonempty (MixedNegData y S T x t)) := by
  rcases hb1 with b1 | b1 <;> rcases hb2 with b2 | b2 <;> rcases hb3 with b3 | b3 <;> obtain ⟨b1⟩ := b1 <;> obtain ⟨b2⟩ := b2 <;> obtain ⟨b3⟩ := b3
  · exact ⟨((q1 * q2) * q3), 1, by rw [← hprod]; ring, (Nat.coprime_one_right _), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) (⟨q3, by rw [← hprod]⟩ : (q1 * q2) ∣ y) hd3 ((h13).mul_left (h23)).isCoprime (combine_pos (by omega) hd1 hd2 (h12).isCoprime b1 b2) b3) (unitBlockNeg y x t)⟩⟩
  · exact ⟨(q1 * q2), q3, by rw [← hprod], ((h13).mul_left (h23)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd1 hd2 (h12).isCoprime b1 b2) b3⟩⟩
  · exact ⟨(q1 * q3), q2, by rw [← hprod]; ring, ((h12).mul_left (h23.symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd1 hd3 (h13).isCoprime b1 b3) b2⟩⟩
  · exact ⟨q1, (q2 * q3), by rw [← hprod]; ring, (((h12.symm).mul_left (h13.symm)).symm), Or.inl ⟨mixedPos_of_blocks ht hsol b1 (combine_neg (by omega) hd2 hd3 (h23).isCoprime b2 b3)⟩⟩
  · exact ⟨(q2 * q3), q1, by rw [← hprod]; ring, ((h12.symm).mul_left (h13.symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd2 hd3 (h23).isCoprime b2 b3) b1⟩⟩
  · exact ⟨q2, (q1 * q3), by rw [← hprod]; ring, (((h12).mul_left (h23.symm)).symm), Or.inl ⟨mixedPos_of_blocks ht hsol b2 (combine_neg (by omega) hd1 hd3 (h13).isCoprime b1 b3)⟩⟩
  · exact ⟨q3, (q1 * q2), by rw [← hprod]; ring, (((h13).mul_left (h23)).symm), Or.inl ⟨mixedPos_of_blocks ht hsol b3 (combine_neg (by omega) hd1 hd2 (h12).isCoprime b1 b2)⟩⟩
  · exact ⟨1, ((q1 * q2) * q3), by rw [← hprod]; ring, (Nat.coprime_one_left _), Or.inl ⟨mixedPos_of_blocks ht hsol (unitBlockPos y x t) (combine_neg (by omega) (⟨q3, by rw [← hprod]⟩ : (q1 * q2) ∣ y) hd3 ((h13).mul_left (h23)).isCoprime (combine_neg (by omega) hd1 hd2 (h12).isCoprime b1 b2) b3)⟩⟩

theorem assemble4 {y x t q1 q2 q3 q4 : ℕ} (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    (hprod : (((q1 * q2) * q3) * q4) = y) (hd1 : q1 ∣ y) (hd2 : q2 ∣ y) (hd3 : q3 ∣ y) (hd4 : q4 ∣ y) (h12 : Nat.Coprime q1 q2) (h13 : Nat.Coprime q1 q3) (h14 : Nat.Coprime q1 q4) (h23 : Nat.Coprime q2 q3) (h24 : Nat.Coprime q2 q4) (h34 : Nat.Coprime q3 q4) (hb1 : Nonempty (BlockPos y q1 x t) ∨ Nonempty (BlockNeg y q1 x t)) (hb2 : Nonempty (BlockPos y q2 x t) ∨ Nonempty (BlockNeg y q2 x t)) (hb3 : Nonempty (BlockPos y q3 x t) ∨ Nonempty (BlockNeg y q3 x t)) (hb4 : Nonempty (BlockPos y q4 x t) ∨ Nonempty (BlockNeg y q4 x t)) :
    ∃ S T, S * T = y ∧ Nat.Coprime S T ∧
      (Nonempty (MixedPosData y S T x t) ∨ Nonempty (MixedNegData y S T x t)) := by
  rcases hb1 with b1 | b1 <;> rcases hb2 with b2 | b2 <;> rcases hb3 with b3 | b3 <;> rcases hb4 with b4 | b4 <;> obtain ⟨b1⟩ := b1 <;> obtain ⟨b2⟩ := b2 <;> obtain ⟨b3⟩ := b3 <;> obtain ⟨b4⟩ := b4
  · exact ⟨(((q1 * q2) * q3) * q4), 1, by rw [← hprod]; ring, (Nat.coprime_one_right _), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) (⟨q4, by rw [← hprod]⟩ : ((q1 * q2) * q3) ∣ y) hd4 (((h14).mul_left (h24)).mul_left (h34)).isCoprime (combine_pos (by omega) (⟨(q3 * q4), by rw [← hprod]; ring⟩ : (q1 * q2) ∣ y) hd3 ((h13).mul_left (h23)).isCoprime (combine_pos (by omega) hd1 hd2 (h12).isCoprime b1 b2) b3) b4) (unitBlockNeg y x t)⟩⟩
  · exact ⟨((q1 * q2) * q3), q4, by rw [← hprod], (((h14).mul_left (h24)).mul_left (h34)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) (⟨(q3 * q4), by rw [← hprod]; ring⟩ : (q1 * q2) ∣ y) hd3 ((h13).mul_left (h23)).isCoprime (combine_pos (by omega) hd1 hd2 (h12).isCoprime b1 b2) b3) b4⟩⟩
  · exact ⟨((q1 * q2) * q4), q3, by rw [← hprod]; ring, (((h13).mul_left (h23)).mul_left (h34.symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) (⟨(q3 * q4), by rw [← hprod]; ring⟩ : (q1 * q2) ∣ y) hd4 ((h14).mul_left (h24)).isCoprime (combine_pos (by omega) hd1 hd2 (h12).isCoprime b1 b2) b4) b3⟩⟩
  · exact ⟨(q1 * q2), (q3 * q4), by rw [← hprod]; ring, ((((h13.symm).mul_left (h14.symm)).symm).mul_left (((h23.symm).mul_left (h24.symm)).symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd1 hd2 (h12).isCoprime b1 b2) (combine_neg (by omega) hd3 hd4 (h34).isCoprime b3 b4)⟩⟩
  · exact ⟨((q1 * q3) * q4), q2, by rw [← hprod]; ring, (((h12).mul_left (h23.symm)).mul_left (h24.symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) (⟨(q2 * q4), by rw [← hprod]; ring⟩ : (q1 * q3) ∣ y) hd4 ((h14).mul_left (h34)).isCoprime (combine_pos (by omega) hd1 hd3 (h13).isCoprime b1 b3) b4) b2⟩⟩
  · exact ⟨(q1 * q3), (q2 * q4), by rw [← hprod]; ring, ((((h12.symm).mul_left (h14.symm)).symm).mul_left (((h23).mul_left (h34.symm)).symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd1 hd3 (h13).isCoprime b1 b3) (combine_neg (by omega) hd2 hd4 (h24).isCoprime b2 b4)⟩⟩
  · exact ⟨(q1 * q4), (q2 * q3), by rw [← hprod]; ring, ((((h12.symm).mul_left (h13.symm)).symm).mul_left (((h24).mul_left (h34)).symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd1 hd4 (h14).isCoprime b1 b4) (combine_neg (by omega) hd2 hd3 (h23).isCoprime b2 b3)⟩⟩
  · exact ⟨q1, ((q2 * q3) * q4), by rw [← hprod]; ring, ((((h12.symm).mul_left (h13.symm)).mul_left (h14.symm)).symm), Or.inl ⟨mixedPos_of_blocks ht hsol b1 (combine_neg (by omega) (⟨(q1 * q4), by rw [← hprod]; ring⟩ : (q2 * q3) ∣ y) hd4 ((h24).mul_left (h34)).isCoprime (combine_neg (by omega) hd2 hd3 (h23).isCoprime b2 b3) b4)⟩⟩
  · exact ⟨((q2 * q3) * q4), q1, by rw [← hprod]; ring, (((h12.symm).mul_left (h13.symm)).mul_left (h14.symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) (⟨(q1 * q4), by rw [← hprod]; ring⟩ : (q2 * q3) ∣ y) hd4 ((h24).mul_left (h34)).isCoprime (combine_pos (by omega) hd2 hd3 (h23).isCoprime b2 b3) b4) b1⟩⟩
  · exact ⟨(q2 * q3), (q1 * q4), by rw [← hprod]; ring, ((((h12).mul_left (h24.symm)).symm).mul_left (((h13).mul_left (h34.symm)).symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd2 hd3 (h23).isCoprime b2 b3) (combine_neg (by omega) hd1 hd4 (h14).isCoprime b1 b4)⟩⟩
  · exact ⟨(q2 * q4), (q1 * q3), by rw [← hprod]; ring, ((((h12).mul_left (h23.symm)).symm).mul_left (((h14).mul_left (h34)).symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd2 hd4 (h24).isCoprime b2 b4) (combine_neg (by omega) hd1 hd3 (h13).isCoprime b1 b3)⟩⟩
  · exact ⟨q2, ((q1 * q3) * q4), by rw [← hprod]; ring, ((((h12).mul_left (h23.symm)).mul_left (h24.symm)).symm), Or.inl ⟨mixedPos_of_blocks ht hsol b2 (combine_neg (by omega) (⟨(q2 * q4), by rw [← hprod]; ring⟩ : (q1 * q3) ∣ y) hd4 ((h14).mul_left (h34)).isCoprime (combine_neg (by omega) hd1 hd3 (h13).isCoprime b1 b3) b4)⟩⟩
  · exact ⟨(q3 * q4), (q1 * q2), by rw [← hprod]; ring, ((((h13).mul_left (h23)).symm).mul_left (((h14).mul_left (h24)).symm)), Or.inl ⟨mixedPos_of_blocks ht hsol (combine_pos (by omega) hd3 hd4 (h34).isCoprime b3 b4) (combine_neg (by omega) hd1 hd2 (h12).isCoprime b1 b2)⟩⟩
  · exact ⟨q3, ((q1 * q2) * q4), by rw [← hprod]; ring, ((((h13).mul_left (h23)).mul_left (h34.symm)).symm), Or.inl ⟨mixedPos_of_blocks ht hsol b3 (combine_neg (by omega) (⟨(q3 * q4), by rw [← hprod]; ring⟩ : (q1 * q2) ∣ y) hd4 ((h14).mul_left (h24)).isCoprime (combine_neg (by omega) hd1 hd2 (h12).isCoprime b1 b2) b4)⟩⟩
  · exact ⟨q4, ((q1 * q2) * q3), by rw [← hprod]; ring, ((((h14).mul_left (h24)).mul_left (h34)).symm), Or.inl ⟨mixedPos_of_blocks ht hsol b4 (combine_neg (by omega) (⟨(q3 * q4), by rw [← hprod]; ring⟩ : (q1 * q2) ∣ y) hd3 ((h13).mul_left (h23)).isCoprime (combine_neg (by omega) hd1 hd2 (h12).isCoprime b1 b2) b3)⟩⟩
  · exact ⟨1, (((q1 * q2) * q3) * q4), by rw [← hprod]; ring, (Nat.coprime_one_left _), Or.inl ⟨mixedPos_of_blocks ht hsol (unitBlockPos y x t) (combine_neg (by omega) (⟨q4, by rw [← hprod]⟩ : ((q1 * q2) * q3) ∣ y) hd4 (((h14).mul_left (h24)).mul_left (h34)).isCoprime (combine_neg (by omega) (⟨(q3 * q4), by rw [← hprod]; ring⟩ : (q1 * q2) ∣ y) hd3 ((h13).mul_left (h23)).isCoprime (combine_neg (by omega) hd1 hd2 (h12).isCoprime b1 b2) b3) b4)⟩⟩

/-- H1 discharged: sign assembly at every pronic16 base, from the
concrete prime-power factorisation.  UNCHECKED. -/
theorem sign_assembly : SignAssemblyHyp := by
  intro s hy _hmod ht
  have ht2 : 2 ≤ s.t := by omega
  have hsol := rawsol_hsol s
  simp only [Lane1668Pronic.pronic16, List.mem_cons, List.not_mem_nil,
    or_false] at hy
  rcases hy with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h
  · exact assemble3 (q1 := 2^2) (q2 := 3^1) (q3 := 11^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 11) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^2) (q2 := 3^1) (q3 := 13^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 13) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^4) (q2 := 3^1) (q3 := 5^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 4) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^2) (q2 := 5^1) (q3 := 19^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 19) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble4 (q1 := 2^2) (q2 := 3^1) (q3 := 5^1) (q4 := 7^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 7) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^3) (q2 := 3^1) (q3 := 23^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 3) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 23) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^3) (q2 := 3^1) (q3 := 5^2) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 3) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^2) (q2 := 3^3) (q3 := 7^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 3) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 7) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^2) (q2 := 7^1) (q3 := 29^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 7) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 29) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^5) (q2 := 3^1) (q3 := 11^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 5) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 11) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble4 (q1 := 2^2) (q2 := 3^2) (q3 := 5^1) (q4 := 7^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 7) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^2) (q2 := 3^2) (q3 := 37^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 37) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble4 (q1 := 2^3) (q2 := 3^1) (q3 := 5^1) (q4 := 13^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 3) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 13) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^3) (q2 := 5^1) (q3 := 41^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 3) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 41) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble3 (q1 := 2^2) (q2 := 11^1) (q3 := 43^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 11) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 43) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)
  · exact assemble4 (q1 := 2^2) (q2 := 3^2) (q3 := 5^1) (q4 := 11^1) ht2 hsol (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by rw [h]; decide) (by decide) (by decide) (by decide) (by decide) (by decide) (by decide) (prime_power_block (p := 2) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 3) (e := 2) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 5) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol) (prime_power_block (p := 11) (e := 1) (by decide +kernel) (by decide +kernel) (by rw [h]; decide) hsol)

/-- All 160 ordered sign-vector pairs (y, S, T) at pronic16 bases. -/
def ordered160 : List (ℕ × ℕ × ℕ) :=
  [(132, 132, 1), (132, 12, 11), (132, 44, 3), (132, 4, 33),
   (132, 33, 4), (132, 3, 44), (132, 11, 12), (132, 1, 132),
   (156, 156, 1), (156, 12, 13), (156, 52, 3), (156, 4, 39),
   (156, 39, 4), (156, 3, 52), (156, 13, 12), (156, 1, 156),
   (240, 240, 1), (240, 48, 5), (240, 80, 3), (240, 16, 15),
   (240, 15, 16), (240, 3, 80), (240, 5, 48), (240, 1, 240),
   (380, 380, 1), (380, 20, 19), (380, 76, 5), (380, 4, 95),
   (380, 95, 4), (380, 5, 76), (380, 19, 20), (380, 1, 380),
   (420, 420, 1), (420, 60, 7), (420, 84, 5), (420, 12, 35),
   (420, 140, 3), (420, 20, 21), (420, 28, 15), (420, 4, 105),
   (420, 105, 4), (420, 15, 28), (420, 21, 20), (420, 3, 140),
   (420, 35, 12), (420, 5, 84), (420, 7, 60), (420, 1, 420),
   (552, 552, 1), (552, 24, 23), (552, 184, 3), (552, 8, 69),
   (552, 69, 8), (552, 3, 184), (552, 23, 24), (552, 1, 552),
   (600, 600, 1), (600, 24, 25), (600, 200, 3), (600, 8, 75),
   (600, 75, 8), (600, 3, 200), (600, 25, 24), (600, 1, 600),
   (756, 756, 1), (756, 108, 7), (756, 28, 27), (756, 4, 189),
   (756, 189, 4), (756, 27, 28), (756, 7, 108), (756, 1, 756),
   (812, 812, 1), (812, 28, 29), (812, 116, 7), (812, 4, 203),
   (812, 203, 4), (812, 7, 116), (812, 29, 28), (812, 1, 812),
   (1056, 1056, 1), (1056, 96, 11), (1056, 352, 3), (1056, 32, 33),
   (1056, 33, 32), (1056, 3, 352), (1056, 11, 96), (1056, 1, 1056),
   (1260, 1260, 1), (1260, 180, 7), (1260, 252, 5), (1260, 36, 35),
   (1260, 140, 9), (1260, 20, 63), (1260, 28, 45), (1260, 4, 315),
   (1260, 315, 4), (1260, 45, 28), (1260, 63, 20), (1260, 9, 140),
   (1260, 35, 36), (1260, 5, 252), (1260, 7, 180), (1260, 1, 1260),
   (1332, 1332, 1), (1332, 36, 37), (1332, 148, 9), (1332, 4, 333),
   (1332, 333, 4), (1332, 9, 148), (1332, 37, 36), (1332, 1, 1332),
   (1560, 1560, 1), (1560, 120, 13), (1560, 312, 5), (1560, 24, 65),
   (1560, 520, 3), (1560, 40, 39), (1560, 104, 15), (1560, 8, 195),
   (1560, 195, 8), (1560, 15, 104), (1560, 39, 40), (1560, 3, 520),
   (1560, 65, 24), (1560, 5, 312), (1560, 13, 120), (1560, 1, 1560),
   (1640, 1640, 1), (1640, 40, 41), (1640, 328, 5), (1640, 8, 205),
   (1640, 205, 8), (1640, 5, 328), (1640, 41, 40), (1640, 1, 1640),
   (1892, 1892, 1), (1892, 44, 43), (1892, 172, 11), (1892, 4, 473),
   (1892, 473, 4), (1892, 11, 172), (1892, 43, 44), (1892, 1, 1892),
   (1980, 1980, 1), (1980, 180, 11), (1980, 396, 5), (1980, 36, 55),
   (1980, 220, 9), (1980, 20, 99), (1980, 44, 45), (1980, 4, 495),
   (1980, 495, 4), (1980, 45, 44), (1980, 99, 20), (1980, 9, 220),
   (1980, 55, 36), (1980, 5, 396), (1980, 11, 180), (1980, 1, 1980)]

/-- The 64 ordered pairs that are aligned (S=1 or T=1) or k-split. -/
def alignedKsplit64 : List (ℕ × ℕ × ℕ) :=
  [(132, 132, 1), (132, 12, 11), (132, 11, 12), (132, 1, 132),
   (156, 156, 1), (156, 12, 13), (156, 13, 12), (156, 1, 156),
   (240, 240, 1), (240, 16, 15), (240, 15, 16), (240, 1, 240),
   (380, 380, 1), (380, 20, 19), (380, 19, 20), (380, 1, 380),
   (420, 420, 1), (420, 20, 21), (420, 21, 20), (420, 1, 420),
   (552, 552, 1), (552, 24, 23), (552, 23, 24), (552, 1, 552),
   (600, 600, 1), (600, 24, 25), (600, 25, 24), (600, 1, 600),
   (756, 756, 1), (756, 28, 27), (756, 27, 28), (756, 1, 756),
   (812, 812, 1), (812, 28, 29), (812, 29, 28), (812, 1, 812),
   (1056, 1056, 1), (1056, 32, 33), (1056, 33, 32), (1056, 1, 1056),
   (1260, 1260, 1), (1260, 36, 35), (1260, 35, 36), (1260, 1, 1260),
   (1332, 1332, 1), (1332, 36, 37), (1332, 37, 36), (1332, 1, 1332),
   (1560, 1560, 1), (1560, 40, 39), (1560, 39, 40), (1560, 1, 1560),
   (1640, 1640, 1), (1640, 40, 41), (1640, 41, 40), (1640, 1, 1640),
   (1892, 1892, 1), (1892, 44, 43), (1892, 43, 44), (1892, 1, 1892),
   (1980, 1980, 1), (1980, 44, 45), (1980, 45, 44), (1980, 1, 1980)]

set_option maxRecDepth 10000 in
theorem ordered160_length : ordered160.length = 160 := by decide +kernel

set_option maxRecDepth 10000 in
theorem alignedKsplit64_length : alignedKsplit64.length = 64 := by decide +kernel

/- Census keying: every ordered sign pair is aligned/k-split or
mixed, and mixed pairs hit the kill table in exactly one order
(decide checks at least one order; mirror checks exactly one,
96 mixed ordered = 48 table entries x 2 orders). -/
set_option maxRecDepth 10000 in
theorem ordered160_classify :
    ∀ p ∈ ordered160, p ∈ alignedKsplit64 ∨
      p ∈ mixed48KillTable ∨ (p.1, p.2.2, p.2.1) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify132 :
    ∀ S ∈ List.range 133, S ∣ 132 → Nat.Coprime S (132 / S) →
      (132, S, 132 / S) ∈ alignedKsplit64 ∨
      (132, S, 132 / S) ∈ mixed48KillTable ∨
      (132, 132 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify156 :
    ∀ S ∈ List.range 157, S ∣ 156 → Nat.Coprime S (156 / S) →
      (156, S, 156 / S) ∈ alignedKsplit64 ∨
      (156, S, 156 / S) ∈ mixed48KillTable ∨
      (156, 156 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify240 :
    ∀ S ∈ List.range 241, S ∣ 240 → Nat.Coprime S (240 / S) →
      (240, S, 240 / S) ∈ alignedKsplit64 ∨
      (240, S, 240 / S) ∈ mixed48KillTable ∨
      (240, 240 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify380 :
    ∀ S ∈ List.range 381, S ∣ 380 → Nat.Coprime S (380 / S) →
      (380, S, 380 / S) ∈ alignedKsplit64 ∨
      (380, S, 380 / S) ∈ mixed48KillTable ∨
      (380, 380 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify420 :
    ∀ S ∈ List.range 421, S ∣ 420 → Nat.Coprime S (420 / S) →
      (420, S, 420 / S) ∈ alignedKsplit64 ∨
      (420, S, 420 / S) ∈ mixed48KillTable ∨
      (420, 420 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify552 :
    ∀ S ∈ List.range 553, S ∣ 552 → Nat.Coprime S (552 / S) →
      (552, S, 552 / S) ∈ alignedKsplit64 ∨
      (552, S, 552 / S) ∈ mixed48KillTable ∨
      (552, 552 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify600 :
    ∀ S ∈ List.range 601, S ∣ 600 → Nat.Coprime S (600 / S) →
      (600, S, 600 / S) ∈ alignedKsplit64 ∨
      (600, S, 600 / S) ∈ mixed48KillTable ∨
      (600, 600 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify756 :
    ∀ S ∈ List.range 757, S ∣ 756 → Nat.Coprime S (756 / S) →
      (756, S, 756 / S) ∈ alignedKsplit64 ∨
      (756, S, 756 / S) ∈ mixed48KillTable ∨
      (756, 756 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify812 :
    ∀ S ∈ List.range 813, S ∣ 812 → Nat.Coprime S (812 / S) →
      (812, S, 812 / S) ∈ alignedKsplit64 ∨
      (812, S, 812 / S) ∈ mixed48KillTable ∨
      (812, 812 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify1056 :
    ∀ S ∈ List.range 1057, S ∣ 1056 → Nat.Coprime S (1056 / S) →
      (1056, S, 1056 / S) ∈ alignedKsplit64 ∨
      (1056, S, 1056 / S) ∈ mixed48KillTable ∨
      (1056, 1056 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify1260 :
    ∀ S ∈ List.range 1261, S ∣ 1260 → Nat.Coprime S (1260 / S) →
      (1260, S, 1260 / S) ∈ alignedKsplit64 ∨
      (1260, S, 1260 / S) ∈ mixed48KillTable ∨
      (1260, 1260 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify1332 :
    ∀ S ∈ List.range 1333, S ∣ 1332 → Nat.Coprime S (1332 / S) →
      (1332, S, 1332 / S) ∈ alignedKsplit64 ∨
      (1332, S, 1332 / S) ∈ mixed48KillTable ∨
      (1332, 1332 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify1560 :
    ∀ S ∈ List.range 1561, S ∣ 1560 → Nat.Coprime S (1560 / S) →
      (1560, S, 1560 / S) ∈ alignedKsplit64 ∨
      (1560, S, 1560 / S) ∈ mixed48KillTable ∨
      (1560, 1560 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify1640 :
    ∀ S ∈ List.range 1641, S ∣ 1640 → Nat.Coprime S (1640 / S) →
      (1640, S, 1640 / S) ∈ alignedKsplit64 ∨
      (1640, S, 1640 / S) ∈ mixed48KillTable ∨
      (1640, 1640 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify1892 :
    ∀ S ∈ List.range 1893, S ∣ 1892 → Nat.Coprime S (1892 / S) →
      (1892, S, 1892 / S) ∈ alignedKsplit64 ∨
      (1892, S, 1892 / S) ∈ mixed48KillTable ∨
      (1892, 1892 / S, S) ∈ mixed48KillTable := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem classify1980 :
    ∀ S ∈ List.range 1981, S ∣ 1980 → Nat.Coprime S (1980 / S) →
      (1980, S, 1980 / S) ∈ alignedKsplit64 ∨
      (1980, S, 1980 / S) ∈ mixed48KillTable ∨
      (1980, 1980 / S, S) ∈ mixed48KillTable := by
  decide +kernel

theorem pronic16_pos {y : ℕ} (hy : y ∈ Lane1668Pronic.pronic16) :
    0 < y := by
  simp only [Lane1668Pronic.pronic16, List.mem_cons, List.not_mem_nil,
    or_false] at hy
  omega

/-- Finite classification of coprime factor pairs at pronic16
bases.  Coprimality essential (non-unitary pairs excluded). -/
theorem finite_class {y S T : ℕ} (hy : y ∈ Lane1668Pronic.pronic16)
    (hST : S * T = y) (hcop : Nat.Coprime S T) :
    (y, S, T) ∈ alignedKsplit64 ∨ (y, S, T) ∈ mixed48KillTable ∨
      (y, T, S) ∈ mixed48KillTable := by
  have hypos : 0 < y := pronic16_pos hy
  have hSpos : 0 < S := by
    rcases Nat.eq_zero_or_pos S with h | h
    · rw [h] at hST; simp at hST; omega
    · exact h
  have hT : T = y / S := by
    rw [← hST, Nat.mul_div_cancel_left T hSpos]
  have hSle : S ≤ y :=
    Nat.le_of_dvd hypos ⟨T, hST.symm⟩
  have hmem : S ∈ List.range (y + 1) := List.mem_range.mpr (by omega)
  have hdvd : S ∣ y := ⟨T, hST.symm⟩
  have hcop' : Nat.Coprime S (y / S) := by
    rw [← hT]; exact hcop
  simp only [Lane1668Pronic.pronic16, List.mem_cons, List.not_mem_nil,
    or_false] at hy
  rcases hy with h | h | h | h | h | h | h | h | h | h | h | h | h | h | h | h <;>
    subst h
  · have hc := classify132 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify156 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify240 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify380 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify420 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify552 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify600 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify756 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify812 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify1056 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify1260 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify1332 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify1560 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify1640 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify1892 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc
  · have hc := classify1980 S hmem hdvd hcop'
    rw [← hT] at hc
    exact hc

/-- The only remaining extraction input: aligned16 + k-split16
kills (lane127_8/128_8 chain; UNCHECKED, lane135_8 patch owed).
Stated over the explicit 64-entry census list so its supplier
must key on (y, S, T), not on y alone. -/
def RemainderKillHyp : Prop :=
  ∀ (y S T x t : ℕ), (y, S, T) ∈ alignedKsplit64 →
    t % 2520 = 1 → 2521 ≤ t →
    (Nonempty (MixedPosData y S T x t) ∨ Nonempty (MixedNegData y S T x t)) → False

/-- H2 modulo remainder kills only. -/
theorem classification_of_remainder (H : RemainderKillHyp) :
    ClassificationHyp := by
  intro y S T x t hy hST hcop hmod ht hdata
  rcases finite_class hy hST hcop with h | h | h
  · exact Or.inr (H y S T x t h hmod ht hdata)
  · exact Or.inl ⟨S, T, h, hdata⟩
  · rcases hdata with hpos | hneg
    · obtain ⟨hpos⟩ := hpos; exact Or.inl ⟨T, S, h, Or.inr ⟨⟨hpos.ht, hpos.hsol, hpos.CB, hpos.CA, hpos.hCBp, hpos.hCBc, hpos.hCAp, hpos.hCAc, hpos.hB, hpos.hA⟩⟩⟩
    · obtain ⟨hneg⟩ := hneg; exact Or.inl ⟨T, S, h, Or.inl ⟨⟨hneg.ht, hneg.hsol, hneg.CB, hneg.CA, hneg.hCBp, hneg.hCBc, hneg.hCAp, hneg.hCAc, hneg.hB, hneg.hA⟩⟩⟩

/-- Extraction modulo remainder kills only (H1 proved above). -/
theorem extraction_of_remainder (H : RemainderKillHyp) :
    Pronic16Extraction :=
  extraction_of_holes sign_assembly (classification_of_remainder H)

/-- Shrunk pronic field modulo remainder kills only.  Fields stay
5 until H is supplied, all shards check EXIT:0, and the field is
deleted at the use site via `BridgeInputsShrunk16.toBridgeInputs`. -/
theorem pronic16_large_t_of_remainder (H : RemainderKillHyp) :
    ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
      s.t % 2520 = 1 → 2521 ≤ s.t → False :=
  pronic16_large_t_of_extraction (extraction_of_remainder H)

#print axioms assemble3
#print axioms assemble4
#print axioms sign_assembly
#print axioms finite_class
#print axioms classification_of_remainder
#print axioms extraction_of_remainder
#print axioms pronic16_large_t_of_remainder

end Lane1727PronicExtraction
