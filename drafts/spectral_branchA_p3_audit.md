# Spectral Branch A audit: is p = 3 depth fully used?

Date: 2026-12-19. Scope: read-only audit of the checked spectral
adapter (`h2_spectral_adapter.lean`, identical constants in
`h2_spectral_adapter_v2.lean`, `h2_spectral_bridge_full.lean`,
`h2_spectral_hg_full.lean`) against the suggestion that on Branch A
(`y ≡ 0 (mod 12)`) the valuations
`v₂(y-1) = v₃(y-1) = v₂(3y+1) = v₃(3y+1) = 0` and
`v₃(4y^{2t}) ≥ 2t` might mean `p = 3` is not credited as Active,
and that re-running `Global` for `t = 17..21` with sharper constants
could knock out `t = 18, 20, 21` before Selmer/Coleman.

**Verdict: no knockout. `p = 3` is already Active at full interface
depth. A Branch-A-specific constant is available cheaply
(`2.35 → 2.02` with existing rounded inputs, `→ ≈1.79` with exact
accounting) and it shrinks the `y`-ranges at `t = 19, 20, 21`
materially, but it cannot eliminate any of `t = 17, 18, 20, 21`
on `y > 2000`, and `t = 18` is not eliminable by constants or by
re-optimising `q` within this shape at all (asymptotic deficit
`≈ 0.0082·log y`).** The worthwhile deliverable is three
height-bound corollaries, not a curve elimination. Details below;
all numerics recomputed in Python (mpmath, 30 digits) for this audit.

Desk letters: `x²+x+1 = R_{2t}(y)`, `X = 2x+1`, `D = y-1`,
`N = 3y+1`, `(2y^t)² - D X² = N`, `a₁ = Xδ + 2y^t`,
`b₁ = Xδ - 2y^t`, `δ² = D`, `z₁ = a₁/b₁`, so
`z₁ - 1 = 4y^t / b₁`, `z₁ + 1 = 2Xδ / b₁`, `a₁b₁ = -N`
(`h2_spectral_adapter.lean:26-31,120-175`).

## 1. The valuation suggestion, checked

On `y ≡ 0 (mod 12)`:

- `D = y-1 ≡ 11 (mod 12)`, so `v₂(D) = v₃(D) = 0`. ✓
- `N = 3y+1 ≡ 1 (mod 36)`, so `v₂(N) = v₃(N) = 0`. ✓
- `v₃(4y^{2t}) = 2t·v₃(y) ≥ 2t`. ✓ as stated, but this is **not**
  the jet depth. The Active jet is on `z₁ - 1 = 4y^t / b₁`
  (`h2_spectral_adapter.lean:175`), whose numerator has
  `v₃(4y^t) = t·v₃(y)`. The exponent `2t` in the norm equation does
  not double the depth: `a₁ - b₁ = 4y^t`, and squaring it is not an
  operation the `Local` interface sees. There is no missing factor
  of two.
- Also `3 ∤ X` on Branch A: `y ≡ 0 (mod 3)` gives
  `x²+x+1 ≡ 1 (mod 3)`, so `x ≡ 0 or 2 (mod 3)` and
  `X = 2x+1 ≡ ±1 (mod 3)`. So the off-class `p = 3`, `3 ∣ X`
  Inactive cost `-½log 3` does **not** apply on Branch A. This is
  already credited: the gain function branches on `p ∣ y` first
  (`h2_spectral_adapter.lean:178-194`), the `three_X` field assumes
  `¬ p ∣ y` (`:348-356`), and prime-sum assembly is explicitly
  branch-exclusive (`:2363-2401,2591-2600`).

So the premise "check whether `Cyclic/Local.lean` credits `p = 3`
as active on `y ≡ 0 (mod 12)`" resolves to: yes, it does, and the
adapter already uses it. `Local` itself is upstream
(`~/workspace/oai-lean/OAI/NumberTheory/Beal/Cyclic/Local.lean:15-55`,
signatures transcribed in `h2_cyclic_signatures.md` §2); the
adapter's job is choosing the constructor per prime class, and at
`3 ∣ y` it chooses `Shape.Local.active true` via
`active_y_of_sol` (`h2_spectral_adapter.lean:894-1111`), whose
statement covers every `p ∣ y` including `p = 3`.

