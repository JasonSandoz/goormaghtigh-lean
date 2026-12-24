-- fix12_3 fixed copy B (independent) of drafts/lane173_7_pronic_remainder.lean
-- (pronic slot12, log drafts/pronic_all13_slot12j.log EXIT:1, 2 errors:
-- unsolved goals L187:59/L188:59), UNCHECKED, no Lean run in this lane.
-- Source sha256 b44a0eee74d6... pinned in drafts/fix12_3_check.py.
-- Only change vs source: branch T+1=S of remainder_kill. The
-- refine-anonymous-constructor + bracket tactic list at L187/L188
-- left its field holes unsolved (j log); replaced by the passing
-- branch-3 shape applied to the swapped data:
--   convert Lane1727PronicExtraction.MixedPosData.swap h using 2 <;> omega
-- (resp. MixedNegData.swap), plus a defeq `change T + 1 = S at hdiff`
-- so omega sees hdiff without (y,S,T) projections. Statements, other
-- proofs, and the 6 axiom prints unchanged. Same namespace
-- Lane1737PronicRemainder as canonical: do not co-import.

-- cron216x_1 Nonempty fix copy of lane173_7_pronic_remainder.lean (UNCHECKED, no Lean run).
-- Block/Mixed data structures carry C/CA/CB : Int data => Type, not
-- Prop; every Or disjunct wrapped in Nonempty, consumers destructure
-- with angle brackets. Same namespace as canonical: do not co-import.
-- Swap into canonical (hash-pinned) only in slot order 10->11->12.

import drafts.lane172_7_pronic_extraction

/- audit6_5 fixed copy of lane173_7 (pronic slot12), UNCHECKED:
2 bare table `decide` (alignedKsplit64_shape over 64 entries,
pronic16_subset_pronic19) -> set_option maxRecDepth 10000 +
decide +kernel, mirroring lane194_2 slot11 fix on lane172_7.
Statements, proof terms otherwise, and axiom prints unchanged
(revert = source bytes). Same namespace Lane1737PronicRemainder
as canonical: do not co-import. Inherited dep state (lane172_7
lane194_2-fixed copy -> lane180x_7 -> lane171_7 -> lane168_7
chain) is NOT fixed by this copy. -/

/-!
# lane173_7 pronic RemainderKillHyp discharge attempt (UNCHECKED)

Head 10611ea.  Attacks lane172_7 `RemainderKillHyp` (aligned16 +
k-split16 over `alignedKsplit64`, 64 ordered entries).  No
commit/push/dispatch/local Lean in this lane; shard UNCHECKED.
Fields stay 5, closes = 0, `pronic_large_t` stays LABELLED until
this shard and its whole import chain check EXIT:0 with standard
axioms in a slot and the field is deleted at the use site via
`BridgeInputsShrunk16.toBridgeInputs` (lane168_7).

Two simplifications over the lane172_7 wiring note:

* Aligned needs NO CRT root combine (`aligned_combine_false` is
  for the k/(k+1) same-sign split): at (y, y, 1) / (y, 1, y) the
  data already carries a y-level Hensel root, so lane128_8
  `aligned_false` applies directly to CA (resp. CB), plain or
  conjugate according to sign/side.  No t congruence needed.
* K-split needs no 64-case casing and no universal-root
  (`∀ CA0`) form: a `decide` shape lemma over the census list
  gives aligned ∨ S+1=T ∨ T+1=S; the non-Wieferich witness comes
  from lane125_8 `pronic19_witness` (pronic16 ⊆ pronic19,
  `decide`), with S (resp. T) identified with the witness k by
  lane129_8 `pronic_inj`.  Pattern P (k plain, k+1 conjugate,
  i.e. pos at (k, k+1) / neg at (k+1, k) after lane172_7 swap)
  is lane127_8 `pronic_no_sol_of_orientation` verbatim.
  Pattern C (k conjugate, k+1 plain) is proved explicitly via
  lane128_8 `collapse_pm_of_orientation` at γ ↦ conj γ +
  `false_of_pm`, mirroring `pm_of_conj_ksplit` but consuming the
  explicit CA/CB in the data instead of hensel_lift + ∀-roots;
  this avoids both `hensel_unique` transfer and constructing a
  `PronicRawSol` (whose hx : 2 ≤ x is not in `MixedPos/NegData`).
  t % 2520 = 1, t ≥ 2521 are used only as t = 2ℓ+1, ℓ ≥ 1.

