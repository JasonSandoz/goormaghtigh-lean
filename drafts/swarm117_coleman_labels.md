# swarm117 lane8 — Coleman t8: exact 11 label texts (proposal)

HEAD `acb792a`. Light draft only: no Lean/GHA/git/CAS, no gen-file
edit; this file is the only write. H2 OPEN, `labels_missing=11`,
`lean_fused_ready=0`, `true_ann=0`, promotions=0, t8 not closed,
nothing uploadable. These texts fill nothing until main adopts
them into `drafts/gen_t8_promotion.py:150-164` (verified this slot:
exactly the 11 `None`s `L1, L3, S1a, S1b, S1c, shape` +
`b1_b2_disposition, fused_field_name_statement,
p0_gate_field_name, build_mechanism, lead_spec_source`, in that
order) and records the adoption. Quoting any text below without
"proposal, main adoption pending" is a misquote.

## Provenance and the one edit vs swarm110

Source block: `drafts/swarm110_coleman_labels_draft.md` §1,
lines 41-214 (sha256 `4c4d13c7...24f0`), audited in
`drafts/swarm116_coleman_t8_labels_prep.md` (keys/order/lengths,
insertion point, `lead_spec` anchor
`h2_coleman_branchA_p3_bridge.lean:235-241` re-verified this
slot: per-disk `getD 0 = 0` and `not 3 | getD 1` for
`zeroZero or zeroNegOne`). Ten of the eleven texts below are
verbatim from that block. The single required edit
(swarm116 prep §3, from `drafts/swarm110_coleman_rknown.md` §2)
is applied to `L1` only: swarm110's `D0 = [(0,1) - infinity]`
is Coleman `(y,W)` centre notation and read in desk `(x,y)`
coordinates is a different, wrong divisor; L1 below spells out
desk `[(0,0) - infinity]`, `[(1,0) - infinity]` for `X = 2x+1`,
and the `(y,W) = (0,+-1)` gate centres. No other wording,
numeral, tag, or ceiling was changed. The block below was
machine-checked this slot: it compiles, defines exactly the 11
keys in gen-file order, every value a non-empty string.

No label is missing data at the text level: all 11 slots have a
complete draft text. What remains per label is main's
adopt/edit/STOP decision (decision marks and rejected
alternatives: swarm110 §2, summarised in the table after the
block), plus the post-adoption evidence in §3 — none of which
this sheet supplies.

## 1. Paste-ready block (replaces gen_t8_promotion.py:150-164)

