# Jay's H3 fencepost closer + H2 traps/filters (received 2026-12-16 ~07:00 PST)

Equations partially missing in rendering — reconstruct and verify every step.
PRIORITY (Jay): the R_n(y) = R_{2n-1}(x) theorem is the cleanest unconditional
infinite-family win; do it FIRST, before burning checks elsewhere in H2/H3.

## 1. Infinite H3 closer: R_n(y) = R_{2n-1}(x) has zero solutions, all n ≥ 4
Family (4,7), (5,9), (6,11), (7,13), ... one squeeze, zero finite cases, pure ℚ/ℕ.
d = n−1 ≥ 3, x ≥ 2. Rational fenceposts y_0, y_1 [DEFINITIONS MISSING: reconstruct;
closure below suggests y_0 = x² − (x−1)/d-ish and y_1 = x² + 1/d-ish, i.e.
d·y strictly between d·x² − (x−1) and d·x² + 1, forcing d·y = d·x² − r, 0 ≤ r < x−1
type contradiction via omega after clearing d — verify exact forms].
Lower fence R_{d+1}(y_0) < R_{2d+1}(x), all d ≥ 1, x ≥ 2:
- u = (x−1)/x² ∈ (0,1). Bernoulli (one_add_mul_le_pow): 1−u ≤ (1−u/d)^d.
- Multiply by (1+u/d)^d > 0: [DISPLAY MISSING] (last step x³ < x³+1).
- Hence ∀ 1 ≤ r ≤ d: [DISPLAY MISSING: presumably y_0^r < x^{2r} + x^{2r−1}].
- Sum r=1..d, add y_0^0 = 1: R_{d+1}(y_0) < 1 + Σ(x^{2r}+x^{2r−1}) = R_{2d+1}(x).
Upper fence R_{d+1}(y_1) > R_{2d+1}(x), all d ≥ 3, x ≥ 2:
- Keep j=0,1,2 binomial terms of y_1^d (strict, d≥3), j=0,1 terms of y_1^r, 1≤r≤d−1:
  [DISPLAY MISSING].
- Subtract R_{2d+1}(x): even powers x^{2r} and x^{2d−1} cancel, leaving S [MISSING].
- Two telescoping multiplications by (x²−1): [DISPLAYS MISSING].
- (x²−1)² − x³ = x²(x−2)(x+1) + 1 ≥ 1 for x ≥ 2 ⇒ S < x^{2d−2}.
- d ≥ 3 ⇒ 1/d ≤ (d−1)/(2d) ⇒ R_{d+1}(y_1) > R_{2d+1}(x).
Closure: strict monotonicity of R_{d+1} on ℚ_{≥0} ⇒ y_0 < y < y_1; clearing d:
[DISPLAY MISSING], contradicted by omega.
Claimed ~45 lines Lean, zero decide.
Bonus: Laurent expansion generalizes runge2 to fixed pairs (n, k(n−1)+1), k≥2, n≥3:
p∣d=n−1, e=v_p(d), numerator of c_j=(−1)^j·C(−1/d, j) coprime to p, so
v_p(denom c_j) = e·j + v_p(j!) strictly increasing. (Later; not this round unless free.)

## 2. Traps
- NO polynomial square-squeezes on R_3(y) = R_{2k}(x): deg R_{2k} = 2k−1 odd,
  sqrt ~ x^{k−1/2} half-integer exponents, no P ∈ ℤ[x] tracks it. Polynomial squeezes
  on even lengths only when (n−1) ∣ (m−1) (e.g. (4,7), (4,10) in H3). Stop any
  fixed-even-n squeeze targeting (3,6)/(3,8) at the gate.
- Composite lengths do NOT factor-reduce to prime lengths: R_{da}(x) = R_{db}(y) gives
  R_d(x)R_a(x^d) = R_d(y)R_b(y^d), R_d(x) ≠ R_d(y), no cancellation. During H3 tree
  gate, confirm whether that leaf is divisibility/coprimality, not prime-length reduction.

## 3. H2 divisibility filters (helpers, not closers)
Odd prime p, R_p(y) = Φ_p(y): prime q ≠ p dividing R_p(y) ⇒ q ≡ 1 (mod p)
(ord_q(y) = p); p ∣ R_p(y) ⇒ y ≡ 1 (mod p) and R_p(y) ≡ p (mod p²), so p² ∤ R_p(y).
Every divisor D ∣ R_p(y): D ≡ 1 (mod p) or D ≡ p (mod p²), p² ∤ D.
p=3, via d∣m ⇒ R_d(x) ∣ R_m(x) = R_3(y):
- 2∣m: x+1 ∣ R_3(y) ⇒ 2∣x, x ≢ 1 (mod 3), x ≢ 8 (mod 9).
- 4∣m: x²+1 ∣ R_4(x) ∣ R_3(y); 3∤x ⇒ x²+1 ≡ 2 (mod 3) ⇒ forces 6∣x.
- 6∣m: x≡2 (mod 3) ⇒ 3∣(x+1), 3∣(x⁴+x²+1) ⇒ 9∣R_6(x)∣R_3(y), contradiction;
  with 2∣m also forces 6∣x.
- 9∣m: x≡1 (mod 3) ⇒ 3∣R_3(x), 3∣R_3(x³) ⇒ 9∣R_9(x)∣R_3(y), contradiction.
None closes x ≡ 0 (mod 6) alone. Fast helper lemmas for narrowing H2.
