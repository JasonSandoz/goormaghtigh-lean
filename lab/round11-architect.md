# Round 11 — Proof Architect: H2 descents, orbit certificates, Bugeaud–Laurent Sprint 1

Design only. No Lean checked by me; coordinator implements, serial checks,
budget 8 this round, submit nothing. Checker rules throughout: Mathlib-only
import, zero double-quote characters anywhere in source (comments included),
standard three axioms only, `decide +kernel` allowed.

Sources: `research-record.md` (Rounds 7–10 + LTS sync), `jay-gemini-notes-digest.md`
(UNVERIFIED claims — treated below as hypotheses to gate, not facts),
`lab/tree/R1.H2.R1.lean` (desk leaves, read verbatim), chunks `chunk1.lean`
(174), `gap2.lean` (235), `jacobi257.lean` (178), `fencepost.lean` (379) for
style/API, `gap2odd.lean` (1342, repaired version UNVERIFIED — pattern reuse
only, never import), Round 10 Outside §3.2 / Pure §3.2 (RD probe), Round 10
Architect §2 (QuadraticAlgebra API grep).

## 0. Notation and the two traps that decide the design

Desk/tree letters everywhere in Lean statements: `x` = length-3 base (large),
`y` = even-length base (small, Jay's `a`), length `2 * t`, `t ≥ 3` in leaf H1,
`t ≥ 7` in leaf H2. Equation: `repunit x 3 = repunit y (2 * t)`, i.e.
`x^2 + x + 1 = repunit y (2 * t)`. Jay/Gemini `a = t^2` is desk `y = s^2`
(rename the family parameter `s`; desk `t` is already the half-length).
Jay `a = t^2 - 1` is desk `y = s^2 - 1`.

Pell form (derive once, reuse everywhere): with `D = y - 1`, `X = 2 * y^t`,
`U = 2 * x + 1`,

    X^2 - D * U^2 = 3 * y + 1        (= 3 * D + 4)

from `(y - 1) * (2 * x + 1)^2 + 3 * (y - 1) = 4 * (y^(2t) - 1)`-style
algebra; in Lean one `linear_combination` from `sub_one_mul_repunit_add_one`
(chunk1/gap2 pattern) plus `repunit_three`. Positivity `X, U ≥ 1`, `U` odd.

Trap 1 (branch): both families hit ONLY leaf H1 of R1.H2.R1
(`y % 6 = 0`, `t ≥ 3`), never leaf H2 (`y % 18 = 2`): squares mod 18 lie in
`{0,1,4,7,9,10,13,16}`, so `s^2 % 18 = 2` and `s^2 % 18 = 3` (needed for
`y = s^2 - 1`) are both impossible (`decide` on `ZMod 18`, tree style
`three_dvd_iff`). In H1: `y = s^2` forces `6 ∣ s` (record, Round 10 Pure);
`y = s^2 - 1` forces `s` odd, `s^2 ≡ 1 [MOD 6]`. So the deliverable is a
strengthening of ONE leaf, not an H2 closure. Say so in every headline.

Trap 2 (Gemini claim status): the digest asserts elementary SL2(Z)-descent
proofs closing both families. I re-derived what I could (below): for
`y = s^2` the descent + seed forcing is real and elementary, but the closing
step is a Lucas/LTE valuation bound that descent alone does NOT give
(consistent with Round 10: seed forcing + ramified LTE gap, 350–600 lines,
~60%). For `y = s^2 - 1` I could not reconstruct any uniform closure and
found structural evidence against the naive form (§1.3). Both are therefore
designed as GATED modules: proved-interface-first, closing lemma as a named
hypothesis until Pure/Skeptic supply and verify the exact identity. Do not
let the coordinator burn checks hunting for the LTE step inside Lean.

## 1. H2 descents `y = s^2` and `y = s^2 - 1`

### 1.1 Statement forms

Scratch headline (standalone, local `repunit` exactly as chunk1/fencepost):

    theorem no_square_base {x s t : ℕ} (hs : 2 ≤ s) (ht : 2 ≤ t) :
        repunit x 3 ≠ repunit (s ^ 2) (2 * t)

    theorem no_square_succ_base {x s t : ℕ} (hs : 3 ≤ s) (ht : 2 ≤ t) :
        repunit x 3 ≠ repunit (s ^ 2 - 1) (2 * t)

(`t ≥ 2`, not `t ≥ 3`: `t = 2` is length 4, already dead on main via
`cube_contra`, but the family proof should not import that; if the proof
needs `t ≥ 3`, state `3 ≤ t` and note length-4 discharge is tree-side.
`s ≥ 2` resp. `s ≥ 3` keeps `y ≥ 4` resp. `y ≥ 8`; `y = 2` (`s` no) and
`y = 3` (`s = 2`, `y = s^2 - 1`) are not in H2 anyway since `y` even.)

Leaf-strengthening reduction form (only if/when both close; packaging round,
not this round): one file reducing `R1.H2.R1.H1`, leaves = H1 verbatim plus
two extra hypotheses, main discharges them:

    def H1 : Prop := ∀ x y t : ℕ, 2 ≤ x → 3 ≤ t → 6 ≤ y → y % 6 = 0 →
      y < x → x % 3 ≠ 1 → (∀ p : ℕ, p.Prime → p ∣ x ^ 2 + x + 1 → p % 3 = 1) →
      x * (x + 1) % y ^ 3 = y + y ^ 2 →
      (∃ a b : ℕ, a * b = y ∧ Nat.Coprime a b ∧ a ^ 3 ∣ x - y ∧ b ^ 3 ∣ x + y + 1) →
      (x ^ 2 + x + 1) % (y - 1) = 2 * t % (y - 1) →
      (t % 2 = 0 → y ^ 2 + 1 ∣ x ^ 2 + x + 1) →
      (t % 2 = 1 → y % 17 ∈ ({0, 2, 3, 4, 5, 6, 8, 12, 13} : Finset ℕ)) →
      (t % 3 = 1 → y % 7 ∈ ({0, 2, 5, 6} : Finset ℕ) ∧
        y % 13 ∈ ({0, 2, 3, 4, 6, 7, 12} : Finset ℕ)) →
      (t % 3 = 2 → y % 19 ∈ ({0, 5, 6, 8, 9, 12, 13, 14, 15, 17} : Finset ℕ)) →
      (t % 6 = 1 → jacobiSym (4 * y + 1) 241 ≠ -1) →
      ¬ IsSquare y → ¬ IsSquare (y + 1) →
      Goormaghtigh.repunit x 3 ≠ Goormaghtigh.repunit y (2 * t)

    theorem main : H1 → OMA.R_Goormaghtigh_goormaghtigh_conjecture_R1_H2_R1.H1

Copy the leaf hypotheses character-for-character from `lab/tree/R1.H2.R1.lean`
lines 49–63 at packaging time; the two `¬ IsSquare` lines are the only
addition. Leaf H2 of R1.H2.R1 is untouched (Trap 1) — a reduction of the
full R1.H2.R1 step would need H2 carried through unchanged as a second leaf;
do not claim more.

Conditional form for this round (what actually gets implemented first):

    theorem no_square_base_of_lte (hLTE : SquareBaseLTE) ... : ...

with `SquareBaseLTE` a `def ... : Prop` naming the exact valuation/index
bound in §1.2 step 5. Same pattern as `pell1.lean` `no_solution_of_le`
(Le as named hypothesis) — proven precedent in this lab.

### 1.2 `y = s^2`: what is proved on paper, what is the gap

`D = s^2 - 1`, `N = 3 * s^2 + 1`, unit `ε = s + √D` (norm 1), target
`X = 2 * s^(2t)`. Descent step (inverse unit, SL2(Z) matrix
`[[s, -(s^2-1)], [-1, s]]`, determinant 1):

    T (X, U) = (s * X - (s^2 - 1) * U, -X + s * U)

1. **Preservation + positivity.** `X'^2 - D * U'^2 = X^2 - D * U^2` by
   `linear_combination` (gap2 style). `X' > 0` always: `(sX - DU)(sX + DU)
   = X^2 + D * N > 0` and second factor positive — copy gap2
   `hV'pos`/`hU'pos` product-identity pattern verbatim.
2. **Descent.** While `U' > 0` (i.e. `X < s * U`), `U' < U`: equivalent to
   `(s - 1) * U < X`, true since `X^2 = (s^2 - 1) U^2 + N > (s-1)^2 U^2`
   for `s ≥ 2`. Strong induction on `U` (gap2 `pell_no_exactly_one_dvd`
   skeleton: `Nat.strong_induction_on`, base/terminal split). Terminates at
   a seed `(X0, U0)`, `X0, U0 ≥ 1`, `X0 ≥ s * U0`, reached in `r` steps;
   forward orbit `T⁻¹^[r] (X0, U0) = (X, U)` where
   `T⁻¹ (X, U) = (s * X + D * U, X + s * U)`.
3. **Seed bound.** Terminal `X0 ≥ s * U0` gives
   `N = X0^2 - D * U0^2 ≥ X0^2 / s^2`, so `X0^2 ≤ s^2 * (3 * s^2 + 1)`,
   `U0 < 2 * s` (squared forms only in Lean; no `Real.sqrt`).
4. **Rotation + seed forcing.** `T (X, U) ≡ (U, -X) [ZMOD s]`, and target
   has `s ∣ X`, `s ∤ U` (from `X^2 + U^2 ≡ 1 [ZMOD s]`... precisely
   `U^2 ≡ -1 [ZMOD s]`). So at the seed, `s ∣ X0` if `r` even, `s ∣ U0`
   if `r` odd. Classification (Outside §3.2, re-derived):
   - `s ∣ U0`, `0 < U0 < 2s` ⇒ `U0 = s`, `X0 = s^2 + 1` (seed B, `r` odd).
   - `s ∣ X0`, `X0 = s * τ`: equation becomes
     `s^2 * (U0^2 + 3 - τ^2) = U0^2 - 1`, quotient in `{0,1,2,3}` by the
     seed bound. `τ^2 = U0^2 + 2` and `τ^2 = U0^2 + 1` impossible
     (consecutive-square squeeze, chunk1 `lt_of_sq_lt_sq_of_nonneg`);
     quotient 0 ⇒ `U0 = 1`, `τ = 2`, seed A `(2s, 1)`; quotient 3 ⇒
     `τ = U0`, `U0^2 = 3 * s^2 + 1` (endpoint seed C, `r` even, exists
     only for sporadic `s`, e.g. `s = 4, 15`).
   Extra sporadic seeds with neither coordinate divisible by `s` exist
   (e.g. `s = 11`: `(38, 3)`, `(58, 5)`) but are unreachable from the
   target by the rotation — the proof must use reachability, not a
   claim that A/B/C are all seeds. State the classification lemma with
   the divisibility hypothesis explicit.
5. **THE GAP (LTE/index bound).** Seeds A/B/C, forward orbit `X_r = 2 *
   s^(2t)`, `t ≥ 2`. Size: `ε < 2s`, `α = X + U√D < 2X`, `α0 > 2s` give
   `r < 2t` (elementary: `(2s - 1)^(2t) > 2 * s^(2t-1)`-type bound;
   formalize squared/integer form, ~40 lines, `nlinarith` + `pow_le_pow_left₀`).
   Needed: `r ≥ 2t`, i.e. `s`-adic valuation of `X_r` grows at most
   linearly in `r` with slope `< 1` per step in the right normalization.
   For seed A even steps `Z_j = X_{2j} / (2s)`: `Z_j ≡ (-1)^j (j + 1)
   [ZMOD s^2]` (binomial expansion of `ε^(2j) = (-1 + 2sε)^j`; I verified
   `Z_j = (-1)^j (j+1) + s^2 * (integer)`), so `s^2 ∣ j + 1` — necessary
   but NOT sufficient: `j + 1 ≤ t` and `t` can exceed `s^2`. The full
   statement needed is a Lucas LTE at primes `p ∣ s`:
   `v_p (Z_j) ≤ v_p (j + 1) + C(p, s)` with explicit small `C`, or the
   shifted form `v_p (Z_j) ≤ v_p (j - j0) + C` — numerics (my check,
   `s = 6`, `p = 3`) show `v_3 (Z_j) - v_3 (j + 1)` is NOT ≤ 0
   (differences up to +4 for `j < 200`), so the naive LTE form is FALSE;
   the correct form has a `p`-adic shift `j0` (orbit-lifting index).
   This is exactly the Round 9/10 ramified-LTE difficulty. **Gate: Pure
   must supply the exact lemma statement + proof sketch (which sequence,
   which primes, `p = 2` treatment since `6 ∣ s`, explicit `C`) before
   any Lean check is spent on step 5.** Interface to implement against:

    def SquareBaseLTE : Prop :=
      ∀ s r X U : ℕ, 2 ≤ s → (seed A/B/C condition) →
        orbitPair s r = (X, U) → 2 * s ^ (2 * t) = X → 2 * t ≤ r

   (exact binders fixed when Pure delivers; keep `t` explicit).

### 1.3 `y = s^2 - 1`: design verdict — do not implement a closure

`D = s^2 - 2`, `N = 3 * s^2 - 2`, unit `ε = (s^2 - 1) + s * √D ≈ 2s^2`,
target `X = 2 * (s^2 - 1)^t`. Descent by `ε⁻¹` works formally (generic
core, §2) and terminates at a seed with `X0 = O(s^3)`, `U0 = O(s^2)`, but:
(i) mod `s` the step is `(X, U) ↦ (-X, -U)` — no rotation, no divisibility
forcing (target `X ≡ 2(-1)^t [ZMOD s]`, never divisible by `s`);
(ii) seed existence is sporadic: my enumeration `s` odd `3..29` finds norm
solutions only at `s = 3` (`y=8`: `(5,0)`, `(40,15)`), `s = 5` (`y=24`:
`(21,4)`, `(44,9)`), `s = 11`, `s = 25`, none at `s = 7, 9, 13, ..., 29`
in the seed box — consistent with Round 10 Outside (192/199 zero seed
orbits). A uniform elementary closure would have to prove insolubility or
classify seeds uniformly in `s`; neither is in the digest, and valuation
growth at `p ∣ s` is unavailable since `p ∤ y`. **Verdict: Gemini claim
unsubstantiated for this family. Budget 0 checks on a family closure.**
What IS available: per-`s` orbit certificates (§2) for sporadic `s` with
seeds (`s = 3, 5` obstructed, see §2.3), and the generic seed-box lemma
recording that most `s` have no seed at all — but proving no-seed for a
given `s` is again a per-base `decide` (§2), not a family theorem.
If Pure produces a genuine uniform argument, re-scope then; kill criterion
in §4.

### 1.4 Module structure and estimates (descent part)

One scratch file `h2desc.lean`, self-contained (checker: single file,
sibling imports not assumed; copy `repunit` + `sub_one_mul_repunit_add_one`
+ `repunit_three` from chunk1, ~30 lines). Sections:

| section | content | lines | checks |
|---|---|---|---|
| A | repunit API copy + Pell form lemma `pell_of_repunit_eq` | 60–90 | shared |
| B | generic unit descent core (§2.1, shared with orbit certs) | 220–300 | 2 |
| C | `y = s^2` seed forcing (steps 2–4) + rotation | 180–260 | 1–2 |
| D | size bound `r < 2t` + conditional headline `no_square_base_of_lte` | 80–130 | 1 |
| E | LTE step 5 | 150–350 if Pure lemma is elementary | 2–4, GATED |
| — | `y = s^2 - 1` family closure | — | 0 (verdict §1.3) |

Reuse: gap2 descent skeleton + positivity product identities (highest
value), chunk1 square squeeze, tree `ZMod` decide pattern for mod-18,
gap2odd `pellPair` iterate/add/taylor patterns (pattern only; file
unverified). New API risk: low (all `ℤ` arithmetic, `linear_combination`,
`nlinarith`, strong induction — all proven in gap2/fencepost).

## 2. Orbit-obstruction certificates

### 2.1 Generic core (shared with §1)

Fix `y ≥ 2`, `D = y - 1`, `N = 3y + 1`, and a norm-1 unit certificate
`p, q ≥ 1`, `p^2 - D * q^2 = 1` (NOT required fundamental: any norm-1 unit
works; larger unit ⇒ larger seed box and possibly more seeds, still sound).
Forward/back steps on `ℤ × ℤ`:

    def stepFwd (D p q : ℤ) (z : ℤ × ℤ) : ℤ × ℤ :=
      (p * z.1 + D * q * z.2, q * z.1 + p * z.2)
    def stepBack (D p q : ℤ) (z : ℤ × ℤ) : ℤ × ℤ :=
      (p * z.1 - D * q * z.2, -q * z.1 + p * z.2)

Generic lemmas (all `linear_combination`/`nlinarith`, gap2 patterns):

1. `norm_stepFwd`, `norm_stepBack`: `X^2 - D * U^2` preserved.
2. `stepBack_pos`: if `X, U ≥ 1`, norm `= N > 0`, then `(stepBack z).1 ≥ 1`
   (product identity `(pX - DqU)(pX + DqU) = X^2 + D * N`).
3. `stepBack_snd_lt`: if `(stepBack z).2 ≥ 1` then `(stepBack z).2 < U`
   (uses `X^2 > D * U^2` and `(p - 1)^2 < D * q^2`... check:
   `(p-1)/q < √D` iff `(p-1)^2 < D q^2 = p^2 - 1` iff `p > 1`; handle
   `p = 1` separately — then `q = 0`, excluded by `q ≥ 1` + norm eq unless
   `D = 0`. State `2 ≤ p`.)
4. `descent_to_seed`: strong induction on `U`. Any `X, U ≥ 1` with
   `X^2 - D * U^2 = N` reaches in `r` back-steps a seed `(X0, U0)`,
   `X0, U0 ≥ 1`, norm `N`, terminal `q * X0 ≥ p * U0`
   (i.e. `(stepBack seed).2 ≤ 0`), and `(stepFwd)^[r] seed = (X, U)`.
   Iterate-add lemma: `(stepFwd)^[r + L] z = (stepFwd)^[L] ((stepFwd)^[r] z)`
   via `Function.iterate_add_apply` (gap2odd `pellPair_add` pattern).
5. `seed_box`: terminal ⇒ `X0^2 ≤ p^2 * N` and `U0^2 ≤ q^2 * N`
   (from `N = X0^2 - D U0^2 ≥ X0^2 / p^2`, integer form
   `p^2 * N - X0^2 = (q X0 - p U0)(q X0 + p U0) ≥ 0` — verify identity:
   `p^2(X^2 - D U^2) - X^2 = (p^2 - 1) X^2 - p^2 D U^2
   = D (qX - pU)(qX + pU)`. Yes, with factor `D`. State that form.)
6. `orbit_mod_period`: if `(stepFwd)^[L] seed ≡ seed` in
   `(ZMod (y^2)) × (ZMod (y^2))` (coordinatewise cast), then for all `r`,
   `(stepFwd)^[r] seed ≡ (stepFwd)^[r % L] seed` mod `y^2`. Proof:
   induction on `r / L` or `Nat.mod_add_div` + iterate-add + congruence
   preservation (`stepFwd` is polynomial; `Int.ModEq` arithmetic or cast
   to `ZMod` and use `Function.iterate` on the cast pair — cleaner:
   define cast pair map and prove `cast (stepFwd z) = stepFwdZ (cast z)`
   by `Prod.ext` + `push_cast` + `ring`.)

### 2.2 Certificate lemma (the per-base interface)

    theorem orbit_obstructed {y p q L : ℕ} (hy : 2 ≤ y) (hp : 2 ≤ p) (hq : 1 ≤ q)
        (hunit : (p : ℤ) ^ 2 - (y - 1) * q ^ 2 = 1) (hL : 1 ≤ L)
        (seeds : List (ℕ × ℕ))
        (hseeds : ∀ X U : ℕ, 1 ≤ X → 1 ≤ U →
          (X : ℤ) ^ 2 - (y - 1) * U ^ 2 = 3 * y + 1 →
          q * X ≥ p * U → (X, U) ∈ seeds)
        (hperiod : ∀ z ∈ seeds,
          castPair (y ^ 2) ((stepFwd (y - 1) p q)^[L] (z.1, z.2)) = castPair (y ^ 2) z)
        (hnozero : ∀ z ∈ seeds, ∀ r < L,
          ¬ (y ^ 2 : ℤ) ∣ ((stepFwd (y - 1) p q)^[r] (z.1, z.2)).1) :
        ∀ x t : ℕ, 2 ≤ t → repunit x 3 ≠ repunit y (2 * t)

Proof: Pell form ⇒ `X = 2 y^t`, `t ≥ 2` ⇒ `y^2 ∣ X`; descend to seed in
`seeds`; `X` is forward-orbit coordinate; period reduces index mod `L`;
`hnozero` contradicts `y^2 ∣ X`. Note `t ≥ 2` suffices (length ≥ 4);
leaf H1 needs `t ≥ 3`, so certificate is stronger than leaf need.
`U = 0` seeds never arise (descent stops before crossing; seed `U0 ≥ 1`)
even when `3y + 1` is a square — no special case. Sign: all coordinates
`ℕ` at the interface, `ℤ` inside core; cast discipline is the main
elaboration risk, budget for it.

Per-base instance = 15–25 lines: concrete `y p q L seeds`, then
`hseeds`/`hperiod`/`hnozero` by `decide +kernel` after massaging to
decidable bounded form:
- `hseeds`: restate as `∀ U ∈ Finset.range (q * Nat.sqrt N + 2), ...`
  is NOT directly decidable as stated with `∀ X U`. Provide the decide
  form as a separate lemma: `seeds = (Finset.range B).filterMap ...`
  enumerating `U ≤ q * Nat.sqrt N + 1`, `X := Nat.sqrt (N + D * U^2)`,
  checking `X^2 = N + D * U^2 ∧ q * X ≥ p * U ∧ 1 ≤ U`; then
  `hseeds` follows from `seed_box` (`U0^2 ≤ q^2 N` ⇒ `U0 ≤ q * Nat.sqrt N + 1`,
  `Nat.le_sqrt`/`Nat.sqrt_le` API) + filterMap membership. The equality
  of concrete lists is one `decide +kernel`. Enumerating `U` only (not
  pairs) is essential: cost `O(q * sqrt N)` sqrt-checks, not `O(p q N)`.
- `hperiod`/`hnozero`: `∀ z ∈ seeds, ∀ r < L, P z r` with concrete lists
  is decidable if `P` is; but kernel must evaluate `(stepFwd)^[r]` on
  `ℤ` pairs with entries growing like `ε^r` — DO NOT evaluate over `ℤ`.
  Restate both over `ZMod (y^2)` pairs / `ℕ` residues: define
  `stepFwdMod (y p q : ℕ) : ℕ × ℕ → ℕ × ℕ` with `% (y^2)` at each step,
  prove `castPair ((stepFwd)^[r] z) = (stepFwdMod)^[r] (z.1 % y^2, z.2 % y^2)`
  by induction, and `y^2 ∣ X ↔ (stepFwdMod)^[r] seed |>.1 = 0`.
  Then decide evaluates bounded residues only. This mod-step definition
  is mandatory, not an optimization.

### 2.3 Cost per base and worked instances

Cost drivers: seed enumeration `O(q * sqrt(3y))` kernel sqrt/multiplies on
numbers `≤ p^2 * N`; orbit check `O(#seeds * L)` mults mod `y^2`;
`L ≤ y^4` worst case (state space), typically `O(y^2)` or less.
Regulator blowup is the real wall: fundamental unit `(p, q)` can be
exponential in `sqrt y`; for `y ≤ 1000` most bases are fine but some
`D = y - 1` have huge `p, q` — certificate cost is per-base unpredictable
and must be precomputed (Computational, outside Lean) before scheduling.

Verified by my own enumeration (Python, exact integer arithmetic; coordinator
to re-verify before Lean):
- `y = 6` (branch A smallest): `D = 5`, `N = 19`, `ε = 9 + 4√5`,
  seeds `(8, 3)`, `(12, 5)`, period `L = 4` mod 36, `X` residues
  `{8, 24, 28, 12}` / `{12, 28, 24, 8}` — never `0 mod 36`. OBSTRUCTED.
  Decide cost trivial (<100 ops). This is the pilot instance.
- `y = 24` (`s = 5`, `y = s^2 - 1`): `D = 23`, `ε = 24 + 5√23`,
  seeds `(21, 4)`, `(44, 9)`, period 24 mod 576, `X` never even
  `0 mod 24`. OBSTRUCTED, trivial cost.
- `y = 12`: `D = 11`, `ε = 10 + 3√11`, seeds `(9, 2)`, `(24, 7)`,
  period 24 mod 144, but `X ≡ 0 [ZMOD 144]` occurs (seed `(9,2)` at
  `r = 3`) — LIFTING, certificate correctly FAILS; this is the
  Bugeaud–Laurent base (§3). Do not schedule an orbit cert for `y = 12`.
- `y = 36` (`s = 6`): period 216 mod 1296, zero occurs — lifting, as
  expected since square bases are not orbit-obstructed in general.

Batching: many bases per file, one check, if total decide ops
`Σ (#seeds * L + q * sqrt(3y)) ≲ 2 * 10^6` (kernel `decide +kernel`
throughput unknown in TauCeti env; bench13 precedent: `Icc 3 512`
sqrt-checks ≈ 12 s kernel. Calibrate on pilot `y = 6, 24` batch first).
Lines: core 220–300 (shared §1.4B), cert lemma + mod-step bridge 120–180,
per base 15–25 generated lines. Checks: core 2 (shared), cert lemma 1–2,
pilot batch 1.

## 3. Bugeaud–Laurent Sprint 1: `QuadVal.lean` + `TruncLogExp.lean`

Target (later sprints, for interface design): desk `y = 12`, branch A,
`D = 11`, `N = 37`, `X = 2 * 12^t`, `t ≥ 2`, `ε = 10 + 3√11`,
seeds `(9, 2)`, `(24, 7)` (completeness via §2 seed box: `X0^2 ≤ 100 * 37`,
`U0^2 ≤ 9 * 37`; terminal check `3 * 24 = 72 ≥ 70 = 10 * 7` — seed
`(24, 7)` is barely terminal, a good test case). Prime `p = 3` is inert
in `ℚ(√11)`: `11 ≡ 2 [ZMOD 3]` is a non-square mod 3. With
`α = X + U√11`, `γ = ᾱ / α = c * ε^(-2r)`, `c = seedbar / seed`:
`v_3 (1 + γ) = t` (since `α + ᾱ = 2X = 4 * 12^t`, `v_3 (α) = 0` as
`N(α) = 37`), `ε ≡ 1 [ZMOD 3]`, `c ≡ -1 [ZMOD 3]` for both seeds
(check: seed `(9,2) ≡ 2√11`, seedbar `≡ -2√11`; seed `(24,7) ≡ √11`).
So `-γ ≡ 1 [ZMOD 3]` and `log_3 (-γ) = log_3 (-c) - 2r * log_3 (ε)` is a
two-log linear form of `3`-adic valuation `≥ t`, with `r = O(t)`.
Digest claims BL bound `|r| < 7.5e6`, 15 base-3 digits, modules
QuadVal/TruncLogExp/Bezout2D/InterpDet/Base12, 12–18 checks total,
75–85% compile odds (Gemini estimate, unverified). Sprint 1 = first two
modules only; interfaces below are designed so Sprint 2 (Bezout2D) can
consume them without rework. No `Padic` imports anywhere: everything is
congruences/divisibility in the quadratic ring and `ℚ`-algebra.

Ring choice: `QuadraticAlgebra ℤ 11 0` (`θ^2 = 11`, `θ = √11`), generic
in `D` where free: `QuadraticAlgebra ℤ D 0`. Round 10 Architect grep:
Mathlib has `QuadraticAlgebra` with star, norm as monoid hom, `norm_def`,
`isUnit_iff_norm_isUnit`; NO Euclidean domain instance (not needed here —
inert prime gives valuation without UFD). API names at TauCeti pin
v4.37.0-rc1 vs submission v4.33.1 are UNVERIFIED by me (no Mathlib source
tree on this machine to grep); first implementation step is a names probe
inside check 1 of QuadVal (state lemmas, `exact?`-free: use `show` +
`QuadraticAlgebra.ext` fallbacks). Fallback if API is hostile: define own
`structure Quad (D : ℤ) where re im : ℤ` with hand-rolled ring instance
(~120 lines, full control, zero API risk) — decide after names probe,
do not do both. My recommendation: probe QuadraticAlgebra first (Banwait
precedent `QuadraticAlgebra ℤ (-2) 1` compiles at v4.30; star/norm API
exists), own-structure as kill-switch.

### 3.1 `QuadVal.lean` — inert quadratic valuation, exact lemma list

Notation: `R D := QuadraticAlgebra ℤ D 0`, `θ := ⟨0, 1⟩`, coordinates
`α.re`, `α.im`, `star α = ⟨α.re, -α.im⟩`, `norm α = α.re^2 - D * α.im^2`.
Hypotheses as section variables: `p` prime, `hD : ¬ IsSquare (D : ZMod p)`
(inert), `hp2 : p ≠ 2` where needed.

1. `quad_ext`, `quad_add_re/im`, `quad_mul_re/im`, `quad_star_re/im`:
   coordinate computation rules. (May already exist as simp lemmas;
   wrap, do not reprove blindly.)
2. `norm_eq : norm α = α.re ^ 2 - D * α.im ^ 2`; `norm_mul`;
   `mul_star : α * star α = (norm α : R D)` (cast from `ℤ`).
3. `dvd_prime_iff : (p : R D) ∣ α ↔ (p : ℤ) ∣ α.re ∧ (p : ℤ) ∣ α.im`.
   (Scalar cast `= ⟨p, 0⟩`; forward by coordinates of quotient.)
4. `prime_dvd_norm_iff` (INERT KEY): `(p : ℤ) ∣ norm α ↔ (p : R D) ∣ α`.
   Proof: mod `p`, `re^2 ≡ D * im^2`; if `p ∤ im` then `D` is a square
   in `ZMod p` (field, `IsSquare` via `(re * im⁻¹)^2`), contradiction;
   so `p ∣ im`, then `p ∣ re^2`, prime ⇒ `p ∣ re`. ~40 lines, `ZMod p`
   field API (`ZMod.natCast_eq_zero_iff` tree pattern).
5. `pow_dvd_iff_norm`: `(p ^ n : R D) ∣ α ↔ (p : ℤ) ^ (2 * n) ∣ norm α`.
   Induction on `n`: divide by `p` using lemma 4 + norm multiplicativity
   (`norm (p * β) = p^2 * norm β`). This replaces a valuation function:
   Sprint 2 should consume divisibility predicates, not `padicValNat`
   of ring elements (no such API). If a numeric valuation is needed,
   define `qval p α := padicValNat p (norm α).natAbs / 2` and prove
   `qval_eq_of_dvd` corollaries — defer unless Bezout2D demands it.
6. `unit_mod_prime`: `¬ (p : ℤ) ∣ norm α → ∃ β, α * β ≡ 1 [MOD p]`
   in coordinates: `β = star α * (norm α)⁻¹` over `ZMod p` algebra
   `QuadraticAlgebra (ZMod p) D 0`; state as existence of `β : R D` with
   `p ∣ (α * β - 1).re ∧ p ∣ (α * β - 1).im`. Needed to form `γ = ᾱ/α`
   and `c = seedbar/seed` as congruence classes mod `3^n`.
7. `conj_div` interface: for `α` with `p ∤ norm α`, define
   `gammaOf α : R D` := chosen `β` with `α * β ≡ star α [MOD p^?]`.
   CAREFUL: inverse mod `p^n` for all `n` needs Hensel lifting of the
   inverse (Newton iteration `β' = β * (2 - α * β)`, elementary, ~50
   lines, works since `α * star α = norm α` is a `p`-unit scalar).
   Lemma: `exists_inv_mod_pow : ¬ p ∣ norm α → ∀ n, ∃ β,
     (p ^ n : R D) ∣ (α * β - 1)`. Induction via Newton step.
   This is the only Hensel in Sprint 1; digest flags Hensel off-by-one
   as a risk — state with `p^n ∣ α * β - 1` exactly, test `n = 0, 1`
   by `decide` at `D = 11, p = 3, α = 9 + 2θ` inside the file as
   example checks (no double quotes; `example ... := by decide`).
8. Specializations `D = 11, p = 3`: `not_isSquare_eleven_zmod_three`
   by `decide`; norm values `norm (9 + 2θ) = 37`, `norm (24 + 7θ) = 37`,
   `norm (10 + 3θ) = 1` by `norm_num [norm_eq]`; congruences
   `ε ≡ 1`, `c ≡ -1` stated coordinatewise mod 3 for both seeds
   (as `∃ β, 3 ∣ ...` via lemma 7, or direct: `seed * (-1) ≡ seedbar
   [MOD 3]` coordinate check by `decide`-able arithmetic — prefer direct
   coordinate form, no inverse needed for the congruence statement).

Estimates: 300–450 lines, 2–3 checks (names probe inside check 1).
Risks: QuadraticAlgebra API names/coercions (mitigated by fallback),
`ZMod p` IsSquare manipulation, cast `(p : R D)` vs `⟨p, 0⟩` defeq.

### 3.2 `TruncLogExp.lean` — truncated log/exp without Padic imports

Design decision: **log via powering limit, not power series.** Series
`log (1 + z) = Σ (-1)^(i+1) z^i / i` forces denominator management
(`i` divisible by `p`) and a formal-power-series multiplicativity proof —
both high-friction in Lean. Powering form: for `γ ≡ 1 [MOD p]`,

    logApprox (p m : ℕ) (γ : R D) : QuadraticAlgebra ℚ D 0 :=
      (γ ^ (p ^ m) - 1) / p ^ m

(coerced to `ℚ`-algebra; division by scalar `p^m` exact in `ℚ`).
Multiplicativity is then elementary algebra, and LTE gives valuation.
Exp is only needed by InterpDet (Sprint 3); Sprint 1 provides the
congruence predicate + expTrunc series with valuation tail bound, or
defers exp entirely — see kill criteria.

Congruence/valuation predicate over `ℚ`-algebra (denominators prime to `p`
allowed, since e.g. `z^2 / 2` at `p = 3` is `3`-integral but not integral):

    def ValGe (p : ℕ) (n : ℕ) (x : QuadraticAlgebra ℚ D 0) : Prop :=
      ∃ y : R D, ∃ u : ℕ, ¬ p ∣ u ∧ u • x = (p ^ n : ℚ) • (y : QuadraticAlgebra ℚ D 0)

Exact lemma list:
1. `valGe_add`, `valGe_sub`, `valGe_mul_integral` (multiply by `R D`
   element), `valGe_smul_nat` (multiply by `r : ℕ` preserves; if
   `p^a ∣ r` improves by `a`), `valGe_of_dvd` (from `(p^n : R D) ∣ α`
   in `ℤ`-ring to `ValGe p n (α : ℚ-algebra)`), `valGe_trans` (monotone
   in `n`), `valGe_zero`. ~120 lines of denominator bookkeeping; the
   `u` witness multiplies. Risk: coercion `R D → QuadraticAlgebra ℚ D 0`
   API (`QuadraticAlgebra.map`? ring hom from `ℤ → ℚ` base change —
   UNVERIFIED; fallback own-structure makes this trivial, another point
   for the fallback).
2. `logApprox_mul`: `γ ≡ 1`, `δ ≡ 1 [MOD p]` (coordinatewise) ⇒
   `ValGe p m (logApprox p m (γ * δ) - logApprox p m γ - logApprox p m δ)`.
   Proof: `(γδ)^(p^m) = (1 + p^m A)(1 + p^m B)` expansion, error
   `p^m * A * B` with `A, B` integral-ish (`A = logApprox` itself;
   need `ValGe p 0 (logApprox p m γ)` first: lemma 3).
3. `valGe_logApprox`: `γ ≡ 1 [MOD p]` ⇒ `ValGe p 0 (logApprox p m γ)`,
   and LTE sharpening: if `(p^s : R D) ∣ (γ - 1)`, `s ≥ 1`, `p` odd,
   then `ValGe p s (logApprox p m γ)` and NOT `ValGe p (s + 1)` provided
   the exact-valuation half is proved: `γ = 1 + p^s * w`, `p ∤ w`
   (coordinatewise, inert lemma 4 to phrase `p ∤ w`) ⇒
   `γ^(p^m) = 1 + p^(s+m) * w + (terms divisible by p^(s+m+1))`
   via binomial theorem (`add_pow`, `Nat.choose` divisibility
   `p ∣ choose (p^m) i` for `0 < i < p^m`; Mathlib
   `Nat.Prime.dvd_choose_self` / `dvd_choose_pow` names to probe).
   This is ring LTE, bespoke (Mathlib LTE is for `ℤ/ℕ` only, Round 10
   Architect). ~150–220 lines; highest-value lemma in the module.
   Exactness (`¬ ValGe (s+1)`) needs the `w` unit condition transported
   through ValGe — state carefully, this is where off-by-ones live.
4. `logApprox_pow`: `ValGe p m (logApprox p m (γ ^ r) - r • logApprox p m γ)`
   by induction on `r` from lemma 2 (error accumulates `r` times;
   for application `r < 3^15`, choose `m ≥ t + 15` — interface must
   expose the `m` vs `r` tradeoff explicitly, Sprint 2 consumes it).
5. `logApprox_inv`: `γ * δ ≡ 1 [MOD p^(m+1)]` ⇒
   `ValGe p m (logApprox p m γ + logApprox p m δ)` (from lemma 2 with
   `γ * δ = 1 + p^(m+1) * w`, lemma 3). Needed for `ε^(-2r)` and
   `c = seedbar / seed` via QuadVal lemma 7 representatives.
6. Application interface (state, prove in Base12 sprint, not Sprint 1):
   `ValGe 3 t (logApprox 3 m (-c) - (2r) • logApprox 3 m ε)` for
   `m ≥ t + 15`, from `v_3 (1 + γ) = t` + lemmas 2–5. Sprint 1 only
   ensures the lemma shapes compose to this.
7. `expTrunc` (DEFERABLE): `expTrunc (N : ℕ) (w : QuadraticAlgebra ℚ D 0)
   := Σ i ∈ Finset.range N, w ^ i / i !`, lemmas: tail
   `ValGe p N (expTrunc (N + k) w - expTrunc N w)` for `ValGe p 1 w`
   (term valuation `i - v_p (i!) ≥ N` for `i ≥ N + something`;
   `v_p (i!) ≤ i / (p - 1)` bound needed — fiddly), and
   `expTrunc_logApprox` congruence. Recommend: state `expTrunc` +
   tail lemma only if checks remain; InterpDet may not need exp at all
   (interpolation on `r ↦ -c * ε^(2r) + 1` directly). Do not let exp
   eat Sprint 1 budget.

Estimates: 450–650 lines, 3–4 checks. Risks: `ℚ`-algebra coercion API,
binomial choose divisibility names, ValGe denominator bookkeeping,
exact-valuation off-by-one. Dependencies: QuadVal lemmas 3–5, 7 only.

## 4. Implementation order within the 8-check budget, kill criteria

Serial checks, coordinator-run, log grepped for `error`/`sorry` after each
(Jay standing instruction: never trust wrapper exit code). Order is by
(value × probability) / checks, with shared core first:

1. **Check 1 — PellOrbit core draft** (§2.1 lemmas 1–5 + §1.4A Pell form,
   ~300 lines). Kill/redirect: if descent positivity or seed-box identity
   needs >2 repair rounds, stop and re-derive on paper; do not patch
   blindly. This core serves descents, orbit certs, and BL seed
   completeness — highest leverage in the round.
2. **Check 2 — core repair + orbit mod-step bridge** (§2.1 lemma 6,
   §2.2 cert lemma statement with proof). Kill: if `ZMod`/cast bridge
   fights >1 check, restate cert lemma purely over `ℕ` residues
   (`stepFwdMod`) with congruence hypotheses, defer cast bridge.
3. **Check 3 — pilot orbit certs `y = 6` and `y = 24`** in one file
   (decide calibration). Kill: if kernel decide for these trivial
   instances takes >60 s or fails to evaluate, the decide-form is wrong
   (probably evaluating over `ℤ` or pair enumeration) — fix form before
   any batch. Success = two unconditional per-base exclusions banked.
4. **Check 4 — `y = s^2` seed forcing + rotation** (§1.2 steps 2–4,
   conditional headline with `SquareBaseLTE` hypothesis, size bound if
   space). Gate BEFORE this check: Pure/Skeptic confirm seed
   classification incl. endpoint seed C and sporadic-seed reachability
   argument. Kill: if classification needs the LTE lemma to even state,
   park descent, move budget to QuadVal.
5. **Check 5 — repair of check 4 / size bound `r < 2t`.** Kill: if
   Pure has not delivered exact LTE statement by here, descent work
   STOPS at conditional headline (banked, honest); no check spent
   searching for LTE inside Lean. `y = s^2 - 1` family: no check at any
   point unless Pure overturns §1.3 on paper.
6. **Check 6 — QuadVal draft** (§3.1 lemmas 1–5 + names probe).
   Kill-switch: if QuadraticAlgebra API blocks >1 check, switch to
   own-structure `Quad D` (re-estimate +120 lines, −API risk) and
   re-run as check 7, pushing TruncLogExp out of the round.
7. **Check 7 — QuadVal completion** (lemmas 6–8, Hensel inverse,
   `D = 11, p = 3` specializations + decide examples). Kill: Hensel
   off-by-one unresolved after this check ⇒ state inverse existence
   only mod `p` (lemma 6 form) and flag Sprint 2 interface change.
8. **Check 8 — reserve.** First priority: repair whichever of checks
   4–7 is one error from clean (abc2 lesson: never leave a one-token
   fix unverified). If all clean: TruncLogExp `ValGe` + `logApprox_mul`
   draft (§3.2 lemmas 1–2) as Sprint 1 head start. TruncLogExp LTE
   (lemma 3) does NOT fit this round honestly; it is Sprint 1b.

Explicitly out of this round: LTE closing step for `y = s^2` (gated on
Pure), `y = s^2 - 1` family closure (verdict negative), orbit-cert batch
beyond pilot (needs Computational precompute of `(p, q, L, seeds)` per
base + regulator screen), Bezout2D/InterpDet/Base12, expTrunc beyond
statement, any submission/desk action.

## 5. Honest odds and value

- PellOrbit core + pilot certs (`y = 6, 24` unconditional exclusions):
  80–90% within checks 1–3. Value: reusable core for all three
  programmes; per-base exclusions are density-zero fragments, close no
  leaf, but certify the certificate pipeline end-to-end.
- `y = s^2` conditional headline (seed forcing + size, LTE as hypothesis):
  65–75% within checks 4–5. Unconditional closure: gated on LTE lemma
  that numerics show is NOT the naive form; <25% this round, and only
  via Pure paper work first.
- `y = s^2 - 1` uniform closure as claimed in digest: <10% as stated;
  structural obstruction identified (§1.3). Per-`s` certs only.
- QuadVal complete: 60–75% within checks 6–7 (API risk). TruncLogExp
  full: not this round; BL total 12–18 checks (Gemini) is optimistic
  given ValGe/LTE friction — my estimate 16–24 checks across sprints,
  compile odds 50–65%, with exact-valuation off-by-one and
  `ℚ`-coercion API as top risks. BL payoff if it lands: `y = 12`
  unconditional exclusion (one base, branch A) + template for other
  lifting bases; still closes no leaf.
