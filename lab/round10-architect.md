# Round 10 — Proof Architect: BGK Pade / Banwait port / H2 moves architecture

Design only. No Lean checks run this round. Sources: Jay roadmap
(jay-roadmap-pade-banwait-h2.md), BGK TAMS 2020 PDF (Bennett–Gherga–Kreso,
math.ubc.ca/~bennett/BeGhKr-TAMS-2020.pdf, read directly), Banwait
arXiv:2604.09808v2 abstract/paper text, Mathlib grep in the TauCeti checkout
(grep only), tree files lab/tree/R1.lean, R1.H1.R2.lean, R1.H2.R2.lean.
Notation: R_M(a) = R_N(b), a smaller base / longer length M, b larger base /
shorter length N. Tree letters are flipped: tree x = b, tree y = a, tree n = M.
Calibration: runge2 = 1025 lines (polynomial-coefficient machinery),
fencepost = 379, gap2 = 235. Checker: Mathlib-only, no double-quote char,
standard three axioms, ~30 min, Lean v4.33.1 pin.

## 0. Headline corrections to the roadmap shorthand

1. **a ≤ 39 is not Prop 2.1 alone.** BGK §2 (Prop 2.1) only produces the small
   linear form Λ. The bound a ≤ 39 (their x < 40, case n=3, d=2, n₀=1) is
   §5.1, using Props 3.2 (lower bound on |Q₁| via determinant), 3.3 (upper
   bound, m₀ ≥ 96), 3.4 (upper bound, m₀ ≤ 95), the δ-integral bound (43),
   m₁ = ⌈2m₀/7⌉, m₂ = m₀ + m₁ — **and it has exceptions**: §5.1 concludes
   a < 40 unless m₀ = 4 (M = 9, 40 ≤ a ≤ 108) or m₀ = 18 (a = 40, M = 37),
   both then checked to have no solutions. Any formalization plan that
   budgets only for Prop 2.1 underestimates by roughly a factor of three.
2. **The exact constant 39 is not sacred.** The leaf shape is identical for
   any explicit bound B (a ∈ [3, B] fixed-base equations in one ∀-leaf).
   BGK constants (0.031, 2.477, 14.95^m₁, the m₀ = 96 split) are optimized;
   formalizing them verbatim forces real-power/e/π numerics. Architect
   recommendation: **re-derive with crude rational constants targeting
   a ≤ 64 or a ≤ 100**, gated on Pure/Computational verifying the crude
   version closes, before any Lean. This trades a larger leaf range (free)
   for much cheaper numerics.
3. **d = 2, n₀ = 1 collapses the Λ half to elementary algebra** (§1.1 below):
   no series, no MVT, no A_k(d) machinery. The hard half is entirely the
   second linear form δ (Pade identity + tail bound + Q₁ upper bound +
   determinant parity).
4. **Banwait port is probably redundant**: research-record L317 already
   records R1.H1.R2.H1 as a 484-line full Ramanujan–Nagell formalization on
   main. Port only after a duplication audit shows that file is absent,
   unaccepted, or unusable; otherwise extract template value only (§2).

## 1. BGK Pade formalization architecture

### 1.1 The d = 2, N = 3 specialization (do this; defer general d)

H1: N = 3, M = 2m₀ + 1 odd ≥ 5, so d = gcd(M−1, 2) = 2, n₀ = 1,
R_M(a) = b² + b + 1, a < b. Set α = √((a−1)/a) ∈ ℝ (Real.sqrt, no rpow).

Λ half, elementary: P = 2a^m₀, Q = 2b + 1, Λ = P − αQ. Conjugate product:
P² − α²Q² = [4a^(2m₀+1) − (4(b²+b+1) − 3)(a−1)] / a = (3a + 1)/a,
using (a−1)R_M(a) = a^M − 1. Hence Λ > 0 and
Λ = (3a+1) / (a(P + αQ)) ≤ (3a+1)/(2a^(m₀+1)) — in fact Λ ≍ 3/(2a^m₀).
This replaces BGK §2 (A_k series, B_j bounds, MVT, C(n₀,d) integrality for
n₀ = 1) with ~40 lines of field_simp/nlinarith/Real.sqrt algebra. Note
pell1.lean already contains the same Pell identity in integer form
((a−1)X² − 4aY² = −3a−1); reuse its statement shape.

