# Round 3 — Computational verification (Dr. Leo Park)

Scope: exact-arithmetic Python verification of Jay's uniform odd-m Runge
theorem and pure-ℕ abc Cases 1/2 (`jay-runge-and-nat-abc-upgrades.md`),
reconstructing the missing displays. No Lean checks were run (coordinator
sequences those; main agent is benchmarking Lean separately).

Artifacts: `round3-computational.py` (621 lines), `round3-computational.log`
(212 lines, exit 0, "ALL ASSERTIONS PASSED", ~12.4 s wall). Exact
`Fraction`/`int` arithmetic throughout except labelled float diagnostics
(required-K) and timing. Seed fixed (20261215).

## Headline verdicts

1. **Runge: every claim verified exactly**, including Jay's table k=2..6
   (M, θ, ceiling) reproduced digit-for-digit, coefficient claims for
   k=2..12, squeeze threshold, and exhaustive search to the ceilings:
   m=5 → (x,y,N)=(2,5,31) only; m=7,9,11 → none; m=13 → (2,90,8191) only.
2. **Pure-ℕ abc: exponent arithmetic verified.** q=12 in Case 2 is the
   minimal integer for that route; q=20 in Case 1 is *not* minimal
   (q=19 also gives a positive exponent at n=4) but is the clean choice.
   g-by-x-mod-4 and `rad ≤ x(x−1)(3x+1)u/g` verified, with the case
   allocation that makes the "direct check" work written out below.
3. **⚠️ The mod 3/5/7/11/13 prefilter claim (~96% elimination) is FALSE
   for m=13: exact elimination is 0/510 = 0%.** Mechanism proved below
   (S(x) ≡ 1 or a square mod each of those primes, for every x). A
   working alternative set 17,19,23,29,31 eliminates exactly
   456/510 = 89.41%, but my recommendation is to skip the prefilter
   entirely: 510 direct `Nat.sqrt` tests on ≤111-bit numbers is already
   trivial; the prefilter only adds bridge-lemma proof surface.

---

## 1. Runge reconstruction

Notation (reconstructed; file's Q_k must be the *scaled* polynomial, see
below): m=2k+1 ≥ 5, S(x) := 4R_m(x) − 3 = 4·Σ_{i=0}^{2k} x^i − 3 = (2y+1)²,
c_j = 2·C(2j,j)/4^j (coefficients of 2(1−t)^(−1/2)).

**d(j) = 2j − 1 − s₂(j)** (signed 2-adic denominator exponent of c_j;
d(0)=−1 since c₀=2, d(j)≥0 for j≥1). Verified j=0..12:
v₂(C(2j,j)) = s₂(j) (Legendre), v₂(c_j) = −d(j),
d(j)−d(j−1) = 1+v₂(j) ≥ 1, so d is strictly increasing.

| j | c_j | d(j) | | j | c_j | d(j) |
|---|---|---|---|---|---|---|
| 0 | 2 | −1 | | 7 | 429/1024 | 10 |
| 1 | 1 | 0 | | 8 | 6435/16384 | 14 |
| 2 | 3/4 | 2 | | 9 | 12155/32768 | 15 |
| 3 | 5/8 | 3 | | 10 | 46189/131072 | 17 |
| 4 | 35/64 | 6 | | 11 | 88179/262144 | 18 |
| 5 | 63/128 | 7 | | 12 | 676039/2097152 | 21 |
| 6 | 231/512 | 9 | | | | |

Identity Σ_{j=0}^r c_j c_{r−j} = 4, equivalently
Σ C(2j,j)C(2r−2j,r−j) = 4^r: verified exactly r=0..24.
c_j strictly decreasing (ratio (2j+1)/(2j+2)); c_k ≤ 3/4 for k≥2.

**M_k, θ_k, ceilings.** M_k = 2^{d(k−1)}; A_k(x) := M_k·Σ_{j=0}^k c_j x^{k−j}
(this is the file's Q_k — the coefficient claims only typecheck with the
M_k scaling, since the x⁰ coefficient is claimed to be M_k²(1−c_k²));
P_k = A_k − θ_k with θ_k = {M_k c_k}. Since d(j) ≤ d(k−1) for j<k,
M_k c_j ∈ ℤ for j<k, so P_k has integer coefficients (verified k=2..10).
Since d(k)−d(k−1) = 1+v₂(k), θ_k has denominator exactly 2^{1+v₂(k)} in
lowest terms, hence 1−θ_k ≥ 2^{−(1+v₂(k))} (verified). Solutions satisfy
x < 1 + M_k/(1−θ_k) ≤ 1 + 2^{2k−1−s₂(k)} (exponent identity:
d(k−1)+1+v₂(k) = 2k−1−s₂(k), using s₂(k−1) = s₂(k)−1+v₂(k)).