```python
MAIN_LABELS = {
    "L1": (
        "L1 (t8): The pinned export row D0_log_row_mod (length 14, "
        "prec 10/guard 15, scaling exponent 1, min valuation -1) is "
        "the common-scalar-scaled reduction mod 3^10 of the exact "
        "Coleman-log coordinates (L_0,...,L_13) in Q_3^14 of "
        "D0 = [(0,0) - infinity] on C_8 in desk (x,y) coordinates "
        "(equivalently [(1,0) - infinity] for X = 2x+1; the "
        "Coleman gate centres are (y,W) = (0,1) and (0,-1), and "
        "(0,1) must not be read as a desk (x,y) point), in the "
        "basis dual to "
        "omega_j = y^j dy/W, with F_alpha(P) = <alpha, log[P-infinity]> "
        "and [P-infinity] = +/-D0 at the two known y=0 mod 3 centres. "
        "The /2 halving and the common 3^s scaling are common scalars "
        "applied to every coordinate. This D0 is the same divisor "
        "class as the generator of Stoll's Gamma = <D0> on the Selmer "
        "side (d0Coords [1,0,1]). Labelled theory: not discharged by "
        "the finite shadow, the basis audit, or verifier ok=1."
    ),
    "L3": (
        "L3 (t8): In the coordinates of L1, the Coleman pairing is "
        "<sum a_j omega_j, log D0> = sum a_j L_j, the plain dot "
        "product; no cup-product or residue matrix intervenes. "
        "basis_factor (length 14, entries 2*4^(i+1-8), all 3-adic "
        "units) was applied once, to the log row only, and is never "
        "re-applied to alpha or kernel vectors (L2 audit cited: "
        "exporter L311-313 / L322-328 / L207-210; residual "
        "Sage-basis pin X^i dX/(2V), common-factor-2 cancels in c, "
        "per-index discrepancy none indicated). Labelled theory "
        "beyond the audited code trace."
    ),
    "S1a": (
        "S1a (t8): The exported sigma coordinates are Stoll's sigma "
        "coordinates (delta_2 identification; exported local rows "
        "are the true local conditions at B2a-rows strength, absorbed "
        "here per the B1/B2 disposition), and the computed ambient "
        "is exhaustive: ambient >= Sel^(2)(J_8/Q), at B1-strong "
        "strength, discharged unconditional at t8 via full "
        "bnfcertify=1 per the B1/B2 disposition. isoUsed=0, "
        "depUsed=0: no ISO-ROW-OPEN, GRH, or depUsed label applies. "
        "Finite cond1 evidence cited by theorem name; the "
        "identification itself is labelled theory, not discharged "
        "by cond1 = 1 or verifier ok=1."
    ),
    "S1b": (
        "S1b (t8): qSet >= q(i(X)+Gamma) for Gamma = <D0> and the "
        "Stoll disk X (y=0 mod 4), by halving completeness "
        "(depth 4 < 40), N=1280/1290 stability, and Cor 3.2 "
        "constancy mod 4. Cond2 tag: q_computed, prod N=1280/1290, "
        "verifier ok=1. The Q-verifier PASS does not check "
        "constancy or residuals; cond2_t8 is the finite "
        "intersection check Y cap im sigma <= {0, sigma(d0)} only. "
        "Labelled theory: cond2 PASS does not imply vanishing."
    ),
    "S1c": (
        "S1c (t8): By Stoll Thm 2.1 in its saturation form "
        "(torsion-Gamma form inapplicable; Gamma = <D0> "
        "non-torsion), cond1 + cond2 at t8 imply i(P) in Gamma-bar "
        "for every rational slice point P (y=0 mod 12): exists "
        "n != 0, m in Z, n*i(P) = m*D0. With F_alpha(P) = "
        "<alpha, log[P-infinity]> (basepoint normalisation shared "
        "with shape; [S-infinity] 2-torsion, log zero) and "
        "<alpha, log D0> = 0 exactly, pairing gives n*F_alpha(P) = 0, "
        "hence F_alpha(P) = 0. Labelled theory. This is C1-slice "
        "vanishing on the named slice only: not alpha in Ann, not "
        "vanishing on all of J(Q), not disk-empty, not i(P) in "
        "Gamma on the nose."
    ),
    "shape": (
        "Shape (t8, C2/C3 side): Stoll disk X: y=0 mod 4, slice "
        "y=0 mod 12 subset X written out; Coleman disks exactly "
        "the two known y=0 mod 3 disks known_y0_W1 / known_y0_W-1 "
        "(y=1 pair and y=2 ramified disk slice-disjoint); one "
        "alpha_0=1 unit row gates both disks; per-disk lead "
        "c_1 = +1 at known_y0_W1 and c_1 = -1 at known_y0_W-1 "
        "(finite check is sign-insensitive, lead_spec needs only "
        "not 3|c_1; the sign pin is theory, asserted per centre); "
        "c_0 = 0 exactly at both centres; C2 series_tail_bounds "
        "tail = (y*3)*K and series identification labelled theory "
        "(no Mathlib Coleman library; Sage numerics are not a "
        "shape discharge); C3 diskOf_spec shrunk to proved lemma "
        "if possible (y%12=0 => 3|y; x%3 in {0,2} from equation "
        "mod 3), else labelled field -- either way an OBLIGATIONS "
        "row. One normalisation a_0=1 shared by shape, vanishes, "
        "and P0 gate; any rescale is a new sheet. Labelled theory."
    ),
}
MAIN_DECISIONS = {
    "b1_b2_disposition": (
        "B1 disposition (t8): B1 not-owed for this leaf. Basis: "
        "B1-strong (computed span is K(S,2), delta = 0, S = "
        "exporter's S_fin as pinned in the header) discharged "
        "unconditional at t8 via full bnfcertify=1 "
        "(theory_fields_b1_design.md sections 3.1/5 + certify pin "
        "in header). Sigma consumers still owe S1a/S1b/S1c + "
        "Coleman labels. This record is for t8/S only; it "
        "transfers to no other curve or enlarged S, and says "
        "nothing about B1-weak consumers elsewhere. "
        "B2a disposition (t8): B2a-rows at t8 is fully absorbed "
        "by S1a as adopted above (isoUsed=0, no iso-row soundness "
        "debt; rows_sound/rows_complete/omitted_complete for t8's "
        "exported S are the identification S1a labels). No "
        "separate B2a field or row for this leaf; B2a-ker "
        "consumers elsewhere are unaffected and unrecorded here. "
        "B2b disposition (t8 promotion leaf): not consumed by the "
        "fused sigma/Coleman field; B2b-exact at t8 (kerPsiDim=0, "
        "certify route, modulo B1/B2a) remains recorded for "
        "rank-bound consumers. B3 disposition (t8 promotion "
        "leaf): not consumed by this leaf (no rank bound "
        "asserted); B3 remains OPEN globally, labelled-field "
        "only. Neither N/A record discharges, weakens, or "
        "transfers either field. Bare 'B2' is banned: B2 = "
        "B2a + B2b + B3, disposed by parts above."
    ),
    "fused_field_name_statement": (
        "Fused field name: annihilator_vanishes_of_stoll_t8. "
        "Statement: exists exact alpha in H^1_dR(C_8) tensor Q_3, "
        "alpha_hol = e_0 exactly, <alpha, log D0> = 0 exactly, "
        "and F_alpha(P) = 0 for every rational P on the Branch A "
        "slice y=0 mod 12 -- via c := -L_0/L_13 (unit pivot "
        "44465; shadow c = 19980 mod 3^10, shadow only), "
        "L1/L3/S1a/S1b/S1c/shape as adopted, Gamma = <D0>, "
        "saturation=>vanishing per S1c, cond2 q_computed prod "
        "N=1280/1290 verifier ok=1, unconditional-via-certify, "
        "isoUsed=0/depUsed=0, B1/B2 disposition as adopted, P0 "
        "gate via alpha_0-unit as adopted. Labelled "
        "hypothesis/structure field: c in Q_3 asserted, not "
        "constructed in-Lean from the shadow (no Mathlib Coleman "
        "log); never a vacuous Prop, never sorry/axiom, never "
        "asserting only the mod-3^10 congruence. Ceiling: C1-slice "
        "vanishing at t8 modulo every cited label/disposition; "
        "never 't8 closed', 'alpha in Ann', or 'true-Ann done' "
        "without the label sentence attached."
    ),
    "p0_gate_field_name": (
        "P0 gate field name: p0_gate_t8, carried in the fused "
        "certificate alongside annihilator_vanishes_of_stoll_t8, "
        "cited in its doc comment, own OBLIGATIONS row. "
        "Discharged on the alpha_0-unit disjunct at t8: "
        "alpha0_hol_mod3=1, unique pass row, gate disks "
        "known_y0_W1 / known_y0_W-1, per-disk lead [0,1]/[0,-1], "
        "c_0=0 exactly both centres, finite content alpha0_unit: "
        "not 3|1 with alpha_0 read from the pinned export. c_e "
        "Newton polygon not computed and not needed on this "
        "disjunct; j0 criterion not used and insufficient alone; "
        "no j0 constructor. P0 pass alone is not promotion, not "
        "true-Ann, not 't8 closed'. Mutation alpha_0 1->3 must "
        "bind (gate 6)."
    ),
    "build_mechanism": (
        "Standalone copy, no cross-file import: the fused file "
        "copies the cond2_t8 / cond2_t8_excluded bodies it "
        "consumes (cond2 bridge is Prelude-only, namespace "
        "GoormaghtighH2StollCond2, pinned sha in header) and "
        "states so in its header; length-14 orthogonality shadow "
        "as standalone theorems in the t8 file, consumed by the "
        "fused field's doc comment. Forbidden: instantiating "
        "ColemanLogCertA3.logs with the length-7 truncation "
        "(dot 40554 != 0 mod 3^10) or genCount=0/empty vacuous "
        "fill; full length-14 row mandatory everywhere. "
        "Single-row fused cert (one alpha_0-unit row + vanishes "
        "+ shape, reuse series_ne_zero_known3); no second kernel "
        "row without its own C1; kerDim=3 never quoted as a rank "
        "bound."
    ),
    "lead_spec_source": (
        "lead_spec lives in h2_coleman_branchA_p3_bridge.lean "
        "(series lead_spec field, per-disk c_0 = 0 and not 3|c_1, "
        "consumed at Prime3DiskA.zeroZero / Prime3DiskA.zeroNegOne). "
        "The fused file consumes that shape: finite side checks "
        "only not 3|c_1 per disk; the exact signs c_1 = +1 / -1 "
        "are the theory pin recorded in shape, not read off the "
        "finite check. If the bridge file's lead_spec statement "
        "changes, this decision and shape are re-issued together; "
        "no silent re-pointing at another bridge's lead_spec "
        "(p3/p5/exact3 spellings are different fields)."
    ),
}
```

