-- h2_closed_small_52_v2.lean -- imported onto the R1.H2.R1.H2 branch
-- worktree as a branch-root module (matching the assembly import).
-- Source: drafts/h2_closed_small_52_v2.lean.txt in the main workspace
-- (v4 content: v2 + fixes for check_logs_overnight/closed52v2.log
-- + the decide-OOM memory strategy described below).
-- Checked in the main workspace: EXIT:0; log copied alongside as
-- h2_closed_small_52_v2_main_check.log (source
-- drafts/check_logs_overnight/closed52v4.log; only `if_neg`/`if_pos`
-- deprecation warnings).  Branch recheck is still owed by the
-- coordinator (serialized Lean check; not run by this import worker).
-- Header comments updated on import; no code changes from the
-- checked source.
-- closed_small 52-base gap: per-base modular covering certificates.
-- Minimal imports only (Jason's rule); expand only if check demands.
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Ring.GeomSum
import Mathlib.Data.Finset.Range
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# The 52 `closed_small` bases: covering-set certificates (v2)

Equation `x^2+x+1 = R_{2t}(y)`, `t ≥ 3`.  Conclusion: the 33 FULL
bases die outright; the 19 pronic bases die unless `t % 2520 = 1`
(then `t ≥ 2521`; pronic/BHV or Eisenstein route still owed there,
cf. v1 header / bridge discharge §2).

## Corrections to the v1 `coverPrimes` table (Python re-verified)

v1's table does NOT cover as claimed for three bases; v2 repairs:
* `380, 1056`: add the extra-residue killers `2341` (r=841),
  `4241` (r=1009) that v1's header mentioned but its table omitted.
  These are the smallest such primes (searched to 200000).
* `756`: v1 table leaves `r ∈ {1, 505, 1261, 1765}`, not `{1, 1261}`.
  Add `31` (kills 505, 1765) and `26881` (kills 1261; smallest
  killer of 1261, searched to 200000 -- hence the one large prime).
* `1100`: v1 table labelled FULL leaves 72 residues `r ≡ 34 (mod 35)`.
  Replace redundant `7` by `29`: `[113, 71, 31, 29]` is FULL.
* `1776`: v1 table `[131, 5]` labelled FULL leaves 504 residues
  `r ≡ 2 (mod 5)`.  Repaired cover (after pruning): `[131, 109, 13, 61]`.
All other v1 rows re-verified exactly as labelled.  Redundant primes
were pruned and each list ordered by decreasing coverage, so the
covering `decide` below short-circuits early: 230 certificates total.

## Certificate design (why not the v1 `∀ a : ZMod p` decide)

Naive dispatch (2520 residues × 52 bases, `∀ a : ZMod p` per try)
is ~10^8 kernel steps.  Instead each certificate is a triple
`⟨p, d, kill⟩`: `d` = period of `y^(2r) mod p` (so `y^(2d) ≡ 1`,
`d ≤ 315`), `kill` = bitmask over `s < d` of residues `r ≡ s (mod d)`
that `p` kills.  Two Bool checks per base, both `decide +kernel`:

* `validCert` (once per certificate): `p` prime, `y^5040 ≡ y^(2d) ≡ 1
  (mod p)`, and for every set kill bit `s`, the Euler criterion
  `w_s^((p-1)/2) ≡ -1 (mod p)` where
  `w_s = (4*v_s - 3*(y-1)) * (y-1)`, `v_s = y^(2s) - 1 (mod p)`.
  Sound because a solution of `(y-1)*(a^2+a+1) = v_s` in `ZMod p`
  makes `w_s = ((y-1)*(2a+1))^2` a square, whose `((p-1)/2)`-power
  is `0` or `1` (Fermat), never `-1`.  This avoids any
  `∀ a : ZMod p` check -- crucial for `p = 26881`.
  Cost: `Σ d = 7084` Euler checks over all 230 certificates.
* covering: `(List.range 2520).all fun r => allow-one ∨
  (certs y).any (kill bit at r % d)`.  Cost: 182721 `testBit`
  tries total across 52 bases (avg 1.4 primes tried per residue).

Modular powers in Bool checks use fuelled binary exponentiation
`powMod 14` (exponents `< 16384`), never `Nat.pow` on big exponents
(kernel would unfold it linearly).  `decide +kernel` (repo precedent:
bench13, c3/c4/c5 sieves) keeps elaborator heartbeats out of it;
proof terms are plain `of_decide_eq_true`, no `native_decide`, so
`#print axioms closed_small_52` should show only the standard three.

## v3 memory strategy (v2 check OOMed, EXIT 137 at 6GB)

Diagnosis: the only superlinear kernel reduction was
`decide (Nat.Prime c.p)` inside `validCert`.  Mathlib's
`Nat.decidablePrime := decidable_of_iff' _ prime_def_lt'` is kernel
trial division over ALL `m < p` (`Nat.decidableBallLT`, recursion
depth `p`, proof-term-carrying): base 756 alone had `Σ p = 27712`
(`p = 26881`) in one command, 76294 over all 230 certificates.
Mathlib's docstring on the instance explicitly warns against
`by decide` for primality.  Everything else is structural/linear
with kernel-accelerated Nat ops (`powMod` fuel 14, `testBit` =
accelerated shift/and on ≤315-bit masks, `List.all/range`).

Fixes, in expected-impact order:
1. Primality: Bool trial division over `k < 182` only
   (`182^2 > 32768 > p ⊇ sqrt p`), soundness once via
   `Nat.prime_def_le_sqrt`.  ≤182 mods/cert, 41860 total,
   worst base 1820 -- vs 27712-deep recursion before.
2. `certs` is an if-chain on `y = <literal>` (accelerated
   `Nat.decEq`), not literal pattern matching, so kernel
   reduction never unfolds a match trie / brecOn.
3. Each base's two decides are separate commands
   (`base_Y_valid`, `base_Y_cover`: 104 commands), halving peak
   per command and pinpointing any remaining blowup in the log.
   Worst single command now: covering, 2520 residues × ≤10
   `testBit` tries; or valid, `Σ d ≤ 605` Euler checks × 14-step
   `powMod` + ≤1820 trial mods.  All linear, small constants.
Not done: custom `Nat.rec` Bool loops (List.all/range already
structural; extra soundness glue, no asymptotic gain) and
residue-block splitting of covering (unneeded if 1-3 suffice;
fallback if a `_cover` command still blows up: split
`List.range 2520` into blocks via `List.range_add` -- do NOT
switch to native_decide).

## Risks noted before the check (name/shape, with fallbacks)

Historical: the main-workspace check passed (EXIT:0, see header);
branch recheck by the coordinator is still owed.

* `mul_geom_sum` signature `((x-1) * ∑ i ∈ range n, x^i) = x^n - 1`
  (verified in drafts/h2_c7_eisenstein_v2 header, GeomSum.lean:237).
* `ZMod.pow_card_sub_one_eq_one` (used in h2_pronic_universal,
  h2_frontier_62_to_2000_rq; needs `Fact p.Prime`, set in proof).
* `List.all_eq_true` (repo-used), `List.any_eq_true`, `beq_iff_eq`,
  `Nat.Prime.eq_two_or_odd`, `Nat.mul_mod`, `Nat.mod_mod`,
  `Nat.odd_iff` (repo-used), `ZMod.natCast_mod`,
  `ZMod.natCast_eq_zero_iff` (repo-used): if a name moved, the fix is
  local to `cert_kills` / `dispatch_of_certs`.
* v3 new names, all verified in the local Mathlib checkout
  (`Mathlib/Data/Nat/Prime/Defs.lean`, `.../Nat/Sqrt.lean`, both
  transitively imported by `Mathlib.Data.Nat.Prime.Basic`):
  `Nat.prime_def_le_sqrt`, `Nat.sqrt_lt`, `Nat.le_sqrt`;
  `Nat.dvd_iff_mod_eq_zero` (core).  Fallback if any is renamed:
  `Nat.prime_def_lt'` + divisor-complement argument.
* `simp only [validCert, ...] at hv` unfolding the Bool `&&` chain;
  fallback: `unfold validCert at hv` + `Bool.and_eq_true` rewrites.
* `show (if e = 0 then ... )` defeq-unfolding in `powMod_eq`;
  fallback: equation lemmas via `simp only [powMod, he0, hpar]`.
* decide cost: see v3 memory strategy above.  Warnings observed in
  the main-workspace check: `if_neg`/`if_pos` deprecations in
  `powMod_eq` (harmless; replacements `ite_eq_right`/`ite_eq_left`
  untested, so left as-is).

Credit: Gemini (Google) Neon High -- theorem guidance.
-/

namespace GoormaghtighH2ClosedSmall52

def repunit (y n : ℕ) : ℕ := ∑ i ∈ Finset.range n, y ^ i

/-- The 19 pronic bases (`y = k*(k+1)`): residue `t % 2520 = 1`
survives every periodic modulus. -/
def pronicBases : List ℕ :=
  [72, 132, 156, 240, 272, 380, 420, 552, 600, 756, 812, 992,
   1056, 1260, 1332, 1560, 1640, 1892, 1980]

/-! ## Generic covering kill -/

/-- If `y^5040 = 1` in `ZMod p` and residue `r = t % 2520` is
impossible mod `p`, there is no solution.  Cast to `ZMod p`,
multiply by `(y-1)` (geometric sum), reduce the exponent via
`t = t % 2520 + 2520 * (t / 2520)`. -/
theorem kill_cover {p x y t : ℕ} (_hp : 0 < p)
    (hy : (y : ZMod p) ^ 5040 = 1)
    (hc : ∀ a : ZMod p,
      ((y : ZMod p) - 1) * (a ^ 2 + a + 1)
        ≠ (y : ZMod p) ^ (2 * (t % 2520)) - 1)
    (h : x ^ 2 + x + 1 = repunit y (2 * t)) : False := by
  apply hc (x : ZMod p)
  have hcast : (x : ZMod p) ^ 2 + (x : ZMod p) + 1
      = ∑ i ∈ Finset.range (2 * t), (y : ZMod p) ^ i := by
    have h' := congrArg (fun n : ℕ => (n : ZMod p)) h
    simpa only [repunit, Nat.cast_add, Nat.cast_pow, Nat.cast_one,
      Nat.cast_sum] using h'
  have hgeom := mul_geom_sum (y : ZMod p) (2 * t)
  have hexp : 2 * t = 2 * (t % 2520) + 5040 * (t / 2520) := by
    have hmod := Nat.mod_add_div t 2520
    omega
  have hpow : (y : ZMod p) ^ (2 * t)
      = (y : ZMod p) ^ (2 * (t % 2520)) := by
    -- Isolate the `5040 * _` factor first: a bare `pow_mul` after
    -- `pow_add` rewrites `2 * (t % 2520)` first (log line 121).
    have h1 : (y : ZMod p) ^ (5040 * (t / 2520)) = 1 := by
      rw [pow_mul, hy, one_pow]
    rw [hexp, pow_add, h1, mul_one]
  calc ((y : ZMod p) - 1) * ((x : ZMod p) ^ 2 + (x : ZMod p) + 1)
      = ((y : ZMod p) - 1)
          * ∑ i ∈ Finset.range (2 * t), (y : ZMod p) ^ i := by
        rw [hcast]
    _ = (y : ZMod p) ^ (2 * t) - 1 := hgeom
    _ = (y : ZMod p) ^ (2 * (t % 2520)) - 1 := by rw [hpow]

/-! ## Bool certificates -/

/-- Fuelled binary modular exponentiation (structural on fuel, so
kernel `decide` reduces it; a `WellFounded` recursion would not). -/
def powMod : ℕ → ℕ → ℕ → ℕ → ℕ
  | 0, _, _, m => 1 % m
  | fuel + 1, b, e, m =>
      if e = 0 then 1 % m
      else if e % 2 = 0 then powMod fuel ((b * b) % m) (e / 2) m
      else (b * powMod fuel ((b * b) % m) (e / 2) m) % m

theorem powMod_eq : ∀ {fuel b e m : ℕ},
    e < 2 ^ fuel → 0 < m → powMod fuel b e m = b ^ e % m := by
  intro fuel
  induction fuel with
  | zero =>
      intro b e m he _hm
      have he0 : e = 0 := by omega
      simp [powMod, he0]
  | succ fuel ih =>
      intro b e m he hm
      have he2 : e / 2 < 2 ^ fuel := by
        have h2 : 2 ^ (fuel + 1) = 2 ^ fuel + 2 ^ fuel := by
          rw [pow_succ]; omega
        omega
      have ih' := ih (b := (b * b) % m) (e := e / 2) he2 hm
      have hsq : ((b * b) % m) ^ (e / 2) % m = (b ^ 2) ^ (e / 2) % m := by
        simpa [pow_two] using (Nat.pow_mod (b * b) (e / 2) m).symm
      by_cases he0 : e = 0
      · simp [powMod, he0]
      by_cases hpar : e % 2 = 0
      · have hexp : e = 2 * (e / 2) := by omega
        show (if e = 0 then 1 % m
              else if e % 2 = 0 then powMod fuel ((b * b) % m) (e / 2) m
              else (b * powMod fuel ((b * b) % m) (e / 2) m) % m)
            = b ^ e % m
        rw [if_neg he0, if_pos hpar, ih', hsq, ← pow_mul, ← hexp]
      · have hexp : e = 2 * (e / 2) + 1 := by omega
        show (if e = 0 then 1 % m
              else if e % 2 = 0 then powMod fuel ((b * b) % m) (e / 2) m
              else (b * powMod fuel ((b * b) % m) (e / 2) m) % m)
            = b ^ e % m
        -- `Nat.mul_mod_right` is `(a * b) % b = 0`-shaped and does
        -- not match (log line 171); go via `Nat.mul_mod` both ways
        -- to absorb the inner `% m`.
        rw [if_neg he0, if_neg hpar, ih', hsq, Nat.mul_mod,
          Nat.mod_mod, ← Nat.mul_mod, ← pow_mul, ← pow_succ', ← hexp]

/-- `powMod` with fuel 14: correct for exponents `< 16384`
(covers 5040, `2*d ≤ 630`, and `(p-1)/2 ≤ 13440`). -/
def pm (b e m : ℕ) : ℕ := powMod 14 b e m

theorem pm_eq {b e m : ℕ} (he : e < 16384) (hm : 0 < m) :
    pm b e m = b ^ e % m :=
  powMod_eq (fuel := 14)
    -- NB: `by have h : _ := by norm_num; omega` parses the `; omega`
    -- inside the inner `by` (log line 181); use a term rewrite.
    (by rw [show (2 : ℕ) ^ 14 = 16384 from by norm_num]; exact he) hm

/-- One covering certificate: prime `p`, period `d` of `y^(2r) mod p`,
kill bitmask over `s < d`. -/
structure Cert where
  p : ℕ
  d : ℕ
  kill : ℕ

/-- Euler-criterion argument `w_s ≡ (4*v_s - 3*(y-1)) * (y-1) (mod p)`
with `v_s ≡ y^(2s) - 1`, in subtraction-safe Nat form. -/
def eulerArg (y p s : ℕ) : ℕ :=
  (4 * ((pm y (2 * s) p + p - 1) % p) * ((y - 1) % p)
    + 3 * (p - (y - 1) % p) * ((y - 1) % p)) % p

/-- Certificate validity, Bool form for `decide +kernel`.  Bounds
`p < 32768`, `d < 8192` keep every `pm` exponent `< 16384`.

Primality is NOT `decide (Nat.Prime c.p)`: Mathlib's
`Nat.decidablePrime` is `decidable_of_iff' _ prime_def_lt'`, i.e.
kernel trial division over ALL `m < p` (recursion depth `p`;
`p = 26881` for base 756, `Σ p = 27712` in that one command) --
the OOM (EXIT 137) culprit; Mathlib's own docstring warns against
`by decide` for primality.  Instead: Bool trial division over
`k < 182` only (`182^2 = 33124 > 32768 > p`, so this covers all
`k ≤ Nat.sqrt p`; soundness via `Nat.prime_def_le_sqrt` in
`cert_kills`).  Cost ≤ 182 `Nat.mod`s per certificate. -/
def validCert (y : ℕ) (c : Cert) : Bool :=
  decide (2 < c.p) && decide (c.p < 32768) &&
  (List.range 182).all (fun k =>
    decide (k < 2) || decide (c.p < k * k) || decide (c.p % k ≠ 0)) &&
  decide (0 < c.d) && decide (c.d < 8192) &&
  (pm y 5040 c.p == 1) && (pm y (2 * c.d) c.p == 1) &&
  (List.range c.d).all fun s => !c.kill.testBit s ||
    (pm (eulerArg y c.p s) ((c.p - 1) / 2) c.p == c.p - 1)

/-- A valid certificate whose kill bit is set at `r % d` really
kills residue `r`: Euler criterion + Fermat in `ZMod p`. -/
theorem cert_kills {y r : ℕ} {c : Cert} (hy1 : 1 ≤ y)
    (hv : validCert y c = true)
    (hk : c.kill.testBit (r % c.d) = true) :
    0 < c.p ∧ (y : ZMod c.p) ^ 5040 = 1 ∧
    ∀ a : ZMod c.p,
      ((y : ZMod c.p) - 1) * (a ^ 2 + a + 1)
        ≠ (y : ZMod c.p) ^ (2 * r) - 1 := by
  simp only [validCert, Bool.and_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hv
  obtain ⟨⟨⟨⟨⟨⟨⟨hp2, hpbound⟩, htrial⟩, hd0⟩, hdbound⟩, h5040⟩,
    hper⟩, hall⟩ := hv
  have hprime : Nat.Prime c.p := by
    rw [Nat.prime_def_le_sqrt]
    refine ⟨by omega, fun m hm2 hmsqrt hmdvd => ?_⟩
    have hm182 : m < 182 := by
      have hsqrt : Nat.sqrt c.p < 182 :=
        Nat.sqrt_lt.mpr (by omega)
      omega
    have h := (List.all_eq_true.mp htrial) m (List.mem_range.mpr hm182)
    simp only [Bool.or_eq_true, decide_eq_true_eq] at h
    rcases h with (h | h) | h
    · omega
    · have hle : m * m ≤ c.p := Nat.le_sqrt.mp hmsqrt
      omega
    · exact h (Nat.dvd_iff_mod_eq_zero.mp hmdvd)
  have : Fact c.p.Prime := ⟨hprime⟩
  have : NeZero c.p := ⟨by omega⟩
  have hp0 : (c.p : ZMod c.p) = 0 :=
    (ZMod.natCast_eq_zero_iff c.p c.p).mpr dvd_rfl
  have cast_pm : ∀ {b e : ℕ}, e < 16384 → pm b e c.p = 1 →
      (b : ZMod c.p) ^ e = 1 := by
    intro b e he hpm
    have hnat : b ^ e % c.p = 1 := by
      rw [← pm_eq he (by omega)]; exact hpm
    have hcast := congrArg (fun n : ℕ => (n : ZMod c.p)) hnat
    simpa only [ZMod.natCast_mod, Nat.cast_pow, Nat.cast_one] using hcast
  have hy5040 := cast_pm (by norm_num) h5040
  have hyper := cast_pm (by omega) hper
  refine ⟨by omega, hy5040, ?_⟩
  intro a ha
  set s := r % c.d with hs
  have hslt : s < c.d := Nat.mod_lt r hd0
  have hpow_r : (y : ZMod c.p) ^ (2 * r) = (y : ZMod c.p) ^ (2 * s) := by
    -- `2 * (c.d * (r / c.d))`, not `(2 * c.d) * (r / c.d)`:
    -- `omega` sees the latter as a distinct nonlinear atom from
    -- `c.d * (r / c.d)` in `Nat.mod_add_div` (log line 238).
    have hexp : 2 * r = 2 * s + 2 * (c.d * (r / c.d)) := by
      have hmod := Nat.mod_add_div r c.d
      omega
    -- Isolate the period factor first, as in `kill_cover`
    -- (bare `pow_mul` hits `2 * s` first; log line 239).
    have h1 : (y : ZMod c.p) ^ (2 * (c.d * (r / c.d))) = 1 := by
      rw [show 2 * (c.d * (r / c.d)) = (2 * c.d) * (r / c.d) by ring,
        pow_mul, hyper, one_pow]
    rw [hexp, pow_add, h1, mul_one]
  have heuler : pm (eulerArg y c.p s) ((c.p - 1) / 2) c.p = c.p - 1 := by
    have h := (List.all_eq_true.mp hall) s (List.mem_range.mpr hslt)
    simp only [hk, Bool.not_true, Bool.false_or, beq_iff_eq] at h
    exact h
  have hw_pow : (eulerArg y c.p s : ZMod c.p) ^ ((c.p - 1) / 2) = -1 := by
    have hnat : eulerArg y c.p s ^ ((c.p - 1) / 2) % c.p = c.p - 1 := by
      rw [← pm_eq (by omega) (by omega)]; exact heuler
    have hcast := congrArg (fun n : ℕ => (n : ZMod c.p)) hnat
    rw [ZMod.natCast_mod, Nat.cast_pow, Nat.cast_sub (by omega),
      Nat.cast_one, hp0, zero_sub] at hcast
    exact hcast
  have hw_eq : (eulerArg y c.p s : ZMod c.p)
      = (4 * ((y : ZMod c.p) ^ (2 * s) - 1)
          - 3 * ((y : ZMod c.p) - 1)) * ((y : ZMod c.p) - 1) := by
    have hv_cast : (((pm y (2 * s) c.p + c.p - 1) % c.p : ℕ) : ZMod c.p)
        = (y : ZMod c.p) ^ (2 * s) - 1 := by
      rw [ZMod.natCast_mod, Nat.cast_sub (by omega), Nat.cast_add, hp0,
        Nat.cast_one, add_zero, pm_eq (by omega) (by omega),
        ZMod.natCast_mod, Nat.cast_pow]
    have hc_cast : (((y - 1) % c.p : ℕ) : ZMod c.p)
        = (y : ZMod c.p) - 1 := by
      rw [ZMod.natCast_mod, Nat.cast_sub hy1, Nat.cast_one]
    have hsub_cast : ((c.p - (y - 1) % c.p : ℕ) : ZMod c.p)
        = -((y : ZMod c.p) - 1) := by
      rw [Nat.cast_sub (by
        have := Nat.mod_lt (y - 1) (show 0 < c.p by omega); omega),
        hp0, hc_cast, zero_sub]
    unfold eulerArg
    rw [ZMod.natCast_mod]
    simp only [Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat, hv_cast,
      hc_cast, hsub_cast]
    ring
  have hsq : (eulerArg y c.p s : ZMod c.p)
      = (((y : ZMod c.p) - 1) * (2 * a + 1)) ^ 2 := by
    rw [hw_eq, ← hpow_r]
    have ha' : (y : ZMod c.p) ^ (2 * r) - 1
        = ((y : ZMod c.p) - 1) * (a ^ 2 + a + 1) := ha.symm
    rw [ha']; ring
  rw [hsq] at hw_pow
  by_cases hb : ((y : ZMod c.p) - 1) * (2 * a + 1) = 0
  · rw [hb] at hw_pow
    have hne : (c.p - 1) / 2 ≠ 0 := by omega
    -- `hw_pow : (0^2)^((c.p-1)/2) = -1` simplifies to `False`
    -- (nontriviality from `Fact c.p.Prime`), closing the goal;
    -- the previous explicit `1 = 0` derivation was dead code
    -- after this `simp` (log line 283: no goals).
    simp [hne] at hw_pow
  · rcases hprime.eq_two_or_odd with h2 | hodd
    · omega
    -- `Nat.Prime.eq_two_or_odd` already gives `hodd : c.p % 2 = 1`
    -- (the `Odd c.p` form is `eq_two_or_odd'`); parity as a mod
    -- equation is all `omega` needs below.
    have hpar : c.p % 2 = 1 := hodd
    have hflt := ZMod.pow_card_sub_one_eq_one
      (a := ((y : ZMod c.p) - 1) * (2 * a + 1)) hb
    have hexp2 : ((((y : ZMod c.p) - 1) * (2 * a + 1)) ^ 2)
          ^ ((c.p - 1) / 2)
        = (((y : ZMod c.p) - 1) * (2 * a + 1)) ^ (c.p - 1) := by
      rw [← pow_mul, show 2 * ((c.p - 1) / 2) = c.p - 1 by omega]
    rw [hexp2, hflt] at hw_pow
    have h20 : (2 : ZMod c.p) = 0 := by
      have h := congrArg (fun z : ZMod c.p => z + 1) hw_pow
      simpa [one_add_one_eq_two] using h
    have hdvd : c.p ∣ 2 :=
      (ZMod.natCast_eq_zero_iff 2 c.p).mp (by simpa using h20)
    have hle := Nat.le_of_dvd (by norm_num) hdvd
    omega

/-! ## Certificate table (generated; primes ordered by coverage)

`⟨p, d, kill⟩` per certificate; kill masks in hex, bit `s` =
residue class `r ≡ s (mod d)` killed by `p`. -/

-- NB: if-chain, not literal pattern matching, so kernel `decide`
-- reduction is accelerated `Nat.decEq` comparisons only (no
-- match-trie / brecOn unfolding).  No equation lemmas are used:
-- `certs` is only ever evaluated at concrete bases by `decide`.
def certs (y : ℕ) : List Cert :=
  if y = 72 then
      [⟨11, 5, 0x15⟩,
       ⟨241, 60, 0xdb17ebf46d94514⟩,
       ⟨37, 18, 0x238ec⟩,
       ⟨211, 105, 0x12ac80fd956dcee53cb2c3588c4⟩,
       ⟨43, 21, 0x9f914⟩,
       ⟨449, 56, 0x1b5c0354f2e741⟩,
       ⟨97, 24, 0x19f0d4⟩,
       ⟨271, 45, 0x1043d05e55b8⟩]
  else if y = 132 then
      [⟨71, 35, 0xcfcc5a2d⟩,
       ⟨61, 30, 0x18d4e7d0⟩,
       ⟨13, 6, 0x2c⟩,
       ⟨5, 2, 0x1⟩,
       ⟨113, 56, 0xa207296b1fba4d⟩,
       ⟨271, 45, 0x8bd8e390bb8⟩,
       ⟨281, 70, 0x298d558cb448f5e245⟩,
       ⟨211, 35, 0x446336574⟩,
       ⟨601, 12, 0xa84⟩]
  else if y = 156 then
      [⟨71, 5, 0x1d⟩,
       ⟨37, 6, 0x3c⟩,
       ⟨41, 10, 0x16d⟩,
       ⟨631, 315, 0x26affd244f9987c5cc519d1f0ccf9125ffab21518de05aacd3e11d271668e4b887cb355a07b18a8⟩,
       ⟨17, 8, 0x71⟩,
       ⟨19, 9, 0x194⟩,
       ⟨281, 70, 0x1d6c1dc08986756909⟩,
       ⟨73, 4, 0x8⟩]
  else if y = 180 then
      [⟨11, 5, 0x7⟩,
       ⟨29, 7, 0x1d⟩,
       ⟨71, 35, 0x691c1c4bf⟩,
       ⟨241, 20, 0x85a1c⟩,
       ⟨43, 7, 0x42⟩]
  else if y = 192 then
      [⟨101, 2, 0x3⟩]
  else if y = 200 then
      [⟨241, 20, 0xf45f6⟩,
       ⟨11, 5, 0xd⟩,
       ⟨13, 2, 0x2⟩]
  else if y = 240 then
      [⟨17, 4, 0xd⟩,
       ⟨113, 14, 0xef5⟩,
       ⟨337, 56, 0x2f64b179ef3ae0⟩,
       ⟨13, 6, 0x2c⟩,
       ⟨211, 105, 0xc36cadeb335ed4db0c113ab910⟩,
       ⟨379, 63, 0x3241077da87d46f4⟩,
       ⟨271, 45, 0x1c8d3523b534⟩,
       ⟨71, 35, 0x65d601ae9⟩]
  else if y = 272 then
      [⟨281, 70, 0x127c47eecf3152ded1⟩,
       ⟨757, 63, 0x550af1e45be7ed64⟩,
       ⟨631, 21, 0xcc5f4⟩,
       ⟨127, 63, 0x75bd064c64c17b5c⟩,
       ⟨109, 18, 0x2b8ac⟩,
       ⟨73, 36, 0xd397d9058⟩,
       ⟨71, 35, 0xd0538d7d⟩,
       ⟨113, 56, 0x487094fa8d8af9⟩,
       ⟨29, 14, 0x11b1⟩]
  else if y = 312 then
      [⟨41, 5, 0x17⟩,
       ⟨61, 30, 0x3a6532e⟩,
       ⟨7, 3, 0x2⟩]
  else if y = 380 then
      [⟨97, 8, 0xbc⟩,
       ⟨701, 35, 0x523d1f9c9⟩,
       ⟨2341, 45, 0x1ec9ef244e18⟩,
       ⟨631, 315, 0x613219d466a4d5df140878be9735b473de55ab036143606ad53de716d674be8f08147dd592b315c⟩,
       ⟨281, 28, 0x66e6a29⟩,
       ⟨17, 8, 0x49⟩]
  else if y = 416 then
      [⟨409, 12, 0x77e⟩,
       ⟨17, 4, 0x9⟩]
  else if y = 420 then
      [⟨109, 9, 0x1dc⟩,
       ⟨11, 5, 0xd⟩,
       ⟨31, 15, 0x7e28⟩,
       ⟨379, 63, 0x1e625b5cb9a77450⟩,
       ⟨631, 315, 0xda52d80a350aef16951f6eee445c7341af89e33a69965cc791f582ce3a227776f8a968f750ac50⟩,
       ⟨29, 14, 0x3985⟩,
       ⟨241, 120, 0xc94ad6cf0bbb07f3f6590301f222f0⟩,
       ⟨281, 20, 0xd18b5⟩,
       ⟨61, 30, 0x74ca65c⟩,
       ⟨113, 14, 0x30a9⟩]
  else if y = 432 then
      [⟨127, 21, 0x73fce⟩,
       ⟨61, 15, 0x7696⟩,
       ⟨71, 35, 0x31ca0b17d⟩,
       ⟨11, 5, 0x3⟩]
  else if y = 552 then
      [⟨11, 5, 0xd⟩,
       ⟨113, 28, 0x6dde81d⟩,
       ⟨281, 14, 0xfe1⟩,
       ⟨17, 4, 0x9⟩,
       ⟨13, 6, 0x2c⟩,
       ⟨673, 168, 0x61fb7c246b05e884c83b28c2eaa3c5596fead23618⟩,
       ⟨181, 45, 0xa0c8678dad4⟩,
       ⟨37, 9, 0x190⟩]
  else if y = 576 then
      [⟨17, 4, 0x7⟩,
       ⟨193, 8, 0xca⟩]
  else if y = 596 then
      [⟨101, 2, 0x3⟩]
  else if y = 600 then
      [⟨37, 6, 0x3c⟩,
       ⟨401, 8, 0xcd⟩,
       ⟨71, 7, 0x4d⟩,
       ⟨661, 30, 0x271abbb8⟩,
       ⟨17, 8, 0xb1⟩,
       ⟨127, 63, 0x22f5e88dc34cb0ec⟩,
       ⟨433, 18, 0x1f0d0⟩]
  else if y = 632 then
      [⟨97, 4, 0xe⟩,
       ⟨5, 2, 0x1⟩]
  else if y = 720 then
      [⟨73, 4, 0xe⟩,
       ⟨929, 8, 0xf1⟩]
  else if y = 740 then
      [⟨17, 4, 0xb⟩,
       ⟨337, 56, 0x4e57a64f8bed60⟩,
       ⟨281, 140, 0x1651f7db91da63fc039a47624107597296b⟩,
       ⟨43, 21, 0x1c075a⟩,
       ⟨211, 5, 0x6⟩,
       ⟨7, 3, 0x4⟩]
  else if y = 756 then
      [⟨617, 4, 0xd⟩,
       ⟨26881, 120, 0x8879f1f75efff8f8e6c398300eb4ac⟩,
       ⟨43, 21, 0x1d25cc⟩,
       ⟨127, 63, 0x6ea96f0483da55d8⟩,
       ⟨13, 6, 0x2c⟩,
       ⟨31, 15, 0x45e8⟩]
  else if y = 812 then
      [⟨577, 36, 0xabf786b5c⟩,
       ⟨41, 10, 0x16d⟩,
       ⟨337, 24, 0xe36b54⟩,
       ⟨71, 35, 0x5eaaf60c1⟩,
       ⟨13, 6, 0x2c⟩,
       ⟨37, 18, 0x238ec⟩,
       ⟨211, 21, 0xd06dc⟩,
       ⟨11, 5, 0x5⟩]
  else if y = 816 then
      [⟨13, 3, 0x6⟩,
       ⟨541, 30, 0x3eed9f88⟩,
       ⟨41, 5, 0x3⟩,
       ⟨61, 10, 0xd2⟩]
  else if y = 852 then
      [⟨41, 2, 0x3⟩]
  else if y = 972 then
      [⟨241, 4, 0xe⟩,
       ⟨5, 2, 0x1⟩]
  else if y = 992 then
      [⟨11, 5, 0xd⟩,
       ⟨883, 63, 0x5f9dbdd66c659ce0⟩,
       ⟨29, 7, 0x1d⟩,
       ⟨113, 28, 0x8d479ed⟩,
       ⟨337, 168, 0x1f9c55a881be670525b2dda6d250733ec08ad51cfc⟩,
       ⟨71, 35, 0x5eca870a9⟩,
       ⟨241, 40, 0x68213127f0⟩]
  else if y = 1020 then
      [⟨101, 2, 0x3⟩]
  else if y = 1032 then
      [⟨29, 2, 0x3⟩]
  else if y = 1056 then
      [⟨17, 4, 0xd⟩,
       ⟨127, 21, 0x11beb8⟩,
       ⟨421, 42, 0x3de7a8ea8c0⟩,
       ⟨241, 120, 0xa90012a7c63adaecc5b466eb6b8c7c⟩,
       ⟨113, 56, 0xe8a0d4b53eba19⟩,
       ⟨739, 9, 0x198⟩,
       ⟨4241, 20, 0x5030d⟩,
       ⟨229, 6, 0x18⟩]
  else if y = 1100 then
      [⟨113, 7, 0x1f⟩,
       ⟨71, 35, 0x32a1c2a6f⟩,
       ⟨29, 14, 0x2ac1⟩,
       ⟨31, 5, 0x6⟩]
  else if y = 1136 then
      [⟨29, 7, 0x4f⟩,
       ⟨43, 21, 0x1cce92⟩,
       ⟨547, 21, 0x236f8⟩]
  else if y = 1152 then
      [⟨13, 2, 0x2⟩,
       ⟨5, 2, 0x1⟩]
  else if y = 1200 then
      [⟨43, 7, 0x5e⟩,
       ⟨29, 14, 0x11b1⟩]
  else if y = 1260 then
      [⟨17, 4, 0xd⟩,
       ⟨73, 18, 0x2b6f8⟩,
       ⟨11, 5, 0x15⟩,
       ⟨31, 15, 0x28fc⟩,
       ⟨113, 56, 0xc411cd6ec1bb59⟩,
       ⟨71, 35, 0x378d53849⟩,
       ⟨281, 70, 0x3920024f19977dd331⟩]
  else if y = 1296 then
      [⟨41, 5, 0x17⟩,
       ⟨337, 7, 0x5e⟩,
       ⟨631, 35, 0x2d1f0b432⟩]
  else if y = 1332 then
      [⟨337, 21, 0x1dfd28⟩,
       ⟨5, 2, 0x1⟩,
       ⟨113, 56, 0xa920c2f3eda91d⟩,
       ⟨211, 105, 0x1c278786f19d2890bb845edd68c⟩,
       ⟨127, 63, 0x5a58994418fbacdc⟩,
       ⟨29, 14, 0x2ac1⟩,
       ⟨17, 8, 0x49⟩]
  else if y = 1416 then
      [⟨977, 4, 0xf⟩]
  else if y = 1452 then
      [⟨241, 10, 0x3fc⟩,
       ⟨41, 20, 0x5f33⟩]
  else if y = 1460 then
      [⟨761, 4, 0xf⟩]
  else if y = 1500 then
      [⟨701, 10, 0x36b⟩,
       ⟨11, 5, 0x7⟩,
       ⟨17, 2, 0x1⟩]
  else if y = 1532 then
      [⟨17, 4, 0xd⟩,
       ⟨193, 12, 0x76a⟩]
  else if y = 1560 then
      [⟨577, 8, 0xf8⟩,
       ⟨41, 10, 0x3a9⟩,
       ⟨43, 21, 0x12e674⟩,
       ⟨379, 63, 0x3f4b60e9bcd19d04⟩,
       ⟨17, 2, 0x1⟩,
       ⟨181, 90, 0x263a4eab92e32541eeef054⟩,
       ⟨71, 35, 0x5eca870a9⟩]
  else if y = 1620 then
      [⟨53, 2, 0x1⟩,
       ⟨13, 2, 0x2⟩]
  else if y = 1640 then
      [⟨577, 36, 0xbb1ff5174⟩,
       ⟨673, 168, 0x470983dd745923bd199697977e74ef9caa0656b194⟩,
       ⟨601, 4, 0xc⟩,
       ⟨17, 4, 0x9⟩,
       ⟨73, 36, 0xcdbcaac24⟩,
       ⟨113, 56, 0x874b6970dd80dd⟩,
       ⟨61, 30, 0x74ca65c⟩,
       ⟨181, 45, 0x198f25278cc⟩,
       ⟨631, 63, 0x409443a41757cd58⟩,
       ⟨421, 5, 0x4⟩]
  else if y = 1692 then
      [⟨17, 4, 0xb⟩,
       ⟨5, 2, 0x1⟩]
  else if y = 1776 then
      [⟨131, 5, 0x1b⟩,
       ⟨109, 18, 0x1a7b0⟩,
       ⟨13, 2, 0x2⟩,
       ⟨61, 30, 0x3a6532e⟩]
  else if y = 1820 then
      [⟨41, 5, 0x7⟩,
       ⟨31, 15, 0x6e12⟩,
       ⟨811, 15, 0x29ac⟩]
  else if y = 1860 then
      [⟨71, 5, 0x1d⟩,
       ⟨601, 60, 0x17e9609b6ed4f8e⟩,
       ⟨17, 8, 0x53⟩,
       ⟨641, 40, 0x452db0fc53⟩]
  else if y = 1892 then
      [⟨73, 18, 0x27dd4⟩,
       ⟨127, 63, 0x1b776c235a3c5ac4⟩,
       ⟨211, 105, 0x1b8db1d9c2df116a1c2b447da1c⟩,
       ⟨41, 20, 0x9a1e9⟩,
       ⟨337, 168, 0x8300e53caa44aa794e01825fd1d7e726c9cfd717f4⟩,
       ⟨37, 18, 0x1b6c4⟩,
       ⟨17, 8, 0xb1⟩,
       ⟨97, 24, 0x4eb868⟩]
  else if y = 1896 then
      [⟨17, 4, 0xb⟩,
       ⟨293, 2, 0x1⟩]
  else if y = 1980 then
      [⟨127, 9, 0x1bc⟩,
       ⟨521, 5, 0xd⟩,
       ⟨953, 7, 0x55⟩,
       ⟨211, 105, 0xb732f8a4f8421f251f4ced1aac⟩,
       ⟨17, 4, 0x9⟩,
       ⟨193, 8, 0x74⟩,
       ⟨71, 35, 0xfb9883a5⟩,
       ⟨673, 84, 0x43183a5db0e9488e57a78⟩]
  else if y = 1992 then
      [⟨89, 2, 0x3⟩]
  else []

/-- Covering primes per base: the `p`-components of `certs`
(corrected v1 table, pruned and coverage-ordered; see header). -/
def coverPrimes (y : ℕ) : List ℕ := (certs y).map Cert.p

/-! ## Dispatch -/

/-- Generic dispatch: valid certificates + covering check
(`allow = true` permits the pronic residue `r = 1`) force
`t % 2520 = 1` with `y` pronic. -/
theorem dispatch_of_certs {x y t : ℕ} (hy1 : 1 ≤ y) (allow : Bool)
    (hallow : allow = true → y ∈ pronicBases)
    (hvalid : (certs y).all (validCert y) = true)
    (hcover : (List.range 2520).all (fun r =>
      (allow && decide (r = 1)) ||
        (certs y).any (fun c => c.kill.testBit (r % c.d))) = true)
    (h : x ^ 2 + x + 1 = repunit y (2 * t)) :
    t % 2520 = 1 ∧ y ∈ pronicBases := by
  have kill_at : allow = false ∨ t % 2520 ≠ 1 → False := by
    intro hcond
    have hrlt : t % 2520 < 2520 := Nat.mod_lt t (by norm_num)
    have hmem : t % 2520 ∈ List.range 2520 := List.mem_range.mpr hrlt
    have hcov := (List.all_eq_true.mp hcover) (t % 2520) hmem
    rw [Bool.or_eq_true] at hcov
    rcases hcov with hleft | hright
    · simp only [Bool.and_eq_true, decide_eq_true_eq] at hleft
      obtain ⟨ha, hr1⟩ := hleft
      rcases hcond with hf | hne
      · rw [hf] at ha; exact Bool.false_ne_true ha
      · exact hne hr1
    · rw [List.any_eq_true] at hright
      obtain ⟨c, hcmem, hk⟩ := hright
      have hv := (List.all_eq_true.mp hvalid) c hcmem
      obtain ⟨hp, hy5040, hc⟩ := cert_kills hy1 hv hk
      exact kill_cover hp hy5040 hc h
  cases hallow_eq : allow with
  | true =>
      by_cases hr : t % 2520 = 1
      · exact ⟨hr, hallow hallow_eq⟩
      · exact (kill_at (Or.inr hr)).elim
  | false =>
      exact (kill_at (Or.inl hallow_eq)).elim

/-! ## Per-base lemmas (generated; one command per base so each
`decide +kernel` gets its own elaboration budget) -/

set_option maxRecDepth 10000 in
private theorem base_72_valid :
    (certs 72).all (validCert 72) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_72_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 72).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_72 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 72 (2 * t)) :
    t % 2520 = 1 ∧ (72 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 72) (by norm_num) true (by decide)
    base_72_valid base_72_cover h

set_option maxRecDepth 10000 in
private theorem base_132_valid :
    (certs 132).all (validCert 132) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_132_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 132).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_132 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 132 (2 * t)) :
    t % 2520 = 1 ∧ (132 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 132) (by norm_num) true (by decide)
    base_132_valid base_132_cover h

