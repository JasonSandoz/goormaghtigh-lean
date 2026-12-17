# Outside-the-box routes — Goormaghtigh

Dr. Tomás Ibarra. Notation `R_m(x)=1+x+…+x^{m-1}`, `R_m(x)=R_n(y)=N`, `x,y≥2`, `x≠y`, `m,n≥3`.
WLOG `x>y` ⇒ `m<n` (monotonicity in each argument). Existing desk split: H1 = 3 vs odd `n`,
H2 = 3 vs even `n`, H3 = both lengths ≥4. Prior notes used: tube exclusions, genus
`2g=(A−1)(B−1)−(D−1)` (`A=m−1,B=n−1,D=gcd(A,B)`), fixed-gap finiteness, gap-two impossible
(even–even descent already Lean-verified by @jangojangojango — do not redo).
OpenAI manuscript repunit section (lines 3167–3450) skimmed: it is about Nagell–Ljunggren
`R_n(x)=y^q` (perfect powers), **not** `R_m(x)=R_n(y)`. Stealable: factor-gcd computations
(`R_15=R_3·R_5(x^3)` coprime factors, `R_14=(x+1)R_7(x^2)`, `R_12` factors) forcing a small
factor to be `3`-full / a perfect power. Not stealable: the height-inequality machinery
(unverified manuscript, and no Mathlib analogue). Nothing below solves the full conjecture;
each route states exactly what it would prove.

Mathlib status checked by grep in a local Mathlib tree: **no Zsigmondy, no
Catalan/Mihăilescu** (only Catalan numbers), no Baker/linear forms in logarithms, no
Siegel/integral-points API. Present: `orderOf` API, `ZMod`, cyclotomic polynomials
(`Polynomial.cyclotomic`, `cyclotomic_dvd_geom_sum_of_dvd`), Gaussian integers, elliptic-curve
group law (no rank/integral points), `Nat.factorization`, `padicValNat`.

---

## Route 1 — Runge squeeze: length 3 vs fixed odd length (COMPLETE leaves) ★ TOP 1

**Exact statements.**
- (3,5): `R_3(x)=R_5(y)`, `x,y≥2` ⇒ `(x,y)=(5,2)`, `N=31`.
- (3,7): `R_3(x)=R_7(y)`, `x,y≥2` ⇒ no solutions.
- Same method, each fixed odd `n=9,11,…`: finitely checkable, no uniform `n`.

**Proof idea.** `4R_3(x)−3=(2x+1)^2`, so `4R_n(y)−3` must be a square.
For `n=5`: `(2y^2+y)^2 < 4R_5(y)−3 ≤ (2y^2+y+1)^2`, since the differences are
`3y^2+4y+1>0` and `(2y^2+y+1)^2−(4R_5(y)−3)=y^2−2y=y(y−2)≥0`, equality iff `y=2`.
Consecutive squares ⇒ `y=2`, `x=5`. Three lines, no finite check at all.
For `n=7`: `√(4R_7(y)−3)=2y^3+y^2+3y/4+5/8+O(1/y)`. With `P=16y^3+8y^2+6y+5`,
`64(4R_7(y)−3)−P^2=140y^2+196y+39>0` and `(P+1)^2−64(4R_7(y)−3)=32y^3−124y^2−184y−28>0`
for `y≥6`. So `64(4R_7(y)−3)` lies strictly between consecutive squares for `y≥6`;
check `y=2,3,4,5` directly (`4R_7(y)−3=505,4369,21841,78121`, none a square).
General fixed odd `n=2k+1`: sqrt-expansion coefficients are rationals with denominator a
power of 2; clear denominators, squeeze for `y≥Y(n)`, finite check below. This is Runge's
method; it works because `deg R_n` is even. It cannot be made uniform in `n` cheaply:
`Y(n)` and the denominator grow with `n`, and the interesting regime `y=2, n=13` is exactly
where the squeeze bound is useless.

