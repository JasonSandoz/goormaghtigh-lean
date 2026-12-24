import Mathlib.Tactic.NormNum.Parity
import drafts.lane125_8_pronic
import drafts.lane127_8_pronic

/-!
# Lane128_8 — pronic seq-bridge decomposition (closes nothing)

Composes lane125_8 (witnesses, `PronicSeqBridgeHyp`, `Zone3Hyp`,
repunit conversion) and lane127_8 (general-k collapse closed forms,
k-split orientation consumer), both on-ref at head 1f052bc.
Lean-UNCHECKED (no local Lean this lane); mirror
`drafts/lane128_8_pronic.py` EXIT:0 verifies every arithmetic /
collapse identity for all 19 pronic bases exactly, the t=1
orientation model, pattern census, and name existence by grep.
Dispatch after commit (exact command in the .md); acceptance
slot RESULT+EXIT:0 and standard axioms only.

What is proved here (modulo that slot check):
* `rawsol_quad`: RawSol equation ⇒ quad form (the conversion
  design §1 listed as owed; one `linear_combination`).
* `collapse_pm_of_orientation`: collapse core ⇒ `(Ψ·Φ^ℓ).y = ±1`
  for ANY γ with γ.y = ±1 satisfying norm/R/orientation inputs —
  this is the actual seq-bridge content, before the kill.
* Both k-split orientations kill: pos-on-k/neg-on-(k+1) (lane127)
  AND conjugate neg-on-k/pos-on-(k+1) (new here, via γ ↦ conj γ).
* `seq_of_pm`: `(Ψ·Φ^ℓ).y = ±1` ⇒ `pronicSeq = ±1` in the exact
  `PronicSeqBridgeHyp` M-form, via checked
  `quadElt_pow_eq_pronicSeq`.
* Aligned orientations (both signs) are impossible
  (`aligned_false`, checked `h2_aligned_impossible_core`).
* Zone decomposition: `Zone3SliceHyp` is EQUIVALENT to the
  `closed_small_t` field shape (so it would be circular as a
  supplier — audit, not progress); the real label stays the
  all-y `Zone3Hyp`. Pronic19 (≤1980) is disjoint from the
  Zone-3 slice (y > 2000).

Irreducible remainder, isolated as named hypotheses:
* `PronicOrientationDispatchHyp` (odd t): orientation is k-split
  or conjugate k-split. Intended proof = per-prime-power
  dichotomy + CRT combination + mixed-pattern kills
  (96 mixed patterns, 48 up to conjugation; aligned patterns
  still need the CRT-combination lemma, impossibility core is
  checked). Conclusion is pure divisibility, not False and not
  `pronicSeq = ±1`, so it is not the field restated.
* `PronicEvenTHyp`: even-t pronic19 at t ≥ 2521 impossible.
  This is a genuine gap in the lane125/127 route: the field
  quantifies over ALL t ≥ 2521, collapse needs t = 2ℓ+1, and
  only the 6 bases y ≡ 2 (mod 3) force Odd t
  (`odd_t_of_pronic19_mod3`, checked free kill); 13 bases
  y ≡ 0 (mod 3) do not. Restating the field to the use-site
  shape t % 2520 = 1 removes this label entirely
  (`pronic_restated_of_dispatch`, dispatch label only).

Label accounting: before = 1 (`PronicSeqBridgeHyp`, conclusion
seq = ±1, all t ≥ 2521). After = dispatch (odd t, divisibility
conclusion) + even-t, or dispatch alone for the restated field.
`pronic_large_t` remains LABELLED/undischarged, supplier_wired=0,
fields=6, closes=0. No BHV, no Matveev. No sorry/native_decide.
-/

namespace Lane1288Pronic

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB
open GoormaghtighH2PronicUniversal
open GoormaghtighH2Free
open Lane1258Pronic
open Lane1278Pronic

/-- RawSol equation ⇒ quad form. -/
theorem rawsol_quad (s : PronicRawSol) :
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

