# Round 7 — Proof Architect: H2/H3 exclusions, Lean chunk design

Status: design only, no Lean checked by me. Budget assumed: 8 whole-file
checks. Recommendation up front: **one cumulative scratch file**
`h2h3-1.lean` (pattern of runge2/abc2: copy prior chunk in full, append),
grown in three chunks — API (checks 1–2), H2 even-split + 3∣n (checks 3–5),
H3 gap-two (checks 6–8). Nothing below closes a leaf; every headline is an
honest fragment whose hypotheses are copied from a leaf so it can attach
later. Two candidate attacks are explicitly **rejected** with reasons
(§4): fixed n = 6 squeeze+decide, and single-modulus kills.

## 0. What already exists (read before writing anything)

- `chunk1.lean` (174 lines, checked): `repunit`, succ, succ', closed forms
  3/5/7, `sub_one_mul_repunit_add_one`, `repunit_add_length`,
  `repunit_two_mul` (R_{2k} = R_k·(b^k+1)), `no_square_between`, case35/37.
  It has **no** divisibility API beyond `repunit_two_mul`.
- `lab/tree/R1.H2.R1.lean` (927 lines) already proves, privately, most of
  the API H2 needs: `repunit_mul` (R_{dk}(b) = R_d(b)·R_{b^d}(k), line 117),
  `repunit_double`, `repunit_mod_of_one` (b ≡ 1 mod m ⇒ R_n(b) ≡ n, line
  130), `three_dvd_iff`, `not_nine_dvd`, `prime_dvd_x2x1` (p ∣ x²+x+1 ⇒
  p = 3 ∨ p % 3 = 1, line 166, via `ZMod.pow_card_sub_one_eq_one`, no
  orderOf), `dvd_x2x1_mod_three` (d ∣ x²+x+1, ¬3∣d ⇒ d % 3 = 1, via
  `Nat.recOnMul`), `cube_split`, Jacobi machinery. Its leaves H1/H2 carry
  all of this as hypotheses — do not reprove the mathematics, **port** it.
- `lab/tree/R1.H3.R1.lean` (231 lines) privately proves
  `repunit_strictMono_base`, `repunit_mono_digits`, `repunit_geom`,
  `repunit_coprime_base` ((R_n y).Coprime y), `add_one_dvd_repunit_even`,
  parity mods. Leaves H1 (even-even), H2 (x = 2 Mersenne), H3 (general
  odd) are all False-concluding, ordered 3 ≤ x < y, 4 ≤ n < m.
- `lab/tree/R1.H2.R2.lean`: H1 (n = 4) is already closed by
  `proofs-R1.H2.R2.H1.lean`; open leaf H2 is
  `∀ x y n, 4 ≤ y → Even y → y < x → 6 ≤ n → Even n → y ∣ x * (x + 1) →
  x ^ 2 + x + 1 = repunit y n → x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191`.
- `abc2.lean` has `repunit_pos_of_pos`, `repunit_mono_base`,
  `repunit_lt_base`, `length_le_of_repunit_eq` if monotonicity is needed.

Consequence: since the checker is one Mathlib-only file, gate lemmas cannot
be imported; they must be copied and rechecked in the scratch namespace.
That is cheap (they are already elaborated proofs; only the `repunit`
definition and namespace change) but it is not free — budget 1 check for it.

## 1. API gap analysis

### 1.1 Needed and missing from chunk1 (all elementary, none deep)

