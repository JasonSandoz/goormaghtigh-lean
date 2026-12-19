# C₁₉ direct Φ(extra)/V_ann, level 4 — NO-GO for known-point saturation / Cassels–Tate on `F`; level-4 detector = dual 4-Selmer, `K(i)`-scale

Date: 2026-12-19. No Lean run. Single target R1.H2.R1.H2, curve `C₁₉`
(`X² = 1 + 4(y+…+y³⁷)`, genus 18), companion to
`drafts/h2_c19_pt_detector.md` (which proves `ψ ≡ 0`,
`dim Sel⁽²⁾ = 6 + dim Cl_K[2]`, and: the good pattern in
`Φ(Sel⁽²⁾)^⊥` survives iff `Φ(extra)` avoids the 4 bad cosets
`e₀, e₀+e₁, e₁₇, e₁+e₁₇ mod Φ(F)`).
Computation: `drafts/h2_c19_level4.py`, output
`drafts/h2_c19_level4.out` (EXIT:0, 69 s, cypari2/PARI 2.17.2 +
Coleman Frobenius machinery of
`~/workspace/goormaghtigh-lean/drafts/h2_c13_coleman.py`;
`nfinit` only, no `bnfinit`, no class-group completeness anywhere).

## 0. Verdict

**NO-GO** for deciding `Φ(extra)` / the annihilator pattern by any of:
2-adic log saturation of the known points `D₀,D₅,D₇`, Cassels–Tate
pairing on the fake Selmer group `F`, or any argument using only
level-2 data (`Φ(F)`, `ψ=0`, the 4 bad cosets) plus the known logs.
This is not a failure of search effort: §5 gives explicit abstract
models with identical `F`, `Φ(F)`, known-point logs mod 8, and
identical Cassels–Tate matrix on `F` (both the rank-2 and the rank-0
possibility), in which the pattern respectively survives, dies by a
bad level-2 extra class (`Φ(extra)=e₀`, extra class in the MW image),
and dies by a bad saturation generator
(`D∈J(ℚ)`, `ℓ(D)∈4ℤ₂¹⁸`, `ℓ(D)/4≡e₀ (mod 2)`, `Φ(δ(D))=0`).
All models are parity-consistent (`dim Ш[2]` even, CT rank
`= dim Ш[2]`). The inputs are subgroup data; the bad classes live
exactly in the quotient they cannot see.

**Design (GO as a specification, NO-GO as a feasible computation):**
a level-4 Poitou–Tate detector is an element `η` of the dual
4-Selmer group with prescribed local behaviour at 2 (§6). By
Poitou–Tate duality its existence is *equivalent* to the statement
to be proved for the prescribed local class, and searching for it
is computing (dual) 4-Selmer — a class/unit problem in at least the
`μ₄`-coefficient field `K(i)` (degree 74, unit rank 36,
`log|disc| = 406.93`, Minkowski bound `2.77×10⁶¹`, vs `K`:
190.30 / `2.12×10²⁸`; `.out` §6), with no explicit fake-4-Selmer
algebra or quartic Hilbert-symbol implementation available at
genus 18. Even a successful level-4 `e₀` detector would not finish
the job: a primitive bad generator at level `2^k`, `k ≥ 3`
(`ℓ(D) ∈ 8ℤ₂¹⁸`, saturated log direction `e₀`) is invisible at
level 4 as well (§6.3), and the level-2 failure mode
(`Φ(extra)` in a bad coset) is a separate target (§1).

What *is* newly computed and reusable (§§2–4):
`δ(D₀),δ(D₅),δ(D₇) ∈ F` certified by explicit
`α(Dᵢ) = uᵢ·βᵢ²` (in particular the primes above 11 and 43 occurring
in `(α(D₅)), (α(D₇))` are principal), with `F`-coordinates
`[1,0,1,0,0,0]`, `[1,1,0,0,1,1]`, `[0,0,0,0,1,1]`;
`ℓ(D₀),ℓ(D₅),ℓ(D₇) mod 8` and level-4 vectors `ℓ/2 mod 4`;
`⟨D₀,D₅,D₇⟩` is 2- and 4-saturated in `J(ℚ₂)` (hence in `J(ℚ)`);
CT on `F` has rank 0 or 2 (8 alternating matrices have the known
span in their kernel: 1 of rank 0, 7 of rank 2). None of these
constrains an extra class.

