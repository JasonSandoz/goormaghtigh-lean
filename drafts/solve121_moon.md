# Solve121 moonshot (lane9) — structured-u (binomial / scaled-cyclotomic / large-height quadratic & cubic lines) at C19: KILLED

Verdict: **KILLED** for exactly the pre-registered spaces below
(exact test `drafts/solve121_moon.py`, log
`drafts/solve121_moon.log`, EXIT:0, 186.3s). Not progress: H2
OPEN, C19 span **5/6 → 5/6**, gap `c5+c6=1` still missing,
`isoUsed=1, kerDimUpper=7, delta_paid=0, closes=0, GRH=1`.
No commit/push, no local Lean; only `drafts/solve121_moon.*`
written.

## Distinctness (avoiding killed 1–244, and 245–249)

Not 239–241 (v-first coefficient boxes), 240 (quadratic-field
v), 242 (Eisenstein norm sieve on A·B — different norm, different
object), 243 (continued fractions), 244 (ℓ-saturation), 245
(rational v=a/b), 246 (q-saturation), 247 (Richelot), 248
(audit), 249 (ℓ-isogeny character, in flight elsewhere). Grep
for binomial/scaled-cyclotomic u and for quadratic-line
`u=(y-r)^2-c` over `drafts/moonshot*.md`, `drafts/theories{,2}/`:
no prior lane. Mumford dense boxes on record stop at deg2
`|a|,|b|≤200`, deg3≤16, deg4≤8, deg5≤3 (`mumford_gap`, run
unadjudicated); sparse deg17 w7 is exhausted (crack102). This
lane instead uses u families where the geometric sum
`f(y)=1+4y+…+4y^37` collapses (binomial/scaled-cyclotomic
relations), resp. 1-parameter lines where a norm-Legendre sieve
reaches height 10^6 — far outside every coefficient box, at the
price of being thin families.

## Angle and spaces (whole, pre-registered in script)

Monic `u`, deg≤18, `v^2=f mod u` with `v∈Q[y]` gives a rational
divisor class `D_u`; raising iff `φ=c5+c6=1` (kernel indices
4,5, asserted 0 on D0+orbit base, kerDim=6). Necessary:
`Norm_{Q[y]/(u)}(f mod u)` a rational square. Arms:

- **A** Irreducible factors over Z of `y^k-c`, `k=2..60`,
  `c∈[-8,8]\{0}`, deg≤18 (287 candidates; `c=1` = orbit
  controls), plus monic scaled cyclotomics
  `r^{-φ(k)}Φ_k(ry)`, `r∈{2,3,1/2,1/3,3/2,2/3,-2,-1/2}`,
  `k=3..48`, `φ(k)≤18` (191). Total 478.
- **B** Quadratic lines `u=(y-r)^2-c`, `r∈{-3,…,3}`,
  `c=1..10^6` nonsquare (6,993,000 tested). Norm-Legendre
  sieve: `N(c)=Norm(f mod u)` a square in Z ⇒ `(N(c)/p)≠-1`
  ∀p; `N(c) mod p` depends only on `c mod p`, computed for all
  residues vectorised, odd primes `p≤97`. Survivors exact-tested
  (norm square + `crack4.solve_v` trace conditions + own
  division `u|v^2-f`).
- **C** Cubic line `u=y^3-c`, `c∈[-10^5,10^5]\{0}`, c not a
  cube (199,906 tested), same sieve (det of mult-by-w mod p).

Criterion pre-registered: LIVE iff exact-verified hit with
φ=1; KILLED for these spaces iff none. Outside-ambient hits
(kernel coords None) counted separately as anomalies: 0.

## Result

Arm A: 6 norm-pass of 478. Hits (each ±v, own division
asserted, φ scored): `u=Φ_5, v=1+2y` (orbit, φ=0);
`u=Φ_14=[1,-1,1,-1,1,-1,1], v=1+2y^2+2y^4` (known D14, φ=0);
`u=Φ_7, v=1+2y` (orbit, φ=0). The other three norm-pass have
no v: `u=Φ_19` and `u=Φ_38` (deg18, `f mod u` constant,
norm a square but constant not a square in `Q(ζ_19)` — unique
quadratic subfield `Q(√-19)`, criterion asserted in-script;
cross-checked once in PARI `nffactor` for `x^2+3` over Φ_38:
irreducible), and scaled `Φ_5(3y)/81` (deg4, exact
reconstruction empty). Arm B: sieve left 3 alive of 6,993,000,
0 exact norm-pass, 0 hits. Arm C: 0 alive, 0 hits.

Controls: t18 `Φ_3, v=2y+1` exact hit through same stage,
mutated v rejected by division; sieve norm mod p equals exact
norm mod p on samples (arms B and C, p∈{3,7,31,97}); sieve-alive
⊇ exact norm-square c≤2000 at r=0 (both empty — vacuous, hence
the mod-p equality calibration is the load-bearing one);
orbit Φ_5/Φ_7 positive controls present with φ=0.

Ceiling: absence in these thin structured families proves
nothing about general u (deg≤18, large coefficients), other
binomial heights `|c|>8`, `k>60`, quadratic lines with
half-integer r or `c>10^6`, or cubic lines beyond `y^3-c`.
Span, iso, saturation, Coleman, delta_class debts unchanged.

```
RESULT solve121_moon armA_candidates=478 armA_norm_pass=6 armB_tested=6993000 armB_alive=3 armB_norm_pass=0 armC_alive=0 armC_norm_pass=0 hits=6 raising=0 anomalies_outside_ambient=0 c19_span=5/6->5/6 isoUsed=1 kerDimUpper=7 delta_paid=0 closes=0 grh=1 verdict=KILLED
EXIT:0 elapsed=186.3s
```

## Friction footer

- Trouble: first run timed out at 900s in arm A —
  `mumford_gap.reconstruct_v` enumerates 2^m sign patterns,
  unusable at deg18 norm-pass candidates (Φ_19/Φ_38, where
  `f mod u` is constant and norm is automatically a square).
  Rule: never call `reconstruct_v` above deg10; constant-w
  cyclotomic cases go through the quadratic-subfield criterion
  (fail loud otherwise), as now in-script.
- Trouble: Fraction Gaussian-elimination norm was a second
  bottleneck at deg18. Fix: scaled-integer Bareiss
  (`det_int`) norm, exact for rational u. Rule: norm filters
  at deg≥12 use fraction-free determinants, not Fraction GE.
- Trouble: `cyclotomic_poly` returns an expression, not a
  `Poly` — wrap before `all_coeffs()`. Also PARI `nffactor`
  needs field variable of lower priority than the polynomial
  variable (`z` for field, `x` for poly) or it errors.
- Guessed: nothing in the verdict; family choices (k≤60,
  |c|≤8, height 10^6/10^5) are judgement, stated whole above.
