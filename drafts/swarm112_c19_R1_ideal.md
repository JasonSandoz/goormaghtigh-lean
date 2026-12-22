# swarm112 — C19 R1 continuation: ideal-sweep design/pricing (post-K1a)

Date: 2026-12-21. Light design only: no git/Lean/GHA/CAS-heavy run by
author. Inputs: `swarm112_c19_theory.md` R1/K1b, `swarm112_c19_R1.py`,
`swarm112_c19_R1_lll.py` (K1a killed unit-only: anisotropic height-box
enumeration over the whole unit-square coset excludes height ≤16,
plateau ≥17 bits vs parent kill threshold 15; greedy control 19 bits,
deg_z=36, top17 all nonzero). H2 OPEN. Ceilings on every label below:
**GRH=1, isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0.** A hit
gives span 6/6 inside the computed (possibly deficient) kernel; it
retires S1b/q dependence and feeds Coleman/saturation, it does not
displace the landed C19 cond2 and does not close a leaf.

## 0. Correction to R1 header (norm bookkeeping, affects pricing)

R1/LLL headers say unit-only β forces Res(u,v)=±2. Re-derived in the
export's z-basis (z=1/θ, N(z)=−4, f=1+4y+…+4y³⁷, u monic deg m≤18,
v²≡f mod u, r = rev(u)(z) if m even, r = −z·rev(u)(z) if m odd):

- N(u(θ)) = Res(u,f)/4^m = Res(u,v)²/4^m.
- m even: |N(r)| = Res(u,v)². m odd: |N(r)| = 4·Res(u,v)².
- r = α·β², α explicit unit ⇒ **B := |N(β)| = |Res(u,v)| (m even),
  B = 2|Res(u,v)| (m odd).**
- Unit-only β therefore forces m even and Res=±1 (m odd impossible),
  stronger than the header's ±2. K1a's kill is unaffected (the box
  enumeration never used the Res claim), but the sweep bound B below
  is |Res| or 2|Res|, not |Res|/2 — a factor-2–4 pricing correction
  against any estimate built on the header.

Calibration on known generators (exact resultants, this slot):
D0: u=y, m=1, Res=1, B=2 (=N(z¹⁹/2), the a19 prime ✓).
D14: u=Φ₁₄, v=1+2y²+2y⁴, m=6, Res(u,v)=29, B=29.
crack20: u=y⁷−y⁶−1, m=7, Res(f,u)=463842369=21537², Res=21537,
B=43074. So known B spans 2…4.3·10⁴; a sweep that would not have
reached crack20's B is not calibrated to the slice's own history.

## 1. The sweep, exact formulation

α = e5-coset representative, supp=[1,2,3,6,7,9,10,13,15,17] in
a1..a18, explicit unit (verified unconditionally). Closing generator
⇔ ∃β∈K* with r := α·β² of rigid shape: deg_z r ≤19, top17
coefficients (z²⁰…z³⁶) exactly 0, endpoints rev(u)-rigid (m even:
c₀=c_m=1; m odd: c₀=0, c₁=−1), and f a square mod recovered u.

Ideal form: a := (β) is an **integral** ideal (a²=(r) integral ⇒
valuations of a ≥0), N(a)=B as above, and (r)=a² exactly (α unit).
Conversely any integral ideal a with a generator β gives a candidate
unit-square orbit α·β²·(units)²; β is unique mod units and changing
β by a unit stays in the same orbit, so **one β per ideal suffices**.
Under GRH h_K=1 (bnfinit clgp trivial, certifyMode=0), every a is
principal; unconditionally an a with [a] of order 2 could still
square to (r), so sweep completeness is GRH=1-labelled, while any
explicit hit (β, unit exponents, u, v) verifies unconditionally
except its identification with the Selmer coset (export-relative,
isoUsed=1).

Search variable is thus: integral ideals a, N(a) ≤ B_max, ordered by
norm; per ideal, test whether its unit-square orbit meets the shape.

## 2. Pipeline (per tier, §3)

1. **Enumerate ideals (exact, no GRH).** nfinit only (field exact,
   index 2¹⁸). Prime ideals P with NP≤B_max via idealprimedec for
   p≤B_max (f=1 norms p dominate; f≥2 contributes p^f≤B_max, sparse);
   composite a by multiplicative DFS over prime-ideal powers, dedupe
   by HNF. No bnfinit in this stage.