set_option maxRecDepth 10000 in
private theorem base_156_valid :
    (certs 156).all (validCert 156) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_156_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 156).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_156 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 156 (2 * t)) :
    t % 2520 = 1 ∧ (156 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 156) (by norm_num) true (by decide)
    base_156_valid base_156_cover h

set_option maxRecDepth 10000 in
private theorem base_180_valid :
    (certs 180).all (validCert 180) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_180_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 180).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_180 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 180 (2 * t)) :
    t % 2520 = 1 ∧ (180 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 180) (by norm_num) false (by decide)
    base_180_valid base_180_cover h

set_option maxRecDepth 10000 in
private theorem base_192_valid :
    (certs 192).all (validCert 192) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_192_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 192).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_192 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 192 (2 * t)) :
    t % 2520 = 1 ∧ (192 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 192) (by norm_num) false (by decide)
    base_192_valid base_192_cover h

set_option maxRecDepth 10000 in
private theorem base_200_valid :
    (certs 200).all (validCert 200) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_200_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 200).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_200 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 200 (2 * t)) :
    t % 2520 = 1 ∧ (200 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 200) (by norm_num) false (by decide)
    base_200_valid base_200_cover h

set_option maxRecDepth 10000 in
private theorem base_240_valid :
    (certs 240).all (validCert 240) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_240_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 240).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_240 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 240 (2 * t)) :
    t % 2520 = 1 ∧ (240 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 240) (by norm_num) true (by decide)
    base_240_valid base_240_cover h

