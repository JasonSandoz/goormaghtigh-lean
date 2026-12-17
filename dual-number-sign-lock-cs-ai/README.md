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
