# Alternative descent avoiding `ker ψ`/GRH for C₁₃/C₁₉ — ranked routes

Date: 2026-12-19. No Lean run. Sources: branch `STATUS.md` (tail/correction
wave), `drafts/h2_remaining_inputs_audit.md`, `dead_end.md`; main-workspace
`drafts/h2_vann_mod2.md`, `drafts/h2_c13_c19_dim_bounds.md`,
`drafts/h2_branchB_rank.md`, `drafts/h2_c{13,19}_selmer.md`.
Leaf R1.H2.R1.H2 remains OPEN; nothing here discharges anything.
Odd-`p` Mordell–Weil sieve is dead-ended (`dead_end.md`) and is not retried.

## 0. Verdict

**Explicit independent points + fake Selmer do not, by themselves, give
`rank < g` or a full annihilator unconditionally. The inequalities point the
wrong way** (§2). Every classical alternative that needs a rank bound
(quadratic Chabauty, Chabauty over number fields, MW sieve with finite-index
subgroup, Selmer variety) therefore inherits the same GRH/`ker ψ` input,
usually in a stronger form (finite index = exact rank). Bilu–Hanrot–Tzanakis
and modular/Frey methods do not apply to this fixed-exponent hyperelliptic
equation in any feasible form.

**One genuinely different route is GO as a computation, but only partial:**
a Poitou–Tate *detector* search (§3.1). Instead of bounding `ker ψ`, prove
directly that the local vector `e₀ ∈ Φ(Sel⁽²⁾)` does not occur, by
exhibiting an explicit global `β ∈ K*` whose Hilbert symbols against any
Selmer class are forced to be `+1` at every place except `2`, where it
pairs to `-1` with the prescribed local class `Φ⁻¹(e₀)`. Reciprocity then
excludes `e₀ ∈ Φ(Sel⁽²⁾)` unconditionally — no class-group completeness,
no `bnfcertify`, no rank bound. **But this alone does not produce a
good-pattern annihilator**: it gives `c ∈ Φ(Sel)^⊥` with `c₀ = 1`, whereas
the annihilator lattice `W` satisfies only `W ⊆ Φ(J(ℚ)/2)^⊥`, and
`W = Φ(J(ℚ)/2)^⊥` iff `Φ` is injective on the MW image
(`J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)`), which no level-2 detector proves (§3.1,
counterexample shape: extra generator with Coleman log `4e₀`). Detector +
Φ-injectivity on MW would remove the GRH label; detector alone removes
one of its two components. No route below is decisive by itself.

| # | Route | Verdict |
|---|---|---|
| 1 | Detector `β` (dual fake Selmer / Poitou–Tate, enlarged `T`-unit relation search) for `e₀ ∉ Φ(Sel)` | **GO partial** — unconditional certificate for that statement; needs Φ-injectivity on MW companion to give annihilator |
| 2 | Weakened disk pattern: branch-B `y ≡ 20 (mod 36)` ⇒ `v₂(y) ≥ 2`, so `c₀` odd alone suffices (drop `c₁` even) | **GO** — halves detector targets; elementary Newton/tail lemma |
| 3 | More MW generators (`Φ_m` square test), Cassels–Tate on fake Selmer, saturation | GO as reconnaissance; **NO-GO** for GRH removal |
| 4 | `2`-part of class group / `dim ker ψ ≤ 7,10` by analytic, genus, Odlyzko, or Minkowski-enumeration bounds | **NO-GO** (bounds far too weak / enumeration infeasible); relation-lattice version = route 1 |
| 5 | Quadratic Chabauty | **NO-GO** unconditional: needs `r < g + ρ − 1`, finite-index MW, `p`-adic heights; `ρ = 1` expected ⇒ no gain over classical |
| 6 | Chabauty over number fields / twists / relative Chabauty | **NO-GO**: rank over extension `≥` rank over `ℚ`, disks grow, class group worsens |
| 7 | MW sieve with certified finite-index subgroup from `D₀,D₅(,D₇)` | **NO-GO**: certification ⇔ exact rank; subgroup likely *not* finite index (parity); odd-`p` sieve dead-ended |
| 8 | Selmer variety / nonabelian Chabauty–Kim depth `≥ 2` | **NO-GO**: same dimension condition as QC, no implementation at `g = 12,18`, bad prime `2` |
| 9 | Bilu–Hanrot–Tzanakis / primitive divisors / cyclotomic unit equation | **NO-GO** as closure (fixed exponent, variable base; unit equation in degree `24/36`) |
| 10 | Modular / Frey / level lowering; odd-`ℓ` or isogeny descent; analytic rank/BSD | **NO-GO**: no perfect power, no rational isogeny expected, conductor huge |

## 1. Setup and what is actually needed

