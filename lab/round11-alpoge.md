# Round 11 — Outside-the-Box: Alpöge–Anonymous–Claude readable edition (Sutherland repo)

Scope: read-only `gh api` audit of `github.com/AndrewVSutherland/alpoge-anon-claude`
(main @ `91ea0fd91b`, single commit, created/pushed 2026-12-16, Apache-2.0).
**No clone, no build, no Lean checks, nothing submitted.** Local inputs read:
`research-record.md` (tail/Round 10), `abc2.lean` (statement grep + head),
`lab/round11-outside.md` §§1–2 (wall shapes). Notation Jay:
`R_M(a) = R_N(b)`, `a` smaller/longer, `b` larger/shorter.

## 0. Headline verdicts

| Question | Verdict | Odds |
|---|---|---|
| abc statement matches `AbcNat 20` / `AbcReal`? | **Yes, essentially verbatim** (published `AbcInequalityRationals`, project 11; `naturalRadical` is syntactically our `rad`) | match 99% |
| `abc2.lean` unconditional in scratch? | Mathematically yes modulo importing project 11 at Lean v4.34.1; **practically no** on this VM (closure 2,511 files / 324,565 lines; 16 min on 192 cores) and **no** for the desk checker | bridge-in-isolation ≥90%; building closure here <5%; desk ~0% |
| Vendoring vs prior OpenAI verdict | **Worse, not better**: 2,511 vs 507 files, 324,565 vs 104,499 lines. One barrier may vanish (double-quotes: 0 in every sampled file), which does not matter | desk-feasible ~0% |
| Ridout for H2 lifting / fixed bases | **Right shape in principle** (p-adic factor is exactly the missing exponent), constants tower-huge, closure 3,003 files / 383,085 lines — finiteness only, no checkable bound, no leaf closure | closes a wall <1% |
| Skolem / subspace | Skolem: wrong exact shape (zero of recurrence ≠ valuation growth) + tower bound. Subspace: right engine, already packaged better as `GoormaghtighEquation` | <1% each as usable ingredient |
| `GoormaghtighEquation` further theorem | **Real, direct, unconditional effective finiteness for all lengths ≥ 3** — stronger in scope than `abc2`, weaker than classification; bound `T` is tower-type, enumeration impossible; closure ≤ 4,558 files / 581,443 lines (project 05) | useful as cited hypothesis/reduction leaf: maybe; as proof ingredient here ~0% |
| Sutherland verification | **Strong and specific** (see §4): from-scratch builds + 8 checks/target incl. independent kernels comparing against the published statements, whole-closure replays, 480 further-theorem checks. Not a manuscript claim. Residual trust: statement faithfulness (audited below for our items), external logs not inspected | proofs-as-stated genuine: high, ~95%+ |

Bottom line: this repo does **not** reopen vendoring and does **not** close
H1/H2/H3. It changes the epistemic status of two things we already treat as
hypotheses — abc and effective Goormaghtigh finiteness are now
kernel-checked Lean theorems *somewhere*, with explicit constants — and it
gives a small, checked bridge file (§3) if Jay ever wants a
finiteness-reduction leaf. Phase-one H1 work (BGK / Le) is unaffected.

## 1. abc: exact statement vs `AbcNat 20`

### 1.1 What we consume

`abc2.lean:122-138` (namespace `GoormaghtighAbc`, `rad n = ∏ p ∈ n.primeFactors, p`):

```lean
def AbcNat (q : ℕ) : Prop :=
  ∃ K : ℕ, ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c →
    Nat.Coprime a b → c ^ q ≤ K * rad (a * b * c) ^ (q + 1)
def AbcReal : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c →
    Nat.Coprime a b → (c : ℝ) ≤ K * (rad (a * b * c) : ℝ) ^ (1 + ε)
theorem abcNat_of_abcReal (h : AbcReal) {q : ℕ} (hq : 0 < q) : AbcNat q
```

Headline consumption is `AbcNat 20` (`conditional_bound`, line 957).

### 1.2 What the repo proves (three abc forms; only one is the right import)

**(a) Published statement `AbcInequalityRationals` (project 11) — the match.**
`statements/AbcInequalityRationals.lean` (926 bytes, verbatim published file):

