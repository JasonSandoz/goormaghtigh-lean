# qadic_aligned.lean — design note (skeleton, zero checks)

File: `~/workspace/goormaghtigh/qadic_aligned.lean` (~150 lines, unchecked,
0 sorry, no fake proofs: open steps are `QadicInterface` fields, master
targets are `Prop` definitions only).

## Structure
- Congruence ideals `𝔓_p = {x+yω : p ∣ x + c·y}`, conjugate root `r-c`.
  Explicit roots p|a: even a c∈{0,1}; odd a c=±2⁻¹ mod p; derivative
  2c−r ≡ ±1 unit ⇒ elementary Hensel, no Dedekind/ClassGroup API.
- Interface H1 split_root, H2 hensel_lift, H3 cong_prime,
  H4 aligned_prime_power, H5 aligned_pattern_one, H6 yCoeff_eq_seqC,
  H7 seqC_ne_pm_one_generic (a∉{2,3,4,7}).
- Targets: PrimePowerKill, PatternOneKill, SmallPrimePowerResidue
  (last already kernel-verified via stride file + H4/H6).

## Assembly
Concatenate bridge + small_bases + this file; restate H1/H3/H4/H6/H7
against real `rOf/sOf/yCoeff/seqC` (skeleton uses True/placeholder
forms where scratch namespaces aren't importable — H1's r=s=0 is a
placeholder to replace, flagged in-file). H6 discharge ~5 lines via
eq_seqC. H4 should restate via bridge `haligned` existential so unit ζ
visible, then aligned_yCoeff_eq_pm_one.

## Risks
1. Sign convention MemCong (ω≡−c vs root c) must be fixed once; easy
   to flip 𝔓/𝔓̄ and break Rule A/B membership orientation (cf. a=6
   conjugate flip already caught once).
2. H4 is the real ideal-theoretic step: β₋ coprime to conjugate at p
   + norm comparison ⇒ aligned equation. Congruence membership alone
   gives p-adic valuation of β₋ in each orientation; converting
   "all valuation in one orientation" to element equation needs
   divisibility in O_a (β₋ = unit·ᾱ^k·a^? form) — main plumbing cost,
   est. hundreds of lines, not ~60.
3. H7 valuation formula ε-expansion is new formalisation; planned
   elementary route: stride matrix at q^(v_q(a−1)+1). q existence
   case analysis (q≥5 / 3∧9|d / 2∧4|d) needs care at a=8 (q=7),
   a=5,9,16,25,27,32 spot checks.
4. Composite pattern split not in this file: H5 assumes aligned;
   certificates must supply exhaustive pattern dichotomy or H5 is
   vacuous for composites.
5. Bridge recheck (22-error patch) must land green before assembly;
   interface statements depend on its exact names/forms.
