# swarm119 moonshot130 (swarm117 series) — Jarzynski/Crooks fluctuation-theorem free-energy estimation of the Mumford survivor count for the missing generator

Status: **KILLED (cheap, exact toy bias–variance + wrong output type)** — no
Lean/GHA/git used.
Distinctness: `grep -ril -E 'jarzynski|crooks|fluctuation theorem|stochastic
thermodyn' drafts/swarm117_moonshot*.md drafts/theories drafts/theories2`
returned nothing (grep exit 1); not in B1–B50 or swarm117 moonshots 1–129
titles. Nearest neighbours: moonshot45 parallel tempering/Wang–Landau
(equilibrium density-of-states), moonshot114 e-values/test martingales,
moonshot119 hard-core cluster expansion, moonshot40 optimal transport —
none is the nonequilibrium work identity / annealed importance sampling
(AIS) / Bennett acceptance ratio (BAR) proposed here.

## Target recap (self-contained)

Goormaghtigh R1.H2 is reduced, on the hard slices, to a 2-descent /
Stoll–Mumford sieve on Jacobians J_t of curves C_t. Known orbit divisors
span all but one dimension of the relevant 2-Selmer kernel on t17 (4/5),
t18 (10/11), C19 (5/6), t12 (6/7); C13 (2/2) and t15 (5/5) are full. Under
enlarged Γ = ⟨D0, D1⟩, cond2 is vacuous where applicable, so the live debt
is one explicit missing generator (Mumford pair (u, v), u monic deg ≤ g,
v² ≡ f_t mod u, prescribed Selmer/local classes), plus saturation and
Coleman fusion; separately δ_class is paid only at t9. A moonshot must
(a) produce that explicit (u, v), (b) prove the kernel is exactly the known
span, or (c) pay δ_class.

## The idea

Put an energy E(u,v) = number/weight of failed sieve conditions (bad roots,
local-condition mismatches) on the Mumford box, and interpolate
E_λ = λE, λ: 0 → Λ. Survivors are the E = 0 ground states, so
Z_Λ/Z_0 → (#survivors)/(box size) as Λ → ∞. Jarzynski's identity
⟨exp(−W)⟩ = Z_Λ/Z_0 for work W along any nonequilibrium protocol, its
Crooks/BAR two-sided refinement, and AIS (the same identity discretised
over intermediate λ) would estimate the survivor count from trajectories
started in the easy uniform box — allegedly deciding existence of the
missing generator in a box, and reweighting trajectories toward survivors,
without enumerating the box or sampling the constrained ensemble.

## Cheap test (exact toy, python3, EXIT:0)

Toy: k = 20 independent half-density constraints, E ~ Bin(20, ½) failed
constraints under the uniform box, survivor fraction p = 2⁻²⁰ = 9.537e-07
(box size N = 1,048,576, ~1 survivor — the O(1)-survivor regime that
matters). Sudden switch λ: 0 → Λ, estimator X = exp(−ΛE), exact moments
⟨X⟩ = ((1+e^{−Λ})/2)²⁰, ⟨X²⟩ = ((1+e^{−2Λ})/2)²⁰:

```
L= 1 z=5.016e-04 z/p=525.965 var_ratio=4.699e+01 n_for_10pct_relerr=4.699e+03
L= 2 z=1.207e-05 z/p=12.661  var_ratio=9.402e+03 n_for_10pct_relerr=9.402e+05
L= 3 z=2.520e-06 z/p=2.643   var_ratio=1.578e+05 n_for_10pct_relerr=1.578e+07
L= 5 z=1.091e-06 z/p=1.144   var_ratio=8.023e+05 n_for_10pct_relerr=8.023e+07
L=10 z=9.545e-07 z/p=1.001   var_ratio=1.047e+06 n_for_10pct_relerr=1.047e+08
L=inf z=p                 var_ratio=1.049e+06 n10=1.049e+08
L for <10% bias: 5.34
```

Bias–variance tradeoff is fatal: Λ small ⇒ Z_Λ overcounts survivors by
12×–526× (near-survivors dominate); Λ ≳ 5.34 (bias <10%) ⇒ variance ratio
≈ 1/p, so 10% relative error needs n ≈ 100/p = 100·N trajectories —
100× worse than enumerating the box outright. This is structural, not a
tuning failure: the Jarzynski average is carried by rare trajectories of
probability ~p, exactly the survivors one is looking for.

## Why gradual protocols / BAR do not rescue it

1. **AIS with many intermediates = tempering in disguise.** Variance can
   in principle be tamed by resolving constraints one λ-step at a time,
   but only if each intermediate distribution (Mumford coefficients
   conditioned on partial bad-root/local constraints, which are coupled
   across all coefficients of u and v, not independent coordinates) can
   be sampled with controlled mixing. That is precisely the unproven
   sampling problem of moonshot45 (tempering) / moonshot24 (belief
   propagation); the work identity adds bookkeeping, no mixing guarantee.
2. **Crooks/BAR is circular.** The two-sided estimator needs reverse
   trajectories initialised in the survivor ensemble — i.e. it needs the
   missing generator (or a sampler for survivors) as input.
3. **Wrong output type.** Even an exact Z_Λ/Z_0 is only a count. The debt
   is explicit coordinates (u, v) with exact local/Selmer classes feeding
   a finite sieve, or an exact span-equality; kerDim is already known
   exactly and exceeds the known span by 1, so existence of the Selmer
   class is not in doubt and a survivor *count* in a box neither
   identifies it nor certifies saturation/Coleman fusion. A floating
   estimate with error bars also cannot certify the 0-vs-1 survivor
   distinction the sieve needs, and yields nothing Lean-checkable.
4. **δ_class:** a partition-function ratio over the Mumford box contains
   no class-group annihilator/principality information.

## Verdict

**KILLED.** Jarzynski/Crooks/AIS estimation of the survivor count is, at
low bias, ~100× more expensive than enumeration in the exact toy (rare-
trajectory dominance), its variance-tamed form collapses to the already-
staffed tempering/sampling problem with no mixing guarantee, BAR needs
survivors as input, and even a perfect count produces no generator, no
span proof, and no δ_class payment. No follow-up lane.

## Friction footer

- Friction: moonshots 123/128/129 were title-only/TBD stubs when checked,
  so distinctness had to be verified against titles 1–129 plus keyword
  grep rather than full texts; a shared one-line title index would make
  this one grep. (Same friction as moonshot126; still unfixed.)
- No Lean/GHA/git used, per brief. File written title-first, then filled.
