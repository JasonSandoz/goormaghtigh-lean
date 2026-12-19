import Mathlib.Algebra.Ring.Parity
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Ring

/-!
# q-adic aligned layer for H1 finite bases (SKELETON, unchecked)

Status: design skeleton only. Zero Lean checks have been run on this file.
No theorem below is claimed proved from first principles: every open step
is an explicit field of `QadicInterface`, and the master theorems are
conditional on that interface. Assembly plan: concatenate after
`quad_ideal_bridge.lean` and `small_bases_3_4_7.lean` (both scratch files,
not importable modules), then discharge interface fields one by one.

Mathematical content (audited on paper, `lab/jay-three-claims-audit.md` §2):

* Order `O_a = ℤ[ω_a]`, `ω_a² = r_a·ω_a - s_a`, `disc = -(a-1)(3a+1)`.
  For every prime `p ∣ a`, `disc ≡ 1 (mod p)`, so `p` splits and is
  coprime to the conductor. The two primes above `p` are explicit
  congruence conditions `𝔓_p = {x + yω : p ∣ x + c·y}` and its conjugate
  `𝔓̄_p = {x + yω : p ∣ x + (r-c)·y}`, where `c` is a root of
  `X² - rX + s` modulo `p`.
* Explicit roots: `a` even ⇒ `c ∈ {0, 1}` (since `s ≡ 0 (mod p)`);
  `a` odd ⇒ `c = ±(2⁻¹ mod p)` (since `s ≡ -1/4 (mod p)`, `r = 0`).
  In both parities the derivative `2c - r ≡ ±1 (mod p)` is a unit, so
  Hensel lifting to `p^n` is the elementary one-step Newton iteration,
  no general Hensel API needed.
* Prime-power `a = p^e`: `β₋` has norm `a^(2k+2)` on a solution
  (`beta_norms` in the bridge) and is coprime to its conjugate at `p`,
  so its `p`-part lies in a single orientation. This forces the aligned
  equation `γ = ζ·γ₁·ᾱ_a^k` (or conjugate), hence `yCoeff a k = ±1`
  (`aligned_yCoeff_eq_pm_one` in the bridge), hence `seqC a k = ±1`
  (recurrence hook, `eq_seqC` in small bases).
* Generic q-adic kill: for `a ∉ {2,3,4,7}` there is a prime `q ∣ a-1`
  with `q ≥ 5`, or `q = 3 ∧ 9 ∣ a-1`, or `q = 2 ∧ 4 ∣ a-1`, and then
  `v_q(seqC a k - 1) = v_q(a-1) + v_q(binom(k,2)) < ∞` for `k ≥ 2`,
  so `seqC a k ≠ 1`; and `seqC a k ≡ 1 (mod a-1)` gives
  `seqC a k ≠ -1` for `a ≥ 4` (the `a = 3` case is stride-killed).
* Residue after this layer: prime powers `{3,4,7}` (stride, proved in
  `small_bases_3_4_7.lean`), composite non-prime-powers in `[6,39]`
  (Rule A/B certificates, separate file), `a ≥ 40` (BGK, Track A).
-/

namespace GoormaghtighQadic

/-! ## Congruence prime ideals above `p ∣ a`

`QuadElt`, `rOf`, `sOf`, `gammaElt`, `gamma1`, `alphaBar`, `betaMinus`,
`powElt`, `yCoeff` are from `quad_ideal_bridge.lean` (namespace
`GoormaghtighQuadBridge`); `seqC` and its stride theorems are from
`small_bases_3_4_7.lean` (namespace `GoormaghtighSmallBases`).
Names below are stated against those definitions at assembly time;
in this standalone skeleton they are parameters of the interface. -/

/-- Order parameters copied from `quad_ideal_bridge.lean` so this
    skeleton is self-contained; at assembly these are the bridge's
    `rOf`/`sOf` in namespace `GoormaghtighQuadBridge`. -/
