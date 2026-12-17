# Round 8 — Adversarial Skeptic: gap-two, Jay H2 filters, fencepost k≥3, Jacobi extensions

Priya Nair, Adversarial Skeptic. No Lean checks run, no files edited except this
report. Read: `research-record.md`, `jay-h3-fencepost-and-h2-filters.md`,
`lab/round7-outside.md`, `lab/round7-computational.md`, `lab/round7-skeptic.md`,
statements in `lab/tree/R1.H2.R1.lean`, `h2mod5.lean`, `fencepost.lean`.
Arithmetic spot-checks below were recomputed independently (exact integer /
rational arithmetic and Jacobi-symbol enumeration for the stated moduli);
finite checks are sanity evidence only, never proof of an infinite claim.

**Notation (desk, fixed for this report).** H2: `R_3(X) = R_{2t}(Y)`, `X` the
large length-3 base, `Y` the even small base, `N = X²+X+1`, `D = 4R_{2t}(Y)−3
= (2X+1)²`. Open leaves of `R1.H2.R1`: **A** (`H1`): `Y ≡ 0 (mod 6)`, `t ≥ 3`,
`X ≢ 1 (mod 3)`; **B** (`H2`): `Y ≡ 2 (mod 18)`, `Y ≥ 20`, `t ≡ 1 (mod 6)`,
every `d ∣ t` has `d ≡ 1 (mod 6)`, `X ≡ 1 (mod 3)`. Jay's filter file uses
the opposite letters: his `R_m(x) = R_3(y)` has `x = Y`, `y = X`, `m = 2t`.
Every verdict below is after that translation; §2 shows the translation is
load-bearing. `R_k(b) = 1 + b + … + b^{k−1}`.

## Verdicts up front

| Item | Math | Leaf value | Verdict |
|---|---|---|---|
| Gap-two even–even (odd bases, even lengths) | Sound after one invariant-wording repair (§1.2) | Density-zero slice of H3 even leaf; nothing in H2 | **KEEP** as standalone exclusion, deprioritised |
| Jay H2 divisibility filters | Every implication correct *in Jay's orientation*, two of them only as conditionals (§2) | **Zero narrowing of either open leaf** — conclusions already in A, antecedents false in B | **KILL** as leaf work |
| Fencepost `k = 3` / general `k` | Theorem true in literature (Runge condition), Jay's sketch is not a proof; zero-solutions form false at `n = 3` (§3) | Infinite family, closes no leaf; uniform-in-`d` small-`x` case unhandled | **KILL** as next chunk; keep only with exact fences designed first |
| Jacobi extensions | Derivation correct with edge cases §4.1; fixed-`k` cases cheap via existing `jacobi_transfer'` | Halves density in subclasses, provably cannot close H2 (§4.3) | **KEEP fixed-`k`** (257 first); **KILL general-`k` leaf quantification** |

Odds and dissent in §5.

---

## 1. Gap-two even–even

Claim (Outside §1.4): no `R_M(b) = R_N(a)` with `b = a+2`, `a ≥ 3` odd,
`M, N` even `≥ 2`. Write `a = 2t+1` (`t ≥ 1`), `U = b^{M/2}`, `V = a^{N/2}`.

### 1.1 Orientation and hidden assumptions

- **"Even–even" means even lengths, odd bases.** If an implementer reads it
  as even bases, the descent does not even start (`t = (a−1)/2 ∉ ℤ`,
  `gcd(a, a+2) = 2` breaks `a ∤ U`). Even bases are killed separately by
  mod 4 (`R_k(b) ≡ 1+b (mod 4)` for even `b`, length `≥ 2`; `b = a+2` flips
  the class). The two cases must not be merged into one lemma statement
  without the parity split.
