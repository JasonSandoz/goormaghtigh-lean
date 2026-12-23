import h2_pronic_universal
import h2_trackB_engine

/-!
# Lane127-8 — pronic general-k collapse data + orientation consumer

Head 8ff14b7. Lean-UNCHECKED shard (no local Lean, no dispatch this
lane; mirror `drafts/lane127_8_pronic.py` EXIT:0 verifies every
identity, parity witness and `linear_combination` coefficient
symbolically, and name-checks every repo/Mathlib name by grep).
Dispatch after commit (exact command in the .md); acceptance
slot RESULT+EXIT:0 and standard axioms only.

What this buys (design `drafts/pronic_bridge_design.md` §1, whose
pos-side phi pinning was a guess): closed forms for ALL general-k
collapse inputs at A=k, B=k+1, m=1 —
  phi(C4, eta0) = k^4 exactly,  C4 = root0 y - k^2 - k^3,
  polyA y C4 = k^5 (k+1);
  phi(C8, psi0) = -k^9 exactly, C8 = root0 y - k^2 - k^3 - k^5 - k^7,
  polyA y C8 = k^8 (k^6 + 2k^4 + 3k^2 + k + 1);
  phi(y/2, eta0) = y - 1 exactly (hEta0_R with equality);
  norms, Psi/Phi kill data, eta0*alpha = k^2 Psi,
  psi0*alpha^2 = k^4 Phi.
Consumer `pronic_no_sol_of_orientation`: k-split orientation inputs
(hA/hB) + quad solution at t = 2l+1 + non-Wieferich p | 2k+1
=> False, via checked `h2_ruleB_collapse_core` + `units` +
checked `h2_pronic_quadElt_non_wieferich`. No BHV, no Matveev.

CONDITIONAL HONESTY: this discharges NO BridgeInputs field.
`pronic_large_t` remains LABELLED/undischarged: the orientation
dispatch (aligned + mixed prime-power patterns, ~48 per-base
certificates in design §2; r=2 bases 72/272/992 need aligned only)
is still OWED, and this shard is Lean-unchecked until dispatched.
BHV route is fallback only: `BHVOddLehmerHyp` is repaired
(Q != 0, checked on-ref lane126 GHA 51188284797) but OPEN-PUBLISHED
(unformalized BHV 2001 Thm 1.4); Matveev route likewise LABELLED.
-/

namespace Lane1278Pronic

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB
open GoormaghtighH2PronicUniversal
def pronicPsi (k : ℕ) : QuadElt := ⟨(2 * (k : ℤ) ^ 3 + 3 * (k : ℤ) ^ 2 - (k : ℤ) - 2) / 2, 1⟩
def pronicPhi (k : ℕ) : QuadElt := ⟨(-(2 * (k : ℤ) ^ 4 + 4 * (k : ℤ) ^ 3 - (k : ℤ) ^ 2 - 5 * (k : ℤ) - 2)) / 2, -(2 * (k : ℤ) + 1)⟩
def pronicEta0 (k : ℕ) : QuadElt := ⟨((k : ℤ) ^ 3 + 2 * (k : ℤ) ^ 2 + (k : ℤ) - 2) / 2, 1 - (k : ℤ)⟩
def pronicPsi0 (k : ℕ) : QuadElt := ⟨((k : ℤ) ^ 4 - 3 * (k : ℤ) ^ 3 - 3 * (k : ℤ) ^ 2 + (k : ℤ) + 2) / 2, (k : ℤ) ^ 2 - 1⟩
def pronicC4 (k : ℕ) : ℤ :=
  root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3

def pronicC8 (k : ℕ) : ℤ :=
  root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5
    - (k : ℤ) ^ 7