| k | m | M_k | M_k·c_k | θ_k | 1−θ_k | T=M/(1−θ) | x_max | generic x_max=2^{2k−1−s₂(k)} |
|---|---|---|---|---|---|---|---|---|
| 2 | 5 | 1 | 3/4 | 3/4 | 1/4 | 4 | **4** | 4 |
| 3 | 7 | 4 | 5/2 | 1/2 | 1/2 | 8 | **8** | 8 |
| 4 | 9 | 8 | 35/8 | 3/8 | 5/8 | 64/5 | **13** | 64 |
| 5 | 11 | 64 | 63/2 | 1/2 | 1/2 | 128 | **128** | 128 |
| 6 | 13 | 128 | 231/4 | 3/4 | 1/4 | 512 | **512** | 512 |
| 7 | 15 | 512 | 429/2 | 1/2 | 1/2 | 1024 | 1024 | 1024 |
| 8 | 17 | 1024 | 6435/16 | 3/16 | 13/16 | 16384/13 | 1261 | 16384 |
| 9 | 19 | 16384 | 12155/2 | 1/2 | 1/2 | 32768 | 32768 | 32768 |
| 10 | 21 | 32768 | 46189/4 | 1/4 | 3/4 | 131072/3 | 43691 | 131072 |

Jay's table (k=2..6) reproduced exactly. Note the generic ceiling is much
weaker than the actual-θ ceiling when θ_k is small (k=4: 64 vs 13;
k=8: 16384 vs 1261) — the m∈{5,7,9,11,13} completeness check should use
actual θ_k per k, as Jay's table does.

**Coefficients of D_k(x) := M_k²S(x) − A_k(x)², k=2..12 (exact).**
All claims verified: coefficients of x^k..x^{2k} are identically 0;
x¹..x^{k−1} coefficients lie strictly in (0, 4M_k²); x⁰ coefficient is
M_k²(1−c_k²) > 0. Proof mechanism (also verified as a formula): the
x^{2k−r} coefficient of A_k²/M_k² is the partial convolution
Σ_{max(0,r−k)≤j≤min(k,r)} c_j c_{r−j}; for r≤k this is the full sum = 4
(matching S); for r>k (i.e. exponent i=2k−r<k, i≥1) the deficit is
D_i/M_k² = 2·Σ_{j=0}^{r−k−1} c_j c_{r−j} ∈ (0,4) (missing pairs, doubled
by symmetry); i=0 gives c_k² vs S's constant 1. Exact D_i/M_k² values:

- k=2: 7/16, 5/2
- k=3: 39/64, 49/16, 35/16
- k=4: 2871/4096, 849/256, 357/128, 63/32
- k=5: 12415/16384, 14179/4096, 12639/4096, 165/64, 231/128
- k=6: 208783/262144, 116519/32768, 26741/8192, 11869/4096, 9867/4096, 429/256
- k=7: 864535/1048576, 949477/262144, 887107/262144, 793/256, 22451/8192, 9295/4096, 6435/4096
- k=8: 227026231/268435456, 30793817/8388608, 14554567/4194304, 3392503/1048576, 1548989/524288, 170833/65536, 70499/32768, 12155/8192
- k=9..12: min/max D_i/M_k² = (925997799/1073741824, 995524399/268435456),
  (15046445463/17179869184, 8028507297/2147483648),
  (60943940695/68719476736, 64646576905/17179869184),
  (3941017781583/4398046511104, 1039899184795/274877906944) — all in (0,4).

Hence D_k(x) > 0 for x ≥ 1, so P_k(x)² < A_k(x)² < M_k²S(x) for all
x ≥ 1: **the lower squeeze needs no threshold.**

