# Moonshot 230 (lane116-9) — Aurifeuillean split of `Φ_{2t}(y)`, `t ≡ 2 (mod 4)`

Verdict: **KILLED** (exact test `drafts/lane116_moonshot230.py`, log
`drafts/lane116_moonshot230.log`, EXIT:0). Salvage: none; at most a
factorization subroutine for the thin subcase `y = 18v²`, with no
residue obstruction even there. `delta_paid=0, closes=0`. H2 OPEN.
No git, no heavy, no Lean.

## Novelty / distinctness

Mechanism: Aurifeuillean factorization of cyclotomic values.
Grep over `drafts/*moonshot*.md` + `drafts/theories*` + `STATUS.md` for
`aurifeuillean` and for `sophie germain`: 0 hits each (moonshots 1–229
checked by title list as well). Distinct from 229 Witt/ghost, 228
Legendre CF, 226/227 Eisenstein reciprocity locks, 225 Mazur formal
immersion, 178 primitive-divisor/Bang–Zsigmondy squeeze (that one
produces a *prime* divisor `p ≡ 1 (mod 2t)`; this one hoped for two
*medium* factors with a forbidden residue), and from the known
algebraic factorization `x²+x+1 = (y+1)R_t(y²)`.

## The moonshot

H2: `x²+x+1 = R_{2t}(y)`. Take the Branch-A slices with `t ≡ 2 (mod 4)`
(hard cases `t = 10, 14, 18`; `y ≡ 0 (mod 6)`), so `2t ≡ 4 (mod 8)` and

```
Φ_{2t}(y) | R_{2t}(y) = x²+x+1.
```

Hope: an Aurifeuillean identity splits `Φ_{2t}(y) = A·B` with
`1 < A ≤ B < Φ_{2t}(y)`, `A, B ≈ Φ_{2t}(y)^{1/2}`, `gcd(A,B) | 2t`,
and one factor forced `≡ 2 (mod 3)` (or of a shape incompatible with
dividing `x²+x+1`, whose prime factors are all `3` or `≡ 1 (mod 3)`),
giving an elementary kill/descent on those slices.

## Kill

**The split is conditional, and the condition is not available.**
The classical Aurifeuillean identity needs a twice-square argument.
Smallest case, exact: `Φ₁₂(y) = y⁴−y²+1`, and for `y = 2u²`,

```
Φ₁₂(2u²) = 16u⁸−4u⁴+1 = (4u⁴+2u²+1)² − (4u³+2u)² = A·B,
```

e.g. `u=3, y=18: 457·229`; `u=6, y=72: 6133·4381`. But H2 does not
force `y/2` to be a square: genuine `t=1` solutions `y = x²+x` have
`y/2` non-square for 18/19 of `x = 2..20` (only `x=8` square), and the
Branch-A screen `y ≡ 0 (mod 6)` allows `y/2` square only thinly
(`y ∈ {18, 72}` among `y = 6..120` step 6; in general `y = 18v²`).
Proving `y = 18v²` on the hard slices would itself be new hard input,
not Aurifeuillean.

**No split is forced under the screens — prime counterexamples.**
With `y ≡ 0 (mod 6)`, `y/2` non-square, `Φ_{2t}(y) | R_{2t}(y)`, and
`Φ_{2t}(y) ≡ 1 (mod lcm(2t,3))` (so these survive the prime-factor
mod-3 screen; primality by Miller–Rabin with the first 12 prime
bases, deterministic below `318665857834031151167461`, all values
asserted under that bound):

```
t=6,  y=30: Φ₁₂(30) = 809101                     prime, ≡1 mod 12
t=10, y=54: Φ₂₀(54) = 72277174927981             prime, ≡1 mod 60
t=18, y=30: Φ₃₆(30) = 531440999271000001         prime, ≡1 mod 36
```

So no identity `Φ_{2t}(y) = A·B`, `A,B > 1`, holds for general
Branch-A `y` at `t ≡ 2 (mod 4)`. Occasional factorizations
(e.g. `Φ₁₂(6) = 13·97`) are accidents, not a forced split.

**Even when the split exists, there is no obstruction.** In the
`Φ₁₂(2u²)` identity both factors are `≡ 1 (mod 3)` for all `u`
(script: 50/50, `u=1..50`; proof: `F = 4u⁴+2u²+1 ≡ 1 (mod 3)` and
`G = 4u³+2u ≡ 0 (mod 3)` in both cases `u ≡ 0, ±1 (mod 3)`), and
neither factor is of the form `z²+z+1` for `2 ≤ u ≤ 50` (only the
trivial `u=1` factor `13`), so no descent to a smaller solution.
Twice-square examples at hard `t` behave the same:
`Φ₂₀(18) = 75505·145501` and `Φ₃₆(8) = 246241·279073`, all factors
`≡ 1 (mod 3)`. A medium divisor `A ≈ Φ^{1/2}` is in any case weaker
than the primitive prime divisor already available (moonshot 178);
Aurifeuillean adds no residue, size, or shape constraint beyond it.

Do not re-staff as Sophie–Germain (`Φ₄` case), Aurifeuillean for
`Φ_p`, `p ≡ 1 (mod 4)`, or Gaussian-period factorization in
`Q(√m)`: same conditional split, same prime counterexamples, same
residue compatibility, unless new input first forces `y/2` square or
a factor `≡ 2 (mod 3)`.

## Exact test (`python3 drafts/lane116_moonshot230.py`, stdlib only)

```
phi12_aurifeuillean_identity: OK u=1..50 factors_both_1_mod_3=50/50 pronic_plus1_factor_u=[1]
phi12_u3_y18: factors=457*229 both_1_mod_12=1,1 gcd=1
phi12_u6_y72: factors=6133*4381 both_1_mod_3=1,1 gcd=1
split_example Phi_20(18)=75505*145501 both_1_mod_3=1 ratio=1.927 y_over_2_square=1
split_example Phi_36(8)=246241*279073 both_1_mod_3=1 ratio=1.133 y_over_2_square=1
prime_counterexample t=6 y=30 Phi_12(30)=809101 prime=1 mod_lcm=1 y_over_2=15 nonsquare=1
prime_counterexample t=10 y=54 Phi_20(54)=72277174927981 prime=1 mod_lcm=1 y_over_2=27 nonsquare=1
prime_counterexample t=18 y=30 Phi_36(30)=531440999271000001 prime=1 mod_lcm=1 y_over_2=15 nonsquare=1
t1_solutions x=2..20 y=x^2+x y_over_2_square_x=[8] nonsquare=18/19
branchA_y_6..120_step6 y_over_2_square=[18, 72] count=2/20
RESULT moonshot230 mechanism=aurifeuillean_phi_split novel=1 split_requires=y_eq_2u2 prime_counterexamples=t6_y30,t10_y54,t18_y30 factors_mod3_obstruction=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0
```

RESULT moonshot230 mechanism=aurifeuillean_phi_split novel=1 split_requires=y_eq_2u2 prime_counterexamples=t6_y30,t10_y54,t18_y30 factors_mod3_obstruction=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0

Friction: first probe computed `Φ_n(y)` by interleaved
multiply/divide over Möbius terms (integer division before the
numerator was complete, giving 0s), and a hand arithmetic slip
(`Φ₂₀(4)`) briefly suggested a false prime; a trial-division probe
also backgrounded on large values and was killed. Smallest fix:
separate numerator/denominator in `phi_val`, assert exact
divisibility and the deterministic-MR bound in-script, and never
quote a hand-computed cyclotomic value without the script asserting it.
