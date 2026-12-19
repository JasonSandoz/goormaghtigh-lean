# C₁₃ Poitou–Tate detector β — GO (partial): `e₀ ∉ Φ(Sel⁽²⁾)`, in fact `Φ(Sel⁽²⁾) = Φ(F)`

Date: 2026-12-19. No Lean run. Single target R1.H2.R1.H2, curve `C₁₃`
(`X² = 1 + 4(y+…+y²⁵)`, genus 12), route ranked GO1 in
`drafts/h2_alt_descent.md` §3.1.
Computation: `drafts/h2_c13_pt_detector.py`, output
`drafts/h2_c13_pt_detector.out` (EXIT:0, 3.9 s, cypari2/PARI 2.17.2,
`~/workspace/tools/pari-venv/bin/python`).

## 0. Verdict

**GO for the detector statement `(★) e₀ ∉ Φ(Sel⁽²⁾(J/ℚ))`, and for the
strengthened statement `Φ(Sel⁽²⁾) = Φ(F)`** (`F` = fake Selmer, dim 3),
unconditional modulo the labelled inputs in §6 (Coleman `Φ(L₂)` matrix,
local conditions `L_p = U_p` / `L₂₆₉`, descent formalism). No
class-group completeness, no `bnfcertify`, no rank bound is used:
`bnfinit`/`bnfisprincipal` are proposers only, and every generator used
is verified from `nfinit`-level data (integrality, norm, valuations).

The detector is a single fundamental unit:

```
β = fu7,  Nβ = 1,  coords₂₆₉(β) = [0,0,0,0],
vec2(β) = 011110000000001010001000100,  (λ₀,β)₂ = −1,
λ₀ = Φ⁻¹(e₀) = L2[6] + L2[9] + L2[10],
vec2(λ₀) = 000000000000001101111000010  (levels 27,29,33,35,37,39,49).
```

Explicitly (`.out` §4),

```
β = −1266/269 z²⁴ − 4040/269 z²³ − 1087/269 z²² − 2394/269 z²¹
    − 3890/269 z²⁰ − 1230/269 z¹⁹ − 8805/538 z¹⁸ − 1257/269 z¹⁷
    − 2214/269 z¹⁶ − 3954/269 z¹⁵ − 1739/538 z¹⁴ − 9157/538 z¹³
    − 1846/269 z¹² − 2429/269 z¹¹ − 3758/269 z¹⁰ − 183/269 z⁹
    − 4443/269 z⁸ − 1942/269 z⁷ − 2628/269 z⁶ − 4022/269 z⁵
    + 144/269 z⁴ − 4631/269 z³ − 1379/269 z² − 2338/269 z − 4693/269
```
in `K = ℚ[z]/(g)`, `g = z²⁵ + 4(z²⁴+…+1)`; verified integral
(integral-basis denominator 1), `idealfactor(β)` empty, so `β` is a unit.

**NO-GO / not claimed:** this does **not** by itself produce a
good-pattern annihilator `c ∈ W` with `c₀` odd, and does not remove the
GRH label from `integral_vanishes`. The companion input is still missing
(§7): Φ-injectivity on the MW image, i.e.
`J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)`. What is eliminated is failure mode (i) of
`h2_alt_descent.md` §1 (extra `ker ψ` Selmer class with `Φ(α) = e₀`) —
indeed every extra Selmer class has `Φ(α) ∈ Φ(F)`. Failure mode (ii)
(extra MW generator `D ∉ 2J(ℚ)` with `ℓ(D) ∈ 4ℤ₂¹²`,
`ℓ(D)/4 ≡ e₀ (mod 2)`) is untouched by any level-2 detector.

## 1. `λ₀ = Φ⁻¹(e₀)`