| Lemma | Needed for | Source / proof |
|---|---|---|
| `repunit_mul_length : repunit b (d * k) = repunit b d * repunit (b ^ d) k` | every d∣n argument | port H2.R1 `repunit_mul` (8 lines, induction on k via add_length) |
| `repunit_dvd_of_dvd_length : d ∣ n → repunit b d ∣ repunit b n` | 3∣n, 6∣n, (b+1)∣R_n | 3 lines from `repunit_mul_length` |
| `add_one_dvd_repunit_of_even : Even n → (b + 1) ∣ repunit b n` | H2 y%3≠1; H3 even-even | R_2(b) = b+1 divides R_n; or port H3.R1 induction |
| `repunit_mod_of_one : b % m = 1 % m → repunit b n % m = n % m` | quotient mod 3 in 3∣n chunk | port H2.R1 (7 lines) |
| `repunit_mod_succ : 1 ≤ b → repunit b n % (b + 1) = n % 2` | H3 even-even mod (x+1) | two-step induction or pairing; ~15 lines. (b = 0 is a counterexample, keep 1 ≤ b.) |
| `repunit_coprime_base : 1 ≤ n → (repunit b n).Coprime b` | coprime split | port H3.R1 (10 lines) |
| `gcd_repunit : 2 ≤ b → Nat.gcd (repunit b m) (repunit b n) = repunit b (Nat.gcd m n)` | future same-base reductions; sanity | **new**, ~20 lines via Mathlib `Nat.pow_sub_one_gcd_pow_sub_one` (below). Verified numerically b ≤ 11, m,n ≤ 12; 2 ≤ b is essential (b = 0,1 break the cancellation) |
| `prime_dvd_x2x1`, `dvd_x2x1_mod_three`, `not_nine_dvd`, `three_dvd_iff` | all H2 mod-3 work | port H2.R1 verbatim (~85 lines total) |
| `repunit_six : repunit b 6 = b^5+b^4+b^3+b^2+b+1` and factor form `(b^2+b+1)*(b^2-b+1)` | 3∣n chunk | closed form as in chunk1; factor by ring (ℕ subtraction: state as `repunit b 6 = (b^2+b+1)*(b^2+1-b)` or keep `b^2-b+1` with b ≥ 2 side facts for omega) |
| strict mono in base/digits | H3 size arguments | port H3.R1 (~25 lines) only if chunk 3 needs it; gap-two design below does not |

### 1.2 Mathlib names verified by grep (TauCeti pin, `.../mathlib/Mathlib/`)

Found, exact names:
- `geom_sum_mul` (`Algebra/Ring/GeomSum.lean:233`):
  `(∑ i ∈ range n, x ^ i) * (x - 1) = x ^ n - 1` (ring version);
  `geom_sum_mul_add` (:110), `geom_sum_succ` (:36), `geom_sum_eq`
  (`Algebra/Field/GeomSum.lean:43`, field version with division).
- `Odd.add_dvd_pow_add_pow` (`Algebra/Ring/GeomSum.lean:314`) and
  `Odd.nat_add_dvd_pow_add_pow` (:359): `x + y ∣ x ^ n + y ^ n` for Odd n.
  Useful alternative route to (b+1) ∣ R_n(b) via b^n − 1, but the
  d∣n route is shorter.
- `Nat.pow_sub_one_gcd_pow_sub_one` (`Data/Nat/GCD/Basic.lean:68`, simp):
  `gcd (a ^ b - 1) (a ^ c - 1) = a ^ gcd b c - 1`; and
  `Nat.pow_sub_one_dvd_pow_sub_one_iff` (:73). These make `gcd_repunit`
  a cancellation argument: (b−1)·gcd(R_m,R_n) = gcd(b^m−1, b^n−1)
  = b^{gcd}−1 = (b−1)·R_{gcd}, cancel b−1 > 0. `gcd_mul_left`
  (`Algebra/GCDMonoid/Basic.lean:500`) for the first step.
- `ZMod.natCast_eq_zero_iff` (`Data/ZMod/Basic.lean:518`):
  `(a : ZMod b) = 0 ↔ b ∣ a`.
- `ZMod.pow_card_sub_one_eq_one` (`FieldTheory/Finite/Basic.lean:580`):
  Fermat, `a ≠ 0 → a ^ (p - 1) = 1` in ZMod p. This is what the ported
  `prime_dvd_x2x1` uses; no orderOf needed.
- `orderOf_dvd_iff_pow_eq_one` (`GroupTheory/OrderOfElement.lean:274`),
  `pow_eq_one_iff_modEq` (:317), `orderOf_dvd_card` (:1179) — available
  if a future chunk wants the order-of-x-mod-p formulation (e.g. prime
  divisors of R_n(b) are ≡ 1 mod n or divide n), but nothing in this
  round needs it; the Fermat route is already written.
- `Nat.recOnMul` (`Data/Nat/Factorization/Induction.lean:77`) — used by
  ported `dvd_x2x1_mod_three`.
- `Nat.coprime_of_dvd'` (`Data/Nat/Prime/Basic.lean:125`) — the right
  tool for both coprime splits below.
- `Polynomial.cyclotomic_three` (`RingTheory/Polynomial/Cyclotomic/Basic.lean:379`):
  `cyclotomic 3 R = X ^ 2 + X + 1`. Exists but useless here: no Mathlib
  lemma connects cyclotomic values to prime divisors mod 3 in a form
  shorter than the ported direct proof.

