# Round 3 — Proof Architect (Dr. Helen Cho): Lean design for Runge + pure-ℕ abc + Yuan

Status: design + two draft files, **nothing Lean-checked in this round** (coordinator
sequences; budget 8 checks total, main agent running the m=13 benchmark).
Drafts: `~/workspace/goormaghtigh/runge1.lean` (271 lines),
`~/workspace/goormaghtigh/abc-nat1.lean` (178 lines). Both: no sorry, no
double-quote characters (grep-verified, including comments). Mathlib search was in
the TauCeti pin (`~/workspace/que-audit/repos/TauCeti/.lake/packages/mathlib`,
v4.37.0-rc1-era); submission pin is v4.33.1-era, name drift is a budgeted risk.

## 0. Reconstruction of Jay's Runge scaling (missing displays filled)

`c_j = 2·C(2j,j)/4^j`, so `Σ_j c_j t^j = 2(1−t)^(−1/2)` and
`Σ_{j=0}^r c_j c_{r−j} = 4`, equivalently `Σ_j C(2j,j)C(2r−2j,r−j) = 4^r`.
`v_2(C(2j,j)) = s_2(j)` (popcount), so `v_2(c_j) = 1 + s_2(j) − 2j` and the
missing denominator exponent is **`d(j) = 2j − 1 − s_2(j)`** (also correct at
j=0: d=−1, c_0=2). `d(j+1) − d(j) = 1 + v_2(j+1) ≥ 1`, so `d` is strictly
increasing. `M_k = 2^{d(k−1)} = 2^{2k−3−s_2(k−1)}`,
`Q_k(x) = M_k·Σ_{j≤k} c_j x^{k−j}`, `P_k = Q_k − θ_k` with
`θ_k = {M_k c_k}`; the terms j<k are integers since `d(j) ≤ d(k−1)`.
`v_2(M_k c_k) = d(k−1) + 1 + s_2(k) − 2k = −1 − v_2(k)`, so `M_k c_k` has
denominator exactly `2^{1+v_2(k)}`, giving `θ_k, 1−θ_k ≥ 2^{−(1+v_2(k))}`.

Coefficients of `D := M_k²R(x) − Q_k(x)²`, `R(x) = 4Σ_{i≤2k}x^i − 3`:
x^i for k≤i≤2k is 0 (full convolution = 4); x^i for 1≤i<k is
`M_k²(4 − truncated convolution) ∈ (0, 4M_k²)` (truncation omits positive
terms, e.g. the j=0 term); x^0 is `M_k²(1 − c_k²) > 0` since c_k ≤ 3/4 for
k≥2 (c decreasing, ratio (2j+1)/(2j+2)). Hence `D > 0` for x≥1, i.e.
`P_k² < Q_k² < M_k²(2y+1)²`. Upper: `(P_k+1)² − M_k²R = 2(1−θ_k)Q_k +
(1−θ_k)² − D`, and `D < 4M_k²·Σ_{i<k}x^i < 4M_k²x^k/(x−1)` while
`Q_k ≥ 2M_kx^k`; so `x − 1 ≥ M_k/(1−θ_k)` suffices, i.e.
`x ≥ 1 + M_k/(1−θ_k)`, and then `M_k²(2y+1)² < (P_k+1)²`. Ceiling:
`1 + M_k/(1−θ_k) ≤ 1 + 2^{2k−1−s_2(k)}`. Table re-verified numerically
(k=2..6: M=1,4,8,64,128; θ=3/4,1/2,3/8,1/2,3/4; x≤4,8,13,128,512).
All of Jay's displays reconstruct consistently; no failing step found.

## 1. Mathlib search results (TauCeti pin, grep-verified)

- **Central binomial convolution: NOT in Mathlib.** No lemma
  `Σ C(2j,j)C(2r−2j,r−j) = 4^r` anywhere. What exists:
  `Nat.centralBinom` + API in `Mathlib/Data/Nat/Choose/Central.lean`
  (`centralBinom_eq_two_mul_choose`, `succ_mul_centralBinom_succ`:
  (n+1)·C_{n+1} = 2(2n+1)·C_n, `centralBinom_lt_four_pow`,
  `two_dvd_centralBinom_of_one_le`, `succ_dvd_centralBinom`);
  Vandermonde `Nat.add_choose_eq` and `Nat.sum_range_choose_sq`
  (`Choose/Vandermonde.lean`); `Nat.sum_range_choose`,
  `sum_antidiagonal_choose_succ_mul` (`Choose/Sum.lean`);
  Legendre/Kummer `Nat.factorization_choose`, `factorization_factorial`,
  `sub_one_mul_factorization_factorial` (digit-sum form)
  (`Choose/Factorization.lean`) — this is the popcount-adjacent API if the
  v_2 route is ever needed; no `popcount` name, digit sums via
  `Nat.digits`.