Curves `C_t : x² + x = S(y)`, `S(y) = y + … + y^{2t−1}`, equivalently
`X² = f(y) = 1 + 4S(y)`, `X = 2x+1`, genus `g = t−1`:
`C₁₃` (`g = 12`), `C₁₉` (`g = 18`). Known affine rational points
`(x,y) = (0,0), (−1,0)` plus `∞`; integral points have `y` even, and on
branch B the assembly dispatch gives `y ≡ 20 (mod 36)`, in particular
`v₂(y) ≥ 2` (STATUS, assembly v2). Differentials
`ω_j = y^j dy/(2x+1)`, Coleman log `ℓ(D) = (∫_D ω_j)_j ∈ ℤ₂^g`,
`V_ann = {c ∈ ℚ₂^g : c·ℓ(D) = 0 ∀D ∈ J(ℚ)}`,
`W = (V_ann ∩ ℤ₂^g) mod 2 ⊆ 𝔽₂^g`.

2-descent field `K = ℚ[z]/(g)`, `deg g = 2g+1` (`25`/`37`), signature
`(1,g)`, `J(ℚ)[2] = 0`. Saturation + local audit give unconditionally
(modulo the labelled descent/local formalism) the **fake Selmer group**
`F ⊆ Sel⁽²⁾(J/ℚ)`, `dim F = 3` (`C₁₃`) / `6` (`C₁₉`), and

```
dim Sel⁽²⁾ = dim F + dim ker ψ,   ψ : Cl_K[2] → Q_loc,
dim Q_loc = 3 (C₁₃) / 6 (C₁₉),
```

with **no unconditional upper bound** on `dim ker ψ` (quotient bound is a
dead end: kernel vs codomain). GRH (`h_K = 1` from uncertified `bnfinit`)
gives `ker ψ = 0`, `dim Sel⁽²⁾ = 3/6`, `rank ≤ 3/6`. `bnfcertify` is futile
for `C₁₃` (Minkowski bound `2.27×10¹⁴`, ETA ~3000 yr; do not restart) and
not attempted/hard for `C₁₉` (deg 37, `log|disc_K| ≈ 190`,
Minkowski bound `2.12×10²⁸`).

Local pairing at `2`: `Φ : L₂ ≅ J(ℚ₂)/2J(ℚ₂) → 𝔽₂^g`,
`Φ(α) = ℓ(D_α)/2 mod 2`, an isomorphism (computed, `Φ(L₂)` rank `g`).
`W ⊆ U := Φ(Sel⁽²⁾)^⊥`, and `W = U` if `Φ|_Sel` is injective with
`dim Sel = dim F` — the GRH-conditional `W = U_F` computation
(`U_F := Φ(F)^⊥`, `dim U_F = 9/12`) producing good-pattern annihilators
`c mod 2 = [1,0,…,0,1,1]` (`C₁₃`),
`[1,0,1,1,0,1,0,…,0,1]` (`C₁₉`). If `Sel⁽²⁾ ⊋ F` then
`W ⊆ U_true ⊊ U_F` possibly strictly, and the explicit `c` may pair
nontrivially with `Φ` of an extra (`ker ψ`) class. Per the remaining-inputs
audit, the load-bearing content is exactly
`c{13,19}_integral_vanishes` + `affine_expansion` (Coleman identification +
annihilation of full `J(ℚ)`); the `(O1)` rank/Selmer fields are inert
provenance. So the GRH label lives in: *does `W` contain a good-pattern
vector?*

**Pattern reformulation (exact), and a gap in the `W = U` write-up.**
For integral points on branch B (`v₂(y) ≥ 2`, affine disks only), §3.2
below shows `c₀` odd alone is a sufficient disk pattern. Exactly:

```
∃ c ∈ W with c₀ = 1   ⟺   e₀ ∉ W^⊥,   dim W^⊥ = rank J(ℚ),
Φ(J(ℚ)/2J(ℚ)) ⊆ W^⊥,  equality iff Φ injective on MW image
                        iff J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ).
```

Note `h2_vann_mod2.md` §1 asserts `W ⊆ U := Φ(Sel⁽²⁾)^⊥` and `W = U` by
dimension; the proof given only shows `W ⊆ Φ(J(ℚ)/2)^⊥` (it tests
`c ∈ V_ann` against `D ∈ J(ℚ)`, not against Selmer classes outside the MW
image — e.g. rank `0`, `Ш[2] ≠ 0`, `g = 1` gives `W = 𝔽₂`, `U = 0`).
The GRH-conditional conclusion nevertheless repairs: under `ker ψ = 0`,
MW image `⊆ Sel⁽²⁾ = F` and `Φ` is injective on `F` (computed rank
`3/6`), so `Φ` is injective on MW image, `W = Φ(J(ℚ)/2)^⊥ ⊇ Φ(F)^⊥ = U_F`,
and the computed good `c ∈ U_F` does lie in `W`. The inclusion that
matters is `U_F ⊆ W`, not `W = U`.

