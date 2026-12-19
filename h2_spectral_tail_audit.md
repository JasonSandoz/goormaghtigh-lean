# H2 spectral tail audit — q = 7/4, 4 ∣ y

Status: **UNVERIFIED / CONDITIONAL**. This note audits the pasted
spectral-tail argument against Tariolle, arXiv:2612.26449v1,
Proposition 2 (the formalized degree-six cyclic inequality from
openai/math rev `d8a83e95f278`), and against this repo's current
H2 map. Nothing here is LEAN-GREEN. The Lean skeleton in the paste
has not been compiled (no Lean toolchain in this workspace yet),
and several of its proof steps look broken as written (see §6).

Desk letters throughout: `x^2 + x + 1 = R_{2t}(y)`, `y` = small base,
`x` = large base, `X = 2x+1`, `D = y-1`, `N = 3y+1`,
`(2y^t)^2 - D X^2 = N`.

## 1. What the slice actually is

Repo status (README final map): odd `y`, `y ≡ 4 (mod 6)`, prime
powers, all `y ≡ 2 (mod 4)`, and all `y ≤ 2000` are closed
(LEAN-GREEN, pronic conditional on BHV for `ℓ ≥ 15`). The open
remainder is `4 ∣ y`, `y > 2000`, `t ≥ 6`.

For `4 ∣ y`, `y mod 12 ∈ {0, 4, 8}`; `y ≡ 4 (mod 12)` means
`y ≡ 1 (mod 3)`, already killed. So the paste's slice
`4 ∣ y`, `y ≡ 0, 8 (mod 12)` is exactly the surviving `4 ∣ y`
slice, intersecting both R1.H2.R1 leaves:

- `y ≡ 0 (mod 12)`: leaf H1 (`y ≡ 0 (mod 6)`) with `4 ∣ y`.
- `y ≡ 8 (mod 12)`: leaf H2 (`y ≡ 2 (mod 18)`, every divisor of
  `t` ≡ 1 mod 6) with `4 ∣ y`; the equation forces `y ≡ 2 (mod 9)`,
  so in fact `y ≡ 20 (mod 36)`.

Exact leaf signatures are in `lab/tree/R1.H2.R1.lean:49-81`
(H1/H2), under `lab/tree/R1.lean:32-35` (R1.H2 itself).

## 2. Numerics (recomputed)

With `α = (4/3)^(-1/8) = 0.96467863…` and
`S_+(q) = 2(α√q - 1)/(q-1)` (score at `c = d`, per unit `c`;
Tariolle eq. score, §2):

- `S_+(4) = 0.61957151` — loses to `2/3` by `0.04710`. The paste
  is right that q = 4 fails in a single orientation; Tariolle's
  `0.464 = 0.309 + 0.155` is the two-orientation sum at `c = d = h`
  with `h = (k-2)/2`, i.e. per unit `k`, not per unit `t log y`.
- `S_+(7/4) = 0.73639967`, surplus over `2/3` is `0.06973300`.
  q = 7/4 is near the slope maximum (max ≈ 0.73653 at q ≈ 1.7).
- `radLossCoeff = 2α√(7/4)/(3/4) = 3.40306633`.
- `budget(7/4) = -0.52386394`; global overhead
  `½log 3 + max{0, log 3 + budget(7/4)} = 1.12405450`
  (here `|R| = 2`, so `log(3|R|/2) = log 3`).
- `log 20000 = 9.90348755`; `e^9.9 = 19930.37 < 20000`. ✓

## 3. Constant assembly (the part the paste omits)

`constUB = 2.34` in the Lean skeleton is **not** obviously right;
it only works because of three offsetting terms the paste never
assembles. With `a₁ = X√D + 2y^t`, `b₁ = X√D - 2y^t`,
`a₁b₁ = -N`, `z₁ = a₁/b₁`:

Gain (Active, `p ∣ y`, `c = depth`, `d = c-1`,
`score = S_+·c - rad/(c + √(c²-1))`):

