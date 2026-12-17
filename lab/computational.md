# Computational report — Goormaghtigh (Dr. Leo Park)

**Status label: bounded search / sanity / hypothesis generation. Nothing here is a proof
of the conjecture, and no bounded result below should be cited as progress toward one
beyond excluding the stated finite range.**

Scripts/outputs in this directory: `computational.py` + `computational.log` (§1–2;
the process was SIGTERM-killed during §3 factoring, after §2 completed — §3–4 were
rerun budget-bounded as `computational_part2.py` + `output_part2.json`, plus
`computational_part3.log` for the unresolved-sample follow-up),
`lean_decide_bench.lean` (§5).

Notation: `R_n(x) = 1 + x + … + x^(n-1)`, `x ≥ 2`, `n ≥ 3`.

## 1. Known solutions and definition sanity

- `R_5(2) = R_3(5) = 31`, `R_13(2) = R_3(90) = 8191`. ✓ (matches upstream
  `isGoormaghtighNumber_31/8191` witnesses `(2,5,5,3)`, `(2,90,13,3)`).
- Two-digit trap correctly excluded by `n ≥ 3`: `R_3(3) = R_2(12) = 13`.
- `R_n(x)` strictly increasing in each argument on grid `2≤x<200, 3≤n<30` ✓
  (algebraically obvious). Consequences used below: same length + same value ⇒ same
  base; in particular **two length-3 representations in distinct bases are impossible**
  (`R_3(x)=x²+x+1` strictly monotone), so any collision has a length-≥4 side, and the
  length-3 side (H1/H2 shape) is detected by the discriminant `4N−3=(2z+1)²`.

## 2. Bounded search (complete in range; not proof)

### 2a. All collisions with value ≤ 10^18 — complete, 2.73 s

Method (complete given §1 monotonicity, no enumeration of the ~10^9 length-3 bases):
hash every length-≥4 repunit ≤ 10^18 (collision among themselves), and apply the
discriminant test `4N−3` perfect square to each (length-3 partner).

- Length-≥4 repunits enumerated: **1,037,545** (length 4: 999,998, bases 2…999,999;
  length 5: 31,621; 6: 3,979; 7: 998; …; max length 59 at base 2).
- Length-3 repunits ≤ 10^18: 999,999,998 (max base 999,999,999), covered by discriminant.
- Total repunits ≤ 10^18 covered: ~1.001×10^9.
- **Collisions found: exactly 31 = R_5(2)=R_3(5) and 8191 = R_13(2)=R_3(90).**
  Zero length-≥4 vs length-≥4 collisions; zero others with a length-3 side.

### 2b. Small bases, long lengths — 13.0 s

Bases `2…100`, lengths `3…2000`: 197,802 repunits hashed (values up to ~4000 digits),
plus discriminant test on each length-≥4 value.
**Collisions: exactly 31 and 8191.** This covers the H3 region far beyond the value
bound in the length direction (e.g. `R_2000(100) ≈ 10^3998`).

### 2c. Base 2, length-3 partner — 315 s

`R_n(2)=2^n−1` has a length-3 partner only for **n = 5 and n = 13**, for `4 ≤ n ≤ 100000`
(discriminant/isqrt on up to 30k-digit numbers). Note this is the Mersenne-vs-`R_3`
equation; the two hits are exactly the known solutions' base-2 sides.

Honest framing: §2a is ~10^18, far below Grantham's prime exclusion to 10^700 and
below what serious searches reach; its value is API/sanity validation and confirming
the H1/H2/H3 split has no small missed case, nothing more.

## 3. Prime-divisor structure vs manuscript `thm:repunit`

Manuscript statement (beal-main.tex:3178, read verbatim): *"For integers x≥2 and n≥12,
some prime occurs to order one or two in N_n(x)"* — "order" here is the **valuation**
`v_p(N_n(x)) ∈ {1,2}`, i.e. `N_n(x)` is never 3-full for `n ≥ 12`. It is **not** a
statement about multiplicative order. Both were tested.

### 3a. Valuation statement (the actual theorem)

- Grid `n=12…40, x=2…60` (1,711 samples): **1,641 verified** by exhibiting a prime
  divisor with `v_p ∈ {1,2}` (trial division to 10^6 + primality of residual);
  **0 failures**; 70 unresolved (residual composite after trial division — a factoring
  limitation, not evidence against; concentrated at prime lengths 13…37, where all
  prime factors are `≡1 mod n` or `=n`, hence large).
