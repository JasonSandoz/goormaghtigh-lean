import h2_pronic_complete_bhv

/-!
# Lane124-10 — pronic_large_t supplier wiring (LABELLED, closes nothing)

Two explicitly labelled routes into the exact `pronic_large_t`
field shape of `BridgeInputs` (`h2_spectral_bridge_full.lean`):
`∀ s : RawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False`.
`PronicRawSol`/`pronic19` below are verbatim copies (gate-checked
field-for-field / list-for-list by `drafts/lane124_pronic.py`)
because importing the bridge pulls the OAI closure; at integration
delete the copies and use the bridge's own names.

Route 1 (Matveev-labelled): `MatveevPronicHyp.bound` is the
consequence of external Matveev 3-log (Bugeaud–Mignotte–Siksek
form, D=2) + exact Baker–Davenport/de Weger lattice reduction +
GP `bnfcertify=1` gamma enumeration over all 19 bases
(gamma_total=62, worst T0=7.966e16, worst t_red≤11.21, hence
t≤11; `drafts/pdf_matveev.py`, audit `drafts/lane_next_pronic.md`).
Matveev has NO Lean form on pin v4.34.1/Mathlib d13f23b7: this is
a labelled external hypothesis, never a discharge. Float-margin
hardening (lane_next patch C) is still owed before any Lean-data
certificate claim.

Route 2 (BHV-labelled + bridge-labelled):
`BHVOddLehmerHyp` (Bilu–Hanrot–Voutier 2001 Thm 1.4, repaired
Q≠0 form, OPEN-PUBLISHED, unformalized) composed with
`PronicSeqBridgeHyp` — the still-owed m=1 orientation bridge
(solution at pronic y, t≥2521 ⇒ pronicSeq = ±1; orientation
dispatch + 4 collapse survivors (380,5),(552,8),(600,8),(1892,11)
owed, `drafts/pronic_bridge_design.md`). Composition uses the
checked `h2_pronic_complete_all_k`. Neither hypothesis is
discharged here; `pronic_large_t` remains LABELLED/undischarged,
supplier_wired=0 in the bridge until main integrates one route.
-/

namespace Lane124Pronic

open GoormaghtighH2PronicUniversal
open GoormaghtighH2PronicCompleteBHV

/-- Verbatim copy of bridge `RawSol` (gate-checked). -/
structure PronicRawSol where
  x : ℕ
  y : ℕ
  t : ℕ
  hx : 2 ≤ x
  hy : 2 ≤ y
  ht : 3 ≤ t
  hy_even : Even y
  heq : (y - 1) * (x ^ 2 + x + 1) = y ^ (2 * t) - 1

/-- Verbatim copy of bridge `pronic19` (gate-checked). -/
def pronic19 : List ℕ :=
  [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
   1056, 1260, 1332, 1560, 1640, 1892, 1980]

/-- LABELLED external hypothesis: Matveev+LLL consequence t≤11
(worst t_red≤11.21) at every pronic19 base. See header. -/
structure MatveevPronicHyp : Prop where
  bound : ∀ s : PronicRawSol, s.y ∈ pronic19 → s.t ≤ 11

/-- Route 1 wiring: Matveev-labelled hyp ⇒ pronic_large_t shape. -/
theorem pronic_large_t_of_matveev (hM : MatveevPronicHyp) :
    ∀ s : PronicRawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False := by
  intro s hy ht
  have := hM.bound s hy
  omega

/-- LABELLED owed bridge: H2 solution at pronic19, t≥2521 ⇒
sequence value ±1 at some k≥1, ℓ≥1 with y=k(k+1). See header. -/
structure PronicSeqBridgeHyp : Prop where
  to_seq : ∀ s : PronicRawSol, s.y ∈ pronic19 → 2521 ≤ s.t →
    ∃ k ℓ : ℕ, 1 ≤ k ∧ 1 ≤ ℓ ∧ s.y = k * (k + 1) ∧
      (pronicSeq ((k : ℤ) * ((k : ℤ) + 1))
          ((4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1) *
            (((k : ℤ) * ((k : ℤ) + 1)) - 1)) ℓ = 1 ∨
       pronicSeq ((k : ℤ) * ((k : ℤ) + 1))
          ((4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1) *
            (((k : ℤ) * ((k : ℤ) + 1)) - 1)) ℓ = -1)

/-- Route 2 wiring: BHV-labelled + bridge-labelled ⇒
pronic_large_t shape, via checked `h2_pronic_complete_all_k`. -/
theorem pronic_large_t_of_bhv (hBHV : BHVOddLehmerHyp)
    (hB : PronicSeqBridgeHyp) :
    ∀ s : PronicRawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False := by
  intro s hy ht
  obtain ⟨k, ℓ, hk, hℓ, _hy, hpm⟩ := hB.to_seq s hy ht
  obtain ⟨hne1, hne2⟩ := h2_pronic_complete_all_k hBHV hk hℓ
  rcases hpm with h | h
  · exact hne1 h
  · exact hne2 h

#print axioms pronic_large_t_of_matveev
#print axioms pronic_large_t_of_bhv

end Lane124Pronic
