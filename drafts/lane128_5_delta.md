# lane128_5 delta gamma/arch/m1 (2026-12-22)

**Verdict: H2 OPEN, closes=0, delta_paid=t9 only — unchanged.
Gamma half isolated as standalone shard (verbatim lane126_2
block, log/pi half removed) + arch/m1 quantified: the arch
ingredient does NOT need its stated moment-constant accuracy
— a uniform factor-2 loss in all four moment constants is
absorbed at every slice (t11 binding), arch ≤ 2/13/9 ×
archUpper suffices at t11/C13/t14. Arch and m1 themselves
remain owed; BDF08 journal waiver-vs-fetch NOT decided
(Jason's). Lean UNCHECKED (not on ref, no dispatch).**
Head: brief 6084dae, actual af24cea (6084dae ancestor,
verified) — sibling pushes again.

## State read
- lane125_5: log half 2531/1000 ≤ log(4π) proved unchecked.
- lane126_2: gamma 577/1000 + combined 3108/1000 proved
  unchecked, off-ref; lane127_2 inlined it into 5337-line
  t11 file (also unchecked). So gamma proof existed but
  only inside combined/monolith files — a slot failure
  would not localise gamma vs log vs t11 chunks.
- lane127_7: quantified margin absorbs arch eps < m;
  margins t11 0.155558 / C13 1.002876 / t14bin 0.692750.

## Artefacts
- `drafts/lane128_5_delta.lean` (269 lines, sha256
  72d9da46cd461f2f… (harvest-corrected: lean edited after
  first log; verifier rerun EXIT:0 reproduces all lines
  except this sha), sorry/admit/native_decide grep 0,
  10 `#print axioms`, imports Log.Basic,
  Data.Complex.Exponential, Harmonic.EulerMascheroni,
  Linarith, NormNum — no Pi.Bounds):
  - `gamma_ge : 577/1000 ≤ Real.eulerMascheroniConstant`
    (lane126_2 block verbatim: seq increments
    ≥1/(2(n+1)(n+2)), telescope 20→100000,
    seq 100000 < gamma Mathlib, H_20 exact,
    log 21 ≤ 304453/100000). Slack 1.418e-5.
  - `arch_le_of_moment_errors`: arch ≤ a·M1+b·M2 and
    M_i ≤ M_i,up+δ_i ⇒ arch ≤ archUpper-form + (aδ1+bδ2).
  - `false_of_joint_budget`: l5 + m1 weakened epsM +
    r4/arch weakened epsA + ceiling+m ≤ W +
    epsM+epsA < m ⇒ False. Labelled m1 shape ready.
  - Slice numerics: t11 archUpper < m; C13
    12·archUpper < m; t14 8·archUpper < m;
    `t11_factor_two_absorbed`.
- `drafts/lane128_5_delta.py` + `.log` EXIT:0. Exact
  Fraction: gamma mirror + negative controls (no-tail,
  weaker log bound fail); archUpper recomputed from cert
  scalars; factor tightness (3×/14×/10× fail); joint
  budget boundary eps=m fails. mpmath pricing only:
  moment c-slacks, true arch integrals.

## Arch quantification (exact unless labelled pricing)
archUpper = (1−fRat M g 1)(M1_upper/h + M2_upper/h²),
M1_upper = n·24675/10000 + 13863/10000,
M2_upper = n·42072/10000 + 32899/10000 (r1=1).

| slice | cert (M,g,h,n) | 1−fRat1 | archUpper | margin m | suffices |
|---|---|---|---|---|---|
| t11 | 251,plat105,1/4,21 | 3/35281 | 6296523/44101250=0.142774 | 0.155558 | arch<0.298332, ≤2×au |
| C13 | 195,plat65,1/2,25 | 1/7107 | 350017/4441875=0.078799 | 1.002876 | arch<1.081676, ≤13×au |
| t14 | 195,plat65,1/2,27 | 1/7107 | 1508887/17767500=0.084924 | 0.692750 | arch<0.777674, ≤9×au |

- Moment-error tolerances (a=(1−f1)/h, b=(1−f1)/h²):
  t11 a=3.40e-4,b=1.36e-3 ⇒ δ1<457, δ2<114 alone;
  C13 δ1<3564,δ2<1782; t14 δ1<2462,δ2<1231.
  The four c constants' true slacks (pricing):
  π²/4: 9.89e-5, 2ln2: 5.64e-6, 7ζ3/2: 8.39e-7,
  π²/3: 3.19e-5 — proving them at stated accuracy is
  unnecessary; any crude bounds within factor 2 total
  (e.g. c ≤ 4.935/2.773/8.415/6.580) suffice everywhere.
  Do NOT spend lanes on ζ(3)/ln2 precision for arch.
- True arch integral (pricing, f=fStep): t11 0.121623,
  C13 0.061858, t14 0.066662; archUpper/true = 1.17–1.27
  (Hughes pointwise bound loss, already inside ceiling).
- What arch still genuinely owes, exact statements:
  (a) fAnalytic identification ⇒ ∀x≥0,
  1−fAnalytic x ≤ (1−fRat M g 1)(x/h+(x/h)²)
  (lane120 `one_sub_fStep_le` once fAnalytic=fStep M g h
  pinned; linkage f2 alone insufficient);
  (b) IntegrableOn + integral monotonicity with
  Hfun n 1 ≥ 0 on Ioi 0 ⇒ archIntegralOf ≤ a·M1+b·M2,
  M1=∫₀^∞ x·H, M2=∫₀^∞ x²·H; (c) crude moment bounds
  as above. Near x=0, 1−f=O(x) is essential (H∼n/x
  non-integrable against 1−f≤1 alone).

## m1 quantification
m1 : B < deltaClass → P ≤ A has no internal numeric
content; it is the BDF08 explicit-formula statement and
its discharge is gated on Jason's waiver-vs-fetch
decision — not decided/fetched here. Only quantification:
joint budget epsM+epsA < m (t11 binding 0.155558) if a
candidate arrives weakened; exact m1 (epsM=0) leaves the
full margin to arch.

## Dispatch (coordinator, after commit/push lane128_5_delta.*)
```
gh workflow run heavy-slot.yml \
  --ref Goormaghtigh.goormaghtigh_conjecture.R1.H2 \
  -f kind=lean -f target=drafts/lane128_5_delta.lean \
  -f inner_timeout_seconds=7200 -f timeout_minutes=180
```
Acceptance: slot.log EXIT:0, target/head match, error
grep 0, 10 axiom lines each exactly
[propext, Classical.choice, Quot.sound]. Expected
seconds-scale. On PASS: gamma half paid standalone
(localises lane126_2 risk); arch/m1/l5/fDom/witnessData
still owed, delta_paid stays t9 only. Prefer dispatching
this + lane125_5 (log) over re-running lane127_2 monolith
for the gamma ingredient.

RESULT lane128_5_delta gamma_ge=577/1000_standalone arch_factor_suffices=t11:2,C13:13,t14:9 moment_factor2_absorbed=1 joint_m1_arch_budget=1 arch_discharged=0 m1_discharged=0 journal_decided=0 verifier_EXIT=0 lean_lines=269 lean_checked=pending_dispatch delta_paid=t9_only closes=0
EXIT:0

## Friction footer
- Trouble: brief head 6084dae already superseded by
  af24cea at lane start (6084dae ancestor). Rule (repeat):
  verify head + ancestry, quote both.
- Trouble: brief framed gamma as owed proof work, but
  lane126_2 already proved it unchecked inside a combined
  file and lane127_2 inlined it in 5337 lines. Rule:
  delta briefs state checked/unchecked AND file shape
  (standalone vs inlined) per ingredient, so lanes isolate
  instead of re-proving.
- What worked: comparing archUpper itself to the margin
  (not just eps) immediately showed factor-2 moment loss
  is free — kills a whole class of planned ζ(3)/ln2
  precision work for arch.
