# swarm108 — Poitou primary-source fetch sheet (c0/pole)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS; web
search for citation verification only, no PDF fetched/read.
Gate: `drafts/swarm106_poitou_c0_pole.md` fetch items (i)–(iv).
This sheet identifies exactly what to fetch and what to check
against it; it pays nothing: `delta_paid=0 poitou_owed=1`.

## Corrections to repo naming (verified 2026-12-21)

1. **"BDDF" is BDF08**: three authors, not four — Karim
   Belabas, Francisco Diaz y Diaz, Eduardo Friedman. Repo
   "BDDF" presumably parses Diaz-y-Diaz as two initials.
   Standard tag in literature (Grenié–Molteni, Magma paper):
   [BDF08]. Keep repo filenames, fix prose tag on integration.
2. **Hughes 2612.01388 is not arXiv**: it is a Hexagon
   preprint, `hexagonmath.org/2612.01388`, v1, 11 pp.,
   submitted 2026-12-12 by Chrissie Hughes; provenance
   statement: Christine Hughes directed, OpenAI models
   developed arguments/verifiers/draft, **not externally
   peer reviewed**, contributor has not independently
   verified proofs. Cite as preprint anchor only, never as
   refereed source. (arXiv search for 2612.01388 returns
   unrelated Hughes papers — do not cite as arXiv.)
3. **Miller identified**: John C. Miller (repo had surname
   only). Full citation below, DOI verified via Hughes
   reference list + author's publication page.

## Draft REFERENCES.md entries (paste-ready, status-tagged)

```md
- [BDF08] Karim Belabas, Francisco Diaz y Diaz, Eduardo
  Friedman, "Small generators of the ideal class group",
  Math. Comp. 77 (2008), no. 262, 1185–1197.
  DOI 10.1090/S0025-5718-07-02003-0 (S0025-5718(07)02003-0).
  Repo use: §5 explicit formula, eqs. (3), (16) Thm 5.1,
  (18)–(21) as transcribed in drafts/bddf_hughes_constants.py
  and drafts/bddf_exact.py. FETCH STATUS 2026-12-21:
  citation verified (AMS/INRIA/Hughes ref list); equation
  numbering/content NOT yet read from paper — repo
  transcription only. Small-generators theorem is
  GRH-conditional; §5 formula ceiling quoted unconditional
  per swarm106 labelling, pending eq. (18)–(19) check.
- [Mil14] John C. Miller, "Class numbers of totally real
  fields and applications to the Weber class number
  problem", Acta Arith. 164 (2014), no. 4, 381–397.
  DOI 10.4064/aa164-4-4.
  Repo use: §§4–5 as cited in drafts/bddf_exact.py header
  for putative-L application. FETCH STATUS 2026-12-21:
  citation verified (author page, Hughes ref list);
  §§4–5 content/statement NOT read — do not cite a
  Miller theorem number until fetched. Note: title says
  totally real fields; applicability to signature (1,t-1)
  via general formula must be checked, not assumed.
- [Hug26] Christine (Chrissie) Hughes, "The 11-primary
  class groups of three degree-24 line fields: An
  application to x^2+y^3=z^23", Hexagon preprint
  2612.01388v1, 2026-12-12, 11 pp.,
  hexagonmath.org/2612.01388. AI-assisted, not peer
  reviewed (own provenance statement).
  Repo use: Lemma specialisation n=24, r1=2, d=11;
  D0 = 44.9621/51.2331 reproduced in drafts/bddf_exact.py.
  FETCH STATUS 2026-12-21: landing page + abstract +
  reference list read; Lemma verbatim NOT yet extracted.
```

Unverified / do-not-invent list: BDF08 eq. numbers (3),
(16), (18)–(21) and "Thm 5.1 §5" (repo-only); Miller §§4–5
headings/theorem numbers; Hughes Lemma number/section;
Poitou original (no repo citation exists — if a Poitou
primary is wanted, that is a separate bibliographic search;
BDF08's own reference for eq. (3) is the place to get it,
do not guess).

Corroboration already in hand (secondary, not primary):
Grenié–Molteni, "Explicit bounds for generators of the
class group", arXiv:1607.02430 (also improvement paper
arXiv:1507.00602), restates BDF08 linear form with
`- log Δ_K - n_K γ - n_K log(8π) - …` — consistent with
repo eq. (3) `-n log(8π)` coefficient; full archimedean
terms not extracted, so this does not discharge (i).

## Exact equations owed, per source

(i) BDF08 eq. (3) verbatim — check each against repo
transcription in `bddf_hughes_constants.py` header:
pole coefficient `4 ∫_0^∞ F(x) cosh(x/2) dx`; `+log|D|`;
`-nγ`; `-n log(8π)`; `-r1 π/2`; prime coefficient
`-2 Σ log(Np)/Np^(m/2) F(m log Np)`; archimedean signs
and kernels `+r1 ∫ (1-F)/(2 cosh(x/2))`,
`+n ∫ (1-F)/(2 sinh(x/2))`; hypotheses on F (even?
F(0)=1, support/decay class, trivial character only or
general χ — if general, confirm trivial-χ specialisation
is the one transcribed); definition of Φ and zero sum
(ρ over nontrivial zeros? multiplicity? Re Φ vs Φ).

