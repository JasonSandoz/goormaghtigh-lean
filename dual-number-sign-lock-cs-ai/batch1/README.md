# Batch 1 — Dual-number CS/AI demos: AD accuracy/speed variants

Five runnable demos/benchmarks of dual numbers (`a + bε`, `ε² = 0`) as
forward-mode automatic differentiation, varying the regime to show where
dual numbers win (exactness, JVPs, gradient checking) and where they lose
(many-parameter gradients, pure-Python object overhead). Companion to the
parent folder's `README.md` / `benchmark.py`; this batch adds new variants
(step-size sweeps incl. high-frequency/steep cases, many-output JVPs,
batched-direction gradients, hyper-dual Hessian h-sweeps, MLP gradient
checking with an injected backprop bug + training-cost comparison).

**Honesty labels.** Dual numbers / forward-mode AD are classical (Clifford
1873; Griewank & Walther). Nothing here is a new algorithm, and nothing
here speeds up ML training — demo 3/5 show the opposite. No JAX/PyTorch/
TensorFlow is installed on this machine, so no compiled-AD comparison is
claimed. Per-call times are median **CPU time** (`time.process_time`):
wall-clock timings on this throttled VM varied several-fold between
repeats and even inverted size ordering (measured), while CPU time was
stable to a few percent. Total wall time is reported separately. Repeat counts are recorded per row in
`results.json` (x1 = single timed run; pure-Python dual gradient at
n=512 is omitted to bound runtime and labelled as such).

| File | Variant | Checked against |
|---|---|---|
| `demo01_scalar_accuracy_sweep.py` | Dual vs forward/central FD (h=1e-1…1e-12) vs complex-step, 4 functions incl. sin(50x), steep softplus | Closed-form derivatives |
| `demo02_jvp_many_outputs.py` | JVP f:Rⁿ→Rᵐ, NumPy-vectorised dual vs central FD vs pure-Python Dual vs plain eval | Analytic Jacobian·v |
| `demo03_gradient_scaling.py` | Rosenbrock gradient n=2…512: dual-Python, dual-NumPy batched directions, batched FD, analytic reverse | Analytic gradient |
| `demo04_hyperdual_hessian.py` | Hyper-dual exact Hessian n=2…16 vs FD Hessian with h-sweep | Analytic Hessian |
| `demo05_mlp_gradient_check_training.py` | MLP (161 params) gradient check: correct vs buggy backprop vs dual vs FD; 60-step training cost per gradient source | Dual gradient itself / loss decrease |
| `common.py` | Imports parent `../dual_numbers.py`; median timing helper | — |
| `run_all.py` | Runs all 5, writes `results.json` + `RESULTS.md` (numbers generated, not hand-typed) | — |
| `test_batch1.py` | 5 accuracy-only unit tests | Analytic values |

Run:

```bash
python3 run_all.py            # writes results.json, RESULTS.md
python3 -m unittest -v        # accuracy tests only
python3 demo02_jvp_many_outputs.py   # any demo standalone
```

Measured numbers: see `RESULTS.md` (generated) and `results.json` (full
data incl. repeat counts and FD h-sweeps). Raw console log: `run_output.log`.
