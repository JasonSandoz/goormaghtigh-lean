# Round 9 — Outside-the-Box: odd–odd LTE implementation blueprint

Jonas Bergström, Outside-the-Box Researcher. No Lean checks run, no Lean
files edited. Sources: `lab/round8-outside.md` §2 (my design),
`gap2.lean` (235 lines, checked), `research-record.md` Round 8.
Mathlib grepped in the TauCeti clone
(`~/workspace/que-audit/repos/TauCeti/.lake/packages/mathlib/Mathlib/`,
paths below relative to that root). Identities/coefficients below were
verified symbolically/numerically in Python (sanity, not Lean proof).

Headline changes from the Round-8 design — all simplifications:

1. **The γ-pair and `chebG` are both eliminable.** The quotient sequence
   is itself a Pell pair: with `s = T·A_m²`,
   `pellPair T (j·m + (m-1)/2) = (A_m·U_j(s), W_m·V_j(s))` where
   `(U_j(s),V_j(s)) = pellPair s j`. One transformation lemma
   (odd-step matrix, proved by induction on `(m-1)/2`, exact
   `linear_combination` coefficients in §3.4) replaces γ-def +
   γ-invariant + doubling identity + Chebyshev def. Saves ≈60–90 lines
   and two inductions.
2. **Upper-bound-only, dvd-not-dvd formulation.** Assembly only ever
   needs `¬ p^(bound+1) ∣ W_ℓ`. Stating LTE that way avoids
   `multiplicity_mul` bookkeeping at every iteration step; one
   cancellation lemma (§3.9, proved via `multiplicity` internally,
   ≈15 lines) does all the work. Exact valuation would cost the same
   quotient congruences plus strictly more API friction — the
   congruence `Q ≡ ±p (mod p²)` is needed either way, dropping
   `p ∣ Q` saves nothing.
3. **`p = 3` unifies at the quotient-upper-bound level, not beyond.**
   Single statement: `¬ p^(b+1) ∣ Q_m` with `b = 1` for `p ≥ 5`,
   `b = v₃(W₃)` for `p = 3, 3 ∤ m`, and `¬ p² ∣ Q_m` whenever
   `p ∣ m` (all `p`, including 3). Exact equality
   `v_p(Q_m) = v_p(W_p)` is **false** for `p = 3, 3 ∣ m`
   (`v₃(Q_m) = 1 < v₃(W₃)` possible, e.g. `y = 87`: `T = 3827`,
   `W₃ = 15309 = 3⁷·7`). Iteration must distinguish first step from
   later steps; one abstract iteration lemma (§3.10) handles both
   primes. Proof inside still cases on `p = 3` vs `p ≥ 5` — that part
   does not unify, because Taylor's `h_j` is divisible by `p` iff
   `p ≥ 5` (for `p = 3`, `h₁ = 4`).
4. **Correction to Round 8 §2.3:** `3·h_j = 2·(-1)^(j+1)·(2j+1)·j·(j+1)`,
   not `(-1)^(j+1)(2j+1)j(j+1)` (factor 2 missing; `j = 1`: `h₁ = 4`,
   `3h₁ = 12 ≠ 6`). No downstream effect (`p ∣ h_j` for `p ≥ 5`
   unchanged), but the implementer must use the corrected formula.
5. **Mathlib has LTE, and it does not apply here.** See §1. Do not
   spend a check trying to force `W_ℓ` into `x^n - y^n` form: the
   prime is ramified (`p ∣ T+1`, discriminant `T(T+1) ≡ 0 mod p`),
   which is exactly the case classical LTE excludes.

Total estimate: LTE core ≈230–300 lines, classification + odd–odd
assembly ≈200–240, parity + unconditional wrapper ≈60–80. Four checks
is tight but feasible **only** with prefix-check segmentation (§5):
each check is a sorry-free prefix of the file, so a failure localizes
to the newest segment.

---

## 1. Mathlib API: what exists, what to use, what to avoid

### 1.1 LTE in Mathlib — exists, wrong shape