`Φ(L₂)` rows (12×12 over `𝔽₂`) are taken from
`~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2.out` and cross-checked
against that file in-script (match); `L₂` α `vec2` rows from
`~/workspace/tools/pari/c13_selmer.out` are likewise cross-checked and
**recomputed** here from the Mumford alphas `aⱼ*(z)` (all 12 match,
rank 12). Inverting: `Φ⁻¹(e₀) = L2[6]+L2[9]+L2[10]`, `vec2` support
levels `{27,29,33,35,37,39,49}` (coordinates: `[v_{P₂} mod 2]`, levels
`i` odd `≤ 49` for `1+πⁱ`, `π = z¹³/2`, level 50). The script also
tabulates `Φ⁻¹(eₖ)` for all `k` (e.g. `Φ⁻¹(e₁₀)` is pure level 47,
`Φ⁻¹(e₁₁)` pure level 49). `Φ(F)` has rank 3 and `e₀ ∉ Φ(F)`, as known.
A global representative is available for free:
`A₀ = a₆*(z)·a₉*(z)·a₁₀*(z)` satisfies `vec2(A₀) = λ₀` (verified),
`N(A₀) > 0`, `lift(A₀)` has integer coefficients (`.out` §1).

## 2. Ramified Hilbert pairing at 2

`nfhilbert(nf,·,·,pr2)` did not return within 120 s on the first probe
pair `(π,−1)` (side probe, not in the script), consistent with the
dead-end note. Instead the pairing matrix `H` on `vec2` coordinates
(`K₂*/K₂*²`, dim 27) is built from a global basis
`{−1,fu1..fu12, π, a_{3,1..9}, a_{7,1}, a_{11,1}, a_{13,1}, a_{17,1}}`
(`vec2` rank 27; each `a_{p,i}` verified integral, `|N a_{p,i}| = p^{f}`,
`v_P(a_{p,i}) = 1`, hence `(a_{p,i}) = P` exactly) via reciprocity
`(x,y)₂ = ∏_{v≠2} (x,y)_v⁻¹`, odd places by the tame formula
exponent `v_a v_b·leg_P(−1) + v_b·leg_P(u_a) + v_a·leg_P(u_b)`,
infinity by sign (= sign of norm). This is a proof method, not a fit:
reciprocity is the theorem being invoked, and the basis spans
`K₂*/K₂*²` explicitly.

Validation (`.out` §3, all asserted):

- `H` symmetric, rank 27 (nondegenerate); `M = V H Vᵀ` for the basis
  pairing matrix `M` (also symmetric, rank 27).
- `(a,a) = (a,−1)` on all 27 `vec2` basis vectors.
- Projection formula `(x,b)_{K₂} = (Nx,b)_{ℚ₂}` for all basis `x` and
  `b ∈ {2,−1,5,−5,3,−3}` (rational Hilbert symbol from PARI).
- **Product formula:** 120 random global pairs (formal products of
  ≤8 factors from a 57-element pool including 24 extra prime-ideal
  generators, `π₂₆₉,₁/₂`, and the four bad blocks of §3 — none used to
  build `H`), `e₂` from `H`, odd/inf computed independently from
  factorisations: **0 failures**.

`H` is printed in full in `.out`; it is concentrated near the
anti-diagonal in levels (rows at levels `≥25` have support only at
levels `≤27`), as expected for the `π`-adic filtration.

## 3. β search (T-unit relation search)

Sufficient conditions (`h2_alt_descent.md` §3.1 specialised; proof in §5):
(i) at odd `p ≠ 269`, valuation-parity vector of `β` above `p` is `0` or
`e(p) mod 2`; (ii) at 269, `b₁(β) = 0` (Legendre symbol of the unit part
at the `(e,f)=(1,2)` prime; `L₂₆₉ = span[1,0,0,0]` in `(v₁,b₁,v₂,b₂)`
coords); (iii) `(λ₀,β)₂ = −1`.

Generator pool satisfying (i) by construction, in stages. Per rational
prime `p ≠ 269` the exponent pattern of a `T`-unit `β` satisfying (i)
is forced to be `0` or the odd-`e` pattern, i.e. a **block**
`B_p` = generator of `∏_{e_P odd} P` (verified: integral,
`|N B_p| = p^{Σ_{e odd} f_P}`, valuations exactly the odd-`e` pattern).
Stages: S1 units `{-1,fu1..fu12}`; S2 `+ π, π₂₆₉,₁, π₂₆₉,₂`;
S3 `+` bad blocks for `p ∈ {538073, 1167482317, 3456875449,
140841385373621}`; S4 `+` unramified blocks, odd `p ≤ 200`, `p ≠ 269`
(45 primes).

