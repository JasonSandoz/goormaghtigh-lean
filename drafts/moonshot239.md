# Moonshot239 — non-Mumford v-first / pullback divisor hunt: LIVE at t12 (span 5/7→7/7), KILLED at C19 in this space

Verdict: **LIVE** (t12 missing generators found, exact-verified);
C19 arm **KILLED** for the searched v space. Script
`drafts/moonshot239.py`, log `drafts/moonshot239.log`, EXIT:0,
59.2s. No commit, no local Lean. H2 OPEN, `delta_paid=0`,
`closes=0`, GRH=1, C19 `isoUsed=1, kerDimUpper=7` unchanged.

## Angle and search space (new, stated whole)

Not a Mumford-u box. Fix v, factor `v²−f_t` over Z (PARI batch);
every distinct irreducible factor u gives a rational divisor
class `D_u`, `[u, v mod u]`, with u unrestricted in degree and
coefficients (resultant/norm side). `f_t = 1+4y+…+4y^(2t−1)`.

- A: `v = 1+2w`, w ternary, deg w ≤ 8 — 19,683
- B: `v = 3+2w`, w ternary, deg w ≤ 7 — 6,561
- P: covering pullback `v = 1+2w(φ(y))`, w ternary,
  φ ∈ {y²+y, y²−y, y²−1} deg w ≤ 4, φ = y³ deg w ≤ 3 —
  752 new after dedupe

Union **26,996 v** (v∼−v already quotiented), factored at both
C19 and t12. Parity shape motivated by known v (orbit
`1, 2y+1, 2y^k+1`; D14 `1+2y²+2y⁴` ∈ A as positive control;
crack20/C25 odd constant, even higher coeffs). Disjoint from
banked v-first spaces (mumford_gap sparse/quad/linear; crack18
dense deg≤4, half-integer deg≤3, trinomials k≤8; R4 repunit
sums; t12 sparse rings + cubic/quartic) except the
low-degree/sparse calibration subset: dense ternary w of
degree 5..8 and the pullback arm are new.

Scoring via annihilator functionals of the known span realised
as exact F2-linear functionals of the P2 local square-class
log (C19 φ=c5+c6; t12 annihilator basis
`[0,0,0,0,1,0,0], [0,0,0,1,0,1,0]`), fast scaled-integer
local log validated against `Slice.coords_of_beta`, full kernel
coords recomputed for every raising hit, big factors (deg>g)
scored via `div(X−v)=0` relation with direct-score sample
validation, every distinct u exact-verified `u | v²−f_t` by own
integer division. GP-trivial v (no factor deg≤2t−2 except y)
provably cannot raise (relation + φ(D0)=0).

## Result

```
RESULT moonshot239 v_space_union=26996 A=19683 B=6561 P_new=752 t19_tested=26996 t19_nontrivial=20480 t19_distinct_u=20484 t19_raising=0 t19_span=5/6->5/6 t12_tested=26996 t12_nontrivial=21181 t12_distinct_u=21188 t12_raising=40 t12_span=5/7->7/7 verdict=LIVE isoUsed=1 kerDimUpper19=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=59.2s
```

**t12: 40 raising factors**, annihilator types (1,0) and (1,1)
both present, so known span in the computed GRH-conditional
kernel goes **5/7 → 7/7** (full). Smallest exact-verified hits
(coeffs low→high; independently re-verified by sympy remainder
= 0, full Slice coords, rank recompute):

| u | v | kernel coords | φ |
|---|---|---|---|
| `[1,-1,1,-1,1,-1,1]` (=Φ₁₄) | `[-1,0,-2,0,-2]` | `[1,0,0,0,1,1,1]` | (1,1) |
| `[1,2,2,1,1]` | `[-5,-4,6,14]` | `[0,1,0,0,1,0,0]` | (1,0) |

Together with orbit+D0 base (rank 5) these two alone give rank
7. All 40 hits with u+v+coords are in `drafts/moonshot239.log`.
Note Φ₁₄/D14 at t12 was not in the known t12 base (D14 was
only adjoined at C19); dense-ternary-w v-first had not been run
at t12.

**C19: 0 raising** among 20,484 distinct factors; span stays
5/6, `c5+c6=1` still missing. This kills only this v space
(deg w≤8 ternary parity shape + pullback arm) as C19 producer.

## Ceiling / what it does not buy

t12 span-full is inside the computed (GRH-conditional) kernel
only. Still owed at t12: saturation of the enlarged Γ,
enlarged-Γ cond2 row (now a vacuity candidate per
swarm116_t12_P4_spec), Coleman fusion, delta_class. C19
unchanged: iso discharge, saturation, Coleman, delta_class.
`delta_paid=0, closes=0`. No leaf closes; H2 open. Parent fold:
t12 generator bank / STATUS span 5/7→7/7 and cond2-vacuity
dispatch are main-agent decisions, not done here (scope
239 only).

## Friction footer

- Slowed by: PARI stack overflow on the single embedded
  26,996-vector literal (first run EXIT:1, nothing banked);
  chunked embedding 2,000/chunk + `parisize 200M` fixed it.
  Full `Slice.coords_of_beta` ~80ms/u × ~20k distinct factors
  was the real pricing risk; annihilator-functional + fast
  local log brought scoring to ~3s/slice.
- Guessed: nothing load-bearing; annihilator basis, functional
  derivation, fast-vs-Slice local coords, D14 control, mutation
  (v constant +1 fails division), relation asserts and
  raising-hit full coords are all asserted in-run; smallest
  hits re-verified independently post-run.
- Rule that would help: v-first lanes must price
  distinct-factor scoring (not just factorisation) and state
  the GP-trivial exclusion proof before skipping groups;
  embed GP batch inputs in chunks ≤2,000 vectors.
