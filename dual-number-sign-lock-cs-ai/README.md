# Dual-Number Sign Lock — What It Can Teach Computer Science and AI

**Credit: Gemini (Google) Neon High — theorem guidance.**

This folder is a companion to `../dual-number-sign-lock/`, where the
Dual-Number Sign Lock for Goormaghtigh H2 Zone 5 is stated and its algebraic
core is proved in Lean 4 (`h2_dual_number_sign_lock.lean`, check5: 0 errors,
0 `sorryAx`, standard axioms only). This README discusses, honestly, what
that proof pattern can and cannot offer computer science and AI.

**Honesty labels.** Dual numbers themselves are classical (Clifford, 1873)
and are already used in computing, notably for automatic differentiation.
The sign lock is an apparently novel *combination/application* in the H2
Pell-orbit context, not a new fundamental theorem and not a new CS
algorithm. Sections below separate (a) established CS uses of the underlying
algebra, (b) the transferable proof pattern, and (c) speculative
applications that would need their own validation.

## 1. The proof in one paragraph

On the Pell orbit $2y^t + X\sqrt{y-1} = \alpha_0\varepsilon_+^k$ with
$N(\alpha_0)=3y+1$, $N(\varepsilon_+)=+1$, $\alpha_0=u_0+v_0\sqrt{y-1}$,
$\varepsilon_+=T+W\sqrt{y-1}$, positivity forces $u_0>0$. Reducing modulo
$y-1$ kills the radical square:

```math
\mathbb Z[\sqrt{y-1}]/(y-1)\cong(\mathbb Z/(y-1))[\delta]/(\delta^2),\qquad
U_k\equiv u_0T^k\pmod{y-1},\qquad u_0T^k\equiv2\pmod{y-1}
```

At every odd prime $q\mid y-1$ this becomes a pure sign condition
$\sigma_q\tau_q^{\,k}=1$ with $\sigma_q,\tau_q\in\{\pm1\}$, which kills
whole Pell classes or locks the parity of $k$ — for every $t$ at once,
without computing the orbit. On square bases $y=z^2$ a Nagell bound turns
the congruence into exact equality, leaving only the principal class.

Three moves do the work: **(i)** quotient by an ideal that annihilates the
hard part ($\delta^2=0$), **(ii)** read off a cheap necessary condition in
the quotient (a sign/parity constraint), **(iii)** use it to prune an
infinite search space before doing any expensive exact work. Each move has
a direct CS analogue.

## 2. Established: dual numbers in computing

A dual number $a+b\varepsilon$ with $\varepsilon^2=0$ carries a value and
its derivative in one object: $f(a+b\varepsilon)=f(a)+b f'(a)\varepsilon$
for analytic $f$. This is **forward-mode automatic differentiation (AD)**:
exact derivatives (no finite-difference truncation error), computed by
overloading arithmetic, at a small constant-factor cost per seeded input
direction. It is used in:

- **Machine learning / differentiable programming** — exact Jacobian–vector
  products, sensitivity analysis, and gradient checks; hyper-dual numbers
  ($\varepsilon_1^2=\varepsilon_2^2=0$, $\varepsilon_1\varepsilon_2\ne0$)
  give exact second derivatives and Hessians.
- **Scientific computing** — parameter sensitivities in simulation,
  optimisation, and uncertainty propagation, where finite differences are
  noisy and symbolic differentiation is unwieldy.
- **Robotics and geometry** — dual quaternions encode rotation plus
  translation (screw motion) in one algebra, used in kinematics and
  computer graphics.

The sign lock uses the same nilpotency, $\delta^2=0$, for the opposite
purpose: AD keeps the first-order term to *extract* information; the sign
lock kills the second-order term to *discard* information until only a
decidable sign condition remains. Same algebra, dual uses — which is itself
a useful lesson: a truncation that is exact for one question (derivative)
can be a sound over-approximation for another (existence of solutions).

## 3. The transferable pattern: quotient, constrain, prune

### 3.1 Abstract interpretation and program verification