set_option maxRecDepth 10000 in
private theorem base_272_valid :
    (certs 272).all (validCert 272) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_272_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 272).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_272 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 272 (2 * t)) :
    t % 2520 = 1 ∧ (272 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 272) (by norm_num) true (by decide)
    base_272_valid base_272_cover h

set_option maxRecDepth 10000 in
private theorem base_312_valid :
    (certs 312).all (validCert 312) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_312_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 312).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_312 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 312 (2 * t)) :
    t % 2520 = 1 ∧ (312 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 312) (by norm_num) false (by decide)
    base_312_valid base_312_cover h

set_option maxRecDepth 10000 in
private theorem base_380_valid :
    (certs 380).all (validCert 380) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_380_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 380).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_380 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 380 (2 * t)) :
    t % 2520 = 1 ∧ (380 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 380) (by norm_num) true (by decide)
    base_380_valid base_380_cover h

set_option maxRecDepth 10000 in
private theorem base_416_valid :
    (certs 416).all (validCert 416) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_416_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 416).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_416 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 416 (2 * t)) :
    t % 2520 = 1 ∧ (416 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 416) (by norm_num) false (by decide)
    base_416_valid base_416_cover h

set_option maxRecDepth 10000 in
private theorem base_420_valid :
    (certs 420).all (validCert 420) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_420_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 420).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_420 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 420 (2 * t)) :
    t % 2520 = 1 ∧ (420 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 420) (by norm_num) true (by decide)
    base_420_valid base_420_cover h

