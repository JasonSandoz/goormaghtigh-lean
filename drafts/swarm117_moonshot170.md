# swarm119 moonshot170 (swarm117 series) — Knuth–Bendix term-rewriting completion (confluent normal forms, critical pairs) for the missing generator

Status: **KILLED (cheap, exact toy + equality-vs-existence obstruction).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress; a tested-and-killed
moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair / divisor
class outside the known span, or a certificate none exists (saturation).
Pitch: encode Mumford addition, Cantor reduction, and the known orbit-divisor
relations as a term-rewriting system, run Knuth–Bendix (KB) completion —
repeatedly form critical pairs (overlaps of two rules), reduce both sides,
and add the resulting equation as a new oriented rule — until the system is
confluent. Hope: the completed system either (a) reduces every candidate to a
normal form inside the known span (a saturation certificate), or (b) leaves
an irreducible normal form outside the span, i.e. exhibits the missing
generator, with confluence (Newman's lemma: termination + local confluence)
as the proof object.

Distinct from prior lanes: e-graph equality saturation (moonshot37 — keeps
all equal terms in e-classes, generates no oriented rules from critical
pairs; it does note in passing that monic division is confluent), Gröbner/XL
(12), CEGIS/SyGuS synthesis (138), and B1–B50 (none is rewriting completion;
grep for `knuth|bendix|term-rewriting|critical pair` over
swarm117_moonshot*.md + theories-h2.md hits only this file and the
"confluent" asides in 37). KB completion itself is new here.

## Cheap test (exact, run this lane, <1s Python)

1. **Equality vs existence (the real kill).** A confluent rewriting system
   decides the *word problem*: equality of two given terms, via unique
   normal forms. The gap is *existential*: does there exist a divisor class
   outside the known span (equivalently a saturation failure, e.g. a half of
   a known class outside the span), and if so exhibit it. Rewriting
   normalises inputs; it does not invert multiplication-by-2 or search a
   preimage. Toy model of exactly a saturation gap, `Z/6` with known span
   `H = <2> = {0,2,4}`: saturation fails since `2 = 2·1` with `1 ∉ H`.
   The normal-form map is already perfect (`nf(x) = x mod 6`, confluent,
   unique), yet `nf(2) = 2` carries zero information about the preimage:
   solutions of `2x = 2` are `{1, 4}`, one outside `H`, one inside
   (computed exactly; preimages of `0,2,4` under `[2]` are `{0,3},{1,4},
   {2,5}`). No rule added by completion can fix this: every sound rule
   preserves the group element, so rewriting `2` can only ever produce terms
   denoting `2`, never the missing `1`. Adding a "halving" rule is not a
   function — `[2]` is many-to-one (kernel `J[2]` in the real setting) — so
   any oriented halving rule either picks a branch unsoundly or is
   non-deterministic, destroying confluence, which was the whole pitch.
2. **The normal form already exists.** Mumford pairs `(u,v)` are already the
   unique canonical representatives of reduced divisor classes, and Cantor
   addition/reduction is already a terminating normaliser; span membership
   in the `F₂`-Selmer kernel is already Gaussian elimination (kerDim is
   computed on every slice). KB completion would at best rediscover this
   normaliser. The missing object is not an equality test we lack — it is a
   geometric representative / saturation fact, which no amount of
   rule-completion over the known relations manufactures (cf. arm 1:
   completion's output is a function of the input relations only).
3. **Polynomial encoding collapses to moonshot12; term encoding blows up.**
   If the relations are encoded as commutative polynomials, completion *is*
   Buchberger's algorithm (Gröbner bases are the commutative-polynomial
   analogue of KB) — already killed as moonshot12, with monomial counts
   `C(n+D,D)` (computed: n=10 vars, degree ≤6 ⇒ 8008 monomials; n=20,
   degree ≤4 ⇒ 10626) before any S-polynomial work. If instead encoded as
   genuine terms, even bare commutativity is hostile: rules
   `x_j + x_i → x_i + x_j (j>i)` over `s` coefficient symbols number
   `C(s,2)` with `C(s,3)` triple critical pairs (computed: s=16 ⇒ 120 rules,
   560 critical pairs; s=32 ⇒ 496 rules, 4960 pairs) — and that is before
   associativity, distributivity, and Cantor-reduction rules, whose
   overlaps are the actual content. AC-completion is a known hard case and
   KB is not guaranteed to terminate at all; a non-terminating completion
   run certifies nothing, and a terminating one certifies only equality
   (arm 1).

## Verdict

**KILLED.** KB completion answers "are these two given divisor expressions
equal?" — a question Mumford/Cantor normal forms and `F₂` linear algebra
already answer — while the gap-1 problem is "does an outside-span class
exist, and exhibit it / prove saturation?", an existential/preimage question
that sound rewriting provably cannot touch (toy: perfect normal forms on
`Z/6`, missing half `1` invisible). The two encodings collapse to prior
kills: commutative-polynomial completion = Buchberger (moonshot12),
equality-keeping saturation = e-graphs (moonshot37). No live sub-variant:
ordered/AC/unfailing completion variants only change how critical pairs are
processed, not the equality-vs-existence obstruction. Do not re-run under
"rewriting completion / confluent normal forms / critical pairs" names.

## Friction footer

- Friction: distinctness required title-grep over moonshots 1–169 plus a
  keyword grep (`knuth|bendix|term-rewriting|confluent|critical pair`);
  the keyword grep surfaced moonshot37's "confluent" asides, which a
  title-only check would have missed and which materially sharpened the
  distinctness claim. Rule reinforced: keyword-grep the mechanism, not
  just titles, before claiming novelty.
- No Lean/GHA/git touched, per brief. File written title-first, then filled.
