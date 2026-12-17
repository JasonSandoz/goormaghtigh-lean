# Round 9 — Pure Mathematician: odd–odd gap-two, complete paper proof

Theo Marchetti, Pure Mathematician. No Lean checks run, no Lean files edited.
Sources read in full: `gap2.lean` (235 lines, log clean, axioms standard),
`lab/round8-outside.md` §2, `lab/round8-pure.md` Part A, and
`research-record.md` Round 8 (ll.664–770). Numerical sanity checks in Python
(identities, valuations for `t < 60`, the `y = 87` values) are reported as
sanity only; the proof below is self-contained paper mathematics.

## Blunt verdict

**The odd–odd argument is correct and complete. No literature dependence,
no hidden hypothesis, no missing step.** Three corrections/notes to the
Round 8 design, none fatal:

1. **Outside §2.3's derivative formula is off by a factor of 2.**
   With `h_j = G_j'(-1)`, the truth is
   `3h_j = 2(-1)^{j+1}(2j+1)j(j+1)`, not `(-1)^{j+1}(2j+1)j(j+1)`
   (countercheck `j = 1`: `G_1 = 4s+1`, `h_1 = 4`, `3h_1 = 12 ≠ 6`).
   Harmless: the only use is `p ∣ h_{(p-1)/2}` for `p ≥ 5`, which survives.
   But a formalizer who tries to prove Outside's formula as stated will
   burn a check. Use the corrected formula (§5).
2. **The `M ≡ 1 (mod y+1)` step and `M < N` are unnecessary.**
   Growth gives `ℓ ≤ s` and divisibility gives `y ∣ ℓ`, hence `y ≤ s`
   directly, which is stronger than Outside's `s ≥ (y+3)/2`. Dropping
   both saves the termwise-sum comparison and the repunit-mod lemmas
   (~50 lines). The congruence itself is true; verified in §3.3, then dropped.
3. **Notation collision warning.** In `gap2.lean`, `t` is `(y-1)/2`.
   In odd–odd, the Pell parameter is a different number,
   `t = (y-1)(y+2)/2`. Also `gap2.lean` does **not** contain the
   classification `(X,Y) = T^k(1,1)`; it contains the xor-divisibility
   descent, whose invariant is useless here (`2t+1 = y²+y-1`, neither
   coordinate is forced divisible by it). The descent *step* ingredients
   (positivity of both descended coordinates, preservation, `V' < V`)
   are proved inside `pell_no_exactly_one_dvd` and can be extracted,
   but classification is new formalization (§2.2).

The exact LTE lemma is true as stated in Round 8, equality included;
only the upper bound is used in the assembly. The naive bound really is
false at `y = 87` (§7), and the exact lemma really does avoid the failure
by carrying `v_3(W_3) = 7` in the base term.

---

## 1. Notation and the exact odd–odd statement

`R_k(b) = 1 + b + … + b^{k-1}` (`repunit b k` in Lean), so
`(b-1)R_k(b) = b^k - 1` for `b ≥ 1`.

Odd–odd setup. Smaller base `y = 2u+1` with `u ≥ 1` (so `y ≥ 3` odd),
larger base `x = y + 2 = 2u + 3`. Lengths `M = 2r+1`, `N = 2s+1` with
`r, s ≥ 1` (lengths `≥ 3`).

**Theorem (odd–odd gap-two).** For `u, r, s ≥ 1`,
`R_{2r+1}(2u+3) ≠ R_{2s+1}(2u+1)`.