/-- Quad form at a pronic base, odd t, nat-cast form (the form
`norm_gammaElt_h2` / collapse core take). -/
theorem rawsol_quad_pronic {s : PronicRawSol} {k ℓ : ℕ}
    (hy : s.y = k * (k + 1)) (ht : s.t = 2 * ℓ + 1) :
    (((k * (k + 1) : ℕ) : ℤ) - 1) * (2 * (s.x : ℤ) + 1) ^ 2
        + (3 * ((k * (k + 1) : ℕ) : ℤ) + 1)
      = 4 * ((k * (k + 1) : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1)) := by
  have h := rawsol_quad s
  rw [hy, ht] at h
  exact h

/-- Collapse ⇒ `(Ψ·Φ^ℓ).y = ±1`, for any γ with γ.y = ±1.
This is the seq-bridge content proper: orientation inputs in,
sequence value out, no kill yet. All other collapse inputs are
lane127_8 closed forms. -/
theorem collapse_pm_of_orientation {k ℓ : ℕ} (hk : 2 ≤ k)
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf (k * (k + 1))) (sOf (k * (k + 1))) γ
      = (((k * (k + 1) : ℕ) : ℤ) - 1)
        * ((k * (k + 1) : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1)))
    (hR : ((k * (k + 1) : ℕ) : ℤ) - 1
      ∣ phi ((k * (k + 1) / 2 : ℕ) : ℤ) γ)
    {CA0 CB0 : ℤ}
    (hCA0_poly : (k : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ polyA (k * (k + 1)) CA0)
    (hCA0_congr : (k : ℤ) ∣ CA0 - root0 (k * (k + 1)))
    (hCB0_poly : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ polyA (k * (k + 1)) CB0)
    (hCB0_congr : ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1)))
    (hA : (k : ℤ) ^ (2 * (2 * ℓ + 1)) ∣ phi CA0 γ)
    (hB : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi (conjRoot (k * (k + 1)) CB0) γ) :
    (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = 1
      ∨ (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = -1 := by
  have hy3 : 3 ≤ k * (k + 1) := by
    have h : 2 * 3 ≤ k * (k + 1) := Nat.mul_le_mul hk (by omega)
    omega
  have hcop : Nat.Coprime k (k + 1) := by
    obtain ⟨a, ha⟩ := Nat.gcd_dvd_left k (k + 1)
    obtain ⟨b, hb⟩ := Nat.gcd_dvd_right k (k + 1)
    have hg : (Nat.gcd k (k + 1) : ℤ) ∣ 1 := by
      refine ⟨(b : ℤ) - (a : ℤ), ?_⟩
      have ha' : (k : ℤ) = (Nat.gcd k (k + 1) : ℤ) * (a : ℤ) := by
        exact_mod_cast ha
      have hb' : ((k + 1 : ℕ) : ℤ)
          = (Nat.gcd k (k + 1) : ℤ) * (b : ℤ) := by
        exact_mod_cast hb
      push_cast at hb'
      linear_combination hb' - ha'
    exact Nat.eq_one_of_dvd_one (Int.natCast_dvd_natCast.mp hg)
  obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core
    (y := k * (k + 1)) (t := 2 * ℓ + 1) (A := k) (B := k + 1)
    (m := 1) (ℓ := ℓ)
    hy3 (Nat.even_mul_succ_self k) rfl hcop (by omega) (by ring)
    (γ := γ) (η0 := pronicEta0 k)
    (ψ0 := pronicPsi0 k) (Ψ := pronicPsi k) (Φ := pronicPhi k)
    (CA0 := CA0) (CB0 := CB0) (C4m := pronicC4 k) (C8m := pronicC8 k)
    hN hR hCA0_poly hCA0_congr
    hCB0_poly hCB0_congr hA hB
    ⟨(k : ℤ) * ((k : ℤ) + 1), by rw [polyA_pronicC4]; ring⟩
    ⟨-((k : ℤ) + (k : ℤ) ^ 2), by dsimp only [pronicC4]; ring⟩
    (norm_pronicEta0 k)
    ⟨1, by rw [phi_half_pronicEta0]; push_cast; ring⟩
    ⟨1, by rw [phi_pronicC4_eta0]; ring⟩
    ⟨(k : ℤ) ^ 6 + 2 * (k : ℤ) ^ 4 + 3 * (k : ℤ) ^ 2 + (k : ℤ) + 1,
      by rw [polyA_pronicC8]⟩
    ⟨-((k : ℤ) + (k : ℤ) ^ 2 + (k : ℤ) ^ 4 + (k : ℤ) ^ 6),
      by dsimp only [pronicC8]; ring⟩
    (norm_pronicPsi0 k)
    ⟨-(k : ℤ), by rw [phi_pronicC8_psi0]; ring⟩
    (smul_pronicPsi_eq k) (smul_pronicPhi_eq k)
  have hunit : ζ = ⟨1, 0⟩ ∨ ζ = ⟨-1, 0⟩ := units hy3 ζ hζN
  rcases hunit with rfl | rfl
  · rw [QuadElt.mul_one_left] at hγ_eq
    have hy := congrArg QuadElt.y hγ_eq
    rcases hγy with h1 | h1 <;> rw [h1] at hy <;> omega
  · rw [QuadElt.mul_neg_one_left] at hγ_eq
    have hy := congrArg QuadElt.y hγ_eq
    dsimp only [QuadElt.neg] at hy
    rcases hγy with h1 | h1 <;> rw [h1] at hy <;> omega

/-- k-split orientation (pos on k, neg on k+1) ⇒ `(Ψ·Φ^ℓ).y = ±1`.
Hensel roots supplied internally. -/
theorem pm_of_ksplit {s : PronicRawSol} {k ℓ : ℕ} (hk : 2 ≤ k)
    (hy : s.y = k * (k + 1)) (ht : s.t = 2 * ℓ + 1)
    (hA : ∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CA0 (gammaElt (k * (k + 1)) s.x))
    (hB : ∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CB0)
            (gammaElt (k * (k + 1)) s.x)) :
    (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = 1
      ∨ (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = -1 := by
  obtain ⟨CA0, hCAp, hCAc⟩ := hensel_lift (a := k * (k + 1)) (d := k)
    ⟨k + 1, rfl⟩ (2 * (2 * ℓ + 1))
  obtain ⟨CB0, hCBp, hCBc⟩ := hensel_lift (a := k * (k + 1))
    (d := k + 1) ⟨k, by ring⟩ (2 * (2 * ℓ + 1))
  have hN := norm_gammaElt_h2 (y := k * (k + 1)) (x := s.x)
    (t := 2 * ℓ + 1) (rawsol_quad_pronic hy ht)
  exact collapse_pm_of_orientation hk (Or.inl (gammaElt_y _ _)) hN
    dvd_phi_half_gammaElt_pronic hCAp hCAc hCBp hCBc
    (hA CA0 hCAp hCAc) (hB CB0 hCBp hCBc)

/-- hR input for the conjugate γ. -/
theorem dvd_phi_half_conj_gamma {k x : ℕ} :
    ((k * (k + 1) : ℕ) : ℤ) - 1
      ∣ phi ((k * (k + 1) / 2 : ℕ) : ℤ)
          (QuadElt.conj (rOf (k * (k + 1))) (gammaElt (k * (k + 1)) x)) := by
  obtain ⟨w, hw⟩ := dvd_phi_half_gammaElt_pronic (k := k) (x := x)
  have hhalf := two_mul_half_pronic k
  have hphi : phi ((k * (k + 1) / 2 : ℕ) : ℤ)
        (QuadElt.conj (rOf (k * (k + 1))) (gammaElt (k * (k + 1)) x))
      = phi ((k * (k + 1) / 2 : ℕ) : ℤ) (gammaElt (k * (k + 1)) x)
        + (1 - ((k * (k + 1) : ℕ) : ℤ)) := by
    dsimp only [phi, QuadElt.conj]
    rw [gammaElt_y, rOf_pronic]
    push_cast
    push_cast at hhalf
    linear_combination -hhalf
  rw [hphi]
  exact ⟨w - 1, by linear_combination hw⟩

/-- Conjugate k-split orientation (neg on k, pos on k+1) ⇒
`(Ψ·Φ^ℓ).y = ±1`, via γ ↦ conj γ. New in this lane; lane127_8
covered only the pos/neg split. -/
theorem pm_of_conj_ksplit {s : PronicRawSol} {k ℓ : ℕ} (hk : 2 ≤ k)
    (hy : s.y = k * (k + 1)) (ht : s.t = 2 * ℓ + 1)
    (hA : ∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CA0)
            (gammaElt (k * (k + 1)) s.x))
    (hB : ∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CB0 (gammaElt (k * (k + 1)) s.x)) :
    (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = 1
      ∨ (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = -1 := by
  obtain ⟨CA0, hCAp, hCAc⟩ := hensel_lift (a := k * (k + 1)) (d := k)
    ⟨k + 1, rfl⟩ (2 * (2 * ℓ + 1))
  obtain ⟨CB0, hCBp, hCBc⟩ := hensel_lift (a := k * (k + 1))
    (d := k + 1) ⟨k, by ring⟩ (2 * (2 * ℓ + 1))
  have hN0 := norm_gammaElt_h2 (y := k * (k + 1)) (x := s.x)
    (t := 2 * ℓ + 1) (rawsol_quad_pronic hy ht)
  have hN : QuadElt.norm (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (QuadElt.conj (rOf (k * (k + 1))) (gammaElt (k * (k + 1)) s.x))
      = (((k * (k + 1) : ℕ) : ℤ) - 1)
        * ((k * (k + 1) : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1)) := by
    rw [QuadElt.norm_conj]; exact hN0
  have hγy : (QuadElt.conj (rOf (k * (k + 1)))
      (gammaElt (k * (k + 1)) s.x)).y = -1 := by
    dsimp only [QuadElt.conj]; rw [gammaElt_y]
  have hA' : (k : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi CA0 (QuadElt.conj (rOf (k * (k + 1)))
          (gammaElt (k * (k + 1)) s.x)) := by
    have h := hA CA0 hCAp hCAc
    rw [phi_conj]
    exact h
  have hB' : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi (conjRoot (k * (k + 1)) CB0)
          (QuadElt.conj (rOf (k * (k + 1)))
            (gammaElt (k * (k + 1)) s.x)) := by
    have h := hB CB0 hCBp hCBc
    rw [phi_conj]
    have hroot : rOf (k * (k + 1)) - conjRoot (k * (k + 1)) CB0 = CB0 := by
      dsimp only [conjRoot]; ring
    rw [hroot]; exact h
  exact collapse_pm_of_orientation hk (Or.inr hγy) hN
    dvd_phi_half_conj_gamma hCAp hCAc hCBp hCBc hA' hB'

/-- `(Ψ·Φ^ℓ).y = ±1` ⇒ `pronicSeq = ±1` in the exact
`PronicSeqBridgeHyp` M-form. -/
theorem seq_of_pm {k ℓ : ℕ}
    (hpm : (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = 1
      ∨ (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = -1) :
    pronicSeq ((k : ℤ) * ((k : ℤ) + 1))
        ((4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1)
          * (((k : ℤ) * ((k : ℤ) + 1)) - 1)) ℓ = 1
      ∨ pronicSeq ((k : ℤ) * ((k : ℤ) + 1))
        ((4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1)
          * (((k : ℤ) * ((k : ℤ) + 1)) - 1)) ℓ = -1 := by
  have hseq := quadElt_pow_eq_pronicSeq
    (s := sOf (k * (k + 1))) (y := (k : ℤ) * ((k : ℤ) + 1))
    (M := (2 * (k : ℤ) + 1) ^ 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1))
    (Ψ := pronicPsi k) (Φ := pronicPhi k)
    (pronicPsi_y k) (mul_pronicPsi_phi_y k) (trace_pronicPhi k)
    (norm_pronicPhi_form k) ℓ
  rw [rOf_pronic, hseq] at hpm
  have hM : (4 * ((k : ℤ) * ((k : ℤ) + 1)) + 1)
        * (((k : ℤ) * ((k : ℤ) + 1)) - 1)
      = (2 * (k : ℤ) + 1) ^ 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1) := by
    ring
  rw [hM]
  exact hpm

/-- `(Ψ·Φ^ℓ).y = ±1` + non-Wieferich witness ⇒ False. -/
theorem false_of_pm {k ℓ p : ℕ} (hk : 2 ≤ k) (hp : Nat.Prime p)
    (hpdvd : p ∣ 2 * k + 1) (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1)
    (hℓ : 1 ≤ ℓ)
    (hpm : (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = 1
      ∨ (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = -1) : False := by
  rw [rOf_pronic] at hpm
  have hne := h2_pronic_quadElt_non_wieferich hk hp hpdvd hnw hℓ
    (Ψ := pronicPsi k) (Φ := pronicPhi k) (s := sOf (k * (k + 1)))
    (pronicPsi_y k) (mul_pronicPsi_phi_y k) (trace_pronicPhi k)
    (norm_pronicPhi_form k)
  rcases hpm with h1 | hm1
  · exact hne.1 h1
  · exact hne.2 hm1

/-- Aligned orientations, both signs, are impossible. The
remaining dispatch work is CRT-combining prime-power orientations
into this y-level form (aligned case) and killing mixed patterns;
the impossibility core itself is checked. -/
theorem aligned_false {y x t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : ((y : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (y : ℤ) + 1)
        = 4 * (y : ℤ) ^ (2 * t))
    {C : ℤ} (hpoly : (y : ℤ) ^ (2 * t) ∣ polyA y C)
    (hcongr : (y : ℤ) ∣ C - root0 y)
    (hphi : (y : ℤ) ^ (2 * t) ∣ phi C (gammaElt y x)
      ∨ (y : ℤ) ^ (2 * t) ∣ phi (conjRoot y C) (gammaElt y x)) :
    False := by
  rcases hphi with hpos | hneg
  · exact h2_aligned_impossible_core hy ht hsol
      (norm_gammaElt_h2 hsol) hpoly hcongr hpos
  · have hN : QuadElt.norm (rOf y) (sOf y)
        (QuadElt.conj (rOf y) (gammaElt y x))
        = ((y : ℤ) - 1) * (y : ℤ) ^ (2 * t) := by
      rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol
    have hphi' : (y : ℤ) ^ (2 * t)
        ∣ phi C (QuadElt.conj (rOf y) (gammaElt y x)) := by
      rw [phi_conj]; exact hneg
    exact h2_aligned_impossible_core hy ht hsol hN hpoly hcongr hphi'

/-- LABELLED irreducible remainder (odd t): orientation dispatch.
Conclusion is pure divisibility (k-split or conjugate k-split),
NOT False and NOT `pronicSeq = ±1`. Intended proof: prime-power
dichotomy (`h2_gamma_split_at_prime`, checked) + CRT combination
+ mixed-pattern kills (96 patterns, 48 up to conjugation;
r=2 bases 72/272/992 have no mixed patterns). NOT discharged. -/
structure PronicOrientationDispatchHyp : Prop where
  dispatch : ∀ (s : PronicRawSol) (k ℓ : ℕ),
    s.y = k * (k + 1) → s.y ∈ pronic19 → s.t = 2 * ℓ + 1 → 1 ≤ ℓ →
    ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CA0 (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CB0)
            (gammaElt (k * (k + 1)) s.x)))
    ∨ ((∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CA0)
            (gammaElt (k * (k + 1)) s.x))
    ∧ (∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CB0 (gammaElt (k * (k + 1)) s.x)))

/-- LABELLED even-t remainder: the field quantifies over all
t ≥ 2521 but collapse needs t odd; only y ≡ 2 (mod 3) bases
(272, 380, 812, 992, 1640, 1892) force Odd t. The 13 bases
y ≡ 0 (mod 3) are the content here. Restating the field to
t % 2520 = 1 deletes this label. NOT discharged. -/
structure PronicEvenTHyp : Prop where
  even_false : ∀ s : PronicRawSol, s.y ∈ pronic19 → 2521 ≤ s.t →
    Even s.t → False

/-- Odd-t pronic kill from dispatch label only. -/
theorem pronic_odd_false_of_dispatch
    (hD : PronicOrientationDispatchHyp) (s : PronicRawSol)
    (hy : s.y ∈ pronic19) {ℓ : ℕ} (ht : s.t = 2 * ℓ + 1)
    (hℓ : 1 ≤ ℓ) : False := by
  obtain ⟨k, p, hk, hyk, hp, hpdvd, hnw⟩ := pronic19_witness hy
  rcases hD.dispatch s k ℓ hyk hy ht hℓ with ⟨hA, hB⟩ | ⟨hA, hB⟩
  · exact false_of_pm hk hp hpdvd hnw hℓ (pm_of_ksplit hk hyk ht hA hB)
  · exact false_of_pm hk hp hpdvd hnw hℓ
      (pm_of_conj_ksplit hk hyk ht hA hB)

/-- Restated field (use-site shape t % 2520 = 1) from dispatch
label ONLY — no even-t label, no seq label, no BHV/Matveev. -/
theorem pronic_restated_of_dispatch
    (hD : PronicOrientationDispatchHyp) :
    ∀ s : PronicRawSol, s.y ∈ pronic19 → s.t % 2520 = 1 → False := by
  intro s hy hmod
  have ht3 := s.ht
  obtain ⟨ℓ, hℓ_eq⟩ : ∃ ℓ, s.t = 2 * ℓ + 1 := ⟨(s.t - 1) / 2, by omega⟩
  exact pronic_odd_false_of_dispatch hD s hy hℓ_eq (by omega)

/-- Original `pronic_large_t` field shape from dispatch + even-t
labels. -/
theorem pronic_large_t_of_dispatch_even
    (hD : PronicOrientationDispatchHyp) (hE : PronicEvenTHyp) :
    ∀ s : PronicRawSol, s.y ∈ pronic19 → 2521 ≤ s.t → False := by
  intro s hy ht
  rcases Nat.even_or_odd s.t with heven | hodd
  · exact hE.even_false s hy ht heven
  · obtain ⟨ℓ, hℓ_eq⟩ := hodd
    exact pronic_odd_false_of_dispatch hD s hy hℓ_eq (by omega)

/-- Lane125 seq-bridge label from dispatch + even-t. Odd case is
genuine collapse ⇒ seq (not False-elimination); even case is
False-elimination from the even-t label, as labelled. -/
theorem seq_bridge_of_dispatch_even
    (hD : PronicOrientationDispatchHyp) (hE : PronicEvenTHyp) :
    PronicSeqBridgeHyp := by
  refine ⟨fun s k hyk hy ht => ?_⟩
  rcases Nat.even_or_odd s.t with heven | hodd
  · exact (hE.even_false s hy ht heven).elim
  · obtain ⟨ℓ, hℓ_eq⟩ := hodd
    have hℓ : 1 ≤ ℓ := by omega
    obtain ⟨k', p, hk, hyk', hp, hpdvd, hnw⟩ := pronic19_witness hy
    -- dispatch at the given k; 2 ≤ k from s.y ≥ 6 (witness k')
    have hk2 : 2 ≤ k := by
      by_contra hlt
      have h1 : k * (k + 1) ≤ 1 * 2 :=
        Nat.mul_le_mul (show k ≤ 1 by omega) (show k + 1 ≤ 2 by omega)
      have h2 : 6 ≤ k' * (k' + 1) :=
        Nat.mul_le_mul hk (show 3 ≤ k' + 1 by omega)
      omega
    refine ⟨ℓ, hℓ, ?_⟩
    rcases hD.dispatch s k ℓ hyk hy hℓ_eq hℓ with ⟨hA, hB⟩ | ⟨hA, hB⟩
    · exact seq_of_pm (pm_of_ksplit hk2 hyk hℓ_eq hA hB)
    · exact seq_of_pm (pm_of_conj_ksplit hk2 hyk hℓ_eq hA hB)

/-- y ≡ 2 (mod 3) bases force Odd t (checked free kill); these
6 bases need no even-t label. -/
theorem odd_t_of_pronic19_mod3 (s : PronicRawSol) (h : s.y % 3 = 2) :
    Odd s.t :=
  h2_odd_t_of_mod_three_eq_two s.hy h (rawsol_repunit s)

/-- Boundary model (t=1, x=k=8, y=72): dispatch conclusion shape
is inhabited — k-split orientation divisibilities hold at the
trivial solution. RawSol requires t ≥ 3, so this is NOT a model
of the dispatch antecedent; it shows the conclusion is not
vacuously false / mis-signed. Mirror-verified for all 19 bases. -/
theorem orientation_t1_example :
    (8 : ℤ) ^ 2 ∣ phi 37 (gammaElt 72 8)
      ∧ (9 : ℤ) ^ 2 ∣ phi (conjRoot 72 37) (gammaElt 72 8)
      ∧ (8 : ℤ) ^ 2 ∣ polyA 72 37
      ∧ (9 : ℤ) ^ 2 ∣ polyA 72 37 := by
  have hg : gammaElt 72 8 = ⟨603, 1⟩ := by
    unfold gammaElt
    rw [if_pos ⟨36, rfl⟩]
    norm_num
  rw [hg]
  norm_num [phi, conjRoot, polyA, sOf, rOf]

/-- Seq conclusion at ℓ=0 is inhabited (Ψ.y=1); the ℓ ≥ 1
quantifier in the seq label is load-bearing. -/
theorem seq_zero (y M : ℤ) : pronicSeq y M 0 = 1 := rfl

/-! ## Zone decomposition -/

/-- Slice form of Zone-3. AUDIT ONLY: equivalent to the
`closed_small_t` field shape (next theorem), so naming this as
a supplier would be circular. The real label is all-y
`Zone3Hyp` (lane125_8), which is strictly stronger. -/
structure Zone3SliceHyp : Prop where
  t3 : ∀ s : PronicRawSol, 2000 < s.y → 4 ∣ s.y → s.t = 3 → False
  t4 : ∀ s : PronicRawSol, 2000 < s.y → 4 ∣ s.y → s.t = 4 → False
  t5 : ∀ s : PronicRawSol, 2000 < s.y → 4 ∣ s.y → s.t = 5 → False

theorem zone3_slice_equiv :
    (∀ s : PronicRawSol, 2000 < s.y → 4 ∣ s.y → s.t ≤ 5 → False)
      ↔ Zone3SliceHyp := by
  constructor
  · intro h
    exact ⟨fun s hy h4 ht => h s hy h4 (by omega),
      fun s hy h4 ht => h s hy h4 (by omega),
      fun s hy h4 ht => h s hy h4 (by omega)⟩
  · intro h s hy h4 ht5
    have ht3 := s.ht
    have hcases : s.t = 3 ∨ s.t = 4 ∨ s.t = 5 := by omega
    rcases hcases with h3 | h4' | h5
    · exact h.t3 s hy h4 h3
    · exact h.t4 s hy h4 h4'
    · exact h.t5 s hy h4 h5

/-- All-y Zone3Hyp ⇒ slice (via lane125_8); converse is the
circular direction and is NOT claimed. -/
theorem zone3_slice_of_zone3 (hZ : Zone3Hyp) : Zone3SliceHyp :=
  zone3_slice_equiv.mp (closed_small_t_of_zone3 hZ)

/-- Pronic19 is disjoint from the Zone-3 slice y > 2000. -/
theorem pronic19_le_1980 {y : ℕ} (hy : y ∈ pronic19) : y ≤ 1980 := by
  simp only [pronic19, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hy
  rcases hy with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl |
    rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> omega

#print axioms rawsol_quad
#print axioms collapse_pm_of_orientation
#print axioms pm_of_ksplit
#print axioms pm_of_conj_ksplit
#print axioms seq_of_pm
#print axioms aligned_false
#print axioms pronic_restated_of_dispatch
#print axioms pronic_large_t_of_dispatch_even
#print axioms seq_bridge_of_dispatch_even
#print axioms zone3_slice_equiv

end Lane1288Pronic
