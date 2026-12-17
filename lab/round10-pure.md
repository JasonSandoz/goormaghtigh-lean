# Round 10 — Pure Mathematician: BGK gate, H2 `a = s^2+1`, Richaud–Degert / moonshot scoping

Notation throughout (Jay orientation): `R_M(a) = R_N(b)`, `a` = smaller base /
longer length `M`, `b` = larger base / shorter length `N`. Solutions
`(a,b,M,N) = (2,5,5,3), (2,90,13,3)`. H1: `N=3`, `M` odd `>= 5`.
H2: `N=3`, `M` even `>= 4`. H3: `M,N >= 4`.
No Lean, no builds, no heavy computation were used; lightweight exact/float
arithmetic only, as instructed.

## Verdicts up front

| Gate | Verdict |
|---|---|
| 1a. "Prop 2.1 / Theorem 1 gives `2 <= a <= 39` in H1" as stated in the roadmap | **FAIL** — misattribution. Theorem 1 gives `a <= 46655` in H1; Prop 2.1 gives no bound on `a` at all. |
| 1b. The bound `2 <= a <= 39` across all odd `M >= 5` in H1 is true in BGK | **PASS** — it is proved in §5.1 (pp. 5719–5720), the sharpened `n=3` case of the proof of Theorem 2, plus two explicitly-checked exceptional ranges and the `M=5` case. |
| 2. H2: `a = s^2+1` impossible for all even `M >= 4` | **PASS** — every step verified; the argument is exact and elementary. It also kills `a=2` in H2 outright. |
| 3a. Richaud–Degert Pell families as an H2 closure route | **FAIL as closure; PASS as density-zero fragment programme** — seed-orbit classification is the real gate, family by family; `a = s^2` (`D = s^2-1`) is the only family I judge plausibly elementary. |
| 3b. Moonshot coupled-cofactor height probe | **FAIL for H2** (rates provably short at `N=3`, cofactor `b-1` is `~sqrt(value)`); **speculative-only for H3**, and conditional on unverified OpenAI machinery. Zero Lean budget is the right call. |

---

## 1. BGK gate (lead)

### 1.0 Source acquisition

Fetched successfully from the roadmap URL (no need for a substitute copy):

- `~/workspace/goormaghtigh/lab/BeGhKr-TAMS-2020.pdf` (452 KB, 39 pages,
  sha256 `95e8b4852de886596e62794f42760a1132db4c5f7ebc1ff93604e5c863a57989`),
  text extracted to `BeGhKr-TAMS-2020.txt` in the same directory via `pdftotext -layout`.
- Bibliographic identity confirmed from the PDF itself: Bennett–Gherga–Kreso,
  "An old and new approach to Goormaghtigh's equation", *Trans. Amer. Math. Soc.*
  **373** (2020), no. 8, pp. 5707–5745, doi:10.1090/tran/8103. This is the published
  version (author offprint), not a preprint. Literature-proved status: peer-reviewed.

**Orientation check.** BGK's equation (1) (p. 5707) is
`(x^m - 1)/(x - 1) = (y^n - 1)/(y - 1)`, `y > x > 1`, `m > n > 2`, with solutions
`(x,y,m,n) = (2,5,5,3)` and `(2,90,13,3)`. This is *exactly* Jay's orientation:
`x = a`, `y = b`, `m = M`, `n = N`. No translation trap. (Desk notation is the
reverse; do not import desk letters here.)
The hypothesis `b > a` is automatic in H1/H2: if `b <= a` then
`b^2+b+1 <= a^2+a+1 < R_M(a)` for `M >= 4`, `a >= 2`.

### 1.1 Theorem 1 — exact statement (p. 5708)

With `d = gcd(m-1, n-1) > 1` (their eq. (4)):

> **Theorem 1.** If there is a solution in integers `x, y, n, m` to equation (1),
> satisfying (4), then `x < (3d)^{4n/d} <= 36^n`. In particular, if `n` is fixed,
> there is an effectively computable constant `c = c(n)` such that `max{x,y,m} < c`.