δ half (the real work): off-diagonal Pade to √(1+z) at z = −1/a, degrees
m₁ = ⌈2m₀/7⌉ (or a cruder choice, §0.2), m₂ = m₀ + m₁:
  P_{m₁,m₂}(z) = Σ_{k=0}^{m₁} binom(m₂, k) binom(m₁ + 1/2, m₁ − k) z^k
  Q_{m₁,m₂}(z) = Σ_{k=0}^{m₂} binom(m₁, k) binom(m₂ − 1/2, m₂ − k) z^k
(BGK eqs. after (19), signs/conventions to be re-verified against the PDF
during implementation — the extracted text mangles binom arguments.)
Scaled integer forms: Q₁ = a^m₂ C(m₂,2) Q(−1/a),
C₀P₁ = a^m₂ C(m₂,2) P(−1/a) with C(k,2) = 2^(k + v₂(k!)),
δ = C₀P₁ − αQ₁ = a^m₂ C(m₂,2) (P(−1/a) − αQ(−1/a)).

### 1.2 Components, estimates, risks (d = 2)

| # | component | lines | checks | risk / Mathlib gaps |
|---|---|---|---|---|
| A | Setup: repunit bridge, α, Λ exact conjugate bound, Q ≤ 2b+1 ≤ c·a^(m₀+1/2)-free form Q² ≤ 5a^(2m₀+1)-style integer bounds | 80–130 | 1–2 | Low. Real.sqrt_sq, div bounds. Avoid √(a) comparisons; keep everything squared where possible. |
| B | C(k,2) = 2^(k+v₂(k!)): bounds 2^k ≤ C(k,2) < 4^k (v₂(k!) < k), monotonicity C(m₁,2) ∣ C(m₂,2), integrality of scaled Pade coefficients: C(m₂,2)·binom(m₁±1/2, k) ∈ ℤ for k ≤ m₂ (Chudnovsky) | 150–250 | 3–5 | Medium. Define P₁, Q₁ directly as ℤ sums with explicit integer terms if a closed form exists; else prove termwise integrality via padicValRat/multiplicity of binom(m₁−1/2,k) = odd double-factorial / (2^k k!). Ring.choose API exists (RingTheory/Binomial.lean; runge2 already used Ring.choose lemmas) but half-integer valuation lemmas do not. |
| C | Pade identity + tail bound: P(z) − Q(z)√(1+z) = R(z), bound \|R(−1/a)\| hence \|δ\| ≤ 0.031-style (or crude constant) | 300–500 | 5–9 | **Highest risk.** Three routes below. |
| D | Q₁ upper bound (BGK Prop 3.4 term-ratio route; avoid Prop 3.3 saddle/M(α,x)/e if the crude-constant redesign allows) | 150–250 | 3–5 | Medium-high. Term ratio f(k+1)/f(k) analysis, geometric tail sum over ℤ-indexed Finset, sign changes at k = m₁. Prop 3.3 as written (r(α,u), M(α,x), e^(α+1)) is +150–250 lines of real analysis — design goal is to kill it via §0.2 or a case split m₀ ≷ c·a. |
| E | Determinant: \|Q₁Λ − δQ\| = \|PQ₁ − C₀P₁Q\| ≥ 2a^m₀ | 100–200 | 2–4 | Medium. See parity argument below; needs Q₁ odd. |
| F | Lower bound assembly (Prop 3.2 algebra): \|Q₁\| ≥ c·a^(2m₀) from E + Λ bound + Q bound + δ small | 80–150 | 2–3 | Low-medium. Pure real-inequality bookkeeping; keep constants rational. |
| G | Parameter choice + numerics: m₁ = ⌈2m₀/7⌉ inequalities, case split (BGK: m₀ ≥ 96 via 3.3, m₀ ≤ 95 via 3.4 + short computation), derive a ≤ B | 200–400 | 4–7 | High fiddliness if BGK constants kept; medium with crude redesign. Finite sub-checks (m₀ ≤ 95 range) must be monotone/ratio arguments, not decide over m₀ with real powers. |
| H | Exceptions + leaf assembly: (a,M) = (40,37) finite check; M = 9 exception discharged or leafed; reduction main | 80–160 | 2–3 | Low. (40,37): b²+b+1 = R₃₇(40), b ≈ 40^18; Nat.sqrt interval decide+kernel on ~10^28 numerals, or a mod argument. M = 9: either include runge2 case39 machinery (+~300 lines, self-contained file) or leaf it (recommended, §1.4). |