Unconditionally, `e₀ ∉ Φ(F)` is known (computed good `c ∈ U_F`), but
`e₀ ∈ W^⊥` could still occur two ways: (i) an extra `ker ψ` MW/Selmer
class with `Φ(α) = e₀`; (ii) Φ-noninjectivity on MW image — an extra
generator `D ∉ 2J(ℚ)` with `ℓ(D) ∈ 4ℤ₂^g` (so `Φ(δ(D)) = 0`,
`δ(D) ∈ ker ψ` locally trivial at `2`) and saturation vector
`ℓ(D)/4 ≡ e₀ (mod 2)`, forcing `c₀ = 0` for all `c ∈ W` while
`e₀ ∉ Φ(Sel⁽²⁾)`. Hence the detector target

```
(★)   e₀ ∉ Φ(Sel⁽²⁾),   i.e. no α ∈ Sel⁽²⁾ has α₂ = λ₀ := Φ⁻¹(e₀) ∈ L₂,
```

is strictly weaker than `ker ψ = 0` and than any rank bound (a rank bound
alone does not imply it: subspace `W₀ = {c ∈ U_F : c₀ = 0}`, `dim 8/11`,
is consistent with `rank ≤ 6/12`; dim-bounds audit §4), but `(★)` alone
is **not** sufficient for a good annihilator — it must be paired with
Φ-injectivity on MW image (equivalently `W^⊥ = Φ(J(ℚ)/2) ⊆ Φ(Sel⁽²⁾)`).
For all integral points incl. `v₂(y) = 1`, resp. rational points, the
analogous extra targets are `e₀+e₁`, resp. also `e_{g−1}, e₁+e_{g−1}`;
not needed for the repunit application.

Explicit MW elements (unconditional, `nfinit` only; branchB_rank note):
cyclotomic divisors from `f − 1 = 4y·Φ₅·Φ₂₅` (`C₁₃`):
`D₀ = [(0,1) − ∞]`, `D₅ = [Σ_{ζ⁵=1,ζ≠1}(ζ,−1) − 4∞]`, descent classes
independent in `J(ℚ)/2J(ℚ)` ⇒ `rank J₁₃ ≥ 2`;
from `f − (2y+1)² = y³·Φ₅·Φ₇·a₂₄` (`C₁₉`): `D₀, D₅, D₇` independent
⇒ `rank J₁₉ ≥ 3`. GRH-conditional upper bounds `rank ≤ 3/6`;
parity (finite `Ш`, Cassels–Tate alternating) would give
`rank J₁₃ = 3`, `rank J₁₉ ∈ {4,6}` — labelled conditional, not proved.

## 2. Key question: independent points + fake Selmer ⇒ `rank < g`, annihilator?

**No. Both inputs are lower-bound / subgroup data; the conclusions are
upper-bound / full-group data.**

- `rank < g` is an upper bound. Independent points give `rank ≥ 2/3`.
  `F ⊆ Sel⁽²⁾` gives `dim Sel⁽²⁾ ≥ 3/6`, hence (with `J(ℚ)[2]=0`)
  `rank + dim Ш[2] ≥ 3/6`. Neither excludes `rank ≥ g`: a priori
  `dim ker ψ` is unbounded by anything computed (that is precisely the
  retracted quotient bound). No manipulation of `F` and `⟨D₀,D₅(,D₇)⟩`
  alone can bound what is outside them.
- Annihilator of a subgroup is *larger* than annihilator of `J(ℚ)`:
  `V_ann(⟨D₀,D₅⟩) ⊇ V_ann(J(ℚ))`, `dim V_ann(⟨D₀,D₅⟩) ≥ g − 2`.
  A good-pattern `c` annihilating `D₀,D₅` (easy, dimension count) need not
  annihilate an unknown generator or a `ker ψ` Selmer class; the Coleman
  integral of an integral point `P` is `∫_{[P−∞]} ω_c`, and
  `[P−∞] ∈ J(ℚ)` is not known to lie in `⟨D₀,D₅⟩ ⊗ ℚ`. Same for
  `U_F`: `c ∈ U_F` gives `∫ ω_c ≡ 0 (mod 4)` on `F`-classes, but on an
  extra class `κ`, `∫ ω_c ≡ 2(c·Φ(κ)) (mod 4)`, possibly `2 mod 4` —
  exactly the valuation an integral point with `v₂(y) = 1` would produce,
  so no contradiction. Finite-index absorption (the `C₇` trick) promotes
  annihilation along the span of the known subgroup only.
- Certified finite index of `⟨D₀,D₅(,D₇)⟩` in `J(ℚ)` is *equivalent* to
  `rank = 2/3` plus a saturation-index bound — stronger than `rank < g`,
  stronger than `ker ψ = 0` for `C₁₉` (needs also `Ш[2]` accounted), and
  likely **false**: parity-conditional ranks are `3` and `4/6`, so the
  subgroup is probably infinite-index. Saturation tests at primes `ℓ`
  (checking `ℓ`-divisibility inside the span) cannot certify finite index
  without knowing the rank equals the subgroup rank.

