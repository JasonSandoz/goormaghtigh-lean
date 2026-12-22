# swarm117 lane115 moonshot52 — Fourier–Mukai / spherical twists (derived autoequivalences of D^b(J_t)) for the missing generator

HEAD `acb792a` (as cited by sibling lanes). One new moonshot, cheap
test run, verdict **KILLED** below. No Lean/GHA run; this note is the
only repo write (test script `/tmp/m52_test.py`). **A killed moonshot
is not progress:** H2 OPEN, C19 span 5/6 (missing functional
`c5+c6=1`), delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Not in theories t01–t25, theories2, B1–B50, batchP, or swarm117
moonshots present in `drafts/` (1–45 and 49 at write time: square
sieve, GA, Bombieri–Pila, Vieta, Wagner, affine sieve, CDCL,
Coppersmith, NFS, Mason–Stothers, percolation, Gröbner/XL, quantum
×2, homotopy, model theory, tensor network, ML, SOS/Lasserre, Belyi,
digit DP, ROBDD, dynamics, belief propagation, TMF, Khovanskii,
ISD ×2, Boolean Fourier, compressed sensing, LLL-local-lemma, CAD,
A*, free probability, MCTS, TDA, e-graphs, theta/Kummer, RS list
decoding ×2, optimal transport, QUBO, lattice sieving, slice rank,
parallel tempering, branch-and-cut). Grep over `drafts/`,
`theories-h2.md`, `master-theory.md`, `STATUS.md`:
`fourier.mukai|spherical twist|orlov|derived categor|autoequivalence`
= **0 hits**. (Moonshot38's theta/Kummer is the level-2 Heisenberg
representation of J[2]; this is the derived category of J itself, a
different mechanism with a different output type.)

## The idea (steelmanned)

The span gaps (t12 6/7, t17 4/5, t18 10/11, C19 5/6) need one more
independent divisor class / Mordell–Weil generator. Derived
autoequivalences of D^b(J_t) are a machine for producing new
sheaves — hence new Chern classes — from old ones: the
Fourier–Mukai transform S (Poincaré bundle on J × Ĵ), spherical
twists T_E around spherical objects E, tensoring by line bundles,
translations, and pullback by automorphisms of J. Orlov's theorem
says these generate (the cohomological action factors through
Sp(H¹(J,Z) ⊕ H¹(Ĵ,Z))). Hope: apply a word in these generators to a
known orbit-divisor sheaf O(D) and read off a c₁ carrying the
missing functional (C19: `c5+c6=1`), manufacturing the sixth
independent class without search, saturation, or Coleman input.

## Cheap test (`/tmp/m52_test.py`, exact integer arithmetic)

Abstract the C19 target as coords in Z⁶ with known span = ker φ,
φ(c)=c₅+c₆. Mukai vector v=(r,c₁,s), pairing
⟨v,w⟩ = c₁·c₁' − r s' − r' s. The c₁-component of every generator
is exact in the full Mukai lattice (higher Chern terms do not enter
it):

- spherical twist: v ↦ v + ⟨v, v_E⟩·v_E, so
  c₁ ↦ c₁ + ⟨v,v_E⟩·c₁(E) — new c₁ direction ⊆ span of input c₁'s;
- Fourier–Mukai via the principal polarization:
  (r,c₁,s) ↦ (s, −c₁, r) on the truncated vector — c₁ direction
  preserved up to the known polarization identification;
- tensor by line bundle L: c₁ ↦ c₁ + r·c₁(L);
- translation by a point, shift [1]: c₁ unchanged up to sign.

Results:

1. 20,000 random words of length 12 in these generators, all inputs
   with φ(c₁)=0 (known span): **φ_violations=0**. No word leaves
   ker φ, as the formulas predict — the missing direction can only
   enter through an input that already carries it.
2. Circularity check: a single twist around an E with φ(c₁(E))=1
   immediately gives φ(c₁)=1. I.e. the machine works exactly when
   handed an object whose c₁ already has the missing functional —
   which is the missing generator itself, in sheaf clothing.
3. Codimension arithmetic: FM sends θ ∈ H² to H^{2g−2}
   (θ^{g−1}/(g−1)!-type class). At C19 genus g=9 that is codim 8,
   not a divisor; only g=2 returns a divisor class. FM of a point
   sheaf O_pt is a line bundle with c₁=θ̂, the known principal
   polarization — and O_pt for an unknown rational point pt ∈ J(Q)
   is precisely the unknown MW generator.

## Why killed (structural, not computational)

Every Q-defined generator is either canonical-and-known or circular:

- FM transform, shift: canonical, defined over Q, computable —
  and by (1)/(3) they stay inside the known span / known θ̂.
- Tensor by L, twist around E, translation by pt, pullback by an
  automorphism of J: each requires as input a Q-rational line
  bundle, spherical object, rational point, or endomorphism whose
  c₁/point data is exactly the kind of new rational class we are
  missing. Constructing that input is the original problem
  (span gap / saturation), not a shortcut around it.
- A Q̄-defined autoequivalence not defined over Q does not preserve
  Q-rationality of c₁, so its output is not a usable rational
  divisor class / Selmer coordinate at all; Galois-averaging it
  lands back in the span of conjugates of known classes.
- Even a hypothetical hit would still owe saturation, Coleman
  fusion, and delta_class; but there is no hit to owe them on.

This is the derived-category analogue of "linear algebra cannot
leave the span of its inputs": Orlov's generators act on the Mukai
lattice by isometries built from the input classes themselves.

## Verdict

**KILLED.** Fourier–Mukai / spherical-twist / derived-autoequivalence
words cannot produce the missing span vector at C19 (or t12/t17/t18,
same argument with their φ): φ_violations=0/20,000 random words,
FM(θ) is codim g−1=8 at g=9, and every non-canonical generator is
circular. Closes=0, span gaps unchanged, delta_paid=0. Do not
re-propose derived-category variants without exhibiting a Q-defined
autoequivalence whose construction does not already encode a new
rational point / NS class / endomorphism — none is known.

## Friction footer

- Friction: distinctness still requires grepping several corpora and
  moonshot numbering in `drafts/` is non-contiguous (46–48, 50, 51
  absent at write time, presumably in flight), so "distinct from
  swarm117 moonshots" was checked against files present (1–45, 49)
  plus keyword grep; a single append-only moonshot ledger (title +
  verdict per lane, cf. `swarm116_moonshot_ledger.md`) would make
  this O(1). Applied here by stating the checked set explicitly.
- Minor: one read-only `git rev-parse --short HEAD` was run to
  confirm the HEAD cited by sibling lanes; no git write, no
  Lean/GHA, only this file written.