2. **Generators for prime ideals only.** One bnf session (GRH,
   bnfinit ≈113 s recorded at C19, amortised once per shard);
   bnfisprincipal per prime ideal P, NP≤B_max, giving π_P.
   Composite β_a = ∏ π_P^{e_P} assembled exactly in z-basis scaled-
   integer arithmetic (R1 `mul` pattern). Never bnfisprincipal per
   composite ideal — that is the naive design's cost blow-up.
   Assert N(π_P)=±NP exactly per prime ideal; a nontrivial class
   returned for any P contradicts GRH clgp and stops the tier
   (escalate, do not silently drop the ideal).
3. **Batch box sieve (float, precomputed lattice).** Reuse K1a's
   LLL basis of 2L (δ=0.99, 50-digit embeddings; float64 roots are
   banned by K1a friction). Per ideal target
   t_a = −(log|α| + 2 log|β_a|) in weighted place coordinates;
   Babai nearest plane batch-vectorised over ideals (18 sequential
   roundings, matrix form), then anisotropic height-box test at
   height cap H (interior coefficients of r are u-coefficients and
   are **not** ±1 — only endpoints are rigid; K1a's shape-radius
   line assumed |coeff|≤1 and must not be reused as a sieve):
   |y_real| ≤ H·ln2 + log_geo_r(19) ≈ H·ln2 + 20.9,
   |y_complex| ≤ H·ln2 + log_geo_c(19) ≈ H·ln2 + 3.14.
   H is a tier parameter (§3), not a theorem: survivors are ideals
   whose orbit *could* contain a shape element of height ≤H.
4. **Exact stage (survivors only).** Fincke–Pohst enumeration of the
   coset inside the H-box sphere (K1a code path), exact integer
   representative per enumerated point, test top17=0 + endpoint
   rigidity exactly. Any shape hit: recover u, compute v with
   v²≡f (mod u) exactly, verify Res/B relation of §0, verify
   r = α·β²·(unit)² with explicit β and unit exponents, recompute
   Selmer coords independently and assert c5+c6=1. Header-only hits
   are not quotable (swarm108 friction rule).

Controls before any tier counts as run: (i) planted β = product of
known ambient S-prime generators × unit combo, α replaced by the
corresponding planted coset — pipeline must recover shape/coords;
(ii) D0/D14/crack20 norm controls B=2/29/43074 reproduced from
(u,v) by the §0 formulas; (iii) α itself (a=(1), B=1) must reproduce
K1a's exclusion (no height≤16 representative) through the same
sieve+exact path — a sieve that passes B=1 at H=16 is buggy, stop.

## 3. Bounds, tiers, pricing (judgement; calibration-gated)

Counts: prime ideals of norm ≤B number ≈π(B) (mean one degree-1
prime per p, Chebotarev) plus a thin f≥2 tail; ideals of norm ≤B
number ~κB with κ = regulator/discriminant residue constant not
measured at C19 — do not quote a κ. The priced bottleneck is step 2:
one bnfisprincipal per prime ideal. Its per-call cost at deg 37 is
**unmeasured** (exporter ran 32 S-prime calls inside a larger run);
pricing below is therefore conditional on a calibration gate, not
asserted.

| tier | B_max | prime ideals ≈π(B) | H cap | purpose |
|---|---|---|---|---|
| T0 | 10² | 25 | 8 | controls + timing calibration |
| T1 | 5·10³ | 669 | 8 | pilot; survivor-rate measurement |
| T2 | 5·10⁴ | 5133 | 10 | crack20-scale (B=43074 inside) |
| T3 | 5·10⁵ | 41538 | 12 | only on T2 signal, re-priced |
| T4 | 5·10⁶ | 348513 | 14 | Jason-level reprioritisation only |

Calibration gate (T0, mandatory before T1 dispatch): time
bnfisprincipal on ≥20 prime ideals with p∈[10³,2·10³] in one bnf
session; measure Babai+box survivor rate at H=6/8/10 and exact-stage
nodes/survivor on T1 ideals. Extrapolated tier cost =
π(B)·(sec/prime-ideal) + survivors·(exact sec), shardable by
p-range across parallel slots (disjoint prime ranges; bnfinit 113 s
paid per shard, so shards ≥500 prime ideals each). Illustrative
only: at 0.1–1 s/prime-ideal, T2 step 2 is 0.15–1.4 core-hours,
T3 is 1.2–12 core-hours — T3 is not staffable until calibration
pins the rate and T2 shows a signal (below). Steps 1/3 are
negligible next to step 2 at every tier (DFS + batch linear
algebra); step 4 cost is survivor-driven and measured at T1.

