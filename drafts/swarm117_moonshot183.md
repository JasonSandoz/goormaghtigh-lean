# swarm119 moonshot183 (swarm117 series) — Lawrence–Venkatesh p-adic period map / Galois-representation variation for the missing generator

Status: **KILLED (cheap, exact; wrong input type + no family to vary).**
No Lean/GHA/git. closes=0, delta_paid=0. Not progress; a
tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor
span vs Selmer kerDim) need one more generator: an explicit Mumford
pair / divisor class outside the known span, or a certificate none
exists (saturation). Pitch: Lawrence–Venkatesh (LV) prove finiteness
of rational points on certain families by studying the p-adic period
map — as the point varies in a family, its Galois representation /
Hodge–Tate filtration varies p-adically analytically, and big-monodromy
hypotheses force the period map to have finite fibres, so only
finitely many points can have a given (e.g. trivial / fixed) Galois
representation. Hope: embed C_t (genus g=t−1) or J_t in a family,
compute the Hodge–Tate period point of J_t, and read off either the
missing F₂ Selmer generator or a saturation certificate from the
period map's fibre / differential.

Distinctness: grep `lawrence|venkatesh` over
`drafts/swarm117_moonshot*.md`, `drafts/theories/*.md`,
`drafts/theories2/*.md` = no hits (only this file, for `period map`).
Nearest neighbours are different mechanisms: Chabauty–Kim depth ≥2
(theories t08 — Selmer *variety* of a fixed curve, iterated Coleman
integrals, `dim S_n < dim Q_n`; its one `period map` mention is that
interface, not LV family variation), rough-path Coleman signature
(107), tropical/Berkovich skeleton (140), Gross–Zagier Heegner points
(91), Taylor–Wiles R=T (126 — deformation ring of a fixed Galois
representation, no period-map finiteness), prismatic Dieudonné
(72/77). None is LV. B1–B50 contain no LV lane. (Moonshots 180–182
absent/in flight at check time; see friction footer.)

## Cheap test (exact, run this lane, <1s Python)

1. **No family, no map.** LV's engine is *variation*: a positive-
   dimensional base, a period map out of it, a differential / monodromy
   argument. Here each slice is one fixed curve C_t; the full set of
   slices is finite. Base dimension = 0, period-map rank ≤ 0, there is
   no differential to be immersive and no fibre to be finite in any
   useful sense (a map from a finite set trivially has finite fibres
   and proves nothing). Embedding C_t in an artificial positive-
   dimensional family (e.g. all hyperelliptic curves of genus g)
   changes the curve: the missing generator is a class for *this* C_t,
   *this* Selmer group, *this* known span Γ; a generic family member
   has different kerDim and no Γ, so finiteness across the family
   cannot name or exclude the one extra class at the special point.
2. **Period point does not see Γ — exact toy.** Saturation is a
   property of the pair (J_t, Γ), not of J_t alone. Fix s=6
   (C19-shaped): Γ₁ = span{e₁,…,e₅} (rank 5, gap 1) and
   Γ₂ = span{e₁,…,e₆} (rank 6, full) inside F₂⁶, with the *same*
   Jacobian and hence the same Hodge–Tate period point (verified rank
   computation in-lane). Any function of the period point alone returns
   the same answer on both, while the truth (gap vs saturated) differs.
   So no period-map computation, however exact, can decide saturation
   or exhibit the missing generator unless Γ / the Selmer data is fed
   in separately — at which point the period map is decoration on the
   existing linear algebra.
3. **Dimension count confirms no cheap fibre certificate.** The
   Hodge filtration of J_t is a g-plane in a 2g-space: period domain
   Gr(g,2g), dim g²; abelian-variety deformations dim g(g+1)/2; curve
   moduli dim 3g−3. For the gap-1 slices: t12 (g=11) 121 vs 66 vs 30;
   t17 (g=16) 256 vs 136 vs 45; t18 (g=17) 289 vs 153 vs 48. The
   period domain is vastly larger than any family we could vary in,
   LV finiteness is qualitative (finite fibres, no effective bound, no
   finite prime screen), and its output is a finiteness statement
   about rational points in a family — not an F₂ vector, not a Mumford
   pair (u,v), not a saturation certificate. The gap is 2-primary
   discrete linear algebra; LV is characteristic-0 p-adic Hodge theory
   of a varying Galois representation. Reduction mod 2 of the period
   data discards exactly the analytic variation LV exploits.
4. **Hypotheses unmet anyway.** LV needs big monodromy / large Galois
   image for the family and a point whose Galois representation is
   constrained (e.g. trivial). J_t has extra structure (orbit divisors,
   known low rank) and the missing class is by construction *not*
   Galois-trivial data we can pin; verifying big image for an
   artificial family through C_t is a research project strictly larger
   than the gap it would not close (kills 1–2).

## Verdict

**KILLED.** Lawrence–Venkatesh needs a positive-dimensional family
and decides finiteness from variation of the p-adic period map; we
have finitely many fixed slices (base dim 0, rank ≤ 0), and the
question — is span(Γ) = kerDim or kerDim−1 for this J_t? — is
provably invisible to the period point alone (same J, same period,
Γ₁ rank 5 vs Γ₂ rank 6 toy). Dimension counts (Gr dim g² = 121–289
on the gap-1 slices vs moduli 30–48) show no effective fibre
certificate is on offer, and the output type (qualitative finiteness
in a family) is not a Mumford generator or saturation proof. No live
sub-variant: Faltings–Lawrence / Lawrence–Sawin / LV-for-Shimura
variants all share kills 1–2 (family variation; Γ-invisibility).
Do not re-run under "p-adic period map / Hodge–Tate variation /
Galois-representation finiteness" names; Chabauty–Kim (theories t08)
is the already-recorded, distinct period-flavoured lane.

## Friction footer

- Friction: distinctness vs moonshots 180–182 unverifiable (absent/in
  flight at check time; 178 primitive-divisor, 179 differential
  privacy on disk, unrelated); keyword grep confirmed no prior
  Lawrence/Venkatesh lane among moonshots/theories/theories2 on disk.
  Near-neighbour risk was theories t08 (Chabauty–Kim), which mentions
  a Selmer-variety period map — distinguished in-file: fixed-curve
  Selmer variety vs LV family variation.
- No Lean/GHA/git touched, per brief. File written title-first, then
  filled. Cheap test was exact dimension/rank arithmetic in Python
  (<1s), no CAS/heavy slot.