**Total d = 2: ~1150–2050 lines, 22–38 checks.** Honest central estimate
~1600 lines / ~28 checks — i.e. about 1.6× runge2. Checker time: no large
decide except H; elaboration of real-analysis sums is the cost, well inside
30 min if imports are plain Mathlib. The binding constraint is proof-search
checks, not checker minutes.

Component C routes, ranked:
- **C1 Power-series tail (recommended).** Formal power series for √(1+z)
  with coefficients Ring.choose (1/2) k; (Σ)² = 1 + z via Ring.choose
  convolution (add_choose_eq in Mathlib; runge2 centralBinom_convolution is
  a local precedent for this exact manoeuvre). Show coefficients of
  Q(z)·√(1+z) − P(z) vanish through degree m₁+m₂ (Chu–Vandermonde for
  Ring.choose), get explicit tail coefficient formula r_j, bound
  Σ_{j>m₁+m₂} |r_j| a^(−j) geometrically. **Gate: Pure must supply the
  explicit r_j formula and a bound with enough decay** — crude tail bounds
  lose the saddle factor M(α,x)^(−m₁) that makes δ small at m₁ = 2m₀/7
  (C(m₂,2) ≈ 4^m₂ vs a^m₁ alone does not close at a = 40); the decay must
  come from small tail coefficients. If r_j bound is too weak, raise m₁/m₀
  ratio (toward 1/3–2/5) and accept larger B.
- **C2 Integral identity (BGK eq. 22).** δ = C(m₂,2)/(π a^(m₁+1)) ·
  ∫₀¹ v^(m₂+1/2)(1−v)^(m₁−1/2)/(1−(1−v)/a)^(m₂+1) dv (sin(π/2) = 1).
  intervalIntegral API exists (MeasureTheory/Integral/IntervalIntegral,
  norm_integral_le_of_norm_le), Beta integral exists
  (Analysis/SpecialFunctions/Gamma/Beta.lean, betaIntegral_eq_Gamma_mul_div,
  complex-valued). But proving the identity from explicit P/Q sums requires
  termwise Beta expansion of (1−(1−v)/a)^(−(m₂+1)) plus Γ(1/2) = √π
  bookkeeping — likely 400–600 lines and π enters the constants. Worse
  than C1.
- **C3 Contiguous recurrence in m₁.** Three-term recurrence for approximants
  with m₂−m₁ fixed; error multiplies by explicit factor. Coefficient-wise
  binom identities; plausible 200–350 lines but the recurrence coefficients
  and initial cases need Pure to derive cleanly first. Keep as fallback.

Component E parity argument (cheaper than BGK Lemma 3.1 general ord_p):
a^m₀ ∣ PQ₁ (P = 2a^m₀) and a^m₀ ∣ C₀P₁Q (C₀ = a^m₀·C(m₂,2)/C(m₁,2), ratio
integral by B). Divide by a^m₀: det/a^m₀ = 2Q₁ − (C(m₂,2)/C(m₁,2))P₁Q.
v₂(C(m₂,2)/C(m₁,2)) = m₀ + v₂(m₂!) − v₂(m₁!) ≥ m₀ ≥ 2, Q = 2b+1 odd.
So if **Q₁ is odd**, det/a^m₀ ≡ 2 (mod 4), hence |det| ≥ 2a^m₀. The whole
component reduces to: Q₁ odd. BGK Lemma 3.1 proof asserts ord₂(Q₁) = 0;
formalize via the explicit ℤ-sum for Q₁ mod 2 (binom parity / Lucas:
Data/Nat/Choose/Lucas.lean exists in Mathlib). **Gate: Computational/Pure
verify Q₁ odd for the chosen (m₁,m₂) convention on samples before Lean** —
if Q₁ is even under our scaling, rescale by the exact power of 2 and redo
the constant bookkeeping. Mathlib multiplicity API
(NumberTheory/Multiplicity.lean: Nat.emultiplicity_pow_sub_pow,
multiplicity_pow_sub_pow) covers LTE-type valuations in ℤ/ℕ; there is no
ready ultrametric-sum valuation lemma, hence the mod-4 route.

