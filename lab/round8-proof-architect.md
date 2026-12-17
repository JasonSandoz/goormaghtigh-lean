# Round 8 — Proof Architect: implementation queue design

Miriam Okafor, Proof Architect. Design only: no Lean run, no Lean file edited.
Sources inspected: `chunk1.lean` (174), `h2mod5.lean` (126), `fencepost.lean`
(379), `pell1.lean` (174), `lab/tree/R1.H2.R1.lean` (927), `research-record.md`
Round 7 (§552–662), `lab/round7-proof-architect.md`, `lab/round7-outside.md`,
`lab/round7-computational.md`, `jay-h3-fencepost-and-h2-filters.md`.
Existing logs re-grepped: chunk1/h2mod5/fencepost/pell1 all 0 errors, 0 sorry,
axioms exactly `[propext, Classical.choice, Quot.sound]` on headlines.
Mathlib names below grep-verified in the TauCeti pin
(`.lake/packages/mathlib/Mathlib/…`); line numbers are that pin's.

## 0. Recommendation up front (exact implementation order)

Budget: **8 whole-file checks, hard caps per chunk, 1 unallocated reserve.**

| Order | Chunk | New file | Est. lines | Checks (cap) | Fallback cut |
|---|---|---|---:|---:|---|
| 1 | Gap-two even–even (§1) | `gaptwo.lean` | ~250 | **3** | drop mod-4/y-even part; then drop Even-wrapper |
| 2 | Jacobi mod 257, then 205 (§4) | `jacobi257.lean` | ~110 (+60) | **2** | 257 only; drop 205/341 |
| 3 | Jay H2 filters (§2) | `h2filters.lean` | ~250 cum. | **2** | cheap subset only (no dichotomy port) |
| 4 | Reserve / repair | — | — | **1** | spend on whichever chunk stalls; if none, mod-27 branch-B (§4.4) |
| — | Fencepost k=3 (§3) | — | — | **0 — do not implement** | upper fence as guessed is *false*; see §3 |

Total 3+2+2+1 = 8. Rationale for order: gap-two is the only genuinely new
proof and the only infinite-family exclusion in the queue, so it goes first
while the full budget is intact, under a hard 3-check cap with pre-agreed
cuts. Jacobi-257 is a near-verbatim pattern copy from R1 (highest
certainty per check). Filters are standalone API with **zero leaf value**
(§2.3) and go last. Fencepost k=3 is rejected on mathematics, not budget.