theorem two_mul_pronicPsi_x (k : ℕ) : 2 * (pronicPsi k).x = 2 * (k : ℤ) ^ 3 + 3 * (k : ℤ) ^ 2 - (k : ℤ) - 2 := by
  have hdvd : (2 : ℤ) ∣ (2 * (k : ℤ) ^ 3 + 3 * (k : ℤ) ^ 2 - (k : ℤ) - 2) := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨8*(m : ℤ)^3 + 6*(m : ℤ)^2 - (m : ℤ) - 1, by push_cast; ring⟩
    · exact ⟨8*(m : ℤ)^3 + 18*(m : ℤ)^2 + 11*(m : ℤ) + 1, by push_cast; ring⟩
  dsimp only [pronicPsi]
  exact Int.mul_ediv_cancel' hdvd

theorem pronicPsi_y (k : ℕ) : (pronicPsi k).y = 1 := rfl

theorem two_mul_pronicPhi_x (k : ℕ) : 2 * (pronicPhi k).x = -(2 * (k : ℤ) ^ 4 + 4 * (k : ℤ) ^ 3 - (k : ℤ) ^ 2 - 5 * (k : ℤ) - 2) := by
  have hdvd : (2 : ℤ) ∣ (-(2 * (k : ℤ) ^ 4 + 4 * (k : ℤ) ^ 3 - (k : ℤ) ^ 2 - 5 * (k : ℤ) - 2)) := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨-16*(m : ℤ)^4 - 16*(m : ℤ)^3 + 2*(m : ℤ)^2 + 5*(m : ℤ) + 1, by push_cast; ring⟩
    · exact ⟨-16*(m : ℤ)^4 - 48*(m : ℤ)^3 - 46*(m : ℤ)^2 - 13*(m : ℤ) + 1, by push_cast; ring⟩
  dsimp only [pronicPhi]
  exact Int.mul_ediv_cancel' hdvd

theorem pronicPhi_y (k : ℕ) : (pronicPhi k).y = -(2 * (k : ℤ) + 1) := rfl

theorem two_mul_pronicEta0_x (k : ℕ) : 2 * (pronicEta0 k).x = (k : ℤ) ^ 3 + 2 * (k : ℤ) ^ 2 + (k : ℤ) - 2 := by
  have hdvd : (2 : ℤ) ∣ ((k : ℤ) ^ 3 + 2 * (k : ℤ) ^ 2 + (k : ℤ) - 2) := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨4*(m : ℤ)^3 + 4*(m : ℤ)^2 + (m : ℤ) - 1, by push_cast; ring⟩
    · exact ⟨4*(m : ℤ)^3 + 10*(m : ℤ)^2 + 8*(m : ℤ) + 1, by push_cast; ring⟩
  dsimp only [pronicEta0]
  exact Int.mul_ediv_cancel' hdvd

theorem pronicEta0_y (k : ℕ) : (pronicEta0 k).y = 1 - (k : ℤ) := rfl

theorem two_mul_pronicPsi0_x (k : ℕ) : 2 * (pronicPsi0 k).x = (k : ℤ) ^ 4 - 3 * (k : ℤ) ^ 3 - 3 * (k : ℤ) ^ 2 + (k : ℤ) + 2 := by
  have hdvd : (2 : ℤ) ∣ ((k : ℤ) ^ 4 - 3 * (k : ℤ) ^ 3 - 3 * (k : ℤ) ^ 2 + (k : ℤ) + 2) := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨8*(m : ℤ)^4 - 12*(m : ℤ)^3 - 6*(m : ℤ)^2 + (m : ℤ) + 1, by push_cast; ring⟩
    · exact ⟨8*(m : ℤ)^4 + 4*(m : ℤ)^3 - 12*(m : ℤ)^2 - 10*(m : ℤ) - 1, by push_cast; ring⟩
  dsimp only [pronicPsi0]
  exact Int.mul_ediv_cancel' hdvd

theorem pronicPsi0_y (k : ℕ) : (pronicPsi0 k).y = (k : ℤ) ^ 2 - 1 := rfl

theorem rOf_pronic (k : ℕ) : rOf (k * (k + 1)) = 1 := by
  simp [rOf, Nat.even_mul_succ_self k]