### 1.3 General d: defer

General d (H3 gcd ≥ 2 slice) adds: α = ((a−1)/a)^(1/d) via Real.rpow
(rpow_nat_inv_pow_nat etc., all comparisons harder), C(k,d) = d^k ∏_{p∣d}
p^(ord_p(k!)) with prime-divisor product and Prop 2.2 bound
C(k,d) < (2d log d)^k (log enters), A_k(d) series for Λ (no elementary
conjugate trick — Λ bound needs BGK §2 in full), sin(π/d), ord_p determinant
for every p ∣ d, and Theorem-1-style parameter optimization with the
d ≤ 1112 / d = 6 / d = 30 exceptional computations (§4.2) if a uniform bound
is wanted. Estimate: **+900–1600 lines and +15–25 checks over d = 2**, with
the H3 leaf additionally needing the gcd(M−1,N−1) ≥ 2 hypothesis threaded
through. Not recommended until the d = 2 engine exists and even then only
with a fixed small set of d values (d = 3 for N = 4, M ≡ 1 mod 3) treated
as separate specializations reusing the C1/E skeleton, ~600–900 lines each.

### 1.4 Reduction-file form and exact leaf

Recommended target: the existing step R1.H1.R2.H2 (tree: 3 ≤ y < x, 5 ≤ n
odd, y ∣ x(x+1), x²+x+1 = repunit y n → value ∈ {31, 8191}), i.e. a ≥ 3
already split off from a = 2. BGK then discharges a ≥ B+1 inside main.
One H (bundling the 37-or-more fixed-base equations into a single ∀-leaf;
desk allows 2–4 H defs, one is fine), plus optionally H2 for the M = 9
exception if not discharged in-file. Exact form (tree letters, B = 39 if
BGK constants kept, else the crude B):

  def H1 : Prop :=
    ∀ x y n : ℕ, 3 ≤ y → y ≤ 39 → y < x → 5 ≤ n → Odd n →
      y ∣ x * (x + 1) → x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
      x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

  def H2 : Prop :=   -- only if M = 9 exception leafed rather than proved
    ∀ x y : ℕ, 40 ≤ y → y ≤ 108 → y < x → y ∣ x * (x + 1) →
      x ^ 2 + x + 1 = Goormaghtigh.repunit y 9 →
      x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

  theorem main : H1 → H2 →
      OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H1_R2.H2

Notes: (i) with crude B, H1 range is y ≤ B and H2 range adjusts to whatever
exceptions the crude derivation leaves — Pure must state them exactly.
(ii) If instead targeting R1.H1 directly (bypassing R2), leaves are
H1 = a = 2 Ramanujan–Nagell leaf (identical to R1.H1.R2.H1) and
H2 = a ∈ [3, B] as above: 38 fixed bases at B = 39, but this duplicates
the existing R2 split — not recommended. (iii) The a ≤ B hypothesis is
discharged inside main by components A–H; it must not appear as an H.
(iv) Chunking for implementation (scratch, then one assembled file):
bgk1 = A+B, bgk2 = C, bgk3 = D+E, bgk4 = F+G+H; each ≤ ~600 lines,
assembled reduction file ~1600–2200 lines single file (sibling imports not
in evidence; keep self-contained per round-9 finding).

## 2. Banwait port architecture