Quotienting $\mathbb Z[\sqrt{y-1}]$ by $(y-1)$ is exactly an **abstract
domain** in the sense of abstract interpretation: map a concrete state
space to a smaller one that preserves the property of interest soundly
(if the abstract condition fails, no concrete solution exists). Sign and
parity domains are textbook examples; here the domain is a finite ring
$(\mathbb Z/(y-1))[\delta]/(\delta^2)$ and the abstract transfer function
is multiplication by $T$. The proof is a worked, machine-checked example
of designing a *custom* abstract domain for a problem where generic
domains (intervals, signs of variables) are too weak — the domain is
chosen so the dynamics become trivial ($U_k\equiv u_0T^k$) while the target
condition ($U_k\equiv2$) stays visible. That design step is the hard,
creative part of applying abstract interpretation to real code, and this
is a compact case study of it.

### 3.2 Search pruning, SAT/CSP, and constraint propagation

The output $\sigma_q\tau_q^{\,k}=1$ for all $q\mid y-1$ is a set of
Boolean constraints on one bit (the parity of $k$) plus class-elimination
rules. In solver terms: a cheap **necessary condition** computed once,
reused for all $t$, that either closes a branch or halves the search
space. This is the same role played by watched literals, parity/XOR
reasoning in SAT solvers, and invariant-based pruning in exact-cover and
Diophantine search (e.g. modular sieves in computational number theory).
The general lesson for AI search — planning, combinatorial optimisation,
program synthesis — is to look for a quotient of the state space where
the transition function collapses (here, to multiplication by a sign)
so that reachability becomes a finite check instead of a search.

### 3.3 Verified pruning certificates

Because the algebraic core is proved in Lean with standard axioms only,
the pruning rule comes with a **machine-checkable certificate**: a solver
that discards Pell classes by the sign lock can cite a kernel-checked
theorem rather than trusting the heuristic. This pattern — fast heuristic
search outside, small verified kernel inside — is how verified SAT
solvers, proof-producing SMT solvers, and certified compilers are built,
and it is increasingly relevant to AI systems that generate candidate
proofs or programs: generation can be untrusted if checking is cheap and
sound. The boundary is also instructive and is stated in the Lean file:
Pell-class decomposition and the Nagell minimal representative remain
hypotheses, so the certificate covers the algebraic core, not yet the
whole pipeline. Knowing exactly where the verified boundary sits is part
of the engineering discipline.

### 3.4 Symmetry and sign structure in ML

The positivity lock ($u_0>0$ because both embeddings share a sign) is a
reminder that **sign/branch structure** is information: in ML, sign
patterns of activations, permutation/sign symmetries of weights, and
orientation (chirality) constraints all quotient the hypothesis space.
Methods that respect the symmetry (equivariant architectures, canonical
forms, sign-invariant losses) search a smaller space with fewer spurious
minima — the same reason the sign lock can forbid negating $\alpha_0$
outright instead of testing both signs forever.

## 4. Speculative directions (not established)

- **Learned abstract domains.** Could a model propose quotient maps /
  invariants for a search problem, with a Lean-style checker validating
  soundness before the pruner is trusted? The sign lock is the kind of
  human-found example such a system would need to rediscover; no current
  system does this reliably.
- **Nilpotent features.** Dual-number-style features ($a+b\varepsilon$)
  as a representation for local sensitivity in learned simulators is
  plausible but unproven beyond standard AD.
- **Certificate-guided generation.** Using verified necessary conditions
  as *constraints during* LLM proof/program generation, rather than only
  as post-hoc checks, is an active research idea; the sign lock shows the
  shape of condition that would help, not evidence that it works.

None of these should be read as claims. They are directions the proof
pattern suggests, each needing its own experiments.

## 5. What this proof does not do for CS/AI

- It does not speed up AD, training, or inference; dual numbers already
  do that, classically.
- It is not a general-purpose solver improvement; the quotient was
  tailored to this Pell orbit.
- The $[62,600]$ base computation that the sign lock feeds is not yet
  formalised, and Zone 5 / R1.H2 remains open. The CS value is in the
  verified pattern, not in a finished product.

## 6. Summary

```math
\text{quotient by }(y-1)\ \Rightarrow\ \delta^2=0\ \Rightarrow\
\sigma_q\tau_q^{\,k}=1\ \Rightarrow\ \text{classes killed / parity locked}
```