- **Larger base has shorter length.** `b = a+2` forces `M < N` for any
  equality with `M, N ≥ 2`. In desk H3 notation (`x < y`, lengths `m > n`)
  the gap is `y = x+2` and the even–even case lives in leaf `H3.R1.H1`
  (odd bases, even lengths). Transcribing Outside's `U, V` with desk letters
  swapped flips the Pell equation's sign: the correct form is
  `tU² − (t+1)V² = −1` with `U` from the *larger* base. Check:
  `(U²−1)/(2t+2) = (V²−1)/(2t)` gives `t(U²−1) = (t+1)(V²−1)`, i.e.
  `tU² − (t+1)V² = −1`. ✓
- **Base/length floors are used**: `a ≥ 3` (odd, `≥ 2`) gives `t ≥ 1` and
  `a ∤ 1`; `M, N ≥ 2` even gives `M/2, N/2 ≥ 1`, hence `a ∣ V` and
  `U ≡ 2^{M/2} (mod a)`, so `a ∤ U` since `a` is odd. Length `0` or base
  `1` would break both. H3 lengths `≥ 4` satisfy this with room.

### 1.2 Descent: termination, positivity, divisibility — one wording failure

Descent `D(U,V) = ((2t+1)U − 2(t+1)V, (2t+1)V − 2tU)`, ascent `A` its inverse.
I re-derived every step:

- `D, A` preserve `tU² − (t+1)V² = −1` (determinant `(2t+1)² − 4t(t+1) = 1`). ✓
- `V > 1 ⇒ U > V`: else `tU² ≤ tV² < (t+1)V² − 1` using `V² > 1`. ✓
- `V' = (2t+1)V − 2tU` satisfies `0 < V' < V`: `V' < V ⟺ V < U`;
  `((2t+1)V)² − (2tU)² = V² + 4t > 0` after substituting
  `tU² = (t+1)V² − 1`, and `(2t+1)V + 2tU > 0`, so `V' > 0`. ✓
- `U' > 0`: with `Δ = 2(t+1)V − (2t+1)U`, the identity
  `Δ·(2(t+1)V + (2t+1)U) = 4(t+1) − U²` is correct (both sides reduce to
  `(4t²+4t+1 − (t+1)V²)/t` under the Pell relation — I checked this
  expansion; it is the step most likely to be mis-copied). `Δ ≥ 1` makes
  the left side `> 2(t+1)V ≥ 4(t+1)` (using `V ≥ 2`), exceeding the right
  side `< 4(t+1)`. `Δ = 0` forces `U = 2(t+1)j`, `V = (2t+1)j`
  (`gcd(2t+1, 2t+2) = 1`, `j > 0`), and Pell becomes `−(t+1)j² = −1`,
  impossible for `t ≥ 1`. ✓ This positivity step is exactly what
  jangojangojango's note omits (Round 7 Skeptic §3); Outside's repair is
  correct.
- Termination: strong induction on `V ∈ ℕ`, `1 ≤ V' < V`; base `V = 1`
  forces `tU² = t`, `U = 1`. ✓ No hidden well-foundedness issue; in Lean
  this is strong induction on `V` with `U', V'` kept in `ℕ` via the
  positivity facts (integer subtraction is the formalisation friction, not
  the mathematics).

**Exact failing step (wording, repairable).** Outside §1.4 writes: "exactly
one coordinate of every `(U_k, V_k)` is divisible by `y`" for
`(U_k, V_k) = A^k(1,1)`. That is false: `(U_0, V_0) = (1,1)` has *neither*
coordinate divisible by `a ≥ 3`, and since ascent acts as
`(U,V) ↦ (V, −U) (mod a)` (because `2t+2 ≡ 1`, `2t ≡ −1 (mod a)`), the
*number* of divisible coordinates is invariant — so no `(U_k, V_k)` ever
has exactly one. I verified the orbit residues for `t = 1, 2`: never `0`.
The contradiction is still valid and cleaner stated via descent: the
solution has exactly one coordinate divisible by `a` (`a ∣ V`, `a ∤ U`),
descent swaps coordinates mod `a` (`U' ≡ −V`, `V' ≡ U`), so every descent
iterate has exactly one, contradicting termination at `(1,1)`. Anyone
formalising from Outside's text must use the descent invariant, not the
ascent sentence. The theorem survives; the sentence does not.

