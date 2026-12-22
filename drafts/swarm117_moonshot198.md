# swarm122 moonshot198 (swarm117 series) — Sherrington–Kirkpatrick spin glass / Parisi replica-symmetry-breaking + TAP cavity equations for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

Distinctness: title/body grep over `drafts/swarm117_moonshot*.md` (≤197)
gives 0 hits for Sherrington, Parisi, replica symmetry, TAP, cavity
equations. Not in B1–B50 as recorded. Closest neighbours, all different
mechanisms: moonshot42 (QUBO/Ising ground-state *encoding* — a solver
format, no replica theory), moonshot45 (parallel tempering / simulated
annealing — a sampler), moonshot24 (belief/survey propagation on the
factor graph — message passing, no RSB order parameter), moonshot158
(Wilsonian RG block-spin — coarse-graining, not SK).

## The idea

Live gaps are C19 span 5/6 (gap 1) and t12 span 5/7 (gap 2): one/two
more independent orbit-divisor generators in specific missing cosets of
the Selmer kernel, inside a Mumford coefficient box cut by prime screens.
Encode screen violations as an energy `E(s)`, `s ∈ {±1}^N`, and import
spin-glass theory wholesale:

1. **Parisi formula**: the SK ground-state energy density
   `E0/N → -0.76321…` is known exactly (replica-symmetry breaking,
   ultrametric overlap structure). If the screen energy were SK-like,
   the predicted `E0` would tell us whether a zero-violation state
   (the missing generator) exists in the box before searching it.
2. **TAP / cavity equations**: solve
   `m_i = tanh(β(Σ_j J_ij m_j - β(1-q)m_i))` for magnetisations `m_i`;
   round `sign(m)` to read off the generator coordinates directly,
   with the Onsager reaction term correcting naive mean field.

## Cheap test (run, exact enumeration)

Seeded SK instances, `J_ij ~ N(0,1/N)` iid, full enumeration of `2^N`
configurations, 200 seeds per `N`; plus encoding arithmetic and a
3-spin Fourier check:

```
N=6  configs=64    mean E0/N=-0.5268 sd=0.1323 |mean-Parisi|=0.2364 1/N=0.1667
N=8  configs=256   mean E0/N=-0.5691 sd=0.1149 |mean-Parisi|=0.1941 1/N=0.1250
N=11 configs=2048  mean E0/N=-0.6180 sd=0.1013 |mean-Parisi|=0.1452 1/N=0.0909
N=14 configs=16384 mean E0/N=-0.6227 sd=0.0766 |mean-Parisi|=0.1406 1/N=0.0714

g=11 B=15: box=31^11, binary spins needed=55, waste factor 1.42
g=11 B=63: box=127^11, binary spins needed=77, waste factor 1.09

<s1s2s3, every degree<=2 monomial> = [0,0,0,0,0,0,0]  (exact)
E_true=-s1s2s3+0.6(s1+s2+s3): argmin={(-1,-1,1),(-1,1,-1),(1,-1,-1)}, E=-1.6
E_pairwise shadow =0.6(s1+s2+s3): argmin={(-1,-1,-1)}, E=-1.8  (disjoint!)
```

## Why it dies (structural)

1. **Wrong limit, by an order of magnitude.** Parisi is an `N→∞`,
   almost-sure, *ensemble* statement. Our slices have `g ≤ 11`
   coordinates (≤77 binary spins even after bit-encoding, and those
   bits are rigidly coupled, not free spins). At `N=11` the exact
   mean `E0/N` is still `0.145` from the Parisi value with seed-to-seed
   sd `0.101` — both larger than `1/N = 0.091`, the per-spin energy
   scale of *one* screen violation, which is exactly the discrimination
   (exists / does not exist in the missing coset) we would need.
   The formula cannot certify presence or absence at our sizes; it
   is not even a reliable heuristic signpost.
2. **Wrong coupling ensemble.** SK needs iid Gaussian `J_ij`, all-to-all,
   mean zero, variance `1/N`. Prime-screen couplings are deterministic
   algebraic data (Legendre/Frobenius symbols, congruence conditions
   mod `p`), with row/column constraints and Chebotarev correlations.
   There is no disorder average to take, no self-averaging, and the
   RSB overlap distribution `P(q)` is a statement about that average —
   for one fixed instance it predicts nothing checkable.
3. **Wrong interaction order — exactly, not approximately.** A screen
   condition (a polynomial/congruence condition on Mumford coordinates,
   bit-encoded) has Fourier mass at degree ≥3. SK/TAP sees only the
   degree-≤2 shadow, and the test above shows the shadow can be
   *disjoint* from the true argmin: `s1s2s3` is exactly orthogonal to
   every pairwise monomial, so TAP/Parisi applied to the pairwise
   truncation optimises a different problem whose ground state need
   not contain, or even neighbour, the missing generator. Repairing
   this means `p`-spin / higher-order models, where the Parisi theory
   is neither as complete nor a certificate.
4. **No computational or certificational gain even if it fit.**
   SK ground state is NP-hard (max-cut class); TAP equations have
   exponentially many fixed points in the RSB phase, with fractional
   `m_i ∈ (-1,1)` whose rounding is unjustified — that is precisely
   the heuristic territory already covered by moonshots 24/42/45.
   And a density prediction is never a Lean-consumable certificate:
   closing C19/t12 needs an explicit divisor in a named coset, or a
   proof none exists in the box — Parisi supplies neither.

## Salvage

None live. The only reusable residue is the already-known heuristic
framing (energy = screen violations) owned by moonshots 24/42/45;
replica/RSB/TAP machinery adds ensemble-limit predictions at scales
our finite, deterministic, high-order problem cannot cash. Do not
revisit unless a slice reaches `N ≫ 100` genuinely free binary
coordinates with near-iid couplings — no current slice is close.

**Verdict: KILLED** (cheap, exact; finite-size + ensemble + interaction-order obstructions, each independently fatal).

---
Friction footer: title-first file created before testing, per brief.
First cheap-test run was oversized (N=14 × 200 seeds, ~55s, backgrounded)
— cap enumeration at N≤11 / fewer seeds next time; a first pairwise
counterexample sign choice failed to flip the argmin and needed a
one-line recheck. Distinctness grep over ≤197 was clean for the chosen
keywords. Only this file written; no Lean/GHA/git.
