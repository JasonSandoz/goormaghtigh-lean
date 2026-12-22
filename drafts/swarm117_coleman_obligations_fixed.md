# swarm117 lane33 — Coleman obligations rows 87-97, corrected block (NOT applied)

Draft only: this file is the only write; no edit to
`OBLIGATIONS.md`, gen file, Lean/GHA/git. Applies all 6
mechanical fixes + minor alignments from
`drafts/swarm117_coleman_obligations_review.md` to the
paste-ready block in `drafts/swarm117_coleman_obligations.md`.
Until main adopts the labels, rows are DRAFT-proposal; do not
paste with OPEN status before adoption. Ceilings unchanged.

## Fix map (review -> this draft)

1. Row 91 Status lead `OPEN-PUBLISHED —` (Stoll Thm 2.1,
   rows 73/76 precedent); rows 93/96/97 normalised to
   `OPEN — record:`.
2. Header amendment (option a) drafted below as companion
   edit A — must land in the same adoption edit, not silently.
3. Rows 94/95 Obligation cells now carry gen keys
   `fused_field_name_statement` / `p0_gate_field_name`
   (verified `drafts/gen_t8_promotion.py:158-164` this slot);
   §12 intro cites `:150-164`. (Alternative rename of gen
   keys at adoption then requires deleting these parentheticals
   in the same edit.)
4. §10 headline addition + dated delta drafted below as
   companion edits B/C — same adoption edit.
5. Rows 93/95 "discharged" reworded to finite-gate/finite-side
   satisfied + row/disposition remains OPEN.
6. `<date>` remains a hard checklist placeholder (adoption
   date, filled by main in the paste edit — not fillable here);
   rKnown/coeffVal deferral-to-emission recorded explicitly
   in §12 intro (row 98 alternative noted there).
Minor: row 94 discharge route aligned (93 cited disposition,
excluded from discharge); Types normalised to
`hypothesis (Coleman)` (+ `+ finite check` row 95).

## Companion edits (same adoption edit, exact text)

A. Ledger header, replace first sentence
"One row per labelled hypothesis in Lean." with:

```markdown
One row per labelled hypothesis in Lean, plus disposition/
decision records for adopted labelled-field bundles (§12),
typed as such and discharging nothing.
```

B. §10 "Genuinely open on H2 critical path" bullet: append
`, 87-92, 94, 95 (Coleman t8 fused labels, §12; 91 OPEN-PUBLISHED)`
before its closing period; add new bullet after it:

```markdown
- Disposition/decision records (discharge nothing): rows
  93, 96, 97 (§12).
```

C. Dated delta at file head (fill `<date>`/`<head>` at adoption):

```markdown
Dated delta <date>: §12 rows 87-97 added at head `<head>`
(Coleman t8 fused promotion labels adopted; 87-92, 94, 95
OPEN, 91 OPEN-PUBLISHED, 93/96/97 OPEN records; header
amended to admit disposition/decision records; rKnown/
coeffVal deferred to emission, row 98 owed then). Adoption
flips presence only (labels_missing 11 -> 0); emission,
serialized Lean check, axioms, mutations still owed; t8 not
closed, H2 open, nothing uploadable.
```

## Corrected paste-ready block (§12, rows 87-97)

