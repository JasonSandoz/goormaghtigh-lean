# swarm117 lane150 moonshot87 — Mirror symmetry / SYZ / homological mirror symmetry for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grepped `theories-h2.md`, `master-theory.md`, and
`drafts/swarm117_moonshot*.md` for `mirror|SYZ|Fukaya|Lagrangian`:
only hits are the English verb "mirroring" (moonshot7) and "mirrors"
(moonshot80). No mirror-symmetry / SYZ / Fukaya-category proposal in
theories/B1–B50 or swarm117 moonshots 1–86. (Closest neighbours are
categorical but different: moonshot52 Fourier–Mukai/spherical twists
on `D^b(J_t)`, moonshot25 TMF/chromatic, moonshot80 knot Floer.)

## The moonshot

Standing state (per swarm briefs): orbit-divisor span is gap-1 on the
hard slices — t17 4/5, t18 10/11, C19 5/6, t12 6/7 — i.e. one missing
generator / span vector per slice, with saturation and Coleman fusion
still owed.

Proposal: use mirror symmetry to manufacture the missing vector.
For a Jacobian `J = J_t` (an abelian variety, hence Calabi–Yau), the
SYZ mirror is the dual abelian variety `J^∨`, and homological mirror
symmetry predicts `D^b(J) ≃ Fuk(J^∨)`. Hope: a Lagrangian in `J^∨`
(or a Floer-theoretic class / disk count) whose mirror image is a
coherent sheaf / divisor class on `J` outside the known orbit span,
closing the gap-1, with the principal polarization converting
`J^∨`-data back to `J`-data.

## Cheap test

Two checks, both elementary, run in plain Python (seconds):

1. **Genus-1 toy.** `E: y² = x³ − x` over ℚ. `E(ℚ)[2]` has 4 points
   (`∞`, x ∈ {0, 1, −1}). Complex torus `ℂ/(ℤ + iℤ)`; SYZ dual torus
   `Hom(π₁, S¹)` has 2-torsion `Hom(ℤ², ℤ/2)`, also 4 points.
   Mirror preserves the count exactly — it is a duality, not a source
   of new torsion/rational points.
2. **Rank bookkeeping on the gap-1 slices.** Mirror transform is an
   isomorphism on the relevant lattices/cohomology, so known span
   dimension maps to itself: t17 4→4 (need 5), t18 10→10 (need 11),
   C19 5→5 (need 6), t12 6→6 (need 7). Gap stays 1 in every case.

## Why it is killed (not just unpromising)

- **Wrong variety.** `C_t` itself (genus > 1) is not Calabi–Yau:
  `deg K_C = 2g − 2 > 0`, so `C_t` has no mirror in the SYZ/HMS sense.
  Only `J_t` does, and its mirror is `J_t^∨`. Via the principal
  polarization `J_t^∨ ≅ J_t` (up to isogeny), so the "new" side is
  the same abelian variety the orbit divisors already live on.
  Abel–Jacobi images of known points — the existing orbit-divisor
  input — are exactly what mirror symmetry would hand back.
- **No arithmetic content.** HMS/SYZ is a complex-analytic / symplectic
  equivalence over ℂ. It does not see the Galois action, the 2-Selmer
  condition, local solubility at bad primes, heights, or Mumford
  coordinates. The missing generator is missing precisely as a
  ℚ-rational / Selmer / saturated object; a ℂ-linear equivalence
  cannot certify any of those. Any Lagrangian class produced over ℂ
  still needs Galois descent to ℚ — and that descent obstruction is
  the original problem (delta_class / saturation) renamed, not solved.
- **Dimension preservation.** As the cheap test shows, the transform
  is an isomorphism on torsion counts and lattice ranks. Closing a
  gap-1 span requires producing a vector *outside* a known subspace
  with arithmetic certificates; an isomorphism of the ambient space
  that is not known to be Galois-equivariant produces neither the
  vector (over ℚ) nor the certificate. If it were Galois-equivariant
  and ℚ-defined, it would factor through the dual abelian variety /
  polarization already available — i.e. through known constructions,
  which by definition span only the known 4/10/5/6 dimensions.
- **No Lean path.** Even a live version would require formalising
  Fukaya categories / Floer homology (absent from Mathlib) to extract
  one divisor class — strictly harder than the owed saturation +
  Coleman fusion, with no shortcut to a checkable certificate.

Verdict: **KILLED**. Do not staff mirror/SYZ/HMS variants for the
missing generator; the duality is rank- and torsion-preserving and
arithmetically blind, so it cannot close a gap-1 ℚ-rational span.

## Friction footer

- Friction: distinctness check required grepping ~77 sibling moonshot
  files plus theories; titles alone were enough to shortlist, grep
  confirmed. No other friction; cheap test was pure Python, no
  Lean/GHA/git touched, only this file written.
- Rule candidate (smallest fix): moonshot briefs should carry a
  one-line list of already-used moonshot titles so lanes need not
  re-scan the drafts directory to establish distinctness.
