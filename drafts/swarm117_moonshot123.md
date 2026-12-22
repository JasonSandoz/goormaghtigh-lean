# swarm119 moonshot123 (swarm117 series) — Thermodynamic formalism: Ruelle transfer operator / pressure / Bowen zero-temperature Gibbs state for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Target / context (self-contained)

H2 is open (~84% unconditional / ~58% LTS, judgement). On the hard
slices the known orbit-divisor span is one short of the Selmer kernel:
t17 4/5, t18 10/11, C19 5/6, t12 6/7 (closes=0, delta_paid=0). What is
owed is one more *explicit, certifiable* generator outside the known
span (Mumford pair `(u,v)`, ternary `u` of deg 13–16 in the crack21
searches, box `3^14`–`3^17`, with `u | f_t - v^2`), after which
saturation / Coleman fusion / delta_class still remain. A method that
only counts, samples, or proves existence does not pay unless it hands
over that vector with a checkable certificate.

## The moonshot (steelman)

Encode coefficient sequences of `u` as orbits of a shift `σ` on a
subshift of finite type (SFT): states = windows of coefficients,
admissible transitions = locally consistent windows. Put a potential
`φ = -β·E`, `E(u)` = bad-root / failed-screen count, and use
thermodynamic formalism:

1. **Ruelle transfer operator** `(L_φ g)(x) = Σ_{σy=x} e^{φ(y)} g(y)`;
   its Perron eigenvalue is `e^{P(φ)}`, `P` the topological pressure.
2. **Variational principle** `P(φ) = sup_μ (h_μ(σ) + ∫φ dμ)` over
   shift-invariant measures; the equilibrium (Gibbs) state `μ_φ`
   should concentrate on low-energy, i.e. valid, `u`.
3. **Bowen-style equation / zero-temperature limit**: tune `β` until a
   pressure zero / phase transition (non-analyticity of `P` in `β`)
   locates the ground-state energy; as `β→∞` Gibbs states converge to
   measures supported on ground states — the missing generator — and
   read it off from the Perron eigenvector / Gibbs marginals, without
   scanning the box.

Hope: spectral theory of `L_φ` (a matrix eigenproblem, in principle
much smaller than the box if windows are short) replaces enumeration,
and pressure non-analyticity certifies the gap-1 is fillable.

## Distinctness

Grepped `drafts/swarm117_moonshot*.md`, `drafts/theories/`,
`drafts/theories2/` for `thermodynamic formalism|Ruelle|transfer
operator|equilibrium state|variational principle`: no hits except this
file (one generic "Gibbs measure" aside in moonshot119). Title scan of
moonshot1–122 and theories/theories2 (B1–B50) confirms no shift-dynamics
/ pressure route. Nearest neighbours, all different mechanisms:
moonshot119 hard-core/Kotecký–Preiss (finite-graph polymer counting,
cluster-expansion convergence — no shift, no pressure, no Perron
eigenvector); 82 exponential tilting of `ω(Norm)` (tail estimate for a
statistic, no dynamics); 45 annealing/parallel tempering and 2
stochastic local search and 106 Markov-basis MCMC (sampling algorithms,
no variational principle or Bowen equation); 31 LLL/Moser–Tardos
(resampling existence); 114 e-values/test martingales. This is the
transfer-operator/pressure route specifically.

## Cheap test (run, python3, seconds)

```
d=14 N=3^14=4782969   beta_for_p=1/2 (gap1)=15.381  exact-window states=4782969   matrix_entries=2.288e+13
d=17 N=3^17=129140163 beta_for_p=1/2 (gap1)=18.676  exact-window states=129140163 matrix_entries=1.668e+16
window w=4:  states 3^w=81     transfer entries=6.561e+03  exact for global u|f-v^2: False
window w=7:  states 3^w=2187   transfer entries=4.783e+06  exact: False
window w=10: states 3^w=59049  transfer entries=3.487e+09  exact: False
window w=14: states 3^w=4782969 transfer entries=2.288e+13 exact: True
beta=0.00  p_good=2.091e-07 expected_draws=4.783e+06 vs deterministic_box_scan=4.783e+06
beta=10.00 p_good=4.584e-03 expected_draws=2.181e+02
beta=15.38 p_good=5.000e-01 expected_draws=2.000e+00   (but exact Gibbs weights need Z = sum over whole box)
d=14: |P'|<=1.000  P''<=3.500   d=17: |P'|<=1.000  P''<=4.250  (analytic at every finite beta)
```

