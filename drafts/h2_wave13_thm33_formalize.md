# Wave-13 audit — formalizing Pham/Hotta Map R (degree-12) via OpenAI Thm 3.3

Date: 2026-12-19. Audit only: **no Lean run, no commit.** Sources:
sparse clone `~/workspace/openai-math-sparse` at pinned
`d8a83e95f2784780115951f4e26343f0de305676` (`lean/` only; preprints
excluded), branch adapter `h2_spectral_adapter.lean` (2743 lines) /
`h2_spectral_hg_full.lean` (`hg_proved`, 798-module closure built),
Pham Hexagon 2612.03209v1 `main.tex` (§2 preliminaries, §4 Map R;
unrefereed), Hotta 2612.02415v1 as cited by Pham.

## Verdict

1. **Theorem 3.3 (variable-order rational-flag spectral height) is
   NOT in the Lean upstream under another name.** Upstream's own
   scope note says so, and the declaration/filename/content searches
   below find no step-profile `a(u)`, no per-interval flag/point, no
   `R*`/`λ`/`Φ` quadratic-form API anywhere in NumberTheory.
2. **What is proved upstream is a single-band, fixed-flag special
   case**: `Spectral.inequality : SpectralInequality`
   (one `Band`, one integer det-1 `Flag` per finite place, Galois
   totally complex `K`), packaged for us as hexagonal
   `Global Shape.Local` (`hg_proved`). That is exactly what the
   current adapter consumes (q = 7/4, slope 0.7364, t ≤ 22/21).
3. **Map R cannot be obtained by instantiating `Global`/`Fiber`
   cleverly.** The gain is genuinely the variable order
   (order 1/2/1 profile) plus fiber height-sharing over 12 roots;
   `Global`'s per-ratio archimedean bound + `padMin` normalization
   averages the two `T`-branches back to the adapter slope
   (§4). `Fiber` stops at d = 3/4/6; `Cyclic/DegreeTwelve` is a
   Beal `PrimitiveSum` bound, not the R cover.
4. **Feasible route (recommended spike): simulate the profile by
   summing 3–4 single-band applications** of the already-built
   `Spectral.inequality` through the general seam
   `Bridge.stable_le` / `Bridge.Admissible.bound`, with flags
   rescaled per band. This is a math-dictionary derivation first
   (bands ↔ profile intervals, flag scaling ↔ order, constants
   ↔ `Φ, λ`), then ~600–1400 lines of new Lean. It is *not*
   guaranteed to reproduce Pham's constants; even a lossy version
   plausibly improves t ≤ 22 to t ≤ 9–11 on our slice, which is
   the real payoff. Go/no-go is a numeric dictionary check before
   any Lean.
5. Formalizing Thm 3.3 in generality, or extending the
   `SpectralBound` proof machinery to profiles, is out of scope:
   the single-band proof already sits in a 798-module /
   5.9M-char closure.

Payoff if Pham's bound is reproduced on our slice
(`4 ∣ y`, `y > 2000`, `t ≥ 6`, `n = 2t`): even `n ≥ 18` gives
`y ≤ 1731 < 2000` (Pham Table, n=18), so only `t ∈ {6,7}` plus the
finite `t = 8` (`n = 16`, `y ≤ 37,812,042`, `12 ∣ y` on our slice)
sieve remain. A single fixed profile `(L,a,b) = (4.5,1.8,3.8)`
already suffices for `n ≥ 18` at `y > 2000` (margin ≈ 1.03,
C₀ ≈ 7.3, `y ≲ 1200`); the 8 optimized profiles are only needed
for the sharp n=16 cutoff.

## 1. What Pham actually uses

Cover R (Hotta): `T = U^6`, `F(U) = Y·f(T) − X₁·g₀(T)`,
`f(T) = 4(T−1)`, `g₀(T) = T²`, `f − g₀ = −(T−2)²`, degree 12,
ramification `(1⁶·6, 2⁶, 12)` over `(0,1,∞)` for `y_cov = X₁/Y`:
six simple points over `T = 1` measuring `X₁`, six index-2 points
over `T = 2` (2-full free fibre), one index-6 point over `T = ∞`,
one index-12 point over `T = 0`.