- **Generating functions: the identity is one Chu–Vandermonde away.**
  `Ring.choose` (generalized binomial, `Mathlib/RingTheory/Binomial.lean`)
  has `Ring.add_choose_eq` (Chu–Vandermonde for binomial rings),
  `Ring.choose_neg`, `Ring.choose_natCast`,
  `Ring.descPochhammer_eq_factorial_smul_choose`, `Ring.choose_eq_smul`.
  `PowerSeries.binomialSeries` + `binomialSeries_add`
  (`RingTheory/PowerSeries/Binomial.lean`) exist but are unnecessary:
  `Ring.add_choose_eq` at r=s=−1/2 over ℚ *is* the convolution identity,
  once `Ring.choose (−1/2) j = (−1)^j C(2j,j)/4^j` is proved by induction
  from the recurrence `(j+1)·choose r (j+1) = (r−j)·choose r j`
  (descending Pochhammer) and `succ_mul_centralBinom_succ`.
  Catalan series (`PowerSeries/Catalan.lean`) gives catalan convolution,
  not central-binomial; not useful here.
- **Square testing:** `Nat.sqrt` API in `Mathlib/Data/Nat/Sqrt.lean`:
  `Nat.sqrt_le'`, `Nat.lt_succ_sqrt'`, `Nat.le_sqrt'`, `Nat.eq_sqrt'`,
  `Nat.exists_mul_self'` (`(∃ n, n^2 = x) ↔ sqrt x ^ 2 = x`),
  `Nat.sqrt_eq'`. No `decide`-oriented perfect-square predicate; the
  predicate `Nat.sqrt N ^ 2 ≠ N` is the right decidable form.
- **Radical:** no `rad` for ℕ in Mathlib. `Nat.primeFactors`
  (`Mathlib/Data/Nat/PrimeFin.lean`): `mem_primeFactors`,
  `primeFactors_mul`, `primeFactors_pow`, `primeFactors_mono`,
  `Coprime.disjoint_primeFactors`, `Prime.primeFactors`;
  `Nat.prod_primeFactors_dvd` and the identity
  `Nat.prod_primeFactors_gcd_mul_prod_primeFactors_mul`
  (`Data/Nat/Factorization/Basic.lean`) — the latter gives
  `rad (a*b) ≤ rad a * rad b` with no coprimality hypothesis, for free.
  `Nat.prod_primeFactors_of_squarefree` also available.

## 2. Runge formalization design

### 2.1 Scaling decision: uniform integer scaling for the general theorem

Jay's `M_k` scaling is sharper (threshold `x ≤ 2^{2k−1−s_2(k)}`) but costs:
popcount/digit-sum API, `v_2` of `c_j`, floor/θ_k, and the
`1−θ_k ≥ 2^{−(1+v_2(k))}` bound. The uniform scaling
**`L_k = 2^{2k−1}`, `Q_k(x) = Σ_{j≤k} 2^{2(k−j)}·C(2j,j)·x^{k−j}`**
(= `L_k·Σ c_j x^{k−j}`, all coefficients manifestly integers, no floor, no
θ, no popcount) gives threshold `x > L_k = 2^{2k−1}` by the same coefficient
argument: D-coefficients e_i ∈ (0, 4L_k²] for i<k (e_0 = L_k² − C(2k,k)² ∈
(0,L_k²) needs `2·C(2k,k) < 4^k` for k≥2, easy induction from
`succ_mul_centralBinom_succ`), `D < 4L_k²x^k/(x−1)`, `2Q_k + 1 > 4L_kx^k`,
so `x − 1 ≥ L_k` suffices. The loss vs Jay is a factor `2^{s_2(k)}` in the
bound — irrelevant for effective finiteness, and for k≤6 the explicit
polynomials recover near-Jay thresholds anyway (exact first x with
D < 2Q+1: k=2..6 → 5, 19, 64, 232, 859; Jay: 5, 9, 14, 129, 513).
**Recommendation: general theorem in uniform scaling; k=4,5,6 completeness
by explicit P_k (Jay scaling) or explicit Q_k, whichever the m=13 benchmark
favours.** Note chunk1's case37 polynomial `16x^3+8x^2+6x+5` is exactly
Jay's P_3 = Q_3/4 in uniform scaling.

