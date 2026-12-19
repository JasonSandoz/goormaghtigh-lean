# C7 V3 supply — one-sided Selmer/descent bridge, certificate plan

Date 2026-12-19 (wave 12). **No Lean run** (serialized check owed,
staging/risks in draft footer). Draft:
`drafts/h2_wave12_c7_v3.lean.txt` (448 lines, no `sorry`, no
`: True` fields, imports only `h2_c7_selmer_cert`).
Context: OBLIGATIONS rows 26/29/32, assembly v14 (EXIT:0 conditional,
3 literal / 34 atomic, C7 = 5 atomic no GRH), `h2_c7_vanishes_cert`
(EXIT:0 wave4), `h2_c7_selmer_cert` (EXIT:0 wave3),
`h2_c7_bridge_discharge` (EXIT:0 wave4), `h2_c7_bridge_data.md/.out`
(all checks passed, Python/PARI), `h2_c7_vanishes_design.md`,
blocker synthesis §4.3/§4.5. Leaf OPEN; this is a shrink/decomposition
of the V3 supply route, **not a discharge** of any v14 field.
`dim Sel⁽²⁾(J/ℚ) = 1`, rank 1, Sha[2] = 0 are unconditional
computations (`bnfcertify = 1`, `h_K = 1`); **no GRH anywhere in C7**.

## 1. The shrink: V3 needs only the necessity direction

V3 (`C7VanishesCert.rank_one_relation`) is an upper-bound statement:
every point class is rationally proportional to `D₀` up to torsion.
The existing G1–G7 route proves strictly more than V3 consumes.
Deleted from the supply interface (draft `DescentCoordBridge`):

| deleted | why V3 doesn't need it |
|---|---|
| `coord_surjective` (hardest old field) | never construct a Selmer class from coordinates; existence of the two classes comes from `delta 0`, `delta D0` |
| G1 `range_eq` | same: no `α ↦ Sel` construction |
| `selmer_dim`, `dim_eq_one_of_two`, `rank`, `rank_le_selmer`, `rank_ge_one` | no numeral is formed; `delta_D0 : coord (delta D0) = basisCoord` replaces `rank_ge_one`/`classOf_point` |
| G4 `L_p = U_p`, `dim L_p = s_p − 1` | only `L_p ⊆ U_p` (odd `p`) is consumed |
| G5 `dim L₂ = 6` equality | only `L₂ ⊆ ker(rows)` (via `dim L₂ ≤ 6` or direct inclusion) |
| saturation / generator / torsion triviality | already avoided by V3's existential `n` + torsion term (vanishes design §2); unchanged |

What remains labelled (bridge fields): `coord` + `coord_injective`
(G1+G2+G3), `coord_local` necessity rows (G1+G4+G5 one-sided),
`delta` + `delta_add` + `delta_eq_zero_iff` (G6 descent exactness),
`delta_D0` (G5/G6 α-formula; finite part checked), plus §3's generic
`MWRelationLemma` + `FiniteGen J` (G6b). Derived in the draft from
the checked `finite_kernel` alone: `coord_eq_zero_or_basis`,
`selmer_at_most_two` (`|Sel| ≤ 2` pigeonhole),
`selmer_two_elements_of_bridge` (exactly two classes, existence via
`delta` not surjectivity), `delta_coord_zero_or_basis`
(`J/2J` spanned by `D₀` in coordinates), and
`rank_one_relation_of_bridge` (V3 shape for every `q : J`;
`q := pt x y` is the v14 field verbatim, curve equation unused).

