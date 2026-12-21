# t8 promotion step 3 — exact label-text options for main to pick

Date: 2026-12-21 (H2 swarm73 9/10). Scope: ONLY this file.
No Lean/git/CAS/commit by author; `gen_t8_promotion.py` NOT run
(it does not get run on the basis of this sheet). Nothing
committed/pushed/submitted.

**Status of every text below: candidate, not fact.** No label is
filled, supplied, or discharged by this sheet. Step 3 remains
main-supplied text (`t8_promotion_exec.md` §2,
`t8_promotion_next_exec.md` §2: "Invent no labels: main writes
the text"). This sheet only puts exact, pickable wordings in
front of main, each with its claim ceiling, so the pick is a
recorded decision rather than drafting under staffing pressure.
Main may pick, amend, or reject every option; an amended text is
main's text, and the ceiling must be re-stated for the amended
form. Until main records picks (§0), the quotable ceiling is
unchanged: "both halves landed, promotion owed"
(`t8_promotion_audit_prep.md` head: Stage-1 exports = 4,
promotions/true-Ann assemblies = 0, curves closed by Coleman
= 0, H2 open).

Sources: `drafts/t8_promotion_audit_prep.md` (pins, basis/pivot
checklist, P0 gate field §3), `drafts/t8_promotion_exec.md` §2
(label content spec), `drafts/t8_promotion_next_exec.md` §2
(owed set, B1 (a)/(b)), `drafts/t8_exact_lift.md` §4 (L1–L3),
`drafts/c1_field_design.md` (C1-slice vs C1-global, four
sub-debts), `drafts/c2_field_design.md` (C2 naming freeze,
no-restate-the-conclusion rule), `drafts/b2a_field_design.md`
(B2a-ker vs B2a-rows, three sub-debts),
`drafts/b2b_b3_field_design.md` (B2b-upper/exact, B3-bound/
exact-seq), `drafts/t8_b_disposition_memo.md` +
`drafts/t8_disposition_prep2.md` (B1/B2 options; prep2
correction: bare "B2" banned, B2 = B2a + B2b + B3).

Conventions for all options: each picked label gets an
OBLIGATIONS row at structure creation and is cited by name in
the fused field's doc comment; labels travel in the same
sentence as any claim they support; none is discharged by a
finite check, verifier `ok=1`, or a neighbouring curve's label
(exec §2). L2 is not owed as text: audited code fact, cited
(`t8_basis_code_audit.md`, exporter L311–313 / L322–328 /
L207–210, residual Sage-basis pin `X^i dX/(2V)`) — every option
below assumes that citation travels; dropping it is not an
option on this sheet.

## 0. Decision record (main fills; blank = step 3 not done)

- [ ] L1: A / B / C / amended: ___
- [ ] L3: A / B / amended: ___
- [ ] S1a: A / B / amended: ___
- [ ] S1b: A / B / amended: ___
- [ ] S1c: A / B / amended: ___
- [ ] B1 disposition: (a) not-owed / (b) labelled field: ___
- [ ] B2a disposition: absorbed-by-S1a / residue named / field: ___
- [ ] B2b disposition: N/A-for-this-leaf / field (upper/exact): ___
- [ ] B3 disposition: N/A-for-this-leaf / field (bound/exact-seq): ___
- [ ] Fused-field name: F-name-1 / 2 / 3 / amended: ___
- [ ] Fused-field statement: F-stmt-1 / 2 / 3 / amended: ___
- [ ] P0 gate field name/statement (audit_prep §3 suggests
      `p0_gate_t8`): ___
- [ ] Shape pins text (exec §2, C2/C3 side — owed item 6,
      not re-optioned here): ___

Step-3 exit (next_exec §2): picked texts + OBLIGATIONS rows
drafted, pinned verbatim in the step-4 file header. A label
that cannot be stated exactly pauses promotion at that gate;
finite layers remain valid as finite data.

## 1. L1 — row = scaled log D0; Coleman D0 = Stoll Γ generator

Content owed (exec §2, exact_lift §4): `D0_log_row_mod` is the
common-scalar-scaled reduction mod 3¹⁰ of the Coleman log of
D0 = [(0,1) − ∞] in the basis dual to ω_j = y^j dy/W
(j = 0..13); sign/basepoint F_α(P) = ⟨α, log[P−∞]⟩,
[P−∞] = ±D0 at the two known centres; Coleman D0 = Stoll
Γ = ⟨D0⟩ generator (d0Coords `[1,0,1]`, `sigmaD0_t8_eq`
evidence); `/2` halving and common 3^s scaling are common
scalars (cannot affect c or the kernel). Most consequential
label: a unit-multiple mismatch leaves c defined but kills the
wrong class.

### L1-A (full, single label — recommended shape to price first)

> L1 (t8): The pinned export row `D0_log_row_mod` (length 14,
> prec 10/guard 15, scaling exponent 1, min valuation −1) is
> the common-scalar-scaled reduction mod 3¹⁰ of the exact
> Coleman-log coordinates (L₀,…,L₁₃) ∈ ℚ₃¹⁴ of
> D0 = [(0,1) − ∞] on C₈, in the basis dual to
> ω_j = y^j dy/W, with F_α(P) = ⟨α, log[P−∞]⟩ and
> [P−∞] = ±D0 at the two known y≡0 mod 3 centres. The `/2`
> halving and the common 3^s scaling are common scalars
> applied to every coordinate. This D0 is the same divisor
> class as the generator of Stoll's Γ = ⟨D0⟩ on the Selmer
> side (d0Coords `[1,0,1]`). Labelled theory: not discharged
> by the finite shadow, the basis audit, or verifier ok=1.

- **Claim ceiling if picked:** exactly the identification
  above, at t8/p=3/prec-10-shadow strength. It does NOT assert
  exact vanishing (that is c := −L₀/L₁₃ + L3), slice-vanishing
  (S1a/S1b/S1c), Ann membership, or anything at another curve.
  A claim sentence using the exact lift must carry "modulo
  L1 (t8)" until L1 is discharged by a named route.
- **Cost/risk:** longest text; every clause is a place a copy
  can silently drop the sign/basepoint or common-scalar
  clause. Mitigation is the verbatim-header pin, not brevity.

### L1-B (split: L1-row + L1-D0-id, two OBLIGATIONS rows)

> L1-row (t8): [L1-A text minus the Γ sentence.]
> L1-D0-id (t8): The Coleman D0 of L1-row is the same divisor
> class as the generator of Stoll's Γ = ⟨D0⟩ (d0Coords
> `[1,0,1]`, `sigmaD0_t8_eq` finite evidence cited, not
> discharging). Labelled theory.

