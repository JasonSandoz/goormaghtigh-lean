# swarm128 Poitou R3/L3 — next journal-independent proof step

Scope ONLY this file. No Lean/GHA/git run by author; all Lean
below is SPEC (uncompiled, names proposed). Pays nothing:
`delta_paid=0 poitou_owed=1 grh=1` at t10/t11/t12/C13/t14.
Input: swarm121_poitou_next (next after linkage statement =
swarm110 step 8 R3 moment constants + step 9 L3 log soundness,
pure/field-independent; M1 discharge still gated on Jason's
BDF08 journal waiver-vs-fetch, untouched here).

State in tree: `drafts/PoitouLinkage.lean` now exists (316
lines; banked-check status NOT asserted by this lane).
`drafts/PoitouBDDFCert.lean` already proves `one_sub_fStep_le`,
`archUpper_nonneg`, `atanhLower_nonneg`, `logNatLower_nonneg`,
`checkBDDFMargin_spec`. What is NOT proved anywhere: (i) the
four `c_*_upper` rationals bound the archimedean moments
(comment only, cert file lines 402–412); (ii) `logNatLower/
Upper` bound `Real.log` (no soundness lemma); (iii) Hughes
bound for `fAnalytic` (only for `fStep`).

## 0. Pin first (vacuity hole in current linkage)

In `PoitouLinkage.lean`, `archIntegral gammaC piC` are abstract
reals and `m2pin : True` — R4 as stated is about unpinned
quantities. Before any R3 proof, replace/augment with
definitions (statement change, no journal input):

```lean
noncomputable def archIntegralOf (f : ℝ → ℝ) (n r1 : ℕ) : ℝ :=
  ∫ x in Set.Ioi 0, (1 - f x) * Hfun n r1 x
-- gammaC := Real.eulerMascheroniConstant, piC := Real.pi
-- (exact Mathlib spellings to confirm at emit; do not invent)
```

and restate `aPin`/`r4` with `archIntegralOf fAnalytic
cert.n cert.r1`, `Real.eulerMascheroniConstant`, `Real.pi`
substituted. Same for `poleIntegral` if F-pole is to be
discharged rather than assumed (out of scope here).

## 1. L3 log soundness (step 9, do first — feeds F-dom interval)

Exact lemma chain, in dependency order. All `terms` arbitrary
(soundness holds at `terms = 0`; checker separately forces
`1 ≤ logTerms`).

```lean
-- L3.0 finite-sum unfolding (offset form for induction)
theorem atanhLowerAux_cast_eq_sum (u : ℝ) (terms k : ℕ) :
    ((atanhLowerAux (u : ℚ) ((u:ℚ)^2) ((u:ℚ)^(2*k+1)) terms k : ℚ) : ℝ)
      = ∑ j ∈ Finset.range terms, 2 * u^(2*(k+j)+1) / (2*(k+j)+1)
-- (rational u version acceptable; cast bookkeeping is the work)

-- L3.1/L3.2 atanh bounds vs Real.log
theorem atanhLower_le_log {u : ℚ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (terms : ℕ) :
    (atanhLower u terms : ℝ) ≤ Real.log ((1 + u) / (1 - u))
theorem log_le_atanhUpper {u : ℚ} (hu0 : 0 ≤ u) (hu1 : u < 1)
    (terms : ℕ) :
    Real.log ((1 + u) / (1 - u)) ≤ (atanhUpper u terms : ℝ)

-- L3.3 dyadic decomposition correctness (fuel induction;
-- invariant: pow2 = 2^a, pow2 ≤ p, fuel ≥ p - a suffices)
theorem dyadicDecomp_spec {p : ℕ} (hp : 1 ≤ p) :
    let (a, pow2) := dyadicDecomp p
    pow2 = 2 ^ a ∧ pow2 ≤ p ∧ p < 2 * pow2

-- L3.4/L3.5 headline soundness (the citable L3)
theorem logNatLower_le_log {p : ℕ} (hp : 1 ≤ p) (terms : ℕ) :
    (logNatLower p terms : ℝ) ≤ Real.log p
theorem log_le_logNatUpper {p : ℕ} (hp : 1 ≤ p) (terms : ℕ) :
    Real.log p ≤ (logNatUpper p terms : ℝ)
```