set_option maxRecDepth 10000 in
private theorem base_432_valid :
    (certs 432).all (validCert 432) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_432_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 432).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_432 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 432 (2 * t)) :
    t % 2520 = 1 ∧ (432 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 432) (by norm_num) false (by decide)
    base_432_valid base_432_cover h

set_option maxRecDepth 10000 in
private theorem base_552_valid :
    (certs 552).all (validCert 552) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_552_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 552).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_552 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 552 (2 * t)) :
    t % 2520 = 1 ∧ (552 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 552) (by norm_num) true (by decide)
    base_552_valid base_552_cover h

set_option maxRecDepth 10000 in
private theorem base_576_valid :
    (certs 576).all (validCert 576) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_576_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 576).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_576 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 576 (2 * t)) :
    t % 2520 = 1 ∧ (576 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 576) (by norm_num) false (by decide)
    base_576_valid base_576_cover h

set_option maxRecDepth 10000 in
private theorem base_596_valid :
    (certs 596).all (validCert 596) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_596_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 596).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_596 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 596 (2 * t)) :
    t % 2520 = 1 ∧ (596 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 596) (by norm_num) false (by decide)
    base_596_valid base_596_cover h

set_option maxRecDepth 10000 in
private theorem base_600_valid :
    (certs 600).all (validCert 600) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_600_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 600).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_600 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 600 (2 * t)) :
    t % 2520 = 1 ∧ (600 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 600) (by norm_num) true (by decide)
    base_600_valid base_600_cover h