- odd `p ≠ 3`: `c = t·v_p(y)`, gain `S_+·t·v_p(y) - loss_p`,
  `loss_p ≤ rad/(2t-1)` per unit `log p`.
- `p = 2`: `m = t·v₂(y) + 2`, `c = m`, extra gain
  `+2·S_+·log 2 = +1.0209` beyond `S_+·t·log y` accounting.
  (Loss at p = 2 is extra: `≤ rad/(4t+3)·log 2 ≈ 0.026` at
  `t = 22`, since `v₂(y) ≥ 2`; must be absorbed explicitly.)
- `p = 3` (only when `y ≡ 0 (mod 12)`): `c = t·v₃(y) - 3/2`,
  `2·vf(3,+) = 1`, net `S_+·t·v₃(y) + (1 - 3S_+/2)`, i.e. a
  constant loss `(3S_+/2 - 1)·log 3 = 0.1152`. Loss denominator
  is `2c-1 = 2t-4` at `v₃ = 1`, slightly worse than `2t-1`;
  difference ≈ 0.007 at `t = 22`, absorb explicitly.

Costs:

- `p ∣ N` Inactive: `g_p = min{0, -1 + k/3}`, `k = v_p(N)`;
  sum `≥ -(2/3)log(3y+1) > -(2/3)log y - 0.7325`.
- `p ∣ D` Light: `g_p = min{0, k_p/2 - 1}`, `k_p = v_p(DX²)`;
  sum `≥ -½log(y-1) > -½log y`.
- `p = 3 ∣ X` (only when `y ≡ 8 (mod 12)`; then `3 ∤ y`, and
  conversely `y ≡ 0 (mod 12)` forces `3 ∤ X`): `g₃ = -½`,
  cost `½log 3 = 0.5493`. **Branch-exclusive with the p = 3
  Active loss above — do not add both.**
- Archimedean: `A = log(|a₁|^{2/3} + |b₁|^{2/3})` at either real
  embedding is `< (2/3)t·log y + (2/3)log 4 + ε`,
  `(2/3)log 4 = 0.9242`, `ε` negligible for `t ≥ 6`, `y > 2000`
  (small embedding term `< ((3y+1)/(2y^t))^{2/3}`).
- Overhead `1.1241` (above). Also Prop. 2 needs `9 ≤ A`
  (cap ≡ 0): true for `t ≥ 6`, `y > 2000` since
  `A ≈ (2/3)·6·7.6 ≈ 30`.

Total constant (coefficient of `log y` separated as `7/6 = 2/3 + 1/2`):

- `y ≡ 8 (mod 12)`: `1.1241 + 0.7325 + 0.5493 + 0.9242 - 1.0209
  = 2.3091` (+ ε losses ≈ 0.03) — fits under `constUB = 2.34`,
  barely. The ε terms must be tracked, not waved.
- `y ≡ 0 (mod 12)`: `1.1241 + 0.7325 + 0 + 0.9242 - 1.0209
  + 0.1152 = 1.8747` (+ ε).

Resulting inequality:
`(S_+ - 2/3)·t ≤ 7/6 + rad/(2t-1) + 2.34/log y` (approx).

## 4. Threshold improvement: y > 20000 is not sharp

Using the assembled constant 2.3091 (y ≡ 8 branch, the worse one):

- `t = 22` is excluded once `log y > 8.01`, i.e. `y > ~3010`.
- `t = 23` is excluded once `y > ~594`.

Combined with the repo's `y ≤ 2000` closure, the spectral tail
would give, on the whole open remainder (`4 ∣ y`, `y > 2000`):

- `t ≤ 22`, and `t = 22` only possible for `2000 < y ≤ ~3010`;
- `t ≤ 21` for `y > ~3010`.

