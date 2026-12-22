# swarm123 moonshot202 (swarm117 series) — Baire category / comeager residual sets for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.

Distinctness: title written first. Grep over `drafts/swarm117_moonshot*.md`
(≤201, incl. 200 Brunn–Minkowski/Prékopa–Leindler and 201 Anderson
localization) gives 0 hits for `baire|comeager|meager|meagre`. Not in
B1–B50 as recorded. Closest neighbours, different mechanisms: moonshot121
(set-theoretic forcing/Cohen generic — Boolean-valued models, not Baire
category in a topological space), moonshot15 (homotopy continuation; its
one "generic points" mention is about non-integral points of a variety,
no category argument).

## The idea

Live gaps: C19 orbit-divisor span 5/6 (gap 1), t12 span 5/7 (gap 2). A
candidate generator is an integer/algebraic Mumford coefficient tuple in a
box, cut by prime screens, landing in a prescribed missing `F2`-coset of
the known span. Hope: view coefficient space as `R^g`, encode each bad
condition (degenerate, fails screen `p`, lies in known span) as a nowhere
dense closed set, and apply Baire: a countable intersection of open dense
good sets is dense, so a good coefficient tuple exists — genericity
replacing enumeration, simultaneously dodging countably many screens.

## Cheap test (run, exact)

Finite candidate box `B = {-2..2}^2` in its subspace topology, plus the
ambient-space type check:

```
box points=25 subsets=2^25=33554432
dense open subsets: 1 (only B itself)
nowhere dense subsets: 1 (only empty); meager: 1; comeager: 1 (only B)
parity-good points=12/25, proper nonempty, comeager=False
candidates in comeager complement of Q^g in R^g: 0 (all candidates rational/algebraic)
bad=Q^g is meager, good=R^g\Q^g comeager dense, good cap candidates = empty
```

## Why it dies (structural, three independent reasons)

1. **Inside the candidate space, Baire is vacuous.** The actual search
   space is a finite subset of `Z^g`, hence discrete: every singleton is
   open, the only dense open set is the whole box, the only meager set
   is `∅`, and the only comeager set is the whole box (exact count
   above). A proper nonempty "good" subset — e.g. the 12/25 parity
   target, the missing-coset analogue — is never comeager, so Baire
   cannot prove it nonempty. Category in a discrete space selects
   nothing.
2. **In ambient `R^g`, the Baire witness is the wrong type — provably.**
   Every subset of `Z^g` is closed with empty interior in `R^g` (any
   Euclidean ball around an integer tuple contains non-integers), so
   *both* the good and bad arithmetic conditions are nowhere dense;
   category cannot distinguish them. Worse, `Q^g` — indeed the set of
   all algebraic tuples — is a countable union of nowhere dense points,
   hence meager, and its comeager dense complement contains **zero**
   candidates: a Baire-generic coefficient tuple is transcendental,
   prime-ideal valuations/screens are undefined for it, and it is not an
   orbit divisor. "Bad is meager" is fully compatible with every single
   candidate being bad (take bad `= Q^g`). This is a counterexample to
   the hoped-for implication, not a constant-factor loss.
3. **No certificate even if repaired.** Baire gives density of an
   intersection, with no coefficient bound, no explicit element, no
   `F2`-coset computation, and nothing Lean-checkable. The gaps need a
   named generator with exact screen/span verification (or a proof none
   exists in a box); a non-effective genericity statement pays nothing
   toward span, saturation, cond2, Coleman, or δ_class.

Do not retry with profinite/`Z_p` Baire (same kill: `Z` is a countable
union of nowhere dense singletons in `Z_p`, so the comeager complement
again contains no integer candidate), with Baire on a moduli/variety
compactification (generic point is non-algebraic/non-integral, cf.
moonshot15), or with "residual set of screens" phrasing: reasons 1–2 are
type errors about where candidates live, not gaps in the encoding.

Salvage: none for H2.

## Friction footer

- Title-first worked: file created with title only before the test, and
  200/201 titles were on disk at distinctness-check time, so the ≤201
  claim is checked, not assumed.
- Smallest rule kept: grep mechanism keywords (`baire|comeager|meager|
  meagre`), and verify the two immediately preceding moonshot titles
  explicitly since parallel lanes land them during the run.