Pell parameter (odd–odd `t`, not `gap2.lean`'s `t`):

```
t = u(2u+3) = (y-1)(y+2)/2,   t + 1 = (u+1)y,   2t + 1 = y² + y - 1.
```

Note `t ≥ 5`, and every prime `p ∣ y` satisfies `p ∣ t+1`, `p` odd,
`t ≡ -1 (mod p)`. This congruence `t ≡ -1 (mod p)` is the entire reason
the LTE below is elementary; it is the ramified case, and the proof
exploits it rather than fighting it.

Ascent map and pair sequence, for this `t`:

```
T(U,V) = ((2t+1)U + 2(t+1)V,  2tU + (2t+1)V),
(U_k, V_k) = T^k(1,1),   k ≥ 0.
```

For odd `ℓ = 2k+1`, define

```
A_ℓ = U_k,   W_ℓ = V_k        (so W_1 = 1, W_3 = V_1 = 4t+1).
```

`W_ℓ` is the sequence in the LTE lemma. It is a Lucas-type sequence
(`W_ℓ = (β^ℓ + β^{-ℓ})/(2√(t+1))` for `β = √(t+1) + √t`, since
`√(t+1)V_k + √t U_k = β^{2k+1}` by direct induction), but the proof
below never uses `β`, square roots, or Lucas-sequence literature;
everything is integer recurrence algebra. Invariant, by induction on `k`
(the step is a ring identity using `(2t+1)² - 4t(t+1) = 1`):

```
tU_k² + 1 = (t+1)V_k²,   i.e.   tA_ℓ² + 1 = (t+1)W_ℓ²  for odd ℓ.   (P_k)
```

In particular `U_k, V_k ≥ 1` for all `k` (immediate from the recurrence),
so `W_ℓ ≥ 1` and valuations `v_p(W_ℓ)` are honest finite numbers.
Formalization note: prove pair positivity once; `padicValNat.mul`
needs both factors nonzero.

## 2. Reduction to the Pell equation and classification

### 2.1 The norm equation

Suppose `R_M(x) = R_N(y)`. Cross-multiplying
`(x^M - 1)/(x-1) = (y^N - 1)/(y-1)` with `x - 1 = y + 1`:

```
(y+1)y^N - (y-1)x^M = 2.
```

Write `X = x^r`, `Y = y^s`, so `x^M = xX²`, `y^N = yY²`. Since
`(y+1)y = 2(t+1)` and `(y-1)x = (y-1)(y+2) = 2t`, dividing by 2:

```
tX² + 1 = (t+1)Y²,   X = x^r ≥ x ≥ 5,   Y = y^s ≥ y ≥ 3.        (P)
```

Same shape as even–even, different `t`. Sign/orientation check:
`X` belongs to the larger base, `Y` to the smaller; `tX² - (t+1)Y² = -1`.

### 2.2 Classification: `(X, Y) = (U_k, V_k)` for some `k ≥ 1`

Descent `D(U,V) = ((2t+1)U - 2(t+1)V, (2t+1)V - 2tU)`. Facts, all
elementary (this is Round 8 Pure §A.3, reproved here in brief because
odd–odd actually needs it, unlike even–even):

- `T` and `D` preserve `F(U,V) = tU² - (t+1)V²` (direct expansion;
  `U²`-coefficient `t((2t+1)² - 4t(t+1)) = t`, similarly `V²`, cross
  terms cancel), and `T ∘ D = D ∘ T = id` (matrices of determinant
  `(2t+1)² - 4t(t+1) = 1`, mutual inverses by multiplication).
- If `U, V ≥ 1` satisfy (P) and `V = 1`, then `tU² = t`, so `U = 1`
  (uses `t ≥ 1`).
- If `U, V ≥ 1` satisfy (P) and `V > 1`, then `D(U,V) = (U',V')`
  satisfies `U', V' ≥ 1`, (P), and `V' < V`:
  - `U > V`: `tU² = (t+1)V² - 1 > tV²` iff `V² > 1`. ✓
  - `V' < V ⟺ 2tV < 2tU ⟺ V < U`. ✓
  - `V' > 0`: `V'·((2t+1)V + 2tU) = V² + 4t > 0` (expand and use (P)
    times `4t`), and the second factor is positive. ✓
  - `U' > 0`: the one non-obvious step. Put `Δ = -U' = 2(t+1)V - (2t+1)U`
    and suppose `Δ ≥ 0`. Then
    `Δ·(2(t+1)V + (2t+1)U) = 4(t+1) - U²`
    (expand; replace `4(t+1)²V² = 4t(t+1)U² + 4(t+1)` via (P)).
    If `Δ ≥ 1`, LHS `≥ 2(t+1)V ≥ 4(t+1)` (as `V ≥ 2`), but
    RHS `< 4(t+1)`: contradiction. If `Δ = 0`, then `U² = 4(t+1)`;
    substituting in (P) gives `(t+1)(V² - 4t) = 1`, impossible for
    `t ≥ 1`. (This is Outside's cheaper `Δ = 0` finish; `gap2.lean`
    uses `(t+1) ∣ 1` instead. Either works.) ✓

Strong induction on `V` then gives: every positive solution of (P) is
`T^k(1,1)` for some `k ≥ 0`. Applied to `(X,Y)`: `(X,Y) = (U_k,V_k)`,
and `Y ≥ 3 > 1 = V_0` forces `k ≥ 1`. Set `ℓ = 2k+1 ≥ 3`; then

```
Y = y^s = W_ℓ,   X = x^r = A_ℓ.                                  (★)
```

Uniqueness of `k` is not needed. Formalization: extract the descent
step from `pell_no_exactly_one_dvd`'s proof (it already proves
`U' > 0`, `V' > 0`, `V' < V`, preservation over `ℤ`), add `T ∘ D = id`
and strong induction. Do not try to reuse the xor lemma as a black box.

