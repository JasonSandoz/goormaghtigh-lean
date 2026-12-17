# Round 8 — Pure Mathematician: gap-two even–even + H2 filter audit

Theo Marchetti, Pure Mathematician. No Lean checks run, no Lean files edited.
Sources read: `research-record.md` Round 7, `lab/round7-outside.md` §1,
`agent.txt` (jangojangojango gap-two note, 2026-12-03),
`jay-h3-fencepost-and-h2-filters.md` §3, `h2mod5.lean`, and the
mod-3/divisor sections of `lab/tree/R1.H2.R1.lean`
(`prime_dvd_x2x1`, `not_nine_dvd`, `dvd_x2x1_mod_three`, `main`, leaves
`H1`/`H2`).

## Notation and the orientation clash (read this first)

`R_k(b) = 1 + b + … + b^{k-1}` (`repunit b k` in Lean).

Three orientations are in play and they are **not** the same letters:

| source | equation | length-3 base | even-length base |
|---|---|---|---|
| desk / R1.H2.R1 / `h2mod5.lean` | `R_3(x) = R_n(y)`, `n` even | `x` (larger) | `y` (smaller, even) |
| Jay filters §3 | `R_m(x) = R_3(y)` | `y` | `x` |
| gap-two (Outside §1, agent.txt) | `R_M(x) = R_N(y)`, `x = y+2` | — | `y` smaller, `x` larger |

So **Jay's `x` is desk `y`, and Jay's `y` is desk `x`.** Every Jay filter
below is restated with neutral letters `R_m(a) = R_3(b)` (`a` = even-length
base, `b` = length-3 base), then translated to desk letters (`a = y`,
`b = x`, `m = n`). Transplanting Jay's conclusions onto desk `x` without
swapping is invalid: e.g. "2∣m ⇒ 2∣x, x ≢ 1 (mod 3)" is about the
even-length base; desk `x` (length-3 base) has no forced parity and
satisfies `x ≡ 1 (mod 3)` in the entire R1.H2.R1 branch `H2`. (Since H2
conjecturally has no solutions at all, "invalid" here means the divisor
argument does not yield it and it contradicts the branch hypotheses —
not that a counterexample solution exists.)

## Blunt verdict

- **(A) Gap-two even–even is completely and elementarily true.** The
  Outside reconstruction is correct in substance, with one false sentence
  to fix: "exactly one coordinate of every `(U_k,V_k)` is divisible by
  `y`" is false at `k=0`, where `(U_0,V_0)=(1,1)` and *neither* coordinate
  is divisible by `y ≥ 3`. The correct invariant is that ascent/descent
  swaps divisibility by `y`, so the number of divisible coordinates is
  preserved; base `(1,1)` has none, the putative solution has one
  (`V = y^{N/2}`), contradiction. In fact `U` not divisible is not even
  needed: `V_k` alone is never divisible by `y`.
- **(B) Every Jay H2 filter and the prime-divisor package is mathematically
  true under Jay's orientation**, with two hypothesis caveats (odd prime
  essential for the `p²` part; prime `q` essential). But **all of it is
  duplicative of R1.H2.R1** at `p=3`, several items are strictly weaker
  than what R1 already encodes, and the mod-5 exclusions in `h2mod5.lean`
  are corollaries of "5 ∤ R_3(x)" from the same prime package. None of it
  closes a leaf or adds a leaf hypothesis. Do not spend checks
  formalizing the filters as H2 progress; the only reusable items are
  gap-two descent (Part A) and, if ever needed elsewhere, the general
  prime-length divisor package.

---

# Part A. Gap two, even–even: complete proof

## A.1 Statement and parity reductions

**Theorem (gap two, all cases except odd–odd).** Let `y ≥ 2`, `M, N ≥ 2`,
`x = y + 2`. If `y` is even, or `M` is even, or `N` is even, then
`R_M(x) ≠ R_N(y)`.

In particular there is no even–even solution for any `y ≥ 2`, and no
solution at all with `y` even or with mixed length parity. The remaining
case `y` odd, `M, N` odd is §A.6 (conditional on an LTE lemma, not
attempted here).

Sharpness of hypotheses: length 1 gives `R_1 = 1` on both sides (trivial
equality), length 0 gives `0 = 0`; base `y = 1` gives `R_N(1) = N`, e.g.
`R_2(3) = 4 = R_4(1)`. So `y ≥ 2`, `M, N ≥ 2` are all needed. Note
`M < N` would follow from equality when `M, N ≥ 2` (termwise
`x^i > y^i` for `i ≥ 1`), but the proof below does not need it.