For CS and AI, the Dual-Number Sign Lock is best read as a small,
fully verified instance of a big idea: **find a quotient of your problem
where the dynamics collapse to something decidable, extract a necessary
condition there, prune with it, and certify the pruning rule in a proof
assistant.** Automatic differentiation uses the same nilpotent algebra to
compute exact derivatives; abstract interpretation, SAT/CSP pruning, and
proof-producing solvers use the same quotient-constrain-prune pattern at
scale. The contribution here is a clean, machine-checked example tying
those threads together — with its limits stated as plainly as its uses.

## References

- Clifford, W. K. (1873). Preliminary sketch of biquaternions. (Dual numbers.)
- Griewank, A. & Walther, A. *Evaluating Derivatives* (SIAM, 2008). (AD, incl. dual numbers.)
- Cousot, P. & Cousot, R. (1977). Abstract interpretation. *POPL*.
- Choi, S. (2022). The order of the fundamental solution of
  $X^2-DY^2=1$ in $\mathbb Z[\sqrt D]/\langle D\rangle$. *Integers* 22.
- Companion folder: `../dual-number-sign-lock/` (statement, novelty audit,
  Lean proof `h2_dual_number_sign_lock.lean`, check5 log).

## 7. Runnable code demos (verified)

Actual CS/AI use-case code in this folder — pure Python 3, no dependencies:

| File | Use case | Checked against |
|---|---|---|
| `dual_numbers.py` | `Dual` (forward-mode AD), `HyperDual` (exact Hessians), `DualQuaternion` (screw motion) | — |
| `demo_ad_ml.py` | Exact derivative vs finite differences; exact gradient of a neural-net loss; hyper-dual second derivative + Hessian | Closed-form analytic values (AD error ~1e-15; finite differences ~1e-8–1e-10) |
| `demo_pruning.py` | Quotient–constrain–prune: sign-lock parity pruning (killed/locked/open classes), search-space reduction, pruning-certificate producer/checker with tamper rejection | Recomputation by the independent checker; synthetic classes labelled as such |
| `demo_robotics.py` | Dual-quaternion rigid transform + composition of two screws | Independent Rodrigues rotation-matrix computation |
| `test_demos.py` | 9 unit tests over all of the above | `python3 -m unittest -v` |
| `run_all.py` | Runs every demo | — |

Run them:

```bash
python3 run_all.py
python3 -m unittest -v
```

Verified output is in `demo_output.log` (all demos passed, 9 tests OK).
These demos demonstrate the *established* uses in §2–§3; they do not
validate the speculative directions in §4, and the pruning demo uses
synthetic sign classes to illustrate the pattern, not the actual H2
Pell classes.

## 8. Real performance benchmarks (`benchmark.py`)

Median wall times on this VM (throttled CPU — ratios and accuracy are
the point, not absolutes), accuracy against analytic truth. Full data:
`benchmark_results.json`, raw log `benchmark_output.log`. Reproduce:
`python3 benchmark.py` (~25 s). Baselines are real: forward/central
finite differences, complex-step, hand-coded reverse-mode (analytic)
gradient, NumPy matrix batching. No JAX/PyTorch on this machine, so no
compiled-AD comparison is claimed.

### 8.1 Accuracy: dual is exact, FD has an error floor

Derivative of $\sin(e^x)+x^3-2x$ at $x=0.7$, step-size sweep
$h=10^{-1}\dots10^{-12}$:

| method | best error over sweep | error at $h=10^{-12}$ | time/derivative |
|---|---:|---:|---:|
| dual (Python) | 0.0e+00 (exact, no $h$) | — | 7.8 µs |
| forward FD | 7.8e-09 | 2.3e-04 | 0.6 µs |
| central FD | 3.3e-11 | 1.2e-05 | 0.6 µs |
| complex-step | 0.0e+00 | 0.0e+00 | — |

FD error first falls with $h$, then *rises* (catastrophic cancellation):
there is no step size that makes it exact. Dual and complex-step have no
truncation error; dual additionally needs no complex-compatible code.
Cost: pure-Python dual objects are ~13x slower per scalar derivative
than float FD — implementation overhead, not algorithm.

### 8.2 Gradient scaling: reverse mode wins for many inputs

Rosenbrock gradient, max abs error vs analytic, median time:

| $n$ | dual Python (fwd) | dual NumPy-vectorised | forward FD (NumPy) | analytic reverse (NumPy) |
|---:|---:|---:|---:|---:|
| 2 | 33.0 µs (err 0e+00) | 21.9 µs (err 0e+00) | 36.4 µs (err 1e-04) | 16.6 µs (err 0e+00) |
| 8 | 748.9 µs (err 3e-14) | 144.8 µs (err 3e-14) | 106.0 µs (err 9e-04) | 14.3 µs (err 0e+00) |
| 32 | 12.65 ms (err 2e-13) | 627.1 µs (err 2e-13) | 395.4 µs (err 3e-03) | 14.2 µs (err 0e+00) |
| 128 | 210.08 ms (err 9e-13) | 2.77 ms (err 9e-13) | 1.68 ms (err 3e-03) | 14.7 µs (err 0e+00) |
| 512 | 3.42 s (err 4e-12) | 15.72 ms (err 4e-12) | 7.98 ms (err 9e-03) | 17.8 µs (err 0e+00) |

Forward mode costs one seeded pass per input, so dual gradient time
grows ~$n^2$ here (function is $O(n)$); reverse mode is one pass
regardless of $n$ and wins by orders of magnitude at $n=512$
(17.8 µs vs
15.72 ms vectorised dual,
3.42 s Python dual).
FD is ~2x faster than vectorised dual but its error is
~9e-03 vs dual's
~4e-12 (roundoff only).
**Verdict: for training ML models (many parameters, one loss), dual /
forward mode is the wrong tool — that is why frameworks use reverse
mode. Dual wins on accuracy, not gradient speed.**

### 8.3 Where forward mode does win: Jacobian-vector products

One directional derivative $\nabla f\cdot v$ (Rosenbrock, vectorised
dual arithmetic), exact in one pass at ~1.5x one function evaluation,
independent of $n$ in pass count:

| $n$ | function eval | dual JVP (err) | central FD JVP (err) |
|---:|---:|---:|---:|
| 128 | 11.5 µs | 16.6 µs (7e-13) | 27.0 µs (9e-06) |
| 512 | 13.9 µs | 20.5 µs (1e-13) | 33.9 µs (2e-06) |
| 4096 | 24.2 µs | 37.7 µs (2e-12) | 60.6 µs (2e-05) |

Dual JVP is ~1.6x faster than central FD here *and* ~10^7x more
accurate. This is the real niche: sensitivities / JVPs with few input
directions, many outputs, or code that cannot be complex-stepped.

### 8.4 Hessian, rigid transforms, pruning

- **Hessian** ($n=8$ Rosenbrock): hyper-dual err
  2e-13 in 15.60 ms vs FD Hessian err
  8e-06 in 3.03 ms — ~10^7x more accurate, ~5x slower
  in Python.
- **Rigid transforms**: dual-quaternion Python loop
  261.18 ms for 10000 points vs NumPy matrix batch
  137.5 µs (~1899x slower; agreement
  1e-15). Screw composition chain of 1000:
  13.26 ms vs 1.84 ms matrix. Dual quaternions win on
  representation (one algebra, no gimbal issues, smooth blending), not
  on Python throughput vs batched BLAS.
- **Quotient-prune** (sign-lock shape, toy Pell-orbit scan, $K=4000$):
  exact scan 64.84 ms vs parity-pruned 41.91 ms
  (1.55x) with identical output asserted.
  Only the exact test is pruned (half the candidates; killed classes:
  all), recurrence stepping is shared — in a real solver where the exact
  check dominates, the saving approaches the pruned fraction.

**Bottom line.** Dual numbers buy *exactness* (derivatives, Hessians,
JVPs with no step-size tuning and no cancellation floor) and, in the
sign-lock pattern, *sound pruning*. They do not beat reverse-mode AD
for many-parameter gradients or batched matrices for transforms in
Python. Anyone claiming a general speedup from dual numbers is selling
something; the wins are accuracy and structure.

## 9. The 50-benchmark synthesis (batches 1–10, 2026-12-17)

