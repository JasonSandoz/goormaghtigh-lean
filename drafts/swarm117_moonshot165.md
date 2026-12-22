# swarm119 moonshot165 (swarm117 series) — Positroid / Plücker total positivity + Lindström–Gessel–Viennot nonintersecting paths for the missing generator

## Verdict: KILLED (cheap, exact, structural)

Distinctness: no positroid / Plücker / total-positivity / LGV entry among
B1–B50 or swarm117 moonshots 1–164 (title scan + keyword grep; the only
"total positivity" hit in the tree is an incidental phrase in
`drafts/theories/t24.md`, a different route). No Lean, no GHA, no git.

## The moonshot as posed

Gap-1 slices (t12 6/7, t17 4/5, t18 10/11, C19 5/6): known orbit divisors
span a codimension-1 subspace of the target Selmer kernel over **F₂**; one
generator is missing. Hope: order the prime-screen coordinates, lift the
known orbit matrix to ℝ, show it is (after signs/permutation) totally
nonnegative, read off its positroid cell / plabic graph, and let
boundary-measurement / cluster coordinates — equivalently
Lindström–Gessel–Viennot determinants of nonintersecting lattice paths —
force the missing row, the way positroid cells rigidify a subspace from
its vanishing pattern of Plücker coordinates.

## Why it cannot work

1. **Plücker relations are tautological.** Every genuine subspace, with
   *any* missing row completing it, satisfies all Plücker relations
   identically (checked below on a random Gr(2,5) point: 0 violations).
   They constrain a point of the Grassmannian to be a point of the
   Grassmannian; they never select which completion is the Selmer one.
2. **Total positivity needs an ordered field; the problem is over F₂.**
   Signs, hence "≥ 0 minors", are meaningless mod 2, and an F₂ row has
   many real lifts with different sign patterns. There is no canonical
   TNN lift of orbit-divisor / prime-screen data, and no theorem giving
   one: coordinates are indexed by primes with no natural order making
   orbit vectors a network matrix.
3. **Explicit counterexample — same known rows, two TNN completions,
   distinct missing cosets.** Toy gap-1 in F₂⁴, known rows e₁, e₂,
   target dimension 3:
   - v = e₃: minors (123,124,134,234) = (1,0,0,0), all ≥ 0;
   - w = e₃+e₄: minors = (1,1,0,0), all ≥ 0.
   Both are rank-3, both totally nonnegative over ℤ (hence valid
   positroid points, realizable by plabic graphs / LGV path families,
   since LGV determinants *are* these minors), yet w − v = e₄ ∉
   span(e₁,e₂), so they are genuinely different missing generators.
   Positroid/Plücker/LGV data of the known rows therefore cannot
   distinguish the true completion from a false one — in the toy, and
   by the same argument in any dimension: adjoining any vector outside
   the known span gives a subspace satisfying every such identity.
4. **Assuming the cell is assuming the answer.** A positroid cell is
   *defined* by which Plücker coordinates vanish. For the completed
   Selmer space that vanishing pattern is exactly the information the
   missing generator carries (which prime screens it passes). Supplying
   it from arithmetic is the original problem (prime screens / Coleman /
   saturation), not a shortcut around it; supplying it from positivity
   alone is impossible by (3).

## Cheap test (run, exact)

Python/sympy, integer arithmetic: built both completions above, computed
all maximal minors over ℤ and mod 2, verified rank 3 and all minors ≥ 0
for both, verified w − v ∉ known span, and verified all Plücker
relations on a random Gr(2,5) matrix (seed 165, 0 violations). Output
matches the numbers in §3 verbatim.

## What would revive it

A theorem that the *actual* Selmer kernel, in a *specific* prime ordering,
is the unique TNN completion of the known orbit rows — i.e. an arithmetic
total-positivity statement for orbit divisors. Nothing in the repo or the
literature suggests one, and (2)–(3) show positivity must come from deep
arithmetic input equivalent in strength to finding the generator. Do not
dispatch further lanes on this.

## Friction footer

- Friction: moonshot numbering in filenames (160–164) is ahead of files
  actually on disk (latest complete title found: 159, plus a title-pending
  160); distinctness had to be checked against titles + keyword grep
  rather than a registry. Smallest fix: one-line registry append per
  moonshot (number + title + verdict) so the next lane greps one file.
- No Lean/GHA/git touched, per brief. This is a killed moonshot, not H2
  progress; % unchanged.