**Missing ingredient.** None for (3,5)/(3,7). Uniform odd `n` = H1 core, untouched.

**Lean.** Pure `nlinarith`/`omega` after expanding `repunit` at fixed length
(`Finset.sum_range_succ` repeatedly or a simp lemma `repunit x 5 = …`), plus
`Nat.lt_succ`/between-squares lemma (`a^2<N<(a+1)^2 → ¬IsSquare N`, easy from
`Nat.sqrt` or `pow_lt_pow_left`). Finite check `y≤5`: `interval_cases` + explicit
between-squares witnesses. No `native_decide` needed. **Effort: hours for (3,5),
~1 day for (3,7).** Genuine desk progress: H1 splits into proved `n=5`, proved-empty
`n=7`, and open odd `n≥9`.

## Route 2 — Structural divisor package (reusable in every branch) ★ TOP 2

Four elementary lemmas, each formalizable, jointly restricting all branches. **Warning
(brute-force caught this):** the naive claim "`p∣R_m(x), p∤m ⇒ m∣p−1`" is **false** for
composite `m`: `R_4(2)=15`, `p=3`, `4∤2`. Correct version uses the order.

**Exact statements.**
- (a) Prime divisor/order: `p` prime, `p∣R_m(x)`, `p∤x` ⇒ `ord_p(x)=d` for some `d∣m`;
  if `d=1` then `p∣m`; else `d∣p−1`, in particular `gcd(m,p−1)>1` or `p∣m`.
  For **prime length** `ℓ`: `p∣R_ℓ(x) ⇒ p=ℓ` or `ℓ∣p−1`.
- (b) Prime-length divisor congruence: `ℓ` prime, `D∣R_ℓ(x)`, `gcd(D,ℓ)=1` ⇒ `D≡1 (mod ℓ)`.
  (Product of primes `≡1 mod ℓ`.) For `ℓ=3`: every divisor of `x^2+x+1` is `3^e·M`,
  `M≡1 mod 3`, `e≤1` (since `v_3(x^2+x+1)≤1`: `x=1+3t ⇒ N=3+9t+9t^2`); in particular
  **no divisor of `R_3(x)` is `≡2 mod 3`**.
- (c) Factorisation gcds: `R_{ab}(x)=R_a(x)·R_b(x^a)` with
  `gcd(R_a(x),R_b(x^a))=gcd(R_a(x),b)` (since `R_b(x^a)≡b mod R_a(x)`);
  `R_{2k}(x)=R_k(x)(x^k+1)` with `gcd(R_k(x),x^k+1)∣2` (common divisor divides both
  `x^k−1=(x−1)R_k(x)`-multiple… precisely `yR_k(y)−R_k(y)=y^k−1` and `y^k+1`, hence `2`);
  so `=1` if `k` odd.
- (d) Base-gcd valuations: `p∣x` and `p∣y` ⇒ `v_p(x)=v_p(y)` (both equal `v_p(N−1)`, since
  `N−1=xR_{m−1}(x)` with `R_{m−1}(x)≡1 mod p`). Writing `x=dx'`, `y=dy'`, `d=gcd(x,y)`:
  `gcd(x',y')=gcd(x',d)=gcd(y',d)=1`, `x'∣R_{n−1}(y)`, `y'∣R_{m−1}(x)`, `x≡y (mod d^2)`.
  (Check 8191: `x=90,y=2,d=2,x'=45∣R_12(2)=4095`.)

**Payoffs (infinite families killed / residues forced).**
- H2 (`R_3(x)=R_n(y)`, `n` even): `y+1∣N` and `y^{n/2}+1∣N`; by (b) neither is `≡2 mod 3`,
  so **`y≠1 mod 3`**; if `y≡2 mod 3` then `v_3(y+1)=1` exactly.