### 2.2 Identity route vs recursive long-division route (Jay update 2)

Recursive route: define a_j (j<k) by zeroing the x^{2k−j} coefficient,
`a_0 = 2M_k`, `a_j = (4M_k² − Σ_{i=1}^{j−1} a_i a_{j−i})/(4M_k)`, prove
integrality via `v_2(a_j) ≥ d(k−1) − d(j)` by strong induction. Honest
assessment: **this does not avoid the hard part, it relocates it.**
(i) Integrality needs v_2 of the numerator ≥ 2 + d(k−1); the terms
`a_i a_{j−i}` have v_2 ≥ 2d(k−1) − d(i) − d(j−i), and closing the estimate
needs the exact formula `d(j) = 2j−1−s_2(j)` plus a digit-sum inequality —
i.e. the popcount API the uniform scaling avoids entirely.
(ii) The squeeze needs lower coefficients e_i ∈ (0, 4M_k²): e_i > 0 needs
the truncated convolution `< 4M_k²`, which is exactly the content of the
full convolution identity (truncated < full = 4M_k²) or an identification
`a_j = M_k c_j` — either way the identity re-enters. Positivity of a_j
alone gives only e_i < 4M_k², the wrong side for the lower squeeze.
(iii) θ_k/floor for the last term remains.
By contrast the identity via `Ring.add_choose_eq` is ~120 lines in runge1
(recurrence + induction + Vandermonde + antidiagonal→range), all steps
named Mathlib lemmas. **Keep the identity route; recursive route is the
fallback only if `Ring.choose` names drift badly at the submission pin.**
The one genuinely reusable piece of Jay's suggestion: if the coefficient
chunk stalls, defining Q_k recursively in k (`Q_{k+1} = 4x·Q_k +
C(2k+2,k+1)` in uniform scaling) is a clean alternative to the sum
definition for the *evaluation* lemmas, though not for coefficients.

### 2.3 Coefficient chunk design (next chunk, not in runge1)

Work in ℤ[X]: `Qpoly k = Σ_{j≤k} monomial (k−j) (2^{2(k−j)}·C(2j,j))`,
`Dpoly k = C(L_k²)·(4·Σ_{i≤2k} X^i − 3) − Qpoly k ^ 2`.
Lemmas, in dependency order:
1. `coeff_Qpoly`: coeff at i is `2^{2i}·C(2(k−i),k−i)` for i≤k, else 0
   (`coeff_monomial`, `Finset.sum_eq_single`). ~30 lines, fiddly.
2. `coeff_Qpoly_sq`: coeff at i via `Polynomial.coeff_mul` (antidiagonal),
   reindexed to u = k−j: coeff = `2^{4k−2r}·Σ_{u∈Icc (k−i) k} C_u·C_{r−u}`
   where r = 2k−i, with the Icc interpreted inside range (r+1).
   **This reindexing (antidiagonal ↔ Icc, `Finset.sum_bij`) is the
   highest-friction step of the whole Runge formalization.** Budget it
   its own check. Alternative avoiding it: define Qpoly in ascending
   form `Σ_{j≤k} monomial j (2^{2j}·C(2(k−j),k−j))` — same reindexing,
   mirrored. No way around one bijection.
3. Coefficient trichotomy: i≥k (r≤k): Icc sum = full convolution
   `= 4^r` by `centralBinom_convolution`, coeff D = 0. 1≤i<k: Icc sum is a
   proper sub-sum (misses u=0 term, positive) of `4^r`, so
   `0 < coeff D ≤ 4L_k²`. i=0: coeff D = L_k² − C(2k,k)² ∈ (0, L_k²).
   Sub-sum comparison: `Finset.sum_le_sum_of_subset_of_nonneg` +
   strictness from the missing positive term
   (`Finset.sum_lt_sum_of_subset` or add the u=0 term explicitly).
4. Evaluation: `Dpoly k = Σ_{i<k} monomial i (e_i)` by `Polynomial.ext`
   + step 3; eval at x gives `0 < D(x)` and
   `D(x) ≤ 4L_k²·Σ_{i<k}x^i < 4L_k²x^k/(x−1)` — in ℕ/ℤ division-free
   form: `(x−1)·D(x) < 4L_k²x^k` via `(x−1)·Σ_{i<k}x^i = x^k − 1`
   (`geom_sum_mul` / `mul_geom_sum`). Keep everything division-free.