Two roadmap claims audited against this:

- "Zero BHV/Baker, zero M-dependence" for the bound (5): **true**. The bound
  `a < (3d)^{4N/d}` depends only on `N` and `d`. (The *second* sentence,
  bounding `max{x,y,m}` for fixed `n`, is where they cite Baker [2] — that part
  is not Baker-free, and is not needed for us.)
- But in H1 (`N=3`, `M` odd `>= 5`, so `d = gcd(M-1,2) = 2`), Theorem 1 gives
  `a < (3*2)^{12/2} = 6^6 = 46656`, i.e. **`a <= 46655`, not `a <= 39`**.
  The roadmap's missing display presumably hid exactly this gap.

For H3 the same formula is the whole story in general: `a < (3d)^{4N/d} <= 36^N`,
exponential in the *short* length `N`, uniform in `M`. Useful for fixed small `N`
(see §1.4), useless as a uniform H3 bound. The roadmap's "same module for the
`gcd >= 2` slice" is correct only with that `36^N` price tag attached.

### 1.2 Proposition 2.1 — exact statement (p. 5712), and what it does not do

Setup (§2, pp. 5709–5712): write `M-1 = d*m0`, `N-1 = d*n0`. Assume `a >= 40`
throughout §2. Expand `(1 - 1/b)^{-1/d}`-type series: with
`A_k(d)` the coefficients of `(1 - 1/X)^{-1/d} = sum_k A_k(d) X^{-k}`, and the
denominator-clearing factor
`C(k,d) = d^k * prod_{p|d} p^{ord_p(k!)}` (so `C(k,d) A_k(d)` is an integer,
quoted from Nesterenko–Shorey), set
`P = C(n0,d) a^{m0}`, `Q = C(n0,d) sum_{k=0}^{n0} A_k(d) b^{n0-k}`, and
`Lambda = P - ((a-1)/a)^{1/d} Q` (their (15)–(16); note the roadmap's
"`Lambda = P - ((a-1)/a)^{1/d} Q` small in `b`" is right, but `P,Q` are the
`C(n0,d)`-scaled integers above, and the smallness is `O(1/b)`, not `O(b^{-something large})`).

> **Proposition 2.1.** Suppose `(x,y,m,n)` is a solution in integers to (1),
> with (4) and `x >= 40`. If `Lambda` is defined via (16), then
> `0 < Lambda < 0.779 C(n0,d) / (d y)`.

That is all it says: a positive linear form in `1` and `((a-1)/a)^{1/d}` of size
`O(1/b)`. **It bounds nothing by itself.** The roadmap sentence
"Prop 2.1 ⇒ 2 ≤ a ≤ 39 across ALL odd M ≥ 5" is false as an implication;
the bound comes from confronting Prop 2.1 with a second, Padé-built linear form
`delta` (§3) via a determinant/nonvanishing argument (Lemma 3.1, Prop 3.2),
then optimising parameters (§§4–5).

**H1 specialisation of Prop 2.1** (my deduction, elementary): `d=2`, `n0=1`,
`m0 = (M-1)/2`, `C(1,2) = 2`, `A_0 = 1`, `A_1 = 1/2`, so `P = 2 a^{m0}`,
`Q = 2b+1`, and Prop 2.1 reads

```
0 < 2 a^{m0} - sqrt((a-1)/a) (2b+1) < 0.779 / b        (a >= 40).
```

Positivity is in fact elementary for all `a` (square both sides:
`((a-1)/a)(4R_M(a)-3) = 4a^{M-1} - (3a+1)/a < 4a^{M-1}`); the content is the
upper bound. Sanity: at the two solutions (`a=2 < 40`, so Prop 2.1 does not
apply) `Lambda = 0.2218…` and `0.01367…`, both positive but larger than
`0.779/b` — consistent with the `a >= 40` hypothesis being load-bearing for the
constant, via the `(8)` comparison `b^{n0} < 1.013 a^{m0}` at `a >= 40`.

