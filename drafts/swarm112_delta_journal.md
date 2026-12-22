# swarm112 — delta journal spot-check step 2: eq.(3)/(16)/(21) adjudication

Date: 2026-12-21. Light only: no git/Lean/GHA/CAS, no web.
Scope per `swarm112_delta_next.md`: close Tier 0 step 2
(journal spot-check) from sources already in repo; mark
unverified if source absent. This file only.
Pays nothing: paid STRONG t9 only (1/11);
t10/t11/t12/C13 numeric-only, `delta_paid=0 poitou_owed=1 grh=1`.
**P1–P6 ratification is parent-owed and is NOT ratified here.**

## Verdict: step 2 cannot be closed as "verified" from repo sources

Repo inventory for BDF08 (Belabas–Diaz y Diaz–Friedman,
Math. Comp. 77 (2008), no. 262, 1185–1197,
DOI 10.1090/S0025-5718-07-02003-0 per swarm108):

- No journal PDF/text in repo. Only PDFs present are
  `lab/bennett-garbuz-marten-2020-*.pdf`,
  `lab/he-2009-*.pdf` — neither is BDF08.
- `swarm110_bdf08_eq3.md`: author preprint only
  (Bordeaux `OnBach.pdf`, dated 5 Dec 2005), read via web
  text extraction, equations OCR-scrambled and
  reconstructed, cross-checked internally
  ((3)→(20), (17)→(19), (19)+(20)→(16)).
  Journal version explicitly NOT read there.
- `swarm110_poitou_tier0.md` §journal: journal copy read
  only through p. 1187 via document-host OCR
  (title/authors/abstract, received 5 Dec 2005, Thm 1.1,
  eq.(2) constants 2.468n+1.832r1 / 1.9n+.785r1, §2 sketch;
  no discrepancy in pages read); AMS PDF returned 403,
  not retried/bypassed. Eq.(3)/(16)/(21) sit past p. 1187.
- `swarm110_f_regularity_pin.md`: eq.(3) regularity
  verification is conditional on the reconstructed
  weighted-BV form; exact printed wording UNVERIFIED.
- `swarm108/109`: citation/bibliography verified;
  Hughes cites BDF08 §5 eqs.(18),(20),(21) — corroborates
  numbering existence in §5, not printed forms/constants,
  and does not cite eq.(3)/(16) at all (swarm109 RESULT).
  No Miller/Hughes text in repo restates eq.(3)/(16)/(21)
  journal forms.

Therefore, with no web guessing allowed, all three remain
**journal-UNVERIFIED**. "Closing" step 2 in this lane means
fixing that status as final-until-visual-read-or-waiver,
with exact citation discipline below — not upgrading pins.

## Per-equation status (preprint form ≠ journal form)

### Eq.(3) — explicit formula + F-regularity: UNVERIFIED (journal)

Preprint reconstruction (swarm110_bdf08_eq3): pole
`4δ_χ∫F cosh(x/2)`, constant
`F(0)[logΔ_K − nγ − n log(8π) − r1π/2]`, prime sum
`−Σ (log Np)/Np^(m/2)(χ^m+χ^(−m))F(m log Np)`,
archimedean `r1∫(F(0)−F)/(2cosh(x/2)) + n∫(F(0)−F)/(2sinh(x/2))`;
F continuous, even-extended, weighted BV/integrability
conditions on F and `(F(0)−F(x))/x` (exact exponent
placement OCR-unverified).
Open journal question, precise form (f_regularity_pin):
*does eq.(3) require more than F continuous + weighted BV
of F and (F(0)−F(x))/x — in particular C¹ or C²?*
Consequence if C²/Schwartz: none of tent / plateau-autocorr
(C¹, not C²) / grid-autocorr qualifies as-is; mollification
+ re-score owed, margins move. If BV/C¹: scored plateau
f (B>0) already passes. Do not assume either branch.

### Eq.(16) — Thm 5.1 (§5, unconditional): UNVERIFIED (journal)

Preprint reconstruction: f supported [0,log T], f̂≥0,
f(0)=1, F=f/cosh(x/2) meets eq.(3); generation if
`4Σ (log Np)/(1+Np^m) f(m log Np) > logΔ_K − nγ − n log(4π) − r1
+ r1∫(1−f)/(2cosh²(x/2)) + n∫(1−f)/sinh(x)`.
No pole term (cancels via (19) in proof); pole/d in repo
ceiling is repo L-adaptation, not BDF08. c0=r1 (printed
−r1, not −r1π/2) and pole=4∫f (eq.(20)) are
primary-pinned *modulo journal check* only.
Open: journal numbering/constants/Thm 5.1 statement and
§5 unconditional heading past p. 1187 unchecked.

