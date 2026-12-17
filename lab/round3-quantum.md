# Round 3 — Quantum (Dr. Sana Iqbal): pure-ℕ conditional finiteness, verified

Assignment C: verify Jay's integer-exponent abc design
(`jay-runge-and-nat-abc-upgrades.md` §2) against the Round 2 record.
Notation throughout is Jay's: `R_m(x) = R_n(y)`, `m > n ≥ 3`, `x ≥ 2`,
hence `x < y` (if `y ≤ x` then `R_n(y) ≤ R_n(x) < R_m(x)`), so `y ≥ 3`.
`R_d(b) = ∑ i ∈ Finset.range d, b^i`.

**Verdict: the design is correct.** The bridge from standard abc is a
one-ε specialization; Case 1 at `q = 20` and Case 2 at `q = 12` check
inequality by inequality, including Jay's constants. Two simplifications
found: (i) only the single instance `q = 20` is needed — it implies the
`q = 12` instance with the same `K`; (ii) the `g | 4` / `x mod 4` shortcut
is correct but *optional* — dropping the factor 2 it saves still closes
Case 2 at `q = 12`, with less radical API. Boundary pairs `(3,4)`, `(3,5)`
are **not** covered by either chain and must be imported as unconditional
inputs; with them, all length pairs assemble into one conditional
finiteness theorem. No Lean checks run (per assignment); Mathlib names
below are grep-verified in the TauCeti-pin Mathlib, not compiled.

---

## 1. The integer-exponent abc bridge

### 1.1 Definitions

Radical, to be defined locally (no `Nat.radical` in Mathlib; the
`primeFactors` API is the substrate):

```lean
def rad (n : ℕ) : ℕ := ∏ p ∈ n.primeFactors, p
```

`rad 1 = 1` (empty product), `rad n ≥ 1` for all `n`, `rad n ≤ n` for
`n ≥ 1`. (`rad 0 = 1` by this definition since `Nat.primeFactors 0 = ∅`;
never used — every lemma below carries a `1 ≤ n` hypothesis where needed.)

Standard abc, real form, stated exactly as the bridge consumes it:

```lean
def ABCReal : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, 0 < K ∧
    ∀ a b c : ℕ, 1 ≤ a → 1 ≤ b → a + b = c → Nat.Coprime a b →
      (c : ℝ) ≤ K * (rad (a * b * c) : ℝ) ^ (1 + ε)   -- rpow
```