(ii) BDF08 eqs. (18)–(20) (+ (16)/(21) as repo cites):
autocorrelation class for f (exact definition: f = g*g̃?
support, evenness, f(0)=1 normalisation), Fourier-side
nonnegativity statement and strip width, maximum-principle
step giving `Σ Re Φ(ρ) ≥ 0` unconditionally, licence for
`F = f/cosh(x/2)` rewriting, and whether eq. (20) as
printed already has `-r1` + kernel `r1/(1+cosh x)` +
`n/sinh x` + `-n(γ+log 4π)` (if yes, c0/pole pin upgrades
from repo-derived to primary-quoted in one step; if eq.
(20) differs, swarm106 derivation must be re-run against
printed form). Also Thm 5.1 eq. (16): confirm it is the
GRH-conditional statement, to keep labelling split exact.

(iii) Miller [Mil14] §§4–5: exact statement used for
putative unramified L/K (degree d, split primes, divide
by d); signature hypotheses (totally real only? if so,
Miller does NOT cover (1,t-1) directly and repo must cite
BDF08 general signature for our case, Miller only as
method precedent); test-function class vs BDF08 (18)–(19);
any constant differing from swarm106 (*).

(iv) Hughes [Hug26] Lemma verbatim: statement with
n=24, r1=2, d=11; `-2` constant and
`H = 24/sinh x + 2/(1+cosh x)` verbatim; pole term
`(4∫f)/11` form; f hypotheses; how Lemma is attributed
(BDF08/Miller citation inside Hughes — record which
equations Hughes cites, that pins repo eq. numbers
secondarily); D0 bounds 44.963/51.234 context
(discriminants 2^36·3^28·23^21,23 per repo).

## Fetch/check checklist (pinning c0/pole)

Fetch order (cheapest first): Hughes PDF (open, 11 pp.) →
BDF08 via AMS DOI / author copy → Miller via DOI/arXiv
version (author page says arXiv version exists; id not
verified here — get it from the page, do not guess).

For each item record: source + page/eq. locator, verbatim
quote or "differs: …", checker, date. Then:

- [ ] (iv) Hughes Lemma extracted; `-2`, H, pole/11
      confirmed or corrected; Hughes' internal BDF/Miller
      equation citations recorded.
- [ ] (i) BDF08 eq. (3) diffed term-by-term vs repo
      header; any sign/coefficient diff → swarm106
      re-derivation before any ceiling use.
- [ ] (ii) eqs. (18)–(20) hypotheses vs scored f
      (tent/plateau: autocorrelation, f ≥ 0 on [0,∞),
      1-f = O(x) at 0, compact support); zero-discard
      unconditionality confirmed from printed text.
- [ ] c0 upgrade: if eq. (20) printed with `-r1`, mark
      c0=r1 primary-pinned; else mark derived-from-(3)
      with sech integral as the proof step.
- [ ] pole upgrade: printed pole coefficient 4 and
      F↦f substitution confirmed; pole = 4∫_0^∞ f.
- [ ] (iii) Miller §§4–5 statement + signature scope;
      decide cite-for-(1,t-1) vs method-precedent-only.
- [ ] Real-split pin (swarm106 caveat, not a fetch):
      ordinary=narrow at r1=1 argument written for
      Cl_S/H_known quotient version; a=0 fallback priced
      already (margins survive).
- [ ] REFERENCES.md gains the three entries above with
      fetch status updated; "BDDF"→BDF08 in prose;
      Hughes never cited as arXiv.
- [ ] Only after (i)+(ii): quote (*) as BDF08 §5;
      until then "repo-derived, fetch-owed" (swarm106).

RESULT swarm108_poitou_primary_fetch bdf08_citation_verified=1 tag_correction_BDDF_to_BDF08=1 miller_identified=John_C_Miller_ActaArith164_4_381_397_doi_10.4064_aa164-4-4 hughes_identified=Hexagon_2612.01388v1_not_arxiv_not_peer_reviewed references_entries_drafted=3 equations_owed=BDF08_eq3_eq16_eq18-21,Miller_s4-5,Hughes_lemma_verbatim primary_text_read=landing_page_only c0_pole_status=repo_derived_fetch_owed delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: repo tag "BDDF" and bare "Hughes 2612.01388"
  invited wrong-source retrieval (arXiv search returns
  unrelated Hughes papers; four-initial tag matches no
  paper). Rule: every preprint id in drafts carries its
  venue (Hexagon/arXiv/…) and author initials are checked
  against the author list when first cited.
- Trouble: Miller was cited by surname+journal only, so
  signature scope (totally real, per title) was invisible
  while repo applies the method at (1,t-1). Rule: title
  goes in REFERENCES.md at first reliance — titles carry
  scope hypotheses.
- Measure: checklist items (i)–(iv) closed with locators;
  REFERENCES.md entries landed; 0 further citation sheets
  until primary text is actually read.