- `9∣n`, `R_3(x)=R_n(y)`, `y≡1 mod 3`: `R_9(y)=R_3(y)R_3(y^3)`, both factors divisible by 3,
  `v_3(N)≥2`, contradicting `v_3(R_3(x))≤1`. Killed family. (General LTE form: prime
  `ℓ∣x−1` and `ℓ∣y−1`, `ℓ` odd ⇒ `v_ℓ(m)=v_ℓ(n)`.)
- Prime length `ℓ` vs even length: `y+1∣R_ℓ(x)`; if `gcd(y+1,ℓ)=1` then `y+1≡1 mod ℓ`,
  i.e. `ℓ∣y`; hence `ℓ>y` forces `ℓ∣y+1`. Size restriction when the small base is fixed.
- Both lengths even: `N` is a product of two essentially coprime factors in two ways
  (c); with `x,y` odd, `v_2(R_m(x))=v_2(m)+v_2(x+1)−1` (LTE, verified computationally),
  so `v_2(m)+v_2(x+1)=v_2(n)+v_2(y+1)`.

**Missing ingredient.** These restrict but do not exclude; they must be combined with a
size/descent argument (Routes 1, 5, 6) to close a branch.

**Lean.** (a) via `orderOf` in `ZMod p` (`orderOf_dvd_iff_pow_eq_one`, `orderOf_dvd_card`);
(b) via `Nat.factorization` induction on prime factors — the fiddliest part, ~100–200 lines;
(c) `geom_sum` API + `Nat.gcd` manipulations, easy; (d) `padicValNat`/`multiplicity`,
medium. **Effort: 2–5 days for the package.** Highest reuse-per-line of any route.

## Route 3 — Base 2 vs length 3 = Ramanujan–Nagell ★ TOP 3

**Exact statement.** `R_3(x)=2^n−1` (`x≥2,n≥3`) ⇒ `(x,n)∈{(2,3),(5,5),(90,13)}`
(`N=7,31,8191`; with the other base `≠2` only 31, 8191 survive). This closes the entire
base-2 subcase of H1∪H2 — the branch containing both known solutions.

**Proof idea.** `(2x+1)^2+7=2^{n+2}`: exactly Ramanujan–Nagell `X^2+7=2^N`, known
solutions `N=3,4,5,7,15`. Classical proof: in `ℤ[(1+√−7)/2]` (class number 1, in fact
norm-Euclidean), `((X+√−7)/2)((X−√−7)/2)=2^{N−2}`, the two factors are coprime up to the
prime above 2, units are `±1`, so `(X+√−7)/2=±((1+√−7)/2)^k`-type equation, then a
mod-8/binomial argument bounds `k`.

**Missing ingredient.** Mathlib has no `ℚ(√−7)` ring of integers as a Euclidean domain/PID
(Gaussian integers exist; no ready Heegner-ring API, no class-number computation).
Formalisation = build the quadratic ring by hand (norm, conjugation, Euclidean function,
units, coprimality of conjugates, unique factorisation via `EuclideanDomain` instance),
then the exponential step. All elementary, all laborious.

**Lean effort: 2–6 weeks** for a careful formalisation; the ring infrastructure is the
cost, not the idea. Ranked third on payoff (complete, famous subcase; remaining hypothesis
becomes "both bases ≥3") despite cost. Cheaper variant: same ring with `R_3(x)=R_n(2)` only
for odd `n` is identical work — do all `n` at once.

## Route 4 — Bang–Zsigmondy primitive prime divisors

**Exact statement it would give.** For `(y,n)≠(2,6)`, `n≥3`: a prime `p∣R_n(y)` with
`ord_p(y)=n`, hence `n∣p−1`; feeding Route 2(a) on the other side, `p∤m` (as `p≡1 mod n`,
`n>m≥3` ⇒ `p>m`) forces a divisor `d∣m`, `d>1`, `d∣p−1`; if `m=ℓ` prime, `ℓ∣p−1`, so
`p≡1 mod lcm(ℓ,n)`, `p≥lcm(ℓ,n)+1`.