### Eq.(21) — Φ(ρ) in f-terms: UNVERIFIED (journal and preprint-printed)

Weakest of the three: even in preprint it is a
reconstruction forced by eq.(4)+(18),
`Φ(ρ)=2∫_0^∞ f(x)cosh(x(ρ−1/2))/cosh(x/2) dx`,
OCR cosh-factor placement ambiguous
(`eq21_reconstructed_unverified=1`). Hughes citing
"eq.(21)" (swarm109) does not verify this form.
OCR alone does not close eq.(21) (tier0 plan item 1);
needs visual read.

## Citation discipline until closure (binding on downstream sheets)

1. Cite as: "BDF08 author preprint 2005-12-05, journal
   version spot-checked pp. 1185–1187 only" wherever
   c0/pole/H/Thm 5.1-unconditional are quoted.
2. Do not quote journal eq. numbers (3)/(16)/(21) as
   journal-verified; preprint numbering is assumed
   identical 2005→2008, not checked.
3. Zero-discard citation stays "(18)+maximum principle,
   termwise", not eq.(19) (contradiction-context);
   GRH label per-theorem (Thm 1.1/2.1 GRH, Thm 5.1
   unconditional in preprint), never per-paper.
   Stale `bddf_poitou_lemma.lean` header fix remains
   owed in the step-4 pass (not done here; write scope).
4. No constant/margin/label changes from this sheet.

## What actually closes step 2 (parent decision, either suffices)

A. **Visual read** of journal pp. 1188–1197 from a
   legitimate copy: eq.(3) regularity verbatim (C¹/C²/BV
   question above), eq.(16)/(20) constants, eq.(21)
   printed form, §5/Thm 5.1 label. Record page images or
   short verbatim anchors. One light lane *with source
   access*; not staffable from repo alone.
B. **Explicit parent waiver**: accept preprint provenance
   + pp.1185–1187 spot-check as the citation basis
   (wording in §discipline-1), accepting residual risk
   that journal eq.(3) demands C² (reprices f-route/P6)
   or constants/numbering shifted.
Neither A nor B is taken here. Re-fetching the same
AMS/document-host sources is ruled out (tier0 friction:
two attempts, 403 / p.1187 ceiling).

## Downstream impact

- Does **not** block `PoitouLinkage.lean` statement file
  (F-fields named/owed) — but that file is separately
  gated on parent P1–P6 ratification, still owed.
- **Does** block: quoting journal forms, step 8/9
  pricing if eq.(3) demands C2, any f mollification/
  re-score decision, label flips. WEAK ceiling only
  (`delta_class <= B`) regardless.

RESULT swarm112_delta_journal step2=adjudicated_not_verified journal_source_in_repo=0 journal_read=pp1185-1187_only_AMS403 eq3_journal=UNVERIFIED_regularity_C1C2_open eq16_journal=UNVERIFIED_Thm5.1_constants_numbering eq21_journal=UNVERIFIED_also_preprint_reconstruction_only preprint_pins=c0_r1_pole_4intf_H_modulo_journal_check citation=preprint_2005-12-05_plus_pp1185-1187_only closure=parent_visual_read_pp1188-1197_or_explicit_waiver P1-P6_ratification=parent_owed_not_ratified delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: step 2 was phrased "close journal spot-check"
  while the only closing artefacts (journal pp.1188–1197
  or a waiver) are both outside swarm-lane reach, so lanes
  keep re-auditing the same absence. Rule: briefs must
  name which closure (A visual read with source access,
  or B parent waiver) they are staffing; a repo-only lane
  can only adjudicate UNVERIFIED, as here, and that
  adjudication is terminal until A/B lands — no further
  delta_journal sheets before then.
- Trouble: eq.(21) is weaker than eq.(3)/(16) (unverified
  even as preprint-printed) but sheets list all three at
  one confidence level. Rule: carry per-equation status
  (21 = reconstruction-only) in every RESULT/citation.
- Measure: next delta artefact is parent P1–P6 line
  and/or journal A/B decision; 0 further journal/pricing
  sheets until one lands.
