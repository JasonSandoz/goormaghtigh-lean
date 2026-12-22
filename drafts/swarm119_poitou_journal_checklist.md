# swarm119 lane9 — Poitou journal fetch checklist (BDF08)

Date: 2026-12-21. This file only. No Lean/GHA/git, no
re-transcription: equation forms live in
`drafts/swarm110_bdf08_eq3.md` (author-preprint
reconstruction) and M1 in `drafts/swarm118_poitou_lemma.md`;
status adjudication in `drafts/swarm112_delta_journal.md`.
This sheet is only the fetch/waiver checklist against
those. Pays nothing: `delta_paid=0 poitou_owed=1 grh=1`;
M1 = pinned `P ≤ A` (`c0=r1=1`, pole `4∫f/d` repo
L-adaptation, `H=n/sinh x + r1/(1+cosh x)`), WEAK
`deltaClass ≤ B` at t10/t11/t12/C13 only, never `=0`.

## Fetch target (option A) — exact

- [ ] Source: Belabas–Diaz y Diaz–Friedman, Math. Comp.
  77 (2008) 1185–1197, DOI `10.1090/S0025-5718-07-02003-0`
  (per swarm112), **journal version, pp.1188–1197**,
  from a legitimate copy (subscription/library/author
  journal offprint). Not the 2005-12-05 preprint, not a
  re-fetch of the AMS 403 / document-host copy that
  stopped at p.1187 (swarm112: ruled out, do not retry
  or bypass).
- [ ] **Visual read** of displayed equations (page image
  or publisher PDF rendered), not OCR/text extraction
  alone — binding for eq.(21), required for eq.(3)
  regularity exponents. Record per item: journal page,
  eq. number as printed, short verbatim anchor
  (≤ a line) or page-image reference held by parent.
- [ ] Confirm numbering identity 2005 preprint → 2008
  journal for eqs.(3), (16), (18)–(21) and Thm 5.1;
  any renumbering/shift recorded as a citation-map
  amendment, not silently absorbed.
- [ ] Ancillary, only if on those pages: eq.(4) `Φ`
  definition (needed to adjudicate eq.(21)); §5 heading
  + opening GRH sentence; Poitou-original reference as
  BDF08 cites it for eq.(3). Miller §§4–5 and Hughes
  Lemma verbatim (swarm118) are separate fetches, not
  closed by this one.

## Per-equation: what must be confirmed for M1

Check = journal print matches swarm110 reconstruction
on that point. Any mismatch → stop, name the M1 field
hit, reprice before any Lean/label change; never patch
constants in place.

### Eq.(3) — explicit formula + F-regularity [highest risk]

- [ ] Regularity demanded of `F` verbatim: continuity,
  even extension, weighted bounded-variation /
  integrability conditions on `F` and `(F(0)−F(x))/x`,
  **exact exponent/weight placement**, and explicitly
  whether `C¹`, `C²`, or Schwartz-class is required.
  → M1 F3/route-b: plateau autocorrelation `f` is `C¹`
  piecewise-quadratic, `F=f/cosh(x/2)`. BV/`C¹` ⇒ route
  b stands; `C²` ⇒ mollification + re-score owed,
  t12 margin (+2.183851) at risk (swarm118).
- [ ] `χ` scope (unramified class-group character),
  zero sum (strip, multiplicity, limit convention),
  `δ_χ` pole coefficient, `F(0)` constant bracket,
  prime-sum coefficient/sign, both archimedean
  denominators — each as printed, at general `n, r1`
  (M1 needs signature `(1,t−1)`, `r1=1`, no hidden
  `r1`-restriction).
- [ ] Any hypothesis beyond swarm110's list = new named
  M1 field by amendment (swarm118), not absorbed.

### Eq.(16) + Thm 5.1 — unconditional generation criterion

- [ ] §5/Thm 5.1 stated **unconditional** in journal
  (heading + opening sentence); GRH confined to
  Thm 1.1/2.1. → M1 must carry no GRH hypothesis.
- [ ] Hypotheses verbatim: `f` support `[0,log T]`,
  `f̂ ≥ 0` (transform normalisation as printed),
  `f(0)=1`, `F=f/cosh(x/2)` meets eq.(3). Note repo
  `f ≥ 0` and support-`S`/`T=e^S` identification are
  repo extras (swarm110), not confirmed here.
- [ ] Conclusion constants: strict `>`, prime
  coefficient `4·log Np/(1+Np^m)` at `f(m log Np)`,
  constant `−n(γ+log 4π) − r1` (printed `−r1`, **not**
  `−r1π/2` → pins M1 `c0=r1`), archimedean terms
  equivalent to `(1−f)·H`, and **no pole term** in
  (16) (pole/`d` stays repo L-adaptation, never
  quoted as BDF08).

### Eq.(18) — zero-discard licence

