# C₁₃ level-4 companion to `Φ(Sel⁽²⁾)=Φ(F)` — NO-GO for known-point saturation / CT on `F`; level-4 detector design = dual 4-Selmer, `K(i)`-scale

Date: 2026-12-19. No Lean run. Single target R1.H2.R1.H2, curve `C₁₃`
(`X² = 1 + 4(y+…+y²⁵)`, genus 12), companion to
`drafts/h2_c13_pt_detector.md` (which proves `Φ(Sel⁽²⁾) = Φ(F)`,
dim 3, modulo its labelled Φ/local inputs, and leaves Φ-injectivity
on the MW image open).
Computation: `drafts/h2_c13_level4.py`, output
`drafts/h2_c13_level4.out` (EXIT:0, 25.6 s, cypari2/PARI 2.17.2 +
Coleman Frobenius machinery of
`~/workspace/goormaghtigh-lean/drafts/h2_c13_coleman.py`;
`nfinit` only, no `bnfinit`, no class-group completeness anywhere).

## 0. Verdict

**NO-GO** for excluding the bad extra generator

```
D ∈ J(ℚ),  D ∉ 2J(ℚ),  ℓ(D) ∈ 4ℤ₂¹²,  ℓ(D)/4 ≡ e₀ (mod 2)
```

by any of: 2-adic log saturation of the known points `D₀,D₅`,
Cassels–Tate pairing on the fake Selmer group `F`, or any argument
using only level-2 data (`Φ(Sel⁽²⁾)=Φ(F)`, `Φ(D₀),Φ(D₅)`, `F`) plus
the known logs. This is not a failure of search effort: §5 gives an
explicit abstract model (rank 3, `dim Sel⁽²⁾=4`, `Φ(Sel⁽²⁾)=Φ(F)`,
CT pairing zero, `W^⊥ = ⟨Φ(D₀),Φ(D₅),e₀⟩`, all `c∈W` with `c₀=0`)
consistent with every one of those inputs, including the computed
`ℓ(D₀),ℓ(D₅) mod 32`. The inputs are lower-bound/subgroup data; the
bad generator lives exactly in the quotient they cannot see
(`h2_alt_descent.md` §2, now made concrete at level 4).

**Design (GO as a specification, NO-GO as a feasible computation):**
a level-4 Poitou–Tate detector is an element `η` of the dual
4-Selmer group with prescribed local behaviour at 2 (§6). By
Poitou–Tate duality its existence is *equivalent* to the statement
to be proved for the prescribed local class, and searching for it
is computing (dual) 4-Selmer — a class/unit problem in at least the
`μ₄`-coefficient field `K(i)` (degree 50, unit rank 24,
`log|disc| = 228.53`, Minkowski bound `6.04×10³¹`, vs `K`:
105.25 / `2.27×10¹⁴`; `.out` §6), with no explicit fake-4-Selmer
algebra or quartic Hilbert-symbol implementation available at
genus 12. Even a successful level-4 `e₀` detector would not finish
the companion: a primitive bad generator at level `2^k`, `k ≥ 3`
(`ℓ(D) ∈ 8ℤ₂¹²`, saturated log direction `e₀`) is invisible at
level 4 as well (§6.3). Full Φ-injectivity is the whole tower, or
equivalently a global statement about `ker ψ` / rank.

What *is* newly computed and reusable (§§2–4): `δ(D₅)` is the first
fake-Selmer basis class and `δ(D₀)` the sum of the first two;
`ℓ(D₀), ℓ(D₅) mod 32` and level-4 vectors `ℓ/2 mod 4`;
`⟨D₀,D₅⟩` is 2- and 4-saturated in `J(ℚ₂)` (hence in `J(ℚ)`);
CT pairing on `F` is forced to be identically zero. None of these
constrains `D`.

## 1. Reformulation of the bad generator

Labelled formalism (same status as pt_detector §6): Coleman log
`ℓ : J(ℚ₂) → 2ℤ₂¹²`, `Φ(α) = ℓ(D_α)/2 mod 2` an isomorphism
`L₂ ≅ J(ℚ₂)/2J(ℚ₂) → 𝔽₂¹²`; `δ : J(ℚ)/2J(ℚ) → Sel⁽²⁾`;
`Φ(Sel⁽²⁾) = Φ(F)`, `e₀ ∉ Φ(F)`, `λ₀ = Φ⁻¹(e₀)` the
`L₂[6]+L₂[9]+L₂[10]` combo (`.out` §1). Also `ℓ/2 mod 4` is
well-defined on `J(ℚ₂)/4J(ℚ₂)` (changing a representative by `4E`
changes `ℓ/2` by `2ℓ(E) ∈ 4ℤ₂¹²`) and reduces mod 2 to `Φ`; since
`Φ` is an isomorphism, `ℓ/2 : J(ℚ₂)/4 → (ℤ/4)¹²` is an isomorphism
modulo odd-order torsion (invisible to `ℓ`, irrelevant here).