theorem four_mul_sOf_pronic (k : ℕ) :
    4 * sOf (k * (k + 1))
      = ((k : ℤ) * ((k : ℤ) + 1)) * (3 * ((k : ℤ) * ((k : ℤ) + 1)) - 2) := by
  have heven : Even (k * (k + 1)) := Nat.even_mul_succ_self k
  have hdvd : (4 : ℤ) ∣ ((k * (k + 1) : ℕ) : ℤ)
      * (3 * ((k * (k + 1) : ℕ) : ℤ) - 2) := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨12*(m : ℤ)^4 + 12*(m : ℤ)^3 + (m : ℤ)^2 - (m : ℤ), by push_cast; ring⟩
    · exact ⟨12*(m : ℤ)^4 + 36*(m : ℤ)^3 + 37*(m : ℤ)^2 + 15*(m : ℤ) + 2, by push_cast; ring⟩
  have h := Int.mul_ediv_cancel' hdvd
  simp only [sOf, if_pos heven]
  push_cast at h ⊢
  exact h

theorem two_mul_root0_pronic (k : ℕ) :
    2 * root0 (k * (k + 1)) = ((k : ℤ) * ((k : ℤ) + 1)) + 2 := by
  have heven : Even (k * (k + 1)) := Nat.even_mul_succ_self k
  have hdvd : (2 : ℤ) ∣ ((k * (k + 1) : ℕ) : ℤ) + 2 := by
    rcases Nat.even_or_odd k with ⟨m, rfl⟩ | ⟨m, rfl⟩
    · exact ⟨2*(m : ℤ)^2 + (m : ℤ) + 1, by push_cast; ring⟩
    · exact ⟨2*(m : ℤ)^2 + 3*(m : ℤ) + 2, by push_cast; ring⟩
  have h := Int.mul_ediv_cancel' hdvd
  simp only [root0, alphaBar, if_pos heven]
  push_cast at h ⊢
  exact h

theorem two_mul_half_pronic (k : ℕ) :
    2 * ((k * (k + 1) / 2 : ℕ) : ℤ) = ((k : ℤ) * ((k : ℤ) + 1)) := by
  obtain ⟨m, hm⟩ := Nat.even_mul_succ_self k
  have hdiv : k * (k + 1) / 2 = m := by omega
  rw [hdiv]
  have hmZ : ((k * (k + 1) : ℕ) : ℤ) = (m : ℤ) + (m : ℤ) := by
    rw [hm]; push_cast; ring
  push_cast at hmZ
  linarith

theorem alphaElt_pronic (k : ℕ) :
    alphaElt (k * (k + 1)) = ⟨root0 (k * (k + 1)) - 1, 1⟩ := by
  apply QuadElt.ext <;>
    dsimp only [alphaElt, QuadElt.conj, root0] <;>
    simp only [alphaBar_y, rOf_pronic] <;> ring

theorem norm_pronicEta0 (k : ℕ) :
    QuadElt.norm (rOf (k * (k + 1))) (sOf (k * (k + 1))) (pronicEta0 k)
      = (((k : ℤ) * ((k : ℤ) + 1)) - 1) * (k : ℤ) ^ 4 := by
  have hEtaX := two_mul_pronicEta0_x k
  have hsOf := four_mul_sOf_pronic k
  dsimp only [QuadElt.norm]
  rw [rOf_pronic, pronicEta0_y]
  have hscaled : (4 : ℤ) * ((pronicEta0 k).x ^ 2 + 1 * (pronicEta0 k).x * (1 - (k : ℤ)) + sOf (k * (k + 1)) * (1 - (k : ℤ)) ^ 2) = 4 * ((((k : ℤ) * ((k : ℤ) + 1)) - 1) * (k : ℤ) ^ 4) := by
    linear_combination (2*(pronicEta0 k).x + (k : ℤ)^3 + 2*(k : ℤ)^2 - (k : ℤ)) * hEtaX + ((k : ℤ)^2 - 2*(k : ℤ) + 1) * hsOf
  linarith

