# swarm119 moonshot159 (swarm117 series) — Quasi-Monte Carlo / low-discrepancy sequences (Halton–Sobol, Koksma–Hlawka) for the missing generator

Status: **KILLED** (cheap exact test + adversary argument). No Lean/GHA/git.
delta_paid=0, closes=0. Nothing here touches saturation, cond2, or Coleman fusion.

## Distinctness

Checked titles of swarm117 moonshots 1–158 (155/157 in flight in other
lanes at read time; 155 is Gaussian-process) and theories/theories2
(B1–B50): no quasi-Monte Carlo / Halton / Sobol / low-discrepancy /
Koksma–Hlawka entry (grep hits are all "log-Sobolev", moonshot137).
Nearest neighbours are different mechanisms: 75 streaming sketches /
random projections (linear sketches of a stream), 114 e-values/test
martingales (anytime-valid inference), 135 Beck–Fiala discrepancy
(vector balancing, not star discrepancy of point sets), 151 seeded
extractors (derandomising a weak source), 2/35/45 stochastic local
search / MCTS / annealing (adaptive, energy-guided). QMC is
non-adaptive deterministic equidistribution for numerical integration —
that non-adaptivity is exactly what kills it below.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim): t12 6/7,
t17 4/5, t18 10/11, C19 5/6. A missing generator should have a Mumford
representative `u` (monic, `v^2 ≡ f_t mod u`) somewhere in a coefficient
box. Exhaustive box scans are the bottleneck, and plain random sampling
wastes samples on repeats and clumps. QMC replaces random points by a
low-discrepancy sequence (Halton, Sobol, lattice rules) whose star
discrepancy `D*_N = O((log N)^g / N)` in dimension `g`, so by
Koksma–Hlawka it integrates bounded-variation functions at rate
`V(f)·D*_N`, beating Monte Carlo's `N^{-1/2}`. Hope: (a) probe the box
with `N ≪ box` QMC points and hit the missing representative sooner /
more reliably than random sampling; or (b) estimate the survivor
density accurately enough to certify a survivor exists in a sub-box,
then recurse (branch-and-bound with QMC density estimates).

## Cheap exact test (degree-2 box, |a|,|b| ≤ 200)

Reused `drafts/crack4.py` (`remainder_mod_quad`, `solve_v`,
`verify_divides`, all exact; every hit re-verified by division).
`u = y^2 + a y + b`, box `401^2 = 160801`, recomputed exact survivors:

| t | exact survivors S |
|---|----|
| 12 | (-1,1), (1,1) |
| 17 | (1,1) |
| 18 | (-1,1), (1,1) |

Halton(2,3) points rounded to lattice cells, cumulative:

| N | distinct cells | coverage | hits (t12/t17/t18) |
|---|----|----|----|
| 1,000 | 1,000 | 0.6% | 0/0/0 |
| 10,000 | 9,988 | 6.2% | 0/0/0 |
| 50,000 | 47,612 | 29.6% | 0/0/0 |
| 160,801 (= whole box) | 122,190 | 76.0% | 0/0/0 |
| 500,000 | 160,657 | 99.9% | 6/4/6 |

First hit at N = 166,657 — *more points than the entire box*.
Seeded random sampling also got 0 hits at N = 10k/50k (expected
0.12/0.62 at t12), so QMC is not worse than random here; it is exactly
as useless, while exhaustive scan at N = 160,801 covers 100% and
certifies the survivor list. QMC at the same budget wastes 24% of its
points on already-seen cells and certifies nothing.

Koksma–Hlawka scale check: one lattice cell has volume
`1/160801 ≈ 6.2e-6`. Guaranteeing a hit on a specified cell needs
`D*_N` below that; at the Halton order `(ln N)^2/N` that needs
`N ≈ 5.1e7`, i.e. **315× the whole box** (constants move this by a
small factor, not by 315). In the real dimension `g = t-1` the cell
volume is `(2B+1)^{-g}` while `D*_N ~ (log N)^g/N`, so the guarantee
threshold stays ≫ box volume, with a worse log factor.

## Why no repair

1. **Point target, no smoothness (decisive).** QMC's advantage is for
   integrating functions of bounded variation / positive-density sets.
   The missing generator is (a priori) a single unknown lattice cell:
   survivor density here is `~1e-5` and shrinks with degree. For a
   point target, equidistribution is anti-concentration — it spreads
   points evenly, which is precisely what you do *not* want when the
   target could be anywhere and you need an exact witness.
2. **Adversary bound.** Any non-adaptive deterministic probe set of
   `N < box` cells misses some cell, and nothing in the QMC structure
   privileges the missed cells; hit probability under a uniform prior
   on the target cell equals the coverage fraction, identical to a
   random subset of the same size. Adaptivity (screens, energy,
   span feedback) is where all actual progress lives, and QMC has none
   by construction. Scrambled Sobol / lattice rules / digital nets
   change constants, not this argument.
3. **Density-estimation variant is circular.** Certifying "a survivor
   exists in this sub-box" from a QMC density estimate needs error
   `< 1/box` in density — the same `D*_N < cell volume` threshold
   above. And the densities one might estimate (prime-screen local
   densities) are already computed *exactly* by CRT counting; there
   is no archimedean integral in the pipeline for QMC to accelerate.
   Coleman/period integrals are p-adic resp. already high-precision,
   and a period value is not a Mumford witness regardless.
4. **No algebraic content.** QMC sees only the box geometry; it cannot
   distinguish span membership, so even a lucky hit is just a box-scan
   hit obtained less efficiently. It cannot pay delta_class, discharge
   cond2, or feed Coleman fusion.

Residual value: none beyond re-confirming the degree-2 survivors at
t12/t17/t18 in |a|,|b| ≤ 200 are exactly the cyclotomic `(±1,1)` /
`(1,1)` points. Do not dispatch follow-ups.

## Friction footer

- Friction: distinctness grep for "sobol" false-positives on every
  "log-Sobolev" mention (moonshot137 and its citers) — had to eyeball
  hits. Smallest fix: grep with word boundaries / context
  (`grep -w` still matches "Sobol" inside "log-Sobolev"? no — hyphen
  is a boundary, so use `sobol[^e]` or check titles first, which is
  what actually settled it).
- Friction: moonshots 155/157 were title-only/in-flight in parallel
  lanes at read time, so distinctness vs those rests on their titles
  (155 = Gaussian process, read directly). Title-first writing worked
  as intended here.
- No tooling friction: `crack4.py` exact helpers imported cleanly;
  full test (3 exact box scans + 500k Halton points) ran in ~14 s.
