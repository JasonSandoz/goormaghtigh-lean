# lane130c — moonshots 277–281: 277 KILLED, 278 LIVE_PER_Y, 279 KILLED_AT_BUDGET, 280 LIVE_TORSION_ZERO, 281 LIVE

**Verdict first: closes=0, H2 OPEN, span 5/6→5/6,
delta_paid=t9 only, Coleman promotions=0, judgement
~86%/~60% unchanged.** Strongest result is 281: the C19
fake-Selmer local-image sieve over **all 64** kernel cosets
(265 did only the 32 missing-coset classes) leaves exactly
the two known-point cosets `{0, d0}` — modulo the GRH kernel
identification / delta_class still owed, and with the
`2J(Q)`-coset consumption still owed. That is real narrowing,
not closure: no sixth generator, saturation/Coleman/delta
unchanged. 278 exactly eliminates 16 of 29 even `y≤60` for
all `t≥2` by a per-y Pell-orbit argument (no uniform bound
in y). 280 proves `J_t(Q)_tors=0` at t=17,18,19 (negative
elimination). 277 and 279 killed as stated. Exact test
`drafts/lane130c_moonshots277_281.py`, log
`drafts/lane130c_moonshots277_281.log`, **EXIT:0, 27.2s**.
No commit/push/local Lean/Magma; only `drafts/lane130c_*`
written. Caps frozen.

Equation: `x²+x+1=R_{2t}(y)=1+y+…+y^{2t−1}`, y even;
slice `X²=f_t(y)=1+4(y+…+y^{2t−1})`, `X=2x+1`. C19: t=19,
genus 18, kerDim=6 (solve121 export, isoUsed=0,
kerDimUpper=6, GRH=1), known span 5/6, gap `c5+c6=1`.

## 277 — cyclotomic-refined Eisenstein sieve: KILLED

`R_{2t}=∏_{d|2t,d>1}Φ_d(y)=Norm_{Q(ω)}(x−ω)`. Moonshot242
used the coprime two-factor split `R_t(y)·(y^t+1)`, each
factor an Eisenstein norm. Refinement tested: each `Φ_d(y)`,
after stripping primes shared with other cyclotomic factors,
must itself be a norm (`p≡2 mod 3` to even exponent).
Census t=3..19, y even ≤400, bad primes p∈{5,11,17,23,29,41}:
**tested=3400, two-factor kills=2355, cyclotomic extra
kills=0**. Independent checks: `∏Φ_d=A·B`, `gcd(A,B)=1`,
`Φ_d` by Möbius vs recursion (y≤20). Mutation
`Φ_10→Φ_10+2` at t=5 creates 11 extra kills, so the test
discriminates. Explanation: a bad prime dividing one `Φ_d`
to odd exponent and no other factor is already seen by the
two-factor condition; shared primes are exactly the stripped
ones. Do not re-run cyclotomic refinement over 242 at these
primes.

## 278 — exponential-Pell orbit obstruction (fixed y): LIVE_PER_Y

`(2y^t)²−(y−1)X²=3y+1`. For fixed even y, generalised Pell
`U²−(y−1)X²=3y+1`; `t≥2` forces `y²|U`. All solutions are
generated from seeds in the fundamental domain
`√C ≤ U+X√D < √C·ε` (C=3y+1, D=y−1, ε = norm-1 fundamental
unit; seed bound `U≤√C(ε+1)/2`, domain tested exactly via
`α·ε⁻¹`, no floats load-bearing) by powers of ε, so the
orbit mod `y²` is exactly periodic and decidable per y.
D-square y (10,26,50) by divisor enumeration of
`(U−aX)(U+aX)=C`. Result, even y=4..60 (29 values):

- **orbit never hits `U≡0 mod y²`** (eliminated for all
  t≥2): y ∈ {6,8,10,22,24,26,30,32,40,46,50,60}
- **no Pell solution at all**: y ∈ {18,28,38,48}
- orbit hits (survives this test): y ∈
  {4,12,14,16,20,34,36,42,44,52,54,56,58}

So **16/29 even y≤60 are exactly eliminated for t≥2**
(t=1 squares at y∈{6,12,20,30,42,56} are small solutions
outside the H2 range, recorded not hidden). Independent
check: brute-force solutions U≤200000 equal seed-orbit
generation exactly for y≤30. Mutation C→C+2 changes the
non-hit count 16→29. Ceiling: seed bound grows with the
regulator ε (already ε≈132498 at y=54, astronomically
larger sporadically), so no uniform bound in y and no
closure — a per-y eliminator / sieve component only.

## 279 — Runge sandwich for square y=z²: KILLED_AT_BUDGET

`√f_t(z²)=P_t(z)+2a_t/z+O(z⁻³)`, `P_t` the polynomial part
of the Laurent expansion (t=19: a_t≈0.128585, denominator
period `2^33`). Exact sandwich census z even ≤2000:
`P²<f(z²)<(P+3/(10z))²` (z≥4; z=2 direct), no squares.
But `frac(P_19(z))` approaches 1: over even z≤65536,
`1−max frac = 1.983e-05` at z=36222, implying any Runge
z-bound exceeds 12966 and keeps growing with the search
range, with full period `2^33`. Mutation (f coeff 4→5)
changes a_t. Killed as a practical uniform sandwich; not
disproved as a finite bound in principle. Square-y remains
covered only by the general route.

## 280 — Jacobian torsion screen t=17,18,19: LIVE_TORSION_ZERO