- Wide grid `n=12…200, x=2…20` (3,591 samples): **3,371 verified, 0 failures**,
  220 unresolved (again mostly prime `n`).
- Follow-up: searching primitive prime divisors `p = kn+1`, `k ≤ 200000`, resolved
  54 of 278 unique unresolved samples (all with `v_p=1`); the rest have smallest
  primitive factor beyond that bound (e.g. `R_67(2)`-type values). No sample anywhere
  was fully factored with all `v_p ≥ 3`.
- Contrast `n<12`: fully-factored all-`v_p≥2` examples for bases ≤200 are exactly the
  Nagell–Ljunggren solutions `R_3(18)=343=7³`, `R_4(7)=400=20²`, `R_5(3)=121=11²`,
  none for `6≤n≤11` — consistent with the manuscript corollary's shape.
- In all 754 completely factored samples in the first grid, `min_p v_p = 1` exactly
  (never even 2 as the minimum). The theorem's "one or two" is not tight on samples;
  `v_p=1` for some `p` held in every completely factored case. (Do not formalize the
  stronger claim — it is presumably false in general / unproved; just noting data.)

### 3b. Multiplicative-order structure (for transfer to `R_m(x)=R_n(y)`)

On the 754 completely factored samples (`n=12…40, x=2…60`), 5,226 prime divisors:

| type | count |
|---|---|
| primitive: `ord_p(x)=n` (then `n ∣ p−1`, verified, no exceptions) | 1,706 |
| non-primitive `ord_p(x)<n`, `p ∣ n` | 499 |
| non-primitive `ord_p(x)<n`, `p ∤ n` | 2,984 |
| order not certified (`p−1` hard to factor) | 37 |

Key correction to the naive hope: **`p ∣ R_n(x)`, `p ∤ n` does NOT imply `ord_p(x)=n`**
for composite `n` — 2,984 counterexamples, all explained by `ord_p(x)=d` for a proper
divisor `d∣n`, i.e. `p ∣ R_d(x) ∣ R_n(x)` (e.g. `x=2,n=12,p=5`, ord 4; `p=7`, ord 3).
The clean statements are:

- `ord_p(x) ∣ n` always (asserted on every prime divisor; no exceptions).
- Primitive divisor (`ord=n`) ⇒ `p ≡ 1 (mod n)`, so `p ≥ n+1`, in fact `p ≥ 2n+1`
  unless `p=n+1` prime. Primitive divisor present in 746/754 complete samples
  (8 undecided due to uncertified orders, 0 confirmed absent) — Zsigmondy territory,
  with its known exceptions to check before formalizing.
- **Prime length `n` is clean**: complete samples for `n∈{13,17,19,23,29,31,37}`,
  `x=2…60` (177 samples, 467 prime divisors): every prime divisor is `p=n` (8 times)
  or `p≡1 (mod n)` (459 times), **no others**. This is the usable form for H1/H2 when
  the long length is prime: any prime divisor of the common value either is `n` or is
  `1 mod n`, hence `≥ 2n+1` or `=n`.
- Small-order prime divisors are abundant for composite `n` precisely via divisor
  lengths — which is why the manuscript proof treats `n=12,14,15` by factoring through
  `R_d(x)` (`R_15=R_3·R_5(x³)` etc.) rather than by order arguments alone.

Transfer warning: `thm:repunit` (not 3-full) is tailored to perfect powers
`R_n(x)=y^q`, `q≥3`. A Goormaghtigh collision `R_m(x)=R_n(y)` does not make either side
a perfect power, so the theorem does **not** directly constrain collisions; §3b's
primitive-divisor/`p≡1 mod n` facts are the parts that plausibly transfer.

## 4. Elementary lemmas (all verified exhaustively on stated grids)

All true on grids: `x≤300, n≤60` unless noted.

1. `(x−1)·R_n(x) = x^n − 1`; recurrence `R_{n+1}(x) = x·R_n(x)+1 = R_n(x)+x^n`.
2. `R_n(x) ≡ n (mod x−1)`; sharper: `gcd(R_n(x), x−1) = gcd(n, x−1)`.
3. `d ∣ n ⇒ R_d(x) ∣ R_n(x)`; sharper, clean: **`gcd(R_m(x), R_n(x)) = R_{gcd(m,n)}(x)`**
   (verified `2≤x<80, 3≤m,n<50`, ratio always 1 — no parity correction needed).
