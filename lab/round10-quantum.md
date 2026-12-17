# Round 10 — Quantum Specialist (H3 / gcd-slice): BGK scope, Banwait template, (3,6)

Notation (Jay): `R_M(a) = R_N(b)`, `a < b`, `M > N`, solutions `(a,b,M,N) = (2,5,5,3), (2,90,13,3)`.
H3: `M,N ≥ 4`. No Lean/builds/heavy computation used; BGK paper read directly
(Bennett–Gherga–Kreso, Trans. AMS 373 (2020) 5707–5745, open PDF verified);
class numbers below by exact reduced-form enumeration (lightweight).

## 0. Corrections to the roadmap's BGK statement (load-bearing)

1. **Theorem 1 bounds `a` in terms of `N`, not uniformly:**
   `a < (3d)^{4N/d} ≤ 36^N`, where `d = gcd(M−1,N−1) > 1` (BGK eq. (5);
   their `x,y,m,n` = Jay's `a,b,M,N`). "Zero M-dependence" is true; the
   dependence that remains is exponential in the *short* length `N`.
   There is no uniform `a ≤ 39` outside `N = 3`.
2. **Proposition 2.1 is not `a ≤ 39`.** It is the upper bound on the linear
   form, *assuming* `a ≥ 40`: with `P = C(n₀,d)a^{m₀}`,
   `Q = C(n₀,d)Σₖ Aₖ(d) b^{n₀−k}` (`M−1 = dm₀`, `N−1 = dn₀`),
   `0 < Λ := P − ((a−1)/a)^{1/d} Q < 0.779·C(n₀,d)/(d·b)`.
   Note `Λ` is only `O(1/b)`, not super-small; the Padé second form
   (Prop. 3.2, via the determinant/integrality Lemma 3.1) is what converts
   this into the `a`-bound. The `a ≤ 39` for `N = 3` comes from the
   specialised §5.1 optimisation (plus two exceptional `(a,M)` ranges
   checked directly: `M=9, 40≤a≤108`; `M=37, a=40`), not from Prop. 2.1.
3. **"Zero Baker" holds for the `a`-bound (5) only.** The corollary
   `max{a,b,M} < c(N)` for fixed `N` is explicitly deduced in BGK via
   Baker's hyperelliptic bound [their ref. 2]. Padé alone bounds neither
   `b` nor `M`: with `a,N` fixed, `b^{N−1} ≈ a^{M−1}` still allows
   `M,b → ∞` a priori. Also imported: Karanicoloff's theorem to exclude
   `(m₀,n₀) = (2,1)` (the fencepost `k=2` family, solution `(2,5,5,3)`),
   Chudnovsky's integrality lemma, and Prop. 2.2 (`C(k,d)` bounds, proved
   in their §7). A Lean port must re-derive or replace each of these;
   the contour-integral Padé remainder (their eq. (20), with `sin(π/d)`)
   also needs the real-integral replacement Jay proposes — plausible,
   not present in the paper.

## 1. BGK H3 slice: what it actually buys, per slice

General shape: for **fixed `N`** and `d ≥ 2`, finitely many `a` to treat,
but each surviving `a` leaves an exponential equation `R_M(a) = R_N(b)`
in `(M,b)` — *not* a finite check. BGK close `N ∈ {3,4,5}` completely
(Thm. 2) only by adding, per surviving `a`, elliptic integral points
(`N=3,4`, Magma `IntegralPoints`) or Thue–Mahler/S-unit + LLL machinery
(`N=5`, roughly half the paper). For `N ≥ 6` BGK give no finisher at all.