Pure-ℕ form (Jay's, reconstructed):

```lean
def ABCInt : Prop :=
  ∀ q : ℕ, 1 ≤ q → ∃ K : ℕ, 1 ≤ K ∧
    ∀ a b c : ℕ, 1 ≤ a → 1 ≤ b → a + b = c → Nat.Coprime a b →
      c ^ q ≤ K ^ q * rad (a * b * c) ^ (q + 1)
```

### 1.2 Derivability: yes, ~10 lines, one ε

Given `q ≥ 1`, apply `ABCReal` at `ε = 1/q`, obtaining `K_ε > 0` real.
Choose a natural `K ≥ 1` with `K_ε ≤ K` (Archimedean,
`exists_nat_gt`). For any admissible triple, `rad (a*b*c) ≥ 1`, so

```
c ≤ K_ε · rad^{1+1/q} ≤ K · rad^{1+1/q}        (real rpow)
c^q ≤ K^q · (rad^{1+1/q})^q = K^q · rad^{q+1}
```

where `(r^{1+1/q})^q = r^{q+1}` for `r ≥ 1` is
`← Real.rpow_natCast`, `← Real.rpow_mul (hr : 0 ≤ r)`, and
`(1 + 1/q) * q = q + 1` by field_simp with `q ≠ 0`. Cast back with
`Nat.cast_le`. This is the **only** place `Real.rpow` enters the whole
design; if the conditional theorem takes `ABCInt` (or just its `q = 20`
instance, §4) as hypothesis, the file is rpow-free and the bridge is a
separate lemma.

### 1.3 K issues, variants, edge cases

- **Natural vs real K:** no loss. Rounding `K_ε` up to a natural only
  enlarges the RHS. `1 ≤ K` is included in the statement because the
  chains multiply strict inequalities by `K^q` and cancel `rad^q`;
  `K = 0` would make the hypothesis unsatisfiable anyway (`c ≥ 2`), but
  carrying `1 ≤ K` saves deriving it. If a source states abc with an
  unconstrained real `K` (no `0 < K`), the bridge still works: choose
  natural `K ≥ |K_ε|`, `K ≥ 1`, and `K_ε^q ≤ |K_ε|^q ≤ K^q`. Including
  `0 < K` in `ABCReal` is cleaner.
- **`K^q` vs `K` variant:** `∀ q ≥ 1, ∃ K, c^q ≤ K * rad^{q+1}` is
  equivalent as a hypothesis (absorb: `K ↦ K^q` one way; `K ↦ K+1` with
  `(K+1)^q ≥ K+1 > K` the other). But the constants in Jay's chains are
  written for the `K^q` form — do not mix. Recommendation: keep Jay's
  `K^q`, so `K` stays comparable to the real `K_ε`.
- **`q = 0` excluded:** corresponds to `ε = ∞`; the statement
  `1 ≤ rad` is true but not abc. `1 ≤ q` is load-bearing in the bridge
  (`ε = 1/q > 0`).
- **`b = 1` must be included.** Standard abc quantifies over positive
  `a, b` (i.e. `≥ 1`), and we need it: in Case 1 the middle term
  `b = (y - x)/g` can be `1`. A variant of abc stated only for
  `a, b, c > 1` would **not** suffice — the `b = 1` case
  (`c = a + 1`, `rad` possibly tiny on both sides) is genuinely part of
  abc's content, not elementary. State `1 ≤ a`, `1 ≤ b` explicitly.
  (`a = 1` does not occur in our triples but costs nothing.)
- **Coprimality form:** `Nat.Coprime a b` alone suffices; pairwise
  coprimality with `c = a + b` is automatic but never needed, because
  the radical bound used is `rad (a*b*c) ≤ rad a * rad b * rad c`
  (true with no coprimality; equality iff pairwise coprime). Likewise
  `gcd(a,b,c) = 1` would be equivalent (`gcd(a,b) ∣ c`), but
  `Nat.Coprime a b` is what the gcd-quotient construction produces.
- Strict (`<`) vs non-strict (`≤`) abc: irrelevant, `≤` is weaker and
  is all the chains consume.

### 1.4 Only q = 20 is needed

The `q = 20` instance implies the `q = 12` instance **with the same K**:
if `c^{20} ≤ K^{20} rad^{21}` and `rad ≥ 1`, then
`(c^{12})^{20} = (c^{20})^{12} ≤ K^{240} rad^{252} ≤ K^{240} rad^{260}
= (K^{12} rad^{13})^{20}`, so `c^{12} ≤ K^{12} rad^{13}` by
`lt_of_pow_lt_pow_left'` contraposition. (In general a larger `q`
instance implies every smaller one, same `K`.) So the conditional
theorem can assume the single hypothesis

```lean
∃ K : ℕ, 1 ≤ K ∧ ∀ a b c : ℕ, 1 ≤ a → 1 ≤ b → a + b = c →
  Nat.Coprime a b → c ^ 20 ≤ K ^ 20 * rad (a * b * c) ^ 21
```

which is exactly `ABCReal` at `ε = 1/20` after the bridge. Case 2 below
is written with this same `K` (Jay's `K` at `q = 12`; constants
unchanged).

---

## 2. Case 1 (n ≥ 4, m > n) at q = 20 — verified

### 2.1 The triple and the two key inequalities

From `(x-1) R_m(x) = x^m - 1`, `(y-1) R_n(y) = y^n - 1` and
`R_m(x) = R_n(y)`: `(y-1)x^m - (x-1)y^n = y - x`. Set

```
A = (x-1) y^n,   B = y - x,   C = (y-1) x^m,   A + B = C,
g = gcd A B,     a = A/g,     b = B/g,     c = C/g
```

(`g ∣ C` since `C = A + B`; `a + b = c`, all positive,
`Nat.Coprime a b` by `Nat.coprime_div_gcd_div_gcd`, `g > 0`.)
Note `g = gcd A B`, not the three-way gcd — same thing, less API.

Radical bound. Using `rad (a*b*c) ≤ rad a * rad b * rad c`,
`rad a ≤ rad A ≤ rad (x-1) * rad (y^n) = rad (x-1) * rad y ≤ (x-1) y`,
`rad b ≤ b = (y-x)/g` (**this factor carries the `/g`** — the point
that makes the bound work), `rad c ≤ rad C ≤ (y-1) x`:

```
g * rad (a*b*c) ≤ x (x-1) y (y-1) (y-x)  <  x^2 y^3,
```
since `x-1 < x`, `y-1 < y`, `y-x < y`, all factors positive. With
`g ≥ 1`: **`rad < x^2 y^3`** ✓ (Jay's bound; integer form `g * rad ≤ …`
avoids division).

Ratio bound. Claim **`rad * y^{n-3} < c * x`**. Multiply by `g`:
suffices `x(x-1)y(y-1)(y-x) y^{n-3} < (y-1) x^{m+1}`, i.e. after
cancelling `x (y-1) > 0`: `(x-1)(y-x) y^{n-2} < x^m`. But
`y - x < y` gives LHS `< (x-1) y^{n-1}`, and
`x^m = (x-1) R_n(y) + 1 > (x-1) y^{n-1}` since `R_n(y) > y^{n-1}`
(top term plus positive terms). ✓ This is Jay's `c·x > rad·y^{n-3}`,
with a clean all-ℕ proof. (Exponent bookkeeping: `n ≥ 4`, so
`y^{n-2} = y * y^{n-3}`; in Lean either case-split `n = n' + 4` or
rewrite via `Nat.sub_add_cancel`.)

Size bound. **`x^n < 2 y^{n-1}`**: `x^n ≤ x^{m-1}` (as `n ≤ m-1`)
`< R_m(x) = R_n(y) < 2 y^{n-1}`, the last from
`(y-1) R_n(y) = y^n - 1 < y^n ≤ 2(y-1) y^{n-1}` for `y ≥ 2`.
✓ (Jay's `x^n < 2y^{n-1}`; sharper than Round 2's `2^{1/n}` route and
the reason `ε = 1/20` now suffices where Round 2 used `1/40`.)

### 2.2 The chain

```
y^{20(n-3)} · rad^{20}  <  (c x)^{20} = c^{20} x^{20}
                        ≤  K^{20} rad^{21} x^{20}        (abc, q = 20)
y^{20(n-3)}             <  K^{20} rad x^{20}             (cancel rad^{20} > 0)
                        <  K^{20} x^{22} y^3             (rad < x^2 y^3, K ≥ 1)
```
✓ Jay's first display, exact. Raise to the `n`-th power and use
`x^{22n} = (x^n)^{22} < (2 y^{n-1})^{22} = 2^{22} y^{22n-22}`:
```
y^{20n(n-3)}  <  K^{20n} x^{22n} y^{3n}  <  2^{22} K^{20n} y^{25n-22}
y^{20n^2 - 85n + 22}  <  2^{22} K^{20n}                  (cancel y^{25n-22})
```
- **n = 4:** exponent `320 - 340 + 22 = 2`: **`y^2 < 2^{22} K^{80}`** ✓
  Jay's bound, exact. Hence `y < 2^{11} K^{40}`.
- **n ≥ 5:** rewrite the exponent as `20n^2 - 85n + 22 = n(20n - 85) + 22`
  (valid in ℕ since `20n - 85 ≥ 15 > 0`; in Lean, substitute `n = k + 5`
  or rewrite with `mul_tsub` under
  `85 ≤ 20n` — do not let nat subtraction truncate). Strip the `+22`
  **before** root extraction: `y^{22} ≥ 1`, so
  `(y^{20n-85})^n = y^{n(20n-85)} ≤ y^{n(20n-85)+22} < 2^{22} K^{20n}
  = (2^{22} K^{20})^n`, and `lt_of_pow_lt_pow_left'` (the ℕ "n-th root"
  step — no roots needed) gives
  **`y^{20n-85} < 2^{22} K^{20}`** ✓ Jay's bound, exact.
  Provenance of the two 22s — both come from the power `22 = q + 2`
  (the `x^{20}` from abc times the `x^2` in `rad < x^2 y^3`) applied to
  `x^n < 2 y^{n-1}`: `(2 y^{n-1})^{22} = 2^{22} y^{22n-22}`. The
  coefficient `2^{22}` is the `2` in that bound raised to the 22; the
  exponent `+22` is the `-( -22)` left after cancelling
  `y^{25n-22} = y^{3n} · y^{22n-22}` against `y^{20n(n-3)}`:
  `(20n^2 - 60n) - (25n - 22) = 20n^2 - 85n + 22`. Note the strip
  removes only the exponent `+22`; the coefficient `2^{22}` survives
  into the root base `2^{22} K^{20}` — they are not the same 22 and
  must not be cancelled against each other.
  Since `20n - 85 ≥ 15`, `y ≤ y^{15} ≤ y^{20n-85} < 2^{22} K^{20}`.
  Since `y ≥ 3`, `3^{20n-85} < 2^{22} K^{20}`; with
  `2^{20n-85} ≤ 3^{20n-85}` and `K^{20} < 2^{20K}` (`K < 2^K`),
  `20n - 85 < 22 + 20K`, i.e. **`n ≤ K + 5`** (also true at `n = 4`).

Unified crude bounds: `y < 2^{23} K^{40}` (both subcases, `K ≥ 1`),
`x < y`, `n ≤ K + 5`, and `m ≤ 2 y^{n-1}` (from
`m - 1 < 2^{m-1} ≤ x^{m-1} < R_m(x) = R_n(y) < 2 y^{n-1}`,
`Nat.lt_two_pow_self`). All coordinates bounded by explicit functions
of `K` alone. **Case 1 closes.** ∎

Threshold remark: general `q` in this chain leaves exponent
`q(n-1)(n-3) - 5n + 2` after cancellation; at `n = 4` that is `q - 18`,
so `q = 19` would also work (`y < 2^{21} K^{76}`) and `q = 18` fails
at `n = 4`. Jay's `q = 20` is one above sharp — convenient (`y^2`),
not forced.

---

## 3. Case 2 (n = 3, m ≥ 6) at q = 12 — verified, plus g | 4 audit

### 3.1 The triple

`R_m(x) = y^2 + y + 1`, `u = 2y + 1` (odd, `≥ 5`):
`4x^m = (x-1) u^2 + (3x + 1)` — check:
`(x-1)(4(y^2+y+1) - 3) + 3x + 1 = 4(x-1) R_m(x) + 4 = 4x^m`. ✓
Set `A = (x-1) u^2`, `B = 3x + 1`, `C = 4 x^m`, `A + B = C`,
`g = gcd A B`, `a = A/g`, `b = B/g`, `c = C/g` as before.

### 3.2 The g | 4 shortcut and x mod 4 split — correct, with a caveat

`gcd (3x+1) x = gcd 1 x = 1`, so `gcd g x = 1` (as `g ∣ B`).
Also `g ∣ A` and `g ∣ B` give `g ∣ A + B = 4 x^m`; coprime to `x^m`,
hence **`g ∣ 4`** ✓ (`Nat.Coprime.dvd_of_dvd_mul_right` shape).
Then:
- `x` even: `B = 3x+1` odd, `g ∣ 4`, `g ∣ B` ⟹ `g = 1` ✓
- `x ≡ 3 (mod 4)`: `x - 1` even ⟹ `2 ∣ A`; `B ≡ 2 (mod 4)` even,
  so `2 ∣ g`, and `g ∣ B` with `B ≡ 2 (mod 4)` excludes `g = 4` ⟹
  `g = 2` ✓
- `x ≡ 1 (mod 4)`: `4 ∣ x - 1` ⟹ `4 ∣ A`; `4 ∣ B = 3x+1`, so
  `4 ∣ g ∣ 4` ⟹ `g = 4` ✓

**Caveat:** this is not an identity in free `x, u` — e.g. `x = 3`,
`u = 5` gives `gcd (2·25, 10) = 10`. It uses the equation (via
`g ∣ 4x^m`). In Lean the split is three `omega`-friendly parity
arguments after `g ∣ 4`, but it is *not* needed:

### 3.3 Radical bound: Jay's form, and the cheaper form

Jay: `rad (a*b*c) ≤ x (x-1) (3x+1) u / g < 3 x^3 u`.
The `< 3x^3 u` part: `(x-1)(3x+1) = 3x^2 - 2x - 1 < 3x^2`, `g ≥ 1`. ✓
The main inequality needs the factor 2 from `rad c ≤ rad (4x^m) ≤ 2x`
to disappear, and that is exactly what the mod-4 split buys:
- `x` even, `g = 1`: `rad c = rad (2x) = rad x ≤ x` (2 already divides
  `x`); `rad a ≤ (x-1) u`, `rad b ≤ 3x + 1`. Product as claimed.
- `x ≡ 3 (4)`, `g = 2`: `a = (x-1)u^2/2` is odd, so
  `2 rad a ≤ rad ((x-1)u) ≤ (x-1) u` (prime factors of `a` sit inside
  those of `(x-1)u` with 2 removed); `rad b ≤ (3x+1)/2`,
  `rad c ≤ 2x`. Product as claimed.
- `x ≡ 1 (4)`, `g = 4`: `rad c ≤ rad (x^m) ≤ x` (as `c = x^m`);
  `rad b ≤ (3x+1)/4`, `rad a ≤ (x-1) u`. Product as claimed.

All three check. **But** the middle case needs a "remove prime 2 from
the product" subset argument, and the first needs `rad (2x) = rad x`
for even `x`. The cheaper bound needs neither `g ∣ 4` nor any split:
`rad a ≤ (x-1) u`, `rad b ≤ (3x+1)/g`, `rad c ≤ rad (4x^m) ≤ 2x`
(via `rad 4 = 2`, `rad (x^m) = rad x ≤ x`), giving

```
g * rad ≤ 2x (x-1) (3x+1) u,     rad < 6 x^3 u.
```

The chain below then runs with constants `4 → 8`, `3 → 6` and the
**same exponents** — `q = 12` still closes. Recommendation for Lean:
use the cheap bound, skip §3.2 entirely. Jay's sharper constants are
verified above for the record; the chain is verified in Jay's constants
first, then the relaxation noted.

### 3.4 Ratio bound and chain (Jay's constants)

Claim **`rad * u < 4 x^2 c`**. Multiply by `g`, use
`g * rad ≤ x(x-1)(3x+1) u` and `g c = 4 x^m`: suffices
`x(x-1)(3x+1) u^2 < 16 x^{m+2}`, i.e. `(x-1)(3x+1) u^2 < 16 x^{m+1}`.
But `(x-1) u^2 = 4x^m - (3x+1) < 4x^m`, so LHS
`< (3x+1) 4 x^m ≤ 16 x^{m+1}` since `3x + 1 ≤ 4x`. ✓
(Cheap bound: `rad * u < 8 x^2 c`, same proof.)

```
(rad u)^{12} < (4 x^2 c)^{12} = (4x^2)^{12} c^{12}
             ≤ (4x^2)^{12} K^{12} rad^{13}        (abc q = 12, §1.4)
u^{12}       < (4K)^{12} x^{24} rad                (cancel rad^{12})
             < 3 (4K)^{12} x^{27} u                (rad < 3x^3 u)
u^{11}       < 3 (4K)^{12} x^{27}                  (cancel u > 0)
```
✓ Jay's chain, exact. Lower bound **`u^2 > 3 x^{m-1}`**:
`(x-1) u^2 = 4x^m - (3x+1)` vs `(x-1) 3 x^{m-1} = 3x^m - 3x^{m-1}`;
difference `x^m + 3x^{m-1} - (3x+1) > 0` since `x^m ≥ 32x` for
`m ≥ 6`, `x ≥ 2` (Jay's `x^m ≥ 32x > 3x + 1`). Cancel `x - 1 > 0`. ✓
Square the `u^{11}` bound and combine:
```
3^{11} x^{11(m-1)} = (3x^{m-1})^{11} < (u^2)^{11} = u^{22}
                    < 9 (4K)^{24} x^{54}
3^{11} x^{11m - 65} < 9 (4K)^{24}                  (cancel x^{54})
```
✓ (Jay's missing display). `m ≥ 6` ⟹ `11m - 65 ≥ 1`, so
`x ≤ 3^{11} x^{11m-65} < 9 (4K)^{24}` and
`11m - 65 < 2^{11m-65} ≤ x^{11m-65} < 9 (4K)^{24}`, so
`m < 9 (4K)^{24}` (crude, `K ≥ 1`). And `y ≤ R_m(x) < 2 x^m` bounds
`y`. All coordinates bounded in terms of `K`. **Case 2 closes.** ∎

Threshold: general `q` leaves `x`-exponent `(m-1)(q-1) - (4q+6)`,
at `m = 6` equal to `q - 11`. So **`q = 12` is sharp** for this chain
(`q = 11` gives exponent 0 at `m = 6`, no bound on `x`) — unlike
Case 1. With cheap constants the final display becomes
`3^{11} x^{11m-65} < 36 (8K)^{24}`; same conclusion.

---

## 4. Assembly: all length pairs, precise conditional theorem

### 4.1 Coverage

Tuples `(x, y, m, n)`, `x, y ≥ 2`, `m, n ≥ 3`, `x ≠ y`,
`R_m(x) = R_n(y)`.

- **`m = n` impossible** given `x ≠ y`: `R_m` is strictly monotone in
  the base for `m ≥ 2` (termwise `≤`, strict at `i = m - 1 ≥ 1`).
  So `m ≠ n`; by symmetry (swap the two representations) assume
  `m > n`, whence `x < y` as at the top. In Lean: trichotomy on
  `m, n`, apply the ordered result in both orientations — no WLOG
  machinery needed.
- **`n ≥ 4`:** Case 1.
- **`n = 3, m ≥ 6`:** Case 2.
- **`n = 3, m = 5`:** Runge squeeze — only `(x, y) = (2, 5)`.
  Already proved (`chunk1.lean` `case35`, checked, axioms clean).
- **`n = 3, m = 4`:** no solutions. Already closed on main
  (desk H2 `no_four`, cube argument) — **but in desk notation**
  (`repunit x 3 = repunit y 4`); importing means swapping variable
  roles or reproving the ~48-line argument in Jay notation.

The boundary pairs are genuinely outside the abc chains: Case 2's
exponent `11m - 65` is negative at `m = 4, 5`, Case 1 needs `n ≥ 4`.
(abc surely implies their finiteness by other arguments, but *this*
design does not; the theorem below must carry `(3,4)`/`(3,5)` as
unconditional lemmas in the file, which fortunately already exist.)
No other pairs exist: `n ≥ 3`, `m > n` exhausts
`n ≥ 4` / `(3,4)` / `(3,5)` / `n = 3, m ≥ 6`. ✓

### 4.2 Precise Lean statement

Primary form — explicit coordinate bound (avoids `Set.Finite` API
friction in the main proof; `B` is a sum of the case bound terms,
e.g. `2^{23}K^{40} + (K+5) + 2(2^{23}K^{40})^{K+4} + 9(4K)^{24}
+ 2(9(4K)^{24})^{9(4K)^{24}} + 10`, each coordinate `<` its term `≤ B`):

```lean
theorem goormaghtigh_bounded_of_abc20
    (K : ℕ) (hK : 1 ≤ K)
    (habc : ∀ a b c : ℕ, 1 ≤ a → 1 ≤ b → a + b = c → Nat.Coprime a b →
      c ^ 20 ≤ K ^ 20 * rad (a * b * c) ^ 21) :
    ∃ B : ℕ, ∀ x y m n : ℕ, 2 ≤ x → 2 ≤ y → 3 ≤ m → 3 ≤ n → x ≠ y →
      repunit x m = repunit y n → x ≤ B ∧ y ≤ B ∧ m ≤ B ∧ n ≤ B
```

Corollaries (short, standard API):
```lean
theorem goormaghtigh_tuples_finite_of_abc20 ... :
    Set.Finite {p : ℕ × ℕ × ℕ × ℕ | 2 ≤ p.1 ∧ 2 ≤ p.2.1 ∧
      3 ≤ p.2.2.1 ∧ 3 ≤ p.2.2.2 ∧ p.1 ≠ p.2.1 ∧
      repunit p.1 p.2.2.1 = repunit p.2.1 p.2.2.2}
  -- subset of (Iic B) ×ˢ (Iic B) ×ˢ (Iic B) ×ˢ (Iic B)

theorem goormaghtigh_values_finite_of_abc20 ... :
    Set.Finite {N : ℕ | ∃ x y m n, 2 ≤ x ∧ 2 ≤ y ∧ 3 ≤ m ∧ 3 ≤ n ∧
      x ≠ y ∧ repunit x m = repunit y n ∧ N = repunit x m}
  -- image of the tuple set; matching this to upstream
  -- `IsGoormaghtighNumber` is glue work once its exact def is in hand
```

Plus the bridge lemma `ABCReal → ∃ K ≥ 1, (q = 20 instance)` (§1.2)
if the hypothesis is to be presented as standard abc. The hypothesis
must stay visibly attached in every statement — this is conditional
finiteness, not classification, and `K` is astronomically large for
any known/claimed abc, so no enumeration follows (Round 2 record).

---

## 5. What remains to formalize (dependency order)

1. **Radical API** (~6 lemmas, all from `Nat.primeFactors`):
   `rad_pos : 1 ≤ rad n`; `rad_le_self : 1 ≤ n → rad n ≤ n`
   (`Nat.prod_primeFactors_dvd` + `Nat.le_of_dvd`);
   `rad_le_of_dvd : d ∣ n → 1 ≤ n → rad d ≤ rad n`
   (`primeFactors` monotone via `Nat.mem_primeFactors`,
   `Finset.prod_le_prod_of_subset_of_one_le`);
   `rad_mul_le : rad (m*n) ≤ rad m * rad n`
   (`Nat.primeFactors_mul`, `Finset.prod_union_inter`, inter-prod `≥ 1`);
   `rad_pow : k ≠ 0 → rad (n^k) = rad n` (`Nat.primeFactors_pow`);
   `rad_four : rad 4 = 2`. Needed corollaries: `rad (a*b*c) ≤
   rad a * rad b * rad c`, `rad a ≤ (x-1)*y` etc. via `a ∣ A`.
   Names grep-verified in TauCeti-pin Mathlib; re-verify at submission
   pin (v4.33.1-era) — `primeFactors` API is old and stable, low risk.
2. **Triple construction** (shared by both cases): from `A + B = C`,
   `A, B > 0`, produce `g a b c`, `g ≥ 1`, `A = g*a`, `B = g*b`,
   `C = g*c`, `a + b = c`, `1 ≤ a`, `1 ≤ b`, `Nat.Coprime a b`
   (`Nat.coprime_div_gcd_div_gcd`). Stating it with `A = g * a` form
   (not `a = A / g`) makes every later cancellation division-free.
3. **Repunit basics:** `(b-1) * R_n(b) + 1 = b^n` (in `chunk1.lean`);
   `b^{n-1} < R_n(b)` and `R_n(b) < 2 b^{n-1}` for `b ≥ 2`, `n ≥ 1`
   (both from the closed form, §2.1); strict monotonicity in base
   (`m = n` exclusion) and the ordering facts `m > n → x < y`.
4. **Case 1 lemma** (`n ≥ 4`): §2 verbatim. Friction points:
   exponent identities with nat subtraction (`20*(n-3)`, `20n^2-85n+22`)
   — `omega`-proved exponent equalities + `pow_add`/`pow_mul` rewrites;
   cancellations via `Nat.lt_of_mul_lt_mul_left`; the root step via
   `lt_of_pow_lt_pow_left'`. No `nlinarith` heroics expected; each
   step is `mul_lt_mul`/`pow_lt_pow_left` shaped.
5. **Case 2 lemma** (`n = 3`, `m ≥ 6`): §3 with cheap constants
   (`rad < 6x^3 u`, `rad * u < 8x^2 c`, final
   `3^{11} x^{11m-65} < 36 (8K)^{24}`). Skip `g ∣ 4` / mod-4 split.
   Plus the `q = 20 → q = 12` derivation (§1.4).
6. **Boundary lemmas:** `(3,5)` done (`case35`); `(3,4)` — port desk
   `no_four` to Jay notation or apply with swapped variables,
   whichever the file layout prefers. **This is the one external
   dependency**; everything else is self-contained.
7. **Assembly** (§4.1 trichotomy + both orientations + bound `B`)
   and the two `Set.Finite` corollaries; upstream
   `IsGoormaghtighNumber` matching if/when its definition is pulled in.
8. **Bridge** (§1.2) only if presenting hypothesis as `ABCReal`;
   otherwise the `q = 20` hypothesis stands alone and the file has
   zero `Real.rpow`, zero `sorry` — Jay's pipeline item 3 as specified.

Estimated friction: items 1–3 routine; 4–5 are long but mechanical
exponent bookkeeping (the main risk is nat-subtraction rewriting, not
mathematics — every inequality above is verified); 6 is a port;
7–8 short. Nothing here needs the OpenAI abc formalization, Yuan, or
Runge beyond the already-proved `(3,5)` squeeze.

## 6. Honest status

- Mathematics: **complete and verified** for conditional finiteness
  modulo `(3,4)`/`(3,5)` inputs that already exist unconditionally.
- Lean: **not started** for Cases 1–2 (this report is design
  verification only, no checks run). `(3,5)` is checked; `(3,4)` is
  proved on main in desk notation.
- Value: a clean `abc (ε = 1/20) → Finite` reduction, pure-ℕ,
  hypothesis explicit. It does not classify, does not bound `K`, and
  must never be quoted without its hypothesis.