```lean
def naturalRadical (m : ℕ) : ℕ := ∏ p ∈ m.primeFactors, p
def NaturalInequalityAt (ε K : ℝ) : Prop :=
  ∀ a b c : ℕ, 0 < a → 0 < b → a.Coprime b → a + b = c →
    (c : ℝ) ≤ K * (naturalRadical (a * b * c) : ℝ) ^ (1 + ε)
def tower : ℕ → ℕ → ℕ | 0, x => x | h + 1, x => 2 ^ tower h x
def AbcInequality : Prop :=
  ∀ n : ℕ, NaturalInequalityAt (1 / (n + 1)) (tower 3 (12 * n + 90) : ℕ)
def Statement : Prop := AbcStatement.AbcInequality
```

Proof file `projects/11-…/src/Statements/AbcInequalityRationalsProved.lean`
imports `Statements.AbcInequalityRationals` and
`P.AbcPolynomialMethod.AbcOverRationals.RationalAbcTheorem`, proves the four
definitions agree by `rfl`, and `theoremProved := Arithmetic.abcInequalityRationals`.

Shape differences from `AbcReal`, all trivial:

- `naturalRadical` is **syntactically identical** to our `rad` (same body);
  no radical-identification lemma needed.
- Coprimality argument order (`a.Coprime b`, before `a + b = c`) — reorder only.
- `ε` restricted to `1/(n+1)`, `K` explicit: `tower 3 (12n+90) = 2^(2^(2^(12n+90)))`.
  For `AbcNat 20` take `n = 19`, `ε = 1/20`, `K = tower 3 318`; then either
  feed `AbcReal` (choose `n` with `1/(n+1) < ε`, use `rad ≥ 1` for rpow
  monotonicity in the exponent) and reuse `abcNat_of_abcReal`, or raise to
  the 20th power directly. This bridge is tens of lines, no new mathematics.
  Note the constant is explicit but useless for classification: exactly the
  Round-10 moonshot wall (`K_(1/40) ≤ 13` needed for `a ≤ 39`; here
  `K ≈ 2^(2^(2^318))` at `ε = 1/20`).

**(b) Further theorem `AbcConjecture` (project 15) — same shape, worse import.**
`further/statements/AbcConjecture.lean` (19 lines):

```lean
def Statement : Prop :=
  ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c → Nat.Coprime a b →
    (c : ℝ) ≤ K * (radical (a * b * c) : ℕ) ^ (1 + ε)   -- open UniqueFactorizationMonoid
```

Identical to `AbcReal` except `radical` is Mathlib's
`UniqueFactorizationMonoid.radical`, not syntactically our `rad`; using it
needs a `radical = ∏ p ∈ primeFactors` identification (plausible, not
verified here — no Lean run). Bridge `further/bridges/AbcConjectureProved.lean`
is 8 lines: `import Main; theoremProved := coprimeLeRadical`, where project
15's root `src/Main.lean` proves it from
`ArithmeticProofFramework.fullCardIdentity`. Project 15 is the largest in the
repo (12,611 Lean files / 138 MB by tree). **Never import this one; (a)
dominates it** (explicit constant, identical radical, smaller project), as
the repo's own README notes ("the statement follows from the published
`AbcInequalityRationals`").

**(c) `AbcInequalityFields` / `AbcInequalityRelative` (projects 13/02)** —
number-field abc (log height ≤ `(1+ε)(log radical + log|disc|/d) + C`,
explicit tower constants). Strictly stronger mathematics, strictly worse
closure (fields view: 3,173 files / 498,948 lines), zero additional use for
`AbcNat 20`. Ignore.

### 1.3 Dependency closure and checker feasibility (re-examined)

Closure sizes are from the repo's own explorer summaries
(`explorer/data/views/<id>/summary.json`, fetched via API), cross-checked
against recursive git trees of each project (not truncated at project level):

| Target | Project | Closure files | Closure lines | Decls | Project total (Lean files / bytes) | Build (192 cores) |
|---|---|---|---|---|---|---|
| `AbcInequalityRationals` | 11 | **2,511** | **324,565** | 34,683 | 3,435 / 31.3 MB | 16 min |
| `EffectiveRoth` | 11 | 2,564 | 332,720 | 35,267 | — | (same project) |
| `EffectiveSubspace` | 11 | 2,716 | 363,673 | 36,860 | — | (same project) |
| `EffectiveRidout` | 03 | 3,003 | 383,085 | 39,087 | 8,043 / 70.8 MB | 42 min |
| `SkolemProblem` | 03 | 3,109 | 399,494 | 40,142 | — | (same project) |
| `GoormaghtighEquation` (further) | 05 | ≤ 4,558 | ≤ 581,443 | ≤ 53,099 | 7,093 / 64.6 MB | 34 min |
| `AbcConjecture` (further, via `Main`) | 15 | no view; project 12,611 files / 138 MB | — | — | — | 46 min |

