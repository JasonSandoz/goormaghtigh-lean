# swarm125 moonshot205 (swarm117 series) — Dilworth / Mirsky / Greene–Kleitman poset chain–antichain decomposition for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep for
`dilworth|mirsky|greene-kleitman` over `drafts/swarm117_moonshot*.md`
(≤204), `drafts/theories`, `drafts/theories2` (B1–B50 as recorded)
= 0 hits. The word "antichain" occurs once before, in moonshot160
(Petri nets / Dickson well-quasi-order coverability — a termination
argument, not chain–antichain decomposition). Closest neighbours,
different mechanisms: moonshot74 (matroid basis exchange), moonshot139
(Lorentzian/Hodge theory for the Selmer matroid), moonshot181
(Erdős–Ko–Rado intersecting families). This lane is Dilworth/Mirsky/
Greene–Kleitman: width = minimum chain cover, height = minimum
antichain cover, and the Greene shape of a poset.

## The idea

Put a partial order on Mumford candidates / orbit divisors — e.g.
coefficientwise order, divisibility of `u` or of `Norm(u)`, inclusion
of screen-failure sets, or height — and hope poset structure forces
the missing generator: (i) a wide antichain of known divisors must,
by pigeonhole on `φ`, contain a `φ=1` element or a relation giving
one; (ii) Dilworth chain decomposition of the candidate box bounds
the search by the width, or a Mirsky rank-layer decomposition
isolates the layer containing the missing coset; (iii) the
Greene–Kleitman shape (max union of `k` chains) detects a missing
rank direction as a shape defect.

## Cheap test (run, exact, `/tmp/m205.py`, EXIT:0)

```
P0 [(0,0),(1,0)] phi=c2: [0,0] width 1 chain-cover 1 longest-chain 2 hits phi=1 False
P1 [(0,0),(0,1)] phi=c2: [0,1] width 1 chain-cover 1 longest-chain 2 hits phi=1 True
middle layer |A|=C(6,3)=20 antichain, phi=c5+c6 split: phi0 8, phi1 12
phi0-only antichain size 8, width>=8, hits phi=1 False
B6 rank sizes [1,6,15,20,15,6,1], height 7, width 20
screen-good mod5 in [0,15]: [0,2,5,7,10,12,15]; 2 good, 3>2 bad; 7 good, 8>7 bad
a<=b coefficientwise, phi flips both ways: (0,0)<=(0,1): 0->1; (0,1)<=(1,1): 1->0
known span {e1,e2} in F2^3, phi=c3: phi values {0}, no subset hits phi=1
```

## Why it dies (structural, three independent reasons)

1. **Poset invariants are blind to `φ` — exact isomorphic
   counterexample.** `P0={(0,0),(1,0)}` and `P1={(0,0),(0,1)}` under
   coordinatewise order are isomorphic 2-chains: same width (1), same
   minimum chain cover (1, Dilworth), same height/longest chain (2,
   Mirsky), same Greene shape. Yet with `φ=c2`, `P0` has `φ≡0` and
   `P1` hits `φ=1`. Every quantity Dilworth/Mirsky/Greene–Kleitman
   computes is a function of the abstract poset, so none of them can
   distinguish "missing coset present" from "absent". Labelling poset
   elements by `φ` and screens to break the symmetry just re-attaches
   the original arithmetic data; the decomposition then summarises a
   set one must already have enumerated.
2. **Width/height force nothing about the coset, and the order is not
   screen-monotone.** A `φ=0`-only antichain of size 8 already exists
   in the Boolean lattice `B6` (weight-3 layer, `C(6,3)=20`, split
   8/12 by `φ=c5+c6`), so arbitrarily wide antichains are compatible
   with never hitting the target coset — pigeonhole on two `φ` values
   only says some value repeats, which is the known span, not the
   missing one. And no natural order makes screen-passage an
   up-set/down-set: mod-5 screen-good `{0,2,5,7,10,12,15,…}` has
   `2` good, `3>2` bad, `7` good, `8>7` bad; coefficientwise
   `a≤b` flips `φ` in both directions above. So chains mix good/bad
   and both cosets uncontrolled, and a chain cover certifies no
   element's screens, span class, saturation, cond2, or Coleman data.
3. **Circularity / no new element.** Dilworth and Mirsky are
   *equalities about a given finite poset* (width = min chain cover;
   height = min antichain cover), and Greene–Kleitman computes a shape
   of that same poset. Applied to known orbit divisors, every chain,
   antichain, and layer is a subset of the known span, whose `φ`
   values are already known to miss the target (toy above: span of
   `e1,e2`, `φ=c3≡0`, no subset hits `φ=1`). Applied to all box
   candidates, determining the width/shape requires listing and
   comparing the candidates — the original Mumford search, with a
   poset summary added afterwards. Either way it produces no named,
   Lean-checkable generator and pays nothing toward span, saturation,
   cond2, Coleman, or δ_class.

Do not retry with a cleverer order (divisibility of `u`/`Norm`,
inclusion of failure sets, height): reason 1 applies to *any* order,
since the invariants depend only on the abstract poset, and reason 2
shows the arithmetic predicates (`φ`, mod-`p` screens) are not
monotone in the natural orders. Do not retry as a search-pruning
heuristic either: computing width/chain cover of the box is at least
as expensive as enumerating it (reason 3), and pruning by chains has
no correctness certificate (reason 2).

Salvage: none for H2.

## Friction footer

- Title-first worked; distinctness grep for the named theorems is
  clean, but the generic word "antichain" had a prior hit
  (moonshot160, Dickson coverability) — grep the theorem names, not
  just the concept word, and disclose near-hits rather than claiming
  a blanket 0.
- First candidate for this lane (Azuma–McDiarmid bounded differences)
  was dropped after grep found it in `drafts/theories2/t03.md`
  (B-range): check `theories2` as well as `theories`, the B-range is
  split across both.
- The isomorphic-poset counterexample is the whole kill in miniature;
  leading with it made the width/monotonicity computations
  confirmatory rather than load-bearing. Prefer an invariance
  counterexample first when the proposed tool computes invariants of
  a structure that forgets the target predicate.
