# t8 exact lift — α = ω₀ + c·ω₁₃, c ≡ 19980 (mod 3¹⁰): design

Date: 2026-12-20. H2 swarm50 2/10, this file only.
No Lean/git/CAS run by author; generator/bridge untouched;
nothing committed/pushed/submitted. Light integer
recomputation from the landed JSON only. H2 open; t8 not
closed; this sheet discharges no gate by itself — it is
the exact-lift design (step 2 of
`drafts/t8_promotion_queue_exact.md`, §2 step 2 of
`drafts/coleman_promotion_next.md`) written so the
basis-factor/pivot audit (step 1) and the later fused
certificate can consume it without re-deriving anything.

## 0. Inputs (pinned, do not upgrade)

- Export: `drafts/coleman_t8_p3_logD0_export_v2.json`,
  schema `coleman_d0/v2`, t=8, p=3, g=7, Branch A,
  slice `y = 0 mod 12`, model `W² = g₈(y) = 4·R₁₆(y) − 3`,
  `W = 2x+1`, basis `ω_j = y^j dy/W, j = 0..13`,
  holomorphic = first 7. sha256
  `3beb4c5723506620f5c45840b6d942197e48315f4bdc5e45d6969cb882a2c768`
  (as quoted in `coleman_promotion_next.md` §0; re-pin by
  hash at consumption time, do not trust this copy).
- `prec = 10`, `guard_prec = 15`, guard hol row unchanged
  mod 3¹⁰, `kernel_dim = 13 = 2g−1` (D0-log kernel;
  **not** Selmer kerDim 3 — conflating them voids this
  sheet), `membership` still Stage-1, correctly, until
  promotion acceptance.
- `D0_log_row_mod = [40554, 34263, 33471, 34884, 1944,
  19251, 12744, 15300, 429, 25767, 23790, 36143, 26870,
  44465]`, `D0_log_scaling_exponent = 1`,
  `D0_log_min_valuation = −1`.
- `named_gate_row.alpha_hol = [1,0,0,0,0,0,0]`,
  `alpha_full = [1,0,…,0,19980]` (length 14),
  `alpha0_hol_mod3 = 1`, pass rows = 1 of 13.
- `basis_factor = [[1,8192],[1,2048],…,[1,2],[2,1],[8,1],
  …, [8192,1]]` — every entry a 3-adic unit; its
  convention is **not yet audited** (§5 is the gate).

## 1. The claim to earn (exact statement)

> There exists a unique c ∈ ℚ₃ with v₃(c) = 3 and
> c ≡ 19980 (mod 3¹⁰) such that the exact 3-adic
> differential α := ω₀ + c·ω₁₃ ∈ H¹_dR(C₈) ⊗ ℚ₃
> satisfies ⟨α, log D0⟩ = 0 **exactly** in ℚ₃, and
> α_hol = [1,0,0,0,0,0,0] **exactly** (not mod 3¹⁰).

Three deliberate scopings, each load-bearing:

1. **α is a ℚ₃-differential, not a ℚ-differential.**
   c = −L₀/L₁₃ (§2) is a ratio of Coleman-log
   coordinates; nothing here asserts c ∈ ℚ, and no
   downstream step may assume a rational/algebraic α.
   This is the standard Coleman-annihilator setting
   (annihilator in H¹_dR ⊗ ℚ_p), so it costs nothing —
   but a draft that writes "the differential α" without
   the ℚ₃ qualifier has silently strengthened the claim.
2. **Exactness is bought by the pivot, not by precision.**
   prec 10 / guard 15 certify the *finite shadow*
   c mod 3¹⁰ and stability; exact vanishing comes from
   solving one linear equation over ℚ₃ with a unit
   pivot (§2). Raising precision would never by itself
   promote "≡ 0 mod 3¹⁰" to "= 0"; conversely, once the
   pivot is a unit, no higher precision is owed for
   existence/uniqueness — only for a longer shadow,
   which no consumer currently needs.
3. **α_hol exactness is free and must be quoted as such.**
   ω₁₃ is non-holomorphic (13 ≥ g = 7), so α_hol = e₀
   for *every* c, including the exact one. The α₀-unit
   gate (α₀ = 1, ¬3∣α₀) is therefore an exact statement
   about α, not a mod-3¹⁰ approximation — this is what
   lets one row gate both known disks (per-disk
   c₁ = ±α₀ = ±1) in the shape step, and it survives
   any correction to c's shadow (§5).

What this sheet does **not** claim: that α annihilates
J(ℚ) or any MW group (no generators/rank/saturation —
Route A only: vanishing on the slice follows later from
Stoll cond1+cond2 ⇒ i(P) ∈ Γ̄, Γ = ⟨D0⟩, plus §1);
that the finite row `[1,0,…,0,19980]` *is* α (it is α's
shadow mod 3¹⁰ in the ω-basis, pending §5); or that t8
is closed (shape C2/C3, S1a/S1b/S1c labels, fused cert,
and serialized Lean check all remain).