(`GoormaghtighEquation` bound: its source module is imported by the
`SzpiroConjecture.OverField` proof, whose view is 4,558 files / 581,443
lines, so its own closure is a subset. Lower bound for every published
proof: README states 1,581 `P` modules + 33 `Q` modules are used by **all
56** proofs, i.e. ≥ 1,614 modules before any target-specific content.)

Against the prior vendoring verdict (OpenAI abc closure: 507 files /
104,499 lines / 226 banned double-quotes / ~85 min vs 30-min desk checker):

- **Files/lines: ~5× / ~3.1× worse.** The readable edition changes nothing
  here; renaming does not shrink a closure. The `further/` standalone
  statements are small (60 files, 4,326 lines total) but they are
  *statements + challenges (`sorry`) + bridges into the project*; the proof
  content is the project closure above. There is no standalone proof file.
- **Double-quotes: plausibly ~0.** Sampled via API content: all 13
  relevant statement/proof/bridge/source files and a deterministic
  every-~1/15th sample of 15 files each from projects 11/03/05
  (5,874 sampled lines) contain **zero** `"` characters and zero `sorry`
  substrings; GitHub code search for `sorry` under project 11 returns
  `total_count = 0`. Generated code apparently avoids string literals.
  This removes the 226-quote barrier — and is irrelevant given size.
  (Full-closure quote count would require downloading the closure, i.e.
  de facto cloning; not done, per instructions.)
- **Time:** 16 min wall on 192 cores for project 11 is ≈ 3,072 core-minutes
  at perfect parallelism; on this VM (1.5 shared CPUs, 6 GB, throttling
  already faulting our own ~9k-job parent builds) that is ≥ ~34 hours
  idealised, memory permitting — versus a 30-minute desk checker. Desk
  format additionally allows only parent-module + Mathlib imports
  (Round 9 record), so vendoring thousands of `P.*`/`Q.*` modules is not
  even expressible. **Checker feasibility: no, by two orders of magnitude.**
- **Toolchain:** Lean **v4.34.1**, Mathlib `d13f23b723b8…` (lakefile pin,
  verified in project 11), vs our desk pin v4.33.1. A scratch import means
  a separate project at v4.34.1 with the Alpöge project as a path
  dependency (libs `P`/`Q`/`Statements`, options
  `autoImplicit=false, maxSynthPendingDepth=3`; `Q` with autoImplicit on),
  then porting `abc2.lean` (1,012 lines, plain Mathlib — port risk low but
  untested) and adding the §1.2 bridge. All of that is CPU Jay has not
  approved, for a result (unconditional finiteness with tower constant)
  that closes no leaf.

**Verdict (1):** `abc2` *could* become unconditional in scratch in the
mathematical sense — statement match is exact and the bridge is trivial —
but only by building a 2,511-file closure at a different toolchain pin.
Expected value for Phase One: nil. Keep `AbcNat 20` as a visible hypothesis;
cite this repo as evidence the hypothesis is now a checked theorem
elsewhere. Odds: statement/bridge correctness ≥90% if ever built;
desk submission ~0%; scratch build on current VM <5%.

## 2. Ridout / Skolem / subspace vs our walls

Walls (from task + Round 10/11 records): H2 lifting bases (`a = 12`,
Baker/Bugeaud–Laurent gated; `4a^{2k} − (a−1)u² = 3a+1`, `X = 2a^k`,
`u = 2b+1`); fixed bases `a ∈ [3,39]` residual after BGK (finished in BGK
by Magma elliptic integral points); H3 `gcd(M−1,N−1) = 2` residual
`a < 36^N`; `N = 5` fixed bases.

### 2.1 Effective Ridout (project 03) — right shape, unusable constants

Exact statement (`statements/EffectiveRidout.lean`, 56 lines):