### 1.3 Duplication and desk value

Not in any tree file (Round 7 Skeptic grep: no gap statement), not in
`fencepost.lean`/`h2mod5.lean`. The claimed prior Lean verification
(`GoormaghtighSquareGap.noGapTwoEvenEven`) has no source in the workspace —
do not cite it, do not claim novelty; gap-two is at best Lean-new,
literature-status-unverified. Value: excludes `y = x+2` in H3's even leaf
(density zero, closes/splits nothing), and **nothing in H2**: there gap-two
means `X = Y+2` with `Y` even and lengths `3` vs even — the trivial mod-4
case, not the descent. Reusable asset is the generic Pell-descent lemma.
Outside's estimate (~250 lines with mod-4/parity) is plausible; I would
budget 200–350.

**Verdict: KEEP the mathematics, KILL any claim it advances H2 or closes a
leaf.** Rank it below fixed-`k` Jacobi (§4) on leaf relevance, above it on
standalone cleanliness.

---

## 2. Jay's H2 divisibility filters

Jay's preamble (odd prime `p`): prime `q ≠ p` dividing `R_p(y)` has
`q ≡ 1 (mod p)`; `p ∣ R_p(y) ⇒ y ≡ 1 (mod p)` and `R_p(y) ≡ p (mod p²)`;
every divisor `D ∣ R_p(y)` has `D ≡ 1 (mod p)` or `D ≡ p (mod p²)`,
`p² ∤ D`. All correct, with the hypotheses actually used: `q ∤ y` is
automatic (`R_p(y) ≡ 1 (mod q)` if `q ∣ y`); `y ≢ 1 (mod q)` follows since
otherwise `R_p(y) ≡ p (mod q)` forces `q = p`; `p ∣ R_p(y)`, `y ≢ 1 (mod p)`
is impossible since `y^p ≡ y (mod p)`; the `mod p²` claim needs `p` odd
(`y = 1+kp`: `R_p(y) ≡ p + kp·p(p−1)/2 ≡ p (mod p²)`; for `p = 2`,
`R_2(3) = 4 ≢ 2 (mod 4)` — Jay states odd `p`, so fine). The divisor claim
needs prime factorisation plus `v_p ≤ 1`; for `p = 3`: `D ≡ 1 (mod 3)` or
`D ≡ 3 (mod 9)`. ✓

Now each filter, translated (`x_J = Y`, `y_J = X`, `m = 2t`):

- **`2 ∣ m`: `Y+1 ∣ R_3(X) ⇒ 2 ∣ Y`, `Y ≢ 1 (mod 3)`, `Y ≢ 8 (mod 9)`.**
  Correct: `R_3(X)` is odd so `Y+1` odd; `Y ≡ 1 (mod 3)` gives
  `Y+1 ≡ 2 (mod 3)`, neither allowed divisor class; `Y ≡ 8 (mod 9)` gives
  `9 ∣ R_3(X)`, impossible. But this is precisely what `R1.H2.R1` already
  derives pre-split (`y` even, `y ≢ 1 (mod 3)`, ll.756–770 of the file;
  `not_nine_dvd` l.151, `dvd_x2x1_mod_three` l.203), and `h2mod5.lean`
  already has `succ_dvd_repunit_three`. In leaf A, `Y ≡ 0 (mod 6)` implies
  all three conclusions (and `Y mod 9 ∈ {0,3,6}`); in leaf B,
  `Y ≡ 2 (mod 18)` implies all three (`Y mod 9 = 2`). **Narrows nothing.**