## 1. Reformulation: two failure modes, and `Φ(Sel)` vs `W`

Labelled formalism (same status as pt_detector): Coleman log
`ℓ : J(ℚ₂) → 2ℤ₂¹⁸`, `Φ(α) = ℓ(D_α)/2 mod 2` an isomorphism
`L₂ ≅ J(ℚ₂)/2J(ℚ₂) → 𝔽₂¹⁸`; `δ : J(ℚ)/2J(ℚ) → Sel⁽²⁾`;
`F ⊆ Sel⁽²⁾` fake Selmer, `dim F = 6`, `Φ|_F` injective;
`W` = mod-2 reduction of the saturated annihilator lattice
`V_ann ∩ ℤ₂¹⁸`, `dim W^⊥ = rank J(ℚ)`,
`Φ(J(ℚ)/2J(ℚ)) ⊆ W^⊥`, equality iff `Φ` is injective on the MW
image iff `J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)`. Also `ℓ/2 mod 4` is well-defined
on `J(ℚ₂)/4J(ℚ₂)` and reduces mod 2 to `Φ`.

The pt_detector criterion concerns `U_true = Φ(Sel⁽²⁾)^⊥`: the good
pattern there dies iff `Φ(extra)` hits a bad coset. For `V_ann`
itself the criterion is weaker and splits in two:

- **(A) Level-2 extra MW class.** `e₀ ∈ Φ(J(ℚ)/2)` — necessarily via
  an extra class, since `e₀ ∉ Φ(F)` — forces `c₀=0` for all `c∈W`.
  A bad *Selmer* class that lies in `Ш[2]` kills the pattern in
  `U_true` but not in `W`; `Φ(extra)` alone, without knowing
  MW-vs-`Ш`, does not decide `W`.
- **(B) Saturation generator.** `D∈J(ℚ)`, `D∉2J(ℚ)`,
  `ℓ(D)∈4ℤ₂¹⁸`, `ℓ(D)/4≡e₀ (mod 2)`. Then `Φ(δ(D))=0`, so
  `α:=δ(D)` is locally trivial at 2 (`α₂=0` in `L₂`), `α∉F`
  (`Φ|_F` injective), i.e. `α` is a genuinely extra class — by
  `ψ=0`, a `Cl_K[2]` class — and `α` lifts to 4-descent:
  `δ₄(D)∈Sel⁽⁴⁾` maps to `α`, with local class at 2 the order-2
  element `τ` with `ℓ(τ)/2≡2e₀ (mod 4)`. Equivalently `α` is
  CT-orthogonal to all of `Sel⁽²⁾`. Yet `Φ(Sel⁽²⁾)` can equal
  `Φ(F)` in this case (§5): the pattern survives in `U_true` and
  still dies in `W`.

Excluding (A) is the level-2 detector target `(★) e₀∉Φ(Sel⁽²⁾)`
(`h2_alt_descent.md` §3.1: a `T`-unit `β` detector, *not* the
fake-Selmer test classes proved blind in pt_detector — that search
remains GO-partial and is not ruled out here). Excluding (B) is the
level-4 companion. Neither is supplied by known points or CT on `F`.

## 2. Known points in `F`, certified: `α(Dᵢ) = uᵢβᵢ²`

`D₀=[(0,1)−∞]`, `α(D₀)=−z`;
`D₅=[Σ_{ζ⁵=1,ζ≠1}(ζ,−(2ζ+1))−4∞]`, `α(D₅)=1+z+z²+z³+z⁴`;
`D₇=[Σ_{ζ⁷=1,ζ≠1}(ζ,−(2ζ+1))−6∞]`, `α(D₇)=1+z+…+z⁶`
(`h2_branchB_rank.md` §2; `a=Φ₅,Φ₇`, `X=−(2y+1)`, i.e. `x=−y−1`).
Computed (`.out` §2, `nfinit` only; `fu` lifts are proposals from
`c19_saturation_units.txt`, verified by norms and the square checks):

