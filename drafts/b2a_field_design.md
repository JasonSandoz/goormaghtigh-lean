# Theory field B2a — exported rows = local conditions (design)

Date: 2026-12-20 (H2 swarm70 1/10). Scope: this file only.
No Lean, no git, no CAS run by author; nothing
committed/pushed/submitted. Design sheet only — it
authorises no run, no transcription, and no label change.

Sources: `drafts/lts_packaging_next2.md` §2 (B2a: no field
type yet, design owed; this sheet is that design, mirroring
`drafts/theory_fields_b1_design.md`), `drafts/cert_shape_mapping.md`
(B2a deliberately absent from certs, OBLIGATIONS row vs
`localWitnesses`; SEL matrix/witness shapes),
`drafts/bruin_stoll_fake_selmer.md` (B1/B2a identification of
non-{2,3} conditions), `drafts/bridge_finish.md` /
`drafts/coleman_true_ann_plan.md` (iso-completion rows),
`drafts/lts_cond2_foldin.md` (pairing rows B2a, σ-pairing
B2a/S1a). Where this sheet and older sheets differ on B2a
spelling, this sheet wins; B1-design conventions (strength
named per use, parameters not existentials, abstract true
data, no GRH in the type, per-curve/strength recording)
are adopted unchanged.

## 0. What B2a is, in one paragraph

