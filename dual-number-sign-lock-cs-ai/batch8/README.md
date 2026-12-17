# Batch 8 — Dual numbers in finance: Greeks and risk (5 demos)

**Credit: Gemini (Google) Neon High — theorem guidance.**
Companion to `../README.md`. Dual numbers / forward-mode AD in finance
are classical and widely used (pathwise Greeks; the forward cousin of
adjoint/AAD risk). Nothing here is a new algorithm — these are measured
demos against real baselines: closed-form Greeks, bump-and-revalue
finite differences, likelihood-ratio Monte Carlo.

Run: `python3 run_all.py` (~20 s on this throttled VM; writes
`results.json`, raw log `run_output.log`). Tests:
`python3 -m unittest -v` (6 tests, all pass). Dependencies: NumPy +
SciPy (`ndtr`); reuses `../dual_numbers.py:Dual`. `finance.py` adds
erf/Φ lifted to duals, a Black–Scholes pricer generic over
float/Dual/HyperDual2 (seed an input, get that Greek; seed two, get
the cross-Greek), analytic Greeks as ground truth, and a
NumPy-vectorised dual pricer.

**Timing honesty:** this VM is CPU-throttled and shared; absolute
times varied ~±30% across three runs (e.g. demo-1 dual book
206/273/310 ms). Accuracy numbers are deterministic (fixed seeds);
timing ratios are the point, not absolutes.

## Demo 1 — Black–Scholes Greeks (`demo1_bs_greeks.py`)

S=K=100, T=1, r=5%, vol=20%, price 10.450584. One seeded dual pass
per first-order Greek, hyper-dual for second-order:

| Greek | dual | analytic | abs err |
|---|---:|---:|---:|
| delta | 0.636831 | 0.636831 | 3.3e-16 |
| vega | 37.524035 | 37.524035 | 1.4e-14 |
| rho | 53.232482 | 53.232482 | 0 |
| dV/dT (=−theta) | 6.414028 | 6.414028 | 8.9e-16 |
| gamma (hyper-dual) | 0.018762 | 0.018762 | 1.0e-17 |
| vanna (hyper-dual) | −0.281430 | −0.281430 | 1.1e-15 |
| volga (hyper-dual) | 9.850059 | 9.850059 | 1.1e-13 |

Bump-and-revalue delta has the usual U-shaped error: central FD best
6.1e-12 at h=1e-4, degrading to 3.3e-07 at h=1e-8 (cancellation);
forward FD best 1.2e-08. Dual has no h to tune.

200k-option book (median times, final run): dual price+delta
310 ms, analytic delta 89 ms, price-only 136 ms, central-FD delta
222 ms. Dual delta max err vs analytic 4.2e-15; FD (h=0.01) max err
1.6e-06, RMS 1.9e-08. Four Greeks by dual = four seeded passes,
867 ms (~10x one analytic-delta pass). **Verdict: dual buys exactness
at roughly FD-central cost; a hand-derived analytic Greek is still
fastest, and forward mode scales linearly in #Greeks wanted.**

## Demo 2 — Delta hedging (`demo2_delta_hedging.py`)

Short ATM call, daily rebalancing, 4000 GBM paths × 252 steps.
Terminal hedging-error std: unhedged 15.58; dual-delta 0.4355;
FD-delta h=1.0 → 0.4361; FD-delta h=0.01 → 0.4355 (relative
difference from dual: 1e-7). Mean turnover $552; 5 bp costs shift
mean P&L to −0.285 and raise RMSE 0.436 → 0.532.
**Verdict: exact delta does not hedge measurably better than a sane
bump — discrete-rebalancing gamma error and transaction costs
dominate. Anyone selling duals as a hedging edge is overselling.**

## Demo 3 — Bond / rates risk (`demo3_bond_risk.py`)

