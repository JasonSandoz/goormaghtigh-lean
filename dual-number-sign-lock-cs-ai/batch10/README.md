# Batch 10 — Dual-Number Root-Finding / Newton / Interval Demos

**Credit: Gemini (Google) Neon High — theorem guidance.**

Five runnable demos/benchmarks (pure Python 3, no dependencies) on what
dual numbers do for root-finding, extending `../` (AD/ML, pruning,
robotics, benchmarks). They reuse the parent `../dual_numbers.py`
(`Dual`, `HyperDual`) rather than redefining it.

**Honesty labels.** Dual numbers (Clifford, 1873), Newton, Halley,
interval Newton, and implicit differentiation are all classical. Nothing
here is a new algorithm. The contribution is measured comparison against
real baselines (analytic derivative, finite differences, secant,
exclusion+bisection), including where dual numbers lose.

**Timing caveat (important).** This VM is CPU-throttled and other agents
were running in parallel during the recorded run, inflating wall times
by roughly an order of magnitude vs an isolated run (e.g. demo 1 dual
Newton: 220 µs/solve in `results.log`, 32.5 µs/solve isolated; analytic
14.2 vs 3.7 µs). Treat wall times as order-of-magnitude / ratio hints.
The deterministic quantities — iteration counts, evaluation counts, box
counts, errors — are exact and reproducible, and are the real results.

## Files

| File | Demo |
|---|---|
| `common.py` | Polymorphic sin/cos/exp for float/Dual, dense linear solve, median timing |
| `demo1_newton_scalar.py` | Scalar Newton: dual vs analytic vs forward/central FD vs secant |
| `demo2_newton_system.py` | Multivariate Newton: Jacobian by dual seeding vs FD vs analytic, n=2..16 |
| `demo3_interval_newton.py` | Interval Newton with interval-dual (F, F′) enclosures; certified roots vs exclusion+bisection |
| `demo4_differentiable_root.py` | Differentiating through a root: implicit vs unrolled vs FD (implicit-layer/DEQ shape) |
| `demo5_halley_hyperdual.py` | Halley (cubic, hyper-dual f/f′/f″) vs Newton (quadratic, dual f/f′) |
| `test_batch10.py` | 11 unit tests (deterministic assertions only, never wall time) |
| `run_all.py` | Runs all five, writes `results.json` |
| `results.log`, `results.json` | Recorded run output / machine-readable results |

Run: `python3 run_all.py` (~28 s under load) and `python3 -m unittest -v`
(11 tests, OK).

## Results (from `results.log`)

### 1. Scalar Newton — dual = analytic iterations, no step size

5 problems (x³−2x−5, cos x−x, x²−2, eˣ−3x, Kepler e=0.8), tol 1e-15:

| method | total iters | max root error | passes/solve | µs/solve (loaded VM) |
|---|---:|---:|---:|---:|
| dual | 28 | 2.2e-16 | 1 dual | 220 |
| analytic | 28 | 2.2e-16 | f + f′ | 14 |
| forward FD (h=1e-6) | 29 | 2.2e-16 | 2 f | 15 |
| central FD (h=1e-6) | 28 | 2.2e-16 | 3 f | 23 |
| secant | 34 | 2.2e-16 | ~1 f | 25 |

Dual matches analytic iteration-for-iteration on every problem — it *is*
the analytic derivative, obtained without deriving it. FD also reaches
machine precision (derivative error doesn't move Newton's fixed point);
its cost shows up as extra iterations when h is badly chosen: on cos x−x,
forward-FD iterations go 8, 6, 5, 5, 5, 6, 8 for
h = 1e-2 … 1e-14 (truncation, then cancellation). Dual has no h. In pure
Python, dual objects cost ~10–15× a float evaluation, so dual loses on
wall time for cheap f; it wins on not needing f′ or h.

### 2. Multivariate Newton — exact Jacobian, n seeded passes

Chain system, solution xᵢ=1, n = 2, 4, 8, 16, dense solve shared:

- Dual Jacobian error **0.0** (roundoff-only) at every n; FD Jacobian
  error **1.0e-6** (h=1e-6). Newton still converges either way — FD
  costs exactly **1 extra iteration** (7 vs 6) at every n.
- Evaluation passes per solve at n=16: dual 102 (16 dual passes/iter),
  FD 126, analytic 6 F-evals (+ hand-coded Jacobian).