set_option maxRecDepth 10000 in
private theorem base_632_valid :
    (certs 632).all (validCert 632) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_632_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 632).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_632 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 632 (2 * t)) :
    t % 2520 = 1 ∧ (632 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 632) (by norm_num) false (by decide)
    base_632_valid base_632_cover h

set_option maxRecDepth 10000 in
private theorem base_720_valid :
    (certs 720).all (validCert 720) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_720_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 720).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_720 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 720 (2 * t)) :
    t % 2520 = 1 ∧ (720 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 720) (by norm_num) false (by decide)
    base_720_valid base_720_cover h

set_option maxRecDepth 10000 in
private theorem base_740_valid :
    (certs 740).all (validCert 740) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_740_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 740).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_740 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 740 (2 * t)) :
    t % 2520 = 1 ∧ (740 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 740) (by norm_num) false (by decide)
    base_740_valid base_740_cover h

set_option maxRecDepth 10000 in
private theorem base_756_valid :
    (certs 756).all (validCert 756) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_756_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 756).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_756 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 756 (2 * t)) :
    t % 2520 = 1 ∧ (756 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 756) (by norm_num) true (by decide)
    base_756_valid base_756_cover h

set_option maxRecDepth 10000 in
private theorem base_812_valid :
    (certs 812).all (validCert 812) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_812_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 812).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_812 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 812 (2 * t)) :
    t % 2520 = 1 ∧ (812 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 812) (by norm_num) true (by decide)
    base_812_valid base_812_cover h