H2 instantiation: `X₁ = 4y^n`, `Y = 3y+1` (= adapter `N`),
`X₁ − Y = (y−1)(2x+1)² = D·X²`, pairwise coprime, `n = 2t` even.
`T±` are the two roots of `X₁T² − 4YT + 4Y = 0`
(sum = product = `4Y/X₁`); at `p ∣ y` one branch has `T ≈ 1` with
`v_p(T−1) = n·v_p(y)` (+2 at p=2 from the factor 4), the other is
large (`v_p(T) = −n·v_p(y)`); archimedean both are small
(`|T|² ≈ 4Y/X₁`).

Profile: `a(u) = 1` on `[1,a) ∪ [b,L)`, `2` on `[a,b)`;
`R* = ∫₁^L a(u)du/u² = (1−1/L) + (1/a−1/b)`,
`λ = (1/a−1/b)/R*` (e.g. `(4.5,1.8,3.8)`: `R* = 61/57`,
`λ = 50/183 ≈ 0.2732`). Fiber-master inequality (Pham eq.
fiber-master), summing Thm 3.3 over all 12 roots `U`:

```
Σ_p ( Σ_U (G_v(U) + δ_v(U)) − w_v h(α_v) ) log p
  ≤ log max(|X₁|,|Y|) + ε_∞ + 12(¼log 3 + Φ(L,a,b))
```

with six-point gain rate `s(q₀) = 3(g₀*(q₀)+g₁*(q₀))`,
`s(∞) ≈ 1.3196` at the universal profile, defect costs
`λ·D_E(k)`, `D_E(k) = Σ_{e∈E}(e−k)₊`, total defect coefficient
`17λ ≈ 4.645` per `log y`, wild bounds `β₂(n), β₃(n)` (contact
`m₂−3` at p=2; contact `m₃−3/2`, content 3/2, and the unavoidable
`−½` floor ×6 roots `= 3λ log 3` at p=3 when `3 ∣ y`), giving

```
((s(n)−1)n − 17λ) log y < 12(¼log 3 + Φ) + β₂ + β₃
    + 11λ log(3+1/y_min) + ε_∞⁽ᴿ⁾.
```

## 2. Search of the sparse clone (module counts)

Clone: `lean/` sparse checkout only, HEAD `d8a83e95…`.
212,303 `.lean` files on disk; NumberTheory 43,467 of them.
Beal subtree: 655 files (626 under `Beal/**` + 29 top-level).
Relevant subtrees: Cyclic 32, SpectralBound 17 (+ `Spectral.lean`,
`Spectral/Basic.lean`), Jets 25, JetBounds 34, Profile 30,
Cone 28, Sensor 36, Calibration 44, Bose 25, Gauss 31, Degree 20,
WindowPrice 22, NeutralSubstitution 16, PrimeEstimate 9.
Our built hg closure: 798 modules (STATUS.md, commit `d60c4e4`).

Filename grep over `lean/OAI/NumberTheory/**` (43,467 files):

| pattern | hits | where |
|---|---|---|
| spectral | 94 | Beal 19; rest Transcendence 16, ArithmeticGroups 12, Ostmann 9, ERH 8, DirichletL 7, … (eigen/sieve senses) |
| flag | 412 | Transcendence 291, Ostmann 112, Jacobsthal 8, **Beal 1** (`JetBounds/FlagOverlap.lean`) |
| shape | 31 | Beal 3: `Cyclic/Shape.lean`, `Profile/Shape.lean`, `Width/Shape.lean` |
| height | 474 | Transcendence 153, CubicMoment 144, Vojta 44, Ostmann 35, ABC 10, Beal 3 |

