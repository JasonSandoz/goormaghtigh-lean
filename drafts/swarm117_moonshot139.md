# swarm119 moonshot139 (swarm117 series) — Lorentzian polynomials / Adiprasito–Huh–Katz Hodge theory for matroids (Selmer matroid) for the missing generator

Status: **KILLED as a missing-generator producer / proof route** (cheap exact
toy + invariance argument below). No Lean/GHA/git used.

## Distinctness

Not B1–B50 and not swarm117 moonshots 1–138 (titles grepped 2026-12-21;
135 Voronoi, 136 ZX-calculus, 137 Bakry–Émery, 138 CEGIS/SyGuS are the
parallel neighbours). Keyword grep over `drafts/swarm117_moonshot*.md` for
`lorentzian|adiprasito|huh|chow ring|hodge-riemann|log-concav` = 0 hits
before this file. Nearest neighbours, all different mechanisms: moonshot74
matroid intersection / transversal matroid / basis exchange (combinatorial
matching, no Hodge theory), moonshot61 Delsarte LP bound on the Selmer
kernel as a code, moonshot71 chip-firing/sandpile critical group,
moonshot46 Okounkov body / valuative semigroup, moonshot19 SOS/Lasserre
(real-algebraic certificates, not matroid Chow rings). None uses the
Adiprasito–Huh–Katz theorem that a matroid's basis generating polynomial
is Lorentzian, nor the Brändén–Huh complete log-concavity machinery.

## The moonshot as posed

Span-gap-1 slices (t12 6/7, t17 4/5, t18 10/11, C19 5/6): known orbit
divisors give vectors in the F₂ Selmer kernel, spanning a hyperplane of it.
Form the matroid M on the known vectors (independent sets = F₂-independent
sets), its basis generating polynomial
B_M(x) = Σ_{bases S} Π_{i∈S} x_i, and its Chow ring / augmented Chow ring.
Hope: Lorentzianity / Hodge–Riemann relations / log-concavity of the
independent-set counts f_k force a basis-exchange or dimension count that
only closes if one more independent vector — the missing generator —
exists in the arithmetic ground set, thereby producing or certifying it
(or paying δ_class via an f-vector inequality).

## Cheap test (run, <1s, pure Python + numpy, seed 139, EXIT:0)

Toy model of a gap-1 slice: known vectors e₁,…,e₆, e₁+e₂, e₃+e₄, e₅+e₆
in F₂⁷ (rank 6 of 7, as t12/C19), vs the same list plus the missing e₇.

```
known_deficient_F2^7 rank 6 nbases 27 hessian_sig(pos,neg) [(1, 8)]
  f [1, 9, 36, 81, 108, 81, 27] logconcave True
with_missing_F2^7    rank 7 nbases 27 hessian_sig(pos,neg) [(1, 9)]
  f [1, 10, 45, 117, 189, 189, 108, 27] logconcave True
matroid(known in F2^6) == matroid(known in F2^7): identical vector list, rank 6
EXIT:0
```

Hessian signature at 20 random positive points: exactly one positive
eigenvalue in both cases — the Lorentzian condition — and f_k is
log-concave in both. This is not a coincidence to exploit; it is the
theorem. Three structural kills, each alone decisive:

1. **The property is unconditional, so it carries zero information.**
   AHK/Brändén–Huh: *every* matroid's basis polynomial is Lorentzian and
   its f-vector log-concave, deficient or full, realisable or not. A test
   whose outcome is guaranteed before the missing vector is known cannot
   distinguish "missing generator exists arithmetically" from its negation,
   and no Hodge–Riemann inequality on M can fail in a way that forces a
   new element. The toy confirms the predicted pass on both sides.
2. **Ambient-blindness / label-forgetting.** The identical known vector
   list is a full-rank matroid in F₂⁶ and a gap-1 matroid in F₂⁷; the
   matroid, B_M, Chow ring, and every Hodge-theoretic invariant are the
   same. What is missing is not matroid structure but an *arithmetic*
   element (an orbit divisor with prescribed Selmer coordinates, then
   saturation/Coleman fusion). Matroid theory forgets exactly the labels —
   which divisor, which prime, which coordinates outside the known span —
   that constitute the problem. Abstract extension by a new independent
   element is always possible; realising it is the whole H2 gap.
3. **Including candidates is circular and expensive.** To let Hodge
   theory "see" a candidate c, c must be in the ground set with its
   independent sets known, i.e. its Selmer coordinates already computed —
   that is the existing screen, per candidate. Ground set = whole Mumford
   box makes basis enumeration C(|box|, r) and Chow-ring construction
   vastly larger than the screen it was meant to replace, and the output
   is still only inequalities that hold automatically (point 1).

No δ_class payment either: f-vector/log-concavity counts independent sets
of *known* vectors; δ_class is a class-group defect, not a function of
that matroid (same matroid, arbitrary ambient class group — point 2).

## Verdict

KILLED. Lorentzian/AHK Hodge theory for the Selmer matroid is a theorem
about the known vectors that holds regardless of the missing generator,
is blind to the ambient Selmer space and to arithmetic labels, and only
engages candidates after their coordinates are already computed. It
produces no generator, no span vector, no saturation certificate, and no
δ_class payment. Do not staff. closes=0, no change to % unconditional /
% LTS.

RESULT swarm117_moonshot139 theory=lorentzian_ahk_matroid_hodge novel=1 deficient_lorentzian=1 full_lorentzian=1 ambient_blind=1 verdict=KILLED delta_paid=0 closes=0 EXIT:0

## Friction footer

- Friction: parallel lanes 135–138 were title-only stubs when checked, so
  distinctness had to be verified against titles plus full-text keyword
  grep (0 hits) rather than filled siblings; the one grep hit after
  claiming the title was this file itself.
- Rule (smallest fix): title-first claim, then keyword-grep the whole
  series before filling — already the standing rule from moonshot131,
  applied here, worked. Keep.
- No Lean/GHA/git touched, per brief. Test was local Python, <1s.