Not found (grep over the whole Mathlib tree, case-insensitive):
- **Zsigmondy: absent.** `rg -i zsigmondy Mathlib/` returns zero files.
  Any primitive-prime-divisor attack on H3 would have to prove
  Zsigmondy (or the needed special case) from scratch — out of scope
  for 8 checks; do not design around it.
- **repunit: absent from Mathlib.** Local definition must stay, spelled
  exactly as upstream/gate (`∑ i ∈ Finset.range digits, base ^ i`).
- No Mathlib lemma of the form p ∣ x²+x+1 ⇒ p = 3 ∨ p ≡ 1 (mod 3);
  the H2.R1 port is the source.

## 2. Chunk design (tractability order)

### Chunk 1 — divisibility API (checks 1–2, ~300 lines cumulative)

File skeleton: chunk1 API subset (repunit, succ, succ', three, six,
sub_one_mul, add_length, two_mul; drop case35/37 to keep checks fast)
plus §1.1 table. Headlines to `#print axioms`:

```lean
theorem repunit_mul_length (b d k : ℕ) :
    repunit b (d * k) = repunit b d * repunit (b ^ d) k
theorem repunit_dvd_of_dvd_length {b d n : ℕ} (h : d ∣ n) :
    repunit b d ∣ repunit b n
theorem add_one_dvd_repunit_of_even {b n : ℕ} (hn : Even n) :
    (b + 1) ∣ repunit b n
theorem repunit_mod_of_one {b n m : ℕ} (hb : b % m = 1 % m) :
    repunit b n % m = n % m
theorem repunit_mod_succ {b n : ℕ} (hb : 1 ≤ b) :
    repunit b n % (b + 1) = n % 2
theorem repunit_coprime_base {b n : ℕ} (hn : 1 ≤ n) :
    (repunit b n).Coprime b
theorem gcd_repunit {b m n : ℕ} (hb : 2 ≤ b) :
    Nat.gcd (repunit b m) (repunit b n) = repunit b (Nat.gcd m n)
theorem prime_dvd_x2x1 (x p : ℕ) (hp : p.Prime) (h : p ∣ x ^ 2 + x + 1) :
    p = 3 ∨ p % 3 = 1
theorem dvd_x2x1_mod_three {x d : ℕ} (hd : d ∣ x ^ 2 + x + 1)
    (h3 : ¬ 3 ∣ d) : d % 3 = 1
theorem not_nine_dvd (x : ℕ) : ¬ 9 ∣ x ^ 2 + x + 1
```

