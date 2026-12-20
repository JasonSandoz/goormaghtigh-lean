# BHV / pronic audit — exact statement, pronic19, discharge, alternatives

Date: 2026-12-19. Focus H2. Read-only audit: no Lean run, no git,
no heavy CAS. Small Python checks stated where used.

## 0. Headline

1. **The labelled hypothesis as currently quantified is FALSE.**
   `BHVOddLehmerHyp` (`h2_pronic_complete_bhv.lean:208-215`) does
   not exclude `Q = 0`. Counterexample `(R, Q, ℓ) = (-1, 0, 15)`:
   `IsCoprime (-1) 0`, `R - 4Q = -1 < 0`,
   `R ∉ {0, Q, 2Q, 3Q, 4Q} = {0}`, `15 ≤ ℓ`, but
   `lehmerOddSeq (-1) 0 15 = -1` (recurrence collapses to
   `(-1)^ℓ`; Python-verified this audit). This is the same
   counterexample `dead_end.md:8` records for the pre-repair form;
   the repair added the `R ≠ c·Q` exclusions but not `Q ≠ 0`, so
   it did not repair it. **The hypothesis is not dischargeable as
   stated, by BHV or anything else.** One-line fix: add `Q ≠ 0`
   (application has `Q = y^2 ≥ 4`, so no consumer breaks).
2. **After that fix, the hypothesis is a true consequence of
   published BHV**, but formalizing BHV is infeasible here
   (`dead_end.md:8`); it stays a labelled published hypothesis
   unless circumvented. The implication
   `BHVOddLehmerHyp → pronic closure` is checked
   (`h2_pronic_complete_bhv_check4.log`, standard axioms only;
   earlier logs 1–3 contain `sorryAx`, do not cite them).
3. **For the 19 pronic bases specifically, BHV is probably
   unnecessary**: every one has `2k+1` divisible by a small
   non-Wieferich prime, so the already-formalized unconditional
   kill `h2_pronic_universal_non_wieferich`
   (`h2_pronic_universal.lean:391`) applies at sequence level.
   What is missing is not BHV — it is the **bridge from an H2
   solution at pronic `y`, `t ≥ 2521`, to
   `(Ψ · Φ^ℓ).y = ±1` for some `ℓ ≥ 1`** (or directly to
   `pronicSeq y M ℓ = ±1`). No consumer of
   `h2_pronic_complete_all_k` / `h2_pronic_quadElt_complete_all_k`
   exists outside their own file (grep this audit), so today
   neither BHV nor the Wieferich kill is wired to
   `pronic_large_t`.

## 1. Exact statement in repo

`h2_pronic_complete_bhv.lean:208-215`:

```lean
structure BHVOddLehmerHyp : Prop where
  odd_ne_pm_one : ∀ (R Q : ℤ) (ℓ : ℕ),
    IsCoprime R Q →
    R - 4 * Q < 0 →
    (R ≠ 0 ∧ R ≠ Q ∧ R ≠ 2 * Q ∧ R ≠ 3 * Q ∧ R ≠ 4 * Q) →
    15 ≤ ℓ →
    lehmerOddSeq R Q ℓ ≠ 1 ∧ lehmerOddSeq R Q ℓ ≠ -1
```

with (`:46-48`)

```lean
def lehmerOddSeq (R Q : ℤ) : ℕ → ℤ
  | 0 => 1
  | 1 => R - Q
  | n + 2 => (R - 2 * Q) * lehmerOddSeq R Q (n + 1) - Q ^ 2 * lehmerOddSeq R Q n
```

i.e. `lehmerOddSeq R Q ℓ = L_{2ℓ+1}` for the Lehmer pair with
`(α+β)^2 = R`, `αβ = Q` (`L_1 = 1`, `L_3 = R - Q`,
discriminant `(α-β)^2 = R - 4Q`).

Consumers: `h2_pronic_complete_all_k` (`:219`, sequence form) and
`h2_pronic_quadElt_complete_all_k` (`:247`, QuadElt form), both
only inside this file. `ℓ ≤ 14` is unconditional
(`h2_pronic_le_14_unconditional :181`, mod-`y^2` congruence
`:124-125`); BHV is invoked only for `ℓ ≥ 15`, i.e. Lehmer index
`2ℓ+1 ≥ 31`. OBLIGATIONS row 24 (`OBLIGATIONS.md:52`) is the
labelled row; status OPEN-PUBLISHED.

