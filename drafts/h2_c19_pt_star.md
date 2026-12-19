# C₁₉ Poitou–Tate detector, mode A — GO: `(★) e₀ ∉ Φ(Sel⁽²⁾)`, in fact `Φ(Sel⁽²⁾) = Φ(F)`

Date: 2026-12-19. No Lean run, no `bnfinit`. Single target
R1.H2.R1.H2, curve `C₁₉` (`X² = 1 + 4(y+…+y³⁷)`, genus 18), route
`h2_alt_descent.md` §3.1 / mode A of `h2_c19_level4.md` §1, analogous
to the C₁₃ success `h2_c13_pt_detector.md`.
Computation: `drafts/h2_c19_pt_star.py`, output
`drafts/h2_c19_pt_star.out` (EXIT:0, 5.1 s, cypari2/PARI 2.17.2,
`nfinit` only).

## 0. Verdict

**GO for mode A.** The detector is a single fundamental unit, with an
unusually simple lift:

```
β = fu1 = −(1/2)z²⁰ − (3/2)z¹⁹ − z − 1   in K = ℚ[z]/(g),
g = z³⁷ + 4(z³⁶+…+1),   Nβ = 1,   β integral, idealfactor(β) empty,
vec2(β) = 010000000000000000010001000101101000000,
λ₀ = Φ⁻¹(e₀) = L2[0]+L2[3]+L2[4]+L2[8]+L2[11]+L2[14]+L2[15]+L2[16]+L2[17],
vec2(λ₀) support levels {39,41,43,47,53,57,59,61,69,71},
(λ₀,β)₂ = −1.
```

Hence `(★) e₀ ∉ Φ(Sel⁽²⁾(J/ℚ))`, unconditional modulo the labelled
inputs in §6 (Coleman `Φ(L₂)` matrix, odd local conditions
`L_p = U_p`, descent formalism). No class-group/unit-group
completeness is used: `β` is verified to be a unit directly, and the
strengthened statement uses only that the 19 elements
`{-1,fu1,…,fu18}` are units.

**Strengthened:** the pairing matrix `pair(L₂, units)` (18×19, `.out`
§6) has **rank 12** and left kernel of dim 6 **equal to the span of
the fake-Selmer `F` L₂-combos**. The same reciprocity argument then
gives, for every `α ∈ Sel⁽²⁾`, `α₂ ⊥` all units, so `α₂` lies in the
`F`-span in `K₂*/K₂*²` and

```
Φ(Sel⁽²⁾) ⊆ Φ(F),   hence Φ(Sel⁽²⁾) = Φ(F)  (dim 6),
U_true = Φ(Sel⁽²⁾)^⊥ = U_F  (dim 12),
```