theorem norm_pronicPsi0 (k : ℕ) :
    QuadElt.norm (rOf (k * (k + 1))) (sOf (k * (k + 1))) (pronicPsi0 k)
      = (k : ℤ) ^ 8 := by
  have hPsi0X := two_mul_pronicPsi0_x k
  have hsOf := four_mul_sOf_pronic k
  dsimp only [QuadElt.norm]
  rw [rOf_pronic, pronicPsi0_y]
  have hscaled : (4 : ℤ) * ((pronicPsi0 k).x ^ 2 + 1 * (pronicPsi0 k).x * ((k : ℤ) ^ 2 - 1) + sOf (k * (k + 1)) * ((k : ℤ) ^ 2 - 1) ^ 2) = 4 * ((k : ℤ) ^ 8) := by
    linear_combination (2*(pronicPsi0 k).x + (k : ℤ)^4 - 3*(k : ℤ)^3 - (k : ℤ)^2 + (k : ℤ)) * hPsi0X + ((k : ℤ)^4 - 2*(k : ℤ)^2 + 1) * hsOf
  linarith

theorem mul_pronicPsi_phi_y (k : ℕ) :
    (QuadElt.mul 1 (sOf (k * (k + 1))) (pronicPsi k) (pronicPhi k)).y
      = ((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1) := by
  have hPsiX := two_mul_pronicPsi_x k
  have hPhiX := two_mul_pronicPhi_x k
  dsimp only [QuadElt.mul]
  rw [pronicPsi_y, pronicPhi_y]
  have hscaled : (2 : ℤ) * ((pronicPsi k).x * (-(2 * (k : ℤ) + 1)) + 1 * (pronicPhi k).x + 1 * 1 * (-(2 * (k : ℤ) + 1))) = 2 * (((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1)) := by
    linear_combination (-2*(k : ℤ) - 1) * hPsiX + (1) * hPhiX
  linarith

theorem trace_pronicPhi (k : ℕ) :
    2 * (pronicPhi k).x + (pronicPhi k).y
      = 2 * ((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1) := by
  have hPhiX := two_mul_pronicPhi_x k
  rw [pronicPhi_y]
  have hscaled : (1 : ℤ) * (2 * (pronicPhi k).x + (-(2 * (k : ℤ) + 1))) = 1 * (2 * ((k : ℤ) * ((k : ℤ) + 1)) ^ 2 - (2 * (k : ℤ) + 1) ^ 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1)) := by
    linear_combination (1) * hPhiX
  linarith

theorem norm_pronicPhi_form (k : ℕ) :
    (pronicPhi k).x ^ 2 + (pronicPhi k).x * (pronicPhi k).y
        + sOf (k * (k + 1)) * (pronicPhi k).y ^ 2 = ((k : ℤ) * ((k : ℤ) + 1)) ^ 4 := by
  have hPhiX := two_mul_pronicPhi_x k
  have hsOf := four_mul_sOf_pronic k
  rw [pronicPhi_y]
  have hscaled : (4 : ℤ) * ((pronicPhi k).x ^ 2 + (pronicPhi k).x * (-(2 * (k : ℤ) + 1)) + sOf (k * (k + 1)) * (-(2 * (k : ℤ) + 1)) ^ 2) = 4 * (((k : ℤ) * ((k : ℤ) + 1)) ^ 4) := by
    linear_combination (2*(pronicPhi k).x - 2*(k : ℤ)^4 - 4*(k : ℤ)^3 + (k : ℤ)^2 + (k : ℤ)) * hPhiX + (4*(k : ℤ)^2 + 4*(k : ℤ) + 1) * hsOf
  linarith

theorem phi_pronicC4_eta0 (k : ℕ) :
    phi (pronicC4 k) (pronicEta0 k) = (k : ℤ) ^ 4 := by
  have hEtaX := two_mul_pronicEta0_x k
  have hroot := two_mul_root0_pronic k
  dsimp only [phi, pronicC4]
  rw [pronicEta0_y]
  have hscaled : (2 : ℤ) * ((pronicEta0 k).x + (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3) * (1 - (k : ℤ))) = 2 * ((k : ℤ) ^ 4) := by
    linear_combination (1) * hEtaX + (1 - (k : ℤ)) * hroot
  linarith

theorem phi_pronicC8_psi0 (k : ℕ) :
    phi (pronicC8 k) (pronicPsi0 k) = -(k : ℤ) ^ 9 := by
  have hPsi0X := two_mul_pronicPsi0_x k
  have hroot := two_mul_root0_pronic k
  dsimp only [phi, pronicC8]
  rw [pronicPsi0_y]
  have hscaled : (2 : ℤ) * ((pronicPsi0 k).x + (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5 - (k : ℤ) ^ 7) * ((k : ℤ) ^ 2 - 1)) = 2 * (-(k : ℤ) ^ 9) := by
    linear_combination (1) * hPsi0X + ((k : ℤ)^2 - 1) * hroot
  linarith

theorem polyA_pronicC4 (k : ℕ) :
    polyA (k * (k + 1)) (pronicC4 k) = (k : ℤ) ^ 5 * ((k : ℤ) + 1) := by
  have hroot := two_mul_root0_pronic k
  have hsOf := four_mul_sOf_pronic k
  dsimp only [polyA, pronicC4]
  rw [rOf_pronic]
  have hscaled : (4 : ℤ) * ((root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3) ^ 2 - 1 * (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3) + sOf (k * (k + 1))) = 4 * ((k : ℤ) ^ 5 * ((k : ℤ) + 1)) := by
    linear_combination (2*root0 (k * (k + 1)) - 4*(k : ℤ)^3 - 3*(k : ℤ)^2 + (k : ℤ)) * hroot + (1) * hsOf
  linarith

theorem polyA_pronicC8 (k : ℕ) :
    polyA (k * (k + 1)) (pronicC8 k)
      = (k : ℤ) ^ 8 * ((k : ℤ) ^ 6 + 2 * (k : ℤ) ^ 4 + 3 * (k : ℤ) ^ 2 + (k : ℤ) + 1) := by
  have hroot := two_mul_root0_pronic k
  have hsOf := four_mul_sOf_pronic k
  dsimp only [polyA, pronicC8]
  rw [rOf_pronic]
  have hscaled : (4 : ℤ) * ((root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5 - (k : ℤ) ^ 7) ^ 2 - 1 * (root0 (k * (k + 1)) - (k : ℤ) ^ 2 - (k : ℤ) ^ 3 - (k : ℤ) ^ 5 - (k : ℤ) ^ 7) + sOf (k * (k + 1))) = 4 * ((k : ℤ) ^ 8 * ((k : ℤ) ^ 6 + 2 * (k : ℤ) ^ 4 + 3 * (k : ℤ) ^ 2 + (k : ℤ) + 1)) := by
    linear_combination (2*root0 (k * (k + 1)) - 4*(k : ℤ)^7 - 4*(k : ℤ)^5 - 4*(k : ℤ)^3 - 3*(k : ℤ)^2 + (k : ℤ)) * hroot + (1) * hsOf
  linarith

theorem phi_half_pronicEta0 (k : ℕ) :
    phi ((k * (k + 1) / 2 : ℕ) : ℤ) (pronicEta0 k) = ((k : ℤ) * ((k : ℤ) + 1)) - 1 := by
  have hEtaX := two_mul_pronicEta0_x k
  have hhalf := two_mul_half_pronic k
  dsimp only [phi]
  rw [pronicEta0_y]
  have hscaled : (2 : ℤ) * ((pronicEta0 k).x + ((k * (k + 1) / 2 : ℕ) : ℤ) * (1 - (k : ℤ))) = 2 * (((k : ℤ) * ((k : ℤ) + 1)) - 1) := by
    linear_combination (1) * hEtaX + (1 - (k : ℤ)) * hhalf
  linarith

theorem smul_pronicPsi_eq (k : ℕ) :
    QuadElt.smul ((k : ℤ) ^ 2) (pronicPsi k)
      = QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicEta0 k)
          (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
            (alphaElt (k * (k + 1))) 1) := by
  have hPsiX := two_mul_pronicPsi_x k
  have hEtaX := two_mul_pronicEta0_x k
  have hroot := two_mul_root0_pronic k
  have hsOf := four_mul_sOf_pronic k
  rw [rOf_pronic, alphaElt_pronic]
  apply QuadElt.ext
  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicEta0_y]
    have hscaled : (4 : ℤ) * ((k : ℤ) ^ 2 * (pronicPsi k).x) = 4 * ((pronicEta0 k).x * (root0 (k * (k + 1)) - 1) - sOf (k * (k + 1)) * (1 - (k : ℤ)) * 1) := by
      linear_combination (2*(k : ℤ)^2) * hPsiX + (2 - 2*root0 (k * (k + 1))) * hEtaX + (-(k : ℤ)^3 - 2*(k : ℤ)^2 - (k : ℤ) + 2) * hroot + (1 - (k : ℤ)) * hsOf
    linarith
  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicPsi_y, pronicEta0_y]
    have hscaled : (2 : ℤ) * ((k : ℤ) ^ 2 * 1) = 2 * ((pronicEta0 k).x * 1 + (1 - (k : ℤ)) * (root0 (k * (k + 1)) - 1) + 1 * (1 - (k : ℤ)) * 1) := by
      linear_combination (-1) * hEtaX + ((k : ℤ) - 1) * hroot
    linarith

