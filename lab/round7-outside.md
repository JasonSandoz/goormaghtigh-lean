# Round 7 — Outside-the-Box: H2/H3 exclusions

Dr. Tomás Ibarra, Outside-the-Box Researcher. No Lean checks run.
Sources read: `research-record.md` (550 lines), `agent.txt`
(jangojangojango notes 2026-12-03), gate files `lab/tree/R1.H2.R1.lean`
(927 lines; surviving H2 leaves `y ≡ 0 mod 6`, `n ≥ 6` and
`y ≡ 2 mod 18`, every divisor of `t=n/2` `≡ 1 mod 6`, `n ≥ 14`) and
`lab/tree/R1.H3.R1.lean` (231 lines; leaves: even lengths/odd bases,
Mersenne base 2, general odd repunit, all with smaller base `x < y`,
lengths `4 ≤ n < m` in that file's notation).

Notation in this report (local, to avoid the desk/Jay clash):
`R_k(b) = 1 + b + … + b^{k-1}`. In §1, `x = y + 2` is the larger base,
`M` its length, `N` the length in base `y`; hence `M < N` whenever
`M, N ≥ 2` and equality holds (termwise comparison). In §2–§3 I write
`a < b` for bases with lengths `M > N` when that is clearer, and say so.

Headline: gap-two is true in every parity and I can verify even–even
elementarily end-to-end. Odd–odd I reconstruct via Pell descent +
a Lucas-sequence LTE lemma + size; the LTE lemma is the one external
ingredient and is exactly where formalization cost/risk sits. The
elementary core of the integer-power tube is formalizable and worth
doing; everything beyond it (He–Togbé, Nesterenko–Shorey, Siegel,
Baker) is not in Mathlib and is fantasy for this sprint. Of the wild
cards, only LTE (special cases) and Zsigmondy (order constraints)
survive their kill-tests, and both pay off mainly as reusable
valuation/order packages, not as leaf-closers.

---

## 1. Gap two: `x = y + 2` is impossible

### 1.0 Status of note #1109295

I attempted to obtain jangojangojango's odd–odd written proof
(desk note #1109295) by web search and by fetching lefttosolve.com;
the note text was not retrieved. `agent.txt` contains only the
reference ("For odd lengths use note #1109295") plus the even–even
sketch and the claim that `GoormaghtighSquareGap.noGapTwoEvenEven`
and `noEvenLengthsAtShiftedGapDivisor` were Lean-verified
(SHA-256 given in the note; source not in this workspace, not
re-verified by me). So §1.3 below is an independent reconstruction,
not a transcription. It may differ from #1109295. I flag precisely
which step is cited rather than proved.

### 1.1 Exact theorem

**Theorem (gap two).** There are no integers `y ≥ 2`, `M, N ≥ 2` with
`R_M(y+2) = R_N(y)`. In particular none with `M, N ≥ 3`, so gap two is
excluded in H2 (lengths 3 vs even) and in every H3 leaf
(bases differ by 2, lengths `≥ 4`).

Length 1 is trivial (`R_1 = 1 < R_k(b)` for `k ≥ 2, b ≥ 2`), so
`M, N ≥ 2` is the sharp form. Sanity check (not proof): brute force
`y < 200`, `3 ≤ M, N < 12` finds no equality.

Proof splits on parity of `y`, then of lengths.

### 1.2 `y` even: modulo 4. `y` odd, mixed length parity: modulo 2

If `y` is even, so is `x = y+2`, and for any length `≥ 2`,
`R_k(b) ≡ 1 + b (mod 4)` when `b` is even (since `b² ≡ 0 mod 4`).
Thus `R_M(x) ≡ 1 + x ≡ 3 + y (mod 4)` while `R_N(y) ≡ 1 + y (mod 4)`:
different. This kills all length parities for even `y`, including
`y = 2, x = 4` (`R_M(4) ≡ 1`, `R_N(2) ≡ 3 mod 4`).

If `y` is odd, so is `x`, and `R_k(odd) ≡ k (mod 2)`. Equality forces
`M ≡ N (mod 2)`. Remaining: even–even and odd–odd, `y ≥ 3` odd.

### 1.3 A common Pell form and descent lemma

Both remaining cases reduce to

```
tU² − (t+1)V² = −1,   U, V ≥ 1, t ≥ 1,                    (P)
```

with descent map
`D(U,V) = ((2t+1)U − 2(t+1)V, (2t+1)V − 2tU)`
and inverse (ascent) `A(U,V) = ((2t+1)U + 2(t+1)V, 2tU + (2t+1)V)`.

**Lemma (descent).** `D` and `A` preserve (P) (direct expansion;
matrix determinant `(2t+1)² − 4t(t+1) = 1`). If `(U,V)` solves (P)
with `V > 1`, then `D(U,V) = (U', V')` has `U', V' ≥ 1` and `V' < V`.
Hence every positive solution is `A^k(1,1)` for a unique `k ≥ 0`;
write `(U_k, V_k) = A^k(1,1)`.

*Verification.* `U > V` when `V > 1`: if `U ≤ V` then
`tU² ≤ tV² < (t+1)V² − 1` (as `V² > 1`), contradicting (P).
Then `V' = (2t+1)V − 2tU < V ⟺ V < U`. Positivity:
`((2t+1)V)² − (2tU)² = V² + 4t > 0` (substitute
`tU² = (t+1)V² − 1`), and `(2t+1)V + 2tU > 0`, so `V' > 0`.
For `U'`: suppose `U' ≤ 0`, i.e. `(2t+1)U ≤ 2(t+1)V`. Put
`Δ = 2(t+1)V − (2t+1)U ≥ 0`. Then
`Δ·(2(t+1)V + (2t+1)U) = 4(t+1) − U²` (same substitution).
If `Δ ≥ 1`, LHS `≥ 2(t+1)V ≥ 4(t+1) > 4(t+1) − U²`, contradiction.
If `Δ = 0`, coprimality of `2t+1, 2t+2` gives
`U = 2(t+1)j, V = (2t+1)j`, and (P) becomes `−(t+1)j² = −1`,
impossible for `t ≥ 1`. So `U' > 0`. Termination at `V = 1` forces
`tU² = t`, `U = 1`. ∎

This lemma is the reusable core: one generic descent, two values
of `t`. Estimated 150–220 Lean lines (strong induction on `V`,
integer arithmetic; no analysis).

### 1.4 Even–even: complete elementary proof

`M, N` even, `y = 2t+1` (`t ≥ 1`), `U = x^{M/2}`, `V = y^{N/2}`.
From `(x−1)R_M(x) = U² − 1`, `(y−1)R_N(y) = V² − 1`,
`x − 1 = 2(t+1)`, `y − 1 = 2t`, equality of repunits gives (P).
Modulo `y = 2t+1`, ascent acts as
`U' = (2t+1)U + 2(t+1)V ≡ V (mod y)` since `2t+1 = y ≡ 0` and
`2t+2 = y+1 ≡ 1`, and `V' = 2tU + (2t+1)V ≡ −U (mod y)` since
`2t = y−1 ≡ −1`.
So `(U',V') ≡ (V, −U) (mod y)`: divisibility by `y` swaps
coordinates (up to sign) at each ascent step. Initially
`V = y^{N/2}` is divisible by `y` and `U = x^{M/2} ≡ 2^{M/2} (mod y)`
is not (`y` odd `> 1`). Hence exactly one coordinate of every
`(U_k, V_k)` is divisible by `y`. But descent ends at `(1,1)`,
neither coordinate divisible by `y ≥ 3`. Contradiction. ∎

This matches jangojangojango's sketch and fills its two gaps
(positivity of `U'`, and `U > V` for `V' < V`). It also recovers
their generalization shape: the argument needs a modulus dividing
`2t+1` at which exactly one initial coordinate vanishes. I did not
re-verify their shifted-gap divisor generalization; it is not
needed here.

### 1.5 Odd–odd: reconstruction via descent + Lucas LTE + size

`M, N` odd `≥ 3`, `y ≥ 3` odd, `x = y+2`, `M = 2r+1`, `N = 2s+1`.
Then `M < N`, so `r < s`, `r ≥ 1`, `s ≥ 2`.

*Step 1: `M ≡ 1 (mod y+1)`, so lengths are large.*
Modulo `y+1`: `x ≡ 1`, so `R_M(x) ≡ M`; `y ≡ −1`, `N` odd, so
`R_N(y) ≡ 1`. Hence `M ≡ 1 (mod y+1)`. Since `M ≥ 3`, `M ≥ y+2`
(the next residue-1 value after 1; `y+2` is odd), so

```
r ≥ (y+1)/2,   s ≥ (y+3)/2.                                  (1)
```

This is the step the standard programme misses: gap two plus odd
lengths forces length comparable to base, not merely length `> 1`.

*Step 2: Pell form.* Cross-multiplying
`(x^M−1)/(x−1) = (y^N−1)/(y−1)` gives
`(y+1)y^N − (y−1)x^M = 2`. With `X = x^r`, `Y = y^s` and
`t = (y−1)(y+2)/2` (integer, `y` odd), dividing by 2:
`tX² − (t+1)Y² = −1`, since `t+1 = y(y+1)/2`. So `(X,Y) = (U_k,V_k)`
for some `k ≥ 1` by the descent lemma. Write `ℓ = 2k+1`.

*Step 3: congruences and growth.* Modulo `y`:
`2t ≡ −2`, `2t+1 ≡ −1`, `2(t+1) = y(y+1) ≡ 0`, so ascent gives
`U' ≡ −U`, `V' ≡ −2U − V (mod y)`, whence by induction
`V_k ≡ (−1)^k ℓ (mod y)`. Since `y ∣ Y = V_k`, every prime
`p ∣ y` divides `ℓ`. (Similarly `U_k ≡ ℓ (mod x)`, so `x ∣ ℓ` too;
not needed below.)
Growth: `V_{j+1} = (4t+2)V_j − V_{j−1} > (4t+1)V_j` for `j ≥ 1`,
and `V_1 = 4t+1 = 2y²+2y−3 > y²`. Hence `y^s = V_k > y^{2k}`,
so `s > 2k`, i.e.

```
ℓ = 2k+1 ≤ s.                                                (2)
```

*Step 4: valuation.* Binomial expansion (from
`α = √(t+1)+√t`, `β = √(t+1)−√t`,
`V_k = (α^ℓ+β^ℓ)/(α+β)`, `ℓ = 2k+1`):

```
V_k = Σ_{i=0}^{k} C(ℓ,2i) (t+1)^{k−i} t^i.                  (3)
```

In particular `V_k ≡ (−1)^k ℓ (mod p)` for `p ∣ y` (as `p ∣ t+1`,
`t ≡ −1 mod p`), consistent with Step 3, and the base valuations
are computable: for prime `p ∣ y`, `p ≥ 5`, the term `i = (p−1)/2`
in (3) with `ℓ = p` is `p·t^{(p−1)/2}` of valuation exactly 1,
while every other term has valuation `≥ 2` (factor `t+1`, plus
`p ∣ C(p,2i)` for `0 < 2i < p`; the `i=0` term has
`(t+1)^{(p−1)/2}`, valuation `≥ 2`). So `v_p(V_{(p−1)/2}) = 1`.
For `p = 3`, `V_1 = 4t+1 = 2y²+2y−3`.

**Lemma (Lucas LTE, needed form).** Let `U_ℓ = V_{(ℓ−1)/2}` for odd
`ℓ` (a Lucas sequence: `U_ℓ = (α₁^ℓ − β₁^ℓ)/(α₁ − β₁)` with
`α₁,β₁ = √t ± √(t+1)`, parameters `P = 2√t`, `Q = −1`,
discriminant `4(t+1)`). For odd prime `p ∣ y` (so `p ∣ t+1`,
`p ∤ t`) and odd `ℓ` divisible by `p`,
`v_p(U_ℓ) = v_p(U_p) + v_p(ℓ/p)`.

Status: this is the standard LTE for Lucas sequences (Lengyel)
in the ramified case `p ∣ discriminant`. I verified the equality
numerically for all odd `y < 300`, primes `p ∣ y`, `k < 60`
(no counterexample; note `v_3(U_3)` can be large, e.g. `y = 87`
gives `V_1 = 15309`, `v_3 = 7` — the base valuation really must be
carried, a naive bound `v_p(U_ℓ) ≤ v_p(ℓ)+1` is FALSE).
But I have not re-derived Lengyel's hypotheses in the ramified
case from scratch, and LTE is absent from Mathlib (record,
grep-verified). This lemma is the single external ingredient;
everything else in §1.5 is elementary. If the citation's hypotheses
do not cover `P = 2√t ∉ ℤ`, the lemma must be proved directly
(matrix/binomial LTE, est. 300–500 lines) — see §4.

*Step 5: contradiction.* Pick prime `p ∣ y`.

- `p ≥ 5`: `s·v_p(y) = v_p(Y) = v_p(U_ℓ) = 1 + v_p(ℓ/p) = v_p(ℓ)`
  by the lemma and base valuation. But `p^{v_p(ℓ)} ≤ ℓ ≤ s` by (2),
  while `s·v_p(y) ≥ s ≥ 4` (by (1), `y ≥ 5`), so `p^s ≤ s`,
  impossible.
- Hence `y = 3^e`. Lemma: `s·e = v_3(Y) = v_3(2y²+2y−3) + v_3(ℓ/3)`.
  - `e ≥ 2`: `v_3(2y²+2y−3) = 1` (term valuations `≥4, ≥2, =1`),
    so `2s ≤ 1 + log_3(s/3)`, impossible for `s ≥ 2`.
  - `e = 1, y = 3`: `V_1 = 21`, `v_3 = 1`, `s ≥ 3` by (1),
    `s ≤ 1 + v_3(ℓ/3)`, `ℓ ≤ s` gives `3^{s−1} ≤ s/3`, false `s ≥ 3`.
  - `e = 1, y ≥ 15` (odd multiple of 3, not 9, not 3):
    `s ≥ (y+3)/2 ≥ 9` and `3^s ≤ (2y²+2y)·(ℓ/3) ≤ (2y²+2y)s/3`.
    Since `3^s/s` increases in `s`, suffices to check
    `s = (y+3)/2`: at `y = 15`, `3^9 = 19683 > 9·480/3 = 1440`,
    and stepping `y ↦ y+6` multiplies LHS by 27, RHS by a
    polynomial factor `< 27` for `y ≥ 15`. Contradiction. ∎

Note where each hypothesis is used: (1) kills the `p=3` base
valuation (which can be as large as `~2 log_3 y`); (2) kills
`p ≥ 5`. Neither alone suffices. This is a genuinely tight
argument, which makes me believe it is close in spirit to
#1109295, whatever its exact form.

### 1.6 Lean estimate and H2/H3 payoff

- Generic descent lemma: 150–220 lines.
- Even–even assembly + mod-4/parity: 60–90 lines (or port
  jangojangojango's claimed Lean if source is obtained).
- Odd–odd assembly given LTE lemma as hypothesis: 150–200 lines
  (binomial formula (3) only needed for base valuations;
  size cases elementary but fiddly).
- Proving the LTE lemma in Lean: +300–500 lines, main risk.
- Total: ~450 lines conditional on LTE; 750–950 unconditional.

Payoff honesty: gap-two removes `b = a+2` from H3 leaves and is
already implied in H2 by mod 4 (H2 bases: `x` vs even `y`; gap two
forces `x` even, lengths 3 vs even, mod 4 kills it — no new H2
content). It closes no leaf. Its value is as a clean exclusion
plus the reusable descent/LTE infrastructure. Do not oversell.

---

## 2. Tube exclusions: what is formalizable, what is fantasy

### 2.1 The elementary integer-power core (formalizable)

**Theorem (integer-power tube).** Let `x > y ≥ 2`,
`R_m(x) = R_n(y)`, `m, n ≥ 3`, `r ≥ 2`, `z = y^r`, `A = m−1`.
Then either
`x − z > 3y^{r−1}/(16A)` (above the power) or
`z − x > z/(4A)` (below it). In particular `x ≠ y^r`, and
`|x − y^r| ≤ C` forces `A > 3y^{r−1}/(16C)`.

*Verification of jangojangojango's sketch.* Write
`L_k(b) = R_k(b)/b^{k−1} = 1 + 1/b + …`, `B = n−1`,
`D = x^A/y^B = L_n(y)/L_m(x)`. Since `x > y` forces `m < n`,
termwise comparison gives `D > 1`; `L_n(y) < y/(y−1)`,
`L_m(x) > 1` gives `D < y/(y−1)`. With `c = x − z`,
`K = rA − B`: `D = (1 + c/z)^A · y^K`.
If `|c| ≤ z/(4A)`, Bernoulli gives
`3/4 ≤ (1+c/z)^A ≤ 4/3` (upper bound: for `c ≥ 0`,
`(1+c/z)^A(1−c/z)^A = (1−(c/z)²)^A ≤ 1` and
`(1−c/z)^A ≥ 1 − Ac/z ≥ 3/4`; for `c < 0` upper bound is 1).
- `c ≥ 0` in tube: `K ≥ 1 ⇒ D ≥ y`, contradicting `D < y/(y−1)`;
  `K ≤ −1 ⇒ D ≤ 4/(3y) ≤ 2/3 < 1`. So `K = 0`.
  Then `D − 1 > 1/(4y)`: `L_n(y) > 1 + 1/y`,
  `L_m(x) < 1 + 1/(x−1)`, `x ≥ y²` (as `x ≥ z = y^r`, `r ≥ 2`),
  worst case `y=2, x=4` gives ratio `> 9/8`. And
  `D − 1 = (1+c/z)^A − 1 ≤ (Ac/z)/(1−Ac/z) ≤ 4Ac/(3z)`
  (from `(1+u)^A ≤ 1/(1−Au)` above). Hence
  `c > 3z/(16Ay) = 3y^{r−1}/(16A)`. Outside the tube
  (`c > z/(4A)`) this lower bound is automatic since `y ≥ 2`.
- `c < 0` in tube: `D > 1` forces `K ≥ 1`. If `y ≥ 3`,
  `D ≥ 3y/4 > y/(y−1)`, contradiction. If `y = 2`, `D < 2` and
  factor `≥ 3/4` force `K = 1`, i.e. `n = rA`, so
  `R_m(x) = R_n(2) = 2^{rA} − 1 = z^A − 1`, i.e. `R_m(x) + 1 = z^A`.
  But `R_m(x) + 1 < (x+1)^A ≤ z^A` for `x ≥ 2, A ≥ 2`
  (binomial coefficients dominate: difference is
  `Σ_{i=1}^{A−1}(C(A,i)−1)x^i − 1 > 0`; check `A=2`:
  `(x+1)² − (x²+x+2) = x−1 ≥ 1`). Contradiction.
  Hence `c < 0 ⇒ z − x > z/(4A)`. ∎

All steps are rational inequalities, Bernoulli, and repunit
bounds. No logarithms, no rpow. Estimated 200–350 Lean lines
over `ℚ`. This is the concrete tube result to formalize.

*Where it bites.* When `A = m−1` is small. In H2, larger base `x`
has length 3, `A = 2`: `x` cannot lie within bounded distance of
any power `y^r` (`r ≥ 2`) once `y^{r−1}` is large — but note
`x ≈ y^{(n−1)/2}`, so the relevant `r ≈ (n−1)/2` is typically
half-integer, not integer; the theorem excludes exact/near
integer-power coincidences, not the generic H2 configuration.
In H3 Mersenne leaf (`2^m − 1 = R_n(y)`), applied with larger
base `y`, smaller base 2: `|y − 2^r| ≤ 1` forces
`n − 1 > 3·2^{r−1}/16 ≈ 3y/32`, i.e. length comparable to base —
same flavour as §1.5 Step 1, and combinable with valuation
arguments. In general H3 it only forces `m ≳ y^{r−1}/C` under
bounded distance, and `m` can a priori be that large
(`m ≈ n/r`, `n` unbounded). Tube alone ≠ finiteness.

### 2.2 What blocks the rest

- **He–Togbé length bound** (`m, n = O((log y)² log log y)`,
  explicit constant `C = 1.391e11` in Bennett–Garbuz–Marten
  Lemma 2.1 as quoted in `agent.txt`): this is Baker-type linear
  forms in logarithms. Absent from Mathlib; formalizing is a
  research project, not a chunk. It is the *only* ingredient that
  turns §2.1's `A ≳ y^{r−1}/C` into bounded `y` for bounded
  `|x − y^r|`, and turns fixed-gap `d` into effective finiteness
  (`y = O(d log d log log d)` in the note). Without it, fixed-gap
  and bounded-tube finiteness are unprovable by these means —
  lengths can grow with bases.
- **Rational-ρ tube** (`x/y^ρ = 1 + O((log y)^{−1−δ})` finite):
  needs He–Togbé to lock `ρA − B = 0`, then Nesterenko–Shorey
  effective bounds for `d ≥ 2` and Siegel finiteness for `d = 1`.
  All three absent from Mathlib. Fantasy for Lean; fine as
  literature context.
- **Genus formula** `2g = (A−1)(B−1) − (D−1)`, `D = gcd(A,B)`
  (jangojangojango, via critical values disjoint across lengths +
  Riemann–Hurwitz): mathematically the right reason fixed length
  pairs are finite (Siegel/Faltings), and the sparsity consequence
  `S(H) = O_ε(H^ε)` via Binyamini–Cluckers–Novikov is real
  mathematics. None of it is formalizable here: no Riemann–Hurwitz,
  no Siegel, no BCN in Mathlib. Do not spend Lean budget on it.
  Its only lab use: it explains *why* per-fixed-length-pair
  arguments (Runge etc.) cannot be uniformized elementarily.

Verdict: formalize §2.1 (200–350 lines, self-contained, reusable);
cite the rest as literature, never as Lean ingredients.

---

## 3. Wild cards, each with a kill-test

Ranking is by (impact × formalizability) for H2/H3 in this sprint.
"Kill-test" = a concrete computation/family/parameter check that
would (and in several cases does) kill the idea cheaply.

### 3.1 LTE valuations at primes dividing `x − y` — RANK 1

*Idea.* Let `a < b` bases, lengths `M > N`, `R_M(a) = R_N(b)`,
`d = b − a`. Modulo `d`, `R_M(a) ≡ R_M(b) = R_N(b) + b^N R_{M−N}(b)`,
so `d ∣ b^N R_{M−N}(b)`. For prime `p ∣ d`, `p ∤ b`:
`p ∣ R_{M−N}(b)`, so `ord_p(b) ∣ M−N` or `p ∣ M−N`-type
degeneracy. Valuatively,
`b^N R_{M−N}(b) = R_M(b) − R_M(a)`, and
`(R_M(b) − R_M(a))/(b−a) ≡ R_M'(a) (mod p)`, so
`v_p(R_{M−N}(b)) ≥ v_p(d)`, with equality iff `p ∤ R_M'(a)`.
Special case `M − N = 2`: `p ∣ b+1` and `p ∣ b−a` give `p ∣ a+1`;
every prime factor of `b−a` divides `a` or `a+1`.

*Kill-test.* Near-miss family `b = a^r`: `R_{rN}(a) = R_N(b)·R_r(a)`
divisibility holds with `d = a^r − a` large and `M − N = (r−1)N`
large — valuation conclusion is satisfied trivially, no bound on
`d` in terms of `M−N` alone. So LTE-at-`d` only bites when length
difference is small or `d` is small (gap two is the extreme).
Check before investing: for random `a < b ≤ 200`, `M−N ∈ {2,4}`,
does `rad(d) ∣ a(a+1)`-type condition plus size
`M/N ≈ log b/log a` actually exclude most pairs? (My expectation:
excludes a positive proportion, closes nothing.)

*Formalizability.* Special-case LTE (binomial expansion,
`x^i − y^i` factorisation, derivative congruence) is elementary:
100–200 lines for the package above. General LTE absent from
Mathlib. Impact: medium — reusable in H3 even leaf
(`a+1 ∣ (b+1)s`, `b+1 ∣ (a+1)r` for half-lengths `r > s` is the
same flavour: from `R_{2r}(a) = (a+1)R_r(a²)`,
`R_{2s}(b) = (b+1)R_s(b²)`, reduce mod `a+1`/`b+1`), and it is
the missing lemma in §1.5. Highest product of impact × feasibility.

### 3.2 Zsigmondy on both sides for H3 — RANK 2

*Idea.* Primitive prime divisor `p` of `a^M − 1` (`ord_p(a) = M`,
`p ≡ 1 mod M`, exceptions `(a,M) = (2,6)` and `M=2, a+1` a power
of 2) divides `R_M(a) = R_N(b)`, so `ord_p(b) =: d ∣ N`, `d > 1`
(else `R_N(b) ≡ N mod p`, but `p ≡ 1 mod M > N` so `p ∤ N`).
Symmetrically for primitive `q ∣ b^N − 1`. If `N` is prime,
`d = N`, so `p ≡ 1 mod lcm(M,N)`.

*Kill-test.* Order can drop: `p = 7 ∣ R_6(2) = 63`,
`ord_7(2) = 3 ∣ 6`, `3 < 6` — primitive on one side need not be
primitive on the other, because `p ∣ R_d(b)` for proper `d ∣ N`
is possible (`R_N(b) = R_d(b)·R_{N/d}(b^d)`). Parametric
near-misses `b = a^r`, `R_{rN}(a) = R_N(b)R_r(a)` (119 divisibility
examples with `a < b < 30`, lengths `< 12`, none equalities)
show divisibility/order constraints are far from equality.
Exception `(2,6)`: `R_6(2) = 63`, no `R_N(b)`, `N ≥ 4, b ≥ 3`
equals 63 (`R_4(3)=40 < 63 < 85=R_4(4)`, monotonicity) — cheap
to discharge in H3 Mersenne leaf, but it is one case.

*Formalizability.* Zsigmondy absent from Mathlib (record,
grep-verified). Via cyclotomic values `Φ_M(a)`: prime divisors
are `≡ 1 mod M` or divide `M`, and `gcd(Φ_M(a), M)` is small —
formalizing that package is 400–800 lines with real friction.
Payoff: order constraints `M ∣ p−1`, `ord_p(b) ∣ N`, useful only
combined with prime-length reduction (choose prime `ℓ ∣ M`,
`R_ℓ(a) ∣ R_N(b)`) and size. Medium impact, medium-hard.
Do it only if a specific leaf argument needs a primitive prime;
do not build it speculatively.

### 3.3 Baker / linear forms in logs — RANK 3 (impact high, formalizability zero)

*Idea.* `(b−1)a^M − (a−1)b^N = b−a` is an S-unit / linear-form
equation; Baker bounds `M, N = O((log max)² log log max)`
(He–Togbé). Combined with tube/gap arguments this gives effective
finiteness in tubes and fixed gaps (§2.2).

*Kill-test.* Constants: `C = 1.391e11` (as quoted). At H2's
surviving minimum `y ≥ 20`, the bound on `n` is astronomically
larger than any checkable range; it closes no leaf, excludes no
residue class, and cannot be combined with `decide`. And it is
not in Mathlib — formalizing Baker is years, not a round.
Product impact × formalizability ≈ 0 for Lean purposes, however
central it is in the literature. Cite, don't build.

### 3.4 Bilu–Hanrot–Voutier primitive divisors of Lucas sequences — RANK 4 (degenerate here)

*Idea.* `R_n(b)` looks Lucas-type, BHV gives primitive divisors
for `n > 30` unconditionally.

*Kill-test (kills it).* `R_n(b) = (b^n − 1)/(b − 1) = U_n(P,Q)`
with `α = b, β = 1`, `P = b+1, Q = b`: `α/β = b` is an integer,
the sequence is degenerate in BHV's sense, and primitive divisor
of `R_n(b)` *is* Zsigmondy for `b^n − 1`. BHV adds nothing beyond
§3.2, including exceptions. (Contrast §1.5, where the Lucas
sequence `U_ℓ(2√t, −1)` is nondegenerate and LTE genuinely
applies.) Do not cite BHV for repunits; cite Zsigmondy.

### 3.5 Catalan / Mihăilescu on power gaps — RANK 5 (wrong shape)

*Idea.* Cross equation is almost a power difference; Catalan
forbids `|u^p − v^q| = 1` beyond `3² − 2³`.

*Kill-test (kills it).* The actual equation has coefficients:
`(y+1)y^N − (y−1)x^M = 2` at gap two; in general
`(b−1)a^M − (a−1)b^N = b−a`. Coefficients are 1 only if a base
is 2, and even then Mersenne leaf gives
`y^N − (y−1)2^M = 2 − y`, not a pure power difference.
Known solution 8191 (bases 90 and 2, gap 88, lengths 3 and 13)
shows large even gaps with odd lengths occur — no Catalan-shaped
exclusion is available. Mihăilescu also absent from Mathlib and
hard. Dead end; do not revisit without a coefficient-free
reformulation (none exists).

---

## 4. Concrete proposal for this round

**Implement the gap-two package as a standalone exclusion chunk:
generic Pell descent + even–even + odd–odd with the Lucas LTE
lemma isolated as a named hypothesis, then attack the LTE lemma
by matrix/binomial LTE.** Nobody else in the standard programme
will suggest this: H2 work is Jacobi-symbol residues, H3 work is
parity/Mersenne splitting, and gap-two sits in `agent.txt` as a
written claim with the odd–odd half behind an unretrieved note.
It is the only complete, checkable exclusion theorem in reach
that touches every H3 leaf, and its infrastructure (descent
lemma, special LTE) is reusable for §3.1 valuations in the even
leaf.

*Proof sketch* (full version §1): mod 4 / parity reduce to
`y` odd, `M ≡ N (mod 2)`. Both parities give
`tU² − (t+1)V² = −1` (`t = (y−1)/2`, `U = x^{M/2}`, `V = y^{N/2}`
even–even; `t = (y−1)(y+2)/2`, `U = x^{(M−1)/2}`,
`V = y^{(N−1)/2}` odd–odd). Descent lemma (§1.3, elementary,
positivity via the `Δ` argument) puts `(U,V) = A^k(1,1)`.
Even–even: mod `y = 2t+1` ascent swaps coordinates, contradicting
exactly-one-divisible vs `(1,1)`. Odd–odd: `M ≡ 1 (mod y+1)`
forces `s ≥ (y+3)/2`; growth forces `ℓ = 2k+1 ≤ s`;
`V_k ≡ (−1)^kℓ (mod y)` forces `p ∣ ℓ` for `p ∣ y`; Lucas LTE
gives `v_p(y^s) = v_p(ℓ)` for `p ≥ 5` (impossible by size) and
reduces `y = 3^e` to base-valuation cases killed by
`s ≥ (y+3)/2`.

*Chunking / budget.*
1. Descent lemma + even–even + mod-4/parity (~250 lines).
   Self-contained, high confidence. This alone is a submittable
   exclusion fragment if desk value is judged sufficient.
2. Odd–odd assembly with `lucas_lte` as named hypothesis
   (~180 lines). Statement must carry the hypothesis visibly,
   same discipline as Le/abc conditional chunks.
3. LTE lemma proof attempt via `U_{pm}/U_m` ratio expansion in
   `ℤ[√t, √(t+1)]` or 2×2 matrix powers of ascent map
   (`T ≡ −(I+N) mod p`, `N² = 0`, is the promising elementary
   route: `T^p ≡ −I (mod p)` plus controlled lift).
   Budget 300–500 lines, success uncertain; kill-test first:
   verify ratio valuation `v_p(U_{pm}/U_m) = v_p(U_p)` for
   `p ∤ m`, `= 1` for `p ∣ m`, on random `y, p, m` (done for
   small cases above; extend before coding).

*Honest odds.* Chunk 1 formalizes >90%. Chunk 2 given hypothesis
>85%. Chunk 3 (unconditional odd–odd in Lean) 40–60% in a round.
Desk value: closes no leaf; value is exclusion + infrastructure.
If the lab prefers leaf-directed work, §2.1 tube core
(200–350 lines, >85%) is the fallback — but it also closes no
leaf, and gap-two's descent/LTE package has more reuse.

---

## Summary table

| Item | Status | Lean lines | Closes leaf? |
|---|---|---|---|
| Gap two, `y` even / mixed parity | proved here (mod 4/2) | ~40 | no |
| Gap two, even–even | proved here (descent) | ~200 incl. lemma | no |
| Gap two, odd–odd | proved modulo Lucas LTE lemma | ~180 + 300–500 | no |
| Integer-power tube (§2.1) | verified here | 200–350 | no |
| Rational-ρ tube / fixed-gap finiteness | literature only (He–Togbé+) | — | no |
| LTE at `x−y` package | sketch, kill-test given | 100–200 | no |
| Zsigmondy both sides | order constraints only | 400–800 | no |
| Baker / BHV / Catalan | fantasy / degenerate / wrong shape | — | no |

Nothing in this report closes H2 or H3. The outside-the-box
contribution is: gap-two is actually provable with one named
lemma, the tube has a formalizable elementary core, and the
remaining wild cards mostly die on contact with parameters.