## 2. Depth accounting at p = 3: full interface depth, shape-imposed loss

`mActive s p = t·v_p(y) + (2 if p = 2 else 0)`
(`h2_spectral_adapter.lean:170-173`). At `p = 3`:
`m = t·v₃(y)`, exactly `v₃(z₁ - 1)`, since `b₁` is a 3-adic unit:
`a₁b₁ = -N` with `v₃(N) = 0` and both factors integral, proved in
`active_y_of_sol` via `‖σ a₁‖ = ‖σ b₁‖ = 1`
(`:1003-1045`). The jet bound fed to `Local.active` is
`JBound (z₁ - 1) m (m-1)` (`:1064-1083`), the maximum the
constructor accepts in form (`h : JBound (x - ε short) m (m-1)`,
`Local.lean:46`).

The loss is in the shape's depth formula, not in unused valuation:

```
depth hex p short m = m - wild p + vd p - 2·vf p short
wild 3 = 1,  vd 3 = 1/2,  vf 3 true = 1/2
⇒ c := depth = m - 3/2,   d := c - 1   (both maximal allowed:
   hc : c ≤ depth, hd : d ≤ depth - 1, taken at equality,
   h2_spectral_adapter.lean:1095-1105)
gain(3) = 2·vf + score(7/4, log(4/3)/4, c, c-1)
        = 1 + score(c, c-1),  c = t·v₃(y) - 3/2
```

(`gain_active_lower_three`, `:1892-1965`, proves the usable form
`gain ≥ slopeLB·t·v₃ - radLossUB/(2t-1)·v₃ - 23/100` per unit
`log 3`.) Alternatives at `p = 3` are strictly worse and correctly
not used: Inactive gives `min(-vd, vd - wild - D + |m|/3) = -1/2`
at `m = v₃(z₁) = 0`; Light gives `2vf + min 0 (c-1) = 1`, versus
Active `≈ S₊·t·v₃(y) ≈ 0.736·t·v₃(y)` with `t ≥ 6`. Long side
(`z₁ + 1 = 2Xδ/b₁`) is a 3-adic unit (`X, δ, b₁` all units:
`D ≡ -1 (mod 3)`), so there is no second depth to harvest.

**Conclusion of §2:** within the `Global Shape.Local` interface,
`p = 3` depth is fully used — exact valuation, maximal `c`, maximal
`d`, exact gain formula. The `-3/2` depth shift and the `+1` vf
credit (net constant loss `(3S₊/2 - 1)·log 3 ≈ 0.1152`) are imposed
by the hex shape at its wild prime `p = n = 3`; recovering them
would require a different shape or a stronger local theorem, not a
constant tweak. This matches the original audit
(`h2_spectral_tail_audit.md` §3, `p = 3` bullet).

## 3. Where the constants actually leak

The master inequality (all four adapter copies identical) is

```
(slopeLB - 2/3)·t·L ≤ (7/6 + radLossUB/(2t-1))·L + constUB,
slopeLB = 0.73639, radLossUB = 3.4032, constUB = 2.35, L = log y
```
(`h2_spectral_adapter.lean:205-212,425-429`), giving `t ≤ 22`, and
`t ≤ 21` for `L ≥ 8.2` (`:481-499`). `constUB = 2.35` is the
**worst-branch** constant: exact assembly is `≈2.3091` on
`y ≡ 8 (mod 12)` (pays the `-½log 3` off-class cost) and
`≈1.8747` on Branch A (`h2_spectral_tail_audit.md` §3). The Lean
proof already computes both branches separately in
`primeSum_lower_of_sol` (`:2591-2687`, `by_cases h3 : 3 ∣ s.y`) and
then throws the Branch A slack away by stating one `constUB`.

Leaks, largest first:

1. **Unified constant (Branch A): `2.35` vs `≈2.02` available from
   the existing rounded proof, `≈1.79` exact.** See §4.