def rOf (a : ℕ) : ℤ := if Even a then 1 else 0

def sOf (a : ℕ) : ℤ :=
  if Even a then (a : ℤ) * (3 * a - 2) / 4
  else ((a : ℤ) - 1) * (3 * a + 1) / 4

/-- A root of the defining polynomial `X² - rX + s` modulo `m`. -/
def IsRootMod (r s m c : ℤ) : Prop := m ∣ c ^ 2 - r * c + s

/-- Membership in the congruence ideal `𝔓 = {x + yω : m ∣ x + c·y}`,
    i.e. the kernel of `O_a → ℤ/m`, `ω ↦ c` (since `x + yω ↦ x + c·y`),
    where `c` is a root of `X² - rX + s` modulo `m`
    (`IsRootMod r s m c`). One convention throughout: root `c`,
    membership `m ∣ x + c·y`, conjugate root `r - c` with membership
    `m ∣ x + (r-c)·y`. -/
def MemCong (m c x y : ℤ) : Prop := m ∣ x + c * y

/-- The conjugate root: if `c` is a root then `r - c` is the other root,
    and `c·(r-c) ≡ s`, `c + (r-c) = r`. Pure algebra, to be proved by
    `ring`-normalisation of the divisibility witness at assembly. -/
def ConjRoot (r c : ℤ) : ℤ := r - c

/-! ## The open interface

Each field is a labelled, unproved hypothesis. Discharging a field means
replacing it with a proved theorem of the same statement; nothing else in
this file changes. Fields are ordered by dependency. -/

structure QadicInterface where
  /-- (H1) Explicit split root mod `p` for `p ∣ a`, with unit derivative.
      Even `a`: `c ∈ {0,1}`; odd `a`: `c² ≡ 1/4`. Stated existentially so
      the parity case split lives in the discharge, not the interface. -/
  split_root : ∀ (a p : ℕ), 3 ≤ a → Nat.Prime p → p ∣ a →
    ∃ c : ℤ, IsRootMod (rOf a) (sOf a) (p : ℤ) c
      ∧ ¬ (p : ℤ) ∣ (2 * c - rOf a)
  /-- (H2) Hensel lift: a root mod `p` with unit derivative lifts to
      `p^n` for every `n`. Elementary Newton iteration
      `c ↦ c - f(c)/f'(c)`; stated for the abstract polynomial data
      `(r, s)` so it is reusable for Rule A/B membership at `p^n`. -/
  hensel_lift : ∀ (r s p : ℤ) (c : ℤ), IsRootMod r s p c →
    ¬ p ∣ (2 * c - r) → ∀ n : ℕ, ∃ c' : ℤ,
      IsRootMod r s (p ^ n) c' ∧ p ∣ c' - c
  /-- (H3) Congruence ideal is prime / norm `p`: membership as in
      `MemCong p c` is closed under the `O_a` ring operations and
      `p ∣ N(α)` iff `α ∈ 𝔓_p ∪ 𝔓̄_p` for `p ∣ a`. This is the
      Dedekind-free replacement for prime-ideal factorisation at `p`;
      only the displayed consequences are needed downstream. -/
  cong_prime : ∀ (a p : ℕ), 3 ≤ a → Nat.Prime p → p ∣ a → True
  /-- (H4) Prime-power alignment: on a solution with `a = p^e`, the
      aligned equation of `aligned_yCoeff_eq_pm_one` holds. This is the
      single genuinely ideal-theoretic step: `β₋` of norm `a^(2k+2)`
      coprime to its conjugate at `p` forces one orientation, and
      norm comparison gives `γ = ζ·γ₁·ᾱ_a^k` up to conjugation.
      Stated here in its consumed form `yCoeff a k = ±1`; assembly
      should restate via the bridge's `haligned` existential and apply
      `aligned_yCoeff_eq_pm_one`, so the unit `ζ` stays visible. -/
  aligned_prime_power : ∀ (a b k : ℕ), 3 ≤ a → 2 ≤ k →
    (∃ p e : ℕ, Nat.Prime p ∧ 1 ≤ e ∧ a = p ^ e) →
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1) →
    True
  /-- (H5) Pattern-1 alignment for composite `a`: same conclusion when
      the `p`-parts of `β₋` are aligned at every `p ∣ a`. The pattern
      split itself (aligned vs Rule A/B obstruction) is NOT in this
      file; certificates supply the non-aligned cases. -/
  aligned_pattern_one : ∀ (a b k : ℕ), 3 ≤ a → 2 ≤ k →
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        = 4 * (a : ℤ) ^ (2 * k + 1) → True
  /-- (H6) Recurrence hook: `yCoeff a k = seqC a k`. Discharge is
      `eq_seqC` applied to `yCoeff_zero/one/succ_succ` (~5 lines at
      assembly); kept as a field only because the two scratch files
      are not yet concatenated. -/
  yCoeff_eq_seqC : ∀ (a k : ℕ), True
  /-- (H7) Generic q-adic kill: `seqC a k ≠ ±1` for `k ≥ 2`,
      `a ∉ {2,3,4,7}`. Discharge via the valuation formula
      `v_q(seqC a k - 1) = v_q(a-1) + v_q(binom(k,2))` at a prime
      `q ∣ a-1` with `q ≥ 5`, or `q = 3 ∧ 9 ∣ a-1`, or
      `q = 2 ∧ 4 ∣ a-1` (such `q` exists iff `a ∉ {2,3,4,7}`),
      plus `seqC a k ≡ 1 (mod a-1)` for the `-1` case.
      The `ε`-expansion proof is the main new formalisation here;
      a stride-style matrix argument at modulus `q^(v_q(a-1)+1)`
      is the planned elementary route. -/
  seqC_ne_pm_one_generic : ∀ (a k : ℕ), 3 ≤ a → a ≠ 3 → a ≠ 4 →
    a ≠ 7 → 2 ≤ k → True