Results (`.out` §4): the map `β ↦ (b₂₆₉(β), (λ₀,β)₂)` has rank 2 at
every stage; solutions exist already at **S1**, with single-generator
detectors `fu7, fu8, fu9, fu12` (kernel dim 11). S2 adds singles
`π₂₆₉,₁, π₂₆₉,₂`; S3 adds `B_{3456875449}` (`b₂₆₉=0`, `f=1`; the other
bad blocks have `(b₂₆₉,f) = (1,0),(0,0),(1,1)`). S4 adds nothing:
for unramified `p` the block ideal is `(p)` itself and the verified
generator equals `p` for 45/45 primes, with `b₂₆₉(p)=0` and
`(λ₀,p)₂ = (Nλ₀,p)_{ℚ₂} = +1` since `Nλ₀` is a square. (Nuance vs the
§3.1 heuristic in `h2_alt_descent.md`: the net `+1` dimension per new
prime in `B_T` is the rational prime itself, which pairs trivially with
the norm-square class `λ₀`; genuinely new directions come only from
ramified blocks, `π₂₆₉`, and `Cl_K[2]` relations among nonprincipal
prime ideals. The pool is not claimed to exhaust the ambient — had the
search failed it would have been inconclusive, per §3.1. It did not
fail: the detector is already a unit.)

Chosen `β = fu7`: cleanest single (`Nβ=1`, `β>0` at the real place,
`coords₂₆₉(β)=[0,0,0,0]`, `vec2(β)` above, `(λ₀,β)₂=−1` via `H`).

## 4. Direct certificate check (independent of `H`)

`(A₀,β)₂` recomputed from `idealfactor(A₀)` + tame symbols + sign
(`.out` §5): `(A₀)` is a product of 11 distinct degree-1 prime ideals,
exponent 1 each, above
`23, 23, 379, 1873, 55061, 8912269, 31702193, 83493663553,
506705549593, 31400387104297, 34192831326419`.
`leg_P(β) = 1` at exactly five of them (both primes above 23,
31702193, 83493663553, 34192831326419), `0` at the other six; odd
exponent sum `= 1`, infinity exponent `0` (both `A₀,β > 0`). Hence
`(A₀,β)₂ = −1` by reciprocity, and `vec2(A₀)=λ₀` gives
`(λ₀,β)₂ = −1` without using `H`. Consistency: `pair(F,β) = (0,0,0)`
via `H`, as reciprocity against the fake Selmer classes requires.

## 5. Why β excludes `e₀` (and more)

Let `α ∈ Sel⁽²⁾`. Labelled local inputs: `α_p ∈ L_p = U_p` at odd bad
`p ≠ 269` (unit norm-square class), `α_p` a unit class at good odd `p`,
`α₂₆₉ ∈ span[1,0,0,0]`, `Nα` a rational square. For any `β` satisfying
(i)–(ii) of §3: at odd `p ≠ 269`, tame formula with `α` represented by
a unit gives `(α,β)_p = +1` (if `β` has valuation pattern `e mod 2`,
the exponent is `Σ_P e_P·leg_P(α)`-type term killed by the norm-square
condition on `α ∈ U_p`; for unit `β` it is `0` outright — the chosen
`β=fu7` is a unit, so this is immediate); at 269, `α` coords
`[0,0,0,0]` or `[1,0,0,0]` and `β` unit with `b₁(β)=0` give
`(α,β)₂₆₉ = +1` by the tame formula at the two primes; at `∞`,
`Nα` a square and `[K:ℚ]=25` odd give `α > 0` at the real place, so
`(α,β)_∞ = +1`. Reciprocity then forces `(α₂,β)₂ = +1`.

With `β = fu7`: `α₂ = λ₀` would give `(λ₀,β)₂ = −1`, contradiction.
Hence `e₀ = Φ(λ₀) ∉ Φ(Sel⁽²⁾)`. ∎ (modulo §6 labels)