*Case `y` even (any lengths `M, N ≥ 2`).* Then `x = y+2` is even. For
even base `b` and length `k ≥ 2`, every term `b^i`, `i ≥ 2`, is divisible
by `b²`, hence by 4, so `R_k(b) ≡ 1 + b (mod 4)`. Thus
`R_M(x) ≡ 1 + x = 3 + y (mod 4)` but `R_N(y) ≡ 1 + y (mod 4)`: unequal.
This includes `y = 2, x = 4` (`R_M(4) ≡ 1`, `R_N(2) ≡ 3 (mod 4)`) and
length 2 on either side.

*Case `y` odd, mixed length parity.* Then `x` is odd and
`R_k(odd) ≡ k (mod 2)`, so equality forces `M ≡ N (mod 2)`. Mixed parity
is impossible. Remaining: `y` odd `≥ 3`, `M, N` both even or both odd.

## A.2 The norm equation (even–even)

Now `y = 2t + 1` with `t ≥ 1`, `x = y + 2 = 2t + 3`, `M = 2r`, `N = 2s`
with `r, s ≥ 1` (so `M, N = 2` is included as `r = 1` or `s = 1`). Put

```
U = x^{M/2} = x^r,    V = y^{N/2} = y^s.
```

Orientation check: `U` belongs to the **larger** base `x = y+2`, `V` to
the smaller base `y`. Since `(b-1) R_k(b) = b^k - 1`,

```
(x-1) R_M(x) = U² - 1,    (y-1) R_N(y) = V² - 1,
x - 1 = y + 1 = 2(t+1),   y - 1 = 2t.
```

Equality `R_M(x) = R_N(y)` cross-multiplies to
`(y-1)(U²-1) = (x-1)(V²-1)`, i.e. `2t(U²-1) = 2(t+1)(V²-1)`, i.e.

```
F_t(U,V) := tU² - (t+1)V² = -1,    equivalently    tU² + 1 = (t+1)V².   (P)
```

The sign is `-1` with this orientation; swapping `U, V` would flip it.
Sanity: `t = 1` (`y=3, x=5`) gives `U² - 2V² = -1`, solutions
`(1,1), (7,5), …` — neither coordinate a required power, as expected.

Also `V = y^s` is divisible by `y` (as `s ≥ 1`), while
`U = x^r ≡ 2^r (mod y)` is not (`y` odd `≥ 3`, so `gcd(y,2)=1`). Only
the first fact is needed below.

## A.3 Descent lemma for (P)

Define, for fixed `t ≥ 1`,

```
D(U,V) = ((2t+1)U - 2(t+1)V,  (2t+1)V - 2tU)      (descent)
A(U,V) = ((2t+1)U + 2(t+1)V,  2tU + (2t+1)V)      (ascent)
```

**Lemma.** (i) `A` and `D` preserve `F_t`:
`F_t(A(U,V)) = F_t(D(U,V)) = F_t(U,V)`.
(ii) `A ∘ D = D ∘ A = id`.
(iii) If `U, V ≥ 1` satisfy (P) and `V > 1`, then `D(U,V) = (U',V')`
satisfies `U', V' ≥ 1`, (P), and `V' < V`.
(iv) If `U, V ≥ 1` satisfy (P) and `V = 1`, then `U = 1`.
Hence every positive solution of (P) is `A^k(1,1)` for a unique `k ≥ 0`.

*Proof.* Write `a = 2t+1`; note `a² - 4t(t+1) = 1`.

(i) Direct expansion. For `D`: the `U²` coefficient of `F_t(D(U,V))` is
`t·a² - (t+1)·4t² = t(a² - 4t(t+1)) = t`; the `V²` coefficient is
`t·4(t+1)² - (t+1)a² = (t+1)(4t(t+1) - a²) = -(t+1)`; the `UV`
coefficient is `-4at(t+1) + 4at(t+1) = 0`. So `F_t(D(U,V)) = F_t(U,V)`;
`A` is identical with cross terms cancelling the other way.

(ii) The matrices are `[[a, -2(t+1)], [-2t, a]]` and
`[[a, 2(t+1)], [2t, a]]`, determinant `a² - 4t(t+1) = 1`, and they are
mutual inverses by direct multiplication.

(iv) `V = 1` in (P): `tU² = t`, and `t ≥ 1` gives `U² = 1`, `U = 1`.

(iii) First `U > V`: from (P), `tU² = (t+1)V² - 1 > tV²` iff `V² > 1`,
true since `V > 1`; divide by `t ≥ 1`.

`V' < V`: `V' = (2t+1)V - 2tU < V ⟺ 2tV < 2tU ⟺ V < U`. ✓

