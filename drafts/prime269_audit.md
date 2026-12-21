# Prime 269 audit — C13 omitted model-bad prime

Date: 2026-12-19 (H2 swarm8 7/10). Disjoint scope: this file
only. No Lean, no git, no heavy CAS; nothing committed/pushed/
submitted. Light exact integer arithmetic only (disc/index
factorisation, `f(14)` valuations, kernel-basis supports and one
residue evaluation from `drafts/c13_selmer_export.json`).

## Verdict

**Justified for the computed C13 kernel, modulo labelled theory
fields — but not by the index/disc rules alone, and the naive
justifications are both false.**

- "269 is unramified in K, so it can be omitted from S" is
  **false**: 269 is a genuine bad prime of the model/curve, and
  the local image `Im δ_269` is *not* the unramified subgroup
  that the S-unit ambient imposes (§2, explicit `β₀ = 14 − θ`).
- "269 | disc(f), so the computed kernel must shrink" is also
  **false**: both exported kernel basis elements provably satisfy
  the 269 local condition (§3, exact arithmetic).
- "Kernel passes at 269, so Selmer is complete" is **false
  without one more ingredient**: a priori a true Selmer element
  could have odd valuation at the twin prime above 269 and lie
  outside the S-unit ambient entirely. Closing that gap needs
  either the Poitou–Tate/Greenberg–Wiles dimension-invariance
  field (§4) or the pre-registered enlarged-S run. Until the main
  agent accepts one of those, keep the `[269]` label on C13
  claims; this audit discharges the *mathematical* obligation
  modulo the fields named in §5, it does not by itself make the
  export importable.

## 1. Index/disc/S facts (exact)

C13: `X² = f(y)`, `f = 1 + 4y + … + 4y²⁵`, `K = Q[z]/(g)`,
`g = z²⁵ + 4(z²⁴ + … + 1)`, `θ = 1/z` a root of `f`, genus 12
(`drafts/wall1_c13_selmer_pipeline.md` §0). Export
(`drafts/c13_selmer_export.json`):

    S_fin   = [2, 3, 538073, 1167482317, 3456875449, 140841385373621]
    modelBadPrimes        = S_fin ∪ {269}
    omittedModelBadPrimes = [269]
    index   = 1101824 = 2¹² · 269
    disc(K) = 2²⁴ · 538073 · 1167482317 · 3456875449 · 140841385373621
    disc(f) = disc(g) = index² · disc(K)
            = 2⁴⁸ · 269² · 538073 · 1167482317 · 3456875449
              · 140841385373621

So `v₂₆₉(disc g) = 2 = 2·v₂₆₉(index) + v₂₆₉(disc K) = 2·1 + 0`:
269 is an **index prime, unramified in K** (every `P | 269` has
`e_P = 1`), yet **269 | disc(f)**, i.e. model-bad. `S_fin`
contains every ramified prime `{2, 538073, 1167482317,
3456875449, 140841385373621}` plus the unramified anchor 3; 269
is the only model-bad prime given no local rows. Consequences of
the omission, exactly:

1. **Ambient.** `α ∈ U_S` (S-unit ambient, dim 45) forces
   `v_P(α) = 0` for all `P | 269`: the ambient imposes the
   *unramified* condition at 269, whatever `Im δ_269` is.
2. **Rows.** No norm row `v₂₆₉` and no Cassels-pairing rows at
   269 in the 45×45 matrix `M` (rank 43, kerDim 2, isoUsed 0).
3. **Completeness risk.** Standard descent takes `S ⊇ {bad
   primes}` precisely so that `Sel ⊆ K(S,2)`. With 269 omitted,
   that containment is not automatic (§4).

## 2. The 269 local condition is genuinely different from unramified

Let `c = #{P | 269}` (unknown on record; not needed below),
`K₂₆₉ = ∏_{P|269} K_P`, and

    U₂₆₉ = {α ∈ K₂₆₉*/sq : v_P(α) even ∀P|269, Nα ∈ Q₂₆₉*²}
    Im₂₆₉ = Im(δ₂₆₉ : J(Q₂₆₉)/2J(Q₂₆₉) → ker(N₂₆₉))

