# Alpöge–Anonymous–Claude scan for Goormaghtigh H1

Date: 2026-12-16. Read-only scan. Partial clone at
`~/workspace/alpoge-anon-claude` has no checkout (only `.git`, clone timed
out; repo is 877 MB per GitHub API), so all content below was read as plain
text via the GitHub API (`gh api`, repo
`AndrewVSutherland/alpoge-anon-claude`). Nothing built, run, or imported.
No Lean checks run.

Notation (Jay): `R_M(a) = R_N(b)`, `a` smaller base / longer length `M`,
`b` larger base / shorter length `N`. H1: `N = 3`, `M` odd `>= 5`,
`a >= 3` (`a = 2` done on main), `M in {5,7,9,11,13}` discharged by Runge,
residue `M >= 15`. Planned route: BGK Padé `a <= 39`, then fixed bases
`a in [3,39]`.

## Headline

The repo contains a **proved effective Goormaghtigh bound** and a **proved
explicit abc** that discharges our `AbcNat 20` hypothesis in principle.
Neither closes H1: both give finiteness with tower-type constants, not a
classification, and both proof closures are thousands of files / tens of
MB, built in 16–46 min on 192-core machines (VERIFICATION.md). Desk
checker (one file, Mathlib-only, no double-quotes, ~30 min, this machine
1.5 CPUs) cannot take any of it. Value is as cited external mathematics /
labelled-leaf material and a finiteness backstop, not as importable code.
BGK route remains the only path to actual H1 closure.

Verification status (their claim, Sutherland): every project built from
scratch, 59 target theorems / 41 statements and 60 `further/` theorems
checked by 8 independent checkers (con-leche, con-ron, nanoda, Lean
default + paranoid kernels, judge/comparator), standard axioms only
(`propext`, `Classical.choice`, `Quot.sound`), Lean v4.34.1, Mathlib
`d13f23b`. Note version mismatch with desk pin v4.33.1.

## Ranked usable items

### 1. `GoormaghtighEquation` (further/) — direct effective finiteness

`further/statements/GoormaghtighEquation.lean`, proved in project 05 as
`Arithmetic.AckermannBounds.OfNatLeAbsPosTheory.goormaghtigh_bounded`.
Statement (short quote):

```lean
def IsGoormaghtighSolution (x y m n : ℕ) : Prop :=
  2 ≤ x ∧ x < y ∧ 3 ≤ n ∧ n < m ∧ ∑ i ∈ Finset.range m, x ^ i = ∑ i ∈ Finset.range n, y ^ i
def GoormaghtighBound (T : ℕ) : Prop :=
  ∀ x y m n : ℕ, IsGoormaghtighSolution x y m n → x ≤ T ∧ y ≤ T ∧ m ≤ T ∧ n ≤ T
def Statement : Prop :=
  GoormaghtighBound (goormaghtighMax integerConstant (factorialRange_6 arithmeticInProof_131))
```

with `integerConstant n = tower 3 (12*n+90)`, `tower (h+1) x = 2^(tower h x)`,
so `T` is a height-3+ tower — astronomically beyond any finite check.
Their own gloss: "effective finiteness, not a classification of the
solutions."

`further/formal-conjectures/GoormaghtighBridge.lean` already bridges this
to the Formal Conjectures statement shape: every Goormaghtigh number
`N ≤ repunit T T`, hence `{N | IsGoormaghtighNumber N}.Finite`, axioms
standard (bridge log confirms). Bridge itself is small (168 lines,
Mathlib-only) and reusable as text.

H1 value: covers H1/H2/H3 uniformly as finiteness. Does not reduce H1
residue `M >= 15, a >= 3` to anything checkable; a desk leaf
"classification below T" would be strictly worse than current leaves.
Closure: project 05 = 7,093 Lean files, 64.6 MB, 34 min build on 192
cores. Local import/build: infeasible. Desk: infeasible.

### 2. `AbcInequalityRationals` — explicit abc, discharges `AbcNat 20` in principle

`statements/AbcInequalityRationals.lean` (51 lines), proved whole in
project 11. Statement:

```lean
def naturalRadical (m : ℕ) : ℕ := ∏ p ∈ m.primeFactors, p
def NaturalInequalityAt (ε K : ℝ) : Prop :=
  ∀ a b c : ℕ, 0 < a → 0 < b → a.Coprime b → a + b = c →
    (c : ℝ) ≤ K * (naturalRadical (a * b * c) : ℝ) ^ (1 + ε)
def AbcInequality : Prop :=
  ∀ n : ℕ, NaturalInequalityAt (1 / (n + 1)) (tower 3 (12 * n + 90) : ℕ)
```