5. Squeeze assembly: x > L_k, equation `(2y+1)² = R_k(x)` ⇒
   `Q_k(x)² < (L_k(2y+1))² < (Q_k(x)+1)²` (upper via step 4 +
   `rungeQ_lower`: `2Q_k ≥ 2^{2k+1}x^k = 4L_kx^k`), contradicting
   `squeeze_false`. Conclusion form: **∃ B, ∀ k≥2, ∀ x y, R_{2k+1}(x) =
   R_3(y) → x ≤ max B (2^{2k−1})** — effective finiteness per k, bound
   explicit in k. (No uniform-in-k bound exists from Runge alone; that is
   what abc/Yuan are for. State it per-k, honestly.)

Estimated coefficient chunk: 250–400 lines, 2–3 checks.

### 2.4 Finite checks k=4,5,6 and the m=13 benchmark (Jay update 1)

m=13 (k=6): decide strictly over x∈[3,512], predicate
`Nat.sqrt (4·R13(x)−3)^2 ≠ 4·R13(x)−3`; x=2 excluded (8191, discriminant
181²), x>512 by Jay threshold. Interface lemma `no_solution_m13_of_check`
is in runge1, hypothesis stated as one decidable ∀ over `List.Ico 3 513`.
Discriminant at x=512 is 111 bits; kernel Nat literal arithmetic should
make each square test cheap, the cost is 510 iterations of list recursion
in the kernel. Benchmark decides.
**Prefilter verdict (computed): moduli 3,5,7,11,13 filter out nothing**
(discriminant is a quadratic residue mod p for every x, p≤13), and powers
of 2 filter out nothing (discriminant ≡1 mod 8, always a square mod 2^n).
Moduli 17,19,23,29 together cut 510 → 80 survivors; adding 31,37 → 33.
Interface `no_sq_of_mod_not_mem` is in runge1. Only build the prefilter
extraction if plain decide is too slow: it costs one residue-list lemma
per modulus (each a small decide over s<m) plus Bool short-circuit
discipline in the check predicate (`||` with the cheap modular tests
first; kernel `Bool.or` does not reduce the second argument when the
first is true). k=4 (x≤13) and k=5 (x≤128) are the same shape, smaller.

## 3. Pure-ℕ conditional finiteness design

### 3.1 Radical API and abc statements (drafted in abc-nat1)

`rad n = ∏ p ∈ n.primeFactors, p`, with `rad_pos`, `rad_dvd_self`,
`rad_le_self`, `rad_pow`/`rad_sq`, `rad_two`, `rad_four`,
`rad_le_of_dvd`, `rad_mul_le` (no coprimality, via the gcd identity),
`rad_mul_of_coprime`, `rad_mul_mul_le`,
`rad_le_prod_of_primeFactors_subset`. All stated to hold at 0 where
possible (`rad 0 = 1`) so applications never case-split.
`AbcNat q := ∃ K, ∀ a b c, 0<a → 0<b → a+b=c → Coprime a b →
c^q ≤ K · rad(a·b·c)^(q+1)` — single existential K absorbing Jay's K^q.
`AbcReal` is the standard rpow form; `abcNat_of_abcReal` bridges at
ε=1/q (raise to q, round K^q up via `exists_nat_ge`; K≥0 forced by the
1+1=2 triple). rpow appears only inside the bridge. Downstream consumes
`AbcNat 20` (Case 1) and `AbcNat 12` (Case 2) only.

### 3.2 Case 1 (n≥4) in pure ℕ, with Jay's exponent rewrite (update 3)

