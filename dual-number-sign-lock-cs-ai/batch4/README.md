# Batch 4 — Dual Numbers for ML Gradients & Optimization

Five runnable demos/benchmarks. Pure Python 3 + NumPy, importing
`Dual`/`HyperDual` from `../dual_numbers.py`. Each demo asserts its own
correctness checks against analytic/backprop ground truth; a failed
assert aborts the run instead of writing partial results.

```bash
python3 run_all.py          # all 5 demos -> results.json (+ results.log)
python3 -m unittest -v      # 5 fast unit tests
python3 demo3_newton_hyperdual.py   # any demo also runs standalone
```

**Honesty labels.** Dual numbers / forward-mode AD are classical
(Clifford, 1873; Griewank & Walther); nothing here is a new algorithm,
and nothing here validates the speculative directions in the parent
README §4. Baselines are real: central/forward finite differences,
hand-coded backprop / analytic gradients and Hessians, grid search.
Timings are medians on this VM under heavy CPU contention (other
agents running; identical code measured 1.5 ms in one regime and
3.6 ms in another), so **ratios are indicative, absolutes are not** —
accuracy and iteration counts are the robust results. Full data:
`results.json`, raw log: `results.log` (run: exit 0, 69 s wall).

## Results

### 1. GD with exact vs FD gradients (`demo1_gd_exact_vs_fd.py`)
Ill-conditioned quadratic, n=12, λ∈[1,100], 1000 GD steps.

| regime | method | grad err @x0 | final f |
|---|---|---:|---:|
| plain | dual | 0.0 | 1.47e-11 |
| plain | central FD | 7.7e-09 | 1.47e-11 |
| plain | forward FD | 5.0e-05 | 4.83e-11 |
| loss + 1e8 offset | dual | 0.0 | 1.47e-11 |
| loss + 1e8 offset | central FD | 5.4e-03 | 2.67e-05 |
| loss + 1e8 offset | forward FD | 1.3e-02 | 3.31e-05 |

Without the offset FD is nearly as good as exact. With a 1e8 constant
in the loss, FD gradient error jumps ~5–6 orders of magnitude
(catastrophic cancellation) and GD stalls at the FD noise floor,
final f ~10⁶× worse; the dual gradient is identical to analytic in
both regimes because the derivative rides in a separate component.
Dual gradient ~1.5–3.6 ms vs ~0.1–0.5 ms FD (NumPy) vs ~1 µs analytic.

### 2. MLP training (`demo2_mlp_training.py`)
2→4→1 tanh MLP, 17 params, 32 points, 120 full-batch GD epochs,
identical init/lr. Loss 0.9578 → **0.00646308 for all three methods**.

| method | grad err @p0 | time/epoch |
|---|---:|---:|
| dual forward (17 seeded passes) | 1.1e-16 | 128.7 ms |
| backprop (NumPy) | 0.0 (reference) | 0.04 ms |
| central FD | 1.3e-10 | 0.67 ms |

Dual gradient = backprop gradient to machine precision with **zero
adjoint code written**, and trained losses agree exactly. But
pure-Python forward mode is ~3000× slower per epoch than vectorised
backprop here. Forward mode is a correctness/gradient-checking tool
for many-parameter training, not an accelerator — this is why
frameworks use reverse mode.

### 3. Newton with hyper-dual Hessians (`demo3_newton_hyperdual.py`)
Logistic regression, 6 params, N=200. Hessian max err at w=0:
hyper-dual **1.7e-16** (763 ms) vs FD **1.1e-08** (24 ms);
dual gradient 68 ms.

| method | iterations | final loss | ‖grad‖ |
|---|---:|---:|---:|
| Newton + hyper-dual Hessian | 6 | 0.36410820 | 2.6e-12 |
| Newton + FD Hessian | 6 | 0.36410820 | 2.5e-12 |
| GD + dual gradient (lr=1) | 150 (cap, not converged) | 0.36410914 | 2.5e-04 |

Exact Hessians with no Hessian derivation and no FD step to tune;
Newton converges in 6 iterations where GD had not converged after
150. FD-Newton also works on this well-conditioned convex problem —
the hyper-dual win is exactness/robustness, paid for in Python time.

### 4. Hessian-vector products (`demo4_hessian_vector.py`)
Seed a gradient function with dual direction v → derivative component
is exactly Hv, no Hessian matrix formed.

- Rosenbrock n=64 Hv: dual err **5.7e-14** (5.1 ms) vs central-FD-of-
  gradient err **1.4e-06** (42 µs, NumPy-vectorised — FD is faster here).
- Power iteration with dual HVPs only (500 iters): λ_max estimate
  1845.211081 vs true 1845.211081, err **2.5e-12**.
- Hessian-free Newton-CG, logistic regression d=20, N=300:
  **6 Newton iterations / 70 dual HVPs**, loss 0.30088571, vs
  **466 GD iterations** to the same loss.

### 5. Hypergradients through unrolled GD (`demo5_hypergradient.py`)
Ridge regression d=8, N_train=15, N_val=200; seed θ=log λ as a dual
number and differentiate through 100 inner GD steps.

- At λ=0.01: val loss 4.675182, dual hypergradient **−1.18350335**
  (266 ms, one unroll). Central FD: err 2.3e-06 at h=1e-2,
  2.1e-10 at h=1e-4, 1.8e-09 at h=1e-6 (3.2 ms, two retrainings).
- 25 outer GD steps on θ: λ 0.01 → **0.12193**, val **1.295680**
  (7.7 s). Grid search, same 25 inner trainings: λ=0.14678,
  val 1.327531 (0.16 s). Default λ=0.01: val 4.675182.

Outer GD reaches slightly better val loss than the grid at a
continuous λ, but wall-clock strongly favours the grid in pure
Python. Caveat: this is the exact derivative of the 100-step
training *procedure*, not of the exact ridge optimum.

## Bottom line

Across all five: dual/hyper-dual numbers buy **exactness** —
gradients immune to loss offset/scaling (Demo 1), backprop-identical
gradients with no adjoint code (2), exact Hessians for Newton (3),
exact HVPs for curvature and Hessian-free Newton-CG (4), and exact
hypergradients through an optimizer (5). They do **not** buy speed in
pure Python: every dual method here is 10²–10³× slower than the
NumPy analytic/FD baseline. The wins are correctness, robustness,
and not having to derive or tune anything.
