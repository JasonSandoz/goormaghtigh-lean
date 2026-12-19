# C7 bridge data tables — norm_table, Legendre 17/P, vec2 witnesses, Minkowski

Date 2026-12-19. **No Lean run.** Data for the footer-owed tables of
`drafts/h2_c7_bridge_discharge.lean.txt` (EXIT:0 conditional shapes,
`h2_c7_bridge_discharge_check_wave.log`). Script
`drafts/h2_c7_bridge_data.py`, output `drafts/h2_c7_bridge_data.out`
(446 lines, 85 KB, `ALL CHECKS PASSED`, 16.9 s):

```
~/workspace/tools/pari-venv/bin/python drafts/h2_c7_bridge_data.py \
  > drafts/h2_c7_bridge_data.out
```

Provenance: fresh PARI `bnfinit(g,1)`, `g = z^13 + 4*(z^12+...+1)`,
`P = 30337082355658157`. `bnfcertify` **not rerun** (returned 1 in
`~/workspace/tools/pari/c7_selmer.out`; `--certify` reruns it, ~81 s);
all 15 generator lifts are asserted coefficient-identical to that
certified transcript, so the data below is for the certified
generators. Generator order everywhere (idealfactor order):
`-1, fu1..fu6, pi_2, pi_17_1, pi_17_2, pi_17_3, pi_P_1..pi_P_4`
(`pi_P_i` = transcript `pi_30337082355658157_i`). `bnf.clgp = [1,[],[]]`,
`reg = 530620.530660704`, `tu = [2,-1]`, signature `(r1,r2) = (1,6)`,
`disc_K = 2112431718589188788224 = 2^12*17*P`; integral basis `nf.zk`
printed in `.out` header.

## Corrections to the bridge shapes (found while computing)

1. **`eisP` sign error.** `minpoly(pi)`, `pi = z^7/2`, is
   `x^13 + 1094x^12 + 540x^11 + 270x^10 + 156x^9 + 78x^8 + 4x^7 + 2x^6
   + 36x^5 + 18x^4 - 12x^3 - 6x^2 + 4x + 2`. Bridge `eisP` has
   `+12*X^3`; correct coefficient is **`-12`** (all others agree).
   `eis(pi) = 0` verified in `K`. Fix before inlining any witness.
2. **`vec2_gens : Fin 15 -> Z[X]` cannot be the generators.** In the
   `pi`-basis `A(pi) = gen` has rational coefficients with denominator
   `d = 243` or `729` (except `-1`, `d = 1`); no `Z[X]` representative
   exists (monic `eis` division). Use `B = d^2 * A in Z[X]` instead
   (same square class, `d` odd); `A, d, B` exported per generator.
3. **Multiplicative vec2 identity is false over `Z[X]`.**
   `B = P_b*w^2*(1 + 2^27*t) + eis*s` with `t in Z[X]` does not hold:
   the exact `t = (R/W^2 - 1)/2^27` (`R = gen/P_b`) has odd
   denominators `> 1` for every generator (2–6 distinct denominators,
   up to 565 digits; `.out` §3). It is true over `Z_(2)[X]`. The
   exported witnesses instead satisfy the exact **additive** identity
   over `Z[X]`
   ```
   B = P_b * w^2 + 2^27 * u + eis * s,     w, u, s in Z[X],
   ```
   verified in integer polynomial arithmetic. Wiring: replace
   `vec2_identities` by this shape and `vec2_one_add` by a labelled
   perturbation property restricted to basis products, e.g.
   `toSq (P_b * w^2 + C(2^27) * u) = toSq P_b` for `P_b` a basis
   product (`v_pi(P_b) <= 1`) and `w` a 2-adic unit (`w(0)` odd —
   holds for all 15 exported `w`); unrestricted
   `toSq (a + 2^27*u) = toSq a` is false for `v_pi(a) > 351`.
   Truth of the restricted form: ratio `1 + pi^350 * O_K2`, a square.
4. **Legendre counts pinned: 42 at 17, 56 at P** (not `15 x s`): the
   `pi`-generator at its own prime ideal has valuation 1, so no
   residue reading there (3 excluded at 17, 4 at P; `0` in tables).