`naturalRadical` is definitionally our `rad` in `abc2.lean`
(`∏ p ∈ n.primeFactors, p`). At `ε = 1/20` (`n = 19`):
`K = tower 3 318 = 2^(2^(2^318))`. Via the existing bridge
`abcNat_of_abcReal` / `conditional_bound_of_abcReal` in `abc2.lean`, this
discharges `AbcNat 20`, making our conditional finiteness unconditional
*as mathematics*. The resulting bound `B` inherits the tower constant;
again finiteness, not classification, no H1 closure.

Also `further/statements/AbcConjecture.lean`: classical form
`∀ ε > 0, ∃ K, ∀ a b c, ... (c:ℝ) ≤ K * (radical (a*b*c) : ℕ)^(1+ε)`
(`UniqueFactorizationMonoid.radical`; would need a radical-equivalence
lemma vs our `rad`), proved as `coprimeLeRadical` in project 15
`Main.lean` — largest closure, avoid; the rationals version is strictly
better (explicit K, smaller project).

Closure: project 11 = 3,435 Lean files, 31.3 MB, 16 min on 192 cores.
Desk/local: infeasible. Note prior vendoring verdict stands, worse:
thousands of files vs the 507-file OpenAI closure already judged
infeasible.

### 3. Effective Ridout / Roth / Subspace / ManyTermAbc — fixed-base bounds in principle

- `EffectiveRidout` (project 03): for irreducible `f` of degree `d >= 2`,
  root `α`, prime set `S`, coprime `x y`, once
  `C * (1 + log ‖f‖ + Σ_{l∈S} log l) ≤ log y`,
  `(y:ℝ)^(-2-ε) < |α - x/y| * ∏ l ∈ S, padicNorm l x * padicNorm l y`,
  with `ε = 1/(t+1)` and explicit
  `C = ridoutExplicit d t = 2^((d+t+2)^(2d+4)^(24(t+1)^2+2) + 2)^16000`.
- `EffectiveRoth` (project 11): same shape without `S`, threshold
  `rothExplicitThreshold e n = 2^(2^64 * (n+1)^6 * (log2(e(n+1))+2)^5)`.
- `EffectiveSubspace` (project 11): effective subspace theorem over
  number fields, `singleBound n R d t =
  2^((16(n+R+1))^(3n+70) * ((d+1)^7 (t+1)^6 (log2((d+1)(t+1))+1)^7))`;
  conclusion is existence of a bounded-height hyperplane.
- `ManyTermAbc` (further/, project 11): computable many-term abc /
  S-unit height bound, no exceptional set.

Applicability to fixed `a in [3,39]`, `R_M(a) = b^2+b+1`, `M = 2k+1`:
`b / a^k → sqrt(a/(a-1))`, so Ridout/Roth with `α = sqrt(a/(a-1))`
(degree 2) and `S` = primes dividing `a` is the classical route to an
effective bound on `M` per fixed `a`; subspace/many-term abc gives the
S-unit version. But: (i) deriving the Diophantine approximation estimate
from the equation is real work per form; (ii) thresholds are
tower/double-exponential, so the resulting `M` bound is astronomically
uncheckable — it does not finish any `a in [3,39]` the way BGK + elliptic
integral points would; (iii) closures: project 03 = 8,043 Lean files,
70.8 MB, 42 min/192 cores; project 11 as above. Same verdict for H2
lifting base `a = 12`: in-principle effective bound, no usable
certificate. Rank: mathematical backstop only.

### 4. Elliptic / integral-points further theorems — adjacent to BGK residual

- `EllipticPrimitiveDivisors`, `IntegralMultiples`,
  `SIntegralMultiples` (project 05): explicit uniform bounds for
  primitive divisors / integral multiples on scaling-minimal
  `y^2 = x^3 + Ax + B`, constants built from `integerConstant 49`
  (tower). Hypotheses include scaling-minimality at every prime.
- `IntegralPointsNumberFields` (project 03): count bound
  `ack 7 (d + H + 5)` for integral points — a count, not enumeration.
- `EffectiveMordell` (project 03): plane genus `>= 2` height bound,
  constants like `(15 * δ * d)^(2 * 10^9 * d)`.