Facts (arXiv:2604.09808v2): complete sorry-free Lean4+Mathlib proof of
x² + 7 = 2^n solutions (n,x) ∈ {(3,±1),(4,±3),(5,±5),(7,±11),(15,±181)};
v2 rewritten directly in R = ℤ[(1+√−7)/2] as QuadraticAlgebra ℤ (−2) 1,
~1800 lines total, Helpers.lean + Basic.lean, Euclidean domain instance
proved by hand (smart rounding for norm N(x+yθ) = x²+xy+2y²), units ±1,
θ, θ′ irreducible, UFD scaffolding. Mathlib side (grep): QuadraticAlgebra
exists (Algebra/QuadraticAlgebra/{Defs,Basic,Int,Integral,...}.lean) with
star, norm as MonoidHom, norm_def, isUnit_iff_norm_isUnit; **no
EuclideanDomain (QuadraticAlgebra ..) instance in Mathlib** — that instance
is Banwait's own contribution and ports with the code. 7-adic LTE: Mathlib
has LTE in NumberTheory/Multiplicity.lean (Nat.emultiplicity_pow_sub_pow,
Int.emultiplicity_pow_sub_pow, multiplicity_pow_sub_pow/add_pow;
padicValNat aliases exist but are deprecated in the current checkout, so
name-at-pin must be checked). LTE in Mathlib is for ℤ/ℕ elements, not for
QuadraticAlgebra elements; wherever Banwait's valuation step lives inside R
it is bespoke code that ports as-is. Verify its exact form during the port
audit; do not assume the Mathlib LTE lemma discharges it.

Port mechanics: concatenate Helpers + Basic into one file (checker:
Mathlib-only import, so the RamanujanNagell.Helpers import must go),
namespace-wrap, strip any double-quote characters / #print / set_option
linter lines, confirm standard-three axioms, check at v4.33.1 pin (their
Mathlib pin is unknown and likely newer — name drift is the main cost, same
reverse-drift caution as round 9: do not modernize names). Bridge to leaf:
tree H1 leaf x²+x+1 = 2^n − 1 (5 ≤ n odd) ⟺ (2x+1)² + 7 = 2^(n+2);
RN solutions with n+2 ∈ {7, 15} give (x,n) = (5,5), (90,13). Bridge
40–80 lines. **Estimate if needed: 1850–1950 lines assembled, 3–8 checks**
(1 hygiene/pin check, then drift repairs; no new mathematics).

Value audit (do first, zero Lean): research-record L317 says R1.H1.R2.H1
is already a 484-line full RN formalization on main, and H2 a = 2 is
already eliminated elementarily in tree R1.H2.R2 (elim_base_two_even).
So the port's marginal value is: (a) insurance if the 484-line file is not
actually accepted/available, (b) template extraction. **Recommendation:
no port until the duplication audit fails; budget 0 checks now.**

Template reuse for a ∈ {3..39}: honest assessment — low. For fixed a the
relevant ring is ℤ[√(−(a−1)(3a+1))] (discriminant from the Λ conjugate
product (3a+1)/a), and the argument needs: ring of integers (half-integer
issue depends on discriminant mod 4), class number 1 or explicit ideal
factorization, units, splitting of primes dividing a, and a valuation/LTE
step whose prime varies with a. Euclidean-domain-by-rounding works only
for very small discriminants; most a in 3..39 will not be Euclidean, some
not class-number-1. Reusable skeleton: QuadraticAlgebra setup, norm/star
API usage, UFD-power-association pattern, leaf bridge — maybe 300–500
lines of scaffolding, 20–30% of a per-a proof. Per-a cost where the math
works at all: **500–2000 lines, 10–30 checks each**, bespoke. This is not
a batch template; treat each a as its own project gated on Pure verifying
class number / local obstructions first. (Skolem p-adic / Strassmann
routes have essentially no Mathlib infrastructure — worse.)

## 3. H2: a = s² + 1 exact statement; Richaud–Degert cost

Math (verify in Pure, but derivation is short): H2, M = 2k even, k ≥ 2,
a = s² + 1, s ≥ 1, R_{2k}(a) = b² + b + 1. Then
s²(2b+1)² = 4a^(2k) − 4 − 3s², i.e.
(2a^k − s(2b+1))(2a^k + s(2b+1)) = 3s² + 4.
First factor positive (squares differ by 3s²+4 > 0) and ≥ 1, so
2a^k + s(2b+1) ≤ 3s² + 4. But a^k = (s²+1)^k ≥ (s²+1)² = s⁴ + 2s² + 1
(k ≥ 2), so 2a^k ≥ 2s⁴ + 4s² + 2, exceeding 3s² + 4 by 2s⁴ + s² − 2 ≥ 1.
Contradiction, all even M ≥ 4, no parity condition on a needed (in tree
H2, a = y even forces s odd, a ≥ 10, but the proof does not need it).
Not in tree files or record (grep: no s²+1 exclusion) — apparently new,
but main-agent should confirm against the full main tree before filing.