## 3. Three consequences: `y ∣ ℓ`, `ℓ ≤ s`, `y ≤ s`

### 3.1 Pair congruence mod `y` (and mod `t+1`)

Modulo `y`: `2t = (y-1)(y+2) ≡ -2`, `2(t+1) = 2(u+1)y ≡ 0`,
`2t+1 ≡ -1`. Modulo `t+1`: `2t ≡ -2`, `2(t+1) ≡ 0`, `2t+1 ≡ -1`.
Same residues, so one induction gives both:

```
U_k ≡ (-1)^k,   V_k ≡ (-1)^k(2k+1)   (mod y)  and  (mod t+1).
```

Step: `U_{k+1} ≡ -U_k`; `V_{k+1} = 2tU_k + (2t+1)V_k ≡ -2U_k - V_k
≡ -2(-1)^k - (-1)^k(2k+1) = (-1)^{k+1}(2k+3)`. ✓

In `W` notation: `W_m ≡ ±m (mod t+1)` for odd `m`, sign `(-1)^{(m-1)/2}`.
From (★), `y ∣ Y = V_k` (as `s ≥ 1` — this is where `N ≥ 3` enters),
so `y ∣ ℓ`. In particular every prime `p ∣ y` divides `ℓ`, and `ℓ ≥ y`.

### 3.2 Growth: `ℓ ≤ s`

`V_{k+1} = 2tU_k + (2t+1)V_k > (2t+1)V_k`, and
`2t+1 = y² + y - 1 > y²` (as `y ≥ 3`). With `V_0 = 1`,
`V_k > y^{2k}` for `k ≥ 1`. From (★), `y^s > y^{2k}`, so `s > 2k`,
i.e. `s ≥ 2k+1 = ℓ`. Combined with §3.1: **`y ≤ ℓ ≤ s`**, in
particular `s ≥ 3`. This single chain replaces Outside's
`s ≥ (y+3)/2` everywhere below.

### 3.3 The `M ≡ 1 (mod y+1)` step: true, unnecessary

For the record: `x = y+2 ≡ 1 (mod y+1)` gives `R_M(x) ≡ M`;
`y ≡ -1`, `N` odd gives `R_N(y) ≡ 1`; so `M ≡ 1 (mod y+1)`, `M ≥ y+2`
(since `M ≥ 3 ≠ 1`), and `M < N` by termwise comparison. All true.
None of it is used below, because §3.2 is stronger where it matters.
Recommend the formalizer skip it. (It does kill `M = 3` instantly for
`y ≥ 3`, but §8 kills everything anyway.)

## 4. The quotient formula

Fix odd `m ≥ 1` and put `σ = tA_m²`, so by `(P_{(m-1)/2})`,
`σ + 1 = (t+1)W_m²`. Define integers `G_j = G_j(σ)` by

```
G_0 = 1,   G_1 = 4σ + 1,   G_{j+1} = (4σ+2)G_j - G_{j-1}  (j ≥ 1).
```

**Lemma (quotient).** For odd `m ≥ 1` and all `j ≥ 0`,
`W_{(2j+1)m} = W_m · G_j(σ)`. In particular for odd prime `p`,
`W_{pm}/W_m = G_{(p-1)/2}(σ)`.

*Proof.* γ-pairs: `(a_0,d_0) = (1,0)`,
`(a_{n+1},d_{n+1}) = ((2t+1)a_n + 2t(t+1)d_n, 2a_n + (2t+1)d_n)`.
Three inductions, each a ring identity:

(i) Norm: `a_n² - t(t+1)d_n² = 1` (step multiplies the norm by
`(2t+1)² - 4t(t+1) = 1`).

(ii) Transformation: `T^n(U,V) = (a_nU + (t+1)d_nV, td_nU + a_nV)`.
Step: apply `T` and collect coefficients; the `U`-coefficient of the
first coordinate is `(2t+1)a_n + 2t(t+1)d_n = a_{n+1}`, etc. ✓
In particular `(U_n,V_n) = (a_n + (t+1)d_n, a_n + td_n)`.

