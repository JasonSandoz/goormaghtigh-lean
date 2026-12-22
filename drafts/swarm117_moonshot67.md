# swarm117 lane130 moonshot67 — Arikan polar codes / channel polarization for the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test
script `/tmp/m67_test.py`). **A killed moonshot is not
progress:** H2 OPEN, C19 span 5/6 (missing functional
c5+c6=1, isoUsed=1, kerDimUpper=7), delta_paid=0, closes=0,
all GRH/Stage-1 labels whole.

## Distinctness

Grepped `drafts/`, `theories-h2.md`, `master-theory.md`, and
`STATUS.md` for `polar code|arikan|channel polarization|
successive cancellation|frozen bit|bhattacharyya`: **0 hits**.
Not in theories/B1–B50 or swarm117 moonshots 1–59 on disk as
far as the corpus shows. Nearest neighbours are distinct
mechanisms: moonshot24 (belief/survey propagation on the
Mumford factor graph — message passing on a fixed graph, no
polar transform or synthetic channels), moonshot39/41
(Reed–Solomon list decoding — algebraic decoding of a
received word, no channel polarization), moonshot18 (ML
ranking), moonshot27/30 (information-set decoding). Polar
coding's specific claim — recursive channel combining/
splitting creates near-perfect and near-useless synthetic
channels, so the unknown bit becomes decodable by successive
cancellation (SC) — is not any of those.

## The moonshot

Embed the C19 coordinate space F2^6 (known orbit span S,
dim 5; missing functional φ = c5+c6) into length N = 8 or 16,
apply the polar transform G_N = F^{⊗k}, F = [[1,0],[1,1]],
and treat the known span coordinates as frozen bits / channel
observations. Hope: polarization concentrates all uncertainty
into a few "bad" synthetic channels while the φ-coordinate
lands on a "good" one, so SC decoding outputs the missing
generator — or at least a canonical representative of the
missing coset that is then Mumford-realizable — for free, in
every gap-1 slice, with no box search.

## Cheap test (run, EXIT:0)

Exact F2 linear algebra for N = 2..64 (rank of G_N, whether
G_N is an involution, weights of φ∘G_N over all 63 nonzero
functionals φ on the first 6 coordinates), plus the BEC
Bhattacharyya recursion Z⁻ = 2z−z², Z⁺ = z² to N = 1024 for
three erasure rates ε.

```text
N=2 rankG=2 G_involution=True
N=4 rankG=4 G_involution=True
N=8 rankG=8 G_involution=True phi_weight_min=1 max=6 nonzero_phi=63
N=16 rankG=16 G_involution=True phi_weight_min=1 max=6 nonzero_phi=63
N=32 rankG=32 G_involution=True phi_weight_min=1 max=6 nonzero_phi=63
N=64 rankG=64 G_involution=True phi_weight_min=1 max=6 nonzero_phi=63
coset_size_before=32 coset_size_after=32 (bijection) ambiguity_dim=1 unchanged
eps=0.1 N=1024 frac_good=0.824 frac_bad=0.049 capacity=0.9
eps=0.5 N=1024 frac_good=0.373 frac_bad=0.373 capacity=0.5
eps=0.9 N=1024 frac_good=0.049 frac_bad=0.824 capacity=0.1
RESULT moonshot67 polar_rank_preserved=1 phi_never_killed=1 good_fraction_depends_on_arbitrary_eps=1 new_arithmetic_input=0 verdict=KILLED EXIT:0
```

## Why killed (structural, not just numeric)

1. **Without a channel, it is just a change of basis.**
   G_N is invertible over F2 (test: rank N, and an involution)
   for every N, so it preserves dim S, the coset size (32),
   and the 1-dimensional ambiguity exactly, and φ∘G_N ≠ 0 for
   every nonzero φ (weights 1..6, never 0). SC decoding with
   frozen bits is then exactly choosing a linear section /
   arbitrary coset representative — linear algebra already
   available, producing a vector with no reason to satisfy
   the nonlinear Mumford condition v² ≡ f (mod u), which the
   decoder never checks and the transform does not preserve.
2. **With a channel, there is no channel.** Polarization is a
   theorem about a probabilistic channel W: synthetic-channel
   quality, the good/bad split, and SC likelihoods all depend
   on W. The test shows the dependence concretely — the
   "good" fraction at N=1024 is 0.824 / 0.373 / 0.049 for
   ε = 0.1 / 0.5 / 0.9 — while the arithmetic problem (S, φ)
   is identical in all three cases. We have exact known span
   vectors, not noisy observations of the missing vector;
   there is no canonical ε, noise model, or likelihood ratio
   attached to a Selmer coordinate, so "the φ-coordinate lands
   on a good synthetic channel" is undefined, not merely
   unproven. Any ε chosen is an arbitrary prior, and the SC
   output varies with it while realizability does not.
3. **Supplying observations collapses it into killed lanes.**
   The only candidate "observations" are local/Frobenius data
   or box-search statistics fed in as likelihoods — that is
   moonshot18 (ML ranking) / moonshot24 (belief propagation)
   with a polar relabelling, and inherits their verdicts. The
   polar transform adds no arithmetic input of its own:
   new_arithmetic_input=0.

Resurrection condition (none met): a canonical channel model
on Selmer coordinates — a theorem assigning likelihoods to
coordinate values of an unknown divisor class from local data,
with the missing functional provably on a good synthetic
channel. That is precisely the missing arithmetic, restated;
polar coding itself supplies none of it.

## Friction footer

- Friction: first candidates (tropical/Berkovich, then
  several generic terms) were already staffed/killed in
  theories2/theories — distinctness greps must run over
  `drafts/theories{,2}/` plus all `swarm117_moonshot*.md`
  titles before committing to a mechanism, and generic-term
  hits (e.g. "regulator", "permanent") need reading, not
  counting, before claiming novelty.
- Cheap-test pricing was fine here (exact F2, N≤64; BEC
  recursion to 1024 is a list doubling, no exhaustive pairs).
- No Lean/GHA/git/CAS-heavy run; caps frozen; ceilings whole:
  H2 OPEN, span 5/6 at C19, delta_paid=0, closes=0, GRH=1.