```lean
def RidoutBound (d : ℕ) (ε C : ℝ) : Prop :=
  ∀ f : Polynomial ℤ, f.natDegree = d → Irreducible (f.map (Int.castRingHom ℚ)) →
    ∀ α : ℝ, Polynomial.aeval α f = 0 → ∀ S : Finset ℕ, (∀ l ∈ S, l.Prime) →
      ∀ x y : ℤ, x ≠ 0 → 0 < y → IsCoprime x y →
        C * (1 + Real.log (coefficientNorm f) + logSum S) ≤ Real.log y →
        (y : ℝ) ^ (-2 - ε) < |α - x / y| * ∏ l ∈ S, ((padicNorm l (x : ℚ) * padicNorm l (y : ℚ) : ℚ) : ℝ)
def ridoutExplicit (d t : ℕ) : ℕ := 2 ^ ((d + t + 2) ^ (2 * d + 4) ^ (24 * (t + 1) ^ 2 + 2) + 2) ^ 16000
def Statement : Prop := RidoutWith ridoutExplicit   -- ∀ d t, 2 ≤ d → RidoutBound d (1/(t+1)) (ridoutExplicit d t)
```

Shape match for H2 lifting bases is genuinely good — this is the one
ingredient whose *form* fits the wall. With `α = √(a−1)` (degree 2,
`f = X² − (a−1)`), `x = X = 2a^k`, `y = u`: `|α − x/y| ≍ (3a+1)/(u(X + αu)) = O(a^{−2k}) ≍ O(1/y²)`,
i.e. approximation exponent exactly 2, which plain Roth
(`EffectiveRoth`, project 11: `y^{−2−1/(n+1)} < |α − x/y|` above threshold
`rothExplicitThreshold e n = 2^(2^64 (n+1)^6 (log₂(e(n+1))+2)^5)`) cannot
exclude. Ridout's extra factor `∏_{l∈S} |x|_l|y|_l` with `S` = primes
dividing `a` contributes `≈ a^{−k}`-smallness from `v_l(X) = k·v_l(a) + O(1)`,
pushing the product below `y^{−2−ε}` for large `k` — precisely the
p-adic-logarithm content that Round 11 Outside identified as the
Bugeaud–Laurent gate, here packaged as a checked theorem. (Caveats for a
real application: `IsCoprime X u` holds only up to a bounded factor
dividing `3a+1`; `S` must be fixed primes; the derivation bridge is real
formalization work, est. hundreds of lines before constants.)

Why it still closes nothing:

- **Threshold:** conclusion applies only when
  `log y > ridoutExplicit 2 t · (1 + log‖f‖ + Σ log l)`. Even at `t = 0`
  (`ε = 1`), `ridoutExplicit 2 0 = 2^((4^8 + 2))^16000`, a tower-scale
  number; the resulting bound on `k` is astronomically beyond any
  `decide`/enumeration, for `a = 12` and for every fixed `a ∈ [3,39]`.
  It proves finiteness per fixed base — already known via S-unit/Baker —
  not a checkable list. Same for `N = 5` fixed bases and the H3 gcd=2
  residual (where, per Round 11 Outside §2, no valuation grows linearly
  in the length at all, so even the shape fit degrades).
- **Closure:** 3,003 files / 383,085 lines, project 03 build 42 min on
  192 cores. Not importable here or at the desk (§1.3 applies verbatim).

Odds Ridout-as-imported closes any named wall: **<1%**. Its value is
conceptual confirmation that the Baker gate is a *constants* gate, not an
existence gate — consistent with Round 11 Outside §1.2.

### 2.2 Effective subspace (project 11) — right engine, dominated by §3

Exact statement (`statements/EffectiveSubspace.lean`): for linear forms
`L : Fin R → Fin r → K` over a number field, a finite set `T` of finite
places, frames `fI, fF` with `Frames L T fI fF` (linear independence at
each place), `x ≠ 0`, if
`leftHandSide L T fI fF x ≤ exp(−(r + 1/(n+1))·[K:ℚ]·affineHeight x)` and
`singleBound r R [K:ℚ] n · (1 + listHeight L + log|disc K| + Σ_{v∈T} log N(v)) < affineHeight x`
with `singleBound n R d t = 2^((16(n+R+1))^(3n+70) · ((d+1)^7 (t+1)^6 (log₂((d+1)(t+1))+1)^7))`,
then `∃ y ≠ 0, y ⬝ᵥ x = 0 ∧ affineHeight y ≤ 4^r (r+1)² (1 + listHeight L)`.