**Where it breaks.** (i) Existence is the whole content: for **prime** length it is
elementary (`v_ℓ(R_ℓ(y))≤1` if `ℓ∣y−1`, else `ℓ∤R_ℓ(y)`; and `R_ℓ(y)>ℓ`, so a primitive
prime exists — this subcase is already in Route 2). For composite `n` one needs
`Φ_n(y)` not composed solely of primes dividing `n`: size bound on cyclotomic values
plus `gcd(Φ_n(y),n)∈{1}∪{primes}` (Lüneburg), exception `Φ_6(2)=3`. (ii) Even granted,
the conclusion is a congruence/size lower bound on one prime factor — no contradiction;
non-primitive part of `R_n(y)` can be large (e.g. `v_7(R_3(18))=3`, Wieferich-type), so
"primitive part is most of `N`" needs the cyclotomic size estimate, not just existence.

**Lean.** No Zsigmondy in Mathlib. Cyclotomic API exists (`cyclotomic_dvd_geom_sum_of_dvd`,
eval lemmas) but no eval size bounds / gcd lemma. Proving Bang from scratch:
**1–3 weeks**, payoff = one congruence. **Not recommended** except the prime-length case
(already free in Route 2).

## Route 5 — Composite lengths / one length dividing another / both even

**Exact statements.** Factorisations and gcds as in Route 2(c). Consequences:
- No reduction to prime lengths: `R_{ab}(x)=R_{cd}(y)` is an equality of products of
  almost-coprime factors; nothing identifies factors across sides. Anyone claiming
  "reduce to prime lengths" owes an argument that does not exist in general.
- `m∣n`: `R_m(y)∣R_m(x)`, quotient `R_{n/m}(y^m)≡n/m (mod R_m(y))`, `gcd∣n/m`. So
  `R_m(y)` is an almost-coprime divisor of `R_m(x)`; prime-wise `x≡y^i mod p` for
  `p∣R_m(y)` primitive. Constraint, not descent (quotient is not a repunit in a smaller
  base of the same shape on the `x` side).
- Both even: parity forces the case table — either both lengths odd; or both even with
  `x,y` odd; or exactly one length even, its base even. (If `m` even, `x` odd ⇒ `N` even
  ⇒ `n` even, `y` odd.) Mod 4: `x` even ⇒ `N≡1+x (mod 4)`; `x≡3 mod 4`, `m` even ⇒
  `4∣N`; `x≡1 mod 4` ⇒ `N≡m (mod 4)`. Plus the `v_2` identity in Route 2.
  Gap-two even–even is done (prior agent); its descent generalises only under extra
  divisibility (`d∣y−1` etc., per prior note), not to all even–even.

**Missing ingredient.** A descent identifying the coprime factors across sides; absent
that, both-even remains open in general (genus `≥1` for fixed pair, Siegel finiteness only).

**Lean.** Factorisation/gcd/parity/mod-4/`v_2`: easy–medium, part of Route 2 package.
**Effort: days.** Value: cleans H3 into parity subcases with real restrictions.

## Route 6 — Length 3 vs length 4 (and fixed even `n`): elliptic, not elementary

**Exact statement.** `R_3(x)=R_4(y)=(y+1)(y^2+1)` ⇒ no solutions with `x,y≥2` (expected).
Genus: `A=2,B=3` ⇒ `g=1`; `(2x+1)^2=4y^3+4y^2+4y+1` elliptic curve, trivial point
`y=0,x=0`. Fixed even `n=6`: genus 2; `n=8`: genus 3. No Runge (odd degree).

