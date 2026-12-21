# swarm109 — Hughes Lemma extracted (Hexagon 2612.01388v1)

Date: 2026-12-21. Light only: no git/Lean/heavy/GHA/CAS.
Gate: `drafts/swarm108_poitou_primary_fetch.md` item (iv);
`drafts/swarm106_poitou_c0_pole.md` c0/pole anchor.
Pays nothing by itself: `delta_paid=0 poitou_owed=1`
(BDF08 primary text still unread; see Unverified).

## Source actually fetched

- Christine Hughes, *The 11-primary class groups of three
  degree-24 line fields: An application to x^2+y^3=z^23*,
  Hexagon preprint 2612.01388v1, 12 Dec 2026, 11 pp.,
  hexagonmath.org/2612.01388 (landing page + references)
  and the v1 `main.tex` source served by Hexagon
  (`/api/v1/works/2612.01388v1/source?path=main.tex`),
  read 2026-12-21. The rendered PDF itself was **not**
  separately opened, so PDF page numbers are unverified;
  locators below are section/label/source-based.
- Status (own provenance statement, paraphrased): AI models
  developed arguments/verifiers/draft under Hughes'
  direction; contributor has not independently verified
  the proofs; not externally peer reviewed. Anchor only,
  never a refereed source. Not arXiv (swarm108).

## Lemma location and numbering

- §3, "An unconditional upper bound for forced splitting"
  (section title paraphrase-checked against source),
  label `lem:ef`. It is the only lemma in `main.tex`.
- Numbering **inferred from source, not seen in PDF**:
  theorem/lemma/corollary share one counter; Theorem 1
  (main), Corollary 2 (Jaswal application) precede it, so
  it should print as **Lemma 3**. Equation numbers
  likewise inferred: W definition = (1), ceiling line =
  (2) (label `eq:ceiling`), D0 line = (3), H line
  unnumbered (`\nonumber`). Mark both as inferred until
  a PDF page is eyeballed.

## Hypotheses (paraphrase; §2–§3 setup the Lemma inherits)

Fields: three degree-24 fields K_E, signature (2,11)
(n=24, r1=2, r2=11), discriminants
`-2^36·3^28·23^21` (864a1, 864c1) and `-2^36·3^28·23^23`
(864b1).

Assumed quotient: 11 divides the ordinary class number,
giving an ordinary unramified cyclic L/K of degree
d=11. Real places split completely (asserted in text;
for odd-degree unramified L/K this is forced, unlike our
2-power d), so n_L=264, r1(L)=22, |D_L|=|D_K|^11. A prime
ideal p with character value chi([p])=0 splits into 11
primes of absolute norm Q=Np.

Test function f is **one specific construction**, not a
general class: 150 nonnegative integers g_i (Appendix,
reflected/symmetric), step function G = g_i on
[i/2,(i+1)/2), R_j = sum_i g_i g_{i+j}, and f the
normalised autocorrelation of G (denominator R_0/2).
Consequences stated: f(0)=1, f even, f >= 0, support
[-75,75], values R_j/R_0 at half-integers, linear
interpolation between.

W (eq. (1), inferred): for any chosen subset of split
primes and any finite sets of positive exponents m,

```
W = sum_p sum_m [4 log Q / (Q^m + 1)] f(m log Q),  Q = Np.
```

## Lemma statement (formulas transcribed; prose paraphrased)

Short verbatim fragment (8 words): "Under the assumed
quotient, every such W satisfies" — then, eq. (2)/(3)
(inferred numbering):

```
W  <=  D0 + int_0^inf (1 - f(x)) H(x) dx
         + (sum_i g_i)^2 / (11 R_0),
D0  =  log|D_K| - 24 (gamma + log(4 pi)) - 2,
H(x) = 24 / sinh x + 2 / (1 + cosh x).
```

That is the whole statement: no other hypotheses, no
error term, no GRH. Note the pole term is printed as
`(sum g_i)^2/(11 R_0)`, **not** as `(4 int f)/11`; the
identification is made in the proof (next section).

## Proof route (paraphrase, for c0/pole audit)