## 2. Derivation (one equation, unit pivot)

Write L_j ∈ ℚ₃ for the exact Coleman-log coordinates of
D0 in the dual ω-basis, so the pairing is
⟨Σ a_j ω_j, log D0⟩ = Σ a_j L_j. The export's
`D0_log_row_mod` is the scaled shadow: with
`D0_log_scaling_exponent = 1` / `min_valuation = −1`,
the row represents 3¹·(L₀,…,L₁₃) reduced mod 3¹⁰
(convention to be confirmed in the §5 audit — see the
cancellation remark below). Fix the normalisation
a₀ = 1, a₁ = … = a₁₂ = 0, a₁₃ = c (the named row's
support). Orthogonality is the single equation

    L₀ + c·L₁₃ = 0.                                    (*)

- **Pivot is a unit.** Shadow L₁₃ ↦ 44465,
  44465 mod 3 = 2, so ¬3∣44465 and gcd(44465, 3¹⁰) = 1
  (author-recomputed). A 3-adic number whose scaled
  shadow is prime to 3 has exact valuation equal to
  the scaling offset; in particular L₁₃ ≠ 0 and (*)
  has the unique solution c = −L₀/L₁₃ ∈ ℚ₃. No Hensel
  iteration, no kernel-basis choice, no combo search:
  uniqueness is linear algebra over a field once the
  pivot is nonzero. (Hensel language would be needed
  only if one insisted on *constructing* c digitwise;
  the design instead *defines* c by the ratio and
  separately certifies its shadow, §3.)
- **Valuation.** Shadow L₀ ↦ 40554 = 3³·1502 with
  1502 mod 3 = 2, so v₃ of the scaled L₀ is exactly 3;
  scaled L₁₃ has valuation 0; hence v₃(c) = 3 exactly,
  matching 19980 = 3³·740, 740 mod 3 = 2. The common
  scaling factor 3¹ cancels in the ratio −L₀/L₁₃, so
  v₃(c) = 3 and the shadow below are insensitive to
  whether the export scaled by 3¹ or 3⁻¹ — **provided
  the same scalar was applied to every coordinate**.
  A per-coordinate rescaling is exactly the
  basis-factor question (§5) and does *not* cancel.
- **Why support {0,13} and not the full kernel basis.**
  The 13-dim D0-log kernel contains many exact lifts;
  the named row is the unique one with α_hol = e₀ and
  support in {0,13} (α₀ pass rows = 1). Sparsity is a
  feature for the fused cert: the finite layer checks
  one dot product, and α_hol exactness (§1.3) is
  visible without a basis-change matrix. The other 12
  kernel rows are not consumed by this design; if
  §5 forces a re-choose, that is a new design sheet,
  not an edit to the numbers here.

## 3. Finite shadow certificate (what prec 10 buys)

The shadow claim is pure integer arithmetic, checkable
without CAS and destined to become `decide +kernel`
lemmas in the fused cert (design only here; no Lean
written by author):

    3¹⁰ = 59049
    40554 + 19980·44465 ≡ 0 (mod 59049)     [recomputed: 0]
    ¬3∣44465                                  [pivot unit]
    ¬3∣1                                      [α₀ unit]
    c ≡ 19980 (mod 3¹⁰) is the *unique* residue
      solving 40554 + c·44465 ≡ 0 (mod 3¹⁰),
      since 44465 is a unit mod 3¹⁰.

Uniqueness mod 3¹⁰ matters: it pins the shadow of the
exact c (not merely *a* shadow of *some* lift), because
reducing (*) mod 3¹⁰ after the common scaling gives
exactly this congruence, and a unit pivot makes its
solution unique. Guard prec 15 / `stable = 1` certify
that the shadows 40554, 44465 themselves are not
truncation artefacts at prec 10; the guard row is
evidence about the exporter, quoted with its label,
not an input to the algebra.

Ceiling on quoting §3 alone: "finite orthogonality
shadow mod 3¹⁰ with unit pivot" — necessary-not-
sufficient, Stage-1. It becomes exact vanishing only
composed with §2's definition of c and the labelled
identification that the exported row really is
(scaled) log D0 in the ω-basis (§4).

## 4. Labelled identifications this lift consumes

The algebra in §2–§3 is unconditional *given* the row.
Everything connecting the row to geometry is labelled
theory, carried in the fused field's doc comment, never
absorbed into "exact lift done":