theorem smul_pronicPhi_eq (k : ℕ) :
    QuadElt.smul ((k : ℤ) ^ 4) (pronicPhi k)
      = QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPsi0 k)
          (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
            (alphaElt (k * (k + 1))) 2) := by
  have hPhiX := two_mul_pronicPhi_x k
  have hPsi0X := two_mul_pronicPsi0_x k
  have hroot := two_mul_root0_pronic k
  have hsOf := four_mul_sOf_pronic k
  rw [rOf_pronic, alphaElt_pronic]
  apply QuadElt.ext
  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicPsi0_y]
    have hscaled : (8 : ℤ) * ((k : ℤ) ^ 4 * (pronicPhi k).x) = 8 * ((pronicPsi0 k).x * ((root0 (k * (k + 1)) - 1) * (root0 (k * (k + 1)) - 1) - sOf (k * (k + 1)) * 1 * 1) - sOf (k * (k + 1)) * ((k : ℤ) ^ 2 - 1) * ((root0 (k * (k + 1)) - 1) * 1 + 1 * (root0 (k * (k + 1)) - 1) + 1 * 1 * 1)) := by
      linear_combination (4*(k : ℤ)^4) * hPhiX + (-4*root0 (k * (k + 1))^2 + 8*root0 (k * (k + 1)) + 4*sOf (k * (k + 1)) - 4) * hPsi0X + (-2*root0 (k * (k + 1))*(k : ℤ)^4 + 6*root0 (k * (k + 1))*(k : ℤ)^3 + 6*root0 (k * (k + 1))*(k : ℤ)^2 - 2*root0 (k * (k + 1))*(k : ℤ) - 4*root0 (k * (k + 1)) + 8*sOf (k * (k + 1))*(k : ℤ)^2 - 8*sOf (k * (k + 1)) - (k : ℤ)^6 + 2*(k : ℤ)^5 + 8*(k : ℤ)^4 - 4*(k : ℤ)^3 - 9*(k : ℤ)^2 + 4) * hroot + (3*(k : ℤ)^4 - (k : ℤ)^3 - 3*(k : ℤ)^2 - (k : ℤ)) * hsOf
    linarith
  · dsimp only [QuadElt.smul, QuadElt.mul, powElt]
    rw [pronicPhi_y, pronicPsi0_y]
    have hscaled : (4 : ℤ) * ((k : ℤ) ^ 4 * (-(2 * (k : ℤ) + 1))) = 4 * ((pronicPsi0 k).x * ((root0 (k * (k + 1)) - 1) * 1 + 1 * (root0 (k * (k + 1)) - 1) + 1 * 1 * 1) + ((k : ℤ) ^ 2 - 1) * ((root0 (k * (k + 1)) - 1) * (root0 (k * (k + 1)) - 1) - sOf (k * (k + 1)) * 1 * 1) + 1 * ((k : ℤ) ^ 2 - 1) * ((root0 (k * (k + 1)) - 1) * 1 + 1 * (root0 (k * (k + 1)) - 1) + 1 * 1 * 1)) := by
      linear_combination (2 - 4*root0 (k * (k + 1))) * hPsi0X + (-2*root0 (k * (k + 1))*(k : ℤ)^2 + 2*root0 (k * (k + 1)) - 3*(k : ℤ)^4 + 5*(k : ℤ)^3 + 5*(k : ℤ)^2 - (k : ℤ) - 2) * hroot + ((k : ℤ)^2 - 1) * hsOf
    linarith