set_option maxRecDepth 10000 in
private theorem base_816_valid :
    (certs 816).all (validCert 816) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_816_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 816).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_816 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 816 (2 * t)) :
    t % 2520 = 1 ∧ (816 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 816) (by norm_num) false (by decide)
    base_816_valid base_816_cover h

set_option maxRecDepth 10000 in
private theorem base_852_valid :
    (certs 852).all (validCert 852) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_852_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 852).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_852 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 852 (2 * t)) :
    t % 2520 = 1 ∧ (852 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 852) (by norm_num) false (by decide)
    base_852_valid base_852_cover h

set_option maxRecDepth 10000 in
private theorem base_972_valid :
    (certs 972).all (validCert 972) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_972_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 972).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_972 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 972 (2 * t)) :
    t % 2520 = 1 ∧ (972 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 972) (by norm_num) false (by decide)
    base_972_valid base_972_cover h

set_option maxRecDepth 10000 in
private theorem base_992_valid :
    (certs 992).all (validCert 992) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_992_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 992).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_992 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 992 (2 * t)) :
    t % 2520 = 1 ∧ (992 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 992) (by norm_num) true (by decide)
    base_992_valid base_992_cover h

set_option maxRecDepth 10000 in
private theorem base_1020_valid :
    (certs 1020).all (validCert 1020) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1020_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1020).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1020 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1020 (2 * t)) :
    t % 2520 = 1 ∧ (1020 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1020) (by norm_num) false (by decide)
    base_1020_valid base_1020_cover h