5. **Factor order mapping pinned.** At 17, factormod order
   `[(z+4)^2, (z+14), h10]` vs idealfactor order
   `[(e,f) = (1,1), (2,1), (1,10)]`: `pi_17_1` vanishes mod factor[1]
   (`z+14`), `pi_17_2` mod factor[0] (`z+4`), `pi_17_3` mod factor[2].
   At `P` the orders agree: `pi_P_i` vanishes mod factor[i-1],
   `(e,f) = (2,1), (1,2), (1,4), (1,5)`, degrees `[1,2,4,5]`,
   exponents `[2,1,1,1]`; at 17 degrees `[1,1,10]`, exponents
   `[2,1,1]`. Use factormod order for `LocalFactorData`/Legendre.
6. **Minkowski prime list is not a usable certificate** (see §4):
   285405 prime ideals of norm `<= floor(M)`. The
   `minkowski_primes_principal` list shape should be replaced by a
   `bnfcertify`-style relation certificate or kept labelled (G2).

## 1. norm_table (15 lifts)

Coefficients `z^0..z^12`. Each norm verified three ways: PARI
`nfeltnorm`, independent Python Sylvester/Bareiss
`resultant(g, lift) = N(u)` (`g` monic), expected factored form.
Also `resultant(g, g') = 8652520319341317276565504 = 2^24*17*P`
(`disc_value`; sign `+` since `13*12/2 = 78` even), and the
S-valuation matrix is `0` on units, identity on the 8 `pi`-generators
(`.out` §1). For `resultant_values`: `resultant gP lift 13 (natDegree
lift) = norm` with lifts as below (note `deg pi_2 = 8`, `-1` constant).

```
-1:      [-1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]                      N = -1
fu1:     [1, 1, 0, 0, 0, 0, 0, 3/2, 1/2, 0, 0, 0, 0]                   N = -1
fu2:     [-1, 3, 1, 2, 2, -1, 1, 1/2, 3/2, 7/2, 1, 3/2, 1/2]           N = -1
fu3:     [-1, 1, -1, -2, -2, -2, 1, -1, 1, -5/2, -1, -3, -1]           N = -1
fu4:     [11, -2, 13, -1, 13, 2, 11, 4, 15/2, 11/2, 4, 7, 2]           N = -1
fu5:     [11, 19, 5, 3, 13, 7, 4, 16, 14, 3, 15/2, 10, 5/2]            N = -1
fu6:     [-17, -24, -18, -4, 6, 5, -8, -45/2, -26, -14, 7/2, 11, 3]    N = 1
pi_2:    [0, 0, 0, 0, 0, 0, 0, 3/2, 1/2, 0, 0, 0, 0]                   N = 2
pi_17_1: [-1, 0, -1, 0, 0, -1, 0, -1, -1/2, 0, 0, 0, 0]                N = -17
pi_17_2: [1, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]                       N = 17
pi_17_3: [1, 7, -9, 6, -3, 10, -2, 4, -4, 11/2, 5/2, -9/2, -3/2]       N = -17^10
pi_P_1:  [19, 9, -14, -8, 11, 1, -22, -16, 3, -7, -30, -24, -5]        N = -P
pi_P_2:  [89, -213, -205, -178, 7, -273, 26, -131, 67/2, -27/2,
          59, -287/2, -56]                                              N = P^2
pi_P_3:  [-37707, -79879, -64669, 53799, 19636, 102290, -25236,
          76597/2, -55534, 84895, 69169, 193955/2, 28707]                N = -P^4
pi_P_4:  [1303799, -1914316, -5599044, -5828557, -2511587, 696504,
          -308989, -2788404, -3768014, -3762211, -2806844,
          -2346909, -573819]                                             N = -P^5
```

`norm_table sha256 2452b1bd0e3b87ee1640e5cbbfa50e066e2812111caf160a96c2bf0d3903b757`
(canonical JSON of lifts+norms, as printed in `.out`).

## 2. Local factors and Legendre tables

Factors (factormod order, coefficients low→high), product
`= g mod p` verified, each factor irreducible by Rabin in Python
(`x^(p^d) = x mod h`, `gcd(h, x^(p^(d/q)) - x) = 1`):

```
17: factor[0] deg1 exp2 [4, 1]                                  (z+4)^2
    factor[1] deg1 exp1 [14, 1]                                 (z+14)
    factor[2] deg10 exp1 [7, 3, 9, 1, 5, 10, 8, 10, 0, 16, 1]
P:  factor[0] deg1 exp2 [10834672269877916, 1]
    factor[1] deg2 exp1 [1466007346845110, 6603061861840306, 1]
    factor[2] deg4 exp1 [7557597912793864, 18419103009262977,
                         26898302809395411, 27871518014919446, 1]
    factor[3] deg5 exp1 [288582705278375, 28065914531553609,
                         19745991205897273, 16283576872494670,
                         4530240294800734, 1]
```