Conclusion: any route whose hypothesis is `rank < g`, `rank ≤ g−2`,
finite-index MW subgroup, or `dim Sel⁽²⁾ ≤ g−2` is GRH-conditional as
things stand, however it is dressed. The only escapes are (a) prove a
genuinely global statement about `ker ψ`/`Cl_K[2]` (route 1/4), or
(b) a method whose hypothesis is not a rank bound at all (routes 9/10 —
none feasible).

## 3. GO routes

### 3.1 Detector `β` for `(★) e₀ ∉ Φ(Sel⁽²⁾)` — GO, ranked first

**Idea.** Suppose `α ∈ Sel⁽²⁾` with `α₂ = λ₀ = Φ⁻¹(e₀)`. For any
`β ∈ K*`, Hilbert reciprocity gives `∏_v (α,β)_v = 1`. Choose explicit
`β` such that the local symbols are forced:
`(α,β)_v = +1` at every place `v ≠ 2` using only the Selmer local
conditions on `α`, but `(λ₀,β₂)₂ = −1`. Contradiction; hence no such
`α`, i.e. `(★)`. This gives a good-pattern vector in `Φ(Sel⁽²⁾)^⊥`;
promoting it to `W` additionally needs Φ-injectivity on MW image (§1,
companion below). No completeness
of any unit/class-group computation is used: `β` is a single explicit
element, verified directly. This is Poitou–Tate duality used in the
*certificate* direction — the dual object is exhibited, not bounded.

**Sufficient conditions on `β`** (all finite checks):
1. `β` is a `T`-unit for an explicit finite set `T` of rational primes
   containing the bad primes `S` (`C₁₃`: `2,269,538073,1167482317,
   3456875449,140841385373621`; `C₁₉`: `2,433,467,22259,393611657377,
   362510470041896853815854444840444253302767198698173`):
   `(β)` supported on prime ideals above `T`. Verify by `idealfactor`
   with `nfinit` only (unconditional). At odd `p ∉ T`: `α_p, β_p` both
   units ⇒ tame symbol `+1`.
2. At each odd `p ∈ T`: `β_p ∈ L_p^⊥` under the Hilbert-symbol pairing on
   `K_p*/K_p*²` (so `(α_p,β_p) = +1` for all `α_p ∈ L_p`). For
   `p ≠ 269` (`C₁₃`) and all odd bad `p` (`C₁₉`), `L_p = U_p` (unit
   norm-square classes); the condition is a condition on the valuation
   pattern of `β` above `p` plus tame-symbol linear algebra against the
   explicit `L_p` generators already in the Selmer transcripts
   (torsion + point alphas). At `p = 269` use the explicit generator
   `[1,0,0,0]` and tame symbol directly. At good odd `p ∈ T`,
   `L_p = U_p` likewise.
3. At `∞`: `Nα` a square and `[K:ℚ]` odd ⇒ `α > 0` at the real place
   ⇒ `(α,β)_∞ = +1` for any `β`.
4. At `2`: `(λ₀, β₂)₂ = −1`, where `λ₀ ∈ L₂` is the explicit
   `𝔽₂`-combination of Mumford alphas `a*(z)` with `Φ(λ₀) = e₀`
   (invert the computed `Φ(L₂)` matrix from `h2_vann_mod2{,_c19}.out`).

Then `∏(α,β)_v = −1`, contradicting reciprocity. ∎ (modulo labelled
formalism). Note `β` need not satisfy a norm condition; reciprocity
applies to any `β ∈ K*`.

**Why search should succeed (heuristic, GRH-consistent).** Under GRH,
`Φ(Sel) = Φ(F) ∌ e₀`, so by Poitou–Tate / class-field duality a detector
exists in the full ambient `{β : β_p ∈ L_p^⊥ ∀ odd p}`. Restricting to
`T`-units and enlarging `T` approximates that ambient from inside:
each new rational prime `p` adds `s_p` prime ideals to the `T`-unit
ambient and `s_p − 1` local orthogonality conditions, net `+1` dimension
to the solution space `B_T`, while `B_T`'s image in `K₂*/K₂*²` stays
inside `Φ(F)^⊥`-type orthogonal complement (reciprocity against `F`).
Relation-lattice search over smooth elements is exactly how `bnfinit`
finds such `β` implicitly; here we only need one `β` per curve, not a
certified basis. Failure up to a bound `T` is inconclusive — it does not
show `e₀ ∈ Φ(Sel)`, and must not be recorded as a dead end for `(★)`.

**Exact computations needed.**
1. `λ₀`: invert `Φ(L₂)` (`12×12` / `18×18` over `𝔽₂`, matrices in
   `.out` files; use `.out` rows for `C₁₉`, not the wrong §3 table in
   `h2_vann_mod2.md` — dead_end). Export `λ₀` as Mumford-alpha combination
   and as element of `K₂*/K₂*²` in `vec2` coordinates.