**Finite generation is essential and was previously implicit.**
`J = ℚ ⊕ ℤ`, `D0 = (0,1)`, `delta` = projection mod 2 satisfies
every bridge field, but `q = (1,0)` admits no relation
`n • q = m • D0 + T`. So "rank ≤ 1 ⇒ V3" hides MW finite generation
+ f.g.-abelian structure theory; the draft names it
(`MWRelationLemma`, curve-independent) instead of folding it into a
rank numeral. Conversely the lemma's antecedents are exactly the
bridge fields, so it cannot smuggle curve content: discharge =
(i) MW finite generation of `J(ℚ)` (labelled, no Jacobian in
Mathlib), (ii) generic lemma "`J` f.g., `J/2J` spanned by one class
⇒ rank ≤ 1 ⇒ relation" (structure theorem or `dim_ℚ J⊗ℚ ≤
dim_𝔽₂ J/2J ≤ 1`; formalizable once, hundreds of lines, not
attempted here). Note `D₀` non-torsion is *not* an antecedent: it
follows downstream from V1 + `v₂(L₄)=1` (checked), and the relation
holds regardless.

Count honesty: replacing V3 (1 atomic prop in v14's C7 count of 5)
by the bridge gives 7 labelled props (`coord_injective`,
`coord_local`, `delta_add`, `delta_eq_zero_iff`, `delta_D0`,
`MWRelationLemma`, `FiniteGen`) + data (`coord`, `delta`, `D0`
identification with the vanishes cert). Atomic count goes **up**;
the gain is that each prop is one-sided, separately sourced, and
the hardest old field (`coord_surjective`, G2+G3 generation +
G4/G5 dimension formulas) is gone from the interface. Do not quote
this as discharge progress.

## 2. G1–G7: finite cert vs labelled remainder

| G | finite certificate (status) | labelled remainder after shrink |
|---|---|---|
| G1 descent `Sel ↪ K(S,2)` | none (rows are G4/G5) | `α` injective, `α(c)` locally admissible at `S={2,17,P}`, norm a square; automatic conditions at good odd primes/`∞`. `range_eq` deleted. No Jacobian/Selmer in Mathlib — research-scale (blocker §4.5) |
| G2 `h_K=1`, units `fu1..fu6` | unit inverse certs + `fu1·fu5·fu6=combo` checked (selmer cert); bound `⌊M⌋=4025953`, signature `(1,6)`, regulator `530620.530660704≠0` pinned (bridge-data §4) | completeness: `class_card=1`, unit generation/independence. Minkowski list (285405 prime ideals) is **not** a usable cert; only feasible finite form is a `bnfcertify`-style relation-matrix cert (relation lattice over prime ideals of norm ≤ bound + unit-lattice determinant), format does not exist in Lean. Stays labelled as `bnfcertify=1` content |
| G3 `S`-unit generation (15 gens) | valuation matrix (identity on 8 `π`-block), norm table 15 lifts/norms inlined (bridge-discharge; resultant proof fields owed; `π_P,2/3/4` norms `P²,−P⁴,−P⁵` need CRT/Hadamard or smaller reps) | spanning `K(S,2)` by the 15 gens = G2 completeness + Dedekind glue (moderate, generic); independence mod squares from reading matrix once readings are well-defined (G4/G5) |
| G4 odd local `17,P` | factor data inlined: degrees `[1,1,10]`/`[1,2,4,5]`, exponents `[2,1,1]`/`[2,1,1,1]` (factormod order pinned), Legendre tables 42 + 56 readings, spans checked layer-1; proof fields (`LocalFactorData`, `legendre_readings`) owed | one-sided `L_p ⊆ U_p` + descent-α formula + Legendre well-definedness on square classes. Equality/dim formula deleted |
| G5 `p=2` | `vec2` masks checked; additive witnesses `B=P_b·w²+2^27·u+eis·s` verified in Python (`.out` §3, hashes there), **not yet inlined** as Lean proof fields (`u` deg 52–126, `s` deg 39–113, tens of KB); Mumford AS/separability checked; `eis` corrected to `−12X³` | one-sided `L₂ ⊆ ker(rows)`; restricted perturbation `toSq(P_b·w²+2^27·u)=toSq P_b` for basis products (unrestricted form false); total ramification `π=z⁷/2`, Hensel lift, `J[2](ℚ₂)=0` (`f` no `ℚ₂` root, finite valuation part). Multiplicative vec2 identity over `ℤ[X]` is false — additive form only |
| G6 rank/descent | point `(1,0)`, `vec2(−z)=4352=vec2(fu1·fu5·fu6)` checked; finite kernel `{0,fu1·fu5·fu6}` checked axiom-free | descent exactness (`delta_add`, kernel `=2J`), `α(D₀)` Mumford formula, MW finite generation + generic relation lemma (§1). Rank numerals deleted |
| G7 `P` prime, discs, `g` irred. | **`prime_P_unconditional` discharged** (Pratt, bridge-discharge EXIT:0 wave4, `1<p` repair); disc factorisation arithmetic checked; Rabin data + factor product identities inlined | generic bridges only: Rabin⇒`Irreducible g` (factor deg ∣13, ≠1, Gauss), PRS⇒resultant values, `disc K=2^12·17·P` maximality (index 64, trace-det data + Dedekind glue), signature `(1,6)` root isolation. G7 feeds V3 only via `S={2,17,P}` + principality provenance |

## 3. Certificate formalisation plan (ordered, diminishing)

1. **Serialized check of this draft** (staging in footer). Payoff:
   one-sided interface + transport green; V3 supply checklist
   becomes the 7 props above. Cost: one Lean slot.
2. **Generic `MWRelationLemma`** (curve-independent): f.g. abelian
   `J`, `J/2J` spanned by `D0` ⇒ relation. Route: Mathlib f.g.
   module over `ℤ` structure/rank API if available, else
   tensor-with-`ℚ` dimension. Reusable for C13/C19 mode-B-adjacent
   arguments. Cost: days; removes 1 of 7 props, leaves `FiniteGen`
   (MW, labelled) — do not conflate the two.
3. **Finite proof fields already inlined as data** in
   bridge-discharge: `resultant_values`/`disc_value` (needs generic
   PRS-step lemma), `legendre_readings17/P`, `LocalFactorData`
   contents, `vec2_identities` (inline `w,u,s` from `.out` §3;
   each identity then a concrete `ring` check). Cost: days of
   agent work, large-but-mechanical; shrinks G3/G4/G5 finite parts
   to the one-sided theory fields. `π_P,2/3/4` norms first need
   CRT/Hadamard or smaller representatives (bridge-data §1).
4. **Generic G7 bridges**: Rabin⇒irreducible, PRS⇒resultant.
   Curve-independent, formalizable now; no descent theory.
5. **Relation-matrix certificate format for G2** (design only
   unless Mathlib grows class-group computation): specify data
   (elements, ideal factorisations, relation lattice HNF, unit
   lattice determinant vs regulator) + soundness statement
   `relCert_sound : … → class_card = 1 ∧ unit_generation`.
   Without a Lean class-group/unit infrastructure this stays a
   specification; `bnfcertify = 1` transcript is the audit trail.
   Do NOT inline the 285405-ideal Minkowski list.
6. **Wall-2 theory** (not a wave task): G1 descent description,
   G4/G5 one-sided local inclusions, G6 descent exactness +
   α-formulas, MW finite generation. Months-scale; needs
   Jacobian/Selmer/local-descent infrastructure absent from
   Mathlib (blocker §4.4–4.5). C7 is blocked only by this wall;
   removing it closes C7 (with V1/V2 Coleman side), unlike
   C13/C19 which also have Wall 1 (mode-B/GRH).

## 4. Wiring into assembly v14

No v14 change required: `RemainingInputs.c7_vanishes_cert` and
`C7VanishesCert.rank_one_relation` keep their shapes. A supplier
constructs the cert with `rank_one_relation := fun x y _ =>
rank_one_relation_of_bridge H hmw hfg (pt x y)`, identifying
`H.D0` with the cert's `D0` and `J` with the cert's abstract group.
Until then V3 remains 1 of C7's 5 atomic labelled props in v14;
this draft only re-sources it. False variants to avoid (unchanged):
V3 with `n=1` (saturation, `ℓ=67` gap, unproved), V3 without torsion
term, citing the `c7_selmer` numeral/`dim Sel=1` as discharging V3,
unrestricted vec2 perturbation, multiplicative vec2 identity over
`ℤ[X]`, `eis` with `+12X³`, Minkowski prime list as certificate.
