# Batch 2 — Five dual-number JVP / sensitivity demos (CS/AI)

Credit: Gemini (Google) Neon High — theorem guidance (parent folder).
Dual numbers / forward-mode AD are classical (Clifford, 1873); these are
teaching/benchmark demos, not new algorithms. Pure Python + NumPy
(1.26.4, Python 3.12.3); no JAX/PyTorch on this machine, so baselines are
central finite differences (FD) and hand-derived analytic formulas.
Reproduce: `python3 run_all.py` (~21 s wall here; writes `results.json`,
log in `results.log`). Each demo also runs standalone and asserts its
accuracy checks.

**Timing honesty:** this VM is CPU-throttled and other agents were
running in parallel; absolute times varied by up to ~5x between two runs
(e.g. attention primal at L=256: 17 ms then 91 ms). Accuracy numbers are
seeded/deterministic and identical across runs. Treat timings as rough
ratios only.

Shared code: `dual_vec.py` — vectorised (value, tangent) pairs, including
multi-directional seeding (tangent carries k directions at once).

## 1. `demo1_lorenz_sensitivity.py` — JVP through a chaotic ODE
Lorenz-63, RK4, tangent seeded wrt initial-condition direction + rho
together. Reference: independent variational-equation integration with
the analytic Jacobian matrix.

| T | \|tangent\| | dual vs variational (rel err) | best central-FD rel err |
|---:|---:|---:|---:|
| 1 | 1.04 | 4.8e-16 | 1.0e-10 |
| 2 | 1.79 | 7.3e-16 | 1.5e-10 |
| 5 | 1.88 | 5.3e-16 | 1.0e-09 |
| 10 | 5.52 | 1.9e-15 | 5.8e-10 |

Dual tracks the variational solution to roundoff; FD has a ~1e-9 floor
even at its best step. Honest caveat: over T≤10 from this start the
tangent only grows ~5x, so FD does not catastrophically break here —
the demo shows the accuracy gap, not a chaos blow-up. Timing (T=5,
noisy): dual ≈1.4x primal in run 1.

## 2. `demo2_nn_jacobian_hvp.py` — NN Jacobian + Hessian-vector product
(a) MLP R^n→R^128 Jacobian by one multi-directional dual pass vs FD vs
analytic: dual rel err ~2e-16 for n=2..32; FD 2e-10..1.2e-9. Dual was
also faster than FD here (0.10–0.33 ms vs 0.13–1.51 ms) because FD needs
2n evaluations. This is forward mode's regime (few inputs, many
outputs); for training gradients (many params, one loss) reverse mode
wins — see parent-folder benchmark §8.2.
(b) HVP H·v (577 params) by dual-seeding hand-written backprop
(forward-over-reverse): |Hv|=0.997, symmetry |vᵀHw−wᵀHv|=4.2e-17,
best FD-of-gradient rel err 8.7e-11. Timing: dual HVP ≈1.67x one
gradient evaluation, faster than FD-of-gradient (0.20 vs 0.25 ms).

## 3. `demo3_implicit_newton.py` — equilibrium (implicit-layer) sensitivity
x = tanh(Ax+p), n=60, contraction 0.7. Reference: implicit function
theorem (one linear solve). Dual numbers unrolled through K fixed-point
iterations: rel err vs IFT 2.0e-3 (K=5), 3.8e-6 (K=10), 2.0e-11 (K=20),
8.9e-16 (K=40). Central FD by re-solving: best 3.2e-11. Lesson, stated
plainly: unrolled dual differentiation is exact for the K-iteration
program but biased for the equilibrium until K is large; IFT is the
right tool when you can form/solve the Jacobian system (it was fastest
at n≤120, slowest at n=240 where its dense solve dominates:
11.9 ms vs 7.3 ms dual-K40).

## 4. `demo4_gauss_newton.py` — nonlinear least squares, dual Jacobian
Fit a·exp(−bt)+c·sin(dt+e), 5 params, 200 residuals, noise σ=0.02.
Jacobian rel err: dual 7.6e-17, central FD 1.8e-10; dual Jacobian
0.22 ms vs FD 0.44 ms. Gauss-Newton converged in 9 iterations with
identical results for dual/FD/analytic Jacobians (rms 0.02056,
|θ−θ_true|=0.0057) — FD's Jacobian error did not hurt this well-posed
fit; the dual win here is exactness + speed, not a better optimum.
Linearised parameter std errors from the dual Jacobian
[0.0057, 0.0032, 0.0022, 0.0012, 0.0029] bracket the actual errors
[0.0048, 0.0029, 0.0012, 0.0003, 0.0001] sensibly.

## 5. `demo5_attention_jvp.py` — transformer attention sensitivity
Single-head attention, d=64, JVP wrt input direction U through
QKᵀ/softmax/V-mix. Amplification |dout|/|U|: 0.61 (L=16), 0.37 (L=64),
0.23 (L=256) for a unit-Frobenius random direction; best central-FD
rel err 5e-11..1.1e-10 (dual is the reference; FD floor again).
Temperature sweep (L=64): amplification 0.20 / 0.33 / 0.85 / 2.02 at
temp 2 / 1 / 0.5 / 0.25 — sharper attention is locally much more
sensitive, quantified exactly in one dual pass. Cost: dual ≈2.3–4.4x
primal across runs (extra L×L tangent matmuls), comparable to FD's
2 primals but without the error floor. Scope: one head, no
layernorm/MLP — mechanism demo, not a production transformer.

## Bottom line
Across all five: dual JVP = exact-to-roundoff directional derivatives
(rel err 1e-15..1e-17 vs analytic/variational/IFT references) in one
seeded pass at roughly 1.4–4x primal cost; central FD floors at
~1e-9..1e-11 relative error at its best step size in every demo. Dual
does not beat reverse mode for many-parameter gradients, IFT for
converged equilibria at small n, or change a well-posed fit's optimum.
Its wins: exactness, no step-size tuning, and many-outputs/few-inputs
Jacobians.