2. Hilbert pairing matrix at `2` on `K₂*/K₂*²` (`dim 27/39`, basis
   `{π} ∪ {1+π^i : i odd} ∪ {1+π^{2g+2}}` from Selmer scripts), at least
   the linear functional `μ ↦ (λ₀,μ)₂`. `nfhilbert` in the ramified case
   is prohibitive (dead_end, `C₇`); implement explicit local reciprocity
   for the totally ramified extension `K₂/ℚ₂` (π-adic filtration already
   in `c{13,19}_selmer.py`) or an Artin–Hasse / norm-residue-symbol
   formula. **Validation (mandatory):** (i) nondegeneracy + radical `0`;
   (ii) projection formula `(α,b)_{K₂} = (Nα,b)_{ℚ₂}` for `b ∈ ℚ₂*`;
   (iii) product formula `∏_v (α,β)_v = 1` on random explicit global
   `α,β` (units/`S`-units from transcripts), odd symbols by tame formula.
   Without (iii) the pairing implementation is not trusted.
3. `T`-unit relation search: prime ideals above rational primes
   `p ≤ B` (start `B ~ 10⁴–10⁵`, `S ⊆ T`), find explicit smooth elements
   `β` (PARI `bnfsunit` on GRH-found `bnf` is acceptable for *finding*
   candidates; each candidate is then verified unconditionally), impose
   conditions 1–2 as `𝔽₂`-linear equations, solve for `β` also satisfying
   condition 4. Equivalent formulation: linear algebra over the relation
   lattice with local-symbol rows appended.
4. Certificate export: explicit `β` (polynomial in `z`), `idealfactor(β)`
   support, valuation patterns at odd `p ∈ T`, tame-symbol checks against
   `L_p` generators, `vec2(β)`, pairing value `(λ₀,β₂)₂ = −1`, and the
   product-formula validation log. Lean-facing: this certifies `(★)` as a
   labelled field; it does not by itself formalise Coleman theory
   (O4/O5 remain), nor does it discharge `integral_vanishes` without the
   Φ-injectivity companion below.

**Cost/risk.** Linear algebra and relation search are cheap relative to
`bnfinit` already run (`C₁₃` seconds–minutes, `C₁₉` ~730 s). Main risk is
step 2 (ramified Hilbert symbol implementation). Prior: moderate-to-good
if GRH prediction `e₀ ∉ Φ(Sel)` is true, which all computation supports;
search bound `B` may need to grow like a class-group relation bound.
**GO (partial).**

**Companion needed: Φ-injectivity on MW image.** Equivalent to
`J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)`, i.e. no `D ∉ 2J(ℚ)` with `ℓ(D) ∈ 4ℤ₂^g`.
Known generators satisfy it (`Φ(D₀),Φ(D₅)(,Φ(D₇))` independent, since
their descent classes are independent in `K₂*/K₂*²` and `Φ` is an iso on
`L₂`); an extra generator could violate it, and then `W^⊥ ⊋ Φ(J(ℚ)/2)`
and `e₀ ∈ W^⊥` is possible despite `(★)` (§1(ii)). No level-2 detector
excludes this: the offending Selmer class is locally trivial at `2`, so
every Hilbert symbol `(α,β)₂` with `α₂ = 1` is `+1`. Options, all
strictly harder than §3.1: (a) level-`4` (then `8,16,…`) detectors for
`ℓ(D)/4 ≡ e₀ (mod 2)` etc. — descent over `K(i)`, order-4 norm-residue
symbols, no bound on the level needed a priori; (b) prove
`rank = dim F` and MW image `= F` (i.e. `ker ψ = 0` + `Ш[2] = 0` on the nose — the original GRH input); (c) find MW generators spanning a
finite-index subgroup and saturate at `2` (circular, §2). Until one of
these is done, detector success should be recorded as
"`e₀ ∉ Φ(Sel⁽²⁾)` unconditional; annihilator pattern still conditional
on Φ-injectivity on MW", not as GRH removal. Strengthened detector
variant worth bundling into the same search: detectors for a basis of
`𝔽₂^g/Φ(F)` (with `β` also orthogonal to `Φ(F)` local classes) would
prove `Φ(Sel⁽²⁾) = Φ(F)`, eliminating failure mode §1(i) in full; it
still does not touch §1(ii).

Optional extension, same machinery: detectors for `e₀+e₁` (all integral
points) and `e_{g−1}, e₁+e_{g−1}` (rational points / `∞` disk). Not
needed for branch B; do `e₀` first.

### 3.2 Weakened disk pattern `c₀` odd (using `v₂(y) ≥ 2`) — GO