`V' > 0`: `((2t+1)V)² - (2tU)² = (4t²+4t+1)V² - 4t²U²`. Substituting
`4t²U² = 4t(t+1)V² - 4t` (from (P) times `4t`) gives `V² + 4t > 0`.
Since `(2t+1)V + 2tU > 0`, the other factor `V' = (2t+1)V - 2tU` is
positive. ✓

`U' > 0`: this is the one non-obvious step (note `D(1,1) = (-1,1)`, so
positivity genuinely uses `V > 1`). Suppose `U' ≤ 0` and put
`Δ = -U' = 2(t+1)V - (2t+1)U ≥ 0`. Then

```
Δ · (2(t+1)V + (2t+1)U) = 4(t+1)²V² - (2t+1)²U² = 4(t+1) - U²,
```

using `(t+1)V² = tU² + 1` to replace `4(t+1)²V² = 4t(t+1)U² + 4(t+1)`
and `(2t+1)² = 4t(t+1) + 1`. If `Δ ≥ 1`, the left side is
`≥ 2(t+1)V ≥ 4(t+1)` (as `V ≥ 2`), but the right side is
`4(t+1) - U² < 4(t+1)`: contradiction. If `Δ = 0`, then
`2(t+1)V = (2t+1)U`; since `gcd(2t+1, 2t+2) = 1` (consecutive integers),
`2t+1 ∣ V`, say `V = (2t+1)j`, forcing `U = 2(t+1)j`, and (P) becomes
`-(t+1)j² = -1`, impossible for `t ≥ 1`, `j ≥ 1`. Hence `U' > 0`. ✓

Classification: strong induction on `V`. If `V = 1`, `(U,V) = (1,1)` by
(iv). If `V > 1`, `D(U,V)` is a smaller positive solution, so by
induction `D(U,V) = A^k(1,1)`, and applying `A` (inverse by (ii)) gives
`(U,V) = A^{k+1}(1,1)`. Uniqueness: `A` strictly increases the second
coordinate (`2tU + (2t+1)V > V`), so `k` is determined by `V`. ∎

This fills the two gaps in jangojangojango's sketch (positivity of `U'`,
and `U > V` for `V' < V`). The agent.txt claim that this was Lean-verified
elsewhere (`noGapTwoEvenEven`, SHA given, source not in workspace) is not
relied on here.

## A.4 Divisibility propagation and contradiction

Work modulo `y = 2t + 1`. Note `2t + 1 ≡ 0`, `2(t+1) = 2t+2 ≡ 1`,
`2t ≡ -1 (mod y)`. Hence ascent acts as

```
A(U,V) ≡ (V, -U) (mod y),
```

i.e. divisibility by `y` swaps coordinates (up to sign). In exact
integer form, useful for Lean:
`(A(U,V))₁ = V + y(U+V)` and `(A(U,V))₂ + U = y(U+V)`.
Descent similarly: `D(U,V) ≡ (-V, U) (mod y)`.

Consequently the number of coordinates divisible by `y` is invariant
under `A` and `D`. The base pair `(1,1)` has **none** divisible
(`y ≥ 3`), so no `A^k(1,1)` has either coordinate divisible by `y`
(induction on `k` via the swap). But the putative solution has
`(U,V) = A^k(1,1)` by §A.3 and `y ∣ V = y^s`, `s ≥ 1`: contradiction. ∎

Equivalently, descending from `(U,V)` (exactly one coordinate divisible:
`V` yes, `U ≡ 2^r` no) preserves "exactly one" down to `(1,1)`, which
has none. This is the correct form of the Outside §1.4 sentence flagged
in the verdict: "exactly one" holds for descent iterates of the putative
solution, **not** for all `(U_k, V_k) = A^k(1,1)`, where the truth is
"none". Either formulation gives the contradiction; the ascent/"none"
version needs only `y ∣ V`.

## A.5 Edge cases and naming, collected

- `y` even: killed mod 4 for **all** lengths `≥ 2`, before any parity
  split. Even–even with `y` even needs no descent.
- `y` odd, mixed parity: killed mod 2.
- `y` odd `≥ 3`, even–even: descent above. `M = 2` (`r=1`, `U = x`) and
  `N = 2` (`s=1`, `V = y`) are included with no special casing; the
  argument never uses `r, s ≥ 2` or `M < N`. H3's even–even leaf
  (`M, N ≥ 4`) is a subcase.
- `t ≥ 1` is used in: `U > V` (divide by `t`), `V' < V`, `Δ = 0`
  impossibility, base case `V = 1 ⇒ U = 1`. At `t = 0` (`y = 1`) the
  theorem is false (see §A.1).
