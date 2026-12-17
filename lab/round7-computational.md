# Round 7 — Computational (H2/H3 exclusions)

**Computation is hypothesis generation, never proof of the infinite
statement.** Finite-range checks below are exact for the ranges stated.
Two items are elementary derivations whose arithmetic instances the script
verifies (cyclotomic–Jacobi transform §3, no-modulus-kills witness §4.3);
they are **not Lean-checked** and the Skeptic should audit them before any
use in a reduction. No Lean checks were run.

Artifacts: `round7-computational.py` (800 lines), `round7-computational.log`
(350 lines, exit 0, "ALL ASSERTIONS PASSED", 58.07 s wall).
Notation: `R_n(y)=1+y+…+y^{n-1}`. H2: `x²+x+1=R_{2t}(y)`, i.e.
`(2x+1)²=D:=4R_{2t}(y)-3`. Branch A: `y≡0 (mod 6)`, `t≥3`.
Branch B: `y≡2 (mod 18)`, `t≡1 (mod 6)`, `t≥7` (leaves of
`lab/tree/R1.H2.R1.lean`). H3: `R_m(x)=R_n(y)`, `m,n≥4`.

## Headline verdicts

1. **No H2 solution in range:** branch A `y≤10⁶, t=3..20` (2,999,988 pairs)
   and `y≤6,000, t=3..200`; branch B `y≤10⁶, t=7,13,…,49` and
   `y≤5,000, t=7,13,…,199`. Fixed `n=6,8,10`: no `y≤10⁷` at all (§5).
2. **Main's Jacobi conditions leave `t≡0 (mod 6)` completely untouched**
   (allowed y-density 1.0000). The cyclotomic programme extends to *every*
   fixed `t`: for every `k≥3` with `k∣2(t-1)`,
   `J(4y+1∣C_k)≠-1` where `C_k=4^{φ(k)}Φ_k(-1/4)` (§3). New cheap cases:
   `t≡1 (mod 4)` ⇒ `J(4y+1∣257)≠-1`; `t≡1 (mod 5)` ⇒ moduli 205, 341;
   `t≡1 (mod 7)` ⇒ 3277, 5461; `t≡1 (mod 8)` ⇒ also 65537. These kill
   66–87% of branch-A `y` in those subclasses (exact densities §3.2).
3. **Plain QR sieve has a sharp mechanism:** odd prime `p≡2 (mod 3)` with
   `p-1∣2t` forces `y mod p ∈ {0,1}` (often `{0}` alone). E.g. `t=8` ⇒
   `y≡0 (mod 17)`; `t=20` ⇒ `y≡0 (mod 41)`; `t=15` ⇒ `y≡0 (mod 11)` (§4.1).
4. **But no modulus kills either branch.** For each fixed `t` in branch and
   each modulus `M` there is a branch `y` with `D` a square mod `M`
   (explicit CRT witness, §4.3). Congruence/Jacobi programmes thin density
   only; they cannot close H2. Non-congruence input is essential.
5. **H3:** no collisions among 107,358 repunit values `≤10¹⁵` (lengths ≥4);
   closest near-miss relative gap `8.4×10⁻⁹`. Gap-two: no equality in
   539,973 `(y,m)` pairs. A single Zsigmondy primitive prime already
   obstructs 93.6% of sampled H3 tuples (§6).

---

## 1. Direct exact H2 search

Exact `isqrt` test of `4R_{2t}(y)-3` (machinery sanity: `(n,y)=(5,2),(13,2)`
give `11²,181²`):

| range | pairs | square hits |
|---|---:|---|
| A: `y≡0 (6)`, `y≤1,000,000`, `t=3..20` | 2,999,988 | none |
| A: `y≡0 (6)`, `y≤6,000`, `t=3..200` | 198,000 | none |
| B: `y≡2 (18)`, `20≤y≤1,000,000`, `t=7,13,…,49` | 444,440 | none |
| B: `y≡2 (18)`, `20≤y≤5,000`, `t=7,13,…,199` | 9,141 | none |

Branch-B `t≤61` with every divisor `≡1 (mod 6)`: 7, 13, 19, 31, 37, 43, 49, 61
(the search above did not impose the divisor condition, so it is stronger).

## 2. Main's Jacobi sets: recomputation and density