Legendre readings `u^((p^f-1)/2) mod factor = s in {+1,-1}`, `u` =
lift coefficients mod `p` (denominator 2 invertible), `0` = valuation
`> 0`, excluded from `legendre_table17` (42 entries) /
`legendre_tableP` (56 entries). Unit rows identical to
`c7_selmer.out`; every unit row also satisfies
`prod_k s_k^{e_k} = (N(u)/p)` (verified).

```
at 17 (factors deg 1,1,10):        at P (factors deg 1,2,4,5):
-1:      [ 1, 1, 1]                -1:      [ 1, 1, 1, 1]
fu1:     [-1,-1,-1]                fu1:     [ 1, 1,-1,-1]
fu2:     [-1, 1, 1]                fu2:     [ 1,-1, 1,-1]
fu3:     [-1, 1, 1]                fu3:     [-1,-1,-1, 1]
fu4:     [ 1, 1, 1]                fu4:     [-1,-1,-1, 1]
fu5:     [-1,-1,-1]                fu5:     [-1,-1,-1, 1]
fu6:     [ 1,-1,-1]                fu6:     [-1,-1, 1,-1]
pi_2:    [ 1, 1, 1]                pi_2:    [-1, 1, 1,-1]
pi_17_1: [ 1, 0,-1]                pi_17_1: [-1,-1, 1, 1]
pi_17_2: [ 0,-1,-1]                pi_17_2: [ 1, 1,-1, 1]
pi_17_3: [ 1, 1, 0]                pi_17_3: [-1, 1,-1,-1]
pi_P_1:  [ 1,-1, 1]                pi_P_1:  [ 0,-1,-1,-1]
pi_P_2:  [ 1, 1, 1]                pi_P_2:  [ 1, 0,-1,-1]
pi_P_3:  [ 1,-1,-1]                pi_P_3:  [ 1,-1, 0,-1]
pi_P_4:  [ 1, 1,-1]                pi_P_4:  [-1,-1, 1, 0]
```

Hashes: `legendre_table[17] sha256 49526086...a42`,
`legendre_table[P] sha256 d48e7cfc...ea3` (full in `.out`).

## 3. vec2 witnesses

Basis: coord 0 = `pi`, coords 1–13 = `1 + pi^{1,3,...,25}`, coord 14
= `1 + pi^26`; `P_b` = product over set coords. Masks recomputed by
`pi`-adic filtration extraction (pi-basis coeffs mod 8) and asserted
equal to corrected `vec2Masks` of `h2_c7_selmer_cert`. Note
`R = gen/P_b` is a square in `K_2` but **not** necessarily
`1 mod pi^27` (`[squares : 1 + pi^27 O] = 2^12`); extraction even
levels give `W0 = prod_j (1 + pi^j)^{a_{2j}}` with
`R/W0^2 = 1 mod pi^27` (verified: coeff0 `= 1 mod 8`, other coeffs
`= 0 mod 4`), Hensel sqrt `W1` of `R/W0^2` in `(Z/2^27)[X]/(eis)`,
`w = d * (W0*W1 mod (eis, 2^27))` centered, deg `< 13`.
Full `A, B, w, u, s` coefficient lists in `.out` §3
(`u` deg 52–126, coeffs ≤ 15 digits; `s` deg 39–113, coeffs ≤ 8
digits, quotient coeffs reduced mod `2^27` during long division so
`s` stays small). Identity `B = P_b*w^2 + 2^27*u + eis*s` verified
exactly for all 15. `det(pi-basis/z-basis) = -150094635296999121`.