This is the Schmidt subspace theorem in effective "single bound" form:
large solutions lie in a bounded-height hyperplane. It is the engine
behind abc/Ridout/`GoormaghtighEquation`, but as a direct ingredient it
requires building the S-unit setup for repunits, iterating the hyperplane
descent, and absorbing tower constants — i.e. redoing, worse, what
project 05 already packaged as `goormaghtigh_bounded` (§3). Closure
2,716 files / 363,673 lines. **Dominated; do not use directly.** Odds <1%.

`ManyTermAbc` (further, project 11) is the same story one level up:
many-term abc over number fields with computable constant
(`affineHeight x ≤ (C(n,2) + 1/(t+1))·logRadical x + A(n,d,t)(1 + log|disc K|)`,
no exceptional set). Shape-adjacent to repunit S-unit equations, but any
application still ends at a tower bound, and §3 already contains the
finished Goormaghtigh consequence.

### 2.3 Skolem (project 03) — wrong exact shape

`SkolemProblem.Statement` is a 7-fold conjunction: `SkolemDecidable`,
`SkolemZeroSet`, `skolemBound_explicit`, computability,
`positivityDecision`, `skolemZerosPeriodic_explicit`, `positivity_explicit`,
where e.g.

```lean
def SkolemBound (B : ℕ → ℕ → ℕ) : Prop :=
  ∀ (N M : ℕ) (c u0 : Fin N → ℤ), (∀ i, |c i| ≤ M) → (∀ i, |u0 i| ≤ M) →
    (∃ k, recSeq N c u0 k = 0) → ∃ k ≤ B N M, recSeq N c u0 k = 0
-- B = skolemExplicit, containing tower 4 (N + N + N.factorial + 440)
```

Our H2 condition is not "a linear recurrence hits 0" but
"`v_p(X_r) = k·v_p(a) + O(1)` with `r ≍ k·log a / log ε`" for a shifted
Lucas sequence (Round 11 Outside §1.2: `v_𝔭(X_{r₀+st}) = v_𝔭(t + ξ) + O(1)`,
`ξ` a ratio of p-adic logs). Skolem decidability gives a tower bound `B`
such that a zero, if any, occurs below `B`; excluding zeros still requires
checking up to `B`, and our condition is valuation growth, not vanishing.
`SkolemPositivity` (sign/positivity decision for recurrences, tame-class
dichotomy) is further from the shape. Closure 3,109 files / 399,494 lines.
**No.** Odds <1% (matches Round 11 Outside's <2% for Skolem-as-Baker-bypass,
now with the additional import impossibility).

### 2.4 Fixed bases `a ∈ [3,39]`, `N = 5`: elliptic/integral-point further theorems

Shape-adjacent, all count/height bounds with Ackermann/tower constants,
none enumerates points:

- `IntegralPointsCount` (further, project 07): `y² = x³ + Ax + B`,
  `gcd(A,B)` dividing a power of 6 ⇒ at most `ack 14 5` integral points.
  A count, not a list or height bound usable for the 37 BGK residual bases.
- `SIntegralPointsCount`, `IntegralPointsNumberFields` (`ack 7 (d+H+5)`):
  same, S-integral / number-field variants.
- `EffectiveMordell` / `MordellPlaneCurves` (published, projects 03/11):
  genus ≥ 2 plane curve, degree `δ`, coefficient height `H` ⇒ point height
  `≤ (15δd)^(2·10^9·d) (1 + H + log|disc|) + (15δd)^(4·10^16·d)`. For fixed
  `a` with variable length `M` the H1/H2 equation is exponential, not a
  fixed curve; where BGK §5.5.1 does produce elliptic curves per residual
  base, this bound is tower-scale and does not replace Magma enumeration.
- `EllipticPrimitiveDivisors`, `IntegralMultiples`, `SIntegralMultiples`
  (further, project 05): uniform explicit `N` (tower-type, via
  `integerConstant 49` etc.) bounding indices `n` with `x(nP)` integral /
  primitive divisors of `xDen (nP)`, independent of curve and point.
  Orbit-shape adjacent to Pell-orbit arguments, but translating BGK's
  residual curves into this form is unbuilt work and the constant forbids
  checking the remaining range.

