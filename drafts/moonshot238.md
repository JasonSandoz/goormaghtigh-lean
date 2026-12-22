# Moonshot 238 — Hasse–Weil / Stepanov–Bombieri auxiliary polynomial vs C19 height & sweep

Verdict: **KILLED** (proved by exact counts + parameter count;
`drafts/moonshot238.py`, EXIT:0, ~34 s). Salvage: none — the exact
`surv(p)` already audited for the QR sieve is strictly stronger than
anything Hasse–Weil can say about the same quantity, at every prime.
`delta_paid=0, closes=0`. H2 OPEN, C19 height `M19=35.45` unchanged,
QR-sieve bench failure unaddressed by this angle. No commit, no Lean.

## Distinctness / duplicates

Grep `hasse.weil|stepanov` over `drafts/*.md` + `drafts/theories/*.md`:
no Hasse–Weil/Stepanov lane on C19. False friends only: Hasse–Witt /
Cartier–Manin (moonshot47, theories/t04), Bombieri–Vinogradov
(moonshot189), Stepanov-style multiplicity as an ERH-formalisation
aside (theories/t18), and moonshot44's distinctness list noting the
classical Bombieri–Pila auxiliary-polynomial route as already tested
in general. This lane is the C19-specific exact audit: HW bound vs
exact `surv(p)` in the sieve range, plus the Stepanov parameter count
at genus 18. Not spectral tightening (t06), not QR-mask engineering,
not Coleman/Stoll.

## Setup

C19 (Branch B, `y≡20 mod 36`): `X² = f(y) = 4·R₃₈(y)−3
= 1 + 4y + … + 4y³⁷`, degree 37. Script verifies `gcd(f,f')=1`
mod 101 and mod 1009, so `f` is separable over ℚ, genus
`g=(37−1)/2=18`, one point at infinity. Known point `y=0, X=±1`
(`f(0)=1`); `f(1)=149`. Spectral height `M19=35.45`,
`Y=e^35.45=2.4874e15`, `X ≲ Y^{37/2}=e^655.83`. The sweep cost is
blocks `≈ ρ_W·e^M/2²⁰` times per-block mask work (t06 /
`C19QRSieveBench.lean`, bench failed). Hope: HW point counting or a
Stepanov/Bombieri–Pila auxiliary polynomial cuts `M19` or the block
count. Three independent kills.

## Kill 1 — Hasse–Weil is trivial exactly where the sieve lives, and never beats exact surv(p)

For odd `p`, with `z=#{y: f(y)=0}`, `S=Σ_y Legendre(f(y),p)`:
`surv(p)=(p+z+S)/2` and `#C(F_p)=p+1+S` (script asserts the identity
at all 668 odd primes `p≤5000`; HW `|S|≤2g√p=36√p` holds at all of
them, 0 violations). Hence HW gives only
`surv(p) ≤ (p+z+36√p)/2`, a bound on the very quantity the sieve
already computes **exactly**. Exact counts:

```
sieve range p<=293 (61 primes): HW bound trivial (>=p) at 61/61
  exact surv/p: min 0.3933 (p=89, surv=35, S=-19), mean 0.5303, max 0.7586
  HW bound/p (generous, exact z): min 1.5516, mean 2.7472
  best exact p<=293: (89,.3933) (191,.3979) (173,.4277) (233,.4421)
                     (137,.4453) (193,.4456) (257,.4553) (283,.4594)
  prod_{p<=293,p!=149} surv/p = 1.5554e-17 (exact Fraction)
1297<=p<=5000 (459 primes): exact surv/p min .4749 mean .5010 max .5382
  HW bound/p min .7547 mean .8404 — still >> exact at every prime
HW bound (z<=37) first < p only for p > 1369  (36^2 = 1296)
  bound/p < 0.9 needs p>2116; <0.75 p>5330; <0.6 p>32768; <0.55 p>130338
  bound/p >= 1/2 always, approaching 1/2 from above
```

So HW-guided prime selection is strictly worse than exact selection:
the best sieve primes kill to ratio ≈0.39, which HW cannot even
certify below 1 (its bound at `p=89` is ratio 2.408). Large primes
where HW is nontrivial have exact ratio ≈1/2 — one `land` per block
for a factor ≈2 in survivors that are already expected at 0.00141
(t06) — and remove **zero blocks**: block count is fixed by
`(M19, wheel density)`, neither of which a mod-`p` upper bound
touches. Min `#C(F_p)=4` (`p=3`) over `p≤5000`, and the known rational
point gives local points everywhere anyway: there is no local
obstruction for HW to sharpen, and HW contains no archimedean
information, so it cannot move the spectral height `M19` at all.

## Kill 2 — Stepanov auxiliary polynomial over ℚ: parameter count impossible at genus 18

Stepanov over `F_p` is a proof of HW, so Kill 1 already covers it.
Over ℚ: auxiliary function `A(y)+X·B(y)`, `deg A,B ≤ D`, has `2D+2`
coefficients. Vanishing to order `m` at `N` rational points imposes
`mN` linear conditions, so existence needs `2D+2 > mN`. The norm
`A²−fB²` has degree `≤2D+37` and a root of multiplicity `≥m` at each
`y_i`, so a contradiction needs `mN > 2D+37`. But
`mN < 2D+2 < 2D+37 < mN` is impossible for every `D,m,N` (script
checks `D<500, m≤50, N≤200`: 0 feasible triples; the algebra is the
proof). Multiplicity `m` scales both sides and buys nothing; the
degree/genus term 37 is exactly the gap. This is why Stepanov needs
the finite-field Frobenius (extra vanishing for free) — which lands
back in Kill 1.

## Kill 3 — Bombieri–Pila determinant scaling cannot exclude a second point at M19

BP bounds a **count**, not a height. Square-box form
`N_pts ≤ c(37,ε)·N_box^{1/37+ε}` with `N_box ~ X_max = e^655.83`
gives `N_box^{1/37}=e^17.725=4.99e7` before the constant — vacuous.
Even granting an optimistic anisotropic exponent with constant 1 and
`ε=0`: `Y^{1/37}=2.607`, `Y^{1/19}=6.461`, both `>1`, and a known
point exists, so nothing is excluded. Excluding a second point needs
a bound `<2`, i.e. exponent `< ln2/35.45 = 0.01955 = 1/51.1`, below
`1/deg = 1/37 = 0.02703` — outside what the determinant method's
monomial count can deliver, before constants (which grow with genus
18) are even priced. And a count bound `≤k` for any `k≥2` does not
cut `M19` or the sweep interval in any case.

## Conclusion

Finite-field point counting is already fully exploited, in exact
form, by the QR sieve's `surv(p)`; Hasse–Weil is a strictly weaker
upper bound on the same numbers, trivial (`≥p`) at all 61 sieve
primes `p≤293`. Stepanov over ℚ dies on the parameter count
(`2D+2` vs `2D+37`), over `F_p` it is HW. Bombieri–Pila counts points
with a bound `≥2.6` even under optimistic exponents at `M19`, and
counts do not cut heights. The only levers on C19 sweep cost remain
the t06 ones: spectral tightening of `M19` toward ≤32, kernel
throughput per block, or sharding. **KILLED.**

Friction: `pow(y-1,-1,p)` per residue makes the exact sweep to
`p≤5000` take ~34 s (backgrounded past the 10 s yield); fine for a
one-off audit, but a Horner/character-sum formulation would be needed
if this exact-count pattern is reused at larger prime ranges. Also
`grep bombieri` hits ~20 moonshot files, almost all distinctness
lists — title-level grep (`head -n1`) is the reliable duplicate check.