Import chain rides the known lane127_8 bullet-dedent EXIT:1;
lane135_8 patch parts 1+2 must be applied+committed before any
slot on this target can pass (lane178x_7).  First-check risks:
`push_cast at hsol` normal form vs lane127_8 hsol shape;
`phi_conj` rewrite + conjRoot defeq in pattern C (copied from
`pm_of_conj_ksplit`); subst direction in the S=k / T=k steps;
`decide` shape lemma kernel cost over 64 entries (small);
importing lane172_7 rechecks lane171_7 mixed48 + lane172_7
finite_class decides in one slot (per-family slots first,
lane172_7 obligation 2 order).
-/

open GoormaghtighQuadBridge GoormaghtighHensel GoormaghtighH2TrackB
  GoormaghtighH2RuleB GoormaghtighH2PronicUniversal GoormaghtighH2Free
  GoormaghtighH2Spectral Lane1717PronicAssembly
  Lane1727PronicExtraction

namespace Lane1737PronicRemainder

/-- Aligned kill, all four sign/side combinations, directly from
the y-level root already in the data.  No CRT combine, no
t congruence. -/
theorem aligned_false_of_data {y S T x t : ℕ} (hy : 2 ≤ y)
    (hside : (S = 1 ∧ T = y) ∨ (T = 1 ∧ S = y))
    (hdata : Nonempty (MixedPosData y S T x t) ∨ Nonempty (MixedNegData y S T x t)) :
    False := by
  rcases hside with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> rcases hdata with h | h <;> obtain ⟨h⟩ := h
  · exact Lane1288Pronic.aligned_false hy h.ht h.hsol h.hCBp h.hCBc
      (Or.inr h.hB)
  · exact Lane1288Pronic.aligned_false hy h.ht h.hsol h.hCBp h.hCBc
      (Or.inl h.hB)
  · exact Lane1288Pronic.aligned_false hy h.ht h.hsol h.hCAp h.hCAc
      (Or.inl h.hA)
  · exact Lane1288Pronic.aligned_false hy h.ht h.hsol h.hCAp h.hCAc
      (Or.inr h.hA)

/-- K-split pattern P: k plain, k+1 conjugate.  Lane127_8
explicit-root consumer verbatim. -/
theorem ksplit_pos_false {k x t p : ℕ} (hk : 2 ≤ k)
    (hp : Nat.Prime p) (hpdvd : p ∣ 2 * k + 1)
    (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1)
    (hℓt : ∃ ℓ, 1 ≤ ℓ ∧ t = 2 * ℓ + 1)
    (h : MixedPosData (k * (k + 1)) k (k + 1) x t) : False := by
  obtain ⟨ℓ, hℓ, rfl⟩ := hℓt
  have hsol := h.hsol
  push_cast at hsol
  exact Lane1278Pronic.pronic_no_sol_of_orientation hk hp hpdvd hnw hℓ
    hsol h.hCAp h.hCAc h.hCBp h.hCBc h.hA h.hB

/-- K-split pattern C: k conjugate, k+1 plain.  Explicit-root
version of lane128_8 `pm_of_conj_ksplit` (γ ↦ conj γ collapse)
+ `false_of_pm`; no ∀-root form, no `PronicRawSol`. -/
theorem ksplit_neg_false {k x t p : ℕ} (hk : 2 ≤ k)
    (hp : Nat.Prime p) (hpdvd : p ∣ 2 * k + 1)
    (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1)
    (hℓt : ∃ ℓ, 1 ≤ ℓ ∧ t = 2 * ℓ + 1)
    (h : MixedNegData (k * (k + 1)) k (k + 1) x t) : False := by
  obtain ⟨ℓ, hℓ, rfl⟩ := hℓt
  have hN0 := norm_gammaElt_h2 (y := k * (k + 1)) (x := x)
    (t := 2 * ℓ + 1) h.hsol
  have hN : QuadElt.norm (rOf (k * (k + 1))) (sOf (k * (k + 1)))
      (QuadElt.conj (rOf (k * (k + 1)))
        (gammaElt (k * (k + 1)) x))
      = (((k * (k + 1) : ℕ) : ℤ) - 1)
        * ((k * (k + 1) : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1)) := by
    rw [QuadElt.norm_conj]; exact hN0
  have hγy : (QuadElt.conj (rOf (k * (k + 1)))
      (gammaElt (k * (k + 1)) x)).y = -1 := by
    dsimp only [QuadElt.conj]; rw [gammaElt_y]
  have hA' : (k : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi h.CA (QuadElt.conj (rOf (k * (k + 1)))
          (gammaElt (k * (k + 1)) x)) := by
    have hh := h.hA
    rw [phi_conj]
    exact hh
  have hB' : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi (conjRoot (k * (k + 1)) h.CB)
          (QuadElt.conj (rOf (k * (k + 1)))
            (gammaElt (k * (k + 1)) x)) := by
    have hh := h.hB
    rw [phi_conj]
    have hroot : rOf (k * (k + 1)) - conjRoot (k * (k + 1)) h.CB
        = h.CB := by
      dsimp only [conjRoot]; ring
    rw [hroot]; exact hh
  exact Lane1288Pronic.false_of_pm hk hp hpdvd hnw hℓ
    (Lane1288Pronic.collapse_pm_of_orientation hk (Or.inr hγy) hN
      Lane1288Pronic.dvd_phi_half_conj_gamma
      h.hCAp h.hCAc h.hCBp h.hCBc hA' hB')