**Credit: Gemini (Google) Neon High — theorem guidance** for the
Dual-Number Sign Lock that motivated this folder. The 50 demos below
(5 per batch, `batch1/` … `batch10/`, each with its own README/RESULTS,
`results.json`, log, `run_all.py`, and tests where present) test the
underlying algebra and the quotient–constrain–prune pattern against
real baselines: forward/central finite differences (FD) with step-size
sweeps, complex-step, hand-coded analytic/reverse-mode derivatives,
BFGS, batched NumPy/BLAS matrices, bump-and-revalue, sphere tracing,
bisection, and brute-force exact search. Every number quoted here is
taken from those batch records; nothing is extrapolated beyond them.

| Batch | Domain | The 5 demos |
|---|---|---|
| 1 | AD accuracy/speed variants | scalar h-sweep (incl. sin 50x, steep softplus); many-output JVP; Rosenbrock gradient scaling n=2…512; hyper-dual Hessian h-sweep; MLP gradient check with injected backprop bug + training cost |
| 2 | JVP / sensitivity | Lorenz chaotic-ODE sensitivity; NN Jacobian + HVP; implicit-layer (equilibrium) sensitivity; Gauss–Newton least squares; transformer attention JVP |
| 3 | Hessian / second order | Hessian accuracy & scaling; Newton vs GD-BB vs BFGS; HVP sharpness + Hutchinson trace; Laplace uncertainty; Hessian-saliency pruning |
| 4 | ML gradients & optimisation | GD exact vs FD (incl. 1e8 loss offset); MLP training with no adjoint code; hyper-dual Newton; Hessian-vector products; hypergradients through unrolled GD |
| 5 | Dual quaternions, robotics/graphics | FK chain; DQS vs LBS skinning (candy-wrapper); screw interpolation; point-cloud throughput; differentiable FK Jacobian (dual through dual quaternion) |
| 6 | Sign-lock quotient–prune | Pell-orbit sign-lock prune; abstract interpretation; XOR/parity SAT propagation; modular repunit sieve; state-abstraction planning |
| 7 | Physics / ODE sensitivity | damped oscillator; projectile with drag; Lorenz chaos horizon; SIR epidemic; pendulum identification (differentiable physics) |
| 8 | Finance Greeks & risk | Black–Scholes Greeks; delta hedging; bond/rates risk (DV01, convexity); Monte Carlo pathwise Greeks; implied vol + Taylor P&L explain |
| 9 | Geometry / CAD / implicit | implicit-surface normals; ray–torus dual Newton; Bézier tangent/curvature/patch; CSG smooth-min sensitivity; implicit curvature |
| 10 | Root-finding / Newton / intervals | scalar Newton; multivariate Newton; interval Newton (certified completeness); differentiable root (implicit vs unrolled vs FD); Halley via hyper-duals |

### 9.1 Advanced scientific understanding: one algebra, four readings

The 50 results cohere because `a + bε, ε² = 0` is not a trick but a
quotient ring, and each domain reads the same quotient differently.

**(a) Tangent bundle / 1-jet.** `ℝ[ε]/(ε²)` is the ring of functions on
a first-order infinitesimal neighbourhood; evaluating `f` there is
exactly the tangent map `Tf`. That is why dual error is *roundoff
only* (0 to ~1e-16 in batch 1; JVP relative error 1e-15…1e-17 in
batch 2) while every FD variant has a U-shaped error curve —
truncation falling with `h`, then catastrophic cancellation rising
(forward FD best 7.8e-09, error 2.3e-04 at `h=1e-12`; high-frequency
sin 50x: best 3.3e-06). There is no good `h` to find; the dual
computation never forms a difference quotient, so the cancellation
term does not exist. Complex-step shares the exactness but needs
complex-compatible code and gives no second derivative; dual seeding
needs neither.

**(b) Complexity is directional, not universal.** Forward mode costs
one seeded pass per *input* direction and returns all outputs;
reverse mode costs one adjoint pass per *output*. The benchmarks are
this theorem made visible: a JVP is ~1.4–4x one primal evaluation
independent of `n` in pass count and ~1.6x faster than central FD at
~1e7x the accuracy (§8.3), while a full Rosenbrock gradient at
`n=512` costs 15.72 ms vectorised-dual / 3.42 s pure-Python dual
against 17.8 µs analytic reverse (§8.2). Dual numbers do not make
differentiation cheaper in general; they make the *few-inputs /
many-outputs* corner exact and cheap, and the many-inputs corner
(the ML-training corner) is precisely where they lose. Any claim
that ignores which corner you are in is wrong in one direction or
the other.