(iii) Doubling at odd index: for `m = 2k+1`,
`(a_m, d_m) = (2tU_k² + 1, 2U_kV_k) = (2σ + 1, 2A_mW_m)`.
Base `k = 0`: `(a_1,d_1) = (2t+1, 2)`. Step `k → k+1` is two γ-steps
on the left, one ascent step on the right; both resulting identities
reduce to the invariant `tU_k² + 1 = (t+1)V_k²`:
`a`-difference `= 8t(t+1)·(tU_k² + 1 - (t+1)V_k²)`,
`d`-difference `= 4(2t+1)·(tU_k² + 1 - (t+1)V_k²)`
(symbolically verified; sign flips if the invariant is stated in the
opposite orientation — Outside's coefficients `-8t(t+1)`, `-4(2t+1)`
are the same identity read the other way). ✓

Now `T^m` has matrix `[[a_m, (t+1)d_m],[td_m, a_m]]` by (ii), trace
`2a_m`, determinant `a_m² - t(t+1)d_m² = 1` by (i). Direct entry check
gives the Cayley–Hamilton identity `(T^m)² = 2a_mT^m - I`, i.e. in
additive form `(T^m)²v + v = 2a_mT^mv` for every vector `v`.
Apply to `v = T^{(j-1)m}(A_m, W_m)` (`j ≥ 1`) and take second
coordinates. Since `T^{qm}(A_m,W_m)` has index `qm + (m-1)/2`, i.e.
second coordinate `W_{(2q+1)m}`, writing `b_j = W_{(2j+1)m}`:

```
b_{j+1} + b_{j-1} = 2a_m b_j = (4σ+2)b_j        (j ≥ 1),
```

using `a_m = 2σ + 1` from (iii). Base cases: `b_0 = W_m = W_m·G_0`;
`b_1 = W_{3m}` is the second coordinate of `T^m(A_m,W_m)`, which by
(ii) and (iii) is `td_mA_m + a_mW_m = 2tA_m²W_m + (2tA_m²+1)W_m
= (4σ+1)W_m = W_m·G_1`. And `W_mG_j` satisfies the same recurrence in
`j` by definition of `G_j`. Two-step induction on `j` gives
`b_j = W_mG_j` for all `j`. ∎

