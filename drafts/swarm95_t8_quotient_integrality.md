# swarm95 replacement — t8 quotient integrality: `K : ℤ` refuted as justified, 3-adic clause owed

Light sheet only: no Lean/git/heavy/GHA dispatch/downloads run
here. Scope: this file only. H2 OPEN; nothing here discharges
C2/C3, proves `Shape`, or moves a percentage. Question, from
`drafts/swarm95_t8_shape_text.md` §2 (relative tail clause
ceiling): in

```
∀ s : CurvePoint 8, slice s →
  ∃ K : ℤ, tail (diskOf s) s = ((s.y : ℤ) * 3) * K
```

is integrality of the quotient `tail / (3y)` over `ℤ`
justified by the exact series identification in drafts, or
must the clause be renegotiated? Verdict: **not justified —
refuted as an entailed clause.** The exact identification
justifies exactly a `ℤ₃` quotient, no more. §3 gives the
exact renegotiation clause and acceptance. This is a
refutation of the justification, not a claim that the
`ℤ`-clause is false at actual slice points (at `y = 0` it
holds, since the clause then says `tail = 0`, matching
`c0 = 0`; at nonzero slice points its truth would be an
extra, unsourced assertion — see §2).

## 1. What the exact series identification actually gives: `K ∈ ℤ₃`

Drafts' exact identification, assembled: exact lift
`α = ω₀ + c·ω₁₃` with `α_hol = [1,0,…,0]` exactly,
`c = −L₀/L₁₃ ∈ ℚ₃`, `v₃(c) = 3`, shadow
`c ≡ 19980 (mod 3^10)` (`coleman_promotion_next.md` §2
step 2); on each known disk
`F_α(y) = Σ_{e≥1} c_e y^e`,
`c_e = (1/e) Σ_{j<e} α_j a_{e−1−j}`, `1/W = Σ a_i y^i`,
`a_i ∈ ℤ` exact, tail bound `v₃(c_e) ≥ −v₃(e)`
(`coleman_export_contract.md` §3 known-pair Newton form;
the `j = 13` summand `c·a_{e−14}` for `e ≥ 14` has
`v₃ ≥ 3`, so it does not disturb the bound, whose binding
summand is `j = 0`). With `truncLen = 2`, `param = y`,
slice `y ≡ 0 (mod 12)`, `m := v₃(y) ≥ 1`, the tail is
`Σ_{e≥2} c_e y^e` and the formal quotient is

```
K_series = Σ_{e≥2} c_e y^{e−1} / 3,
v₃(c_e y^{e−1} / 3) ≥ (e−1)m − v₃(e) − 1 ≥ 0
```

for every `e ≥ 2` (binding `e = 2`: `m − 1 ≥ 0`; `e = 3`:
`2m − 2 ≥ 0`; valuations `→ ∞` in `e`). So `K_series`
converges in `ℤ₃`: the identification proves
`tail = (3y)·K` with `K ∈ ℤ₃`, in `ℤ₃`. That is the whole
content. Every ingredient is 3-adic: `c` is an element of
`ℚ₃` known only by its mod-`3^10` shadow, convergence is
3-adic, and the coefficient bound is a `v₃` bound.

## 2. Why `K : ℤ` does not follow (three independent gaps)

1. **Prime-to-3 divisibility is entirely missing.**
   `(3y) ∣ tail` in `ℤ` is divisibility at *every* prime
   dividing `3y`. Drafts supply a bound at `p = 3` only.
   The slice congruence itself forces `4 ∣ y`, and a slice
   `y` may carry any further prime factors; no draft gives
   a `v_p` coefficient bound for any `p ≠ 3`, and the
   series denominators `1/e` actively introduce such
   primes (`c₅` contains `a₄/5`, etc.), with no termwise
   cancellation result in drafts to remove them. A
   termwise-`ℤ` proof therefore fails already at `e = 5`
   in general, and no summed cancellation is sourced.
2. **`ℤ`-typed `tail` does not upgrade a `ℤ₃` quotient to
   `ℤ`.** Even granting `tail ∈ ℤ` (structure typing) and
   the full relative 3-adic bound `v₃(tail) ≥ v₃(y) + 1`,
   the quotient `tail/(3y) ∈ ℚ ∩ ℤ₃` need not lie in `ℤ`:
   `y = 12`, `tail = 9` satisfies `v₃(tail) = 2 = v₃(y)+1`
   and every bound in §1, but `9/36 = 1/4 ∈ ℤ₃ ∖ ℤ`, so no
   `K : ℤ` exists. The premises in drafts do not entail
   the clause; this example is the obstruction in miniature
   (it refutes entailment, and is not claimed to be a
   realised t8 tail value).
3. **The exact lift makes `K` a priori 3-adic, not
   rational.** `K_series` depends on `c ∈ ℚ₃`
   (through the `e ≥ 14` terms). Asserting `K ∈ ℤ` asserts
   that this 3-adic limit equals an integer — a
   rationality/algebraicity statement about the Coleman
   value that no draft states or sources. `prec = 10`
   shadow data cannot supply it (shape text §1 prec tie:
   shadow congruence, not exact value).