- **L1 (row = log D0).** `D0_log_row_mod` is the common-
  scalar-scaled reduction mod 3¹⁰ of the Coleman log of
  D0 = [(0,1) − ∞]-class (sign/basepoint convention as
  pinned in the promotion sheet §2 step 1: F_α(P) =
  ⟨α, log[P−∞]⟩, [P−∞] = ±D0 at the two known centres)
  in the basis dual to ω_j = y^j dy/W. Includes: D0 is
  the same divisor class Stoll's Γ = ⟨D0⟩ is generated
  by (d0Coords `[1,0,1]`, σD0 evidence on the Selmer
  side) — if the Coleman D0 and the Stoll D0 differed
  by a unit multiple, (*) would still define *a* c but
  α would kill the wrong class and slice-vanishing
  would not follow. This identification is the single
  most consequential label on this sheet.
- **L2 (basis convention).** `alpha_full` coordinates
  are already ω-basis coordinates and `basis_factor`
  must not be re-applied (§5 — audit gate, blocking).
- **L3 (pairing form).** ⟨·, log D0⟩ is the plain dot
  product in these coordinates (no cup-product/residue
  matrix intervening). Equivalent to L1+L2 jointly;
  listed separately because a validator that checks
  `ortho_mod_ok` under one pairing does not certify
  another.

Labels **not** consumed here: S1a/S1b/S1c (Stoll
identification/constancy/Thm 2.1 — needed for
slice-vanishing, not for α's existence), GRH (t8
unconditional via certify; do not import neighbours'
labels), iso/depUsed (both 0 at t8). Keeping the label
sets disjoint per step is what lets a defect in S1b
pause promotion without invalidating the lift, and
vice versa.

## 5. Basis-factor audit gate (blocking, pre-registered)

`basis_factor[0] = 1/8192`, `basis_factor[13] = 8192`,
all entries 3-adic units. Three readings of the export
convention give three different shadows for c, all with
v₃(c) = 3 (units don't move valuations — so valuation
checks **cannot** discriminate; only the shadow can):

| reading | equation for c | c mod 3¹⁰ |
|---|---|---|
| raw dot (α already in ω-basis) | 40554 + c·44465 ≡ 0 | **19980** |
| basis-factor-weighted dot | 40554 + c·8192²·44465 ≡ 0 | 49707 |
| inverse-weighted dot | 40554·8192² + c·44465 ≡ 0 | 11880 |

(Author-recomputed mod 59049.) Evidence for the raw
reading: the exported `alpha_full` ends in exactly
19980 and the raw dot vanishes mod 3¹⁰, while weighted
dots do not — consistent with the exporter having
already folded `basis_factor` into `alpha_full` /
`D0_log_row_mod`. But this is inference from the
artefact, not an audit of exporter code, and the
validator does not check the length-14 `[num,den]`
`basis_factor` shape (promotion sheet §2 step 1).
Therefore:

1. **Before transcription** into any fused cert, audit
   the exporter code path that produced `alpha_full`
   and `D0_log_row_mod` and record which row of the
   table holds, with file/line pointers. This is a
   light code-read slot, no CAS, no re-export.
2. If the raw reading is confirmed: this sheet stands
   as written; L2 is discharged as an audited fact
   (still cited, no longer a guess).
3. If a weighted reading holds: **STOP.** Do not patch
   19980 → 49707/11880 in place. The named row, the
   kernel basis shadows, and `ortho_mod_ok` were all
   produced under the exporter's convention; the fix
   is an exporter correction + fresh export under a
   new name + re-validation (promotion sheet §3), after
   which this sheet is re-issued against the new sha.
   Hand-editing the JSON or the Lean transcription to
   match a preferred reading is forbidden — it would
   manufacture exactly the silent non-proof this gate
   exists to catch. Note α_hol = e₀ and v₃(c) = 3
   survive any of the three readings, so the gate/disk
   half is not at risk; only the shadow and L1/L3
   wording are.
4. Pivot-unit failure (¬3∣44465 false after correct
   reading) is **not** triggered under any row of the
   table (8192 is a unit); if a future re-export ever
   triggers it, routing is: re-choose combo from the
   kernel basis → c_e polygon rows → subdisk → backup
   prime (promotion sheet §3), never silent precision
   lowering.

## 6. Consumption spec (fused cert / Lean, main-owned)

Design constraints handed to whoever builds the t8
fused certificate; this sheet creates no Lean:

- **Finite layer** (generator-transcribed from the
  JSON, byte-identical regeneration, no hand-copied
  tables): `alphaFull8 = [1,0,…,0,19980]`,
  `alphaHol8 = [1,0,0,0,0,0,0]`, `d0LogRow8` as §0,
  pivot index 13, prec 10. Lemmas by `decide +kernel`
  (no `native_decide`): dot ≡ 0 mod 59049,
  ¬3∣44465, ¬3∣1, uniqueness of the shadow residue
  (or the equivalent: 44465 invertible mod 59049 —
  state whichever form the fused field's doc comment
  quotes, and quote that one everywhere).