Recomputed from Jacobi symbols, matching `R1.H2.R1.lean` exactly:
`y mod 17 ∈ {0,2,3,4,5,6,8,12,13}` (t odd, `J(4y+1∣17)≠-1`);
`y mod 13 ∈ {0,2,3,4,6,7,12}`, `y mod 7 ∈ {0,2,5,6}` (t≡1 mod 3);
`y mod 19 ∈ {0,5,6,8,9,12,13,14,15,17}` (t≡2 mod 3, `J(8y-7∣19)≠1`);
`J(4y+1∣241)≠-1` allows 121/241 residues (t≡1 mod 6).

Allowed y-density within branch A, by `t mod 6` (exact; empirical counts
`y≤600,000` agree to 3 decimals):

| t mod 6 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---:|---:|---:|---:|---:|---:|
| density | **1.0000** | 0.0818 | 0.5263 | 0.5294 | 0.3077 | 0.2786 |

Branch B (t≡1 mod 6, all conditions): density 4356/53261 = 0.0818 within
branch; empirical 2777/33333 = 0.0833 at `y≤600,000`.

## 3. Cyclotomic–Jacobi extension

### 3.1 Derivation (to be audited; instances verified)

Let `k≥2`, `k∣2(t-1)`, `y` even. Then `Φ_k(y)∣R_k(y)∣R_{2t-2}(y)`, so
`Φ_k(y)∣R_{2t}(y)-R_2(y)` and

```
(2x+1)² = 4R_{2t}(y)-3 ≡ 4y+1   (mod Φ_k(y)),
```

hence `J(4y+1∣Φ_k(y))≠-1` (a square numerator gives symbol 0 or 1;
`Φ_k(y)` is odd and positive for even `y≥6`). Reciprocity
(`4y+1≡1 (mod 4)`), multiplying the numerator by `4^{φ(k)}`, and
`4^{φ(k)}Φ_k(y)≡C_k (mod 4y+1)` for `C_k:=4^{φ(k)}Φ_k(-1/4)` (odd,
positive) give

```
J(4y+1∣Φ_k(y)) = J(4y+1∣C_k) ≠ -1.        (*)
```

Main's cases are `k=4,3,6,12`: `C=17,13,21,241` (branch B's mod-7
condition is a refinement of `k=6` after extracting the factor 3; (*) alone
gives `J(4y+1∣21)=0` there, no information). Script verification:
transform equality on 2,407 instances (`k=2..30`, `y=6..498` step 6),
divisibility on 540 instances, zero mismatches.

`C_k` table (script: `k=3..36` with factorizations; allowed density is
`1-φ(C_k)/(2C_k)`, the all-`y` density, equal to branch density when
`3∤C_k`). Selected: `C_5=205=5·41` (0.6098), `C_7=3277=29·113` (0.5215),
`C_8=257` (0.5019), `C_9=4033=37·109` (0.5180), `C_10=341=11·31` (0.5601),
`C_14=5461=43·127` (0.5155), `C_16=65537` (0.5000), `C_18=4161=3·19·73`,
`C_20=61681` prime, `C_24=65281=97·673`, `C_32=4294967297=641·6700417`.
Closed forms verified for primes `p≤31`: `C_p=(4^p+1)/5`,
`C_{2p}=(4^p-1)/3`. No `C_k`, `k≤60`, is a perfect square (a square would
give no cut).

### 3.2 Subclasses killed (positive density, exact)

Branch-A allowed y-density under (*) for all listed `k` (exact CRT
sign-vector convolution in script):

| subclass | k | C_k | allowed density | killed |
|---|---|---|---:|---:|
| t≡1 (4) | 4, 8 | 17, 257 | 0.2657 | 73.4% |
| t≡1 (8) | 4, 8, 16 | 17, 257, 65537 | 0.1329 | 86.7% |
| t≡1 (5) | 5, 10 | 205, 341 | 0.3415 | 65.8% |
| t≡1 (7) | 7, 14 | 3277, 5461 | 0.2688 | 73.1% |
| t≡1 (9) | 3, 6, 9, 18 | 13, 21, 4033, 4161 | 0.0849 | 91.5% |
| t≡1 (11) | 11, 22 | 838861, 1398101 | 0.2647 | 73.5% |
| t≡1 (13) | 13, 26 | 13421773, 22369621 | 0.2566 | 74.3% |

