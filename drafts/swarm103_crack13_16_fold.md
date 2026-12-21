# swarm103 fold: crack13–16 + orbit_coords (orbit-divisor span)

Read-only fold, 2026-12-21. Sources: headers, embedded findings, friction
footers and RESULT-print code in `drafts/crack13.py`, `crack14.py`,
`crack15.py`, `crack16.py`, `orbit_coords.py` (plus `orbit_cond2.py` header
for the cond2 consequence). No reruns. Caveat: no RESULT log files for
crack14/15/16 are banked in `drafts/`; their verdicts below are reconstructed
from embedded findings/friction/asserts in the scripts, not from stored
stdout. crack13 and orbit_coords findings are stated in-header.

## Consolidated verdict

Baseline (crack4 families A/B/C, coords by crack13 split-prime Legendre
functionals and independently by orbit_coords dyadic local log + exported
pairing matrix; D0 calibration and mutation controls pass in both):

| slice | span{D0,orbit}/kerDim | gap |
|---|---|---|
| t17 | 3/5 | 2 |
| t18 | 9/11 | 2 |
| C19 | 3/6 | 3 |
| calibration t7 / t8 / C13 | 1/1, 3/3, 2/2 (saturated) | 0 |

sigma rank = span dim at each target (crack13), i.e. sigma is injective on
the known span (cond1 shape for the enlarged Gamma).

Enlargement searches, all exact, all targeting the gaps:

- crack13 extended binomial `v=a y^k+b`, d≤160, k≤30, |a|,|b|≤4: no new d
  at any target. Kill K2 fires (no saturation).
- crack14 sparse trinomials `v=a y^k+b y^l+c` (+binomials, v=1), all d with
  phi(d)≤2t−2, exact residue mod Phi_d + exact division re-verify; Sage
  `is_square(f_t(zeta_d))` cross-check for phi(d)≤36 gave identical d-sets
  at t17/18/19. So no non-sparse sqrt was missed in that phi range.
- crack15 general v: pure orbits m≤600 (norm-square filter +
  PARI nfeltissquare, phi≤72), shifted orbits y=zeta_m+c and scaled
  y=c·zeta_m (m≤240, phi≤60), exact `u | v^2−f_t` verification, coords via
  crack13. One new divisor: **C19, m=14, v=−(1+2y²+2y⁴)** (friction footer;
  invisible to binomial search, though it is a crack14-shape trinomial).
  Span gain at C19 only.
- crack16 general-v screen d=2..360 (Legendre(f_t(r)/p) at split primes
  p≡1 mod d, ≥3 kill witnesses, 64-prime confirmation; controls: known
  families survive, f+2 mutation kills d=3 at t17). Same new survivor
  d=14 at t19, explained as a family: t≡5 mod 7 (t=5,12,19,26 verified by
  exact division `Phi_14 | v²−f_t`, v=1+2y²+2y⁴; t=20 mutation fails).
  Pattern screen t=4..22 found no other new family.

Net enlarged span (D14 coords outside the old span, per crack15 "span gain"
and crack16 span-grew promotion logic; the +1 is inferred from those
embedded statements, not a banked RESULT line):

| slice | enlarged span/kerDim | gap |
|---|---|---|
| t17 | 3/5 | 2 |
| t18 | 9/11 | 2 |
| C19 | 4/6 | 2 |

Kill accounting per pre-registered criteria: crack13 K2, crack14 K2,
crack15 K2 all fire (no target saturates) — dead as closure routes.
crack16's criterion was weaker (pass = any span growth): D14 grows C19, so
it passes as a generator hunt, still not saturation. orbit_coords is not a
closure claim; it banks coords for all slices t=3..19 (t9 coords for
d=3,5,9 honestly missing — exported t9 kernel defective, local span 4=kerDim;
that is the known cond1 defect, re-exposed, not new).

## Live vs dead

- DEAD: further cyclotomic orbit divisors at t17/t18 in every searched
  shape/range (binomial, sparse trinomial phi≤2t−2, general phi≤36
  cross-checked, pure m≤600, affine shift/scale, screen d≤360). Same at
  C19 beyond D14. Do not re-staff cyclotomic searches at these targets
  without a genuinely new orbit shape.
- BANKED/live generator: D14 at C19 (family t≡5 mod 7). Rank lower bounds
  via dim J(Q)/2J(Q) image (J[2](Q)=0): t17 ≥3, t18 ≥9, C19 ≥4 — up from
  Gamma=<D0> pricing by 2/8/3 dimensions. Coords see only the mod-2 image;
  independence in J(Q)⊗Q and saturation of Gamma remain owed.
- LIVE remaining gap: 2 dims at each of t17/t18/C19. Filling them needs
  non-cyclotomic known generators, or accepting the gap and paying the
  quotient side (cond2 q-set / Cassels–Tate on the 2-dim quotient).

## delta_paid / closes accounting

delta_paid=0, closes=0 for every script (crack13/14/15/16, orbit_coords),
GRH labels unchanged. Coords live in the GRH-conditional computed kernel;
exhibiting known classes does not bound the ambient class group, so
delta_class (BDDF deficits 18–29 at t17/t18/C19) is untouched. No slice
closes; H2 open.

## What feeds cond2 / delta_class

- cond2: the mechanism is proved in orbit_cond2.py — if Gamma coords span
  all of F2^kerDim then pi2(Gamma)=im(sigma) and cond2 is vacuous, q not
  computed. That already pays at full-span slices (C13 2/2, t15 5/5;
  t15 halving fork moot for cond2 if labels accepted; delta_paid still 0,
  GRH/iso/completeness labels stand, no Lean row emitted there).
- At t17/t18/C19 span is not full (gap 2 each after D14), so no vacuity:
  cond2 q/halving is still owed there, but repriced — pi2(Gamma_enlarged)
  is larger, so fewer im(sigma) elements must be excluded by the q-set
  than under Gamma=<D0>. Any cond2/Coleman pricing still assuming <D0> at
  these targets is understated by 2/8/3 known dimensions. Coleman logs of
  the enlarged generators / true-annihilator assembly remain owed
  (Mumford reduction where phi(d)>g).
- delta_class: nothing feeds it. Span enlargement is orthogonal to the
  ambient class-group bound; R2/R4/R6 delta routes unchanged.

RESULT swarm103_crack13_16_fold baseline_span=t17:3/5,t18:9/11,C19:3/6 enlarged_span=t17:3/5,t18:9/11,C19:4/6 new_generator=D14@C19(t=5mod7) cyclotomic_search_dead_t17_t18=1 saturated_targets=none delta_paid=0 closes=0 grh=1 EXIT:0

Friction footer: crack14/15/16 banked no RESULT logs — verdicts had to be
reconstructed from friction footers/asserts, and the C19 4/6 figure is an
inference from "span gain", not a stored number. Rule: every crack script
run leaves its RESULT line in a file (or the header findings block) before
the swarm moves on; a fold should never have to infer a span dimension.