Proof route (journal-free, elementary): L3.1/L3.2 via
`log((1+u)/(1-u)) = ∫ t in 0..u, 2/(1-t^2)`, finite geometric
expansion `1/(1-t^2) = ∑_{j<terms} t^{2j} + t^{2*terms}/(1-t^2)`,
integrate termwise; remainder `≥ 0` gives L3.1, remainder
`≤ u^{2*terms}/(1-u^2)` integrated gives exactly the
`atanhUpper` tail `2u^{2*terms+1}/((2*terms+1)(1-u^2))` for
L3.2. First search Mathlib for an existing artanh/log series
lemma at emit time; do not assume a name. L3.4/L3.5: with
`(a,pow2)` from L3.3, `u = (p-pow2)/(p+pow2) ∈ [0,1/3)`,
`(1+u)/(1-u) = p/pow2`, `log p = a*log 2 + log(p/pow2)`, and
`log 2 = log((1+1/3)/(1-1/3))`; apply L3.1/L3.2 at `u` and
`1/3`, using `a ≥ 0`. Edge cases: `p = 1` gives `0 ≤ 0 ≤ 0`
via the `p ≤ 1` branch — keep hypothesis `1 ≤ p`, never
quote at `p = 0` (Lean `Real.log 0 = 0` is convention, not math).

Corollary actually consumed downstream (interval containment
only — see §4 warning):

```lean
theorem witness_log_interval (w : BDDFWitness) (terms : ℕ)
    (hp : 1 ≤ w.p) :
    (w.m : ℝ) * logNatLower w.p terms ≤ w.m * Real.log w.p ∧
    (w.m : ℝ) * Real.log w.p ≤ w.m * logNatUpper w.p terms
```

## 2. R3 moment constants (step 8)

`Hfun n r1 x = n/sinh x + r1/(1+cosh x)` (linkage file).
Exact statements, `x > 0` throughout (both kernels singular/
degenerate at 0; moments are improper integrals on `Ioi 0`,
integrability is part of each statement, not a remark):