No binomial sums, no square roots, no matrix API needed in Lean:
γ-pair and transformation are pair inductions; Cayley–Hamilton is the
additive identity above applied to one specific vector. State
recurrences additively (`b_{j+1} + b_{j-1} = (4σ+2)b_j`) to avoid
natural subtraction; `G_j` itself lives over `ℤ` (Outside's `chebG`).

## 5. Taylor congruence and `p ≥ 5`: `v_p(W_ℓ) = v_p(ℓ)`

`G_j(σ)` is a polynomial in `σ` with integer coefficients (induction
from the recurrence). Write `g_j = G_j(-1)`, `h_j = G_j'(-1)`. Taylor
at `σ = -1` over `ℤ` is exact:

```
G_j(σ) ≡ g_j + h_j(σ+1)   (mod (σ+1)²).                          (T)
```

Values: at `σ = -1` the recurrence multiplier is `-2`, and two-step
induction from `g_0 = 1`, `g_1 = -3` gives

```
g_j = (-1)^j(2j+1).
```

Differentiating the recurrence `G_{j+1} = (4σ+2)G_j - G_{j-1}` and
evaluating at `σ = -1`: `h_0 = 0`, `h_1 = 4`,
`h_{j+1} = 4g_j - 2h_j - h_{j-1}`. Two-step induction gives the
**corrected** closed form (see verdict item 1):

```
3h_j = 2(-1)^{j+1}(2j+1)j(j+1).
```

(Induction step is the polynomial identity
`C_{j+1} = 12g_j - 2C_j - C_{j-1}` for `C_j = 3h_j`, verified by
expansion. Formalization tip: prove the congruence for `3G_j` with the
explicit coefficient `C_j` and divide by 3 modulo `p²` at the end,
`p ≠ 3` — this avoids defining `h_j` by a two-step recurrence in Lean.)

Now let `p ≥ 5` be prime with `p ∣ t+1` (in the application `p ∣ y`),
`m` odd, `σ = tA_m²`, `j = (p-1)/2`, quotient
`Q_m = W_{pm}/W_m = G_j(σ)` by §4. Then:

- `g_j = ±p` since `2j+1 = p`.
- `p ∣ h_j`: `3h_j = ±2p·j(j+1)` and `p ∤ 3` (as `p ≥ 5`), so
  `p ∣ h_j` by primality.
- `p ∣ σ + 1 = (t+1)W_m²` since `p ∣ t+1`.

Hence by (T), `Q_m ≡ ±p (mod p²)`: the term `h_j(σ+1)` is divisible
by `p²`, as is the `(σ+1)²` remainder. So

```
v_p(W_{pm}/W_m) = 1   for every odd m, every prime p ≥ 5, p ∣ t+1.
```

Note: no hypothesis `p ∣ m` or `p ∤ m` — the quotient always
contributes exactly one factor of `p`. Iterate: write odd
`ℓ = p^a m_0`, `p ∤ m_0`, `a ≥ 0`. Each of the `a` quotient steps
`W_{p^{i+1}m_0}/W_{p^im_0}` has valuation 1, and
`W_{m_0} ≡ ±m_0 (mod t+1)` (§3.1) with `p ∣ t+1` gives
`W_{m_0} ≡ ±m_0 ≢ 0 (mod p)`. Therefore

```
v_p(W_ℓ) = a = v_p(ℓ)   for all odd ℓ, prime p ≥ 5, p ∣ t+1.     (LTE≥5)
```

This is strictly stronger than needed and collapses the base term:
`v_p(W_p) = 1`. Edge cases: `a = 0` (no steps, `v_p(W_ℓ) = 0 = v_p(ℓ)`);
`m_0 = 1` (`W_1 = 1`). Both fine.

## 6. The prime `p = 3`

Assume `3 ∣ t+1` (in the application `3 ∣ y`). The Taylor argument
breaks exactly where it should: `3h_1 = 12`, `h_1 = 4`, `3 ∤ h_1`,
so `v_3` of the quotient is not forced to 1 — it equals `v_3(W_3)`,
which can be large (§7). One extra congruence carries it.

Quotient at `p = 3`: `Q_m = W_{3m}/W_m = G_1(σ) = 4σ + 1
= 4(t+1)W_m² - 3`, using `σ + 1 = (t+1)W_m²`. Also
`W_3 = 4t + 1 = 4(t+1) - 3`.

**Case `3 ∣ m`.** By §3.1, `W_m ≡ ±m ≡ 0 (mod 3)` (using `3 ∣ t+1`).
So `4(t+1)W_m²` has `v_3 ≥ 1 + 2 = 3`, and
`Q_m = 4(t+1)W_m² - 3` has `v_3(Q_m) = 1` exactly
(`Q_m/3 ≡ -1 (mod 3)`). ✓

**Case `3 ∤ m`.** Claim: `W_3 ∣ W_m² - 1`.
The pair sequence satisfies `V_{k+2} + V_k = (4t+2)V_{k+1}` for all
`k ≥ 0` (Cayley–Hamilton for `T` itself: trace `4t+2`, determinant 1;
direct entry check as in §4). Modulo `W_3 = 4t+1`, the multiplier
`4t+2 ≡ 1`, so `V_{k+2} ≡ V_{k+1} - V_k (mod W_3)`, whence
`V_{k+3} ≡ V_{k+2} - V_{k+1} ≡ -V_k (mod W_3)`. With `V_0 = 1`,
`V_1 = W_3 ≡ 0`, `V_2 ≡ V_1 - V_0 = -1`:
`V_k ≡ ±1 (mod W_3)` if `k ≢ 1 (mod 3)`, and `V_k ≡ 0` if
`k ≡ 1 (mod 3)`. For `m = 2k+1`: `3 ∣ m ⟺ k ≡ 1 (mod 3)`. So
`3 ∤ m` gives `W_m = V_k ≡ ±1 (mod W_3)`, i.e. `W_3 ∣ W_m² - 1`. ✓
(Edge `m = 1`: `W_1² - 1 = 0`, trivially divisible.)

Then `Q_m - W_3 = 4(t+1)(W_m² - 1)`, so writing `W_m² - 1 = W_3z`,

```
Q_m = W_3 · (1 + 4(t+1)z),   bracket ≡ 1 (mod 3) since 3 ∣ t+1,
```

hence `v_3(Q_m) = v_3(W_3)` exactly. The possibly large base valuation
is carried through the first quotient step untouched. ✓

**Iteration.** Odd `ℓ = 3^a m_0`, `3 ∤ m_0`, `a ≥ 1`. First step
`W_{3m_0}/W_{m_0}` has valuation `v_3(W_3)` (case `3 ∤ m_0`);
each subsequent step `W_{3^{i+1}m_0}/W_{3^im_0}`, `i ≥ 1`, has
valuation 1 (case `3 ∣ 3^im_0`); and `v_3(W_{m_0}) = 0` since
`W_{m_0} ≡ ±m_0 ≢ 0 (mod 3)` by §3.1. Total:

```
v_3(W_ℓ) = v_3(W_3) + (a - 1) = v_3(W_3) + v_3(ℓ/3),   3 ∣ ℓ odd.  (LTE_3)
```

## 7. The exact lemma, and the `y = 87` failure of the naive bound

Unified statement (state it with `ℓ = pm` in Lean to avoid natural
division): for odd prime `p ∣ t+1`, odd `m ≥ 1`,

```
v_p(W_{pm}) = v_p(W_p) + v_p(m).                                  (LTE)
```

For `p ≥ 5` this is (LTE≥5) applied to `pm` and to `p`
(`v_p(W_p) = 1`); for `p = 3` it is (LTE_3) with `ℓ = 3m`.
Only the upper bound `v_p(W_{pm}) ≤ v_p(W_p) + v_p(m)` is used in §8,
but equality costs nothing extra — the proof gives it.

Why the base term cannot be dropped: `y = 87`, so `u = 43`,
`t = 43·89 = 3827`, `t + 1 = 3828 = 44·87`, `W_3 = 4t + 1 = 15309
= 3^7 · 7`. So `v_3(W_3) = 7`, while the naive bounds
`v_3(W_ℓ) = v_3(ℓ)` and `v_3(W_ℓ) ≤ v_3(ℓ) + 1` would give `1` and
`≤ 2` at `ℓ = 3`: both false. The exact lemma is consistent:
`v_3(W_3) = v_3(W_3) + v_3(1)`. The assembly in §8 survives because
it pays for the base term with size: `3^{v_3(W_3)} ≤ W_3 ≈ 2y²`,
and `s ≥ y` makes `3^s` outgrow `2y²·s`. Any formalization that
states the LTE without the `v_p(W_p)` term is proving a false lemma;
this is the one place the argument can silently go wrong, and
Round 8 already had it right.

## 8. Size finish

From (★): `W_ℓ = y^s`, with `y ∣ ℓ`, `y ≤ ℓ ≤ s` (§3), `s ≥ 3`.
Pick a prime `p ∣ y` (exists, `y ≥ 3`), `e = v_p(y) ≥ 1`. Then
`v_p(W_ℓ) = se`.

**Case: some prime divisor `p ≥ 5` of `y`.** By (LTE≥5),
`se = v_p(ℓ)`, so `p^{se} ∣ ℓ` and `p^{se} ≤ ℓ ≤ s`. But
`p^{se} = (p^e)^s ≥ 5^s > s` for `s ≥ 1`. Contradiction. ∎

**Case: `y = 3^e`** (no prime divisor `≥ 5`, `y` odd `≥ 3`).
By (LTE_3), using `3 ∣ y ∣ ℓ`:
`se = v_3(W_3) + v_3(ℓ/3)`, so

```
3^{se} = 3^{v_3(W_3)} · 3^{v_3(ℓ/3)} ≤ W_3 · (ℓ/3) ≤ W_3·s/3,
```

using `p^{v_p(n)} ≤ n` for `n ≥ 1` twice and `ℓ ≤ s`.
Now `W_3 = 4t + 1 = 2(y-1)(y+2) + 1 = 2y² + 2y - 3 < 2y² + 2y
≤ 2s² + 2s` (as `y ≤ s`), and `3^{se} ≥ 3^s` (as `e ≥ 1`). So it
suffices that `3^s > (2s² + 2s)s/3` for `s ≥ 3`, i.e.
`3^{s+1} > 2s³ + 2s²`. Base `s = 3`: `81 > 72`. Step: multiply by 3;
need `3(2s³ + 2s²) ≥ 2(s+1)³ + 2(s+1)²` for `s ≥ 3`, i.e.
`4s³ - 2s² - 10s - 4 ≥ 0`, true at `s = 3` (value 56) and increasing.
Contradiction. ∎

This completes the odd–odd theorem. Note the case split is on `y`,
not on `ℓ`: if `y` has a prime factor `≥ 5` we are done immediately,
and the delicate `p = 3` machinery is only needed when `y` is a power
of 3 — but (LTE_3) itself is stated and proved for any `t` with
`3 ∣ t+1`, no power-of-3 hypothesis needed.

## 9. Combined unconditional gap-two theorem and edge cases

Parity (odd bases): `R_k(odd) ≡ k (mod 2)`, each term odd. So for
`y` odd, mixed length parity is impossible:
`R_M(y+2) ≡ M`, `R_N(y) ≡ N (mod 2)`. Remaining cases for odd `y`:
both lengths even (`gap2.lean`, proved), both lengths odd (§§1–8).
Both-odd with lengths `≥ 2` forces lengths `≥ 3` automatically, which
is exactly the hypothesis `r, s ≥ 1` used above.

**Theorem (gap-two, odd smaller base).** For odd `y ≥ 3` and
`M, N ≥ 2`: `R_M(y+2) ≠ R_N(y)`.

In Lean form (matching `gap2.lean`'s `repunit`):

```lean
theorem gap_two_odd_base {y M N : ℕ} (hy : Odd y) (hy3 : 3 ≤ y)
    (hM : 2 ≤ M) (hN : 2 ≤ N) :
    repunit (y + 2) M ≠ repunit y N
```

**Corollary (all smaller bases `≥ 2`), with one extra cheap lemma.**
If `y` is even, both bases are even, and for even base `b`, length
`k ≥ 2`: `R_k(b) ≡ 1 + b (mod 4)` (terms `b^i`, `i ≥ 2`, divisible
by `b²`, hence by 4). So `R_M(y+2) ≡ 3 + y ≢ 1 + y ≡ R_N(y) (mod 4)`.
Hence: for all `y ≥ 2`, `M, N ≥ 2`, `R_M(y+2) ≠ R_N(y)`. Honesty
note: this mod-4 lemma is **not** in `gap2.lean` and not part of
"even–even + odd–odd + parity" as tasked; it is ~15 lines and proved
on paper above, but the corollary should not be claimed as formalized
until it is added. The odd-base theorem is what the three tasked
ingredients give.

Edge cases, checked:

- **Length 3.** `M = 3` (larger base): covered by §8 with no special
  casing (also killed instantly by §3.3). `N = 3`: `s = 1`, but §3.2
  forces `s ≥ y ≥ 3` under the equality assumption — contradiction
  already there. `M = N = 3`: e.g. `R_3(5) = 31 ≠ 13 = R_3(3)`. ✓
- **`t = 1` in `gap2.lean` notation, i.e. bases `3, 5`** (`y = 3`,
  `u = 1`): even–even is `gap_two_even_even` at `t = 1`. Odd–odd has
  Pell parameter `t = 5`, `W_3 = 21`, `y = 3^1` falls in the §8
  power-of-3 case with `s ≥ 3`: `3^s ≤ W_3·s/3 = 7s` fails at
  `s = 3` (`27 > 21`) and beyond. ✓ No small-case exception.
- **Equal lengths `M = N`.** Trivially impossible by termwise
  comparison (`(y+2)^i > y^i` for `i ≥ 1`, `M ≥ 2`), but the proof
  does not need this: mixed parity is vacuous, both-even and both-odd
  arguments run unchanged. (Under equality §3.3 would give `M < N`,
  contradicting `M = N` — consistent, not needed.) ✓
- **Swapped bases.** The theorem attaches `M` to the larger base,
  `N` to the smaller. The swapped equation `R_N(y) = R_M(y+2)` is the
  same equality read backwards. If a statement has bases `b, b+2` with
  lengths attached in the other order, rename `y := b`. There is no
  separate swapped case. ✓
- **Length 2.** `M = N = 2`, `y` odd: even–even at `a = b = 1`,
  included in `gap2.lean`. One length 2, other odd: mixed parity,
  mod 2. ✓
- **`y = 2`** (bases `2, 4`): only via the mod-4 corollary;
  `R_M(4) ≡ 1`, `R_N(2) ≡ 3 (mod 4)`. Not covered by the odd-base
  theorem. ✓ (flagged, not hidden)
- **Sharpness.** `y = 1` is a genuine counterexample family:
  `R_2(3) = 4 = R_4(1)`, and odd–odd `R_3(3) = 13 = R_13(1)`.
  Length 1: `R_1(b) = 1` on both sides. Length 0: `0 = 0`.
  So `y ≥ 2`, `M, N ≥ 2` are all necessary. The proof uses `y ≥ 3`
  odd for: `t ≥ 1` in classification, `s ≥ 1` for `y ∣ ℓ`,
  `2t+1 > y²` for growth, existence of a prime divisor, `s ≥ 3`
  for the size induction base. ✓

## 10. Gaps, hidden assumptions, formalization risks

**Mathematical gaps: none found.** Every step above is justified from
the definitions; no citation is load-bearing. In particular:

- No Lucas-sequence LTE from the literature is invoked. The sequence
  `W_ℓ` is *defined* by the pair recurrence, and (LTE) is proved from
  the quotient formula + Taylor + the mod-`W_3` congruence. The
  ramified hypothesis is exactly `p ∣ t+1`, which holds because
  `p ∣ y ∣ t+1`. If `p ∤ t+1` the lemma is false in general
  (e.g. `t = 1`, `p = 3`, so `3 ∤ t+1 = 2`: `W_9 = V_4 = 985`,
  `v_3(W_9) = 0`, while the `p ≥ 5`-style collapse would predict
  `v_3(9) = 2`) — hypothesis is essential and present.
- Classification uses only `t ≥ 1`; the specific form
  `t = u(2u+3)` enters only through `y ∣ t+1`, `2t+1 > y²`, and
  `W_3 = 2y² + 2y - 3`. A formalizer may keep the pair/LTE lemmas
  generic in `t` with hypothesis `p ∣ t+1`, as Outside designed.
- The upper-bound-only usage is real: §8 uses `se = v_p(W_ℓ)` from
  (★) and needs `v_p(W_ℓ) ≤` (base term) to bound `3^{se}` above.
  Equality is proved anyway; stating equality is fine and simpler to
  iterate.

**Formalization risks (API/bookkeeping, not mathematics):**

1. Two-step inductions everywhere: `G_j` recurrence, `C_j = 3h_j`
   formula, quotient `b_j = W_mG_j`, `V_{k+3} ≡ -V_k` iteration by
   `k mod 3`. Use pair-state definitions or `P j ∧ P (j+1)`
   strengthenings; budget friction here, it is where checks will go.
2. Natural subtraction: parametrize `ℓ = 2k+1` and `ℓ = pm` instead
   of `(ℓ-1)/2` and `ℓ/p` in lemma statements; state recurrences
   additively; keep `G_j` over `ℤ` and cast `W` up.
3. `padicValNat` API: multiplicativity needs nonzero factors
   (`W_ℓ ≥ 1`, quotients positive since `W_{(2j+1)m} = W_mG_j` with
   both `W` positive forces `G_j ≥ 1`); `p^{v_p(n)} ≤ n` and
   `p^{se} ∣ ℓ ⇒ p^{se} ≤ ℓ` need the right lemma names — grep
   first, fallback is a divisibility-only formulation
   (`¬ p^{a+1} ∣ W_ℓ` style) as Outside noted.
4. Classification must be extracted/refactored from
   `pell_no_exactly_one_dvd`; it is not a corollary of that lemma's
   statement. The `Δ` argument is already formalized inside it.
5. The corrected Taylor coefficient (§5): prove
   `3G_j(σ) ≡ 3(-1)^j(2j+1) + 2(-1)^{j+1}(2j+1)j(j+1)(σ+1)
   (mod (σ+1)²)` by two-step induction, then reduce mod `p²`
   dividing by 3 (`p ≥ 5`). Do not formalize Outside's `h_j` formula.

**Estimate honesty.** Outside's 250–350 lines for the LTE (§§4–7 here)
remains plausible. Assembly (§§2–3, 8) with the §3.3 simplification is
~100–150 lines given classification extraction, not 150–190. Total new
formalization beyond `gap2.lean`: ~350–500 lines. The risk is
recurrence-induction bookkeeping consuming checks, not a missing idea.
Payoff honesty unchanged from Round 8: this completes gap-two
unconditionally and closes no H2/H3 leaf; it is a clean infinite-family
exclusion plus reusable Pell/LTE infrastructure.

## Appendix: numerical sanity (not proof)

Python checks run this round: quotient identity
`W_{(2j+1)m} = W_mG_j(tA_m²)` for `t ∈ {1,2,5,11,3827}`,
`m ∈ {1,3,5,9,15}`, `j ≤ 4`; `v_p(W_ℓ) = v_p(ℓ)` for all `t < 60`,
primes `p ≥ 5` with `p ∣ t+1`, odd `ℓ < 40`; (LTE_3) for all `t < 60`
with `3 ∣ t+1`, odd `ℓ < 40`, `3 ∣ ℓ`; `W_3 ∣ W_m² - 1` for
`3 ∤ m`, `t < 80`, `3 ∣ t+1`; pair congruences mod `y` and mod `t+1`
and growth `V_k > y^{2k}` for odd `y < 200`; `h_j` values
`0, 4, -20, 56, -120, …` confirming the factor-of-2 correction;
`y = 87`: `t = 3827`, `W_3 = 15309 = 3^7·7`. All passed. These are
sanity checks on the statements, not substitutes for the proofs above.