## 2. Per-label status: decision owed, edit-both-or-neither

| # | Key | Text status | Main decision owed | Partner |
|---|-----|-------------|--------------------|---------|
| 1 | `L1` | complete, coordinate fix applied | adopt single full label (L1-A) vs split L1-B | — |
| 2 | `L3` | complete, verbatim | separate label (L3-A) vs fold into L1 | — |
| 3 | `S1a` | complete, verbatim | full text, dispositions inline | `b1_b2_disposition` |
| 4 | `S1b` | complete, verbatim | single label, tag `q_computed`, N=1280/1290 inside | — |
| 5 | `S1c` | complete, verbatim | saturation+vanishing both labelled (S1c-A) | `fused_field_name_statement` |
| 6 | `shape` | complete, verbatim | full C2/C3 pins, C3 shrink-to-lemma preferred | `lead_spec_source`, `p0_gate_field_name` (a_0=1) |
| 7 | `b1_b2_disposition` | complete, verbatim | B1 not-owed + B2a absorbed + B2b/B3 N/A-this-leaf | `S1a` |
| 8 | `fused_field_name_statement` | complete, verbatim | `annihilator_vanishes_of_stoll_t8`, F-stmt-1 | `S1c` |
| 9 | `p0_gate_field_name` | complete, verbatim | `p0_gate_t8`, alpha_0-unit disjunct, own OBLIGATIONS row | `shape` |
| 10 | `build_mechanism` | complete, verbatim | standalone copy, no cross-file import | — |
| 11 | `lead_spec_source` | complete, verbatim | BranchA p3 bridge `lead_spec` | `shape` |