2. **p = 3 loss rounded for `t ≥ 6`, not `t ≥ 17`:**
   `gain_active_lower_three` charges `23/100` per `log 3`, from
   `(3·slopeLB/2 - 1) ≈ 0.1046` plus radical-denominator excess
   `radLossUB/(2t-4) - radLossUB/(2t-1) ≤ 0.12` maximised at
   `t = 6` (`:1704-1712,1923-1950`). At `t ≥ 17` the excess is
   `≤ 0.0104`, so the true charge is `≤ 0.115` (exact values
   `0.1149, 0.1137, 0.1127, 0.1119, 0.1112` at `t = 17..21`).
   Saving `≈0.115·log 3 ≈ 0.126` of constant.
3. **Radical-loss allocation:** per-prime loss is
   `R/(2·mActive - 1)·log p` with `mActive = t·v_p(y)`
   (`+2` at `p = 2`), but the assembly charges
   `R/(2t-1)·v_p(y)·log p` and sums to `R/(2t-1)·L`
   (`gain_active_lower_ne_three`, `:1832-1890`). Worst case on
   Branch A (`v₂ = 2`, `v₃ = 1`, all other `v_p = 1`, squarefree
   tail) the true loss is
   `R/(2t-1)·(L - 2log 2 - log 3) + R/(4t+3)·log 2
    + R/(2t-4)·log 3`,
   i.e. a further constant saving `δ(t) ≈ 0.098, 0.093, 0.089,
   0.085, 0.081` at `t = 17..21` against the `R/(2t-1)·L` charge.
   No coefficient saving is available uniformly: a squarefree tail
   makes `Σ_{p∣y} log p ≈ L - log 2`, so the `R/(2t-1)` coefficient
   is asymptotically real.
4. **Overhead rounded `1.13` vs exact `1.12405`**
   (`overhead_le`, `:2418-2450`): saving `0.006`.
5. **Slope/radical rounding:** `slopeLB = 0.73639` vs
   `S₊ = 0.73639967`, `radLossUB = 3.4032` vs `R = 3.40306633`:
   negligible (`< 10⁻⁴` in the final thresholds).
6. **N/D costs:** `-(2/3)log N - (1/2)log D` with
   `log N ≤ L + log 3 + 1/3000`, `log D ≤ L` (`:2628-2650`). The
   per-prime bounds `min 0 (-1 + k/3) ≥ -(2/3)k` and
   `min 0 (k/2 - 1) ≥ -k/2` are equalities at `k = 1`, and
   `D, N` coprime to 6 does not force any `k ≥ 2`. No uniform
   coefficient improvement; constant slack `≤ 0.001`.

Items 2–4 are already inside the gap between the `2.02` of §4 and
the exact `≈1.79`; item 1 is the only free win.

## 4. Branch-A constant from the existing proof: 2.02

`primeSum_lower_of_sol` in the `3 ∣ y` branch needs exactly

```
C ≥ overhead + (2/3)log 4 + 1/1000 + (2/3)(log 3 + 1/3000)
    - 2·slopeLB·log 2 + (23/100)·log 3  ≈ 2.0197
```

using the proof's own inputs (`overhead ≤ 1.13`, d9 log bounds).
So `constA := 202/100` closes the same `linarith` with margin
`≈ 0.00035` — thin but the d9 bounds are far tighter than that.
For comfort `203/100` costs nothing measurable below. Proposed
(main agent, serialized check; **not** done here — no Lean by
agents):

- `primeSum_lower_branchA (s : Sol) (h3 : 3 ∣ s.y)` : same statement
  as `primeSum_lower_of_sol` with `constUB` replaced by `202/100`;
  proof = existing proof, `3 ∤ y` branch deleted.
- `spectral_ineq_branchA (hg) (s) (hA : s.y % 12 = 0)` :
  `(slopeLB - 2/3)·t·L ≤ (7/6 + radLossUB/(2t-1))·L + 202/100`.
  Note `spectral_ineq_of_global` currently routes through
  `AdapterInputs.primeSum_lower` (`:389-396,425-429`); the branch
  version should bypass the field and use
  `primeSum_lower_branchA` directly, or add a branch field.
  All four adapter copies carry the same constants — apply to the
  copy that assembly actually consumes (`h2_spectral_bridge_full.lean`)
  and mirror, or accept drift explicitly (existing drift risk,
  STATUS).
