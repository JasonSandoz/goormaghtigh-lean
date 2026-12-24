import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.IntervalCases
import quad_ideal_bridge
import hensel_split
import h2_free_kills
import h2_trackB_engine
import h2_trackB_ruleB
import h2_trackB_helpers
import h2_spectral_bridge_full
import drafts.lane129_8_pronic
set_option exponentiation.threshold 2048

/-!
# lane168_7 pronic shard merge: 16-base domain + hard13 certificates

Merge of lane166_8 (shrink 19 -> 16 bases, `t % 2520 = 1` premise)
and lane167_7 (hard13 certificates), with lane167_7's two
corrections to lane166_8 applied and NOT reintroduced:

1. 9/13 hard patterns have `gcd(m0, 2520) > 1` (d = 8*m0), so
   `m0 ∤ t` under `t % 2520 = 1`: the collapse case never occurs
   there; only `g = gcd(8t, d)` in a tiny explicit set, killed by
   `h2_gcd_nonprincipal_kill_core`.  (lane166_8's "no contradiction
   with t = 1 mod 2520" was false for those 9.)
2. Psi/Phi norms are at the actual collapse parameter:
   `N(Psi) = (y-1) * y^(2*m0)`, `N(Phi) = y^(4*m0)` -- NOT the
   m=1 formulas `(y-1)*y^2` / `y^4`, and Psi.y/Phi.y are huge
   (not +-1 / {0, +-y, ...}).  Collapse kill is `ruleB_gcd_kill`
   via `gcd(Psi.y, Phi.y) >= 2`, verified 13/13 in the mirror.
   Only the 4 patterns with m0 in {19, 23, 13, 43} (coprime to
   2520) can collapse; eta0/Psi/Phi certs are included for those.

Also retained from lane166_8: 48 mixed patterns split
RuleA15 / gcd20 / hard13, m=1 collapse certificates do not exist
at mixed patterns (48/48), finite-modulus covering of
`t = 1 + 2520*u` is impossible (t=1 exact-solution shadow).

## Exact status: `pronic_large_t` remains LABELLED

This shard does NOT discharge `BridgeInputs.pronic_large_t`
(fields stay 5, closes=0).  Even if this shard checks, what is
still missing is exactly:
(a) RuleA15 pattern certificates/kills (listed below);
(b) gcd20 pattern certificates/kills (listed below);
(c) assembly consumption: extraction, from a `RawSol` at a
    pronic16 base with `t % 2520 = 1`, `2521 <= t`, of the
    orientation data (CA, CB and the A^(2t)/B^(2t) divisibilities)
    that the hard13 pos/neg theorems -- and any future
    RuleA15/gcd20 theorems -- consume, including the k/(k+1)
    orientation; plus wiring `BridgeInputsShrunk16` into the
    in-tree `BridgeInputs` (lane135_8 patch for the lane127_8
    dedent, lane129_8 slot, both still owed at head 10611ea);
(d) alternatively to (a)-(c), the BHV/Matveev route: it is
    sequence-level only in-tree (`h2_pronic_universal.lean`,
    `h2_pronic_complete_bhv.lean`); the bridge from an H2
    solution at pronic y, t >= 2521, to `(Psi * Phi^l).y = +-1`
    (m=1 Psi/Phi, norm/zeta argument, M matching) is unwired,
    and formalising BHV itself is not attempted;
(e) a Lean check of this merged shard itself (heavy slot,
    RESULT+EXIT:0, standard axioms only).  Until then every
    statement below is UNCHECKED, however exact the mirror is.

First-check risks (inherited): omega over 19/16-way membership
disjunctions; `interval_cases g0 <= m0` (<= 119 branches) + omega;
norm_num on certs up to 1482 digits (Cd at y=1980, A=36);
`decide +kernel` Psi/Phi equations; `Nat.gcd_mul_left` form
(pin-grepped: used in-tree, e.g. h2_y_mod4_eq2_kill.lean);
definitional `toPronicRawSol` projections.
-/

open GoormaghtighH2Spectral OAI.NumberTheory.Beal
  OAI.NumberTheory.Beal.Cyclic

namespace Lane1668Pronic

/-- pronic19 minus the r=2 bases 72/272/992. -/
def pronic16 : List ℕ :=
  [132, 156, 240, 380, 420, 552, 600, 756, 812, 1056,
   1260, 1332, 1560, 1640, 1892, 1980]

/-- Bridge `RawSol` to lane125's verbatim copy. -/
def toPronicRawSol (s : RawSol) : Lane1258Pronic.PronicRawSol :=
  ⟨s.x, s.y, s.t, s.hx, s.hy, s.ht, s.hy_even, s.heq⟩

/-- The five `BridgeInputs` fields with `pronic_large_t` shrunk
to 16 bases and the use-site congruence `t % 2520 = 1` as a
premise; the other four types are verbatim.  Still 5 fields:
domain shrink, not a discharge. -/
structure BridgeInputsShrunk16 where
  hg : Global Shape.Local
  pronic16_large_t : ∀ s : RawSol, s.y ∈ pronic16 →
    s.t % 2520 = 1 → 2521 ≤ s.t → False
  closed_small_t : ∀ s : RawSol, 2000 < s.y → 4 ∣ s.y →
    s.t ≤ 5 → False
  curve_A : ∀ s : RawSol, s.y % 12 = 0 → 6 ≤ s.t → s.t ≤ 19 →
    False
  curve_B : ∀ s : RawSol, s.y % 12 = 8 →
    82 / 10 ≤ Real.log s.y →
    (s.t = 7 ∨ s.t = 13 ∨ s.t = 19) → False

/-- Wiring: shrunk fields + assembly congruence + lane129 r=2
kill = `BridgeInputs`.  In particular the original field's
even-`t` and 72/272/992 cases need no supplier input. -/
def BridgeInputsShrunk16.toBridgeInputs
    (H : BridgeInputsShrunk16) : BridgeInputs where
  hg := H.hg
  pronic_large_t := fun s hy ht => by
    have hy2000 : s.y ≤ 2000 := by
      simp only [pronic19, List.mem_cons, List.not_mem_nil,
        or_false] at hy
      omega
    obtain ⟨hmod, -⟩ := closed_small_assembly_of_rawSol s hy2000
    by_cases hr2 : s.y = 72 ∨ s.y = 272 ∨ s.y = 992
    · exact Lane1298Pronic.pronic_r2_odd_false
        (s := toPronicRawSol s) hr2 ⟨s.t / 2, by have ht' : (toPronicRawSol s).t = s.t := rfl; omega⟩
    · have hy16 : s.y ∈ pronic16 := by
        simp only [pronic19, List.mem_cons, List.not_mem_nil,
          or_false] at hy
        simp only [pronic16, List.mem_cons, List.not_mem_nil,
          or_false]
        omega
      exact H.pronic16_large_t s hy16 hmod ht
  closed_small_t := H.closed_small_t
  curve_A := H.curve_A
  curve_B := H.curve_B

/-- Full dispatch from the shrunk fields.  Still conditional on
all five fields (one shrunk); closes nothing by itself. -/
theorem no_rawSol_shrunk16 (H : BridgeInputsShrunk16)
    (s : RawSol) (ht6 : s.y % 12 = 8 → s.t % 6 = 1) : False :=
  no_rawSol H.toBridgeInputs s ht6

#print axioms BridgeInputsShrunk16.toBridgeInputs
#print axioms no_rawSol_shrunk16

end Lane1668Pronic

namespace Lane1677Hard13

open GoormaghtighQuadBridge
open GoormaghtighHensel
open GoormaghtighH2Free
open GoormaghtighH2TrackB
open GoormaghtighH2RuleB
open GoormaghtighH2Helpers


private theorem np_156_3_8 :
    ¬ (modIdeal 156 (3 ^ 8) (pow_pos (by omega : 0 < 3) 8) 3067
      (by exact_mod_cast (⟨1436, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 156 3067))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 156) (KN := 3 ^ 8) (JN := 39) (CJ := 0)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨1436, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 156 3067))
    ⟨466, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-429, 2⟩) (τ2 := ⟨195, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-11, by norm_num [phi]⟩
    (by rw [show rOf 156 = 1 by decide, show sOf 156 = 18174 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨5, by norm_num [phi]⟩

theorem hard13_156_3_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((156 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (156 : ℤ) + 1) = 4 * (156 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 156) (sOf 156) γ = ((156 : ℤ) - 1) * (156 : ℤ) ^ (2 * t))
    (hR : ((156 : ℤ) - 1) ∣ phi ((156 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 156 CA) (hCAc : (3 : ℤ) ∣ CA - root0 156)
    (hCBp : (52 : ℤ) ^ (2 * t) ∣ polyA 156 CB) (hCBc : (52 : ℤ) ∣ CB - root0 156)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (52 : ℤ) ^ (2 * t) ∣ phi (conjRoot 156 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 72 = 8 := by
    have h8 : Nat.gcd (8 * t) 72 = 8 * Nat.gcd t 9 := by
      rw [show 72 = 8 * 9 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 9 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 9 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 9
      have hdvd_m : g0 ∣ 9 := Nat.gcd_dvd_right t 9
      have hle : g0 ≤ 9 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 9 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 156) (A := 3) (B := 52) (d := 72) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨135563672446215251, 474194118184936⟩) (Cd := 16579038604522132768232534495702983) (Cg := 3067)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨12200801060099331985576060162114280, by norm_num [polyA, rOf, sOf]⟩ ⟨5526346201507377589410844831900968, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨348967647512779, by norm_num [phi]⟩
        ⟨1436, by norm_num [polyA, rOf, sOf]⟩ ⟨996, by norm_num [root0, alphaBar]⟩ np_156_3_8

theorem hard13_156_3_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((156 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (156 : ℤ) + 1) = 4 * (156 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 156 CA) (hCAc : (3 : ℤ) ∣ CA - root0 156)
    (hCBp : (52 : ℤ) ^ (2 * t) ∣ polyA 156 CB) (hCBc : (52 : ℤ) ∣ CB - root0 156)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 156 x))
    (hB : (52 : ℤ) ^ (2 * t) ∣ phi (conjRoot 156 CB) (gammaElt 156 x)) : False :=
  hard13_156_3_core ht ht2520 hsol (Or.inl (gammaElt_y 156 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 156 x; have hy1 := gammaElt_y 156 x
       rw [show rOf 156 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_156_3_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((156 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (156 : ℤ) + 1) = 4 * (156 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 156 CA) (hCAc : (3 : ℤ) ∣ CA - root0 156)
    (hCBp : (52 : ℤ) ^ (2 * t) ∣ polyA 156 CB) (hCBc : (52 : ℤ) ∣ CB - root0 156)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 156 CA) (gammaElt 156 x))
    (hB : (52 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 156 x)) : False :=
  hard13_156_3_core ht ht2520 hsol (γ := QuadElt.conj (rOf 156) (gammaElt 156 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 156 x; have hy1 := gammaElt_y 156 x
       rw [show rOf 156 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 156 - conjRoot 156 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_380_5_8 :
    ¬ (modIdeal 380 (5 ^ 8) (pow_pos (by omega : 0 < 5) 8) 4666
      (by exact_mod_cast (⟨56, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 380 4666))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 380) (KN := 5 ^ 8) (JN := 56) (CJ := 39)
    (by omega) (pow_pos (by omega : 0 < 5) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨56, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 380 4666))
    ⟨1957, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨4665, 1⟩) (τ2 := ⟨-56, 0⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨84, by norm_num [phi]⟩
    (by rw [show rOf 380 = 1 by decide, show sOf 380 = 108110 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-1, by norm_num [phi]⟩

theorem hard13_380_5_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((380 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (380 : ℤ) + 1) = 4 * (380 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 380) (sOf 380) γ = ((380 : ℤ) - 1) * (380 : ℤ) ^ (2 * t))
    (hR : ((380 : ℤ) - 1) ∣ phi ((380 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 380 CA) (hCAc : (5 : ℤ) ∣ CA - root0 380)
    (hCBp : (76 : ℤ) ^ (2 * t) ∣ polyA 380 CB) (hCBc : (76 : ℤ) ∣ CB - root0 380)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (76 : ℤ) ^ (2 * t) ∣ phi (conjRoot 380 CB) γ) : False := by
  have hcase : (Nat.gcd (8 * t) 152 = 8) ∨ ∃ ℓ, t = 19 * (2 * ℓ + 1) := by
    have h8 : Nat.gcd (8 * t) 152 = 8 * Nat.gcd t 19 := by
      rw [show 152 = 8 * 19 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 19 ∣ t
    · right
      obtain ⟨k, hk⟩ := hm0
      exact ⟨(k - 1) / 2, by omega⟩
    · left
      set g0 := Nat.gcd t 19 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 19
      have hdvd_m : g0 ∣ 19 := Nat.gcd_dvd_right t 19
      have hle : g0 ≤ 19 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 19 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with hgcd | ⟨ℓ, ht_eq⟩
  · exact h2_gcd_nonprincipal_kill_core (y := 380) (A := 5) (B := 76) (d := 152) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd
        (ψ0 := ⟨24857357624915465387774129675205853234476187876893499, -395471696702816847662569519054128051924453562553064⟩) (Cd := 15732581614101583005111803431229839907730590867858758146207346409770745832229546644120693592338147860942166) (Cg := 4666)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨14130558509596373211353239622148410635242004178842785698500503079769986571870430463470055822025789503325276, by norm_num [polyA, rOf, sOf]⟩ ⟨3146516322820316601022360686245967981546118173571751629241469281954149166445909328824138718467629572188395, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-355201459380296601403341878679864996126010580998805, by norm_num [phi]⟩
        ⟨56, by norm_num [polyA, rOf, sOf]⟩ ⟨895, by norm_num [root0, alphaBar]⟩ np_380_5_8
  · obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 380) (A := 5) (B := 76) (m := 19) (ℓ := ℓ)
        (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
        (η0 := ⟨-5461511107425781023964462441, 13739103800371091808980526⟩) (ψ0 := ⟨24857357624915465387774129675205853234476187876893499, -395471696702816847662569519054128051924453562553064⟩)
        (Ψ := ⟨-191158470753822819359515087179701491767394296015746, -197051344709978718035233210750363170319363794119⟩) (Φ := ⟨85339663906472929660983086365314997124706948341301808578764255151473515792589199598980163554844514, 198878355308548449228964049210560928325056129115055836384016231951181039929351876930948227101271⟩)
        (C4m := 94755332005014971019857308996469930199889722567973416) (C8m := 15732581614101583005111803431229839907730590867858758146207346409770745832229546644120693592338147860942166)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨67840179090913392979901432863097065517522915642872454, by norm_num [polyA, rOf, sOf]⟩ ⟨18951066401002994203971461799293986039977944513594645, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-7522642177718399947910719, by norm_num [phi]⟩ ⟨9836525741015753986426775, by norm_num [phi]⟩
        ⟨14130558509596373211353239622148410635242004178842785698500503079769986571870430463470055822025789503325276, by norm_num [polyA, rOf, sOf]⟩ ⟨3146516322820316601022360686245967981546118173571751629241469281954149166445909328824138718467629572188395, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-355201459380296601403341878679864996126010580998805, by norm_num [phi]⟩
        (by rw [show rOf 380 = 1 by decide, show sOf 380 = 108110 by decide, show alphaElt 380 = ⟨190, 1⟩ by decide]; decide +kernel)
        (by rw [show rOf 380 = 1 by decide, show sOf 380 = 108110 by decide, show alphaElt 380 = ⟨190, 1⟩ by decide]; decide +kernel)
    exact ruleB_gcd_kill (a := 380) (ℓ := ℓ) (by omega) (g := 197051344709978718035233210750363170319363794119) (by omega)
        ⟨-1, by norm_num⟩ ⟨1009271748950806378461914004142884819802395661809, by norm_num⟩ hγy hζN hγ_eq

theorem hard13_380_5_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((380 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (380 : ℤ) + 1) = 4 * (380 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 380 CA) (hCAc : (5 : ℤ) ∣ CA - root0 380)
    (hCBp : (76 : ℤ) ^ (2 * t) ∣ polyA 380 CB) (hCBc : (76 : ℤ) ∣ CB - root0 380)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 380 x))
    (hB : (76 : ℤ) ^ (2 * t) ∣ phi (conjRoot 380 CB) (gammaElt 380 x)) : False :=
  hard13_380_5_core ht ht2520 hsol (Or.inl (gammaElt_y 380 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 380 x; have hy1 := gammaElt_y 380 x
       rw [show rOf 380 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_380_5_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((380 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (380 : ℤ) + 1) = 4 * (380 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 380 CA) (hCAc : (5 : ℤ) ∣ CA - root0 380)
    (hCBp : (76 : ℤ) ^ (2 * t) ∣ polyA 380 CB) (hCBc : (76 : ℤ) ∣ CB - root0 380)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 380 CA) (gammaElt 380 x))
    (hB : (76 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 380 x)) : False :=
  hard13_380_5_core ht ht2520 hsol (γ := QuadElt.conj (rOf 380) (gammaElt 380 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 380 x; have hy1 := gammaElt_y 380 x
       rw [show rOf 380 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 380 - conjRoot 380 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_552_8_8 :
    ¬ (modIdeal 552 (8 ^ 8) (pow_pos (by omega : 0 < 8) 8) 14267605
      (by exact_mod_cast (⟨12133392, by norm_num [polyA, rOf, sOf]⟩ : (8 : ℤ) ^ 8 ∣ polyA 552 14267605))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 552) (KN := 8 ^ 8) (JN := 348) (CJ := 276)
    (by omega) (pow_pos (by omega : 0 < 8) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨12133392, by norm_num [polyA, rOf, sOf]⟩ : (8 : ℤ) ^ 8 ∣ polyA 552 14267605))
    ⟨874, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨46380, 127⟩) (τ2 := ⟨-39444, -108⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨234, by norm_num [phi]⟩
    (by rw [show rOf 552 = 1 by decide, show sOf 552 = 228252 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-199, by norm_num [phi]⟩

theorem hard13_552_8_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((552 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (552 : ℤ) + 1) = 4 * (552 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 552) (sOf 552) γ = ((552 : ℤ) - 1) * (552 : ℤ) ^ (2 * t))
    (hR : ((552 : ℤ) - 1) ∣ phi ((552 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 552 CA) (hCAc : (8 : ℤ) ∣ CA - root0 552)
    (hCBp : (69 : ℤ) ^ (2 * t) ∣ polyA 552 CB) (hCBc : (69 : ℤ) ∣ CB - root0 552)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (69 : ℤ) ^ (2 * t) ∣ phi (conjRoot 552 CB) γ) : False := by
  have hcase : (Nat.gcd (8 * t) 184 = 8) ∨ ∃ ℓ, t = 23 * (2 * ℓ + 1) := by
    have h8 : Nat.gcd (8 * t) 184 = 8 * Nat.gcd t 23 := by
      rw [show 184 = 8 * 23 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 23 ∣ t
    · right
      obtain ⟨k, hk⟩ := hm0
      exact ⟨(k - 1) / 2, by omega⟩
    · left
      set g0 := Nat.gcd t 23 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 23
      have hdvd_m : g0 ∣ 23 := Nat.gcd_dvd_right t 23
      have hle : g0 ≤ 23 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 23 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with hgcd | ⟨ℓ, ht_eq⟩
  · exact h2_gcd_nonprincipal_kill_core (y := 552) (A := 8) (B := 69) (d := 184) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd
        (ψ0 := ⟨119286602183695537337198440128763143617395931570626829125536621841364304456294882949, 47135709055242099175470569123920837721578399399200663524663360968131064790672655⟩) (Cd := 5383839911032294293070040383605632046465346361170504207735545900980182306208253627688292373232182210138271300046176613905754399618950629385724342321601993365012460757) (Cg := 14267605)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨1966195368355498540516881531982494550161895312776900182058818006498200029105459329695312262879788680996807492916222911775239143298731184064919081809647273936310925364, by norm_num [polyA, rOf, sOf]⟩ ⟨672979988879036786633755047950704005808168295146313025966943237622522788276031703461036546654022776267283912505772076738219299952368828673215542790200249170626557560, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨17214110070148671955418486570284404435767986192815163119055837414236409036345429, by norm_num [phi]⟩
        ⟨12133392, by norm_num [polyA, rOf, sOf]⟩ ⟨1783416, by norm_num [root0, alphaBar]⟩ np_552_8_8
  · obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 552) (A := 8) (B := 69) (m := 23) (ℓ := ℓ)
        (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
        (η0 := ⟨770348408012426255795447971378061712924901, -17045750352278902394088710780874399450065⟩) (ψ0 := ⟨119286602183695537337198440128763143617395931570626829125536621841364304456294882949, 47135709055242099175470569123920837721578399399200663524663360968131064790672655⟩)
        (Ψ := ⟨-22574510789151375486929688698286990440538298504097261451336130443, -31852403194061800611114886416121407707610196704917440166710561⟩) (Φ := ⟨-504590979990871577563339099963481876945230705500324135574622532884754060733732898681087736469903251986414846105925888083599707, -2611831968636538623849591804839289098205475508584756316514230505104133571414297859020390420259393549956209337192473580022417⟩)
        (C4m := 68866128050799951675829098395021640370678199680704518315082409025417490723520492757) (C8m := 5383839911032294293070040383605632046465346361170504207735545900980182306208253627688292373232182210138271300046176613905754399618950629385724342321601993365012460757)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨39060026022452946058292372698817449089581046140361869294287126386773665580225864504, by norm_num [polyA, rOf, sOf]⟩ ⟨8608266006349993959478637299377705046334774960088064789385301128177186340440061560, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-7140251704567242840241445016593961044089, by norm_num [phi]⟩ ⟨-9668141235428675362618562605346375171289, by norm_num [phi]⟩
        ⟨1966195368355498540516881531982494550161895312776900182058818006498200029105459329695312262879788680996807492916222911775239143298731184064919081809647273936310925364, by norm_num [polyA, rOf, sOf]⟩ ⟨672979988879036786633755047950704005808168295146313025966943237622522788276031703461036546654022776267283912505772076738219299952368828673215542790200249170626557560, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨17214110070148671955418486570284404435767986192815163119055837414236409036345429, by norm_num [phi]⟩
        (by rw [show rOf 552 = 1 by decide, show sOf 552 = 228252 by decide, show alphaElt 552 = ⟨276, 1⟩ by decide]; decide +kernel)
        (by rw [show rOf 552 = 1 by decide, show sOf 552 = 228252 by decide, show alphaElt 552 = ⟨276, 1⟩ by decide]; decide +kernel)
    exact ruleB_gcd_kill (a := 552) (ℓ := ℓ) (by omega) (g := 31852403194061800611114886416121407707610196704917440166710561) (by omega)
        ⟨-1, by norm_num⟩ ⟨-81997956409250113928258606684192563137539396016151434379018097, by norm_num⟩ hγy hζN hγ_eq

theorem hard13_552_8_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((552 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (552 : ℤ) + 1) = 4 * (552 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 552 CA) (hCAc : (8 : ℤ) ∣ CA - root0 552)
    (hCBp : (69 : ℤ) ^ (2 * t) ∣ polyA 552 CB) (hCBc : (69 : ℤ) ∣ CB - root0 552)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 552 x))
    (hB : (69 : ℤ) ^ (2 * t) ∣ phi (conjRoot 552 CB) (gammaElt 552 x)) : False :=
  hard13_552_8_core ht ht2520 hsol (Or.inl (gammaElt_y 552 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 552 x; have hy1 := gammaElt_y 552 x
       rw [show rOf 552 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_552_8_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((552 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (552 : ℤ) + 1) = 4 * (552 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 552 CA) (hCAc : (8 : ℤ) ∣ CA - root0 552)
    (hCBp : (69 : ℤ) ^ (2 * t) ∣ polyA 552 CB) (hCBc : (69 : ℤ) ∣ CB - root0 552)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi (conjRoot 552 CA) (gammaElt 552 x))
    (hB : (69 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 552 x)) : False :=
  hard13_552_8_core ht ht2520 hsol (γ := QuadElt.conj (rOf 552) (gammaElt 552 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 552 x; have hy1 := gammaElt_y 552 x
       rw [show rOf 552 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 552 - conjRoot 552 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_600_8_8 :
    ¬ (modIdeal 600 (8 ^ 8) (pow_pos (by omega : 0 < 8) 8) 2509037
      (by exact_mod_cast (⟨375227, by norm_num [polyA, rOf, sOf]⟩ : (8 : ℤ) ^ 8 ∣ polyA 600 2509037))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 600) (KN := 8 ^ 8) (JN := 243) (CJ := 238)
    (by omega) (pow_pos (by omega : 0 < 8) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨375227, by norm_num [polyA, rOf, sOf]⟩ : (8 : ℤ) ^ 8 ∣ polyA 600 2509037))
    ⟨1342, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-31396, -107⟩) (τ2 := ⟨4697, 16⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-234, by norm_num [phi]⟩
    (by rw [show rOf 600 = 1 by decide, show sOf 600 = 269700 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨35, by norm_num [phi]⟩

theorem hard13_600_8_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((600 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (600 : ℤ) + 1) = 4 * (600 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 600) (sOf 600) γ = ((600 : ℤ) - 1) * (600 : ℤ) ^ (2 * t))
    (hR : ((600 : ℤ) - 1) ∣ phi ((600 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 600 CA) (hCAc : (8 : ℤ) ∣ CA - root0 600)
    (hCBp : (75 : ℤ) ^ (2 * t) ∣ polyA 600 CB) (hCBc : (75 : ℤ) ∣ CB - root0 600)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (75 : ℤ) ^ (2 * t) ∣ phi (conjRoot 600 CB) γ) : False := by
  have hcase : (Nat.gcd (8 * t) 104 = 8) ∨ ∃ ℓ, t = 13 * (2 * ℓ + 1) := by
    have h8 : Nat.gcd (8 * t) 104 = 8 * Nat.gcd t 13 := by
      rw [show 104 = 8 * 13 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 13 ∣ t
    · right
      obtain ⟨k, hk⟩ := hm0
      exact ⟨(k - 1) / 2, by omega⟩
    · left
      set g0 := Nat.gcd t 13 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 13
      have hdvd_m : g0 ∣ 13 := Nat.gcd_dvd_right t 13
      have hle : g0 ≤ 13 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 13 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with hgcd | ⟨ℓ, ht_eq⟩
  · exact h2_gcd_nonprincipal_kill_core (y := 600) (A := 8) (B := 75) (d := 104) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd
        (ψ0 := ⟨-87380330376956349480223955966064283874926513139, -51088018817832549777507463771863407283000225⟩) (Cd := 438850442678113029862956102600410247791503635404097579271294680385019113322296564634054183149) (Cg := 2509037)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨23082053025977333154999159617088694978499332458834218142365975302418146114744879744065079362, by norm_num [polyA, rOf, sOf]⟩ ⟨54856305334764128732869512825051280973937954425512197408911835048127389165287070579256772856, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-2687057468027365147530939660303948811356809, by norm_num [phi]⟩
        ⟨375227, by norm_num [polyA, rOf, sOf]⟩ ⟨313592, by norm_num [root0, alphaBar]⟩ np_600_8_8
  · obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 600) (A := 8) (B := 75) (m := 13) (ℓ := ℓ)
        (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
        (η0 := ⟨-7315753097538467572676581, -2091196201018978868263⟩) (ψ0 := ⟨-87380330376956349480223955966064283874926513139, -51088018817832549777507463771863407283000225⟩)
        (Ψ := ⟨-12087710797337342082480036066701705925, -56958613478081153612815604630839751⟩) (Φ := ⟨1216812266958934185448836555173502134873146117675132083699604801556990925, -2304245038280596142501585304688494326619168001061412014302608536638049⟩)
        (C4m := 56420911479573907218798650360874336325644732653) (C8m := 438850442678113029862956102600410247791503635404097579271294680385019113322296564634054183149)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨34849846715185526193497658573136545113322261071, by norm_num [polyA, rOf, sOf]⟩ ⟨7052613934946738402349831295109292040705591544, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-13260620964681404395919, by norm_num [phi]⟩ ⟨-1291681845361071936120, by norm_num [phi]⟩
        ⟨23082053025977333154999159617088694978499332458834218142365975302418146114744879744065079362, by norm_num [polyA, rOf, sOf]⟩ ⟨54856305334764128732869512825051280973937954425512197408911835048127389165287070579256772856, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-2687057468027365147530939660303948811356809, by norm_num [phi]⟩
        (by rw [show rOf 600 = 1 by decide, show sOf 600 = 269700 by decide, show alphaElt 600 = ⟨300, 1⟩ by decide]; decide +kernel)
        (by rw [show rOf 600 = 1 by decide, show sOf 600 = 269700 by decide, show alphaElt 600 = ⟨300, 1⟩ by decide]; decide +kernel)
    exact ruleB_gcd_kill (a := 600) (ℓ := ℓ) (by omega) (g := 56958613478081153612815604630839751) (by omega)
        ⟨-1, by norm_num⟩ ⟨-40454724888401945440021515422427799, by norm_num⟩ hγy hζN hγ_eq

theorem hard13_600_8_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((600 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (600 : ℤ) + 1) = 4 * (600 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 600 CA) (hCAc : (8 : ℤ) ∣ CA - root0 600)
    (hCBp : (75 : ℤ) ^ (2 * t) ∣ polyA 600 CB) (hCBc : (75 : ℤ) ∣ CB - root0 600)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 600 x))
    (hB : (75 : ℤ) ^ (2 * t) ∣ phi (conjRoot 600 CB) (gammaElt 600 x)) : False :=
  hard13_600_8_core ht ht2520 hsol (Or.inl (gammaElt_y 600 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 600 x; have hy1 := gammaElt_y 600 x
       rw [show rOf 600 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_600_8_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((600 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (600 : ℤ) + 1) = 4 * (600 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 600 CA) (hCAc : (8 : ℤ) ∣ CA - root0 600)
    (hCBp : (75 : ℤ) ^ (2 * t) ∣ polyA 600 CB) (hCBc : (75 : ℤ) ∣ CB - root0 600)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi (conjRoot 600 CA) (gammaElt 600 x))
    (hB : (75 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 600 x)) : False :=
  hard13_600_8_core ht ht2520 hsol (γ := QuadElt.conj (rOf 600) (gammaElt 600 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 600 x; have hy1 := gammaElt_y 600 x
       rw [show rOf 600 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 600 - conjRoot 600 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_756_7_8 :
    ¬ (modIdeal 756 (7 ^ 8) (pow_pos (by omega : 0 < 7) 8) 3231684
      (by exact_mod_cast (⟨1811646, by norm_num [polyA, rOf, sOf]⟩ : (7 : ℤ) ^ 8 ∣ polyA 756 3231684))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 756) (KN := 7 ^ 8) (JN := 331) (CJ := 305)
    (by omega) (pow_pos (by omega : 0 < 7) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨1811646, by norm_num [polyA, rOf, sOf]⟩ : (7 : ℤ) ^ 8 ∣ polyA 756 3231684))
    ⟨1574, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-6559, 66⟩) (τ2 := ⟨3672, -37⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨41, by norm_num [phi]⟩
    (by rw [show rOf 756 = 1 by decide, show sOf 756 = 428274 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-23, by norm_num [phi]⟩

theorem hard13_756_7_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((756 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (756 : ℤ) + 1) = 4 * (756 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 756) (sOf 756) γ = ((756 : ℤ) - 1) * (756 : ℤ) ^ (2 * t))
    (hR : ((756 : ℤ) - 1) ∣ phi ((756 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 756 CA) (hCAc : (7 : ℤ) ∣ CA - root0 756)
    (hCBp : (108 : ℤ) ^ (2 * t) ∣ polyA 756 CB) (hCBc : (108 : ℤ) ∣ CB - root0 756)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (108 : ℤ) ^ (2 * t) ∣ phi (conjRoot 756 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 120 = 8 := by
    have h8 : Nat.gcd (8 * t) 120 = 8 * Nat.gcd t 15 := by
      rw [show 120 = 8 * 15 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 15 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 15 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 15
      have hdvd_m : g0 ∣ 15 := Nat.gcd_dvd_right t 15
      have hle : g0 ≤ 15 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 15 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 756) (A := 7) (B := 108) (d := 120) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨-10180284925382545493961953029971693704818878935797, 776141633777414495313314168940392884964341553112⟩) (Cd := 30784184124834902965859231191302032537039427013527162384428383843133312374728610022456446464754967393) (Cg := 3231684)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨3671897032386769482630309265658099377527245061805358391254556590671126060846051981598185136442917330, by norm_num [polyA, rOf, sOf]⟩ ⟨4397740589262128995122747313043147505291346716218166054918340549019044624961230003208063780679281002, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨92577154236807026170045009346692079181500573219, by norm_num [phi]⟩
        ⟨1811646, by norm_num [polyA, rOf, sOf]⟩ ⟨461615, by norm_num [root0, alphaBar]⟩ np_756_7_8

theorem hard13_756_7_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((756 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (756 : ℤ) + 1) = 4 * (756 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 756 CA) (hCAc : (7 : ℤ) ∣ CA - root0 756)
    (hCBp : (108 : ℤ) ^ (2 * t) ∣ polyA 756 CB) (hCBc : (108 : ℤ) ∣ CB - root0 756)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 756 x))
    (hB : (108 : ℤ) ^ (2 * t) ∣ phi (conjRoot 756 CB) (gammaElt 756 x)) : False :=
  hard13_756_7_core ht ht2520 hsol (Or.inl (gammaElt_y 756 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 756 x; have hy1 := gammaElt_y 756 x
       rw [show rOf 756 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_756_7_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((756 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (756 : ℤ) + 1) = 4 * (756 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (7 : ℤ) ^ (2 * t) ∣ polyA 756 CA) (hCAc : (7 : ℤ) ∣ CA - root0 756)
    (hCBp : (108 : ℤ) ^ (2 * t) ∣ polyA 756 CB) (hCBc : (108 : ℤ) ∣ CB - root0 756)
    (hA : (7 : ℤ) ^ (2 * t) ∣ phi (conjRoot 756 CA) (gammaElt 756 x))
    (hB : (108 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 756 x)) : False :=
  hard13_756_7_core ht ht2520 hsol (γ := QuadElt.conj (rOf 756) (gammaElt 756 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 756 x; have hy1 := gammaElt_y 756 x
       rw [show rOf 756 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 756 - conjRoot 756 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1056_3_8 :
    ¬ (modIdeal 1056 (3 ^ 8) (pow_pos (by omega : 0 < 3) 8) 5974
      (by exact_mod_cast (⟨5566, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 1056 5974))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1056) (KN := 3 ^ 8) (JN := 180) (CJ := 48)
    (by omega) (pow_pos (by omega : 0 < 3) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨5566, by norm_num [polyA, rOf, sOf]⟩ : (3 : ℤ) ^ 8 ∣ polyA 1056 5974))
    ⟨4656, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-588, 1⟩) (τ2 := ⟨408, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-3, by norm_num [phi]⟩
    (by rw [show rOf 1056 = 1 by decide, show sOf 1056 = 835824 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨2, by norm_num [phi]⟩

theorem hard13_1056_3_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1056 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1056 : ℤ) + 1) = 4 * (1056 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1056) (sOf 1056) γ = ((1056 : ℤ) - 1) * (1056 : ℤ) ^ (2 * t))
    (hR : ((1056 : ℤ) - 1) ∣ phi ((1056 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 1056 CA) (hCAc : (3 : ℤ) ∣ CA - root0 1056)
    (hCBp : (352 : ℤ) ^ (2 * t) ∣ polyA 1056 CB) (hCBc : (352 : ℤ) ∣ CB - root0 1056)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (352 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1056 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 200 = 8 := by
    have h8 : Nat.gcd (8 * t) 200 = 8 * Nat.gcd t 25 := by
      rw [show 200 = 8 * 25 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 25 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 25 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 25
      have hdvd_m : g0 ∣ 25 := Nat.gcd_dvd_right t 25
      have hle : g0 ≤ 25 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 25 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1056) (A := 3) (B := 352) (d := 200) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨514923186557915813119370341418536969937596271065, 23359285993962036746123215871726481202978352⟩) (Cd := 126271635515560887908433956162831480818025968005723100240263432516949938576407901611185356189403) (Cg := 5974)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨60028938999992819211132495651165561786409639519557037059509272337242065657740136271033879622830, by norm_num [polyA, rOf, sOf]⟩ ⟨42090545171853629302811318720943826939341989335241033413421144172316646192135967203728452062958, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨11104894209136395639894772091402588597550921, by norm_num [phi]⟩
        ⟨5566, by norm_num [polyA, rOf, sOf]⟩ ⟨1815, by norm_num [root0, alphaBar]⟩ np_1056_3_8

theorem hard13_1056_3_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1056 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1056 : ℤ) + 1) = 4 * (1056 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 1056 CA) (hCAc : (3 : ℤ) ∣ CA - root0 1056)
    (hCBp : (352 : ℤ) ^ (2 * t) ∣ polyA 1056 CB) (hCBc : (352 : ℤ) ∣ CB - root0 1056)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1056 x))
    (hB : (352 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1056 CB) (gammaElt 1056 x)) : False :=
  hard13_1056_3_core ht ht2520 hsol (Or.inl (gammaElt_y 1056 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1056 x; have hy1 := gammaElt_y 1056 x
       rw [show rOf 1056 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1056_3_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1056 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1056 : ℤ) + 1) = 4 * (1056 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (3 : ℤ) ^ (2 * t) ∣ polyA 1056 CA) (hCAc : (3 : ℤ) ∣ CA - root0 1056)
    (hCBp : (352 : ℤ) ^ (2 * t) ∣ polyA 1056 CB) (hCBc : (352 : ℤ) ∣ CB - root0 1056)
    (hA : (3 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1056 CA) (gammaElt 1056 x))
    (hB : (352 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1056 x)) : False :=
  hard13_1056_3_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1056) (gammaElt 1056 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1056 x; have hy1 := gammaElt_y 1056 x
       rw [show rOf 1056 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1056 - conjRoot 1056 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1332_9_8 :
    ¬ (modIdeal 1332 (9 ^ 8) (pow_pos (by omega : 0 < 9) 8) 6448105
      (by exact_mod_cast (⟨965882, by norm_num [polyA, rOf, sOf]⟩ : (9 : ℤ) ^ 8 ∣ polyA 1332 6448105))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1332) (KN := 9 ^ 8) (JN := 749) (CJ := 403)
    (by omega) (pow_pos (by omega : 0 < 9) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨965882, by norm_num [polyA, rOf, sOf]⟩ : (9 : ℤ) ^ 8 ∣ polyA 1332 6448105))
    ⟨1992, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-178083, 20⟩) (τ2 := ⟨26675, -3⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-227, by norm_num [phi]⟩
    (by rw [show rOf 1332 = 1 by decide, show sOf 1332 = 1330002 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨34, by norm_num [phi]⟩

private theorem np_1332_9_88 :
    ¬ (modIdeal 1332 (9 ^ 88) (pow_pos (by omega : 0 < 9) 88) 710496759753463793804596761493315769377064313840228169815983625023371910562074446762
      (by exact_mod_cast (⟨536763990138045280498288820094182703082094913212728984212047236770430550125116600204, by norm_num [polyA, rOf, sOf]⟩ : (9 : ℤ) ^ 88 ∣ polyA 1332 710496759753463793804596761493315769377064313840228169815983625023371910562074446762))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1332) (KN := 9 ^ 88) (JN := 828) (CJ := 306)
    (by omega) (pow_pos (by omega : 0 < 9) 88) (by omega) (by norm_num)
    (by exact_mod_cast (⟨536763990138045280498288820094182703082094913212728984212047236770430550125116600204, by norm_num [polyA, rOf, sOf]⟩ : (9 : ℤ) ^ 88 ∣ polyA 1332 710496759753463793804596761493315769377064313840228169815983625023371910562074446762))
    ⟨1719, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨11438152787669925246988712531432045908212378, -22075093380225017406328966097654776463281⟩) (τ2 := ⟨-8641261829608763869302471573883861406558994, 16677226240343544966617995624986200268339⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨5656007504010954010449334426992372355614, by norm_num [phi]⟩
    (by rw [show rOf 1332 = 1 by decide, show sOf 1332 = 1330002 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-4272983816501979600866382744731985657545, by norm_num [phi]⟩

theorem hard13_1332_9_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1332 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1332 : ℤ) + 1) = 4 * (1332 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1332) (sOf 1332) γ = ((1332 : ℤ) - 1) * (1332 : ℤ) ^ (2 * t))
    (hR : ((1332 : ℤ) - 1) ∣ phi ((1332 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1332 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1332)
    (hCBp : (148 : ℤ) ^ (2 * t) ∣ polyA 1332 CB) (hCBc : (148 : ℤ) ∣ CB - root0 1332)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (148 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1332 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 440 = 8 ∨ Nat.gcd (8 * t) 440 = 88 := by
    have h8 : Nat.gcd (8 * t) 440 = 8 * Nat.gcd t 55 := by
      rw [show 440 = 8 * 55 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 55 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 55 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 55
      have hdvd_m : g0 ∣ 55 := Nat.gcd_dvd_right t 55
      have hle : g0 ≤ 55 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 55 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with h0 | h1
  · exact h2_gcd_nonprincipal_kill_core (y := 1332) (A := 9) (B := 148) (d := 440) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨140131522018816070173811742406658772496878477202037861418718638458159745141369830315708618678628303788941469148402914166135684884092869904095384318340232134557446200649841565940555739369344035566702488619986989, -733808001892153251820125642575786898667392554498727028164680733140221471890490666992157592879110746095132967417986126578447509354827841941583866254669850932948562489036382001305153752375708151035637937204552⟩) (Cd := 546257574540798283891503710084834515523503501197291330834492883023120265782461179295923090787463711874554305078299096411853667660649476249388840401081013445164381981658601147099525146432634146925882607540454630493151034754283897767340796327642943899101140878221164830694293908678424861901761342959755936776469462075816350235757059531516640027965857819728804183206332300757512006177727569653685382806112391142528128659373) (Cg := 6448105)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨405593317309695599529130597725803549331650244656127625895839638204410355917111255239531913419321839083189998158722472898980972059499017048426275926166877426948120132572630313255384652673317923851261120377417222934967173630044421721001131886684224446796580283134250763817968228004427947633002100162532889432282815720572298868539404311190146019742656698608745776234442261714458928801946542464786862836185256015976098514958, by norm_num [polyA, rOf, sOf]⟩ ⟨60695286060088698210167078898314946169278166799699036759388098113680029531384575477324787865273745763839367230922121823539296406738830694376537822342334827240486886850955683011058349603626016325098067504494958943683448306031544196371199591960327099900126764246796092299365989853158317989084593662195104086274384675090705581750784392390737780885095313303200464800703588973056889575303063294853931422901376793614236517634, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-544848503027227018998450925094106609335085452602698396648374731620322031825243509820638230943483977134772062767343393189725991358525798808421787977354405025795050445255005688577609016252782197100641765243707, by norm_num [phi]⟩
        ⟨965882, by norm_num [polyA, rOf, sOf]⟩ ⟨716382, by norm_num [root0, alphaBar]⟩ np_1332_9_8
  · exact h2_gcd_nonprincipal_kill_core (y := 1332) (A := 9) (B := 148) (d := 440) (g := 88)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨140131522018816070173811742406658772496878477202037861418718638458159745141369830315708618678628303788941469148402914166135684884092869904095384318340232134557446200649841565940555739369344035566702488619986989, -733808001892153251820125642575786898667392554498727028164680733140221471890490666992157592879110746095132967417986126578447509354827841941583866254669850932948562489036382001305153752375708151035637937204552⟩) (Cd := 546257574540798283891503710084834515523503501197291330834492883023120265782461179295923090787463711874554305078299096411853667660649476249388840401081013445164381981658601147099525146432634146925882607540454630493151034754283897767340796327642943899101140878221164830694293908678424861901761342959755936776469462075816350235757059531516640027965857819728804183206332300757512006177727569653685382806112391142528128659373) (Cg := 710496759753463793804596761493315769377064313840228169815983625023371910562074446762)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨405593317309695599529130597725803549331650244656127625895839638204410355917111255239531913419321839083189998158722472898980972059499017048426275926166877426948120132572630313255384652673317923851261120377417222934967173630044421721001131886684224446796580283134250763817968228004427947633002100162532889432282815720572298868539404311190146019742656698608745776234442261714458928801946542464786862836185256015976098514958, by norm_num [polyA, rOf, sOf]⟩ ⟨60695286060088698210167078898314946169278166799699036759388098113680029531384575477324787865273745763839367230922121823539296406738830694376537822342334827240486886850955683011058349603626016325098067504494958943683448306031544196371199591960327099900126764246796092299365989853158317989084593662195104086274384675090705581750784392390737780885095313303200464800703588973056889575303063294853931422901376793614236517634, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-544848503027227018998450925094106609335085452602698396648374731620322031825243509820638230943483977134772062767343393189725991358525798808421787977354405025795050445255005688577609016252782197100641765243707, by norm_num [phi]⟩
        ⟨536763990138045280498288820094182703082094913212728984212047236770430550125116600204, by norm_num [polyA, rOf, sOf]⟩ ⟨78944084417051532644955195721479529930784923760025352201775958335930212284674938455, by norm_num [root0, alphaBar]⟩ np_1332_9_88

theorem hard13_1332_9_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1332 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1332 : ℤ) + 1) = 4 * (1332 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1332 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1332)
    (hCBp : (148 : ℤ) ^ (2 * t) ∣ polyA 1332 CB) (hCBc : (148 : ℤ) ∣ CB - root0 1332)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1332 x))
    (hB : (148 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1332 CB) (gammaElt 1332 x)) : False :=
  hard13_1332_9_core ht ht2520 hsol (Or.inl (gammaElt_y 1332 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1332 x; have hy1 := gammaElt_y 1332 x
       rw [show rOf 1332 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1332_9_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1332 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1332 : ℤ) + 1) = 4 * (1332 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (9 : ℤ) ^ (2 * t) ∣ polyA 1332 CA) (hCAc : (9 : ℤ) ∣ CA - root0 1332)
    (hCBp : (148 : ℤ) ^ (2 * t) ∣ polyA 1332 CB) (hCBc : (148 : ℤ) ∣ CB - root0 1332)
    (hA : (9 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1332 CA) (gammaElt 1332 x))
    (hB : (148 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1332 x)) : False :=
  hard13_1332_9_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1332) (gammaElt 1332 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1332 x; have hy1 := gammaElt_y 1332 x
       rw [show rOf 1332 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1332 - conjRoot 1332 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1560_8_8 :
    ¬ (modIdeal 1560 (8 ^ 8) (pow_pos (by omega : 0 < 8) 8) 12285645
      (by exact_mod_cast (⟨8996550, by norm_num [polyA, rOf, sOf]⟩ : (8 : ℤ) ^ 8 ∣ polyA 1560 12285645))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1560) (KN := 8 ^ 8) (JN := 1352) (CJ := 741)
    (by omega) (pow_pos (by omega : 0 < 8) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨8996550, by norm_num [polyA, rOf, sOf]⟩ : (8 : ℤ) ^ 8 ∣ polyA 1560 12285645))
    ⟨1755, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-130208, -56⟩) (τ2 := ⟨95355, 41⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-127, by norm_num [phi]⟩
    (by rw [show rOf 1560 = 1 by decide, show sOf 1560 = 1824420 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨93, by norm_num [phi]⟩

theorem hard13_1560_8_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1560) (sOf 1560) γ = ((1560 : ℤ) - 1) * (1560 : ℤ) ^ (2 * t))
    (hR : ((1560 : ℤ) - 1) ∣ phi ((1560 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (8 : ℤ) ∣ CA - root0 1560)
    (hCBp : (195 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (195 : ℤ) ∣ CB - root0 1560)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (195 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 200 = 8 := by
    have h8 : Nat.gcd (8 * t) 200 = 8 * Nat.gcd t 25 := by
      rw [show 200 = 8 * 25 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 25 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 25 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 25
      have hdvd_m : g0 ∣ 25 := Nat.gcd_dvd_right t 25
      have hle : g0 ≤ 25 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 25 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1560) (A := 8) (B := 195) (d := 200) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨614230572919677968663791314987370608127018093080910831369859658929758095381245574977788739, -1438096002352605631291511726863907798735781727193416868993147702112659291778627995941455⟩) (Cd := 3635802347662877362253896010589954263170027788169263785457217591816828138857001177436185486753297288379288587733183756121365574962724876444347155152860214776170213601485749531408077) (Cg := 12285645)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨3185687218625304972158452146485465612377710597184346007486929674047005622372555855186565054333066781734890107987378373540721509734759643427299338771613968183890774744031287598785397, by norm_num [polyA, rOf, sOf]⟩ ⟨454475293457859670281737001323744282896253473521157973182152198977103517357125147179523185844162161047411073466647969515170696870340609555543394394107526847021276700185718691425912, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-1260058610390565860254520374667031825434344641913522123591836058559172233962735209534796, by norm_num [phi]⟩
        ⟨8996550, by norm_num [polyA, rOf, sOf]⟩ ⟨1535608, by norm_num [root0, alphaBar]⟩ np_1560_8_8

theorem hard13_1560_8_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (8 : ℤ) ∣ CA - root0 1560)
    (hCBp : (195 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (195 : ℤ) ∣ CB - root0 1560)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1560 x))
    (hB : (195 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CB) (gammaElt 1560 x)) : False :=
  hard13_1560_8_core ht ht2520 hsol (Or.inl (gammaElt_y 1560 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1560_8_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1560 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1560 : ℤ) + 1) = 4 * (1560 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (8 : ℤ) ^ (2 * t) ∣ polyA 1560 CA) (hCAc : (8 : ℤ) ∣ CA - root0 1560)
    (hCBp : (195 : ℤ) ^ (2 * t) ∣ polyA 1560 CB) (hCBc : (195 : ℤ) ∣ CB - root0 1560)
    (hA : (8 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1560 CA) (gammaElt 1560 x))
    (hB : (195 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1560 x)) : False :=
  hard13_1560_8_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1560) (gammaElt 1560 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1560 x; have hy1 := gammaElt_y 1560 x
       rw [show rOf 1560 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1560 - conjRoot 1560 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1640_5_8 :
    ¬ (modIdeal 1640 (5 ^ 8) (pow_pos (by omega : 0 < 5) 8) 113346
      (by exact_mod_cast (⟨32894, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 1640 113346))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1640) (KN := 5 ^ 8) (JN := 632) (CJ := 429)
    (by omega) (pow_pos (by omega : 0 < 5) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨32894, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 1640 113346))
    ⟨3481, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-12165, -7⟩) (τ2 := ⟨3566, 2⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-24, by norm_num [phi]⟩
    (by rw [show rOf 1640 = 1 by decide, show sOf 1640 = 2016380 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨7, by norm_num [phi]⟩

theorem hard13_1640_5_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1640 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1640 : ℤ) + 1) = 4 * (1640 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1640) (sOf 1640) γ = ((1640 : ℤ) - 1) * (1640 : ℤ) ^ (2 * t))
    (hR : ((1640 : ℤ) - 1) ∣ phi ((1640 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1640 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1640)
    (hCBp : (328 : ℤ) ^ (2 * t) ∣ polyA 1640 CB) (hCBc : (328 : ℤ) ∣ CB - root0 1640)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (328 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1640 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 56 = 8 := by
    have h8 : Nat.gcd (8 * t) 56 = 8 * Nat.gcd t 7 := by
      rw [show 56 = 8 * 7 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 7 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 7 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 7
      have hdvd_m : g0 ∣ 7 := Nat.gcd_dvd_right t 7
      have hle : g0 ≤ 7 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 7 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  exact h2_gcd_nonprincipal_kill_core (y := 1640) (A := 5) (B := 328) (d := 56) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hcase
        (ψ0 := ⟨-5398608517911753401, 25958967539037456⟩) (Cd := 879859351205273142891551578184059097721) (Cg := 113346)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨557835649762165936449801693114997585076, by norm_num [polyA, rOf, sOf]⟩ ⟨175971870241054628578310315636811819380, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨16458127659218935, by norm_num [phi]⟩
        ⟨32894, by norm_num [polyA, rOf, sOf]⟩ ⟨22505, by norm_num [root0, alphaBar]⟩ np_1640_5_8

theorem hard13_1640_5_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1640 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1640 : ℤ) + 1) = 4 * (1640 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1640 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1640)
    (hCBp : (328 : ℤ) ^ (2 * t) ∣ polyA 1640 CB) (hCBc : (328 : ℤ) ∣ CB - root0 1640)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1640 x))
    (hB : (328 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1640 CB) (gammaElt 1640 x)) : False :=
  hard13_1640_5_core ht ht2520 hsol (Or.inl (gammaElt_y 1640 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1640 x; have hy1 := gammaElt_y 1640 x
       rw [show rOf 1640 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1640_5_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1640 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1640 : ℤ) + 1) = 4 * (1640 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1640 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1640)
    (hCBp : (328 : ℤ) ^ (2 * t) ∣ polyA 1640 CB) (hCBc : (328 : ℤ) ∣ CB - root0 1640)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1640 CA) (gammaElt 1640 x))
    (hB : (328 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1640 x)) : False :=
  hard13_1640_5_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1640) (gammaElt 1640 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1640 x; have hy1 := gammaElt_y 1640 x
       rw [show rOf 1640 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1640 - conjRoot 1640 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1892_11_8 :
    ¬ (modIdeal 1892 (11 ^ 8) (pow_pos (by omega : 0 < 11) 8) 48077393
      (by exact_mod_cast (⟨10783018, by norm_num [polyA, rOf, sOf]⟩ : (11 : ℤ) ^ 8 ∣ polyA 1892 48077393))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1892) (KN := 11 ^ 8) (JN := 658) (CJ := 116)
    (by omega) (pow_pos (by omega : 0 < 11) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨10783018, by norm_num [polyA, rOf, sOf]⟩ : (11 : ℤ) ^ 8 ∣ polyA 1892 48077393))
    ⟨4099, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨332200, -107⟩) (τ2 := ⟨-74506, 24⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨486, by norm_num [phi]⟩
    (by rw [show rOf 1892 = 1 by decide, show sOf 1892 = 2683802 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-109, by norm_num [phi]⟩

theorem hard13_1892_11_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1892 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1892 : ℤ) + 1) = 4 * (1892 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1892) (sOf 1892) γ = ((1892 : ℤ) - 1) * (1892 : ℤ) ^ (2 * t))
    (hR : ((1892 : ℤ) - 1) ∣ phi ((1892 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (11 : ℤ) ^ (2 * t) ∣ polyA 1892 CA) (hCAc : (11 : ℤ) ∣ CA - root0 1892)
    (hCBp : (172 : ℤ) ^ (2 * t) ∣ polyA 1892 CB) (hCBc : (172 : ℤ) ∣ CB - root0 1892)
    (hA : (11 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (172 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1892 CB) γ) : False := by
  have hcase : (Nat.gcd (8 * t) 344 = 8) ∨ ∃ ℓ, t = 43 * (2 * ℓ + 1) := by
    have h8 : Nat.gcd (8 * t) 344 = 8 * Nat.gcd t 43 := by
      rw [show 344 = 8 * 43 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 43 ∣ t
    · right
      obtain ⟨k, hk⟩ := hm0
      exact ⟨(k - 1) / 2, by omega⟩
    · left
      set g0 := Nat.gcd t 43 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 43
      have hdvd_m : g0 ∣ 43 := Nat.gcd_dvd_right t 43
      have hle : g0 ≤ 43 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 43 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with hgcd | ⟨ℓ, ht_eq⟩
  · exact h2_gcd_nonprincipal_kill_core (y := 1892) (A := 11) (B := 172) (d := 344) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) hgcd
        (ψ0 := ⟨76299114277254942100240636718104893307100168167477477296856414378979788559004660315619937343327561957969741378928054204898884131498389612860347144098223017106207414592505742428923, -65530271078321794897979575737144599191668043435257856851964801968538700983464174367369152369084440268286734738230109714441105529789350911942630347848954434875778323786432548072⟩) (Cd := 6871196248866862562821234958240940807313170900332101655828507028492021215206518235951715313406684146236448347551359239247147965998075163416232135103050891482062782492645593672195476717379949609066782399491068023569456231968574284106658416342347419924881436782370336908646870535329793016188537053587289629619147639139642862886973733534864885466105507589758239) (Cg := 48077393)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨2722582262960880744292716116798573383229238716502894876616018854056070571668772603578588594529080639652531089642042326285612319531912881468631819332638857743160497300488572814749789859940591102385477231455106313883842032440456749907711972374299807525975401808668070140197769775333955443082446716530089669202154744298484530482339367070781130872562611917249724, by norm_num [polyA, rOf, sOf]⟩ ⟨624654204442442051165566814385540073392106445484736514166227911681092837746047112359246846673334922385131667959214476295195269636188651219657466827550081043823889317513235788381406974307268146278798399953733456688132384724415844009696219667486129084080130616579121537149715503211799365108048823053389966329013421739967532989724884866805898678736864326341572, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-25965137257472361708866878524574203847912948478999220889236464493605468859739254880432437160504559930392935300758876927490266723758287990086331237662798701764549795666841205885, by norm_num [phi]⟩
        ⟨10783018, by norm_num [polyA, rOf, sOf]⟩ ⟨4370586, by norm_num [root0, alphaBar]⟩ np_1892_11_8
  · obtain ⟨ζ, hζN, hγ_eq⟩ := h2_ruleB_collapse_core (y := 1892) (A := 11) (B := 172) (m := 43) (ℓ := ℓ)
        (by omega) (by decide) (by norm_num) (by decide) (by omega) ht_eq
        (η0 := ⟨14024320033213025488355273394363488633378330562332947718800553806158096701342209608929882069, -4418655122982382110316951007422265935863041075627852014993101535516822925703799577014422⟩) (ψ0 := ⟨76299114277254942100240636718104893307100168167477477296856414378979788559004660315619937343327561957969741378928054204898884131498389612860347144098223017106207414592505742428923, -65530271078321794897979575737144599191668043435257856851964801968538700983464174367369152369084440268286734738230109714441105529789350911942630347848954434875778323786432548072⟩)
        (Ψ := ⟨29823562663193752593563494784627271580065895685665446815555115790035781043281002568932834812641800363075338947356135851850816902320925290108102, 11352800091609468876057231782523838206235112050399554275441904930554098734625092190675086709527721283480187054463175246376333168537636320275⟩) (Φ := ⟨287435324009455245104669643090965258727251041565935581670543592102598033624509015155261665913346645182329062942872436586659312058594432421015536752131166690500366217111940964612816320204466413146132911925814998722809183753501559219739014907476082824262713170571744716271657754802494, 358165402400620617655896878007296662075909761907382593348247685557786350944761647887426548121719067923637347157156508249928826959969308855433766201147579429601033788686524653679573579846157517616701534059241694462151345906055757913884478954343982956137833508011579081631134248975⟩)
        (C4m := 30818069856966694492309470168129324921794114062036710057795472147996277598771022340869649431043234637380218597103088746588979588492191266796370330205560461762273221766957091357431) (C8m := 6871196248866862562821234958240940807313170900332101655828507028492021215206518235951715313406684146236448347551359239247147965998075163416232135103050891482062782492645593672195476717379949609066782399491068023569456231968574284106658416342347419924881436782370336908646870535329793016188537053587289629619147639139642862886973733534864885466105507589758239)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨7212220953942887605908133061463525757965171597925777805027582263419185295826373158376374303509941690898778254284409293885050418792334909257011994361663014848532357131977401120692, by norm_num [polyA, rOf, sOf]⟩ ⟨2801642714269699499300860924375393174708555823821519096163224740726934327161002030988149948276657694307292599736644431508089053499290115163306393655050951069297565615177917396044, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨5205855254823739826544388017631954023295554576831834855958265337683332741209103759425827, by norm_num [phi]⟩ ⟨-1034078941806815042559328016687639432990584756895300397889315131544467931465540920168853, by norm_num [phi]⟩
        ⟨2722582262960880744292716116798573383229238716502894876616018854056070571668772603578588594529080639652531089642042326285612319531912881468631819332638857743160497300488572814749789859940591102385477231455106313883842032440456749907711972374299807525975401808668070140197769775333955443082446716530089669202154744298484530482339367070781130872562611917249724, by norm_num [polyA, rOf, sOf]⟩ ⟨624654204442442051165566814385540073392106445484736514166227911681092837746047112359246846673334922385131667959214476295195269636188651219657466827550081043823889317513235788381406974307268146278798399953733456688132384724415844009696219667486129084080130616579121537149715503211799365108048823053389966329013421739967532989724884866805898678736864326341572, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-25965137257472361708866878524574203847912948478999220889236464493605468859739254880432437160504559930392935300758876927490266723758287990086331237662798701764549795666841205885, by norm_num [phi]⟩
        (by rw [show rOf 1892 = 1 by decide, show sOf 1892 = 2683802 by decide, show alphaElt 1892 = ⟨946, 1⟩ by decide]; decide +kernel)
        (by rw [show rOf 1892 = 1 by decide, show sOf 1892 = 2683802 by decide, show alphaElt 1892 = ⟨946, 1⟩ by decide]; decide +kernel)
    exact ruleB_gcd_kill (a := 1892) (ℓ := ℓ) (by omega) (g := 11352800091609468876057231782523838206235112050399554275441904930554098734625092190675086709527721283480187054463175246376333168537636320275) (by omega)
        ⟨1, by norm_num⟩ ⟨31548639939967802567955074987327904282569025110196347533255247744580706602483675425730483718663737941530490788877173389184563795774927666069, by norm_num⟩ hγy hζN hγ_eq

theorem hard13_1892_11_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1892 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1892 : ℤ) + 1) = 4 * (1892 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (11 : ℤ) ^ (2 * t) ∣ polyA 1892 CA) (hCAc : (11 : ℤ) ∣ CA - root0 1892)
    (hCBp : (172 : ℤ) ^ (2 * t) ∣ polyA 1892 CB) (hCBc : (172 : ℤ) ∣ CB - root0 1892)
    (hA : (11 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1892 x))
    (hB : (172 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1892 CB) (gammaElt 1892 x)) : False :=
  hard13_1892_11_core ht ht2520 hsol (Or.inl (gammaElt_y 1892 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1892 x; have hy1 := gammaElt_y 1892 x
       rw [show rOf 1892 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1892_11_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1892 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1892 : ℤ) + 1) = 4 * (1892 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (11 : ℤ) ^ (2 * t) ∣ polyA 1892 CA) (hCAc : (11 : ℤ) ∣ CA - root0 1892)
    (hCBp : (172 : ℤ) ^ (2 * t) ∣ polyA 1892 CB) (hCBc : (172 : ℤ) ∣ CB - root0 1892)
    (hA : (11 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1892 CA) (gammaElt 1892 x))
    (hB : (172 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1892 x)) : False :=
  hard13_1892_11_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1892) (gammaElt 1892 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1892 x; have hy1 := gammaElt_y 1892 x
       rw [show rOf 1892 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1892 - conjRoot 1892 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1980_4_8 :
    ¬ (modIdeal 1980 (4 ^ 8) (pow_pos (by omega : 0 < 4) 8) 33679
      (by exact_mod_cast (⟨17352, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 8 ∣ polyA 1980 33679))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1980) (KN := 4 ^ 8) (JN := 230) (CJ := 125)
    (by omega) (pow_pos (by omega : 0 < 4) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨17352, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 8 ∣ polyA 1980 33679))
    ⟨12847, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨1820, 2⟩) (τ2 := ⟨-1025, -1⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨9, by norm_num [phi]⟩
    (by rw [show rOf 1980 = 1 by decide, show sOf 1980 = 2939310 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-5, by norm_num [phi]⟩

private theorem np_1980_4_136 :
    ¬ (modIdeal 1980 (4 ^ 136) (pow_pos (by omega : 0 < 4) 136) 2070301611916566953494244429238144260046650837368474910421524285203910998925804431
      (by exact_mod_cast (⟨564817858592865166763233970256487277481062859189546284964904415405567141035611090, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 136 ∣ polyA 1980 2070301611916566953494244429238144260046650837368474910421524285203910998925804431))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1980) (KN := 4 ^ 136) (JN := 300) (CJ := 91)
    (by omega) (pow_pos (by omega : 0 < 4) 136) (by omega) (by norm_num)
    (by exact_mod_cast (⟨564817858592865166763233970256487277481062859189546284964904415405567141035611090, by norm_num [polyA, rOf, sOf]⟩ : (4 : ℤ) ^ 136 ∣ polyA 1980 2070301611916566953494244429238144260046650837368474910421524285203910998925804431))
    ⟨9825, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-1410259422689343252401573378055331364963288, -312636371354686569192867965542453898932⟩) (τ2 := ⟨384745731056265849795637379478919121962013, 85293178911901514026891207966939852357⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-4795697774942065767327081209732315565887, by norm_num [phi]⟩
    (by rw [show rOf 1980 = 1 by decide, show sOf 1980 = 2939310 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨1308358034457496291906948264679702161755, by norm_num [phi]⟩

theorem hard13_1980_4_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1980) (sOf 1980) γ = ((1980 : ℤ) - 1) * (1980 : ℤ) ^ (2 * t))
    (hR : ((1980 : ℤ) - 1) ∣ phi ((1980 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1980)
    (hCBp : (495 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (495 : ℤ) ∣ CB - root0 1980)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (495 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 952 = 8 ∨ Nat.gcd (8 * t) 952 = 136 := by
    have h8 : Nat.gcd (8 * t) 952 = 8 * Nat.gcd t 119 := by
      rw [show 952 = 8 * 119 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 119 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 119 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 119
      have hdvd_m : g0 ∣ 119 := Nat.gcd_dvd_right t 119
      have hle : g0 ≤ 119 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 119 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with h0 | h1
  · exact h2_gcd_nonprincipal_kill_core (y := 1980) (A := 4) (B := 495) (d := 952) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨20444469286675748260494475659444617434590812843441187366993057632899221081525475123203628609917706937878586055964134941914183276440007968885701390469321770006186074723644769882340969669227800668547863566202151194813445405364527502220929032252813869992221773586761521085848125418739503529, -18733664106936390373361622111466259468869921793047644419723189800740967633471578100045058382390744277315838689619745117591972216224932325886036392652446782588181498489863947736626444619983981534327805158462719584851805214060303696172152956146383403054374411462290662689302503517199175⟩) (Cd := 405565134363787594051897825738816329857491206904176314660648223620862335730144877046403681713198792259243432218777608666933017600785347836296043674639681175363199162744621813541102637201577528093265815186864416988933469806720231368862796133156868753848164675458932896614930869726859926916205768931669996576690755061645434828477938627422888505580322347409331983114315635902213718269990020921732572836241143510327079358678300703636844460099076315773257787909363505358383628821878601314113537099841892009380610894537098715982182812163452734281923730478025761754167690741187471) (Cg := 33679)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨113503559351103670775945920505969622848413938581534351089845541629359187781407624683156949303052178444722942830723281876054922396059003089206028531722197644587157219531682868658509048379980480545137817484882327136292057904831680245786657794435218993383519540239100243617765468788139141068347643873222131672280443268375978670401296011264623158777400205043518045460228274582055711510895115054563722014707091806052539765701194709928089066280831097265823598254024988740243616868467740084956082885959295349696644671083810082819944459043317300402479417543406975344821511268878605, by norm_num [polyA, rOf, sOf]⟩ ⟨101391283590946898512974456434704082464372801726044078665162055905215583932536219261600920428299698064810858054694402166733254400196336959074010918659920293840799790686155453385275659300394382023316453796716104247233367451680057842215699033289217188462041168864733224153732717431714981729051442232917499144172688765411358707119484656855722126395080586852332995778578908975553429567497505230433143209060285877581769839669575175909211115024769078943314446977340876339595907205469650328528384274960473002345152723634274678995545703040863183570480932619506440438541922685296620, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-5242900278301519506165184671692382449341895252684042605627510158481441773147067853148159653613632279959627075120037284676915123565860794447950738543518773831434018908076733059615241170370921625959259004938138792221206960323166983928859246616270986819736078617821749759837882610045556, by norm_num [phi]⟩
        ⟨17352, by norm_num [polyA, rOf, sOf]⟩ ⟨8172, by norm_num [root0, alphaBar]⟩ np_1980_4_8
  · exact h2_gcd_nonprincipal_kill_core (y := 1980) (A := 4) (B := 495) (d := 952) (g := 136)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨20444469286675748260494475659444617434590812843441187366993057632899221081525475123203628609917706937878586055964134941914183276440007968885701390469321770006186074723644769882340969669227800668547863566202151194813445405364527502220929032252813869992221773586761521085848125418739503529, -18733664106936390373361622111466259468869921793047644419723189800740967633471578100045058382390744277315838689619745117591972216224932325886036392652446782588181498489863947736626444619983981534327805158462719584851805214060303696172152956146383403054374411462290662689302503517199175⟩) (Cd := 405565134363787594051897825738816329857491206904176314660648223620862335730144877046403681713198792259243432218777608666933017600785347836296043674639681175363199162744621813541102637201577528093265815186864416988933469806720231368862796133156868753848164675458932896614930869726859926916205768931669996576690755061645434828477938627422888505580322347409331983114315635902213718269990020921732572836241143510327079358678300703636844460099076315773257787909363505358383628821878601314113537099841892009380610894537098715982182812163452734281923730478025761754167690741187471) (Cg := 2070301611916566953494244429238144260046650837368474910421524285203910998925804431)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨113503559351103670775945920505969622848413938581534351089845541629359187781407624683156949303052178444722942830723281876054922396059003089206028531722197644587157219531682868658509048379980480545137817484882327136292057904831680245786657794435218993383519540239100243617765468788139141068347643873222131672280443268375978670401296011264623158777400205043518045460228274582055711510895115054563722014707091806052539765701194709928089066280831097265823598254024988740243616868467740084956082885959295349696644671083810082819944459043317300402479417543406975344821511268878605, by norm_num [polyA, rOf, sOf]⟩ ⟨101391283590946898512974456434704082464372801726044078665162055905215583932536219261600920428299698064810858054694402166733254400196336959074010918659920293840799790686155453385275659300394382023316453796716104247233367451680057842215699033289217188462041168864733224153732717431714981729051442232917499144172688765411358707119484656855722126395080586852332995778578908975553429567497505230433143209060285877581769839669575175909211115024769078943314446977340876339595907205469650328528384274960473002345152723634274678995545703040863183570480932619506440438541922685296620, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨-5242900278301519506165184671692382449341895252684042605627510158481441773147067853148159653613632279959627075120037284676915123565860794447950738543518773831434018908076733059615241170370921625959259004938138792221206960323166983928859246616270986819736078617821749759837882610045556, by norm_num [phi]⟩
        ⟨564817858592865166763233970256487277481062859189546284964904415405567141035611090, by norm_num [polyA, rOf, sOf]⟩ ⟨517575402979141738373561107309536065011662709342118727605381071300977749731450860, by norm_num [root0, alphaBar]⟩ np_1980_4_136

theorem hard13_1980_4_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1980)
    (hCBp : (495 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (495 : ℤ) ∣ CB - root0 1980)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1980 x))
    (hB : (495 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) (gammaElt 1980 x)) : False :=
  hard13_1980_4_core ht ht2520 hsol (Or.inl (gammaElt_y 1980 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1980 x; have hy1 := gammaElt_y 1980 x
       rw [show rOf 1980 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1980_4_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (4 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (4 : ℤ) ∣ CA - root0 1980)
    (hCBp : (495 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (495 : ℤ) ∣ CB - root0 1980)
    (hA : (4 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CA) (gammaElt 1980 x))
    (hB : (495 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1980 x)) : False :=
  hard13_1980_4_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1980) (gammaElt 1980 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1980 x; have hy1 := gammaElt_y 1980 x
       rw [show rOf 1980 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1980 - conjRoot 1980 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1980_36_8 :
    ¬ (modIdeal 1980 (36 ^ 8) (pow_pos (by omega : 0 < 36) 8) 1992496874383
      (by exact_mod_cast (⟨1407263071861, by norm_num [polyA, rOf, sOf]⟩ : (36 : ℤ) ^ 8 ∣ polyA 1980 1992496874383))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1980) (KN := 36 ^ 8) (JN := 121) (CJ := 99)
    (by omega) (pow_pos (by omega : 0 < 36) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨1407263071861, by norm_num [polyA, rOf, sOf]⟩ : (36 : ℤ) ^ 8 ∣ polyA 1980 1992496874383))
    ⟨24372, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-3142458, -10619⟩) (τ2 := ⟨2219459, 7500⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-34659, by norm_num [phi]⟩
    (by rw [show rOf 1980 = 1 by decide, show sOf 1980 = 2939310 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨24479, by norm_num [phi]⟩

private theorem np_1980_36_136 :
    ¬ (modIdeal 1980 (36 ^ 136) (pow_pos (by omega : 0 < 36) 136) 10844364228438476103093102814775044636963666134950562259102151759370401420282308687348015215167172737203403991084899337613133819084552101296401932390400382753969959018242472624629156504888588215740670434417869711
      (by exact_mod_cast (⟨2589811095352257336632876549009003303834604678221526878331882687470057986487346531674231553387962955587719578482627297812226836556261224004232294117725214994156273064726669454204511915366091084818364035420633295, by norm_num [polyA, rOf, sOf]⟩ : (36 : ℤ) ^ 136 ∣ polyA 1980 10844364228438476103093102814775044636963666134950562259102151759370401420282308687348015215167172737203403991084899337613133819084552101296401932390400382753969959018242472624629156504888588215740670434417869711))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1980) (KN := 36 ^ 136) (JN := 524) (CJ := 303)
    (by omega) (pow_pos (by omega : 0 < 36) 136) (by omega) (by norm_num)
    (by exact_mod_cast (⟨2589811095352257336632876549009003303834604678221526878331882687470057986487346531674231553387962955587719578482627297812226836556261224004232294117725214994156273064726669454204511915366091084818364035420633295, by norm_num [polyA, rOf, sOf]⟩ : (36 : ℤ) ^ 136 ∣ polyA 1980 10844364228438476103093102814775044636963666134950562259102151759370401420282308687348015215167172737203403991084899337613133819084552101296401932390400382753969959018242472624629156504888588215740670434417869711))
    ⟨5784, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-34466830412983678852795652427969047185424552795885773653709418925230357015012183378375055641181757232874696, -87692522396318969225447136448412940090075106485074100938114848799735789649247717995834979578508379482748⟩) (τ2 := ⟨8231241402892554594891902557991599854716047435146015656376949705666978013481894158957973799883918206477351, 20942404985424881278117660524728100822578281744132036111007787585031608333256222652157180012317255484819⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-116484092937153294900965906053126274871597919963479439385416446777767750531935576204414226056240069114785, by norm_num [phi]⟩
    (by rw [show rOf 1980 = 1 by decide, show sOf 1980 = 2939310 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨27818301743275369507941896368290485503735241991637447706130361343380830798584980195728243022168027897667, by norm_num [phi]⟩

theorem hard13_1980_36_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1980) (sOf 1980) γ = ((1980 : ℤ) - 1) * (1980 : ℤ) ^ (2 * t))
    (hR : ((1980 : ℤ) - 1) ∣ phi ((1980 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (36 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (36 : ℤ) ∣ CA - root0 1980)
    (hCBp : (55 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (55 : ℤ) ∣ CB - root0 1980)
    (hA : (36 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (55 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 952 = 8 ∨ Nat.gcd (8 * t) 952 = 136 := by
    have h8 : Nat.gcd (8 * t) 952 = 8 * Nat.gcd t 119 := by
      rw [show 952 = 8 * 119 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 119 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 119 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 119
      have hdvd_m : g0 ∣ 119 := Nat.gcd_dvd_right t 119
      have hle : g0 ≤ 119 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 119 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with h0 | h1
  · exact h2_gcd_nonprincipal_kill_core (y := 1980) (A := 36) (B := 55) (d := 952) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨260554381153308576988631838617898197716405862727171173145132896985650172808015569334052334112713348028438994558123461515307782504084828954706838441403287020193686232792420256934931376433799698574557213360588548863473760521221579284459281496985277603149724372453624152378151109512450211952129495071197951738427477227223989238178541075980134397145196599069864551027269137442221783389772981641933937651893117561113470470657310982654743600944252748496012441371890195271986382100948513530027305000463636128304586328634863267754072842746412564205238245383619634438348512595432139348386168279252771670010433963060517315165754619667410087902243255274072536928887335889723555866078142754174749534457718847574266892815237457023575894841718878556399551, 335126687685438031138360673948576174812715853217055395276639642834098480066250996331506342811229959005949585376442846874899168995174543130840177536823696875863300755143765800010424636380021653231635734957024698306511520008714955256445987820582663373510306641477938932164109341547683768213692389447033841293567022535353336863439593092761625958867554690088247889651004540243040843472608634266119461186609617284628296062117238482021132786002571495090307363262550564447140778050539053926802610275864206477147352419752342054099619020988932917618821312286006126833986973460217488473624598237320207586482851046115488175121109413960186875251928971918377735991404301724174790507849593734836023530203232044093010803665968978398023799630182785531695⟩) (Cd := 106653647576059531709348089148812388473856269579032979363575122393501272117033353461661022913513843143630931035032078340083575020918237674848917676288423528120907353752409860968073731033022007243718579384768729725397676512060935667912318289056165344931054497204943449940774964989156451364684296070247542256657316218485153946857912011985159968669785016466939977477358897451114068772643284904082206995748328969493181089698414021535731022076606018937924141327752312815677836415729035992057232225105864642962652384396264150578337436480955035838130363394197388866636181375524424034715519363929827797355771345403801856472882505222603668002009122866884849185843899192055288936466697251886250335056051481015843313170578153499077702668512735328492825633044506345396849688508042770396272059600970155101457716112960099522092052322355245168292417486512197232867777580799033730694956848831489412686375065139845332868836268303092309518214551198103107440263817122185251377550855545567679934184502635662837533702213586538773661667955885595909564395520131503506244668253909711982192506596245830585518137646884711409533266415776830816068842595247054522195555814007920728174309566965286626134988344890622790560848270701729499832172490382249762162560607344918433349796857098855996192441429962463926835665985095530997818313900445400027000179306031887943077803959472380557253760466105619662866696835258191210997609152157213486778981801982160311238169607459983211499814411046918318046529783954869210088335) (Cg := 1992496874383)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨28573977310479565931832190153042369360602641332597417352254133492006630398364005756358354462861515495981825947392306292536766101496659308049340231481331894036683635153790165287122124010902529423389999680812439398220870950385980202129056876133269296956586285593092134684514913720642598925940010285689482876079141583167395910668450545063904684992769156707518458860611544308755290267850396543530028917508874733619875804926593644020133618870635663706847301382422910368834593487868411973099751179973269094711798761930289770499139131281511950644305718229151652497374985211481776109606143118190866266561221305996205323381518917860765055776439262233421108662373098570811242549694928102830161951016715462092315072883535833064489707565386296934632048282899307320878571312199236896414130430535633153064060087089999229477926097402215498881169804726688694968837678893830428404413611556661019904017424505358291369468789606862828897469740988523352013853173190237669171901233179887882620062708381378508153624291309067433288967396333991702118762376295883730920757147599960882760819361234107128024840425456780711892927539445879393270291208875820328010360606179086839529611574662066865284993934958486311840896874157742211704451889849646309955991606150278511890365226962962912052364084599598309969954592946379475746146599081836879291609710459551172649730531833614473702666814073811788840110564427823245746850883485530032772551917879231375067478678367629195196120795634685859051892748758710040790499825, by norm_num [polyA, rOf, sOf]⟩ ⟨2962601321557209214148558031911455235384896377195360537877086733152813114362037596157250636486495642878636973195335509446765972803284379856914379896900653558914093159789162804668714750917277978992182760688020270149935458668359324108675508029337926248084847144581762498354860138587679204574563779729098396018258783846809831857164222555143332463049583790748332707704413818086501910351202358446727972104120249152588363602733722820436972835461278303831226147993119800435495455992473222001589784030718462304518121788785115293842706568915417662170287872061038579628782815986789556519875537886939661037660315150105607124246736256183435222278031190746801366273441644223758026012963812552395842640445874472662314254738282041641047296347575981347022934251236287372134713569667854733229779433360282086151603225360002764502557008954312365785900485736449923135216043911084270297082134689763594796843751809440148135245451897308119708839293088836197428896217142282923649376412654043546664838458406546189931491728155181632601712998774599886376788764448097319617907451497491999505347405451273071819948267969019761375924067104911967113023405423529292283209883722442242449286376860146850725971898469183966404468007519492486106449235843951382282293350204025512037494357141634888783123373054512886856546277363764749939397608345705556305560536278663553974383443318677237701493346280711657301852689868283089194378032004367041299416161166171119756615822429443978097217066973525508834625827332079700280204, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨89785043340696526205757697106951753932832283616589322642486711648405013861188949449099573965396324132998609606044863002985942002257927448593961530451073155101142106664868960207654636459209246900847605287410330567699204202444561956860395132155448974747320982403216380385396604848355135783347816051411739347439873136157952244629910784978831532194818202324631497055366179271279944387677104964081629581759344138086799705698968635747348282544299837998933121134126758005204929603130342838196933470489499501493287313009223121732457570567517370049222382164768664003900162280503638835698365894187284694118050758781902135819727771680419263341623007031009841540956118971707258193842426105092681934631727291727597864656825724537841890388809185431856, by norm_num [phi]⟩
        ⟨1407263071861, by norm_num [polyA, rOf, sOf]⟩ ⟨55347135372, by norm_num [root0, alphaBar]⟩ np_1980_36_8
  · exact h2_gcd_nonprincipal_kill_core (y := 1980) (A := 36) (B := 55) (d := 952) (g := 136)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨260554381153308576988631838617898197716405862727171173145132896985650172808015569334052334112713348028438994558123461515307782504084828954706838441403287020193686232792420256934931376433799698574557213360588548863473760521221579284459281496985277603149724372453624152378151109512450211952129495071197951738427477227223989238178541075980134397145196599069864551027269137442221783389772981641933937651893117561113470470657310982654743600944252748496012441371890195271986382100948513530027305000463636128304586328634863267754072842746412564205238245383619634438348512595432139348386168279252771670010433963060517315165754619667410087902243255274072536928887335889723555866078142754174749534457718847574266892815237457023575894841718878556399551, 335126687685438031138360673948576174812715853217055395276639642834098480066250996331506342811229959005949585376442846874899168995174543130840177536823696875863300755143765800010424636380021653231635734957024698306511520008714955256445987820582663373510306641477938932164109341547683768213692389447033841293567022535353336863439593092761625958867554690088247889651004540243040843472608634266119461186609617284628296062117238482021132786002571495090307363262550564447140778050539053926802610275864206477147352419752342054099619020988932917618821312286006126833986973460217488473624598237320207586482851046115488175121109413960186875251928971918377735991404301724174790507849593734836023530203232044093010803665968978398023799630182785531695⟩) (Cd := 106653647576059531709348089148812388473856269579032979363575122393501272117033353461661022913513843143630931035032078340083575020918237674848917676288423528120907353752409860968073731033022007243718579384768729725397676512060935667912318289056165344931054497204943449940774964989156451364684296070247542256657316218485153946857912011985159968669785016466939977477358897451114068772643284904082206995748328969493181089698414021535731022076606018937924141327752312815677836415729035992057232225105864642962652384396264150578337436480955035838130363394197388866636181375524424034715519363929827797355771345403801856472882505222603668002009122866884849185843899192055288936466697251886250335056051481015843313170578153499077702668512735328492825633044506345396849688508042770396272059600970155101457716112960099522092052322355245168292417486512197232867777580799033730694956848831489412686375065139845332868836268303092309518214551198103107440263817122185251377550855545567679934184502635662837533702213586538773661667955885595909564395520131503506244668253909711982192506596245830585518137646884711409533266415776830816068842595247054522195555814007920728174309566965286626134988344890622790560848270701729499832172490382249762162560607344918433349796857098855996192441429962463926835665985095530997818313900445400027000179306031887943077803959472380557253760466105619662866696835258191210997609152157213486778981801982160311238169607459983211499814411046918318046529783954869210088335) (Cg := 10844364228438476103093102814775044636963666134950562259102151759370401420282308687348015215167172737203403991084899337613133819084552101296401932390400382753969959018242472624629156504888588215740670434417869711)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨28573977310479565931832190153042369360602641332597417352254133492006630398364005756358354462861515495981825947392306292536766101496659308049340231481331894036683635153790165287122124010902529423389999680812439398220870950385980202129056876133269296956586285593092134684514913720642598925940010285689482876079141583167395910668450545063904684992769156707518458860611544308755290267850396543530028917508874733619875804926593644020133618870635663706847301382422910368834593487868411973099751179973269094711798761930289770499139131281511950644305718229151652497374985211481776109606143118190866266561221305996205323381518917860765055776439262233421108662373098570811242549694928102830161951016715462092315072883535833064489707565386296934632048282899307320878571312199236896414130430535633153064060087089999229477926097402215498881169804726688694968837678893830428404413611556661019904017424505358291369468789606862828897469740988523352013853173190237669171901233179887882620062708381378508153624291309067433288967396333991702118762376295883730920757147599960882760819361234107128024840425456780711892927539445879393270291208875820328010360606179086839529611574662066865284993934958486311840896874157742211704451889849646309955991606150278511890365226962962912052364084599598309969954592946379475746146599081836879291609710459551172649730531833614473702666814073811788840110564427823245746850883485530032772551917879231375067478678367629195196120795634685859051892748758710040790499825, by norm_num [polyA, rOf, sOf]⟩ ⟨2962601321557209214148558031911455235384896377195360537877086733152813114362037596157250636486495642878636973195335509446765972803284379856914379896900653558914093159789162804668714750917277978992182760688020270149935458668359324108675508029337926248084847144581762498354860138587679204574563779729098396018258783846809831857164222555143332463049583790748332707704413818086501910351202358446727972104120249152588363602733722820436972835461278303831226147993119800435495455992473222001589784030718462304518121788785115293842706568915417662170287872061038579628782815986789556519875537886939661037660315150105607124246736256183435222278031190746801366273441644223758026012963812552395842640445874472662314254738282041641047296347575981347022934251236287372134713569667854733229779433360282086151603225360002764502557008954312365785900485736449923135216043911084270297082134689763594796843751809440148135245451897308119708839293088836197428896217142282923649376412654043546664838458406546189931491728155181632601712998774599886376788764448097319617907451497491999505347405451273071819948267969019761375924067104911967113023405423529292283209883722442242449286376860146850725971898469183966404468007519492486106449235843951382282293350204025512037494357141634888783123373054512886856546277363764749939397608345705556305560536278663553974383443318677237701493346280711657301852689868283089194378032004367041299416161166171119756615822429443978097217066973525508834625827332079700280204, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨89785043340696526205757697106951753932832283616589322642486711648405013861188949449099573965396324132998609606044863002985942002257927448593961530451073155101142106664868960207654636459209246900847605287410330567699204202444561956860395132155448974747320982403216380385396604848355135783347816051411739347439873136157952244629910784978831532194818202324631497055366179271279944387677104964081629581759344138086799705698968635747348282544299837998933121134126758005204929603130342838196933470489499501493287313009223121732457570567517370049222382164768664003900162280503638835698365894187284694118050758781902135819727771680419263341623007031009841540956118971707258193842426105092681934631727291727597864656825724537841890388809185431856, by norm_num [phi]⟩
        ⟨2589811095352257336632876549009003303834604678221526878331882687470057986487346531674231553387962955587719578482627297812226836556261224004232294117725214994156273064726669454204511915366091084818364035420633295, by norm_num [polyA, rOf, sOf]⟩ ⟨301232339678846558419252855965973462137879614859737840530615326649177817230064130204111533754643687144538999752358314933698161641237558369344498121955566187610276639395624239573032125135794117103907512067163020, by norm_num [root0, alphaBar]⟩ np_1980_36_136

theorem hard13_1980_36_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (36 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (36 : ℤ) ∣ CA - root0 1980)
    (hCBp : (55 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (55 : ℤ) ∣ CB - root0 1980)
    (hA : (36 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1980 x))
    (hB : (55 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) (gammaElt 1980 x)) : False :=
  hard13_1980_36_core ht ht2520 hsol (Or.inl (gammaElt_y 1980 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1980 x; have hy1 := gammaElt_y 1980 x
       rw [show rOf 1980 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1980_36_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (36 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (36 : ℤ) ∣ CA - root0 1980)
    (hCBp : (55 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (55 : ℤ) ∣ CB - root0 1980)
    (hA : (36 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CA) (gammaElt 1980 x))
    (hB : (55 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1980 x)) : False :=
  hard13_1980_36_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1980) (gammaElt 1980 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1980 x; have hy1 := gammaElt_y 1980 x
       rw [show rOf 1980 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1980 - conjRoot 1980 CB = CB by dsimp [conjRoot]; ring]; exact hB)

private theorem np_1980_5_8 :
    ¬ (modIdeal 1980 (5 ^ 8) (pow_pos (by omega : 0 < 5) 8) 165091
      (by exact_mod_cast (⟨69780, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 1980 165091))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1980) (KN := 5 ^ 8) (JN := 1044) (CJ := 531)
    (by omega) (pow_pos (by omega : 0 < 5) 8) (by omega) (by norm_num)
    (by exact_mod_cast (⟨69780, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 8 ∣ polyA 1980 165091))
    ⟨3085, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨16245, -7⟩) (τ2 := ⟨-6813, 3⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨12, by norm_num [phi]⟩
    (by rw [show rOf 1980 = 1 by decide, show sOf 1980 = 2939310 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨-5, by norm_num [phi]⟩

private theorem np_1980_5_136 :
    ¬ (modIdeal 1980 (5 ^ 136) (pow_pos (by omega : 0 < 5) 136) 83495529442900310426138330482606202784428618314323857717802351220581158014672380664510691571341
      (by exact_mod_cast (⟨60730360077385795695982659533311361638529782758865723704025840785284550201779718176307899196938, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 136 ∣ polyA 1980 83495529442900310426138330482606202784428618314323857717802351220581158014672380664510691571341))).IsPrincipal :=
  nonprincipal_modIdeal_of_reduced (a := 1980) (KN := 5 ^ 136) (JN := 300) (CJ := 210)
    (by omega) (pow_pos (by omega : 0 < 5) 136) (by omega) (by norm_num)
    (by exact_mod_cast (⟨60730360077385795695982659533311361638529782758865723704025840785284550201779718176307899196938, by norm_num [polyA, rOf, sOf]⟩ : (5 : ℤ) ^ 136 ∣ polyA 1980 83495529442900310426138330482606202784428618314323857717802351220581158014672380664510691571341))
    ⟨9944, by norm_num [polyA, rOf, sOf]⟩
    (μ := ⟨-3619631614888530488171412285599762195504900885070, 2694876943862588205798744977064957592157739277⟩) (τ2 := ⟨2632734145005909465757118905248459909691000092960, -1960115089478436471400987570128261024358271146⟩)
    (by norm_num [QuadElt.norm, rOf, sOf])
    ⟨-10179024855591289883178919468053737003839252123, by norm_num [phi]⟩
    (by rw [show rOf 1980 = 1 by decide, show sOf 1980 = 2939310 by decide]; apply QuadElt.ext <;> norm_num [QuadElt.mul, QuadElt.smul])
    ⟨7403699920718126022543038385071750315252543841, by norm_num [phi]⟩

theorem hard13_1980_5_core {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    {γ : QuadElt} (hγy : γ.y = 1 ∨ γ.y = -1)
    (hN : QuadElt.norm (rOf 1980) (sOf 1980) γ = ((1980 : ℤ) - 1) * (1980 : ℤ) ^ (2 * t))
    (hR : ((1980 : ℤ) - 1) ∣ phi ((1980 / 2 : ℕ) : ℤ) γ)
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1980)
    (hCBp : (396 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (396 : ℤ) ∣ CB - root0 1980)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA γ)
    (hB : (396 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) γ) : False := by
  have hcase : Nat.gcd (8 * t) 952 = 8 ∨ Nat.gcd (8 * t) 952 = 136 := by
    have h8 : Nat.gcd (8 * t) 952 = 8 * Nat.gcd t 119 := by
      rw [show 952 = 8 * 119 by norm_num, Nat.gcd_mul_left]
    by_cases hm0 : 119 ∣ t
    · exfalso; omega
    · set g0 := Nat.gcd t 119 with hg0
      have hdvd_t : g0 ∣ t := Nat.gcd_dvd_left t 119
      have hdvd_m : g0 ∣ 119 := Nat.gcd_dvd_right t 119
      have hle : g0 ≤ 119 := Nat.le_of_dvd (by omega) hdvd_m
      have hg0ne : g0 ≠ 119 := fun h => hm0 (h ▸ hdvd_t)
      rw [h8]
      clear_value g0
      interval_cases g0 <;> omega
  rcases hcase with h0 | h1
  · exact h2_gcd_nonprincipal_kill_core (y := 1980) (A := 5) (B := 396) (d := 952) (g := 8)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h0
        (ψ0 := ⟨-48506189083597620223471744547583384175932941643459192746904074860445488401681096791299472461830928166233581043325296905154626289442646341147253337978610002548470470701703014948480697650374807790863910936435071238093758150373323430213971185667067430511858184363716358651625398935431498269926607033576318777517176283290585944049657899, 297616985813776171466620654948259353996756217422873161523243165038065862688766612584419105598129119309453243944057300941057063113822373714159013527652019812640563712217333688682921412429422340602551275423191750914655512853774436894356095917870671052976412396254518510338946902324210453178031849726939803505480085397342013595672264⟩) (Cd := 142678650096828750189369257953493643725891295354526217948443399068649423914334623427892831852521692555809533726625921658532462684765650129665902581152953416130183839941193517794430864232243881932537279496287475133655094166235695272570554895023622663300434195848718125405451626336715685404840272748891769644423865259378131362662209047030635474670038553897801599334869281936271432365188062802669250182703339844109775111109718239401623106911162220013794525422650021771492059735642442097913061323395978797502511953787322413047782811053411061730448769325060034614474109573966870359682191948287374257740372796990941472216680893230190092396060418877351755779960317576336966) (Cg := 165091)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨77495030875856676460952663584012377599636467032762105371845494551616760253143001442417834452025939034615253002688305484404897170592241758206152026548167390898454151072091902454929662331407776247902184734982328524459071091875240124979009014973035052733544947906167909497796085321907354651326273923365410846576950718820025987990384854567106389760168084943691404703823825494322783767535712982233613281578007849348941516223416221689520342874967549981152532821605842728339568047332152564813217200337671917198694007890688453986122918136575541031656874265350532550305410996471366499269663184667705775400509790979681592737552126644088186662052195632726932621416757806762252, by norm_num [polyA, rOf, sOf]⟩ ⟨28535730019365750037873851590698728745178259070905243589688679813729884782866924685578566370504338511161906745325184331706492536953130025933180516230590683226036767988238703558886172846448776386507455899257495026731018833247139054514110979004724532660086839169743625081090325267343137080968054549778353928884773051875626272532441809406127094934007710779560319866973856387254286473037612560533850036540667968821955022221943647880324621382232444002758905084530004354298411947128488419582612264679195759500502390757464482609556562210682212346089753865012006922894821914793374071936438389657474851548074559398188294443336178646038018479212083775470351155992063515267195, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨161648834560501716649336856604138227072899633863562754452405987164252283221449947683546569403688670941521635648330186225743003081650073702022719852030728311392965076316294988439809982843227627647852764520068519935905843618028611418355151416920837810319153190381667692869632485954265450396788808812812477971217169117911645361502949, by norm_num [phi]⟩
        ⟨69780, by norm_num [polyA, rOf, sOf]⟩ ⟨32820, by norm_num [root0, alphaBar]⟩ np_1980_5_8
  · exact h2_gcd_nonprincipal_kill_core (y := 1980) (A := 5) (B := 396) (d := 952) (g := 136)
        (by omega) ht (by decide) (by norm_num) (by decide) (by omega) (by omega) h1
        (ψ0 := ⟨-48506189083597620223471744547583384175932941643459192746904074860445488401681096791299472461830928166233581043325296905154626289442646341147253337978610002548470470701703014948480697650374807790863910936435071238093758150373323430213971185667067430511858184363716358651625398935431498269926607033576318777517176283290585944049657899, 297616985813776171466620654948259353996756217422873161523243165038065862688766612584419105598129119309453243944057300941057063113822373714159013527652019812640563712217333688682921412429422340602551275423191750914655512853774436894356095917870671052976412396254518510338946902324210453178031849726939803505480085397342013595672264⟩) (Cd := 142678650096828750189369257953493643725891295354526217948443399068649423914334623427892831852521692555809533726625921658532462684765650129665902581152953416130183839941193517794430864232243881932537279496287475133655094166235695272570554895023622663300434195848718125405451626336715685404840272748891769644423865259378131362662209047030635474670038553897801599334869281936271432365188062802669250182703339844109775111109718239401623106911162220013794525422650021771492059735642442097913061323395978797502511953787322413047782811053411061730448769325060034614474109573966870359682191948287374257740372796990941472216680893230190092396060418877351755779960317576336966) (Cg := 83495529442900310426138330482606202784428618314323857717802351220581158014672380664510691571341)
        hN hR hCAp hCAc hCBp hCBc hA hB
        ⟨77495030875856676460952663584012377599636467032762105371845494551616760253143001442417834452025939034615253002688305484404897170592241758206152026548167390898454151072091902454929662331407776247902184734982328524459071091875240124979009014973035052733544947906167909497796085321907354651326273923365410846576950718820025987990384854567106389760168084943691404703823825494322783767535712982233613281578007849348941516223416221689520342874967549981152532821605842728339568047332152564813217200337671917198694007890688453986122918136575541031656874265350532550305410996471366499269663184667705775400509790979681592737552126644088186662052195632726932621416757806762252, by norm_num [polyA, rOf, sOf]⟩ ⟨28535730019365750037873851590698728745178259070905243589688679813729884782866924685578566370504338511161906745325184331706492536953130025933180516230590683226036767988238703558886172846448776386507455899257495026731018833247139054514110979004724532660086839169743625081090325267343137080968054549778353928884773051875626272532441809406127094934007710779560319866973856387254286473037612560533850036540667968821955022221943647880324621382232444002758905084530004354298411947128488419582612264679195759500502390757464482609556562210682212346089753865012006922894821914793374071936438389657474851548074559398188294443336178646038018479212083775470351155992063515267195, by norm_num [root0, alphaBar]⟩
        (by norm_num [QuadElt.norm, rOf, sOf]) ⟨161648834560501716649336856604138227072899633863562754452405987164252283221449947683546569403688670941521635648330186225743003081650073702022719852030728311392965076316294988439809982843227627647852764520068519935905843618028611418355151416920837810319153190381667692869632485954265450396788808812812477971217169117911645361502949, by norm_num [phi]⟩
        ⟨60730360077385795695982659533311361638529782758865723704025840785284550201779718176307899196938, by norm_num [polyA, rOf, sOf]⟩ ⟨16699105888580062085227666096521240556885723662864771543560470244116231602934476132902138314070, by norm_num [root0, alphaBar]⟩ np_1980_5_136

theorem hard13_1980_5_pos {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1980)
    (hCBp : (396 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (396 : ℤ) ∣ CB - root0 1980)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi CA (gammaElt 1980 x))
    (hB : (396 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CB) (gammaElt 1980 x)) : False :=
  hard13_1980_5_core ht ht2520 hsol (Or.inl (gammaElt_y 1980 x)) (norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1980 x; have hy1 := gammaElt_y 1980 x
       rw [show rOf 1980 = 1 by decide] at htr; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ) + 1, ?_⟩; dsimp [phi]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc hA hB

theorem hard13_1980_5_neg {x t : ℕ} (ht : 2 ≤ t) (ht2520 : t % 2520 = 1)
    (hsol : ((1980 : ℤ) - 1) * (2 * (x : ℤ) + 1) ^ 2 + (3 * (1980 : ℤ) + 1) = 4 * (1980 : ℤ) ^ (2 * t))
    (CA CB : ℤ)
    (hCAp : (5 : ℤ) ^ (2 * t) ∣ polyA 1980 CA) (hCAc : (5 : ℤ) ∣ CA - root0 1980)
    (hCBp : (396 : ℤ) ^ (2 * t) ∣ polyA 1980 CB) (hCBc : (396 : ℤ) ∣ CB - root0 1980)
    (hA : (5 : ℤ) ^ (2 * t) ∣ phi (conjRoot 1980 CA) (gammaElt 1980 x))
    (hB : (396 : ℤ) ^ (2 * t) ∣ phi CB (gammaElt 1980 x)) : False :=
  hard13_1980_5_core ht ht2520 hsol (γ := QuadElt.conj (rOf 1980) (gammaElt 1980 x))
    (Or.inr (by dsimp [QuadElt.conj]; rw [gammaElt_y]))
    (by rw [QuadElt.norm_conj]; exact norm_gammaElt_h2 hsol)
    (by
       have htr := trace_gammaElt 1980 x; have hy1 := gammaElt_y 1980 x
       rw [show rOf 1980 = 1 by decide] at htr ⊢; dsimp [QuadElt.trace] at htr; rw [hy1] at htr
       refine ⟨(x : ℤ), ?_⟩; dsimp [phi, QuadElt.conj]; rw [hy1]; norm_num at htr ⊢; linarith)
    CA CB hCAp hCAc hCBp hCBc (by rw [phi_conj]; exact hA)
    (by rw [phi_conj, show rOf 1980 - conjRoot 1980 CB = CB by dsimp [conjRoot]; ring]; exact hB)
#print axioms hard13_156_3_core
#print axioms hard13_380_5_core
#print axioms hard13_552_8_core
#print axioms hard13_600_8_core
#print axioms hard13_756_7_core
#print axioms hard13_1056_3_core
#print axioms hard13_1332_9_core
#print axioms hard13_1560_8_core
#print axioms hard13_1640_5_core
#print axioms hard13_1892_11_core
#print axioms hard13_1980_4_core
#print axioms hard13_1980_36_core
#print axioms hard13_1980_5_core

end Lane1677Hard13

open GoormaghtighH2Spectral

namespace Lane1687PronicMerge

/-- Mixed-pattern census (y, A, B, min-side class order) from
lane166_8, hard13 corrected per lane167_7.  RuleA15 and gcd20
have NO certificates in this shard; hard13 theorems are in
`Lane1677Hard13` above. -/
def ruleA15Patterns : List (ℕ × ℕ × ℕ × ℕ) :=
  [(156,4,39,9),
   (380,4,95,19),
   (420,12,35,17),
   (420,15,28,34),
   (552,3,184,92),
   (600,3,200,13),
   (756,4,189,60),
   (1056,11,96,100),
   (1332,4,333,55),
   (1560,5,312,100),
   (1640,8,205,14),
   (1892,4,473,172),
   (1980,9,220,476),
   (1980,20,99,68),
   (1980,11,180,238)]

def gcd20Patterns : List (ℕ × ℕ × ℕ × ℕ) :=
  [(132,4,33,64),
   (132,3,44,64),
   (240,3,80,256),
   (240,5,48,256),
   (420,4,105,272),
   (420,3,140,272),
   (420,5,84,272),
   (420,7,60,272),
   (812,4,203,368),
   (812,7,116,368),
   (1260,4,315,960),
   (1260,9,140,960),
   (1260,5,252,320),
   (1260,20,63,480),
   (1260,7,180,320),
   (1260,28,45,48),
   (1560,3,520,400),
   (1560,24,65,400),
   (1560,15,104,80),
   (1560,13,120,400)]

def hard13Patterns : List (ℕ × ℕ × ℕ × ℕ) :=
  [(156,3,52,72),
   (380,5,76,152),
   (552,8,69,184),
   (600,8,75,104),
   (756,7,108,120),
   (1056,3,352,200),
   (1332,9,148,440),
   (1560,8,195,200),
   (1640,5,328,56),
   (1892,11,172,344),
   (1980,4,495,952),
   (1980,36,55,952),
   (1980,5,396,952)]


theorem pattern_counts :
    ruleA15Patterns.length = 15 ∧ gcd20Patterns.length = 20 ∧
    hard13Patterns.length = 13 := by decide

theorem pattern_bases_in_pronic16 :
    ∀ p ∈ ruleA15Patterns ++ gcd20Patterns ++ hard13Patterns,
      p.1 ∈ Lane1668Pronic.pronic16 ∧ p.2.1 * p.2.2.1 = p.1 := by
  decide

/-- The supplier label that remains.  This is a definition of
the owed statement, not a proof of it: nothing in this shard
supplies a term of this type.  Discharging it needs (a)-(e)
in the header. -/
def Pronic16LargeTLabel : Prop :=
  ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
    s.t % 2520 = 1 → 2521 ≤ s.t → False

/-- The label is exactly the pronic field of the shrunk inputs:
supplying it (plus the other four fields) is what remains. -/
theorem label_iff_shrunk_field :
    Pronic16LargeTLabel ↔
      ∀ s : RawSol, s.y ∈ Lane1668Pronic.pronic16 →
        s.t % 2520 = 1 → 2521 ≤ s.t → False :=
  Iff.rfl

#print axioms pattern_counts
#print axioms pattern_bases_in_pronic16
#print axioms label_iff_shrunk_field

end Lane1687PronicMerge