set_option maxRecDepth 10000 in
private theorem base_1032_valid :
    (certs 1032).all (validCert 1032) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1032_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1032).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1032 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1032 (2 * t)) :
    t % 2520 = 1 ∧ (1032 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1032) (by norm_num) false (by decide)
    base_1032_valid base_1032_cover h

set_option maxRecDepth 10000 in
private theorem base_1056_valid :
    (certs 1056).all (validCert 1056) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1056_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 1056).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1056 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1056 (2 * t)) :
    t % 2520 = 1 ∧ (1056 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1056) (by norm_num) true (by decide)
    base_1056_valid base_1056_cover h

set_option maxRecDepth 10000 in
private theorem base_1100_valid :
    (certs 1100).all (validCert 1100) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1100_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1100).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1100 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1100 (2 * t)) :
    t % 2520 = 1 ∧ (1100 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1100) (by norm_num) false (by decide)
    base_1100_valid base_1100_cover h

set_option maxRecDepth 10000 in
private theorem base_1136_valid :
    (certs 1136).all (validCert 1136) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1136_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1136).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1136 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1136 (2 * t)) :
    t % 2520 = 1 ∧ (1136 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1136) (by norm_num) false (by decide)
    base_1136_valid base_1136_cover h

set_option maxRecDepth 10000 in
private theorem base_1152_valid :
    (certs 1152).all (validCert 1152) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1152_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1152).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1152 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1152 (2 * t)) :
    t % 2520 = 1 ∧ (1152 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1152) (by norm_num) false (by decide)
    base_1152_valid base_1152_cover h

set_option maxRecDepth 10000 in
private theorem base_1200_valid :
    (certs 1200).all (validCert 1200) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1200_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1200).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1200 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1200 (2 * t)) :
    t % 2520 = 1 ∧ (1200 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1200) (by norm_num) false (by decide)
    base_1200_valid base_1200_cover h

set_option maxRecDepth 10000 in
private theorem base_1260_valid :
    (certs 1260).all (validCert 1260) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1260_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 1260).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1260 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1260 (2 * t)) :
    t % 2520 = 1 ∧ (1260 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1260) (by norm_num) true (by decide)
    base_1260_valid base_1260_cover h

set_option maxRecDepth 10000 in
private theorem base_1296_valid :
    (certs 1296).all (validCert 1296) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1296_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1296).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1296 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1296 (2 * t)) :
    t % 2520 = 1 ∧ (1296 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1296) (by norm_num) false (by decide)
    base_1296_valid base_1296_cover h

set_option maxRecDepth 10000 in
private theorem base_1332_valid :
    (certs 1332).all (validCert 1332) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1332_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 1332).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1332 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1332 (2 * t)) :
    t % 2520 = 1 ∧ (1332 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1332) (by norm_num) true (by decide)
    base_1332_valid base_1332_cover h

set_option maxRecDepth 10000 in
private theorem base_1416_valid :
    (certs 1416).all (validCert 1416) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1416_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1416).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1416 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1416 (2 * t)) :
    t % 2520 = 1 ∧ (1416 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1416) (by norm_num) false (by decide)
    base_1416_valid base_1416_cover h