Dimensions (odd prime, `e_P = 1`): `dim ker N₂₆₉ = 2c − 2`
(norm surjective: total degree 25 odd forces some `f_P` odd);
`dim U₂₆₉ = c − 1` (one residue square class per component,
one independent norm equation, surjective via the odd-`f_P`
component); `dim Im₂₆₉ = c − 1` (maximal isotropic in
`ker N₂₆₉` under the Cassels pairing — theory field B2a, as at
every odd place in the pipeline). `U₂₆₉` is isotropic (tame
Hilbert symbol of two units at an odd prime is 1 in each
component). So `U₂₆₉ = Im₂₆₉` iff `Im₂₆₉ ⊆ U₂₆₉`. It is not:

**Witness `β₀ = 14 − θ ∈ Im₂₆₉ ∖ U₂₆₉`.**

- `f(14)` has `v₂₆₉ = 2` with unit part `≡ 233 mod 269`, and
  `233` is a quadratic residue mod 269 (Legendre symbol `+1`,
  exact check). Hence `f(14)` is a square in `Q₂₆₉` (Hensel,
  odd prime), `(14, X)`, `X² = f(14)`, is a `Q₂₆₉`-point, and
  `β₀ = δ₂₆₉([(14,X) − ∞]) ∈ Im₂₆₉` (repo sign convention
  `y₀ − θ`; the opposite sign differs by `−1`, a unit, and
  changes nothing below).
- Newton polygon of `f(14 + t)`: Taylor coefficients
  `c₀, c₁, c₂` have `v₂₆₉ = 2, 1, 0` (units `233, 136, 199`
  mod 269), `c_k` a unit for `k ≥ 2`. Lower hull has segment
  `(0,2)–(2,0)`, slope `−1`, residual polynomial
  `199u² + 136u + 233` with discriminant `77 mod 269`, a
  **non-residue**. Hence exactly two roots `θ₁, θ₂` of `f` in
  the algebraic closure satisfy `v₂₆₉(θᵢ − 14) = 1`, conjugate
  over the unramified quadratic extension: they define a prime
  `P_twin | 269` in `K` with `f = 2`, `e = 1`, residue field
  `F₂₆₉²`, `θ ≡ 14 (mod P_twin)`, `v_{P_twin}(β₀) = 1` — odd,
  so `β₀ ∉ U₂₆₉`. (Geometrically: a twin cluster; the curve
  has semistable toric reduction at 269 despite `K/Q` being
  unramified there. `f mod 269` has the double root `y = 14`;
  `g mod 269` factor type `[(1,2),(23,1)]` is *not* the
  splitting type, since `269 | index` kills Dedekind.)
- At every other `P | 269`, `v_P(β₀) = 0`: `β₀` is integral
  (`θ` a root of monic `f`), and
  `Σ_P f_P·v_P(β₀) = v₂₆₉(Nβ₀) = v₂₆₉(f(14)/4) = 2`, already
  exhausted by `f_{P_twin}·v_{P_twin}(β₀) = 2·1`.

Therefore `Im₂₆₉ ∩ U₂₆₉` has codimension 1 in each of
`Im₂₆₉, U₂₆₉`, and for `α ∈ U₂₆₉ ∩ ker N₂₆₉`:

    α ∈ Im₂₆₉  ⟺  ⟨α, β₀⟩₂₆₉ = 1        (★)

because `α ⊥ U₂₆₉ ⊇ Im₂₆₉ ∩ U₂₆₉` (isotropy), `β₀` spans
the remaining quotient direction, and `Im₂₆₉` is its own
orthogonal complement (B2a). The omitted local condition is
exactly **one** F₂ functional on the ambient, the tame-symbol
pairing with `β₀`. By the tame formula and the valuation
vector of `β₀`, for `α` a unit at 269:

    ⟨α, β₀⟩₂₆₉ = Legendre( Norm_{F₂₆₉²/F₂₆₉}(α mod P_twin) ).

## 3. The computed kernel passes the 269 condition (exact)

