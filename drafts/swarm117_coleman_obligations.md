# swarm117 lane17 — Coleman t8: exact OBLIGATIONS rows per label (proposal, NOT applied)

Light draft only: this file is the only write; no Lean/GHA/git/CAS,
no edit to `OBLIGATIONS.md` or the gen file. Source texts:
`drafts/swarm117_coleman_labels.md` §1 (11 complete label texts,
main adoption pending; `labels_missing=11`, `lean_fused_ready=0`,
`true_ann=0`, promotions=0, t8 not closed, H2 open, nothing
uploadable). Rows below are paste-ready for the adoption edit
only; quoting any row without "proposal, main adoption pending"
is a misquote. Verified this slot: `OBLIGATIONS.md` numbered
rows run 1–86 (§§1–8), then §9 excluded, §10 headline, §11 P-id
annex, friction footers; grep confirms no existing row for any
of the 11 keys, `annihilator_vanishes_of_stoll_t8`, `p0_gate_t8`,
or `rKnown` (matches swarm116 prep §5).

## Placement and numbering (main's call, proposed here)

New section `## 12. Coleman t8 fused promotion labelled fields`
inserted after the §11 annex and before the friction footers,
rows numbered 87–97 continuing from row 86. Column format and
status vocabulary copied from the existing ledger header
(`# | Obligation | Type | Discharge route | Owner | Status`;
OPEN / DRAFT / DISCHARGED / …). Each row's Status is written as
it should read **at adoption** (OPEN, labelled theory); until
main adopts, every row is DRAFT-proposal. `<date>` = adoption
date, filled by main in the same edit that pastes the labels
into `drafts/gen_t8_promotion.py:150-164` and records adoption.
Label text itself is not duplicated into the ledger: each row
cites the adopted gen-file entry by key, which is the single
source of the exact wording (duplicating 11 long texts into
OBLIGATIONS.md would create a second driftable copy).

Ambiguity flagged in swarm116 prep §5, resolved as a proposal:
rows 96–97 (`build_mechanism`, `lead_spec_source`) are drafted
as rows but typed `decision record`, since neither is a labelled
hypothesis; main may instead record them decisions-only and drop
both rows without renumbering anything else (they are last).
Recommendation: keep them — both carry binding constraints
(length-14 mandatory, no silent `lead_spec` re-pointing) that an
auditor needs to find from the ledger.

## Paste-ready block (OBLIGATIONS.md, new §12)