4. Bounds: `x^(n−1) < R_n(x) < (x+1)^(n−1)` and `R_n(x) < 2x^(n−1)` (`x≥2`).
   Hence size determines length-vs-base comparisons; `x>y, R_m(x)=R_n(y) ⇒ m<n` type
   sandwiching is available elementarily.
5. Parity/mods: `x` even ⇒ `R_n(x)` odd; `x` odd ⇒ `R_n(x)≡n (mod 2)`;
   `R_n(x)≡1 (mod x)`, `≡1+x (mod x²)`, `≡1 (mod x+1)` if `n` odd, `≡0` if `n` even.
   Even length: `R_{2k}(x)=R_k(x)(x^k+1)`, `(x+1)∣R_{2k}(x)` — both-lengths-even
   values are composite in two ways (H2/H3-relevant). Mod 4 for even length:
   `x≡0⇒1, x≡2⇒3, x≡1⇒0 or 2 (n≡0/2 mod 4), x≡3⇒0`.
6. Length 3: `4R_3(x)−3=(2x+1)²`; `x²<R_3(x)<(x+1)²` (never a square);
   `N=R_3(z) ⇔ 4N−3` is an odd square. This is the H1/H2 interface.
7. Prime divisors: `p∣R_n(x) ⇒ p∤x` and `ord_p(x)∣n`; `n` prime ⇒ `p=n` or `p≡1 mod n`;
   primitive `p` ⇒ `n∣p−1`.

### Recommended first Lean chunk (API the H1/H2/H3 steps need)

In dependency order, all elementary (Finset.sum / geom_sum API, `omega`/`nlinarith`-friendly):

1. `repunit_succ : repunit x (n+1) = x * repunit x n + 1` and
   `repunit_eq : repunit x 3 = x^2+x+1` (+ `repunit x 4` unfold) — normalization.
2. `mul_repunit : (x-1) * repunit x n = x^n - 1` for `1≤x` (or `(x-1+1)`-free form
   `x^n = (x-1)*repunit x n + 1` to avoid Nat subtraction).
3. `pow_lt_repunit : x^(n-1) < repunit x n` and `repunit_lt : repunit x n < (x+1)^(n-1)`
   (for `2≤x, 3≤n`) — the sandwich every case split uses; corollary: base/length
   monotonicity + injectivity in each argument.
4. `repunit_mod_sub_one : repunit x n % (x-1) = n % (x-1)` and
   `gcd_repunit_sub_one : Nat.gcd (repunit x n) (x-1) = Nat.gcd n (x-1)`.
5. `repunit_dvd_of_dvd : d ∣ n → repunit x d ∣ repunit x n`, and if cheap
   `gcd_repunit : Nat.gcd (repunit x m) (repunit x n) = repunit x (Nat.gcd m n)`.
6. `even_length_factor : repunit x (2*k) = repunit x k * (x^k+1)` + parity lemma
   (`x` even ⇒ odd; `x` odd ⇒ parity = `n` parity) — H2 entry points.
7. `four_mul_repunit_three_sub_three : 4 * repunit x 3 = (2*x+1)^2 + 3` — H1/H2
   discriminant interface, subtraction-free.
8. (Stretch, needs `ZMod p` / order API) prime-length divisor lemma:
   `p ∣ repunit x n → Nat.Prime n → p = n ∨ n ∣ p-1`.

## 5. Bounded verification in Lean kernel (no `native_decide`)

Benchmark (Lean 4.33.1, core only, `lean_decide_bench.lean`): kernel `decide` merely
**summing** length-4 repunits for bases `2…N+1` took user time 0.9 s (N=1,000),
6.5 s (N=10,000), 35.3 s (N=50,000) — superlinear, and collision detection
(sort/dedup/discriminant per value) costs strictly more; `maxRecDepth` must be raised
by hand. Extrapolating, a reflection checker reaching value 10^18 (1.04M length-≥4
values + discriminant tests) is hours-scale kernel time at best, likely memory-bound;
a realistic `decide` bound is value ≲10^12–10^14 in minutes. Python did 10^18 in 2.7 s.

Verdict: **worthless as mathematical progress** against Grantham (no new Goormaghtigh
*primes* below 10^700) and against §2's trivial Python bound. Its only legitimate use
is closing a small residual finite case *after* an analytic argument reduces to one
(e.g. bases ≤ 50,000), where a verified reflection checker + `decide` is the right
tool — design the checker then, not now.