**Upper squeeze / threshold.** (P_k+1)² − M_k²S(x)
= 2A_k(1−θ_k) + (1−θ_k)² − D_k(x). Using A_k ≥ 2M_k x^k and
D_k(x) < 4M_k²·(x^k−1)/(x−1) (each of the k coefficients < 4M_k²),
x−1 ≥ M_k/(1−θ_k) suffices: then 2A_k(1−θ_k) ≥ 4M_k²x^k > D_k(x).
Verified numerically (exact integer P_k) at x = x_max+1..x_max+25 and
x_max+10⁴, x_max+10⁶ for k=2..10: P_k² < M_k²S < (P_k+1)² strict.
The proved ceiling is not sharp — actual upper-squeeze failure ranges
(contiguous, scanned exhaustively to x_max): k=2: 2..2 (crossover x≥3,
ceiling 4); k=3: 2..5 (6 vs 8); k=4: 2..7 (8 vs 13); k=5: 2..58
(59 vs 128); k=6: 2..215 (216 vs 512); k=7: 2..403 (404 vs 1024);
k=8: 2..468 (469 vs 1261); k=9: 2..11548 (11549 vs 32768);
k=10: 2..14697 (14698 vs 43691). Using the sharper crossover would need
a sharper D_k bound in the proof; for m≤13 the finite check to the
proved ceiling is already trivial (§3), so this is not worth it.

**Exhaustive search to ceilings** (exact isqrt on S(x)):

| m | x range | count | solutions (x, y, N) |
|---|---|---|---|
| 5 | 2..4 | 3 | (2, 5, 31) |
| 7 | 2..8 | 7 | none |
| 9 | 2..13 | 12 | none |
| 11 | 2..128 | 127 | none |
| 13 | 2..512 | 511 | (2, 90, 8191) |

Total 660 x-values. (x=1 excluded: bases ≥ 2.)

## 2. Pure-ℕ abc Cases 1/2