### 1.3 Where `a <= 39` actually comes from: §5.1 (pp. 5719–5720)

§5 sharpens Theorem 1 for `N ∈ {3,4,5}` with better Padé parameter choices.
The `n=3` case (§5.1) is a complete proof that **`a >= 40` is impossible in H1**,
i.e. `2 <= a <= 39` for every odd `M >= 5`. Structure, with `m1 = ceil(2 m0 / 7)`,
`m2 = m0 + m1`, `alpha = m2/m1 <= 9/2`:

1. Remainder bound (43) + Prop 2.2 (`2^k <= C(k,2) < 4^k`) + the calculus bounds
   (31)–(32) on `M(alpha, a)` give `|delta| < 0.031` (needs `a >= 40`, `alpha <= 9/2`).
2. Prop 3.2 (determinant lower bound) then gives `|Q1| > 2.477 a^{2 m0}` (their (44);
   constant check: `1.28 * d * (1 - 1.039*0.031) = 2.56 * 0.9678 = 2.4776` ✓).
3. **Large `m0 >= 96`:** Prop 3.3 upper bound
   `|Q1| < 6.81 * 14.95^{m1} (4a)^{m0+m1}` (constants: `sqrt(a/(a-1)) <= sqrt(40/39)`,
   `(alpha+1)^2/alpha <= 6.72` at `alpha=9/2`, `e(alpha+1) <= 5.5e = 14.95`,
   `C(m2,2) < 4^{m2}` — all check out), hence
   `a^{m0-m1} < 2.75 * 14.95^{m1} 4^{m0+m1}` (their (45)).
   I recomputed the resulting bound: `m0=96 ⇒ a < 38.73`, decreasing thereafter
   (asymptotic limit `exp((2 ln 14.95 + 9 ln 4)/5) ≈ 35.8`). Contradiction with `a >= 40`. ✓
   Note the margin: asymptotic `35.8` vs threshold `40` is ~12% in `a` — some slack
   for cruder formalised estimates, but not an order of magnitude.
4. **Small `m0 <= 95`:** Prop 3.4 (elementary coefficient bound, needs
   `a > m1 m2/(m1+m2)`, satisfied since `m1 <= 28 < 40 <= a`) gives
   `a < ( C(m2,2) binom(m1+m2, m1) / 2.415 )^{1/(m0-m1)}`.
   I recomputed this for all `m0 = 2..95` with exact `C(k,2) = 2^{k+v2(k!)}`:
   the bound is `< 40` for every `m0` **except exactly the two exceptions the
   paper names**: `m0 = 4` (bound `108.96`, paper: `a <= 108`) and
   `m0 = 18` (bound `40.10`, paper: `a <= 40`). ✓ Independent reproduction exact.
5. **Exceptions discharged by direct check** (paper, p. 5720): `m0=18` means
   `M=37, a=40`; `m0=4` means `M=9, 40 <= a <= 108`; "we may easily check that
   there are no corresponding solutions". I verified both by discriminant
   (`4R_M(a)-3` a perfect square?): no hits. In Lean terms these are already
   covered: `M=9` is the lab's proved `case39` (Runge, all `a`), and
   `(M,a) = (37,40)` is a single discriminant check.
6. **The `M=5` case (`m0=2`)**: §2 (p. 5709) invokes Théorème II of
   Karanicoloﬀ [15] — the only solution with `n0=1, m0=2` is `(2,5,5,3)` — to
   assume `m0 >= 3` thereafter. So BGK's §5.1 as written covers `M >= 7`;
   `M=5` is imported. For us this is free: `M=5` is the lab's proved Runge
   `case35` (`a=2, b=5` only). (My recomputation in step 4 shows the Prop 3.4
   bound also gives `a < 40` at `m0=2,3`, but the paper's chain — Lemma 3.1
   needs `m0 > n0`, satisfied, yet the global `m0 >= 3` supposition is in force —
   should not be stretched silently in a formalisation; use `case35` for `M=5`.)