**Partial elementary progress (Route 2 applied).** `y` even (parity), `gcd(y+1,y^2+1)=1`;
every prime `p∣y^2+1` has `p≡1 mod 4` and (`p=3` impossible since `y^2+1≠0 mod 3`)
`p≡1 mod 3`, so `p≡1 mod 12`, hence `y^2+1≡1 mod 12`, `6∣y`; also `N≡1 mod 4` gives
`4∣y`, so `12∣y`. Eisenstein (`x^2+x+1` a norm from `ℤ[ω]`) + Gaussian (`y^2+1` norm
from `ℤ[i]`) coprime-factor descent is conceivable but I found no clean kill; the honest
finish is integral points on the elliptic curve.

**Lean.** Mathlib: elliptic-curve group law only; no rank, no integral points, no Siegel.
**Effort: research-level formalisation. Do not attempt** as a desk leaf; record `12∣y`
restriction only.

## Route 7 — Moduli / covering sets

**Verdict: no pure covering kill exists for any fixed pair `(m,n)`.** `R_m(0)=1=R_n(0)`,
so value sets mod any `M` always intersect (at 1); likewise the trivial solution
`x=y=0` blocks every local obstruction. Moduli only restrict residue classes of bases
(e.g. `R_3(x)=R_4(y)` mod 7 forces `y mod 7∈{0,2,4,6}`), useful only combined with
Route 2 divisor congruences (which are the real content: restrictions on *divisors*,
not on `N` mod `M`). Parity/mod-3/4/8 splits are in Routes 2/5. **Effort: trivial;
payoff alone: zero.** Do not let anyone burn budget on a covering-set search.

## Route 8 — S-unit / Baker / Catalan / Pillai

**Reformulation.** `(x^m−1)/(x−1)=(y^n−1)/(y−1)`; `x^m/y^n≈x/y`, and
`Λ=m log x−n log y−log((x−1)/(y−1))` is tiny (`|Λ|≪1/N`-scale). Linear forms in
logarithms (Baker; He–Togbé as quoted by prior agents: lengths `O((log x)^2 log log x)`)
give effective bounds but **do not close the problem**: `x` remains unbounded, constants
are astronomically large, and the remaining range is not a finite check.
**Formalizable? No.** Mathlib has no Baker theory, no linear-forms-in-logarithms bounds;
formalising even a weak version is a multi-year project. Stating He–Togbé as a reduction
hypothesis is also useless for the desk: the hypothesis alone doesn't imply the conclusion
without a second, comparably hard ingredient.
**Catalan/Mihăilescu:** not in Mathlib (grep: only Catalan numbers), and the equation is
not of Catalan form — cross-multiplying gives `(y−1)(x^m−1)=(x−1)(y^n−1)`, no difference
of perfect powers equal to 1. Near-power observations (`R_m(x)` between consecutive
squares for odd `m`) only help via Runge (Route 1) when the other side has even degree.
Nagell–Ljunggren (repunit = perfect power) would apply if one side were a perfect power;
it isn't, and its proof (Bugeaud–Mignotte–Siksek; manuscript claim via height
inequalities) is far beyond Mathlib. **Effort: infeasible. Record as dead end.**

---

## Recommended reduction split for the desk

Replace H1 by: **(i)** `n=5` — proved, `(5,2)` [Route 1]; **(ii)** `n=7` — proved empty
[Route 1]; **(iii)** odd `n≥9` — open. Optionally further split (iii) and H2 by base:
**(iv)** smaller base `=2`, length 3 on other side — Ramanujan–Nagell [Route 3], after
which both bases `≥3`. Keep H2, H3 as-is but attach Route 2/5 structural lemmas as proved
auxiliaries (prime-length divisor congruence, factor gcds, parity table, `y≠1 mod 3` in
H2, `v_2` identity both-even, base-gcd valuation structure). This is genuine progress:
two complete leaves, one famous complete subcase identified with a concrete formalisation
plan, and every remaining branch carrying proved restrictions — without pretending any
of it touches the core difficulty (uniform odd `n≥9` vs 3; 3 vs even `n≥4`; both `≥4`).

