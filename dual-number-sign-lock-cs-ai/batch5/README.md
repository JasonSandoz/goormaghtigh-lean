# Batch 5 — Dual Quaternions in Robotics / Graphics: 5 Demos & Benchmarks

**Credit: Gemini (Google) Neon High — theorem guidance** (parent folder).
Dual numbers / dual quaternions are classical (Clifford 1873, Study 1903);
nothing here is a new algorithm. This batch measures what the
`qr + eps*qd`, `eps^2 = 0` algebra actually buys in robotics/graphics
practice, against real baselines (4x4 matrices, LBS, decoupled
slerp+lerp, finite differences, analytic Jacobians), with losses stated
as plainly as wins.

**Timing methodology (read before quoting numbers).** Median **CPU**
time (`time.process_time`), methods timed interleaved round-robin.
Wall time on this shared/throttled VM was 5–10x CPU and load spikes
fabricated ratios (measured during development: a 100k-point transform
showed 89 ms wall vs ~13 ms CPU); CPU time is the honest metric here.
Caveats: `process_time` sums threads, so BLAS matrix timings include
multithreading; all code is Python/NumPy — no GPU, JAX, or PyTorch on
this machine, so **no GPU/compiled claim is made**. Absolute times will
differ elsewhere; accuracy numbers and qualitative ratios are the point.

Run: `python3 run_all.py` (writes `results.json`, raw log in
`output.log`), tests: `python3 -m unittest -v` (8 tests, all passing).
Each demo asserts its correctness checks; a failed assert fails the run.

| File | Question |
|---|---|
| `dq_lib.py` | Shared dual-quaternion library: compose, inverse, normalise, screw params, `dq_power`/ScLERP, sign-aligned blending, scalar dual numbers for AD |
| `demo1_fk_chain.py` | 6-DOF robot FK: DQ chain vs 4x4 matrices; drift over 1000 compositions |
| `demo2_skinning_dqs_vs_lbs.py` | Character skinning: DQS vs LBS candy-wrapper collapse |
| `demo3_screw_interpolation.py` | Pose interpolation: ScLERP vs decoupled slerp+lerp vs matrix lerp |
| `demo4_pointcloud_throughput.py` | Bulk point transform throughput + storage |
| `demo5_differentiable_fk_jacobian.py` | Dual-number AD *through* dual-quaternion FK: exact Jacobian, IK |
| `test_batch5.py` | 8 unit tests (round-trips, double cover, screw power, Jacobian) |

The recurring "sign lock": `q` and `-q` are the same pose, so every
blend/interpolation first locks inputs into one hemisphere. Demo 2
shows the failure mode literally — naive `0.5q + 0.5(-q)` has norm
**0.0**; sign-aligned, the blend reproduces `q` with error **0.00e+00**.

## Demo 1 — Forward kinematics chain

2000 random 6-DOF configurations, DQ vs matrix FK: max end-effector
position error **5.55e-16**, max rotation-entry error **1.11e-15**
(machine precision; same math, two representations).

- FK CPU time/eval: DQ **304.0 µs** vs matrix **190.3 µs** — DQ is
  **1.6x slower** in NumPy (several small array ops vs optimised 4x4
  matmul). Representation win only: **8 floats/pose** vs 16 (4x4) / 12 (3x4).
- Drift after 1000 random small-motion compositions,
  `||R^T R - I||_F`: DQ raw **2.36e-16**, DQ renormalised/50
  **1.11e-16**, matrix raw **5.53e-15**, matrix SVD-reorthonormalised/50
  **1.52e-15**. DQ drifts ~23x less raw (fewer numbers, unit-norm
  constraint is one scalar condition).
- Renormalise cost: DQ **14.16 µs** vs matrix SVD **13.69 µs** —
  a wash in NumPy (call overhead swamps the flop difference; in compiled
  code DQ renormalisation is ~a dozen flops vs an iterative SVD, but
  that is not what was measured here).

## Demo 2 — Skinning: DQS vs LBS (candy-wrapper)

50/50 two-bone blend, twist about the bone axis. Cross-section radius
ratio `r/r0` (area ratio = its square); LBS matches `cos(phi/2)`
analytically (asserted), DQS is exactly rigid:

| twist | LBS r/r0 | LBS area | DQS r/r0 | DQS area |
|---:|---:|---:|---:|---:|
| 0° | 1.0000 | 1.0000 | 1.0000 | 1.0000 |
| 30° | 0.9659 | 0.9330 | 1.0000 | 1.0000 |
| 60° | 0.8660 | 0.7500 | 1.0000 | 1.0000 |
| 90° | 0.7071 | 0.5000 | 1.0000 | 1.0000 |
| 120° | 0.5000 | 0.2500 | 1.0000 | 1.0000 |
| 150° | 0.2588 | 0.0670 | 1.0000 | 1.0000 |
| 180° | **0.0000** | **0.0000** | 1.0000 | 1.0000 |