- Naming: if the larger base is called `y` and smaller `x = y - 2`, set
  smaller `= 2t+1` as above; the formulas are in terms of the **smaller**
  base. In desk H2 letters, gap-two would read `x = y + 2` with lengths
  3 vs even — mixed parity and `y` even, already killed by mod 4; the
  even–even theorem has no H2 content, its content is for H3-type
  both-even lengths. It closes no existing leaf; it is an exclusion
  fragment plus reusable descent infrastructure.
- The agent.txt shifted-gap generalization (`d ∣ y-1`, `t = (y-1)/d`,
  `gcd(y, d-2) > 1` or `gcd(x, d+2) > 1`) is mathematically sound by the
  same argument — same equation (P), and any prime `p ∣ 2t+1` swaps
  divisibility, with the gcd condition supplying a prime dividing
  exactly one of `U, V` — but it is not needed here and its claimed Lean
  source is not in the workspace.

## A.6 Odd–odd: exact LTE lemma needed (stated, not attempted)

For `y ≥ 3` odd, `x = y+2`, `M = 2r+1`, `N = 2s+1`, cross-multiplying
gives `(y+1)y^N - (y-1)x^M = 2`, i.e. with `X = x^r`, `Y = y^s` and
`t = (y-1)(y+2)/2` (so `t + 1 = y(y+1)/2`), again `tX² - (t+1)Y² = -1`.
So `(X,Y) = A_t^k(1,1)` by §A.3, but now `2t + 1 = y² + y - 1 ≡ -1
(mod y)`: the swap argument dies, and one instead gets
`V_k ≡ (-1)^k(2k+1) (mod y)`, forcing primes dividing `y` to divide
`ℓ = 2k+1`, and needs a valuation comparison `v_p(y^s)` vs `v_p(ℓ)`.
The single external ingredient is:

**Lemma (Lucas LTE, needed form — unproved here).** Let `y ≥ 3` be odd,
`t` with `2t = (y-1)(y+2)`, `(U_k, V_k) = A_t^k(1,1)` as in §A.3. Let
`p` be a prime dividing `y` (hence `p` odd, `p ∣ t+1`, `p ∤ t`, since
`t ≡ -1 (mod p)`), and let `m ≥ 1` be odd. Then, writing
`W_ℓ = V_{(ℓ-1)/2}` for odd `ℓ`,

```
v_p(W_{pm}) = v_p(W_p) + v_p(m),
equivalently, for odd ℓ divisible by p:  v_p(W_ℓ) = v_p(W_p) + v_p(ℓ/p).
```

Remarks. (1) The base term `v_p(W_p)` must be carried: the naive bound
`v_p(W_ℓ) ≤ v_p(ℓ) + 1` is **false** (Outside: `y = 87`, `p = 3`,
`W_3 = V_1 = 15309`, `v_3 = 7`). (2) This is LTE for the Lucas sequence
`W_ℓ` in the ramified case `p ∣ t+1`; it is absent from Mathlib and its
citation hypotheses have not been re-derived in this workspace — treat
as a named hypothesis, exactly like the Le/abc conditional chunks, until
proved directly. (3) Given this lemma, the rest of odd–odd is elementary
(size: `M ≡ 1 (mod y+1)` forces `s ≥ (y+3)/2`; growth forces `ℓ ≤ s`;
base valuations `v_p(W_p) = 1` for `p ≥ 5` by binomial expansion;
`y = 3^e` by hand) — see Outside §1.5; not re-audited line-by-line here
since the task was to state the lemma, not attempt odd–odd.

## A.7 Lean-ready statements and proof skeleton (Part A)

With `repunit` as in `h2mod5.lean` / upstream (same definition):

