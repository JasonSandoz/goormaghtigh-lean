# Jay's upgrades (received 2026-12-15 ~23:02 PST)

Equations partially missing in rendering again — reconstruct and verify every step.

## 1. Uniform odd-m Runge theorem (n = 3, m = 2k+1 ≥ 5)
Equation: (2y+1)² = R(x) := 4·Σ_{i=0}^{2k} x^i − 3.
- c_j = (2/4^j)·C(2j,j): c_0=2, c_1=1, c_2=3/4, c_3=5/8, ... (Taylor sqrt of 4(1−t)^{-1}).
- Legendre: v_2(C(2j,j)) = s_2(j) (popcount); 2-adic denominator exponent of c_j is
  d(j) [FORMULA MISSING]; s_2(j+1)−s_2(j) = 1−v_2(j+1) ⇒ d(j+1)−d(j) = 1+v_2(j+1) ≥ 1.
- M_k = 2^{d(k−1)}; P_k(x) [DEFINITION MISSING: presumably M_k·Σ_{j<k} c_j x^{k−j} + floor
  term], θ_k = {M_k c_k} fractional part; d(k)−d(k−1) = 1+v_2(k) ≥ 1 ⇒ M_k c_k ∉ ℤ,
  [bound MISSING].
- Identity Σ_{j=0}^{r} c_j c_{r−j} = 4 (equivalently Σ C(2j,j)C(2r−2j,r−j) = 4^r).
  Coefficients of M_k²R(x) − Q_k(x)²: x^i for i ∈ {k..2k} identically 0;
  i ∈ {1..k−1} strictly between 0 and 4M_k²; i=0: M_k²(1−c_k²) > 0 (c_k ≤ 3/4).
  Hence lower bound for all x ≥ 1 [DISPLAY MISSING].
- Upper: (P_k+1)² = (Q_k + 1 − θ_k)² expansion [DISPLAY MISSING]; for
  x ≥ 1 + M_k/(1−θ_k), M_k²(2y+1)² strictly between P_k² and (P_k+1)².
- 1−θ_k ≥ 2^{−(1+v_2(k))} ⇒ ceiling x < 1 + M_k/(1−θ_k) ≤ 1 + 2^{2k−1−s_2(k)}.
  Table: (3,5) k=2 M=1 θ=3/4 x≤4, sol x=2; (3,7) k=3 M=4 θ=1/2 x≤8, none;
  (3,9) k=4 M=8 θ=3/8 x≤13, none; (3,11) k=5 M=64 θ=1/2 x≤128, none;
  (3,13) k=6 M=128 θ=3/4 x≤512, sol x=2 (8191).
- Claim: one general Lean theorem (key lemma Σ C(2j,j)C(2r−2j,r−j) = 4^r) gives
  unconditional effective finiteness for all odd m ≥ 5 at n=3, closing m=5,7,9,11,13
  by finite check. NOTE: checker bans native_decide; kernel decide budget and the
  per-x square-test argument need honest assessment, esp. x ≤ 512 at m=13.

## 2. Pure-ℕ conditional finiteness shortcuts
A. Integer-exponent abc form: bridge (10 lines) from standard abc
   (∀ε>0, ∃K, c ≤ K·rad(abc)^{1+ε}) to pure-ℕ form [STATEMENT MISSING: presumably
   ∀q, ∃K, c^q ≤ K^q·rad(abc)^{q+1} or similar]. Then:
   - Case 1 (n≥4) at q=20: c·x > rad·y^{n−3}, rad < x²y³, x^n < 2y^{n−1}.
     y^{20(n−3)} < K^{20}·rad·x^{20} < K^{20}x^{22}y³; raise to n, (x^n)^{22} < 2^{22}y^{22(n−1)}:
     [DISPLAY MISSING]. n=4: y² < 2^{22}K^{80}. n≥5: y^{20n²−85n} < (2^{22}K^{20})^n ⇒
     y^{20n−85} < 2^{22}K^{20} (n-th roots in ℕ), bounding n (y≥3) and y (20n−85≥15).
   - Case 2 (n=3, m≥6) at q=12: rad(ABC) ≤ x(x−1)(3x+1)u/g < 3x³u, C·4x² > rad·u.
     u^{12} < (4K)^{12}x^{24}rad < 3(4K)^{12}x^{27}u ⇒ u^{11} < 3(4K)^{12}x^{27};
     square, u² > 3x^{m−1}: [DISPLAY MISSING]. 11m−65 ≥ 1 for m≥6, x≥2 bounds x and m.
B. g | 4 shortcut: in 4x^m = (x−1)u² + (3x+1), gcd(3x+1,x)=1 forces [MISSING];
   x mod 4 split: g=1 (x even), g=2 (x≡3 mod 4), g=4 (x≡1 mod 4); direct check gives
   rad(ABC) ≤ x(x−1)(3x+1)u/g (factor 2 dropped), no general radical helper needed.

## 3. Pipeline (Jay)
1. Yuan 2005 (H1) — unconditional infinite branch closed.
2. Uniform odd-m Runge — unconditional effective finiteness n=3 odd m≥5 + completeness
   m ∈ {5,7,9,11,13}.
3. Pure-ℕ conditional finiteness (abc → Finite), zero sorry, zero Real.rpow.

## State when received (main agent, verified)
- case35.lean: exit 0, 0 errors, 0 sorry. DONE note posted (id 2721096).
- chunk1.lean (173 lines: repunit API + case35 + case37): exit 0 after explicit-(a,t)
  fix; case35/case37 axioms exactly [propext, Classical.choice, Quot.sound]; 0 sorry.
- Lease held, role LEAD, heartbeat cron every 7 min. PLAN note id 2720374.
- Lab Rounds 1–2 record: ~/workspace/goormaghtigh/research-record.md (299 lines).
  Nagell–Ljunggren no-transfer (3-fullness); Jay Cases 1–2 verified; Case 4 already
  closed on main; abc vendoring infeasible (507 files/104,499 lines/226 quotes/~85min).
