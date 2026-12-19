-- DRAFT v2 (check 2026-12-19: errors fixed on paper, recheck owed;
-- fixes: NormNum.Prime import, cast-iff .symm removal, abs_of_nonneg
-- after push_cast natAbs->abs, hp.two_le for omega, explicit Dvd witnesses.
-- hg build owns the Lean slot).  All five v1 sorries filled on paper:
--   (1) repunit14_factor cast, (2) mod 71, (3) mod 113,
--   (4) Phi14 positivity inside factor_isNorm, (5) branchB_three_part.
-- Remaining non-sorry debt: FactorNormInputs (labelled input, standard
-- Z[omega] UFD fact, NOT proved here) and the RISK notes inline.
-- Minimal imports only (Jason's rule); expand only if check demands.
-- Changes from v1 beyond the sorries:
--   * phi7 restated over Z as phi7Z (phi7 over N kept for factor norms);
--   * generic sieve_inert_list: one `decide` certificate per prime
--     replaces 13-way rcases (v1 rcases pattern kept as fallback, §sieve);
--   * ZMod.natCast_zmod_eq_zero_iff_dvd renamed in current Mathlib to
--     ZMod.natCast_eq_zero_iff (verified by grep of mathlib4 checkout,
--     Data/ZMod/Basic.lean:519; intCast version at :513).  v1 name
--     would not compile as-is -- fixed throughout.
--   * Dvd.intro first component in factor_isNorm: v1 `h.symm` has the
--     wrong association ((y+1)*phi7)*natAbs vs (y+1)*(phi7*natAbs);
--     replaced by `by rw [h]; ring` uniformly.
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Data.Int.ModEq
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.Totient
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.NormNum.Prime
import Mathlib.Tactic.Ring

/-!
# `C_7`: Eisenstein factor norms and the `q ≡ 29 (mod 42)` sieve (v2)

Desk letters: `x ^ 2 + x + 1 = R_14(y)`, `y` small base (branch B:
`y ≡ 20 (mod 36)`, `y > 2000`; branch A `y ≡ 0 (mod 12)` also has
`t = 7`, and everything below except `branchB_three_part` is
branch-independent).

Factorisation (Python/sympy-verified, difference expands to `0`):

  `R_14(y) = (y + 1) * Φ₇(y) * Φ₁₄(y)`,
  `Φ₇(y)  = y⁶ + y⁵ + y⁴ + y³ + y² + y + 1`,
  `Φ₁₄(y) = y⁶ - y⁵ + y⁴ - y³ + y² - y + 1`   (`= Φ₇(-y)`).

Resultants: `Res(y+1, Φ₇) = 1`, `Res(y+1, Φ₁₄) = 7`,
`Res(Φ₇, Φ₁₄) = 64`, with integer Bézout identities

  `(1 - y) * Φ₇(y) + (1 + y) * Φ₁₄(y) = 2`,
  `Φ₁₄(y) ≡ 7 (mod y + 1)`     (since `Φ₁₄(-1) = 7`),
  `Φ₇(y)  ≡ 1 (mod y + 1)`     (since `Φ₇(-1) = 1`;
                                 quotient `y⁵ + y³ + y`, sympy-checked),

so for `y` even (both branches) `gcd(Φ₇, Φ₁₄) = 1` (both odd,
common divisor `∣ 2`), `gcd(y+1, Φ₇) = 1`, and the only possible
common factor anywhere is `7 ∣ gcd(y + 1, Φ₁₄)`.

## The norm cut

`x² + x + 1 = N(x + 1, x)` for the Eisenstein norm form
`N(a, b) = a² - a*b + b²`.  A prime `p ∣ x² + x + 1`, `p ≠ 3`,
satisfies `p ≡ 1 (mod 3)`: in `ZMod p`, `x` is a unit of order
exactly `3` (`x³ = 1`, `x ≠ 1` as `3 ≠ 0` in `ZMod p`), so
`3 ∣ p - 1`.  In particular an inert prime `q ≡ 2 (mod 3)` never
divides `x² + x + 1` at all (stronger than the usual even-valuation
statement for general norms, because the element is `x - ω` up to
unit, not an arbitrary Eisenstein integer).

Hence every prime divisor of each factor `(y+1)`, `Φ₇(y)`,
`Φ₁₄(y)` is `3` or `≡ 1 (mod 3)`, so each factor is itself an
Eisenstein norm (split primes and `3 = N(1 - ω)` are norms; the
converse direction is the labelled input `FactorNormInputs`
below -- it is standard `ℤ[ω]` UFD material, not reproved here).
Three pairwise-coprime (mod the possible `7`) Thue-type equations
`y + 1 = N(α)`, `Φ₇(y) = N(β)`, `Φ₁₄(y) = N(γ)`.

Branch B `3`-part: `y ≡ 20 (mod 36)` gives `y + 1 ≡ 21 (mod 36)`,
so `v₃(y + 1) = 1`, while `Φ₇(y) ≡ Φ₁₄(y) ≡ 1 (mod 3)`
(Python-checked for all `y mod 3`, since `7 ≡ 1 (mod 3)`; also
branch A `y ≡ 0 (mod 3)` gives all three factors `≡ 1 (mod 3)`).
The whole `3`-part of `x² + x + 1` (which is `≤ 3¹` anyway) sits
in `y + 1`.

## The sieve

For prime `q ≡ 29 (mod 42)` (`q = 29, 71, 113, 197, 239, ...`):
`q ≡ 2 (mod 3)` is inert, so `q ∤ R_14(y)`.  But `q ≡ 1 (mod 14)`,
so `R_14` has roots mod `q`: exactly `13` classes
(`y ≡ -1`, the `6` elements of order `7` = roots of `Φ₇`, the `6`
of order `14` = roots of `Φ₁₄`).  Those `13` classes mod `q` are
forbidden for `y`.  Python-verified root lists (re-verified
2026-12-18 by brute force over `ZMod q`, split by factor):

  q = 29:  Φ₇ roots {7,16,20,23,24,25},
           Φ₁₄ roots {4,5,6,9,13,22}, plus {-1} = {28};
           survivors 16/29.
  q = 71:  Φ₇ {20,30,32,37,45,48}, Φ₁₄ {23,26,34,39,41,51},
           plus {70}; survivors 58/71.
  q = 113: Φ₇ {16,28,30,49,106,109}, Φ₁₄ {4,7,64,83,85,97},
           plus {112}; survivors 100/113.
  q = 197: roots {6,19,33,36,83,93,104,114,161,164,178,191,196}
           (not formalised below; same one-line pattern).

Combined surviving density (independent of the QR sieve):
`q = 29`: 0.552; `·71`: 0.451; `·113`: 0.399; `·197`: 0.373;
`·239`: 0.352.  (Also `q = 5`, inert with sole root `y ≡ 4`,
factor `0.8`, and `q = 2`, sole root `y` odd -- already excluded
by `y` even, no information.)  Weak per prime, but formalisation
cost per prime is one `decide` certificate, and it stacks with
QR + leaf filters before any MW sieve (see `drafts/h2_c7_plan.md` §3).

Credit: Gemini (Google) Neon High -- theorem guidance.
-/

namespace GoormaghtighH2C7

/-- `Φ₇(y)` over `ℕ`. -/
def phi7 (y : ℕ) : ℕ := y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1

/-- `Φ₇(y)` over `ℤ` (v2: restated so the factorisation is pure
ring algebra; `phi7Z_ofNat` bridges to the `ℕ` form). -/
def phi7Z (y : ℤ) : ℤ := y ^ 6 + y ^ 5 + y ^ 4 + y ^ 3 + y ^ 2 + y + 1

/-- `Φ₁₄(y) = Φ₇(-y)` over `ℤ` (alternating signs; keep in `ℤ`
to avoid truncated subtraction). -/
def phi14 (y : ℤ) : ℤ :=
  y ^ 6 - y ^ 5 + y ^ 4 - y ^ 3 + y ^ 2 - y + 1

/-- Repunit `R_14(y)` over `ℤ`. -/
def repunit14 (y : ℤ) : ℤ := ∑ i ∈ Finset.range 14, y ^ i

/-- Cast bridge `Φ₇` : `ℕ → ℤ`.  Pure `push_cast` after unfolding;
the two sides are the same polynomial. -/
theorem phi7Z_ofNat (y : ℕ) : phi7Z (y : ℤ) = (phi7 y : ℤ) := by
  simp only [phi7Z, phi7]
  push_cast
  ring

/-- **Φ₁₄ positivity** (v1 sorry (4), discharged here once and for
all `y ≥ 1`, in particular all branch `y`).  Pairing/bounds proof,
no sum-of-squares needed:
`Φ₁₄(y) = y⁵(y-1) + y³(y-1) + y(y-1) + 1 ≥ 1` for `y ≥ 1`
(sympy: difference of the two sides expands to `0`; this is the
`t = 7` case of `Φ₂ₜ(y) = 1 + ∑_{k<(t-1)/2} y^{2k+1}(y-1)`).
Equality at `y = 1` (`Φ₁₄(1) = 1`); also `Φ₁₄(0) = 1`, handled
separately where needed. -/
theorem phi14_pos {y : ℤ} (hy : 1 ≤ y) : 1 ≤ phi14 y := by
  have hrewrite : phi14 y
      = y ^ 5 * (y - 1) + y ^ 3 * (y - 1) + y * (y - 1) + 1 := by
    simp only [phi14]; ring
  have hy0 : (0 : ℤ) ≤ y := le_trans zero_le_one hy
  have h1 : (0 : ℤ) ≤ y - 1 := sub_nonneg.mpr hy
  have t1 : (0 : ℤ) ≤ y ^ 5 * (y - 1) :=
    mul_nonneg (pow_nonneg hy0 5) h1
  have t2 : (0 : ℤ) ≤ y ^ 3 * (y - 1) :=
    mul_nonneg (pow_nonneg hy0 3) h1
  have t3 : (0 : ℤ) ≤ y * (y - 1) := mul_nonneg hy0 h1
  rw [hrewrite]
  linarith

/-- `0 < (Φ₁₄ y).natAbs` for `y : ℕ`, `y ≥ 1`.
RISK (name): `Int.natAbs_pos : 0 < a.natAbs ↔ a ≠ 0`; if renamed,
fallback `Int.natAbs_eq_zero` contrapositive, or
`Int.natAbs_pos_of_ne_zero`.  Check-time grep, one line. -/
theorem phi14_natAbs_pos {y : ℕ} (hy : 1 ≤ y) :
    0 < (phi14 (y : ℤ)).natAbs := by
  have hpos : (1 : ℤ) ≤ phi14 (y : ℤ) :=
    phi14_pos (by exact_mod_cast hy)
  exact Int.natAbs_pos.mpr (ne_of_gt (lt_of_lt_of_le zero_lt_one hpos))

/-- `0 < (Φ₁₄ y).natAbs` for all `y : ℕ` (`y = 0`: `Φ₁₄(0) = 1`).
This is the exact form `factor_isNorm` needs, so its statement
needs no `y ≥ 1` hypothesis added. -/
theorem phi14_natAbs_pos_all (y : ℕ) :
    0 < (phi14 (y : ℤ)).natAbs := by
  rcases Nat.eq_zero_or_pos y with rfl | hy
  · norm_num [phi14]
  · exact phi14_natAbs_pos hy

/-- Cast bridge for `Φ₁₄`: for `y ≥ 1` the `natAbs` cast back to
`ℤ` is `Φ₁₄` itself (positivity kills the absolute value).
RISK (name): `Int.natCast_natAbs : (↑a.natAbs : ℤ) = |a|` --
usage confirmed in mathlib4 `Data/Int/Lemmas.lean:71,79`. -/
theorem phi14_natAbs_cast {y : ℕ} (hy : 1 ≤ y) :
    ((phi14 (y : ℤ)).natAbs : ℤ) = phi14 (y : ℤ) := by
  have hpos : (1 : ℤ) ≤ phi14 (y : ℤ) :=
    phi14_pos (by exact_mod_cast hy)
  rw [Int.natCast_natAbs, abs_of_nonneg (le_trans zero_le_one hpos)]

/-- Factorisation `R_14 = (y+1) Φ₇ Φ₁₄` over `ℤ` (v1 sorry (1)).
Proof avoids expanding the 14-term sum: both sides agree after
multiplication by `(y - 1)`, via the three geometric identities
`(y-1)Φ₇ = y⁷-1`, `(y+1)Φ₁₄ = y⁷+1` (both `ring`), and
`(y-1)R_14 = y¹⁴-1` (`mul_geom_sum`, signature verified in
mathlib4 `Algebra/Ring/GeomSum.lean:237`:
`((x - 1) * ∑ i ∈ range n, x ^ i) = x ^ n - 1`).
Cancel `(y - 1)` for `y ≠ 1`; `y = 1` is `14 = 2 * 7 * 1`.
The `linear_combination` certificate was checked by hand:
goal-diff `y¹⁴-1 - (y-1)(y+1)Φ₇Φ₁₄` equals
`-(y+1)Φ₁₄·[(y-1)Φ₇ - (y⁷-1)] - (y⁷-1)·[(y+1)Φ₁₄ - (y⁷+1)]`.
Fallback if `linear_combination` normal form fights: expand
everything by `simp only [repunit14, phi7Z, phi14,
Finset.sum_range_succ, Finset.sum_range_zero]` then `ring`
(RISK: numeral `14` must unfold as `13 + 1` for
`sum_range_succ` to fire repeatedly; standard simp behaviour,
but this is why the geom-sum proof is primary). -/
theorem repunit14_factor (y : ℤ) :
    repunit14 y = (y + 1) * phi7Z y * phi14 y := by
  by_cases hy : y = 1
  · subst hy
    norm_num [repunit14, phi7Z, phi14]
    -- RISK: `norm_num` must evaluate `∑ i ∈ range 14, (1:ℤ)^i = 14`
    -- (sum_const + card_range simp set).  Fallback: `decide`, or
    -- `simp [repunit14, phi7Z, phi14]`.
  · have hR : (y - 1) * repunit14 y = y ^ 14 - 1 := by
      simp only [repunit14]
      exact mul_geom_sum y 14
    have h7 : (y - 1) * phi7Z y = y ^ 7 - 1 := by
      simp only [phi7Z]; ring
    have h14 : (y + 1) * phi14 y = y ^ 7 + 1 := by
      simp only [phi14]; ring
    apply mul_left_cancel₀ (a := y - 1) (sub_ne_zero.mpr hy)
    rw [hR]
    linear_combination (-(y + 1) * phi14 y) * h7 - (y ^ 7 - 1) * h14

/-- Factorisation over `ℕ`, the form the norm cut consumes:
`R_14(y) = (y+1) · Φ₇(y) · (Φ₁₄ y).natAbs` for `y ≥ 1`.
Cast plumbing explicit: cast the `ℕ` identity to `ℤ`
(`Int.ofNat.inj` via `exact_mod_cast`), `push_cast` both sides,
kill the `|Φ₁₄|` from push_cast by `abs_of_nonneg` (positivity) and
`Φ₇` cast by `← phi7Z_ofNat`, then it is `repunit14_factor`
(`repunit14 (y:ℤ)` is definitionally the cast sum, so `exact`
unifies).  RISK: `push_cast` normal forms for `↑(y+1)` and for
the cast of the sum (`Nat.cast_sum`); if they differ from the
`repunit14_factor` normal form, insert `simp only [repunit14]`
and finish by `linear_combination repunit14_factor (y : ℤ)`
instead of `exact`. -/
theorem repunit14_factor_nat {y : ℕ} (hy : 1 ≤ y) :
    (∑ i ∈ Finset.range 14, y ^ i)
      = (y + 1) * phi7 y * (phi14 (y : ℤ)).natAbs := by
  have hcast : ((∑ i ∈ Finset.range 14, y ^ i : ℕ) : ℤ)
      = (((y + 1) * phi7 y * (phi14 (y : ℤ)).natAbs : ℕ) : ℤ) := by
    push_cast
    -- push_cast turns ↑(phi14 ..).natAbs into |phi14 ↑y|
    -- (Int.natCast_natAbs is a push_cast lemma), so the
    -- phi14_natAbs_cast rewrite has no pattern; kill abs directly.
    have hpos : (0 : ℤ) ≤ phi14 (y : ℤ) :=
      le_trans zero_le_one (phi14_pos (by exact_mod_cast hy))
    rw [abs_of_nonneg hpos, ← phi7Z_ofNat]
    exact repunit14_factor (y : ℤ)
  exact_mod_cast hcast

/-- Bézout seam `Φ₇/Φ₁₄`: common divisors divide `2`.
(Conceptually `(1-y)Φ₇ = 1-y⁷`, `(1+y)Φ₁₄ = 1+y⁷`.) -/
theorem phi7_phi14_bezout (y : ℤ) :
    (1 - y) * phi7Z y + (1 + y) * phi14 y = 2 := by
  simp only [phi7Z, phi14]; ring

/-- Bézout seam `y+1/Φ₁₄`: `Φ₁₄(y) ≡ 7 (mod y + 1)`.
Quotient sympy-verified: `(Φ₁₄(y) - 7)/(y+1) =
y⁵ - 2y⁴ + 3y³ - 4y² + 5y - 6`. -/
theorem phi14_mod_y_add_one (y : ℤ) :
    phi14 y ≡ 7 [ZMOD y + 1] := by
  rw [Int.modEq_iff_dvd]
  exact ⟨-(y ^ 5 - 2 * y ^ 4 + 3 * y ^ 3 - 4 * y ^ 2 + 5 * y - 6), by
    simp only [phi14]; ring⟩

/-- Bézout seam `y+1/Φ₇`: `Φ₇(y) ≡ 1 (mod y + 1)`, so
`gcd(y+1, Φ₇) = 1` outright.  Quotient sympy-verified:
`(Φ₇(y) - 1)/(y+1) = y⁵ + y³ + y`. -/
theorem phi7_mod_y_add_one (y : ℤ) :
    phi7Z y ≡ 1 [ZMOD y + 1] := by
  rw [Int.modEq_iff_dvd]
  exact ⟨-(y ^ 5 + y ^ 3 + y), by
    simp only [phi7Z]; ring⟩

/-- **Prime divisors of the Eisenstein norm `x² + x + 1`.**
`p ∣ x² + x + 1`, `p` prime, `p ≠ 3` ⟹ `p % 3 = 1`.
Proof: `a = (x : ZMod p)` satisfies `a² + a + 1 = 0`, hence
`a * (-(a + 1)) = 1` (unit `u`), `u³ = 1`, and `u ≠ 1` since
`a = 1` would give `(3 : ZMod p) = 0`, i.e. `p ∣ 3`.
So `orderOf u = 3 ∣ |(ZMod p)ˣ| = p - 1`.
RISK (names, all v1-inherited, none re-verified by a Lean run):
`Units.mkOfMulEqOne`, `orderOf_eq_prime`, `orderOf_dvd_card`,
`ZMod.card_units_eq_totient` (existence grep-verified in
mathlib4 `Data/Nat/Totient.lean:113`, needs `[NeZero p]` and
`[Fintype (ZMod p)ˣ]` instances -- `haveI : Fact p.Prime` below
should supply them via `ZMod.instField`; if instance search
fails, add `haveI : NeZero p := ⟨hp.ne_zero⟩`),
`Nat.totient_prime`, `Nat.prime_dvd_prime_iff_eq`. -/
theorem prime_dvd_norm_mod_three {p x : ℕ} (hp : p.Prime)
    (hp3 : p ≠ 3) (h : p ∣ x ^ 2 + x + 1) : p % 3 = 1 := by
  haveI : Fact p.Prime := ⟨hp⟩
  have ha : (x : ZMod p) ^ 2 + (x : ZMod p) + 1 = 0 := by
    have h' := (ZMod.natCast_eq_zero_iff _ _).mpr h
    push_cast at h'
    exact h'
  -- unit `u` with value `x`, inverse `-(x + 1)`
  set u : (ZMod p)ˣ :=
    Units.mkOfMulEqOne (x : ZMod p) (-((x : ZMod p) + 1)) (by
      have hmul : (x : ZMod p) * (-((x : ZMod p) + 1))
          = -((x : ZMod p) ^ 2 + (x : ZMod p)) := by ring
      rw [hmul]
      -- from `ha`: `x² + x = -1`
      have h2 : (x : ZMod p) ^ 2 + (x : ZMod p) = -1 := by
        linear_combination ha
      rw [h2]; simp) with hu
  have hu3 : u ^ 3 = 1 := by
    apply Units.ext
    simp only [hu, Units.val_pow_eq_pow_val, Units.val_one]
    -- `(x : ZMod p)^3 - 1 = (x - 1)(x² + x + 1) = 0`
    have hcube : (x : ZMod p) ^ 3 - 1
        = ((x : ZMod p) - 1) * ((x : ZMod p) ^ 2 + (x : ZMod p) + 1) := by
      ring
    rw [ha, mul_zero] at hcube
    exact sub_eq_zero.mp hcube
  have hu1 : u ≠ 1 := by
    intro h1
    have hx1 : (x : ZMod p) = 1 := by
      have hval := congrArg Units.val h1
      simpa [hu] using hval
    rw [hx1] at ha
    norm_num at ha
    -- `ha : (3 : ZMod p) = 0`, so `p ∣ 3`, contradiction
    have hdvd3 : p ∣ 3 := by
      have h3 : ((3 : ℕ) : ZMod p) = 0 := by exact_mod_cast ha
      exact (ZMod.natCast_eq_zero_iff 3 p).mp h3
    exact hp3 ((Nat.prime_dvd_prime_iff_eq hp (by norm_num)).mp hdvd3)
  have hord : orderOf u = 3 := orderOf_eq_prime hu3 hu1
  have hdvd : 3 ∣ Fintype.card (ZMod p)ˣ := by
    rw [← hord]; exact orderOf_dvd_card
  rw [ZMod.card_units_eq_totient, Nat.totient_prime hp] at hdvd
  have hp2 : 2 ≤ p := hp.two_le
  omega

/-- **Inert prime kill.**  Prime `q ≡ 2 (mod 3)` never divides
`x² + x + 1`, hence never divides `R_14(y)` in a solution. -/
theorem inert_not_dvd {q x y : ℕ} (hq : q.Prime) (hq3 : q % 3 = 2)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i)
    (hqdvd : q ∣ ∑ i ∈ Finset.range 14, y ^ i) : False := by
  have hq3' : q ≠ 3 := by omega
  have hmod := prime_dvd_norm_mod_three hq hq3' (h ▸ hqdvd)
  omega

