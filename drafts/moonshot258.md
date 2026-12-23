# Moonshot258 — cubic-field point trace at C19: KILLED

Verdict: **KILLED** for the searched space, exactly
(`python3 drafts/moonshot258.py`, EXIT:0, 15.5s, log
`drafts/moonshot258.log`). Not progress: H2 OPEN, closes=0,
delta_paid=t9 only, fields=6, promotions=0, C19 span **5/6 → 5/6**,
gap c5+c6=1 still missing, GRH=1. No commit/push/dispatch/local
Lean/Magma; only `drafts/moonshot258.{py,md,log}` written.
Numbering: filename was free; lane128_10 inventory earmarked 258
for the lane125_10 mod-4 duplicate — collision flagged, task
numbering followed. 257 Teichmüller Coleman (lane128_10) untouched.

## Mechanism and distinctness

Points on C19: X²=f(y), f=1+4y+…+4y³⁷, over pure cubic fields
K=Q(θ), θ³=m, m∈{−3,−2,2,3,5,7,10,19}, y=a+bθ+cθ²,
|a|,|b|,|c|≤80. A square f(y)∈K gives a cubic point whose Galois
trace divisor is rational with Mumford u=minpoly(y) (degree 3,
coefficients to ~10⁶), v quadratic interpolating X. φ=c5+c6=1
would be the missing generator.

Distinct from 256 (quadratic-field points, deg-2 u), 240
(quadratic-v norm/trace), 239/241/245/251-reciprocal/252-mod4
(rational v-first), orbit divisors (u=Φ_d), and deg-3 u-boxes
(H≤200 in the territory ledger; our u coefficients reach ~10⁶).
Grep `cubic point|cubic-field` over drafts/*.md + theories{,2}:
no prior cubic-point lane. A halving/division-point variant was
considered and discarded pre-run as vacuous: δ(2D)=0 plus the
coords basis forces any half of the known span back into it.

## Pre-registered gate (in script docstring, before running)

LIVE iff a genuine ((b,c)≠(0,0)) hit has φ=1, controls pass, span
recompute 5/6→6/6; KILLED iff none. Controls (all PASS, asserted):
ring mult vs naive polynomial arithmetic, norm vs
multiplication-matrix determinant, planted-square sqrt recovery
(m=2,5,−3), non-square θ rejection, calibration f(0)=1 / f(1)=149
/ f(−1)=−3, base span rank 5 with φ=0 on all base rows
(kerDim=6 recomputed via Slice), sieve mask contains origin,
a=0 calibration hit in every field.

## Exact computation

Sieve (no false negatives): N(f(y)) square in Z ⇒ N(f(y)) mod p
QR-or-0; residue masks exact in F_p[θ]/(θ³−m), p∈{5,…,43}
(12 primes), broadcast over the 161³ grid per field. Survivors:
exact integer f(y), exact norm A³+mB³+m²C³−3mABC, isqrt;
norm-square survivors rechecked by determinant norm and exact
sqrt in K (sympy factor of x²−α over K, coefficients verified by
exact squaring). Any genuine hit would get u∣v²−f exact division,
Slice kernel coords, φ, span recompute — none occurred.

```text
RESULT moonshot258 fields=8 grid=161 tested=33386248 sieve_survivors=14615 norm_square=8 calib_hits=8 genuine_hits=0 genuine_phi1=0 span=5/6->5/6 verdict=KILLED isoUsed=0 kerDimUpper=6 delta_paid=0 closes=0 grh=1
EXIT:0 elapsed=15.5s
```

The 8 norm-square survivors are exactly the a=b=c=0 calibration
point in each field. This kills pure-cubic point trace at
H≤80 for the 8 fields as a C19 producer; it says nothing about
larger H, non-pure cubic fields (e.g. cyclic cubic), denominators
in y, or degree ≥4 point trace.

## Friction footer

- Trouble: sympy `Poly(fac, x)` / `Poly(fac, x, extension=θ)` both
  raise on factors with CRootOf coefficients (two failed control
  runs, no grid executed); extraction via `fac.coeff(x,1/0)` works.
- Rule: extract algebraic-factor roots with `.coeff()`, never
  re-wrap sympy algebraic factors in `Poly(...)`; verify extracted
  sqrt by exact squaring in own arithmetic (done, asserted).
- Sieve broadcast via np.tile+slice was far faster than priced
  (15.5s total vs 600s cap); future point-trace lanes can price
  H≈200 cubic / wider field lists inside the same cap, but this
  lane's frozen H=80 gate was not moved after seeing the result.