- **`4 ∣ m`: `Y²+1 ∣ R_4(Y) ∣ R_3(X)`, forcing `6 ∣ Y`.** Correct:
  `R_4(Y) = (1+Y)(1+Y²)`; `2 ∣ Y` from above; if `3 ∤ Y` then
  `Y²+1 ≡ 2 (mod 3)`, an impossible divisor class, so `3 ∣ Y`. Desk
  antecedent is `t` even. Leaf A already has `Y ≡ 0 (mod 6)` for all `t`
  and already carries `t` even `⇒ Y²+1 ∣ N` as a hypothesis
  (`repunit_mod_sq_add_one` l.358). Leaf B has `t ≡ 1 (mod 6)`, odd, so
  `4 ∤ m` and the filter is vacuous. **Narrows nothing.**
- **`6 ∣ m`: forces `6 ∣ Y`.** Correct *only as a case analysis*, and the
  file's phrasing must not be read as "`6 ∣ m` is impossible": `Y ≡ 1
  (mod 3)` is excluded by the `2 ∣ m` filter; `Y ≡ 2 (mod 3)` gives
  `3 ∣ Y+1` and `3 ∣ Y⁴+Y²+1`, hence `9 ∣ R_6(Y) = (1+Y)(1+Y⁴+Y²) ∣
  R_3(X)`, contradiction; so `Y ≡ 0 (mod 3)`, with `2 ∣ Y` giving `6 ∣ Y`.
  The `Y ≡ 0 (mod 3)` case genuinely evades the argument
  (`R_6(6) = 9331 ≡ 7 (mod 9)`), so any unconditional "`6 ∣ m` impossible"
  claim has a hole at exactly that case. Desk antecedent is `3 ∣ t`. Leaf
  A: conclusion already assumed. Leaf B: `t ≡ 1 (mod 6)` so `3 ∤ t`,
  vacuous. **Narrows nothing.**
- **`9 ∣ m`: excludes `Y ≡ 1 (mod 3)`.** Correct conditional:
  `R_9(Y) = R_3(Y)·R_3(Y³)`; `Y ≡ 1 (mod 3)` makes both factors divisible
  by `3` (indeed `R_3(Y) ≡ 3 (mod 9)`), so `9 ∣ R_3(X)`, contradiction.
  Desk antecedent is `9 ∣ t`. The conclusion `Y ≢ 1 (mod 3)` is already
  global pre-split and implied in both leaves. **Narrows nothing.**

**Orientation trap (the real risk).** Read in desk letters, these become
false or unproved claims about `X`: "`2 ∣ m ⇒ 2 ∣ X`" (the proof gives
`Y+1` odd, nothing about `X`); "`X ≢ 8 (mod 9)`" (`X ≡ 8 (mod 9)` gives
`R_3(X) ≡ 1 (mod 9)`, perfectly allowed, and `X ≡ 2 (mod 3)` is leaf A's
regime); "`9 ∣ m` excludes `X ≡ 1 (mod 3)`" (that is leaf B's defining
case, where in fact `9 ∤ t` — a fake closer manufactured by letter swap).
Any formalisation must state the filters in desk variables or not at all.

**Duplication:** `repunit_mul` (l.117) is the `d ∣ m` divisibility;
`three_dvd_iff` (l.144), `not_nine_dvd` (l.151), `prime_dvd_x2x1` (l.166),
`dvd_x2x1_mod_three` (l.203) are the `p = 3` package. There is no step in
Jay's list that is not a corollary of these plus the leaf hypotheses.

**Verdict: KILL as leaf work.** The implications are correct (two only as
conditionals) and would formalise at >90%, but the useful-partial value is
zero: every conclusion is already in leaf A, and every non-trivial
antecedent is false in leaf B. Do not spend checks here. At most, one
sentence in the record noting the filters were audited and found subsumed.

---

## 3. Fencepost `k = 3` / general `k`

Proved (`fencepost.lean`, statements read): `repunit y (d+1) ≠
repunit x (2d+1)` for `d ≥ 3`, `x, y ≥ 2` (`fencepost`), i.e.
`R_n(y) ≠ R_{2n−1}(x)`, `n ≥ 4`. Jay's bonus: pairs `(n, k(n−1)+1)`,
`k ≥ 2`, `n ≥ 3`, via `c_j = (−1)^j·C(−1/d, j)`, `d = n−1`, `p ∣ d`,
`e = v_p(d)`, numerator of `c_j` coprime to `p`,
`v_p(denom c_j) = ej + v_p(j!)` strictly increasing.

### 3.1 What is correct

`c_j = ∏_{i<j}(1+id) / (d^j · j!)`, so for `p ∣ d` the numerator is
`≡ 1 (mod p)`, coprime to `p`, and `v_p(c_j) = −(ej + v_p(j!))` exactly.
Strict increase in `j` holds iff `e ≥ 1`, i.e. iff `p ∣ d` is actually
chosen; the increment from `j−1` to `j` is `e + v_p(j) ≥ 1`. ✓ The family
is the Runge condition `gcd(kd, d) = d > 1`, so the *theorem* (effective
bound, and no solutions for `n ≥ 4`) is literature-true
(Bennett–Gherga–Krešo `gcd(m−1,n−1) > 1` case; `(4,10)`, `(5,13)` etc.
already closed in print). A Lean proof would be Lean-new, literature-known,
and would close no H3 leaf (leaves quantify over all lengths).

### 3.2 Exact failing steps in the sketch as a proof

1. **Zero-solutions form is false at `n = 3`.** `d = 2, k = 2`:
   `R_3(5) = R_5(2) = 31`; `d = 2, k = 6`: `R_3(90) = R_13(2) = 8191`.
   And `d = 1` has no prime `p ∣ d` at all and many solutions
   (`R_2(y) = R_{k+1}(x)`, `y = R_{k+1}(x) − 1`). So the claim must be
   `n ≥ 4` (as in the proved `k = 2` case) or "bound plus finite check";
   "`k ≥ 2, n ≥ 3`, zero solutions" is refuted by the two known solutions
   themselves. Runge gives finiteness/bounds, not vanishing.
2. **No expansion identity with controlled remainder.** The sketch never
   states what `Σ c_j x^{k−j}` approximates or with what error. In fact
   (series from `d·log(y/x^k) = log S_{kd}(x) − log S_d(y)`,
   `S_m(b) = Σ_{i≤m} b^{−i}`; verified numerically): the real root `y` of
   `R_{d+1}(y) = R_{kd+1}(x)` satisfies
   `y = Σ_{j≤k} c_j x^{k−j} − 1/d + O(1/x)`, e.g. `d = k = 3`:
   `y − (P_3(x) − 1/3) ≈ 0.144/x` at `x = 100, 1000`. The `−1/d` constant
   shift (from the `S_d(y)` factor) is missing from the sketch. It does
   not kill the valuation (`v_p(1/d) = −e > −(ke + v_p(k!))` for `k ≥ 2`),
   but it moves the fence centre, so fences built from `P_k` alone are on
   the wrong side by `~1/d` — inequality direction is not established.
   All `c_j > 0`, so truncations increase to `x^k(1−1/x)^{−1/d}`, while
   `y` sits *below* that by `~1/d`; "truncation = lower fence" is false
   without the correction term and a signed remainder bound.
3. **`p`-adic valuation ≠ archimedean distance.** `v_p(centre) =
   −(ke + v_p(k!))` (unique minimum among the terms, including `−1/d`)
   does not by itself lower-bound `|y − centre|` for integer `y`: the
   centre's denominator has primes other than `p` (from `j!` and `d`), and
   e.g. `1/3 + 1/2 = 5/6` is within `1/6 < 1/3` of an integer despite
   `v_3 = −1`. The sketch needs either the full denominator
   (`|y − centre| ≥ 1/denom`, crude bound `denom ≤ d^{k+1}k!`) or a
   genuinely `p`-adic remainder estimate from the equation. Neither is
   present. With the crude denominator, the archimedean error `O(1/x)`
   only wins for `x ≳ d^{k+1}k!·c_{k+1}` — for `k = 3`, `x` large
   compared to a power of `d`.
4. **Uniform-in-`d` small-`x` case is unhandled, and it is infinite.**
   For fixed `(n,k)` the threshold in (3) leaves a finite check. For
   `k = 3`, all `d ≥ 3` (the actual infinite family `R_{d+1}(y) ≠
   R_{3d+1}(x)`), `x ≤ O(d^3)` is infinitely many pairs, including `x = 2`
   (Mersenne vs `R_{d+1}(y)`, `y ≈ 8`), which no `decide` discharges
   uniformly. The proved `k = 2` fencepost avoids this by exact fences
   `x² + (x−1)/d < y < x² + x/d` valid for all `x ≥ 2, d ≥ 3` with width
   `1/d`. No analogous exact fence pair for `k = 3` is given, and the
   Laurent sketch does not produce one.
5. **Orientation in the proof (not the statement).** The equation is
   symmetric in the two (base, length) pairs, but the centre is
   `y ≈ x^k` with `y` the short-length base. Building fences around
   `x ≈ y^k` proves nothing. `fencepost.lean`'s statement order
   (`repunit y (d+1) ≠ repunit x (2d+1)`) must be preserved in any
   `k = 3` statement to keep the proof aligned.

**Verdict: KILL as the next Lean chunk and as a stated proof.** Keep only
if someone first designs exact uniform fences for `k = 3` on paper
(centre, signed remainder, small-`x` argument) — that design step is the
whole difficulty and is currently missing. Fixed-pair versions (e.g.
`(4,10)`) are literature-closed and leaf-irrelevant.

---

## 4. Jacobi extensions

Computational §3.1: for `k ≥ 3`, `k ∣ 2(t−1)`, `J(4Y+1 ∣ C_k) ≠ −1` where
`C_k = 4^{φ(k)}Φ_k(−1/4)`; new cases `t ≡ 1 (mod 4) ⇒ C_8 = 257`,
`t ≡ 1 (mod 8) ⇒ C_16 = 65537`, `t ≡ 1 (mod 5) ⇒ C_5 = 205, C_10 = 341`,
`t ≡ 1 (mod 7) ⇒ C_7 = 3277, C_14 = 5461`. Pure's "`l = 5` generalised
Jacobi, 80/205 classes" is the same `C_5 = 205` condition, not an
independent extension — do not count it twice.

### 4.1 Derivation audit

- `Φ_k(Y) ∣ R_k(Y) ∣ R_{2t−2}(Y)`: needs `k ∣ 2t−2` and `t > 1`
  (`t = 1` gives `R_0 = 0` and `k ∣ 0` for all `k`; excluded since
  `t ≥ 3` in both leaves). `R_{2t}(Y) − R_2(Y) = Y²R_{2t−2}(Y)`, so
  `D ≡ 4Y+1 (mod Φ_k(Y))`. ✓
- `J(4Y+1 ∣ Φ_k(Y)) ≠ −1`: needs `Φ_k(Y)` odd positive. `Y` even gives
  `Φ_k(Y) ≡ Φ_k(0) = 1 (mod 2)` for `k ≥ 2`; positivity for `Y ≥ 6` is
  clear for fixed `k` but is a lemma for general `k`. No coprimality
  needed: `J(D ∣ m) = J(2X+1 ∣ m)² ∈ {0,1}` for odd `m > 0`. ✓
- Reciprocity: sign is `+` because `4Y+1 ≡ 1 (mod 4)`. Textbook
  reciprocity wants coprime arguments; if `gcd(4Y+1, Φ_k(Y)) > 1` both
  symbols are `0`, so the equality survives, but a Lean proof must not
  cite a coprime-only form blindly. In fact `R1.H2.R1` already contains
  the exact engine: `jacobi_transfer'` (l.556) — `L ≡ 1 (mod 4)`, `m, c`
  odd, `k²m ≡ c (mod L)`, `L` a square mod `m` `⇒ J(L ∣ c) ≠ −1` — proved
  via `jacobiSym.quadratic_reciprocity_one_mod_four` with no coprimality
  gap. Fixed-`k` extensions are therefore: a `repunit_mod_phi`-style
  induction (like `repunit_mod_phi12`, l.600), the congruence
  `4^{φ(k)}Φ_k(Y) ≡ C_k (mod 4Y+1)` (integer identity:
  `Σ a_i4^{φ−i}(4Y)^i ≡ Σ a_i4^{φ−i}(−1)^i`), and `jacobi_transfer'`
  with square scaling `k² = 4^{φ(k)}` (i.e. scaling parameter
  `2^{φ(k)}`, coprime to `4Y+1`). For `k = 8`: `m = Y⁴+1`,
  `256(Y⁴+1) ≡ 257 (mod 4Y+1)`, `2t = 8s+2`. This is a copy of the
  `jacobi_241` proof shape. ✓ Cheap.