```
D0: N(α)=4,    (α)=𝔭₂²          F-coords [1,0,1,0,0,0]
    u = fu6·fu11·fu14,          α/u = β², N(β)=2
    Φ(D0) = [1,1,0,0,0,0,0,0,0,0,0,0,0,1,1,0,0,1]
D5: N(α)=121,  (α)=𝔭₁₁²  (e,f)=(1,1)   F-coords [1,1,0,0,1,1]
    u = −fu2·fu5·fu11·fu12·fu17·fu18,  α/u = β², N(β)=11
    Φ(D5) = [1,1,1,0,0,0,0,1,0,0,1,0,1,0,1,1,0,0]
D7: N(α)=1849, (α)=𝔭₄₃²  (e,f)=(1,1)   F-coords [0,0,0,0,1,1]
    u = fu2·fu4·fu5·fu10·fu17·fu18,    α/u = β², N(β)=−43
    Φ(D7) = [1,1,0,1,0,0,0,0,0,0,0,1,1,0,1,1,0,0]
```

`β` is produced by `nfeltissquare` and verified by exact squaring
(`β²=α/u` asserted in PARI; integral-basis coefficients up to
`2.2×10⁷`, not printed). Since `u` is a norm-+1 unit combo in the
fake ambient (units mod squares spanned by `{-1,fu1..fu18}`,
2-saturation) and MW classes satisfy all Selmer local conditions,
`δ(Dᵢ)∈F`, identified by the `F`-coordinates above via `Φ`
injectivity on `F`. In particular `𝔭₁₁=(β)` and `𝔭₄₃=(β)` are
principal — this was not automatic: a priori `δ(D₅),δ(D₇)` could
have had a strict extra component, and `Φ`-membership alone would
not have excluded it. `rank Φ(D₀,D₅,D₇)=3`, and adjoining any bad
rep raises the rank to 4 (`.out` §2). The known MW span is a
3-dimensional subspace of the 6-dimensional `F`; three fake
dimensions are not accounted for by known points.

## 3. Level-4 logs of `D₀,D₅,D₇` and saturation of the known span

Coleman logs mod 8 (`.out` §3; `ℓ(D₀)=L`, `ℓ(D₅),ℓ(D₇)` by
degree-4/6 Mumford divisors `a=Φ₅(y),Φ₇(y)`, `b=−1−y` exactly,
generalised `mumford_ell`; stable mod 8 under series cap/truncation
(320, trunc 220 vs 320; cap 480, trunc 320); `ℓ/2 mod 2` matches
`Φ(Dᵢ)` from §2 for all three — independent cross-validation).
**Warning:** `ℓ(D₅),ℓ(D₇) mod 16` are *not* stable across caps
(cap 480 shifts several coordinates by 8); do not quote
`ℓ/2 mod 8` for `D₅,D₇` from the cap-320 run. Only mod 8 is claimed.

```
ℓ(D0) mod 8 = [6,6,4,4,0,0,4,4,4,0,0,0,4,6,2,4,4,6]
ℓ(D0)/2 mod 4 = [3,3,2,2,0,0,2,2,2,0,0,0,2,3,1,2,2,3]
ℓ(D5) mod 8 = [6,2,6,0,0,4,4,6,4,4,2,0,6,0,2,6,4,4]
ℓ(D5)/2 mod 4 = [3,1,3,0,0,2,2,3,2,2,1,0,3,0,1,3,2,2]
ℓ(D7) mod 8 = [2,6,4,2,4,4,4,4,4,4,0,6,2,4,6,6,0,0]
ℓ(D7)/2 mod 4 = [1,3,2,1,2,2,2,2,2,2,0,3,1,2,3,3,0,0]
```