/-- Reproved here (private in h2_trackB_engine): hR collapse input. -/
theorem dvd_phi_half_gammaElt_pronic {k x : ℕ} :
    ((k * (k + 1) : ℕ) : ℤ) - 1
      ∣ phi ((k * (k + 1) / 2 : ℕ) : ℤ) (gammaElt (k * (k + 1)) x) := by
  obtain ⟨m, hm⟩ := Nat.even_mul_succ_self k
  rw [hm]
  have he' : Even (m + m) := ⟨m, rfl⟩
  have hr : rOf (m + m) = 1 := by simp [rOf, he']
  have htr := trace_gammaElt (m + m) x
  have hy := gammaElt_y (m + m) x
  rw [hr] at htr
  dsimp only [QuadElt.trace] at htr
  rw [hy] at htr
  refine ⟨(x : ℤ) + 1, ?_⟩
  have hhalf : (m + m) / 2 = m := by omega
  rw [hhalf]
  dsimp only [phi]
  rw [hy]
  push_cast at htr ⊢
  linarith

/-- Orientation-conditioned pronic kill. LABELLED inputs are exactly
hA/hB (k-split orientation at Hensel roots CA0/CB0); every other
collapse input is discharged above. Orientation dispatch over
prime-power patterns is OWED (design §2), so this does not discharge
`pronic_large_t`. No BHV, no Matveev. -/
theorem pronic_no_sol_of_orientation {k x ℓ p : ℕ} (hk : 2 ≤ k)
    (hp : Nat.Prime p) (hpdvd : p ∣ 2 * k + 1)
    (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1) (hℓ : 1 ≤ ℓ)
    (hsol : (((k : ℤ) * ((k : ℤ) + 1)) - 1) * (2 * (x : ℤ) + 1) ^ 2
        + (3 * ((k : ℤ) * ((k : ℤ) + 1)) + 1) = 4 * ((k : ℤ) * ((k : ℤ) + 1)) ^ (2 * (2 * ℓ + 1)))
    {CA0 CB0 : ℤ}
    (hCA0_poly : (k : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ polyA (k * (k + 1)) CA0)
    (hCA0_congr : (k : ℤ) ∣ CA0 - root0 (k * (k + 1)))
    (hCB0_poly : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ polyA (k * (k + 1)) CB0)
    (hCB0_congr : ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1)))
    (hA : (k : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi CA0 (gammaElt (k * (k + 1)) x))
    (hB : ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
      ∣ phi (conjRoot (k * (k + 1)) CB0) (gammaElt (k * (k + 1)) x)) :
    False := by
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
  have hN := norm_gammaElt_h2 (y := k * (k + 1)) (x := x)
    (t := 2 * ℓ + 1) (by push_cast; exact hsol)
  obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core
    (y := k * (k + 1)) (t := 2 * ℓ + 1) (A := k) (B := k + 1)
    (m := 1) (ℓ := ℓ)
    hy3 (Nat.even_mul_succ_self k) rfl hcop (by omega) (by ring)
    (γ := gammaElt (k * (k + 1)) x) (η0 := pronicEta0 k)
    (ψ0 := pronicPsi0 k) (Ψ := pronicPsi k) (Φ := pronicPhi k)
    (CA0 := CA0) (CB0 := CB0) (C4m := pronicC4 k) (C8m := pronicC8 k)
    hN dvd_phi_half_gammaElt_pronic hCA0_poly hCA0_congr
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
  have hy_pm : (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = 1
      ∨ (QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
        (pronicPsi k)
        (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
          (pronicPhi k) ℓ)).y = -1 := by
    rcases hunit with rfl | rfl
    · rw [QuadElt.mul_one_left] at hγ_eq
      left
      rw [← hγ_eq]
      exact gammaElt_y _ _
    · right
      have hneg : (gammaElt (k * (k + 1)) x).y
          = -(QuadElt.mul (rOf (k * (k + 1))) (sOf (k * (k + 1)))
              (pronicPsi k)
              (powElt (rOf (k * (k + 1))) (sOf (k * (k + 1)))
                (pronicPhi k) ℓ)).y := by
        rw [hγ_eq]; dsimp only [QuadElt.mul]; ring
      rw [gammaElt_y] at hneg
      omega
  rw [rOf_pronic] at hy_pm
  have hne := h2_pronic_quadElt_non_wieferich hk hp hpdvd hnw hℓ
    (Ψ := pronicPsi k) (Φ := pronicPhi k) (s := sOf (k * (k + 1)))
    (pronicPsi_y k) (mul_pronicPsi_phi_y k) (trace_pronicPhi k)
    (norm_pronicPhi_form k)
  rcases hy_pm with h1 | hm1
  · exact hne.1 h1
  · exact hne.2 hm1

/-- Same kill with Hensel roots supplied internally (`hensel_lift`);
labelled input is now pure orientation divisibility at every
Hensel root. Still conditional: dispatch owed, see above. -/
theorem pronic_no_sol_of_orientation_mem {k x ℓ p : ℕ} (hk : 2 ≤ k)
    (hp : Nat.Prime p) (hpdvd : p ∣ 2 * k + 1)
    (hnw : ¬ p ^ 2 ∣ 2 ^ (p - 1) - 1) (hℓ : 1 ≤ ℓ)
    (hsol : (((k : ℤ) * ((k : ℤ) + 1)) - 1) * (2 * (x : ℤ) + 1) ^ 2
        + (3 * ((k : ℤ) * ((k : ℤ) + 1)) + 1) = 4 * ((k : ℤ) * ((k : ℤ) + 1)) ^ (2 * (2 * ℓ + 1)))
    (hA : ∀ CA0 : ℤ, (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CA0
      → (k : ℤ) ∣ CA0 - root0 (k * (k + 1))
      → (k : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi CA0 (gammaElt (k * (k + 1)) x))
    (hB : ∀ CB0 : ℤ, ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ polyA (k * (k + 1)) CB0
      → ((k + 1 : ℕ) : ℤ) ∣ CB0 - root0 (k * (k + 1))
      → ((k + 1 : ℕ) : ℤ) ^ (2 * (2 * ℓ + 1))
        ∣ phi (conjRoot (k * (k + 1)) CB0)
            (gammaElt (k * (k + 1)) x)) :
    False := by
  obtain ⟨CA0, hCAp, hCAc⟩ := hensel_lift (a := k * (k + 1)) (d := k)
    ⟨k + 1, rfl⟩ (2 * (2 * ℓ + 1))
  obtain ⟨CB0, hCBp, hCBc⟩ := hensel_lift (a := k * (k + 1))
    (d := k + 1) ⟨k, by ring⟩ (2 * (2 * ℓ + 1))
  exact pronic_no_sol_of_orientation hk hp hpdvd hnw hℓ hsol
    hCAp hCAc hCBp hCBc (hA CA0 hCAp hCAc) (hB CB0 hCBp hCBc)

#print axioms phi_pronicC4_eta0
#print axioms phi_pronicC8_psi0
#print axioms smul_pronicPsi_eq
#print axioms smul_pronicPhi_eq
#print axioms pronic_no_sol_of_orientation
#print axioms pronic_no_sol_of_orientation_mem

end Lane1278Pronic