- `C_k` odd positive: odd is easy (`C_k ≡ (−1)^{φ(k)} (mod 2)`, lower
  terms carry a factor `4`); positive for general `k` needs
  `Φ_k(−1/4) > 0`, not a Mathlib one-liner. For fixed `k` it is
  `norm_num`. I recomputed `C_5 = 205`, `C_10 = 341`, `C_7 = 3277`,
  `C_8 = 257`, `C_14 = 5461`, `C_16 = 65537` exactly. ✓
- `C_k` a perfect square would give no cut (`J` never `−1`); none for
  `k ≤ 60` per Computational, unproved in general. Not a correctness
  issue, only a value issue for large `k`.

### 4.2 Branch mismatch and density claims

- Density `1 − φ(C_k)/(2C_k)` is the all-`Y` density (map
  `Y ↦ 4Y+1` is a bijection mod `C_k` since `C_k` odd; exactly half the
  units have `J = −1` when `C_k` is a non-square). It equals branch
  density only when `3 ∤ C_k`. When `3 ∣ C_k` (`k = 6`: `C_6 = 21`;
  `k = 18`: `C_18 = 4161`), branch B gets **nothing**: `Y ≡ 2 (mod 18)`
  gives `3 ∣ 4Y+1`, so `J(4Y+1 ∣ C_k) = 0 ≠ −1` automatically — I verified
  allowed density `1.0000` in branch B for `C = 21, 4161`, vs `0.5714`,
  `0.5328` in branch A. This is exactly why main extracts the factor `3`
  for `k = 6` to get the mod-7 condition. Any table quoting the
  `1 − φ/(2C)` formula inside a branch for `3 ∣ C_k` is wrong; the
  subclass densities in Computational §3.2 that I spot-checked
  (`t ≡ 1 (mod 4)`: `17 + 257` combined allowed density `0.2657` in both
  branches) recompute correctly.
