# swarm117 lane103 moonshot40 — Entropic optimal transport / Wasserstein barycentres to synthesise the missing generator

One new moonshot, cheap test run, verdict **KILLED** below.
No Lean/GHA/git run; this note is the only repo write (test scripts
`/tmp/m40_test.py`, `/tmp/m40b.py`, `/tmp/m40c.py`). **A killed
moonshot is not progress:** H2 OPEN, C19 span 5/6 (missing functional
`c5+c6=1`, isoUsed=1), delta_paid=0, closes=0, all GRH labels whole.

## Distinctness

Grepped `theories-h2.md`, `master-theory.md`, `drafts/theories/t01–t25`,
`drafts/theories2/t01–t25` (the theories/B1–B50 era) and
`drafts/swarm117_moonshot*.md` on disk for
`optimal transport|wasserstein|sinkhorn|barycent`: **zero hits**.
Nearest neighbours, all different mechanisms: moonshot36 (TDA —
barcode of the cloud, no coupling/barycentre), moonshot18 (ML ranking
of individual candidates), moonshot2 (GA/hill-climbing — mutation can
leave the span, which is exactly what OT cannot do, see below),
moonshot24 (belief propagation), moonshot29 (compressed sensing),
moonshot41 (Reed–Solomon list decoding), moonshot43 (lattice
sieving/CVP). OT is the only proposal that *interpolates between*
known divisors along displacement geodesics; that interpolation is
its fatal flaw.

## The moonshot (steelmanned)

Known orbit divisors at C19 span a hyperplane `c5+c6=0` in Selmer
coordinates `F2^6`; one generator in the coset `c5+c6=1` is missing,
and exhausted Mumford boxes (swarm116 ledger: billions of candidates,
hits=0) suggest it is not small. Steelman: put empirical measures on
the known divisors (coordinate space, or Mumford coefficient space
where averaging monic `u` of fixed degree stays monic), compute
entropic-OT (Sinkhorn) couplings / Wasserstein barycentres between
sub-populations (e.g. orbit families A/B/C), and round barycentres /
displacement-interpolation midpoints to new candidate divisors.
Barycentres are the "consensus" divisor; in other fields (imaging,
single-cell, word embeddings) they synthesise plausible unseen points
far cheaper than search. If the valid-divisor set had any convexity
or geodesic structure, OT would exploit it.

## Cheap test (run, ~40s total)

**Part A — coordinate space: escape is impossible, not just unlikely.**
Idealise the known cloud as the full hyperplane
`A = {c ∈ {0,1}^6 : c5=c6}` (32 points; the real cloud is a subset,
which only shrinks every hull below). Every OT construction —
coupling, McCann displacement interpolation `(1-t)x+ty`, barycentre,
convex combination — produces points in the convex hull of `A`, which
lies in the real hyperplane `{x ∈ R^6 : x5=x6}`. Deterministic
rounding at any threshold therefore gives `c5=c6`, i.e.
`c5+c6 ≡ 0 (mod 2)`: the missing coset is unreachable *by
construction*. Verified numerically with actual Sinkhorn iterations
(20 random Dirichlet measure pairs on `A`, Hamming² cost, ε=0.05;
marginal error ≤2.6e-4) and 200,000 Dirichlet barycentres:
`max|x5−x6| = 0.00e+00`, deterministic-rounding escapes
**0 / 1,000,000** (5 thresholds). Randomised rounding breaks the tie
only by coin flip: `P(c5≠c6) = 2p(1−p) = 0.485` measured, *below* the
0.500 of a uniform random vector in `F2^6` — OT is worse than blind
guessing at the one bit that matters, and the resulting vector still
needs a Mumford `(u,v)` realising it, which is the actual bottleneck.

**Part B — coefficient space: enrichment is pure rediscovery.**
Pool = monic quartic `u`, coeffs in `[−2,2]`, passing the exact
necessary norm-square filter (`Norm(f_7 mod u) = resultant(u,f_7)` a
rational square; `f_7 = 1+4(y+…+y^13)`): 7 points at t=7, 19 at t=5.
Dirichlet barycentres of the pool, rounded, vs uniform random in the
same box, scored by the same filter (3,000 trials each): t=7
barycentre 453/3000 vs uniform 43/3000 — apparently 10× enrichment.
But tracking *which* points hit (20,000 trials, 54 distinct rounded
barycentres): all 3,269 hits land on the 7 pool points themselves,
**new hits = 0**. The barycentre cloud concentrates near its own
inputs and rounding snaps back to them; it synthesises nothing. At
t=5 it is worse than uniform outright (18/3000 vs 91/3000). Note the
pool is only norm-filter passers (one is the degenerate `u=y^4`), not
certified separable Mumford pairs — a genuine-validity pool would be
smaller and the snap-back stronger, so this test is generous to OT.

`RESULT m40 ot_barycentre_escape=0 det_rounding_preserves_hyperplane=1 new_hits=0 EXIT:0`

## Escape hatches, and why they leave the moonshot

- **Unbalanced / partial OT, Gromov–Wasserstein, OT with a learned
  cost:** still couples mass between known points; support stays in
  the convex hull (or, for GW, in the known point set itself). A cost
  engineered to push mass across `c5+c6=1` smuggles the functional in
  by hand and reduces to reading it off directly.
- **Add noise / mutation after rounding:** that is moonshot2
  (GA/hill-climbing) with an expensive, span-confined initialisation;
  the noise does all the escaping and OT contributes nothing.
- **OT as a distance for deduplicating / clustering known divisors:**
  legitimate bookkeeping, produces no generator, pays no delta.
  Prep, not progress.

## Verdict

**KILLED.** In coordinate space OT provably cannot leave the known
hyperplane (convex hull ⊆ `{x5=x6}`, rounding preserves it, randomised
rounding underperforms uniform guessing); in coefficient space its
only measured enrichment is rediscovery of its own inputs
(3,269 hits, 0 new). Do not staff Sinkhorn/barycentre variants for
the C19/t12 missing generator or delta_class. No change to H2 state:
OPEN, C19 span 5/6, delta_paid=0, closes=0, GRH labels whole.

## Friction footer

- Friction: Part B's first run (v-first factor pool) silently
  produced an empty pool and no output lines — a script that prints
  nothing looks like a pass. Rule applied: every cheap test must
  print pool sizes and a RESULT line; absence of output is a bug,
  not a verdict. Rebuilt the pool via the norm-square filter and
  re-ran before claiming anything.
- Friction: the headline 10× enrichment at t=7 would have read as
  "live" if hits had not been split into pool-vs-new. Rule: any
  synthesis moonshot must report *new* hits separately from
  rediscovery; enrichment without novelty is snap-back.
- Guessed: nothing load-bearing. The hyperplane idealisation in
  Part A is exact for the real cloud (subset ⇒ smaller hull); the
  norm-square filter in Part B is a stated necessary condition, not
  full Mumford validity, and is generous to the moonshot.