| Slice (H3) | `d` | Thm. 1 bound on `a` | Refined (BGK §5) | What remains after Padé |
|---|---|---|---|---|
| odd–odd, general `N ≥ 5` | even, worst case `2` | `a < 36^N` (e.g. `N=7`: `a < 6^14 ≈ 7.8·10^10`) | none for `N ≥ 7` | per-`a` exponential equation; no bound on `b` or `M`; not a finite check |
| `N = 5`, `M` odd | `2` or `4` | `a < 6^10` / `a < 12^5` | `a < 720` (`d=2`), `a < 300` (`d=4`), + explicit exceptional `(a,M)` table checked directly | ~718 values of `a`, each a Thue–Mahler problem in BGK; literature-closed, Lean-infeasible as stated |
| `N = 4`, `M ≡ 1 (mod 3)` | `3` | `a < 9^{16/3} ≈ 1.23·10^5` | `a ≤ 84`, + 5 exceptional `(a,M)` ranges (`M ∈ {13,22,31,40,61}`, `a ≤ 220`) checked directly | 83 values of `a` (`2..84`), each `R_M(a) = R_4(b)`, `M ≡ 1 (3)`: elliptic integral points per `a` (2 residue classes `M mod 2`), Magma in BGK. Literature-closed (Thm. 2); Padé alone does **not** close it |
| ratio `M−1 = 3(N−1)` (fencepost `k=3`, `M = 3N−2`) | `N−1` | `a < (3(N−1))^{4N/(N−1)} = O(N^4)` (e.g. `N=10`: `a < 2.3·10^6`) | none | per-`N` finite `a`-range of size `O(N^4)` with `b ≈ a³` then checkable exactly — but `N` itself unbounded, so no uniform finite check; `a = O(N^4)` caps the `k=3` fencepost's surviving residue classes at each fixed `N` without closing the family over all `N` (check size grows quartically) |

So the honest summary: **BGK converts each fixed-`N`, `d ≥ 2` slice into
"finitely many `a`, each an exponential Diophantine equation"** — a real
structural gain (it is the only unconditional `a`-bound with `M` free),
but the finisher per `a` is exactly the hard part BGK spend §5–6 on, and
it exists only for `N ≤ 5`. For H3 as a whole (`N` unbounded), odd–odd
pairs get `a < 36^N`, which excludes nothing uniformly: e.g. `a = 2`,
any odd `M,N` satisfies it trivially.

**What remains: the `gcd(M−1,N−1) = 1` core, untouched.** Parity
bookkeeping: both lengths odd ⇒ `d` even ⇒ covered (bound only);
both even or mixed parity ⇒ `d` odd, covered iff `d ≥ 3`. So the core is:
even–even and mixed-parity pairs with `gcd(M−1,N−1) = 1` — which includes
all of H2 (`N=3`, `M` even) and the bulk of H3 by density. No Padé
variant in BGK touches it (the whole construction needs a common
`d ≥ 2` to form `((a−1)/a)^{1/d}`).

### Cross-check against H3 tree leaves (`lab/tree/R1.H3.R1.lean`)

Tree letters: `x = a` (smaller base), `m = M`, `y = b`, `n = N` — same
orientation as Jay here, fortunately. Leaves of `R1.H3.R1`:

- **Leaf H1** (even repunit: `a,b` odd, `M,N` even, `4 ≤ N < M`):
  BGK applies only to the sub-slice `gcd(M−1,N−1) ≥ 3` (both `M−1,N−1`
  odd), giving `a < (3d)^{4N/d}`. The `gcd = 1` part of this leaf —
  including e.g. consecutive even lengths — is untouched. BGK does not
  split or close this leaf; at best it adds a hypothesis
  `a < 36^N ∨ gcd(M−1,N−1) = 1` to it.
- **Leaf H2** (Mersenne: `a = 2`, `2^M − 1 = R_N(b)`): **BGK says
  nothing.** The bound is on `a` only and `a = 2` satisfies it for every
  `N,d`. This leaf is entirely outside the Padé module's reach; do not
  budget BGK work against it.
- **Leaf H3** (general odd repunit, `3 ≤ a < b`, `Odd a → Odd M`,
  `Odd b → Odd N`): odd–odd length pairs inside it get `a < 36^N`;
  mixed/even pairs get the bound iff `gcd ≥ 3`; `gcd = 1` untouched.
  The `N = 4, M ≡ 1 (3)` sub-slice lands here or in leaf H1 depending on
  base parity (`N=4` even ⇒ repunit odd ⇒ leaf H3 unless `a=2`, leaf H2;
  note `M ≡ 1 (3)`, `M > 4` allows `M` even or odd).

Net: BGK is a *hypothesis-strengthening* module for leaves H1/H3
(`a`-bound on the `d ≥ 2` part), not a leaf-closer anywhere in H3.
Its H1 (`N=3`) value `a ≤ 39` is the only place the bound is small
enough to feed a per-`a` programme (next section) — and even there BGK's
own finisher is Magma integral points, not elementary.

## 2. Banwait template for `a = 3..39` (H1: `R_M(a) = b²+b+1`, `M` odd ≥ 5)