E.g. explicitly: `t≡1 (mod 4)` and `4y+1` a non-residue mod 257
(128 of 257 residue classes for `y`) is impossible. Every `t>2` has a
prime divisor `p∣t-1` (or `t-1` a power of 2, giving `k=4,8,16,…`), so
every fixed `t` gets some condition (*); only the modulus grows with `p`.

### 3.3 Fixed-t densities, main vs extended

Branch A, exact allowed density (main mod-19 included when `t≡2 (3)`;
last column adds the single best plain-QR prime `p≤1000` of §4, CRT factor,
coprimality verified in script):

| t | ks | main | main+cyclotomic | +best prime |
|---:|---|---:|---:|---:|
| 3 | 4 | 0.5294 | 0.5294 | 0.1611 (p=23) |
| 4 | 3,6 | 0.3077 | 0.3077 | 0.0905 (p=17) |
| 5 | 4,8 | 0.2786 | 0.1399 | 0.0254 (p=11) |
| 6 | 5,10 | 1.0000 | 0.3415 | 0.1005 (p=17) |
| 7 | 3,4,6,12 | 0.0818 | 0.0818 | 0.0226 (p=29) |
| 8 | 7,14 | 0.5263 | 0.1415 | 0.0083 (p=17) |
| 9 | 4,8,16 | 0.5294 | 0.1329 | 0.0537 (p=47) |
| 10 | 3,6,9,18 | 0.3077 | 0.0849 | 0.0154 (p=11) |
| 11 | 4,5,10,20 | 0.2786 | 0.0476 | 0.0041 (p=23) |
| 12 | 11,22 | 1.0000 | 0.2647 | 0.0529 (p=5) |
| 13 | 3,4,6,8,12,24 | 0.0818 | 0.0208 | 0.0067 (p=53) |
| 14 | 13,26 | 0.5263 | 0.1350 | 0.0093 (p=29) |
| 15 | 4,7,14,28 | 0.5294 | 0.0712 | 0.0065 (p=11) |
| 16 | 3,5,6,10,15,30 | 0.3077 | 0.0270 | 0.0016 (p=17) |
| 17 | 4,8,16,32 | 0.2786 | 0.0350 | 0.0140 (p=173) |
| 18 | 17,34 | 1.0000 | 0.2521 | 0.1008 (p=5) |
| 19 | 3,4,6,9,12,18,36 | 0.0818 | 0.0113 | 0.0044 (p=89) |
| 20 | 19,38 | 0.5263 | 0.1324 | 0.0032 (p=41) |

Branch B (main moduli {17,13,7,241} + cyclotomic): `t=7`: 0.0818 (no new
k), `t=13`: 0.0208, `t=19`: 0.0212, `t=31`: 0.0018 (main-only 0.0818).
Empirical survivor counts (`y≤120,000` branch A, `y≤180,000` branch B) are
in the log; for large moduli (`t=19,31`) the range is far below the lcm of
moduli and empirical proportions (0.0203, 0.0149) have **not** converged to
the exact densities — do not cite them as density confirmation.

### 3.4 No other linear cyclotomic conditions