**Conclusion of gate 1b: PASS.** `2 <= a <= 39` across all odd `M >= 5` in H1 is
literature-proved (BGK §5.1 + Karanicoloﬀ/`case35` for `M=5`), unconditional,
no Baker/BHV. The 38 remaining fixed-base equations are `R_M(a) = b^2+b+1`,
`a = 2..39`, `M` odd — of which `a=2` is Ramanujan–Nagell (already on main),
leaving 37. **Warning on value:** BGK §5.5.1 (pp. 5723–5724) finishes those 37
bases by reducing each (split `M mod 3`) to integral points on elliptic curves
`Y^2 = X^3 - k` and calling Magma's `IntegralPoints`. That finisher is not
Lean-feasible today. So formalising §5.1 buys an unconditional `a <= 39` wall
in H1, *not* an H1 closure; compare the Le-conditional Pell closure already in
hand, which closes H1 modulo one named hypothesis. BGK's marginal value is
(a) unconditionality, (b) the H3 `gcd >= 2` slice below. Price accordingly.

### 1.4 H3 slice — what the same module gives

- General: `a < (3d)^{4N/d}` (Theorem 1), `d = gcd(M-1,N-1) >= 2`. Odd–odd pairs
  have `d >= 2` but the bound is `<= 36^N` — only a fixed-`N` finiteness.
- Sharpened small-`N` cases proved in §5: `N=4, d=3` (`M ≡ 1 mod 3`): `a <= 84`
  (§5.2, `a >= 85` contradicted, five exceptional `(m0, a)` ranges checked directly);
  `N=5, d=2`: `a <= 719` (§5.3); `N=5, d=4`: `a <= 299` (§5.4). The table on
  p. 5719 (`x0(6)=230, x0(7)=11647, x0(8)=492, x0(9)=195712, x0(10)=72043`)
  is stated only "provided we assume `m >= m0(n)`" for unspecified effective
  `m0(n)` — **not** a proved bound for all `M` at those `N`; do not quote it as one.
- Ratio family `M-1 = 3(N-1)` (fencepost `k=3` failure zone): `d = N-1`, bound
  `a < (3(N-1))^{4N/(N-1)} ≈ 81 (N-1)^4`-ish — polynomial in `N`, still not uniform.

### 1.5 Padé proof structure map (§§2–4), with formalisation notes

1. **First linear form** (§2): Prop 2.1 above. Ingredients: binomial series for
   `(1-1/X)^{-1/d}`, coefficient bounds `A_k(d)` quoted from Nesterenko–Shorey
   (displayed eq. (14) of [22]), mean value theorem. For `d=2, n0=1` this collapses
   to the explicit `Lambda` in §1.2 — formalisation-cheap. For general `d` the
   `A_k(d)` bounds and `C(k,d)` integrality are real work; Prop 2.2's proof (§7,
   pp. 5740–5743) is heavy analytic number theory for general `d`, but for `d=2`
   it is `C(k,2) = 2^{k+v2(k!)}`, `v2(k!) < k` — elementary.
2. **Padé approximants** (§3, pp. 5712–5713): off-diagonal approximants to
   `(1+z)^{1/d}` at `z = -1/a`, degrees `m1 < m2`, `m2 - m1 = m0`, defined by the
   contour integral `I_{m1,m2}(z)` and residues, giving explicit finite binomial sums
   `P_{m1,m2}(z)`, `Q_{m1,m2}(z)` (their (18)–(19)) and remainder integral (20).
   Scaled integers `C0, P1, Q1` (their (21)) with
   `delta = C0 P1 - ((a-1)/a)^{1/d} Q1`; integrality is quoted from
   Chudnovsky's Lemma 3.1 [9]. Roadmap's "explicit finite binomial sums" is right;
   "determinant pure algebraic identity" is **not** what happens — see next item.