- **Exact layer is a labelled field, not a construction.**
  Lean has no Coleman log; c ∈ ℚ₃ and (*) cannot be
  *built* in-Lean from the shadow. The fused field
  (promotion sheet §4.2.4) asserts existence of α with
  α_hol = e₀ exactly and ⟨α, log D0⟩ = 0 exactly, with
  doc comment citing: this sheet §2 (ratio definition,
  unit pivot), §3 (shadow lemmas above), §4 labels
  L1–L3 with §5 audit outcome, then S1a/S1b/S1c for
  slice-vanishing. A field asserting only the mod-3¹⁰
  congruence, or a vacuous `Prop`, does not discharge
  the lift — that substitution is the known failure
  mode (length-g log cert truncation: hol-only dot is
  40554 ≢ 0 mod 3¹⁰, so the full length-14 row must be
  carried; promotion sheet §4.1.1).
- **Normalisation pin:** a₀ = 1 exactly, one
  normalisation shared by shape (c₁ = ±1 per disk) and
  vanishes. Rescaling α by a 3-adic unit after the
  fact would preserve vanishing but break the quoted
  shadow and possibly the α₀-unit gate reading; any
  rescale is a new sheet.
- **Acceptance for "exact lift done":** §5 audit
  recorded with code pointers + finite lemmas checked
  EXIT:0 in main's serialized slot + fused-field doc
  comment carrying L1–L3/S1a–S1c labels + docs updated
  same turn. Until then the quotable ceiling is:
  "t8 Stage-1 D0 row, α₀-unit, prec10/guard15 stable,
  unit pivot at column 13, shadow c ≡ 19980 mod 3¹⁰
  under the raw-dot reading (basis-factor audit
  pending); exact lift designed, not yet discharged."
  Never "α constructed", never "true-Ann", no % bump
  from this sheet.

## 7. Template notes (what transfers, what does not)

Transfers to t6/C7/C13/C19 promotions: the §2 pattern
(one equation, unit pivot ⇒ unique exact c, α_hol
exactness from non-holomorphic pivot column), the §5
three-reading table method (compute all convention
shadows before auditing, so the audit is a lookup, not
a derivation), and the §4 label separation. Does not
transfer: support {0,13} / single-pivot sparsity (other
curves' named rows may need several non-holomorphic
coordinates, turning (*) into a linear system whose
pivot minor must be a unit — design that per curve),
v₃(c) = 3, the no-c0/known-pair disk shape, and t8's
empty GRH/iso/dep label set.

## Friction footer

- Friction: "exact lift c ≡ 19980 mod 3¹⁰" is routinely
  quoted as if the congruence *were* the lift. It is
  not: the lift is c := −L₀/L₁₃ ∈ ℚ₃ (existence from
  the unit pivot), and 19980 is only its certified
  shadow. Briefs that merge the two invite either
  over-claiming ("α = ω₀ + 19980·ω₁₃ exactly" — false,
  that α kills log D0 only mod 3¹⁰) or under-claiming
  ("need more precision to get exactness" — false,
  precision never yields exactness here). Rule: every
  exact-lift brief states the ratio definition, the
  pivot-unit fact, and the shadow congruence as three
  separate lines, and bans the phrase "α = ω₀ +
  19980·ω₁₃" without "mod 3¹⁰ shadow" attached.
  Expected effect: the fused field's statement is
  copyable from the brief without strengthening.
- Friction: the basis-factor convention is currently
  inferred from the artefact (raw dot vanishes) rather
  than audited in exporter code, and valuation/gate
  checks cannot discriminate the three readings since
  every `basis_factor` entry is a 3-adic unit — a
  wrong reading would pass every finite check except
  the shadow itself, which is the number being
  transcribed. Rule: precompute the shadow under every
  plausible convention (table in §5) *before* the audit
  slot, so the auditor matches code behaviour against
  named residues {19980, 49707, 11880} instead of
  re-deriving under time pressure; any fourth residue
  means the convention space was misunderstood — stop
  and re-design, do not fit. Expected effect: audit
  becomes a decidable lookup; mismatch routes to
  re-export, never to hand-patching.
- Guessed: raw-dot reading of `basis_factor` (inference
  from exported `alpha_full` + vanishing raw dot;
  exporter code not audited by author — §5 gate),
  common-scalar scaling of `D0_log_row_mod` (cancels in
  the ratio if true; per-coordinate scaling is the §5
  question), and D0 sign/basepoint convention as pinned
  in the promotion sheet (L1 label, not re-derived
  here). All arithmetic in §2/§3/§5 author-recomputed
  from the JSON integers; no CAS, no Lean.
