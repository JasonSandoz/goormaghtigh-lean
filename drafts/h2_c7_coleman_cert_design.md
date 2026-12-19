# C7 Coleman log valuations — certificate formalisation design (O2)

Date 2026-12-19. **No Lean check run** (per task; serialized queue).
Skeleton: `drafts/h2_c7_coleman_cert.lean.txt` (252 lines, sorries =
labelled obligations O2a–O2f). Assembly context:
`drafts/h2_r1h2_assembly_v5.lean.txt`, `RemainingInputs` fields
`c7_log_val0/4/5 : (L 0).valuation = 1`, `(L 4).valuation = 1`,
`(L 5).valuation = 3`, `L : Fin 6 → ℚ_[2]` abstract parameter.
Computation: `drafts/h2_c7_saturation.py` §D / `.out` (corrected);
`drafts/h2_c7_coleman.py` cubic-infinity series **diverges** and must
not be reused (its `(1,1,4,2,3,1)` is spurious; correct
`v₂(L) = (1,1,5,2,1,3)`, `L/2 mod 256 = (179,31,240,202,241,52)`).

## Verdict

**Feasible in principle, not a finite `decide`.** `L` can be *defined*
as the exact 2-adic series value `Lcert` (skeleton), instantiated for
the assembly parameter `L`, and then `c7_log_val0/4/5` become theorems
proved by a perturbation argument: explicit rational approximations
`R_j` of the right valuation plus tail/error bounds
`‖Lcert_j − R_j‖ < 2^{−v_j}`, closed by the already-drafted strict
ultrametric lemma `valuation_add_eq_of_lt`
(`h2_c7_coleman_formal.lean.txt`). The finite part is genuine finite
padic arithmetic (congruences mod `2^k`, `k ≤ 12`, on 196–294-digit
Mumford coefficients), but it sits inside ~1200–2000 lines of new
infrastructure (Hensel roots + Newton bounds, two series coefficient
recursions with a majorant bound, cubic algebra with coordinate norm
and trace, error propagation). It is a standalone subproject, roughly
comparable to the whole current Coleman formal file (621 lines) times
two to three — not an afternoon certificate. Until it is done, use the
labelled shrink below (2 fields instead of 3, no loss downstream).

Key logical point: defining `L := Lcert` does **not** smuggle in new
labelled content. Assembly `h2_of_remaining` is quantified over all
`L`; supplying the explicit `Lcert` deletes exactly the three O2
fields, while (O3) `c7_integral_vanishes` and (O4)
`c7_affine_expansion` keep their exact form — they now assert that the
Coleman integral's centre constant / annihilator is this explicit
vector, which is precisely the identification content they already
carried for abstract `L`. Conversely, `a63/b63` being really `63·D₀`,
`63 = #J(𝔽₂)`, tiny integrals summing to `63L`, signs, and disk
identifications are **not** needed for the valuation theorems: there
`a63/b63` are just explicit rational data. All Coleman theory remains
in (O3)/(O4), where it already was.

## The definition (skeleton summary)

Only components `0, 4, 5` are load-bearing downstream; `Lcert` sets
`1, 2, 3` to `0`. For `j ∈ {0,4,5}`, `63·Lcert_j = Taff_j + TinfLin_j
+ TinfCub_j` (63 is a 2-adic unit):

- **Roots.** `Aint` = denominator-cleared Mumford `a` for `63·D₀`
  (196–197-digit coefficients, copied programmatically from
  `h2_c7_saturation.out` §D into the skeleton; `v₂(a63) =
  (−1,−3,−4,−2,−2,−2,0)`, `v₂(b63) = (−1,−3,−4,−1,−2,−2)`).
  `ℚ₂`-roots: `α₁` (`v₂=2`, `≡2380 mod 4096`, disk sign `−1`), `α₂`
  (`v₂=1`, `≡1474`, sign `+1`), `β` (`v₂=−2`, `4β≡621 mod 4096`);
  remaining cubic factor `4y³+2012y²+96y+1175 mod 4096` (coefficient
  valuations `(0,5,2,2)` low→high) has roots `v₂=−2/3 ∉ ℚ₂` — the
  trace formula is essential, there is no root-wise definition in
  `ℚ₂`. Mathlib `hensels_lemma` (`Mathlib/NumberTheory/Padics/Hensel.lean`)
  gives roots in `ℤ_[2]` only: covers `α₁, α₂` directly and
  `γ=1/β` (`v₂=2`, `≡3476 mod 4096`) via the reciprocal polynomial.
  Probed Hensel data: `v₂(F(2380))=15, v₂(F′(2380))=1`;
  `v₂(F(1474))=13, v₂(F′(1474))=1`; `v₂(Grec(3476))=14,
  v₂(Grec′(3476))=2`. One Newton-bound lemma
  (`v₂(F(a))≥m, v₂(F′(a))=e, m>2e ⇒ v₂(α−a)≥m−e`) upgrades existence
  to the approximations the finite certificate consumes.