Saturation inside the known span (`.out` §3, asserted by
enumeration): `n₀D₀+n₅D₅+n₇D₇` has `ℓ∈4ℤ₂¹⁸` only for
`n≡0 (mod 2)`, and `ℓ∈8ℤ₂¹⁸` only for `n≡0 (mod 4)`. Via `ℓ/2`
detecting `J(ℚ₂)/2` resp. `/4`: `⟨D₀,D₅,D₇⟩` is 2-saturated and
4-saturated in `J(ℚ₂)`, hence in `J(ℚ)`. This is the complete
content of "2-adic log saturation of known points": it saturates
the span and says nothing about generators outside it. The
annihilator of `Φ(known)` mod 2 has dim 15 (vs `dim U_F=12`) and
contains good-pattern vectors; the explicit good
`c*=[1,0,1,1,0,1,0,…,0,1]∈U_F` even lifts mod 4 annihilating the
known points (`c≡[3,0,1,1,0,1,0,…,0,1] (mod 4)`,
`c·ℓ(Dᵢ)/2≡0 (mod 4)`, `.out` §3) — no level-4 obstruction from
known points. And `2·(bad rep) ∉ span_{ℤ/4}{ℓ(Dᵢ)/2, 2Φ(F)}` for
all four bad reps: the level-4 local class of a bad generator
would be genuinely new, not a combination of known/fake data.

## 4. Cassels–Tate on `F`: rank 0 or 2, and it cannot decide

CT pairing on `Sel⁽²⁾` is alternating with MW image in its kernel
(labelled standard formalism). By §2 the kernel of the restriction
to `F` (dim 6) contains the known span (dim 3). Enumeration
(`.out` §4): exactly 8 alternating `6×6` forms over `𝔽₂` have the
known span in their kernel — 1 of rank 0, 7 of rank 2. So, unlike
`C₁₃` (where CT on `F` is forced to vanish), computing CT on `F`
here would return genuine information *conditional on `k=0`*:
rank 2 ↔ (`rank=4`, `dim Ш[2]=2`), rank 0 ↔ (`rank=6`, `Ш[2]=0`)
in the GRH scenario. But with `k=dim Cl_K[2]` unknown it decides
nothing about the pattern: §5 exhibits, for *each* of the two
possible CT|_F outcomes, models with that exact CT|_F matrix in
which the pattern survives and models in which it dies (both
failure modes). The reason is structural: CT values of fake classes
against extra classes, and the extra component of the MW image,
are exactly the unknowns; a bad MW extra class is CT-orthogonal to
everything, so CT on `F` cannot see it, and CT-orthogonality of a
fake class (liftability to `Sel⁽⁴⁾`) is obstructed only by pairing
with classes outside `F`.

## 5. Consistency models: the computed data cannot exclude a bad extra

Abstract models (`.out` §5, all linear-algebra checks asserted).
Common data: `F`, `Φ(F)`, known span with logs as in §3,
`ψ=0` shape `Sel=F⊕E`, `dim E=k`. `W^⊥` is spanned by `Φ` of the
MW classes in `F` plus `Φ(extra)` (mode A) resp. the saturation
vector `e₀` (mode B).

```
survive, CT|_F rank 2:  k=0, dimSel=6, rank=4 (known + 1 fake MW),
  dim Ш[2]=2, CT rank 2, dim W^⊥=4, e0∉W^⊥, c*∈W
bad saturation, same CT|_F matrix:
  k=1, dimSel=7, rank=5 (known + 1 fake MW + D_bad, ℓ=4e0),
  dim Ш[2]=2, CT rank 2, dim W^⊥=5, e0∈W^⊥, all c∈W have c0=0
bad level-2, same CT|_F matrix:
  k=1, dimSel=7, rank=5 (known + 1 fake MW + extra MW, Φ=e0),
  dim Ш[2]=2, CT rank 2, dim W^⊥=5, e0∈W^⊥
survive, CT|_F = 0:     k=0, dimSel=6, rank=6 (MW image = F),
  dim Ш[2]=0, CT=0, dim W^⊥=6, e0∉W^⊥, c*∈W
bad saturation, CT|_F = 0:
  k=2, dimSel=8, rank=6 (known + 2 fake MW + D_bad),
  dim Ш[2]=2, CT rank 2 with CT|_F=0, dim W^⊥=6, e0∈W^⊥
```

These models are not claimed to occur for `C₁₉` — under GRH none
of the bad ones do (`k=0`). They prove that *no* argument from
{`Φ(F)`, bad cosets, `ψ=0`, known-point logs/saturation, CT on `F`
— even with its exact matrix computed} can decide `Φ(extra)` or
the pattern: a genuinely global input about extra classes is
necessary, of the same nature as the `Cl_K[2]` input it was meant
to replace. Note the bad-saturation model has
`Φ(Sel⁽²⁾)=Φ(F)`: even a successful level-2 detector `(★)` would
leave mode (B) untouched, exactly as at `C₁₃`.

