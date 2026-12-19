# Wave 13 pinch — sharper jet bound at `p ∣ N = 3y+1`?

**Verdict: NO-GO. The loss coefficient `2/3` is sharp within the Cyclic
`Local` framework; `LB = 1/2` or `1/3` is not achievable by a sharper
local derivative/jet bound, by `y % 36 = 20`, by `p mod` anything, or by
the squarefree part of `N`.** The jet loss `D_jet = 1` in
`inactive_N_of_sol` is attained, at every `p ∣ N` with `p ∤ v_p(N)`
(in particular every squarefree prime `k = 1`, which is exactly where
the `2/3` comes from), by the framework's own Fontaine/prism jet.
No Lean run, no commit. Data: `h2_wave13_pinch_jet.py/.out` (this dir).

## 1. Setup and exact valuations

Desk letters as in `h2_spectral_adapter.lean`: `D = y-1`, `N = 3y+1`,
`X = 2x+1`, `a₁ = Xδ + 2y^t`, `b₁ = Xδ - 2y^t`, `δ² = D`, `z₁ = a₁/b₁`,
`a₁b₁ = -N`, `a₁ - b₁ = 4y^t`, `a₁ + b₁ = 2Xδ`. Branch B:
`y ≡ 20 (mod 36)`, so `4 ∣ y`, `3 ∤ y`, `t ∈ {7,13,19}` in the pinch.

Fix `p ∣ N`, `k = v_p(N) ≥ 1`. Then `p ≠ 2` (`N` odd), `p ≠ 3`
(`N ≡ 1 mod 3`), `p ∤ y` (else `p ∣ 1`), `p ∤ D` (`N = 3D + 4`),
`p ∤ X` (norm eq `(2y^t)² = DX² + N`: `p ∣ X ⇒ p ∣ 2y^t`), and `δ` is a
`p`-adic unit. The adapter §10 argument gives, with
`α = v_p(a₁)`, `β = v_p(b₁)`: `α,β ≥ 0`, `α + β = k`,
`min(α,β) = 0` (since `a₁ - b₁ = 4y^t` is a unit), so
`{α,β} = {0,k}` and `m := v_p(z₁) = ±k`. Exact side valuations:

| case | `v_p(z₁)` | `v_p(z₁-1)` | `v_p(z₁+1)` |
|---|---|---|---|
| `α=k, β=0` | `k` | `0` | `0` |
| `α=0, β=k` | `-k` | `-k` | `-k` |

(`z₁-1 = 4y^t/b₁`, `z₁+1 = 2Xδ/b₁`, both numerators units.)
Hensel-lifted local examples in the `.out` (solve `δ²=D`,
`X²D = 4y^{2t}-N mod p^{k+3}`) confirm both rows occur for
`t = 7,13,19`, e.g. `y=20, p=61, k=1`; `y=2072, p=6217, k=1`;
`y=56, p=13, k=2`. So these valuations are not vacuous and no local
condition forces `k ≥ 2`.

**`p mod` restriction (already implicit, no gain).** Mod `p`,
`y ≡ -1/3`, so `D = y-1 ≡ -4/3`. The norm equation mod `p` gives
`(2y^t)² ≡ DX²` with both `2y^t, X` units, hence `(D/p) = 1`, i.e.
`(-3/p) = 1`, i.e. **`p ≡ 1 (mod 3)`** for every `p ∣ N` of an actual
solution (verified in data: Legendre `(D/p)=1 ⟺ p≡1 mod 3` on
`p ∣ N`, 0 mismatches). `y % 36 = 20` adds nothing further at `p ∣ N`:
it fixes `v₂(y) ≥ 2` and the `p=3` branch, both already spent
elsewhere in the adapter. No congruence on `p` (mod 9, 12, …) enters
the jet bound below, which is attained for *every* prime `p`.

## 2. What improvement would require

`Shape.Local` (`Cyclic/Local.lean`, signatures md §2) has three
constructors. At `p ∣ N` (`p ≠ 3`, so `vd = wild = vf = 0`):

- **Active/Light are impossible.** Both need
  `JBound (z₁ ∓ 1) m' (m'-1)` with `m' > vd + wild = 0`, hence
  `v_p(z₁ ∓ 1) ≥ m' > 0`. The table gives `v_p(z₁ ± 1) ∈ {0, -k}`.
- **Inactive** needs `JExact z₁ m (m - D_jet)`, `D_jet ≥ 0`, and gives
  `gain ≤ min(0, -D_jet + |m|/3) = min(0, -D_jet + k/3)`.
  Current: `D_jet = 1`, `gain = min(0, -1 + k/3)`
  (adapter `gain` def, `inactive_N_of_sol` §10).
