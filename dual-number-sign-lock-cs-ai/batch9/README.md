# Batch 9 — Dual numbers for geometry / CAD / implicit surfaces

**Credit: Gemini (Google) Neon High — theorem guidance.**
Dual numbers are classical (Clifford, 1873); forward-mode AD is established
(Griewank & Walther). Nothing here is a new algorithm — these are five
measured demos of where exact dual derivatives help in geometry code and
where they do not. Companion to `../README.md` (AD/ML, pruning, robotics);
this batch covers implicit surfaces and CAD.

## Run

```bash
python3 run_all.py            # all 5 demos -> output.log + results.json
python3 -m unittest -v        # 9 tests, all passing at last run
python3 demo1_implicit_normals.py   # any demo also runs standalone
```

Pure Python 3 + NumPy. Deterministic seeds (seed=9): **all accuracy and
evaluation-count numbers below reproduced identically across 4 runs.**
**Timings did not**: on this throttled/shared VM (real time ≈ 4–6× user
time) median wall times swung by up to ~10× between runs and dual/FD time
ratios flipped sign (e.g. Demo 1 gyroid ratio 0.49×–4.30× across runs;
Demo 5 ratio 3.8×–20×). Timings quoted are from the final run
(`output.log`) and are **not decision-grade**; the reliable claims are
accuracy and evaluation counts. No compiled-AD (JAX/PyTorch) comparison
is claimed.

`dual_geom.py` provides scalar `Dual`, scalar `HyperDual`, NumPy-vectorised
`VD`, and batched value+gradient+Hessian `Dual2`, with generic
`dsqrt/dsin/dcos/dexp/dabs` so one implicit/CAD formula runs unchanged on
floats, arrays, and every dual flavour.

## Demo 1 — Implicit-surface normals (`demo1_implicit_normals.py`)

N=20,000 points/surface; truth = closed-form gradients. Dual gradient =
3 seeded vectorised passes; FD = central differences, 6 evals.

| surface | dual max grad err | FD best (h=1e-5) | FD h=1e-7 |
|---|---:|---:|---:|
| torus | 2.2e-16 | 9.9e-11 | 2.1e-09 |
| gyroid | 0.0 (bitwise; same ops as analytic) | 4.6e-11 | 3.7e-09 |

FD error falls then rises as h shrinks (cancellation floor); dual has no
h. Caveat: gyroid FD *normal-angle* error at h=1e-3 was only 2.3e-12 rad
despite grad err 2.4e-07 — the truncation error is nearly parallel to the
gradient there, so direction is forgiving even when magnitude is not.
Final-run time: torus dual 10.8 ms vs FD 6.0 ms; gyroid 87.9 vs 20.4 ms
(ratios unstable across runs, see above).

## Demo 2 — Ray vs implicit torus, dual-seeded Newton (`demo2_ray_implicit_newton.py`)

Seed ray parameter t as a dual: one eval of f(o+td) gives f and df/dt.
1,024 rays, step tol 1e-13, truth = closed-form first intersection.

| method | success | mean iters | mean evals | max t err |
|---|---:|---:|---:|---:|
| Newton, dual df/dt | 1.000 | 6.00 | **6.00** | 4.4e-16 |
| Newton, FD df/dt | 1.000 | 6.00 | 18.00 | 4.4e-16 |
| sphere tracing (exact SDF) | 1.000 | 7.90 | 7.90 | 1.0e-10 |

Dual Newton wins evaluation count (3× fewer than FD Newton) and precision.
Honest limits: Newton needs a decent t0 (here 1.0, before the surface) and
can overshoot in general; sphere tracing cannot overshoot. Scalar-Python
wall-time ordering flipped between runs (final: dual 225 ms, FD 296 ms,
sphere tracing 111 ms per batch) — float evals are cheap, Dual objects
are not, so eval count ≠ wall time in Python.

## Demo 3 — Bézier CAD: tangent/curvature, patch normal (`demo3_bezier_cad.py`)

One hyper-dual curve eval returns r, r′, r″ → exact curvature
κ=|r′×r″|/|r′|³. Two dual patch evals (seed u, then v) → exact partials
and normal. Truth = Bernstein derivative control nets.