- **Affine series.** `Taff_j = −Φ_j(α₁) + Φ_j(α₂)`,
  `Φ_j(α) = Σ' n, h_n α^{n+j+1}/(n+j+1)`, `h` = coefficients of
  `1/√(1+4S(y))` (`1,−2,4,−10,26,−70,192,…`, integral, even past
  `h₀`; `central_binom_even` core already drafted).
- **Infinity series.** `ω_j = W_j(t) dt`, `t = X/(2y⁷)`,
  `W_j(t) = −u(t)^{5−j}/(Q(u)+uQ′(u))`, `t² = uQ(u)`,
  `Q(u) = 1+u+…+u¹²+u¹³/4`. Coefficients `c_{j,n} ∈ ℚ`, odd `n`
  vanish (`W₅ = −1+2t²−3t⁴+…`, `W₄ = −t²+3t⁴−6t⁶+…`,
  `W₀ = −t¹⁰+7t¹²−28t¹⁴+…`), but **not integral** for large `n`
  (the `u¹³/4` term: `v₂(c₅,₈₀)=−3`, `v₂(c₅,₂₀₀)=−10`). Empirical
  majorant `v₂(c_{j,n}) ≥ −n/6` holds for `n ≤ 200` (probed
  2026-12-19); any slope `< 1/3` suffices. Proving it (O2b) is the
  riskiest analytic lemma.
- **Cubic trace.** `K = ℚ₂[γ]/(reciprocal cubic)`,
  `γ³+(c₁/c₀)γ²+(c₂/c₀)γ+c₃/c₀` with coefficient valuations
  `(5,2,2)` — integral reduction, so coordinate sup-norm on
  `(1,γ,γ²)` is submultiplicative. Explicit trace
  `Tr(1)=3, Tr(γ)=−c₁/c₀ (v₂=5), Tr(γ²)=(c₁/c₀)²−2c₂/c₀ (v₂=3)`,
  hence `‖Tr x‖ ≤ ‖x‖_coord`; no need to identify with
  `Algebra.trace` for the definition. `t_cub = (γ²b₅+γ³b₄+…+γ⁷b₀)/2`;
  probed coordinate valuations `t_cub (1,4,−1)`, `t_cub² (2,0,0)`,
  `t_cub³ (1,1,1)`, `v₂(Tr t_cub)=v₂(Tr t_cub³)=1`, giving
  `‖t_cub^{3m+r}‖_coord ≤ 2^{1−m}`. Cubic factor itself = quotient
  of `Aint` by `(y−α₁)(y−α₂)(y−β)` in `ℚ₂[y]` (exact division from
  distinct roots); its coefficients are explicit polynomials in
  `α₁,α₂,β,a63`, approximated mod `2^k` with Lipschitz losses
  (`v₂(a63)≥−4`, `v₂(β)=−2`, `v₂(c₃)=2`).
- **Linear infinity.** `t_lin = b(β)/(2β⁷)`, `v₂(t_lin)=1`,
  `TinfLin_j = Σ' n, c_{j,n} t_lin^{n+1}/(n+1)`.

## Valuation proof: precision budget

Component valuations (`saturation.out` §D, `j = 0,4,5`):
`Taff (1,5,5)`, `TinfLin (11,3,1)`, `TinfCub (5,1,1)`. Needed:
`T₀ mod 4`, `T₄ mod 4`, `T₅ mod 16`.

- `j=0`: only `Taff₀ mod 4` — `αᵢ mod 4`, terms `n ≤ 1`
  (`h₀=1, h₁=−2`), tail `v₂ ≥ 3` from `h_n` even + `v₂(α)≥1`.
  Other components `v₂ ≥ 5` by bounds alone. **Easy.**
- `j=4`: only `TinfCub₄ mod 4` — leading term `−Tr(t_cub³)/3`,
  `v₂=1`; tail `n ≥ 4` via `ccoeff_bound` + `t_cub` decay + trace
  bound. `TinfLin₄ v₂=3`, `Taff₄ v₂=5` by bounds. **Medium.**
- `j=5`: `TinfLin₅ + TinfCub₅ mod 16` — genuine cancellation
  `v₂=1,1 → 3`. Finite sum `n ≤ N` (`N≈60` at slope `1/6`, `≈90`
  at slope `1/4`) in `K`-coordinates mod `2^k` plus `t_lin` series
  mod 16; `Taff₅ v₂=5` by bounds. **The real certificate.**
  Finite sums should be packaged as integer congruences in
  `ZMod (2^k)` triples closed by `decide`, not `norm_num` over ℚ
  with 294-digit coefficients (kernel `Nat` reduction of the
  Hensel congruence checks mod `2^15` is likewise untested for
  timing — first thing to probe at staging).