`#J_t(F_p)=P_p(1)`, `P_p` = PARI `hyperellcharpoly`, good
p≤7 (t=18: p=3 bad, p=5,7 used). Checks per (t,p): degree
2g, constant `p^g`, functional-equation symmetry, trace vs
brute-force `#C_t(F_p)`. Gcds: **t=17: 8, t=18: 8, t=19: 16**
— all 2-powers, so `J_t(Q)_tors` is a 2-group (reduction
mod good odd p is injective prime-to-p). `J_t[2](Q)=0`:
rational 2-torsion = rational Weierstrass points, `f_t` has
no rational root (candidates ±1,±1/2,±1/4 checked exactly),
degree odd. Hence **`J_t(Q)_tors=0` for t=17,18,19**.
Ceiling: removes torsion-coset ambiguity for
saturation/Coleman bookkeeping; no rank, span, delta or
Coleman progress. (Probe note: p=13 charpoly at t=19 timed
out >120s under load; p≤7 already suffices — do not extend
p for this screen.)

## 281 — fake-Selmer sieve on all 64 C19 cosets: LIVE

265 excluded the 32 missing-coset classes (`c5+c6=1`) at
p=7. Here the same local-image machinery
(`Λ_p(c)` from `Res(g_i,β_{e_j})`, `μ_p(C(Q_p))` incl.
Weierstrass and infinity disks, β_c explicit from the
solve121 export) is run on **all 64** kernel cosets,
p≤200, 44 primes used, calibration `Λ_p(d0)=μ_p(0)` at
44/44, resultant-primary independent recomputation at p≤7
(β reduced mod the monic factor first, per lane130_1 trap),
mutation bit-flip breaks calibration.

**Survivors: exactly `{[0,0,0,0,0,0], [1,0,1,0,0,0]=d0}`**
— 62/64 killed, last kill at p=109, 24 survivors after p=7.
I.e. the fake-Selmer set (inside the exported kernel) is
exactly the known points ∞ and y=0. Modulo the GRH kernel
identification / delta_class and `J(Q)/2J(Q)→Selmer`
injectivity, a rational point satisfies
`[P−∞] ∈ 2J(Q) ∪ (D0+2J(Q))`.

Ceiling, whole: this does **not** close C19. Still owed:
delta_class/GRH kernel ID at C19 (a point whose true Selmer
class lies outside the exported kernel is not addressed),
consumption of the two surviving `2J(Q)` cosets
(cond2/Coleman/MW-sieve re-pointing — theory audit owed,
as flagged in 265/lane130_1), sixth generator for
saturation/Coleman log-span (still 5/6), assembly.
`delta_paid=0` at C19, promotions=0, closes=0.

```
277 tested=3400 twofactor_kill=2355 cyclo_extra=0 mutation_extra=11 verdict=KILLED
278 y_even=4..60 orbit_no_y2_hit=[6, 8, 10, 22, 24, 26, 30, 32, 40, 46, 50, 60] no_pell_solution=[18, 28, 38, 48] orbit_hit=[4, 12, 14, 16, 20, 34, 36, 42, 44, 52, 54, 56, 58] t1_square=[6, 12, 20, 30, 42, 56] mutation_nonhit=29 verdict=LIVE_PER_Y
279 t=19 denom_period=2^33 a_t=0.128585 maxfrac_gap_z<=65536=1.983e-05 at z=36222 implied_z_bound>12966 sandwich_census_z<=2000=PASS mutation_a_t_changes=1 verdict=KILLED_AT_BUDGET
280 gcd_JFp={17: 8, 18: 8, 19: 16} J2Q=0 verdict=LIVE_TORSION_ZERO
281 pmax=200 primes_used=44 calib_d0=44/44 survivors=[[0, 0, 0, 0, 0, 0], [1, 0, 1, 0, 0, 0]] killed=62/64 last_kill_p=109 survivors_after_p7=24 verdict=LIVE
RESULT lane130c_moonshots277_281 m277=KILLED m278=LIVE_PER_Y m279=KILLED_AT_BUDGET m280=LIVE_TORSION_ZERO m281=LIVE span=5/6->5/6 delta_paid=t9_only promotions=0 closes=0 grh=1 elapsed=27.2s
EXIT:0
```

## Friction footer

- Slowed: 278 first assert wrongly assumed t=1 nonsquare
  (y=6: 1+4y=25, genuine small solution) — record t=1
  squares explicitly in per-y eliminators. 279 sandwich
  constant 3/10 fails at z=2 only (remainder c≈0.340 there,
  ≤0.274 for z≥4) — census from z=4, z=2 direct.
- Probe waste: gp charpoly at p=13/t=19 >120s and an
  exact-Fraction Runge max-frac scan both timed out under
  shared load; modular frac arithmetic and p≤7 (already
  sufficient for the gcd) fixed both. Rule: cap charpoly
  screens at p≤7 for genus≥16 unless the extra prime is
  load-bearing; never materialise exact P(z) for frac scans.
- Guessed: nothing numeric. 281 known-span coords are not
  used (all 64 cosets sieved directly from export β_c), so
  no crack33 provenance debt in this lane; kernel ID/GRH
  debt is explicit in the ceiling.
- Rule that would help: fake-Selmer scripts should sieve
  all kernel cosets by default, not only the missing coset
  — the known-span half cost nothing extra and gave the
  `{0,d0}` statement. Measure: next fake-Selmer lane's
  RESULT quotes survivors over the full kernel.
