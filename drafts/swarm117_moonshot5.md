# swarm117 lane36 moonshot5 — Closed-point factorisation / Wagner assembly for the missing span vector

HEAD `acb792a`. One new moonshot, cheap test run, verdict below.
No Lean/GHA/git run; this note is the only repo write (test
scripts in `/tmp`). **A killed moonshot is not progress:**
H2 OPEN, delta_paid=0, closes=0, all GRH labels whole; C19
span 5/6 missing `c5+c6=1`, isoUsed=1, kerDimUpper=7.

## Novelty check (done before proposing)

Grepped `theories-h2.md`, `master-theory.md`,
`drafts/theories/t01–t25`, `drafts/theories2/t01–t25`,
`drafts/b26_*.py` (B26–B50 headers),
`drafts/swarm116_moonshot_ledger.md`, and
`drafts/swarm117_moonshot{1,2,3,4,6}.md` (square sieve,
stochastic local search, determinant method, Vieta jumping,
affine sieve) for: `closed point`, `irreducible factor`,
`factorisation search`, `subset-sum`, `Wagner`, `k-tree`,
`generalized birthday`, `good factor`. Zero hits. The only
meet-in-the-middle hits in the corpus are a CRT sieve shard
(theories t05) and lattice enumeration (theories2 t21) —
neither is factor assembly of Mumford `u`. Note
`crack19.reconstruct_v_exact` already factors a given `u` and
CRTs `v` over its factors, but every producer search staffed
so far enumerates composite coefficient boxes; nobody has
searched factor-first. That is the moonshot tested here.

## The moonshot

Gap-1 slices (C19: span 5/6, missing functional `c5+c6`;
t12 analogous) are hunted by enumerating monic Mumford
`u` in sparse coefficient boxes (deg17 w7 |3| alone is
2,110,524,416 candidates) and testing `u | v² − f_t`,
`f_t = 4R_{2t}(y) − 3`. Moonshot: search factor-first.
Call monic irreducible `u` **good** if `f_t` is a square in
`Q[y]/(u)` (a closed point of `C_t: X² = f_t(y)`). Good
factors combine for free: if `u₁, u₂` are coprime good, CRT
gives `v` with `u₁u₂ | v² − f_t`, and Selmer coords add
(`delta = (−1)^m u(θ)` is multiplicative in `u` mod squares;
the `z`-factor for odd `m` in `beta_of_u` is consistent
since two odd factors contribute `z²`, a square). So:
enumerate good irreducible factors of small degree/height,
compute coords once each, then subset-sum / Wagner k-tree
assemble products of total degree ≤ g with `c5+c6=1` —
searching a product space exponentially larger than any
coefficient box, at the cost of the factor list only.

## Cheap test (run here, python3+sympy, ~40 s total)

1. **Additivity kills the assembly half.** Coords add over
   factors, so the missing functional on a product is the
   XOR of its values on the factors. Assembling even factors
   never creates `c5+c6=1`; assembling with one odd factor
   is redundant, because that factor alone (deg ≤ g, good)
   is already a raising generator. Wagner/subset-sum buys
   exactly nothing: the search is, provably, a search for a
   single irreducible good `u` with odd functional.
   Concrete instance, t17: the crack30 deg12 raising hit
   factors as `Φ₃ · (y¹⁰+y⁸−y⁷−y⁵−y³+y²+1)`; `Φ₃` coords
   `[1,0,0,0,0]` (orbit_coords header), so the deg10 factor
   alone has `x4=1` — and it sits in the same deg≤12 w≤8
   |2| box crack30 already enumerated. The other known hits
   are already irreducible: t17 deg8 and deg12-nonraising
   and crack21 deg16, C19 crack20 `y⁷−y⁶−1`, `Φ₁₄`, `Φ₅`
   (factorisations verified in-test).