- [ ] Boundary identity `Re Φ(1+it) = f̂(t) ≥ 0` as
  printed, incl. cosine-transform factor-2 convention
  (OCR-unverified in swarm110).
- [ ] Maximum-principle + `Φ(s)=Φ(1−s)` step to
  `Re Φ ≥ 0` in the strip stated unconditionally
  (no GRH, no non-generation assumption). → This, and
  only this, licenses M1's `Σ Re Φ(ρ) ≥ 0` discard
  for the chosen `L/K`.

### Eq.(19) — confirm it is NOT the licence

- [ ] Printed context is the non-generation assumption
  (nontrivial `κ` trivial on primes `<T`, support
  hypothesis), i.e. `Σ Re Φ(ρ) ≥ 4∫f` is **not**
  stated for arbitrary `K/f`. → Citation stays
  "(18)+maximum principle, termwise"; eq.(19) must
  not be used to delete M1's pole/`d`. If journal
  states (19) unconditionally, flag for repricing —
  do not adopt silently.

### Eq.(20) — χ₀ rewrite (M1's `A` in embryo)

- [ ] Pole `4∫₀^∞ f` printed (→ M1 pole before `/d`),
  constant `log|D_K| − n(γ+log 4π) − r1`, prime sum
  sign/coefficient `−4·log Np/(1+Np^m)·f(m log Np)`
  (→ M1 `P` summand shape, `p=Ideal.absNorm 𝔭`),
  archimedean pair equivalent to `∫(1−f)·H`,
  zero sum on LHS with same `Φ` as eq.(18)/(21).
- [ ] `F→f` substitution (`f=F·cosh(x/2)`) complete:
  no residual `F`/`cosh(x/2)` factor anywhere (M1 F4).

### Eq.(21) — Φ(ρ) in f-terms [weakest; visual only]

- [ ] Printed form read visually: overall factor,
  `cosh(x(ρ−1/2))` numerator placement, `cosh(x/2)`
  denominator placement, integration range — vs the
  swarm110 reconstruction forced by eq.(4)+(18)
  (`eq21_reconstructed_unverified=1`; Hughes citing
  "eq.(21)" verifies nothing). OCR alone does not
  close this item.
- [ ] Consistency with eq.(4) definition and eq.(18)
  boundary case as printed; any discrepancy named,
  since M1's discard chain runs (21)→(18)→`Σ≥0`.

## Option B — waiver (only if A not staffed)

- [ ] Explicit Jason/parent waiver recorded verbatim,
  accepting: citation basis = "BDF08 author preprint
  2005-12-05, journal version spot-checked
  pp.1185–1187 only"; residual risks that journal
  eq.(3) demands `C²` (reprices f-route), eq.(21)
  printed form differs, or constants/numbering
  shifted 2005→2008. A waiver verifies nothing and
  must not be recorded as `journal_read=1`.
- [ ] Until A or B lands: citation discipline of
  swarm112 §discipline stays binding (preprint
  provenance wherever `c0`/pole/`H`/Thm 5.1 quoted;
  per-theorem GRH labels; eq.(18)-not-(19)).

## Close-out record (fill on A; one lane, source in hand)

```
journal_copy=<provenance> pages_read=1188-1197 visual=1
numbering_2005_to_2008=<same|map:...>
eq3_regularity=<verbatim class: BV|C1|C2|other:...>
eq16_thm5.1_unconditional=<0|1> c0_minus_r1_printed=<0|1>
eq18_zero_discard_unconditional=<0|1> fhat_factor=<...>
eq19_context=<non_generation|unconditional_flagged>
eq20_pole_4intf=<0|1> H_match=<0|1> prime_coeff_match=<0|1>
eq21_visual=<match|diff:...> mismatches=<none|list+M1 fields>
```
Then, and only then: update citation labels in the
carrying Lean header/STATUS in the same pass; margins
unchanged unless a mismatch above reprices them.

RESULT swarm119_poitou_journal_checklist fetch=journal_pp1188-1197_visual_legitimate_copy_only eqs=3_regularity_C1C2BV,16_thm5.1_unconditional_c0,18_zero_discard,19_not_licence,20_pole_H_P,21_visual_only waiver=optionB_explicit_parent_preprint_provenance citation_until_then=preprint_2005-12-05_plus_pp1185-1187 delta_paid=0 poitou_owed=1 grh=1
EXIT:0

## Friction footer

- Trouble: journal closure has been re-audited across
  swarm110/112/118/119 without the one artefact that
  closes it (pp.1188–1197 in hand, or a waiver) ever
  being staffed; each lane re-derives the same absence.
  Rule: next Poitou-journal brief must name A-with-
  source-access or B-waiver-decision as its deliverable;
  a checklist/adjudication lane is terminal until one
  lands — 0 further journal sheets before then.
- Measure: A close-out record filled or B waiver
  recorded; citation labels flipped in same pass.