Inputs (from the verified reconstruction, to be formalized as lemmas):
triple a=(x−1)y^n/g, b=(y−x)/g, c=(y−1)x^m/g pairwise coprime;
`c·x > rad·y^{n−3}`; `rad < x²y³`; `x^n < 2y^{n−1}`; abc at q=20:
`c^20 ≤ K·rad^21`. Division-free chain:
`(c·x)^20 > rad^20·y^{20n−60}` and `(c·x)^20 ≤ K·x^20·rad^21`, cancel
`rad^20` (rad>0): `y^{20n−60} < K·x^20·rad < K·x^22·y^3`; cancel y^3
(write `20n−60 = 3 + (20n−63)`): **`y^{20n−63} < K·x^22`**.
Raise to n: `y^{n(20n−63)} < K^n·(x^n)^22 < K^n·2^22·y^{22n−22}`.
Exponent rewrite: `n(20n−63) = (22n−22) + (n(20n−85) + 22)`; cancel
`y^{22n−22}`: **`y^{n(20n−85)+22} < 2^22·K^n`**.
n=4: `y^2 < 2^22·K^4` directly. n≥5: strip `y^22 ≥ 1`
(`pow_le_pow_right₀`, y≥1): `y^{n(20n−85)} < 2^22·K^n ≤ (32K)^n`
(32^n ≥ 2^25 > 2^22); nth root in ℕ via `lt_of_pow_lt_pow_left'`
(`(y^{20n−85})^n < (32K)^n`): **`y^{20n−85} < 32K`**, with 20n−85 ≥ 15.
Then y ≤ y^{20n−85} < 32K and 3^{20n−85} ≤ y^{20n−85} < 32K bounds n;
m bounded via `2^{m−1} ≤ x^{m−1} < 2y^{n−1}` with y,n bounded.
All cancellations are `Nat.lt_of_mul_lt_mul_left`-shaped after rewriting
exponents as sums — no division, no roots, no reals. Formalization:
~150 lines given the input lemmas; the input lemmas (triple, coprimality,
rad bound, `c·x > rad·y^{n−3}`) are the real work, ~200 lines.

### 3.3 Case 2 (n=3, m≥6) in pure ℕ, g∣4 shortcut

`4x^m = (x−1)u² + (3x+1)`, u=2y+1. Take `g = gcd((x−1)u², 3x+1)`,
A=(x−1)u²/g, B=(3x+1)/g, C=4x^m/g (g∣C since g divides A'+B').
Coprime A B by `Nat.coprime_div_gcd_div_gcd`. **g∣4**: g∣3x+1 and
g∣4x^m, and `Coprime (3x+1) x` (since (3x+1) mod x = 1) hence
`Coprime (3x+1) (x^m)`, so g∣4 by `Nat.Coprime.dvd_of_dvd_mul_right`
(name to verify at check time). x mod 4 split gives g=1,2,4 and the
radical bound `rad(ABC) ≤ x(x−1)(3x+1)u/g < 3x³u`: each factor bounded
by `rad_mul_le` + `rad_pow` + `rad_le_self` after writing A, B, C with
the exact quotient forms (e.g. x≡3 mod 4: A=((x−1)/2)u², B=(3x+1)/2,
C=2x^m; the three bounds multiply to exactly the claimed RHS). This is
the one place exact-division arithmetic (`Nat.div_mul_cancel` + omega
for parity/mod facts) appears; ~80 lines.
Key inequality `rad·u < 4x²·C`: from `rad ≤ x(x−1)(3x+1)u/g` multiply by
u and use `(x−1)u² < 4x^m` and `x(3x+1) ≤ 4x²`.
abc at q=12: `C^12 ≤ K·rad^13`. Then
`(rad·u)^12 < (4x²C)^12 ≤ 4^12·x^24·K·rad^13`, cancel rad^12:
`u^12 < 4^12·K·x^24·rad < 3·4^12·K·x^27·u`, cancel u:
`u^11 < 3·4^12·K·x^27`. Square and use `u² > 3x^{m−1}`:
`3^11·x^{11m−11} < 9·4^24·K²·x^54`; write `11m−11 = 54 + (11m−65)`,
cancel x^54: **`x^{11m−65} < 9·4^24·K²`** (crude constant, fine),
11m−65 ≥ 1 bounds x and m (2^{11m−65} ≤ x^{11m−65}).
~120 lines given inputs.

### 3.4 Assembly statement

Conditional finiteness as an explicit bound, not `Set.Finite`:
`AbcNat 20 → AbcNat 12 → ∃ B, ∀ x y m n, 2≤x → 2≤y → 3≤n → n<m →
repunit x m = repunit y n → x ≤ B ∧ y ≤ B ∧ m ≤ B ∧ n ≤ B`,
assembled from Case 1 (n≥4), Case 2 (n=3, m≥6), and the elementary
(3,4)/(3,5) closures already on main/in chunk1. Bound form avoids
Set.Finite API friction and is exactly what a future explicit-K abc
would consume. Honest label: lab value high, desk-leaf value near zero
until abc is vendored; every statement carries its hypothesis.

