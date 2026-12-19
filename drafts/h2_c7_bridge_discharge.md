# C7 bridge discharge/shrink — notes

Date 2026-12-19. **No Lean run** (per task; serialized check owed, staging in
draft footer). Draft: `drafts/h2_c7_bridge_discharge.lean.txt` (648 lines,
no `sorry`, no `: True` fields). Context: STATUS/OBLIGATIONS rows 13–14,
`h2_c7_selmer_cert` (EXIT:0 conditional, check4), `h2_c7_selmer_finite_certs`
(EXIT:0, check3; `FiniteCertBridge` True placeholders vacuous),
`h2_c7_coleman_formal`, `h2_c7_disk_coeffs`, `h2_c7_integral_def`,
`h2_c7_log_vanishes` (all EXIT:0 conditional per STATUS). Leaf OPEN;
nothing here is green until the serialized check.

## Genuinely discharged in the draft (proofs written, unchecked)

1. **PrattGlue + primality of P (G7 finite part).** The three labelled
   `PrattGlue` fields are elementary from the checked `powMod_eq`:
   `zmod_pow_eq_one_of_powMod`, `zmod_pow_ne_one_of_powMod`,
   `prime_dvd_mem` (induction, `Nat.Prime.dvd_mul`). Generic
   `prime_of_pratt_data` (lucas_primality, copied goal order from checked
   conditional `prime_P`) + all internal nodes bottom-up
   (1451, 2903, 191, 17443, 58061, 6663227, 87555989) ⇒
   `prime_P_unconditional : Nat.Prime P`, no labelled hypotheses.
   - **Correction found:** `PrattGlue.zmod_pow_ne_one_of_powMod` is FALSE
     as stated at `p = 1` (`ZMod 1` trivial, `powMod … 1 = 0 ≠ 1`).
     Repair `1 < p`; all uses are at `P`/nodes, so no loss. Delete
     `PrattGlue`, restate `prime_P` unconditional (or import this draft).
   - Factor lists need multiplicity: `1450 = 2·5·5·29`,
     `17442 = 2·3³·17·19`, `58060 = 2²·5·2903`,
     `87555988 = 2²·13·29·58061` (Python-verified; repeated prime ⇒ same
     `pratt_*` component used twice in `hne`).