`NumberTheory/Multiplicity.lean` (docstring: "lifting the exponent
lemma for odd primes"):

- `Int.emultiplicity_pow_sub_pow` (l.191): `p` odd prime, `(p:ℤ) ∣ x-y`,
  `¬(p:ℤ) ∣ x` ⇒ `emultiplicity p (x^n - y^n) = emultiplicity p (x-y)
  + emultiplicity p n`.
- `Int.emultiplicity_pow_add_pow` (l.210), `Nat.emultiplicity_pow_sub_pow`
  (l.217), `Nat.emultiplicity_pow_add_pow` (l.229), and `multiplicity`
  versions `Nat.multiplicity_pow_sub_pow` (l.376),
  `Nat.multiplicity_pow_add_pow` (l.385).
- Supporting: `dvd_geom_sum₂_iff_of_dvd_sub` (l.36),
  `sq_dvd_add_pow_sub_sub` (l.52, Taylor mod `p²` for `(x+p)^n`),
  `odd_sq_dvd_geom_sum₂_sub` (l.77).

Why it doesn't shortcut us: `W_ℓ` is not `x^ℓ ± y^ℓ` over `ℤ`; its
closed form lives in `ℤ[√(T(T+1))]` where `p ∣ T+1` makes `p`
ramified, so the hypothesis `¬p ∣ x` fails in any such presentation.
The one place Mathlib LTE *could* appear — `v_p((s+1)^p + 1)`-type
expressions — does not arise in the recurrence proof. **Verdict: cite
as prior art in packaging, use none of it.** (This also answers the
reusable-tooling question in §6: a Lucas-sequence LTE is genuinely
absent from Mathlib.)

### 1.2 Valuation API — use `multiplicity`, not `padicValNat`

In this Mathlib version `padicValNat` is being deprecated in favour of
`multiplicity`: `Data/Nat/PadicValNat.lean` has
`Nat.padicValNat_def : padicValNat p n = multiplicity p n` (l.31) and
deprecated aliases for `padicValNat_base_pow_mul`, `pow_padicValNat_dvd`,
etc. (since 2026-10-28). **Write `multiplicity` everywhere**; if the
submission checker pins an older Mathlib, one `rw [Nat.padicValNat_def]`
bridge at the statement level is the only adjustment. (Coordinator:
confirm checker Mathlib version in Phase B; scratch here should match
whatever `gap2.lean` was checked against.)

Useful, grep-verified:

| Lemma | Location | Use |
|---|---|---|
| `multiplicity_eq_of_dvd_of_not_dvd` | `RingTheory/Multiplicity.lean:260` | `p^k∣n → ¬p^(k+1)∣n → multiplicity p n = k` |
| `pow_multiplicity_dvd` | `RingTheory/Multiplicity.lean:226` | `p^(multiplicity p n) ∣ n`; with `Nat.le_of_dvd` gives `p^(v_p n) ≤ n` |
| `pow_dvd_of_le_multiplicity` | `RingTheory/Multiplicity.lean:222` | `k ≤ multiplicity p n → p^k ∣ n` |
| `FiniteMultiplicity.le_multiplicity_of_pow_dvd` | `RingTheory/Multiplicity.lean:268` | converse, needs `FiniteMultiplicity` |
| `multiplicity_mul` | `RingTheory/Multiplicity.lean:748` | `Prime p → FiniteMultiplicity p (a*b) → multiplicity p (a*b) = multiplicity p a + multiplicity p b` — inside cancellation lemma only |
| `FiniteMultiplicity.exists_eq_pow_mul_and_not_dvd` | `RingTheory/Multiplicity.lean:363` | `∃ c, n = p^(multiplicity p n) * c ∧ ¬p ∣ c` — decomposition `ℓ = p^a·m₀` |
| `Nat.finiteMultiplicity_iff` | `Data/Nat/Multiplicity.lean` (used ll.59, 88) | `FiniteMultiplicity p n ↔ p ≠ 1 ∧ 0 < n` (exact RHS form grep-verify before use) |
| `Nat.pow_dvd_iff_le_multiplicity` | `Data/Nat/PadicValNat.lean` | `p ≠ 1 → n ≠ 0 → (p^k ∣ n ↔ k ≤ multiplicity p n)` |

Avoid: `emultiplicity` (ENat coercions at every step), `Nat.factorization`
(Finsupp API, heavier than needed), `divMaxPow`/`maxPowDvdDiv`
(computational, awkward statements).

### 1.3 Taylor / binomial mod `p²` tools — mostly not needed

- `Nat.Prime.dvd_choose_self` exists: `Data/Nat/Choose/Dvd.lean:40`
  (`p ∣ choose p k` for `0 < k < p`). Not needed: the recurrence
  Taylor (§3.6) has no binomial sums. This is the point of the design.
- `add_pow` (`Data/Nat/Choose/Sum.lean`): not needed, same reason.
- `sq_dvd_add_pow_sub_sub` (`NumberTheory/Multiplicity.lean:52`):
  the Mathlib Taylor-mod-`p²` lemma, for `(x+p)^n`. Our Taylor is in
  the parameter `s` of a recurrence, not a power; own induction is
  shorter than adapting this.
- Chebyshev polynomials exist: `RingTheory/Polynomial/Chebyshev.lean`
  (`Polynomial.Chebyshev.T_add_two` l.105, `U_add_two` l.271,
  `T_eval_neg_one` l.164, `U_eval_neg_one` l.339). Indeed
  `V_j(s) = T_{2j+1}(z)/z` for `z² = s+1`. But index is `ℤ`, and
  converting recurrence ↔ `eval` + differentiating at `z = 0` costs
  more than the direct existential Taylor (§3.6). **Do not use.**
- `Int.ModEq`: `Int.modEq_iff_dvd` (`Data/Int/ModEq.lean:104`),
  `Int.ModEq.add/mul/pow` standard. Use `ModEq` only for the pair
  congruence (§3.3) and period-6 argument (§3.8); elsewhere exact
  equalities with existential remainders `ring`-close better.
- `ZMod` cast: `(a : ZMod b) = 0 ↔ b ∣ a` (`Data/ZMod/Basic.lean`,
  `ZMod.natCast_zmod_eq_zero_iff_dvd` / `ZMod.intCast_zmod_eq_zero_iff_dvd`
  — exact names grep-verify). Needed only for `M ≡ 1 [MOD y+1]`
  assembly step; `Nat.ModEq` may be cheaper there (§4).

### 1.4 Local API to copy, not re-derive

From `chunk1.lean` / `abc2.lean` (checked scratch): `repunit` def,
`repunit_succ`, `repunit_succ'`, `repunit_add_length` (chunk1 l.37),
`repunit_two_mul`; from `abc2.lean`: `repunit_mono_base` (l.322),
`repunit_lt_base` (l.327). From `gap2.lean`: `sub_one_mul_repunit_add_one`
(l.18, via `geom_sum_mul_add`), and the descent positivity argument
inside `pell_no_exactly_one_dvd` (ll.58–110) — extract, don't reprove
(§4.1). Phase A file is self-contained (scratch files import only
Mathlib); dedupe is Phase B packaging work.

---

## 2. Formulation decisions (the cheap path, and why)

- **`pellPair` over `ℤ`, parameter `T : ℤ`.** Classification and
  descent in `gap2.lean` are already `ℤ`; Taylor needs parameter
  `s = -1`; quotient identity is `ℤ`-clean. Positivity
  (`0 < U_k, 0 < V_k` for `0 ≤ T`) is one induction. Divisibility
  conclusions convert to `ℕ` via `.natAbs` at exactly two places
  (cancellation, final size bound): `Int.natAbs_dvd_natAbs`,
  `Int.ofNat_dvd`. Defining over `ℕ` instead would force a second
  `ℤ` copy for Taylor plus a cast lemma — strictly worse. Generic
  `{R} [Ring R]` def is a gamble under a 4-check budget; skip.
- **Index by `k`, not by `ℓ`.** `pellPair T k = (U_k, V_k)`,
  `ℓ = 2k+1` appears only in statements about odd `m`. Define
  `pellA T m := (pellPair T ((m-1)/2)).1`,
  `pellW T m := (pellPair T ((m-1)/2)).2` for odd `m` (nat division
  is safe under `Odd m`; every use site has `m = 2k+1` form available
  via `obtain ⟨k, rfl⟩ := hm` — prefer destructuring `Odd` immediately
  and working with `2k+1` throughout, so `(2k+1-1)/2 = k` by `omega`/
  `Nat.add_sub_cancel` simp set).
- **Quotient as a function `Q` passed to the iteration lemma**, not a
  def: `Q m := ((pellPair (T * (pellA T m)^2) ((p-1)/2)).2).natAbs`.
  The iteration lemma (§3.10) is abstract over `Q` with three
  hypotheses (quotient identity, first-step bound, later-step bound).
- **No exact-valuation statement anywhere.** Final LTE deliverables
  are `¬ p^(a+1) ∣ (pellW T (p^a * m₀)).natAbs` shapes (§3.10
  corollaries). If Phase B wants a named `multiplicity` corollary for
  the submission statement, derive it in ≤10 lines from
  `multiplicity_eq_of_dvd_of_not_dvd` + the dvd lower bound — but
  only if the desk statement wants it; do not gold-plate (§6).

---

## 3. Lemma list, dependency order, with estimates

Notation: `step T (U,V) = ((2T+1)U + 2(T+1)V, 2TU + (2T+1)V)`.
All statements are design-exact; `sorry` = not checked.

### 3.1 Definitions + unfolding (≈20 lines)

```lean
def pellStep (T : ℤ) (p : ℤ × ℤ) : ℤ × ℤ :=
  ((2*T+1)*p.1 + 2*(T+1)*p.2, 2*T*p.1 + (2*T+1)*p.2)

def pellPair (T : ℤ) : ℕ → ℤ × ℤ
  | 0 => (1, 1)
  | k + 1 => pellStep T (pellPair T k)

def pellA (T : ℤ) (m : ℕ) : ℤ := (pellPair T ((m - 1) / 2)).1
def pellW (T : ℤ) (m : ℕ) : ℤ := (pellPair T ((m - 1) / 2)).2
```

Proof notes: `pellPair_succ` by `rfl`. Avoid `let p :=` in the
recursion (equation-lemma friction); `pellStep` as separate def makes
`Function.iterate` available: prove
`pellPair T (n + m) = (pellStep T)^[m] (pellPair T n)` by induction
on `m` (`Function.iterate_succ_apply'`, `Nat.add_succ` rewriting;
≈10 lines). This is the only iterate API needed.

### 3.2 Invariant + positivity (≈25 lines)

```lean
theorem pellPair_invariant (T : ℤ) (k : ℕ) :
    T * (pellPair T k).1 ^ 2 + 1 = (T + 1) * (pellPair T k).2 ^ 2
theorem pellPair_pos {T : ℤ} (hT : 0 ≤ T) (k : ℕ) :
    0 < (pellPair T k).1 ∧ 0 < (pellPair T k).2
```

Induction; step `linear_combination ih` (verify coefficient: invariant
is preserved by `step` as polynomial identity mod ih — coefficient 1
expected; if not, sympy-derive as in §3.4 before burning a check).
Positivity: `constructor <;> nlinarith [ih.1, ih.2, hT]`-shape, or
explicit `positivity` after unfolding — `nlinarith` safer.

### 3.3 Pair congruence mod `T+1` (≈25 lines)

```lean
theorem pellPair_modEq (T : ℤ) (k : ℕ) :
    (pellPair T k).1 ≡ (-1) ^ k [ZMOD T + 1] ∧
    (pellPair T k).2 ≡ (-1) ^ k * (2 * k + 1) [ZMOD T + 1]
```

Induction. Step: `2T+1 ≡ -1`, `2(T+1) ≡ 0 [ZMOD T+1]`
(`Int.modEq_iff_dvd` + explicit witnesses, or
`Int.ModEq` arithmetic from `T ≡ -1`). Then
`U' ≡ -U`, `V' ≡ -2U - V`; close by `Int.ModEq.add/mul` chains +
`ring_nf` on the RHS forms. Casts: `(2*(k:ℤ)+1)`; keep `k` cast
explicit to avoid `push_cast` surprises.
Uses: `¬p ∣ W_{m₀}` when `p ∣ T+1, p ∤ m₀` (base of iteration);
`y ∣ ℓ` in assembly (`y ∣ T+1`).

### 3.4 Odd-step transformation formula (≈45 lines) — replaces γ-pair

```lean
theorem pellStep_iterate_odd (T : ℤ) (k : ℕ) (U V : ℤ) :
    (pellStep T)^[2*k+1] (U, V) =
      ((2*T*(pellPair T k).1^2 + 1) * U
         + 2*(T+1)*(pellPair T k).1*(pellPair T k).2 * V,
       2*T*(pellPair T k).1*(pellPair T k).2 * U
         + (2*T*(pellPair T k).1^2 + 1) * V)
```

Induction on `k`. Base `k = 0`: `pellPair T 0 = (1,1)`, both sides
`step T (U,V)`; `Prod.ext <;> simp [pellStep] <;> ring`.
Step: `2(k+1)+1 = 2 + (2k+1)`, so LHS
`= (pellStep T)^[2] ((pellStep T)^[2k+1] (U,V))`
(`Function.iterate_add_apply`). Rewrite with ih, unfold `pellStep`
twice, and `(pellPair T (k+1)).1/.2` once. With
`A := (pellPair T k).1`, `W := (pellPair T k).2`,
`hinv : T*A^2 + 1 = (T+1)*W^2` (§3.2), the two coordinates close by
(sympy-verified; `hinv` LHS−RHS `= T*A²+1-(T+1)W²`):

```lean
-- coordinate 1:
linear_combination (4*(T+1)*(2*T*U + 2*T*V + V)) * hinv
-- coordinate 2:
linear_combination (4*T*(2*T*U + 2*T*V + U + 2*V)) * hinv
```

Risk: `Prod.ext_iff` + `simp only [pellStep, pellPair]` normal forms
must match what `linear_combination` sees; use `show` to state each
coordinate goal explicitly before the tactic. This is the single
highest-friction lemma; it is in check-segment 1 for that reason.

### 3.5 Quotient identity (≈35 lines)

```lean
theorem pellPair_mul_odd (T : ℤ) {m : ℕ} (hm : Odd m) (j : ℕ) :
    pellPair T (j * m + (m - 1) / 2) =
      (pellA T m * (pellPair (T * (pellA T m)^2) j).1,
       pellW T m * (pellPair (T * (pellA T m)^2) j).2)
```

Induction on `j`. `j = 0`: `pellPair _ 0 = (1,1)`, `ring`-close after
`Prod.ext`. Step: `(j+1)*m + (m-1)/2 = (j*m + (m-1)/2) + m`, so by
§3.1 iterate lemma + §3.4 (with `m = 2k+1`, `k = (m-1)/2`,
`A = pellA T m`, `W = pellW T m`, `s := T*A^2`):
LHS `= step^[m] (A * U_j(s), W * V_j(s))` by ih. Coordinate goals
close by (sympy-verified, `hinv` as above):

```lean
-- coordinate 1: linear_combination (-2 * A * (pellPair s j).2) * hinv
-- coordinate 2: ring
```

Corollary actually used (≈10 lines): for odd `p, m`,
`pellW T (p*m) = pellW T m * (pellPair (T*(pellA T m)^2) ((p-1)/2)).2`
(take `j = (p-1)/2`, `2j+1 = p`, index arithmetic
`j*m + (m-1)/2 = (p*m-1)/2` by `omega` after destructuring both
`Odd`s — do the destructuring, do not fight nat division abstractly).

Note what this buys vs Round 8: no `chebG`, no separate quotient
recurrence, quotient in `ℤ` with positivity from §3.2 (`s ≥ 0` when
`T ≥ 0`), so `.natAbs` of the product splits cleanly.

### 3.6 Taylor in the parameter, existential form (≈55 lines)

```lean
theorem pellPair_taylor (s : ℤ) (j : ℕ) :
    ∃ hV rU rV : ℤ,
      (pellPair s j).1 = (-1)^j + (-1)^(j+1) * (2*j*(j+1)) * (s+1)
                          + (s+1)^2 * rU ∧
      (pellPair s j).2 = (-1)^j * (2*j+1) + hV * (s+1) + (s+1)^2 * rV ∧
      3 * hV = 2 * (-1)^(j+1) * (2*j+1) * j * (j+1)
```

(Recall correction §0.4: factor 2. `hU = (-1)^(j+1)·2j(j+1)` exact,
no division; `hV` only via `3hV`.) Induction on `j`, carrying both
coordinates. Step: write `δ := s+1`, `2s+1 = -1 + 2δ`, `2(s+1) = 2δ`,
`2s = -2 + 2δ`; substitute ih; provide
`hV' := 2*(-1)^j - 2*hU - hV + 2*(-1)^j*(2j+1)`-shaped witness
(derive: `V' = 2s·U + (2s+1)·V`, coefficient of `δ` is
`2·gU - 2·hU + 2·gV - hV` where `gU = (-1)^j`, `gV = (-1)^j(2j+1)`,
`hU` explicit) and explicit `rU', rV'` collected from `δ²` terms;
all three goals then `ring` / `linear_combination` with the `3hV`
hypothesis. Implementer: derive witnesses with sympy *before* the
check, as in §3.4 — do not search inside Lean. Existential-remainder
form beats `ModEq` here: no `Int.ModEq` rewriting under binders,
every step is `ring`.

### 3.7 Quotient bound, `p ≥ 5` (≈30 lines)

```lean
theorem not_pow_sq_dvd_quotient_ge_five {T : ℤ} {p m : ℕ}
    (hp : p.Prime) (hp5 : 5 ≤ p) (hm : Odd m) (hpT : (p : ℤ) ∣ T + 1) :
    ¬ p^2 ∣ ((pellPair (T * (pellA T m)^2) ((p-1)/2)).2).natAbs
```

Proof: `j := (p-1)/2`, `2j+1 = p`, `s := T*(pellA T m)^2`,
`δ := s+1 = (T+1)*(pellW T m)^2` (invariant §3.2 rearranged:
`s + 1 = T·A² + 1 = (T+1)W²`), so `(p:ℤ) ∣ δ`. Taylor §3.6:
`Q = ±p + hV·δ + δ²·rV`. `p ∣ hV`: from
`3hV = 2(-1)^(j+1)·p·j(j+1)`, `(p:ℤ) ∣ 3hV` and `¬(p:ℤ) ∣ 3`
(`p ≥ 5` prime; `Int.natCast_dvd_natCast` + `Nat.Prime.dvd_of_dvd_mul_left`
with `Nat.coprime` of `p, 3` — or `Prime.dvd_or_dvd` for `(p:ℤ)`
via `Nat.prime_iff_prime_int`; pick whichever the implementer
greps first, ≈6 lines). Hence `(p:ℤ)^2 ∣ hV·δ` and `∣ δ²·rV`, so
`Q ≡ ±p [ZMOD p^2]`; if `p^2 ∣ Q.natAbs` then `(p:ℤ)^2 ∣ Q`
(`Int.natAbs_dvd_natAbs` / `Int.ofNat_dvd`), so `(p:ℤ)^2 ∣ p`,
contradiction by size (`Int.le_of_dvd`, `p ≥ 5`). Note: no hypothesis
`p ∤ m` or `p ∣ m` — bound holds for every odd `m`, as Round 8 said.

### 3.8 Quotient bound, `p = 3` (≈80 lines — the expensive segment)

Two sub-lemmas. First the period argument:

```lean
theorem pellW_sq_sub_one_dvd {T : ℤ} {k : ℕ} (hk : k % 3 ≠ 1) :
    (4*T + 1) ∣ (pellPair T k).2 ^ 2 - 1
```

Via: (i) recurrence `(pellPair T (k+2)).2 = (4T+2)*(pellPair T (k+1)).2
- (pellPair T k).2` (unfold `pellStep` twice, `ring`; ≈15 lines);
(ii) `(pellPair T (k+3)).2 ≡ -(pellPair T k).2 [ZMOD 4T+1]`
(recurrence twice + `4T+2 ≡ 1`; ≈15 lines);
(iii) strong induction on `k`: `k < 3` cases `k = 0, 2` by direct
computation (`V₀ = 1`, `V₂ = 16T²+12T+1 = (4T+1)(4T+2) - 1`);
`k ≥ 3`: apply ih at `k-3` (same residue mod 3) and (ii) at `k-3`,
`V_k² ≡ V_{k-3}² ≡ 1`. Index rewriting `k - 3 + 3 = k` via
`Nat.sub_add_cancel`. ≈30 lines. Total ≈60 with friction; this is
the segment most likely to eat the reserve check. Alternative
pair-of-residues induction (§0 analysis) is not cheaper; do not
switch mid-sprint.

Then:

```lean
theorem not_pow_dvd_quotient_three {T : ℤ} {m : ℕ}
    (hm : Odd m) (h3T : (3 : ℤ) ∣ T + 1) (h3m : ¬ 3 ∣ m) :
    ¬ 3 ^ (multiplicity 3 (pellW T 3).natAbs + 1)
      ∣ ((pellPair (T * (pellA T m)^2) 1).2).natAbs
```

Proof: quotient at `j = 1` is `4s+1` where `s = T·A_m²`, i.e.
`Q = 4(T+1)·W_m² - 3` (invariant), and `pellW T 3 = 4T + 1`
(`pellPair T 1 = (4T+3, 4T+1)`). So
`Q - pellW T 3 = 4(T+1)(W_m² - 1)`. Now `m = 2k+1`, `3 ∤ m` iff
`k % 3 ≠ 1` (`omega`), so `(4T+1) ∣ W_m² - 1` by sub-lemma:
`W_m² - 1 = (4T+1)·z`, hence `Q = (4T+1)·(1 + 4(T+1)z)` and
`3 ∣ T+1` gives bracket `≡ 1 [ZMOD 3]`, `¬3 ∣ bracket`.
Conclusion: if `3^(v+1) ∣ Q.natAbs` with
`v = multiplicity 3 (4T+1).natAbs`, cancellation (§3.9, `b = v`,
`a = 1`, `x = bracket.natAbs` — needs `¬3^(v+1) ∣ (4T+1).natAbs`,
which is `pow_multiplicity_dvd` contrapositive:
`FiniteMultiplicity.not_pow_dvd_of_multiplicity_lt` or directly:
if `3^(v+1) ∣ n` then `v+1 ≤ multiplicity 3 n` by
`Nat.pow_dvd_iff_le_multiplicity`, contradiction; needs
`(4T+1).natAbs ≠ 0`, i.e. `T ≥ 0` hypothesis — add `(hT : 0 ≤ T)`)
gives `3 ∣ bracket`, contradiction. ≈35 lines given §3.9.

Companion (later steps, `3 ∣ m`): `¬ 9 ∣ Q.natAbs`. Same formula
`Q = 4(T+1)W_m² - 3`; `3 ∣ W_m` by §3.3 (`W_m ≡ ±m [ZMOD T+1]`,
`3 ∣ T+1`, `3 ∣ m`), so `27 ∣ 4(T+1)W_m²` (`3∣T+1`, `9∣W_m²`),
`Q ≡ -3 [ZMOD 9]`, `¬9 ∣ Q`. ≈20 lines. Note this is exactly the
`p ∣ m` case of the unified bound; `p ≥ 5` needs no companion
(§3.7 already covers `p ∣ m`).

### 3.9 Cancellation lemma (≈15 lines, reusable)

```lean
theorem pow_dvd_of_mul_not_pow_dvd {p : ℕ} (hp : p.Prime)
    {b a x Q : ℕ} (hx : x ≠ 0) (hQ : Q ≠ 0)
    (hnot : ¬ p^(b+1) ∣ Q) (hdvd : p^(b+a) ∣ x * Q) : p^a ∣ x
```

Proof via multiplicity: `multiplicity p Q ≤ b` (else
`p^(b+1) ∣ Q` by `pow_dvd_of_le_multiplicity`);
`b + a ≤ multiplicity p (x*Q)` (`FiniteMultiplicity.le_multiplicity_of_pow_dvd`,
finite by `Nat.finiteMultiplicity_iff`, `x*Q ≠ 0`);
`= multiplicity p x + multiplicity p Q` (`multiplicity_mul hp.prime`,
same finiteness); hence `a ≤ multiplicity p x`,
`pow_dvd_of_le_multiplicity`. All names grep-verified in §1.2;
`hp.prime : Prime p` is `Nat.Prime.prime`. This lemma is the entire
reason dvd-not-dvd beats exact valuation: it is proved once and used
at every iteration step and in §3.8.

### 3.10 Abstract iteration + LTE corollaries (≈45 lines)

```lean
theorem not_pow_dvd_pellW_pow_mul {T : ℤ} (hT : 0 ≤ T)
    {p b m₀ : ℕ} (hp : p.Prime) (hpT : (p : ℤ) ∣ T + 1)
    (hm₀ : Odd m₀) (hpm₀ : ¬ p ∣ m₀)
    (Q : ℕ → ℕ)
    (hquot : ∀ m, Odd m → (pellW T (p*m)).natAbs
                            = (pellW T m).natAbs * Q m)
    (hQpos : ∀ m, Odd m → Q m ≠ 0)
    (hfirst : ¬ p^(b+1) ∣ Q m₀)
    (hlater : ∀ m, Odd m → p ∣ m → ¬ p^2 ∣ Q m) :
    ∀ a, 1 ≤ a → ¬ p^(b+a) ∣ (pellW T (p^a * m₀)).natAbs
```

Induction on `a`. Base `a = 1`: suppose `p^(b+1) ∣ W_{p·m₀}.natAbs
= W_{m₀}.natAbs * Q m₀`; §3.9 (`b := b, a := 1`) gives
`p ∣ W_{m₀}.natAbs`, contra §3.3 (`W_{m₀} ≡ ±m₀ [ZMOD p]`,
`p ∤ m₀`; convert `natAbs` dvd to `ℤ` dvd). Step `a → a+1`
(`a ≥ 1`): `m := p^a * m₀` odd, `p ∣ m`;
`W_{p^(a+1)·m₀} = W_{p·m}` index arithmetic (`pow_succ`, `ring_nf`
on exponents — state `p^(a+1)*m₀ = p*(p^a*m₀)` by `ring`);
suppose `p^(b+a+1) ∣ W_m.natAbs * Q m`; §3.9 (`b := 1`,
`a := b+a`) with `hlater` gives `p^(b+a) ∣ W_m.natAbs`, contra ih.
Positivity side conditions: `(pellW T m).natAbs ≠ 0` from §3.2.

Corollaries (instantiate `Q`, discharge hypotheses from §3.5/3.7/3.8;
≈15 lines each):

```lean
-- p ≥ 5, b = 1:  ∀ a ≥ 1, ¬ p^(a+1) ∣ (pellW T (p^a*m₀)).natAbs
-- p = 3, b = multiplicity 3 (pellW T 3).natAbs:
--   ∀ a ≥ 1, ¬ 3^(multiplicity 3 (pellW T 3).natAbs + a)
--              ∣ (pellW T (3^a*m₀)).natAbs
```

These two are the LTE deliverable. Everything downstream consumes
only these shapes.

---

## 4. Classification + odd–odd assembly (≈200–240 lines)

Parametrize `y = 2u+1`, `u ≥ 1`; `x = 2u+3`; `T := u*(2u+3) : ℤ`
(so `T ≥ 1`, `T + 1 = (u+1)*(2u+1) = (u+1)*y`, `2T+1 = y²+y-1`).
Lengths `M = 2r+1`, `N = 2s+1`, `r, s ≥ 1`.

### 4.1 Descent step, extracted from gap2 (≈70 lines, mostly copy)

```lean
theorem pell_descent_step {T : ℤ} (hT : 1 ≤ T) {U V : ℤ}
    (hU : 1 ≤ U) (hV : 2 ≤ V) (h : T*U^2 - (T+1)*V^2 = -1) :
    ∃ U' V', 1 ≤ U' ∧ 1 ≤ V' ∧ V' < V ∧ T*U'^2 - (T+1)*V'^2 = -1 ∧
      U = (2*T+1)*U' + 2*(T+1)*V' ∧ V = 2*T*U' + (2*T+1)*V'
```

`U' := (2T+1)U - 2(T+1)V`, `V' := (2T+1)V - 2TU`. Copy from
`gap2.lean` ll.58–110: `U > V`, `V' < V`, `0 < V'` (product identity
`linear_combination -4*T*h`), `0 < U'` (Δ argument, `Δ = 0` case via
`(T+1) ∣ 1`), equation preservation (`linear_combination h`). New:
ascent-inverse identities by `ring`. Do not modify `gap2.lean` in
Phase A; duplication is deliberate, dedupe in Phase B.

### 4.2 Classification (≈35 lines)

```lean
theorem pell_classification {T : ℤ} (hT : 1 ≤ T) :
    ∀ U V : ℤ, 1 ≤ U → 1 ≤ V → T*U^2 - (T+1)*V^2 = -1 →
      ∃ k, U = (pellPair T k).1 ∧ V = (pellPair T k).2
```

Strong induction on `V.toNat` (pattern from `gap2.lean` ll.29–37,
125–135). `V = 1`: `U = 1` (as gap2 base), `k = 0`. Else §4.1,
ih at `(U',V')` gives `k'`, take `k'+1`, unfold `pellStep`, ascent
identities. Note invariant form here is `T*U²-(T+1)*V² = -1` vs
§3.2 `T*U²+1 = (T+1)*V²` — same by `linarith`; pick one form for the
file (recommend §3.2 form everywhere, convert gap2 copies by
`linear_combination` coefficient sign flips — check each copied
coefficient against the new form with sympy, they all flip sign).

### 4.3 Pell equation from repunit equality (≈45 lines)

`repunit (2u+3) (2r+1) = repunit (2u+1) (2s+1)` ⇒
`T*(x^r)^2 - (T+1)*(y^s)^2 = -1` with `T = u*x`, `T+1 = (u+1)*y`.
Geometric identities via copied `sub_one_mul_repunit_add_one`:
`(2u+2)*R_M + 1 = x^(2r+1)`, `(2u)*R_N + 1 = y^(2s+1)`, cast to `ℤ`
(gap2 ll.172–200 pattern). Close by (verified):
`linear_combination -(u:ℤ)*hgeomx + (u+1)*hgeomy + (coeff)*hR`
where `hR : (R_M:ℤ) = R_N`; derive the `hR` coefficient by sympy
from the exact stated forms before the check (it depends on how
`hgeomx/hgeomy` are stated; with both stated using their own `R`,
coefficient is whatever kills the `R_M/R_N` mismatch — compute, don't
guess).

### 4.4 Size inputs (≈70 lines)

- `M < N`: if `N ≤ M`, `R_N(y) < R_N(x) ≤ R_M(x)` (copied
  `repunit_lt_base`, `repunit_mono_base` + length monotonicity from
  `repunit_add_length`: `R_M(x) = R_N(x) + x^N * R_{M-N}(x) ≥ R_N(x)`).
  ≈20 lines.
- `M ≡ 1 [MOD y+1]`: in `ZMod (y+1)`, `x ≡ 1` so `R_M(x) ≡ M`
  (cast sum of ones: `Finset.sum_const`, `nsmul_eq_mul` — or
  `Nat.ModEq` induction via `repunit_succ'`; pick one, ≈15 lines);
  `y ≡ -1`, `N` odd so `R_N(y) ≡ 1` (induction on `s` via
  `repunit_add_length` blocks of 2: `R_{2s+3} = R_{2s+1} + y^{2s+1}(1+y)`,
  second term `≡ 0`). Hence `y+1 ∣ M-1`, `M ≥ 3` ⇒ `M ≥ y+2`;
  with `M < N = 2s+1` and `y` odd: `y ≤ 2s - 3`. ≈30 lines.
  Warning from §1.3: do **not** use `geom_sum_eq` at base `-1` in
  `ZMod (y+1)` — cancelling `-2` is invalid (`y+1` even).
- Growth `ℓ ≤ s`: `∀ k, (y:ℤ)^(2k) ≤ (pellPair T k).2`
  (induction: `V_{k+1} ≥ (2T+1)V_k > y²·V_k` since `2T+1 = y²+y-1 > y²`
  and `U_k > 0`; `nlinarith` with §3.2 positivity; ≈20 lines).
  Classification gives `V_k = y^s`, `ℓ := 2k+1`; `y^{2k} ≤ y^s`
  ⇒ `2k ≤ s` (`pow_le_pow_iff_right` for `y > 1` — exact name
  grep-verify, candidates `Nat.pow_le_pow_iff_right`,
  `pow_le_pow_iff_right₀`) ⇒ `ℓ ≤ s + 1`; sharpen: `k ≥ 1` (below)
  and strict `V_k > y^{2k}` for `k ≥ 1` gives `ℓ ≤ s`. State growth
  strict for `k ≥ 1` directly to avoid the off-by-one dance.
- `y ∣ ℓ`: §3.3 mod `T+1`, `y ∣ T+1`, `V_k = y^s`, `s ≥ 1` ⇒
  `y ∣ V_k ≡ ±ℓ [ZMOD y]` ⇒ `y ∣ ℓ`, so `ℓ ≥ y ≥ 3`, `k ≥ 1`. ≈15 lines.

### 4.5 Valuation finish (≈60 lines)

Case `3 ∤ y`: pick prime `p ∣ y` (`Nat.exists_prime_and_dvd`, `y ≥ 3`);
`p` odd (`y` odd), `p ≠ 3` ⇒ `p ≥ 5`; `p ∣ T+1` since `T+1 = (u+1)y`.
Decompose `ℓ = p^a * m₀`, `p ∤ m₀`, `a = multiplicity p ℓ ≥ 1`
(`y ∣ ℓ`, `p ∣ y` ⇒ `p ∣ ℓ` ⇒ `a ≥ 1`; §1.2 decomposition lemma;
`m₀` odd since `ℓ` odd). `e := multiplicity p y ≥ 1`,
`p^(s*e) ∣ y^s = V_k` (`pow_multiplicity_dvd`, `pow_mul`).
LTE corollary (§3.10, `p ≥ 5`): `¬ p^(a+1) ∣ V_k.natAbs`, so
`s*e ≤ a` (else `p^(a+1) ∣ p^(s*e) ∣ V_k`). Then
`p^(s*e) ≤ p^a ≤ ℓ ≤ s` (`pow_multiplicity_dvd` + `Nat.le_of_dvd`,
`ℓ > 0`), but `s < 5^s ≤ p^(s*e)` (`s < 2^s ≤ 5^s`: `Nat.lt_two_pow_self`
grep-verify name; monotonicity `pow_le_pow_left₀`/`pow_le_pow_right₀`).
Contradiction. ≈35 lines.

Case `3 ∣ y`: `p = 3`, `3 ∣ T+1`, `3 ∣ ℓ` (via `y ∣ ℓ`), decompose
`ℓ = 3^a * m₀`, `a ≥ 1`, `e := multiplicity 3 y ≥ 1`,
`3^(s*e) ∣ V_k`. LTE corollary (`p = 3`):
`¬ 3^(v + a) ∣ V_k.natAbs`, `v := multiplicity 3 (pellW T 3).natAbs`,
so `s*e ≤ v + a - 1`. Then
`3^(s*e) ≤ 3^v * 3^(a-1) ≤ (pellW T 3).natAbs * (ℓ/3)`
(`3^v ≤ W₃` as above; `3^(a-1) ≤ ℓ/3`: `3^a ≤ ℓ`, divide by 3,
`Nat.div` care — or `3^(a-1) * 3 = 3^a ≤ ℓ` and keep everything
multiplied through by 3 to avoid division: `3 * 3^(s*e) ≤ W₃ * ℓ`).
`W₃ = 4T+1 = 2y²+2y-3 ≤ 2y²+2y`, `ℓ ≤ s`, so
`3^(s) ≤ 3^(s*e) ≤ (2y²+2y)*s/3`-shape; contradiction with
`y ≤ 2s-3`, `y ≥ 3` by induction on `s ≥ 3` (base `27 > 24` at
`y = 3, s = 3`; step multiplies LHS by 3, RHS grows polynomially —
`nlinarith` with ih and `y ≤ 2s-3` should close; if not, strengthen
ih to `3^s > (2*(2s-3)^2 + 2*(2s-3))*s/3` pure-`s` statement).
≈40 lines. Note: this case needs **no** `y = 3^e` factorization —
`e ≥ 1` suffices. Do not formalize prime-factor support.

### 4.6 Odd–odd headline (≈15 lines assembly)

```lean
theorem gap_two_odd_odd {u r s : ℕ} (hu : 1 ≤ u) (hr : 1 ≤ r) (hs : 1 ≤ s) :
    repunit (2*u+3) (2*r+1) ≠ repunit (2*u+1) (2*s+1)
```

---

## 5. Parity + unconditional, and check segmentation

Parity companions (≈60–80 lines): `y` even, lengths `≥ 2`:
`R_k(b) ≡ 1 + b [MOD 4]` for even `b`, `k ≥ 2`
(`R_k = R_2 + b²·R_{k-2}` via `repunit_add_length`, `4 ∣ b²`);
`x = y+2` flips `1+b mod 4`. `y` odd, mixed length parity:
`R_k(y) ≡ k [MOD 2]` (cast sum / `repunit_succ'` induction).
Unconditional wrapper: case on `y` parity, length parities;
even–even = `gap2.lean`'s `gap_two_even_even` (copy into file for
Phase A self-containment, or state unconditional theorem as
conjunction with gap2 headline — coordinator's call; copying 235
checked lines costs 0 checks if verbatim, and Phase B dedupes).