- Wall time at n=16 (loaded VM): dual 131 ms, FD 29 ms, analytic
  7.4 ms. Forward mode pays n passes for an n×n Jacobian and Python
  dual arithmetic is heavy; a hand-derived Jacobian is far cheaper
  *if someone has derived and debugged it*. The shared dense O(n³)
  solve increasingly dominates all methods (a sparse solver would
  change the balance; not claimed).

### 3. Interval Newton — proof of completeness, 15–49× fewer boxes

Interval-dual seeding X + [1,1]ε returns enclosures of both F(X) and
F′(X) in one pass. Interval Newton then prunes boxes by proof and
certifies unique roots; baseline is sound exclusion+bisection to the
same 1e-12 tolerance:

| problem | roots | certified unique | Newton boxes | baseline boxes | ratio |
|---|---:|---:|---:|---:|---:|
| x³−2x−5 on [−3,3] | 1 | 1 | 7 | 115 | 16.4× |
| sin x−x/2 on [−10,10] | 3 | 2 | 23 | 503 | 21.9× |
| (x−1)(x+2)(x−0.5) on [−5,5] | 3 | 3 | 17 | 255 | 15.0× |
| eˣ−3x on [−2,5] | 2 | 2 | 15 | 729 | 48.6× |

All roots enclosed in boxes of width 1e-12; counts match known roots.
The one uncertified root is x=0 for sin x−x/2, which sits exactly on a
bisection boundary, so the strict-interior uniqueness test never fires
— found and enclosed, just not certified. **Caveats:** no outward
rounding, so the guarantee holds only up to endpoint roundoff (a
production interval library rounds outward); interval overestimation
(dependency problem) is kept mild by factored forms. Plain Newton
(demo 1) is far faster per root but proves nothing about roots it
didn't find — this pays boxes for completeness.

### 4. Differentiable root — implicit exact, unrolled lags, FD floors

x³+θx−1=0 at θ=1, root 0.682327803828019, dx/dθ = −0.284693079975319:

- **Implicit** (−F_θ/F_x, both partials by dual seeding): error **0.0**
  vs analytic truth; one solve + 2 dual evals.
- **Unrolled** (θ seeded as Dual through Newton): error 0.0 at full
  convergence, but the derivative *lags* the root — after k=5
  iterations |xₖ−x*| = 1.1e-16 while derivative error is still
  **8.2e-12**; k=4: root err 1.2e-10, derivative err 8.1e-7. Truncated
  solvers give truncated derivatives, worse than the root suggests.
- **FD on θ:** central error bottoms out at 2.4e-11 (h=1e-6) and rises
  to 2.6e-7 at h=1e-10; forward FD best 1.1e-8. Two extra solves.
- 2D system: implicit dz/dθ = [0.720918041084, −0.279081958916],
  agreeing with central FD to 4.3e-11 (FD's own floor).

Scope: scalar/2D analogue of implicit layers/DEQ. For many parameters
the implicit route in frameworks is reverse-mode (adjoint);
dual/forward mode fits few-parameter sensitivities.

### 5. Halley vs Newton — fewer iterations, not faster here

5 problems (incl. a far start), tol 1e-15:

| method | total iters | passes | max error | µs/solve (loaded VM) |
|---|---:|---:|---:|---:|
| Newton, dual | 29 | 29 dual | 2.2e-16 | 295 |
| Halley, hyper-dual | 22 | 22 hyper-dual | 1.1e-16 | 507 |
| Halley, FD f′/f″ | 22 | 66 f | 2.2e-16 | 88 |
| Newton, analytic | 29 | 58 f/f′ | 2.2e-16 | 16 |

Cubic convergence is real (x²−2 errors: Newton 8.6e-2, 2.5e-3, 2.1e-6,
1.6e-12, …; Halley 1.4e-2, 3.6e-7, 2.2e-16) and saves 7 of 29
iterations — but at a 1e-15 tolerance floor the absolute saving is
small, and a hyper-dual pass costs more than a dual pass, so Halley
loses on wall time for cheap f in Python. It wins when f is expensive
(a simulation) and f″ comes nearly free via AD: then 22 passes beat 29.

## Bottom line

Dual numbers buy **exact derivatives with no hand-derivation and no
step size** (demos 1, 2, 4), **certified completeness** when combined
with intervals (demo 3), and **exact second derivatives** for
higher-order methods (demo 5). They do not buy Python wall-time speed
for cheap functions — analytic derivatives and even FD are faster per
solve — and forward mode's n-pass Jacobian is the wrong tool when a
hand-coded or reverse-mode Jacobian is available. The wins are
correctness, certificates, and not having to derive or tune anything.