## 6. Level-4 detector design, and why it is not feasible here

### 6.1 Specification

Let `Sel⁽⁴⁾` be the 4-Selmer group (local conditions
`im(J(ℚ_p)/4J(ℚ_p))` at all `p`) and `Sel⁽⁴⁾,∨` the dual Selmer
group for `J[4]` under the Weil pairing (principal polarization:
dual variety is `J` itself). A level-4 `e₀` detector is
`η∈Sel⁽⁴⁾,∨` whose local Tate pairing at 2 with the prescribed
class `τ` of §1(B) (`ℓ(τ)/2≡2e₀ mod 4`) is nonzero. If a bad
saturation generator existed, `δ₄(D)∈Sel⁽⁴⁾` with `δ₄(D)₂=τ`;
Poitou–Tate orthogonality would give
`0 = Σ_v ⟨δ₄(D)_v,η_v⟩_v = ⟨τ,η₂⟩₂ ≠ 0`, contradiction. This is
the exact analogue of the level-2 `T`-unit detector `β`, with
`K*/K*²` Hilbert symbols replaced by `J[4]` Tate pairings. The
same design with `τ` replaced by the level-4 lifts of the other
bad reps targets the full exact-3 pattern.

### 6.2 Cost / obstruction

- By Poitou–Tate duality, such `η` exists iff
  `τ∉loc₂(Sel⁽⁴⁾)` (modulo the usual finite-`Ш` caveats). So the
  detector is not a shortcut around 4-Selmer: finding `η` *is*
  computing dual 4-Selmer, i.e. 4-descent on a genus-18 Jacobian.
  There is no Magma/PARI 4-descent at genus 18 (genus ≤ 2 in
  general), and no explicit fake-4-Selmer algebra in the drafts:
  level 2 worked because `H¹(ℚ,J[2])` has the concrete model
  `K(S,2)⊂K*/K*²`; for `J[4]` the theta-group/Heisenberg model
  has no comparably explicit `S`-unit description implemented or
  derived here.
- Minimal coefficient field: `μ₄` coefficients force at least
  `K(i)`. Computed (`.out` §6, `nfinit` only): degree 74,
  signature `(0,37)`, unit rank 36, `log₁₀|disc|=176.7287`,
  `log|disc|=406.93` (vs `K`: 190.30), Minkowski bound
  `10^61.44 = 2.77×10⁶¹` (vs `K`: `2.12×10²⁸`, already the
  `bnfcertify` dead end). Prime ideals of `K(i)` above
  `S={2,433,467,22259,393611657377,3625…173}`: counts
  `1,14,6,8,12,10` (51 total; `(e,f)` lists in `.out`; above 2:
  single prime, `(e,f)=(74,1)`, totally ramified). A fake ambient
  of `S`-units in `K(i)` mod squares would have dimension
  `≈36+1+51=88` before norm/local conditions, and its unit group
  is unknown (`bnfinit` at degree 74, unit rank 36, is not a
  feasible proposer — degree 37 already took ~730 s GRH-conditional;
  explicit units from `K` give only the embedded rank-18 subgroup).
  A quartic norm-residue symbol at the totally ramified prime
  above 2 is likewise not implemented. Expected analogue of the
  pt_detector reciprocity blindness (labelled heuristic, not used
  in the NO-GO): test classes from a fake level-4 ambient (global
  units) would pair trivially with extra ideal-class-type classes
  by the same tame-symbol/reciprocity mechanism that forced
  `ψ≡0`; a detector must be a genuine dual-Selmer/`T`-unit object,
  and failure of a search in an explicit sub-ambient would be
  inconclusive, exactly as in `h2_alt_descent.md` §3.1.
- Relation-search analogue: at level 2 the detector ambient is
  the *known* unit group of `K` (2-saturated, certified) enlarged
  by `T`-units. At level 4 the corresponding ambient is unknown
  in the same way `Cl_K[2]` is unknown, but in a field twice the
  degree with Minkowski bound `10³³` times larger. Not attempted;
  recording as design + cost, not as a dead end for the statement
  itself.

