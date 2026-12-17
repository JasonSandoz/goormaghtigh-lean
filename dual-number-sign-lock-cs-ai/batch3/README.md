# Batch 3 — Dual numbers, Hessian / second-order demos & benchmarks

Five runnable CS/AI demos built on **hyper-dual numbers**
$a+b\varepsilon_1+c\varepsilon_2+d\varepsilon_1\varepsilon_2$
($\varepsilon_1^2=\varepsilon_2^2=0$), the second-order extension of the
dual numbers in `../dual_numbers.py`. Seeding input $i$ with $b=1$ and
input $j$ with $c=1$ makes $d$ carry the exact mixed partial
$\partial^2 f/\partial x_i\partial x_j$ — no step size, no truncation
error, only float roundoff.

**Honesty labels.** Hyper-dual numbers are classical (Clifford 1873;
Fike & Alonso 2011) — this is a teaching/benchmark implementation, not
a new algorithm, and not evidence about Goormaghtigh H2/Zone 5. Every
number below is checked against a closed-form analytic
gradient/Hessian or a known optimum/true parameter, with fixed seeds.
Baselines are given their best case where practical (analytic gradients
for GD/BFGS, FD reported at its *best* step size over a sweep). Timings
are medians on this CPU-throttled VM and varied several-fold between
runs under load; accuracy and iteration counts are deterministic.

Run: `python3 run_all.py` (47.7 s in the recorded run; writes
`results.json`, log in `results.log`) and `python3 -m unittest -v`
(6 tests, all passing). Pure Python 3 + NumPy; no JAX/PyTorch on this
machine, so no compiled-AD comparison is claimed.

| File | Question |
|---|---|
| `hyperdual.py` | `HyperDual` (+exp/log/sin/cos/tanh/sigmoid/sqrt/div/pow), Hessian (symmetry: $n(n+1)/2$ passes), diagonal, $u^THv$, $v^THv$ (1 pass), HVP ($n$ passes) |
| `problems.py` | Rosenbrock, ill-conditioned quadratic, logistic regression — all with analytic grad/Hessian ground truth |
| `demo1_hessian_accuracy.py` | Hyper-dual vs FD Hessian accuracy + scaling $n=2..32$ |
| `demo2_newton_vs_gd_bfgs.py` | Damped Newton (hyper-dual Hessian) vs GD-BB vs BFGS |
| `demo3_hvp_sharpness.py` | HVP, $v^THv$, Hutchinson trace, Lanczos sharpness $\lambda_{\max}$, SAM-style check |
| `demo4_laplace_uncertainty.py` | Laplace posterior from Hessian at MAP: calibration, OOD, CI coverage |
| `demo5_hessian_pruning.py` | Diagonal-OBS Hessian saliency pruning vs magnitude vs random |

## Results (recorded run, `results.log` / `results.json`)

### 1. Hessian accuracy & scaling
Rosenbrock $n=8$: hyper-dual Hessian max error **2.3e-13** (36 passes,
1.66 ms) vs best FD over $h=10^{-1}..10^{-7}$: **1.05e-05** at
$h=10^{-4}$ — hyper-dual ~4.6e7× more accurate, no $h$ to tune. FD
error is U-shaped in $h$ (2.0 at $h=0.1$, 12.2 at $h=10^{-7}$:
truncation then cancellation). Scaling: hyper-dual error stays
~1e-13 at $n=32$ but takes 162.7 ms (528 passes) vs analytic 0.078 ms
and FD 25.9 ms (err 2.9e-04). **Exactness win, not a speed win**:
$O(n^2)$ seeded passes, each $O(n)$ here.

### 2. Newton vs GD-BB vs BFGS (stop $\|\nabla f\|_\infty<10^{-8}$)
- Quadratic $n=20$, $\kappa=1000$: Newton **1 iteration** (420 passes
  incl. final check, 269.6 ms), BFGS 30 iters / 2.6 ms, GD-BB capped
  at 2000 iters, not converged ($\|\nabla f\|_\infty=2.6$e-06).
- Rosenbrock $n=10$: Newton 44 iters / 156.9 ms, BFGS 87 / 7.2 ms,
  GD-BB capped at 2000, not converged (4.9e-05).