- Pure-arithmetic corollaries per §5 table (cutoff lemmas in the
  style of `cutoff_19`, `:298-314`).

Exact-accounting constant (items 2–4 of §3 also fixed):
`C_A(t) ≈ 1.776, 1.781, 1.786, 1.790, 1.794, 1.797` at
`t = 17..22`. That requires restating
`gain_active_lower_three` with a `t`-dependent loss and reworking
the active-sum allocation; only worth it if a height bound below
is load-bearing for a finite check (see §6).

## 5. What sharper constants buy at t = 17..22

Write the inequality as `F(t)·L ≤ C` with
`F(t) = (S₊ - 2/3)·t - 7/6 - R/(2t-1)`, `S₊ = 0.73639967`,
`R = 3.40306633` at `q = 7/4`. `L > log 2000 ≈ 7.601` on the slice.

| t  | F(t)     | L ≤, C=2.35 (current) | L ≤, C=2.02 (Branch A, §4) | L ≤, C≈1.79 exact | y ≤ (exact) |
|----|----------|----------------------|----------------------------|-------------------|-------------|
| 17 | -0.08433 | —                    | —                          | —                 | —           |
| 18 | -0.00870 | —                    | —                          | —                 | —           |
| 19 | +0.06629 | 35.45                | 30.56                      | 26.94             | 5.0×10¹¹    |
| 20 | +0.14074 | 16.70                | 14.37                       | 12.72              | 3.3×10⁵     |
| 21 | +0.21472 | 10.94                | 9.42                       | 8.35              | 4.2×10³     |
| 22 | +0.28832 | 8.15                 | 7.01                       | 6.23              | 5.1×10²     |

Reading:

- **t = 17, 18: `F(t) < 0`. No constant, however sharp, excludes
  them** — the inequality is vacuous as `L → ∞`. Re-running
  `Global` per-`t` changes nothing; `Global` has no `t` input, the
  `t`-dependence is entirely in this arithmetic.
- **t = 20, 21: `F(t) > 0` but `C/F(t) > log 2000` even at exact
  constants**, so solutions with `2000 < y ≤ 4.2×10³` (t=21) /
  `y ≤ 3.3×10⁵` (t=20) are not excluded. Not knockouts; height
  bounds only. (t=21 at exact constants is within a factor ~2 of
  the `y ≤ 2000` closure — the closest any of these gets.)
- **t = 22 Branch A is eliminated by the Branch A constant alone**
  (`L ≤ 7.01 < 7.601` at `C = 2.02`), i.e. the existing
  `h2_t22_finite.lean` finite check (2000 < y ≤ 3640, STATUS) would
  become redundant on Branch A if §4 lands. Already closed, so
  this is simplification, not progress.
- **t = 19 Branch A:** `log y ≤ 30.6` at `C = 2.02`, vs the
  existing unified `log y < 36` corollary
  (`log_y_lt_36_of_t_eq_19`, `:2738-2745`). (Branch B t=19 keeps
  the unified bound; it pays the off-class cost.)

## 6. Can q re-optimisation or another shape cross t = 18?

`q = 7/4` was chosen near the slope maximum
(`S₊(q)` max `≈0.73653` at `q ≈ 1.7`;
`h2_spectral_tail_audit.md` §2). Scanning `q ∈ (1, 5]` at
`0.001` steps (numeric, not a proof): `F(18)` is maximised at
`q ≈ 1.736` with `F(18) ≈ -0.00820`, still negative. The deficit
is structural: `(S₊ - 2/3)·18 ≈ 1.2573` against costs
`7/6 + R/35 ≈ 1.2639`. Larger `q` shrinks `R` and the overhead
(`C_A(2.5) ≈ 1.635`) but `S₊` falls faster; smaller `q` raises
`S₊` marginally and blows up `R`. No `q` makes `F(18) > 0`, and
since `C > 0` always, no `q` excludes t=18 even at bounded `L`
beyond what the constant already says (nothing). Same scan:
`max F(17) ≈ -0.0840` at `q ≈ 1.736`. For `t ≥ 19` the current
`q` is within `0.001` of optimal `F(t)`; re-optimising `q` would
also force redoing every rounded constant and the overhead bound
for a `< 2%` threshold gain. Not recommended.

