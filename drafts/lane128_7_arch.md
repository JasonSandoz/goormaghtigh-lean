# lane128-7 Poitou arch consumption (2026-12-22)

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — unmoved.
Arch step (b) of lane128_5's debt list discharged in Lean
(unchecked): integral monotonicity wiring from pointwise
Hughes + integrability + moment bounds to
arch ≤ k·archUpper-form, with slice corollaries
arch ≤ archUpper + margin at t11 (k=2, binding), C13
(k=13), t14 (k=9). Remaining arch debts are exactly
(a) hHughes identification, integrability, (c) factor-k
moment bounds. m1/BDF08 journal gate not decided.**
Scope: only `drafts/lane128_7_arch.*` written;
`lane128_7_t14.*` (pre-existing, hTerm/hS/hCeil) untouched.
No local Lean/commit/dispatch.

## State read
- lane120: r4 = r1 + gamma + arch + fPole;
  arch : archIntegralOf fAnalytic n r1 ≤ archUpper,
  archUpper = (1−fRat1)(M1_upper/h + M2_upper/h²).
- lane127_7: margin quantified, arch error eps < m absorbed
  (t11 m=163114/1048576 binding).
- lane128_5: factor-k moment loss absorbed (2/13/9, tight);
  arch owes (a) Hughes pointwise via fAnalytic=fStep pin,
  (b) IntegrableOn + integral monotonicity, H ≥ 0 on Ioi 0,
  (c) crude moment bounds. This lane does (b); (a)/(c) and
  integrability stay named hypotheses, nothing else assumed.

## Artefact `drafts/lane128_7_arch.lean` (323 lines, sha256 fd8dce41…)
Imports: MeasureTheory.Integral.Bochner.Set,
Trigonometric.DerivHyp, Linarith, NormNum. sorry/admit/
native_decide grep 0; 7 `#print axioms`. Hfun/archIntegralOf
copied in lane120 shape (drafts not importable in slot;
identification at assembly by shape).
- `Hfun_nonneg_of_pos`: Hfun n r1 x ≥ 0 for x>0
  (sinh_pos_iff, one_le_cosh). Proved outright.
- `integrand_le_of_hughes`: (1−f x)·H x ≤ (d/h)(x·H x) +
  (d/h²)(x²·H x) from Hughes bound; no sign condition on
  1−f needed. Near 0, H∼n/x so O(x) Hughes is essential.
- `arch_le_of_moments`: Hughes + 3×IntegrableOn +
  ∫x·H ≤ M1up, ∫x²·H ≤ M2up ⇒ archIntegralOf ≤
  (d/h)M1up + (d/h²)M2up (= archUpper form at M_i,upper),
  via setIntegral_mono_on + integral_add/const_mul.
- `arch_le_factor_of_moments`: factor-k form lane128_5 priced.
- Slice corollaries (r1=1, exact scalars): t11 d=3/35281
  h=1/4 n=21 form=6296523/44101250, factor-2 moments ⇒
  arch ≤ form + 163114/1048576; C13 d=1/7107 h=1/2 n=25
  form=350017/4441875, k=13 ⇒ arch ≤ form + 1051592/1048576;
  t14 n=27 form=1508887/17767500, k=9 ⇒ arch ≤ form +
  726401/1048576. Each is the lane127_7 eps-absorption input.

## Mirror `drafts/lane128_7_arch.py/.log` EXIT:0
Exact Fractions: slice forms recomputed from cert scalars
and equal archUpper both shapes (d/h·M1+d/h²·M2 =
d(M1/h+M2/h²)); factor tightness (k−1)·form < m < k·form
all slices; integrand identity exact samples; mutations
7/7 rejected (factor k+1 each slice, drop-margin,
eps=m boundary, H sign flip, d doubled); structural Lean
checks. Float pricing only: H>0 grid, x·H→n at 0, true
moment constants < upper < 2·true (slacks 9.9e-5/5.6e-6/
8.4e-7/3.2e-5 — stated accuracy never needed).

## What remains for arch (exact)
1. (a) hHughes: fAnalytic = fStep M g h pin + lane120
   one_sub_fStep_le (linkage f2 alone insufficient).
2. IntegrableOn ×3 (arch integrand, x·H, x²·H on Ioi 0) —
   should follow from (a)+(c) dominating bounds, or
   continuity + exp decay; not proved here.
3. (c) factor-k moments: ∫x·H ≤ k·M1_upper,
   ∫x²·H ≤ k·M2_upper, k=2/13/9. Crude routes priced:
   single exp(−x/2) domination fails x² moments
   (8.66 > 8.41, 8.39 > 6.58); (1+x)e^{−x/2} domination
   (∫=6, ratio ≤ ~1.03/0.92) or split [0,1]/[1,∞) with
   sinh ≥ e^x/4 tail both suffice numerically — formalising
   either is the next arch lane, not done here.
Plus l5/m1/hr1/hfPole/witnessData for delta_paid.

## Dispatch (parent, after commit; not run here)
```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane128_7_arch.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Acceptance: slot.log RESULT+EXIT:0, target/head match,
7 axiom lines standard [propext, Classical.choice,
Quot.sound] or subset, sorryAx=0. Expected seconds–minutes
(no cert literal; main risks: setIntegral_mono_on argument
order, IntegrableOn.const_mul, field_simp in integrand
identity, linarith atom matching in slice corollaries —
all isolated per-theorem).

RESULT lane128_7_arch piece=arch_integral_monotonicity_consumption step_b_discharged=1 slices=t11:k2,C13:k13,t14:k9 factor_tight=1 mutations_rejected=7 lean_lines=323 sha256=fd8dce41 lean_checked=pending_dispatch hHughes_integrability_moments_owed=1 delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief "lane128-7 Poitou arch consumption" but
  drafts/lane128_7_t14.* already existed (hTerm lane);
  wrote lane128_7_arch.* instead, t14 untouched. Rule:
  lane briefs carry suffix when a lane number is reused
  across rounds.
- Trouble: crude moment domination by single exp(−x/2)
  fails both x² moments at factor 2, and C/(1+x²)
  domination fails 3 of 4 kernels — checked numerically
  before committing to a (c) formalisation; (b) wiring
  was the executable step. Rule: price dominating-shape
  integral bounds numerically before writing Lean for (c).
- What worked: lane128_5's (a)/(b)/(c) debt split made
  (b) a clean standalone shard; slice forms recompute
  exactly from (d,h,n) scalars, so corollaries need no
  cert literal.