- **Claim ceiling:** same total content as L1-A, but the two
  halves can be discharged / fail independently: exact-lift
  existence needs L1-row (+L3); slice-vanishing additionally
  needs L1-D0-id. Quotable intermediate ceiling if only
  L1-row lands: "exact α annihilating Coleman log D0,
  modulo L3; Stoll identification still labelled" — never
  "slice-vanishing modulo S1 only".
- **Cost/risk:** two rows, two citations in every doc comment;
  buys failure isolation (exact_lift §4 label-separation
  rationale). Incompatible with quoting a single "L1" in
  downstream text — all copies must say which half.

### L1-C (minimal — NOT recommended; priced so main rejects knowingly)

> L1 (t8): `D0_log_row_mod` is scaled log D0 mod 3¹⁰, and
> Coleman D0 = Stoll D0. Labelled theory.

- **Claim ceiling:** formally the same identification, but
  sign/basepoint, dual basis, common-scalar, and centre
  clauses are unrecorded, so a later reader cannot tell which
  convention was labelled; any dispute re-opens step 3.
  Ceiling in practice: promotion pauses at first audit
  question the text cannot answer. Recorded here only so
  "shorter" is a priced, rejected-or-accepted choice, not drift.

## 2. L3 — pairing = plain dot in ω-coordinates

Content owed (exec §2, exact_lift §4): ⟨·, log D0⟩ is the plain
dot product in ω-coordinates; no cup-product/residue matrix
intervening. Audit_prep §2.1: `basis_factor` folded into the
log row once (exporter L311–313), kernel from `right_kernel`
of that row (L322–328), `alpha_full` unweighted (L223–225),
orthogonality plain dot (L207–210); weighted shadows
49707/11880 refused outright. Residual Sage-basis pin travels
in the fused field's doc comment, not discharged.

### L3-A (full)

