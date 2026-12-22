# swarm119 moonshot166 (swarm117 series) — Hindman finite-sums / idempotent ultrafilter (βℕ, Ellis semigroup) for the missing generator

Status: **KILLED** (cheap exact test + two-line algebraic forcing argument).
No Lean/GHA/git. delta_paid=0, closes=0. Nothing here touches
saturation, cond2, Coleman fusion, or delta_class.

## Distinctness

Checked titles of swarm117 moonshots 1–160 and 164 (161–163, 165 not
present at read time — parallel lanes) and grep for
`hindman|ultrafilter` over `drafts/swarm117_moonshot*.md`,
`drafts/theories/`, `drafts/theories2/` (B1–B50): no hit. Nearest
neighbours are different mechanisms: 16 model theory / ultraproduct
(transfer of first-order truth, not finite-sums combinatorics),
57 Freiman–Ruzsa additive structure, 103 Chevalley–Warning / EGZ
zero-sum forcing, 121 forcing / Shoenfield absoluteness,
148 Ramsey / Hales–Jewett / van der Waerden monochromatic *lines*
(APs, not finite-sums sets FS(xₙ)). This lane is specifically:
Hindman's theorem — any finite colouring of ℕ admits an infinite
sequence with all finite sums FS(xₙ) monochromatic — and its
idempotent-ultrafilter proof in βℕ, used as a generator producer.

## The idea, steelmanned

Gap-1 slices (known orbit span one short of Selmer kerDim):
t12 6/7, t17 4/5, t18 10/11, C19 5/6. Write V = 𝔽₂ᵏ for the Selmer
kernel coordinates, W ⊂ V the known span, codim W = 1, and
q : V → V/W ≅ 𝔽₂ the quotient coordinate: a missing generator is
exactly a class with q = 1 (plus representative/saturation work
this lane would not do anyway). Three steelmanned variants:

1. **Quotient colouring.** Take a sequence of candidate divisor
   classes aₙ ∈ V (orbit divisors, Mumford-box survivors, anything),
   colour finite sums by q(Σ_{i∈F} aᵢ) ∈ 𝔽₂, apply Hindman to get
   an infinite subsequence whose finite sums are q-monochromatic,
   and hope the colour is 1 — an inexhaustible supply of
   missing-span classes.
2. **Idempotent ultrafilter limit.** Take an idempotent
   p = p + p in βℕ (Ellis–Numakura), push a candidate sequence
   through p into a compact target (J(ℝ), a profinite Selmer group,
   the class group for delta_class), and read off a limit class
   that idempotence supposedly forces to be new / self-reproducing.
3. **Nonlinear screen colouring.** Colour n by a finite pattern of
   the n-th candidate (prime-screen good/bad vector at finitely
   many p, height bucket, Mumford coefficient hash); Hindman gives
   an IP set with constant pattern; hope constant-pattern finite
   sums assemble into a screen-good divisor outside W.

## Cheap exact test

Exact enumeration over V = 𝔽₂ᵏ for the four gap slices
(q = top coordinate after a basis change, W = {q = 0}):

| slice | k | dim W | idempotents a+a=a in V | FS-q-monochromatic pairs (a,b) | colours seen | pairs with q=1 |
|---|---|---|---|---|---|---|
| t12 | 7 | 6 | {0} only | 4096 = 64² | {0} | 0 |
| t17 | 5 | 4 | {0} only | 256 = 16² | {0} | 0 |
| t18 | 11 | 10 | {0} only | 1048576 = 1024² | {0} | 0 |
| C19 | 6 | 5 | {0} only | 1024 = 32² | {0} | 0 |

Quotient patterns: for sequence lengths n = 2..10, of the 2ⁿ
patterns (q(a₁),…,q(aₙ)) exactly **one** has FS monochromatic —
the all-zero pattern, colour 0. Length-3 sequences over 𝔽₂⁵
containing at least one outside-W element: 28672 sequences,
**0** of them FS-q-monochromatic. Hindman does not merely fail to
find the missing class; applied to the quotient colouring it is
*forced to discard every outside-W candidate* and return a
subsequence living entirely inside the known span.

## Why it is dead in principle, not just numerically

1. **Singleton-vs-pair forcing (kills variant 1, and any
   homomorphism colouring).** q is additive. If FS(aₙ) is
   q-monochromatic with colour c, singletons give q(aᵢ) = c for
   all i, and any pair sum gives c = q(aᵢ + aⱼ) = 2c = 0 in 𝔽₂.
   So c = 0 and every aᵢ ∈ W. The same argument works for any
   colouring factoring through a group homomorphism into a finite
   abelian group (c = 2c ⇒ c = 0), which also kills the
   delta_class version (colour by ideal-class of powers/sums:
   the monochromatic IP set is principal-class only). Hindman's
   theorem is true and useless here: the colour it hands back is
   predetermined to be the known-span colour. Selection, not
   production — an outside class can appear in the output only if
   it was already in the input, and then Hindman throws it away.
2. **Idempotence collapses in a group (kills variant 2).** The
   βℕ machinery produces e with e + e = e; in any group target
   (J, Selmer, Cl(K)) that equation has the unique solution
   e = 0, verified above for all four slices. An idempotent
   ultrafilter is a device for finding IP sets in ℕ, where ℕ is
   only a semigroup; push it into the group where the missing
   generator lives and it returns the identity. There is no
   "self-reproducing new class": in exponent 2, a + a = 0 always.
3. **Nonlinear colourings don't transfer (kills variant 3).**
   If the colour of n is a screen pattern / hash of the n-th
   candidate, then FS in *index* space (sums of indices) is not
   addition of divisors unless candidateₘ₊ₙ = candidateₘ +
   candidateₙ, i.e. unless the sequence is a homomorphism — back
   to case 1 (and n ↦ nD has period ≤ 2 in V, so the IP set is
   trivial). Without that, constant pattern on index-sums says
   nothing about the Mumford representative of a divisor sum
   (Jacobian addition is not coefficientwise; u of a sum is a
   nonlinear reduction), the monochromatic colour is uncontrolled
   (Hindman may return the all-bad pattern), and finitely many
   prime screens never certify a Selmer class anyway.
4. **Non-effective even where it applies.** The idempotent
   ultrafilter exists by Zorn's lemma on βℕ; there is no bound
   on the xₙ, no finite certificate, nothing Lean/LTS-checkable.
   The finite Folkman version has bounds of Hales–Jewett /
   Ackermann flavour already for tiny parameters — and per (1)
   the finite statement it would certify is "some subsequence
   lies in W", which we know by exhibiting W.

Residual value: none for H2 beyond a clean negative — any
"monochromatic finite sums / IP set / idempotent limit" proposal
for a codim-1 𝔽₂ gap is predetermined to land in the known span.
Do not dispatch follow-ups.

## Friction footer

- Friction: moonshot numbering still racy (161–163, 165 absent,
  159/160/164 title-only at read time) — distinctness rests on
  titles of 1–160 + 164 and keyword grep, with in-flight lanes
  unknowable. Title-first rule followed here; it is the only
  mitigation available.
- Friction: none in tooling; exact test is pure 𝔽₂ enumeration,
  ~5 s, no repo helpers needed (the kill is at the quotient
  coordinate, before any curve arithmetic — which is itself the
  point: the mechanism never reaches the curve).
- Note for future lanes: homomorphism-colouring + finite-sums is
  a reusable kill pattern (c = 2c) for any Ramsey/IP/idempotent
  variant on an 𝔽₂ quotient; check it before steelmanning.
