# swarm119 moonshot152 (swarm117 series) — Shearer entropy lemma / Loomis–Whitney / Brascamp–Lieb projection bounds for the missing generator

Status: **KILLED** (cheap exact test + direction argument). No Lean/GHA/git.
delta_paid=0, closes=0. Nothing here touches saturation, cond2, or Coleman fusion.

## Distinctness

Checked titles of swarm117 moonshots 1–151 (147/150 present; 149/151 in
flight in other lanes) and theories/theories2 (B1–B50): no Shearer /
Loomis–Whitney / Brascamp–Lieb entry. Nearest neighbours are different
mechanisms: 31 LLL/Moser–Tardos entropy *compression* (constructive
avoidance), 61 Delsarte LP code bound, 89 hypergraph containers,
96 Ehrhart lattice counting, 129 hypercontractive smoothing. Shearer is
an entropy/projection *upper* bound on a survivor set — that direction
is exactly what kills it below.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim): t12 6/7,
t17 4/5, t18 10/11, C19 5/6. A missing generator should have a Mumford
representative `u` (monic, `v^2 ≡ f_t mod u`) somewhere in a coefficient
box. Let `S` be the survivor set in the box. Shearer's lemma: if subsets
`A_i` of coordinates cover each coordinate `k` times, then
`|S|^k ≤ ∏ |π_{A_i}(S)|` (Loomis–Whitney is the axis case;
Brascamp–Lieb the continuous analogue). Hope: bound `|S|` below the
count already accounted for by known orbit divisors, forcing either a
contradiction (box/height assumption wrong) or — via a coset version —
emptiness of the missing coset's box, i.e. a certificate that no small
representative exists, sharpening where the search must go.

## Cheap exact test (degree-2 box, |a|,|b| ≤ 200)

Reused `drafts/crack4.py` (`remainder_mod_quad`, `solve_v`,
`verify_divides`, all exact; every hit re-verified by division).
`u = y^2 + a y + b`, box `401^2 = 160801`, at three gap slices:

| t | exact \|S\| | S | \|π_a(S)\| | \|π_b(S)\| | Shearer π_a·π_b |
|---|----|----|----|----|----|
| 12 | 2 | (-1,1),(1,1) | 2 | 1 | 2 |
| 17 | 1 | (1,1) | 1 | 1 | 1 |
| 18 | 2 | (-1,1),(1,1) | 2 | 1 | 2 |

So with *exact* projections Shearer is tight — and useless: computing
`π_a(S)` ("for which `a` does some `b` survive?") is the search itself.
The inequality only repackages enumeration; it produces no `u`, no span
vector, and no certificate cheaper than the box scan that fed it
(~2 s/slice here, but the real boxes are degree ≤ g = t-1, where the
scan is the whole problem).

The only non-circular input is *local* projections: residue pairs
`(a,b) mod m` for which some `(c,d) mod m` satisfies
`(2cd - a c^2, d^2 - b c^2) ≡ f_t mod (y^2+ay+b) (mod m)`, brute-forced
exactly. Results:

- Marginal projections are **full**: for m ∈ {5,7,11,13} at t=12,17,18,
  every `a mod m` and every `b mod m` occurs in a locally-good pair.
  So any Shearer family using single-coordinate (or marginal) subsets
  gains exactly 0 bits.
- Joint densities ρ_m = |locally-good|/m²: t12: ρ = 1, 1, 0.440, 0.878,
  0.314, 0.757 for m = 2,3,5,7,11,13 (ρ_2 = ρ_3 = 1: `c=0` solutions
  exist for every `(a,b)`); t17: 1, 0.667, 0.320, 0.510, 0.339, 0.438;
  t18: 1, 0.889, 0.400, 0.776, 0.471, 0.686.
- CRT coordinates for distinct moduli are independent, so Shearer over
  modulus-blocks collapses to the ordinary sieve-density product:
  bound `160801 · ∏ρ_m` (m ≤ 13) = **14768** (t12), **2597** (t17),
  **14337** (t18), versus actual `|S|` = 2, 1, 2. That is 3–4 orders of
  magnitude short of the `< known-count` threshold needed to exclude
  even one new degree-2 generator — and it is precisely the prime-screen
  sieve already in use, with no Shearer surplus. Overlapping-subset
  families cannot help: the overlaps are the full marginals above.

## Why no repair

1. **Direction mismatch (decisive).** The gap is an existence/span
   statement in `F_2^{kerDim}`: produce a class outside the known
   span, or prove saturation. Shearer only upper-bounds a survivor
   count. Even a perfect bound `|S| ≤ known` proves the box contains
   *no* new representative — a negative about the box, not a generator.
   Contrapositive use needs a proven lower bound "the missing class has
   a representative in this box" (a height bound), which is exactly the
   owed saturation input. Circular.
2. **Degree ceiling.** Degree-2 emptiness would not close anything:
   representatives may need Mumford degree up to `g = t-1` (t9's D1 had
   degree 8). In higher degree the box is `(2B+1)^g`-scale, local
   marginals stay full by the same `c=0`-type solutions, and the
   sieve-density product is even further from `< 1` new survivor.
3. **No algebraic content.** Shearer sees only the combinatorics of
   `S`; it cannot distinguish span membership, so it cannot pay
   delta_class, discharge cond2, or feed Coleman fusion even if the
   numerics worked.

Residual value: none beyond confirming the degree-2 survivors at
t12/t17/t18 in |a|,|b| ≤ 200 are exactly the cyclotomic `(±1,1)` /
`(1,1)` points (consistent with `drafts/mumford_gap.py` expectations).
Do not dispatch follow-ups.

## Friction footer

- Friction: moonshot numbering is racy across lanes (149 is a TODO
  title, 151 empty at read time) — distinctness had to be checked
  against titles only, with two in-flight unknowns. Smallest fix:
  lanes write the title line first (as instructed here); that already
  works when followed — 149/151 are the counterexamples.
- Friction: none in tooling; `crack4.py` exact helpers imported cleanly
  and the whole test ran in ~8 s. Reusing prior exact machinery instead
  of re-deriving `f_t`/Mumford conventions is what made this cheap.