```lean
-- R3.1 four kernel moments vs the frozen rationals
theorem moment_x_sinh_le :
    ∫ x in Set.Ioi 0, x / Real.sinh x ≤ (c_x_sinh_upper : ℝ)
theorem moment_x_1cosh_le :
    ∫ x in Set.Ioi 0, x / (1 + Real.cosh x) ≤ (c_x_1cosh_upper : ℝ)
theorem moment_x2_sinh_le :
    ∫ x in Set.Ioi 0, x^2 / Real.sinh x ≤ (c_x2_sinh_upper : ℝ)
theorem moment_x2_1cosh_le :
    ∫ x in Set.Ioi 0, x^2 / (1 + Real.cosh x) ≤ (c_x2_1cosh_upper : ℝ)
-- each paired with its IntegrableOn (Set.Ioi 0) lemma

-- R3.2 assembled M1/M2 bounds (linearity, n r1 : ℕ)
theorem moment_one_H_le (n r1 : ℕ) :
    ∫ x in Set.Ioi 0, x * Hfun n r1 x ≤ (M1_upper n r1 : ℝ)
theorem moment_two_H_le (n r1 : ℕ) :
    ∫ x in Set.Ioi 0, x^2 * Hfun n r1 x ≤ (M2_upper n r1 : ℝ)

-- R3.3 archimedean integral bound. Hypotheses are the point:
-- pointwise Hughes for fAnalytic (NOT one_sub_fStep_le, which
-- is about fStep) + integrability + Hfun ≥ 0 on Ioi 0.
theorem archIntegral_le_archUpper (M : ℕ) (g : Fin M → ℕ)
    (h : ℚ) (n r1 : ℕ) (f : ℝ → ℝ)
    (hh : 0 < h) (hR : 0 < R0 M g)
    (hHughes : ∀ x ≥ 0, 1 - f x ≤
      (1 - (fRat M g 1 : ℝ)) * (x / h + (x / h)^2))
    (hInt : IntegrableOn (fun x => (1 - f x) * Hfun n r1 x)
      (Set.Ioi 0)) :
    archIntegralOf f n r1 ≤ (archUpper M g h n r1 : ℝ)
-- proof: integral_mono_ae with (1-f x)*H ≤ (1-fRat1)*(x/h+x²/h²)*H
-- (needs 0 ≤ 1 - fRat M g 1, in tree as fRat_le_one), then R3.2.
-- hHughes discharge = F2 identification fAnalytic vs fStep/
-- plateau + one_sub_fStep_le; separate lemma, not assumed here.

-- R3.4 constant-term absorption (sign only; no tight bound)
theorem arch_const_nonpos (n : ℕ) :
    - (n : ℝ) * (Real.eulerMascheroniConstant
        + Real.log (4 * Real.pi)) - 1 ≤ 0
-- needs gamma ≥ 0 (or > -log 4π) and log (4π) > 0; confirm
-- Mathlib gamma-bound spelling at emit.

-- R3.5 R4 assembly (conditional; R1 and F-pole stay fields)
theorem r4_of_parts (cert : BDDFCertData) (f : ℝ → ℝ)
    (discK : ℤ) (poleIntegral : ℝ)
    (hR1 : Real.log |(discK : ℝ)| ≤ (cert.logDKUpper : ℝ))
    (hPole : 4 * poleIntegral / (cert.d : ℝ)
      = (poleTerm cert.M cert.g cert.stepH cert.d : ℝ))
    (hArch : archIntegralOf f cert.n cert.r1
      ≤ (archUpper cert.M cert.g cert.stepH cert.n cert.r1 : ℝ)) :
    Real.log |(discK : ℝ)|
      - (cert.n : ℝ) * (Real.eulerMascheroniConstant
          + Real.log (4 * Real.pi)) - 1
      + archIntegralOf f cert.n cert.r1
      + 4 * poleIntegral / (cert.d : ℝ)
    ≤ (poitouCeilingUpper cert : ℝ)
-- poitouCeilingUpper unfolds to logDKUpper + poleTerm + archUpper;
-- linarith from hR1, hPole, hArch, arch_const_nonpos.
```

## 3. Constant tightness — price before proving (main risk)

Frozen rationals vs exact values (mpmath 30-digit recompute
by this lane; numeric check only, not a proof):

| constant | exact | frozen | slack |
|---|---|---|---|
| π²/4 | 2.4674011003 | 2.4675 | 9.9e-5 |
| 2 log 2 | 1.3862943611 | 1.3863 | 5.6e-6 |
| (7/2)ζ(3) | 4.2071991611 | 4.2072 | 8.4e-7 |
| π²/3 | 3.2898681337 | 3.2899 | 3.2e-5 |

Consequences: generic Mathlib π bounds (π < 3.15 shape) are
~100× too loose for R3.1 as stated; ζ(3) slack 8.4e-7 needs
either a sharp ζ(3) bound (series partial sum + integral tail,
N ≈ 130 for the integral-comparison error — kernel-hostile as
raw `norm_num`) or a direct integral/series bound on
`∫x²/sinh x = 4∑_{odd k} k⁻³` of similar sharpness. Only
`2 log 2` is cheap: L3.2 at `u=1/3` gives
`log 2 ≤ atanhUpper (1/3) terms`, and `terms = 5` already
beats `13863/20000` (tail ≈1.2e-6 < slack 2.8e-6) — R3.1
second line should be proved that way once the moment is
identified with `2 log 2`, or directly by series.