```lean
def ascentPair (t : ℕ) (p : ℕ × ℕ) : ℕ × ℕ :=
  ((2 * t + 1) * p.1 + 2 * (t + 1) * p.2, 2 * t * p.1 + (2 * t + 1) * p.2)

lemma pell_descent_step {t U V : ℕ} (ht : 1 ≤ t) (hU : 1 ≤ U) (hV : 2 ≤ V)
    (h : t * U ^ 2 + 1 = (t + 1) * V ^ 2) :
    ∃ U' V' : ℕ, 1 ≤ U' ∧ 1 ≤ V' ∧ t * U' ^ 2 + 1 = (t + 1) * V' ^ 2
      ∧ V' < V ∧ ascentPair t (U', V') = (U, V)

lemma pell_eq_iterate_ascent {t U V : ℕ} (ht : 1 ≤ t) (hU : 1 ≤ U) (hV : 1 ≤ V)
    (h : t * U ^ 2 + 1 = (t + 1) * V ^ 2) :
    ∃ k : ℕ, (U, V) = (ascentPair t)^[k] (1, 1)

lemma ascent_iterate_not_dvd {t k : ℕ} (ht : 1 ≤ t) :
    ¬ (2 * t + 1) ∣ ((ascentPair t)^[k] (1, 1)).1
      ∧ ¬ (2 * t + 1) ∣ ((ascentPair t)^[k] (1, 1)).2

theorem gap_two_even_even {y r s : ℕ} (hy : 2 ≤ y) (hr : 1 ≤ r) (hs : 1 ≤ s) :
    repunit (y + 2) (2 * r) ≠ repunit y (2 * s)

theorem gap_two_not_odd_odd {y M N : ℕ} (hy : 2 ≤ y) (hM : 2 ≤ M) (hN : 2 ≤ N)
    (h : Even y ∨ Even M ∨ Even N) :
    repunit (y + 2) M ≠ repunit y N

-- LTE hypothesis for odd–odd, named, not proved:
def lucasLTE_needed : Prop :=
  ∀ y t p m : ℕ, 3 ≤ y → Odd y → 2 * t = (y - 1) * (y + 2) →
    p.Prime → p ∣ y → Odd m → 1 ≤ m →
    padicValNat p (((ascentPair t)^[(p * m - 1) / 2] (1, 1)).2)
      = padicValNat p (((ascentPair t)^[(p - 1) / 2] (1, 1)).2)
        + padicValNat p m
```

Skeleton: `pell_descent_step` proved over `ℤ` (define `U', V'` by the
`D` formulas, positivity by §A.3(iii) — the `Δ` argument is `nlinarith`-
friendly once the identity `Δ·(2(t+1)V + (2t+1)U) = 4(t+1) - U²` is
supplied — then `Int.toNat`); classification by strong induction on `V`
(`Nat.strong_induction_on`); invariant by induction on `k` using
`(A(U,V))₁ = V + (2t+1)(U+V)` and `(A(U,V))₂ + U = (2t+1)(U+V)`;
norm equation from `(b-1) * repunit b k + 1 = b^k` (R1 `geom_identity`
form, avoids Nat subtraction); mod-4/mod-2 lemmas by splitting the sum
at 2 terms / induction. Estimated 200–280 lines total; high confidence,
no external ingredient.

---

# Part B. Jay's H2 filters and prime-divisor package: audit

Throughout: `R_m(a) = R_3(b)` is Jay's orientation (`a` even-length base
= desk `y`, `b` length-3 base = desk `x`, `m` = desk `n`, `m` even in
H2). Divisibility input: `d ∣ m ⇒ R_d(a) ∣ R_m(a) = R_3(b)`
(`repunit_dvd_of_dvd`, already in `h2mod5.lean` and R1 `repunit_mul`).
This is divisibility only — **not** prime-length reduction
(`R_d(a) ≠ R_d(b)`, no cancellation), consistent with Jay's trap §2.

## B.1 Prime-divisor package: true, hypotheses sharp, `p=3` duplicative

**Claim (Jay).** `p` odd prime, `R_p(y) = Φ_p(y)`. (1) Prime `q ≠ p`
dividing `R_p(y)` satisfies `q ≡ 1 (mod p)`. (2) `p ∣ R_p(y)` implies
`y ≡ 1 (mod p)` and `R_p(y) ≡ p (mod p²)`, so `p² ∤ R_p(y)`.
(3) Every divisor `D ∣ R_p(y)` satisfies `D ≡ 1 (mod p)` or
`D ≡ p (mod p²)`, and `p² ∤ D`.

**Verdict: true** for `y ∈ ℕ` (indeed any integer `y`), `D ≥ 1`.

*Proof.* (1) `q ∤ y` (else `q ∣ R_p(y) ≡ 1`). From
`(y-1)R_p(y) = y^p - 1`, `y^p ≡ 1 (mod q)`, so `ord_q(y) ∣ p`, hence
`ord = 1` or `p`. If `ord = 1`, `y ≡ 1 (mod q)` and
`R_p(y) ≡ p (mod q)`, so `q ∣ p`, `q = p`, excluded. Thus `ord = p` and
`p ∣ q - 1` (order divides `q-1` by Fermat). (2) Mod `p`:
`(y-1)R_p(y) = y^p - 1 ≡ y - 1` by Fermat little. If `R_p(y) ≡ 0`, then
`y ≡ 1 (mod p)`. Conversely if `y = 1 + ap`, expand:
`R_p(y) = Σ_{i<p} (1+ap)^i = p + ap·(p(p-1)/2) + (terms with `(ap)²`)`.
Since `p` is odd, `(p-1)/2` is an integer, so the second term is
divisible by `p²`, as are the rest: `R_p(y) ≡ p (mod p²)`. If
`p ∤ R_p(y)` then `p² ∤ R_p(y)` trivially; if `p ∣ R_p(y)` the
congruence gives `p² ∤ R_p(y)`. (3) Factor `D`: every prime factor
`≠ p` is `≡ 1 (mod p)` by (1); the exponent of `p` in `D` is `≤ 1` by
(2). If `p ∤ D`, `D ≡ 1 (mod p)`. If `p ∣ D`, write `D = pD'`,
`p ∤ D'`, `D' ≡ 1 (mod p)`, so `D = p(1 + kp) ≡ p (mod p²)`. ∎