2. **Factor-first dense enumeration is norm-starved.**
   Good ⇒ `Norm(f_t mod u) = Res(u, f_t)` is a square in Q.
   Exhaustive monic irreducible `u`, `c₀≠0`:
   t17 deg1 H5 / deg2 H3 / deg3 H3 / deg4 H2 / deg5 H2 /
   deg6 H2: irred 10/33/226/354/1812/9264, norm-square
   0/1/0/0/0/0, the single hit being `Φ₃=[1,1,1]` (known
   orbit divisor). t19 deg1–3: norm-square 0 throughout;
   deg4 first norm-square is `Φ₅` (known family-B orbit
   divisor, `5 | 2t−3`). Typical `|Norm|` at t19 has
   median 20 digits (deg6 H2 dense), 21 (deg8 w6 |2|),
   26 (deg12 w8 |2|), so a random candidate is norm-square
   with heuristic probability ~10⁻¹⁰–10⁻¹³; small-degree
   factor lists contain only identity-forced (cyclotomic
   orbit / v-first) entries, all already known and even at
   C19. There is no large pool of good small factors to
   assemble from, and enlarging degree/height until good
   factors appear at rate ~1 per 10⁷–10⁸ sparse candidates
   (crack30 empirical: 3 hits / 99,399,168, both slices)
   is precisely the existing coefficient-box search
   restricted to irreducible `u`.

3. **Irreducible-only restriction saves little.** Random
   sample (n=400, `c₀≠0` forced) of priced boxes:
   irreducible fraction 0.82 (C19 deg17 w7 |3|), 0.82
   (deg16 w7 |3|), 0.85 (deg18 w7 |3|), 0.80 (deg12 w8
   |2|); composite patterns dominated by `(1, m−1)`
   (58/400 at deg17), i.e. a linear factor the root screen
   already handles. Filtering to irreducible `u` prunes
   ≤20% of candidates at the cost of a factorisation per
   candidate — worse than the existing root+norm screens,
   which are cheaper per candidate. And composite `u`
   cannot be dropped unconditionally anyway: a raising
   composite can have its odd factor outside the box's
   height/weight limits, so composite boxes retain some
   coverage irreducible-only boxes at the same limits lack.

## Verdict: KILLED (both halves)

- Wagner/subset-sum assembly: killed by additivity of
  coords over factors — no exponential gain exists.
- Factor-first enumeration: killed by norm-square density
  — good irreducible factors below the existing box sizes
  are exactly the known orbit divisors; at box scale it
  degenerates to the current search minus ≤20%.
- Live residue is only a bookkeeping rule, not a lane:
  when a composite hit is ever banked, factor it and bank
  the odd factor as the generator (smaller degree, cleaner
  iso/saturation obligations); do not staff factor-first or
  assembly searches. Caveat on the additivity argument:
  individual factor coords are asserted in the true Selmer
  kernel (rational divisor class); in a defective computed
  kernel (t9-type) a factor could score `None` while the
  product scores — at C19 no such defect is banked, but a
  future composite hit should be factored and scored, not
  assumed.

RESULT swarm117_moonshot5 closed_point_factorisation_wagner=1
additivity_kills_assembly=1 factor_pool_norm_starved=1
irred_fraction_deg17w7=0.82 verdict=killed delta_paid=0
closes=0 grh=1 EXIT:0

Friction footer: first test script crashed twice in sympy
`factor_list(extension=RootOf)` (unreduced `f` in `x`-poly;
then `ZZ[RootOf]` vs `QQ<RootOf>` coercion on `Φ₅`) — rule:
reduce `f mod u` first and guard the exact-square step, or
screen on norm-square only and exact-test survivors by
`v`-reconstruction. First composite-fraction sample also
silently counted `c₀=0` skips as composite (0.27 vs true
0.82) — rule: force `c₀≠0` in the sampler and assert the
denominator. Novelty grep had to be re-run after
moonshot2/4/6 landed mid-lane; briefs should name sibling
lanes by mechanism, not just number, since numbers fill in
under parallel swarms.