Current exact-3 pattern requires `c₀` odd, `c₁` even (and `c_{g−1}` odd
for `∞`). For branch-B integral points `y ≡ 20 (mod 36)`, `v₂(y) ≥ 2`,
affine disks only. Disk expansion: `ω = (Σ c_j y^j) dy/√f(y)`,
`1/√f = 1/√(1+4S(y))` has `ℤ₂`-coefficients
(`(1+4S)^{−1/2} = Σ (−1)^k binom(2k,k) S^k`), so
`∫₀^y ω = Σ a_m y^{m+1}/(m+1)`, `a_m ∈ ℤ₂`, `a₀ = c₀`,
`a₁ = c₁ − 2c₀`. If `c₀` is a unit and `v₂(y) ≥ 2`: term `m=0` has
valuation `v₂(y)`; `m=1` term `≥ 2v₂(y)−1 > v₂(y)`; `m ≥ 2` terms
`≥ (m+1)v₂(y) − v₂(m+1) > v₂(y)`. Unique minimum ⇒ integral `≠ 0`
for `y ≠ 0`, **whatever `c₁` is**. (Centre constant killed by
annihilation of `D₀ ∈ J(ℚ)`, as before; other affine disk by involution
sign.) Exact work: restate `DiskCoeffs`/tail lemma with hypothesis
`2 ≤ v₂(y)`, `d₀ = 1` after scaling by `c₀⁻¹`, no condition on `d₁`
beyond `d₁ ∈ ℤ₂`; re-derive tail bound. This is elementary formalisation
in the style of the checked `C₇` disk coeffs, and it reduces the detector
annihilator target to the single condition `e₀ ∉ W^⊥` (§1). It does
**not** alone remove GRH. **GO** (do before /
with 3.1; also simplifies `disk_coeffs_ok` fields).

Remark: patterns with `c₀` even are not a substitute. `(c₀,c₁) = (0,1)`
excludes only `v₂(y) = 1` (e.g. `2y + y²/2` vanishes at `y = −4`);
`(1,1)` excludes only `v₂(y) ≥ 2`. Multi-differential / mod-4 lifts of
`W` would need `Φ₄(Sel)` (level-4 pairing), i.e. more class-group data,
not less. Do not pursue as GRH dodge.

### 3.3 More MW generators, Cassels–Tate on `F`, saturation — GO reconnaissance, NO-GO closure

Exact computations: (i) `Φ_m` square test for `m ≤ 120`: does
`a = Φ_m(y)` occur as factor of `f − b²` for some `b`, equivalently is
`f(ζ_m)` a square in `ℚ(ζ_m)` up to the descent formula; (ii) `b` of
degree `5–6`, small half-integer coefficients, factor `f − b²`;
(iii) Cassels–Tate pairing matrix on `F` (Flynn/Cassels local Hilbert
symbols; needs explicit `α ∈ K(S,2)` representatives — available `C₁₃`,
expensive `C₁₉` `bnfinit` rerun ~730 s, GRH-labelled representatives but
pairing values on explicit classes are unconditional); kernel of pairing
on `F` = MW image ∩ `F` modulo `Ш` formalism; (iv) height pairing /
saturation of `⟨D₀,D₅(,D₇)⟩` at odd primes (Magma `HeightPairing`,
`Saturation`, or Coleman–Gross implementation; PARI has none).
Outcomes: raise rank lower bound to `3` (`C₁₃`) / `4–6` (`C₁₉`), decide
whether remaining fake classes are MW or `Ш[2]`, determine saturation
index *inside the span*. None bounds `ker ψ`; finite index still
equivalent to exact rank (§2). Useful for MW-sieve/QC readiness and as a
sanity check on parity, **not** a GRH removal. Cheap parts (i),(ii) GO;
(iii),(iv) only if a later route needs generators.

## 4. NO-GO routes, with reasons

### 4.1 Bounding `dim ker ψ` / `Cl_K[2]` by general bounds — NO-GO

Threshold alone needs `dim ker ψ ≤ 7` (`C₁₃`) / `≤ 10` (`C₁₉`), and even
that does not give the pattern (§1 counterexample). Available general
bounds are orders of magnitude too weak: Minkowski enumeration
(`2.27×10¹⁴` / `2.12×10²⁸` prime ideals; `bnfcertify` dead end);
analytic class-number bound (`h_K` bound via regulator `~10¹³/10²⁶` and
`√|disc_K|`, giving `dim Cl_K[2] ≤ log₂ h_K` in the hundreds);
Odlyzko root-discriminant bounds (root discriminant
`e^{105/25} ≈ 67` / `e^{190/37} ≈ 170`, far above Odlyzko limits, so
large unramified elementary abelian `2`-extensions are not excluded);
genus-theory/ramified-prime bounds (only `5–6` ramified rational primes,
but for non-Galois `K` of degree `25/37` there is no bound
`dim Cl_K[2] ≤ f(#ramified)` of the required strength — the maximal
pro-`2` extension unramified outside `S` is a Golod–Shafarevich-type
object, and Poitou–Tate dual is the same class-group type, dim-bounds
audit §2). Magma `ClassGroup` with unconditional proof still enumerates
to the Minkowski bound. The relation-lattice content that *can* work is
exactly route 3.1, targeted at `e₀` rather than at all of `Cl_K[2]`.
**NO-GO** as stated; do not restart `bnfcertify` in any model/flag.

