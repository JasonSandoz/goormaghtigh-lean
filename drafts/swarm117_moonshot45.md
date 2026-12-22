# swarm117 lane108 moonshot45 — Parallel tempering / simulated annealing / Wang–Landau on the Mumford bad-root energy

HEAD `acb792a`. One new moonshot, cheap test run, verdict **KILLED**.
No Lean/GHA/git; this note is the only write.

## Distinctness

Not in theories/theories2 (t01–t25 ×2), B1–B50, or swarm117
moonshots 1–38 present in `drafts/` (square sieve, GA/hill-climbing,
Bombieri–Pila, Vieta, Wagner, affine sieve, CDCL, Coppersmith, NFS
index calculus, Mason–Stothers, Gröbner/XL, quantum ×2, homotopy,
model theory, tensor network, ML, SOS/Lasserre, Belyi, digit DP,
BDD, dynamics, belief propagation, TMF, Khovanskii, ISD ×2, Boolean
Fourier, compressed sensing, LLL, CAD, A*, TDA, e-graphs, theta).
Grep `parallel temper|replica exchange|wang.landau|simulated
anneal|flat.histogram|metropolis` over those files = 0 hits.
Moonshot2 was population GA/hill-climbing on coords; this is
single-chain MCMC with a temperature ladder / flat-histogram
density-of-states estimator on an *energy landscape* — different
mechanism, and the test below is about landscape geometry, which
moonshot2 did not measure.

## Idea

Missing generator at C19 (span 5/6, raising iff c5+c6=1) and any
future gap slice: monic Mumford `u`, deg m, small coeffs, with
`u | v² − f_t`, `f_t = 1 + 4(y + … + y^{2t−1})`. Define energy

  E(u) = #{(p,r): p ∈ primes 5..101, r ∈ F_p, u(r)=0, u′(r)≠0,
           f_t(r) a nonzero non-residue mod p}

(the crack30 simple-bad-root screen, as a count instead of a
boolean). Every exact hit has E=0. Hope: E is a smooth-ish
landscape — near-hits have low E — so simulated annealing /
parallel tempering (replica exchange across temperatures) /
Wang–Landau flat-histogram sampling drifts downhill into the
E=0 basin and finds raising hits in boxes too big to enumerate
(e.g. C19 deg17 w7 |3| present, box 2,110,524,416, priced but
unexecuted in `swarm116_moonshot_ledger.md`), at a cost per hit
far below the box size. Neighbour moves: one coefficient ±1.

## Cheap test (run this lane, exact counts)

Landscape geometry, sampled (seeded, reproducible from the
numbers below): random monic u, coeffs in −2..2, c0≠0, E over
primes 5..101 (24 primes); neighbour = one coeff ±1.

```
t17 deg8 : Emean=12.15 sd=6.64 corr(E,E_neigh)=-0.159  E<=2 frac=0.0022  neigh Emean at E<=2: 13.50  improve frac=0.000
t17 deg12: Emean=11.81 sd=6.09 corr(E,E_neigh)=-0.140  E<=2 frac=0.0026  neigh Emean at E<=2:  9.48  improve frac=0.000
t19 deg12: Emean=11.20 sd=5.87 corr(E,E_neigh)=-0.116  E<=2 frac=0.0032  neigh Emean at E<=2: 13.27  improve frac=0.000
t19 deg17: Emean=11.03 sd=5.58 corr(E,E_neigh)=-0.113  E<=2 frac=0.0031  neigh Emean at E<=2: 11.68  improve frac=0.000
(N=8000 per row; independent-pair corr baseline ≈ -0.005)
```

Decisive calibration — the two known crack30 t17 raising hits
(u=[1,-1,-2,1,2,0,-1,0,1] deg8, u=[1,1,2,0,0,-2,-1,-2,0,0,2,1,1]
deg12, both E=0 verified) and *all* their ±1 neighbours:

```
t17 deg8  hit: E=0, 16 neighbours E mean=21.50 min=7  frac E=0: 0.000
t17 deg12 hit: E=0, 24 neighbours E mean=11.25 min=4  frac E=0: 0.000
```

## Why killed

1. **No basin, anti-correlated landscape (fatal).** Neighbour
   correlation is *negative* (−0.11…−0.16) at every slice/degree
   tested, and low-E points are isolated spikes: neighbours of
   E≤2 points regress to E≈9.5–13.5 (at/above the global mean)
   with improvement probability 0.000 in sample. The true hits
   sit in holes surrounded by worse-than-average neighbours
   (deg8 hit: neighbour mean 21.5 vs global 12.15). Annealing /
   tempering / Wang–Landau all presuppose downhill drift or at
   least a density-of-states gradient to climb; here a ±1 move
   re-randomises u mod p for every screen prime simultaneously,
   so E carries no directional information. The chain is
   independent sampling with extra bookkeeping.
2. **Independent sampling loses to the existing screen.**
   crack30: 99,399,168 tested, root_survivors=11,661
   (≈1.2×10⁻⁴), hits=3, at 0.58–0.92M candidates/s exhaustive.
   An E-evaluation over 24 primes costs more per candidate than
   the sparse boolean screen, finds hits only at the box density
   (~3×10⁻⁸ at t17, 0 observed at C19 in that box), and — unlike
   enumeration — produces no certificate of absence, which is
   the actual product of the killed-box ledger.
3. **No rescue by energy redesign within this family.** Any
   energy built from local conditions mod p (norm-QR counts,
   root-residue counts) has the same mechanism: one coefficient
   step changes u mod p at all p at once. Moves that preserve
   mod-p structure (steps of size p, CRT-composed moves) leave
   the small-coefficient box or become the Wagner/CRT assembly
   of moonshot5 — a different, already-staffed idea. A
   height/residual-norm energy over Z has no known correlation
   with the raising functional c5+c6, which is F2-linear in
   square-class coordinates, not archimedean.

## Verdict

**KILLED.** Parallel tempering / simulated annealing / Wang–Landau
on bad-root (or any local-mod-p) energy cannot beat exhaustive
screening for the missing generator: measured landscape is
anti-correlated with isolated E=0 spikes and zero downhill drift
at low E. Closes=0, delta_paid=0, no change to C19 span 5/6.
Do not re-propose MCMC/annealing variants without first exhibiting
an energy with positive neighbour correlation and a basin around
a known hit (the two crack30 hits are the calibration set).

## Friction footer

- Friction: moonshot numbering in `drafts/` is non-contiguous
  (11, 34, 35, 39–44 absent at HEAD, presumably in flight), so
  distinctness was checked against files present + keyword grep,
  not the nominal 1–44 list. Smallest fix (repeat of moonshot38's):
  one ledger file updated per swarm; until then, every lane pays
  the grep. Applied here.
- The E-mean differs between my two test batches (14 vs 24
  primes); only the 24-prime numbers are quoted above to avoid
  mixing scales. Rule: quote prime set with every E statistic.
- No Lean/GHA/git touched; only this file written.