**(c) Hyper-duals are 2-jets, and second derivatives are where FD
dies first.** With `ε₁²=ε₂²=0, ε₁ε₂≠0`, the `ε₁ε₂` coefficient is an
exact mixed partial. FD Hessians pay the cancellation penalty
squared: Rosenbrock `n=8` hyper-dual max error 2.3e-13 vs FD 8e-06
(§8.4), U-shaped in `h` up to error 12.2 at `h=1e-7` (batch 3);
bond convexity bump error floors at 2.6e-04 (batch 8); implicit
curvature FD bottoms near `h=1e-4` and rises again (batch 9). The
best cost/accuracy point found anywhere in the 50 is the *one-pass
quadratic form* — `vᵀHv`, curvature, Hutchinson trace, saliency —
exact second-order information without the `O(n²)` passes a full
Hessian needs (batch 3). Full Hessians are exact but `O(n²)`-pass;
HVPs are the scalable form.

**(d) The sign lock is the same quotient read as abstract
interpretation.** AD keeps the `ε` coefficient to *extract* a
derivative; the sign lock quotients `ℤ[√(y−1)]` by `(y−1)` so
`δ²=0` and *discards* everything except a decidable sign condition
`σ_q τ_q^k = 1`. Batch 6 shows both the power and the exact
boundary of that reading: quotient–prune removed 91.67% (Pell-orbit
shape) and 93.77% (repunit sieve) of exact checks and cut search
nodes 2.75x–27.7x, yet wall time improved only when the quotient
check was genuinely cheaper than the exact check — a modular
recurrence, a saturating modulus, and a naively implemented sieve
each *lost* to the baseline despite pruning more. Soundness
(prune only what the necessary condition forbids) is free and
certifiable; speed is an implementation inequality, not a theorem.

Two further structural readings recur. **Dual quaternions** are
`SE(3)` as one algebra (8 floats/pose vs 16 for a 4x4 matrix):
exactly-rigid skinning where LBS collapses radius 1.0000 → 0,
constant-screw interpolation with pitch std 8.9e-14, and — composed
with scalar duals — exact kinematic Jacobians (2.2e-16 vs FD floor
1.9e-10), at 1.6–2.6x *slower* throughput than batched matrices
(batch 5). **Implicit differentiation** is the quotient idea applied
to solvers: differentiate the fixed-point equation, not the
iterations. Batch 10 measured the gap directly — after 5 Newton
iterations the root error was 1.1e-16 while the unrolled derivative
error was still 8.2e-12; the implicit derivative was exact (error
0.0) from one solve plus two dual evaluations. Truncated solvers
give truncated derivatives, worse than the root suggests; the same
warning applies to unrolled hypergradients (batch 4: exact derivative
of the 100-step *procedure*, not of the optimum) and truncated
implicit layers (batch 2).

### 9.2 Actual help, ranked

Ranked by measured benefit over the best real baseline in each demo —
exactness gained, evaluations saved, failure modes removed — discounted
by cost and by whether a better tool already exists.

1. **Jacobian-vector products / few-direction sensitivity** (batches
   1, 2, 7, 9; §8.3). The clearest win in the suite: exact-to-roundoff
   directional derivatives at 1.4–4x primal cost, all outputs at once,
   no step size — through chaotic ODEs (Lorenz), attention, implicit
   surfaces, and RK4 physics where FD has no good `h` at all. This is
   the production niche of forward mode.
2. **Gradient checking / debugging hand-written adjoints** (batch 1
   demo 5, batch 4). Dual gradients exposed an injected backprop bug
   that an FD check (max diff floor 1.0e-06) could hide, and trained
   an MLP to identical loss with no adjoint code written. Cheap
   insurance exactly where silent wrongness is most expensive.
3. **Exact second-order information via hyper-duals, especially
   one-pass HVPs / quadratic forms** (batches 3, 4, 8, 9). Hessians,
   sharpness, Laplace covariances, pruning saliencies, gamma/convexity:
   ~1e7x more accurate than FD Hessians, no derivation, no `h`. Full
   Hessians cost `O(n²)` passes; the quadratic form is the sweet spot.