### 4.2 Quadratic Chabauty — NO-GO unconditional

QC (Balakrishnan–Dogra) needs `r < g + ρ(J) − 1` where
`ρ = rank NS(J)`, a known finite-index subgroup of `J(ℚ)` to compute
`p`-adic height pairings and determine the QC function, and a prime of
good reduction (here `p = 2` is bad/ramified, model singular; odd `p`
means many residue disks). Here: (a) `r < g` is itself GRH-conditional
(§2) — QC does not prove its own rank hypothesis; (b) `ρ = 1` expected
(`End⁰(J) = ℚ`, Galois group of `f` expected `S₂₅/S₃₇`, `J[2]`
irreducible), in which case QC condition is `r ≤ g−1`, identical to
classical Chabauty, with strictly more machinery; (c) finite-index MW
subgroup is unavailable and likely not spanned by `D₀,D₅(,D₇)` (§2);
with only a subgroup `H`, the QC function vanishes on `H`, not on
`J(ℚ)`, and an integral point class need not lie in `H ⊗ ℚ`.
Exact computations that would be needed even to start: factorisation
types of `f mod p` for many `p` to prove Galois group / `ρ = 1`
(cheap, GO as a negative certificate for QC/isogeny hopes), MW generators
+ saturation (circular, §3.3), Coleman–Gross heights at genus `12/18`.
**NO-GO** for GRH removal; classical Chabauty at `2` with `(★)` is
strictly cheaper.

### 4.3 Chabauty over number fields, twists, relative Chabauty — NO-GO

Base change to any number field `L`: genus unchanged,
`rank J(L) ≥ rank J(ℚ)`, residue fields at primes above `2` grow
(more disks), and the relevant class group is that of the compositum
`KL`, worse than `K`. Splitting `D₅/D₇` over `ℚ(ζ₅)/ℚ(ζ₇)` adds points
but also rank; curve automorphisms are expected to be only the
hyperelliptic involution, so `J` does not decompose over an extension
and `NS` does not grow. Quadratic twist `J^d`: `rank J + rank J^d =
rank J(ℚ(√d))`, same descent field `K`, same `Cl_K[2]` obstruction with
different local conditions `ψ_d`; bounding twist rank does not bound
`ker ψ` for `J`. Relative Chabauty via Weil restriction multiplies
dimension by `[L:ℚ]`. No variant turns a lower bound into the needed
upper bound. **NO-GO.**

### 4.4 MW sieve with finite-index subgroup from `D₀,D₅,D₇` — NO-GO

Odd-`p` MW sieve already dead-ended (needs rank bound + MW generators; no
template vs `p = 2` exact-3). The finite-index variant is circular:
certifying `⟨D₀,D₅(,D₇)⟩` finite-index ⇔ `rank = 2/3` + saturation
bound, stronger than `ker ψ = 0` and likely false by parity
(`rank = 3`, resp. `4/6`, conditional on finite `Ш`). Sieve with the
subgroup alone eliminates only residue classes meeting `H`; sieve with
fake Selmer `F` as mod-`2` overgroup misses exactly the `ker ψ` cosets.
Even with finite index granted, sieve at odd primes for genus `12/18`
(`#J(𝔽_p)` huge, disks many) is a large computation with no Lean path.
**NO-GO.** (Generator search §3.3 is the only salvageable piece.)

### 4.5 Selmer variety / nonabelian Chabauty–Kim — NO-GO

Depth-2 Selmer variety dimension condition is the QC condition
`r < g + ρ − 1`; global Selmer variety dimension depends on MW group,
`Ш`, and class-group data — i.e. on `ker ψ` again. Explicit depth-`≥2`
iterated Coleman integrals at genus `12/18` at the bad prime `2` have no
available implementation, and formalisation is out of reach (Mathlib has
no Jacobian/Coleman theory at all; O4 is already the largest formal gap).
Fake-Selmer version: global dimension unknown by exactly `dim ker ψ`.
**NO-GO.**

### 4.6 Bilu–Hanrot–Tzanakis, primitive divisors, cyclotomic norm/unit equation — NO-GO