Sharpness / caveats:

- **`p` odd is essential for (2)–(3):** `p = 2`, `y = 3`:
  `R_2(3) = 4 ≡ 0 (mod 4)`, not `≡ 2 (mod 4)`; `4 ∣ R_2(3)`. (Part (1)
  survives for `p = 2`: odd prime divisors are `≡ 1 (mod 2)`.)
- **`q` prime is essential in (1):** `p = 3`, `y = 4`, `R_3(4) = 21`,
  composite divisor `D = 21 ≡ 0 (mod 3)`, not `1`; it satisfies (3)
  instead: `21 ≡ 3 (mod 9)`.
- `D ≥ 1` needed: negative integer divisors flip the congruences;
  `D = 0` never divides `R_p(y) ≥ 1`. Edge `y = 1`: `R_p = p`, package
  holds; `y = 0`: `R_p = 1`, holds vacuously. Bases `≥ 2` in use.
- `R_p(y) = Φ_p(y)` is correct for prime `p` as polynomial value.

**Duplication at `p = 3` (the only H2 use, applied to `R_3(b)`, desk
`R_3(x) = x²+x+1`):** this is exactly R1.H2.R1's package —
`prime_dvd_x2x1` (prime factor is `3` or `1 mod 3`), `not_nine_dvd`
(`9 ∤ x²+x+1`), `dvd_x2x1_mod_three` (divisor prime to 3 is `1 mod 3`) —
and the formulations are equivalent: Jay's (3) follows from R1's three
(`D = 3D'`, `3 ∤ D'` since `9 ∤ D`, `D' ≡ 1 (mod 3)`, so
`D ≡ 3 (mod 9)`), and R1's follow from Jay's. The general-`p` statement
is a genuine generalization (usable for prime-length sides in H1/H3),
but for H2 it adds nothing.

## B.2 The four filters: all true, all duplicative or weaker

Assume `R_m(a) = R_3(b)`, `m` even (H2). Recall `R_3(b) = b²+b+1` is
always odd and `9 ∤ R_3(b)`.

**Filter 2∣m: `a + 1 ∣ R_3(b)` ⇒ `2 ∣ a`, `a ≢ 1 (mod 3)`, `a ≢ 8 (mod 9)`.**
True. `a+1 = R_2(a) ∣ R_3(b)` odd ⇒ `a` even. By B.1(3) at `p=3`,
`a+1 ≡ 1 (mod 3)` (so `a ≡ 0 (mod 3)`) or `a+1 ≡ 3 (mod 9)` (so
`a ≡ 2 (mod 9)`); either way `a ≢ 1 (mod 3)`, and `a ≡ 8 (mod 9)` would
give `9 ∣ a+1 ∣ R_3(b)`, impossible.
*Strength:* the stated `a ≢ 8 (mod 9)` is much weaker than what the same
argument gives: `a` even plus the two cases gives
**`a mod 18 ∈ {0, 6, 12, 2}`**, i.e. desk `y ≡ 0 (mod 6)` or
`y ≡ 2 (mod 18)` — precisely the two R1.H2.R1 leaves. And `2 ∣ a`,
`a ≢ 1 (mod 3)` are R1 `main`'s first steps (`hy2`, `hy3` via
`y + 1 ∣ x²+x+1`). **Duplicative; `≢ 8 (mod 9)` additionally weak.**

**Filter 4∣m: `a² + 1 ∣ R_4(a) ∣ R_3(b)` ⇒ `6 ∣ a`.**
True. `R_4(a) = (a+1)(a²+1)`. If `3 ∤ a` then `a² + 1 ≡ 2 (mod 3)`,
contradicting B.1(3) (divisor of `R_3(b)` is `1` or `0 mod 3`). Hence
`3 ∣ a`; with `a` even (2∣m), `6 ∣ a`. (Jay's phrasing "3∤x ⇒ … ⇒
forces 6∣x" is this contrapositive plus parity; read literally as
assuming `3 ∤ a` and concluding `6 ∣ a` it is elliptical, not wrong.)
*Duplication:* desk `4 ∣ n ⟺ t` even (`n = 2t`); R1 branch `H2` has
`t ≡ 1 (mod 6)`, in particular `t` odd, so `t` even already forces
branch `H1`, `y ≡ 0 (mod 6)`. R1 also already has `y² + 1 ∣ x²+x+1`
for `t` even (`hsq1`). **No new content.**