- Subclasses do intersect both leaves (e.g. `t ≡ 1 (mod 4)` with leaf B
  at `t = 13`; `t ≡ 1 (mod 5)` at `t = 31`; `t ≡ 1 (mod 8)` at `t = 49`,
  whose divisors `1, 7, 49` are all `≡ 1 (mod 6)`), so `257`/`205`/`341`
  genuinely strengthen both leaf statements in those subclasses — unlike
  Jay's filters. But adding a hypothesis to a leaf is not free: the
  reduction `main` must discharge it, so the work lands in the submission
  file, not only in scratch.
- `t ≡ 0 (mod 6)` (leaf A) currently has no Jacobi condition from main;
  Computational's `k = 5, 10` at `t = 6` (density `0.3415`) is the first
  condition there. Real, but still density.

### 4.3 Thinning cannot close H2 — witness audit

Computational §4.3 is correct, with one scope caveat. Branch A: `Y ≡ 0
(mod M)`, `Y ≡ 0 (mod 6)` gives `D ≡ 1 (mod M)`, a square, for every
`t, M`; in particular `4Y+1 ≡ 1 (mod C_k)`, `J = 1`, so no finite set of
Jacobi/congruence conditions on `Y` excludes branch A. Branch B: CRT
witness with `Y ≡ 0 (mod M')` (`M = 3^eM'`, `3 ∤ M'`), `Y ≡ 2 (mod 18)`,
`Y mod 27` chosen by `t mod 18` so `D ≡ 9 (mod 27)` — I recomputed the
table: `t ≡ 1: D = 9,18,0` at `Y ≡ 2,11,20`; `t ≡ 7: 0,9,18`;
`t ≡ 13: 18,0,9 (mod 27)`. Then `D = 9u`, `u ≡ 1 (mod 3)`, and `u` is a
square mod `3^{e−2}` by Hensel (unit `≡ 1 (mod 3)`, derivative prime to
`3`); `e < 2` is `D ≡ 0 (mod 9)`. CRT compatibility holds since
`gcd(M', 54) ∈ {1,2}` and all residues are even. ✓ Caveat: the witness
satisfies congruence conditions on `Y` and "`D` is a square mod `M`"; it
does not satisfy the full leaf (cube split, `x(x+1) ≡ Y+Y² (mod Y³)`,
existence of `X`). So the correct statement is: *congruence/Jacobi
thinning alone* cannot close H2 — non-congruence input is essential. It
does not show the leaves are consistent.