Missing-data statement, precisely: no slot lacks draft text,
numerals, or a named source artefact. The gaps are not textual:
(a) main has not adopted/edited/STOPped any of the 11;
(b) `OBLIGATIONS.md` has no row yet for any labelled field,
`annihilator_vanishes_of_stoll_t8`, `p0_gate_t8`, or `rKnown`
(swarm116 prep §5), and whether `build_mechanism` /
`lead_spec_source` get rows or are decisions-only is unresolved
in the sheets; (c) the rKnown/coeffVal fold-in citation
(swarm110 rknown §3) has no existing discharge-header anchor to
paste into until `emit_fused()` exists — adoption-now /
paste-at-emission, not a 12th label; (d) mathematical
correctness of the texts is main's review gate — this lane
checked provenance, keys, consistency, and the L1 coordinate
fix only.

## 3. What adoption does and does not buy

Adopting §1 wholesale flips exactly the presence measure:
light check `labels_missing=11 -> 0`, `lean_fused_ready=0 -> 1`
(`missing_main_labels()` counts non-`None` values; it does not
check correctness). It does not emit: `emit_fused()` still
refuses unconditionally (gen lines 543-564 per swarm116 prep),
and `coleman_t8_promotion.py --selftest` goes stale-red by
design (asserts not-ready) until main updates it and the stale
header lines in the same adoption step. Ceiling after a clean
flip, whole: `true_ann=0`, promotions=0, slice y=0 mod 12,
shadow c=19980 mod 3^10 only, t8 not closed, H2 open, nothing
uploadable; fused emission, serialized Lean check, axioms, and
mutations remain owed in order. Any label main judges
unstatable gets a dated STOP naming it, not a paraphrase.

## Friction footer

- Trouble: this is the third sheet carrying the same 11 texts
  (swarm73 menu, swarm110 paste block, swarm116 adoption prep),
  so "draft the labels" re-runs risk re-deriving or silently
  drifting wording instead of forcing the adopt/edit/STOP act
  that is the actual blocker. Rule: label lanes henceforth
  either apply a named, sourced edit to the swarm110 block
  (as the L1 coordinate fix here, diff stated in Provenance)
  or record main's per-label decision; a sheet that does
  neither is not spawned. Measure: next t8 label artefact
  quotes `labels_missing` from a light check, not a draft.
- Trouble: the one real defect found across three sheets was
  notational, not mathematical — `[(0,1)-infinity]` is correct
  in `(y,W)` and wrong in desk `(x,y)`, and nothing in the
  paste block itself flagged the coordinate system. Rule:
  every divisor/point named in a label text carries its
  coordinate system inline at first mention; check = grep the
  adopted block for divisor brackets and confirm each has a
  coordinate tag in the same sentence.
- Guessed: nothing numeric; that main wants the swarm116-flagged
  L1 fix pre-applied rather than flagged again (the task asked
  for exact texts, and prep §3 names it the one required edit).
  Measured: HEAD, gen-file `None` keys/order/lines by AST,
  swarm110 block compile + key/length check, `lead_spec`
  statement at bridge lines 235-241, source sha256 prefixes.
  Not verified: mathematical correctness of the 11 texts,
  light-check RESULT this slot (not re-run; `labels_missing=11`
  is by AST count of the gen file, equivalent by
  `missing_main_labels()` construction).