Suppose `D` is bad as above. Then:

1. `Φ(δ(D)) = ℓ(D)/2 mod 2 = 0`, so `α := δ(D) ∈ Sel⁽²⁾` satisfies
   `α₂ = 0` in `L₂` (locally trivial at 2 — this is why no level-2
   detector sees it). Also `α ≠ 0`: if `α = 0` then `D = 2D'`,
   `D' ∈ J(ℚ)`, and `Φ(δ(D')) = ℓ(D)/4 mod 2 = e₀ ∉ Φ(Sel⁽²⁾)`,
   contradicting the detector result. So `α` is a genuinely extra
   Selmer class: `α ∉ F` (since `Φ|_F` is injective, rank 3, and
   `Φ(α)=0`), i.e. `α` comes from `ker ψ` / `Cl_K[2]` data.
2. `D = 2E₂` with unique `E₂ ∈ J(ℚ₂)` (`J(ℚ₂)[2]=0`),
   `Φ(δ(E₂)) = e₀`, i.e. `δ(E₂) = λ₀`. The level-4 local class of
   `D` is the order-2 element `τ := D mod 4J(ℚ₂)` with
   `ℓ(τ)/2 ≡ 2e₀ (mod 4)`.
3. `α` lifts to 4-descent: `δ₄(D) ∈ Sel⁽⁴⁾(J/ℚ) ⊂ H¹(ℚ,J[4])`
   maps to `α` under `[2] : H¹(J[4]) → H¹(J[2])`, with
   `δ₄(D)₂ = τ` at 2. Equivalently (Cassels–Tate / second descent)
   `α` is CT-orthogonal to all of `Sel⁽²⁾`.

So excluding `D` is equivalent to excluding a nonzero
`α ∈ Sel⁽²⁾` with `α₂ = 0`, `α` liftable to `Sel⁽⁴⁾`, and local
half `λ₀` at 2. Every clause after "`α ∈ Sel⁽²⁾`" is invisible to
level-2 duality.

## 2. Known points in `F`: `δ(D₅) = F₁`, `δ(D₀) = F₁+F₂`

`D₀ = [(0,1)−∞]`, `α(D₀) = −z`; `D₅ = [Σ_{ζ⁵=1,ζ≠1}(ζ,−1) − 4∞]`,
`α(D₅) = 1+z+z²+z³+z⁴` (`h2_branchB_rank.md` §2). Computed
(`.out` §2, `nfinit` only):

```
α(D₀): N=4, (α) = 𝔭₂²  (idealfactor [(2,25,1,exp 2)]), coords₂₆₉=[0,0,0,0]
       vec2 support idx {14,16,24},  Φ(D₀)=[1,1,0,0,0,0,0,0,0,0,1,0]
α(D₅): N=1, (α) = (1)  (unit, idealfactor empty), coords₂₆₉=[0,0,0,0]
       vec2 support idx {14,19,20,21,23,24,25},
       Φ(D₅)=[1,1,1,0,0,0,0,1,1,1,1,0] = Φ(F₁)
F-combos by vec2 identification: δ(D₀) ↔ [1,1,0], δ(D₅) ↔ [1,0,0]
rank Φ(D₀,D₅) = 2,  e₀ ∉ span{Φ(D₀),Φ(D₅)} (rank with e₀ is 3)
```

Membership `δ(D₀),δ(D₅) ∈ F` (not just vec2 identification):
`α(D₅)` is a unit and `α(D₀)/π²` is a unit (`(α(D₀))=𝔭₂²=(π²)`),
both have norm a square and `coords₂₆₉ = 0`; i.e. both classes lie
in the fake ambient (units mod squares, spanned by `{-1,fu1..fu12}`
mod squares since the unit index `m` is odd — 2-saturation rank
13/13, `h2_c13_kerpsi.md` §3 — plus `π₂₆₉,₁`, not needed here),
and MW classes satisfy all Selmer local conditions. Hence they lie
in `F` = fake ambient ∩ local conditions (labelled definition, as
in pt_detector), and the vec2 combos above identify them since
`Φ|_F` (equivalently vec2 on `F`) is injective. The third basis
class `F₃ = fu1·fu8·π₂₆₉,₁` is the only fake class not accounted
for by known MW points.