- Summed loss `-Σ gain·log p`: `k=1` contributes `(2/3)log p`,
  `k=2` contributes `(1/3)log p` (i.e. `1/6` per unit `log N`),
  `k ≥ 3` contributes `0`. The `2/3` coefficient
  (`sum_gain_N_ge`) is entirely the squarefree primes.
- `LB = 1/2` needs `gain ≥ -1/2` at `k=1`, i.e. **`D_jet ≤ 5/6`**;
  `LB = 1/3` needs **`D_jet ≤ 2/3`**. Any `LB < 2/3` needs
  `D_jet < 1` at `k=1`. (`q` is absent from the inactive gain, so
  retuning `q` does not touch this class.)

So the whole question is: is `JExact z₁ m (m - D_jet)` true for some
`D_jet < 1`, i.e. does every jet `j` satisfy
`v_p(j.D z₁) ≥ m - D_jet` with `D_jet < 1`? **No.**

## 3. Sharpness: the Fontaine jet attains `D_jet = 1`

A jet (`Jets.lean`) is `D : ℚ̄_p → ℂ_p` with
`‖D(x+y)-Dx-Dy‖ ≤ max(‖x‖,‖y‖)` and
`‖D(xy)-xDy-yDx‖ ≤ ‖x‖‖y‖`. The upstream construction itself supplies
an extremal one: for a Fontaine datum `F` (exists:
`Jets/FontaineWitt.lean:224` `nonempty_fontaine`), `F.D`
(`Jets/FontaineDual.lean:178`, `D_add`/`D_mul` at :206/:224) is a jet,
and it is literally the prism derivative (`Jets/PrismConstruction.lean:213`,
`D := F.D`) used to prove the spectral inequality. Compose with
`ℚ̄_p → ℂ_p` to view it as a `Jet p`.

**Claim 1: `F.D p = 1`.** `F.dual : A →+* ℂ_p[ε]` lifts `θ` with
`snd (F.dual F.param) = -1` (`FontaineDual.lean:136`), where
`param = p - bracket p` (`FontaineBase.lean:84`; `bracket` = Teichmüller
lift, `θ(bracket x) = x` for `‖x‖ ≤ 1`). For `‖x‖ ≤ 1`,
`F.D x = snd (F.dual (bracket x))` (`D_of`, :180). Since `dual` is a
ring hom, `snd (dual (p : A)) = 0`, so
`-1 = snd(dual(param)) = -F.D p`. ∎

**Claim 2: `v_p(F.D N) = k-1` whenever `p ∤ k`.** Write `N = p^k u`,
`p ∤ u`. Jet proxy calculus (`Jet.Proxy.pow/mul`, `Jets/Algebra.lean`):
`Proxy p (F.D p) 1` with `F.D p = 1` gives
`|F.D(p^k) - k p^{k-1}| ≤ p^{-k}`; `Proxy u (F.D u) 0`
(`JBound.natCast u 0 0`, so `v_p(F.D u) ≥ 0`) and multiplying gives
`|F.D N - (p^k F.D u + u k p^{k-1})| ≤ p^{-k}`. The bracket has
valuation exactly `k-1` when `p ∤ k` (first term `≥ k`, second
`= k-1`). Hence `v_p(F.D N) = k-1`, and likewise `v_p(F.D(-N)) = k-1`
(add axiom at `(N,-N)`: error `≤ ‖N‖ = p^{-k}`). ∎

**Claim 3: `v_p(F.D z₁) = m - 1` whenever `p ∤ k`.** Use
`v_p(F.D a₁), v_p(F.D b₁) ≥ 0` (adapter `JBound a₁ 0 0`, `JBound b₁ 0 0`)
and the mul axiom `|D(ab) - aDb - bDa| ≤ |a||b| = p^{-k}` at
`a₁b₁ = -N`: since `v_p(D(a₁b₁)) = k-1`, the divisible factor
(`a₁` if `α=k`, else `b₁`) has derivative valuation exactly `k-1`.
Then `a₁ = z₁b₁`, mul axiom error `≤ |z₁||b₁|`:
- `α=k, β=0` (`m=k`): error valuation `≥ k`, `v_p(z₁ D b₁) ≥ k`,
  `v_p(D a₁) = k-1` ⇒ `v_p(b₁ D z₁) = k-1` ⇒ `v_p(D z₁) = k-1 = m-1`.
