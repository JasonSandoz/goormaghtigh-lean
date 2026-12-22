# swarm117 lane123 moonshot60 — Cooperative game theory: Shapley/Banzhaf allocation of screen kills and the delta defect

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git; this note is the only write. A killed moonshot is
not progress: H2 remains open, span gaps unchanged.

## Distinctness

Grep `shapley|banzhaf|myerson|cooperative game` over
`theories-h2.md`, `master-theory.md`, `drafts/theories/`,
`drafts/theories2/` (theories/B1–B50 as represented there) and
`drafts/swarm117_moonshot*.md` present at write time (1–80, sparse):
0 hits. Nearest neighbour is moonshot70 (noncooperative
no-regret/Nash dynamics over coefficients) — different mechanism:
here the players are screen primes / prime ideals and the object is
a *fair-division allocation* of marginal kill/defect credit, not an
equilibrium of coefficient play. Also distinct from moonshot45
(annealing on the same energy) and moonshot28/44 (Fourier/slice
rank): no dynamics, no transform.

## The moonshot

H2 state aimed at: orbit span gap 1 on t17 (4/5), t18 (10/11),
C19 (5/6), t12 (6/7); missing-generator search inside large Mumford
boxes (e.g. C19 deg17 box 2,110,524,416 candidates) is screened by
the simple-bad-root energy over primes 5..101,

  E(u) = #{(p,r): u(r)=0, u'(r)≠0 mod p, f_t(r) nonzero non-residue},

exact hits having E=0; and delta_class is paid prime-by-prime in
BDDF/Poitou-style sums. Claim: raw per-prime kill rates q_p (or
per-prime defect contributions) misprice primes because of
*redundancy/interaction* — a prime whose kills overlap heavily with
others is worth less than q_p suggests, and a prime that uniquely
kills the survivors others miss is worth more. Shapley value
(average marginal contribution over all orderings) is the canonical
interaction-aware price; Banzhaf (average over subsets) likewise.
Hope: Shapley-per-unit-cost ranking reorders the screen (or the
BDDF prime queue) enough to shrink boxes / find the paying prime
that q_p ranking misses.

## Cheap test (run, python3/numpy, seconds)

Two prongs, one exact, one sampled on the actual C19 screen.

**1. Additive case is exactly trivial.** If the game is
v(S) = Σ_{p∈S} a_p — which is the delta_class/BDDF situation,
a sum of per-prime contributions — Shapley and Banzhaf both return
φ_p = a_p identically (additivity + dummy axioms; marginal
contribution is a_p in every ordering/subset). Allocation adds
literally zero information over the per-prime terms already in
hand. Any interaction must come from a non-additive v.

**2. The natural non-additive screen game collapses to a
reweighting of q_p.** Take v_u(S) = 1 if u survives screen S
(no bad root mod p for p∈S), else 0, players = 24 primes 5..101.
This is a veto game: with K(u) = set of killing primes,
v_u(S)=1 iff S∩K(u)=∅. Exact Shapley: killers are symmetric,
non-killers dummy, efficiency gives φ_p(u) = −1/|K(u)| for
p∈K(u), else 0. So averaged over u,
−φ_p = E[ 1_{p kills} / |K| ] — q_p reweighted by inverse
kill-multiplicity, nothing else. Sampled on N=40,000 random
deg17 u, coeffs in −3..3, C19 bad pairs (527):

```
survival frac (K=0): 0.0000   mean |K| = 8.62   (E mean ≈ 11, cf. moonshot45)
q_p range:      0.221 (p=29) .. 0.491 (p=89)
-phi_p / q_p:   0.105 .. 0.122  (near-constant; = E[1/|K| | p kills])
pearson(q,-phi) = 0.983    spearman(q,-phi) = 0.948
spearman(q/m_p, -phi/m_p) = 0.998   (m_p = #bad roots = screen cost)
top-5 by q/m_p:   5, 7, 11, 13, 17
top-5 by phi/m_p: 5, 7, 11, 13, 17   (identical)
```

The reweighting factor varies by only ±8% across primes because
|K| concentrates (mean 8.62, kills across primes near-independent,
as moonshot45's anti-correlation already implied), so the
cost-normalised ranking — the only ranking a screen scheduler
uses — is unchanged at the top and 0.998-correlated overall.
Banzhaf for the veto game is the same story: p is pivotal iff
S∩K(u) ⊆ {p}, giving another multiplicity-only reweighting of
q_p. No prime is secretly carrying unique kill power; redundancy
is uniform, so there is no interaction signal for allocation to
extract. The same argument applies to any threshold/survival
variant v(S)=[E_S ≤ τ]: φ is a function of the kill-multiplicity
distribution only, which the existing screen statistics already
determine.

## Verdict

**KILLED.** Structural, both prongs: (i) where H2's defect is
additive over primes (delta_class/BDDF), Shapley/Banzhaf return
the summands verbatim; (ii) where it is non-additive (screen
survival), the veto-game Shapley value is exactly
q_p·E[1/|K| | p kills] with a near-constant factor (0.105–0.122),
leaving cost-normalised prime ranking identical in the top 5 and
0.998 Spearman overall. Pays 0 toward span gap, delta_class, or
box size. Revival would require a genuinely supermodular H2
quantity — a defect that is not a sum over primes and not a
survival indicator — and none is on the table; do not re-dispatch
as "fair allocation" variants (Myerson, nucleolus, core) of the
same two games, they inherit both collapses.

## Friction footer

- Friction: two collisions during this lane — the first-choice
  idea (chemical-reaction-network/mass-action analog flow) was
  taken by moonshot63 (DNA strand displacement) landing mid-lane,
  and game theory generally by moonshot70 (Nash/no-regret),
  forcing a pivot to the cooperative-allocation subfield and a
  re-run of distinctness greps against a directory that grew
  from ~57 to ~80 moonshots during the lane. Distinctness is
  only verifiable against files already landed.
- Rule that would help: parent appends each dispatched moonshot's
  one-line title to a single ledger before launching the lane;
  briefs cite the ledger instead of requiring a directory scan
  that races sibling lanes.
- No Lean/GHA/git used; only this file written. Test was inline
  python3 (seed 60, N=40,000), numbers reproducible from above.