## 3. Level-4 logs of `D₀,D₅` and saturation of `⟨D₀,D₅⟩`

Coleman logs mod 32 (`.out` §3; `ℓ(D₀)=L`, `ℓ(D₅)` by degree-4
Mumford divisor `a=Φ₅(y)`, `b=−1` exactly, generalised
`mumford_ell`; precision 16–26 bits; `ℓ(D₅)` stable mod 8 under
series truncation 220 vs 320; `ℓ/2 mod 2` matches `Φ` from descent
for both — independent cross-validation):

```
ℓ(D₀) mod 32 = [14,6,28,28,8,28,4,4,28,24,26,4]
ℓ(D₀)/2 mod 4 = [3,3,2,2,0,2,2,2,2,0,1,2]
ℓ(D₅) mod 32 = [14,10,2,0,4,16,8,22,30,6,18,12]
ℓ(D₅)/2 mod 4 = [3,1,1,0,2,0,0,3,3,3,1,2]
```

Saturation inside the known span (`.out` §3, asserted):
`aD₀+bD₅` has `ℓ ∈ 4ℤ₂¹²` only for `a≡b≡0 (mod 2)`, and
`ℓ ∈ 8ℤ₂¹²` only for `a≡b≡0 (mod 4)`. Via `ℓ/2` detecting
`J(ℚ₂)/2` resp. `/4`: `⟨D₀,D₅⟩` is 2-saturated and 4-saturated in
`J(ℚ₂)`, hence in `J(ℚ)` (a global half/quarter would be a local
one). This is the complete content of "2-adic log saturation of
known points": it saturates the span, and says nothing about
generators outside it. The annihilator of the known points mod 2
has dim 10 and contains good-pattern vectors (`c₀=1`), as does
`U_F = Φ(F)^⊥` (dim 9, good `c=[1,0,…,0,1,1]`, `.out` §3) — and a
bad `D` would cut exactly the `c₀=1` part out of both.

## 4. Cassels–Tate on `F` is forced to vanish

CT pairing `⟨·,·⟩ : Sel⁽²⁾ × Sel⁽²⁾ → ℚ/ℤ` is alternating and MW
classes lie in its kernel (labelled standard formalism). By §2 the
kernel of the restriction to `F` (dim 3) contains the two
independent classes `δ(D₀),δ(D₅)` with `F`-coords `[1,1,0]`,
`[1,0,0]`. An alternating `3×3` form over `𝔽₂` with 2-dimensional
kernel is zero — verified by enumeration (`.out` §4: the only such
matrix is `(0,0,0)`). Hence:

- Computing CT on `F` (Flynn/Cassels Hilbert-symbol formula) can
  only return `0`; it is a consistency check, not new information.
- In particular `F₃` is automatically CT-orthogonal to `F`. Its
  liftability to `Sel⁽⁴⁾` — equivalently whether `F₃` is MW or
  `Ш[2]` — is obstructed only by pairing with extra Selmer classes
  outside `F`, i.e. by `ker ψ` again. (Under GRH `Sel⁽²⁾=F`, CT≡0
  gives rank 3 / `Ш[2]=0` modulo divisible `Ш`; that is the parity
  argument, GRH-labelled, not a level-4 computation.)
- Likewise the bad class `α` of §1 is CT-orthogonal to `F`
  automatically if it is MW; CT on `F` cannot detect it, since
  `α ∉ F`.

## 5. Consistency model: the computed data cannot exclude `D`

The following abstract data satisfy every input used above
(linear-algebra checks in `.out` §5):

```
rank J(ℚ) = 3,  MW = ⟨D₀, D₅, D_bad⟩,  ℓ(D_bad) = 4e₀
Sel⁽²⁾ = F ⊕ ⟨α_bad⟩,  dim 4,  α_bad = δ(D_bad),  α_bad,₂ = 0
Φ(Sel⁽²⁾) = Φ(F) (dim 3),  Φ(MW image) = ⟨Φ(D₀),Φ(D₅)⟩ (dim 2)
dim Ш[2] = dim Sel − rank = 1,  CT pairing ≡ 0 on Sel⁽²⁾
W^⊥ = ⟨Φ(D₀), Φ(D₅), e₀⟩ (dim 3 = rank),  W = {c : c·Φ(D₀)=c·Φ(D₅)=0, c₀=0} (dim 9)
2e₀ ∉ span_{ℤ/4}{ℓ(D₀)/2, ℓ(D₅)/2, 2Φ(F)}  (level-4 local class genuinely new)
```

