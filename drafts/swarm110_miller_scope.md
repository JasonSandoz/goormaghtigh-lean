# swarm110 — Miller §§4–5 / Lemma 5.1 signature scope

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS.
Source read this run: publisher PDF text of John C. Miller,
"Class numbers of totally real fields and applications to the
Weber class number problem", Acta Arith. 164(4):381–397 (2014),
DOI 10.4064/aa164-4-4, §§4–5 (pp. 384–387). Text extraction
garbles some halves/exponents; statements below are the
reconstructed printed forms, cross-checked against
`drafts/swarm106_poitou_c0_pole.md`. Pays nothing:
`delta_paid=0 poitou_owed=1`.

## What Miller actually states

- §4 ("An identity for the class number of a totally real
  field") first quotes Poitou's explicit formula for a
  **general** number field of degree `n` with `r1` real
  embeddings (p. 384): `log|d(K)| = r1·π/2 + n(γ+log 8π)
  − n∫(1−F)/(2 sinh(x/2)) − r1∫(1−F)/(2 cosh(x/2))
  − 4∫F cosh(x/2) + Σ_ρ Φ(ρ) + 2Σ_{P,m} (log NP)/NP^{m/2}
  F(m log NP)`, `F` even Schwartz, `F(0)=1`. This is the same
  formula as the repo's transcribed BDDF eq. (3), rearranged —
  so Miller §4 is a primary anchor for eq. (3)'s constants
  (`−r1π/2`, `−n log 8π`, pole coefficient 4, both archimedean
  kernels) at **general signature**, even though nothing after
  it is.
- He then specialises immediately: "Let K be a totally real
  field", applies the formula to the Hilbert class field
  `H(K)` (degree `hn`, root discriminant unchanged), and gets
  identity (4.1) with per-degree constants
  `C = π/2 + γ + log 8π` and
  `G(F) = ∫(1−F)[1/(2 sinh(x/2)) + 1/(2 cosh(x/2))] dx`.
  Both kernels carry coefficient 1 **because `r1 = n`** for
  `K` and hence for `H(K)`; the `r1/n` weight has been
  silently set to 1.
- §5, Lemma 5.1 (unconditional): `K` **totally real** of
  degree `n`, `F(x) = exp(−(x/c)²)/cosh(x/2)`, `S` a set of
  rational primes totally splitting into principal prime
  ideals of `K`, `B = π/2 + γ + log 8π − log rd(K) − G(F)
  + 2Σ_{p∈S,m} (log p)/p^{m/2} F(m log p)`. If `B > 0` then
  `h < 2c√π/(nB)`. Lemma 5.2 is the GRH twin (bare Gaussian
  `F`, no `cosh` denominator). The `F = f/cosh(x/2)` shape in
  5.1 is exactly what makes `Φ ≥ 0` on the whole critical
  strip, i.e. the unconditional zero discard.

## Signature scope vs ours

Ours: `r1=1, r2=t−1, n=2t−1`, putative unramified `L/K` of
degree `d=2^(B+1)` (swarm106 (*)). Miller's Lemma 5.1 does
**not** cover this, in three distinct places:

1. **Constants.** `C` and `G(F)` bake in `r1=n`. At `r1=1`
   the per-degree archimedean weight is `r1/n = 1/(2t−1)`,
   not 1; in eq. (20) form that is the `−1` (not `−n`, not
   Hughes' `−2`) and kernel `H = (2t−1)/sinh x + 1/(1+cosh x)`.
   Quoting Lemma 5.1's `B` at our signature would overstate
   the archimedean subtraction by a factor `n` on the real
   kernel — anti-conservative, same failure mode as importing
   Hughes' `−2` at `r1=1`.
2. **Real places of the extension.** `H(K)` over totally real
   `K` is totally real for free; Miller never faces a
   real-split hypothesis. Our `r1_L = d·r1` step (ordinary =
   narrow, swarm106 caveat, `a=0` fallback priced at
   `1−I_r ∈ (0,1)`) has no Miller analogue and gets no
   support from §§4–5.
3. **Prime input and conclusion shape.** Miller's `S` is
   rational primes splitting into *principal* ideals of `K`,
   feeding a class-number bound `h < 2c√π/(nB)` for one
   specific Gaussian `F`. Ours is certified prime ideals of
   `K` splitting in a putative `L`, feeding the ceiling
   `W_P ≤ … + (4∫f)/d` for tent/plateau autocorrelation `f`.
   Neither the hypothesis class nor the conclusion is
   Lemma 5.1's.

## What transfers: method, not statement

- The strategy, verbatim as Hughes also uses it (swarm109):
  apply the unconditional explicit formula not to `K` but to
  an unramified extension (Hilbert class field / putative
  `L`), use root-discriminant invariance, divide by the
  degree so the pole term alone shrinks (`/h` resp. `/d`),
  lower-bound the prime sum by the split primes one can
  certify, discard the zero sum by `Φ ≥ 0` on the strip via
  `F = f/cosh(x/2)`, and read off a contradiction/bound from
  positivity of the resulting bracket (`B > 0`).
- The §4 general-`r1` Poitou quotation as a primary-source
  pin for eq. (3) constants (swarm108 fetch item (iii) can
  be ticked for the formula; item (i) BDDF eq. (3) verbatim
  is now corroborated, not merely transcribed — but BDDF
  eqs. (18)–(21) hypotheses on `f` remain unread, item (ii)).
- Nothing else: no constant, kernel coefficient, test
  function, or bound from Lemma 5.1/5.2 may be cited at
  signature `(1,t−1)`. Correct citation for our ceiling
  remains "repo-derived from BDDF §5 general-signature
  formula, Miller §§4–5 / Hughes as method precedent"
  (swarm106/109 labelling unchanged).

RESULT swarm110_miller_scope miller_primary_read=1 s4_poitou_general_r1=1 eq3_constants_corroborated=1 lemma51_totally_real_only=1 lemma51_covers_r1eq1=0 constants_transfer=0 method_transfer=1 realsplit_support_from_miller=0 bddf_eq18_21_still_owed=1 delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: swarm108/109 left "Miller §§4–5 unread" as a
  single item, but §4's general-signature Poitou quote and
  §5's totally-real Lemma 5.1 have opposite transfer
  verdicts; bundling them hid that one fetch both pins
  eq. (3) and kills Lemma 5.1 as a citable statement for us.
  Rule: split fetch items by statement, not by paper, when
  signature scope is the question.
- Trouble: publisher PDF text extraction mangles halves and
  exponents (`cosh x` for `cosh(x/2)`, dropped squares);
  every formula above needed reconstruction against
  swarm106. Rule: quote Miller formulas as "reconstructed
  from publisher text", never as verbatim transcription,
  until a rendered-page read is done.
