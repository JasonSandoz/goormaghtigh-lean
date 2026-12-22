# swarm119 lane15 — moonshot104 (swarm117 series): cut-and-project / Meyer model sets (quasicrystal order) for the missing generator

One NEW moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test inline,
python3). Stub was written first per brief, then filled.
**A killed moonshot is not progress:** H2 remains OPEN, span gaps
stand (t12 6/7, t17 4/5, t18 10/11, C19 5/6), closes=0.

## Distinctness

Grepped `cut-and-project|quasicrystal|Meyer set|model set|Beatty`
across `drafts/swarm117_moonshot*.md`, `theories-h2.md`,
`drafts/theories/`, `drafts/theories2/`: no hits. Nearest neighbours
are different mechanisms: moonshot46 (Okounkov/SAGBI valuative
semigroup), 36 (persistent homology of the orbit cloud), 71
(chip-firing/sandpile critical group), 11 (percolation clusters in
the Mumford box), 57 (Freiman–Ruzsa additive structure). None uses
aperiodic cut-and-project order, windows in an internal space, or
finite local complexity/repetitivity. (First candidate checked,
motivic integration/Denef–Loeser, was already flagged as used in
theories2 by moonshot90's friction footer — dropped before writing.)

## Idea (steelman)

A cut-and-project (model) set is
Λ = { π(x) : x ∈ L ⊂ ℝ^d × ℝ^{d′}, π′(x) ∈ W },
L a lattice, W a bounded window in the internal space ℝ^{d′}.
Model sets are the mathematics of quasicrystals: aperiodic yet
ordered, relatively dense, finite local complexity, repetitive
(every finite patch recurs relatively densely), and Meyer
(Λ−Λ uniformly discrete).

Steelman for H2: take L = period/Mordell–Weil-type lattice data
for J_t, internal coordinates = the local data already computed
(Coleman disk coordinates at the bad primes, archimedean height
coordinates), W = product of the local Selmer/Coleman conditions.
Then global candidates are exactly lattice points whose internal
projection lands in W. Hope: aperiodic order prunes the Mumford
box far below box size — enumerate Λ ∩ (height box), which has
density ρ = vol(W)/covol(L) ≪ 1, and read off the missing span
vector on the gap slices (C19: 1 missing of kerDim 6) without
saturating / without the last orbit divisor. Repetitivity might
even force the missing patch to recur near known orbit divisors,
localising the search.

## Cheap test (analytic + numeric, inline python3)

Three independent obstructions, each sufficient.

**1. Density saving = hit probability (circularity, quantified).**
Any Λ ⊆ ℤ^d (integral Mumford coefficients) of density ρ
enumerated in a height box saves exactly a factor ≈1/ρ over the
box — and a generic unknown vector lies in such a Λ with
probability ≈ρ. Toy model set {n : frac(nα) ∈ W}, α=(√5−1)/2,
N=200000, confirms count/N = ρ = |W|:

```
rho=0.5     count/N=0.5      saving_factor=2
rho=0.1     count/N=0.1      saving_factor=10
rho=0.01    count/N=0.010005 saving_factor=100
rho=0.001   count/N=0.001005 saving_factor=995
rho=9.54e-07 count/N=5e-06   saving_factor=2e+05
```

To beat the box by 2^20 need ρ < 2^-20 ≈ 9.54e-07, i.e. a window
so small that guaranteeing the *specific* missing vector's internal
projection lies in W is equivalent to already knowing that vector
to precision ~ρ in internal coordinates. Specifying such a W from
local conditions alone is the original Selmer/saturation problem
relabeled: W = product of local conditions gives ρ = product of
local densities, which is exactly the existing sieve/Mumford-box
screen accounting, no new pruning. In 6 dimensions (C19 kerDim):
box side 2H+1 has (2H+1)^6 points (H=100: 6.594e13); a ρ=2^-20
subset still has 6.289e07 points at H=100 and 6.122e13 at H=1000,
with generic hit probability 9.54e-07. Constant-factor density
saving, exponential box untouched.

**2. Infinitude vs finiteness (structural).** A nontrivial model
set is infinite and relatively dense, and repetitive: every patch
around a point of Λ recurs in relatively dense translates. The
target is the opposite kind of object: a finite 𝔽₂-vector space
(kerDim ≤ 11 on all slices; gap exactly 1 on t12/t17/t18/C19).
Intersecting Λ with a height box to force finiteness destroys
repetitivity/finite-local-complexity — what remains is a subset of
the box, i.e. the existing enumeration with a density-ρ filter.
There is no model-set theorem that outputs one distinguished
missing 𝔽₂ class; reduction mod 2 of Λ spreads over residue
classes with no mechanism to favour the missing one.

**3. No certificate.** Even if Λ ∩ box happened to contain the
missing generator, membership π′(x) ∈ W with W built from local
conditions certifies only the local conditions already encoded in
cond1/cond2 screens. It does not prove span-fullness, saturation,
or δ_class = 0 — the actual owed gates. Pays 0 toward every open
obligation even in the success case.

## Verdict

**KILLED.** Cut-and-project order is a relabeling of
lattice-points-with-local-conditions; its only quantitative lever
(density ρ) trades saving 1/ρ against hit probability ρ, with the
window specification carrying exactly the unknown information.
Infinitude/repetitivity is structurally opposed to the finite
𝔽₂ Selmer kernel, and success would still certify nothing owed.
Do not re-propose quasicrystal/model-set/Meyer/Beatty variants for
H2 without a window W specified independently of the missing
vector together with a proof that ρ ≪ 1 while the missing vector
is forced into Λ — that proof would itself be the saturation
result being sought.

RESULT moonshot104 model_set_density_eq_hit_prob=1 saving_2pow20_needs_rho_lt=9.54e-07 finite_F2_kernel_vs_repetitive=1 certifies_span_or_delta=0 verdict=KILLED closes=0

## Friction footer

- Friction: moonshots 97–103 were still stubs (parallel lanes) at
  distinctness-check time, so their topics could not be excluded by
  title; mitigated by choosing a mechanism with zero grep hits
  across all filled moonshots + theories + theories2 and an
  unusual name unlikely to be picked simultaneously. Rule: when
  sibling stubs are unfilled, prefer zero-hit exotic mechanisms
  over plausible-but-generic ones.
- Friction: first candidate (motivic integration/Denef–Loeser)
  was already used in theories2, caught via moonshot90's friction
  footer rather than the title scan. Keep grepping the exact
  mechanism name across theories/theories2/moonshots *and* reading
  friction footers before steelmanning.
- No Lean/GHA/git run, per brief; only this file written.
