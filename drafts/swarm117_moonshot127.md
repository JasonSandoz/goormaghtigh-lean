# swarm119 moonshot127 (swarm117 series) — Property testing / BLR linearity test (query-access, ε-far promise) for the missing generator

Status: **KILLED (cheap, trichotomy + exact enumeration)** — no Lean/GHA/git used.
Distinctness: `grep -rilE 'property.test|blum.luby|BLR linearity|linearity test' . --include='*.md'`
(excluding this file) returned nothing; not among B1–B50 or swarm117
moonshots 1–126 titles (checked against the title list; the grep also
covers the parallel 128+ files already on disk).

## Idea as proposed
Hard slices have known orbit-divisor span of gap 1 (standing summary:
t17 4/5, t18 10/11, C19 5/6, t12 6/7; kerDim ≤ 11). Steelman: encode the
candidate Selmer/span assignment as a function
f : (Z/2)^n → Z/2 (n = kerDim) with query access, and use property
testing instead of exhaustive checking — the Blum–Luby–Rubinfeld (BLR)
linearity test samples x, y and checks f(x) + f(y) = f(x+y), accepting
linear f always and rejecting f that is ε-far from every linear function
with probability ≥ ε per trial, i.e. O(1/ε) queries. Variants: (a)
certify a candidate assignment is a genuine homomorphism cheaply;
(b) BLR self-correction, f̂(x) = majority over a of f(x+a) + f(a), to
recover values of the missing direction without exhibiting a
representative; (c) property-test whether the survivor set is an affine
coset of the known span using few membership queries.

## Why it cannot work here (kill)
1. **The oracle is the whole problem (trichotomy).** BLR needs query
   access to an f whose linearity is in doubt. Every candidate f here
   fails one horn: (i) f built from known generators/screens is already
   an explicit matrix — linearity is by construction, the test certifies
   nothing new; (ii) f defined via the missing generator has no oracle —
   evaluating it at one point already requires knowing the missing
   class's pairings/representative, so query access smuggles in the
   solution; (iii) f = Mumford-box screen predicate is not a linear
   function on a group at all (box is not a group; the conditions are
   quadratic), so BLR correctly rejects it whether or not a generator
   exists — it answers the wrong question (see quadratic row below).
2. **The missing direction is already linear; the gap is
   representational.** In F₂^d with known span of codimension 1, a
   complementary vector is trivial linear algebra — the abstract missing
   direction is known. What is owed is a realising orbit divisor /
   Mumford representative plus saturation/Coleman fusion and exact
   discharge. Concretely, flipping f on the missing coset is
   f ↦ f + φ for the quotient functional φ, which is *still linear*:
   BLR accepts the known-span function and the missing-coset function
   with identical probability 1 (verified below). A test invariant under
   exactly the ambiguity we need to resolve cannot resolve it, and
   self-correction returns the coset-flipped f unchanged — no
   representative, no saturation, no certificate is produced.
3. **Sparse-defect regime needs more queries than exhaustive search.**
   If instead the defect is a single representative/point (the realistic
   "one survivor" shape), f is ε-far only for ε = 2^-n, and BLR
   rejection per trial is ≈ 3·2^-n. At n = 11 (t18) 99% detection needs
   3145 trials / 9435 queries against a domain of 2048 — 1.54× exhaustive
   enumeration, and still only 99%, not a proof. Worse, self-correction
   majority-decodes a single-point defect back to the unflipped linear
   function: it actively erases exactly the sparse signal sought.
4. **Randomised ε-error is not an exact certificate, and derandomising
   collapses to what is already done.** Lean/LTS discharge needs an
   exact, axioms-clean check; a sampling acceptance is not one. The
   deterministic content of linearity is evaluation on a basis — n ≤ 11
   evaluations of an already-explicit matrix. There is no regime here
   (n ≤ 11, exact matrices in hand) where sublinear query access buys
   anything: property testing's advantage is asymptotic in n with an
   oracle, and we have neither large n nor an oracle.

## Cheap test run
Python exact enumeration over all (x, y) pairs (seconds, no CAS/Lean),
L a fixed linear functional, φ the missing-coset quotient functional:

    n=6: exact-linear acc=1.000000  coset-flip L+phi acc=1.000000
         single-point-flip acc=0.954590  quadratic x0*x1 acc=0.625000
    n=8: exact-linear acc=1.000000  coset-flip L+phi acc=1.000000
         single-point-flip acc=0.988373  quadratic x0*x1 acc=0.625000

Single-point rejection/trial = 3(N−2)/N² (matches enumeration);
trials for 99% detection: n=6 → 100 (domain 64), n=8 → 394 (domain
256), n=11 → 3145 (domain 2048), i.e. ≈1.54× exhaustive at every n.
The three rows are the trichotomy of kill point 1/2/3 in numbers:
coset flip invisible (acc 1), quadratic predicate rejected (acc 5/8)
regardless of existence, single-point defect undetectable sublinearly.

## Verdict / salvage
KILLED as producer, certificate, and recovery method. Sole salvage, not
recommended: as a randomised sanity check on an implemented screen map
it is strictly dominated by the exact basis/matrix check (≤11
evaluations, deterministic). Do not spend a slot. Real progress: none
(tested-and-killed moonshot, prep only).

## Friction
- Distinctness required grepping the whole drafts tree plus eyeballing
  126 titles (parallel lanes 128–134 already on disk while 127 was
  assigned); a maintained one-line-per-moonshot index, appended by the
  parent on integration (`127 property-testing/BLR — KILLED`), would
  make this O(1) instead of a full scan each lane.
- Gap/kerDim figures are from the standing summary in injected memory,
  not re-verified against repo STATUS (per brief: no git); no conclusion
  depends on their exact values — the kill holds for any codim-1 span
  with n ≤ ~11, and points 1–2 for any n.
