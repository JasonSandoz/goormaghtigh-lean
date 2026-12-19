import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Push

/-!
# Goormaghtigh H2 — five-zone carve-out (Zone 5 = the remaining wall)

Desk letters: `y` is the small base, `x` the large base, exponent `2t`,
equation `x^2 + x + 1 = repunit y (2t)`, `2 ≤ y`, `2 ≤ t`.

The parameter space is partitioned into five zones.  Zones 1–4 are the
pieces with a named proof route already in this repository; Zone 5 is
defined as the exact remaining complement, so the partition theorem
below is elementary and unconditional.  Nothing in this file proves
any zone empty: each zone kill enters `ZoneKills` as a labelled
hypothesis field (not an axiom), to be discharged by the file named
for that zone.  In particular Zone 5 is OPEN.

* Zone 1 — small bases `2 ≤ y ≤ 60`, all `t ≥ 2`.
  Route: Track B `𝒪_y` certificates (`h2_trackB_closed.lean`,
  queue item 3; Rule A/B + pronic stride).  Not yet green.
* Zone 2 — small exponents `t ∈ {2,3,4,5}`, all `y`.
  Route: `t = 2` coprime cubes (GREEN, `h2_r2_h1.lean`);
  `t = 3,4,5` Chabauty–Coleman (`c3_mod13_sieve.lean` GREEN module 1,
  `c4_mod5_sieve`/`h2_n8_chabauty`, `c5_mod3_sieve` queued;
  Selmer/Coleman steps are labelled hypotheses in those files).
* Zone 3 — free-kill / aligned families, all `y,t`:
  `y` odd, `y ≡ 1 (mod 3)`, `y - 1` a square, or `y` a prime power.
  Route: `h2_free_aligned.lean` (GREEN, Check 5, standard axioms).
* Zone 4 — asymptotic regime `tow 6 (5*10^15) < 4 * y^(2t)`.
  Route: effective `abc` on the Pell triple
  (`h2_abc_reduction.lean`, queue item 11), conditional on the
  labelled Theorem A hypothesis there; Witt audit item 12.
* Zone 5 — THE WALL (open): `62 ≤ y`, `y` even, `6 ≤ t`, and
  `4 * y^(2t) ≤ tow 6 (5*10^15)`, outside Zones 1–3.
  Expected further reduction (unverified, not used in the definition):
  Track B collapse forces `ℓ = 0`, i.e. `t = m = ord(𝔄)/8`, and the
  wall is `|Ψ.y| ≥ 2` for balanced composite `y ≥ 62`, `m ≥ 5`.
  No unconditional method is known; the box is finite only
  conditional on Theorem A and is far beyond finite search.

Credit: Gemini (Google) Neon High — theorem guidance.
-/

namespace GoormaghtighH2Zones

/-- Repunit `1 + y + ... + y^(n-1)` (desk-letter convention). -/
def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

/-- Iterated power-of-2 tower, as in `h2_abc_reduction.lean`. -/
def tow : ℕ → ℕ → ℕ
  | 0, t => t
  | j + 1, t => 2 ^ (tow j t)

/-- The conditional `abc` bound `tow₆(5·10¹⁵)` from Zone 4. -/
def abcBound : ℕ := tow 6 (5 * 10 ^ 15)

/-- Zone 1: small bases. -/
def Zone1 (y t : ℕ) : Prop := 2 ≤ y ∧ y ≤ 60 ∧ 2 ≤ t

/-- Zone 2: small exponents. -/
def Zone2 (y t : ℕ) : Prop := 2 ≤ y ∧ (t = 2 ∨ t = 3 ∨ t = 4 ∨ t = 5)

/-- Zone 3: free-kill / aligned families. -/
def Zone3 (y _t : ℕ) : Prop :=
  Odd y ∨ y % 3 = 1 ∨ (∃ c : ℕ, y = c ^ 2 + 1) ∨
    (∃ p e : ℕ, Nat.Prime p ∧ 1 ≤ e ∧ y = p ^ e)

/-- Zone 4: asymptotic regime above the conditional `abc` bound. -/
def Zone4 (y t : ℕ) : Prop := abcBound < 4 * y ^ (2 * t)

/-- Zone 5: the remaining wall.  Defined directly (not as a negation)
so that membership is checkable data; `zone_partition` proves every
parameter pair lands in Zones 1–5, and `zone5_not_zone1234` proves
Zone 5 is disjoint from Zones 1–4 on the stated ranges. -/
def Zone5 (y t : ℕ) : Prop :=
  62 ≤ y ∧ Even y ∧ 6 ≤ t ∧ 4 * y ^ (2 * t) ≤ abcBound ∧
    ¬ Zone3 y t

/-- The open Zone 5 statement, as a labelled proposition.
NOT assumed anywhere in this file. -/
def Zone5Wall : Prop :=
  ∀ x y t : ℕ, Zone5 y t → x ^ 2 + x + 1 ≠ repunit y (2 * t)