3. **Nonvanishing** (Lemma 3.1, p. 5714): `P Q1 - C0 P1 Q ≠ 0` is proved
   *p-adically*: for `p | d`, `ord_p` of the two terms differ because
   `m0 > n0` (this is where `M > N` quantitatively enters), giving
   `|Lambda Q1 - delta Q| >= C(n0,d) a^{m0}` (their (24)), hence the lower bound
   Prop 3.2: `|Q1| > 1.28 d (1 - 1.039|delta|) a^{m0 + m0/n0}`.
   For `d=2` this is a 2-adic valuation computation — elementary but fiddly;
   it is *not* a determinant identity one can `ring`-check.
4. **Upper bounds on `|Q1|`**: Prop 3.4 (pp. 5714, 5716) is an elementary
   coefficient-ratio argument (geometric decay of `f(k)` past `k=m1`) — the
   formalisation-friendly one, but only sharp when `a` is large relative to `m1`.
   Prop 3.3 (pp. 5714–5715) is the hard analytic piece: a saddle-point bound via
   `r(alpha, 1/a)`, `M(alpha, a)` (their (28)–(32), calculus + mean value theorem),
   needed when `m0` is large (i.e. `M` large) at fixed `a >= 40`. Any Lean port
   lives or dies here. The remainder integral (20)/(22) likewise needs a
   contour-free derivation (Beta-integral / hypergeometric series tail at
   `z=-1/a`); plausible, not present in Mathlib.
5. **Parameter choice**: §4 (`m1 = floor(m0/(2n0))`) proves Theorem 1;
   §5 retunes (`m1 = ceil(2m0/7)` for `N=3`) to reach `a <= 39`. The tuning is
   where the constant is won; a formalisation must reproduce it, including the
   finite `m0 <= 95` computation (exact rational arithmetic over 93 values of
   `m0` — in Lean this is a `decide`-able inequality only after clearing the
   `1/(m0-m1)`-power, i.e. checking `40^{m0-m1} * 2.415 > C(m2,2) binom(m1+m2,m1)`
   as integers; the two exceptions are genuine and must be split out).

**Honest formalisation estimate (deduction, not literature):** the `d=2, N=3`
specialisation (§§2–3 + 5.1) is a substantial analytic formalisation —
integrality of `C0,P1,Q1` without Chudnovsky, remainder integral without contours,
Prop 3.3 saddle bound, 2-adic nonvanishing, finite check. Order of magnitude
several hundred to >1000 lines with real risk in Prop 3.3; the general-`d`
module (H3 slice) is strictly harder (Prop 2.2 §7 alone is a paper section).
This is not a quick sprint item, and §1.3's value warning applies.

---

## 2. H2: `a = s^2 + 1` impossible — full verification

Setting: `N=3`, `M=2k`, `k >= 2`, equation `b^2 + b + 1 = R_{2k}(a)`.

**Step 1 (the Pell form).** `(2b+1)^2 + 3 = 4(b^2+b+1) = 4 R_{2k}(a)`, and
`(a-1) R_{2k}(a) = a^{2k} - 1`. With `D = a-1`, `X = 2a^k`, `Y = 2b+1`:

```
X^2 - D Y^2 = 4a^{2k} - (a-1)(4R_{2k}(a) - 3)
            = 4a^{2k} - (4a^{2k} - 4) + 3(a-1)
            = 3a + 1 = 3D + 4.
```