```markdown
## 12. Coleman t8 fused promotion labelled fields (adopted <date>)

One row per labelled field of the t8 fused certificate; exact
label texts are the adopted entries in
`drafts/gen_t8_promotion.py` (`MAIN_LABELS` / `MAIN_DECISIONS`),
drafted in `drafts/swarm117_coleman_labels.md` §1. Finite
shadows, verifier ok=1, and cond1/cond2 PASS discharge none of
these rows. Ceiling while any row is OPEN: C1-slice vanishing at
t8 (y=0 mod 12) modulo the cited labels; never "t8 closed",
"alpha in Ann", or "true-Ann done" without the label sentence.

| # | Obligation | Type | Discharge route | Owner | Status |
|---|------------|------|-----------------|-------|--------|
| 87 | `L1` (t8): pinned length-14 export row `D0_log_row_mod` (prec 10/guard 15, scaling exponent 1, min valuation -1) is the common-scalar-scaled reduction mod 3^10 of the exact Coleman-log coordinates of D0 = [(0,0) - infinity] on C_8 in desk (x,y) coordinates (=[(1,0) - infinity] for X = 2x+1; gate centres (y,W) = (0,±1), not desk points), basis dual to omega_j = y^j dy/W; same divisor class as Stoll Gamma = <D0> generator (d0Coords [1,0,1]) | hypothesis (Coleman theory) | Mathlib Coleman-log library / formalised Coleman integration identifying the Sage export with the exact log; no finite discharge | finite-curves | OPEN — labelled theory; not discharged by finite shadow, basis audit, or verifier ok=1 |
| 88 | `L3` (t8): Coleman pairing in L1 coordinates is the plain dot product `<sum a_j omega_j, log D0> = sum a_j L_j`, no cup-product/residue matrix; `basis_factor` (length 14, entries 2*4^(i+1-8), 3-adic units) applied once to the log row only, never re-applied to alpha/kernel vectors | hypothesis (Coleman theory) | formalised pairing identification + Sage-basis pin X^i dX/(2V) discharged in-Lean; L2 code-trace audit (exporter L311-313 / L322-328 / L207-210) is cited evidence, not discharge | finite-curves | OPEN — labelled theory beyond the audited code trace |
| 89 | `S1a` (t8): exported sigma coordinates are Stoll's sigma coordinates (delta_2 identification; exported local rows are the true local conditions at B2a-rows strength, absorbed per row 93); computed ambient exhaustive, ambient >= Sel^(2)(J_8/Q) at B1-strong strength, unconditional at t8 via full bnfcertify=1; isoUsed=0, depUsed=0 | hypothesis (Stoll identification) | formalised Stoll sigma / Selmer identification; finite cond1 evidence cited by theorem name only | finite-curves | OPEN — identification is labelled theory, not discharged by cond1 = 1 or verifier ok=1; edit-both-or-neither with row 93 |
| 90 | `S1b` (t8): qSet >= q(i(X)+Gamma), Gamma = <D0>, Stoll disk X (y=0 mod 4), by halving completeness (depth 4 < 40), N=1280/1290 stability, Cor 3.2 constancy mod 4; cond2 tag q_computed, prod N=1280/1290, verifier ok=1 | hypothesis (Stoll identification) | formalised halving-completeness + constancy; Q-verifier PASS checks neither constancy nor residuals | finite-curves | OPEN — labelled theory; cond2_t8 is the finite intersection check Y cap im sigma <= {0, sigma(d0)} only, PASS does not imply vanishing |
| 91 | `S1c` (t8): Stoll Thm 2.1 saturation form (torsion-Gamma form inapplicable, Gamma = <D0> non-torsion): cond1 + cond2 at t8 imply i(P) in Gamma-bar for every rational slice point P (y=0 mod 12), hence F_alpha(P) = 0 given <alpha, log D0> = 0 exactly | hypothesis (published: Stoll Thm 2.1) | formalise Stoll Thm 2.1 saturation form or cite-route per LTS theory-field rules | finite-curves | OPEN — labelled theory; C1-slice vanishing on the named slice only: not alpha in Ann, not vanishing on all of J(Q), not disk-empty, not i(P) in Gamma on the nose; edit-both-or-neither with row 94 |
| 92 | `shape` (t8, C2/C3 side): Stoll disk X: y=0 mod 4, slice y=0 mod 12 subset X; Coleman disks exactly known_y0_W1 / known_y0_W-1 (y=1 pair and y=2 ramified disk slice-disjoint); one alpha_0=1 unit row gates both disks; per-disk lead c_1 = +1 / -1 (sign pin is theory; finite check needs only not 3\|c_1); c_0 = 0 exactly both centres; C2 series_tail_bounds tail = (y*3)*K and series identification labelled; C3 diskOf_spec shrunk to proved lemma if possible, else labelled field; one normalisation a_0=1 shared by shape, vanishes, P0 gate | hypothesis (Coleman shape) | C3 shrink-to-lemma (y%12=0 => 3\|y; x%3 in {0,2} mod 3) discharges that part only; C2 series identification needs formalised Coleman series (no Mathlib Coleman library; Sage numerics are not a shape discharge) | finite-curves | OPEN — labelled theory; any rescale of a_0=1 is a new sheet; partners rows 95, 97 |
| 93 | `b1_b2_disposition` (t8): B1 not-owed for this leaf (B1-strong discharged unconditional at t8 via full bnfcertify=1, theory_fields_b1_design.md §§3.1/5 + certify pin); B2a-rows fully absorbed by S1a (row 89), no separate B2a field/row for this leaf; B2b not consumed by the fused field (B2b-exact at t8, kerPsiDim=0, certify route modulo B1/B2a, remains for rank-bound consumers); B3 not consumed, remains OPEN globally, labelled-field only; bare "B2" banned (B2 = B2a + B2b + B3) | disposition record | n/a — records scope; discharges nothing beyond the stated t8/S scope | main | OPEN as record — t8/S only, transfers to no other curve or enlarged S, says nothing about B1-weak or B2a-ker consumers elsewhere; neither N/A record discharges, weakens, or transfers B2b/B3; edit-both-or-neither with row 89 |
| 94 | `annihilator_vanishes_of_stoll_t8` (fused field): exists exact alpha in H^1_dR(C_8) tensor Q_3, alpha_hol = e_0 exactly, <alpha, log D0> = 0 exactly, F_alpha(P) = 0 for every rational P on slice y=0 mod 12, via c := -L_0/L_13 (unit pivot 44465; shadow c = 19980 mod 3^10, shadow only), rows 87-93, 95 as adopted, Gamma = <D0>, cond2 q_computed prod N=1280/1290 verifier ok=1, unconditional-via-certify, isoUsed=0/depUsed=0 | hypothesis (fused labelled field) | discharge of rows 87-92 (and 95 finite side) plus in-Lean construction of c; until then labelled hypothesis/structure field only | finite-curves | OPEN — c in Q_3 asserted, not constructed in-Lean from the shadow; never a vacuous Prop, never sorry/axiom, never asserting only the mod-3^10 congruence; ceiling C1-slice vanishing at t8 modulo every cited label/disposition; edit-both-or-neither with row 91 |
| 95 | `p0_gate_t8` (P0 gate field, carried in the fused certificate alongside row 94, cited in its doc comment): discharged on the alpha_0-unit disjunct at t8 — alpha0_hol_mod3=1, unique pass row, gate disks known_y0_W1 / known_y0_W-1, per-disk lead [0,1]/[0,-1], c_0=0 exactly both centres, finite content alpha0_unit: not 3\|1 with alpha_0 read from the pinned export; c_e Newton polygon not computed/not needed on this disjunct; j0 criterion not used, insufficient alone, no j0 constructor | hypothesis (gate) + finite check | finite side: alpha0_unit check on pinned export + mutation alpha_0 1->3 must bind (gate 6); exact c_0=0 / lead signs remain theory via row 92 | finite-curves | OPEN — P0 pass alone is not promotion, not true-Ann, not "t8 closed"; partner row 92 (a_0=1 normalisation) |
| 96 | `build_mechanism` (t8 fused file): standalone copy, no cross-file import — copies cond2_t8 / cond2_t8_excluded bodies it consumes (cond2 bridge Prelude-only, namespace GoormaghtighH2StollCond2, pinned sha in header, stated in header); length-14 orthogonality shadow as standalone theorems consumed by row 94 doc comment; single-row fused cert (one alpha_0-unit row + vanishes + shape, reuse series_ne_zero_known3); no second kernel row without its own C1; kerDim=3 never quoted as a rank bound | decision record | n/a — enforced at emission/review: forbidden ColemanLogCertA3.logs length-7 truncation instantiation (dot 40554 != 0 mod 3^10) and genCount=0/empty vacuous fill; full length-14 row mandatory everywhere | main | OPEN as record — droppable to decisions-only at adoption (see placement note); constraint binds regardless |
| 97 | `lead_spec_source` (t8): lead_spec lives in h2_coleman_branchA_p3_bridge.lean (series lead_spec field, per-disk c_0 = 0 and not 3\|c_1, consumed at Prime3DiskA.zeroZero / Prime3DiskA.zeroNegOne; anchor :235-241); finite side checks only not 3\|c_1 per disk, exact signs c_1 = +1 / -1 are the theory pin in row 92, not read off the finite check | decision record | n/a — if the bridge file's lead_spec statement changes, this row and row 92 are re-issued together | main | OPEN as record — no silent re-pointing at another bridge's lead_spec (p3/p5/exact3 spellings are different fields); droppable to decisions-only at adoption, partner row 92 |
```