set_option maxRecDepth 10000 in
private theorem base_1452_valid :
    (certs 1452).all (validCert 1452) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1452_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1452).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1452 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1452 (2 * t)) :
    t % 2520 = 1 ∧ (1452 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1452) (by norm_num) false (by decide)
    base_1452_valid base_1452_cover h

set_option maxRecDepth 10000 in
private theorem base_1460_valid :
    (certs 1460).all (validCert 1460) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1460_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1460).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1460 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1460 (2 * t)) :
    t % 2520 = 1 ∧ (1460 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1460) (by norm_num) false (by decide)
    base_1460_valid base_1460_cover h

set_option maxRecDepth 10000 in
private theorem base_1500_valid :
    (certs 1500).all (validCert 1500) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1500_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1500).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1500 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1500 (2 * t)) :
    t % 2520 = 1 ∧ (1500 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1500) (by norm_num) false (by decide)
    base_1500_valid base_1500_cover h

set_option maxRecDepth 10000 in
private theorem base_1532_valid :
    (certs 1532).all (validCert 1532) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1532_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1532).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1532 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1532 (2 * t)) :
    t % 2520 = 1 ∧ (1532 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1532) (by norm_num) false (by decide)
    base_1532_valid base_1532_cover h

set_option maxRecDepth 10000 in
private theorem base_1560_valid :
    (certs 1560).all (validCert 1560) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1560_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 1560).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1560 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1560 (2 * t)) :
    t % 2520 = 1 ∧ (1560 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1560) (by norm_num) true (by decide)
    base_1560_valid base_1560_cover h

set_option maxRecDepth 10000 in
private theorem base_1620_valid :
    (certs 1620).all (validCert 1620) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1620_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1620).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1620 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1620 (2 * t)) :
    t % 2520 = 1 ∧ (1620 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1620) (by norm_num) false (by decide)
    base_1620_valid base_1620_cover h

set_option maxRecDepth 10000 in
private theorem base_1640_valid :
    (certs 1640).all (validCert 1640) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1640_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 1640).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1640 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1640 (2 * t)) :
    t % 2520 = 1 ∧ (1640 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1640) (by norm_num) true (by decide)
    base_1640_valid base_1640_cover h

set_option maxRecDepth 10000 in
private theorem base_1692_valid :
    (certs 1692).all (validCert 1692) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1692_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1692).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1692 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1692 (2 * t)) :
    t % 2520 = 1 ∧ (1692 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1692) (by norm_num) false (by decide)
    base_1692_valid base_1692_cover h

set_option maxRecDepth 10000 in
private theorem base_1776_valid :
    (certs 1776).all (validCert 1776) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1776_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1776).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1776 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1776 (2 * t)) :
    t % 2520 = 1 ∧ (1776 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1776) (by norm_num) false (by decide)
    base_1776_valid base_1776_cover h

set_option maxRecDepth 10000 in
private theorem base_1820_valid :
    (certs 1820).all (validCert 1820) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1820_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1820).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1820 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1820 (2 * t)) :
    t % 2520 = 1 ∧ (1820 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1820) (by norm_num) false (by decide)
    base_1820_valid base_1820_cover h

set_option maxRecDepth 10000 in
private theorem base_1860_valid :
    (certs 1860).all (validCert 1860) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1860_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1860).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1860 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1860 (2 * t)) :
    t % 2520 = 1 ∧ (1860 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1860) (by norm_num) false (by decide)
    base_1860_valid base_1860_cover h

set_option maxRecDepth 10000 in
private theorem base_1892_valid :
    (certs 1892).all (validCert 1892) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1892_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 1892).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1892 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1892 (2 * t)) :
    t % 2520 = 1 ∧ (1892 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1892) (by norm_num) true (by decide)
    base_1892_valid base_1892_cover h

set_option maxRecDepth 10000 in
private theorem base_1896_valid :
    (certs 1896).all (validCert 1896) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1896_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1896).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1896 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1896 (2 * t)) :
    t % 2520 = 1 ∧ (1896 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1896) (by norm_num) false (by decide)
    base_1896_valid base_1896_cover h

set_option maxRecDepth 10000 in
private theorem base_1980_valid :
    (certs 1980).all (validCert 1980) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1980_cover :
    (List.range 2520).all (fun r =>
      (true && decide (r = 1)) ||
        (certs 1980).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1980 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1980 (2 * t)) :
    t % 2520 = 1 ∧ (1980 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1980) (by norm_num) true (by decide)
    base_1980_valid base_1980_cover h

set_option maxRecDepth 10000 in
private theorem base_1992_valid :
    (certs 1992).all (validCert 1992) = true := by
  decide +kernel

set_option maxRecDepth 10000 in
private theorem base_1992_cover :
    (List.range 2520).all (fun r =>
      (false && decide (r = 1)) ||
        (certs 1992).any (fun c => c.kill.testBit (r % c.d))) = true := by
  decide +kernel

private theorem base_1992 {x t : ℕ}
    (h : x ^ 2 + x + 1 = repunit 1992 (2 * t)) :
    t % 2520 = 1 ∧ (1992 : ℕ) ∈ pronicBases :=
  dispatch_of_certs (y := 1992) (by norm_num) false (by decide)
    base_1992_valid base_1992_cover h

/-- Dispatch target: the 33 FULL bases die outright; the 19 pronic
bases die unless `t % 2520 = 1`.  (`_ht` is not needed for this
conclusion; `t % 2520 = 1` with `t ≥ 3` gives `t ≥ 2521`.) -/
theorem closed_small_52 {x y t : ℕ} (_ht : 3 ≤ t)
    (hy : y ∈ [72, 132, 156, 180, 192, 200, 240, 272, 312, 380,
      416, 420, 432, 552, 576, 596, 600, 632, 720, 740, 756,
      812, 816, 852, 972, 992, 1020, 1032, 1056, 1100, 1136,
      1152, 1200, 1260, 1296, 1332, 1416, 1452, 1460, 1500,
      1532, 1560, 1620, 1640, 1692, 1776, 1820, 1860, 1892,
      1896, 1980, 1992])
    (h : x ^ 2 + x + 1 = repunit y (2 * t)) :
    t % 2520 = 1 ∧ y ∈ [72, 132, 156, 240, 272, 380, 420, 552,
      600, 756, 812, 992, 1056, 1260, 1332, 1560, 1640, 1892,
      1980] := by
  simp only [List.mem_cons] at hy
  rcases hy with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
      | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
      | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
      | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
      | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | h
  · exact base_72 h
  · exact base_132 h
  · exact base_156 h
  · exact base_180 h
  · exact base_192 h
  · exact base_200 h
  · exact base_240 h
  · exact base_272 h
  · exact base_312 h
  · exact base_380 h
  · exact base_416 h
  · exact base_420 h
  · exact base_432 h
  · exact base_552 h
  · exact base_576 h
  · exact base_596 h
  · exact base_600 h
  · exact base_632 h
  · exact base_720 h
  · exact base_740 h
  · exact base_756 h
  · exact base_812 h
  · exact base_816 h
  · exact base_852 h
  · exact base_972 h
  · exact base_992 h
  · exact base_1020 h
  · exact base_1032 h
  · exact base_1056 h
  · exact base_1100 h
  · exact base_1136 h
  · exact base_1152 h
  · exact base_1200 h
  · exact base_1260 h
  · exact base_1296 h
  · exact base_1332 h
  · exact base_1416 h
  · exact base_1452 h
  · exact base_1460 h
  · exact base_1500 h
  · exact base_1532 h
  · exact base_1560 h
  · exact base_1620 h
  · exact base_1640 h
  · exact base_1692 h
  · exact base_1776 h
  · exact base_1820 h
  · exact base_1860 h
  · exact base_1892 h
  · exact base_1896 h
  · exact base_1980 h
  · exact base_1992 h
  · simp at h

end GoormaghtighH2ClosedSmall52