- `α=0, β=k` (`m=-k`): error valuation `≥ 0`, `v_p(z₁ D b₁) = -1`,
  `v_p(D a₁) ≥ 0` ⇒ `v_p(b₁ D z₁) = -1` ⇒ `v_p(D z₁) = -k-1 = m-1`. ∎

Therefore `JExact z₁ m (m - D_jet)` is **false for every
`D_jet < 1`** at every `p ∣ N` with `p ∤ k` — in particular all
`k = 1` (the bottleneck) and `k = 2`. The inactive gain
`min(0, -1 + k/3)` is the optimal gain obtainable from
`Shape.Local` at `p ∣ N`, for both orientations `σ` (`z₁`, `z₁⁻¹`),
independently of `y % 36`, `p mod` anything, and `t`.

*Edge case `p ∣ k`:* then the same proxy computation shows
`v_p(D N) ≥ k` for **every** jet (using `v_p(D p) ≥ 0`), so
`D_jet = 0` holds at such `p`. But `p ∣ k` forces `k ≥ p ≥ 7`
(`p ≡ 1 mod 3`), where the gain is already capped at `0` by the
`-vd` branch. No benefit.

*Rescaling loophole, closed:* replacing `(a₁,b₁)` by `(λa₁,λb₁)`
leaves `z₁` fixed and raises `padMin` by `(2/3)v_p(λ)`, but `Global`
charges `padMin ≤ cap p` and `9 + primeSum cap ≤ A`, so the gain
increase is paid back in `cap`/archimedean budget. It is not a jet
improvement and nets nothing in the pinch inequality.

## 4. Squarefree part: no aggregate rescue

Exact loss, with `s(k) = (2k/3) - loss_k` the saving over `(2/3)log N`
(`s(1)=0`, `s(2)=1`, `s(k)=2k/3` for `k≥3`):

```
loss = (2/3) log N - Σ_{p∣N} s(v_p(N)) log p,     c(y) := loss/log N.
```

`LB ≤ 1/2` would need saving `≥ (1/6) log N`; `LB ≤ 1/3` saving
`≥ (1/3) log N` — i.e. a *powerful part* of `N` comparable to `N`
itself. Nothing in the equation forces that (Hensel examples above
have `k=1` local solutions at `t=7,13,19`), and statistically the
saving is `O(1)`: heuristically
`E[saving] = Σ_{p≥5} log p · E[s(v_p)] ≈ 0.224`, so
`E[c(y)] = 2/3 - O(1/log N) → 2/3`. Data (`y = 20 mod 36`,
`y ≤ 1,800,020`, 50,001 values; `.out` for full table):

| population | squarefree `N` (`c=2/3` exactly) | mean `c` | mean saving | `c≤1/2` | `c≤1/3` |
|---|---|---|---|---|---|
| all `y≡20 (36)` | 91.19% (theory `9/π²=91.19%`) | 0.6509 | 0.227 | 3.68% | 0.54% |
| admissible: all `p∣N ⇒ p≡1 (3)` | 96.04% | 0.6588 | 0.113 | 2.02% | 0.36% |
| admissible, `y>2000` | 96.04% | 0.6588 | 0.113 | 2.02% | 0.35% |

Prime-factor incidences (admissible): `k=1` 97.6%, `k=2` 2.1%,
`k=3` 0.24%, `k≥4` 0.04%. The necessary condition `p≡1 (mod 3)` for
all `p∣N` is a genuine restriction on `y` (45.7% of the class in
range, density heuristically decaying like `(log N)^{-1/2}`), but it is a
sieve/counting input about `y`, not a per-prime gain: conditioned on
it, `c(y)` is *closer* to `2/3`, not smaller. Exploiting it would
require a new global argument outside `Local`, and alone it bounds
nothing (infinitely many such `y`).

## 5. What it would have bought (illustrative only)

With adapter constants (`slopeLB`, `radLossUB`, `constUB`, `D`-loss
`1/2` retained), `t=19` ceiling `(S-2/3)·19·L ≤ (LB+1/2+rad/37)L+const`:
`LB=2/3 ⇒ L≤35.6, y≲2.8e15`; `LB=1/2 ⇒ L≤10.1, y≲2.4e4`;
`LB=1/3 ⇒ L≤5.9, y≲359`. Attractive but unattainable locally —
do not allocate further waves to sharpening this jet.

**Only salvage (free, tiny):** record the exact loss
`-(2/3)log N + Σ s(k)log p` in place of `sum_gain_N_ge`'s
`-(2/3)log N` (likewise exact `D`-class loss). Worst case
(squarefree `N`, 96% of admissible `y`) saving is `0`, so no uniform
constant improves; it only helps case splits on non-squarefree `N`
in finite ranges.
