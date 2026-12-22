# swarm117 lane87 moonshot26 — Khovanskii fewnomial / Pfaffian bound on C_t

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script in `/tmp/m26_test.py`). **A killed moonshot is not
progress:** H2 OPEN, delta_paid=0, closes=0, all GRH labels
whole.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/batchP*.md`, `drafts/b26_*.py` (B26–B50 headers), and
`drafts/swarm117_moonshot*.md` on disk for
`fewnomial|khovanskii|pfaffian|few.monomial`: **0 hits**
(grep EXIT:1). Nearest neighbours, distinct mechanisms:
Pila–Wilkie / o-minimal counting (theories2 t01 N08, B47 —
bounds *rational points of bounded height* on a definable
set; tested/killed there), Bombieri–Pila (moonshot3 —
determinant method). Neither is Khovanskii's theorem, which
bounds *nondegenerate positive real solutions* of a system
by the number of distinct monomials alone, independent of
the degrees — here, independent of `t`. That degree-free
feature is the whole appeal, and what is tested below.

## The moonshot

H2: `x^2+x+1 = R_{2t}(y) = 1+y+...+y^{2t-1}`, integral
points on `C_t`. Expanded, the equation has `2t+1` monomials
(`x^2, x, y, ..., y^{2t-1}`), growing with `t`. But the
multiplied-out form

  `F_t(x,y) := (y-1)(x^2+x+1) - y^{2t} + 1`
           `= yx^2 + yx + y - x^2 - x - y^{2t}`

has only **6 monomials for every t**. Hope: apply
Khovanskii fewnomial theory (or its Pfaffian refinement,
treating `y^{2t}` via a Pfaffian chain in `t`) to a square
system built from `F_t` — e.g. `F_t = 0` plus a ramification
equation `∂F_t/∂y = 0`, or `F_t = 0` plus a second
fewnomial condition from the factorisation
`x^2+x+1 = (y+1)R_t(y^2)` — to bound the number of positive
solutions / components / critical points by a constant
depending only on the monomial count (for `n=2, m=7`, one
standard form of the bound is
`2^{m(m-1)/2}(n+1)^m = 4,586,471,424`), and somehow convert
that `t`-independent real bound into an exclusion of
integral points for large `t`, bypassing Selmer/Coleman/
delta_class entirely.

## Cheap test (exact, sympy, `/tmp/m26_test.py`, EXIT:0)

For `t = 3..19`, with `G_t = x^2+x+1-R_{2t}(y)` the true
curve equation:

1. **The compression is fake.** `F_t = (y-1)·G_t` exactly, so
   `F_t = 0` is `C_t` **plus the extraneous component
   `y = 1`** (every `x` satisfies `F_t(x,1)=0`). Monomial
   counts: compressed `6`, true `2t+1` (t=3: 7, t=7: 15,
   t=12: 25, t=19: 39). Saturating out `y-1` to recover
   `C_t` restores exactly the `2t+1` monomials the trick
   was meant to avoid. Fewnomial theory applied to `F_t`
   counts solutions on a reducible curve that is not `C_t`;
   applied to `G_t` its bound grows with `t` like
   everything else.
2. **The ramification system lands on the extraneous
   component.** `F_t = ∂F_t/∂y = 0` with `y > 0`:
   `∂F_t/∂y = x^2+x+1-2t·y^{2t-1} = 0` substituted into
   `F_t` gives `h(y)+1 = 0` for
   `h(y) = y^{2t-1}((2t-1)y-2t)`, and
   `h'(y) = 2t(2t-1)y^{2t-2}(y-1)`, so `h` has its unique
   positive minimum `h(1) = -1`. Hence the *only* positive
   solution has `y = 1` — on the extraneous component, for
   every `t`. On the true curve `∂G_t/∂y = -R'_{2t}(y) < 0`
   for `y > 0`: the `x`-projection is unramified in the
   positive quadrant, trivially, with no fewnomial input.
3. **Integrality is invisible anyway.** For every integer
   `y ≥ 2` (checked `y = 2,4,6,10,100`, all `t = 3..19`)
   the discriminant `4R_{2t}(y)-3 > 0`, so a positive real
   `x` solves `G_t = 0`. The positive real locus is a
   single unbounded branch through every `y ≥ 2`; any bound
   on positive real solutions/components/critical points is
   a statement about that branch's topology (already
   trivial by monotonicity) and cannot distinguish the
   integral points H2 must exclude. This is the same
   structural defect as B47, one level down: fewnomial
   bounds do not count integral points at all, not even
   height-bounded ones.

Auxiliary-variable compressions (e.g. `u = y^t`,
`v = R_t(y)`, giving an 8-monomial system in `x,y,u,v`)
do not rescue it: that system is still 3 equations in 4
unknowns (the curve itself), and closing it to a square
system requires an extra algebraic condition that either
reintroduces the extraneous component or is a ramification
equation of the type killed in (2). The Pfaffian-in-`t`
variant inherits (3): it bounds real solutions in
`(x,y,t)`-space, where the solution set is a real surface
containing a point over every `y ≥ 2, t ≥ 3`.

## Verdict

**KILLED.** The 6-monomial form is `(y-1)` times the true
equation; its extraneous component absorbs the only
positive ramification point, saturation restores `2t+1`
monomials, and even an ideal fewnomial bound sees only the
positive real branch, which exists over every `y ≥ 2` and
carries no integrality information. No staffing: do not
re-propose fewnomial/Pfaffian/Descartes-rule variants for
`C_t` integral points. This buys nothing: H2 OPEN,
delta_paid=0, closes=0, GRH labels whole. Live routes
unchanged (last orbit gap + saturation/Coleman fusion,
delta_class formalisation, Coleman true-annihilator).

```
RESULT fewnomial compressed=6 true=2t+1 extraneous=1 ramification_on_extraneous=1 real_branch_all_y_ge_2=1 verdict=KILLED
EXIT:0
```

## Friction footer

- Friction: first test draft solved `F_t = ∂F_t/∂y = 0`
  dropping the `+1` in `F_t`, giving a spurious ramification
  point `y = 2t/(2t-1)` that failed exact substitution —
  caught only because the test asserted substitution into
  `F_t` rather than trusting the elimination. Rule: every
  eliminated/derived candidate point in a cheap test must
  be re-substituted into the original equations exactly
  before it is quoted.
- Friction: none else; novelty grep was clean (0 hits,
  EXIT:1) and the test is pure sympy on the equation shape,
  no repo data needed.