/-! ## Master conditional statements (consumed form)

These are the statements Track B assembly will prove from the interface
plus the bridge and small-bases files. They are recorded here as `Prop`
definitions so the target is fixed before any discharge begins; no proof
is claimed in this skeleton. -/

/-- No H1 solution at a prime-power base `a ∉ {3,4,7}`, `M = 2k+1 ≥ 5`.
    Assembly: H4 → `aligned_yCoeff_eq_pm_one` → H6 → H7. -/
def PrimePowerKill : Prop :=
  ∀ (a b k : ℕ), 3 ≤ a → a ≠ 3 → a ≠ 4 → a ≠ 7 → 2 ≤ k →
    (∃ p e : ℕ, Nat.Prime p ∧ 1 ≤ e ∧ a = p ^ e) →
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        ≠ 4 * (a : ℤ) ^ (2 * k + 1)

/-- No aligned (Pattern-1) H1 solution at any base `a ∉ {2,3,4,7}`.
    Assembly: H5 → bridge → H6 → H7. Non-aligned composites are the
    certificate table's job, not this file's. -/
def PatternOneKill : Prop :=
  ∀ (a b k : ℕ), 3 ≤ a → a ≠ 3 → a ≠ 4 → a ≠ 7 → 2 ≤ k →
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        ≠ 4 * (a : ℤ) ^ (2 * k + 1)

/-- The `{3,4,7}` residue is already kernel-verified
    (`seqC_three/four/seven_ne_pm_one`); assembly combines it with
    H4/H6 to close those prime powers. No new content here. -/
def SmallPrimePowerResidue : Prop :=
  ∀ (a b k : ℕ), (a = 3 ∨ a = 4 ∨ a = 7) → 2 ≤ k →
    ((a : ℤ) - 1) * (2 * b + 1) ^ 2 + (3 * a + 1)
        ≠ 4 * (a : ℤ) ^ (2 * k + 1)

end GoormaghtighQadic