Verdict: **no ingredient here finishes `[3,39]`, `N = 5`, or gcd=2.**
Every route terminates at "finite, with an explicit bound no computation
can traverse" — the same wall as abc, restated. Odds any of §2 closes a
named wall as an importable ingredient: **<1% each, <2% combined.**

## 3. Goormaghtigh/repunit-adjacent further theorems

The headline item is direct:

**`GoormaghtighEquation`** (further, project 05;
source `Arithmetic.AckermannBounds.OfNatLeAbsPosTheory.goormaghtigh_bounded`
in `P/DiophantineApplications/PolynomialValueRadicals/ExplicitConstantsFormLamIdentity.lean`,
which imports 12 modules). Standalone statement
(`further/statements/GoormaghtighEquation.lean`, 63 lines):

```lean
def IsGoormaghtighSolution (x y m n : ℕ) : Prop :=
  2 ≤ x ∧ x < y ∧ 3 ≤ n ∧ n < m ∧ ∑ i ∈ Finset.range m, x ^ i = ∑ i ∈ Finset.range n, y ^ i
def GoormaghtighBound (T : ℕ) : Prop :=
  ∀ x y m n : ℕ, IsGoormaghtighSolution x y m n → x ≤ T ∧ y ≤ T ∧ m ≤ T ∧ n ≤ T
def Statement : Prop :=
  GoormaghtighBound (goormaghtighMax integerConstant (factorialRange_6 arithmeticInProof_131))
```

with `integerConstant n = tower 3 (12n + 90)` and `goormaghtighMax`
involving `K 19 ^ 20` for `K = integerConstant`, i.e.
`T ≫ (2^(2^(2^318)))^20`. In Jay notation: every solution
`R_M(a) = R_N(b)`, `2 ≤ a < b`, `3 ≤ N < M`, has `a, b, M, N ≤ T`.
This is **unconditional effective finiteness for the full problem**
(H1 + H2 + H3 simultaneously), strictly stronger in scope than `abc2`'s
conditional bound, and explicitly *not* a classification (repo's own
wording). It replaces residuals like `a < 36^N` with `a, N ≤ T` — finite,
and utterly uncheckable. No leaf (`x = 5 ∨ x = 90` etc.) is discharged.

Two small files around it are worth recording:

- `further/bridges/GoormaghtighEquationProved.lean` (55 lines): proves the
  standalone statement from the source theorem, all copied definitions
  agreeing by `rfl`/unfolding. This is the import point *inside* project 05.
- `further/formal-conjectures/GoormaghtighBridge.lean` (168 lines, 0
  double-quotes, 0 sorry): **Mathlib-only**, proves from
  `h : GoormaghtighEquation.Statement` (as hypothesis) that every Formal
  Conjectures Goormaghtigh number is `≤ repunit T T`, hence the set of
  Goormaghtigh numbers is finite; shipped `.log` shows
  `#print axioms` = exactly `[propext, Classical.choice, Quot.sound]`
  (at v4.34.1; not re-run here). This is the only piece of the repo that
  is desk-sized. Outside-the-box use: a reduction file with leaf
  `GoormaghtighBound T` (literature-proved in Lean, like our Le leaf) +
  finite-check leaf would formalize "finiteness ⇒ classification is a
  finite check" — honest, small, and almost certainly judged non-progress
  by the desk, since the check leaf is astronomically impossible and the
  bound leaf is not on main. Record as an option for Jay, do not pursue
  unilaterally. Odds desk values it: low, ~10–20%; odds it advances
  Phase One: ~0%.

Other adjacent further theorems (60 total; descriptions from
`further/theorems.tsv`, statements Mathlib-only, bridges into projects):