## Ranking

1. **Route 1 (Runge (3,5)+(3,7))** — complete, elementary, hours–1 day in Lean, real H1 split.
2. **Route 2 (structural divisor package)** — days, reusable everywhere, kills infinite
   residue families; includes the only cheap form of Zsigmondy (prime length).
3. **Route 3 (Ramanujan–Nagell base-2)** — complete subcase containing both solutions;
   weeks of quadratic-ring infrastructure, no Mathlib shortcut.

Explicit dead ends: covering moduli alone (Route 7), Baker/S-unit formalisation,
Catalan (absent from Mathlib and wrong shape), composite-to-prime-length reduction
(false as stated), full Bang–Zsigmondy (payoff ≪ cost), elliptic integral points for
(3,4) in Lean (no API).

---

# Round 2 — Case (3,4), and effect of Jay's abc sketch on ranking

## Verdict: (3,4) is ALREADY CLOSED on main, elementarily. No elliptic curve needed.

`reductions/Goormaghtigh.goormaghtigh_conjecture.R1.H2.R1.lean` (927 lines, tracked, clean
in git, 0 `sorry`; header lines 15–17, lemmas `cube_contra` line 223 and `no_four`
line 236, invoked in `main` lines 789–793 to force `t ≥ 3`, i.e. even length `n = 2t ≥ 6`).
Notation differs from Jay's sketch: in the reduction file `x` is the length-3 base and `y`
the length-`n` base; Jay's Case 4 `(n,m)=(3,4)` is desk-H2 with `n=4`. Same equation.

**The argument** (verified by hand here; ~48 lines of Lean). `R_3(x)=R_4(y)` gives
`x²+x = y+y²+y³`, i.e. difference of pronics:
`(x−y)(x+y+1) = x²+x−y²−y = y³`, with `y<x` (size: `R_4(y)=R_3(x)` forces `y<x` for
`x,y≥2`; in `main` derived generally for even `n`).
The factors are coprime: prime `p∣x−y` and `p∣x+y+1` ⇒ `p∣y³` ⇒ `p∣y`, and
`p∣(x+y+1)−(x−y)=2y+1` ⇒ `p∣1`. Coprime product a cube ⇒ each factor a cube
(Mathlib `exists_eq_pow_of_mul_eq_pow`): `x−y=a³`, `x+y+1=b³`, `ab=y`, `a≥1`.
Then `b³=a³+2y+1=a³+2ab+1`. But `b>a`, so `b=a+1+e`, and
`(a+1+e)³−(a³+2a(a+1+e)+1)=a²(1+3e)+a(1+e)(1+3e)+e(3+3e+e²)>0`
(already at `e=0`: `(a+1)³` exceeds `a³+2a(a+1)+1` by `a²+a`). Contradiction. ∎
This is the elementary shadow of the 3-descent on Jay's conductor-19 curve — the header
says exactly that. It generalises in the same file (`cube_split`, line 300): for general
even `n`, `(x−y)(x+y+1)=y³·R_y(n−3)` yields `y=ab`, `gcd(a,b)=1`, `a³∣x−y`, `b³∣x+y+1`,
which is carried as a hypothesis into both remaining H2 subcases.

**Correction to Round 1, Route 6:** my claim that "the honest finish is integral points
on the elliptic curve" was wrong — I factored `R_4(y)=(y+1)(y²+1)` and missed the
difference-of-pronics factorisation. Route 6 is closed; the `12∣y` restriction is moot.

## Jay's Case 4 elliptic data: correct, but formalising it would be pointless