## 2. Source: what BHV actually says, and the match

Bilu–Hanrot–Voutier, *Existence of primitive divisors of Lucas
and Lehmer numbers*, J. Reine Angew. Math. 539 (2001), 75–122.
Theorem 1.4: for `n > 30`, every `n`-th Lucas and Lehmer number
has a primitive divisor (abstract; also stated as: Lehmer number
`L_n(α,β)` has a primitive divisor for all `n > 30`, and for
prime `n > 13`). A Lehmer pair `(α, β)`: algebraic integers,
`(α+β)^2` and `αβ` nonzero coprime rational integers,
`α/β` not a root of unity. Primitive divisor of `L_n`: prime
dividing `L_n` but not `(α^2-β^2)^2 L_1 ⋯ L_{n-1}`.

Match to the repo hypothesis, after adding `Q ≠ 0`:

- `n = 2ℓ+1 ≥ 31 > 30` ✓ (the `ℓ ≥ 15` threshold is exactly
  BHV's `n > 30` on odd indices; prime-index refinement not used).
- `(α+β)^2 = R ≠ 0`, `αβ = Q ≠ 0` (the missing hypothesis),
  coprime ✓. `α, β` are algebraic integers: roots of
  `X^4 - (R-2Q)X^2 + Q^2`, monic integral.
- `α/β` not a root of unity: if `ζ = α/β` were, then
  `R/Q = ζ + 2 + ζ^{-1} = 2 + 2cos θ ∈ [0,4]` is a rational
  algebraic integer, hence in `{0,1,2,3,4}`; excluded by
  `R ≠ c·Q` (needs `Q ≠ 0` to even state the ratio argument).
  `R - 4Q < 0` also excludes `α = β` (`R = 4Q`) and forces the
  imaginary-quadratic case, matching the application
  (`R = M = (4y+1)(y-1)`, `Q = y^2`,
  `R - 4Q = -(3y+1)`, `pronic_lehmer_disc_neg :75`).
- Conclusion: primitive divisor exists ⇒ `|L_{2ℓ+1}| > 1` ⇒
  `≠ ±1` ✓. BHV gives more (a primitive prime), repo uses less.

So repaired hypothesis = honest corollary of BHV Thm 1.4.
Unrepaired = false (§0.1). Either way it is **not formalized**:
BHV's proof (linear forms in logarithms + Thue equations) is not
in Mathlib and not formalizable on H2 timescales. Discharge
routes are therefore only: (a) keep labelled published, or
(b) circumvent for the cases actually needed (§4).

## 3. The pronic19 bases

`pronicBases` (`h2_closed_small_52.lean:138-140`), conclusion of
`closed_small_52` (`:1674`): solution ⇒ `t % 2520 = 1 ∧
y ∈ pronicBases`, hence `t ≥ 2521` given `t ≥ 3`. Spectral tail
`t ≤ 22` needs `y > 2000`, so it does not close these
(`drafts/closed_small_assembly_audit.md` §0.1, §3). Assembly
restatement isolates exactly this as labelled field
`pronic_large_t : y ∈ pronic19 → 2521 ≤ t → False`
(`h2_assembly_restatement.lean:50-51`, draft/unchecked).

| y | k | 2k+1 | prime factors | y mod 12 |
|---|---|---|---|---|
| 72 | 8 | 17 | 17 | 0 |
| 132 | 11 | 23 | 23 | 0 |
| 156 | 12 | 25 | 5² | 0 |
| 240 | 15 | 31 | 31 | 0 |
| 272 | 16 | 33 | 3·11 | 8 |
| 380 | 19 | 39 | 3·13 | 8 |
| 420 | 20 | 41 | 41 | 0 |
| 552 | 23 | 47 | 47 | 0 |
| 600 | 24 | 49 | 7² | 0 |
| 756 | 27 | 55 | 5·11 | 0 |
| 812 | 28 | 57 | 3·19 | 8 |
| 992 | 31 | 63 | 3²·7 | 8 |
| 1056 | 32 | 65 | 5·13 | 0 |
| 1260 | 35 | 71 | 71 | 0 |
| 1332 | 36 | 73 | 73 | 0 |
| 1560 | 39 | 79 | 79 | 0 |
| 1640 | 40 | 81 | 3⁴ | 8 |
| 1892 | 43 | 87 | 3·29 | 8 |
| 1980 | 44 | 89 | 89 | 0 |

(Python/sympy this audit: `y = k(k+1)` verified each row.)
Note 13 bases are Branch-A-shaped (`y%12=0`), 6 Branch-B-shaped
(`y%12=8`, but `y ≤ 2000` so outside the `y>2000` curve leaves;
and `t ≥ 2521` outside every finite-curve leaf). Per-curve
circumvention does **not** apply to pronic19: `t` is unbounded
above, the opposite regime from finite curves. OBLIGATIONS row
24's "circumvent per-curve" is correct only for pronic
`y > 2000`, `t ∈ {6..22}` intersecting Branch A/B leaves
(`drafts/repo_scan_A.md:69-72`).

## 4. Alternatives to BHV for pronic19, ranked

### 4.1 Non-Wieferich kill — already formalized, needs only the bridge

`h2_pronic_universal_non_wieferich`
(`h2_pronic_universal.lean:391-395`): `k ≥ 2`, odd prime
`p ∣ 2k+1`, `¬ p^2 ∣ 2^(p-1) - 1` ⇒
`pronicSeq y ((2k+1)^2 (y-1)) ℓ ≠ ±1` for **all** `ℓ ≥ 1`,
unconditional. QuadElt form `:474`.

Every pronic19 base qualifies with room to spare: smallest prime
factor of `2k+1` is ≤ 89 in all 19 rows, and none is Wieferich
(Python this audit: `2^(p-1) mod p^2 ≠ 1` for each listed prime;
residues e.g. p=17→221, p=89→534, p=3→3). The Wieferich caveat
that BHV was brought in to eliminate (`h2_pronic_complete_bhv.lean:15-16`,
`p = 3511`, `y = 3081780`) simply does not occur at `y ≤ 1980`:
it needs `2k+1` divisible only by Wieferich primes, first at
`k = 1755`. **For pronic19, BHV is overkill; the unconditional
theorem already in repo suffices at sequence level.**

Remaining work is the same bridge BHV route also needs (§4.4):
solution at `(y, t)`, `y = k(k+1)`, `t ≥ 2521` ⇒
`∃ ℓ ≥ 1, (Ψ · Φ^ℓ).y = ±1` with `Ψ, Φ` satisfying the
QuadElt hypotheses of `:474-484` (or sequence form directly).
Until that bridge exists, `pronic_large_t` cannot be discharged
by either route, and claims that pronic is "closed modulo BHV"
(plan.md:24, README) overstate: it is closed modulo BHV **and**
an unwired bridge. Track B's stride kill
(`h2_pronic_y_ne_pm_one`, `h2_trackB_ruleB.lean:305`) is wired
only for `y ∈ {6,12,20,30,42,56}` (`h2_trackB_closed.lean:766`
ff.), i.e. `y ≤ 60`.

### 4.2 Keep BHV labelled (repaired) — for pronic y > 2000 only

If pronic bases `y > 2000` are ever needed beyond the finite
curves (they intersect Branch A/B leaves at `t ∈ {6..21}` /
`{7,13,19}`, so per-curve closure covers them if curve proofs
don't assume non-pronic), repaired BHV is the honest labelled
field. Fix `Q ≠ 0` first; a false labelled hypothesis poisons
every consumer's claim discipline even if never instantiated.

### 4.3 Periodic-modulus / covering — impossible in principle

`t = 1` is a genuine solution at every pronic `y = k(k+1)`
(`R_2(y) = y+1 = k^2+k+1`). Any congruence/covering argument is
periodic in `t`, and `t ≡ 1 (mod period)` reproduces the `t=1`
congruences, so no modulus can kill `t % 2520 = 1`. This is why
closed_small_52 stalls exactly there. Do not retry covering
refinements for pronic19.

### 4.4 The actual missing piece: solution → sequence bridge

Both 4.1 and 4.2 need: H2 solution, pronic `y`, large `t` ⇒
some `ℓ ≥ 1` with `(Ψ · Φ^ℓ).y = ±1`. Repo machinery nearby:
Rule B collapse (`h2_ruleB_collapse_core`,
`h2_trackB_ruleB.lean` §2) reduces `t = m(2ℓ+1)` to
`γ = ζ · Ψ · Φ^ℓ`, `N(ζ)=1`; stride kill then needs
`Φ^rad ≡ 1 + p^2Δ`, `p ∤ (ΨΔ).y`, residue checks. For
pronic19, `t % 2520 = 1` gives `t` odd, `3 ∤ t` automatically?
`t ≡ 1 mod 2520` ⇒ `t` odd and `t ≡ 1 mod 3`, so write
`t = 2ℓ+1` directly (`m = 1`): `ℓ = (t-1)/2 ≥ 1260 ≥ 15`, in
BHV range and in non-Wieferich range. What must be audited/
built: exact `Ψ, Φ` for pronic `y` at `m=1`, why solution forces
`(ΨΦ^ℓ).y = ±1` (norm/`ζ` argument), and matching
`M = (2k+1)^2(y-1) = (4y+1)(y-1)` (identity, since
`(2k+1)^2 = 4y+1`). This bridge, not BHV, is the critical-path
item for `pronic_large_t`.

### 4.5 Other routes — not competitive

- **Formalize BHV**: infeasible (transcendence + Thue).
- **Eisenstein locks** (`h2_eisenstein_inert_locks.lean`):
  sieve ingredients, CRT ceiling; cannot kill `t≡1` slice
  alone (§4.3 logic applies to any purely local argument that
  the `t=1` solution also satisfies — check before investing).
- **Linear forms in logs / Bilu–Tichy per fixed y**: 19 fixed
  bases, exponential Diophantine in `t`; heavy machinery, no
  repo infrastructure, dominated by 4.1+4.4.
- **Relative BHV in `𝒪_y`**: documented dead end
  (`drafts/repo_scan_B.md:98-103`, class-number divisibility).

## 5. Recommended actions (main agent, in order)

1. Repair `BHVOddLehmerHyp`: add `Q ≠ 0`. Update OBLIGATIONS
   row 24 + `dead_end.md:8` note (repair was incomplete).
   Serialized recheck of `h2_pronic_complete_bhv.lean`.
2. Audit/build the `m=1` pronic bridge (§4.4): solution at
   pronic `y`, `t = 2ℓ+1`, `ℓ ≥ 1` ⇒ `(ΨΦ^ℓ).y = ±1` with
   QuadElt hypotheses of `h2_pronic_quadElt_non_wieferich`.
   If it exists somewhere under another name, cite it; grep
   found no consumer, so assume it must be built.
3. Discharge `pronic_large_t` via 4.1 (19 finite prime/
   non-Wieferich checks, `decide`-scale) — **unconditional**,
   no BHV field in assembly. Keep repaired BHV labelled only
   if pronic `y > 2000` beyond finite curves is ever needed.
4. Correct plan.md:24 / README pronic line: "closed modulo
   BHV" → sequence-level only, bridge unwired, pronic19
   unconditional modulo bridge.

## Friction footer

- Slowed by: no consumer of the pronic closure theorems exists,
  so "can BHV discharge pronic19" required tracing assembly
  restatement + closed_small_52 + Track B wiring by grep across
  three naming conventions (`pronicSeq`, QuadElt `ΨΦ^ℓ`,
  `pronic_large_t`).
- Guessed: nothing numeric; BHV statement match (§2) is from
  published abstract/secondary statements, not line-by-line
  reading of the 2001 paper; root-of-unity exclusion argument
  is standard but should be re-derived if the repaired
  hypothesis is ever formally connected to a BHV formalization.
- Rule that would help: labelled hypotheses get a
  counterexample sanity check at creation (quantifier audit:
  every variable in conclusion constrained, degenerate values
  `Q=0`, `R=0` tested) — the `Q=0` hole survived one repair
  round because the repair targeted the recorded counterexample
  shape without re-testing it.