/-- **Partition theorem** (elementary, unconditional): every
parameter pair with `2 ≤ y`, `2 ≤ t` lies in at least one zone.
Zones may overlap (e.g. small base and small exponent); Zone 5 is
disjoint from Zones 1, 2, 4 by its bounds and from Zone 3 by
construction. -/
theorem zone_partition {y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t) :
    Zone1 y t ∨ Zone2 y t ∨ Zone3 y t ∨ Zone4 y t ∨ Zone5 y t := by
  by_cases h1 : y ≤ 60
  · exact Or.inl ⟨hy, h1, ht⟩
  by_cases h2 : t = 2 ∨ t = 3 ∨ t = 4 ∨ t = 5
  · exact Or.inr (Or.inl ⟨hy, h2⟩)
  by_cases h3 : Zone3 y t
  · exact Or.inr (Or.inr (Or.inl h3))
  by_cases h4 : abcBound < 4 * y ^ (2 * t)
  · exact Or.inr (Or.inr (Or.inr (Or.inl h4)))
  · refine Or.inr (Or.inr (Or.inr (Or.inr ⟨?_, ?_, ?_, ?_, h3⟩)))
    · -- `y ≥ 61` and `y ≠ 61` (61 is odd, hence Zone 3), so `y ≥ 62`.
      by_contra hlt
      push_neg at hlt
      have hy61 : y = 61 := by omega
      exact h3 (Or.inl ⟨30, by omega⟩)
    · -- Not odd (Zone 3), hence even.
      rcases Nat.even_or_odd y with hev | hodd
      · exact hev
      · exact absurd (Or.inl hodd) h3
    · omega
    · omega

/-- Zone 5 is disjoint from Zones 1–4. -/
theorem zone5_not_zone1234 {y t : ℕ} (h5 : Zone5 y t) :
    ¬ Zone1 y t ∧ ¬ Zone2 y t ∧ ¬ Zone3 y t ∧ ¬ Zone4 y t := by
  obtain ⟨hy, -, ht, hle, h3⟩ := h5
  refine ⟨?_, ?_, h3, ?_⟩
  · rintro ⟨-, h60, -⟩; omega
  · rintro ⟨-, ht'⟩; omega
  · intro h4; unfold Zone4 at h4; omega

/-- Labelled zone kills.  Each field is to be discharged by the file
named in the header; none is proved here.  `zone5` is the open wall. -/
structure ZoneKills : Prop where
  zone1 : ∀ x y t : ℕ, Zone1 y t → x ^ 2 + x + 1 ≠ repunit y (2 * t)
  zone2 : ∀ x y t : ℕ, Zone2 y t → x ^ 2 + x + 1 ≠ repunit y (2 * t)
  zone3 : ∀ x y t : ℕ, Zone3 y t → x ^ 2 + x + 1 ≠ repunit y (2 * t)
  zone4 : ∀ x y t : ℕ, Zone4 y t → 2 ≤ y → 2 ≤ t →
    x ^ 2 + x + 1 ≠ repunit y (2 * t)
  zone5 : Zone5Wall

/-- **Carve-out theorem**: if Zones 1–5 are all killed, H2 has no
solutions at all.  Equivalently, any H2 solution not already excluded
by Zones 1–4 must lie in Zone 5 (next theorem). -/
theorem no_solution_of_zone_kills (H : ZoneKills) {x y t : ℕ}
    (hy : 2 ≤ y) (ht : 2 ≤ t) :
    x ^ 2 + x + 1 ≠ repunit y (2 * t) := by
  rcases zone_partition hy ht with h | h | h | h | h
  · exact H.zone1 x y t h
  · exact H.zone2 x y t h
  · exact H.zone3 x y t h
  · exact H.zone4 x y t h hy ht
  · exact H.zone5 x y t h

/-- **Reduction to Zone 5**: assuming only the Zone 1–4 kills
(Zone 1 Track B, Zone 2 Chabauty, Zone 3 free kills — green —
Zone 4 conditional `abc`), every H2 solution lies in Zone 5:
`62 ≤ y`, `y` even, `6 ≤ t`, `4y^(2t) ≤ tow₆(5·10¹⁵)`, outside the
free-kill families.  This is the exact remaining wall. -/
theorem solution_mem_zone5
    (h1 : ∀ x y t : ℕ, Zone1 y t → x ^ 2 + x + 1 ≠ repunit y (2 * t))
    (h2 : ∀ x y t : ℕ, Zone2 y t → x ^ 2 + x + 1 ≠ repunit y (2 * t))
    (h3 : ∀ x y t : ℕ, Zone3 y t → x ^ 2 + x + 1 ≠ repunit y (2 * t))
    (h4 : ∀ x y t : ℕ, Zone4 y t → 2 ≤ y → 2 ≤ t →
      x ^ 2 + x + 1 ≠ repunit y (2 * t))
    {x y t : ℕ} (hy : 2 ≤ y) (ht : 2 ≤ t)
    (hsol : x ^ 2 + x + 1 = repunit y (2 * t)) :
    Zone5 y t := by
  rcases zone_partition hy ht with h | h | h | h | h
  · exact absurd hsol (h1 x y t h)
  · exact absurd hsol (h2 x y t h)
  · exact absurd hsol (h3 x y t h)
  · exact absurd hsol (h4 x y t h hy ht)
  · exact h

#print axioms zone_partition
#print axioms zone5_not_zone1234
#print axioms no_solution_of_zone_kills
#print axioms solution_mem_zone5

end GoormaghtighH2Zones