Proof skeletons: ports as in §1.1. `gcd_repunit`: set c = b − 1;
`Nat.gcd_mul_left` gives c * gcd(R_m,R_n) = gcd(c*R_m, c*R_n);
`sub_one_mul_repunit_add_one` rewrites c*R_m + 1 = b^m, so c*R_m = b^m − 1
(omega with 1 ≤ b^m); then `Nat.pow_sub_one_gcd_pow_sub_one` and cancel
c > 0 via `Nat.mul_right_cancel`/`mul_left_cancel₀`. `repunit_mod_succ`:
induction n using two-step (`Nat.twoStepInduction` or cases on Even/Odd n
+ `repunit_dvd_of_dvd_length` for even, succ' for odd).
Risks: low. Port friction is namespace/`open` only. `gcd_repunit`
cancellation plumbing is the only new proof; fallback if it eats a check:
state `repunit b (Nat.gcd m n) ∣ Nat.gcd (repunit b m) (repunit b n)`
(one dvd_of_dvd each way + `Nat.dvd_gcd`), which is 5 lines and enough
for most uses. Estimate: 1 check to land, 1 repair.

### Chunk 2 — H2: coprime even split + 3∣n refinement (checks 3–5, +180 lines)

Mathematics (all elementary; the y % 3 ≠ 1 part reproves an H2.R1 fact but
in R1.H2.R2.H2 hypothesis shape, which is the point — it attaches there,
whereas H2.R1's version is buried under Jacobi hypotheses):

n = 2t, t ≥ 3: x²+x+1 = R_t(y)·(y^t+1) (`repunit_two_mul`), and the two
factors are coprime: a common prime p divides y^t−1 (via
(y−1)R_t(y) = y^t−1) and y^t+1, so p ∣ 2; but y even makes y^t+1 odd.
Each factor therefore satisfies the divisor dichotomy d % 3 = 1 ∨ 3 ∣ d,
and 9 ∤ x²+x+1 means 3 divides at most one factor, to the first power.
Also y+1 ∣ x²+x+1 with y+1 even-length factor forces y % 3 ≠ 1
(otherwise y+1 ≡ 2 mod 3, prime to 3, contradicting
`dvd_x2x1_mod_three`).

If moreover 3 ∣ n, then 6 ∣ n, R_6(y) ∣ x²+x+1, and
R_6(y) = (y²+y+1)(y²−y+1) with coprime factors (common divisor divides
(y+1)(y²−y+1) − (y−1)(y²+y+1) = 2, both factors odd since y even).
Exactly one of y²±y+1 is divisible by 3, and only when y ≡ 2 (mod 3)
(it is y²−y+1); when y ≡ 0 (mod 3) neither is. Writing n = 6k,
x²+x+1 = R_6(y)·R_k(y^6) and R_k(y^6) % 3 = k % 3 (since y^6 % 3 = 1
when 3 ∤ y, by `repunit_mod_of_one`). Hence if y ≡ 2 (mod 3) then
3 ∤ k — i.e. **v₃(n) = 1 exactly** — or 9 would divide x²+x+1.
(Verified numerically for even y ≤ 28; this is the new content beyond
H2.R1, which derives divisor-of-t constraints only in the y ≡ 2 branch
via a different route.)

```lean
theorem h2_even_split {x y n : ℕ} (hy : 4 ≤ y) (hye : Even y) (hyx : y < x)
    (hn : 6 ≤ n) (hne : Even n) (hdvd : y ∣ x * (x + 1))
    (heq : x ^ 2 + x + 1 = repunit y n) :
    ∃ t : ℕ, n = 2 * t ∧ 3 ≤ t ∧
      Nat.Coprime (repunit y t) (y ^ t + 1) ∧
      repunit y t ∣ x ^ 2 + x + 1 ∧ (y ^ t + 1) ∣ x ^ 2 + x + 1 ∧
      ((repunit y t) % 3 = 1 ∨ 3 ∣ repunit y t) ∧
      ((y ^ t + 1) % 3 = 1 ∨ 3 ∣ y ^ t + 1) ∧
      ¬ (3 ∣ repunit y t ∧ 3 ∣ y ^ t + 1) ∧ y % 3 ≠ 1

theorem h2_three_dvd {x y n : ℕ} (hy : 4 ≤ y) (hye : Even y) (hyx : y < x)
    (hn : 6 ≤ n) (hne : Even n) (hdvd : y ∣ x * (x + 1))
    (heq : x ^ 2 + x + 1 = repunit y n) (h3 : 3 ∣ n) :
    (y ^ 2 + y + 1) ∣ x ^ 2 + x + 1 ∧ (y ^ 2 - y + 1) ∣ x ^ 2 + x + 1 ∧
    Nat.Coprime (y ^ 2 + y + 1) (y ^ 2 - y + 1) ∧
    (y % 3 = 2 → ¬ 3 ∣ n / 6) ∧ (y % 3 = 0 ∨ y % 3 = 2)
```

Skeleton: obtain t from Even n; factor via `repunit_two_mul` (note
chunk1 states it as R_{2k} = R_k·(b^k+1) — matches). Coprime via
`Nat.coprime_of_dvd'` + p ∣ 2 argument (~25 lines; the ℕ-subtraction
step p ∣ y^t − 1 needs y^t ≥ 1 side fact for `Nat.dvd_sub`). Dichotomy:
by_cases 3 ∣ d, else `dvd_x2x1_mod_three`. Not-both: 3∣both ⇒ 9∣product
= x²+x+1, contra `not_nine_dvd` (needs the product identity rewritten
into heq). y % 3 ≠ 1: `add_one_dvd_repunit_of_even` + dichotomy on y+1.
`h2_three_dvd`: 6 ∣ n by omega from Even + 3∣n (`Nat.Coprime.mul_dvd_of_dvd_of_dvd`
or obtain k, n = 6k directly — cleaner: rcases both, omega to get k is
not automatic; use `Nat.dvd_of_mod_eq_zero` + interval on n % 6, or
`obtain ⟨k, hk⟩ : 6 ∣ n := by omega` — omega does prove dvd goals of
this shape). R_6 factor identity by closed form + ring; each factor
divides R_6 divides R_n. Coprime of y²±y+1 via `Nat.coprime_of_dvd'`,
p ∣ 2 via the Bezout combination done in ℤ or via p ∣ sum and p ∣ diff
with y ≥ 4 keeping ℕ subtraction honest; both factors odd (y even) kills
p = 2. v₃ statement: n = 6k, `repunit_mul_length y 6 k`,
`repunit_mod_of_one` with (y^6) % 3 = 1 (y % 3 = 2 ⇒ y^6 % 3 = 64 % 3,
via `Nat.pow_mod` + decide on the residue), 3 ∣ R_6(y) since
3 ∣ y²−y+1, so 3 ∣ k ⇒ 9 ∣ x²+x+1.
Risks: ℕ subtraction in y²−y+1 (mitigate: prove a helper
`y ^ 2 - y + 1 + y = y ^ 2 + 1` and feed omega/nlinarith; or state the
factor as `y ^ 2 + 1 - y` throughout — pick one form and never mix).
Mod-3 residue computations: use the H2.R1 idiom
(`ZMod.natCast_eq_zero_iff`, generalize, decide) rather than omega on %.
Estimate: 2 checks, 3rd as repair. Fallback if v₃ step stalls: drop the
`y % 3 = 2 → ¬ 3 ∣ n / 6` conjunct; the coprime split alone is the
attachable fragment.

### Chunk 3 — H3 gap-two factor equation (checks 6–8, +200 lines)

Mathematics: ordered H3 with m = n + 2 (in particular the even-even leaf
H1 with n ≥ 4 even, m ≥ 6 even). Then
R_n(y) − R_n(x) = x^n + x^{n+1} = x^n(x+1), and y − x divides the left
side: there is S with (y−x)·S = x^n(x+1), S % x = R_{n−1}(y) % x
(only the j = 0 terms survive mod x), and S > (n−1)x^{n−2} (the top
inner sum alone has n−1 terms each ≥ x^{n−2}, one strict). Hence
(n−1)(y−x) < x²(x+1). Honest assessment: the bound is weak (size alone
gives y ≲ x^{(n+1)/(n−1)}); the value is the exact equation plus the
mod-x description of S, which is the hook any future v_p/descent
argument needs (a prime dividing x and S divides R_{n−1}(y), which is
coprime to y). This does not close H1; it is the first exact structural
fact about the gap-two case in leaf shape. Verified numerically
x < y ≤ 15, 3 ≤ n ≤ 9.

```lean
theorem h3_gap_two_aux {x y n : ℕ} (hx : 2 ≤ x) (hxy : x < y) (hn : 3 ≤ n) :
    ∃ S : ℕ, repunit y n = repunit x n + (y - x) * S ∧
      S % x = repunit y (n - 1) % x ∧ (n - 1) * x ^ (n - 2) < S

theorem h3_gap_two {x y m n : ℕ} (hx : 3 ≤ x) (hxy : x < y)
    (hn : 4 ≤ n) (hm : m = n + 2) (hme : Even m) (hne : Even n)
    (hdx : (x + 1) ∣ repunit x m) (hdy : (y + 1) ∣ repunit y n)
    (heq : repunit x m = repunit y n) :
    ∃ S : ℕ, (y - x) * S = x ^ n * (x + 1) ∧
      S % x = repunit y (n - 1) % x ∧
      (n - 1) * (y - x) < x ^ 2 * (x + 1) ∧
      (x + 1) ∣ repunit y n ∧ (y + 1) ∣ repunit x m
```

Skeleton: aux by induction on n from 3 (`Nat.le_induction`). Base n = 3:
S = x + y + 1, closed forms, omega/ring. Step: R_{n+1}(y) = R_n(y) + y^n
(succ), and y^n = x^n + (y−x)·T with
T = ∑ i ∈ Finset.range n, y^(n−1−i)·x^i — this is `geom_sum₂_mul`
territory (`Algebra/Ring/GeomSum.lean:307`); in ℕ, prove the T identity
by induction on n separately (~20 lines) rather than casting the ring
lemma. T % x = y^(n−1) % x: split off i = 0 term, other terms divisible
by x (`Finset.sum_range_succ'` + `Nat.add_mod`/`Finset.sum_nat_mod`) —
this is the main friction point, ~30 lines. Bound: T > n·x^(n−1) by
`Finset.sum_lt_sum` (each term ≥ x^(n−1) since y > x, i = 0 term strict),
so S + T > n·x^(n−1) = ((n+1)−1)·x^((n+1)−2) regardless of S.
Headline: R_{n+2}(x) = R_n(x) + x^n(x+1) by two succ steps + ring;
combine with aux and heq; bound by cancelling x^(n−2) > 0
(`Nat.lt_of_mul_lt_mul_left` after rewriting x^n(x+1) =
x^(n−2)·(x²(x+1)) via pow_add with n = (n−2)+2). Divisibility transfers
are heq ▸.
Risks: the T % x sum manipulation; ℕ subtraction y − x (keep hxy in
scope, omega side goals). Fallback ladder, in order: drop `S % x`
conjunct (saves the friction, keeps equation + bound); drop bound
(keeps pure equation, ~1 check total). Estimate: 2 checks + 1 repair.

## 3. Statement-form advice (attaching to leaves later)

1. **Copy hypothesis lists verbatim, in leaf order, even unused ones**
   (`hdvd : y ∣ x * (x + 1)` in chunk 2, `hdx`/`hdy` in chunk 3).
   Unused hypotheses cost nothing now and make the fragment a drop-in
   `have` inside a future leaf proof. Core API lemmas (chunk 1) stay
   minimal-hypothesis; only headlines wear leaf shape.
2. **Conclusion shape**: fragments conclude a conjunction/existential of
   new facts, never False and never the 31 ∨ 8191 disjunction — we do
   not prove those. A future leaf proof consumes the conjunction and
   still owes the contradiction.
3. **Orientation**: R1.H2.R2.H2 has `x ^ 2 + x + 1 = repunit y n`
   (chunk 2 matches). R1.H2.R1 leaves instead conclude
   `repunit x 3 ≠ repunit y (2 * t)` with t, not n, and carry the
   mod-3 facts as hypotheses; if attaching there, add a t-form corollary
   (n := 2*t, `repunit_three` rewrite) rather than restating chunk 2.
   R1.H3.R1 leaves are ordered `3 ≤ x → x < y → 4 ≤ n → n < m → … →
   repunit x m = repunit y n → False`; chunk 3 keeps that order and
   inserts `m = n + 2` as an extra hypothesis after `4 ≤ n` (it implies
   n < m and 6 ≤ m, so a wrapper can discharge those leaf hypotheses).
   The geom/coprime/growth hypotheses of H3.R1.H3 are deliberately not
   copied — chunk 3 targets H1 (even-even); add them only in a wrapper
   if a general-branch version is ever needed.
4. **Names**: prefix headlines `h2_`/`h3_`, API lemmas `repunit_`/
   descriptive. One namespace for the cumulative file; `repunit`
   definition character-identical to chunk1/gate. No double-quote
   character anywhere in the file, comments included; no sorry,
   native_decide, or macros; `#print axioms` on every headline
   (expected subset of propext, Classical.choice, Quot.sound — the
   ported `prime_dvd_x2x1` uses Classical via by_contra, that is fine).
   No decide +kernel needed this round; all checks should be fast.
5. **Check discipline**: check after chunk 1 before writing chunk 2
   (ports are the foundation; a namespace slip there poisons everything
   downstream). Within the 8: 2 + 3 + 3 as allocated; if chunk 1 lands
   in 1, move the spare to chunk 3's T % x step, the likeliest stall.

## 4. Rejected attacks (do not spend checks)

- **Fixed n = 6 squeeze + decide (H2)**: x²+x+1 = R_6(y) has discriminant
  4R_6(y) − 3 of degree 5 in y — odd degree, so no polynomial square
  squeeze exists (contrast odd-length Runge, where the discriminant is
  even-degree). y is unbounded a priori, so decide has no finite range.
  Computed: no modulus < 200 kills n = 6 (parity-correct residue check,
  y even), likewise n = 8, 10, 12. This is a genus-2 hyperelliptic
  equation; elementary exclusion is not available. Chunk 2's 3∣n
  fragment is the correct elementary content at n = 6.
- **Single-modulus kills for fixed H3 pairs** (5,4), (6,4), (6,5),
  (7,4), (7,5), (8,6), (7,6), (9,6) and gap-two even-even n = 4,6,8,10:
  no killing modulus < 300 (computed; parity-correct for gap-two).
  Mod arguments must be structural (divisor dichotomy, order mod p),
  not residue exhaustion.
- **Zsigmondy / primitive prime divisors**: absent from Mathlib (§1.2);
  proving it is a multi-round project, not a chunk.
- **Reproving H2.R1's Jacobi constraints**: already proved upstream and
  present as leaf hypotheses; porting them into scratch buys nothing
  unless a leaf-shaped combination with chunk 2 is later identified.