/-- Sieve form: if `y` is a root of `R_14` in `ZMod q` for an
inert prime `q`, no solution. -/
theorem sieve_inert {q x y : ℕ} (hq : q.Prime) (hq3 : q % 3 = 2)
    (hroot : ∑ i ∈ Finset.range 14, (y : ZMod q) ^ i = 0)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i) : False := by
  apply inert_not_dvd hq hq3 h
  -- cast the root condition back to a divisibility
  have h' : ((∑ i ∈ Finset.range 14, y ^ i : ℕ) : ZMod q) = 0 := by
    push_cast
    exact hroot
  exact (ZMod.natCast_eq_zero_iff _ _).mp h'

/-- **List form of the sieve** (v2): the whole per-prime cost is
the hypothesis `hroots`, discharged by a single `decide` at each
concrete prime.  This replaces the v1 13-way `rcases` plumbing
for `q = 29` and fills v1 sorries (2) `q = 71`, (3) `q = 113`
with literally the same three lines.
RISK: `decide` on `∀ r ∈ L, ∑ i ∈ range 14, (r : ZMod q)^i = 0`
needs the `List.decidableBAll` instance and kernel evaluation of
`Finset.sum` over `ZMod q` (`q ≤ 113`, 13 residues, 14 terms --
should be seconds at worst; do NOT use `native_decide`, it adds
the `Lean.ofReduceBool` axiom).  Fallback if `decide` is too slow
or the instance is not found: v1 pattern --
  `simp only [List.mem_cons, List.mem_singleton] at hmem`
  `rcases hmem with h | h | ... <;> rw [hy, h] <;> decide`
