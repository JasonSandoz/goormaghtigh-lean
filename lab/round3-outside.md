# Round 3 — Outside-the-Box: Yuan/He/Le gate for H1, Runge shortcuts

Dr. Tomás Ibarra. Notation: desk/Yuan notation throughout unless stated:
`R_3(x) = R_n(y)`, `x` = length-3 base, `y` = length-`n` base, `n` odd.
(Jay's Runge notation swaps `x,y`; §3 says so explicitly.)
No Lean checks run, per assignment. Algebra below hand-/symbolic-checked
(sympy expansion of the Pell transform and Runge coefficients, small-case
brute force of the Pell equation); nothing here is Lean-verified yet.

## 0. Headline

**The Pell half of Yuan/He is cheap — I found an elementary integer descent
that replaces He's continued fractions + Worley/Dujella entirely (§2). The
whole H1 gate is Le's lemma (§1.3): its statement is pinned down exactly,
its proof is not open-access, and nobody should budget "H1 closure" until
Le 2002 is in hand and audited.** Against the exact desk target
`R1.H1.R2.H2` (`y ≥ 3`, `y < x`, `y ∣ x(x+1)`, `n ≥ 5` odd; `y = 2` already
closed by Ramanujan–Nagell in `R1.H1.R2.H1`, per PI), Yuan/He fit perfectly:
both known solutions have `y = 2`, so on this leaf *every* solution is
"exceptional" in Le's sense, and Le + Pell congruence give a contradiction
with no case analysis on the known solutions at all (§2.3).

Recommended first Lean chunk (§4): the Pell descent lemma standalone
(~80–120 lines, pure ℤ induction), then the conditional theorem
"Le's lemma ⇒ R1.H1.R2.H2 has no solutions" with Le as a named hypothesis.
That isolates the one unknown ingredient exactly and is submittable-shaped
even before Le is sourced. Runge uniform (§3) is second priority: Jay's
popcount/minimal-`M` machinery can be deleted wholesale by a cruder scaling.

---

## 1. Yuan 2005 / He 2009 / Le: exact sourcing

### 1.1 Yuan 2005 — the theorem

P. Z. Yuan, "On the diophantine equation `(x³−1)/(x−1) = (yⁿ−1)/(y−1)`",
*J. Number Theory* **112** (2005), 20–25. DOI `10.1016/j.jnt.2004.12.002`,
MR 2131139. Paywalled; no open PDF found. Theorem (as quoted verbatim by
He 2009, Theorem 1, and corroborated by Wikipedia and Bennett–Gherga–Kreso
2020): for `x > y > 1`, `n > 3` odd, `R_3(x) = R_n(y)` has only
`(x,y,n) = (5,2,5)` and `(90,2,13)`.

Proof ingredients, per He 2009 p. 2: "In 2005, Yuan [26] used this result
[Le's exceptional-solution theorem] and properties of Pellian equations and
proved the following result." Bennett–Gherga–Kreso (Trans. AMS 373 (2020),
5707–5745, p. 5709) add only that Yuan's and He's techniques "depend
essentially upon the fact that `n = 3` (whereby `n − 1 = 2` and one can
appeal to specialized techniques from the theory of quadratic fields)".
So Yuan = Le + Pell, same skeleton as He; the record's phrase "Le's gcd
lemma" is a misnomer — Le's result is not a gcd computation, it is the
exceptional-solution statement in §1.3 whose *conclusion* is about a gcd.

### 1.2 He 2009 — free full text, complete proof skeleton

Bo He, "A remark on the Diophantine equation `(x³−1)/(x−1) = (yⁿ−1)/(y−1)`",
*Glasnik Matematički* **44**(1) (2009), 1–6. DOI `10.3336/gm.44.1.01`.
Free PDF via the journal page (URLs in §5). This is the version to
formalize from — 6 pages, self-contained modulo Le and two cited
continued-fraction lemmas (Worley; Dujella–Jadrijević), both of which §2
eliminates.

He's proof, stripped: `n = 2k+1`, rewrite as the Pell-type equation

```
(y−1)(2x+1)² − 4y·(yᵏ)² = −3y − 1.        (P)
```

(Check: `(2x+1)² = 4R_n(y) − 3`; multiply by `y−1`:
`4(yⁿ−1) − 3(y−1) = 4y·y^{n−1} − 3y − 1`, and `y^{n−1} = (yᵏ)²`.)
Set `X = 2x+1`, `Y = yᵏ`; `gcd(X,Y) = 1` since any common divisor divides
`3y+1` and `y`. Then `Y/X` approximates `α = √((y−1)/(4y))` with
`|α − Y/X| < σ/X²`, `σ = 1` for `y ≥ 4`, `σ = 2` for `y = 2,3`.
`α = [0; 2, overline{y−1, 4}]` has period 2, so Worley's theorem leaves
finitely many convergent patterns `(r, ±u)`; Dujella–Jadrijević's norm
formula filters them to `(1,±1)` (plus `(3,1),(1,−3)` for `y = 2,3`);
the convergent recurrence gives `q_{2t} ≡ (−1)ᵗ`, `q_{2t+1} ≡ 2(−1)ᵗ (mod 2y)`,
hence `x ≡ 0 or −1 (mod y)`, contradicting Le (§1.3).

On the desk leaf `y ≥ 3` the `y = 2` extra patterns vanish; `y = 3` still
needs `σ = 2` in He's route. The descent in §2 needs no `σ`, no
convergents, and no `y = 3` special case.

### 1.3 Le's lemma — the gate

Exact statement (He 2009, Lemma 4, attributed to Le [13]; "exceptional"
= a solution of `R_3(x) = R_n(y)`, `x > y > 1`, `n > 3`, other than
`(5,2,5)`, `(90,2,13)`):

> **Le:** If `(x,y,n)` is an exceptional solution, then `gcd(x,y) > 1`
> and `y ∤ x`.

Source: M. Le, "Exceptional solutions of the exponential Diophantine
equation `(x³−1)/(x−1) = (yⁿ−1)/(y−1)`", *J. Reine Angew. Math.* **543**
(2002), 187–192. **No open-access full text or abstract found** (searched
title, journal/pages, zbMATH phrasing). Related Le papers, for the audit
trail: *Trans. Amer. Math. Soc.* **351** (1999), 1063–1074 (no exceptional
solution with `ω(y) > 1`; He warns it "contains an error", corrected
version in Bugeaud–Shorey, *J. Reine Angew. Math.* **539** (2001), 55–74);
*Acta Math. Sinica* **45** (2002), 505–508 (Chinese; relative bounds
`x < 2^{(n²−4n+6)/2}`, `y < 2^{(n−3)/2}` per He). Also in He's intro:
Nesterenko–Shorey (1998) force exceptional odd-`n` solutions to have
`n ≥ 25` — consistent with Le being the deep input and Pell the finisher.

Formalizability assessment, honestly: **unknown until the 6 pages are
read.** Six pages in JRAM for this statement could be elementary
(primitive divisors / order arguments / LTE) or could lean on linear
forms in logarithms (Le's usual toolkit; the 1999 predecessor needed a
correction by Bugeaud–Shorey, which is a warning sign). I tried to
re-derive it elementarily and got only the easy shadows, all of which are
strictly weaker than Le and already implied by §2's congruence:
each prime `p ∣ y` satisfies `p ∣ x` or `p ∣ x+1` (from `x(x+1) = y·R_{n−1}(y)`);
if `gcd(x,y) = 1` then `y ∣ x+1` with `gcd((x+1)/y, y) = 1` exactly
(valuations: `R_{n−1}(y) ≡ 1 mod p`); if `y ∣ x` then `x ≡ y (mod y²)`.
Le says the two extreme configurations (`gcd = 1`, resp. `y ∣ x`) never
occur exceptionally — i.e. the prime divisors of `y` must genuinely split
between `x` and `x+1`, with `1 < gcd(x,y) < y`. No elementary proof found
in this round; do not assume one exists.

**Gate action:** obtain Le 2002 (library / interlibrary / author copy)
and audit ingredients before committing sprint time to H1 closure.
Everything else in Yuan/He is formalizable now (§2).

### 1.4 Fit against the exact desk target `R1.H1.R2.H2`

Target (per PI): `y ≥ 3`, `y < x`, `y ∣ x(x+1)`, `n ≥ 5` odd,
`R_3(x) = R_n(y)`, conclusion: no solutions (value is neither 31 nor 8191).
Fit is exact:

- `y ≥ 3` excludes both known solutions (`y = 2`), so Le applies to any
  putative solution with no exception handling. He's `y = 2` convergent
  patterns and the Ramanujan–Nagell leaf are irrelevant here.
- `y ∣ x(x+1)` is automatic (`x(x+1) = y·R_{n−1}(y)`) and is *strengthened*
  by §2 to `y ∣ x` or `y ∣ x+1`.
- `n ≥ 5` odd is exactly He's `n > 3` odd. `y < x` is automatic for
  `n ≥ 5` (`R_n(y) ≥ R_5(y) > R_3(y)`), harmless.
- Conclusion chain: §2 gives `y ∣ x` (contradicts Le's `y ∤ x`) or
  `y ∣ x+1` (gives `gcd(x,y) = 1`, contradicting Le's `gcd > 1`). ∎
  modulo Le.

So `R1.H1.R2.H2` = Le + ~120 lines of elementary Pell descent. There is
no other hidden ingredient in Yuan/He.

---

## 2. The Pell half, elementarily: integer descent (new, replaces He §2)

### 2.1 Lemma

> **Pell congruence lemma.** Let `y ≥ 2`, `X, Y` positive integers, `X` odd,
> with `(y−1)X² − 4yY² = −3y − 1`. Then `X ≡ 1 or X ≡ −1 (mod 2y)`.

This is exactly He's conclusion (`X = 2x+1` gives `y ∣ x` or `y ∣ x+1`),
proved with no continued fractions, no reals, no Mathlib Pell API
(which, note, exists in the TauCeti-pin Mathlib — `Mathlib/NumberTheory/Pell.lean`,
`Pell.IsFundamental` etc. — but not in the submission-pin Mathlib, and is
not needed: the fundamental unit here is explicit).

*Proof.* Strong induction on `Y`. Put `s = X − 2Y` (odd, since `X` is odd).
Substituting `X = 2Y + s` in the equation gives the key identity

```
4Y·(Y − (y−1)s) = (y−1)s² + 3y + 1.        (I)
```

- `s ≤ −1`: then `X ≤ 2Y − 1`, so
  `−3y−1 = (y−1)X² − 4yY² ≤ (y−1)(2Y−1)² − 4yY² = −4Y² − 4(y−1)Y + (y−1)`,
  i.e. `4Y² + 4(y−1)Y ≤ 4y`. With `Y ≥ 1`, `y ≥ 2` this forces `Y = 1`
  (`Y ≥ 2` gives LHS `≥ 8y+8`). Then `(y−1)X² = y−1`, so `X = 1 ≡ 1`.
- `s = 1`: (I) gives `Y(Y−y+1) = y`, i.e. `(Y−y)(Y+1) = 0`, so `Y = y`,
  `X = 2y+1 ≡ 1 (mod 2y)`.
- `s ≥ 3` (odd, `> 1`): descend by the inverse unit. Set
  `X₁ = (2y−1)X − 4yY = −X + 2ys` and `Y₁ = Y − (y−1)s`.
  Direct expansion (ring identity, sympy-verified):
  `(y−1)X₁² − 4yY₁² = (y−1)X² − 4yY² = −3y−1`.
  By (I), `4YY₁ = (y−1)s² + 3y + 1 > 0`, so `Y₁ > 0`; and
  `Y₁ = Y − (y−1)s < Y`. `X₁` is odd (odd `X`, even `2ys`), hence nonzero,
  so `(|X₁|, Y₁)` satisfies the hypotheses with smaller `Y`.
  Induction: `|X₁| ≡ ±1 (mod 2y)`. Since `X₁ ≡ −X (mod 2y)`,
  `X ≡ ±1 (mod 2y)`. ∎

Remarks. (i) The transform is multiplication by the inverse fundamental
unit `(2y−1) − 2√(y(y−1))` of `x² − y(y−1)z² = 1` in disguise
(`(2y−1)² − 4y(y−1) = 1`); the two terminal cases are the two seeds
`(X,Y) = (1,1)` (i.e. `x = 0`) and `(2y+1, y)` (i.e. `x = y`), matching
He's two convergent patterns. Extra orbits with `X` even exist
(e.g. `y = 5, (X,Y) = (4,2)`; `y = 21, (8,4)`) — the oddness hypothesis
is essential and is free (`X = 2x+1`). (ii) Brute-force check: all
solutions with `y < 500`, `Y < 500`, `s ≤ 1` are exactly the two seeds
plus even-`X` examples with `s = 0`. (iii) Lean shape: strong induction
on `Y`, `ℤ` arithmetic, `nlinarith`/`ring` for (I) and preservation,
`Int.ModEq` or `∃ k, X = 2yk ± 1` form to avoid mod API friction.
Estimate 80–120 lines. No `Real.sqrt`, no `GenContFract`, no Worley.

### 2.2 From the lemma to H1 congruence

`R_3(x) = R_n(y)`, `n = 2k+1 ≥ 5`: `(2x+1)² = 4R_n(y) − 3` (expand `R_3`);
multiply by `y−1` and use `(y−1)R_n(y) = yⁿ − 1` (in Lean:
`geom_sum_mul`-style identity over ℤ, no division):
`(y−1)(2x+1)² − 4y(yᵏ)² = −3y − 1`. Lemma with `X = 2x+1`, `Y = yᵏ`:
`2x+1 ≡ ±1 (mod 2y)`, i.e. `y ∣ x` or `y ∣ x+1`. ~30 lines on top of §2.1.

### 2.3 Conditional H1 closure

> **Theorem (conditional on Le).** No solutions with `y ≥ 3`, `n ≥ 5` odd.
> *Proof.* Any solution is exceptional (known ones have `y = 2`), so Le
> gives `gcd(x,y) > 1` and `y ∤ x`; §2.2 gives `y ∣ x` (contradiction) or
> `y ∣ x+1`, whence `gcd(x,y) = 1` (contradiction). ∎

This is a clean reduction leaf: statement of Le as hypothesis, everything
else proved. If Le's proof turns out formalizable, H1 closes; if not,
the leaf still records exactly what is missing, in the desk's own terms.

### 2.4 Alternative elementary routes to H1 — assessed

- **Runge uniform odd-`n`** (§3): bounds the small base `y ≲ 2^{n−1}` for
  each `n`; does not classify, does not give gcd information, and the
  bound grows with `n` exactly where solutions could hide. No overlap
  with Le; overlap with Pell is only the shared transform
  `(2x+1)² = 4R_n(y) − 3` (Runge: `n` fixed, `y` variable, polynomial
  squeeze; Pell: `y` fixed, `n` variable via `Y = yᵏ`). Complementary,
  neither implies the other.
- **Jay's abc Case 2**: conditional finiteness for `n ≥ 6` (here `m`),
  uniform in length but `K`-walled; does not touch Le's configuration.
  Runge + abc/Yuan do not overlap in content: Runge is unconditional
  per-length finiteness with explicit bound, abc is uniform finiteness
  modulo an unproved conjecture, Yuan is exact classification modulo Le.
  The only shared asset is the `(2x+1)²` transform and the (3,5)/(3,7)
  leaves (already done, close no desk leaf per PI).
- **Composite `n` factorisation**: `R_n(y) = R_d(y)·R_{n/d}(yᵈ)` with
  `gcd(R_d(y), R_{n/d}(yᵈ)) = gcd(R_d(y), n/d)` (elementary, Round 1
  Route 2(c)) — this is presumably what "Le gcd lemma" garbled. It
  restricts composite `n` (two almost-coprime factors whose product is
  `x²+x+1`, between consecutive squares) but does not close it, and says
  nothing for prime `n`. Auxiliary at best.
- **Prime-`n` divisor congruence**: prime divisors of `R_n(y)` are `n` or
  `≡ 1 mod n`; of `x²+x+1` are `3` or `≡ 1 mod 3`. Restriction only.
- **Ramanujan–Nagell**: already the `y = 2` leaf on the desk; irrelevant
  to `R1.H1.R2.H2` except as proof the split was chosen well.

Conclusion: no elementary route bypasses Le. H1 = Le or nothing.

---

## 3. Runge formalization shortcuts (Jay's uniform odd-`m`, integer-only)

Jay's notation here: length `m = 2k+1 ≥ 5`, small base `t` (his `x`),
`(2y+1)² = R(t) := 4·Σ_{i=0}^{2k} tⁱ − 3`, coefficients
`c_j = (2/4ʲ)·C(2j,j)`, minimal scaling `M_k = 2^{d(k−1)}` with popcount
denominators `d(j) = 2j−1−s₂(j)`. **All of that can be deleted:**

### 3.1 Crude scaling kills rationals and popcount

Take `M = 2^{2k−3}` (`k ≥ 2`) instead of Jay's minimal `M_k`
(`M = M_k · 2^{s₂(k−1)} ≤ k·M_k`, negligible loss). With
`A_j = C(2j,j)` (so `c_j = A_j/2^{2j−1}` for `j ≥ 1`, `c_0 = 2`):

- `Q_k(t) := M·Σ_{j<k} c_j t^{k−j}` has **integer coefficients in closed
  form**: `Q_k(t) = 4^{k−1}tᵏ + Σ_{j=1}^{k−1} A_j·4^{k−j−1}·t^{k−j}`.
  (Check `k=3`: `16t³ + 8t² + 6t`, and `P = Q + 5` is exactly the (3,7)
  squeeze polynomial from Round 1.)
- `M·c_k = A_k/4`, and `A_k` is even, so the fractional part
  `θ = {Mc_k} ∈ {0, 1/2}` — **no popcount, no Legendre, no `v₂`**.
  `P_k := Q_k + ⌊A_k/4⌋`, `1 − θ ≥ 1/2` always.
- Threshold: `t < 1 + M/(1−θ) ≤ 1 + 2M = 1 + 2^{2k−2}`, vs Jay's
  `1 + 2^{2k−1−s₂(k)}` — worse by a factor `≤ 2^{s₂(k)−1} ≤ k/2`.
  At `k = 6` (`m = 13`): `t ≤ 1024` instead of `512`. Finite-check cost
  doubles; still trivial compared to the convolution formalization.
  (Kernel `decide` over `t ≤ 1024` with values `~t¹²` is the real budget
  question, as Jay flagged; per-`t` square-test via `Nat.sqrt` witnesses
  or interval splitting will be needed — not assessed here, no Lean run.)

### 3.2 Coefficient analysis in integer form

Key identity, pure ℕ: `Σ_{j=0}^{r} A_j·A_{r−j} = 4ʳ` (`A_0 = 1`).
Verified symbolically `r ≤ 7`; it is `Σ c_jc_{r−j} = 4` cleared of
denominators. Consequences (sympy-verified `k = 2..9`, coefficient lists
in my scratch): `D := M²R(t) − Q_k(t)²` has vanishing coefficients in
degrees `k+1..2k`, degree-`k` coefficient `M·A_k`, and all lower
coefficients in `(0, 4M²)`. Hence `D' := M²R − P_k²` has all coefficients
`≥ 0` with degree-`k` coefficient `M·(A_k mod 4) ∈ {0, 2M}` and positive
degree-`k−1` coefficient when that vanishes — so `P_k² < M²R(t)` for all
`t ≥ 1`, coefficient-wise, no analysis. Upper: `(P_k+1)² − M²R` has
degree-`k` coefficient `2^{2k−1} − M(A_k mod 4) ∈ {2M, 4M}` and negative
lower coefficients bounded by `4M²` in absolute value, so it is positive
once `t > 2M` (geometric-sum bound). Net: for `t > 2^{2k−2}`,
`P_k(t)² < M²(2y+1)² < (P_k(t)+1)²`, contradiction. Same theorem as Jay's,
integer-only.

### 3.3 Lean routes for the convolution identity, ranked

1. **`Ring.add_choose_eq` (Chu–Vandermonde for binomial rings)** in
   Mathlib `RingTheory/Binomial.lean`: `Ring.choose (r+s) k =
   Σ_{ij ∈ antidiagonal k} Ring.choose r ij.1 * Ring.choose s ij.2`.
   With `r = s = −1/2` over ℚ and `Ring.choose (−1/2) j = (−1)ʲA_j/4ʲ`,
   this *is* the identity. Cost: proving the `choose (−1/2) j` closed form
   (induction via `Nat.succ_mul_centralBinom_succ`:
   `(j+1)A_{j+1} = 2(2j+1)A_j`, in `Data/Nat/Choose/Central.lean`;
   `Nat.centralBinom j = (2j).choose j` is `Nat.centralBinom_eq_two_mul_choose`).
   Rationals appear only inside this one lemma; statement stays ℕ.
2. **PowerSeries binomial series**: `PowerSeries.binomialSeries` +
   `binomial_add` (`RingTheory/PowerSeries/Binomial.lean`) gives
   `(Σ A_jXʲ)² = 1/(1−4X)`-type identity after the same closed-form
   identification. More API surface than (1), no benefit.
3. **Direct induction on `r`** using `(j+1)A_{j+1} = 2(2j+1)A_j` and
   symmetry (Zeilberger-style telescoping): avoids ℚ entirely but the
   telescoping certificate has to be found and the Finset manipulation
   is the fiddliest of the three. Not recommended first.

The remaining Runge formalization cost is not the identity but the
coefficient bookkeeping: `Q_k(t)` as a `Finset.sum`, squaring it,
reindexing by antidiagonal, and bounding coefficient sums — realistically
250–400 lines. Polynomial API (`Polynomial.coeff` of a defined `Q`) vs
raw sums evaluated at `t`: raw sums with explicit coefficient lemmas
probably win, since only evaluations and bounds are needed, never
polynomial algebra. Generating functions in Mathlib buy the identity
only; they do not buy the squeeze.

---

## 4. Better first Lean chunk? Yes: Pell descent, not Runge

Ranked, against the desk as it stands (`y=2` leaf closed, case35/37 close
nothing):

1. **Pell congruence lemma (§2.1) + conditional `R1.H1.R2.H2` (§2.3).**
   ~150 lines total, pure ℤ/ℕ, no new API, isolates Le as the single
   named hypothesis. Immediately useful whatever Le's proof contains;
   if Le is elementary, this is half of H1 already done. **Do this first.**
2. **Convolution identity** `Σ A_jA_{r−j} = 4ʳ` via `Ring.add_choose_eq`
   (§3.3.1). ~60–100 lines, standalone, unblocks Runge. Second.
3. **Uniform Runge squeeze** (§3.2). 250–400 lines on top of (2), yields
   per-length finiteness + `m ∈ {5,7,9,11,13}` completeness modulo finite
   checks. Real but lower desk value than (1): it closes no H1 leaf
   (bound grows with `n`), whereas (1) is literally half of the H1 proof.
4. **Le audit** (not Lean): obtain Le 2002 JRAM 543, 187–192. This gates
   whether H1 is a sprint or a research project. Parallel-track with (1).

Odds update: Pell half formalizes >90% (elementary induction, identities
verified). H1 closure odds remain entirely Le-conditional — I would not
quote the record's 25–40% until Le is read; if Le is elementary,
60–75%; if it uses linear forms in logarithms, <5% in-sprint.

---

## 5. Citations / URLs

- Yuan 2005: *J. Number Theory* 112, 20–25; DOI `10.1016/j.jnt.2004.12.002`;
  MR 2131139. Statement via He (below) and
  https://en.wikipedia.org/wiki/Goormaghtigh_conjecture
- He 2009: *Glasnik Matematički* 44(1), 1–6; DOI `10.3336/gm.44.1.01`;
  journal page https://web.math.pmf.unizg.hr/glasnik/vol_44/no1_01.html ;
  free full text https://web.math.pmf.unizg.hr/glasnik/EasyTracker.php?id=44101
  (Lemma 4 = Le; Theorem 1 = Yuan; Pell equation (P) and convergent
  argument pp. 3–4).
- Le 2002: *J. Reine Angew. Math.* 543, 187–192 (exceptional solutions;
  no open text found). Le 1999: *Trans. Amer. Math. Soc.* 351, 1063–1074.
  Le 2002b: *Acta Math. Sinica* 45, 505–508. Bibliographic corroboration:
  https://planetmath.org/goormaghtighconjecture and He's reference list.
- Bennett–Gherga–Kreso 2020, *Trans. AMS* 373, 5707–5745 (Yuan/He
  attribution, quadratic-fields remark p. 5709):
  https://www.math.ubc.ca/~bennett/BeGhKr-TAMS-2020.pdf
- Bennett–Garbuz–Marten 2020, *Publ. Math. Debrecen* 96 (small parameters;
  Le/Yuan in reference list):
  https://www.math.ubc.ca/~bennett/BeGaMa-PMD-2020.pdf
- Central binomial generating function / convolution identity background:
  https://en.wikipedia.org/wiki/Central_binomial_coefficient
- Mathlib names cited (TauCeti-pin tree, grep-verified; port-check against
  submission pin required): `Nat.centralBinom`,
  `Nat.centralBinom_eq_two_mul_choose`, `Nat.succ_mul_centralBinom_succ`
  (`Data/Nat/Choose/Central.lean`); `Ring.add_choose_eq`
  (`RingTheory/Binomial.lean`); `PowerSeries.binomialSeries`,
  `PowerSeries.binomial_add` (`RingTheory/PowerSeries/Binomial.lean`);
  `Pell.IsFundamental` (`NumberTheory/Pell.lean`, absent at submission pin,
  not needed).