2. **Dimension packaging (`dim_eq_one_of_two`).** Was never content:
   provisional certificate with `selmer_dim = rank = 1` + checked
   `selmer_two_elements` gives two elements from coord fields alone
   (`two_elements_of_v2`); `Nat.log2 (Nat.card SelmerClass) = 1` derived
   (`log2_card_eq_one_of_v2`). Remaining labelled bit is only identifying
   an abstract `dim_{𝔽₂} Sel` (doesn't exist in Mathlib) with `log₂|Sel|`;
   assembly consumes only the numeral.
3. **`rank_le_selmer` inequality.** Replaced by G6 shape
   `descent_injective : ∃ f : (Fin rank → ZMod 2) → SelmerClass, Injective f`;
   `rank ≤ 1` derived (`2^rank ≤ |Sel| = 2`, `rank_le_one_of_v2`), and
   `rank = 1` with `rank_ge_one`. Labelled content moves to where it
   belongs: existence of the injective descent map (exact sequence).
4. **Constructor glue** `toSelmerCertificate : C7SelmerBridgeV2 →
   C7SelmerCertificate` — assembly v6 consumes the old structure unchanged;
   V2 has no `selmer_dim`/`dim_eq_one_of_two`/`rank_le_selmer` fields.
5. **`vec2` square-class conclusion** derived (`vec2_class_eq`) from finite
   multiplicative identities `gen = prod·w²·(1+2²⁷t) + eis·s` + three
   labelled local properties (exp-2, `1+2²⁷t ↦ 1`, mod-Eisenstein
   invariance). Previously the whole reading was one `True`.
6. **Point nontorsion** derived (`point_nontorsion_of_g6`) from
   `classOf point = basisCoord` (finite, layer 1) + labelled
   torsion⇒zero-class. Finite parts already checked: `c7_point`,
   `basis_vec2_xor` (`vec2 = 4352`).
7. **`vanishes` split glue** (`vanishes_of_shape`): identification +
   annihilation ⇒ `c7_vanishes`, exact split, no hidden content.

## `FiniteCertBridge` True×3 → real fields (`FiniteCertBridgeV2`)

| old field | new finite data (checkable once inlined) | new labelled bridge |
|---|---|---|
| `rabin_bridge : True` | `rabin_data : RabinData` — `g5 ∣ X^(5^13)−X`, `IsCoprime g5 (X^5−X)`, monic, deg 13; transport from checked `g5_step0..12`+`g5_bezout` is polynomial bookkeeping | `rabin_bridge : RabinData → Irreducible gP` (generic: factor degree ∣13, ≠1; monic lift + Gauss) |
| `resultant_of_prs : True` | `norm_table` (15 lifts/norms, length pinned) + `resultant_values`, `disc_value : resultant gP gP' 13 12 = 2²⁴·17·P`; read off checked PRS chains | `prs_step` generic resultant-step formula (Mathlib `resultant_add_mul_left` etc.) |
| `local_finite_readings : True` | `local17`/`localP : LocalFactorData` (factors, exponents, product = `gZ mod p`, irreducible+monic per factor, degrees `[1,1,10]`/`[1,2,4,5]`), Legendre tables at 17/P (`LegendreReading` = pow in `(ZMod p)[X]/(h)`), `vec2_identities` witnesses | three local square-class properties above (G5 theory) |

Caveats: `gZ : ℤ[X]` defined first so reductions are honest `map`s
(no `ℚ → ZMod p` cast). `π_P,2/3/4` norms (`P², −P⁴, −P⁵`) stay
transcript-labelled — PRS chains not inlined (coefficient growth);
CRT/Hadamard or smaller representatives owed. Factor order: factormod
order ≠ bnf prime-ideal order at 17 — fix one order before wiring
residue coordinates (already flagged upstream). `eisP` sign convention
to fix against transcript Eisenstein relation. Legendre table counts
and `vec2` witnesses `w,t,s` (degree-91 quotient cert) still to inline.

## G1/G2/G6 certificate shapes (design only, still labelled)

- **G1 `G1Descent`**: `alpha : SelmerClass → Alpha` injective,
  `range_eq` = local conditions at `S = {2,17,P}` + norm-square
  (good-prime/`∞` automatic folded in). No finite content; Stoll/Schaefer
  descent, no Mathlib Jacobian/Selmer.
- **G2 `G2ClassUnits`**: `class_card = 1`, unit generation by `fu1..fu6`
  (±, explicit exponents), unit independence (rank 6), Minkowski shape:
  bound + representative + prime list principal + completeness.
  Finite: principal generators, unit inverse certs (checked), saturation.
  Theory: Minkowski (Mathlib has `exists_ideal_in_class_of_norm_le`;
  bound ≈4.03e6, enumeration not a `decide`), Dirichlet (in Mathlib),
  signature `(1,6)`. Exact bound + prime list to pin from transcript.
  This is the `bnfcertify = 1` content, honestly split.
- **G6 `G6Rank`**: injectivity shape (above) + point class/torsion fields
  + `rank_ge_one`. `rank_ge_one` itself stays labelled (rank positivity
  from nontorsion point needs MW theory); nontorsion derived.

## Still labelled (unchanged logical content)

`coord`/`coord_injective` (G1+G2+G3), `coord_local` (finite rows +
G4/G5 bridges), `coord_surjective` (G2+G3 generation + G4/G5 dimension
formulas — hardest field), `rank_ge_one`, `rabin_bridge`, `prs_step`,
vec2 local properties, G1/G2 structures, `c7_vanishes` both halves
(identification + annihilation; no Coleman/Jacobian in Mathlib),
log valuations: two fields (`log_val4`, `log_val_zero_add_five`) with
9-obligation exact-tsum certificate as discharge path — unchanged,
truncated `L` remains a dead end. Assembly field count unchanged
(C7 still `c7_selmer` + 3 log vals [2 after shrink] + `c7_vanishes`);
gain is decomposition + `prime_P` unconditional + packaging removal,
not a count drop. No GRH anywhere in C7.

## Check risks

API names: `ZMod.natCast_mod`, `ZMod.natCast_eq_natCast_iff`,
`Nat.prime_dvd_prime_iff_eq`, `Nat.card_eq_two_iff`,
`Nat.card_le_card_of_injective`, `resultant` arg order,
`Mathlib.RingTheory.Polynomial.Resultant.Basic` import path,
`simp [Nat.card_eq_fintype_card]` for `2^rank`. `vec2_sq_group` is a
structure field, not instance — `letI` inserted in `vec2_class_eq`.
Staging: module names `h2_c7_selmer_cert`, `h2_c7_selmer_finite_certs`
as in v6 footer; `#print axioms prime_P_unconditional
toSelmerCertificate rank_le_one_of_v2` expect standard-3.