```markdown
## 12. Coleman t8 fused promotion labelled fields (adopted <date>)

One row per labelled field of the t8 fused certificate; exact
label texts are the adopted entries in
`drafts/gen_t8_promotion.py:150-164` (`MAIN_LABELS` / `MAIN_DECISIONS`;
rows 94/95 cite gen keys `fused_field_name_statement` /
`p0_gate_field_name` respectively),
drafted in `drafts/swarm117_coleman_labels.md` §1. Finite
shadows, verifier ok=1, and cond1/cond2 PASS discharge none of
these rows. Ceiling while any row is OPEN: C1-slice vanishing at
t8 (y=0 mod 12) modulo the cited labels; never "t8 closed",
"alpha in Ann", or "true-Ann done" without the label sentence. The rKnown/coeffVal fold-in
citation is NOT covered by rows 87-97: deferred to emission
(no discharge-header anchor until `emit_fused()` exists);
add row 98 then, or earlier by main decision — its absence
here is deferral, not coverage.

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 87 | `L1` (t8): pinned length-14 export row `D0_log_row_mod` (prec 10/guard 15, scaling exponent 1, min valuation -1) is the common-scalar-scaled reduction mod 3^10 of the exact Coleman-log coordinates of D0 = [(0,0) - infinity] on C_8 in desk (x,y) coordinates (=[(1,0) - infinity] for X = 2x+1; gate centres (y,W) = (0,±1), not desk points), basis dual to omega_j = y^j dy/W; same divisor class as Stoll Gamma = <D0> generator (d0Coords [1,0,1]) | hypothesis (Coleman) | Mathlib Coleman-log library / formalised Coleman integration identifying the Sage export with the exact log; no finite discharge | finite-curves | OPEN — labelled theory; not discharged by finite shadow, basis audit, or verifier ok=1 |
| 88 | `L3` (t8): Coleman pairing in L1 coordinates is the plain dot product `<sum a_j omega_j, log D0> = sum a_j L_j`, no cup-product/residue matrix; `basis_factor` (length 14, entries 2*4^(i+1-8), 3-adic units) applied once to the log row only, never re-applied to alpha/kernel vectors | hypothesis (Coleman) | formalised pairing identification + Sage-basis pin X^i dX/(2V) discharged in-Lean; L2 code-trace audit (exporter L311-313 / L322-328 / L207-210) is cited evidence, not discharge | finite-curves | OPEN — labelled theory beyond the audited code trace |
| 89 | `S1a` (t8): exported sigma coordinates are Stoll's sigma coordinates (delta_2 identification; exported local rows are the true local conditions at B2a-rows strength, absorbed per row 93); computed ambient exhaustive, ambient >= Sel^(2)(J_8/Q) at B1-strong strength, unconditional at t8 via full bnfcertify=1; isoUsed=0, depUsed=0 | hypothesis (Stoll identification) | formalised Stoll sigma / Selmer identification; finite cond1 evidence cited by theorem name only | finite-curves | OPEN — identification is labelled theory, not discharged by cond1 = 1 or verifier ok=1; edit-both-or-neither with row 93 |
| 90 | `S1b` (t8): qSet >= q(i(X)+Gamma), Gamma = <D0>, Stoll disk X (y=0 mod 4), by halving completeness (depth 4 < 40), N=1280/1290 stability, Cor 3.2 constancy mod 4; cond2 tag q_computed, prod N=1280/1290, verifier ok=1 | hypothesis (Stoll identification) | formalised halving-completeness + constancy; Q-verifier PASS checks neither constancy nor residuals | finite-curves | OPEN — labelled theory; cond2_t8 is the finite intersection check Y cap im sigma <= {0, sigma(d0)} only, PASS does not imply vanishing |
| 91 | `S1c` (t8): Stoll Thm 2.1 saturation form (torsion-Gamma form inapplicable, Gamma = <D0> non-torsion): cond1 + cond2 at t8 imply i(P) in Gamma-bar for every rational slice point P (y=0 mod 12), hence F_alpha(P) = 0 given <alpha, log D0> = 0 exactly | hypothesis (published: Stoll Thm 2.1) | formalise Stoll Thm 2.1 saturation form or cite-route per LTS theory-field rules | finite-curves | OPEN-PUBLISHED — labelled theory; C1-slice vanishing on the named slice only: not alpha in Ann, not vanishing on all of J(Q), not disk-empty, not i(P) in Gamma on the nose; edit-both-or-neither with row 94 |
| 92 | `shape` (t8, C2/C3 side): Stoll disk X: y=0 mod 4, slice y=0 mod 12 subset X; Coleman disks exactly known_y0_W1 / known_y0_W-1 (y=1 pair and y=2 ramified disk slice-disjoint); one alpha_0=1 unit row gates both disks; per-disk lead c_1 = +1 / -1 (sign pin is theory; finite check needs only not 3\|c_1); c_0 = 0 exactly both centres; C2 series_tail_bounds tail = (y*3)*K and series identification labelled; C3 diskOf_spec shrunk to proved lemma if possible, else labelled field; one normalisation a_0=1 shared by shape, vanishes, P0 gate | hypothesis (Coleman) | C3 shrink-to-lemma (y%12=0 => 3\|y; x%3 in {0,2} mod 3) discharges that part only; C2 series identification needs formalised Coleman series (no Mathlib Coleman library; Sage numerics are not a shape discharge) | finite-curves | OPEN — labelled theory; any rescale of a_0=1 is a new sheet; partners rows 95, 97 |
| 93 | `b1_b2_disposition` (t8): B1 not-owed for this leaf (B1-strong finite gate discharged unconditional at t8; disposition OPEN via full bnfcertify=1, theory_fields_b1_design.md §§3.1/5 + certify pin); B2a-rows fully absorbed by S1a (row 89), no separate B2a field/row for this leaf; B2b not consumed by the fused field (B2b-exact at t8, kerPsiDim=0, certify route modulo B1/B2a, remains for rank-bound consumers); B3 not consumed, remains OPEN globally, labelled-field only; bare "B2" banned (B2 = B2a + B2b + B3) | disposition record | n/a — records scope; discharges nothing beyond the stated t8/S scope | main | OPEN — record: t8/S only, transfers to no other curve or enlarged S, says nothing about B1-weak or B2a-ker consumers elsewhere; neither N/A record discharges, weakens, or transfers B2b/B3; edit-both-or-neither with row 89 |
| 94 | `annihilator_vanishes_of_stoll_t8` (fused field; gen key `fused_field_name_statement`, `drafts/gen_t8_promotion.py:158-164`): exists exact alpha in H^1_dR(C_8) tensor Q_3, alpha_hol = e_0 exactly, <alpha, log D0> = 0 exactly, F_alpha(P) = 0 for every rational P on slice y=0 mod 12, via c := -L_0/L_13 (unit pivot 44465; shadow c = 19980 mod 3^10, shadow only), rows 87-93, 95 as adopted, Gamma = <D0>, cond2 q_computed prod N=1280/1290 verifier ok=1, unconditional-via-certify, isoUsed=0/depUsed=0 | hypothesis (fused labelled field) | discharge of rows 87-92 and 95 finite side (row 93 is a cited disposition, intentionally excluded from discharge) plus in-Lean construction of c; until then labelled hypothesis/structure field only | finite-curves | OPEN — c in Q_3 asserted, not constructed in-Lean from the shadow; never a vacuous Prop, never sorry/axiom, never asserting only the mod-3^10 congruence; ceiling C1-slice vanishing at t8 modulo every cited label/disposition; edit-both-or-neither with row 91 |
| 95 | `p0_gate_t8` (P0 gate field; gen key `p0_gate_field_name`, `drafts/gen_t8_promotion.py:158-164`, carried in the fused certificate alongside row 94, cited in its doc comment): finite side satisfied on the alpha_0-unit disjunct at t8; row remains OPEN — alpha0_hol_mod3=1, unique pass row, gate disks known_y0_W1 / known_y0_W-1, per-disk lead [0,1]/[0,-1], c_0=0 exactly both centres, finite content alpha0_unit: not 3\|1 with alpha_0 read from the pinned export; c_e Newton polygon not computed/not needed on this disjunct; j0 criterion not used, insufficient alone, no j0 constructor | hypothesis (Coleman) + finite check | finite side: alpha0_unit check on pinned export + mutation alpha_0 1->3 must bind (gate 6); exact c_0=0 / lead signs remain theory via row 92 | finite-curves | OPEN — P0 pass alone is not promotion, not true-Ann, not "t8 closed"; partner row 92 (a_0=1 normalisation) |
| 96 | `build_mechanism` (t8 fused file): standalone copy, no cross-file import — copies cond2_t8 / cond2_t8_excluded bodies it consumes (cond2 bridge Prelude-only, namespace GoormaghtighH2StollCond2, pinned sha in header, stated in header); length-14 orthogonality shadow as standalone theorems consumed by row 94 doc comment; single-row fused cert (one alpha_0-unit row + vanishes + shape, reuse series_ne_zero_known3); no second kernel row without its own C1; kerDim=3 never quoted as a rank bound | decision record | n/a — enforced at emission/review: forbidden ColemanLogCertA3.logs length-7 truncation instantiation (dot 40554 != 0 mod 3^10) and genCount=0/empty vacuous fill; full length-14 row mandatory everywhere | main | OPEN — record: droppable to decisions-only at adoption (see placement note); constraint binds regardless |
| 97 | `lead_spec_source` (t8): lead_spec lives in h2_coleman_branchA_p3_bridge.lean (series lead_spec field, per-disk c_0 = 0 and not 3\|c_1, consumed at Prime3DiskA.zeroZero / Prime3DiskA.zeroNegOne; anchor :235-241); finite side checks only not 3\|c_1 per disk, exact signs c_1 = +1 / -1 are the theory pin in row 92, not read off the finite check | decision record | n/a — if the bridge file's lead_spec statement changes, this row and row 92 are re-issued together | main | OPEN — record: no silent re-pointing at another bridge's lead_spec (p3/p5/exact3 spellings are different fields); droppable to decisions-only at adoption, partner row 92 |
```