4. **Quotient–constrain–prune with a certifiable necessary condition**
   (batch 6; the sign lock itself). 91–94% of exact checks pruned,
   2.75x–27.7x fewer search nodes, and a Lean-checked algebraic core
   behind the pruning rule. Ranked below the AD wins only because
   wall-time payoff is conditional (see §9.1d) and instances here are
   synthetic/toy; it is, however, the one item that is not classical
   AD — the apparently novel combination in the H2 Pell-orbit context.
5. **Differentiable physics and implicit/root sensitivity**
   (batches 7, 10, 2). Exact discretised sensitivities through RK4
   (error set by integrator truncation 1e-10…1e-5, not by `h`),
   Gauss–Newton identification, implicit root/equilibrium derivatives
   exact where unrolled and FD both lag or floor. Interval Newton
   added certified completeness at 15–49x fewer boxes than
   exclusion+bisection (batch 10) — paying boxes for proof.
6. **Dual-quaternion structure for rigid motion** (batch 5).
   Exactly-rigid blending, screw interpolation, compact poses, exact
   Jacobians through kinematics. A representation win, honestly
   1.6–2.6x slower than matrices/LBS/BLAS in Python/NumPy.
7. **Finance Greeks from the same pricer code** (batch 8). Exact
   delta/gamma/convexity and cross-Greeks with no bump tuning —
   decisive where bump error floors (convexity 2.6e-04) — but analytic
   formulas are faster, adjoint wins many-factor risk, exact delta did
   not hedge measurably better than a sane bump (discrete gamma error
   and costs dominate), and pathwise dual Greeks return exactly 0 for
   discontinuous payoffs, where likelihood-ratio/bump-CRN is required.
8. **Geometry/CAD normals, curvature, design sensitivity** (batch 9).
   Exact gradients/curvature and parameter seeding with evaluation
   economy (1 dual eval per Newton step, 3x fewer than FD Newton),
   but FD is genuinely fine for C¹ fields at modest accuracy and for
   low-degree polynomials (central second differences of a cubic are
   truncation-exact); throughput in Python often loses.
9. **Derivative-free Newton/Halley** (batch 10). Fewer iterations
   (Halley cubic convergence; FD Jacobian cost exactly 1 extra Newton
   iteration at every `n`) and no hand-derived `f′`/`f″` — but dual
   objects cost ~10–15x a float evaluation, so for cheap `f` in
   Python analytic and even FD solves are faster on wall time. Wins
   when `f` is expensive or `f′` is unavailable/unreliable.
10. **Many-parameter training gradients and bulk transforms — the
    anti-win** (batches 1, 4, 5; §8.2, §8.4). Forward mode is the
    wrong tool: reverse mode wins by orders of magnitude at `n=512`,
    dual training gradients run 10²–10³x slower than NumPy baselines,
    and batched BLAS beats dual quaternions ~1899x on 10,000-point
    transforms in the parent benchmark. Listed last deliberately:
    knowing where dual numbers *hurt* is part of the result.

### 9.3 Honest limits of the whole suite

- **Classical, not new.** Dual numbers (Clifford, 1873), hyper-duals,
  dual quaternions, forward-mode AD, Newton/Halley, interval methods,
  and abstract interpretation all predate this work. The sign lock is
  an apparently novel combination/application in the H2 context, not
  a new fundamental theorem or CS algorithm (§4–§5 stand).
- **Exactness, not speed, in the Python implementation.** Pure-Python
  dual objects cost ~10–15x a float evaluation and 10²–10³x NumPy
  analytic baselines in ML demos. No JAX/PyTorch/TensorFlow is
  installed on this machine, so no library compiled-AD comparison is
  claimed; §10 adds a hand-written compiled-C comparison, which
  narrows/inverts the JVP wall-time losses but not the many-parameter
  gradient anti-win.
- **Timing is ratio-grade only.** The VM is CPU-throttled and shared;
  batches report median CPU time where wall time proved unstable.
  Errors, iteration counts, node counts, and prune fractions are
  exact and reproducible; absolute microseconds are not portable.