Bearing on H1: BGK residual bases are finished in the literature by
elliptic integral-point computation (Magma). These theorems bound
counts/heights with huge constants; they do not enumerate points and do
not replace that computation. For fixed `M` the curve
`R_M(a) = b^2+b+1` is hyperelliptic in `(a,b)`, but H1 needs `M`
unbounded with `a` fixed — exponential, not a fixed curve — so Mordell
does not apply directly. Low value.

### 5. Skolem problem / positivity (project 03)

`SkolemBound`: zero of an integer linear recurrence, if it exists, occurs
below explicit `B N M`; plus decidability / zero-set structure
(finite union of arithmetic progressions), explicit period bounds.
H1 equation is two-variable (`a` or `M` vs `b`), not a single recurrence
zero; no direct encoding found. Possible minor aid for H2 orbit
formalization (recurrence zero sets), but orbit certificates already
planned elementarily. Low value. Closure project 03 as above.

### 6. Vojta / Zilber–Pink / Bombieri–Lang (projects 06, 15, 01, 04, 05, 09)

Scheme-theoretic statements (Vojta file 14 KB, Zilber–Pink 17 KB of
definitions). They imply abc/finiteness in principle — already extracted
in usable form as items 1–2. No bearing on H3 `gcd = 1` core beyond that
finiteness; no practical route to classification. Closures: project 06
= 6,154 files / 51.1 MB / 31 min; project 15 = 12,611 files / 138 MB /
46 min (192 cores). No value for H1 beyond citation.

Other `further/` items scanned (60 total): Büchi problem, square/power
values, Fermat–Catalan bridge, perfect-power progressions, four-term
equation (exponents `>= 7`, terms bounded by `(3|c0c1c2c3|)^(ack 13 29)`),
explicit abc consequences (S-parts of polynomial values, largest prime
factor of `a^n + b`, etc.). None repunit-specific beyond item 1;
`ExplicitAbcConsequences` S-part bounds are abc-corollary strength,
tower constants, same infeasibility.

## Closure sizes (GitHub tree API, Lean files only)

| Project | Lean files | Size | Build (192 cores) |
|---|---|---|---|
| 11 abc/Roth/subspace | 3,435 | 31.3 MB | 16 min |
| 05 Szpiro/Fueter–Pólya (Goormaghtigh) | 7,093 | 64.6 MB | 34 min |
| 03 Mordell/Skolem/Ridout | 8,043 | 70.8 MB | 42 min |
| 13 abc number fields | 3,176 | 31.8 MB | 18 min |
| 06 Vojta | 6,154 | 51.1 MB | 31 min |
| 15 Zilber–Pink | 12,611 | 138.0 MB | 46 min |
| 02 sharp Mordell/Faltings | 11,459 | 101.4 MB | 52 min |

These are whole-project sizes; a single theorem's import closure may be
smaller but the bridges import deep modules (e.g.
`P.DiophantineApplications.PolynomialValueRadicals.ExplicitConstantsFormLamIdentity`)
and 61/62 further theorems lie in modules the proof files import, so
closures are project-scale. Even the smallest (project 11) at perfect
parallel scaling is ~16*192/1.5 ≈ 2,048 min ≈ 34 h on this machine,
before memory limits (6 GB) and the v4.34.1 vs v4.33.1 pin mismatch.
Desk checker: categorically infeasible (one file, Mathlib-only).

## License

Apache-2.0 (repo `LICENSE`). NOTICE: original source © 2026 Levent
Alpöge; readable edition, explorer, and `further/` statements/bridges
© 2026 Andrew V. Sutherland; Formal Conjectures excerpts Apache-2.0.
Reuse requires preserving copyright/NOTICE attribution. Mathlib separate
Apache-2.0.

## Recommended next step

Do not clone further or attempt builds. Keep BGK Padé route as the H1
closure path. Use this repo in exactly two ways:

1. **Citation/backstop**: record that effective finiteness for the full
   Goormaghtigh equation and explicit abc are now formalized (externally
   verified), so our `AbcNat 20` conditional and finiteness leaves are
   dischargeable in principle; constants are towers, so this changes no
   checkable bound and closes no leaf.
2. **Optional labelled leaf**: if Jay wants it on the desk, state
   `GoormaghtighBound T` (or explicit abc at `ε = 1/20`) as a labelled
   unproved-in-file leaf in the Le-split style, with attribution — honest
   reduction bookkeeping, zero CPU. Decide with Jay; a "classification
   below T" leaf is not recommended.

If unconditional-in-scratch finiteness is ever wanted, it needs an
external many-core build of project 11 (abc) or 05 (Goormaghtigh) at
Lean v4.34.1 — not this machine.