## Bottom line

No counterexample anywhere searched (value ≤10^18 complete; bases ≤100 × lengths
≤2000; base 2 to length 100,000 vs length 3); manuscript `thm:repunit` consistent
with all 5,302 samples tested (0 failures, unresolved = factoring limits at prime
lengths); the transferable structure is primitive divisors / prime-length
`p=n or p≡1 mod n`, not 3-fullness. First Lean chunk: the 7 elementary API lemmas in §4.

---

# Round 2 — verification of Jay's abc-finiteness sketch (Dr. Leo Park)

Script/output: `computational_round2.py` (179 lines) + `computational_round2.log`
(58 lines), exit 0, all assertions passed. Exact `Fraction`/big-int arithmetic for
exponents and the Case-2 constant; sympy for identities. The sketch's missing
equations were reconstructed; both reconstructions reproduce the sketch's stated
exponents (and, in Case 2, its exact constant), which is strong evidence the
reconstruction is the intended one. Nothing here verifies Family 383 abc itself.

## Case 1 (n ≥ 4): bound chain and ε = 1/40 — VERIFIED

Triple `a=y^n(x−1), b=y−x, c=x^m(y−1)`, `a+b=c` ⟺ repunit equality (symbolic ✓).
Dividing by `g=gcd(a,b,c)` gives pairwise coprime `a',b',c'` (a prime dividing two
divides the third).

- **x-bound:** `x^n ≤ x^{m−1} < R_m(x)=R_n(y) < 2y^{n−1}` (last step:
  `R_n(y)/y^{n−1}=Σy^{−i}<1/(1−1/y)≤3/2` for `y≥3`; grid max ratio ≈1.500).
  Hence **`x < 2^{1/n} y^{1−1/n}`** exactly as sketched
  (n=4: `x<1.189207·y^{3/4}`; n=5: `1.148698·y^{4/5}`).
- **Radical:** `rad(a'b'c') ≤ [y(x−1)]·[(y−x)/g]·[x(y−1)] < x²y³
  < 2^{2/n}y^{5−2/n} < 2y⁵` (exponent `2(1−1/n)+3=5−2/n` exact).
- **Reconstructed main inequality:** `c'/rad ≥ x^{m−1}/[y(x−1)(y−x)]
  > y^{n−3}/(2x) > 2^{−1−1/n}y^{n−4+1/n}` (using `x^{m−1}>y^{n−1}/2` from
  `R_m(x)<2x^{m−1}`, and the x-bound). abc gives `c'/rad ≤ K_ε·rad^ε < K_ε(2y⁵)^ε`.
- **ε arithmetic (exact):** `ε=1/40`, `5ε=1/8`. n=4: LHS exponent
  `n−4+1/n=1/4`, net `1/4−1/8=1/8>0` ✓. n=5: net `43/40=1.075`; general net
  `n−4+1/n−1/8 > n−33/8 ≥ 7/8` for n≥5 ✓ (sketch's `n−4.125`). So y (and via
  `y≥3`, n) is bounded in terms of `K_{1/40}`; `2^{m−1}<2y³` then bounds m.
- n=4 constant under this reconstruction: `y^{1/8}<2^{51/40}K_{1/40}=2.419988·K`,
  i.e. **`y < 1176.27·K_{1/40}⁸`**. The `K⁸` is forced by the sketch's 1/8; the
  prefactor 1176 depends on the reconstructed chain.

## Case 2 (n = 3, m ≥ 6): identity, bounds, ε = 1/22 — VERIFIED

- `y²+y+1=(u²+3)/4` for `u=2y+1` (symbolic ✓), so `R_m(x)=y²+y+1` ⟺
  **`4x^m=(x−1)u²+(3x+1)`** ✓ (checked at 8191: `32768=32761+7`).
- `2x(x−1)(3x+1)=6x³−4x²−2x<6x³` ✓; `2x(3x+1)≤7x²` for `x≥2` ✓ (equality x=2;
  both verified x=2..9999).