BHT solves perfect powers in Lucas sequences (variable exponent). Here
exponent `2t ∈ {26,38}` is fixed and base `y` varies: the equation is
the hyperelliptic curve itself, `4R_{2t}(y) − 3 = X²`, not a Lucas
perfect power. Primitive-divisor (Bang–Zsigmondy) input is already in
the preloads/spectral tail and gives congruence restrictions, not
finiteness for fixed `t`. Cyclotomic factorisation
`R_{2t}(y) = (y+1)·Φ_t(y)·Φ_{2t}(y)` (`t = 13,19` prime), pairwise gcds
dividing `2t`, with `x²+x+1 = N_{ℚ(ω)/ℚ}(x−ω)`, forces each factor to be
an Eisenstein norm up to small factors; lifting
`Φ_t(y) = N_{ℚ(ζ_t)/ℚ}(y−ζ_t)` to the compositum `ℚ(ζ_{3t})`
(degree `24/36`, unit rank `11/17`) gives a norm/unit equation
`y − ζ_t = (unit)·(small)·(norm from ℚ(ζ_{3t}))` of S-unit type.
Explicit S-unit equation solving in degree `24/36` with the required
`S` (primes above `2,3,t` and factor primes) is infeasible with current
solvers and has no Lean formalisation path; class groups of
`ℚ(ζ_{3t})` being known does not make the unit equation tractable.
**NO-GO** as closure; factorisation identities already used for `D₅/D₇`.

### 4.7 Modular/Frey, odd-`ℓ`/isogeny descent, analytic rank — NO-GO

No Frey elliptic curve: level lowering needs a perfect `ℓ`-th power
(`ℓ ≥ 5`) in the equation; here the power is `2` in `x` and
`R_{2t}(y)` is not a perfect power. Conductor of `J` involves the huge
bad primes (`140841385373621` for `C₁₃`, `~10⁴⁹` prime for `C₁₉`);
modularity of genus-`12/18` Jacobians gives no finite level to check.
Odd-`ℓ` descent: `J[ℓ]` splitting field enormous, class group worse
than `K`; rational isogeny/quotient Jacobian expected absent
(`End⁰(J) = ℚ`, cf. §4.2 factorisation-type check). Analytic rank/BSD:
conductor huge, `L(J,s)` computation infeasible, and vanishing order
upper bound is not rigorous from numerics. **NO-GO** (analytic rank
already dead-ended in branchB_rank note §4).

## 5. Recommended sequence

1. **Disk pattern weakening (§3.2)** — elementary, reduces annihilator
   target to `e₀ ∉ W^⊥`. Restate `DiskCoeffs` tail lemma for
   `v₂(y) ≥ 2`, `c₀` unit, `c₁` arbitrary.
2. **Detector search (§3.1)** — implement/validate ramified Hilbert
   pairing at `2` (product-formula validation mandatory), compute `λ₀`,
   run `T`-unit relation search with growing `B` for `C₁₃` first
   (smaller field, `bnfinit` cheap), then `C₁₉`. Export explicit `β`
   certificate if found. Record search bounds if not found; failure is
   inconclusive, not a dead end.
3. **Cheap reconnaissance in parallel (§3.3(i)(ii), §4.2 factorisation
   types)** — `Φ_m` square test, degree-`5/6` `b` search, Galois/`ρ`
   negative certificate. These do not remove GRH; do not let them
   displace 1–2 (external research only when stuck, per AGENTS.md).
4. If detector found for both curves: record `(★)` unconditional;
   GRH label on `integral_vanishes`/`ann_exists` is removed only after
   the Φ-injectivity companion (§3.1) is also settled, modulo labelled
   descent/Coleman formalism; O4/O5 formalisation remains as tracked.
   If detector search fails at large
   `B`: keep GRH `ker ψ = 0` label (STATUS correction wave stands);
   next escalation is larger relation bound / Magma S-unit machinery,
   **not** `bnfcertify`, QC, MW sieve, or Chabauty over extensions.

## 6. Caveats

- `(★)` plus Φ-injectivity on MW image gives good-pattern `c ∈ W`
  (`W^⊥ = Φ(J(ℚ)/2) ⊆ Φ(Sel⁽²⁾) ∌ e₀`); turning that into
  `integral_vanishes` still uses labelled Coleman/descent formalism
  (`h2_vann_mod2.md` §4, with `U_F ⊆ W` repair in §1) and O4 disk
  identification. Route 3.1 alone removes neither the full GRH input
  nor the Coleman formalisation gap.
- Detector `β` found via GRH-assisted search (`bnfsunit`/`bnfinit`
  generators) is still an unconditional certificate once `β` and all
  local checks are verified from `nfinit`-level data. Conversely,
  *absence* of `β` in a GRH-found ambient proves nothing.
- Parity rank refinements, `ρ = 1`, `End⁰(J) = ℚ`, automorphism group
  triviality are expectations/labelled conditionals above, used only to
  assess routes, never as proved inputs.
- No Lean run was performed for this note; assembly v7 labels remain
  superseded by the correction wave (GRH `ker ψ = 0`) until route 3.1
  plus its Φ-injectivity companion, or an equivalent, actually produces
  certificates. The `W ⊆ U` gap in `h2_vann_mod2.md` §1 (§1 above)
  should be corrected in that note / STATUS: GRH-conditional conclusion
  stands via `U_F ⊆ W`, but `W = U` as written is not proved and is
  false in general when `Ш[2] ≠ 0`.
