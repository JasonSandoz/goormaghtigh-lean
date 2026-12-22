# swarm119 moonshot129 (swarm117 series) — Bonami–Beckner hypercontractivity / noise-operator smoothing of the Mumford bad-root indicator for the missing generator

## Verdict: KILLED (cheap, ~1 min compute + one-line obstruction)

## The idea

Encode a Mumford candidate box as a Boolean cube {±1}^n (bits = signs/parities of
coefficients of u, or membership bits of orbit divisors), let f = indicator that a
candidate passes all screens (Selmer linear conditions + Coleman/bad-root conditions),
and apply the Bonami–Beckner noise operator T_ρ (each Fourier coefficient \hat f(S)
scaled by ρ^|S|). Hope: hypercontractivity (‖T_ρ f‖_q ≤ ‖f‖_p for ρ ≤ √((p−1)/(q−1)))
plus noise-stability concentration would (a) smooth the sparse survivor set into a
detectable basin whose maximiser/gradient points at the missing generator on the
gap-1 slices (t12 6/7, t17 4/5, t18 10/11, C19 5/6), or (b) bound the survivor density
tightly enough to force an extra span vector.

Distinct from: moonshot28 (Walsh spectrum + Goldreich–Levin heavy characters),
moonshot61 (Delsarte LP on the Selmer kernel as a code), moonshot88 (Gowers U³),
moonshot29 (ℓ₁ compressed sensing). This lane is specifically the noise operator /
hypercontractive smoothing as a *producer*, not spectrum recovery or LP bounds.

## Cheap test run

Toy model of the linear-screen part, exact Walsh transform, n=12 bits, k=5 random
affine F₂ screens, f = 1[Ax=b], density 0.03125:

- Fourier mass by degree: {0: 0.000977, 1: 0.000977, 2: 0, 3: 0.003906, 4: 0.008789,
  5: 0.008789, 6: 0.005859, 7: 0.001953} (Parseval ✓ = E[f²] = 0.03125).
- Degree ≤1 mass fraction: 6.25% only. Degree ≤1 (and ≤2) approximation correlation
  with f: 0.1796; degree ≤3: 0.4016.
- Noise stability ⟨f, T_ρ f⟩: ρ=0.5 → 0.002884; ρ=0.8 → 0.012183; ρ=0.95 → 0.024884
  (vs ‖f‖² = 0.03125): smoothing at any useful ρ destroys most of the signal, and at
  ρ→1 it is just f again — no intermediate regime with a readable basin.

## Why it cannot work (obstruction, not just toy evidence)

1. **T_ρ is a diagonal reweighting of the Walsh spectrum.** For the linear-screen
   indicator, \hat f is supported exactly on the dual code of the screen map, with
   |hat f| constant on its support. So T_ρ f, its maximisers, and every
   hypercontractive norm bound are functions of the dual weight distribution alone —
   i.e. exactly the data moonshot61 (Delsarte) and moonshot28 (Walsh) already
   consumed. Smoothing creates no information not in the screens; it cannot point at
   a generator that the screens themselves do not already determine. The missing
   span vector is missing precisely because it is *not* separated by known screens.
2. **No product measure on the real box.** Hypercontractivity needs independent
   coordinates under a product measure. Mumford coefficients are coupled by
   deg u ≤ g, the u | f_t − v² divisibility, and height/box truncation; the survivor
   set is not a subset of a Boolean cube with uniform product measure, and any
   bit-encoding makes f depend on carries/comparisons, pushing Fourier mass to high
   degree (as the toy already shows: mass peaks at degrees 4–5 of 12). Noise
   stability then decays like the toy's, with no basin.
3. **Bounds go the wrong way.** Hypercontractive estimates upper-bound smoothed
   norms/densities; closing a gap-1 slice needs a *lower* bound / existence of one
   more independent vector (or a saturation certificate). An upper bound on survivor
   density is what the sieve already gives and does not manufacture the generator.

## What would revive it

Only if a genuinely new, non-linear screen with provably low-degree Fourier mass
(e.g. a Coleman-log condition shown to be a low-degree polynomial threshold function
of candidate bits) appeared — then T_ρ smoothing of *that* screen could rank
candidates. No such screen is currently known; the existing Coleman conditions are
p-adic-analytic, not low-degree Boolean. Absent that, do not spend a slot.

## Friction footer

- Friction: parallel lanes 122–128 were still TBD/in-flight when this lane started,
  so distinctness was checked against landed titles 1–124 + B1–B50 themes only;
  a collision with an in-flight lane title is possible and would be a naming clash,
  not duplicated work (mechanism here is specific).
- Friction: first toy run (naive O(4^n) Walsh, n=12) backgrounded at ~10 s and took
  37 s; an FWHT or n=10 would have been instant. Rule: cap naive Walsh toys at n≤10
  or use FWHT.
- No Lean, no GHA, no git touched, per brief.