**Strengthened:** let `B₀` = unit combos with `b₂₆₉ = 0`
(dim 12 in `K₂*/K₂*²`). By the same argument every `α ∈ Sel⁽²⁾` has
`α₂ ⊥ B₀` under `H`. The pairing matrix `pair(L₂,B₀)` (12×12, printed
in `.out` §6) has **rank 9**, left kernel dim 3, and the left kernel
equals the span of the three fake-Selmer `L₂`-combos
(rank of combined set `= 3`). Hence `α₂` lies in the `F`-span in
`K₂*/K₂*²` and

```
Φ(Sel⁽²⁾) ⊆ Φ(F),   hence Φ(Sel⁽²⁾) = Φ(F)  (dim 3),
```

modulo the same labels (and `F ⊆ Sel⁽²⁾` for equality). Enlarging the
β-space to the S3 pool (dim 15) gives the same rank 9 / kernel 3, as it
must. So no extra `ker ψ` Selmer class can move `Φ(Sel⁽²⁾)` at all —
failure mode (i) is eliminated in full, not just for `e₀`.

## 6. Labelled inputs / caveats

Not reproved here, used as labelled inputs:

1. Coleman `Φ(L₂)` matrix (rank 12, `Φ` an isomorphism `L₂ → 𝔽₂¹²`)
   and Mumford `L₂` generators — `h2_vann_mod2.out` / `c13_selmer.out`
   transcripts (cross-checked and partially recomputed: `vec2` rows,
   `A₀`, `Φ(F)`, `e₀ ∉ Φ(F)`).
2. Local conditions: `L_p = U_p` at odd bad `p ≠ 269`,
   `L₂₆₉ = span[1,0,0,0]`, Selmer `α` local conditions + norm-square,
   `F ⊆ Sel⁽²⁾` with the stated basis — `c13_selmer` transcript /
   local audit.
3. Hilbert reciprocity, tame-symbol formula, projection formula —
   standard theorems, invoked as such; implementations validated as
   in §2/§4.

`bnfinit` class group / fundamental units are **not** assumed complete:
`fu7` is verified to be a unit directly; basis/block generators are
verified by norm + valuation + integrality. If the proposed units were
a proper subgroup of `O_K^*`, `β=fu7` would still be a valid detector.

## 7. Companion caveat (what remains for the annihilator)

Detector success gives a good-pattern vector in `Φ(Sel⁽²⁾)^⊥ = Φ(F)^⊥`
(e.g. the known `c mod 2 = [1,0,…,0,1,1]`), but the annihilator lattice
satisfies only `W ⊆ Φ(J(ℚ)/2)^⊥`, with `W^⊥ = Φ(J(ℚ)/2)` iff `Φ` is
injective on the MW image iff `J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)`
(`h2_alt_descent.md` §1, §3.1 companion). An extra generator
`D ∉ 2J(ℚ)` with `ℓ(D) ∈ 4ℤ₂¹²` and `ℓ(D)/4 ≡ e₀ (mod 2)` would force
`c₀ = 0` for all `c ∈ W` while `e₀ ∉ Φ(Sel⁽²⁾)`; no level-2 detector
excludes this, since the offending class is locally trivial at 2.
Record therefore as: **"`e₀ ∉ Φ(Sel⁽²⁾)` and `Φ(Sel⁽²⁾)=Φ(F)`
unconditional modulo labelled Φ/local inputs; annihilator pattern
still conditional on Φ-injectivity on MW"** — not as GRH removal.
With the companion (and the `c₀`-odd disk pattern for `v₂(y) ≥ 2`,
§3.2 of the alt-descent note), the branch-B `C₁₃` annihilator input
would follow modulo the Coleman/descent formalism labels.

## 8. Reproducibility

`~/workspace/tools/pari-venv/bin/python drafts/h2_c13_pt_detector.py`
(EXIT:0, 3.9 s; output `drafts/h2_c13_pt_detector.out`). Deterministic
except the seeded product-formula validation (`random.seed(20261219)`,
120 pairs, 0 failures). No Lean run, no `bnfcertify`, no push.