- **Reconstructed chain:** triple `A=(x−1)u², B=3x+1, C=4x^m`;
  `rad ≤ 2x(x−1)(3x+1)u/g < 6x³u` (one power of u ✓); `C>A` gives
  `c'/rad > u/[2x(3x+1)] ≥ u/(7x²)`; abc: `c'/rad < K_{1/22}(6x³u)^{1/22}`, so
  `u^{21/22} < 7·6^{1/22}K_{1/22}x^{47/22}`. Lower bound: `x^m≥32x>3x+1`
  (x≥2,m≥6) ⇒ `(x−1)u²=4x^m−(3x+1)>3x^m` ⇒ `u>√3·x^{(m−1)/2}`.
- **Exponent (exact):** `21(m−1)/44 − 47/22 = (21m−115)/44` ✓.
  m=6: `1/4=0.2500`; m=7: `8/11≈0.7273`; m=8: `53/44≈1.2045`; m=13: `79/22≈3.5909`.
- **Constant:** `7·6^{1/22}/3^{21/44} = 4.4952265993 < 5` ✓, proved exactly by
  big ints: raising to the 44th power, `36·7⁴⁴ < 3²¹·5⁴⁴` (RHS/LHS≈108.05).
  Hence `x^{(21m−115)/44} < 4.4952·K_{1/22} < 5K_{1/22}`; m=6 gives `x<(5K)⁴`,
  and `x≥2` bounds m. Sanity at 8191: triple (32761, 7, 32768), g=1, rad=2534,
  abc would need `K_{1/22} ≥ 9.0558` — no tension.

## Case 3 ((3,5)) squeeze — VERIFIED

`(2y+1)²=4x⁴+4x³+4x²+4x+1`; `(2y+1)²−(2x²+x)²=3x²+4x+1>0`;
`(2x²+x+1)²−(2y+1)²=x(x−2)` (both symbolic ✓). x≥3: strictly between consecutive
squares; x=2: `2y+1=11`, y=5 (31). Discriminant search x=2..10⁶: only (2,5). ✓

## Case 4 ((3,4)) — VERIFIED as far as computation goes

`y²+y=x³+x²+x`, (a₁..a₆)=(0,1,1,1,0): b₂=4,b₄=2,b₆=1,b₈=0, **Δ=−19** ✓.
**#E(F₅)=3**: affine points exactly (0,0),(0,4), plus ∞ ✓ (brute force).
Tangent at (0,0) is y=x, meeting E in `−x³=0` (triple) ⇒ P=(0,0) has order 3 ✓.
Discriminant search (`4(x³+x²+x)+1` a perfect square, C/OpenMP, ~21 s):
**zero hits for x=2..10⁹**. (Rank 0 / torsion = full E(Q) is not a computational
claim here — that part rests on the cited descent, not on this search.)

## Part 4: what K_{1/40} would have to be (Case 1, n=4)

From `y < 1176.27·K⁸`, `x<2^{1/4}y^{3/4}`, `2^{m−1}<2y³`:

| K_{1/40} | y bound | x bound | m bound |
|---|---|---|---|
| 10¹⁰ | 1.176×10⁸³ | 10⁶²·³⁸ | m ≤ 829 |
| 10¹⁰⁰ | 1.176×10⁸⁰³ | 10⁶⁰²·³⁸ | m ≤ 8005 |
| 10¹⁰⁰⁰ | 1.176×10⁸⁰⁰³ | 10⁶⁰⁰²·³⁸ | m ≤ 79758 |

Enumeration is hopeless at any of these: the m=5 slice alone has ~10⁶²·⁴ values
of x even for K=10¹⁰ — at an (unrealistic) 10¹⁸ checks/s that is ~10⁴⁴·⁴ s
≈10³⁶·⁹ years. Contrast: K=1 ⇒ y<1176 (trivial); K=10 ⇒ y<1.176×10¹¹;
K=100 ⇒ y<1.176×10¹⁹. Threshold for y≤10¹² is **K_{1/40} ≤ 13.07**. So the
finiteness is purely qualitative unless the explicit abc constant is
astonishingly small (≲13) or a non-enumerative finisher (S-unit / cover-height)
replaces brute force. This quantifies the sketch's "remaining wall" exactly.

**Round-2 bottom line:** every checkable inequality, identity, exponent, and
constant in the sketch is correct; both missing main inequalities reconstruct
uniquely to chains matching the stated exponents/constants. Cases 3–4 are
elementary/computationally clean (Case 4 modulo rank-0 input). Cases 1–2 give
genuine finiteness *conditional on explicit abc*, but with `y≲1176·K_{1/40}⁸`
the residual search is infeasible for any plausible K — the wall is real and now
quantified.