Every Selmer/cond2 computation runs on an **exported row
matrix** `M` (`kernelCert.localMatrix`, `localRows` rows over
the computed ambient, with per-row `localWitnesses`
quadruples): the finite layer proves facts about `ker M`
(kernel basis, `kerDim`/`kerDimUpper`, σ/Gram pairings built
from the rows). The mathematics consumed downstream lives in
the **true local conditions**: for each prime `v` in the
descent set, a true local map out of the true ambient
`K(S,2)` (B1's target) whose joint kernel is the true
Selmer condition. **B2a is the statement that the exported
rows are those true local maps** — no exported row cuts out
anything the true conditions allow, no true condition is
missing from the exported rows, and no condition at a prime
outside the exported set has been silently dropped. Until
B2a is proved or carried as a labelled field, `ker M` is a
finite-layer object only: its dimension bounds nothing true,
and σ rows built from it are THEORY-BRIDGE-B2a/S1a labelled.
Transcribing `M` into Lean, verifying its kernel, or
calibrating its Gram matrix on representatives does not
discharge B2a; a field filled by transcription makes a leaf
conditional while looking proved (next2 §0 verdict).

## 1. Two strengths, three sub-debts — name which a leaf consumes

Conflating strengths is the main overclaim risk, as at B1:

- **B2a-ker (kernel exactness).** `ker M` is exactly the
  preimage of the true Selmer condition under B1's
  `toTrue`. This is all the rank-bound / fake-Selmer-dim
  route needs (with B1-weak + B2b + B3; next2 §3.1 sentence).
- **B2a-rows (row/pairing identification).** The exported
  rows themselves, and the pairings/Gram data built from
  them, are the true local maps and Hilbert-symbol pairings
  under the identification. This is what the σ/Stoll route
  consumes (S1a σ identification rests on it). B2a-ker does
  **not** imply B2a-rows: two matrices with the same kernel
  give different pairings. A B2a-ker discharge must never be
  quoted where B2a-rows is consumed, and vice versa a
  pairing calibration on representatives is not kernel
  exactness.

Within either strength, three sub-debts are separate fields,
because they fail independently and are discharged by
different routes:

1. **Soundness** (`rows_sound`): every exported row vanishes
   wherever the true conditions vanish — `ker M` does not
   cut below the true condition. This is the sub-debt
   iso-completion rows put at risk (§4): an algebraic
   maximal-isotropic completion row is not known to be a
   true local condition, so soundness for that row is
   unproved and only `kerDimUpper` (iso rows dropped) may
   be quoted.
2. **Completeness at exported primes** (`rows_complete`):
   every true local condition at a prime in the exported
   set is cut out by the exported rows — `ker M` does not
   sit above the true condition. Maximal-isotropy dimension
   counts are evidence for this half only when the ambient
   pairing itself is identified (B2a-rows); a bare dimension
   count in the computed ambient proves neither half.
3. **Completeness at omitted primes** (`omitted_complete`):
   primes outside the exported set impose no further true
   condition (automatic for `K(S,2)` at good primes outside
   `S`, by definition of the true ambient — but only once
   `S` is the field-disc descent set, not the poly-disc
   one). This is the C13 [269] debt made a named field:
   269 divides the poly disc, not the field disc
   (`cert_shape_mapping.md` badPrimes flag), so the field
   instance at C13 is either discharged by the 269-rule
   justification or absent — never a comment a copy can
   strip. A B2a instance for `S` does not transfer to
   `S ∪ {269}` or any enlarged/changed set; enlarging `S`
   (or the row set) is a new instance owed its own
   discharge (B1-design §2.4 applies identically).

## 2. Statement shape (labelled field)

Design constraints as B1-design §2: single self-contained
LTS file, forbidden tokens (no sorry/axiom/native_decide/
macro/syntax/elab/attribute, no double-quote character),
field proved in-file or carried explicitly in the leaf
statement, stated against **abstract** true local data so
the finite tables do not bake in the identification. `S`
(descent prime set) and the row index set are parameters;
`isoCount` is a parameter, not existentially hidden.

```lean
/-- B2a-ker, per curve.  `M` is the exported row matrix over
    the computed ambient; `trueMap` is the abstract joint
    true local map out of the true ambient at `S`;
    `toTrue` is B1's injection.  Carrying this field makes
    the leaf conditional on exported-row exactness at `S`
    with `isoCount` algebraic completion rows excluded from
    the soundness claim; it does not assert GRH, B1, or
    pairing identification. -/
structure LocalRowsExact (S : Finset (Ideal (𝓞 K)))
    (computed trueAmbient localTarget : Type)
    [AddCommGroup computed] [Module (ZMod 2) computed]
    (M : computed →ₗ[ZMod 2] (Fin localRows → ZMod 2))
    (toTrue : computed →ₗ[ZMod 2] trueAmbient)
    (trueMap : trueAmbient →ₗ[ZMod 2] localTarget) where
  rows_sound : ∀ x, trueMap (toTrue x) = 0 → M x = 0
  rows_complete : ∀ x, M x = 0 → trueMap (toTrue x) = 0
  omitted_complete : ∀ y : trueAmbient, trueMap y = 0 →
      ∀ v ∉ S, TrueLocalConditionAt v y
```

Notes on the shape (decisions, not guesses to silently
change at transcription time):

1. **Soundness and completeness are separate fields.**
   Soundness alone gives `kerDim` as a lower bound on the
   true condition (useless for rank bounds, and exactly
   what an iso row breaks); completeness alone gives an
   upper bound with no control on how much was over-cut
   (useless for σ). Rank-bound consumers need completeness
   plus the iso-scoped soundness correction below; σ
   consumers need both, at B2a-rows strength.
2. **Iso rows are scoped in the statement, not flagged in a
   comment.** Where `isoCount > 0`, `rows_sound` as stated
   is **not** available for the full matrix `M`: the honest
   instance is stated for `M` with the `isoCount` completion
   rows removed (true span), and the consumer quotes
   `kerDimUpper = kerDim + isoCount`-style bounds (C19:
   1 iso row, true span 17/18, quote `kerDimUpper = 7`,
   never bare 6; t16: 2 rows, upper 5 vs threshold 13;
   t17: 2 rows, upper 7 vs threshold 14 — next2 §2).
   `isoCount` travels as a named parameter so a leaf cannot
   look closed at `isoCount = 0` by omission. t10/t11
   (`isoUsed = 0`) add no iso debt — but B2a itself is
   still owed there; `isoUsed = 0` is not a discharge.
3. **`omitted_complete` is its own field, and [269] is a
   missing instance of it, not a footnote.** At curves
   where the exported `S` is the field-disc descent set,
   this field is the (formalisation-debt) statement that
   good primes outside `S` impose nothing on `K(S,2)`. At
   C13 it additionally carries the 269 justification.
   Conclusion scope is exported `S`/rows only wherever
   this field is absent: a leaf without it proves a
   statement about conditions at `S`, not about the Selmer
   group.
4. **B2a-rows is a separate structure, not a strengthening
   flag.** It adds a factorisation/pairing field: exported
   rows factor through the true local maps via named
   identifications of the local targets, and the exported
   Gram/pairing equals the Hilbert-symbol pairing under
   those identifications. Stated separately so B2a-ker
   instances cannot be silently read as pairing
   identifications by σ consumers (S1a names B2a-rows).
5. **No GRH, no B1, in the type.** GRH-conditionality is a
   property of a discharge (uncertified class/unit data
   behind the ambient), B1 is a sibling field consumed by
   name and strength (rank-bound: B1-weak suffices with
   B2a-ker; σ: B1-strong + B2a-rows). Baking either into
   B2a would hide which curves are unconditional and which
   strength a leaf actually used. `toTrue` appears so the
   kernel statement is about the true ambient, but B2a
   neither asserts its injectivity nor its defect bound.
6. **True local data is abstract in the finite leaf.**
   `trueMap`/`TrueLocalConditionAt` are whatever vocabulary
   the Stoll packaging adopts; the exported matrix never
   defines them. Identifying exported coordinates with
   local square classes (residue/Hilbert-symbol provenance
   of each row, `localWitnesses` outcomes) is part of a
   discharge construction, not a definitional equality the
   transcription may assume — the exact failure next2 §2
   flags, one field over from B1.

## 3. What discharges B2a, per route

A discharge is a proof of a named instance: curve, `S`,
strength (ker/rows), `isoCount`, sub-fields covered, with
ceilings stated. Known routes, priced honestly:

1. **Dedekind correspondence + local Hilbert identification
   (both strengths; formalisation debt, not GRH).** At
   primes not dividing the index, prime ideals of the
   exported order are prime ideals of `𝓞 K` and exported
   residue conditions are the true local conditions;
   Hilbert-symbol identification of the pairing rows gives
   B2a-rows. This is the only route that discharges
   `rows_sound` + `rows_complete` at exported primes in
   full generality, and it is theory formalisation, not a
   CAS run: no exporter output, verifier PASS, or Gram
   calibration substitutes for it. Index-dividing primes
   (and v = 2 rows generally) need their own local argument
   per curve — the iso rows all sit at v = 2.
2. **Iso-row replacement with true rows (soundness repair,
   per curve).** Replace each ALGEBRAIC-B2a completion row
   by a proved true local row (point/witness rows), taking
   `isoCount` to 0 and restoring `rows_sound` for the full
   matrix; or supply a written justification that the
   completion row lies in the true row span. Until then
   the iso gate blocks quoting cond2 at C19/t16/t17 beyond
   finite data, and `kerDimUpper` is the only quotable
   dimension. t16–t18 anchors are stale-adverse and iso
   gates block cond2 there anyway (next2 §2.2); replacement
   is priced per curve, never assumed by analogy with
   `isoUsed = 0` curves.
3. **[269] justification or `S` enlargement
   (`omitted_complete` at C13).** Either justify under the
   269 rule that 269 (poly-disc only) imposes no descent
   condition — discharging `omitted_complete` for the
   exported `S` — or enlarge `S` to include it, which is a
   new B1+B2a instance pair with its own ambient, rows, and
   discharge. Never gate on a canonicalisation flag that
   hides the omission; the debt is adjudicated, not
   discharged, until one of these lands.
4. **Certify-backed curves (partial, by combination).** At
   C7/t6/t8 (+ t4/t5 certify-backed) B1-strong is
   discharged unconditionally, which removes the ambient
   half of the identification — but B2a-rows pairing
   identification remains THEORY-BRIDGE labelled there
   until route 1 lands; certify does not prove exported
   rows are local conditions. Do not record B2a as
   discharged at certify curves by combination alone.
5. **No immunity-style weakening.** As with B1 (next2 §0.3,
   immunity ⟺ δ_class = 0 modulo the identifications it
   needs), a field asserting conclusions are insensitive to
   row misidentification would restate B2a at full strength
   under a weaker name. There is no cheaper B2a field to
   design; exits are route 1–3 discharge or explicit
   conditional carry with flags in-sentence.

## 4. What does NOT discharge B2a

- Finite Lean checks of `ker M` (cond2 bridge, 68 theorems,
  kernel basis + left-inverse identities): internal linear
  algebra of the exported matrix, no relation to true
  local conditions.
- Verifier PASS / mutation suites on frozen exports
  (C7/C13 gate-1): plumbing corroboration; witnesses are
  exporter-asserted provenance until route 1 identifies
  them.
- Gram/pairing calibration on representatives
  (`nfhilbert`-calibrated rows): agreement on reps is
  evidence for B2a-rows, not the identification; coords +
  Gram stay THEORY-BRIDGE-B2a labelled.
- Maximal-isotropy / dimension counts in the computed
  ambient, and algebraic iso-completion itself: completion
  rows are the soundness debt, never its discharge; quote
  `kerDimUpper`, never bare `kerDim`, at iso curves.
- `isoUsed = 0` (t10/t11), neighbouring curves' instances,
  or B1 discharge at the same curve: each removes a
  different debt; none identifies rows.
- Dropping iso/[269] flags in a downstream copy: silently
  upgrades the row (next2 §2.3) and reverts the claim to
  provisional on sight.

## 5. Per-curve status at writing (2026-12-20)

- **B2a discharged (either strength): no curve.** Certs
  omit B2a deliberately with an OBLIGATIONS row
  (`cert_shape_mapping.md`); this sheet is the field type,
  no Lean instance exists. Caveats currently live in Lean
  header text and must survive every downstream copy
  verbatim until instances land.
- **Iso-scoped soundness debt:** C19 (1 row at v = 2, true
  span 17/18, `kerDimUpper = 7` vs threshold 16), t16
  (2 rows, upper 5 vs 13), t17 (2 rows, upper 7 vs 14).
  Cond2 at these curves is finite data modulo GRH +
  ALGEBRAIC-B2a iso rows + B2a/S1a identification, never
  bare.
- **Omitted-prime debt:** C13 [269] only, as named above;
  C13 otherwise `isoUsed = 0` and must never be quoted at
  C19 iso strength or vice versa.
- **No extra B2a debt:** t10/t11 (`isoUsed = 0`); B2a-ker
  still owed there as everywhere, and their finite-Lean
  ker-triviality theorems are σ-side identities, not B2a
  (next2 §3).
- **First consumers expected:** rank-bound leaf (B2a-ker +
  B1-weak + B2b + B3, next2 §3.1 sentence) and σ/cond2
  de-conditioning (B2a-rows + B1-strong + S1a/S1b/S1c);
  B2b/B3 design sheet is next in the queue (next2 §6.1).

## 6. Acceptance for a B2a discharge claim

Artefact self-describes (curve, `S`, strength ker/rows,
`isoCount`, sub-fields sound/complete/omitted covered,
route §3.1–3.3); claim sentence names B1 strength consumed,
GRH status, iso/[269] flags or their discharge, and route
(rank-bound vs σ) in the same sentence; STATUS/OBLIGATIONS
updated in the landing swarm, B2a rows split by
strength/curve/sub-field, never wholesale, never by
neighbour analogy. A discharge recorded without strength,
`isoCount`, or `S` is a ceiling-drop defect and reverts to
"provisional" on sight.

## Friction footer

- Trouble: B2a caveats live only in header text today
  (iso rows, [269], THEORY-BRIDGE pairing labels), so the
  first transcription could bake row identification in
  definitionally — the B1 failure mode one field over;
  "B2a" also names two strengths (kernel exactness for
  rank-bound, row/pairing identification for σ) and three
  independently-failing sub-debts, so a completeness or
  calibration landing invites being quoted as soundness or
  pairing identification it does not touch.
- Rule: every B2a mention names strength (ker/rows),
  curve, `S`, `isoCount`, and sub-fields covered in the
  same sentence; the field type above (sound/complete/
  omitted as separate fields, `S` and `isoCount` as
  parameters, abstract true local data, no GRH/B1 in the
  type, B2a-rows as its own structure) is the shape to
  instantiate or explicitly supersede in writing before
  first use; discharges recorded per curve/strength/
  sub-field in OBLIGATIONS, never wholesale.
- Expected effect: rank-bound and σ leaves have a field to
  carry instead of an implicit identification; iso curves
  keep quoting `kerDimUpper` and C13 keeps its [269] field
  visibly missing until discharged; no cond2 row is quoted
  de-conditioned while its B2a-rows instance is still owed.
- Guessed: Lean vocabulary names (`LocalRowsExact`,
  `TrueLocalConditionAt`, `trueMap` target shape), whether
  `omitted_complete` is cheaper stated per-prime or as a
  joint condition, and which consumer (rank-bound vs σ)
  instantiates first. Not guessed: strengths, sub-debts,
  iso/[269] scope and numbers, discharge routes, and
  ceilings, all read from the sheets cited above.
