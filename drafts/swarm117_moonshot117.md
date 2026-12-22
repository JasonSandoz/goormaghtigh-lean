# swarm119 moonshot117 (swarm117 series) — Genus-0 Gromov–Witten / quantum cohomology of J_t for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grepped `drafts/swarm117_moonshot{1..116}.md`, `drafts/theories/`,
`drafts/theories2/` (B1–B50 lineage) and `theories-h2.md` for
`Gromov|quantum cohomolog|quantum product|virtual fundamental`:
the only hit is "Gromov–Wasserstein" in moonshot40 (optimal
transport, unrelated). Nearest neighbours are different machinery:
moonshot52 (Fourier–Mukai/spherical twists on D^b(J_t)),
moonshot87 (mirror symmetry/SYZ/HMS), moonshot105 (Bridgeland
stability/wall-crossing), moonshot25 (TMF/elliptic cohomology).
None computes or invokes genus-0 stable-map invariants or the
quantum product on H*(J_t). This lane does, and kills it exactly.

## The idea

Live obstruction: last orbit-span gap of 1 on hard slices
(t17 4/5, t18 10/11, C19 5/6, t12 6/7); one more independent
generator/divisor is owed, with saturation/Coleman fusion still
owed. Here `C_t: X^2 = 4R_{2t}(y) - 3`, genus `g = t-1`, `J_t` its
Jacobian.

Moonshot: use the **quantum cohomology** of `J_t`. Classically,
the known orbit divisors span a codimension-1 subspace and their
cup products/intersections give nothing new. But the quantum
product deforms the cup product by genus-0 Gromov–Witten
corrections,

    a *_q b = a ∪ b + Σ_{β≠0} q^β Σ_c ⟨a,b,c⟩_{0,3,β} c^∨,

summed over effective curve classes β ∈ H_2(J_t, Z). Hope: some
β ≠ 0 term is nonzero and its output class, or a relation it
forces among theta/orbit-divisor classes, points outside the
known span — a "quantum correction" supplying the missing
generator, or at least a new constraint that saturation can use,
without searching the Mumford box.

## Cheap test (exact, no computation beyond dimension count)

The correction sum is empty. `J_t` is an abelian variety, and an
abelian variety contains **no rational curves**: any morphism
`P^1 → J_t` lifts to the universal cover `C^g` (P^1 is simply
connected), and a holomorphic map `P^1 → C^g` is constant by
Liouville/compactness. Hence every genus-0 stable map to `J_t`
is constant on every component, so its class is β = 0. Therefore

    ⟨a,b,c⟩_{0,3,β} = 0   for all β ≠ 0, all insertions a,b,c,

and the quantum product equals the classical cup product exactly:
`a *_q b = a ∪ b`. There is no correction term to mine. (This is
the standard vanishing of genus-0 GW theory for abelian
varieties; `c_1(J_t) = 0` also makes the virtual dimension
independent of β, so no dimension-count rescue either.)

Numeric sanity check run this lane (python3): virtual dimension
of `M_{0,3}(J_t, β)` is `g - 3 + 3 + c_1·β = g` for every β —
t12: g=11, t17: g=16, t18: g=17 — while the number of
nonconstant maps in any β ≠ 0 is 0. The moduli space that would
have to produce the new class is empty in every degree that
could produce novelty; only the β = 0 (classical triple
intersection) term survives, which is already in the known span's
algebra.

Two independent secondary kills, in case the first is evaded:

1. **Type mismatch.** Even a nonzero GW invariant is a rational
   *number* (a count of maps through cycles), not a divisor, not
   an F2 Selmer class, and carries no Galois/descent data. The
   owed object is an explicit generator in a finite F2 kernel
   (kerDim ≤ 11 on the hard slices) plus saturation; a complex-
   cohomological number cannot be that object, and no map from
   GW numbers to the Selmer kernel is proposed or known.
2. **Escape hatches change the target, not the verdict.**
   Higher-genus/reduced GW theory of abelian varieties
   (Oberdieck–Pixton) is nonzero, and `Sym^g C_t` / Hilbert
   schemes do contain rational curves — but both produce
   complex-cohomology invariants of an auxiliary space, still
   with no F2/Galois content and no route to a Mumford
   representative. Invoking them is a different moonshot facing
   kill (1) unchanged. Likewise GW theory of `C_t` itself:
   nonconstant maps `P^1 → C_t` do not exist for genus g ≥ 2
   (Riemann–Hurwitz), so that variant dies by the same argument.

## Verdict: KILLED

Genus-0 quantum cohomology of `J_t` is *identical* to classical
cohomology because `J_t` has no rational curves; the hoped-for
correction terms vanish identically on every slice, before any
arithmetic enters. Nothing here produces the missing generator,
pays δ_class, or discharges saturation/Coleman fusion. Do not
revisit in genus-0 form; the higher-genus/Sym^g variants would
need, as a precondition, a stated mechanism converting a complex
GW number into an F2 Selmer generator — absent that, they are
killed by the type mismatch alone.

## Friction footer

- Friction: several sibling moonshot files (109–111, 115, 116)
  were still placeholder/WIP at scan time, so distinctness
  against them rests on titles/first lines; compensated by
  grepping bodies of all completed moonshots 1–116 plus
  theories/theories2/theories-h2.md.
- Smallest fixing rule (repeat of moonshot114's, still not
  universally applied): put the working title in the placeholder
  immediately when writing it first.
- No Lean/GHA/git run, per brief; test was exact argument plus
  python3 dimension arithmetic.