- Logistic $d=10{+}1$, $N=200$: Newton **6 iters** but 1765.6 ms
  (462 passes × $N=200$ samples in pure Python), BFGS 62 iters /
  4.4 ms, GD-BB 26 iters / 1.9 ms. All reach $f=0.336849$.

Newton wins iterations and needs no hand-derived Hessian; it loses
wall time to BFGS+analytic gradient in pure Python. That is the honest
trade — in a compiled framework reverse-over-forward changes the cost
picture, but that is not measured here.

### 3. HVP, sharpness, Hutchinson trace (logistic optimum)
$\lambda_{\max}=0.182805$, trace $=1.237569$ (analytic). Full
hyper-dual Hessian err 1.1e-16 (66 passes). **One-pass** $v^THv$ err
5.6e-17 in 3.74 ms — the sweet spot. Hutchinson trace from 200
Rademacher probes (1 pass each): 1.2352, rel. err **0.19%** (1.29%
after 20 probes). HVP: hyper-dual err 4.2e-17 at 11 passes / 91.3 ms
vs best FD-gradient HVP err 1.4e-12 (2 analytic grad evals) — FD is
often good enough. Lanczos $\lambda_{\max}$: exact-HVP err 1.1e-16,
FD-HVP err 1.0e-12 (steps $=n=11$ here, so exactness is by
construction; large-$n$ use is steps $\ll n$, approximate). SAM-style:
$\tfrac{\rho^2}{2}\lambda_{\max}=9.14$e-04 vs actual loss increase
9.12e-04 at $\rho=0.1$ (ratio 0.998). Rosenbrock $n=32$: HVP err
2.3e-13 / 6.5 ms (32 passes) vs one-pass $v^THv$ 0.35 ms.

### 4. Laplace approximation (logistic $d=8{+}1$, $N_{tr}=120$, $N_{te}=4000$)
MAP by hyper-dual Newton (6 iters); posterior
$\mathcal N(w_{MAP}, H^{-1})$, prior var 4. Test log loss: plug-in
0.5108, **Laplace full 0.5053**, Laplace diagonal 0.5059, oracle
(true weights) 0.4727; ECE 0.0606 → 0.0523; accuracy unchanged 0.7540.
OOD (inputs ×3): mean predictive logit-variance 0.684 → 5.607, mean
entropy plug-in 0.201 vs Laplace 0.316 (less overconfident).
**Coverage check**: 60 repeated experiments, 90% Laplace credible
intervals covered the true weight **329/360 = 0.914** (nominal 0.90,
binomial SE ~0.016). Small in-distribution gain, real uncertainty
signal; diagonal Hessian captures most of it. Laplace is still a
Gaussian approximation — coverage here is empirical, not a guarantee.

### 5. Hessian-saliency pruning (MLP 6→8→1, 65 params, 3 seeds)
Synthetic regression with deliberately mis-scaled features (scales
0.1–10, disclosed: the regime where magnitude pruning is predicted to
fail). Diagonal saliency $s_i=\tfrac12|H_{ii}|w_i^2$, $H_{ii}$ exact
via 65 hyper-dual passes (grad err vs analytic ~1e-15). Mean test MSE
(base 0.0866), no retraining:

| pruned | Hessian saliency | magnitude | random |
|---:|---:|---:|---:|
| 10% | **0.0870** | 0.2071 | 0.7250 |
| 20% | **0.0924** | 0.4421 | 7.2590 |
| 30% | **0.1030** | 0.8106 | 10.3422 |
| 50% | **0.3325** | 1.8941 | 2.6038 |

Diagonal-only (not full OBS with $H^{-1}$ compensation), tiny network,
constructed scaling — the margin should not be extrapolated to
well-scaled large models, where magnitude pruning is far more
competitive.

## Bottom line
Hyper-dual second-order information is **exact** (roundoff-level
Hessians, $v^THv$, saliencies, posterior covariances) with zero
derivation and zero step-size tuning. Its costs are equally clear:
$O(n^2)$ passes for a full Hessian and $O(n)$ for an HVP in this
pure-Python form, so it loses wall time to analytic derivatives /
BFGS / FD where those are accurate enough. The one-pass quadratic form
(curvature, Hutchinson trace) is the best cost/accuracy point.
