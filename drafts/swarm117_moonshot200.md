# swarm123 moonshot200 (swarm117 series) — Brunn–Minkowski / Prékopa–Leindler sumset growth of the Mumford box for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.

Distinctness: grep over `drafts/swarm117_moonshot*.md` (≤199, title written
first) plus `drafts/theories{,2}/t*.md` gives 0 prior hits for
Brunn / Prékopa / isoperimetric (only this file). Not in B1–B50 as
recorded. Closest neighbours, different mechanisms: moonshot152
(Shearer/Loomis–Whitney entropy of projections), moonshot196
(Dvoretzky–Milman/John position of the box — sections, not sumsets),
moonshot135 (Banaszczyk/Beck–Fiala discrepancy balancing).

## The idea

Live gaps: C19 orbit-divisor span 5/6 (gap 1), t12 span 5/7 (gap 2).
Candidates are Mumford pairs in a coefficient box cut by prime screens;
all found so far land in the known span, and one (C19) resp. two (t12)
`F2`-dimensions of the Selmer kernel are missing. Brunn–Minkowski
`|A+B|^{1/d} ≥ |A|^{1/d}+|B|^{1/d}` (and its Prékopa–Leindler /
isoperimetric relatives) say sumsets grow. Hope: take `A` = screen
survivors in the box; forced growth of `A+A` overflows the known coset,
so some sum — hence some candidate — must occupy the missing coset,
giving existence of the missing generator without enumeration, or a
rigorous box-size bound for the search.

## Cheap test (run, exact)

Model: `g` coefficient bits, known coset = even-parity kernel of the
missing `F2` functional, `A` = *all* known-coset points of `{0,1}^g`
(the most favourable case for growth):

```
g=4  |A|=8    |A+A|_Z=33    counting-BM demand (2|A|^{1/g})^g = 128
g=6  |A|=32   |A+A|_Z=333   counting-BM demand                = 2048
g=8  |A|=128  |A+A|_Z=3153  counting-BM demand                = 32768
     (A+A) mod 2: exactly the 2^{g-1} even points; missing-coset hits = 0
     full box comparison: |{0,1}^g + {0,1}^g| = 3^g (81, 729, 6561)
F2 analogue: A={0,e1} in F2^g, |A+A|=2, BM form would demand >=32 (g=4), >=128 (g=6)
convolution of even-parity indicator with itself (g=6): support = 32 even
points of 64, odd support empty
```

## Why it dies (structural, three independent reasons)

1. **Subgroup trap — growth cannot leave the known coset.** The missing
   coset is a coset of the known span `H` in an `F2`-quotient. Any sum
   (Jacobian sum, or coefficient sum reduced mod 2) of two known-coset
   elements lies in `H+H = H`. The table's last columns are this in
   miniature: `(A+A) mod 2` is exactly the even half, 0 missing hits, at
   maximal `A`. Sumset growth, however large in `Z^g`, is growth
   *inside* the wrong coset. Reaching the missing coset requires an
   element outside `H` as input — which is the missing generator itself.
   Circular.
2. **Wrong measure: BM is vacuous/false for the candidate set.**
   Brunn–Minkowski/Prékopa–Leindler concern Lebesgue volume in `R^d`;
   a finite set of Mumford pairs has volume 0, so the inequality says
   `0 ≥ 0`. The counting-measure analogue is simply false (table:
   `33 < 128`, `333 < 2048`; even the full box gives `3^g < 4^g`), and
   in `F2^g` — where the coset actually lives — `A={0,e1}` has
   `|A+A|=|A|`. Thickening candidates to unit cubes restores BM but the
   grown sumset consists of non-integral points of `R^g` that are not
   Mumford pairs, pass no screens, and carry no coset.
3. **Coefficient sum ≠ divisor sum.** Even ignoring parity, the sum of
   two Mumford pairs coefficient-wise is not the Jacobian sum of the
   divisors (Mumford arithmetic is nonlinear, via resultant/Hensel
   steps), so `A+A` in coefficient space is not a set of orbit divisors
   at all; and the true Jacobian sumset falls under reason 1. There is
   no addition operation on candidates to which both BM and the coset
   simultaneously apply.

Salvage: none for H2. BM/PL could at most re-derive volume heuristics
for box sizing already in hand; it pays nothing toward span, saturation,
cond2, Coleman, or δ_class. Do not retry with discrete BM variants
(Ruzsa-type sumset bounds, Pollard/Kneser in `F2` — Kneser in fact
*confirms* reason 1: `A+A` is a union of cosets of its stabiliser), or
isoperimetric profile of the screen graph: the obstruction is the
subgroup/coset type, not a constant.

## Friction footer

- Title-first worked: stub with title written before the test, so a
  parallel lane could see the claim; grep then confirmed 0 prior hits
  for the mechanism keywords (Brunn, Prékopa, isoperimetric) across
  moonshots ≤199 and theories/theories2.
- Friction: the naive counting-BM number in the first test draft looked
  like a "bound violated by data" until checked — it is the *analogue*
  that is false for finite sets, not BM itself; the write-up now states
  this explicitly. Smallest rule kept: when a continuum theorem is
  imported to a finite candidate set, first check the measure/type
  (volume vs counting vs `F2`) on a 2-point example before modelling
  the real box.
