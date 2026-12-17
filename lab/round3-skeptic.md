# Round 3 — Adversarial Skeptic (Dr. Ruth Varga)

Attack on Jay's two upgrades (`jay-runge-and-nat-abc-upgrades.md`) and the Yuan
claim, against `research-record.md` and `jay-abc-finiteness-sketch.md`.
All arithmetic below recomputed exactly (Python `Fraction`/sympy coefficient
extraction, k = 2..7). No Lean checks run, per assignment.

## Verdict table

| # | Claim | Verdict |
|---|---|---|
| R1 | c_j, d(j), increments, θ_k, 1−θ_k bound | **correct-after-fix** (d(0) convention) |
| R2 | Convolution identity Σc_jc_{r−j}=4 | **correct** (Lean proof is the hard part) |
| R3 | Coefficient claims for M_k²R−Q_k² | **correct** |
| R4 | Lower squeeze P_k² < M_k²(2y+1)² ∀x≥1 | **correct** |
| R5 | Upper squeeze for x ≥ 1+M_k/(1−θ_k) | **correct-after-fix** (strictness at equality) |
| R6 | Ceiling ≤ 1+2^{2k−1−s₂(k)}; table m=5..13 | **correct** (formula loose at k=4; table uses exact θ) |
| R7 | "Decide through m=13" under checker, no native_decide | **unverified** — feasible only as certificate-list `decide`, not interval_cases/norm_num |
| R8 | Uniform theorem = "effective finiteness for all odd m≥5" | **false as stated** if read uniformly in m; correct per fixed m |
| A1 | Pure-ℕ abc bridge, "10 lines" | **correct-after-fix** (K≥1, q≥1, rad≥1; 10 lines optimistic) |
| A2 | Case 1 q=20 chain, n=4 and n≥5 | **correct** |
| A3 | Case 2 q=12 chain incl. C·4x² > rad·u | **correct** (premise needs exact u², not crude bound) |
| A4 | g \| 4, mod-4 split, factor-2 dropped | **correct** |
| A5 | "No general radical helper needed" | **false** as stated; small helper still needed |
| A6 | Assembly: equal lengths, swap, n=3 m<6, m=n+1 | **correct-after-fix** (three lemmas Jay doesn't state) |
| A7 | abc ⇒ effective finiteness vs classification | finiteness **correct**; classification **false** (K unknown) |
| Y1 | Yuan 2005 closes H1 (3 vs odd) | **unverified** (source not in hand; duplication gate open) |

No fatal mathematical slip in either upgrade. The real failures are R8
(scope inflation), R7/A5 (formalization cost understated), Y1 (unread source
+ unread desk leaves).

---

## 1. Runge upgrade

Setup: n=3, m=2k+1≥5, (2y+1)² = R(x) := 4Σ_{i=0}^{2k}x^i − 3, x≥2.
Reconstruction of missing definitions (forced by table): 
Q_k(x) = M_k Σ_{j=0}^{k} c_j x^{k−j}, P_k = Q_k − θ_k, i.e. P_k has integer
coefficients M_k c_j (j<k) and constant term ⌊M_k c_k⌋.

### R1. Coefficients, d, θ — correct-after-fix
c_j = 2·C(2j,j)/4^j: 2, 1, 3/4, 5/8, 35/64, 63/128, 231/512 ✓.
v₂(C(2j,j)) = s₂(j) (Legendre/Kummer) ✓, so v₂(c_j) = 1+s₂(j)−2j and the
denominator exponent is **d(j) = 2j−1−s₂(j) for j≥1** (d: 0,2,3,6,7,9,10,…),
c_j = odd/2^{d(j)} exactly. d(j+1)−d(j) = 1+v₂(j+1) ≥ 1 ✓ (j≥1).
Trap: d(0) would be −1 (c₀=2); if d is defined as max(0,·) the increment
formula fails at j=0. Harmless — M_k = 2^{d(k−1)}, k≥2, only needs j≥1 —
but the Lean statement must pin this or the induction breaks at the base.
M_k c_j ∈ ℤ for j<k since d increasing ✓. M_k c_k = odd/2^{d(k)−d(k−1)}
with d(k)−d(k−1) = 1+v₂(k) ≥ 1, so θ_k = {M_k c_k} = r/2^{1+v₂(k)},
r odd, 1≤r≤2^{1+v₂(k)}−1, hence **1−θ_k ≥ 2^{−(1+v₂(k))}** ✓, and θ_k>0
(needed for lower squeeze strictness — Jay doesn't note it, it holds).

### R2/R3. Identity and coefficients — correct
Σ_{j=0}^r c_j c_{r−j} = 4: generating function (2(1−t)^{−1/2})² = 4/(1−t) ✓
(r=0: 4 ✓). Coefficient of x^i in Q_k²/M_k² is the partial convolution
Σ_{j=max(0,k−i)}^{min(k,2k−i)} c_j c_{2k−i−j}.
- i∈{k..2k}: r=2k−i≤k, full sum included, coeff = 4 = R-coeff ✓ identically 0.
- i∈{1..k−1}: included terms positive; j=0 term of full sum (r=2k−i>k)
  missing and positive, so 0 < coeff < 4, i.e. M_k²R−Q_k² coeff ∈ (0,4M_k²) ✓.
- i=0: only j=k survives, coeff = M_k²(1−c_k²) > 0 since c_k≤3/4 for k≥2
  (ratio c_{j+1}/c_j=(2j+1)/(2j+2)<1) ✓.
Exact check k=6: D coeffs (const→x⁵) 13049.2, 58259.5, 53482, 47476, 39468,
27456, all < 4M²=65536 ✓; k=2..5 likewise. Tightest ratio: k=6, i=1,
58259.5/65536 = 0.889 — the 4M_k² bound is not slack enough to absorb a
sloppy variant; it is exactly the right bound.

Lean warning: R2 is the formalization crux, not a "key lemma" one-liner.
Σ C(2j,j)C(2r−2j,r−j) = 4^r is not (to my knowledge, unverified by grep in
this round) a Mathlib lemma; proofs go via (1−4t)^{−1} coefficient
extraction or Zeilberger recurrence, both painful over ℚ[[t]]/ℕ. Budget
this as the main cost of the uniform theorem. Alternative: define P_k
coefficients directly as integers a_j = M_k c_j and prove coefficient
comparisons via the c-recurrence — still needs R2 in substance.

### R4. Lower squeeze — correct
M_k²R − P_k² = D + 2θ_kQ_k − θ_k² where D = M_k²R−Q_k² has all coefficients
≥0 and constant >0, Q_k(x)>0 for x≥1, θ_k∈(0,1): strictly positive ✓.
Exact: k=6, M²R−P² coeffs 13135, 58354, 53587, 47596, 39612, 27648, 384 ✓.

### R5. Upper squeeze — correct-after-fix (strictness)
(P_k+1)² − M_k²R = −D + 2(1−θ_k)Q_k + (1−θ_k)².
Proof: D < 4M_k²Σ_{i=0}^{k−1}x^i < 4M_k²x^k/(x−1) (const coeff <M_k²≤4M_k²,
others <4M_k² — both strict) and 2(1−θ_k)Q_k > 4M_k(1−θ_k)x^k (strict:
lower terms of Q_k positive). At x−1 = M_k/(1−θ_k) exactly, the two bounds
meet at 4M_k(1−θ_k)x^k but both are strict, so the difference is >0 ✓.
**Failing-step risk:** a formalizer chaining ≤'s gets ≥0, which does not
exclude (P_k+1)² = M_k²(2y+1)². The strictness must be tracked explicitly;
Jay's missing display presumably does, but as transmitted it's a gap.
Boundary tight case k=2, x=5: (P+1)²−R = x²−2x = 15 > 0 ✓.

### R6. Ceiling and table — correct, formula loose
x < 1 + M_k/(1−θ_k) ≤ 1 + 2^{d(k−1)+1+v₂(k)} = 1 + 2^{2k−1−s₂(k)} ✓
(exponent: d(k−1)=2k−3−s₂(k−1), s₂(k)=s₂(k−1)+1−v₂(k)).
Table recomputed exactly:

| m | k | M_k | θ_k | threshold 1+M/(1−θ) | x≤ | formula bound |
|---|---|---|---|---|---|---|
| 5 | 2 | 1 | 3/4 | 5 | 4 | 5 |
| 7 | 3 | 4 | 1/2 | 9 | 8 | 9 |
| 9 | 4 | 8 | 3/8 | 13.8 | 13 | **65** |
| 11 | 5 | 64 | 1/2 | 129 | 128 | 129 |
| 13 | 6 | 128 | 3/4 | 513 | 512 | 513 |

Table ✓ (x=2 solutions at m=5,13; "none" at 7,9,11 is a finite-check claim,
not yet Lean-verified). Note k=4: anyone quoting the closed-form ceiling
gets x≤64, not 13 — still finite-checkable, but the table's 13 needs exact
θ₄=3/8. Don't let the two bounds be conflated in the Lean statement.

### R7. "Decide through m=13" — unverified, encoding-dependent
m=13: x=3..512 (x=2 is the solution), D(x)=4R₁₃(x)−3 up to ~2^110,
need D(x) non-square each. Three encodings, very different fates:
1. `interval_cases x <;> norm_num [repunit]` — 510 goals, each unfolding a
   13-term Finset sum and a square test on 110-bit numbers. Elaborator and
   proof-term blowup; plausibly minutes-to-hours, possibly memory death.
   **Not credible as stated.**
2. Naive `decide` on ¬∃y, … — impossible (unbounded/wrong Decidable).
3. **Certificate list**: literal list of (x, s_x), s_x=⌊√D(x)⌋ (~16-digit
   numbers, ~15 KB source, no quote chars), one `decide` checking
   ∀(x,s)∈certs, s²<D(x)∧D(x)<(s+1)² plus coverage map fst certs = range.
   Kernel Nat literals are GMP-backed; 510 × 110-bit multiplies is trivial
   arithmetic. The lab's bench (50k-element fold `decide`, ~35 s user under
   contention) suggests this is seconds-scale. But: D must be stated as an
   explicit polynomial or via a proved closed form — `decide` unfolding
   Finset.sum over range 13 per x is probably still fine, unmeasured.
   `maxRecDepth` may need raising (allowed? checker command restrictions
   unverified on this point).
Verdict: claim is **unverified** until encoding 3 is actually run once in
scratch (main agent's call; assignment forbids Lean checks here). Odds
encoding 3 passes checker budget: ~80%. Odds encoding 1 does: <20%.

### R8. Scope — FALSE as stated (the one real overclaim)
Bound x < 1+2^{2k−1−s₂(k)} **grows exponentially in k**. For every k, x=2
satisfies it. The theorem gives: each fixed odd m≥5 has finitely many x,
effectively bounded — and completeness for m≤13 via R7. It gives **no bound
on m, no finiteness across m, no H1 closure**: infinitely many pairs
(k, x=2) survive it. "Unconditional effective finiteness for all odd m≥5"
is true only in the per-m reading; in the uniform reading (the one that
would matter for the conjecture) it is false, and pipeline item 2 must not
be quoted as progress toward closing H1 beyond m∈{5,7,9,11,13}. Even m
(n=3, m≥6 even) is untouched by Runge — that's H2 territory, m=4 closed
on main, m≥6 even open. Yuan (Y1) remains the only H1 closer; Runge m≤13
is a strictly weaker, unconditional fragment of Yuan's range.

---

## 2. Pure-ℕ abc shortcuts

### A1. Bridge — correct-after-fix
Standard abc (∀ε>0, ∃K:ℝ, c≤K·rad^{1+ε} for coprime a+b=c, a,b,c≥1) ⇒
∀q≥1, ∃K:ℕ, c^q ≤ K^q·rad^{q+1}: take ε=1/q, K_ℕ ≥ max(K_ℝ,1) (ceil),
raise to q using rad≥1, (rad^{1+1/q})^q=rad^{q+1} via Real.rpow. Fixes Jay
omits: q=0 excluded; K_ℕ≥1 needed downstream (K=0 makes every bound
vacuous/false); b=1 triples must be included in the hypothesis (they are,
in standard abc; check any vendored statement). "10 lines": optimistic —
rpow manipulation in Lean is 30–60 lines realistically. Better: state the
conditional theorem with the pure-ℕ form **as the hypothesis** and skip the
bridge entirely; bridge only matters if importing a standard-form abc.
Either way the theorem proved is an implication, hypothesis undischarged.

### A2. Case 1, q=20 — correct
Premises (Round 2 verified): cx > rad·y^{n−3}, rad < x²y³, x^n < 2y^{n−1}
(x^n≤x^{m−1}<R_m(x)=R_n(y)<2y^{n−1}; y≥3 gives R_n(y)<(3/2)y^{n−1}).
Chain: y^{20(n−3)} < K²⁰·rad·x²⁰ < K²⁰x²²y³; raise to n, (x^n)²²<2²²y^{22(n−1)}:
y^{20n(n−3)} < 2²²K^{20n}y^{25n−22}, exponent gap 20n²−85n+22.
n=4: gap 2, y²<2²²K⁸⁰ ✓ exact. n≥5: Jay's y^{20n²−85n}<(2²²K²⁰)^n is
lossy-but-valid (drops y²²≥1, inflates 2²² to 2^{22n}); n-th root in ℕ via
pow_lt_pow_left contrapositive, exponent 20n−85≥15>0 ✓. Bounds y
(y¹⁵≤y^{20n−85}) and n (3^{20n−85}≤…), then x<y, m via 2^{m−1}<2y³ ✓.
Tight case n=5: exponent 15, no slack issue. m=n+1 included (x^n=x^{m−1},
strictness from x^{m−1}<R_m(x)) ✓.

### A3. Case 2, q=12 — correct, one premise is delicate
rad ≤ x(x−1)(3x+1)u/g < 3x³u ✓ (A4). Premise C·4x² > rad·u,
C=4x^m/g: ratio = 16x^{m+1}/[(3x+1)(4x^m−(3x+1))] using exact
u²=(4x^m−3x−1)/(x−1); >1 ⟺ 4x^m(1−x)<(3x+1)² ✓ all x≥2. **But** via the
crude rad<3x³u and u²≈4x^{m−1} bounds alone the premise does NOT follow
(constants: 16/g vs ~12, g up to 4) — formalizer must use exact u² and
g-cancellation. Tight case x=2,m=13 (8191): ratio 524288/458654=1.143.
Then u¹²<(4K)¹²x²⁴rad<3(4K)¹²x²⁷u, u¹¹<3(4K)¹²x²⁷; square and
u²>3x^{m−1} (⟺x^m+3x^{m−1}>3x+1 ✓): 3¹¹x^{11m−11}<9(4K)²⁴x⁵⁴,
x^{11m−65}<(4K)²⁴/3⁹<(4K)²⁴. m=6: exponent exactly 1 — tight, correct;
bounds x and m (2^{11m−65}≤x^{11m−65}) ✓.

### A4. g | 4 — correct
g=gcd((x−1)u²,3x+1) (divides 4x^m automatically). gcd(3x+1,x)=1;
p|3x+1, p|u ⇒ p|4x^m ⇒ p|4, but u odd ⇒ gcd(3x+1,u)=1; hence
g=gcd(3x+1,x−1)|4 since 3x+1=3(x−1)+4. Mod 4: x even⇒g=1, x≡3⇒g=2,
x≡1⇒g=4 ✓ (v₂ check exact in each case).
Factor-2 saving, case by case (rad(A)rad(B)rad(C), A=(x−1)u²/g etc.):
x even: rad(C)|rad(x)≤x since 2|x. x≡3 (g=2): v₂(x−1)=1 fully cancelled,
rad(A)≤((x−1)/2)u, rad(C)≤2x, rad(B)≤(3x+1)/2. x≡1 (g=4): C=x^m,
rad(C)≤x, rad(A)≤(x−1)u, rad(B)≤(3x+1)/4. Each gives
rad≤x(x−1)(3x+1)u/g ✓. Note the naive rad(v/g)≤rad(v)/g is **false**
(counterexample v=24,g=8: rad(3)=3 > 6/8); the bound survives only because
rad(B)≤B=(3x+1)/g carries the /g and the other factors are bounded by
divisor arguments. Same remark applies to Case 1's rad bound (record's
"/g" form): correct via rad(b)≤b, not via dividing each factor.

### A5. "No radical helper" — false as stated
Still needed: rad definition, rad(v)≤v, rad(v)|rad(w) when primeFactors v⊆
primeFactors w (or v|w), rad of pairwise-coprime product = product. That's
a small helper (~50–100 lines over Nat.primeFactors), not zero. Mathlib's
UniqueFactorizationMonoid.radical exists but API fit for ℕ primeFactors
bounds is unverified. Cost is minor; claim should be "no *general* radical
machinery", which is true.

### A6. Assembly gaps — correct-after-fix
Jay's pipeline silently assumes: (i) m=n ⇒ x=y (repunit strictly monotone
in base, length≥1), excluded by distinct bases; (ii) WLOG m>n with x the
longer-length base, then x<y (if x≥y, R_m(x)>R_n(y) termwise) — needs the
monotonicity lemma in both arguments, and care that desk H1/H2 notation
swaps x,y vs Jay's; (iii) n=3, m<6: m∈{4,5} only (m>n), m=4 closed on
main (cube squeeze, not Jay's elliptic route), m=5 Runge; (iv) n=3,m=6
even: Case 2 q=12 covers it (m≥6 all parities) ✓; n≥4,m=n+1: A2 ✓.
With (i)–(iii) stated, coverage is complete: every (n,m), m≠n, lands in
exactly one of {Case1, Case2, (3,4), (3,5)}.

### A7. Finiteness ≠ classification — Jay's framing mostly honest, keep it so
Conditional theorem: abcHyp ⇒ Set.Finite {solutions}, bounds y²<2²²K⁸⁰ etc.
in terms of an **unknown** K. This is effective relative to K, not a
classification, not decidable, desk value near zero (record already says
this). Any statement of pipeline item 3 must carry the hypothesis in its
name/statement; "abc → Finite" with abc as a named hypothesis is the
honest form. Zero rpow: achievable iff hypothesis is stated pure-ℕ (A1).

---

## 3. Yuan 2005 — unverified, duplication gate open

Claim: Yuan, JNT 112 (2005) 20–25, closes H1 (length 3 vs odd length ≥5,
both solutions 31, 8191 inside) via Pell + Le gcd lemma; He 2009 variant.
Skeptic findings:
- **Source not in hand** (PI report: neither Yuan nor He obtained). Scope
  (all odd m? all bases? m=5 included or assumed m≥7 with small cases
  separate?) rests on secondary summaries. Literature-solved H1 is
  plausible and consistent with Grantham-era state, but per lab standards
  this is **unverified**, not established, until the paper is read.
- **Duplication**: proved desk leaves R1.H1.R1.H1, R1.H1.R2.H1 unread
  (GitHub 429 at record time). If either already formalizes a Yuan fragment
  or an odd-m subrange, Yuan formalization partially duplicates; Runge
  m≤13 (R6/R7) certainly overlaps Yuan's range mathematically — its value
  is unconditional elementarity, not new range. Novelty claims for both
  are gated on reading the leaves. Correctness is not.
- Formalization risk is real: Pell equation solution structure / continued
  fractions in Mathlib is thin; Le's lemma needs reproving. Sprint odds
  25–40% (PI) not disputed; my dissent: lower end, 25%, until source audit
  shows the Pell step is a bounded search rather than full CF theory.

## Odds (with dissent)

- Runge uniform theorem formalizes (incl. R2 identity): 55–70%. Dissent
  vs any "one general theorem, easy" framing: R2 + rational-coefficient
  bookkeeping is the cost; per-m squeezes (m=5,7 done) may beat uniform
  for desk value.
- Certificate `decide` m≤13 passes checker: ~80% (R7 encoding 3);
  interval_cases route <20%.
- Pure-ℕ conditional finiteness formalizes zero-sorry: 60–75% (agree record).
- Yuan H1 closure in sprint: 25% (dissent: PI 25–40%).
- Full solve: <0.1% (unchanged). Nothing in these upgrades touches H2
  (even ≥10) or H3 unconditionally, and R8 means Runge does not shrink
  the open odd-m range beyond m≤13.
