# Moonshot243 — function-field continued fraction / infrastructure baby-steps at C19

Verdict: **KILLED** (exact test `drafts/moonshot243.py`, EXIT:0, 19.7s).
Not progress: H2 OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1` still
missing, `isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1`.
No commit, no local Lean; only `drafts/moonshot243.{py,md}` written.

## Distinctness

Not 230–242 (p-adic L, Weil/Tate, Brauer–Manin, height/regulator,
mod-2 Galois, S-unit, quadratic Chabauty, BDDF test functions,
Hasse–Weil/Stepanov, v-first 239–241, Eisenstein sieve 242).
Grep of `drafts/moonshot2*.md` for
`continued fraction|infrastructure|baby-step|complete quotient`
finds only lane114_moonshot228 (real continued fractions / Baker
constant, unrelated). This lane produces deterministic reduced
divisors from the continued fraction of `sqrt(F)` — no coefficient
box, no `v`-first factorisation search.

## Angle and pre-registered criterion

`C19: X²=f(y)=1+4y+…+4y³⁷`, genus 18. Substitute `z=1/y`,
`W=X/y¹⁹`: `W²=F(z)=z³⁸+4z³⁷+…+4z` (deg 38; the two points at
`z=∞` are `y=0, X=±1`). Continued fraction of `sqrt(F)` in
`Q((1/z))`: complete quotients `α_k=(P_k+sqrt(F))/Q_k`,
`P_{k+1}=a_kQ_k−P_k`, `Q_{k+1}=(F−P_{k+1}²)/Q_k`,
`a_{k+1}=⌊(P_{k+1}+sqrt(F))/Q_{k+1}⌋` computed exactly by
polynomial division `(P_{k+1}+P_0)/Q_{k+1}`, `P_0` = polynomial
part of `sqrt(F)` (deg 19, min coeff −1251984, `F−P_0²` deg 19).
Each `Q_k` is a reduced Mumford `u`-coordinate in `z`;
`u_y` = monic reciprocal of `Q_k` is the `y`-coordinate Mumford
`u` (a `z=0` root is the ramified `y=∞` point and drops out of
`u_y`, exactly compensating the degree), and
`v_y=(y¹⁹P_k(1/y)) mod u_y` was exact-checked to satisfy
`v_y²≡f (mod u_y)` for `k=2..5`. Scoring by full
`Slice.coords_of_beta` kernel coords (crack33 base, GRH-conditional
`kerDim=6`), `φ=c5+c6`, annihilator asserted `[[0,0,0,0,1,1]]`.

Criterion stated before running: **LIVE** iff some `k≤40` has
`φ=1`; **KILLED** for this cycle iff `φ=0` for all `k≤40`.
Structural risk stated up front in the script docstring:
infrastructure theory puts the reduced `D_k` in the principal
cycle, `[D_k−g∞_+]` a multiple of
`[∞_−−∞_+]=[(0,−1)−(0,1)]=−2[D0]` (since `(0,1)+(0,−1)∼2∞_y`),
so `D_k∈2J(Q)`, kernel coords `0`, `φ=0`. The computation tests
that prediction on divisors far outside every searched box
(`Q_k` coefficients reach 8,218 digits by `k=40`).

## Result

```
CF degs_Q_a_first6=[(0,19),(19,0),(18,1),(18,1),(18,1),(18,1)]
degQ_k>=2_all18=True dega_k>=2_all1=True
Q_max_digits k10=299 k25=2434 k40=8218
k=1 degQ=19 deg_u_y=18 ker=[1,0,1,0,0,0] phi=0   (= D0 coords)
k=2,3 ker=[0,0,0,0,0,0] phi=0
RESULT moonshot243 kmax=40 scored=40 ker_zero=39 phi1_hits=0
span=5/6->5/6 verdict=KILLED Qdigits_k40=8218 isoUsed=1
kerDimUpper19=7 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=19.7s
```

Every reduced step `k=2..40` has kernel coords exactly `0`
(not merely `φ=0`), confirming the principal-cycle prediction;
`k=1` (unreduced, deg `Q_1=19`) recovers `D0`. Mutation control:
`Q_5+1` breaks `Q_5 | F−P_5²`, asserted in-run; every `Q_k | F−P_k²`
asserted exact at each step.

## Structural kill (whole family, not just k≤40)

Baby-stepping changes a divisor class only by multiples of
`[∞_−−∞_+]=−2[D0]`, which is `0` in `J(Q)/2J(Q)`. Hence `φ` is
**invariant along any infrastructure cycle**: starting from a
divisor `D` over `Q` or over an extension (trace down), every
baby-step trace has the same `φ` as the starting trace. The CF
machinery therefore cannot manufacture the missing `φ=1` class
from any starting divisor that does not already have it — and
producing such a starting divisor is the original gap-1 problem.
Same argument kills Padé/continued-fraction approximants at
`y=0` and at any Weierstrass point (orbit divisor, `φ=0`).
Coefficient growth is a second, practical wall: max digits of
`Q_k` grow 299 → 2,434 → 8,218 at `k=10,25,40` (partial quotients
all deg 1, `Q_k` all deg 18 in range), so long exact cycles over
`Q` are expensive even where they could help (they cannot, per
above). Salvage: exact CF data (`P_0`, deg pattern, digit growth)
and the `φ`-invariance statement for future lane pricing;
`delta_paid=0, closes=0`, H2 OPEN.

## Friction footer

- Slowed by: coefficient explosion is the real cost (first
  exploratory run to `k=300` died on Python's 4,300-digit
  int→str limit printing `Q` coefficients, EXIT:1, nothing
  banked); `sys.set_int_max_str_digits` + never printing `Q_k`
  coefficients fixed it. Full `coords_of_beta` on 8k-digit
  `u_y` stayed ≤~0.9s/step, total 19.7s at `k≤40`.
- Guessed: nothing load-bearing; `Q_k|F−P_k²`, Mumford
  `v_y²≡f mod u_y` (k=2..5), annihilator, mutation, and kernel
  membership are all asserted in-run. The principal-cycle
  explanation is standard infrastructure theory, used only to
  interpret the exact `ker=0` outcome, not as a substitute for it.
- Rule that would help: price infrastructure/CF lanes by
  coefficient-digit growth per step (here ~+200 digits/step by
  `k=40`), not by step count; and state the `φ`-invariance of
  the cycle in the brief so CF/Padé variants at other places are
  not re-proposed as gap-1 producers.