For feasible `r=2t mod k`, `D_{k,r}=4R_r(y)-3 mod Φ_k(y)`, `k≤120`:
degree ≤1 occurs only for `r=0` (`D=-3`, the divisor condition),
`r=1` (`D=1`, trivial), `r=2` (`D=4y+1`, §3.1), and the single exception
`(k,r)=(6,4)` (`D=8y-7`, main's mod-19). Squarefree part of `D_{k,r}` of
degree ≤1: none for `k≤36`, `r≥4`, `φ(k)>2`. So within the
`Φ_k(y)`-modulus programme, `r=2` (i.e. `k∣2(t-1)`) is the whole story
beyond main.

## 4. Plain QR sieve; prime powers; no modulus kills

### 4.1 The `p-1∣2t` mechanism and best primes

If odd prime `p≡2 (mod 3)` and `p-1∣2t`, then for `y≠0,1 (mod p)`,
`y^{2t}=1` so `R_{2t}(y)≡0`, `D≡-3`, a non-residue mod `p`. Hence
`y mod p∈{0,1}`, and `y≡1` survives only if `8t-3` is a residue mod `p`
(`y≡0` always survives, `D≡1`). Verified for all such `(t,p)`, `t≤100`.
Examples: `t=8,p=17`: `y≡0 (17)`; `t=20,p=41`: `y≡0 (41)`;
`t=15,p=11`: `y≡0 (11)`; `t=5,p=11`: `y∈{0,1} (11)`; `t=29,p=59`:
`y≡0 (59)` (allowed proportion 1/59, the minimum over `p≤199,t=3..32`).
Note `3∣t` excludes this mechanism (`p-1∣2t⇒p≡1 (3)`), and branch-B
prime `t≡1 (6)` has no such `p` — consistent with best-prime factors
being weakest at `t=9,13,17,19,31` (0.32–0.40, §3.3 table / log).

General sieve statistics: primes `p≤199`, `t=3..32`: allowed y-proportion
mod `p` min 0.0169, mean 0.5452, max 1.0000, zero cases none. Prime
powers `q≤1000`, `t∈{3,4,5,7}`: no zero-allowed case; min 2/11 at
`q=11,t=5`. Per-`t` best prime `p≤1000` table in log (`t=3..32`).

### 4.2 Branch B 3-adic restriction (not in main)

`D` square mod `3^e`, `y≡2 (18)`, `t≡1 (6)`: allowed proportion of
y-residues is 1, 1, 2/3, 4/9, 11/27, 31/81, 92/243, 274/729 for
`e=1..8` (≈0.376 at `e=8`; exact limit not derived). Already mod 27:
`D mod 27` by `y mod 27∈{2,11,20}` is `{0,9,18}` permuted by `t mod 18`
(t≡7: forbidden lift `y≡20`; t≡13: `y≡2`; t≡1: `y≡11`), since a square
`D` with `3∣2x+1` has `D mod 27∈{0,9}`, never 18. This is a cheap extra
hypothesis for the branch-B leaf, independent (CRT) of main's conditions.

### 4.3 No modulus kills either branch (witness)

Branch A: `y≡0 (mod M)` (and `0 (mod 6)`) gives `R_{2t}(y)≡1`,
`D≡1 (mod M)`, a square, for every `t,M`.
Branch B: write `M=3^e M'`, `3∤M'`. Take `y≡0 (mod M')` (so `D≡1 (mod M')`),
`y≡2 (mod 18)`, and `y mod 27` chosen by `t mod 18` as in §4.2 so
`D≡9 (mod 27)`; then `D=9u`, `u≡1 (mod 3)`, and `u` is a square mod
`3^{e-2}` by Hensel, so `D` is a square mod `3^e`. CRT compatibility
(`gcd(M',54)∈{1,2}`, chosen residues even) gives a branch-B `y` with `D`
a square mod `M`, for every `t≡1 (6)` and every `M`.
Script verification: branch-A witness for 243 moduli; branch-B CRT
witnesses constructed and checked prime-power by prime-power in 579 cases
(moduli ≤5000 from test set, `t=7,13,19`).

**Consequence:** any finite set of congruence conditions on `y`
(including all of §3, which is congruence mod `C_k`) leaves a
positive-density — in fact explicitly constructible — set of `y` for each
fixed `t`. Density thinning is real but cannot finish H2.

## 5. Fixed even n=6, 8, 10

Modular-sieve + exact `isqrt` search, **all** `y=2..10⁷` (sieve primes
chosen per `n` by allowed proportion, stage counts in log; sieve verified
against direct search `y≤200,000`):

| n | sieve primes (first 3) | survivors to isqrt | hits |
|---:|---|---:|---|
| 6 | 23, 71, 127, … | 10,912 | none |
| 8 | 17, 5, 37, … | 9,975 | none |
| 10 | 11, 41, 5, … | 4,002 | none |

(`n=6,8` are already settled by Bennett–Garbuz–Marten heavy machinery per
the record; `n=10` is open, so this is a genuine range extension there.)

Decide ceilings *if* a squeeze-type bound `y≤Y₀` existed: note it cannot
come from polynomial Runge squeezing — `4R_n(y)-3` has odd degree `n-1`
for even `n`, so `√D` has no polynomial approximant. Hypothetically,
extrapolating bench13 (510 values, ~12 s kernel, 23.5 ms/value at 93.7
mean bits), branch-A values only (`Y₀/6` values): bits-model kernel
estimates at `Y₀=10⁵` are 325 s (n=6), 452 s (n=8), 579 s (n=10);
30-minute ceilings `Y₀≈483k / 356k / 283k` respectively (count-model
ceiling `Y₀≈460k` for all; divide by 6 if deciding over all `y≤Y₀`).
These are extrapolations from one datum, not Lean runs.

## 6. H3

**Near-misses.** All repunit values `R_m(b)≤10¹⁵`, `b≥2`, `m≥4`:
107,358 entries, **no exact collision** between distinct bases.
Closest pairs (relative gap): `R_4(87677)` vs `R_5(5095)`, rel
`8.38×10⁻⁹`, diff 5,645,381; `R_9(28)` vs `R_4(7317)`, rel `1.25×10⁻⁸`,
diff 4,879; `R_5(2768)` vs `R_4(38869)`, rel `1.41×10⁻⁸`. 211 pairs with
rel gap `<10⁻⁶`. Near-miss closeness at this scale is expected from
107k values in `[10¹⁵]`-range density; it is not evidence for a solution.

**Gap-two.** Bases `y,y+2`, `y=2..20,000`, `m=4..30`, matched `n∈4..60`
by bisection: 539,973 `(y,m)` pairs, **no equality** (all parities).
Closest: `y=13,x=15,m=19,n=20`, rel gap `1.84×10⁻⁴`; next are the trivial
same-length boundary cases `m=n=4`, `y≈20,000`, rel `3.00×10⁻⁴`
(also the closest even–even in range). Descent identity
`t(U²-1)-(t+1)(V²-1)=2t(t+1)(R_{2a}(x)-R_{2c}(y))` (`y=2t+1,x=y+2,U=x^a,
V=y^c`) verified on 1,000 random instances — the even–even descent itself
is the known argument (proof-architect §2), not reproved here.

**Zsigmondy.** Exceptions in `a=2..12,n=2..16` (no primitive prime
divisor of `a^n-1`): exactly `(2,6),(3,2),(7,2)`.
H2 parameters (12 branch bases × `t=3..15`, 156 pairs): primitive prime
divisor of `y^{2t}-1` always exists; smallest such `p` is `≡1 (mod 3)` in
102/156 cases, `≡2 (mod 3)` in 54/156. Stronger: **every** primitive
prime is `≡1 (mod 3)` in only 95/156 pairs — in the other 61 pairs a
primitive prime `p≡2 (mod 3)` divides `R_{2t}(y)` and kills that `(y,t)`
pair outright in either branch. This is a per-pair obstruction, not a
density cut (mod 3, `Φ_{2t}(y)≡1` for `3∣y` automatically).
H3 tuples `x=2..30,m=4..16,y=x+1..x+20,n=4..16` (97,760 tuples): the
smallest primitive prime divisor `p` of `x^m-1` (which divides `R_m(x)`,
`p≡1 (mod m)` or `p∣m`) already obstructs equality in 91,543/97,760 =
93.6% of tuples (`R_n(y)≢0 (mod p)`). Useful as a sieve heuristic;
formalizing needs Zsigmondy, absent from Mathlib (record).

## 7. What is NOT proved; recommendations

- Nothing here proves H2 or H3, any infinite subclass, or any density
  limit (3-adic limit §4.2 is numerical). Searches are finite ranges only.
- §3.1/§4.3 derivations are elementary but unaudited and not in Lean;
  Jacobi reciprocity with non-coprime arguments and `Φ_k(y)>0` are the
  steps to check. Branch-B refinement of (*) when `3∣C_k` (as main did
  for `k=6`) is unexplored — possible extra conditions at `k=18,36,…`.
- Cheap reduction refinements worth the Architect's costing, in order:
  (i) `t≡1 (4) ⇒ J(4y+1∣257)≠-1` (same shape as main's 241 hypothesis);
  (ii) `p-1∣2t`, `p≡2 (3)` ⇒ `y mod p∈{0,1}` for the finitely many such
  `p` per `t`-class (e.g. `t≡8 (mod 16)` gives `16∣2t` and
  `8t-3≡10 (mod 17)` a non-residue, forcing `y≡0 (mod 17)`);
  (iii) branch-B mod-27 lift restriction by `t mod 18`;
  (iv) general `k∣2(t-1)` hypothesis (*) only if the leaf can quantify
  over `k` without bloating — otherwise density gain does not close
  anything (§4.3) and may not be worth proof surface.
- Strategic reading: H2 congruence density can be driven below 1% for
  most fixed `t` (§3.3) and still provably never to zero. Computation
  supports spending proof effort on size/descent/Baker/abc inputs, with
  Jacobi conditions as cheap leaf hypotheses, not as the engine.