/- Census shape: every remainder entry is aligned or k-split
(diff-1 sides), at a pronic16 base, S * T = y. -/
set_option maxRecDepth 10000 in
theorem alignedKsplit64_shape :
    ∀ p ∈ alignedKsplit64,
      p.1 ∈ Lane1668Pronic.pronic16 ∧ 2 ≤ p.1 ∧
      p.2.1 * p.2.2 = p.1 ∧
      ((p.2.1 = 1 ∧ p.2.2 = p.1) ∨ (p.2.2 = 1 ∧ p.2.1 = p.1) ∨
        p.2.1 + 1 = p.2.2 ∨ p.2.2 + 1 = p.2.1) := by
  decide +kernel

set_option maxRecDepth 10000 in
theorem pronic16_subset_pronic19 :
    ∀ y ∈ Lane1668Pronic.pronic16, y ∈ Lane1258Pronic.pronic19 := by
  decide +kernel

/-- `RemainderKillHyp` discharged (UNCHECKED): aligned32 via
`aligned_false_of_data`, k-split32 via pattern P/C above with
lane172_7 swap at the (k+1, k) order. -/
theorem remainder_kill : RemainderKillHyp := by
  intro y S T x t hmem hmod ht2521 hdata
  obtain ⟨hy16, hy2, hST, hshape⟩ :=
    alignedKsplit64_shape (y, S, T) hmem
  obtain ⟨k, p, hk, hy_eq, hp, hpdvd, hnw⟩ :=
    Lane1258Pronic.pronic19_witness
      (pronic16_subset_pronic19 y hy16)
  have hℓt : ∃ ℓ, 1 ≤ ℓ ∧ t = 2 * ℓ + 1 :=
    ⟨(t - 1) / 2, by omega, by omega⟩
  rcases hshape with hside | hside | hdiff | hdiff
  · exact aligned_false_of_data hy2 (Or.inl hside) hdata
  · exact aligned_false_of_data hy2 (Or.inr hside) hdata
  · -- S + 1 = T, so S = k by pronic-root uniqueness
    have hSk : S = k :=
      Lane1298Pronic.pronic_inj (by rw [hdiff, hST, hy_eq])
    subst hSk
    rcases hdata with h | h <;> obtain ⟨h⟩ := h
    · exact ksplit_pos_false hk hp hpdvd hnw hℓt (by convert h using 2 <;> omega)
    · exact ksplit_neg_false hk hp hpdvd hnw hℓt (by convert h using 2 <;> omega)
  · -- T + 1 = S, so T = k; swap data to (k, k+1) order
    have hTk : T = k :=
      Lane1298Pronic.pronic_inj
        (by rw [hdiff, Nat.mul_comm T S, hST, hy_eq])
    subst hTk
    change T + 1 = S at hdiff
    rcases hdata with h | h <;> obtain ⟨h⟩ := h
    · exact ksplit_neg_false (x := x) hk hp hpdvd hnw hℓt (by convert Lane1727PronicExtraction.MixedPosData.swap h using 2 <;> omega)
    · exact ksplit_pos_false (x := x) hk hp hpdvd hnw hℓt (by convert Lane1727PronicExtraction.MixedNegData.swap h using 2 <;> omega)

/-- Extraction, modulo Lean checks of the import chain only. -/
theorem extraction : Pronic16Extraction :=
  extraction_of_remainder remainder_kill

/-- Shrunk pronic field, modulo Lean checks + use-site wiring.
Fields stay 5 until then; `pronic_large_t` stays LABELLED. -/
theorem pronic16_large_t :
    ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
      s.t % 2520 = 1 → 2521 ≤ s.t → False :=
  pronic16_large_t_of_remainder remainder_kill

#print axioms aligned_false_of_data
#print axioms ksplit_pos_false
#print axioms ksplit_neg_false
#print axioms remainder_kill
#print axioms extraction
#print axioms pronic16_large_t

end Lane1737PronicRemainder