**Cheaper alternative to price first:** enlarge the four
`c_*_upper` rationals to values provable from coarse bounds,
charging the increase to the margin. Charge formula per row:
`Δceiling = (1 - fRat M g 1) * (n*Δc_x_sinh + r1*Δc_x_1cosh)/h
+ (1 - fRat M g 1) * (n*Δc_x2_sinh + r1*Δc_x2_1cosh)/h²`.
This needs each row's actual `(M,g,h,n,r1)` cert data, which
is not yet instantiated (step 12), and the banked scorer
margins (t14 thinnest, +2.1440 incl-S) were not necessarily
computed against `archUpper` — so do NOT assert the charge is
affordable until recomputed per row. Decision for main:
(a) prove R3.1 at frozen constants (sharp π/ζ(3) work), or
(b) reprice constants + re-verify margins. Either is
journal-independent; (b) is likely far cheaper in Lean.

## 4. What L3+R3 do NOT discharge (do not over-claim)

- F-dom: L3 gives interval containment only. Endpoint-min
  `min (fStepRat a) (fStepRat b) ≤ fAnalytic x` for interior
  `x` does not follow: autocorrelation need not be concave
  (e.g. grid `g=[1,0,1]`: f(0)=1, f(h)=0, f(2h)=1/2, endpoint
  min on `[0,2h]` is 1/2 > 0). Plateau f is likewise not
  globally concave. F-dom needs its own argument (single-cell
  containment, Lipschitz/width charge, or plateau-specific
  domination) — separate lane, margin-charged if approximate.
- `hHughes` for `fAnalytic`, F-pole, R1, M1, L5, W-fields:
  unchanged owed fields. No label flips from L3/R3 alone.

## 5. Emit order + acceptance (main-owned checks)

1. §0 pinning restatement (statement-only, small).
2. L3.0–L3.5 as `drafts/PoitouLogSound.lean` (pure, reusable).
3. §3 pricing decision, then R3.1–R3.5 as
   `drafts/PoitouMoments.lean`.
Acceptance per file: one serialized local or GHA Lean check
dispatched by main (`--ref Goormaghtigh.goormaghtigh_conjecture.R1.H2`,
RESULT+EXIT in slot.log), EXIT:0, `#print axioms` standard
only, zero sorry/native_decide, minimal imports, labels
quoted whole (`delta_paid=0 poitou_owed=1 grh=1`).

RESULT swarm128_poitou_r3 next=pin_archIntegral_gamma_pi_then_L3_log_soundness_then_R3_moments constants_slack=pi2/4:9.9e-5,2log2:5.6e-6,7/2zeta3:8.4e-7,pi2/3:3.2e-5 log2_route=L3_atanhUpper_terms5 zeta3_route=sharp_or_reprice_constants Fdom_not_discharged_by_L3_endpoint_min_counterexample delta_paid=0 poitou_owed=1 grh=1 journal_decision_required=0
EXIT:0

## Friction footer

- Trouble: `c_*_upper` comment "verified" + `m2pin : True`
  make R3/R4 look closer than they are; the constants are
  1e-6-tight with no proof term and the integral they bound
  is an unpinned abstract real. Rule: quote R3 debt as
  "unpinned integral + unproved tight constants" until §0
  and R3.1 bank with RESULT/EXIT.
- Smallest fixing rule: briefs for step 8/9 cite this sheet's
  lemma numbers (L3.0–L3.5, R3.1–R3.5) and state the §3
  route choice (frozen vs repriced constants) before any
  Lean is written.
- Measure: next Poitou artefacts are the §0 restatement and
  `PoitouLogSound.lean` with banked RESULT/EXIT; 0 further
  Poitou spec sheets before those or Jason's journal decision.
