# swarm117 lane140 moonshot77 — Prismatic / syntomic Dieudonné theory for the 2-primary Selmer gap

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline
below). **A killed moonshot is not progress:** H2 OPEN, span gap 1
at t17 (4/5), t18 (10/11), C19 (5/6, missing functional `c5+c6=1`),
delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Grep for `prismatic|syntomic|dieudonne|Dieudonné|fargues|crystalline|
dwork|fontaine|perfectoid|tilting` over `theories-h2.md`,
`drafts/theories/`, `drafts/theories2/` and
`drafts/swarm117_moonshot*.md` (present: 1–59, 61, 62, 64, 66–68, 70):
**0 hits**. Not B1–B50, not theories/theories2, not swarm117
moonshots present (nearest neighbours are distinct mechanisms:
moonshot38 level-2 theta/Kummer embedding, 52 Fourier–Mukai,
64 resurgence/WKB for the Coleman integral — none is p-adic
cohomology of the Jacobian as a Selmer producer).

## Idea

The missing generator is a 2-primary object: an F2 Selmer class
outside the known span (C19: any rational divisor class with
`c5+c6=1`). The prime 2 is exactly where classical p-adic Hodge
theory is weakest (ramification, `p=2` denominators), and exactly
where the new machinery is strongest: Bhatt–Lurie prismatic
cohomology and prismatic Dieudonné theory compute, for a p-divisible
group / abelian variety over a p-adic base, its Tate module and
Bloch–Kato finite condition `H^1_f(Q_2, V_2 J_t)` integrally at
`p=2`, via syntomic complexes — no good-reduction or unramified
hypotheses in the log-prismatic variant. Hope, in two strengths:

- **Local strength:** syntomic cohomology of `J_t` over `Z_2`
  gives the local condition at 2 in a form sharp enough (integral,
  not just mod 2) to cut the Selmer kernel down / force the missing
  class into the open.
- **Global strength:** global syntomic/prismatic cohomology over
  `Spec Z` (or over the ring of integers of the relevant field)
  computes the Bloch–Kato Selmer group itself, `Sha[2]` included,
  hence exhibits the missing class directly and pays delta_class
  without GRH.

## Cheap test (run, inline Python, seed 77)

Dimension count plus a span test. For an abelian variety over `Q_2`,
`dim_{Q_2} H^1_f(Q_2, V_2 J) = g` (Kummer image of `J(Q_2) ⊗ Q_2`),
so the entire local syntomic output at C19 is a 9-dimensional
`Q_2`-space (t17: 7, t18: 4) — and, crucially, it is the *same*
local condition already imposed as a row block in the Selmer
matrices whose kernels gave kerDim 6/5/11. Modelling that: build a
toy Selmer matrix over F2 with kernel dim 6, designate 9 rows as the
local-at-2 block, then add 200 "syntomic-derived" rows, each an
F2-combination of the local block (any recomputation of the same
subspace, in any language, lands in this span):

```
trial0 N=40 rank_base=34 ker=6 rank_after_200_syntomic_rows=34 ker_after=6
trial1 N=40 rank_base=34 ker=6 rank_after_200_syntomic_rows=34 ker_after=6
trial2 N=40 rank_base=34 ker=6 rank_after_200_syntomic_rows=34 ker_after=6
C19 g=9 dim_H1f(Q2,V)=9 kerDim=6 span=5/6 gap=1 new_rows_from_local_recompute=0
t17 g=7 dim_H1f(Q2,V)=7 kerDim=5 span=4/5 gap=1 new_rows_from_local_recompute=0
t18 g=4 dim_H1f(Q2,V)=4 kerDim=11 span=10/11 gap=1 new_rows_from_local_recompute=0
```

The test is a tautology made explicit, which is the point: the
kill is structural, not numerical.

## Why killed (structural, three independent reasons)

1. **Local strength recomputes a row block we already have.**
   Syntomic/prismatic cohomology over `Z_2` is a functor of the
   local datum (`J_t` over `Q_2`, its Dieudonné module / p-divisible
   group where it exists). Its output is the Bloch–Kato condition
   `H^1_f`, which for an abelian variety is the Kummer image
   `J(Q_2)/2J(Q_2) → H^1(Q_2, J[2])` — precisely the local condition
   at 2 already imposed in the computed Selmer matrices. A sharper
   integral description of the same subspace adds zero independent
   rows (test above), so kerDim, the span, and the gap are all
   unchanged. The missing functional `c5+c6` is a *global* pairing
   coordinate; no functor of the `Q_2`-local datum can evaluate it.
   (Auxiliary friction, not needed for the kill: the hyperelliptic
   model `y^2 = f_t` degenerates mod 2, so even the local theory
   needs the log-prismatic variant and a semistable model — extra
   work to recompute the same subspace.)
2. **It produces a subspace, not an element — and existence is
   already known.** Gap 1 with kerDim 6 > span 5 already proves a
   `c5+c6=1` class exists abstractly. What H2 needs is an explicit
   Mumford pair `(u,v)` (exact divisibility `u | f - v^2`, checkable
   coords) to feed cond2/Coleman fusion. Cohomology theories output
   groups and conditions, never a divisor; there is no syntomic
   section that hands back `(u,v)`. This is the same
   existence-vs-certificate wall as moonshots 31/34/36, in
   p-adic-Hodge dress.
3. **Global strength is the problem restated, with no algorithm.**
   Global syntomic cohomology computing `Sha[2]` / the full
   Bloch–Kato Selmer group is, where it is even defined, equivalent
   in difficulty to computing the Selmer group itself (Bloch–Kato
   conjectures are the statement that the two sides match); there
   is no finite procedure, no bound, and no certificate format —
   and certainly nothing formalisable in Lean or admissible under
   LTS single-file constraints. It also says nothing about
   delta_class: class-group generation is not a syntomic output,
   so GRH labels are untouched either way.

## Verdict

**KILLED.** Do not dispatch. No salvageable fragment: the local
condition at 2 is already in the matrices, and the global variant
is a restatement. Prismatic methods would only become relevant if
a future lane needed the integral local condition at 2 for its own
sake (e.g. a 4-descent refinement) — that is a different problem
from producing the missing generator, and would need its own brief.

## Friction footer

- Friction: moonshot numbers 60, 63, 65, 69, 71–76 were absent from
  `drafts/` at lane start (presumably in flight in sibling lanes),
  so distinctness could only be checked against files present; the
  0-hit grep terms above make collision with an in-flight lane
  unlikely but not impossible. Smallest fix (repeat of moonshot70's):
  parent ledger lists claimed moonshot titles at dispatch time, not
  only landed files.
- Genus values g=9/7/4 for C19/t17/t18 taken from STATUS.md line
  `t11/t18=4, t10/t14=5, t15/t17=7, t16/C13=8, C19=9`; the kill does
  not depend on them (any g gives the same span argument), so no
  verification slot was spent.
- No other friction: single-file write, test inline, no
  Lean/GHA/git, caps untouched.