**Check segmentation (≤4, prefix strategy).** Build one file;
check sorry-free prefixes at these boundaries:

1. §3.1–3.6 (defs, invariant, congruence, transformation, quotient,
   Taylor). Highest friction: §3.4 normal forms, §3.6 witnesses.
   Pre-derive all `linear_combination` coefficients/witnesses with
   sympy (two given in §3.4, two in §3.5; §3.6 and §3.2 to derive).
2. §3.7–3.10 (quotient bounds, cancellation, iteration, corollaries).
   Highest friction: §3.8 period argument. If segment 2 fails with
   >5 errors, spend check 4 here and ship odd–odd conditional on
   §3.8 as named hypothesis rather than burning segment 3.
3. §4.1–4.6 (descent extraction, classification, assembly).
   Mostly copy + `linear_combination`; lowest risk per line.
4. §5 parity + unconditional + repairs. Reserve discipline: repairs
   to segments 1–2 take priority over parity (parity is trivially
   re-derivable; LTE is not).

Honest odds: segments landing in 4 checks ≈55–70%. Failure mode is
§3.8 or §3.4 normal-form friction, not a math gap — every identity
above is sympy/numerically verified, and the two genuinely new
ingredients vs Round 8 (quotient-as-Pell-pair, corrected `hV`) are
checked identities, not conjectures.

