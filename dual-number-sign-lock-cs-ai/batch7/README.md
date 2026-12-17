# Batch 7 — Dual numbers for physics / ODE sensitivity (5 demos)

**Credit: Gemini (Google) Neon High — theorem guidance** (parent folder).
Dual numbers are classical (Clifford, 1873); seeding a parameter/initial
condition with `eps` (`eps^2=0`) and pushing it through an RK4 integrator is
standard forward-mode AD for ODE sensitivities, not a new algorithm. This
batch measures what it does and does not buy on five physics/ODE problems.

**Key honesty distinction, applied throughout:** a dual derivative is *exact
for the RK4-discretised trajectory map*. Accuracy against the continuous ODE
is separately bounded by RK4 truncation, and is reported separately wherever
an analytic reference exists. Timings are median **process-CPU** times
(wall time on this contended VM was inflated several-fold; observed
dual/float wall ratios swung 37×–88×). Pure-Python `Dual` objects (parent
folder's `dual_numbers.py`) are slow: **~11–23× one float evaluation** in
these demos. The win is exactness/structure, not Python speed — finite
differences (FD) were faster in every demo below.

Run: `python3 run_all.py` (writes `results.json`, log in `output.log`;
~33 s wall / ~14 s CPU here) and `python3 -m unittest -v` (5 tests).

| File | Problem | Sensitivity | Reference |
|---|---|---|---|
| `demo1_oscillator.py` | Damped oscillator | `dx/dζ`, `dx/dω` | Closed form, complex-step derivative |
| `demo2_projectile_drag.py` | Projectile, quadratic drag | `dy/dc`, `dy/dθ` | FD sweep on same RK4 map; no-drag analytic anchor |
| `demo3_lorenz_chaos.py` | Lorenz, on-attractor seed | Tangent growth vs horizon | Variational eq. (see caveat); FD sweep |
| `demo4_sir_epidemic.py` | SIR epidemic | Peak `I`, final size vs `β,γ` | Implicit differentiation of final-size relation |
| `demo5_neural_ode_fit.py` | Pendulum parameter ID (differentiable physics) | `dθ(t_i)/dg` Jacobian | Known true `g=9.81`; FD-Jacobian baseline |

## Results (from `results.json` / `output.log`, this run)

### 1. Damped oscillator (`ω=2π, ζ=0.10, T=2, dt=1e-3`)
- `dx/dζ` dual = **−3.6236585456**, error vs analytic **6.8e-11** (RK4 truncation; state error 1.5e-11).
- `dx/dω` dual = **0.0360117583**, error vs analytic **9.7e-11**.
- Central FD of the same RK4 map: best error vs dual 5.3e-10 (`h=1e-6`, for ζ), degrading to 8.2e-9 at `h=1e-8` (cancellation) and 9.2e-7 at `h=1e-4` (truncation); forward FD `h=1e-6` error 2.2e-5. Dual needs no `h`.
- Cost: dual/float = **18.3×** (ζ seeding), 10.8× (ω) CPU — dataclass overhead.

### 2. Projectile with quadratic drag (`v0=30, θ=45°, c=0.01, T=2.5, dt=1e-3`)
- State at `T`: `x=41.048, y=14.505`. `dy/dc` dual = **−579.432**, `dx/dc` = −864.683; `dy/dθ` = **41.930** per radian.
- No closed form with drag: central-FD sweep approaches the dual value then degrades — for `dy/dc`, FD error vs dual: 0.414 (`h=1e-3`), 4.1e-5 (`1e-5`), **2.5e-7 (`1e-7`, best)**, 8.6e-5 (`1e-9`, cancellation).
- No-drag anchor: dual `dy/dθ` error vs analytic **2.8e-12**.
- Cost: dual ≈ 0.274 s CPU vs central FD ≈ 0.0275 s (~10× slower) for one output derivative; dual returns `dx` and `dy` sensitivities in the same pass.

### 3. Lorenz chaos (seed on attractor after 20-unit spin-up, `dt=2e-3`)
Tangent norm `|∂x(T)/∂x(0)|` and FD relative error vs dual:

| T | \|tangent\| | growth/time | FD rel err h=1e-4 | h=1e-6 | h=1e-8 |
|---:|---:|---:|---:|---:|---:|
| 1 | 1.658 | 0.505 | 4.2e-10 | 1.4e-9 | 1.8e-7 |
| 2 | 17.83 | 1.440 | 2.1e-7 | 2.8e-9 | 9.0e-7 |
| 5 | 112.3 | 0.944 | 2.9e-8 | 5.3e-9 | 8.5e-7 |
| 10 | 8305 | 0.902 | **3.2e-2** | 3.0e-6 | 8.6e-7 |

- Growth rate ≈0.90/time at `T=10`, consistent with Lorenz's largest Lyapunov exponent. At `T=10`, FD with `h=1e-4` is **3.2% wrong** (finite perturbation leaves the linear regime); smaller `h` trades that for cancellation. Dual has no such tradeoff.
- Caveat: dual vs float variational-equation tangent agree to ~1e-14 relative — expected, since RK4 on the augmented system is algebraically the same discretisation; that is **not** independent validation.
- Cost at `T=5`: dual full tangent vector 0.259 s CPU vs central FD for **one** component 0.0217 s vs float eval 0.0112 s (dual/float 23.2×). FD for all 3 components × 3 outputs would need 6 evals and still carry `h` error.

### 4. SIR epidemic (`β=0.30, γ=0.10, R0=3, I0=0.01, T=200, dt=0.05`)
- Peak prevalence `I=0.3038` at `t≈26.7`; `d(peak)/dβ` dual = **1.204603** (at the argmax step — an approximation to the true peak derivative, labelled as such), central FD agrees to 4.4e-10. `d(peak)/dγ` = −3.626654.
- Final size `R=0.94120`; `dR/dβ` dual = 0.671941 vs analytic (implicit differentiation) 0.671925, error **1.6e-5**; `dR/dγ` error **3.3e-5**. These errors are RK4 truncation at `dt=0.05`, not AD error — FD of the same map agrees with dual to ~4e-10.
- Conservation `|S+I+R−1|` = 1.0e-15.

### 5. Pendulum identification / differentiable physics (`g_true=9.81`, fit from 7.0, 21 obs, Gauss–Newton)
- Noiseless: both dual and central-FD Jacobians recover `g` to **1.8e-15** in 5 iterations (final MSE 1.3e-31). FD is just as accurate here — the problem is smooth and `h=1e-6` is well chosen.
- Noise `σ=1e-3` (seeded): both land at `g=9.81005636` (error 5.6e-5, set by noise, not derivative method); dual stops in 7 iterations, FD takes 11 (its Jacobian noise floor keeps the step above the 1e-13 stopping threshold).
- Cost: dual fit 157 ms CPU vs FD fit 32 ms (noiseless); per Jacobian, one dual unroll 25.1 ms vs two float unrolls (central FD) 3.4 ms vs one float unroll 1.7 ms (dual/float 15.0×). **In pure Python, FD wins on speed for a single scalar parameter.** Dual's advantage appears with many outputs per seeded direction, ill-conditioned/`h`-sensitive problems (Demo 3), or compiled AD — none of which this Python demo provides.

## Bottom line
Dual seeding through RK4 gives exact discretised sensitivities with no step
size, in one pass per input direction, returning all output sensitivities at
once — verified against analytic derivatives to RK4 truncation (1e-10–1e-5
depending on `dt`), and visibly superior to FD exactly where FD has no good
`h` (chaotic horizon, Demo 3). It does **not** beat FD on speed in pure
Python (10–23× a float eval here), does not remove integrator truncation,
and for many-parameter gradients reverse-mode AD remains the right tool
(parent folder §8.2). No claim beyond standard forward-mode AD is made.