Equation: `4a^M = (a−1)u² + (3a+1)`, `u = 2b+1`. With
`D₀ = (a−1)(3a+1)`, `X = (a−1)u`: `X² + D₀ = 4(a−1)a^M`, i.e.
`N_{K/ℚ}(X + √(−D₀)) = 4(a−1)a^M` for `K = ℚ(√(−D₀))`.
(`a=2`: `D₀=7`, Ramanujan–Nagell, `K=ℚ(√−7)`, `h=1` — the Banwait case;
H1 `a=2` is already proved on main, so this is template value only.)
Caveats before the table: `X + √(−D₀)` lies in the order `ℤ[√(−D₀)]`,
generally non-maximal (conductor from the square part of `D₀` and the
`disc ≡ 1 mod 4` case), so ideal factorisation in `O_K` comes with
congruence conditions mod conductor; and **every prime `p | a` splits in
`K`** — since `D₀ ≡ −1 (mod p)`, `−D₀` is a quadratic residue mod `p`
(verified for all `a ≤ 39`, including `p=2`). So there is *no* inert-prime
parity kill anywhere in the range; that door is closed by identity, not
by computation. Likewise no local obstruction can exist in the naive
sense: `M=1, u=1` and `M=3, u=2a+1` (i.e. `b=a`) are exact solutions, so
the equation has `p`-adic points for every `p`; any Skolem/Strassmann
argument must use the *known* zeros `M=1,3` and exclude `M ≥ 5`, which
works only if a suitable prime and residue-class analysis cooperates —
case-by-case luck, not a template guarantee.

Exact discriminants and class numbers (reduced-form count), `a = 3..39`:

| `a` | field | disc | `h` | | `a` | field | disc | `h` |
|---|---|---|---|---|---|---|---|---|
| 3 | ℚ(√−5) | −20 | 2 | | 22 | ℚ(√−1407) | −1407 | 24 |
| 4 | ℚ(√−39) | −39 | 4 | | 23 | ℚ(√−385) | −1540 | 8 |
| 5 | ℚ(i) | −4 | 1 | | 24 | ℚ(√−1679) | −1679 | 52 |
| 6 | ℚ(√−95) | −95 | 8 | | 25 | ℚ(√−114) | −456 | 8 |
| 7 | ℚ(√−33) | −132 | 4 | | 26 | ℚ(√−79) | −79 | 5 |
| 8 | ℚ(√−7) | −7 | 1 | | 27 | ℚ(√−533) | −2132 | 12 |
| 9 | ℚ(√−14) | −56 | 4 | | 28 | ℚ(√−255) | −255 | 12 |
| 10 | ℚ(√−31) | −31 | 3 | | 29 | ℚ(√−154) | −616 | 8 |
| 11 | ℚ(√−85) | −340 | 4 | | 30 | ℚ(√−2639) | −2639 | 64 |
| 12 | ℚ(√−407) | −407 | 16 | | 31 | ℚ(√−705) | −2820 | 24 |
| 13 | ℚ(√−30) | −120 | 4 | | 32 | ℚ(√−3007) | −3007 | 20 |
| 14 | ℚ(√−559) | −559 | 16 | | 33 | ℚ(√−2) | −8 | 1 |
| 15 | ℚ(√−161) | −644 | 16 | | 34 | ℚ(√−3399) | −3399 | 40 |
| 16 | ℚ(√−15) | −15 | 2 | | 35 | ℚ(√−901) | −3604 | 24 |
| 17 | ℚ(√−13) | −52 | 2 | | 36 | ℚ(√−3815) | −3815 | 56 |
| 18 | ℚ(√−935) | −935 | 28 | | 37 | ℚ(√−7) | −7 | 1 |
| 19 | ℚ(√−29) | −116 | 6 | | 38 | ℚ(√−4255) | −4255 | 36 |
| 20 | ℚ(√−1159) | −1159 | 16 | | 39 | ℚ(√−1121) | −4484 | 44 |
| 21 | ℚ(√−5) | −20 | 2 | | | | | |

Distribution: `h=1`: 4 values (`a = 5, 8, 33, 37`); `h ≤ 2`: 8;
`h ≤ 4`: 14; `h ≥ 8`: 21 of 37, up to `h=64` (`a=30`). Jay's "small
class number" premise is **false for the majority** of `3..39`.

Honest tractability assessment. The mechanism, when it works: factor
`X + √(−D₀)` in `O_K`; primes above `a` split, so (modulo class group
and conductor conditions) `X + √(−D₀) = unit · α₀ · π^M`-type form with
`π` above `a` (cleanest when `a` is a prime power — one prime pair;
composite `a` gives a diagonal multi-exponent form), reducing to a Lucas
sequence taking a fixed value at exponent `M`, with known hits `M=1,3`.
Finishing then needs primitive-divisor (Bilu–Hanrot–Voutier — the BHV
the roadmap wants to avoid) or a lucky Skolem prime. Realistic tiers:

