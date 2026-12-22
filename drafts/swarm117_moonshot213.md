# swarm129 moonshot213 (swarm117 series) — Sard theorem / Thom transversality (regular values, generic perturbation) for the missing generator

One NEW moonshot, cheap exact test run, verdict **KILLED**. No Lean/GHA/git.
A killed moonshot is not progress: H2 OPEN, C19 span 5/6 gap 1
(`φ=c5+c6`), t12 span 5/7 gap 2, closes=0, δ_paid unchanged.

Distinctness: title written first, before the test. Grep over
`drafts/swarm117_moonshot*.md` (≤212 on disk; 212 = Chebyshev bias /
Rubinstein–Sarnak, 211 = Nevanlinna–Pick) plus `drafts/theories{,2}/t*.md`
(B1–B50 territory) for `Sard|Thom transvers|jet transvers|regular value`
= 0 hits outside this file. Closest neighbours, different mechanisms:
moonshot202 (Baire category — comeager sets, topological genericity, no
derivative/regular-value condition), moonshot98 (Morse/Witten — critical
points and gradient flow of a height, forcing via Morse inequalities, not
a.e. regularity of values), moonshot15 (homotopy continuation — following
a solution path, presupposes a start solution). This lane is Sard's
theorem (for a `C^k` map `F:R^n→R^m`, `k>max(0,n−m)`, the critical values
have Lebesgue measure zero) plus Thom transversality (a generic small
perturbation of `F` is transverse to a given submanifold, so the preimage
is a smooth submanifold of the expected codimension).

## The idea

Encode the missing-generator conditions as a smooth map: Mumford
residuals (`u∣f−v²` relaxed to real equations), Coleman-log residuals,
screen residuals, and a real coordinate reading off the missing label
`φ=1`. Perturb `F` slightly (or perturb the target value) until Sard/Thom
applies: `0` is a regular value, the solution locus is a smooth manifold
of expected dimension `≥0`, transverse to the `φ=1` stratum. Hope:
transversality plus dimension count forces an intersection point, which
then rounds / persists back to an exact integral generator in the
missing coset — generic smoothness doing the existence work that
enumeration has not.

## Cheap test (run, exact fractions, `/tmp/m213.py`, EXIT:0)

One-dimensional core, three exact polynomial models:

```
F_s(x)=x^2+1+s:  s=-1/2,-1/4,0,1/4 -> min=1/2,3/4,1,5/4, zero_exists=False,
                 target 0 regular (vacuously) in every case
G(x)=x^2-1:      zeros x=+-1, G'=+-2 (regular); critical value -1
F critical value 1, G critical value -1: both measure-zero singletons
H(x)=(x-1/2)^2-1/16: roots x=1/4,3/4 with H'=-1/2,+1/2 (regular/transverse);
                 H(0)=H(1)=3/16 (no integer root; rounding residual 3/16)
integer shifts F_n=x^2+1+n: n=0 empty; n=-1 double root x=0, deriv 0
                 (critical); n=-2 roots +-1 regular, different equation
```

## Why it dies (structural, three independent reasons)

1. **Regular/transverse does not imply nonempty — exactly.** `0` is a
   regular value of every `F_s` above (`s∈{−1/2,−1/4,0,1/4}`, indeed all
   `s>−1`), vacuously, because the preimage is empty: `min F_s = 1+s > 0`.
   Sard's conclusion holds in full (critical values `{1+s}`, measure
   zero) and Thom transversality holds, yet there is no solution at all.
   `G=x²−1` satisfies the same Sard conclusion and *does* have regular
   zeros, so the Sard/Thom data cannot distinguish existence from
   emptiness. Transversality is a smoothness statement about a solution
   set *if it exists* (the empty set is a manifold of every codimension);
   it is never an existence theorem, and a dimension count `≥0` does not
   change that. The C19 question is precisely existence of one named
   point, the one thing genericity cannot supply.
2. **The named target and the integral parameters are exactly the null
   set Sard ignores.** Sard controls almost every value/perturbation;
   H2 needs the single value `0` for the single unperturbed arithmetic
   map. That value can be critical (integer shift `n=−1`: `F=x²`, zero
   at `0` with derivative `0`), and Sard is silent about it. Worse, the
   perturbations Sard calls generic are real: integral perturbations
   form a measure-zero subset of parameter space, so "generic `s` is
   regular" says nothing about any integral `s` — in the model the
   integral shifts are empty (`n=0`), critical (`n=−1`), or regular
   zeros of a *different equation* (`n=−2`, i.e. different curve/screen
   coefficients, whose generator pays 0 toward C19). Genericity is
   purchased by leaving the arithmetic category.
3. **Perturbed real solutions do not round, and `φ` is not a stratum.**
   `H` has two perfectly transverse real roots `1/4, 3/4`, yet no integer
   root, and rounding either root to `0` or `1` leaves residual `3/16≠0`
   — the relaxed equation is satisfied, the integral one is not, and
   there is no rounding/persistence theorem without already knowing an
   integral solution nearby (which is the missing generator). Likewise
   `φ=c5+c6` is an `F2`-functional on span vectors of actual divisors,
   not a smooth function or submanifold of coefficient space `R^g`: a
   real path between a `φ=0` and a `φ=1` tuple passes through
   non-divisors where `φ`, screens, and saturation are undefined, so
   "transverse to the `φ=1` stratum" has no canonical meaning — any
   smooth extension of `φ` is an arbitrary choice, and transversality to
   it certifies the choice, not an arithmetic fact. Pays 0 toward span,
   saturation, cond2, Coleman, or δ_class; no divisor named, nothing
   Lean-consumable.

Do not retry with parametric Sard / Abraham transversality or jet
transversality (same empty-preimage and null-set obstructions, one jet
level up), with Whitney stratifications of the Mumford/Coleman locus
(stratified smoothness still does not imply a nonempty integral stratum),
with Sard applied to a height/period/Coleman-log map (regular values of
an auxiliary map still need not be attained by a divisor), or as a
heuristic that generic boxes "should" contain a generator (the model
`F_s` is generic, transverse, and empty for an open set of parameters).

Salvage: none for H2.

`RESULT swarm129_moonshot213 theory=sard_thom_transversality novel=1 F_min_s0=1 zero_exists=0 target0_regular_vacuous=1 H_roots=1/4,3/4 rounding_residual=3/16 integer_shift_n-1=critical producer=0 verdict=KILLED delta_paid=0 closes=0 EXIT:0`

## Friction footer

- Title-first + grep worked: 0 hits outside this file across
  moonshots ≤212 and `drafts/theories{,2}`; 211/212 titles checked
  directly since parallel lanes land during the test.
- The trap is vacuous regularity: `0` being a regular value *because*
  the preimage is empty. Checking `min F_s` before any transversality
  language killed the lane in one line — worth doing first for any
  future genericity-flavoured moonshot.
- Neighbour care vs moonshot202: both are "genericity" lanes and share
  the discreteness obstruction, so the kill above rests additionally on
  Sard-specific facts (empty regular preimage, named value in the null
  set, integral parameters measure-zero) to keep the verdict honest
  rather than a relabel of 202.