**Bridge.** ε=1/q in c ≤ K_ε·rad(abc)^{1+ε} gives c^q ≤ K_ε^q·rad^{q+1};
taking a natural K ≥ max(1, K_ε): **c^q ≤ K^q·rad(abc)^{q+1}** for coprime
positive a+b=c. (The variant c^q ≤ K·rad^{q+1} only renames K^q ↦ K;
constants below follow Jay's K^q form, matching his displays.)

**Case 1 (n≥4), q=20.** Premises c·x > rad·y^{n−3}, rad < x²y³,
x^n < 2y^{n−1}. Chain: y^{q(n−3)} < K^q·rad·x^q < K^q x^{q+2} y³; raise
to n using x^{(q+2)n} < 2^{q+2}y^{(q+2)(n−1)}:
y^{E(q,n)} < 2^{q+2}K^{qn}, E(q,n) = qn(n−3) − 3n − (q+2)(n−1), with
E(q,4) = q−18.

| q | n=4 | n=5 | n=6 | n=7 | n=8 |
|---|---|---|---|---|---|
| 18 | 0 | 85 | 206 | 363 | 556 |
| 19 | 1 | 91 | 219 | 385 | 589 |
| 20 | 2 | 97 | 232 | 407 | 622 |
| 21 | 3 | 103 | 245 | 429 | 655 |

q=20: E = 20n²−85n+22 (identity checked n=4..49); n=4 gives
y² < 2²²K⁸⁰ ✓ (Jay's display). n≥5: y^{20n²−85n} < y^E < 2²²K^{20n}
≤ (2²²K²⁰)^n, so y^{20n−85} < 2²²K²⁰ by contrapositive of pow
monotonicity in ℕ (no real n-th roots needed); 20n−85 ≥ 15 and y≥3
bound n, and y¹⁵ ≤ y^{20n−85} bounds y ✓. **Nuance: q=19 also works
arithmetically** (E=1 at n=4, y < 2²¹K⁷⁶) but E/n is not integral-clean
for n≥5; q=18 fails (E=0 at n=4). So q≥19 is necessary for this route,
q=20 is the clean choice, not the minimum. (Consistent with Round 2's
"only ε<1/20 needed" being slightly lossy: ε=1/19 also suffices here.)

**Case 2 (n=3, m≥6), q=12.** Premises 4x²c > rad·u, rad < 3x³u,
u² > 3x^{m−1}. Chain: u^q < (4K)^q x^{2q} rad < 3(4K)^q x^{2q+3}u, so
u^{q−1} < 3(4K)^q x^{2q+3}; squaring and using u^{2q−2} > 3^{q−1}x^{(m−1)(q−1)}:
3^{q−1}x^{E(q,m)} < 9(4K)^{2q}, E(q,m) = (m−1)(q−1) − (4q+6), E(q,6)=q−11.

| q | m=6 | m=7 | m=8 | m=9 | m=10 |
|---|---|---|---|---|---|
| 11 | 0 | 10 | 20 | 30 | 40 |
| 12 | 1 | 12 | 23 | 34 | 45 |
| 13 | 2 | 14 | 26 | 38 | 50 |

q=12: 3⁹x^{11m−65} < (4K)²⁴ ✓ (Jay's display; identity
11(m−1)−54 = 11m−65 checked m=6..49); 11m−65 ≥ 1 and x≥2 bound x and m.
**q=12 is the minimal integer for this route** (q=11 gives E=0 at m=6).

**g | 4 and g by x mod 4.** A=(x−1)u², B=3x+1, C=4x^m, A+B=C,
g=gcd(A,B,C)=gcd(B,C); gcd(3x+1,x)=1 forces gcd(B,C)=gcd(3x+1,4).
Verified x=2..1999, m∈{5,6,13}: g=1 (x even), g=4 (x≡1 mod 4),
g=2 (x≡3 mod 4) ✓ exactly as Jay stated.

**Radical bound rad(abc) ≤ x(x−1)(3x+1)u/g < 3x³u** (a=A/g etc.).
The "direct check" needs this allocation (rad(b) ≤ (3x+1)/g, and
rad(a)·rad(c) ≤ x(x−1)u by cases; rad(abc) ≤ rad(a)rad(b)rad(c) always,
no coprimality needed):
- g=1, x even: rad(c)=rad(x)≤x, rad(a)≤(x−1)u.
- g=2, x≡3 (4): rad(c)=2rad(x)≤2x, rad(a)≤((x−1)/2)u (x−1 even, u odd).
- g=4, x≡1 (4): rad(c)=rad(x)≤x, rad(a)≤(x−1)u.

Verified: 30,000 random standalone trials (x≤500, m≤15, u odd ≤2·10⁶,
g|(x−1)u²) — bound holds, worst lhs/rhs = 1.0000 (bound is attained,
e.g. at both actual solutions, see below); allocation
rad(a)rad(c) ≤ x(x−1)u on 20,000 further trials. No general radical
helper needed ✓, but the g=2 case genuinely needs the ((x−1)/2)u
refinement — the naive rad(a)≤(x−1)u, rad(c)≤2x would overshoot by 2×.

**Premise chains and constituents, random/solution data.**
- Case 1 chain: 21,265 random premise-satisfying abstract instances →
  all conclusions (including y²<2²²K⁸⁰ at n=4, y^{20n−85}<2²²K²⁰ at n≥5) ✓.
- Case 2 chain: 17,781 instances → u¹¹<3(4K)¹²x²⁷ and
  3⁹x^{11m−65}<(4K)²⁴ ✓.
- Case 1 rad(abc)<x²y³ standalone: 20,000 random (x<y, n<m) trials ✓.
- x^n<2y^{n−1} given x^{m−1}<R_n(y): 14,054 premise instances ✓.
- u²>3x^{m−1} algebraic step (4x^m−(3x+1) > 3(x−1)x^{m−1}
  ⟺ x^m+3x^{m−1}>3x+1): x=2..199, m=6..19 ✓.
- 4x²c>rad·u step: c/rad ≥ 4x^{m−1}/((x−1)(3x+1)u) and
  16x^{m+1}>(3x+1)(x−1)u² since (x−1)u²<4x^m and 4x>3x+1 ✓.
- Actual solutions as Case-2 triples (x=2, g=1): m=5: (a,b,c)=(121,7,128),
  rad=154 = bound, 4x²c=2048 > rad·u=1694, u²=121 > 48; q=12 abc needs
  K ≥ 0.5463 (float diagnostic, so K≥1 is fine). m=13: (a,b,c)=(32761,7,32768),
  rad=2534 = bound, 4x²c=524288 > rad·u=458654, u²=32761 > 12288;
  q=12 abc needs K ≥ 6.7297 on this triple.

## 3. Finite-check feasibility in Lean kernel (Python estimates only)

Per Jay's update: m=13 decide over x∈[3,512] (510 values; x=2 is 8191),
Nat.sqrt square test. Sizes: max S(512) is 111 bits / 34 digits,
√S is 56 bits / 17 digits. All cases: m=5: 3 values, S≤11 bits;
m=7: 7, ≤21; m=9: 12, ≤32; m=11: 127, ≤73; m=13: 511 (510 excl. x=2), ≤111.

Python benchmark (this machine; treat as order-of-magnitude):
- all 660 checks: 0.93 ms/sweep, 1.41 µs per x;
- m=13, x=3..512, direct isqrt test: 0.83 ms/sweep, 1.63 µs per x;
- worst single check (m=13, x=512, Horner+isqrt+square): ~1.6–3.5 µs
  across runs (timing noise at this scale).

Kernel estimate (no Lean run by me): per x the work is ~13 Horner
multiply-adds on ≤111-bit numbers (or a pow-sum), one Nat.sqrt of a
111-bit number, one 56-bit square and compare — tens of small bignum
operations, ~510 values for m=13, 660 total. Lean's kernel has special
support for Nat literals and basic Nat operations, so even at a
pessimistic 10–100× Python per-operation overhead this is well under a
second to a few seconds of kernel reduction. **The arithmetic is not the
risk; the formulation is.** Recommendations:
- Single Bool `decide` over a list/range with S in closed polynomial
  (Horner) form + a reflection bridge lemma, rather than
  `interval_cases` (510 goals) + `norm_num` per goal (elaboration and
  proof-term size dominate), and rather than deciding through a
  `Finset.sum` repunit definition (kernel unfolding of Finset/Multiset
  machinery per x is the one formulation that could actually hurt).
- Rewrite repunit to the explicit polynomial first, then decide.
- Explicit sqrt certificates (t²<S<(t+1)² per x) are a fallback:
  ~660 lines, each a ≤111-bit Nat comparison — kernel-trivial but
  source-bulky; only if the Bool-decide bridge proves awkward.

**Prefilter verdict (exact).** For m=13, x=3..512, S(x) mod p is a
quadratic residue for *every* x and each p∈{3,5,7,11,13}:
survivors 510/510 = 100.00% per prime and combined; **elimination 0%**,
not ~96%. (The heuristic density Π(#QR mod p)/p = 48/715 ≈ 6.71%
survival assumes equidistribution of S(x) mod p, which fails completely
here.) Mechanism, verified residue-by-residue: x≡1 mod p gives
S=4·13−3=49=7²; for p∈{3,5,7,13}, p−1∣12, so x≠1 gives x¹²=1 and
Σ_{i=0}^{12}x^i = 1, hence S≡1 mod p; for p=11, x≠1 gives
Σ=1+x+x², S=4x²+4x+1=(2x+1)² mod 11. (Same phenomenon: S≡1 mod 8 for
all odd m, so mod 8/16/64 prefilters eliminate 0/660 across all cases;
mod 3 eliminates only 43/660, all from m≠13.)
Working alternative, exact counts x=3..512: mods (17,): 360 survive
(29.41% elim); (17,19): 246 (51.76%); (17,19,23): 154 (69.80%);
(17,19,23,29): 80 (84.31%); (17,19,23,29,31): 54 (89.41%).
But Python timing says the prefilter *slows* the sweep (2.89 vs
1.63 µs/x, since S is computed before modding; in Lean one could mod
x first, but the 5-prime QR bridge lemmas remain). **Recommendation:
no prefilter; 510 direct Nat.sqrt tests.** Only if main agent's Lean
benchmark shows Nat.sqrt kernel reduction is unexpectedly expensive
should the 17..31 set be used — never the 3..13 set.

## Caveats

- This is numeric/symbolic verification, not proof: identities and
  coefficient formulas were checked exactly on finite ranges
  (r≤24, k≤12, etc.) and the derivations above are the reconstructed
  proof steps, but Lean formalization still has to carry them.
- Random premise tests verify the inequality chains as implications;
  they do not test abc itself (K is existentially quantified there).
- Timing numbers are Python on this machine, single runs at µs scale;
  kernel feasibility is an operation-count estimate. Main agent's Lean
  benchmark is the deciding evidence.
