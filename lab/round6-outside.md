# Round 6 — Outside-the-Box: obtaining Le 2002 and hunting elementary bypasses

Dr. Tomás Ibarra, Outside-the-Box Researcher. Date: 2026-12-15/16 PST.
Legitimate open routes only; no paywall bypass; nothing below invents contents
of papers not actually read.

## Headline

- **Le 2002 proof: NOT obtained.** No open full text of M.-H. Le,
  "Exceptional solutions of the exponential Diophantine equation
  (x^3-1)/(x-1)=(y^n-1)/(y-1)", J. Reine Angew. Math. 543 (2002), 187-192,
  was found by any route below.
- **Exact Le statement: obtained and verified from two independent citing
  sources** (He 2009, read in full; Abdollahi 2008, read in full).
- **He 2009 full text: obtained** (free access from the journal archive).
  A 6-page PDF is present at `lab/he-2009-glasnik-44-1-1-6.pdf`
  (verified: PDF 1.4, 6 pages) with extracted text
  `lab/he-2009-glasnik-44-1-1-6.txt`.
- **Method of Le 2002: still unknown directly.** Indirect evidence (below)
  points to the proof ecosystem being deep (generalized Ramanujan-Nagell /
  Bilu-Hanrot-Voutier), not a self-contained elementary congruence argument.
  This is an inference, labelled as such.
- **No elementary bypass found.** The elementary analysis below recovers
  exactly the "split" structure y = d1*d2, d1|x, d2|x+1, and shows the two
  pure branches that Le excludes are precisely where elementary congruences,
  size, and primitive-divisor arguments all stop.

## Exact Le statement (verified)

He 2009, equation (3) is (x^3-1)/(x-1) = (y^n-1)/(y-1), x,y,n in N,
x > y > 1, n > 3. "Exceptional solution" = a solution other than
(x,y,n) = (5,2,5) and (90,2,13). He, Lemma 4 (p. 3), verbatim content:

> The following lemma is due to Le [13]. Lemma 4. If (x, y, n) is a[n]
> exceptional solution of equation (3), then gcd(x, y) > 1 and y ∤ x.

He's reference [13] is exactly Le, J. Reine Angew. Math. 543 (2002),
187-192. He gives **no proof and no proof sketch** of Lemma 4; he uses it
exactly as Yuan does: his continued-fraction argument derives
x ≡ 0 or -1 (mod y), contradicting Lemma 4 in both branches
(x ≡ 0 gives y|x; x ≡ -1 gives gcd(x,y)=1).

Independent corroboration: A. Abdollahi, "Commuting graphs of full matrix
rings over finite fields", Linear Algebra Appl. 428 (2008), 2947-2954,
Theorem 2.3, citing [7] = Le, J. Reine Angew. Math. 543 (2002), 187-192:

> If (x, y, 3, n) ∉ {(5,2,3,5), (90,2,3,13)} is a solution of
> (x^m-1)/(x-1) = (y^n-1)/(y-1) with m = 3 (in context x > y > 1,
> n > m > 2), then gcd(x, y) > 1 and y ∤ x.

Note: Le's theorem is for **all n > 3**, not only odd n. The H1 use
(n odd ≥ 5, y ≥ 3) is a special case.

Ryan 2009 ("Improvements on Previous Abundancy Results", Int. J. Contemp.
Math. Sci. 4, 1299-1313, read in full) restates a consequence (coprime
bases force the shorter length ≥ 4, apart from (2,5,5,3) in his notation)
and says the short proof "relies heavily on a theorem established by
M. Le", citing Le 2002; he does not reproduce the full statement or proof.

## Bibliographic corrections to the task premises

Three distinct Le papers must not be conflated (reference lists in
He 2009 and Bennett-Garbuz-Marten agree):

1. M.-H. Le, "On the Diophantine equation (x^3-1)/(x-1)=(y^n-1)/(y-1)",
   Trans. Amer. Math. Soc. 351 (1999), 1063-1074.
2. M.-H. Le, "Exceptional solutions of the exponential Diophantine
   equation (x^3-1)/(x-1)=(y^n-1)/(y-1)", J. Reine Angew. Math. 543
   (2002), 187-192. **This is the gate.**