Height cap honesty: H caps the *sieve*, so a tier proves absence
only of shape elements with height ≤H and B≤B_max. Res~B with
deg m suggests typical u-height ~log₂B/m bits, but adversarial
height (large coefficients, small Res via cancellation) is exactly
what box searches kept missing; H=8/10/12 at T1/T2/T3 is a pricing
choice, and every negative RESULT must quote (B_max, H) jointly.

## 4. Kill criteria

- **K1b-T (per tier):** tier completes (all ideals N(a)≤B_max,
  sieve at stated H, exact stage on all survivors) with no shape
  hit ⇒ dead at (B_max,H); the next tier is a new claim needing
  re-pricing against the theory-sheet ceiling, not a continuation.
- **K1b-cost:** calibration extrapolates T2 step 2 above ~2
  core-hours, or T1 survivor rate makes step 4 dominate step 2 by
  >10× ⇒ do not dispatch T2 as designed; redesign (e.g. relation-
  based generator construction) or stop R1. Do not silently shrink
  B_max/H and keep the tier label.
- **K1b-signal (gate for T3):** T3 staffed only if T2 produces a
  near-miss signal — survivor whose exact representative has
  top17 height ≤4 bits, or ≥3 survivors with deg_z≤24 — indicating
  the orbit family approaches shape. Flat T2 (all survivors
  deg_z=36, top17 ≥10 bits, K1a-like plateau) kills R1 outright:
  ideal variation is then not buying shape proximity either.
- **K0 (global, inherited):** iso discharge changes kerDim or the
  c5+c6 functional ⇒ α and target re-derived before any tier runs.
- **Ceiling:** theory sheet caps C19 theory spend at ~6 light +
  2 medium slots before re-decision; R1-light + K1a + this sheet
  have spent 3 light. T0+T1 = 1 medium slot (calibration+pilot),
  T2 = 1 medium slot sharded. That exhausts the ceiling: T3/T4, or
  any H-raise re-run, needs Jason-level reprioritisation against
  t16/t17 cond2 and delta_class, which gate leaves; C19's generator
  does not. Caps frozen; no bnfcertify at deg 37 is a plan.

## 5. What a hit / a negative is worth

Hit: exact (u,v,coords c5+c6=1, β, unit exponents) record; span
6/6 in computed kernel; retires S1b/q dependence, feeds
Coleman/saturation. Still GRH=1 (coset identification), isoUsed=1
(cond2 row iso-gated), delta_paid=0, closes=0 — no leaf closes.
Negative at T2: no closing generator with B≤5·10⁴ and height≤10,
i.e. none at crack20's own scale; combined with dead monic boxes
that pushes the missing generator to genuinely large Res or
height, which is itself the input R6 (height/regulator bound)
needs to price all further searching. Either outcome terminates
R1; indefinite ideal-sweep escalation is the failure mode §4 caps.

RESULT swarm112_c19_R1_ideal K1a=killed_unit_only_plateau>=17bits B=|Res|_m_even_2|Res|_m_odd calib_B_D0=2_D14=29_crack20=43074 tiers=T0_1e2_T1_5e3_T2_5e4_T3_gated_T4_jason bottleneck=bnfisprincipal_per_prime_ideal~pi(B) calibration_gate=mandatory kill=K1b_tier_cost_signal_K0 ceiling=exhausted_at_T2 grh=1 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 EXIT:0

Friction footer: two header-level errors compounded in R1 pricing —
the Res=±2 claim (wrong by parity, §0) and the |coeff|≤1 shape
radius (interior u-coefficients are unrestricted, §2 step 3) — both
survived because they lived in docstrings, where no assert checks
them, while every asserted quantity in the same files was exact.
Rule: any norm/height/shape identity quoted in a header to price a
route must be asserted on the slice's known generators (here
D0/D14/crack20 B-values) in the same script that first quotes it;
identities that cannot be control-asserted get labelled judgement
and excluded from kill criteria. Measure: next route sheet's
pricing identities all carry a control assert or a judgement label.