### 6.3 The tower: level 4 alone does not give Φ-injectivity

Even a successful detector for `τ` excludes only bad generators
with `ℓ(D)/4≡e₀ (mod 2)` exactly. A primitive generator with
`ℓ(D)∈8ℤ₂¹⁸` and saturated log direction `e₀` also forces
`c₀=0` for all `c∈W`, has `α=δ(D)` locally trivial at 2 and
liftable to `Sel⁽⁴⁾`, but `δ₄(D)₂=0` in `J(ℚ₂)/4`, so every
level-4 local pairing at 2 vanishes on it. Excluding it needs a
level-8 detector, and so on: no a priori bound on the level. The
single statement closing mode (B) is full Φ-injectivity
`J(ℚ)∩2J(ℚ₂)=2J(ℚ)`, equivalently no nonzero liftable
`α∈Sel⁽²⁾` with `α₂=0` — a global `Cl_K[2]`/rank statement, not
a finite-level local detector.

## 7. What would actually close it

Any one of (all currently GRH-labelled or infeasible): (a)
`Cl_K[2]=0` (Minkowski `2.12×10²⁸`, `bnfcertify` dead end);
(b) level-2 detector `(★)` for the bad cosets *plus*
Φ-injectivity on MW (mode A + mode B separately);
(c) rank determination with saturated MW generators spanning a
finite-index subgroup (finding more generators alone leaves a
possible bad extra generator, §5); (d) dual-4-Selmer detectors at
every level `2^k` (§6, infeasible + infinite tower);
(e) a different global input bounding `Cl_K[2]` targeted at
liftable locally-trivial classes — no such targeted formulation
is known here, because liftability is a `Sel⁽⁴⁾` condition, not a
condition in `K*/K*²`.

Record therefore as: **"pattern survival / good-pattern annihilator
for `C₁₉` still conditional on `Cl_K[2]=0`-strength input
(pt_detector); known-point saturation, CT on `F`, and level-2 data
provably do not supply it (consistency models §5); level-4 detector
is a dual-4-Selmer object at `K(i)` scale (§6)."** Do not record
CT on `F` or `⟨D₀,D₅,D₇⟩` saturation as progress toward the
annihilator pattern beyond the reusable data of §§2–3. The
level-2 `T`-unit detector search for `(★)` (`h2_alt_descent.md`
§3.1) remains the only GO-partial route identified; it addresses
mode (A) only.

## 8. Labelled inputs / caveats

Not reproved here: `Φ(F)` matrix and `L₂` Mumford generators
(vann/selmer transcripts, `.out` rows cross-checked);
`ψ≡0`, `dim Sel⁽²⁾=6+dim Cl_K[2]`, bad-coset criterion
(pt_detector, modulo its labels); 2-descent formalism
(`α(Dᵢ)` formulas, `δ(J(ℚ))⊂Sel⁽²⁾`, fake ambient/`F` definition,
units mod squares spanned by `-1,fu1..fu18` from 2-saturation);
Coleman formalism (`ℓ` even, `Φ=ℓ/2 mod 2`, `ℓ/2 mod 4` on
`J(ℚ₂)/4`); CT formalism (alternating, MW in kernel, liftability
⇔ CT-orthogonality); Poitou–Tate duality for `Sel⁽⁴⁾` (§6.1,
design only). Coleman logs are ball-arithmetic numerics with the
validations of §3, not formal certificates; `ℓ(D₅),ℓ(D₇)` are
claimed mod 8 only. `K(i)` data are `nfinit`-level (disc,
signature, prime decomposition), unconditional; no
`bnfinit(K(i))` was run. The `α(Dᵢ)=uᵢβᵢ²` certificates are exact
PARI arithmetic (`nfinit` only) given the `fu` lifts as explicit
elements; their being units is verified by norm, and spanning
units mod squares is the labelled 2-saturation input.

## 9. Reproducibility

`~/workspace/tools/pari-venv/bin/python drafts/h2_c19_level4.py`
in the branch worktree (EXIT:0, 69 s; output
`drafts/h2_c19_level4.out`). Deterministic. No Lean run, no
`bnfcertify`, no push.