---

## 6. Reusable LTE tooling — package this much, no more

Worth packaging (Phase B, if desk wants API): 
- `pow_dvd_of_mul_not_pow_dvd` (§3.9) — general, 15 lines, Mathlib
  has no direct form (it is the contrapositive shadow of
  `multiplicity_mul`).
- The quotient identity §3.5 + Taylor §3.6 + bounds §3.7/3.8 as a
  named **Lucas-sequence LTE for the ramified prime**: statement
  shape "for `p ∣ T+1` odd prime, `v_p(W_{p^a m₀}) ≤ v_p(W_p) + a - 1`
  (with `v_p(W_p) = 1` for `p ≥ 5`)" — genuinely absent from Mathlib
  (§1.1), reusable for any Pell/Lucas divisibility problem with
  ramified prime. Package as the two §3.10 corollaries plus, only if
  asked, a `multiplicity`-form corollary (≤10 lines derivation).
- `pellPair` + invariant + congruence (§3.1–3.3) as minimal Pell-pair
  API.

Not worth it: general Lucas sequences `U_n(P,Q)` (parameter
generality costs the `s = T·A²` miracle — quotient-as-pair uses
`Q = 1`, `P = 2T+1` shape specifically); exact-valuation LTE
(§0.2); `emultiplicity` forms; Chebyshev-polynomial bridge (§1.3);
generalizing §3.8 to `p = 3` for other discriminants. Gold-plating
any of these burns the Phase B budget for zero leaf value — gap-two
still closes no H2/H3 leaf; its value is a complete unconditional
fragment plus this reusable ramified-LTE, and the packaging should
say exactly that.