## Obligations and size estimates

| # | Content | Est. lines |
|---|---|---|
| O2a | Hensel roots `α₁,α₂,γ` + Newton bound + finite congruence checks | 200–300 |
| O2b | `h_n`, `c_{j,n}` recursions; integrality/evenness; majorant `v₂(c_{j,n}) ≥ −n/6−C` | 300–500 |
| O2c | Cubic quotient, `K`, coordinate norm, explicit trace, `t_cub` decay | 300–450 |
| O2d | Tail bounds for three series, error propagation (root/coeff approx → sum approx) | 250–400 |
| O2e | Finite congruence certificates (`j=0,4` mod 4; `j=5` mod 16, `n≤N`) | 150–300 |
| O2f | Assembly wiring: instantiate `L := Lcert`, delete 3 fields | ~50 |
| | **Total** | **~1250–2000** |

Minimal imports (skeleton): `PadicNumbers`, `Padics.Hensel`,
`Analysis.Normed.Group.Ultra` (ultrametric `tsum` bound, as in Coleman
formal file), `RingTheory.AdjoinRoot`, `Tactic.NormNum`. No
`import Mathlib`.

## Smallest labelled shrink available now (recommended interim)

Downstream, the three valuations are used only via
`annA4_valuation` (needs `v₂(L₀+L₅)=v₂(L₄)=1`) and `ann_vanishes`
(needs `L₄ ≠ 0`) — grep confirms no other use in Coleman formal file
or assembly v5. So replace, in both `C7ColemanInputs` and
`RemainingInputs`,

```
c7_log_val0 : (L 0).valuation = 1
c7_log_val4 : (L 4).valuation = 1
c7_log_val5 : (L 5).valuation = 3
```
by the two fields (C19 already uses this pattern:
`c19_log_val_zero_add_seventeen`)
```
c7_log_val4 : (L 4).valuation = 1
c7_log_val_zero_add_five : (L 0 + L 5).valuation = 1
```
and prove the `annA4_valuation` variant from these two (strictly
easier: no ultrametric step). This is also exactly what the finite
certificate proves most cheaply (`T₄ mod 4`, `(T₀+T₅) mod 4 = T₀
mod 4` since `v₂(T₅)=3`), and it drops the mod-16 cancellation from
the *labelled* surface — though not from the eventual `Lcert`
discharge if `v₂(L₅)=3` is wanted for the record. Do not shrink
further to `(annA4 L).valuation = 0 ∧ L 4 ≠ 0`: logically sufficient
but hides the Coleman content inside `annA4` and is not what any
computation directly certifies.

## Dead-end entry draft (for `dead_end.md`)

> **2026-12-19 — C7 O2: truncated-series definition of `L` is invalid;
> exact-series certificate is a subproject, not a finite check.**
> Defining `L` as a truncated rational approximation to the Coleman
> log (finite partial sums with rational root approximations) makes
> assembly fields `c7_integral_vanishes` / `c7_affine_expansion`
> **false**, not merely unproved: `annA4 L_trunc` agrees with the true
> annihilator only mod 256, so `ω₀ + annA4(L_trunc)ω₄ + ω₅` does not
> annihilate `J(ℚ)`. Assembly would be vacuous. `L` must be the exact
> `tsum` value (`Lcert`, `drafts/h2_c7_coleman_cert.lean.txt`) for O2
> discharge to be a genuine shrink. Evidence/design:
> `drafts/h2_c7_coleman_cert_design.md`. Related traps, all verified
> 2026-12-19 by PARI probe: (i) cubic roots have `v₂=−2/3 ∉ ℚ₂`, no
> root-wise `ℚ₂` definition — trace over cubic algebra essential;
> (ii) `u=1/y` infinity series diverges at cubic points (original
> `h2_c7_coleman.py` bug, spurious `(1,1,4,2,3,1)`), must use
> `t=X/(2y⁷)`; (iii) `W_j(t)` coefficients are not 2-integral
> (`v₂(c₅,₂₀₀)=−10`), a majorant bound `v₂(c_{j,n})≥−n/6−C` is
> required, integrality arguments from the affine disk do not
> transfer; (iv) Mathlib `hensels_lemma` is `ℤ_[p]`-only, `β` must go
> through `γ=1/β` and the reciprocal polynomial; (v) `j=5` needs
> mod-16 cancellation between linear and cubic infinity components
> (both `v₂=1`, sum `v₂=3`) — component-wise valuation bounds alone
> cannot close it. Interim shrink adopted in design: two fields
> `v₂(L₄)=1`, `v₂(L₀+L₅)=1`. Full discharge estimated 1250–2000
> lines (O2a–O2f); not attempted.