Exact tree-form leaf strengthening (target step R1.H2.R2.H2; same shape
works for R1.H2.R2.H1 with n = 4; bundle both only if filing a fresh
R1.H2 reduction, which duplicates R2 — prefer per-leaf or fold into the
next H2 file):

  def H1 : Prop :=
    ∀ x y n : ℕ, 4 ≤ y → Even y → 6 ≤ n → Even n → y < x →
      y ∣ x * (x + 1) → (∀ s : ℕ, y ≠ s ^ 2 + 1) →
      x ^ 2 + x + 1 = Goormaghtigh.repunit y n →
      x ^ 2 + x + 1 = 31 ∨ x ^ 2 + x + 1 = 8191

  theorem main : H1 →
      OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R2.H2

Estimate: proof core 25–40 lines (repunit closed form, factor identity,
nlinarith/omega finish); standalone reduction file with repunit API
60–90 lines, 1–2 checks; marginal cost inside an existing H2 file
25–40 lines, 1 check. Cheap; do it, but as a rider on the next H2
submission, not a standalone PR, unless desk values small strengthenings.

Richaud–Degert (D = a − 1 = s² ± 1, s² ± 2, s² ± 2s; explicit fundamental
unit ε; X² − DY² = 3D + 4 with X = 2a^k in finitely many recurrence
sequences u_r = αε^r + ᾱε̄^r; p-adic valuation growth vs u_r = 2(D+1)^k):
Mathlib has Pell.lean (fundamental solution existence/uniqueness for
x² − Dy² = 1) — that is the only ready piece. Missing: generalized Pell
X² − DY² = c solution classification via associates in ℤ[√D] (order vs
ring of integers when D ≡ 1 mod 4), explicit fundamental unit minimality
for RD families, recurrence closed forms, LTE/valuation growth for u_r
(Mathlib LTE is ℤ/ℕ-only; u_r valuation needs bespoke recurrence LTE).
**Cost if the math closes for one family: 1200–2500 lines, 20–40 checks,
high risk**; per additional family +400–900 lines reusing scaffolding.
Gate entirely on Pure producing a complete valuation argument with
explicit constants; zero Lean budget until then. This is a research
project comparable to BGK d = 2, for a thinner slice (RD bases only).

## 4. Queued Lean checks for next round (do not run now)

Pre-Lean gates (no checks): G1 Pure/Computational crude-constant BGK
redesign (§0.2): explicit B, m₁ choice, exception list, tail-coefficient
formula + bound for C1, Q₁-odd sample verification. G2 Banwait duplication
audit vs R1.H1.R2.H1 484-line file. G3 a = s²+1 subsumption check on main.

Queued checks, in order, each: lake env lean <file> > <file>.log 2>&1;
then independently grep log for error and sorry; confirm axioms line is
exactly the standard three; wc -l the file. Scratch pin first, v4.33.1
port-check only on assembled files.

1. bgk1.lean (A+B: Λ conjugate bound, C(k,2) bounds/integrality,
   Q₁/P₁ ℤ-sum definitions) — budget 3 checks.
2. bgk2.lean (C1: power-series Pade identity + tail bound, δ bound
   statement as in G1) — budget 5 checks. Highest-risk chunk; if C1 tail
   bound fails to close at G1 constants, stop and return to Pure rather
   than burning checks.
3. bgk3.lean (D+E: Q₁ upper bound, Q₁ odd, determinant ≥ 2a^m₀) —
   budget 4 checks.
4. bgk4.lean (F+G+H: lower bound, parameter numerics, exceptions,
   a ≤ B assembly) — budget 5 checks.
5. Assembled BGK reduction file (parent R1.H1.R2.H2, leaf §1.4) scratch
   check, then v4.33.1 port-check — budget 2 + 2 checks.
6. h2-sq1 rider (a = s²+1 exclusion in next H2 file) — budget 1 check
   (+1 reserve).
7. Banwait: no checks queued unless G2 fails; if queued, hygiene grep
   first (quotes/sorry/native_decide/axioms), then 1 pin check +
   drift-repair reserve 4.

Total queued: 17 BGK scratch checks + 4 assembly/port + 1–2 H2 rider,
contingent on G1–G3. No general-d, no Richaud–Degert, no per-a template
checks queued.