Jay's form `X^2 - D Y^2 = 3D + 4`, `X = 2a^k` is **correct**, with `Y = 2b+1`
(the roadmap's missing display). Note this holds for *every* `a` in H2, square
`D` or not — it is the starting point of §3 below too.

**Step 2 (factorisation).** If `a - 1 = s^2` (so `a = s^2+1`, `s >= 1` since
`a >= 2`), then over `ℤ`:

```
(X - sY)(X + sY) = X^2 - s^2 Y^2 = 3s^2 + 4.
```

**Step 3 (positivity ⇒ Jay's bound).** `X + sY = 2a^k + s(2b+1) > 0` trivially.
Since the product `3s^2+4 > 0`, also `X - sY > 0`; being a positive integer,
`X - sY >= 1`, hence

```
2a^k + s(2b+1) = X + sY <= (X - sY)(X + sY) = 3s^2 + 4.        (*)
```

Exactly Jay's claimed bound. (No sign ambiguity, no need for `b > a`.)

**Step 4 (gap).** `k >= 2` and `a = s^2+1` give
`2a^k >= 2(s^2+1)^2 = 2s^4 + 4s^2 + 2`, so even dropping the positive term
`s(2b+1)` from `(*)`:

```
(3s^2 + 4) - 2a^k <= 3s^2 + 4 - (2s^4 + 4s^2 + 2) = -(2s^4 + s^2 - 2) <= -1
```

for `s >= 1` (at `s=1`: `2+1-2 = 1`). Jay's gap `2s^4 + s^2 - 2 >= 1` is
**exact**. Contradiction with `(*)`. ∎

**Gate 2: PASS, every step.** Remarks:

- This kills `a ∈ {2, 5, 10, 17, 26, 37, 50, 65, 82, 101, 122, 145, 170, 197, 226, 257, 290, …}`
  (i.e. `a-1` a perfect square) in H2 for **all** even `M >= 4`, in ~5 lines of
  `nlinarith`-grade arithmetic once Step 1 is in hand. In particular **`a=2`
  in H2 is dead elementarily** (`s=1`: `(2^{k+1}-(2b+1))(2^{k+1}+(2b+1)) = 7`,
  impossible for `k>=2`) — the Banwait Ramanujan–Nagell port is *not* needed
  for H2 `a=2`; its value is H1-template only. The roadmap should be corrected
  on this point.
- Not subsumed by the desk H2 branch congruences: branch A (`a ≡ 0 mod 6`) needs
  `s^2 ≡ 5 mod 6`, impossible, so there it is vacuous; but branch B
  (`a ≡ 2 mod 18`) allows `s^2 ≡ 1 mod 18`, e.g. `s=17, a=290`, which this
  argument newly kills. Genuine, if density-zero, content.
- Sharpness: `k >= 2` is essential (at `k=1`, `M=2=N-1` is outside the problem
  and the gap is negative for `s=1`). `s >= 1` essential and automatic.

---

## 3. Richaud–Degert scoping + moonshot height probe

### 3.1 The Pell-power setup (all `a`, H2)

From §2 Step 1: any H2 solution gives `X^2 - D Y^2 = 3D + 4` with
`D = a-1`, `X = 2(D+1)^k`, `Y = 2b+1` odd, `k >= 2`. For non-square `D`
(square `D` is §2, dead), `alpha = X + Y√D ∈ ℤ[√D]` has norm `3D+4` and
conjugate `alpha' = (3D+4)/alpha ∈ (0,1)`-ish (small positive). Solutions of
the norm equation in the order `ℤ[√D]` form finitely many orbits under the
norm-1 unit group; on each orbit `X` runs over a Lucas-type sequence
`u_r = A ε^r + A' ε^{-r}`. The equation to solve is `u_r = 2(D+1)^k`.
This much of the roadmap is correct. The difficulties are exactly two:
**(i) seed-orbit classification** (which orbits occur, uniformly in the family
parameter `s`), and **(ii) the exponential Diophantine `u_r = 2(D+1)^k`**
(typically: a prime `p | D+1` forces `v_p(u_r)` large, LTE for Lucas sequences
forces `r` divisible by a large power of `p`, but size forces `r = O(k)` —
contradiction for large `k`). Step (ii) is a known technique; step (i) is
where uniformity in `s` goes to die, because the seed bound from reduction
theory is `Y_seed = O(√(N ε))`-scale, i.e. grows with `s`, so there is no
fixed finite seed list to check — classification must come from a descent
argument per family, if at all.

### 3.2 Family-by-family assessment (my deduction; seed data spot-checked)

Recall Richaud–Degert: `D = s^2 + r` with `r | 4s` has explicit fundamental
unit. The roadmap's list `D = s^2±1, s^2±2, s^2±2s` contains redundancy:
`s^2+2s = (s+1)^2-1` and `s^2-2s = (s-1)^2-1` are the `r=-1` family shifted.
Distinct families: `r ∈ {-2,-1,+1,+2}`.

- **`D = s^2-1`, i.e. `a = s^2` (perfect-square base). Most promising.**
  Fundamental unit `ε = s + √D`, norm 1, `ε ≈ 2s`. Two explicit seed orbits
  exist for all `s`: `(X,Y) = (2s, 1)` (norm `4s^2-(s^2-1) = 3s^2+1 = 3D+4` ✓)
  and `(X,Y) = (s^2+1, s)` (norm `(s^2+1)^2 - (s^2-1)s^2 = 3s^2+1` ✓).
  Target `X = 2s^{2k}`. Mod `s` the two orbits cycle with `s | X_r` iff
  `r` even (orbit 1) / `r` odd (orbit 2), and the first divisible values are
  `X = 2s` (`r=0`, orbit 1; would need `k=1/2`) and `X = 2s^3` (`r=1`, orbit 2;
  odd exponent, `≠ 2s^{2k}`) — the LTE-vs-size argument has a real chance here.
  **Gate:** prove these are the *only* orbits (plus sporadic `Y=0` when `3D+4`
  is a square, e.g. `s=4,15`). Reduction gives `Y_seed = O(s)`, so this needs
  an elementary descent in the style of the lab's H1 Pell descent
  (multiply by `ε^{-1} = s-√D`, show `Y` drops until `Y ∈ {1, s}` or sporadic).
  Plausible, unproved; spot-checks for `s <= 20` show no other small seeds.
  Note `a = s^2` in H2 forces (branch congruences) `s ≡ 0 mod 6`, branch A only.
- **`D = s^2+1`, i.e. `a = s^2+2`.** `ε = s + √D` has norm `-1`; norm-1 unit is
  `ε^2 ≈ 4s^2`, so seed bound is worse (`Y_seed = O(s^2)`-scale) and there is
  no uniform explicit seed: spot-check `s <= 20` finds small solutions of
  `X^2-DY^2=3D+4` only at `s=2` (`a=6`) and `s=8` (`a=66`). Possibly the norm
  equation is usually unsolvable (local obstructions varying with `s`), but
  "usually" is not a family theorem. **Not a clean attack.**
- **`D = s^2±2`, i.e. `a = s^2+3` / `a = s^2-1`.** `s+√D` has norm `∓2`
  (not a unit); fundamental unit `≈ 2s^2` (e.g. `(s^2+1)+s√D` for `r=+2`).
  Seed bound again `O(s^2)`-scale, seeds sporadic in spot-checks.
  **Not a clean attack.**

**Gate 3a verdict:** RD is a density-zero fragment programme, not an H2 route.
Only `a = s^2` merits a probe, and only after the seed-descent is proved on
paper; even then it closes no leaf (branch A with `a` a perfect square).
Do not budget Lean before the descent exists. This is a deduction, not a
literature result: I found no literature theorem giving uniform seed
classification for `X^2-DY^2=3D+4` in RD families, and the roadmap cites none.

### 3.3 Moonshot height probe

The two coupled forms are correct as algebra (verified):
`a^M(b-1) - b^N(a-1) = b - a` (cross-multiplying `R_M(a)=R_N(b)`), and in H2
`4a^{2k} - (a-1)(2b+1)^2 = 3a+1` (§2). The question is whether coupling the
cofactors `a-1, b-1` to the bases beats generic abc / the OpenAI cover-height
rates. Assessment:

- **H2 (`N=3`): no.** Height `H ≈ log value ≈ 2 log b`, so the cofactor `b-1`
  has `log(b-1) ≈ H/2` — it is not a small exceptional factor, it *is* half the
  height. This matches the lab's Round-1 rate computation: the conditional
  cover-height machine falls short at length 3 by `~0.013H` even before
  exceptional-prime costs, and both known solutions (prime values, `v_p=1`)
  show no 3-fullness to exploit. Coupling does not change the rate arithmetic;
  `gcd(M-1,N-1)=1` in H2 is the same wall that kills BGK Padé (`d=1` makes
  `((a-1)/a)^{1/d}` rational and the linear form degenerate). Unconditional
  finiteness for H2 would be abc-strength input for this family; no mechanism
  in the coupled form is known (to me, or in the record) that manufactures it.
- **H3 with `gcd(M-1,N-1)=1`: the only non-frivolous probe, still speculative.**
  Round-1 rates pass for `M,N >= 4` conditional on the unverified master
  inequality; the obstruction was primitivity (`gcd(a,b) > 1` exceptional
  primes). The coupled form is exactly where a bound on `gcd(a,b)`-cost would
  have to come from (e.g. `a ≡ b mod d^2` for `d=gcd(a,b)`-type constraints).
  But the input inequality is unreviewed, the exceptional-prime accounting is
  unproved, and S-unit finiteness for *fixed* exponents (Siegel–Mahler) does
  not extend to varying exponents. Pure-math probe only; zero Lean budget
  confirmed correct.

**Gate 3b verdict: FAIL as a route to a bound beating the abc tower;** keep as
exploratory note for H3 only. Jay's abc argument (conditional finiteness, all
length pairs, wall = size of `K`) remains strictly stronger than anything the
moonshot currently offers, because it is proved modulo a named hypothesis.

---

## Summary for the roadmap (corrections to apply)

1. BGK Theorem 1 display: `a < (3d)^{4N/d} <= 36^N` (p. 5708). In H1 that is
   `a <= 46655`. The `a <= 39` bound is §5.1 (pp. 5719–5720), not Prop 2.1;
   Prop 2.1 (p. 5712) is the linear-form estimate `0 < Lambda < 0.779 C(n0,d)/(d b)`,
   in H1: `0 < 2a^{(M-1)/2} - sqrt((a-1)/a)(2b+1) < 0.779/b` for `a >= 40`.
2. §5.1 exceptions `(M,a) = (37,40)` and `M=9, 40<=a<=108` are real and must be
   discharged (lab `case39` + one discriminant check); `M=5` comes from
   Karanicoloﬀ in BGK, from `case35` for us.
3. Formalising BGK `d=2` is a major analytic project (Prop 3.3 saddle bound is
   the crux; nonvanishing is 2-adic, not a determinant identity; integrality
   quotes Chudnovsky). It buys `a <= 39` in H1 + fixed-`N` H3 slice bounds,
   not an H1 closure (the 37-base finisher is Magma elliptic integral points).
4. H2 `a = s^2+1`: **proved above, exact as Jay stated**, and it already kills
   H2 `a=2` — remove "Banwait port discharges H2 `a=2`" from the roadmap.
5. Richaud–Degert: only `a = s^2` (`D=s^2-1`) is a plausible elementary fragment,
   gated on a seed-orbit descent that does not yet exist; `s^2±2s` is redundant
   with `s^2-1`. Moonshot: dead for H2, speculative H3-only, zero Lean budget.

Files: this report; `BeGhKr-TAMS-2020.pdf` + `.txt` in `~/workspace/goormaghtigh/lab/`.
Research record not appended, per instructions.