Content grep `variable.order|rational.flag|absolute spectral|
spectral height|theorem 3.3` over Beal/ABC/Vojta/EffectiveVojta/
Catalan + `lean/docs`: **only hit** is `lean/docs/385.md` listing
the manuscript. `structure Flag` over all NumberTheory: only
`Beal/Spectral.lean:23` (others are Transcendence
filtration/Hodge flags). `SpectralInequality` does not occur in
ABC/Vojta/EffectiveVojta/Catalan at all.

Decisive scope note, `lean/docs/385.md` (family 385 = Beal +
EMW + tensor geometry + absolute spectral height):

> "The Lean proof of Beal's conjecture differs from the proof in
> the first paper, and **the formalization does not cover the
> main results of the other three papers**."

So Thm 3.3 (and Thm 10.2 algebraic flags) are manuscript-only.
Note the Beal *paper* itself uses degree-6 and degree-12 covers
with Thm 3.3 as input; the Lean Beal proof replaces that input
with the single-band `SpectralInequality` below. There is no
hidden general instance to instantiate.

## 3. Closest upstream objects (exact restrictions)

**(a) `OAI.NumberTheory.Beal.Spectral`** (`Spectral.lean`, 133
lines; proof `SpectralBound/Inequality.lean:21`,
`Spectral.inequality : SpectralInequality`, already in our built
closure):

```lean
structure Flag where
  mat : Matrix (Fin 2) (Fin 2) ℤ   -- rational flag, det = 1
  w c d : ℝ                        -- weight, contact, derivative
structure Input (K) [Field K] [NumberField K] where
  band : Band                      -- ONE interval [lo,hi)
  x : Fin 2 → 𝓞 K
  flag : FinPlace K → Flag         -- one flag per place, all frequencies
  fits : ∀ v, (flag v).Fits v x   -- JBound slope (c/log p) (d/log p)
  stable : Stable band flag        -- balance: no line > half weight
  m : ℕ; L : Matrix (Fin m ⊕ Fin 2) (Fin 2) (𝓞 K); slot : Gal(K/ℚ) → …
def Input.Bound : Prop :=
  ∑ᶠ v, weight * (psi band + 2*width*δ v − w * S v)
    ≤ width * (j + 2*len + 4*theta band)
def SpectralInequality : Prop :=
  ∀ {K} [Field K] [NumberField K] [IsGalois ℚ K] [IsTotallyComplex K]
    (s : Input K), s.Bound
```

`Flag.psi band = ∫_{u∈band} min(w, 2c/u − w, d/u) d(log u)`.
Missing vs Thm 3.3: step order `a(u)`, flag/point varying per
frequency interval, `R*/λ/Φ` (`C_P, D_P, C₀` quadratic forms),
algebraic (non-rational) flags, non-Galois / not-totally-complex
fields, explicit `h(α_v)` target-height adjustment (here folded
into `S v` fee / `penalty`).

**(b) Cyclic package** (32 modules): `Shape` is only
`square | hex` (`n = 2|3`, `e = 0|1`); `Shape.Local`
inactive/active/light with
`score q σ c d = 2(exp(−σ/2)√q√(d(2c−d)) − c)/(q−1)`;
`Global Local` (single frequency `q > 1`, arch
`log(‖σa‖^{2/n} + ‖σb‖^{2/n}) ≤ A`, `9 + primeSum cap ≤ A`,
conclusion `primeSum g ≤ A + delta + max 0 (log(n·|R|/2) +
budget q)`); `global_of_spectral`, `localBridge` proved.
Hex targets are the six μ₆ directions — **the same targets R
needs; no new Shape constructor is required.** What is missing
is profile-dependence of `score`, `vd/vf/depth` (λ-scaled
defects) and of the overhead (`budget q` → `Φ`-form).

