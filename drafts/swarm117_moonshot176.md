# swarm119 moonshot176 (swarm117 series) — Amenability / Følner invariant mean + Banach–Tarski paradoxical decomposition for the missing generator

Status: **KILLED (cheap, exact finite-group computation).** No Lean/GHA/git.
closes=0, delta_paid=0. Not progress; a tested-and-killed moonshot.

## Target / pitch

Gap-1 slices (t17 4/5, t18 10/11, C19 5/6, t12 6/7 known orbit-divisor span
vs Selmer kerDim) need one more generator: an explicit Mumford pair / divisor
class outside the known span, or a certificate none exists (saturation).
Pitch: treat the orbit/Selmer group G acting on candidates; if G were
amenable, a Følner sequence F_n (|gF_n △ F_n|/|F_n| → 0) gives an invariant
mean m on ℓ∞(G), i.e. an averaging projector
P f = m(g ↦ f(g·x)) onto G-invariant functions — hope P applied to a
screen/indicator function isolates the missing coset as its invariant
component. Contrapositive flavour: if instead G admitted a Banach–Tarski
paradoxical decomposition (finite partition reassembled by group elements
into two copies), duplication might manufacture a second, independent
generator from the known span. Either way group-measure theory supposedly
decides/produces the missing class.

Distinct from prior lanes: Hindman/idempotent ultrafilter βℕ (166 — Ellis
semigroup combinatorics, no invariant mean/Følner), forcing/absoluteness
(121), ultraproduct/nonstandard transfer (16), homogeneous dynamics
Ratner (68 — equidistribution of unipotent orbits, not amenability),
expander/Cheeger (153 — spectral gap, opposite regime), hard-core cluster
expansion (119), and B1–B50 / theories / theories2 (grep
`amenab|f.lner|invariant mean|banach.tarski|paradoxical` over
swarm117_moonshot*.md: no hits before this file).

## Cheap test (exact, run this lane, <1s Python/sympy)

Toy model of exactly the gap-1 algebra: V = F₂³, known span dim 2,
missing coset = quotient F₂; G = V acting by translation, regular
representation over ℚ.

1. **The group is finite abelian — amenability is vacuous, mean is just
   uniform average.** Every finite (indeed abelian) group is amenable with
   Følner set F = G itself, ratio exactly 0. No limiting process, no new
   object: m(f) = (1/|G|) Σ f. The real Selmer/orbit target is likewise a
   finite F₂-vector space, so this is not a toy simplification — it is the
   actual regime. Amenability can only bite for infinite non-amenable G;
   there is none here.
2. **The averaging projector annihilates precisely the missing direction.**
   P = (1/8)J₈ on functions on F₂³: rank P = 1, P² = P, eigenvalues
   {1: mult 1, 0: mult 7} (verified exactly). Character means:
   mean(χ_a) = 1 for a = 0 and **0 for all 7 nonzero a**, including
   a = (0,0,1), the character detecting the missing coset. So P outputs
   only the constant (known/trivial) component and deletes the
   known-vs-missing distinction by construction — the invariant mean is a
   machine for forgetting exactly the bit we need. Same on the quotient:
   mean of the sign character over F₂ is (1 + (−1))/2 = 0.
3. **Exact Følner sets only recover subgroups already known.** Best proper
   Følner ratio in F₂³ is 0, attained e.g. by |F| = 2 cosets of a subgroup:
   ratio-0 sets are unions of cosets of the stabiliser subgroup. So even
   the finite Følner combinatorics returns subgroup/coset structure of the
   known span, never a representative outside it: averaging maps the span
   into itself and the missing coset to 0 (kill 2), so no output of P can
   be, or certify absence of, the missing generator.
4. **Banach–Tarski duplication is impossible here.** Counting measure on
   the finite set is translation-invariant on all 256 subsets (verified
   exhaustively for F₂³): μ(gA) = μ(A) for every A, g. A paradoxical
   decomposition would give |G| = 2|G|. Paradoxicality needs a free
   subgroup F₂ ↪ G (non-amenability); a finite abelian group has none.
   So the "duplicate a generator" branch is not merely unimplemented, it
   is refuted by cardinality.

## Verdict

KILLED. Amenability/Følner/invariant-mean machinery is vacuous for the
finite abelian Selmer target: the mean is uniform averaging, its projector
is rank-1 onto constants and annihilates the missing-coset character
(mean 0, exact), exact Følner sets only encode known subgroup cosets, and
Banach–Tarski paradoxical duplication is impossible by counting measure.
No generator produced, no saturation certificate, no δ_class payment.
Do not re-dispatch as "invariant mean / Følner averaging / paradoxical
decomposition / Tarski's theorem (amenable ⇔ no paradoxical decomposition)
for the missing generator" — Tarski's equivalence just restates kills 1+4.
Salvage: none beyond the reminder that any averaging/symmetrisation over
the full group kills the gap-1 bit; a useful projector must be over a
proper subgroup/character already in hand (that is ordinary character
theory, moonshot 146).

## Friction footer

- Friction: 170+ prior moonshots make distinctness the main cost; title
  grep alone missed near-duplicates (nonstandard analysis looked fresh but
  was moonshot 16; Padé was pre-killed in 3/64). Grepping mechanism
  keywords (`amenab|f.lner|invariant mean|banach.tarski`) over all
  moonshot files before writing the title worked and was fast.
- Rule candidate (already in spirit in agents.md swarm briefs): brief
  should name 2–3 keyword greps to run for distinctness, not just
  "distinct from B1–B50/1–175", since titles don't expose mechanism
  overlap. No Lean/GHA/git used; caps untouched.
