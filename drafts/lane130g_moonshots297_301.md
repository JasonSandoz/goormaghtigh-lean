# lane130g — novel ideas 297–301: 297 LIVE_FEASIBLE, 298–301 KILLED

**Verdict first: closes=0, delta_paid=t9 only, C19 span 5/6,
promotions=0, judgement ~86%/~60% unchanged. H2 OPEN.**
297 is a feasibility result for consuming moonshot265 (sieve
density), not a closure. 298–301 killed in searched spaces.
Test `drafts/lane130g_moonshots297_301.py`, log EXIT:0, 54.9s.
No commit/push/local Lean/Magma; only `drafts/lane130g_*` written.
Head at start `58a1236`; shared tree moved during run, disjoint scope.
Equation: x²+x+1=R₃₈(y), C19: X²=f(y)=1+4(y+…+y³⁷), genus 18,
kerDim=6 (GRH=1, isoUsed=0 solve121 export), known span 5/6,
gap c5+c6=1 (indices 4,5).

Novelty greps over `drafts/*moonshot*.md`+theories{,2} (excl. lane130g):
`coset-density` 0, `multiplicative cyclotomic` 0, `cyclotomic-unit
orbit` 0, `binomial u`/`u=y^k` 0, `1 mod 57` 0. Parallel collision
caught and dropped: Gal(f₁₇/f₁₈) was lane130e #290, replaced by 298.

## 297 — MW-sieve coset-density feasibility (265 consumption): LIVE_FEASIBLE

Mechanism: 265 kills missing coset at p=7, leaving points in
Γ+2J(Q) (mod GRH kernel ID). Consumption needs a sieve with teeth:
for aux primes ℓ≤300 (60 used, ℓ∉S, g separable, β unit), compute
Λ_ℓ(known span, 32 classes) vs μ_ℓ(residue disks of C19 mod ℓ,
incl. Weierstrass + both infinity branches) exactly as in 265
(β from solve121 export, asserted isoUsed=0/kerDimUpper=6).
Survival fraction = disks with μ_ℓ∈Λ_ℓ(known) / all disks.
Pre-registered: LIVE_FEASIBLE iff product over ℓ<10⁻³ with known
disks surviving; else KILLED.

Result: **product survival = 1.747e-07** over 60 primes;
known disks (y=0: μ=Λ(d0) asserted, ∞) survive 60/60;
missing coset killed 32/32 at ℓ=7 (reproduces 265);
per-prime survival 0.58–0.97 (first: ℓ=5:0.800, 7:0.714,
11:0.889, 17:0.583, 29:0.958). Heuristic independence across ℓ
is assumed for the product — this is a density/feasibility audit,
not a sieve proof. Ceiling: delta_class/GRH, saturation, Coleman
annihilator, cond2 re-pointing at Γ+2J(Q) cosets all still owed.
Next step if integrator pursues: formalise Γ_ℓ+2J(F_ℓ) image
sieve; density says ~21 primes ℓ≤100 already give ~10⁻⁴.

## 298 — Binomial u-first producer u=y^k+c at C19: KILLED

Mechanism: Mumford divisor with u=y^k+c, k≤18, |c|≤2000, c≠0,
iff α=f mod u is a square in Q[y]/(u). Screen exact: root r of u
mod p (p≤500) forces f(r) square mod p (v(θ) integral since
v(θ)²=f(θ), θ root of monic u; reduce at prime above p with
θ↦r). Marked-residue sieve over all (p,k).
Result: **tested=72000, survivors=[]**. Calibration u=y (c=0,
excluded) unmarked at all p (f(0)=1). Mutation coeff 4→5 at
root y=1 killed at p=11,19,29,41,47 (screen discriminates).
Disjoint from monomial-v 263 and v-first arms (u-first, binomial).

## 299 — Multiplicative cyclotomic orbit y=r·ζ_d: KILLED