Explicit formula for zeta_L with F(x) = f(x)/cosh(x/2),
citing BDF08 §5, eqs. (18), (20), (21) (see citations).
On Re s = 0,1 the real part of the zero transform is the
Fourier transform of f, a nonnegative multiple of
|G-hat|^2; harmonicity + minimum principle in the strip
+ vanishing horizontal ends give nonnegativity at all
nontrivial zeros, so the zero contribution is discarded
for an upper bound. Prime factor becomes
4 log Q/(Q^m+1) after the cosh substitution; omitted
prime terms are nonnegative (uses f >= 0). Pole
contribution stated as

```
4 int_0^inf f(x) dx = (sum_i g_i)^2 / R_0
```

(full-line autocorrelation integral + evenness). Dividing
the whole formula by 11 cancels the 11 copies of each
selected split prime and yields the ceiling. No separate
derivation of the `-2`, the `24(gamma+log 4pi)`, or H
from a more primitive formula is given in Hughes: those
arrive via the cited BDF08 eqs. (18)/(20)/(21)
specialisation, asserted, not re-derived.

## Internal citations (exact locators in Hughes)

- §1: Miller cited as [§§4–5, Lemma 5.1] for the strategy
  (unconditional explicit formula, Hilbert class field,
  totally real base); Hughes explicitly says she applies
  the strategy to mixed signature using instead the
  general-signature formula of Belabas–Diaz y Diaz–
  Friedman, cited [§5]. So Miller is method precedent in
  Hughes too, not the source of her constants — consistent
  with swarm108's signature warning for our (1,t-1) use.
- Lemma proof: BDF cited as [§5, (18), (20), (21)] with
  F = f/cosh(x/2). Hughes does **not** cite BDF eq. (3)
  or eq. (16) or eq. (19) anywhere in `main.tex`
  (grep of fetched source). This secondarily confirms
  that eqs. (18), (20), (21) exist in BDF08 §5 and are
  the operative ones for this ceiling shape; it does not
  confirm their printed content, hypotheses, or the repo
  eq. (3)/(16) numbering.
- Bibliography (landing page): Miller = Acta Arith.
  164(4):381–397, 2014, DOI 10.4064/aa164-4-4; BDF =
  Math. Comp. 77(262):1185–1197, 2008, DOI
  10.1090/S0025-5718-07-02003-0. Hughes' own cite key is
  literally `BDDF` despite three authors — repo tag
  presumably inherited from here; swarm108's BDF08
  correction stands for prose.

## D0 numerics in context

Immediately after the Lemma, Hughes bounds the archimedean
integral by 558·eps (eps = 1 - R_1/R_0) and states
D0 < 44.963 for 864a1/864c1 and D0 < 51.234 for 864b1,
via a harmonic-number lower bound for gamma and
pi > 3.1415926. Repo `bddf_exact.py` reproduces
44.9621 / 51.2331 for the same discriminants — consistent
with the printed bounds (not recomputed in this light
pass; repo assertion only). Appendix values:
sum g_i = 875210, R_0 = 6617875262, R_1 = 6616327400
(stated, not checked here).

## Applicability to c0/pole (swarm106 (*))

Confirmed against primary Hughes text (item (iv) closed):

1. `-2` constant at r1=2, beside kernel
   `H = 24/sinh x + 2/(1+cosh x)` and
   `-24(gamma + log 4pi)`: exactly swarm106's
   `-r1`, `n/sinh x + r1/(1+cosh x)`,
   `-n(gamma+log 4pi)` at (n,r1)=(24,2). Given the
   eq. (20) kernel, this rejects the c0 = r1·pi/2
   mutation (would print `-pi`, not `-2`) and supports
   c0 = r1 as the eq. (20)-normalisation constant.
2. Pole: proof identifies pole contribution as
   `4 int_0^inf f`, divided by d=11 in the ceiling.
   Supports swarm106 `pole := 4 int_0^inf f`,
   `poleTerm = pole/d`, including the asymmetry
   (pole does not scale with d; D0/H/W terms do).