So there is no leftover `2000 < y ≤ 20000`, `t` unbounded band.
The paste's framing ("collapsing to t ≤ 21 for y > 20000") both
undersells the threshold and omits the band; with the assembly
above the band is covered. (Margins at `y = 2000`, `t = 23`:
LHS coeff 1.6039 vs RHS 1.5461 — comfortable. At `y = 20000`,
`t = 22`: 1.5341 vs 1.4790.)

## 5. Local jets: skeleton plausible, adapter is the real work

Each of the five prime classes checks out at the level of
valuations (details verified in session 2026-12-18), including
the `p ∣ N` Hensel/derivation lift on
`p^k u₀² ∓ 4y^t u₀ + N/p^k = 0` (sign depends on whether the
divisible factor is `a₁` or `b₁`; `f'(u₀)` is a unit either way)
and the `p = 2` Active bound `JBound(z₁-1; m, m-1)`,
`m = t·v₂(y)+2`.

But the paste understates the formalization adapter. It is not
"one 10-line lemma beyond Tariolle":

1. Prop. 2 must hold for **every** embedding
   `τ : ℚ̄ → ℚ̄_p`, and `τ(z₁) ∈ {z₁, z₁⁻¹}`. Every local clause
   needs its `z₁⁻¹` form: Active/Light via
   `z₁⁻¹ ∓ 1 = ∓(z₁ ∓ 1)/z₁` with `z₁` a unit at those primes
   and a derivative bound on `z₁` itself (at `p = 2`,
   `v₂(δz₁) ≥ -1`; at `p ∣ D`, `v_p(δz₁) ≥ -1/2`). Inactive
   `m → -m`. The paste only mentions both embeddings for `p ∣ N`.
2. `R = {z₁, z₁⁻¹}` inverse-stable **with respect to ω**
   (Prop. 2 hypothesis): needs `D = y-1` non-square (true:
   `y ≡ 0 (mod 12)` ⇒ `D ≡ 11 (mod 12)`; `y ≡ 8 (mod 12)` is
   leaf H2, `¬IsSquare (y-1)`), `z₁ ∉ {0, 1, -1}`, `z₁² ≠ 1`,
   `|R| = 2`.
3. `μ_p(τ) = 0` for all `p, τ` (cap ≡ 0): `a₁, b₁` algebraic
   integers with `a₁b₁ = -N`; min valuation is 0 since exactly
   one factor is divisible by `p` when `p ∣ N`, neither otherwise.
4. `g` finitely supported: define `g_p` by the five classes,
   support inside prime divisors of `2yDNX`; the classes are
   disjoint (`gcd` facts: `gcd(2y, D) = gcd(2y, N) = gcd(D, N)
   = gcd(X, 2yN) = 1`, and `p ∣ D ⇒ p ∤ X`).
5. Jet bounds for `√D` in each ramification regime
   (`p ∣ y`: `D ≡ -1 mod p`, unramified; `p = 2`: loss 1;
   `p ∣ D`: `v_p(δ√D) ≥ k_p/2 - 1`; `p ∤ 2D`: `v_p(δ√D) ≥ 0`),
   plus quotient/product jet lemmas. Tariolle's `LowJets.lean`
   is built for `a = y+x`, `b = y-x`, `ab = 1` over ℚ; here
   `a₁b₁ = -N` in `ℚ(√D)`. Reuse is at the level of patterns
   (`weakRoot`, `weakTwoDiv`), not drop-in.
6. The exact Lean signatures in openai/math at `d8a83e95f278`
   (`Cyclic/Global.lean`, `Cyclic/Local.lean`, `Jets.lean` under
   `lean/OAI/NumberTheory/Beal/…`) must be read from source, not
   from the paper's Proposition 2 paraphrase. Names in the paste
   are already inconsistent (`HexCyclicSpectral` vs
   `HexSpectralBound`).

## 6. Lean skeleton in the paste: not checked, likely broken

- `norm_eq`: `ring_nf` + `omega` over Nat truncated subtraction
  (`y - 1`, `y^(2t) - 1`) is unlikely to close as written.
