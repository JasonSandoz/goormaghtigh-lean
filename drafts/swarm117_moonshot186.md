# swarm119 moonshot186 (swarm117 series) — Fomin–Zelevinsky cluster-algebra mutation / Laurent phenomenon / c-vector sign-coherence for the missing generator

**Verdict: KILLED** (as a missing-generator producer; no live salvage beyond
bookkeeping). Cheap test run below, ~0.1s, no Lean/GHA/git.

## Distinctness

Grep over `drafts/swarm117_moonshot*.md` (1–185 as present on disk; 183/185
not yet landed at writing time) for
`cluster algebra|Fomin|Laurent phenomenon|quiver|c-vector|g-vector`:
zero hits. The only "cluster" hits are moonshot11 (site percolation cluster
exploration of the Mumford box) — unrelated. Nearest neighbours, all
different mechanisms: moonshot74 (matroid basis exchange — exchange of
*sets*, no exchange *relation* in a function field), moonshot139
(Adiprasito–Huh–Katz Hodge theory for matroids), moonshot165 (positroid /
total positivity — positivity of Plücker coordinates, not cluster
positivity / sign-coherence), moonshot170 (Knuth–Bendix rewriting —
confluence, not mutation involutions). B1–B50: no cluster-algebra entry
(theories/theories2 grep clean for the same terms).

## Setting (what it would have to produce)

Gap-1 slices: known orbit divisors span codimension 1 of the relevant
Selmer/kernel space (t17 4/5, t18 10/11, C19 5/6, t12 6/7). A producer must
output a divisor class on `J_t` (equivalently a Mumford pair `(u,v)`,
`v² ≡ f_t mod u`, or a 2-Selmer class) linearly independent of the known
span, with a checkable certificate. Anything that only rearranges known
data, or outputs an object in a category where the missing class is
automatically zero, pays 0.

## The moonshot

Fomin–Zelevinsky cluster algebras: a seed is a cluster
`x = (x_1,…,x_n)` of algebraically independent elements of an ambient
field plus a skew-symmetrizable exchange matrix `B = (b_ij)`. Mutation at
`k` replaces `x_k` by `x_k'` defined by the exchange relation

```
x_k' · x_k = ∏_{b_ik>0} x_i^{b_ik}  +  ∏_{b_ik<0} x_i^{-b_ik},
```

and mutates `B` by the standard matrix rule. Two miracles: the Laurent
phenomenon (every cluster variable is a Laurent polynomial in any initial
cluster) and sign-coherence of c-vectors (denominator vectors), with
g-vectors tracking the tropicalisation.

Proposed use, two readings:

- **(A) Function reading.** Take as initial cluster rational functions on
  `J_t` (or `C_t`) attached to the known orbit divisors — e.g. Mumford
  coordinate functions, theta quotients, or the functions whose divisors
  are the known generators. Mutate; hope the new cluster variable `x'`
  has divisor equal to (or containing) the missing generator, with the
  Laurent expansion / denominator vector as the certificate and
  sign-coherence guaranteeing the divisor is effective in the right way.
- **(B) Coordinate reading.** Take as initial cluster the Mumford
  coordinates of known points/divisors. Mutate the coordinate tuple via
  the exchange relation; hope the mutated tuple is again a Mumford pair
  for a new, independent divisor class, i.e. mutation acts as a
  point-producing involution on `J_t` extending the known span by one.

## Kill

**Reading (A) is killed by principality.** Mutation is an operation inside
the ambient field. If the initial cluster consists of rational functions
on `J_t`, every cluster variable obtained by any sequence of mutations is
again an element of `ℚ(J_t)` — a rational function. Its divisor is
therefore principal, so its class in `Pic⁰(J_t) = J_t` is **zero**, and
its image in any Selmer/kernel quotient is zero. The missing generator is
precisely a *nonzero* class outside the known span; no sequence of
mutations of functions can produce it, for the same reason no rational
function can. The Laurent phenomenon and c-vector sign-coherence are
statements about the *presentation* of that rational function (denominators
in the initial cluster), not about a divisor class: the denominator vector
records poles relative to the chosen seed functions, which are themselves
principal, so it carries no Selmer information. This is not a search-cost
issue; the output type is wrong. (Same type error as any "produce a
function, read off its divisor class" scheme.)

**Reading (B) is killed because the exchange relation does not preserve
the curve/Jacobian equations.** Mutation uses only `+`, `·`, `/` in the
ambient field on coordinates; nothing in the exchange relation references
`f_t`, the Mumford condition `v² ≡ f_t (mod u)`, or the group law of
`J_t`. There is no theorem — and no reason — for a mutated coordinate
tuple to satisfy the defining equations. Cheap test (toy model, genus 1
shadow of the same mechanism): `E: y² = x³ − 2`, known point `(3,5)`,
seed from known coordinates, exchange matrix `b₁₂ = 1`, so
`x₁' = (1 + x₂)/x₁`.

```
seed=(3,5)   mutated x1'=2     onE(x1',x2)=False  onE(x2,x1')=False
seed=(5,3)   mutated x1'=4/5   onE(x1',x2)=False  onE(x2,x1')=False
seed=(3,3)   mutated x1'=4/3   onE(x1',x2)=False  onE(x2,x1')=False
seed=(129,5) mutated x1'=2/43  onE(x1',x2)=False  onE(x2,x1')=False
integer-seed sweep a,b ∈ [1,59]: 1/3481 mutations land on E,
  the unique hit being seed (a,b)=(2,5) → x1'=3, i.e. it reproduces
  the already-known point (3,5) itself.
```

So mutated tuples land on the curve only accidentally, and the sole hit
in the sweep is the known point — exactly the "rearranges known data"
failure mode. In higher genus the Mumford condition is a system of
equations, so accidental landing is even rarer, and there is no
sign-coherence/positivity statement that forces `v² − f_t` to be divisible
by `u`: cluster positivity is about Laurent coefficients in a seed, not
about congruences mod `u`.

**No third reading rescues it.** If the seed is built from data that
already encodes the missing class (e.g. a Selmer cocycle, a theta
characteristic with the right parity, a point over an extension), then
mutation is at best a change of presentation of input that already
contains the answer — the hard step (producing that input) is untouched,
and the certificate would still have to be the usual Mumford/Selmer check
on the output. Cluster structure genuinely occurs for some moduli spaces
(Grassmannians, double Bruhat cells, Teichmüller spaces of surfaces), but
`J_t` with its 2-Selmer group is not one of them in any form that outputs
divisor classes; importing that structure would itself be the whole
problem.

## Salvage

None for production. As pure bookkeeping, an exchange matrix could encode
pairings among known orbit divisors and mutation could relabel bases of
the known span — but basis change inside the known span is already free
(linear algebra over `F₂`), and c-vector sign-coherence adds no constraint
the Selmer matrix doesn't already give. Pays 0 toward gap-1, δ_class, and
saturation. Do not revisit unless someone exhibits a cluster structure
whose cluster *variables are divisor classes* (not functions) on a
Jacobian — that would be a new theorem, not an application.

## Friction footer

- 183/185 not on disk at writing time (concurrent lanes), so distinctness
  was checked against 1–182/184 present plus title list; a collision with
  an in-flight 183/185 on cluster algebras is possible in principle but
  unlikely given the grep-clean history. Smallest fixing rule: none
  needed — title-first files already make in-flight lanes visible; this
  lane checked titles before choosing.
- Toy-model kill (genus 1) is a mechanism test, not a proof for `J_t`;
  the actual proof is the principality/type argument in reading (A) and
  the no-preservation argument in (B), with the sweep as sanity evidence.
