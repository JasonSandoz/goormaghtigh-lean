# swarm122 PoitouLinkage emission checklist

Scope: `drafts/PoitouLinkage.lean` (new, 313 lines) +
header-only edit `drafts/bddf_poitou_lemma.lean` + this file.
No Lean/GHA/git run by author (main serialized/GHA owns check).
Pays nothing: `delta_paid=0 poitou_owed=1 grh=1` unchanged.

## Emitted, against swarm121 pin

- [x] Header: Tier 1 named-theory-fields, NOT LTS-submittable,
  WEAK ceiling `deltaClass <= B` only, P1–P6 ratified
  2026-12-21 citation, journal line: BDF08 author preprint
  2005-12-05, journal spot-checked pp.1185–1187 only,
  waiver-vs-fetch pending Jason.
- [x] `PoitouLinkage K B cert deltaClass ClS Sfin classOf
  Hknown fAnalytic` + abstract params (OK, absNorm, twoRank,
  discK, P, A, poleIntegral, archIntegral, gammaC, piC,
  elemAb2, splits) each with pinning field or owed-step
  comment per swarm112 §8 spelling-risk rule. OK sits before
  classOf in the binder list (classOf : Ideal OK → ClS);
  pinned names/order otherwise as specified.
- [x] Fields 26/26 by name: k1 k2 k3, d1 (equality only),
  d2 cert.B=B, d3d5 conditional same-L bundle (elem-ab-2,
  Sfin split, witness ideals split; real-split inside
  elemAb2 owed unfolding), d4 cert.d=2^(B+1), r1, r2,
  witnessData (W1/W3/W4 same ideals, mult card), w5
  disjointness, w6, f1–f4, fDom (fStep endpoint-min ≤
  fAnalytic), fPole (4∫f/d = poleTerm = 2h(Σg)²/(d·R0)),
  m1 (P≤A, c0=r1=1, H=Hfun, hypothesis only), m2pin, aPin,
  l5, r4. M1/L5/R4 conditional on B<deltaClass (L exists
  only then) — avoids unconditional contradiction shape.
- [x] Bridge `delta_class_le_of_linkage`: linkage →
  checkBDDFMargin cert = true → deltaClass ≤ B, proved by
  projection (l5∘m1∘r4 vs checkBDDFMargin_spec strict);
  frozen-file route via delta_class_le_of_bddf_cert noted
  in docstring. No stronger conclusion.
- [x] Rows t10 (19,5,64) t11 (21,4,32) t12 (23,2,8,
  insert 1677323 counted once) C13 (25,8,512) t14 (27,5,64,
  incl-S load-bearing labelled, excl-S −0.8646); cComp=0,
  Hknown S-prime-only, Sfin parameter owed transcribe
  (no guessed literal), no SClassGroup invented.
- [x] bddf_poitou_lemma.lean header-only: per-theorem GRH
  labelling (small-generators conditional vs §5/Thm 5.1
  unconditional route), c0=r1=1 pin, pole 4∫f/d,
  eq.(18)-not-(19) zero-discard, journal provenance line.
  No statement change.
- [x] Greps by author: double-quote count 0, sorry/native_decide
  0 hits, no wholesale Mathlib import (8 targeted imports).

## Risks for main check (fix-forward, not author-run)

1. `import drafts.PoitouBDDFCert` needs
   `drafts/PoitouBDDFCert.olean` pre-built on LEAN_PATH
   (workspace root is on LEAN_PATH in heavy-slot.yml) in the
   same slot before checking PoitouLinkage.lean; a bare
   single-file lean call will fail at import. Dispatch must
   build cert first or concatenate.
2. Spelling risks: `NumberField.nrRealPlaces` (+ Embeddings
   import), `Module.finrank`, `Ideal.span`, `𝔭.IsPrime`,
   `Real.sinh/cosh`, `add_add_add_comm`, twoTorsion proofs.
3. Weak placeholder fields r2/f3/f4/m2pin are `True` with
   owed-step pinning comments (normalisation/regularity/
   substitution/P-identification have no statement-level
   content without Tier-2 machinery). Reviewer: accept as
   named owed pins or demand content — do not silently
   count as discharged.
4. d3d5 Sfin-split clause is existential per p (some ideal
   of norm p splits), weaker than every prime above p;
   strengthen at step 7 matching. Degree finrank K L =
   cert.d is inside elemAb2 owed unfolding, not a separate
   field (L is abstract Type, no algebra instance yet).

## Acceptance (main-owned)

Serialized local or GHA check `--ref
Goormaghtigh.goormaghtigh_conjecture.R1.H2`, RESULT+EXIT in
slot.log, EXIT:0, axioms standard only, field count 26,
labels quoted whole. Next after banking: step 8 R3 moment
constants + step 9 L3 log-bound (journal-independent);
M1 discharge + label flips gated on Jason waiver-vs-fetch.

RESULT swarm122_poitou_linkage emitted=drafts/PoitouLinkage.lean_313lines fields=26/26 bridge=delta_class_le_of_linkage_projection rows=t10,t11,t12_1677323,C13,t14_inclS_loadbearing bddf_header=per_theorem_GRH_c0eqr1_eq18not19 lean_run=0_by_author delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: pinned import shape (frozen cert file) vs drafts
  convention (standalone files, no sibling oleans) — a bare
  check fails at import and reads as emission failure.
  Rule: briefs emitting cross-draft imports name the
  pre-build step in the dispatch, or pin concatenation.
- Trouble: four pinning fields (r2/f3/f4/m2pin) have no
  statement content at Tier 1; `True` placeholders risk
  being ticked as present-by-name. Rule: checklist flags
  placeholder fields explicitly (done above, risk 3);
  reviewer decides, author does not hide.
- Measure: main check banks EXIT:0 (or fix-forward list
  ≤ spelling items 1–2); 0 further Poitou spec sheets
  before that or Jason waiver-vs-fetch.