**Filter 6∣m: ⇒ `6 ∣ a`.**
True. `R_6(a) = R_2(a)·R_3(a²) = (a+1)(a⁴+a²+1)`. If `a ≡ 2 (mod 3)`,
then `3 ∣ a+1` and `a⁴+a²+1 ≡ 1+1+1 ≡ 0 (mod 3)`, so
`9 ∣ R_6(a) ∣ R_3(b)`, impossible. So `a ≢ 2 (mod 3)`; filter 2∣m gives
`a ≢ 1 (mod 3)`; hence `a ≡ 0 (mod 3)`, and `a` even gives `6 ∣ a`.
(Jay's "with 2∣m also" is redundant: `6 ∣ m` already includes `2 ∣ m`.
Without evenness, `3 ∣ m` alone does not force this: `R_3(a) = R_3(b)`
with `a = b ≡ 2 (mod 3)` is a trivial equality, excluded in H2 by
`m` even / distinct lengths.)
*Duplication:* desk `6 ∣ n ⟺ 3 ∣ t`; R1 branch `H2` has every divisor of
`t` `≡ 1 (mod 6)`, so `3 ∤ t`, forcing branch `H1`, `y ≡ 0 (mod 6)`.
**No new content.** Clean form: in H2, `3 ∣ n ⇒ 6 ∣ y` (desk).

**Filter 9∣m: `a ≢ 1 (mod 3)`.**
True. `R_9(a) = R_3(a)·R_3(a³)`; if `a ≡ 1 (mod 3)` then
`3 ∣ R_3(a)` and `a³ ≡ 1 (mod 3)` so `3 ∣ R_3(a³)`, giving
`9 ∣ R_9(a) ∣ R_3(b)`, impossible.
*Strength:* **redundant in H2 twice over.** First, `m` even already
gives `a ≢ 1 (mod 3)` by filter 2∣m. Second, `m` even and `9 ∣ m`
gives `18 ∣ m`, hence `6 ∣ m`, hence the stronger `6 ∣ a` by filter
6∣m (desk: `9 ∣ n` forces branch `H1`). The filter is only genuinely
informative standalone for **odd** `m` (H1-shaped `R_m(a) = R_3(b)`,
`9 ∣ m ⇒ a ≢ 1 (mod 3)`), where no parity filter applies.