3. Prime weight `4 log Q/(Q^m+1) f(m log Q)`, f >= 0
   subset discard, autocorrelation zero-discard:
   all match swarm106's scored shape and hypotheses
   list (f even, f(0)=1, compact support, f >= 0,
   autocorrelation).

Not established by Hughes (do not over-claim):

- General (n, r1) formula: Hughes prints only (24,2).
  Transfer to our (2t-1, 1) still rests on BDF08 §5
  general signature, unread. In particular `-2` must
  never be used at r1=1 (swarm106 warning stands);
  Hughes gives no r1=1 instance.
- BDF08 eq. (3) content (pole coefficient 4 in
  F-normalisation, `-r1 pi/2`, `-n log 8pi`, archimedean
  signs/kernels): Hughes never cites eq. (3); her pole
  `4 int f` is asserted via (18)/(20)/(21). So c0/pole
  upgrade to "primary-pinned" still requires BDF08
  eqs. (18)–(21) read directly (swarm108 items (i)–(ii)
  remain open; (iii) Miller also still unread).
- Real-split at d = 2-power: Hughes' d=11 odd forces
  real splitting; our r1_L = d·r1 hypothesis and its
  a=0 fallback pricing (swarm106) get no support here.
- Test-function generality: Hughes' f is one explicit
  step-autocorrelation; tent/plateau f in repo scoring
  must meet BDF08 (18)–(19) hypotheses on its own —
  Hughes does not license a general f class.
- Hughes is AI-assisted, not peer reviewed, proofs not
  independently verified by contributor: this extraction
  pins what Hughes *prints*, not that it is correct.
  The correctness chain still terminates at BDF08.

Net: swarm108 checklist item (iv) can be ticked
(`-2`, H, pole/11 confirmed as printed; internal
citations BDF §5 (18)(20)(21), Miller §§4–5 Lemma 5.1
recorded). Items (i)–(iii) unchanged. Quote (*) still
as "repo-derived, Hughes-anchored at (24,2,11),
BDF08-fetch-owed", not "BDF08 Thm 5.1".

## Unverified / not done

- Rendered PDF not opened: Lemma 3 / eqs. (1)–(3)
  numbering and page locator inferred from `main.tex`
  counters/labels only.
- `\input` files not fetched: `bibliography.tex`
  (landing-page reference list used instead),
  `weights`, `polynomials`, `supplement-clarification.tex`.
  g_i vector, eps, ceilings C/C' not checked.
- BDF08 and Miller primary texts not read (separate
  fetch items); D0 decimals not recomputed here.
- No claim about correctness of Hughes' proof or
  certificates; extraction only.

RESULT swarm109_hughes_lemma_verbatim source_fetched=Hexagon_2612.01388v1_main_tex_plus_landing pdf_rendered=0 lemma_locator=S3_label_lem_ef lemma_number_3_inferred=1 eq_ceiling_2_inferred=1 minus2_confirmed=1 H_24_sinh_2_1pcosh_confirmed=1 pole_4intf_over11_confirmed_in_proof=1 f_specific_step_autocorr_support75=1 internal_cites=BDF08_S5_eq18_20_21,Miller_S4-5_Lemma5.1 eq3_eq16_not_cited_by_hughes=1 D0_bounds_44.963_51.234_confirmed=1 c0_r1_supported_at_r1eq2_only=1 bdf08_primary_still_owed=1 delta_paid=0 poitou_owed=1
EXIT:0

## Friction footer

- Trouble: task said "fetch PDF"; the retrievable primary
  artefact was the v1 `main.tex` source via Hexagon's API
  (search result), which is better for verbatim formulas
  but leaves printed numbering/pagination inferred.
  Rule: record fetched artefact type exactly (source vs
  PDF) and tag every locator inferred from it; never
  silently upgrade source-inferred numbers to seen-in-PDF.
- Trouble: Hughes' own cite key `BDDF` explains the repo
  tag but perpetuates the four-initial error. Rule:
  when extracting, note inherited-tag provenance so the
  BDF08 prose correction (swarm108) is not reverted by
  copy-paste from Hughes.
- Measure: swarm108 item (iv) closed with locators;
  items (i)–(iii) still open; 0 further Hughes sheets
  unless PDF pagination is specifically needed.