Exported kernel basis of `M` (supports in ambient coordinates
`a₀…a₄₄`, `a₀ = −1`, `a₁…a₁₂` fundamental units):

    α₀ = a₀·a₂          (support {0,2})
    α₁ = a₆·a₁₀·a₁₁    (support {6,10,11})
    d₀ = α₀·α₁          (d0Coords [1,1], support {0,2,6,10,11})

Both `αᵢ ∈ U_S ∩ ker N` (norm rows are in `M`), hence
`αᵢ ∈ U₂₆₉ ∩ ker N₂₆₉`; by (★) it suffices to check the
pairing with `β₀` on each.

- **`α₀`:** `a₂ = 3 + z + 3z⁵ + z⁶ + 3z¹⁰ + z¹¹ + 3z¹⁵ + z¹⁶
  + 3z²⁰ + z²¹ ∈ Z[z]` (all exported denominators 1), so
  `α₀ = −a₂ ∈ Z[z]`. Mod `P_twin`, `z = 1/θ ≡ 1/14`, an element
  of the prime field `F₂₆₉ ⊂ F₂₆₉²`; hence
  `α₀ mod P_twin = −a₂(1/14) ≡ 177 mod 269 ∈ F₂₆₉*`
  (nonzero, as `α₀` is a unit at 269). Its norm from `F₂₆₉²`
  is `177²`, a square, so `⟨α₀, β₀⟩₂₆₉ = 1`. Note this uses
  integrality of `α₀` in the *power basis* — the index-prime
  phenomenon is exactly that a general `O_K` element need not
  reduce into `F₂₆₉`; `α₁`'s generators have denominator 269
  and this shortcut is unavailable for it.
- **`α₁`:** `d₀ = δ(D₀)` for the global point `D₀`, so
  `d₀ ∈ Im₂₆₉`; also `β₀ ∈ Im₂₆₉`, and `Im₂₆₉` is isotropic
  (B2a), so `⟨d₀, β₀⟩₂₆₉ = 1`. Since `d₀ = α₀α₁` mod squares,
  `⟨α₁, β₀⟩₂₆₉ = ⟨d₀, β₀⟩₂₆₉ / ⟨α₀, β₀⟩₂₆₉ = 1`.

Hence `α₀, α₁ ∈ Im₂₆₉`: **no local row at 269 can shrink the
computed kernel**, and since the kernel basis representatives
(as classes in `K*/K*²`) are unchanged, the Stoll σ matrix at
`p = 2` (27×2, cond1) and the cond2 `q` computation built on
it are unaffected by the omission. Places outside
`S_fin ∪ {269}`: `269 ∤ disc(f)` there and `αᵢ` unramified, so
the local condition is automatic by the unramified criterion
(Bruin–Stoll Lemma 4.3 / B2a); places in `S_fin` are imposed by
the rows of `M` (beta spans `12/8/5/5/3/5 = dim Im_v`, B2a);
`∞` is the sign norm row. So `ker M ⊆ Sel⁽²⁾(J/Q)` as classes,
given the ambient identification in §5.

## 4. The remaining gap: no extra Selmer element outside `U_S`

§3 shows the computed kernel is not too big. It does not show
it is not too small: an element of true Selmer could have
`α₂₆₉ ∈ Im₂₆₉ ∖ U₂₆₉` (odd `v_{P_twin}`, like `β₀` itself)
and then lie outside `K(S,2)`, invisible to the 45-column
ambient. Two ways to close this, either suffices:

**(a) Theory field (Poitou–Tate / Greenberg–Wiles).** Compare
two Selmer structures on `J[2]` identical at every place except
269, where one uses `U₂₆₉` and the other `Im₂₆₉`. Both are
maximal isotropic of the same dimension `c − 1` in
`H¹(Q₂₆₉, J[2]) ≅ ker N₂₆₉`, and each is its own orthogonal
complement. Greenberg–Wiles dimension formula then gives the
two Selmer groups the same dimension (the local term
`dim L₂₆₉ − dim H⁰(Q₂₆₉, J[2])` is identical for both
choices; all other local terms are literally identical). The
`U₂₆₉`-Selmer group is `ker M` (dim 2, §3 ambient caveat) and
§3 proves it is contained in the `Im₂₆₉`-Selmer group, i.e. in
true Selmer. Equal finite dimensions + inclusion ⇒ equality:
enlarging `S` by 269 changes neither kerDim nor the kernel
representatives, hence not σ or cond2.