**(c) Fiber** (`FiberLocal/FiberGlobal/FiberNumbers`, 490 lines):
`Fiber = three | four | six`, `d = k·n = 3|4|6`, `q = 15/8|21/8|31/8`,
`Valid M j` numeric criterion, `Input/Pays` local data,
`Fiber.bound : G ≤ A + expense count`. No twelve. A putative
`twelve` would need `k = 4` hex (`z⁴ = X/Y`, `z³ = t`: measured
`z` near μ₆ gives `X/Y` near `ω²`, not 1, so `Input`'s
`v_p(X−Y)` gain mechanism does not apply) or `k = 6` (`d = 18`,
the Beal Map D regime). R is a quadratic twist of the hex fiber,
not a Fiber instance. `Cyclic/DegreeTwelve{,Bound,Estimate,Local}`
(636 lines) is the Beal primitive-sum bound
(`Full 3 T → Full 4 N → Full 4 Q → …`), unrelated to cover R
despite the name. Same warning for `Profile/Shape` (graded
functor for probes), `Width/Shape` (leaf/matrix data),
`JetBounds/FlagOverlap` (probe overlap for the SpectralBound
proof): internal machinery, no user-facing profile API.

**(d) Bridge seam** (the reusable part):
`Bridge.stable_le` — general `band`, general flags `F`,
`Framed s y L` row, `Stable band F`, fits everywhere ⇒
`wsum (psi band − w·penalty) ≤ width·(ht s y + log L + 2len +
4θ)`; and `Bridge.Admissible.bound` — single `freq q = [1/q,1)`
version with stability *derived* from `ht ≤ H`, `H ≥ 8` and
`Credible` bounds (`bound_w`, `bound_g`), conclusion
`G ≤ H + max 0 (log L + budget q)`. `cyclic_framed` supplies
`Framed` for `row w z`, `z^n ∈ Rset`, `L ≤ n|Rset|/2`, provided
`inverseStable`. All in the built closure; several lemmas are
`private` (copy/fork if needed, they are short).

**(e) Jets** (25 modules): `JBound/JExact`, `mul_loss/div_loss/
of_pow`, casts (`JExact.natCast : JExact n (v_p n) (v_p n − 1)`),
peel. Directly reusable for T/U local jets, as in the adapter.

## 4. Why existing Global/Fiber cannot just take R

Try `Global` hex with family `ι = {T₊, T₋}` ratios, `Rset =
{T±, T±⁻¹}` (card 4, inverse-stable), `z = U²`, `z³ = T`.
At `p ∣ y`: near-1 branch active with `c ≈ n·v_p(y)`, fixed-band
score slope `2(√q·e^{−σ/2} − 1)/(q−1) = 0.7364` at q=7/4
(σ = log(4/3)/4), so `d₊ ≈ 0.7364·n·v_p(y)`; large branch is
inactive with `d₋ ≲ 0`. But `Global` averages:
`card ι · g p ≤ Σ (d_i + padMin_i)`, and any scaling of
`(a₋,b₋)` that fixes `padMin₋ = (2/3)min(v_p a₋, v_p b₋) ≪ 0`
inflates the archimedean `A` (product formula); balanced optimum
is the adapter's `A ≈ (2/3)t log y`, `g_p ≈ 0.7364·t·v_p(y)`,
margin ratio `0.7364/(2/3) ≈ 1.104`. Pham's ratio is
`s(n) ≈ 1.31`: per-branch active slope needed ≈ `2s/3 ≈ 0.87`
per unit `c`, vs 0.7364 fixed-band. The gap is exactly the
order-2 interval. No choice of `q` closes it (score slope is
maximized near q ≈ 7/4–2 at ≈ 0.74; cf. adapter `slopeLB`).
Fiber has the same averaging built in (`card ι · g p ≤ Σ u_i`,
arch `A` per family member). Hence: new global inequality
instance required, not a new adapter trick.

## 5. Routes

### A. Multi-band simulation of the profile (recommended spike)

Apply `Spectral.inequality` 3–4 times via `Bridge.stable_le`
(or a generalized `Admissible.bound`), once per profile interval
(order-2 interval counted with multiplicity / rescaled flags),
same framed row `y = hex.row w (U²)`, same μ₆ target flags with
per-band `(w,c,d)`, Null/defect flags at `p ∣ Y`, `p ∣ D`,
`p ∣ X`. Sum the bounds: LHS should become the profile gain
integral, RHS `R*·ht + const(Φ, log L, θ, len)`.

