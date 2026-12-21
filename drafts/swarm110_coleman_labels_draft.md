# swarm110 — Coleman t8: 11 label texts, paste-ready for main

Light draft only. No git/Lean/heavy/GHA/CAS run; nothing else
written. H2 OPEN. **This sheet fills nothing:**
`labels_missing=11`, `lean_fused_ready=0`, `true_ann=0`,
`delta_paid=0`, promotions=0, t8 not closed. The texts below
become labels only when main adopts them (verbatim or edited)
into `drafts/gen_t8_promotion.py:150-164` and records the
adoption; until then every text is a proposal, and quoting one
without "proposal, main adoption pending" is a misquote.

Why this sheet exists despite swarm108's "another label sheet
pays nothing": swarm73 (`t8_promotion_label_options.md`) gave
main a menu (2–3 options × 11 slots + cross-constraints);
swarm108 gate 1 asks for verbatim text. This sheet collapses
the menu to **one coherent recommended pick per slot**, as a
single Python block main can paste over the two `None` dicts
in one edit. Each pick is marked `DECISION` with the rejected
alternative in one line, so editing = changing a marked line,
not re-deriving consistency. Picks are swarm73's A/full
variants + F-name-1/F-stmt-1, the combination its §8
cross-constraints certify as internally consistent.

Adoption protocol (main, minutes): (1) paste §1 over
`gen_t8_promotion.py:150-164`, editing any DECISION line main
disagrees with; (2) add one OBLIGATIONS row per labelled
field, cited by name in the fused field doc comment (P4 step
3, swarm108 gate 1); (3) run the light check —
`coleman_t8_promotion.py` RESULT flips to
`lean_fused_ready=1 labels_missing=0` is the measure, not
this sheet; (4) only then implement `emit_fused()` (gate 3).
Gate 2 note: swarm109 landed the m-pin (m=374, consumed
classes only, RESULT … EXIT:0), so gate 1 is now the sole
label-side blocker; rKnown=1 citation and swarm99 harness
landing remain gate-2 remainders per swarm108 — neither is
one of the 11 and neither is settled here.

## 1. Paste-ready block (replaces gen_t8_promotion.py:150-164)

