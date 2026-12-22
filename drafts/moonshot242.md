# Moonshot242 — separate Eisenstein-norm sieve on A=R_t(y), B=y^t+1 (mod p², p≡2 mod 3)

Verdict: **KILLED** as a closure route (sieve dimension κ≈1.5, density
only ≈0.18–0.21 at p≤10⁴, versus the e⁻³⁶ density a height-bound
closure would need). Salvage: a cheap exact pre-filter for finite
y-sweeps (4.8–7.4× thinning at p≤10⁴). `closes=0`, `delta_paid=0`,
H2 OPEN, C19 span 5/6 and iso debt unchanged. No commit, no local
Lean; inline python3 (stdlib), EXIT:0.

## Duplicate check

- `theories-h2.md` t09 §1 already noted A, B are separately
  Eisenstein norms, but only to test Bennett–Skinner/Darmon signature
  recipes; no sieve/density/height test was run.
- Moonshots 226–228 (Eisenstein/cubic reciprocity, CF forcing) use
  different mechanisms; the Jacobi(8t−3, y−1)=+1 sieve is a single
  character condition, not valuation parity at all inert primes.
- Grep `drafts/*.md` for "norm sieve": no hits. The untested sliver
  is exactly: turn separate-norm valuation parity into forbidden
  residue classes mod p² and price it against the height bound.

## The condition (exact)

H2: `x²+x+1 = R_{2t}(y) = A·B`, `A = R_t(y) = (y^t−1)/(y−1)`,
`B = y^t+1`. `gcd(A,B) | 2` (common divisor d: y^t≡1 mod d from
(y−1)A=y^t−1 and y^t≡−1 mod d from B, so d|2; verified y=2..499:
gcd values {1} at t=17,19, {1,2} at t=18).

For odd prime `p ≡ 2 mod 3`, p is inert in `Z[ω]`, so
`v_p(N(α))` is even for every α. Since `A·B = x²+x+1 = N(x−ω)` and
p divides at most one of A, B, that one has **even p-adic
valuation**. Hence for every such p:

  p | A(y) ⟹ p² | A(y),   and   p | B(y) ⟹ p² | B(y).      (∗)

(∗) is a congruence condition mod p²: the forbidden residues are
roots r mod p of A or B whose lifts mod p² mostly fail p²|F.
Lift count is exact: if F(r)≡0 mod p and p∤F′(r), exactly p−1 of
the p lifts are forbidden; if p|F′(r), all p lifts are forbidden
unless F(r)≡0 mod p², in which case none are. (Root test used:
A(r)≡0 mod p ⟺ r^t≡1, r≠1, plus r=1 iff p|t; B(r)≡0 ⟺ r^t≡−1;
A,B roots asserted disjoint at every p used.) Sanity: t=1 solution
family B=x²+x+1, x=1..1999, factorised exactly — 0 violations of
even exponent at p≡2 mod 3.

## Computation (exact densities, p≡2 mod 3, p odd)

Density factor per p is `1 − (#forbidden residues mod p²)/p²`,
computed by enumerating roots mod p and the lift formula above
(616 primes ≤10⁴; second, faster implementation reproduced the
first run's products to all printed digits):

```
t     prod p≤100   p≤500   p≤1000   p≤5000   p≤10000   thinning
17      0.59731   0.31586  0.27523  0.20435   0.18001     5.56×
18      0.27296   0.20037  0.17913  0.14563   0.13472     7.42×
19      0.59951   0.38184  0.32586  0.23016   0.20895     4.79×
```

Empirical check, C19 branch y≡20 mod 36, p≤200, y≤360000:
survivors 4665/10000 = 0.4665 vs predicted unconditional density
0.4504 (branch conditioning is a small effect). Average root count
(A+B) over the 616 primes: 3.08 (t=17), 2.00 (t=18), 2.87 (t=19).

Sieve-dimension slope between z=10³ and 10⁴,
`κ = −log(prod ratio)/log(log z ratio)`: **1.476 (t=17),
0.990 (t=18), 1.545 (t=19)** — matching theory: for prime t,
A=Φ_t (1 irreducible factor), B=(y+1)Φ_{2t}(y) (2 factors),
average roots 3, restricted to the half of primes p≡2 mod 3
(splitting field Q(ζ_t) has quadratic subfield Q(√−t)≠Q(√−3), so
the restriction is asymptotically independent), giving
`prod_{p≤z} ~ C (log z)^{−3/2}`.

## Kill: wrong scale by ~14 orders of magnitude

Best case is C19, where the recorded height bound is log y < 36,
i.e. y < e³⁶ ≈ 4.3×10¹⁵. Closing by sieve+height needs surviving
density < e⁻³⁶ ≈ 2.3×10⁻¹⁶. Fitting `prod(z) ≈ C(log z)^{−1.5}` at
z=10⁴ gives C≈5.8 (t=19). Even at the impossible level z=y
(moduli p² force Selberg level D≤y^{1/2}, i.e. z≤y^{1/4}=e⁹,
prod≈0.22), z=e³⁶ gives prod≈5.8/36^{1.5}≈0.027, i.e. ~10¹⁴
expected survivors. Reaching e⁻³⁶ would need
log z ≳ (5.8·e³⁶)^{2/3} ≈ e²⁵, absurdly beyond the height.
t=17/18 have larger height bounds and the same κ, so they are
worse. No Brun/Selberg/large-sieve refinement changes κ; the
dimension is the obstruction, not the sieve technology. (∗) also
says nothing about the C19 missing generator c5+c6=1, saturation,
Coleman fusion, or delta_class: it constrains y, not divisor
classes.

## Salvage

(∗) is exact, elementary, and cheap: as a pre-filter in any finite
y-sweep it removes ~53% of branch candidates with p≤200 and
~79–87% with p≤10⁴, before any expensive test. Worth folding into
sweep code if a sweep is ever re-run; worth nothing as a proof
route. Do not re-staff "Eisenstein norm sieve / powerful values of
A, B" variants — κ=3/2 (prime t) is the refutation.

## Friction

- First implementation evaluated A(r), A′(r) as t-term pow sums for
  every r mod p: 129s. Root test via single `pow(r,t,p)` plus
  lift-only evaluation: 12.5s, identical products. Rule: for
  repunit root enumeration mod p, test r^t≡±1, never sum the
  geometric series per residue.
- Checkpoint primes 499/997/4999 are ≡1 mod 3 and silently never
  fired; thresholds must be recorded as "prod over p≤z" at z
  values, not at named primes. Caught because only the p=101
  checkpoint printed.
- κ from `−log prod / log log z` at single z (≈0.7) is badly
  biased by the small-p constant (split primes p≡1 mod 2t,
  p≡2 mod 3 start late); slope between two z values (1.545)
  matches the factor-count prediction. Rule: quote sieve
  dimension only as a two-point slope.