**(b) Finite check (enlarged-S run).** The pre-registered
variant (`drafts/wall1_c13_selmer_pipeline.md` §1.1,
`drafts/c13_export_fast_plan.md` §5): `c = #{P|269}` from
`idealprimedec(nf,269)` (splitting not derivable mod 269),
ambient `45 + c`, norm rows 8, local rows at 269 `c − 1`,
square `(45+c)²` matrix, expected kerDim still 2 with same
`d₀`. This is a CAS slot for the main agent, not run here.

Route (a) is a new labelled theory field (call it PT-269) —
Poitou–Tate is already invoked in the repo for row
dependencies, but the dimension-invariance statement is not on
record as a field. Route (b) is finite and self-contained but
costs a serialized CAS slot. **Until the main agent adopts (a)
as a labelled field or runs (b), `[269]` stays on every C13
claim** (`drafts/branchB_cond2_summary.md` §4 wording stands).

## 5. Dependencies and exact claim discipline

The 269-specific arithmetic (§§1–3: disc/index, `f(14)`,
Newton polygon, `α₀` residue, supports) is exact and
GRH-free, given the exported kernel basis. The conclusion
"ker M = Selmer, σ/cond2 unaffected" additionally inherits:

- **GRH**: ambient completeness `U_S = K(S,2)`, i.e.
  `Cl_S(K)[2] = 0` via `bnfinit` (both `bnfcertify` attempts
  EXIT:124 @3600s). If the ambient basis is incomplete, the
  kernel basis could grow and §3 must be rechecked on the new
  basis elements — the `β₀` functional (★) is the exact test
  to apply. `isoUsed = 0`, so no iso-row caveat at C13.
- **B2a**: Cassels-pairing characterisation of `Im_v` as
  maximal isotropic, beta-span `= Im_v` at `v ∈ S_fin`,
  unramified criterion outside `S_fin ∪ {269}`.
- **PT-269 or enlarged-S** (§4) for completeness at 269.

Allowed: "C13 omitted prime 269 audited: local condition at
269 is one explicit functional (pairing with `14 − θ`), both
kernel basis elements pass it exactly; kernel/σ/cond2
unaffected modulo GRH + B2a + PT-269 (or enlarged-S run)."
Forbidden: "269 omission justified because unramified";
"269 irrelevant / not bad"; dropping `[269]` or `GRH=1` from
C13 claims before §4 route (a)/(b) is adopted; quoting this
audit as a verifier PASS (no computation was run).

## Friction footer

- Trouble: three different notions — ramified in `K`
  (`269 ∤ disc K`), bad for the model (`269 | disc f`), and
  index prime (`269 | [O_K : Z[z]]`) — coincide at every other
  C13 prime, so each one-line rule ("unramified ⇒ omit",
  "disc ⇒ include or kernel shrinks", "kernel passes ⇒ done")
  is wrong here in a different direction; the export schema's
  single `omittedModelBadPrimes` field cannot distinguish
  "local rows redundant on computed kernel" from "ambient
  complete at omitted prime", which are the two halves of the
  discharge (§3 vs §4).
- Rule: an omitted-prime audit must state both halves
  separately — (i) the explicit extra functional(s) at the
  omitted prime evaluated on the exported kernel basis, and
  (ii) the completeness argument (PT dimension invariance or
  enlarged-S kerDim agreement) — plus which theory/GRH fields
  each half inherits; `omittedModelBadPrimes` may be cleared
  only when both halves are on record.
- Expected effect: C13's `[269]` debt becomes a checkable
  two-line obligation instead of a standing warning, and future
  index primes (Branch A t where index has odd factors) get
  the `β₀`-functional test at export time rather than a
  post-hoc audit swarm slot.