- **Smoothness is assumed.** Dual derivatives are exact for the
  program as written, including at kinks where they return a
  one-sided/subgradient artefact: discontinuous payoffs give pathwise
  Greek exactly 0 (batch 8), CSG min/max kinks are not handled by
  seeding (batch 9), and ReLU-type non-smoothness inherits whatever
  branch the primal took. Exactness of the tangent map is not
  correctness of the model.
- **Discretisation error survives.** Dual seeding through RK4 gives
  the exact derivative of the *discretised* map; integrator truncation
  (1e-10…1e-5 by `dt`) remains, and agreement with a variational
  equation using the same discretisation is not independent validation
  (batch 7). Likewise unrolled derivatives are exact for the truncated
  procedure, not the converged object (batches 2, 4, 10).
- **Certificates have boundaries.** Interval Newton here uses no
  outward rounding, so completeness holds only up to endpoint
  roundoff, and one root on a bisection boundary was enclosed but not
  certified unique (batch 10). The sign lock's Lean certificate covers
  the algebraic core; Pell-class decomposition and the Nagell minimal
  representative remain hypotheses, the `[62,600]` base computation is
  not formalised, and **Zone 5 / R1.H2 remains open**.
- **Toy scale.** MLPs of 65–161 parameters, one attention head, scalar
  and 2D implicit systems, synthetic sign classes and planning
  instances where the quotient is exact by construction (batch 6).
  Scaling behaviour is argued from pass counts (`O(n)` forward,
  `O(n²)` full Hessian, `O(1)` reverse), not measured at production
  scale.
- **Where FD/analytic/adjoint is already good, duals add little:**
  well-posed fits (optimum unchanged, batch 2), sane-bump hedging
  (batch 8), C¹ geometry at modest accuracy (batch 9), cheap scalar
  Newton (batch 10), many-factor risk (adjoint, batch 8).

**One-sentence verdict.** Across 50 benchmarks, dual numbers and the
sign-lock quotient buy *exactness, structure, and sound pruning* —
roundoff-level derivatives/Hessians/JVPs with no step size, rigid
screw geometry, and 91–94% of exact search work pruned behind a
checkable condition — and they do not buy general speed: reverse-mode
AD, analytic derivatives, and batched BLAS win their corners by
orders of magnitude, and the quotient only pays when its check is
genuinely cheaper than the work it removes.

## 10. Compiled benchmark (C)

Gap this fills: the 50-demo suite above is pure Python, where dual
objects cost ~10–15x a float evaluation, so it could only claim
exactness, not speed. This is the compiled comparison, in C
(`gcc -O2 -march=native`, source `compiled/benchmark.c`), median of
15 reps, run twice with matching results (`compiled/run1.log`,
`compiled/run2.log`).

| Case | Compiled dual | Baseline | Time ratio | Accuracy |
|---|---|---|---|---|
| Scalar derivative | 64 ns | central FD 97 ns | **0.66x (1.5x faster)** | dual err 2.2e-16 vs FD 1.1e-10 |
| Lorenz RK4 sensitivity, 2000 steps | 152 µs | central FD 271 µs | **0.56x (1.8x faster)** | FD rel err vs dual 4.0e-8 |
| MLP 64-64-64 JVP | 13.0 µs | central FD 19.5 µs | **0.67x (1.5x faster)** | FD max err vs dual 2.9e-9 |
| Rosenbrock n=128 full gradient | 40.1 µs | analytic/reverse 0.24 µs | **170x slower** | max grad diff 7.1e-15 |

Reading: once Python object overhead is gone, a dual JVP is not just
exact, it is ~1.5–1.8x faster than the central-difference way of
getting the same directional derivative — because FD pays two full
evaluations and dual pays roughly one evaluation plus its tangent.
The anti-win survives compilation untouched: a full many-parameter
gradient by seeded duals is O(n) passes and loses to reverse mode by
~170x at n=128, exactly as pass-count theory says.

Honest limits: hand-written tangent code in C (what a JIT forward-mode
AD would generate, not a library benchmark); no JAX/PyTorch installed
to compare against; throttled VM, so ratios are the portable part,
absolute times are not; FD step h=1e-6 fixed, near its optimum here.

**Updated verdict.** Compiled, dual numbers buy exactness *and* speed
for sensitivity/JVP work (1.5–1.8x over central FD, roundoff-level
error); they still do not buy many-parameter training speed, where
reverse mode wins by ~170x at n=128.