30y 4% semiannual bond at 4.5%: price 91.8128, modified duration
16.787, dual DV01 0.154130 and hyper-dual convexity 400.233, both
exact vs analytic formulas (err 0.0 at print precision). Bump
convexity error is U-shaped with a high floor: best 2.6e-04 at
h=1e-4, back to 2.20 at h=1e-8 — second derivatives are where FD
hurts most and hyper-duals earn their keep.

Key-rate DV01s (10 tenors, own-tenor discounting): seeded dual per
tenor, sum = −parallel DV01 exactly (identity unit-tested), max
|dual − bump(h=1e-6)| 7.6e-12. Scaling in #tenors n: forward dual,
NumPy dual, and bump are all O(n²) in this setup (one pass / two
pricings per tenor); pure-Python Dual objects are 10–300x slower
than float bump (object overhead, e.g. n=80: 205 ms vs 7.7 ms),
NumPy dual is fastest (0.71 ms at n=80). **Verdict: for many risk
factors forward mode is the wrong shape — reverse-mode adjoint/AAD
is O(1) passes; duals win on exactness and code reuse (same pricer),
not asymptotics.**

## Demo 4 — Monte Carlo Greeks (`demo4_mc_pathwise_greeks.py`)

200k paths. Vanilla call delta (true 0.636831): pathwise/dual
0.637043 ± 0.001289; bump-CRN h=0.01 identical SE (0.001288);
bump with *independent* paths explodes as h shrinks (SE 0.023 at
h=1, 2.32 at h=0.01, estimate −1.47). Pathwise vega 37.498 ± 0.169
(true 37.524).

**Failure mode, included on purpose:** digital call delta (true
0.018762) — pathwise/dual returns exactly 0.000000 ± 0, because the
payoff derivative is 0 almost everywhere and the dual cannot see the
jump. Bump-CRN works (0.018787 ± 0.000667 at h=0.1, SE growing as
h→0); likelihood-ratio is best here (0.018755 ± 0.000062).
**Verdict: pathwise dual Greeks are excellent for smooth payoffs and
silently, confidently wrong for discontinuous ones — check payoff
smoothness before trusting them.**

## Demo 5 — Implied vol + Taylor P&L explain (`demo5_implied_vol_taylor_pnl.py`)

(a) Newton implied vol, 28 options (K=60…150, T=0.02…2, true vol
20%, price tol 1e-12): dual-vega Newton price-converges 28/28 with
mean 5.18 pricer evals (price+vega in one pass) vs FD-forward
27/28 at 11.04 evals and FD-central 27/28 at 15.44. Honest caveat:
4/28 dual cases are *vol-unidentified* — short-dated far-from-strike
options (K=60/80/125/150, T=0.02) where vega ≈ 0 and price tolerance
is met at the wrong vol; no derivative flavour fixes an unidentified
parameter. On identified cases max |σ−0.20| ≤ 9.5e-10.

(b) Taylor P&L explain vs full revaluation, spot ±20% × vol ±10 pts
(861 shocks, option $10.45): delta-only RMS err $2.65 (max $6.84);
+gamma $1.93 ($3.79); +vega $0.566 ($2.43); +vanna/volga
(hyper-dual cross terms) $0.560 RMS but *worse* max err $2.95 —
higher-order Taylor helps typically and hurts in the tails.
**Verdict: Greeks explain small moves; at ±20% spot shocks only full
revaluation is honest, whatever order you stop at.**

## Bottom line

Dual numbers in finance buy: exact Greeks from the *same* pricer code
(no bump tuning, no cancellation floor — decisive for gamma/
convexity), one-pass price+Greek for Newton/pathwise MC, and exact
cross-Greeks via hyper-duals. They do not buy: speed over analytic
formulas, better hedges than a sane bump, O(1)-pass many-factor risk
(that is adjoint), or Greeks of discontinuous payoffs (that is
likelihood-ratio / bump-CRN). Same lesson as the parent folder:
exactness and structure, not magic.