> L3 (t8): In the coordinates of L1, the Coleman pairing is
> ⟨Σ a_j ω_j, log D0⟩ = Σ a_j L_j, the plain dot product;
> no cup-product or residue matrix intervenes.
> `basis_factor` (length 14, entries 2·4^(i+1−8), all 3-adic
> units) was applied once, to the log row only, and is never
> re-applied to α or kernel vectors (L2 audit cited:
> exporter L311–313 / L322–328 / L207–210; residual
> Sage-basis pin `X^i dX/(2V)`, common-factor-2 cancels in c,
> per-index discrepancy none indicated). Labelled theory
> beyond the audited code trace.

- **Claim ceiling:** pairing form + convention provenance at
  t8 only. With L1 + unit pivot (44465, ¬3∣44465) it supports
  c := −L₀/L₁₃ ∈ ℚ₃, v₃(c) = 3, shadow c ≡ 19980 mod 3¹⁰
  (never "α = ω₀ + 19980·ω₁₃" without "mod 3¹⁰ shadow").
  Does not assert the row is log D0 (L1), slice-vanishing
  (S1), or the Sage basis itself (residual pin, labelled).

### L3-B (folded into L1; no separate L3 row)

> [L1-A text] + "…and the pairing in these coordinates is the
> plain dot product (L2 audit cited; basis_factor applied
> once to the log row, never re-applied; residual Sage-basis
> pin as in the fused doc comment)."

- **Claim ceiling:** same mathematics as L3-A, weaker
  bookkeeping: pairing-form failure and row-identification
  failure become indistinguishable in OBLIGATIONS, and
  exact_lift §4's reason for listing L3 separately (a
  validator checking `ortho_mod_ok` under one pairing does
  not certify another) is lost. Pick only if main records
  that trade explicitly; downstream text must then cite
  "L1 (incl. pairing form)", never a phantom L3.

## 3. S1a — σ identification

Content owed (exec §2; c1 §1.2, c2 §1.2): exported σ is
Stoll's σ (δ₂/B2a coordinates; ambient ⊇ Sel⁽²⁾ exhaustive);
unconditional at t8, isoUsed=0 — no ISO-ROW-OPEN label, no
GRH/depUsed label imported from t6/C13. Membership consumes
B1-strong + B2a-rows by name (c1 §1.2): the S1a pick and the
B1/B2a dispositions (§6) must be consistent.

### S1a-A (full, strengths named)

> S1a (t8): The exported σ coordinates are Stoll's σ
> coordinates (δ₂ identification; exported local rows are the
> true local conditions at B2a-rows strength — see B2a
> disposition), and the computed ambient is exhaustive:
> ambient ⊇ Sel⁽²⁾(J₈/ℚ), at B1-strong strength (see B1
> disposition). t8 is unconditional via full bnfcertify=1,
> isoUsed=0, depUsed=0: no ISO-ROW-OPEN, GRH, or depUsed
> label applies. Finite cond1 evidence cited by theorem
> name; the identification itself is labelled theory, not
> discharged by cond1 = 1 or verifier ok=1.

- **Claim ceiling:** σ identification at t8, B1-strong +
  B2a-rows strength, unconditional ambient. Does NOT assert
  halving completeness (S1b), Stoll Thm 2.1 (S1c), vanishing,
  or σ identification at any other curve (GRH neighbours
  never inherit this text). If B1 disposition is (b) or B2a
  residue is named, this ceiling drops to "modulo B1 field /
  B2a residue" in the same sentence — S1a-A must then be
  amended to say so, not quoted bare.

### S1a-B (short, disposition-delegating)

> S1a (t8): Exported σ is Stoll's σ and the ambient is
> exhaustive at t8 (unconditional, isoUsed=0, depUsed=0),
> consuming B1/B2a exactly as recorded in the B1/B2a
> dispositions below. Labelled theory.

- **Claim ceiling:** only as strong as the §6 dispositions it
  points at; if either disposition is a carried field, S1a-B
  is conditional on it. Risk: a copy that drops the
  disposition pointer silently upgrades S1a — the exact
  ceiling-drop failure c1 §4 / b2a §4 ban. Pick only with
  the verbatim-header pin enforced.

## 4. S1b — halving completeness