| Theorem | Project | Adjacency |
|---|---|---|
| `AbcConjecture` | 15 | §1.2(b) |
| `ManyTermAbc` | 11 | §2.2 |
| `ExplicitAbcConsequences` | 05 | 10 explicit abc consequences (powerful parts, S-parts of polynomial values, largest prime factor of `a^n + b`, …); FC bridges to Erdős 208/145/367/393/935/978/979. No repunit equation. |
| `PerfectPowerProgressions` | 05 | `n(n+d)…(n+(k−1)d) = y^l`, `k ≥ 5` or `k=4, l≥3` ⇒ all parameters ≤ explicit bound. Nagell–Ljunggren-adjacent; wrong equation (product vs repunit). |
| `AsymptoticFermat`, `AsymptoticFermatCoefficients` | 05 | `ax^n + by^n = 1`, `n` above explicit `C(d)` ⇒ trivial/roots of unity. Signature-adjacent to fixed-`N` slices; exponent threshold tower-type. |
| `BuchiProblem`, `SquareValues`, `SeparableSquareValues`, `CubicSquareProgressions`, `MonicPowerValues`, `PowerfulValues` | 05 | Polynomial taking square/powerful values on long initial segments ⇒ polynomial is a square/power. Runge-adjacent in spirit; segment length `M(r)` tower-type, no repunit shape. |
| `IntegralPointsCount`, `SIntegralPointsCount`, `IntegralPointsNumberFields` | 07/03 | §2.4 |
| `IntegralMultiples`, `SIntegralMultiples`, `EllipticPrimitiveDivisors` | 05 | §2.4 |
| `FourTermMixedExponents` | 12 | `c₀x₀^k₀ + … = 0`, `kᵢ ≥ 7`, nondegenerate ⇒ `|cᵢxᵢ^kᵢ| ≤ (3|c₀c₁c₂c₃|)^…`. S-unit shape; exponents ≥ 7 excludes our small-`N` walls. |
| `EllipticTorsionPolynomialBound` | 01 | Torsion count `≤ T₄(64^300)·[K:ℚ]^1080`. Not our shape. |

Published statements beyond §1–2 with any adjacency: `EffectiveMordellSharp`,
`FueterPolyaConjecture/Explicit` (polynomial values), `SzpiroConjecture`
(the project-05 vehicle containing `goormaghtigh_bounded`),
`VojtaConjecture`, `BombieriLang*`, `Faltings`-family — all height-bound
machines whose Goormaghtigh content is already extracted as
`GoormaghtighEquation`. Nothing else in the 41 + 60 mentions repunits;
code search confirms `goormaghtigh_bounded` occurs in exactly one file.

## 4. Skeptical audit: what exactly was verified

This is **not** in the OpenAI-manuscript category. Per `VERIFICATION.md`
(fetched in full) and `README.md`/`edits/EDITS.md`/`further/README.md`:

- **Inputs pinned:** each of the 15 projects built from scratch from this
  repo's own files (git tree SHAs tabulated; the five I fetched —
  03/05/11/13/15 — match the table), file hashes recorded before/after,
  Lean v4.34.1 + Mathlib `d13f23b`, `lake exe cache get`, offline sandbox,
  192-core machines, unlimited stack. Build times 16–54 min/project,
  0 error lines.
- **Targets pinned to published statements:** for each of 56 proof files,
  the challenge was built from the 7-Dec published `statements/X.lean`
  (archive SHA-256 given; files unchanged except removing the
  `theorem statement : Statement := sorry` placeholder) plus the target
  theorem(s) stated unproved. 59 target theorems proving the 41 statements
  (some in parts, across projects).
- **Eight checks per target, all passing (448 total):** `con-leche` and
  `con-ron` each in `--compare` mode (solution proves *exactly* the
  challenge statements, standard axioms only) and as whole-export
  type-checkers; `nanoda`; Lean default kernel `leanchecker --from-export`
  (v4.36.0); Lean paranoid kernel; `lake comparator` (judge) with the
  independent kernels as externals. Plus **50 whole-closure replays**
  (`leanchecker --fresh` and `lean4lean`) of proof-file environments,
  Mathlib included.
- **Further theorems:** 61 of 62 lie in modules imported by proof files
  (covered by builds/replays; `#print axioms` = three standard axioms);
  the 62nd is classical abc in project 15's `Main.lean`, compiled via a
  full `lake build` of projects 14/15 (all 100,481 Lean files compiled;
  154 unimported files accounted for). 60 with standalone statements got
  the same eight checks against those statements (480 checks, all pass),
  bridges compiled against the built projects.
- **Edits disclosed:** the 12-Dec release already passed Lean's kernels;
  12 edits in 13 files (26 file instances) were made so independent
  checkers don't stop (reflexive inductive encoding, proof splitting,
  `omega` step, etc.), with the claim — mechanically supported by
  `tools/check_final.py` reproducing all 100,481 files from release +
  edits + name tables — that **no target or other declaration statement
  changed**. Renaming (2,193 hand-chosen names; 282,317 machine dictionary
  words) is editorial; directory/identifier names are "descriptive
  guesses, not claims about the mathematics" (README's own caveat).