Mechanism: y=rζ_d, r∈Q height≤30, φ(d)≤18 (d≤60), f(y) square in
Q(ζ_d) ⇒ trace divisor deg φ(d). Distinct from additive a+bζ_d
(259/262): multiplicative ray. Screen: 10 primes p≡1 mod d, all
embeddings, f(y) must be QR mod p (p∤denominator, unramified);
survivors exact-checked (rational square d≤2; factor X²−f(y) over
Q(ζ_d) d>2).
Result: tested=39960, screen survivors 183, **exact hits only
orbit r=±1**: (d,r)=(5,1),(7,±1),(10,−1),(14,±1) — known orbit
divisors (D5/D7/D14 family), no |r|≠1 hit. KILLED in box.

## 300 — Φ₁₉/Φ₃₈ prime-divisor squeeze: KILLED

Mechanism: R₃₈=(y+1)Φ₁₉(y)Φ₃₈(y), factors pairwise coprime up to
19 (258). For a solution, prime q≠19 dividing B=Φ₁₉(y) has
ord_q(y)=19 ⇒ q≡1 mod19; q|C=Φ₃₈(y) ⇒ q≡1 mod38; inert
q≡2 mod3 must occur with even exponent in each factor (Eisenstein
norm, factor-separate). Also B≡C≡1 mod3 always, so prime B⇒
B≡1 mod57, prime C⇒C≡1 mod114 automatically. Squeeze claim:
B,C forced composite for even y≥4. Census y even≤200, trial
division to 10⁵ + isprime.
Result: **KILLED**: y=10 gives B,C both prime (<2⁶⁴, deterministic)
and allowable (≡1 mod57/114); 20 prime examples y≥4 listed in log
(large ones probable-prime only, y=10 suffices). Order-condition
violations=0/100 (census confirms mechanism); inert-odd-exponent
excludes 57/100 even y≤200 as solutions (sieve stat, not squeeze).
LTE: v₁₉(Φ₁₉(y))=1 exactly when y≡1 mod19 (10 checks).
Mutation Φ₁₈ prime divisors fall outside allowable set.

## 301 — Cyclotomic-unit orbit y=±ζ_d^a(1−ζ_d)^e: KILLED

Mechanism: d prime≤37, e∈{±1,±2}, a<d−1, f(y) square in Q(ζ_d)
⇒ trace divisor. Same embedding screen (10 primes) + exact factor
check + principal classification.
Result: tested=1472, one exact hit (d,e,a,sgn)=(3,−2,1,+1):
y=ζ₃/(1−ζ₃)²=−1/3 rational ⇒ trace divisor principal
(div(Y+1/3)), degenerate, coords 0. **No genuine hit. KILLED.**

```
297 used=60 known_disk_ok=60/60 prod_survival=1.747e-07 miss_killed_at_7=32/32 verdict=LIVE_FEASIBLE
298 tested=72000 survivors=[] verdict=KILLED
299 screen_survivors=183 exact=orbit_r_pm1_only verdict=KILLED
300 order_violations=[] inert_excluded_y=57/100 prime_y10_B_C=1 verdict=KILLED
301 tested=1472 exact=[principal_y_rational] verdict=KILLED
RESULT lane130g 297=LIVE_FEASIBLE prod=1.747e-07 298=KILLED 299=KILLED 300=KILLED 301=KILLED closes=0 delta_paid=t9_only spanC19=5/6 promotions=0 EXIT:0
```

## Friction

- Parallel-lane collision: Gal(f₁₇/f₁₈) drafted as 298, lane130e
  #290 landed it first; replaced with binomial-u. Rule: grep
  `drafts/lane130[a-j]*.md` headings before finalising mechanisms,
  not just moonshot corpus.
- 297 y=0 norm sign: prod(−1/z_j)=1/g_i(0), extra (−1)^d factor
  caught by d0 calibration assert at p=7. Calibration asserts pay.
- 299 first screen (3 primes, no exact check) gave 183+ false
  survivors incl. f(r)<0 rational cases; 10 primes + exact
  rational/algebraic check required. Rule: embedding screens must
  ship with exact survivor adjudication in the same script.
- 300 first draft claimed inert primes absent from B/C (wrong:
  even exponent, and only conditional on solution); census at
  arbitrary y exposed it. LTE v₁₉=1 not v₁₉(y−1)+1.
- 301 hit was principal (y rational); producer screens over field
  points must classify y∈Q / trace-principal degeneracies.