## Per-row notes for the adoption edit

- Rows 87–92 are the six `MAIN_LABELS`; 93–97 the five
  `MAIN_DECISIONS`, in gen-file order, so ledger order = label
  order = doc-comment citation order. Row 94 is the only row
  naming the fused field itself; rows 87–93/95 are its cited
  inputs, matching swarm110 adoption-protocol step 2 (one row
  per labelled field, cited by name in the fused doc comment).
- Edit-both-or-neither pairs from the labels sheet §2 are
  carried into Status cells: 89↔93, 91↔94, 92↔95/97 (a_0=1).
  If main splits L1 (L1-B) or folds L3 into L1, rows 87/88
  split/merge in the same edit — do not paste these rows
  against a differently-shaped adoption.
- No row is DISCHARGED or DISCHARGED-ELSEWHERE at adoption:
  adoption flips only the presence measure
  (`labels_missing 11 -> 0`, `lean_fused_ready 0 -> 1`);
  `emit_fused()` still refuses, selftest goes stale-red by
  design, and emission / serialized Lean check / axioms /
  mutations remain owed in order (labels sheet §3). Row 95's
  finite side and row 92's C3 lemma are the only sub-parts
  with a near-term discharge path; both still leave their row
  OPEN until the theory part closes.
- Not a 12th label, not drafted as a row here: the
  rKnown/coeffVal fold-in citation (labels sheet §2(c)) has no
  discharge-header anchor until `emit_fused()` exists;
  swarm116 prep §5 lists an rKnown row as owed at adoption.
  Main decision needed: draft it now as row 98 (DRAFT, anchor
  TBD) or defer to emission. This sheet takes no position
  beyond flagging that rows 87–97 do not cover it.
- Owner column follows ledger convention (suggested role, none
  recorded in repo): `finite-curves` for theory rows, `main`
  for disposition/decision records.

## Friction footer

- Trouble: the ledger's numbered rows stop at §8 (row 86) and
  everything since lives in the §11 P-id annex, so "add rows"
  had no pre-registered anchor or numbering — this sheet had to
  invent §12/87–97, and a second lane drafting rows in parallel
  would invent a conflicting scheme. Rule: when a prep sheet
  says rows are owed, it should also pre-register the section
  and next row number (one grep: last `^| [0-9]` row), so
  drafting lanes paste into a fixed slot. Measure: adoption
  edit applies rows without renumbering.
- Trouble: exact label texts are long; copying them into the
  ledger (the literal reading of "exact rows") would create a
  second driftable copy of wording whose single source is the
  gen file. Rule: ledger rows carry the exact claim in one
  sentence plus a cite-by-key to the adopted text; full text
  lives in exactly one place. Check = grep OBLIGATIONS.md for
  a label's distinctive phrase; it should hit the row summary
  only, never a full duplicate.
- Guessed: §12 placement after §11 (vs after §8), rows 96–97
  kept as decision-record rows, owner roles, `<date>`
  placeholder convention. Measured: row numbering/format/
  vocabulary from OBLIGATIONS.md header and rows 1–86, absence
  of all 11 keys + field names by grep, label contents and
  partner pairs from the labels sheet. Not verified:
  mathematical correctness of the underlying label texts
  (main's review gate), whether main wants the rKnown row now
  or at emission.