Open math points (must be settled on paper/numerically first):
(i) dictionary Lean band `[lo,hi)` + `psi` integral ↔ Pham
`u`-intervals and order: is order-2 = two copies, or
`(w,c,d) ↦ (2w,2c,2d)`, or band rescaling? Each gives different
`psi` and different stability weight; (ii) per-band `Stable`
vs Thm 3.3's global balance — with flags proportional across
bands and μ₆-symmetric weights this should hold, but the Lean
proof must go through `stable_of_large`-style weight bounds or
an explicit line-weight estimate, per band; (iii) constants:
each application pays `width·(log L + 2len + 4θ)`; summed
constants must stay ≲ 12–16 to beat t ≤ 22 usefully on
`y > 2000` (margin(n)·log y, log y > 7.6: n=20 margin 1.62
needs C₀ < 12.3 to exclude t=10; C₀ < 16.9 excludes t=11;
Pham C₀ ≈ 7.3–7.5). Lossy constants are acceptable; wrong slope
is not.

Estimate: dictionary + numeric verification (Python, mirroring
Pham's 55-digit script values `λ, Φ, s`) — small; Lean
generalization of `Admissible` to profiles + stability —
400–800 lines; R local flags/jets + assembly — 600–1000 lines
(reusing adapter prime-sum splitting). Risk: medium-high until
the dictionary numeric check passes; that check is the go/no-go.

### B. ProfileGlobal at Qbar level (cleaner interface, more surgery)

Define `LocalProfile`/`GlobalProfile` mirroring `Shape.Local`/
`Global` with profile parameters, `scoreProfile`, λ-scaled
`vd/vf`, `Φ`-overhead; prove `globalProfile_of_spectral` by
forking Bridge (`choose_flags`, `single_bound`, `combine`,
`field_bound` ≈ 240+227 lines, mostly `private`) to sum over
bands, and `LocalEstimate` (106 lines) to a profile local bridge.
Adapter then changes only gain classes/constants. Estimate
1000–1800 lines new Lean, but the resulting interface is the
one future covers (C₆ variable-order, P/Q/Z maps) would reuse.
Do B only if A's dictionary works and we want the reusable form;
A is B with the packaging skipped.

### C. Direct `Spectral.Input` in splitting field K

Construct `K ⊃ ℚ(U,w)`, flags per `FinPlace K`, weighted place
sums, `ht` computation. Heaviest plumbing (places above p,
local degrees, `Weighted.Total`), no interface reuse. Not
recommended; Bridge already abstracts this.

### D. Conditional labelled-hypothesis adapter (milestone only)

State fiber-master as an `AdapterInputs`-style hypothesis
structure (profile constants as data), prove
`t ≤ 8 ∨ (t = 8 ∧ y ≤ 37,812,042)`-type bound conditional on it,
reusing adapter §13–15 prime-sum infrastructure. ~600–1000
lines, low risk, **does not close anything** — but it pins the
exact statement A/B must prove and de-risks the R-side local
arithmetic (coprimality, β₂/β₃, defect classes) independently.
Worth doing first if a wave is allocated, clearly labelled
conditional per branch discipline.

### E. Formalize Thm 3.3 generally — no

Extending `SpectralBound` (17 modules atop Cone/Sensor/
Calibration/Bose/Gauss/Profile/JetBounds/…; 798-module closure)
to step profiles is a research-scale formalization. The
simulation in A exists precisely to avoid it.

## 6. What must be defined/proved for R (any route)

- **Shape**: unchanged `Shape.hex` (μ₆ targets, `delta = ½log 3`,
  short/long `weightLog`). New: `Profile` data `(L,a,b)`,
  `Rstar`, `lam`, `Phi` (or band list + flag scalings in route A),
  `scoreProfile` with slope/`s(q₀)` lower bounds at the chosen
  profile(s) — numeric lemmas in adapter style (`slopeLB` etc.),
  single profile `(4.5,1.8,3.8)` first.
- **Local predicate**: active (short, `JBound (T−1) m (m−1)`,
  `m = n·v_p(y)` resp. `+2` at p=2), inactive (λ-defect form),
  light; wild corrections at p=2,3 reproducing `β₂, β₃`
  including the `3λ log 3` floor. Jets: differentiate
  `X₁T² − 4YT + 4Y = 0`, denominator `2X₁T − 4Y = ±√disc`,
  `disc = 16Y(Y−X₁)`; `JExact.natCast` for `X₁,Y,D,X`;
  `of_pow` for `U⁶ = T` with loss `v_p(6)` if working with U
  directly; `T−2` jet at `p ∣ X₁−Y` (`(T−2)² = (X₁−Y)/Y`-type
  identity) for the 2-full fibre defect: with
  `k = v_p(X₁−Y) = v_p(DX²)`, defect `λ·D_{E₁}(k) = 6λ(2−k)₊`,
  so `p ∣ D` costs `≤ 6λ·v_p(D)` and `p ∣ X` alone is free.
  Defect at `p ∣ Y`: `11λ` per unit `v_p(Y)` (index-12 point).
- **Global instance**: family `ι = Bool` (T± branches) or single
  framed row `row w (U²)`; `Rset = {T±, T±⁻¹}`, card 4,
  inverse-stable (σ swaps T± or inverts — needs the quadratic
  Galois action, analogous to adapter envelope §7);
  archimedean `ht`/A bound from `|T|² ≤ 8/y_cov`-type estimate
  (Pham ε_∞⁽ᴿ⁾); finite support inside primes dividing `2yDNX`
  (adapter `gain_finite` pattern); prime-sum assembly with
  defect classes `p∣y / p∣N / p∣D / p=2 / p=3 / other`
  (adapter §§13–15 splitting and disjointness lemmas reuse
  almost verbatim; `N = Y`, `D`, `X` already defined).
- **Numerics**: `s(n)` lower bound uniform for even `n ≥ 18`
  (monotonicity in q₀ = n), `Φ ≤ −0.2634`, `λ = 50/183`,
  β₂/β₃ bounds, final margin arithmetic. Rounded rational
  constants in adapter style; no 55-digit anything needed at
  `y > 2000` slack.

## 7. Estimate summary

| route | new Lean (est.) | risk | closes? |
|---|---|---|---|
| A multi-band simulation | 1000–1800 lines | med-high (dictionary) | yes if constants hold |
| B ProfileGlobal fork | 1400–2400 lines | med-high | yes, reusable |
| C direct Input/K | 2000+ lines | high | yes |
| D conditional adapter | 600–1000 lines | low | **no** (labelled hyp.) |
| E general Thm 3.3 | ≫ 798-module scale | — | no (infeasible) |

Recommended sequence: (1) numeric dictionary spike for A
(Python only, compare summed single-band gain/constants against
Pham `s, λ, Φ` at `(4.5,1.8,3.8)`; kill criterion: slope
< 0.85/branch or C₀ > 17); (2) D as labelled-hypothesis adapter
to pin the target statement and R local arithmetic;
(3) A/B proof of the profile global bound, serialized Lean
checks per branch rules; (4) t=8 finite sieve is a separate
problem (3.15M candidates at `12 ∣ y`, QR sieve à la Pham C
script — not part of this formalization).

## 8. Caveats

- Pham 2612.03209v1 and Hotta 2612.02415v1 are unrefereed
  Hexagon preprints; Thm 3.3 itself is from the unrefereed
  OpenAI manuscript, whose text is **not in the sparse clone**
  (preprints excluded) — §1 constants are as quoted/used by
  Pham, not independently verified against OAI26-SH.
- The simulation route A, if it works, proves a *different*
  (possibly weaker) inequality than Thm 3.3 from the proved
  single-band input; that is a feature (unconditional modulo
  the built closure) but constants must be re-derived, not
  imported from Pham.
- Nothing here touches `t ∈ {6,7}` (n=12,14; Pham margin
  negative at n=14 by −0.098 on best profile) or the t=8 sieve.