| quantity | dual/hyper-dual err | FD err |
|---|---:|---:|
| curve tangent (1,001 pts) | 4.0e-15 | 4.1e-10 |
| curve curvature | 6.7e-16 | 7.1e-09 |
| patch partials (1,024 pts) | 3.1e-15 | 8.9e-10 |
| patch normal angle | 5.1e-16 rad | 7.7e-11 rad |

Arc length by trapezoid on exact dual speed: 5.719973.
Caveat: FD curvature looks unusually good because central second
differences of a *cubic* are truncation-exact (r⁗=0); only roundoff
remains. On non-polynomial curves FD curvature degrades like Demo 5.
Dual was slower in scalar Python (final run: curve 685 vs 493 ms;
patch 2,601 vs 417 ms).

## Demo 4 — CSG smooth-min + design sensitivity (`demo4_csg_sensitivity.py`)

Two spheres, polynomial smooth-min blend. Seeding the *design parameter*
r₁ (sphere-1 radius) instead of a coordinate gives df/dr₁, and the
implicit function theorem gives surface normal velocity
vₙ = −(df/dr₁)/|∇f|. N=19,938 points.

- Gradient dual-vs-FD max discrepancy: 4.2e-10 (smooth region, 97.5% of
  points), 3.1e-09 near the clamp kink. Smooth-min is C¹, so FD is fine
  here — the dual win is parameter seeding, not kink handling.
- df/dr₁ dual-vs-FD max diff 2.6e-10; df/dr₁ ∈ [−1, 0] exactly as theory
  predicts (df/dr₁ = −h, h the blend weight).
- First-order surface tracking (72 surface points), mean |f| at the
  predicted point vs leaving the point unmoved after r₁ += δ:
  δ=0.01: 1.5e-05 vs 5.5e-03 (~360× better);
  δ=0.05: 3.9e-04 vs 2.8e-02 (~71×);
  δ=0.15: 3.6e-03 vs 8.6e-02 (~24×).
  Residual grows ~δ², as first-order prediction must.
- Final-run gradient time: dual 9.0 ms vs FD 3.1 ms (dual slower;
  one earlier run measured 83.8 ms — timing noise, see header).

## Demo 5 — Implicit curvature from dual gradient+Hessian (`demo5_implicit_curvature.py`)

`Dual2` propagates value+gradient+Hessian in one batched pass; principal
curvatures are tangent-plane eigenvalues of P·Hess(f)·P/|∇f|
(sign convention: sphere gives κ₁=κ₂=+1/R). N=5,000 torus surface points,
truth = analytic κ_tube=1/r, κ_ring=cos φ/(R+r cos φ).

| method | max κ err | max Gaussian-curv err |
|---|---:|---:|
| dual2 (1 pass) | **4.4e-15** | 5.3e-15 |
| FD Hessian h=1e-2 | 2.6e-04 | 6.1e-04 |
| FD Hessian h=1e-3 | 2.6e-06 | 6.1e-06 |
| FD Hessian h=1e-4 (best) | 5.9e-08 | 1.4e-07 |
| FD Hessian h=1e-5 | 5.3e-06 | 1.2e-05 |

This is FD's worst case: second differences amplify roundoff like ε/h²,
so error bottoms out near h=1e-4 and rises again — no step size gets
near dual accuracy (~10⁷× gap). Cost: dual2 was slower in NumPy
(final run 5.4 ms vs FD 1.4 ms for 19 evals/point, eigvalsh excluded
from both; ratio 3.8×–20× across runs) because (N,3,3) Hessian arrays
allocate heavily. Accuracy win, throughput loss, in this implementation.

## Bottom line

Across geometry/CAD/implicit work the pattern matches the parent folder:
dual numbers buy **exactness** (gradients, curvature, sensitivities with
no step-size tuning and no cancellation floor) and **evaluation economy**
(1 dual eval per Newton step, 1 pass for grad+Hessian, parameter seeding
for CAD sensitivity). They do **not** reliably buy wall time in
Python/NumPy against a handful of float evaluations, and FD is genuinely
fine where the field is C¹ and only first derivatives at modest accuracy
are needed (Demo 4), or where the geometry is low-degree polynomial
(Demo 3 curvature). Anyone claiming a general speedup is selling
something; the wins are accuracy, structure, and sensitivity seeding.