- `coprime_D_N`: `interval_cases g : Nat.gcd …` with only an
  upper bound in context; case discharge via `absurd hdvd
  (by decide)` needs the substitution to actually happen.
- `t_le_21`: the `Real.exp_bound` error term is written with a
  Nat-division expression that elaborates to 0 or fails to match
  Mathlib's statement; the final `nlinarith` product step
  (`exp 1 ^ 9 * exp 0.9 < 20000` from factor bounds) is not
  obviously found by `nlinarith`.
- `mod12_eight_survivors`: `interval_cases ht : s.t` does not
  substitute into the goal, so `left; rfl` for `t = 7` etc.
  will not close; needs `omega`-style finishing from `ht`.
- `slopeLB ≤ slopePlus`, `radLossCoeff ≤ radLossUB`, and the
  constant assembly (§3) are nowhere proved; they are folded
  into the `HexSpectralBound` hypothesis. Fine as a conditional
  architecture, but the hypothesis is then exactly as strong as
  the whole adapter + assembly.

## 7. Finite curves: corrections to the paste

- Naming: `C_t : x² + x + 1 = R_{2t}(y)` has genus `t-1`.
  Remaining after §4: `t ∈ {6, …, 22}` on `y ≡ 0 (mod 12)`
  (`t = 22` only `y ≤ ~3010`), `t ∈ {7, 13, 19}` on
  `y ≡ 8 (mod 12)` (using every prime factor of `t` ≡ 1 mod 6,
  which comes from the equation + `y ≡ 2 (mod 3)`, and is a
  separate hypothesis in the skeleton). `t = 3, 4, 5` remain
  Zone 3 conditional (Chabauty/Selmer/Coleman labelled hyps).
  "C₆–C₂₁" in the paste mixes `C_t` and `C_{2t}` conventions.
- **Composite `t` does not pull back to a lower curve.**
  `d ∣ t` gives `R_{2d}(y) ∣ R_{2t}(y) = x²+x+1`, divisibility,
  not an equality on `C_d`. Quotient/automorphism reductions
  may exist per curve, but each composite `t ∈ {6,8,9,10,12,14,
  15,16,18,20,21,22}` needs its own argument. The genuinely new
  prime curves on `y ≡ 0 (mod 12)` are `t ∈ {7,11,13,17,19}`
  (`t = 5` is Zone 3), but that does not dispose of composites.
- Rank `< genus` Chabauty at `p = 2` for `C₇, C₁₃, C₁₉`
  (genera 6, 12, 18) is a hope, not a plan: 2-adic Coleman is
  wild, and the repo's Architecture A exact-3-disk machinery is
  for the uniform-in-`t` curve family, not yet a per-curve
  rank computation. Magma/Sage 2-Selmer bounds per curve are
  the concrete first check.

## 8. Next steps, in order

1. Clone openai/math at `d8a83e95f278` and Tariolle
   `brocard-ramanujan`; read `Cyclic/Global.lean`,
   `Cyclic/Local.lean`, `Jets.lean`, `lean/Conditional.lean`,
   `lean/LowJets.lean` signatures verbatim. Decide the exact
   typed hypothesis to target (mirror `Conditional.lean`).
2. Install Lean toolchain (repo files claim v4.34.1) + Mathlib
   cache; check the paste's skeleton standalone, fix §6 items,
   so the conditional `t ≤ 21` (better: `t ≤ 22` for `y > 2000`)
   reduction is kernel-checked modulo the typed hypothesis.
3. Discharge the adapter (§5) class by class, `τ(z₁) = z₁⁻¹`
   forms included; assemble constants with ε terms (§3).
4. In parallel, per-curve rank/Selmer reconnaissance for
   `C₇, C₁₃, C₁₉` (branch B) before committing to Chabauty.

Credit line per repo convention: Gemini (Google) Neon High —
theorem guidance (for repo-derived material). Spectral input:
OpenAI openai/math `d8a83e95f278`; oriented-bound pattern:
Tariolle arXiv:2612.26449v1.