i.e. the good pattern survives in `Φ(Sel⁽²⁾)^⊥` in full, and every
extra Selmer class is strict modulo `F` (with `h2_c19_pt_detector.md`:
`dim Sel⁽²⁾ = 6 + dim Cl_K[2]`, so `dim ker(loc₂|_Sel) = dim Cl_K[2]`,
i.e. `s = k` in that note's notation). All four bad reps are detected
by single units: `e₀`: `fu1,fu2,fu7,fu8,fu11,fu12,fu14,fu16,fu17`;
`e₀+e₁`, `e₁₇`, `e₁+e₁₇` lists in `.out` §6; `fu1,fu2,fu11,fu12`
detect all four simultaneously.

**NO-GO / not claimed:** mode B is untouched — a saturation
generator `D ∈ J(ℚ)`, `ℓ(D) ∈ 4ℤ₂¹⁸`, `ℓ(D)/4 ≡ e₀ (mod 2)`
(`Φ(δ(D)) = 0`) would still force `c₀ = 0` for all `c ∈ W` while
`Φ(Sel⁽²⁾) = Φ(F)`. So the good-pattern annihilator in `W`, rank
bounds, and GRH removal still need Φ-injectivity on the MW image
`J(ℚ) ∩ 2J(ℚ₂) = 2J(ℚ)` (level4 §1(B), §6–§7), exactly as at C₁₃.
Record as: **"`Φ(Sel⁽²⁾) = Φ(F)`, `(★)` unconditional modulo labelled
Φ/local inputs; annihilator pattern still conditional on
Φ-injectivity on MW (mode B)."**

This corrects the a-priori picture in `h2_c19_pt_detector.md` §4
("PT imposes no restriction on `Φ(ξ)` beyond `ξ₂ ∈ L₂`; every bad
coset is a priori attainable") and the bad-level-2 consistency model
in `h2_c19_level4.md` §5: those used only fake-Selmer test classes
(proved blind, `ψ ≡ 0`) resp. abstract data not including the unit
pairing. Reciprocity against *units* (not fake classes) does restrict
`α₂`: the 19-dim unit space, not the 6-dim `F`, is the right test
space. `ψ ≡ 0` and `dim Sel⁽²⁾ = 6 + dim Cl_K[2]` stand.

## 1. Why a plain unit works at C₁₉ (no 269-type prime)

Labelled local inputs: at every odd bad prime
`p ∈ {433, 467, 22259, 393611657377, 3625…173}`, `L_p = U_p`
(unit norm-square classes; `c19_selmer.out`, all five `True`); at
good odd `p`, `α_p` is a unit class; `Nα` is a rational square.
There is no analogue of C₁₃'s prime 269 where `α_p` can have
valuation, so no `b₁(β) = 0`-type condition is needed: for **any**
global unit `β` and any `α ∈ Sel⁽²⁾`,

- odd `𝔭`: `α, β` both units ⇒ tame symbol `(α,β)_𝔭 = +1`;
- `∞`: `Nα` a square, `[K:ℚ] = 37` odd ⇒ `α > 0` at the real place
  ⇒ `(α,β)_∞ = +1`;
- reciprocity ⇒ `(α₂,β)₂ = +1`.

So `α₂ = λ₀` is impossible once `(λ₀,β)₂ = −1` for one unit `β`,
proving `(★)`; and `α₂` is orthogonal to the whole unit space,
proving the strengthened statement from the rank-12 computation.
This is the `T`-unit detector of `h2_alt_descent.md` §3.1 with
`T = {2}`: units already satisfy its condition (i) (valuation
pattern `0` at every odd `p`).

## 2. `λ₀` and the bad reps

`Φ(L₂)` rows and Mumford `a_j` from
`~/workspace/goormaghtigh-lean/drafts/h2_vann_mod2_c19.out`
(authoritative `.out`, cross-checked in-script; the wrong
`h2_vann_mod2.md` §3 C₁₉ rows not used), `F` L₂-combos likewise.
`L₂` α `vec2` rows recomputed from `a_j^*(z)` (π-adic filtration,
`π = z¹⁹/2`, `vec2` dim 39: valuation + odd levels `≤ 73` + level
74) and matched against `c19_selmer.out` (all 18). Inverting `Φ`:

```
e₀:     combo [0,3,4,8,11,14,15,16,17], λ levels {39,41,43,47,53,57,59,61,69,71}
e₀+e₁:  combo [0,1,2,4,9,13,17],        λ levels {39,47,55,63}
e₁₇:    combo [0,1,3,5,6,8,10,13,14,15,17], λ pure level 73
e₁+e₁₇: combo [0,2,5,6,9,10,11,16,17],  λ levels {41,43,53,55,57,59,61,63,69,71,73}
```

None of the four bad reps lies in `Φ(F)` (rank `Φ(F) = 6`), as known.

## 3. Ramified Hilbert pairing at 2

`nfhilbert` at the totally ramified prime above 2 is prohibitive
(C₁₃ dead-end note), and `idealfactor(A₀)` for the Mumford-alpha
representative `A₀` of `λ₀` is not feasible either (its norm has
~400 digits; not attempted). Instead, as at C₁₃, the pairing matrix
`H` on `vec2` coordinates is built by reciprocity from a global
basis of `K₂*/K₂*²` (dim 39): `{-1,fu1,…,fu18}` (lifts from
`c19_saturation_units.txt`, each verified integral with norm `±1`
and `vec2` matched against `c19_selmer.out`; rank 19), `π`
(norm `−2`, rank 20), and 19 small-norm elements greedily chosen by
increasing `|norm|` from `{1±z^k, 2+z^k, 1+2z^k, Φ_n(z),
Σ_{i<n}z^i, a+bz}` until `vec2` rank 39:

```
−1−z (N=3), Φ₃(z) (13), 1+z² (17), Φ₆(z) (21), 1+z⁴ (113),
−1+z (−149), Φ₁₂(z) (241), Φ₁₀(z) (401), Φ₉(z) (4033),
Φ₁₈(z) (4161), Φ₁₅(z) (4561), Φ₂₀(z) (36121), Φ₂₄(z) (74209),
−2−z, 2+z², 2+z³, 2+z⁴, 2+z⁵, 2+z¹¹  (|N| ≤ 8.4×10¹⁵)
```

Each basis element's odd support is computed by `idealfactor`
(`nfinit` only; 31 registered odd prime ideals, all `(e,f) = (1,1)`,
listed in `.out` §2), and
`(x,y)₂` exponent `= Σ_{v≠2}` exponent`_v` by the tame formula
(explicit uniformizers/unit parts) plus sign at `∞`
(sign = sign of norm, signature `(1,18)`).

Validation (`.out` §3, all asserted): basis pairing matrix `M`
symmetric rank 39; `H` symmetric **rank 39** (nondegenerate, printed
in full; concentrated near the anti-diagonal in levels, as at C₁₃);
`(a,a) = (a,−1)` on all 39 `vec2` basis vectors; projection formula
`(x,b)_{K₂} = (Nx,b)_{ℚ₂}` for all basis `x` and
`b ∈ {2,−1,5,−5,3,−3}`; **product formula:** 120 random global pairs
(formal products of `≤ 8` factors from a 63-element pool including
24 extra small elements not used to build `H`), `e₂` from `H`,
odd/`∞` computed independently from supports: **0 failures**.

## 4. T-unit search

`f(β) := (λ₀,β)₂` exponent via `H`. Stages (`.out` §4):

- **S1 units** `{-1,fu1,…,fu18}`: `f = 1` for
  `fu1,fu2,fu7,fu8,fu11,fu12,fu14,fu16,fu17` (9 single-generator
  detectors already at S1; `f(−1) = 0`).
- **S2 `+π` + rational prime blocks** `β = p`, odd `p ≤ 200`
  (45 primes; valuation pattern `e(p) mod 2`, alt_descent
  condition (i)): `f(π) = 0` and `f(p) = 0` for all 45 — rational
  blocks add nothing, as at C₁₃ (`(λ₀,p)₂ = (Nλ₀,p)_{ℚ₂} = +1`).
- Bad-prime blocks `B_p` (C₁₃ stage S3) not constructed: unnecessary
  since S1 succeeds, and no explicit generator is available without
  `bnfisprincipal` (which would need the 730 s GRH-conditional
  `bnfinit`). Had S1 failed, that failure would have been
  inconclusive, per alt_descent §3.1; it did not fail.

Chosen `β = fu1`: norm `+1` (so `β > 0` at `∞`), simplest lift
(§0), `idealfactor(β)` empty.

## 5. Direct certificate (independent of `H` assembly)

`X` = product of 17 basis elements
(`fu1,fu3,fu7,fu8,fu12,fu13,fu15,fu16,fu17, −1−z, Φ₆(z), 1+z⁴,
Φ₁₂(z), Φ₁₀(z), Φ₉(z), Φ₁₈(z), Φ₂₄(z)`) satisfies
`vec2(X) = λ₀` (asserted), with small norm and known odd support.
`(X,β)₂` recomputed from that support + tame symbols + sign
(`.out` §5): `X` has odd valuation at prime ideals above
`7,19,37,73,109,113,241,401,74209` (and `v=3` above `3`);
`leg_𝔭(β) = 1` exactly above `113, 401, 74209`, `0` elsewhere;
odd exponent sum `= 1`, `∞` exponent `0` (`β > 0`). Hence
`(X,β)₂ = −1` by reciprocity, i.e. `(λ₀,β)₂ = −1` without using `H`.
Consistency: `pair(F,β) = (0,…,0)` via `H`, as reciprocity against
the fake classes requires; `pair(F,units)` is identically zero.

## 6. Labelled inputs / caveats

Not reproved here, used as labelled inputs:

1. Coleman `Φ(L₂)` matrix (`Φ : L₂ ≅ 𝔽₂¹⁸`) and `L₂` Mumford
   generators — vann/selmer transcripts (cross-checked; `vec2`
   rows, `λ₀`, `Φ(F)`, bad reps ∉ `Φ(F)` recomputed).
2. Local conditions: `L_p = U_p` at all five odd bad primes,
   `α_p` a unit class at good odd `p`, `Nα` a square,
   `F ⊆ Sel⁽²⁾` with the stated unit combos / L₂-combos —
   `c19_selmer` transcript / local audit.
3. Hilbert reciprocity, tame-symbol formula, projection formula —
   standard theorems, invoked as such; implementations validated
   as in §3/§5.

`bnfinit` class group / fundamental units are **not** assumed
complete and `bnfinit` is not run: every `fu_i` used is verified to
be a unit directly (`nfinit`-level integrality + norm), basis
elements are verified by `idealfactor` support, and the rank-12
strengthened statement needs only that the 19 test elements are
units. If the proposed units were a proper subgroup of `O_K^*`,
`β = fu1` would still be a valid detector and the rank-12/kernel-`F`
computation would still give `Φ(Sel⁽²⁾) = Φ(F)`.

## 7. What remains

Mode B only (level4 §1(B)/§6/§7): Φ-injectivity on the MW image,
equivalently no liftable extra class with `α₂ = 0` and saturated
log direction `e₀` (or the other bad directions). Level-4 detector
= dual 4-Selmer at `K(i)` scale (level4 §6: NO-GO as a feasible
computation, plus the `2^k` tower). Until mode B is closed, do not
quote the good-pattern annihilator `c ∈ W`, `dim Sel⁽²⁾ = 6`, or
rank bounds as unconditional; `dim Sel⁽²⁾ = 6 + dim Cl_K[2]` and its
GRH label stand, now with all extra classes strict modulo `F`.
Dead-end update: "bad level-2 extra class kills the C₁₉ pattern"
is **closed** (this note); do not retry fake-Selmer PT detectors
(`h2_c19_pt_detector.md`) or known-point saturation / CT on `F`
for mode A (`h2_c19_level4.md` §5 model superseded for mode A).

## 8. Reproducibility

`~/workspace/tools/pari-venv/bin/python drafts/h2_c19_pt_star.py`
in the branch worktree (EXIT:0, 5.1 s; output
`drafts/h2_c19_pt_star.out`). Deterministic except the seeded
product-formula validation (`random.seed(20261219)`, 120 pairs,
0 failures). No Lean run, no `bnfinit`/`bnfcertify`, no push.