```python
MAIN_LABELS = {
    "L1": (
        "L1 (t8): The pinned export row D0_log_row_mod (length 14, "
        "prec 10/guard 15, scaling exponent 1, min valuation -1) is "
        "the common-scalar-scaled reduction mod 3^10 of the exact "
        "Coleman-log coordinates (L_0,...,L_13) in Q_3^14 of "
        "D0 = [(0,1) - infinity] on C_8, in the basis dual to "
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

## 2. Decision marks (what main is actually deciding)

1. **L1 — DECISION: single full label (swarm73 L1-A).**
   Alternative L1-B split (L1-row / L1-D0-id, failure
   isolation, two rows, every citation names its half);
   L1-C minimal priced-and-rejected in swarm73. Ceiling if
   adopted: identification only; exact vanishing still needs
   L3, slice-vanishing S1a–c.
2. **L3 — DECISION: separate full label (L3-A).** Alternative
   L3-B folded into L1 (then no L3 OBLIGATIONS row may exist;
   citations say "L1 incl. pairing form"). With L1 + unit
   pivot 44465 supports c := −L₀/L₁₃, v₃(c)=3, shadow 19980
   mod 3¹⁰ — never "α = ω₀ + 19980·ω₁₃" unqualified.
3. **S1a — DECISION: full text (S1a-A), amended to name the
   §2.6 dispositions inline** ("absorbed here", "discharged
   … per disposition") so the pasted set is consistent as a
   unit. If main flips decision 6 to carried fields, S1a
   must drop to "modulo B1 field / B2a residue" in-sentence
   (swarm73 §8.1) — edit both or neither.
4. **S1b — DECISION: single full label (S1b-A), tag
   q_computed, N/depth inside the label.** Alternative split
   halving/constancy. C7's vacuous-tag text must never be
   copied here; re-run at different N = new label instance.
5. **S1c — DECISION: saturation + vanishing both labelled
   (S1c-A), paired with F-stmt-1.** Alternative S1c-B +
   F-stmt-3 (vanishing proved in-file, upstream fields only,
   most Lean design work). Pick one labelled-vs-proved
   boundary; mixing double-labels or hides the step (§8.2).
6. **b1_b2_disposition — DECISION: B1-(a) not-owed +
   B2a-(i) absorbed + B2b/B3 N/A-for-this-leaf** (cheapest
   coherent pairing; conditionality rests on the certify
   pin). Alternatives: B1-(b) labelled field and/or B2a-(ii)
   residue/field (machine-visible conditionality, label debt
   in assembly corollary, S1a edit per mark 3). Silence is
   not a disposition; bare "B2" banned in the text itself.
7. **fused_field_name_statement — DECISION: F-name-1
   `annihilator_vanishes_of_stoll_t8` + F-stmt-1 single
   fused existential** (exec §3.3 shape). Alternatives:
   F-name-2/3 (recorded rename required, §8.6), F-stmt-2
   C1 structure with provenance subfields (vocabulary +
   Obligation-0 value pin owed), F-stmt-3 (needs S1c-B).
   Name asserts route+curve only; doc comment carries
   strength, labels, dispositions.
8. **p0_gate_field_name — DECISION: `p0_gate_t8`,
   α₀-unit disjunct, own OBLIGATIONS row.** Main confirms
   the α₀-unit disjunct suffices without the c_e polygon
   (audit_prep §3 records the alternative); j0 never
   claimed. Two package terms, one per gate disk, lead signs
   +1/−1 — one package for both disks is a misquote
   (swarm108 gate 3).
9. **shape — DECISION: full pins as pasted, C3
   shrink-to-lemma preferred, labelled-field fallback,
   OBLIGATIONS row either way.** One a₀=1 normalisation
   across shape/vanishes/P0; any rescale is a new sheet.
   Shape was owed-item 6, not optioned in swarm73; this is
   the first paste-ready wording — main scrutiny here is
   worth more than on L1/L3.
10. **build_mechanism — DECISION: standalone copy, no
    import** (drafts are not an importable module; cond2
    bridge Prelude-only). Alternative: main wires an
    importable module first, then this text is re-issued
    naming it — do not paste "standalone" and import anyway.
    Check B (gate 4) covers the interface file either way.
11. **lead_spec_source — DECISION: BranchA p3 bridge
    `lead_spec`, signs are theory pin in shape.** Verify at
    adoption that the bridge statement still reads c₀=0 /
    ¬3∣c₁ per disk (grep-level check, minutes); if it moved,
    re-issue this + shape together. p3/p5/exact3 bridge
    spellings are not interchangeable sources.

Cross-constraints already satisfied by the pasted set
(swarm73 §8): S1a consistent with dispositions (1);
S1c-A/F-stmt-1 boundary single (2); no split labels, so no
half-citations (3, 4); B2a-absorbed + B2b/B3-N/A with
rank-quote bans inside the texts (5); one fused name (6);
shape + P0 pinned, so step 3 can exit on adoption (7);
proposal banner above (8).

## 3. Ceilings (quote whole or not at all)

Proposal only: labels_missing=11, lean_fused_ready=0,
true_ann=0, delta_paid=0, promotions=0, t8 Stage-1 D0 row +
α₀-unit gate PASS on known_y0_W±1 + cond2 prod N=1280/1290
finite layer + shadow c=19980 mod 3¹⁰ + vKnownDim=6/jetRank=1
data modulo shadow=exact identification + m=374 consumed-
class pin (swarm109) all banked as before, none moved by
this sheet; slice-true-Ann modulo labelled theory fields
only; t8 not closed; H2 open; nothing uploadable to Left to
Solve from t8. Adoption of §1 verbatim moves exactly one
number — labels_missing 11→0 (then lean_fused_ready via the
light check) — and no ceiling: fused emission, serialized
Lean check, axiom gate, mutations, docs fold (swarm108
gates 3–7) still owed in order.

## Friction footer

- Trouble: swarm108's rule says swarm t8 slots only on
  gate-2 artefacts until labels_missing=0, label sheets are
  STOP skeletons — yet the blocker persisted because main
  faced a menu, not a text. Rule applied: one pick per
  slot, paste-ready as a single block, alternatives demoted
  to one-line decision marks; measure stays the
  labels_missing flip on adoption, and if main does not
  adopt/edit within the next t8 slot, the correct next
  artefact is a dated STOP per unstatable label, not
  another draft.
- Trouble: pasting 11 texts at once risks one inconsistent
  edit (e.g. flipping B1 to (b) without the S1a sentence)
  silently upgrading a ceiling. Rule applied: consistency
  dependencies written inside the texts themselves
  (S1a↔disposition, S1c↔fused statement, shape↔lead_spec)
  and flagged as edit-both-or-neither in §2.
- Guessed: that main prefers adopting/editing one coherent
  set over picking from swarm73's menu; build_mechanism=
  standalone and lead_spec source file (both marked
  DECISION with verify-at-adoption checks); shape wording
  (first paste-ready form). Not guessed: label contents,
  strengths, t8 numerals/tags/flags, ceilings — from
  swarm108 audit, swarm73 options, exec/next_exec §2–3,
  audit_prep §3, gen_t8_promotion.py:150-164, swarm109
  RESULT line. Read/grep only; no script run, so
  labels_missing=11 is as recorded, not re-measured.