Checks: `e₀ ∉ Φ(F)` ✓ (detector); `Φ(D₀),Φ(D₅)` independent,
rank with `e₀` is 3 ✓; `W` dim 9, all `c₀=0`, good
`c=[1,0,…,0,1,1] ∉ W` ✓; CT alternating with MW image (dim 3 in
dim-4 Selmer) in kernel forces CT≡0, consistent ✓; `ℓ(D₀),ℓ(D₅)`
as computed, saturation of `⟨D₀,D₅⟩` as in §3 ✓ (the model only
adds a generator outside the span). This model is not claimed to
occur for `C₁₃` — under GRH it does not (`Sel⁽²⁾=F`, rank 3 with
third generator in `F`). It proves that *no* argument from
{level-2 detector, `F`, CT on `F`, known-point logs/saturation}
can exclude `D`: a genuinely global level-4 input is necessary,
of the same nature as the `ker ψ` input it was meant to replace.

## 6. Level-4 detector design, and why it is not feasible here

### 6.1 Specification

Let `Sel⁽⁴⁾` be the 4-Selmer group (local conditions
`im(J(ℚ_p)/4J(ℚ_p))` at all `p`) and `Sel⁽⁴⁾,∨` the dual Selmer
group for `J[4]` under the Weil pairing (principal polarization:
dual variety is `J` itself). A level-4 `e₀` detector is
`η ∈ Sel⁽⁴⁾,∨` whose local Tate pairing at 2 with the prescribed
class `τ` of §1 (`ℓ(τ)/2 ≡ 2e₀ mod 4`) is nonzero:
`⟨τ, η₂⟩₂ ≠ 0`. If bad `D` existed, `δ₄(D) ∈ Sel⁽⁴⁾` with
`δ₄(D)₂ = τ`; Poitou–Tate orthogonality of `Sel⁽⁴⁾` against
`Sel⁽⁴⁾,∨` (pairings at odd `p` vanish by the dual local
conditions, at `∞` by connectedness) would give
`0 = Σ_v ⟨δ₄(D)_v, η_v⟩_v = ⟨τ,η₂⟩₂ ≠ 0`, contradiction. This is
the exact analogue of the level-2 detector `β=fu7`, with
`K*/K*²` Hilbert symbols replaced by `J[4]` Tate pairings.

### 6.2 Cost / obstruction

- By Poitou–Tate duality, such `η` exists iff
  `τ ∉ loc₂(Sel⁽⁴⁾)` (modulo the usual finite-`Ш` caveats in the
  exact sequence). So the detector is not a shortcut around
  4-Selmer: finding `η` *is* computing dual 4-Selmer, i.e.
  4-descent on a genus-12 Jacobian. There is no Magma/PARI
  4-descent at genus 12 (genus ≤ 2 in general), and no explicit
  fake-4-Selmer algebra in the drafts: level-2 worked because
  `H¹(ℚ,J[2])` has the concrete model `K(S,2) ⊂ K*/K*²`; for
  `J[4]` the theta-group/Heisenberg model has no comparably
  explicit `S`-unit description implemented or derived here.
- Minimal coefficient field: `μ₄` coefficients force at least
  `K(i)`. Computed (`.out` §6, `nfinit` only): degree 50,
  signature `(0,25)`, unit rank 24, `log₁₀|disc| = 99.2472`,
  `log|disc| = 228.53` (vs `K`: 105.25), Minkowski bound
  `10^31.78 = 6.04×10³¹` (vs `K`: `2.27×10¹⁴`, already the
  `bnfcertify` dead end). Prime ideals of `K(i)` above
  `S = {2,269,538073,1167482317,3456875449,140841385373621}`:
  counts `1,4,12,12,8,12` (49 total; `(e,f)` lists in `.out`;
  above 2: single prime, `(e,f)=(50,1)`, totally ramified).
  A fake ambient of `S`-units in `K(i)` mod squares would have
  dimension ≈ `24 + 1 + 49 = 74` before norm/local conditions,
  and its unit group is unknown (`bnfinit` at degree 50, unit
  rank 24, is not a feasible proposer; explicit units from `K`
  give only the embedded rank-12 subgroup). A quartic
  norm-residue symbol at the totally ramified prime above 2
  (the analogue of the `vec2` Hilbert matrix `H`, which already
  needed reciprocity tricks at level 2) is likewise not
  implemented and not a small extension of `H`.