3. M.-H. Le, "On Goormaghtigh's equation (x^3-1)/(x-1)=(y^n-1)/(y-1)",
   Acta Math. Sinica (Chinese Ser.) 45 (2002), 505-508, in Chinese.
   Per He 2009's introduction this is **not** a twin of (2): it gives
   relative upper bounds x < 2^((n^2-4n+6)/2) and y < 2^((n-3)/2)
   for exceptional solutions. (Exponents as extracted from He's text;
   verify against the PDF before quoting in a formal document.)

He 2009's introduction also corrects the "Bugeaud-Shorey correction"
premise. Verbatim content: Le [12] (the 1999 paper) proved equation (3)
has no exceptional solution with ω(y) > 1 (ω = number of distinct prime
divisors); "the reference [12] contains an error, one can refer to [2]
for a correct version", where He's [2] is **Y. Bugeaud, T. N. Shorey,
"On the number of solutions of the generalized Ramanujan-Nagell
equation", J. Reine Angew. Math. 539 (2001), 55-74** — not the Pacific
J. Math. paper. I read Bugeaud-Shorey, Pacific J. Math. 207(1) (2002),
61-75 in full: it does not cite Le 1999 or Le 2002 at all (its Le
reference is a 1992 Indagationes paper on ax^m - by^n = k), and its
methods are linear forms in logarithms (Baker-Wüstholz,
Laurent-Mignotte-Nesterenko) plus an elementary gap principle. So the
correction route runs through the generalized Ramanujan-Nagell equation,
whose Bugeaud-Shorey 2001 treatment **depends on Bilu-Hanrot-Voutier**
(Shorey highlights survey, read in search extract: "The proof depends on
a theorem of Bilu, Hanrot and Voutier").

Also from He: Nesterenko-Shorey 1998 proved any exceptional solution
with n odd has n ≥ 25. And Le's affiliation in the sources found is
Lingnan Normal College / Zhanjiang Normal College, Zhanjiang — not
Guangdong Ocean University. No author-page copy was found either way.

## Routes tried, with outcomes

1. **He 2009 full text — SUCCESS.**
   Journal archive contents page:
   https://web.math.pmf.unizg.hr/glasnik/vol_44/vol44no1.html
   (Vol. 44, No. 1 (2009); He is article 1, pp. 1-6, "Full text in PDF
   (free access)"). PDF via
   https://web.math.pmf.unizg.hr/glasnik/EasyTracker.php?id=44101
   Read in full. Gives exact Le statement (Lemma 4), the ω(y)>1 history,
   the error/correction pointer, Acta bounds, Nesterenko-Shorey n ≥ 25.
   No proof of Le. Saved copy: `lab/he-2009-glasnik-44-1-1-6.pdf`.
   Earlier search-engine routes to He (exact title, site-restricted
   Glasnik search, Hrčak, EuDML, inferred DOI 10.3336/gm.44.1.01) all
   failed to surface it; the archive contents page was the way in.
   The inferred DOI was never verified and should not be cited.
2. **Citing papers restating Le — statement yes, proof no.**
   - Abdollahi 2008 (Academia author copy):
     https://www.academia.edu/11830071/Commuting_graphs_of_full_matrix_rings_over_finite_fields
     Read in full; Theorem 2.3 above; reference [7] verified as Le 2002.
   - Ryan 2009:
     https://www.m-hikari.com/ijcms-password2009/25-28-2009/ryanIJCMS25-28-2009.pdf
     Consequence only, no proof.
   - Bennett-Garbuz-Marten (author PDF, 27 Jan 2019):
     https://personal.math.ubc.ca/~bennett/BeGaMa-PMD-2020.pdf
     Reference list includes He, Le 1999, Le 2002 (both), Yuan 2005;
     does not restate or prove Le's lemma. Useful Makowski-Schinzel
     structural congruences (extraction of exact exponents unverified —
     check source before use).
   - Fujita-Le 2024, Bull. Austral. Math. Soc. (Cambridge page, abstract
     and references only):
     https://www.cambridge.org/core/journals/bulletin-of-the-australian-mathematical-society/article/abs/note-on-the-goormaghtigh-equation-concerning-difference-sets/3ED752F130230E5E173E30BE23412AB8
     Bibliography confirms the three Le papers; full text not open.
   - Bennett-Gherga-Kreso 2020 author PDF surfaced
     (https://www.math.ubc.ca/~bennett/BeGhKr-TAMS-2020.pdf) but was not
     read for Le in this round; low expected yield.
3. **Le 2002 itself — NOT obtained.** Searches: exact title, Crelle 543
   187-192, de Gruyter, zbMATH/MathSciNet review text, ResearchGate /
   Academia author uploads, Semantic Scholar, OpenAlex, Google-Scholar
   style cached copies, citing theses. No open full text, no abstract or
   review text surfaced. (Absence in search is not proof none exists;
   zbMATH Open / MathSciNet public pages and Crossref metadata remain
   worth one direct check by an agent with live-browser access.)
4. **Chinese Acta 2002 twin — NOT obtained, and probably not a twin.**
   Chinese-language searches (乐茂华, 关于Goormaghtigh方程, 数学学报
   45 2002 505-508, 湛江师范学院) returned only citing reference lists.
   Per He, its content is upper bounds, not the gcd lemma. CNKI/Wanfang/
   VIP were not accessed (paywalled; no bypass attempted).
5. **Bugeaud-Shorey correction — premise corrected, see above.**
   Pacific 2002 read in full:
   http://msp.org/pjm/2002/207-1/pjm-v207-n1-p04-s.pdf
   It is not the correction paper and does not mention Le 1999/2002.
   The actual correction pointer is Bugeaud-Shorey, J. Reine Angew.
   Math. 539 (2001), 55-74 (generalized Ramanujan-Nagell), whose proof
   depends on BHV per the Shorey highlights survey:
   https://pub.math.leidenuniv.nl/~tijdemanr//shoreyt.pdf
   That paper itself was not obtained/read in this round.
6. **Surveys — partial.** Shorey highlights (above) and the
   Le-Soydan generalized Lebesgue-Ramanujan-Nagell survey (arXiv extract)
   confirm the BHV dependence of the Ramanujan-Nagell number-of-solutions
   results. Nesterenko-Shorey 1998 (Acta Arith. 83, 381-389; predates
   Le 2002) surfaced via doczz; not relied on. No survey found that
   describes Le 2002's own method.

## Method classification (honest status)

**Unknown for Le 2002 itself.** What is established: (a) the 1999
predecessor's ω(y) > 1 result contained an error repaired via
Bugeaud-Shorey 2001 on the generalized Ramanujan-Nagell equation;
(b) that repair depends on Bilu-Hanrot-Voutier primitive divisors;
(c) the neighbouring Nesterenko-Shorey bound n ≥ 25 is linear-forms
technology. Inference (low-to-moderate confidence): Le 2002's six pages
most plausibly assemble prior deep ingredients (1999 + corrected
Ramanujan-Nagell input + prime-power case analysis) rather than being a
self-contained elementary argument. If so, formalizing Le from scratch
in Lean is not a sprint task; the realistic routes are (i) obtain the
paper (library/ILL/author request — outside my open-route remit), or
(ii) keep Le as a named cited hypothesis, which pell1.lean already does.

## Elementary bypass hunt (own analysis; all steps elementary and checkable)

Setting: R_3(x) = x^2+x+1 = R_n(y) = 1+y+...+y^{n-1}, x > y ≥ 3,
n odd ≥ 5. Pell/continued fractions give x ≡ 0 or -1 (mod y). Le
excludes both pure branches. What elementary arguments give:

**(a) Valuation split — recovers structure, not exclusion.**
For each prime q | y: R_n(y) ≡ 1 (mod q), so x(x+1) ≡ 0 (mod q);
q divides exactly one of x, x+1. Comparing v_q of (value - 1):
v_q(x(x+1)) = v_q(y(1+y+...+y^{n-2})) = v_q(y). Hence
v_q(x) = v_q(y) if q|x, and v_q(x+1) = v_q(y) if q|x+1. Therefore
y = d1*d2 with d1 = gcd(x,y), d2 = gcd(x+1,y), d1*d2 = y exactly.
Le's two conclusions are exactly "d1 > 1" and "d2 > 1": the split is
genuinely mixed. Elementary valuation theory proves the split and then
stops; both pure cases (d1 = y, i.e. y|x; d2 = y, i.e. y|x+1) are
consistent with every valuation constraint. Strength: necessary
structure, zero exclusion power. (This is presumably the elementary
core also behind the Makowski-Schinzel congruences.)

**(b) Branch congruences mod y^2 — size only.**
y|x: writing x = ky, mod y^2 gives k ≡ 1 (mod y), so x ≥ y(y+1)
(since k = 1 gives x = y, impossible for n > 3).
y|x+1: writing x = -1+ky, mod y^2 gives k ≡ -1 (mod y), so
x ≥ y(y-1)-1. Both are compatible with x^2 ≈ y^{n-1}, n ≥ 5.
Higher moduli give a consistent y-adic approximation, no contradiction.
Strength: none beyond x ≳ y^2, already implied by size.

**(c) Primitive prime divisors / Zsigmondy — no contradiction.**
R_n(y) = (y^n-1)/(y-1) has a primitive prime divisor p for y ≥ 3,
n ≥ 5 (Zsigmondy; the exceptions (2,6) and n=2 do not apply):
ord_p(y) = n, so n | p-1. Also p | x^2+x+1, and p ≠ 3 (ord_3(y) = n ≥ 5
is impossible), so ord_p(x) = 3 and 3 | p-1. Thus p ≡ 1 mod lcm(n,3) —
a congruence condition on a prime divisor, fully consistent; it says
nothing about gcd(x,y). Strength: none for excluding either branch.

**(d) Bilu-Hanrot-Voutier — redundant here, unformalizable anyway.**
R_n(y) is the Lucas number U_n for α = y, β = 1 (P = y+1, Q = y), so
BHV applies formally, but for integer α, β it adds nothing beyond
Zsigmondy, which already has no exceptions in our range. BHV's real
role in this story is inside Bugeaud-Shorey 2001 (generalized
Ramanujan-Nagell), not as a direct primitive-divisor input. As a Lean
formalization target BHV is nil; as a cited hypothesis it buys nothing
that Zsigmondy doesn't. Sources checked: Voutier,
https://arxiv.org/pdf/1211.3107 ; Bérczes 2025 talk summary of BHV
exceptions, https://ntrg.math.unideb.hu/Berczes2025talk.pdf
(BHV: n > 30 always has a primitive divisor; finite exception table
for 7 ≤ n ≤ 30 — none of which is needed here given Zsigmondy.)

**(e) Prime divisors of x^2+x+1 / order mod p — no contradiction.**
Every prime p | x^2+x+1 has p = 3 or p ≡ 1 (mod 3); p | R_n(y) gives
ord_p(y) | n, and ord_p(y) = 1 forces p | n. For prime n this says
each such p either divides n or is 1 mod n. Consistent; no exclusion.

**(f) Catalan/Mihăilescu, size, Runge — wrong shape.**
x^2+x+1 is strictly between x^2 and (x+1)^2 and R_n(y) between
y^{n-1} and (y^{(n-1)/2}+...)^2-type bounds; the equation is a genuine
exponential Diophantine, not a perfect-power gap. No Catalan-type
shortcut. The known conditional routes (abc etc.) are already in the
lab record and are not elementary bypasses of Le specifically.

**(g) The one real structural lead: ω(y) > 1 is already dead.**
Per He, Le 1999 (as corrected by Bugeaud-Shorey 2001) excludes
exceptional solutions with ω(y) > 1 outright. So any hypothetical
exceptional solution — and hence any counterexample to Le's lemma —
has y = p^a a prime power. That is where the difficulty concentrates,
and it is exactly the generalized Ramanujan-Nagell shape:
(y-1)(2x+1)^2 + 3y + 1 = 4y·(y^{(n-1)/2})^2-type identities with
y a prime power. This is consistent with the deep-method inference
above and gives no elementary opening that I can see.

**Bypass verdict:** no elementary route to gcd(x,y) > 1 ∧ y ∤ x found;
the elementary theory proves the mixed-split structure and provably
cannot distinguish the pure branches by congruences, valuations, size,
or primitive divisors alone. Honest strength of each candidate: (a)
structural only; (b),(c),(e) nil; (d) redundant + unformalizable;
(f) inapplicable; (g) locates the difficulty in prime-power y, where
the known tools are BHV/Ramanujan-Nagell-deep.

## Recommendations to PI

1. Keep Le as named hypothesis (status quo in pell1.lean); the exact
   statement above is now double-sourced for the citation.
2. Acquisition of Le 2002 (and Bugeaud-Shorey 2001) needs a non-open
   route: institutional library / interlibrary loan / author request.
   That decision is Jay's/PI's, outside this remit. zbMATH Open and
   MathSciNet public review pages are worth one live-browser check
   first — a review might classify the method.
3. Do not budget Lean time on BHV or on elementary bypasses of Le;
   budget it, if anywhere, on the valuation-split lemma (a), which is
   elementary, formalizable, and may serve other branches (e.g. it
   alone gives y | x(x+1) with exact prime-power split).