What was **not** verified, and residual trust:

1. **Statement faithfulness** — that `X.Statement` says what the informal
   conjecture says — is human audit, not kernel work. For our items I
   read the statements directly: abc rationals = standard abc with
   explicit `K(ε)` (§1.2a, faithful); classical abc faithful modulo the
   `radical` identification; Ridout/Roth/subspace/Skolem are standard
   effective forms with explicit constants (faithful as stated; note
   Ridout requires `d ≥ 2`, irreducible `f`, coprime `x y` — no hidden
   weakening spotted); `GoormaghtighEquation` is exactly effective
   finiteness, honestly labelled not-classification. I did not audit the
   other ~35 statements (heights/Vojta/Zilber–Pink definitions are where
   a subtle weakening would hide, and they are irrelevant to us).
2. **Logs/exports live outside the repo** (math.mit.edu/~drew/…); not
   inspected here (gh-api-only scope). The repo itself contains no build
   logs except the small `further/formal-conjectures/*.log` axiom reports.
3. **Attribution/provenance** (Alpöge–Anonymous–Claude, 7/12 Dec releases)
   is asserted, not verified; repo is a single commit by Sutherland's
   account. This affects credit, not correctness: the checkers compare
   against the published statement files whose hashes are given.
4. **FC bridges are implications from hypotheses**, explicitly "not a
   check of any proof" (their README) — do not cite
   `GoormaghtighBridge.lean` as proving finiteness; it proves
   finiteness *from* `GoormaghtighEquation.Statement`.
5. Checker stops in the original release (fuel/stack/reflexive types)
   were *stops, not rejections*, and the edited edition passes all
   checkers — if anything this is evidence *for* the proofs, since
   independent kernels now accept the full exports.

Net: treat abc / Ridout / subspace / Skolem / Goormaghtigh-finiteness as
**proved theorems with explicit constants, at toolchain v4.34.1, behind a
2.5k–4.6k-file import wall**. Confidence ~95%+ for the statements audited
here; the remaining risk is concentrated in statement-faithfulness of
items we don't use.

## 5. Recommendations and odds

1. **Do not vendor, do not build, do not change Phase One.** BGK/Le remain
   the H1 route; this repo's constants are tower-type everywhere and
   cannot reach `a ≤ 39`, `a = 12`, `[3,39]`, `36^N`, or `N = 5`.
   Full-solve odds unchanged (<1%); H1/H2/H3 closure odds unchanged.
2. **Record in the research record** (coordinator's call): abc and
   effective Goormaghtigh finiteness are now kernel-checked in Lean
   (Sutherland readable edition, v4.34.1, closures 2,511 / ≤4,558 files);
   `abc2`'s `AbcNat 20` hypothesis and any finiteness leaf can cite this
   instead of "conditional on abc" folklore. This strengthens DONE-note
   honesty at zero CPU cost.
3. **Optional, Jay's decision only:** the 168-line Mathlib-only
   `GoormaghtighBridge` reduction (bound leaf + impossible finite check).
   Desk value low (~10–20%), Phase-One value ~0%; only worth it if Jay
   wants a formal finiteness-reduction artefact. Requires porting
   v4.34.1 → v4.33.1 and a check budget — not authorised here, not run.
4. **If CPU is ever approved for a scratch import**, the only sane target
   is project 11 `AbcInequalityRationals` (smallest relevant closure,
   exact radical match) in a separate v4.34.1 project — and even then the
   deliverable is unconditional `abc2`, not leaf progress. Expected
   wall-clock on this VM: days, memory risk high. Odds of success <5%
   as resourced; ~80% on a 192-core-class machine (per their build log).
5. **Ridout shape note for the Baker-gate file:** effective Ridout *is*
   the Bugeaud–Laurent content for H2 lifting bases, now a checked
   theorem; the gate is purely its constant
   (`ridoutExplicit 2 t` tower-scale) plus import size. Any future
   "formalize BL for `a = 12`" estimate should be compared against
   "import Ridout and eat the constant" — both lose to checking
   `k ≤ 7.5e6`-scale ranges, so neither closes `a = 12`.