**"None closes `a ≡ 0 (mod 6)` alone"** (Jay; record: "none closes
x=0 mod 6"): correct if read as "none excludes the branch `a ≡ 0
(mod 6)` / closes the leaf" — filters 4∣m and 6∣m *force* `6 ∣ a`,
i.e. they close branch `H2` (`a ≡ 2 mod 18`) under those `m`
conditions, but branch `H1` remains open (near-miss `R_6(6) = 7·31·43`
shows the divisibility conditions are satisfiable). Ambiguous phrasing;
the leaf-closing reading is the true one.

## B.3 Mod-5 exclusions (`h2mod5.lean`): true, subsumed by B.1

Desk orientation `R_3(x) = R_n(y)`, `n` even. `R_3(x) mod 5 ∈ {1,3,2,3,1}`
for `x mod 5 = 0..4`, never `0`: true. (i) `y ≡ -1 (mod 5)`, `n` even:
`5 ∣ y+1 = R_2(y) ∣ R_n(y)`, so `5 ∣ R_3(x)`, contradiction: true.
(ii) `10 ∣ n`, `y ≡ 1 (mod 5)`: `R_n(y) ≡ n ≡ 0 (mod 5)`, so
`5 ∣ R_3(x)`, contradiction: true.
*Duplication:* both are instances of B.1(1) at `p = 3`: prime divisor
`5` of `R_3(x)` would need `5 = 3` or `5 ≡ 1 (mod 3)`, but
`5 ≡ 2 (mod 3)`. Any hypothesis forcing a prime `q ≡ 2 (mod 3)` to
divide `R_n(y)` is excluded the same way; mod 5 is the cheapest
instance, already implied by R1's equation + prime package, though not
stated as a leaf hypothesis. The file's API lemmas
(`repunit_mul_length`, `repunit_dvd_of_dvd`, `succ_dvd_repunit_three`:
`y+1 ∣ R_3(x)`, `repunit_three_dvd`: `3 ∣ n ⇒ R_3(y) ∣ R_3(x)`) are
correctly oriented and duplicate R1 `repunit_mul` / `hfac1` content.
`repunit_three_dvd` alone is not a filter: `R_3(y) ≡ 1 (mod 3)` in both
branches, no contradiction; only size `R_3(y) < R_3(x)` speaks.

## B.4 False / weak / duplicative: summary

False as stated: **nothing in Jay §3** under Jay orientation, `p` odd
prime, `q` prime, `D ≥ 1`. (The one false sentence found this round is
Outside §1.4's "exactly one coordinate", §A.4.) Invalid if transplanted:
all filter conclusions onto desk `x` (orientation table above).

Weak: `a ≢ 8 (mod 9)` (full strength `a mod 18 ∈ {0,6,12,2}`);
9∣m filter in H2 (full strength `6 ∣ a`); mod-5 (full strength: no
prime `≡ 2 (mod 3)` divides `R_n(y)`).

Duplicative of R1.H2.R1: prime package at `p=3` (equivalent
formulation); filter 2∣m (= `hy2` + `hy3` + leaf split); filter 4∣m
(= `t` even ⇒ branch `H1`, plus `hsq1`); filter 6∣m (= `3 ∣ t` ⇒
branch `H1`); mod-5 both parts (corollary of prime package);
`h2mod5.lean` divisor API. Genuinely general (not in R1): prime package
for odd prime `p ≠ 3`; 9∣m filter for odd `m`. Neither helps H2.

Recommendation: do not formalize B.2/B.3 as H2 progress. If a standalone
helper file is wanted for reuse, formalize B.1 general-`p` (order
argument in `ZMod q` is the friction; `p = 3` case is `decide` mod 9)
and the desk-orientation filter statements below — but label them
corollaries of R1, not exclusions.

## B.5 Lean-ready statements (desk orientation, to prevent transplant errors)

```lean
-- General prime-length divisor package (B.1); p = 3 case already in R1.H2.R1.
theorem prime_dvd_repunit_prime {p q y : ℕ} (hp : p.Prime) (hq : q.Prime)
    (h : q ∣ repunit y p) (hqp : q ≠ p) : q % p = 1

theorem not_sq_dvd_repunit_prime {p y : ℕ} (hp : p.Prime) (hodd : Odd p) :
    ¬ p ^ 2 ∣ repunit y p

theorem dvd_repunit_prime_mod {p D y : ℕ} (hp : p.Prime) (hodd : Odd p)
    (h : D ∣ repunit y p) : D % p = 1 ∨ D % (p ^ 2) = p

-- Jay filters, desk letters: R_3(x) = R_n(y). All corollaries of R1.H2.R1.
theorem h2_filter_two {x y n : ℕ} (h : repunit x 3 = repunit y n) (hn : 2 ∣ n) :
    Even y ∧ y % 18 ∈ ({0, 6, 12, 2} : Finset ℕ)   -- stronger than Jay's ≢ 8 (mod 9)

theorem h2_filter_four {x y n : ℕ} (h : repunit x 3 = repunit y n) (hn : 4 ∣ n) :
    6 ∣ y

theorem h2_filter_six {x y n : ℕ} (h : repunit x 3 = repunit y n) (hn : 6 ∣ n) :
    6 ∣ y

theorem h2_filter_nine {x y n : ℕ} (h : repunit x 3 = repunit y n) (hn : 9 ∣ n) :
    y % 3 ≠ 1   -- standalone (any n); if also Even n, h2_filter_six gives 6 ∣ y
```

Skeleton: `repunit_dvd_of_dvd` (in `h2mod5.lean`) gives
`R_d(y) ∣ R_3(x)` for `d ∣ n`; `R_2(y) = y+1`, `R_4(y) = (y+1)(y²+1)`,
`R_6(y) = (y+1)(y⁴+y²+1)`, `R_9(y) = R_3(y)R_3(y³)` by
`repunit_mul_length`; then B.1 at `p=3` (R1 `prime_dvd_x2x1` +
`not_nine_dvd` + `dvd_x2x1_mod_three`, or `decide` on `ZMod 9`) plus
`omega` on residues. Each filter is 10–25 lines given R1 lemmas — cheap,
but duplicative, hence the recommendation above.

---

## Final verdict

Gap-two even–even: **proved, complete, elementary** (§A.2–A.4), with
Outside's divisibility sentence corrected; odd–odd blocked exactly on
the LTE lemma stated in §A.6, not attempted. Jay H2 filters + prime
package: **all true, none new for H2** — equivalent to or weaker than
R1.H2.R1's existing mod-3/divisor package and leaf split, with the
orientation swap (Jay `x` = desk `y`) being the main trap. Formalize
gap-two descent if anything; do not burn checks on the filters.