## 4. Yuan 2005 H1 formalization — lemma list (audit-gated)

**Gate first: extract the actual proof from Yuan, J. Number Theory 112
(2005) 20–25, before formalizing anything.** The list below is the
dependency skeleton from the record (Pell equations + Le's gcd lemma);
exact Pell form and the Le lemma statement must come from the paper, not
memory. Do not start Lean until the H1 leaves on main are read
(duplication gate) and the paper is in hand.

1. `h1_odd_length`: H1 equation `R_3(y) = R_m(x)`, m odd ≥5, x<y,
   completed-square form `(2y+1)² = 4R_m(x) − 3`. (Have: chunk1 API.)
2. `le_gcd_lemma` (Le Maohua): the gcd bound for
   `gcd(R_m(x), m)` / prime divisors of R_m(x) are ≡1 mod m or divide m.
   Exact statement from paper. Mathlib: orderOf API
   (`orderOf_dvd_iff_pow_eq_one`, `Nat.ModEq`, ZMod) should carry the
   prime-divisor congruence; no Zsigmondy needed if Le's lemma is proved
   directly. This is likely the longest single lemma.
3. `m_prime_or_small`: reduction to m prime or m in explicit small set,
   via factorisation `R_{ab}(x) = R_a(x)·R_b(x^a)` (have:
   `repunit_add_length`; multiplicative form is a short induction).
4. `pell_equation`: from the completed square, the Pell-type equation in
   unknowns (2y+1, x^{(m−1)/2}) with parameter depending on x — exact
   form from paper. Mathlib Pell API: `Mathlib/NumberTheory/Pell.lean`
   exists (solutions to x²−dy²=1, fundamental solution) — check coverage
   against Yuan's use; expect to need only solution generation /
   minimal-solution bounds, possibly reproved elementarily.
5. `pell_fundamental_bound`: fundamental solution of the Pell equation
   is small relative to x (the Runge-flavoured step), forcing the
   solution index to be 1 or in a short list.
6. `index_one_solutions`: index-1 case gives (x,m) ∈ {(2,5),(2,13)}
   i.e. values 31, 8191; remaining indices excluded by Le's lemma
   (a prime divisor ≡1 mod m that is too small) or size.
7. Assembly into H1 statement shape matching desk R1.H1, for direct
   comparison with the proved leaves.

Risk: steps 2 and 5. Sprint odds 25–40% (record) unchanged by this
design pass; the design contribution is only that no step needs API
Mathlib lacks outright (Pell exists, orderOf exists, Zsigmondy avoided
via Le).

## 5. Check budget allocation (8 total, coordinator sequences)

1. runge1.lean as-is (identity + interfaces). Expected failures, in
   order: smeval simp set in `ringChoose_succ_mul`; `Int.negOnePow`
   normal form in `ringChoose_neg_one`; antidiagonal→range cast shape.
   All local; one repair round budgeted as check 2 if needed.
2. (repair of 1) or abc-nat1.lean if 1 is clean. abc risk points:
   gcd-identity form in `rad_mul_le`; rpow step `hrpow`;
   `pow_le_pow_left₀` signature.
3. m=13 decide benchmark (main agent running) — result decides plain
   decide vs prefilter for k=4,5,6 completeness.
4–5. Coefficient chunk (§2.3), split as coeff_Qpoly + trichotomy first,
   evaluation + squeeze second.
6. k=4,5 explicit completeness (decide ranges 13/128 or explicit-gap
   nlinarith certificates).
7. Case 1 or Case 2 input lemmas (triple + rad bounds), whichever the
   lab prioritizes after Runge lands.
8. Reserve: submission-pin port check (v4.33.1 names) for whichever
   chunk is submission-bound. Do not spend early.

## 6. Honest status

- Identity, radical API, bridge, squeeze/finite-check interfaces:
  drafted, plausible, **unverified**. First check will likely need
  1–3 local repairs; no structural gap identified.
- Coefficient chunk: designed, not drafted; the antidiagonal reindexing
  is the known friction point.
- Conditional finiteness: chains fully division-free and verified
  arithmetically above (exponents and constants recomputed); input
  lemmas not drafted.
- Yuan: skeleton only, gated on paper extraction + leaf reading.
- Nothing here closes H1/H2/H3 unconditionally; Runge gives per-k
  effective finiteness at n=3 odd m plus k≤6 completeness, abc gives
  conditional finiteness, Yuan would close H1. Full solve still <1%.