Consequently a `Shape` proof attempt at the clause as
written must either smuggle one of these gaps or stall;
per shape text §2, this clause — not `tailExp = 2` — is
what is renegotiated, and silently weakening to
`tail = 3 * K` (`K : ℤ`) or `9 ∣ tail` remains forbidden
(it reintroduces the cancellation the gate excludes;
open-pins §1).

## 3. Exact renegotiation clause (3-adic quotient form) + acceptance

Replace only the relative tail clause in `T8Shape`
(shape text §2); `coeffs`/`param` clauses, numerals
`prec = 10`, `truncLen = 2`, `tailExp = 2`, and
`T8ValueId` (still an equality in `ℤ`) are unchanged:

```lean
    -- Relative tail form on the slice, K 3-adic integral:
    -- (tail : ℤ_[3]) = (y * 3) * K with K : ℤ_[3], not
    -- K : ℤ (quotient integrality over ℤ is unjustified:
    -- drafts give v3 bounds only, and c ∈ ℚ₃ by shadow).
    ∧ (∀ s : CurvePoint 8, slice s →
        ∃ K : ℤ_[3],
          ((tail (diskOf s) s : ℤ) : ℤ_[3])
            = (((s.y : ℤ) : ℤ_[3]) * 3) * K)
```

Gate arithmetic survives verbatim over `ℤ₃`: casting
`T8ValueId` to `ℤ₃` and using the `coeffs`/`param`
clauses, on the slice
`(value s : ℤ₃) = (s.y : ℤ₃) * (±1 + 3 * K)`; `±1 + 3K`
is a unit of `ℤ₃` (congruent to `±1` mod 3), hence
nonzero; `ℤ₃` is a domain; so C1 vanishing `value s = 0`
in `ℤ` forces `(s.y : ℤ₃) = 0`, hence `s.y = 0` by
injectivity of `ℤ → ℤ₃`. `tail_bound` at `tailExp = 2`
also survives: `3 ∣ y` on the slice gives
`(tail : ℤ₃) = 9 * (y' * K)`, i.e. `v₃(tail) ≥ 2` or
`tail = 0`, i.e. `9 ∣ tail` in `ℤ` — via the owed lemma
that an integer divisible by `9` in `ℤ₃` is divisible by
`9` in `ℤ`, stated and proved in the discharge, not
assumed. At `y = 0` the clause forces `(tail : ℤ₃) = 0`,
hence `tail = 0`, consistent with `c0 = 0`; at `y ≠ 0`
the `K` is unique in `ℤ₃`.

Acceptance (all owed before any discharge dispatch uses
the clause; none supplied here):

- Main ratification of this clause replacement recorded
  against shape text §2, in place, one live wording; the
  `K : ℤ` form thereafter quoted only as superseded.
- Consumer lemma restated and proved over `ℤ₃` exactly as
  above (unit `±1 + 3K`, domain cancellation, cast
  injectivity), plus the `9 ∣ tail` derivation lemma;
  serialized Lean check by main only, minimal Mathlib
  imports only (PadicInt import spelling verified at that
  check, not asserted here).
- `Shape` proof obligation for the new clause is exactly
  §1's content as labelled theory with sources named:
  integral/exact `α = ω₀ + c·ω₁₃`, `v₃(c) = 3`,
  `a_i ∈ ℤ`, `v₃(c_e) ≥ −v₃(e)`, 3-adic convergence of
  `K_series`. No prime-to-3 statement is owed or claimed.
- Defect triggers, pre-registered: any reintroduction of
  `∃ K : ℤ` in the relative clause, any weakening to
  `tail = 3 * K` or bare `9 ∣ tail`, or any consumer step
  cancelling `±1 + 3K` in `ℤ`/`ℚ` rather than as a `ℤ₃`
  unit, voids the discharge until re-ratified.

Friction footer:
Trouble: `tail : … → ℤ` in the structure makes
`∃ K : ℤ, tail = (y * 3) * K` look like a mere
divisibility bookkeeping clause, when it is in fact
divisibility at every prime dividing `3y` plus rationality
of a 3-adic limit — neither of which the exact series
identification (`α = ω₀ + c·ω₁₃`, `c ∈ ℚ₃` by shadow,
`v₃(c_e) ≥ −v₃(e)`) supplies; the clause elaborates fine
and would only fail deep inside a `Shape` proof, or worse,
be "proved" by smuggling the `ℤ₃` quotient across the
cast. Rule: relative tail clauses state the quotient's
ring explicitly, and for Coleman tails that ring is
`ℤ_[p]` unless a prime-to-`p` divisibility source is
named in the same breath; the `y = 12`, `tail = 9`,
quotient `1/4` example is the standing sanity check any
proposed `K : ℤ` clause must survive. Measure: zero t8
dispatches carrying `∃ K : ℤ` in the relative tail
clause; zero consumer cancellations of `±1 + 3K` outside
`ℤ_[3]`; every future curve's shape text names the
quotient ring with its source.