| gen | mask | levels in P_b | d | W0 levels | deg u | deg s |
|---|---|---|---|---|---|---|
| -1 | 384 | 13,15 | 1 | – | 52 | 39 |
| fu1 | 6402 | 1,15,21,23 | 729 | 1,2,4 | 84 | 71 |
| fu2 | 7330 | 1,9,13,19,21,23 | 243 | 1,3,4,6,8,11 | 110 | 97 |
| fu3 | 7000 | 5,7,11,15,17,21,23 | 243 | 1,3,4,7,9,10 | 123 | 110 |
| fu4 | 12324 | 3,9,23,25 | 729 | 2,3,4,5,7,8,9,10 | 84 | 71 |
| fu5 | 8912 | 7,11,13,17,25 | 729 | 1,6,7,8,11,12 | 97 | 84 |
| fu6 | 10962 | 1,7,11,13,17,21,25 | 729 | 4,5,7,8,10,11,12 | 119 | 106 |
| pi_2 | 4225 | pi; 13,23 | 729 | 1,2,4,7,8,10,11,12 | 61 | 48 |
| pi_17_1 | 25804 | 3,5,11,13,19,25,26 | 729 | 2,5,6,9,10,11,12 | 126 | 113 |
| pi_17_2 | 1280 | 15,19 | 243 | 2,4,8 | 58 | 45 |
| pi_17_3 | 17512 | 5,9,11,19,26 | 729 | 1,3,5,6,11,12 | 94 | 81 |
| pi_P_1 | 21632 | 13,19,23,26 | 243 | 1,2,7,10,11,12 | 105 | 92 |
| pi_P_2 | 12940 | 3,5,13,17,23,25 | 729 | 1,3,4,6,7,9,10 | 110 | 97 |
| pi_P_3 | 12806 | 1,3,17,23,25 | 243 | 1,2,7,8,9,10,11 | 93 | 80 |
| pi_P_4 | 24960 | 13,15,25,26 | 729 | 3,6,7,9,10,11 | 103 | 90 |

`vec2 witnesses sha256 955c106b7527846a08904639b1ab26182558d1e5a0e033dfa595eaf378cd652e`.

## 4. Minkowski bound, prime-ideal count, generators

Exact bound (Decimal, 60 digits; Mathlib
`exists_ideal_in_class_of_norm_le` constant
`(4/pi)^{nrComplexPlaces} * (13!/13^13 * sqrt|disc_K|)`):

```
M = (4/pi)^6 * 13!/13^13 * sqrt(2^12*17*P)
  = 4025953.81232107266805769176909571094105999143206544461566877
floor(M) = 4025953
```

Full enumeration (GP `factormod` loop over all `p <= floor(M)`,
12.5 s): 284865 rational primes; prime ideals of norm `<= floor(M)`
by residue degree `f = 1..13`:
`[285230, 152, 12, 6, 2, 3, 0, 0, 0, 0, 0, 0, 0]`, **total 285405**.

Principal generators exported in `.out` §4 for all **173 prime ideals
of norm `<= 1000`** (`--minkowski-limit`): per ideal
`p, idealfactor index, e, f, norm, zk_coords` (integral-basis
coordinates, hence integrality), `lift` (z-coeffs); verified
`|norm| = p^f` and valuation vector `= delta` at the ideals above
`p` (so the generator's ideal is exactly that prime ideal, given
PARI `idealfactor` identification).
`minkowski threshold generators sha256
b800f3fbad24d1dc627e9ee1730e607e256f6ce212f4471316a031483cdbc626`.

The full 285405-generator list is **not exported**: measured
~2.0 ms/ideal (`bnfisprincipal` + `idealfactor`, norm `<= 1000`
sample) extrapolates to ~9 min and tens of MB, and in any case it is
not a Lean-checkable certificate (`fin_cases` over `p <= 4025953` is
not a proof strategy). Recommendation: keep G2
(`class_card`/`unit_generation`) labelled as the `bnfcertify = 1`
content, or replace `minkowski_primes*` fields by a relation-matrix
certificate (elements whose ideal factorisations generate the
relation lattice over prime ideals `<= M`, plus unit lattice
determinant/regulator check) — that is what `bnfcertify` verifies
internally and is the only feasible finite form. Unit independence
finite data on hand: regulator `530620.530660704 != 0`, `tu = [2,-1]`,
inverse certificates already checked in `h2_c7_selmer_cert`;
saturation/generation remains G2-labelled.

## Verification summary

All asserts in the script passed (`ALL CHECKS PASSED`): lifts =
transcript; norms three ways; disc resultant; valuation matrix;
factor product + Rabin irreducibility + order mapping; Legendre
42+56 readings, unit rows = transcript, norm-Legendre compatibility;
vec2 masks recomputed, `R/W0^2 = 1 mod pi^27`, Hensel sqrt congruence
mod `2^27`, exact additive identities; Minkowski floor, full
prime-ideal count, 173 generators norm/valuation/integrality.
Not verified here (unchanged labelled content): `bnfcertify`
(rerun optional), G1/G2/G6 theory, local square-class properties,
Rabin/resultant generic bridges. Leaf OPEN; nothing here is
Lean-green.