Universal conventions (from chunk1/h2mod5/fencepost, keep): one namespace
per file; `repunit` definition character-identical to upstream
(`∑ i ∈ Finset.range digits, base ^ i`); no double-quote character anywhere
in Lean files including comments; no sorry/native_decide; `#print axioms`
on every headline; check = whole file, log independently grepped for
`error`/`sorry` before reporting proved (Jay's standing instruction).
Scratch files cannot import each other or the gate tree — copy API in,
exactly as h2mod5/fencepost already do. Do not grow one cumulative file:
Round 7 showed fencepost alone ate 6 checks; isolated files keep a stall
in one chunk from poisoning the others' check cost.

---

## 1. Gap-two even–even (~250 lines, 3 checks)

Mathematics: Outside §1.2–1.4, with two architect simplifications that
remove the two most expensive steps in that report:

- **No classification `A^k(1,1)`.** Carry the invariant "exactly one of
  U, V is divisible by y" *down* the descent by strong induction. The
  descent map swaps the invariant, the terminal case (1,1) violates it.
  No existential k, no ascent, no growth estimate.
- **No coprimality argument for U′ > 0.** Outside's Δ = 0 case used
  gcd(2t+1, 2t+2) = 1. Cheaper: Δ = 0 gives U² = 4(t+1) from the
  difference-of-squares identity, then Pell gives (t+1)(V² − 4t) = 1,
  impossible for t ≥ 1. Pure nlinarith/omega territory.

### 1.1 File structure `gaptwo.lean`, namespace `GoormaghtighGapTwo`

```
import Mathlib
namespace GoormaghtighGapTwo
def repunit ...                                    -- identical to chunk1
theorem repunit_add_length                         -- copy h2mod5:13-20 (8 lines)
theorem sub_one_mul_repunit_add_one                -- copy chunk1:33-38 (6 lines)
theorem repunit_two (b) : repunit b 2 = b + 1     -- norm_num [repunit, Finset.sum_range_succ]
theorem repunit_mod_four_of_even {b n} (hb : Even b) (hn : 2 ≤ n) :
    repunit b n % 4 = (1 + b) % 4                  -- §1.3, ~20 lines
theorem pell_descent_invariant ...                 -- §1.2, ~120 lines, THE chunk
theorem gap_two_even_even_odd_base ...             -- assembly, ~45 lines
theorem gap_two_even_even ...                      -- + mod-4 case, ~25 lines
#print axioms gap_two_even_even
end GoormaghtighGapTwo
```

### 1.2 The descent lemma (statement is the design)

Mirror `pell1.lean`'s `pell_congruence` skeleton exactly: strong induction
on a ℕ measure, the other variable in ℤ, `Int.toNat` plumbing copied from
pell1:82–95. Measure = **V.toNat** (V itself is the ℕ induction variable;
U : ℤ). This is the only induction in the chunk.

```lean
/-- Pell form tU^2 - (t+1)V^2 = -1 with y = 2t+1: exactly one of U, V
    divisible by y is impossible. Descent (U,V) |-> ((2t+1)U - 2(t+1)V,
    (2t+1)V - 2tU) preserves the form, swaps the invariant mod y, and
    strictly decreases V until V = 1, U = 1, where neither is divisible. -/
theorem pell_descent_invariant (t : ℤ) (ht : 1 ≤ t) :
    ∀ V : ℕ, ∀ U : ℤ, 1 ≤ V → 0 < U →
      t * U ^ 2 - (t + 1) * (V : ℤ) ^ 2 = -1 →
      (((2 * t + 1) ∣ U ∧ ¬ (2 * t + 1) ∣ (V : ℤ)) ∨
       (¬ (2 * t + 1) ∣ U ∧ (2 * t + 1) ∣ (V : ℤ))) → False := by
  intro V
  induction V using Nat.strong_induction_on with
  | _ V ih =>
    intro U hV hU heq hinv
    by_cases hV1 : V = 1
    · -- terminal: tU^2 = t, so U^2 = 1, U = 1; 2t+1 ≥ 3 divides neither
      subst hV1
      have hU1 : U = 1 := by
        have h : t * (U ^ 2 - 1) = 0 := by push_cast at heq; linarith
        rcases mul_eq_zero.mp h with h | h
        · linarith
        · nlinarith [sq_nonneg (U - 1)]  -- U^2 = 1, U > 0; or factor (U-1)(U+1)
      rcases hinv with ⟨h1, -⟩ | ⟨-, h2⟩ <;> simp [hU1] at h1 h2 <;> omega
      -- dvd of 1 by 2t+1 ≥ 3: Int.natAbs_dvd_natAbs + Nat.le_of_dvd, omega
    · -- descent step, V ≥ 2
      set U' : ℤ := (2 * t + 1) * U - 2 * (t + 1) * V with hU'
      set V' : ℤ := (2 * t + 1) * V - 2 * t * U with hV'
      have hUV : (V : ℤ) < U := by
        by_contra hc; push_neg at hc
        nlinarith [mul_le_mul_of_nonneg_left
          (pow_le_pow_left₀ (by positivity : (0:ℤ) ≤ V) hc 2)
          (show (0:ℤ) ≤ t by linarith), sq_nonneg ((V:ℤ) - 1)]
        -- if U ≤ V then tU^2 ≤ tV^2 < (t+1)V^2 - 1 since V^2 > 1
      have hpres : t * U' ^ 2 - (t + 1) * V' ^ 2 = -1 := by
        rw [hU', hV']; linear_combination heq
      have hV'pos : 0 < V' := by
        have hfac : ((2 * t + 1) * V - 2 * t * U) * ((2 * t + 1) * V + 2 * t * U)
            = (V : ℤ) ^ 2 + 4 * t := by linear_combination (-4 * t) * heq
        -- second factor > 0, product > 0, so first factor > 0:
        nlinarith [hfac, mul_pos (show (0:ℤ) < (2*t+1)*V + 2*t*U by positivity)]
        -- safer: pos_of_mul_pos_right / (mul_pos_iff).mp; see pitfalls
      have hV'lt : V' < V := by rw [hV']; nlinarith [hUV, ht]
      have hU'pos : 0 < U' := by
        by_contra hc; push_neg at hc
        set Δ : ℤ := -U' with hΔ
        have hΔid : Δ * (2 * (t + 1) * V + (2 * t + 1) * U) = 4 * (t + 1) - U ^ 2 := by
          rw [hΔ, hU']; linear_combination (-4 * (t + 1)) * heq  -- verify coeff
        rcases eq_or_lt_of_le (show (0:ℤ) ≤ Δ by omega) with hΔ0 | hΔ1
        · -- Δ = 0: U^2 = 4(t+1), Pell => (t+1)(V^2 - 4t) = 1, contra t ≥ 1
          have hU2 : U ^ 2 = 4 * (t + 1) := by rw [← hΔ0] at hΔid; linarith
          have : (t + 1) * ((V:ℤ) ^ 2 - 4 * t) = 1 := by linear_combination -heq
          nlinarith [this, ht]  -- factor must be ≥ 1, product ≥ t+1 ≥ 2; may need dvd form
        · -- Δ ≥ 1: LHS ≥ 2(t+1)V + (2t+1)U ≥ 4(t+1) + (2t+1) > 4(t+1) - U^2
          nlinarith [hΔid, hΔ1, hU, ht,
            mul_le_mul_of_nonneg_right hΔ1
              (show (0:ℤ) ≤ 2*(t+1)*V + (2*t+1)*U by positivity)]
      -- invariant swap: U' ≡ -V, V' ≡ U (mod 2t+1)
      have hswapU : (2 * t + 1) ∣ U' ↔ (2 * t + 1) ∣ (V : ℤ) := by
        constructor <;> intro h
        · have : (2*t+1) ∣ U' + (2*t+1) * U := dvd_add h (dvd_mul_right _ _)
          -- U' + (2t+1)U = 2(2t+1)U - (2t+2)V; cleaner: U' = (2t+1)(U - V) - V
          ARITHMETIC-HERE  -- see note below
        · ARITHMETIC-HERE
      have hswapV : (2 * t + 1) ∣ V' ↔ (2 * t + 1) ∣ U := by
        -- V' = (2t+1)(V - U) + U
        ARITHMETIC-HERE
      -- apply ih to V'.toNat, U'  (pell1:82-95 plumbing verbatim)
      ...
```

Invariant swap, cleanest form: rewrite once,
`U' = (2t+1) * (U - V) - V` and `V' = (2t+1) * (V - U) + U` (both `ring`),
then each iff is `Int.dvd_add_iff_right (dvd_mul_right _ _)`-shaped, or
equivalently cast to `ZMod (2t+1).toNat`… avoid: t : ℤ makes the modulus
awkward for ZMod. Stay in ℤ dvd arithmetic; budget 15 lines for both iffs.
Alternative that dodges iffs entirely: state the invariant as
`(2t+1) ∣ U ↔ ¬ (2t+1) ∣ V` — swap is then one `Iff` rewrite chain.
Either is fine; pick the disjunction above only if assembly prefers it.
(Assembly produces the right disjunct; IH consumes either.)

Coefficient warnings: `linear_combination` coefficients in `hfac`, `hΔid`
must be verified by expansion before the check is spent — do it on paper /
sympy in the implementer's head, not by burning a check. Identities:
((2t+1)V)² − (2tU)² = V² + 4t given tU² − (t+1)V² = −1
[expand: (4t²+4t+1)V² − 4t²U²; substitute 4t·(tU²) = 4t(t+1)V² − 4t].
Δ·(2(t+1)V + (2t+1)U) = 4(t+1) − U² where Δ = 2(t+1)V − (2t+1)U
[same substitution]. `hpres` is an identity in U,V,t modulo heq with
coefficient 1 (determinant-1 matrix preserves the form exactly — in fact
`tU'² − (t+1)V'² = tU² − (t+1)V²` as polynomials, so
`linear_combination heq` or even `ring_nf; linarith [heq]`-shape works;
pell1's `hpres` at pell1:73-74 is the precedent).

### 1.3 Assembly

```lean
theorem gap_two_even_even_odd_base {y a c : ℕ} (hy : Odd y) (hy2 : 2 ≤ y)
    (ha : 1 ≤ a) (hc : 1 ≤ c)
    (h : repunit (y + 2) (2 * a) = repunit y (2 * c)) : False
theorem gap_two_even_even {y M N : ℕ} (hy : 2 ≤ y) (hM : Even M) (hN : Even N)
    (hM2 : 2 ≤ M) (hN2 : 2 ≤ N)
    (h : repunit (y + 2) M = repunit y N) : False
```

State the core with explicit `2 * a`, `2 * c` — **not** `Even` — because
`obtain ⟨a, rfl⟩` from `Even M` gives `M = a + a` (h2mod5:89 pattern) and
every `pow_mul` step then needs a `two_mul` rewrite. The Even wrapper
converts once via `two_mul`. Assembly steps:

1. `obtain ⟨t, ht⟩ := hy` gives `y = 2t + 1`, t ≥ 1 from y ≥ 3 (y odd, y ≥ 2).
   Work with `t : ℕ`, cast to ℤ only inside the Pell equation, or set
   `tZ : ℤ := t` — do not let ℕ subtraction appear anywhere.
2. Closed forms: `sub_one_mul_repunit_add_one` at bases y+2 and y:
   `(y+1) * R + 1 = (y+2)^(2a)`, `(y-1) * R + 1 = y^(2c)` where R is the
   common value. ℕ subtraction `y - 1`: rewrite y = 2t+1 first so
   `y - 1 = 2t`, `y + 1 = 2t + 2` by omega/ring; then cast the two
   equations to ℤ with push_cast. Set `U : ℤ := (y+2)^a`, `V : ℕ := y^c`;
   `(y+2)^(2a) = U^2` via `← pow_mul` + `mul_comm` (pell1:133-134
   precedent: `hpow`). Derive `t * U^2 - (t+1) * V^2 = -1` by
   `linear_combination` from the two cast equations: with
   h1 : (2t+2)R + 1 = U², h2 : 2tR + 1 = V², target is
   `(1/2)·((t+1)·h2·… )` — concretely
   `t*U² - (t+1)*V² + 1 = t*h1 - (t+1)*h2` up to ring, so
   `linear_combination t * h1 - (t + 1) * h2` after moving −1. Verify
   coefficient/sign on paper before spending the check.
3. Invariant initial: right disjunct. `y ∣ V`: V = y^c, c ≥ 1,
   `dvd_pow_self y (by omega : c ≠ 0)` then cast to ℤ
   (`Int.natCast_dvd_natCast.mpr`). `¬ y ∣ U`: U = (y+2)^a ≡ 2^a (mod y);
   if y ∣ (y+2)^a in ℕ then y ∣ 2^a (via `Nat.ModEq.pow`:
   `(y+2) ≡ 2 [MOD y]`, or ZMod y cast: `((y+2 : ℕ) : ZMod y) = 2` by
   `ZMod.natCast_self` + push_cast, h2mod5/R1 idiom), then
   `Nat.dvd_prime_pow` (Mathlib `Data/Nat/Prime/Basic.lean:229`,
   `i ∣ p^m ↔ ∃ k ≤ m, i = p^k`, needs `Prime (2:ℕ)` — `Nat.prime_two`
   via `prime_iff.mp`… note the grep shows the ℕ version is stated with
   `_root_.Prime`; `Nat.Prime.prime` converts) gives y = 2^k, y odd ⇒
   k = 0 ⇒ y = 1, contra y ≥ 3. Budget ~15 lines; this is the fiddliest
   assembly step. Cheaper alternative: `Nat.Coprime (y+2) y` (gcd ∣ 2,
   y odd) then `Nat.Coprime.pow_left` + coprime ⇒ ¬ y ∣ (y+2)^a unless
   y = 1 (`Nat.Coprime.eq_one_of_dvd` shape). Either; do not improvise
   both.
4. y even case (wrapper only): `repunit_mod_four_of_even` at both bases:
   R_M(y+2) % 4 = (y+3) % 4, R_N(y) % 4 = (y+1) % 4, differ by 2 mod 4,
   contra h by omega on the two mod equations. Proof of the mod lemma:
   `repunit_add_length b 2 (n-2)`, R₂ = b+1, 4 ∣ b² for b even
   (`obtain ⟨k, rfl⟩ := hb; ring_nf; omega`-shape with dvd), then
   `Nat.add_mul_mod_self_left`-style reduction. ~20 lines. This also
   kills y even for *all* length parities ≥ 2 — state that as a bonus
   corollary only if free; it is not needed for the headline.

### 1.4 API verified by grep (TauCeti pin) + already-checked precedents

- `geom_sum_mul_add` (`Algebra/Ring/GeomSum.lean:110`) — behind chunk1's
  `sub_one_mul_repunit_add_one`, copied, not re-derived.
- `Nat.strong_induction_on`, `Int.toNat_of_nonneg`, `abs_pos`, `sq_abs` —
  all already exercised in checked pell1; copy its plumbing verbatim.
- `ZMod.natCast_self` (`Data/ZMod/Basic.lean:144`),
  `ZMod.natCast_eq_zero_iff` (:518), `ZMod.intCast_zmod_eq_zero_iff_dvd`
  (:512) — if the ZMod route is taken for step 3.
- `Nat.dvd_prime_pow` (`Data/Nat/Prime/Basic.lean:229`).
- `mul_eq_zero`, `pow_le_pow_left₀`, `mul_le_mul_of_nonneg_left`,
  `linear_combination`, `nlinarith`, `omega` — all over chunk1/pell1/
  fencepost, checked.
- **Absent, do not design around:** Zsigmondy, LTE, repunit (Round 7
  Architect §1.2 grep; unchanged). Odd–odd gap-two remains blocked on
  Lucas LTE (Outside §1.5) — explicitly out of this chunk; the headline
  must say even–even, never "gap two" unqualified.

### 1.5 Pitfalls, check plan, fallback cuts

Pitfalls: (i) `Even` obtain gives `a + a`, see above. (ii) ℕ subtraction
`y - 1`, `n - 2` — substitute y = 2t+1 / carry `2 ≤ n` side facts, feed
omega. (iii) `nlinarith` for `hV'pos`: product-positive ⇒ factor-positive
is not linear; use `(mul_pos_iff).mp` with the second factor's positivity
to select the branch, or `pos_of_mul_pos_right hfac (le_of_lt …)`.
Do not leave it to nlinarith alone. (iv) Terminal dvd-of-1: convert to ℕ
(`Int.natAbs_dvd_natAbs`) before omega; omega does not do ℤ dvd by a
variable. (v) Casts: U is ℤ from birth, V is ℕ; every `(V : ℤ)` in the
lemma statement must match at the `ih` application — pell1's `hcast`
pattern. (vi) `set U' … with hU'` then `rw [hU']` in hpres: `set` already
abstracts occurrences; follow pell1:70-74 exactly.

Check plan (3): **Check 1** = API + `pell_descent_invariant` alone
(headline temporarily the lemma; `#print axioms pell_descent_invariant`).
**Check 2** = + assembly + mod-4 + wrapper. **Check 3** = repair reserve
for this chunk. If check 1 fails on nlinarith/linear_combination
coefficients, fix coefficients on paper — do not iterate blindly.
Fallback cuts in order: (a) drop mod-4 lemma + y-even case, headline
becomes odd-base only (−40 lines, still the full mathematical content,
since y even is Outside's trivial case); (b) drop Even wrapper, keep
`2*a`/`2*c` form; (c) if descent positivity stalls past check 3, stop —
report lemma statement + exact failing step, move to Jacobi; do not eat
the reserve silently. Odds: >90% within 3 checks (Outside's estimate for
descent+even–even, and the invariant form is strictly simpler).

Payoff honesty: closes no H2/H3 leaf (Outside §1.6). Value = clean
infinite exclusion (bases differ by 2, both lengths even, all y ≥ 2) +
reusable Pell-descent-with-invariant pattern. In H2 it is implied by
mod 4 already; in H3 it removes b = a+2 from the even–even leaf's
parameter space. Do not oversell.

---

## 2. Jay H2 filters (2 checks, ~250 lines cumulative)

Orientation warning, the single most likely implementation error: Jay's
note uses `R_m(x) = R_3(y)` (x = even-length base, y = length-3 base);
R1.H2.R1 uses `R_3(x) = R_{2t}(y)` — **names swapped**. Jay's x is R1's y.
Every statement below is in Jay orientation; do not copy R1 hypothesis
shapes blindly.

### 2.1 Cheapest formal form: separate lemmas, divisibility-first

Base file: copy `h2mod5.lean` whole (126 lines, checked: `repunit`,
`repunit_add_length`, `repunit_mul_length`, `repunit_dvd_of_dvd`) into
`h2filters.lean`, namespace `GoormaghtighH2Filters`, drop the mod-5
theorems or keep them (keeping costs nothing, they are checked; dropping
saves check time — drop). Add:

```lean
theorem repunit_three (y : ℕ) : repunit y 3 = y ^ 2 + y + 1   -- copy chunk1:20
theorem repunit_two (b : ℕ) : repunit b 2 = b + 1
theorem dvd_repunit_three_of_dvd {x y m d : ℕ} (hd : d ∣ m)
    (h : repunit x m = repunit y 3) : repunit x d ∣ repunit y 3 :=
  h ▸ repunit_dvd_of_dvd hd
theorem not_nine_dvd_repunit_three (y : ℕ) : ¬ 9 ∣ repunit y 3
  -- rw [repunit_three]; port R1 not_nine_dvd (R1:151-156): ZMod 9, generalize, decide
theorem repunit_three_odd (y : ℕ) : ¬ 2 ∣ repunit y 3
  -- port R1 odd_x2x1 (R1:158-163) shape: ZMod 2, generalize, decide
```

Then the filters, split by proof cost. **Cheap tier** (direct, no divisor
dichotomy; ~70 new lines):

```lean
theorem filter_two {x y m : ℕ} (hm : 2 ∣ m) (h : repunit x m = repunit y 3) :
    2 ∣ x ∧ x % 9 ≠ 8
  -- x+1 = R_2(x) ∣ R_3(y) odd ⇒ x even; x % 9 = 8 ⇒ 9 ∣ x+1 ∣ R_3(y), contra
theorem filter_six {x y m : ℕ} (hm : 6 ∣ m) (h : repunit x m = repunit y 3) :
    2 ∣ x ∧ x % 3 ≠ 2 ∧ x % 9 ≠ 8
  -- x % 3 = 2 ⇒ 3 ∣ x+1 and 3 ∣ x^4+x^2+1, R_6(x) = (x+1)(x^4+x^2+1)
  -- so 9 ∣ R_6(x) ∣ R_3(y), contra. Identity by closed form + ring;
  -- 3 ∣ each factor by omega from x % 3 = 2 (omega does %/dvd goals).
theorem filter_nine {x y m : ℕ} (hm : 9 ∣ m) (h : repunit x m = repunit y 3) :
    x % 3 ≠ 1
  -- x % 3 = 1 ⇒ 3 ∣ R_3(x) (three_dvd_iff or omega on closed form) and
  -- 3 ∣ R_3(x^3); R_9(x) = R_3(x) * R_3(x^3) by repunit_mul_length x 3 3;
  -- 9 ∣ R_9(x) ∣ R_3(y), contra.
theorem filter_four_dvd {x y m : ℕ} (hm : 4 ∣ m) (h : repunit x m = repunit y 3) :
    2 ∣ x ∧ x % 9 ≠ 8 ∧ (x ^ 2 + 1) ∣ repunit y 3
  -- R_4(x) = (x+1)(x^2+1) closed form + ring; x^2+1 ∣ R_4(x) ∣ R_3(y)
```

**Expensive tier** (needs the divisor dichotomy `d ∣ y²+y+1, ¬3∣d ⇒
d % 3 = 1`): Jay's `x % 3 ≠ 1` from 2∣m, `6 ∣ x` from 4∣m, `6 ∣ x` from
6∣m. There is no cheap direct proof: mod-9 does not kill x ≡ 1 (mod 3)
under mere divisibility x+1 ∣ R₃(y) (R₃(y) mod 9 ∈ {1,3,4,7}, a divisor
≡ 2 mod 9 is not excluded by residues alone — verified by enumeration;
the dichotomy is genuinely the prime-divisor argument). Port from R1,
verbatim modulo namespace/repunit def (~65 lines total):
`three_dvd_iff` (R1:144-149), `prime_dvd_x2x1` (R1:166-201, uses
`ZMod.pow_card_sub_one_eq_one`, `ZMod.natCast_eq_zero_iff`),
`dvd_x2x1_mod_three` (R1:203-221, uses `Nat.recOnMul`). Then:

```lean
theorem filter_two_full {x y m : ℕ} (hm : 2 ∣ m) (h : repunit x m = repunit y 3) :
    2 ∣ x ∧ x % 3 ≠ 1 ∧ x % 9 ≠ 8
  -- x % 3 = 1 ⇒ x+1 % 3 = 2, ¬3 ∣ x+1, dichotomy on x+1 ∣ R_3(y) gives
  -- (x+1) % 3 = 1, contra. (dichotomy stated for y^2+y+1; rw repunit_three)
theorem filter_four {x y m : ℕ} (hm : 4 ∣ m) (h : repunit x m = repunit y 3) :
    6 ∣ x
  -- 2 ∣ x and x % 3 ≠ 1 (filter_two_full); x % 3 = 2 ⇒ x^2+1 % 3 = 2,
  -- ¬3 ∣ x^2+1, dichotomy on filter_four_dvd gives (x^2+1) % 3 = 1, contra;
  -- x % 3 = 0 with 2 ∣ x ⇒ 6 ∣ x by omega.
theorem filter_six_full {x y m : ℕ} (hm : 6 ∣ m) (h : repunit x m = repunit y 3) :
    6 ∣ x
  -- filter_six (x % 3 ≠ 2) + filter_two_full (x % 3 ≠ 1, 2 ∣ x) ⇒ omega
```

Note `filter_six` cheap tier already gives x % 3 ≠ 2 directly via 9 ∣ R₆;
only x % 3 ≠ 1 needs the port. Sanity: brute force x < 30, y < 200,
m < 9 confirms no filter is violated (only solutions are the known
R₂(6)=R₃(2), R₂(20)=R₃(4) type and trivial m=3; filters are consistent).

### 2.2 Reuse / duplication audit vs R1.H2.R1

- `repunit_mul_length`, `repunit_dvd_of_dvd`: already in h2mod5 (checked);
  R1's `repunit_mul` (R1:117) is the same lemma — h2mod5 copy is the one
  to reuse, no new port.
- Dichotomy trio: **exact duplication of R1 private lemmas** (R1:144-221).
  Porting is legitimate scratch practice (gate lemmas cannot be imported),
  but record it as duplication, not new mathematics. R1's `main` already
  derives Jay-x % 3 ≠ 1 in-line (R1:767-771, `hy3`) and the y % 9 = 2
  branch fact (R1:857) — in R1 orientation.
- Filter conclusions vs leaves: **none attaches.** H1 leaf already has
  Jay-x ≡ 0 (mod 6); H2 leaf has t ≡ 1 (mod 6) so 6 ∤ m and 4 ∤ m there,
  and 9 ∣ m is impossible for even m = 2t with t ≡ 1 (mod 6)… (9 ∣ 2t
  would need 9 ∣ t, contra t ≡ 1 mod 6). `filter_four`'s hypothesis
  4 ∣ m is R1's `t % 2 = 0 → y^2+1 ∣ N` hypothesis (R1:57) with a
  conclusion (6 ∣ x) R1 does not draw — but in H1 it is already known
  and in H2 vacuous. Value is standalone narrowing API for any future
  reduction that does not split mod 3 first. Say so in the file header;
  do not claim leaf progress.
- Jay's general prime-divisor statement (D ∣ R_p(y) ⇒ D ≡ 1 mod p or
  D ≡ p mod p²): do **not** formalize in this chunk. Only p = 3 is used,
  and only via the ported dichotomy. The general form is a separate
  order-of-y-mod-q project.

### 2.3 Check plan and cuts

**Check 1**: base copy + cheap tier. **Check 2**: + dichotomy port +
full tier. Fallback: if check 2 stalls, ship cheap tier only and rename
— the cheap tier is honest, self-contained, and contains the two filters
(6∣m ⇒ x ≢ 2, 9∣m ⇒ x ≢ 1) that are not in R1 in any form. Odds: cheap
tier >95% in 1 check; full tier >90% in 2 (port friction is namespace
only; R1 proofs already elaborated against the same repunit def).

---

## 3. Fencepost k=3: architecture verdict — do not implement (0 checks)

Interpretation: the (n, k(n−1)+1) generalization with k=3, i.e.
R_{d+1}(y) = R_{3d+1}(x), d = n−1, family (4,10), (5,13), (6,16), …
(fencepost.lean is k=2: R_{d+1}(y) = R_{2d+1}(x)). If instead "k=3"
meant the d=3 case of the existing theorem, that is already proved
(fencepost with d=3 is (4,7)) and needs no work.

**The naive k=3 fenceposts do not bracket.** The k=2 proof works because
y₀ = x² + (x−1)/d < y < x² + x/d = y₁ has width 1/d and d·y is trapped
between consecutive integers. For k=3 the root is
y* = x³ + x²/d + x/(2d) + O(1/d) (match coefficients of x^{3d−1},
x^{3d−2} in y^d against the top triple x^{3d}+x^{3d−1}+x^{3d−2}: the
quadratic binomial coefficient is (d−1)/2d ≈ 1/2, not 1, so the x/(2d)
term is forced). Hence:

- Lower fence y₀ = x³ + x(x−1)/d **does** hold by the same Bernoulli
  argument with the same u = (x−1)/x²: (1+u/d)^d ≤ 1/(1−u) =
  x²/(x²−x+1) < 1 + 1/x + 1/x² (cross-multiplied: x³−x² < x³+1), and
  termwise (y₀)^{s+1} < x^{3s+1}+x^{3s+2}+x^{3s+3}. This half is a
  ~80-line adaptation of fencepost `lower_fence` + a triple `pair_sum`.
- Upper fence y₁ = x³ + x²/d is **false**: R_{d+1}(y₁) < R_{3d+1}(x).
  Numerically (exact rational arithmetic): (x,d) = (2,10): y₁ = 8.4,
  R₁₁(y₁) < R₃₁(2); (2,3), (3,10), (3,5) likewise, while the lower fence
  holds in all four cases. Asymptotically y₁^d ≈ x^{3d}e^{1/x} and
  e^{1/x} < 1 + 1/x + 1/x² for x ≥ 2, so the top term alone already
  falls short of the top triple. No defect-sum repair exists; the
  fence is on the wrong side. This is the k=2 miracle failing: for
  k=2 the linear binomial term exactly matches x^{2d−1} and the
  quadratic term is pure surplus; for k=3 the quadratic term is needed
  at coefficient 1 and only supplies ≈1/2.
- Rescaling to width 1/(2d) or 1/(6d) (fences at
  (6dx³+6x²+3x−4±1)/6d, matching the next Laurent coefficient −4/3)
  only postpones the problem: Jay's own bonus note observes
  v_p(denominator of c_j) is strictly increasing in j for p ∣ d, so no
  fixed denominator brackets the root for all d. A uniform k=3 family
  exclusion is a Runge/p-adic research argument, not a chunk; per-fixed-n
  Runge is already runge2 territory. Estimated cost if attempted anyway:
  600–900 lines, ≥6 checks, success <30% — it would consume the whole
  budget for a statement whose elementary proof may not exist in this
  form. **Allocate 0 checks.** Record the false-upper-fence
  counterexample in the research record so nobody re-derives it.

Reusable if ever revisited: `quad_trunc`, `S_bound`, `lower_fence`
skeleton, `repunit_cast` from fencepost.lean — but only the lower half.

---

## 4. Jacobi mod 257 etc. (2 checks, ~110 + 60 lines)

Target: Computational §3.1/§3.2, k=8 case. t ≡ 1 (mod 4) ⇒
J(4y+1 | 257) ≠ −1, in exactly the shape of R1's 241 leaf hypothesis
(R1:59, 80). This is a pattern copy of `jacobi_241` (R1:651-680) with
Φ₈(y) = y⁴+1 in place of Φ₁₂(y) = y⁴−y²+1, and it is *simpler* than 241:
no auxiliary u = y²−1 substitution needed.

### 4.1 File structure `jacobi257.lean`, namespace `GoormaghtighJacobi`

Copy in: `repunit` def, `repunit_succ` (R1:85-87 or chunk1:13-14),
`jacobi_transfer'` **verbatim** (R1:556-574, 19 lines — it encapsulates
both reciprocity applications; do not re-derive). New:

```lean
theorem repunit_mod_phi8 (y k : ℕ) :
    ((repunit y (8 * k + 2) : ℕ) : ZMod (y ^ 4 + 1))
      = (y : ZMod (y ^ 4 + 1)) + 1 := by
  have hm : (y : ZMod (y ^ 4 + 1)) ^ 4 + 1 = 0 := by
    have : ((y ^ 4 + 1 : ℕ) : ZMod (y ^ 4 + 1)) = 0 := ZMod.natCast_self _
    push_cast at this; exact this
  induction k with
  | zero => simp only [repunit, Finset.sum_range_succ, Finset.sum_range_zero]
            push_cast; ring
  | succ k ih =>
    rw [show 8 * (k + 1) + 2 = 8 * k + 2 + 1 + 1 + 1 + 1 + 1 + 1 + 1 + 1 by ring]
    rw [repunit_succ, repunit_succ, repunit_succ, repunit_succ,
        repunit_succ, repunit_succ, repunit_succ, repunit_succ]
    push_cast at ih ⊢
    rw [ih]
    linear_combination
      ((y : ZMod (y ^ 4 + 1)) ^ (8 * k + 2) *
        (1 + (y : ZMod (y ^ 4 + 1)) + (y : ZMod (y ^ 4 + 1)) ^ 2
           + (y : ZMod (y ^ 4 + 1)) ^ 3)) * hm
    -- coeff: R_8(y) = (y^4+1)(y^3+y^2+y+1); step adds y^(8k+2) * R_8(y)

theorem jacobi_257 {x y t : ℕ} (hy : y % 2 = 0) (ht : t % 4 = 1)
    (h : x ^ 2 + x + 1 = repunit y (t + t)) :
    jacobiSym (4 * y + 1) 257 ≠ -1 := by
  obtain ⟨k, hk⟩ : ∃ k, t + t = 8 * k + 2 := ⟨t / 4, by omega⟩
  have hN := repunit_mod_phi8 y k
  rw [← hk, ← h] at hN
  have e0 : ((4 * y + 1 : ℤ)) = ((4 * y + 1 : ℕ) : ℤ) := by push_cast; ring
  rw [e0]  -- jacobiSym (4*y+1) 257 elaborates 4*y+1 in ℤ; transfer' wants ℕ cast
  apply jacobi_transfer' (4 * y + 1) (y ^ 4 + 1) 257 16 (by omega)
  · -- Odd (y^4+1): y even
    obtain ⟨j, hj⟩ : ∃ j, y = 2 * j := ⟨y / 2, by omega⟩
    exact ⟨8 * j ^ 4, by rw [hj]; ring⟩
  · exact ⟨128, by norm_num⟩                      -- Odd 257
  · -- Nat.Coprime 16 (4y+1): copy R1:669-671 verbatim
    rw [show (16 : ℕ) = 2 ^ 4 by norm_num, Nat.coprime_pow_left_iff (by norm_num),
      Nat.coprime_two_left]
    exact ⟨2 * y, by ring⟩
  · -- 16^2 * (y^4+1) ≡ 257 (mod 4y+1): 256(y^4+1) - 257 = 256y^4 - 1
    --   = (4y+1)(64y^3 - 16y^2 + 4y - 1)
    rw [Int.emod_eq_emod_iff_emod_sub_eq_zero]
    apply Int.emod_eq_zero_of_dvd
    exact ⟨64 * (y:ℤ) ^ 3 - 16 * (y:ℤ) ^ 2 + 4 * y - 1, by push_cast; ring⟩
  · refine ⟨((2 * x + 1 : ℕ) : ZMod (y ^ 4 + 1)), ?_⟩
    push_cast at hN ⊢
    linear_combination -4 * hN
    -- (2x+1)^2 = 4(x^2+x+1) - 3 ≡ 4(y+1) - 3 = 4y+1 (mod y^4+1)
```

All polynomial identities above verified by exact expansion (sympy):
R₈(y)/(y⁴+1) = y³+y²+y+1; 256(y⁴+1)−257 = (4y+1)(64y³−16y²+4y−1).
C₈ = 4⁴·Φ₈(−1/4) = 256(1/256+1) = 257 ✓ (Computational §3.1).

**Do not** add a residues corollary mod 257. R1's `interval_cases`
residue lemmas work at moduli 7/13/17/19/57; at 257 it is 257 cases of
`norm_num` on jacobiSym values and produces a 129-element Finset nobody
can use. The jacobiSym form is the leaf-hypothesis shape (cf. 241) and
is the cheapest correct statement. Same for 205/341/65537.

### 4.2 Stretch within check 2: mod 205 (and 341)

t ≡ 1 (mod 5) ⇒ J(4y+1 | 205) ≠ −1 (k=5, Φ₅(y) = R₅(y)) and
J(4y+1 | 341) ≠ −1 (k=10, Φ₁₀(y) = y⁴−y³+y²−y+1). Same skeleton;
differences are only the period lemma and the hmc witness:

- 205: `repunit_mod_phi5`: period 5, `t + t = 10k + 2` (t ≡ 1 mod 5),
  induction step adds y^{10k+2}·R₁₀(y)… careful: step from 10k+2 to
  10(k+1)+2 adds 10 terms, R₁₀(y) = R₅(y)·(y⁵+1), so coefficient is
  y^{10k+2}(y⁵+1) times hm : R₅(y) = 0 in ZMod (R₅(y)) — but the modulus
  must be written as a polynomial `y^4+y^3+y^2+y+1`, not `repunit y 5`,
  for hm/push_cast to behave; state the lemma with that modulus and
  prove hm from `ZMod.natCast_self`. Odd modulus: y even ⇒
  y⁴+y³+y²+y+1 odd ✓ (witness via y = 2j, ring). hmc:
  256Φ₅(y) − 205 = (4y+1)(64y³+48y²+52y+51) ✓ verified.
  k in transfer' is still 16 (φ(5)=4, 4^{φ/2}=16).
- 341: `repunit_mod_phi10`: modulus y⁴−y³+y²−y+1 — **ℕ subtraction in
  the modulus is a trap**; write it as `y^4 + y^2 + 1 - (y^3 + y)` or
  substitute y = z+1 as R1 does for Φ₆ (R1:477, modulus z²+z+1):
  Φ₁₀(z+1) = z⁴+3z³+4z²+2z+1, all-plus, but then L = 4y+1 = 4z+5 and
  every witness changes. Cost/benefit says: **205 yes, 341 only if
  check 2 is otherwise idle.** Coefficient for phi10 step:
  R₁₀(y)/Φ₁₀(y) = y⁵+2y⁴+2y³+2y²+2y+1 ✓ verified; hmc witness
  256Φ₁₀(y) − 341 = (4y+1)(64y³−80y²+84y−85) ✓ verified.
- 65537 (t ≡ 1 mod 8, k=16, Φ₁₆ = y⁸+1): same pattern, period 16,
  transfer k = 256 (φ=8), hmc 65536(y⁸+1) − 65537 = 65536y⁸ − 1
  divisible by 4y+1. ~50 lines. Only with reserve check; density gain
  is real (Computational §3.2) but it closes nothing (§4.3 there:
  no modulus kills a branch — state this in the file header).

### 4.3 Reciprocity risks (all encapsulated, but know where they live)

`jacobi_transfer'` (R1:556-574) is the only reciprocity consumer. Its
hypotheses are the complete risk list: (i) `L % 4 = 1` — L = 4y+1, omega;
this is what makes both reciprocity applications sign-free
(`jacobiSym.quadratic_reciprocity_one_mod_four`, Mathlib
`NumberTheory/LegendreSymbol/JacobiSymbol.lean:429`, grep-verified).
(ii) `Odd m` — **y even is essential** for m = y⁴+1 (y odd ⇒ m even,
jacobiSym denominator must be odd; the lemma would be inapplicable, not
just harder). In H2 y is even, fine; do not state jacobi_257 without
`hy : y % 2 = 0`. (iii) `Odd c` — 257/205/341 odd, norm_num witnesses.
(iv) `Nat.Coprime k L` with k=16 — needed for `jacobiSym.sq_one'`
(JacobiSymbol.lean:212) inside transfer'; copy R1:669-671.
(v) hmc congruence — witness polynomial, sign errors are the classic
failure; identities above are expansion-verified, transcribe exactly.
(vi) `IsSquare` in ZMod m — `ZMod.nonsquare_of_jacobiSym_eq_neg_one`
(JacobiSymbol.lean:272) inside transfer' turns J = −1 into non-square;
our job is only exhibiting (2x+1)² ≡ 4y+1. Non-coprime J(L|c) is fine:
conclusion is ≠ −1, symbol may be 0. No primality of 257 is used.
(vii) ℤ/ℕ cast of L in the goal — the `e0` rewrite from jacobi_241
(R1:660) is load-bearing; keep it.

Duplication: `jacobi_transfer'` + `repunit_succ` copied from R1 (private
there); everything else new. 257 is not in R1 (moduli there: 17, 13, 21,
57, 241); t ≡ 1 (mod 4) is a subclass of R1's t-odd (mod 17) condition,
independent modulus, strictly more thinning (Computational: t≡1 mod 4
allowed density 0.2657 vs 0.5294). Attachable as a new hypothesis to
both H1 (t ≡ 1 mod 4 possible) and H2 (t ≡ 1 mod 12 subcase) in a
future reduction — but per Computational §4.3 it cannot close either.

### 4.4 Check plan, cuts, reserve use

**Check 1**: transfer' copy + phi8 + jacobi_257. **Check 2**: + jacobi_205
(or repair). Odds >95% for 257 in 1 check (every step has a checked R1
precedent with the same shape). If both land first try and gap-two /
filters also land, reserve check options in value order: (a) jacobi_65537
(~50 lines, same pattern); (b) branch-B mod-27 lift (Computational §4.2:
y % 27 ∈ {2,11,20}, t % 18 determines forbidden lift; formalize via
ZMod 27 + period-9 repunit reduction, ~60 lines, more new plumbing);
(c) jacobi_341. Do not spend reserve on residues corollaries.

---

## 5. Summary for the coordinator

1. `gaptwo.lean` — descent-with-invariant (no A^k classification, no
   coprimality step), ~250 lines, **checks 1–3**, cuts pre-agreed.
2. `jacobi257.lean` — pattern copy of jacobi_241, ~110 lines,
   **checks 4–5** (257, then 205 stretch).
3. `h2filters.lean` — h2mod5 base + cheap tier, then dichotomy port,
   ~250 lines cumulative, **checks 6–7**; zero leaf value, standalone API.
4. **Check 8** = reserve; fencepost k=3 = **0 checks, rejected**:
   upper fence y₁ = x³ + x²/d is false (exact-rational counterexamples
   (2,10), (2,3), (3,10), (3,5)); root offset x/(2d) defeats any
   fixed-denominator fence. Record that in the research record.
5. Nothing in this queue closes an H2/H3 leaf. Gap-two even–even is the
   headline exclusion; Jacobi-257/205 thin H2 density; filters narrow
   standalone parameter space. Odd–odd gap-two (Lucas LTE), general
   Jay prime-divisor form, and uniform k=3 fencepost remain research
   problems, not chunks.