with `hy` as below (13 cases, each a single-root `decide`). -/
theorem sieve_inert_list {q x y : ℕ} {L : List ℕ}
    (hq : q.Prime) (hq3 : q % 3 = 2)
    (hroots : ∀ r ∈ L, ∑ i ∈ Finset.range 14, (r : ZMod q) ^ i = 0)
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i)
    (hmem : y % q ∈ L) : False := by
  apply sieve_inert hq hq3 _ h
  have hy : (y : ZMod q) = ((y % q : ℕ) : ZMod q) :=
    (ZMod.natCast_eq_natCast_iff' y (y % q) q).mpr (by simp)
  -- `ZMod.natCast_eq_natCast_iff'` signature grep-verified
  -- (mathlib4 Data/ZMod/Basic.lean:510): `(a : ZMod c) = (b : ZMod c)
  -- ↔ a % c = b % c`; here the side goal is `y % q = (y % q) % q`,
  -- closed by `simp` (`Nat.mod_mod`).  Fallback: `by rw [Nat.mod_mod]`.
  rw [hy]
  exact hroots _ hmem

/-- Concrete sieve prime `q = 29 ≡ 29 (mod 42)`:
`y % 29 ∉ {4,5,6,7,9,13,16,20,22,23,24,25,28}`
(`Φ₁₄` roots `{4,5,6,9,13,22}`, `Φ₇` roots `{7,16,20,23,24,25}`,
`{-1} = {28}`; Python re-verified). -/
theorem c7_y_mod_29 {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i) :
    y % 29 ∉ [4, 5, 6, 7, 9, 13, 16, 20, 22, 23, 24, 25, 28] := by
  intro hmem
  exact sieve_inert_list (q := 29) (by norm_num) (by norm_num)
    (by decide) h hmem

/-- Same sieve, `q = 71` (v1 sorry (2), filled): forbidden classes
`{20,23,26,30,32,34,37,39,41,45,48,51,70}`
(`Φ₇ {20,30,32,37,45,48}`, `Φ₁₄ {23,26,34,39,41,51}`, `{-1}`;
Python re-verified by brute force).  Proof identical to
`c7_y_mod_29` -- only the list and the `decide` certificate change. -/
theorem c7_y_mod_71 {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i) :
    y % 71 ∉ [20, 23, 26, 30, 32, 34, 37, 39, 41, 45, 48, 51, 70] := by
  intro hmem
  exact sieve_inert_list (q := 71) (by norm_num) (by norm_num)
    (by decide) h hmem

/-- Same sieve, `q = 113` (v1 sorry (3), filled): forbidden classes
`{4,7,16,28,30,49,64,83,85,97,106,109,112}`
(`Φ₇ {16,28,30,49,106,109}`, `Φ₁₄ {4,7,64,83,85,97}`, `{-1}`;
Python re-verified by brute force). -/
theorem c7_y_mod_113 {x y : ℕ}
    (h : x ^ 2 + x + 1 = ∑ i ∈ Finset.range 14, y ^ i) :
    y % 113 ∉ [4, 7, 16, 28, 30, 49, 64, 83, 85, 97, 106, 109, 112] := by
  intro hmem
  exact sieve_inert_list (q := 113) (by norm_num) (by norm_num)
    (by decide) h hmem

/-- Eisenstein norm form `N(a,b) = a² - a*b + b²` over `ℤ`.
`x² + x + 1 = N(x + 1, x)`. -/
def enorm (a b : ℤ) : ℤ := a ^ 2 - a * b + b ^ 2

/-- Labelled input: a natural number all of whose prime divisors
are `3` or `≡ 1 (mod 3)` is an Eisenstein norm.  Standard
`ℤ[ω]` UFD fact (split primes `p ≡ 1 (3)` and `3 = N(1-ω)` are
norms, norm multiplicative); NOT proved in this draft.  Discharge
route: existing `h2_eisenstein_inert_locks` machinery or a
`ℤ[ω]`-in-Mathlib norm characterisation, checked separately.
This is the one remaining mathematical debt of the file; it is a
hypothesis structure, not a sorry, and must stay labelled until
discharged. -/
structure FactorNormInputs where
  isNorm_of_prime_dvd :
    ∀ n : ℕ, 0 < n →
      (∀ p : ℕ, p.Prime → p ∣ n → p = 3 ∨ p % 3 = 1) →
      ∃ a b : ℤ, (n : ℤ) = enorm a b

/-- **Each factor is an Eisenstein norm** (given the labelled
input).  Prime divisors of a factor divide the product
`R_14(y) = x² + x + 1`, so `prime_dvd_norm_mod_three` applies.
v1 sorry (4) (`0 < (phi14 y).natAbs`) is now
`phi14_natAbs_pos_all`, valid for every `y : ℕ`, so the statement
is unchanged.  Note the hypothesis `h` is the factored form;
`repunit14_factor_nat` (for `y ≥ 1`, always true on branch) is
the bridge from the repunit equation. -/
theorem factor_isNorm (H : FactorNormInputs) {x y : ℕ}
    (h : x ^ 2 + x + 1 = (y + 1) * phi7 y * (phi14 (y : ℤ)).natAbs) :
    (∃ a b : ℤ, ((y + 1 : ℕ) : ℤ) = enorm a b)
      ∧ (∃ a b : ℤ, (phi7 y : ℤ) = enorm a b)
      ∧ (∃ a b : ℤ, ((phi14 (y : ℤ)).natAbs : ℤ) = enorm a b) := by
  have key : ∀ n : ℕ, 0 < n → n ∣ x ^ 2 + x + 1 →
      ∃ a b : ℤ, (n : ℤ) = enorm a b := by
    intro n hn hdvd
    apply H.isNorm_of_prime_dvd n hn
    intro p hp hpn
    by_cases hp3 : p = 3
    · exact Or.inl hp3
    · exact Or.inr (prime_dvd_norm_mod_three hp hp3 (dvd_trans hpn hdvd))
  refine ⟨key _ (by omega) ?_, key _ ?_ ?_, key _ ?_ ?_⟩
  · exact ⟨phi7 y * (phi14 (y : ℤ)).natAbs, by rw [h]; ring⟩
  · -- `0 < phi7 y`: all terms are `ℕ`-atoms, constant term `1`.
    unfold phi7; omega
  · exact ⟨(y + 1) * (phi14 (y : ℤ)).natAbs, by rw [h]; ring⟩
  · exact phi14_natAbs_pos_all y
  · exact ⟨(y + 1) * phi7 y, by rw [h]; ring⟩

/-- Branch B `3`-part (v1 sorry (5), filled):
`y ≡ 20 (mod 36)` ⟹ `3 ∤ Φ₇(y)`, `3 ∤ Φ₁₄(y)`, and
`(y + 1) % 9 = 3` (so `v₃(y+1) = 1` exactly).
Proof: `(y : ZMod 3) = 2` from `y % 3 = 2` (omega from
`y % 36 = 20`); cast each factor to `ZMod 3`, where it evaluates
to `1 ≠ 0` by `decide` (`Φ₇(2) = 127 ≡ 1`, `Φ₁₄(2) = 43 ≡ 1`
mod `3`); `(y+1) % 9` is pure `omega` on `y % 36 = 20`.
The `Φ₁₄` divisibility is moved from `natAbs` to `ℤ` via
`phi14_natAbs_cast` (needs `y ≥ 1`, from `y % 36 = 20` by omega)
and then to `ZMod 3` via `ZMod.intCast_zmod_eq_zero_iff_dvd`
(signature grep-verified, mathlib4 Data/ZMod/Basic.lean:513).
RISK: `push_cast` normal form of `((phi14 (y:ℤ) : ℤ) : ZMod 3)`
after `simp only [phi14]` -- it should turn `((y:ℕ):ℤ)` cast to
`ZMod 3` into `(y : ZMod 3)` (`Int.cast_natCast`) so `rw [hy3]`
fires; if not, add `simp only [Int.cast_natCast] at h0` before
the rewrite.  Same remark for the `Φ₇` cast. -/
theorem branchB_three_part {y : ℕ} (hy : y % 36 = 20) :
    ¬ 3 ∣ phi7 y ∧ ¬ 3 ∣ (phi14 (y : ℤ)).natAbs ∧ (y + 1) % 9 = 3 := by
  have hy3 : (y : ZMod 3) = 2 := by
    have hmod : y % 3 = 2 := by omega
    have hcast : (y : ZMod 3) = ((y % 3 : ℕ) : ZMod 3) :=
      (ZMod.natCast_eq_natCast_iff' y (y % 3) 3).mpr (by simp)
    rw [hcast, hmod]
    norm_num
  refine ⟨?_, ?_, by omega⟩
  · intro hdvd
    have h0 : ((phi7 y : ℕ) : ZMod 3) = 0 :=
      (ZMod.natCast_eq_zero_iff _ _).mpr hdvd
    simp only [phi7] at h0
    push_cast at h0
    rw [hy3] at h0
    revert h0
    decide
  · intro hdvd
    have hy1 : 1 ≤ y := by omega
    have hdvdZ : (3 : ℤ) ∣ phi14 (y : ℤ) := by
      rw [← phi14_natAbs_cast hy1]
      exact_mod_cast hdvd
    have h0 : (phi14 (y : ℤ) : ZMod 3) = 0 :=
      (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mpr hdvdZ
    simp only [phi14] at h0
    push_cast at h0
    rw [hy3] at h0
    revert h0
    decide

end GoormaghtighH2C7

/-!
## Remaining risks / check order (v2)

1. NO Lean run has touched this file (serialized hg build).
   First check will likely surface only name/instance issues,
   each flagged RISK inline with a fallback.  Highest-risk spots,
   in order: `decide` certificates in `c7_y_mod_*` (instance +
   kernel cost); `norm_num [repunit14, phi7Z, phi14]` at `y = 1`;
   `push_cast` normal forms in `repunit14_factor_nat` and
   `branchB_three_part`; `Int.natAbs_pos` name; v1-inherited
   names in `prime_dvd_norm_mod_three` (`Units.mkOfMulEqOne`,
   `orderOf_eq_prime`, `orderOf_dvd_card`, totient instances).
2. `FactorNormInputs` is a labelled hypothesis, not proved.
   Until discharged (Eisenstein-lock machinery / Mathlib `ℤ[ω]`),
   `factor_isNorm` is conditional.  The sieve theorems and
   `branchB_three_part` do NOT depend on it.
3. The sieve alone cannot close C₇ (density `0.35` after five
   primes); it is a stack component for QR + leaf filters + MW
   sieve per `h2_c7_plan.md` §2-§3.  The possible `7 ∣ gcd(y+1,
   Φ₁₄)` seam still needs its `v₇` bookkeeping before the three
   norm equations are used as pairwise-coprime Thue equations.
-/