20k-vertex mesh, 150° twist: mid-blend radius ratio LBS **0.2649** vs
DQS **1.0000**; CPU time LBS **3.11 ms** vs DQS **5.32 ms** (NumPy,
vectorised; DQS **1.7x slower**). This is the real graphics trade:
DQS preserves volume/rigidity (why film/game pipelines use it for
characters) at more arithmetic per vertex, plus sign alignment and
known bulging artifacts at translating joints. It is not a speedup.

## Demo 3 — Pose interpolation

Keyframes: identity → axis (1,2,3), 2.4 rad, t=(0.8,-0.5,0.6); 101 samples.

| method | max orth. err | max \|det-1\| | origin path len | step-angle CV | max dev. from ScLERP path |
|---|---:|---:|---:|---:|---:|
| ScLERP (DQ) | 1.10e-15 | 6.66e-16 | 1.3970 | 2.84e-13 | 0 |
| decoupled slerp+lerp | 1.42e-15 | 8.88e-16 | 1.1180 | 4.49e-13 | 0.3534 |
| matrix lerp | **1.23e+00** | **8.69e-01** | 1.1180 | 3.01e-01 | 0.3534 |

ScLERP pitch is constant: mean **0.178174 m/rad**, std **8.90e-14**;
step-angle std **6.01e-15 rad** — a true constant screw motion.
Decoupled slerp+lerp is also exactly rigid and takes a *shorter* origin
path (1.1180 vs 1.3970) — often what animators want. ScLERP's claim is
geometric fidelity (fixed screw axis/pitch, e.g. robot trajectories,
hand-eye calibration), not visual superiority. Matrix lerp is simply
not rigid in between (det off by 0.87), the interpolation analogue of
the LBS collapse.

## Demo 4 — Point-cloud throughput

One rigid transform, N points, median CPU ms:

| N | Python-loop DQ | NumPy DQ | NumPy matrix | float32 matrix | max err DQ | max err f32 |
|---:|---:|---:|---:|---:|---:|---:|
| 1,000 | 2.66 | 0.186 | 0.039 | 0.056 | 8.88e-16 | 3.19e-07 |
| 10,000 | 27.15 | 0.496 | 0.245 | 0.321 | 8.88e-16 | 5.39e-07 |
| 100,000 | capped | 10.434 | 8.012 | 9.899 | 1.78e-15 | 7.11e-07 |
| 1,000,000 | capped | 93.786 | 36.679 | 49.526 | 1.78e-15 | 6.55e-07 |

Batched BLAS matrix wins bulk transform (DQ **2.6x slower** at 1M);
the Python loop is ~100x worse than vectorised anything (capped above
10k). float32 here includes the `astype` conversion inside the timing,
so it does **not** represent GPU-resident float32 — only its accuracy
cost (~7e-07) is meaningful. DQ's case is storage (**32 B/pose** f32
vs 48 B for 3x4, 64 B for 4x4; 10k bone poses = 320 KB vs 480/640 KB)
and per-vertex blending/interpolation (demos 2–3), not bulk rigid
transform of a whole cloud.

## Demo 5 — Differentiable FK: dual numbers through dual quaternions

Two nilpotents composed: scalar dual numbers `a + b*delta`
(`delta^2 = 0`, forward-mode AD) as the components of a dual quaternion
(`eps^2 = 0`, translation). Seeding each joint angle gives one exact
Jacobian column per seeded pass — the differentiable-simulator /
learned-IK pattern.

- Jacobian max error, dual vs analytic geometric Jacobian: **2.22e-16**
  (exact). Central FD sweep: h=1e-2 → 1.22e-05, 1e-4 → 1.22e-09,
  1e-6 → **1.88e-10** (best), 1e-8 → 1.67e-08, 1e-10 → 1.81e-06 —
  the usual FD error floor and cancellation rise; dual has no step size.
- Target-reaching loss gradient error dual vs analytic: **4.16e-17**.
- IK with the dual Jacobian (damped least squares): **6 iterations**,
  final `|p - target|` = **2.80e-11 m**.
- Jacobian CPU time: dual **3169 µs** (6 seeded passes) vs central FD
  **3676 µs** (12 FK evals) vs analytic geometric **610 µs**. Analytic
  wins **5.2x** over dual when you can derive it; dual wins on
  generality (any differentiable chain, no hand-derived Jacobian) and
  exactness vs FD. Pure-Python `DualScalar` objects are the bottleneck;
  compiled AD would change the constants, not the ordering vs analytic.

## Bottom line

Dual quaternions buy **structure**: exactly-rigid blending (demo 2:
radius 1.0000 where LBS collapses to 0), constant-screw interpolation
(demo 3: pitch std 8.9e-14), compact poses (8 floats, demo 1/4), low
drift, and — composed with scalar dual numbers — exact Jacobians
through kinematics (demo 5: 2.2e-16 vs FD's 1.9e-10 floor). They do
**not** buy raw throughput in Python/NumPy: FK 1.6x slower than
matrices, DQS 1.7x slower than LBS, bulk transform 2.6x slower than
BLAS, Jacobian 5.2x slower than analytic. Anyone claiming a general
speedup from dual quaternions in this setting is selling something;
the wins are rigidity, interpolation quality, and exactness.