Also note: for fixed `t` there are finitely many `k ∣ 2(t−1)`, so even
"all `k`" is a finite modulus set per `t` and the witness applies.
Letting `k` grow with `t` gives conditions with modulus `C_k` huge
relative to `Y`, but `J ≠ −1` for huge modulus is not a size
contradiction. No closure path here.

**Verdict: KEEP fixed-`k`** (`257` first — cheapest, both branches,
`t ≡ 1 (mod 4)`; then `205/341`), as leaf-strengthening hypotheses with
honest density framing. **KILL general-`k` quantification in a leaf**
(defining `C_k` via cyclotomic evaluation, positivity, square-`C_k`
degeneracy, statement bloat) — cost without closure.

---

## 5. Odds, with dissent

- Gap-two even–even formalises in one chunk: **85–90%**. Desk credit as a
  standalone exclusion: low; it closes/splits no leaf.
- Jay filters formalise: **>90%**; probability they narrow an open leaf:
  **0%** — proved subsumed/vacuous above, not an estimate. Dissent from
  any framing of them as "helpers for narrowing H2": in the current tree
  there is nothing left for them to narrow.
- Fencepost `k = 3` uniform in `d`, formalised this round from the
  current sketch: **15–30%** (missing fences + small-`x` are research
  steps, not elaboration). General `k`: **<10%**. Fixed pair `(4,10)`
  style: higher, but literature-closed and leaf-irrelevant.
- Fixed-`k` Jacobi `257`: **>90%** (copy of `jacobi_241` shape via
  `jacobi_transfer'`); `205/341`: **~85%** (`Φ_10` natural-subtraction
  friction). General-`k`: 40–60% as a scratch lemma, near-zero leaf value.
- H2 closure by congruence/Jacobi programme: **0%** by the §4.3 witness,
  not merely unlikely. Full solve / H2 / H3 closure odds unchanged
  (<1% / <0.5% / <0.5%); nothing in this queue moves them.

**Recommended order:** (1) `jacobi_257` (+ leaf hypothesis discharge) if
leaf-strengthening is wanted; (2) gap-two even–even as a clean standalone
chunk using the descent invariant; (3) fencepost `k = 3` only after exact
fences are designed on paper; (4) Jay filters: no checks, record as
audited-and-subsumed.