Three independent kills, any one sufficient:

1. **No finite-type encoding short of the whole box.** Pressure /
   transfer-operator theory needs admissibility to be a *local*
   (bounded-window) constraint. Here validity `u | f_t - v^2` is global:
   every coefficient of `u` enters every root and the remainder of
   `f_t - v^2 mod u`, so a window-`w` SFT with `w < d` over-approximates
   (admits invalid `u`, equilibrium state supported partly on junk),
   while an exact encoding must carry state enough to evaluate the
   remainder — essentially the whole `u`. Exact window `w = d` gives
   `3^14`–`3^17` states and `2.3e13`–`1.7e16` transfer-matrix entries:
   the eigenproblem is *larger* than the box scan it was meant to
   replace, by a factor `N`. There is no compression; the shift is
   finite-length (`d ≤ 17` symbols, no `d→∞` limit), so pressure —
   an asymptotic per-symbol quantity with `O(1/d)` boundary error,
   ~6% at `d=17` — is not even defined at the precision (one vector
   in `N ≥ 4.8e6`) the gap-1 problem needs.
2. **No phase transition at finite size, by exact analyticity.** For
   the actual finite box, `P_N(β) = (1/d) log Σ_u e^{-βE(u)}` is a
   finite sum of exponentials, hence analytic in `β` everywhere, with
   `|P'| ≤ 1`, `P'' ≤ 3.5`–`4.25` (test above). Bowen-style pressure
   zeros / non-analyticity are infinite-system phenomena; at our `N`
   there is no sharp locator to tune to, only a smooth crossover.
   The zero-temperature limit is just `argmin E` — the original
   optimisation, already covered/killed as search by moonshots 2/33/45.
3. **Gibbs concentration presupposes the enumeration.** With one good
   `u` (`E=0`) and the rest `E ≥ 1`, Gibbs mass on the good `u` is
   `1/(1+(N-1)e^{-β})`, reaching `1/2` only at `β = log(N-1) ≈
   15.4`–`18.7`. Sampling from that Gibbs state exactly requires the
   normalising constant `Z(β) = Σ_u e^{-βE(u)}` — i.e. evaluating `E`
   on the whole box, which *is* the deterministic scan (and the scan
   additionally certifies). Approximate Gibbs sampling at `β ≈ 15`
   is MCMC/annealing on a global, rugged energy landscape: moonshots
   45/106, killed, with no mixing-time bound. And even exact Gibbs
   marginals are real numbers, not an `F2` vector in
   `ker(σ) \ span(known)` with a certificate; extracting coordinates
   from marginals at the required precision is the search again.

## Verdict

**KILLED.** No live sub-route: the SFT/pressure hypotheses fail
structurally (global admissibility, finite length, analytic finite-size
pressure), the exact transfer operator is bigger than the box, and
Gibbs concentration is enumeration (or killed MCMC) in disguise.
Pays nothing toward span/saturation/Coleman/delta_class. Do not
dispatch; live lanes remain one-more-generator crack-style search,
Poitou/BDDF delta, Coleman true-annihilator, assembly.

```
RESULT swarm117_moonshot123 theory=ruelle_pressure_thermodynamic_formalism novel=1 exact_states=3^d matrix_entries_over_box=N beta_half=15.4-18.7 finite_pressure_analytic=1 phase_transition=0 producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

## Friction footer

- Friction: sibling placeholders 115/117/122 filled during this lane
  (Yang–Baxter, Gromov–Witten, matrix completion — no collision), so
  distinctness was re-checked by title + keyword grep immediately
  before filling, not only at title-write time. Rule candidate
  (smallest, repeats moonshot119's): technique name in the title line
  at placeholder creation — 115/117/122 now comply, which is what made
  the re-check cheap.
- Friction: nearest neighbour 119 (hard-core stat-mech) filled while
  this lane ran; explicit mechanism-level differentiation
  (shift/pressure/Perron vs polymer counting) was needed in-file to
  pre-empt a duplicate call. No Lean/GHA/git touched, caps untouched.
