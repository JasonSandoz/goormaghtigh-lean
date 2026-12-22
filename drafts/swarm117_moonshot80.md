# swarm117 lane143 moonshot80 — Knot Floer / Heegaard Floer d-invariants of the branched cover

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Idea

The live obstruction is a single missing F2 span vector on the hard slices
(t12 6/7, t17 4/5, t18 10/11, C19 5/6). Import a 3-manifold invariant with
known 2-primary sensitivity: for a knot K ⊂ S³, the double branched cover
Σ(K) carries Heegaard Floer correction terms d(Σ(K), 𝔰) over Spin^c
structures, involutive refinements, and a linking form on H₁(Σ(K)) whose
2-part mirrors exactly the kind of F2 quadratic-form data (Arf-type) that a
Selmer kernel carries. Hope: attach to each slice C_t the knot dictated by
its cyclic/repunit symmetry — the roots of the repunit factor are roots of
unity, so the canonical knot is the torus knot T(2, 2t+1) (equivalently the
(2,2t+1) torus link picture for the hyperelliptic branch locus) — compute
d-invariants of Σ(T(2,2t+1)), and read off a constraint on the missing
generator / a parity obstruction that the Selmer matrix does not already see.

Distinctness: no knot Floer, Heegaard Floer, Alexander-polynomial, or
branched-cover route appears in theories t01–t25, theories2, B1–B50, or
swarm117 moonshots 1–79 (grep-checked this lane: zero hits for
knot/Floer/Alexander/branched-cover in those files).

## Cheap test

Σ(T(2,p)) is the lens space L(p,1), so H₁(Σ) ≅ Z/p with p = det(T(2,p)).
For every hard slice p = 2t+1 is odd:

```
t=12 det T(2,25)=25 odd  2-part of H1 order: 1
t=15 det T(2,31)=31 odd  2-part of H1 order: 1
t=17 det T(2,35)=35 odd  2-part of H1 order: 1
t=18 det T(2,37)=37 odd  2-part of H1 order: 1
t=19 det T(2,39)=39 odd  2-part of H1 order: 1
gaps: t12 6/7 t17 4/5 t18 10/11 C19 5/6  (all F2 span gaps)
```

Consequences, all fatal:

1. **2-blindness.** H₁(Σ(K_t)) has trivial 2-part, so the linking form,
   Spin^c set, and d-invariants (rationals with denominator dividing p, odd)
   contain no 2-primary information whatsoever. The obstruction to be moved
   is purely F2. The invariant is blind at exactly the prime that matters —
   same failure mode as any odd-order class-group input.
2. **No arithmetic content.** L(2t+1,1) depends only on t, not on the
   coefficients of C_t, its Jacobian, or its Selmer matrix. Two slices with
   the same t but different arithmetic would get identical invariants, so it
   cannot distinguish a span-full slice from a gap-1 slice, let alone produce
   the missing generator.
3. **No canonical repair.** Forcing even determinant requires cabling or
   decorating T(2,2t+1) with extra choices (cable parameters, satellite
   pattern) that are not dictated by C_t; any resulting 2-part is an artefact
   of the decoration, not a constraint on J_t. A non-canonical invariant
   cannot certify anything in Lean/LTS form.
4. **Cost asymmetry.** Even if a canonical knot existed, formalising
   Heegaard Floer correction terms from scratch is orders of magnitude beyond
   the remaining gap-1 work, for an invariant with no proven bridge to
   Selmer span.

## Verdict

**KILLED.** The only canonical knot attached to a slice has odd determinant,
so its branched cover and all Floer correction terms are 2-blind, while the
live gap is entirely F2; and the invariant sees only t, not the arithmetic.
Do not re-staff knot/branched-cover topology for the span gap. (A future
variant would first need a canonical even-determinant knot functorially
attached to C_t with a proved H₁(Σ)₂ ≅ (Selmer/Jacobian 2-part) bridge —
neither exists, and producing one is the whole problem restated.)

## Friction footer

- Friction: moonshot space is now heavily mined (79 prior swarm117 lanes);
  distinctness required grepping all prior moonshot/theory files before
  committing — cheap, but the brief's "distinct" constraint is doing real
  work and should keep being checked mechanically, not by memory.
- Friction: slice parameters (kerDim/span gaps) had to be taken from
  standing context rather than a single in-repo table; a one-line
  gap table in STATUS.md would make cheap tests like this self-verifying.
- No Lean/GHA/git touched; only this file written, per brief.