- **Plausible attempts** (`h ≤ 2`, esp. prime-power `a`): `a = 3, 5, 8,
  16, 17, 37` (`h=1`: `5,8,37` among these; note `a=8,37` reuse
  `ℚ(√−7)`, `a=5` is `ℚ(i)`, `a=33` is `ℚ(√−2)` but `a` composite),
  plus `a = 21, 33` (`h ≤ 2`, composite `a`). Even here "plausible"
  means: ideal factorisation is manageable, but the Lucas/Skolem finish
  is not guaranteed and each `a` is its own project in Lean (no
  `O_K` class-group API to speak of; Banwait's `QuadraticAlgebra ℤ (−2) 1`
  Euclidean-domain trick is special to `h=1` *and* norm-Euclidean —
  of the `h=1` fields here only `ℚ(i)`, `ℚ(√−2)`, `ℚ(√−7)` are
  norm-Euclidean, covering `a = 5, 33, 8, 37`).
- **Hard but conceivable** (`h = 3..6`): `a = 10, 4, 7, 9, 11, 13, 26, 19`
  — class-group bookkeeping multiplies cases (ideal class of the
  `a`-part must satisfy an `M`-th-power condition, splitting `M` mod
  class orders); in Lean this is research-grade infrastructure per `a`.
- **Not tractable by this template** (`h ≥ 8`, 21 values incl. all
  `a ≥ 22` except `26, 33, 37`): no honest path via local obstruction
  (none exists, above) or Skolem (the Lucas reduction itself drowns in
  class-group cases before Skolem starts).

Also record: BGK §5.5.1 already solved *all* `a ≤ 39` for `N=3` via
elliptic integral points (`Y² = X³ − k`, `M mod 3` classes, Magma).
So the Banwait template's value is purely Lean-side (elementary,
checkable certificates for a few `a`), not mathematical novelty; it
cannot plausibly cover all 38 values, and covering the `h=1` four
(`5, 8, 33, 37`) plus maybe `3, 16, 17` is the realistic ceiling.

## 3. `(N,M) = (3,6)` genus-2 Chabauty — honest scoping

Jay notation `N=3, M=6`: `R₆(a) = b²+b+1` with `a` even (H2 parity),
i.e. `u² = 4R₆(a) − 3 = 4a⁵+4a⁴+4a³+4a²+4a+1`, `u = 2b+1` — a genus-2
hyperelliptic curve `Y² = f(X)`, `deg f = 5`, with the point at infinity
and `(0, ±1)` rational (the `M=1`-trivial shadow); BGK is inapplicable
(`gcd(5,2)=1`), Runge inapplicable (odd degree, half-integer squeeze —
already killed in Round 7), and the pair is **already closed in the
literature** by Bennett–Garbuz–Marten 2020 via Chabauty–Coleman on
exactly this curve (with `(3,8)`), which requires the Jacobian's
Mordell–Weil rank (`< 2` needed; rank computation itself is descent
machinery), Coleman `p`-adic integrals, and typically a Mordell–Weil
sieve to finish — none of which exists in Mathlib in any form (no
Jacobians, no Chabauty, no rank API), so a Lean "certificate" would mean
formalising a substantial slice of arithmetic geometry to re-prove a
published result: zero novelty, multi-month cost, correctly classified
by Jay as long-term/not-a-sprint, and it should not be budgeted against
H2 closure (first open pair remains `(3,10)`, genus 4).

## Bottom line

1. BGK Padé = `a < (3d)^{4N/d}` on the `d ≥ 2` slice; exponential in
   `N`, silent on `b, M`, silent on leaf H2 (`a=2`), and the `gcd=1`
   core (all of H2, most of H3) is untouched. Per-slice it reduces
   fixed `N` to finitely many `a` each carrying a hard exponential
   equation; only `N ≤ 5` has a literature finisher, none Lean-feasible
   as-is. Its real value: `N=3 ⇒ a ≤ 39` feeding a per-`a` programme.
2. That programme via Banwait's template covers realistically
   `a ∈ {5, 8, 33, 37}` (`h=1`, norm-Euclidean) and perhaps
   `{3, 16, 17, 21}` (`h=2`); class numbers up to 64 and the
   split-prime identity kill any uniform template for `3..39`.
3. `(3,6)` Chabauty: literature-closed, Lean-infeasible, do not budget.