Checked: `y²+y=x³+x²+x` has `(a1,a2,a3,a4,a6)=(0,1,1,1,0)`, `Δ=−19` (computed from
b-invariants), `E(F_5)={(0,0),(0,4),∞}`, `#E(F_5)=3`. So the curve data is right, and
rank 0 + torsion `Z/3` would give `E(Q)={∞,(0,0),(0,−1)}`, no `x≥2` solutions.
But Lean formalisability is as bad as feared: Mathlib has the elliptic-curve group law
only — no descent (2- or 3-), no rank computation, no torsion-injection/reduction-mod-p
API for `E(Q)`, no integral points. "Every conductor-19 curve has rank 0" is a
3-descent / modularity-adjacent theorem, not a Mathlib lemma. Formalising Jay's route:
weeks–months of new machinery to reprove a 48-line elementary lemma already on main.
**Do not.**

## Elementary alternatives hunted (for the record)

- **Runge squeeze:** `(2y+1)²=4x³+4x²+4x+1` (Jay notation) — degree 3, no polynomial
  square root, between-squares fails. Runge needs even degree (cf. (3,5), (3,7)).
- **Mod arguments:** no pure modulus kill — trivial point `x=y=0` (both sides 1) blocks
  every local obstruction, as in Round 1 Route 7.
- **Gaussian/Eisenstein:** `R_4(x)=(x+1)(x²+1)`, coprime factors, prime divisors of
  `x²+1` are `≡1 mod 12` (Round 1), giving `12∣x`. Restriction only, no kill.
- **Pronic coprime splitting:** `y(y+1)=x(x²+x+1)` with both pairs coprime forces a
  4-factor decomposition `x=ab`-type with cross-conditions; no clean contradiction
  found, and none needed — the winning move is subtracting the pronics, not splitting
  them: `(y−x)(y+x+1)=x³`.
- **Chabauty / modular sieve:** inapplicable/unformalizable. Chabauty needs
  `0<rank<genus` (here rank 0, genus 1 — the content is proving rank 0, i.e. descent);
  modular sieve needs known rank and generators. Mathlib has none of the prerequisites.

**Cheapest Lean path:** none needed — already on main. If a standalone (3,4) lemma is
wanted outside the H2 reduction, copy `cube_contra`+`no_four` (lines 222–269) and add
the size step `y<x`; ~50 lines, Mathlib-only, axioms standard.

## Does Jay's Case 1/2 abc argument change the ranking?

**No, for unconditional Lean work.** Cases 1–2 assume OpenAI Family 383 explicit abc
(unverified manuscript; Lean clone audit shows abc subtree exists but grep ≠ compilation,
and checker/vendoring constraints are unresolved), and even granted, they give
*finiteness* with a wall at the size of `K_{1/40}, K_{1/22}` — not a classification, and
the residual finite check may be infeasible. A conditional finiteness theorem modulo an
unformalised abc is not a desk leaf. What the sketch does change:
- It confirms the boundary structure: (3,5) Runge (= Round 1 top route, same proof),
  (3,4) elementary (above) — so abc would only be needed for `m≥6` (Case 2) and
  `n≥4, m>n` (Case 1). Note (3,7) is also Runge-closed unconditionally (Round 1),
  inside Case 2's range; abc's gain is uniformity in `m`, not new small cases.
- If Family 383 abc were ever formalised and vendored, the ranking flips: formalising
  the Case 1/2 abc triples becomes the top route, and Routes 2–3 drop to auxiliaries.
  That is a conditional statement about a different project, not current advice.
- Update to Round 1 Route 2: much of the structural package is **already implemented
  on main for the H2 branch** (prime divisors `3` or `1 mod 3`, divisor congruence,
  factorisations, `y≠1 mod 3`, plus Lebesgue-style Jacobi obstructions mod 17/13/7/19/241
  that I did not propose). Route 2's remaining value is porting it to H1/H3 and the
  base-gcd valuation structure, which the H2 file does not have.

**Revised ranking (unconditional):** 1. Runge (3,5)+(3,7) — (3,5) now doubly confirmed.
2. Structural package ported to H1/H3 (+ base-gcd valuations). 3. Ramanujan–Nagell
base-2. (3,4): closed, remove from all lists.