Square shape: slope maximum is lower (the hex shape is the one
matching `x²+x+1`; cf. D12 transfer audit, slope max `0.7366`
already insufficient there). No.

**What would actually move t = 18:** a coefficient improvement,
not constants — e.g. a local theorem recovering part of the
wild-prime depth loss `3/2` at `p = 3` (worth up to
`(3S₊/2 - 1)·log 3 / L` in constant terms only — still not
coefficient), or sharper N/D cost coefficients (blocked by
squarefree worst case, §3 item 6), or a genuinely different
input (Selmer/Coleman, as planned). Note even recovering the
*entire* p=3 constant loss only moves `C`, and `F(18) < 0`
means constants are irrelevant at t=18. The p=3 depth is
coefficient-exact already: gain `S₊·t·v₃(y)·log 3` is the
`t·log 3` share of `S₊·t·L`.

## 7. Recommendation

1. **Do not spend CAS/Lean time trying to eliminate t = 18, 20, 21
   spectrally.** t=18 is asymptotically out of reach of this shape;
   t=20/21 survive at small `y` under any constants. Selmer/Coleman
   remains the route, as in STATUS/plan.
2. **Land the cheap Branch A constant `202/100`** (§4) in the
   bridge copy + mirror, with corollaries:
   `log y ≤ 30.6` (t=19, Branch A), `y ≤ 1.8×10⁶` (t=20),
   `y ≤ 1.3×10⁴` (t=21; `L ≤ 9.42`), and t=22 Branch A closed
   without the finite check. These are height inputs for
   Coleman/MW-sieve/finite-check budgeting, and they tighten
   `curve_A` dispatch ranges in assembly. Serialized check by main
   agent; expected small (one proof branch deleted, cutoff lemmas
   copied from `cutoff_19`).
3. **Exact constants (`C ≈ 1.79`) only if** a t=21 finite check
   over `2000 < y ≤ 4.2×10³` (vs `1.3×10⁴`) or t=20 sieve bound
   becomes load-bearing. The extra work is the `t`-dependent p=3
   loss (§3 item 2) and radical allocation (§3 item 3), both
   contained in §12/§14 of the adapter.
4. Update STATUS/OBLIGATIONS only when §4 is checked; until then
   this file is an audit, not a claim. In particular do not write
   "t=20/21 knocked out spectrally" anywhere — false at every
   constant level above.

## Friction footer

- Slowed by: four adapter copies with identical constants but
  different tails (drift risk already in STATUS); had to verify
  identity of constants by grep across all four before trusting
  line refs from one. The suggestion's `v₃(4y^{2t})` framing
  invited a factor-of-two depth hunt that the `z₁ - 1` formula
  dispels in one line — briefs proposing valuation improvements
  should state which jet (`z₁ ∓ 1`, `z₁`) and which constructor
  (`active/inactive/light`) they claim is under-credited, with the
  current `m, c, d` values.
- Guessed: `q`-scan is numeric (0.001 grid), not an interval proof
  that `max F(18) < 0`; margin `-0.0082` is large against grid
  error but a Lean claim would need the analytic bound. Exact
  constant `C_A(t)` assumes audit assembly (§3 of
  `h2_spectral_tail_audit.md`) plus §3 items 2–3; not re-derived
  from Lean statements line by line. `202/100` margin `0.00035`
  computed against the proof's stated bounds, not by running Lean
  (agents do not run Lean).
- Rule that would help: spectral/constant briefs state the target
  as `F(t)·L ≤ C` with current `F(t)` sign per `t` — if
  `F(t) ≤ 0`, constant-sharpening briefs for that `t` are
  automatically out of scope, which would have saved the
  t=17/18 half of this audit.