- Relation-search analogue of `β=fu7`: at level 2 the detector
  was found inside the *known* unit group because the ambient
  `B₀` (units with `b₂₆₉=0`, dim 12) already surjected onto the
  needed functional. At level 4 the corresponding ambient is
  unknown in the same way `Cl_K[2]` is unknown, but in a field
  twice the degree with Minkowski bound `10¹⁷` times larger.
  Failure of a search in an explicit sub-ambient (e.g. units
  from `K`, `(1+i)`, cyclotomic units) would be inconclusive,
  exactly as in `h2_alt_descent.md` §3.1, and success would
  require a pairing formula we do not have. Not attempted;
  recording as design + cost, not as a dead end for the
  statement itself.

### 6.3 The tower: level 4 alone does not give Φ-injectivity

Even a successful detector for `τ` excludes only bad generators
with `ℓ(D)/4 ≡ e₀ (mod 2)` exactly. A primitive generator with
`ℓ(D) ∈ 8ℤ₂¹²` and saturated log direction `e₀`
(`ℓ(D)/8 ≡ e₀ mod 2`, `D ∉ 2J(ℚ)`) also forces `c₀=0` for all
`c ∈ W`, has `α=δ(D)` with `α₂=0` liftable to `Sel⁽⁴⁾`, but
`δ₄(D)₂ = 0` in `J(ℚ₂)/4`, so every level-4 local pairing at 2
vanishes on it. Excluding it needs a level-8 detector, and so on:
no a priori bound on the level (`h2_alt_descent.md` §3.1
companion). The single statement that closes the companion is
full Φ-injectivity `J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)`, equivalently no
nonzero liftable `α ∈ Sel⁽²⁾` with `α₂=0` — a global
`ker ψ`/rank statement, not a finite-level local detector.

## 7. What would actually close the companion

Any one of (all currently GRH-labelled or infeasible, per
`h2_c13_kerpsi.md` / `h2_alt_descent.md`): (a) `ker ψ = 0`
(e.g. `Cl_K[2]=0`; Minkowski `2.27×10¹⁴`, `bnfcertify` dead end);
(b) rank `=3` with MW image `=F` (third generator found *and*
rank bound — finding the generator alone leaves a possible bad
fourth generator, §5 with rank 4); (c) a dual-4-Selmer detector
for every level `2^k` (§6, infeasible + infinite tower);
(d) a different global input bounding `Cl_K[2]` targeted at
liftable locally-trivial classes, analogous to how the level-2
detector targeted `Φ(Sel⁽²⁾)` instead of all of `ker ψ` — no such
targeted formulation is known here, because liftability is a
`Sel⁽⁴⁾` condition, not a condition in `K*/K*²`.

Record therefore as: **"`Φ(Sel⁽²⁾)=Φ(F)` unconditional modulo
labelled Φ/local inputs (pt_detector); Φ-injectivity on MW /
good-pattern annihilator still conditional on `ker ψ = 0`-strength
input; level-4 known-point saturation and CT on `F` provably do
not supply it (consistency model §5)."** Do not record CT on `F`
or `⟨D₀,D₅⟩` saturation as progress toward the annihilator
pattern beyond the reusable data of §§2–3.

## 8. Labelled inputs / caveats

Not reproved here: `Φ(L₂)` matrix and `L₂` Mumford generators
(vann/selmer transcripts); `Φ(Sel⁽²⁾)=Φ(F)` (pt_detector, modulo
its labels); 2-descent formalism (`α(D₀),α(D₅)` formulas,
`δ(J(ℚ)) ⊂ Sel⁽²⁾`, fake ambient/`F` definition, unit index odd
from kerpsi §3); Coleman formalism (`ℓ` even, `Φ=ℓ/2 mod 2`,
`ℓ/2 mod 4` on `J(ℚ₂)/4`); CT formalism (alternating, MW in
kernel, liftability ⇔ CT-orthogonality); Poitou–Tate duality for
`Sel⁽⁴⁾` (§6.1, design only). Coleman logs are ball-arithmetic
numerics with the validations of §3, not formal certificates.
`K(i)` data are `nfinit`-level (disc, signature, prime
decomposition), unconditional; no `bnfinit(K(i))` was run.

## 9. Reproducibility

`~/workspace/tools/pari-venv/bin/python drafts/h2_c13_level4.py`
(EXIT:0, 25.6 s; output `drafts/h2_c13_level4.out`). Deterministic.
No Lean run, no `bnfcertify`, no push.
