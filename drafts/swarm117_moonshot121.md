# swarm119 moonshot121 (swarm117 series) — Set-theoretic forcing / Cohen generic + Shoenfield absoluteness for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below. No Lean/GHA/git.

## Distinctness

Grepped `drafts/swarm117_moonshot*.md` (1–120 titles/bodies as landed,
plus 119/123 placeholders), `drafts/theories/` and `drafts/theories2/`
(B1–B50 lineage) for
`Shoenfield|Cohen forcing|generic extension|set-theoretic forcing|absoluteness`:
only hit is this file's own placeholder. Nearest neighbours are
different machinery: moonshot16 (model theory: ultraproduct /
pseudofinite / nonstandard transfer — compactness/Łoś, not forcing),
moonshot103 (Chevalley–Warning "forcing" — finite-field zero-sum
combinatorics, no set theory), theories2 N09 (proof mining / bound
extraction from Faltings–Vojta — Kohlenbach unwinding, not generic
extensions). Forcing as such is untouched.

## The idea

The live obstruction is the last orbit-span gap of 1 on hard slices
(t17 4/5, t18 10/11, C19 5/6, t12 6/7): one more independent
generator/divisor is owed, with saturation/Coleman fusion and
δ_class still owed on several slices. Moonshot: pass to a forcing
extension V[G] — add a Cohen/Sacks generic, collapse cardinals,
force e.g. CH or a favourable combinatorial principle — where a
generic divisor / extra rational point / principalisation of the
δ_class ideal might exist or be easier to construct (generic
absoluteness à la Woodin), then pull the witness back to V by
Shoenfield absoluteness. Hope: the generic does the searching that
the finite Mumford box does expensively, and absoluteness converts
"exists in V[G]" into a ground-model generator for free.

## Cheap test (analytic + toy numeric, run this lane)

The hope dies on quantifier complexity; no forcing notion can help,
because everything owed is arithmetic, hence already absolute.

1. **The witness is a finite tuple of integers.** "∃ missing
   generator in the box" is ∃u ∈ ℤ^d, |u| ≤ B ∧ P(u), where P is a
   decidable conjunction of polynomial identities / congruence
   screens / a finite F₂-rank condition (span independence). Bounded
   arithmetic. Even dropping the box bound, ∃u ∈ ℤ^d P(u) is Σ⁰₁.
   Forcing extensions have the same ω and the same finite tuples of
   naturals as V; a generic real G ⊆ ω is an infinite object and
   cannot itself be, or code a *new*, finite integer tuple. So
   V ⊨ ∃u P(u) ⟺ V[G] ⊨ ∃u P(u), with the same witnesses. Collapsing
   cardinals shrinks no finite box and changes no kerDim.
2. **The other owed statements are arithmetic too.** Saturation
   (∀P ∈ J(ℚ) ∀n, nP ∈ Γ → P ∈ Γ), δ_class principality
   (∃α ∈ K^×, (α) = 𝔞), cond1/cond2 box statements: rational points
   and field elements are codable by natural numbers, all checks
   decidable, so these are arithmetic (at most Π⁰₂-shaped) sentences.
   Arithmetic truth is absolute between transitive models with the
   same ω — a fortiori between V and any V[G]. Shoenfield
   absoluteness (Σ¹₂ between V and V[G]) is overkill that buys
   nothing: it guarantees the answer doesn't change, which is
   exactly why forcing can't improve it.
3. **No proof-theoretic shortcut either.** If ZFC proved
   "1 forces φ" for arithmetic φ, that is a ZFC proof of a statement
   equivalent (over ZFC, via the forcing theorem / Boolean-valued
   models) to φ itself — no witness, bound, or shorter certificate
   is extracted. Formalising forcing in Lean (no Mathlib forcing
   infrastructure) would be a huge detour to prove φ ⟺ φ, and any
   large-cardinal generic-absoluteness input would violate the
   standard-axioms / LTS constraint outright.

Toy numeric sanity check (python3, this lane) — decidable witness
predicate over a finite box, the exact shape of the real search:

```
box 441 witnesses [(-5, -1), (-1, 3), (4, -2), (5, -1)]
check_cost_per_candidate: O(1) integer ops; total 441
10 candidates 441
100 candidates 40401
1000 candidates 4004001
```

The witness set is computed by finite search inside any transitive
model with the same ω; there is no model-theoretic degree of freedom
for a generic to exploit. The cost driver is box size (2B+1)^d,
which forcing leaves untouched.

## Verdict: KILLED

Forcing changes subsets of ω, cardinal arithmetic and combinatorial
principles; the missing generator, saturation and δ_class are
arithmetic statements about finite integer tuples, absolute between
V and every V[G] with identical witnesses. Absoluteness is precisely
the theorem that this cannot work. Nothing here produces the missing
generator, pays δ_class, or discharges saturation, and a Lean
formalisation would be enormous, axiom-risky, and content-free.
Do not revisit in any variant (Cohen/Sacks/random/collapse/Ω-logic):
the kill is at the level of quantifier complexity, not choice of
forcing notion.

## Friction footer

- Friction: moonshots 115/117/118 are still DRAFT/WIP placeholders
  and 120/122 had not landed when this lane started, so distinctness
  against those rests on the grep of landed titles/bodies only;
  mitigated by choosing a topic (set-theoretic forcing) with zero
  hits across all landed moonshot/theories files.
- Smallest fixing rule: placeholder-first with the working title in
  the placeholder (done here) so parallel lanes can grep titles
  before committing to an idea.
- No Lean/GHA/git run, per brief; test was analytic + pure python3.