## Adoption checklist (hard gates)

- [ ] Fill every `<date>` (block head + delta C) and `<head>`
  with adoption date/head in the paste edit; no placeholder
  survives.
- [ ] Land companion edits A+B+C in the same edit as §12.
- [ ] Paste only after main adopts labels into gen file
  `:150-164`; verify gen keys still match rows 94/95
  parentheticals (grep both files, identical strings).
- [ ] rKnown: confirm deferral-to-emission stands, else add
  row 98 (DRAFT, anchor TBD) and amend §12 intro + §10 + C.

## Friction footer

- Trouble: corrected block had to be re-derived by editing a
  copy of the proposal block; any future review fix risks
  the same copy-drift. Rule: apply review fixes by scripted
  exact-string replacements on the extracted block (as here),
  asserting each fix string present and rows 87-97 intact,
  never by retyping rows. Measure: next corrected-block lane
  quotes its replacement list + asserts.
- Trouble: fix 6 `<date>` and rKnown choice are adoption-time
  decisions a drafting lane cannot close; leaving them as
  prose invites silent omission. Rule: unfillable-at-draft
  items go in a hard-gate checklist with the exact placeholder
  token, plus the chosen default (deferral) written into the
  block itself so absence cannot read as coverage.
- Guessed: fix 2 option (a), rKnown deferral over row 98 now,
  `OPEN — record:` normalisation. Measured: gen keys at
  `drafts/gen_t8_promotion.py:158-164`, §10 bullet text,
  header first sentence, rows 87-97 presence post-edit.
  Not verified: label mathematics (main adoption gate).