Content owed (exec §2; c1 §1.2, c2 §1.3): qSet ⊇ q(i(X)+Γ);
halving completeness depth 4<40, N=1280/1290 stability,
Cor 3.2 constancy mod 4; Q-verifier PASS does not check
constancy/residuals; `cond2_t8` is the finite intersection
check only. Cond2 tag at t8 is `q_computed` (not C7's vacuous
`im_eq_pi2Gamma`; c2 §3 note 2 — constructors stay distinct,
and C7's "S1b not-applicable" text must never be copied here).

### S1b-A (full)

> S1b (t8): qSet ⊇ q(i(X)+Γ) for Γ = ⟨D0⟩ and the Stoll disk
> X (y≡0 mod 4), by halving completeness (depth 4 < 40),
> N=1280/1290 stability, and Cor 3.2 constancy mod 4.
> Cond2 tag: q_computed, prod N=1280/1290, verifier ok=1.
> The Q-verifier PASS does not check constancy or residuals;
> `cond2_t8` is the finite intersection check
> Y ∩ im σ ⊆ {0, σ(d0)} only. Labelled theory: cond2 PASS
> does not imply vanishing.

- **Claim ceiling:** halving/constancy inclusion at t8 at the
  stated N/depth. Does NOT assert σ identification (S1a),
  Thm 2.1 (S1c), or F_α(P) = 0. Precision budget (N, depth
  cap) is part of the label (c1 §2 note 2): a re-run at
  different N is a new label instance, not a silent upgrade.

### S1b-B (split: S1b-halving + S1b-constancy)

> S1b-halving (t8): [halving completeness + stability clauses
> of S1b-A.] Labelled theory.
> S1b-constancy (t8): Cor 3.2 constancy mod 4 applies to the
> t8 qSet/Γ/disk as stated; Q-verifier does not check it.
> Labelled theory.

- **Claim ceiling:** same total as S1b-A; halves fail/discharge
  independently (a constancy defect pauses promotion without
  invalidating halving data). Cost: two rows; every downstream
  citation must name both halves or state which is still owed.

## 5. S1c — Stoll Thm 2.1 + saturation ⇒ vanishing

Content owed (exec §2; c1 §1.2, c2 §1.4–1.5): exact form
cited, torsion-Γ form inapplicable; cond1+cond2 ⇒ i(P) ∈ Γ̄
(saturation, not Γ on the nose, not disk-empty) for slice
points; ∃n≠0, m: n·i(P) = m·D0; log + pairing with α +
basepoint identity ⇒ n·F_α(P) = 0 ⇒ F_α(P) = 0. No Route B
generator search staffed. One basepoint normalisation shared
with shape (c1 sub-debt 3, c2 §1.5): F_α(P) = ⟨α, log[P−∞]⟩,
[S−∞] 2-torsion hence log zero.

### S1c-A (full, saturation conclusion explicit)

> S1c (t8): By Stoll Thm 2.1 in its saturation form
> (torsion-Γ form inapplicable; Γ = ⟨D0⟩ non-torsion),
> cond1 + cond2 at t8 imply i(P) ∈ Γ̄ for every rational
> slice point P (y≡0 mod 12): ∃ n≠0, m ∈ ℤ, n·i(P) = m·D0.
> With F_α(P) = ⟨α, log[P−∞]⟩ (basepoint normalisation
> shared with shape; [S−∞] 2-torsion, log zero) and
> ⟨α, log D0⟩ = 0 exactly, pairing gives n·F_α(P) = 0,
> hence F_α(P) = 0. Labelled theory. This is C1-slice
> vanishing on the named slice only: not α ∈ Ann, not
> vanishing on all of J(ℚ), not disk-empty, not i(P) ∈ Γ
> on the nose.

- **Claim ceiling:** C1-slice (c1 §1) / C2-slice-strength
  vanishing at t8/p=3/two-disk slice, modulo L1/L3/S1a/S1b
  and §6 dispositions. Never quotable as "true-Ann row"
  unqualified, "t8 closed" (shape C2/C3 + assembly still
  owed), or transferred to another slice/disk/prime.

### S1c-B (saturation-only; vanishing proved in-file)

> S1c (t8): [S1c-A through "n·i(P) = m·D0".] Labelled theory.
> The step saturation + ⟨α, log D0⟩ = 0 + pairing linearity
> ⇒ F_α(P) = 0 is proved in the fused file, not labelled.

- **Claim ceiling:** label asserts saturation only; vanishing
  is then a theorem of the fused file given the label +
  exact row + pairing fields (c2 §3 note 3 discipline: no
  subfield restates the conclusion). Stronger honesty
  posture, more Lean work (pairing add/zsmul + value
  identification fields owed, §7 F-stmt-3). Incompatible
  with F-stmt-1's fused existential unless main records
  which step is labelled vs proved — pick one, not both
  wordings in different copies.

## 6. B1 / B2 disposition options

Bare "B2" is banned in LTS-facing text (prep2 §1, citing
`lts_packaging_v4.md`): B2 = B2a + B2b + B3, disposed by parts.
Silence is not a disposition for any part (exec §2).

### 6.1 B1 (ambient exactness; σ consumes B1-strong)

Record on file: `theory_fields_b1_design.md` §3.1/§5 records
B1-strong discharged unconditional at t8 via full
bnfcertify=1 — a design-sheet record authorising no label
change, not a disposition (next_exec §2 item 7). Main picks:

**B1-(a) not-owed at t8, citing design sheet + certify pin.**

> B1 disposition (t8): B1 not-owed for this leaf. Basis:
> B1-strong (computed span is K(S,2), δ = 0, S = exporter's
> S_fin as pinned in the header) discharged unconditional at
> t8 via full bnfcertify=1 (`theory_fields_b1_design.md`
> §3.1/§5 + certify pin in header). σ consumers still owe
> S1a/S1b/S1c + Coleman labels. This record is for t8/S
> only; it transfers to no other curve or enlarged S, and
> says nothing about B1-weak consumers elsewhere.

- **Ceiling:** leaf carries no B1 field/row; conditionality
  rests on the cited certify pin. Audit risk (memo §2):
  citation read as closure-by-design-sheet; retrofit if
  rejected = B1-(b) cost paid then. GRH curves cannot copy.

**B1-(b) labelled field + OBLIGATIONS row.**

> B1 disposition (t8): B1-strong carried as labelled field
> [main pins name/statement: abstract true ambient, S in
> statement, δ = 0 as B1-strong — not B1-weak with δ set to
> 0, no GRH in type], OBLIGATIONS row [main pins]. Leaf is
> conditional on B1 until a discharge proof lands; label
> travels in every claim sentence.

- **Ceiling:** machine-visible conditionality; first B1 field
  instance lands at t8 (template consequence: φ consumer
  still owes its B1-weak form). Cost: field text + row +
  label debt in assembly corollary. Not options: silence,
  deferral past step 3, finite-check discharge, B1-weak
  wording for the σ consumer (memo §2).

### 6.2 B2a (exported rows = true local conditions; S1a consumes B2a-rows)

t8 facts: isoUsed=0, depUsed=0 — no iso-completion soundness
debt (b2a §2 note 2: isoUsed=0 is not a discharge; B2a itself
still owed as identification). B2a-ker ≠ B2a-rows (b2a §1):
σ needs rows/pairing identification; a ker-only record does
not cover S1a. Sub-debts: rows_sound / rows_complete /
omitted_complete (b2a §1) — C13's [269] omitted-prime debt
does not apply at t8 and must not be imported; t8's
omitted_complete instance is for t8's exported S only.

**B2a-(i) absorbed by S1a (one sentence, no separate row).**

> B2a disposition (t8): B2a-rows at t8 is fully absorbed by
> S1a as picked above (isoUsed=0, no iso-row soundness
> debt; rows_sound/rows_complete/omitted_complete for t8's
> exported S are the identification S1a labels). No separate
> B2a field or row for this leaf; B2a-ker consumers elsewhere
> are unaffected and unrecorded here.

- **Ceiling:** B2a conditionality = S1a conditionality,
  nothing more claimed. Risk: rank-bound/ker consumers later
  quoting this leaf as B2a-ker discharged — banned by the
  last sentence; if main cannot enforce that, pick (ii).

**B2a-(ii) residue named / field carried.**

> B2a disposition (t8): B2a-rows carried [as labelled field
> NAME / with residue: main states which of rows_sound /
> rows_complete / omitted_complete S1a does not cover],
> OBLIGATIONS row [main pins]. S1a is conditional on it;
> isoUsed=0 removes iso debt only, not the identification.

- **Ceiling:** explicit conditionality at B2a-rows strength;
  certify at t8 does not discharge it (b2a §3.4: certify
  removes ambient half, pairing identification remains
  THEORY-BRIDGE labelled). Cost: field/row + label travel.

### 6.3 B2b (fake-to-true) and B3 (rank ≤ Selmer)

t8 record (b2b_b3 §6): B2b-exact discharged at kerPsiDim=0
unconditional modulo B1/B2a (C7/t6/t8 certify route §3.1);
B3 OPEN at every curve, no discharge route, carried labelled
at B3-bound strength with torsionDim recorded. Neither is
consumed by the σ/Coleman fused field unless main says so
(exec §2: main records applicability).

**B2b/B3-(i) N/A-for-this-leaf, with reason (each part named).**

> B2b disposition (t8 promotion leaf): not consumed by the
> fused σ/Coleman field; B2b-exact at t8 (kerPsiDim=0,
> certify route, modulo B1/B2a) remains recorded for
> rank-bound consumers. B3 disposition (t8 promotion leaf):
> not consumed by this leaf (no rank bound asserted);
> B3 remains OPEN globally, labelled-field only. Neither
> N/A record discharges, weakens, or transfers either field.

- **Ceiling:** fused leaf asserts no Selmer dimension and no
  rank bound; kerDim=3 must never be quoted from it as a rank
  bound (exec §3.1 forbidden). Re-opens at field cost if a
  rank-bound consumer is wired to this leaf.

**B2b/B3-(ii) fielded in this leaf (only if main wires a consumer).**

> B2b: [B2b-upper `selmerDim ≤ fakeDimUpper + kerPsiBound`
> or B2b-exact `selmerDim = fakeDim + kerPsiDim`, main pins
> numerals, S, N0–N6 normalisation, ψ definition source +
> B1/B2a status assumed — b2b_b3 §2 note 1 ambiguity must be
> recorded.] B3: [B3-bound `rank ≤ selmerBound` or
> exact-seq `rank + torsionDim ≤ selmerDim`, torsionDim
> value + provenance pinned, rank never defined from
> selmerDim.] OBLIGATIONS rows [main pins].

- **Ceiling:** leaf conditional on both fields as stated;
  B2b-upper never quoted as exact, B3 never decide-filled
  from numerics (b2b_b3 §0/§4). Shared δ_class budget with
  B1-weak stated once, not double-counted (§2 note 5) —
  at t8 δ=0 via certify, so any budget language must say
  why it is present at all.

Pairing price reference (prep2 §2, main-minutes, for main's
pick only): (a)+(ii)-style cheapest, (b)+(i) most
conservative; batching B1/B2 into the same step-3 sitting as
L1/S1a/S1b/S1c is the cheap path under every pairing. This
sheet does not pick a pairing.

## 7. Fused-field name + statement options

Naming freeze warning (c2 §0): "C2" is triple-overloaded —
GateCert3 `vanishes` (Branch B p=3), p=5 `series_tail_bounds`
(Branch A 3∣t, where `annihilator_vanishes` is C1), Stoll
cond2 (finite, checked). At t8 (Branch A, p=3, two-disk) the
fused field is C1 realised as `annihilator_vanishes_of_stoll`
(c1 §3.1) and shape is `series_tail_bounds`-side; every
header/STATUS/OBLIGATIONS mention must name the spelling.
P0 gate (audit_prep §3) rides alongside: discharged on the
α₀-unit disjunct at t8 (alpha0_hol_mod3=1, unique pass row,
gate_disks = [known_y0_W1, known_y0_W-1], per-disk lead
[0,1]/[0,−1], c₀=0 exactly both centres); c_e Newton polygon
not computed/not needed on this disjunct; j0 criterion not
used and insufficient alone; P0 pass alone is not promotion,
not true-Ann, not "t8 closed". Suggested field name
`p0_gate_t8` — main pins; mutation 5 (α₀ 1→3) must bind.

### Names (main picks one; all are candidates, none exists)

- **F-name-1:** `annihilator_vanishes_of_stoll_t8`
  (exec §3.3 / next_exec §3.2 suggested name).
  Ceiling: name itself asserts route (Stoll) + curve; doc
  comment must still carry strength (slice), labels, and
  dispositions — name is not a discharge.
- **F-name-2:** `annihilatorVanishes_t8_slice` (camelCase,
  strength in name). Ceiling: slice strength visible at every
  use site; diverges from exec-sheet spelling, so all sheets
  citing F-name-1 need a recorded rename, never both as
  synonyms (b2b_b3 §2 note 4 discipline).
- **F-name-3:** structure `AnnihilatorVanishes` (c1 §2 shape)
  instantiated at t8, instance name main-pinned.
  Ceiling: reusable field type across curves; risk is
  templating t8 values/labels onto neighbours — per-curve
  instance + header still owed every time.

### Statements (main picks one; pair with §5 pick consistently)

**F-stmt-1: single fused existential (exec §3.3 shape).**

> ∃ exact α ∈ H¹_dR(C₈)⊗ℚ₃, α_hol = e₀ exactly,
> ⟨α, log D0⟩ = 0 exactly, and F_α(P) = 0 for every rational
> P on the Branch A slice y≡0 mod 12 — via c := −L₀/L₁₃
> (unit pivot 44465; shadow c ≡ 19980 mod 3¹⁰), L1/L3
> [as picked], S1a/S1b/S1c [as picked], Γ = ⟨D0⟩,
> saturation⇒vanishing, cond2 q_computed prod N=1280/1290
> verifier ok=1, unconditional-via-certify, isoUsed=0/
> depUsed=0, shape pins, B1/B2a/B2b/B3 dispositions [as
> picked], P0 gate via α₀-unit [as pinned]. Labelled
> hypothesis/structure field: c ∈ ℚ₃ asserted, not
> constructed in-Lean from the shadow (no Mathlib Coleman
> log); never a vacuous Prop, never sorry/axiom, never
> asserting only the mod-3¹⁰ congruence.

- **Ceiling:** C1-slice vanishing at t8 modulo every cited
  label/disposition. Assembly corollary `CurveSolA3 8 →
  False` modulo labelled fields (C1-fused, C2 shape, C3-or-
  lemma) via `series_ne_zero_known3`; `curve_A` wiring is a
  separate last gate. Never "t8 closed", "α ∈ Ann",
  "true-Ann done" without the label sentence attached.

**F-stmt-2: C1 structure with provenance subfields (c1 §2 shape).**

> `AnnihilatorVanishes 8 3 10 alpha_t8 slice_t8 value_t8`
> with fields `exact_lift` / `membership` / `value_id` /
> `vanishes` as in c1 §2, α = full length-14 row identity
> (basis + unit factor pinned in header; length-7 truncation
> is finite-gate data only, hol dot 40554 ≢ 0 mod 3¹⁰),
> `value` pinned under Obligation-0 proxy definition
> [main records pin: ℚ₃/ℤ₃ restatement vs explicit proxy —
> c2 §2.2 recommends (a), prices (b) as encoding hack;
> undecided pin blocks discharge], prec/guard/pivot as
> named parameters, no GRH/B1/B2a in the type (consumed by
> name/strength in header).

- **Ceiling:** same slice-vanishing content as F-stmt-1 with
  sub-debts separately dischargeable; `vanishes` projection
  quoted alone reverts to Stage-1 on sight (c1 §2 note 1).
  Cost: vocabulary (`ExactRow`/`SliceVanishing`/
  `colemanValue`) must be pinned by main; supplied-data
  vacuity (unpinned `value`/`tail`/`diskOf`) is the failure
  mode this shape exists to prevent — unpinned = no claim.

**F-stmt-3: upstream-only fields, vanishes proved (c2 §3 shape).**

> Fields: `alpha_annihilates_D0` (D0 only, never strengthened
> to Γ̄/i(P)/J), `pairing_add`, `pairing_zsmul`,
> `value_eq_pairing`, `saturation_of_stoll`
> (∃n≠0, m: n·i(P) = m·D0 on slice) over abstract
> J/i/D0/pairLog [main pins vocabulary + cond2 tag parameter
> `q_computed`]; `annihilator_vanishes_of_stoll_t8` is then
> a theorem proved in-file (n·F_α(P)=0, n≠0, char 0), not a
> field. Header cites finite cond1/cond2 theorem names,
> S1a/S1b/S1c picks, GRH/iso status (none at t8), B1/B2a
> strengths consumed.

- **Ceiling:** strongest honesty posture (no field restates
  the conclusion); label debt is exactly the upstream fields.
  Cost: most Lean design work before generation; abstract
  J/pairLog identification is the discharge construction,
  never definitional from exports. Requires S1c-B pick;
  pairing with S1c-A double-labels the vanishing step.

Forbidden under every name/statement pick (exec §3.1/§3.3,
audit_prep §2.2/§3, c1 §4, c2 §5): length-7 truncation into
`ColemanLogCertA3.logs`; `genCount=0` vacuous fill; kerDim=3
as rank bound; second kernel row without its own C1; fused
field asserting only the mod-3¹⁰ congruence; vacuous `Prop`;
sorry/axiom; second normalisation (one a₀=1 shared by shape,
vanishes, P0 — any rescale is a new sheet); P0 field claiming
c_e polygon or j0 pass; dropping GRH/iso/S1/Stage-1 flags in
a downstream copy (at t8: inventing GRH/iso flags is the
symmetric error).

## 8. Cross-constraints (incompatible / ceiling-changing combos)

1. S1a-A bare + B1-(b) or B2a-(ii): inconsistent — S1a ceiling
   must drop to "modulo B1 field / B2a residue" in-sentence.
2. S1c-A + F-stmt-3, or S1c-B + F-stmt-1 without a recorded
   labelled-vs-proved boundary: double-counts or hides the
   saturation⇒vanishing step. Pick one boundary.
3. L1-B split + any downstream single-"L1" citation: ceiling
   defect; citations must name L1-row / L1-D0-id.
4. L3-B folded + OBLIGATIONS row for "L3": phantom row;
   either separate label (L3-A) or no row, recorded.
5. B2a-(i) absorbed + rank-bound consumer quoting this leaf
   for B2a-ker: banned (ker ≠ rows). B2b/B3-(i) N/A + any
   rank/Selmer-dim sentence from this leaf: banned.
6. F-name-2/3 + unrecorded F-name-1 citations in exec sheets:
   rename must be recorded once; two names for one field is
   how labels get dropped between copies.
7. Any pick + shape pins left unpicked (owed item 6) or P0
   name/statement unpinned: step 3 not exited; step 4 must
   not start. Generator refuse-to-emit asserts (audit_prep
   §2 checklist: basis_factor shape, raw dot 0 at c=19980,
   49707/11880 refused, pivot unit, RREF kernel, named row
   verbatim) are step-4 obligations, not label text — no
   label pick waives them.
8. Any text above quoted without "candidate / main pick
   pending" before §0 is filled: misquote of this sheet.
   After §0, quote the picked text + ceiling together.

## Friction footer

- Trouble: step 3 has been "main-supplied label text" across
  exec/next_exec/audit_prep sheets with the owed set restated
  each time and no pickable wording, so the blocker reads as
  drafting effort when it is actually a set of strength/
  disposition decisions (slice vs global, ker vs rows,
  labelled vs proved vanishing, B1 (a) vs (b)) that drafting
  cannot settle. Rule applied: this sheet supplies exact
  candidate texts only, each with its ceiling and its
  incompatibilities, and a blank decision record — main's
  pick, not the text's existence, is the step-3 event.
  Expected effect: step 3 becomes one recorded sitting;
  no swarm agent fills a label value by writing it down.
- Trouble: sibling designs (c1/c2/b2a/b2b) each ban the same
  failure — strength conflation and flag-dropping in copies —
  in four vocabularies, so a t8 label set assembled from them
  can be internally inconsistent (S1a bare over a carried B1
  field; C2 spelling swapped; B2a-ker quoted for σ) while
  every individual text looks correct. Rule applied: §8
  cross-constraints priced as part of the pick, strengths
  named inside the candidate texts themselves (C1-slice,
  B1-strong, B2a-rows, q_computed tag), bare "B2"/"C2"
  banned throughout. Expected effect: inconsistency is
  visible at pick time, not at LTS packaging.
- Trouble: offering options risks the options sheet being
  cited as the label ("per label_options L1-A") with the
  ceiling and pending-pick status stripped — the copy-drop
  failure one level up. Rule applied: status banner + §0
  blank record + §8.8 misquote rule; every option states
  "if picked" ceilings. Expected effect: citation without
  a recorded pick is recognisably incomplete on sight.
- Guessed: option splits (L1-B, S1b-B), F-name-2/3 spellings,
  and that main wants options at this granularity rather
  than a single draft to amend. Not guessed: label content
  specs, strengths, t8 numbers/tags/flags, disposition
  options, forbidden shapes, and ceilings — all read from
  the sources cited in the header. No label filled as fact;
  no generator, Lean, CAS, or git action taken.
